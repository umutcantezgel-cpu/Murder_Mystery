// Nimmt Szenen des Spiels Bild für Bild auf, 1920 × 1080 mit 30 Bildern je Sekunde, für den Steam-Trailer.
// Aufruf: SPRACHE=en SZENE=01_ravensmoor,02_verhoer flutter test tool/steam/trailer/aufnahme.dart   (alle zusammen: tool/steam/trailer/bauen.mjs)
// PROBE=1 speichert statt des Films nur jedes PROBETAKT-te Bild (Vorgabe 45), OHNE_TEXT=1 lässt die Zeilen weg.
// Die Uhr des Spiels läuft dabei im Takt der Bilder, darum ruckelt auch auf langsamen Rechnern nichts.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../bild/store_werkbank.dart';
import 'einblendung.dart';
import 'kapitelanfaenge.dart';
import 'partyspiele.dart';
import 'spielszenen.dart';
import 'szenen.dart';

const _bild = Size(1920, 1080), _rate = 30;

/// So viele Bilder läuft jede Szene länger, damit der Schnitt überblenden kann.
const _ueberhang = 12;

final _held = FileImage(File('steam/bilder/library_hero_3840x1240.png'));

void main() {
  final umgebung = Platform.environment;
  final namen = (umgebung['SZENE'] ?? '').split(',');
  final sprache = umgebung['SPRACHE'] ?? 'de';
  final probe = umgebung['PROBE'] == '1';
  final probeTakt = int.parse(umgebung['PROBETAKT'] ?? '45');
  // Für die Schleifen der Shopseite: Steam empfiehlt Bilder ohne Text.
  final ohneText = umgebung['OHNE_TEXT'] == '1';
  final ziel = umgebung['ZIEL'] ?? 'build/trailer';

  setUpAll(() => werkbankEinrichten(sprache));

  for (final name in namen) {
    final szene = szenen[name] ?? spielszenen[name] ?? partyspiele[name] ?? kapitelanfaenge[name];
    testWidgets('Aufnahme $name', timeout: const Timeout(Duration(minutes: 20)), (t) async {
      if (szene == null) fail('SZENE fehlt oder ist unbekannt: ${[...szenen.keys, ...spielszenen.keys, ...partyspiele.keys, ...kapitelanfaenge.keys].join(', ')}');
      // Wie das Windows-Programm: vergrößerte Oberfläche, Tasten statt Joystick.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      // Vor der Aufnahme negativ: Dann steht noch keine Zeile im Bild.
      final zeit = ValueNotifier<double>(-1);
      final w = Werkbank(t, sprache, groesse: _bild / szene.faktor, faktor: szene.faktor,
          huelle: (kind) => Einblendung(zeit: zeit, zeilen: ohneText || szene.tun == null ? const [] : szene.zeilen, sprache: sprache, akte: szene.akte, fahrt: szene.fahrt, child: kind));
      Ablauf? jeBild;
      if (szene.tun case final tun?) {
        jeBild = await tun(w);
      } else {
        await w.zeige(Schlussbild(zeit: zeit, held: _held, sprache: sprache, unter: szene.zeilen.firstOrNull));
        await t.runAsync(() => precacheImage(_held, w.rahmen.currentContext!));
      }

      Directory(ziel).createSync(recursive: true);
      final bilder = (szene.dauer * _rate).round() + _ueberhang;
      final uhr = Stopwatch()..start();
      Process? film;
      if (!probe) {
        film = await t.runAsync(() => Process.start('ffmpeg', [
              ...['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', '1920x1080', '-r', '$_rate', '-i', '-'],
              ...['-c:v', 'libx264', '-preset', 'veryfast', '-crf', '12', '-pix_fmt', 'yuv420p', '$ziel/${szene.name}.mp4'],
            ]));
        unawaited(film!.stderr.drain<void>());
      }
      for (var i = 0; i < bilder; i++) {
        final jetzt = i / _rate;
        await jeBild?.call(jetzt);
        zeit.value = jetzt;
        await t.pump(const Duration(microseconds: 1000000 ~/ _rate));
        // Nur jedes Bild der Probe, das man ansehen will.
        if (probe && i % probeTakt != 0) continue;
        await t.runAsync(() async {
          final b = await w.foto();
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
      await w.fertig(name);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
