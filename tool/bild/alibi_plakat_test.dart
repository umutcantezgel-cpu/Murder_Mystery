// Malt Plakat und Hintergrund von „Das falsche Alibi“ für die Startseite:
//   flutter test --no-pub tool/bild/alibi_plakat_test.dart
//   →  build/plakate/alibi.png (freigestellt, 1200 × 800) und build/kulissen/alibi_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/auftritt.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/zeichen.dart';
import 'package:mordakte/stil/stil.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final v = Alibivorrat(jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>, 'de'), leute = v.leute.values.toList();

  /// Eine Karte ohne Wörter: Das Bild gilt für jede Sprache. Ohne [zeichen] ist es die leere.
  Widget karte(String? zeichen, double b) {
    final h = b / Geheimkarte.seiten, ort = zeichen == null ? null : v.orte.firstWhere((o) => o.zeichen == zeichen);
    return SizedBox(
      width: b,
      height: h,
      child: Stack(
        children: [
          Eintrittskarte(Kartentext(zeichen: ort == null ? Icons.question_mark_rounded : ortszeichen[ort.zeichen]!, farbe: ort?.farbe ?? Kartentext.leer, titel: ' ', text: ''), breite: b, hoehe: h),
          if (ort != null)
            for (final (i, w) in const [0.62, 0.7, 0.54, 0.4].indexed)
              Positioned(left: b * (1 - w) / 2, top: h * (0.6 + i * 0.085), child: Container(width: b * w, height: b * 0.042, decoration: BoxDecoration(color: const Color(0x8A5A4A3A), borderRadius: BorderRadius.circular(3)))),
        ],
      ),
    );
  }

  Widget gedreht(Offset mitte, double b, double grad, String? zeichen) {
    final h = b / Geheimkarte.seiten;
    return Positioned(left: mitte.dx - b / 2, top: mitte.dy - h / 2, child: Transform.rotate(angle: grad * math.pi / 180, child: karte(zeichen, b)));
  }

  Widget kopf(int wer, int stift, Offset mitte, double g) => Positioned(left: mitte.dx - g / 2, top: mitte.dy - g / 2, child: Kopf((look: leute[wer].look, name: ''), stiftfarben[stift], groesse: g, name: false));

  Future<void> male(WidgetTester t, String datei, Size g, Widget bild) async {
    final rahmen = GlobalKey();
    t.view.physicalSize = g;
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
    const koepfe = [Offset(150, 640), Offset(372, 676), Offset(600, 612), Offset(828, 676), Offset(1050, 640)];
    await male(
      t,
      'build/plakate/alibi.png',
      const Size(1200, 800),
      Stack(
        children: [
          gedreht(const Offset(212, 330), 268, -19, 'zelt'),
          gedreht(const Offset(988, 330), 268, 19, 'faehre'),
          gedreht(const Offset(400, 268), 282, -9.5, 'schloss'),
          gedreht(const Offset(800, 268), 282, 9.5, 'buch'),
          gedreht(const Offset(600, 252), 322, 0, null),
          for (final (i, p) in koepfe.indexed) kopf(const [0, 3, 5, 6, 2][i], const [0, 3, 5, 6, 2][i], p, i == 2 ? 306 : 226),
        ],
      ),
    );
  });

  testWidgets('Tisch am Abend', (t) async {
    await male(
      t,
      'build/kulissen/alibi_1.png',
      const Size(1600, 900),
      ShaderMask(
        blendMode: BlendMode.modulate,
        shaderCallback: (r) => const RadialGradient(center: Alignment(0.35, -0.25), radius: 1.15, colors: [Color(0xFFFFE0B4), Color(0xFF9C6248), Color(0xFF2E1512)], stops: [0, 0.5, 1]).createShader(r),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _Tisch())),
            for (final (x, y, w, z) in const <(double, double, double, String?)>[
              (180, 210, -24, 'gleise'), (470, 640, 14, 'faehre'), (760, 190, -7, null), (1080, 520, 21, 'schloss'), (1420, 200, -13, 'zelt'), (110, 780, 31, 'pfote'), (1450, 800, 8, 'ringe'), (800, 860, -18, 'buch'),
            ])
              gedreht(Offset(x, y), 300, w, z),
          ],
        ),
      ),
    );
  });
}

/// Ein Tisch aus dunklem Holz.
class _Tisch extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final zufall = math.Random(7);
    for (var i = 0; i < 6; i++) {
      final r = Rect.fromLTWH(0, i * 150, size.width, 150);
      canvas.drawRect(r, Paint()..color = Color.lerp(const Color(0xFF8A5638), const Color(0xFF6E4029), zufall.nextDouble())!);
      for (var j = 0; j < 9; j++) {
        final y = r.top + zufall.nextDouble() * 150, d = zufall.nextDouble() * 14 - 7;
        canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..cubicTo(500, y + d, 1000, y - d, size.width, y + d / 2),
          Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5 + zufall.nextDouble() * 2..color = const Color(0x2A2A1208),
        );
      }
      canvas.drawRect(Rect.fromLTWH(0, r.top, size.width, 4), Paint()..color = const Color(0x66200E06));
    }
  }

  @override
  bool shouldRepaint(_Tisch alt) => false;
}
