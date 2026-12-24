// Bildwerkstatt: Aufgaben an der Pinnwand (Reihe, Fäden, Stempel), dazu Zahlenschloss und Scheibe, je am Anfang,
// mitten im Zug und gelöst. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/wand_bogen_test.dart   →  build/bild/wand_<id>_<n>.png
//   GERAET=pc quer, NUR=<id>, DATEI=<kapitel.json> nimmt die Rätsel eines langen
//   Kapitels, SCHRIFT=2 doppelt so große Schrift.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/raetsel_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef, renderLook;

import '../../test/handgriffe/szenen.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc';

Future<void> _bild(WidgetTester t, String name) => t.runAsync(() async {
  final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1.5 : 2);
  final png = await b.toByteData(format: ui.ImageByteFormat.png);
  File('build/bild/wand_$name${_pc ? '_pc' : ''}.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
  b.dispose();
});

Future<void> _ruhe(WidgetTester t, [int n = 14]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 40));
  }
}

List<Map<String, Object?>> _szenen() {
  final datei = _umgebung['DATEI'];
  if (datei == null) return const [reiheSzene, faedenSzene, stempelSzene, zahlenschlossSzene, scheibeSzene, sterneSzene, magnetSzene, blickeSzene, randSzene, geboteSzene];
  final r = (jsonDecode(File(datei).readAsStringSync()) as Map)['raetsel'];
  return [
    for (final e in (r is Map ? r.values : r as List).cast<Map<String, Object?>>())
      if (e['szene'] case final Map szene) {...szene.cast<String, Object?>(), 'id': e['id']} else ?raetselSzene(e['art']! as String, e),
  ];
}

/// Eine Person aus der Karte des Kapitels, `du` ist die Detektei selbst.
({String name, String rolle, LookDef look})? _wer(Object? person) {
  if (person == null) return null;
  final akte = _umgebung['DATEI'] == null ? 'museum_herbst' : (jsonDecode(File(_umgebung['DATEI']!).readAsStringSync()) as Map)['akte'];
  final j = jsonDecode(File('content/ermittlung/orte/$akte/figuren.json').readAsStringSync()) as Map;
  if (person == 'du') return (name: 'Du', rolle: '', look: LookDef.fromJson(renderLook((j['detektiv'] as Map).cast())));
  final f = (j['figuren'] as List).cast<Map<String, Object?>>().where((f) => f['id'] == person).firstOrNull;
  return f == null ? null : (name: f['name']! as String, rolle: f['roleTitle']! as String, look: LookDef.fromJson(renderLook(f)));
}

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  for (final s in _szenen()) {
    final id = s['id']! as String;
    if ((_umgebung['NUR'] ?? id) != id) continue;
    testWidgets(id, (t) async {
      t.view.physicalSize = (_pc ? const Size(1280, 720) : const Size(390, 844)) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(
        key: _rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          builder: (context, kind) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(double.parse(_umgebung['SCHRIFT'] ?? '1'))),
            child: kind!,
          ),
          home: Scaffold(body: HandgriffSzene(szene: s, wer: _wer(s['person']), leute: _wer, onFertig: (_) {}, onZurueck: () {})),
        ),
      ));
      await _ruhe(t);
      await _bild(t, '${id}_1');
      if (s['handgriff'] == 'stille') {
        // Eine halbe Weile je Bild, bis er ganz nah ist, und zwei vom Ende.
        final n = (s['momente']! as List).length, weile = ((s['weile'] as num?) ?? 5.5) * 25;
        for (var i = 0; i < n; i++) {
          await _ruhe(t, (weile * (i == 0 ? 0.4 : 1)).round());
          await _bild(t, '${id}_${i + 2}');
        }
        await _ruhe(t, 100);
        await _bild(t, '${id}_${n + 2}');
        return;
      }
      if (s['handgriff'] == 'befragen') {
        // Den Knopf halten: das Schweigen auf halbem Weg.
        if (find.byKey(const Key('befragen-halten')).evaluate().isNotEmpty) {
          final g = await t.startGesture(t.getCenter(find.byKey(const Key('befragen-halten'))));
          await _ruhe(t, 100);
          await _bild(t, '${id}_2');
          await g.up();
        }
        await _ruhe(t);
      }

      if (s['handgriff'] == 'locken') {
        await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        for (var k = 0; k < 14; k++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await _bild(t, '${id}_2');
        for (var k = 0; k < 6; k++) {
          for (var n = 0; n < 160; n++) {
            await t.pump(const Duration(milliseconds: 50));
          }
          if (find.byKey(const Key('handgriff-tipp')).evaluate().isEmpty) break;
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        }
        await _ruhe(t, 20);
        await _bild(t, '${id}_3');
      }
      if (s['handgriff'] == 'lampen') {
        for (final (n, bild) in const [(4, 2), (40, 3)]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 12);
          }
          await _ruhe(t, 60);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'klopfen') {
        await _ruhe(t, 420);
        await _bild(t, '${id}_2');
        for (var k = 0; k < 40 && find.byKey(const ValueKey('tafel-A')).evaluate().isNotEmpty; k++) {
          await t.tap(find.byKey(ValueKey('tafel-${'ABCDEFGHIKLMNOPQRSTUVWXYZ'[k % 25]}')), warnIfMissed: false);
          await _ruhe(t, 2);
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_3');
      }
      if (s['handgriff'] == 'sterne') {
        for (final (n, bild) in const [(5, '2'), (9, '3'), (2, '4'), (4, '5'), (7, '6'), (20, '7')]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 4);
          }
          await _ruhe(t, 50);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'magnet') {
        final f = ((s['funde']! as List).first as Map), feld = t.getRect(find.byKey(const Key('see')));
        final z = await t.startGesture(feld.center);
        await _ruhe(t, 25);
        await _bild(t, '${id}_2');
        for (var k = 0; k < 40; k++) {
          await z.moveTo(Offset(feld.left + 12 + (feld.width - 24) * (f['x']! as num) / 100, feld.top + feld.height * (0.5 + 0.0105 * k)));
          await _ruhe(t, 2);
        }
        await _ruhe(t, 20);
        for (var k = 0; k < 30; k++) {
          await z.moveBy(const Offset(0.5, -5));
          await _ruhe(t, 2);
        }
        await _bild(t, '${id}_3');
        await z.up();
        for (var k = 0; k < 30 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 20);
        }
        await _bild(t, '${id}_4');
      }
      if (s['handgriff'] == 'gebote') {
        for (final (n, bild) in const [(0, '2'), (1, '3'), (2, '4'), (1, '5'), (2, '6')]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await _ruhe(t, 40);
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          }
          await _ruhe(t, n == 0 ? 18 : 12);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'blicke') {
        final feld = find.byKey(const Key('hochzeitsbild')), rand = s['rand'] == true;
        if (rand) {
          final z = await t.startGesture(t.getCenter(feld));
          await z.moveBy(Offset(0, t.getSize(feld).height * 0.17));
          await _ruhe(t, 6);
          await _bild(t, '${id}_2');
          await z.up();
        }
        for (final (n, bild) in rand ? const [(1, '3'), (1, '4')] : const [(1, '2'), (4, '3'), (9, '4'), (1, '5'), (1, '6')]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            if (!rand && find.byWidgetPredicate((w) => w is Text && (w.data ?? '').startsWith('9 ')).evaluate().isNotEmpty && n == 9) break;
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 12);
          }
          await _ruhe(t, rand ? 66 : 20);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'tischordnung') {
        for (final (n, bild) in const [(4, 2), (12, 3)]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 12);
          }
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'wenden') {
        for (var i = 0; i < (s['karten']! as List).length; i++) {
          final karte = find.byKey(ValueKey('karte-$i'));
          await t.timedDrag(karte, const Offset(200, 0), const Duration(milliseconds: 300), warnIfMissed: false);
          await _ruhe(t, 30);
          if (i == 0) await _bild(t, '${id}_2');
          await t.tapAt(const Offset(8, 200));
          await _ruhe(t, 20);
        }
        await _bild(t, '${id}_3');
      }

      // Aufgaben zum Anfassen: nur ansehen, gespielt werden sie in ihren eigenen Bögen.
      if (!const {'reihe', 'faeden', 'stempel', 'zahlenschloss', 'scheibe'}.contains(s['handgriff'])) return t.pump(const Duration(seconds: 20));

      Finder zettel(int i) => find.byKey(ValueKey('zettel-$i'));
      final n = (s['links'] as List? ?? const []).length;
      if (s['handgriff'] case 'zahlenschloss' || 'scheibe') {
        for (var k = 0; k < 5; k++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')));
          await _ruhe(t, k < 4 ? 2 : 3);
        }
        await _bild(t, '${id}_2');
        for (var k = 0; k < 3; k++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')));
          await _ruhe(t);
        }
        await t.tap(find.byKey(const Key('handgriff-pruefen')));
        await _ruhe(t, 18);
        await _bild(t, '${id}_3');
        return t.pump(const Duration(seconds: 20));
      }
      if (s['handgriff'] == 'stempel') {
        for (final i in s['loesung']! as List) {
          await t.tap(zettel(i as int), warnIfMissed: false);
          await _ruhe(t, i == (s['loesung']! as List).last ? 3 : 14);
        }
        await _bild(t, '${id}_2');
      } else {
        final (von, nach) = s['handgriff'] == 'reihe' ? (zettel(0), zettel(2)) : (zettel(0), zettel(n));
        if (n > 1) {
          await t.tap(zettel(1), warnIfMissed: false);
          await t.tap(zettel(n + 1), warnIfMissed: false);
        }
        final g = await t.startGesture(t.getCenter(von));
        await _ruhe(t, 6);
        for (var k = 1; k <= 8; k++) {
          await g.moveTo(Offset.lerp(t.getCenter(von), t.getCenter(nach), k / 12)! + const Offset(12, 0));
          await t.pump(const Duration(milliseconds: 30));
        }
        await _bild(t, '${id}_2');
        await g.up();
      }
      await _ruhe(t);
      for (var k = 0; k < 9 && s['handgriff'] != 'stempel'; k++) {
        await t.tap(find.byKey(const Key('handgriff-tipp')));
        await _ruhe(t, 4);
      }
      await _ruhe(t);
      await _bild(t, '${id}_3');
      await t.pump(const Duration(seconds: 20));
    });
  }
}
