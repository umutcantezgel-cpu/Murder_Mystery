import 'grund.dart';
import 'instrumente.dart' show barklavier;
import 'pult.dart';
import '../zufall.dart';

/// Rubys Lied „Frag mich nicht“, wie es das Klavier im Salonwagen spielt: Es
/// ist schwarz, ein wenig verstimmt, und jeder im Zug kennt es nach einem
/// Abend auswendig. Dieselben sieben Töne spielt der Spieler im Rätsel nach.
///
/// [hell] ist der Abend, an dem der Hut fliegt. Sonst liegt alles zwei Oktaven
/// tiefer und geht im Schritt: So spielt sie seit jener Nacht.

/// Melodie: Schlag, Dauer, Ton. „Frag mich nicht, woher ich komme. Frag mich,
/// wo ich morgen sing.“ Der vierte Ton hängt jedes Mal über den Taktstrich.
const _melodie = [
  (0.0, 1.0, 65), (1.0, 1.0, 69), (2.0, 1.0, 72), (3.0, 2.0, 74), (5.0, 1.0, 72), (6.0, 1.0, 69), (7.0, 1.0, 65), //
  (8.0, 1.0, 67), (9.0, 1.0, 70), (10.0, 1.0, 74), (11.0, 2.0, 76), (13.0, 1.0, 74), (14.0, 1.0, 70), (15.0, 1.0, 67),
  (16.0, 1.0, 69), (17.0, 1.0, 72), (18.0, 1.0, 77), (19.0, 2.0, 79), (21.0, 1.0, 77), (22.0, 1.0, 74), (23.0, 1.0, 72),
  (24.0, 1.0, 70), (25.0, 1.0, 69), (26.0, 1.0, 67), (27.0, 1.0, 64), (28.0, 3.0, 65),
];

/// Je Takt: Bass auf eins, Bass auf drei, Akkord auf zwei und vier.
const _links = [
  (41, 36, [57, 60, 65]), (38, 45, [57, 60, 65]), (43, 38, [58, 62, 67]), (36, 43, [58, 60, 64]), //
  (41, 45, [57, 60, 65]), (38, 42, [57, 60, 66]), (43, 36, [58, 62, 65]), (41, 36, [57, 60, 65]),
];

/// Je Takt, wenn sie nur noch die linke Hälfte der Tasten benutzt.
const _tief = [(29, 36), (26, 33), (31, 38), (24, 31), (33, 40), (26, 33), (31, 24), (29, 36)];

/// Takte des Liedes.
const rubyTakte = 8;

/// Schreibt das Lied ab Sekunde [ab] in [b]: von Schlag [von] bis [bis].
void rubyspiel(Bus b, KlangZufall z, {required bool hell, required double tempo, double ab = 0, double von = 0, double bis = 32, double g = 1, double hart = 0.6}) {
  final schlag = 60 / tempo;
  // Swing: Die zweite Achtel kommt spät.
  double zeit(double s) {
    final ganz = s.floorToDouble(), rest = s - ganz;
    return ab + (ganz - von + (rest < 0.5 ? rest * 1.3 : 0.65 + (rest - 0.5) * 0.7)) * schlag;
  }

  void ton(double s, double dauer, int midi, double v) {
    if (s < von || s >= bis) return;
    final t = zeit(s) + 0.006 * z.naechste() + (hell ? 0 : 0.012 * z.naechste());
    // Verstimmt: Zwei Saiten eines Tons sind sich nicht einig.
    for (final (cent, anteil) in const [(-5.0, 0.6), (7.0, 0.42)]) {
      b.mische(barklavier(frequenz(midi + cent / 100), dauer * schlag * (hell ? 0.85 : 1.15), v, z), (t * musikRate).round(), g: g * anteil, lage: ((midi - 56) / 60).clamp(-0.35, 0.35).toDouble());
    }
  }

  if (!hell) {
    for (final (s, d, m) in _melodie) {
      ton(s, d, m - 24, hart * (d > 1 ? 1.05 : 0.9));
      // In der zweiten Hälfte legt sie die Oktave darunter.
      if (s >= 16) ton(s, d, m - 36, hart * 0.55);
    }
    for (final (t, (grund, quinte)) in _tief.indexed) {
      ton(t * 4.0, 3.6, grund, hart * 0.8);
      ton(t * 4.0 + 2, 1.8, quinte, hart * 0.5);
    }
    return;
  }
  for (final (s, d, m) in _melodie) {
    ton(s, d * 0.9, m + 12, hart);
    ton(s, d * 0.9, m, hart * 0.7);
    // Das Feuerwerk: Sie rennt zwischen den Tönen die Leiter hinauf.
    if (d == 1 && s % 4 != 2) {
      ton(s + 0.5, 0.4, m + 12 + (s.toInt().isEven ? 3 : -2), hart * 0.55);
    } else if (d == 2) {
      for (final (i, h) in const [0, 3, 5, 6, 7, 10].indexed) {
        ton(s + 0.5 + i * 0.25, 0.24, m + 12 + h - 5, hart * (0.4 + 0.05 * i));
      }
    }
  }
  for (final (t, (eins, drei, akkord)) in _links.indexed) {
    for (final (s, tief) in [(0.0, eins), (2.0, drei)]) {
      ton(t * 4 + s, 0.8, tief, hart * 0.9);
      ton(t * 4 + s, 0.8, tief - 12, hart * 0.5);
      for (final m in akkord) {
        ton(t * 4 + s + 1, 0.4, m, hart * 0.55);
      }
    }
  }
}
