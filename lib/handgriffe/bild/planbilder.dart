import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import 'geraet.dart' show maleText;
import 'stift.dart';

/// Eine Zeichenfeder für Pläne: braune Tinte und ein wenig Wasserfarbe auf gelblichem Papier, oder weiße Linien auf Blau.
/// Jeder Plan ist hundert breit und siebzig hoch.
class Planfeder {
  Planfeder(this.c, int samen, {required this.blau}) : s = Stift(c, samen);

  final Canvas c;
  final Stift s;
  final bool blau;

  static const g = Size(100, 70);

  Color get tinte => blau ? const Color(0xF2EAF3FF) : const Color(0xFF3A2A20);

  /// Eine Farbe wie mit dem Pinsel, auf Blau nur ein heller Hauch.
  Color ton_(Color f, [double deckt = 0.55]) => blau ? Color.fromRGBO(210, 230, 255, deckt * 0.3) : f.withValues(alpha: deckt);

  void l(double x, double y, double a, double b, [double breite = 0.45]) {
    // Von Hand: ein ganz klein wenig krumm.
    final m = Offset((x + a) / 2 + s.z.zwischen(-0.14, 0.14), (y + b) / 2 + s.z.zwischen(-0.14, 0.14));
    s.linie(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(m.dx, m.dy, a, b),
      tinte,
      breite,
    );
  }

  void p(Path q, [double breite = 0.45]) => s.linie(q, tinte, breite);
  void zug(List<(double, double)> o, {bool zu = false, double breite = 0.45}) => p(vieleck_(o, zu), breite);
  static Path vieleck_(List<(double, double)> o, [bool zu = true]) => Path()..addPolygon([for (final (x, y) in o) Offset(x, y)], zu);
  void f(Path q, Color farbe, {double deckt = 0.55, double rand = 0.45}) {
    c.drawPath(q, Paint()..color = ton_(farbe, deckt));
    if (rand > 0) p(q, rand);
  }

  void r(double x, double y, double w, double h, {Color? farbe, double breite = 0.45, double rund = 0, double deckt = 0.55}) {
    final q = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(rund)));
    if (farbe != null) c.drawPath(q, Paint()..color = ton_(farbe, deckt));
    p(q, breite);
  }

  void k(double x, double y, double r, {Color? farbe, double breite = 0.45, double deckt = 0.55}) {
    final q = kreisPfad(Offset(x, y), r);
    if (farbe != null) c.drawPath(q, Paint()..color = ton_(farbe, deckt));
    p(q, breite);
  }

  void punkt(double x, double y, double r) => s.kreis(Offset(x, y), r, tinte);
  void bogen(double x, double y, double mx, double my, double a, double b, [double breite = 0.45]) => p(
    Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(mx, my, a, b),
    breite,
  );
  void rund(double x, double y, double r, double von, double weit, [double breite = 0.45]) => p(Path()..addArc(Rect.fromCircle(center: Offset(x, y), radius: r), von, weit), breite);

  /// Eine Mauer im Grundriss: zwei Striche und eine Schraffur dazwischen.
  void mauer(double x, double y, double w, double h) => r(x, y, w, h, farbe: const Color(0xFF8A8078), deckt: 1);

  /// Ein Raum aus vier Mauern mit einer Tür unten bei [tuer].
  void raum(double x, double y, double w, double h, {double? tuer, double d = 1.4, double breit = 7}) {
    mauer(x, y, w, d);
    mauer(x, y, d, h);
    mauer(x + w - d, y, d, h);
    if (tuer == null) return mauer(x, y + h - d, w, d);
    mauer(x, y + h - d, tuer - x, d);
    mauer(tuer + breit, y + h - d, x + w - tuer - breit, d);
    l(tuer, y + h - d, tuer, y + h - d - breit);
    rund(tuer, y + h - d, breit, -math.pi / 2, math.pi / 2, 0.22);
  }

  /// Nordpfeil, Maßstab und das Feld, in das der Zeichner seinen Namen kritzelt.
  void beiwerk() {
    k(93, 8, 3.4, breite: 0.3);
    f(vieleck_(const [(93, 3.2), (94.5, 9), (93, 8), (91.5, 9)]), const Color(0xFFB5482E), deckt: 1, rand: 0.25);
    for (var i = 0; i < 4; i++) {
      r(5.0 + i * 4, 65.4, 4, 1, farbe: i.isEven ? const Color(0xFF3A2A20) : null, deckt: 1, breite: 0.25);
    }
    r(78, 61.6, 18.6, 5.6, breite: 0.3);
    l(78, 64.4, 96.6, 64.4, 0.25);
    s
      ..schrift(const Rect.fromLTWH(79, 62.2, 15, 2), 1, tinte, breite: 0.24)
      ..schrift(const Rect.fromLTWH(79, 65, 10, 2), 1, tinte, breite: 0.24);
  }

  void stuhl(double x, double y, [double g = 1.6]) => r(x - g / 2, y - g / 2, g, g, breite: 0.28, rund: 0.4, farbe: const Color(0xFFB5482E), deckt: 0.4);
}

typedef Planzeichner = void Function(Planfeder z, String schrift);

/// Alle Pläne, die es gibt. Die ersten fünf sind von Hand gezeichnet, die übrigen sind Grundrisse.
final planbilder = <String, Planzeichner>{
  'maenner': _maenner,
  'waechter': _waechter,
  'zwiebeln': _zwiebeln,
  'zelte': _zelte,
  'kamelpfad': _kamelpfad,
  'theater': _theater,
  'kino': _kino,
  'kirche': _kirche,
  'zirkus': _zirkus,
  'schule': _schule,
  'schwimmbad': _schwimmbad,
  'bahnhof': _bahnhof,
  'irrgarten': _irrgarten,
  'buecherei': _buecherei,
  'gasthaus': _gasthaus,
  'kegelbahn': _kegelbahn,
  'leuchtturm': _leuchtturm,
  'hafen': _hafen,
  'tennis': _tennis,
};

/// Diese werden mit weißer Tinte auf Blau gezeichnet.
bool planBlau(String was) => planbilder.keys.toList().indexOf(was) >= 5;

const _sand = Color(0xFFE0B878), _erde = Color(0xFFB98A54), _rot = Color(0xFFB5482E), _blau = Color(0xFF6E94AC), _gruen = Color(0xFF7E955C), _gold = Color(0xFFE9B23E), _haut = Color(0xFFC99468);

// ----------------------------------------------------------------- Von Hand

void _mann(Planfeder z, double x, double y, int wer, {bool klettert = false, double g = 1}) {
  final c = z.c;
  c
    ..save()
    ..translate(x, y)
    ..scale(g);
  // Der Kittel, dann Arme und Beine, dann ein Gesicht nur für ihn.
  final kleid = const [Color(0xFFE9E0CC), Color(0xFF8FA7B5), Color(0xFFD9A35E), Color(0xFFC9BFA8)][wer % 4];
  if (klettert) {
    final links = wer.isEven ? 1.0 : -1.0;
    z
      ..zug([(-1.4 * links, 4.2), (-3 * links, 1.2), (-2.4 * links, -1.6)])
      ..zug([(1.4 * links, 4.2), (3.2 * links, 3.4), (3.4 * links, 0.8)])
      ..zug([(-1 * links, 8), (-2.4 * links, 9.4), (-1.6 * links, 11.2)])
      ..zug([(1 * links, 8), (2.6 * links, 8.6), (2.2 * links, 10.2)]);
  } else {
    final hoch = wer % 3 != 1;
    z
      ..zug([(-1.4, 4.2), (-3.4, hoch ? 1.6 : 6), (-4.2, hoch ? -1.8 : 7.6)])
      ..zug([(1.4, 4.2), (3.2, 6), (wer.isEven ? 4.2 : 2, wer.isEven ? 2.4 : 7.4)])
      ..zug([(-0.9, 8), (-1.3, 11.6), (-2.4, 11.7)])
      ..zug([(0.9, 8), (1.3, 11.6), (2.4, 11.7)]);
  }
  z
    ..f(Planfeder.vieleck_(const [(-1.5, 3), (1.5, 3), (2.1, 8.6), (-2.1, 8.6)]), kleid, deckt: 1, rand: 0.36)
    ..k(0, 0, 2.7, farbe: _haut, deckt: 0.95, breite: 0.36);
  // Augen, Nase, Mund: jeder anders.
  final auge = const [0.95, 0.8, 1.05, 0.9][wer % 4];
  if (wer == 4 || wer == 9) {
    z
      ..l(-1.5, -0.3, -0.5, -0.3, 0.3)
      ..l(0.5, -0.3, 1.5, -0.3, 0.3);
  } else {
    z
      ..punkt(-auge, -0.4, 0.3)
      ..punkt(auge, -0.4, 0.3);
  }
  if (wer == 2 || wer == 7) {
    z
      ..k(-auge, -0.4, 0.75, breite: 0.2)
      ..k(auge, -0.4, 0.75, breite: 0.2);
  }
  switch (wer % 6) {
    case 0:
      z.rund(0, 0.5, 1.2, 0.3, 2.5, 0.3);
    case 1:
      z.k(0, 1.3, 0.55, breite: 0.28);
    case 2:
      z.l(-0.8, 1.3, 0.9, 1.1, 0.3);
    case 3:
      z
        ..rund(0, 0.5, 1.2, 0.3, 2.5, 0.3)
        ..f(ovalPfad(const Offset(0.4, 1.9), 0.4, 0.5), _rot, deckt: 1, rand: 0.2);
    case 4:
      z.rund(0, 2.2, 1.1, 3.6, 2.2, 0.3);
    case _:
      z.bogen(-1, 1.2, 0, 1.9, 1.1, 0.8, 0.3);
  }
  // Bart, Tuch, Mütze.
  if (wer == 1 || wer == 6 || wer == 11) {
    z.f(
      Path()
        ..moveTo(-2.4, 0.9)
        ..quadraticBezierTo(0, 5.4, 2.4, 0.9)
        ..quadraticBezierTo(0, 3.2, -2.4, 0.9),
      const Color(0xFF4A3426),
      deckt: 0.95,
      rand: 0.2,
    );
  }
  if (wer == 5 || wer == 8) z.p(Path()..addPolygon(const [Offset(-1.5, 0.8), Offset(0, 0.45), Offset(1.5, 0.8)], false), 0.5);
  switch (wer % 4) {
    case 0:
      z.f(
        Path()
          ..moveTo(-2.8, -0.9)
          ..quadraticBezierTo(-2.8, -3.9, 0, -3.8)
          ..quadraticBezierTo(2.8, -3.9, 2.8, -0.9)
          ..quadraticBezierTo(0, -2.2, -2.8, -0.9),
        const Color(0xFFF3EBD8),
        deckt: 1,
        rand: 0.34,
      );
    case 1:
      z.f(Path()..addRRect(RRect.fromLTRBR(-1.9, -3.7, 1.9, -1.8, const Radius.circular(0.6))), _rot, deckt: 0.95, rand: 0.34);
    case 2:
      for (var i = 0; i < 5; i++) {
        z.l(-1.8 + i * 0.9, -2, -2.1 + i * 1.05, -3.3, 0.3);
      }
    case _:
      z.punkt(0.2, -2.8, 0.2);
  }
  c.restore();
}

void _maenner(Planfeder z, String _) {
  // Der Schacht im Schnitt: links und rechts Fels, in der Mitte die Leiter.
  z.f(Planfeder.vieleck_(const [(33, 21), (67, 21), (65.6, 33), (66.6, 47), (65, 60), (65.4, 70), (35, 70), (35.5, 58), (34, 44), (35, 30)]), const Color(0xFF5B4030), deckt: 0.24, rand: 0);
  final links = Planfeder.vieleck_(const [(0, 21), (33, 21), (35, 30), (34, 44), (35.5, 58), (35, 70), (0, 70)]), rechts = Planfeder.vieleck_(const [(100, 21), (67, 21), (65.6, 33), (66.6, 47), (65, 60), (65.4, 70), (100, 70)]);
  for (final q in [links, rechts]) {
    z.f(q, _erde, deckt: 0.42, rand: 0.6);
    z.c
      ..save()
      ..clipPath(q);
    for (var i = 0; i < 46; i++) {
      final x = z.s.z.zwischen(0, 100), y = z.s.z.zwischen(24, 70);
      z.l(x, y, x + 2.4, y - 1.6, 0.22);
    }
    for (var i = 0; i < 11; i++) {
      z.p(z.s.klecks(Offset(z.s.z.zwischen(0, 100), z.s.z.zwischen(28, 68)), 2, 1.3), 0.28);
    }
    z.c.restore();
  }
    z
    ..l(46.4, 14, 46.4, 70, 0.7)
    ..l(53.6, 14, 53.6, 70, 0.7);
  for (var y = 17.0; y < 70; y += 4.2) {
    z.l(46.4, y, 53.6, y + 0.3, 0.5);
  }
  // Zwölf Stück. Fünf sind schon oben, sieben klettern noch.
  for (final (i, x) in const [8.0, 19.0, 30.0, 72.0, 84.0].indexed) {
    _mann(z, x, 8.8, i, g: 1.05);
  }
  for (var i = 0; i < 7; i++) {
    _mann(z, i.isEven ? 44.4 : 55.8, 17 + i * 7.1, 5 + i, klettert: true, g: 0.98);
  }
  // Oben scheint die Sonne.
  z.k(95, 4.6, 3, farbe: _gold, deckt: 0.9);
  for (var i = 0; i < 7; i++) {
    final w = 1.2 + i * 0.42;
    z.l(95 + math.cos(w) * 4, 4.6 + math.sin(w) * 4, 95 + math.cos(w) * 5.8, 4.6 + math.sin(w) * 5.8, 0.3);
  }
}

void _waechter(Planfeder z, String _) {
  // Die Wand aus Quadern und die Steintür.
  z.f(Planfeder.vieleck_(const [(0, 0), (100, 0), (100, 63), (0, 63)]), _sand, deckt: 0.3, rand: 0);
  for (var y = 9.0; y < 63; y += 9) {
    z.l(0, y, 100, y, 0.2);
    for (var x = ((y / 9).round().isOdd ? 4.0 : 12.0); x < 100; x += 16) {
      z.l(x, y, x, y - 9, 0.2);
    }
  }
  z
    ..r(33, 9, 34, 54, farbe: const Color(0xFFF1E2C2), deckt: 1, breite: 0.7)
    ..r(37, 15, 26, 48, farbe: const Color(0xFFC7A06A), deckt: 0.85, breite: 0.6)
    ..l(50, 15, 50, 63, 0.5)
    ..r(46, 36, 8, 5.4, farbe: _rot, deckt: 0.85, breite: 0.4);
  // Über der Tür die Sonne mit Flügeln.
  z.k(50, 12, 1.8, farbe: _gold, deckt: 1);
  for (final d in const [-1.0, 1.0]) {
    for (var i = 0; i < 4; i++) {
      z.bogen(50 + d * 2.2, 11 + i * 0.7, 50 + d * 8, 9.8 + i * 0.6, 50 + d * (14 - i * 1.6), 11.4 + i * 0.9, 0.3);
    }
  }
  z.l(0, 63, 100, 63, 0.8);
  for (var i = 0; i < 2; i++) {
    z.c
      ..save()
      ..translate(i == 0 ? 17 : 83, 0);
    if (i == 1) z.c.scale(-1, 1);
    // Sockel, Beine, Schurz.
    z
      ..r(-11, 57.4, 22, 5.6, farbe: _erde, deckt: 0.7)
      ..r(-5.4, 43, 4.2, 14.4, farbe: _sand, deckt: 1)
      ..r(1.2, 43, 4.2, 14.4, farbe: _sand, deckt: 1)
      ..f(Planfeder.vieleck_(const [(-6.4, 34), (6.4, 34), (8, 46), (-8, 46)]), const Color(0xFFF1E2C2), deckt: 1)
      ..l(-1.4, 34, -2, 46, 0.3)
      ..l(1.4, 34, 2, 46, 0.3)
      ..f(Planfeder.vieleck_(const [(-8.4, 22.4), (8.4, 22.4), (6.4, 34), (-6.4, 34)]), _sand, deckt: 1);
    // Kragen aus Perlen.
    for (var k = 0; k < 3; k++) {
      z.rund(0, 20, 4.4 + k * 1.3, 0.5, 2.15, 0.35);
    }
    // Arme: einer hängt, einer hält den Stab.
    z
      ..r(-11, 23, 2.9, 14, farbe: _sand, deckt: 1, rund: 1.2)
      ..zug(const [(8, 23.4), (11.4, 27), (12.2, 32)], breite: 0.5)
      ..k(12.4, 33, 1.3, farbe: _sand, deckt: 1)
      ..l(12.6, 11, 12.6, 57, 0.7)
      ..zug(const [(12.6, 11), (10.4, 9), (12.8, 7.4), (14.6, 9.6)], breite: 0.6);
    // Kopftuch und Gesicht.
    z.f(
      Path()
        ..moveTo(-8.4, 23)
        ..quadraticBezierTo(-8.6, 5, 0, 5)
        ..quadraticBezierTo(8.6, 5, 8.4, 23)
        ..lineTo(5, 23)
        ..lineTo(4.6, 11)
        ..lineTo(-4.6, 11)
        ..lineTo(-5, 23)
        ..close(),
      _blau,
      deckt: 0.85,
    );
    for (var k = 0; k < 4; k++) {
      z
        ..l(-8 + k * 0.1, 13.4 + k * 2.4, -4.8, 13.8 + k * 2.4, 0.35)
        ..l(8 - k * 0.1, 13.4 + k * 2.4, 4.8, 13.8 + k * 2.4, 0.35);
    }
    z.f(
      Path()
        ..moveTo(-4.7, 10.6)
        ..lineTo(4.7, 10.6)
        ..quadraticBezierTo(5, 18.6, 0, 20.2)
        ..quadraticBezierTo(-5, 18.6, -4.7, 10.6),
      const Color(0xFFEBCB94),
      deckt: 1,
    );
    for (final d in const [-1.0, 1.0]) {
      z
        ..f(ovalPfad(Offset(d * 2.2, 13.7), 3.1, 2.1), const Color(0xFFFFFBF0), deckt: 1, rand: 0.36)
        ..bogen(d * 0.6, 12.1, d * 2.2, 11.2, d * 3.9, 12.2, 0.45);
      // Der linke schielt, der rechte sieht geradeaus.
      z.punkt(d * (i == 0 ? 1.4 : 2.2), 13.7 + (i == 0 && d > 0 ? 0.25 : 0), 0.6);
    }
    z
      ..zug(const [(0, 14.4), (-0.7, 16.2), (0.5, 16.3)], breite: 0.36)
      ..bogen(-1.4, 18, 0, i == 0 ? 17.4 : 18.5, 1.4, 18, 0.45)
      ..f(Planfeder.vieleck_(const [(-0.9, 20), (0.9, 20), (0.5, 24), (-0.5, 24)]), const Color(0xFF6B4A32), deckt: 1);
    z.c.restore();
  }
}

void _zwiebeln(Planfeder z, String schrift) {
  // Eine Wand, darin in einem Rahmen drei runde Zeichen mit Büschel.
  for (var y = 0.0; y < 70; y += 11.7) {
    z.l(0, y, 100, y, 0.24);
    for (var x = ((y / 11.7).round().isOdd ? 9.0 : 20.0); x < 100; x += 22) {
      z.l(x, y, x, y + 11.7, 0.24);
    }
  }
  z.f(Path()..addRect(const Rect.fromLTRB(0, 0, 100, 70)), _erde, deckt: 0.24, rand: 0);
  final rahmen = Path()..addRRect(RRect.fromLTRBR(7, 9, 93, 45, const Radius.circular(14)));
  z
    ..f(rahmen, const Color(0xFFF6EAD0), deckt: 1, rand: 0.8)
    ..p(Path()..addRRect(RRect.fromLTRBR(9, 11, 91, 43, const Radius.circular(12.4))), 0.3)
    ..l(94.6, 9, 94.6, 45, 0.9);
  for (var i = 0; i < 3; i++) {
    final x = 25.0 + i * 25, y = 30.4;
    z.f(
      Path()
        ..moveTo(x, y - 10)
        ..cubicTo(x - 3, y - 7, x - 9.4, y - 6, x - 9.2, y + 1)
        ..cubicTo(x - 9, y + 8, x - 3, y + 9.6, x, y + 9.6)
        ..cubicTo(x + 3, y + 9.6, x + 9, y + 8, x + 9.2, y + 1)
        ..cubicTo(x + 9.4, y - 6, x + 3, y - 7, x, y - 10),
      const Color(0xFFD9A25C),
      deckt: 0.8,
      rand: 0.6,
    );
    for (final d in const [-5.6, -2.4, 2.4, 5.6]) {
      z.p(
        Path()
          ..moveTo(x + d * 0.12, y - 8.4)
          ..cubicTo(x + d * 0.7, y - 6, x + d * 1.25, y - 1, x + d * 0.5, y + 8.6),
        0.32,
      );
    }
    for (final d in const [-4.4, -2.2, 0.0, 2.2, 4.4]) {
      z.bogen(x, y - 9.6, x + d * 0.3, y - 14, x + d, y - 17 + d.abs() * 0.5, 0.55);
    }
    for (final d in const [-1.6, 0.0, 1.6]) {
      z.l(x + d * 0.6, y + 9.6, x + d * 1.4, y + 11.8, 0.32);
    }
  }
  // Maße, wie es sich gehört. Und ein Satz, der nicht auf einen Plan gehört.
  z
    ..l(7, 50, 93, 50, 0.3)
    ..l(7, 48.6, 7, 51.4, 0.3)
    ..l(93, 48.6, 93, 51.4, 0.3);
  if (schrift.isNotEmpty) maleText(z.c, schrift, const Offset(70, 58.6), 5, const Color(0xFF4B5A8C), breite: 44, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w500, zeilen: 1);
}

void _zelte(Planfeder z, String _) {
  // Nacht im Lager. In jedem Zelt brennt eine Lampe.
  z.f(Path()..addRect(const Rect.fromLTRB(0, 0, 100, 24)), const Color(0xFF46587E), deckt: 0.72, rand: 0);
  z.f(Path()..addRect(const Rect.fromLTRB(0, 24, 100, 70)), const Color(0xFFF1E3C6), deckt: 1, rand: 0);
  z.f(
    Path()
      ..moveTo(0, 21)
      ..quadraticBezierTo(24, 12, 52, 19)
      ..quadraticBezierTo(78, 25, 100, 16)
      ..lineTo(100, 70)
      ..lineTo(0, 70)
      ..close(),
    const Color(0xFFE6C892),
    deckt: 1,
  );
  z.f(
    Path()
      ..moveTo(86, 3.4)
      ..quadraticBezierTo(80.6, 8, 86, 12.6)
      ..quadraticBezierTo(76.6, 12, 77, 7.8)
      ..quadraticBezierTo(77.6, 3.4, 86, 3.4),
    _gold,
    deckt: 1,
    rand: 0.3,
  );
  for (final (x, y) in const [(8.0, 5.0), (19.0, 9.0), (31.0, 4.0), (43.0, 8.0), (55.0, 4.6), (67.0, 9.4), (96.0, 6.0)]) {
    z
      ..l(x - 0.9, y, x + 0.9, y, 0.3)
      ..l(x, y - 0.9, x, y + 0.9, 0.3);
  }
  for (var i = 0; i < 8; i++) {
    final oben = i < 4, x = oben ? 16.0 + i * 22 : 12.0 + (i - 4) * 25, y = oben ? 40.0 : 64.0, g = oben ? 0.88 : 1.12;
    z.c
      ..save()
      ..translate(x, y)
      ..scale(g);
    z
      ..f(Planfeder.vieleck_(const [(-9.4, 0), (0, -15), (9.4, 0)]), const Color(0xFFF6EAD0), deckt: 1, rand: 0.5)
      ..f(Planfeder.vieleck_(const [(-9.4, 0), (0, -15), (-3.6, 0)]), _erde, deckt: 0.35, rand: 0)
      ..l(0, -15, 0, -17.4, 0.4)
      ..l(-9.4, 0, -11.6, 1.4, 0.3)
      ..l(9.4, 0, 11.6, 1.4, 0.3)
      ..f(Planfeder.vieleck_(const [(-3.6, 0), (0, -9.4), (3.6, 0)]), _gold, deckt: 1, rand: 0.4);
    // Die Lampe.
    z
      ..k(0, -3.2, 1.3, farbe: const Color(0xFFFFF6C8), deckt: 1, breite: 0.36)
      ..l(0, -4.5, 0, -6, 0.3);
    for (var s = 0; s < 5; s++) {
      final w = -math.pi + s * math.pi / 4;
      z.l(math.cos(w) * 4.6, -3.2 + math.sin(w) * 3.6, math.cos(w) * 6, -3.2 + math.sin(w) * 4.8, 0.22);
    }
    z.c.restore();
  }
}

void _kamelpfad(Planfeder z, String _) {
  // Sehr viel Sand.
  for (final (i, y) in const [14.0, 25.0, 38.0, 52.0].indexed) {
    z.f(
      Path()
        ..moveTo(0, y + 3)
        ..cubicTo(22, y - 9 + i * 2, 40, y + 7, 62, y - 2)
        ..cubicTo(78, y - 8, 90, y + 2, 100, y - 3)
        ..lineTo(100, 70)
        ..lineTo(0, 70)
        ..close(),
      _sand,
      deckt: 0.4,
      rand: 0.4,
    );
  }
  for (var i = 0; i < 120; i++) {
    z.punkt(z.s.z.zwischen(1, 99), z.s.z.zwischen(20, 69), 0.18);
  }
  z.k(12, 7, 3.8, farbe: _gold, deckt: 0.9);
  // Die Spur schlängelt sich bis nach hinten.
  for (final d in const [0.0, 3.0]) {
    z.p(
      Path()
        ..moveTo(40 + d, 70)
        ..cubicTo(36 + d, 58, 74 + d * 0.6, 52, 62 + d * 0.5, 42)
        ..cubicTo(52 + d * 0.4, 34, 78 + d * 0.2, 30, 72 + d * 0.1, 20),
      0.4,
    );
  }
  // Der Lastwagen, hoch beladen.
  z.c
    ..save()
    ..translate(75, 53);
  z
    ..r(-19, -9.4, 23, 8, farbe: _gruen, deckt: 1)
    ..f(Planfeder.vieleck_(const [(4, -1.4), (4, -13), (11, -13), (13.6, -7), (18.6, -6.2), (18.6, -1.4)]), _gruen, deckt: 1)
    ..f(Planfeder.vieleck_(const [(5.8, -7.2), (5.8, -11.4), (10, -11.4), (11.8, -7.2)]), const Color(0xFFDCE9EE), deckt: 1)
    ..k(17.6, -4.2, 0.9, farbe: _gold, deckt: 1);
  for (final (x, w) in const [(-17.0, 6.4), (-10.2, 7.0), (-2.8, 6.0)]) {
    z.r(x, -15, w, 5.6, farbe: _erde, deckt: 1, rund: 1.6);
  }
  z.r(-13, -19.4, 7, 4.4, farbe: _rot, deckt: 1, rund: 0.4);
  for (final x in const [-13.0, 11.6]) {
    z
      ..k(x, 0, 3.6, farbe: const Color(0xFF4A3A30), deckt: 0.95)
      ..k(x, 0, 1.3, farbe: _sand, deckt: 1);
  }
  z.c.restore();
  // Das Kamel dreht allen den Rücken und den Rest der Welt die Nase zu.
  z.c
    ..save()
    ..translate(20, 45)
    ..scale(1.24);
  const fell = Color(0xFFCB9152);
  for (final (x, dx) in const [(-6.6, -0.6), (-4.0, 0.4), (4.4, -0.3), (7.0, 0.5)]) {
    z.f(Planfeder.vieleck_([(x, -4), (x + 1.9, -4), (x + 1.7 + dx, 10.6), (x + 0.2 + dx, 10.6)]), fell, deckt: 1, rand: 0.4);
  }
  z.f(
    Path()
      ..moveTo(-9, -3)
      ..cubicTo(-9.4, -9, -6, -9.6, -4.6, -11)
      ..cubicTo(-2.4, -17.6, 1.6, -17.6, 3.6, -11)
      ..cubicTo(6, -9.6, 7.4, -9.4, 9.4, -12)
      ..cubicTo(10.8, -13.6, 11, -16, 11.2, -18.4)
      ..lineTo(14.6, -18)
      ..cubicTo(15.2, -12, 14, -6, 9.6, -2.6)
      ..cubicTo(4, -0.6, -5, -0.6, -9, -3),
    fell,
    deckt: 1,
    rand: 0.5,
  );
  // Der Kopf, Nase nach oben, Augen zu, Unterlippe vor.
  z.c.translate(0, 4);
  z
    ..f(Planfeder.vieleck_(const [(10.8, -21), (12, -25), (15.4, -26.2), (20.4, -28.4), (21.6, -26.4), (19.8, -24.2), (15.6, -21.4)]), fell, deckt: 1, rand: 0.5)
    ..f(Planfeder.vieleck_(const [(11.8, -24.8), (10.6, -27.6), (13.6, -25.8)]), fell, deckt: 1, rand: 0.4)
    ..bogen(14, -24, 15.2, -23.2, 16.2, -24.6, 0.5)
    ..l(13.4, -26, 16, -27.2, 0.55)
    ..zug(const [(17.4, -23.6), (19, -25), (21.4, -26)], breite: 0.4)
    ..punkt(20, -27.2, 0.3)
    ..bogen(-9, -8, -12.4, -7, -11.4, -2.4, 0.5)
    ..l(-11.4, -2.4, -12.2, -0.6, 0.7);
  // Eine kleine schwarze Wolke darüber.
  final wolke = Path()
    ..moveTo(23, -30)
    ..quadraticBezierTo(22.4, -33.4, 25.6, -32.8)
    ..quadraticBezierTo(27.6, -35.4, 30, -32.6)
    ..quadraticBezierTo(33.2, -32.4, 32, -29.6)
    ..close();
  z.f(wolke, const Color(0xFF4A4650), deckt: 0.6, rand: 0.4);
  z.c.restore();
}

// ---------------------------------------------------------------- Grundrisse

void _reihen(Planfeder z, {required int reihen, required double oben, required double abstand, required double breit, double gang = 5, double g = 1.7}) {
  for (var i = 0; i < reihen; i++) {
    for (var x = gang / 2 + g; x < breit / 2; x += g * 1.35) {
      z
        ..stuhl(50 - x, oben + i * abstand, g)
        ..stuhl(50 + x, oben + i * abstand, g);
    }
  }
}

void _theater(Planfeder z, String _) {
  z.beiwerk();
  z.raum(16, 5, 68, 54, tuer: 46);
  // Bühne mit Vorhang, Souffleurkasten, dann Reihen im Bogen und Logen.
  z
    ..r(24, 7.4, 52, 12, farbe: _erde, deckt: 0.6)
    ..p(
      Path()
        ..moveTo(24, 19.4)
        ..quadraticBezierTo(50, 25.4, 76, 19.4),
    );
  for (var x = 24.0; x < 76; x += 3.2) {
    if (x > 36 && x < 61) continue;
    z.bogen(x, 17.4, x + 1.6, 19.6, x + 3.2, 17.4, 0.6);
  }
  z.rund(50, 22.4, 2.4, math.pi, math.pi, 0.5);
  for (var i = 0; i < 6; i++) {
    final radius = 14.0 + i * 4.3;
    for (var w = 0.42; w < math.pi - 0.42; w += 2.5 / radius) {
      if ((w - math.pi / 2).abs() < 2.4 / radius) continue;
      final o = Offset(50 + math.cos(w) * radius * 1.05, 14.4 + math.sin(w) * radius);
      if (o.dx > 23 && o.dx < 77 && o.dy > 25.4) z.stuhl(o.dx, o.dy);
    }
  }
  for (var i = 0; i < 4; i++) {
    z
      ..r(17.4, 24.0 + i * 7, 4.2, 6, breite: 0.35)
      ..r(78.4, 24.0 + i * 7, 4.2, 6, breite: 0.35);
  }
}

void _kino(Planfeder z, String _) {
  z.beiwerk();
  z.raum(20, 5, 60, 54, tuer: 66);
  // Die Leinwand ist ein einziger Strich, hinten steht der Vorführer.
  z.r(27, 9, 46, 1.4, farbe: const Color(0xFFF6F1E4), deckt: 1, breite: 0.6);
  _reihen(z, reihen: 7, oben: 19, abstand: 4.3, breit: 50);
  z
    ..mauer(38, 49, 24, 1.2)
    ..mauer(38, 49, 1.2, 9)
    ..mauer(60.8, 49, 1.2, 9)
    ..r(48.4, 52.6, 3.2, 3.6, farbe: _rot, deckt: 0.7)
    ..k(46.6, 55.4, 1.3)
    ..k(53.4, 55.4, 1.3);
  for (final x in const [30.0, 70.0]) {
    for (var i = 0; i < 8; i++) {
      final a = i / 8, b = a + 0.07;
      z.l(50 + (x - 50) * a, 52 - 41.6 * a, 50 + (x - 50) * b, 52 - 41.6 * b, 0.24);
    }
  }
}

void _kirche(Planfeder z, String _) {
  z.beiwerk();
  // Ein Kreuz, oben rund, unten der Turm.
  final p = Path()
    ..moveTo(40, 14)
    ..arcToPoint(const Offset(60, 14), radius: const Radius.circular(10))
    ..lineTo(60, 20)
    ..lineTo(76, 20)
    ..lineTo(76, 32)
    ..lineTo(60, 32)
    ..lineTo(60, 63)
    ..lineTo(40, 63)
    ..lineTo(40, 32)
    ..lineTo(24, 32)
    ..lineTo(24, 20)
    ..lineTo(40, 20)
    ..close();
  z
    ..p(p, 1.5)
    ..r(45, 10.4, 10, 3.6, farbe: _erde, deckt: 0.8)
    ..l(50, 6.6, 50, 9.6, 0.5)
    ..l(49, 7.6, 51, 7.6, 0.5);
  for (var i = 0; i < 6; i++) {
    z
      ..r(42, 34.0 + i * 3.5, 6.4, 1.6, breite: 0.32, farbe: _erde)
      ..r(51.6, 34.0 + i * 3.5, 6.4, 1.6, breite: 0.32, farbe: _erde);
  }
  for (var i = 0; i < 3; i++) {
    z
      ..r(26.4 + i * 3.6, 22.4, 1.6, 7.2, breite: 0.32, farbe: _erde)
      ..r(64.8 + i * 3.6, 22.4, 1.6, 7.2, breite: 0.32, farbe: _erde);
  }
  z
    ..l(40, 56, 60, 56, 0.8)
    ..k(50, 59.6, 2.2)
    ..k(50, 59.6, 0.6);
  for (final x in const [41.6, 58.4]) {
    for (var i = 0; i < 4; i++) {
      z.k(x, 21 + i * 11.0, 0.5, farbe: _erde, deckt: 1);
    }
  }
}

void _zirkus(Planfeder z, String _) {
  z.beiwerk();
  for (final (r, b) in const [(28.0, 0.9), (27.0, 0.3), (9.4, 1.1), (8.4, 0.3)]) {
    z.k(46, 34, r, breite: b);
  }
  // Ringsherum Bänke, vier Masten, ein Eingang mit Vorhang.
  for (var i = 0; i < 5; i++) {
    final r = 12.4 + i * 3.0;
    for (final a in const [0.25, 1.82, 3.39, 4.96]) {
      z.rund(46, 34, r, a, 1.06, 1);
    }
  }
  for (var i = 0; i < 4; i++) {
    final w = math.pi / 4 * (2 * i + 1) + 0.78;
    z.k(46 + math.cos(w) * 11, 34 + math.sin(w) * 11, 0.9, farbe: _rot, deckt: 1);
  }
  for (var i = 0; i < 24; i++) {
    final w = i * math.pi / 12;
    z
      ..l(46 + math.cos(w) * 28, 34 + math.sin(w) * 28, 46 + math.cos(w) * 31.4, 34 + math.sin(w) * 31.4, 0.25)
      ..punkt(46 + math.cos(w) * 31.6, 34 + math.sin(w) * 31.6, 0.34);
  }
  // Drei Kreise in der Manege: So weit läuft das Pferd.
  z.rund(46, 34, 5.4, 0.4, 5, 0.3);
  z.zug(const [(50.4, 38.4), (51.2, 36), (48.8, 36.8)], breite: 0.3);
  for (final (x, y) in const [(82.0, 26.0), (82.0, 36.0), (82.0, 46.0)]) {
    z
      ..r(x - 5, y - 3, 10, 6, rund: 0.6)
      ..k(x - 3, y + 3.4, 0.8)
      ..k(x + 3, y + 3.4, 0.8);
  }
}

void _schule(Planfeder z, String _) {
  z.beiwerk();
  z.raum(14, 6, 72, 52, tuer: 17);
  // Die Tafel, das Pult, zwanzig Tische zu zweit, Garderobenhaken.
  z
    ..r(34, 7.8, 32, 1.6, farbe: _gruen, deckt: 1, breite: 0.6)
    ..r(42, 13, 13, 5, farbe: _erde, deckt: 0.8)
    ..stuhl(48.4, 11.6, 2);
  for (var y = 0; y < 4; y++) {
    for (var x = 0; x < 3; x++) {
      final o = Offset(24.0 + x * 20, 24.6 + y * 7.6);
      z
        ..r(o.dx, o.dy, 12, 2.8, farbe: _erde, deckt: 0.6)
        ..stuhl(o.dx + 3, o.dy + 4.3, 2)
        ..stuhl(o.dx + 9, o.dy + 4.3, 2);
    }
  }
  for (var i = 0; i < 9; i++) {
    z
      ..l(15.4, 13 + i * 3.6, 17.4, 13 + i * 3.6, 0.35)
      ..punkt(17.6, 13 + i * 3.6, 0.4);
  }
  for (var i = 0; i < 4; i++) {
    z.r(84.4, 12.0 + i * 11, 1.8, 7, farbe: const Color(0xFFDCE9EE), deckt: 1, breite: 0.3);
  }
}

void _schwimmbad(Planfeder z, String _) {
  z.beiwerk();
  z.raum(6, 6, 82, 52, tuer: 74);
  z.r(16, 12, 50, 34, farbe: _blau, deckt: 0.6, breite: 0.8);
  for (var i = 1; i < 5; i++) {
    for (var x = 16.0; x < 65; x += 2.6) {
      z.l(x, 12 + i * 6.8, x + 1.4, 12 + i * 6.8, 0.55);
    }
  }
  for (var i = 0; i < 5; i++) {
    z
      ..r(12, 13.6 + i * 6.8, 3.4, 3.6, farbe: _sand, deckt: 0.9)
      ..bogen(38, 15.4 + i * 6.8, 39.6, 14.2 + i * 6.8, 41.2, 15.4 + i * 6.8, 0.3)
      ..bogen(41.2, 15.4 + i * 6.8, 42.8, 16.6 + i * 6.8, 44.4, 15.4 + i * 6.8, 0.3);
  }
  // Das kleine Becken, der Sprungturm, eine Leiter und die Stühle vom Bademeister.
  z
    ..p(kreisPfad(const Offset(77, 23), 7.6), 0.8)
    ..f(kreisPfad(const Offset(77, 23), 7.6), _blau, deckt: 0.5, rand: 0)
    ..r(64, 38.4, 6, 3, farbe: _rot, deckt: 0.8)
    ..r(70, 36.8, 5, 6.2)
    ..l(66, 15, 68, 15)
    ..l(66, 17.6, 68, 17.6);
  for (var i = 0; i < 6; i++) {
    z.r(20.0 + i * 7.6, 50, 5, 3, breite: 0.3, rund: 0.5);
  }
}

void _bahnhof(Planfeder z, String _) {
  z.beiwerk();
  // Drei Gleise mit Schwellen, zwei Bahnsteige, unten die Halle.
  for (final y in const [8.0, 23.0, 38.0]) {
    for (var x = 3.0; x < (y < 10 ? 87 : 97); x += 2.6) {
      z.l(x, y - 2.6, x, y + 2.6, 0.55);
    }
    z
      ..l(2, y - 1.4, y < 10 ? 88 : 98, y - 1.4, 0.5)
      ..l(2, y + 1.4, y < 10 ? 88 : 98, y + 1.4, 0.5);
  }
  for (final y in const [12.4, 27.4]) {
    z.r(6, y, 80, 6.2, farbe: _sand, deckt: 0.7);
    for (var x = 13.0; x < 84; x += 12) {
      z.k(x, y + 3.1, 0.7, farbe: _erde, deckt: 1);
      if (x < 80) z.r(x + 3.4, y + 2.2, 5, 1.8, breite: 0.3);
    }
  }
  // Ein Zug steht da.
  for (var i = 0; i < 3; i++) {
    z.r(22.0 + i * 17, 20.2, 16, 5.6, farbe: _rot, deckt: 0.8, rund: i == 2 ? 2.4 : 0.6);
  }
  z
    ..raum(22, 44, 50, 19, tuer: 43)
    ..mauer(38, 45, 1, 9)
    ..k(30, 53, 3.2)
    ..l(30, 53, 30, 50.8, 0.4)
    ..l(30, 53, 31.6, 53.8, 0.4);
  for (var i = 0; i < 3; i++) {
    z.r(54.0 + i * 5.4, 46, 4.4, 3, farbe: _erde, deckt: 0.7);
  }
}

void _irrgarten(Planfeder z, String _) {
  z.beiwerk();
  // Hecken, von oben: ein Gitter, in dem jeder Weg irgendwo endet.
  const sp = 9, ze = 7, w = 7.0, x0 = 14.0, y0 = 7.0;
  final offen = <(int, int, int)>{}, da = <(int, int)>{(0, 0)}, weg = <(int, int)>[(0, 0)], wahl = math.Random(17);
  while (weg.isNotEmpty) {
    final (x, y) = weg.last;
    final n = [for (final (i, (a, b)) in const [(1, 0), (0, 1), (-1, 0), (0, -1)].indexed) if (x + a >= 0 && x + a < sp && y + b >= 0 && y + b < ze && !da.contains((x + a, y + b))) (i, x + a, y + b)];
    if (n.isEmpty) {
      weg.removeLast();
      continue;
    }
    final (i, a, b) = n[wahl.nextInt(n.length)];
    offen
      ..add((x, y, i))
      ..add((a, b, (i + 2) % 4));
    da.add((a, b));
    weg.add((a, b));
  }
  void hecke(double x, double y, double a, double b) {
    z.c.drawLine(
      Offset(x, y),
      Offset(a, b),
      Paint()
        ..color = z.ton_(_gruen, 1.6)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    z.l(x, y, a, b, 0.5);
  }

  for (var y = 0; y < ze; y++) {
    for (var x = 0; x < sp; x++) {
      final a = x0 + x * w, b = y0 + y * w;
      if (y == 0 && x != 0) hecke(a, b, a + w, b);
      if (x == 0) hecke(a, b, a, b + w);
      if (!offen.contains((x, y, 1)) && !(y == ze - 1 && x == sp - 1)) hecke(a, b + w, a + w, b + w);
      if (!offen.contains((x, y, 0))) hecke(a + w, b, a + w, b + w);
    }
  }
  // In der Mitte ein Brunnen, am Ausgang eine Bank.
  z
    ..k(x0 + 4.5 * w, y0 + 3.5 * w, 1.9, farbe: _blau, deckt: 1)
    ..k(x0 + 4.5 * w, y0 + 3.5 * w, 0.6)
    ..r(x0 + 8.1 * w, 59.4, 5.4, 1.8, farbe: _erde);
}

void _buecherei(Planfeder z, String _) {
  z.beiwerk();
  z.raum(8, 5, 78, 54, tuer: 42);
  // Regale, dicht an dicht, mit lauter Buchrücken.
  for (var i = 0; i < 6; i++) {
    final x = 13.0 + i * 7;
    z.r(x, 10, 3.6, 30, farbe: _erde, deckt: 0.6);
    for (var y = 11.6; y < 39.4; y += 1.7) {
      z.l(x, y, x + 3.6, y, 0.26);
    }
    z.l(x + 1.8, 10, x + 1.8, 40, 0.4);
  }
  for (var x = 11.0; x < 40; x += 1.7) {
    z.l(x, 54.4, x, 57.4, 0.26);
  }
  z.r(10, 54.4, 30, 3, breite: 0.4);
  // Lesetische mit Lampen, eine Leiter, das Pult.
  for (var i = 0; i < 3; i++) {
    final y = 12.0 + i * 11.4;
    z
      ..r(60, y, 19, 5, farbe: _sand, deckt: 0.6)
      ..k(65, y + 2.5, 1.2, farbe: _gruen, deckt: 1)
      ..k(74, y + 2.5, 1.2, farbe: _gruen, deckt: 1);
    for (final x in const [63.0, 69.5, 76.0]) {
      z
        ..stuhl(x, y - 1.7)
        ..stuhl(x, y + 6.7);
    }
  }
  z
    ..rund(70, 58, 8, math.pi + 0.2, math.pi - 0.4, 0.9)
    ..rund(70, 58, 5.6, math.pi + 0.2, math.pi - 0.4, 0.5)
    ..stuhl(70, 54.8, 2.2);
}

void _gasthaus(Planfeder z, String _) {
  z.beiwerk();
  z.raum(8, 5, 78, 54, tuer: 20);
  // Runde Tische mit Stühlen, hinten die Küche mit Herd und Spüle.
  for (final (x, y, r) in const [(19.0, 15.0, 3.6), (36.0, 14.0, 3.0), (18.0, 32.0, 3.0), (36.0, 31.0, 4.4), (53.0, 21.0, 3.4), (52.0, 42.0, 4.0), (36.0, 49.0, 3.0)]) {
    z.k(x, y, r, farbe: const Color(0xFFF6F1E4), deckt: 0.9);
    final n = r > 4 ? 6 : 4;
    for (var i = 0; i < n; i++) {
      final w = i * 2 * math.pi / n + x;
      z.stuhl(x + math.cos(w) * (r + 1.7), y + math.sin(w) * (r + 1.7), 1.9);
    }
    z
      ..k(x, y, 0.6, farbe: _gold, deckt: 1, breite: 0.25)
      ..k(x - r * 0.55, y, 0.8, breite: 0.25)
      ..k(x + r * 0.55, y, 0.8, breite: 0.25);
  }
  z
    ..mauer(63, 6, 1.4, 34)
    ..mauer(63, 48, 1.4, 10)
    ..r(76, 9, 8, 13, farbe: _rot, deckt: 0.5);
  for (final (x, y) in const [(78.2, 12.0), (81.8, 12.0), (78.2, 16.0), (81.8, 16.0)]) {
    z
      ..k(x, y, 1.4)
      ..k(x, y, 0.7, breite: 0.25);
  }
  z
    ..r(67, 9, 7, 4.6, farbe: _blau, deckt: 0.6)
    ..k(70.4, 11.2, 1.4, breite: 0.3)
    ..r(68, 28, 13, 5.6, farbe: _erde, deckt: 0.6)
    ..r(66.4, 52, 14, 5, farbe: _erde, deckt: 0.4);
  // Kochlöffel und Messer auf dem Küchentisch.
  z
    ..l(70, 30, 74, 31.4, 0.4)
    ..k(74.6, 31.6, 0.7, breite: 0.3)
    ..l(76, 29.4, 79, 31.6, 0.6);
}

void _kegelbahn(Planfeder z, String _) {
  z.beiwerk();
  z.raum(4, 9, 84, 48, tuer: 8);
  for (var i = 0; i < 4; i++) {
    final y = 14.0 + i * 9.4;
    z
      ..r(20, y, 62, 6, farbe: _sand, deckt: 0.7)
      ..l(20, y - 1, 82, y - 1, 0.4)
      ..l(20, y + 7, 82, y + 7, 0.4);
    // Neun Kegel im Viereck auf der Spitze.
    for (final (a, b) in const [(0, 0), (1, -1), (1, 1), (2, -2), (2, 0), (2, 2), (3, -1), (3, 1), (4, 0)]) {
      z.k(72.0 + a * 1.9, y + 3 + b * 1.15, 0.6, farbe: _rot, deckt: 1, breite: 0.28);
    }
    z.l(28, y, 28, y + 6, 0.6);
  }
  z
    ..k(38, 17, 1.4, farbe: _erde, deckt: 1)
    ..l(40.6, 17, 46, 17, 0.25)
    ..k(24, 35.8, 1.4, farbe: _erde, deckt: 1);
  for (var i = 0; i < 4; i++) {
    z.k(9, 16.0 + i * 3.4, 1.4, farbe: _erde, deckt: 0.8);
  }
  z
    ..r(6.6, 13.6, 4.8, 15, breite: 0.4)
    ..k(12, 38, 3.4, farbe: const Color(0xFFF6F1E4), deckt: 0.9);
  for (var i = 0; i < 4; i++) {
    z.stuhl(12 + math.cos(i * math.pi / 2) * 5, 38 + math.sin(i * math.pi / 2) * 5, 1.9);
  }
}

void _leuchtturm(Planfeder z, String _) {
  z.beiwerk();
  // Links steht er ganz, rechts sieht man in ihn hinein: lauter Treppe.
  z
    ..f(Planfeder.vieleck_(const [(17, 60), (20.6, 21), (31.4, 21), (35, 60)]), const Color(0xFFF6F1E4), deckt: 0.8, rand: 0.7)
    ..f(Planfeder.vieleck_(const [(17.7, 52), (18.6, 42.6), (33.4, 42.6), (34.3, 52)]), _rot, deckt: 0.95)
    ..f(Planfeder.vieleck_(const [(19.4, 34), (20.2, 26), (31.8, 26), (32.6, 34)]), _rot, deckt: 0.95)
    ..r(18.6, 19, 14.8, 2, farbe: _erde, deckt: 0.8)
    ..r(22, 11.6, 8, 7.4, farbe: _gold, deckt: 0.95)
    ..f(Planfeder.vieleck_(const [(21, 11.6), (26, 6.4), (31, 11.6)]), _rot, deckt: 1)
    ..r(24.2, 55, 3.6, 5);
  for (final d in const [-1.0, 1.0]) {
    for (final y in const [10.0, 15.0, 20.0]) {
      z.l(26 + d * 6, 15, 26 + d * 17, y, 0.3);
    }
  }
  for (var x = 3.0; x < 46; x += 4.4) {
    z.bogen(x, 62, x + 2.2, 60, x + 4.4, 62, 0.45);
  }
  z
    ..k(68, 33, 23, breite: 1.4)
    ..k(68, 33, 18.6, breite: 0.6)
    ..k(68, 33, 5, breite: 0.9, farbe: _erde);
  for (var i = 0; i < 22; i++) {
    final w = i * 2 * math.pi / 24 + 1.8;
    z.l(68 + math.cos(w) * 5, 33 + math.sin(w) * 5, 68 + math.cos(w) * 18.6, 33 + math.sin(w) * 18.6, 0.4);
  }
  z.rund(68, 33, 12, 2, 4.4, 0.3);
}

void _hafen(Planfeder z, String _) {
  z.beiwerk();
  // Unten die Mauer, davor Stege, daran Boote. Und Wellen.
  z.f(Path()..addRect(const Rect.fromLTRB(2, 3, 88, 46)), _blau, deckt: 0.45, rand: 0);
  for (var i = 0; i < 16; i++) {
    final x = 5 + (i * 23.7) % 78, y = 6.0 + (i * 9.1) % 37;
    z.bogen(x, y, x + 1.3, y - 1.2, x + 2.6, y, 0.3);
    z.bogen(x + 2.6, y, x + 3.9, y - 1.2, x + 5.2, y, 0.3);
  }
  z.mauer(2, 46, 86, 3);
  void boot(double x, double y, double g, Color f, {bool mast = false}) {
    z.c
      ..save()
      ..translate(x, y)
      ..scale(g);
    z.f(
      Path()
        ..moveTo(0, -7)
        ..quadraticBezierTo(3.4, -2.6, 2.6, 5)
        ..lineTo(-2.6, 5)
        ..quadraticBezierTo(-3.4, -2.6, 0, -7),
      f,
      deckt: 1,
    );
    mast
        ? (z
            ..k(0, -1, 0.6, farbe: _erde, deckt: 1)
            ..l(0, -1, 0, 4, 0.6))
        : (z
            ..r(-1.6, -1, 3.2, 3)
            ..l(-2.6, 3.4, 2.6, 3.4, 0.3));
    z.c.restore();
  }

  for (final (i, x) in const [18.0, 42.0, 66.0].indexed) {
    z.r(x, 14, 3, 32, farbe: _erde, deckt: 0.7);
    for (var y = 17.0; y < 46; y += 3) {
      z.l(x, y, x + 3, y, 0.25);
    }
    for (var k = 0; k < 3; k++) {
      if ((i + k) % 4 != 3) boot(x - 5, 21.0 + k * 10, 0.72, [_rot, _sand, _gruen][k], mast: k.isEven);
      if ((i * 2 + k) % 5 != 1) boot(x + 8, 20.0 + k * 10, 0.72, [_sand, _gruen, _rot][k], mast: k.isOdd);
    }
  }
  // Poller, ein Kran und der Schuppen.
  for (var x = 8.0; x < 86; x += 9) {
    z.k(x, 47.5, 0.7, farbe: _erde, deckt: 1);
  }
  z
    ..r(10, 51.4, 22, 9, farbe: _sand, deckt: 0.7)
    ..l(10, 55.9, 32, 55.9, 0.4)
    ..k(48, 55.6, 4)
    ..l(48, 55.6, 60, 48.8, 0.9)
    ..l(48, 57, 60, 48.8, 0.4)
    ..k(60, 48.8, 0.8);
}

void _tennis(Planfeder z, String _) {
  z.beiwerk();
  // Zwei Plätze mit Netz, dazwischen der Stuhl für den, der immer recht hat.
  for (final x in const [6.0, 48.0]) {
    z
      ..r(x, 6, 37, 52, farbe: _rot, deckt: 0.4, breite: 0.35)
      ..r(x + 7, 11, 23, 42, breite: 0.6)
      ..l(x + 10, 11, x + 10, 53, 0.45)
      ..l(x + 27, 11, x + 27, 53, 0.45)
      ..l(x + 10, 21.6, x + 27, 21.6, 0.45)
      ..l(x + 10, 42.4, x + 27, 42.4, 0.45)
      ..l(x + 18.5, 21.6, x + 18.5, 42.4, 0.45)
      ..l(x + 4.6, 32, x + 32.4, 32, 0.9);
    for (var a = x + 5.4; a < x + 32; a += 1.2) {
      z.l(a, 31.2, a, 32.8, 0.2);
    }
  }
  z
    ..r(43.6, 30.2, 3.8, 3.6, farbe: _erde, deckt: 0.9)
    ..k(23, 25, 0.8, farbe: _gold, deckt: 1)
    ..k(70, 40, 0.8, farbe: _gold, deckt: 1)
    ..k(88.4, 60, 0.8, farbe: _gold, deckt: 1);
}
