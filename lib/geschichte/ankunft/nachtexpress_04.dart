import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, Samstagabend: ein sehr sauberer Teller, ein Zug, der tickt, und eine Uhr in lauter Teilen.
class AnkunftEsTickt extends Ankunftsbild {
  AnkunftEsTickt(super.look);

  static const _teller = 0, _tickt = 1, _uhr = 2;

  @override
  List<String> get atmo => const ['atmo_salon', 'atmo_schnee', 'atmo_schneezug'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, tat: Tat.wischen((l) => l.ankunft_n4_wischen, Icons.cleaning_services_outlined, mal: 4, ab: 1, hin: const Rect.fromLTRB(0.34, 0.2, 0.66, 0.6), klang: (n) {
      if (n % 5 == 1) Klang.instanz.einmal('szene_tellerquietscht', laut: 0.8, tonhoehe: 0.9 + 0.012 * n);
      if (n == 20) Klang.instanz.einmal('szene_tellerblitzt', laut: 0.9);
    })),
    Augenblick(zeile: 1, nach: 1.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_n4_ticken, Icons.schedule_rounded, dauer: 4.6, ab: 1, klang: (n) {
      if (n % 5 == 0) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.25 + 0.012 * n);
    })),
    Augenblick(zeile: 2, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_n4_lupe, Icons.search_rounded, dauer: 1.8, weg: 0.45, ab: 1.4, klang: (n) {
      if (n == 14) Klang.instanz.spiele('regung_uhr', varianten: 2, laut: 0.6);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _teller:
        _maleTeller(c, b, a);
      case _tickt:
        _maleZug(c, b, a);
      default:
        _maleUhr(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ So sauber

  void _maleTeller(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.05), m = b.breit / 2 - (weit ? 4 : 8), t = a.zeit, p = a.anteil(_teller), glanz = a.fertigHer(_teller);
    Nachtzug.speisewagen(c, b, m - 16, (c, r) => Nachtzug.winter(c, r, t, wand: 0.86));
    final reibt = p < 1 ? p * 26 : 0.0, o = Offset(m + 7.4, -24);
    Nachtzug.morel.male(c, Offset(m - 4, 0.8), zeit: t, licht: 0.98, nickt: 0.16 - 0.3 * sanft(glanz, 0, 0.5), beugt: 0.04, hand: Offset(9.4 + 2.6 * math.cos(reibt), -22.6 + 2.6 * math.sin(reibt)), andere: const Offset(8.4, -17.4));
    // Der Teller wächst beim Wischen ins Bild. Man soll sich darin rasieren können.
    c.drawCircle(o + const Offset(0.4, 0.6), 8.4, Paint()..color = const Color(0x55000000));
    c
      ..drawCircle(o, 8.2, Paint()..color = const Color(0xFFF6F4EE))
      ..drawCircle(o, 8.2, strich(Nachtzug.gold, 0.5))
      ..drawCircle(o, 5.4, Paint()..color = mische(const Color(0xFFE4DDCB), const Color(0xFFDDE9F2), p))
      ..drawCircle(o, 5.4, strich(const Color(0xFFCFC6B2), 0.3));
    // Was von der Suppe übrig war.
    if (p < 0.98) {
      c
        ..save()
        ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: 7.6)));
      for (var i = 0; i < 7; i++) {
        final weg = sanft(p, 0.1 * i, 0.1 * i + 0.3);
        if (weg >= 1) continue;
        c.drawOval(Rect.fromCenter(center: o + Offset(9 * (wuerfel(i) - 0.5), 9 * (wuerfel(i + 8) - 0.5)), width: 3.6 * (1 - weg) + 0.4, height: 2.2 * (1 - weg) + 0.3), Paint()..color = const Color(0xFFC98436).withValues(alpha: 0.8 * (1 - weg)));
      }
      c.restore();
    }
    // Sein eigenes Gesicht, ganz klein, und zufrieden.
    if (p > 0.6) {
      final k = sanft(p, 0.6, 1);
      c
        ..drawCircle(o + const Offset(0, 0.6), 2.7, Paint()..color = const Color(0xFFD9A983).withValues(alpha: 0.6 * k))
        ..drawArc(Rect.fromCenter(center: o + const Offset(0, -0.7), width: 5.6, height: 4.6), math.pi, math.pi, true, Paint()..color = const Color(0xFF6A625C).withValues(alpha: 0.6 * k))
        ..drawCircle(o + const Offset(-1, 0.4), 0.3, Paint()..color = Nachtzug.tinte.withValues(alpha: 0.8 * k))
        ..drawCircle(o + const Offset(1, 0.4), 0.3, Paint()..color = Nachtzug.tinte.withValues(alpha: 0.8 * k))
        ..drawArc(Rect.fromCenter(center: o + const Offset(0, 1.3), width: 2.2, height: 1.4), 0.2, 2.7, false, strich(Nachtzug.tinte.withValues(alpha: 0.8 * k), 0.3));
    }
    if (p < 1) {
      final h = o + Offset(3.2 * math.cos(reibt), 3.2 * math.sin(reibt));
      c.drawPath(Path()..moveTo(h.dx - 2.4, h.dy - 1.2)..quadraticBezierTo(h.dx, h.dy - 2.8, h.dx + 2.2, h.dy - 1)..lineTo(h.dx + 2.6, h.dy + 3)..lineTo(h.dx + 0.4, h.dy + 2)..lineTo(h.dx - 1.6, h.dy + 3.4)..close(), Paint()..color = Colors.white);
    }
    if (glanz >= 0) _funkeln(c, o + const Offset(4.6, -4.6), 4.6 * (0.6 + 0.4 * math.sin(t * 3)) * sanft(glanz, 0, 0.3));
    // Du sitzt satt daneben. Die anderen Teller blitzen schon.
    Nachtzug.stuhl(c, m + 27, links: true);
    c
      ..save()
      ..translate(m + 27, 0.8)
      ..scale(-1, 1);
    _du.sitze(c, licht: 0.95, zeit: t, sitz: 6.8, hand: const Offset(6, -13.4), andere: const Offset(5, -13), nickt: 0.05);
    c.restore();
    Nachtzug.tisch(c, m + 8, m + 21.6);
    for (var i = 0; i < 3; i++) {
      c.drawOval(Rect.fromLTRB(m + 14.6, -13.2 - 0.7 * i, m + 20.6, -12 - 0.7 * i), Paint()..color = i.isEven ? Colors.white : const Color(0xFFDDD5C4));
    }
    _funkeln(c, Offset(m + 19.4, -14.6), 1.8 * stoss((t * 0.6) % 1, 0.4));
    c.restore();
  }

  static void _funkeln(Canvas c, Offset o, double g) {
    if (g <= 0.05) return;
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy - g)
        ..quadraticBezierTo(o.dx, o.dy, o.dx + g, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + g)
        ..quadraticBezierTo(o.dx, o.dy, o.dx - g, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - g),
      Paint()..color = Colors.white,
    );
  }

  // ------------------------------------------------------------------ Drinnen tickt es

  void _maleZug(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final p = a.anteil(_tickt), b = Villa.naeher(c, b0, (b0.breit > 100 ? 0.86 : 0.7) * (1 + 0.12 * p)), m = b.breit / 2, t = a.zeit, schlag = math.max(0.0, 1 - ((t * 2) % 1) * 3);
    verlauf(c, Rect.fromLTRB(-40, -b.hoch - 1, b.breit + 40, 2), const [Color(0xFF0E1428), Color(0xFF2C3A60)]);
    for (var i = 0; i < 40; i++) {
      c.drawCircle(Offset(b.breit * wuerfel(i), -b.hoch + b.hoch * 0.5 * wuerfel(i + 50)), 0.22 + 0.2 * wuerfel(i + 9), Paint()..color = const Color(0xFFBFD0EE).withValues(alpha: 0.5));
    }
    c.drawPath(huegel(-40, b.breit + 40, 26, 14, 34, 2), Paint()..color = const Color(0xFF38476E));
    for (final dx in const [-168.0, -56.0, 56.0]) {
      c
        ..save()
        // Bei jedem Schlag macht der ganze Wagen ein winziges bisschen mit.
        ..translate(0, dx == -56 ? -0.45 * schlag * p : 0);
      Nachtzug.wagen(c, Offset(m + dx, 0), hell: dx == -56 ? 1 : 0.8, schnee: 1);
      c.restore();
    }
    // Das Ticken kommt aus den Fenstern.
    for (var i = 0; i < 6; i++) {
      final h = ((t * 0.5 + i / 6) % 1), r = 5.0 + 34 * h;
      c.drawArc(Rect.fromCircle(center: Offset(m, -24), radius: r), i.isEven ? -0.5 : math.pi - 0.5, 1, false, strich(const Color(0xFFFFE2A0).withValues(alpha: 0.7 * (1 - h) * p), 0.7));
      final seite = i.isEven ? 1.0 : -1.0;
      schreibe(c, i % 4 < 2 ? 'tick' : 'tack', Offset(m + seite * (9 + 24 * h), -53 - 9 * h + 3 * wuerfel(i)), gross: 3 + 2.4 * p, farbe: const Color(0xFFFFE2A0), alpha: math.sin(h * math.pi) * sanft(p, 0.05, 0.4), winkel: seite * 0.12);
    }
    // Neuer Schnee auf dem alten.
    final v = Path()..moveTo(-40, b.tief + 1);
    for (var x = -40.0; x <= b.breit + 40; x += 3) {
      v.lineTo(x, -15 - 1.6 * p - 1.4 * math.sin(x * 0.12) - 0.7 * math.sin(x * 0.4));
    }
    c.drawPath(v..lineTo(b.breit + 40, b.tief + 1)..close(), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB9C7E4), Color(0xFF5C6C98), Color(0xFF1C2644)]).createShader(Rect.fromLTRB(0, -18, b.breit, b.tief)));
    for (var i = 0; i < 8; i++) {
      final x = m - 56 + 10.5 + i * 12.9;
      c.drawPath(Path()..moveTo(x - 4, -14)..lineTo(x + 4, -14)..lineTo(x + 5.6, -3)..lineTo(x - 5.6, -3)..close(), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFE2A0).withValues(alpha: 0.4), const Color(0x00FFE2A0)]).createShader(Rect.fromLTRB(x - 6, -14, x + 6, -3)));
    }
    schnee(c, b, t, flocken: 120, wind: 2, tempo: 6);
    c.restore();
  }

  // ------------------------------------------------------------------ Hubers Uhr

  void _maleUhr(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.2 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_uhr), da = a.her(_uhr);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF3A211B));
    for (var i = 0; i < 9; i++) {
      final y = -b.hoch + i * 8.4;
      c.drawLine(Offset(-2, y + math.sin(i * 2.0)), Offset(b.breit + 2, y), strich(const Color(0xFF2B1712), 0.5));
    }
    schein(c, Offset(m + 6, -34), 58, Nachtzug.licht, 0.5);
    // Ein grünes Tuch, darauf liegt alles, was tickt, in Reih und Glied.
    c
      ..save()
      ..translate(m, -22)
      ..rotate(-0.03)
      ..drawRRect(RRect.fromLTRBR(-29, -19, 29, 21, const Radius.circular(1)), Paint()..color = const Color(0xFF24493F))
      ..drawRRect(RRect.fromLTRBR(-27.6, -17.6, 27.6, 19.6, const Radius.circular(0.8)), strich(const Color(0xFF3E6E60), 0.4))
      ..restore();
    void alles(double tt) {
      _teile(c, m, tt);
    }

    alles(t);
    // Die Lupe wandert über das Werk, und darunter wird es groß.
    final o = Offset.lerp(Offset(m + 34, -4), Offset(m - 2, -24), sanft(p, 0, 0.7) + 0.02 * math.sin(t))! + Offset(0, 0.4 * math.sin(t * 1.3));
    const r = 11.0;
    c
      ..drawLine(o + const Offset(7.8, 7.8), o + const Offset(22, 22), strich(const Color(0xFF6A3A26), 3.2))
      ..drawLine(o + const Offset(7.6, 7.6), o + const Offset(10.4, 10.4), strich(Nachtzug.gold, 2.4))
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)))
      ..drawRect(Rect.fromCircle(center: o, radius: r), Paint()..color = const Color(0xFF2C574B))
      ..translate(o.dx, o.dy)
      ..scale(2.3)
      ..translate(-o.dx, -o.dy);
    alles(t);
    c
      ..restore()
      ..drawCircle(o, r, Paint()..color = const Color(0x18FFFFFF))
      ..drawCircle(o, r, strich(Nachtzug.gold, 1.4))
      ..drawArc(Rect.fromCircle(center: o, radius: r - 2), 3.5, 1, false, strich(const Color(0x99FFFFFF), 0.8));
    if (da < 1) c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = Colors.black.withValues(alpha: 0.3 * (1 - da)));
    c.restore();
  }

  /// Zahnräder, Schrauben, Zeiger. Und ein Brötchenkrümel.
  void _teile(Canvas c, double m, double t) {
    void rad(Offset o, double r, int n, Color f, double w) {
      final p = Path();
      for (var i = 0; i < n * 4; i++) {
        final k = i / (n * 4) * 2 * math.pi + w, rr = i % 4 < 2 ? r : r * 0.84, q = o + Offset(math.cos(k), math.sin(k)) * rr;
        if (i == 0) {
          p.moveTo(q.dx, q.dy);
        } else {
          p.lineTo(q.dx, q.dy);
        }
      }
      c
        ..drawPath(p.shift(const Offset(0.3, 0.5)), Paint()..color = const Color(0x66000000))
        ..drawPath(p..close(), Paint()..color = f);
      for (var i = 0; i < 4; i++) {
        final k = w + i * math.pi / 2 + 0.4;
        c.drawCircle(o + Offset(math.cos(k), math.sin(k)) * r * 0.48, r * 0.22, Paint()..color = const Color(0xFF24493F));
      }
      c.drawCircle(o, r * 0.14, Paint()..color = const Color(0xFFD0506A));
    }

    // Das Gehäuse, offen und leer.
    final g = Offset(m - 15, -30);
    c
      ..drawCircle(g + const Offset(0.4, 0.8), 8, Paint()..color = const Color(0x66000000))
      ..drawCircle(g, 8, Paint()..color = const Color(0xFFC9CED6))
      ..drawCircle(g, 6.6, Paint()..color = const Color(0xFF8D949E))
      ..drawCircle(g + const Offset(0, -9.6), 1.8, strich(const Color(0xFFC9CED6), 0.8));
    // Das Zifferblatt liegt daneben.
    final z = Offset(m - 14, -13);
    c
      ..drawCircle(z + const Offset(0.3, 0.6), 6, Paint()..color = const Color(0x66000000))
      ..drawCircle(z, 6, Paint()..color = const Color(0xFFF6F1E4));
    for (var i = 0; i < 12; i++) {
      final k = i * math.pi / 6;
      c.drawLine(z + Offset(math.sin(k), -math.cos(k)) * 5.4, z + Offset(math.sin(k), -math.cos(k)) * (i % 3 == 0 ? 4 : 4.6), strich(Nachtzug.tinte, i % 3 == 0 ? 0.5 : 0.3));
    }
    c.drawCircle(z, 0.6, Paint()..color = const Color(0xFF24493F));
    // Die Unruh schwingt noch, ganz allein. Der Rest hat Pause.
    rad(Offset(m - 1, -26), 5.4, 18, const Color(0xFFD9AE54), 0.5);
    rad(Offset(m + 9, -31), 3.8, 14, const Color(0xFFE6C375), 0.2);
    rad(Offset(m + 8.4, -20.4), 3, 12, const Color(0xFFC08E3C), 0.1);
    final u = Offset(m + 18.4, -26);
    c
      ..drawCircle(u, 4, strich(const Color(0xFFF0CF82), 0.8))
      ..save()
      ..translate(u.dx, u.dy)
      ..rotate(1.5 * math.sin(t * 6))
      ..drawLine(const Offset(-4, 0), const Offset(4, 0), strich(const Color(0xFFF0CF82), 0.6))
      ..restore()
      ..drawCircle(u, 0.7, Paint()..color = const Color(0xFFD0506A));
    for (var i = 0; i < 7; i++) {
      final o = Offset(m - 4 + 3.6 * i, -9.4);
      c
        ..drawCircle(o + const Offset(0.1, 0.3), 0.9, Paint()..color = const Color(0x66000000))
        ..drawCircle(o, 0.85, Paint()..color = const Color(0xFFBFC6CE))
        ..drawLine(o + Offset(-0.6, 0.2 * (i % 3 - 1)), o + Offset(0.6, -0.2 * (i % 3 - 1)), strich(const Color(0xFF5A616A), 0.22));
    }
    // Die Zeiger.
    c
      ..drawLine(Offset(m - 4, -15.4), Offset(m + 4, -14.6), strich(const Color(0xFF33508E), 0.6))
      ..drawCircle(Offset(m - 4, -15.4), 0.8, strich(const Color(0xFF33508E), 0.4))
      ..drawLine(Offset(m + 8, -14.8), Offset(m + 13, -15.4), strich(const Color(0xFF33508E), 0.8))
      ..drawCircle(Offset(m + 8, -14.8), 0.9, strich(const Color(0xFF33508E), 0.4));
    // Hier hat jemand über seiner Uhr gefrühstückt.
    for (final (dx, dy, r) in const [(2.6, -23.4, 0.8), (3.8, -24.4, 0.45), (1.8, -22.2, 0.35)]) {
      c.drawCircle(Offset(m + dx, dy), r, Paint()..color = const Color(0xFFE2B878));
    }
  }
}
