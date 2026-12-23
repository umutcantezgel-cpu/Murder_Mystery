/// Deterministischer Zufall (LCG, 32 Bit) für Rauschen und Streuung: Gleicher
/// Samen, gleicher Klang, auf jedem Rechner.
class KlangZufall {
  KlangZufall(int samen) : _s = samen & 0xffffffff;
  int _s;

  /// Gleichverteilt in [0, 1).
  double naechste() {
    _s = (_s * 1664525 + 1013904223) & 0xffffffff;
    return _s / 4294967296.0;
  }

  /// Weißes Rauschen in [-1, 1).
  double rauschen() => naechste() * 2 - 1;
}
