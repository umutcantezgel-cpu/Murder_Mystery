import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// Läuft die App auf einem Fernseher (Android TV, Google TV)? Dort gibt es keine Berührung, nur Fernbedienung oder
/// Controller, und das Bild steht weit weg.
abstract final class Fernseher {
  static const _kanal = MethodChannel('mordakte/geraet');

  /// Steht vor dem ersten Bild fest. Zum Ausprobieren ohne Fernseher: `--dart-define=MORDAKTE_FERNSEHER=true`.
  static bool ist = const bool.fromEnvironment('MORDAKTE_FERNSEHER');

  /// So hoch ist das Bild am Fernseher in Einheiten, egal wie viele Pixel er hat (Android meldet 960 × 540).
  static const hoehe = 720.0;

  /// Manche Fernseher schneiden den Rand ab. So viel bleibt frei von Schrift und Knöpfen, der Hintergrund geht durch.
  static const rand = EdgeInsets.symmetric(horizontal: 32, vertical: 18);

  static Future<void> starten() async {
    if (ist || kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      ist = await _kanal.invokeMethod<bool>('fernseher') ?? false;
    } catch (e) {
      debugPrint('FERNSEHER frage fehler $e');
    }
  }
}
