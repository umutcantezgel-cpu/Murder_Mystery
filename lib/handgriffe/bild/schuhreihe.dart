import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'maschinen.dart';
import 'schokoboden.dart';
import 'stift.dart';

/// Acht Paar Schuhe auf dem Läufer im Flur, für den Nikolaus geputzt, von oben. Tippt man ein Paar an, dreht es sich um
/// und zeigt seine Sohlen.
class Schuhreihe extends Maschinenbild {
  Schuhreihe(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  static const namen = ['valentin', 'rosalie', 'kaspar', 'eugenie', 'finchen', 'florentin', 'balduin', 'philippa'];

  Offset _platz(int i) => hoch ? Offset(i.isEven ? 13.6 : 36.4, 11.4 + (i ~/ 2) * 20.4) : Offset(15 + (i % 4) * 25.4, i < 4 ? 16 : 42);

  @override
  late final teile = {for (final (i, n) in namen.indexed) n: Maschinenteil(_platz(i), griff: 10)};
  double get _gross => hoch ? 1.12 : 1.36;

  @override
  String klang(String teil) => switch (teil) {
    'valentin' => 'gang_holz',
    'balduin' => 'gang_schlappen',
    'kaspar' => 'gang_nagel',
    'philippa' => 'gang_absatz',
    _ => 'gang_leder',
  };

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1011), z = s.z;
    // Marmor mit schwarzen Karos.
    c.drawRect(alles, Paint()..color = const Color(0xFFCFC6B6));
    const k = 11.0;
    for (var x = (alles.left / k).floor(); x * k < alles.right; x++) {
      for (var y = (alles.top / k).floor(); y * k < alles.bottom; y++) {
        s.koerper(eckPfad(Offset((x + 0.5) * k, (y + 0.5) * k), k - 0.2, k - 0.2, 0.1), (x + y).isEven ? const Color(0xFFD8CFBE) : const Color(0xFF4A4448), h: 0, glanz: 0.1, tief: 0.1, kante: 0.08);
      }
    }
    // Der rote Läufer.
    final l = hoch ? Rect.fromLTRB(2, alles.top - 2, 48, alles.bottom + 2) : Rect.fromLTRB(alles.left - 2, 1.5, alles.right + 2, 56);
    s.schatten(Path()..addRect(l), h: 1, staerke: 0.5);
    c.drawRect(l, Paint()..color = const Color(0xFF7E2430));
    for (final (d, f, b) in const [(1.4, Color(0xFFC9A25A), 0.7), (2.8, Color(0xFF4E1420), 0.9), (3.9, Color(0xFFC9A25A), 0.3)]) {
      if (hoch) {
        s
          ..strich(Offset(l.left + d, l.top), Offset(l.left + d, l.bottom), f, b)
          ..strich(Offset(l.right - d, l.top), Offset(l.right - d, l.bottom), f, b);
      } else {
        s
          ..strich(Offset(l.left, l.top + d), Offset(l.right, l.top + d), f, b)
          ..strich(Offset(l.left, l.bottom - d), Offset(l.right, l.bottom - d), f, b);
      }
    }
    c
      ..save()
      ..clipRect(l);
    for (var i = 0; i < 700; i++) {
      final o = Offset(z.zwischen(l.left, l.right), z.zwischen(l.top, l.bottom));
      s.strich(o, o + Offset(z.zwischen(-0.5, 0.5), z.zwischen(0.3, 0.9)), i.isEven ? const Color(0x22000000) : const Color(0x1AFFC8B0), 0.2);
    }
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 1013);
    for (final (i, n) in namen.indexed) {
      final o = _platz(i), w = spiel.wert(n), dran = spiel.jetzt?.teile.contains(n) ?? false;
      c
        ..save()
        ..translate(o.dx + 0.4 * math.sin(l.t * 40) * (l.wackelt[n] ?? 0), o.dy)
        ..scale(_gross);
      if (dran && w < 1 && !l.ruhig) s.hauch(Offset.zero, 12, Color.fromRGBO(255, 214, 140, 0.05 + 0.05 * math.sin(l.t * 2.4 + i)));
      // Umgedreht sitzt der linke Schuh rechts.
      for (final k in const [-1.0, 1.0]) {
        c
          ..save()
          ..translate(_x(n) * k, n == 'eugenie' ? 0 : 0.5 * k)
          ..rotate(n == 'eugenie' ? 0 : k * 0.07 + _schief(n));
        final auf = w >= 1;
        c.scale(auf ? -k : k, 1);
        auf ? _sohle(c, s, n, l) : _oben(c, s, n);
        c.restore();
      }
      c.restore();
    }
  }

  static double _x(String n) => switch (n) { 'finchen' => 4.6, 'eugenie' => 3.3, 'philippa' => 3.4, 'kaspar' => 4.8, _ => 4.3 };
  static double _schief(String n) => switch (n) { 'finchen' => 0.16, 'kaspar' => -0.08, 'rosalie' => 0.1, _ => 0 };

  /// Umriss eines rechten Schuhs, die Spitze oben. [b] halbe Breite, [h] halbe Länge, [spitz] null bis eins.
  static Path _umriss(double b, double h, {double spitz = 0.3, double taille = 0.78}) => Path()
    ..moveTo(0, -h)
    ..cubicTo(b * (0.9 - spitz * 0.7), -h, b * 1.1, -h * 0.72, b, -h * 0.3)
    ..cubicTo(b * 0.95, 0, b * taille, h * 0.1, b * taille, h * 0.42)
    ..cubicTo(b * taille, h * 0.86, b * 0.5, h, 0, h)
    ..cubicTo(-b * 0.5, h, -b * taille, h * 0.86, -b * taille, h * 0.42)
    ..cubicTo(-b * taille, h * 0.1, -b * 0.96, -h * 0.04, -b * 0.92, -h * 0.36)
    ..cubicTo(-b * 0.86, -h * 0.8, -b * (0.6 - spitz * 0.4), -h, 0, -h)
    ..close();

  static ({double b, double h, double spitz, Color farbe}) _art(String n) => switch (n) {
    'valentin' => (b: 3.5, h: 7.4, spitz: 0.5, farbe: const Color(0xFFD8B07A)),
    'rosalie' => (b: 2.8, h: 6.6, spitz: 0.35, farbe: const Color(0xFF6E8F88)),
    'kaspar' => (b: 3.9, h: 8.2, spitz: 0.1, farbe: const Color(0xFF3A2C26)),
    'eugenie' => (b: 2.7, h: 6.8, spitz: 0.5, farbe: const Color(0xFF3B3556)),
    'finchen' => (b: 3.6, h: 7.8, spitz: 0.15, farbe: const Color(0xFF7A4A2E)),
    'florentin' => (b: 3, h: 7.6, spitz: 0.6, farbe: const Color(0xFF8E4A26)),
    'balduin' => (b: 3.7, h: 7.4, spitz: 0.1, farbe: const Color(0xFF6A7466)),
    _ => (b: 2.5, h: 6.8, spitz: 0.9, farbe: const Color(0xFFA8202E)),
  };

  void _oben(Canvas c, Stift s, String n) {
    final a = _art(n), p = _umriss(a.b, a.h, spitz: a.spitz);
    s
      ..schatten(p, h: 1.4, staerke: 0.6)
      ..koerper(p, a.farbe, h: 0, glanz: n == 'balduin' ? 0.06 : 0.42, tief: 0.34, kante: 0.2);
    // Die Öffnung.
    final o = ovalPfad(Offset(0, a.h * 0.42), a.b * 1.16, a.h * 0.86);
    s
      ..koerper(o, ton(a.farbe, -0.62), h: 0, glanz: 0, tief: 0.3, kante: 0)
      ..linie(o, ton(a.farbe, n == 'valentin' ? 0.2 : 0.16), 0.5);
    switch (n) {
      case 'valentin':
        // Holzschuhe, blank vom Tanzen.
        for (var i = -2; i <= 2; i++) {
          s.linie(Path()..moveTo(i * 0.9, -a.h * 0.86)..quadraticBezierTo(i * 1.5, -a.h * 0.4, i * 1.3, -a.h * 0.06), const Color(0x44704218), 0.24);
        }
        s.hauch(Offset(-a.b * 0.3, -a.h * 0.55), 1.7, const Color(0x88FFF4DC));
      case 'rosalie':
        for (final (x, y, r, f) in const [(-1.2, -3.8, 0.7, Color(0xFFD98AA0)), (0.9, -2.6, 0.5, Color(0xFFF2D26A)), (0.2, -5.2, 0.4, Color(0xFFE9EEF0)), (1.6, 1.2, 0.5, Color(0xFFD98AA0))]) {
          s.koerper(s.klecks(Offset(x, y), r, r, unruhe: 0.2), f, h: 0.2);
        }
        s.strang(Path()..moveTo(-a.b * 0.86, -0.6)..quadraticBezierTo(0, -1.8, a.b * 0.86, -0.6), ton(a.farbe, -0.2), 0.8);
      case 'balduin':
        s
          ..koerper(ovalPfad(Offset(0, a.h * 0.42), a.b * 1.5, a.h * 1.02), const Color(0xFF8C5148), h: 0.4, glanz: 0.05)
          ..koerper(o, const Color(0xFF2A2624), h: 0, glanz: 0);
        for (var i = 0; i < 26; i++) {
          final q = Offset(s.z.zwischen(-2.4, 2.4), s.z.zwischen(-6.4, -1));
          s.strich(q, q + Offset(s.z.zwischen(-0.6, 0.6), 0.5), const Color(0x33FFFFFF), 0.18);
        }
      case 'philippa':
        s.metall(eckPfad(Offset(0, -a.h * 0.2), 2, 1.5, 0.3), const Color(0xFFD9A441), h: 0.4);
      case 'florentin':
        _schnuerung(s, a.h, 4, const Color(0xFFE9DEC4));
        for (var i = -2; i <= 2; i++) {
          s.kreis(Offset(i * 0.6, -a.h * 0.66 + (i * i) * 0.12), 0.17, const Color(0xFFF0DDB4));
        }
      case 'kaspar':
        _schnuerung(s, a.h, 4, const Color(0xFFCDBA8A), geflickt: true);
        s.hauch(Offset(1, -a.h * 0.7), 1.6, const Color(0x55A8A098));
      case 'finchen':
        _schnuerung(s, a.h, 3, const Color(0xFFD25B5B));
        // Zeitungspapier, damit sie nicht herausrutscht.
        s.koerper(s.klecks(Offset(0.2, a.h * 0.22), 1.7, 1.3, eckig: true, unruhe: 0.24), const Color(0xFFE4DCC6), h: 0.5);
      default:
        // Eugenies Schuhe: zwei Knöpfe, genau in der Mitte.
        for (final y in const [-1.2, -2.6]) {
          s.metall(kreisPfad(Offset(0, y), 0.45), const Color(0xFFC9CCD4), h: 0.3);
        }
    }
  }

  void _schnuerung(Stift s, double h, int n, Color f, {bool geflickt = false}) {
    for (var i = 0; i < n; i++) {
      final y = -h * 0.12 - i * 1.15;
      s
        ..strang(Path()..moveTo(-1.1, y)..lineTo(1.1, y - 0.5), f, 0.34, h: 0.2)
        ..kreis(Offset(-1.2, y), 0.24, const Color(0xFF1C1410))
        ..kreis(Offset(1.2, y - 0.5), 0.24, const Color(0xFF1C1410));
    }
    if (geflickt) s.koerper(s.klecks(Offset(0, -h * 0.14), 0.7, 0.6), f, h: 0.3);
    s.strang(Path()..moveTo(0, -h * 0.12)..cubicTo(1.6, 0, 2.2, 1, 1.4, 2.2)..moveTo(0, -h * 0.12)..cubicTo(-1.4, 0.2, -2.4, 0.6, -2, 1.9), f, 0.3, h: 0.2);
  }

  void _sohle(Canvas c, Stift s, String n, Maschinenlage l) {
    final a = _art(n), p = _umriss(a.b, a.h, spitz: a.spitz);
    s.schatten(p, h: 1.2, staerke: 0.6);
    s.koerper(p, ton(a.farbe, -0.3), h: 0, glanz: 0.1);
    final q = _umriss(a.b * 0.9, a.h * 0.95, spitz: a.spitz), leder = switch (n) {
      'valentin' => const Color(0xFFD9B98A),
      'balduin' => const Color(0xFF8D958A),
      'kaspar' => const Color(0xFF4A3830),
      'florentin' => const Color(0xFFD9B27C),
      'philippa' => const Color(0xFFC9A27A),
      _ => const Color(0xFFA57C52),
    };
    s.koerper(q, leder, h: 0, glanz: 0.12, tief: 0.2, kante: 0.16);
    void absatz(double breit, double tief) {
      final t = Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(-breit, a.h * 0.95 - tief, breit, a.h * 0.96), bottomLeft: Radius.circular(breit * 0.8), bottomRight: Radius.circular(breit * 0.8), topLeft: const Radius.circular(0.3), topRight: const Radius.circular(0.3)));
      s.koerper(t, ton(leder, -0.3), h: 0.7, glanz: 0.16);
    }

    switch (n) {
      case 'valentin':
        // Holz, an einer Stelle ganz blank getanzt.
        absatz(2.5, 4);
        for (var i = -2; i <= 2; i++) {
          s.linie(Path()..moveTo(i * 0.8, -5.6)..quadraticBezierTo(i * 1.2, -2, i * 0.8, 2.4), const Color(0x44704218), 0.24);
        }
        s
          ..hauch(const Offset(0, -3.4), 2.6, const Color(0xBBFFF6E2))
          ..linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, -3.4), radius: 2), 0.4, 4.6), const Color(0x55805428), 0.3);
      case 'rosalie':
        absatz(1.8, 3.4);
        for (final (x, y, r, f) in const [(-0.8, -4.0, 1.1, Color(0xFFD98AA0)), (0.9, -1.6, 0.8, Color(0xFF7FA8B8)), (-0.4, 0.6, 0.5, Color(0xFFF2D26A)), (0.6, 4.6, 0.7, Color(0xFFD98AA0))]) {
          s.koerper(s.klecks(Offset(x, y), r, r * 0.8, unruhe: 0.24), f, h: 0.1, glanz: 0.1);
        }
      case 'kaspar':
        // Drei Nägel, dann ein Faden.
        c
          ..save()
          ..rotate(-math.pi / 2);
        Schokoboden.maleStiefelsohle(s, links: true);
        c.restore();
      case 'eugenie':
        absatz(1.7, 3.2);
        for (var i = 0; i < 5; i++) {
          s.strich(Offset(-1.6, -4.6 + i * 1.5), Offset(1.6, -4.6 + i * 1.5), const Color(0x66402A18), 0.24);
        }
      case 'finchen':
        absatz(2.5, 3.8);
        s.maleGroesse(const Offset(0, -2.6));
      case 'florentin':
        absatz(2, 3.6);
        // Neunzehn Jahre alt und nie auf der Straße gewesen.
        s
          ..koerper(ovalPfad(const Offset(0, -3), 2.6, 3.4), const Color(0xFFE9C894), h: 0, glanz: 0.2)
          ..linie(ovalPfad(const Offset(0, -3), 2.6, 3.4), const Color(0x88805030), 0.2)
          ..hauch(const Offset(-0.7, -4), 1.5, const Color(0xAAFFFFFF));
      case 'balduin':
        for (var i = 0; i < 60; i++) {
          final o = Offset(s.z.zwischen(-2.8, 2.8), s.z.zwischen(-6, 6.2));
          s.strich(o, o + Offset(s.z.zwischen(-0.8, 0.8), s.z.zwischen(-0.4, 0.6)), i.isEven ? const Color(0x44FFFFFF) : const Color(0x33202820), 0.2);
        }
      default:
        // Ein schmaler, hoher Absatz. Der macht runde Löcher in den Schnee.
        s
          ..koerper(eckPfad(Offset(0, a.h * 0.78), 1.5, 1.9, 0.5), const Color(0xFF7E1420), h: 1.4, glanz: 0.4)
          ..linie(Path()..moveTo(-1, -4.6)..quadraticBezierTo(0, -5.4, 1, -4.6), const Color(0x66805030), 0.24);
    }
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final o = ecke + (hoch ? const Offset(25, 40) : const Offset(53, 28)) * m, r = (hoch ? 60 : 66) * m;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, r, const [Color(0x00120818), Color(0x66120818)], const [0.4, 1]));
  }
}

extension on Stift {
  /// Eine eingestanzte Größe: zwei Ringe statt einer Zahl, zwei Nummern zu groß.
  void maleGroesse(Offset o) {
    for (final x in const [-0.9, 0.9]) {
      linie(kreisPfad(o + Offset(x, 0), 0.8), const Color(0x99502E18), 0.26);
    }
    linie(Path()..moveTo(o.dx - 1.9, o.dy + 1.9)..lineTo(o.dx + 1.9, o.dy + 1.9), const Color(0x77502E18), 0.24);
  }
}
