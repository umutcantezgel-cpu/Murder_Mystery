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
import '../stil/stil.dart';
import 'ding_bild.dart';
import 'regie.dart' show Sprecher;
import 'studio_bild.dart';
import 'stueck.dart';
import 'tisch_bild.dart';
import 'uebung.dart';

/// Die Fingerübung: ein Zettel, ein Tisch, drei Tassen Kaffee.
class UebungSeite extends StatefulWidget {
  const UebungSeite({super.key, required this.programm, required this.zettel, required this.onZu, this.uebung});
  final Programm programm;
  final Zettel zettel;
  final VoidCallback onZu;

  /// Für Bilder und Proben.
  final Uebung? uebung;

  @override
  State<UebungSeite> createState() => _UebungSeiteState();
}

const _papier = Color(0xFFF4ECD8), _tinte = Color(0xFF2A211B), _leise = Color(0xFF75675A), _rot = Color(0xFFB3261E), _gruen = Color(0xFF2E6B47);

class _UebungSeiteState extends State<UebungSeite> {
  late Uebung _u;
  late final AppLifecycleListener _ruht;
  bool _gemerkt = false, _rekord = false;
  Set<Abzeichen> _abzeichen = const {};

  @override
  void initState() {
    super.initState();
    _u = widget.uebung ?? _neu();
    _u.addListener(_weiter);
    _ruht = AppLifecycleListener(onHide: _verlassen);
    unawaited(_lade());
  }

  Uebung _neu() => Uebung(widget.zettel, Sprecher(const ['sendung_uebung']));

  Future<void> _lade() async {
    Klang.instanz.musikSpielen(null);
    if (Klang.instanz.an.value) await Klang.instanz.wirdBereit();
    if (mounted) unawaited(_u.laden());
  }

  void _verlassen() {
    if (_u.lage == Lage.bereit || _u.lage == Lage.vorbei) return;
    _u.halt();
    _nochmal();
  }

  @override
  void dispose() {
    _ruht.dispose();
    _weg(_u);
    super.dispose();
  }

  void _weg(Uebung u) {
    u
      ..removeListener(_weiter)
      ..dispose();
    u.sprecher.dispose();
  }

  void _nochmal() {
    final alt = _u;
    setState(() {
      _gemerkt = _rekord = false;
      _abzeichen = const {};
      _u = _neu()..addListener(_weiter);
    });
    _weg(alt);
    unawaited(_lade());
  }

  void _weiter() {
    if (!mounted) return;
    if (_u.lage == Lage.vorbei && !_gemerkt) {
      _gemerkt = true;
      final meta = context.read<MetaStore>();
      _rekord = _u.punkte > meta.uebungRekord;
      _abzeichen = neueAbzeichen(meta, () => meta.merkeUebung(_u.punkte));
    }
    setState(() {});
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.space && _u.lage == Lage.bereit) {
      unawaited(_u.los());
      return KeyEventResult.handled;
    }
    return _u.lage != Lage.vorbei && tischTaste(e, _u.tisch) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  String _name(String d) => widget.programm.dinge[d]!.ist.text;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), rand = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: Focus(
        autofocus: true,
        skipTraversal: true,
        onKeyEvent: _taste,
        child: MHintergrund(
          child: Padding(
            padding: EdgeInsets.fromLTRB(rand.left, rand.top, rand.right, rand.bottom),
            child: LayoutBuilder(
              builder: (context, box) {
                final weit = box.maxWidth > box.maxHeight * 1.15 && box.maxWidth > 640, niedrig = weit && box.maxHeight < 520, kurz = box.maxHeight < 700, p = weit && !niedrig ? 18.0 : 8.0;
                final studio = Studiobild(folge: widget.programm.folgen.first, ensemble: widget.programm.ensemble, spricht: _u.sagt?.rolle, gross: weit);
                return Padding(
                  padding: EdgeInsets.fromLTRB(p, weit && !niedrig ? 10 : 3, p, p),
                  child: Column(
                    children: [
                      _kopf(context, weit && !niedrig),
                      const SizedBox(height: 6),
                      if (weit)
                        Expanded(
                          flex: 56,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [Expanded(flex: 46, child: studio), SizedBox(width: p), Expanded(flex: 54, child: _zettel(context, !niedrig, (box.maxHeight / 720).clamp(0.9, 1.5)))],
                          ),
                        )
                      else ...[
                        SizedBox(height: math.min(box.maxHeight * (kurz ? 0.15 : 0.2), box.maxWidth * 0.44), child: studio),
                        const SizedBox(height: 8),
                        Expanded(flex: kurz ? 46 : 40, child: _zettel(context, false)),
                      ],
                      SizedBox(height: weit && !niedrig ? 12 : 8),
                      Expanded(
                        flex: weit ? 40 : 56,
                        child: IgnorePointer(
                          ignoring: _u.lage == Lage.vorbei,
                          child: TischBild(
                            key: ObjectKey(_u.tisch),
                            tisch: _u.tisch,
                            namen: widget.programm.dinge,
                            zeige: switch (_u.lage) { Lage.falsch => _u.ruf?.ding, Lage.umraeumen => _u.neues, _ => null },
                            ziffern: mitTastatur,
                            erklaere: _u.lage == Lage.bereit || _u.lage == Lage.umraeumen,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _kopf(BuildContext context, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), g = breit ? 40.0 : 27.0;
    return Row(
      children: [
        const SizedBox(width: 4),
        Expanded(child: Semantics(header: true, child: Text(l.send_uebung, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: breit ? 34 : 22, height: 1.1)))),
        Semantics(
          label: l.send_uebung_tassen(_u.tassen),
          excludeSemantics: true,
          child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 3; i++) CustomPaint(size: Size(g, g), painter: _Tasse(um: i >= _u.tassen))]),
        ),
        SizedBox(width: breit ? 18 : 8),
        Semantics(
          label: l.send_uebung_punkte(_u.punkte),
          excludeSemantics: true,
          child: SizedBox(width: breit ? 72 : 46, child: Text('${_u.punkte}', textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: s.titel.copyWith(fontSize: breit ? 46 : 31, height: 1))),
        ),
        const SizedBox(width: 6),
        ZuKnopf(onZu: widget.onZu),
      ],
    );
  }

  Widget _zettel(BuildContext context, bool breit, [double um = 1]) {
    final l = L.of(context), s = MSchrift.von(context), g = breit ? 38.0 * um : 23.0, r = _u.ruf;
    final text = s.text.copyWith(fontSize: breit ? 21 * um : 16.5, height: 1.3, color: _tinte);
    Widget stimme(Rede x, Color farbe, double groesse) => Text.rich(
          TextSpan(
            children: [
              if (x.rolle != 'ferdl' || _u.lage != Lage.ruf) TextSpan(text: '${widget.programm.ensemble.stimmen[x.rolle]!.name.text}  ', style: s.marke.copyWith(fontSize: groesse * 0.7, color: _leise)),
              TextSpan(text: x.text.text),
            ],
          ),
          textAlign: TextAlign.center,
          style: s.kursiv.copyWith(fontSize: groesse, height: 1.2, color: farbe),
        );
    final inhalt = switch (_u.lage) {
      Lage.bereit => [
          Text(l.send_uebung_text, textAlign: TextAlign.center, style: text),
          const SizedBox(height: 8),
          Text(l.send_uebung_bereit, textAlign: TextAlign.center, style: text.copyWith(color: _rot, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          MKnopf(key: const ValueKey('uebung-los'), text: l.send_uebung_los, icon: Icons.play_arrow_rounded, onPressed: () => unawaited(_u.los())),
        ],
      Lage.ruf when r != null => [
          Semantics(liveRegion: true, child: stimme(r.rede, _tinte, g)),
          if (r.mal > 1)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < r.mal; i++)
                    Container(width: g * 0.7, height: g * 0.7, margin: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(shape: BoxShape.circle, color: i < _u.zahl ? _rot : null, border: Border.all(color: _rot, width: 2))),
                ],
              ),
            ),
          const SizedBox(height: 16),
          _Zeitband(_u),
        ],
      Lage.richtig when r != null => [
          if (_u.sagt case final x?) stimme(x, _tinte, g * 0.8) else ...[Icon(Icons.check_rounded, size: g * 2, color: _gruen), stimme(r.rede, _leise, g * 0.7)],
        ],
      Lage.falsch when r != null => [
          DingBild(r.ding, groesse: breit ? 120 * um : 64),
          const SizedBox(height: 4),
          Text(_u.statt == null ? l.send_uebung_nichts(_name(r.ding)) : l.send_uebung_statt(_name(r.ding), _name(_u.statt!)), textAlign: TextAlign.center, style: text.copyWith(color: _rot, fontWeight: FontWeight.w700)),
          if (_u.sagt case final x?) Padding(padding: const EdgeInsets.only(top: 6), child: stimme(x, _tinte, g * 0.7)),
        ],
      Lage.umraeumen => [Text(l.send_uebung_neu, textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: g, color: _tinte))],
      _ => [
          Text(l.send_uebung_punkte(_u.punkte), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: g * 1.5, height: 1.1, color: _tinte)),
          Text(_rekord ? l.send_uebung_bestwert : l.send_uebung_rekord(context.read<MetaStore>().uebungRekord), textAlign: TextAlign.center, style: text.copyWith(color: _rekord ? _rot : _leise)),
          if (_u.sagt case final x?) Padding(padding: const EdgeInsets.only(top: 8), child: stimme(x, _tinte, g * 0.7)),
          if (_abzeichen.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: AbzeichenZeilen(_abzeichen)),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              MKnopf(key: const ValueKey('uebung-nochmal'), text: l.send_uebung_nochmal, icon: Icons.replay_rounded, onPressed: _nochmal),
              MKnopf(text: l.send_alle, art: MKnopfArt.zweit, onPressed: widget.onZu),
            ],
          ),
        ],
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: _papier, borderRadius: const BorderRadius.all(Radius.circular(MMass.r6)), border: Border(top: BorderSide(color: switch (_u.lage) { Lage.falsch => _rot, Lage.richtig => _gruen, _ => _papier }, width: 7))),
      child: Center(child: SingleChildScrollView(padding: EdgeInsets.all(breit ? 22 : 12), child: Column(mainAxisSize: MainAxisSize.min, children: inhalt))),
    );
  }
}

/// Wie lange der Zettel noch gilt.
class _Zeitband extends StatefulWidget {
  const _Zeitband(this.uebung);
  final Uebung uebung;

  @override
  State<_Zeitband> createState() => _ZeitbandState();
}

class _ZeitbandState extends State<_Zeitband> {
  late final Timer _uhr;

  @override
  void initState() {
    super.initState();
    _uhr = Timer.periodic(const Duration(milliseconds: 60), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _uhr.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ExcludeSemantics(
          child: Container(
            height: 11,
            constraints: const BoxConstraints(maxWidth: 640),
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(color: Color(0x33B3261E), borderRadius: BorderRadius.all(Radius.circular(6))),
            child: FractionallySizedBox(widthFactor: widget.uebung.frist, child: const DecoratedBox(decoration: BoxDecoration(color: _rot, borderRadius: BorderRadius.all(Radius.circular(6))), child: SizedBox.expand())),
          ),
        ),
      );
}

/// Eine Tasse Kaffee, voll oder umgefallen.
class _Tasse extends CustomPainter {
  const _Tasse({required this.um});
  final bool um;

  @override
  void paint(Canvas c, Size g) {
    c
      ..save()
      ..scale(g.width / 40);
    final weiss = Paint()..color = um ? const Color(0xFF9A8E80) : const Color(0xFFF7F1E0), braun = Paint()..color = const Color(0xFF4A2A16);
    if (um) {
      c
        ..drawOval(const Rect.fromLTRB(2, 29, 27, 36), braun)
        ..translate(24, 26)
        ..rotate(-1.75)
        ..translate(-18, -22);
    }
    c
      ..drawArc(const Rect.fromLTRB(24, 14, 36, 27), -1.5, 3, false, Paint()
        ..color = weiss.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3)
      ..drawPath(
          Path()
            ..moveTo(6, 10)
            ..lineTo(29, 10)
            ..cubicTo(29, 24, 25, 31, 17.5, 31)
            ..cubicTo(10, 31, 6, 24, 6, 10)
            ..close(),
          weiss)
      ..drawOval(const Rect.fromLTRB(6, 7, 29, 13), Paint()..color = const Color(0xFFD9CDB6));
    if (!um) {
      c
        ..drawOval(const Rect.fromLTRB(8, 8, 27, 12.4), braun)
        ..drawPath(
            Path()
              ..moveTo(14, 5)
              ..quadraticBezierTo(11, 2, 14, -1)
              ..moveTo(21, 5)
              ..quadraticBezierTo(18, 2, 21, -1),
            Paint()
              ..color = const Color(0x88FFFFFF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Tasse alt) => alt.um != um;
}
