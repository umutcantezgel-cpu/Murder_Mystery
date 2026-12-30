import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Der fehlende Donnerstag: zu viert durch den Schnee, ein schwarzes Bild im Keller, vier Mal derselbe Gedanke und ein
/// Wächter, der alles grüßt.
class AnkunftDonnerstag extends Ankunftsbild {
  AnkunftDonnerstag(super.look);

  static const _schnee = 0, _keller = 1, _wenden = 2, _doch = 3, _museum = 4;

  @override
  List<String> get atmo => const ['atmo_altstadt_schnee', 'atmo_museum', 'atmo_museum', 'atmo_buero', 'atmo_altstadt_schnee'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 0.9,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g5_stapfen, Icons.directions_walk_rounded, dauer: 7, ab: 0.6, klang: (n) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.55, spuerbar: false)),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.2,
      tat: Tat.wischen((l) => l.ankunft_g5_leuchten, Icons.flashlight_on_outlined, mal: 3, ab: 1, hin: const Rect.fromLTRB(0.5, 0.12, 0.85, 0.5), klang: (n) {
        if (n == 1) Klang.instanz.spiele('pass_licht_an', laut: 0.6);
        if (n == 20) Klang.instanz.einmal('szene_schwarzpapier', laut: 0.6);
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g5_umdrehen, Icons.flip_camera_android_outlined, mal: 2, pause: 1.3, ab: 1.4, klang: (_) => Klang.instanz.einmal('szene_bilddreht', laut: 0.8)),
    ),
    Augenblick(
      zeile: 3,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g5_doch, Icons.lightbulb_outline_rounded, mal: 1, ab: 2, klang: (_) {
        for (var i = 0; i < 4; i++) {
          Klang.instanz.spiele('stift', varianten: 4, laut: 0.4, nach: Duration(milliseconds: 100 + i * 260), spuerbar: i == 0);
        }
      }),
    ),
    Augenblick(
      zeile: 4,
      nach: 3.6,
      tat: Tat.tippen((l) => l.ankunft_g5_klopfen, Icons.front_hand_outlined, mal: 3, pause: 0.45, ab: 1.6, klang: (n) {
        Klang.instanz.spiele('klopfen', varianten: 2, laut: 0.8);
        if (n == 3) Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 900));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  late final _duDrin = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _schnee:
        _stapfen(c, b, a, schmal);
      case _keller || _wenden:
        _dasBild(c, b, a, schmal);
      case _doch:
        _vier(c, b, a, schmal);
      default:
        _tor(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Drei Straßen weiter

  void _stapfen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, weg = 105 * a.weit, m = b.breit * (schmal ? 0.5 : 0.46);
    Winter.himmel(c, b);
    Winter.zeile(c, b, weg * 0.35 + 300, hoch: 46, wand: const Color(0xFF29345A), licht: 0.3, saat: 3);
    c.drawRect(Rect.fromLTRB(-60, -40, b.breit + 60, 1), Paint()..color = const Color(0x4D3B4870));
    Winter.zeile(c, b, weg * 0.8 + 40, hoch: 33, wand: const Color(0xFF38436C), licht: 0.55, saat: 1, nah: 1);
    schnee(c, b, t, flocken: 60, wind: -5 - 9 * a.tempo, tempo: 8);
    Winter.boden(c, b, weg);
    for (var i = -1; i < 5; i++) {
      final x = 22 + i * 58 - weg;
      if (x > -30 && x < b.breit + 30) Winter.laterne(c, Offset(x, 0.6), zeit: t);
    }
    // Vier hintereinander: Can, Fatma, du und vorn Merle mit dem Paket. Jeder tritt in die Spuren des anderen.
    final g = 0.35 + 0.65 * a.tempo, x = [m - 26, m - 11, m + 5, m + 21];
    Winter.spuren(c, b, weg, -10, weg + m + 18, 3);
    void lichtkegel(double x, double y) => c.drawPath(Path()..moveTo(x, y)..lineTo(x + 34, y + 3)..lineTo(x + 30, y + 17)..close(), Paint()..shader = LinearGradient(colors: [const Color(0x59FFF0B8), const Color(0x00FFF0B8)]).createShader(Rect.fromLTWH(x, y, 34, 17)));
    Leute.can.male(c, Offset(x[0], 2.4), zeit: t, weg: weg + 3, tempo: g, licht: 0.62, nickt: 0.1);
    Leute.fatma.male(c, Offset(x[1], 2.4), zeit: t, weg: weg + 8, tempo: g, licht: 0.62, nickt: 0.14);
    c
      ..save()
      ..translate(x[2], 2.4);
    lichtkegel(7, -12.6);
    _du.male(c, weg: weg, tempo: g, licht: 0.66, zeit: t, nickt: 0.08, hand: Offset(5.4, -13 + 0.4 * math.sin(weg * 0.8)), inDerHand: _lampe);
    c.restore();
    Leute.merle.male(c, Offset(x[3], 2.4), zeit: t, weg: weg + 5, tempo: g, licht: 0.66, nickt: 0.12, hand: const Offset(4, -13), andere: const Offset(5, -12.4), inDerHand: _paket);
    // Über allen wippt die Atemwolke.
    for (var i = 0; i < 4; i++) {
      final w = (t * 0.5 + i * 0.27) % 1;
      c.drawCircle(Offset(x[i] + 4.6 + 4 * w, -20.6 - 2.6 * w), 0.7 + 1.5 * w, Paint()..color = Colors.white.withValues(alpha: 0.3 * (1 - w)));
    }
    schnee(c, b, t + 40, flocken: 36, wind: -8 - 12 * a.tempo, tempo: 13);
  }

  static void _lampe(Canvas c) => c
    ..drawRRect(RRect.fromLTRBR(-1.4, -0.6, 1.8, 0.6, const Radius.circular(0.3)), Paint()..color = const Color(0xFF3A4650))
    ..drawRect(const Rect.fromLTRB(1.8, -1, 2.8, 1), Paint()..color = const Color(0xFFFFF0B8));

  /// Das Paket von Marlies, in Zeitung gewickelt und mit Schnur darum.
  static void _paket(Canvas c) {
    c
      ..drawRect(const Rect.fromLTRB(-3.4, -4, 4.4, 2), Paint()..color = const Color(0xFFE8E2D4))
      ..drawRect(const Rect.fromLTRB(-2.8, -3.4, 0.4, -2.4), Paint()..color = const Color(0xFF6A655E));
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(-2.8, -1.6 + i * 0.9), Offset(i.isEven ? 0.2 : -0.4, -1.6 + i * 0.9), strich(const Color(0x806A655E), 0.25));
      c.drawLine(Offset(1.4, -3 + i * 1.1), Offset(3.8, -3 + i * 1.1), strich(const Color(0x806A655E), 0.25));
    }
    c
      ..drawLine(const Offset(0.8, -4), const Offset(0.8, 2), strich(const Color(0xFFA8703A), 0.4))
      ..drawLine(const Offset(-3.4, -1), const Offset(4.4, -1), strich(const Color(0xFFA8703A), 0.4));
  }

  // ------------------------------------------------------------------ Das schwarze Bild

  void _dasBild(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, dreht = a.i == _wenden, w = dreht ? 1.0 : a.weit, g = schmal ? 1.0 : 1.18;
    c
      ..save()
      ..translate(m, 0)
      ..scale(g)
      ..translate(-m, 0);
    // Kellerwand aus altem Ziegel.
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0xFF2E2630));
    for (var r = 0; r < b.hoch / 4 + 1; r++) {
      for (var i = -8; i < b.breit / 9 + 8; i++) {
        final q = wuerfel(r * 91 + i * 7);
        if (q > 0.5) c.drawRect(Rect.fromLTWH(i * 9.0 + (r.isEven ? 0 : 4.5), -r * 4.0 - 3.6, 8.4, 3.4), Paint()..color = mische(const Color(0xFF3A2E36), const Color(0xFF4A3638), q));
      }
    }
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFF4A4148), Color(0xFF1A151C)]);
    // Rohre und ein Regal mit Fundstücken.
    final bx = m + (schmal ? 13 : 24), by = -31.0;
    c
      ..drawLine(Offset(-60, -52), Offset(b.breit + 60, -52), strich(const Color(0xFF5E5860), 2.2))
      ..drawLine(Offset(-60, -52.7), Offset(b.breit + 60, -52.7), strich(const Color(0xFF7E7880), 0.4));
    final lx = bx - 2;
    // Der Lichtkreis: Bis die Taschenlampe es findet, ist da nur ein dunkler Rahmen.
    final hand = a.hand, licht = dreht || w >= 1 ? Offset(lx, by) : (hand != null && a.weit > 0 && a.weit < 1 ? Offset(lx, by) + Offset(16 * math.cos(w * 9), 10 * math.sin(w * 7)) * (1 - w) : Offset(lx - (schmal ? 13 : 26) * (1 - w), by + 17 * (1 - w)));
    final hell = 0.25 + 0.75 * w;
    _rahmen(c, Offset(bx, by), a, dreht, hell);
    // Herr Nachtweih am Wandtelefon, die Mütze gerade, die Lampe in der Hand.
    final nx = m - (schmal ? 17 : 26), tel = Offset(nx + 7, -27);
    c
      ..drawPath(Path()..moveTo(nx + 6.6, -13.6)..lineTo(licht.dx - 9, licht.dy - 11)..lineTo(licht.dx + 3, licht.dy + 15)..close(), Paint()..color = const Color(0xFFFFF0B8).withValues(alpha: 0.13))
      ..drawRRect(RRect.fromLTRBR(tel.dx - 3, tel.dy - 5, tel.dx + 3, tel.dy + 4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF17131A))
      ..drawCircle(tel + const Offset(0, 0.6), 1.9, Paint()..color = const Color(0xFFD9D2C4))
      ..drawCircle(tel + const Offset(0, 0.6), 0.8, Paint()..color = const Color(0xFF17131A));
    for (var i = 0; i < 9; i++) {
      final k = i / 8, p = Offset.lerp(tel + const Offset(-2.6, 4), Offset(nx + 2.4, -20), k)! + Offset(0, 3.4 * math.sin(k * math.pi));
      c.drawCircle(p, 0.42, Paint()..color = const Color(0xFF17131A));
    }
    final redet = dreht && a.her(_wenden) < 4.4;
    Leute.nachtweih.male(
      c,
      Offset(nx, 1.6),
      zeit: t,
      licht: 0.75,
      nickt: redet ? 0.05 * math.sin(t * 4) : 0.06,
      hand: const Offset(5.4, -13.6),
      andere: const Offset(2.4, -22),
      inDerHand: _lampe,
      amKopf: (c) => c
        ..drawLine(const Offset(-0.9, -0.2), const Offset(0.7, 2.9), strich(const Color(0xFF17131A), 0.8))
        ..drawCircle(const Offset(-0.8, -0.2), 0.85, Paint()..color = const Color(0xFF17131A))
        ..drawCircle(const Offset(1, 3), 0.8, Paint()..color = const Color(0xFF17131A)),
    );
    // Und aus dem Hörer kommt ihre Stimme.
    if (redet) {
      for (var i = 0; i < 3; i++) {
        final v = (t * 0.8 + i / 3) % 1;
        c.drawArc(Rect.fromCircle(center: Offset(nx - 0.4, -23.6), radius: 3 + 7 * v), -2.5, 1.2, false, strich(const Color(0xFFFFE3A0).withValues(alpha: 0.7 * (1 - v)), 0.45));
      }
    }
    c.restore();
  }

  void _rahmen(Canvas c, Offset o, Ankunftsstand a, bool dreht, double hell) {
    final f = dreht && a.mal > 0 ? sanft(a.seit, 0, 0.9) : 1.0, halb = f < 0.5, winkel = math.pi * f, hinten = dreht && (a.mal == 1 ? !halb : a.mal == 2 && halb), breit = f < 1 ? math.max(0.06, math.cos(winkel).abs()) : 1.0;
    if (hell > 0.6) schein(c, o, 27, const Color(0xFFFFF0B8), 0.34 * (hell - 0.6) / 0.4);
    c
      ..drawCircle(o + const Offset(0, -19), 0.6, Paint()..color = const Color(0xFF9AA0A8))
      ..drawPath(Path()..moveTo(o.dx - 5 * breit, o.dy - 13)..lineTo(o.dx, o.dy - 19)..lineTo(o.dx + 5 * breit, o.dy - 13), strich(const Color(0xFF8A8078), 0.35))
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(breit, 1);
    if (hinten) {
      // Von hinten: Holz, Packpapier, zwei Nägel. Die interessiert ja keinen.
      c
        ..drawRect(const Rect.fromLTRB(-11, -13.4, 11, 13.4), Paint()..color = const Color(0xFF8A6238))
        ..drawRect(const Rect.fromLTRB(-9, -11.4, 9, 11.4), Paint()..color = const Color(0xFFB98F5E))
        ..drawLine(const Offset(-9, -11.4), const Offset(-4, -7), strich(const Color(0xFF9A7446), 0.4))
        ..drawLine(const Offset(9, 11.4), const Offset(3, 6), strich(const Color(0xFF9A7446), 0.4));
      for (final e in const [Offset(-9, -11.4), Offset(9, -11.4), Offset(-9, 11.4), Offset(9, 11.4)]) {
        c.drawCircle(e, 0.6, Paint()..color = const Color(0xFF5A6068));
      }
    } else {
      final gold = mische(const Color(0xFF4A3A2A), const Color(0xFFC79A4C), hell);
      c
        ..drawRect(const Rect.fromLTRB(-11, -13.4, 11, 13.4), Paint()..color = gold)
        ..drawRect(const Rect.fromLTRB(-10, -12.4, 10, 12.4), strich(mische(gold, Colors.black, 0.3), 0.5))
        ..drawRect(const Rect.fromLTRB(-8.6, -11, 8.6, 11), Paint()..color = mische(const Color(0xFF3A343C), const Color(0xFFE8DCC2), hell))
        ..drawOval(const Rect.fromLTRB(-6.6, -9.4, 6.6, 9.4), Paint()..color = const Color(0xFF120F16))
        ..drawPath(Path()..moveTo(-4.6, -5)..quadraticBezierTo(-2.6, -8, 0.6, -8.2), strich(Colors.white.withValues(alpha: 0.22 * hell), 0.5));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Vier Leute, ein Gedanke

  void _vier(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_doch), f = a.mal > 0 ? a.seit : -1.0, g = schmal ? 1.0 : 1.24, x = schmal ? 0.92 : 1.0;
    c
      ..save()
      ..translate(m, 1)
      ..scale(g)
      ..translate(-m, 0);
    Haus.buero(c, b, m, hell: 0.62);
    // Die Teeküche: ein Brett mit Tassen, der Kessel, der gleich pfeift.
    c.drawRect(Rect.fromLTRB(m - 24, -39, m + 24, -37.8), Paint()..color = const Color(0xFF6D4636));
    const bunt = [Color(0xFFB5533C), Color(0xFF3F6B8A), Color(0xFFC79A3C), Color(0xFF5E8A5A), Color(0xFF7A5C8A)];
    for (var i = 0; i < 8; i++) {
      Haus.tasse(c, Offset(m - 20 + i * 5.7, -39), mische(bunt[i % 5], const Color(0xFF6A5A50), 0.2), g: 1);
    }
    c
      ..drawRect(Rect.fromLTRB(m - 9, -13.4, m + 9, 0.8), Paint()..color = const Color(0xFFDDD6C6))
      ..drawRect(Rect.fromLTRB(m - 10, -14.4, m + 10, -13), Paint()..color = const Color(0xFF3A3640))
      ..drawRect(Rect.fromLTRB(m - 6.4, -10, m + 6.4, -2), strich(const Color(0xFFA8A090), 0.6))
      ..drawPath(Path()..moveTo(m - 4, -14.4)..quadraticBezierTo(m - 4.4, -20.4, m, -20.6)..quadraticBezierTo(m + 4.4, -20.4, m + 4, -14.4)..close(), Paint()..color = const Color(0xFFC0503C))
      ..drawPath(Path()..moveTo(m + 3.4, -17)..lineTo(m + 6.6, -19.6)..lineTo(m + 7, -18.8)..lineTo(m + 3.8, -15.4)..close(), Paint()..color = const Color(0xFFA8412F))
      ..drawArc(Rect.fromLTRB(m - 3, -24, m + 3, -18.6), math.pi, math.pi, false, strich(const Color(0xFF3A2A24), 0.7));
    for (var i = 0; i < 3; i++) {
      final w = (t * 0.6 + i / 3) % 1;
      c.drawCircle(Offset(m + 7 + 5 * w, -20 - 9 * w), 0.8 + 2 * w, Paint()..color = Colors.white.withValues(alpha: 0.34 * (1 - w)));
    }
    Haus.lampe(c, b, m, -b.hoch * 0.8 / g, an: 0.7);
    // Blicke wandern reihum, bis alle vier dasselbe denken.
    final wer = her < 0.8 ? -1 : ((her - 0.8) / 0.55).floor();
    double nick(int i) => f >= 0 ? 0.16 * stoss(f - 0.1 - i * 0.26, 0.42) - 0.02 : (wer % 4 == i ? -0.1 : 0.05);
    Leute.fatma.male(c, Offset(m - 24.6 * x, 1.4), zeit: t, nickt: nick(0));
    c
      ..save()
      ..translate(m - 12.6 * x, 2.6);
    _duDrin.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: nick(1), hand: const Offset(5, -14), inDerHand: (c) => Haus.tasse(c, const Offset(1.4, 1.4), const Color(0xFFD6437F), g: 1.2, dampf: 0.8, zeit: t));
    c.restore();
    Leute.merle.male(c, Offset(m + 12.6 * x, 2.6), zeit: t, links: true, nickt: nick(2), hand: const Offset(5, -14), inDerHand: (c) => Haus.tasse(c, const Offset(1.4, 1.4), const Color(0xFF3F7A56), g: 1.2, dampf: 0.8, zeit: t + 2));
    Leute.can.male(c, Offset(m + 24.6 * x, 1.4), zeit: t, links: true, nickt: nick(3));
    if (f >= 0) {
      final o = [Offset(m - 23 * x, -26), Offset(m - 11 * x, -33), Offset(m + 11 * x, schmal ? -41 : -38.5), Offset(m + 23 * x, -26)];
      for (var i = 0; i < 4; i++) {
        blase(c, o[i], l.ankunft_g5_doch, sanft(f, 0.1 + i * 0.26, 0.34 + i * 0.26), gross: 2.9, links: i > 1);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Das Museum am Markt

  void _tor(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * (schmal ? 0.62 : 0.6), her = a.her(_museum), f = a.fertigHer(_museum), auf = f < 0 ? 0.0 : sanft(f, 0.9, 1.8), da = f < 0 ? 0.0 : sanft(f, 1.7, 2.3);
    Winter.himmel(c, b);
    Winter.zeile(c, b, 210, hoch: 30, wand: const Color(0xFF29345A), licht: 0.25, saat: 5);
    schnee(c, b, t, flocken: 60, wind: -4, tempo: 7);
    // Ein kleiner Tempel aus gelbem Stein, mit einer Schneemütze auf dem Giebel.
    const stein = Color(0xFF8A7F86), dunkel = Color(0xFF5E566A), licht = Color(0xFFA89CA0);
    final br = schmal ? 26.0 : 34.0;
    c
      ..drawRect(Rect.fromLTRB(m - br, -44, m + br, 0), Paint()..color = dunkel)
      ..drawRect(Rect.fromLTRB(m - br - 2.4, -47, m + br + 2.4, -42.6), Paint()..color = stein)
      ..drawPath(Path()..moveTo(m - br - 3.4, -47)..lineTo(m, -61)..lineTo(m + br + 3.4, -47)..close(), Paint()..color = stein)
      ..drawPath(Path()..moveTo(m - br + 4, -48.6)..lineTo(m, -58.6)..lineTo(m + br - 4, -48.6)..close(), Paint()..color = dunkel)
      ..drawCircle(Offset(m, -52), 2.6, Paint()..color = const Color(0xFFFFE2A0))
      ..drawLine(Offset(m, -52), Offset(m, -53.8), strich(const Color(0xFF3A3040), 0.4))
      ..drawLine(Offset(m, -52), Offset(m - 1, -53), strich(const Color(0xFF3A3040), 0.4))
      ..drawPath(Path()..moveTo(m - br - 5, -46.6)..lineTo(m, -63.4)..lineTo(m + br + 5, -46.6)..lineTo(m + br + 2.6, -46.6)..lineTo(m, -60.4)..lineTo(m - br - 2.6, -46.6)..close(), Paint()..color = Winter.weiss);
    schreibe(c, l.ankunft_g5_museum, Offset(m, -44.8), gross: 3, farbe: const Color(0xFFF1E6D2), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1), breite: 60);
    for (final dx in [-br + 3.4, -br * 0.44, br * 0.44, br - 3.4]) {
      c
        ..drawRect(Rect.fromLTRB(m + dx - 2.6, -42.6, m + dx + 2.6, 0), Paint()..color = stein)
        ..drawRect(Rect.fromLTRB(m + dx - 1.8, -42.6, m + dx - 0.4, 0), Paint()..color = licht)
        ..drawRect(Rect.fromLTRB(m + dx - 3.4, -42.6, m + dx + 3.4, -40.6), Paint()..color = licht);
    }
    // Die Tür, zwei Flügel, und dahinter brennt Licht.
    final tuer = Rect.fromLTRB(m - 7.4, -31, m + 7.4, -3);
    c
      ..drawRect(tuer.inflate(1.4), Paint()..color = const Color(0xFF2B2434))
      ..drawRect(tuer, Paint()..color = mische(const Color(0xFF1B1624), const Color(0xFFFFCB78), auf));
    if (auf > 0) schein(c, Offset(m, -16), 40, const Color(0xFFFFD489), 0.42 * auf);
    if (da > 0) {
      Leute.nachtweih.male(c, Offset(m + 1, -3), zeit: t, links: true, nickt: 0.2 * stoss(f - 2.3, 0.7), beugt: 0.14 * stoss(f - 2.3, 0.7), licht: da, hand: const Offset(6, -17), inDerHand: (c) {
        schein(c, const Offset(0.4, 2.6), 9, const Color(0xFFFFD489), 0.6);
        c
          ..drawRect(const Rect.fromLTRB(-1, 1, 1.8, 4.6), Paint()..color = const Color(0xFFFFE9A8))
          ..drawRect(const Rect.fromLTRB(-1.4, 0.4, 2.2, 1.2), Paint()..color = const Color(0xFF3A3040))
          ..drawRect(const Rect.fromLTRB(-1.4, 4.4, 2.2, 5.2), Paint()..color = const Color(0xFF3A3040));
      });
    }
    for (final s in const [-1.0, 1.0]) {
      final w = 7.4 * (1 - 0.8 * auf), x = s < 0 ? m - 7.4 : m + 7.4 - w;
      c
        ..drawRect(Rect.fromLTWH(x, -31, w, 28), Paint()..color = const Color(0xFF5A3630))
        ..drawRect(Rect.fromLTWH(x + w * 0.16, -28.6, w * 0.68, 10), strich(const Color(0xFF3A2220), 0.5))
        ..drawRect(Rect.fromLTWH(x + w * 0.16, -16, w * 0.68, 10), strich(const Color(0xFF3A2220), 0.5))
        ..drawCircle(Offset(s < 0 ? x + w * 0.86 : x + w * 0.14, -16.8), 0.6, Paint()..color = const Color(0xFFD7AE5C));
    }
    // Drei Stufen, frisch verschneit.
    for (var i = 0; i < 3; i++) {
      c
        ..drawRect(Rect.fromLTRB(m - br - 2 - i * 2.4, -3.0 + i, m + br + 2 + i * 2.4, -2 + i + 0.2), Paint()..color = mische(stein, Colors.black, 0.1 * i))
        ..drawRect(Rect.fromLTRB(m - br - 2 - i * 2.4, -3.2 + i, m + br + 2 + i * 2.4, -2.7 + i), Paint()..color = Winter.weiss);
    }
    Winter.boden(c, b, 0);
    if (auf > 0) c.drawPath(Path()..moveTo(m - 6, 0)..lineTo(m + 6, 0)..lineTo(m + 14, 9)..lineTo(m - 22, 9)..close(), Paint()..color = const Color(0xFFFFD489).withValues(alpha: 0.34 * auf));
    if (!schmal) Winter.laterne(c, Offset(m - br - 24, 0.8), zeit: t);

    // Ihr kommt an. Merle hält das Paket, du klopfst.
    final kommt = sanft(her, 0, 1.5), x0 = -20 * (1 - kommt), geh = kommt < 1 ? 0.8 : 0.0, klopft = f < 0 || f < 0.4 ? stoss(a.seit, 0.3) : 0.0, vor = schmal ? 12.0 : 13.0;
    void mensch(Mensch p, double x, double y, {Offset? hand, Offset? andere, void Function(Canvas c)? halt}) => p.male(c, Offset(m - x + x0, y), zeit: t, weg: 20 * kommt, tempo: geh, licht: 0.62 + 0.38 * auf, nickt: f > 1.7 ? -0.06 : 0.02, hand: hand, andere: andere, inDerHand: halt);
    mensch(Leute.can, vor + (schmal ? 25.5 : 41), 2.8);
    mensch(Leute.fatma, vor + (schmal ? 18 : 28), 2.4);
    mensch(Leute.merle, vor + (schmal ? 9.5 : 14.5), 3, hand: const Offset(4, -13), andere: const Offset(5, -12.4), halt: _paket);
    c
      ..save()
      ..translate(m - vor + x0 + 2 * (1 - auf) - 2 * auf, 0.6);
    _du.male(c, weg: 20 * kommt, tempo: geh, licht: 0.7 + 0.3 * auf, zeit: t, nickt: f > 1.7 ? -0.06 : 0, hand: f > 0.6 ? null : Offset(5 + 2.4 * klopft, -20));
    c.restore();
    blase(c, Offset(m - 2.4, -30), l.ankunft_g5_gruss, sanft(f, 2.4, 2.8), gross: schmal ? 3 : 3.6, links: true);
    schnee(c, b, t + 40, flocken: 34, wind: -6, tempo: 11);
  }
}
