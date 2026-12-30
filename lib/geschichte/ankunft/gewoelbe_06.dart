import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, Viertel vor drei: vier Leute zum Zudecken, ein Stiefel im Kopf, zwei Fragewörter und eine leere Seite.
class AnkunftZweiVorZwoelf extends Ankunftsbild {
  AnkunftZweiVorZwoelf(super.look);

  static const _stiefel = 1, _worte = 2, _seite = 3;

  @override
  List<String> get atmo => const ['atmo_burgnacht', 'atmo_burgnacht', 'atmo_burgnacht', 'atmo_burgnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, tat: Tat.tippen((l) => l.ankunft_gw6_zudecken, Icons.bedtime_outlined, mal: 4, ab: 1, pause: 0.9, klang: (n) {
      Klang.instanz.spiele('hand_tuch', varianten: 1, laut: 0.45, nach: const Duration(milliseconds: 200));
      Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.3, tonhoehe: 1.14 - 0.09 * n, nach: const Duration(milliseconds: 600));
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_gw6_drehen, Icons.threesixty_rounded, dauer: 3.4, weg: 0.8, ab: 0.8, klang: (n) {
      if (n % 5 == 2) Klang.instanz.spiele('gang_leder', varianten: 4, laut: 0.3);
    })),
    Augenblick(zeile: 2, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_gw6_ausrollen, Icons.unfold_more_rounded, richtung: AxisDirection.down, dauer: 2.2, weg: 0.55, ab: 1.6, klang: (n) {
      if (n % 6 == 1) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.4, tonhoehe: 0.9 + 0.01 * n);
    })),
    Augenblick(zeile: 3, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_gw6_umblaettern, Icons.auto_stories_outlined, richtung: AxisDirection.left, dauer: 1.4, weg: 0.5, ab: 0.7, klang: (n) {
      if (n == 2) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.6);
      if (n == 20) Klang.instanz.spiele('stiftsitz', varianten: 1, laut: 0.5, nach: const Duration(milliseconds: 400));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _stiefel:
        _maleStiefel(c, b, a);
      case _worte:
        _maleWorte(c, b, a);
      case _seite:
        _maleSeite(c, b, a);
      default:
        _maleZudecken(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _zzz(Canvas c, Offset o, double t, {double wie = 1}) {
    for (var i = 0; i < 2; i++) {
      final z = (t * 0.24 + i * 0.5) % 1, p = o + Offset(3 * z + math.sin(z * 6), -9 * z), g = 0.8 + 0.9 * z;
      c.drawPath(Path()..moveTo(p.dx - g, p.dy - g)..lineTo(p.dx + g, p.dy - g)..lineTo(p.dx - g, p.dy + g)..lineTo(p.dx + g, p.dy + g), strich(Burg.creme.withValues(alpha: 0.75 * wie * math.sin(z * math.pi)), 0.45));
    }
  }

  // ------------------------------------------------------------------ Wie Kerzen auf einer Torte

  void _maleZudecken(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.16 : 0.94), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, kx = m + (weit ? 40 : 0);
    Burg.raum(c, b, kx, t, an: 0.36, kerzen: 0.3);
    Burg.kamin(c, kx, t, glut: 0.2 + 0.05 * math.sin(t * 1.1));
    // Jonas schläft im Sitzen, die Krone auf dem Ohr.
    final jx = weit ? m + 14 : m + 19, jy = weit ? 2.6 : 3.0;
    Burg.kiste(c, jx, y: jy + 0.6, b: 4.4, h: 5.6);
    Burg.jonas.sitze(c, Offset(jx, jy), zeit: t, sitz: 6, links: true, nickt: 0.3 + 0.03 * math.sin(t * 1.4), beugt: 0.12, augenZu: true, licht: 0.8, hand: const Offset(4.6, -12.6), andere: const Offset(4, -12.4), amKopf: (c) => Burg.krone(c, const Offset(-1.8, -2.8), g: 0.9, winkel: -0.7));
    _zzz(c, Offset(jx - 4, jy - 26), t + 0.4);
    // Vier, die gerade noch da waren. Du deckst einen nach dem anderen zu.
    final leute = [Burg.tomasz, Burg.zofia, Burg.dino, Burg.elif], l = weit ? m - 50 : m - 22, d = weit ? 14.0 : 12.0, y0 = weit ? 3.4 : 8.4;
    if (weit) {
      Burg.bank(c, l - 5, l + 3 * d + 6, y: y0 + 0.2);
    } else {
      Burg.bank(c, l - 4, l + 3 * d + 5, y: y0 + 0.2);
    }
    for (final (i, wer) in leute.indexed) {
      final zu = n > i ? (n == i + 1 ? sanft(da, 0.15, 0.6) : 1.0) : 0.0, kippt = n > i ? 1.0 : (n == i ? 0.45 + 0.3 * math.sin(t * 1.7) : 0.2 + 0.1 * math.sin(t + i));
      wer.sitze(c, Offset(l + d * i, y0), zeit: t + i, licht: 0.84, nickt: 0.42 * kippt, beugt: 0.16 * kippt * (i.isOdd ? 1 : 0.6), augenZu: n > i || (n == i && math.sin(t * 1.7) > 0.2), hand: const Offset(5, -12.8), andere: const Offset(4.4, -12.6));
      if (zu > 0) {
        c
          ..save()
          ..translate(0, -14 * (1 - zu));
        Burg.umhang(c, Offset(l + d * i, y0 + 0.4), Burg.decken[(i * 2 + 1) % 6].withValues(alpha: math.min(1, zu * 2)));
        c.restore();
        _zzz(c, Offset(l + d * i + 2, y0 - 27), t + i * 0.6, wie: zu);
      }
    }
    // Und du, mit dem Stapel Decken.
    final wo = n == 0 ? 0.0 : (n - 1).toDouble(), x = l + d * wo + (weit ? 7.4 : 6.4), rueckt = n > 1 ? sanft(da, 0, 0.3) : 1.0, hebt = n > 0 ? stoss(da, 0.7) : 0.0;
    c
      ..save()
      ..translate(x - d * (1 - rueckt), y0 + 4)
      ..scale(-1, 1);
    _du.male(c, weg: x, tempo: rueckt < 1 ? 0.6 : 0, licht: 0.94, zeit: t, beugt: 0.06 + 0.1 * hebt, nickt: 0.06, hand: Offset(6.4 + 1.6 * hebt, -15 - 5 * hebt), andere: const Offset(4.6, -14.4), inDerAnderen: (c) {
      for (var i = 0; i < 4 - n; i++) {
        c.drawRRect(RRect.fromLTRBR(-2, -1.6 - 1.7 * i, 4.6, 0 - 1.7 * i, const Radius.circular(0.7)), Paint()..color = Burg.decken[((3 - i) * 2 + 1) % 6]);
      }
    });
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Erst in der Hand, jetzt im Kopf

  void _maleStiefel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(_stiefel), dx = m - (weit ? 16 : 11);
    Burg.raum(c, b, dx + 21, t, an: 0.34, kerzen: 0.5);
    schein(c, Offset(dx - 20, -8), 36, const Color(0xFFFF9A40), 0.26);
    Burg.kiste(c, dx, y: 3.6);
    c
      ..save()
      ..translate(dx, 3);
    _du.sitze(c, licht: 0.95, zeit: t, nickt: -0.05 + 0.04 * math.sin(t * 0.9), hand: const Offset(4.4, -20), andere: const Offset(5, -13.2));
    c.restore();
    final o = Offset(m + (weit ? 13 : 7), weit ? -33 : -46), g = weit ? 0.94 : 0.94;
    Burg.gedanke(c, o, 46 * g, 31 * g, Offset(dx + 3, -28), sanft(a.her(_stiefel), 0.1, 0.6));
    if (a.her(_stiefel) > 0.4) {
      // Eine ganze Drehung, so weit wie deine Hand zieht. Die Sohle hält er für sich.
      final w = p * 2 * math.pi, cw = math.cos(w), breit = cw.abs() < 0.16 ? 0.16 * (cw < 0 ? -1.0 : 1.0) : cw;
      c
        ..save()
        ..translate(o.dx - 2.4 * breit, o.dy + 9.4 * g + 0.5 * math.sin(t * 1.6))
        ..scale(breit * 1.0, 1);
      Burg.stiefel(c, Offset.zero, g: 1.9 * g, farbe: mische(const Color(0xFF7A4A34), Burg.tinte, 0.3 * (1 - cw.abs())));
      c.restore();
      for (var i = 0; i < 2; i++) {
        final r = Rect.fromCenter(center: o + Offset(0, 10.6 * g), width: 24 * g, height: 4.4);
        c.drawArc(r, (i == 0 ? 0.3 : 0.3 + math.pi) + w, 1.9, false, strich(const Color(0xFFC9A35A), 0.7));
      }
      for (var i = 0; i < 3; i++) {
        schreibe(c, '?', o + Offset(-15 + 15.0 * i + math.sin(t + i), -7.0 + (i == 1 ? -3 : 0) + 0.8 * math.sin(t * 1.4 + i * 2)), gross: 4.4, farbe: const Color(0xFF8A7A66), alpha: 0.35 + 0.65 * sanft(p, 0.2 + 0.25 * i, 0.4 + 0.25 * i));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Wer, das ist nur ein Name. Was, das ist eine Geschichte

  /// Das erste Wort eines Satzes, ohne Satzzeichen.
  static String _erstes(String s) => s.trim().split(' ').first.replaceAll(RegExp(r'[^\p{L}’]', unicode: true), '');

  void _maleWorte(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.06 : 0.94), m = b.breit / 2, t = a.zeit, p = a.anteil(_worte), da = a.her(_worte), saetzeHier = saetze[2].split(RegExp(r'(?<=[.!?]) '));
    Burg.raum(c, b, m, t, an: 0.3, kerzen: 0.4);
    schein(c, Offset(m, -24), 60, Burg.warm, 0.3);
    final d = weit ? 26.0 : 15.0, oy = weit ? -47.0 : -56.0;
    // Links ein Schildchen, wie man es an einen Koffer hängt.
    final auf = sanft(da, 0.2, 0.6), pendelt = 0.08 * math.sin(t * 1.3);
    c
      ..drawLine(Offset(m - d - 14, oy), Offset(m + d + 14, oy), strich(Burg.balken, 1.6))
      ..save()
      ..translate(m - d, oy)
      ..rotate(pendelt);
    c.drawLine(Offset.zero, const Offset(0, 8), strich(Burg.creme, 0.4));
    if (auf > 0) {
      c
        ..drawPath(Path()..moveTo(-7.4, 12)..lineTo(0, 7.4)..lineTo(7.4, 12)..lineTo(7.4, 21)..lineTo(-7.4, 21)..close(), Paint()..color = const Color(0xFFF3E2BC))
        ..drawCircle(const Offset(0, 10), 0.8, Paint()..color = Burg.balken);
      schreibe(c, _erstes(saetzeHier.first), const Offset(0, 16.4), gross: 6, farbe: Burg.tinte, alpha: auf);
    }
    c.restore();
    // Rechts eine Rolle, die nicht aufhört.
    final hell = sanft(da, 0.9, 1.3), lang = 13 + (weit ? 44.0 : 50.0) * p, r = Rect.fromLTRB(m + d - 11, oy + 1, m + d + 11, oy + 1 + lang);
    c
      ..drawRect(r.shift(const Offset(0.8, 0.9)), Paint()..color = const Color(0x55000000))
      ..drawRect(r, Paint()..color = const Color(0xFFFFF8E6))
      ..save()
      ..clipRect(r);
    final wort = saetzeHier.length > 2 ? _erstes(saetzeHier[2]) : '';
    schreibe(c, wort, Offset(m + d, oy + 8), gross: 6, farbe: Burg.tinte, alpha: hell);
    for (var i = 0; i < 11; i++) {
      final y = oy + 15.4 + 4.2 * i;
      if (i % 4 == 2) {
        // Zwischendrin kleine Bilder: Uhr, Kerze, Tür. Mehr weiß man noch nicht.
        final q = Offset(m + d + 6, y + 1);
        switch (i ~/ 4) {
          case 0:
            c
              ..drawCircle(q, 2.8, strich(const Color(0xFF5A6A8C), 0.5))
              ..drawLine(q, q + const Offset(-0.5, -2), strich(const Color(0xFF5A6A8C), 0.5))
              ..drawLine(q, q + const Offset(-0.3, -1.3), strich(const Color(0xFF5A6A8C), 0.6));
          case 1:
            Burg.kerze(c, q + const Offset(0, 2.6), t, hoch: 3, an: 0);
          case _:
            c.drawPath(Path()..moveTo(q.dx - 2, q.dy + 2.6)..lineTo(q.dx - 2, q.dy - 1)..quadraticBezierTo(q.dx, q.dy - 4, q.dx + 2, q.dy - 1)..lineTo(q.dx + 2, q.dy + 2.6)..close(), strich(const Color(0xFF5A6A8C), 0.5));
        }
        Burg.zeile(c, Offset(m + d - 9, y), 10, const Color(0xFF5A6A8C), saat: i);
      } else {
        Burg.zeile(c, Offset(m + d - 9, y), 17.0 - 5 * wuerfel(i + 4), const Color(0xFF5A6A8C), saat: i);
      }
    }
    c
      ..restore()
      ..drawRRect(RRect.fromLTRBR(m + d - 12.4, oy - 1.4, m + d + 12.4, oy + 1.4, const Radius.circular(1.2)), Paint()..color = Burg.holzHell)
      ..drawOval(Rect.fromCenter(center: Offset(m + d, oy + 1 + lang), width: 23, height: 3 + 1.6 * (1 - p)), Paint()..color = const Color(0xFFE8DABA))
      ..drawOval(Rect.fromCenter(center: Offset(m + d, oy + 1 + lang), width: 23, height: 3 + 1.6 * (1 - p)), strich(const Color(0xFFB9A67E), 0.4));
    // Du davor, klein.
    c
      ..save()
      ..translate(m - (weit ? 2 : 1), 5);
    _du.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, nickt: -0.12 + 0.18 * p, hand: Offset.lerp(const Offset(3, -12.6), Offset(9, -24 + 11 * p), sanft(p, 0, 0.1))!, andere: const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Du schreibst keinen Namen darauf

  void _maleSeite(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_seite), f = a.fertigHer(_seite), y0 = weit ? -30.0 : -34.0, hb = weit ? 34.0 : 27.0, hh = weit ? 44.0 : 38.0;
    // Der Tisch von oben, Kerzenlicht.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF4A3226));
    for (var i = -1; i < 12; i++) {
      c.drawLine(Offset(-2, -b.hoch + 11.0 * i), Offset(b.breit + 2, -b.hoch + 11.0 * i + 1), strich(const Color(0xFF38241B), 0.8));
    }
    schein(c, Offset(m + (weit ? 54 : 20), y0 - 16), 80, Burg.warm, 0.62 + 0.03 * math.sin(t * 8));
    final o = Offset(m, y0);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.03);
    c
      ..drawRRect(RRect.fromLTRBR(-hb - 1.2, -hh / 2 - 1.2, hb + 1.2, hh / 2 + 1.6, const Radius.circular(1.4)), Paint()..color = const Color(0xFF2A2036))
      ..drawRect(Rect.fromLTRB(-hb, -hh / 2, 0, hh / 2), Paint()..color = const Color(0xFFF6ECD4))
      ..drawRect(Rect.fromLTRB(0, -hh / 2, hb, hh / 2), Paint()..color = const Color(0xFFFFF8E6));
    void linien(double von, double bis) {
      for (var i = 0; i < 9; i++) {
        final y = -hh / 2 + 6 + i * (hh - 9) / 8.4;
        c.drawLine(Offset(von, y), Offset(bis, y), strich(const Color(0x555A7AB0), 0.22));
      }
    }

    void voll(double von, double breit, int saat) {
      for (var i = 0; i < 8; i++) {
        final y = -hh / 2 + 5 + i * (hh - 9) / 8.4;
        Burg.zeile(c, Offset(von, y), breit * (0.7 + 0.28 * wuerfel(i + saat)), const Color(0xFF38405E), saat: i + saat, d: 0.6);
      }
    }

    linien(-hb + 2, -2);
    voll(-hb + 3, hb - 6, 3);
    linien(2, hb - 2);
    // Die Seite wandert mit der Hand nach links.
    if (p < 0.995) {
      final w = math.cos(p * math.pi), x = hb * w, wolbt = 5 * math.sin(p * math.pi);
      final blatt = Path()..moveTo(0, -hh / 2)..quadraticBezierTo(x * 0.5, -hh / 2 - wolbt, x, -hh / 2 - wolbt * 0.7)..lineTo(x, hh / 2 - wolbt * 0.7)..quadraticBezierTo(x * 0.5, hh / 2 - wolbt, 0, hh / 2)..close();
      c
        ..drawPath(blatt.shift(const Offset(0.8, 1)), Paint()..color = const Color(0x44000000))
        ..drawPath(blatt, Paint()..color = mische(const Color(0xFFFFF8E6), const Color(0xFFD9C9A4), math.sin(p * math.pi)));
      if (p < 0.45) {
        c
          ..save()
          ..clipPath(blatt)
          ..translate(0, -wolbt * 0.6)
          ..scale(w.clamp(0.01, 1.0), 1);
        voll(3, hb - 6, 21);
        c.restore();
      }
    }
    c.drawLine(Offset(0, -hh / 2), Offset(0, hh / 2), strich(const Color(0x66907A58), 0.8));
    // Der Bleistift liegt bereit. Ein Punkt wartet, wo sonst der Name steht.
    final legt = f < 0 ? 0.0 : sanft(f, 0.2, 0.7);
    if (legt > 0) {
      c
        ..save()
        ..translate(hb * 0.52 + 14 * (1 - legt), 3 - 10 * (1 - legt))
        ..rotate(-0.5)
        ..drawRect(const Rect.fromLTRB(-11, -0.9, 9, 0.9), Paint()..color = const Color(0xFFE2B13C))
        ..drawRect(const Rect.fromLTRB(9, -0.9, 10.6, 0.9), Paint()..color = const Color(0xFFD5DEE8))
        ..drawRect(const Rect.fromLTRB(10.6, -0.9, 12.4, 0.9), Paint()..color = const Color(0xFFD9737C))
        ..drawPath(Path()..moveTo(-11, -0.9)..lineTo(-14, 0)..lineTo(-11, 0.9)..close(), Paint()..color = const Color(0xFFF3DDB0))
        ..drawPath(Path()..moveTo(-13, -0.3)..lineTo(-14, 0)..lineTo(-13, 0.3)..close(), Paint()..color = Burg.tinte)
        ..restore();
    }
    c.restore();
    if (weit) Burg.kerze(c, Offset(m + 54, y0 - 8), t, hoch: 9);
    c.restore();
  }

}
