import 'package:flutter/foundation.dart';

import '../geraet/fernseher.dart';

/// Womit gerade gespielt wird. Tastenhinweise richten sich danach.
abstract final class Eingabe {
  /// Ist mit einer Tastatur zu rechnen? Am Rechner und in dessen Browser; Tablets melden auch
  /// im Browser ihr eigenes System. In Widget-Tests nie (dort gilt Android).
  static bool get tastatur => switch (defaultTargetPlatform) {
        TargetPlatform.windows || TargetPlatform.linux || TargetPlatform.macOS => true,
        _ => false,
      };

  /// Spielt niemand mit dem Finger? Dann stehen die Knöpfe oben im Bild statt unter dem Daumen, und der Joystick fehlt.
  static bool get ohneFinger => tastatur || Fernseher.ist;

  /// `true`, solange die letzte Eingabe vom Controller kam.
  static final ValueNotifier<bool> pad = ValueNotifier(false);

  /// Kam sie von der Fernbedienung eines Fernsehers? Die hat nur Kreuz, OK und Zurück, dazu manchmal bunte Tasten in den
  /// Farben des Controllers. Dann ist auch [pad] an.
  static final ValueNotifier<bool> fernbedienung = ValueNotifier(false);
}
