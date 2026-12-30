import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/geschichte.dart' show Kapitelton;
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/gespraechsbuehne.dart' show Bauchbinde;
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bausteine.dart';
import 'beweishand.dart';
import 'fenster.dart';
import 'gemeinsam/runde.dart';
import 'gemeinsam/teile.dart';
import 'kapitel.dart';
import 'lampe.dart';
import 'passtext.dart';
import 'stand.dart';
import 'wand.dart' show Herkunft, herkunftVon;
import 'zitat.dart';

/// Eine Runde des Verhörs. Wer einen Satz antippt, hört ihn noch einmal und sieht der Person dabei
/// ins Gesicht: Beim Satz, der nicht stimmt, weicht der Blick kurz aus. Belegen muss man es trotzdem:
/// Der Beweis kommt aus der Hand direkt auf den Satz.
class VerhoerFenster extends StatefulWidget {
  const VerhoerFenster({super.key, required this.stand, required this.verhoer, required this.sprecher, this.leute, this.stimme, required this.onNachhaken, required this.onWidersprechen, this.onBeleg, this.mit = const [], this.onHalten, required this.onZu});
  final ErmittlungsStand stand;
  final Verhoer verhoer;
  final Sprecher sprecher;
  final Kapitelstimme? stimme;

  /// Wer etwas ausgesagt hat, für die Karten in der Hand.
  final Sprecher? Function(String wer)? leute;

  /// [onWidersprechen] sucht den Beweis erst noch, [onBeleg] hat ihn schon.
  final void Function(int satz) onNachhaken, onWidersprechen;
  final void Function(int satz, String fakt)? onBeleg;

  /// Wer aus der Runde mit am Tisch sitzt. [onHalten] zeigt ihnen die eigene Karte und den Satz darunter.
  final List<Mitspieler> mit;
  final void Function(String? fakt, int? satz)? onHalten;
  final VoidCallback onZu;

  @override
  State<VerhoerFenster> createState() => _VerhoerFensterState();
}

/// Je weiter das Verhör und je dünner die Geduld, desto deutlicher steht es im Gesicht.
PortraitStimmung verhoerStimmung(ErmittlungsStand stand, Verhoer v) {
  final st = stand.verhoerStand(v);
  if (st.geduld * 3 <= v.geduld) return PortraitStimmung.aergerlich;
  if (st.runde > 0 && st.runde == v.runden.length - 1) return PortraitStimmung.erschrocken;
  return PortraitStimmung.misstrauisch;
}

class _VerhoerFensterState extends State<VerhoerFenster> with SingleTickerProviderStateMixin {
  int? _satz, _klingt;
  int _zucken = 0;
  final _bemerkt = <int>{};
  Timer? _regung, _schluss;

  /// Die Knöpfe unter den Sätzen. Mit Tasten führt derselbe Satz ein zweites Mal hierher, ein drittes Mal hört man ihn wieder.
  final _knoepfe = FocusNode(debugLabel: 'Verhör: Knöpfe', canRequestFocus: false, skipTraversal: true);
  bool _warUnten = false;

  /// Die Person sagt den Satz; nach gut der Hälfte verrät sie sich, wenn er nicht stimmt.
  void _hoere(int i, Behauptung b) {
    if (_satz == i && !_warUnten && FokusRahmen.sichtbar) {
      if (MFokus.hauptknopf(_knoepfe, szene: false) case final knopf?) {
        _warUnten = true;
        return FokusRahmen.waehle(knopf);
      }
    }
    _warUnten = false;
    final wer = widget.verhoer.person, dauer = widget.stimme?.dauer(wer, b.text) ?? Kapitelstimme.lesezeit(b.text);
    _regung?.cancel();
    _schluss?.cancel();
    unawaited(widget.stimme?.sprich(wer, b.text));
    setState(() => _satz = _klingt = i);
    if (b.bricht.isNotEmpty) {
      _regung = Timer(dauer * 0.55, () {
        Haptics.light();
        Kapitelton.regung(wer);
        setState(() {
          _zucken++;
          _bemerkt.add(i);
        });
      });
    }
    _schluss = Timer(dauer, () => setState(() => _klingt = null));
  }

  void _dann(void Function(int satz) was, int satz) {
    _regung?.cancel();
    _schluss?.cancel();
    widget.stimme?.stopp();
    _klingt = null;
    was(satz);
  }

  // --- Die Karte in der Hand ---------------------------------------------------------

  late final _flug = AnimationController(vsync: this)..addListener(_fliege);
  late final Map<String, Herkunft> _herkunft = herkunftVon(widget.stand.kapitel);
  final _blick = ValueNotifier<Offset?>(null);
  final _ort = ValueNotifier<({Offset mitte, double neigung, double groesse})>((mitte: Offset.zero, neigung: 0, groesse: 1));
  final _saetze = [for (var i = 0; i < 6; i++) GlobalKey()];

  /// Angetippt zum Lesen; [_gezogen] hängt am Finger, [_ueber] ist der Satz darunter.
  String? _karte, _gezogen;
  int? _ueber;
  bool _gibt = false;
  Offset _griff = Offset.zero, _von = Offset.zero, _nach = Offset.zero, _gesicht = Offset.zero;
  late var _start = _ort.value;

  Offset _lokal(Offset global) => (context.findRenderObject()! as RenderBox).globalToLocal(global);

  void _hebe(String id, Offset finger, Offset mitte) {
    if (_gibt || !mounted) return;
    _flug.stop();
    _von = _lokal(mitte);
    _griff = _von - _lokal(finger);
    _ort.value = (mitte: _von, neigung: 0, groesse: 1.05);
    Haptics.light();
    setState(() => _gezogen = id);
    widget.onHalten?.call(id, null);
  }

  void _ziehe(Offset finger, Offset delta) {
    if (_gezogen == null || _gibt || !mounted) return;
    final wo = _lokal(finger);
    _ort.value = (mitte: wo + _griff, neigung: (_ort.value.neigung * 0.8 + delta.dx * 0.012).clamp(-0.28, 0.28), groesse: 1.05);
    final d = wo - _gesicht;
    _blick.value = Offset((d.dx / 260).clamp(-1.1, 1.1), (d.dy / 300).clamp(-0.5, 1.0));
    // Es zählt, wo der Finger ist, oder die Oberkante der Karte, die man dabei sieht.
    final ueber = _satzUnter(finger) ?? _satzUnter(finger + const Offset(0, -46));
    if (ueber == _ueber) return;
    if (ueber != null) Haptics.selection();
    setState(() => _ueber = ueber);
    widget.onHalten?.call(_gezogen, ueber);
  }

  int? _satzUnter(Offset global) {
    for (final (i, k) in _saetze.indexed) {
      final feld = k.currentContext?.findRenderObject();
      if (feld is RenderBox && feld.hasSize && (Offset.zero & feld.size).inflate(4).contains(feld.globalToLocal(global))) return i;
    }
    return null;
  }

  void _lassLos(Velocity v) {
    if (_gezogen == null || _gibt || !mounted) return;
    _blick.value = null;
    final i = _ueber;
    if (i == null) {
      widget.onHalten?.call(_karte, null);
      return _fliegeNach(_von, 260);
    }
    _knalle(i);
  }

  /// Die Karte schlägt auf den Satz.
  void _knalle(int satz) {
    final feld = _saetze[satz].currentContext!.findRenderObject()! as RenderBox;
    _gibt = true;
    Klang.instanz.spiele('karte');
    _fliegeNach(_lokal(feld.localToGlobal(feld.size.center(Offset.zero))), 190);
  }

  void _fliegeNach(Offset nach, int ms) {
    _nach = nach;
    _start = _ort.value;
    _flug
      ..duration = MBewegung.ruhig(context) ? Duration.zero : Duration(milliseconds: ms)
      ..forward(from: 0).whenComplete(_gelandet);
  }

  void _fliege() {
    final t = (_gibt ? Curves.easeInCubic : Curves.easeOutCubic).transform(_flug.value);
    _ort.value = (mitte: Offset.lerp(_start.mitte, _nach, t)!, neigung: _start.neigung * (1 - t) + (_gibt ? -0.05 * t : 0), groesse: _start.groesse + ((_gibt ? 0.72 : 1) - _start.groesse) * t);
  }

  void _gelandet() {
    if (!mounted) return;
    final id = _gezogen, satz = _ueber;
    if (_gibt && id != null && satz != null) {
      Haptics.medium();
      _dann((i) => widget.onBeleg!(i, id), satz);
      if (!mounted) return;
    }
    setState(() {
      _gibt = false;
      _gezogen = _ueber = null;
    });
  }

  @override
  void dispose() {
    _regung?.cancel();
    _schluss?.cancel();
    _knoepfe.dispose();
    _flug.dispose();
    _blick.dispose();
    _ort.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final platz = MediaQuery.sizeOf(context).height >= 560 && MediaQuery.textScalerOf(context).scale(10) <= 15;
    return platz && widget.onBeleg != null && !MediaQuery.accessibleNavigationOf(context) ? _unterDerLampe(context) : _alsListe(context);
  }

  Widget _unterDerLampe(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final v = widget.verhoer, look = widget.sprecher.look, farbe = sprecherFarbe(look);
    final st = widget.stand.verhoerStand(v);
    final r = v.runden[st.runde];
    final hilfeId = 'verhoer:${v.id}.${st.runde}', hilfe = widget.stand.hilfenGelesen(hilfeId) > 0;
    final satz = _satz != null && _satz! < r.behauptungen.length ? _satz : null;
    final karte = _karte == null ? null : widget.stand.fakt(_karte!);
    final sagen = MediaQuery.disableAnimationsOf(context);
    return MFokusFang(
      onZurueck: widget.onZu,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          // Auf niedrigen Bildschirmen (Laptop, Browser mit Leisten) rückt alles etwas zusammen.
          final flach = breit && h < 820;
          final mass = breit ? 1.02 : 0.84;
          final hand = (breit ? 172.0 : (h * 0.155).clamp(92.0, 132.0)) + rand.bottom;
          final figur = breit ? math.min(h * 0.78, w * 0.46) : math.min(w * 1.12, h * 0.47);
          final x = breit ? w * 0.73 : w * 0.5;
          final platz = Rect.fromLTWH(x - figur / 2, breit ? h - hand * 0.72 - figur : rand.top + h * 0.085, figur, figur);
          _gesicht = Offset(x, platz.top + figur * 0.42);
          final kopf = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MSignalstrich(farbe: farbe),
              const SizedBox(height: 10),
              Semantics(header: true, child: MGanzeWorte(v.titel, minimum: 20, stil: s.titel.copyWith(fontSize: flach ? 46 : (breit ? 60 : 32), height: 1.02, shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 14)]))),
              const SizedBox(height: MMass.s8),
              Wrap(
                spacing: MMass.s16,
                runSpacing: MMass.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [Text(l.ermittlung_runde(st.runde + 1, v.runden.length), style: s.marke), Restleiste(rest: st.geduld, gesamt: v.geduld, semantik: l.ermittlung_geduld(st.geduld, v.geduld))],
              ),
            ],
          );
          final liste = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: RollFlaeche(
                  padding: EdgeInsets.fromLTRB(breit ? 56 : MMass.s16, MMass.s12, breit ? 24 : MMass.s16, MMass.s8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (i, b) in r.behauptungen.indexed)
                        Padding(
                          key: _saetze[i],
                          padding: EdgeInsets.only(bottom: breit && !flach ? 14 : 8, left: breit ? (r.behauptungen.length - 1 - i) * 22 : 0),
                          child: Satzstreifen(
                            key: ValueKey('satz-$i'),
                            text: zitat(l, b.text),
                            unter: [
                              if (sagen && _bemerkt.contains(i)) l.ermittlung_blick,
                              if (st.gehoert.contains(i)) ...b.mehr.map((z) => z.text),
                            ].join(' ').nichtLeer,
                            farbe: farbe,
                            klingt: _klingt == i,
                            gewaehlt: satz == i,
                            getroffen: _ueber == i,
                            wartet: _gezogen != null,
                            andere: [for (final m in widget.mit) if (m.karte?.satz == i) m],
                            breit: breit && !flach,
                            onTap: () => _hoere(i, b),
                          ),
                        ),
                      if (hilfe) HilfeSatz(r.hilfe),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: breit ? 56 : MMass.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Erst steht da, was zu tun ist, dann, was auf der angetippten Karte steht.
                    if (karte != null || satz == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: MMass.s8),
                        child: AnimatedSwitcher(
                          duration: MBewegung.schnell(context),
                          layoutBuilder: mBlendstapel,
                          child: Passtext(
                            karte == null ? (FokusRahmen.sichtbar ? l.ermittlung_verhoer_tasten : l.ermittlung_verhoer_hand) : (karte.text.isEmpty ? karte.titel : karte.text),
                            key: ValueKey(_karte),
                            stufen: flach ? const [(17, 4), (15.5, 5)] : (breit ? const [(19, 4), (17, 5)] : const [(16, 3), (14.5, 5), (13.5, 7)]),
                            stil: s.text.copyWith(height: 1.28, color: karte == null ? f.papierLeise : f.papier),
                          ),
                        ),
                      ),
                    Focus.withExternalFocusNode(
                      focusNode: _knoepfe,
                      child: Wrap(
                        spacing: MMass.s8,
                        runSpacing: MMass.s8,
                        children: [
                          if (satz != null) MKnopf(text: l.ermittlung_widersprechen, onPressed: () => karte == null ? _dann(widget.onWidersprechen, satz) : _spiele(karte.id, satz)),
                          if (satz != null && r.behauptungen[satz].mehr.isNotEmpty) MKnopf(text: l.ermittlung_nachhaken, art: MKnopfArt.zweit, onPressed: () => _dann(widget.onNachhaken, satz)),
                          if (!hilfe) MKnopf(text: widget.stand.siegelHeil ? l.siegel_hilfe : l.ermittlung_hilfe, art: MKnopfArt.leise, onPressed: () => widget.stand.hilfGelesen(hilfeId)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(child: ColoredBox(color: Color.lerp(f.grund, Colors.black, 0.3)!.withValues(alpha: 0.72))),
              Verhoerlampe(x: x, gesicht: _gesicht.dy, weite: figur, unruhig: st.geduld * 3 <= v.geduld, teil: Lampenteil.schirm),
              Positioned.fromRect(
                rect: platz,
                child: ExcludeSemantics(
                  child: LebendesPortrait(look: look, size: figur, stimmung: verhoerStimmung(widget.stand, v), spricht: _klingt != null, zucken: _zucken, schaut: _blick, kante: farbe, accent: farbe),
                ),
              ),
              Verhoerlampe(x: x, gesicht: _gesicht.dy, weite: figur, unruhig: st.geduld * 3 <= v.geduld, teil: Lampenteil.licht),
              if (!breit) Positioned(left: MMass.s20, top: rand.top + MMass.s16, width: w - MMass.s20 - 64, child: kopf),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: breit ? hand + 70 : h * 0.56,
                child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment(0, breit ? 0.4 : -0.1), colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.93)])))),
              ),
              if (breit)
                // Die Sätze beginnen unter der Überschrift, wie viele Zeilen sie auch braucht.
                Positioned(
                  left: 0,
                  right: w * 0.48,
                  top: rand.top + MMass.s32,
                  bottom: hand + (flach ? 18 : 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(padding: const EdgeInsets.only(left: 56, right: MMass.s20), child: kopf),
                      const SizedBox(height: MMass.s8),
                      Expanded(child: liste),
                    ],
                  ),
                )
              else
                Positioned(left: 0, right: 0, top: h * 0.4, bottom: hand + 10, child: liste),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: hand,
                child: AnimatedOpacity(
                  duration: MBewegung.schnell(context),
                  opacity: _gezogen == null ? 1 : 0.55,
                  child: Beweishand(
                    stand: widget.stand,
                    sprecher: widget.leute ?? (_) => null,
                    mass: mass,
                    gewaehlt: _karte,
                    gezogen: _gezogen,
                    onTippen: _nimm,
                    onHeben: _hebe,
                    onZiehen: _ziehe,
                    onLassen: _lassLos,
                  ),
                ),
              ),
              if (widget.mit.isNotEmpty)
                Positioned(
                  right: breit ? MMass.s32 : MMass.s12,
                  top: rand.top + (breit ? 96 : 124),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final m in widget.mit) Beisitzer(m, stand: widget.stand, herkunft: _herkunft, sprecher: widget.leute ?? (_) => null, breit: breit, onNimm: (id) => _karte == id ? null : _nimm(id)),
                    ],
                  ),
                ),
              if (_gezogen case final id? when widget.stand.fakt(id) != null)
                IgnorePointer(
                  child: ValueListenableBuilder(
                    valueListenable: _ort,
                    child: Handkarte(widget.stand.fakt(id)!, stand: widget.stand, herkunft: _herkunft, sprecher: widget.leute ?? (_) => null, mass: mass, hell: true),
                    builder: (context, o, kind) => Stack(
                      children: [
                        Positioned(
                          left: o.mitte.dx - 78 * mass,
                          top: o.mitte.dy - Handkarte.hoehe(widget.stand.fakt(id)!, _herkunft, mass) / 2,
                          child: Opacity(opacity: _ueber == null || _gibt ? 1 : 0.86, child: Transform.rotate(angle: o.neigung, child: Transform.scale(scale: o.groesse, child: kind))),
                        ),
                      ],
                    ),
                  ),
                ),
              Positioned(top: rand.top + (breit ? MMass.s20 : MMass.s8), right: breit ? MMass.s20 : MMass.s8, child: ZuKnopf(onZu: widget.onZu)),
            ],
          );
        },
      ),
    );
  }

  /// Holt eine Karte nach vorn oder legt sie zurück.
  void _nimm(String id) {
    Klang.instanz.spiele('karte', laut: 0.4);
    setState(() => _karte = _karte == id ? null : id);
    widget.onHalten?.call(_karte, null);
  }

  /// Karte und Satz sind gewählt: Sie fliegt aus der Hand hinauf.
  void _spiele(String id, int satz) {
    if (_gibt) return;
    final groesse = (context.findRenderObject()! as RenderBox).size;
    _ort.value = (mitte: Offset(groesse.width / 2, groesse.height - 40), neigung: 0, groesse: 1);
    setState(() {
      _gezogen = id;
      _ueber = satz;
    });
    _knalle(satz);
  }

  /// Für Bildschirmleser, sehr große Schrift und niedrige Fenster.
  Widget _alsListe(BuildContext context) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final v = widget.verhoer;
    final st = widget.stand.verhoerStand(v);
    final r = v.runden[st.runde];
    final hilfeId = 'verhoer:${v.id}.${st.runde}';
    final satz = _satz != null && _satz! < r.behauptungen.length ? _satz : null;
    // Wer das Gesicht nicht sieht oder Bewegung abgeschaltet hat, bekommt es gesagt.
    final sagen = MediaQuery.disableAnimationsOf(context) || MediaQuery.accessibleNavigationOf(context);
    return ErmittlungsFenster(
      titel: v.titel,
      look: widget.sprecher.look,
      stimmung: verhoerStimmung(widget.stand, v),
      spricht: _klingt != null,
      zucken: _zucken,
      onZu: widget.onZu,
      oben: Padding(
        padding: const EdgeInsets.only(top: MMass.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: MMass.s16,
              runSpacing: MMass.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.ermittlung_runde(st.runde + 1, v.runden.length), style: s.marke),
                Restleiste(rest: st.geduld, gesamt: v.geduld, semantik: l.ermittlung_geduld(st.geduld, v.geduld)),
              ],
            ),
            const SizedBox(height: MMass.s4),
            Text(l.ermittlung_verhoer_anleitung, style: s.leise.copyWith(fontSize: 16)),
          ],
        ),
      ),
      kinder: [
        for (final (i, b) in r.behauptungen.indexed)
          WahlZeile(
            key: ValueKey('satz-$i'),
            zitat(l, b.text),
            icon: _klingt == i ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
            gewaehlt: satz == i,
            stil: s.erzaehler,
            unter: [
              if (sagen && _bemerkt.contains(i)) l.ermittlung_blick,
              if (st.gehoert.contains(i)) ...b.mehr.map((z) => z.text),
            ].join(' ').nichtLeer,
            onTap: () => _hoere(i, b),
          ),
        if (widget.stand.hilfenGelesen(hilfeId) > 0) HilfeSatz(r.hilfe),
      ],
      knoepfe: [
        if (widget.stand.hilfenGelesen(hilfeId) == 0) MKnopf(text: widget.stand.siegelHeil ? l.siegel_hilfe : l.ermittlung_hilfe, art: MKnopfArt.leise, onPressed: () => widget.stand.hilfGelesen(hilfeId)),
        MKnopf(text: l.ermittlung_nachhaken, art: MKnopfArt.zweit, onPressed: satz == null || r.behauptungen[satz].mehr.isEmpty ? null : () => _dann(widget.onNachhaken, satz)),
        Focus.withExternalFocusNode(focusNode: _knoepfe, child: MKnopf(text: l.ermittlung_widersprechen, icon: Icons.gavel_rounded, onPressed: satz == null ? null : () => _dann(widget.onWidersprechen, satz))),
      ],
    );
  }
}

extension on String {
  String? get nichtLeer => isEmpty ? null : this;
}

/// Ein Satz im Verhör: antippen lässt ihn sprechen, ein Beweis darauf widerspricht ihm.
class Satzstreifen extends StatelessWidget {
  const Satzstreifen({super.key, required this.text, this.unter, required this.farbe, required this.klingt, required this.gewaehlt, required this.getroffen, required this.wartet, this.andere = const [], required this.breit, required this.onTap});
  final String text;
  final String? unter;

  /// Farbe der Person, die ihn sagt.
  final Color farbe;
  final bool klingt, gewaehlt;

  /// Eine Karte schwebt darüber; [wartet], solange überhaupt eine unterwegs ist.
  final bool getroffen, wartet;

  /// Wer aus der Runde gerade eine Karte über diesen Satz hält.
  final List<Mitspieler> andere;
  final bool breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final schrift = getroffen ? f.signalAuf : f.papier;
    return Semantics(
      button: true,
      selected: gewaehlt,
      child: AnimatedScale(
        scale: getroffen ? 1.03 : 1,
        duration: MBewegung.schnell(context),
        child: AnimatedContainer(
          duration: MBewegung.schnell(context),
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: getroffen ? f.signal : Color.lerp(f.flaecheHoch, farbe, gewaehlt ? 0.34 : 0.1)!.withValues(alpha: 0.95),
            shape: MSchraege(schraege: breit ? 18 : 13, side: BorderSide(color: getroffen ? f.signalAuf : (andere.isNotEmpty ? rundenFarbe(andere.first.farbe) : gewaehlt ? farbe : Colors.white.withValues(alpha: wartet ? 0.5 : 0.16)), width: getroffen || gewaehlt || andere.isNotEmpty ? 2 : 1)),
            shadows: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: getroffen ? 22 : 10, offset: const Offset(0, 6))],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: breit ? 72 : 52),
                child: Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: breit ? 20 : 12, right: breit ? 16 : 10),
                      child: Icon(getroffen ? Icons.gavel_rounded : (klingt ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded), size: breit ? 30 : 24, color: getroffen ? schrift : Color.lerp(farbe, Colors.white, 0.35)),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(0, breit ? 12 : 8, breit ? 34 : 24, breit ? 13 : 9),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (getroffen) Text(l.ermittlung_widersprechen, style: s.marke.copyWith(color: schrift, fontSize: breit ? 17 : 14)),
                            Text(text, style: s.erzaehler.copyWith(fontSize: breit ? 25 : 18, height: 1.2, color: schrift)),
                            if (unter case final u?) Padding(padding: const EdgeInsets.only(top: 4), child: Text(u, style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.25, color: schrift.withValues(alpha: 0.78)))),
                          ],
                        ),
                      ),
                    ),
                    for (final m in andere) Padding(padding: EdgeInsets.only(right: breit ? 26 : 18), child: RundenBild(look: m.look, farbe: m.farbe, groesse: breit ? 40 : 32)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Jemand aus der Runde sitzt mit im Verhör. Hält die Person einen Beweis hoch, liegt er neben ihr;
/// antippen nimmt dieselbe Karte in die eigene Hand.
class Beisitzer extends StatelessWidget {
  const Beisitzer(this.wer, {super.key, required this.stand, required this.herkunft, required this.sprecher, required this.breit, required this.onNimm});
  final Mitspieler wer;
  final ErmittlungsStand stand;
  final Map<String, Herkunft> herkunft;
  final Sprecher? Function(String wer) sprecher;
  final bool breit;
  final ValueChanged<String> onNimm;

  @override
  Widget build(BuildContext context) {
    final fakt = switch (wer.karte) { null => null, final k => stand.fakt(k.fakt) };
    final l = L.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: MBewegung.normal(context),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (kind, a) => FadeTransition(opacity: a.drive(CurveTween(curve: const Interval(0, 0.5))), child: SlideTransition(position: a.drive(Tween(begin: const Offset(0.5, 0), end: Offset.zero)), child: kind)),
            child: fakt == null
                ? const SizedBox.shrink()
                : Semantics(
                    key: ValueKey(fakt.id),
                    button: true,
                    label: l.gemeinsam_zeigt(wer.name, fakt.titel),
                    excludeSemantics: true,
                    child: MTipp(
                      key: ValueKey('nimm-${fakt.id}'),
                      onTap: () => onNimm(fakt.id),
                      child: Transform.rotate(angle: -0.07, child: Handkarte(fakt, stand: stand, herkunft: herkunft, sprecher: sprecher, mass: breit ? 0.72 : 0.46, hell: true)),
                    ),
                  ),
          ),
          const SizedBox(width: MMass.s8),
          Semantics(label: wer.name, excludeSemantics: true, child: RundenBild(look: wer.look, farbe: wer.farbe, groesse: breit ? 60 : 44, zeichen: fakt == null ? null : Icons.pan_tool_alt_rounded)),
        ],
      ),
    );
  }
}

/// Der Augenblick, in dem ein Satz platzt: Er steht groß da, wird durchgestrichen, der Beleg
/// schlägt darunter auf und die Person erschrickt.
class WiderlegtMoment extends StatefulWidget {
  const WiderlegtMoment({super.key, required this.satz, required this.beleg, required this.sprecher, required this.onFertig});
  final String satz;
  final Fakt beleg;
  final Sprecher sprecher;
  final VoidCallback onFertig;

  @override
  State<WiderlegtMoment> createState() => _WiderlegtMomentState();
}

class _WiderlegtMomentState extends State<WiderlegtMoment> with SingleTickerProviderStateMixin {
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..addListener(_schlag);
  bool _geschlagen = false;

  void _schlag() {
    if (_geschlagen || _lauf.value < 0.62) return;
    _geschlagen = true;
    Haptics.heavy();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lauf.isAnimating || _lauf.isCompleted) return;
    MediaQuery.disableAnimationsOf(context) ? _lauf.value = 1 : _lauf.forward();
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  void _weiter() => _lauf.value < 0.9 ? _lauf.value = 1 : widget.onFertig();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    return AnimatedBuilder(
      animation: _lauf,
      builder: (context, _) {
        double zwischen(double a, double b, [Curve c = Curves.easeOutCubic]) => c.transform(((_lauf.value - a) / (b - a)).clamp(0.0, 1.0));
        final strich = zwischen(0.18, 0.46, Curves.easeInOutCubic), beleg = zwischen(0.44, 0.64, Curves.easeOutBack), wort = zwischen(0.56, 0.7, Curves.easeInCubic);
        // Beim Aufschlag wackelt das Bild kurz nach.
        final nach = _lauf.value > 0.7 && _lauf.value < 1 ? math.sin((_lauf.value - 0.7) * 95) * (1 - _lauf.value) * 16 : 0.0;
        final texte = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bauchbinde(name: widget.sprecher.name, farbe: sprecherFarbe(widget.sprecher.look)),
            const SizedBox(height: MMass.s12),
            Builder(
              builder: (context) {
                final stil = s.erzaehler.copyWith(fontSize: breit ? 32 : 23, height: 1.35);
                final satz = TextSpan(text: zitat(l, widget.satz), style: DefaultTextStyle.of(context).style.merge(stil).copyWith(color: Color.lerp(f.papier, f.papierLeise, strich)));
                return CustomPaint(foregroundPainter: _Streicher(strich, f.signal, satz, MediaQuery.textScalerOf(context)), child: Text.rich(satz));
              },
            ),
            const SizedBox(height: MMass.s20),
            Opacity(
              opacity: beleg.clamp(0, 1),
              child: Transform.translate(
                offset: Offset((1 - beleg) * 90, 0),
                child: Transform.rotate(
                  angle: -0.018,
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: MBlatt(
                      echt: true,
                      child: Row(
                        children: [
                          Icon(faktZeichen(widget.beleg.art), color: MDruck.tinte, size: 24),
                          const SizedBox(width: MMass.s12),
                          Expanded(child: Text(widget.beleg.titel, style: MDruckSchrift.maschine.copyWith(fontSize: 18))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: MMass.s16),
            Opacity(
              opacity: wort.clamp(0, 1),
              child: Transform.scale(
                scale: 1 + (1 - wort) * 1.1,
                alignment: Alignment.centerLeft,
                child: Transform.rotate(
                  angle: -0.05,
                  alignment: Alignment.centerLeft,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 18)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 34, 6),
                      child: Semantics(liveRegion: true, child: Text(l.ermittlung_widerlegt.toUpperCase(), style: s.titel.copyWith(fontSize: breit ? 64 : 42, height: 1.1, color: f.signalAuf))),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
        return MFokusFang(
          onZurueck: _weiter,
          // Der Raum bleibt stehen, in dem verhört wird: dieselbe Dunkelheit und dieselbe Lampe wie im Verhör.
          child: Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(child: ColoredBox(color: Color.lerp(f.grund, Colors.black, 0.3)!.withValues(alpha: 0.72))),
              const Verhoerlampe.dahinter(),
              Transform.translate(
                offset: Offset(nach, nach * 0.4),
                child: MFilmszene(
                  durchsichtig: true,
                  onTippen: _weiter,
                  figuren: ExcludeSemantics(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        // Wer verhört wird, bleibt sitzen, wo die Lampe hängt.
                        final gross = breit ? (box.maxHeight * 0.95).clamp(80.0, 620.0) : (box.maxHeight * 0.98).clamp(60.0, box.maxWidth * 1.02);
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: box.maxWidth * (breit ? Verhoerlampe.mitteBreit : 0.5) - gross / 2,
                              bottom: 0,
                              child: LebendesPortrait(look: widget.sprecher.look, size: gross, stimmung: strich > 0.4 ? PortraitStimmung.erschrocken : PortraitStimmung.misstrauisch, kante: f.signal, accent: f.signal),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  text: texte,
                  aktionen: [MKnopf(text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, onPressed: _weiter)],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Ein roter Strich, der sich Zeile für Zeile durch den Satz zieht.
class _Streicher extends CustomPainter {
  const _Streicher(this.weit, this.farbe, this.satz, this.schrift);
  final double weit;
  final Color farbe;
  final TextSpan satz;
  final TextScaler schrift;

  @override
  void paint(Canvas canvas, Size size) {
    if (weit <= 0) return;
    final text = TextPainter(text: satz, textDirection: TextDirection.ltr, textScaler: schrift)..layout(maxWidth: size.width);
    final zeilen = text.computeLineMetrics();
    var rest = weit * zeilen.fold(0.0, (summe, z) => summe + z.width);
    final stift = Paint()
      ..color = farbe
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    for (final (i, z) in zeilen.indexed) {
      if (rest <= 0) break;
      final bis = math.min(rest, z.width), mitte = z.baseline - z.ascent * 0.3, schwung = i.isEven ? 1 : -1;
      canvas.drawPath(
        Path()
          ..moveTo(z.left - 7, mitte + 4 * schwung)
          ..quadraticBezierTo(z.left + bis * 0.5, mitte - 5 * schwung, z.left + bis + 6, mitte - 2 * schwung),
        stift,
      );
      rest -= z.width;
    }
    text.dispose();
  }

  @override
  bool shouldRepaint(_Streicher alt) => alt.weit != weit || alt.farbe != farbe || alt.satz != satz || alt.schrift != schrift;
}
