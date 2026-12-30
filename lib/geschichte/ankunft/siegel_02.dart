import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, zehn vor zehn: Der Sturm hört mitten im Wort auf, zwei Augen voller Sand, ein Tischbein, das man gut
/// kennt, zwei Kamele mit einer Beschwerde und jemand, der ganz ruhig ruft.
class AnkunftZwanzigMinutenWind extends Ankunftsbild {
  AnkunftZwanzigMinutenWind(super.look);

  static const _augen = 1, _bein = 2, _kamele = 3, _ruft = 4;

  @override
  List<String> get atmo => const ['atmo_sandsturm', 'atmo_sternnacht', 'atmo_sternnacht', 'atmo_sternnacht', 'atmo_sternnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg2_festhalten, Icons.pan_tool_alt_outlined, dauer: 3.8, ab: 0.4, klang: (n) {
      if (n % 5 == 2) Klang.instanz.spiele('ruettel', varianten: 1, laut: 0.4);
      if (n == 20) Klang.instanz.spiele('scheppern', varianten: 1, laut: 0.45);
    })),
    Augenblick(zeile: 1, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg2_auge, Icons.visibility_outlined, mal: 2, ab: 0.8, pause: 1, klang: (n) => Klang.instanz.spiele('schritt_sand', varianten: 5, laut: 0.4, tonhoehe: 1.2))),
    Augenblick(zeile: 2, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg2_loslassen, Icons.back_hand_outlined, mal: 5, ab: 1, pause: 0.28, klang: (n) => Klang.instanz.spiele('klopfen', varianten: 1, laut: 0.25, tonhoehe: 0.9 + 0.08 * n))),
    Augenblick(zeile: 3, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg2_horchen, Icons.hearing_rounded, mal: 2, ab: 2, pause: 1.1, klang: (n) => Klang.instanz.spiele('regung_gans', varianten: 1, laut: 0.5, tonhoehe: n == 1 ? 0.55 : 1.05))),
    Augenblick(zeile: 4, nach: 2.6, tat: Tat.halten((l) => l.ankunft_sg2_aufstehen, Icons.arrow_upward_rounded, dauer: 2.6, ab: 1.6, klang: (n) {
      if (n % 6 == 1) Klang.instanz.spiele('schritt_sand', varianten: 5, laut: 0.5);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _augen:
        _maleAugen(c, b, a);
      case _bein:
        _maleBein(c, b, a);
      case _kamele || _ruft:
        _maleLager(c, b, a);
      default:
        _maleSturm(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Mitten im Wort

  void _maleSturm(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, f = a.fertigHer(0), t = a.zeit, aus = f >= 0;
    // Der Wind hat seine eigene Uhr. Wenn er aufhört, bleibt sie stehen.
    final wind = aus ? t - f : t, wie = aus ? 1 - sanft(f, 0.9, 1.5) : 0.75 + 0.25 * math.sin(t * 2.2).abs(), h = 3 * (1 - (aus ? sanft(f, 0.9, 2) : 0.0) * 0.96), bebt = aus ? 0.0 : 0.5 * math.sin(t * 41);
    Wueste.weite(c, b, 0, t, h: h < 1 ? 0 : h, mond: aus ? sanft(f, 1.2, 2) : 0);
    if (aus) c.drawRect(Rect.fromLTRB(-10, -b.hoch - 2, b.breit + 10, 1), Paint()..color = const Color(0xFF161A44).withValues(alpha: 0.9 * sanft(f, 0.9, 1.7)));
    if (aus) {
      for (var i = 0; i < 60; i++) {
        c.drawCircle(Offset(wuerfel(i) * b.breit, -b.hoch * (0.1 + 0.88 * wuerfel(i + 200))), 0.25 + 0.4 * wuerfel(i + 77), Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: sanft(f, 1 + 0.8 * wuerfel(i + 9), 2.2)));
      }
    }
    final hs = aus ? 2.4 * (1 - sanft(f, 0.9, 1.9)) : 2.4;
    Wueste.zelt(c, m - (weit ? 56 : 24), wind * 3, h: hs, offen: 0.1, farbe: 1, sandhoch: 0.8);
    if (weit) Wueste.zelt(c, m + 58, wind * 3, h: hs, offen: 0.1, farbe: 2, sandhoch: 0.6);
    Wueste.sand(c, b, 0, h: hs);
    // Die Tafel, und du darunter, beide Arme um ein Bein.
    final tl = m - (weit ? 30.0 : 23.0), tr = m + (weit ? 34.0 : 24.0);
    c
      ..save()
      ..translate(bebt, 0)
      ..translate(m - 7, 4.6)
      ..rotate(aus ? 0 : 0.03 * math.sin(t * 9));
    _du.sitze(c, licht: 0.9, zeit: wind, sitz: 1.6, augenZu: true, nickt: 0.12, beugt: 0.12, hand: const Offset(8.4, -11), andere: const Offset(8.4, -8), amKopf: Wueste.nase);
    c.restore();
    c
      ..drawRect(Rect.fromLTRB(m + 1.2 + bebt, -17, m + 3.4 + bebt, 5), Paint()..color = const Color(0xFF6E4630))
      ..drawCircle(Offset(m + 2.2 + bebt, -6.6), 1.5, Paint()..color = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)))
      ..drawCircle(Offset(m + 2.4 + bebt, -3.6), 1.5, Paint()..color = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)));
    c
      ..save()
      ..translate(bebt * 0.6, 0);
    Wueste.tafel(c, tl, tr, y: -18.4, boden: 5, h: 2);
    c.restore();
    // Was der Wind mitnimmt: Erst hängt es in der Luft, dann fällt es ihm ein.
    final faellt = aus ? math.max(0.0, f - 0.9) : 0.0;
    for (final (i, y0, z) in const [(0, -30.0, 1.0), (1, -38.0, 1.24), (2, -24.0, 0.86), (3, -43.0, 1.1), (4, -34.0, 0.7)]) {
      final x = (wuerfel(i + 3) * (b.breit + 50) + wind * 54 * z) % (b.breit + 50) - 25, y = y0 + 3 * math.sin(wind * 4 + i * 2), drunter = x > tl && x < tr ? -19.4 : 4.0, o = Offset(x, math.min(drunter, y + 46 * faellt * faellt));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(o.dy >= drunter ? 0 : wind * (3 + i) * 0.8);
      _ding(c, i);
      c.restore();
    }
    Wueste.sturm(c, b, wind, wie);
    c.restore();
  }

  static void _ding(Canvas c, int i) {
    switch (i) {
      case 0: // Ein Sonnenhut.
        c
          ..drawOval(const Rect.fromLTRB(-5, -1.4, 5, 0.4), Paint()..color = const Color(0xFFF2D493))
          ..drawPath(Path()..moveTo(-2.7, -0.8)..quadraticBezierTo(-2.4, -4.6, 0, -4.6)..quadraticBezierTo(2.4, -4.6, 2.7, -0.8)..close(), Paint()..color = const Color(0xFFF7E0A8))
          ..drawRect(const Rect.fromLTRB(-2.75, -1.9, 2.75, -0.9), Paint()..color = Wueste.rot);
      case 1: // Ein Klappstuhl.
        c
          ..drawLine(const Offset(-3, 0), const Offset(3, -5), strich(const Color(0xFF7A4E30), 0.8))
          ..drawLine(const Offset(3, 0), const Offset(-3, -5), strich(const Color(0xFF7A4E30), 0.8))
          ..drawLine(const Offset(-3, -5), const Offset(-4, -10), strich(const Color(0xFF7A4E30), 0.8))
          ..drawLine(const Offset(-3.2, -5), const Offset(3.2, -5), strich(const Color(0xFF3E7C8C), 1.3));
      case 2: // Eine Socke.
        c
          ..drawPath(Path()..moveTo(-1.6, -5)..lineTo(1.4, -5)..lineTo(1.4, -1.8)..lineTo(4, -0.9)..quadraticBezierTo(4.4, 0.4, 2.8, 0.4)..lineTo(-1.6, 0)..close(), Paint()..color = const Color(0xFFF7F1E4))
          ..drawLine(const Offset(-1.6, -4), const Offset(1.4, -4), strich(Wueste.rot, 0.7));
      case 3: // Ein Blatt Papier.
        c
          ..drawRect(const Rect.fromLTRB(-2.6, -3.4, 2.6, 0), Paint()..color = const Color(0xFFFFF8E6))
          ..drawLine(const Offset(-1.8, -2.4), const Offset(1.8, -2.4), strich(const Color(0xFF8A7A60), 0.3))
          ..drawLine(const Offset(-1.8, -1.2), const Offset(0.8, -1.2), strich(const Color(0xFF8A7A60), 0.3));
      default: // Ein Teeglas.
        c
          ..drawPath(Path()..moveTo(-1.6, -4)..lineTo(1.6, -4)..quadraticBezierTo(0.8, -2.4, 1.4, 0)..lineTo(-1.4, 0)..quadraticBezierTo(-0.8, -2.4, -1.6, -4)..close(), Paint()..color = const Color(0xCCBFE6E6))
          ..drawRect(const Rect.fromLTRB(-1.2, -1.4, 1.2, -0.1), Paint()..color = const Color(0xFFB5622E));
    }
  }

  // ------------------------------------------------------------------ Ein Auge, dann das andere

  void _maleAugen(Canvas c, Buehne b, Ankunftsstand a) {
    final weit = b.breit > 100, m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, oy = weit ? -22.0 : -32.0, haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), lid = mische(haut, const Color(0xFF2A1420), 0.74);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = mische(lid, Colors.black, 0.3));
    final hb = weit ? 34.0 : 27.0, hh = weit ? 20.0 : 13.0;
    for (var k = 0; k < 2; k++) {
      final o = weit ? Offset(m + (k == 0 ? -39 : 39), oy) : Offset(m, oy + (k == 0 ? -15 : 15)), auf = n > k ? (n == k + 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.6)) : 1.0) : 0.0, zwinkert = auf > 0.9 && (t + k * 1.3) % 3.4 < 0.16 ? 0.1 : 1.0, offen = auf * zwinkert;
      if (offen > 0.02) {
        final h = hh * offen, form = Path()..moveTo(o.dx - hb, o.dy)..quadraticBezierTo(o.dx, o.dy - 2 * h, o.dx + hb, o.dy)..quadraticBezierTo(o.dx, o.dy + 2 * h, o.dx - hb, o.dy)..close();
        c
          ..save()
          ..clipPath(form);
        final r = Rect.fromCenter(center: o, width: hb * 2, height: hh * 2.2), kante = k == 0 ? r.top : o.dy + 3;
        if (k == 1) {
          verlauf(c, r, const [Color(0xFF0D1236), Color(0xFF2A3370), Color(0xFF5A5490)]);
          for (var i = 0; i < 46; i++) {
            final q = Offset(r.left + r.width * wuerfel(i + 4), r.top + (r.height * 0.6) * wuerfel(i + 60));
            c.drawCircle(q, 0.24 + 0.5 * wuerfel(i + 20) * (0.7 + 0.3 * math.sin(t * 3 + i)), Paint()..color = const Color(0xFFFFF8E1));
          }
        }
        // Sand, ganz nah.
        final sand = Path()..moveTo(r.left, r.bottom)..lineTo(r.left, kante);
        for (var i = 0; i <= 8; i++) {
          sand.lineTo(r.left + r.width * i / 8, kante + (k == 0 ? 0 : 1.5 * math.sin(i * 1.7)));
        }
        c.drawPath(sand..lineTo(r.right, r.bottom)..close(), Paint()..color = k == 0 ? const Color(0xFFD9A866) : const Color(0xFF8A84B0));
        for (var i = 0; i < 130; i++) {
          final q = Offset(r.left + r.width * wuerfel(i + 7), kante + 1 + (r.bottom - kante) * wuerfel(i + 160));
          c.drawCircle(q, 0.3 + 0.7 * wuerfel(i + 31), Paint()..color = (k == 0 ? const [Color(0xFFF3CE8E), Color(0xFFB8803F), Color(0xFFE6B873)] : const [Color(0xFFB3ADD2), Color(0xFF66608E), Color(0xFF9E98C4)])[i % 3]);
        }
        c
          ..restore()
          ..drawPath(form, strich(mische(lid, Colors.black, 0.5), 1.4));
        for (var i = 1; i < 9; i++) {
          final w = i / 9, x = o.dx - hb + 2 * hb * w, y = o.dy - 4 * h * w * (1 - w);
          c.drawLine(Offset(x, y), Offset(x + (w - 0.5) * 6, y - 4.4), strich(const Color(0xFF1C0E14), 0.8));
        }
      } else {
        // Noch zu, mit Sand in den Wimpern.
        c.drawPath(Path()..moveTo(o.dx - hb, o.dy)..quadraticBezierTo(o.dx, o.dy + hh * 0.7, o.dx + hb, o.dy), strich(const Color(0xFF1C0E14), 1.2));
        for (var i = 1; i < 9; i++) {
          final w = i / 9, x = o.dx - hb + 2 * hb * w, y = o.dy + hh * 1.4 * w * (1 - w), zuckt = n == k && da > 1 ? 0.4 * math.sin(t * 9 + i) : 0.0;
          c
            ..drawLine(Offset(x, y), Offset(x + (w - 0.5) * 7, y + 5 + zuckt), strich(const Color(0xFF1C0E14), 0.8))
            ..drawCircle(Offset(x + (w - 0.5) * 7, y + 5 + zuckt), 0.7, Paint()..color = const Color(0xFFE6B873));
        }
      }
    }
  }

  // ------------------------------------------------------------------ Einen Finger nach dem anderen

  void _maleBein(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, oy = weit ? -22.0 : -30.0, haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
    Wueste.weite(c, b, 0, t, mond: 1, fels: false, mondx: m + (weit ? 58 : 21), mondhoch: weit ? 38 : 58);
    Wueste.sand(c, b, 0, ab: 1);
    // Das Tischbein, gedrechselt und verlässlich.
    final holz = mische(Wueste.holz, const Color(0xFF2A2C5C), 0.22), hell = mische(holz, Colors.white, 0.2), fertig = n >= 5 ? sanft(da, 0.4, 1) : 0.0;
    c
      ..drawRect(Rect.fromLTRB(m - 6, -b.hoch - 4, m + 6, 8), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(m - 4, -b.hoch - 4, m - 2, 8), Paint()..color = hell);
    for (final y in [oy - 23, oy + 21]) {
      c
        ..drawRRect(RRect.fromLTRBR(m - 8, y - 2.4, m + 8, y + 2.4, const Radius.circular(2.2)), Paint()..color = holz)
        ..drawRRect(RRect.fromLTRBR(m - 7, y - 1.7, m - 1, y - 0.6, const Radius.circular(0.6)), Paint()..color = hell);
    }
    // Die Hand kommt von rechts. Erst halten alle fünf, dann nur noch die Gewohnheit.
    final weg = 9.0 * fertig, klopft = n >= 5 ? stoss(da - 1.1, 0.3) + stoss(da - 1.5, 0.3) : 0.0, hx = m + 11 + weg - klopft * 7;
    c
      ..drawLine(Offset(hx + 9, oy + 3), Offset(hx + 80, oy + 26), strich(mantel, 17))
      ..drawLine(Offset(hx + 9, oy + 3), Offset(hx + 13, oy + 4.3), strich(const Color(0xFFF1EADC), 17.6))
      ..drawRRect(RRect.fromLTRBR(hx - 5.4, oy - 10.4, hx + 8, oy + 11, const Radius.circular(6)), Paint()..color = haut);
    for (var i = 0; i < 4; i++) {
      final los = n > i ? (n == i + 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.3)) : 1.0) : 0.0, y = oy - 7.6 + i * 5.2;
      // Angelegt greift er ums Holz, losgelassen steht er in die Luft.
      final von = Offset(hx - 2, y), knick = Offset.lerp(Offset(m - 2, y - 0.6), Offset(hx - 9, y - 3 + i * 0.7), los)!, spitze = Offset.lerp(Offset(m - 6.4, y + 0.6), Offset(hx - 15 + i * 0.8, y - 8 + i * 1.8), los)!;
      c
        ..drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(knick.dx, knick.dy, spitze.dx, spitze.dy), strich(mische(haut, const Color(0xFF7A3A30), 0.26), 5.1))
        ..drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(knick.dx, knick.dy, spitze.dx, spitze.dy), strich(haut, 4.5))
        ..drawCircle(spitze, 1.2, Paint()..color = const Color(0xFFF7D9CC));
    }
    final daumen = n >= 5 ? Curves.easeOutBack.transform(sanft(da, 0, 0.3)) : 0.0;
    c
      ..drawPath(Path()..moveTo(hx + 1, oy - 7)..quadraticBezierTo(hx - 1, oy - 14, Offset.lerp(Offset(m + 1, oy - 14.6), Offset(hx + 2, oy - 20), daumen)!.dx, Offset.lerp(Offset(m + 1, oy - 14.6), Offset(hx + 2, oy - 20), daumen)!.dy), strich(haut, 5))
      ..drawCircle(Offset(hx + 2, oy + 2), 0, Paint());
    // Fünf Abdrücke im Holz bleiben zurück.
    for (var i = 0; i < n && i < 4; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(m - 2.6, oy - 7 + i * 5.2), width: 6, height: 2.6), Paint()..color = const Color(0x33000000));
    }
    if (n >= 5) {
      final z = sanft(da, 1.1, 1.7), o = Offset(m - 13, oy - 15 - 4 * z);
      if (z > 0) {
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(z)
          ..drawPath(Path()..moveTo(0, 2.6)..cubicTo(-4.6, -1, -2.6, -4, 0, -1.8)..cubicTo(2.6, -4, 4.6, -1, 0, 2.6)..close(), Paint()..color = Wueste.rosa)
          ..restore();
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Das Lager danach

  void _maleLager(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, ruft = a.i == _ruft, n = a.i == _kamele ? a.mal : 2, da = a.i == _kamele ? a.seit : 9.0, f = a.fertigHer(_ruft), p = ruft ? a.anteil(_ruft) : 0.0, z = ruft ? a.her(_ruft) : 0.0;
    Wueste.weite(c, b, 0, t, mond: 1, mondx: m + (weit ? 30 : 17), mondhoch: weit ? 40 : 58);
    for (final (i, dx) in (weit ? const [(0, -62.0), (1, -30.0), (2, 62.0)] : const [(0, -22.0), (2, 23.0)])) {
      final an = f >= 0 ? sanft(f, 0.3 + 0.35 * i, 0.7 + 0.35 * i) : 0.0;
      Wueste.zelt(c, m + dx, t * 0.6, an: an, offen: 0.2 + 0.7 * an, farbe: i, sandhoch: 1.2);
    }
    // Noch schaukeln sie, aber jede ein bisschen weniger.
    final rest = 0.5 * math.exp(-(ruft ? z + 5 : a.her(_kamele)) * 0.22);
    c.drawLine(Offset(m - (weit ? 46 : 27), 2), Offset(m - (weit ? 46 : 27), -29), strich(const Color(0xFF3A2A30), 1));
    c.drawLine(Offset(m + (weit ? 46 : 27), 2), Offset(m + (weit ? 46 : 27), -29), strich(const Color(0xFF3A2A30), 1));
    Wueste.laternen(c, m - (weit ? 46 : 27), m + (weit ? 46 : 27), -29, t, abstand: weit ? 13 : 13, neigt: (i, _) => rest * math.sin(t * 3.4 + i * 0.7));
    Wueste.sand(c, b, 0);
    // Eine Uhr im Sand: zehn vor zehn.
    if (!ruft) {
      final u = Offset(m - (weit ? 60 : 21), weit ? 4.0 : 7.0);
      c
        ..drawPath(Path()..moveTo(u.dx - 10, u.dy + 2)..quadraticBezierTo(u.dx - 6, u.dy - 2, u.dx - 3, u.dy - 1), strich(Wueste.gold, 0.5))
        ..drawCircle(u, 4.6, Paint()..color = Wueste.gold)
        ..drawCircle(u, 3.7, Paint()..color = Wueste.papier);
      void zeiger(double w, double l, double d) => c.drawLine(u, u + Offset(math.sin(w) * l, -math.cos(w) * l), strich(Wueste.tinte, d));
      zeiger((9 + 50 / 60) * math.pi / 6, 1.9, 0.6);
      zeiger(50 / 60 * 2 * math.pi, 3, 0.4);
    }
    // Zwei Köpfe aus der Düne: erst ein großer, dann ein kleiner.
    final kx = m + (weit ? 20 : 3), k1 = n >= 1 ? (n == 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.5)) : 1.0) : 0.0, k2 = n >= 2 ? Curves.easeOutBack.transform(sanft(da, 0, 0.5)) : 0.0;
    if (!ruft || z < 0.6) {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(0, -b.hoch - 2, b.breit, 5.4))
        ..saveLayer(null, Paint()..color = Colors.white.withValues(alpha: ruft ? 1 - sanft(z, 0, 0.6) : 1));
      final ruf1 = n == 1 ? stoss(da - 0.2, 1) : 0.0, ruf2 = n == 2 ? stoss(da - 0.2, 0.9) : 0.0;
      if (k1 > 0) Wueste.kamel(c, Offset(kx - 16, 18 + 30 * (1 - k1)), t, g: 1.25, nurKopf: true, mault: ruf1, hebt: ruf1, nacht: 0.8);
      if (k2 > 0) Wueste.kamel(c, Offset(kx + 9, 12 + 20 * (1 - k2)), t + 1, g: 0.8, nurKopf: true, mault: ruf2, hebt: ruf2, klein: true, nacht: 0.7);
      c
        ..restore()
        ..restore();
      for (final (i, x, g) in [(1, kx + 1.6, 1.0), (2, kx + 18.6, 0.62)]) {
        if (n < i) continue;
        final w = n == i ? sanft(da, 0, 0.5) : 1.0;
        c.drawPath(Path()..moveTo(x - 15 * g, 5.6)..quadraticBezierTo(x - 5 * g, 5.6 - 6 * g * w, x + 3 * g, 3.6)..quadraticBezierTo(x + 9 * g, 5.4 - 3 * g * w, x + 15 * g, 5.6)..close(), Paint()..color = const Color(0xFF6A6DA2));
        if (n == i && da < 1.6) blase(c, Offset(x + (i == 1 ? 6 : 4) * g, i == 1 ? -18 : -11), i == 1 ? '!!!' : '!', sanft(da, 0.15, 0.4) * (1 - sanft(da, 1.3, 1.6)), gross: i == 1 ? 5 : 3.6, links: i == 1 && !weit);
      }
    }
    // Idris mit der Laterne, so ruhig wie immer. Du stehst unter der Tafel auf.
    if (ruft) {
      final tl = m - (weit ? 16.0 : 8.0), tr = m + (weit ? 44.0 : 27.0), ix = m - (weit ? 34 : 19);
      schein(c, Offset(ix + 8, -12), 26, Wueste.warm, 0.6 * sanft(z, 0, 0.6));
      Wueste.idris.male(c, Offset(ix, 4), zeit: t, licht: 0.95, hand: const Offset(8, -14), amKopf: (c) => Wueste.quasten(c, t), inDerHand: (c) => Wueste.laterne(c), nickt: -0.05);
      final auf = sanft(p, 0.1, 0.9), dx = m + (weit ? 12 : 3);
      c
        ..save()
        ..translate(dx + 7 * auf, 5 + 6 * (1 - auf));
      if (auf < 0.5) {
        _du.sitze(c, licht: 0.8, zeit: t, sitz: 1.6, beugt: 0.2, amKopf: Wueste.nase);
      } else {
        c
          ..save()
          ..scale(-1, 1);
        _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, amKopf: Wueste.nase, beugt: 0.3 * (1 - auf) * 2);
        c.restore();
      }
      c.restore();
      // Die Tafel steht vor dir. Beim Aufstehen rieselt es von dir herunter.
      Wueste.tafel(c, tl, tr, y: -7.4, boden: 8, h: 0.62);
      if (auf > 0.05 && f < 1.6) {
        for (var i = 0; i < 18; i++) {
          final q = (t * 1.3 + wuerfel(i)) % 1;
          c.drawCircle(Offset(dx + 7 * auf - 6 + 12 * wuerfel(i + 6), -22 * auf + 18 * q), 0.45, Paint()..color = const Color(0xFFE8C48A).withValues(alpha: 1 - q));
        }
      }
      final wort = Garten.zitate(saetze[4]);
      if (wort.isNotEmpty) blase(c, Offset(ix + 3, -31), wort.first, sanft(z, 0.5, 0.8), gross: weit ? 5 : 4.4);
      // Aus den Zelten melden sich die Ersten.
      if (f >= 0) {
        for (final (i, dx) in (weit ? const [(0, -62.0), (2, 62.0)] : const [(2, 23.0)])) {
          final w = sanft(f, 0.6 + 0.35 * i, 1 + 0.35 * i);
          if (w > 0) blase(c, Offset(m + dx, weit ? -15 : -26), '${weit ? i ~/ 2 + 1 : 1}', w, gross: 4.4, links: dx > 0);
        }
      }
    }
    c.restore();
  }
}
