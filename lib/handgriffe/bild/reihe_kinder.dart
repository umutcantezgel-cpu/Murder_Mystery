import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Wachsmalkreide: Jeder Strich zittert ein wenig, und wo das Papier rau ist, bleibt es dunkel.
class _Kreide {
  _Kreide(this.c, int samen) : z = MaterialZufall(samen);

  final Canvas c;
  final MaterialZufall z;

  void zug(Path p, Color f, double b, {double zittern = 0.13}) {
    for (final m in p.computeMetrics()) {
      final n = math.max(2, (m.length / 0.8).ceil());
      for (final (breite, deckt) in const [(1.0, 0.62), (0.7, 0.6), (0.36, 0.55)]) {
        final versatz = Offset(z.zwischen(-1, 1), z.zwischen(-1, 1)) * b * 0.14;
        c.drawPath(
          Path()..addPolygon([
            for (var i = 0; i <= n; i++) m.getTangentForOffset(m.length * math.min(i / n, 0.9999))!.position + versatz + Offset(z.zwischen(-1, 1), z.zwischen(-1, 1)) * zittern,
          ], false),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = b * breite
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = f.withValues(alpha: deckt),
        );
      }
    }
  }

  void linie(Offset a, Offset e, Color f, double b) => zug(Path()..moveTo(a.dx, a.dy)..lineTo(e.dx, e.dy), f, b);

  /// Schnell ausgemalt, und nicht jeder Strich trifft den Rand.
  void fuelle(Path p, Color f, {double winkel = 0.9, double abstand = 0.72, double b = 0.8}) {
    final r = p.getBounds(), m = r.center, l = r.longestSide * 0.8 + 1, d = Offset(math.cos(winkel), math.sin(winkel)), q = Offset(-d.dy, d.dx);
    c
      ..save()
      ..clipPath(p);
    for (var t = -l; t < l; t += abstand) {
      final o = m + q * (t + z.zwischen(-0.12, 0.12));
      c.drawLine(o - d * l, o + d * l + Offset(z.zwischen(-0.4, 0.4), 0), Paint()
        ..strokeWidth = b * z.zwischen(0.75, 1.1)
        ..strokeCap = StrokeCap.round
        ..color = f.withValues(alpha: z.zwischen(0.55, 0.9)));
    }
    c.restore();
    zug(p, f, 0.5);
  }
}

/// Was die Kinder in der Nacht aus dem Fenster gesehen haben, von ihnen selbst gemalt: der gelbe Briefkasten und wer davorstand.
abstract final class Reihenkinder {
  static const _namen = {'gabel': 'Carla', 'haken': 'Oskar', 'faden': 'Bo', 'buch': 'Jette', 'schrauben': 'Mailin', 'decke': 'Fritzi', 'karren': 'Kasimir'};
  static Iterable<String> get motive => _namen.keys;

  static const _papier = Color(0xFF232845), _weiss = Color(0xFFF4F4FA), _gelb = Color(0xFFF7C531), _blau = Color(0xFF4C8FE8), _haut = Color(0xFFF3C6A0), _grau = Color(0xFFAFB6C6), _rot = Color(0xFFEE5A4A), _holz = Color(0xFFB9824E);

  /// Ein Blatt um seine Mitte, 38 mal 32.
  static void male(Canvas c, String motiv, int i) {
    final s = Stift(c, 160 + i), k = _Kreide(c, 260 + i), p = s.blatt(37.4, 31.4, wellig: 0.12);
    s.papier(p, _papier, h: 0.7, fasern: 50);
    c
      ..save()
      ..clipPath(p);
    final nr = _namen.keys.toList().indexOf(motiv);
    // Himmel, Mond und Schnee. Je später, desto dichter schneit es.
    k.zug(Path()..addArc(Rect.fromCircle(center: const Offset(-14, -11), radius: 2.4), 0.9, 4.4), _gelb, 0.8);
    k.zug(Path()..addArc(Rect.fromCircle(center: const Offset(-12.6, -11.6), radius: 2.1), 1.5, 3.1), _gelb, 0.6);
    for (var n = 0; n < 9 + nr * 5; n++) {
      s.kreis(Offset(k.z.zwischen(-18, 18), k.z.zwischen(-15, 7)), k.z.zwischen(0.16, 0.36), _weiss.withValues(alpha: 0.85));
    }
    final boden = Path()
      ..moveTo(-20, 9)
      ..quadraticBezierTo(-9, 7.4, 1, 8.8)
      ..quadraticBezierTo(11, 10, 20, 8.4)
      ..lineTo(20, 17)
      ..lineTo(-20, 17)
      ..close();
    k.fuelle(boden, const Color(0xFFDDE4F2), winkel: 0.12, abstand: 0.9, b: 0.95);
    switch (motiv) {
      case 'gabel':
        _gabel(k, s);
      case 'haken':
        _haken(k);
      case 'faden':
        _faden(k);
      case 'buch':
        _buch(k);
      case 'schrauben':
        _schrauben(k);
      case 'decke':
        _decke(k);
      default:
        _karren(k);
    }
    // Das raue Papier scheint überall durch.
    for (var n = 0; n < 900; n++) {
      s.kreis(Offset(k.z.zwischen(-18.6, 18.6), k.z.zwischen(-15.6, 15.6)), 0.09, _papier.withValues(alpha: 0.5));
    }
    final t = TextPainter(
      text: TextSpan(text: _namen[motiv], style: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontWeight: FontWeight.w700, fontSize: 4.6, height: 1, color: Color(0xFF3A4C9A))),
      textDirection: TextDirection.ltr,
    )..layout();
    t
      ..paint(c, Offset(-17, 10.4 + (i % 3) * 0.2))
      ..dispose();
    c.restore();
  }

  // ------------------------------------------------------------------ Was immer wieder vorkommt

  /// Der Kasten, um die Mitte seines Fußes. [schnee]: wie viel obendrauf noch liegt, von null bis eins.
  static void _kasten(_Kreide k, Offset o, {double w = 0, double schnee = 0, bool schrauben = true}) {
    k.c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final p = Path()
      ..moveTo(-4.4, 0)
      ..lineTo(-4.4, -10.6)
      ..quadraticBezierTo(-4.2, -14, 0, -14)
      ..quadraticBezierTo(4.2, -14, 4.4, -10.6)
      ..lineTo(4.4, 0)
      ..close();
    k
      ..fuelle(p, _gelb, winkel: 1.3)
      ..zug(p, const Color(0xFFB07D12), 0.42)
      // Der Schlitz mit Klappe und ein Posthorn, so gut es eben ging.
      ..linie(const Offset(-2.8, -9.6), const Offset(2.8, -9.6), const Color(0xFF1A1A22), 1)
      ..zug(Path()..addOval(Rect.fromCenter(center: const Offset(-0.3, -4.6), width: 2.8, height: 2.4)), const Color(0xFF1A1A22), 0.4)
      ..linie(const Offset(1, -5.2), const Offset(2.7, -6.4), const Color(0xFF1A1A22), 0.5);
    if (schrauben) {
      for (final x in const [-3.4, 3.4]) {
        k.zug(kreisPfad(Offset(x, -0.8), 0.45), const Color(0xFF6A6F7C), 0.4);
      }
    }
    if (schnee > 0) {
      final r = 5.2 - 10.4 * (1 - schnee);
      k.fuelle(
        Path()
          ..moveTo(5.2, -11.6)
          ..quadraticBezierTo(5.4, -16.4, math.max(-5.2, -r), -16.2)
          ..lineTo(math.max(-5.2, -r), -13.6)
          ..quadraticBezierTo(2.6, -14.4, 5.2, -11.6),
        _weiss,
        winkel: 0.1,
      );
    }
    k.c.restore();
  }

  /// Jemand im Mantel. Hände sind Punkte, Gesichter zwei Punkte und ein Strich.
  static void _mensch(_Kreide k, Offset fuss, Color mantel, {required Offset links, required Offset rechts, double beuge = 0, double hoch = 1, Color muetze = _grau, double mund = 0, Color schuhe = const Color(0xFF15161E), double schuh = 1}) {
    final h = Offset(fuss.dx + beuge * 4, fuss.dy - 13.4 * hoch), sch = Offset(fuss.dx + beuge * 2.6, fuss.dy - 9.6 * hoch);
    for (final x in const [-1.3, 1.3]) {
      k
        ..linie(fuss + Offset(x, -4), fuss + Offset(x, -0.6), const Color(0xFF9AA2B4), 0.8)
        ..linie(fuss + Offset(x - 0.4, -0.3), fuss + Offset(x + 1.1 * schuh, -0.3), schuhe, 0.9 * schuh);
    }
    k
      ..fuelle(vieleck([sch + const Offset(-1.3, -0.6), sch + const Offset(1.3, -0.6), fuss + const Offset(3.2, -3.4), fuss + const Offset(-3.2, -3.4)]), mantel, winkel: 1.1)
      ..linie(sch + const Offset(-0.8, 0.4), links, mantel, 1.1)
      ..linie(sch + const Offset(0.8, 0.4), rechts, mantel, 1.1)
      ..fuelle(kreisPfad(h, 2.3), _haut, winkel: 0.4, abstand: 0.46)
      ..fuelle(Path()..addArc(Rect.fromCircle(center: h + const Offset(0, -0.4), radius: 2.5), math.pi, math.pi)..close(), muetze, winkel: 0.2)
      ..zug(kreisPfad(h + const Offset(0, -3.1), 0.4), _weiss, 0.7);
    for (final x in const [-0.6, 0.9]) {
      k.zug(kreisPfad(h + Offset(x, 0.3), 0.1), const Color(0xFF15161E), 0.45);
    }
    k.zug(Path()..moveTo(h.dx - 0.7, h.dy + 1.3)..quadraticBezierTo(h.dx + 0.2, h.dy + 1.3 + mund, h.dx + 1, h.dy + 1.3), const Color(0xFF8A2F2A), 0.32);
    for (final q in [links, rechts]) {
      k.zug(kreisPfad(q, 0.35), _haut, 0.7);
    }
  }

  /// Das Papier über dem Schlitz. [ab]: wie weit es sich gelöst hat.
  static void _zettel(_Kreide k, Offset o, double ab) {
    final p = ab <= 0
        ? vieleck([o + const Offset(-3.6, -1.8), o + const Offset(3.6, -1.9), o + const Offset(3.5, 1.8), o + const Offset(-3.5, 1.9)])
        : (Path()
          ..moveTo(o.dx + 3.6, o.dy - 1.9)
          ..lineTo(o.dx + 3.5, o.dy + 1.8)
          ..lineTo(o.dx + 3.4 - 5 * (1 - ab), o.dy + 1.9)
          ..quadraticBezierTo(o.dx - 2.2 - ab * 3, o.dy - 0.8 - ab * 2.4, o.dx - 3.4 - ab * 3.4, o.dy - 4 + ab * 1.6)
          ..lineTo(o.dx - 1.6 - ab * 3, o.dy - 6 + ab)
          ..quadraticBezierTo(o.dx + 0.6, o.dy - 3.4, o.dx + 3.6, o.dy - 1.9)
          ..close());
    k.fuelle(p, _weiss, winkel: 0.5, abstand: 0.5);
    for (final q in ab <= 0 ? const [Offset(-3.6, -1.8), Offset(3.6, -1.8), Offset(-3.5, 1.8), Offset(3.5, 1.8)] : const [Offset(3.6, -1.8), Offset(3.5, 1.8)]) {
      k.linie(o + q - const Offset(0.7, -0.4), o + q + const Offset(0.7, -0.4), const Color(0xFFE8A9C0), 0.7);
    }
  }

  // ------------------------------------------------------------------ Sieben Besuche

  static void _gabel(_Kreide k, Stift s) {
    _kasten(k, const Offset(8.4, 9), schnee: 0.62);
    // Mit dem Ärmel einmal quer: Der Schnee fliegt.
    for (final (x, y) in const [(2.6, -8.4), (1.2, -10.6), (4.0, -11.0), (-0.4, -8.0), (5.4, -9.4), (0.8, -6.0)]) {
      k.zug(kreisPfad(Offset(x, y), 0.45), _weiss, 0.8);
    }
    _mensch(k, const Offset(-4.4, 9.4), const Color(0xFF5FA66A), links: const Offset(-9.6, 1), rechts: const Offset(3.4, -4.6), mund: 0.9, muetze: _rot);
    // Die Gabel ist größer als die Frau. So war es auch.
    k.linie(const Offset(-10.6, 10), const Offset(-8.6, -7), _grau, 1);
    k.zug(Path()..moveTo(-11.8, -12.6)..lineTo(-11.4, -8.6)..quadraticBezierTo(-8.6, -5.6, -5.8, -8)..lineTo(-5.2, -12)..moveTo(-8.5, -7)..lineTo(-8.4, -12.6), _grau, 0.9);
  }

  static void _haken(_Kreide k) {
    _kasten(k, const Offset(8.4, 9));
    // Es riecht nach Hering. Riechen malt man grün.
    for (final x in const [4.4, 7.4, 10.4]) {
      k.zug(Path()..moveTo(x, -2.4)..quadraticBezierTo(x - 1.6, -4.2, x, -6)..quadraticBezierTo(x + 1.6, -7.8, x, -9.6), const Color(0xFF8FCB5A), 0.55);
    }
    _mensch(k, const Offset(-6.4, 9.4), const Color(0xFF4F7FB8), links: const Offset(-9.4, 1), rechts: const Offset(-2, 1), mund: -0.9, muetze: const Color(0xFF3E4A6A));
    k
      ..zug(Path()..moveTo(-9.4, 1)..lineTo(-10.2, -0.6)..lineTo(-6.8, -3.2), const Color(0xFF4F7FB8), 1.1)
      ..zug(kreisPfad(const Offset(-6, -3.3), 0.4), const Color(0xFFE0A880), 0.8);
    k
      ..linie(const Offset(-10, 4.4), const Offset(4.4, -0.8), _holz, 0.9)
      ..zug(Path()..moveTo(4.4, -0.8)..lineTo(6.6, -1.4)..quadraticBezierTo(8, 0.6, 6.2, 1.2)..quadraticBezierTo(5.2, 1.2, 5.4, 0.2), _grau, 0.7);
  }

  static void _faden(_Kreide k) {
    // Der Lichtkegel zuerst, damit alles andere darin steht.
    k.fuelle(vieleck(const [Offset(-3.4, -2.6), Offset(12, -9), Offset(12.6, 4)]), const Color(0xFFFFEFA0).withValues(alpha: 0.7), winkel: 0.05, abstand: 1.5);
    _kasten(k, const Offset(8.4, 9));
    _zettel(k, const Offset(8.4, -0.4), 0);
    _mensch(k, const Offset(-7.4, 9.4), const Color(0xFF8A5AA8), links: const Offset(-4.4, -2.4), rechts: const Offset(-1.4, 4.2), muetze: const Color(0xFF6A3E88));
    k
      ..linie(const Offset(-5.4, -2.4), const Offset(-3.2, -2.6), const Color(0xFF15161E), 1.5)
      ..zug(Path()..moveTo(4.6, 0.8)..cubicTo(2, -1, 3, 6, 0.6, 4)..cubicTo(-1.4, 2.4, -2, 6, -0.6, 7.4)..cubicTo(1, 8.8, 2.6, 6.6, 1.2, 6), _rot, 0.6);
  }

  static void _buch(_Kreide k) {
    _kasten(k, const Offset(8.4, 9));
    _zettel(k, const Offset(8.4, -0.4), 0.35);
    _mensch(k, const Offset(-6, 9.4), const Color(0xFFB8604A), links: const Offset(-8.6, 3.4), rechts: const Offset(2.4, -3.6), mund: -0.7, muetze: const Color(0xFFD9A441));
    // Das Buch. Es ist so dick, dass es fast allein steht.
    final b = vieleck(const [Offset(-14.6, 0.6), Offset(-8, -0.4), Offset(-7.4, 6), Offset(-14, 7)]);
    k
      ..fuelle(b, const Color(0xFF7A4A2E), winkel: 0.3)
      ..linie(const Offset(-14.2, 7.6), const Offset(-7.4, 6.6), _weiss, 0.5)
      ..linie(const Offset(-14.2, 8.2), const Offset(-7.4, 7.2), _weiss, 0.4)
      ..linie(const Offset(-12.8, 2.2), const Offset(-9.6, 1.8), _gelb, 0.5)
      // Ein Seufzer.
      ..zug(Path()..moveTo(-2.6, -3)..cubicTo(0, -4.4, 1.2, -7.4, -0.6, -7.8)..cubicTo(-2.2, -8, -2, -5.8, -0.4, -6.2), const Color(0xFFA9C6F0), 0.55);
  }

  static void _schrauben(_Kreide k) {
    _kasten(k, const Offset(10.2, 9), w: 0.3, schrauben: false);
    k.c
      ..save()
      ..translate(13, -0.4)
      ..rotate(0.3);
    _zettel(k, Offset.zero, 1);
    k.c.restore();
    // Ärmel bis zum Boden, und irgendwo darin ein Schraubenschlüssel.
    _mensch(k, const Offset(-4.6, 9.4), const Color(0xFF3F8F9A), links: const Offset(-9.4, 6.6), rechts: const Offset(2.4, 6.4), beuge: 0.5, mund: 1.2, muetze: const Color(0xFFE88A3A));
    k
      ..linie(const Offset(-5, 1.6), const Offset(-9.6, 8.6), const Color(0xFF3F8F9A), 1.9)
      ..linie(const Offset(-2, 1.2), const Offset(3, 8.2), const Color(0xFF3F8F9A), 1.9)
      ..linie(const Offset(3, 7.6), const Offset(5.6, 5), _grau, 0.9)
      ..zug(Path()..addArc(Rect.fromCircle(center: const Offset(6.3, 4.2), radius: 1.1), 0, 4.6), _grau, 0.7);
    for (final o in const [Offset(2.6, -3), Offset(5, 1.6), Offset(0.4, -7.6), Offset(16.4, 6)]) {
      k
        ..zug(kreisPfad(o, 0.7), _grau, 0.6)
        ..linie(o + const Offset(0.5, 0.7), o + const Offset(1.4, 2), _grau, 0.5);
    }
    // Rums.
    for (var n = 0; n < 7; n++) {
      final w = -0.5 + n * 0.5, d = Offset(math.cos(w), -math.sin(w).abs() * 0.7);
      k.linie(const Offset(12, 10.4) + d * 3.4, const Offset(12, 10.4) + d * 6, const Color(0xFFFFE27A), 0.55);
    }
  }

  static void _decke(_Kreide k) {
    // Auf der Nase, die Klappe im Schnee.
    _kasten(k, const Offset(17, 5.4), w: -math.pi / 2, schrauben: false);
    k.fuelle(
      Path()
        ..moveTo(5, 11.4)
        ..quadraticBezierTo(4.4, 1.6, 8, 0)
        ..quadraticBezierTo(12, -0.8, 14.6, 0.2)
        ..quadraticBezierTo(15.6, 5, 15.2, 11.6)
        ..quadraticBezierTo(10, 10.4, 5, 11.4),
      _blau,
      winkel: 0.7,
    );
    for (final x in const [6.4, 8.8, 11.2, 13.6]) {
      k.linie(Offset(x, 10.6), Offset(x - 0.2, 12), _weiss, 0.4);
    }
    _mensch(k, const Offset(-4, 9.4), const Color(0xFF8E8374), links: const Offset(3, 2.4), rechts: const Offset(5, 1.4), beuge: 0.75, hoch: 0.92, mund: 0.9, muetze: const Color(0xFFC9CDD6), schuhe: _rot, schuh: 1.7);
    k.zug(Path()..moveTo(-3.4, -0.8)..quadraticBezierTo(-0.8, 3, 1, 0.2), _weiss, 0.9);
  }

  static void _karren(_Kreide k) {
    k.fuelle(
      Path()
        ..moveTo(3.6, 11)
        ..quadraticBezierTo(4, 3, 8, 2.4)
        ..quadraticBezierTo(14, 1.6, 17, 4)
        ..quadraticBezierTo(18, 8, 17.6, 11.2)
        ..close(),
      _blau,
      winkel: 0.5,
    );
    k.fuelle(Path()..moveTo(5, 4.4)..quadraticBezierTo(10, 0.2, 16.4, 3.2)..quadraticBezierTo(11, 3.4, 5, 4.4), _weiss, winkel: 0.1);
    _mensch(k, const Offset(-3, 9.4), const Color(0xFF5A6072), links: const Offset(-7.6, 1.8), rechts: const Offset(-0.4, 5.4), muetze: const Color(0xFF3E5A7A));
    // Der Karren: zwei Räder, eine Schaufel, ein Griff.
    k
      ..linie(const Offset(-8, 1.4), const Offset(-11.6, 9), _rot, 1)
      ..linie(const Offset(-10.4, 0.6), const Offset(-14, 8.2), _rot, 1)
      ..linie(const Offset(-8, 1.4), const Offset(-10.4, 0.6), _rot, 0.9)
      ..linie(const Offset(-10, 5), const Offset(-12.4, 4.2), _rot, 0.8)
      ..linie(const Offset(-11.6, 9), const Offset(-6.8, 10.4), _grau, 1);
    for (final o in const [Offset(-11.8, 9), Offset(-14.8, 8)]) {
      k
        ..zug(kreisPfad(o, 1.7), const Color(0xFF15161E), 0.9)
        ..zug(kreisPfad(o, 0.5), _grau, 0.6);
    }
  }

  // ------------------------------------------------------------------ Wo man sie auslegt

  /// Der Boden im Teppichlager, zwischen Kissen und Kreiden.
  static void raum(Canvas c, Stift s, Rect r) {
    maleHolz(s, Path()..addRect(r), const Color(0xFF7A5232), h: 0.1);
    for (var x = 0.0; x < r.width; x += 15) {
      s.strich(Offset(x, 0), Offset(x, r.height), const Color(0x66301C0E), 0.35);
    }
    s
      ..hauch(Offset(r.width * 0.72, r.height * 0.16), r.longestSide * 0.5, const Color(0x44FFD79A))
      ..hauch(Offset(0, r.height), r.longestSide * 0.45, const Color(0x55100804));
    // Ein Teppich ragt unten herein, mit Fransen.
    final y = r.height * (r.height > r.width ? 0.86 : 0.9), t = Path()..addRect(Rect.fromLTRB(-2, y, r.width * 0.62, r.height + 3));
    s.koerper(t, const Color(0xFF7E3A34), h: 0.6);
    for (final (i, f) in const [Color(0xFFD9B26A), Color(0xFF2F4A5A), Color(0xFFD9B26A)].indexed) {
      s.strich(Offset(0, y + 1.6 + i * 1.5), Offset(r.width * 0.62, y + 1.6 + i * 1.5), f, i == 1 ? 0.8 : 0.35);
    }
    for (var x = 0.6; x < r.width * 0.62; x += 1.3) {
      s.strich(Offset(x, y), Offset(x + s.z.zwischen(-0.3, 0.3), y - s.z.zwischen(1.2, 1.8)), const Color(0xFFE6D2A4), 0.25);
    }
    // Die Kreiden liegen, wo sie zuletzt gebraucht wurden.
    for (final (x, f) in const [(0.1, _gelb), (0.24, _blau), (0.4, _rot), (0.55, Color(0xFF5FA66A)), (0.8, Color(0xFF8A5AA8)), (0.92, _weiss)]) {
      final o = Offset(r.width * x, r.height * (r.height > r.width ? 0.83 : 0.95) + s.z.zwischen(-1, 1)), w = s.z.zwischen(-0.9, 0.9);
      s
        ..koerper(gedreht(eckPfad(Offset.zero, 5.6, 1.3, 0.4), w, o), f, h: 0.4)
        ..koerper(gedreht(eckPfad(const Offset(0.6, 0), 3, 1.4, 0.1), w, o), ton(f, -0.3), h: 0);
    }
  }
}
