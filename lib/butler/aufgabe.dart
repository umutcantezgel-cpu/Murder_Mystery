import 'dart:math' as math;
import 'dart:ui';

/// Wie eine Aufgabe angefasst wird. Steht als kleines Zeichen neben dem Befehl, damit niemand raten muss.
enum Griff { tippen, halten, schieben, waehlen, reiben, wischen, nichts }

enum Seite {
  links(-1, 0),
  rechts(1, 0),
  hoch(0, -1),
  runter(0, 1);

  const Seite(this.x, this.y);
  final double x, y;
  Offset get weg => Offset(x, y);
}

/// Was die Hand gerade tut. Finger, Maus, Tasten und Controller liefern dasselbe, eine Aufgabe muss nicht wissen, was davon.
class Hand {
  /// In Bühnenmaßen. Bei Tasten null.
  Offset? zeiger;
  bool unten = false;

  /// Gehaltene Pfeile, je −1 bis 1.
  double x = 0, y = 0;

  /// Zuletzt kam eine Taste: Dann zeigt eine Auswahl ihren Rahmen.
  bool tasten = false;
}

/// Womit eine Aufgabe anfängt: wie schwer (0 bis 2), der Zufall und die Worte, die auf der Bühne stehen.
typedef Los = ({int schwer, math.Random z, List<String> Function(String) worte});

/// Eine winzige Aufgabe auf einer Bühne von 400 mal 400. Was darüber hinaus zu sehen ist, malt sie mit, nötig ist es nie.
///
/// [tick] bekommt die Zeit schon im Tempo des Abends: Eine Aufgabe rechnet immer so, als wäre es gemütlich.
abstract class Aufgabe {
  Aufgabe(Los los) : schwer = los.schwer, z = los.z, worte = los.worte;

  final int schwer;
  final math.Random z;
  final List<String> Function(String) worte;

  Griff get griff;

  /// Sekunden bei gemütlichem Tempo.
  double get dauer => 5;

  /// So geht es aus, wenn die Kerze herunter ist: Bei „Halte durch“ ist das ein Erfolg.
  bool get durchhalten => false;

  /// Vergangene Zeit und die Zeit seit der Entscheidung, für kleine Freuden und Unglücke danach.
  double t = 0, danach = 0;

  /// Null, solange noch alles offen ist.
  bool? ausgang;
  bool get offen => ausgang == null;

  void Function(String name, double laut)? onKlang;
  void klang(String name, [double laut = 0.8]) => onKlang?.call(name, laut);

  /// Was hinter einer Tür geredet wird, solange man lauscht. Null: Es ist nichts mehr zu hören.
  void Function(String? satz)? onHorch;
  void horch(String? satz) => onHorch?.call(satz);

  void gut() => ausgang ??= true;
  void schlecht() => ausgang ??= false;

  /// Vom Spiel gerufen, [h] ist die Hand.
  void vergeht(double dt, Hand h) {
    t += dt;
    if (!offen) danach += dt;
    tick(dt, h);
  }

  void tick(double dt, Hand h) {}

  /// Finger, Maustaste oder Knopf geht nach unten. Bei Tasten ohne Ort.
  void druck(Offset? wo) {}
  void los() {}

  /// Der gedrückte Finger wandert.
  void zug(Offset wo, Offset weg) {}

  /// Eine Pfeiltaste oder ein kurzer Wisch.
  void wisch(Seite s) {}

  /// Was sich nie ändert, wird einmal gemalt und dann nur noch hingelegt.
  void maleHinten(Canvas c, Rect ganz);
  void male(Canvas c, Rect ganz);

  double zahl(double von, double bis) => von + z.nextDouble() * (bis - von);
  T eins<T>(List<T> aus) => aus[z.nextInt(aus.length)];

  /// Ein Wert je Schwierigkeit.
  T je<T>(T a, T b, T c) => switch (schwer) { 0 => a, 1 => b, _ => c };
}

double weich(double x) => x <= 0 ? 0 : (x >= 1 ? 1 : x * x * (3 - 2 * x));
double misch(double a, double b, double x) => a + (b - a) * x;
double hoppla(double x) => x <= 0 ? 0 : x >= 1 ? 1 : 1 - math.pow(2, -9 * x) * math.cos(x * 11);
double schwing(double t, [double takt = 1]) => math.sin(t * takt * 2 * math.pi);

/// Etwas folgt Finger oder Pfeilen nach links und rechts.
mixin Schieber on Aufgabe {
  double x = 200;
  double get links => 40;
  double get rechts => 360;

  /// Bühnenmaße in der Sekunde.
  double get flink => 520;

  void folge(double dt, Hand h) {
    if (h.x != 0) {
      x += h.x * flink * dt;
    } else if (h.zeiger case final p? when !h.tasten) {
      final weg = p.dx - x, schritt = flink * 2.6 * dt;
      x += weg.abs() < schritt ? weg : weg.sign * schritt;
    }
    x = x.clamp(links, rechts);
  }
}

/// Eins von mehreren: antippen oder mit den Pfeilen hingehen und drücken.
mixin Wahl on Aufgabe {
  List<Offset> get orte;
  double get weite => 60;
  bool get darf => true;
  int marke = 0;
  int? gewaehlt;

  void waehle(int i);

  @override
  void druck(Offset? wo) {
    if (!offen || !darf) return;
    if (wo == null) return waehle(marke);
    var best = -1, nah = double.infinity;
    for (final (i, o) in orte.indexed) {
      final d = (o - wo).distance;
      if (d < nah) (best, nah) = (i, d);
    }
    if (nah <= weite) waehle(marke = best);
  }

  @override
  void wisch(Seite s) {
    if (!offen) return;
    final hier = orte[marke];
    var best = -1, nah = double.infinity;
    for (final (i, o) in orte.indexed) {
      final weg = o - hier, vor = weg.dx * s.x + weg.dy * s.y, quer = (weg.dx * s.y).abs() + (weg.dy * s.x).abs();
      if (i == marke || vor < 8) continue;
      final d = vor + quer * 2;
      if (d < nah) (best, nah) = (i, d);
    }
    if (best >= 0) marke = best;
  }
}
