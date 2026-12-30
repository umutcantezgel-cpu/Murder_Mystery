import 'dart:math' as math;
import 'dart:ui';

import 'dinge.dart';
import 'farben.dart';

/// Omas zwölf alte Fotos, je 400 mal 280. Auf jedem steht hinten derselbe Mann und schaut weg.
const fotomass = Size(400, 280);

/// Wo er steht: die Mitte seines Rückens und wie groß er ist.
(Offset, double) mannAuf(int nr) => switch (nr) {
  0 => (const Offset(356, 168), 0.62),
  1 => (const Offset(58, 166), 0.6),
  2 => (const Offset(330, 196), 0.6),
  3 => (const Offset(262, 166), 0.56),
  4 => (const Offset(300, 128), 0.5),
  5 => (const Offset(108, 176), 0.66),
  6 => (const Offset(330, 160), 0.62),
  7 => (const Offset(222, 186), 0.7),
  8 => (const Offset(366, 138), 0.46),
  9 => (const Offset(96, 218), 0.6),
  10 => (const Offset(74, 184), 0.72),
  _ => (const Offset(176, 150), 1.5),
};

const _sepia = ColorFilter.matrix([0.36, 0.60, 0.16, 0, 14, 0.31, 0.53, 0.14, 0, 4, 0.22, 0.40, 0.11, 0, -8, 0, 0, 0, 1, 0]);

void maleFoto(Canvas c, int nr) {
  const r = Rect.fromLTWH(0, 0, 400, 280);
  c.save();
  c.clipRect(r);
  c.saveLayer(r, Paint()..colorFilter = _sepia);
  _szenen[nr](c);
  if (nr < 11) {
    final (m, g) = mannAuf(nr);
    _mann(c, m, g, arme: nr == 8, pfeift: nr == 4, halb: nr == 5);
    if (nr == 1) _hecke(c, 206);
  }
  c.restore();
  // Ränder dunkeln nach, in der Mitte bleicht das Bild aus.
  c.drawRect(r, Paint()..shader = Gradient.radial(r.center, 250, const [Color(0x22FFF3D0), Color(0x00000000), Color(0x77301808)], const [0, 0.55, 1]));
  c.strich(const Offset(300, -4), const Offset(322, 66), 1, const Color(0x55FFF8E0));
  c.strich(const Offset(30, 286), const Offset(66, 240), 1, const Color(0x44FFF8E0));
  c.restore();
}

/// Von hinten: Mütze, breite Schultern, die Hände auf dem Rücken. [m] ist die Mitte des Rückens.
void _mann(Canvas c, Offset m, double gross, {bool arme = false, bool pfeift = false, bool halb = false}) => c.um(m, 0, gross: gross, () {
  if (halb) c.clipRect(const Rect.fromLTRB(-2, -120, 80, 120));
  const mantel = Color(0xFF2E3A5E), dunkel = Color(0xFF1C2440), haut = Color(0xFFE9B892);
  c.boden(const Offset(4, 74), 76, 0.2, 0.4);
  for (final x in const [-11.0, 11.0]) {
    c.kasten(Rect.fromLTRB(x - 9, 30, x + 9, 72), dunkel, 4);
    c.oval(Rect.fromLTRB(x - 12, 66, x + 11, 77), const Color(0xFF14121A));
  }
  if (arme) {
    c.strich(const Offset(-26, -18), const Offset(-66, -30), 14, mantel);
    c.strich(const Offset(26, -18), const Offset(52, -62), 14, mantel);
    c.kreis(const Offset(-70, -31), 8, const Color(0xFFFDF8EC));
    c.kreis(const Offset(55, -68), 8, const Color(0xFFFDF8EC));
  }
  c.form(
    Path()
      ..moveTo(-34, -20)
      ..quadraticBezierTo(-30, pfeift ? -46 : -38, 0, -40)
      ..quadraticBezierTo(30, pfeift ? -46 : -38, 34, -20)
      ..lineTo(30, 40)
      ..lineTo(-30, 40)
      ..close(),
    mantel,
    schatten: dunkel,
    licht: const Offset(-5, -2),
  );
  c.strich(const Offset(0, -34), const Offset(0, 38), 1.6, dunkel);
  c.kasten(const Rect.fromLTRB(-31, 4, 31, 10), dunkel);
  c.strich(const Offset(0, 24), const Offset(0, 40), 4, dunkel);
  if (!arme) {
    c.strich(const Offset(-32, -10), const Offset(-10, 18), 12, dunkel);
    c.strich(const Offset(32, -10), const Offset(10, 18), 12, dunkel);
    c.kreis(const Offset(0, 19), 8, haut);
  }
  // Die Schnur, an der nichts mehr hängt.
  c.zug(
    Path()
      ..moveTo(-12, -40)
      ..quadraticBezierTo(0, -30, 12, -40),
    2.4,
    const Color(0xFFF7ECD0),
  );
  // Nacken, Ohren und ein frischer Haarschnitt: Man sieht ihn wirklich nur von hinten.
  c.kasten(const Rect.fromLTRB(-9, -56, 9, -36), haut);
  c.kreis(const Offset(-17, -58), 5.5, haut);
  c.kreis(const Offset(17, -58), 5.5, haut);
  c.flaeche(
    Path()
      ..moveTo(-16, -70)
      ..lineTo(16, -70)
      ..lineTo(15, -54)
      ..quadraticBezierTo(8, -47, 0, -50)
      ..quadraticBezierTo(-8, -47, -15, -54)
      ..close(),
    const Color(0xFFB98A5C),
  );
  for (final x in const [-9.0, -3.0, 3.0, 9.0]) {
    c.strich(Offset(x, -62), Offset(x * 0.9, -52), 1.4, const Color(0xFF8A6440));
  }
  c.form(
    Path()
      ..moveTo(-24, -66)
      ..quadraticBezierTo(-22, -86, 0, -86)
      ..quadraticBezierTo(22, -86, 24, -66)
      ..quadraticBezierTo(0, -60, -24, -66)
      ..close(),
    mantel,
    schatten: dunkel,
  );
  c.zug(
    Path()
      ..moveTo(-17, -63)
      ..quadraticBezierTo(0, -58, 17, -63),
    5,
    dunkel,
  );
  if (pfeift) {
    for (final (x, y) in const [(34.0, -80.0), (50.0, -98.0)]) {
      c.kreis(Offset(x, y), 5, dunkel);
      c.strich(Offset(x + 4, y), Offset(x + 4, y - 18), 2.4, dunkel);
    }
  }
});

final _szenen = <void Function(Canvas c)>[_backstube, _villa, _schloss, _sommerfest, _garten, _schule, _faehre, _markt, _hochzeit, _berg, _egon, _zuzweit];

void _himmel(Canvas c, double bis, [Color oben = const Color(0xFFB9D3EA), Color unten = const Color(0xFFF2EBD8)]) {
  c.kasten(Rect.fromLTRB(0, bis - 1, 400, 280), unten);
  c.verlauf(Rect.fromLTRB(0, 0, 400, bis), [oben, unten]);
}

void _grund(Canvas c, double ab, Color f) => c.kasten(Rect.fromLTRB(0, ab, 400, 280), f);

void _pflaster(Canvas c, double ab) {
  _grund(c, ab, const Color(0xFFB4A892));
  for (var z = 0; z < 6; z++) {
    final y = ab + 8 + z * z * 3.4 + z * 5;
    for (var i = 0; i < 16; i++) {
      c.oval(Rect.fromLTWH(i * (22.0 + z * 4) - (z.isOdd ? 12 : 0), y, 15.0 + z * 3, 4.0 + z), const Color(0xFF9C8F78));
    }
  }
}

void _hecke(Canvas c, double y) {
  for (var i = 0; i < 5; i++) {
    c.ball(Offset(12 + i * 26, y), 22, const Color(0xFF6E9A62));
  }
}

void _baum(Canvas c, Offset fuss, double g, [Color f = const Color(0xFF6E9A62)]) => c.um(fuss, 0, gross: g, () {
  c.boden(const Offset(0, 2), 70, 0.2, 0.3);
  c.kasten(const Rect.fromLTRB(-9, -70, 9, 2), const Color(0xFF6E4A34), 3);
  for (final (x, y, r) in const [(-24.0, -84.0, 27.0), (24.0, -86.0, 28.0), (0.0, -110.0, 32.0), (0.0, -78.0, 26.0)]) {
    c.ball(Offset(x, y), r, f);
  }
});

void _fenster(Canvas c, Rect r, {bool licht = false}) {
  c.kasten(r.inflate(3), const Color(0xFFFDF6E3), 2);
  c.kasten(r, licht ? const Color(0xFFFFE79A) : const Color(0xFF54688C));
  c.strich(r.topCenter, r.bottomCenter, 2, const Color(0xFFFDF6E3));
  c.strich(r.centerLeft, r.centerRight, 2, const Color(0xFFFDF6E3));
}

void _dach(Canvas c, double links, double rechts, double unten, double hoch, Color f) => c.form(Path()..addPolygon([Offset(links, unten), Offset(rechts, unten), Offset(rechts - 26, unten - hoch), Offset(links + 26, unten - hoch)], true), f);

void _laterne(Canvas c, Offset fuss, double hoch, {bool an = false}) {
  c.strich(fuss, fuss - Offset(0, hoch), 5, const Color(0xFF2A2A33));
  c.kasten(Rect.fromCenter(center: fuss, width: 18, height: 7), const Color(0xFF2A2A33), 2);
  final o = fuss - Offset(0, hoch + 12);
  if (an) c.schein(o, 50, const Color(0xAAFFE79A));
  c.kasten(Rect.fromCenter(center: o, width: 17, height: 24), an ? const Color(0xFFFFF0B0) : const Color(0xFFDDE4EA), 3);
  c.flaeche(Path()..addPolygon([o + const Offset(-13, -12), o + const Offset(13, -12), o + const Offset(0, -24)], true), const Color(0xFF2A2A33));
}

void _girlande(Canvas c, Offset a, Offset b, double tief) {
  final p = Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo((a.dx + b.dx) / 2, math.max(a.dy, b.dy) + tief, b.dx, b.dy);
  c.zug(p, 1.6, const Color(0xFF3A3340));
  final m = p.computeMetrics().first;
  for (var d = 14.0; d < m.length; d += 26) {
    final o = m.getTangentForOffset(d)!.position;
    c.ball(o + const Offset(0, 9), 7, const [Color(0xFFFFE79A), Color(0xFFF2B8A0), Color(0xFFE6EEF6)][(d ~/ 26) % 3]);
  }
}

/// Leute in der Menge, nur als Kleider und Köpfe.
void _leutchen(Canvas c, Offset fuss, double g, Color kleid, {bool rock = false, Color haar = const Color(0xFF4A342A), double dreh = 0}) => c.um(fuss, dreh, gross: g, () {
  c.boden(const Offset(0, 1), 34, 0.24, 0.3);
  if (rock) {
    c.form(Path()..addPolygon(const [Offset(-7, -46), Offset(7, -46), Offset(17, -4), Offset(-17, -4)], true), kleid);
  } else {
    c.kasten(const Rect.fromLTRB(-8, -20, -1, 0), const Color(0xFF2A2A33), 2);
    c.kasten(const Rect.fromLTRB(1, -20, 8, 0), const Color(0xFF2A2A33), 2);
    c.block(const Rect.fromLTRB(-11, -48, 11, -14), kleid, rund: 6, licht: const Offset(-3, -2));
  }
  c.kreis(const Offset(0, -57), 9, const Color(0xFFEAC0A0));
  c.drawArc(const Rect.fromLTRB(-10, -68, 10, -46), math.pi, math.pi, true, fuell(haar));
});

void _backstube(Canvas c) {
  _himmel(c, 120);
  c.block(const Rect.fromLTRB(40, 46, 312, 214), const Color(0xFFE7D3B0), rund: 0, schatten: const Color(0xFFD0B98F));
  _dach(c, 26, 326, 50, 40, const Color(0xFFA5533C));
  _fenster(c, const Rect.fromLTRB(76, 62, 112, 96));
  _fenster(c, const Rect.fromLTRB(236, 62, 272, 96));
  c.kasten(const Rect.fromLTRB(66, 134, 196, 200), const Color(0xFF54688C), 3);
  for (var i = 0; i < 5; i++) {
    c.ball(Offset(84 + i * 24, 188), 10, const Color(0xFFD9A05A));
  }
  for (var i = 0; i < 7; i++) {
    c.flaeche(Path()..addPolygon([Offset(58 + i * 21, 112), Offset(79 + i * 21, 112), Offset(77 + i * 21, 138), Offset(52 + i * 21, 138)], true), i.isEven ? const Color(0xFFB0413E) : const Color(0xFFFDF6E3));
  }
  c.kasten(const Rect.fromLTRB(224, 128, 276, 214), const Color(0xFF6E4A34), 3);
  _fenster(c, const Rect.fromLTRB(234, 138, 266, 170));
  // Eine Brezel als Schild.
  c.strich(const Offset(300, 104), const Offset(334, 104), 4, const Color(0xFF2A2A33));
  c.drawCircle(const Offset(320, 122), 8, stift(const Color(0xFFC98B45), 5));
  c.drawCircle(const Offset(332, 122), 8, stift(const Color(0xFFC98B45), 5));
  c.drawArc(const Rect.fromLTRB(308, 112, 344, 146), 0.2, 2.7, false, stift(const Color(0xFFC98B45), 5));
  _pflaster(c, 212);
  _leutchen(c, const Offset(150, 248), 1.06, const Color(0xFFD06A8C), rock: true, haar: const Color(0xFF7A4A2E));
  c.block(const Rect.fromLTRB(162, 214, 184, 230), const Color(0xFFC99A66), rund: 4, licht: const Offset(-2, -2));
}

void _villa(Canvas c) {
  _himmel(c, 150);
  c.block(const Rect.fromLTRB(110, 40, 372, 200), const Color(0xFFEDE6D8), rund: 0, schatten: const Color(0xFFD6CDBA));
  _dach(c, 98, 384, 44, 36, const Color(0xFF5D6A86));
  for (final x in const [134.0, 182.0, 284.0, 332.0]) {
    _fenster(c, Rect.fromLTWH(x, 62, 24, 38));
    _fenster(c, Rect.fromLTWH(x, 126, 24, 44));
  }
  for (final x in const [218.0, 260.0]) {
    c.kasten(Rect.fromLTRB(x - 6, 108, x + 6, 204), const Color(0xFFFDF8EC), 2);
  }
  c.kasten(const Rect.fromLTRB(206, 98, 272, 110), const Color(0xFFFDF8EC));
  c.kasten(const Rect.fromLTRB(226, 130, 252, 204), const Color(0xFF6E4A34));
  _grund(c, 200, const Color(0xFF9DB286));
  c.flaeche(Path()..addPolygon(const [Offset(216, 200), Offset(262, 200), Offset(320, 280), Offset(150, 280)], true), const Color(0xFFD9CDB4));
  maleDing(c, 1, const Offset(236, 262), 0.86);
  // Der kleine Steif, im Galopp.
  c.um(const Offset(238, 196), 0.12, () {
    c.block(const Rect.fromLTRB(-13, -4, 13, 26), const Color(0xFF3F5A8C), rund: 7, licht: const Offset(-3, -3));
    c.strich(const Offset(6, 6), const Offset(26, 0), 6, const Color(0xFF3F5A8C));
    c.ball(const Offset(0, -16), 14, const Color(0xFFF0CDB4));
    c.drawArc(const Rect.fromLTRB(-15, -32, 15, -2), math.pi, math.pi, true, fuell(const Color(0xFF3A3340)));
    c.zug(
      Path()
        ..moveTo(-3, -11)
        ..quadraticBezierTo(4, -4, 10, -12),
      2.4,
      const Color(0xFF7A3A2E),
    );
  });
}

void _schloss(Canvas c) {
  _himmel(c, 200, const Color(0xFF9FB2CC), const Color(0xFFF0D9BC));
  for (final (l, r, o) in const [(120.0, 164.0, 34.0), (250.0, 294.0, 20.0)]) {
    c.block(Rect.fromLTRB(l, o + 40, r, 212), const Color(0xFFC9BDA8), rund: 0);
    c.form(Path()..addPolygon([Offset(l - 8, o + 42), Offset(r + 8, o + 42), Offset((l + r) / 2, o - 16)], true), const Color(0xFF7A4A4A));
  }
  c.block(const Rect.fromLTRB(86, 104, 330, 214), const Color(0xFFD6CBB6), rund: 0, schatten: const Color(0xFFBDB09A));
  for (var i = 0; i < 9; i++) {
    c.kasten(Rect.fromLTWH(86 + i * 28.6, 94, 15, 12), const Color(0xFFD6CBB6));
  }
  for (var i = 0; i < 6; i++) {
    _fenster(c, Rect.fromLTWH(102 + i * 37, 126, 17, 30));
  }
  _fenster(c, const Rect.fromLTRB(264, 72, 280, 96), licht: true);
  c.schein(const Offset(272, 84), 36, const Color(0x99FFE79A));
  c.flaeche(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(188, 166, 226, 214), topLeft: const Radius.circular(20), topRight: const Radius.circular(20))), const Color(0xFF5A3F30));
  _grund(c, 210, const Color(0xFFB79A6A));
  _baum(c, const Offset(46, 236), 1.15, const Color(0xFFCE8A3C));
  _baum(c, const Offset(380, 214), 0.8, const Color(0xFFB9602E));
  for (var i = 0; i < 26; i++) {
    final x = (i * 67) % 400.0, y = 222 + (i * 37) % 54.0;
    c.um(Offset(x, y), i * 1.3, () => c.oval(const Rect.fromLTRB(-6, -3, 6, 3), i.isEven ? const Color(0xFFCE8A3C) : const Color(0xFF9A4A2A)));
  }
  // Das Tor, an dem er steht.
  for (final x in const [292.0, 366.0]) {
    c.block(Rect.fromLTRB(x - 9, 178, x + 9, 246), const Color(0xFFA89A84), rund: 2, licht: const Offset(-3, -2));
    c.ball(Offset(x, 172), 10, const Color(0xFFC9BDA8));
  }
}

void _sommerfest(Canvas c) {
  _himmel(c, 200, const Color(0xFF7F97BE), const Color(0xFFF2D9B8));
  c.block(const Rect.fromLTRB(96, 54, 304, 190), const Color(0xFFE3C9A2), rund: 0, schatten: const Color(0xFFC9AC82));
  _dach(c, 84, 316, 58, 34, const Color(0xFF8C5A48));
  for (var i = 0; i < 4; i++) {
    _fenster(c, Rect.fromLTWH(114 + i * 48, 78, 26, 40), licht: i != 1);
  }
  // Noten über der Tür.
  for (final (x, y) in const [(186.0, 140.0), (212.0, 134.0)]) {
    c.kreis(Offset(x, y), 6, const Color(0xFF2A2A33));
    c.strich(Offset(x + 5, y), Offset(x + 5, y - 20), 3, const Color(0xFF2A2A33));
  }
  _grund(c, 188, const Color(0xFFB8AE86));
  _girlande(c, const Offset(-10, 34), const Offset(210, 26), 42);
  _girlande(c, const Offset(210, 26), const Offset(410, 40), 46);
  for (final (x, y, g, a, b, d) in const [(70.0, 232.0, 1.0, Color(0xFFB0413E), Color(0xFF3F5A8C), 0.1), (330.0, 238.0, 1.08, Color(0xFF6E9A62), Color(0xFF5B3C78), -0.08), (176.0, 222.0, 0.86, Color(0xFFE5B24A), Color(0xFF35416E), 0.12)]) {
    _leutchen(c, Offset(x - 11, y), g, a, rock: true, dreh: d);
    _leutchen(c, Offset(x + 11, y), g, b, dreh: d);
    c.strich(Offset(x - 6, y - 40 * g), Offset(x + 30, y - 52 * g), 5, a);
  }
}

void _garten(Canvas c) {
  _himmel(c, 130);
  _grund(c, 116, const Color(0xFF9DB286));
  c.flaeche(Path()..addPolygon(const [Offset(280, 118), Offset(316, 118), Offset(400, 280), Offset(236, 280)], true), const Color(0xFFD9CDB4));
  c.block(const Rect.fromLTRB(24, 66, 148, 168), const Color(0xFFA97A52), rund: 0);
  for (var i = 0; i < 6; i++) {
    c.strich(Offset(44 + i * 20, 68), Offset(44 + i * 20, 168), 1.6, const Color(0xFF7D5638));
  }
  _dach(c, 12, 160, 72, 32, const Color(0xFF6E4A4A));
  _fenster(c, const Rect.fromLTRB(44, 90, 76, 120));
  c.kasten(const Rect.fromLTRB(96, 96, 130, 168), const Color(0xFF6E4A34), 2);
  for (var i = 0; i < 9; i++) {
    c.block(Rect.fromLTWH(160 + i * 13.5, 132, 9, 42), const Color(0xFFFDF8EC), rund: 3, licht: const Offset(-2, -2));
  }
  c.kasten(const Rect.fromLTRB(156, 146, 278, 152), const Color(0xFFFDF8EC));
  for (var i = 0; i < 30; i++) {
    final x = 10 + (i * 53) % 226.0, y = 186 + (i * 29) % 84.0, f = const [Color(0xFFD9483B), Color(0xFFFFE79A), Color(0xFFF7F0FA), Color(0xFFB07FC4)][i % 4];
    c.strich(Offset(x, y), Offset(x, y + 15), 2.4, const Color(0xFF52784A));
    c.ball(Offset(x, y), 7, f);
  }
  c.oval(const Rect.fromLTRB(150, 224, 262, 268), const Color(0xFF7FA6C4));
  maleDing(c, 4, const Offset(148, 252), 0.8);
}

void _schule(Canvas c) {
  _himmel(c, 160);
  c.block(const Rect.fromLTRB(140, 56, 378, 206), const Color(0xFFD9A88A), rund: 0, schatten: const Color(0xFFBF8E70));
  _dach(c, 126, 392, 60, 38, const Color(0xFF6A5A6E));
  c.block(const Rect.fromLTRB(238, 0, 276, 40), const Color(0xFFD9A88A), rund: 0);
  c.form(Path()..addPolygon(const [Offset(230, 4), Offset(284, 4), Offset(257, -24)], true), const Color(0xFF6A5A6E));
  c.flaeche(Path()..addOval(const Rect.fromLTRB(249, 12, 265, 30)), const Color(0xFFE5B24A));
  for (final x in const [158.0, 196.0, 294.0, 332.0]) {
    _fenster(c, Rect.fromLTWH(x, 80, 24, 34));
    _fenster(c, Rect.fromLTWH(x, 140, 24, 34));
  }
  c.flaeche(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(238, 146, 276, 206), topLeft: const Radius.circular(20), topRight: const Radius.circular(20))), const Color(0xFF6E4A34));
  _grund(c, 204, const Color(0xFFC4B591));
  for (final (x, f, r) in const [(214.0, Color(0xFFB0413E), true), (246.0, Color(0xFF3F5A8C), false), (278.0, Color(0xFF6E9A62), true), (312.0, Color(0xFFE5B24A), false)]) {
    _leutchen(c, Offset(x, 252), 0.86, f, rock: r);
  }
  _baum(c, const Offset(92, 240), 1.55);
}

void _faehre(Canvas c) {
  _himmel(c, 150, const Color(0xFFAFC6DE), const Color(0xFFF6DDB6));
  c.schein(const Offset(96, 112), 90, const Color(0xCCFFF0C0));
  c.kreis(const Offset(96, 116), 22, const Color(0xFFFFF6D8));
  c.verlauf(const Rect.fromLTRB(0, 132, 400, 280), const [Color(0xFF8FB2CC), Color(0xFF4F7898)]);
  for (var i = 0; i < 22; i++) {
    final x = (i * 71) % 260.0, y = 142 + (i * 31) % 130.0;
    c.strich(Offset(x, y), Offset(x + 26, y), 2.4, const Color(0x88FFFFFF));
  }
  c.form(Path()..addPolygon(const [Offset(30, 176), Offset(240, 176), Offset(222, 214), Offset(52, 214)], true), const Color(0xFFB0413E));
  c.kasten(const Rect.fromLTRB(26, 168, 244, 178), const Color(0xFFFDF8EC), 3);
  c.block(const Rect.fromLTRB(80, 124, 186, 170), const Color(0xFFFDF8EC), rund: 4);
  for (var i = 0; i < 4; i++) {
    c.kreis(Offset(98 + i * 24, 146), 8, const Color(0xFF54688C));
  }
  c.block(const Rect.fromLTRB(120, 92, 146, 126), const Color(0xFFE5B24A), rund: 3);
  c.kasten(const Rect.fromLTRB(118, 92, 148, 100), const Color(0xFF2A2A33));
  // Der Anleger und ein Koffer, der niemandem gehört.
  c.flaeche(Path()..addPolygon(const [Offset(256, 208), Offset(400, 200), Offset(400, 280), Offset(236, 280)], true), const Color(0xFFA97A52));
  for (var i = 0; i < 6; i++) {
    c.strich(Offset(262 + i * 26, 208 - i * 1.4), Offset(248 + i * 30, 280), 2, const Color(0xFF7D5638));
  }
  _laterne(c, const Offset(372, 214), 108, an: true);
  c.block(const Rect.fromLTRB(268, 224, 304, 250), const Color(0xFF7A4A2E), rund: 4, licht: const Offset(-3, -3));
  c.zug(Path()..addArc(const Rect.fromLTRB(278, 214, 294, 232), math.pi, math.pi), 4, const Color(0xFF5A3420));
}

void _markt(Canvas c) {
  _himmel(c, 190, const Color(0xFFC4D2E0), const Color(0xFFF6EEDC));
  c.block(const Rect.fromLTRB(30, 92, 130, 196), const Color(0xFFD9BE98), rund: 0);
  _dach(c, 20, 140, 96, 30, const Color(0xFF8C5A48));
  c.block(const Rect.fromLTRB(276, 84, 384, 196), const Color(0xFFCFB4A0), rund: 0);
  _dach(c, 266, 394, 88, 32, const Color(0xFF6A5A6E));
  for (final x in const [48.0, 88.0, 294.0, 338.0]) {
    _fenster(c, Rect.fromLTWH(x, 116, 24, 32));
  }
  c.block(const Rect.fromLTRB(146, 74, 260, 200), const Color(0xFFE3D2B0), rund: 0, schatten: const Color(0xFFC9B68E));
  c.block(const Rect.fromLTRB(174, 6, 232, 86), const Color(0xFFE3D2B0), rund: 0, schatten: const Color(0xFFC9B68E));
  c.form(Path()..addPolygon(const [Offset(166, 10), Offset(240, 10), Offset(203, -34)], true), const Color(0xFF8C5A48));
  // Die Uhr hat nur noch den kleinen Zeiger.
  c.kreis(const Offset(203, 42), 24, const Color(0xFF3A3340));
  c.kreis(const Offset(203, 42), 21, const Color(0xFFFDF8EC));
  for (var i = 0; i < 12; i++) {
    final w = i * math.pi / 6;
    c.kreis(const Offset(203, 42) + Offset(math.sin(w), -math.cos(w)) * 17, i % 3 == 0 ? 2.4 : 1.4, const Color(0xFF3A3340));
  }
  c.strich(const Offset(203, 42), const Offset(194, 50), 4.4, const Color(0xFF3A3340));
  for (var i = 0; i < 3; i++) {
    c.flaeche(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(156 + i * 34, 150, 182 + i * 34, 200), topLeft: const Radius.circular(13), topRight: const Radius.circular(13))), const Color(0xFF6E5A4A));
  }
  _pflaster(c, 196);
  // Morgensonne: Sein Schatten reicht bis zu dem, der das Bild macht.
  c.flaeche(Path()..addPolygon(const [Offset(208, 236), Offset(236, 236), Offset(150, 282), Offset(86, 282)], true), const Color(0x66302418));
}

void _hochzeit(Canvas c) {
  _himmel(c, 130);
  c.block(const Rect.fromLTRB(26, 34, 306, 190), const Color(0xFFF2D6DC), rund: 0, schatten: const Color(0xFFDDBBC4));
  _dach(c, 14, 318, 38, 32, const Color(0xFF8C6A7A));
  for (var i = 0; i < 9; i++) {
    c.flaeche(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTWH(38 + i * 28.6, 78, 28, 22), bottomLeft: const Radius.circular(13), bottomRight: const Radius.circular(13))), i.isEven ? const Color(0xFFD06A8C) : const Color(0xFFFDF8EC));
  }
  c.kasten(const Rect.fromLTRB(48, 106, 150, 168), const Color(0xFF54688C), 3);
  c.kasten(const Rect.fromLTRB(200, 106, 246, 190), const Color(0xFF6E4A34), 3);
  _pflaster(c, 188);
  for (final x in const [330.0, 396.0]) {
    c.block(Rect.fromLTRB(x - 6, 96, x + 6, 192), const Color(0xFFA89A84), rund: 2, licht: const Offset(-2, -2));
  }
  c.um(const Offset(112, 236), 0, gross: 1, () {
    // Die Torte, und oben das Loch.
    for (final (b, y) in const [(64.0, 0.0), (48.0, -26.0), (34.0, -50.0), (20.0, -70.0)]) {
      c.block(Rect.fromLTRB(-b / 2, y - 24, b / 2, y), const Color(0xFFFDF8EC), rund: 5, schatten: const Color(0xFFE6D6C6));
    }
    c.oval(const Rect.fromLTRB(-6, -97, 6, -91), const Color(0xFF3A3340));
  });
  _leutchen(c, const Offset(182, 250), 1.2, const Color(0xFFFFFFFF), rock: true, haar: const Color(0xFFE6E0F0));
  _leutchen(c, const Offset(212, 250), 1.24, const Color(0xFF26222F), haar: const Color(0xFFE0A33C));
  for (final (x, f, r) in const [(40.0, Color(0xFF6E9A62), true), (252.0, Color(0xFF5B3C78), false), (284.0, Color(0xFFE5B24A), true), (314.0, Color(0xFF3F5A8C), false)]) {
    _leutchen(c, Offset(x, 254), 1.02, f, rock: r);
  }
}

void _berg(Canvas c) {
  c.verlauf(const Rect.fromLTRB(0, 0, 400, 280), const [Color(0xFF1C2850), Color(0xFF5A6E9C)]);
  c.schein(const Offset(300, 62), 120, const Color(0x99FFF6D8));
  c.kreis(const Offset(300, 62), 34, const Color(0xFFFFF6D8));
  c.kreis(const Offset(290, 54), 6, const Color(0x22000000));
  c.kreis(const Offset(312, 74), 8, const Color(0x1E000000));
  for (var i = 0; i < 24; i++) {
    c.kreis(Offset((i * 83) % 400.0, (i * 47) % 120.0), i % 4 == 0 ? 2 : 1.2, const Color(0xFFE6EEF6));
  }
  c.form(
    Path()
      ..moveTo(-20, 290)
      ..quadraticBezierTo(90, 236, 168, 148)
      ..quadraticBezierTo(206, 112, 250, 146)
      ..quadraticBezierTo(330, 220, 430, 250)
      ..lineTo(430, 290)
      ..close(),
    const Color(0xFFDCE6F2),
    schatten: const Color(0xFFA9B8D2),
  );
  c.zug(
    Path()
      ..moveTo(60, 284)
      ..cubicTo(190, 262, 120, 214, 190, 190)
      ..quadraticBezierTo(224, 176, 208, 140),
    9,
    const Color(0xFF8C9BBC),
  );
  c.block(const Rect.fromLTRB(176, 96, 240, 144), const Color(0xFFCFC4B2), rund: 0, licht: const Offset(-5, -3));
  c.flaeche(Path()..addArc(const Rect.fromLTRB(172, 62, 244, 134), math.pi, math.pi), const Color(0xFF8C9BBC));
  c.kasten(const Rect.fromLTRB(202, 60, 214, 98), const Color(0xFF1C2850));
  c.um(const Offset(208, 80), -0.9, () => c.kasten(const Rect.fromLTRB(-4, -6, 34, 6), const Color(0xFFE5B24A), 2));
  _fenster(c, const Rect.fromLTRB(186, 108, 202, 124), licht: true);
}

void _egon(Canvas c) {
  _himmel(c, 170, const Color(0xFF8E9CBC), const Color(0xFFE6D8C4));
  c.block(const Rect.fromLTRB(140, 62, 340, 200), const Color(0xFF9AA0AE), rund: 0, schatten: const Color(0xFF7E8494));
  _dach(c, 126, 354, 66, 44, const Color(0xFF3A3340));
  _fenster(c, const Rect.fromLTRB(162, 88, 196, 124), licht: true);
  _fenster(c, const Rect.fromLTRB(284, 88, 318, 124));
  c.kasten(const Rect.fromLTRB(212, 100, 268, 200), const Color(0xFF5A3F30), 3);
  for (var i = 0; i < 10; i++) {
    c.kreis(Offset(222 + (i % 2) * 34, 110 + (i ~/ 2) * 17), 4.4, const Color(0xFFE5B24A));
  }
  _grund(c, 198, const Color(0xFFA9AC92));
  for (var i = 0; i < 15; i++) {
    if (i == 3 || i == 4) continue;
    c.block(Rect.fromLTWH(i * 28.0, 206, 10, 52), const Color(0xFF3A3340), rund: 4, licht: const Offset(-2, -2));
  }
  c.kasten(const Rect.fromLTRB(0, 220, 82, 226), const Color(0xFF3A3340));
  c.kasten(const Rect.fromLTRB(138, 220, 400, 226), const Color(0xFF3A3340));
  _laterne(c, const Offset(118, 250), 134, an: true);
}

/// Das zwölfte hat er selbst gemacht. Endlich dreht er sich um.
void _zuzweit(Canvas c) {
  _himmel(c, 280, const Color(0xFF7F97BE), const Color(0xFFF2D9B8));
  _girlande(c, const Offset(-10, 30), const Offset(200, 18), 40);
  _girlande(c, const Offset(200, 18), const Offset(410, 36), 44);
  for (final (x, f, r) in const [(292.0, Color(0xFFB0413E), true), (322.0, Color(0xFF3F5A8C), false), (364.0, Color(0xFF6E9A62), true)]) {
    _leutchen(c, Offset(x, 268), 1.5, f, rock: r);
  }
  const sie = (haut: Color(0xFFF3CBB0), haar: Color(0xFF7A4A2E), frisur: Haar.bob, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFFD06A8C), dame: true, monokel: false, brille: false, breit: 0.94);
  const er = (haut: Color(0xFFF2CDB0), haar: Color(0xFF6B4A32), frisur: Haar.scheitel, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFF2E3A5E), dame: false, monokel: false, brille: false, breit: 1.02);
  gast(c, sie, const Offset(72, 154), gross: 0.94, miene: Miene.froh, blick: 0.7, nick: 0.1);
  gast(c, er, const Offset(178, 138), gross: 1, miene: Miene.froh, blick: 0);
  c.zug(
    Path()
      ..moveTo(228, 232)
      ..quadraticBezierTo(330, 250, 412, 190),
    40,
    er.kleid,
  );
  // Die Pfeife hing an diesem Abend noch.
  c.zug(
    Path()
      ..moveTo(150, 196)
      ..quadraticBezierTo(176, 262, 204, 196),
    3,
    const Color(0xFFF7ECD0),
  );
  c.block(const Rect.fromLTRB(168, 226, 194, 238), const Color(0xFFE6EEF6), rund: 3, licht: const Offset(-2, -2));
}

