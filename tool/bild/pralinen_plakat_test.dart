// Malt das Plakat der langen Ermittlung „Wie schmeckt sie?“ für die Startseite: eine Pralinenschachtel, in jeder
// Mulde sitzt jemand aus der Fabrik, und die in der Mitte ist leer.
//   flutter test --no-pub tool/bild/pralinen_plakat_test.dart  →  build/plakate/pralinen.png (freigestellt, 1200 × 800)
// Der Raum dahinter: BREIT=1 AKTE=zartbitter_02 flutter test --no-pub tool/bild/kapitelbilder_test.dart, das Bild aus
// build/titelkulissen/ als assets/kulissen/pralinen_1.webp ablegen. Danach tool/bild/plakate_klein.sh.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/stift.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';

/// Wer wo sitzt, von hinten links nach vorn rechts. Die Reihenfolge sagt nichts darüber, wer es war.
const _mulden = <(String, PortraitStimmung)?>[
  ('eugenie', PortraitStimmung.misstrauisch), ('balduin', PortraitStimmung.freundlich), ('florentin', PortraitStimmung.erschrocken), //
  ('rosalie', PortraitStimmung.freundlich), null, ('kaspar', PortraitStimmung.ruhig),
  ('philippa', PortraitStimmung.misstrauisch), ('finchen', PortraitStimmung.freundlich), ('valentin', PortraitStimmung.ruhig),
];

const _gold = Color(0xFFE9B85C), _tief = Color(0xFF3A0E1E), _satin = Color(0xFF8E2148), _pappe = Color(0xFF6C1836);

void main() {
  test('Plakat', () async {
    final j = jsonDecode(File('content/party/zartbitter/figuren.json').readAsStringSync()) as Map<String, dynamic>;
    final figuren = {for (final f in (j['figuren'] as List).cast<Map<String, dynamic>>()) f['id']: f};
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    _schachtel(c);
    for (var r = 0; r < 3; r++) {
      final rand = 318.0 + r * 216, halb = 332.0 + r * 12;
      for (var s = 0; s < 3; s++) {
        final mitte = Offset(600 + (s - 1) * halb * 0.69, rand), b = 104.0 + r * 5;
        _mulde(c, mitte, b, hinten: true);
        if (_mulden[r * 3 + s] case (final wer, final miene)) {
          final g = 296.0 + r * 14;
          c.save();
          // Die Schultern verschwinden im Förmchen, nichts ragt über dessen Rand hinaus.
          c.clipPath(Path()
            ..addRect(Rect.fromLTRB(mitte.dx - b * 0.96, 0, mitte.dx + b * 0.96, rand))
            ..addOval(Rect.fromCenter(center: mitte, width: b * 1.92, height: 48)));
          c.translate(mitte.dx - g / 2, rand - g * 0.795);
          PortraitPainter(look: LookDef.fromJson(renderLook(figuren[wer]!.cast<String, Object?>())), background: false, stimmung: miene, fein: true).paint(c, Size.square(g));
          c.restore();
        } else {
          _loeffel(c, mitte);
        }
        _mulde(c, mitte, b, hinten: false);
      }
    }
    _vorn(c);
    final b = await rec.endRecording().toImage(1200, 800);
    File('build/plakate/pralinen.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
  });
}

Paint _v(Offset a, Offset b, List<Color> f, [List<double>? s]) => Paint()..shader = ui.Gradient.linear(a, b, f, s ?? [for (var i = 0; i < f.length; i++) i / (f.length - 1)]);

/// Der offene Kasten, innen mit Satin ausgelegt; rechts lehnt der Deckel, links liegt, was herausgefallen ist.
void _schachtel(Canvas c) {
  // Der Deckel mit seiner Schleife.
  c.save();
  c.translate(1040, 520);
  c.rotate(0.24);
  final deckel = RRect.fromRectAndRadius(const Rect.fromLTWH(-190, -300, 380, 560), const Radius.circular(16));
  c.drawRRect(deckel.shift(const Offset(-10, 14)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
  c.drawRRect(deckel, _v(const Offset(-190, -300), const Offset(190, 260), const [Color(0xFFA62C58), _pappe, Color(0xFF4A1026)]));
  c.drawRRect(deckel.deflate(16), Paint()..color = _gold..style = PaintingStyle.stroke..strokeWidth = 4);
  c.drawRRect(deckel.deflate(26), Paint()..color = _gold.withValues(alpha: 0.6)..style = PaintingStyle.stroke..strokeWidth = 1.6);
  c.drawRect(const Rect.fromLTWH(62, -300, 44, 560), _v(const Offset(62, 0), const Offset(106, 0), const [Color(0xFFB98234), Color(0xFFF6D48C), Color(0xFFC08A3A)]));
  _schleife(c, const Offset(84, -120), 1.25);
  c.restore();
  // Links: zwei lose Pralinen und das Schwein, das auf eine dritte wartet.
  void ding(String was, Offset o, double g, double w) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(w);
    c.scale(g);
    fundstuecke[was]!.male(Stift(c, 7));
    c.restore();
  }

  ding('schwein', const Offset(100, 692), 7.4, -0.04);
  ding('praline', const Offset(176, 560), 13, 0.3);
  ding('praline', const Offset(70, 540), 10, -0.5);

  // Der Kasten selbst: hinten schmaler als vorn.
  final innen = Path()..addPolygon(const [Offset(268, 176), Offset(932, 176), Offset(976, 800), Offset(224, 800)], true);
  final aussen = Path()..addPolygon(const [Offset(246, 156), Offset(954, 156), Offset(1002, 800), Offset(198, 800)], true);
  c.drawPath(aussen.shift(const Offset(0, 10)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22));
  c.drawPath(aussen, _v(const Offset(200, 160), const Offset(1000, 800), const [Color(0xFFB23A66), _pappe]));
  c.drawPath(aussen, Paint()..color = _gold..style = PaintingStyle.stroke..strokeWidth = 5..strokeJoin = StrokeJoin.round);
  c.save();
  c.clipPath(innen);
  c.drawPath(innen, _v(const Offset(600, 170), const Offset(600, 800), const [_tief, Color(0xFF6B1836), _satin]));
  // Satinfalten.
  final z = math.Random(3);
  for (var i = 0; i < 46; i++) {
    final x = 230 + z.nextDouble() * 740, y = 180 + z.nextDouble() * 600;
    c.drawLine(Offset(x, y), Offset(x + z.nextDouble() * 60 - 30, y + 50 + z.nextDouble() * 60), Paint()
      ..color = (i.isEven ? Colors.white : Colors.black).withValues(alpha: 0.07)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
  }
  c.drawRect(const Rect.fromLTWH(220, 170, 760, 46), _v(const Offset(0, 170), const Offset(0, 216), const [Color(0x99000000), Color(0x00000000)]));
  c.restore();
}

/// Ein gefälteltes Papierförmchen: erst der hintere Rand mit dem Dunkel darin, nach dem Kopf die vordere Wand.
void _mulde(Canvas c, Offset m, double b, {required bool hinten}) {
  const h = 62.0, tief = 25.0;
  final rand = Rect.fromCenter(center: m, width: b * 2, height: tief * 2);
  if (hinten) {
    c.drawOval(rand.shift(const Offset(0, 40)).inflate(6), Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    final p = Path();
    const n = 22;
    for (var i = 0; i <= n; i++) {
      final w = math.pi + math.pi * i / n, o = m + Offset(math.cos(w) * b, math.sin(w) * tief - (i.isOdd ? 9 : 0));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    p.arcTo(rand, 0, math.pi, false);
    c.drawPath(p, _v(rand.topCenter, rand.bottomCenter, const [Color(0xFFB07A34), Color(0xFF4A2A14)]));
    c.drawOval(rand.deflate(7), _v(rand.topCenter, rand.bottomCenter, const [Color(0xFF1C0A08), Color(0xFF3B1C10)]));
    return;
  }
  // Vorn: jede Falte einzeln, links im Licht, rechts im Schatten.
  const n = 17;
  final unten = m + const Offset(0, h);
  Offset oben(double t) => m + Offset(-math.cos(math.pi * t) * b, math.sin(math.pi * t) * tief);
  Offset fuss(double t) => Offset(unten.dx - math.cos(math.pi * t) * b * 0.74, unten.dy - 14 + math.sin(math.pi * t) * tief * 0.8);
  for (var i = 0; i < n; i++) {
    final t0 = i / n, t1 = (i + 1) / n, tm = (t0 + t1) / 2, licht = 0.5 + 0.5 * math.cos((tm - 0.3) * math.pi);
    final a = Color.lerp(const Color(0xFF7C4A1C), const Color(0xFFFFE2A2), licht)!, d = Color.lerp(const Color(0xFF55300F), const Color(0xFFD39C46), licht)!;
    final spitze = oben(tm) - const Offset(0, 8);
    c.drawPath(Path()..addPolygon([oben(t0), spitze, fuss(tm), fuss(t0)], true), Paint()..color = a);
    c.drawPath(Path()..addPolygon([spitze, oben(t1), fuss(t1), fuss(tm)], true), Paint()..color = d);
  }
}

/// Die leere Mulde: ein goldener Löffel, der darin steckt, und ein Schein um ihn.
void _loeffel(Canvas c, Offset m) {
  final o = m - const Offset(0, 74);
  c.drawCircle(o, 150, Paint()..shader = ui.Gradient.radial(o, 150, const [Color(0x88FFD98A), Color(0x33FFB85C), Color(0x00FFB85C)], const [0, 0.45, 1]));
  c.save();
  c.translate(m.dx + 6, m.dy + 6);
  c.rotate(0.13);
  // Stiel mit rundem Ende, oben die Laffe: Er steht auf dem Kopf, wie man einen Löffel nie zurückstellt.
  final stiel = Path()
    ..moveTo(-6, 0)
    ..lineTo(-4.5, -96)
    ..lineTo(4.5, -96)
    ..lineTo(6, 0)
    ..close();
  final laffe = Rect.fromCenter(center: const Offset(0, -136), width: 62, height: 92);
  final gold = _v(const Offset(-30, -170), const Offset(30, -60), const [Color(0xFFFFF1C2), Color(0xFFE9B85C), Color(0xFF9A6420)]);
  c.drawPath(stiel, _v(const Offset(-6, 0), const Offset(6, 0), const [Color(0xFFFFE7A8), Color(0xFFD79F42), Color(0xFF8A5A1C)]));
  c.drawOval(laffe, gold);
  c.drawOval(laffe.deflate(7), _v(const Offset(-20, -176), const Offset(20, -96), const [Color(0xFF9A6420), Color(0xFFDDA74A), Color(0xFFFFE9B0)]));
  // Ein Rest dunkle Schokolade darin.
  c.drawPath(
    Path()
      ..moveTo(-22, -128)
      ..cubicTo(-10, -140, 8, -118, 23, -134)
      ..cubicTo(24, -112, 10, -98, 0, -97)
      ..cubicTo(-12, -98, -23, -112, -22, -128)
      ..close(),
    Paint()..color = const Color(0xFF3A1A0E),
  );
  c.drawOval(Rect.fromCenter(center: const Offset(-9, -120), width: 12, height: 4), Paint()..color = const Color(0x55FFFFFF));
  c.restore();
  // Glanzlicht.
  final g = m + const Offset(-6, -166);
  for (final w in const [0.0, math.pi / 2]) {
    c.save();
    c.translate(g.dx, g.dy);
    c.rotate(w);
    c.drawPath(Path()..addPolygon(const [Offset(-26, 0), Offset(0, -2.6), Offset(26, 0), Offset(0, 2.6)], true), Paint()..color = const Color(0xEEFFFFFF));
    c.restore();
  }
}

void _schleife(Canvas c, Offset o, double g) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(g);
  final f = _v(const Offset(-70, -40), const Offset(70, 60), const [Color(0xFFFFE6AE), Color(0xFFD9A046), Color(0xFF93601E)]);
  for (final s in const [-1.0, 1.0]) {
    c.drawPath(Path()..moveTo(0, 0)..cubicTo(s * 20, -58, s * 86, -52, s * 74, -6)..cubicTo(s * 66, 22, s * 24, 14, 0, 0)..close(), f);
    c.drawPath(Path()..moveTo(0, 0)..cubicTo(s * 10, 30, s * 30, 60, s * 26, 96)..lineTo(s * 48, 82)..cubicTo(s * 48, 44, s * 26, 14, 0, 0)..close(), f);
    c.drawPath(Path()..moveTo(s * 8, -4)..cubicTo(s * 30, -30, s * 56, -30, s * 62, -10), Paint()..color = const Color(0x66522F0C)..style = PaintingStyle.stroke..strokeWidth = 3);
  }
  c.drawOval(Rect.fromCenter(center: Offset.zero, width: 26, height: 30), f);
  c.restore();
}

/// Die Vorderkante des Kastens.
void _vorn(Canvas c) {
  final p = Path()..addPolygon(const [Offset(200, 786), Offset(1000, 786), Offset(1002, 800), Offset(198, 800)], true);
  c.drawPath(p, _v(const Offset(0, 786), const Offset(0, 800), const [_gold, Color(0xFFA86F28)]));
}
