import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/ziehnebel.dart';

void main() {
  const sicht = Rect.fromLTWH(-200, -100, 640, 360);
  void grau(Canvas c, Rect feld) => c.drawRect(feld, Paint()..color = const Color(0x80FFFFFF));

  test('Das Bild des Nebels gilt eine Weile und reicht ein paar Schritte weit', () {
    final nebel = Ziehnebel(), c = Canvas(PictureRecorder()), ort = Object();
    nebel.zeichne(c, ort, sicht, 1, grau);
    nebel.zeichne(c, ort, sicht.translate(20, 10), 1.1, grau);
    expect(nebel.gemalt, 1);
    nebel.zeichne(c, ort, sicht, 1.2, grau);
    expect(nebel.gemalt, 2, reason: 'er zieht weiter');
    nebel.zeichne(c, ort, sicht.translate(300, 0), 1.25, grau);
    expect(nebel.gemalt, 3, reason: 'die Kamera ist weitergefahren');
    nebel.zeichne(c, Object(), sicht.translate(300, 0), 1.25, grau);
    expect(nebel.gemalt, 4, reason: 'ein anderer Ort');
    nebel.dispose();
  });

  test('Über den Räumen liegt kein Nebel', () async {
    final nebel = Ziehnebel(), aufnahme = PictureRecorder();
    nebel.zeichne(Canvas(aufnahme)..translate(-sicht.left, -sicht.top), Object(), sicht, 1, grau, frei: (x, y) => x > 100);
    final bild = aufnahme.endRecording().toImageSync(sicht.width.round(), sicht.height.round());
    final daten = (await bild.toByteData())!;
    int deckt(double x) => daten.getUint8(((180 * bild.width) + (x - sicht.left).round()) * 4 + 3);
    expect(deckt(-150), 0);
    expect(deckt(20), 0, reason: 'erst das Stück mit dem ersten freien Punkt zählt');
    expect(deckt(200), closeTo(0x80, 2));
    expect(deckt(430), closeTo(0x80, 2));
    bild.dispose();
    nebel.dispose();
  });
}
