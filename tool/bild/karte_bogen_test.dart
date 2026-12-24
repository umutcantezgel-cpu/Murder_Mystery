// Bildwerkstatt: der Kartenbildschirm mit seiner echten Oberfläche in den
// Größen verschiedener Geräte. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=<id> flutter test tool/bild/karte_bogen_test.dart
//   →  build/bild/karte_<akte>_<gerät>_<schritt>.png
// RUNDE=<n> wählt die Ermittlungsrunde, GERAET=<name> nur eines der Geräte,
// WAHL=<id> die Wahl der ersten Entscheidung (etwa eine Person zum Befragen).
// LISTE=1 wählt stattdessen jede Möglichkeit aus der Liste, von weitem.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/bildschirme/karte.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

const _geraete = {
  'klein': Size(360, 640),
  'hoch': Size(390, 844),
  'quer': Size(844, 390),
  'tablet': Size(1024, 768),
  'pc': Size(1440, 810),
};

/// Mit `KLASSE=forensic` (oder profiler, excop, journalist, medic) sieht man ihre Zeichen auf der Karte.
class _Sitzung extends PartySitzung {
  _Sitzung(super.daten, {super.wuerfel});

  @override
  String? get detektivKlasse => Platform.environment['KLASSE'];
}

void main() {
  setUpAll(() async {
    await echteSchriften();
    // Symbole aus dem Flutter-Paket, sonst stehen dort leere Kästchen.
    final flutter = Platform.environment['FLUTTER_ROOT'];
    final symbole = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
  });

  final fall = Platform.environment['AKTE'] ?? 'schlosskeller';
  final runde = int.parse(Platform.environment['RUNDE'] ?? '1');
  for (final g in _geraete.entries) {
    if (Platform.environment['GERAET'] case final nur? when nur != g.key) continue;
    testWidgets('Karte $fall ${g.key}', (t) async {
      t.view.physicalSize = g.value * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final daten = klassenDaten(fall);
      final s = _Sitzung(daten, wuerfel: const FesterWuerfel.neutral());
      s.kartenAnlegen(abstecher: abstecherVon(fall));
      s.einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad(daten.kanon.pfade.first, daten.kanon.pfade).code);
      spieleBis(s, PartyPhase.entscheidungen, runde: runde);
      final rahmen = GlobalKey();
      await t.pumpWidget(RepaintBoundary(
        key: rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          theme: buildMordakteTheme(akte: AkteStil.fuer(fall)),
          home: Scaffold(body: KartenBildschirm(sitzung: s)),
        ),
      ));
      Future<void> bild(String name) async {
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/karte_${fall}_${g.key}_$name.png')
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

      await lauf(12);
      await bild('0wahl');
      if (Platform.environment['LISTE'] == '1') {
        for (final o in s.laufendeEntscheidung!.optionen) {
          s.schlageVor(o.id);
          await lauf(1.5);
          await bild('liste_${o.id}');
          s.verwerfen();
          await lauf(1);
        }
        await t.pumpWidget(const SizedBox());
        s.dispose();
        return;
      }
      // Mit dem Joystick los, dann neben dem ersten Ziel stehen.
      final finger = await t.startGesture(Offset(90, g.value.height - 90));
      await finger.moveBy(const Offset(34, -18));
      await lauf(0.5);
      await bild('0laeuft');
      await finger.up();
      final wahl = Platform.environment['WAHL'] ?? s.laufendeEntscheidung!.optionen.first.id;
      s.detektivSetzen.value = s.karte.ziele[wahl];
      await lauf(1.5);
      await bild('0nah');
      s.schlageVor(wahl);
      await lauf(0.5);
      await bild('1vorschlag');
      s.bestaetigen();
      await lauf(0.8);
      await bild('2weg');
      await lauf(1.2);
      await bild('2aktion');
      s.aktionFertig(s.zug!.aktion);
      await lauf(1.5);
      await bild(s.gespraechsszene == null ? '3wurf' : '3frage');
      if (s.gespraechsszene != null) {
        await lauf(4);
        await bild('4frage');
        s.gespraechGefuehrt(gut: true);
        await lauf(2);
        await bild('5aussage');
      }
      if (s.handszenen.isNotEmpty) {
        s.vonHand(Stufe.erfolg);
        await lauf(1.5);
        await bild('4selbst');
      }
      await t.pumpWidget(const SizedBox());
      s.dispose();
    });
  }
}
