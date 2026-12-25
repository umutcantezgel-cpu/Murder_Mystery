// Malt Plakat und Hintergrund vom „Hotel Sonderbar“ für die Startseite:
//   flutter test --no-pub tool/bild/hotel_plakat_test.dart
//   →  build/plakate/hotel.png (freigestellt, 1200 × 800) und build/kulissen/hotel_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/hotel/empfang.dart';
import 'package:mordakte/hotel/schluessel.dart';
import 'package:mordakte/hotel/vorrat.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte/unruh/bild/holz.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../test/party_widgets/hilfe.dart';

const _frauFindeisen = LookDef(coat: '#4F7FA8', skin: '#F2CBA8', hair: '#C98A3A', gender: 'w', hat: 'bun', outfit: 'dress', clothing: 'Hellblaues Nachtkleid');
const _herrTann = LookDef(coat: '#C9A24B', skin: '#C98F62', hair: '#2C211C', gender: 'm', hat: 'none', clothing: 'Gelber Hausmantel', feature: 'Brille');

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
    Widget person(LookDef l, double x, double y, double g, [PortraitStimmung s = PortraitStimmung.freundlich]) => Positioned(left: x - g / 2, top: y, child: Portrait(look: l, size: g, background: false, stimmung: s));
    await male(
      t,
      'build/plakate/hotel.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Schein())),
          person(_frauFindeisen, 240, 190, 400),
          person(_herrTann, 962, 190, 400, PortraitStimmung.schlafend),
          const Positioned.fill(child: CustomPaint(painter: _Davor())),
          person(herrLeise, 600, 66, 540),
          const Positioned.fill(child: CustomPaint(painter: _Pult())),
        ],
      ),
    );
  });

  testWidgets('Die Fassade bei Nacht', (t) async {
    await male(t, 'build/kulissen/hotel_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Fassade()));
  });
}

/// Das Schlüsselbrett im Lampenlicht.
class _Schein extends CustomPainter {
  const _Schein();

  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 350);
    c
      ..drawOval(Rect.fromCenter(center: m, width: 1080, height: 640), Paint()..shader = ui.Gradient.radial(m, 540, const [Color(0xF2FFDf96), Color(0xDDE59A4C), Color(0xBBA83A34)], const [0, 0.65, 1]))
      ..drawOval(Rect.fromCenter(center: m, width: 1080, height: 640), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xB3FFF0CC))
      ..save()
      ..translate(290, 46)
      ..scale(3.4);
    maleSchluesselwand(c, const Rect.fromLTWH(0, 0, 182, 104));
    c
      ..restore()
      // Der Stock vom Schirm steht hinter Herrn Tann, das Dach hängt vor ihm.
      ..save()
      ..translate(966, 196)
      ..rotate(0.12)
      ..drawRect(const Rect.fromLTWH(-5, -20, 10, 420), Paint()..color = const Color(0xFF6A4326))
      ..restore();
  }

  @override
  bool shouldRepaint(_Schein alt) => false;
}

/// Drei Kissen links, der aufgespannte Schirm rechts.
class _Davor extends CustomPainter {
  const _Davor();

  @override
  void paint(Canvas c, Size s) {
    void kissen(Offset o, double w, Color f) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w);
      final p = Path()
        ..moveTo(-124, -34)
        ..quadraticBezierTo(0, -58, 124, -36)
        ..quadraticBezierTo(112, 0, 126, 36)
        ..quadraticBezierTo(0, 56, -126, 34)
        ..quadraticBezierTo(-112, 0, -124, -34)
        ..close();
      c
        ..drawPath(p.shift(const Offset(4, 10)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7))
        ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(0, -50), const Offset(0, 50), [Colors.white, f, Color.lerp(f, const Color(0xFF6A5A78), 0.4)!], const [0, 0.45, 1]))
        ..save()
        ..clipPath(p);
      for (var x = -110.0; x < 120; x += 34) {
        c.drawRect(Rect.fromLTWH(x, -60, 7, 120), Paint()..color = const Color(0x3A8A2433));
      }
      c
        ..restore()
        ..restore();
    }

    kissen(const Offset(226, 640), -0.04, const Color(0xFFEFE4D2));
    kissen(const Offset(214, 574), 0.05, const Color(0xFFE6EDF2));
    kissen(const Offset(238, 512), -0.07, const Color(0xFFF4E6DD));

    c
      ..save()
      ..translate(966, 196)
      ..rotate(0.12);
    final dach = Path()..moveTo(-230, 30);
    dach.quadraticBezierTo(-190, -128, 0, -136);
    dach.quadraticBezierTo(190, -128, 230, 30);
    for (var i = 0; i < 5; i++) {
      final x = 230 - i * 92.0;
      dach.quadraticBezierTo(x - 46, -2, x - 92, 30);
    }
    dach.close();
    c
      ..drawPath(dach.shift(const Offset(0, 10)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8))
      ..drawPath(dach, Paint()..shader = ui.Gradient.linear(const Offset(-200, -120), const Offset(200, 40), const [Color(0xFF55618A), Color(0xFF28304F), Color(0xFF151A30)], const [0, 0.5, 1]));
    for (var i = 1; i < 5; i++) {
      final x = 230 - i * 92.0;
      c.drawPath(
        Path()
          ..moveTo(0, -136)
          ..quadraticBezierTo(x * 0.85, -110, x, 30),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = const Color(0x66A9B6DD),
      );
    }
    c
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -158, 8, 26), const Radius.circular(4)), Paint()..color = const Color(0xFFD8AE57))
      ..restore();
  }

  @override
  bool shouldRepaint(_Davor alt) => false;
}

class _Pult extends CustomPainter {
  const _Pult();

  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTRB(52, 604, 1148, 756);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0, 12)), const Radius.circular(12)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14))
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)))
      ..translate(r.left, r.top)
      ..scale(3);
    malePult(c, Rect.fromLTWH(0, 0, r.width / 3, r.height / 3 + 20));
    c.restore();
    void gross(double x, double y, double g, void Function() was) {
      c
        ..save()
        ..translate(x, y)
        ..scale(g);
      was();
      c.restore();
    }

    gross(414, 622, 3.7, () => maleLeuchte(c, Offset.zero));
    gross(800, 624, 3.4, () => maleGlocke(c, Offset.zero));
    gross(980, 624, 3.5, () => maleKatze(c, Offset.zero));
    // Der Schlüssel, zu dem es kein Zimmer gibt, liegt auf dem Pult.
    c
      ..save()
      ..translate(560, 690)
      ..rotate(-1.42);
    maleSchluessel(c, const Rect.fromLTWH(-30, -20, 60, 190), Schluesselart.gold, fahne: 1);
    c.restore();
  }

  @override
  bool shouldRepaint(_Pult alt) => false;
}

/// Das Haus an der Endstation, in fast jedem Fenster geschieht etwas Seltsames.
class _Fassade extends CustomPainter {
  const _Fassade();

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, z = math.Random(5);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF0B1430), Color(0xFF263E6E), Color(0xFF5A4A6E)], const [0, 0.65, 1]));
    for (var i = 0; i < 150; i++) {
      c.drawCircle(Offset(z.nextDouble() * 1600, z.nextDouble() * 420), 0.8 + z.nextDouble() * 1.7, Paint()..color = Colors.white.withValues(alpha: 0.35 + z.nextDouble() * 0.5));
    }
    c
      ..drawCircle(const Offset(190, 150), 120, Paint()..shader = ui.Gradient.radial(const Offset(190, 150), 120, const [Color(0x66FFE9B0), Color(0x00FFE9B0)]))
      ..drawCircle(const Offset(190, 150), 50, Paint()..color = const Color(0xFFFFEBB8));
    // Nachbarhäuser.
    for (final (x, h, w) in const [(-20.0, 380.0, 190.0), (150.0, 300.0, 170.0), (1290.0, 340.0, 170.0), (1440.0, 430.0, 200.0)]) {
      final haus = Rect.fromLTWH(x, 760 - h, w, h);
      c
        ..drawRect(haus, Paint()..color = const Color(0xFF151D3A))
        ..drawPath(Path()..addPolygon([haus.topLeft - const Offset(10, 0), Offset(haus.center.dx, haus.top - 66), haus.topRight + const Offset(10, 0)], true), Paint()..color = const Color(0xFF10162E));
      for (var y = haus.top + 30; y < 700; y += 62) {
        for (var fx = haus.left + 26; fx < haus.right - 30; fx += 48) {
          c.drawRect(Rect.fromLTWH(fx, y, 24, 34), Paint()..color = z.nextInt(4) == 0 ? const Color(0xFFE9A94C) : const Color(0xFF263256));
        }
      }
    }
    _haus(c);
    _strasse(c);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(const Offset(800, 470), 1050, const [Color(0x00000000), Color(0x22000000), Color(0x99060812)], const [0, 0.55, 1]));
  }

  void _haus(Canvas c) {
    const wand = Rect.fromLTRB(330, 150, 1270, 770);
    c.drawRect(wand, Paint()..shader = ui.Gradient.linear(wand.topLeft, wand.bottomRight, const [Color(0xFFB05246), Color(0xFF8A3238), Color(0xFF55202E)], const [0, 0.5, 1]));
    // Dach und Gesims.
    c
      ..drawPath(Path()..addPolygon(const [Offset(300, 156), Offset(380, 62), Offset(1220, 62), Offset(1300, 156)], true), Paint()..shader = ui.Gradient.linear(const Offset(0, 62), const Offset(0, 156), const [Color(0xFF3F4C6E), Color(0xFF242C48)]))
      ..drawRect(const Rect.fromLTRB(306, 148, 1294, 170), Paint()..color = const Color(0xFFE3C48E))
      ..drawRect(const Rect.fromLTRB(306, 166, 1294, 174), Paint()..color = const Color(0x66000000));
    for (final x in const [470.0, 1090.0]) {
      c
        ..drawRect(Rect.fromLTWH(x, 20, 46, 70), Paint()..color = const Color(0xFF6E2A30))
        ..drawRect(Rect.fromLTWH(x - 5, 14, 56, 12), Paint()..color = const Color(0xFF8A3A3C));
    }
    // Oben sitzt Doktor Lindwurm mit seinem Fernrohr.
    c
      ..save()
      ..translate(800, 64)
      ..scale(0.68)
      ..drawLine(Offset.zero, const Offset(-16, -34), Paint()..color = const Color(0xFF1B2138)..strokeWidth = 5)
      ..drawLine(Offset.zero, const Offset(12, -34), Paint()..color = const Color(0xFF1B2138)..strokeWidth = 5)
      ..rotate(-0.6);
    c
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-20, -54, 88, 17), const Radius.circular(5)), messing(const Rect.fromLTWH(-20, -54, 88, 17)))
      ..restore();
    var nr = 0;
    for (var y = 0; y < 4; y++) {
      for (var x = 0; x < 7; x++) {
        if (x == 3 && y == 3) continue;
        _fenster(c, Rect.fromLTWH(376 + x * 125.0, 196 + y * 112.0, 74, 82), nr++);
      }
    }
    for (var y = 1; y < 4; y++) {
      c.drawRect(Rect.fromLTRB(330, 188 + y * 112.0 - 12, 1270, 188 + y * 112.0 - 7), Paint()..color = const Color(0x44FFE0B0));
    }
    _tuer(c);
    _schild(c);
  }

  void _fenster(Canvas c, Rect r, int nr) {
    final an = nr % 5 != 2, hell = const [Color(0xFFFFD27A), Color(0xFFFFC05C), Color(0xFFFFE2A0)][nr % 3];
    c.drawRect(r.inflate(7), Paint()..color = const Color(0xFFE3C48E));
    if (an) c.drawRect(r.inflate(26), Paint()..shader = ui.Gradient.radial(r.center, 86, const [Color(0x55FFC766), Color(0x00FFC766)]));
    c
      ..drawRect(r, Paint()..shader = an ? ui.Gradient.linear(r.topCenter, r.bottomCenter, [Color.lerp(hell, Colors.white, 0.3)!, hell]) : ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF26345E), Color(0xFF172042)]))
      ..save()
      ..clipRect(r);
    final d = Paint()..color = const Color(0xFF3A1B24), strich = Paint()..color = const Color(0xFF3A1B24)..strokeWidth = 5..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    final o = Offset(r.center.dx, r.bottom);
    void kopf(double x, double y, [double g = 11]) => c.drawCircle(o + Offset(x, y), g, d);
    void leib(double x, double y, double b, double h) => c.drawRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: o + Offset(x, y), width: b, height: h), topLeft: const Radius.circular(12), topRight: const Radius.circular(12)), d);
    if (an) {
      switch (nr % 11) {
        case 0: // Trompete
          kopf(-14, -46);
          leib(-14, -16, 28, 40);
          c
            ..drawLine(o + const Offset(-4, -42), o + const Offset(18, -42), strich)
            ..drawPath(Path()..addPolygon([o + const Offset(16, -42), o + const Offset(30, -54), o + const Offset(30, -30)], true), d);
        case 1: // Kopfstand
          kopf(0, -12);
          leib(0, -38, 24, 34);
          c
            ..drawLine(o + const Offset(-6, -52), o + const Offset(-9, -78), strich)
            ..drawLine(o + const Offset(6, -52), o + const Offset(10, -78), strich);
        case 3: // Schirm im Bett
          c
            ..drawArc(Rect.fromCenter(center: o + const Offset(4, -34), width: 58, height: 52), math.pi, math.pi, true, d)
            ..drawLine(o + const Offset(4, -34), o + const Offset(4, -4), strich)
            ..drawRect(Rect.fromLTWH(r.left, o.dy - 12, r.width, 12), d);
        case 4: // Fernglas
          kopf(0, -48);
          leib(0, -18, 32, 42);
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o + const Offset(0, -47), width: 28, height: 8), const Radius.circular(3)), Paint()..color = hell);
        case 5: // Baum
          c
            ..drawCircle(o + const Offset(0, -46), 23, d)
            ..drawRect(Rect.fromCenter(center: o + const Offset(0, -14), width: 7, height: 28), d);
          for (final (x, y) in const [(-9.0, -50.0), (8.0, -40.0), (3.0, -58.0)]) {
            c.drawCircle(o + Offset(x, y), 4, Paint()..color = const Color(0xFFF5DD4B));
          }
        case 6: // Schach gegen einen Stuhl
          kopf(-22, -40, 9);
          leib(-22, -14, 22, 34);
          c
            ..drawRect(Rect.fromCenter(center: o + const Offset(4, -16), width: 26, height: 4), d)
            ..drawRect(Rect.fromCenter(center: o + const Offset(4, -8), width: 4, height: 16), d)
            ..drawLine(o + const Offset(30, -2), o + const Offset(30, -40), strich);
        case 8: // Katze
          c
            ..drawOval(Rect.fromCenter(center: o + const Offset(4, -9), width: 42, height: 22), d)
            ..drawCircle(o + const Offset(-14, -20), 10, d)
            ..drawPath(Path()..addPolygon([o + const Offset(-23, -24), o + const Offset(-22, -37), o + const Offset(-15, -29)], true), d)
            ..drawPath(Path()..addPolygon([o + const Offset(-13, -29), o + const Offset(-6, -37), o + const Offset(-5, -24)], true), d);
        case 9: // Bunte Tücher
          c.drawLine(Offset(r.left, r.top + 22), Offset(r.right, r.top + 22), Paint()..color = const Color(0xFF3A1B24)..strokeWidth = 2);
          for (final (i, f) in const [Color(0xFFD9433A), Color(0xFF2F74BF), Color(0xFF3E9A5C)].indexed) {
            c.drawRect(Rect.fromLTWH(r.left + 7 + i * 22, r.top + 22, 18, 30), Paint()..color = f);
          }
        case 10: // Zwei tanzen
          kopf(-9, -50, 9);
          kopf(10, -46, 9);
          leib(-9, -20, 20, 44);
          leib(10, -18, 24, 40);
        default: // Vorhang
          for (final links in const [true, false]) {
            c.drawRect(links ? Rect.fromLTWH(r.left, r.top, 20, r.height) : Rect.fromLTWH(r.right - 20, r.top, 20, r.height), Paint()..color = const Color(0xAA9A2C3C));
          }
      }
    }
    c
      ..restore()
      ..drawRect(Rect.fromCenter(center: r.center, width: 4, height: r.height), Paint()..color = const Color(0x88502028))
      ..drawRect(Rect.fromLTWH(r.left - 11, r.bottom + 5, r.width + 22, 8), Paint()..color = const Color(0xFFCDAE78));
  }

  void _tuer(Canvas c) {
    const t = Rect.fromLTRB(726, 560, 874, 770);
    c
      ..drawRect(t.inflate(12), Paint()..color = const Color(0xFFE3C48E))
      ..drawRect(t, Paint()..shader = ui.Gradient.linear(t.topCenter, t.bottomCenter, const [Color(0xFFFFE9B4), Color(0xFFF0AE4E)]));
    for (final x in const [732.0, 804.0]) {
      final f = Rect.fromLTWH(x, 566, 64, 200);
      c
        ..drawRect(f, Paint()..style = PaintingStyle.stroke..strokeWidth = 7..color = const Color(0xFF5E3B22))
        ..drawRect(Rect.fromLTWH(x, 700, 64, 66), Paint()..color = const Color(0xFF5E3B22));
    }
    // Markise.
    for (var i = 0; i < 8; i++) {
      final x = 704 + i * 24.0;
      c.drawPath(
        Path()..addPolygon([Offset(716 + i * 21, 524), Offset(737 + i * 21, 524), Offset(x + 24, 566), Offset(x, 566)], true),
        Paint()..color = i.isEven ? const Color(0xFFF6EBD2) : const Color(0xFF2F7A62),
      );
      c.drawArc(Rect.fromLTWH(x, 558, 24, 16), 0, math.pi, true, Paint()..color = i.isEven ? const Color(0xFFF6EBD2) : const Color(0xFF2F7A62));
    }
  }

  /// Das Schild, das Herrn Tann nicht schlafen ließ.
  void _schild(Canvas c) {
    const r = Rect.fromLTRB(1216, 190, 1316, 610);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.inflate(60), const Radius.circular(70)), Paint()..color = const Color(0x44FF5A4A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(16)), Paint()..color = const Color(0xFF1B1430))
      ..drawRRect(RRect.fromRectAndRadius(r.deflate(8), const Radius.circular(11)), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xFF7DE3D0));
    for (final (i, b) in 'HOTEL'.split('').indexed) {
      for (final (farbe, unscharf) in const [(Color(0xCCFF4A3A), 14.0), (Color(0xFFFFE3D2), 0.0)]) {
        final t = TextPainter(
          text: TextSpan(text: b, style: MRohSchrift.titel.copyWith(fontSize: 80, height: 1, color: null, foreground: Paint()..color = farbe..maskFilter = unscharf == 0 ? null : MaskFilter.blur(BlurStyle.normal, unscharf))),
          textDirection: TextDirection.ltr,
        )..layout();
        t.paint(c, Offset(r.center.dx - t.width / 2, 206 + i * 78.0));
      }
    }
  }

  void _strasse(Canvas c) {
    const weg = Rect.fromLTRB(0, 766, 1600, 900);
    c
      ..drawRect(weg, Paint()..shader = ui.Gradient.linear(weg.topCenter, weg.bottomCenter, const [Color(0xFF3B3650), Color(0xFF1A182B)]))
      ..drawRect(const Rect.fromLTRB(0, 766, 1600, 778), Paint()..color = const Color(0xFF6A5F78))
      ..drawPath(Path()..addPolygon(const [Offset(726, 770), Offset(874, 770), Offset(1010, 900), Offset(590, 900)], true), Paint()..shader = ui.Gradient.linear(const Offset(0, 770), const Offset(0, 900), const [Color(0x99FFC766), Color(0x00FFC766)]));
    for (final y in const [842.0, 872.0]) {
      c.drawRect(Rect.fromLTWH(0, y, 1600, 4), Paint()..color = const Color(0xFF9AA3BC));
    }
    // Laterne.
    c
      ..drawCircle(const Offset(238, 500), 130, Paint()..shader = ui.Gradient.radial(const Offset(238, 500), 130, const [Color(0x88FFD98A), Color(0x00FFD98A)]))
      ..drawRect(const Rect.fromLTRB(233, 520, 243, 776), Paint()..color = const Color(0xFF14172A))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(220, 474, 256, 526), const Radius.circular(8)), Paint()..color = const Color(0xFFFFE7A8))
      ..drawRect(const Rect.fromLTRB(212, 466, 264, 476), Paint()..color = const Color(0xFF14172A));
    // Die letzte Bahn.
    const b = Rect.fromLTRB(1180, 664, 1590, 852);
    c
      ..drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(18)), Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFFF3E4C0), Color(0xFF2F7A62), Color(0xFF1D5142)], const [0, 0.5, 1]))
      ..drawRect(const Rect.fromLTRB(1180, 756, 1590, 764), Paint()..color = const Color(0xFFE9C25A));
    for (var i = 0; i < 5; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(1200 + i * 76.0, 686, 62, 58), const Radius.circular(6)), Paint()..color = const Color(0xFFFFDB8C));
    }
    for (final x in const [1256.0, 1512.0]) {
      c
        ..drawCircle(Offset(x, 852), 22, Paint()..color = const Color(0xFF14172A))
        ..drawCircle(Offset(x, 852), 9, Paint()..color = const Color(0xFF8D9A9A));
    }
  }

  @override
  bool shouldRepaint(_Fassade alt) => false;
}
