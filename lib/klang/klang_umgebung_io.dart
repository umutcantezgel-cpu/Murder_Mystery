import 'dart:io';
import 'dart:typed_data';

/// Läuft der Code unter `flutter test`? Dann bleibt der Ton aus.
bool get laeuftImTest => Platform.environment.containsKey('FLUTTER_TEST');

/// Liest eine nachgeladene Datei.
Future<Uint8List> dateiLesen(String pfad) => File(pfad).readAsBytes();
