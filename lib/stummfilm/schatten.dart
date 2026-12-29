import 'dart:math' as math;
import 'dart:ui';

/// Scherenschnitte mit Gelenken: die Schauspieler der Stummfilme. Alles ist
/// schwarzes Papier, Licht kommt nur durch ausgeschnittene Löcher. Eine Figur
/// blickt nach rechts, ihre Sohlen stehen im Ursprung, sie ist rund 108 Einheiten hoch.

/// Ein Pfad aus Text: `M x y`, `L x y`, `C x y x y x y`, `Q x y x y`, `O x y r` (Kreis), `Z`.
Path schnitt(String text) {
  final p = Path()..fillType = PathFillType.evenOdd;
  final t = text.trim().split(RegExp(r'\s+'));
  var i = 0;
  double z() => double.parse(t[i++]);
  while (i < t.length) {
    switch (t[i++]) {
      case 'M':
        p.moveTo(z(), z());
      case 'L':
        p.lineTo(z(), z());
      case 'C':
        p.cubicTo(z(), z(), z(), z(), z(), z());
      case 'Q':
        p.quadraticBezierTo(z(), z(), z(), z());
      case 'O':
        final m = Offset(z(), z());
        p.addOval(Rect.fromCircle(center: m, radius: z()));
      case 'Z':
        p.close();
      case final was:
        throw FormatException('Schnitt: $was');
    }
  }
  return p;
}

/// Eine Haltung: Winkel in Grad. Null hängt gerade herunter, vorwärts ist positiv;
/// Ellbogen beugen nach vorn, Knie nach hinten.
class Haltung {
  const Haltung({
    this.rumpf = 0,
    this.kopf = 0,
    this.arm = 6,
    this.ell = 10,
    this.armH = -6,
    this.ellH = 8,
    this.bein = 3,
    this.knie = 2,
    this.beinH = -4,
    this.knieH = 2,
    this.hoch = 0,
    this.dreh = 0,
  });

  final double rumpf, kopf, arm, ell, armH, ellH, bein, knie, beinH, knieH;

  /// Wie weit die Figur über dem Boden ist.
  final double hoch;

  /// Drehung der ganzen Figur um die Hüfte.
  final double dreh;

  Haltung zu(Haltung b, double t) {
    double m(double x, double y) => x + (y - x) * t;
    return Haltung(
      rumpf: m(rumpf, b.rumpf),
      kopf: m(kopf, b.kopf),
      arm: m(arm, b.arm),
      ell: m(ell, b.ell),
      armH: m(armH, b.armH),
      ellH: m(ellH, b.ellH),
      bein: m(bein, b.bein),
      knie: m(knie, b.knie),
      beinH: m(beinH, b.beinH),
      knieH: m(knieH, b.knieH),
      hoch: m(hoch, b.hoch),
      dreh: m(dreh, b.dreh),
    );
  }
}

/// Was eine Figur tut. [p] zählt Schläge: Ein Schritt je Schlag, ein Kreis je zwei.
Haltung haltung(String was, double p) {
  final w = p * math.pi, s = math.sin(w), k = math.cos(w);
  double plus(double x) => math.max(0, x);
  switch (was) {
    case 'steht':
      return Haltung(rumpf: math.sin(p * 0.8) * 0.8, arm: 7 + math.sin(p * 0.8) * 1.5);
    case 'geht':
      return Haltung(rumpf: 3, kopf: -1, arm: -26 * s, ell: 14 + 8 * plus(-s), armH: 26 * s, ellH: 14 + 8 * plus(s), bein: 24 * s, knie: 6 + 30 * plus(k), beinH: -24 * s, knieH: 6 + 30 * plus(-k), hoch: 0);
    case 'laeuft':
      return Haltung(rumpf: 17, kopf: -10, arm: -52 * s, ell: 78, armH: 52 * s, ellH: 78, bein: 46 * s + 6, knie: 18 + 66 * plus(k), beinH: -46 * s + 6, knieH: 18 + 66 * plus(-k), hoch: 5 * plus(math.cos(2 * w)));
    case 'schleicht':
      return Haltung(rumpf: 24, kopf: -20, arm: 46 + 14 * s, ell: 52, armH: 30 - 14 * s, ellH: 62, bein: 30 * s + 12, knie: 34 + 40 * plus(k), beinH: -30 * s + 12, knieH: 34 + 40 * plus(-k));
    case 'tanzt':
      return Haltung(rumpf: 7 * s, kopf: -7 * s, arm: 70 + 34 * s, ell: 40, armH: 60 - 34 * s, ellH: 50, bein: 36 * plus(s), knie: 46 * plus(s), beinH: 36 * plus(-s), knieH: 46 * plus(-s), hoch: 5 * (1 - k.abs()));
    case 'klettert':
      return Haltung(rumpf: 4, kopf: -16, arm: 146 + 24 * s, ell: 26 - 20 * s, armH: 146 - 24 * s, ellH: 26 + 20 * s, bein: 36 + 26 * s, knie: 60 + 20 * s, beinH: 36 - 26 * s, knieH: 60 - 20 * s);
    case 'winkt':
      return Haltung(arm: 142, ell: 24 + 26 * math.sin(2 * w), kopf: -4);
    case 'lacht':
      return Haltung(rumpf: -8 + 2.5 * math.sin(4 * w), kopf: -14, arm: 34, ell: 92, armH: 26, ellH: 96, hoch: 1.2 * math.sin(4 * w).abs());
    case 'weint':
      return Haltung(rumpf: 14 + 1.5 * math.sin(2 * w), kopf: 22, arm: 74, ell: 118, armH: 66, ellH: 122);
    case 'zittert':
      return Haltung(rumpf: 6 + 1.4 * math.sin(9 * w), kopf: 6, arm: 40, ell: 112, armH: 36, ellH: 116, bein: 8, knie: 16 + 3 * math.sin(9 * w), beinH: 2, knieH: 16 - 3 * math.sin(9 * w));
    case 'horcht':
      return const Haltung(rumpf: 16, kopf: 4, arm: 112, ell: 112, armH: -14, ellH: 20, bein: 14, knie: 14, beinH: -12, knieH: 4);
    case 'zeigt':
      return const Haltung(rumpf: 6, arm: 96, ell: 4, armH: -16, ellH: 30, bein: 10, beinH: -10);
    case 'greift':
      return const Haltung(rumpf: 22, kopf: -10, arm: 82, ell: 12, armH: 72, ellH: 18, bein: 20, knie: 24, beinH: -14, knieH: 6);
    case 'erschrickt':
      return const Haltung(rumpf: -14, kopf: -8, arm: 128, ell: 34, armH: 112, ellH: 42, bein: 18, knie: 6, beinH: -8, knieH: 12);
    case 'droht':
      return Haltung(rumpf: 10, kopf: 2, arm: 126, ell: 62 + 14 * math.sin(3 * w), armH: -20, ellH: 40, bein: 16, knie: 8, beinH: -14);
    case 'verbeugt':
      return const Haltung(rumpf: 52, kopf: 18, arm: 44, ell: 96, armH: -46, ellH: 6, bein: -4, knie: 0, beinH: -18, knieH: 4);
    case 'kniet':
      return const Haltung(rumpf: 6, kopf: 6, arm: 44, ell: 40, armH: 30, ellH: 46, bein: 82, knie: 88, beinH: -4, knieH: 92);
    case 'sitzt':
      return const Haltung(rumpf: -4, arm: 34, ell: 46, armH: 26, ellH: 50, bein: 84, knie: 84, beinH: 78, knieH: 82);
    case 'liegt':
      return const Haltung(rumpf: 0, arm: 20, ell: 10, armH: 10, ellH: 10, bein: 6, knie: 12, beinH: 0, knieH: 4, dreh: -86);
    case 'traegt':
      return const Haltung(rumpf: -5, arm: 62, ell: 38, armH: 54, ellH: 44);
    case 'springt':
      return const Haltung(rumpf: 24, kopf: -16, arm: 134, ell: 10, armH: 118, ellH: 14, bein: 78, knie: 40, beinH: -34, knieH: 30);
    case 'faellt':
      return Haltung(rumpf: -10, kopf: -14, arm: 132 + 26 * s, ell: 20, armH: 104 - 26 * s, ellH: 24, bein: 44 + 20 * s, knie: 40, beinH: 6 - 20 * s, knieH: 46);
    case 'haengt':
      return Haltung(rumpf: 2 * s, arm: 172, ell: 6, armH: 178, ellH: 4, bein: 8 + 10 * s, knie: 18, beinH: -4 + 10 * s, knieH: 26);
    case 'fliegt':
      return Haltung(rumpf: 70, kopf: -46, arm: 116 + 6 * s, ell: 4, armH: 60, ellH: 6, bein: -56, knie: 10, beinH: -64, knieH: 16);
    case 'lauscht':
      return const Haltung(rumpf: 26, kopf: -6, arm: 70, ell: 96, armH: 20, ellH: 60, bein: 20, knie: 26, beinH: -8, knieH: 18);
    case 'denkt':
      return Haltung(rumpf: 4, kopf: 10 + 2 * s, arm: 52, ell: 122, armH: 34, ellH: 82, bein: 8, beinH: -8);
    case 'dirigiert':
      return Haltung(kopf: -4 * s, arm: 92 + 26 * s, ell: 40 - 20 * s, armH: 70 - 26 * s, ellH: 50 + 20 * s);
    case 'fuehlt':
      return const Haltung(rumpf: 2, kopf: -12, arm: 48, ell: 116, armH: -18, ellH: 18);
  }
  throw FormatException('Haltung: $was');
}

/// Alle Haltungen, die es gibt (für Prüfungen und die Vorschau).
const haltungen = ['steht', 'geht', 'laeuft', 'schleicht', 'tanzt', 'klettert', 'winkt', 'lacht', 'weint', 'zittert', 'horcht', 'zeigt', 'greift', 'erschrickt', 'droht', 'verbeugt', 'kniet', 'sitzt', 'liegt', 'traegt', 'springt', 'faellt', 'haengt', 'fliegt', 'lauscht', 'denkt', 'dirigiert', 'fuehlt'];

/// Womit eine Figur verkleidet ist: ihre Teile aus Papier.
class Puppe {
  Puppe({
    required String kopf,
    required String rumpf,
    this.groesse = 1,
    this.kopfgroesse = 0.27,
    this.arm = (4.6, 3.0),
    this.bein = (6.2, 3.6),
    this.oberarm = 16,
    this.unterarm = 15,
    this.schenkel = 24,
    this.wade = 23,
    this.schulter = const Offset(-0.5, -30),
    this.hals = const Offset(0, -33),
    this.umhang = 0,
    this.umhangbreite = 9,
    this.zacken = 5,
    this.rock = 0,
    this.rockbreite = 9,
    this.stulpe = 0,
    this.stiefel = 0,
    this.absatz = 1.6,
    this.schuh = 9,
    this.stock = false,
  })  : kopf = schnitt(kopf),
        rumpf = schnitt(rumpf);

  final Path kopf, rumpf;
  final double groesse, kopfgroesse, oberarm, unterarm, schenkel, wade;
  final (double, double) arm, bein;
  final Offset schulter, hals;

  /// Länge des Umhangs, 0 heißt keiner. [zacken] am Saum, wie Federn.
  final double umhang, umhangbreite;
  final int zacken;

  /// Länge des Rocks ab der Hüfte, 0 heißt Hose.
  final double rock, rockbreite;

  /// Wie weit Handschuhe und Stiefel oben ausstehen.
  final double stulpe, stiefel, absatz, schuh;
  final bool stock;
}

final _schwarz = Paint()..isAntiAlias = true;

/// Der Punkt, an dem die Hand der letzten gezeichneten Figur war (für Dinge, die sie hält).
typedef Griffe = ({Offset hand, Offset handH, Offset kopf});

/// Zeichnet [f] in der Haltung [h]. [wehen] ist, wie stark der Fahrtwind an Umhang
/// und Rock zieht (0 bis 1), [zeit] lässt sie flattern.
Griffe male(Canvas c, Puppe f, Haltung h, {double wehen = 0, double zeit = 0, Color farbe = const Color(0xFF0A0708)}) {
  _schwarz.color = farbe;
  final p = _schwarz;
  double r(double g) => g * math.pi / 180;
  Offset weg(Offset a, double l, double w) => a + Offset(math.sin(r(w)) * l, math.cos(r(w)) * l);

  // Beine zuerst rechnen: Die Hüfte sitzt so hoch, dass der tiefere Fuß steht.
  (Offset, Offset) bein(double b, double k, Offset ab) {
    final knie = weg(ab, f.schenkel, b);
    return (knie, weg(knie, f.wade, b - k));
  }

  const hv = Offset(1.4, 0), hh = Offset(-1.4, 0);
  var (kv, fv) = bein(h.bein, h.knie, hv);
  var (kh, fh) = bein(h.beinH, h.knieH, hh);
  final tief = math.max(fv.dy, fh.dy) + 3.2, huefte = h.dreh == 0 ? -tief : -8.0;

  c.save();
  c.scale(f.groesse);
  c.translate(0, huefte - h.hoch);
  if (h.dreh != 0) c.rotate(r(h.dreh));

  // Der Rumpf dreht um die Hüfte.
  final rw = r(h.rumpf);
  Offset amRumpf(Offset o) => Offset(o.dx * math.cos(rw) - o.dy * math.sin(rw), o.dx * math.sin(rw) + o.dy * math.cos(rw));
  final schulter = amRumpf(f.schulter), hals = amRumpf(f.hals);

  void arm(double a, double e, {bool vorn = false}) {
    final ellb = weg(schulter, f.oberarm, a + h.rumpf * 0.3), hand = weg(ellb, f.unterarm, a + h.rumpf * 0.3 + e);
    _glied(c, schulter, ellb, f.arm.$1, f.arm.$2 + 0.3, p);
    _glied(c, ellb, hand, f.arm.$2 + 0.3 + f.stulpe * 0.2, f.arm.$2 * 0.7, p);
    if (f.stulpe > 0) _glied(c, Offset.lerp(ellb, hand, 0.45)!, Offset.lerp(ellb, hand, 0.8)!, f.arm.$2 + f.stulpe, f.arm.$2 * 0.8, p);
    _hand(c, hand, a + h.rumpf * 0.3 + e, p);
    final griff = hand + Offset(0, huefte - h.hoch);
    vorn ? _handV = griff : _handH = griff;
  }

  void beinMalen(Offset ab, Offset knie, Offset fuss, double w) {
    _glied(c, ab, knie, f.bein.$1, f.bein.$2 + 0.8, p);
    _glied(c, knie, fuss, f.bein.$2 + 0.6, f.bein.$2 * 0.72, p);
    if (f.stiefel > 0) _glied(c, Offset.lerp(knie, fuss, 0.12)!, Offset.lerp(knie, fuss, 0.5)!, f.bein.$2 + f.stiefel, f.bein.$2 * 0.8, p);
    _schuh(c, fuss, w, f, p);
  }

  arm(h.armH, h.ellH);
  beinMalen(hh, kh, fh, (h.beinH - h.knieH) * 0.75);
  beinMalen(hv, kv, fv, (h.bein - h.knie) * 0.75);

  if (f.rock > 0) _rock(c, f, amRumpf, kv, kh, fv, fh, wehen, zeit, p);
  if (f.umhang > 0) _umhang(c, f, amRumpf, wehen, zeit, p);

  c.save();
  c.rotate(rw);
  c.drawPath(f.rumpf, p);
  c.restore();

  c.save();
  c.translate(hals.dx, hals.dy);
  c.rotate(r(h.rumpf * 0.35 + h.kopf));
  c.scale(f.kopfgroesse);
  c.translate(-47, -104);
  c.drawPath(f.kopf, p);
  c.restore();

  arm(h.arm, h.ell, vorn: true);
  if (f.stock) {
    final o = _handV - Offset(0, huefte - h.hoch);
    c.drawLine(o + const Offset(-1, -2), o + Offset(3, math.max(6, -huefte - o.dy)), p..strokeWidth = 1.5);
    p.strokeWidth = 0;
  }
  c.restore();
  return (hand: _handV * f.groesse, handH: _handH * f.groesse, kopf: (hals + Offset(0, huefte - h.hoch - 14)) * f.groesse);
}

Offset _handV = Offset.zero, _handH = Offset.zero;

void _glied(Canvas c, Offset a, Offset b, double wa, double wb, Paint p) {
  final d = b - a, l = d.distance;
  if (l < 0.01) return;
  final n = Offset(-d.dy / l, d.dx / l);
  c.drawPath(
      Path()
        ..moveTo(a.dx + n.dx * wa / 2, a.dy + n.dy * wa / 2)
        ..lineTo(b.dx + n.dx * wb / 2, b.dy + n.dy * wb / 2)
        ..lineTo(b.dx - n.dx * wb / 2, b.dy - n.dy * wb / 2)
        ..lineTo(a.dx - n.dx * wa / 2, a.dy - n.dy * wa / 2)
        ..close(),
      p);
  c.drawCircle(a, wa / 2, p);
  c.drawCircle(b, wb / 2, p);
}

final _handform = schnitt('M -1.2 -0.6 C -1.6 1.4 -1.4 3.2 -0.9 4.6 L -0.6 8.0 L 0.1 8.2 L 0.3 5.4 L 1.0 7.6 L 1.6 7.2 L 1.2 4.4 C 1.7 4.0 2.2 3.8 3.0 4.6 L 3.5 4.0 C 2.9 2.4 2.0 1.2 1.3 -0.6 Z');

void _hand(Canvas c, Offset o, double w, Paint p) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(-w * math.pi / 180);
  c.drawPath(_handform, p);
  c.restore();
}

void _schuh(Canvas c, Offset o, double w, Puppe f, Paint p) {
  final l = f.schuh, a = f.absatz;
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(-w * math.pi / 180);
  c.drawPath(
      Path()
        ..moveTo(-1.9, -1.2)
        ..lineTo(1.9, -1.2)
        ..cubicTo(2.6, 0.6, l * 0.55, 0.9, l * 0.78, 1.7)
        ..quadraticBezierTo(l * 0.86, 3.0, l * 0.7, 3.2)
        ..lineTo(1.6, 3.2)
        ..lineTo(0.2, 3.2 - a * 0.5)
        ..lineTo(-0.6, 3.2)
        ..lineTo(-2.4, 3.2)
        ..close(),
      p);
  c.restore();
}

/// Der Rock hängt an der Hüfte und fällt über die Knie.
void _rock(Canvas c, Puppe f, Offset Function(Offset) amRumpf, Offset kv, Offset kh, Offset fv, Offset fh, double wehen, double zeit, Paint p) {
  final l = f.rock, b = f.rockbreite, t = (l / (f.schenkel + f.wade)).clamp(0.0, 1.0);
  Offset bei(Offset k, Offset fuss) => t < 0.5 ? Offset.lerp(Offset.zero, k, t * 2)! : Offset.lerp(k, fuss, t * 2 - 1)!;
  final v = bei(kv, fv), h = bei(kh, fh);
  final rechts = math.max(v.dx, h.dx) + b * 0.55, links = math.min(v.dx, h.dx) - b * 0.75 - wehen * l * 0.35;
  final unten = math.max(v.dy, h.dy), flattern = math.sin(zeit * 5) * wehen * 1.6;
  final a = amRumpf(const Offset(4.4, -3)), z = amRumpf(const Offset(-4.8, -3));
  final weg = Path()
    ..moveTo(a.dx, a.dy)
    ..cubicTo(a.dx + b * 0.35, a.dy + l * 0.3, rechts - 1, unten - l * 0.45, rechts, unten);
  // Der Saum in Bögen, wie mit der Schere geschnitten.
  const n = 6;
  for (var i = 1; i <= n; i++) {
    final x = rechts + (links - rechts) * i / n, y = unten - wehen * l * 0.14 * i / n + (i.isOdd ? flattern : 0);
    final xm = rechts + (links - rechts) * (i - 0.5) / n;
    weg.quadraticBezierTo(xm, y + 2.4, x, y);
  }
  weg
    ..cubicTo(links + 2, unten - l * 0.5, z.dx - b * 0.5, z.dy + l * 0.3, z.dx, z.dy)
    ..close();
  c.drawPath(weg, p);
}

/// Der Umhang hängt an den Schultern, unten in Federn, und weht nach hinten.
void _umhang(Canvas c, Puppe f, Offset Function(Offset) amRumpf, double wehen, double zeit, Paint p) {
  final v = amRumpf(f.hals + const Offset(3.4, 3)), h = amRumpf(f.hals + const Offset(-4.4, 1.5));
  final l = f.umhang, w = wehen * 1.05 + math.sin(zeit * 3.1) * 0.05 * (0.3 + wehen);
  Offset saum(double t) {
    // t = 0 vorn, 1 hinten.
    final winkel = 0.1 - (0.34 + w) * t, lang = l * (0.94 + 0.12 * t + 0.05 * math.sin(zeit * 6 + t * 7) * wehen);
    return h + Offset(math.sin(winkel) * lang + (1 - t) * f.umhangbreite * (1 - wehen * 0.7), math.cos(winkel) * lang);
  }

  final weg = Path()
    ..moveTo(v.dx, v.dy)
    ..quadraticBezierTo(v.dx + 1, v.dy + l * 0.4, saum(0).dx, saum(0).dy);
  final n = f.zacken;
  for (var i = 0; i < n; i++) {
    final a = saum((i + 0.5) / n), b = saum((i + 1) / n), innen = Offset.lerp(h, a, 0.84)!;
    weg
      ..quadraticBezierTo(innen.dx, innen.dy, innen.dx, innen.dy)
      ..lineTo(b.dx, b.dy);
  }
  weg
    ..quadraticBezierTo(h.dx - f.umhangbreite * 0.7 - wehen * 6, h.dy + l * 0.25, h.dx, h.dy)
    ..close();
  c.drawPath(weg, p);
}
