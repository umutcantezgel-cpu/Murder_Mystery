// Malt Plakat und Hintergrund des Laternenboten für die Startseite:
//   flutter test --no-pub tool/bild/zeitung_plakat_test.dart
//   →  build/plakate/zeitung.png (freigestellt, 1200 × 800) und build/kulissen/zeitung_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/zeitung/papier.dart';
import 'package:mordakte/zeitung/zeitung_seite.dart';

import '../../test/party_widgets/hilfe.dart';

final _tinte = Paint()..color = MDruck.tinte;

/// Zeilen als Balken: Das Bild gilt für jede Sprache.
void _zeilen(Canvas c, Rect r, double hoehe, double abstand, int saat, {double deckung = 0.62}) {
  final z = math.Random(saat), p = Paint()..color = MDruck.tinte.withValues(alpha: deckung);
  for (var y = r.top; y + hoehe <= r.bottom; y += abstand) {
    final ende = y + abstand + hoehe > r.bottom ? r.left + r.width * 0.55 : r.right - z.nextDouble() * r.width * 0.05;
    for (var x = r.left; x < ende;) {
      final b = math.min(ende - x, hoehe * (2 + z.nextDouble() * 6));
      if (b > hoehe * 0.8) c.drawRect(Rect.fromLTWH(x, y, b, hoehe), p);
      x += b + hoehe * 0.75;
    }
  }
}

/// Ein Kreuzworträtsel um den Namen des Spiels.
void _gitter(Canvas c, Offset o, double e) {
  const waage = 'MORDAKTE';
  const runter = {0: (1, 4), 3: (2, 5), 5: (3, 5), 7: (1, 3)};
  void feld(int x, int y, [String? b, bool gelb = false]) {
    final r = Rect.fromLTWH(o.dx + x * e, o.dy + y * e, e, e);
    c
      ..drawRect(r, Paint()..color = gelb ? textmarker : const Color(0xFFFDFAF2))
      ..drawRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = e * 0.045..color = MDruck.tinte);
    if (b == null) return;
    final t = TextPainter(text: TextSpan(text: b, style: MDruckSchrift.hand.copyWith(fontSize: e * 0.94, height: 1)), textDirection: TextDirection.ltr)..layout();
    t.paint(c, r.center - Offset(t.width / 2, t.height / 2));
  }

  for (final MapEntry(key: x, value: (oben, laenge)) in runter.entries) {
    for (var y = 3 - oben; y < 3 - oben + laenge; y++) {
      feld(x, y);
    }
  }
  for (var i = 0; i < waage.length; i++) {
    feld(i, 3, waage[i], i == 0 || i == 5);
  }
}

void _ding(Canvas c, String was, Offset o, double k, double w, [int samen = 3, Color? farbe]) {
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(w)
    ..scale(k);
  maleFundstueck(c, was, samen, farbe: farbe);
  c.restore();
}

/// Ein Zeitungsblatt, 760 breit und 700 hoch, um den Nullpunkt.
void _blatt(Canvas c, {bool voll = true, int saat = 1}) {
  const r = Rect.fromLTWH(-380, -350, 760, 700);
  c
    ..drawRect(r.shift(const Offset(6, 14)), Paint()..color = const Color(0xA0000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16))
    ..drawRect(r, Paint()..color = zeitungspapier);
  if (!voll) {
    _zeilen(c, const Rect.fromLTWH(-340, -310, 680, 620), 9, 22, saat, deckung: 0.35);
    return;
  }
  // Kopf: große Laterne zwischen Zierlinien und Rauten.
  for (final s in const [-1.0, 1.0]) {
    for (final (y, b, h) in const [(-296.0, 170.0, 5.0), (-272.0, 250.0, 13.0), (-248.0, 170.0, 5.0)]) {
      c.drawRect(Rect.fromCenter(center: Offset(s * 205, y), width: b, height: h), _tinte);
    }
    for (final x in const [104.0, 306.0]) {
      for (final y in const [-296.0, -248.0]) {
        c.drawPath(Path()..addPolygon([Offset(s * x - 10, y), Offset(s * x, y - 10), Offset(s * x + 10, y), Offset(s * x, y + 10)], true), _tinte);
      }
    }
  }
  c.save();
  c.translate(-58, -346);
  const Laternenmaler().paint(c, const Size(116, 140));
  c.restore();
  c
    ..drawRect(const Rect.fromLTWH(-345, -198, 690, 6), _tinte)
    ..drawRect(const Rect.fromLTWH(-345, -188, 690, 2), _tinte);
  // Links Schlagzeile, Foto und Text, rechts das Rätsel.
  _zeilen(c, const Rect.fromLTWH(-345, -166, 300, 66), 24, 38, 3, deckung: 1);
  c
    ..save()
    ..translate(-345, -88);
  const Fotomaler('uhr', 4).paint(c, const Size(300, 190));
  c
    ..drawRect(const Rect.fromLTWH(0, 0, 300, 190), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = MDruck.tinte)
    ..restore();
  _zeilen(c, const Rect.fromLTWH(-345, 124, 300, 200), 8, 19, 8);
  _zeilen(c, const Rect.fromLTWH(-5, 178, 350, 146), 8, 19, 5);
  _gitter(c, const Offset(-3, -170), 43.5);
}

class _Plakat extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    c.translate(600, 408);
    for (final (x, y, w) in const [(-120.0, 6.0, -0.17), (128.0, 10.0, 0.14)]) {
      c
        ..save()
        ..translate(x, y)
        ..rotate(w)
        ..scale(0.94);
      _blatt(c, voll: false, saat: x.toInt().abs());
      c.restore();
    }
    c
      ..save()
      ..rotate(-0.045);
    _blatt(c);
    c.restore();
    _ding(c, 'schere', const Offset(-404, 200), 13.5, -0.5);
    _ding(c, 'bleistift', const Offset(330, 128), 12.5, -0.75);
    _ding(c, 'tasse', const Offset(452, -232), 17, 0.3);
  }

  @override
  bool shouldRepaint(_Plakat alt) => false;
}

class _Kulisse extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    final r = Offset.zero & size;
    c.drawRect(r, Paint()..color = const Color(0xFF3A2A1E));
    for (final (i, (x, y, w)) in const [(200.0, 760.0, 0.35), (1480.0, 180.0, 0.5), (1430.0, 800.0, -0.2), (560.0, 120.0, -0.4), (180.0, 220.0, 0.12)].indexed) {
      c
        ..save()
        ..translate(x, y)
        ..rotate(w)
        ..scale(1.2);
      _blatt(c, voll: false, saat: 20 + i);
      c.restore();
    }
    c
      ..save()
      ..translate(960, 520)
      ..rotate(0.07)
      ..scale(1.42);
    _blatt(c);
    c.restore();
    _ding(c, 'tasse', const Offset(250, 560), 26, 0.4);
    _ding(c, 'bleistift', const Offset(1330, 660), 18, -0.6);
    c.drawRect(
      r,
      Paint()
        ..blendMode = BlendMode.modulate
        ..shader = ui.Gradient.radial(const Offset(980, 300), 1150, const [Color(0xFFFFE2A6), Color(0xFF93744A), Color(0xFF26364A), Color(0xFF101A26)], const [0, 0.38, 0.75, 1]),
    );
  }

  @override
  bool shouldRepaint(_Kulisse alt) => false;
}

void main() {
  setUpAll(echteSchriften);

  Future<void> male(WidgetTester t, String datei, Size g, CustomPainter bild) => t.runAsync(() async {
    final band = ui.PictureRecorder();
    bild.paint(Canvas(band), g);
    final b = await band.endRecording().toImage(g.width.toInt(), g.height.toInt());
    File(datei)
      ..createSync(recursive: true)
      ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    b.dispose();
  });

  testWidgets('Plakat', (t) => male(t, 'build/plakate/zeitung.png', const Size(1200, 800), _Plakat()));
  testWidgets('Zeitungen im Laternenlicht', (t) => male(t, 'build/kulissen/zeitung_1.png', const Size(1600, 900), _Kulisse()));
}
