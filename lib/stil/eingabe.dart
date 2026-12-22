import 'package:flutter/foundation.dart';

/// Womit gerade gespielt wird. Tastenhinweise richten sich danach.
abstract final class Eingabe {
  /// Ist mit einer Tastatur zu rechnen? Am Rechner und in dessen Browser; Tablets melden auch
  /// im Browser ihr eigenes System. In Widget-Tests nie (dort gilt Android).
  static bool get tastatur => switch (defaultTargetPlatform) {
        TargetPlatform.windows || TargetPlatform.linux || TargetPlatform.macOS => true,
        _ => false,
      };

  /// `true`, solange die letzte Eingabe vom Controller kam.
  static final ValueNotifier<bool> pad = ValueNotifier(false);
}
