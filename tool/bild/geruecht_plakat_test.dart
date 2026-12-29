// Malt Plakat und Hintergrund vom „Gerücht“ für die Startseite:
//   flutter test --no-pub tool/bild/geruecht_plakat_test.dart
//   →  build/plakate/geruecht.png (freigestellt, 1200 × 800) und build/kulissen/geruecht_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geruecht/kritzelei.dart';
import 'package:mordakte/geruecht/teile.dart' show Geruechtekueche;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte/unruh/bild/holz.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  Future<void> male(WidgetTester t, String datei, Size groesse, Widget bild) async {
    final rahmen = GlobalKey();
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), color: Colors.transparent, home: RepaintBoundary(key: rahmen, child: Material(type: MaterialType.transparency, child: bild))));
    await t.pump(const Duration(milliseconds: 100));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File(datei)
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      b.dispose();
    });
  }

  testWidgets('Plakat', (t) async {
    final leute = vorratVonPlatte('de').alibi.leute;
    LookDef look(String wer) => leute[wer]!.look;
    Widget person(LookDef l, double x, double y, double g) => Positioned(left: x - g / 2, top: y, child: Portrait(look: l, size: g, background: false));
    Widget block(Kritzelei b, double x, double y, double g, double w, LookDef l) => Positioned(
      left: x - g / 2 - 30,
      top: y,
      child: Transform.rotate(
        angle: w,
        child: SizedBox(
          width: g + 60,
          height: g + 20,
          child: Stack(
            children: [
              Positioned(left: 30, top: 0, child: CustomPaint(size: Size.square(g), painter: Blockmaler(b))),
              Positioned.fill(child: CustomPaint(painter: _Finger(Color(int.parse(l.skin.replaceFirst('#', 'FF'), radix: 16))))),
            ],
          ),
        ),
      ),
    );
    await male(
      t,
      'build/plakate/geruecht.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Schein())),
          person(look('alwine'), 262, 116, 430),
          person(look('didi'), 938, 116, 430),
          person(look('elfi'), 600, 40, 500),
          Positioned.fill(child: CustomPaint(painter: _Tisch())),
          block(Geruechtekueche.wanne, 236, 404, 268, -0.07, look('alwine')),
          block(Geruechtekueche.mond, 964, 404, 268, 0.07, look('didi')),
          block(Geruechtekueche.boot, 600, 380, 300, 0.02, look('elfi')),
          const Positioned.fill(child: CustomPaint(painter: _Stifte())),
        ],
      ),
    );
  });

  testWidgets('Die Leine in der Druckerei', (t) async {
    await male(t, 'build/kulissen/geruecht_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Druckerei()));
  });
}

/// Daumen am Rand des Blocks.
class _Finger extends CustomPainter {
  const _Finger(this.haut);
  final Color haut;

  @override
  void paint(Canvas c, Size s) {
    for (final d in const [-1.0, 1.0]) {
      final m = Offset(s.width / 2 + d * (s.width / 2 - 34), s.height * 0.62);
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(d * 0.35);
      final daumen = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(d * 6, 0), width: 62, height: 27), const Radius.circular(14));
      c
        ..drawRRect(daumen.shift(const Offset(0, 4)), Paint()..color = const Color(0x44000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
        ..drawRRect(daumen, Paint()..color = Color.lerp(haut, const Color(0xFF7A3B22), 0.12)!)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-d * 15, -1), width: 16, height: 15), const Radius.circular(7)), Paint()..color = Color.lerp(haut, Colors.white, 0.45)!)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Finger alt) => false;
}

/// Lampenlicht hinter den dreien.
class _Schein extends CustomPainter {
  const _Schein();

  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 360);
    c
      ..clipRect(const Rect.fromLTRB(0, 0, 1200, 700))
      ..drawOval(Rect.fromCenter(center: m, width: 1060, height: 640), Paint()..shader = ui.Gradient.radial(m, 530, const [Color(0xF2FFE3A0), Color(0xD9F0B066), Color(0xB8D9784E)], const [0, 0.7, 1], TileMode.clamp, Matrix4.diagonal3Values(1, 1, 1).storage))
      ..drawOval(Rect.fromCenter(center: m, width: 1060, height: 640), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xB3FFF0CC));
  }

  @override
  bool shouldRepaint(_Schein alt) => false;
}

class _Tisch extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTRB(60, 532, 1140, 728);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0, 12)), const Radius.circular(12)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14))
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)));
    maleHolz(c, r, saat: 4, von: Holz.hell, bis: Holz.dunkel);
    c
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, 5), Paint()..color = const Color(0x55FFF0CC))
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, 60), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + const Offset(0, 60), const [Color(0x66000000), Color(0x00000000)]))
      ..drawRect(Rect.fromLTWH(r.left, r.bottom - 24, r.width, 24), Paint()..color = const Color(0x55000000))
      ..restore();
  }

  @override
  bool shouldRepaint(_Tisch alt) => false;
}

/// Ein Buntstift von [von] nach [nach], die Spitze liegt bei [nach].
void _stift(Canvas c, Offset von, Offset nach, Color farbe, [double dick = 17]) {
  final lang = (nach - von).distance;
  c
    ..save()
    ..translate(von.dx, von.dy)
    ..rotate((nach - von).direction);
  final schaft = Rect.fromLTRB(0, -dick / 2, lang - dick * 1.6, dick / 2);
  c
    ..drawRect(schaft.shift(const Offset(2, 6)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
    ..drawPath(Path()..addPolygon([Offset(lang - dick * 1.6, -dick / 2), Offset(lang, 0), Offset(lang - dick * 1.6, dick / 2)], true), Paint()..color = const Color(0xFFE9C996))
    ..drawPath(Path()..addPolygon([Offset(lang - dick * 0.55, -dick * 0.17), Offset(lang, 0), Offset(lang - dick * 0.55, dick * 0.17)], true), Paint()..color = farbe)
    ..drawRRect(RRect.fromRectAndCorners(schaft, topLeft: const Radius.circular(4), bottomLeft: const Radius.circular(4)), Paint()..color = farbe)
    ..drawRect(Rect.fromLTRB(0, -dick / 2, schaft.right, -dick / 6), Paint()..color = const Color(0x40FFFFFF))
    ..drawRect(Rect.fromLTRB(0, dick / 5, schaft.right, dick / 2), Paint()..color = const Color(0x30000000))
    ..restore();
}

class _Stifte extends CustomPainter {
  const _Stifte();

  @override
  void paint(Canvas c, Size s) {
    _stift(c, const Offset(350, 712), const Offset(500, 690), kritzelfarben[1]);
    _stift(c, const Offset(850, 716), const Offset(705, 694), kritzelfarben[2]);
    _stift(c, const Offset(104, 700), const Offset(232, 708), kritzelfarben[4]);
    _stift(c, const Offset(1096, 688), const Offset(968, 706), kritzelfarben[3]);
  }

  @override
  bool shouldRepaint(_Stifte alt) => false;
}

/// In der Druckerei hängen die Zeichnungen an der Leine, unten liegt schon der Stapel für morgen.
class _Druckerei extends CustomPainter {
  const _Druckerei();

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF1C6B6D), Color(0xFF0F3F42)]));
    // Ziegel, kaum zu sehen.
    final fuge = Paint()..color = const Color(0x22FFFFFF)..strokeWidth = 2;
    for (var y = 0; y * 44 < 700; y++) {
      c.drawLine(Offset(0, y * 44.0), Offset(1600, y * 44.0), fuge);
      for (var x = 0; x * 110 < 1700; x++) {
        final o = Offset(x * 110.0 + (y.isOdd ? 55 : 0), y * 44.0);
        c.drawLine(o, o + const Offset(0, 44), fuge);
      }
    }
    const boden = 700.0;
    maleHolz(c, const Rect.fromLTRB(0, boden, 1600, 900), saat: 11, von: const Color(0xFF6B4A33), bis: const Color(0xFF2E1D14));
    _walze(c);
    // Leinen mit Blättern daran.
    final bilder = [Geruechtekueche.wanne, Geruechtekueche.dackel, Geruechtekueche.boot, Geruechtekueche.uboot, Geruechtekueche.mond, Geruechtekueche.wurst, Geruechtekueche.kuchen];
    void leine(double y, double haengt, List<(double, int, double)> was, double g) {
      double tief(double x) => y + haengt * 4 * (x / 1600) * (1 - x / 1600);
      c.drawPath(Path()..moveTo(0, y)..quadraticBezierTo(800, y + haengt * 2, 1600, y), Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = const Color(0xFFD8C6A0));
      for (final (x, b, w) in was) {
        c
          ..save()
          ..translate(x, tief(x) + 8)
          ..rotate(w)
          ..translate(-g / 2, 0);
        Blockmaler(bilder[b], loecher: false).paint(c, Size.square(g));
        c.drawRect(Rect.fromLTWH(0, 0, g, g), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = const Color(0x33000000));
        for (final k in const [0.14, 0.86]) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(g * k - 7, -20, 14, 42), const Radius.circular(3)), Paint()..color = const Color(0xFFC98F4E));
        }
        c.restore();
      }
    }

    leine(60, 50, const [(250, 1, 0.03), (560, 3, -0.03), (1010, 5, 0.02), (1380, 6, -0.04)], 196);
    leine(330, 34, const [(130, 0, -0.03), (690, 2, 0.03), (1190, 4, -0.02), (1500, 1, 0.05)], 236);
    _stapel(c, const Offset(420, 822));
    _stapel(c, const Offset(1130, 850));
    // Eine Lampe wirft den Kegel, ringsum ist Feierabend.
    c.drawRect(
      r,
      Paint()
        ..blendMode = BlendMode.modulate
        ..shader = ui.Gradient.radial(const Offset(820, 300), 1050, const [Color(0xFFFFEBBE), Color(0xFFC8A56E), Color(0xFF3E5A58), Color(0xFF16282A)], const [0, 0.35, 0.75, 1]),
    );
  }

  /// Die Presse dahinter: zwei Walzen, dazwischen läuft das Papier.
  void _walze(Canvas c) {
    const eisen = Color(0xFF29363A);
    c
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(830, 470, 1070, 760), const Radius.circular(18)), Paint()..color = eisen)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(1330, 470, 1500, 760), const Radius.circular(18)), Paint()..color = eisen);
    for (final (y, h, f) in const [(520.0, 74.0, Color(0xFF8D9A9A)), (614.0, 92.0, Color(0xFF6E7C7E))]) {
      final w = Rect.fromLTWH(1000, y, 400, h);
      c.drawRRect(RRect.fromRectAndRadius(w, const Radius.circular(10)), Paint()..shader = ui.Gradient.linear(w.topCenter, w.bottomCenter, [Color.lerp(f, Colors.white, 0.35)!, f, Color.lerp(f, Colors.black, 0.55)!], const [0, 0.4, 1]));
    }
    const bahn = Rect.fromLTWH(1040, 600, 320, 120);
    c.drawRect(bahn, Paint()..color = const Color(0xFFEDE4CF));
    final z = Paint()..color = const Color(0x88443C32);
    for (var i = 0; i < 5; i++) {
      c
        ..drawRect(Rect.fromLTWH(1060, 622.0 + i * 18, 120, 7), z)
        ..drawRect(Rect.fromLTWH(1200, 622.0 + i * 18, 140, 7), z);
    }
    c
      ..drawCircle(const Offset(948, 580), 66, Paint()..style = PaintingStyle.stroke..strokeWidth = 15..color = const Color(0xFFB7873C))
      ..drawCircle(const Offset(948, 580), 13, Paint()..color = const Color(0xFFB7873C));
    for (var i = 0; i < 5; i++) {
      c.drawLine(const Offset(948, 580), const Offset(948, 580) + Offset.fromDirection(i * math.pi * 2 / 5, 62), Paint()..strokeWidth = 8..color = const Color(0xFFB7873C));
    }
  }

  void _stapel(Canvas c, Offset o) {
    for (var i = 0; i < 9; i++) {
      final r = Rect.fromCenter(center: o + Offset((i * 37 % 11) - 5.0, -i * 11.0), width: 330, height: 13);
      c
        ..drawRect(r, Paint()..color = i.isEven ? const Color(0xFFE9DFC8) : const Color(0xFFD8CCB1))
        ..drawRect(Rect.fromLTWH(r.left, r.bottom - 2.5, r.width, 2.5), Paint()..color = const Color(0x55000000));
    }
    final band = Paint()..color = const Color(0xFFD9512F);
    c.drawRect(Rect.fromCenter(center: o - const Offset(0, 44), width: 12, height: 106), band);
  }

  @override
  bool shouldRepaint(_Druckerei alt) => false;
}
