import 'dart:math' as math;

/// Boule: wie Kugeln fliegen, aufkommen, rollen und einander wegstoßen, und wer danach näher liegt.
///
/// Gerechnet wird in Metern und Sekunden. Der Wurfkreis liegt bei (0, 0), x zeigt nach rechts, y die Bahn hinunter, z nach oben.
/// Die Kugeln sind etwas dicker als echte, sonst sähe man sie von hinten kaum.
enum Seite { ich, gegner }

enum Wurfart {
  /// Flach aus der Hand, die Kugel rollt fast den ganzen Weg.
  rollen(5),

  /// In hohem Bogen, sie rollt nur noch ein Stück.
  legen(46),

  /// Scharf und gerade auf eine Kugel, die dort nicht liegen soll.
  schiessen(11);

  const Wurfart(this.grad);
  final double grad;
}

/// Der Boden: wohin er abfällt, wie gut Kugeln rollen, wie weich sie aufkommen.
class Platz {
  const Platz({this.neigung = -0.16, this.rollen = 1.25, this.sprung = 0.22});

  factory Platz.bei(String wetter) => switch (wetter) {
    'rain' => const Platz(rollen: 1.75, sprung: 0.1),
    'snow' => const Platz(rollen: 2.1, sprung: 0.05),
    _ => const Platz(),
  };

  /// Zieht rollende Kugeln zur Seite (m/s²). Der Platz fällt zum Teich hin ab, also nach links.
  final double neigung;
  final double rollen, sprung;

  Platz get eben => Platz(neigung: 0, rollen: rollen, sprung: sprung);

  static const breite = 3.6, laenge = 11.0;
}

class Kugel {
  Kugel(this.nr, this.seite, {this.x = 0, this.y = 0, this.z = 0, double? r}) : r = r ?? (seite == null ? sauRadius : radius), masse = seite == null ? 0.06 : 0.7 {
    if (z == 0) z = this.r;
  }

  static const radius = 0.075, sauRadius = 0.045;

  final int nr;

  /// Wem sie gehört. Das Schweinchen gehört niemandem.
  final Seite? seite;
  final double r, masse;
  double x, y, z, vx = 0, vy = 0, vz = 0;
  bool liegt = true;

  /// Wie weit sie sich schon gedreht hat, nur fürs Bild.
  double dreh = 0;

  bool get istSau => seite == null;
  Kugel kopie() => Kugel(nr, seite, x: x, y: y, z: z, r: r)
    ..vx = vx
    ..vy = vy
    ..vz = vz
    ..liegt = liegt;
  double bis(Kugel k) => math.sqrt((x - k.x) * (x - k.x) + (y - k.y) * (y - k.y));
}

/// Was beim Werfen zu hören ist: Aufkommen, Zusammenstoß, die Balken am Rand.
enum Stoss { boden, kugel, sau, balken }

/// Ein Wurf: [x] und [y] ist die Stelle, an der die Kugel liegen bleiben soll. Beim Schießen die, an der die Kugel liegt, die wegsoll.
typedef Wurfziel = ({Wurfart art, double x, double y});

/// Alles, was auf dem Platz liegt und rollt.
class Boulewelt {
  Boulewelt(this.platz, [Iterable<Kugel> kugeln = const []]) : kugeln = [...kugeln];

  final Platz platz;
  final List<Kugel> kugeln;

  static const g = 9.81, schritt = 1 / 240, hand = 0.92, hoechstens = 12.0;
  double _rest = 0;

  Boulewelt kopie() => Boulewelt(platz, [for (final k in kugeln) k.kopie()]);
  Kugel? get sau => kugeln.where((k) => k.istSau).firstOrNull;
  bool get ruhig => kugeln.every((k) => k.liegt);

  /// Wirft [k] aus der Hand nach [z].
  void wirf(Kugel k, Wurfziel z) {
    final weit = math.sqrt(z.x * z.x + z.y * z.y), d = z.art == Wurfart.schiessen ? weit - 0.19 : aufkommen(platz, z.art, weit, k.r);
    final w = z.art.grad * math.pi / 180, h = hand - k.r;
    final v = math.sqrt(g * d * d / (2 * math.cos(w) * math.cos(w) * (d * math.tan(w) + h)));
    k
      ..x = 0
      ..y = 0
      ..z = hand
      ..vx = v * math.cos(w) * z.x / weit
      ..vy = v * math.cos(w) * z.y / weit
      ..vz = v * math.sin(w)
      ..liegt = false;
    kugeln.add(k);
  }

  /// Lässt [dt] Sekunden vergehen. [hoert] erfährt, was zusammenstößt und wie fest (0 bis 1).
  void weiter(double dt, [void Function(Stoss, double)? hoert]) {
    _rest += dt;
    while (_rest >= schritt) {
      _rest -= schritt;
      _tick(hoert);
      if (ruhig) {
        _rest = 0;
        return;
      }
    }
  }

  /// Rechnet, bis alles liegt.
  void zuEnde() {
    for (var i = 0; i < hoechstens / schritt && !ruhig; i++) {
      _tick(null);
    }
    for (final k in kugeln) {
      _halt(k);
    }
  }

  void _halt(Kugel k) {
    k
      ..z = k.r
      ..vx = 0
      ..vy = 0
      ..vz = 0
      ..liegt = true;
  }

  void _tick(void Function(Stoss, double)? hoert, {bool balken = true}) {
    const dt = schritt;
    for (final k in kugeln) {
      if (k.liegt) continue;
      final amBoden = k.z <= k.r + 1e-6 && k.vz == 0, v = math.sqrt(k.vx * k.vx + k.vy * k.vy);
      if (amBoden) {
        if (v < 0.05) {
          _halt(k);
          continue;
        }
        final bremst = math.min(platz.rollen * dt / v, 1.0);
        k.vx += platz.neigung * dt - k.vx * bremst;
        k.vy -= k.vy * bremst;
      } else {
        k.vz -= g * dt;
      }
      k
        ..x += k.vx * dt
        ..y += k.vy * dt
        ..z += k.vz * dt
        ..dreh += v * dt / k.r;
      if (k.z < k.r && k.vz < 0) {
        final auf = -k.vz, vor = math.sqrt(k.vx * k.vx + k.vy * k.vy);
        k.z = k.r;
        // Je steiler sie kommt, desto mehr Schwung bleibt im Sand.
        final bleibt = vor == 0 ? 0.0 : math.max(0.0, 1 - 0.34 * (1 + platz.sprung) * auf / vor);
        k
          ..vx *= bleibt
          ..vy *= bleibt
          ..vz = auf < 0.7 ? 0 : auf * platz.sprung;
        if (auf > 0.7) hoert?.call(Stoss.boden, (auf / 6).clamp(0.1, 1));
      }
      if (balken) _balken(k, hoert);
    }
    for (var i = 0; i < kugeln.length; i++) {
      for (var j = i + 1; j < kugeln.length; j++) {
        final a = kugeln[i], b = kugeln[j];
        if (!a.liegt || !b.liegt) _stoss(a, b, hoert);
      }
    }
  }

  /// Rundherum liegen Balken, so hoch wie zwei Kugeln.
  void _balken(Kugel k, void Function(Stoss, double)? hoert) {
    if (k.z > 0.26) return;
    const w = Platz.breite / 2;
    double? fest;
    if (k.x < -w + k.r && k.vx < 0 || k.x > w - k.r && k.vx > 0) {
      fest = k.vx.abs();
      k
        ..x = k.x.clamp(-w + k.r, w - k.r)
        ..vx *= -0.35
        ..vy *= 0.8;
    }
    if (k.y > Platz.laenge - k.r && k.vy > 0 || k.y < -1 && k.vy < 0) {
      fest = k.vy.abs();
      k
        ..y = k.y.clamp(-1.0, Platz.laenge - k.r)
        ..vy *= -0.35
        ..vx *= 0.8;
    }
    if (fest != null && fest > 0.2) hoert?.call(Stoss.balken, (fest / 5).clamp(0.1, 1));
  }

  void _stoss(Kugel a, Kugel b, void Function(Stoss, double)? hoert) {
    final dx = b.x - a.x, dy = b.y - a.y, dz = b.z - a.z, r = a.r + b.r, d2 = dx * dx + dy * dy + dz * dz;
    if (d2 >= r * r || d2 == 0) return;
    final d = math.sqrt(d2), nx = dx / d, ny = dy / d, nz = dz / d;
    final drueckt = r - d, ma = b.masse / (a.masse + b.masse), mb = 1 - ma;
    a
      ..x -= nx * drueckt * ma
      ..y -= ny * drueckt * ma
      ..z = math.max(a.r, a.z - nz * drueckt * ma);
    b
      ..x += nx * drueckt * mb
      ..y += ny * drueckt * mb
      ..z = math.max(b.r, b.z + nz * drueckt * mb);
    final v = (b.vx - a.vx) * nx + (b.vy - a.vy) * ny + (b.vz - a.vz) * nz;
    if (v >= 0) return;
    final holz = a.istSau || b.istSau, stoss = -(1 + (holz ? 0.45 : 0.72)) * v;
    a
      ..vx -= stoss * ma * nx
      ..vy -= stoss * ma * ny
      ..vz -= stoss * ma * nz
      ..liegt = false;
    b
      ..vx += stoss * mb * nx
      ..vy += stoss * mb * ny
      ..vz += stoss * mb * nz
      ..liegt = false;
    // Was auf dem Boden liegt, lässt sich nicht hineindrücken.
    if (a.z <= a.r && a.vz < 0) a.vz = 0;
    if (b.z <= b.r && b.vz < 0) b.vz = 0;
    if (v < -0.08) hoert?.call(holz ? Stoss.sau : Stoss.kugel, (-v / 6).clamp(0.08, 1));
  }

  // --- Wer liegt näher? ----------------------------------------------------------------------

  /// Alle Kugeln von [s], die nächste zuerst.
  List<Kugel> reihe(Seite s) => switch (sau) {
    null => const [],
    final z => [for (final k in kugeln) if (k.seite == s) k]..sort((a, b) => a.bis(z).compareTo(b.bis(z))),
  };

  /// Wer gerade vorn liegt und mit wie vielen Kugeln.
  ({Seite seite, int punkte})? get stand {
    final z = sau;
    if (z == null) return null;
    final ich = reihe(Seite.ich), er = reihe(Seite.gegner);
    if (ich.isEmpty && er.isEmpty) return null;
    final vorn = er.isEmpty || ich.isNotEmpty && ich.first.bis(z) < er.first.bis(z) ? Seite.ich : Seite.gegner;
    final (gut, schlecht) = vorn == Seite.ich ? (ich, er) : (er, ich);
    return (seite: vorn, punkte: schlecht.isEmpty ? gut.length : gut.where((k) => k.bis(z) < schlecht.first.bis(z)).length);
  }

  // --- Wie weit rollt sie? -------------------------------------------------------------------

  static final Map<(double, double, Wurfart, double), List<(double, double)>> _tafeln = {};

  /// Für jede Weite, bei der die Kugel aufkommt, die, bei der sie auf ebenem Boden liegen bleibt.
  static List<(double, double)> _tafel(Platz p, Wurfart art, double r) => _tafeln[(p.rollen, p.sprung, art, r)] ??= [
    for (var d = 0.4; d < 12; d += 0.2) (d, _rollt(p, art, d, r)),
  ];

  static double _rollt(Platz p, Wurfart art, double d, double r) {
    final k = Kugel(0, r < 0.06 ? null : Seite.ich, r: r), w = art.grad * math.pi / 180;
    final v = math.sqrt(g * d * d / (2 * math.cos(w) * math.cos(w) * (d * math.tan(w) + hand - r)));
    k
      ..z = hand
      ..vy = v * math.cos(w)
      ..vz = v * math.sin(w)
      ..liegt = false;
    final welt = Boulewelt(p.eben, [k]);
    for (var i = 0; i < hoechstens / schritt && !k.liegt; i++) {
      welt._tick(null, balken: false);
    }
    return k.y;
  }

  /// Wo die Kugel aufkommen muss, damit sie bei [weit] liegen bleibt.
  static double aufkommen(Platz p, Wurfart art, double weit, double r) {
    final t = _tafel(p, art, r);
    if (weit <= t.first.$2) return t.first.$1;
    for (var i = 1; i < t.length; i++) {
      final ((d0, w0), (d1, w1)) = (t[i - 1], t[i]);
      if (weit <= w1) return d0 + (d1 - d0) * (w1 == w0 ? 0 : (weit - w0) / (w1 - w0));
    }
    return t.last.$1;
  }
}
