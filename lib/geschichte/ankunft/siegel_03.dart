import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, Freitag, drei Uhr früh: Gerüche, die nicht in eine Wüste gehören, eine Nase, die einem davon nicht
/// traut, und eine Lampe vor einer Tür.
class AnkunftVanille extends Ankunftsbild {
  AnkunftVanille(super.look);

  static const _nase = 1, _lampe = 2, _gelernt = 3;

  @override
  List<String> get atmo => const ['atmo_sternnacht', 'atmo_sternnacht', 'atmo_sternnacht', 'atmo_sternnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg3_schnuppern, Icons.air_rounded, mal: 3, ab: 1, pause: 1, klang: (n) => Klang.instanz.spiele('eigen_schnief', varianten: 1, laut: 0.45, tonhoehe: 0.94 + 0.06 * n))),
    Augenblick(zeile: 1, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg3_wind, Icons.north_east_rounded, dauer: 3.4, ab: 0.8, klang: (n) {
      if (n == 1 || n == 11) Klang.instanz.spiele('eigen_schnief', varianten: 1, laut: 0.45);
      if (n == 20) Klang.instanz.einmal('szene_vanille', laut: 0.8);
    })),
    Augenblick(zeile: 2, nach: 3.2, tat: Tat.halten((l) => l.ankunft_sg3_lampe, Icons.light_mode_outlined, dauer: 3.2, ab: 1.4, klang: (n) {
      if (n == 1) Klang.instanz.spiele('laterne_an', varianten: 1, laut: 0.45);
      if (n == 2) Klang.instanz.einmal('szene_sternkoenigin', laut: 0.7, nach: const Duration(milliseconds: 300));
    })),
    Augenblick(zeile: 3, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg3_schliessen, Icons.link_rounded, mal: 3, ab: 1, pause: 0.8, klang: (n) => Klang.instanz.spiele(n == 1 ? 'hand_becher' : (n == 2 ? 'regung_stoff' : 'aufhorchen'), varianten: 1, laut: 0.4))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _nase || _lampe:
        _maleGrab(c, b, a);
      case _gelernt:
        _maleGasse(c, b, a);
      default:
        _maleGerueche(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Schnee, Rasen, das hier

  void _maleGerueche(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Wueste.weite(c, b, 0, t, mond: 1, mondx: m - (weit ? 60 : 24), mondhoch: weit ? 38 : 60);
    Wueste.sand(c, b, 0);
    final x = m - (weit ? 44 : 16);
    c
      ..save()
      ..translate(x, 5);
    _du.male(c, weg: 0, tempo: 0, licht: 0.8, zeit: t, nickt: -0.14 - 0.12 * stoss(da, 0.6) * (n > 0 ? 1 : 0), amKopf: Wueste.nase);
    c.restore();
    // Jeder Atemzug bringt etwas mit, das hier nichts verloren hat.
    final wo = weit ? [Offset(m - 12, -30), Offset(m + 22, -21), Offset(m + 56, -30)] : [Offset(m - 13, -52), Offset(m + 14, -41), Offset(m + 6, -18)];
    for (var i = 0; i < 3; i++) {
      if (n <= i) continue;
      final auf = n == i + 1 ? Curves.easeOutBack.transform(sanft(da, 0.1, 0.6)) : 1.0, o = wo[i] + Offset(0, 0.6 * math.sin(t * 1.1 + i * 2)), r = weit ? 13.0 : 11.6;
      if (i < 2) {
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(auf * r / 13)
          ..drawCircle(Offset.zero, 13.8, Paint()..color = const Color(0x55FFFFFF))
          ..clipPath(Path()..addOval(const Rect.fromLTRB(-13, -13, 13, 13)));
        i == 0 ? _schnee(c, t) : _rasen(c, t);
        c
          ..restore()
          ..drawCircle(o, r * auf, strich(const Color(0xCCFFFFFF), 0.7));
      } else {
        final q = [o + const Offset(16, 5), o + const Offset(4, -5), o + const Offset(-6, 4), o + const Offset(-12, -2)];
        schein(c, o, 24, Wueste.vanille, 0.5 * auf);
        Wueste.duft(c, q, auf.clamp(0.0, 1.0), t, breit: 2.6);
        schreibe(c, '?', o + Offset(3, -11 - 2 * stoss(da, 0.5)), gross: 9 * auf.clamp(0.01, 1.2), farbe: Wueste.vanille);
      }
    }
    c.restore();
  }

  static void _schnee(Canvas c, double t) {
    verlauf(c, const Rect.fromLTRB(-13, -13, 13, 13), const [Color(0xFF9CC4EC), Color(0xFFE6F2FF)]);
    c
      ..drawPath(Path()..moveTo(-14, 6)..quadraticBezierTo(-4, 1, 4, 5)..quadraticBezierTo(10, 8, 14, 4)..lineTo(14, 14)..lineTo(-14, 14)..close(), Paint()..color = Colors.white)
      // Ein Schneemann mit Karotte. Er hat hier wirklich nichts verloren.
      ..drawCircle(const Offset(0, 5.4), 4.4, Paint()..color = const Color(0xFFF4FAFF))
      ..drawCircle(const Offset(0, 5.4), 4.4, strich(const Color(0xFFC3D8EC), 0.35))
      ..drawCircle(const Offset(0, -1.4), 3, Paint()..color = const Color(0xFFF4FAFF))
      ..drawCircle(const Offset(0, -1.4), 3, strich(const Color(0xFFC3D8EC), 0.35))
      ..drawCircle(const Offset(-1, -2.2), 0.4, Paint()..color = Wueste.tinte)
      ..drawCircle(const Offset(1.1, -2.2), 0.4, Paint()..color = Wueste.tinte)
      ..drawPath(Path()..moveTo(0, -1.6)..lineTo(4.2, -0.8)..lineTo(0, -0.7)..close(), Paint()..color = const Color(0xFFF08A3C))
      ..drawRect(const Rect.fromLTRB(-2.4, -5.2, 2.4, -4.2), Paint()..color = const Color(0xFF2B3050))
      ..drawRect(const Rect.fromLTRB(-1.6, -8, 1.6, -4.6), Paint()..color = const Color(0xFF2B3050));
    for (var i = 0; i < 16; i++) {
      c.drawCircle(Offset(-12 + 24 * wuerfel(i) + math.sin(t + i), -13 + (26 * wuerfel(i + 9) + t * 4) % 26), 0.5, Paint()..color = Colors.white);
    }
  }

  static void _rasen(Canvas c, double t) {
    verlauf(c, const Rect.fromLTRB(-13, -13, 13, 13), const [Color(0xFF6FC3E8), Color(0xFFD8F0E0)]);
    c.drawRect(const Rect.fromLTRB(-14, 2, 14, 14), Paint()..color = const Color(0xFF5DAE4A));
    final x = -3 + 2 * math.sin(t * 0.9);
    // Links hoch, rechts kurz: Der Mäher war schon da.
    c.drawRect(Rect.fromLTRB(-14, 2, x, 14), Paint()..color = const Color(0xFF8ED06A));
    for (var i = 0; i < 22; i++) {
      final gx = x + 3 + i * 0.9;
      c.drawLine(Offset(gx, 4), Offset(gx + 0.4 * math.sin(t * 2 + i), -1 - 1.6 * wuerfel(i)), strich(const Color(0xFF3F8A3A), 0.5));
    }
    c
      ..drawLine(Offset(x - 1, 2.4), Offset(x - 9, -5), strich(const Color(0xFF7A4E30), 0.8))
      ..drawRRect(RRect.fromLTRBR(x - 2.6, 0, x + 3, 3.4, const Radius.circular(0.8)), Paint()..color = Wueste.rot)
      ..drawCircle(Offset(x - 1.4, 4), 1.6, Paint()..color = const Color(0xFF2B3050))
      ..drawCircle(Offset(x + 2, 4), 1.6, Paint()..color = const Color(0xFF2B3050));
    for (var i = 0; i < 9; i++) {
      final q = (t * 1.6 + wuerfel(i)) % 1;
      c.drawLine(Offset(x - 2 - 8 * q, 1 - 9 * q + 12 * q * q), Offset(x - 1.2 - 8 * q, 0.4 - 9 * q + 12 * q * q), strich(const Color(0xFF3F8A3A), 0.5));
    }
  }

  // ------------------------------------------------------------------ Vor dem Grab

  /// Die Königin, von der jemand träumen wollte: Sterne, die zusammengehören. Einheit 1, Mitte im Nullpunkt.
  static const _sterne = [Offset(-1.4, 11), Offset(-3, 6.4), Offset(-5.4, 5.2), Offset(-5, 2.8), Offset(-6.8, 1.4), Offset(-4.8, -2), Offset(-2.6, -11.5), Offset(8, -9), Offset(4.6, 1), Offset(2.6, 6), Offset(4.4, 11)];

  void _maleGrab(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, lampe = a.i == _lampe, p = lampe ? 1.0 : a.anteil(_nase), f = a.fertigHer(_nase), q = a.anteil(_lampe), g = a.fertigHer(_lampe);
    // Beim zweiten Satz rückt die Tür in die Mitte.
    final schwenk = lampe ? sanft(a.her(_lampe), 0, 1.6) : 0.0, gx = m + (weit ? 34 : 18) - (weit ? 20 : 14) * schwenk, hell = 0.45 + 0.55 * q;
    Wueste.weite(c, b, 10 * schwenk, t, mond: 1 - 0.6 * q, mondx: m - (weit ? 66 : 26) - 8 * schwenk, mondhoch: weit ? 40 : 62);
    // Die Sterne rücken zusammen, wenn die Lampe heller wird.
    if (lampe) {
      final o = weit ? Offset(gx - 66, -35) : Offset(m - 11, -57), g0 = weit ? 1.2 : 1.1;
      for (var i = 0; i < _sterne.length; i++) {
        final w = sanft(q * _sterne.length, i.toDouble(), i + 1.4), s = o + _sterne[i] * g0;
        if (w <= 0) continue;
        schein(c, s, 4, const Color(0xFFFFF3CF), 0.9 * w);
        c.drawCircle(s, 0.75 * w * (0.85 + 0.15 * math.sin(t * 3 + i)), Paint()..color = Colors.white);
        if (i > 0 && g >= 0) c.drawLine(o + _sterne[i - 1] * g0, Offset.lerp(o + _sterne[i - 1] * g0, s, sanft(g, i * 0.12, i * 0.12 + 0.3))!, strich(const Color(0x99FFF3CF), 0.35));
      }
      if (g > 1.6) c.drawCircle(o + const Offset(-2.4, 0.4) * g0, 0.6, Paint()..color = const Color(0xFFFFF3CF).withValues(alpha: sanft(g, 1.6, 2)));
    }
    Wueste.grab(c, gx, t, an: hell * 0.9, y: 1.5);
    Wueste.sand(c, b, 6 * schwenk, ab: 1.5);
    schein(c, Offset(gx - 13, 3), 30, Wueste.warm, 0.5 * hell);
    // Idris’ Lampe, allein vor der Tür.
    c
      ..save()
      ..translate(gx - 13, -4)
      ..scale(1.1);
    Wueste.laterne(c, an: 0.6 + 0.4 * q);
    c.restore();
    if (schwenk < 1 || weit) {
      final x = m - (weit ? 34 : 14) - (weit ? 8 : 40) * schwenk;
      final zu = p * 0.24 + (f >= 0 ? 0.06 : 0);
      c
        ..save()
        ..translate(x, 5.4);
      _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, nickt: lampe ? 0.1 * schwenk : -zu, ohneHut: lampe && schwenk > 0.5, hand: lampe && schwenk > 0.5 ? const Offset(4.4, -13) : null, amKopf: (c) => Wueste.nase(c));
      c.restore();
      if (!lampe) {
        // Der Duft kommt an, dreht eine Runde um den Kopf und tut unschuldig. Mit Heiligenschein.
        final k = Offset(x + 1, -24);
        final bahn = weit ? [Offset(b.breit + 6, -14), Offset(m + 30, -34), Offset(m, -20), k + const Offset(13, -5), k + const Offset(4, -2)] : [Offset(b.breit + 6, -40), Offset(m + 16, -50), Offset(m + 4, -36), k + const Offset(12, -6), k + const Offset(4, -2)];
        schein(c, k + const Offset(3, 1), 7, const Color(0xFFFF6A4C), 0.6 * p);
        Wueste.duft(c, bahn, p, t);
        if (f >= 0) {
          final h = Curves.easeOutBack.transform(sanft(f, 0.2, 0.7)), o = k + Offset(weit ? 16 : 14, -15 + 0.6 * math.sin(t * 2));
          c
            ..save()
            ..translate(o.dx, o.dy)
            ..scale(h);
          schein(c, Offset.zero, 13, const Color(0xFFFFF0B0), 0.8);
          c
            ..drawOval(const Rect.fromLTRB(-5.4, -8.4, 5.4, -5.4), strich(const Color(0xFFFFE27A), 0.9))
            ..drawCircle(Offset.zero, 4.4, Paint()..color = Wueste.vanille)
            ..drawCircle(const Offset(-1.5, -0.6), 0.55, Paint()..color = Wueste.tinte)
            ..drawCircle(const Offset(1.5, -0.6), 0.55, Paint()..color = Wueste.tinte)
            ..drawArc(const Rect.fromLTRB(-1.8, -0.6, 1.8, 2.2), 0.3, 2.5, false, strich(Wueste.tinte, 0.4))
            ..drawPath(Path()..moveTo(-3.6, -4.4)..quadraticBezierTo(-9.4, -7, -8, 0)..quadraticBezierTo(-5.6, 0.6, -3.8, -1)..close(), Paint()..color = const Color(0xEEFFFFFF))
            ..drawPath(Path()..moveTo(3.6, -4.4)..quadraticBezierTo(9.4, -7, 8, 0)..quadraticBezierTo(5.6, 0.6, 3.8, -1)..close(), Paint()..color = const Color(0xEEFFFFFF))
            ..restore();
          // Du glaubst ihm kein Wort.
          blase(c, k + Offset(weit ? -4 : 0, -8), '…', sanft(f, 0.9, 1.1), gross: 5, links: weit);
        }
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Wer nachts isst

  void _maleGasse(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Wueste.weite(c, b, 24, t, mond: 1, mondx: m + (weit ? 68 : 26), mondhoch: weit ? 24 : 64);
    for (final (i, dx) in (weit ? const [(0, -64.0), (1, -38.0), (2, 38.0), (0, 64.0)] : const [(0, -24.0), (2, 25.0)])) {
      Wueste.zelt(c, m + dx, t * 0.6 + i, offen: 0, farbe: i, sandhoch: 0.7);
      for (var k = 0; k < 2; k++) {
        final q = (t * 0.32 + k * 0.5 + i * 0.21 + (dx > 0 ? 0.13 : 0)) % 1;
        schreibe(c, 'z', Offset(m + dx + 5 + 5 * q, -19 - 9 * q), gross: 3 + 1.6 * q, farbe: Wueste.creme, alpha: 0.8 * math.sin(q * math.pi));
      }
    }
    Wueste.sand(c, b, 24);
    c
      ..save()
      ..translate(m, 6);
    _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, nickt: -0.06, amKopf: Wueste.nase, hand: Offset(3.6, -17.4 + 0.4 * stoss(da, 0.4)));
    c.restore();
    // Drei Gedanken, einer nach dem anderen: ein Löffel, ein waches Auge, ein Grund.
    final y = weit ? -38.0 : -46.0, dx = weit ? 27.0 : 19.0, r = weit ? 9.6 : 8.4;
    for (var i = 0; i < 3; i++) {
      if (n <= i) continue;
      final auf = n == i + 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.45)) : 1.0, o = Offset(m + (i - 1) * dx, y + (i == 1 ? -3 : 0) + 0.5 * math.sin(t * 1.2 + i));
      if (i > 0) {
        final von = Offset(m + (i - 2) * dx + r + 1, y + (i == 2 ? -2 : -0.6)), bis = Offset(o.dx - r - 1, o.dy);
        c.drawLine(von, Offset.lerp(von, bis, n == i + 1 ? sanft(da, 0, 0.3) : 1)!, strich(Wueste.creme, 1.2));
      } else {
        for (var k = 0; k < 3; k++) {
          c.drawCircle(Offset.lerp(Offset(m, -21), Offset(m - dx + 5, y + r - 1), 0.2 + 0.3 * k)!, 0.7 + 0.4 * k, Paint()..color = Wueste.creme);
        }
      }
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(auf * r / 9.6)
        ..drawCircle(Offset.zero, 9.6, Paint()..color = Wueste.creme);
      switch (i) {
        case 0:
          c
            ..drawPath(Path()..moveTo(-5.6, 0)..lineTo(5.6, 0)..quadraticBezierTo(4.6, 5.4, 0, 5.4)..quadraticBezierTo(-4.6, 5.4, -5.6, 0)..close(), Paint()..color = const Color(0xFF7FA6B8))
            ..drawOval(const Rect.fromLTRB(-5.6, -1.4, 5.6, 1.4), Paint()..color = const Color(0xFFB4CDD8))
            ..save()
            ..translate(1.4, -1.6 - 2.4 * stoss((t % 2.4) - 0.6, 0.7))
            ..rotate(0.5)
            ..drawLine(const Offset(0, 0), const Offset(0, -6.6), strich(const Color(0xFF8A8A96), 0.9))
            ..drawOval(const Rect.fromLTRB(-1.4, -1.6, 1.4, 2.4), Paint()..color = const Color(0xFFAFAFBC))
            ..restore();
        case 1:
          final zu = (t % 3.1) < 0.14 ? 0.1 : 1.0;
          c
            ..drawPath(Path()..moveTo(-6.4, 0)..quadraticBezierTo(0, -7.4 * zu, 6.4, 0)..quadraticBezierTo(0, 7.4 * zu, -6.4, 0)..close(), Paint()..color = Colors.white)
            ..drawPath(Path()..moveTo(-6.4, 0)..quadraticBezierTo(0, -7.4 * zu, 6.4, 0)..quadraticBezierTo(0, 7.4 * zu, -6.4, 0)..close(), strich(Wueste.tinte, 0.7));
          if (zu > 0.5) {
            c
              ..drawCircle(Offset(0.8 * math.sin(t), 0), 2.6, Paint()..color = const Color(0xFF3E7C8C))
              ..drawCircle(Offset(0.8 * math.sin(t), 0), 1.2, Paint()..color = Wueste.tinte);
          }
          for (final w in const [-0.5, 0.0, 0.5]) {
            c.drawLine(Offset(math.sin(w) * 5.6, -4.8 - math.cos(w) * 0.6), Offset(math.sin(w) * 8, -7.2 - math.cos(w) * 0.6), strich(Wueste.tinte, 0.5));
          }
        default:
          schreibe(c, '?', const Offset(0, 0.2), gross: 11, farbe: Wueste.rot, stil: Burg.hand);
      }
      c.restore();
    }
    c.restore();
  }
}
