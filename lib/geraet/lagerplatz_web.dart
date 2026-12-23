import 'dart:typed_data';

/// Im Browser liegen alle Stimmen in der Web-Fassung selbst.
class Lagerplatz {
  static Future<Lagerplatz> oeffnen() => throw UnsupportedError('Lagerplatz');

  String pfad(String name) => throw UnsupportedError('Lagerplatz');
  Future<Set<String>> dateien() => throw UnsupportedError('Lagerplatz');
  Future<void> schreiben(String name, Uint8List bytes) => throw UnsupportedError('Lagerplatz');
  Future<void> entfernen(Set<String> namen) => throw UnsupportedError('Lagerplatz');
}

Future<Uint8List?> ausDemNetz(Uri adresse) => throw UnsupportedError('Lagerplatz');
