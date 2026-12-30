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

/// Zartbitter 1908, ein Uhr nachts: eine Glocke auf Zehenspitzen, sehr viel Marmor, ein Regal voller Hasen und ein Deckel.
class AnkunftPolitur extends Ankunftsbild {
  AnkunftPolitur(super.look);

  static const _marmor = 1, _regal = 2, _deckel = 3;

  @override
  List<String> get atmo => const ['atmo_schnee', 'atmo_schokonacht', 'atmo_schokonacht', 'atmo_schokonacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb4_laeuten, Icons.notifications_none_rounded, mal: 1, ab: 1, klang: (n) => Klang.instanz.spiele('tisch_glocke', varianten: 2, laut: 0.25, tonhoehe: 1.3))),
    Augenblick(zeile: _marmor, nach: 1.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb4_ansehen, Icons.open_in_full_rounded, dauer: 5, ab: 0.8, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.4);
      if (n % 4 == 0) Klang.instanz.spiele('schritt_stein', varianten: 5, laut: 0.12, tonhoehe: 0.7 + 0.02 * n);
    })),
    Augenblick(zeile: _regal, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb4_vorstellen, Icons.cloud_outlined, dauer: 5, ab: 1, klang: (n) {
      if (n == 3) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.5);
      if (n == 9) Klang.instanz.spiele('eigen_seufzt', varianten: 2, laut: 0.3, tonhoehe: 1.3);
      if (n == 19) Klang.instanz.spiele('hand_becher', varianten: 2, laut: 0.4);
    })),
    Augenblick(zeile: _deckel, nach: 2.8, tat: Tat.halten((l) => l.ankunft_zb4_ausstrecken, Icons.back_hand_outlined, dauer: 4, ab: 0.8, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('ding_poch', varianten: 3, laut: 0.3, tonhoehe: 0.8);
      if (n > 14 && n.isOdd) Klang.instanz.spiele('tisch_blech', varianten: 3, laut: 0.16, tonhoehe: 1.5);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _marmor:
        _maleMarmor(c, b, a);
      case _regal:
        _maleRegal(c, b, a);
      case _deckel:
        _maleDeckel(c, b, a);
      default:
        _maleGlocke(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Ganz leise

  void _maleGlocke(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Winter.himmel(c, b);
    Winter.zeile(c, b, 30, hoch: 24, saat: 8, licht: 0.2);
    final gx = m + (weit ? 26 : 8);
    // Ein Pfosten vom Tor mit einem kleinen Dach, darunter hängt die Glocke.
    c
      ..drawRect(Rect.fromLTRB(gx + 9, -13, b.breit + 6, 2), Paint()..color = const Color(0xFF4A3040))
      ..drawRect(Rect.fromLTRB(gx + 8, -15, b.breit + 6, -12.6), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(gx + 8, -50, gx + 15, 2), Paint()..color = const Color(0xFF5E3A44))
      ..drawRect(Rect.fromLTRB(gx + 8, -50, gx + 9.4, 2), Paint()..color = const Color(0xFF7E5058))
      ..drawLine(Offset(gx - 1, -45), Offset(gx + 10, -45), strich(Schoko.eisen, 1.8))
      ..drawPath(Path()..moveTo(gx + 8, -36)..quadraticBezierTo(gx + 6, -43, gx + 1, -44), strich(Schoko.eisen, 1.1))
      ..drawPath(Path()..moveTo(gx - 13, -46)..lineTo(gx + 1, -54)..lineTo(gx + 19, -46)..close(), Paint()..color = const Color(0xFF3A2A38))
      ..drawPath(Path()..moveTo(gx - 14, -46)..quadraticBezierTo(gx - 6, -54, gx + 1, -57)..quadraticBezierTo(gx + 10, -54, gx + 20, -46)..lineTo(gx + 16, -47)..lineTo(gx + 1, -53.6)..lineTo(gx - 10, -47)..close(), Paint()..color = Winter.weiss);
    Winter.boden(c, b, 9);
    // Sie trägt eine Mütze, schwingt so vorsichtig wie möglich und kneift die Augen zu.
    final schwingt = n == 0 ? 0.03 * math.sin(t * 1.2) : 0.34 * math.sin(da * 3.4) * math.exp(-da * 0.5), zu = n > 0 && da < 2.4 ? 1.0 : 0.0, o = Offset(gx, -45);
    schein(c, o + const Offset(0, 14), 24, const Color(0xFFFFD489), 0.28 + 0.2 * (n > 0 ? stoss(da, 2) : 0));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(schwingt)
      ..drawLine(Offset.zero, const Offset(0, 5), strich(Schoko.eisen, 0.9))
      ..drawCircle(Offset(-schwingt * 8, 23), 1.9, Paint()..color = const Color(0xFF8A6430))
      ..drawPath(Path()..moveTo(-4, 6)..quadraticBezierTo(-5.4, 15, -10, 21)..lineTo(10, 21)..quadraticBezierTo(5.4, 15, 4, 6)..quadraticBezierTo(0, 2.6, -4, 6)..close(), Paint()..color = const Color(0xFFD9A441))
      ..drawPath(Path()..moveTo(2, 5)..quadraticBezierTo(3.4, 15, 6.4, 21)..lineTo(10, 21)..quadraticBezierTo(5.4, 15, 4, 6)..close(), Paint()..color = const Color(0xFFB57F2C))
      ..drawRRect(RRect.fromLTRBR(-11, 20, 11, 22.4, const Radius.circular(1.2)), Paint()..color = const Color(0xFFE9BE62));
    for (final v in const [-1.0, 1.0]) {
      zu > 0
          ? c.drawArc(Rect.fromCenter(center: Offset(v * 2.7 - 0.6, 14), width: 2.6, height: 1.8), 0.2, 2.7, false, strich(Schoko.dunkel, 0.6))
          : c.drawCircle(Offset(v * 2.7 - 0.6, 14), 0.7, Paint()..color = Schoko.dunkel);
    }
    c
      ..drawArc(Rect.fromCenter(center: const Offset(-0.6, 17), width: 1.8, height: 1.4), 0, zu > 0 ? 6.3 : 3.1, false, strich(Schoko.dunkel, 0.5))
      // Die Mütze hat Balduin gestrickt.
      ..drawPath(Path()..moveTo(-5, 7.6)..quadraticBezierTo(-4.6, 0.6, 0, 0.4)..quadraticBezierTo(4.6, 0.6, 5, 7.6)..close(), Paint()..color = const Color(0xFF3F7A6A))
      ..drawRRect(RRect.fromLTRBR(-5.8, 6, 5.8, 8.8, const Radius.circular(1.3)), Paint()..color = const Color(0xFFF2C94C))
      ..drawCircle(const Offset(0, 0), 1.7, Paint()..color = const Color(0xFFF2C94C))
      ..restore();
    if (n > 0) {
      schreibe(c, l.ankunft_zb4_ding, Offset(gx - 17 - 5 * sanft(da, 0, 2.4), -31 - 4 * sanft(da, 0, 2.4)), gross: 3, farbe: const Color(0xFFFFE6A8), stil: Schoko.titel, winkel: -0.1, alpha: sanft(da, 0.1, 0.4) * (1 - sanft(da, 2, 3)));
      for (var i = 0; i < 2; i++) {
        final r = 14 + 9 * (da - i * 0.5);
        if (da > i * 0.5 && da < 2) c.drawCircle(Offset(gx, -28), r, strich(const Color(0xFFFFE6A8).withValues(alpha: 0.3 * (1 - da / 2)), 0.4));
      }
    }
    // Du legst den Finger an die Lippen. Man will ja niemanden erschrecken.
    final x = m - (weit ? 26 : 16);
    c
      ..save()
      ..translate(x, 5);
    _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, nickt: -0.2, hand: Offset.lerp(const Offset(0.6, -10.2), const Offset(3.6, -22.4), n > 0 ? sanft(da, 0.4, 0.8) : 0));
    c.restore();
    if (weit) {
      c
        ..save()
        ..translate(m - 52, 5);
      Schoko.balduin.male(c, Offset.zero, zeit: t, augenZu: zu > 0, nickt: 0.1, hand: const Offset(6, -13), inDerHand: (c) => Schoko.laterne(c, t: t), amKopf: Schoko.bart, licht: 0.85);
      c.restore();
    }
    schnee(c, b, t, flocken: weit ? 170 : 100, wind: -2, tempo: 6);
    c.restore();
  }

  // ------------------------------------------------------------------ Sehr viel Marmor

  void _maleMarmor(Canvas c, Buehne b0, Ankunftsstand a) {
    final weit = b0.breit > 100, t = a.zeit, p = a.anteil(_marmor), auf = sanft(p, 0, 1), h = b0.hoch + 2;
    // Je länger ihr euch anseht, desto mehr wird es.
    final weite = (weit ? 62.0 : 30.0) + (weit ? 86.0 : 92.0) * auf, g = b0.breit / (weite + (weit ? 64 : 32)), m = b0.breit / 2, y0 = 2 - 12.0 * auf * (weit ? 0.6 : 1.6);
    verlauf(c, Rect.fromLTRB(-2, -h, b0.breit + 2, y0), const [Color(0xFF2C3A55), Color(0xFF6A86A0)]);
    // Säulen und hohe Fenster, die mit der Entfernung kleiner werden.
    final abst = 30 * g;
    for (var i = -8; i <= 8; i++) {
      final x = m + i * abst;
      if (x < -abst || x > b0.breit + abst) continue;
      final w = 5 * g, oben = y0 - 74 * g;
      c
        ..drawRRect(RRect.fromLTRBAndCorners(x - w, oben + 10 * g, x + w, y0 - 24 * g, topLeft: Radius.circular(w), topRight: Radius.circular(w)), Paint()..color = const Color(0xFF1C2546))
        ..drawLine(Offset(x, oben + 10 * g), Offset(x, y0 - 24 * g), strich(const Color(0xFF8FA6BE), 0.7 * g))
        ..drawLine(Offset(x - w, y0 - 36 * g), Offset(x + w, y0 - 36 * g), strich(const Color(0xFF8FA6BE), 0.7 * g))
        ..drawRect(Rect.fromLTRB(x + abst / 2 - 2.6 * g, -h, x + abst / 2 + 2.6 * g, y0), Paint()..color = const Color(0xFFC9D6E2))
        ..drawRect(Rect.fromLTRB(x + abst / 2 + 1 * g, -h, x + abst / 2 + 2.6 * g, y0), Paint()..color = const Color(0xFF93A8BC))
        ..drawRect(Rect.fromLTRB(x + abst / 2 - 3.8 * g, y0 - 3 * g, x + abst / 2 + 3.8 * g, y0), Paint()..color = const Color(0xFFE6EDF3));
      for (var k = 0; k < 5; k++) {
        c.drawCircle(Offset(x - w + 2 * w * wuerfel(i * 5 + k + 60), oben + 14 * g + 34 * g * ((wuerfel(i + k * 3 + 70) + t * 0.06) % 1)), 0.45 * g, Paint()..color = Colors.white.withValues(alpha: 0.8));
      }
    }
    // Der Boden: Platten bis zum Horizont, spiegelblank.
    verlauf(c, Rect.fromLTRB(-2, y0, b0.breit + 2, b0.tief + 2), const [Color(0xFFDCE6EE), Color(0xFFB4C4D2), Color(0xFF3A4658)], const [0, 0.5, 1]);
    for (var i = -40; i <= 40; i++) {
      final x = m + i * 9 * g, x2 = m + i * 9 * g * 2.4;
      if (x2 < -200 || x2 > b0.breit + 200) continue;
      c.drawLine(Offset(x, y0), Offset(x2, b0.tief + 2), strich(const Color(0xFF8FA0B4).withValues(alpha: 0.7), 0.3));
    }
    for (var i = 1; i < 9; i++) {
      final y = y0 + (b0.tief - y0) * math.pow(i / 9, 1.7).toDouble();
      c.drawLine(Offset(-2, y), Offset(b0.breit + 2, y), strich(const Color(0xFF8FA0B4).withValues(alpha: 0.7), 0.3));
    }
    for (var i = 0; i < 16; i++) {
      final x = b0.breit * wuerfel(i + 3), y = y0 + 2 + (b0.tief - y0) * 0.6 * wuerfel(i + 23);
      c.drawPath(Path()..moveTo(x, y)..cubicTo(x + 3, y - 1, x + 5, y + 1.6, x + 9, y + 0.2), strich(const Color(0x667E92A8), 0.35));
    }
    // Links du vor dem Schrank, rechts er in der Tür. Beide spiegeln sich.
    final lx = m - weite * g / 2, rx = m + weite * g / 2, fy = y0 + 4 * g + 1;
    for (final spiegel in const [true, false]) {
      c
        ..save()
        ..translate(0, fy)
        ..scale(1, spiegel ? -0.5 : 1);
      if (spiegel) c.saveLayer(Rect.fromLTRB(-4, -60 * g, b0.breit + 4, 4), Paint()..color = const Color(0x40FFFFFF));
      // Die Tür.
      c
        ..save()
        ..translate(rx, 0)
        ..scale(g)
        ..drawRect(const Rect.fromLTRB(-13, -42, 13, 0), Paint()..color = const Color(0xFF8A5A3E))
        ..drawRect(const Rect.fromLTRB(-10.6, -39.6, 10.6, 0), Paint()..color = const Color(0xFFFFD489));
      if (!spiegel) schein(c, const Offset(0, -18), 26, const Color(0xFFFFD489), 0.35);
      Schoko.valentin.male(c, const Offset(0, 0.6), zeit: t, links: true, nickt: 0.04 * math.sin(t), hand: const Offset(4, -12.6), andere: const Offset(4.4, -12), schatten: !spiegel, licht: 0.95);
      Schoko.schuerze(c, const Offset(0, 0.6), links: true);
      c
        ..restore()
        ..save()
        ..translate(lx, 0)
        ..scale(g);
      schrank(c, const Offset(-14, 0));
      _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, schatten: !spiegel, hand: const Offset(-1.6, -11), andere: const Offset(-2.4, -11.6));
      c.restore();
      if (spiegel) c.restore();
      c.restore();
    }
  }

  /// Der Schrank mit den Putzmitteln, Mitte unten in [o]: elf Dosen in Reih und Glied.
  static void schrank(Canvas c, Offset o) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(-10, -34, 10, 0), Paint()..color = const Color(0xFF6A4634))
      ..drawRect(const Rect.fromLTRB(-11, -36, 11, -33.4), Paint()..color = const Color(0xFF8A5C44))
      ..drawRect(const Rect.fromLTRB(-8.6, -31.6, 8.6, -2), Paint()..color = const Color(0xFF3C2720));
    for (final y in const [-22.0, -12.4]) {
      c.drawRect(Rect.fromLTRB(-8.6, y, 8.6, y + 1), Paint()..color = const Color(0xFF8A5C44));
    }
    for (var i = 0; i < 11; i++) {
      final reihe = i ~/ 4, x = -6.2 + (i % 4) * 4.1, y = const [-22.0, -12.4, -2.0][reihe];
      dose(c, Offset(x, y), 0.36);
    }
    c.restore();
  }

  /// Eine Dose Politur, Mitte unten in [o].
  static void dose(Canvas c, Offset o, double g, {double hebt = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRRect(RRect.fromLTRBR(-5, -11, 5, 0, const Radius.circular(0.8)), Paint()..color = const Color(0xFFB9462F))
      ..drawRect(const Rect.fromLTRB(3, -11, 5, 0), Paint()..color = const Color(0xFF8E3222))
      ..drawRect(const Rect.fromLTRB(-5, -8.4, 5, -3), Paint()..color = Schoko.creme)
      ..drawCircle(const Offset(0, -5.7), 1.9, Paint()..color = const Color(0xFFE0A93A));
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4;
      c.drawLine(const Offset(0, -5.7) + Offset(math.cos(w), math.sin(w)) * 2.2, const Offset(0, -5.7) + Offset(math.cos(w), math.sin(w)) * 2.8, strich(const Color(0xFFE0A93A), 0.4));
    }
    c
      ..translate(0, -hebt)
      ..rotate(0.04 * hebt)
      ..drawRRect(RRect.fromLTRBR(-5.5, -13.4, 5.5, -10.8, const Radius.circular(0.8)), Paint()..color = const Color(0xFFD9DEE6))
      ..drawRect(const Rect.fromLTRB(-5.2, -13, 5.2, -12.4), Paint()..color = Colors.white)
      ..restore();
  }

  // ------------------------------------------------------------------ Zu den Hasen

  void _maleRegal(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(_regal), f = a.fertigHer(_regal);
    // So sieht es in deinem Kopf aus: alles ein bisschen rosa, mit weichem Rand.
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), const [Color(0xFFF1D9C4), Color(0xFFE6B8A2)]);
    for (var i = 0; i < 18; i++) {
      final w = i / 18, x = -4 + (b.breit + 8) * w;
      c
        ..drawCircle(Offset(x, -b.hoch + 1 + math.sin(t + i) * 0.8), 6 + 2 * wuerfel(i), Paint()..color = Colors.white)
        ..drawCircle(Offset(x, 9 + math.sin(t + i * 2) * 0.8), 6 + 2 * wuerfel(i + 9), Paint()..color = Colors.white);
    }
    c.drawRect(Rect.fromLTRB(-2, 8, b.breit + 2, b.tief + 2), Paint()..color = Colors.white);
    // Drei Bretter voller Hasen. Oben ist noch ein Platz frei.
    final rx = m + (weit ? 26 : 9), rb = weit ? 34.0 : 21.0, plaetze = weit ? 5 : 3;
    const bretter = [-31.0, -17.0, -3.0];
    c.drawRect(Rect.fromLTRB(rx - rb, -49, rx + rb, 6), Paint()..color = const Color(0xFF8A5C44));
    c.drawRect(Rect.fromLTRB(rx - rb + 1.6, -47.4, rx + rb - 1.6, 5), Paint()..color = const Color(0xFF5E3A2C));
    final frei = weit ? 1 : 0, px = rx - rb + 1.6 + (frei + 0.5) * (2 * rb - 3.2) / plaetze;
    for (var r = 0; r < 3; r++) {
      c.drawRect(Rect.fromLTRB(rx - rb, bretter[r], rx + rb, bretter[r] + 1.6), Paint()..color = const Color(0xFFA8704E));
      for (var i = 0; i < plaetze; i++) {
        final x = rx - rb + 1.6 + (i + 0.5) * (2 * rb - 3.2) / plaetze;
        if (r == 0 && i == frei) continue;
        final schaut = f >= 0 && r == 0 ? 1.0 : 0.0;
        Schoko.hase(c, Offset(x, bretter[r]), g: 0.8, f: const [Schoko.kakao, Schoko.milch, Schoko.dunkel, Color(0xFFF1DDBE)][(i + r * 2) % 4], links: schaut > 0 ? x > px : (i + r).isOdd, ohr: 0.04 * math.sin(t * 2 + i) + 0.12 * schaut * stoss(f, 0.6), schleife: const [Schoko.rot, Schoko.messing, Schoko.veilchen][(i * 2 + r) % 3]);
      }
    }
    // Er hebt dich mit einer Hand. Es strengt ihn nicht an.
    final vx = m - (weit ? 16 : 14), hebt = sanft(p, 0.12, 0.55), rueber = sanft(p, 0.6, 0.95), griff = Offset.lerp(Offset.lerp(Offset(vx + 10, 4), Offset(vx + 10, -34), hebt)!, Offset(px, bretter[0]), rueber)!;
    final unten = Offset(vx + 10, -17.6), hand = f >= 0 ? Offset(vx + 7, -15) : Offset.lerp(unten, Offset(math.min(griff.dx - 1, vx + 13), griff.dy - 20), hebt)!;
    Schoko.valentin.male(c, Offset(vx, 6), zeit: t, nickt: -0.24 * hebt, hand: Offset((hand.dx - vx) / 1.24, (math.max(hand.dy, -39) - 6) / 1.2), andere: const Offset(-1.6, -12));
    Schoko.schuerze(c, Offset(vx, 6));
    final sitzt = f >= 0 || p > 0.93, baumelt = 0.14 * math.sin(t * 3.4) * hebt * (1 - rueber);
    c
      ..save()
      ..translate(griff.dx, griff.dy);
    if (sitzt) {
      c.scale(0.62);
      _du.sitze(c, zeit: t, sitz: 1.2, licht: 1, nickt: f > 1 ? 0.12 * math.sin(t * 2) : 0, hand: const Offset(4, -12.6), andere: const Offset(3.4, -12.6));
    } else {
      final g = 1 - 0.38 * rueber;
      c
        ..translate(0, -21 * g)
        ..rotate(baumelt)
        ..translate(0, 21 * g)
        ..scale(g);
      _du.male(c, weg: hebt > 0 && rueber < 1 ? t * 9 : 0, tempo: 0.4 * hebt * (1 - rueber), licht: 1, zeit: t, schatten: hebt < 0.05, hand: Offset(4, -14 - 2 * hebt), andere: Offset(-3, -14 - 2 * hebt));
    }
    c.restore();
    if (sitzt) {
      // Eine Schleife bekommst du auch.
      final o = Offset(px + 0.6, bretter[0] - 6.7), g = Curves.easeOutBack.transform(sanft(math.max(0, f), 0.3, 0.7)) * 0.85;
      c
        ..drawPath(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx - 2.4 * g, o.dy - 1.4 * g)..lineTo(o.dx - 2.4 * g, o.dy + 1.4 * g)..close(), Paint()..color = Schoko.messing)
        ..drawPath(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx + 2.4 * g, o.dy - 1.4 * g)..lineTo(o.dx + 2.4 * g, o.dy + 1.4 * g)..close(), Paint()..color = Schoko.messing)
        ..drawCircle(o, 0.7 * g, Paint()..color = const Color(0xFFB57F2C));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Bitte nicht

  void _maleDeckel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_deckel), f = a.fertigHer(_deckel), z = a.her(_deckel);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF3C2720));
    // Ein Brett im Schrank, ganz nah. Hinten im Saal steht er, klein, und knetet seine Mütze.
    final sx = m + (weit ? 45 : -14), sy = weit ? -10.0 : -27.0, links = weit ? sx - 25 : -2.0, rechts = weit ? b.breit + 2 : sx + 15.0;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(links, -b.hoch - 2, rechts, sy + 8));
    verlauf(c, Rect.fromLTRB(links, -b.hoch - 2, rechts, sy), const [Color(0xFF2C3A55), Color(0xFF8FA6BE)]);
    verlauf(c, Rect.fromLTRB(links, sy, rechts, sy + 8), const [Color(0xFFDCE6EE), Color(0xFFA8B8C6)]);
    schein(c, Offset(sx + 4, sy - 12), 24, const Color(0xFFFFD489), 0.5);
    final tritt = 0.5 * math.sin(t * 5) * (p > 0 && f < 0 ? 1 : 0.2);
    Schoko.valentin.male(c, Offset(sx, sy + 3), zeit: t, links: weit, nickt: 0.1, hand: Offset(4.6 + 0.5 * tritt, -13), andere: Offset(5.4 - 0.5 * tritt, -12.4), hutDafuer: (_) {}, inDerHand: (c) => c..drawOval(const Rect.fromLTRB(-2.4, -1.4, 2.2, 1), Paint()..color = const Color(0xFF6B4A22))..drawRect(const Rect.fromLTRB(-2.6, 0, 2.6, 0.8), Paint()..color = const Color(0xFF4A3214)));
    Schoko.schuerze(c, Offset(sx, sy + 3), links: weit);
    c.restore();
    c.drawRect(weit ? Rect.fromLTRB(links - 3, -b.hoch - 2, links, b.tief) : Rect.fromLTRB(rechts, -b.hoch - 2, rechts + 2.4, sy + 9), Paint()..color = const Color(0xFF8A5C44));
    if (!weit) c.drawRect(Rect.fromLTRB(-2, sy + 7, rechts + 2.4, sy + 9.6), Paint()..color = const Color(0xFF8A5C44));
    final by = weit ? 3.0 : 4.0;
    c
      ..drawRect(Rect.fromLTRB(-2, by, b.breit + 2, by + 4), Paint()..color = const Color(0xFFA8704E))
      ..drawRect(Rect.fromLTRB(-2, by + 4, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF2A1A16));
    // Drei Dosen. Deine Hand kommt näher, und der Deckel zittert schon.
    final dg = weit ? 1.75 : 1.5, mitte = m - (weit ? 40 : -4), zittert = p > 0.5 && f < 0 ? 0.35 * math.sin(t * 46) * sanft(p, 0.5, 1) : 0.0;
    for (final d in const [-1.0, 1.0]) {
      dose(c, Offset(mitte + d * 13.4 * dg / 1.1, by), dg * 0.96);
    }
    c
      ..save()
      ..translate(zittert, 0);
    dose(c, Offset(mitte, by), dg, hebt: 0.12 * zittert.abs());
    c.restore();
    final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
    final naeher = sanft(p, 0, 0.9), zurueck = f < 0 ? 0.0 : sanft(f, 0.5, 1.1), ziel = Offset(mitte + 1, by - 14.4 * dg - 5), von = ziel + Offset(weit ? 26 : 17, -22), h = Offset.lerp(Offset.lerp(von, ziel, naeher)!, ziel + const Offset(5, -5), zurueck)! + Offset(0, 0.4 * math.sin(t * 7) * naeher);
    c
      ..drawLine(h + const Offset(12, -7), h + const Offset(70, -52), strich(mantel, 13))
      ..drawLine(h + const Offset(9, -5.2), h + const Offset(13.6, -8.6), strich(const Color(0xFFF1EADC), 13.6))
      ..save()
      ..translate(h.dx, h.dy)
      ..rotate(-0.62)
      ..drawRRect(RRect.fromLTRBR(-3, -5.6, 11, 5.6, const Radius.circular(4.6)), Paint()..color = haut);
    for (var i = 0; i < 4; i++) {
      final y = -4.2 + i * 2.8, krumm = 0.8 * math.sin(t * 9 - i * 0.9) * naeher * (1 - zurueck), s = Offset(const [-8.4, -10.4, -10.0, -7.6][i], y * 1.1 + 3 + krumm);
      c
        ..drawPath(Path()..moveTo(0, y)..quadraticBezierTo(s.dx * 0.6, y * 1.1 - 0.6, s.dx, s.dy), strich(mische(haut, const Color(0xFF7A3A30), 0.26), 3.5))
        ..drawPath(Path()..moveTo(0, y)..quadraticBezierTo(s.dx * 0.6, y * 1.1 - 0.6, s.dx, s.dy), strich(haut, 3));
    }
    c
      ..drawLine(const Offset(4, 4.6), const Offset(-3, 9), strich(haut, 3.4))
      ..restore();
    if (p > 0.6 && f < 0) {
      for (var i = 0; i < 3; i++) {
        final x = mitte + (i - 1) * 9.0;
        c.drawLine(Offset(x, by - 14 * dg - 1), Offset(x + (i - 1) * 1.4, by - 14 * dg - 3.4), strich(const Color(0xFFFFE6A8), 0.6));
      }
    }
    final zitate = Garten.zitate(saetze[_deckel]);
    if (zitate.isNotEmpty) blase(c, Offset(sx + (weit ? -4 : 4), sy - 26), zitate.first, sanft(z, 0.4, 0.7) * (1 - sanft(z, 2.2, 2.5)), gross: 4.4, links: weit);
    if (zitate.length > 1) blase(c, Offset(sx + (weit ? -4 : 4), sy - (weit ? 26 : 22.6)), zweizeilig(zitate[1]), sanft(z, 2.6, 2.9), gross: weit ? 4 : 3.4, links: weit);
    c.restore();
  }
}
