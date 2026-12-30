import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'schokolade.dart';
import 'stand.dart';
import 'villa.dart';
import 'winter.dart';

/// Zartbitter 1908, neun Uhr abends: vierundvierzig Umdrehungen, ein Riegel so groß wie ein Klavier, einer auf den
/// Zehenspitzen und eine Nacht, in der es Veilchen schneit.
class AnkunftWeiss extends Ankunftsbild {
  AnkunftWeiss(super.look);

  static const _riegel = 1, _winkt = 2, _veilchen = 3;

  @override
  List<String> get atmo => const ['atmo_schnee', 'atmo_schnee', 'atmo_schnee', 'atmo_schnee'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, tat: Tat.halten((l) => l.ankunft_zb2_aufziehen, Icons.rotate_right_rounded, dauer: 7, ab: 1, klang: (n) {
      if (n < 19) Klang.instanz.spiele('rasten', varianten: 3, laut: 0.45, tonhoehe: 0.8 + 0.016 * n);
      if (n % 5 == 0 && n < 19) Klang.instanz.spiele('hand_eisen', varianten: 1, laut: 0.25);
      if (n == 19) Klang.instanz.einmal('unruh_aufziehen', laut: 0.7);
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb2_einrasten, Icons.lock_rounded, mal: 3, ab: 2.6, pause: 0.7, klang: (n) {
      Klang.instanz.spiele('riegel', varianten: 2, laut: 0.4 + 0.2 * n, tonhoehe: 1.05 - 0.13 * n);
      if (n == 3) {
        Klang.instanz.einmal('tresorauf', laut: 0.8, nach: const Duration(milliseconds: 160));
        Klang.instanz.spiele('taste_klavier_57', varianten: 1, laut: 0.45, nach: const Duration(milliseconds: 260));
      }
    })),
    Augenblick(zeile: 2, nach: 3.6, tat: Tat.halten((l) => l.ankunft_zb2_nachsehen, Icons.visibility_outlined, dauer: 4, ab: 0.4, klang: (n) {
      Klang.instanz.spiele('gang_socke', varianten: 4, laut: 0.5);
      if (n == 20) Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.35);
    })),
    Augenblick(zeile: 3, nach: 2.8, tat: Tat.wischen((l) => l.ankunft_zb2_winken, Icons.waving_hand_outlined, mal: 3, ab: 0.4, klang: (n) {
      if (n == 5 || n == 12 || n == 19) Klang.instanz.spiele('taste_spieluhr_${n == 5 ? 69 : (n == 12 ? 75 : 81)}', varianten: 1, laut: 0.45);
      if (n % 5 == 2) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.4);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _riegel:
        _maleRiegel(c, b, a);
      case _winkt || _veilchen:
        _maleHaus(c, b, a);
      default:
        _maleWerk(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  void _nacht(Canvas c, Buehne b, double t) {
    Winter.himmel(c, b, abend: 0.12);
    Winter.zeile(c, b, 14, hoch: 27, saat: 3, licht: 0.5);
  }

  // ------------------------------------------------------------------ Vierundvierzig Umdrehungen

  static void _zahnrad(Canvas c, Offset o, double r, int zaehne, double w, Color f) {
    final p = Path();
    for (var i = 0; i < zaehne * 4; i++) {
      final q = w + i * math.pi / 2 / zaehne, rr = i % 4 < 2 ? r : r * 0.84, d = o + Offset(math.cos(q), math.sin(q)) * rr;
      i == 0 ? p.moveTo(d.dx, d.dy) : p.lineTo(d.dx, d.dy);
    }
    c
      ..drawPath(p..close(), Paint()..color = f)
      ..drawCircle(o, r * 0.62, Paint()..color = mische(f, Colors.black, 0.34));
    for (var i = 0; i < 5; i++) {
      final q = w + i * math.pi * 0.4;
      c.drawLine(o, o + Offset(math.cos(q), math.sin(q)) * r * 0.66, strich(f, r * 0.15));
    }
    c.drawCircle(o, r * 0.2, Paint()..color = mische(f, Colors.white, 0.3));
  }

  void _maleWerk(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), er = sanft(p, 0, 0.88), sie = sanft(p, 0.93, 1), runde = 43 * er + sie, zahl = p <= 0 ? 0 : math.min(44, (43 * er).floor() + (f >= 0 ? 1 : 0)), dreht = p > 0 && f < 0;
    _nacht(c, b, t);
    Schoko.gitter(c, m - (weit ? 44 : 36), b, nacht: 1);
    Winter.boden(c, b, 6);
    // Das Werk: ein Kasten aus Eisen, die Klappe offen, die Feder wird enger.
    final kx = m, ky = -17.0;
    c
      ..drawOval(Rect.fromCenter(center: Offset(kx, 3), width: 36, height: 3), Paint()..color = const Color(0x55101828))
      ..drawRRect(RRect.fromLTRBR(kx - 14, -40, kx + 14, 3, const Radius.circular(2)), Paint()..color = const Color(0xFF3A3F55))
      ..drawRRect(RRect.fromLTRBR(kx - 12, -38.6, kx + 12, 0, const Radius.circular(1.4)), Paint()..color = const Color(0xFF1C1E2E))
      ..drawPath(Path()..moveTo(kx - 15, -40)..quadraticBezierTo(kx - 6, -44, kx + 2, -42.6)..quadraticBezierTo(kx + 10, -44.4, kx + 15, -40)..close(), Paint()..color = Winter.weiss);
    schein(c, Offset(kx, -24), 26, const Color(0xFFFFC766), 0.4);
    final w = runde * math.pi * 2;
    _zahnrad(c, Offset(kx - 5.4, -31.6), 6, 12, -w * 0.12, const Color(0xFFB98A3E));
    _zahnrad(c, Offset(kx + 5.8, -28), 5.2, 10, w * 0.144 + 0.2, const Color(0xFFD9A85A));
    _zahnrad(c, Offset(kx + 5, -6), 4.6, 9, -w * 0.16, const Color(0xFF9A7030));
    c.drawCircle(Offset(kx, ky), 7.4, Paint()..color = const Color(0xFF2B2E44));
    final feder = <Offset>[for (var i = 0; i <= 90; i++) Offset(kx, ky) + Offset(math.cos(w + i * 0.24), math.sin(w + i * 0.24)) * (0.8 + (7 - 2.6 * runde / 44) * i / 90)];
    c.drawPath(glatt(feder), strich(const Color(0xFFCBD3E4), 0.55 + 0.5 * runde / 44));
    // Der Schlüssel. Er gehört zu diesem Tor und ist größer als dein Hut.
    c
      ..save()
      ..translate(kx, ky)
      ..rotate(w)
      ..drawCircle(Offset.zero, 1.6, Paint()..color = const Color(0xFFF2D28A));
    for (final v in const [-1.0, 1.0]) {
      c
        ..drawLine(Offset.zero, Offset(v * 3, 0), strich(const Color(0xFFE2B765), 1.6))
        ..drawOval(Rect.fromCenter(center: Offset(v * 5, 0), width: 5.6, height: 5), strich(const Color(0xFFE2B765), 1.5));
    }
    c.restore();
    // Das Zählwerk.
    c
      ..drawRRect(RRect.fromLTRBR(kx - 9.7, -53.2, kx + 9.7, -40.8, const Radius.circular(2)), Paint()..color = const Color(0xFFB98A3E))
      ..drawRRect(RRect.fromLTRBR(kx - 8.5, -52, kx + 8.5, -42, const Radius.circular(1.2)), Paint()..color = Schoko.creme);
    final huepft = f >= 0 ? stoss(f, 0.5) : 0.0;
    schreibe(c, '$zahl', Offset(kx, -47), gross: 8 + 2 * huepft, farbe: zahl == 44 ? Schoko.rot : Schoko.tinte, stil: Schoko.titel);
    // Balduin dreht. Für die letzte Umdrehung tritt er zurück, und Herr Himmelreich darf.
    final bx = kx - 15 + 1.6 * math.sin(w) * (dreht && sie == 0 ? 0.5 : 0) - 5 * sanft(p, 0.88, 0.93), dran = 1 - sanft(p, 0.87, 0.9);
    Offset griff(double x, double breit, double hoch, double y, double v, {bool links = false}) {
      final q = Offset(kx, ky) + Offset(math.cos(w + (v < 0 ? math.pi : 0)), math.sin(w + (v < 0 ? math.pi : 0))) * 5.4;
      return Offset((links ? x - q.dx : q.dx - x) / breit, (q.dy - y) / hoch);
    }

    Schoko.balduin.male(c, Offset(bx, 4), zeit: t, nickt: 0.1 * math.sin(w) * dran, beugt: 0.12 * dran, hand: Offset.lerp(const Offset(4, -11), griff(bx, 1.1, 0.98, 4, 1), dran), andere: Offset.lerp(const Offset(3, -11.4), griff(bx, 1.1, 0.98, 4, -1), dran), amKopf: Schoko.bart, licht: 0.85);
    final fx = kx + 24 - 9 * sanft(p, 0.87, 0.93), will = sanft(p, 0.9, 0.93), zehen = 1.1 * (0.5 + 0.5 * math.sin(t * 6)) * (1 - will) + 1.4 * will + 3 * huepft;
    Schoko.ferdinand.male(c, Offset(fx, 4 - zehen), zeit: t, links: true, weg: 9 * sanft(p, 0.87, 0.93), tempo: p > 0.87 && p < 0.93 ? 0.8 : 0, nickt: f >= 0 ? -0.2 : 0.06 * math.sin(t * 4), hand: Offset.lerp(Offset(4.4 + 0.6 * math.sin(t * 9), -14), f >= 0 ? const Offset(3.4, -25) : griff(fx, 1.18, 0.9, 4 - zehen, 1, links: true), will), andere: Offset.lerp(Offset(4 - 0.6 * math.sin(t * 9), -13.6), f >= 0 ? const Offset(-2, -25) : griff(fx, 1.18, 0.9, 4 - zehen, -1, links: true), will), amKopf: Schoko.backenbart, licht: 0.9);
    schnee(c, b, t, flocken: weit ? 150 : 90, wind: -3, tempo: 8);
    c.restore();
  }

  // ------------------------------------------------------------------ Gute Nacht, Welt

  void _maleRiegel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.06), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, z = a.her(_riegel), kracht = n >= 3 ? math.exp(-math.max(0, da - 0.16) * 4) * (da > 0.16 ? 1 : 0) : 0.0;
    c.translate(0, 1.1 * kracht * math.sin(t * 60));
    _nacht(c, b, t);
    Schoko.gitter(c, m, b, nacht: 1);
    Winter.boden(c, b, 6);
    // Der Riegel kommt von rechts, in drei Rucken, und ist so groß wie ein Klavier.
    final weg = n == 0 ? 0.0 : (n - 1 + Curves.easeIn.transform(sanft(da, 0, 0.18))) / 3, l = m + 15 - 29 * weg;
    for (final y in const [-17.4, -7.0]) {
      c
        ..drawRect(Rect.fromLTRB(m - 16, y - 1, m - 11, y + 5), Paint()..color = const Color(0xFF3A3F55))
        ..drawRect(Rect.fromLTRB(l, y, m + 24, y + 4), Paint()..color = const Color(0xFF7E88A2))
        ..drawRect(Rect.fromLTRB(l, y, m + 24, y + 1), Paint()..color = const Color(0xFFB4BDD2));
      for (var x = l + 1; x < m + 24; x += 2.2) {
        c.drawRect(Rect.fromLTRB(x, y + 4, x + 1.2, y + 5), Paint()..color = const Color(0xFF7E88A2));
      }
    }
    c
      ..drawRRect(RRect.fromLTRBR(l - 0.6, -18.6, l + 4, -1.6, const Radius.circular(1)), Paint()..color = const Color(0xFF9AA4BC))
      ..drawRRect(RRect.fromLTRBR(m + 14, -21, m + 25, 2.6, const Radius.circular(1.4)), Paint()..color = const Color(0xFF3A3F55))
      ..drawRRect(RRect.fromLTRBR(m + 13.4, -22.6, m + 25.6, -20.6, const Radius.circular(1)), Paint()..color = Winter.weiss);
    _zahnrad(c, Offset(m + 19.4, -9.4), 4.6, 10, -weg * 7, const Color(0xFFD9A85A));
    if (kracht > 0.02) {
      for (var i = 0; i < 9; i++) {
        final w = -0.9 + 0.22 * i + math.pi, q = sanft(da, 0.16, 0.5);
        c.drawLine(Offset(m - 13, -9) + Offset(math.cos(w), math.sin(w)) * (4 + 6 * q), Offset(m - 13, -9) + Offset(math.cos(w), math.sin(w)) * (6 + 9 * q), strich(const Color(0xFFFFE6A8).withValues(alpha: 1 - q), 0.8));
      }
      // Vom Bogen fällt der Schnee.
      for (var i = 0; i < 20; i++) {
        final q = da - 0.16 - 0.1 * wuerfel(i), y = -28 + 34 * q * q;
        if (q > 0 && y < 3) c.drawCircle(Offset(m - 11 + 22 * wuerfel(i + 9), y), 0.7 + 0.8 * wuerfel(i + 4), Paint()..color = Winter.weiss);
      }
    }
    // Er sagt der Straße gute Nacht. Balduin hat das schon neun Jahre lang gehört und nickt trotzdem.
    final fx = m - (weit ? 27 : 20), hopst = 2.4 * kracht;
    Schoko.ferdinand.male(c, Offset(fx, 4 - hopst - 0.8 * (0.5 + 0.5 * math.sin(t * 5))), zeit: t, nickt: -0.08, hand: Offset(6.6, -17 + 0.5 * math.sin(t * 5)), amKopf: Schoko.backenbart, licht: 0.9);
    if (weit) Schoko.balduin.male(c, Offset(m + 36, 4 - 0.7 * hopst), zeit: t, links: true, nickt: 0.24 * stoss(z - 2, 0.6), hand: const Offset(6, -13), inDerHand: (c) => Schoko.laterne(c, t: t), amKopf: Schoko.bart, licht: 0.85);
    final gruss = Garten.zitate(saetze[_riegel]).firstOrNull ?? '';
    blase(c, Offset(fx + 3, -24), gruss, sanft(z, 0.4, 0.8) * (1 - sanft(n > 0 ? da : 0, 0.6, 0.9) * (n >= 3 ? 1 : 0)), gross: weit ? 4 : 3.8);
    schnee(c, b, t, flocken: weit ? 150 : 90, wind: -3, tempo: 8);
    c.restore();
  }

  // ------------------------------------------------------------------ Auf den Zehenspitzen, und dann Veilchen

  void _maleHaus(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_winkt), f = a.fertigHer(_winkt), v = a.i == _veilchen, q = v ? a.anteil(_veilchen) : 0.0, hx = m + (weit ? 26 : 7);
    Schoko.fabrik(c, b, hx, t, nacht: 1, tor: false);
    // Die Haustür, weit offen, und die Uhr im Giebel.
    schein(c, Offset(hx, -8), 24, const Color(0xFFFFC766), 0.7);
    c
      ..drawPath(Path()..moveTo(hx - 7, 1.4)..lineTo(hx - 7, -13)..quadraticBezierTo(hx, -21, hx + 7, -13)..lineTo(hx + 7, 1.4)..close(), Paint()..color = const Color(0xFF4A2F38))
      ..drawPath(Path()..moveTo(hx - 5.6, 1.4)..lineTo(hx - 5.6, -12.6)..quadraticBezierTo(hx, -19, hx + 5.6, -12.6)..lineTo(hx + 5.6, 1.4)..close(), Paint()..color = Schoko.warm)
      ..drawPath(Path()..moveTo(hx - 6, 1.6)..lineTo(hx + 6, 1.6)..lineTo(hx + 14, 8)..lineTo(hx - 16, 8)..close(), Paint()..color = const Color(0x55FFD489));
    Schoko.uhr(c, Offset(hx, -34.6), 4, 21.02);
    // Er läuft auf den Zehenspitzen. Dann dreht er sich um. Und winkt. Und winkt.
    final von = m - (weit ? 34 : 14), lauf = sanft(p, 0, 1), fx = von + (hx - von) * lauf, laeuft = p > 0 && f < 0, trippelt = laeuft ? 1.6 * math.sin(lauf * (weit ? 40 : 18)).abs() : 0.0, klein = 1 - 0.22 * lauf;
    final winkt = f < 0 ? 0.0 : sanft(f, 0.3, 0.7), arm = 1.8 * math.sin(t * (v ? 6 : 8)) * winkt;
    c
      ..save()
      ..translate(fx, 4 - 2.6 * lauf - trippelt)
      ..scale(klein);
    Schoko.ferdinand.male(c, Offset.zero, zeit: t, links: f >= 0, weg: (hx - von) * lauf * 1.6, tempo: laeuft ? 0.8 : 0, beugt: laeuft ? 0.1 : 0, hand: Offset.lerp(const Offset(4, -15), Offset(4.4 + arm, -26), winkt), andere: laeuft ? const Offset(-4, -15) : null, amKopf: Schoko.backenbart, licht: 0.95, schatten: !laeuft);
    c.restore();
    if (!v) {
      // Eine Blase geht auf, und nichts steht darin.
      final still = sanft(f, 1.6, 2) * (1 - sanft(f, 3.2, 3.5));
      blase(c, Offset(hx - 3, -20), '…', still, gross: 5, links: true);
    }
    // Du stehst im Schnee und winkst zurück. Jedes Mal schneit es ein bisschen mehr nach Veilchen.
    final x = m - (weit ? 48 : 20), an = v ? sanft(a.her(_veilchen), 0, 0.4) : 0.0, meins = 2.4 * math.sin(q * 3 * math.pi * 2);
    c
      ..save()
      ..translate(x, 6);
    _du.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, nickt: -0.06, hand: Offset.lerp(const Offset(0.6, -10.2), Offset(5 + meins, -26.4 + 0.3 * meins.abs()), an));
    c.restore();
    schnee(c, b, t, flocken: ((weit ? 190 : 110) * (1 - 0.7 * q)).round(), wind: -3, tempo: 8);
    if (q > 0) {
      final zahl = ((weit ? 70 : 38) * q).round(), h = b.hoch + 8;
      for (var i = 0; i < zahl; i++) {
        final g = 0.6 + 0.8 * wuerfel(i + 0.5), y = (wuerfel(i + 70) * h + t * 6 * g) % h - b.hoch - 4, vx = (wuerfel(i + 300) * (b.breit + 16) - t * 2.4 * g + 2 * math.sin(t + i)) % (b.breit + 16) - 8;
        Schoko.bluete(c, Offset(vx, y), g, t * 0.8 + i, alpha: math.min(1, q * 3 * wuerfel(i + 5) + q));
      }
    }
    c.restore();
  }
}
