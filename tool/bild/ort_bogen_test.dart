// Bildwerkstatt: zeichnet einen Ort der großen Geschichte (content/ermittlung/orte/<ort>) als PNG,
// ohne Licht. Keine Behauptungen.
// Aufruf: ORT=detektei flutter test tool/bild/ort_bogen_test.dart  →  build/bild/ort_<ort>.png
// Mit UMGEBUNG=1 samt der Kulisse ringsum, mit SKALA=1.2 größer. Orte außerhalb der Geschichte: BASIS=content/beschattung.
// OFFEN=1 zeigt die Häuser einer Stadtkarte aufgeschnitten.
// OHNE=garten,steg lässt Räume und Möbel weg, wie `verborgen=` im Kapitel.
// KAPITEL=geschichte/17 stellt die Leute dazu, mit EREIGNIS=abend17 so, wie sie danach stehen. UM=21/6 zeigt nur
// die Gegend um diese Stelle.
// LEBEN=<Sekunde> zeichnet dazu, was sich in der Kulisse bewegt (Brandung, Möwen).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte/game/scene/wall_painter.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Ortsbogen', () async {
    final ort = Platform.environment['ORT'] ?? 'detektei';
    // Die Häuser der Akten liegen unter content/party, ihre Umgebung unter content/welt.
    final akte = Directory('content/welt/$ort').existsSync();
    final basis = '${Platform.environment['BASIS'] ?? (akte ? 'content/party' : 'content/ermittlung/orte')}/$ort';
    final offen = Platform.environment['OFFEN'] != null;
    final umgebung = Platform.environment['UMGEBUNG'] != null;
    Map<String, dynamic> lies(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;
    final g = RaumGraph.fromJson(lies('$basis/raeume.json'));
    final welt = lies(akte ? 'content/welt/$ort/welt.json' : '$basis/welt.json');
    final aussen = {...?(welt['aussen'] as List?)};
    final d = lies('$basis/setting.json')['darstellung'] as Map<String, dynamic>;
    final j = lies(d['vorlage'] as String);
    j['theme'] = {'palette': d['palette'], 'weather': const {'snow', 'laub'}.contains(d['wetter']) ? d['wetter'] : 'none', 'lightning': false, 'backdrop': umgebung ? welt['kulisse'] : 'none', 'dayAmbient': d['tagLicht'], 'nightAmbient': d['nachtLicht']};
    j['map'] = {
      'rows': g.karte.rows,
      'rooms': [
        for (final r in g.raeume.values)
          {'id': r.id, 'name': {'de': r.anzeigename}, 'x': r.x, 'y': r.y, 'w': r.b, 'h': r.l, 'floor': r.boden, if (aussen.contains(r.id) || r.boden == 'gravel' || r.boden == 'snow') 'outdoor': true},
      ],
      'props': [
        for (final e in g.einrichtung.values)
          if (e.blockiert || e.typ == 'rug' || e.typ == 'puddle') {'type': e.id == 'garderobe' ? 'party_jackenstaender' : e.id.startsWith(RegExp('becken|grube_')) ? 'becken' : e.typ, 'x': e.x, 'y': e.y, 'gestalt': ?gestaltNach(typ: e.typ, id: e.id, name: e.urname)},
      ],
      'bauten': [for (final b in g.bauten) b.toJson()],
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
    final ohne = {...?Platform.environment['OHNE']?.split(',')};
    final scene = StaticScene.build(ScenarioDef.fromJson(j).ohneRaeume(ohne, moebel: g.kacheln(ohne)));
    // Wer wo steht oder sitzt, bis zu dem Ereignis.
    final leute = <String, (double, double)>{};
    if (Platform.environment['KAPITEL'] case final k?) {
      final kapitel = lies('content/ermittlung/$k.json');
      void stelle(Object? wer) {
        for (final MapEntry(:key, :value) in ((wer as Map?) ?? const {}).entries) {
          final o = g.orte[value];
          if (o != null) {
            leute['$key'] = (o.x, o.y);
          } else if (value case [final num x, final num y]) {
            leute['$key'] = (x.toDouble(), y.toDouble());
          } else {
            leute.remove(key);
          }
        }
      }

      stelle(kapitel['personen']);
      final bis = Platform.environment['EREIGNIS'];
      for (final e in bis == null || bis.isEmpty ? const <Object?>[] : kapitel['ereignisse'] as List) {
        stelle((e as Map)['personen']);
        if (e['id'] == bis) break;
      }
    }
    final looks = {
      if (leute.isNotEmpty)
        for (final f in (lies('$basis/figuren.json')['figuren'] as List).cast<Map<String, dynamic>>()) f['id']: FigureLook.fromLook(LookDef.fromJson(renderLook(f.cast<String, Object?>()))),
    };
    var feld = scene.worldBounds;
    for (final s in scene.kulisse?.stuecke ?? const []) {
      feld = feld.expandToInclude(s.dst);
    }
    if (Platform.environment['UM']?.split('/').map(double.parse).toList() case [final x, final y]) {
      feld = Rect.fromCenter(center: Iso.toScreen(x, y, 0.4), width: 420, height: 280);
    }
    final skala = double.tryParse(Platform.environment['SKALA'] ?? '') ?? (umgebung ? 0.4 : 0.6);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, feld.width * skala, feld.height * skala), Paint()..color = scene.pal.background);
    c.scale(skala);
    c.translate(-feld.left, -feld.top);
    scene.kulisse?.zeichne(c, feld);
    final p = Paint()..filterQuality = FilterQuality.medium;
    for (final f in scene.floors) {
      if (f.image case final img?) {
        c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), f.dst, p);
      } else if (f.picture != null) {
        c.drawPicture(f.picture!);
      }
    }
    void male(StaticDrawable dr) {
      final bild = offen && dr.haus != null ? dr.lowPicture : leute.isNotEmpty ? dr.lowPicture ?? dr.picture : dr.picture;
      if (bild != null) c.drawPicture(bild);
      final t = dr.door;
      if (t != null && !t.locked) scene.wallPainter.paintDoorLeaf(c, t, 0.32, t.tall ? kDoorTop : 0.6);
    }

    final fig = FigurePainter();
    void figur(String id, double x, double y) {
      final look = looks[id] ?? FigureLook.fromLook(const LookDef()), wo = Iso.toScreen(x, y), platz = scene.sitzplatz(x, y), sitz = platz?.sitz;
      if (sitz == null) return fig.standing(c, wo, look, facing: 0.8);
      void teil(SitzTeil t) => fig.standing(c, wo + sitz.versatz, look, facing: sitz.blick, sitz: sitz.hoehe, teil: t, shadow: false);
      if (!sitz.davor) return teil(SitzTeil.ganz);
      teil(SitzTeil.beine);
      male(platz!);
      teil(SitzTeil.rumpf);
      c.save();
      c.clipPath(sitz.lehne(platz.x, platz.y));
      male(platz);
      c.restore();
    }

    final schichten = <(double, void Function())>[
      for (final dr in scene.drawables) (dr.depth, () => male(dr)),
      for (final MapEntry(key: id, value: (x, y)) in leute.entries) ((scene.sitzplatz(x, y)?.depth ?? x + y) + 0.01, () => figur(id, x, y)),
    ];
    schichten.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, malen) in schichten) {
      malen();
    }
    if (double.tryParse(Platform.environment['LEBEN'] ?? '') case final t?) {
      scene.kulisse?.meer?.brandung(c, feld, t);
      scene.kulisse?.hafen?.leben(c, feld, t);
    }
    final bild = await rec.endRecording().toImage((feld.width * skala).round(), (feld.height * skala).round());
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/ort_$ort.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
