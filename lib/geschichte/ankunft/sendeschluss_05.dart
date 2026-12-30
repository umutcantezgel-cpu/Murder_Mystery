import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'stand.dart';
import 'villa.dart';

/// Sendeschluss, zehn vor elf: der Schatten einer Mütze, ein Mund, der sehr gründlich zugeht, ein Schrei mit Schluckauf und
/// Marlies in vollem Lauf.
class AnkunftDiePost extends Ankunftsbild {
  AnkunftDiePost(super.look);

  static const _hof = 1, _schrei = 2, _lauf = 3;

  @override
  List<String> get atmo => const ['atmo_sendepause', 'atmo_tannenhoehe', 'atmo_sendepause'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, klang: () => Klang.instanz.einmal('szene_falscherbote', laut: 0.8), tat: Tat.halten((l) => l.ankunft_s5_nach, Icons.directions_walk_rounded, dauer: 4.4, ab: 0.8, klang: (n) {
      if (n % 7 == 2) Klang.instanz.spiele('gang_gummi', varianten: 4, laut: 0.3);
      if (n % 7 == 5) Klang.instanz.spiele('gang_leder', varianten: 4, laut: 0.35);
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, klang: () => Klang.instanz.einmal('szene_rufleise', laut: 0.8), tat: Tat.tippen((l) => l.ankunft_s5_raeuspern, Icons.record_voice_over_outlined, mal: 1, ab: 2.6, klang: (_) {
      Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.8);
      Klang.instanz.einmal('szene_mundzu', laut: 0.9, nach: const Duration(milliseconds: 500));
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, klang: () => Klang.instanz.einmal('szene_schluckauf', laut: 0.8, nach: const Duration(milliseconds: 600)), tat: Tat.tippen((l) => l.ankunft_s5_ohren, Icons.hearing_disabled_rounded, mal: 2, ab: 2.4, pause: 0.9, klang: (_) => Klang.instanz.spiele('eigen_deckel', varianten: 1, laut: 0.5))),
    Augenblick(zeile: 3, nach: 2.4, klang: () => Klang.instanz.einmal('szene_marliesrennt', laut: 0.9), tat: Tat.tippen((l) => l.ankunft_s5_platz, Icons.directions_run_rounded, mal: 1, ab: 0.8, klang: (_) => Klang.instanz.spiele('regung_seide', varianten: 2, laut: 0.6))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case 0:
        _maleSchatten(c, b, a);
      case _hof:
        _maleHof(c, b, a);
      default:
        _maleMaske(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Einer, der keiner ist

  void _maleSchatten(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.95), t = a.zeit, p = a.anteil(0), weg = 26 * p, m = b.breit / 2 - weg;
    Sender.flur(c, b, m, an: 0.5);
    for (var i = -2; i < 5; i++) {
      Sender.tuer(c, m + 20 + 40.0 * i, an: 0.5, spalt: i == 1 ? 0.4 : 0);
    }
    // Der Schatten ist immer schon um die Ecke, wenn du kommst: Mütze, Tasche, und sehr viel Hut.
    final sx = b.breit / 2 + (weit ? 26 : 13) + 5 * math.sin(p * 9) + 36 * sanft(a.fertigHer(0), 0.2, 1.4), h = 1.35 + 0.06 * math.sin(t * 5), dunkel = Paint()..color = const Color(0xFF0C161B).withValues(alpha: 0.62);
    c
      ..save()
      ..translate(sx, 0.6)
      ..scale(h, h)
      ..skew(-0.18, 0)
      ..drawPath(Path()..moveTo(-5, 0)..lineTo(-4.4, -13)..quadraticBezierTo(-6, -19, -2.6, -21)..lineTo(2.6, -21)..quadraticBezierTo(6, -19, 4.8, -13)..lineTo(5.4, 0)..lineTo(1.6, 0)..lineTo(0.4, -8)..lineTo(-1.4, 0)..close(), dunkel)
      ..drawCircle(const Offset(0.6, -24), 3.5, dunkel)
      ..drawPath(Path()..moveTo(-3.6, -26)..quadraticBezierTo(-3.2, -30.4, 1, -30)..quadraticBezierTo(4.6, -29.6, 4.4, -26.4)..lineTo(8.4, -25.4)..lineTo(8, -24.6)..lineTo(-3.4, -25)..close(), dunkel)
      ..drawRRect(RRect.fromLTRBR(-9.6, -14, -2.4, -6, const Radius.circular(1)), dunkel)
      ..drawLine(const Offset(-7, -14), const Offset(3, -20.6), strich(const Color(0xAA0C161B), 0.8))
      ..restore();
    c
      ..save()
      ..translate(b.breit / 2 - (weit ? 20 : 15), 2.4);
    _du.male(c, weg: weg, tempo: 0.5 * a.tempo, licht: 0.75, zeit: t, beugt: 0.12, nickt: 0.05, hand: const Offset(5.4, -16.4), andere: const Offset(3, -13));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Die Hoftür

  void _maleHof(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1.05), m = b.breit / 2 + (weit ? 10 : 6), t = a.zeit, f = a.fertigHer(_hof), zu = sanft(f, 0.1, 0.5), ruft = (1 - zu) * math.max(0.0, math.sin(t * 2.2));
    Sender.flur(c, b, m - 34, an: 0.65);
    Sender.tuer(c, m - 38, an: 0.65, schild: 'FUNDUS');
    // Draußen ist es blau und kalt, und jemand antwortet nicht.
    final r = Rect.fromLTRB(m + 5, -36, m + 25, 0.6);
    c.drawRect(r.inflate(1.6).intersect(Rect.fromLTRB(-90, -60, b.breit + 90, 1)), Paint()..color = const Color(0xFF3F6A70));
    c
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF141E38), Color(0xFF4A5E8A)]);
    c
      ..drawPath(Path()..moveTo(r.left, -11)..quadraticBezierTo(m + 13, -16, r.right, -10)..lineTo(r.right, 1)..lineTo(r.left, 1)..close(), Paint()..color = const Color(0xFFB9C7E4))
      ..drawRect(Rect.fromLTRB(m + 18, -20, m + 25, -8), Paint()..color = const Color(0xFF27324E))
      ..drawPath(Path()..moveTo(m + 17, -20)..lineTo(m + 25, -23)..lineTo(m + 25, -20)..close(), Paint()..color = const Color(0xFFDCE4F0));
    for (var i = 0; i < 26; i++) {
      final y = (wuerfel(i) * 38 + t * (6 + 4 * wuerfel(i + 3))) % 38;
      c.drawCircle(Offset(r.left + (wuerfel(i + 7) * 20 + t * 2) % 20, r.top + y), 0.3 + 0.3 * wuerfel(i + 5), Paint()..color = Colors.white.withValues(alpha: 0.85));
    }
    c
      ..restore()
      ..drawPath(Path()..moveTo(r.right, r.top)..lineTo(r.right + 5, r.top - 2)..lineTo(r.right + 5, 3)..lineTo(r.right, 0.6)..close(), Paint()..color = const Color(0xFFB9A878));
    schein(c, Offset(m + 15, -16), 22, const Color(0xFF9FB6E0), 0.35);
    // Bruno ruft, ganz leise. Dann klappt der Mund zu, und die Hand kommt noch davor.
    Sender.bruno.male(c, Offset(m + 1.4, 1.2), zeit: t, links: zu > 0.5, licht: 0.95, beugt: 0.14 * (1 - zu), nickt: 0.02 + 0.1 * zu, hand: zu > 0.5 ? const Offset(3.4, -21.6) : Offset(4.4 + 0.3 * ruft, -21.8), andere: const Offset(2, -12), amKopf: (c) {
      if (zu < 0.5) c.drawOval(Rect.fromCenter(center: const Offset(2.7, 1.5), width: 1.2, height: 0.5 + 1.3 * ruft), Paint()..color = const Color(0xFF4A1C1C));
    });
    for (var i = 0; i < 3; i++) {
      final h = (t * 0.5 + i / 3) % 1;
      schein(c, Offset(m + 7 + 13 * h, -24.6 - 3 * h), 1 + 3 * h, Colors.white, 0.7 * (1 - h) * (1 - zu));
    }
    c
      ..save()
      ..translate(m - (weit ? 30 : 22), 2.6);
    final h = f < 0 ? 0.0 : stoss(f, 0.6);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.2 * h, hand: Offset.lerp(const Offset(3, -12), const Offset(3.4, -20.6), h), andere: const Offset(2, -12));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Ein Schrei mit Schluckauf

  void _maleMaske(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, lauf = a.i == _lauf, b = Villa.naeher(c, b0, weit ? 1.25 : 0.98), m = b.breit / 2 + (weit ? 14 : 10), t = a.zeit, da = a.her(_schrei), n = lauf ? 2 : a.mal, zu = lauf ? 1 - sanft(a.her(_lauf), 0, 0.5) : (n > 0 ? sanft(a.seit, 0, 0.2) : 0.0);
    // Erst der Schrei, dann zweimal hicks.
    final schrei = lauf ? 0.0 : stoss(da - 0.7, 1.1), hick = lauf ? 0.0 : math.max(stoss(da - 2.1, 0.3), math.max(stoss(da - 2.9, 0.3), n > 0 ? stoss(a.seit - 0.4, 0.3) : 0)), auf = lauf ? sanft(a.her(_lauf), 0, 0.25) : 0.0;
    c.translate(0.5 * math.sin(t * 60) * schrei, 0);
    Sender.flur(c, b, m - 20, an: 0.7);
    Sender.tuer(c, m - 40, an: 0.7);
    Sender.tuer(c, m, an: 0.7, schild: 'MASKE', spalt: 0.9, auf: auf, dahinter: (c, r) {
      c.drawRect(r, Paint()..color = const Color(0xFFE9C9A0));
      for (var i = 0; i < 8; i++) {
        c.drawCircle(Offset(r.left + 2 + 3.6 * (i % 4), r.top + 7 + 9.0 * (i ~/ 4)), 0.9, Paint()..color = const Color(0xFFFFFBEA));
      }
    });
    for (var i = 0; i < 9; i++) {
      final w = math.pi * (1.02 + 0.96 * i / 8), l = 10 + 11 * schrei + 6 * hick, o = Offset(m, -17);
      if (schrei < 0.05 && hick < 0.05) break;
      final p = Path()..moveTo(o.dx + 11 * math.cos(w), o.dy + 19 * math.sin(w));
      for (var k = 1; k <= 4; k++) {
        final r = k / 4 * l, q = Offset(math.cos(w), math.sin(w)), s = Offset(-q.dy, q.dx) * (k.isEven ? 1.3 : -1.3) * (schrei > 0.05 ? 1 : 0);
        p.lineTo(o.dx + 11 * q.dx + r * q.dx + s.dx, o.dy + 19 * q.dy + r * q.dy + s.dy);
      }
      c.drawPath(p, strich(Sender.gelb.withValues(alpha: math.min(1, schrei + hick)), 0.9));
    }
    final xDu = m - (weit ? 27 : 21), rennt = a.fertigHer(_lauf), vorbei = lauf && rennt < 0 ? 0.0 : (lauf ? rennt : 0.0);
    // Marlies kommt heraus und ist schon fast wieder weg.
    if (lauf) {
      final da2 = a.her(_lauf), x = m - 4 - 9 * sanft(da2, 0.1, 0.8) - 58 * vorbei, y = 1.6;
      if (x > -30) {
        Sender.marlies.male(c, Offset(x, y), zeit: t, links: true, weg: 40 * da2, tempo: 1, licht: 1, beugt: 0.16, nickt: -0.1, hand: Offset(3 + 3 * math.sin(da2 * 16), -23), andere: Offset(3 - 3 * math.sin(da2 * 16), -24), amKopf: (c) => c.drawOval(Rect.fromCenter(center: const Offset(2.7, 1.5), width: 1.3, height: 1.7), Paint()..color = const Color(0xFF4A1C1C)));
        for (var i = 0; i < 4; i++) {
          c.drawLine(Offset(x + 6 + 2.0 * i, -6 - 4.6 * i), Offset(x + 13 + 2.0 * i, -6 - 4.6 * i), strich(Sender.creme.withValues(alpha: 0.6), 0.5));
        }
      }
      blase(c, Offset(math.max(x, xDu - 6) + (weit ? 0 : 4), -27), weit ? zitat(3) : zweizeilig(zitat(3)), sanft(da2, 0.4, 0.7), gross: 4, links: !weit ? false : x > xDu + 20);
    }
    // Und du drehst dich einmal um dich selbst.
    final dreht = vorbei > 0 ? math.cos(math.min(vorbei / 0.55, 1) * 2 * math.pi) : 1.0;
    c
      ..save()
      ..translate(xDu, 2.8 - 1.8 * stoss(da - 0.7, 0.4) * (lauf ? 0 : 1))
      ..scale(dreht.abs() < 0.12 ? 0.12 : dreht, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.1 * zu, beugt: -0.08 * schrei, augenZu: zu > 0.5, hand: Offset.lerp(const Offset(3, -12), const Offset(1.6, -23), math.max(zu, 0)), andere: Offset.lerp(const Offset(2, -12), const Offset(-1, -23), zu));
    c.restore();
    c.restore();
  }
}
