import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ErmittlungsFenster, ZuKnopf;
import '../ermittlung/zitat.dart';
import '../geschichte/abzeichen.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'aufstellung.dart';
import 'buehne.dart';
import 'haeuser.dart';
import 'loeser.dart';
import 'nacht.dart';
import 'tage.dart';
import 'verschicken.dart';

/// Eine Nacht zum Lösen: oben das Haus, darunter die Uhren und was die Puppen erzählen.
class KnobelSeite extends StatefulWidget {
  const KnobelSeite({super.key, required this.welt, required this.nacht, required this.titel, this.kennung, this.lernen = false, this.onWeiter, required this.onZu, this.leiste, this.fuss, this.entlastet = const {}, this.onFalsch, this.onTipp, this.onGeloest});
  final Puppenwelt welt;
  final Nacht nacht;
  final String titel;

  /// Name im Spielstand; ohne ihn werden keine Sterne aufgehoben.
  final String? kennung;

  /// Die allererste Nacht: Unter dem Haus steht, was als Nächstes zu tun ist.
  final bool lernen;
  final VoidCallback? onWeiter;
  final VoidCallback onZu;

  /// Eine Zeile unter dem Titel, und was unter der Auflösung statt der Knöpfe steht.
  final Widget? leiste, fuss;

  /// Wen man schon zu Unrecht in Verdacht hatte, wenn man zurückkommt.
  final Set<int> entlastet;
  final ValueChanged<int>? onFalsch, onTipp;
  final VoidCallback? onGeloest;

  @override
  State<KnobelSeite> createState() => _KnobelSeiteState();
}

enum _Lage { knobeln, zeigen, irrtum, geloest }

class _KnobelSeiteState extends State<KnobelSeite> {
  late final Aufstellung _a = () {
    final a = Aufstellung(widget.nacht);
    widget.entlastet.forEach(a.entlaste);
    return a..addListener(_neu);
  }();
  late Erzaehler _e;
  _Lage _lage = _Lage.knobeln;
  Set<Abzeichen> _abzeichen = const {};
  bool _regeln = false;
  int _fehler = 0, _tipps = 0, _spielt = 0;

  /// Bei einem Irrtum oder Tipp: wer es nicht war und warum.
  ({int puppe, List<Satz> saetze})? _beweis;
  Timer? _film;

  Nacht get n => widget.nacht;
  int get _sterne => math.max(1, 3 - _fehler - _tipps);

  void _neu() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _e = Erzaehler(L.of(context), widget.welt, widget.welt.haeuser[n.haus]);
  }

  @override
  void dispose() {
    _film?.cancel();
    _a.dispose();
    super.dispose();
  }

  void _tipp() {
    final t = _a.tipp();
    if (t == null) return;
    Klang.instanz.spiele('blatt', laut: 0.6);
    _tipps++;
    widget.onTipp?.call(t.puppe);
    _a.entlaste(t.puppe);
    setState(() {
      _beweis = t;
      _lage = _Lage.irrtum;
    });
  }

  void _beschuldige(int p) {
    if (p == n.dieb) return _loese();
    Klang.instanz.spiele('pech', laut: 0.6);
    Haptics.medium();
    _fehler++;
    widget.onFalsch?.call(p);
    _a.entlaste(p);
    setState(() {
      _beweis = (puppe: p, saetze: entlastung(n, p)!);
      _lage = _Lage.irrtum;
    });
  }

  void _loese() {
    Haptics.medium();
    Klang.instanz.spiele('erfolg');
    if (widget.kennung case final k?) {
      final meta = context.read<MetaStore>();
      _abzeichen = neueAbzeichen(meta, () {
        meta.merkeNacht(k, _sterne);
        if (Nachtkalender.serie(meta.naechte) >= 7) meta.setzeGeschichte(Abzeichen.lichter.tat);
      });
    }
    widget.onGeloest?.call();
    setState(() => _lage = _Lage.geloest);
    _spieleAb();
  }

  /// Der ganze Abend noch einmal, so wie er war.
  void _spieleAb() {
    _film?.cancel();
    setState(() => _spielt = 0);
    if (MBewegung.ruhig(context)) return setState(() => _spielt = Haus.zeiten - 1);
    _film = Timer.periodic(const Duration(milliseconds: 1500), (t) {
      if (_spielt >= Haus.zeiten - 1) return t.cancel();
      setState(() => _spielt++);
      Klang.instanz.spiele('figur', laut: 0.4);
    });
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || _lage != _Lage.knobeln) return KeyEventResult.ignored;
    final i = const [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4].indexOf(e.logicalKey);
    if (i < 0) return KeyEventResult.ignored;
    _a.zeit = i;
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), l = L.of(context);
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: Focus(
        autofocus: true,
        skipTraversal: true,
        onKeyEvent: _taste,
        child: MHintergrund(
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(top: rand.top),
                  child: LayoutBuilder(builder: (context, box) => breit ? _weit(context, box) : _hoch(context, box)),
                ),
              ),
              if (_regeln)
                Positioned.fill(
                  child: ErmittlungsFenster(
                    titel: l.phaus_regeln,
                    onZu: () => setState(() => _regeln = false),
                    kinder: [for (final r in [l.phaus_regel_1, l.phaus_regel_2, l.phaus_regel_3, l.phaus_regel_4]) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: Text(r, style: MSchrift.von(context).text))],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Handy: alles untereinander, nur die Sätze rollen.
  Widget _hoch(BuildContext context, BoxConstraints box) {
    final gross = MediaQuery.textScalerOf(context).scale(10) > 13;
    final kopf = _kopf(context, false);
    final b = math.min(box.maxWidth - 16, PuppenBuehne.breiteFuer(box.maxHeight * 0.5));
    final buehne = Center(child: SizedBox(width: b, child: _buehne()));
    final uhren = Padding(padding: const EdgeInsets.fromLTRB(8, 6, 8, 0), child: _uhren(34));
    if (gross) return RollFlaeche(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [kopf, buehne, uhren, _unten(context, false), const SizedBox(height: MMass.s24)]));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kopf,
        buehne,
        uhren,
        Expanded(child: RollFlaeche(key: PageStorageKey(_lage), child: Padding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + MMass.s16), child: _unten(context, false)))),
      ],
    );
  }

  /// PC: links das Haus in voller Höhe, rechts die Sätze.
  Widget _weit(BuildContext context, BoxConstraints box) {
    final b = math.min(box.maxWidth * 0.5, PuppenBuehne.breiteFuer(box.maxHeight - 96));
    return Row(
      children: [
        Expanded(
          child: Center(
            child: SizedBox(
              width: b,
              child: Column(mainAxisSize: MainAxisSize.min, children: [_buehne(), const SizedBox(height: 10), _uhren(40)]),
            ),
          ),
        ),
        SizedBox(
          width: math.min(box.maxWidth * 0.46, 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _kopf(context, true),
              Expanded(child: RollFlaeche(key: PageStorageKey(_lage), child: Padding(padding: EdgeInsets.only(right: 40, bottom: _lage == _Lage.knobeln ? 8 : 32), child: _unten(context, true)))),
              // Der Verdacht bleibt immer im Bild, auch wenn sechs Puppen reden.
              if (_lage == _Lage.knobeln) Padding(padding: const EdgeInsets.only(top: 10, bottom: 22), child: _tasten(L.of(context))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kopf(BuildContext context, bool breit) {
    final s = MSchrift.von(context), l = L.of(context);
    return Padding(
      padding: breit ? const EdgeInsets.fromLTRB(0, 22, 16, 10) : const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(widget.titel, style: s.titel.copyWith(fontSize: breit ? 40 : 25, height: 1.1)))),
                    Text(_e.haus.name, style: s.marke.copyWith(fontSize: breit ? 18 : 14.5)),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('phaus-regeln'),
                onPressed: () => setState(() => _regeln = true),
                icon: const Icon(Icons.question_mark_rounded, size: 22),
                tooltip: l.phaus_regeln,
                style: IconButton.styleFrom(foregroundColor: MFarben.von(context).papier, backgroundColor: MFarben.von(context).grund.withValues(alpha: 0.6), minimumSize: const Size.square(MMass.tippflaeche)),
              ),
              ZuKnopf(onZu: widget.onZu),
            ],
          ),
          ?widget.leiste,
        ],
      ),
    );
  }

  int? get _klemmt => n.saetze.where((s) => s.art == Art.zu).map((s) => s.a).firstOrNull;

  Widget _buehne() {
    final fertig = _lage == _Lage.geloest;
    final falsch = fertig
        ? const <int>{}
        : {
            for (var p = 0; p < n.puppen; p++)
              if ((_a.zeit > 0 && _a.zuWeit(p, _a.zeit - 1)) || (_a.zeit < Haus.zeiten - 1 && _a.zuWeit(p, _a.zeit))) p,
          };
    return PuppenBuehne(
      key: const ValueKey('buehne'),
      welt: widget.welt,
      haus: _e.haus,
      klemmt: _klemmt,
      wege: fertig ? n.wege : _a.wege,
      zeit: fertig ? _spielt : _a.zeit,
      ding: n.ding,
      ort: n.ort,
      wann: fertig ? [n.zeit] : n.wann,
      gewaehlt: fertig || _lage == _Lage.zeigen ? null : _a.gewaehlt,
      erreichbar: _a.erreichbar,
      entlastet: fertig ? const {} : _a.entlastet,
      falsch: falsch,
      beute: fertig && _spielt >= n.zeit ? n.dieb : null,
      onWaehle: switch (_lage) { _Lage.zeigen => _beschuldige, _Lage.geloest => null, _ => _a.waehle },
      onStelle: _lage == _Lage.knobeln || _lage == _Lage.irrtum ? _a.stelle : null,
      onZimmer: _lage == _Lage.knobeln || _lage == _Lage.irrtum
          ? (r) {
              if (_a.gewaehlt case final p?) {
                Klang.instanz.spiele('figur', laut: 0.6);
                _a.stelle(p, r);
              }
            }
          : null,
    );
  }

  Widget _uhren(double groesse) => Row(
        children: [
          for (var t = 0; t < Haus.zeiten; t++) ...[
            if (t > 0) _Weg(kaputt: _lage != _Lage.geloest && [for (var p = 0; p < n.puppen; p++) p].any((p) => _a.zuWeit(p, t - 1))),
            Expanded(
              child: Uhrknopf(
                key: ValueKey('uhr-$t'),
                stunde: t,
                text: _e.stunden[t],
                an: t == (_lage == _Lage.geloest ? _spielt : _a.zeit),
                tatzeit: n.wann.contains(t),
                groesse: groesse,
                onTap: () {
                  Haptics.selection();
                  if (_lage == _Lage.geloest) {
                    _film?.cancel();
                    setState(() => _spielt = t);
                  } else {
                    _a.zeit = t;
                  }
                },
              ),
            ),
          ],
        ],
      );

  Widget _unten(BuildContext context, bool breit) {
    final seite = breit ? 0.0 : 12.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(seite, breit ? 4 : 8, seite, 0),
      child: AnimatedSwitcher(
        duration: MBewegung.normal(context),
        layoutBuilder: mBlendstapel,
        child: KeyedSubtree(
          key: ValueKey(_lage),
          child: switch (_lage) {
            _Lage.knobeln => _aussagen(context, breit),
            _Lage.zeigen => _zeigen(context, breit),
            _Lage.irrtum => _irrtum(context, breit),
            _Lage.geloest => _aufloesung(context, breit),
          },
        ),
      ),
    );
  }

  String _meldung(L l) {
    if (_a.zuWeiterWeg case final w?) return l.phaus_zu_weit(_e.name(w.puppe), _e.stunden[w.von], _e.stunden[w.von + 1]);
    if (!widget.lernen) return '';
    final leicht = n.saetze.where((s) => s.art == Art.war || s.art == Art.sah);
    if (_a.wege.every((w) => w.every((r) => r == null))) return l.phaus_lern_1;
    if (leicht.any((s) => _a.wege[s.wer][s.t] == null)) return l.phaus_lern_2;
    return l.phaus_lern_3;
  }

  Widget _aussagen(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final reden = n.saetze.where((x) => x.wer >= 0).toList(), spuren = n.saetze.where((x) => x.wer < 0).toList();
    final meldung = _meldung(l);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_e.tat(n), style: s.text.copyWith(fontSize: breit ? 21 : 16.5, height: 1.25)),
        // Der Platz für die Meldung bleibt immer frei, sonst rutschen die Sätze unter dem Finger weg.
        Container(
          alignment: Alignment.topLeft,
          padding: const EdgeInsets.only(top: 6),
          constraints: BoxConstraints(minHeight: 6 + MediaQuery.textScalerOf(context).scale(breit ? 18 : 15.5) * 1.25 * (widget.lernen ? 2 : 1)),
          child: Semantics(liveRegion: true, child: Text(meldung, style: s.text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.25, color: f.akzentHell))),
        ),
        const SizedBox(height: MMass.s8),
        for (final (i, x) in reden.indexed)
          Padding(
            padding: EdgeInsets.only(top: i > 0 && reden[i - 1].wer != x.wer ? 7 : 2),
            child: Satzstreifen(
              key: ValueKey('satz-${n.saetze.indexOf(x)}'),
              text: _e.satz(x),
              puppe: widget.welt.puppen[x.wer],
              neu: i == 0 || reden[i - 1].wer != x.wer,
              passt: _a.passt(x),
              gestrichen: _a.unglaube.contains(x),
              breit: breit,
              onTap: () {
                Klang.instanz.spiele('figur', laut: 0.5);
                _a.folge(x);
              },
              onStreichen: () {
                Klang.instanz.spiele('blatt', laut: 0.4);
                _a.glaube(x);
              },
            ),
          ),
        if (spuren.isNotEmpty) ...[
          const SizedBox(height: MMass.s12),
          Text(l.phaus_spuren, style: s.marke.copyWith(fontSize: breit ? 18 : 15)),
          for (final x in spuren)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Satzstreifen(key: ValueKey('satz-${n.saetze.indexOf(x)}'), text: _e.satz(x), passt: _a.passt(x), breit: breit, onTap: () => _a.folge(x)),
            ),
        ],
        if (!breit) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: _tasten(l)),
      ],
    );
  }

  Widget _tasten(L l) => Wrap(
        spacing: MMass.s8,
        runSpacing: MMass.s8,
        children: [
          MKnopf(key: const ValueKey('phaus-wer'), text: l.phaus_wer, icon: Icons.person_search_rounded, onPressed: () => setState(() => _lage = _Lage.zeigen)),
          if (_a.entlastet.length < n.puppen - 1) MKnopf(key: const ValueKey('phaus-tipp'), text: l.phaus_tipp, art: MKnopfArt.leise, onPressed: _tipp),
        ],
      );

  Widget _zeigen(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.phaus_wer, style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 25)),
        Text(l.phaus_wer_text, style: s.leise.copyWith(fontSize: breit ? 18 : 15.5)),
        const SizedBox(height: MMass.s12),
        LayoutBuilder(
          builder: (context, box) {
            // Vier stehen nebeneinander, mehr in zwei Reihen; am Handy so klein, dass beide zu sehen sind.
            final spalten = n.puppen == 4 && !breit ? 4 : 3;
            final b = (box.maxWidth - (spalten - 1) * 10) / spalten, g = math.min(b * 0.86, breit ? 116.0 : 70.0);
            return Wrap(
              spacing: 10,
              runSpacing: 12,
              children: [
                for (var p = 0; p < n.puppen; p++)
                  Semantics(
                    button: true,
                    label: _e.name(p),
                    excludeSemantics: true,
                    onTap: _a.entlastet.contains(p) ? null : () => _beschuldige(p),
                    child: MTipp(
                      key: ValueKey('dieb-$p'),
                      onTap: _a.entlastet.contains(p) ? null : () => _beschuldige(p),
                      child: SizedBox(width: b, child: Center(child: PuppenFigur(widget.welt.puppen[p], groesse: g, blass: _a.entlastet.contains(p)))),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: MMass.s12),
        Align(alignment: Alignment.centerLeft, child: MKnopf(text: l.phaus_weiter_knobeln, art: MKnopfArt.leise, onPressed: () => setState(() => _lage = _Lage.knobeln))),
      ],
    );
  }

  Widget _irrtum(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), b = _beweis!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Portrait(look: widget.welt.puppen[b.puppe].look, size: breit ? 72 : 54, background: false),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(liveRegion: true, child: Text(l.phaus_nicht(_e.name(b.puppe)), style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 21, height: 1.12))),
                  const SizedBox(height: 3),
                  Text(l.phaus_nicht_text(b.saetze.length), style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.25)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: MMass.s8),
        for (final x in b.saetze)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Satzstreifen(text: _e.satz(x), puppe: x.wer < 0 ? null : widget.welt.puppen[x.wer], neu: true, breit: breit, onTap: () => _a.folge(x)),
          ),
        const SizedBox(height: MMass.s12),
        Align(alignment: Alignment.centerLeft, child: MKnopf(key: const ValueKey('phaus-weiter'), text: l.phaus_weiter_knobeln, onPressed: () => setState(() => _lage = _Lage.knobeln))),
      ],
    );
  }

  Widget _aufloesung(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    final luegen = [for (final x in n.saetze) if (x.wer == n.dieb && x.betrifft(n.zeit)) x];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Semantics(liveRegion: true, header: true, child: Text(l.phaus_war_es(_e.name(n.dieb)), style: s.titel.copyWith(fontSize: breit ? 46 : 32, height: 1.05)))),
            if (widget.kennung != null)
              Sterne(_sterne, groesse: breit ? 38 : 30),
          ],
        ),
        const SizedBox(height: 4),
        Text(l.phaus_wahrheit(_e.name(n.dieb), _e.stunden[n.zeit], _e.haus.zimmer[n.ort].wo), style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.28)),
        const SizedBox(height: MMass.s8),
        Text(l.phaus_gelogen, style: s.marke.copyWith(fontSize: breit ? 17 : 14.5)),
        for (final x in luegen) Text(zitat(l, _e.satz(x)), style: s.erzaehler.copyWith(fontSize: breit ? 21 : 17.5, height: 1.28)),
        const SizedBox(height: MMass.s16),
        if (_abzeichen.isNotEmpty) AbzeichenZeilen(_abzeichen),
        widget.fuss ?? Wrap(
          spacing: MMass.s8,
          runSpacing: MMass.s8,
          children: [
            if (widget.onWeiter != null) MKnopf(key: const ValueKey('phaus-naechste'), text: l.phaus_naechste, icon: Icons.chevron_right_rounded, onPressed: widget.onWeiter),
            Builder(builder: (knopf) => MKnopf(text: l.phaus_schicken, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(verschicke(knopf, n, _e)))),
            MKnopf(text: l.phaus_noch_einmal, art: MKnopfArt.leise, onPressed: _spieleAb),
          ],
        ),
      ],
    );
  }
}

/// Einer bis drei von drei Sternen.
class Sterne extends StatelessWidget {
  const Sterne(this.zahl, {super.key, required this.groesse});
  final int zahl;
  final double groesse;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (var i = 0; i < 3; i++) Icon(i < zahl ? Icons.star_rounded : Icons.star_outline_rounded, size: groesse, color: i < zahl ? f.akzentHell : f.linieStark)],
      ),
    );
  }
}

/// Die Verbindung zwischen zwei Uhren; sie reißt, wenn jemand den Weg nicht schafft.
class _Weg extends StatelessWidget {
  const _Weg({required this.kaputt});
  final bool kaputt;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return SizedBox(width: 14, child: Icon(kaputt ? Icons.link_off_rounded : Icons.chevron_right_rounded, size: 16, color: kaputt ? f.signal : f.linieStark));
  }
}

/// Ein Satz auf einem Papierstreifen. Links, wer ihn sagt, rechts, ob er zur Aufstellung passt.
class Satzstreifen extends StatelessWidget {
  const Satzstreifen({super.key, required this.text, this.puppe, this.neu = false, this.passt, this.gestrichen = false, required this.breit, required this.onTap, this.onStreichen});
  final String text;
  final Puppe? puppe;

  /// Der erste Satz dieser Puppe: Nur da steht ihr Gesicht.
  final bool neu;
  final bool? passt;
  final bool gestrichen, breit;
  final VoidCallback onTap;
  final VoidCallback? onStreichen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    const tinte = Color(0xFF2B2622);
    final kopf = breit ? 44.0 : 36.0;
    final farbe = puppe == null ? const Color(0xFF6A5A3C) : puppenfarbe(puppe!.look);
    final zeichen = gestrichen ? null : passt;
    return Row(
      children: [
        SizedBox(
          width: kopf + 6,
          height: neu ? kopf : 0,
          child: neu && puppe != null ? ExcludeSemantics(child: Portrait(look: puppe!.look, size: kopf, background: false)) : (puppe == null ? const Center(child: Icon(Icons.search_rounded, size: 22, color: Color(0xFFD5A544))) : null),
        ),
        Expanded(
          child: Semantics(
            button: true,
            label: [?puppe?.name, text].join(': '),
            excludeSemantics: true,
            onTap: onTap,
            child: MTipp(
              onTap: onTap,
              child: AnimatedContainer(
                duration: MBewegung.schnell(context),
                constraints: BoxConstraints(minHeight: breit ? 44 : 40),
                padding: const EdgeInsets.fromLTRB(11, 6, 8, 6),
                decoration: BoxDecoration(
                  color: gestrichen ? const Color(0xFF8E8675) : switch (passt) { true => const Color(0xFFDDE8C6), false => const Color(0xFFF6CDBB), null => const Color(0xFFF1E8D3) },
                  border: Border(left: BorderSide(color: farbe, width: 5)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(text, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 16, height: 1.2, color: tinte, decoration: gestrichen ? TextDecoration.lineThrough : null, decorationColor: tinte, decorationThickness: 1.6)),
                    ),
                    if (zeichen != null) Icon(zeichen ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 22, color: zeichen ? const Color(0xFF3F7A4B) : const Color(0xFFB3261E)),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (onStreichen != null)
          IconButton(
            onPressed: onStreichen,
            icon: Icon(gestrichen ? Icons.undo_rounded : Icons.thumb_down_outlined, size: 20),
            tooltip: gestrichen ? l.phaus_glaub_doch : l.phaus_glaub_nicht,
            style: IconButton.styleFrom(foregroundColor: MFarben.von(context).papierLeise, minimumSize: const Size(44, 40)),
          ),
      ],
    );
  }
}
