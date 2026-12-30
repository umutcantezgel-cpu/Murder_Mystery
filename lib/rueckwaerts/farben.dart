import 'dart:math' as math;
import 'dart:ui';

import '../butler/pinsel.dart';

export '../butler/pinsel.dart';

/// Die Farben der Nacht: alles blau, und nur wo jemand Licht macht, wird es warm.
abstract final class Nacht {
  static const tief = Color(0xFF0B1026), himmel = Color(0xFF131B40), wand = Color(0xFF1E2A5C), wandHell = Color(0xFF2B3A78), kante = Color(0xFF5B70BA);
  static const boden = Color(0xFF1A2148), diele = Color(0xFF232C5C), moebel = Color(0xFF34427F), moebelHell = Color(0xFF4A5BA3);
  static const mond = Color(0xFFF3EBC6), lampe = Color(0xFFFFD873), glut = Color(0xFFFF9D4A), rot = Color(0xFFEF6A5B), gruen = Color(0xFF86DBA8), blass = Color(0xFFC9D3F7), papier = Color(0xFFF7ECD0), tinte = Color(0xFF1A1430);
}

/// Ein Pfeil, wie man ihn jemandem zeigt: dick und eindeutig. Die Spitze zeigt bei [dreh] null nach rechts.
void pfeil(Canvas c, Offset m, double dreh, double gross, Color f) => c.um(m, dreh, gross: gross, () {
  c.flaeche(
    Path()
      ..moveTo(-26, -9)
      ..lineTo(4, -9)
      ..lineTo(4, -24)
      ..lineTo(32, 0)
      ..lineTo(4, 24)
      ..lineTo(4, 9)
      ..lineTo(-26, 9)
      ..close(),
    f,
  );
});

/// Eine Katze auf dem Boden, von oben und etwas von der Seite. [geht] schwingt mit dem Weg.
void katze(Canvas c, Offset m, {double gross = 1, bool links = false, double geht = 0, Color f = const Color(0xFF10142C), Color augen = Nacht.lampe, bool wach = true}) => c.um(m, 0, gross: gross, spiegel: links, () {
  c.boden(const Offset(0, 17), 62, 0.25, 0.35);
  final s = math.sin(geht) * 4;
  c.zug(
    Path()
      ..moveTo(-22, 4)
      ..cubicTo(-44, 2, -40, -26 + s, -52, -26 + s * 2),
    7,
    f,
  );
  for (final (x, o) in [(-16.0, s), (-8.0, -s), (10.0, s), (17.0, -s)]) {
    c.strich(Offset(x, 6), Offset(x + o, 17), 6, f);
  }
  c.oval(const Rect.fromLTRB(-27, -10, 22, 12), f);
  c.kreis(const Offset(25, -9), 13, f);
  c.flaeche(Path()..addPolygon(const [Offset(14, -14), Offset(15, -29), Offset(25, -20)], true), f);
  c.flaeche(Path()..addPolygon(const [Offset(26, -20), Offset(36, -28), Offset(36, -13)], true), f);
  if (wach) {
    c.oval(const Rect.fromLTRB(19, -13, 24, -5), augen);
    c.oval(const Rect.fromLTRB(29, -13, 34, -5), augen);
    c.oval(const Rect.fromLTRB(20.6, -13, 22.4, -5), Nacht.tinte);
    c.oval(const Rect.fromLTRB(30.6, -13, 32.4, -5), Nacht.tinte);
  } else {
    c.strich(const Offset(19, -8), const Offset(24, -8), 1.6, augen);
    c.strich(const Offset(29, -8), const Offset(34, -8), 1.6, augen);
  }
});

/// Möbel, an denen man sich im Dunkeln erkennt. Jedes füllt etwa 60 mal 60 um seine Mitte.
enum Moebel { klavier, standuhr, sessel, palme, truhe, ofen, stehlampe, regal }

void maleMoebel(Canvas c, Moebel was, Offset m, double gross, Color f) => c.um(m, 0, gross: gross, () {
  final d = Color.lerp(f, Nacht.tief, 0.42)!, h = Color.lerp(f, const Color(0xFFFFFFFF), 0.4)!;
  switch (was) {
    case Moebel.klavier:
      c.kasten(const Rect.fromLTRB(-28, -26, 28, 4), f, 3);
      c.kasten(const Rect.fromLTRB(-28, 4, 28, 12), h, 1);
      for (var i = 0; i < 7; i++) {
        c.kasten(Rect.fromLTWH(-25 + i * 7.6, 4, 3, 5), d);
      }
      c.kasten(const Rect.fromLTRB(-27, 12, -21, 28), d);
      c.kasten(const Rect.fromLTRB(21, 12, 27, 28), d);
      c.kasten(const Rect.fromLTRB(-10, -22, 10, -8), h, 1);
    case Moebel.standuhr:
      c.kasten(const Rect.fromLTRB(-14, -30, 14, 28), f, 4);
      c.kasten(const Rect.fromLTRB(-8, -4, 8, 22), d, 2);
      c.kreis(const Offset(0, -17), 10, h);
      c.strich(const Offset(0, -17), const Offset(0, -24), 2, d);
      c.strich(const Offset(0, -17), const Offset(5, -15), 2, d);
      c.strich(const Offset(0, -4), const Offset(0, 12), 1.6, h);
      c.kreis(const Offset(0, 14), 4, h);
    case Moebel.sessel:
      c.kasten(const Rect.fromLTRB(-20, -28, 20, 8), f, 12);
      c.kasten(const Rect.fromLTRB(-28, -6, -14, 22), h, 7);
      c.kasten(const Rect.fromLTRB(14, -6, 28, 22), h, 7);
      c.kasten(const Rect.fromLTRB(-15, 2, 15, 18), d, 4);
      c.kasten(const Rect.fromLTRB(-22, 21, -17, 28), d);
      c.kasten(const Rect.fromLTRB(17, 21, 22, 28), d);
    case Moebel.palme:
      for (final w in const [-1.2, -0.65, 0.0, 0.65, 1.2]) {
        c.um(const Offset(0, 4), w, () => c.flaeche(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(-9, -20, 0, -34)
            ..quadraticBezierTo(9, -20, 0, 0),
          w.abs() > 1 ? d : (w == 0 ? h : f),
        ));
      }
      c.flaeche(Path()..addPolygon(const [Offset(-13, 6), Offset(13, 6), Offset(9, 28), Offset(-9, 28)], true), h);
    case Moebel.truhe:
      c.kasten(const Rect.fromLTRB(-28, -2, 28, 24), f, 3);
      c.flaeche(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-28, -18, 28, -1), topLeft: const Radius.circular(16), topRight: const Radius.circular(16))), h);
      c.kasten(const Rect.fromLTRB(-18, -18, -13, 24), d);
      c.kasten(const Rect.fromLTRB(13, -18, 18, 24), d);
      c.kasten(const Rect.fromLTRB(-5, -5, 5, 7), d, 2);
    case Moebel.ofen:
      c.kasten(const Rect.fromLTRB(-20, -14, 20, 22), f, 4);
      c.kasten(const Rect.fromLTRB(4, -32, 12, -12), d);
      c.kasten(const Rect.fromLTRB(-13, -6, 13, 12), d, 3);
      for (final x in const [-7.0, 0.0, 7.0]) {
        c.strich(Offset(x, -2), Offset(x, 8), 2.4, Nacht.glut);
      }
      c.kasten(const Rect.fromLTRB(-18, 22, -12, 28), d);
      c.kasten(const Rect.fromLTRB(12, 22, 18, 28), d);
    case Moebel.stehlampe:
      c.strich(const Offset(0, -12), const Offset(0, 24), 3.4, h);
      c.oval(const Rect.fromLTRB(-14, 22, 14, 29), d);
      c.flaeche(Path()..addPolygon(const [Offset(-12, -30), Offset(12, -30), Offset(23, -8), Offset(-23, -8)], true), f);
      c.kasten(const Rect.fromLTRB(-23, -10, 23, -6), h, 2);
    case Moebel.regal:
      c.kasten(const Rect.fromLTRB(-24, -30, 24, 28), d, 3);
      for (final (i, y) in const [-28.0, -9.0, 10.0].indexed) {
        for (var k = 0; k < 6; k++) {
          final hoch = 12.0 + (k * 5 + i * 3) % 5;
          c.kasten(Rect.fromLTWH(-20 + k * 6.8, y + 17 - hoch, 5.4, hoch), (k + i).isEven ? f : h, 1);
        }
      }
  }
});

/// Dinge, die auf einem Bord stehen: vorn sichtbar, unten bei null, rund 60 hoch.
enum Zierrat { vase, krug, uhr, figur, dose, leuchter }

enum Muster { glatt, streifen, punkte }

const _bunt = [Color(0xFFE0695A), Color(0xFF5B9BD0), Color(0xFFE5B24A), Color(0xFF6FB98A), Color(0xFFB07FC4), Color(0xFFE28BA6)];

/// [grau] malt es wie auf einem alten Foto.
void maleZierrat(Canvas c, Zierrat was, Muster muster, Offset unten, double gross, {bool grau = false}) => c.um(unten, 0, gross: gross, () {
  final f = grau ? const Color(0xFF8E8272) : _bunt[was.index], h = Color.lerp(f, const Color(0xFFFFF7E2), grau ? 0.62 : 0.72)!, d = Color.lerp(f, Nacht.tinte, 0.35)!;
  void gemustert(Path p) {
    c.form(p, f, schatten: d, licht: const Offset(-4, -2));
    if (muster == Muster.glatt) return;
    c.save();
    c.clipPath(p);
    if (muster == Muster.streifen) {
      for (var y = -64.0; y < 0; y += 11) {
        c.kasten(Rect.fromLTRB(-40, y, 40, y + 5), h);
      }
    } else {
      for (var i = 0; i < 40; i++) {
        final y = -6.0 - (i ~/ 5) * 9.5, x = -22.0 + (i % 5) * 11 + ((i ~/ 5).isOdd ? 5.5 : 0);
        c.kreis(Offset(x, y), 2.7, h);
      }
    }
    c.restore();
  }

  c.boden(const Offset(0, 0), 44, 0.18, 0.35);
  switch (was) {
    case Zierrat.vase:
      gemustert(
        Path()
          ..moveTo(-9, -60)
          ..lineTo(9, -60)
          ..cubicTo(4, -46, 22, -36, 19, -20)
          ..quadraticBezierTo(17, -6, 10, 0)
          ..lineTo(-10, 0)
          ..quadraticBezierTo(-17, -6, -19, -20)
          ..cubicTo(-22, -36, -4, -46, -9, -60)
          ..close(),
      );
      c.oval(const Rect.fromLTRB(-10, -63, 10, -57), d);
    case Zierrat.krug:
      c.zug(Path()..addOval(const Rect.fromLTRB(8, -42, 30, -14)), 5, d);
      gemustert(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-18, -50, 17, 0), topLeft: const Radius.circular(5), topRight: const Radius.circular(5), bottomLeft: const Radius.circular(15), bottomRight: const Radius.circular(15))));
      c.flaeche(Path()..addPolygon(const [Offset(-18, -50), Offset(-27, -52), Offset(-17, -39)], true), f);
      c.oval(const Rect.fromLTRB(-18, -54, 17, -46), d);
    case Zierrat.uhr:
      gemustert(
        Path()
          ..moveTo(-24, 0)
          ..lineTo(-24, -10)
          ..cubicTo(-16, -14, -20, -54, 0, -56)
          ..cubicTo(20, -54, 16, -14, 24, -10)
          ..lineTo(24, 0)
          ..close(),
      );
      c.kreis(const Offset(0, -32), 12.5, d);
      c.kreis(const Offset(0, -32), 10.5, const Color(0xFFFDF6E3));
      c.strich(const Offset(0, -32), const Offset(0, -39), 2, Nacht.tinte);
      c.strich(const Offset(0, -32), const Offset(5, -30), 2, Nacht.tinte);
    case Zierrat.figur:
      // Eine sitzende Katze aus Porzellan.
      gemustert(
        Path()
          ..moveTo(-15, 0)
          ..cubicTo(-22, -20, -12, -32, -9, -36)
          ..lineTo(-12, -58)
          ..lineTo(-4, -51)
          ..lineTo(4, -51)
          ..lineTo(12, -58)
          ..lineTo(9, -36)
          ..cubicTo(12, -32, 22, -20, 15, 0)
          ..close(),
      );
      c.kreis(const Offset(-4, -43), 1.8, Nacht.tinte);
      c.kreis(const Offset(4, -43), 1.8, Nacht.tinte);
      c.strich(const Offset(-2, -38), const Offset(2, -38), 1.4, Nacht.tinte);
    case Zierrat.dose:
      gemustert(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-20, -34, 20, 0), const Radius.circular(6))));
      c.kasten(const Rect.fromLTRB(-22, -41, 22, -32), d, 4);
      c.kreis(const Offset(0, -45), 5, d);
    case Zierrat.leuchter:
      gemustert(
        Path()
          ..moveTo(-17, 0)
          ..lineTo(17, 0)
          ..quadraticBezierTo(15, -8, 5, -10)
          ..lineTo(8, -34)
          ..lineTo(-8, -34)
          ..lineTo(-5, -10)
          ..quadraticBezierTo(-15, -8, -17, 0)
          ..close(),
      );
      c.kasten(const Rect.fromLTRB(-13, -38, 13, -33), d, 2);
      c.kasten(const Rect.fromLTRB(-5, -56, 5, -38), grau ? const Color(0xFFE8DFCC) : const Color(0xFFFFF3D2), 2);
      c.strich(const Offset(0, -56), const Offset(0, -60), 1.6, Nacht.tinte);
  }
});

/// Ein Fenster in der Nacht, mit Mond darin.
void nachtfenster(Canvas c, Rect r, {double hell = 0}) {
  c.kasten(r.inflate(9), Nacht.moebel, 5);
  c.verlauf(r, [Color.lerp(const Color(0xFF223066), Nacht.lampe, hell)!, Color.lerp(const Color(0xFF3B4F97), const Color(0xFFFFF1C0), hell)!]);
  if (hell < 0.5) {
    c.save();
    c.clipRect(r);
    c.kreis(r.topLeft + Offset(r.width * 0.7, r.height * 0.3), r.width * 0.15, Nacht.mond);
    c.kreis(r.topLeft + Offset(r.width * 0.64, r.height * 0.27), r.width * 0.13, const Color(0xFF2A3A76));
    for (final (x, y) in const [(0.2, 0.25), (0.34, 0.62), (0.16, 0.78), (0.8, 0.7)]) {
      c.kreis(r.topLeft + Offset(r.width * x, r.height * y), 1.6, Nacht.blass);
    }
    c.restore();
  }
  c.strich(r.topCenter, r.bottomCenter, 5, Nacht.moebel);
  c.strich(r.centerLeft, r.centerRight, 5, Nacht.moebel);
}

/// Wand mit Streifentapete, darunter Dielen. [kante] ist die Höhe des Bodens.
void zimmer(Canvas c, Rect ganz, double kante, {Color wand = Nacht.wand}) {
  c.verlauf(Rect.fromLTRB(ganz.left, ganz.top, ganz.right, kante), [Color.lerp(wand, Nacht.tief, 0.45)!, wand]);
  final streif = Color.lerp(wand, Nacht.wandHell, 0.42)!;
  for (var x = (ganz.left / 40).floor() * 40.0; x < ganz.right; x += 40) {
    c.kasten(Rect.fromLTRB(x, ganz.top, x + 15, kante), streif.withValues(alpha: 0.5));
  }
  c.verlauf(Rect.fromLTRB(ganz.left, kante, ganz.right, ganz.bottom), [Nacht.diele, Nacht.tief]);
  c.kasten(Rect.fromLTRB(ganz.left, kante - 13, ganz.right, kante), Nacht.moebel);
  c.kasten(Rect.fromLTRB(ganz.left, kante - 13, ganz.right, kante - 10), Nacht.moebelHell);
  for (var i = 0; i < 40; i++) {
    final x = 200 + (i - 20) * 46.0;
    c.strich(Offset(x, kante), Offset(200 + (x - 200) * 1.9, kante + 190), 1.6, Nacht.tief);
  }
}

/// Ein beschriebener Zettel mit Schatten.
void zettel(Canvas c, Rect r, {double dreh = 0, Color f = Nacht.papier}) => c.um(r.center, dreh, () {
  final q = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
  c.kasten(q.shift(const Offset(3, 5)), const Color(0x55000000), 5);
  c.kasten(q, f, 5);
});

/// Ein Rahmen für das, was mit den Pfeiltasten gewählt ist.
void wahlrahmen(Canvas c, Rect r, [double rund = 10]) => c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(rund)), stift(Nacht.lampe, 5));

/// Ein Fadenkreuz für Tasten und Controller.
void visier(Canvas c, Offset m, double r) {
  c.drawCircle(m, r, stift(Nacht.tinte, 5));
  c.drawCircle(m, r, stift(Nacht.lampe, 2.6));
  for (final (x, y) in const [(1.0, 0.0), (-1.0, 0.0), (0.0, 1.0), (0.0, -1.0)]) {
    c.strich(m + Offset(x * (r - 5), y * (r - 5)), m + Offset(x * (r + 6), y * (r + 6)), 2.6, Nacht.lampe);
  }
}
