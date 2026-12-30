import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'motel.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, Viertel vor vier: das Auge des Sturms. Sterne im Pool, Leute in den Türen, und Frank, der schon die nächsten Nägel
/// einschlägt.
class AnkunftDasAuge extends Ankunftsbild {
  AnkunftDasAuge(super.look);

  static const _heraus = 1, _mitte = 2;

  @override
  List<String> get atmo => const ['atmo_auge'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, klang: () => Klang.instanz.einmal('szene_auge', laut: 0.8), tat: Tat.ziehen((l) => l.ankunft_bp6_hoch, Icons.star_border_rounded, richtung: AxisDirection.up, dauer: 3, weg: 0.5, ab: 1)),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp6_warten, Icons.meeting_room_outlined, mal: 4, ab: 0.8, pause: 0.9, klang: (_) => Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.25))),
    Augenblick(zeile: 2, nach: 2.2, schnitt: true, tat: Tat.treffen((l) => l.ankunft_bp6_nagel, Icons.hardware_rounded, mal: 3, takt: 1.5, klang: (n) {
      Klang.instanz.spiele('hand_nagel', varianten: 1, laut: 0.7);
      if (n == 3) Klang.instanz.einmal('szene_wandkommt', laut: 0.9, nach: const Duration(milliseconds: 500));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _heraus:
        _maleHeraus(c, b, a);
      case _mitte:
        _maleLaden(c, b, a);
      default:
        _maleSterne(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Alle sehen frisch gewaschen aus

  void _maleSterne(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, t = a.zeit, p = a.anteil(0), b = Villa.naeher(c, b0, weit ? 1.1 : 0.9), m = b.breit / 2, hoch = 34 * sanft(p, 0, 1);
    c.translate(0, hoch);
    // Der Himmel über allem. Rundherum steht die Wand des Sturms und wartet.
    final oben = -b.hoch - hoch - 4;
    verlauf(c, Rect.fromLTRB(-2, oben, b.breit + 2, 0), const [Color(0xFF050A1E), Color(0xFF101C46), Color(0xFF24345E)]);
    schein(c, Offset(m, -78), 60, const Color(0xFF5A6AC0), 0.3);
    for (var i = 0; i < 260; i++) {
      final g = wuerfel(i + 300), o = Offset(wuerfel(i) * b.breit, oben + wuerfel(i + 90) * (-oben - 26));
      c.drawCircle(o, 0.16 + 0.5 * g * g, Paint()..color = Colors.white.withValues(alpha: 0.5 + 0.5 * math.sin(t * (1 + g) + i)));
      if (g > 0.95) {
        final q = 1.6 + 0.5 * math.sin(t * 2 + i), s = strich(Colors.white.withValues(alpha: 0.6), 0.2);
        c
          ..drawLine(o - Offset(q, 0), o + Offset(q, 0), s)
          ..drawLine(o - Offset(0, q), o + Offset(0, q), s);
      }
    }
    for (final s in const [-1.0, 1.0]) {
      for (var i = 0; i < 9; i++) {
        final y = -24.0 - 11 * i, r = 13 + 6 * wuerfel(i), x = m + s * (b.breit * 0.5 + 9 - 2.6 * i * wuerfel(i + 3)) + 1.2 * math.sin(t * 0.4 + i);
        c.drawCircle(Offset(x, y), r, Paint()..color = mische(const Color(0xFF2A3454), const Color(0xFF1A2240), i / 9));
      }
    }
    // Das Motel, ganz klein geworden, und davor der Pool voller Sterne.
    c
      ..drawRect(Rect.fromLTRB(-2, -15, b.breit + 2, 0), Paint()..color = const Color(0xFF3A3450))
      ..drawRect(Rect.fromLTRB(-2, -17.4, b.breit + 2, -14.8), Paint()..color = const Color(0xFF1C4A56));
    for (var i = 0; i < 12; i++) {
      final x = m - 66 + 12.0 * i;
      c
        ..drawRect(Rect.fromLTRB(x, -11, x + 4.4, 0), Paint()..color = const Color(0xFF23566A))
        ..drawRect(Rect.fromLTRB(x + 5.6, -10, x + 10, -5), Paint()..color = i % 4 == 1 ? Motel.warm : const Color(0xFF1A2240));
    }
    c.drawRect(Rect.fromLTRB(-2, 0, b.breit + 2, b.tief + 4), Paint()..color = const Color(0xFF39435F));
    final r = Rect.fromLTRB(m - (weit ? 46 : 27), 6, m + (weit ? 46 : 27), 21);
    Motel.pool(c, r, t, hell: 0.22);
    for (var i = 0; i < 44; i++) {
      final x = r.left + 9 + wuerfel(i) * (r.width - 18), y = r.top + 1 + wuerfel(i + 50) * (r.height - 2);
      c.drawOval(Rect.fromCenter(center: Offset(x + 0.3 * math.sin(t * 1.4 + i), y), width: 1 + 0.6 * math.sin(t * 2 + i), height: 0.4), Paint()..color = Colors.white.withValues(alpha: 0.6 + 0.3 * math.sin(t * 1.7 + i)));
    }
    Motel.palme(c, Offset(m + (weit ? 58 : 27), 7), 1.3, 0.02, t);
    c
      ..save()
      ..translate(m - (weit ? 52 : 26), 5);
    _du.male(c, weg: 0, tempo: 0, licht: 0.75, zeit: t, nickt: -0.12 - 0.26 * p, hand: const Offset(1.6, -11.8), andere: const Offset(1, -11.6));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Einer nach dem anderen

  void _maleHeraus(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.76), m = b.breit / 2, t = a.zeit, n = a.mal;
    Motel.deck(c, b, m, t, sterne: true);
    final weite = weit ? 26.0 : 17.0;
    // Vier Türen, und mit jedem Mal, das du wartest, geht eine auf.
    for (var k = 0; k < 4; k++) {
      final auf = k < n ? (k == n - 1 ? sanft(a.seit, 0, 0.5) : 1.0) : 0.0, x = m + (k - 1.5) * weite;
      Motel.tuer(c, x, '${k + 3}', auf: 0.9 * auf, licht: auf, drin: (c, r) => c.drawRect(r, Paint()..color = const Color(0xFFE0B070)));
      if (auf > 0) c.drawPath(Path()..moveTo(x - 5, 0.4)..lineTo(x + 5, 0.4)..lineTo(x + 9, 10)..lineTo(x - 9, 10)..close(), Paint()..color = Motel.warm.withValues(alpha: 0.2 * auf));
    }
    final r = Rect.fromLTRB(m - (weit ? 60 : 38), 13, m + (weit ? 60 : 38), 24);
    Motel.pool(c, r, t, hell: 0.3);
    void kommt(int k, double hin, void Function(Offset o, double weg, double tempo) wer) {
      if (k >= n) return;
      final f = k == n - 1 ? sanft(a.seit, 0.25, 1.5) : 1.0, x = m + (k - 1.5) * weite;
      wer(Offset.lerp(Offset(x, 0.8), Offset(x + hin, 7.6), f)!, hin.abs() * f, f < 1 && a.seit > 0.25 ? 0.4 : 0);
    }

    // Viv mit dem Handtuch um den Kopf, Gus mit der Mütze in der Hand. Niemand sagt etwas, alle sehen hoch.
    kommt(0, 3, (o, w, v) => Motel.viv.male(c, o, zeit: t, weg: w, tempo: v, nickt: -0.24, licht: 0.85, hutDafuer: (c) => c
      ..drawPath(Path()..moveTo(-3.6, 0)..quadraticBezierTo(-5, -6.6, 0.6, -7)..quadraticBezierTo(4.4, -6.4, 3.4, -1.8)..quadraticBezierTo(0, -3.4, -3.6, 0)..close(), Paint()..color = const Color(0xFFF7F1E4))
      ..drawPath(Path()..moveTo(-2.4, -1.6)..quadraticBezierTo(-1, -5.4, 2.6, -5.4), strich(const Color(0xFFD3C8B8), 0.5))
      ..drawOval(const Rect.fromLTRB(-4.4, -5, -1, -1.4), Paint()..color = const Color(0xFFE6DECF))));
    kommt(1, -3, (o, w, v) => Motel.gus.male(c, o, zeit: t, weg: w, tempo: v, nickt: -0.22, licht: 0.85, hand: const Offset(3.4, -13.2), inDerHand: (c) => c
      ..drawPath(Path()..moveTo(-1.6, 0.6)..quadraticBezierTo(-1.4, -2.4, 1.2, -2.2)..quadraticBezierTo(3.4, -2, 3.2, 0.6)..close(), Paint()..color = const Color(0xFF3E5226))
      ..drawLine(const Offset(2.8, 0.4), const Offset(5, 0.8), strich(const Color(0xFF3E5226), 0.8))));
    kommt(2, 3, (o, w, v) {
      Motel.sol.male(c, o, zeit: t, links: true, weg: w, tempo: v, nickt: -0.26, licht: 0.85);
      if (weit || n > 2) Motel.dottie.male(c, o + Offset(weit ? 9 : 6.4, 1.2), zeit: t, links: true, weg: w, tempo: v, nickt: -0.24, licht: 0.85);
    });
    kommt(3, -2, (o, w, v) {
      Motel.toby.male(c, o + Offset(weit ? 8 : 4, 1), zeit: t, links: true, weg: w, tempo: v, nickt: -0.28, licht: 0.85);
      Motel.dale.male(c, o + Offset(weit ? -2 : -5, 0), zeit: t, links: true, weg: w, tempo: v, nickt: -0.2, licht: 0.85);
    });
    c.restore();
  }

  // ------------------------------------------------------------------ Das ist nur die Mitte

  void _maleLaden(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.4 : 1.08), m = b.breit / 2 + (weit ? 8 : 5), t = a.zeit, n = a.mal, da = a.her(_mitte), fertig = a.fertigHer(_mitte) >= 0;
    Motel.deck(c, b, m, t, sterne: true);
    c.drawRect(Rect.fromLTRB(-80, -40, b.breit + 80, 0), Paint()..color = const Color(0xFF6A5468));
    c.drawRect(Rect.fromLTRB(-80, -43, b.breit + 80, -39.6), Paint()..color = const Color(0xFF1F5A60));
    // Das Fenster, halb vernagelt, und das Brett, das du hältst.
    final r = Rect.fromLTRB(m - 1, -35, m + 25, -13);
    c
      ..drawRect(r.inflate(1.4), Paint()..color = Motel.creme.withValues(alpha: 0.7))
      ..drawRect(r, Paint()..color = const Color(0xFFD9A860));
    schein(c, r.center, 24, Motel.warm, 0.35);
    void brett(double y, double rot, List<double> naegel) {
      c
        ..save()
        ..translate(m + 12, y)
        ..rotate(rot)
        ..drawRect(const Rect.fromLTRB(-17, -2.8, 17, 2.8), Paint()..color = const Color(0xFFA5764C))
        ..drawRect(const Rect.fromLTRB(-17, 1.8, 17, 2.8), Paint()..color = const Color(0xFF7E5636))
        ..drawPath(glatt(const [Offset(-15, -0.6), Offset(-6, 0.4), Offset(3, -0.8), Offset(14, 0.2)]), strich(const Color(0x667E5636), 0.4));
      for (final x in naegel) {
        c.drawCircle(Offset(x, 0), 0.7, Paint()..color = const Color(0xFFC9D3DC));
      }
      c.restore();
    }

    brett(-32, 0.03, const [-14, 14]);
    brett(-25.4, -0.04, const [-14, 14]);
    // Drei Schläge für den letzten Nagel. Der Hammer pendelt, und im richtigen Augenblick trifft er.
    final trifft = n > 0 ? math.max(0.0, 1 - a.seit * 5) : 0.0, holt = fertig ? 0.2 : 0.5 - 0.5 * math.cos((a.pendel + 1) * math.pi), tief = [2.6, 1.7, 0.9, 0.0][n];
    brett(-18.6 + 0.3 * trifft, 0.02, const [14]);
    c.drawLine(Offset(m - 2 - tief, -18.8), Offset(m - 2, -18.8), strich(const Color(0xFFC9D3DC), 0.7));
    c.drawLine(Offset(m - 2 - tief, -19.8), Offset(m - 2 - tief, -17.8), strich(const Color(0xFFC9D3DC), 0.7));
    final hx = -9.0 * holt * (1 - trifft);
    Motel.frank.male(c, Offset(m - 11, 1.6), zeit: t, nickt: -0.02, beugt: 0.05 - 0.06 * holt, hand: Offset(6 + hx, -18.4 - 5 * holt * (1 - trifft)), andere: const Offset(6.4, -13), inDerHand: (c) => c
      ..drawLine(const Offset(0, 1.4), const Offset(0, -5), strich(const Color(0xFF8A5A38), 0.9))
      ..drawRRect(RRect.fromLTRBR(-1.6, -6.4, 2.2, -4.2, const Radius.circular(0.4)), Paint()..color = const Color(0xFF55606C)));
    if (trifft > 0) {
      for (var i = 0; i < 5; i++) {
        final w = 2.2 + 0.45 * i;
        c.drawLine(Offset(m - 3 + 2 * math.cos(w), -19 - 2 * math.sin(w)), Offset(m - 3 + 5 * math.cos(w), -19 - 5 * math.sin(w)), strich(Motel.gelb.withValues(alpha: trifft), 0.6));
      }
    }
    // Du hältst das Brett und siehst dabei immer noch nach oben.
    c
      ..save()
      ..translate(m + (weit ? 35 : 25), 2)
      ..scale(-1, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, nickt: -0.16, hand: const Offset(8, -18.4), andere: const Offset(7.4, -16));
    c.restore();
    blase(c, Offset(m - 8, -30), weit ? zitat(2) : zweizeilig(zitat(2)), sanft(da, 0.4, 0.7) * (1 - sanft(da, 5.6, 6.2)), gross: 3.4, links: !weit ? false : true);
    c.restore();
  }
}
