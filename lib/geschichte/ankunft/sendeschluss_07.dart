import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'stand.dart';
import 'villa.dart';

/// Sendeschluss, kurz nach halb zwölf: ein Spiegel, vor dem man sich nicht verstecken kann, zwei Tassen und eine Methode aus dem
/// Lehrgang.
class AnkunftZweiTassen extends Ankunftsbild {
  AnkunftZweiTassen(super.look);

  static const _vera = 1, _methode = 2;

  @override
  List<String> get atmo => const ['atmo_spiegel'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, klang: () => Klang.instanz.einmal('szene_vierundzwanzig', laut: 0.8), tat: Tat.tippen((l) => l.ankunft_s7_verstecken, Icons.visibility_off_outlined, mal: 3, ab: 1.6, pause: 0.9, klang: (_) => Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.5))),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, klang: () => Klang.instanz.einmal('szene_buerstehin', laut: 0.9), tat: Tat.halten((l) => l.ankunft_s7_bringen, Icons.coffee_outlined, dauer: 4.4, ab: 0.6, klang: (n) {
      if (n % 7 == 3) Klang.instanz.spiele('gang_gummi', varianten: 4, laut: 0.35);
      if (n == 18) Klang.instanz.spiele('regung_geschirr', varianten: 2, laut: 0.4);
    })),
    Augenblick(zeile: 2, nach: 2.6, tat: Tat.tippen((l) => l.ankunft_s7_methode, Icons.school_outlined, mal: 3, ab: 1.6, pause: 1.1, klang: (n) {
      if (n < 3) Klang.instanz.spiele(n == 1 ? 'ding_tasse' : 'regung_stuhl', varianten: 2, laut: 0.6);
      if (n == 3) Klang.instanz.einmal('szene_kaffeegegangen', laut: 0.8, nach: const Duration(milliseconds: 300));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    if (a.i == 0) {
      _maleSpiegel(c, b, a);
    } else {
      _maleMaske(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Vierundzwanzig Glühbirnen um [r].
  static void _birnen(Canvas c, Rect r, double t, double g) {
    for (var i = 0; i < 24; i++) {
      final o = i < 8
          ? Offset(r.left + r.width * i / 7, r.top)
          : i < 16
          ? Offset(r.left + r.width * (i - 8) / 7, r.bottom)
          : Offset(i.isEven ? r.left : r.right, r.top + r.height * ((i - 16) ~/ 2 + 1) / 5);
      schein(c, o, 5.4 * g, Sender.warm, 0.75);
      c
        ..drawCircle(o, 1.5 * g, Paint()..color = const Color(0xFFFFFBEA))
        ..drawCircle(o, 1.5 * g, strich(const Color(0xFFE0B860), 0.25 * g));
    }
  }

  // ------------------------------------------------------------------ Man kann sich davor nicht verstecken

  void _maleSpiegel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.86), m = b.breit / 2, t = a.zeit, n = a.mal, duckt = n > 0 ? stoss(a.seit, 1.1) : 0.0;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF7A9A9C));
    final r = Rect.fromLTRB(m - 27, -51, m + 27, 1);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.inflate(4), const Radius.circular(2)), Paint()..color = const Color(0xFF6E442A))
      ..drawRect(r, Paint()..color = const Color(0xFFB9D2D6))
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFFCFE2E2), Color(0xFF8FB2B6)]);
    c.drawRect(Rect.fromLTRB(m + 13, -44, m + 24, 2), Paint()..color = const Color(0xFFD9C79A));
    // Wo du auch hingehst: Dein Spiegelbild war schon da. Links, rechts, ganz unten.
    final hin = switch (n) {
      1 => Offset(-19 * duckt, 0),
      2 => Offset(19 * duckt, 0),
      3 => Offset(0, 23 * duckt),
      _ => Offset.zero,
    };
    Nachtzug.gesicht(c, Offset(m, -21) + hin, look, t, g: 1.35, zu: 0.55 * duckt);
    c
      ..drawPath(Path()..moveTo(r.left + 4, r.top)..lineTo(r.left + 15, r.top)..lineTo(r.left + 3, r.bottom)..lineTo(r.left - 8, r.bottom)..close(), Paint()..color = const Color(0x22FFFFFF))
      ..restore();
    _birnen(c, r.inflate(2), t, 1.2);
    // Der Schminktisch davor.
    c
      ..drawRect(Rect.fromLTRB(-2, 7, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF8A5A38))
      ..drawRect(Rect.fromLTRB(-2, 7, b.breit + 2, 8), Paint()..color = const Color(0xFFB98A54))
      ..drawRRect(RRect.fromLTRBR(m - 21, 1.4, m - 14, 8, const Radius.circular(1)), Paint()..color = const Color(0xFFE8A0AC))
      ..drawCircle(Offset(m - 17.5, 0.4), 2.2, Paint()..color = const Color(0xFFF7E1E4))
      ..drawRect(Rect.fromLTRB(m + 14, 2, m + 16.4, 8), Paint()..color = const Color(0xFFC9A24A))
      ..drawRect(Rect.fromLTRB(m + 14.3, -0.4, m + 16.1, 2), Paint()..color = const Color(0xFFB8323E))
      ..restore();
  }

  // ------------------------------------------------------------------ In der Maske

  void _maleMaske(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1.02), m = b.breit / 2 + (weit ? 6 : 4), t = a.zeit, p = a.anteil(_vera), n = a.i == _methode ? a.mal : 0;
    c
      ..drawRect(Rect.fromLTRB(-70, -b.hoch - 1, b.breit + 70, 1), Paint()..color = const Color(0xFF7A9A9C))
      ..drawRect(Rect.fromLTRB(-70, -15, b.breit + 70, 1), Paint()..color = const Color(0xFF5E7E82))
      ..drawRect(Rect.fromLTRB(-70, -15.6, b.breit + 70, -14.6), Paint()..color = const Color(0xFFCFDCDC));
    Sender.boden(c, b, oben: const Color(0xFF9A8A76), unten: const Color(0xFF4A3F38));
    // Perücken schauen zu.
    c.drawRect(Rect.fromLTRB(m - 46, -29, m - 20, -28), Paint()..color = const Color(0xFF6E442A));
    for (var i = 0; i < 3; i++) {
      final x = m - 42 + 8.6 * i, f = const [Color(0xFFD9B46A), Color(0xFF7A3B1F), Color(0xFFD8D8D0)][i];
      c
        ..drawRect(Rect.fromLTRB(x - 1, -31, x + 1, -29), Paint()..color = const Color(0xFFD9CDB4))
        ..drawOval(Rect.fromLTRB(x - 2.6, -37, x + 2.6, -30.6), Paint()..color = const Color(0xFFEFE2CC))
        ..drawPath(Path()..moveTo(x - 3.4, -31 + (i == 1 ? 1.6 : 0))..quadraticBezierTo(x - 4, -39, x, -38.6)..quadraticBezierTo(x + 4, -39, x + 3.4, -31 + (i == 1 ? 1.6 : 0))..quadraticBezierTo(x + 2.4, -34.6, x, -34.8)..quadraticBezierTo(x - 2.4, -34.6, x - 3.4, -31 + (i == 1 ? 1.6 : 0))..close(), Paint()..color = f);
    }
    // Der Spiegel von der Seite: ein heller Streifen mit Birnen, davor der Tisch.
    schein(c, Offset(m + 20, -24), 30, Sender.warm, 0.6);
    c
      ..drawPath(Path()..moveTo(m + 21, -42)..lineTo(m + 25, -44)..lineTo(m + 25, -12)..lineTo(m + 21, -12.4)..close(), Paint()..color = const Color(0xFFCFE2E2))
      ..drawPath(Path()..moveTo(m + 25, -44)..lineTo(m + 27, -44)..lineTo(m + 27, -12)..lineTo(m + 25, -12)..close(), Paint()..color = const Color(0xFF6E442A));
    for (var i = 0; i < 6; i++) {
      schein(c, Offset(m + 21, -39.4 + 5.2 * i), 5, Sender.warm, 0.7);
      c.drawCircle(Offset(m + 21, -39.4 + 5.2 * i), 1.1, Paint()..color = const Color(0xFFFFFBEA));
    }
    c
      ..drawRect(Rect.fromLTRB(m + 8, -12.4, m + 28, -11), Paint()..color = const Color(0xFFB98A54))
      ..drawRect(Rect.fromLTRB(m + 10, -11, m + 27, 1.6), Paint()..color = const Color(0xFF8A5A38))
      ..drawRRect(RRect.fromLTRBR(m + 16, -15.4, m + 19, -12.4, const Radius.circular(0.6)), Paint()..color = const Color(0xFFE8A0AC));
    // Vera sitzt sehr gerade.
    _hocker(c, m + 1);
    Sender.vera.sitze(c, Offset(m + 1, 1.8), zeit: t, sitz: 8.2, licht: 1, nickt: 0.06, hand: const Offset(6.4, -13.6), andere: const Offset(5.4, -13.4));
    // Thea geht. Sie fragt nicht, warum es zwei sind.
    final geht = sanft(p, 0.05, 0.9);
    if (a.i == _vera && geht < 1) {
      Sender.thea.male(c, Offset(m - 9 - 48 * geht, 0.8), zeit: t, links: true, weg: 48 * geht, tempo: 0.6 * a.tempo, licht: 0.95, nickt: 0.06, hand: const Offset(3, -12.6), andere: const Offset(2, -12.4), inDerHand: (c) => c.drawRRect(RRect.fromLTRBR(-0.6, -0.8, 3.6, 0.6, const Radius.circular(0.5)), Paint()..color = const Color(0xFF6E442A)));
    }
    // Du: hinstellen, hinsetzen, Mund halten.
    final stellt = n >= 1 ? (n == 1 ? sanft(a.seit, 0, 0.6) : 1.0) : 0.0, setzt = n >= 2 ? (n == 2 ? sanft(a.seit, 0, 0.6) : 1.0) : 0.0, still = n >= 3 ? sanft(a.seit, 0, 0.5) : 0.0, dx = m - 42 + 27 * p;
    if (setzt < 0.5) {
      c
        ..save()
        ..translate(dx + 1.4 * stellt, 2.6);
      void tasse(Canvas c) => Haus.tasse(c, const Offset(0.8, 1.4), Sender.creme, dampf: 0.7, zeit: t, g: 0.75);
      _du.male(c, weg: 27 * p, tempo: 0.5 * (a.i == _vera ? a.tempo : 0), licht: 0.95, zeit: t, nickt: 0.08, beugt: 0.1 * stoss(stellt, 1), hand: Offset.lerp(const Offset(6.4, -16), const Offset(5, -13), stellt), andere: Offset.lerp(const Offset(4.6, -17.4), const Offset(3, -12.4), stellt), inDerHand: stellt < 0.5 ? tasse : null, inDerAnderen: stellt < 0.5 ? tasse : null);
      c.restore();
    } else {
      _hocker(c, m - 14);
      c
        ..save()
        ..translate(m - 14, 1.8);
      _du.sitze(c, licht: 0.95, zeit: t, sitz: 8.2, nickt: 0.04, hand: Offset.lerp(const Offset(6, -13.4), const Offset(3.6, -20.8), still)!, andere: const Offset(5, -13), amKopf: still > 0.3 ? (c) => c.drawLine(const Offset(2.2, 1.6), const Offset(3.4, 1.5), strich(const Color(0xFF6A3A30), 0.4)) : null);
      c.restore();
    }
    if (stellt >= 0.5) {
      Haus.tasse(c, Offset(m + 11.6, -12.2), Sender.creme, dampf: 0.8, zeit: t, g: 0.8);
      Haus.tasse(c, Offset(m + 24, -12.2), Sender.creme, dampf: 0.8, zeit: t + 2, g: 0.8);
    }
    // Die Stille hat drei Punkte.
    if (still > 0) {
      for (var i = 0; i < 3; i++) {
        final an = sanft(a.seit, 0.6 + 0.4 * i, 0.9 + 0.4 * i);
        c.drawCircle(Offset(m - 9.4 + 3 * i, -33), 0.9 * an, Paint()..color = Sender.creme);
      }
    }
    c.restore();
  }

  static void _hocker(Canvas c, double x) => c
    ..drawOval(Rect.fromLTRB(x - 7, 1, x + 7, 3), Paint()..color = const Color(0x55000000))
    ..drawRRect(RRect.fromLTRBR(x - 5, -7.4, x + 5, -5, const Radius.circular(1)), Paint()..color = const Color(0xFF9B1C3C))
    ..drawLine(Offset(x - 3.6, -5), Offset(x - 4.6, 1.8), strich(const Color(0xFF14181D), 0.9))
    ..drawLine(Offset(x + 3.6, -5), Offset(x + 4.6, 1.8), strich(const Color(0xFF14181D), 0.9));
}
