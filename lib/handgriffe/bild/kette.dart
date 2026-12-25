import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/figure_painter.dart';
import '../../stil/stil.dart' show MSchriftFamilie;
import 'geraet.dart' show maleHolz, maleSchraube;
import 'stift.dart';

/// Wo die Kette steht: ein Foyer im Schneesturm, durch das ein Kabel läuft, oder das Modell einer Grube mit Schachfiguren darin.
enum Kettenart {
  kabel,
  schacht;

  static Kettenart aus(String s) => values.asNameMap()[s] ?? kabel;
}

/// Die Plätze, einer neben dem anderen. Hochkant sind es zwei Reihen, und die Kette geht am Rand um die Ecke.
class Kettenplan {
  Kettenplan(Rect frei, this.g, this.anzahl, this.art) {
    hoch = g.height > g.width;
    reihen = hoch && anzahl > 4 ? 2 : 1;
    leer = art == Kettenart.schacht ? 1 : 0;
    jeReihe = ((anzahl + leer) / reihen).ceil();
    final rand = hoch ? 1.5 : 10.0, unten = hoch ? math.min(frei.bottom, g.height - 27) : math.min(frei.bottom + 4, g.height - 10);
    links = rand;
    rechts = g.width - rand;
    weit = math.min((rechts - links) / jeReihe, 21);
    final platz = (unten - frei.top) / reihen;
    mass = math.min(weit / (art == Kettenart.kabel ? 22 : 20), (platz - schild) / 66);
    final unter = hoch ? schild : 4.2;
    // Bleibt Luft, rücken die Reihen zusammen.
    final zeile = math.min(platz, 66 * mass + schild + 5), oben = frei.top + (unten - frei.top - zeile * reihen) * (hoch ? 0.4 : 0.8);
    boden = [for (var r = 0; r < reihen; r++) oben + zeile * (r + 1) - unter];
  }

  /// Unter den Füßen stehen Nummer und Name. Quer kommt der Name über den Kopf, denn unten liegen dort die Meldungen.
  static const schild = 7.8;
  double get name => hoch ? 5.7 : -66 * mass - 1.7;

  final Size g;
  final int anzahl;
  final Kettenart art;
  late final bool hoch;
  late final int reihen, jeReihe;

  /// Im Stollen bleibt ganz vorn ein Platz frei. Da war einmal noch jemand.
  late final int leer;
  late final double links, rechts, weit, mass;
  late final List<double> boden;

  int reihe(int i) => math.min((i + leer) ~/ jeReihe, reihen - 1);

  /// Die zweite Reihe läuft zurück.
  bool rueck(int i) => reihe(i).isOdd;

  /// Wo die Füße des Platzes [i] sind. Der leere Platz ganz vorn ist minus eins.
  Offset platz(int i) {
    final r = reihe(i), n = r == reihen - 1 ? anzahl + leer - r * jeReihe : jeReihe, k = i + leer - r * jeReihe;
    // Eine kürzere zweite Reihe beginnt trotzdem rechts, wo das Kabel um die Ecke kommt.
    final x = g.width / 2 + (k - (jeReihe - 1) / 2) * weit;
    return Offset(rueck(i) ? g.width - x : (reihen == 1 ? g.width / 2 + (k - (n - 1) / 2) * weit : x), boden[r]);
  }

  int naechster(Offset p) {
    var best = 0, d = double.infinity;
    for (var i = 0; i < anzahl; i++) {
      final o = platz(i) - Offset(0, 28 * mass) - p, w = o.dx * o.dx + o.dy * o.dy * 0.5;
      if (w < d) {
        d = w;
        best = i;
      }
    }
    return best;
  }
}

/// Malt Foyer und Grube, das Kabel, die Stuhlreihen und die Schachfiguren.
abstract final class Kettenbild {
  static final figuren = FigurePainter();
  static const _tinte = Color(0xFF241A14);

  static final _worte = <(String, double, int), TextPainter>{};

  static void text(Canvas c, String t, Offset o, double gross, Color f, {double breite = 99}) {
    if (_worte.length > 120) {
      for (final p in _worte.values) {
        p.dispose();
      }
      _worte.clear();
    }
    final p = _worte[(t, gross, f.toARGB32())] ??= TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: gross * 10, height: 1, fontWeight: FontWeight.w700, color: f)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final k = math.min(0.1, breite / p.width);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
  }

  // ------------------------------------------------------------------ Räume

  static void raum(Canvas c, Kettenplan p) => p.art == Kettenart.kabel ? _foyer(c, p) : _grube(c, p);

  /// Das Foyer der Bergstation, nachts im Schneesturm: Holz, zwei große Fenster und eine Rolle an der Klappe.
  static void _foyer(Canvas c, Kettenplan p) {
    final s = Stift(c, 61), g = p.g, r = Offset.zero & g, m = p.mass, kante = p.boden.first - 13 * m;
    c.drawRect(r, Paint()..color = const Color(0xFF6B4A30));
    for (var x = 0.0; x < g.width; x += 5.4) {
      final f = misch(const Color(0xFF8F6540), const Color(0xFF7A5434), s.z.naechste());
      c.drawRect(Rect.fromLTWH(x, 0, 5.4, kante), Paint()..color = f);
      s
        ..strich(Offset(x, 0), Offset(x, kante), const Color(0x99301C0E), 0.22)
        ..strich(Offset(x + 0.24, 0), Offset(x + 0.24, kante), const Color(0x33FFE0B0), 0.14);
    }
    // Draußen ist alles blau und weiß und waagerecht.
    final fenster = p.hoch ? [Rect.fromLTRB(g.width * 0.2, kante - 40 * m, g.width * 0.84, kante - 8 * m)] : [for (final x in const [0.17, 0.42, 0.67]) Rect.fromLTRB(g.width * x, kante - 42 * m, g.width * (x + 0.17), kante - 8 * m)];
    for (final f in fenster) {
      maleHolz(s, Path()..addRect(f.inflate(1.5)), const Color(0xFF5A3A22), h: 0.6);
      c.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF16233C), Color(0xFF3C5674)]));
      c
        ..save()
        ..clipRect(f);
      for (var i = 0; i < 90; i++) {
        final o = Offset(s.z.zwischen(f.left, f.right), s.z.zwischen(f.top, f.bottom)), l = s.z.zwischen(0.6, 2.6);
        s.strich(o, o + Offset(l, l * 0.24), Color.fromRGBO(235, 244, 255, s.z.zwischen(0.25, 0.8)), s.z.zwischen(0.14, 0.4));
      }
      final wehe = Path()..moveTo(f.left, f.bottom + 1);
      for (var x = f.left; x <= f.right + 1; x += 2) {
        wehe.lineTo(x, f.bottom - 3.4 - 1.8 * math.sin(x * 0.23) - (x - f.left) / f.width * 2.4);
      }
      wehe.lineTo(f.right + 1, f.bottom + 1);
      c
        ..drawPath(wehe..close(), Paint()..color = const Color(0xFFDDE8F2))
        ..restore();
      final n = math.max(2, (f.width / 12).round());
      for (var i = 1; i < n; i++) {
        s.strich(Offset(f.left + f.width * i / n, f.top), Offset(f.left + f.width * i / n, f.bottom), const Color(0xFF5A3A22), 0.8);
      }
      s.strich(Offset(f.left, f.top + f.height * 0.36), Offset(f.right, f.top + f.height * 0.36), const Color(0xFF5A3A22), 0.8);
    }
    // Zwei Wandlampen machen es wärmer, als es ist.
    for (final x in p.hoch ? [g.width * 0.1, g.width * 0.93] : [g.width * 0.12, g.width * 0.375, g.width * 0.63, g.width * 0.88]) {
      final o = Offset(x, kante - 34 * m);
      s
        ..hauch(o, 17, const Color(0x66FFC878))
        ..metall(eckPfad(o + const Offset(0, 1.6), 0.9, 3, 0.3), const Color(0xFFB08A48))
        ..koerper(vieleck([o + const Offset(-1.4, -1.8), o + const Offset(1.4, -1.8), o + const Offset(2.2, 0.8), o + const Offset(-2.2, 0.8)]), const Color(0xFFFFE2A6), h: 0.2, glanz: 0.5, tief: 0.1);
    }
    // Der Boden: Dielen, die nach vorn breiter werden.
    c.drawRect(Rect.fromLTRB(0, kante, g.width, g.height), Paint()..shader = ui.Gradient.linear(Offset(0, kante), Offset(0, g.height), const [Color(0xFF6E4A2E), Color(0xFF8A6040), Color(0xFF5C3C26)], const [0, 0.35, 1]));
    var y = kante, d = 1.6;
    while (y < g.height) {
      s.strich(Offset(0, y), Offset(g.width, y), const Color(0x66301C0E), 0.2);
      for (var x = s.z.zwischen(0, 14); x < g.width; x += s.z.zwischen(12, 26)) {
        s.strich(Offset(x, y), Offset(x + (x - g.width / 2) * 0.01 * d, y + d), const Color(0x55301C0E), 0.18);
      }
      y += d;
      d *= 1.12;
    }
    s.koerper(Path()..addRect(Rect.fromLTRB(-1, kante - 1.6, g.width + 1, kante)), const Color(0xFF4E3220), h: 0.4);
    for (var x = 0.12; x < 1; x += 0.3) {
      c.drawOval(Rect.fromCenter(center: Offset(g.width * x, p.boden.first + 4), width: 30, height: 9), Paint()
        ..color = const Color(0x22FFD090)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4));
    }
    _rolle(s, Offset(p.hoch ? -0.6 : 3.4, p.boden.first - 26 * m), p.hoch ? 4 : 5);
    if (p.reihen > 1) {
      _gummibaum(s, Offset(g.width - 2.6, (p.boden[0] + p.boden[1]) / 2 + 3 * m), 1.0);
    } else {
      _studio(s, Offset(g.width - 4.4, p.boden.last), m);
    }
    _rand(c, r);
  }

  static void _rand(Canvas c, Rect r) => c.drawRect(r, Paint()..shader = ui.Gradient.radial(r.center.translate(0, -r.height * 0.06), r.longestSide * 0.72, const [Color(0x00000000), Color(0x1A0A0604), Color(0xB30A0604)], const [0, 0.5, 1]));

  /// Die Seilrolle an ihrem Bock. Hier will das Kabel hinaus.
  static void _rolle(Stift s, Offset o, double r) {
    maleHolz(s, Path()..addRect(Rect.fromLTRB(o.dx - r - 3, o.dy - r - 9, o.dx - r + 1, o.dy + r + 26)), const Color(0xFF6E4A2C), h: 0.8);
    s
      ..metall(vieleck([o + Offset(-r, -1.2), o + const Offset(0, -0.8), o + const Offset(0, 0.8), o + Offset(-r, 1.2)]), const Color(0xFF6A7278))
      ..metall(kreisPfad(o, r), const Color(0xFF59636B), h: 0.8)
      ..kreis(o, r * 0.8, const Color(0xFF2E3438))
      ..metall(kreisPfad(o, r * 0.72), const Color(0xFF88929A), h: 0);
    for (var k = 0; k < 5; k++) {
      final w = k * math.pi * 2 / 5 + 0.3;
      s.kreis(o + Offset(math.cos(w), math.sin(w)) * r * 0.44, r * 0.14, const Color(0xFF2E3438));
    }
    maleSchraube(s, o, r * 0.2);
  }

  /// Der Gummibaum, um den das Kabel herumläuft. Er hat an diesem Abend schon einiges mitgemacht.
  static void _gummibaum(Stift s, Offset o, double k) {
    for (final (x, y, w, l) in const [(-3.4, -17.0, -0.9, 7.0), (1.8, -19.0, 0.5, 7.4), (-4.4, -12.0, -1.3, 6.8), (2.8, -13.0, 1.1, 6.4), (-0.6, -22.0, -0.1, 7.2), (-3.0, -8.4, -1.6, 5.6)]) {
      s.strich(o + Offset(0, y * 0.7) * k, o + Offset(x, y) * k, const Color(0xFF5A4028), 0.5);
      final b = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(2.6, -l * 0.5, 0, -l)
        ..quadraticBezierTo(-2.6, -l * 0.5, 0, 0);
      s
        ..koerper(gedreht(b, w, o + Offset(x, y) * k), const Color(0xFF2F6A3E), h: 0.5, glanz: 0.3)
        ..linie(gedreht(Path()..moveTo(0, -0.4)..lineTo(0, -l + 0.6), w, o + Offset(x, y) * k), const Color(0x88BFE0A8), 0.18);
    }
    s
      ..strang(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx, o.dy - 18 * k), const Color(0xFF6A4A2E), 0.9)
      ..koerper(vieleck([o + Offset(-4.4, -4) * k, o + Offset(4.4, -4) * k, o + Offset(3.4, 4) * k, o + Offset(-3.4, 4) * k]), const Color(0xFFB4623C), h: 0.9)
      ..koerper(eckPfad(o + Offset(0, -4) * k, 9.6 * k, 1.8 * k, 0.4), const Color(0xFFC4724A), h: 0.3);
  }

  /// Die Studiotür. Darüber das rote Licht, denn es wird gesendet.
  static void _studio(Stift s, Offset o, double m) {
    final t = Rect.fromLTRB(o.dx - 5, o.dy - 58 * m, o.dx + 6, o.dy - 3 * m);
    maleHolz(s, Path()..addRect(t.inflate(1.2)), const Color(0xFF4E3220), h: 0.6);
    s
      ..koerper(Path()..addRect(t), const Color(0xFF3F5C52), h: 0)
      ..koerper(eckPfad(t.center.translate(0, -t.height * 0.16), t.width * 0.5, t.height * 0.3, 0.6), const Color(0xFFFFE0A0), h: 0, glanz: 0.4)
      ..metall(kreisPfad(Offset(t.left + 1.6, t.center.dy + 4 * m), 0.6), const Color(0xFFD0A850))
      ..hauch(Offset(t.center.dx, t.top - 3), 7, const Color(0x88FF6A4A))
      ..koerper(eckPfad(Offset(t.center.dx, t.top - 3), 5, 2, 0.7), const Color(0xFFF0583E), h: 0.3, glanz: 0.5);
  }

  /// Das Modell der Grube: aufgeschnittener Fels in einem Holzrahmen, darin Stollen mit Stempeln und Gleisen.
  static void _grube(Canvas c, Kettenplan p) {
    final s = Stift(c, 62), g = p.g, r = Offset.zero & g, m = p.mass;
    maleHolz(s, Path()..addRect(r), const Color(0xFF5A3B24), h: 0);
    final oben = p.boden.first - 66 * m - 5, unten = p.boden.last + 9, fels = Rect.fromLTRB(p.hoch ? -2 : 3, oben, p.hoch ? g.width + 2 : g.width - 3, unten);
    maleHolz(s, Path()..addRect(fels.inflate(1.8)), const Color(0xFF8A5E38), h: 1.2);
    s
      ..koerper(Path()..addRect(fels), const Color(0xFF6E665C), h: 0, glanz: 0.1, tief: 0.3)
      ..koernung(Path()..addRect(fels), 1400, const Color(0x55D8CCB8), const Color(0x55201810), r: 0.2);
    c
      ..save()
      ..clipRect(fels);
    for (var y = fels.top - 6; y < fels.bottom + 8; y += s.z.zwischen(2.4, 5)) {
      final w = Path()..moveTo(fels.left, y);
      for (var x = fels.left; x <= fels.right + 4; x += 6) {
        w.lineTo(x, y + math.sin(x * 0.06 + y) * 1.4 + x * 0.05);
      }
      s.linie(w, s.z.naechste() < 0.5 ? const Color(0x55382E24) : const Color(0x44C8BCA4), s.z.zwischen(0.2, 0.7));
    }
    // Flussspat, wo man ihn nicht braucht.
    for (var i = 0; i < 12; i++) {
      final o = Offset(s.z.zwischen(fels.left, fels.right), fels.top + s.z.zwischen(1, 5)), k = s.z.zwischen(0.5, 1.2);
      s.glas(vieleck([o + Offset(-k, 0), o + Offset(0, -k * 1.6), o + Offset(k, 0), o + Offset(0, k * 1.4)]), const Color(0xFFA88AD0), h: 0.2, dichte: 0.6);
    }
    c.restore();
    for (final (nr, b) in p.boden.indexed) {
      final l = p.hoch ? 0.8 : 6.0, q = g.width - l, h = 60 * m;
      final rand = <Offset>[Offset(l, b + 1.4)];
      for (var x = l; x <= q; x += 3) {
        rand.add(Offset(x, b - h + 2.4 * math.pow((x - g.width / 2).abs() / (g.width / 2), 3) * 3 + s.z.zwischen(-0.8, 0.8)));
      }
      rand.add(Offset(q, b + 1.4));
      final stollen = vieleck(rand);
      s.schatten(stollen, h: 0.6);
      c.drawPath(stollen, Paint()..shader = ui.Gradient.radial(Offset(g.width / 2, b - h * 0.36), g.width * 0.6, const [Color(0xFFE0C89A), Color(0xFFB4966A), Color(0xFF6A5238)], const [0, 0.5, 1]));
      s
        ..koernung(stollen, 420, const Color(0x44FFF0D0), const Color(0x44503820), r: 0.16)
        ..linie(stollen, const Color(0xAA2A2018), 0.5);
      // Gleise.
      for (var x = l + 1; x < q; x += 2.6) {
        s.strich(Offset(x, b + 0.2), Offset(x - 0.4, b + 1.4), const Color(0xFF5A3E26), 0.7);
      }
      s
        ..strich(Offset(l, b + 0.4), Offset(q, b + 0.4), const Color(0xFF9AA0A4), 0.24)
        ..strich(Offset(l, b + 1.2), Offset(q, b + 1.2), const Color(0xFF7A8084), 0.3);
      // Zwischen je zwei Plätzen ein Türstock.
      final erste = nr * p.jeReihe - p.leer, n = nr == p.reihen - 1 ? p.anzahl - erste : p.jeReihe;
      for (var i = 0; i <= n; i++) {
        final x = i == n ? p.platz(erste + n - 1).dx + (p.rueck(erste) ? -1 : 1) * p.weit / 2 : p.platz(erste + i).dx - (p.rueck(erste) ? -1 : 1) * p.weit / 2;
        maleHolz(s, Path()..addRect(Rect.fromLTRB(x - 0.55, b - h + 4, x + 0.55, b + 0.8)), const Color(0xFF7E5833), h: 0.4);
      }
      maleHolz(s, Path()..addRect(Rect.fromLTRB(l + 0.6, b - h + 3.2, q - 0.6, b - h + 4.8)), const Color(0xFF8A623A), h: 0.5);
    }
    if (p.reihen > 1) {
      // Die Leiter von einem Stollen in den anderen.
      final x = g.width - 3.6, a = p.boden[0] - 2, b = p.boden[1] - 6 * m;
      c.drawRect(Rect.fromLTRB(x - 2.6, p.boden[0] + 1.2, x + 2.6, p.boden[1] - 50 * m), Paint()..color = const Color(0xFF3A2C1E));
      for (final d in const [-1.6, 1.6]) {
        s.strich(Offset(x + d, a), Offset(x + d, b), const Color(0xFFA67A48), 0.5);
      }
      for (var y = a + 1; y < b; y += 2.4) {
        s.strich(Offset(x - 1.6, y), Offset(x + 1.6, y), const Color(0xFFB98A54), 0.42);
      }
    }
    _rand(c, r);
  }

  // ------------------------------------------------------------------ Das Kabel

  /// Durch diese Punkte läuft das Kabel. [fest] hält es an jedem Platz: null am Boden, eins in der Hand, [hand] ist die Höhe der Hände.
  static Path kabel(Kettenplan p, List<double> fest, List<double> hand, {double straff = 0, double welle = -1}) {
    final m = p.mass, o = <Offset>[];
    double hoch(int i) => ui.lerpDouble(-1.6 * m, hand[i] * m, Curves.easeOut.transform(fest[i]))!;
    for (var i = 0; i < p.anzahl; i++) {
      final a = p.platz(i), d = p.rueck(i) ? -1.0 : 1.0, buckel = welle < -1 ? 0.0 : 3.4 * m * math.exp(-math.pow((i - welle) * 1.1, 2));
      o
        ..add(a + Offset(-6.4 * m * d, -hoch(i) - buckel))
        ..add(a + Offset(6.4 * m * d, -hoch(i) - buckel));
    }
    final erst = p.boden.first - 26 * m, w = Path()..moveTo(p.hoch ? -0.6 : 3.4, erst - (p.hoch ? 4 : 5));
    void bis(Offset a, Offset b, double durch) => w.quadraticBezierTo((a.dx + b.dx) / 2, math.max(a.dy, b.dy) + durch * (1 - straff), b.dx, b.dy);
    var letzter = Offset(p.hoch ? -0.6 : 3.4, erst);
    for (var i = 0; i < p.anzahl; i++) {
      final a = o[i * 2], b = o[i * 2 + 1];
      if (i > 0 && p.reihe(i) != p.reihe(i - 1)) {
        // Um den Gummibaum herum.
        final e = Offset(p.g.width - 2.6, (p.boden[0] + p.boden[1]) / 2 + 7 * m);
        w
          ..cubicTo(letzter.dx + 5, letzter.dy + 2, p.g.width + 6, e.dy - 9, e.dx + 5, e.dy)
          ..cubicTo(e.dx + 2, e.dy + 3.6, e.dx - 5, e.dy + 3, a.dx, a.dy);
      } else if (i == 0) {
        bis(letzter, a, 2.4);
      } else {
        bis(letzter, a, 1.4 + 2.2 * m * (fest[i] + fest[i - 1]) / 2);
      }
      w.lineTo(b.dx, b.dy);
      letzter = b;
    }
    final zurueck = p.rueck(p.anzahl - 1);
    final e = zurueck ? Offset(-3, p.boden.last + 1.5) : Offset(p.g.width + 3, p.boden.last + 1);
    bis(letzter, e, 0);
    return w;
  }

  static void maleKabel(Canvas c, Path w, double m) {
    final b = 2.1 * m;
    Paint z(Color f, double d) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = d
      ..color = f;
    c
      ..drawPath(w.shift(Offset(0.3, 0.9 * m)), z(const Color(0x59100804), b * 1.1))
      ..drawPath(w, z(const Color(0xFF14181C), b + 0.3))
      ..drawPath(w, z(const Color(0xFF39434B), b))
      ..drawPath(w.shift(Offset(0, -b * 0.22)), z(const Color(0xFF8A98A2), b * 0.22));
  }

  /// Die Finger über dem Kabel: Erst damit sieht es gehalten aus.
  static void finger(Canvas c, Offset o, double m, Color haut, double a) {
    if (a <= 0.02) return;
    final f = Paint()..color = haut.withValues(alpha: a), rand = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.35 * m
      ..color = ton(haut, -0.5).withValues(alpha: a * 0.8);
    for (final s in const [-1.0, 1.0]) {
      for (var k = 0; k < 3; k++) {
        final r = RRect.fromRectAndRadius(Rect.fromCenter(center: o + Offset(s * 6.2 + (k - 1) * 1.25, 0.1) * m, width: 1.35 * m, height: 3.6 * m), Radius.circular(0.7 * m));
        c
          ..drawRRect(r, f)
          ..drawRRect(r, rand);
      }
    }
  }

  // ------------------------------------------------------------------ Leute

  /// Wie hoch die Hände sind, wenn jemand das Kabel hält.
  static double handhoehe(String statur, {bool gruppe = false}) => gruppe ? 19.5 : 41 * FigurePainter.buildScale(statur).$2 - 15.4;

  static void steht(Canvas c, Offset fuss, double m, FigureLook l, {double facing = math.pi / 4, double gang = 0, double lauf = 0, double ruhe = 0, double rede = 0, double griff = 0, double lehnt = 0}) {
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..rotate(lehnt)
      ..scale(m);
    final redet = rede > 0.02 && griff < 0.5;
    figuren.standing(
      c,
      Offset.zero,
      l,
      facing: facing,
      walk: gang,
      moveAmt: lauf,
      ruhe: ruhe,
      taetigkeit: redet ? Taetigkeit.reden : Taetigkeit.seil,
      taetigkeitsGrad: redet ? rede : griff,
      taetigkeitsZeit: ruhe,
      rede: rede,
    );
    c.restore();
  }

  static final _station = [for (var i = 0; i < 6; i++) FigureLook.detective(i * 5 + 2, const ['none', 'none', 'kopftuch', 'none', 'beret', 'none'][i], 'station$i')];

  /// Ein paar Stuhlreihen voll: Wer nicht stehen kann, zieht im Sitzen.
  static void reihen(Canvas c, Offset fuss, double m, {double ruhe = 0, double rede = 0, double griff = 0, double lauf = 0}) {
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..scale(m);
    c.drawOval(const Rect.fromLTWH(-19, -9, 38, 13), Paint()
      ..color = const Color(0x73100804)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    for (final (i, x, y, k) in const [(0, -9.5, -15.0, 0.6), (1, 0.5, -16.0, 0.6), (2, 10.0, -15.0, 0.6), (3, -9.4, 0.0, 0.7), (4, 9.4, 0.0, 0.7), (5, 0.0, 1.0, 0.74)]) {
      c
        ..save()
        ..translate(x, y + (lauf > 0.05 ? -math.sin(ruhe * 13 + i).abs() * 1.6 * lauf : 0))
        ..scale(k);
      _stuhl(c);
      figuren.standing(c, Offset.zero, _station[i], facing: math.pi / 4, kopf: math.pi / 4, shadow: false, ruhe: ruhe + i * 1.7, sitz: 13, taetigkeit: rede > 0.02 && i.isOdd ? Taetigkeit.reden : Taetigkeit.seil, taetigkeitsGrad: rede > 0.02 && i.isOdd ? rede : griff, taetigkeitsZeit: ruhe + i, rede: i.isOdd ? rede : 0);
      c.restore();
    }
    c.restore();
  }

  static void _stuhl(Canvas c) {
    final eisen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF3A4248);
    c
      ..drawLine(const Offset(-8, -30), const Offset(-6.6, 1), eisen)
      ..drawLine(const Offset(8, -30), const Offset(6.6, 1), eisen)
      ..drawLine(const Offset(-8, -13), const Offset(7.4, 2.6), eisen)
      ..drawLine(const Offset(8, -13), const Offset(-7.4, 2.6), eisen)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-8.6, -31, 8.6, -22), const Radius.circular(1.4)), Paint()..color = const Color(0xFF9A6A3E))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-8.6, -15.4, 8.6, -12), const Radius.circular(1)), Paint()..color = const Color(0xFFB07C4A));
  }

  // ------------------------------------------------------------------ Schachfiguren

  /// Halbe Breite und Höhe, von unten nach oben, wie auf der Drehbank.
  static const _profil = {
    'bauer': [(6.6, 0.0), (6.6, 2.0), (5.6, 3.2), (4.2, 5.0), (2.8, 9.0), (2.3, 13.0), (3.6, 14.0), (3.6, 15.0), (2.4, 15.8), (3.6, 17.4), (4.2, 20.0), (3.4, 22.6), (1.6, 24.0), (0.0, 24.4)],
    'turm': [(7.4, 0.0), (7.4, 2.4), (6.4, 3.8), (5.0, 6.0), (4.2, 12.0), (4.2, 20.0), (5.4, 22.0), (6.2, 23.4), (6.2, 30.0), (0.0, 30.0)],
    'laeufer': [(7.2, 0.0), (7.2, 2.4), (6.0, 3.8), (4.4, 6.4), (3.0, 13.0), (2.5, 22.0), (4.6, 23.4), (4.6, 24.6), (2.8, 25.6), (4.4, 29.0), (4.6, 32.0), (3.4, 36.4), (1.2, 40.0), (1.5, 41.4), (0.0, 43.0)],
    'dame': [(7.8, 0.0), (7.8, 2.6), (6.6, 4.0), (4.8, 6.8), (3.3, 15.0), (2.9, 25.0), (5.0, 26.6), (5.0, 28.0), (3.2, 29.0), (4.4, 34.0), (6.0, 39.6), (4.6, 39.0), (0.0, 42.0)],
    'koenig': [(8.0, 0.0), (8.0, 2.8), (6.8, 4.4), (5.0, 7.2), (3.5, 16.0), (3.1, 27.0), (5.4, 28.8), (5.4, 30.2), (3.4, 31.2), (4.6, 36.0), (5.8, 41.6), (4.0, 43.2), (0.0, 44.0)],
  };

  static Path _form(String art) {
    if (art == 'springer') {
      return Path()
        ..moveTo(-7.2, 0)
        ..lineTo(7.2, 0)
        ..lineTo(7.2, -2.4)
        ..quadraticBezierTo(6.2, -4.4, 4.8, -5.4)
        ..quadraticBezierTo(7.4, -15, 6.4, -22)
        ..quadraticBezierTo(5.4, -29.6, 0.6, -32)
        ..lineTo(1, -35.4)
        ..lineTo(-2.2, -32.4)
        ..quadraticBezierTo(-5.6, -31, -7.4, -26.4)
        ..lineTo(-10.6, -21.4)
        ..quadraticBezierTo(-10.8, -19, -8.8, -18.6)
        ..quadraticBezierTo(-6.6, -18.6, -4.8, -20.4)
        ..quadraticBezierTo(-1.6, -20.6, -2, -18)
        ..quadraticBezierTo(-5.4, -12, -4.6, -5.4)
        ..quadraticBezierTo(-6.2, -4.4, -7.2, -2.4)
        ..close();
    }
    final f = _profil[art] ?? _profil['bauer']!, w = Path()..moveTo(-f.first.$1, 0);
    for (final (x, y) in f) {
      w.lineTo(-x, -y);
    }
    for (final (x, y) in f.reversed) {
      w.lineTo(x, -y);
    }
    return w..close();
  }

  /// Eine Schachfigur, die Füße auf null. [art] ist `turm` oder, aus dunklem Holz, `turm-dunkel`.
  static void figur(Canvas c, String art) {
    final dunkel = art.endsWith('-dunkel'), was = art.split('-').first, f = dunkel ? const Color(0xFF6A3E24) : const Color(0xFFE8CB96), w = _form(was), b = w.getBounds();
    c
      ..drawPath(
        w,
        Paint()..shader = LinearGradient(colors: [ton(f, -0.2), ton(f, 0.3), f, ton(f, -0.34), ton(f, -0.5)], stops: const [0, 0.26, 0.5, 0.82, 1]).createShader(b),
      )
      ..save()
      ..clipPath(w);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = ton(f, -0.5).withValues(alpha: 0.6);
    for (final y in const [2.4, 4.6]) {
      c.drawArc(Rect.fromCenter(center: Offset(0, -y), width: 17, height: 2.4), 0, math.pi, false, ring);
    }
    if (was == 'turm') {
      for (final x in const [-3.1, 1.1]) {
        c.drawRect(Rect.fromLTWH(x, -31, 2, 4), Paint()..color = ton(f, -0.62));
      }
      c.drawArc(Rect.fromCenter(center: const Offset(0, -23), width: 13, height: 2.4), 0, math.pi, false, ring);
    }
    if (was == 'laeufer') c.drawLine(const Offset(0.4, -38), const Offset(3.4, -32.4), ring..strokeWidth = 0.9);
    c.restore();
    if (was == 'springer') {
      c
        ..drawCircle(const Offset(-5, -26.2), 0.8, Paint()..color = ton(f, -0.7))
        ..drawPath(Path()..moveTo(0.8, -31)..quadraticBezierTo(5.4, -27, 4.6, -17), ring..strokeWidth = 0.9);
    }
    if (was == 'dame') {
      for (final x in const [-5.4, -2.7, 0.0, 2.7, 5.4]) {
        c.drawCircle(Offset(x, -40.6 - (3 - x.abs() * 0.4)), 1.1, Paint()..color = ton(f, 0.1));
      }
    }
    if (was == 'koenig') {
      final k = Paint()
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..color = ton(f, 0.05);
      c
        ..drawLine(const Offset(0, -43.6), const Offset(0, -50), k)
        ..drawLine(const Offset(-2.4, -47.4), const Offset(2.4, -47.4), k);
    }
    c.drawPath(
      w,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = _tinte.withValues(alpha: 0.75),
    );
  }

  /// Alle, die es gibt, jede hell und dunkel.
  static Iterable<String> get figurenArten => [for (final f in ['springer', ..._profil.keys]) ...[f, '$f-dunkel']];

  static double hoehe(String art) => switch (art.split('-').first) { 'bauer' => 24, 'turm' => 30, 'springer' => 35, 'laeufer' => 43, 'dame' => 44, 'koenig' => 50, _ => 24 };

  static const _bergleute = {
    'turm': ('broad', 'bowler'),
    'bauer': ('small', 'bowler'),
    'springer': ('normal', 'cap'),
    'laeufer': ('tall', 'bowler'),
    'springer-dunkel': ('normal', 'bowler'),
    'turm-dunkel': ('broad', 'cap'),
    'koenig': ('normal', 'top'),
  };

  /// Der Schatten eines Bergmanns an der Stollenwand, die Arme zu den Nachbarn gestreckt. Der [erste] greift nach vorn, wo niemand ist.
  static void schatten(Canvas c, String art, {bool erste = false}) {
    final (statur, hut) = _bergleute[art] ?? ('slim', 'bowler');
    final l = FigureLook(coat: const Color(0xFF000000), skin: const Color(0xFF000000), hair: const Color(0xFF000000), hatColor: const Color(0xFF000000), hat: hut, build: statur);
    c.saveLayer(const Rect.fromLTRB(-40, -80, 40, 10), Paint()..colorFilter = const ColorFilter.mode(Color(0xFF1C120C), BlendMode.srcIn));
    figuren.standing(c, Offset.zero, l, facing: math.pi / 4, shadow: false, taetigkeit: Taetigkeit.kette, taetigkeitsGrad: 1);
    if (erste) {
      // Er bückt sich ein bisschen: Die Hand, nach der er greift, war weiter unten.
      final arm = Path()
        ..moveTo(-7, -31)
        ..quadraticBezierTo(-17, -29, -25, -17);
      c
        ..drawPath(arm, Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 4.6)
        ..drawCircle(const Offset(-25.6, -16), 2.9, Paint());
    }
    c.restore();
  }
}
