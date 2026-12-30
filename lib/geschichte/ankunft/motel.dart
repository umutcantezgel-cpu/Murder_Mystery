import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';
import 'leute.dart';
import 'pinsel.dart';

/// Blue Palm bei Nacht: Diner, Lounge, Waschküche und Pooldeck, dazu die Leute, der Sturm und die Schwäne aus Handtüchern.
abstract final class Motel {
  static const nacht = Color(0xFF101A30), tuerkis = Color(0xFF2FA8A0), rosa = Color(0xFFFF7FAE), neon = Color(0xFF7DF3FF), warm = Color(0xFFFFD98C), creme = Color(0xFFFFF3E0), tinte = Color(0xFF2B2430), chrom = Color(0xFFC9D3DC), gelb = Color(0xFFFFD35C);

  // Farben wie auf den Karten des Falls.
  static final viv = Mensch('#D6207F', '#f2cdb5', '#f0cf6a', kleid: true, breit: 0.94);
  static final sol = Mensch('#6C35D0', '#c98f68', '#1e1512', kopf: 'bun', kleid: true);
  static final dale = Mensch('#8FD8BC', '#eabf9f', '#b98a4a', breit: 1.12, hoch: 1.04);
  static final frank = Mensch('#B89C6A', '#e6bd9b', '#6a5138', breit: 1.08, hoch: 1.08);
  static final toby = Mensch('#0FA9B6', '#b9825a', '#17120f', kopf: 'cap', breit: 0.88, hoch: 0.94);
  static final marcy = Mensch('#F0683C', '#f0cbb0', '#7a3f22', breit: 0.92);
  static final gus = Mensch('#66823A', '#c99a74', '#2a2019', breit: 1.18);
  static final dottie = Mensch('#EDBB3F', '#efcdb6', '#b9b6b0', kopf: 'bun', kleid: true, breit: 1.1, hoch: 0.86);

  // ------------------------------------------------------------------ Sturm

  /// Eine Palme, die sich im Wind verbeugt. [biegt] 0 bis 1.
  static void palme(Canvas c, Offset o, double g, double biegt, double t, {Color stamm = const Color(0xFF2A2436), Color blatt = const Color(0xFF17343A)}) {
    final w = biegt * (1 + 0.12 * math.sin(t * 5 + o.dx)), kx = 5 - 26 * w, ky = -33 + 11 * w;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(-1.3, 0)..quadraticBezierTo(0.4 - 2 * w, -20, kx - 0.6, ky)..lineTo(kx + 1, ky + 0.6)..quadraticBezierTo(3 - 2 * w, -19, 1.6, 0)..close(), Paint()..color = stamm);
    for (final (i, (v, l)) in const [(-2.9, 14.0), (-2.4, 13.0), (-1.85, 11.0), (-1.2, 11.0), (-0.7, 13.0), (-0.15, 14.0), (0.4, 11.0), (-3.5, 11.0)].indexed) {
      // Je stärker der Wind, desto mehr zeigen alle Blätter nach links.
      final q = v + (_nachLinks(v) - v) * math.min(1, w * 0.85) + 0.1 * w * math.sin(t * 13 + i * 2), z = Offset(math.cos(q), math.sin(q)) * l;
      c.drawPath(Path()..moveTo(kx, ky)..quadraticBezierTo(kx + z.dx * 0.55, ky + z.dy * 0.7 - 5 * (1 - w * 0.6), kx + z.dx, ky + z.dy + 4)..quadraticBezierTo(kx + z.dx * 0.5, ky + z.dy * 0.6 - 1, kx, ky)..close(), Paint()..color = blatt);
    }
    c.restore();
  }

  static double _nachLinks(double v) => -math.pi + 0.28 * (v + 1.5);

  /// Regen, der fast waagrecht kommt. [wind] 0 bis 1.
  static void regen(Canvas c, Rect r, double t, {double wind = 1, int zahl = 60, double wie = 0.4}) {
    final p = strich(const Color(0xFFBFD8EA).withValues(alpha: wie), 0.3), dx = -3 - 6 * wind, dy = 5.6 - 3.4 * wind;
    c
      ..save()
      ..clipRect(r);
    for (var i = 0; i < zahl; i++) {
      final v = 2.2 + 1.2 * wuerfel(i + 7), x = r.right + 8 - (wuerfel(i) * (r.width + 16) - dx * v * t * 4) % (r.width + 16), y = r.top - 6 + (wuerfel(i + 40) * (r.height + 12) + dy * v * t * 4) % (r.height + 12);
      c.drawLine(Offset(x, y), Offset(x + dx * 0.8, y + dy * 0.8), p);
    }
    c.restore();
  }

  /// Ein Fenster in den Hurrikan. [sturm] 0 bis 1.
  static void fenster(Canvas c, Rect r, double t, {double sturm = 1, Color rahmen = tuerkis}) {
    c
      ..drawRect(r.inflate(1.4), Paint()..color = rahmen)
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF0F1830), Color(0xFF2B3A58)]);
    palme(c, Offset(r.left + r.width * 0.62, r.bottom + 3), r.height / 38, 0.1 + 0.75 * sturm, t);
    c.restore();
    regen(c, r, t, wind: sturm, zahl: (r.width * 1.6).round(), wie: 0.2 + 0.35 * sturm);
    c
      ..drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), strich(rahmen, 1))
      ..drawPath(Path()..moveTo(r.left, r.bottom)..lineTo(r.left + r.width * 0.3, r.top)..lineTo(r.left + r.width * 0.42, r.top)..lineTo(r.left + r.width * 0.12, r.bottom)..close(), Paint()..color = const Color(0x14FFFFFF));
  }

  // ------------------------------------------------------------------ Diner

  /// Wand, Fliesen und Schachbrettboden. [m] ist die Mitte, [an] wie hell die Lampen sind.
  static void diner(Canvas c, Buehne b, double m, double t, {double an = 1}) {
    Color f(int wert) => mische(nacht, Color(wert), 0.35 + 0.65 * an);
    c
      ..drawRect(Rect.fromLTRB(-80, -b.hoch - 2, b.breit + 80, 1), Paint()..color = f(0xFF8A4A6E))
      ..drawRect(Rect.fromLTRB(-80, -17, b.breit + 80, 1), Paint()..color = f(0xFF2B7C80))
      ..drawRect(Rect.fromLTRB(-80, -18.4, b.breit + 80, -16.6), Paint()..color = f(0xFFC9D3DC))
      ..drawRect(Rect.fromLTRB(-80, -15, b.breit + 80, -14.4), Paint()..color = f(0xFFC9D3DC));
    boden(c, b, m, an: an);
    // Eine Leuchtröhre läuft oben um den ganzen Raum.
    final y = math.max(-47.0, -b.hoch + 11);
    c
      ..drawLine(Offset(-80, y), Offset(b.breit + 80, y), strich(rosa.withValues(alpha: 0.22 * an), 5))
      ..drawLine(Offset(-80, y), Offset(b.breit + 80, y), strich(mische(rosa, Colors.white, 0.4 * an), 0.9));
    for (var i = -2; i < 3; i++) {
      schein(c, Offset(m + i * 38.0, y + 2), 26, warm, 0.16 * an);
    }
  }

  static void boden(Canvas c, Buehne b, double m, {double an = 1, Color a = const Color(0xFFE8DCD6), Color d = const Color(0xFF3A3048)}) {
    Color f(Color w) => mische(nacht, w, 0.3 + 0.45 * an);
    c.drawRect(Rect.fromLTRB(-80, 0, b.breit + 80, b.tief + 2), Paint()..color = f(d));
    final hell = Paint()..color = f(a);
    var y = 0.0;
    for (var z = 0; y < b.tief; z++) {
      final h = 2.2 + z * 1.3, g0 = 1 + y * 0.055, g1 = 1 + (y + h) * 0.055;
      for (var i = -14; i < 14; i++) {
        if ((i + z).isOdd) continue;
        c.drawPath(Path()..moveTo(m + i * 7 * g0, y)..lineTo(m + (i + 1) * 7 * g0, y)..lineTo(m + (i + 1) * 7 * g1, y + h)..lineTo(m + i * 7 * g1, y + h)..close(), hell);
      }
      y += h;
    }
    verlauf(c, Rect.fromLTRB(-80, 0, b.breit + 80, b.tief + 2), [const Color(0x00101A30), nacht.withValues(alpha: 0.75)]);
  }

  /// Die Theke von [l] bis [r], oben bei -15.
  static void theke(Canvas c, double l, double r) {
    c
      ..drawRect(Rect.fromLTRB(l + 1.4, -13.6, r - 1.4, 1.6), Paint()..color = const Color(0xFFC0416F))
      ..drawRect(Rect.fromLTRB(l + 1.4, -2, r - 1.4, 1.6), Paint()..color = const Color(0xFF55304C));
    for (var x = l + 5; x < r - 3; x += 5) {
      c.drawLine(Offset(x, -12.6), Offset(x, -2.4), strich(const Color(0xFF9A2F58), 0.6));
    }
    c
      ..drawRRect(RRect.fromLTRBR(l, -15.4, r, -13, const Radius.circular(1)), Paint()..color = creme)
      ..drawRect(Rect.fromLTRB(l + 0.6, -13.9, r - 0.6, -13), Paint()..color = chrom);
  }

  static void hocker(Canvas c, double x, {double y = 1.8}) => c
    ..drawOval(Rect.fromLTRB(x - 4.6, y - 1.2, x + 4.6, y + 0.8), Paint()..color = const Color(0xFF9AA6B2))
    ..drawLine(Offset(x, y - 0.4), Offset(x, -8), strich(chrom, 1.2))
    ..drawRRect(RRect.fromLTRBR(x - 4.6, -10, x + 4.6, -7.4, const Radius.circular(1.2)), Paint()..color = const Color(0xFFD6437F));

  /// Eine Diner-Tasse, der Boden steht in [o].
  static void tasse(Canvas c, Offset o, {double g = 1, double dampf = 0, double t = 0, bool links = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g)
      ..drawArc(const Rect.fromLTRB(1, -3.2, 3.6, -0.8), -1.7, 3.4, false, strich(creme, 0.7))
      ..drawPath(Path()..moveTo(-2, -4)..lineTo(2, -4)..quadraticBezierTo(2, 0, 0.8, 0)..lineTo(-0.8, 0)..quadraticBezierTo(-2, 0, -2, -4)..close(), Paint()..color = creme)
      ..drawRect(const Rect.fromLTRB(-1.95, -3.2, 1.95, -2.7), Paint()..color = tuerkis);
    if (dampf > 0) {
      for (final x in const [-0.7, 0.8]) {
        c.drawPath(glatt([for (var i = 0; i < 5; i++) Offset(x + 0.5 * math.sin(i * 1.4 + t * 2.4 + x), -4.6 - 1.2 * i)]), strich(Colors.white.withValues(alpha: 0.4 * dampf), 0.4));
      }
    }
    c.restore();
  }

  static void kasse(Canvas c, Offset o, {double auf = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRRect(RRect.fromLTRBR(-5.4, -4, 5.4, 0, const Radius.circular(0.6)), Paint()..color = const Color(0xFF55304C))
      ..drawPath(Path()..moveTo(-4.8, -4)..lineTo(-3.4, -8.6)..lineTo(3.4, -8.6)..lineTo(4.8, -4)..close(), Paint()..color = const Color(0xFF7A4569))
      ..drawRRect(RRect.fromLTRBR(-3.6, -11.6, 3.6, -8.4, const Radius.circular(0.7)), Paint()..color = const Color(0xFF55304C))
      ..drawRect(const Rect.fromLTRB(-2.8, -11, 2.8, -9.2), Paint()..color = const Color(0xFF1C2A20));
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(-2.2 + 2.2 * (i % 3), -7.4 + 1.2 * (i ~/ 3)), 0.42, Paint()..color = creme);
    }
    if (auf > 0) c.drawRect(Rect.fromLTRB(-5 - 3.4 * auf, -3.2, 4.6, -0.6), Paint()..color = const Color(0xFF9A6A86));
    c.restore();
  }

  /// Die Jukebox. [lied] zählt, wie oft gedrückt wurde, [puls] 0 bis 1 leuchtet kurz auf.
  static void jukebox(Canvas c, Offset o, double t, {int lied = 0, double puls = 0, double g = 1}) {
    const bogen = [Color(0xFFFF7FAE), Color(0xFFFFD35C), Color(0xFF7DF3FF), Color(0xFFB08CFF)];
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    schein(c, const Offset(0, -20), 30, bogen[lied % 4], 0.3 + 0.4 * puls);
    c
      ..drawPath(Path()..moveTo(-12, 1)..lineTo(-12, -22)..arcToPoint(const Offset(12, -22), radius: const Radius.circular(12))..lineTo(12, 1)..close(), Paint()..color = const Color(0xFF6A2F3E));
    for (var i = 0; i < 4; i++) {
      final r = 11.0 - i * 1.4, f = bogen[(i + lied + (t * 1.5).floor()) % 4];
      c.drawPath(Path()..moveTo(-r, -3)..lineTo(-r, -22)..arcToPoint(Offset(r, -22), radius: Radius.circular(r))..lineTo(r, -3), strich(mische(f, Colors.white, 0.3 * puls), 1.1));
    }
    c
      ..drawPath(Path()..moveTo(-6, -15)..lineTo(-6, -22)..arcToPoint(const Offset(6, -22), radius: const Radius.circular(6))..lineTo(6, -15)..close(), Paint()..color = const Color(0xFF2B1B33))
      ..save()
      ..translate(0, -20)
      ..rotate(t * 3)
      ..drawCircle(Offset.zero, 4.6, Paint()..color = const Color(0xFF14101C))
      ..drawCircle(Offset.zero, 3.2, strich(const Color(0xFF3A3048), 0.25))
      ..drawCircle(Offset.zero, 1.5, Paint()..color = bogen[(lied + 1) % 4])
      ..drawRect(const Rect.fromLTRB(0.4, -0.2, 1.3, 0.2), Paint()..color = creme)
      ..restore()
      ..drawLine(const Offset(5, -24), const Offset(2.4, -19), strich(chrom, 0.6))
      ..drawRRect(RRect.fromLTRBR(-6, -13.6, 6, -9.4, const Radius.circular(0.6)), Paint()..color = creme);
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTRB(-5.2 + 3.6 * (i % 3), -12.8 + 1.8 * (i ~/ 3), -2.6 + 3.6 * (i % 3), -11.8 + 1.8 * (i ~/ 3)), Paint()..color = i == lied % 6 ? const Color(0xFFD6437F) : const Color(0xFFC9BFB0));
    }
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(-5.0 + 2.5 * i, -7.6), Offset(-5.0 + 2.5 * i, -1), strich(const Color(0xFFFFD35C), 0.5));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Lounge

  /// Vorhang, Podest und Boden der Lounge.
  static void lounge(Canvas c, Buehne b, double m, double t, {double an = 1, double zieht = 0}) {
    Color f(int w) => mische(nacht, Color(w), 0.4 + 0.6 * an);
    c.drawRect(Rect.fromLTRB(-80, -b.hoch - 2, b.breit + 80, 1), Paint()..color = f(0xFF3A2456));
    for (var x = m % 7 - 84; x < b.breit + 80; x += 7) {
      final w = 0.8 * zieht * math.sin(t * 3 + x * 0.2);
      c.drawPath(Path()..moveTo(x, -b.hoch - 2)..quadraticBezierTo(x + 1.6, -20, x + w, 0)..lineTo(x + 3.4 + w, 0)..quadraticBezierTo(x + 4.6, -20, x + 3, -b.hoch - 2)..close(), Paint()..color = f(0xFF4A2F6C));
    }
    boden(c, b, m, an: 0.6 * an, a: const Color(0xFF7A5A48), d: const Color(0xFF6A4A3C));
  }

  static void mikro(Canvas c, double x, {double y = 1.4}) => c
    ..drawOval(Rect.fromLTRB(x - 4, y - 1, x + 4, y + 0.8), Paint()..color = const Color(0xFF17131F))
    ..drawLine(Offset(x, y), Offset(x, -19), strich(chrom, 0.7))
    ..drawRRect(RRect.fromLTRBR(x - 1.3, -22.4, x + 1.3, -18.6, const Radius.circular(1.2)), Paint()..color = chrom)
    ..drawLine(Offset(x - 1.2, -20.6), Offset(x + 1.2, -20.6), strich(const Color(0xFF6E7A86), 0.3));

  /// Ein Klavier von der Seite, die Tasten links bei [x].
  static void klavier(Canvas c, double x, {Color farbe = const Color(0xFFF4EFE2)}) => c
    ..drawRect(Rect.fromLTRB(x + 2, 0, x + 21, 2), Paint()..color = const Color(0x55000000))
    ..drawRect(Rect.fromLTRB(x + 7, -21, x + 20, 1.4), Paint()..color = farbe)
    ..drawRect(Rect.fromLTRB(x + 6, -22.2, x + 21, -20.6), Paint()..color = mische(farbe, Colors.black, 0.12))
    ..drawRect(Rect.fromLTRB(x, -11.6, x + 8, -9.6), Paint()..color = mische(farbe, Colors.black, 0.12))
    ..drawRect(Rect.fromLTRB(x + 0.4, -12.2, x + 6.6, -11.4), Paint()..color = Colors.white)
    ..drawRect(Rect.fromLTRB(x + 3, -12.7, x + 6.6, -12), Paint()..color = tinte)
    ..drawRect(Rect.fromLTRB(x + 1, -9.6, x + 2.4, 1.4), Paint()..color = mische(farbe, Colors.black, 0.2))
    ..drawPath(Path()..moveTo(x + 7, -14.4)..lineTo(x + 5.4, -19.6)..lineTo(x + 6.2, -19.8)..lineTo(x + 7.8, -14.4)..close(), Paint()..color = creme);

  // ------------------------------------------------------------------ Pooldeck

  /// Draußen: die Zimmertüren hinter dem Deck. [tuerschein] sagt je Zimmer, wie hell es dahinter ist.
  static void deck(Canvas c, Buehne b, double m, double t, {double sturm = 1, bool sterne = false, List<double> licht = const []}) {
    verlauf(c, Rect.fromLTRB(-80, -b.hoch - 2, b.breit + 80, 0), sterne ? const [Color(0xFF070D22), Color(0xFF16224A), Color(0xFF2A3A6A)] : const [Color(0xFF0B1226), Color(0xFF1D2A48), Color(0xFF33425F)]);
    if (sterne) {
      for (var i = 0; i < 130; i++) {
        final g = wuerfel(i + 300);
        c.drawCircle(Offset(-80 + wuerfel(i) * (b.breit + 160), -b.hoch + wuerfel(i + 90) * (b.hoch - 27)), 0.16 + 0.42 * g * g, Paint()..color = Colors.white.withValues(alpha: 0.55 + 0.45 * math.sin(t * (1 + g) + i)));
      }
    }
    const putz = Color(0xFFB97F86), dach = Color(0xFF1F6F6C);
    c
      ..drawRect(Rect.fromLTRB(-80, -23, b.breit + 80, 0), Paint()..color = mische(nacht, putz, 0.5))
      ..drawRect(Rect.fromLTRB(-80, -26, b.breit + 80, -22.6), Paint()..color = mische(nacht, dach, 0.7))
      ..drawRect(Rect.fromLTRB(-80, 0, b.breit + 80, b.tief + 2), Paint()..color = const Color(0xFF3A4560));
    for (var i = 0; i < 16; i++) {
      final x = -80 + i * (b.breit + 160) / 16;
      c.drawLine(Offset(x, 0), Offset(m + (x - m) * 1.7, b.tief + 2), strich(const Color(0x22101A30), 0.5));
    }
  }

  /// Eine Zimmertür mit Nummer, Mitte unten bei [x]. [auf] schwenkt sie nach innen, dahinter liegt [innen].
  static void tuer(Canvas c, double x, String nummer, {double auf = 0, double licht = 0, Color innen = const Color(0xFF0B0F1C), void Function(Canvas c, Rect r)? drin}) {
    final r = Rect.fromLTRB(x - 5.6, -19.6, x + 5.6, 0.4);
    c
      ..drawRect(r.inflate(0.9).intersect(Rect.fromLTRB(x - 9, -22, x + 9, 0.4)), Paint()..color = mische(nacht, creme, 0.55))
      ..drawRect(r, Paint()..color = innen);
    if (auf > 0 && drin != null) {
      c
        ..save()
        ..clipRect(r);
      drin(c, r);
      c.restore();
    }
    final w = 11.2 * (1 - 0.82 * auf);
    c.drawPath(Path()..moveTo(x - 5.6, -19.6)..lineTo(x - 5.6 + w, -19.6 + 1.6 * auf)..lineTo(x - 5.6 + w, 0.4 - 1.2 * auf)..lineTo(x - 5.6, 0.4)..close(), Paint()..color = mische(nacht, tuerkis, 0.62));
    if (auf < 0.5) {
      schreibe(c, nummer, Offset(x, -14), gross: 4.6, farbe: gelb, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
      c.drawCircle(Offset(x + 4, -8.6), 0.6, Paint()..color = gelb);
    } else {
      schreibe(c, nummer, Offset(x + 9.6, -15), gross: 4, farbe: gelb, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
    }
    if (licht > 0) {
      schein(c, Offset(x, -10), 20, warm, 0.5 * licht);
    }
  }

  /// Das Becken, von der Seite gesehen.
  static void pool(Canvas c, Rect r, double t, {double hell = 0.6, double wild = 0}) {
    c
      ..save()
      ..clipPath(Path()..moveTo(r.left + r.height * 0.7, r.top)..lineTo(r.right - r.height * 0.7, r.top)..lineTo(r.right, r.bottom)..lineTo(r.left, r.bottom)..close());
    verlauf(c, r, [mische(nacht, const Color(0xFF3FC0D0), hell), mische(nacht, const Color(0xFF1B7E9A), hell)]);
    for (var i = 0; i < 22; i++) {
      final y = r.top + r.height * (0.08 + 0.88 * wuerfel(i)), x = r.left + (wuerfel(i + 9) * r.width - t * (1 + 6 * wild)) % r.width, w = 3 + 6 * wuerfel(i + 4);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + w / 2, y - 0.6 - 1.4 * wild, x + w, y), strich(Colors.white.withValues(alpha: 0.25 + 0.25 * hell), 0.4));
    }
    c
      ..restore()
      ..drawPath(Path()..moveTo(r.left + r.height * 0.7, r.top)..lineTo(r.right - r.height * 0.7, r.top)..lineTo(r.right, r.bottom)..lineTo(r.left, r.bottom)..close(), strich(mische(nacht, creme, 0.7), 1.1));
  }

  // ------------------------------------------------------------------ Waschküche

  static void waschkueche(Canvas c, Buehne b, double m, double t) {
    c.drawRect(Rect.fromLTRB(-80, -b.hoch - 2, b.breit + 80, b.tief + 2), Paint()..color = const Color(0xFF3F6E78));
    for (var y = -5.6; y > -b.hoch - 6; y -= 5.6) {
      c.drawLine(Offset(-80, y), Offset(b.breit + 80, y), strich(const Color(0x33203A44), 0.4));
    }
    for (var x = m % 5.6 - 84; x < b.breit + 80; x += 5.6) {
      c.drawLine(Offset(x, -b.hoch - 2), Offset(x, 0), strich(const Color(0x33203A44), 0.4));
    }
    // Eine Lampe an der Decke, die im Takt des Sturms flackert.
    final an = 0.75 + 0.25 * math.sin(t * 11) * math.sin(t * 3.7);
    schein(c, Offset(m, -b.hoch + 14), 60, warm, 0.5 * an);
    c.drawRRect(RRect.fromLTRBR(m - 12, -b.hoch + 10, m + 12, -b.hoch + 12, const Radius.circular(1)), Paint()..color = mische(warm, Colors.white, 0.5 * an));
    // Eine Leine mit Handtüchern.
    final y = math.max(-46.0, -b.hoch + 20);
    c.drawPath(Path()..moveTo(-80, y)..quadraticBezierTo(m, y + 4, b.breit + 80, y), strich(creme, 0.4));
  }

  /// Eine Waschmaschine mit rundem Fenster, unten bei [o].
  static void maschine(Canvas c, Offset o, double t, {Color wasche = rosa, bool laeuft = false}) {
    c
      ..save()
      ..translate(o.dx + (laeuft ? 0.15 * math.sin(t * 40) : 0), o.dy)
      ..drawRRect(RRect.fromLTRBR(-8.6, -18, 8.6, 1, const Radius.circular(1)), Paint()..color = const Color(0xFFE8E4DC))
      ..drawRect(const Rect.fromLTRB(-8.6, -18, 8.6, -14.4), Paint()..color = const Color(0xFFC9D3DC))
      ..drawCircle(const Offset(5.6, -16.2), 1, Paint()..color = tuerkis)
      ..drawCircle(const Offset(0, -6.8), 5.8, Paint()..color = const Color(0xFF93A5B0))
      ..drawCircle(const Offset(0, -6.8), 4.6, Paint()..color = const Color(0xFF23344A))
      ..save()
      ..translate(0, -6.8)
      ..rotate(laeuft ? t * 5 : 0.4)
      ..drawArc(const Rect.fromLTRB(-4, -4, 4, 4), 0.2, 2.6, false, strich(wasche, 1.8))
      ..drawArc(const Rect.fromLTRB(-2.4, -2.4, 2.4, 2.4), 2.8, 2, false, strich(creme, 1.2))
      ..restore()
      ..restore();
  }

  /// Ein Schwan aus einem Handtuch. Er ist sehr würdevoll.
  static void schwan(Canvas c, Offset o, {double g = 1, bool links = false, double neigt = 0, Color farbe = Colors.white}) {
    final schatten = mische(farbe, const Color(0xFF6F8FA6), 0.35);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g)
      ..rotate(neigt)
      ..drawPath(Path()..moveTo(-6, -1)..quadraticBezierTo(-8, -5, -7.4, -7)..quadraticBezierTo(-3, -6, 1, -3.6)..lineTo(3.6, 0)..quadraticBezierTo(-1, 1.6, -6, -1)..close(), Paint()..color = farbe)
      ..drawPath(Path()..moveTo(-6.4, -5.6)..quadraticBezierTo(-2, -4.6, 1.6, -1.4)..quadraticBezierTo(-3, -1.6, -6.4, -5.6)..close(), Paint()..color = schatten)
      ..drawPath(Path()..moveTo(2.2, -1)..cubicTo(6.4, -4, 0.4, -8, 3, -11)..quadraticBezierTo(4.4, -12, 5.8, -10.4), strich(farbe, 1.9))
      ..drawPath(Path()..moveTo(2.6, -2)..cubicTo(5.6, -4.4, 0.8, -8, 2.8, -10.6), strich(schatten.withValues(alpha: 0.5), 0.4))
      ..restore();
  }

  // ------------------------------------------------------------------ Vor dem Haus

  /// „Blue Palm“ als Leuchtschrift, von der nur noch sechs Buchstaben mitmachen.
  static void schild(Canvas c, Offset o, double t, {double g = 1, bool tag = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRect(const Rect.fromLTRB(-8, -28, -5.6, 1), Paint()..color = const Color(0xFFB9B2AA))
      ..drawRect(const Rect.fromLTRB(5.6, -28, 8, 1), Paint()..color = const Color(0xFFB9B2AA))
      ..drawRRect(RRect.fromLTRBR(-18, -50, 18, -26, const Radius.circular(3)), Paint()..color = tag ? const Color(0xFFD6437F) : const Color(0xFF7A2A52))
      ..drawRRect(RRect.fromLTRBR(-16.6, -48.6, 16.6, -27.4, const Radius.circular(2.2)), strich(tag ? const Color(0xFFFFC2D8) : const Color(0xFFB0527E), 0.5));
    const stil = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1);
    var n = 0;
    for (final (i, wort) in const ['BLUE', 'PALM'].indexed) {
      for (final (k, z) in wort.split('').indexed) {
        final an = !tag && n < 6 && (n != 5 || math.sin(t * 13) + math.sin(t * 7.3) > -1.1), p = Offset(-10.5 + 7 * k, -42.4 + 9.6 * i);
        if (an) schein(c, p, 8, neon, 0.5);
        schreibe(c, z, p, gross: 10, farbe: an ? const Color(0xFFF2FFFF) : (tag ? const Color(0xFFFFE6EE) : const Color(0xFF9A3A66)), stil: stil);
        n++;
      }
    }
    c.restore();
  }
}
