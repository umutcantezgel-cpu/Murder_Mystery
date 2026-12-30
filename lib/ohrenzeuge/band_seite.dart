import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../geschichte/abzeichen.dart' show Abzeichen, AbzeichenZeilen, neueAbzeichen;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'band.dart';
import 'geraet.dart';
import 'plan.dart';
import 'poldi.dart';
import 'raum_bild.dart';
import 'schuh_bild.dart';
import 'streifen.dart';
import 'zettel.dart';

/// Ein Band zum Beschriften: der dunkle Raum, das Gerät, Poldis Schuhregal und der Zettel.
class BandSeite extends StatefulWidget {
  const BandSeite({super.key, required this.kiste, required this.band, required this.titel, this.kennung, this.onGeloest, this.poldi, this.brief, this.vorweg, this.schluss, this.onWeiter, this.onSchicken, required this.onZu, this.licht = false});
  final Kiste kiste;
  final Band band;
  final String titel;

  /// Name im Spielstand; ohne ihn zählt das Band nicht.
  final String? kennung;
  final VoidCallback? onGeloest;

  /// Seine Stimme; ohne sie liest man selbst.
  final Poldi? poldi;

  /// Was Ida auf einer kleinen Spule geschickt hat, ehe Poldi etwas sagt.
  final Satz? brief;

  /// Was Poldi zur ganzen Kiste sagt, bevor ihr erstes Band läuft.
  final Satz? vorweg;

  /// Was Poldi sagt, wenn die Kiste damit leer ist.
  final Satz? schluss;
  final VoidCallback? onWeiter;

  /// Gibt das gelöste Band an andere weiter, mit den eigenen Sternen.
  final void Function(BuildContext knopf, int sterne)? onSchicken;
  final VoidCallback onZu;

  /// Für Bilder und Proben: gleich bei Licht.
  final bool licht;

  @override
  State<BandSeite> createState() => _BandSeiteState();
}

class _BandSeiteState extends State<BandSeite> with SingleTickerProviderStateMixin {
  late final Tonband _ton = Tonband(widget.kiste, widget.band);
  late final Bandgeraet _g = Bandgeraet(widget.band, _ton)..addListener(_neu);
  late final Zettel _z = Zettel(widget.band, _ton)..addListener(_neu);
  late final AnimationController _licht = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600), value: widget.licht ? 1 : 0);
  final ScrollController _rolle = ScrollController();
  late bool _kreise = !widget.band.ohneRinge;
  bool _rat = false;

  /// Lief das Band je mit Ringen? Dann gibt es kein goldenes Ohr.
  bool _gesehen = false;
  int? _falsch;
  Set<Abzeichen> _abzeichen = const {};

  @override
  void initState() {
    super.initState();
    _g.ruhe = widget.poldi?.still;
    if (widget.licht) {
      _z.geloest = true;
      _g.wickleUm();
    } else {
      widget.poldi?.sag(_anfang, warte: const Duration(milliseconds: 900));
    }
  }

  List<Satz> get _anfang => [?widget.brief, ?widget.vorweg, widget.band.vor];
  List<Satz> get _schluss => [widget.band.nach, ?widget.schluss];

  @override
  void dispose() {
    _g.dispose();
    _z.dispose();
    _licht.dispose();
    _rolle.dispose();
    super.dispose();
  }

  void _neu() {
    if (_g.laeuft && _kreise && !_z.geloest) _gesehen = true;
    if (mounted) setState(() {});
  }

  void _pruefe() {
    final n = _z.pruefe();
    setState(() => _falsch = n);
    if (n > 0) {
      Klang.instanz.spiele('pech', laut: 0.6);
      return;
    }
    _g
      ..halt()
      ..springe(0)
      ..wickleUm();
    Klang.instanz.spiele('schalter');
    Klang.instanz.spiele('erfolg', laut: 0.7, nach: const Duration(milliseconds: 500));
    MBewegung.ruhig(context) ? _licht.value = 1 : unawaited(_licht.forward());
    if (widget.kennung case final id?) {
      final meta = context.read<MetaStore>();
      _abzeichen = neueAbzeichen(meta, () => meta.merkeBand(id, _z.sterne, gold: !_gesehen && _z.fehler == 0));
    }
    widget.onGeloest?.call();
    widget.poldi?.sag(_schluss, warte: const Duration(milliseconds: 2300));
    if (_rolle.hasClients) unawaited(_rolle.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOut));
  }

  void _gibRat() {
    setState(() => _rat = true);
    _g.halt();
    widget.poldi?.sag([widget.band.tipp]);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final t = e.logicalKey;
    if (t == LogicalKeyboardKey.space) {
      if (e is KeyDownEvent) _g.laeuft ? _g.halt() : _g.los();
    } else if (t == LogicalKeyboardKey.comma) {
      _g.springe(_g.stelle - 2000);
    } else if (t == LogicalKeyboardKey.period) {
      _g.springe(_g.stelle + 2000);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: Focus(
        autofocus: true,
        skipTraversal: true,
        onKeyEvent: _taste,
        child: MHintergrund(
          child: Padding(
            padding: EdgeInsets.only(top: rand.top),
            child: LayoutBuilder(builder: (context, box) => breit ? _weit(context, box) : _hoch(context, box)),
          ),
        ),
      ),
    );
  }

  Widget _weit(BuildContext context, BoxConstraints box) {
    final b = math.min(box.maxWidth * 0.56, (box.maxHeight - 360) * RaumBild.verhaeltnis).clamp(420.0, 1200.0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: RollFlaeche(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: SizedBox(
                  width: b,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_raum(), const SizedBox(height: 12), _pult(context, true), const SizedBox(height: 18), if (!_z.geloest) _regal(context, true)]),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: math.min(box.maxWidth * 0.4, 620),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _kopf(context, true),
              Expanded(child: SingleChildScrollView(controller: _rolle, padding: const EdgeInsets.fromLTRB(0, 4, 28, 32), child: _z.geloest ? _ende(context, true) : _zettel(context, true))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hoch(BuildContext context, BoxConstraints box) {
    final gross = MediaQuery.textScalerOf(context).scale(10) > 13;
    final oben = [_kopf(context, false), Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Center(child: SizedBox(width: math.min(box.maxWidth - 16, box.maxHeight * 0.34 * RaumBild.verhaeltnis), child: _raum()))), Padding(padding: const EdgeInsets.fromLTRB(8, 8, 8, 0), child: _pult(context, false))];
    final unten = Padding(
      padding: EdgeInsets.fromLTRB(12, 10, 12, MediaQuery.paddingOf(context).bottom + MMass.s24),
      child: _z.geloest ? _ende(context, false) : _zettel(context, false, regal: _regal(context, false)),
    );
    if (gross) return RollFlaeche(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...oben, unten]));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...oben, Expanded(child: SingleChildScrollView(controller: _rolle, child: unten))]);
  }

  Widget _kopf(BuildContext context, bool breit) {
    final s = MSchrift.von(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(breit ? 0 : 12, breit ? 18 : 4, breit ? 20 : 4, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.titel, style: s.marke.copyWith(fontSize: breit ? 18 : 14.5)),
                Semantics(header: true, child: Text(widget.band.titel.text, style: s.ueberschrift.copyWith(fontSize: breit ? 36 : 24, height: 1.08))),
              ],
            ),
          ),
          ZuKnopf(onZu: widget.onZu),
        ],
      ),
    );
  }

  Widget _raum() => AnimatedBuilder(animation: _licht, builder: (context, _) => RaumBild(geraet: _g, licht: Curves.easeOut.transform(_licht.value), kreise: _kreise, wer: _z.wer));

  /// Das Gerät: abspielen, zurück, Ohr, Tempo und das Band selbst.
  Widget _pult(BuildContext context, bool breit) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context);
    final stumm = _g.stumm;
    Widget taste(String key, IconData icon, String wort, VoidCallback? los, {bool an = false}) => IconButton(
          key: ValueKey(key),
          onPressed: los,
          icon: Icon(icon, size: breit ? 28 : 24),
          tooltip: wort,
          isSelected: an,
          style: IconButton.styleFrom(foregroundColor: an ? f.signalAuf : f.papier, backgroundColor: an ? f.signal : f.flaeche.withValues(alpha: 0.8), minimumSize: const Size.square(MMass.tippflaeche)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          slider: true,
          label: l.ohr_titel,
          value: '${(_g.stelle / 1000).round()} / ${(_ton.dauer / 1000).round()} s',
          increasedValue: '${((_g.stelle + 2000) / 1000).round()} s',
          decreasedValue: '${(math.max(0, _g.stelle - 2000) / 1000).round()} s',
          onIncrease: () => _g.springe(_g.stelle + 2000),
          onDecrease: () => _g.springe(_g.stelle - 2000),
          child: Bandstreifen(geraet: _g, marke: _marke, farben: _z.geloest ? {for (final (i, x) in _g.ton.spuren.indexed) i: widget.kiste.leute[x.person]!.schuh.farbe} : {for (final MapEntry(:key, :value) in _z.wer.entries) key: widget.kiste.leute[value]!.schuh.farbe}),
        ),
        if (stumm || Klang.instanz.alsText.value) _Untertitel(geraet: _g, breit: breit),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MKnopf(key: const ValueKey('ohr-los'), text: _g.bereit ? (_g.laeuft ? l.ohr_halt : (_z.geloest ? l.ohr_bei_licht : l.ohr_los)) : l.ohr_laedt, icon: _g.laeuft ? Icons.pause_rounded : Icons.play_arrow_rounded, onPressed: !_g.bereit ? null : () => _g.laeuft ? _g.halt() : _g.los()),
            taste('ohr-zurueck', Icons.replay_5_rounded, l.ohr_zurueck, () => _g.springe(_g.stelle - 5000)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                taste('ohr-links', Icons.keyboard_double_arrow_left_rounded, l.ohr_links, () => _g.setzeOhr(_g.ohr == Ohr.links ? Ohr.beide : Ohr.links), an: _g.ohr == Ohr.links),
                const SizedBox(width: 2),
                taste('ohr-beide', Icons.headphones_rounded, l.ohr_beide, () => _g.setzeOhr(Ohr.beide), an: _g.ohr == Ohr.beide),
                const SizedBox(width: 2),
                taste('ohr-rechts', Icons.keyboard_double_arrow_right_rounded, l.ohr_rechts, () => _g.setzeOhr(_g.ohr == Ohr.rechts ? Ohr.beide : Ohr.rechts), an: _g.ohr == Ohr.rechts),
              ],
            ),
            if (!_z.geloest) taste('ohr-ringe', _kreise ? Icons.blur_circular_rounded : Icons.hearing_rounded, '${l.ohr_ringe}. ${l.ohr_ringe_text}', () => setState(() => _kreise = !_kreise), an: !_kreise),
            SizedBox(
              width: breit ? 250 : 210,
              child: Row(
                children: [
                  ExcludeSemantics(child: Text('${(_g.regler * 100).round()} %', style: s.marke.copyWith(fontSize: breit ? 17 : 15))),
                  Expanded(
                    child: MQuerRegler(
                      child: Slider(
                        key: const ValueKey('ohr-tempo'),
                        value: _g.regler,
                        min: 0.5,
                        max: 1.5,
                        divisions: 20,
                        label: l.ohr_tempo,
                        semanticFormatterCallback: (v) => '${l.ohr_tempo} ${(v * 100).round()} %',
                        onChanged: _g.setzeRegler,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!_z.geloest && (widget.band.verkehrt || widget.band.ohneRinge))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(widget.band.verkehrt ? Icons.u_turn_left_rounded : Icons.hearing_rounded, size: 22, color: f.akzentHell),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.band.verkehrt ? l.ohr_verkehrt : l.ohr_ohneringe, style: s.leise.copyWith(fontSize: breit ? 17 : 15, color: f.akzentHell))),
              ],
            ),
          ),
        if (stumm) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.ohr_kein_ton, style: s.leise.copyWith(fontSize: breit ? 16 : 14))),
      ],
    );
  }

  /// Die Stelle, die gerade auf dem Zettel steht.
  int? get _marke {
    for (final (i, q) in widget.band.fragen.indexed) {
      if (q.art == Frageart.stelle) return _z.antwort[i];
    }
    return null;
  }

  // --- Das Schuhregal -------------------------------------------------------------------------------

  Widget _regal(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.ohr_regal, style: s.zwischentitel.copyWith(fontSize: breit ? 25 : 20)),
        const SizedBox(height: 2),
        Text(l.ohr_regal_text, style: s.leise.copyWith(fontSize: breit ? 17 : 15)),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final n = widget.kiste.leute.length, spalten = breit ? math.min(n, (box.maxWidth / 170).floor()) : (box.maxWidth < 330 ? 1 : 2);
            final b = (box.maxWidth - 8 * (spalten - 1)) / spalten;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in widget.kiste.leute.values)
                  SizedBox(
                    width: b,
                    child: Draggable<String>(
                      data: p.id,
                      maxSimultaneousDrags: _z.spuren == 0 ? 0 : 1,
                      onDragStarted: () => _z.nimm(p.id),
                      feedback: SchuhBild(p.schuh, breite: 96),
                      child: _Schuhfach(
                        key: ValueKey('schuh-${p.id}'),
                        person: p,
                        inHand: _z.hand == p.id,
                        geht: _g.probiert == p.id,
                        breit: breit,
                        onTap: () {
                          _g.probiere(p);
                          _z.nimm(_z.spuren == 0 ? null : p.id);
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // --- Der Zettel -------------------------------------------------------------------------------------

  static const _tinte = Color(0xFF2B2622), _papier = Color(0xFFF1E8D3), _rot = Color(0xFFB3261E);

  Widget _zettel(BuildContext context, bool breit, {Widget? regal}) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), groesse = breit ? 20.0 : 17.0;
    final text = s.text.copyWith(fontSize: groesse, height: 1.28, color: _tinte), marke = s.marke.copyWith(fontSize: breit ? 17 : 15, color: const Color(0xFF8A4A2C));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PoldiSagt(widget.poldi, _anfang, groesse: groesse, kopf: breit ? 92 : 68, vorher: _g.halt, brief: widget.brief != null),
        const SizedBox(height: 12),
        if (regal != null && _z.spuren > 0) ...[regal, const SizedBox(height: 14)],
        Container(
          decoration: const BoxDecoration(color: _papier, borderRadius: BorderRadius.all(Radius.circular(MMass.r6))),
          padding: EdgeInsets.all(breit ? 18 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_z.spuren > 0) ...[
                Text(_z.hand == null ? l.ohr_wer : l.ohr_hand(widget.kiste.leute[_z.hand]!.name.text), style: marke),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 8, children: [for (var i = 0; i < _z.spuren; i++) _spur(context, i, breit)]),
              ],
              for (final (i, q) in widget.band.fragen.indexed) ...[
                SizedBox(height: i == 0 && _z.spuren == 0 ? 0 : 16),
                Text(q.text.text, style: text.copyWith(fontWeight: FontWeight.w700, color: _z.gezeigt && _z.falscheFragen.contains(i) ? _rot : _tinte)),
                const SizedBox(height: 6),
                _antworten(context, i, q, text, breit),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if ((_falsch ?? 0) > 0 && _z.falscheSpuren.length + _z.falscheFragen.length > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(liveRegion: true, child: Text(l.ohr_falsch(_z.falscheSpuren.length + _z.falscheFragen.length), style: s.text.copyWith(fontSize: groesse, color: f.akzentHell))),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            MKnopf(key: const ValueKey('ohr-pruefen'), text: l.ohr_pruefen, icon: Icons.lightbulb_outline_rounded, onPressed: _z.voll ? _pruefe : null),
            if ((_falsch ?? 0) > 0 && !_z.gezeigt && _z.falscheSpuren.length + _z.falscheFragen.length > 0) MKnopf(key: const ValueKey('ohr-welche'), text: l.ohr_welche, art: MKnopfArt.zweit, onPressed: _z.zeige),
            if (!_rat && widget.band.tipp.de.isNotEmpty) MKnopf(key: const ValueKey('ohr-rat'), text: l.ohr_rat, art: MKnopfArt.leise, onPressed: _gibRat),
          ],
        ),
        if (!_z.voll) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.ohr_fehlt, style: s.leise.copyWith(fontSize: breit ? 16 : 14))),
        if (_rat) Padding(padding: const EdgeInsets.only(top: 10), child: PoldiSagt(widget.poldi, [widget.band.tipp], groesse: groesse, farbe: f.akzentHell, kopf: breit ? 64 : 52, vorher: _g.halt)),
        if (regal != null && _z.spuren == 0) ...[const SizedBox(height: 18), regal],
      ],
    );
  }

  /// Eine Spur auf dem Zettel. Mit Schuhen in der Hand legt man sie hinein, sonst spielt sie sich vor.
  Widget _spur(BuildContext context, int i, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), p = widget.kiste.leute[_z.wer[i]];
    final falsch = _z.gezeigt && _z.falscheSpuren.contains(i);
    void tippe() {
      if (_z.hand case final h?) {
        Klang.instanz.spiele('karte', laut: 0.6);
        _g.probeAus();
        return _z.setze(i, h);
      }
      _g
        ..probeAus()
        ..springe(_ton.spuren[i].von - 250)
        ..los();
    }

    return DragTarget<String>(
      onAcceptWithDetails: (d) {
        _g.probeAus();
        _z.setze(i, d.data);
      },
      builder: (context, ueber, _) => Semantics(
        button: true,
        label: '${l.ohr_spur(i + 1)}: ${p?.name.text ?? l.ohr_spur_leer}',
        excludeSemantics: true,
        onTap: tippe,
        child: MTipp(
          key: ValueKey('spur-$i'),
          onTap: tippe,
          child: Container(
            width: breit ? 126 : 100,
            height: breit ? 122 : 104,
            decoration: BoxDecoration(
              color: ueber.isNotEmpty || _z.hand != null && p == null ? const Color(0xFFFFF6D8) : const Color(0xFFE4D8BC),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: falsch ? _rot : (_z.hand != null ? const Color(0xFFC0622F) : const Color(0x552B2622)), width: falsch || _z.hand != null ? 2.4 : 1),
            ),
            child: Stack(
              children: [
                if (p != null) Align(alignment: const Alignment(0, -0.25), child: SchuhBild(p.schuh, breite: breit ? 84 : 66)) else const Center(child: Icon(Icons.play_arrow_rounded, size: 34, color: Color(0x882B2622))),
                Positioned(
                  left: 5,
                  top: 5,
                  child: CircleAvatar(radius: 13, backgroundColor: p == null ? const Color(0xFF6A5A3C) : Color.lerp(p.schuh.farbe, Colors.black, 0.25), child: Text('${i + 1}', textScaler: TextScaler.noScaling, style: s.marke.copyWith(fontSize: 15, height: 1, color: Colors.white))),
                ),
                if (p != null)
                  Positioned(
                    left: 4,
                    right: 4,
                    bottom: 4,
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(p.name.text, maxLines: 1, style: s.text.copyWith(fontSize: 16, height: 1.1, color: _tinte))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _antworten(BuildContext context, int i, Frage q, TextStyle text, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    Widget zeile(Widget vorn, Widget wort, bool an, VoidCallback los, String key) => Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: MTipp(
            key: ValueKey(key),
            onTap: los,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: an ? const Color(0xFFFFE7A6) : const Color(0xFFE9DEC4), borderRadius: BorderRadius.circular(3), border: Border.all(color: an ? const Color(0xFFC0622F) : const Color(0x332B2622), width: an ? 2 : 1)),
              child: Row(children: [vorn, const SizedBox(width: 10), Expanded(child: wort)]),
            ),
          ),
        );
    switch (q.art) {
      case Frageart.wahl:
        return Column(
          children: [
            for (final n in _z.gemischt(i))
              Semantics(
                button: true,
                selected: _z.antwort[i] == n,
                child: zeile(
                  Icon(_z.antwort[i] == n ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, size: 22, color: _tinte),
                  Text(q.antworten[n].text.text, style: text),
                  _z.antwort[i] == n,
                  () => _z.antworte(i, n),
                  'antwort-$i-$n',
                ),
              ),
          ],
        );
      case Frageart.reihe:
        final r = _z.folge[i] ?? const <int>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.ohr_reihe, style: s.leise.copyWith(fontSize: breit ? 16 : 14, color: const Color(0xFF6A5A3C))),
            const SizedBox(height: 4),
            for (final n in _z.gemischt(i))
              zeile(
                CircleAvatar(radius: 14, backgroundColor: r.contains(n) ? const Color(0xFFC0622F) : const Color(0xFFCBBB97), child: Text(r.contains(n) ? '${r.indexOf(n) + 1}' : '', textScaler: TextScaler.noScaling, style: s.marke.copyWith(fontSize: 16, height: 1, color: Colors.white))),
                Text(q.antworten[n].text.text, style: text),
                r.contains(n),
                () => _z.tippeAn(i, n),
                'reihe-$i-$n',
              ),
          ],
        );
      case Frageart.zahl:
        final n = _z.antwort[i];
        Widget k(String key, IconData icon, String wort, VoidCallback? los) => IconButton(key: ValueKey(key), onPressed: los, icon: Icon(icon, size: 28), tooltip: wort, style: IconButton.styleFrom(foregroundColor: _tinte, disabledForegroundColor: const Color(0x552B2622), backgroundColor: const Color(0xFFE4D8BC), minimumSize: const Size.square(MMass.tippflaeche)));
        return Row(
          children: [
            k('weniger-$i', Icons.remove_rounded, l.ohr_weniger, (n ?? 0) <= 0 ? null : () => _z.antworte(i, n! - 1)),
            SizedBox(width: 74, child: Text(n == null ? '?' : '$n', textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: 36, height: 1, color: _tinte))),
            k('mehr-$i', Icons.add_rounded, l.ohr_mehr, (n ?? 0) >= 60 ? null : () => _z.antworte(i, (n ?? 0) + 1)),
          ],
        );
      case Frageart.ort:
        return Raumplan(kiste: widget.kiste, frage: i, stelle: _z.ort[i], onStelle: (o) => _z.zeigeAuf(i, o), breit: breit);
      case Frageart.wort:
        return Klopftafel(frage: i, wort: _z.wort[i] ?? '', onWort: (w) => _z.schreibe(i, w), breit: breit);
      case Frageart.stelle:
        final n = _z.antwort[i];
        return Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MKnopf(key: ValueKey('hier-$i'), text: l.ohr_hier, icon: Icons.place_rounded, onPressed: () => _z.antworte(i, _g.stelle.round())),
            Text(n == null ? l.ohr_hier_leer : l.ohr_hier_bei('${n ~/ 60000}:${(n ~/ 1000 % 60).toString().padLeft(2, '0')},${n % 1000 ~/ 100}'), style: text.copyWith(fontSize: text.fontSize! - 2)),
          ],
        );
    }
  }

  // --- Bei Licht ---------------------------------------------------------------------------------------

  Widget _ende(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), groesse = breit ? 21.0 : 18.0;
    final gold = !_gesehen && _z.fehler == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [Text(l.ohr_licht, style: s.titel.copyWith(fontSize: breit ? 46 : 32, height: 1.1)), const SizedBox(width: 14), Sterne(_z.sterne, groesse: breit ? 34 : 27)]),
        if (gold) Padding(padding: const EdgeInsets.only(top: 6), child: Row(children: [Icon(Icons.hearing_rounded, color: f.akzentHell, size: 26), const SizedBox(width: 8), Expanded(child: Text(l.ohr_gold, style: s.text.copyWith(fontSize: groesse - 2, color: f.akzentHell)))])),
        const SizedBox(height: 10),
        PoldiSagt(widget.poldi, _schluss, groesse: groesse, farbe: widget.schluss == null ? null : f.akzentHell, kopf: breit ? 112 : 76, vorher: _g.halt),
        if (_abzeichen.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 18), child: AbzeichenZeilen(_abzeichen)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (widget.onWeiter != null) MKnopf(key: const ValueKey('ohr-weiter'), text: l.ohr_weiter, icon: Icons.skip_next_rounded, onPressed: widget.onWeiter),
            if (widget.onSchicken case final schicke?)
              Builder(builder: (knopf) => MKnopf(key: const ValueKey('ohr-schicken'), text: l.ohr_schicken, icon: Icons.ios_share_rounded, art: MKnopfArt.zweit, onPressed: () => schicke(knopf, _z.sterne))),
            MKnopf(key: const ValueKey('ohr-kisten'), text: l.ohr_kisten, art: MKnopfArt.zweit, onPressed: widget.onZu),
          ],
        ),
      ],
    );
  }
}

/// Ein Fach im Regal: die Schuhe, wem sie gehören und woran man sie erkennt.
class _Schuhfach extends StatelessWidget {
  const _Schuhfach({super.key, required this.person, required this.inHand, required this.geht, required this.breit, required this.onTap});
  final Person person;
  final bool inHand, geht, breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context), f = MFarben.von(context);
    return Semantics(
      button: true,
      selected: inHand,
      child: MTipp(
        onTap: onTap,
        child: MTafelGrund(
          gewaehlt: inHand,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SchuhBild(person.schuh, breite: breit ? 78 : 64),
                    const Spacer(),
                    Icon(geht ? Icons.volume_up_rounded : Icons.play_circle_outline_rounded, size: 24, color: geht ? f.akzentHell : f.papierLeise),
                  ],
                ),
                const SizedBox(height: 4),
                Text(person.name.text, style: s.text.copyWith(fontSize: breit ? 18 : 16, height: 1.1, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(person.was.text, style: s.leise.copyWith(fontSize: breit ? 15 : 13.5, height: 1.2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ohne Ton: was gerade zu hören wäre, eine Zeile unter dem Band.
class _Untertitel extends StatefulWidget {
  const _Untertitel({required this.geraet, required this.breit});
  final Bandgeraet geraet;
  final bool breit;

  @override
  State<_Untertitel> createState() => _UntertitelState();
}

class _UntertitelState extends State<_Untertitel> {
  Timer? _uhr;
  String _zeile = '';

  @override
  void initState() {
    super.initState();
    _uhr = Timer.periodic(const Duration(milliseconds: 180), (_) => _schau());
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _schau() {
    if (!widget.geraet.laeuft) return;
    final l = L.of(context), jetzt = widget.geraet.stelle, da = <String>{};
    for (final s in widget.geraet.ton.schall) {
      if (s.schlag > jetzt || s.schlag < jetzt - 900 || s.art == Schallart.echo || s.datei.contains('ding_pendel') || s.datei.contains('strab_stoss')) continue;
      final k = widget.geraet.ton.kiste;
      if (s.wovon case final w?) {
        final name = (k.sachen[w]?.name ?? k.boeden[w]?.name)?.text;
        if (name != null) da.add(s.spur == null ? name : '${l.ohr_spur(s.spur! + 1)}: $name');
        continue;
      }
      final m = RegExp(r'^(?:um_)?(gang_|)([a-z]+)').firstMatch(s.datei)!;
      final wort = l.ohr_klang(m[1] == 'gang_' || m[2]!.contains('stock') || s.art == Schallart.tuer ? (s.art == Schallart.tuer ? 'tuer' : m[2]!) : 'ding');
      da.add(s.spur == null ? wort : '${l.ohr_spur(s.spur! + 1)}: $wort');
    }
    final neu = da.join(' · ');
    if (neu != _zeile) setState(() => _zeile = neu);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(_zeile.isEmpty ? '…' : _zeile, maxLines: 2, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).text.copyWith(fontSize: widget.breit ? 18 : 15.5, height: 1.15)),
      );
}
