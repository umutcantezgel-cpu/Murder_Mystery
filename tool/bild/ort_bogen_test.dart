// Bildwerkstatt: zeichnet einen Ort der großen Geschichte (content/ermittlung/orte/<ort>) als PNG,
// ohne Licht. Keine Behauptungen.
// Aufruf: ORT=detektei flutter test tool/bild/ort_bogen_test.dart  →  build/bild/ort_<ort>.png
// Mit UMGEBUNG=1 samt der Kulisse ringsum, mit SKALA=1.2 größer.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte/game/scene/wall_painter.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Ortsbogen', () async {
    final ort = Platform.environment['ORT'] ?? 'detektei';
    final umgebung = Platform.environment['UMGEBUNG'] != null;
    Map<String, dynamic> lies(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;
    final g = RaumGraph.fromJson(lies('content/ermittlung/orte/$ort/raeume.json'));
    final d = lies('content/ermittlung/orte/$ort/setting.json')['darstellung'] as Map<String, dynamic>;
    final j = lies(d['vorlage'] as String);
    j['theme'] = {'palette': d['palette'], 'weather': d['wetter'] == 'snow' ? 'snow' : 'none', 'lightning': false, 'backdrop': umgebung ? lies('content/ermittlung/orte/$ort/welt.json')['kulisse'] : 'none', 'dayAmbient': d['tagLicht'], 'nightAmbient': d['nachtLicht']};
    j['map'] = {
      'rows': g.karte.rows,
      'rooms': [
        for (final r in g.raeume.values)
          {'id': r.id, 'name': {'de': r.anzeigename}, 'x': r.x, 'y': r.y, 'w': r.b, 'h': r.l, 'floor': r.boden, if (r.boden == 'gravel' || r.boden == 'snow') 'outdoor': true},
      ],
      'props': [
        for (final e in g.einrichtung.values)
          if (e.blockiert || e.typ == 'rug' || e.typ == 'puddle') {'type': e.id == 'garderobe' ? 'party_jackenstaender' : e.id.startsWith(RegExp('becken|grube')) ? 'becken' : e.typ, 'x': e.x, 'y': e.y, 'gestalt': ?gestaltNach(typ: e.typ, id: e.id, name: e.urname)},
      ],
      'spawn': [
        [5, 5],
      ],
      'councilRoom': d['ratsraum'],
    };
    j['hotspots'] = <Object>[];
    j['items'] = <Object>[];
    // Alle Orte müssen vom Start aus erreichbar sein.
    for (final o in g.orte.keys) {
      if (g.weg(g.orte.keys.first, o) == null) fail('Kein Weg zu $o');
    }
    final scene = StaticScene.build(ScenarioDef.fromJson(j));
    var welt = scene.worldBounds;
    for (final s in scene.kulisse?.stuecke ?? const []) {
      welt = welt.expandToInclude(s.dst);
    }
    final skala = double.tryParse(Platform.environment['SKALA'] ?? '') ?? (umgebung ? 0.4 : 0.6);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, welt.width * skala, welt.height * skala), Paint()..color = scene.pal.background);
    c.scale(skala);
    c.translate(-welt.left, -welt.top);
    scene.kulisse?.zeichne(c, welt);
    final p = Paint()..filterQuality = FilterQuality.medium;
    for (final f in scene.floors) {
      if (f.image case final img?) {
        c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), f.dst, p);
      } else if (f.picture != null) {
        c.drawPicture(f.picture!);
      }
    }
    for (final dr in [...scene.drawables]..sort((a, b) => a.depth.compareTo(b.depth))) {
      if (dr.picture != null) c.drawPicture(dr.picture!);
      final t = dr.door;
      if (t != null && !t.locked) scene.wallPainter.paintDoorLeaf(c, t, 0.32, t.tall ? kDoorTop : 0.6);
    }
    final bild = await rec.endRecording().toImage((welt.width * skala).round(), (welt.height * skala).round());
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/ort_$ort.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
