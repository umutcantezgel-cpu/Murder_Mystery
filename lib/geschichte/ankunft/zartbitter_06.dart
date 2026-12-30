import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'schokolade.dart';
import 'stand.dart';
import 'villa.dart';

/// Zartbitter 1908, Viertel nach drei: eine Minute, die sich zieht, ein Tintenfass vor dem Fenster, eine Uhr mit
/// Mitteilungsbedürfnis und die Frage, wann eigentlich morgen ist.
class AnkunftWannIstMorgen extends Ankunftsbild {
  AnkunftWannIstMorgen(super.look);

  static const _tinte = 1, _uhr = 2, _morgen = 3;

  @override
  List<String> get atmo => const ['atmo_schokonacht', 'atmo_schokonacht', 'atmo_schokonacht', 'atmo_schokonacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb6_warten, Icons.hourglass_empty_rounded, dauer: 5.4, ab: 0.6, klang: (n) {
      if (n.isOdd && n < 19) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.45);
      if (n == 12) Klang.instanz.spiele('eigen_seufzt', varianten: 2, laut: 0.4);
      if (n == 20) Klang.instanz.spiele('rasten', varianten: 3, laut: 0.7, tonhoehe: 0.8);
    })),
    Augenblick(zeile: _tinte, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb6_eintauchen, Icons.water_drop_outlined, mal: 3, ab: 1.6, pause: 0.9, klang: (n) {
      Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.4, tonhoehe: 0.8 + 0.1 * n);
      if (n == 2) Klang.instanz.spiele('feder', varianten: 3, laut: 0.6, nach: const Duration(milliseconds: 300));
    })),
    Augenblick(zeile: _uhr, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb6_hinhoeren, Icons.hearing_rounded, mal: 3, ab: 1, pause: 0.9, klang: (n) {
      if (n < 3) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.8, tonhoehe: n == 1 ? 1.1 : 0.95);
      if (n == 3) Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.3, tonhoehe: 1.5);
    })),
    Augenblick(zeile: _morgen, nach: 3.2, tat: Tat.halten((l) => l.ankunft_zb6_abwarten, Icons.hourglass_bottom_rounded, dauer: 5, ab: 2.4, klang: (n) {
      if (n % 4 == 1) Klang.instanz.spiele('rasten', varianten: 3, laut: 0.25, tonhoehe: 0.7 + 0.02 * n);
      if (n == 10) Klang.instanz.spiele('regung_stuhl', varianten: 2, laut: 0.35);
      if (n == 20) Klang.instanz.spiele('taste_spieluhr_69', varianten: 1, laut: 0.35);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static const _dunkelblau = Color(0xFF14132E);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _tinte:
        _maleTinte(c, b, a);
      case _uhr:
        _maleUhr(c, b, a);
      case _morgen:
        _maleMorgen(c, b, a);
      default:
        _maleWarten(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _bank(Canvas c, double l, double r) => c
    ..drawRect(Rect.fromLTRB(l, -3.2, r, -1.6), Paint()..color = const Color(0xFF8A5A3E))
    ..drawRect(Rect.fromLTRB(l + 1, -1.6, l + 2.6, 4), Paint()..color = const Color(0xFF6E4630))
    ..drawRect(Rect.fromLTRB(r - 2.6, -1.6, r - 1, 4), Paint()..color = const Color(0xFF6E4630));

  /// Die Wächteruhr: ein Wecker im Lederkoffer, Mitte unten in [o].
  static void waechteruhr(Canvas c, Offset o, double g, double stunden, {double winkel = 0, double mund = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g)
      ..drawPath(Path()..moveTo(-6, -11)..quadraticBezierTo(0, -20, 6, -11), strich(const Color(0xFF5E3420), 1.4))
      ..drawRRect(RRect.fromLTRBR(-8, -14.6, 8, 0, const Radius.circular(4)), Paint()..color = const Color(0xFF8A5030))
      ..drawRRect(RRect.fromLTRBR(-7.2, -13.8, 7.2, -0.8, const Radius.circular(3.4)), strich(const Color(0xFFD9A878), 0.35));
    Schoko.uhr(c, const Offset(0, -7.6), 4.8, stunden, rahmen: Schoko.messing);
    // Ein Schlüsselloch, gleich darunter. Mit ein bisschen Fantasie ist es ein Mund.
    c
      ..drawOval(Rect.fromCenter(center: const Offset(0, -1.6), width: 1.5 + 1.6 * mund, height: 0.9 + 1 * mund), Paint()..color = Schoko.dunkel)
      ..restore();
  }

  // ------------------------------------------------------------------ Eine Minute

  void _maleWarten(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1.04), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), ruck = f >= 0 ? stoss(f, 0.4) : 0.0;
    Schoko.stube(c, b, m, hell: 0.85);
    // Die Uhr hängt genau in der Mitte. Viertel nach drei.
    final u = Offset(m, weit ? -39 : -47), r = weit ? 8.0 : 9.0;
    schein(c, u, 22, const Color(0xFFFFE2A0), 0.3);
    c
      ..save()
      ..translate(u.dx, u.dy)
      ..rotate(0.05 * ruck * math.sin(t * 50));
    Schoko.uhr(c, Offset.zero, r, 3.25 + (f >= 0 ? 1 / 60 : 0));
    // Der Sekundenzeiger braucht sehr lange.
    final sek = f >= 0 ? 0.0 : p * 2 * math.pi, d = Offset(math.sin(sek), -math.cos(sek));
    c
      ..drawLine(-d * r * 0.2, d * r * 0.82, strich(Schoko.rot, 0.35))
      ..drawCircle(Offset.zero, 0.8, Paint()..color = Schoko.rot)
      ..restore();
    if (weit) Schoko.druckmesser(c, Offset(m + 53, -33), 0.9, t);
    // Du links, Balduin rechts, dazwischen das Warten.
    final x = m - (weit ? 30 : 17), bx = m + (weit ? 30 : 17), muede = sanft(p, 0.1, 0.9) * (f >= 0 ? 1 - sanft(f, 0.05, 0.2) : 1);
    _bank(c, x - 10, x + 10);
    _bank(c, bx - 10, bx + 10);
    c
      ..save()
      ..translate(x, 4);
    _du.sitze(c, zeit: t, licht: 0.95, sitz: 7.2, nickt: 0.34 * muede + 0.03 * math.sin(t * 1.4), beugt: 0.14 * muede, augenZu: muede > 0.75 || (t % 3.4) < 0.14, hand: Offset.lerp(const Offset(5.2, -13.4), const Offset(3.6, -20.2), sanft(p, 0.05, 0.2))!, andere: const Offset(5, -13));
    c.restore();
    final daumen = t * 5;
    Schoko.balduin.sitze(c, Offset(bx, 4), zeit: t, links: true, licht: 0.95, sitz: 7.2, nickt: 0.05 * math.sin(t * 0.9), hand: Offset(5.4 + 0.5 * math.cos(daumen), -13 + 0.4 * math.sin(daumen)), andere: Offset(5.4 - 0.5 * math.cos(daumen), -13 - 0.4 * math.sin(daumen)), amKopf: Schoko.bart);
    // Eine Spinne hat Zeit. Sie fängt an deinem Hut an.
    final hut = Offset(x + 3.4 + 2.2 * muede, -27.4 + 2.6 * muede), spinnt = sanft(p, 0.05, 0.85), oben = Offset(x - (weit ? 17 : 12), -b.hoch + 2);
    if (spinnt > 0) {
      final faden = strich(const Color(0x99F4F0E8), 0.25);
      for (var i = 0; i < 4; i++) {
        final q = sanft(spinnt, i * 0.1, i * 0.1 + 0.25), von = hut + Offset(-1.6 * i, 0.2 * i), bis = oben + Offset(6.0 * i, 0);
        c.drawLine(von, Offset.lerp(von, bis, q)!, faden);
      }
      for (var k = 1; k < 6; k++) {
        if (spinnt < 0.35 + 0.1 * k) break;
        final q = k / 9, l = Offset.lerp(hut, oben, q)!, rr = Offset.lerp(hut + const Offset(-4.8, 0.6), oben + const Offset(18, 0), q)!;
        c.drawPath(Path()..moveTo(l.dx, l.dy)..quadraticBezierTo((l.dx + rr.dx) / 2, (l.dy + rr.dy) / 2 + 2, rr.dx, rr.dy), faden);
      }
      final s = Offset.lerp(oben + const Offset(6, 0), hut + const Offset(-1, -9), spinnt)! + Offset(math.sin(t * 2) * 0.6, 0);
      for (var i = 0; i < 4; i++) {
        final w = 0.5 * math.sin(t * 9 + i);
        c
          ..drawLine(s, s + Offset(-2.2, -1.4 + i * 0.9 + 0.4 * w), strich(Schoko.dunkel, 0.3))
          ..drawLine(s, s + Offset(2.2, -1.4 + i * 0.9 - 0.4 * w), strich(Schoko.dunkel, 0.3));
      }
      c.drawCircle(s, 1.2, Paint()..color = Schoko.dunkel);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Wie in einem Tintenfass

  void _maleTinte(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1.04), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, z = a.her(_tinte);
    Schoko.stube(c, b, m, hell: 0.75);
    // Das Fenster, und dahinter steht die Tinte bis fast oben.
    final r = weit ? Rect.fromLTRB(m - 6, -48, m + 50, -12) : Rect.fromLTRB(m - 27, -64, m + 27, -31), schwappt = n > 0 ? 2.4 * math.exp(-da * 1.4) * math.sin(da * 7) : 0.0, pegel = r.top + 9;
    c
      ..drawRect(r.inflate(2.4), Paint()..color = const Color(0xFF4A2A1E))
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF2B3260), Color(0xFF454C86)]);
    for (var i = 0; i < 7; i++) {
      c.drawCircle(Offset(r.left + r.width * wuerfel(i + 2), r.top + 6 * wuerfel(i + 30)), 0.35, Paint()..color = const Color(0xFFFFF3C8));
    }
    final spiegel = Path()..moveTo(r.left, r.bottom);
    for (var x = r.left; x <= r.right + 0.1; x += 2) {
      spiegel.lineTo(x, pegel + 0.9 * math.sin(x * 0.24 + t * 1.6) + schwappt * math.cos((x - r.center.dx) * 0.1));
    }
    spiegel
      ..lineTo(r.right, r.bottom)
      ..close();
    c.drawPath(spiegel, Paint()..color = _dunkelblau);
    // Eine Feder von dort, wo es hell ist. Sie taucht ein, sie rührt, sie tropft.
    final fx = r.center.dx + (weit ? 8 : 6) + (n == 2 ? 7 * math.sin(da * 5) * math.exp(-da) : 0), taucht = n == 0 ? 0.0 : (n < 3 ? 1.0 : 1 - sanft(da, 0, 0.5)), auf = n == 1 ? Curves.easeOut.transform(sanft(da, 0, 0.35)) : taucht;
    c
      ..save()
      ..translate(fx, pegel - 13 + 21 * auf)
      ..rotate(0.34 + (n == 2 ? 0.2 * math.sin(da * 5) * math.exp(-da) : 0))
      ..drawPath(Path()..moveTo(0, 6)..cubicTo(-7, -4, -7, -18, 1, -34)..cubicTo(8, -20, 7, -6, 0.8, 6)..close(), Paint()..color = const Color(0xFFF4F0E4))
      ..drawPath(Path()..moveTo(0.4, 6)..quadraticBezierTo(-0.6, -14, 1, -32), strich(const Color(0xFFC9BFA8), 0.6));
    for (var i = 0; i < 6; i++) {
      c.drawLine(Offset(0.2, 1.0 - i * 5), Offset(-4.6, -4.0 - i * 5), strich(const Color(0xFFDDD4BE), 0.35));
    }
    c
      ..drawPath(Path()..moveTo(-0.9, 5)..lineTo(1.6, 5)..lineTo(0.5, 12)..close(), Paint()..color = auf > 0.4 || n >= 3 ? _dunkelblau : const Color(0xFFC9BFA8))
      ..restore();
    // Was unter dem Spiegel ist, sieht man kaum.
    c
      ..save()
      ..clipPath(spiegel)
      ..drawRect(r, Paint()..color = _dunkelblau.withValues(alpha: 0.8));
    for (var i = 0; i < 9; i++) {
      final q = (t * 0.12 + wuerfel(i)) % 1;
      c.drawCircle(Offset(r.left + r.width * wuerfel(i + 11) + math.sin(t + i), r.bottom - (r.height - 8) * q), 0.5 + 0.5 * wuerfel(i + 4), strich(const Color(0xFF4A4C8C), 0.3));
    }
    c
      ..restore()
      ..restore()
      ..drawLine(r.topCenter, r.bottomCenter, strich(const Color(0xFF4A2A1E), 1.3))
      ..drawLine(Offset(r.left, r.center.dy), Offset(r.right, r.center.dy), strich(const Color(0xFF4A2A1E), 1.3))
      ..drawRect(Rect.fromLTRB(r.left - 4, r.bottom + 2, r.right + 4, r.bottom + 4), Paint()..color = const Color(0xFF6E4630));
    // Beim dritten Mal kommt ein Tropfen durch.
    if (n >= 3) {
      final q = sanft(da, 0.3, 2.4), tx = r.right - r.width * 0.2, y0 = r.bottom + 1, y = y0 + (weit ? 13 : 24) * q;
      c
        ..drawLine(Offset(tx, y0), Offset(tx, y), strich(_dunkelblau, 1.1))
        ..drawPath(Path()..moveTo(tx, y - 3)..quadraticBezierTo(tx - 2.2, y + 0.4, tx, y + 1.2)..quadraticBezierTo(tx + 2.2, y + 0.4, tx, y - 3)..close(), Paint()..color = _dunkelblau)
        ..drawCircle(Offset(tx - 0.6, y - 0.4), 0.3, Paint()..color = Colors.white);
    }
    final bx = m - (weit ? 24 : 8);
    Schoko.balduin.male(c, Offset(bx, 4), zeit: t, nickt: -0.12, hand: const Offset(4, -12), andere: const Offset(3, -11.6), amKopf: Schoko.bart, licht: 0.85);
    c
      ..save()
      ..translate(bx - (weit ? 18 : 14), 4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, nickt: -0.12);
    c.restore();
    final satz = Garten.zitate(saetze[_tinte]).firstOrNull ?? '';
    blase(c, Offset(bx + (weit ? -1 : 2), -24.4), weit ? zweizeilig(satz) : satz, sanft(z, 0.3, 0.6) * (1 - sanft(n > 0 ? da : 0, 0, 0.3) * (n == 1 ? 1 : 0)) * (n > 1 ? 0 : 1), gross: 3.6, links: weit);
    c.restore();
  }

  // ------------------------------------------------------------------ Als hätte sie etwas zu sagen

  void _maleUhr(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Schoko.stube(c, b, m, hell: 0.85);
    Schoko.druckmesser(c, weit ? Offset(m - 36, -38) : Offset(m - 14, -57), weit ? 1.7 : 1.3, t, nadel: 0.2 + 0.03 * (n > 0 ? stoss(da, 0.3) : 0));
    // Der Tisch, ganz nah, und darauf die Uhr.
    final ty = weit ? -4.0 : -12.0, ux = m + (weit ? 4 : -9), hopst = n > 0 ? stoss(da, 0.3) : stoss(t % 1, 0.14) * 0.3, tick = (t % 2) < 1 ? 1.0 : -1.0;
    verlauf(c, Rect.fromLTRB(-2, ty, b.breit + 2, b.tief + 2), const [Color(0xFFA8683E), Color(0xFF4A2818)]);
    c
      ..drawRect(Rect.fromLTRB(-2, ty, b.breit + 2, ty + 1), Paint()..color = const Color(0xFFC98A58))
      ..drawOval(Rect.fromCenter(center: Offset(ux, ty + 5), width: 34, height: 4), Paint()..color = const Color(0x55301008));
    waechteruhr(c, Offset(ux, ty + 5 - 2.4 * hopst), 1.75, 3.27, winkel: 0.07 * tick * (n > 0 ? 1 : 0.4) + (n >= 3 ? 0.12 : 0), mund: n > 0 ? stoss(da, 0.6) : 0);
    // Du kommst mit dem Ohr so nah heran, wie es geht.
    final nah = n / 3 + (n > 0 ? (sanft(da, 0, 0.4) - 1) / 3 : 0), g = weit ? 2.0 : 1.75, x = m + (weit ? 54 : 24) - (weit ? 16 : 5) * nah;
    c
      ..save()
      ..translate(x, ty + (weit ? 41 : 38))
      ..scale(-g, g);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.18 + 0.16 * nah, nickt: 0.1 * nah, augenZu: n >= 3, hand: Offset.lerp(const Offset(3, -13), const Offset(2.6, -22.6), sanft(nah, 0, 0.4)), schatten: false);
    c.restore();
    if (n > 0) {
      final o = Offset(ux + (weit ? -6 : -3), ty - 23), text = n == 1 ? l.ankunft_zb6_tick : (n == 2 ? l.ankunft_zb6_tack : '…');
      blase(c, o, text, sanft(da, 0, 0.25), gross: n == 3 ? 6 : 5, links: true);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Das kommt darauf an

  void _maleMorgen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1.04), m = b.breit / 2, t = a.zeit, p = a.anteil(_morgen), f = a.fertigHer(_morgen), z = a.her(_morgen);
    Schoko.stube(c, b, m, hell: 0.85);
    if (weit) Schoko.druckmesser(c, Offset(m - 54, -33), 0.9, t);
    final x = m - (weit ? 24 : 18), bx = m + (weit ? 22 : 15), denkt = p > 0 && f < 0 ? 1.0 : 0.0;
    _bank(c, x - 9, x + 9);
    _bank(c, bx - 9, bx + 9);
    // Zwischen euch ein Tischchen mit der Uhr. Sie sagt jetzt nichts mehr.
    c
      ..drawRect(Rect.fromLTRB(m - 6, -7, m + 5, -5.6), Paint()..color = const Color(0xFF9A6240))
      ..drawRect(Rect.fromLTRB(m - 1.2, -5.6, m + 0.2, 4), Paint()..color = const Color(0xFF6E4630));
    waechteruhr(c, Offset(m - 0.5, -7), 0.5, 3.29, winkel: 0.03 * math.sin(t * 6));
    c
      ..save()
      ..translate(x, 4);
    _du.sitze(c, zeit: t, licht: 0.95, sitz: 7.2, nickt: -0.05 + 0.03 * math.sin(t * 1.3), hand: const Offset(5.2, -13.4));
    c.restore();
    Schoko.balduin.sitze(c, Offset(bx, 4), zeit: t, links: true, licht: 0.95, sitz: 7.2, nickt: -0.24 * denkt * sanft(p, 0, 0.1) + 0.04 * math.sin(t * 2) * denkt, hand: Offset.lerp(const Offset(5.2, -13.2), const Offset(3.6, -20), denkt > 0 ? sanft(p, 0, 0.1) : 0)!, amKopf: Schoko.bart);
    // In seinem Kopf dreht sich die Welt: Tag, Nacht, Tag, Nacht.
    final auf = f < 0 ? sanft(p, 0.02, 0.12) : 1 - sanft(f, 0, 0.3), o = Offset(m + (weit ? 6 : 1), weit ? -38 : -53), r = weit ? 8.4 : 11.0;
    if (auf > 0) {
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset.lerp(Offset(bx - 4, -25), o + Offset(3, r), (i + 0.6) / 3.4)!, 0.7 + 0.5 * i, Paint()..color = Schoko.creme.withValues(alpha: auf));
      }
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(auf)
        ..drawCircle(Offset.zero, r + 1.4, Paint()..color = Schoko.creme)
        ..clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)))
        ..rotate(p * p * math.pi * 7);
      c
        ..drawRect(Rect.fromLTRB(-r, -r, r, 0), Paint()..color = const Color(0xFF8FCBE6))
        ..drawRect(Rect.fromLTRB(-r, 0, r, r), Paint()..color = const Color(0xFF232E52))
        ..drawCircle(Offset(0, -r * 0.55), r * 0.24, Paint()..color = const Color(0xFFFFD35C))
        ..drawCircle(Offset(0, r * 0.55), r * 0.22, Paint()..color = const Color(0xFFF7F1E4))
        ..drawCircle(Offset(r * 0.1, r * 0.5), r * 0.2, Paint()..color = const Color(0xFF232E52));
      for (var i = 0; i < 8; i++) {
        final w = i * math.pi / 4;
        c.drawLine(Offset(math.cos(w) * r * 0.3, -r * 0.55 + math.sin(w) * r * 0.3), Offset(math.cos(w) * r * 0.38, -r * 0.55 + math.sin(w) * r * 0.38), strich(const Color(0xFFFFD35C), 0.6));
      }
      for (var i = 0; i < 5; i++) {
        c.drawCircle(Offset(-r * 0.7 + r * 1.4 * wuerfel(i + 3), r * (0.2 + 0.6 * wuerfel(i + 8))), 0.35, Paint()..color = const Color(0xFFFFF3C8));
      }
      c.restore();
    }
    final zitate = Garten.zitate(saetze[_morgen]);
    if (zitate.length > 3) {
      blase(c, Offset(x + 3, -23), weit ? '${zitate[0]} ${zitate[1]}' : zweizeilig('${zitate[0]} ${zitate[1]}'), sanft(z, 0.3, 0.6) * (1 - sanft(p, 0.01, 0.06)), gross: weit ? 3.6 : 3.4);
      blase(c, Offset(bx - 4, -23), zweizeilig('${zitate[2]}, ${zitate[3]}'), f >= 0 ? sanft(f, 0.5, 0.8) : 0, gross: weit ? 3.6 : 3, links: true);
    }
    c.restore();
  }
}
