import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Zeugen, lebend: eine Schlange aus lauter Paaren, eine Waage für Fracht, hundertzwölf Sekunden an einem dünnen Seil.
class AnkunftZeugen extends Ankunftsbild {
  AnkunftZeugen(super.look);

  static const _schlange = 0, _paare = 1, _waage = 2, _schein = 3, _fahrt = 4, _oben = 5;

  @override
  List<String> get atmo => const ['atmo_bahnhof', 'atmo_bahnhof', 'atmo_schnee', 'atmo_schnee', 'atmo_wind', 'atmo_wind'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 0.8,
      tat: Tat.halten((l) => l.ankunft_g10_vorbei, Icons.directions_walk_rounded, dauer: 8, ab: 0.8, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.55, spuerbar: false)),
    ),
    Augenblick(
      zeile: 1,
      nach: 2.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g10_anstupsen, Icons.waving_hand_outlined, mal: 3, pause: 1.1, ab: 1.6, klang: (n) => Klang.instanz.spiele(n == 2 ? 'eigen_raeusper' : 'kino_raunt', varianten: 2, laut: 0.35, nach: const Duration(milliseconds: 380))),
    ),
    Augenblick(
      zeile: 2,
      nach: 0.6,
      tat: Tat.tippen((l) => l.ankunft_g10_waage, Icons.scale_outlined, mal: 1, ab: 1, klang: (_) => Klang.instanz.spiele('ding_waage', varianten: 2, laut: 0.9, nach: const Duration(milliseconds: 420))),
    ),
    Augenblick(
      nach: 4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g10_nehmen, Icons.receipt_long_outlined, mal: 1, ab: 1.3, klang: (_) => Klang.instanz.spiele('karte', varianten: 3, laut: 0.8, nach: const Duration(milliseconds: 150))),
    ),
    Augenblick(
      zeile: 3,
      nach: 0.5,
      klang: () => Klang.instanz.einmal('szene_gondelan', laut: 0.6),
      tat: Tat.halten((l) => l.ankunft_g10_hinauf, Icons.arrow_upward_rounded, dauer: 12, ab: 0.8, klang: (z) {
        if (z == 1) Klang.instanz.einmal('szene_seilsingt', laut: 0.5);
        if (z == 10) Klang.instanz.einmal('szene_gondelschwankt', laut: 0.6);
        if (z == 14) Klang.instanz.einmal('szene_gondelgeht', laut: 0.5);
      }),
    ),
    Augenblick(
      zeile: 4,
      nach: 2.6,
      klang: () => Klang.instanz.einmal('szene_seilhalt', laut: 0.6, nach: const Duration(milliseconds: 500)),
      tat: Tat.tippen((l) => l.ankunft_g10_aussteigen, Icons.logout_rounded, mal: 1, ab: 2.6, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.7, nach: const Duration(milliseconds: 500))),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.05), _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05);
  static const _stahl = Color(0xFF3D4A5C), _dunkel = Color(0xFF232B3A), _gelb = Color(0xFFE0A93A), _rot = Color(0xFFB2333C);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _schlange || _paare:
        _inDerSchlange(c, b, a, schmal);
      case _waage || _schein:
        _aufDerWaage(c, b, a, schmal);
      case _fahrt:
        _hinauf(c, b, a, schmal);
      default:
        _angekommen(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Ein heller Wintertag kurz vor drei. [spaet] 0 bis 1 macht den Rand rosa.
  static void _tag(Canvas c, Buehne b, [double spaet = 0]) => verlauf(
    c,
    Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 2),
    [mische(const Color(0xFF6F8FBC), const Color(0xFF55699C), spaet), mische(const Color(0xFFADC3DE), const Color(0xFFAFA6C6), spaet), mische(const Color(0xFFEFE2D0), const Color(0xFFF6C49A), spaet)],
    const [0, 0.55, 1],
  );

  // ------------------------------------------------------------------ Zwei und zwei

  /// Wer da steht, immer zwei nebeneinander.
  static final _zwei = [
    (Mensch('#5E7A5A', '#eac3a6', '#cfc6ba', kopf: 'cloche'), Mensch('#7A5A86', '#d9a983', '#2b1d14', kopf: 'cap', breit: 1.1)),
    (Mensch('#A8483A', '#b98260', '#191412', breit: 0.96), Mensch('#4E6A8E', '#f1c9a5', '#6b4a3a', kopf: 'bowler', hoch: 1.05)),
    (Mensch('#C8782E', '#efc9a6', '#2b1d14', breit: 0.8, hoch: 0.72), Mensch('#3F6A66', '#efd6c0', '#ece8e1', kopf: 'bun', kleid: true, breit: 0.94, hoch: 0.93)),
    (Mensch('#8A5A3E', '#eac3a6', '#5e3c23', kopf: 'top', hoch: 1.02), Mensch('#B0863E', '#efd0b4', '#8a6a45', kopf: 'beret', breit: 0.94, hoch: 0.92)),
    (Mensch('#46607E', '#d9a983', '#17120f', hoch: 1.04), Mensch('#B96A7C', '#f2d2bd', '#8a5a34', kopf: 'cloche', kleid: true, breit: 0.92, hoch: 0.94)),
  ];

  static const _bis = 150.0, _reihe = 27.0;

  void _inDerSchlange(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, weg = _bis * a.anteil(_schlange), n = a.i == _paare ? a.mal : 0, hin = n == 0 ? 0.0 : (n - 1 + sanft(a.seit, -0.1, 0.3)).clamp(0, 2).toDouble();
    // Am Handy geht das Bild mit, wenn du die Reihe zurückgehst.
    final m = schmal ? b.breit * (0.56 - 0.25 * sanft(a.anteil(_schlange), 0.8, 1)) + 20 * hin : b.breit * 0.47, g = schmal ? 1.0 : 1.14;
    _tag(c, b);
    c.drawPath(huegel(-60, b.breit + 60, 40, 9, 26, 1 + weg * 0.001), Paint()..color = const Color(0xFFC3CFE2));
    // Hinten der Berg, zu dem alle wollen, mit dem Haus und dem Mast darauf.
    final bx = b.breit * (schmal ? 0.42 : 0.36) - weg * 0.05;
    c
      ..drawPath(Path()..moveTo(bx - 62, 2)..quadraticBezierTo(bx - 26, -30, bx - 12, -50)..quadraticBezierTo(bx, -60, bx + 14, -50)..quadraticBezierTo(bx + 32, -26, bx + 70, 2)..close(), Paint()..color = const Color(0xFFDDE5F0))
      ..drawRect(Rect.fromLTRB(bx - 6, -57.6, bx + 6, -53), Paint()..color = const Color(0xFF6D7A96))
      ..drawRect(Rect.fromLTRB(bx - 6.6, -58.6, bx + 6.6, -57.4), Paint()..color = Winter.weiss)
      ..drawLine(Offset(bx + 2, -57), Offset(bx + 2, -69), strich(_rot, 0.6));
    for (var i = 0; i < 26; i++) {
      final x = bx - 44 + i * 3.6, y = -54 + 0.022 * math.pow(x - bx, 2) + 4;
      if ((x - bx).abs() > 9) c.drawPath(Path()..moveTo(x - 1.4, y + 2)..lineTo(x, y - 3.4 - 2 * wuerfel(i))..lineTo(x + 1.4, y + 2)..close(), Paint()..color = const Color(0xFF7F92AC));
    }
    heran(c, m, g, () {
      double x(double welt) => welt - weg + m;
      Winter.zeile(c, b, weg * 0.45 + 300, hoch: 30, wand: const Color(0xFF8C99B8), licht: 0.25, saat: 5);
      c.drawRect(Rect.fromLTRB(-60, -46, b.breit + 60, 1), Paint()..color = const Color(0x40DCE6F4));
      if (x(-34) > -60) _bahnhof(c, x(-34), t);
      if (x(_bis + 34) < b.breit + 80) _rampe(c, x(_bis + 34), t);
      Winter.boden(c, b, weg);
      for (final w in const [18.0, 92.0]) {
        if (x(w) > -30 && x(w) < b.breit + 30) Winter.laterne(c, Offset(x(w), 0.6), zeit: t, an: 0);
      }
      // Das Seil geht über alle hinweg, von der Rampe den Berg hinauf.
      c.drawLine(Offset(x(_bis + 44), -39), Offset(x(_bis + 44) + 150, -112), strich(_dunkel, 0.6));
      // Paar null steht vorn an der Rampe, die anderen dahinter bis zum Bahnhof.
      for (var k = 6; k >= 0; k--) {
        final px = x(_bis + 15 - k * _reihe);
        if (px < -14 || px > b.breit + 14) continue;
        final (eins, zwei) = _zwei[k % 5];
        final auf = k < n ? (k == n - 1 ? a.seit : 9.0) : -1.0, dreht = auf > 0.42;
        // Ab und zu ein Blick zur Seite, und schnell wieder weg.
        final p = (t * 0.27 + k * 0.37) % 1, linksGuckt = dreht || p < 0.16, rechtsGuckt = dreht || p > 0.5 && p < 0.66;
        final nick = dreht ? 0.07 * math.sin(t * 2.4 + k) : 0.12, ruck = auf < 0 ? 0.0 : 1.4 * stoss(auf - 0.2, 0.4);
        eins.male(c, Offset(px - 4 - ruck, 2.2), zeit: t + k, links: !linksGuckt, licht: 1, nickt: nick, augenZu: false, hand: dreht ? Offset(6.4 + 0.5 * math.sin(t * 3 + k), -14) : null);
        zwei.male(c, Offset(px + 4 + ruck, 2.7), zeit: t + k + 5, links: rechtsGuckt, licht: 1, nickt: dreht ? -nick : 0.1, hand: dreht && k.isOdd ? Offset(6, -15 + 0.6 * math.sin(t * 2.6)) : null);
        for (final (q, d) in const [(0, -2.0), (1, 7.4)]) {
          final w = (t * 0.42 + k * 0.31 + q * 0.5) % 1;
          c.drawCircle(Offset(px + d + (q == 0 ? -2 : 1) * 1.6 * w, -20.6 - 2.4 * w), 0.6 + 1.3 * w, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - w)));
        }
      }
      // Du, davor. An der Rampe drehst du dich um und stupst eins nach dem anderen an.
      final dreh = a.i == _paare && a.her(_paare) > 0.7, stups = a.i == _paare && n > 0 ? stoss(a.seit, 0.62) : 0.0;
      final geht = a.i == _schlange ? a.tempo : (n > 1 && a.seit < 0.4 ? 0.8 : 0.0);
      final dx = m - hin * _reihe + (a.i == _paare ? 27.0 : 27 * sanft(a.weit, 0.86, 1));
      Winter.spuren(c, b, weg, -18, weg + dx - m, 7);
      c
        ..save()
        ..translate(dx, 6.4);
      if (dreh) c.scale(-1, 1);
      _du.male(c, weg: weg + (dreh ? hin * _reihe : dx - m), tempo: geht, licht: 1, zeit: t, nickt: 0.03, hand: stups > 0 ? Offset(6 + 4.6 * stups, -15 - 1.4 * stups) : null);
      c.restore();
      if (a.i == _paare) {
        final texte = [l.ankunft_g10_aeh, l.ankunft_g10_also, l.ankunft_g10_schnee];
        for (var k = 0; k < math.min(n, 3); k++) {
          final her = k == n - 1 ? a.seit : 9.0, px = x(_bis + 15 - k * _reihe), rechts = k.isOdd;
          blase(c, Offset(px + (rechts ? 3 : -3), rechts ? -25.6 : -23.4 - (k == 2 ? 1 : 0)), texte[k], sanft(her, 0.5, 0.72), gross: schmal ? 2.6 : 3, links: k == 2 && !schmal);
        }
      }
    });
    schnee(c, b, t, flocken: 70, wind: -3, tempo: 7);
  }

  /// Der Bahnhof, unten am Ende der Schlange.
  static void _bahnhof(Canvas c, double x, double t) {
    const wand = Color(0xFFB98F72), kante = Color(0xFFE6D8C2);
    c
      ..drawRect(Rect.fromLTRB(x - 40, -27, x + 26, 1), Paint()..color = wand)
      ..drawPath(Path()..moveTo(x - 43, -26)..lineTo(x - 36, -36)..lineTo(x + 22, -36)..lineTo(x + 29, -26)..close(), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(x - 14, -46, x + 6, 1), Paint()..color = mische(wand, Colors.white, 0.12))
      ..drawPath(Path()..moveTo(x - 17, -45)..lineTo(x - 4, -56)..lineTo(x + 9, -45)..close(), Paint()..color = Winter.weiss)
      ..drawCircle(Offset(x - 4, -38), 4.6, Paint()..color = const Color(0xFFF7F0DF))
      ..drawCircle(Offset(x - 4, -38), 4.6, strich(_dunkel, 0.7))
      // Kurz vor drei.
      ..drawLine(Offset(x - 4, -38), Offset(x - 1.6, -38.2), strich(_dunkel, 0.8))
      ..drawLine(Offset(x - 4, -38), Offset(x - 5.6, -41.4), strich(_dunkel, 0.6));
    for (final dx in const [-34.0, -24.0, 12.0]) {
      c
        ..drawRRect(RRect.fromLTRBAndCorners(x + dx - 0.7, -20.7, x + dx + 7.7, 0, topLeft: const Radius.circular(4.2), topRight: const Radius.circular(4.2)), Paint()..color = kante)
        ..drawRRect(RRect.fromLTRBAndCorners(x + dx, -20, x + dx + 7, 0, topLeft: const Radius.circular(3.5), topRight: const Radius.circular(3.5)), Paint()..color = const Color(0xFFFFD78C));
    }
    c
      ..drawRRect(RRect.fromLTRBAndCorners(x - 10, -24, x + 2, 0, topLeft: const Radius.circular(6), topRight: const Radius.circular(6)), Paint()..color = kante)
      ..drawRRect(RRect.fromLTRBAndCorners(x - 9, -23, x + 1, 0, topLeft: const Radius.circular(5), topRight: const Radius.circular(5)), Paint()..color = const Color(0xFF6A3B34));
  }

  /// Laderampe zwei: Enzos Schuppen, ein Tor, ein großes Rad unter dem Dach.
  void _rampe(Canvas c, double x, double t) {
    const holz = Color(0xFF8E5F43);
    c
      ..drawRect(Rect.fromLTRB(x - 4, -36, x + 80, 1), Paint()..color = holz)
      ..drawPath(Path()..moveTo(x - 9, -34)..lineTo(x + 34, -50)..lineTo(x + 84, -34)..lineTo(x + 84, -37)..lineTo(x + 34, -54)..lineTo(x - 9, -37)..close(), Paint()..color = Winter.weiss)
      ..drawPath(Path()..moveTo(x - 4, -35)..lineTo(x + 34, -50)..lineTo(x + 80, -35)..close(), Paint()..color = mische(holz, Colors.black, 0.18));
    for (var i = 0; i < 21; i++) {
      c.drawLine(Offset(x + i * 4, -35), Offset(x + i * 4, 0), strich(const Color(0x33301A10), 0.4));
    }
    c
      ..drawRect(Rect.fromLTRB(x + 5, -27, x + 27, 0), Paint()..color = const Color(0xFF3A2A26))
      ..drawRect(Rect.fromLTRB(x + 6, -26, x + 26, 0), Paint()..color = const Color(0xFFE8B96A));
    _rad(c, Offset(x + 16, -15), 8.6, t * 0.5);
    c
      ..drawRRect(RRect.fromLTRBR(x + 2, -34.6, x + 30, -28.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF2F4F56))
      ..drawRect(Rect.fromLTRB(x + 1.4, -35.6, x + 30.6, -34.2), Paint()..color = Winter.weiss);
    schreibe(c, l.ankunft_g10_rampe, Offset(x + 16, -31.4), gross: 3.8, farbe: const Color(0xFFF1E6D2), stil: _titel, breite: 28);
  }

  static void _rad(Canvas c, Offset o, double r, double w) {
    c
      ..drawCircle(o, r, strich(_gelb, r * 0.16))
      ..drawCircle(o, r * 0.84, strich(const Color(0xFFA8752A), r * 0.06));
    for (var i = 0; i < 6; i++) {
      final v = Offset(math.cos(w + i * math.pi / 3), math.sin(w + i * math.pi / 3));
      c.drawLine(o + v * r * 0.16, o + v * r * 0.86, strich(_gelb, r * 0.09));
    }
    c.drawCircle(o, r * 0.18, Paint()..color = _dunkel);
  }

  // ------------------------------------------------------------------ Gewogen wie alles andere

  void _aufDerWaage(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, g = schmal ? 1.04 : 1.34, auf = a.i == _waage ? (a.mal > 0 ? a.seit : -1.0) : 9.0, nimmt = a.i == _schein && a.mal > 0 ? a.seit : -1.0;
    heran(c, m, g, () {
      c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0xFF7C5640));
      for (var x = -60.0; x < b.breit + 60; x += 5) {
        c.drawLine(Offset(x, -b.hoch), Offset(x, 0), strich(const Color(0x40301A10), 0.5));
      }
      verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFF6A5648), Color(0xFF33291F), Color(0xFF17120F)], const [0, 0.35, 1]);
      // Durch das Tor sieht man Schnee und das Seil, an dem die Gondel wartet.
      final tor = Rect.fromLTRB(m - (schmal ? 26 : 45), -40, m - (schmal ? 11 : 21), 0);
      c
        ..drawRect(tor.inflate(1.4), Paint()..color = const Color(0xFF3A2A26))
        ..save()
        ..clipRect(tor);
      verlauf(c, tor, const [Color(0xFF9DB6D6), Color(0xFFEFE2D0)]);
      c
        ..drawPath(huegel(tor.left, tor.right + 4, 9, 3, 8), Paint()..color = const Color(0xFFDDE5F0))
        ..drawRect(Rect.fromLTRB(tor.left, -3, tor.right, 1), Paint()..color = Winter.weiss)
        ..drawLine(Offset(tor.left, -30), Offset(tor.right, -39), strich(_dunkel, 0.5));
      c
        ..save()
        ..translate(tor.center.dx - 1, -34.4)
        ..scale(0.74);
      _gondelHinten(c);
      _gondelVorn(c, l.ankunft_g10_hoechstens);
      c.restore();
      for (var i = 0; i < 14; i++) {
        c.drawCircle(Offset(tor.left + tor.width * ((wuerfel(i) + t * 0.03) % 1), tor.top + tor.height * ((wuerfel(i + 30) + t * (0.1 + 0.06 * wuerfel(i + 9))) % 1)), 0.4, Paint()..color = Colors.white);
      }
      c.restore();
      schein(c, Offset(tor.center.dx, -20), 34, const Color(0xFFE6F0FF), 0.24);
      // Oben hängt eine Lampe, ringsum steht, was sonst mitfährt.
      schein(c, Offset(m + 4, -44), 44, const Color(0xFFFFE0A0), 0.42);
      _kiste(c, Offset(m + (schmal ? 26 : 37), 0.4), 13, 10);
      _kiste(c, Offset(m + (schmal ? 27 : 39), -9.6), 9, 8);
      if (!schmal) {
        _kiste(c, Offset(m + 52, 0.4), 12, 14);
        c.save();
        c.translate(m + 53, -13.6);
        Winter.tanne(c, Offset.zero, 17, schnee: 0, farbe: const Color(0xFF2F6A4A));
        c.restore();
      }
      // Die große Waage: Plattform, Säule, ein Zifferblatt wie eine Bahnhofsuhr.
      final w = auf < 0.42 ? 0.0 : 1 - math.exp(-(auf - 0.42) * 2.6) * math.cos((auf - 0.42) * 8), sinkt = 0.7 * w.clamp(0.0, 1.3), o = Offset(m + 9, -35);
      c
        ..drawRect(Rect.fromLTRB(m + 6.4, -35, m + 11.6, -1), Paint()..color = const Color(0xFF39434C))
        ..drawRect(Rect.fromLTRB(m + 7.4, -35, m + 8.4, -1), Paint()..color = const Color(0xFF5B6873))
        ..drawCircle(o, 12.6, Paint()..color = const Color(0xFFB7864A))
        ..drawCircle(o, 11.2, Paint()..color = const Color(0xFFF7F0DF));
      for (var i = 0; i <= 16; i++) {
        final v = math.pi * (0.75 + 1.5 * i / 16), e = Offset(math.cos(v), math.sin(v));
        c.drawLine(o + e * (i % 4 == 0 ? 8 : 9), o + e * 10.2, strich(_dunkel, i % 4 == 0 ? 0.6 : 0.3));
        if (i % 4 == 0) schreibe(c, '${i * 10}', o + e * 6.1, gross: 2.3, farbe: _dunkel, stil: _titel);
      }
      final v = math.pi * (0.75 + 1.5 * 0.46 * w), e = Offset(math.cos(v), math.sin(v));
      c
        ..drawLine(o - e * 2, o + e * 9, strich(_rot, 0.7))
        ..drawCircle(o, 1.1, Paint()..color = _dunkel);
      schreibe(c, 'kg', o + const Offset(0, 6.4), gross: 2.2, farbe: _dunkel);
      c
        ..drawRect(Rect.fromLTRB(m - 15, -2.6 + sinkt, m + 13, -0.8 + sinkt), Paint()..color = const Color(0xFF5B6873))
        ..drawRect(Rect.fromLTRB(m - 14, -0.8, m + 12, 1.4), Paint()..color = const Color(0xFF39434C));
      for (var i = 0; i < 9; i++) {
        c.drawLine(Offset(m - 14 + i * 3, -2.4 + sinkt), Offset(m - 13 + i * 3, -1.2 + sinkt), strich(const Color(0xFF8B98A2), 0.3));
      }
      // Du steigst hinauf und hältst still.
      final hoch = sanft(auf, 0, 0.42), dx = m - 19 + 16 * hoch, dy = 1.6 - 4 * hoch - 4 * stoss(auf, 0.42) + sinkt * hoch;
      c
        ..save()
        ..translate(dx, dy);
      _du.male(c, weg: 16 * hoch, tempo: auf >= 0 && auf < 0.42 ? 0.9 : 0, licht: 1, zeit: t, nickt: auf > 0.5 && auf < 2 ? -0.16 : 0.02, hand: nimmt >= 0 ? Offset(4 + 5 * sanft(nimmt, 0, 0.25), -13 - 3.4 * sanft(nimmt, 0, 0.25)) : null);
      c.restore();
      // Enzo schreibt mit. Wie bei allem.
      final schreibt = a.i == _schein && nimmt < 0, haelt = a.i == _schein ? sanft(a.her(_schein), 0.8, 1.2) : 0.0;
      Leute.enzo.male(
        c,
        Offset(m + (schmal ? 19 : 22), 1.6),
        zeit: t,
        links: true,
        nickt: 0.18 - 0.2 * haelt,
        beugt: 0.1 * haelt,
        hand: Offset(6 + 4 * haelt + (schreibt && haelt < 0.1 ? 0.5 * math.sin(t * 16) : 0), -15.6 - 2 * haelt),
        andere: const Offset(5, -14.4),
        inDerAnderen: (c) => c
          ..drawRect(const Rect.fromLTRB(-1.6, -3.4, 3, 2.4), Paint()..color = const Color(0xFF8A5A3E))
          ..drawRect(const Rect.fromLTRB(-1.2, -2.8, 2.6, 2), Paint()..color = const Color(0xFFF7F0DF)),
        inDerHand: (c) => haelt > 0.1 && nimmt < 0.2
            ? c.drawRect(const Rect.fromLTRB(-0.4, -4.2, 3.4, 1), Paint()..color = const Color(0xFFF0DDB0))
            : c.drawLine(const Offset(0, 0.6), const Offset(1.6, -2.4), strich(_gelb, 0.5)),
      );
    });
    if (nimmt > 0.15) {
      final w = sanft(nimmt, 0.15, 0.7);
      c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF120E16).withValues(alpha: 0.55 * w));
      _frachtschein(c, Offset.lerp(Offset(m + 8, -18), Offset(m, schmal ? -26 : -29), w)!, (0.14 + 0.86 * w) * (schmal ? 0.98 : 1.1), 0.5 * (1 - w) - 0.035 + 0.01 * math.sin(t * 1.5), nimmt);
    }
  }

  static void _kiste(Canvas c, Offset o, double breit, double hoch) {
    final r = Rect.fromLTWH(o.dx - breit / 2, o.dy - hoch, breit, hoch);
    c
      ..drawRect(r, Paint()..color = const Color(0xFFB98A5C))
      ..drawRect(r.deflate(0.5), strich(const Color(0xFF7A5030), 0.7))
      ..drawLine(r.topLeft + const Offset(1, 1), r.bottomRight - const Offset(1, 1), strich(const Color(0xFF7A5030), 0.6))
      ..drawRect(Rect.fromCenter(center: r.center, width: breit * 0.44, height: hoch * 0.3), Paint()..color = const Color(0xFFF0DDB0));
  }

  /// Der Schein zum Lesen: Inhalt, drei Kästchen, ein Stempel.
  void _frachtschein(Canvas c, Offset o, double g, double winkel, double seit) {
    final inhalt = RegExp('[„“](.+?)[“”]').allMatches(saetze[2]).lastOrNull?.group(1) ?? '';
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g)
      ..drawRect(const Rect.fromLTRB(-23, -15.6, 25.4, 18.6), Paint()..color = const Color(0x4D000000))
      ..drawRect(const Rect.fromLTRB(-24.6, -17, 24.6, 17), Paint()..color = const Color(0xFFF3E3BE))
      ..drawRect(const Rect.fromLTRB(-24.6, -17, 24.6, -9.6), Paint()..color = const Color(0xFF2F4F56));
    for (var i = 0; i < 16; i++) {
      c.drawCircle(Offset(-23.2 + i * 3.1, 17), 0.8, Paint()..color = const Color(0xFF3A2E28));
    }
    schreibe(c, l.ankunft_g10_schein.toUpperCase(), const Offset(-1, -13.2), gross: 4.6, farbe: const Color(0xFFF1E6D2), stil: _titel, breite: 46);
    schreibe(c, inhalt, const Offset(0, -2.6), gross: 5.3, farbe: const Color(0xFF2E3566), stil: _hand, breite: 46);
    c.drawLine(const Offset(-21, 3.6), const Offset(21, 3.6), strich(const Color(0xFF9A8A6A), 0.3));
    for (final (i, text) in [l.ankunft_g10_zerbrechlich, l.ankunft_g10_verderblich, l.ankunft_g10_fragt].indexed) {
      final y = 6.4 + i * 3.3;
      c.drawRect(Rect.fromLTRB(-20.6, y - 1.1, -18.4, y + 1.1), strich(const Color(0xFF5A4C3A), 0.35));
      final gr = schreibe(c, text, const Offset(0, 900), gross: 2.5, farbe: const Color(0xFF3A3028), alpha: 0);
      schreibe(c, text, Offset(-16.8 + gr.width / 2, y), gross: 2.5, farbe: const Color(0xFF3A3028));
      final kreuz = i == 2 ? sanft(seit, 1.5, 1.8) : 0.0;
      if (kreuz > 0) {
        c.drawPath(Path()..moveTo(-21.4, y - 1.4)..lineTo(-21.4 + 3.6 * math.min(1, kreuz * 2), y - 1.4 + 3 * math.min(1, kreuz * 2)), strich(const Color(0xFF2E3566), 0.6));
        if (kreuz > 0.5) c.drawPath(Path()..moveTo(-17.6, y - 1.8)..lineTo(-17.6 - 4 * (kreuz * 2 - 1), y - 1.8 + 3.6 * (kreuz * 2 - 1)), strich(const Color(0xFF2E3566), 0.6));
      }
    }
    final st = sanft(seit, 0.9, 1.05);
    if (st > 0) {
      c
        ..save()
        ..translate(14, 9.8)
        ..rotate(-0.24)
        ..scale(1.6 - 0.6 * st)
        ..drawRRect(RRect.fromLTRBR(-8.4, -3.8, 8.4, 3.8, const Radius.circular(1)), strich(_rot.withValues(alpha: 0.85 * st), 0.7));
      schreibe(c, l.ankunft_g10_rampe, const Offset(0, 0), gross: 2.7, farbe: _rot, stil: _titel, breite: 16, alpha: 0.85 * st);
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Hundertzwölf Sekunden

  /// Bei sechsundfünfzig hängt sie einen Atemzug lang.
  static double _wo(double u) => u < 0.42 ? u / 0.42 * 0.5 : (u < 0.6 ? 0.5 : 0.5 + (u - 0.6) / 0.4 * 0.5);

  void _hinauf(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, s = _wo(u), mitte = sanft(u, 0.38, 0.46) * (1 - sanft(u, 0.56, 0.64)), m = b.breit * (schmal ? 0.46 : 0.5);
    _tag(c, b, 0.25 + 0.6 * s);
    // Die Stadt, von immer weiter oben: Häuser auf einer Ebene, die der Berg hinter sich lässt.
    final horizont = -b.hoch * 0.52 + 8 * s, hoehe = 13 + 74 * Curves.easeInOut.transform(s), fern = 34 + 60 * s;
    c.drawPath(huegel(0, b.breit + 4, 0, 7, 24, 2).shift(Offset(0, horizont + 1)), Paint()..color = const Color(0xFFB9C4DA));
    verlauf(c, Rect.fromLTRB(-1, horizont, b.breit + 1, b.tief + 1), const [Color(0xFFD5DEEC), Color(0xFFC3D0E4), Color(0xFF8FA2C4), Color(0xFF35415F)], const [0, 0.3, 0.62, 1]);
    const f = 62.0;
    Offset flach(double x, double z) => Offset(m - 14 + x * f / (z + fern), horizont + hoehe * f / (z + fern));
    // Der Fluss und die Gleise zum Bahnhof.
    final fluss = Path(), gleis = Path();
    for (var i = 0; i <= 24; i++) {
      final z = 230.0 - i * 10.7, x = 40 + 34 * math.sin(z * 0.022), p = flach(x, z), q = flach(x + 13, z);
      i == 0 ? fluss.moveTo(p.dx, p.dy) : fluss.lineTo(p.dx, p.dy);
      final v = flach(-78 + z * 0.24, z);
      i == 0 ? gleis.moveTo(v.dx, v.dy) : gleis.lineTo(v.dx, v.dy);
      if (i == 24) {
        for (var k = 24; k >= 0; k--) {
          final z2 = 230.0 - k * 10.7, w = flach(40 + 34 * math.sin(z2 * 0.022) + 13, z2);
          fluss.lineTo(w.dx, w.dy);
        }
        fluss.lineTo(q.dx, q.dy);
      }
    }
    c
      ..drawPath(fluss, Paint()..color = const Color(0xFF7D97BE))
      ..drawPath(gleis, strich(const Color(0x805A6684), 0.5));
    for (var r = 13; r >= 0; r--) {
      for (var k = -9; k <= 9; k++) {
        final z = r * 16.0 + 7 * wuerfel(r * 31 + k), x = k * 15.0 + 7 * wuerfel(r * 17 + k * 3), fx = 40 + 34 * math.sin(z * 0.022);
        if (x > fx - 11 && x < fx + 17 || wuerfel(r * 7 + k * 13) < 0.12) continue;
        final o = flach(x, z), g = f / (z + fern), w = 11 * g, h = (6 + 5 * wuerfel(r + k * 5)) * g, dach = 4.6 * g;
        if (o.dx < -w || o.dx > b.breit + w || o.dy - h - dach > b.tief) continue;
        final dunst = 0.5 * r / 13, wand = mische(const [Color(0xFFC49A7C), Color(0xFFA8848E), Color(0xFF8C9AB4), Color(0xFFD0B48C)][(wuerfel(r * 5 + k) * 4).floor()], const Color(0xFFD5DEEC), dunst);
        c
          ..drawRect(Rect.fromLTRB(o.dx - w / 2, o.dy - h, o.dx + w / 2, o.dy), Paint()..color = wand)
          ..drawPath(Path()..moveTo(o.dx - w * 0.56, o.dy - h)..lineTo(o.dx - w * 0.2, o.dy - h - dach)..lineTo(o.dx + w * 0.2, o.dy - h - dach)..lineTo(o.dx + w * 0.56, o.dy - h)..close(), Paint()..color = Colors.white);
        if (w > 1.6) {
          final an = Paint()..color = const Color(0xFFFFD78C);
          for (var i = 0; i < 3; i++) {
            if (wuerfel(r * 3 + k * 11 + i) < 0.35 + 0.5 * s) c.drawRect(Rect.fromLTWH(o.dx - w * 0.36 + i * w * 0.27, o.dy - h * 0.72, w * 0.15, h * 0.34), an);
          }
        }
        if (wuerfel(r * 23 + k) > 0.86) {
          for (var i = 0; i < 3; i++) {
            final q = (t * 0.12 + i / 3 + wuerfel(k)) % 1;
            c.drawCircle(o + Offset((1 + 9 * q) * g, -h - dach - 13 * q * g), (1 + 2.6 * q) * g, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - q)));
          }
        }
      }
    }
    // Der Dom überragt alles.
    final d = flach(-22, 70), dg = f / (70 + fern);
    c
      ..drawRect(Rect.fromLTRB(d.dx - 4 * dg, d.dy - 26 * dg, d.dx + 4 * dg, d.dy), Paint()..color = const Color(0xFF9C8C94))
      ..drawPath(Path()..moveTo(d.dx - 5 * dg, d.dy - 26 * dg)..lineTo(d.dx, d.dy - 46 * dg)..lineTo(d.dx + 5 * dg, d.dy - 26 * dg)..close(), Paint()..color = const Color(0xFFEFF4FA));
    // Tannen am Hang, unter dem Seil.
    const steil = 0.42;
    final lauf = 330 * s;
    for (var i = 0; i < 30; i++) {
      final x = i * 17.0 - 40 - lauf, y = 34 + 9 * wuerfel(i + 5) - (x - m) * steil * 0.9 + 26 * math.sin(s * math.pi);
      if (x < -20 || x > b.breit + 20 || y > b.tief + 34) continue;
      Winter.tanne(c, Offset(x, y), 17 + 8 * wuerfel(i), farbe: const Color(0xFF3C6470));
    }
    // Das Seil. In der Mitte sieht man, wie dünn es ist.
    final pendel = (0.03 + 0.06 * mitte) * math.sin(t * 1.9) + 0.03 * a.tempo, dick = 0.75 - 0.42 * mitte, knick = 1.5 + 2.2 * math.sin(s * math.pi), o = Offset(m, -b.hoch * (schmal ? 0.5 : 0.7) + 4 * (1 - s) - 1.5 * mitte);
    final von = Offset(-20, o.dy + (m + 20) * (steil + 0.012 * knick)), bis = Offset(b.breit + 20, o.dy - (b.breit + 20 - m) * (steil - 0.03 * knick));
    c
      ..drawLine(von + const Offset(0, 3.4), bis + const Offset(0, 1.4), strich(_dunkel.withValues(alpha: 0.35), dick * 0.8))
      ..drawPath(Path()..moveTo(von.dx, von.dy)..lineTo(o.dx, o.dy)..lineTo(bis.dx, bis.dy), strich(_dunkel, dick));
    for (final (stelle, h) in const [(0.24, 96.0), (0.8, 96.0)]) {
      final x = m + (stelle - s) * 330;
      if (x < -14 || x > b.breit + 14) continue;
      final y = x < m ? o.dy + (m - x) * steil : o.dy - (x - m) * steil;
      c
        ..drawPath(Path()..moveTo(x - 6, y + h)..lineTo(x - 1, y)..moveTo(x + 6, y + h)..lineTo(x + 1, y), strich(_stahl, 1.1))
        ..drawLine(Offset(x - 5, y - 0.4), Offset(x + 5, y - 0.4), strich(_stahl, 1.4));
      for (var i = 1; i < 6; i++) {
        final q = i / 6, w = 1 + 5 * q;
        c.drawLine(Offset(x - w, y + h * q), Offset(x + w + 0.8, y + h * (q + 0.1)), strich(_stahl, 0.5));
      }
      c.drawRect(Rect.fromLTRB(x - 5.4, y - 2, x + 5.4, y - 0.8), Paint()..color = Winter.weiss);
    }
    // Die Gondel und du darin.
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(pendel);
    final gr = schmal ? 1.0 : 1.12;
    c.scale(gr);
    _gondelHinten(c);
    c
      ..save()
      ..translate(-1, 37.6);
    // Erst schaut man hinunter. In der Mitte schaut man hinauf.
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.2 * (1 - mitte) * (1 - sanft(s, 0.7, 0.9)) - 0.32 * mitte - 0.12 * sanft(s, 0.7, 0.9), hand: const Offset(8.6, -11.4), andere: mitte > 0.3 ? const Offset(4, -13) : null);
    c.restore();
    _gondelVorn(c, l.ankunft_g10_hoechstens);
    c.restore();
    // Wie lange schon.
    final sek = (112 * s).round(), zo = schmal ? Offset(m - 17, -b.hoch + 14) : Offset(m - 50, -b.hoch * 0.82);
    schreibe(c, '$sek', zo, gross: (schmal ? 11 : 15) + 1.6 * mitte, farbe: Colors.white, stil: _titel);
    schreibe(c, l.ankunft_g10_sekunden, zo + Offset(0, schmal ? 7.6 : 10), gross: 3.2, farbe: Colors.white);
    schnee(c, b, t, flocken: 60, wind: -8 - 10 * a.tempo, tempo: 9 + 6 * a.tempo);
  }

  /// Eine Fracht-Gondel für zwei. Nullpunkt ist die Rolle auf dem Seil, der Boden liegt bei 37,6.
  static void _gondelHinten(Canvas c) {
    c
      ..drawCircle(const Offset(-2.6, 0.2), 1.6, Paint()..color = _dunkel)
      ..drawCircle(const Offset(2.6, -0.9), 1.6, Paint()..color = _dunkel)
      ..drawLine(const Offset(0, 0), const Offset(0, 6), strich(_stahl, 1.4))
      ..drawRect(const Rect.fromLTRB(-11, 8, 11, 38), Paint()..color = const Color(0x331E2838))
      ..drawPath(Path()..moveTo(-13, 9)..quadraticBezierTo(0, 2.6, 13, 9)..close(), Paint()..color = _rot)
      ..drawPath(Path()..moveTo(-13, 7.4)..quadraticBezierTo(0, 0.6, 13, 7.4)..lineTo(12, 7)..quadraticBezierTo(0, 3.4, -12, 7)..close(), Paint()..color = Winter.weiss)
      ..drawLine(const Offset(-10.6, 9), const Offset(-10.6, 38), strich(_stahl, 0.9))
      ..drawLine(const Offset(10.6, 9), const Offset(10.6, 38), strich(_stahl, 0.9));
  }

  static void _gondelVorn(Canvas c, String schild) {
    c
      ..drawRRect(RRect.fromLTRBR(-11.6, 26.6, 11.6, 39, const Radius.circular(1)), Paint()..color = const Color(0xFFE0A93A))
      ..drawRect(const Rect.fromLTRB(-11.6, 26, 11.6, 27.4), Paint()..color = const Color(0xFFA8752A))
      ..drawRect(const Rect.fromLTRB(-11.6, 37.4, 11.6, 39.6), Paint()..color = const Color(0xFFA8752A))
      ..drawRect(const Rect.fromLTRB(3.6, 27.4, 4.1, 37.4), Paint()..color = const Color(0xFFA8752A))
      ..drawRect(const Rect.fromLTRB(5.2, 31, 6.8, 31.7), Paint()..color = _dunkel)
      ..drawRRect(RRect.fromLTRBR(-10.4, 30, 2.4, 34.4, const Radius.circular(0.5)), Paint()..color = const Color(0xFFF7F0DF));
    schreibe(c, schild, const Offset(-4, 32.2), gross: 1.5, farbe: _dunkel, breite: 13);
  }

  // ------------------------------------------------------------------ Kaltes Eisen

  void _angekommen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, her = a.her(_oben), m = b.breit * 0.5, an = Curves.easeOutQuad.transform((her / 1.1).clamp(0.0, 1.0)), rums = her > 1.1 ? math.exp(-(her - 1.1) * 3.4) * math.sin((her - 1.1) * 26) : 0.0, raus = a.mal > 0 ? a.seit : -1.0;
    c
      ..save()
      ..translate(0.5 * rums, 0.9 * rums);
    heran(c, m, schmal ? 1.0 : 1.2, () {
      // Eine Halle aus Beton und Brettern, links offen bis ins Tal.
      c.drawRect(Rect.fromLTRB(-60, -b.hoch - 2, b.breit + 60, 2), Paint()..color = const Color(0xFF56616F));
      for (var y = -8.0; y > -b.hoch - 2; y -= 8) {
        c.drawLine(Offset(-60, y), Offset(b.breit + 60, y), strich(const Color(0x33202834), 0.4));
      }
      final kante = m - (schmal ? 6 : 20);
      c
        ..save()
        ..clipRect(Rect.fromLTRB(-60, -52, kante, b.tief + 2));
      verlauf(c, Rect.fromLTRB(-60, -52, kante, 6), const [Color(0xFF6E83AE), Color(0xFFB9AEC8), Color(0xFFF6C9A0)]);
      c
        ..drawPath(huegel(-60, kante + 4, 6, 5, 14, 1), Paint()..color = const Color(0xFFC7D2E6))
        ..drawRect(Rect.fromLTRB(-60, 0, kante, b.tief + 2), Paint()..color = const Color(0xFF6F7FA0));
      for (var i = 0; i < 40; i++) {
        c.drawRect(Rect.fromLTWH(kante - 62 * wuerfel(i), 2 + 9 * wuerfel(i + 60), 0.8, 0.6), Paint()..color = const Color(0xFFFFD78C));
      }
      for (var i = 0; i < 24; i++) {
        c.drawCircle(Offset(kante - 60 * ((wuerfel(i) + t * 0.05) % 1), -52 + 60 * ((wuerfel(i + 30) + t * 0.12) % 1)), 0.45, Paint()..color = Colors.white);
      }
      c.restore();
      c
        ..drawRect(Rect.fromLTRB(-60, -56, kante + 2, -51), Paint()..color = const Color(0xFF39434F))
        ..drawRect(Rect.fromLTRB(kante - 1, -56, kante + 2, 2), Paint()..color = const Color(0xFF39434F));
      for (var i = 0; i < 22; i++) {
        final x = kante - 1 - i * 2.7, z = 1.6 + 5.4 * wuerfel(i + 3);
        c.drawPath(Path()..moveTo(x - 0.8, -51)..lineTo(x + 0.8, -51)..lineTo(x + 0.4 * rums, -51 + z)..close(), Paint()..color = const Color(0xFFDDEBF6));
      }
      verlauf(c, Rect.fromLTRB(kante, 0, b.breit + 60, b.tief + 1), const [Color(0xFF7C8794), Color(0xFF3A434E), Color(0xFF171B22)], const [0, 0.35, 1]);
      c.drawRect(Rect.fromLTRB(kante, -0.6, b.breit + 60, 0.8), Paint()..color = const Color(0xFFB9C4CE));
      // Das Rad ist größer als du, und es dreht sich weiter, auch wenn die Gondel schon steht.
      final rad = Offset(m + (schmal ? 26 : 34), -27);
      schein(c, rad, 30, const Color(0xFFFFE0A0), 0.2);
      c
        ..drawRect(Rect.fromLTRB(rad.dx - 2.4, rad.dy, rad.dx + 2.4, 0), Paint()..color = _stahl)
        ..drawPath(Path()..moveTo(rad.dx - 9, 0)..lineTo(rad.dx, rad.dy)..lineTo(rad.dx + 9, 0), strich(_stahl, 2));
      _rad(c, rad, schmal ? 13 : 17, 1.2 * her - 0.5 * math.min(her, 4) * 0.5);
      final gx = kante - 13 - 44 * (1 - an), seilY = -44.0;
      c.drawLine(Offset(-60, seilY + 14), Offset(kante, seilY), strich(_dunkel, 0.7));
      c.drawLine(Offset(kante, seilY), Offset(rad.dx, rad.dy - (schmal ? 13 : 17)), strich(_dunkel, 0.7));
      // Schild und Glocke.
      final sx = m + (schmal ? 3 : 7);
      c
        ..drawRRect(RRect.fromLTRBR(sx - 13, -50, sx + 13, -42.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFFF1E6D2))
        ..drawRRect(RRect.fromLTRBR(sx - 12.4, -49.4, sx + 12.4, -43.2, const Radius.circular(0.6)), strich(_rot, 0.5));
      schreibe(c, l.ankunft_g10_hoehe, Offset(sx, -46.3), gross: 4.2, farbe: _rot, stil: _titel, breite: 25);
      c
        ..drawLine(Offset(sx, -42.6), Offset(sx, -38), strich(_dunkel, 0.7))
        ..save()
        ..translate(sx, -38)
        ..rotate(0.1 * rums + 0.03 * math.sin(t * 1.7))
        ..drawPath(Path()..moveTo(-1, 0)..quadraticBezierTo(-3, 1.4, -3, 5)..lineTo(-4, 6.6)..lineTo(4, 6.6)..lineTo(3, 5)..quadraticBezierTo(3, 1.4, 1, 0)..close(), Paint()..color = const Color(0xFFD7AE5C))
        ..drawCircle(const Offset(0, 7.2), 0.9, Paint()..color = _dunkel)
        ..drawLine(const Offset(0, 7.6), const Offset(0.4, 15), strich(const Color(0xFFE6D8B8), 0.5))
        ..restore();
      // Die Gondel stößt an, du steigst aus.
      final o = Offset(gx, seilY + (kante - gx) * 0.24 - 0.4), hin = raus < 0 ? 0.0 : sanft(raus, 0.15, 1.15);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.07 * rums + 0.012 * math.sin(t * 1.8));
      _gondelHinten(c);
      if (hin < 0.45) {
        c
          ..save()
          ..translate(-1 + 20 * hin, 37.6);
        _du.male(c, weg: 20 * hin, tempo: raus >= 0 ? 0.8 : 0, licht: 0.95, zeit: t, nickt: -0.06, hand: raus < 0 ? const Offset(8.6, -11.4) : null, beugt: 0.05 * rums.abs());
        c.restore();
      }
      _gondelVorn(c, l.ankunft_g10_hoechstens);
      c.restore();
      if (hin >= 0.45) {
        final x = Offset.lerp(Offset(gx + 8, o.dy + 37.6), Offset(kante + (schmal ? 9 : 14), 2), (hin - 0.45) / 0.55)!;
        c
          ..save()
          ..translate(x.dx, x.dy - 2.4 * stoss(hin - 0.45, 0.4));
        _du.male(c, weg: 26 * hin, tempo: hin < 1 ? 0.9 : 0, licht: 0.95, zeit: t, nickt: -0.12 * sanft(raus, 1.2, 1.6));
        c.restore();
      }
      final hauch = (t * 0.45) % 1, kopf = hin >= 1 ? kante + (schmal ? 9 : 14) + 4.6 : gx + 4;
      c.drawCircle(Offset(kopf + 4 * hauch, (hin >= 1 ? -20 : -25) - 2.4 * hauch), 0.7 + 1.6 * hauch, Paint()..color = Colors.white.withValues(alpha: 0.4 * (1 - hauch)));
    });
    c.restore();
  }
}
