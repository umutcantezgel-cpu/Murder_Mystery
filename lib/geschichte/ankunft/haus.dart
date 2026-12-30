import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';
import 'pinsel.dart';

/// Das Haus der Detektei von innen und die Stadt davor, für alle Kapitel, die dort anfangen. Maße wie überall: Ein Mensch
/// ist 26 hoch, der Boden liegt bei null.
abstract final class Haus {
  static const holz = Color(0xFF6A4634), holzTief = Color(0xFF3C2720), creme = Color(0xFFF1E6D2), messing = Color(0xFFD7AE5C);

  /// So weit reichen Wände und Böden über die Seite hinaus, damit das Bild beim Heranrücken nirgends aufhört.
  static const rand = 60.0;

  /// Das Büro: gestreifte Tapete, Täfelung, Dielen. [hell] 0 (Nacht) bis 1 (Tag).
  static void buero(Canvas c, Buehne b, double m, {double hell = 1}) {
    final wand = mische(const Color(0xFF3B3348), const Color(0xFF8C7A86), hell), streif = mische(const Color(0xFF41394F), const Color(0xFF97848F), hell);
    c.drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), Paint()..color = wand);
    for (var x = m % 9 - 9 - rand; x < b.breit + rand; x += 9) {
      c.drawRect(Rect.fromLTRB(x, -b.hoch - 1, x + 4.5, 0), Paint()..color = streif);
    }
    final t1 = mische(const Color(0xFF4F352E), const Color(0xFF8A5C46), hell), t2 = mische(const Color(0xFF3A2621), const Color(0xFF6D4636), hell);
    c.drawRect(Rect.fromLTRB(-rand, -13, b.breit + rand, 1), Paint()..color = t1);
    c.drawRect(Rect.fromLTRB(-rand, -13.6, b.breit + rand, -12.6), Paint()..color = mische(t1, Colors.white, 0.12));
    for (var x = m % 11 - 11 - rand; x < b.breit + rand; x += 11) {
      c.drawRect(Rect.fromLTRB(x + 1, -11, x + 10, -1.6), strich(t2, 0.5));
    }
    dielen(c, b, hell: hell);
  }

  static void dielen(Canvas c, Buehne b, {double hell = 1}) {
    verlauf(c, Rect.fromLTRB(-rand, 0, b.breit + rand, b.tief + 1), [mische(holz, const Color(0xFFB07C56), hell), mische(holzTief, const Color(0xFF6E4833), hell), const Color(0xFF1B1210)], const [0, 0.35, 1]);
    c.drawRect(Rect.fromLTRB(-rand, -0.4, b.breit + rand, 0.5), Paint()..color = const Color(0x40000000));
  }

  /// Ein Sprossenfenster. [draussen] malt, was man sieht, schon auf die Scheibe geschnitten.
  static void fenster(Canvas c, Rect r, void Function(Canvas c, Rect r) draussen) {
    c
      ..drawRect(r.inflate(1.6), Paint()..color = const Color(0xFFEDE3CC))
      ..save()
      ..clipRect(r);
    draussen(c, r);
    c
      ..restore()
      ..drawRect(Rect.fromLTRB(r.center.dx - 0.5, r.top, r.center.dx + 0.5, r.bottom), Paint()..color = const Color(0xFFEDE3CC))
      ..drawRect(Rect.fromLTRB(r.left, r.center.dy - 2, r.right, r.center.dy - 1), Paint()..color = const Color(0xFFEDE3CC))
      ..drawRect(Rect.fromLTRB(r.left - 3, r.bottom + 1, r.right + 3, r.bottom + 2.6), Paint()..color = const Color(0xFFEDE3CC));
  }

  /// Dächer gegenüber. [nacht] zündet die Fenster an, [weiss] legt Schnee darauf.
  static void daecher(Canvas c, Rect r, {double nacht = 0, bool weiss = false, double zeit = 0}) {
    verlauf(c, r, [mische(const Color(0xFF9CB6CC), const Color(0xFF1B2544), nacht), mische(const Color(0xFFDCE4E6), const Color(0xFF40507E), nacht)]);
    for (var i = 0; i < 8; i++) {
      final x = r.left - 2 + i * 6.0, h = 8 + 8 * wuerfel(i + 3), dach = weiss ? const Color(0xFFDFE8F2) : const Color(0xFF9A5444);
      c
        ..drawRect(Rect.fromLTRB(x, r.bottom - h, x + 5.6, r.bottom), Paint()..color = mische(const Color(0xFFB9A58E), const Color(0xFF232C4C), nacht))
        ..drawPath(Path()..moveTo(x - 0.6, r.bottom - h)..lineTo(x + 2.8, r.bottom - h - 3.4)..lineTo(x + 6.2, r.bottom - h)..close(), Paint()..color = mische(dach, const Color(0xFF4A5478), weiss ? nacht * 0.25 : nacht * 0.7));
      if (i.isEven) c.drawRect(Rect.fromLTRB(x + 2, r.bottom - h + 2.4, x + 3.8, r.bottom - h + 5), Paint()..color = mische(const Color(0xFF6E7E8E), const Color(0xFFFFD98A), nacht));
    }
    if (weiss) flocken(c, r, zeit);
  }

  static void flocken(Canvas c, Rect r, double zeit, {int zahl = 40}) {
    for (var i = 0; i < zahl; i++) {
      final y = r.top + (wuerfel(i) * (r.height + 6) + zeit * (2.6 + 2 * wuerfel(i + 9))) % (r.height + 4), x = r.left + (wuerfel(i + 70) * r.width + math.sin(zeit * 0.8 + i) * 1.4) % r.width;
      c.drawCircle(Offset(x, y), 0.25 + 0.3 * wuerfel(i + 5), Paint()..color = const Color(0xE6FFFFFF));
    }
  }

  /// Ein Schreibtisch mit der Platte bei -11.4, von [l] bis [r].
  static void tisch(Canvas c, double l, double r, {double unten = 1.6, Color farbe = const Color(0xFF9A6540)}) {
    final tief = mische(farbe, Colors.black, 0.24);
    c
      ..drawRect(Rect.fromLTRB(l, -11.4, r, -9.8), Paint()..color = farbe)
      ..drawRect(Rect.fromLTRB(l + 2, -9.8, l + 11, unten), Paint()..color = tief)
      ..drawRect(Rect.fromLTRB(r - 11, -9.8, r - 2, unten), Paint()..color = tief);
    for (final x in [l + 2, r - 11]) {
      for (final y in const [-8.6, -4.6]) {
        c
          ..drawRect(Rect.fromLTWH(x + 1, y, 7, 3), strich(mische(tief, Colors.black, 0.3), 0.3))
          ..drawCircle(Offset(x + 4.5, y + 1.5), 0.4, Paint()..color = messing);
      }
    }
  }

  /// Ein Stuhl, auf dem man bei [x] sitzt (Sitzfläche für [Mensch.sitze]), mit der Lehne im Rücken.
  static void stuhl(Canvas c, double x, {bool links = false, double boden = 0.8}) {
    const f = Color(0xFF5A3A2C);
    c
      ..save()
      ..translate(x, boden)
      ..scale(links ? -1 : 1, 1)
      ..drawRRect(RRect.fromLTRBR(-6, -20, -4.4, 0, const Radius.circular(0.6)), Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(-6, -7, 6, -5.4, const Radius.circular(0.6)), Paint()..color = f)
      ..drawRect(const Rect.fromLTRB(4, -5.6, 5.4, 0), Paint()..color = f)
      ..restore();
  }

  /// Ein schlichter Tisch auf vier Beinen, unter dem man die Knie sieht. Die Platte liegt bei -11.6.
  static void tischchen(Canvas c, double l, double r) => c
    ..drawRect(Rect.fromLTRB(l, -11.6, r, -10), Paint()..color = const Color(0xFF9A6540))
    ..drawRect(Rect.fromLTRB(l + 1.4, -10, l + 3, 1.4), Paint()..color = const Color(0xFF6E4833))
    ..drawRect(Rect.fromLTRB(r - 3, -10, r - 1.4, 1.4), Paint()..color = const Color(0xFF6E4833));

  /// Eine Lampe am Kabel mit ihrem Lichtkegel bis auf den Boden.
  static void lampe(Canvas c, Buehne b, double x, double y, {double an = 1, Color schirm = const Color(0xFF2F6A5A)}) {
    c.drawLine(Offset(x, -b.hoch - 1), Offset(x, y), strich(const Color(0xFF17131A), 0.4));
    if (an > 0.01) {
      final k = Path()
        ..moveTo(x - 3, y + 5)
        ..lineTo(x + 3, y + 5)
        ..lineTo(x + 26, 2)
        ..lineTo(x - 26, 2)
        ..close();
      c.drawPath(k, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0x66FFE2A0).withValues(alpha: 0.4 * an), const Color(0x0AFFE2A0).withValues(alpha: 0.03 * an)]).createShader(Rect.fromLTRB(x - 26, y, x + 26, 2)));
    }
    c.drawPath(Path()..moveTo(x - 6.4, y + 5)..quadraticBezierTo(x, y - 5, x + 6.4, y + 5)..close(), Paint()..color = schirm);
  }

  /// Das Treppenhaus: unten Kacheln, oben Putz, rechts geht es hinauf. [stufe] ist der Anfang der Treppe.
  static void treppenhaus(Canvas c, Buehne b, double stufe, {double hell = 1}) {
    final putz = mische(const Color(0xFF3A3444), const Color(0xFFE3D5B8), hell), kachel = mische(const Color(0xFF223038), const Color(0xFF5F9A8E), hell), fuge = mische(const Color(0xFF1A242C), const Color(0xFF4C8278), hell);
    verlauf(c, Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), [mische(putz, Colors.black, 0.12), putz]);
    c.drawRect(Rect.fromLTRB(-rand, -17, b.breit + rand, 1), Paint()..color = kachel);
    for (var y = -17.0; y < 0; y += 4.25) {
      c.drawLine(Offset(-rand, y), Offset(b.breit + rand, y), strich(fuge, 0.3));
      for (var x = (y ~/ 4.25).isEven ? -rand : 3.0 - rand; x < b.breit + rand; x += 6) {
        c.drawLine(Offset(x, y), Offset(x, y + 4.25), strich(fuge, 0.3));
      }
    }
    c.drawRect(Rect.fromLTRB(-rand, -18, b.breit + rand, -16.8), Paint()..color = mische(const Color(0xFF2A2A34), const Color(0xFF2F5A54), hell));
    // Schwarzweiße Fliesen.
    verlauf(c, Rect.fromLTRB(-rand, 0, b.breit + rand, b.tief + 1), [mische(const Color(0xFF3A3640), const Color(0xFFD9CFBA), hell), mische(const Color(0xFF1B1820), const Color(0xFF8A8070), hell), const Color(0xFF14110F)], const [0, 0.35, 1]);
    for (var x = -rand; x < b.breit + rand; x += 8) {
      c.drawPath(Path()..moveTo(x, 0)..lineTo(x + 4, 0)..lineTo(x + 6, 5)..lineTo(x + 1, 5)..close(), Paint()..color = const Color(0x4D201A1E));
    }
    treppe(c, stufe, b, hell: hell);
  }

  /// Stufen nach rechts oben, je fünf breit und drei hoch, mit Geländer.
  static void treppe(Canvas c, double x, Buehne b, {double hell = 1}) {
    final stein = mische(const Color(0xFF4A4450), const Color(0xFFCFC2A8), hell), kante = mische(const Color(0xFF2B2732), const Color(0xFFA6977E), hell), n = ((b.breit + rand - x) / 5).ceil() + 1;
    if (n <= 0) return;
    final p = Path()..moveTo(x, 1);
    for (var i = 0; i < n; i++) {
      p
        ..lineTo(x + i * 5, -3.0 * (i + 1))
        ..lineTo(x + (i + 1) * 5, -3.0 * (i + 1));
    }
    p
      ..lineTo(x + n * 5, 1)
      ..close();
    c.drawPath(p, Paint()..color = stein);
    for (var i = 0; i < n; i++) {
      c.drawRect(Rect.fromLTRB(x + i * 5 - 0.5, -3.0 * (i + 1) - 0.1, x + (i + 1) * 5, -3.0 * (i + 1) + 0.7), Paint()..color = kante);
    }
    gelaender(c, x, n);
  }

  static void gelaender(Canvas c, double x, int n) {
    final eisen = strich(const Color(0xFF2B2430), 0.5);
    for (var i = 0; i < n; i++) {
      final o = Offset(x + i * 5 + 2.5, -3.0 * (i + 1));
      c.drawLine(o, o + const Offset(0, -10.4), eisen);
      if (i.isEven) c.drawCircle(o + const Offset(0, -5.4), 1, eisen);
    }
    c
      ..drawLine(Offset(x + 2.5, -13.4), Offset(x + n * 5 + 2.5, -3.0 * (n + 1) - 10.4), strich(const Color(0xFF7A3B2A), 1.5))
      ..drawCircle(Offset(x + 2.2, -13.9), 1.4, Paint()..color = messing);
  }

  /// Die Büste von Vale auf dem Treppenabsatz: Hut, hoher Kragen, beerenroter Schal, und eine blank geriebene Nase.
  /// Sie ist Kummer gewöhnt. [wackelt] im Bogenmaß.
  static void bueste(Canvas c, Offset o, {double wackelt = 0, double hell = 1, bool rechts = false}) {
    final gips = mische(const Color(0xFF6A6672), const Color(0xFFF3EDE0), hell), schatten = mische(const Color(0xFF45414C), const Color(0xFFCFC5B2), hell), schal = mische(const Color(0xFF3E1A2C), const Color(0xFFA32A4C), hell);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(-3.6, -13, 3.6, 0.4), Paint()..color = mische(const Color(0xFF2A3A40), const Color(0xFF6E8F88), hell))
      ..drawRect(const Rect.fromLTRB(-4.4, -14, 4.4, -12.6), Paint()..color = mische(const Color(0xFF35474E), const Color(0xFF86A69E), hell))
      ..drawRect(const Rect.fromLTRB(-4.4, -0.8, 4.4, 0.6), Paint()..color = mische(const Color(0xFF35474E), const Color(0xFF86A69E), hell))
      ..translate(0, -14)
      ..scale(rechts ? -1 : 1, 1)
      ..rotate(rechts ? -wackelt : wackelt)
      ..drawPath(Path()..moveTo(-3.8, 0)..quadraticBezierTo(-4, -3.2, -1.4, -4)..lineTo(1.4, -4)..quadraticBezierTo(4, -3.2, 3.8, 0)..close(), Paint()..color = gips)
      ..drawOval(const Rect.fromLTRB(-2.4, -10.6, 2.4, -4.2), Paint()..color = gips)
      ..drawPath(Path()..moveTo(-2.2, -8)..lineTo(-3.5, -6.5)..lineTo(-2, -6)..close(), Paint()..color = mische(gips, messing, 0.45))
      ..drawPath(Path()..moveTo(0.4, -8.8)..quadraticBezierTo(2.9, -8.6, 2.6, -4.6)..lineTo(1, -4.6)..quadraticBezierTo(1.4, -7, 0.4, -8.8)..close(), Paint()..color = schatten)
      ..drawLine(const Offset(-1.7, -7.7), const Offset(-0.8, -7.7), strich(schatten, 0.35))
      ..drawLine(const Offset(-2, -5.5), const Offset(-1.1, -5.4), strich(schatten, 0.3))
      ..drawPath(Path()..moveTo(-2.6, -5)..lineTo(-2, -2.6)..lineTo(2.4, -2.6)..lineTo(3, -5.6)..quadraticBezierTo(0.4, -3.4, -2.6, -5)..close(), Paint()..color = mische(gips, schatten, 0.4))
      ..drawPath(Path()..moveTo(-3, -4.2)..quadraticBezierTo(0, -2.4, 3.1, -4.4)..lineTo(3.3, -2.4)..quadraticBezierTo(0, -0.8, -3, -2.4)..close(), Paint()..color = schal)
      ..drawPath(Path()..moveTo(1, -2.4)..lineTo(3, -2.6)..lineTo(3.4, 1.6)..lineTo(1.6, 1.8)..close(), Paint()..color = mische(schal, Colors.black, 0.14))
      ..drawPath(Path()..moveTo(-4.4, -9)..quadraticBezierTo(0, -10.2, 4.2, -9)..lineTo(4.2, -8.5)..quadraticBezierTo(0, -9.4, -4.4, -8.5)..close(), Paint()..color = schatten)
      ..drawPath(Path()..moveTo(-2.5, -9.2)..lineTo(-2.2, -12)..quadraticBezierTo(-1, -12.9, 0, -12.2)..quadraticBezierTo(1.2, -12.9, 2.2, -12)..lineTo(2.5, -9.2)..quadraticBezierTo(0, -10, -2.5, -9.2)..close(), Paint()..color = gips)
      ..restore();
  }

  /// Eine Tür mit Milchglas und dem Schild der Detektei. [auf] 0 bis 1 schwingt sie nach innen, [licht] brennt dahinter.
  static void tuer(Canvas c, Offset o, {double auf = 0, double licht = 0, String? schild}) {
    final r = Rect.fromLTRB(o.dx - 8, o.dy - 34, o.dx + 8, o.dy), hell = mische(const Color(0xFF8FA09E), const Color(0xFFFFDE94), licht);
    c
      ..drawRect(r.inflate(1.6), Paint()..color = const Color(0xFF4A2F24))
      ..drawRect(r, Paint()..color = mische(const Color(0xFF241A1C), const Color(0xFFF0B860), licht));
    if (licht > 0) schein(c, r.center, 22, const Color(0xFFFFD98A), 0.35 * licht);
    final b = r.width * (1 - 0.82 * auf);
    c
      ..save()
      ..translate(r.left, r.top)
      ..scale(b / r.width, 1)
      ..drawRect(Rect.fromLTWH(0, 0, r.width, r.height), Paint()..color = const Color(0xFF7A4632))
      ..drawRect(const Rect.fromLTWH(2.4, 2.6, 11.2, 17), Paint()..color = hell)
      ..drawRect(const Rect.fromLTWH(2.4, 2.6, 11.2, 17), strich(const Color(0xFF54301F), 0.6))
      ..drawRect(const Rect.fromLTWH(2.4, 22.4, 11.2, 8.6), strich(const Color(0xFF54301F), 0.6))
      ..drawCircle(const Offset(14.2, 20.6), 0.9, Paint()..color = messing);
    if (schild != null) schreibe(c, schild, const Offset(8, 10.6), gross: 2.3, farbe: const Color(0xFF3A2620), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.1), breite: 10.6);
    c.restore();
  }

  /// Eine Tasse mit Henkel, steht mit dem Boden in [o].
  static void tasse(Canvas c, Offset o, Color f, {String? nummer, bool gespiegelt = false, double g = 1, double dampf = 0, double zeit = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawArc(const Rect.fromLTRB(0.9, -2.7, 3, -0.7), -math.pi / 2, math.pi, false, strich(f, 0.5))
      ..drawRRect(RRect.fromLTRBAndCorners(-1.6, -3.4, 1.6, 0, bottomLeft: const Radius.circular(0.9), bottomRight: const Radius.circular(0.9)), Paint()..color = f)
      ..drawRect(const Rect.fromLTRB(-1.6, -3.4, 1.6, -3), Paint()..color = mische(f, Colors.black, 0.35));
    if (nummer != null) {
      // Schaut die Figur nach links, ist alles gespiegelt, nur die Zahl nicht.
      c
        ..save()
        ..scale(gespiegelt ? -1 : 1, 1);
      schreibe(c, nummer, const Offset(0, -1.6), gross: 1.7, farbe: const Color(0xFFFFFFFF), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
      c.restore();
    }
    if (dampf > 0) {
      for (var i = 0; i < 2; i++) {
        final x = -0.5 + i * 1.0;
        c.drawPath(Path()..moveTo(x, -3.8)..cubicTo(x + 0.8 * math.sin(zeit * 1.6 + i), -5.2, x - 0.8 * math.sin(zeit * 1.3 + i), -6.4, x + 0.5 * math.sin(zeit + i), -7.8), strich(Colors.white.withValues(alpha: 0.4 * dampf), 0.35));
      }
    }
    c.restore();
  }

  /// Das Radio mit dem grünen Auge, steht mit dem Boden in [o]. [sender] 0 bis 1 schiebt den Zeiger, [auge] 0 bis 1 macht
  /// es wach.
  static void radio(Canvas c, Offset o, {double sender = 0.5, double auge = 1, double an = 1, double g = 1}) {
    const h = Color(0xFF8A5230);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRRect(RRect.fromLTRBAndCorners(-9, -11, 9, 0, topLeft: const Radius.circular(2.6), topRight: const Radius.circular(2.6), bottomLeft: const Radius.circular(0.6), bottomRight: const Radius.circular(0.6)), Paint()..color = h)
      ..drawRRect(RRect.fromLTRBR(-8, -10, 8, -4.4, const Radius.circular(1.6)), Paint()..color = const Color(0xFFC9A66E));
    for (var x = -7.0; x < 7.6; x += 1.4) {
      c.drawLine(Offset(x, -9.6), Offset(x, -4.8), strich(const Color(0xFFA9854F), 0.28));
    }
    c.drawRRect(RRect.fromLTRBR(-5.4, -3.8, 5.4, -1, const Radius.circular(0.4)), Paint()..color = mische(const Color(0xFF3A2C22), const Color(0xFFFFE3A0), an));
    for (var i = 0; i < 13; i++) {
      c.drawLine(Offset(-4.8 + i * 0.8, -3.4), Offset(-4.8 + i * 0.8, i.isEven ? -2.4 : -2.9), strich(const Color(0xFF6A4A2A), 0.16));
    }
    final x = -4.8 + 9.6 * sender;
    c
      ..drawLine(Offset(x, -3.7), Offset(x, -1.1), strich(const Color(0xFFC03A2A), 0.32))
      ..drawCircle(const Offset(-7.1, -2.4), 1.2, Paint()..color = const Color(0xFFE9DCC2))
      ..drawCircle(const Offset(7.1, -2.4), 1.2, Paint()..color = const Color(0xFFE9DCC2))
      ..drawLine(const Offset(7.1, -2.4), Offset(7.1 + math.sin(sender * 9), -2.4 - math.cos(sender * 9)), strich(const Color(0xFF8A6A48), 0.35));
    // Das Auge: je besser der Empfang, desto schmaler der dunkle Fächer.
    const mitte = Offset(0, -7.2);
    if (an * auge > 0.02) schein(c, mitte, 6, const Color(0xFF5BE08A), 0.5 * auge * an);
    c.drawCircle(mitte, 1.7, Paint()..color = const Color(0xFF14241C));
    final auf = 2.4 * (1 - auge) + 0.25;
    if (an > 0.02) c.drawArc(Rect.fromCircle(center: mitte, radius: 1.45), math.pi / 2 + auf / 2, 2 * math.pi - auf, true, Paint()..color = mische(const Color(0xFF14241C), const Color(0xFF6BF09A), an));
    c
      ..drawCircle(mitte, 0.5, Paint()..color = const Color(0xFF14241C))
      ..restore();
  }

  /// Der lange Tisch in der Teeküche mit seinem Tischtuch bis zum Boden. Wer dahinter sitzt, wird vorher gemalt, etwa
  /// drei tiefer als jemand, der steht.
  static void tafel(Canvas c, double l, double r, {double hell = 1, Color tuch = const Color(0xFFE9DDC4)}) {
    final t = mische(const Color(0xFF4A4454), tuch, 0.35 + 0.65 * hell), dunkel = mische(t, const Color(0xFF3A2C34), 0.24);
    c.drawPath(
      Path()
        ..moveTo(l, -11.6)
        ..lineTo(r, -11.6)
        ..lineTo(r + 1.6, 5)
        ..quadraticBezierTo((l + r) / 2, 6.4, l - 1.6, 5)
        ..close(),
      Paint()..color = dunkel,
    );
    for (var x = l + 5; x < r - 2; x += 7.5) {
      c.drawLine(Offset(x, -9.6), Offset(x + (x - (l + r) / 2) * 0.05, 5.2), strich(mische(dunkel, Colors.black, 0.16), 0.5));
    }
    c
      ..drawRect(Rect.fromLTRB(l - 1.4, -12.6, r + 1.4, -10), Paint()..color = t)
      ..drawLine(Offset(l - 1.4, -9.9), Offset(r + 1.4, -9.9), strich(const Color(0x30201018), 0.4));
  }

  /// Der Abreißkalender an der Wand.
  static void kalender(Canvas c, Offset o, String zahl, {double hell = 1}) {
    c
      ..drawRect(Rect.fromCenter(center: o + const Offset(0.5, 0.6), width: 9, height: 11), Paint()..color = const Color(0x40000000))
      ..drawRect(Rect.fromCenter(center: o, width: 9, height: 11), Paint()..color = mische(const Color(0xFF8C8698), const Color(0xFFFBF4E2), 0.3 + 0.7 * hell))
      ..drawRect(Rect.fromLTRB(o.dx - 4.5, o.dy - 5.5, o.dx + 4.5, o.dy - 3), Paint()..color = const Color(0xFFB2333C));
    schreibe(c, zahl, o + const Offset(0, 1.4), gross: 5.4, farbe: const Color(0xFF2B2430), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
  }

  /// Vales Schrank mit seinen Schlössern. [drinnen] malt, was hinter den Türen liegt (Mitte unten im Nullpunkt).
  static void schrank(Canvas c, Offset o, {double hell = 1, int schloesser = 3, double glanz = 0, void Function(Canvas c)? drinnen}) {
    final h = mische(const Color(0xFF1E161E), const Color(0xFF3F2A2A), hell), k = mische(const Color(0xFF2A1F28), const Color(0xFF573A34), hell);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(-11, -44, 11, 0.6), Paint()..color = h)
      ..drawRect(const Rect.fromLTRB(-12, -45.6, 12, -43.4), Paint()..color = k);
    drinnen?.call(c);
    c
      ..drawRect(const Rect.fromLTRB(-9.6, -41, -0.4, -2), strich(mische(h, Colors.black, 0.35), 0.6))
      ..drawRect(const Rect.fromLTRB(0.4, -41, 9.6, -2), strich(mische(h, Colors.black, 0.35), 0.6));
    for (var i = 0; i < schloesser; i++) {
      final p = Offset(0, -30 + i * 8.0), m = mische(const Color(0xFF6A5638), messing, hell);
      c
        ..drawCircle(p, 1.9, Paint()..color = m)
        ..drawCircle(p, 1.1, Paint()..color = mische(m, Colors.black, 0.3));
      schein(c, p, 5, const Color(0xFFFFE27A), glanz);
    }
    c.restore();
  }
}
