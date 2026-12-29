import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'geraet.dart';
import 'stift.dart';

/// Eine Wand voller Uhren, ein Fenster zur Kirche, ein Tisch mit Radio und Telefon, und vorn die Stoppuhr.
class Wandplan {
  Wandplan(Rect frei, this.g, Set<String> arten) {
    hoch = frei.height > frei.width * 0.9;
    final b = g.width, h = hoch ? g.height * 0.77 : g.height;
    k = hoch ? math.min(b / 57, h / 95) : math.min(b / 123.5, g.height / 57);
    Offset o(double x, double y) => hoch ? Offset(b * x / 57, frei.top + (h - frei.top) * (y - 11) / 84) : Offset(b * x / 123.5, g.height * y / 57);
    Rect r(Offset m, double w, double t) => Rect.fromCenter(center: m, width: w * k, height: t * k);
    if (hoch) {
      tisch = o(0, 75).dy;
      fenster = r(o(13, 27), 21, 28);
      stopp = o(28.5, 86);
      ort = {'kirche': fenster, 'kuckuck': r(o(32.5, 23), 11.5, 19), 'mond': r(o(48.2, 22), 13, 13), 'standuhr': r(o(48.6, 53.5), 11.5, 44), 'radio': r(o(11.6, 70), 18, 11.4), 'telefon': r(o(28.6, 69.4), 7, 12.6), 'wecker': r(o(38, 71), 7.4, 8.6)};
    } else {
      tisch = o(0, 48).dy;
      fenster = r(o(14.5, 25), 21, 26);
      stopp = o(47.4, 44);
      ort = {'kirche': fenster, 'kuckuck': r(o(61, 18), 11.5, 19), 'mond': r(o(79, 16.4), 13, 13), 'standuhr': r(o(102, 29.4), 11.5, 40), 'radio': r(o(85.4, 42.6), 17, 11.4), 'telefon': r(o(69.6, 41.4), 7, 12.6), 'wecker': r(o(59.4, 43.6), 7.4, 8.6)};
    }
    // Die anderen Uhren suchen sich ihren Platz dazwischen.
    final z = math.Random(77), belegt = [for (final MapEntry(:key, value: x) in ort.entries) if (key == 'kirche' || arten.contains(key)) x.inflate(0.8 * k), if (!hoch) Rect.fromLTRB(0, 0, 50 * k, 11 * k)];
    final feld = hoch ? Rect.fromLTRB(1.5, fenster.top, b - 1.5, tisch - 13.5 * k) : Rect.fromLTRB(28 * k, 7 * k, b - 5 * k, tisch - 15 * k);
    for (var i = 0; i < 900 && kleine.length < 33; i++) {
      final q = (i < 200 ? 2.9 : (i < 450 ? 2.2 : 1.55)) * k, m = Offset(feld.left + z.nextDouble() * feld.width, feld.top + z.nextDouble() * feld.height);
      final x = Rect.fromCircle(center: m, radius: q);
      if (x.left < feld.left || x.right > feld.right || x.bottom > feld.bottom + q || belegt.any((y) => y.overlaps(x)) || kleine.any((y) => (y.$1 - m).distance < y.$2 + q + 0.5 * k)) continue;
      kleine.add((m, q, z.nextInt(5)));
    }
  }

  final Size g;
  late final bool hoch;

  /// Einheiten der Szene je gezeichneter Einheit.
  late final double k, tisch;
  late final Rect fenster;
  late final Offset stopp;
  late final Map<String, Rect> ort;
  final kleine = <(Offset, double, int)>[];

  double get stoppR => (hoch ? 8.4 : 8.0) * k;

  /// Wo das Zifferblatt einer Uhr sitzt, und wie groß es ist.
  (Offset, double)? blatt(String art) {
    final r = ort[art]!;
    return switch (art) {
      'kirche' => (Offset(r.center.dx + 1.6 * k, r.top + r.height * 0.6), 1.5 * k),
      'kuckuck' => (Offset(r.center.dx, r.top + 8.4 * k), 2.9 * k),
      'mond' => (r.center, 5.2 * k),
      'standuhr' => (Offset(r.center.dx, r.top + 7.2 * k), 3.9 * k),
      'wecker' => (r.center + Offset(0, 0.7 * k), 2.9 * k),
      _ => null,
    };
  }

  /// Wo ein Schild mit den Sekunden hängt.
  Offset schild(String art) {
    final r = ort[art]!;
    return switch (art) {
      'kirche' => Offset(r.right - 3 * k, r.bottom - 2.4 * k),
      'standuhr' => Offset(r.center.dx, r.bottom - 7 * k),
      'mond' => Offset(r.right - 1.6 * k, r.bottom - 0.4 * k),
      'kuckuck' => Offset(r.right - 0.8 * k, r.top + 13 * k),
      _ => Offset(r.right - 1.4 * k, r.top + 0.6 * k),
    };
  }

  static double teil(Size g) => 0.32;
}

abstract final class Wandmaler {
  static const golden = Color(0xFFFFD98A), _nuss = Color(0xFF6A4128), _messing = Color(0xFFC79A3F), _email = Color(0xFFF6EFDD), _zeiger = Color(0xFF2A2230);
  static const _farben = [Color(0xFF7A4B2C), Color(0xFFC79A3F), Color(0xFF3F6C78), Color(0xFF8A3F52), Color(0xFF5E6A4A)];

  // ------------------------------------------------------------- Was still steht

  static void raum(Canvas c, Wandplan p, Set<String> arten) {
    final g = p.g, s = Stift(c, 2401), k = p.k;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, p.tisch), const [Color(0xFF24403F), Color(0xFF335450)]));
    // Die Tapete: Sicheln und Sterne, sehr verblasst.
    for (var j = 0; j * 5.0 * k < p.tisch; j++) {
      for (var i = -1; i * 5.6 * k < g.width + 4; i++) {
        final m = Offset((i + (j.isOdd ? 0.5 : 0)) * 5.6 * k, (j + 0.5) * 5 * k);
        c.drawPath(Path.from(Path()..addArc(Rect.fromCircle(center: m, radius: 0.9 * k), 0.6, 3.6)), Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.24 * k
          ..color = const Color(0x2AE8D9A8));
        s.kreis(m + Offset(0.8 * k, 1.5 * k), 0.14 * k, const Color(0x33E8D9A8));
      }
    }
    // Unten der Tisch, auf dem alles steht.
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-3, p.tisch, g.width + 3, g.height + 3)), const Color(0xFF5A3A28), h: 1);
    c.drawRect(Rect.fromLTRB(0, p.tisch, g.width, p.tisch + 0.8 * k), Paint()..color = const Color(0x55FFE2B0));
    _fenster(c, s, p);
    for (final (i, (m, r, a)) in p.kleine.indexed) {
      _kleine(c, s, m, r, a, i);
    }
    if (arten.contains('kuckuck')) _kuckuckshaus(c, s, p);
    if (arten.contains('mond')) _monduhr(c, s, p);
    if (arten.contains('standuhr')) _standuhr(c, s, p);
    if (arten.contains('radio')) _radio(c, s, p);
    if (arten.contains('telefon')) _telefon(c, s, p);
    if (arten.contains('wecker')) _wecker(c, s, p);
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(Offset(g.width * 0.5, p.tisch * 0.62), g.longestSide * 0.66, const [Color(0x00000000), Color(0xA8060810)], const [0.25, 1]));
  }

  static void _fenster(Canvas c, Stift s, Wandplan p) {
    final r = p.fenster, k = p.k, rahmen = Path()..addRect(r);
    s.koerper(Path()..addRect(r.inflate(1.2 * k)), const Color(0xFFD9CDB4), h: 0.9 * k);
    c
      ..save()
      ..clipPath(rahmen)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF0F1B3C), Color(0xFF2C4470), Color(0xFF6C7FA6)], const [0, 0.6, 1]));
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.top + r.height * 0.6)), s.z.zwischen(0.06, 0.16) * k, const Color(0xCCFFF6DC));
    }
    final x = r.center.dx + 1.6 * k, boden = r.bottom - 3.4 * k, oben = r.top + r.height * 0.4;
    // Der Hügel und die Dächer davor.
    c.drawPath(Path()
      ..moveTo(r.left, boden + 1 * k)
      ..quadraticBezierTo(r.center.dx, boden - 4 * k, r.right, boden + 1.4 * k)
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..close(), Paint()..color = const Color(0xFFB9C8E4));
    // Die Kirche: ein Turm mit offener Glockenstube.
    final mauer = Path()..addRect(Rect.fromLTRB(x - 2.7 * k, oben, x + 2.7 * k, boden + 0.6 * k));
    s
      ..koerper(Path()..addRect(Rect.fromLTRB(x - 9 * k, boden - 5 * k, x - 2 * k, boden + 0.8 * k)), const Color(0xFF7C86A0), h: 0.2)
      ..koerper(vieleck([Offset(x - 9.8 * k, boden - 4.8 * k), Offset(x - 7.6 * k, boden - 8.6 * k), Offset(x - 2.4 * k, boden - 8.6 * k), Offset(x - 2.4 * k, boden - 4.8 * k)]), const Color(0xFFE3EAF6), h: 0.2)
      ..koerper(mauer, const Color(0xFF8C95AC), h: 0.3)
      ..koerper(vieleck([Offset(x - 3.4 * k, oben + 0.3 * k), Offset(x, r.top + r.height * 0.1), Offset(x + 3.4 * k, oben + 0.3 * k)]), const Color(0xFF46526F), h: 0.3)
      ..linie(Path()
        ..moveTo(x - 3.2 * k, oben)
        ..lineTo(x, r.top + r.height * 0.11), const Color(0xCCEFF4FC), 0.7 * k)
      ..strich(Offset(x, r.top + r.height * 0.1), Offset(x, r.top + r.height * 0.045), _messing, 0.26 * k);
    if (p.blatt('kirche') case (final m, final q)) zifferblatt(c, s, m, q * 1.06);
    // Fenster im Kirchenschiff.
    for (var i = 0; i < 3; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x - (3.7 + i * 1.8) * k, boden - 2.6 * k), width: 0.9 * k, height: 2.2 * k), Radius.circular(0.45 * k)), Paint()..color = const Color(0xFFFFC978));
    }
    c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - 1.8 * k, oben + 0.9 * k, x + 1.8 * k, oben + 4.2 * k), topLeft: Radius.circular(1.8 * k), topRight: Radius.circular(1.8 * k)), Paint()..color = const Color(0xFF1C2236));
    // Tannen im Schnee.
    for (final (dx, h) in const [(-8.6, 5.4), (7.0, 6.2), (8.8, 4.4)]) {
      final m = Offset(r.center.dx + dx * k, boden + 2 * k);
      c
        ..drawPath(vieleck([m + Offset(-1.7 * k, 0), m + Offset(0, -h * k), m + Offset(1.7 * k, 0)]), Paint()..color = const Color(0xFF22384A))
        ..drawPath(vieleck([m + Offset(-0.7 * k, -h * k * 0.62), m + Offset(0, -h * k), m + Offset(0.7 * k, -h * k * 0.62)]), Paint()..color = const Color(0xFFDCE6F6));
    }
    c.restore();
    // Sprossen und ein Brett mit Schnee davor.
    s
      ..strich(Offset(r.center.dx - 4.6 * k, r.top), Offset(r.center.dx - 4.6 * k, r.bottom), const Color(0xFFD9CDB4), 0.7 * k)
      ..strich(Offset(r.left, r.top + r.height * 0.32), Offset(r.right, r.top + r.height * 0.32), const Color(0xFFD9CDB4), 0.7 * k)
      ..koerper(eckPfad(Offset(r.center.dx, r.bottom + 1.4 * k), r.width + 4 * k, 1.5 * k, 0.3 * k), const Color(0xFFE6DBC4), h: 0.7 * k);
  }

  /// Das Zifferblatt ohne Zeiger.
  static void zifferblatt(Canvas c, Stift s, Offset m, double r, {Color farbe = _email, Color striche = _zeiger}) {
    s.koerper(kreisPfad(m, r), farbe, h: 0, glanz: 0.12, tief: 0.14);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      s.strich(m + Offset.fromDirection(w, r * 0.92), m + Offset.fromDirection(w, r * (i % 3 == 0 ? 0.7 : 0.8)), striche, r * (i % 3 == 0 ? 0.1 : 0.05));
    }
  }

  static void _kleine(Canvas c, Stift s, Offset m, double r, int a, int i) {
    final f = _farben[a];
    final form = switch (i % 4) {
      0 => kreisPfad(m, r),
      1 => eckPfad(m, r * 1.9, r * 1.9, r * 0.3),
      2 => vieleck([for (var j = 0; j < 8; j++) m + Offset.fromDirection(j * math.pi / 4 + math.pi / 8, r * 1.05)]),
      _ => vieleck([for (var j = 0; j < 24; j++) m + Offset.fromDirection(j * math.pi / 12, r * (j.isEven ? 1.08 : 0.9))]),
    };
    a == 1 ? s.metall(form, f, h: 0.5) : s.koerper(form, f, h: 0.5);
    zifferblatt(c, s, m, r * 0.76, farbe: i % 5 == 3 ? const Color(0xFFCFE0E4) : _email);
  }

  static void _kuckuckshaus(Canvas c, Stift s, Wandplan p) {
    final r = p.ort['kuckuck']!, k = p.k, x = r.center.dx, y = r.top;
    // Zapfen an Ketten.
    for (final (dx, l) in const [(-2.0, 17.0), (2.0, 15.0)]) {
      s
        ..strich(Offset(x + dx * k, y + 11 * k), Offset(x + dx * k, y + (l - 1.6) * k), const Color(0xFFB99A5A), 0.16 * k)
        ..koerper(ovalPfad(Offset(x + dx * k, y + l * k), 1.4 * k, 3.4 * k), const Color(0xFF6E4A2C), h: 0.3);
    }
    s
      ..koerper(vieleck([Offset(x - 4.2 * k, y + 4.4 * k), Offset(x, y + 1.2 * k), Offset(x + 4.2 * k, y + 4.4 * k), Offset(x + 3.8 * k, y + 12.4 * k), Offset(x - 3.8 * k, y + 12.4 * k)]), const Color(0xFF7E5234), h: 0.8 * k)
      ..koerper(vieleck([Offset(x - 5.7 * k, y + 5.4 * k), Offset(x, y), Offset(x + 5.7 * k, y + 5.4 * k), Offset(x + 5 * k, y + 6.6 * k), Offset(x, y + 1.9 * k), Offset(x - 5 * k, y + 6.6 * k)]), const Color(0xFF4E3220), h: 0.7 * k);
    for (final (dx, dy, w) in const [(-4.4, 9.4, 0.5), (4.4, 9.4, -0.5), (-3.6, 12.6, 0.9), (3.6, 12.6, -0.9)]) {
      s.koerper(gedreht(ovalPfad(Offset.zero, 1.5 * k, 3 * k), w, Offset(x + dx * k, y + dy * k)), const Color(0xFF55703E), h: 0.3);
    }
    final (m, q) = p.blatt('kuckuck')!;
    s.koerper(kreisPfad(m, q * 1.12), const Color(0xFF4E3220), h: 0.3);
    zifferblatt(c, s, m, q);
  }

  /// Die Klappe des Kuckucks sitzt unter dem Giebel.
  static Offset _klappe(Wandplan p) => p.ort['kuckuck']!.topCenter + Offset(0, 3.6 * p.k);

  static void _monduhr(Canvas c, Stift s, Wandplan p) {
    final (m, q) = p.blatt('mond')!;
    final k = p.k;
    s
      ..metall(kreisPfad(m, q * 1.22), _messing, h: 0.8 * k)
      ..koerper(kreisPfad(m, q * 1.06), const Color(0xFF1E2E5C), h: 0, glanz: 0.2, tief: 0.2);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      i % 3 == 0 ? s.koerper(gedreht(_stern(q * 0.13), w, m + Offset.fromDirection(w, q * 0.86)), golden, h: 0.1) : s.kreis(m + Offset.fromDirection(w, q * 0.87), q * 0.05, golden);
    }
    // Der Mond hat die Augen zu.
    s.koerper(kreisPfad(m, q * 0.56), const Color(0xFFF3DFA0), h: 0.2 * k, glanz: 0.2, tief: 0.2);
    for (final x in const [-0.2, 0.2]) {
      s.linie(Path()..addArc(Rect.fromCenter(center: m + Offset(x * q, -0.06 * q), width: 0.2 * q, height: 0.12 * q), 0.2, 2.7), const Color(0xFF7A5A2A), 0.05 * q);
    }
    s
      ..linie(Path()..addArc(Rect.fromCenter(center: m + Offset(0, 0.12 * q), width: 0.36 * q, height: 0.26 * q), 0.5, 2.1), const Color(0xFF9A5A3A), 0.055 * q)
      ..kreis(m + Offset(-0.33 * q, 0.1 * q), 0.07 * q, const Color(0x55E08A60))
      ..kreis(m + Offset(0.33 * q, 0.1 * q), 0.07 * q, const Color(0x55E08A60));
  }

  static Path _stern(double r) => vieleck([for (var i = 0; i < 10; i++) Offset.fromDirection(i * math.pi / 5 - math.pi / 2, i.isEven ? r : r * 0.45)]);

  static Rect _kasten(Wandplan p) {
    final r = p.ort['standuhr']!, k = p.k;
    return Rect.fromLTRB(r.center.dx - 3 * k, r.top + 13.6 * k, r.center.dx + 3 * k, r.bottom - 11 * k);
  }

  static void _standuhr(Canvas c, Stift s, Wandplan p) {
    final r = p.ort['standuhr']!, k = p.k, x = r.center.dx, kasten = _kasten(p);
    s
      ..koerper(Path()..addRect(Rect.fromLTRB(x - 4.2 * k, r.top + 12 * k, x + 4.2 * k, r.bottom - 5 * k)), _nuss, h: 0.9 * k)
      ..koerper(eckPfad(Offset(x, r.bottom - 5 * k), 11 * k, 10 * k, 0.4 * k), ton(_nuss, -0.08), h: 0.9 * k)
      ..koerper(
        Path()
          ..moveTo(x - 5.6 * k, r.top + 12.6 * k)
          ..lineTo(x - 5.6 * k, r.top + 4 * k)
          ..quadraticBezierTo(x - 5.4 * k, r.top + 2.4 * k, x - 3 * k, r.top + 2.2 * k)
          ..quadraticBezierTo(x, r.top - 1.6 * k, x + 3 * k, r.top + 2.2 * k)
          ..quadraticBezierTo(x + 5.4 * k, r.top + 2.4 * k, x + 5.6 * k, r.top + 4 * k)
          ..lineTo(x + 5.6 * k, r.top + 12.6 * k)
          ..close(),
        _nuss,
        h: 0.9 * k,
      )
      ..kreis(Offset(x, r.top + 1.6 * k), 0.6 * k, _messing)
      ..koerper(Path()..addRect(kasten), const Color(0xFF1E1410), h: 0)
      ..linie(Path()..addRect(kasten.inflate(0.3 * k)), _messing, 0.3 * k)
      ..koerper(eckPfad(Offset(x, r.bottom - 5 * k), 7.6 * k, 6.6 * k, 0.3 * k), ton(_nuss, 0.06), h: 0.2);
    final (m, q) = p.blatt('standuhr')!;
    s.metall(kreisPfad(m, q * 1.12), _messing, h: 0.3 * k);
    zifferblatt(c, s, m, q);
  }

  static Rect _skala(Wandplan p) {
    final r = p.ort['radio']!, k = p.k;
    return Rect.fromLTRB(r.right - 7.6 * k, r.top + 1.8 * k, r.right - 1.6 * k, r.top + 6 * k);
  }

  static void _radio(Canvas c, Stift s, Wandplan p) {
    final r = p.ort['radio']!, k = p.k, sk = _skala(p);
    s.koerper(Path()..addRRect(RRect.fromRectAndCorners(r, topLeft: Radius.circular(3 * k), topRight: Radius.circular(3 * k), bottomLeft: Radius.circular(0.5 * k), bottomRight: Radius.circular(0.5 * k))), const Color(0xFF8A5A34), h: 0.9 * k);
    final stoff = Rect.fromLTRB(r.left + 1.4 * k, r.top + 1.6 * k, sk.left - 1 * k, r.bottom - 1.4 * k);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(stoff, Radius.circular(1.2 * k))), const Color(0xFFCDB27E), h: 0);
    for (var y = stoff.top + 0.6 * k; y < stoff.bottom; y += 0.7 * k) {
      s.strich(Offset(stoff.left + 0.3 * k, y), Offset(stoff.right - 0.3 * k, y), const Color(0x447A5A2A), 0.2 * k);
    }
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(sk, Radius.circular(0.4 * k))), const Color(0xFF3A2E22), h: 0);
    for (final x in const [6.0, 3.2]) {
      s.metall(kreisPfad(Offset(r.right - x * k, r.bottom - 2.6 * k), 1.15 * k), _messing, h: 0.4 * k);
    }
  }

  static Rect _schirm(Wandplan p) => p.ort['telefon']!.deflate(0.7 * p.k);

  static void _telefon(Canvas c, Stift s, Wandplan p) {
    final r = p.ort['telefon']!, k = p.k;
    // Es lehnt an einem Stapel aus zwei Büchern.
    s
      ..koerper(eckPfad(Offset(r.center.dx + 0.6 * k, r.bottom - 1.2 * k), 12 * k, 2.2 * k, 0.3 * k), const Color(0xFF8A3F52), h: 0.6 * k)
      ..koerper(eckPfad(Offset(r.center.dx - 0.3 * k, r.bottom - 3.2 * k), 11 * k, 1.9 * k, 0.3 * k), const Color(0xFF3F6C78), h: 0.5 * k)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.1 * k))), const Color(0xFF26262E), h: 0.8 * k);
  }

  static void _wecker(Canvas c, Stift s, Wandplan p) {
    final r = p.ort['wecker']!, k = p.k;
    final (m, q) = p.blatt('wecker')!;
    for (final x in const [-1.0, 1.0]) {
      s
        ..strang(Path()
          ..moveTo(m.dx + x * 1.8 * k, m.dy + 2 * k)
          ..lineTo(m.dx + x * 2.8 * k, r.bottom), const Color(0xFF9A9CA8), 0.6 * k)
        ..metall(gedreht(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 1.7 * k), math.pi, math.pi), x * 0.6, m + Offset(x * 2 * k, -2.9 * k)), _messing, h: 0.3 * k);
    }
    s.koerper(kreisPfad(m, q * 1.18), const Color(0xFF3F8A86), h: 0.6 * k);
    zifferblatt(c, s, m, q);
  }

  // ------------------------------------------------------------- Was sich bewegt

  static void zeiger(Canvas c, Offset m, double r, double minuten, {Color farbe = _zeiger}) {
    void z(double w, double l, double b) => c.drawLine(m, m + Offset.fromDirection(w - math.pi / 2, l), Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = b
      ..color = farbe);
    z(minuten / 720 * 2 * math.pi, r * 0.5, r * 0.13);
    z(minuten / 60 * 2 * math.pi, r * 0.78, r * 0.09);
    c.drawCircle(m, r * 0.1, Paint()..color = farbe);
  }

  /// Ringe, die sich von etwas lösen, das gerade geschlagen hat. [puls] läuft von eins nach null.
  static void wellen(Canvas c, Offset m, double r, double puls, {Color farbe = golden}) {
    if (puls <= 0) return;
    for (final d in const [0.0, 0.25]) {
      final a = 1 - puls - d;
      if (a <= 0) continue;
      c.drawCircle(m, r * (1 + a * 0.8), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.09 * (1 - a)
        ..color = farbe.withValues(alpha: 0.8 * (1 - a)));
    }
    c.drawCircle(m, r * 1.3, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(m, r * 1.3, [farbe.withValues(alpha: 0.35 * puls), farbe.withValues(alpha: 0)]));
  }

  static void glocke(Canvas c, Wandplan p, double puls, double t) {
    final k = p.k, r = p.fenster, x = r.center.dx + 1.6 * k, oben = r.top + r.height * 0.4 + 1.2 * k, w = puls > 0 ? 0.6 * math.sin(t * 8) * puls : 0.0;
    c
      ..save()
      ..translate(x, oben)
      ..rotate(w);
    final s = Stift(c, 2420);
    s
      ..kreis(Offset(-0.9 * k * w, 2.5 * k), 0.32 * k, const Color(0xFF6A4A20))
      ..koerper(
        Path()
          ..moveTo(-0.4 * k, 0)
          ..quadraticBezierTo(-0.9 * k, 0.3 * k, -0.9 * k, 1.4 * k)
          ..lineTo(-1.4 * k, 2.3 * k)
          ..lineTo(1.4 * k, 2.3 * k)
          ..lineTo(0.9 * k, 1.4 * k)
          ..quadraticBezierTo(0.9 * k, 0.3 * k, 0.4 * k, 0)
          ..close(),
        _messing,
        h: 0.1,
      );
    c.restore();
  }

  static void kuckuck(Canvas c, Wandplan p, double raus, double t) {
    final k = p.k, m = _klappe(p), s = Stift(c, 2421);
    // Das Pendel mit seinem Blatt.
    final a = p.ort['kuckuck']!.topCenter + Offset(0, 12.2 * k), w = 0.3 * math.sin(t * 5);
    c
      ..save()
      ..translate(a.dx, a.dy)
      ..rotate(w);
    s
      ..strich(Offset.zero, Offset(0, 4 * k), const Color(0xFF6E4A2C), 0.3 * k)
      ..koerper(ovalPfad(Offset(0, 4.6 * k), 2 * k, 2.4 * k), const Color(0xFF8A5A34), h: 0.3);
    c.restore();
    s.koerper(eckPfad(m, 2.2 * k, 2.1 * k, 0.3 * k), const Color(0xFF1C120C), h: 0);
    if (raus < 0.05) {
      s.koerper(eckPfad(m, 2.2 * k, 2.1 * k, 0.3 * k), const Color(0xFF9A6A40), h: 0.2);
      return;
    }
    s.koerper(eckPfad(m + Offset(-1.7 * k, 0), 1.2 * k, 2.1 * k, 0.2 * k), const Color(0xFF9A6A40), h: 0.2);
    final v = m + Offset(0.3 * k, 0.5 * k * raus), q = (0.8 + 0.5 * raus) * k;
    s
      ..koerper(ovalPfad(v, 1.9 * q, 1.5 * q), const Color(0xFF5C8AA0), h: 0.4)
      ..koerper(kreisPfad(v + Offset(0.6 * q, -0.7 * q), 0.68 * q), const Color(0xFF6E9CB2), h: 0.3)
      ..koerper(vieleck([v + Offset(1.15 * q, -0.85 * q), v + Offset(2 * q, -0.75 * q), v + Offset(1.15 * q, -0.45 * q)]), const Color(0xFFE9A53A), h: 0.1)
      ..kreis(v + Offset(0.75 * q, -0.85 * q), 0.14 * q, const Color(0xFF14181E));
  }

  static void pendel(Canvas c, Wandplan p, double t) {
    final r = _kasten(p), k = p.k, s = Stift(c, 2422), w = 0.13 * math.sin(t * math.pi);
    c
      ..save()
      ..clipRect(r)
      ..translate(r.center.dx, r.top - 3 * k)
      ..rotate(w);
    s
      ..strich(Offset.zero, Offset(0, r.height - 1 * k), _messing, 0.36 * k)
      ..metall(kreisPfad(Offset(0, r.height - 1 * k), 1.7 * k), _messing, h: 0.4 * k);
    c.restore();
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0x33FFFFFF), Color(0x00FFFFFF), Color(0x22FFFFFF)], const [0, 0.4, 1]));
  }

  static void radiolicht(Canvas c, Wandplan p, double puls, double t) {
    final r = _skala(p), k = p.k, an = 0.55 + 0.45 * puls;
    c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.3 * k), Radius.circular(0.3 * k)), Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, [Color.fromRGBO(255, 214, 130, an), Color.fromRGBO(224, 150, 70, an)]));
    for (var i = 1; i < 8; i++) {
      final x = r.left + r.width * i / 8;
      c.drawLine(Offset(x, r.top + 0.8 * k), Offset(x, r.top + (i.isEven ? 2.2 : 1.6) * k), Paint()
        ..strokeWidth = 0.14 * k
        ..color = const Color(0xFF5A3A1A));
    }
    c.drawLine(Offset(r.left + r.width * 0.62, r.top + 0.6 * k), Offset(r.left + r.width * 0.62, r.bottom - 0.6 * k), Paint()
      ..strokeWidth = 0.26 * k
      ..color = const Color(0xFF7A2E3A));
  }

  static void schirm(Canvas c, Wandplan p, double puls, double minuten) {
    final r = _schirm(p), k = p.k, m = minuten.floor() % 720;
    c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(0.6 * k)), Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [misch(const Color(0xFF1C3350), const Color(0xFF7FC4E8), puls), misch(const Color(0xFF122036), const Color(0xFF3A7AA8), puls)]));
    maleText(c, '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}', r.center - Offset(0, 2.4 * k), 2.3 * k, const Color(0xFFF2F8FF));
    for (var i = 0; i < 2; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: r.center + Offset(0, (1.4 + i * 1.5) * k), width: (3.8 - i) * k, height: 0.7 * k), Radius.circular(0.35 * k)), Paint()..color = const Color(0x55FFFFFF));
    }
  }

  /// Ein kleines Schild mit den Sekunden. [auf] läuft von null bis eins.
  static void sekunden(Canvas c, Offset o, double s, double auf, double k) {
    if (auf < 0.02) return;
    final st = Stift(c, 2425), h = 3.4 * k * auf;
    st.koerper(gedreht(eckPfad(Offset.zero, h * 1.75, h, h * 0.14), -0.08, o), s == 0 ? const Color(0xFFCFE6C8) : const Color(0xFFF6DD96), h: 0.5 * k);
    maleText(c, s == 0 ? '0' : '+${s.round()}', o, h * 0.72, const Color(0xFF33261A));
  }

  static void stoppuhr(Canvas c, Wandplan p, double sekunden, {required bool laeuft, required double druck, double bis = 10}) {
    final m = p.stopp, r = p.stoppR, s = Stift(c, 2430);
    s
      ..linie(kreisPfad(m - Offset(0, r * 1.42), r * 0.2), const Color(0xFFB4B8C0), r * 0.08)
      ..metall(eckPfad(m - Offset(0, r * (1.16 - 0.07 * druck)), r * 0.34, r * 0.3, r * 0.06), const Color(0xFFC4C8CE), h: 0.4)
      ..metall(kreisPfad(m, r * 1.06), const Color(0xFFC4C8CE), h: 1.2 * p.k)
      ..koerper(kreisPfad(m, r * 0.93), const Color(0xFFFBF8EE), h: 0, glanz: 0.1, tief: 0.12);
    final n = bis.round();
    for (var i = 0; i < n * 5; i++) {
      final w = i / (n * 5) * 2 * math.pi - math.pi / 2, voll = i % 5 == 0;
      s.strich(m + Offset.fromDirection(w, r * 0.88), m + Offset.fromDirection(w, r * (voll ? 0.76 : 0.82)), const Color(0xFF2A2A34), r * (voll ? 0.035 : 0.018));
      if (voll) maleText(c, '${i ~/ 5}', m + Offset.fromDirection(w, r * 0.62), r * 0.2, const Color(0xFF2A2A34));
    }
    // Der Weg des Zeigers bleibt als Bogen stehen.
    final w = sekunden / bis * 2 * math.pi;
    if (w > 0.01) {
      c.drawArc(Rect.fromCircle(center: m, radius: r * 0.42), -math.pi / 2, w, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.09
        ..color = laeuft ? const Color(0x99E0943A) : const Color(0xCC3F8A86));
    }
    final z = Offset.fromDirection(w - math.pi / 2);
    s.strich(m - z * (r * 0.2), m + z * (r * 0.8), laeuft ? const Color(0xFFD0652A) : const Color(0xFF2A6A68), r * 0.05);
    s.metall(kreisPfad(m, r * 0.09), const Color(0xFFC4C8CE), h: 0.2);
  }

  /// Ein Faden von der gestarteten Uhr zur Stoppuhr.
  static void faden(Canvas c, Offset a, Offset b, double deckt) {
    if (deckt < 0.02) return;
    final m = Offset((a.dx + b.dx) / 2, math.max(a.dy, b.dy) + 2);
    c.drawPath(Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.35
      ..strokeCap = StrokeCap.round
      ..color = golden.withValues(alpha: 0.85 * deckt));
  }
}
