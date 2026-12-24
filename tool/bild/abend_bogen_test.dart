// Bildwerkstatt: die Bildschirme eines langen Abends im Schlosskeller mit
// ihrer echten Oberfläche, von der Vorstellung bis zum Morgen. Keine
// Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/abend_bogen_test.dart
//   →  build/bild/abend_<gerät>_<nr><schritt>.png
// GERAET=<name> wählt eines der Geräte, FILM=<sekunden> die Stelle der
// zweiten Aufnahme der Rückblende, AB=finale lässt alles davor aus.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/party_seite.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/rundgang_hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'klein': Size(360, 640), 'tablet': Size(1024, 768), 'pc': Size(1440, 810), 'laptop': Size(1280, 720), 'gross': Size(1920, 1080)};

void main() {
  setUpAll(() async {
    await echteSchriften();
    final flutter = Platform.environment['FLUTTER_ROOT'];
    final symbole = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
  });

  final geraet = Platform.environment['GERAET'] ?? 'hoch';
  testWidgets('Abend $geraet', (t) async {
    rundgangWeltAusDateien();
    t.view.physicalSize = _geraete[geraet]! * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final s = rundgangSitzung();
    testAbendzeit(t, s);
    final rahmen = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: rahmen,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('de'),
        theme: buildMordakteTheme(akte: AkteStil.fuer('schlosskeller')),
        home: Scaffold(body: ListenableBuilder(listenable: s, builder: (context, _) => bildschirm(s))),
      ),
    ));
    var nr = 0;
    var uhr = 0.0;
    Future<void> bild(String name, [double sekunden = 2]) async {
      for (var i = 0; i < sekunden * 20; i++) {
        uhr += 0.05;
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.runAsync(() async {
        final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/abend_${geraet}_${'${nr++}'.padLeft(2, '0')}$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    final abFinale = Platform.environment['AB'] == 'finale';
    while (!abFinale && s.phase != PartyPhase.intro) {
      s.weiter();
    }
    if (!abFinale) {
      if (s.einstimmung != null) {
        await bild('einstimmung');
        s.einstimmungUeberspringen();
      }
      for (var i = 0; i < 3 && s.rundgang != null; i++) {
        await bild('vorspiel', 4);
        s.rundgangWeiter();
      }
      if (s.rundgang != null) s.rundgangUeberspringen();
      await bild('einleitung', 4);
      spieleBis(s, PartyPhase.gruppenwahl);
      await bild('gruppenwahl');
      spieleBis(s, PartyPhase.anklage);
      await bild('anklage');
    }
    spieleBis(s, PartyPhase.finale);
    await bild('urteil');
    // Bis zur Rückblende blättern.
    while (find.byType(GameView).evaluate().isEmpty) {
      await t.tap(find.byKey(const ValueKey('erzaehler-weiter')));
      await t.pump(const Duration(milliseconds: 50));
    }
    // Sie läuft nach der Uhr dieses Werkzeugs, nicht nach der Wanduhr.
    uhr = 0;
    (t.widget<GameView>(find.byType(GameView)).session as PartyKartenSession)
      // ignore: invalid_use_of_visible_for_testing_member
      ..testUhr = (() => uhr)
      ..neuStarten();
    await bild('finale', 3);
    await bild('finale', double.parse(Platform.environment['FILM'] ?? '6'));
    s.weiter();
    await bild('aufloesung', 3);
    while (s.phase != PartyPhase.ende) {
      s.weiter();
    }
    await bild('morgen', 4);
    if (s.rundgang != null) s.rundgangUeberspringen();
    await bild('schluss');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
    s.dispose();
  });
}
