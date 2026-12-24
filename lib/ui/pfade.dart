import 'dart:ui';

/// [Path.combine], das auch im Browser stimmt.
///
/// Das Ergebnis ist für die Füllregel `evenOdd` gebaut. Im Browser (CanvasKit)
/// bekommt es aber die Regel des ersten Pfads, und dann sind Löcher gefüllt: Ein
/// Kopftuch verdeckt das Gesicht, Regen fällt ins Zimmer. Darum immer diese
/// Funktion nehmen; `test/stil/pfade_test.dart` achtet darauf.
Path verschneide(PathOperation art, Path a, Path b) => Path.combine(art, a, b)..fillType = PathFillType.evenOdd;

/// Derselbe Umriss wie [p], nur noch aus seinen Ecken. [p] darf nur gerade Strecken haben.
///
/// Der Browser wirft nach jedem Bild weg, was er zu einem Pfad ausgerechnet hat: Ein
/// verschnittener Pfad wird beim nächsten Zeichnen ganz von vorn verschnitten, auch wenn er
/// seit Minuten derselbe ist. Was in jedem Bild gebraucht wird, darum einmal hier durchschicken.
Path nurEcken(Path p) {
  final neu = Path()..fillType = p.fillType;
  for (final m in p.computeMetrics()) {
    Offset stelle(double s) => m.getTangentForOffset(s)!.position;
    final ecken = [stelle(0)];
    for (var von = 0.0; von < m.length;) {
      final a = ecken.last;
      // Gerade ist, was so lang ist wie der Weg.
      bool gerade(double bis) => bis - von - (stelle(bis) - a).distance < 0.01;
      var sicher = von, zu = m.length;
      if (gerade(zu)) break;
      while (zu - sicher > 0.01) {
        final mitte = (sicher + zu) / 2;
        gerade(mitte) ? sicher = mitte : zu = mitte;
      }
      von = zu;
      ecken.add(stelle(von));
    }
    neu.addPolygon(ecken, true);
  }
  return neu;
}
