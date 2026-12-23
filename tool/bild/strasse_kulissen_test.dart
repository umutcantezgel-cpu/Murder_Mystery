// Bildwerkstatt: die vier Kulissen der Beschattungen, aus der Altstadt selbst.
// Aufruf: flutter test tool/bild/strasse_kulissen_test.dart  →  build/kulissen/strasse_1.png …
// Danach: for i in 1 2 3 4; do convert build/kulissen/strasse_$i.png -resize 1600x -quality 74 -define webp:method=6 assets/kulissen/strasse_$i.webp; done
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/beschattung/karte.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/beschattung/hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

const _bilder = [
  (ort: (20.5, 19.5), wetter: 'clear', zeit: 'daemmerung', vor: 26.0),
  (ort: (30.5, 17.5), wetter: 'clear', zeit: 'tag', vor: 40.0),
  (ort: (32.5, 8.5), wetter: 'rain', zeit: 'abend', vor: 20.0),
  (ort: (43.5, 21.5), wetter: 'clear', zeit: 'daemmerung', vor: 60.0),
];

void main() {
  setUpAll(echteSchriften);
  for (final (i, b) in _bilder.indexed) {
    testWidgets('Kulisse ${i + 1}', (t) async {
      t.view.physicalSize = const Size(1600, 900);
      t.view.devicePixelRatio = 1.6;
      addTearDown(t.view.reset);
      final rahmen = GlobalKey();
      final karte = StrassenKarte(stadtDaten(wetter: b.wetter, zeit: b.zeit), auftragBei(wetter: b.wetter, zeit: b.zeit))..halte(true);
      karte.gang.spuleVor(b.vor);
      karte.setzeDetektiv(b.ort.$1, b.ort.$2);
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          theme: buildMordakteTheme(akte: AkteStil.fuer('strasse')),
          home: RepaintBoundary(
            key: rahmen,
            child: GameView(session: karte, steuerung: false, sichtRand: const SzenenRand()),
          ),
        ),
      );
      for (var n = 0; n < 80; n++) {
        if (n == 20) karte.nurBild = true;
        await t.pump(const Duration(milliseconds: 33));
      }
      await t.runAsync(() async {
        final bild = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.6);
        final png = await bild.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/kulissen').createSync(recursive: true);
        File('build/kulissen/strasse_${i + 1}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 12));
      await karte.dispose();
    });
  }
}
