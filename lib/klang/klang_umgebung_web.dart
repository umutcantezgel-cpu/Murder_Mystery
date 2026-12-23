import 'dart:typed_data';

/// Im Browser gibt es keine Testumgebung von `flutter test`.
bool get laeuftImTest => false;

/// Im Browser steckt alles in der App, nachgeladen wird dort nichts.
Future<Uint8List> dateiLesen(String pfad) => throw UnsupportedError(pfad);
