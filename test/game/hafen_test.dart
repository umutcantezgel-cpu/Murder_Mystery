// Kulisse „hafen“: Geländer statt Mauern am Kai, Pforten, Ponton und Barkasse
// schwimmen, und die ganze Szene lässt sich bauen.
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/kulisse_hafen.dart';
import 'package:mordakte/game/scene/palette.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte_core/mordakte_core.dart';

const _karte = [
  '##########    ',
  '#........#    ',
  '#........#    ',
  '####+#########',
  '#............#',
  '#............#',
  '######+#######',
  '    #....#    ',
  '    #....#....',
  '    ######    ',
];

Map<String, dynamic> _raum(String id, int x, int y, int b, int l, {bool aussen = false}) =>
    {'id': id, 'name': {'de': id}, 'x': x, 'y': y, 'w': b, 'h': l, 'floor': aussen ? 'stone' : 'planks', if (aussen) 'outdoor': true};

ScenarioDef _szenario() {
  final j = jsonDecode(File('content/scenarios/ravensmoor.json').readAsStringSync()) as Map<String, dynamic>;
  (j['theme'] as Map<String, dynamic>)['backdrop'] = 'hafen';
  j['map'] = {
    'rows': _karte,
    'rooms': [_raum('halle', 1, 1, 8, 2), _raum('kai', 1, 4, 12, 2, aussen: true), _raum('ponton', 5, 7, 4, 2, aussen: true)],
    'props': [
      {'type': 'cabinet', 'x': 2, 'y': 4, 'gestalt': 'rettungsring'},
      {'type': 'crate', 'x': 9, 'y': 5, 'gestalt': 'hafenpoller'},
    ],
    'spawn': [
      [3, 1],
    ],
    'councilRoom': 'halle',
  };
  j['hotspots'] = <Object>[];
  j['items'] = <Object>[];
  return ScenarioDef.fromJson(j);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final s = _szenario();
  final hafen = Hafen.aus(s.map, 'hafen', ScenePalette.fromTheme(s.theme))!;

  test('Am Kai steht ein Geländer, am Haus eine Mauer', () {
    expect(hafen.gelaender(0, 5), isNot(0));
    expect(hafen.gelaender(13, 4), isNot(0));
    expect(hafen.gelaender(4, 8), isNot(0));
    expect(hafen.gelaender(0, 1), 0, reason: 'Außenwand der Halle');
    expect(hafen.gelaender(2, 3), 0, reason: 'zwischen Halle und Kai');
    expect(hafen.gelaender(3, 5), 0, reason: 'Boden');
  });

  test('Zwischen Kai und Ponton ist eine Pforte, am Haus eine Tür', () {
    expect(hafen.pforte(6, 6, alongX: true), isTrue);
    expect(hafen.pforte(4, 3, alongX: true), isFalse);
  });

  test('Der Ponton schwimmt vor der Kaimauer', () {
    expect(Hafen.schwimmt(s.map.roomById['ponton']!), isTrue);
    expect(Hafen.schwimmt(s.map.roomById['kai']!), isFalse);
    expect(hafen.kaiSued, 7);
    expect(hafen.nass(2, 8), isTrue);
    expect(hafen.nass(2, 5), isFalse);
    expect(hafen.nass(Hafen.fleetWest, 3), isTrue);
  });

  test('Szene und Bewegung lassen sich zeichnen', () {
    final szene = StaticScene.build(s);
    expect(szene.kulisse?.hafen, isNotNull);
    expect(szene.doors.where((d) => d.door!.pforte), hasLength(1));
    final rec = PictureRecorder();
    final c = Canvas(rec);
    for (final t in [0.0, 3.0, 7.5]) {
      szene.kulisse!.hafen!.leben(c, szene.worldBounds.inflate(600), t);
    }
    rec.endRecording().dispose();
    szene.dispose();
  });

  test('Draußen auf dem Strom: Fehlt das Land, ist ringsum nur Wasser', () {
    final auf = s.ohneRaeume({'halle', 'kai'});
    final strom = Hafen.aus(auf.map, 'hafen', ScenePalette.fromTheme(auf.theme))!;
    expect(strom.offen, isTrue);
    expect(hafen.offen, isFalse);
    expect([(2, 5), (2, 1), (-9, 0), (12, 8)].every((p) => strom.nass(p.$1, p.$2)), isTrue);
    final szene = StaticScene.build(auf);
    expect(szene.kulisse, isNotNull);
    final rec = PictureRecorder();
    szene.kulisse!.hafen!.leben(Canvas(rec), szene.worldBounds.inflate(600), 3);
    rec.endRecording().dispose();
    szene.dispose();
  });
}
