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

/// Abendfrieden, vierzehn nach zehn: ein Klopfen an der Glastür, quietschende Stiefel, ein Mann, der aussieht, als höre er
/// noch zu, und elf Jahre Warteliste.
class AnkunftKeineGlocke extends Ankunftsbild {
  AnkunftKeineGlocke(super.look);

  static const _wiese = 1, _halm = 2, _liste = 3, _frage = 4;

  @override
  List<String> get atmo => const ['atmo_gartennacht', 'atmo_gartennacht', 'atmo_nachsturm'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, tat: Tat.tippen((l) => l.ankunft_af2_klopfen, Icons.back_hand_outlined, mal: 3, ab: 0.8, pause: 0.5, klang: (_) => Klang.instanz.spiele('klopfen', varianten: 1, laut: 0.6, tonhoehe: 1.16))),
    Augenblick(zeile: 1, nach: 1.2, schnitt: true, tat: Tat.halten((l) => l.ankunft_af2_wiese, Icons.directions_walk_rounded, dauer: 6, ab: 1.6, klang: (n) {
      if (n.isOdd) Klang.instanz.spiele('schritt_nass', varianten: 4, laut: 0.5);
      if (n % 4 == 1) Klang.instanz.spiele('gang_gummi', varianten: 4, laut: 0.5, tonhoehe: 1.1);
      if (n == 9) Klang.instanz.spiele('donner', varianten: 1, laut: 0.5);
    })),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_af2_lauschen, Icons.hearing_rounded, dauer: 5, ab: 1, klang: (n) {
      if (const {1, 5, 10}.contains(n)) Klang.instanz.spiele('tau', varianten: 1, laut: 0.6 - 0.04 * n);
    })),
    Augenblick(zeile: 3, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af2_abreissen, Icons.event_outlined, mal: 5, ab: 0.7, pause: 0.42, klang: (n) => Klang.instanz.spiele('kal_abriss', varianten: 1, laut: 0.6, tonhoehe: 0.9 + 0.04 * n))),
    Augenblick(zeile: 4, nach: 2.6, tat: Tat.tippen((l) => l.ankunft_af2_umdrehen, Icons.u_turn_left_rounded, mal: 1, ab: 1.6, klang: (_) => Klang.instanz.spiele('gang_gummi', varianten: 4, laut: 0.6))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _wiese:
        _maleWiese(c, b, a);
      case _halm:
        _maleHalm(c, b, a);
      case _liste:
        _maleListe(c, b, a);
      case _frage:
        _maleFrage(c, b, a);
      default:
        _maleTuer(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Halm im Korbsessel, wie man ihn von der Seite sieht. Er sitzt still.
  static void _sitzt(Canvas c, Offset o, double t, {double licht = 1}) {
    Garten.korbsessel(c, o);
    Garten.halm.sitze(c, o + const Offset(-0.6, 0), zeit: 0, sitz: 6.4, licht: licht, augenZu: true, nickt: -0.06, hand: const Offset(5.4, -13.4), andere: const Offset(4.6, -13.2));
    // Der Zollstock in der Brusttasche.
    c
      ..drawRRect(RRect.fromLTRBR(o.dx + 0.6, o.dy - 26, o.dx + 1.9, o.dy - 20.6, const Radius.circular(0.3)), Paint()..color = const Color(0xFFF2CE5C))
      ..drawLine(Offset(o.dx + 0.6, o.dy - 24.4), Offset(o.dx + 1.9, o.dy - 24.4), strich(Garten.tinte, 0.2));
    Garten.korbsessel(c, o, davor: true);
  }

  // ------------------------------------------------------------------ Noch nie beim Vornamen

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, gx = m - (weit ? 12 : 6);
    Garten.nacht(c, b, 0, t);
    Garten.lampions(c, gx + 30, b.breit + 14, -38, t);
    if (weit) Garten.lampions(c, -12, gx - 30, -38, t);
    Garten.gewaechshaus(c, gx, t, beschlag: 0.7, drin: (c) {
      for (final (x, h) in const [(-23.0, 24.0), (-3.0, 27.0), (4.0, 22.0), (25.0, 23.0)]) {
        Garten.tomate(c, Offset(x, 1.6), t, hoch: h, fruechte: 5);
      }
      c.saveLayer(null, Paint()..color = const Color(0xB3FFFFFF));
      _sitzt(c, const Offset(-13, 2.4), t, licht: 0.6);
      c.restore();
    });
    // Gisela klopft mit einem Knöchel, dann wartet sie.
    final klopft = n > 0 ? stoss(da, 0.3) : 0.0, ruft = n >= 3 ? sanft(da, 0.35, 0.6) : 0.0, gsx = gx + (weit ? 34 : 27.4);
    Garten.gisela.male(c, Offset(gsx, 4), zeit: t, links: true, licht: 0.86, beugt: 0.06 + 0.05 * klopft, nickt: 0.03, hand: Offset(9 + 1.6 * klopft, -20.6), andere: const Offset(2.6, -13.4));
    if (klopft > 0) {
      final o = Offset(gsx - 10.6, -17);
      for (var i = -1; i <= 1; i++) {
        c.drawLine(o + Offset(-1.4, 1.4 * i), o + Offset(-1.4 - 2.4 * klopft, 2.6 * i), strich(Garten.creme, 0.45));
      }
    }
    if (n > 0) blase(c, Offset(gsx - 2, -27), n >= 3 ? zitat(0) : '…', n >= 3 ? ruft : 0.8 * stoss(da, 0.9), gross: 4.6, links: true);
    // Weiter weg sitzt du auf deinem Klappstuhl, neben dem Messgerät. Dein Hut hängt darauf.
    if (weit) {
      final x = gsx + 36.0;
      c
        ..drawLine(Offset(x - 5, -5.4), Offset(x + 3, 2.4), strich(const Color(0xFFB98A54), 0.9))
        ..drawLine(Offset(x + 3, -5.4), Offset(x - 5, 2.4), strich(const Color(0xFFC79A62), 0.9))
        ..drawRect(Rect.fromLTRB(x - 6, -6.2, x + 4.4, -4.8), Paint()..color = const Color(0xFFE2553C));
      c
        ..save()
        ..translate(x + 1, 2.4)
        ..scale(-1, 1);
      _du.sitze(c, licht: 0.7, zeit: t, sitz: 7.6, nickt: ruft > 0 ? -0.1 : 0.1);
      c.restore();
    }
    Garten.regen(c, b, t, wie: 0.12 * ruft);
    c.restore();
  }

  // ------------------------------------------------------------------ Die ersten Tropfen, und Stiefel, die quietschen

  static const _strecke = 92.0;

  /// Das Messgerät der Ruheprobe: ein Kasten auf drei Beinen, der Papierstreifen hängt heraus.
  static void _messgeraet(Canvas c, Offset o, double t, {bool hut = false}) {
    c
      ..drawLine(o + const Offset(0, -10), o + const Offset(-4, 0.6), strich(const Color(0xFF8A7A66), 0.8))
      ..drawLine(o + const Offset(0, -10), o + const Offset(4, 0.6), strich(const Color(0xFF8A7A66), 0.8))
      ..drawLine(o + const Offset(0, -10), o + const Offset(0.4, 1.4), strich(const Color(0xFF6A5C4C), 0.8))
      ..drawRRect(RRect.fromLTRBR(o.dx - 5.4, o.dy - 18, o.dx + 5.4, o.dy - 9.6, const Radius.circular(1)), Paint()..color = const Color(0xFF4F7F86))
      ..drawRRect(RRect.fromLTRBR(o.dx - 4.2, o.dy - 16.8, o.dx + 1.2, o.dy - 12, const Radius.circular(0.6)), Paint()..color = const Color(0xFFFFF3C4))
      ..drawLine(o + const Offset(-1.5, -12.2), o + Offset(-1.5 + 1.6 * math.sin(t * 2), -16), strich(Garten.rot, 0.35))
      ..drawCircle(o + const Offset(3.4, -15), 0.9, Paint()..color = const Color(0xFFD7AE5C))
      ..drawPath(Path()..moveTo(o.dx - 3, o.dy - 11)..quadraticBezierTo(o.dx - 7, o.dy - 6, o.dx - 4, o.dy - 2)..lineTo(o.dx - 2.4, o.dy - 2)..quadraticBezierTo(o.dx - 5, o.dy - 6, o.dx - 1.4, o.dy - 11)..close(), Paint()..color = Garten.papier);
    if (hut) {
      c
        ..save()
        ..translate(o.dx, o.dy - 17.4)
        ..scale(1.1);
      Garten.strohhut(c);
      c.restore();
    }
  }

  void _maleWiese(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), t = a.zeit, p = a.anteil(_wiese), weg = _strecke * p, x0 = b.breit * (weit ? 0.34 : 0.36), her = a.her(_wiese), hut = sanft(her, 0.5, 0.95);
    final blitz = p > 0.36 && p < 0.52 ? math.max(stoss((p - 0.36) * 14, 0.7), 0.6 * stoss((p - 0.44) * 14, 0.9)) : 0.0;
    Garten.nacht(c, b, weg, t, blitz: blitz, nass: sanft(p, 0.1, 0.7));
    Garten.lampions(c, -20 - (weg % 65), b.breit + 70 - (weg % 65), -40, t, wind: 0.6 + p);
    // Das Glashaus kommt näher.
    final gx = x0 + _strecke + (weit ? 34 : 30) - weg;
    if (gx < b.breit + 34) {
      Garten.gewaechshaus(c, gx, t, beschlag: 0.75, drin: (c) {
        for (final (x, h) in const [(-23.0, 24.0), (-3.0, 27.0), (4.0, 22.0), (25.0, 23.0)]) {
          Garten.tomate(c, Offset(x, 1.6), t, hoch: h, fruechte: 5);
        }
      });
    }
    // Eine Festbank mit einem vergessenen Glas.
    final bx = x0 + 46 - weg;
    c
      ..drawRect(Rect.fromLTRB(bx - 14, -8.4, bx + 14, -7), Paint()..color = const Color(0xFFB98A54))
      ..drawLine(Offset(bx - 10, -7), Offset(bx - 12, 2), strich(const Color(0xFF7A5638), 1))
      ..drawLine(Offset(bx + 10, -7), Offset(bx + 12, 2), strich(const Color(0xFF7A5638), 1))
      ..drawRRect(RRect.fromLTRBR(bx + 2, -12.6, bx + 5.4, -8.4, const Radius.circular(0.6)), Paint()..color = const Color(0x99D9F0F5))
      ..drawRect(Rect.fromLTRB(bx + 2.3, -10.6, bx + 5.1, -8.7), Paint()..color = const Color(0xCCE85D75));
    final mx = x0 + 8.4 - weg;
    if (mx > -14) _messgeraet(c, Offset(mx, 3), t, hut: hut < 0.5);
    c
      ..save()
      ..translate(x0, 4.6);
    _du.male(
      c,
      weg: weg,
      tempo: a.tempo,
      licht: 0.86,
      zeit: t,
      nickt: her < 1.4 ? -0.08 : 0.08,
      beugt: 0.05 * a.tempo,
      hand: her < 1.4 ? Offset.lerp(const Offset(3, -12), Offset(5 - 3 * hut, -20 - 5 * hut), sanft(her, 0.15, 0.5)) : (a.tempo < 0.3 && p < 0.05 ? null : null),
      hutDafuer: hut > 0.5 ? Garten.strohhut : (_) {},
    );
    c.restore();
    // Bei jedem Schritt ein Wort aus Gummi.
    if (a.tempo > 0.4) {
      final k = (weg / Fussgaenger.schritt * 2).floor(), z = (weg / Fussgaenger.schritt * 2) % 1;
      schreibe(c, l.ankunft_af2_quietsch, Offset(x0 - 6 - 3 * z + (k.isEven ? 1 : -2), 1.4 - 5 * z), gross: 3 + 0.8 * (k % 3), farbe: const Color(0xFFD9F5C0), alpha: 1 - z, winkel: k.isEven ? -0.12 : 0.1, stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1));
    }
    Garten.regen(c, b, t, wie: 0.1 + 0.6 * p);
    c.restore();
  }

  // ------------------------------------------------------------------ Als höre er noch zu

  void _maleHalm(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_halm), b = Villa.naeher(c, b0, (weit ? 1.14 : 0.98) * (1 + 0.16 * p)), m = b.breit / 2, t = a.zeit;
    // Drinnen: warmes Licht, Glas dahinter, alles voller Tomaten.
    verlauf(c, Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, 1), const [Color(0xFF3E5A58), Color(0xFF9AA66C), Color(0xFFE9CE86)], const [0, 0.5, 1]);
    for (var i = -1; i < b.breit / 18 + 1; i++) {
      final x = m % 18 + i * 18;
      c.drawLine(Offset(x, -b.hoch - 2), Offset(x, 1), strich(const Color(0xFFCFE0D2), 0.8));
      for (var k = 0; k < 3; k++) {
        final y = -b.hoch + ((t * 3 * (1 - 0.8 * p) + 50 * wuerfel(i * 3 + k + 20)) % 50), px = x + 3 + 12 * wuerfel(i + k * 7 + 5);
        c.drawLine(Offset(px, y - 3), Offset(px, y), strich(const Color(0x66FFFFFF), 0.4));
      }
    }
    c
      ..drawLine(Offset(-4, -30), Offset(b.breit + 4, -30), strich(const Color(0xFFCFE0D2), 0.8))
      ..drawRect(Rect.fromLTRB(-4, -5, b.breit + 4, 1), Paint()..color = const Color(0xFF9A6A58));
    verlauf(c, Rect.fromLTRB(-4, 0, b.breit + 4, b.tief + 2), const [Color(0xFFA57A52), Color(0xFF5E4030), Color(0xFF1B1210)], const [0, 0.4, 1]);
    schein(c, Offset(m, -36), 60, Garten.warm, 0.5);
    // Die Tomaten beugen sich ein wenig zu ihm hin.
    final d = weit ? 15.0 : 13.0;
    for (var i = weit ? -5 : -2; i <= (weit ? 5 : 2); i++) {
      if (i == 0) continue;
      Garten.tomate(c, Offset(m + i * d, 1.6 + (i.isEven ? 0.8 : 0)), t * (1 - 0.7 * p), hoch: 25 + 6 * wuerfel(i + 9), neigt: -i.sign * 0.8 * p, topf: true, fruechte: 5);
    }
    // Neben ihm steht nichts. Nur ein heller Fleck auf den Dielen.
    c.drawOval(Rect.fromCenter(center: Offset(m + 13, 5.4), width: 8, height: 2), Paint()..color = const Color(0x55FFE9B8));
    _sitzt(c, Offset(m - 1, 4.4), t);
    // Was man hören könnte: erst viel, dann wenig, dann nichts.
    for (var i = 0; i < 4; i++) {
      final an = 1 - sanft(p, 0.18 * i, 0.18 * i + 0.3), z = (t * 0.7 + i * 0.25) % 1, o = Offset(m + 4 + 16 * z + 8 * (1 - z), -28 - 2 * math.sin(i * 2.0));
      if (an < 0.02) continue;
      c.drawArc(Rect.fromCenter(center: o, width: 5 + 9 * (1 - z), height: 9 + 12 * (1 - z)), math.pi - 0.7, 1.4, false, strich(Garten.creme.withValues(alpha: 0.8 * an * math.sin(z * math.pi)), 0.6));
    }
    if (weit) {
      c
        ..save()
        ..translate(m + 40, 6);
      c.scale(-1, 1);
      _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.06 + 0.12 * p, hand: Offset.lerp(const Offset(1.6, -10.2), const Offset(3.4, -13), p), hutDafuer: p > 0.6 ? (_) {} : Garten.strohhut, inDerHand: p > 0.6 ? (c) {
        c
          ..save()
          ..translate(1, 1.6)
          ..rotate(0.4);
        Garten.strohhut(c);
        c.restore();
      } : null);
      Garten.stiefel(c);
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Elf Jahre, und der erste freie Samstag

  void _maleListe(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, oy = weit ? -27.0 : -34.0, g = weit ? 0.96 : 1.0;
    Garten.nacht(c, b, 40, t, nass: 1, lichter: false);
    schein(c, Offset(m, oy), 62, Garten.warm, 0.34);
    c
      ..save()
      ..translate(m, oy)
      ..scale(g)
      ..rotate(-0.02);
    // Der Kalender: elf Blätter Warteliste, das letzte ist heute.
    c
      ..drawRRect(RRect.fromLTRBR(-17, -21, 17, 21, const Radius.circular(1.4)), Paint()..color = const Color(0xFF7A4B2C))
      ..drawRRect(RRect.fromLTRBR(-15, -18, 15, 19.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFFE9DEC2))
      ..drawRect(const Rect.fromLTRB(-15, -18, 15, -12), Paint()..color = Garten.laub);
    void blatt(int k, {double alpha = 1}) {
      // [k] 0 bis 4 sind Jahre, 5 ist der Samstag im August.
      final heute = k >= 5;
      c
        ..drawRRect(RRect.fromLTRBR(-14.4, -17.4, 14.4, 18.6, const Radius.circular(0.7)), Paint()..color = Garten.papier.withValues(alpha: alpha))
        ..drawRect(const Rect.fromLTRB(-14.4, -17.4, 14.4, -11.4), Paint()..color = (heute ? const Color(0xFFF2A03A) : Garten.laub).withValues(alpha: alpha));
      if (heute) {
        final sonne = 1 + 0.04 * math.sin(t * 2);
        c.drawCircle(const Offset(0, -1), 5 * sonne, Paint()..color = const Color(0xFFFFC22E));
        for (var i = 0; i < 10; i++) {
          final w = i * math.pi / 5 + t * 0.2;
          c.drawLine(Offset(math.cos(w) * 6.6, -1 + math.sin(w) * 6.6), Offset(math.cos(w) * 8.8, -1 + math.sin(w) * 8.8), strich(const Color(0xFFFFC22E), 0.9));
        }
        schreibe(c, '13', const Offset(0, 13), gross: 6, farbe: Garten.laub, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
      } else {
        schreibe(c, l.ankunft_af2_warte, const Offset(0, -14.3), gross: 3.2, farbe: Garten.papier, alpha: alpha, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1), breite: 60);
        schreibe(c, '${const [1, 3, 6, 9, 11][k]}', const Offset(0, 1), gross: 17, farbe: Garten.tinte, alpha: alpha, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
        for (var i = 0; i < 11; i++) {
          c.drawCircle(Offset(-10 + 2.0 * i, 14), 0.6, Paint()..color = (i < const [1, 3, 6, 9, 11][k] ? Garten.rot : const Color(0xFFCFC2A4)).withValues(alpha: alpha));
        }
      }
    }

    blatt(n);
    if (n > 0 && da < 0.7) {
      final z = da / 0.7;
      c
        ..save()
        ..translate(20 * z, -6 * z + 60 * z * z)
        ..rotate(1.1 * z);
      blatt(n - 1, alpha: 1 - 0.7 * z);
      c.restore();
    }
    // Auf den Samstag fällt der erste Tropfen, und der zweite.
    if (n >= 5) {
      for (final (i, o) in const [Offset(5, 4), Offset(-7, -6), Offset(1, 15)].indexed) {
        final w = sanft(da, 0.7 + 0.5 * i, 0.95 + 0.5 * i);
        if (w > 0) c.drawOval(Rect.fromCenter(center: o, width: 6 * w, height: 5 * w), Paint()..color = const Color(0x665A86B8));
      }
    }
    c.restore();
    Garten.regen(c, b, t, wie: n >= 5 ? 0.7 : 0.25, ringe: false);
    c.restore();
  }

  // ------------------------------------------------------------------ Dürfen wir jetzt reden?

  void _maleFrage(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, f = n > 0 ? a.seit : -1.0, dx = m + (weit ? 34 : 17), dreht = n > 0;
    Garten.nacht(c, b, 60, t, nass: 1);
    Garten.lampions(c, -14, b.breit + 14, -40, t, wind: 0.9, an: 0.8);
    schein(c, Offset(b.breit + 8, -14), 46, Garten.warm, 0.5);
    // Acht Leute im Regen, dicht zusammen. Keiner hat etwas gesagt, sagen ihre Gesichter.
    final leute = weit ? Garten.alle : Garten.alle.take(5).toList(), d = weit ? 9.4 : 7.4, l0 = weit ? dx - 28 - 7 * d : dx - 16 - 4 * d;
    for (final (i, wer) in leute.indexed) {
      final hinten = i.isOdd, x = l0 + d * i, luegt = f > 0.2 ? 0.1 * math.sin(t * 1.4 + i) : 0.0;
      if (!hinten) continue;
      wer.male(c, Offset(x, 1.6), zeit: t + i, licht: 0.66, nickt: 0.05 + luegt, hand: const Offset(3, -11.4), andere: const Offset(2.4, -11.6));
    }
    for (final (i, wer) in leute.indexed) {
      if (i.isOdd) continue;
      wer.male(c, Offset(l0 + d * i, 4.4), zeit: t + i, licht: 0.78, nickt: 0.05 + (f > 0.2 ? 0.08 * math.sin(t * 1.2 + i) : 0), hand: i == 0 ? const Offset(3, -22) : const Offset(3, -11.4), andere: const Offset(2.4, -11.6));
    }
    // Ein Tischtuch als Dach über den ersten dreien.
    final von = l0 - 8, bis = l0 + (weit ? 4 : 2.6) * d + 4;
    c.drawPath(Path()..moveTo(von, -25)..quadraticBezierTo((von + bis) / 2, -36 + math.sin(t), bis, -28)..lineTo(bis + 1.4, -24.6)..quadraticBezierTo((von + bis) / 2, -32 + math.sin(t), von - 1, -21.4)..close(), Paint()..color = Garten.creme);
    for (var i = 1; i < 7; i++) {
      final w = i / 7, x = von + (bis - von) * w, y = -25 - 3 * w - 16 * w * (1 - w) + 1;
      c.drawLine(Offset(x, y - 0.6), Offset(x + 0.6, y + 3), strich(Garten.rot, 1));
    }
    blase(c, Offset(l0 + (weit ? 5 : 3) * d + 2, -27.4), weit ? zitat(4) : zweizeilig(zitat(4)), sanft(a.her(_frage), 0.5, 0.8), gross: weit ? 3.6 : 3.2);
    c
      ..save()
      ..translate(dx, 5.4)
      ..scale(dreht ? -1 : 1, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: dreht ? -0.05 : 0.14, hand: dreht ? Offset.lerp(const Offset(2, -11), const Offset(6.4, -14.6), sanft(f, 0.3, 0.7)) : null, hutDafuer: Garten.strohhut);
    Garten.stiefel(c, licht: 0.95);
    c.restore();
    if (dreht) Burg.gedanke(c, Offset(dx + (weit ? 16 : 3), weit ? -37 : -50), 15, 10, Offset(dx - 1, -28), sanft(f, 0.7, 1.1));
    if (f > 1) schreibe(c, '8 ×', Offset(dx + (weit ? 16 : 3), weit ? -37 : -50), gross: 5, farbe: Garten.tinte, alpha: sanft(f, 1, 1.3));
    Garten.regen(c, b, t, wie: 0.8);
    c.restore();
  }
}
