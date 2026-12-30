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

/// Zartbitter 1908, zwei Uhr nachts: eine Laterne, die nicht recht will, sehr viel Dunkelheit, drei Lichter vor einer Tür
/// und zwei Paar Schuhe.
class AnkunftHerrSchmidt extends Ankunftsbild {
  AnkunftHerrSchmidt(super.look);

  static const _dunkelheit = 1, _vier = 2, _schuhe = 3;

  @override
  List<String> get atmo => const ['atmo_schokonacht', 'atmo_schokonacht', 'atmo_schokonacht', 'atmo_schokonacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb5_runde, Icons.light_outlined, mal: 3, ab: 0.8, pause: 0.9, klang: (n) {
      if (n == 1) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.6);
      if (n == 2) Klang.instanz.spiele('laterne_an', varianten: 3, laut: 0.4);
      if (n == 3) Klang.instanz.spiele('regung_ring', varianten: 2, laut: 0.4, tonhoehe: 0.8);
    })),
    Augenblick(zeile: _dunkelheit, nach: 2.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb5_hinaussehen, Icons.door_front_door_outlined, dauer: 4.4, ab: 1.4, klang: (n) {
      if (n == 1) Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.5, tonhoehe: 0.8);
      if (n == 10) Klang.instanz.spiele('ding_poch', varianten: 3, laut: 0.4, tonhoehe: 0.7);
      if (n == 15) Klang.instanz.spiele('ding_poch', varianten: 3, laut: 0.5, tonhoehe: 0.75);
      if (n == 20) Klang.instanz.spiele('ankunft_stuetze', varianten: 1, laut: 0.5, nach: const Duration(milliseconds: 200));
    })),
    Augenblick(zeile: _vier, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb5_anzuenden, Icons.lightbulb_outline_rounded, mal: 3, ab: 0.8, pause: 0.7, klang: (n) {
      if (n == 1) Klang.instanz.spiele('streichholz', varianten: 1, laut: 0.4);
      Klang.instanz.spiele('laterne_an', varianten: 3, laut: 0.4, tonhoehe: 0.9 + 0.08 * n);
    })),
    Augenblick(zeile: _schuhe, nach: 2.4, tat: Tat.tippen((l) => l.ankunft_zb5_mitgehen, Icons.directions_walk_rounded, mal: 2, ab: 2, pause: 1, klang: (n) {
      Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.6);
      if (n == 2) {
        Klang.instanz.spiele('gang_socke', varianten: 4, laut: 0.6, nach: const Duration(milliseconds: 200));
        Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.7, nach: const Duration(milliseconds: 700));
      }
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static const _finster = Color(0xFF120E22);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _dunkelheit:
        _maleDunkelheit(c, b, a);
      case _vier:
        _maleVier(c, b, a);
      case _schuhe:
        _maleSchuhe(c, b, a);
      default:
        _maleHaken(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Vom Haken und wieder hin

  static void _muetze(Canvas c) => c
    ..drawPath(Path()..moveTo(-2.8, 0)..quadraticBezierTo(-3.2, -3.2, 0, -3)..quadraticBezierTo(3, -3, 2.6, 0)..close(), Paint()..color = const Color(0xFF4A2A18))
    ..drawPath(Path()..moveTo(1.4, -0.4)..lineTo(4.8, 0.5)..lineTo(1.4, 0.6)..close(), Paint()..color = const Color(0xFF2E1A10));

  /// Das Fenster vom Pförtnerhaus. Draußen ist nichts als Nacht und ein bisschen Schnee.
  static void _fenster(Canvas c, Rect r, double t) {
    c
      ..drawRect(r.inflate(1.6), Paint()..color = const Color(0xFF4A2A1E))
      ..drawRect(r, Paint()..color = _finster)
      ..save()
      ..clipRect(r);
    for (var i = 0; i < 16; i++) {
      c.drawCircle(Offset(r.left + r.width * wuerfel(i), r.top + r.height * ((wuerfel(i + 20) + t * 0.07) % 1)), 0.4 + 0.3 * wuerfel(i + 5), Paint()..color = const Color(0xCCDCE6F4));
    }
    c
      ..drawPath(Path()..moveTo(r.left, r.bottom)..quadraticBezierTo(r.center.dx, r.bottom - 5, r.right, r.bottom - 1)..lineTo(r.right, r.bottom)..close(), Paint()..color = Winter.weiss)
      ..restore()
      ..drawLine(r.topCenter, r.bottomCenter, strich(const Color(0xFF4A2A1E), 0.9))
      ..drawLine(r.centerLeft, r.centerRight, strich(const Color(0xFF4A2A1E), 0.9));
  }

  void _maleHaken(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.24 : 1.06), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Schoko.stube(c, b, m, hell: 0.85);
    if (weit) {
      _fenster(c, Rect.fromLTRB(m - 56, -40, m - 40, -18), t);
      Schoko.druckmesser(c, Offset(m - 25, -31), 0.95, t);
    } else {
      Schoko.druckmesser(c, Offset(m - 20, -45), 0.8, t);
    }
    final ux = m + (weit ? -8 : 0), uy = weit ? -39.0 : -45.0;
    Schoko.uhr(c, Offset(ux, uy), 4, 2 + 0.002 * t);
    // Das Brett mit den vier Haken. Unter dreien ist das Holz heller, wo sonst etwas hängt.
    final hx = m + (weit ? 28 : 15), hy = -30.0, abst = weit ? 8.4 : 6.6;
    c.drawRRect(RRect.fromLTRBR(hx - 2 * abst, hy - 2.4, hx + 2 * abst, hy + 1.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF4A2A1E));
    for (var i = 0; i < 4; i++) {
      final x = hx + (i - 1.5) * abst;
      if (i > 0) c.drawRRect(RRect.fromLTRBR(x - 2, hy + 2, x + 2, hy + 9, const Radius.circular(0.8)), Paint()..color = const Color(0x33FFE6B8));
      c.drawArc(Rect.fromLTRB(x - 1, hy - 0.6, x + 1, hy + 1.6), 0, math.pi, false, strich(Schoko.messing, 0.7));
    }
    // Die Laterne: am Haken, in der Hand, am Haken.
    final haken = Offset(hx - 1.5 * abst, hy + 1.6), bx = haken.dx - 9.4, weg = n == 2 ? sanft(da, 0.1, 0.5) : (n >= 3 ? 1 - sanft(da, 0.1, 0.5) : 0.0), auf = n >= 1 ? sanft(da, 0, 0.4) : 0.0, hand = Offset.lerp(haken, Offset(bx + 7.4, -9.6), weg)!;
    final greift = n == 2 || (n >= 3 && da < 0.8), lp = greift || n >= 3 ? Offset((hand.dx - bx) / 1.1, (hand.dy - 4) / 0.98) : const Offset(3.4, -12);
    final ruht = n >= 3 ? sanft(da, 0.6, 1.1) : 0.0;
    final mann = n >= 1 ? Schoko.balduin : Schoko.balduinBlank;
    mann.male(
      c,
      Offset(bx, 4),
      zeit: t,
      nickt: n >= 3 ? 0.16 * ruht + 0.05 * math.sin(t * 9) * (da < 1.6 && da > 0.8 ? 1 : 0) : 0,
      hand: n == 0 ? Offset(5, -15 + 0.4 * math.sin(t * 2)) : (n == 1 ? Offset.lerp(const Offset(3, -26), const Offset(3.4, -12), sanft(da, 0.3, 0.8))! : Offset.lerp(lp, const Offset(3.4, -12), ruht)!),
      inDerHand: n == 0 ? _muetze : null,
      amKopf: Schoko.bart,
      licht: 0.9,
    );
    c
      ..save()
      ..translate(hand.dx, hand.dy)
      ..rotate(0.1 * math.sin(t * 5) * math.exp(-(n > 0 ? da : 0)));
    Schoko.laterne(c, t: t, an: n == 2 ? 1 : 0.35 + 0.65 * auf * (n == 2 ? 1 : 0));
    c.restore();
    // Du sitzt auf der Bank und siehst ihm zu.
    final x = m - (weit ? 34 : 21);
    c
      ..drawRect(Rect.fromLTRB(x - 9, -3.2, x + 9, -1.6), Paint()..color = const Color(0xFF8A5A3E))
      ..drawRect(Rect.fromLTRB(x - 8, -1.6, x - 6.4, 4), Paint()..color = const Color(0xFF6E4630))
      ..drawRect(Rect.fromLTRB(x + 6.4, -1.6, x + 8, 4), Paint()..color = const Color(0xFF6E4630))
      ..save()
      ..translate(x, 4);
    _du.sitze(c, zeit: t, licht: 0.9, sitz: 7.2, nickt: n >= 3 ? 0.1 * ruht : 0, hand: const Offset(5.2, -13.4));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Sehr viel Dunkelheit

  void _maleDunkelheit(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.24 : 1.04), m = b.breit / 2, t = a.zeit, p = a.anteil(_dunkelheit), f = a.fertigHer(_dunkelheit), z = a.her(_dunkelheit);
    final zu = f < 0 ? 0.0 : sanft(f, 0.15, 0.32), auf = sanft(p, 0, 0.5) * (1 - zu), quillt = sanft(p, 0.2, 0.9) * (1 - zu), rums = f > 0.3 ? math.exp(-(f - 0.3) * 5) : 0.0;
    c.translate(0.9 * rums * math.sin(t * 70), 0);
    Schoko.stube(c, b, m, hell: 0.85 - 0.35 * quillt);
    if (weit) Schoko.druckmesser(c, Offset(m - 48, -31), 0.95, t);
    // Die Tür. Dahinter steht die Nacht und lehnt sich an.
    final tx = m + (weit ? 34 : 18), w = weit ? 10.0 : 9.0;
    c
      ..drawRect(Rect.fromLTRB(tx - w - 2, -36, tx + w + 2, 1.6), Paint()..color = const Color(0xFF4A2A1E))
      ..drawRect(Rect.fromLTRB(tx - w, -34, tx + w, 1.6), Paint()..color = _finster);
    if (auf > 0.02) {
      final rand = <Offset>[const Offset(0, -34)], weite = 30.0 * quillt;
      for (var i = 0; i <= 9; i++) {
        final q = i / 9;
        rand.add(Offset(-weite * math.sin(q * math.pi) * (0.7 + 0.3 * math.sin(i * 2.2 + t * 1.6)) - 1.4 * math.sin(t * 2 + i), -34 + 37 * q));
      }
      final bogen = glatt([for (final o in rand) o + Offset(tx - w, 0)])..lineTo(tx + w, 3)..lineTo(tx + w, -34)..close();
      c
        ..drawPath(bogen, Paint()..color = _finster)
        ..save()
        ..clipPath(bogen);
      // Zwei Augen sind bestimmt der Christbaum. Zwei andere sind bestimmt der Schneemann.
      for (var i = 0; i < 6; i++) {
        final o = Offset(tx + w - 5 - (w * 2 + weite) * 0.8 * wuerfel(i + 2), -30 + 5 * i + 1.4 * math.sin(t + i)), da = sanft(p, 0.4 + 0.08 * i, 0.5 + 0.08 * i), blinzelt = ((t * 0.7 + i * 0.37) % 1) < 0.1;
        for (final v in const [-1.0, 1.0]) {
          blinzelt
              ? c.drawLine(o + Offset(v * 1.5 - 0.7, 0), o + Offset(v * 1.5 + 0.7, 0), strich(const Color(0xFFFFE08A).withValues(alpha: da), 0.4))
              : c.drawOval(Rect.fromCenter(center: o + Offset(v * 1.5, 0), width: 1.7, height: 2.2), Paint()..color = const Color(0xFFFFE08A).withValues(alpha: da));
          if (!blinzelt) c.drawCircle(o + Offset(v * 1.5 - 0.3, 0.2), 0.45, Paint()..color = _finster.withValues(alpha: da));
        }
      }
      c.restore();
    }
    // Das Türblatt schwingt nach innen, von der Seite gesehen wird es schmaler.
    final blatt = 2 * w * (1 - 0.86 * auf);
    if (auf < 0.98) {
      c
        ..drawRect(Rect.fromLTRB(tx + w - blatt, -34, tx + w, 1.6), Paint()..color = const Color(0xFF9A5A38))
        ..drawRect(Rect.fromLTRB(tx + w - blatt * 0.86, -31, tx + w - blatt * 0.14, -18), strich(const Color(0xFF6E3A22), 0.6))
        ..drawRect(Rect.fromLTRB(tx + w - blatt * 0.86, -15, tx + w - blatt * 0.14, -2), strich(const Color(0xFF6E3A22), 0.6))
        ..drawCircle(Offset(tx + w - blatt * 0.9, -16.4), 0.9, Paint()..color = Schoko.messing);
    }
    // Balduin geht nicht rückwärts. Er lehnt sich nur zurück.
    final bx = tx - w - (weit ? 20 : 12) - 6 * quillt - 1.6 * rums, zuckt = rums > 0.1 ? 1.6 * rums : 0.0;
    Schoko.balduin.male(c, Offset(bx, 4 - zuckt), zeit: t, beugt: -0.16 * quillt, nickt: -0.1 * quillt, hand: Offset.lerp(const Offset(6.6, -15), const Offset(3.6, -21), quillt), andere: Offset.lerp(const Offset(2, -11), const Offset(4.4, -20), quillt), amKopf: Schoko.bart, licht: 0.95 - 0.3 * quillt);
    final dx = bx - (weit ? 17 : 13);
    c
      ..save()
      ..translate(dx, 4 - 0.8 * zuckt);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95 - 0.3 * quillt, zeit: t, beugt: -0.08 * quillt, nickt: 0.08 * quillt, hand: const Offset(1, -10.6));
    c.restore();
    final zitate = Garten.zitate(saetze[_dunkelheit]);
    if (zitate.length > 1) {
      blase(c, Offset(bx + 1, -24), weit ? zitate[1] : zweizeilig(zitate[1]), sanft(z, 0.3, 0.6) * (1 - sanft(p, 0.02, 0.1)), gross: weit ? 3.8 : 3.4, links: true);
      if (zitate.length > 2) blase(c, Offset(bx - 1, -24.6), zweizeilig(zitate[2]), f >= 0 ? sanft(f, 0.8, 1.1) : 0, gross: weit ? 3.8 : 3.1, links: weit);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Drei passen auf

  void _maleVier(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1.02), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    double an(int i) => n > i ? (n == i + 1 ? sanft(da, 0, 0.4) : 1) : 0;
    final licht = (an(0) + an(1) + an(2)) / 3, tx = m - (weit ? 18 : 0);
    Schoko.flur(c, b, m, t, an: 0.2 + 0.5 * licht);
    Schoko.giesstuer(c, tx, licht);
    // Drei Laternen im Halbkreis, die Gesichter zur Tür.
    for (var i = 0; i < 3; i++) {
      final o = Offset(tx + const [-17.0, 0.0, 17.0][i] * (weit ? 1 : 0.9), i == 1 ? 7.6 : 5);
      if (an(i) > 0) {
        schein(c, o + const Offset(0, -6), 24, const Color(0xFFFFC766), 0.62 * an(i));
        c.drawOval(Rect.fromCenter(center: o + const Offset(0, 0.4), width: 22, height: 3.4), Paint()..color = const Color(0xFFFFD489).withValues(alpha: 0.22 * an(i)));
      }
      c
        ..save()
        ..translate(o.dx, o.dy - 11 - (n == i + 1 ? 0.8 * stoss(da, 0.4) : 0));
      Schoko.laterne(c, t: t + i, an: an(i), g: 1.62);
      c.restore();
    }
    // Und die vierte hängt allein an ihrem Haken.
    final auf = n >= 3 ? sanft(da, 0.7, 1.1) : 0.0;
    if (auf > 0) {
      final o = weit ? Offset(m + 42, -29) : Offset(m, -51), r = weit ? 11.0 : 8.6;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(Curves.easeOutBack.transform(auf))
        ..drawCircle(Offset.zero, r + 1, Paint()..color = Schoko.creme)
        ..drawCircle(Offset.zero, r, Paint()..color = const Color(0xFF7A4A34))
        ..drawRect(Rect.fromLTRB(-r * 0.7, -r * 0.56, r * 0.7, -r * 0.34), Paint()..color = const Color(0xFF4A2A1E))
        ..drawArc(Rect.fromCenter(center: Offset(0, -r * 0.3), width: 2.2, height: 2.4), 0, math.pi, false, strich(Schoko.messing, 0.7))
        ..translate(0, -r * 0.2)
        ..rotate(0.14 * math.sin(t * 1.8));
      Schoko.laterne(c, t: t, an: 0.45, g: r / 9);
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Zu zweit

  /// Ein Filzschuh von der Seite, Ferse bei 0, etwa zwanzig lang. [spitze] hebt die Zehen.
  static void _filz(Canvas c, Offset o, double spitze, Color f) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-spitze)
      ..drawPath(Path()..moveTo(-2, 0)..cubicTo(-3.4, -5, -2, -11, 1, -12)..lineTo(9.4, -12)..cubicTo(11, -8.6, 20, -9, 20.6, -3)..quadraticBezierTo(20.8, 0, 18.4, 0)..close(), Paint()..color = f)
      ..drawPath(Path()..moveTo(-2, 0)..lineTo(18.4, 0)..quadraticBezierTo(20.8, 0, 20.6, -2)..lineTo(-2.6, -2)..close(), Paint()..color = mische(f, Colors.black, 0.35))
      ..drawPath(Path()..moveTo(0.4, -12.6)..lineTo(10, -12.6)..lineTo(10.4, -9.6)..lineTo(0, -9.8)..close(), Paint()..color = const Color(0xFFC9BFB0));
    for (var i = 0; i < 6; i++) {
      c.drawLine(Offset(9.4 + i * 1.7, -8.6 + i * 0.5), Offset(9.9 + i * 1.7, -7 + i * 0.5), strich(const Color(0xFFE6DCCB), 0.5));
    }
    c.restore();
  }

  void _stiefel(Canvas c, Offset o, double dreht) {
    const f = Color(0xFF241C22);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-dreht)
      ..drawPath(Path()..moveTo(-1, -1.6)..lineTo(-0.4, -17)..lineTo(8, -17)..cubicTo(8.4, -8, 17.6, -8.6, 18, -2.6)..lineTo(18, -1.6)..close(), Paint()..color = f)
      ..drawRect(const Rect.fromLTRB(-1.2, -1.8, 5, 0), Paint()..color = const Color(0xFF100C10))
      ..drawRect(const Rect.fromLTRB(5, -1.8, 18.2, -0.4), Paint()..color = const Color(0xFF100C10))
      ..drawPath(Path()..moveTo(9, -8)..quadraticBezierTo(14, -7, 16.4, -4.4), strich(const Color(0x66FFFFFF), 0.7));
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(4.6 + i * 0.8, -14 + i * 2.6), Offset(8.4 + i * 0.9, -14.4 + i * 2.6), strich(const Color(0xFFB9A98A), 0.5));
    }
    c.restore();
  }

  void _maleSchuhe(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.72), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, z = a.her(_schuhe), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
    final kommt = n == 0 ? 0.0 : (n == 1 ? sanft(da, 0, 0.7) : 1.0), los = n >= 2 ? da : 0.0, weg = 26 * math.max(0, los - 0.1) * sanft(los, 0.1, 0.6), auf = n >= 2 ? sanft(da, 0, 0.5) : 0.0;
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 2, b.breit + 60, 4), const [Color(0xFF6A3F2C), Color(0xFF8A5638)]);
    for (var x = m % 13 - 26; x < b.breit + 20; x += 13) {
      c.drawLine(Offset(x, -b.hoch - 2), Offset(x, 4), strich(const Color(0xFF5C3424), 0.5));
    }
    c.drawRect(Rect.fromLTRB(-2, -5, b.breit + 2, 4), Paint()..color = const Color(0xFF4A2A1E));
    // Rechts die Tür, einen Spalt offen, davor eine Zunge aus Schnee.
    final tx = m + (weit ? 48 : 28);
    c
      ..drawRect(Rect.fromLTRB(tx, -b.hoch - 2, b.breit + 4, 4), Paint()..color = _finster)
      ..drawRect(Rect.fromLTRB(tx - 4, -b.hoch - 2, tx, 4), Paint()..color = const Color(0xFF3A2018))
      ..drawRect(Rect.fromLTRB(tx + 2 + 30 * auf, -b.hoch - 2, b.breit + 60, 4), Paint()..color = const Color(0xFF9A5A38));
    verlauf(c, Rect.fromLTRB(-2, 4, b.breit + 2, b.tief + 2), const [Color(0xFF9A6240), Color(0xFF3A2218)]);
    c.drawPath(Path()..moveTo(tx - 12, 5)..quadraticBezierTo(tx - 4, 1.6, tx + 6, 1)..lineTo(b.breit + 4, 0)..lineTo(b.breit + 4, 8)..quadraticBezierTo(tx, 8.4, tx - 12, 5)..close(), Paint()..color = Winter.weiss);
    final hosen = Paint()..color = const Color(0xFF3A3440), filz = const Color(0xFF8D8781);
    // Erst reden die Filzschuhe, dann kommen deine Stiefel dazu, und dann gehen alle vier.
    void paar(double x, double y, bool filzig) {
      for (final hinten in const [true, false]) {
        final phase = los > 0.1 ? math.sin(weg / 9 + (hinten ? math.pi : 0)) : 0.0, sx = x + (hinten ? 5.4 : 0) + 5 * phase, hebt = math.max(0, math.cos(weg / 9 + (hinten ? math.pi : 0))) * (los > 0.1 ? 3.4 : 0), sy = y - (hinten ? 1.2 : 0) - hebt;
        c.drawOval(Rect.fromCenter(center: Offset(sx + 9, y + 0.4), width: 24, height: 2.6), Paint()..color = const Color(0x44180C08));
        c.drawRect(Rect.fromLTRB(sx + 0.6, -b.hoch - 2, sx + 8.2, sy - (filzig ? 10 : 15)), hosen);
        if (filzig) {
          final hoert = z > 0.6 && n == 0 ? 0.13 * (0.5 + 0.5 * math.sin(t * 5 + (hinten ? 1.4 : 0))) : (n == 1 ? 0.2 * stoss(da - 0.5, 0.5) : 0.0);
          _filz(c, Offset(sx, sy), hoert, hinten ? mische(filz, Colors.black, 0.25) : filz);
        } else {
          _stiefel(c, Offset(sx, sy), n == 1 && da > 0.7 ? 0.1 * stoss(da - 0.9, 0.4) : 0);
        }
      }
      // Der Saum vom Mantel.
      final f = filzig ? const Color(0xFF8B4A24) : mantel;
      c
        ..drawPath(Path()..moveTo(x - 7 - (filzig ? 3 : 0), -b.hoch - 2)..lineTo(x - 9 - (filzig ? 3 : 0), (weit ? -31 : -40))..quadraticBezierTo(x + 5, (weit ? -28.6 : -37.6), x + 19 + (filzig ? 3 : 0), (weit ? -31 : -40))..lineTo(x + 16, -b.hoch - 2)..close(), Paint()..color = f)
        ..drawPath(Path()..moveTo(x - 9 - (filzig ? 3 : 0), (weit ? -31 : -40))..quadraticBezierTo(x + 5, (weit ? -28.6 : -37.6), x + 19 + (filzig ? 3 : 0), (weit ? -31 : -40)), strich(mische(f, Colors.black, 0.3), 1));
    }

    paar(m - (weit ? 6 : 8) + weg, 7, true);
    if (kommt > 0) paar(m - (weit ? 96 : 74) + (weit ? 50 : 32) * kommt + weg, 9, false);
    // Er spricht nach unten.
    final zitate = Garten.zitate(saetze[_schuhe]);
    if (zitate.length > 1) {
      final o = Offset(m + (weit ? 14 : 13), -b.hoch + (weit ? 1 : 15));
      blase(c, o, zitate[0], sanft(z, 0.3, 0.6) * (1 - sanft(z, 1.6, 1.9)), gross: weit ? 4.4 : 5.6, drunter: true, links: !weit);
      blase(c, o, weit ? zitate[1] : zweizeilig(zitate[1]), sanft(z, 1.9, 2.2) * (1 - sanft(los, 0.4, 0.8)), gross: weit ? 4.4 : 5.6, drunter: true, links: !weit);
    }
    c.restore();
  }
}
