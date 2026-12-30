import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, fünf vor eins: ein Ruck, dunkel, eine Laterne. Und am Morgen steht die Tagessuppe auf deiner Stirn.
class AnkunftTagessuppe extends Ankunftsbild {
  AnkunftTagessuppe(super.look);

  static const _ruck = 0, _laterne = 1, _stirn = 2, _ei = 3;

  @override
  List<String> get atmo => const ['atmo_zug', 'atmo_zug', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.2,
      klang: () => Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.9, nach: const Duration(milliseconds: 1500)),
      tat: Tat.halten((l) => l.ankunft_n2_lauschen, Icons.hearing_rounded, dauer: 5, ab: 2.4, klang: (n) {
        if (n % 5 == 2) Klang.instanz.spiele('ruettel', varianten: 2, laut: 0.25);
      }),
    ),
    Augenblick(zeile: 1, nach: 1.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n2_schnarchen, Icons.bedtime_outlined, mal: 2, ab: 4.6, pause: 1.6, klang: (_) => Klang.instanz.spiele('eigen_schnief', varianten: 2, laut: 0.6))),
    Augenblick(zeile: 2, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n2_rubbeln, Icons.cleaning_services_outlined, mal: 3, ab: 3, pause: 0.7, klang: (_) => Klang.instanz.spiele('hand_tuch', varianten: 2, laut: 0.7))),
    Augenblick(zeile: 3, nach: 2.8, tat: Tat.ziehen((l) => l.ankunft_n2_sanduhr, Icons.hourglass_bottom_rounded, dauer: 1.6, ab: 1.6, klang: (n) {
      if (n == 20) Klang.instanz.spiele('regung_glas', varianten: 2, laut: 0.7);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _ruck || _laterne:
        _maleNacht(c, b, a);
      case _stirn:
        _maleStirn(c, b, a);
      default:
        _maleEi(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Dunkel

  void _maleNacht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.25 : 1.05), m = b.breit / 2, t = a.zeit, da = a.her(_ruck);
    final zweite = a.i == _laterne, spaet = zweite ? a.her(_laterne) : 0.0;
    // Nach anderthalb Sekunden ruckt es, das Licht flackert und geht aus. Später ist es einfach wieder da.
    final ruck = !zweite && da > 1.5 && da < 2.3 ? math.sin((da - 1.5) * 34) * (2.3 - da) * 1.8 : 0.0;
    final an = zweite
        ? sanft(spaet, 3.6, 3.9)
        : da < 1.5
        ? 1.0
        : da < 1.62
        ? 0.3
        : da < 1.74
        ? 0.9
        : 0.0;
    final schwer = zweite ? 1.0 : sanft(a.anteil(_ruck), 0.45, 1), liegt = zweite ? sanft(spaet, 0, 1) : 0.0;
    c
      ..save()
      ..translate(ruck, 0);
    Nachtzug.speisewagen(c, b, m - 3, (c, r) => Nachtzug.winter(c, r, t, weg: 0, wand: 0.2), an: an);
    Nachtzug.stuhl(c, m - 8);
    final kopf = (zweite ? 0.0 : -0.16 * sanft(da, 1.8, 2.2)) + 0.3 * schwer;
    c
      ..save()
      ..translate(m - 8, 0.8);
    _du.sitze(
      c,
      licht: 0.45 + 0.5 * an,
      zeit: t,
      sitz: 6.8,
      beugt: 0.1 * schwer + 0.62 * liegt,
      nickt: kopf + 0.35 * liegt,
      augenZu: liegt > 0.3 || schwer > 0.7 && math.sin(t * 1.1) > -0.4,
      hand: Offset(6.4 - 3 * liegt, -13.6 - 5 * liegt),
      andere: Offset(5.4 - 1 * liegt, -13.2 - 5.6 * liegt),
      // Zum Schlafen kommt der Hut herunter.
      hutDafuer: liegt > 0.4 ? (_) {} : null,
    );
    c.restore();
    Nachtzug.tisch(c, m - 1, m + 17, lampe: m + 13.6, an: an);
    // Die Speisekarte: aufgeklappt, bald ein Kopfkissen.
    c
      ..drawPath(Path()..moveTo(m + 1, -12.6)..lineTo(m + 9.4, -12.6)..lineTo(m + 10, -13.4)..lineTo(m + 1.6, -13.4)..close(), Paint()..color = const Color(0xFFF3E6C4))
      ..drawLine(Offset(m + 1, -12.5), Offset(m + 9.4, -12.5), strich(Nachtzug.samt, 0.4));
    c.restore();
    Villa.dunkel(c, b, Offset(m - 2, -18), 60, 0.94 * (1 - an) + 0.35);
    c.drawRect(Rect.fromLTRB(-70, -b.hoch - 1, b.breit + 70, b.tief + 1), Paint()..color = const Color(0xFF0B0F1E).withValues(alpha: 0.5 * (1 - an)));

    // Hundert Geräusche. Du hörst die ersten zehn.
    if (!zweite && da > 2.2) {
      final wach = 1 - sanft(a.anteil(_ruck), 0.55, 1);
      for (var i = 0; i < 10; i++) {
        final h = (t * 0.45 + wuerfel(i)) % 1, o = Offset(m - 27 + 54 * wuerfel(i + 11), -44 + 32 * wuerfel(i + 23)), w = math.sin(h * math.pi) * (0.25 + 0.75 * wach) * sanft(da, 2.2 + 0.12 * i, 2.8 + 0.12 * i);
        for (var k = 0; k < 2; k++) {
          c.drawArc(Rect.fromCircle(center: o, radius: 1.2 + 1.5 * k + 1.4 * h), wuerfel(i + 5) * 6, 1.3, false, strich(const Color(0xFFBFD0EE).withValues(alpha: 0.75 * w), 0.5));
        }
      }
    }
    // Die Laterne geht vorbei. Wer sie trägt, sieht man nicht, nur das Licht.
    if (zweite && spaet < 3.6) {
      final x = -14 + (b.breit + 28) * (spaet / 3.4), y = -12 + 0.6 * math.sin(spaet * 6);
      schein(c, Offset(x, y), 30, Nachtzug.licht, 0.8);
      schein(c, Offset(x, y), 9, Colors.white, 0.6);
      c.drawPath(Path()..moveTo(x - 3, 1)..lineTo(x + 3, 1)..lineTo(x + 15, 6)..lineTo(x - 15, 6)..close(), Paint()..color = Nachtzug.licht.withValues(alpha: 0.2));
    }
    // Schnarchen, zum Ansehen.
    if (zweite && spaet > 3.6) {
      final tief = a.mal > 0 ? stoss(a.seit, 1.6) : 0.0;
      for (var i = 0; i < 3; i++) {
        final h = (t * 0.32 + i / 3) % 1;
        schreibe(c, 'z', Offset(m + 6 + 7 * h + 1.4 * math.sin(h * 7), -20 - 15 * h), gross: (3 + 3.6 * h) * (1 + 0.7 * tief), farbe: Nachtzug.weiss, alpha: math.sin(h * math.pi) * (0.5 + 0.5 * tief), winkel: 0.2 * math.sin(h * 6));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Verkehrt herum

  void _maleStirn(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.35 : 1), m = b.breit / 2, t = a.zeit, da = a.her(_stirn), reibt = a.mal > 0 && a.seit < 0.6 ? math.sin(a.seit * 26) * (1 - a.seit / 0.6) : 0.0;
    Nachtzug.speisewagen(c, b, m + 14, (c, r) => Nachtzug.winter(c, r, t, tag: 0.75, wand: 0.94, faellt: 0.6), an: 0.5);
    c.drawRect(Rect.fromLTRB(-70, -b.hoch - 1, b.breit + 70, b.tief + 1), Paint()..color = const Color(0x33101420));
    final wach = sanft(da, 0.8, 1.8);
    c
      ..save()
      ..translate(m, -17)
      ..rotate(0.05 * math.sin(t * 0.9) + 0.02 * reibt);
    Nachtzug.gesicht(c, Offset.zero, look, t, g: 1.25, zu: 0.94 - 0.5 * wach + 0.3 * stoss((t * 0.4) % 1 * 4, 0.5), rot: 0.8, mund: da < 1.4 ? sanft(da, 0.2, 0.6) * (1 - sanft(da, 1, 1.4)) : 0, stirn: (c) {
      final rosig = 0.13 * a.mal;
      c
        ..drawOval(const Rect.fromLTRB(-7, -2.4, 7, 2.6), Paint()..color = const Color(0xFFE0604A).withValues(alpha: rosig))
        ..save()
        ..scale(-1, 1);
      // Reiben hilft nicht. Es wird nur die Stirn rot.
      final z = RegExp('[„“](.+?)[“”]').firstMatch(saetze[2])?.group(1) ?? '';
      schreibe(c, z.replaceAll(RegExp(r'[,.]$'), ''), const Offset(0, 0), gross: 2.7, farbe: const Color(0xFF3A2A4A), alpha: 0.92 - 0.12 * a.mal, winkel: 0.05, stil: const TextStyle(fontFamily: MSchriftFamilie.erzaehlung, fontWeight: FontWeight.w700));
      c.restore();
    });
    c.restore();
    // Der Ärmel reibt.
    if (a.mal > 0 && a.seit < 0.9) {
      final auf = stoss(a.seit, 0.9), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), h = Offset(m + 11 + 5 * reibt - 3 * auf, -23 + 18 * (1 - auf));
      c
        ..drawLine(h + const Offset(3, 4), Offset(m + 24, b.tief + 6), strich(mische(mantel, Colors.black, 0.12), 9))
        ..drawCircle(h, 4.4, Paint()..color = haut);
      for (var i = 0; i < 3; i++) {
        c.drawLine(h + Offset(-2.0 + 0.4 * i, -1.6 + 1.7 * i), h + Offset(-4.6 + 0.4 * i, -1.9 + 1.8 * i), strich(haut, 1.7));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Genau ein Ei

  void _maleEi(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.35 : 1.05), m = b.breit / 2, t = a.zeit, da = a.her(_ei), dreh = a.anteil(_ei), fertig = a.fertigHer(_ei);
    Nachtzug.speisewagen(c, b, m + 16, (c, r) => Nachtzug.winter(c, r, t, tag: 0.7, wand: 0.9, faellt: 0.6), an: 0.8);
    // Zwei Gedecke, ein Stuhl, auf dem niemand sitzt.
    Nachtzug.stuhl(c, m + 23, links: true);
    final kommt = sanft(da, 0, 1.2);
    Nachtzug.morel.male(c, Offset(m - 17 - 14 * (1 - kommt), 0.8), zeit: t, weg: 14 * kommt, tempo: 0.7 * stoss(da, 1.2), licht: 0.98, beugt: 0.12 * kommt, nickt: 0.12, hand: Offset(6.4 + 1.2 * dreh, -16.4 - 1.4 * stoss(dreh, 1)), andere: const Offset(4, -14), inDerAnderen: (c) => c.drawPath(Path()..moveTo(-1.4, -0.4)..lineTo(1.6, -0.4)..lineTo(1.9, 6)..lineTo(-1.7, 6.4)..close(), Paint()..color = Colors.white));
    Nachtzug.tisch(c, m - 9, m + 20, lampe: m + 17, an: 0.8);
    for (final x in const [-5.4, 10.4]) {
      c
        ..drawOval(Rect.fromLTRB(m + x - 3.4, -13.1, m + x + 3.4, -11.9), Paint()..color = Colors.white)
        ..drawOval(Rect.fromLTRB(m + x - 2, -12.9, m + x + 2, -12.2), Paint()..color = const Color(0xFFE2D8C4))
        ..drawLine(Offset(m + x + 4.2, -12.6), Offset(m + x + 5.4, -12.4), strich(const Color(0xFFBFC6CE), 0.5))
        ..drawOval(Rect.fromLTRB(m + x + 4.9, -12.9, m + x + 6.6, -12), Paint()..color = const Color(0xFFBFC6CE));
    }
    // Umgedreht läuft sie wieder. Genau ein Ei lang.
    Nachtzug.sanduhr(c, Offset(m + 2.4, -19.4), dreh < 0.98 ? 1 : math.min(1, fertig / 9), t, winkel: dreh < 0.98 ? math.pi * dreh : 0, laeuft: dreh >= 0.98);
    Haus.tasse(c, Offset(m - 0.8, -12), const Color(0xFFF7F1E2), dampf: 0.6, zeit: t, g: 0.8);
    // Der Stuhl bleibt leer.
    schein(c, Offset(m + 22, -14), 14, Nachtzug.licht, 0.35 * sanft(fertig, 0.6, 2));
    c.restore();
  }
}
