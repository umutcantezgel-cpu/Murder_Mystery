// Backt Musik und Atmosphären nach assets/klang/musik/ und die Geräusche nach
// assets/klang/ (Repo-Wurzel) als OGG Vorbis.
// Aufruf (Repo-Wurzel): dart run packages/mordakte_klang/bin/backen.dart [Name …] [--wav=<Ordner>]
// Ohne Namen entsteht alles, mit „geraeusche“ alle Geräusche, mit „quellen“ alle Klänge mit Ort, mit „ferne“ alle fernen Laute, mit „szenen“ alle Geräusche der vorgelesenen Szenen. Zum Packen braucht es ffmpeg mit libvorbis;
// --wav legt stattdessen unverpackte WAV-Dateien zum Prüfen ab.
import 'dart:io';

import 'package:mordakte_klang/mordakte_klang.dart';
import 'package:mordakte_klang/musik.dart';

Future<void> main(List<String> args) async {
  final wav = args.where((a) => a.startsWith('--wav=')).map((a) => a.substring(6)).firstOrNull;
  final namen = args.where((a) => !a.startsWith('--')).toList();
  var wurzel = Directory.current;
  while (!File('${wurzel.path}/pubspec.yaml').existsSync() || !Directory('${wurzel.path}/content').existsSync()) {
    final oben = wurzel.parent;
    if (oben.path == wurzel.path) {
      stderr.writeln('Repo-Wurzel nicht gefunden.');
      exit(2);
    }
    wurzel = oben;
  }
  final ziel = Directory(wav ?? '${wurzel.path}/assets/klang/musik')..createSync(recursive: true);

  /// Schreibt [b] als OGG (Güte [q], auf Wunsch in Mono) oder mit --wav als WAV.
  Future<void> schreibe(String name, Bus b, double q, {bool mono = false}) async {
    final roh = File('${ziel.path}/$name.wav')..writeAsBytesSync(wavStereo16(b));
    stdout.writeln('  $name: ${(b.n / musikRate).toStringAsFixed(2)} s, ${b.lautheit().toStringAsFixed(1)} LUFS, Spitze ${b.spitze.toStringAsFixed(2)}');
    if (wav != null) return;
    final r = await Process.run('ffmpeg', ['-v', 'error', '-y', '-i', roh.path, '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', if (mono) ...['-ac', '1'], '-c:a', 'libvorbis', '-q:a', '$q', '${ziel.path}/../${musikDatei(name)}']);
    roh.deleteSync();
    if (r.exitCode != 0) {
      stderr.writeln(r.stderr);
      exit(1);
    }
  }

  final filme = wav == null ? const <String>{} : filmKatalog.keys.where(namen.contains).toSet();
  for (final e in {...musikKatalog, ...stichKatalog, for (final f in filme) f: filmKatalog[f]!}.entries) {
    if (namen.isNotEmpty && !namen.contains(e.key)) continue;
    final uhr = Stopwatch()..start();
    stdout.writeln(e.key);
    final spuren = e.value().mischen(ziel: stichKatalog.containsKey(e.key) ? -18 : -20, melde: stdout.writeln);
    for (final s in spuren.entries) {
      final name = stichKatalog.containsKey(e.key) ? e.key : 'musik_${e.key}${s.key == 'basis' ? '' : '_${s.key}'}';
      // Was auf Handys mitkommt, ist sparsamer gepackt: Ein Paket für Google Play darf nur 200 MB haben.
      final gross = musikNurGross.contains(e.key);
      final geholt = wirdNachgeladen(name);
      await schreibe(name, s.value, s.key == 'basis' ? (gross || stichKatalog.containsKey(e.key) ? 3 : geholt ? 2 : 1.5) : (gross ? 2 : 1));
    }
    stdout.writeln('  ${uhr.elapsed.inSeconds} s');
  }
  for (final e in stereoAtmosphaeren.entries) {
    if (namen.isNotEmpty && !namen.contains(e.key)) continue;
    await schreibe(e.key, e.value(), 1);
  }
  for (final e in klangQuellen.entries) {
    if (namen.isNotEmpty && !namen.contains(e.key) && !namen.contains('quellen')) continue;
    await schreibe(e.key, e.value(), 2, mono: true);
  }
  for (final name in szenenNamen) {
    if (namen.isNotEmpty && !namen.contains(name) && !namen.contains('szenen')) continue;
    await schreibe(name, szenenKlang(name), 2, mono: true);
  }
  // Nur für die Werkstatt: Daraus mischt `peil.py` die Sendungen im Peilwagen.
  for (final name in wav == null ? const <String>[] : funkNamen) {
    if (namen.contains(name) || namen.contains('funk')) await schreibe(name, funkKlang(name), 2, mono: true);
  }
  for (final e in fernNamen.entries) {
    if (namen.isNotEmpty && !namen.contains(e.key) && !namen.contains('ferne')) continue;
    for (var v = 1; v <= e.value; v++) {
      await schreibe('fern_${e.key}$v', fernerLaut(e.key, v), 1, mono: true);
    }
  }
  // Die Geräusche liegen eine Ebene höher, in assets/klang/.
  for (final e in geraeuschNamen.entries) {
    if (namen.isNotEmpty && !namen.contains(e.key) && !namen.contains('geraeusche')) continue;
    final dateien = geraeuschDateien(e.key);
    for (var v = 1; v <= dateien.length; v++) {
      await schreibe(wav == null ? '../${dateien[v - 1]}' : dateien[v - 1], geraeusch(e.key, v), 4);
    }
  }
}
