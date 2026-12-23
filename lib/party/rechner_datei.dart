import 'dart:io';

import 'package:flutter/foundation.dart';

/// Dateien am Rechner (Windows, Linux, macOS): Sie landen ohne Rückfrage im
/// Ordner „Downloads“ und öffnen sich gleich im Programm des Systems, das PDFs
/// oder Bilder zeigt. Von dort lassen sie sich drucken.

/// Läuft die App am Rechner und nicht in einem Test?
bool get amRechner => (Platform.isWindows || Platform.isLinux || Platform.isMacOS) && !Platform.environment.containsKey('FLUTTER_TEST');

/// Der Download-Ordner; auf Linux nennt ihn `user-dirs.dirs` (deutsch etwa „Downloads“).
Directory? _downloads() {
  final e = Platform.environment;
  final heim = Platform.isWindows ? e['USERPROFILE'] : e['HOME'];
  if (heim == null || heim.isEmpty) return null;
  if (Platform.isLinux) {
    final datei = File('${e['XDG_CONFIG_HOME'] ?? '$heim/.config'}/user-dirs.dirs');
    if (datei.existsSync()) {
      final treffer = RegExp(r'^XDG_DOWNLOAD_DIR="(.+)"$', multiLine: true).firstMatch(datei.readAsStringSync());
      final pfad = treffer?.group(1)?.replaceFirst(r'$HOME', heim);
      if (pfad != null && Directory(pfad).existsSync()) return Directory(pfad);
    }
  }
  final d = Directory([heim, 'Downloads'].join(Platform.pathSeparator));
  return d.existsSync() ? d : Directory(heim);
}

/// Schreibt [bytes] unter [name] nach „Downloads“ und öffnet die Datei. Gibt es
/// den Namen schon, bekommt die neue eine Nummer; nichts wird überschrieben.
/// Mit [oeffnen] `false` bleibt das Spiel im Vordergrund (siehe [dateiOeffnen]).
/// Liefert den Pfad oder `null`, wenn das Schreiben scheitert.
Future<String?> dateiAblegen(String name, Uint8List bytes, {bool oeffnen = true}) async {
  try {
    final ordner = _downloads();
    if (ordner == null) return null;
    final punkt = name.lastIndexOf('.');
    final stamm = punkt > 0 ? name.substring(0, punkt) : name, endung = punkt > 0 ? name.substring(punkt) : '';
    var datei = File('${ordner.path}${Platform.pathSeparator}$name');
    for (var i = 2; datei.existsSync(); i++) {
      datei = File('${ordner.path}${Platform.pathSeparator}$stamm ($i)$endung');
    }
    await datei.writeAsBytes(bytes, flush: true);
    if (oeffnen) await dateiOeffnen(datei.path);
    return datei.path;
  } catch (e) {
    debugPrint('DATEI ablegen fehler $e');
    return null;
  }
}

/// Zeigt eine abgelegte Datei im Programm des Systems.
Future<void> dateiOeffnen(String pfad) async {
  try {
    final (befehl, werte) = Platform.isWindows
        ? ('explorer.exe', [pfad])
        : Platform.isMacOS
            ? ('open', [pfad])
            : ('xdg-open', [pfad]);
    await Process.start(befehl, werte, mode: ProcessStartMode.detached);
  } catch (e) {
    // Ohne passendes Programm liegt die Datei trotzdem im Ordner.
    debugPrint('DATEI oeffnen fehler $e');
  }
}
