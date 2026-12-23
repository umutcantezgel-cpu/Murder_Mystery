import 'package:flutter/foundation.dart' show kIsWeb;

/// Rücksicht auf den Rechner im Browser.
///
/// Dort hebt Flutter keine gezeichneten Ebenen auf: Regt sich irgendwo etwas, wird die ganze
/// Seite neu gemalt, auch hinter einem `RepaintBoundary`. Ein laufender `Ticker` bestellt dabei
/// jedes Bild des Monitors, selbst wenn sich nichts ändert. Darum gilt im Browser: Was stehen
/// kann, steht; was sich regt, taktet sich selbst; was teuer ist, wird ein Bild.
abstract final class Schonung {
  /// Im Browser an. Tests dürfen umschalten.
  static bool an = kIsWeb;

  /// Mehr Bilder in der Sekunde sieht niemand, auch ein Monitor mit 144 Hertz bekommt nicht mehr.
  static const hoechstrate = 60;
}
