import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/stummfilm/abend.dart';
import 'package:mordakte/stummfilm/film_seite.dart';
import 'package:mordakte/stummfilm/noten.dart';
import 'package:mordakte/stummfilm/saal.dart';
import 'package:mordakte/stummfilm/spielwerk.dart';
import 'package:mordakte/stummfilm/vorstellung.dart';

import '../../test/schriften.dart';

/// Die Spielseite in drei Größen: `ABEND=1 SZENE=2 SEK=14 flutter test tool/bild/stummfilm_seite_test.dart`,
/// schreibt nach build/stummfilm/seite_*.png. Mit `ZWEI=1` samt Kurbel, `DREHT=0.7` dreht zu langsam.
void main() {
  final u = Platform.environment, nr = int.parse(u['ABEND'] ?? '1'), szene = int.parse(u['SZENE'] ?? '1') - 1, sek = double.parse(u['SEK'] ?? '12');
  setUpAll(() async {
    await ladeSchriften();
    final symbole = File('${u['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });
  for (final (name, w, h, dpr) in const [('pc', 1280.0, 720.0, 1.0), ('hoch', 390.0, 844.0, 2.0), ('quer', 844.0, 390.0, 2.0)]) {
    testWidgets(name, (t) async {
      t.view
        ..physicalSize = Size(w * dpr, h * dpr)
        ..devicePixelRatio = dpr;
      addTearDown(t.view.reset);
      final blaetter = leseBlaetter(File('content/stummfilm/noten.txt').readAsStringSync()), abend = Abend.lies(nr, File('content/stummfilm/${'$nr'.padLeft(2, '0')}.txt').readAsStringSync());
      final v = Vorstellung(szenen: abend.film, blaetter: blaetter, stufe: Stufe.alle[1], selbst: u['HAND'] == null, stumm: true, erstes: u['HAND'] != null, zuZweit: u['ZWEI'] != null)..nr = szene;
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: const Locale('de'),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: L.localizationsDelegates,
          home: FilmSeite(v: v, worte: Kinoworte.lies(File('content/stummfilm/saal.txt').readAsStringSync()), titel: abend.folge.text, onZu: () {}, ende: (_, _) => const SizedBox()),
        ),
      ));
      Future<void> bild(String was) async {
        final img = await t.runAsync(() => (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: dpr));
        final b = await t.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
        File('build/stummfilm/seite_${name}_$was.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(b!.buffer.asUint8List());
      }

      await t.pump(const Duration(milliseconds: 300));
      await bild('pult');
      v.waehle(0);
      final dreht = u['DREHT'] == null ? 1.0 : double.parse(u['DREHT']!);
      for (var i = 0; i < sek * 30; i++) {
        if (v.kurbel case final k?) k.klemmt ? null : v.drehe(Kurbel.soll * 0.033 * dreht);
        await t.pump(const Duration(milliseconds: 33));
      }
      await bild('spiel');
      if (v.kurbel case final k?) {
        for (var i = 0; i < 1200 && !k.klemmt; i++) {
          v.drehe(Kurbel.soll * 0.033);
          await t.pump(const Duration(milliseconds: 33));
        }
        v.drehe(-0.25);
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
        await bild('klemmt');
      }
      await t.pumpWidget(const SizedBox());
    });
  }
}
