import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'garten.dart';
import 'haus.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Abendfrieden, Sonntag, acht Uhr: Spatzen ohne Genehmigung, Butter bis zum leeren Stuhl, ein Blick und eine Tomate, die
/// alle Blätter hängen lässt.
class AnkunftGiessenNichtVergessen extends Ankunftsbild {
  AnkunftGiessenNichtVergessen(super.look);

  static const _butter = 1, _blick = 2, _tomate = 3;

  @override
  List<String> get atmo => const ['atmo_gartenfrueh', 'atmo_gartenfrueh', 'atmo_gartenfrueh', 'atmo_garten'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af7_spatzen, Icons.water_outlined, mal: 3, ab: 1, pause: 0.6, klang: (n) {
      if (n != 2) Klang.instanz.einmal('szene_spatzenbad', laut: 0.8);
      if (n == 2) Klang.instanz.spiele('hand_platsch', varianten: 1, laut: 0.3, tonhoehe: 1.3);
      Klang.instanz.spiele('sache_vogel', varianten: 1, laut: 0.4, tonhoehe: 0.94 + 0.08 * n, nach: const Duration(milliseconds: 200));
    })),
    Augenblick(zeile: 1, nach: 2.8, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_af7_butter, Icons.breakfast_dining_outlined, dauer: 4, weg: 0.8, ab: 1.6, klang: (n) {
      if (n == 1) Klang.instanz.einmal('szene_butterreise', laut: 0.8);
      if (n == 20) Klang.instanz.spiele('ding_tasse', varianten: 1, laut: 0.4, tonhoehe: 0.8);
    })),
    Augenblick(zeile: 2, nach: 1.6, tat: Tat.halten((l) => l.ankunft_af7_folgen, Icons.visibility_outlined, dauer: 4, ab: 1.6, klang: (n) {
      if (n == 18) Klang.instanz.spiele('hand_porzellan', varianten: 1, laut: 0.3, tonhoehe: 0.8);
    })),
    Augenblick(zeile: 3, nach: 2.8, tat: Tat.ziehen((l) => l.ankunft_af7_blatt, Icons.spa_outlined, richtung: AxisDirection.up, dauer: 1.8, weg: 0.4, ab: 0.6, klang: (n) {
      if (n == 3) Klang.instanz.einmal('szene_tomateschlapp', laut: 0.9);
      if (n == 20) Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.35, tonhoehe: 1.4, nach: const Duration(milliseconds: 700));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = a.i == 0 ? buehne(c, s, sicht: 62, boden: 0.5, bodenSchmal: 0.4) : buehne(c, s, sicht: 62);
    switch (a.i) {
      case _butter:
        _maleTafel(c, b, a);
      case _blick:
        _maleBlick(c, b, a);
      case _tomate:
        _maleTomate(c, b, a);
      default:
        _maleSpatzen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Ganz ohne Genehmigung

  void _maleSpatzen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Garten.tag(c, b, m - 30, t);
    // Die große Pfütze, darin der Himmel.
    final px = m - (weit ? 24 : 2), py = weit ? 11.0 : 14.0, pb = weit ? 74.0 : 52.0;
    c
      ..drawOval(Rect.fromCenter(center: Offset(px, py), width: pb + 3, height: 14.6), Paint()..color = const Color(0xFF6A8A4A))
      ..drawOval(Rect.fromCenter(center: Offset(px, py), width: pb, height: 13), Paint()..color = const Color(0xFF7CC4EE))
      ..drawOval(Rect.fromCenter(center: Offset(px + 6, py + 2), width: pb * 0.5, height: 5), Paint()..color = const Color(0xFFBCE4F7));
    final bad = n > 0 ? stoss(da, 0.7) : 0.0;
    for (final (i, o) in const [Offset(-20, -1), Offset(-8, 3), Offset(4, -2), Offset(15, 2), Offset(23, -1.6)].indexed) {
      final q = Offset(px + o.dx * (weit ? 1.15 : 0.86), py + o.dy), dran = n > 0 && (i % 3 == (n - 1) % 3 || n >= 3), huepft = (t * 0.8 + i * 0.37) % 1 < 0.2 ? math.sin(((t * 0.8 + i * 0.37) % 1) / 0.2 * math.pi) : 0.0;
      for (var k = 0; k < 2; k++) {
        final z = (t * 0.6 + i * 0.3 + k * 0.5) % 1;
        c.drawOval(Rect.fromCenter(center: q, width: 6 + 8 * z, height: 1.8 + 2.4 * z), strich(Colors.white.withValues(alpha: 0.6 * (1 - z)), 0.35));
      }
      Garten.spatz(c, q + Offset(0, -2.2 * huepft), t + i, links: i.isOdd, spritzt: dran ? bad : 0.25 * stoss((t * 0.7 + i * 0.4) % 2, 0.5), g: weit ? 1.35 : 1.3);
      if (dran && bad > 0) {
        for (var k = 0; k < 7; k++) {
          final z = da / 0.8, w = -math.pi * (0.12 + 0.76 * k / 6);
          if (z < 1) c.drawCircle(q + Offset(math.cos(w) * 11 * z, math.sin(w) * 15 * z + 13 * z * z - 2), 0.7 * (1 - 0.5 * z), Paint()..color = const Color(0xFFE2F4FF));
        }
      }
    }
    // Halms Formular, wie es gewesen wäre. Drei Kästchen, drei Pfotenabdrücke.
    final auf = sanft(a.her(0), 0.6, 1.1), fx = weit ? m + 46 : m + 8, fy = weit ? -20.0 : -38.0;
    if (auf > 0) {
      Burg.gedanke(c, Offset(fx, fy), weit ? 34 : 30, weit ? 34 : 32, Offset(px + 14, py - 7), auf, farbe: const Color(0xF2FFFFFF));
      c
        ..save()
        ..translate(fx, fy)
        ..scale(auf)
        ..rotate(0.04)
        ..drawRect(const Rect.fromLTRB(-9.4, -12, 9.4, 12), Paint()..color = const Color(0xFFDCE8C2))
        ..drawRect(const Rect.fromLTRB(-9.4, -12, 9.4, -9.4), Paint()..color = const Color(0xFF6D7A4E))
        ..drawOval(const Rect.fromLTRB(-7, -8, -2, -5), strich(const Color(0xFF6D7A4E), 0.5));
      for (var i = 0; i < 3; i++) {
        final y = -2.6 + 4.8 * i;
        c.drawRect(Rect.fromLTRB(-7.4, y - 1.4, -4.6, y + 1.4), strich(const Color(0xFF6D7A4E), 0.45));
        Burg.zeile(c, Offset(-3, y), 10.4 - 2.0 * i, const Color(0xFF8A946A), saat: i, d: 0.45);
        if (n > i) {
          final w = n == i + 1 ? sanft(da, 0.2, 0.45) : 1.0, o = Offset(-6, y);
          for (final v in const [-0.7, 0.0, 0.7]) {
            c.drawLine(o + const Offset(0, 1), o + Offset(v * 1.8 * w, -1.7 * w), strich(Garten.rot, 0.5));
          }
          c.drawLine(o + const Offset(0, 1), o + Offset(0, 1 + 1 * w), strich(Garten.rot, 0.5));
        }
      }
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Der Stuhl am Kopfende

  /// Ein Brötchen.
  static void _broetchen(Canvas c, Offset o) => c
    ..drawOval(Rect.fromCenter(center: o, width: 3.6, height: 2.6), Paint()..color = const Color(0xFFD99A4E))
    ..drawLine(o + const Offset(-1, -0.4), o + const Offset(1, -0.6), strich(const Color(0xFFF2CF94), 0.5));

  void _maleTafel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.94), m = b.breit / 2, t = a.zeit, p = a.anteil(_butter), f = a.fertigHer(_butter);
    Garten.tag(c, b, m - 20, t);
    for (var i = 0; i < 9; i++) {
      final x = -8 + (b.breit + 16) * i / 8;
      c.drawPath(Path()..moveTo(x - 6, -41)..lineTo(x + 2, -41)..lineTo(x - 2, -35)..close(), Paint()..color = Garten.bunt[i % 5]);
    }
    c.drawLine(Offset(-8, -41), Offset(b.breit + 8, -41), strich(const Color(0xFFF7EFD9), 0.4));
    final l = weit ? m - 58 : m - 29, r = weit ? m + 46 : m + 19, ende = r + (weit ? 10 : 7.4);
    // Alle in einer Reihe hinter der Tafel, die Butter wandert von links nach rechts.
    final leute = weit ? [Garten.hannes, Garten.hilde, Garten.walter, Garten.gisela, Garten.tarek, Garten.swantje, Garten.ruediger, Garten.jutta] : [Garten.hannes, Garten.hilde, Garten.walter, Garten.gisela, Garten.tarek], n = leute.length, d = (r - l) / n, bx = l + d * 0.4 + (ende - 6 - l - d * 0.4) * p;
    for (final (i, wer) in leute.indexed) {
      final x = l + d * (i + 0.42), nah = (1 - ((bx - x).abs() / d)).clamp(0.0, 1.0);
      wer.male(c, Offset(x, 1), zeit: t + i, links: bx < x - 1, licht: 1, nickt: 0.06 + 0.12 * nah, schatten: false, hand: Offset.lerp(const Offset(4.4, -13.4), const Offset(7, -14.4), nah)!, andere: const Offset(3.6, -13.6));
    }
    // Der Stuhl am Ende. Davor ein Gedeck.
    Haus.stuhl(c, ende + 5, links: true, boden: 3.6);
    c
      ..drawPath(Path()..moveTo(l - 3, -11.6)..lineTo(ende, -11.6)..lineTo(ende + 1, -4)..lineTo(l - 4, -4)..close(), Paint()..color = const Color(0xFFFDF8EA))
      ..drawRect(Rect.fromLTRB(l - 3, -12.4, ende, -11.2), Paint()..color = Colors.white);
    for (var i = 0; i < 40; i++) {
      final x = l - 2 + (ende - l) * i / 39;
      if (i.isEven) c.drawRect(Rect.fromLTRB(x, -7.4, x + (ende - l) / 39, -6), Paint()..color = const Color(0x99E85D75));
    }
    for (final x in [l + 4, (l + ende) / 2, ende - 5]) {
      c.drawLine(Offset(x, -4), Offset(x - 1.4, 4), strich(const Color(0xFF9A7040), 1.2));
    }
    for (var i = 0; i < n; i++) {
      final x = l + d * (i + 0.42) + d * 0.32;
      if (i.isEven) {
        _broetchen(c, Offset(x, -13.4));
      } else {
        c
          ..drawRRect(RRect.fromLTRBR(x - 1.2, -15.6, x + 1.2, -12.4, const Radius.circular(0.4)), Paint()..color = Garten.bunt[i % 5])
          ..drawArc(Rect.fromLTRB(x + 0.6, -15, x + 2.4, -13.2), -1.4, 2.8, false, strich(Garten.bunt[i % 5], 0.5));
      }
    }
    // Der Brotkorb von Hannes, noch warm.
    final kx = l + d * 0.9;
    c.drawPath(Path()..moveTo(kx - 4.6, -15.4)..lineTo(kx + 4.6, -15.4)..lineTo(kx + 3.4, -12.2)..lineTo(kx - 3.4, -12.2)..close(), Paint()..color = const Color(0xFFC79A5E));
    for (final (dx, dy) in const [(-2.6, -16.4), (0.4, -17.0), (3.0, -16.4)]) {
      _broetchen(c, Offset(kx + dx, dy));
    }
    // Teller, Messer, Tasse vor dem leeren Stuhl. Daneben liegt ein Zollstock als Lineal für das Besteck.
    final gx = ende - 4.0, still = f > 0 ? sanft(f, 0.2, 1) : 0.0;
    schein(c, Offset(ende + 3, -14), 17, const Color(0xFFFFF3C4), 0.6 * still);
    c
      ..drawOval(Rect.fromCenter(center: Offset(gx, -12.5), width: 6.4, height: 1.5), Paint()..color = const Color(0xFFD9E6EA))
      ..drawOval(Rect.fromCenter(center: Offset(gx, -12.7), width: 4, height: 0.9), Paint()..color = Colors.white)
      ..drawLine(Offset(gx + 3.6, -12.4), Offset(gx + 5.4, -12.9), strich(const Color(0xFF8E98B0), 0.4));
    // Die Butter, auf einem blauen Teller.
    final hoch = 1.6 * math.sin((p * n * math.pi)).abs() * (p < 0.99 ? 1 : 0), o = Offset(bx, -13 - hoch);
    c
      ..drawOval(Rect.fromCenter(center: o + const Offset(0, 0.4), width: 7, height: 1.5), Paint()..color = const Color(0xFF4F8FC4))
      ..drawRRect(RRect.fromLTRBR(o.dx - 2.4, o.dy - 2.8, o.dx + 2.4, o.dy, const Radius.circular(0.4)), Paint()..color = const Color(0xFFFFE27A))
      ..drawRect(Rect.fromLTRB(o.dx - 2.4, o.dy - 2.8, o.dx + 2.4, o.dy - 2), Paint()..color = const Color(0xFFFFF0A8));
    c.restore();
  }

  // ------------------------------------------------------------------ Wohin sie sieht

  void _maleBlick(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_blick), b = Villa.naeher(c, b0, weit ? 1.2 : 1.04), m = b.breit / 2, t = a.zeit, weg = (weit ? 64.0 : 62.0) * p;
    c.translate(-weg, 0);
    Garten.tag(c, (e: b.e, y0: b.y0, breit: b.breit + 90, hoch: b.hoch, tief: b.tief), m - 30, t);
    // Tafelende: Rüdiger und Jutta nebeneinander.
    final jx = weit ? m + 2 : m + 4, zx = jx + (weit ? 62 : 52);
    Garten.ruediger.male(c, Offset(jx - 14, 1.6), zeit: t, licht: 1, nickt: 0.12, schatten: false, hand: const Offset(5, -13.4), andere: const Offset(4, -13.6));
    Garten.jutta.male(c, Offset(jx, 1.6), zeit: t, licht: 1, nickt: 0.1 + 0.06 * p, schatten: false, hand: const Offset(4.4, -13.6), andere: const Offset(3.8, -13.8), amKopf: (c) {
      // Nasse Haare: zwei Strähnen und ein Tropfen.
      c
        ..drawPath(Path()..moveTo(-1.8, 0.6)..quadraticBezierTo(-2.6, 2.4, -2, 4), strich(const Color(0xFF96421F), 0.8))
        ..drawPath(Path()..moveTo(-0.6, 0.8)..quadraticBezierTo(-1.2, 2.4, -0.8, 3.4), strich(const Color(0xFF96421F), 0.6));
      final z = (t * 0.5) % 1;
      c.drawCircle(Offset(-2, 4 + 9 * z * z), 0.45, Paint()..color = const Color(0xFFBFE6F7).withValues(alpha: 1 - z));
    });
    final l = weit ? m - 70 : m - 34;
    c
      ..drawPath(Path()..moveTo(l, -11.6)..lineTo(jx + 9, -11.6)..lineTo(jx + 10, -3)..lineTo(l, -3)..close(), Paint()..color = const Color(0xFFFDF8EA))
      ..drawRect(Rect.fromLTRB(l, -12.4, jx + 9, -11.2), Paint()..color = Colors.white);
    for (var x = l; x < jx + 7; x += 5) {
      c.drawRect(Rect.fromLTRB(x, -7, x + 2.6, -5.6), Paint()..color = const Color(0x99E85D75));
    }
    c
      ..drawLine(Offset(jx + 5, -3), Offset(jx + 6, 4), strich(const Color(0xFF9A7040), 1.2))
      ..drawOval(Rect.fromCenter(center: Offset(jx + 4, -12.6), width: 6, height: 1.4), Paint()..color = const Color(0xFFD9E6EA));
    _broetchen(c, Offset(jx + 4, -13.8));
    _broetchen(c, Offset(jx - 9, -13.4));
    // Dein Klappstuhl, und daneben der kleine Topf.
    c
      ..drawLine(Offset(zx + 9, -8), Offset(zx + 19, 4.4), strich(const Color(0xFFB98A54), 1))
      ..drawLine(Offset(zx + 19, -8), Offset(zx + 9, 4.4), strich(const Color(0xFFC79A62), 1))
      ..drawRect(Rect.fromLTRB(zx + 8, -8.8, zx + 20, -7.2), Paint()..color = const Color(0xFFE2553C))
      ..drawLine(Offset(zx + 19, -8), Offset(zx + 22, -20), strich(const Color(0xFFB98A54), 1))
      ..drawRect(Rect.fromLTRB(zx + 20, -20, zx + 23, -13), Paint()..color = const Color(0xFFE2553C));
    c.drawOval(Rect.fromCenter(center: Offset(zx, 4.8), width: 12, height: 1.8), Paint()..color = const Color(0x44203010));
    Garten.tomate(c, Offset(zx, 4.6), t, hoch: 13, haengt: 0.95, topf: true, fruechte: 1);
    // Der Blick, ein Punkt nach dem anderen.
    final von = Offset(jx + 5, -21), hin = Offset(zx - 5, -9);
    for (var i = 0; i < 14; i++) {
      final w = i / 13, an = sanft(p, w * 0.8, w * 0.8 + 0.1);
      if (an <= 0) continue;
      final o = Offset.lerp(von, hin, w)! - Offset(0, 12 * w * (1 - w));
      c.drawCircle(o, 0.8 * an, Paint()..color = Colors.white.withValues(alpha: 0.95));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Alle Blätter

  void _maleTomate(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_tomate), f = a.fertigHer(_tomate);
    Garten.tag(c, b, m - 34, t);
    c.drawRect(Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, b.tief + 2), Paint()..color = const Color(0x22FFF6D0));
    // Losgelassen fällt das Blatt wieder herunter und wippt nach.
    final los = f > 0.35 ? f - 0.35 : -1.0, hebt = los < 0 ? p : math.max(0.0, math.cos(los * 7) * math.exp(-los * 2.6)) * 0.5, g = weit ? 2.05 : 1.9, o = Offset(m - (weit ? 6 : 4), 9);
    c.drawOval(Rect.fromCenter(center: o, width: 30, height: 4), Paint()..color = const Color(0x55203010));
    // Ein Etikett am Topf: ein Kreuz im Kalenderkästchen fehlt.
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    Garten.tomate(c, Offset.zero, t, hoch: 17, haengt: 1, neigt: 0.3, topf: true, fruechte: 1);
    // Ein Gesicht hat sie nicht, aber einen Buckel. Und dieses eine Blatt.
    const blatt = Color(0xFF7E9A4C);
    final von = const Offset(0.8, -15.4), hin = Offset(9.4, -9.6 - 6.6 * hebt);
    c.drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(5.6, -18.6 - 1.6 * hebt, hin.dx, hin.dy), strich(const Color(0xFF7A8A44), 0.6));
    for (final (q, r) in const [(0.5, 1.7), (0.78, 2.0), (1.0, 2.5)]) {
      final w = Offset.lerp(von, hin, q)! + Offset(0, -3.0 * q * (1 - q));
      c
        ..save()
        ..translate(w.dx, w.dy)
        ..rotate(1.2 - 1.2 * hebt)
        ..drawPath(Path()..moveTo(-r * 0.4, 0)..quadraticBezierTo(r * 0.8, -r, r * 2, 0)..quadraticBezierTo(r * 0.8, r, -r * 0.4, 0)..close(), Paint()..color = blatt)
        ..drawLine(Offset(-r * 0.2, 0), Offset(r * 1.6, 0), strich(const Color(0xFFB9C98A), 0.25))
        ..restore();
    }
    c.restore();
    // Dein Finger, sehr vorsichtig.
    if (los < 0.5) {
      final weg = los < 0 ? 0.0 : sanft(los, 0, 0.5), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), h = o + Offset(12.6 * g, (-8.4 - 6.6 * p) * g) + Offset(20 * weg, 22 * weg) + Offset(6, 8) * (1 - sanft(a.her(_tomate), 0.2, 0.8));
      c
        ..drawLine(h + const Offset(14, 12), h + const Offset(48, 40), strich(mantel, 12))
        ..drawOval(Rect.fromCenter(center: h + const Offset(9.6, 7.4), width: 13, height: 11), Paint()..color = haut)
        ..drawLine(h + const Offset(6, 4), h + const Offset(-1.6, 0.8), strich(haut, 3.4));
    }
    if (weit) {
      // Und du schaust zu, mit dem Hut in der Hand.
      c
        ..save()
        ..translate(m - 48, 7);
      _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.16, hand: const Offset(3.4, -13), hutDafuer: (_) {}, inDerHand: (c) {
        c
          ..save()
          ..translate(1, 1.6)
          ..rotate(0.4);
        Garten.strohhut(c);
        c.restore();
      });
      Garten.stiefel(c);
      c.restore();
    }
    c.restore();
  }
}
