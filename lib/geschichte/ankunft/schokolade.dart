import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';
import 'haus.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'winter.dart';

/// Himmelreich & Söhne, Schokoladenfabrik in Mandelbruck, Dezember 1908: ihr Tor, ihre Stuben, ihre Leute, ihre Hasen.
/// Farben wie auf den Karten der Kapitel (`content/party/zartbitter/figuren.json`).
abstract final class Schoko {
  static const kakao = Color(0xFF7A4A2C), dunkel = Color(0xFF3E2318), milch = Color(0xFFB07A4E), creme = Color(0xFFFBF4E2), rot = Color(0xFF9E2B35), tinte = Color(0xFF5A3A26);
  static const flocke = Color(0xFFF4F7FA), eisen = Color(0xFF2A2A34), ziegel = Color(0xFF8E4B3C), warm = Color(0xFFFFCE7E), messing = Haus.messing, veilchen = Color(0xFF8C6BC8), marzipan = Color(0xFFF0D9A8);
  static const titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.1), hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.1), maschine = TextStyle(fontFamily: MSchriftFamilie.papierMaschine, height: 1.1);

  // ------------------------------------------------------------------ Die Leute

  static final balduin = Mensch('#8B4A24', '#E8C3A2', '#A39E96', kopf: 'cap', breit: 1.1, hoch: 0.98);
  static final balduinBlank = Mensch('#8B4A24', '#E8C3A2', '#A39E96', breit: 1.1, hoch: 0.98);
  static final ferdinand = Mensch('#6B3B24', '#f3cfb6', '#f0ece4', breit: 1.18, hoch: 0.9);
  static final valentin = Mensch('#C58A3C', '#eebfa0', '#6b4226', kopf: 'cap', breit: 1.24, hoch: 1.2);
  static final rosalie = Mensch('#D45C86', '#f3d0bb', '#7a2f22', kopf: 'bun', kleid: true, breit: 0.92, hoch: 0.98);
  static final kaspar = Mensch('#4A5A6A', '#e2ae8c', '#3a2c24', breit: 1.2);
  static final eugenie = Mensch('#5B3F8C', '#f4d8c8', '#a9a4a0', kopf: 'bun', kleid: true, breit: 0.94, hoch: 1.08);
  static final finchen = Mensch('#7FB069', '#f6cfb0', '#c98a3e', kleid: true, breit: 0.9, hoch: 0.88);
  static final florentin = Mensch('#2F7F86', '#dba884', '#2b201b', breit: 0.96, hoch: 1.06);
  static final philippa = Mensch('#B3202E', '#ecc3a4', '#1f1a1c', kopf: 'cloche', kleid: true, breit: 0.94, hoch: 1.02);
  static final schutzGross = Mensch('#2f3e5c', '#d9a985', '#4a3a2e', kopf: 'cap', hoch: 1.12);
  static final schutzKlein = Mensch('#2f3e5c', '#e8c1a0', '#a8763e', kopf: 'cap', breit: 0.98, hoch: 0.92);

  /// Balduins Schnauzbart, für `amKopf`.
  static void bart(Canvas c) => c.drawPath(Path()..moveTo(0.4, 1.2)..quadraticBezierTo(2.4, 0.2, 4.4, 1.4)..quadraticBezierTo(2.8, 2.6, 0.4, 1.9)..close(), Paint()..color = const Color(0xFFA39E96));

  /// Ferdinands Backenbart, mit einem Rest Puderzucker.
  static void backenbart(Canvas c) => c
    ..drawPath(Path()..moveTo(-1.4, -0.6)..quadraticBezierTo(-1.8, 2.6, 0.6, 3.2)..quadraticBezierTo(1.8, 3, 1.6, 2)..quadraticBezierTo(0.4, 1.6, 0, -0.6)..close(), Paint()..color = const Color(0xFFF0ECE4))
    ..drawPath(Path()..moveTo(1.6, 1)..quadraticBezierTo(2.6, 0.6, 3.4, 1.3)..quadraticBezierTo(2.4, 1.8, 1.6, 1.4)..close(), Paint()..color = const Color(0xFFF0ECE4));

  /// Florentins gezwirbelter Schnurrbart.
  static void zwirbel(Canvas c) => c.drawPath(Path()..moveTo(1.4, 1.2)..quadraticBezierTo(3, 0.8, 3.8, 1.6)..quadraticBezierTo(4.6, 1.8, 4.5, 0.7), strich(const Color(0xFF2b201b), 0.5));

  /// Eugenies Brille.
  static void brille(Canvas c) => c
    ..drawCircle(const Offset(1.7, 0), 0.85, strich(messing, 0.3))
    ..drawLine(const Offset(0.9, -0.1), const Offset(-1, -0.4), strich(messing, 0.25));

  /// Finchens zwei Zöpfe und der Kochlöffel hinterm Ohr.
  static void zoepfe(Canvas c) => c
    ..drawLine(const Offset(-2.4, -2.4), const Offset(-4.6, -5), strich(const Color(0xFFC99A6A), 0.5))
    ..drawOval(Rect.fromCenter(center: const Offset(-5, -5.5), width: 1.8, height: 1.3), Paint()..color = const Color(0xFFC99A6A))
    ..drawPath(Path()..moveTo(-1.6, 0.6)..quadraticBezierTo(-3.4, 2.4, -2.4, 5.6), strich(const Color(0xFFC98A3E), 1.3))
    ..drawCircle(const Offset(-2.4, 5.8), 0.5, Paint()..color = rot);

  /// Valentins weiße Schürze, über den schon gemalten Mann in [o] gelegt.
  static void schuerze(Canvas c, Offset o, {bool links = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -1.24 : 1.24, 1.2)
      ..drawPath(Path()..moveTo(0.4, -18.6)..lineTo(2.4, -18.6)..lineTo(2.8, -13.6)..quadraticBezierTo(4, -10.6, 4, -7.2)..lineTo(-1.6, -7)..quadraticBezierTo(-1.4, -11, -0.8, -13.6)..close(), Paint()..color = creme)
      ..drawLine(const Offset(-3.4, -13.8), const Offset(2.8, -13.8), strich(const Color(0xFFD9CBB0), 0.4))
      ..restore();
  }

  /// Eine Laterne, am Henkel gehalten: hängt vom Nullpunkt herunter.
  static void laterne(Canvas c, {double an = 1, double t = 0, double g = 1}) {
    c
      ..save()
      ..scale(g);
    if (an > 0) schein(c, const Offset(0, 4), 11, const Color(0xFFFFC766), (0.6 + 0.08 * math.sin(t * 7)) * an);
    c
      ..drawArc(const Rect.fromLTRB(-1.4, -0.8, 1.4, 2.4), math.pi, math.pi, false, strich(eisen, 0.4))
      ..drawPath(Path()..moveTo(-1.9, 2)..lineTo(1.9, 2)..lineTo(1.2, 0.8)..lineTo(-1.2, 0.8)..close(), Paint()..color = eisen)
      ..drawRect(const Rect.fromLTRB(-1.6, 2, 1.6, 6), Paint()..color = mische(const Color(0xFF4A5068), const Color(0xFFFFE2A0), an));
    if (an > 0) c.drawOval(Rect.fromCenter(center: const Offset(0, 4.2), width: 1.2, height: 2.2 + 0.3 * math.sin(t * 9)), Paint()..color = Colors.white.withValues(alpha: an));
    c
      ..drawRect(const Rect.fromLTRB(-1.6, 2, 1.6, 6), strich(eisen, 0.4))
      ..drawRect(const Rect.fromLTRB(-1.9, 5.8, 1.9, 6.8), Paint()..color = eisen)
      ..restore();
  }

  // ------------------------------------------------------------------ Was in den Stuben steht

  /// Eine runde Wanduhr. [stunden] zählt von Mitternacht an.
  static void uhr(Canvas c, Offset o, double r, double stunden, {Color rahmen = kakao}) {
    final kl = stunden * math.pi / 6, gr = stunden * math.pi * 2;
    c
      ..drawCircle(o, r * 1.18, Paint()..color = rahmen)
      ..drawCircle(o, r, Paint()..color = creme);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, d = Offset(math.sin(w), -math.cos(w));
      c.drawLine(o + d * r * (i % 3 == 0 ? 0.72 : 0.82), o + d * r * 0.92, strich(tinte, r * (i % 3 == 0 ? 0.08 : 0.05)));
    }
    c
      ..drawLine(o, o + Offset(math.sin(kl), -math.cos(kl)) * r * 0.5, strich(eisen, r * 0.12))
      ..drawLine(o, o + Offset(math.sin(gr), -math.cos(gr)) * r * 0.78, strich(eisen, r * 0.08))
      ..drawCircle(o, r * 0.09, Paint()..color = eisen);
  }

  /// Das Pförtnerhaus: Bretter, ein Ofen in der Ecke, Balduins Reich. [m] ist die Mitte.
  static void stube(Canvas c, Buehne b, double m, {double hell = 1}) {
    Color f(Color x) => mische(const Color(0xFF241A2A), x, 0.35 + 0.65 * hell);
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 2, b.breit + 60, 0), [f(const Color(0xFF6A3F2C)), f(const Color(0xFF9A6240))]);
    for (var x = m % 7 - 63; x < b.breit + 60; x += 7) {
      c.drawLine(Offset(x, -b.hoch - 2), Offset(x, 0), strich(f(const Color(0xFF5C3424)), 0.4));
    }
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 2), [f(const Color(0xFF7A4A30)), f(const Color(0xFF3A2218))]);
    c
      ..drawRect(Rect.fromLTRB(-60, -2.2, b.breit + 60, 0), Paint()..color = f(const Color(0xFF4A2A1E)))
      ..drawLine(Offset(-60, 4), Offset(b.breit + 60, 4), strich(f(const Color(0xFF5C3424)), 0.35))
      ..drawLine(Offset(-60, 9.4), Offset(b.breit + 60, 9.4), strich(f(const Color(0xFF4C2A1C)), 0.45));
  }

  /// Der Druckmesser an der Wand, mit Schal. Die Nadel friert ein bisschen.
  static void druckmesser(Canvas c, Offset o, double g, double t, {double nadel = 0.2}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawLine(const Offset(0, 6), const Offset(0, 16), strich(const Color(0xFF9A6A3A), 1.8))
      ..drawCircle(Offset.zero, 7, Paint()..color = messing)
      ..drawCircle(Offset.zero, 5.8, Paint()..color = creme);
    for (var i = 0; i <= 8; i++) {
      final w = -2.2 + i * 0.55, d = Offset(math.sin(w), -math.cos(w));
      c.drawLine(d * 4.4, d * 5.2, strich(i > 6 ? rot : eisen, 0.4));
    }
    final w = -2.2 + 4.4 * nadel + 0.05 * math.sin(t * 17);
    c
      ..drawLine(Offset.zero, Offset(math.sin(w), -math.cos(w)) * 4.4, strich(rot, 0.6))
      ..drawCircle(Offset.zero, 0.8, Paint()..color = eisen)
      // Der Schal: einmal herum, zwei Enden mit Fransen.
      ..drawPath(Path()..moveTo(-6.4, 4.6)..quadraticBezierTo(0, 9.8, 6.4, 4.6)..lineTo(7, 7)..quadraticBezierTo(0, 13, -7, 7)..close(), Paint()..color = const Color(0xFF3F7A6A));
    for (final (x, l) in const [(2.4, 9.0), (4.6, 6.6)]) {
      final z = 0.4 * math.sin(t * 1.4 + x);
      c.drawPath(Path()..moveTo(x - 1.3, 8.6)..lineTo(x + 1.5, 8.2)..lineTo(x + 1.6 + z, 8.4 + l)..lineTo(x - 1.4 + z, 8.4 + l)..close(), Paint()..color = const Color(0xFF3F7A6A));
      for (var i = 0; i < 2; i++) {
        c.drawLine(Offset(x - 1.3 + z * 0.6, 11 + i * 2.4), Offset(x + 1.5 + z * 0.6, 11 + i * 2.4), strich(const Color(0xFFF2C94C), 0.8));
      }
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(x - 1.2 + i * 0.85 + z, 8.4 + l), Offset(x - 1.3 + i * 0.85 + z * 1.4, 10 + l), strich(const Color(0xFF2F5E50), 0.35));
      }
    }
    c.restore();
  }

  /// Ein Schokoladenhase, sitzt mit dem Boden in [o].
  static void hase(Canvas c, Offset o, {double g = 1, Color f = kakao, bool links = false, double ohr = 0, Color? schleife}) {
    final p = Paint()..color = f, h = mische(f, Colors.white, 0.28);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g);
    for (final (x, w) in [(0.6, -0.16 - ohr), (2.6, 0.18 + ohr)]) {
      c
        ..save()
        ..translate(x, -10)
        ..rotate(w)
        ..drawOval(const Rect.fromLTRB(-1.1, -7, 1.1, 0.6), p)
        ..drawOval(const Rect.fromLTRB(-0.45, -6, 0.45, -0.8), Paint()..color = h)
        ..restore();
    }
    c
      ..drawOval(const Rect.fromLTRB(-4.6, -7.4, 3.8, 0), p)
      ..drawCircle(const Offset(1.6, -8.4), 3, p)
      ..drawCircle(const Offset(-4.4, -2), 1.3, Paint()..color = h)
      ..drawOval(const Rect.fromLTRB(0.4, -1.5, 5, 0), p)
      ..drawCircle(const Offset(2.8, -8.9), 0.45, Paint()..color = creme)
      ..drawArc(const Rect.fromLTRB(-3.4, -6.6, 1, -1), math.pi, 1.2, false, strich(h, 0.5));
    if (schleife != null) {
      c
        ..drawPath(Path()..moveTo(1, -5.6)..lineTo(-1, -6.8)..lineTo(-1, -4.4)..close(), Paint()..color = schleife)
        ..drawPath(Path()..moveTo(1, -5.6)..lineTo(3, -6.8)..lineTo(3, -4.4)..close(), Paint()..color = schleife)
        ..drawCircle(const Offset(1, -5.6), 0.6, Paint()..color = schleife);
    }
    c.restore();
  }

  /// Der Igel aus Marzipan, mit Mandelsplittern als Stacheln. [streng] zieht die Brauen herunter, [stacheln] stellt sie auf.
  static void igel(Canvas c, Offset o, {double g = 1, bool links = false, double streng = 0, double zu = 0, double stacheln = 0, int lose = -1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g)
      ..drawPath(Path()..moveTo(-7, 0)..cubicTo(-8.4, -5.4, -4, -9.4, 0.4, -8.2)..cubicTo(3.6, -7.4, 5, -5.4, 8, -2.8)..quadraticBezierTo(8.6, -1.4, 7, -0.6)..lineTo(6, 0)..close(), Paint()..color = marzipan);
    for (var i = 0; i < 17; i++) {
      if (i == lose) continue;
      final reihe = i % 3, q = (i + 0.5) / 17, w = math.pi * (1.06 - 0.8 * q), r = 5.2 + reihe * 1.4;
      final fuss = Offset(-1.4 + math.cos(w) * r * 0.98, -1.4 - math.sin(w) * r * 0.86);
      mandel(c, fuss, g: 1 + 0.2 * stacheln, winkel: math.atan2(math.cos(w) - 0.35 + 0.2 * stacheln, math.sin(w) + 0.2));
    }
    c
      ..drawCircle(const Offset(8.1, -2.5), 0.95, Paint()..color = dunkel)
      ..drawArc(const Rect.fromLTRB(4.6, -3, 7.4, -0.8), 0.6, 1.4, false, strich(const Color(0xFFB98A52), 0.35))
      ..drawOval(const Rect.fromLTRB(-3.6, -0.9, -1, 0.4), Paint()..color = const Color(0xFFDDBF88))
      ..drawOval(const Rect.fromLTRB(2.6, -0.9, 5.2, 0.4), Paint()..color = const Color(0xFFDDBF88));
    if (zu > 0.5) {
      c.drawArc(const Rect.fromLTRB(3.9, -5.2, 5.7, -3.6), 0.2, 2.7, false, strich(dunkel, 0.4));
    } else {
      c
        ..drawCircle(const Offset(4.8, -4.4), 0.95, Paint()..color = Colors.white)
        ..drawCircle(Offset(5.1, -4.3 + 0.1 * streng), 0.6, Paint()..color = dunkel);
      if (streng > 0) c.drawLine(Offset(3.6, -6.2 + 0.3 * streng), Offset(6, -6 + 1 * streng), strich(dunkel, 0.5));
    }
    c.restore();
  }

  /// Ein Mandelsplitter mit dem breiten Ende in [o], zeigt nach oben.
  static void mandel(Canvas c, Offset o, {double g = 1, double winkel = 0}) => c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(winkel)
    ..scale(g)
    ..drawPath(Path()..moveTo(-0.7, 0.4)..quadraticBezierTo(-0.9, -1.8, 0, -3.4)..quadraticBezierTo(0.9, -1.8, 0.7, 0.4)..close(), Paint()..color = const Color(0xFFFFF3D6))
    ..drawPath(Path()..moveTo(0.7, 0.4)..quadraticBezierTo(0.9, -1.8, 0, -3.4)..lineTo(0.1, 0.4)..close(), Paint()..color = const Color(0xFFD9B27C))
    ..restore();

  /// Eine Blüte vom Veilchen, Mitte in [o].
  static void bluete(Canvas c, Offset o, double g, double winkel, {double alpha = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g);
    for (var i = 0; i < 5; i++) {
      final w = i * math.pi * 0.4 + math.pi / 2;
      c.drawCircle(Offset(math.cos(w), math.sin(w)) * 1.1, 0.95, Paint()..color = (i == 0 ? const Color(0xFFB79AE8) : veilchen).withValues(alpha: alpha));
    }
    c
      ..drawCircle(Offset.zero, 0.5, Paint()..color = const Color(0xFFFFE08A).withValues(alpha: alpha))
      ..restore();
  }

  /// Die lange Tafel im Probiersaal, von [l] bis [r], oben bei [y].
  static void tafel(Canvas c, double l, double r, {double y = -11, double boden = 4}) {
    for (var x = l + 5; x < r; x += 26) {
      c.drawRect(Rect.fromLTRB(x, y + 3, x + 2.2, boden), Paint()..color = const Color(0xFF4A2A1E));
    }
    c
      ..drawRect(Rect.fromLTRB(l, y - 0.4, r, y + 5), Paint()..color = creme)
      ..drawRect(Rect.fromLTRB(l, y - 0.4, r, y + 0.8), Paint()..color = Colors.white);
    final p = Path()..moveTo(l, y + 5);
    for (var x = l; x < r - 0.1; x += 4) {
      p.quadraticBezierTo(math.min(x + 2, r), y + 7.4, math.min(x + 4, r), y + 5);
    }
    c.drawPath(p..close(), Paint()..color = creme);
    for (var x = l + 2; x < r; x += 4) {
      c.drawCircle(Offset(x, y + 4.6), 0.4, Paint()..color = const Color(0xFFD9B9A0));
    }
  }

  /// Der Probiersaal: Streifentapete, Holz, zwei Leuchter. [an] 0 bis 1.
  static void saal(Canvas c, Buehne b, double m, {double an = 1}) {
    Color f(Color x) => mische(const Color(0xFF1C1626), x, 0.3 + 0.7 * an);
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 2, b.breit + 60, 1), Paint()..color = f(const Color(0xFF8E3F46)));
    for (var x = m % 9 - 63; x < b.breit + 60; x += 9) {
      c.drawRect(Rect.fromLTRB(x, -b.hoch - 2, x + 4, 1), Paint()..color = f(const Color(0xFF9E4C50)));
    }
    c
      ..drawRect(Rect.fromLTRB(-60, -15, b.breit + 60, 1), Paint()..color = f(const Color(0xFF6A3A28)))
      ..drawRect(Rect.fromLTRB(-60, -16.2, b.breit + 60, -15), Paint()..color = f(const Color(0xFF9A6240)));
    for (var x = m % 14 - 70; x < b.breit + 60; x += 14) {
      c.drawRect(Rect.fromLTRB(x + 1.6, -13, x + 12.4, -1.4), strich(f(const Color(0xFF532A1E)), 0.5));
    }
    verlauf(c, Rect.fromLTRB(-60, 1, b.breit + 60, b.tief + 2), [f(const Color(0xFFB07A50)), f(const Color(0xFF3A2218))]);
  }

  /// Der Flur mit der warmen Wand: Kacheln unten, darüber laufen die Rohre, in denen es gluckert.
  static void flur(Canvas c, Buehne b, double m, double t, {double an = 1, double hoch = 19}) {
    Color f(Color x) => mische(const Color(0xFF1C1626), x, 0.3 + 0.7 * an);
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 2, b.breit + 60, 1), [f(const Color(0xFFD9B080)), f(const Color(0xFFF3DDB4))]);
    c.drawRect(Rect.fromLTRB(-60, -hoch, b.breit + 60, 1), Paint()..color = f(const Color(0xFF3F7A6A)));
    for (var x = m % 5 - 65; x < b.breit + 60; x += 5) {
      c.drawLine(Offset(x, -hoch), Offset(x, 1), strich(f(const Color(0xFF34685A)), 0.3));
    }
    for (var y = -hoch + 5; y < 0; y += 5) {
      c.drawLine(Offset(-60, y), Offset(b.breit + 60, y), strich(f(const Color(0xFF34685A)), 0.3));
    }
    c.drawRect(Rect.fromLTRB(-60, -hoch - 1, b.breit + 60, -hoch), Paint()..color = f(creme));
    for (final (y, d) in [(-b.hoch + 13.0, 3.0), (-b.hoch + 17.6, 2.2)]) {
      c
        ..drawRect(Rect.fromLTRB(-60, y, b.breit + 60, y + d), Paint()..color = f(const Color(0xFFC0733E)))
        ..drawRect(Rect.fromLTRB(-60, y + 0.3, b.breit + 60, y + 0.9), Paint()..color = f(const Color(0xFFE9A86A)));
      for (var x = m % 22 - 66 + d * 3; x < b.breit + 60; x += 22) {
        c.drawRect(Rect.fromLTRB(x, y - 0.6, x + 2, y + d + 0.6), Paint()..color = f(const Color(0xFF8E4E2A)));
      }
    }
    for (var i = 0; i < 9; i++) {
      for (var x = m % 9 - 72; x < b.breit + 60; x += 9) {
        c.drawRect(Rect.fromLTRB(x + (i.isOdd ? 4.5 : 0), 1 + i * 3, x + (i.isOdd ? 9 : 4.5), 4 + i * 3), Paint()..color = f(const Color(0xFF8A5236)));
        c.drawRect(Rect.fromLTRB(x + (i.isOdd ? 0 : 4.5), 1 + i * 3, x + (i.isOdd ? 4.5 : 9), 4 + i * 3), Paint()..color = f(const Color(0xFFE6CFA4)));
      }
    }
    verlauf(c, Rect.fromLTRB(-60, 1, b.breit + 60, b.tief + 2), const [Color(0x00201418), Color(0xE6201418)]);
  }

  /// Die Tür zum Gießsaal, zu, mit der Mitte in [x]. Jemand hat einen kleinen Kranz daran gehängt.
  static void giesstuer(Canvas c, double x, double licht) {
    Color f(Color farbe) => mische(const Color(0xFF1C1626), farbe, 0.4 + 0.6 * licht);
    c
      ..drawRRect(RRect.fromLTRBAndCorners(x - 14, -38, x + 14, 1.6, topLeft: const Radius.circular(5), topRight: const Radius.circular(5)), Paint()..color = f(const Color(0xFF6A3A28)))
      ..drawRRect(RRect.fromLTRBAndCorners(x - 12, -36, x + 12, 1.6, topLeft: const Radius.circular(4), topRight: const Radius.circular(4)), Paint()..color = f(const Color(0xFF8E3F46)))
      ..drawLine(Offset(x, -36), Offset(x, 1.6), strich(const Color(0xFF3E1C22), 0.6));
    for (final v in const [-1.0, 1.0]) {
      c
        ..drawRRect(RRect.fromLTRBR(x + v * 6.2 - 4, -31, x + v * 6.2 + 4, -18, const Radius.circular(1)), strich(const Color(0xFF5E2A30), 0.7))
        ..drawRRect(RRect.fromLTRBR(x + v * 6.2 - 4, -14, x + v * 6.2 + 4, -2, const Radius.circular(1)), strich(const Color(0xFF5E2A30), 0.7))
        ..drawCircle(Offset(x + v * 1.9, -16), 0.8, Paint()..color = messing);
    }
    for (var i = 0; i < 16; i++) {
      final w = i * math.pi / 8;
      c.drawCircle(Offset(x + math.cos(w) * 3.6, -26 + math.sin(w) * 3.6), 1.25, Paint()..color = f(i.isEven ? const Color(0xFF3F7A4A) : const Color(0xFF2F6238)));
    }
    for (final w in const [0.6, 2.4, 4.1, 5.4]) {
      c.drawCircle(Offset(x + math.cos(w) * 3.6, -26 + math.sin(w) * 3.6), 0.5, Paint()..color = f(const Color(0xFFD94B4B)));
    }
    c
      ..drawPath(Path()..moveTo(x, -22.4)..lineTo(x - 2.4, -23.6)..lineTo(x - 2.4, -21.2)..close(), Paint()..color = f(rot))
      ..drawPath(Path()..moveTo(x, -22.4)..lineTo(x + 2.4, -23.6)..lineTo(x + 2.4, -21.2)..close(), Paint()..color = f(rot));
  }

  // ------------------------------------------------------------------ Von draußen

  /// Himmel, Fabrik und Tor, das Tor mit der Mitte in [x]. [nacht] macht es dunkel, [rauch] 0 lässt den Schornstein leer,
  /// [jemand] steht am Fenster im Giebel.
  static void fabrik(Canvas c, Buehne b, double x, double t, {double winkt = 0, double nacht = 0, double rauch = 1, bool tor = true, bool jemand = false}) {
    Color f0(Color x) => mische(x, const Color(0xFF1C2546), 0.62 * nacht);
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 2), [mische(const Color(0xFF8496AC), const Color(0xFF0C1226), nacht), mische(const Color(0xFFB4C0CC), const Color(0xFF232E52), nacht), mische(const Color(0xFFE2E2DE), const Color(0xFF3B4870), nacht)]);
    Jahr.zeile(c, b, 70 - x, hoch: 26, saat: 21, fern: 0.55 + 0.25 * nacht, dunst: mische(const Color(0xFFC3CDD6), const Color(0xFF232E52), nacht), schnee: 1 - 0.6 * nacht, licht: 0.4 + 0.3 * nacht);
    // Der Schornstein raucht Kringel.
    for (var i = 0; i < 7; i++) {
      final v = (t * 0.09 + i / 7) % 1, p = Offset(x + 25 - 26 * v + 2 * math.sin(v * 7 + i), -55 - 22 * v);
      c.drawCircle(p, 2 + 6 * v, Paint()..color = const Color(0xFFB98E6C).withValues(alpha: 0.42 * (1 - v) * rauch));
    }
    c
      ..drawPath(Path()..moveTo(x + 22, -30)..lineTo(x + 23, -54)..lineTo(x + 27, -54)..lineTo(x + 28, -30)..close(), Paint()..color = f0(const Color(0xFF7C4236)))
      ..drawRect(Rect.fromLTRB(x + 22.2, -55, x + 27.8, -53), Paint()..color = f0(flocke))
      ..drawRect(Rect.fromLTRB(x - 27, -33, x + 34, 0), Paint()..color = f0(const Color(0xFFA25E4C)))
      ..drawPath(Path()..moveTo(x - 29, -32.6)..lineTo(x - 22, -40)..lineTo(x + 30, -40)..lineTo(x + 36, -32.6)..close(), Paint()..color = f0(flocke));
    // Der Giebel in der Mitte. In Kapitel 1 steht dahinter jemand und winkt. Er glaubt, man bemerkt es nicht.
    c
      ..drawRect(Rect.fromLTRB(x - 8, -40, x + 8, -28), Paint()..color = f0(const Color(0xFFA25E4C)))
      ..drawPath(Path()..moveTo(x - 10, -39)..lineTo(x, -48)..lineTo(x + 10, -39)..close(), Paint()..color = f0(flocke))
      ..drawPath(Path()..moveTo(x - 6.6, -39)..lineTo(x, -45)..lineTo(x + 6.6, -39)..close(), Paint()..color = f0(const Color(0xFFA25E4C)));
    final f = Rect.fromLTRB(x - 3.6, -38.6, x + 3.6, -31);
    c
      ..drawRect(f.inflate(0.7), Paint()..color = f0(creme))
      ..drawRect(f, Paint()..color = warm);
    if (jemand) {
      c
      ..save()
      ..clipRect(f)
      ..drawOval(Rect.fromCenter(center: Offset(x - 0.6, -29.6), width: 6, height: 5.6), Paint()..color = const Color(0xFFF2EDE2))
      ..drawLine(Offset(x + 1.2, -31), Offset(x + 2.2 + 0.7 * math.sin(t * 7) * winkt, -35.4), strich(const Color(0xFFF2EDE2), 1))
      ..drawCircle(Offset(x + 2.2 + 0.7 * math.sin(t * 7) * winkt, -35.8), 0.7, Paint()..color = const Color(0xFFE8B99A))
      ..drawCircle(Offset(x - 0.6, -34.2), 1.8, Paint()..color = const Color(0xFFE8B99A))
      ..drawArc(Rect.fromCircle(center: Offset(x - 0.6, -34.2), radius: 1.7), 0.1, math.pi - 0.2, false, strich(const Color(0xFFFFFFFF), 0.9))
      ..restore();
    }
    c.drawLine(Offset(x, f.top), Offset(x, f.bottom), strich(creme, 0.35));
    for (var i = 0; i < 6; i++) {
      final fx = x - 23.6 + i * 9.4 + (i > 2 ? 3 : 0);
      if ((fx + 2.4 - x).abs() < 8) continue;
      for (final y in const [-28.0, -17.0]) {
        c
          ..drawRRect(RRect.fromLTRBAndCorners(fx, y, fx + 4.8, y + 7.6, topLeft: const Radius.circular(2.4), topRight: const Radius.circular(2.4)), Paint()..color = warm)
          ..drawLine(Offset(fx + 2.4, y), Offset(fx + 2.4, y + 7.6), strich(const Color(0xFF6A3B34), 0.35))
          ..drawLine(Offset(fx, y + 3.6), Offset(fx + 4.8, y + 3.6), strich(const Color(0xFF6A3B34), 0.35))
          ..drawRect(Rect.fromLTRB(fx - 0.5, y + 7.4, fx + 5.3, y + 8.3), Paint()..color = f0(flocke));
      }
    }
    Winter.boden(c, b, 20);
    if (nacht > 0) c.drawRect(Rect.fromLTRB(-60, 0.4, b.breit + 60, b.tief + 2), Paint()..color = const Color(0xFF1A2340).withValues(alpha: 0.42 * nacht));
    if (tor) gitter(c, x, b, nacht: nacht);
  }

  static void gitter(Canvas c, double x, Buehne b, {double nacht = 0}) {
    Color f0(Color x) => mische(x, const Color(0xFF1C2546), 0.62 * nacht);
    // Mauer links und rechts, mit Hauben aus Schnee.
    void mauer(double l, double r) {
      c.drawRect(Rect.fromLTRB(l, -13, r, 1.6), Paint()..color = f0(ziegel));
      for (var y = 0; y < 5; y++) {
        for (var k = l - (y.isOdd ? 2.4 : 0); k < r; k += 4.8) {
          c.drawRect(Rect.fromLTRB(math.max(l, k), -12.6 + y * 2.8, math.min(r, k + 4.4), -10.2 + y * 2.8), strich(const Color(0xFF733A30), 0.25));
        }
      }
      c.drawRRect(RRect.fromLTRBR(l - 0.4, -15, r + 0.4, -12.4, const Radius.circular(1.2)), Paint()..color = f0(flocke));
    }

    mauer(-61, x - 14);
    mauer(x + 14, b.breit + 61);
    // Der Bogen mit dem Namen.
    c
      ..drawPath(Path()..moveTo(x - 12, -24)..quadraticBezierTo(x, -35, x + 12, -24), strich(eisen, 1))
      ..drawPath(Path()..moveTo(x - 12, -21)..quadraticBezierTo(x, -30, x + 12, -21), strich(eisen, 0.7))
      ..drawPath(Path()..moveTo(x - 11, -24.6)..quadraticBezierTo(x, -36.6, x + 11, -24.6)..quadraticBezierTo(x, -34.4, x - 11, -24.6)..close(), Paint()..color = f0(flocke));
    const name = 'HIMMELREICH';
    for (var i = 0; i < name.length; i++) {
      final q = 0.13 + 0.74 * (i + 0.5) / name.length, p = Offset(x - 12 + 24 * q, -22.4 - 20 * q * (1 - q));
      schreibe(c, name[i], p, gross: 2.7, farbe: const Color(0xFFE2B765), stil: titel, winkel: (q - 0.5) * 1.1);
    }
    // Zwei Flügel aus Stäben, mit je einem Herz aus Schmiedeeisen, das auch eine Kakaobohne sein kann.
    for (final v in const [-1.0, 1.0]) {
      for (var i = 0; i < 6; i++) {
        final sx = x + v * (0.8 + i * 2);
        c
          ..drawLine(Offset(sx, 1.2), Offset(sx, -18 - 1.6 * (5 - i) * 0.4), strich(eisen, 0.6))
          ..drawPath(Path()..moveTo(sx - 0.7, -18 - 0.64 * (5 - i))..lineTo(sx, -20 - 0.64 * (5 - i))..lineTo(sx + 0.7, -18 - 0.64 * (5 - i))..close(), Paint()..color = eisen);
      }
      c
        ..drawLine(Offset(x + v * 0.6, -3), Offset(x + v * 11.4, -3), strich(eisen, 0.9))
        ..drawLine(Offset(x + v * 0.6, -15), Offset(x + v * 11.4, -15), strich(eisen, 0.9))
        ..drawOval(Rect.fromCenter(center: Offset(x + v * 6, -9), width: 5.4, height: 7.4), Paint()..color = f0(const Color(0xFF7C5A2E)))
        ..drawPath(Path()..moveTo(x + v * 6, -12.4)..quadraticBezierTo(x + v * 6 + 1.4, -9, x + v * 6, -5.6), strich(const Color(0xFFE2B765), 0.5))
        ..drawRect(Rect.fromLTRB(x + v * 13 - 1.9, -23, x + v * 13 + 1.9, 1.8), Paint()..color = f0(ziegel))
        ..drawRect(Rect.fromLTRB(x + v * 13 - 2.6, -24, x + v * 13 + 2.6, -22.4), Paint()..color = f0(const Color(0xFFD9CBB0)))
        ..drawPath(Path()..moveTo(x + v * 13 - 2.8, -23.8)..quadraticBezierTo(x + v * 13, -28.4, x + v * 13 + 2.8, -23.8)..close(), Paint()..color = f0(flocke));
    }
  }
}
