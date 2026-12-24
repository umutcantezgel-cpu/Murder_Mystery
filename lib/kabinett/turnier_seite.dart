import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../handgriffe/bild/geraet.dart';
import '../handgriffe/bild/stift.dart';
import '../handgriffe/handgriff_szene.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'schrank.dart';
import 'spieltisch.dart' show stempelTinte, stempelWort;
import 'turnier.dart';
import 'verschicken.dart';
import 'werkstatt.dart';

/// Das Rätselturnier: aufstellen, Schublade aussuchen, reihum lösen, Siegerehrung.
class TurnierSeite extends StatefulWidget {
  const TurnierSeite({super.key, required this.werkstatt, required this.onZu, this.saat});

  final Werkstatt werkstatt;
  final VoidCallback onZu;

  /// Nur für Tests: immer dasselbe Turnier.
  final int? saat;

  @override
  State<TurnierSeite> createState() => TurnierSeiteState();
}

/// Ein Platz in der Aufstellung.
class _Platz {
  _Platz(this.gast, String name) : name = TextEditingController(text: name);
  String gast;
  final TextEditingController name;
}

class TurnierSeiteState extends State<TurnierSeite> {
  static const _hoechstens = 6, _rundenWahl = [3, 5, 7], _stufen = [1, 3, 4];

  late final List<_Platz> _plaetze = [for (final g in _gaeste.take(2)) _Platz(g, _name(g))];
  int _runden = 3, _stufe = 1;
  Turnier? turnier;

  /// Läuft gerade eine Aufgabe? Sonst wartet das Gerät darauf, weitergereicht zu werden.
  Stopwatch? _uhr;
  Object? _spielstand;

  /// Zählt die Züge, damit jeder einen frischen Tisch bekommt.
  int _zug = 0;

  Werkstatt get _w => widget.werkstatt;
  late final List<String> _gaeste = _w.leute.keys.toList();
  String _name(String gast) => _w.leute[gast]!.name;

  @override
  void dispose() {
    for (final p in _plaetze) {
      p.name.dispose();
    }
    super.dispose();
  }

  // --- Aufstellen ---

  String? _frei([String? nach]) {
    final besetzt = {for (final p in _plaetze) p.gast}, i = nach == null ? 0 : _gaeste.indexOf(nach) + 1;
    return [..._gaeste.skip(i), ..._gaeste.take(i)].where((g) => !besetzt.contains(g)).firstOrNull;
  }

  /// Das nächste freie Gesicht. Wer keinen eigenen Namen hat, heißt auch gleich so.
  void _tausche(_Platz p) {
    final neu = _frei(p.gast);
    if (neu == null) return;
    setState(() {
      if (p.name.text.trim() == _name(p.gast)) p.name.text = _name(neu);
      p.gast = neu;
    });
  }

  void _los() {
    FocusManager.instance.primaryFocus?.unfocus();
    Klang.instanz.spiele('schublade', laut: 0.7);
    setState(() {
      turnier = Turnier(
        leute: [for (final p in _plaetze) Mitspieler(p.gast, p.name.text.trim().isEmpty ? _name(p.gast) : p.name.text.trim())],
        runden: _runden,
        stufe: _stufe,
        arten: _w.frische,
        saat: widget.saat ?? math.Random().nextInt(1 << 30),
      );
      _uhr = null;
    });
  }

  // --- Spielen ---

  void _waehle(String art) {
    Klang.instanz.spiele('schublade', laut: 0.7);
    setState(() => turnier!.waehle(art));
  }

  void _beginne() => setState(() {
    _uhr = Stopwatch()..start();
    _spielstand = null;
    _zug++;
  });

  void _fertig(int guete) {
    final sekunden = math.max(1, _uhr!.elapsed.inSeconds);
    Klang.instanz.spiele(guete > 0 ? 'stempel' : 'blatt', laut: 0.9);
    setState(() {
      turnier!.fertig((guete: guete, sekunden: sekunden));
      _uhr = null;
    });
  }

  Future<void> _gibAuf() async {
    final l = L.of(context), zug = _zug;
    final ja = await frageKarteikarte(
      context,
      titel: l.kab_turnier_aufgeben,
      text: l.kab_turnier_aufgeben_text(turnier!.spieler.name),
      ja: l.kab_turnier_ja,
      nein: l.kab_turnier_doch,
      gefaehrlich: true,
    );
    if (ja && mounted && _uhr != null && zug == _zug) _fertig(0);
  }

  /// Zurück: aus einer Aufgabe heraus gibt man auf, sonst endet das Turnier.
  Future<void> zurueck() async {
    final t = turnier;
    if (_uhr != null) return _gibAuf();
    if (t == null || t.phase == TurnierPhase.ende) return widget.onZu();
    final l = L.of(context);
    final ja = await frageKarteikarte(
      context,
      titel: l.kab_turnier_abbruch,
      text: l.kab_turnier_abbruch_text,
      ja: l.kab_turnier_abbruch_ja,
      nein: l.kab_turnier_doch,
      gefaehrlich: true,
    );
    if (ja && mounted) widget.onZu();
  }

  @override
  Widget build(BuildContext context) {
    final t = turnier;
    if (t == null) return _aufstellung(context);
    return switch (t.phase) {
      TurnierPhase.aussuchen => _aussuchen(context, t),
      TurnierPhase.spielen => _uhr == null ? _uebergabe(context, t) : _aufgabe(context, t),
      TurnierPhase.stand => _stand(context, t),
      TurnierPhase.ende => _ende(context, t),
    };
  }

  Widget _seite({String? marke, required String titel, String? text, required List<Widget> knoepfe, required Widget child}) => Scaffold(
    backgroundColor: MFarben.von(context).grund,
    body: Stack(
      children: [
        MRahmen(marke: marke, titel: titel, untertitel: text, aktionen: knoepfe, child: child),
        Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: () => unawaited(zurueck()))),
      ],
    ),
  );

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    final ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15);
    Widget wahl<T>(List<(T, String)> was, T jetzt, ValueChanged<T> setze) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (wert, wort) in was)
          Semantics(
            selected: wert == jetzt,
            child: MKnopf(key: ValueKey('turnier-$wert'), text: wort, art: wert == jetzt ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => setState(() => setze(wert))),
          ),
      ],
    );
    return _seite(
      titel: l.kab_turnier,
      text: l.kab_turnier_text,
      knoepfe: [MKnopf(key: const ValueKey('turnier-los'), text: l.kab_turnier_los, icon: Icons.flag_rounded, onPressed: _los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.kab_turnier_wer, style: ueber),
          const SizedBox(height: MMass.s12),
          LayoutBuilder(
            builder: (context, box) {
              final spalten = box.maxWidth > 760 ? 3 : 2, b = (box.maxWidth - (spalten - 1) * 12) / spalten;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final p in _plaetze) SizedBox(key: ObjectKey(p), width: b, child: _platz(context, p, b)),
                  if (_plaetze.length < _hoechstens)
                    SizedBox(
                      width: b,
                      child: Semantics(
                        button: true,
                        label: l.kab_turnier_dazu,
                        excludeSemantics: true,
                        onTap: _dazu,
                        child: MTipp(
                          key: const ValueKey('turnier-dazu'),
                          onTap: _dazu,
                          child: Container(
                            height: b * 0.86 + 62,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(border: Border.all(color: f.linieStark, width: 2), borderRadius: BorderRadius.circular(MMass.r6)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [Icon(Icons.person_add_alt_1_rounded, size: 40, color: f.akzent), const SizedBox(height: 8), Text(l.kab_turnier_dazu, style: s.text.copyWith(fontSize: breit ? 20 : 17))],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: MMass.s24),
          Text(l.kab_turnier_runden, style: ueber),
          const SizedBox(height: MMass.s8),
          wahl([for (final n in _rundenWahl) (n, '$n')], _runden, (n) => _runden = n),
          const SizedBox(height: MMass.s20),
          Text(l.kab_turnier_schwer, style: ueber),
          const SizedBox(height: MMass.s8),
          wahl([(_stufen[0] * 10, l.kab_turnier_leicht), (_stufen[1] * 10, l.kab_turnier_mittel), (_stufen[2] * 10, l.kab_turnier_hart)], _stufe * 10, (n) => _stufe = n ~/ 10),
          const SizedBox(height: MMass.s16),
          Text(l.kab_turnier_dauer(_plaetze.length * _runden * const {1: 2, 3: 3, 4: 4}[_stufe]!), style: s.text.copyWith(fontSize: breit ? 20 : 17, color: f.akzentHell)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  void _dazu() {
    final g = _frei();
    if (g != null) setState(() => _plaetze.add(_Platz(g, _name(g))));
  }

  Widget _platz(BuildContext context, _Platz p, double b) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    OutlineInputBorder linie(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(3), borderSide: BorderSide(color: c, width: w));
    return Column(
      children: [
        Stack(
          children: [
            Semantics(
              button: true,
              label: l.kab_turnier_gesicht(p.name.text),
              excludeSemantics: true,
              onTap: () => _tausche(p),
              child: MTipp(onTap: () => _tausche(p), child: _Gesicht(_w, p.gast, breite: b, hoehe: b * 0.86)),
            ),
            if (_plaetze.length > 2)
              Positioned(
                left: 2,
                top: 2,
                child: IconButton(
                  tooltip: l.kab_turnier_weg(p.name.text),
                  style: IconButton.styleFrom(backgroundColor: f.grund.withValues(alpha: 0.75)),
                  icon: Icon(Icons.close_rounded, color: f.papier),
                  onPressed: () => setState(() => _plaetze.remove(p)),
                ),
              ),
            Positioned(right: 8, bottom: 8, child: IgnorePointer(child: Icon(Icons.cached_rounded, size: 22, color: f.papier.withValues(alpha: 0.8)))),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: p.name,
          maxLength: 14,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          style: s.text.copyWith(fontSize: 20, height: 1.2),
          cursorColor: f.akzent,
          onTap: () => p.name.selection = TextSelection(baseOffset: 0, extentOffset: p.name.text.length),
          decoration: InputDecoration(
            counterText: '',
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
            hintText: l.kab_turnier_name,
            filled: true,
            fillColor: f.flaeche,
            enabledBorder: linie(f.linieStark, 1.5),
            focusedBorder: linie(f.akzent, 2.5),
          ),
        ),
      ],
    );
  }

  Widget _aussuchen(BuildContext context, Turnier t) {
    final l = L.of(context), s = MSchrift.von(context), wer = t.leute[t.waehlt], breit = MRahmen.doppelseite(context);
    final erst = t.leute.every((x) => x.punkte == t.leute.first.punkte);
    return _seite(
      marke: l.kab_turnier_runde(t.runde + 1, t.runden),
      titel: l.kab_turnier_sucht(wer.name),
      text: erst ? l.kab_turnier_warum_erst(wer.name) : l.kab_turnier_warum,
      knoepfe: const [],
      child: LayoutBuilder(
        builder: (context, box) {
          final neben = box.maxWidth > 560, b = neben ? (box.maxWidth - 2 * 20) / 3 : math.min(box.maxWidth * 0.6, 230.0);
          final laden = [
            for (final (i, art) in t.auswahl.indexed)
              if (_w.fach(art) case final fach)
                Semantics(
                  key: ValueKey('turnier-lade-$i'),
                  button: true,
                  label: '${fach.name}. ${fach.text}',
                  excludeSemantics: true,
                  onTap: () => _waehle(art),
                  child: SizedBox(
                    width: neben ? b : box.maxWidth,
                    child: MTipp(
                      onTap: () => _waehle(art),
                      child: neben
                          ? Column(
                              children: [
                                Lade(name: fach.name, stand: '', dinge: [(fach.was, hexFarbe(fach.farbe))], rang: i + 1, breite: b, samen: i + 9),
                                const SizedBox(height: 10),
                                Text(fach.text, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.25)),
                              ],
                            )
                          : Row(
                              children: [
                                Lade(name: fach.name, stand: '', dinge: [(fach.was, hexFarbe(fach.farbe))], rang: i + 1, breite: box.maxWidth * 0.4, samen: i + 9),
                                const SizedBox(width: 14),
                                Expanded(child: Text(fach.text, style: s.text.copyWith(fontSize: 18, height: 1.3))),
                              ],
                            ),
                    ),
                  ),
                ),
          ];
          return Column(
            children: [
              if (!breit) Padding(padding: const EdgeInsets.only(bottom: 16), child: _Gesicht(_w, wer.gast, breite: 108, hoehe: 100)),
              Wrap(spacing: 20, runSpacing: 14, children: laden),
              const SizedBox(height: MMass.s24),
              if (breit) _Gesicht(_w, wer.gast, breite: 240, hoehe: 220),
            ],
          );
        },
      ),
    );
  }

  Widget _uebergabe(BuildContext context, Turnier t) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), wer = t.spieler, breit = MRahmen.doppelseite(context), fach = _w.fach(t.art!);
    final text = s.text.copyWith(fontSize: breit ? 21 : 17, height: 1.3);
    return _seite(
      marke: l.kab_turnier_runde(t.runde + 1, t.runden),
      titel: l.kab_turnier_dran(wer.name),
      text: l.kab_turnier_gib(wer.name),
      knoepfe: [MKnopf(key: const ValueKey('turnier-bereit'), text: l.kab_turnier_bereit, icon: Icons.timer_rounded, gross: true, onPressed: _beginne)],
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final b = math.min(box.maxWidth * 0.5, breit ? 340.0 : 190.0);
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _Gesicht(_w, wer.gast, breite: b, hoehe: b * 1.08),
                  const SizedBox(width: 18),
                  Lade(name: fach.name, stand: '', dinge: [(fach.was, hexFarbe(fach.farbe))], rang: 3, breite: b * 0.78, samen: 9),
                ],
              );
            },
          ),
          const SizedBox(height: MMass.s24),
          Text(l.kab_turnier_zusehen, textAlign: TextAlign.center, style: text),
          if (t.davor case (final p, final z))
            Padding(
              padding: const EdgeInsets.only(top: MMass.s16),
              child: Text(l.kab_turnier_davor(p.name, z.guete == 0 ? l.kab_turnier_auf_wort : stempelWort(l, z.guete), uhrzeit(z.sekunden)), textAlign: TextAlign.center, style: text.copyWith(color: f.akzentHell)),
            ),
        ],
      ),
    );
  }

  Widget _aufgabe(BuildContext context, Turnier t) {
    final a = t.aufgabe;
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: HandgriffSzene(
        key: ValueKey('turnier-$_zug'),
        szene: _w.baue(a.art, a.saat, a.stufe),
        leute: (id) => switch (_w.leute[id]) { null => null, final p => (name: p.name, rolle: p.text, look: p.look) },
        stand: _spielstand,
        onStand: (s) => _spielstand = s,
        onZurueck: () => unawaited(_gibAuf()),
        onFertig: (e) => _fertig(e.guete.clamp(1, 3)),
      ),
    );
  }

  Widget _stand(BuildContext context, Turnier t) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), letzte = t.runde + 1 >= t.runden;
    return _seite(
      marke: l.kab_turnier_runde(t.runde + 1, t.runden),
      titel: l.kab_turnier_stand,
      text: l.kab_turnier_regel,
      knoepfe: [
        MKnopf(
          key: const ValueKey('turnier-weiter'),
          text: letzte ? l.kab_turnier_zum_ende : l.kab_turnier_naechste,
          icon: letzte ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded,
          onPressed: () {
            if (letzte) Klang.instanz.spiele('erfolg', laut: 0.8);
            setState(t.weiter);
          },
        ),
      ],
      child: _Schienen(turnier: t, werkstatt: _w, schrift: s.text.copyWith(fontSize: breit ? 21 : 17, height: 1.2)),
    );
  }

  Widget _ende(BuildContext context, Turnier t) {
    final l = L.of(context), s = MSchrift.von(context), rang = t.rangfolge, breit = MRahmen.doppelseite(context), sieg = rang.first;
    final knapp = rang[1].punkte == sieg.punkte && rang[1].sekunden != sieg.sekunden;
    final text = s.text.copyWith(fontSize: breit ? 21 : 17, height: 1.3);
    return _seite(
      marke: l.kab_turnier,
      titel: l.kab_turnier_sieg(sieg.name),
      text: knapp ? l.kab_turnier_gleich(sieg.name) : l.kab_turnier_sieg_text,
      knoepfe: [
        MKnopf(key: const ValueKey('turnier-revanche'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: _los),
        Builder(
          builder: (knopf) => MKnopf(
            text: l.kab_tag_teilen,
            art: MKnopfArt.zweit,
            icon: Icons.ios_share_rounded,
            onPressed: () => unawaited(verschickeTurnier(knopf, [for (final p in rang) (p.name, p.punkte)])),
          ),
        ),
        MKnopf(text: l.kab_zum_schrank, art: MKnopfArt.leise, onPressed: widget.onZu),
      ],
      child: Column(
        children: [
          LayoutBuilder(builder: (context, box) => _Treppchen(werkstatt: _w, rang: rang.take(3).toList(), breite: math.min(box.maxWidth, 720))),
          const SizedBox(height: MMass.s20),
          for (final (i, p) in rang.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(width: 34, child: Text('${i + 1}.', style: text)),
                  Expanded(child: Text(p.name, style: text.copyWith(fontWeight: FontWeight.w700))),
                  const SizedBox(width: 12),
                  Text('${l.kab_turnier_punkte(p.punkte)} · ${uhrzeit(p.sekunden)}', style: text),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Ein Stammgast als Brustbild mit Rahmen.
class _Gesicht extends StatelessWidget {
  const _Gesicht(this.w, this.gast, {required this.breite, required this.hoehe});
  final Werkstatt w;
  final String gast;
  final double breite, hoehe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), look = w.leute[gast]!.look, k = math.max(breite, hoehe);
    return AlsBild(
      child: Container(
        width: breite,
        height: hoehe,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), color: f.flaeche),
        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.5)),
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: k,
          maxWidth: k,
          minHeight: k,
          maxHeight: k,
          child: MPortrait(look: look, groesse: k, rahmen: false, akzent: f.akzent),
        ),
      ),
    );
  }
}

/// Der Punktestand: Für jeden läuft eine Figur auf einer Messingschiene.
class _Schienen extends StatelessWidget {
  const _Schienen({required this.turnier, required this.werkstatt, required this.schrift});
  final Turnier turnier;
  final Werkstatt werkstatt;
  final TextStyle schrift;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = turnier, ruhig = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final b = box.maxWidth, kopf = b > 600 ? 74.0 : 54.0, zeile = kopf + 44;
        // Die Schiene reicht mindestens so weit, wie die Besten schon sind.
        double wo(int punkte) => 14 + (b - 28 - kopf) * punkte / t.hoechstens;
        return Stack(
          children: [
            Positioned.fill(child: AlsBild(rand: 8, child: CustomPaint(painter: _Bahnen(t.leute.length, t.hoechstens, kopf, zeile, wo)))),
            Column(
              children: [
                for (final p in t.leute)
                  Semantics(
                    label: '${p.name}. ${l.kab_turnier_punkte(p.punkte)}, +${p.dazu.last}',
                    excludeSemantics: true,
                    child: SizedBox(
                      height: zeile,
                      width: b,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 14,
                            right: 14,
                            top: 7,
                            child: Row(
                              children: [
                                Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: schrift.copyWith(fontWeight: FontWeight.w700))),
                                if (p.zuege.last.guete > 0)
                                  Container(
                                    margin: const EdgeInsets.only(right: 10),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                                    decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(2)),
                                    child: Text(uhrzeit(p.zuege.last.sekunden), style: MDruckSchrift.text.copyWith(fontSize: 16, height: 1.2, color: stempelTinte(p.zuege.last.guete))),
                                  )
                                else
                                  Padding(padding: const EdgeInsets.only(right: 10), child: Text(l.kab_turnier_auf_wort, style: schrift)),
                                Text('+${p.dazu.last}', style: schrift.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700)),
                                const SizedBox(width: 12),
                                Text('${p.punkte}', style: MSchrift.von(context).ueberschrift.copyWith(fontSize: 25, height: 1)),
                              ],
                            ),
                          ),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: ruhig ? wo(p.punkte) : wo(p.punkte - p.dazu.last), end: wo(p.punkte)),
                            duration: const Duration(milliseconds: 1100),
                            curve: Curves.easeInOutCubic,
                            builder: (context, x, bild) => Positioned(left: x, top: 34, child: bild!),
                            child: Container(
                              width: kopf,
                              height: kopf,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: f.flaeche, border: Border.all(color: const Color(0xFFE3B346), width: 2.5)),
                              clipBehavior: Clip.antiAlias,
                              child: MPortrait(look: werkstatt.leute[p.gast]!.look, groesse: kopf, rahmen: false, kreis: true),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Bahnen extends CustomPainter {
  _Bahnen(this.zahl, this.hoechstens, this.kopf, this.zeile, this.wo);
  final int zahl, hoechstens;
  final double kopf, zeile;
  final double Function(int punkte) wo;

  @override
  void paint(Canvas canvas, Size size) {
    const e = 3.4;
    canvas
      ..save()
      ..scale(e);
    final b = size.width / e;
    for (var i = 0; i < zahl; i++) {
      final stift = Stift(canvas, 31 + i), oben = i * zeile / e + 0.5, y = (i * zeile + 34 + kopf / 2) / e;
      maleHolz(stift, Path()..addRRect(RRect.fromLTRBR(0, oben, b, oben + zeile / e - 1.6, const Radius.circular(1.4))), const Color(0xFF4A2D1C), h: 1);
      maleBlech(stift, Path()..addRRect(RRect.fromLTRBR(3, y - 1.1, b - 3, y + 1.1, const Radius.circular(1.1))), const Color(0xFFB98C3E), h: 0.6);
      for (var p = 0; p <= hoechstens; p++) {
        final x = (wo(p) + kopf / 2) / e, gross = p % 5 == 0;
        canvas.drawLine(Offset(x, y + 2.2), Offset(x, y + (gross ? 6.4 : 4)), Paint()..color = Color(gross ? 0xAAE8C98A : 0x55E8C98A)..strokeWidth = gross ? 0.6 : 0.4);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Bahnen alt) => alt.zahl != zahl || alt.kopf != kopf;
}

/// Drei Stufen aus dem Holz des Schranks. Vorn in der Mitte steht, wer gewonnen hat.
class _Treppchen extends StatelessWidget {
  const _Treppchen({required this.werkstatt, required this.rang, required this.breite});
  final Werkstatt werkstatt;
  final List<Mitspieler> rang;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final plaetze = rang.length > 2 ? const [1, 0, 2] : const [1, 0], b = math.min(breite / plaetze.length, 220.0);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final i in plaetze)
          SizedBox(
            width: b,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (i == 0) const Icon(Icons.emoji_events_rounded, size: 44, color: Color(0xFFE3B346)),
                _Gesicht(werkstatt, rang[i].gast, breite: b * (i == 0 ? 0.86 : 0.7), hoehe: b * (i == 0 ? 0.86 : 0.7)),
                AlsBild(
                  rand: 6,
                  child: CustomPaint(
                    painter: _Stufenmaler(i),
                    child: SizedBox(
                      width: b,
                      height: b * const [0.78, 0.52, 0.36][i],
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: b * 0.1),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(rang[i].name, maxLines: 1, style: MDruckSchrift.hand.copyWith(fontSize: 24, height: 1.2, color: MDruck.tinte)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Stufenmaler extends CustomPainter {
  _Stufenmaler(this.platz);
  final int platz;

  @override
  void paint(Canvas canvas, Size size) {
    const e = 3.4;
    canvas
      ..save()
      ..scale(e);
    final b = size.width / e, h = size.height / e, stift = Stift(canvas, 51 + platz);
    maleHolz(stift, Path()..addRect(Rect.fromLTRB(1, 1.5, b - 1, h)), const Color(0xFF6B4128), h: 1);
    maleHolz(stift, Path()..addRRect(RRect.fromLTRBR(0, 0, b, 4, const Radius.circular(1))), const Color(0xFF80523A), h: 1);
    final schild = Rect.fromCenter(center: Offset(b / 2, h / 2 + 1.5), width: b * 0.86, height: math.min(14, h * 0.62));
    maleBlech(stift, Path()..addRRect(RRect.fromRectAndRadius(schild, const Radius.circular(1.4))), knaufFarben[3 - platz], h: 0.5);
    canvas
      ..drawRect(schild.deflate(1.4), Paint()..color = const Color(0xFFF1E6CC))
      ..restore();
  }

  @override
  bool shouldRepaint(_Stufenmaler alt) => alt.platz != platz;
}
