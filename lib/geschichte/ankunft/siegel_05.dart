import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, Freitagmittag: Hassan geht, sein Satz bleibt da, Idris gießt Tee aus großer Höhe ein, und hinter dir
/// klappern Tasten.
class AnkunftDerFluch extends Ankunftsbild {
  AnkunftDerFluch(super.look);

  static const _tee = 1, _fragen = 2, _tasten = 3;

  @override
  List<String> get atmo => const ['atmo_wueste', 'atmo_grabung', 'atmo_grabung', 'atmo_grabung'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg5_nachsehen, Icons.directions_walk_rounded, dauer: 4.4, ab: 1.2, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('schritt_sand', varianten: 5, laut: 0.5 * (1 - n / 24));
      if (n == 20) Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.35);
    })),
    Augenblick(zeile: 1, nach: 1.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg5_glas, Icons.local_cafe_outlined, dauer: 3.6, ab: 0.8, klang: (n) {
      if (n == 1) Klang.instanz.spiele('butler_tee', varianten: 1, laut: 0.45);
      if (n == 20) Klang.instanz.spiele('regung_glas', varianten: 1, laut: 0.45);
    })),
    Augenblick(zeile: 2, nach: 2, tat: Tat.tippen((l) => l.ankunft_sg5_essen, Icons.bakery_dining_outlined, mal: 3, ab: 2.6, pause: 0.7, klang: (n) => Klang.instanz.spiele('regung_geschirr', varianten: 1, laut: 0.35, tonhoehe: 0.94 + 0.06 * n))),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg5_umdrehen, Icons.u_turn_left_rounded, mal: 1, ab: 1.4, klang: (_) => Klang.instanz.spiele('schritt_sand', varianten: 5, laut: 0.6))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _tee || _fragen:
        _maleBrunnen(c, b, a);
      case _tasten:
        _maleTasten(c, b, a);
      default:
        _maleHeimweg(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Der Satz bleibt da

  void _maleHeimweg(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0);
    Wueste.weite(c, b, 0, t, h: 2);
    // Sein Dorf, ganz klein am Horizont, mit einer Palme.
    final dx = m + (weit ? 50 : 20), dy = weit ? -3.0 : -4.0;
    for (final (x, w, h) in const [(-7.0, 6.0, 4.0), (-1.0, 7.0, 5.4), (6.0, 5.0, 3.4)]) {
      c
        ..drawRect(Rect.fromLTRB(dx + x, dy - h, dx + x + w, dy + 2), Paint()..color = const Color(0xFFF3DDB2))
        ..drawRect(Rect.fromLTRB(dx + x + 1.4, dy - h + 1.4, dx + x + 2.6, dy - h + 2.8), Paint()..color = const Color(0xFF9A6A44));
    }
    c.drawPath(Path()..moveTo(dx + 13, dy + 2)..quadraticBezierTo(dx + 12, dy - 5, dx + 13.6, dy - 10), strich(const Color(0xFF8A5A36), 0.9));
    for (final w in const [-2.9, -2.2, -1.5, -0.8, -0.1]) {
      c.drawPath(Path()..moveTo(dx + 13.6, dy - 10)..quadraticBezierTo(dx + 13.6 + math.cos(w) * 3, dy - 11.6 + math.sin(w) * 2, dx + 13.6 + math.cos(w) * 5.6, dy - 8.6 + math.sin(w) * 2.4), strich(const Color(0xFF4E8A4A), 0.9));
    }
    Wueste.sand(c, b, 0, h: 2);
    // Der Weg wird schmaler, Hassan auch.
    final von = Offset(m - (weit ? 34 : 12), 7), bis = Offset(dx - 7, dy + 3.4);
    for (var i = 0; i < 24 * p; i++) {
      final q = i / 24, o = Offset.lerp(von, bis, 1 - math.pow(1 - q, 1.6).toDouble())!, g = 1 - 0.8 * q;
      c.drawOval(Rect.fromCenter(center: o + Offset(0, i.isEven ? 0.5 * g : -0.5 * g), width: 2.2 * g, height: 0.7 * g), Paint()..color = const Color(0x66A06A34));
    }
    final q = 1 - math.pow(1 - p, 1.6).toDouble(), o = Offset.lerp(von, bis, q)!, g = 1.02 - 0.84 * q;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    Wueste.hassan.male(c, Offset.zero, zeit: t, weg: 90 * p, tempo: p > 0 && f < 0 ? 0.8 : 0, nickt: 0.04);
    c.restore();
    // Drei Knöpfe klimpern in seiner Tasche.
    if (p > 0.02 && p < 0.85) {
      for (var i = 0; i < 3; i++) {
        final hupf = (math.sin(t * 9 + i * 2)).abs();
        Wueste.knopf(c, o + Offset((-7 - i * 3.2) * g, (-12 - 3 * hupf) * g), 1.5 * g, const [Color(0xFFC93A2E), Color(0xFF2E6FB3), Color(0xFFE9BE5A)][i], winkel: t * 3 + i);
      }
    }
    // Und der Satz? Der steht noch da, wo er gesagt wurde, und sinkt langsam in den Sand.
    final satz = saetze[0].split(',').first, setzt = f >= 0 ? sanft(f, 0, 0.5) : 0.0, bo = von + Offset(weit ? 4 : 1, -29 + 6 * sanft(p, 0.2, 1) + 4 * setzt);
    c
      ..save()
      ..translate(0, 0.4 * math.sin(t * 1.2) * (1 - setzt));
    blase(c, bo, weit ? satz : zweizeilig(satz), sanft(a.zeit, 0.4, 0.8), gross: weit ? 4 : 3.5, links: false);
    c.restore();
    final x = m - (weit ? 60 : 25);
    c
      ..save()
      ..translate(x, 7);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: f >= 0 ? -0.1 : 0, amKopf: Wueste.nase);
    c.restore();
    c.restore();
  }

  // ------------------------------------------------------------------ Tee

  void _maleBrunnen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1), m = b.breit / 2, t = a.zeit, essen = a.i == _fragen, p = essen ? 1.0 : a.anteil(_tee), f = a.fertigHer(_tee), n = essen ? a.mal : 0, da = essen ? a.seit : 0.0, z = essen ? a.her(_fragen) : 0.0;
    Wueste.weite(c, b, 40, t, h: 2);
    Wueste.zelt(c, m + (weit ? 58 : 28), t, h: 2, offen: 0.5, farbe: 0, sandhoch: 0.5);
    if (weit) Wueste.zelt(c, m - 62, t, h: 2, offen: 0.2, farbe: 2, sandhoch: 0.5);
    Wueste.sand(c, b, 40, h: 2);
    Wueste.brunnen(c, m - (weit ? 34 : 14), h: 2, y: weit ? 2 : 1);
    // Ein Kasten als Tisch, darauf Brot.
    final tx = m + (weit ? 14 : 6);
    c
      ..drawRect(Rect.fromLTRB(tx - 7, -7, tx + 7, 5), Paint()..color = const Color(0xFFB98350))
      ..drawRect(Rect.fromLTRB(tx - 7, -3.4, tx + 7, -2.6), Paint()..color = const Color(0xFF8A5A36))
      ..drawRect(Rect.fromLTRB(tx - 7, 0.8, tx + 7, 1.6), Paint()..color = const Color(0xFF8A5A36))
      ..drawRect(Rect.fromLTRB(tx - 8, -8.2, tx + 8, -6.8), Paint()..color = const Color(0xFFD19C64));
    for (var i = 0; i < 3 - n; i++) {
      c
        ..drawOval(Rect.fromCenter(center: Offset(tx, -9 - i * 1.5), width: 11, height: 2.4), Paint()..color = const Color(0xFFD9A35C))
        ..drawOval(Rect.fromCenter(center: Offset(tx - 0.4, -9.4 - i * 1.5), width: 9.6, height: 1.5), Paint()..color = const Color(0xFFF0C684));
    }
    // Idris gießt von ganz oben. Kein Tropfen daneben.
    final ix = tx - (weit ? 15 : 14), dx = tx + (weit ? 13 : 13), giesst = !essen && p > 0 && f < 0, kanne = Offset.lerp(const Offset(7.4, -16), const Offset(7, -26.4), essen ? 1 - sanft(z, 0, 0.6) : sanft(p, 0, 0.16))!;
    Wueste.idris.male(c, Offset(ix, 5), zeit: t, hand: kanne, andere: const Offset(-2.6, -11.6), nickt: 0.06, amKopf: (c) => Wueste.quasten(c, t), inDerHand: (c) {
      c
        ..save()
        ..rotate(giesst ? 0.42 : 0.05)
        ..drawPath(Path()..moveTo(-2.2, 1.8)..quadraticBezierTo(-3.4, -1.2, -1.2, -2.4)..lineTo(1.2, -2.4)..quadraticBezierTo(3.4, -1.2, 2.2, 1.8)..close(), Paint()..color = const Color(0xFFD9DEE6))
        ..drawPath(Path()..moveTo(2.2, 0.6)..quadraticBezierTo(4.6, 0.4, 5, -2.2), strich(const Color(0xFFD9DEE6), 0.8))
        ..drawPath(Path()..moveTo(-2, 0.8)..quadraticBezierTo(-4.8, 0, -2, -1.6), strich(const Color(0xFF9AA2B0), 0.6))
        ..drawCircle(const Offset(0, -3), 0.6, Paint()..color = Wueste.rot)
        ..restore();
    });
    // Du hältst das Glas, und nur deines zittert ein bisschen.
    final zittert = giesst ? 0.25 * math.sin(t * 17) : 0.0, glas = Offset(8.6, -13 + zittert), kaut = n > 0 && da < 0.6;
    c
      ..save()
      ..translate(dx, 6)
      ..scale(-1, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: kaut ? 0.06 * math.sin(da * 20) : 0, hand: glas, andere: kaut ? Offset.lerp(const Offset(7, -10), const Offset(3.4, -22), sanft(da, 0, 0.25)) : const Offset(-1.6, -11), amKopf: Wueste.nase, inDerHand: (c) {
      c
        ..drawPath(Path()..moveTo(-1.7, -3.4)..lineTo(1.7, -3.4)..quadraticBezierTo(0.9, -1.6, 1.5, 1)..lineTo(-1.5, 1)..quadraticBezierTo(-0.9, -1.6, -1.7, -3.4)..close(), Paint()..color = const Color(0xAAE6F6F6))
        ..drawPath(Path()..moveTo(-1.3 - 0.3 * p, 0.8 - 3.6 * p)..lineTo(1.3 + 0.3 * p, 0.8 - 3.6 * p)..quadraticBezierTo(0.8, -1, 1.4, 0.8)..lineTo(-1.4, 0.8)..quadraticBezierTo(-0.8, -1, -1.3 - 0.3 * p, 0.8 - 3.6 * p)..close(), Paint()..color = const Color(0xFFC4602E));
    }, inDerAnderen: kaut ? (c) => c.drawOval(const Rect.fromLTRB(-1.8, -1.6, 2, 1), Paint()..color = const Color(0xFFE6B873)) : null);
    c.restore();
    if (giesst) {
      final von = Offset(ix + 7 + 4.6, 5 + (-26.4 - 0.4) * 1.1), bis = Offset(dx - 8.6, 6 - 13.6);
      c
        ..drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(bis.dx - 0.4, von.dy + 1, bis.dx, bis.dy), strich(const Color(0xFFC4602E), 0.8))
        ..drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(bis.dx - 0.4, von.dy + 1, bis.dx, bis.dy), strich(const Color(0x88FFD9A8), 0.3));
    }
    if (p > 0.5) {
      for (var i = 0; i < 2; i++) {
        final q = (t * 0.6 + i * 0.5) % 1;
        c.drawCircle(Offset(dx - 8.6 + math.sin(q * 6 + i) * 1.2, -11 - 9 * q), 0.6 + 0.9 * q, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - q)));
      }
    }
    if (essen) {
      final q = Garten.zitate(saetze[2]), erste = z < 1.5;
      if (q.isNotEmpty && z < 1.5) blase(c, Offset(ix + 2, -24), q.first.replaceAll(RegExp(r'[,.]$'), ''), sanft(z, 0.2, 0.5) * (1 - sanft(z, 1.3, 1.5)), gross: 3.8, links: false);
      if (!erste && q.length > 1) {
        final rat = '${q[1].split('.').first}.';
        blase(c, Offset(ix + 2, -24), zweizeilig(rat), sanft(z, 1.6, 1.9), gross: 3.6);
      }
      // Was dein Magen dazu sagt, mit jedem Bissen leiser.
      final knurrt = 3 - n;
      if (z > 2.4 || n > 0) {
        for (var i = 0; i < knurrt; i++) {
          final r = 3 + i * 2.2 + 0.4 * math.sin(t * 11 + i);
          c.drawArc(Rect.fromCircle(center: Offset(dx, -6), radius: r), -0.7, 1.4, false, strich(const Color(0xCCFFF4D8), 0.7));
        }
        if (n >= 3) schreibe(c, '♥', Offset(dx + 6, -8 - 3 * sanft(da, 0, 1)), gross: 5, farbe: Wueste.rosa, alpha: sanft(da, 0.2, 0.5), stil: const TextStyle(fontFamily: MSchriftFamilie.erzaehlung));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Harriet tippt im Stehen

  void _maleTasten(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1), m = b.breit / 2, t = a.zeit, dreht = a.mal > 0, f = dreht ? a.seit : -1.0, nah = dreht ? sanft(f, 0.1, 0.8) : 0.0;
    // Erst siehst du nur Idris’ ruhiges Lager vor dir, das Klappern kommt von hinten links. Dann schwenkt das Bild.
    final schub = (weit ? 54.0 : 40.0) * (1 - nah);
    Wueste.weite(c, b, 40 - schub, t, h: 2);
    Wueste.zelt(c, m + 26 - schub, t, h: 2, offen: 0.4, farbe: 1, sandhoch: 0.5);
    if (weit) Wueste.zelt(c, m + 76 - schub, t, h: 2, offen: 0.4, farbe: 0, sandhoch: 0.5);
    Wueste.sand(c, b, 40 - schub, h: 2);
    final hx = m - (weit ? 8 : 22) - schub, schlag = (t * 7) % 1, taste = (t * 7).floor();
    // Eine Tonne als Tisch, die Schreibmaschine darauf, und Harriet.
    c
      ..drawRRect(RRect.fromLTRBR(hx + 7, -9.6, hx + 20, 5, const Radius.circular(1.8)), Paint()..color = const Color(0xFF3E7C8C))
      ..drawRect(Rect.fromLTRB(hx + 6.8, -6.8, hx + 20.2, -5.6), Paint()..color = const Color(0xFF2C5E6C))
      ..drawRect(Rect.fromLTRB(hx + 6.8, 0.8, hx + 20.2, 2), Paint()..color = const Color(0xFF2C5E6C));
    final wagen = -2.6 + 0.55 * (taste % 10);
    c
      ..save()
      ..translate(hx + 13.4, -9.6)
      ..drawRect(Rect.fromLTRB(-4.6 - wagen * 0.4, -12.6 - 0.12 * (taste % 40), 4 - wagen * 0.4, -5), Paint()..color = const Color(0xFFFFF8E6));
    for (var i = 0; i < 4; i++) {
      Burg.zeile(c, Offset(-3.8 - wagen * 0.4, -11 + i * 1.5 - 0.12 * (taste % 40) + 0.8), i == 3 ? 0.6 + 0.6 * (taste % 10) : 6.6, const Color(0xFF5A5248), d: 0.4, saat: i);
    }
    c
      ..drawRRect(RRect.fromLTRBR(-6.4 - wagen * 0.4, -6.4, 6.2 - wagen * 0.4, -4.4, const Radius.circular(0.9)), Paint()..color = const Color(0xFF2A2C38))
      ..drawPath(Path()..moveTo(-5, -4.6)..lineTo(5, -4.6)..lineTo(5.6, 0)..lineTo(-6.6, 0)..close(), Paint()..color = const Color(0xFF3B3E50));
    for (var i = 0; i < 12; i++) {
      c.drawCircle(Offset(-4.8 + (i % 6) * 1.7, -2.6 + (i ~/ 6) * 1.3 + (i == taste % 12 ? 0.4 * (1 - schlag) : 0)), 0.55, Paint()..color = Wueste.creme);
    }
    c.restore();
    Wueste.harriet.male(c, Offset(hx, 5), zeit: t, beugt: 0.1, nickt: 0.08, hand: Offset(9.2, -13.6 + 0.9 * schlag), andere: Offset(8.4, -13 + 0.9 * (1 - schlag)), amKopf: (c) => c
      ..drawLine(const Offset(-2.6, -2.4), const Offset(2.6, -3.8), strich(Wueste.gold, 0.6))
      ..drawLine(const Offset(2.6, -3.8), const Offset(3.4, -4), strich(Wueste.tinte, 0.5)));
    // Was sie tippt, fliegt als Buchstaben davon, von hinten an dein Ohr.
    const reihe = 'QWERTZUIOPASDFGHJKLYXCVBNM';
    final dx = m + (weit ? 34 : 19);
    for (var i = 0; i < 9; i++) {
      final nr = taste - i, q = (i + schlag) / 9;
      if (nr < 0) continue;
      final von = Offset(hx + 13, -21), o = Offset(von.dx + (dx - 4 - von.dx) * q, von.dy - 13 * math.sin(q * math.pi) - (weit ? 0 : 5 * q) - 2 * q);
      schreibe(c, reihe[(nr * 7 + 3) % 26], o, gross: 4.4 * math.sin(math.min(1, q * 3) * math.pi / 2), farbe: Wueste.papier, alpha: 1 - sanft(q, 0.8, 1), stil: const TextStyle(fontFamily: MSchriftFamilie.papierMaschine));
    }
    c
      ..save()
      ..translate(dx, 6)
      ..scale(dreht && f > 0.2 ? -1 : 1, 1);
    final schreck = dreht ? 0.0 : stoss((t % 1.6), 0.3);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.05 * schreck, hand: const Offset(4, -12), amKopf: Wueste.nase, inDerHand: (c) => c
      ..drawPath(Path()..moveTo(-1.7, -3.4)..lineTo(1.7, -3.4)..quadraticBezierTo(0.9, -1.6, 1.5, 1)..lineTo(-1.5, 1)..quadraticBezierTo(-0.9, -1.6, -1.7, -3.4)..close(), Paint()..color = const Color(0xFFC4602E)));
    c.restore();
    if (!dreht && a.her(_tasten) > 0.8) blase(c, Offset(dx + 2, -23), '?', sanft(a.her(_tasten), 0.8, 1.1), gross: 5, links: !weit);
    c.restore();
  }
}
