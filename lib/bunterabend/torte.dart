import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

typedef Punkt = ({double x, double y});

/// Ein Schnitt: die Richtung, in die seine erste Seite zeigt, und wie weit er von der Mitte des Tellers weg ist.
typedef Schnitt = ({double winkel, double stelle});

enum Tortenform { klecks, herz, stern, fisch, haus, mond, stiefel, blume, katze }

/// Eine schiefe Torte von oben. Der Teller hat den Halbmesser eins, die Torte passt gerade darauf.
class Torte {
  Torte(this.saat) {
    final w = RngRandom(Rng(saat));
    form = Tortenform.values[w.nextInt(Tortenform.values.length)];
    guss = w.nextInt(guesse);
    // Jede Torte steht ein wenig schief und ist beim Tragen verrutscht.
    final dreh = (w.nextDouble() - 0.5) * 1.3, breit = 0.82 + w.nextDouble() * 0.36, scher = (w.nextDouble() - 0.5) * 0.6, spiegel = w.nextBool() ? 1.0 : -1.0;
    final cd = math.cos(dreh), sd = math.sin(dreh);
    var p = [
      for (final e in _ecken(form, w))
        switch ((x: (e.x * breit + e.y * scher) * spiegel, y: e.y / breit)) { final q => (x: q.x * cd - q.y * sd, y: q.x * sd + q.y * cd) },
    ];
    for (var i = 0; i < 4; i++) {
      p = _runder(p);
    }
    double grenze(double Function(Punkt) was, double Function(double, double) wie) => p.map(was).reduce(wie);
    final l = grenze((e) => e.x, math.min), r = grenze((e) => e.x, math.max), o = grenze((e) => e.y, math.min), u = grenze((e) => e.y, math.max), mx = (l + r) / 2, my = (o + u) / 2;
    final weit = grenze((e) => math.sqrt(math.pow(e.x - mx, 2) + math.pow(e.y - my, 2)), math.max);
    rand = [for (final e in p) (x: (e.x - mx) / weit * reicht, y: (e.y - my) / weit * reicht)];
    _belege(w);
  }

  final int saat;
  late final Tortenform form;
  late final int guss;

  /// Der Umriss, dicht genug, dass er rund aussieht. Gemalt und gerechnet wird mit demselben.
  late final List<Punkt> rand;

  /// Was obendrauf liegt. Es liegt mit Absicht nicht gleichmäßig.
  final List<Punkt> kirschen = [];
  final List<({Punkt wo, double dreh, int farbe})> streusel = [];

  static const guesse = 6, reicht = 0.84;

  static List<Punkt> _ecken(Tortenform f, math.Random w) {
    List<Punkt> rund(int n, double Function(double t) r) => [for (var i = 0; i < n; i++) switch (i * 2 * math.pi / n) { final t => (x: math.cos(t) * r(t), y: math.sin(t) * r(t)) }];
    List<Punkt> liste(List<double> z) => [for (var i = 0; i < z.length; i += 2) (x: z[i], y: z[i + 1])];
    return switch (f) {
      Tortenform.klecks => rund(9, (_) => 0.55 + w.nextDouble() * 0.5),
      Tortenform.herz => liste(const [0, -0.42, 0.28, -0.86, 0.76, -0.84, 0.98, -0.32, 0.6, 0.3, 0, 0.98, -0.6, 0.3, -0.98, -0.32, -0.76, -0.84, -0.28, -0.86]),
      Tortenform.stern => rund(10, (t) => (t / (math.pi / 5)).round().isEven ? 1.12 : 0.52),
      Tortenform.fisch => liste(const [-1, 0.02, -0.6, -0.5, 0.05, -0.6, 0.48, -0.16, 0.98, -0.62, 0.84, 0, 0.98, 0.62, 0.48, 0.16, 0.05, 0.52, -0.6, 0.46]),
      Tortenform.haus => liste(const [-0.7, 0.85, -0.7, 0.3, -0.7, -0.15, -1, -0.15, -0.5, -0.6, 0, -1.05, 0.3, -0.78, 0.32, -1.02, 0.62, -1.02, 0.62, -0.5, 1, -0.15, 0.7, -0.15, 0.7, 0.3, 0.7, 0.85, 0, 0.85]),
      Tortenform.mond => liste(const [0.35, -1, -0.35, -0.95, -0.88, -0.45, -0.95, 0.2, -0.6, 0.8, 0, 1, 0.6, 0.85, 0.15, 0.62, -0.15, 0.15, -0.08, -0.45]),
      Tortenform.stiefel => liste(const [-0.55, -1, 0.2, -1, 0.2, -0.4, 0.18, 0.15, 0.6, 0.3, 1, 0.58, 1, 0.95, 0.2, 0.95, -0.6, 0.95, -0.55, 0.3, -0.5, -0.4]),
      Tortenform.blume => rund(20, (t) => 0.78 + 0.26 * math.cos(5 * t)),
      Tortenform.katze => liste(const [-0.88, -1, -0.38, -0.66, 0.38, -0.66, 0.88, -1, 0.98, -0.1, 0.7, 0.62, 0, 0.9, -0.7, 0.62, -0.98, -0.1]),
    };
  }

  /// Schneidet jede Ecke ein Stück ab.
  static List<Punkt> _runder(List<Punkt> p) => [
    for (var i = 0; i < p.length; i++)
      if ((p[i], p[(i + 1) % p.length]) case (final a, final b)) ...[(x: a.x * 0.75 + b.x * 0.25, y: a.y * 0.75 + b.y * 0.25), (x: a.x * 0.25 + b.x * 0.75, y: a.y * 0.25 + b.y * 0.75)],
  ];

  void _belege(math.Random w) {
    final n = 4 + w.nextInt(4), wohin = w.nextDouble() * 2 * math.pi;
    for (var i = 0; i < 1500 && (kirschen.length < n || streusel.length < 46); i++) {
      final p = (x: w.nextDouble() * 2 - 1, y: w.nextDouble() * 2 - 1), frei = abstandZumRand(p);
      if (!drin(p)) continue;
      // Die Kirschen drängeln sich auf einer Seite: Wer nach ihnen schneidet, schneidet falsch.
      if (kirschen.length < n && frei > 0.15 && w.nextDouble() < 0.5 + 0.7 * (p.x * math.cos(wohin) + p.y * math.sin(wohin)) && kirschen.every((k) => _weit(k, p) > 0.2)) {
        kirschen.add(p);
      } else if (streusel.length < 46 && frei > 0.13) {
        streusel.add((wo: p, dreh: w.nextDouble() * math.pi, farbe: w.nextInt(5)));
      }
    }
  }

  static double _weit(Punkt a, Punkt b) => math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  bool drin(Punkt p) {
    var innen = false;
    for (var i = 0, j = rand.length - 1; i < rand.length; j = i++) {
      final a = rand[i], b = rand[j];
      if ((a.y > p.y) != (b.y > p.y) && p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) innen = !innen;
    }
    return innen;
  }

  double abstandZumRand(Punkt p) {
    var nah = double.infinity;
    for (var i = 0; i < rand.length; i++) {
      final a = rand[i], b = rand[(i + 1) % rand.length], dx = b.x - a.x, dy = b.y - a.y, l = dx * dx + dy * dy;
      final t = l == 0 ? 0.0 : (((p.x - a.x) * dx + (p.y - a.y) * dy) / l).clamp(0.0, 1.0);
      nah = math.min(nah, _weit(p, (x: a.x + t * dx, y: a.y + t * dy)));
    }
    return nah;
  }

  // --- Schneiden -------------------------------------------------------------------

  /// Der Schnitt durch zwei Punkte, oder `null`, wenn sie zu nah beieinanderliegen.
  static Schnitt? durch(Punkt a, Punkt b) {
    final dx = b.x - a.x, dy = b.y - a.y, l = math.sqrt(dx * dx + dy * dy);
    if (l < 0.15) return null;
    final nx = -dy / l, ny = dx / l;
    return (winkel: math.atan2(ny, nx), stelle: nx * a.x + ny * a.y);
  }

  /// Das Stück auf der Seite, in die der Schnitt zeigt ([erste]), oder das andere.
  List<Punkt> stueck(Schnitt s, {required bool erste}) {
    final nx = math.cos(s.winkel), ny = math.sin(s.winkel), v = erste ? 1.0 : -1.0;
    double seite(Punkt p) => (nx * p.x + ny * p.y - s.stelle) * v;
    final aus = <Punkt>[];
    for (var i = 0; i < rand.length; i++) {
      final a = rand[i], b = rand[(i + 1) % rand.length], sa = seite(a), sb = seite(b);
      if (sa >= 0) aus.add(a);
      if ((sa >= 0) != (sb >= 0)) {
        final t = sa / (sa - sb);
        aus.add((x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t));
      }
    }
    return aus;
  }

  static double flaeche(List<Punkt> p) {
    var a = 0.0;
    for (var i = 0; i < p.length; i++) {
      final q = p[(i + 1) % p.length];
      a += p[i].x * q.y - q.x * p[i].y;
    }
    return a.abs() / 2;
  }

  static Punkt schwerpunkt(List<Punkt> p) {
    var a = 0.0, x = 0.0, y = 0.0;
    for (var i = 0; i < p.length; i++) {
      final q = p[(i + 1) % p.length], k = p[i].x * q.y - q.x * p[i].y;
      a += k;
      x += (p[i].x + q.x) * k;
      y += (p[i].y + q.y) * k;
    }
    return a == 0 ? (x: 0, y: 0) : (x: x / (3 * a), y: y / (3 * a));
  }

  late final double _ganz = flaeche(rand);

  /// Wie viele Tausendstel auf der ersten Seite liegen.
  int tausendstel(Schnitt s) => (flaeche(stueck(s, erste: true)) / _ganz * 1000).round().clamp(0, 1000);

  /// Ob der Schnitt die Torte überhaupt trifft.
  bool trifft(Schnitt s) => (tausendstel(s) - 500).abs() < 495;

  // --- Als eine Zahl ---------------------------------------------------------------

  static const _weite = 1.0;

  /// Anteil und Schnitt in einer Zahl, damit am Schluss alle Schnitte auf einer Torte zu sehen sind. Gerechnet wird der Anteil
  /// nur auf dem Gerät, das geschnitten hat, sonst rundet ein anderes vielleicht anders.
  int packe(Schnitt s) {
    final grad = ((s.winkel * 180 / math.pi).round() % 360 + 360) % 360, stelle = ((s.stelle.clamp(-_weite, _weite) + _weite) / (2 * _weite) * 999).round();
    return tausendstel(s) * 1000000 + grad * 1000 + stelle;
  }

  static bool gueltig(int x) => x >= 0 && anteil(x) <= 1000 && x ~/ 1000 % 1000 < 360;
  static int anteil(int x) => x ~/ 1000000;
  static Schnitt schnitt(int x) => (winkel: (x ~/ 1000 % 1000) * math.pi / 180, stelle: (x % 1000) / 999 * 2 * _weite - _weite);

  /// Tausendstel neben der Mitte. Null ist genau die Hälfte.
  static int daneben(int x) => (anteil(x) - 500).abs();
}
