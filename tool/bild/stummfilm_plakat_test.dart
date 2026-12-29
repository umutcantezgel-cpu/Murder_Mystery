// Malt Plakat und Hintergrund von „Kurbel und Klavier“ für die Startseite:
//   flutter test --no-pub tool/bild/stummfilm_plakat_test.dart
//   →  build/plakate/stummfilm.png (freigestellt, 1200 × 800) und build/kulissen/stummfilm_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/dinge.dart';
import 'package:mordakte/stummfilm/kulissen.dart';
import 'package:mordakte/stummfilm/orte.dart';
import 'package:mordakte/stummfilm/puppen.dart';
import 'package:mordakte/stummfilm/schatten.dart';

void main() {
  Future<void> lege(WidgetTester t, String datei, Size g, void Function(Canvas c) male) => t.runAsync(() async {
        final rec = ui.PictureRecorder();
        male(Canvas(rec));
        final b = await rec.endRecording().toImage(g.width.round(), g.height.round());
        File(datei)
          ..createSync(recursive: true)
          ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      });

  testWidgets('Plakat', (t) => lege(t, 'build/plakate/stummfilm.png', const Size(1200, 800), _plakat));
  testWidgets('Saal', (t) => lege(t, 'build/kulissen/stummfilm_1.png', const Size(1600, 900), (c) {
        const Ortsbild(Ort.saal).paint(c, const Size(1600, 900));
        c.drawRect(const Rect.fromLTWH(0, 0, 1600, 900), Paint()..color = const Color(0x33120605));
      }));
}

Paint _v(int c) => Paint()..color = Color(c);

const _mond = Offset(610, 326);

void _plakat(Canvas c) {
  // Das Licht des Projektors, darin der Mond aus dem Film.
  c.drawCircle(_mond, 316, Paint()..shader = ui.Gradient.radial(_mond, 316, const [Color(0xFFFFF0C4), Color(0xFFF7CF86), Color(0xFFD58A3C)], const [0, 0.62, 1]));
  c.drawCircle(_mond, 316, _v(0xFF3A120E)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 12);
  final zug = _v(0x66A8601F)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 9
    ..strokeCap = StrokeCap.round;
  c.drawArc(Rect.fromCenter(center: _mond + const Offset(-84, -118), width: 84, height: 50), 0.2, 2.74, false, zug);
  c.drawArc(Rect.fromCenter(center: _mond + const Offset(84, -118), width: 84, height: 50), 0.2, 2.74, false, zug);
  c.drawArc(Rect.fromCenter(center: _mond + const Offset(0, -30), width: 130, height: 70), 0.35, 2.44, false, zug);
  _filmstreifen(c);
  _tasten(c);
  // Aus jeder Taste, die sie trifft, fliegt etwas auf.
  final p = Papier(filmtoene['gold']!), z = math.Random(5);
  for (final (x, y, g, w) in [(792.0, 250.0, 3.0, -0.3), (886.0, 156.0, 2.4, -0.1), (984.0, 236.0, 2.1, 0.1), (1074.0, 120.0, 1.8, -0.2), (716.0, 118.0, 1.9, 0.1)]) {
    c.save();
    c.translate(x, y);
    c.rotate(w);
    c.scale(g);
    maleDing(c, z.nextInt(4) == 0 ? 'note' : 'vogel', p, z.nextDouble() * 9);
    c.restore();
  }
  void figur(String wer, String was, double phase, double x, double y, double g, {double wehen = 0.8, bool links = false, String? haelt}) {
    c.save();
    c.translate(x, y);
    c.scale(links ? -g : g, g);
    final griffe = male(c, puppen[wer]!, haltung(was, phase), wehen: wehen, zeit: 0.4);
    if (haelt != null) {
      c.translate(griffe.hand.dx, griffe.hand.dy);
      maleDing(c, haelt, p, 1);
    }
    c.restore();
  }

  figur('habicht', 'laeuft', 0.3, 268, 690, 3.9);
  figur('uhu', 'droht', 0.4, 1030, 676, 3.5, wehen: 0.2, links: true, haelt: 'kaestchen');
  figur('nachtigall', 'springt', 0.35, 652, 596, 4.1);
  figur('spatz', 'laeuft', 0.1, 474, 748, 3.5, wehen: 0.6);
}

/// Ein Stück Film schlägt einen Bogen um den Mond.
void _filmstreifen(Canvas c) {
  final bahn = Path()
    ..moveTo(-20, 210)
    ..cubicTo(180, 20, 250, 330, 470, 236)
    ..cubicTo(760, 110, 860, 30, 1220, 96);
  final m = bahn.computeMetrics().first;
  final rand = Path(), unten = <Offset>[];
  for (var d = 0.0; d <= m.length; d += 6) {
    final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx) * 46;
    d == 0 ? rand.moveTo((t.position + n).dx, (t.position + n).dy) : rand.lineTo((t.position + n).dx, (t.position + n).dy);
    unten.add(t.position - n);
  }
  for (final o in unten.reversed) {
    rand.lineTo(o.dx, o.dy);
  }
  rand.close();
  c.drawPath(rand, _v(0xFF1B0F12));
  final loch = _v(0xFFF1D49A);
  for (var d = 12.0; d < m.length; d += 27) {
    final t = m.getTangentForOffset(d)!;
    c.save();
    c.translate(t.position.dx, t.position.dy);
    c.rotate(math.atan2(t.vector.dy, t.vector.dx));
    for (final y in const [-37.0, 37.0]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0, y), width: 12, height: 9), const Radius.circular(2)), loch);
    }
    c.restore();
  }
  var i = 0;
  for (var d = 46.0; d < m.length; d += 86, i++) {
    final t = m.getTangentForOffset(d)!;
    c.save();
    c.translate(t.position.dx, t.position.dy);
    c.rotate(math.atan2(t.vector.dy, t.vector.dx));
    c.drawRect(Rect.fromCenter(center: Offset.zero, width: 76, height: 54), _v(const [0xFF9CC4D8, 0xFFE9A07C, 0xFFB9CF92, 0xFFEFD49A][i % 4]));
    c.translate(0, 26);
    c.scale(0.5);
    male(c, puppen[const ['nachtigall', 'habicht', 'spatz', 'dohle'][i % 4]]!, haltung(const ['tanzt', 'geht', 'laeuft', 'winkt'][i % 4], i * 0.37), zeit: 0.4);
    c.restore();
  }
}

/// Das Dach, über das sie rennen, ist eine Klaviatur.
void _tasten(Canvas c) {
  const hinten = 588.0, vorn = 744.0, n = 15;
  // Von hinten nach vorn wird es breiter.
  double x(double i, double t) => 600 + (i - n / 2) * (66 + 18 * t);
  final decke = Path()
    ..moveTo(x(-0.5, 0), hinten - 26)
    ..lineTo(x(n + 0.5, 0), hinten - 26)
    ..lineTo(x(n + 0.35, 1), 800)
    ..lineTo(x(-0.35, 1), 800)
    ..close();
  c.drawPath(decke, _v(0xFF2A0F0D));
  c.drawPath(
      Path()
        ..moveTo(x(-0.1, 0), hinten - 12)
        ..lineTo(x(n + 0.1, 0), hinten - 12)
        ..lineTo(x(n + 0.05, 0), hinten)
        ..lineTo(x(-0.05, 0), hinten)
        ..close(),
      _v(0xFFB3262A));
  const gedrueckt = {3, 8, 12};
  for (var i = 0; i < n; i++) {
    final tief = gedrueckt.contains(i), y = vorn + (tief ? 12 : 0);
    final f = Path()
      ..moveTo(x(i + 0.03, 0), hinten)
      ..lineTo(x(i + 0.97, 0), hinten)
      ..lineTo(x(i + 0.97, 1), y)
      ..lineTo(x(i + 0.03, 1), y)
      ..close();
    c.drawPath(f, Paint()..shader = ui.Gradient.linear(const Offset(0, hinten), Offset(0, y), [Color(tief ? 0xFFD9BE8C : 0xFFE9D8B4), Color(tief ? 0xFFF3DDA8 : 0xFFFFF6DF)]));
    c.drawRect(Rect.fromLTRB(x(i + 0.03, 1), y, x(i + 0.97, 1), y + 30), _v(tief ? 0xFFB99A66 : 0xFFD8C196));
  }
  for (var i = 0; i < n - 1; i++) {
    if (const {2, 6}.contains(i % 7)) continue;
    const bis = 0.6;
    final y = hinten + (vorn - hinten) * bis;
    final f = Path()
      ..moveTo(x(i + 0.7, 0), hinten)
      ..lineTo(x(i + 1.3, 0), hinten)
      ..lineTo(x(i + 1.3, bis), y)
      ..lineTo(x(i + 0.7, bis), y)
      ..close();
    c.drawPath(f, _v(0xFF17090A));
    c.drawPath(
        Path()
          ..moveTo(x(i + 0.78, 0), hinten)
          ..lineTo(x(i + 1.22, 0), hinten)
          ..lineTo(x(i + 1.2, bis), y - 14)
          ..lineTo(x(i + 0.8, bis), y - 14)
          ..close(),
        _v(0xFF3A2322));
  }
}
