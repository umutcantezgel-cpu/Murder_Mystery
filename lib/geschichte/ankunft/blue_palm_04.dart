import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'motel.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, halb drei: Wasser in der Waschküche, vierzig Schwäne aus Handtüchern und ein Heft, dessen Tinte davonläuft.
class AnkunftSchwaene extends Ankunftsbild {
  AnkunftSchwaene(super.look);

  static const _schwan = 1, _tasche = 2;

  @override
  List<String> get atmo => const ['atmo_hurrikan'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, klang: () => Klang.instanz.einmal('szene_waschkueche', laut: 0.8), tat: Tat.halten((l) => l.ankunft_bp4_waten, Icons.water_rounded, dauer: 4.6, ab: 1, klang: (n) {
      if (n % 6 == 2) Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.4);
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp4_anstupsen, Icons.touch_app_outlined, mal: 3, ab: 2.6, pause: 0.8, klang: (_) => Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.25))),
    Augenblick(zeile: 2, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_bp4_angeln, Icons.phishing_rounded, richtung: AxisDirection.left, dauer: 2.2, weg: 0.55, ab: 1.6, klang: (n) {
      if (n % 9 == 4) Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.35);
      if (n == 20) Klang.instanz.einmal('szene_tintelaeuft', laut: 0.9, nach: const Duration(milliseconds: 200));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _schwan:
        _maleSchwan(c, b, a);
      case _tasche:
        _maleTasche(c, b, a);
      default:
        _maleKueche(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Das Wasser im Vordergrund; [y] ist die Oberfläche.
  static void _wasser(Canvas c, Buehne b, double y, double t, {double wie = 0.55}) {
    final p = Path()..moveTo(-3, y);
    for (var x = -3.0; x <= b.breit + 4; x += 3) {
      p.lineTo(x, y + 0.5 * math.sin(x * 0.25 + t * 1.8));
    }
    p
      ..lineTo(b.breit + 4, b.tief + 2)
      ..lineTo(-3, b.tief + 2)
      ..close();
    c
      ..drawPath(p, Paint()..color = const Color(0xFF2F8FA0).withValues(alpha: wie))
      ..save()
      ..clipPath(p);
    for (var i = 0; i < 26; i++) {
      final q = y + 1.6 + (b.tief - y) * wuerfel(i + 3), x = (wuerfel(i) * (b.breit + 20) + t * 1.4) % (b.breit + 20) - 10, w = 4 + 7 * wuerfel(i + 8);
      c.drawPath(Path()..moveTo(x, q)..quadraticBezierTo(x + w / 2, q - 0.8, x + w, q), strich(Colors.white.withValues(alpha: 0.28), 0.4));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Vierzig gefaltete Schwäne

  void _maleKueche(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.92), m = b.breit / 2 + (weit ? 8 : 5), t = a.zeit, p = a.anteil(0), f = a.fertigHer(0);
    Motel.waschkueche(c, b, m, t);
    Motel.maschine(c, Offset(m - 9, 1), t, wasche: Motel.gelb);
    Motel.maschine(c, Offset(m + 9, 1), t, laeuft: true);
    if (weit) Motel.maschine(c, Offset(m + 27, 1), t, wasche: Motel.tuerkis);
    // Dottie, oben, mit den Schuhen in der Hand.
    Motel.dottie.male(c, Offset(m - 9, -18), zeit: t, links: true, nickt: 0.16, hand: const Offset(4.8, -13.4), andere: Offset(5.4, -18 + 0.4 * math.sin(t * 2)), schatten: false, inDerAnderen: (c) {
      for (final x in const [-0.6, 1.6]) {
        c.drawPath(Path()..moveTo(x - 0.8, 0.4)..lineTo(x + 0.8, 0.4)..lineTo(x + 0.9, 2.4)..lineTo(x + 2.6, 3.4)..lineTo(x - 0.8, 3.6)..close(), Paint()..color = const Color(0xFF6A5A8A));
      }
    });
    // Die Schwäne ziehen im Kreis. Wer hineinwatet, wird umrundet.
    final dx = m - (weit ? 62 : 38) + (weit ? 27 : 18) * p, mx = m - 2, my = 11.0, alle = <(double, void Function())>[];
    for (var i = 0; i < 40; i++) {
      final ring = i % 3, w = i / 40 * 2 * math.pi + t * 0.22 * (1 + 0.12 * ring), rx = (weit ? 58.0 : 27.0) * (0.55 + 0.24 * ring), ry = 3.4 + 2.6 * ring, x = mx + rx * math.cos(w), y = my + ry * math.sin(w), g = 0.42 + 0.035 * (y - my + 8), aus = math.exp(-math.pow((x - dx) / 9, 2)) * (y > 6 ? 1 : 0.4);
      alle.add((y, () => Motel.schwan(c, Offset(x, y + 2.4 * aus), g: g, links: math.sin(w) > 0, neigt: 0.06 * math.sin(t * 2 + i))));
    }
    alle.sort((x, y) => x.$1.compareTo(y.$1));
    _wasser(c, b, -1.4, t);
    var gemalt = false;
    void dich() {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(-10, -60, b.breit + 10, 5.4))
        ..translate(dx, 9);
      _du.male(c, weg: 27 * p, tempo: 0.4 * a.tempo, licht: 0.95, zeit: t, schatten: false, beugt: 0.04, nickt: 0.06 + (f > 0 ? 0.08 : 0), hand: const Offset(5, -17), andere: const Offset(-3, -17));
      c
        ..restore()
        ..drawOval(Rect.fromLTRB(dx - 6 - math.sin(t * 3), 4.2, dx + 6 + math.sin(t * 3), 6.4), strich(Colors.white.withValues(alpha: 0.6), 0.4));
      gemalt = true;
    }

    for (final (y, zeichne) in alle) {
      if (!gemalt && y > 6) dich();
      zeichne();
    }
    if (!gemalt) dich();
    c.restore();
  }

  // ------------------------------------------------------------------ Das erste Mal, dass sie schwimmen

  void _maleSchwan(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1.05), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.her(_schwan), stups = n > 0 ? math.sin(a.seit * 6) * math.exp(-a.seit * 2.2) : 0.0;
    Motel.waschkueche(c, b, m, t);
    // Dottie von nahem. Sie weiß nicht, ob sie weinen soll. Eine Träne hat sich schon entschieden.
    final dx = m + (weit ? 22 : 15);
    c.drawRect(Rect.fromLTRB(dx - 14, -9, dx + 40, 3), Paint()..color = const Color(0xFFE8E4DC));
    Motel.dottie.male(c, Offset(dx, -8.6), zeit: t, links: true, nickt: 0.2, beugt: 0.06, schatten: false, hand: Offset.lerp(const Offset(4, -13), const Offset(3.4, -21.4), sanft(da, 1.4, 2.2)), andere: const Offset(3, -12.6), inDerHand: da > 1.4 ? (c) => c.drawPath(Path()..moveTo(-1, -1)..lineTo(2.4, -0.6)..lineTo(1.8, 3.4)..lineTo(-0.8, 3)..close(), Paint()..color = Colors.white) : null, amKopf: (c) {
      final h = (t * 0.4) % 1;
      if (da > 1) c.drawOval(Rect.fromCenter(center: Offset(2.3, 0.2 + 2.6 * h), width: 0.5, height: 0.8), Paint()..color = const Color(0xFFBFE2EE).withValues(alpha: 1 - h));
    });
    blase(c, Offset(dx - 5, -32), weit ? zitat(1) : zweizeilig(zitat(1)), sanft(da, 0.5, 0.8) * (1 - sanft(da, 5.4, 6)), gross: weit ? 3.2 : 2.9, links: true);
    for (var i = 0; i < 7; i++) {
      final x = (weit ? b.breit : 90) * ((i * 0.17 + t * 0.008) % 1) - 4;
      Motel.schwan(c, Offset(x, 2 + 1.2 * (i % 2) + 0.3 * math.sin(t * 2 + i)), g: 0.6, neigt: 0.05 * math.sin(t * 1.6 + i));
    }
    _wasser(c, b, 3.4, t);
    // Einer schwimmt ganz vorn. Er lässt sich anstupsen und behält dabei die Haltung.
    final sx = m - (weit ? 20 : 11) + 3.4 * n - 2.4 * (n > 0 ? 1 - sanft(a.seit, 0, 0.9) : 0), y = 12 + 0.4 * math.sin(t * 1.8);
    for (var i = 0; i < 3; i++) {
      final h = ((n > 0 && a.seit < 2 ? a.seit : t * 0.4) * 0.6 + i / 3) % 1;
      c.drawOval(Rect.fromCenter(center: Offset(sx, y + 0.6), width: 18 + 26 * h, height: 3 + 5 * h), strich(Colors.white.withValues(alpha: 0.5 * (1 - h)), 0.4));
    }
    Motel.schwan(c, Offset(sx, y), g: 2, neigt: 0.22 * stups);
    final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), ran = n > 0 ? stoss(a.seit, 0.5) : 0.0, o = Offset(sx - 20 + 5 * ran, y - 5);
    c
      ..drawLine(o + const Offset(-10, 4), o + const Offset(-44, 18), strich(mantel, 9))
      ..drawOval(Rect.fromCenter(center: o + const Offset(-6, 2), width: 9.4, height: 7.6), Paint()..color = haut)
      ..drawLine(o + const Offset(-4, 0.6), o, strich(haut, 2.6))
      ..restore();
  }

  // ------------------------------------------------------------------ Die Tinte läuft heraus wie ein Refrain

  void _maleTasche(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.95), m = b.breit / 2, t = a.zeit, p = a.anteil(_tasche);
    // Von oben auf das Wasser: Schwäne, die ausweichen, und mittendrin eine offene Tasche.
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), const [Color(0xFF3F9AA8), Color(0xFF22707F)]);
    for (var i = 0; i < 40; i++) {
      final x = b.breit * wuerfel(i), y = -b.hoch + (b.hoch + b.tief) * wuerfel(i + 60), w = 4 + 8 * wuerfel(i + 8);
      c.drawPath(Path()..moveTo(x, y + math.sin(t + i) * 0.6)..quadraticBezierTo(x + w / 2, y - 1 + math.sin(t + i) * 0.6, x + w, y + math.sin(t + i) * 0.6), strich(Colors.white.withValues(alpha: 0.22), 0.5));
    }
    final x = m + (weit ? 26 : 15) * (1 - p) - 2 * p, y = -20 + 1.2 * math.sin(t * 1.3), dreht = 0.12 * math.sin(t * 0.9) + 0.2 * (1 - p);
    // Aus dem Heft laufen fünf Linien davon, und auf ihnen ein paar Noten.
    for (var i = 0; i < 5; i++) {
      final wellen = [for (var k = 0; k <= 14; k++) Offset(x - 1 + (b.breit - x + 12) * k / 14, y - 8 + 2.6 * i + (1 + k * 0.34) * math.sin(k * 0.7 - t * 1.4) + (i - 2) * k * 0.22)];
      c.drawPath(glatt(wellen), strich(const Color(0xFF1C2C6A).withValues(alpha: 0.62), 0.6 + 0.12 * math.sin(t + i)));
    }
    for (var i = 0; i < 5; i++) {
      final h = (t * 0.07 + i / 5) % 1, k = h * 14;
      Villa.note(c, Offset(x + 8 + (b.breit - x + 4) * h, y - 4 + (1 + k * 0.34) * math.sin(k * 0.7 - t * 1.4)), math.sin(h * math.pi), g: 1.7, winkel: 0.3 * math.sin(t + i), paar: i.isOdd);
    }
    c
      ..save()
      ..translate(x, y)
      ..rotate(dreht)
      ..drawRRect(RRect.fromLTRBR(-17, -10, 17, 13, const Radius.circular(4)), Paint()..color = const Color(0x33101A30))
      ..drawRRect(RRect.fromLTRBR(-16, -12, 16, 11, const Radius.circular(4)), Paint()..color = const Color(0xFF7A4A34))
      ..drawRRect(RRect.fromLTRBR(-13.6, -9.4, 13.6, 8.4, const Radius.circular(3)), Paint()..color = const Color(0xFF2B1B22))
      ..drawPath(Path()..moveTo(-15, -10)..quadraticBezierTo(0, -17, 15, -10), strich(const Color(0xFF5E3626), 1.6))
      ..drawPath(Path()..moveTo(-15, 9)..quadraticBezierTo(0, 16, 15, 9), strich(const Color(0xFF5E3626), 1.6));
    // Darin ein zerknittertes Hemd, obenauf das Heft.
    c
      ..drawPath(glatt(const [Offset(-12, 6), Offset(-10, -5), Offset(-2, -8), Offset(8, -7), Offset(12, 2), Offset(9, 7), Offset(-6, 7.6)])..close(), Paint()..color = const Color(0xFFE07A5A))
      ..save()
      ..rotate(-0.14)
      ..drawRect(const Rect.fromLTRB(-8, -7, 9, 5), Paint()..color = const Color(0xFFFBF3DC))
      ..drawLine(const Offset(0.5, -7), const Offset(0.5, 5), strich(const Color(0x55301828), 0.4));
    for (var i = 0; i < 5; i++) {
      for (final s in const [-7.0, 1.6]) {
        c.drawPath(glatt([for (var k = 0; k <= 5; k++) Offset(s + 1.2 * k, -5 + 2 * i + 0.4 * math.sin(k * 2 + t * 2 + i))]), strich(const Color(0xFF1C2C6A).withValues(alpha: 0.7), 0.5));
      }
    }
    c
      ..restore()
      ..restore();
    for (var i = 0; i < 8; i++) {
      final w = i * 0.785 + 0.3, r = Offset((weit ? 44 : 25) + 5 * wuerfel(i), 22 + 5 * wuerfel(i + 4)), o = Offset(m + r.dx * math.cos(w + t * 0.05), -18 + r.dy * math.sin(w + t * 0.05));
      Motel.schwan(c, o, g: 0.95, links: math.cos(w) > 0, neigt: 0.06 * math.sin(t * 2 + i));
    }
    // Von links kommt dein Besenstiel und holt sie heran.
    final hx = x - 15;
    c
      ..drawLine(Offset(hx - 80, 24), Offset(hx, y + 4), strich(const Color(0xFFB98A54), 2))
      ..drawPath(Path()..moveTo(hx, y + 4)..quadraticBezierTo(hx + 5, y + 2, hx + 3.4, y - 3), strich(const Color(0xFFC9D3DC), 1.4))
      ..restore();
  }
}
