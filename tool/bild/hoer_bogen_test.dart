// Bildwerkstatt: Hörszenen in Handy- und PC-Größe, in mehreren Zuständen.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/hoer_bogen_test.dart
//   →  build/bild/handgriff_<szene>_<zustand>.png   (GERAET=pc für quer, NUR=garten)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/stimmprobe.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/handgriffe/hoer_szenen.dart';
import '../../test/party_widgets/hilfe.dart';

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
  setUpAll(echteSchriften);
  final nur = Platform.environment['NUR'];
  void szene(String name, Future<void> Function(WidgetTester t) lauf) {
    if (nur == null || nur == name) testWidgets(name, lauf);
  }

  szene('funk', (t) async {
    await zeige(t, funkSzene);
    await ruhe(t);
    await bild(t, 'funk_1');
    // Mit den Tasten zum Leuchtturm ganz rechts.
    for (var i = 0; i < 160 && find.byKey(const Key('funk-tafel')).evaluate().isEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump(const Duration(milliseconds: 20));
      if (i == 150) await t.sendKeyEvent(LogicalKeyboardKey.pageUp);
    }
    await bild(t, 'funk_2_morse');
    if (find.byKey(const Key('funk-tafel')).evaluate().isEmpty) return;
    await t.tap(find.byKey(const Key('funk-tafel')));
    await ruhe(t, 24);
    for (final k in [LogicalKeyboardKey.keyL, LogicalKeyboardKey.keyI, LogicalKeyboardKey.keyC]) {
      await t.sendKeyEvent(k);
      await ruhe(t, 24);
    }
    await bild(t, 'funk_3_tafel');
    for (final k in [LogicalKeyboardKey.keyH, LogicalKeyboardKey.keyT, LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyU, LogicalKeyboardKey.keyS]) {
      await t.sendKeyEvent(k);
      await ruhe(t, 4);
    }
    await ruhe(t);
    await bild(t, 'funk_4_buch');
  });

  szene('wand', (t) async {
    await zeige(t, wandSzene);
    await ruhe(t);
    await bild(t, 'wand_1');
    await t.tap(find.byKey(const Key('wand-los')));
    final g = await t.startGesture(stelle(t, 28, 26));
    await ruhe(t, 40);
    await bild(t, 'wand_2_lauscht');
    await ruhe(t, 120);
    await bild(t, 'wand_3');
    await g.up();
    await ruhe(t, 200);
    await bild(t, 'wand_4_luecke');
  });

  szene('geraeusche', (t) async {
    await zeige(t, geraeuscheSzene);
    await ruhe(t);
    await bild(t, 'geraeusche_1');
    Future<void> taste(LogicalKeyboardKey k, [int n = 6]) async {
      await t.sendKeyEvent(k);
      await ruhe(t, n);
    }

    await taste(LogicalKeyboardKey.enter);
    await taste(LogicalKeyboardKey.arrowRight);
    await taste(LogicalKeyboardKey.arrowRight, 30);
    await bild(t, 'geraeusche_2_probiert');
    await taste(LogicalKeyboardKey.enter);
    for (final n in [3, 5, 4, 7]) {
      for (var i = 0; i < n; i++) {
        await taste(LogicalKeyboardKey.arrowRight, 1);
      }
      await taste(LogicalKeyboardKey.enter);
    }
    await bild(t, 'geraeusche_3_voll');
    if (find.byKey(const Key('geraeusch-vergleich')).evaluate().isNotEmpty) await t.tap(find.byKey(const Key('geraeusch-vergleich')));
    await ruhe(t, 10);
    await bild(t, 'geraeusche_4_vergleich');
    await ruhe(t, 40);
    for (var i = 0; i < 5; i++) {
      if (find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty) await t.tap(find.byKey(const Key('handgriff-tipp')));
      await ruhe(t, 4);
    }
    await ruhe(t, 20);
    await bild(t, 'geraeusche_5_frage');
  });

  szene('schritte', (t) async {
    await zeige(t, schritteSzene);
    await ruhe(t);
    await bild(t, 'schritte_1');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await ruhe(t, 90);
    await bild(t, 'schritte_2_hoeren');
    await ruhe(t, 420);
    await bild(t, 'schritte_3_gehoert');
    Future<void> geh(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await ruhe(t, 2);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await ruhe(t, 12);
    }

    await geh(LogicalKeyboardKey.arrowLeft);
    await geh(LogicalKeyboardKey.arrowLeft);
    await t.tap(find.text('Mitschrift'));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await ruhe(t, 40);
    await bild(t, 'schritte_4_mitschrift');
    for (var i = 0; i < 6; i++) {
      if (find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty) await t.tap(find.byKey(const Key('handgriff-tipp')));
      await ruhe(t, 4);
    }
    await ruhe(t, 20);
    await bild(t, 'schritte_5_frage');
  });

  szene('tonband', (t) async {
    await zeige(t, tonbandSzene);
    await ruhe(t);
    await bild(t, 'tonband_1');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await ruhe(t, 70);
    await bild(t, 'tonband_2_spielt');
    await t.tap(find.byKey(const Key('handgriff-tipp')));
    await ruhe(t);
    await bild(t, 'tonband_3_tipp');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await ruhe(t, 34);
    await t.tap(find.byKey(const Key('band-schnitt')));
    await ruhe(t, 8);
    await bild(t, 'tonband_4_schnitt');
    await t.tap(find.byKey(const Key('schnipsel-1')));
    await ruhe(t, 50);
    await bild(t, 'tonband_5_schnipsel');
    await t.tap(find.byKey(const Key('band-kleben')));
    await ruhe(t, 6);
    await bild(t, 'tonband_6_ganz');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
  });

  szene('klavier', (t) async {
    await zeige(t, klavierSzene);
    await ruhe(t);
    await bild(t, 'klavier_1');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await ruhe(t, 22);
    await bild(t, 'klavier_2_vorspiel');
    await ruhe(t, 40);
    // D5 steht als zweite weiße Taste von links, falls der Umfang reicht; hier über Pfeile.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await ruhe(t, 3);
    await bild(t, 'klavier_3_du');
    await t.tap(find.byKey(const Key('handgriff-tipp')));
    await ruhe(t, 6);
    await bild(t, 'klavier_4_tipp');
    for (var i = 0; i < 7; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await ruhe(t);
    await bild(t, 'klavier_5_fund');
  });

  szene('stimmprobe', (t) async {
    await zeige(t, stimmprobeSzene);
    await ruhe(t, 40);
    await bild(t, 'stimmprobe_1');
    for (var k = 0; k < 3; k++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await ruhe(t, 3);
      if (k == 0) await bild(t, 'stimmprobe_2_tipp');
      for (final taste in [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft]) {
        for (var i = 0; i < 75 && find.byKey(const Key('stimme-weiter')).evaluate().isEmpty; i++) {
          await t.sendKeyDownEvent(taste);
          await t.sendKeyUpEvent(taste);
          await t.pump(const Duration(milliseconds: 5));
          if (stimmprobeSitzt(t)) break;
        }
        if (stimmprobeSitzt(t)) break;
      }
      await ruhe(t, 4);
    }
    await bild(t, 'stimmprobe_3_klar');
    await t.tap(find.byKey(const Key('stimme-weiter')));
    await ruhe(t, 30);
    await bild(t, 'stimmprobe_4_vergleich');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await ruhe(t, 20);
    await bild(t, 'stimmprobe_5_falsch');
    await t.tap(find.byKey(const Key('stimme-wahl')));
    await ruhe(t, 4);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await ruhe(t, 20);
    await bild(t, 'stimmprobe_6_richtig');
    await t.tap(find.byKey(const Key('stimme-wahl')));
    await ruhe(t, 12);
    await bild(t, 'stimmprobe_7_ende');
    await t.pump(const Duration(seconds: 6));
  });
}

/// Ob der zuletzt getippte Regler sitzt: Dann ist der Tipp verschwunden.
bool stimmprobeSitzt(WidgetTester t) => (t.state(find.byType(Stimmprobe)) as dynamic).tippErledigt as bool;
