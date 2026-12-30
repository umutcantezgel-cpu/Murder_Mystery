// Bildwerkstatt: Handgriffe in Handy- und PC-Größe, in mehreren Zuständen.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/handgriff_bogen_test.dart
//   →  build/bild/handgriff_<szene>_<zustand>.png   (GERAET=pc für quer, NUR=garten)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/dietrich.dart';
import 'package:mordakte/handgriffe/dietrich_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/handgriffe/hoer_szenen.dart';
import '../../test/handgriffe/probe.dart';
import '../../test/handgriffe/szenen.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

const _rohr = <String, Object?>{
  'titel': 'Durchs Fernrohr',
  'handgriff': 'fernrohr',
  'ziele': [
    {'id': 'vier', 'ort': 'zehner', 'name': 'Der Vierte', 'text': 'Er sitzt noch oben.'},
  ],
};

final _rahmen = GlobalKey();
final _pc = Platform.environment['GERAET'] == 'pc';

Future<void> bild(WidgetTester t, String name) async {
  await t.runAsync(() async {
    final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1.5 : 2);
    final png = await b.toByteData(format: ui.ImageByteFormat.png);
    File('build/bild/handgriff_$name${_pc ? '_pc' : ''}.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    b.dispose();
  });
}

Future<void> zeige(WidgetTester t, Map<String, Object?> szene, {PartyDaten? daten}) async {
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
      home: Scaffold(body: HandgriffSzene(szene: szene, daten: daten, onFertig: (_) {}, onZurueck: () {})),
    ),
  ));
  await t.pump(const Duration(milliseconds: 100));
}

/// Punkt in Hundertsteln der freien Fläche.
Offset stelle(WidgetTester t, double x, double y) {
  final s = t.view.physicalSize / t.view.devicePixelRatio;
  return Offset(16 + (s.width - 32) * x / 100, 104 + (s.height - 104 - 112) * y / 100);
}

Future<void> ruhe(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  final nur = Platform.environment['NUR'];
  void szene(String name, Future<void> Function(WidgetTester t) lauf) {
    if (nur == null || nur == name) testWidgets(name, lauf);
  }

  // Was dabeisteht, sobald die Tasten den Zeiger lenken.
  szene('tasten', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    for (final (name, s) in const [('garten', gartenSzene), ('laermstreifen', laermstreifenSzene), ('birnen', birnenSzene), ('packen', packenSzene), ('sterne', sterneSzene), ('chemie', chemieSzene), ('fernrohr', _rohr), ('kuh', kuhSzene), ('knoten', knotenSzene), ('zahlenschloss', zahlenschlossSzene), ('tresor', tresorSzene), ('scheibe', scheibeSzene), ('gebote', geboteSzene), ('rohrpost', rohrpostSzene), ('fragestreifen', fragestreifenSzene), ('protokoll', protokollSzene), ('funk', funkSzene), ('klavier', klavierSzene), ('tonband', tonbandSzene), ('stimmprobe', stimmprobeSzene), ('geraeusche', geraeuscheSzene), ('schritte', schritteSzene)]) {
      await zeige(t, s);
      await ruhe(t);
      await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await ruhe(t, 6);
      await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await ruhe(t, 8);
      await bild(t, 'tasten_$name');
      await t.pumpWidget(const SizedBox());
      await ruhe(t);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  szene('reling', (t) async {
    await zeige(t, relingSzene);
    await ruhe(t);
    await bild(t, 'reling_1');
    await ruhe(t, 380);
    await bild(t, 'reling_2');
    await ruhe(t, 180);
    await bild(t, 'reling_3');
    await ruhe(t, 42);
    await bild(t, 'reling_4');
    await ruhe(t, 200);
  });

  szene('blinken', (t) async {
    await zeige(t, blinkenSzene);
    await ruhe(t);
    await bild(t, 'blinken_1');
    final m = t.view.physicalSize.center(Offset.zero) / t.view.devicePixelRatio;
    Future<void> licht(bool lang) async {
      final g = await t.startGesture(m);
      await ruhe(t, lang ? 12 : 4);
      await g.up();
      await ruhe(t, 3);
    }

    await licht(false);
    await licht(true);
    final g = await t.startGesture(m);
    await ruhe(t, 7);
    await bild(t, 'blinken_2');
    await ruhe(t, 6);
    await g.up();
    await ruhe(t, 3);
    for (final z in '.---...-'.split('')) {
      await licht(z == '-');
    }
    for (var i = 0; i < 200 && find.byKey(const ValueKey('blinken-K')).evaluate().isEmpty; i++) {
      await ruhe(t, 1);
      if (i == 60) await bild(t, 'blinken_3');
    }
    await ruhe(t);
    await bild(t, 'blinken_4');
  });

  szene('knoten', (t) async {
    await zeige(t, knotenSzene);
    await ruhe(t);
    await bild(t, 'knoten_1');
    for (var i = 0; i < 22; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await ruhe(t, 2);
    await bild(t, 'knoten_2');
    for (var i = 0; i < 12; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await ruhe(t, 4);
    await bild(t, 'knoten_3');
    for (final i in const [0, 2, 3, 5]) {
      await t.tapAt(t.getCenter(find.byKey(ValueKey('kreuzung-$i'))));
      await ruhe(t, 1);
    }
    await bild(t, 'knoten_4');
    for (var i = 0; i < 120; i++) {
      final k = find.byKey(const Key('knoten-ziehen'));
      if (k.evaluate().isEmpty) break;
      await t.tap(k);
      await ruhe(t, 3);
    }
    await bild(t, 'knoten_5');
    await ruhe(t, 40);
  });

  szene('sessel', (t) async {
    await zeige(t, sesselSzene);
    await bild(t, 'sessel_1');
    for (var i = 0; i < 260; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await bild(t, 'sessel_2');
    for (var i = 0; i < 195; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await bild(t, 'sessel_3');
    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pump(const Duration(seconds: 5));
  });

  szene('rohrpost', (t) async {
    await zeige(t, rohrpostSzene);
    await bild(t, 'rohrpost_1');
    for (final i in [0, 1, 2, 3, 5]) {
      await t.tapAt(t.getCenter(find.byKey(ValueKey('weiche-$i'))));
      await t.pump(const Duration(milliseconds: 50));
    }
    await ruhe(t);
    await bild(t, 'rohrpost_2_gestellt');
    for (var n = 0; n < 5; n++) {
      await t.tap(find.byKey(const Key('rohrpost-hebel')));
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      if (n == 1) await bild(t, 'rohrpost_3_faehrt');
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }
    await bild(t, 'rohrpost_4_da');
    await t.pump(const Duration(seconds: 5));
    await t.pump(const Duration(seconds: 5));
  });

  szene('schreibtisch', (t) async {
    await zeige(t, schreibtischSzene);
    await bild(t, 'schreibtisch_1');
    await t.dragFrom(stelle(t, 34, 40), const Offset(150, 60));
    await ruhe(t);
    await bild(t, 'schreibtisch_2_weg');
    await t.tapAt(stelle(t, 34, 40));
    await ruhe(t);
    await bild(t, 'schreibtisch_3_fund');
    await t.tap(find.byKey(const Key('handgriff-knopf')));
    await ruhe(t, 4);
    await t.tap(find.text('Lupe'));
    await t.pump();
    final g = await t.startGesture(stelle(t, 60, 40));
    await g.moveTo(stelle(t, 72, 24) + Offset(0, _pc ? 150 : 90));
    await ruhe(t);
    await bild(t, 'schreibtisch_4_lupe');
    await g.moveTo(stelle(t, 40, 90));
    await g.up();
    await t.tap(find.text('UV-Licht'));
    await t.pump();
    final h = await t.startGesture(stelle(t, 50, 60));
    await h.moveTo(stelle(t, 66, 82));
    await ruhe(t);
    await bild(t, 'schreibtisch_5_uv');
    await h.up();
  });

  szene('garten', (t) async {
    await zeige(t, gartenSzene);
    await bild(t, 'garten_1');
    final g = await t.startGesture(stelle(t, 60, 60));
    await g.moveTo(stelle(t, 44, 48));
    await ruhe(t);
    await bild(t, 'garten_2_licht');
    await g.up();
    await t.tap(find.byKey(const Key('handgriff-tipp')));
    await ruhe(t);
    await bild(t, 'garten_3_tipp');
  });

  szene('grabung', (t) async {
    await zeige(t, grabungSzene);
    await bild(t, 'grabung_1');
    await t.tap(find.text('Pinsel'));
    await t.pump();
    final g = await t.startGesture(stelle(t, 20, 26));
    for (final (x, y) in const [(50.0, 28.0), (18.0, 34.0), (52.0, 38.0), (20.0, 42.0), (54.0, 52.0), (76.0, 56.0), (62.0, 62.0), (80.0, 64.0)]) {
      await g.moveTo(stelle(t, x, y));
    }
    await ruhe(t);
    await bild(t, 'grabung_2_frei');
    await g.up();
  });

  szene('brief', (t) async {
    await zeige(t, briefSzene);
    await bild(t, 'brief_1');
    final flaeche = find.byKey(const Key('brief-flaeche'));
    final tipp = find.byKey(const Key('handgriff-tipp'));
    for (var i = 0; i < 4; i++) {
      await t.tap(tipp);
      await ruhe(t, 3);
    }
    await ruhe(t, 30);
    await bild(t, 'brief_2_halb');
    for (var i = 0; i < 4; i++) {
      await t.tap(tipp);
      await ruhe(t, 3);
    }
    await ruhe(t, 40);
    await t.tap(tipp);
    await ruhe(t, 8);
    await bild(t, 'brief_3_lesen');
    final m = t.getCenter(flaeche);
    for (var y = -160.0; y < 160; y += 14) {
      if (find.byKey(const Key('handgriff-knopf')).evaluate().isNotEmpty) break;
      await t.tapAt(m + Offset(10, y));
      await ruhe(t, 3);
    }
    await ruhe(t);
    await bild(t, 'brief_4_fund');
    await t.pumpWidget(const SizedBox());
  });

  szene('haelfte', (t) async {
    await zeige(t, haelfteSzene);
    await bild(t, 'haelfte_1');
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await ruhe(t, 3);
    }
    await ruhe(t, 40);
    await bild(t, 'haelfte_2_ganz');
    await t.pumpWidget(const SizedBox());
  });

  szene('glas', (t) async {
    await zeige(t, glasSzene);
    await bild(t, 'glas_1');
    // Mitte des Glases und kurze Striche darüber.
    final m = t.getCenter(find.byKey(const Key('abdruck-flaeche'))) + const Offset(0, -4), k = _pc ? 13.0 : 11.0;
    final g = await t.startGesture(m + Offset(-9 * k, -9 * k));
    for (final (x, y) in const [(9.0, -8.0), (-8.0, -4.0), (8.0, 0.0), (-7.0, 4.0), (7.0, 8.0)]) {
      await g.moveTo(m + Offset(x * k, y * k));
    }
    await ruhe(t, 3);
    await bild(t, 'glas_2_staub');
    await g.up();
    await t.tapAt(m + Offset(-0.14 * 28 * k * 0.98, -0.04 * 38 * k));
    await ruhe(t, 14);
    await bild(t, 'glas_3_folie');
    await ruhe(t, 20);
    final h = await t.startGesture(m + Offset(_pc ? -300 : -60, _pc ? 0 : -110));
    await h.moveBy(const Offset(4, 12));
    await ruhe(t, 3);
    await bild(t, 'glas_4_vergleich');
    await h.up();
    await t.tap(find.text('Nächste'));
    await t.pump();
    await t.tap(find.text('Nächste'));
    await t.pump();
    await t.tap(find.byKey(const Key('abdruck-passt')));
    await ruhe(t, 26);
    await bild(t, 'glas_5_beweis');
    await t.pumpWidget(const SizedBox());
  });

  szene('halle', (t) async {
    await zeige(t, hallenSzene, daten: klassenDaten('ravensmoor'));
    await ruhe(t, 40);
    await bild(t, 'halle_1');
    final g = await t.startGesture(t.getCenter(find.byKey(const ValueKey('tatfigur-butler'))));
    await g.moveBy(const Offset(0, -40));
    await g.moveTo(Offset(t.view.physicalSize.width / t.view.devicePixelRatio * 0.5, t.view.physicalSize.height / t.view.devicePixelRatio * 0.46));
    await ruhe(t, 3);
    await bild(t, 'halle_1b_zieht');
    await g.up();
    for (var i = 0; i < 8; i++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await ruhe(t, 3);
    }
    await t.tap(find.byKey(const ValueKey('tatzeit-1')));
    await ruhe(t, 20);
    await bild(t, 'halle_2_gestellt');
    await t.tap(find.byKey(const Key('tathergang-los')));
    await ruhe(t, 34);
    await bild(t, 'halle_3_spielt');
    await ruhe(t, 400);
    await bild(t, 'halle_4_ende');
    await t.pumpWidget(const SizedBox());
  });

  szene('schloss', (t) async {
    await zeige(t, schlossSzene);
    await ruhe(t, 6);
    await bild(t, 'schloss_1');
    final spiel = DietrichSpiel(schlossSzene);
    final (frei, u) = freieFlaeche(t);
    final m = Schlossmasse(frei, spiel.stifte.length);
    for (final (n, i) in spiel.folge.indexed) {
      // Unter den Stift greifen und langsam schieben.
      final unten = m.nachWelt(Offset(m.x(i), 36)) * u, g = await t.startGesture(unten);
      final hoch = (spiel.stifte[i].soll + 0.3) / 0.55 * m.mass * u;
      for (var k = 1; k <= 12; k++) {
        await g.moveTo(unten - Offset(0, hoch * k / 12));
        await ruhe(t, 1);
      }
      if (n == 2) await bild(t, 'schloss_2_klick');
      await g.up();
      await ruhe(t, 5);
      if (n == 3) {
        await t.tap(find.byKey(const Key('handgriff-tipp')));
        await ruhe(t, 5);
        await bild(t, 'schloss_3_tipp');
      }
    }
    await ruhe(t, 24);
    await bild(t, 'schloss_4_offen');
    await t.pumpWidget(const SizedBox());
  });

  szene('tresor', (t) async {
    await zeige(t, tresorSzene);
    await ruhe(t, 6);
    await bild(t, 'tresor_1');
    Future<void> dreh(int um, {bool nehmen = true}) async {
      final k = um > 0 ? LogicalKeyboardKey.pageDown : LogicalKeyboardKey.pageUp;
      for (var i = 0; i < um.abs(); i++) {
        await t.sendKeyEvent(k);
        await ruhe(t, 1);
      }
      if (nehmen) await t.tap(find.byKey(const Key('tresor-nehmen')));
      await ruhe(t, 4);
    }

    await dreh(28, nehmen: false);
    await bild(t, 'tresor_2_klick');
    await dreh(1, nehmen: false);
    await dreh(-1);
    await dreh(-46);
    await t.tap(find.byKey(const Key('handgriff-tipp')));
    await ruhe(t, 5);
    await bild(t, 'tresor_3_tipp');
    await dreh(73);
    await ruhe(t, 28);
    await bild(t, 'tresor_4_geht_auf');
    await ruhe(t, 30);
    await bild(t, 'tresor_5_ende');
    await t.pumpWidget(const SizedBox());
  });
}
