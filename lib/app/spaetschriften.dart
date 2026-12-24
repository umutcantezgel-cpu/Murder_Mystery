import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Schriften, die im Browser erst nach dem ersten Bild kommen: Papiere, klassische Bildschirme und „Klare Schrift“.
///
/// Flutter holt im Browser vor dem ersten Bild jede Schrift aus der `pubspec.yaml`. Diese hier braucht die Startseite
/// nicht. `tool/webstart.py` streicht sie nach dem Bau aus der Liste, dafür lädt sie [laden]. App und PC-Fassung haben
/// alle Schriften von Anfang an.
abstract final class Spaetschriften {
  /// Familie und Dateien wie in der `pubspec.yaml`; ein Test vergleicht beides.
  static const dateien = {
    'SpecialElite': ['assets/fonts/SpecialElite-Regular.ttf'],
    'Lora': ['assets/fonts/Lora-Variabel.ttf', 'assets/fonts/Lora-Kursiv-Variabel.ttf'],
    'CourierPrime': ['assets/fonts/CourierPrime-Regular.ttf'],
    'Caveat': ['assets/fonts/Caveat-Variabel.ttf'],
    'Inter': ['assets/fonts/Inter-Regular.ttf', 'assets/fonts/Inter-SemiBold.ttf', 'assets/fonts/Inter-Bold.ttf'],
  };

  static Future<void>? _laeuft;

  /// Holt die Schriften, einmal je Sitzung. Fehlt eine, steht der Text in der Ersatzschrift.
  static Future<void> laden() => _laeuft ??= !kIsWeb || kDebugMode ? Future.value() : Future.wait([for (final e in dateien.entries) _familie(e.key, e.value)]);

  static Future<void> _familie(String name, List<String> pfade) async {
    try {
      final lader = FontLoader(name);
      for (final p in pfade) {
        lader.addFont(rootBundle.load(p));
      }
      await lader.load();
    } catch (e) {
      debugPrint('Schrift $name fehlt: $e');
    }
  }
}
