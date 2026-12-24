// Bildwerkstatt: „Deine Befragungen“ allein gespielt, vor der Frage, nach der
// Frage und nach der Nachfrage. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/nachfragen_bogen_test.dart
//   →  build/bild/nachfragen_<gerät>_<rolle><schritt>.png
// GERAET=<name> wählt eines der Geräte, RUNDE=<n> die Runde, ANZAHL=<n>, wie viele Personen.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/befragung.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/gespraechsbuehne.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'klein': Size(360, 640), 'tablet': Size(1024, 768), 'pc': Size(1440, 810)};

Map<String, Object?> _lies(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, Object?>;

void main() {
  setUpAll(() async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
  });

  final umgebung = Platform.environment;
  final geraet = umgebung['GERAET'] ?? 'hoch';
  testWidgets('Nachfragen $geraet', (t) async {
    t.view.physicalSize = _geraete[geraet]! * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final daten = PartyDaten.aus(
      (p) => _lies('content/party/schlosskeller/$p'),
      _lies('content/scenarios/ravensmoor.json').cast<String, dynamic>(),
      handarbeit: _lies('content/handgriffe/schlosskeller.json'),
    );
    final s = neueSitzung(rollen: 20, solo: true, daten: daten);
    spieleBis(s, PartyPhase.gespraeche, runde: int.parse(umgebung['RUNDE'] ?? '1'));
    final rahmen = GlobalKey();
    Future<void> bild(String name) async {
      for (var i = 0; i < 70; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.runAsync(() async {
        final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/nachfragen_${geraet}_$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    await t.pumpWidget(RepaintBoundary(
      key: rahmen,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('de'),
        theme: buildMordakteTheme(akte: AkteStil.fuer('schlosskeller')),
        home: Scaffold(body: BefragungBildschirm(sitzung: s)),
      ),
    ));
    await erzaehlerVorbei(t);
    for (final k in s.befragungen.take(int.parse(umgebung['ANZAHL'] ?? '1'))) {
      await antippen(t, find.byKey(ValueKey('wahl-${k.id}')));
      await bild('${k.rolle}0');
      for (var i = 1; i <= k.fragen.length; i++) {
        await antippen(t, find.byType(Antwortbalken).first);
        await bild('${k.rolle}$i');
      }
      await antippen(t, find.text(s.ui('ui.allgemein.zurueck')));
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
    s.dispose();
  });
}
