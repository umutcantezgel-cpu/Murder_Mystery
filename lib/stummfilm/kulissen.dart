import 'dart:math' as math;
import 'dart:ui';

import 'schatten.dart' show schnitt;

/// Die Bühne ist 400 mal 300 groß, die Schauspieler stehen auf [boden].
const buehne = Size(400, 300);
const boden = 252.0;

/// Ein Filmton: das Licht in der Mitte, der Rand und das Papier davor.
typedef Filmton = ({Color hell, Color rand});

const Map<String, Filmton> filmtoene = {
  'nacht': (hell: Color(0xFFBBD6E4), rand: Color(0xFF2F5F82)),
  'gold': (hell: Color(0xFFFBE3B0), rand: Color(0xFFB4702C)),
  'rot': (hell: Color(0xFFF9B48C), rand: Color(0xFF932C1C)),
  'gruen': (hell: Color(0xFFDDE8B8), rand: Color(0xFF527A46)),
  'rosa': (hell: Color(0xFFFBD5CB), rand: Color(0xFFB0647A)),
  'sepia': (hell: Color(0xFFF6ECD2), rand: Color(0xFF93815A)),
  'lila': (hell: Color(0xFFE2D0EC), rand: Color(0xFF64477F)),
};

/// Womit gezeichnet wird: drei Schichten Papier, je weiter weg, desto heller.
class Papier {
  Papier(Filmton t)
      : hell = t.hell,
        rand = t.rand,
        fern = Color.lerp(t.rand, t.hell, 0.34)!,
        mitte = Color.lerp(t.rand, const Color(0xFF000000), 0.42)!,
        nah = const Color(0xFF0A0708),
        licht = Color.lerp(t.hell, const Color(0xFFFFFFFF), 0.35)!;
  final Color hell, rand, fern, mitte, nah, licht;
}

Paint _f(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;
Paint _s(Color c, double w) => _f(c)
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Der Hintergrund aus Licht: in der Mitte hell, zum Rand dunkel.
void maleHimmel(Canvas c, String name, Papier p) {
  final (mitte, r) = switch (name) {
    'dach' || 'himmel' || 'bruecke' || 'wald' || 'burg' => (const Offset(286, 92), 330.0),
    'keller' || 'kanal' => (const Offset(200, 170), 220.0),
    _ => (const Offset(200, 130), 300.0),
  };
  c.drawRect(Offset.zero & buehne, Paint()..shader = Gradient.radial(mitte, r, [p.hell, Color.lerp(p.hell, p.rand, 0.35)!, p.rand], const [0, 0.45, 1]));
  if (const {'dach', 'himmel', 'bruecke', 'wald', 'burg', 'hafen'}.contains(name)) {
    final z = math.Random(name.length * 7);
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(z.nextDouble() * 400, z.nextDouble() * 130), 0.5 + z.nextDouble() * 0.8, _f(p.licht.withValues(alpha: 0.8)));
    }
    c.drawCircle(mitte, 58, _f(p.licht.withValues(alpha: 0.16)));
    c.drawCircle(mitte, 42, _f(p.licht.withValues(alpha: 0.22)));
    c.drawCircle(mitte, 29, _f(p.licht));
    // Der Mond hat ein Gesicht, sehr leise.
    final m = _s(Color.lerp(p.hell, p.rand, 0.32)!, 1.1);
    c.drawArc(Rect.fromCircle(center: mitte + const Offset(-9, -4), radius: 4), 0.2, 2.6, false, m);
    c.drawArc(Rect.fromCircle(center: mitte + const Offset(9, -4), radius: 4), 0.2, 2.6, false, m);
    c.drawArc(Rect.fromCircle(center: mitte + const Offset(0, 6), radius: 9), 0.5, 2.1, false, m);
  }
}

void _nebel(Canvas c, Papier p, double ab, double staerke) => c.drawRect(
    Rect.fromLTRB(-200, ab, 1500, 300), Paint()..shader = Gradient.linear(Offset(0, ab), const Offset(0, 280), [p.hell.withValues(alpha: 0), p.hell.withValues(alpha: staerke)]));

/// Ein Haus mit Dach und Fenstern, in denen Licht brennt.
void _haus(Canvas c, math.Random z, double x, double w, double h, Color f, Color licht, {double fenster = 0.4, bool giebel = false}) {
  final o = boden - h;
  final p = Path()..moveTo(x, boden + 4);
  p.lineTo(x, o);
  if (giebel) {
    p
      ..lineTo(x - 3, o)
      ..lineTo(x + w * 0.5, o - w * 0.42)
      ..lineTo(x + w + 3, o);
  } else {
    p
      ..lineTo(x - 2, o)
      ..lineTo(x - 2, o - 4)
      ..lineTo(x + w * 0.12, o - 4)
      ..lineTo(x + w * 0.2, o - 16)
      ..lineTo(x + w * 0.8, o - 16)
      ..lineTo(x + w * 0.88, o - 4)
      ..lineTo(x + w + 2, o - 4)
      ..lineTo(x + w + 2, o);
  }
  p
    ..lineTo(x + w, o)
    ..lineTo(x + w, boden + 4)
    ..close();
  c.drawPath(p, _f(f));
  final n = math.max(2, w ~/ 17), schritt = w / n;
  for (var y = o + 10; y < boden - 26; y += 23) {
    for (var i = 0; i < n; i++) {
      final an = z.nextDouble() < fenster;
      final r = Rect.fromLTWH(x + i * schritt + schritt * 0.28, y, schritt * 0.44, 12);
      if (!an) continue;
      c.drawPath(
          Path()
            ..moveTo(r.left, r.bottom)
            ..lineTo(r.left, r.top + 3)
            ..quadraticBezierTo(r.center.dx, r.top - 2, r.right, r.top + 3)
            ..lineTo(r.right, r.bottom)
            ..close(),
          _f(licht));
      c.drawLine(r.topCenter, r.bottomCenter, _s(f, 0.9));
      c.drawLine(r.centerLeft, r.centerRight, _s(f, 0.9));
    }
  }
}

void _kamin(Canvas c, double x, double y, double h, Color f) {
  c.drawRect(Rect.fromLTWH(x, y - h, 11, h + 12), _f(f));
  c.drawRect(Rect.fromLTWH(x - 2, y - h, 15, 4), _f(f));
  c.drawRect(Rect.fromLTWH(x + 1.5, y - h - 7, 3, 7), _f(f));
  c.drawRect(Rect.fromLTWH(x + 6.5, y - h - 9, 3, 9), _f(f));
}

void _baum(Canvas c, math.Random z, double x, double h, Color f) {
  final p = _s(f, h * 0.035);
  void ast(Offset a, double w, double l, int n) {
    final b = a + Offset(math.sin(w) * l, -math.cos(w) * l);
    c.drawLine(a, b, p..strokeWidth = math.max(0.6, l * 0.12));
    if (n == 0) {
      c.drawOval(Rect.fromCenter(center: b, width: l * 0.9, height: l * 0.55), _f(f.withValues(alpha: 0.96)));
      return;
    }
    ast(b, w - 0.35 - z.nextDouble() * 0.35, l * 0.7, n - 1);
    ast(b, w + 0.3 + z.nextDouble() * 0.4, l * 0.72, n - 1);
  }

  ast(Offset(x, boden + 6), (z.nextDouble() - 0.5) * 0.2, h * 0.36, 5);
}

void _laterne(Canvas c, double x, Papier p, {double h = 118}) {
  final o = boden - h;
  c.drawCircle(Offset(x, o + 10), 34, _f(p.licht.withValues(alpha: 0.2)));
  c.drawCircle(Offset(x, o + 10), 19, _f(p.licht.withValues(alpha: 0.35)));
  c.drawPath(schnitt('M ${x - 2} ${boden + 4} L ${x - 1.4} ${o + 20} L ${x + 1.4} ${o + 20} L ${x + 2} ${boden + 4} Z'), _f(p.nah));
  c.drawPath(schnitt('M ${x - 6} ${boden + 4} L ${x - 3} ${boden - 12} L ${x + 3} ${boden - 12} L ${x + 6} ${boden + 4} Z'), _f(p.nah));
  c.drawPath(schnitt('M ${x - 5} ${o + 20} L ${x - 8} ${o + 3} L ${x + 8} ${o + 3} L ${x + 5} ${o + 20} Z M ${x - 3.4} ${o + 18} L ${x - 5.6} ${o + 5} L ${x + 5.6} ${o + 5} L ${x + 3.4} ${o + 18} Z M ${x - 9} ${o + 3} L $x ${o - 7} L ${x + 9} ${o + 3} Z O $x ${o - 8} 2'), _f(p.nah));
}

/// Ein gerafftes Stück Vorhang.
void _vorhang(Canvas c, double x, double w, double h, Color f, {bool rechts = false}) {
  c.save();
  c.translate(x, 0);
  if (rechts) c.scale(-1, 1);
  c.drawPath(schnitt('M -4 -10 L $w -10 C ${w * 0.95} ${h * 0.3} ${w * 0.5} ${h * 0.5} ${w * 0.32} ${h * 0.62} C ${w * 0.5} ${h * 0.75} ${w * 0.55} ${h * 0.9} ${w * 0.6} $h L -4 $h Z'), _f(f));
  for (var i = 1; i < 4; i++) {
    c.drawPath(schnitt('M ${w * i * 0.22} -8 C ${w * i * 0.2} ${h * 0.3} ${w * i * 0.1} ${h * 0.5} ${w * i * 0.07} ${h * 0.6}'), _s(const Color(0x22FFFFFF), 0.8));
  }
  c.restore();
}

void _zahnrad(Canvas c, Offset m, double r, double w, Color f, {int zaehne = 12, int speichen = 5}) {
  c.save();
  c.translate(m.dx, m.dy);
  c.rotate(w);
  final p = Path()..fillType = PathFillType.evenOdd;
  for (var i = 0; i < zaehne; i++) {
    final a = i * 2 * math.pi / zaehne, b = math.pi / zaehne;
    Offset o(double r, double w) => Offset(math.cos(w) * r, math.sin(w) * r);
    final q = [o(r * 0.88, a - b * 0.55), o(r * 1.04, a - b * 0.34), o(r * 1.04, a + b * 0.34), o(r * 0.88, a + b * 0.55)];
    i == 0 ? p.moveTo(q[0].dx, q[0].dy) : p.lineTo(q[0].dx, q[0].dy);
    for (final x in q.skip(1)) {
      p.lineTo(x.dx, x.dy);
    }
  }
  p
    ..close()
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.7));
  c.drawPath(p, _f(f));
  for (var i = 0; i < speichen; i++) {
    final a = i * 2 * math.pi / speichen;
    c.drawLine(Offset.zero, Offset(math.cos(a) * r * 0.74, math.sin(a) * r * 0.74), _s(f, r * 0.11));
  }
  c.drawCircle(Offset.zero, r * 0.2, _f(f));
  c.restore();
}

/// Ob die ferne Schicht von selbst zieht (Fahrt), in Bildbreiten je Schlag.
double zug(String name) => switch (name) { 'zug' => 0.42, 'himmel' => 0.1, _ => 0 };

/// Die ferne Schicht über [breite] Bilder.
void maleFern(Canvas c, String name, Papier p) {
  final z = math.Random(name.hashCode & 0xff), f = p.fern, fenster = p.licht.withValues(alpha: 0.75);
  switch (name) {
    case 'dach' || 'bruecke' || 'gasse' || 'hafen' || 'turm':
      if (name == 'turm') return;
      final tief = name == 'dach' ? 70.0 : 0.0;
      c.save();
      c.translate(0, tief);
      for (var x = -40.0; x < 1000;) {
        final w = 34 + z.nextDouble() * 34;
        _haus(c, z, x, w, 70 + z.nextDouble() * 62, f, fenster, fenster: 0.25, giebel: z.nextBool());
        x += w - 1;
      }
      c.restore();
      // Der hohe Turm der Stadt, durchbrochen wie Spitze.
      for (final x in const [118.0, 640.0]) {
        final o = 58.0 + tief * 0.5;
        c.drawPath(schnitt('M ${x - 17} 262 L ${x - 15} ${o + 92} L ${x - 11} ${o + 88} L ${x - 9} ${o + 50} L ${x - 6} ${o + 46} L $x ${o - 18} L ${x + 6} ${o + 46} L ${x + 9} ${o + 50} L ${x + 11} ${o + 88} L ${x + 15} ${o + 92} L ${x + 17} 262 Z'), _f(f));
        for (var i = 0; i < 4; i++) {
          c.drawPath(schnitt('M ${x - 2.4} ${o + 62 + i * 16} L ${x - 2.4} ${o + 54 + i * 16} L $x ${o + 50 + i * 16} L ${x + 2.4} ${o + 54 + i * 16} L ${x + 2.4} ${o + 62 + i * 16} Z'), _f(p.hell.withValues(alpha: 0.7)));
        }
        c.drawCircle(Offset(x, o - 20), 2, _f(f));
      }
    case 'salon' || 'oper' || 'gericht' || 'atelier':
      for (var x = 34.0; x < 1000; x += 108) {
        final o = name == 'atelier' ? 40.0 : 56.0;
        c.drawPath(schnitt('M $x 232 L $x ${o + 34} C $x ${o - 6} ${x + 58} ${o - 6} ${x + 58} ${o + 34} L ${x + 58} 232 Z'), _f(p.licht.withValues(alpha: 0.55)));
        final s = _s(f, 2.2);
        c.drawLine(Offset(x + 29, o + 4), Offset(x + 29, 232), s);
        for (var y = o + 40; y < 230; y += 38) {
          c.drawLine(Offset(x, y), Offset(x + 58, y), s);
        }
        c.drawPath(schnitt('M $x 232 L $x ${o + 34} C $x ${o - 6} ${x + 58} ${o - 6} ${x + 58} ${o + 34} L ${x + 58} 232'), _s(f, 3.4));
      }
      c.drawRect(const Rect.fromLTRB(-100, 232, 1100, 300), _f(f));
    case 'museum':
      for (var x = -20.0; x < 1000; x += 92) {
        c.drawPath(schnitt('M $x 240 L ${x + 2} 78 L ${x + 18} 78 L ${x + 20} 240 Z M ${x - 4} 78 L ${x - 6} 66 L ${x + 26} 66 L ${x + 24} 78 Z'), _f(f));
        c.drawPath(schnitt('M ${x + 20} 66 C ${x + 30} 22 ${x + 62} 22 ${x + 72} 66 L ${x + 92} 66 L ${x + 92} -10 L ${x + 20} -10 Z'), _f(f));
      }
      c.drawRect(const Rect.fromLTRB(-100, 238, 1100, 300), _f(f));
    case 'bahnhof':
      for (var x = -60.0; x < 1000; x += 210) {
        c.drawPath(schnitt('M $x 240 L $x 120 C $x 10 ${x + 210} 10 ${x + 210} 120 L ${x + 210} 240'), _s(f, 5));
        for (var i = 1; i < 6; i++) {
          final a = math.pi * i / 6;
          c.drawLine(Offset(x + 105, 118), Offset(x + 105 - math.cos(a) * 102, 118 - math.sin(a) * 80), _s(f, 1.6));
        }
        c.drawLine(Offset(x, 118), Offset(x + 210, 118), _s(f, 3));
        for (var i = 1; i < 10; i++) {
          c.drawLine(Offset(x + i * 21, 118), Offset(x + i * 21, 240), _s(f.withValues(alpha: 0.6), 1.2));
        }
      }
      c.drawRect(const Rect.fromLTRB(-100, 226, 1100, 300), _f(f));
    case 'zug':
      // Hügel, Bäume und Telegrafenstangen ziehen vorbei. Wiederholt sich nach 800.
      for (final ab in const [0.0, 800.0]) {
        c.drawPath(schnitt('M ${ab - 2} 300 L ${ab - 2} 196 C ${ab + 90} 150 ${ab + 170} 176 ${ab + 250} 190 C ${ab + 340} 206 ${ab + 420} 140 ${ab + 520} 158 C ${ab + 620} 176 ${ab + 700} 214 ${ab + 802} 196 L ${ab + 802} 300 Z'), _f(f));
        final z2 = math.Random(4);
        for (var i = 0; i < 9; i++) {
          final x = ab + 40 + i * 86 + z2.nextDouble() * 30, h = 26 + z2.nextDouble() * 22;
          c.drawPath(schnitt('M ${x - 2} 214 L ${x - 1} ${206 - h * 0.2} L ${x - 11} ${206 - h * 0.2} L $x ${206 - h} L ${x + 11} ${206 - h * 0.2} L ${x + 1} ${206 - h * 0.2} L ${x + 2} 214 Z'), _f(f));
        }
      }
    case 'prater':
      for (var x = -30.0; x < 1000; x += 46) {
        final h = 40 + z.nextDouble() * 34;
        c.drawOval(Rect.fromCenter(center: Offset(x, 214 - h * 0.4), width: 70, height: h * 1.5), _f(f));
      }
      c.drawRect(const Rect.fromLTRB(-100, 210, 1100, 300), _f(f));
      // Zelte und eine Kuppel.
      for (final x in const [40.0, 330.0, 560.0, 820.0]) {
        c.drawPath(schnitt('M ${x - 44} 236 L ${x - 40} 190 L $x 142 L ${x + 40} 190 L ${x + 44} 236 Z M ${x - 1} 142 L ${x - 1} 128 L ${x + 14} 133 L $x 138 Z'), _f(Color.lerp(f, p.mitte, 0.4)!));
      }
    case 'wald':
      for (var x = -30.0; x < 1000; x += 40) {
        _baum(c, z, x + z.nextDouble() * 20, 150 + z.nextDouble() * 60, f);
      }
      c.drawRect(const Rect.fromLTRB(-100, 236, 1100, 300), _f(f));
    case 'burg':
      c.drawPath(schnitt('M -100 300 L -100 220 C 0 190 60 210 120 180 C 150 160 170 170 200 150 L 330 150 C 380 180 420 200 520 214 C 700 236 900 210 1100 226 L 1100 300 Z'), _f(f));
      // Das Schloss des Grafen, mit zwei Ohren.
      final d = Color.lerp(f, p.mitte, 0.5)!;
      c.drawPath(schnitt('M 196 156 L 196 96 L 190 96 L 190 88 L 196 88 L 206 42 L 216 88 L 222 88 L 222 96 L 216 96 L 216 112 L 248 112 L 248 74 L 242 74 L 242 66 L 250 66 L 262 30 L 274 66 L 282 66 L 282 74 L 276 74 L 276 112 L 308 112 L 308 90 L 302 90 L 302 82 L 308 82 L 318 40 L 328 82 L 334 82 L 334 90 L 328 90 L 328 156 Z'), _f(d));
      for (final (x, y) in const [(206.0, 104.0), (262.0, 84.0), (318.0, 98.0), (238.0, 126.0), (286.0, 126.0)]) {
        c.drawPath(schnitt('M ${x - 3} ${y + 8} L ${x - 3} $y C ${x - 3} ${y - 5} ${x + 3} ${y - 5} ${x + 3} $y L ${x + 3} ${y + 8} Z'), _f(p.licht));
      }
    case 'keller' || 'kanal':
      for (var x = -70.0; x < 1000; x += 140) {
        c.drawPath(schnitt('M $x -10 L ${x + 140} -10 L ${x + 140} 250 L ${x + 126} 250 L ${x + 126} 130 C ${x + 126} 40 ${x + 14} 40 ${x + 14} 130 L ${x + 14} 250 L $x 250 Z'), _f(f));
      }
    case 'himmel':
      // Wolken aus Seidenpapier, wiederholen sich nach 800.
      for (final ab in const [0.0, 800.0]) {
        for (final (x, y, g) in const [(60.0, 96.0, 1.0), (250.0, 176.0, 1.5), (430.0, 70.0, 0.8), (600.0, 150.0, 1.2), (740.0, 220.0, 1.4)]) {
          for (final (dx, dy, r) in const [(-34.0, 6.0, 16.0), (-14.0, -4.0, 22.0), (12.0, -8.0, 26.0), (36.0, 4.0, 18.0), (0.0, 8.0, 24.0)]) {
            c.drawCircle(Offset(ab + x + dx * g, y + dy * g), r * g, _f(Color.lerp(p.hell, f, 0.35)!.withValues(alpha: 0.9)));
          }
        }
      }
  }
}

/// Die mittlere Schicht.
void maleMitte(Canvas c, String name, Papier p) {
  final z = math.Random((name.hashCode & 0xff) + 1), f = p.mitte;
  _nebel(c, p, 120, 0.5);
  switch (name) {
    case 'dach':
      for (var x = -30.0; x < 1300;) {
        final w = 90 + z.nextDouble() * 70, h = 26 + z.nextDouble() * 40, o = boden - h;
        c.drawPath(schnitt('M $x 300 L $x ${o + 18} L ${x + w * 0.24} $o L ${x + w * 0.76} $o L ${x + w} ${o + 18} L ${x + w} 300 Z'), _f(f));
        _kamin(c, x + w * 0.3, o, 16 + z.nextDouble() * 12, f);
        if (z.nextBool()) {
          final g = x + w * 0.62;
          c.drawPath(schnitt('M ${g - 10} ${o + 14} L ${g - 10} ${o - 2} L $g ${o - 11} L ${g + 10} ${o - 2} L ${g + 10} ${o + 14} Z'), _f(f));
          c.drawRect(Rect.fromLTWH(g - 5, o, 10, 9), _f(p.licht));
        }
        x += w + 4;
      }
    case 'gasse':
      // Etwas heller als sonst, damit sich die Leute davor abheben.
      final f = Color.lerp(p.fern, p.mitte, 0.5)!;
      for (var x = -50.0; x < 1300;) {
        final w = 74 + z.nextDouble() * 44;
        _haus(c, z, x, w, 128 + z.nextDouble() * 70, f, p.licht, fenster: 0.34, giebel: z.nextInt(3) == 0);
        // Unten ein Laden oder ein Tor.
        final t = x + w * 0.5;
        if (z.nextBool()) {
          c.drawPath(schnitt('M ${t - 20} 252 L ${t - 20} 222 L ${t + 20} 222 L ${t + 20} 252 Z M ${t - 25} 222 L ${t - 21} 212 L ${t + 21} 212 L ${t + 25} 222 Z'), _f(p.licht.withValues(alpha: 0.85)));
          for (var i = 0; i < 5; i++) {
            c.drawPath(schnitt('M ${t - 25 + i * 10} 212 L ${t - 25 + i * 10} 224 Q ${t - 20 + i * 10} 229 ${t - 15 + i * 10} 224 L ${t - 15 + i * 10} 212 Z'), _f(i.isEven ? f : Color.lerp(f, p.fern, 0.5)!));
          }
        } else {
          c.drawPath(schnitt('M ${t - 11} 252 L ${t - 11} 220 C ${t - 11} 206 ${t + 11} 206 ${t + 11} 220 L ${t + 11} 252 Z'), _f(p.nah.withValues(alpha: 0.7)));
        }
        x += w + 1;
      }
    case 'hafen':
      c.drawRect(const Rect.fromLTRB(-100, 226, 1300, 300), _f(f));
      for (final x in const [90.0, 420.0, 780.0]) {
        // Ladekräne mit langen Hälsen.
        c.drawPath(schnitt('M ${x - 16} 230 L ${x - 6} 150 L ${x + 6} 150 L ${x + 16} 230 L ${x + 11} 230 L ${x + 3} 158 L ${x - 3} 158 L ${x - 11} 230 Z M ${x - 14} 150 L ${x - 14} 132 L ${x + 12} 132 L ${x + 90} 74 L ${x + 93} 77 L ${x + 14} 146 L ${x + 14} 150 Z'), _f(f));
        c.drawLine(Offset(x + 91, 76), Offset(x + 91, 126), _s(f, 1.2));
        c.drawPath(schnitt('M ${x + 88} 126 L ${x + 94} 126 C ${x + 96} 136 ${x + 86} 138 ${x + 86} 131'), _s(f, 1.8));
      }
      for (var x = 230.0; x < 1200; x += 330) {
        // Ein Schleppkahn.
        c.drawPath(schnitt('M ${x - 70} 220 L ${x + 74} 214 L ${x + 58} 236 L ${x - 58} 236 Z M ${x - 40} 220 L ${x - 40} 200 L ${x - 6} 200 L ${x - 6} 218 Z M ${x - 30} 200 L ${x - 28} 178 L ${x - 18} 178 L ${x - 16} 200 Z'), _f(p.nah.withValues(alpha: 0.75)));
        c.drawCircle(Offset(x - 22, 210), 3.4, _f(p.licht));
      }
    case 'bruecke':
      for (var x = -100.0; x < 1300; x += 170) {
        c.drawPath(schnitt('M $x 212 L ${x + 170} 212 L ${x + 170} 300 L ${x + 152} 300 C ${x + 150} 226 ${x + 20} 226 ${x + 18} 300 L $x 300 Z'), _f(f));
      }
      c.drawRect(const Rect.fromLTRB(-100, 206, 1300, 214), _f(f));
    case 'salon':
      c.drawRect(const Rect.fromLTRB(-100, 240, 1300, 300), _f(f));
      for (var x = 8.0; x < 1300; x += 216) {
        c.drawPath(schnitt('M $x 246 L ${x + 3} 62 L ${x + 15} 62 L ${x + 18} 246 Z M ${x - 5} 62 C ${x - 5} 52 ${x + 23} 52 ${x + 23} 62 Z M ${x - 4} 246 L ${x - 2} 236 L ${x + 20} 236 L ${x + 22} 246 Z'), _f(f));
      }
      for (var x = 116.0; x < 1300; x += 216) {
        _luster(c, x, 66, f, p);
      }
      c.drawPath(schnitt('M -100 -10 L 1300 -10 L 1300 20 ${[for (var x = 1246.0; x > -100; x -= 54) 'Q ${x + 27} 44 $x 20'].join(' ')} L -100 20 Z'), _f(f));
    case 'oper':
      c.drawRect(const Rect.fromLTRB(-100, 244, 1300, 300), _f(f));
      // Logen.
      for (var x = -40.0; x < 1300; x += 96) {
        for (final y in const [56.0, 118.0]) {
          c.drawPath(schnitt('M $x ${y + 34} C ${x + 10} ${y + 50} ${x + 78} ${y + 50} ${x + 88} ${y + 34} L ${x + 88} ${y + 26} L $x ${y + 26} Z'), _f(f));
          c.drawPath(schnitt('M $x ${y + 26} L $x ${y - 14} L ${x + 5} ${y - 14} L ${x + 5} ${y + 26} Z'), _f(f));
          for (var i = 0; i < 3; i++) {
            c.drawCircle(Offset(x + 24 + i * 20, y + 18 - (i == 1 ? 3 : 0)), 5.4, _f(f));
          }
        }
      }
    case 'gericht':
      c.drawRect(const Rect.fromLTRB(-100, 244, 1300, 300), _f(f));
      c.drawPath(schnitt('M 250 250 L 250 176 L 244 176 L 244 168 L 392 168 L 392 176 L 386 176 L 386 250 Z'), _f(f));
      c.drawPath(schnitt('M 294 168 L 294 92 L 318 74 L 342 92 L 342 168 Z M 302 160 L 302 98 L 318 86 L 334 98 L 334 160 Z'), _f(f));
      // Die Waage.
      c.drawPath(schnitt('M 317 150 L 317 106 L 319 106 L 319 150 Z M 304 110 L 332 110 L 332 112 L 304 112 Z M 300 126 Q 305 134 310 126 Z M 326 126 Q 331 134 336 126 Z'), _f(p.nah));
      for (var x = -20.0; x < 200; x += 60) {
        c.drawPath(schnitt('M $x 250 L $x 214 L ${x + 50} 214 L ${x + 50} 250 L ${x + 45} 250 L ${x + 45} 226 L ${x + 5} 226 L ${x + 5} 250 Z'), _f(f));
      }
    case 'atelier':
      c.drawRect(const Rect.fromLTRB(-100, 244, 1300, 300), _f(f));
      // Ein Tisch mit Licht von unten, darüber hängen Figuren an Fäden.
      for (var x = 120.0; x < 1300; x += 420) {
        c.drawPath(schnitt('M ${x - 84} 192 L ${x + 84} 192 L ${x + 84} 200 L ${x + 74} 200 L ${x + 78} 250 L ${x + 70} 250 L ${x + 64} 200 L ${x - 64} 200 L ${x - 70} 250 L ${x - 78} 250 L ${x - 74} 200 L ${x - 84} 200 Z'), _f(f));
        c.drawPath(schnitt('M ${x - 50} 191 L ${x + 50} 191 L ${x + 76} 96 L ${x - 76} 96 Z'), _f(p.licht.withValues(alpha: 0.22)));
        for (var i = -2; i < 3; i++) {
          c.drawLine(Offset(x + i * 30, -10), Offset(x + i * 30, 70 + (i.abs() * 9)), _s(f, 0.8));
        }
      }
    case 'museum':
      c.drawRect(const Rect.fromLTRB(-100, 242, 1300, 300), _f(f));
      for (var x = 40.0; x < 1300; x += 150) {
        final n = (x ~/ 150) % 3;
        c.drawPath(schnitt('M ${x - 20} 246 L ${x - 17} 196 L ${x - 22} 196 L ${x - 22} 190 L ${x + 22} 190 L ${x + 22} 196 L ${x + 17} 196 L ${x + 20} 246 Z'), _f(f));
        if (n == 0) c.drawPath(schnitt('M ${x - 10} 190 C ${x - 22} 170 ${x - 14} 150 ${x - 6} 146 L ${x - 6} 138 L ${x - 9} 134 L ${x + 9} 134 L ${x + 6} 138 L ${x + 6} 146 C ${x + 14} 150 ${x + 22} 170 ${x + 10} 190 Z M ${x - 14} 150 C ${x - 26} 146 ${x - 26} 166 ${x - 15} 166 L ${x - 15} 163 C ${x - 22} 163 ${x - 22} 150 ${x - 13} 153 Z M ${x + 14} 150 C ${x + 26} 146 ${x + 26} 166 ${x + 15} 166 L ${x + 15} 163 C ${x + 22} 163 ${x + 22} 150 ${x + 13} 153 Z'), _f(f));
        if (n == 1) c.drawPath(schnitt('M ${x - 14} 190 C ${x - 14} 174 ${x - 6} 172 ${x - 5} 166 C ${x - 12} 158 ${x - 10} 142 $x 141 C ${x + 10} 142 ${x + 10} 150 ${x + 9} 152 L ${x + 13} 158 L ${x + 9} 160 C ${x + 9} 168 ${x + 5} 168 ${x + 5} 170 C ${x + 8} 176 ${x + 14} 178 ${x + 14} 190 Z'), _f(f));
        if (n == 2) {
          c.drawPath(schnitt('M ${x - 20} 190 L ${x - 20} 144 L ${x + 20} 144 L ${x + 20} 190 Z'), _f(p.licht.withValues(alpha: 0.4)));
          c.drawPath(schnitt('M ${x - 20} 190 L ${x - 20} 144 L ${x + 20} 144 L ${x + 20} 190'), _s(f, 2.4));
          c.drawPath(schnitt('M ${x - 9} 188 L ${x - 11} 172 L ${x - 5} 178 L $x 168 L ${x + 5} 178 L ${x + 11} 172 L ${x + 9} 188 Z'), _f(p.nah));
        }
      }
    case 'bahnhof':
      c.drawRect(const Rect.fromLTRB(-100, 238, 1300, 300), _f(f));
      for (var x = 20.0; x < 1300; x += 250) {
        c.drawPath(schnitt('M ${x - 5} 244 L ${x - 3} 66 L ${x + 3} 66 L ${x + 5} 244 Z M ${x - 34} 66 C ${x - 14} 66 ${x - 4} 80 ${x - 3} 96 L ${x + 3} 96 C ${x + 4} 80 ${x + 14} 66 ${x + 34} 66 Z'), _f(f));
      }
      for (final x in const [146.0, 646.0]) {
        c.drawLine(Offset(x, -10), Offset(x, 60), _s(f, 3));
        c.drawCircle(Offset(x, 80), 23, _f(f));
        c.drawCircle(Offset(x, 80), 19, _f(p.licht));
        c.drawLine(Offset(x, 80), Offset(x, 66), _s(p.nah, 2.4));
        c.drawLine(Offset(x, 80), Offset(x + 9, 85), _s(p.nah, 2.4));
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          c.drawCircle(Offset(x + math.cos(a) * 15.5, 80 + math.sin(a) * 15.5), 1, _f(p.nah));
        }
      }
    case 'prater':
      c.drawRect(const Rect.fromLTRB(-100, 238, 1300, 300), _f(f));
      for (final x in const [250.0, 720.0]) {
        // Ein Karussell.
        c.drawPath(schnitt('M ${x - 62} 184 C ${x - 40} 150 ${x - 14} 142 $x 126 C ${x + 14} 142 ${x + 40} 150 ${x + 62} 184 Z ${[for (var i = 0; i < 6; i++) 'M ${x - 62 + i * 20.7} 183 Q ${x - 51.6 + i * 20.7} 198 ${x - 41.3 + i * 20.7} 183 Z'].join(' ')} M ${x - 58} 244 L ${x - 58} 234 L ${x + 58} 234 L ${x + 58} 244 Z M ${x - 5} 236 L ${x - 5} 184 L ${x + 5} 184 L ${x + 5} 236 Z'), _f(f));
        for (var i = -2; i < 3; i++) {
          if (i == 0) continue;
          final hx = x + i * 23.0, hy = 214 + (i.isEven ? 5 : -3);
          c.drawLine(Offset(hx, 186), Offset(hx, 236), _s(f, 1.4));
          c.drawPath(schnitt('M ${hx - 11} ${hy + 3} C ${hx - 8} ${hy - 6} ${hx + 2} ${hy - 4} ${hx + 5} ${hy - 6} L ${hx + 7} ${hy - 14} L ${hx + 14} ${hy - 9} L ${hx + 12} ${hy - 6} L ${hx + 9} ${hy - 8} C ${hx + 9} $hy ${hx + 8} ${hy + 4} ${hx + 13} ${hy + 10} L ${hx + 10} ${hy + 11} L ${hx + 4} ${hy + 5} L ${hx - 6} ${hy + 5} L ${hx - 10} ${hy + 13} L ${hx - 13} ${hy + 12} Z'), _f(p.nah.withValues(alpha: 0.85)));
        }
      }
    case 'wald':
      for (var x = -20.0; x < 1300; x += 104) {
        _baum(c, z, x + z.nextDouble() * 34, 210 + z.nextDouble() * 60, f);
      }
      c.drawRect(const Rect.fromLTRB(-100, 244, 1300, 300), _f(f));
      for (final (x, y) in const [(64.0, 118.0), (352.0, 96.0), (610.0, 130.0)]) {
        c.drawCircle(Offset(x - 4, y), 2.6, _f(p.licht));
        c.drawCircle(Offset(x + 4, y), 2.6, _f(p.licht));
        c.drawCircle(Offset(x - 4, y), 1.1, _f(p.nah));
        c.drawCircle(Offset(x + 4, y), 1.1, _f(p.nah));
      }
    case 'burg':
      c.drawPath(schnitt('M -100 300 L -100 236 L 1300 236 L 1300 300 Z ${[for (var x = -90.0; x < 1300; x += 34) 'M $x 238 L $x 220 L ${x + 20} 220 L ${x + 20} 238 Z'].join(' ')}'), _f(f));
    case 'turm':
      // Das große Zifferblatt von innen, das Licht kommt durch das Milchglas.
      c.drawCircle(const Offset(236, 118), 92, _f(p.licht.withValues(alpha: 0.7)));
      c.drawCircle(const Offset(236, 118), 92, _s(f, 7));
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6, u = Offset(math.cos(a), math.sin(a));
        c.drawLine(const Offset(236, 118) + u * 72, const Offset(236, 118) + u * 86, _s(f, i % 3 == 0 ? 6 : 3));
      }
      c.drawRect(const Rect.fromLTRB(-100, 244, 1300, 300), _f(f));
      for (final x in const [30.0, 400.0]) {
        c.drawPath(schnitt('M ${x - 8} 250 L ${x - 8} -10 L ${x + 8} -10 L ${x + 8} 250 Z'), _f(f));
      }
    case 'keller':
      c.drawRect(const Rect.fromLTRB(-100, 246, 1300, 300), _f(f));
      for (var x = 0.0; x < 1300; x += 46) {
        // Regale voller kleiner Kästchen, in jedem eine Stimme.
        if ((x ~/ 46) % 5 == 4) continue;
        for (var y = 118.0; y < 240; y += 26) {
          c.drawRect(Rect.fromLTWH(x, y + 22, 45, 3), _f(f));
          for (var i = 0; i < 3; i++) {
            final h = 9 + z.nextInt(9).toDouble();
            c.drawRect(Rect.fromLTWH(x + 3 + i * 14, y + 22 - h, 11, h), _f(f));
            if (z.nextInt(4) == 0) c.drawCircle(Offset(x + 8.5 + i * 14, y + 22 - h / 2), 1.5, _f(p.licht));
          }
        }
      }
    case 'kanal':
      c.drawRect(const Rect.fromLTRB(-100, 240, 1300, 300), _f(f));
      for (var x = 60.0; x < 1300; x += 260) {
        c.drawPath(schnitt('M $x 252 L $x 60 M ${x + 18} 252 L ${x + 18} 60 ${[for (var y = 70.0; y < 250; y += 15) 'M $x $y L ${x + 18} $y'].join(' ')}'), _s(f, 2.4));
        c.drawCircle(Offset(x + 120, 150), 24, _f(f));
        c.drawCircle(Offset(x + 120, 150), 18, _f(p.nah.withValues(alpha: 0.7)));
      }
    case 'zug':
      // Die Wagendächer, auf denen man läuft.
      break;
    case 'himmel':
      for (var x = 20.0; x < 1300; x += 330) {
        for (final (dx, dy, r) in const [(-46.0, 8.0, 20.0), (-20.0, -4.0, 28.0), (14.0, -8.0, 32.0), (46.0, 6.0, 22.0), (0.0, 12.0, 30.0)]) {
          c.drawCircle(Offset(x + dx, 268 + dy), r, _f(f.withValues(alpha: 0.9)));
        }
      }
  }
}

void _luster(Canvas c, double x, double y, Color f, Papier p) {
  c.drawLine(Offset(x, -10), Offset(x, y - 10), _s(f, 1.6));
  c.drawPath(schnitt('M ${x - 30} $y Q $x ${y + 26} ${x + 30} $y Q $x ${y + 14} ${x - 30} $y Z M ${x - 18} ${y - 8} Q $x ${y + 8} ${x + 18} ${y - 8} Q $x ${y + 1} ${x - 18} ${y - 8} Z M ${x - 1.4} ${y - 14} L ${x + 1.4} ${y - 14} L ${x + 3} ${y + 18} L $x ${y + 26} L ${x - 3} ${y + 18} Z'), _f(f));
  for (final (dx, dy) in const [(-30.0, 0.0), (-16.0, 5.0), (0.0, -14.0), (16.0, 5.0), (30.0, 0.0)]) {
    c.drawCircle(Offset(x + dx, y + dy - 7), 7, _f(p.licht.withValues(alpha: 0.4)));
    c.drawOval(Rect.fromCenter(center: Offset(x + dx, y + dy - 6), width: 3, height: 6), _f(p.licht));
  }
}

/// Was sich in der Kulisse selbst bewegt: [t] in Schlägen des Films.
void maleBewegt(Canvas c, String name, Papier p, double t) {
  switch (name) {
    case 'prater':
      const m = Offset(94, 128);
      const r = 92.0;
      final f = Color.lerp(p.fern, p.mitte, 0.6)!, w = t * 0.05;
      c.drawPath(schnitt('M 60 244 L 91 128 L 97 128 L 128 244 L 121 244 L 94 142 L 67 244 Z'), _f(f));
      c.drawCircle(m, r, _s(f, 2.4));
      c.drawCircle(m, r * 0.86, _s(f, 1.2));
      for (var i = 0; i < 15; i++) {
        final a = w + i * 2 * math.pi / 15, u = Offset(math.cos(a), math.sin(a));
        c.drawLine(m, m + u * r, _s(f, 0.8));
        final g = m + u * r;
        c.drawRect(Rect.fromLTWH(g.dx - 7, g.dy + 1, 14, 9), _f(f));
        c.drawRect(Rect.fromLTWH(g.dx - 5, g.dy + 3, 4, 3.4), _f(p.licht));
        c.drawRect(Rect.fromLTWH(g.dx + 1, g.dy + 3, 4, 3.4), _f(p.licht));
      }
    case 'turm':
      final f = p.mitte;
      _zahnrad(c, const Offset(96, 196), 46, t * 0.09, f, zaehne: 18);
      _zahnrad(c, const Offset(158, 226), 25, -t * 0.166 + 0.1, f, zaehne: 10);
      _zahnrad(c, const Offset(342, 206), 38, -t * 0.12, f, zaehne: 15, speichen: 6);
      _zahnrad(c, const Offset(70, 60), 30, -t * 0.14, f, zaehne: 12);
      // Pendel und Zeiger.
      final a = math.sin(t * math.pi / 2) * 0.24;
      c.drawLine(const Offset(300, -10), Offset(300 + math.sin(a) * 214, math.cos(a) * 214 - 10), _s(f, 3));
      c.drawCircle(Offset(300 + math.sin(a) * 214, math.cos(a) * 214 - 10), 15, _f(f));
      for (final (l, w, b) in [(76.0, t * 0.02, 4.0), (50.0, t * 0.002 + 4.2, 6.0)]) {
        c.drawLine(const Offset(236, 118), Offset(236 + math.cos(w - 1.57) * l, 118 + math.sin(w - 1.57) * l), _s(p.nah, b));
      }
    case 'hafen' || 'bruecke' || 'kanal':
      final y0 = name == 'hafen' ? 262.0 : name == 'bruecke' ? 270.0 : 276.0;
      for (var i = 0; i < 9; i++) {
        final x = (i * 53 + math.sin(t * 0.5 + i) * 9) % 420 - 10, y = y0 + (i % 4) * 9;
        c.drawLine(Offset(x, y), Offset(x + 22 + 8 * math.sin(t * 0.7 + i * 2), y), _s(p.licht.withValues(alpha: 0.5), 1.4));
      }
    case 'zug':
      // Telegrafenstangen huschen vorbei.
      for (var i = 0; i < 3; i++) {
        final x = 470 - ((t * 190 + i * 230) % 690);
        c.drawPath(schnitt('M ${x - 2} 300 L ${x - 1.4} 96 L ${x + 1.4} 96 L ${x + 2} 300 Z M ${x - 14} 104 L ${x + 14} 104 L ${x + 14} 107 L ${x - 14} 107 Z M ${x - 10} 116 L ${x + 10} 116 L ${x + 10} 118.6 L ${x - 10} 118.6 Z'), _f(p.mitte));
      }
  }
}

/// Der Boden und was ganz vorn steht.
void maleNah(Canvas c, String name, Papier p) {
  final f = p.nah, z = math.Random((name.hashCode & 0xff) + 2);
  switch (name) {
    case 'dach':
      c.drawPath(schnitt('M -100 300 L -100 252 L 1300 252 L 1300 300 Z ${[for (var x = -96.0; x < 1300; x += 9) 'O $x 252 3.4'].join(' ')}'), _f(f));
      for (var y = 262.0; y < 300; y += 11) {
        for (var x = -96.0 + (y ~/ 11).isOdd.hashCode % 2 * 4.5; x < 1300; x += 9) {
          c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: 4.2), 0, math.pi, false, _s(p.fern.withValues(alpha: 0.32), 0.7));
        }
      }
      for (final x in const [24.0, 330.0, 560.0, 850.0]) {
        _kamin(c, x, 252, 34, f);
      }
      // Die Wetterfahne.
      c.drawPath(schnitt('M 429 252 L 429 176 L 431 176 L 431 252 Z M 412 184 L 450 184 L 456 187 L 450 190 L 412 190 L 406 194 L 408 187 L 406 180 Z M 420 176 C 416 166 422 160 428 162 L 430 154 L 434 160 L 440 160 C 438 164 440 168 446 164 C 448 172 440 178 434 176 Z'), _f(f));
    case 'gasse':
      c.drawRect(const Rect.fromLTRB(-100, 252, 1300, 300), _f(f));
      for (var y = 258.0; y < 300; y += 9) {
        for (var x = -96.0 + (y % 2) * 8; x < 1300; x += 17) {
          c.drawArc(Rect.fromLTWH(x + z.nextDouble() * 2, y, 13, 6), math.pi, math.pi, false, _s(p.fern.withValues(alpha: 0.35), 0.8));
        }
      }
      for (final x in const [58.0, 366.0, 700.0, 1010.0]) {
        _laterne(c, x, p);
      }
    case 'salon':
      c.drawRect(const Rect.fromLTRB(-100, 252, 1300, 300), _f(f));
      for (var i = -14; i < 74; i++) {
        final x = i * 24.0;
        if (i.isEven) {
          c.drawPath(schnitt('M $x 256 L ${x + 24} 256 L ${x + 20} 268 L ${x - 6} 268 Z M ${x + 18} 268 L ${x + 46} 268 L ${x + 42} 284 L ${x + 10} 284 Z'), _f(p.fern.withValues(alpha: 0.2)));
        }
      }
      _vorhang(c, 0, 62, 256, f);
      for (final x in const [372.0, 780.0]) {
        // Eine Topfpalme.
        c.drawPath(schnitt('M ${x - 11} 254 L ${x - 14} 230 L ${x + 14} 230 L ${x + 11} 254 Z M ${x - 1.5} 232 L ${x - 1.5} 180 L ${x + 1.5} 180 L ${x + 1.5} 232 Z ${[for (final (a, b) in const [(-46.0, -6.0), (-36.0, -34.0), (-12.0, -52.0), (16.0, -50.0), (38.0, -30.0), (46.0, -4.0)]) 'M $x 184 Q ${x + a * 0.5} ${184 + b - 16} ${x + a} ${184 + b} Q ${x + a * 0.5} ${184 + b * 0.5} $x 184 Z'].join(' ')}'), _f(f));
      }
    case 'oper':
      c.drawRect(const Rect.fromLTRB(-100, 252, 1300, 300), _f(f));
      for (var x = -90.0; x < 1300; x += 30) {
        c.drawPath(schnitt('M $x 252 C $x 243 ${x + 18} 243 ${x + 18} 252 Z'), _f(f));
        c.drawCircle(Offset(x + 9, 248), 3, _f(p.licht.withValues(alpha: 0.7)));
      }
      _vorhang(c, 0, 92, 252, f);
      _vorhang(c, 400, 92, 252, f, rechts: true);
      c.drawPath(schnitt('M -10 -10 L 410 -10 L 410 18 Q 380 40 350 20 Q 315 44 280 20 Q 240 46 200 20 Q 160 46 120 20 Q 85 44 50 20 Q 20 40 -10 18 Z'), _f(f));
    case 'gericht' || 'museum' || 'atelier' || 'bahnhof':
      c.drawRect(const Rect.fromLTRB(-100, 252, 1300, 300), _f(f));
      for (var x = -90.0; x < 1300; x += 36) {
        c.drawLine(Offset(x, 256), Offset(x - 26, 300), _s(p.fern.withValues(alpha: 0.22), 0.9));
      }
      if (name == 'bahnhof') {
        for (final x in const [330.0, 870.0]) {
          c.drawPath(schnitt('M ${x - 26} 252 L ${x - 26} 236 L ${x + 14} 236 L ${x + 14} 252 Z M ${x - 14} 236 L ${x - 14} 224 L ${x + 20} 224 L ${x + 20} 236 Z M ${x - 10} 236 C ${x - 10} 230 ${x - 2} 230 ${x - 2} 236 Z M ${x - 4} 224 C ${x - 4} 216 ${x + 10} 216 ${x + 10} 224'), _f(f));
        }
      }
      if (name == 'atelier') {
        c.drawPath(schnitt('M 20 252 L 20 236 L 60 236 L 60 252 Z M 30 236 C 26 214 34 206 44 212 C 52 206 60 216 52 236 Z'), _f(f));
      }
    case 'prater' || 'wald' || 'burg':
      c.drawPath(schnitt('M -100 300 L -100 252 ${[for (var x = -94.0; x < 1300; x += 6) 'L $x ${252 - (name == 'burg' ? 0 : z.nextDouble() * 6)} L ${x + 3} 252'].join(' ')} L 1300 300 Z'), _f(f));
      if (name == 'wald') {
        for (final x in const [-10.0, 420.0, 880.0]) {
          c.drawPath(schnitt('M ${x - 18} 300 C ${x - 8} 200 ${x - 16} 90 ${x - 26} -10 L ${x + 22} -10 C ${x + 8} 100 ${x + 10} 200 ${x + 30} 300 Z M ${x + 8} 90 C ${x + 40} 80 ${x + 56} 60 ${x + 70} 40 C ${x + 60} 74 ${x + 40} 96 ${x + 8} 106 Z'), _f(f));
        }
      }
      if (name == 'burg') {
        c.drawPath(schnitt('M -10 254 L -10 60 L 26 60 L 26 254 Z ${[for (var i = 0; i < 3; i++) 'M ${-12 + i * 14} 62 L ${-12 + i * 14} 48 L ${-3 + i * 14} 48 L ${-3 + i * 14} 62 Z'].join(' ')} M 6 120 C 6 110 16 110 16 120 L 16 138 L 6 138 Z'), _f(f));
      }
    case 'hafen' || 'bruecke':
      c.drawPath(schnitt('M -100 260 L -100 252 L 1300 252 L 1300 260 Z ${name == 'bruecke' ? [for (var x = -96.0; x < 1300; x += 14) 'M $x 254 L $x 232 L ${x + 3} 232 L ${x + 3} 254 Z'].join(' ') : [for (var x = -60.0; x < 1300; x += 74) 'M $x 260 L $x 300 L ${x + 10} 300 L ${x + 10} 260 Z'].join(' ')}'), _f(f));
      if (name == 'bruecke') {
        c.drawRect(const Rect.fromLTRB(-100, 229, 1300, 233), _f(f));
        for (final x in const [70.0, 380.0, 760.0]) {
          _laterne(c, x, p, h: 104);
        }
      } else {
        for (final x in const [26.0, 344.0, 640.0]) {
          c.drawPath(schnitt('M ${x - 8} 254 L ${x - 6} 240 L ${x - 9} 238 L ${x - 9} 234 L ${x + 9} 234 L ${x + 9} 238 L ${x + 6} 240 L ${x + 8} 254 Z'), _f(f));
          c.drawPath(schnitt('M ${x + 6} 240 Q ${x + 60} 262 ${x + 120} 240'), _s(f, 1.8));
        }
      }
    case 'turm' || 'keller':
      c.drawRect(const Rect.fromLTRB(-100, 252, 1300, 300), _f(f));
      for (var x = -90.0; x < 1300; x += 22) {
        c.drawLine(Offset(x, 254), Offset(x, 300), _s(p.fern.withValues(alpha: 0.2), 0.8));
      }
      if (name == 'keller') {
        // Ein Spinnennetz in der Ecke.
        for (var i = 1; i < 5; i++) {
          c.drawPath(schnitt('M ${i * 13} -4 Q ${i * 8} ${i * 8} -4 ${i * 13}'), _s(f, 0.9));
        }
        for (final (x, y) in const [(66.0, 0.0), (52.0, 32.0), (32.0, 52.0), (0.0, 66.0)]) {
          c.drawLine(Offset.zero, Offset(x, y), _s(f, 0.9));
        }
      } else {
        c.drawPath(schnitt('M -10 254 L -10 214 L 410 214 L 410 218 L -4 218 L -4 254 Z ${[for (var x = 8.0; x < 410; x += 26) 'M $x 254 L $x 216 L ${x + 2.4} 216 L ${x + 2.4} 254 Z'].join(' ')}'), _f(f.withValues(alpha: 0.55)));
      }
    case 'kanal':
      c.drawPath(schnitt('M -100 266 L -100 252 L 1300 252 L 1300 266 Z'), _f(f));
      for (var x = -90.0; x < 1300; x += 60) {
        c.drawRect(Rect.fromLTWH(x, 264, 8, 40), _f(f));
      }
    case 'zug':
      // Ein Wagendach nach dem anderen, dazwischen eine Lücke.
      for (var x = -120.0; x < 1300; x += 330) {
        c.drawPath(schnitt('M $x 300 L $x 262 C $x 254 ${x + 8} 252 ${x + 18} 252 L ${x + 300} 252 C ${x + 310} 252 ${x + 318} 254 ${x + 318} 262 L ${x + 318} 300 Z'), _f(f));
        for (var i = 0; i < 7; i++) {
          c.drawRect(Rect.fromLTWH(x + 20 + i * 41, 272, 26, 22), _f(p.licht.withValues(alpha: 0.85)));
        }
        for (final d in const [60.0, 210.0]) {
          c.drawPath(schnitt('M ${x + d} 252 L ${x + d} 244 L ${x + d - 4} 244 L ${x + d + 5} 238 L ${x + d + 14} 244 L ${x + d + 10} 244 L ${x + d + 10} 252 Z'), _f(f));
        }
        c.drawRect(Rect.fromLTWH(x + 316, 278, 16, 5), _f(f));
      }
  }
}
