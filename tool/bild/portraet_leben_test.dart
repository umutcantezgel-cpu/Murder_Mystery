// Bildwerkstatt: die lebendige Büste, acht Augenblicke beim Sprechen.
// Aufruf: flutter test tool/bild/portraet_leben_test.dart  →  build/bild/portraet_leben.png
// AKTE=…, FIGUR=<Nummer>, STIMMUNG=…, ZEIT=1: misst, was ein Bild kostet.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  final u = Platform.environment;
  testWidgets('Lebendige Büste', (t) async {
    final j = jsonDecode(File('content/party/${u['AKTE'] ?? 'ravensmoor'}/figuren.json').readAsStringSync()) as Map<String, dynamic>;
    final figuren = (j['figuren'] as List).cast<Map<String, dynamic>>();
    final look = LookDef.fromJson(renderLook(figuren[int.parse(u['FIGUR'] ?? '3')].cast<String, Object?>()));
    const g = 470.0;
    t.view
      ..physicalSize = const Size(g, g)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final schluessel = GlobalKey();
    Widget seite(PortraitStimmung s) => RepaintBoundary(
      key: schluessel,
      child: ColoredBox(
        color: const Color(0xFF0B0D16),
        child: LebendesPortrait(look: look, size: g, spricht: true, stimmung: s, kante: const Color(0xFFFFB45A)),
      ),
    );
    await t.pumpWidget(seite(PortraitStimmung.ruhig));
    final rec = ui.PictureRecorder(), c = Canvas(rec);
    for (var i = 0; i < 8; i++) {
      if (i == 3) await t.pumpWidget(seite(PortraitStimmung.values.byName(u['STIMMUNG'] ?? 'aergerlich')));
      for (var k = 0; k < 7; k++) {
        await t.pump(const Duration(milliseconds: 33));
      }
      final b = (schluessel.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImageSync();
      c.drawImage(b, Offset(i % 4 * g, i ~/ 4 * g), Paint());
    }
    await t.runAsync(() async {
      final i = await rec.endRecording().toImage((4 * g).round(), (2 * g).round());
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/portraet_leben.png').writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      if (u['ZEIT'] == null) return;
      // Ganzes Bild gegen nur das Gesicht, je mit Rastern.
      Future<double> messe(void Function(Canvas) male) async {
        final uhr = Stopwatch()..start();
        for (var n = 0; n < 30; n++) {
          final r = ui.PictureRecorder();
          male(Canvas(r));
          final bild = await r.endRecording().toImage(g.round(), g.round());
          bild.dispose();
        }
        return uhr.elapsedMicroseconds / 30000;
      }

      final ganz = await messe((c) => PortraitPainter(look: look, background: false, kante: Colors.amber).paint(c, const Size.square(g)));
      final m = t.widget<CustomPaint>(find.byType(CustomPaint)).painter!;
      final leben = await messe((c) => m.paint(c, const Size.square(g)));
      debugPrint('ganz ${ganz.toStringAsFixed(1)} ms, je Bild ${leben.toStringAsFixed(1)} ms');
    });
    await t.pumpWidget(const SizedBox());
  });
}
