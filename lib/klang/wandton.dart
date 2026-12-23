import 'dart:math' as math;

import 'klang.dart';

/// Die Wand mit den roten Fäden klingt wie ein Instrument: Jede Karte hat ihren Ton, ein Faden
/// summt höher, je weiter man zieht, und was zusammengehört, spielt ein Stück der Melodie aus
/// „Die andere Hälfte“ weiter. Mit dem letzten Faden eines Kapitels kommt sie an.
///
/// Verraten wird nichts: Der Ton einer Karte hängt nur an ihrem Platz, und ob ein Faden hält,
/// hört man erst, wenn er gespannt ist.
abstract final class Wandton {
  static Klang get _k => Klang.instanz;

  /// d-Moll ohne die sechste Stufe: Darin stört kein Ton den anderen.
  static const _leiter = [62, 65, 67, 69, 72, 74, 77, 79, 81];

  /// Teile der Melodie, je Ton: Viertel nach dem Beginn und MIDI-Nummer. Der letzte endet in Dur.
  static const _teile = [
    [(0.0, 62), (0.5, 65), (1.0, 73)],
    [(0.0, 62), (0.5, 65), (1.0, 69), (2.5, 68)],
    [(0.0, 65), (0.5, 69), (1.0, 72), (2.0, 74)],
    [(0.0, 62), (0.5, 65), (1.0, 74), (2.0, 70), (2.5, 69)],
    [(0.0, 64), (0.5, 67), (1.0, 73), (2.0, 74), (2.03, 66), (2.06, 69), (2.5, 78)],
  ];

  static void _ton(int midi, {double laut = 0.6, double lage = 0, int nachMs = 0}) =>
      _k.taste(midi + _k.tonart, art: 'faden', laut: laut, lage: lage, nach: Duration(milliseconds: nachMs));

  static int note(int nummer) => _leiter[(nummer * 4) % _leiter.length];

  /// Neue Zettel hängen an der Wand, höchstens drei sind zu hören.
  static void haengt(int neue) {
    for (var i = 0; i < math.min(neue, 3); i++) {
      _k.spiele('zettel', laut: 0.7 - 0.15 * i, lage: const [0.0, -0.35, 0.4][i], nach: Duration(milliseconds: 60 + 210 * i));
    }
  }

  /// Ein Faden geht von einer Karte aus.
  static void beginnt(int nummer, {double lage = 0}) {
    _k.spiele('faden_ab', laut: 0.8, lage: lage);
    _ton(note(nummer), laut: 0.4, lage: lage, nachMs: 70);
  }

  static double? _zug;

  /// Der Faden am Finger, [laenge] in Bildschirmbreiten. Zieht man ihn weiter, summt er höher.
  static void gezogen(double laenge) {
    final x = (laenge.clamp(0.0, 1.0) * 60).round() / 60;
    if (x == _zug) return;
    _zug = x;
    _k.dauertoene({'quelle_faden': (laut: 0.25 + 0.55 * x, tonhoehe: math.pow(2, (_k.tonart + 12 * x) / 12).toDouble())});
  }

  /// Der Finger liegt über einer Karte.
  static void ueber(int nummer, {double lage = 0}) => _ton(note(nummer), laut: 0.5, lage: lage);

  /// Der Faden hat kein Ende gefunden oder hält nicht.
  static void reisst({double lage = 0}) {
    still();
    _k.spiele('faden_reisst', laut: 0.75, lage: lage);
  }

  /// Zwei gehören zusammen, aber es fehlt noch eine Karte: zwei Töne, und der dritte bleibt aus.
  static void offen({double lage = 0}) {
    still();
    _k.spiele('nadelstich', lage: lage);
    _ton(69, laut: 0.55, lage: lage - 0.2, nachMs: 110);
    _ton(73, laut: 0.55, lage: lage + 0.2, nachMs: 420);
  }

  /// Was zum [geloest]ten von [gesamt] Fäden erklingt.
  static List<(double, int)> melodie(int geloest, int gesamt) => _teile[math.max(0, _teile.length - 1 - math.max(0, gesamt - geloest))];

  /// Es passt. [geloest] zählt diesen Faden mit, [gesamt] sind alle des Kapitels.
  static void haelt(int geloest, int gesamt, {double von = 0, double bis = 0}) {
    still();
    _k.spiele('nadelstich', lage: bis);
    final teil = melodie(geloest, gesamt);
    final weit = math.max(teil.last.$1, 0.5);
    for (final (schlag, midi) in teil) {
      _ton(midi, laut: 0.7, lage: von + (bis - von) * schlag / weit, nachMs: 120 + (schlag * 430).round());
    }
  }

  /// Die Wand ist zu.
  static void still() {
    if (_zug == null) return;
    _zug = null;
    _k.dauertoene();
  }
}
