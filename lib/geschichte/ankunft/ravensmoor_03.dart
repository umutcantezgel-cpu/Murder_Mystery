import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, ein Uhr nachts: Unter einer Tür kommt Licht heraus und ein Lied, und die Standuhr hilft beim Schweigen.
class AnkunftEinLied extends Ankunftsbild {
  AnkunftEinLied(super.look);

  static const _folgen = 0, _uhr = 1, _ton = 2, _nie = 3;

  @override
  List<String> get atmo => const ['atmo_keller', 'atmo_keller', 'atmo_keller', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.2, schnitt: true, tat: Tat.halten((l) => l.ankunft_ra3_folgen, Icons.music_note_rounded, dauer: 5, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.4);
    })),
    Augenblick(
      zeile: 1,
      nach: 1.8,
      schnitt: true,
      tat: Tat.treffen((l) => l.ankunft_ra3_atem, Icons.self_improvement_rounded, mal: 3, takt: 1.5, klang: (n) {
        Klang.instanz.spiele('ticken', varianten: 2, laut: 0.8);
        // Beim ersten Schlag hältst du die Luft an, beim dritten darf sie wieder heraus.
        if (n == 1) Klang.instanz.einmal('szene_lufthalten', laut: 0.9);
        if (n == 3) Klang.instanz.einmal('szene_luftraus', laut: 0.9, nach: const Duration(milliseconds: 250));
      }),
    ),
    Augenblick(zeile: 2, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_ra3_lauschen, Icons.hearing_rounded, dauer: 5)),
    const Augenblick(zeile: 3, nach: 2),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _folgen:
        _maleHalle(c, b, a);
      case _uhr:
        _maleUhr(c, b, a);
      case _ton:
        _maleTon(c, b, a);
      default:
        _maleNie(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Töne schweben von der Tür in [o] weg durch die Halle.
  static void _toene(Canvas c, Offset o, double t, double wie, {double weit = 46}) {
    for (var i = 0; i < 8; i++) {
      final h = (t * 0.13 + i / 8) % 1, x = o.dx - h * weit + 3 * math.sin(t + i), y = o.dy - 14 - 22 * math.sin(h * 1.9) + 2.4 * math.sin(t * 1.4 + i * 2);
      Villa.note(c, Offset(x, y), wie * math.sin(h * math.pi) * 0.9, winkel: 0.24 * math.sin(t * 1.1 + i), g: 0.8 + 0.4 * wuerfel(i), paar: i % 3 == 0);
    }
  }

  void _maleHalle(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, geht = a.anteil(_folgen), x = m - 24 + 22 * geht;
    Villa.raum(c, b, m);
    Villa.teppichlaeufer(c, m - 26, m + 34, const Color(0xFF8A2F3A));
    Villa.standuhr(c, Offset(m - 2, 0), 1.02, pendel: math.sin(t * 2.1));
    Villa.treppe(c, m - 20, 16, links: true);
    Villa.ahne(c, Offset(m - 16, -40), 1, g: 1.1);
    Villa.ahne(c, Offset(m + 42, -36), 0, g: 1.2);
    Villa.tuer(c, Offset(m + 21, 0), schein: 0.85 + 0.1 * math.sin(t * 6), breit: 17);
    Villa.gelaender(c, m - 20, 16, links: true);
    c
      ..save()
      ..translate(x, 1.6);
    _du.male(c, weg: 22 * geht, tempo: a.tempo * 0.7, licht: 0.45 + 0.35 * geht, zeit: t, beugt: 0.06);
    c.restore();
    Villa.dunkel(c, b, Offset(m + 20, -8), 74, 0.84);
    _toene(c, Offset(m + 17, 0), t, sanft(a.her(_folgen), 0.4, 2));
  }

  void _maleUhr(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, still = sanft(a.fertigHer(_uhr), 0, 1.4), getroffen = stoss(a.seit, 0.7), daneben = a.danebenSeit < 1.2 ? 1 - a.danebenSeit / 1.2 : 0.0;
    Villa.raum(c, b, m);
    final offen = a.fertigHer(_uhr) < 0;
    heran(c, m, b.breit > 100 ? 1.12 : 1, () {
      Villa.standuhr(c, Offset(m + 11, 0), 1.03, pendel: offen ? a.pendel : a.pendel * math.cos(a.fertigHer(_uhr) * 2.1) * (1 - still));
      // Ein Tick, den nur ihr beide hört.
      for (final s in const [-1.0, 1.0]) {
        for (var i = 0; i < 3; i++) {
          final o = Offset(m + 11 + s * (8.4 + 2 * getroffen), -44.0 + i * 4);
          c.drawLine(o, o + Offset(s * 2, (i - 1) * 1.0), strich(Villa.papier.withValues(alpha: getroffen * 0.8), 0.45));
        }
      }
      c
        ..save()
        ..translate(m - 9, 1.2);
      final halb = a.anteil(_uhr);
      _du.male(c, weg: 0, tempo: 0, licht: 0.8, zeit: offen ? t : 0, nickt: 0.05, hand: Offset(3.4 + 0.6 * halb, -13 - 7.4 * halb), beugt: -0.03 * halb, amKopf: (c) {
        // Dicke Backen: Da ist die ganze Luft drin.
        if (halb > 0.05) {
          c
            ..drawCircle(const Offset(2.4, 1), 1.3 * halb + 0.12 * math.sin(t * 9), Paint()..color = mische(Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), const Color(0xFFE05A4A), 0.34 * halb))
            ..drawLine(const Offset(1.6, -1.3), Offset(2.9, -1.9 - 0.5 * halb), strich(const Color(0xFF3A2A22), 0.35));
        }
      });
      c.restore();
      // Daneben: Der Atem ist zu hören.
      if (daneben > 0) {
        for (var i = 0; i < 3; i++) {
          schein(c, Offset(m - 3 + i * 3.4 + 4 * (1 - daneben), -23.5 - i), 2.2 + i, const Color(0xFFE9E4EC), 0.6 * daneben);
        }
      }
    });
    Villa.dunkel(c, b, Offset(m + 2, -20), 66, 0.8);
    _toene(c, Offset(b.breit + 6, 0), t, 0.55 * (1 - still), weit: b.breit * 0.5);
  }

  void _maleTon(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, haelt = a.anteil(_ton), aus = a.fertigHer(_ton), bumm = aus >= 0 && aus < 0.5 ? (1 - aus / 0.5) * math.sin(aus * 60) * 0.7 : 0.0;
    c
      ..save()
      ..translate(bumm, bumm * 0.6);
    Villa.raum(c, b, m);
    Villa.standuhr(c, Offset(m - 46, 0), 1.05, pendel: math.sin(t * 2.1));
    c
      ..save()
      ..translate(m - 15, -44)
      ..rotate(0.16 * sanft(aus, 0, 0.3) * (1 + 0.3 * math.sin(math.max(0, aus) * 9) * math.exp(-math.max(0, aus) * 2)));
    Villa.ahne(c, const Offset(0, 8), 0, g: 1.15);
    c.restore();
    final an = aus < 0 ? 1.0 : 0.6;
    Villa.tuer(c, Offset(m + 13, 0), schein: an, breit: 18);
    schein(c, Offset(m + 20.6, -17), 3.4, Villa.licht, 0.6 * an);
    c
      ..save()
      ..translate(m - 1.4 + 2 * haelt, 1.6);
    _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, beugt: 0.16 + 0.06 * haelt, hand: const Offset(5.6, -19.6), andere: const Offset(-1, -11), augenZu: haelt > 0.3 && aus < 0);
    c.restore();
    Villa.dunkel(c, b, Offset(m + 13, -10), 64, 0.82);
    // Der hohe Ton: ein Faden Licht, der immer dünner und immer höher wird.
    if (aus < 0.12) {
      final p = Path(), hoch = 12 + 26 * haelt;
      for (var i = 0; i <= 60; i++) {
        final u = i / 60, x = m + 20.6 + u * (b.breit - m), y = -17 - hoch * math.sin(u * 1.6) + (1.8 - 1.4 * haelt) * math.sin(i * (0.5 + 1.1 * haelt) - t * 14);
        i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      final q = Path();
      for (var i = 0; i <= 60; i++) {
        final u = i / 60, x = m + 20.6 - u * (m + 24), y = -17 - hoch * math.sin(u * 1.6) + (1.8 - 1.4 * haelt) * math.sin(i * (0.5 + 1.1 * haelt) - t * 14);
        i == 0 ? q.moveTo(x, y) : q.lineTo(x, y);
      }
      for (final w in [p, q]) {
        c
          ..drawPath(w, strich(const Color(0x40FFE6A8), 2.4 - 1.4 * haelt))
          ..drawPath(w, strich(const Color(0xFFFFE6A8), 0.7 - 0.35 * haelt));
      }
    }
    c.restore();
  }

  /// Fünf Stunden früher, am Esstisch. Wer es gesagt hat, sitzt außerhalb des Bilds.
  void _maleNie(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, da = a.her(_nie), zurueck = sanft(da, 0.3, 2.6);
    Villa.raum(c, b, m, hell: 0.35, ton: const Color(0xFF7A2E3A));
    Villa.standuhr(c, Offset(m - 20, 0), 13 - 5 * zurueck, pendel: math.sin(t * 2.6), hell: 0.4);
    Villa.ahne(c, Offset(m + 40, -38), 2, hell: 0.35, g: 1.2);
    c
      ..save()
      ..translate(m - 4, -1);
    _du.sitze(c, licht: 0.95, zeit: t, sitz: 6.4, hand: const Offset(5.4, -14.6), nickt: -0.04 - 0.05 * sanft(da, 2.6, 3.4));
    c.restore();
    // Der gedeckte Tisch mit einem Leuchter.
    c
      ..drawRect(Rect.fromLTRB(m - 1, -12.4, b.breit + 2, -9.8), Paint()..color = const Color(0xFFE9DDC4))
      ..drawRect(Rect.fromLTRB(m, -9.8, b.breit + 2, 4), Paint()..color = const Color(0xFFBDAF96));
    for (var x = m + 5; x < b.breit; x += 7.5) {
      c.drawLine(Offset(x, -9), Offset(x + 0.6, 4), strich(const Color(0x33201018), 0.5));
    }
    Villa.leuchter(c, Offset(m + 19, -12.4), t, hell: 0.6);
    for (final x in [m + 6.5, m + 31]) {
      c
        ..drawOval(Rect.fromLTRB(x - 3.6, -13.4, x + 3.6, -12), Paint()..color = const Color(0xFFFBF6E8))
        ..drawOval(Rect.fromLTRB(x - 2.2, -13.1, x + 2.2, -12.4), Paint()..color = const Color(0xFFD9CDB2));
    }
    Villa.dunkel(c, b, Offset(m + 12, -18), 74, 0.62);
    final teile = saetze[3].split(': ');
    blase(c, Offset(math.min(b.breit - 3, m + 58), -24), teile.length > 1 ? teile.last : '', sanft(da, 2.8, 3.2), links: true, gross: 3.2);
  }
}
