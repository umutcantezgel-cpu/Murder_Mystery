// Nimmt Szenen des Spiels Bild für Bild auf, 1920 × 1080 mit 30 Bildern je Sekunde, für den Steam-Trailer.
// Aufruf: SZENE=01_ravensmoor,02_gespraech flutter test tool/steam/trailer/aufnahme.dart   (alle zusammen: tool/steam/trailer/bauen.mjs)
// Die Uhr des Spiels läuft dabei im Takt der Bilder, darum ruckelt auch auf langsamen Rechnern nichts.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/abend_halter.dart';
import 'package:mordakte/abend/online/online_halter.dart';
import 'package:mordakte/app/anzeige_skala.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/party_seite.dart';
import 'package:mordakte/party/skript.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'einblendung.dart';
import 'szenen.dart';

const breite = 1920, hoehe = 1080, rate = 30;

/// So viele Bilder läuft jede Szene länger, damit der Schnitt überblenden kann.
const ueberhang = 12;
const bild = Duration(microseconds: 1000000 ~/ rate);

final _flaeche = GlobalKey();
final _held = FileImage(File('steam/bilder/library_hero_3840x1240.png'));

Future<void> _schriften() async {
  Future<void> lade(String familie, List<String> dateien) async {
    final l = FontLoader(familie);
    for (final d in dateien) {
      l.addFont(File(d).readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await l.load();
  }

  const f = 'assets/fonts';
  await lade('SpecialElite', ['$f/SpecialElite-Regular.ttf']);
  await lade('Playfair', ['$f/PlayfairDisplay-Variabel.ttf']);
  await lade('Lora', ['$f/Lora-Variabel.ttf', '$f/Lora-Kursiv-Variabel.ttf']);
  await lade('CourierPrime', ['$f/CourierPrime-Regular.ttf']);
  await lade('Caveat', ['$f/Caveat-Variabel.ttf']);
  await lade('Inter', ['$f/Inter-Regular.ttf', '$f/Inter-SemiBold.ttf', '$f/Inter-Bold.ttf']);
  await lade('MaterialIcons', ['.werkzeug/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

/// Das Spiel an der Stelle, die die Szene braucht.
Widget _spiel(Szene s, AppState app, ValueNotifier<double> zeit) {
  if (s.schluss) return Schlussbild(zeit: zeit, held: _held);
  if (s.ort case final ort?) return MordakteApp(app: app, initialLocation: ort);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppState>.value(value: app),
      ChangeNotifierProvider<MetaStore>.value(value: app.meta),
      ChangeNotifierProvider(create: (_) => AbendHalter()),
      ChangeNotifierProvider(create: (_) => OnlineHalter()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildMordakteTheme(),
      locale: const Locale(sprache),
      supportedLocales: L.supportedLocales,
      localizationsDelegates: const [L.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      builder: (context, kind) => AnzeigeSkala(child: Tastatur(zurueck: () async => true, child: kind!)),
      home: PartySeite(dev: PartyDev.ausUrl(s.abend!)),
    ),
  );
}

void main() {
  final namen = (Platform.environment['SZENE'] ?? '').split(',');
  final probe = Platform.environment['PROBE'] == '1';
  final probeTakt = int.parse(Platform.environment['PROBETAKT'] ?? '45');
  // Für die Schleifen der Shopseite: Steam empfiehlt Bilder ohne Text.
  final ohneText = Platform.environment['OHNE_TEXT'] == '1';
  final ziel = Platform.environment['ZIEL'] ?? 'build/trailer';

  for (final name in namen) {
    final szene = szenen[name];
    testWidgets('Aufnahme $name', timeout: const Timeout(Duration(minutes: 20)), (t) async {
      if (szene == null) fail('SZENE fehlt oder ist unbekannt: ${szenen.keys.join(', ')}');
      // Wie das Windows-Programm: vergrößerte Oberfläche, Tasten statt Joystick.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      t.view.physicalSize = const Size(breite + 0.0, hoehe + 0.0);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      final app = AppState(meta: MetaStore.memory()..name = sprache == 'en' ? 'Detective' : 'Ermittlerin', scenarios: const {});
      // Vor der Aufnahme negativ: Dann steht noch keine Zeile im Bild.
      final zeit = ValueNotifier<double>(-1);
      await t.runAsync(() async {
        await _schriften();
        await AktenKatalog.laden();
        await ladeKartenKatalog();
        await t.pumpWidget(RepaintBoundary(
          key: _flaeche,
          child: Einblendung(zeit: zeit, zeilen: ohneText ? const [] : szene.zeilen, fahrt: szene.fahrt, child: _spiel(szene, app, zeit)),
        ));
        if (szene.schluss) {
          await precacheImage(_held, _flaeche.currentContext!);
        }
      });

      final regie = Regie(t);
      // Vorlauf: laden und bis zur Stelle spielen, ohne aufzunehmen.
      Future<void> laufe(double sekunden, {double schritt = 1 / 15}) async {
        for (var z = 0.0; z < sekunden; z += schritt) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
          await t.pump(Duration(microseconds: (schritt * 1e6).round()));
        }
      }

      await laufe(szene.vorlauf);
      for (final v in szene.vorher) {
        await v(regie);
        await laufe(1.2);
      }

      Directory(ziel).createSync(recursive: true);
      final bilder = (szene.dauer * rate).round() + ueberhang;
      final uhr = Stopwatch()..start();
      Process? film;
      if (!probe) {
        film = await t.runAsync(() => Process.start('ffmpeg', [
              ...['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', '${breite}x$hoehe', '-r', '$rate', '-i', '-'],
              ...['-c:v', 'libx264', '-preset', 'veryfast', '-crf', '12', '-pix_fmt', 'yuv420p', '$ziel/${szene.name}.mp4'],
            ]));
        unawaited(film!.stderr.drain<void>());
      }
      final offen = [...szene.ablauf]..sort((a, b) => a.$1.compareTo(b.$1));
      for (var i = 0; i < bilder; i++) {
        final jetzt = i / rate;
        while (offen.isNotEmpty && offen.first.$1 <= jetzt) {
          await offen.removeAt(0).$2(regie);
        }
        zeit.value = jetzt;
        await t.pump(bild);
        // Nur jedes Bild der Probe, das man ansehen will.
        if (probe && i % probeTakt != 0) continue;
        await t.runAsync(() async {
          final b = await (_flaeche.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final daten = await b.toByteData(format: probe ? ui.ImageByteFormat.png : ui.ImageByteFormat.rawRgba);
          b.dispose();
          final bytes = daten!.buffer.asUint8List();
          if (probe) {
            File('$ziel/${szene.name}_${jetzt.toStringAsFixed(1)}.png').writeAsBytesSync(bytes);
          } else {
            film!.stdin.add(bytes);
            await film.stdin.flush();
          }
        });
      }
      if (film case final f?) {
        await t.runAsync(() async {
          await f.stdin.close();
          if (await f.exitCode != 0) fail('ffmpeg ist gescheitert');
        });
      }
      debugPrint('SZENE ${szene.name}: $bilder Bilder in ${uhr.elapsed.inSeconds} s');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
