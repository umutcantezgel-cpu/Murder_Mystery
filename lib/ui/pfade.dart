import 'dart:ui';

/// [Path.combine], das auch im Browser stimmt.
///
/// Das Ergebnis ist für die Füllregel `evenOdd` gebaut. Im Browser (CanvasKit)
/// bekommt es aber die Regel des ersten Pfads, und dann sind Löcher gefüllt: Ein
/// Kopftuch verdeckt das Gesicht, Regen fällt ins Zimmer. Darum immer diese
/// Funktion nehmen; `test/stil/pfade_test.dart` achtet darauf.
Path verschneide(PathOperation art, Path a, Path b) => Path.combine(art, a, b)..fillType = PathFillType.evenOdd;
