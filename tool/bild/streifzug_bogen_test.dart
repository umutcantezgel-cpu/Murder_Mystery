// Bildwerkstatt: der Streifzug des langen Abends mit seiner echten Oberfläche
// am Handy (oder in einer anderen Gerätegröße). Keine Behauptungen; nur zum
// Ansehen. Aufruf: flutter test tool/bild/streifzug_bogen_test.dart
//   →  build/bild/streifzug_<gerät>_<schritt>.png
// GERAET=<name> wählt eines der Geräte, RUNDE=<n> die Ermittlungsrunde.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/party_seite.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/streifzug_karte.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'klein': Size(360, 640), 'tablet': Size(1024, 768), 'pc': Size(1440, 810)};

Map<String, Object?> _json(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, Object?>;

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
  final runde = int.parse(Platform.environment['RUNDE'] ?? '1');
  testWidgets('Streifzug $geraet', (t) async {
    final kanon = langDaten.kanon;
    final welt = WeltEbenen.ausJson(_json('content/welt/schlosskeller/langfassung.json'), kanon);
    final szenarien = partyEbenenSzenarien(kanon, _json('content/scenarios/ravensmoor.json').cast<String, dynamic>(), welt,
        id: langDaten.szenario.id, welt: _json('content/welt/schlosskeller/welt.json'));
    StreifzugWelt.vorgabe = StreifzugWelt(welt, szenarien, Erkundung.ausJson(_json('content/welt/schlosskeller/erkundung.json')));
    addTearDown(() => StreifzugWelt.vorgabe = null);
    t.view.physicalSize = _geraete[geraet]! * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final s = PartySitzung(langDaten, wuerfel: const FesterWuerfel.neutral(), salz: 'streifzug-probe');
    s.einrichten(rollen: 4, detektiv: 'w', solo: true, code: FallCode.fuerPfad('ahmet', kanon.pfade).code, fassung: Abendfassung.lang);
    spieleBis(s, PartyPhase.gespraeche, runde: runde);
    testAbendzeit(t, s);
    final rahmen = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: rahmen,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('de'),
        theme: buildMordakteTheme(akte: AkteStil.fuer('schlosskeller')),
        home: Scaffold(body: PartyAblauf(sitzung: s)),
      ),
    ));
    var nr = 0;
    Future<void> bild(String name) async {
      await t.runAsync(() async {
        final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/streifzug_${geraet}_${nr++}$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> lauf(double sekunden) async {
      for (var i = 0; i < sekunden * 20; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> tippe(Key k) async {
      final f = find.byKey(k);
      if (f.evaluate().isEmpty) return;
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pump();
    }

    await lauf(3);
    await bild('start');
    await tippe(const ValueKey('streifzug-los'));
    await lauf(9);
    await bild('frei');
    final pflicht = s.befragungen.firstWhere((k) => k.pflicht);
    await tippe(ValueKey('streifzug-treff:${pflicht.id}'));
    await lauf(2);
    await bild('weg');
    await lauf(3);
    await bild('weg');
    for (var i = 0; i < 40 && s.streifzug.unterwegs != null; i++) {
      await lauf(0.5);
    }
    await lauf(1.5);
    await bild('treffen');
    s.streifzug.schliessen();
    await lauf(3);
    await bild('danach');
    s.streifzug.gehe('erkunde:ek_brunnen');
    await lauf(1.2);
    await bild('erkunden');
    for (var i = 0; i < 40 && s.streifzug.unterwegs != null; i++) {
      await lauf(0.5);
    }
    s.streifzug.schliessen();
    await lauf(2);
    await bild('hof');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
    s.dispose();
  });
}
