// Malt Plakat und Hintergrund von „Dein Büro“ für die Startseite:
//   flutter test --no-pub tool/bild/buero_plakat_test.dart
//   →  build/plakate/buero.png (freigestellt, 1200 × 800) und build/kulissen/buero_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/buero/besuch.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_core/mordakte_core.dart';

/// Ein Zimmer, wie man es sich einrichten könnte: Art[:Gestalt], Kachel, Farbe.
const _moebel = <(String, int, int, String?)>[
  ('rug', 20, 3, '#6E2430'), ('rug', 21, 3, '#6E2430'), ('rug', 20, 4, '#6E2430'), ('rug', 21, 4, '#6E2430'), //
  ('lamp', 18, 1, '#D9A92C'), ('piano', 19, 1, null), ('seat:schemel', 19, 2, null), ('bookshelf', 21, 1, null), ('cabinet:grammophon', 22, 1, null), ('tree:palme', 23, 1, null),
  ('fireplace', 18, 3, null), ('bookshelf', 18, 5, '#A67C45'), ('crate:schul_globus', 18, 6, null),
  ('sofa', 20, 3, '#2F5A45'), ('desk', 22, 3, null), ('statue:fernrohr', 23, 5, null), ('armchair', 19, 4, '#B8862F'), ('crate:hutschachtel', 20, 6, null),
];

/// Wer im Bild steht: Kennung, Ort und Blickrichtung.
const _leute = [('walter', 19.6, 2.7, -math.pi / 2), ('marlies', 21.9, 4.7, math.pi / 2), ('', 21.0, 5.9, 0.9)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> lege(String datei, Size g, void Function(Canvas c) male) async {
    final rec = ui.PictureRecorder();
    male(Canvas(rec));
    final b = await rec.endRecording().toImage(g.width.round(), g.height.round());
    File(datei)
      ..createSync(recursive: true)
      ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
  }

  /// Baut nur dieses eine Zimmer, eingerichtet mit [moebel].
  Future<(StaticScene, RoomDef)> zimmer(String id, String boden, List<PropDef> Function(MapDef map) moebel) async {
    final welt = (await Ermittlungen.ort('detektei')).szenario, r = welt.map.roomById[id]!;
    final nur = welt.ohneRaeume({for (final r in welt.map.rooms) if (r.id != id) r.id});
    final szene = StaticScene.build(
      nur.eingerichtet(id: 'plakat', rooms: [RoomDef(id: id, name: r.name, x: r.x, y: r.y, w: r.w, h: r.h, floor: boden, lit: true, outdoor: false)], props: moebel(nur.map), weather: 'none'),
      resolution: 3,
      bogenAufloesung: 0,
    );
    return (szene, r);
  }

  /// Boden, Rückwände und Möbel, dazwischen die Leute.
  void male(Canvas c, StaticScene szene, RoomDef raum, List<(String, double, double, double)> wer) {
    final buch = Besuchsbuch.lies((jsonDecode(File('content/buero/besuche.json').readAsStringSync()) as Map).cast());
    final figur = FigurePainter();
    for (final f in szene.floors) {
      if (f.image case final img?) c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), f.dst, Paint()..filterQuality = FilterQuality.medium);
      if (f.picture case final bild?) c.drawPicture(bild);
    }
    final leute = [...wer]..sort((a, b) => (a.$2 + a.$3).compareTo(b.$2 + b.$3));
    void stelle((String, double, double, double) p) {
      final look = p.$1.isEmpty ? detektivAussehen(MetaStore.memory()) : buch.leute[p.$1]!.look;
      figur.standing(c, Iso.toScreen(p.$2, p.$3), FigureLook.fromLook(look), facing: p.$4, ruhe: 1);
    }

    for (final d in [...szene.drawables]..sort((a, b) => a.depth.compareTo(b.depth))) {
      if (d.x >= raum.x + raum.w || d.y >= raum.y + raum.h) continue;
      while (leute.isNotEmpty && leute.first.$2 + leute.first.$3 < d.depth) {
        stelle(leute.removeAt(0));
      }
      if (d.picture case final bild?) c.drawPicture(bild);
    }
    leute.forEach(stelle);
  }

  test('Plakat', () async {
    final (szene, r) = await zimmer('teekueche', 'planks', (_) => [
      for (final (art, x, y, farbe) in _moebel) PropDef(type: art.split(':').first, gestalt: art.contains(':') ? art.split(':').last : null, x: x, y: y, color: farbe),
    ]);
    await lege('build/plakate/buero.png', const Size(1200, 800), (c) {
      final links = Iso.toScreen(r.x - 1, r.y + r.h.toDouble()).dx, rechts = Iso.toScreen(r.x + r.w.toDouble(), r.y - 1).dx;
      c.translate(600, 790);
      c.scale(1180 / (rechts - links));
      c.translate(-(links + rechts) / 2, -Iso.toScreen(r.x + r.w.toDouble(), r.y + r.h.toDouble()).dy);
      male(c, szene, r, _leute);
    });
    szene.dispose();
  });

  test('Zimmer am Abend', () async {
    final (szene, r) = await zimmer('buero', 'parquet', (map) => map.props);
    await lege('build/kulissen/buero_1.png', const Size(1600, 900), (c) {
      const alles = Rect.fromLTWH(0, 0, 1600, 900);
      c.drawRect(alles, Paint()..color = const Color(0xFF1C120C));
      c.save();
      c.translate(800, 430);
      c.scale(4.1);
      final m = Iso.toScreen(r.x + r.w / 2 - 0.5, r.y + r.h / 2 - 1.0);
      c.translate(-m.dx, -m.dy);
      male(c, szene, r, const []);
      c.restore();
      // Abend: Nur Ofen, Lampen und Radio leuchten.
      c.saveLayer(alles, Paint()..blendMode = BlendMode.multiply);
      c.drawRect(alles, Paint()..color = const Color(0xFF857380));
      for (final (x, y, w) in const [(560.0, 330.0, 620.0), (1150.0, 430.0, 420.0), (420.0, 640.0, 380.0)]) {
        c.drawCircle(Offset(x, y), w, Paint()..blendMode = BlendMode.screen..shader = ui.Gradient.radial(Offset(x, y), w, const [Color(0xFFFFB468), Color(0x00FFB468)]));
      }
      c.restore();
    });
    szene.dispose();
  });
}
