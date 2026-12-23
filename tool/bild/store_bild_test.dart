// Bildwerkstatt für Stores und Webseite: die Szenen der Store-Bilder in voller Auflösung, wie sie
// auf Handy und Tablet aussehen. `tool/store/bilder.mjs` ruft das hier auf und setzt sie ins Bild.
//   SPRACHE=en GERAET=handy NUR=verhoer,karte flutter test tool/bild/store_bild_test.dart
//   →  build/store-bilder/roh/<gerät>-<motiv>-<sprache>.png
// Nie den Täter zeigen: keine Auflösung, kein Finale, kein letztes Kapitel.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/party/skript.dart';
import 'package:mordakte/tagesfall/tagesfall.dart';
import 'package:mordakte/stil/stil.dart' show RollFlaeche;
import 'package:mordakte_core/mordakte_core.dart';

import 'store_werkbank.dart';

/// Größe in Punkten, Pixel je Punkt, Rand oben und unten (Kamera und Wischbalken).
const _geraete = {
  'handy': (Size(440, 956), 2.5, 44.0, 22.0),
  'tablet': (Size(834, 1112), 2.1, 24.0, 20.0),
};

void main() {
  final nur = Platform.environment['NUR']?.split(',');
  final geraete = Platform.environment['GERAET']?.split(',');
  final sprache = Platform.environment['SPRACHE'] ?? 'de';

  setUpAll(() async {
    await werkbankEinrichten(sprache);
    // Zahlen für die Überschriften, damit sie mit jedem neuen Kapitel stimmen.
    final g = await Geschichte.laden();
    File('build/store-bilder/roh/zahlen.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({'kapitel': g.kapitel.length, 'stunden': g.minuten ~/ 60, 'akten': (await AktenKatalog.laden()).length}));
  });

  for (final MapEntry(key: geraet, value: (groesse, faktor, oben, unten)) in _geraete.entries) {
    if (geraete != null && !geraete.contains(geraet)) continue;
    final zoom = geraet == 'handy' ? 1.25 : 1.0;

    /// Ein Motiv: [tun] baut die Seite auf, danach wird sie abgelichtet.
    void motiv(String name, Future<void> Function(Werkbank w) tun) {
      if (nur != null && !nur.contains(name)) return;
      testWidgets('$geraet $name', (t) async {
        final w = Werkbank(t, sprache, groesse: groesse, faktor: faktor, oben: oben, unten: unten);
        await tun(w);
        await t.runAsync(() async {
          final b = await w.foto();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/store-bilder/roh/$geraet-$name-$sprache.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
        await w.fertig('$geraet $name');
      });
    }

    motiv('start', (w) async {
      DetekteiSeite.zuletzt = 'blue_palm';
      await w.seite(Routes.start);
    });
    motiv('geschichte', (w) async {
      await w.geschichte('gewoelbe', bis: 'gewoelbe_05');
      // Bis zu den Fotos hinunter.
      await w.t.drag(find.byType(RollFlaeche).first, Offset(0, geraet == 'handy' ? -720 : -640), warnIfMissed: false);
      await w.laufe(const Duration(milliseconds: 600));
    });
    motiv('kartei', (w) => w.kartei('ravensmoor', 'koechin', bis: 'ravensmoor_04'));
    motiv('verhoer', (w) async {
      await w.verhoer('ravensmoor_01', hand: verhoerHand);
      for (var i = 0; i <= 12; i++) {
        await w.zieheBeweis('f_stiefel', i / 12);
        await w.laufe(const Duration(milliseconds: 25));
      }
      await w.laufe(const Duration(milliseconds: 300));
    });
    motiv('wand', (w) => w.wand('nachtexpress_02', 'f_bett', 'f_holz', mitte: 'ne_schluessel', blick: geraet == 'handy' ? 0.74 : 1.05, ohne: const {'ne_leuchter', 'f_laterne', 'f_gong', 'f_gewicht', 'f_passt_nicht', 'f_mappe', 'f_strom'}));
    motiv('scheibe', (w) => w.raetsel('ravensmoor_04', RaetselArt.scheibe));
    // Die Grabung, das Herrenhaus und die Burg.
    motiv('karte', (w) => w.karte('siegel_01', zoom: zoom));
    motiv('haus', (w) => w.karte('ravensmoor_01', zoom: zoom));
    motiv('burg', (w) => w.karte('gewoelbe_01', zoom: zoom));
    motiv('gemeinsam', (w) {
      MordakteGame.debugInitialZoom = zoom;
      return zuDritt(w, 'geschichte_03');
    });
    motiv('tagesfall', (w) async {
      Tagesfall.jetzt = () => DateTime(2027, 1, 10);
      await w.seite(Routes.tagesfall);
    });
    motiv('rollen', (w) => w.abend(const PartyDev(fall: 'schlosskeller', rollen: 6, bis: PartyPhase.rollen, salz: 'store')));
    motiv('anklage', (w) => w.abend(const PartyDev(fall: 'nachtexpress', rollen: 6, bis: PartyPhase.anklage, salz: 'store')));
  }
}
