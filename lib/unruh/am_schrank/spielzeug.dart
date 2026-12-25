import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/haptics.dart';
import '../bild/holz.dart';
import '../bild/kleinteile.dart';
import '../werke/mosaik.dart';
import '../werke/spieluhr.dart';
import '../werke/wetterhaus.dart';
import 'teile.dart';

/// Neun Kacheln zum Drehen, darunter das Schild mit dem Namen des Musters.
class Mosaikbild extends Werkbild<Mosaikfach> {
  const Mosaikbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Mosaikbild> createState() => _MosaikbildState();
}

class _MosaikbildState extends State<Mosaikbild> {
  /// Zählt immer weiter, damit sich jede Kachel stets rechtsherum dreht.
  late List<int> _dreh = [...widget.fach.anfang];

  @override
  void didUpdateWidget(Mosaikbild alt) {
    super.didUpdateWidget(alt);
    if (!listEquals(alt.fach.anfang, widget.fach.anfang)) _dreh = [...widget.fach.anfang];
  }

  void _drehe(int i) {
    Haptics.selection();
    Klang.instanz.spiele('rasten', laut: 0.6);
    setState(() => _dreh[i]++);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), stille = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final g = math.min(math.min(box.maxWidth * 0.94, 420.0), box.maxHeight - 118), k = (g - 28 - 8) / 3;
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 44, child: Messingschild(widget.vorrat.wort('muster', f.name), groesse: 24)),
              const SizedBox(height: 8),
              SizedBox.square(
                dimension: g,
                child: CustomPaint(
                  painter: const Holzflaeche(saat: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (var i = 0; i < Musterbuch.kacheln; i++)
                          Semantics(
                            button: true,
                            enabled: !f.fertig,
                            label: l.unruh_kachel(i + 1, _dreh[i] % 4),
                            excludeSemantics: true,
                            onTap: f.fertig ? null : () => _drehe(i),
                            child: MTipp(
                              key: ValueKey('kachel-$i'),
                              onTap: f.fertig ? null : () => _drehe(i),
                              child: AnimatedRotation(
                                turns: (f.fertig ? f.muster.drehung[i] : _dreh[i]) / 4,
                                duration: Duration(milliseconds: stille || f.fertig ? 0 : 170),
                                curve: Curves.easeOutBack,
                                child: SizedBox.square(
                                  dimension: k,
                                  child: AlsBild(child: CustomPaint(painter: Kleinbild((c, s) => maleKachel(c, Offset.zero & s, f.muster.arten[i], 0), f.muster.arten[i]))),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(height: 54, width: math.min(g, 300), child: Beinknopf(key: const ValueKey('mosaik-fertig'), name: l.unruh_rahmen_zu, onTap: f.fertig ? null : () => widget.onTu([for (final d in _dreh) d % 4]))),
            ],
          ),
        );
      },
    );
  }
}

/// Eine Walze mit Stiften, eine Kurbel und acht Tiere.
class Spieluhrbild extends Werkbild<Spieluhrfach> {
  const Spieluhrbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Spieluhrbild> createState() => _SpieluhrbildState();
}

/// So hoch klingt ein Ton, von unten nach oben.
const spieluhrhoehe = [0.75, 0.945, 1.125, 1.5];

class _SpieluhrbildState extends State<Spieluhrbild> {
  Timer? _takt;

  /// So viele Töne sind schon zu sehen.
  int _bis = 0;

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  void _kurbel() {
    _takt?.cancel();
    Haptics.light();
    setState(() => _bis = 0);
    _ton();
    _takt = Timer.periodic(const Duration(milliseconds: 560), (t) => _bis >= Liederbuch.toene ? t.cancel() : _ton());
  }

  void _ton() {
    Klang.instanz.spiele('taste_spieluhr_75', tonhoehe: spieluhrhoehe[widget.fach.lied[_bis]]);
    setState(() => _bis++);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), tiere = widget.vorrat.worte('tier');
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(box.maxWidth, 540.0), h = math.min(box.maxHeight, 440.0), viele = b > 480, reihen = viele ? 2 : 4, knopf = ((h * (viele ? 0.36 : 0.5) - 6 * (reihen - 1)) / reihen).clamp(40.0, 66.0);
        final walze = math.max(80.0, h - reihen * (knopf + 6) - 8);
        return Center(
          child: SizedBox(
            width: b,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: walze,
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          label: l.unruh_lied([for (final h in f.lied) '${h + 1}'].join(', ')),
                          child: AlsBild(rand: 3, child: CustomPaint(size: Size.infinite, painter: _Walze(f.lied, f.fertig ? 99 : _bis))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: math.min(118, b * 0.3),
                        child: Beinknopf(
                          key: const ValueKey('kurbel'),
                          name: l.unruh_kurbel,
                          onTap: f.fertig ? null : _kurbel,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.rotate_right_rounded, size: 40, color: Holz.tinte),
                              FittedBox(fit: BoxFit.scaleDown, child: Text(l.unruh_kurbel, style: MDruckSchrift.text.copyWith(fontSize: 18, height: 1.1, fontWeight: FontWeight.w700))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                for (var r = 0; r < reihen; r++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: SizedBox(
                      height: knopf,
                      child: Row(
                        children: [
                          for (var i = r * tiere.length ~/ reihen; i < (r + 1) * tiere.length ~/ reihen; i++) ...[
                            if (i > r * tiere.length ~/ reihen) const SizedBox(width: 6),
                            Expanded(child: Beinknopf(key: ValueKey('tier-$i'), name: tiere[i], onTap: f.fertig ? null : () => widget.onTu([i]))),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Walze extends CustomPainter {
  const _Walze(this.lied, this.bis);
  final List<int> lied;
  final int bis;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(14)), Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Holz.messingTief, Holz.messingHell, Holz.messing, Color(0xFF4A3410)], const [0, 0.3, 0.62, 1]));
    maleKante(c, r, radius: 14, breite: 3);
    maleLied(c, r.deflate(16), lied, linie: const Color(0x663A2608), punkt: const Color(0xFF3A1C0A), bis: bis, dicke: 2);
  }

  @override
  bool shouldRepaint(_Walze alt) => alt.bis != bis || alt.lied != lied;
}

/// Das Wetterhäuschen, daneben die Uhr, die man stellt.
class Wetterbild extends Werkbild<Wetterfach> {
  const Wetterbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Wetterbild> createState() => _WetterbildState();
}

class _WetterbildState extends State<Wetterbild> {
  int _stunde = 12;

  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), v = widget.vorrat, stunde = f.fertig ? f.stunde : _stunde;
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(box.maxWidth, 600.0), neben = b > 460 || b > box.maxHeight * 1.05, h = math.min(box.maxHeight, neben ? 330.0 : 480.0);
        final uhr = neben ? math.min(b * (b > 460 ? 0.5 : 0.54), h - 66) : math.min(b * 0.72, h * 0.46), haus = neben ? Size(b * (b > 460 ? 0.44 : 0.42), h - 20) : Size(b * 0.8, h - uhr - 76);
        final haeuschen = Semantics(
          label: '${v.wort('mond', f.mond)}, ${v.wort('figur', f.figur)}, ${v.wort('wochentag', f.tag)}',
          excludeSemantics: true,
          child: SizedBox.fromSize(size: haus, child: AlsBild(child: CustomPaint(painter: _Haeuschen(f.mond, f.figur, v.wort('wochentag', f.tag))))),
        );
        final stellen = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: uhr,
              child: Stack(
                children: [
                  Positioned.fill(child: AlsBild(child: CustomPaint(painter: _Zifferblatt(stunde)))),
                  for (var i = 1; i <= 12; i++)
                    Align(
                      alignment: Alignment(math.sin(i * math.pi / 6) * 0.86, -math.cos(i * math.pi / 6) * 0.86),
                      child: SizedBox.square(
                        dimension: uhr * 0.2,
                        child: Semantics(
                          button: true,
                          enabled: !f.fertig,
                          selected: stunde == i,
                          label: '$i',
                          excludeSemantics: true,
                          onTap: f.fertig ? null : () => _stelle(i),
                          child: MTipp(
                            key: ValueKey('stunde-$i'),
                            onTap: f.fertig ? null : () => _stelle(i),
                            child: Center(child: Text('$i', style: MDruckSchrift.titel.copyWith(fontSize: uhr * 0.1, height: 1, color: stunde == i ? MDruck.rot : MDruck.tinte))),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(width: math.min(uhr, 240), height: 52, child: Beinknopf(key: const ValueKey('uhr-stellen'), name: l.unruh_stellen, onTap: f.fertig ? null : () => widget.onTu([_stunde]))),
          ],
        );
        return Center(child: neben ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [haeuschen, SizedBox(width: b > 460 ? 24 : b * 0.03), stellen]) : Column(mainAxisSize: MainAxisSize.min, children: [haeuschen, const SizedBox(height: 10), stellen]));
      },
    );
  }

  void _stelle(int i) {
    Haptics.selection();
    Klang.instanz.spiele('rasten', laut: 0.6);
    setState(() => _stunde = i);
  }
}

class _Zifferblatt extends CustomPainter {
  const _Zifferblatt(this.stunde);
  final int stunde;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), r = s.width / 2;
    c
      ..drawCircle(o, r, messing(Offset.zero & s))
      ..drawCircle(o, r * 0.94, Paint()..color = MDruck.karteikarte)
      ..drawCircle(o, r * 0.6, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0x552A211B))
      ..drawLine(o, o + Offset.fromDirection(stunde * math.pi / 6 - math.pi / 2, r * 0.56), Paint()..color = MDruck.tinte..strokeWidth = r * 0.07..strokeCap = StrokeCap.round);
    maleSchraube(c, o, r * 0.08);
  }

  @override
  bool shouldRepaint(_Zifferblatt alt) => alt.stunde != stunde;
}

class _Haeuschen extends CustomPainter {
  const _Haeuschen(this.mond, this.figur, this.tag);
  final int mond, figur;
  final String tag;

  @override
  void paint(Canvas c, Size g) {
    final b = math.min(g.width, g.height * 1.05), h = math.min(g.height, b * 1.0), x = (g.width - b) / 2, y = g.height - h;
    Rect r(double l, double t, double re, double u) => Rect.fromLTRB(x + l * b, y + t * h, x + re * b, y + u * h);
    final wand = r(0.14, 0.34, 0.86, 0.9);
    maleHolz(c, wand, saat: 21, quer: true, von: Holz.hell, bis: Holz.mitte);
    // Dach mit Schnee darauf.
    final dach = Path()..addPolygon([r(0.5, 0, 0.5, 0).topLeft, r(1.0, 0.4, 1, 1).topLeft, r(0.9, 0.44, 1, 1).topLeft, r(0.5, 0.12, 1, 1).topLeft, r(0.1, 0.44, 1, 1).topLeft, r(0, 0.4, 1, 1).topLeft], true);
    c
      ..drawPath(Path()..addPolygon([r(0.5, 0.06, 1, 1).topLeft, r(0.88, 0.38, 1, 1).topLeft, r(0.12, 0.38, 1, 1).topLeft], true), Paint()..color = Holz.mitte)
      ..drawPath(dach, Paint()..color = const Color(0xFFE9EEF2))
      ..drawPath(dach.shift(Offset(0, h * 0.02)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = const Color(0x88203040));
    // Das Fenster mit dem Mond.
    final fenster = Rect.fromCircle(center: r(0.5, 0.31, 1, 1).topLeft, radius: h * 0.125);
    c
      ..drawCircle(fenster.center, h * 0.145, messing(fenster))
      ..drawCircle(fenster.center, h * 0.125, Paint()..color = const Color(0xFF14233F));
    maleMond(c, fenster.deflate(h * 0.035), mond, const Color(0xFFFFE9AE));
    // Zwei Türen. Wer draußen steht, steht auf dem Brett davor.
    for (final (i, l) in const [0.2, 0.54].indexed) {
      final tuer = r(l, 0.52, l + 0.26, 0.86);
      c.drawRRect(RRect.fromRectAndCorners(tuer, topLeft: Radius.circular(tuer.width / 2), topRight: Radius.circular(tuer.width / 2)), Paint()..color = const Color(0xFF1A0F08));
      if (figur == i) maleWetterfigur(c, Rect.fromLTRB(tuer.left - b * 0.02, tuer.top - h * 0.01, tuer.right + b * 0.02, tuer.bottom + h * 0.035), figur);
    }
    maleHolz(c, r(0.08, 0.86, 0.92, 0.91), saat: 5, quer: true, von: Holz.glanz, bis: Holz.mitte);
    if (figur < 2) maleWetterfigur(c, Rect.fromLTRB(r(figur == 0 ? 0.18 : 0.52, 0, 1, 1).left, r(0, 0.5, 1, 1).top, r(0, 0, figur == 0 ? 0.48 : 0.82, 1).right, r(0, 0, 1, 0.885).bottom), figur);
    // Das Kalenderblatt.
    final blatt = r(0.26, 0.9, 0.74, 1);
    c
      ..drawRect(blatt.shift(const Offset(1, 2)), Paint()..color = const Color(0x66000000))
      ..drawRect(blatt, Paint()..color = MDruck.karteikarte);
    final wort = TextPainter(text: TextSpan(text: tag, style: MDruckSchrift.titel.copyWith(fontSize: blatt.height * 0.66, height: 1)), textDirection: TextDirection.ltr, maxLines: 1)..layout();
    final m = math.min(1.0, blatt.width * 0.92 / wort.width);
    c
      ..save()
      ..translate(blatt.center.dx, blatt.center.dy)
      ..scale(m);
    wort.paint(c, Offset(-wort.width / 2, -wort.height / 2));
    c.restore();
    wort.dispose();
  }

  @override
  bool shouldRepaint(_Haeuschen alt) => alt.mond != mond || alt.figur != figur || alt.tag != tag;
}
