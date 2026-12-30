import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'motel.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, fünf nach drei: eine Hand, die niemand nimmt, ein Stiefel, den alle gleichzeitig sehen, und ein wahrer Satz, der
/// unbemerkt vorbeigeht.
class AnkunftPfefferminz extends Ankunftsbild {
  AnkunftPfefferminz(super.look);

  static const _stiefel = 1, _satz = 2;

  @override
  List<String> get atmo => const ['atmo_hurrikan', 'atmo_hurrikan', 'atmo_neon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, tat: Tat.halten((l) => l.ankunft_bp5_abwarten, Icons.hourglass_empty_rounded, dauer: 4.4, ab: 1, klang: (n) {
      if (n % 6 == 3) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.5);
    })),
    Augenblick(zeile: 1, nach: 2, tat: Tat.tippen((l) => l.ankunft_bp5_hinsehen, Icons.visibility_outlined, mal: 1, ab: 1.4, klang: (_) => Klang.instanz.einmal('szene_allesehen', laut: 0.9))),
    Augenblick(zeile: 2, nach: 2.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp5_abwinken, Icons.do_not_disturb_on_outlined, mal: 1, ab: 3, klang: (_) {
      Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.4);
      Klang.instanz.einmal('szene_ueberhoert', laut: 0.9, nach: const Duration(milliseconds: 500));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    if (a.i == _satz) {
      _maleSatz(c, b, a);
    } else {
      _maleTuer(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Dale lächelt. [wie] 1 heißt mit allen Zähnen, 0 heißt gar nicht mehr.
  static void _laecheln(Canvas c, double wie) {
    if (wie > 0.35) {
      c
        ..drawArc(Rect.fromLTRB(0.6, 0.2, 3.6, 0.8 + 1.6 * wie), 0.1, math.pi - 0.2, true, Paint()..color = const Color(0xFF7A2A2A))
        ..drawRect(Rect.fromLTRB(0.9, 1.3, 3.3, 1.3 + 0.5 * wie), Paint()..color = Colors.white);
    } else {
      c.drawLine(const Offset(1.6, 1.7), Offset(3.2, 1.6 + 0.3 * (1 - wie)), strich(const Color(0xFF7A3A34), 0.4));
    }
  }

  static void _koffer(Canvas c, Offset o, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawOval(const Rect.fromLTRB(-12, -1, 12, 1.4), Paint()..color = const Color(0x55000000))
      // Der Stiefel: schwarz, mit einem schrägen Absatz, und er schaut heraus, als wollte er mit.
      ..save()
      ..translate(3, -11)
      ..rotate(-0.3)
      ..drawPath(Path()..moveTo(-3, 4)..lineTo(-3.2, -7)..quadraticBezierTo(0, -8.6, 3, -7)..lineTo(2.6, 4)..close(), Paint()..color = const Color(0xFF14121A))
      ..drawPath(Path()..moveTo(-3.2, -7)..quadraticBezierTo(0, -8.6, 3, -7)..quadraticBezierTo(0, -5.8, -3.2, -7)..close(), Paint()..color = const Color(0xFF5E3A2A))
      ..drawPath(Path()..moveTo(-1.6, -4)..quadraticBezierTo(0, -2, 1.6, -4), strich(const Color(0xFF4A4454), 0.4))
      ..drawLine(const Offset(-2, -5), const Offset(-1.8, 2), strich(const Color(0xFF3E3848), 0.5))
      ..restore()
      ..drawRRect(RRect.fromLTRBR(-11, -9.6, 11, 0, const Radius.circular(1.2)), Paint()..color = const Color(0xFF7E8C6E))
      ..drawRect(const Rect.fromLTRB(-11, -9.6, 11, -8.4), Paint()..color = const Color(0xFF5E6A50))
      ..drawPath(Path()..moveTo(-11, -9.6)..lineTo(-8, -12.6 - 0.2 * math.sin(t * 3))..lineTo(-1, -12.8)..lineTo(-0.6, -9.6)..close(), Paint()..color = const Color(0xFF8E9C7E))
      ..drawArc(const Rect.fromLTRB(-3, -7, 3, -2), 0, math.pi, false, strich(const Color(0xFF3E4634), 0.9))
      ..drawRect(const Rect.fromLTRB(-9, -9, -7, -6.4), Paint()..color = Motel.gelb)
      ..drawRect(const Rect.fromLTRB(7, -9, 9, -6.4), Paint()..color = Motel.gelb)
      ..restore();
  }

  // ------------------------------------------------------------------ Niemand nimmt sie

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, sieht = a.i == _stiefel, zoom = sieht ? sanft(a.her(_stiefel), 0, 1) : 0.0, b = Villa.naeher(c, b0, (weit ? 1.2 : 0.8) + (weit ? 0.06 : 0.12) * zoom), m = b.breit / 2 + (weit ? 26 : 17), t = a.zeit, p = sieht ? 1.0 : a.anteil(0), f = a.fertigHer(_stiefel), dreht = sieht ? sanft(f, 0, 0.35) : 0.0;
    Motel.diner(c, b, m, t, an: 0.9);
    Motel.fenster(c, Rect.fromLTRB(m - 28, -40, m - 12, -21), t);
    if (weit) Motel.fenster(c, Rect.fromLTRB(m - 66, -40, m - 50, -21), t);
    // Die Tür, und davor ein Lächeln in Pastellmint.
    final r = Rect.fromLTRB(m + 1, -36, m + 20, 0.4);
    c
      ..drawRect(r.inflate(1.5).intersect(Rect.fromLTRB(m - 9, -50, m + 40, 0.4)), Paint()..color = mische(Motel.nacht, Motel.tuerkis, 0.6))
      ..drawRect(r, Paint()..color = Motel.tuerkis)
      ..drawRRect(RRect.fromLTRBR(m + 4, -32, m + 17, -17, const Radius.circular(1)), Paint()..color = const Color(0xFF1D2A48))
      ..drawCircle(Offset(m + 4, -13), 0.9, Paint()..color = Motel.gelb);
    Motel.regen(c, Rect.fromLTRB(m + 4, -32, m + 17, -17), t, zahl: 14);
    _koffer(c, Offset(m + 19, 3.6), t);
    final zittert = 0.5 * p * math.sin(t * 24);
    Motel.dale.male(c, Offset(m + 6, 1.8), zeit: t, links: true, nickt: 0.04 + 0.1 * p, hand: Offset(9.4 - 0.6 * p, -15.6 + 1.6 * p + zittert * 0.3), andere: const Offset(1, -12), amKopf: (c) {
      _laecheln(c, 1 - p * 0.8);
      final h = (t * 0.7) % 1;
      if (p > 0.4) c.drawOval(Rect.fromCenter(center: Offset(0.6, -2 + 3 * h), width: 0.5, height: 0.9), Paint()..color = const Color(0xFFBFE2EE).withValues(alpha: 1 - h));
    });
    // Alle stehen in einer Reihe. Erst sieht jeder woandershin, dann alle dasselbe.
    final leute = [Motel.dottie, Motel.toby, Motel.gus, Motel.viv, Motel.sol], schritt = weit ? 12.6 : 8.6, x0 = m - (weit ? 24 : 20);
    for (final (i, w) in leute.indexed) {
      final x = x0 - schritt * (i + 1) + (weit ? 0 : schritt * 0.4), weg = dreht < 0.5 && i.isOdd && !sieht;
      w.male(c, Offset(x, 0.8 + 0.9 * (i % 2)), zeit: t, links: weg, licht: 0.9, nickt: (i.isEven ? -0.06 : 0.1) * (1 - dreht) + 0.2 * dreht, beugt: 0.09 * dreht, hand: Offset(2 + (i % 3), -12.4), andere: const Offset(1.4, -12));
    }
    c
      ..save()
      ..translate(x0 + (weit ? 1 : 1), 3);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.02 + 0.2 * dreht, beugt: 0.09 * dreht, hand: const Offset(2, -11.8), andere: const Offset(1, -11.6));
    c.restore();
    // Acht Augenpaare, eine Richtung.
    if (dreht > 0) {
      final ziel = Offset(m + 21, -14);
      for (var i = 0; i < 6; i++) {
        final von = Offset(i == 0 ? x0 + 4 : x0 - schritt * i + 4 + (weit ? 0 : schritt * 0.4), -24.0 + 1.2 * (i % 3));
        final q = Offset.lerp(von, ziel, sanft(f, 0.2, 0.6))!;
        for (var k = 0; k < 16; k++) {
          final h = k / 16;
          if (k.isEven) c.drawLine(Offset.lerp(von, q, h)!, Offset.lerp(von, q, h + 0.045)!, strich(Motel.gelb.withValues(alpha: 0.5 * (1 - sanft(f, 1.6, 2.4))), 0.35));
        }
      }
      schein(c, ziel, 15, Motel.gelb, 0.4 * dreht);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Der erste wahre Satz

  void _maleSatz(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.45 : 1.1), m = b.breit / 2, t = a.zeit, da = a.her(_satz), f = a.fertigHer(_satz), winkt = f >= 0 ? stoss(f, 0.9) : 0.0;
    Motel.diner(c, b, m, t, an: 0.8);
    Motel.fenster(c, Rect.fromLTRB(m - 8, -40, m + 8, -21), t);
    final x = m + (weit ? 21 : 14), sx = m - (weit ? 23 : 17);
    _koffer(c, Offset(x + 14, 3.4), t);
    Motel.dale.male(c, Offset(x, 2), zeit: t, links: true, nickt: 0.02, beugt: 0.04 * math.sin(t), hand: Offset(6 + math.sin(t * 3), -17), andere: const Offset(2, -12), amKopf: (c) => _laecheln(c, 0.9));
    // Der Satz leuchtet ein bisschen, wie es wahre Sätze tun. Du siehst gerade auf deine Uhr.
    final o = Offset(x - 5, -30), an = sanft(da, 0.5, 0.8), weg = sanft(f, 0.2, 1.6);
    if (an > 0) {
      for (var i = 0; i < 12; i++) {
        final w = i * math.pi / 6 + t * 0.3, r = 14 + 1.4 * math.sin(t * 3 + i);
        c.drawLine(o + Offset((weit ? -4 : -6) + r * 1.5 * math.cos(w), -9 + r * 0.8 * math.sin(w)), o + Offset((weit ? -4 : -6) + (r + 3) * 1.5 * math.cos(w), -9 + (r + 3) * 0.8 * math.sin(w)), strich(Motel.gelb.withValues(alpha: 0.75 * an * (1 - weg)), 0.7));
      }
      schein(c, o + const Offset(-4, -8), 26, Motel.gelb, 0.35 * an * (1 - weg));
      blase(c, o, weit ? zitat(2) : zweizeilig(zitat(2)), an, gross: 3.6, links: true);
    }
    c
      ..save()
      ..translate(sx, 2.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.2 - 0.14 * winkt, hand: Offset.lerp(const Offset(3.6, -14.6), Offset(7 + 2 * math.sin(f * 16), -19), winkt), andere: const Offset(1.6, -11.8));
    c
      ..restore()
      ..restore();
  }
}
