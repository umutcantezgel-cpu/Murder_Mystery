import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, vier Uhr früh: ein Wort auf deiner Wange, Zugluft, eine Decke, die zu ordentlich gefaltet ist, und eine Lücke
/// in der Reihe der Schuhe.
class AnkunftLinkerStiefel extends Ankunftsbild {
  AnkunftLinkerStiefel(super.look);

  static const _kalt = 1, _decke = 2, _weg = 3;

  @override
  List<String> get atmo => const ['atmo_burgnacht', 'atmo_wind', 'atmo_burgnacht', 'atmo_wind'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, tat: Tat.tippen((l) => l.ankunft_gw7_aufwachen, Icons.visibility_outlined, mal: 3, ab: 1, pause: 0.7, klang: (n) => Klang.instanz.spiele(n == 3 ? 'eigen_raeusper' : 'regung_stoff', varianten: 1, laut: 0.4))),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, klang: () {
      Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.4);
      Klang.instanz.einmal('szene_zugluft', laut: 0.9, nach: const Duration(milliseconds: 400));
    }, tat: Tat.wischen((l) => l.ankunft_gw7_reiben, Icons.back_hand_outlined, mal: 4, ab: 0.8, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.45, tonhoehe: 1 + 0.02 * n);
    })),
    Augenblick(zeile: 2, nach: 2.2, schnitt: true, tat: Tat.halten((l) => l.ankunft_gw7_schleichen, Icons.directions_walk_rounded, dauer: 4.6, ab: 0.8, klang: (n) {
      if (n % 4 == 2) Klang.instanz.spiele('gang_socke', varianten: 4, laut: 0.4);
    })),
    Augenblick(zeile: 3, nach: 2.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_gw7_zaehlen, Icons.format_list_numbered_rounded, mal: 5, ab: 0.8, pause: 0.5, klang: (n) {
      if (n < 5) Klang.instanz.spiele('gang_leder', varianten: 4, laut: 0.45, tonhoehe: 0.9 + 0.08 * n);
      if (n == 5) Klang.instanz.spiele('tau', varianten: 1, laut: 0.7);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _kalt:
        _maleKalt(c, b, a);
      case _decke:
        _maleDecke(c, b, a);
      case _weg:
        _maleWeg(c, b, a);
      default:
        _maleWange(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Spiegelverkehrt

  void _maleWange(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.3), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, y = weit ? -25.0 : -19.0;
    Burg.raum(c, b, m + 21, t, an: 0.34, kerzen: 0.4);
    schein(c, Offset(m - 26, -14), 40, const Color(0xFFFF9A40), 0.26);
    final wach = n == 0 ? 0.0 : (n - 1 + sanft(da, 0, 0.3)) / 3, ruck = n > 0 ? stoss(da, 0.3) : 0.0, faellt = n < 3 ? 2.2 * (1 - wach) + 0.5 * math.sin(t * 1.3) * (1 - wach) : 0.0;
    c
      ..save()
      ..translate(0, faellt - 1.4 * ruck);
    Nachtzug.gesicht(c, Offset(m, y), look, t, g: 1.04, zu: n >= 3 ? math.max((t % 3.6) < 0.13 ? 1 : 0, 0.12) : (1 - 0.62 * wach + 0.1 * math.sin(t * 2)).clamp(0.0, 1.0), rot: 0.2);
    // Das Wort aus dem Notizbuch, rückwärts, quer über die Wange.
    c
      ..save()
      ..translate(m + 4.6, y + 6.2)
      ..rotate(-0.3)
      ..scale(-1, 1);
    schreibe(c, zitat(0), Offset.zero, gross: 3.3, farbe: const Color(0xFF26345E), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand), alpha: 0.88);
    c
      ..restore()
      ..restore();
    // Und das Notizbuch, in dem es richtig herum steht.
    final ny = y + 27.5, nb = weit ? 17.0 : 16.0;
    c
      ..save()
      ..translate(m, ny)
      ..drawPath(Path()..moveTo(-nb - 1.4, 7)..lineTo(-nb + 2, -4.4)..lineTo(nb - 2, -4.4)..lineTo(nb + 1.4, 7)..close(), Paint()..color = const Color(0xFF2A2036))
      ..drawPath(Path()..moveTo(-nb, 6)..lineTo(-nb + 3, -4)..lineTo(0, -3.4)..lineTo(0, 6.4)..close(), Paint()..color = const Color(0xFFF6ECD4))
      ..drawPath(Path()..moveTo(nb, 6)..lineTo(nb - 3, -4)..lineTo(0, -3.4)..lineTo(0, 6.4)..close(), Paint()..color = const Color(0xFFFFF8E6));
    for (var i = 0; i < 3; i++) {
      Burg.zeile(c, Offset(-nb + 3.4 - 0.6 * i, -1.6 + 2.6 * i), 10, const Color(0xFF38405E), saat: i, d: 0.45);
    }
    schreibe(c, zitat(0), const Offset(8, 1.4), gross: 3, farbe: const Color(0xFF26345E), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Irgendwo stand gerade eine Tür offen

  void _maleKalt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.94), m = b.breit / 2, t = a.zeit, p = a.anteil(_kalt), her = a.her(_kalt), offen = 0.34 * (1 - sanft(her, 0.6, 1.3)), zug = 0.35 + 0.65 * (1 - sanft(her, 1, 3)), kx = m + (weit ? 40 : 18), dx = m - (weit ? 10 : 9);
    Burg.raum(c, b, kx - 21, t, an: 0.36, kerzen: 0.8, zug: -zug);
    Burg.kellerhals(c, kx, t, offen: offen);
    // Kalte Luft kriecht über den Boden.
    for (var i = 0; i < 5; i++) {
      final y = 1.6 + 1.9 * i, w = (t * 0.16 + i * 0.23) % 1, x = kx - 10 - 74 * w;
      c.drawPath(glatt([for (var k = 0; k <= 8; k++) Offset(x + 3.0 * k, y + 0.7 * math.sin(k * 0.9 + t * 2 + i))]), strich(Burg.kalt.withValues(alpha: 0.55 * math.sin(w * math.pi) * zug), 0.6));
    }
    for (var i = 0; i < 16; i++) {
      final w = (t * (0.1 + 0.08 * wuerfel(i)) + wuerfel(i + 40)) % 1, o = Offset(kx - 6 - (weit ? 70 : 40) * w, -9 * (1 - w) * (0.4 + wuerfel(i + 9)) + 4 * w + math.sin(t * 2 + i));
      c.drawCircle(o, 0.45, Paint()..color = Colors.white.withValues(alpha: 0.85 * math.sin(w * math.pi) * (0.3 + 0.7 * zug)));
    }
    Burg.kiste(c, dx, y: 3.8);
    final reibt = a.tempo > 0 || p < 1 ? math.sin(p * 40) : 0.0, friert = (1 - p) * 0.05 * math.sin(t * 26);
    c
      ..save()
      ..translate(dx + friert * 4, 3.2);
    _du.sitze(c, licht: 0.9, zeit: t, beugt: 0.1 - 0.06 * p, nickt: 0.12 - 0.14 * p, hand: Offset(7.4 + 0.5 * reibt, -16.4 - 0.9 * reibt), andere: Offset(7.6 - 0.5 * reibt, -16 + 0.9 * reibt));
    c.restore();
    // Atemwolken, und langsam wird es zwischen den Händen warm.
    final z = (t * 0.45) % 1;
    c.drawOval(Rect.fromCenter(center: Offset(dx + 6 + 5 * z, -23 - 2 * z), width: 2 + 5 * z, height: 1.4 + 3 * z), Paint()..color = Colors.white.withValues(alpha: 0.4 * math.sin(z * math.pi) * (1 - 0.6 * p)));
    schein(c, Offset(dx + 8, -13.4), 9, Burg.warm, 0.6 * p);
    c.restore();
  }

  // ------------------------------------------------------------------ So faltet man eine Decke, wenn man sie zurückgibt

  void _maleDecke(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(_decke), f = a.fertigHer(_decke), kx = m + (weit ? 34 : 14);
    Burg.raum(c, b, kx, t, an: 0.36, kerzen: 0.3);
    Burg.kamin(c, kx, t, glut: 0.16 + 0.04 * math.sin(t));
    // Lejla schläft an die Kiste gelehnt, neben ihr der leere Platz.
    final lx = kx - (weit ? 22 : 0), ly = weit ? 3.6 : 7.0, qx = weit ? lx - 13.6 : lx - 12.4;
    Burg.bank(c, qx - 7, lx + 7, y: ly + 0.4);
    Burg.lejla.sitze(c, Offset(lx, ly), zeit: t, licht: 0.88, nickt: 0.34 + 0.03 * math.sin(t * 1.3), beugt: 0.1, augenZu: true, hand: const Offset(5, -12.6), andere: const Offset(4.4, -12.4));
    Burg.umhang(c, Offset(lx, ly + 0.4), Burg.decken[5], g: 0.94);
    for (var i = 0; i < 2; i++) {
      final z = (t * 0.24 + i * 0.5) % 1, o = Offset(lx + 3 + 3 * z, ly - 26 - 8 * z), g = 0.8 + 0.9 * z;
      c.drawPath(Path()..moveTo(o.dx - g, o.dy - g)..lineTo(o.dx + g, o.dy - g)..lineTo(o.dx - g, o.dy + g)..lineTo(o.dx + g, o.dy + g), strich(Burg.creme.withValues(alpha: 0.7 * math.sin(z * math.pi)), 0.45));
    }
    // Ecke auf Ecke.
    final top = ly - 5.8;
    schein(c, Offset(qx, top - 3), 11, Burg.creme, 0.15 + 0.35 * p);
    for (var i = 0; i < 4; i++) {
      final y = top - 1.5 * i;
      c
        ..drawRRect(RRect.fromLTRBR(qx - 5, y - 1.4, qx + 5, y, const Radius.circular(0.6)), Paint()..color = mische(Burg.decken[1], Colors.white, 0.1 * (i % 2)))
        ..drawArc(Rect.fromLTRB(qx + 3.8, y - 1.4, qx + 5.4, y), -math.pi / 2, math.pi, false, strich(const Color(0xFF2A5640), 0.35));
      for (var k = 0; k < 3; k++) {
        c.drawLine(Offset(qx - 3 + 3.0 * k, y - 1.2), Offset(qx - 3 + 3.0 * k, y - 0.2), strich(const Color(0x55F7EFDE), 0.6));
      }
    }
    if (f > 0) {
      for (final (i, (ex, ey)) in const [(-5.4, -6.4), (5.4, -6.4), (5.4, 0.4), (-5.4, 0.4)].indexed) {
        final w = sanft(f, 0.12 * i, 0.12 * i + 0.3), sx = ex < 0 ? -1.0 : 1.0, sy = ey < 0 ? -1.0 : 1.0, e = Offset(qx + ex + sx, top + ey + sy);
        c.drawPath(Path()..moveTo(e.dx - sx * 2.6, e.dy)..lineTo(e.dx, e.dy)..lineTo(e.dx, e.dy - sy * 2), strich(Burg.warm.withValues(alpha: w), 0.6));
      }
    }
    // Auf Strümpfen, damit keiner aufwacht.
    final von = weit ? m - 62 : m - 27, bis = qx - (weit ? 15 : 11), x = von + (bis - von) * p, geht = p > 0.01 && p < 0.99 ? 0.7 : 0.0;
    c
      ..save()
      ..translate(x, ly + 1.6);
    _du.male(c, weg: x, tempo: geht, licht: 0.9, zeit: t, beugt: 0.14 * (geht > 0 ? 1 : 0.8), nickt: 0.1 * sanft(p, 0.8, 1), hand: geht > 0 ? Offset(5.4, -18 + math.sin(x * 0.4)) : const Offset(4.4, -15), andere: geht > 0 ? Offset(3.6, -17 - math.sin(x * 0.4)) : const Offset(2, -12.4));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Und ihre Stiefel auch

  void _maleWeg(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.0), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Burg.raum(c, b, m, t, an: 0.34, kerzen: 0.2);
    // Der Rost vor dem Kamin, dahinter Glut.
    schein(c, Offset(m, -4), 46, const Color(0xFFFF8A3C), 0.42 + 0.04 * math.sin(t * 3));
    final d = weit ? 21.0 : 12.2, g = weit ? 1.24 : 0.86, y = weit ? 1.0 : 0.0;
    c
      ..drawRect(Rect.fromLTRB(m - 2.7 * d, y, m + 2.7 * d, y + 1.4), Paint()..color = const Color(0xFF22222E))
      ..drawRect(Rect.fromLTRB(m - 2.7 * d, y + 1.4, m + 2.7 * d, y + 2), Paint()..color = const Color(0xFFB4562E));
    const farben = [Color(0xFF7A4A34), Color(0xFF3A4668), Color(0xFF8A3A46), Color(0xFF000000), Color(0xFF55603A)];
    // Vier Paare und eine Lücke. Man zählt darüber hinweg und muss noch einmal zurück.
    const reihe = [0, 1, 2, 4, 3];
    for (var i = 0; i < 5; i++) {
      final platz = reihe[i], x = m + (platz - 2) * d, dran = n == i + 1, huepft = dran && platz != 3 ? 2.6 * stoss(da, 0.4) : 0.0;
      if (platz == 3) {
        // Zwei nasse Abdrücke, noch nicht trocken.
        final sieht = n >= 5 ? sanft(da, 0, 0.5) : 0.0;
        for (final s in const [-2.6, 3.0]) {
          c.drawOval(Rect.fromCenter(center: Offset(x + s * g, y - 0.3), width: 7 * g, height: 1.5 * g), Paint()..color = Burg.kalt.withValues(alpha: 0.35 + 0.35 * sieht));
        }
        if (sieht > 0) {
          final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x + 0.6, y - 6.4 * g), width: 14 * g, height: 14.6 * g), const Radius.circular(1.4));
          final um = Path()..addRRect(r);
          for (final teil in um.computeMetrics()) {
            for (var k = 0.0; k < teil.length; k += 3) {
              c.drawPath(teil.extractPath(k, k + 1.7), strich(Burg.warm.withValues(alpha: sieht), 0.5));
            }
          }
          schreibe(c, '?', Offset(x + 0.6, y - 6.6 * g), gross: 8 * g, farbe: Burg.warm, alpha: sieht);
        }
        continue;
      }
      Burg.stiefel(c, Offset(x + 2.4 * g, y - huepft - 0.6), g: g, farbe: mische(farben[platz], Burg.tinte, 0.3));
      Burg.stiefel(c, Offset(x - 2 * g, y - huepft), g: g, farbe: farben[platz]);
      // Dampf aus nassem Leder.
      final z = (t * 0.3 + platz * 0.21) % 1;
      c.drawPath(Path()..moveTo(x - 2, y - 11 * g - 8 * z)..quadraticBezierTo(x + 1, y - 13 * g - 8 * z, x - 1, y - 15.4 * g - 8 * z), strich(Colors.white.withValues(alpha: 0.3 * math.sin(z * math.pi)), 0.6));
      if (n > i) {
        final w = dran ? sanft(da, 0, 0.25) : 1.0;
        c.drawCircle(Offset(x, y - 17.4 * g - 1), 2.7 * w * (weit ? 1.2 : 1), Paint()..color = Burg.creme);
        if (w > 0.4) schreibe(c, '${i + 1}', Offset(x, y - 17.4 * g - 1), gross: 3.8 * w * (weit ? 1.2 : 1), farbe: Burg.tinte);
      }
    }
    c.restore();
  }
}
