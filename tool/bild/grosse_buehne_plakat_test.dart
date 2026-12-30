// Malt Plakat und Hintergrund der „Großen Bühne“ für die Startseite:
//   flutter test --no-pub tool/bild/grosse_buehne_plakat_test.dart
//   →  build/plakate/grosse_buehne.png (freigestellt, 1200 × 800) und build/kulissen/grosse_buehne_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/buehne.dart';
import 'package:mordakte/bunterabend/vorrat.dart';
import 'package:mordakte/butler/pinsel.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

import '../../test/party_widgets/hilfe.dart';

const _nuss = Color(0xFFB56B3A), _nussTief = Color(0xFF6E3A1F), _messing = Color(0xFFF2C14E), _messingTief = Color(0xFFA9762A);

/// Die Scheibe des Fernsehers.
const _scheibe = Rect.fromLTRB(318, 168, 802, 530);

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
    await male(
      t,
      'build/plakate/grosse_buehne.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Bild(_kasten))),
          Positioned.fromRect(
            rect: _scheibe,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(54),
              child: Stack(
                children: [
                  const Positioned.fill(child: CustomPaint(painter: _Bild(_aufDerScheibe))),
                  const Positioned(left: 242 - 150, top: 54, child: Portrait(look: philomena, size: 300, background: false)),
                  const Positioned.fill(child: CustomPaint(painter: _Bild(_rampeUndGlas))),
                ],
              ),
            ),
          ),
          const Positioned.fill(child: CustomPaint(painter: _Bild(_haende))),
        ],
      ),
    );
  });

  testWidgets('Das Wohnzimmer am Abend', (t) async => male(t, 'build/kulissen/grosse_buehne_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Bild(_stube))));
}

class _Bild extends CustomPainter {
  const _Bild(this.was);
  final void Function(Canvas) was;

  @override
  void paint(Canvas c, Size s) => was(c);
  @override
  bool shouldRepaint(_Bild alt) => false;
}

/// Ein Fernseher von früher: Nussbaum, Stoff vor dem Lautsprecher, zwei Drehknöpfe und eine Antenne.
void _kasten(Canvas c) {
  // Der Schein der Scheibe im Zimmer.
  c.schein(const Offset(600, 392), 390, const Color(0x66FFD9A0));
  for (final (x, y, kipp) in const [(596.0, 74.0, -1.12), (644.0, 74.0, 1.02)]) {
    c.um(Offset(x, y), kipp, () {
      c.strich(Offset.zero, const Offset(0, -106), 11, const Color(0xFF8E99A8));
      c.strich(const Offset(-2, -10), const Offset(-2, -102), 4, const Color(0xFFDCE4EC));
      c.ball(const Offset(0, -102), 13, _messing, schatten: _messingTief);
    });
  }
  c.block(const Rect.fromLTRB(548, 56, 692, 96), const Color(0xFF4A2A3C), rund: 18, schatten: const Color(0xFF2C1624));
  for (final (x, dreh) in const [(330.0, 0.16), (870.0, -0.16)]) {
    c.um(Offset(x, 590), dreh, () => c.block(const Rect.fromLTRB(-15, 0, 15, 124), _nussTief, rund: 8, schatten: const Color(0xFF43200F)));
  }
  final kasten = RRect.fromRectAndRadius(const Rect.fromLTRB(246, 92, 954, 608), const Radius.circular(76));
  c
    ..drawRRect(kasten.shift(const Offset(0, 14)), Paint()..color = const Color(0xFF43200F))
    ..drawRRect(kasten, Paint()..shader = ui.Gradient.linear(const Offset(0, 92), const Offset(0, 608), const [Color(0xFFCE8550), _nuss, Color(0xFF93532C)], const [0, 0.4, 1]));
  c
    ..save()
    ..clipRRect(kasten);
  final w = math.Random(8);
  for (var i = 0; i < 26; i++) {
    final y = 100.0 + i * 20 + w.nextDouble() * 8;
    c.zug(
      Path()
        ..moveTo(240, y)
        ..cubicTo(420, y + 12 - w.nextDouble() * 24, 700, y - 10 + w.nextDouble() * 20, 960, y + 4),
      1.5 + w.nextDouble() * 2,
      const Color(0x33603018),
    );
  }
  c.restore();
  c.drawRRect(kasten.deflate(5), Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..color = const Color(0x66FFE3B8));
  // Der Rahmen um die Scheibe.
  final rahmen = RRect.fromRectAndRadius(_scheibe.inflate(26), const Radius.circular(74));
  c
    ..drawRRect(rahmen, Paint()..color = const Color(0xFF3A1D22))
    ..drawRRect(rahmen.deflate(7), Paint()..color = _messing)
    ..drawRRect(rahmen.deflate(14), Paint()..color = const Color(0xFF26121A));
  // Stoff, Knöpfe und das kleine Licht.
  final stoff = RRect.fromRectAndRadius(const Rect.fromLTRB(842, 392, 926, 548), const Radius.circular(20));
  c
    ..drawRRect(stoff, Paint()..color = const Color(0xFF7A4024))
    ..save()
    ..clipRRect(stoff.deflate(5))
    ..drawPaint(Paint()..color = const Color(0xFFE0B679));
  for (var y = 398.0; y < 552; y += 12) {
    c.strich(Offset(840, y), Offset(930, y), 5, const Color(0xFFB98848));
  }
  c.restore();
  for (final (y, dreh) in const [(190.0, 0.5), (290.0, -0.8)]) {
    final m = Offset(884, y);
    c.ball(m, 38, _messing, schatten: _messingTief);
    c.kreis(m, 26, const Color(0xFFFFE3A0));
    c.um(m, dreh, () => c.kasten(const Rect.fromLTRB(-5, -26, 5, 4), _nussTief, 4));
  }
  c.schein(const Offset(884, 354), 24, const Color(0xCCFF7A5C));
  c.kreis(const Offset(884, 354), 8, const Color(0xFFFF5B45));
}

/// Der Vorhang geht gerade auf.
void _aufDerScheibe(Canvas c) {
  const b = 484.0, h = 362.0;
  c.drawRect(const Rect.fromLTRB(0, 0, b, h), Paint()..shader = ui.Gradient.radial(const Offset(b / 2, 160), 330, const [Color(0xFFFFE2A6), Color(0xFFD87C9E), Color(0xFF4A1638)], const [0, 0.42, 1]));
  for (final dx in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(b / 2 + dx * 150, -20)
        ..lineTo(b / 2 - 90, h)
        ..lineTo(b / 2 + 90, h)
        ..close(),
      Paint()..color = const Color(0x33FFF6D8),
    );
  }
  final w = math.Random(4);
  const farben = [Color(0xFFFFCB5C), Color(0xFFD9482F), Color(0xFF6CC4B8), Color(0xFFF7F3EA)];
  for (var i = 0; i < 46; i++) {
    c.um(Offset(70 + w.nextDouble() * 344, 30 + w.nextDouble() * 220), w.nextDouble() * 3, () => c.drawRect(Rect.fromCenter(center: Offset.zero, width: 9, height: 6), Paint()..color = farben[w.nextInt(4)]));
  }
}

void _rampeUndGlas(Canvas c) {
  const b = 484.0, h = 362.0;
  maleSamt(c, const Rect.fromLTRB(0, 0, 76, h), falte: 32, saum: false);
  maleSamt(c, const Rect.fromLTRB(b - 76, 0, b, h), falte: 32, saum: false);
  maleSamt(c, const Rect.fromLTRB(0, 0, b, 54), falte: 40);
  c.drawRect(const Rect.fromLTRB(0, h - 34, b, h), Paint()..shader = ui.Gradient.linear(const Offset(0, h - 34), const Offset(0, h), const [Color(0xFFC48A3C), Color(0xFF6E431A)]));
  for (var i = 0; i < 9; i++) {
    final m = Offset(34 + i * 52, h - 28);
    c.schein(m, 30, const Color(0xAAFFE9A8));
    c.kreis(m, 11, const Color(0xFFFFF3C8));
  }
  // Die Spiegelung im Glas.
  c.drawPath(
    Path()
      ..moveTo(60, 0)
      ..lineTo(180, 0)
      ..lineTo(40, h)
      ..lineTo(-80, h)
      ..close(),
    Paint()..color = const Color(0x1FFFFFFF),
  );
}

/// Ein Handy in der Hand. [was] ist sein Bild, hundert breit und hundertsechzig hoch.
void _handy(Canvas c, Offset m, double dreh, Color huelle, Color grund, Color aermel, Color aermelDunkel, void Function(Canvas) was, {bool links = false}) {
  c.um(m, dreh, gross: 1.12, () {
    c.block(const Rect.fromLTRB(-62, -106, 62, 102), huelle, rund: 22, schatten: Color.lerp(huelle, Colors.black, 0.4)!);
    c.kasten(const Rect.fromLTRB(-52, -94, 52, 90), const Color(0xFF16101C), 14);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-48, -90, 48, 86), const Radius.circular(10)))
      ..drawPaint(Paint()..color = grund);
    was(c);
    c.restore();
  });
  handschuh(c, m + Offset.fromDirection(dreh + math.pi / 2, 122), Haltung.faust, dreh: dreh, links: links, gross: 1.32, arm: 300, aermel: aermel, aermelDunkel: aermelDunkel);
}

void _haende(Canvas c) {
  c
    ..save()
    ..clipRect(const Rect.fromLTRB(0, 0, 1200, 800));
  // Gezeichnet, gewusst, gestimmt: Jede Hand spielt etwas anderes.
  _handy(c, const Offset(170, 520), -0.2, const Color(0xFFD9482F), const Color(0xFFF7F0DE), const Color(0xFF9E3B2C), const Color(0xFF6E241A), (c) {
    c.zug(
      Path()
        ..moveTo(-30, 30)
        ..cubicTo(-46, -30, -6, -60, 6, -20)
        ..cubicTo(14, 10, -18, 20, -10, -8)
        ..cubicTo(0, -44, 40, -40, 30, 6)
        ..cubicTo(24, 40, -10, 56, -26, 44),
      8,
      const Color(0xFF2F6FB0),
    );
    c.kreis(const Offset(16, -56), 9, const Color(0xFFFFCB5C));
  });
  _handy(c, const Offset(446, 640), 0.1, const Color(0xFF2F8F83), const Color(0xFF12403B), const Color(0xFF23655D), const Color(0xFF143F3A), (c) {
    for (final (i, f) in const [Color(0xFFFFCB5C), Color(0xFFF7F0DE), Color(0xFFF7F0DE)].indexed) {
      c.kasten(Rect.fromLTRB(-38, -72.0 + i * 48, 38, -36.0 + i * 48), f, 9);
      if (i == 0) {
        c.zug(
          Path()
            ..moveTo(-14, -56)
            ..lineTo(-3, -45)
            ..lineTo(17, -66),
          8,
          const Color(0xFF2E7D3C),
        );
      } else {
        c.strich(Offset(-24, -54.0 + i * 48), Offset(20, -54.0 + i * 48), 6, const Color(0xFF9AA8A0));
      }
    }
  });
  _handy(c, const Offset(742, 642), -0.07, const Color(0xFF6A4FA3), const Color(0xFF2B1B4A), const Color(0xFF4D3880), const Color(0xFF2F2055), links: true, (c) {
    c.schein(const Offset(0, -8), 70, const Color(0x99FFD873));
    c.drawCircle(const Offset(0, -8), 36, Paint()..color = const Color(0xFFFFD166));
    c.um(const Offset(0, -8), 0, () {
      c.block(const Rect.fromLTRB(-17, -14, 17, 10), const Color(0xFF7A2859), rund: 10, licht: Offset.zero);
      c.kasten(const Rect.fromLTRB(-23, 8, 23, 15), const Color(0xFF7A2859), 4);
      c.kreis(const Offset(0, 20), 5, const Color(0xFF7A2859));
    });
  });
  _handy(c, const Offset(1030, 520), 0.2, const Color(0xFFE0A63A), const Color(0xFFFDF2F6), const Color(0xFFB07A24), const Color(0xFF7A5212), links: true, (c) {
    schrift(c, '?', const Offset(0, -26), 104, const Color(0xFFB9588F), plakat: true);
  });
  c.restore();
}

/// Zu Hause am Abend: gemusterte Tapete, eine Stehlampe, das Fenster zur Nacht und vorn die Lehne vom Sofa.
void _stube(Canvas c) {
  const r = Rect.fromLTRB(0, 0, 1600, 900);
  c.drawRect(r, Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 720), const [Color(0xFF47203F), Color(0xFF6C2F55)]));
  for (var x = 40.0; x < 1600; x += 80) {
    for (var y = 40.0; y < 620; y += 80) {
      final v = ((y - 40) / 80).round().isEven ? 0.0 : 40.0;
      c.um(Offset(x + v, y), 0.785, () => c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-9, -9, 9, 9), const Radius.circular(5)), Paint()..color = const Color(0x24FFB9D8)));
    }
  }
  c.kasten(const Rect.fromLTRB(0, 612, 1600, 640), const Color(0xFF8F5A34), 0);
  c.drawRect(const Rect.fromLTRB(0, 640, 1600, 900), Paint()..shader = ui.Gradient.linear(const Offset(0, 640), const Offset(0, 900), const [Color(0xFF3F1F1B), Color(0xFF1C0D10)]));
  // Das Fenster.
  c.kasten(const Rect.fromLTRB(150, 96, 440, 470), const Color(0xFFB9743F), 14);
  c.drawRect(const Rect.fromLTRB(172, 118, 418, 448), Paint()..shader = ui.Gradient.linear(const Offset(0, 118), const Offset(0, 448), const [Color(0xFF16204F), Color(0xFF4A5AA8)]));
  c.kreis(const Offset(352, 190), 30, const Color(0xFFF3EBC6));
  for (final (x, y) in const [(210.0, 160.0), (262.0, 220.0), (300.0, 150.0), (222.0, 292.0), (390.0, 270.0)]) {
    c.funkel(Offset(x, y), 9, const Color(0xFFF3EBC6));
  }
  c.kasten(const Rect.fromLTRB(172, 370, 260, 448), const Color(0xFF1B2559), 0);
  c.kasten(const Rect.fromLTRB(284, 340, 418, 448), const Color(0xFF1F2A5F), 0);
  for (final (x, y) in const [(196.0, 396.0), (314.0, 366.0), (362.0, 402.0)]) {
    c.kasten(Rect.fromLTWH(x, y, 20, 24), const Color(0xFFFFCB62), 3);
  }
  c.kasten(const Rect.fromLTRB(288, 100, 302, 466), const Color(0xFFB9743F), 0);
  c.kasten(const Rect.fromLTRB(154, 276, 436, 290), const Color(0xFFB9743F), 0);
  for (final (von, bis) in const [(96.0, 190.0), (400.0, 494.0)]) {
    maleSamt(c, Rect.fromLTRB(von, 76, bis, 560), falte: 34);
  }
  c.block(const Rect.fromLTRB(72, 58, 518, 76), _messing, rund: 9, schatten: _messingTief);
  // Bilder an der Wand.
  for (final (m, b, h, f) in const [(Offset(1130, 180), 120.0, 150.0, Color(0xFF2F6F73)), (Offset(1010, 250), 84.0, 84.0, Color(0xFFB03A2E)), (Offset(1250, 300), 110.0, 80.0, Color(0xFF4F5FA8))]) {
    final rahmen = Rect.fromCenter(center: m, width: b, height: h);
    c.block(rahmen, _messing, rund: 6, schatten: const Color(0x66000000));
    c.kasten(rahmen.deflate(9), f, 3);
    c.kreis(m + Offset(0, h * 0.08), math.min(b, h) * 0.2, const Color(0x55FFF1D0));
  }
  // Die Stehlampe.
  c.schein(const Offset(1430, 250), 420, const Color(0x88FFCF8A));
  c.strich(const Offset(1430, 300), const Offset(1430, 660), 14, _messingTief);
  c.block(const Rect.fromLTRB(1370, 650, 1490, 676), _messing, rund: 13, schatten: _messingTief);
  c.form(
    Path()
      ..moveTo(1372, 170)
      ..lineTo(1488, 170)
      ..lineTo(1532, 316)
      ..lineTo(1328, 316)
      ..close(),
    const Color(0xFFFFE0A8),
    schatten: const Color(0xFFE0A860),
    licht: const Offset(-10, 0),
  );
  // Die Lehne vom Sofa, von hinten.
  c.schein(const Offset(800, 640), 620, const Color(0x44FFD9A0));
  final sofa = RRect.fromRectAndCorners(const Rect.fromLTRB(210, 742, 1390, 980), topLeft: const Radius.circular(70), topRight: const Radius.circular(70));
  c
    ..drawRRect(sofa.shift(const Offset(0, -8)), Paint()..color = const Color(0x55000000))
    ..drawRRect(sofa, Paint()..shader = ui.Gradient.linear(const Offset(0, 742), const Offset(0, 900), const [Color(0xFF2F7E78), Color(0xFF123B3A)]))
    ..drawRRect(sofa.deflate(10), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0x448FE0D0));
  for (var i = 0; i < 9; i++) {
    c.kreis(Offset(300 + i * 125, 818), 9, const Color(0xFF0E302F));
    c.kreis(Offset(298 + i * 125, 815), 6, const Color(0xFF5DB3A8));
  }
}
