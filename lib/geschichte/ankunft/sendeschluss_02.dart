import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'sendeschluss.dart';
import 'stand.dart';
import 'villa.dart';

/// Sendeschluss, zehn vor neun: Du atmest durch die Nase, ein Lord redet sich um Kopf und Kragen, ein Kaffee bleibt übrig, und
/// jemand winkt ohne ein einziges Geräusch.
class AnkunftBitteLeise extends Ankunftsbild {
  AnkunftBitteLeise(super.look);

  static const _salon = 1, _kaffee = 2, _poldi = 3;

  @override
  List<String> get atmo => const ['atmo_studio'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.4, tat: Tat.halten((l) => l.ankunft_s2_atmen, Icons.air_rounded, dauer: 4, ab: 0.8)),
    Augenblick(zeile: 1, nach: 2, schnitt: true, klang: () => Klang.instanz.einmal('szene_ashcombe', laut: 0.9), tat: Tat.tippen((l) => l.ankunft_s2_reden, Icons.tv_rounded, mal: 3, ab: 2.4, pause: 1.1, klang: (_) => Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.5))),
    Augenblick(zeile: 2, nach: 2.2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_s2_anbieten, Icons.coffee_outlined, dauer: 1.6, weg: 0.45, ab: 1, klang: (n) {
      if (n == 1) Klang.instanz.einmal('szene_tasseschiebt', laut: 0.8);
    })),
    Augenblick(zeile: 3, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_s2_winken, Icons.waving_hand_outlined, mal: 3, ab: 2.2, pause: 0.7, klang: (n) {
      if (n == 2) Klang.instanz.einmal('szene_stuhlpetzt', laut: 0.8);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _salon:
        _maleSalon(c, b, a);
      case _kaffee:
        _maleKaffee(c, b, a);
      case _poldi:
        _malePoldi(c, b, a);
      default:
        _maleStuhl(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Du auf dem Klappstuhl, die Stuhlmitte in [x].
  void _sitzt(Canvas c, double x, double t, {double licht = 0.75, double nickt = 0, double beugt = 0, Offset hand = const Offset(5.2, -13.4), Offset andere = const Offset(4.4, -13.2)}) {
    c
      ..save()
      ..translate(x, 2.4);
    AnkunftSendeschluss.klappstuhl(c, 1);
    _du.sitze(c, licht: licht, zeit: t, sitz: 10.2, nickt: nickt, beugt: beugt, hand: hand, andere: andere);
    c.restore();
  }

  static void _band(Canvas c, double x) => c.drawPath(
    Path()
      ..moveTo(x - 9, 0.8)
      ..lineTo(x + 10, 0.8)
      ..lineTo(x + 12, 5)
      ..lineTo(x - 11, 5)
      ..close(),
    strich(Sender.creme.withValues(alpha: 0.75), 0.7),
  );

  // ------------------------------------------------------------------ Durch die Nase

  void _maleStuhl(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.95), m = b.breit / 2 - (weit ? 34 : 14), t = a.zeit, p = a.anteil(0);
    Sender.studio(c, b, t, ziele: [m + 64, m + 88]);
    Sender.salon(c, m + 76, t);
    Sender.kamera(c, m + 27 + 2 * math.sin(t * 0.3), t);
    Sender.rotlicht(c, Offset(m + 14, -39), 1, t);
    _band(c, m);
    final zug = math.sin(t * 1.5);
    _sitzt(c, m, t, beugt: 0.03 * zug, nickt: 0.04 * zug);
    // Man sieht, wie du atmest. Man soll es auf keinen Fall hören.
    for (var i = 0; i < 2; i++) {
      final h = (t * 0.24 + i / 2) % 1;
      schein(c, Offset(m + 5 + 7 * h, -23.6 + 2.4 * h), 1.2 + 2.6 * h, Colors.white, 0.6 * (1 - h) * (1 - 0.75 * p));
    }
    Haus.tasse(c, Offset(m - 9, 3), Sender.creme, dampf: 0.4, zeit: t, g: 0.7);
    Haus.tasse(c, Offset(m - 13.4, 3.4), Sender.creme, dampf: 0.4, zeit: t + 2, g: 0.7);
    c.restore();
  }

  // ------------------------------------------------------------------ Lauter Dinge, die so ein Mann sagt

  void _maleSalon(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1 : 0.86), m = b.breit / 2, t = a.zeit, n = a.mal, red = n > 0 ? stoss(a.seit, 1) : 0.0;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF16202A));
    schein(c, Offset(m, -24), 70, Sender.glas, 0.35);
    // So sieht es das ganze Land: auf einem kleinen Schirm, in Grau.
    final r = Rect.fromCenter(center: Offset(m - 4, -23.6), width: 58, height: 43);
    Sender.fernseher(c, r, t: t, (c) {
      c
        ..save()
        ..translate(r.center.dx, r.bottom - 5)
        ..scale(0.92);
      Sender.salon(c, 0, t);
      Sender.boden(c, (e: 1, y0: 0, breit: 60, hoch: 40, tief: 20), oben: const Color(0xFF6A5040), unten: const Color(0xFF3A2A22));
      // Lady Evelyn am Kamin aus Pappe.
      Sender.vera.male(c, const Offset(22, 0.8), zeit: t, links: true, licht: 1, nickt: 0.04 + 0.1 * red, hand: Offset(3, -13 - 4 * red), andere: const Offset(-1.6, -12));
      Sender.ohrensessel(c, -9, y: 2, darin: (c) => Sender.lord.sitze(c, Offset.zero, zeit: t, sitz: 9, nickt: -0.06 - 0.1 * red, hand: Offset.lerp(const Offset(5.6, -13), Offset(6 + 1.4 * math.sin(a.seit * 8), -25), red)!, andere: const Offset(5, -13)));
      if (n > 0) blase(c, const Offset(-3, -28), const ['…', '…!', '…?!'][math.min(n, 3) - 1], sanft(a.seit, 0, 0.2) * (n >= 3 ? 1 - sanft(a.seit, 1.6, 2) : 1), gross: 5);
      c.restore();
    });
    c.restore();
  }

  // ------------------------------------------------------------------ Der zweite Kaffee

  void _maleKaffee(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.5 : 1.15), m = b.breit / 2, t = a.zeit, p = a.anteil(_kaffee), f = a.fertigHer(_kaffee);
    // Ganz unten am Boden: zwei Tassen, ein Streifen Klebeband und ein Platz, auf dem niemand sitzt.
    Sender.studio(c, b, t, an: 0.6, ziele: [m + 11]);
    c.drawPath(Path()..moveTo(m + 0.6, 0.4)..lineTo(m + 2.6, 0.4)..lineTo(m + 4.6, b.tief)..lineTo(m - 0.4, b.tief)..close(), Paint()..color = Sender.creme.withValues(alpha: 0.85));
    _sitzt(c, m - 15, t, nickt: 0.3, beugt: 0.06, hand: Offset(6.4 + 2 * stoss(p, 1), -12));
    c
      ..save()
      ..translate(m + 17, 2.4);
    c.saveLayer(null, Paint()..color = Colors.white.withValues(alpha: 0.3 + 0.12 * math.sin(t * 2)));
    AnkunftSendeschluss.klappstuhl(c, 1);
    c
      ..restore()
      ..restore();
    Haus.tasse(c, Offset(m - 6.4, 5.6), Sender.creme, dampf: 0.6, zeit: t, g: 1.3);
    final x = m - 1 + 11 * p;
    Haus.tasse(c, Offset(x, 6.4), const Color(0xFFBFDCE4), dampf: 0.6 * (1 - 0.7 * sanft(f, 0.4, 2)), zeit: t + 3, g: 1.3);
    if (f > 0.5) {
      // Niemand kommt. Nur der Dampf wird weniger.
      for (var i = 0; i < 3; i++) {
        schreibe(c, '.', Offset(m + 15 + 2.4 * i, -20), gross: 9, farbe: Sender.creme, alpha: sanft(f, 0.5 + 0.35 * i, 0.8 + 0.35 * i));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Mit beiden Armen

  void _malePoldi(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.95), m = b.breit / 2, t = a.zeit, da = a.her(_poldi), winkt = sanft(da, 0.4, 0.9), n = a.mal, ich = n > 0 ? stoss(a.seit, 0.7) : 0.0, px = m + (weit ? 25 : 15);
    Sender.studio(c, b, t, an: 0.5, ziele: [px]);
    // Sein Tisch: Kieskiste, Kokosnüsse, ein Stück Blech für den Donner und eine sehr leise Klingel.
    c
      ..drawLine(Offset(px + 17, 2), Offset(px + 17, -30), strich(Sender.stahl, 1))
      ..drawLine(Offset(px + 5, -30), Offset(px + 18, -30), strich(Sender.stahl, 1))
      ..drawRect(Rect.fromLTRB(px + 7, -29, px + 16, -13), Paint()..color = const Color(0xFF93A5B0))
      ..drawLine(Offset(px + 9, -27), Offset(px + 13, -15), strich(const Color(0xFFC3D0D8), 0.6));
    Sender.poldi.male(
      c,
      Offset(px, 1.4),
      zeit: t,
      links: true,
      licht: 1,
      nickt: 0.05 + 0.05 * math.sin(t * 9) * winkt,
      hand: Offset.lerp(const Offset(3, -13), Offset(5 + 2.8 * math.sin(t * 9), -30), winkt),
      andere: Offset.lerp(const Offset(2, -13), Offset(-4.4 + 2.8 * math.sin(t * 9 + 1), -30), winkt),
    );
    c
      ..drawRect(Rect.fromLTRB(px - 17, -9.6, px + 5, -8.2), Paint()..color = Sender.pappe)
      ..drawRect(Rect.fromLTRB(px - 16, -8.2, px - 14.6, 2.4), Paint()..color = const Color(0xFF7A5A38))
      ..drawRect(Rect.fromLTRB(px + 2.6, -8.2, px + 4, 2.4), Paint()..color = const Color(0xFF7A5A38))
      ..drawArc(Rect.fromLTRB(px - 15.6, -13, px - 10.6, -7), math.pi, math.pi, true, Paint()..color = const Color(0xFF6A452C))
      ..drawArc(Rect.fromLTRB(px - 10, -13, px - 5, -7), math.pi, math.pi, true, Paint()..color = const Color(0xFF7E5436))
      ..drawArc(Rect.fromLTRB(px - 3, -12, px + 1.4, -7.4), math.pi, math.pi, true, Paint()..color = Sender.gelb)
      ..drawPath(Path()..moveTo(px - 13, 2.6)..lineTo(px - 14, -1.6)..lineTo(px + 1, -1.6)..lineTo(px, 2.6)..close(), Paint()..color = const Color(0xFF8A6A48));
    for (var i = 0; i < 16; i++) {
      c.drawCircle(Offset(px - 13.2 + 13.4 * wuerfel(i), -1.8 - 0.5 * wuerfel(i + 9)), 0.5, Paint()..color = i.isEven ? const Color(0xFFB9B4A8) : const Color(0xFF8D8A80));
    }
    // Du winkst zurück, so leise du kannst.
    final dx = m - (weit ? 25 : 17);
    _band(c, dx);
    _sitzt(c, dx, t, licht: 0.8, nickt: -0.05, hand: Offset.lerp(const Offset(5.2, -13.4), Offset(4.6 + 1.6 * math.sin(a.seit * 16), -28), ich)!);
    c.restore();
  }
}
