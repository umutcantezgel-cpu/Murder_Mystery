import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import 'gesicht.dart';

/// Wie schnell der Zug vorbeifährt und wie viele Fenster hell sind.
enum Zugart {
  /// Hält an jedem Fenster kurz an.
  bummel(fenster: [1, 1, 1, 2, 2], blick: 4.2, aehnlich: 4),

  /// Wird vor jedem Fenster nur langsamer.
  eil(fenster: [1, 2, 2, 3, 3], blick: 2.7, aehnlich: 3),

  /// Fährt durch.
  nacht(fenster: [2, 3, 3, 4, 4], blick: 1.9, aehnlich: 2);

  const Zugart({required this.fenster, required this.blick, required this.aehnlich});

  /// Helle Fenster je Vorbeifahrt.
  final List<int> fenster;

  /// So viele Sekunden steht ein Fenster gut im Blick.
  final double blick;

  /// In so vielen Teilen unterscheiden sich die Leute bei der Gegenüberstellung.
  final int aehnlich;
}

enum Frageart {
  /// Das Gesicht aus einem Fenster nachbauen.
  bauen,

  /// Wer saß im Zug?
  erkennen,

  /// Wer saß nicht im Zug?
  fremd,
}

/// Einmal zusehen, wie der Zug vorbeifährt, und dann eine Frage dazu.
class Vorbeifahrt {
  const Vorbeifahrt({required this.art, required this.fenster, required this.gefragt, this.auswahl = const [], this.richtig = -1});
  final Frageart art;
  final List<Gesicht> fenster;

  /// Um welches Fenster es geht, von vorn gezählt.
  final int gefragt;

  /// Wer bei der Gegenüberstellung dasteht, und wer davon gemeint ist.
  final List<Gesicht> auswahl;
  final int richtig;

  Gesicht get ziel => fenster[gefragt];
  int get hoechstens => art == Frageart.bauen ? Gesicht.hoechstens : 4;
}

/// Eine Nacht am Bahnübergang: fünf Vorbeifahrten. Dieselbe [saat], dieselben Leute.
class Fahrt {
  Fahrt(this.zug, this.saat) {
    final w = RngRandom(Rng(saat));
    for (final (i, n) in zug.fenster.indexed) {
      final leute = <Gesicht>[];
      while (leute.length < n) {
        final g = Gesicht.zufall(w);
        // Zwei Leute im selben Zug sollen sich nicht verwechseln lassen.
        if (leute.every((x) => g.treffer(x) < 4)) leute.add(g);
      }
      fahrten.add(i.isEven ? _bauen(w, leute) : _reihe(w, leute));
    }
  }

  final Zugart zug;
  final int saat;
  final List<Vorbeifahrt> fahrten = [];

  /// Punkte je Vorbeifahrt, soweit gespielt.
  final List<int> punkte = [];

  static const jeFahrt = 5;

  /// Drei Bilder und zwei Gegenüberstellungen.
  static final hoechstens = 3 * Gesicht.hoechstens + 2 * 4;

  bool get fertig => punkte.length == fahrten.length;
  Vorbeifahrt get jetzt => fahrten[punkte.length];
  int get summe => punkte.fold(0, (a, b) => a + b);
  int get sterne => sterneFuer(summe);
  static int sterneFuer(int punkte) => [12, 21, 28].where((ab) => punkte >= ab).length;

  /// Ein Zug des Tages ist für alle derselbe.
  static int saatVon(String tag) => tag.codeUnits.fold(17, (h, c) => (h * 31 + c) & 0x3fffffff);

  Vorbeifahrt _bauen(math.Random w, List<Gesicht> leute) => Vorbeifahrt(art: Frageart.bauen, fenster: leute, gefragt: w.nextInt(leute.length));

  Vorbeifahrt _reihe(math.Random w, List<Gesicht> leute) {
    final gefragt = w.nextInt(leute.length);
    if (leute.length > 2) {
      final fremd = _doppel(w, leute[gefragt], leute, 1).single;
      final reihe = [...leute, fremd]..shuffle(w);
      return Vorbeifahrt(art: Frageart.fremd, fenster: leute, gefragt: gefragt, auswahl: reihe, richtig: reihe.indexOf(fremd));
    }
    final reihe = [leute[gefragt], ..._doppel(w, leute[gefragt], leute, 5)]..shuffle(w);
    return Vorbeifahrt(art: Frageart.erkennen, fenster: leute, gefragt: gefragt, auswahl: reihe, richtig: reihe.indexOf(leute[gefragt]));
  }

  /// Leute, die [wer] ähnlich sehen und nicht im Zug saßen, alle untereinander verschieden.
  List<Gesicht> _doppel(math.Random w, Gesicht wer, List<Gesicht> imZug, int anzahl) {
    final aus = <Gesicht>[];
    while (aus.length < anzahl) {
      final g = wer.fast(w, zug.aehnlich);
      if ([...imZug, ...aus].every((x) => g.treffer(x) < Gesicht.hoechstens)) aus.add(g);
    }
    return aus;
  }
}
