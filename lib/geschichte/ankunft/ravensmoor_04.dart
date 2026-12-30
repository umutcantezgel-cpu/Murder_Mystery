import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, in der Bibliothek: Eine Diele knarrt, eine Kerze geht aus, und Doktor Marsh hat es nicht eilig. Überhaupt nicht.
class AnkunftDieDiele extends Ankunftsbild {
  AnkunftDieDiele(super.look);

  static const _diele = 0, _tuer = 1, _platz = 2, _beruf = 3, _riecht = 4;

  @override
  List<String> get atmo => const ['atmo_keller', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_ra4_schleichen, Icons.do_not_step_rounded, dauer: 4.4, klang: (n) {
      if (n == 17) {
        Klang.instanz.spiele('diele', varianten: 2, laut: 1);
        Klang.instanz.einmal('szene_kerzeweg', laut: 0.9, nach: const Duration(milliseconds: 180));
      } else if (n % 4 == 1 && n < 17) {
        Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.3);
      }
    })),
    Augenblick(zeile: 1, nach: 1.6, klang: () => Klang.instanz.einmal('szene_chemiekasten', laut: 0.7), tat: Tat.ziehen((l) => l.ankunft_ra4_tuer, Icons.door_front_door_outlined, dauer: 1.8, klang: (n) {
      if (n == 1) Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.6);
    })),
    Augenblick(zeile: 2, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_ra4_platz, Icons.swipe_right_alt_rounded, mal: 1, ab: 1.4, klang: (_) => Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.5))),
    const Augenblick(zeile: 3, nach: 2.4, schnitt: true),
    Augenblick(zeile: 4, nach: 2, tat: Tat.tippen((l) => l.ankunft_ra4_schnuppern, Icons.air_rounded, mal: 3, pause: 0.8, klang: (_) => Klang.instanz.spiele('eigen_schnief', varianten: 2, laut: 0.7))),
  ];

  static const _braun = Color(0xFF7A5A3A);

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _diele:
        _maleDiele(c, b, a);
      case _tuer || _platz:
        _maleBibliothek(c, b, a);
      case _beruf:
        _maleBeruf(c, b, a);
      default:
        _maleRiecht(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Der Flur

  void _maleDiele(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, geht = a.anteil(_diele), knarrt = sanft(geht, 0.84, 0.88), x = m - 27 + 24 * math.min(geht, 0.86) / 0.86, aus = a.fertigHer(_diele);
    Villa.raum(c, b, m);
    Villa.standuhr(c, Offset(m - 33, 0), 1.12, pendel: math.sin(t * 2.1));
    Villa.ahne(c, Offset(m - 12, -37), 2, g: 1.2);
    Villa.ahne(c, Offset(m + 45, -37), 0, g: 1.2);
    // Die Bibliothek steht einen Spalt offen, drin brennt eine Kerze. Noch.
    final an = 1 - knarrt;
    Villa.tuer(c, Offset(m + 21, 0), auf: 0.55, breit: 19, schein: 0.7 * an, drin: (c, r) {
      c.drawRect(r, Paint()..color = mische(const Color(0xFF14101A), const Color(0xFF6A4A2C), an * (0.92 + 0.08 * math.sin(t * 13))));
      Villa.regal(c, r.left + 4, r.right + 6, 4, hell: 0.4 * an);
      Haus.tisch(c, r.left + 6, r.right + 14, farbe: Villa.eiche(0.4 * an));
      Villa.kerze(c, Offset(r.right - 4, -11.4), t, an: an, rauch: knarrt < 0.5 ? -1 : math.max(0, aus) + 0.3);
    });
    schein(c, Offset(m + 24, -20), 26, Villa.licht, 0.34 * an);
    // Unter dem Fuß stöhnt das Holz.
    if (knarrt > 0) {
      final weg = aus < 0 ? 0.0 : sanft(aus, 0.8, 1.8);
      for (final s in const [-1.0, 1.0]) {
        for (var i = 0; i < 3; i++) {
          final r = 3.4 + 2.2 * i, w = (s < 0 ? math.pi : 0) - 0.5;
          c.drawArc(Rect.fromCircle(center: Offset(x + 2, 1.4), radius: r * (0.6 + 0.4 * knarrt)), w, 1, false, strich(Villa.papier.withValues(alpha: (0.9 - 0.22 * i) * knarrt * (1 - weg)), 0.6));
        }
      }
    }
    // Erwischt: ein Bein in der Luft, die Arme auch.
    final wackelt = knarrt * math.sin(t * 5) * (aus < 0 ? 1 : math.exp(-aus));
    c
      ..save()
      ..translate(x, 1.6)
      ..rotate(0.03 * wackelt);
    _du.male(c, weg: x - m, tempo: math.max(a.tempo * 0.75 * (1 - knarrt), 0.5 * knarrt), licht: 0.4 + 0.35 * geht * an, zeit: t, beugt: 0.13 * (1 - knarrt) - 0.04 * knarrt, hand: Offset(5.4 + knarrt, -15.6 - 2.4 * knarrt + wackelt), andere: Offset(-3.4 - 2.6 * knarrt, -15 - 2 * knarrt - wackelt));
    c.restore();
    Villa.dunkel(c, b, Offset(m + 19 - 14 * knarrt, -13), 74 - 12 * knarrt, 0.86);
  }

  // ------------------------------------------------------------------ In der Bibliothek

  /// Der Chemiekasten: zu, mit Messing an den Ecken.
  static void _kasten(Canvas c, Offset o) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRRect(RRect.fromLTRBR(-6.4, -6.6, 6.4, 0, const Radius.circular(0.6)), Paint()..color = const Color(0xFF6A3B2A))
      ..drawRect(const Rect.fromLTRB(-6.4, -4.4, 6.4, -4), Paint()..color = const Color(0xFF3C2018))
      ..drawArc(const Rect.fromLTRB(-2.2, -8.4, 2.2, -5), math.pi, math.pi, false, strich(Villa.messing, 0.6))
      ..drawRect(const Rect.fromLTRB(-0.9, -4.9, 0.9, -3.1), Paint()..color = Villa.messing);
    for (final x in const [-6.4, 5.0]) {
      for (final y in const [-6.6, -1.4]) {
        c.drawRect(Rect.fromLTWH(x, y, 1.4, 1.4), Paint()..color = Villa.messing);
      }
    }
    // Ein Etikett mit einer Flasche darauf.
    c
      ..drawRect(const Rect.fromLTRB(2, -3.4, 4.6, -0.6), Paint()..color = Villa.papier)
      ..drawPath(Path()..moveTo(3, -2.9)..lineTo(3.6, -2.9)..lineTo(3.6, -2.2)..lineTo(4.2, -1)..lineTo(2.4, -1)..lineTo(3, -2.2)..close(), Paint()..color = const Color(0xFF3F6A5A))
      ..restore();
  }

  void _zimmer(Canvas c, Buehne b, double m, double t, double rauch) {
    Villa.raum(c, b, m, ton: _braun, hell: 0.12);
    Villa.regal(c, m + 6, m + 44, 5, hell: 0.2);
    Villa.regal(c, m - 78, m - 36, 5, hell: 0.1);
    if (b.breit > 110) Villa.kamin(c, Offset(m + 62, 0), 0.5, t, hell: 0.1);
    Haus.tisch(c, m + 12, m + 40, farbe: Villa.eiche(0.35));
    _kasten(c, Offset(m + 21, -11.4));
    Villa.kerze(c, Offset(m + 31.4, -11.4), t, an: 0, rauch: rauch);
  }

  void _maleBibliothek(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, offen = a.anteil(_tuer), drin = sanft(a.fertigHer(_tuer), 0, 0.9), kommt = sanft(a.her(_tuer), 1.1, 3), weg = a.i == _platz ? sanft(a.fertigHer(_platz), 0, 0.45) : 0.0, vorbei = a.i == _platz ? sanft(a.fertigHer(_platz), 0.35, 1.7) : 0.0;
    _zimmer(c, b, m, t, a.i == _tuer ? a.her(_tuer) * 0.6 : 9);
    void du() {
      c
        ..save()
        ..translate(m - 21 + 7 * drin + 6.4 * weg, 0.4 + 1.2 * drin + 2 * weg);
      _du.male(c, weg: 7 * drin + 6 * weg, tempo: stoss(a.fertigHer(_tuer), 0.9) * 0.7, licht: 0.55 + 0.35 * drin, zeit: t, beugt: 0.08 * (1 - drin) - 0.1 * stoss(a.fertigHer(_platz), 1.4), hand: drin < 0.5 ? const Offset(5.2, -15) : null, andere: weg > 0 ? Offset(-3 * weg, -13 - 2 * weg) : null);
      c.restore();
    }

    void sie() {
      final x = m + 15 - 9.6 * kommt - 29 * vorbei;
      Villa.marsh.male(
        c,
        Offset(x, 0.4),
        zeit: t,
        links: true,
        licht: 0.92,
        weg: (1 - kommt) * -10 + 29 * vorbei + 10,
        // Eilig, aber mit geradem Rücken: Nur die Füße verraten es.
        tempo: 0.75 * math.max(stoss(a.her(_tuer) - 1.1, 1.9), stoss(a.fertigHer(_platz) - 0.35, 1.35)),
        nickt: -0.05,
        hand: a.i == _platz && vorbei < 0.1 ? Offset(4.2, -16 + 0.2 * math.sin(t * 3)) : const Offset(1.4, -11.6),
      );
    }

    // Die Tür, von innen gesehen; dahinter der Flur mit dem Lampenlicht.
    Villa.tuer(c, Offset(m - 21, 0), auf: offen, hell: 0.2, breit: 18, drin: (c, r) {
      c.drawRect(r, Paint()..color = const Color(0xFF3A4A42));
      schein(c, Offset(r.center.dx, -20), 16, Villa.licht, 0.5);
      if (drin < 0.35) du();
    });
    if (vorbei > 0.02) {
      if (vorbei < 0.94) sie();
      du();
    } else {
      sie();
      if (drin >= 0.35) du();
    }
    // Ihr Mantel weht noch, da ist sie schon draußen.
    if (vorbei > 0.3 && vorbei < 1) {
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(m + 9 - 29 * vorbei + i * 2, -8.0 - 4 * i), Offset(m + 14 - 29 * vorbei + i * 3, -8.0 - 4 * i), strich(Villa.papier.withValues(alpha: 0.4 * (1 - vorbei)), 0.4));
      }
    }
    Villa.dunkel(c, b, Offset(m + 2, -14), 82, 0.7);
  }

  // ------------------------------------------------------------------ Das letzte Wort

  void _maleBeruf(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.7 : 1.3), m = b.breit / 2, t = a.zeit, da = a.her(_beruf);
    Villa.raum(c, b, m, hell: 0.1);
    Villa.tuer(c, Offset(m - 9, 0), auf: 1, hell: 0.25, breit: 19, drin: (c, r) {
      c.drawRect(r, Paint()..color = const Color(0xFF4A3626));
      Villa.regal(c, r.left - 6, r.right + 6, 5, hell: 0.25);
    });
    final wort = RegExp(r'(\p{L}+)\W*$', unicode: true).firstMatch(saetze[2])?.group(1) ?? '', n = (((da - 1) / 0.3).floor()).clamp(0, wort.length);
    // Sie hat sich noch einmal umgedreht. Der Zeigefinger zählt die Buchstaben mit.
    final silbe = n > 0 && n < wort.length ? stoss((da - 1) % 0.3, 0.3) : 0.0;
    Villa.marsh.male(c, Offset(m - 8, 1), zeit: t, licht: 0.95, nickt: 0.05 * silbe - 0.04, hand: Offset(5.4, -17.6 - 1.2 * silbe), inDerHand: (c) => c.drawLine(Offset.zero, const Offset(0.4, -1.7), strich(const Color(0xFFE9C6A8), 0.7)));
    Villa.dunkel(c, b, Offset(m, -16), 70, 0.66);
    if (n > 0) blase(c, Offset(m - 1, -21.5), '${wort[0].toUpperCase()}${wort.substring(1, n)}${n == wort.length ? '.' : ''}', sanft(da, 0.9, 1.2), gross: 4.2 + 0.5 * silbe);
    c.restore();
  }

  // ------------------------------------------------------------------ Die Nase

  void _maleRiecht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.35 : 1.05), m = b.breit / 2, t = a.zeit, zug = stoss(a.seit, 0.75), da = sanft(a.her(_riecht), 0.6, 2.2);
    _zimmer(c, b, m, t, 9);
    c
      ..save()
      ..translate(m - 5, 1.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.88, zeit: t, beugt: 0.1 + 0.06 * zug, nickt: -0.12 - 0.1 * zug, augenZu: true, hand: const Offset(3.4, -9.6), andere: const Offset(-1.6, -9));
    c.restore();
    Villa.dunkel(c, b, Offset(m + 2, -16), 78, 0.64);
    // Zwei Fahnen ziehen durch das ganze Zimmer und enden beide an der Nase. Woher sie kommen, sieht man nicht.
    final nase = Offset(m - 1.4, -23.4);
    for (final (i, f) in const [Color(0xFF8FD0B4), Color(0xFFE0B07A)].indexed) {
      final p = Path(), weit = i == 0 ? 1.0 : -1.0;
      for (var k = 0; k <= 60; k++) {
        final u = k / 60, x = nase.dx + u * (b.breit - nase.dx + 6), y = nase.dy + weit * 7 * math.sin(u * 2.4) - 4 * u + (1.2 + 2.6 * u) * math.sin(u * 11 - t * (1.6 + 2.4 * zug) + i * 2);
        k == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      c
        ..drawPath(p, strich(f.withValues(alpha: 0.18 * da * (1 + zug)), 3.4))
        ..drawPath(p, strich(f.withValues(alpha: 0.6 * da), 0.8));
      for (var k = 0; k < 5; k++) {
        final u = 1 - (t * (0.1 + 0.2 * zug) + k / 5) % 1, x = nase.dx + u * (b.breit - nase.dx), y = nase.dy + weit * 7 * math.sin(u * 2.4) - 4 * u;
        c.drawCircle(Offset(x, y + 2 * math.sin(t * 2 + k)), 0.5 + 0.7 * u, Paint()..color = f.withValues(alpha: 0.7 * da));
      }
    }
    c.restore();
  }
}
