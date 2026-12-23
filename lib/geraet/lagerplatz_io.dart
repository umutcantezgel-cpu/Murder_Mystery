import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Ordner für nachgeladene Dateien. Android und iOS nehmen ihn von der Sicherung
/// aus (`MainActivity.kt`, `AppDelegate.swift`): Alles darin lässt sich neu laden.
class Lagerplatz {
  Lagerplatz(this.ordner);

  final Directory ordner;

  static Future<Lagerplatz> oeffnen() async =>
      Lagerplatz(Directory((await const MethodChannel('mordakte/geraet').invokeMethod<String>('lagerplatz'))!));

  String pfad(String name) => '${ordner.path}/$name';

  Future<Set<String>> dateien() async => !await ordner.exists()
      ? {}
      : {
          await for (final f in ordner.list(recursive: true))
            if (f is File) f.path.substring(ordner.path.length + 1),
        };

  /// Erst unter anderem Namen: Bricht das Schreiben ab, bleibt keine halbe Aufnahme.
  Future<void> schreiben(String name, Uint8List bytes) async {
    final halb = File('${pfad(name)}.halb');
    await halb.parent.create(recursive: true);
    await halb.writeAsBytes(bytes);
    await halb.rename(pfad(name));
  }

  Future<void> entfernen(Set<String> namen) async {
    for (final name in namen) {
      final f = File(pfad(name));
      if (await f.exists()) await f.delete();
    }
  }
}

final _netz = HttpClient()
  ..connectionTimeout = const Duration(seconds: 8)
  ..maxConnectionsPerHost = 6;

Future<Uint8List?> ausDemNetz(Uri adresse) async {
  final antwort = await (await _netz.getUrl(adresse)).close().timeout(const Duration(seconds: 20));
  final teile = BytesBuilder(copy: false);
  await for (final teil in antwort.timeout(const Duration(seconds: 20))) {
    teile.add(teil);
  }
  // Überlastet oder gestört ist nicht dasselbe wie „gibt es nicht“: später noch einmal.
  if (antwort.statusCode == 429 || antwort.statusCode >= 500) throw HttpException('${antwort.statusCode}', uri: adresse);
  return antwort.statusCode == 200 ? teile.takeBytes() : null;
}
