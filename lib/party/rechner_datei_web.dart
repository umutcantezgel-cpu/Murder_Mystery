import 'dart:typed_data';

/// Im Browser gibt es keinen Ordner des Rechners (siehe `rechner_datei.dart`).
bool get amRechner => false;

Future<String?> dateiAblegen(String name, Uint8List bytes, {bool oeffnen = true}) async => null;

Future<void> dateiOeffnen(String pfad) async {}
