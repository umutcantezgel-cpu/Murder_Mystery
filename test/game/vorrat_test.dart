// Was im Browser auf Vorrat entsteht (lib/game/scene/vorrat.dart): kleine Stücke, und nie mehr auf einmal, als der Rechner
// nebenbei schafft.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/verteiler.dart';
import 'package:mordakte/game/scene/vorrat.dart';

Picture _aufnahme(void Function(Canvas c) male) {
  final rec = PictureRecorder();
  male(Canvas(rec));
  return rec.endRecording();
}

Image _klein() {
  final p = _aufnahme((c) => c.drawRect(const Rect.fromLTWH(0, 0, 4, 4), Paint()));
  final b = p.toImageSync(4, 4);
  p.dispose();
  return b;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Alles, was Umgebung und Straßen benutzen: Schichten, Löcher, Drehungen, Zuschnitte, Weichzeichner und Netze.
  void male(Canvas c) {
    c.drawRect(const Rect.fromLTWH(-20, -20, 300, 200), Paint()..color = const Color(0xFF406080));
    for (var i = 0; i < 700; i++) {
      c.drawCircle(Offset(i * 3.1 % 270, 90 + 80 * (i % 5 - 2) / 2), 9, Paint()..color = Color(0xFF000000 | (i * 987654321 & 0xFFFFFF)));
    }
    c
      ..save()
      ..translate(128, 60)
      ..rotate(0.6)
      ..scale(2, 1);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = const Color(0xFFFFD060);
    c.drawRect(const Rect.fromLTWH(-30, -20, 60, 40), p);
    // Derselbe Pinsel und derselbe Weg gehen gleich verändert weiter.
    final weg = Path()
      ..moveTo(-40, 0)
      ..lineTo(40, 6);
    c
      ..save()
      ..clipPath(Path()..addOval(const Rect.fromLTWH(-35, -30, 50, 60)))
      ..drawPath(weg, p..color = const Color(0xFFFF3060));
    weg.reset();
    c
      ..restore()
      ..drawOval(const Rect.fromLTWH(-8, -8, 16, 16), Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
      ..restore()
      ..saveLayer(const Rect.fromLTWH(20, 20, 200, 120), Paint()..color = const Color(0x90000000))
      ..drawRect(const Rect.fromLTWH(20, 20, 160, 100), Paint()..color = const Color(0xFF20C060))
      ..drawCircle(const Offset(100, 70), 40, Paint()..blendMode = BlendMode.dstOut)
      ..restore();
    final netz = Vertices(VertexMode.triangles, const [Offset(150, 100), Offset(230, 110), Offset(180, 170)], colors: const [Color(0xFFFF0000), Color(0xFF00FF00), Color(0xFF0000FF)]);
    Verteiler.inGrenzen(c, const Rect.fromLTRB(150, 100, 230, 170), () => c.drawVertices(netz, BlendMode.dst, Paint()));
    c
      ..save()
      ..clipRect(const Rect.fromLTWH(200, 0, 40, 60))
      ..drawPaint(Paint()..color = const Color(0x80FFFFFF))
      ..restore()
      ..drawRect(const Rect.fromLTWH(0, 150, 256, 60), Paint()..blendMode = BlendMode.dstOut);
  }

  test('Aus kleinen Bildern zusammengesetzt sieht eine Zeichnung aus wie am Stück', () async {
    const feld = Rect.fromLTWH(0, 0, 256, 192);
    final v = Verteiler(feld);
    male(v);
    final teile = v.fertig().ausschnitte(1.5);
    expect(teile.length, greaterThan(1), reason: 'Sonst prüft das hier nichts.');
    expect(teile.every((t) => t.wartet), isTrue);
    final paint = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.low;
    Future<List<int>> bild(void Function(Canvas c) was) async {
      final p = _aufnahme((c) => was(c
        ..scale(1.5)
        ..clipRect(feld)));
      return (await (await p.toImage(384, 288)).toByteData())!.buffer.asUint8List();
    }

    final ganz = await bild(male), geteilt = await bild((c) {
      for (final t in teile) {
        t.zeichne(c, paint);
      }
    });
    // Am Rand der Kreise rundet die Kantenglättung einzelne Punkte anders.
    final anders = [for (var i = 0; i < ganz.length; i++) if ((ganz[i] - geteilt[i]).abs() > 8) i];
    expect(anders.length, lessThan(ganz.length * 0.002));
    expect(teile.any((t) => t.wartet), isFalse);
    for (final t in teile) {
      t.dispose();
    }
  });

  test('Jedes Bild bekommt nur seine Striche, und wo nichts liegt, ist keines', () {
    const feld = Rect.fromLTWH(-512, 0, 1024, 512);
    void punkte(Canvas c) {
      for (var i = 0; i < 4000; i++) {
        c.drawCircle(Offset(i * 7.0 % 400, i * 11.0 % 500), 2, Paint());
      }
      c.drawRect(feld, Paint()..blendMode = BlendMode.dstOut);
    }

    final ganz = _aufnahme(punkte), v = Verteiler(feld);
    punkte(v);
    final teile = v.fertig().ausschnitte(1);
    expect(teile.fold(0, (s, t) => s + t.kosten), lessThan(ganz.approximateBytesUsed * 1.8));
    expect(teile.map((t) => t.kosten).reduce((a, b) => a > b ? a : b), lessThan(Vorrat.happen * 1.05));
    expect(teile.every((t) => t.dst.left >= -64), isTrue, reason: 'Links ist nichts.');
    ganz.dispose();
    for (final t in teile) {
      t.dispose();
    }
  });

  test('Nachschub kommt erst, wenn der letzte gezeichnet ist', () {
    final v = Vorrat(), b = _klein(), roh = (bild: b, kosten: Vorrat.happen);
    v
      ..beginne()
      ..gezeichnet(0, 10)
      ..gib(roh, 100);
    expect(v.frei, isFalse);
    v.gezeichnet(90, 10);
    expect(v.frei, isFalse, reason: 'Dieses Bild hatte schon vorher angefangen.');
    v.gezeichnet(100, 12);
    expect(v.frei, isTrue);
    final mehr = v.kraft;
    expect(mehr, greaterThan(Vorrat.happen), reason: 'Das ging nebenbei, also darf es mehr sein.');
    v
      ..gib(roh, 200)
      ..gib(roh, 200)
      ..gezeichnet(200, 200);
    expect(v.kraft, lessThan(mehr * 0.7), reason: 'Das hat man gesehen.');
    v
      ..gib(roh, 300)
      ..gib(roh, 300);
    expect(v.frei, isFalse);
    for (var i = 0; i < 40; i++) {
      v.beginne();
    }
    expect(v.frei, isTrue, reason: 'Bleibt die Meldung aus, geht es trotzdem weiter.');
    v.dispose();
    b.dispose();
  });
}
