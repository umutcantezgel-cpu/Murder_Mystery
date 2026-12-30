import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'garten.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, Freitag, halb sieben: ein halber Fladen, der zurückstarrt, acht Brote und eines zu wenig Zeichen,
/// Laternen, die nicken, und zwei Nasen in der Luft.
class AnkunftEinmalInDerMinute extends Ankunftsbild {
  AnkunftEinmalInDerMinute(super.look);

  static const _brote = 1, _wind = 2, _tor = 3;

  @override
  List<String> get atmo => const ['atmo_wueste', 'atmo_wueste', 'atmo_wind', 'atmo_wind'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg6_starren, Icons.visibility_outlined, dauer: 3.8, ab: 1.4, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('ticken', varianten: 1, laut: 0.4);
      if (n == 20) Klang.instanz.spiele('regung_stoff', varianten: 1, laut: 0.4);
    })),
    Augenblick(zeile: 1, nach: 2.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg6_abgehen, Icons.search_rounded, dauer: 4.4, ab: 1, klang: (n) {
      if (n % 2 == 0 && n < 17) Klang.instanz.spiele('hand_teig', varianten: 1, laut: 0.3, tonhoehe: 0.94 + 0.02 * n);
      if (n == 20) Klang.instanz.spiele('aufhorchen', varianten: 1, laut: 0.45);
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_sg6_wind, Icons.air_rounded, dauer: 3, ab: 0.8, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('ding_pendel', varianten: 1, laut: 0.35, tonhoehe: 0.9 + 0.015 * n);
      if (n == 20) Klang.instanz.spiele('ruettel', varianten: 1, laut: 0.4);
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg6_nase, Icons.north_rounded, dauer: 3, ab: 1.2, klang: (n) {
      if (n == 1 || n == 10) Klang.instanz.spiele('eigen_schnief', varianten: 1, laut: 0.45);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _brote:
        _maleBrote(c, b, a);
      case _wind:
        _maleWind(c, b, a);
      case _tor:
        _maleTor(c, b, a);
      default:
        _maleStarren(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Das Holz der Tafel von oben.
  static void _brett(Canvas c, Buehne b, {double y0 = -200}) {
    final o = math.max(-b.hoch - 2, y0);
    verlauf(c, Rect.fromLTRB(-2, o, b.breit + 2, b.tief + 2), const [Color(0xFFC08850), Color(0xFF8E5C36)]);
    for (var i = 0; i < 12; i++) {
      final y = o + 7.6 * i;
      c.drawLine(Offset(-2, y), Offset(b.breit + 2, y + 0.6), strich(const Color(0x55603A20), 0.7));
      for (var k = 0; k < 4; k++) {
        final x = b.breit * wuerfel(i * 7 + k);
        c.drawLine(Offset(x, y + 2 + 4 * wuerfel(i + k * 3)), Offset(x + 12 + 16 * wuerfel(k + i), y + 2.3 + 4 * wuerfel(i + k * 3)), strich(const Color(0x33603A20), 0.5));
      }
    }
  }

  /// Ein Fladen von oben, die Mitte in [o]. [halb] lässt die rechte Hälfte fehlen.
  static void _fladen(Canvas c, Offset o, double r, {bool halb = false, int saat = 0}) {
    final rund = Path();
    for (var i = 0; i <= 24; i++) {
      final w = i / 24 * 2 * math.pi, q = r * (1 + 0.05 * math.sin(w * 3 + saat) + 0.03 * math.sin(w * 7 + saat)), p = Offset(math.cos(w) * q * 1.08, math.sin(w) * q * 0.94);
      i == 0 ? rund.moveTo(p.dx, p.dy) : rund.lineTo(p.dx, p.dy);
    }
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (halb) {
      final riss = Path()..moveTo(-r * 1.4, -r * 1.3)..lineTo(r * 0.42, -r * 1.3);
      for (var i = 0; i <= 9; i++) {
        riss.lineTo(r * (0.38 + (i.isEven ? 0.07 : -0.05)), -r * 1.1 + r * 2.2 * i / 9);
      }
      c
        ..clipPath(riss..lineTo(-r * 1.4, r * 1.3)..close())
        ..drawRect(Rect.fromLTRB(-r * 1.4, -r * 1.2, r, r * 1.2), Paint()..color = const Color(0x00000000));
    }
    c
      ..drawPath(rund.shift(Offset(r * 0.06, r * 0.12)), Paint()..color = const Color(0x55301808))
      ..drawPath(rund, Paint()..color = const Color(0xFFD69A50))
      ..save()
      ..scale(0.9)
      ..drawPath(rund, Paint()..color = const Color(0xFFEFC27E))
      ..restore();
    for (var i = 0; i < 9; i++) {
      final w = wuerfel(i + saat * 9) * 6.28, q = r * 0.76 * math.sqrt(wuerfel(i + 30 + saat));
      c.drawOval(Rect.fromCenter(center: Offset(math.cos(w) * q, math.sin(w) * q * 0.9), width: r * (0.12 + 0.13 * wuerfel(i + 5)), height: r * 0.11), Paint()..color = const Color(0x88B06E30));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Wer zuerst blinzelt

  void _maleStarren(Canvas c, Buehne b, Ankunftsstand a) {
    final weit = b.breit > 100, m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0);
    Wueste.weite(c, b, 0, t, h: 1.7, fels: weit);
    // Dein Gesicht auf der einen Seite. Je länger es dauert, desto röter die Nase und desto kleiner die Augen.
    final gx = weit ? m - 36 : m - 9, gy = weit ? -26.0 : -52.0, zu = f >= 0 ? (f < 0.5 ? stoss(f, 0.5) : 0.0) : 0.34 * p + 0.16 * p * math.sin(t * 13).abs();
    Nachtzug.gesicht(c, Offset(gx, gy), look, t, g: weit ? 1.5 : 1.24, zu: zu, rot: 0.8);
    // Davor die Tafel.
    _brett(c, b, y0: weit ? -9 : -26);
    c.drawRect(Rect.fromLTRB(-2, weit ? -9 : -26, b.breit + 2, weit ? -7.4 : -24.4), Paint()..color = const Color(0xFFDDA870));
    // Der Fladen auf der anderen. Zwei Mandeln, ein rosa Faden, keine Regung.
    final fx = weit ? m + 34 : m + 10, fy = weit ? -17.0 : -16.0, r = weit ? 17.0 : 13.0, sieg = f >= 0.5 ? stoss((f - 0.5) % 1.4, 0.5) : 0.0;
    schein(c, Offset(fx, fy), r * 1.7, const Color(0xFFFFF0C0), 0.4 + 0.3 * p);
    _fladen(c, Offset(fx, fy - 1.4 * sieg), r, halb: true, saat: 4);
    final fo = Offset(fx - r * 0.32, fy - r * 0.12 - 1.4 * sieg);
    c.drawPath(Path()..moveTo(fx + r * 0.34, fy + r * 0.3)..cubicTo(fx + r * 0.7, fy + r * 0.1, fx + r * 0.6, fy + r * 0.7, fx + r * (0.95 + 0.04 * math.sin(t)), fy + r * 0.62), strich(Wueste.rosa, 0.8));
    for (final x in const [-1.0, 1.0]) {
      final o = fo + Offset(x * r * 0.3, 0);
      c
        ..drawOval(Rect.fromCenter(center: o, width: r * 0.3, height: r * 0.4), Paint()..color = const Color(0xFF8A4E26))
        ..drawOval(Rect.fromCenter(center: o + Offset(-r * 0.03, -r * 0.05), width: r * 0.1, height: r * 0.14), Paint()..color = const Color(0xCCFFF4DC));
    }
    c.drawArc(Rect.fromCenter(center: fo + Offset(0, r * (f >= 0.5 ? 0.3 : 0.42)), width: r * 0.4, height: r * (f >= 0.5 ? 0.3 : 0.06)), 0.2, math.pi - 0.4, false, strich(const Color(0xFF8A4E26), 0.7));
    // Zwischen euch knistert es.
    if (f < 0) {
      final von = Offset(gx + (weit ? 20 : 11), gy + (weit ? 3 : 14)), bis = Offset(fx - r * (weit ? 1.1 : 0.7), fy - r * (weit ? 0.2 : 1.1));
      for (var i = 0; i < 7; i++) {
        final q = (i + 0.5 + (t * 1.4) % 1) / 7.5;
        c.drawCircle(Offset.lerp(von, bis, q)!, 0.5 + 0.35 * p, Paint()..color = Colors.white.withValues(alpha: 0.35 + 0.5 * p));
      }
    } else {
      final w = sanft(f, 0.6, 0.9);
      schreibe(c, '0 : 1', Offset(m + (weit ? 0 : 14), weit ? -47 : -38), gross: 8 * math.max(0.01, w), farbe: Wueste.papier, stil: Burg.hand);
    }
  }

  // ------------------------------------------------------------------ Sieben Zeichen

  void _maleBrote(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_brote), f = a.fertigHer(_brote);
    _brett(c, b);
    final wo = [
      for (var i = 0; i < 8; i++) weit ? Offset(m - 57 + (i % 4) * 38, (i < 4 ? -42 : -16) + (i.isOdd ? 2 : 0)) : Offset(m + (i.isEven ? -14 : 14), -63 + (i ~/ 2) * 18.5 + (i.isOdd ? 2 : 0)),
    ], r = weit ? 10.4 : 8.6;
    // Das Licht wandert von einem zum nächsten und bleibt beim letzten stehen.
    final s = math.min(7.0, 7.4 * p), k = math.min(6, s.floor()), licht = Offset.lerp(wo[k], wo[k + 1], sanft(s - k, 0.15, 0.85))!;
    Villa.dunkel(c, b, licht, r * 3, p > 0 || f >= 0 ? 0.5 : 0.35);
    schein(c, licht, r * 2.2, const Color(0xFFFFEFC0), 0.6);
    for (var i = 0; i < 8; i++) {
      final nah = (1 - (licht - wo[i]).distance / (r * 1.6)).clamp(0.0, 1.0), hebt = i == 7 ? 0.0 : 1.4 * nah;
      _fladen(c, wo[i] - Offset(0, hebt), r * (1 + 0.05 * nah), saat: i);
      c
        ..save()
        ..translate(wo[i].dx, wo[i].dy - hebt);
      _zeichen(c, i, r / 10);
      c.restore();
    }
    // Im achten ist nichts. Nur ein rosa Faden hängt heraus.
    final o = wo[7];
    c.drawPath(Path()..moveTo(o.dx + r * 0.7, o.dy + r * 0.3)..cubicTo(o.dx + r, o.dy + r * 0.1, o.dx + r * 0.95, o.dy + r * 0.8, o.dx + r * (1.3 + 0.04 * math.sin(t * 1.4)), o.dy + r * 0.7), strich(Wueste.rosa, 0.8));
    if (f >= 0) {
      final w = Curves.easeOutBack.transform(sanft(f, 0.2, 0.7));
      if (w > 0.02) schreibe(c, '?', o, gross: r * 1.1 * w, farbe: Wueste.rot, stil: Burg.hand);
      c.drawCircle(o, r * (1.18 + 0.04 * math.sin(t * 4)), strich(Wueste.rot.withValues(alpha: 0.9 * sanft(f, 0.2, 0.7)), 0.7));
    }
    c.restore();
  }

  /// Was die Leute in den Teig gedrückt haben, so wie es dasteht: Wem was gehört, sagt einem keiner.
  static void _zeichen(Canvas c, int i, double g) {
    const tief = Color(0xFFA9682E);
    final p = strich(tief, 1);
    c
      ..save()
      ..scale(g);
    switch (i) {
      case 0:
        c.drawCircle(Offset.zero, 3.6, p);
      case 1:
        c
          ..drawOval(const Rect.fromLTRB(-3.4, -2.4, 3.4, 2.8), Paint()..color = const Color(0xFF8E98A4))
          ..drawOval(const Rect.fromLTRB(-2, -1.6, 0.6, -0.2), Paint()..color = const Color(0xFFB9C2CC));
      case 2:
        c
          ..drawLine(const Offset(0, -4.4), const Offset(0, 1.4), strich(tief, 1.3))
          ..drawCircle(const Offset(0, 4), 0.95, Paint()..color = tief);
      case 3:
        c
          ..drawCircle(Offset.zero, 3.6, p)
          ..drawLine(const Offset(-2, -0.6), const Offset(1.8, -0.9), strich(const Color(0x88A9682E), 0.8))
          ..drawLine(const Offset(-1.6, 1), const Offset(2, 0.8), strich(const Color(0x88A9682E), 0.8));
      case 4:
        c
          ..drawCircle(Offset.zero, 3.4, Paint()..color = const Color(0xFF9AA2AC))
          ..drawLine(const Offset(-2.2, -1.2), const Offset(2.2, 1.2), strich(const Color(0xFF5A626C), 0.9));
      case 5:
        c
          ..drawCircle(const Offset(-3.4, 0), 0.95, Paint()..color = tief)
          ..drawCircle(const Offset(-0.8, 0), 0.95, Paint()..color = tief)
          ..drawLine(const Offset(1.4, 0), const Offset(5, 0), strich(tief, 1.3));
      case 6:
        Wueste.knopf(c, Offset.zero, 3.2, const Color(0xFF2E6FB3));
      default:
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Erst eine, dann alle

  void _maleWind(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(_wind), f = a.fertigHer(_wind), h = 1.8 + 1.1 * p;
    Wueste.weite(c, b, 0, t, h: h);
    for (final (i, dx) in (weit ? const [(0, -60.0), (1, -20.0), (2, 22.0), (0, 62.0)] : const [(0, -22.0), (2, 22.0)])) {
      Wueste.zelt(c, m + dx, t * (1 + 2 * p), h: h, an: 0.5, offen: 0.4, farbe: i, sandhoch: 0.6);
    }
    // Das Seil hängt nah vor dir, die Laternen sind groß.
    final n = weit ? 7 : 4, y = weit ? -47.0 : -52.0;
    Wueste.laternen(c, -4, b.breit + 4, y, t, g: weit ? 1.7 : 1.9, abstand: (b.breit + 8) / n, neigt: (i, n) {
      // Die Hand mit dem Wind kommt von links.
      final da = sanft(p * (n + 1.2), i.toDouble(), i + 1.4), schwung = f >= 0 ? 1.2 : 1.0;
      return -da * schwung * (0.34 + 0.24 * math.sin(t * 4.6 - i * 0.55)) + 0.02 * math.sin(t + i);
    });
    Wueste.sand(c, b, 0, h: h);
    // Der Wind selbst: eine Spur, die mitwandert.
    if (p > 0.02) {
      final x = b.breit * p;
      for (var i = 0; i < 5; i++) {
        final yy = -40 + i * 8.0 + 2 * math.sin(t * 2 + i), l = 16 + 8 * wuerfel(i);
        c.drawPath(Path()..moveTo(x - l - 14 * wuerfel(i + 4), yy)..quadraticBezierTo(x - l * 0.5, yy - 3, x, yy)..quadraticBezierTo(x + 5, yy + 2.4, x + 2, yy + 3.6)..quadraticBezierTo(x - 0.4, yy + 3.4, x, yy + 1.8), strich(Colors.white.withValues(alpha: 0.55 * (f >= 0 ? 1 - sanft(f, 0, 0.6) : 1)), 0.7));
      }
    }
    Wueste.sturm(c, b, t * 0.5, 0.3 * p);
    c
      ..save()
      ..translate(m + (weit ? 2 : 0), 6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.16 * p, hand: Offset.lerp(const Offset(3, -11.6), const Offset(2.4, -26.4), sanft(p, 0.5, 0.9)), amKopf: Wueste.nase);
    c.restore();
    c.restore();
  }

  // ------------------------------------------------------------------ Genau wie gestern

  void _maleTor(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.16 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_tor), f = a.fertigHer(_tor);
    Wueste.weite(c, b, 90, t, h: 2.9);
    // Ganz hinten steht schon eine Wand aus Sand und rückt ein kleines Stück näher.
    final wand = Path()..moveTo(-10, 2);
    final hoch = 13 + 8 * p;
    for (var i = 0; i <= 12; i++) {
      wand.lineTo(-10 + (b.breit + 20) * i / 12, -hoch - 4 * math.sin(i * 1.9 + t * 0.4) - 3 * wuerfel(i));
    }
    c.drawPath(glatt([for (var i = 0; i <= 12; i++) Offset(-10 + (b.breit + 20) * i / 12, -hoch - 4 * math.sin(i * 1.9 + t * 0.4) - 3 * wuerfel(i))])..lineTo(b.breit + 10, 2)..lineTo(-10, 2)..close(), Paint()..color = const Color(0xBB9A6A30));
    Wueste.sand(c, b, 90, h: 2.9);
    // Das Lagertor: zwei Pfosten, ein Balken, ein halber Mond aus Holz.
    final tx = m + (weit ? 4 : 2), tw = weit ? 25.0 : 24.0;
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawRect(Rect.fromLTRB(tx + s * tw - 1.6, -36, tx + s * tw + 1.6, 4), Paint()..color = const Color(0xFF6E4630))
        ..drawRect(Rect.fromLTRB(tx + s * tw - 1.6, -36, tx + s * tw - 0.6, 4), Paint()..color = const Color(0xFF8E6040));
    }
    c
      ..drawRect(Rect.fromLTRB(tx - tw - 4, -38.4, tx + tw + 4, -35.4), Paint()..color = const Color(0xFF7E5236))
      ..save()
      ..translate(tx, -36.6)
      ..rotate(0.05 * (1 + p) * math.sin(t * 2.4))
      ..drawLine(const Offset(-3, 0), const Offset(-3, 4), strich(const Color(0xFF4A3024), 0.4))
      ..drawLine(const Offset(3, 0), const Offset(3, 4), strich(const Color(0xFF4A3024), 0.4))
      ..drawPath(Path()..addArc(const Rect.fromLTRB(-5, 3, 5, 13), 0.9, 4.5)..arcTo(const Rect.fromLTRB(-2.4, 3.4, 5.6, 11.4), 5.6, -4.8, false)..close(), Paint()..color = Wueste.gold)
      ..restore();
    // Idris hält die Nase in die Luft, und du machst es ihm nach. Herr Doktor findet, das könne er am besten.
    final ix = tx - (weit ? 13 : 13), dx = tx + (weit ? 5 : 2);
    if (weit) Wueste.kamel(c, Offset(tx + 34, 5), t, g: 0.95, hebt: 0.9 * p, kaut: p < 0.5, links: false);
    Wueste.idris.male(c, Offset(ix, 5), zeit: t, nickt: -0.3, hand: const Offset(-3, -11), andere: const Offset(-3.4, -10.6), amKopf: (c) => Wueste.quasten(c, t * 2));
    c
      ..save()
      ..translate(dx, 6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.32 * p, hand: const Offset(-2.6, -11), amKopf: Wueste.nase);
    c.restore();
    for (var i = 0; i < 3; i++) {
      for (final (nx, ny, an) in [(ix + 5, -28.0, 1.0), (dx + 5, -25.0, p)]) {
        final q = (t * 0.7 + i / 3) % 1;
        if (an > 0) c.drawPath(Path()..moveTo(nx + 12 * (1 - q), ny - 5 * (1 - q))..quadraticBezierTo(nx + 9 * (1 - q), ny - 7 * (1 - q), nx + 6 * (1 - q), ny - 3 * (1 - q)), strich(const Color(0xFFFFF4D8).withValues(alpha: 0.8 * an * math.sin(q * math.pi)), 0.6));
      }
    }
    Wueste.sturm(c, b, t * 0.5, 0.3 + 0.2 * p);
    final q = Garten.zitate(saetze[3]).map((s) => s.replaceAll(RegExp(r'[.,]$'), '')).toList(), z = a.her(_tor);
    if (q.isNotEmpty && f < 0.3) blase(c, Offset(ix - 1, -33), q.first, sanft(z, 0.6, 0.9) * (1 - sanft(f, 0, 0.3)), gross: 4, links: false);
    if (q.length > 1 && f >= 0.3) blase(c, Offset(ix - 1, -33), q[1], sanft(f, 0.4, 0.7), gross: 4, links: false);
    c.restore();
  }
}
