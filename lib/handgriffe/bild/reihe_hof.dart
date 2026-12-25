import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Ein Hof auf dem Berg gegenüber, durchs Fernrohr gesehen: Frau Nothnagel zeichnet auf Millimeterpapier, was im Kreis zu sehen
/// ist. Spuren im Schnee verschwinden nicht, Stühle kommen an, und irgendwann ist die Schranke zu.
abstract final class Reihenhof {
  static const motive = ['kombi', 'spuren', 'gold', 'stuehle', 'schranke', 'probe'];

  static const _mitte = Offset(0, -2.4), _r = 16.8;
  static const _schnee = Color(0xFFE3EAF2), _spur = Color(0xFF8E9DB4), _grau = Color(0xFF7D858E), _gold = Color(0xFFDDA83A);

  /// Wo der Wagen steht, wenn er im Hof steht.
  static const _platz = Offset(-2.5, 5.2);

  /// Ein Zettel um seine Mitte, 37 mal 41.
  static void male(Canvas c, String motiv, int i) {
    final s = Stift(c, 520 + i), blatt = s.blatt(36.4, 40.4, wellig: 0.05);
    s.papier(blatt, const Color(0xFFF3F1E4), h: 0.7);
    c
      ..save()
      ..clipPath(blatt);
    for (var x = -18.0; x <= 18; x += 1) {
      s.strich(Offset(x, -20.4), Offset(x, 20.4), Color(x % 5 == 0 ? 0x4488A8B8 : 0x2288A8B8), 0.1);
    }
    for (var y = -20.0; y <= 20; y += 1) {
      s.strich(Offset(-18.4, y), Offset(18.4, y), Color(y % 5 == 0 ? 0x4488A8B8 : 0x2288A8B8), 0.1);
    }
    c.restore();
    _rand(c, s, i);
    final kreis = kreisPfad(_mitte, _r);
    c
      ..save()
      ..clipPath(kreis)
      ..translate(_mitte.dx, _mitte.dy);
    _hof(c, s, motiv);
    // Zum Rand hin wird es dunkler, wie in jedem Rohr.
    c.drawRect(const Rect.fromLTWH(-17, -17, 34, 34), Paint()..shader = ui.Gradient.radial(Offset.zero, _r, const [Color(0x00101828), Color(0x00101828), Color(0xAA101828)], const [0, 0.76, 1]));
    _fadenkreuz(s);
    c.restore();
    s
      ..linie(kreis, const Color(0xFF2B3038), 0.7)
      ..linie(kreisPfad(_mitte, _r + 0.75), const Color(0x882B3038), 0.16);
  }

  /// Was sie dazuschreibt: Entfernung und Winkel. Die Uhrzeit ist ihr nicht wichtig.
  static void _rand(Canvas c, Stift s, int i) {
    const tinte = Color(0xFF2F4A78);
    final t = TextPainter(
      text: const TextSpan(text: '812 m', style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 3.6, height: 1, color: tinte)),
      textDirection: TextDirection.ltr,
    )..layout();
    t
      ..paint(c, Offset(17 - t.width, 15.6))
      ..dispose();
    s
      ..schrift(const Rect.fromLTRB(-16.8, 15.8, 2, 19.2), 2, tinte.withValues(alpha: 0.75))
      ..linie(
        Path()
          ..moveTo(-16.9, -13.6)
          ..lineTo(-16.9, -18.6)
          ..lineTo(-11.6, -18.6)
          ..moveTo(-16.9, -16)
          ..quadraticBezierTo(-14.6, -16.2, -14.3, -18.6),
        tinte.withValues(alpha: 0.8),
        0.18,
      );
  }

  static void _fadenkreuz(Stift s) {
    const f = Color(0x66202630);
    s
      ..strich(const Offset(-17, 0), const Offset(17, 0), f, 0.1)
      ..strich(const Offset(0, -17), const Offset(0, 17), f, 0.1);
    for (var x = -14.0; x <= 14; x += 2) {
      s
        ..strich(Offset(x, -0.4), Offset(x, 0.4), f, 0.1)
        ..strich(Offset(-0.4, x), Offset(0.4, x), f, 0.1);
    }
  }

  // --------------------------------------------------------------------- Hof

  static void _hof(Canvas c, Stift s, String motiv) {
    final n = math.max(0, motive.indexOf(motiv)), nacht = n == 5;
    Color f(Color x) => nacht ? misch(x, const Color(0xFF1C2A4A), 0.62) : x;
    const alles = Rect.fromLTWH(-17, -17, 34, 34);
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(const Offset(0, -17), const Offset(0, -5), [f(const Color(0xFF9FB2C8)), f(const Color(0xFFD5DEE8))]));
    // Wald hinter dem Haus.
    for (var i = 0; i < 17; i++) {
      final x = -17 + i * 2.1 + s.z.zwischen(-0.5, 0.5);
      _tanne(s, Offset(x, -4.4 + s.z.zwischen(-0.4, 0.4)), 7.5 + s.z.naechste() * 4.5, f(ton(const Color(0xFF47614F), s.z.zwischen(-0.1, 0.1))), f(const Color(0xFFD9E3EC)));
    }
    _haus(c, s, f, nacht);
    // Der Hof und die Straße, die unten hinausführt.
    c.drawRect(const Rect.fromLTRB(-17, -3.6, 17, 17), Paint()..shader = ui.Gradient.linear(const Offset(0, -3.6), const Offset(0, 17), [f(const Color(0xFFCBD6E3)), f(_schnee)]));
    if (nacht) {
      c.drawPath(vieleck(const [Offset(-11.6, -3.6), Offset(3.4, -3.6), Offset(6.4, 6), Offset(-15.5, 6)]), Paint()..shader = ui.Gradient.linear(const Offset(0, -3.6), const Offset(0, 6), const [Color(0x99FFD27A), Color(0x00FFD27A)]));
    }
    final strasse = Path()
      ..moveTo(6.6, 11)
      ..quadraticBezierTo(9, 13.4, 8, 17)
      ..lineTo(17, 17)
      ..lineTo(17, 11.4)
      ..quadraticBezierTo(14, 10.4, 12.4, 8)
      ..close();
    c.drawPath(strasse, Paint()..color = f(const Color(0xFFCFD8E3)));
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(s.z.zwischen(-16, 16), s.z.zwischen(-2, 16)), s.z.zwischen(0.06, 0.16), f(const Color(0xFFFFFFFF)));
    }
    if (n >= 1) _spuren(s, f, n);
    if (n >= 3) _fuesse(s, f, n);
    _hecke(s, f);
    // Von hinten nach vorn.
    switch (motiv) {
      case 'spuren':
        // Wo er gestanden hat, ist es dunkel geblieben.
        s.koerper(gedreht(eckPfad(Offset.zero, 9, 2.6, 0.9), 0.03, _platz + const Offset(0, 0.4)), const Color(0xFFB2BDCB), h: 0);
        _schranke(s, f, zu: false);
        _kombi(c, s, const Offset(11.6, 13), f, rechts: true);
      case 'gold':
        _lieferwagen(c, s, _platz + const Offset(0.6, -0.4), f, offen: true);
        for (final (o, klapp) in const [(Offset(-13, 3.4), false), (Offset(-11, 3), false), (Offset(-12.4, 5.8), true)]) {
          _stuhl(s, o, f, klapp: klapp);
        }
        _mensch(s, const Offset(-10.4, 7.6), f(const Color(0xFFC7862E)), f, traegt: true);
        _schranke(s, f, zu: false);
      case 'stuehle':
        _lieferwagen(c, s, _platz + const Offset(-6.4, -3.4), f, offen: true);
        for (var z = 0; z < 5; z++) {
          for (var i = 0; i < 6 - (z == 4 ? 1 : 0); i++) {
            _stuhl(s, Offset(-12.4 + i * 3 + z * 0.8 + s.z.zwischen(-0.3, 0.3), 2.8 + z * 2.4), f, klapp: z > 0 || i > 3);
          }
        }
        _mensch(s, const Offset(4.4, 1), f(const Color(0xFFC7862E)), f, traegt: true);
        _schranke(s, f, zu: false);
        _kombi(c, s, const Offset(12.2, 12.4), f, rechts: false, licht: true);
        _mensch(s, const Offset(5.6, 13.6), f(const Color(0xFF4C5A74)), f, wartet: true);
      case 'schranke':
        _kombi(c, s, _platz, f);
        _lieferwagen(c, s, const Offset(12.6, 14.6), f, rechts: true);
        _schranke(s, f, zu: true);
      case 'probe':
        _kombi(c, s, _platz, f, schnee: 0.5);
        _schranke(s, f, zu: true);
      case _:
        _kombi(c, s, _platz, f, schnee: 1);
        _schranke(s, f, zu: false);
    }
  }

  static void _tanne(Stift s, Offset fuss, double h, Color f, Color schnee) {
    for (var i = 0; i < 3; i++) {
      final y = fuss.dy - h * (0.12 + i * 0.27), b = h * (0.26 - i * 0.065);
      s
        ..koerper(vieleck([Offset(fuss.dx, y - h * 0.38), Offset(fuss.dx + b, y), Offset(fuss.dx - b, y)]), ton(f, i * 0.05), h: 0)
        ..strich(Offset(fuss.dx - b * 0.72, y - h * 0.07), Offset(fuss.dx - b * 0.16, y - h * 0.28), schnee, 0.26);
    }
  }

  /// Das alte Funkhaus: lang, flach, ein großes Fenster und ein Mast.
  static void _haus(Canvas c, Stift s, Color Function(Color) f, bool nacht) {
    final rot = f(const Color(0xFFC05040)), weiss = f(const Color(0xFFEDEDED));
    for (final (i, y) in [for (var y = -17.0; y < -9; y += 1.6) y].indexed) {
      s.strich(Offset(3.2, y), Offset(3.2, y + 1.6), i.isEven ? rot : weiss, 0.7);
    }
    for (final y in const <double>[-15.4, -13]) {
      s
        ..strich(Offset(1.6, y), Offset(4.8, y), f(const Color(0xFF5A616C)), 0.22)
        ..kreis(Offset(1.6, y), 0.4, f(const Color(0xFFD8DDE4)))
        ..kreis(Offset(4.8, y), 0.4, f(const Color(0xFFD8DDE4)));
    }
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(-13.4, -10.4, 13, -3.4)), f(const Color(0xFFC9B699)), h: 0.4)
      ..koerper(Path()..addRect(const Rect.fromLTRB(6.4, -12, 14.6, -3.4)), f(const Color(0xFFA8937A)), h: 0.4)
      // Schnee liegt auf dem Dach wie ein Kissen.
      ..koerper(
        Path()
          ..moveTo(-14.2, -10.2)
          ..quadraticBezierTo(-14, -11.8, -11, -11.6)
          ..lineTo(5, -11.6)
          ..quadraticBezierTo(6.6, -11.6, 6.6, -10.2)
          ..close(),
        f(const Color(0xFFF1F5FA)),
        h: 0.2,
      )
      ..koerper(eckPfad(const Offset(10.5, -12.2), 9, 1.3, 0.6), f(const Color(0xFFF1F5FA)), h: 0.2);
    // Tür und zwei kleine Fenster rechts.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(9.2, -7.6, 11.8, -3.4)), f(const Color(0xFF5B3A2C)), h: 0)
      ..kreis(const Offset(11.3, -5.4), 0.16, _gold);
    const fenster = Rect.fromLTRB(-11.6, -9, 3.6, -4.2);
    if (nacht) {
      s.hauch(fenster.center, 13, const Color(0x88FFC861));
      c.drawRect(fenster, Paint()..shader = ui.Gradient.linear(fenster.topCenter, fenster.bottomCenter, const [Color(0xFFFFE9A8), Color(0xFFFFC75C)]));
      const dunkel = Color(0xFF4A2F1C);
      for (var i = 0; i < 9; i++) {
        final o = Offset(-10.6 + i * 1.66, -4.3);
        _lehne(s, o, dunkel);
        if (i == 5) {
          // Eine Person, ganz gerade, die Hände im Schoß.
          s
            ..kreis(o + const Offset(0.15, -3.5), 0.62, dunkel)
            ..koerper(Path()..moveTo(o.dx - 0.5, -5.3)..quadraticBezierTo(o.dx - 0.55, -7.2, o.dx + 0.1, -7.3)..quadraticBezierTo(o.dx + 0.8, -7.2, o.dx + 0.8, -5.6)..lineTo(o.dx + 1.5, -5.5)..lineTo(o.dx + 1.5, -4.3)..lineTo(o.dx + 1.1, -4.3)..lineTo(o.dx + 1, -5)..lineTo(o.dx - 0.5, -5)..close(), dunkel, h: 0);
        }
      }
    } else {
      c.drawRect(fenster, Paint()..shader = ui.Gradient.linear(fenster.topLeft, fenster.bottomRight, const [Color(0xFF4A5C70), Color(0xFF2B3846)]));
      s
        ..koerper(vieleck(const [Offset(-9, -9), Offset(-6.6, -9), Offset(-9, -4.2), Offset(-11.4, -4.2)]), const Color(0x33FFFFFF), h: 0)
        ..koerper(vieleck(const [Offset(-0.4, -9), Offset(0.6, -9), Offset(-1.8, -4.2), Offset(-2.8, -4.2)]), const Color(0x22FFFFFF), h: 0);
    }
    s.linie(Path()..addRect(fenster), f(const Color(0xFF6B4A34)), 0.5);
    for (final x in const <double>[-7.8, -4, -0.2]) {
      s.strich(Offset(x, -9), Offset(x, -4.2), f(const Color(0xFF6B4A34)), 0.3);
    }
  }

  static void _lehne(Stift s, Offset o, Color f) => s
    ..strich(o, o + const Offset(0, -2.3), f, 0.26)
    ..strich(o + const Offset(0, -1), o + const Offset(1.1, -1), f, 0.36)
    ..strich(o + const Offset(1.1, -1), o + const Offset(1.1, 0), f, 0.22);

  /// Zwei Rillen, vom Platz in der Mitte bis hinaus. Je später, desto mehr davon.
  static void _spuren(Stift s, Color Function(Color) f, int n) {
    void paar(Offset a, Offset m, Offset e, double staerke) {
      for (final d in const [Offset(-0.5, -0.75), Offset(0.5, 0.75)]) {
        final p = Path()
          ..moveTo(a.dx + d.dx, a.dy + d.dy)
          ..quadraticBezierTo(m.dx + d.dx, m.dy + d.dy, e.dx + d.dx * 2, e.dy + d.dy);
        s
          ..linie(p.shift(const Offset(0, 0.24)), f(const Color(0xFFFAFCFF)), staerke)
          ..linie(p, f(_spur), staerke);
      }
    }

    paar(_platz + const Offset(-3, 0.8), const Offset(6, 6), const Offset(13, 17), 0.42);
    if (n >= 3) paar(const Offset(-10, 3), const Offset(4, 3.4), const Offset(12, 17), 0.42);
    if (n >= 4) {
      paar(const Offset(-11, 4), const Offset(2, 9), const Offset(11, 17), 0.42);
      paar(const Offset(-4, 7.4), const Offset(5, 8.4), const Offset(12.6, 17), 0.36);
    }
  }

  /// Zwischen Wagen und Haus ist jemand sehr oft hin und her gelaufen.
  static void _fuesse(Stift s, Color Function(Color) f, int n) {
    for (var i = 0; i < 70; i++) {
      final u = s.z.naechste(), o = Offset.lerp(const Offset(-10, 6), const Offset(9.6, -2.6), u)! + Offset(s.z.zwischen(-2.4, 2.4), s.z.zwischen(-1, 1.6));
      if (o.dy < -3) continue;
      s.kreis(o, 0.2, f(_spur).withValues(alpha: 0.75));
    }
  }

  static void _hecke(Stift s, Color Function(Color) f) {
    for (var i = 0; i < 10; i++) {
      final o = Offset(-16.4 + i * 2.2, 15.8 - math.sin(i * 0.4) * 1.1);
      s
        ..kreis(o, 1.7, f(ton(const Color(0xFF55705C), i.isEven ? 0 : -0.12)))
        ..koerper(ovalPfad(o - const Offset(0.1, 1.25), 2, 0.8), f(const Color(0xFFF6F9FC)), h: 0);
    }
  }

  static void _schranke(Stift s, Color Function(Color) f, {required bool zu}) {
    const fuss = Offset(5.6, 11.2);
    final w = zu ? 0.1 : -1.2;
    s.koerper(eckPfad(fuss + const Offset(0, -0.3), 1.5, 2.6, 0.3), f(const Color(0xFF4A505A)), h: 0.5);
    for (var i = 0; i < 6; i++) {
      Offset p(double l) => fuss + const Offset(0, -1.2) + Offset(math.cos(w), math.sin(w)) * l;
      s
        ..strich(p(i * 1.55) + const Offset(0.12, 0.2), p((i + 1) * 1.55) + const Offset(0.12, 0.2), const Color(0x44101828), 0.8)
        ..strich(p(i * 1.55), p((i + 1) * 1.55), f(i.isEven ? const Color(0xFFD5483A) : const Color(0xFFF7F5F0)), 0.72);
    }
    if (zu) s.koerper(eckPfad(const Offset(15.4, 11.7), 0.8, 2.4, 0.2), f(const Color(0xFF4A505A)), h: 0.3);
    s.kreis(fuss + const Offset(0, -1.2), 0.5, f(const Color(0xFF2E333B)));
  }

  // ------------------------------------------------------------------- Wagen

  static void _raeder(Stift s, List<double> xs, double r) {
    for (final x in xs) {
      s
        ..koerper(kreisPfad(Offset(x, 0), r), const Color(0xFF20242B), h: 0)
        ..kreis(Offset(x, 0), r * 0.46, const Color(0xFFB9C0C9));
    }
  }

  /// Grau, eckig und mit viel Platz hinten. [o] liegt in der Mitte zwischen den Rädern. [schnee]: So viel liegt noch darauf.
  static void _kombi(Canvas c, Stift s, Offset o, Color Function(Color) f, {bool rechts = true, double schnee = 0, bool licht = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(rechts ? 1 : -1, 1);
    final lack = f(_grau);
    s
      ..hauch(const Offset(0, 0.9), 4.6, const Color(0x33101828))
      ..koerper(
        Path()
          ..moveTo(-4.7, 0.1)
          ..lineTo(-4.7, -1.9)
          ..lineTo(-4, -3.7)
          ..lineTo(0.9, -3.7)
          ..lineTo(2.2, -2)
          ..quadraticBezierTo(4.6, -1.8, 4.8, -0.9)
          ..lineTo(4.8, 0.1)
          ..close(),
        lack,
        h: 0.4,
      )
      ..koerper(vieleck(const [Offset(-3.7, -3.2), Offset(-1.5, -3.2), Offset(-1.5, -2), Offset(-4.1, -2)]), f(const Color(0xFF2C3642)), h: 0)
      ..koerper(vieleck(const [Offset(-1.1, -3.2), Offset(0.7, -3.2), Offset(1.6, -2), Offset(-1.1, -2)]), f(const Color(0xFF2C3642)), h: 0)
      ..strich(const Offset(-4.5, -1.2), const Offset(4.6, -1.2), ton(lack, -0.3), 0.14)
      ..kreis(const Offset(4.5, -1), 0.36, licht ? const Color(0xFFFFF2B8) : f(const Color(0xFFF2E6B4)))
      ..kreis(const Offset(-4.5, -1.2), 0.28, f(const Color(0xFFD5483A)));
    _raeder(s, const [-2.9, 2.9], 0.98);
    if (schnee > 0) {
      s
        ..koerper(
          Path()
            ..moveTo(-4.1, -3.5)
            ..quadraticBezierTo(-3.6, -3.7 - 1.2 * schnee, -1.6, -3.7 - 1.1 * schnee)
            ..quadraticBezierTo(0.8, -3.7 - 1.1 * schnee, 1, -3.5)
            ..close(),
          f(const Color(0xFFF6F9FC)),
          h: 0.1,
        )
        ..koerper(
          Path()
            ..moveTo(2.2, -1.9)
            ..quadraticBezierTo(3.2, -2 - 0.7 * schnee, 4.6, -1.1)
            ..close(),
          f(const Color(0xFFF6F9FC)),
          h: 0,
        );
    }
    if (licht) {
      s.hauch(const Offset(7, -0.6), 3.4, const Color(0x88FFF0B0));
    }
    c.restore();
  }

  static void _lieferwagen(Canvas c, Stift s, Offset o, Color Function(Color) f, {bool rechts = true, bool offen = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(rechts ? 1 : -1, 1);
    final lack = f(_gold);
    s
      ..hauch(const Offset(0, 1), 5.6, const Color(0x44101828))
      ..koerper(
        Path()
          ..moveTo(-5.6, 0.1)
          ..lineTo(-5.6, -6.2)
          ..quadraticBezierTo(-5.6, -6.8, -5, -6.8)
          ..lineTo(2.4, -6.8)
          ..quadraticBezierTo(3.2, -6.6, 4, -3.6)
          ..quadraticBezierTo(5.8, -3.2, 5.8, -2)
          ..lineTo(5.8, 0.1)
          ..close(),
        lack,
        h: 0.5,
        glanz: 0.4,
      )
      ..koerper(vieleck(const [Offset(1.4, -5.9), Offset(2.4, -5.9), Offset(3.3, -3.5), Offset(1.4, -3.5)]), f(const Color(0xFF2C3642)), h: 0)
      ..strich(const Offset(-5.5, -1.3), const Offset(5.7, -1.3), ton(lack, -0.35), 0.16)
      ..strich(const Offset(1, -6.6), const Offset(1, 0), ton(lack, -0.35), 0.14)
      ..kreis(const Offset(5.4, -1.9), 0.42, f(const Color(0xFFFFF2B8)));
    // Auf der Seite ein Polsterstuhl mit Krone, das Zeichen der Firma.
    final zeichen = ton(lack, -0.55);
    s
      ..linie(Path()..moveTo(-3.6, -1.9)..lineTo(-3.6, -5.2)..moveTo(-3.6, -3.4)..lineTo(-1.6, -3.4)..lineTo(-1.6, -1.9), zeichen, 0.36)
      ..linie(Path()..moveTo(-4.1, -5.5)..lineTo(-4.1, -6.1)..lineTo(-3.8, -5.8)..lineTo(-3.6, -6.2)..lineTo(-3.4, -5.8)..lineTo(-3.1, -6.1)..lineTo(-3.1, -5.5), zeichen, 0.18);
    if (offen) {
      s
        ..koerper(vieleck(const [Offset(-5.6, -6.5), Offset(-7.6, -6), Offset(-7.6, -0.2), Offset(-5.6, 0)]), ton(lack, -0.12), h: 0.3)
        ..koerper(vieleck(const [Offset(-7.4, -0.2), Offset(-5.6, 0), Offset(-7.8, 1.6), Offset(-9.2, 1.4)]), f(const Color(0xFF8A7050)), h: 0.2);
    }
    _raeder(s, const [-3.6, 3.6], 1.15);
    c.restore();
  }

  // ------------------------------------------------------------ Stühle, Leute

  static void _stuhl(Stift s, Offset o, Color Function(Color) f, {required bool klapp}) {
    s.hauch(o + const Offset(0.4, 0.1), 1.1, const Color(0x33101828));
    if (klapp) {
      final h = f(const Color(0xFF8C5E36));
      s
        ..strich(o + const Offset(-0.4, -2.4), o + const Offset(0.9, 0), h, 0.24)
        ..strich(o + const Offset(0.8, -1.2), o + const Offset(-0.4, 0), h, 0.24)
        ..strich(o + const Offset(-0.1, -1.2), o + const Offset(1.1, -1.2), f(const Color(0xFFB07C4A)), 0.42)
        ..strich(o + const Offset(-0.45, -2.2), o + const Offset(-0.2, -1.8), f(const Color(0xFFB07C4A)), 0.4);
      return;
    }
    final g = f(const Color(0xFFC79A3C)), p = f(const Color(0xFF2F7F78));
    s
      ..strich(o + const Offset(-0.5, 0), o + const Offset(-0.5, -2.6), g, 0.26)
      ..strich(o + const Offset(0.9, 0), o + const Offset(0.9, -1.1), g, 0.24)
      ..koerper(eckPfad(o + const Offset(0.2, -1.2), 1.8, 0.7, 0.3), p, h: 0.1)
      ..koerper(eckPfad(o + const Offset(-0.45, -2.2), 0.7, 1.6, 0.3), p, h: 0.1);
  }

  /// Zwei Zentimeter groß, mehr sieht man auf achthundert Meter nicht.
  static void _mensch(Stift s, Offset o, Color mantel, Color Function(Color) f, {bool traegt = false, bool wartet = false}) {
    final haut = f(const Color(0xFFE2B48E)), dunkel = f(const Color(0xFF2A2E38));
    s
      ..hauch(o, 1.2, const Color(0x44101828))
      ..strich(o + const Offset(-0.35, -1.4), o + const Offset(-0.5, 0), dunkel, 0.42)
      ..strich(o + const Offset(0.35, -1.4), o + const Offset(0.55, 0), dunkel, 0.42)
      ..koerper(vieleck([o + const Offset(-0.75, -3.5), o + const Offset(0.75, -3.5), o + const Offset(0.95, -1), o + const Offset(-0.95, -1)]), mantel, h: 0.15)
      ..kreis(o + const Offset(0, -4.2), 0.66, haut)
      ..koerper(Path()..moveTo(o.dx - 0.72, o.dy - 4.3)..quadraticBezierTo(o.dx, o.dy - 5.6, o.dx + 0.72, o.dy - 4.3)..close(), dunkel, h: 0);
    if (traegt) {
      // Über dem Kopf, die Beine nach oben.
      s
        ..strich(o + const Offset(-0.6, -3.2), o + const Offset(-1, -5.4), mantel, 0.36)
        ..strich(o + const Offset(0.6, -3.2), o + const Offset(1, -5.4), mantel, 0.36)
        ..koerper(eckPfad(o + const Offset(0, -5.8), 2.6, 0.7, 0.3), f(const Color(0xFF2F7F78)), h: 0.1);
      for (final x in const [-1.1, 1.1]) {
        s.strich(o + Offset(x, -6), o + Offset(x, -7.4), f(const Color(0xFFC79A3C)), 0.24);
      }
    }
    if (wartet) {
      // Beide Hände in den Hüften.
      for (final x in const [-1.0, 1.0]) {
        s.linie(Path()..moveTo(o.dx + x * 0.7, o.dy - 3.3)..lineTo(o.dx + x * 1.6, o.dy - 2.5)..lineTo(o.dx + x * 0.8, o.dy - 1.9), mantel, 0.36);
      }
    }
  }

  // ------------------------------------------------------------ Der Untergrund

  /// Ihr Zeichenbrett neben dem Fernrohr, mit Lineal und Bleistift.
  static void raum(Canvas c, Stift s, Rect r) {
    maleHolz(s, Path()..addRect(r), const Color(0xFFB08A5C), h: 0.1);
    s
      ..hauch(Offset(r.width * 0.72, r.height * 0.1), 50, const Color(0x66FFE2A6))
      ..hauch(Offset(0, r.height), 56, const Color(0x77201408));
    // Ein Winkel aus Messing und ein sehr spitzer Bleistift.
    final e = Offset(r.width - 1.5, r.height - 1.5);
    s.metall(
      Path()
        ..addPolygon([e, e - const Offset(26, 0), e - const Offset(0, 26)], true)
        ..addPolygon([e - const Offset(4, 4), e - const Offset(15, 4), e - const Offset(4, 15)], true)
        ..fillType = PathFillType.evenOdd,
      const Color(0xFFCDA34E),
      h: 0.7,
    );
    for (var i = 1; i < 25; i++) {
      s.strich(e - Offset(i.toDouble(), 0), e - Offset(i.toDouble(), i % 5 == 0 ? 1.7 : 0.9), const Color(0x99402A10), 0.12);
    }
    final o = Offset(2.4, r.height - 22);
    s
      ..strang(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx + 3, o.dy + 17), const Color(0xFF3F6E8E), 1.3, h: 0.7)
      ..koerper(gedreht(vieleck(const [Offset(-0.65, 0), Offset(0.65, 0), Offset(0, 2.6)]), -0.175, o + const Offset(3, 17)), const Color(0xFFE9CFA0), h: 0.4)
      ..kreis(o + const Offset(3.42, 19.4), 0.2, const Color(0xFF22242A));
  }
}
