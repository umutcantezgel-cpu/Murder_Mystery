import 'package:flutter/foundation.dart';

/// Womit gerade gespielt wird. Tastenhinweise richten sich danach.
abstract final class Eingabe {
  /// `true`, solange die letzte Eingabe vom Controller kam.
  static final ValueNotifier<bool> pad = ValueNotifier(false);
}
