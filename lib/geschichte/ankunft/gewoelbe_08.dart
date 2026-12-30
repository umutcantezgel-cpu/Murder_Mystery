import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, halb sechs: sieben Spuren im Schnee, ein Bericht, der stimmt, ein Zettel gegen das Licht und ein Nagel, an dem
/// du die ganze Nacht vorbeigelaufen bist.
class AnkunftZweiterZettel extends Ankunftsbild {
  AnkunftZweiterZettel(super.look);

  static const _bericht = 1, _loch = 2, _nagel = 3;

  @override
  List<String> get atmo => const ['atmo_wind', 'atmo_burgnacht', 'atmo_burgnacht', 'atmo_burgnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, tat: Tat.tippen((l) => l.ankunft_gw8_spuren, Icons.format_list_numbered_rounded, mal: 7, ab: 0.8, pause: 0.4, klang: (n) {
      Klang.instanz.spiele(n == 7 ? 'gang_pfote' : 'schritt_schnee', varianten: 4, laut: 0.5, tonhoehe: n == 7 ? 1 : 0.86 + 0.05 * n);
      if (n == 7) Klang.instanz.einmal('szene_fuchsbellt', laut: 0.9, nach: const Duration(milliseconds: 700));
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_gw8_pruefen, Icons.done_all_rounded, mal: 4, ab: 0.8, pause: 0.55, klang: (n) {
      if (n == 4) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.5);
      Klang.instanz.spiele('buntstift', varianten: 2, laut: 0.5, nach: Duration(milliseconds: n == 4 ? 550 : 60));
    })),
    Augenblick(zeile: 2, nach: 2.8, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_gw8_licht, Icons.wb_incandescent_outlined, richtung: AxisDirection.up, dauer: 2.4, weg: 0.5, ab: 0.8, klang: (n) {
      if (n % 7 == 2) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.25);
      if (n == 18) Klang.instanz.spiele('licht', varianten: 1, laut: 0.5);
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_gw8_vorbei, Icons.directions_walk_rounded, dauer: 6, ab: 0.8, klang: (n) {
      if (n < 11 && n.isOdd) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.45);
      if (n > 12 && n < 19 && n.isOdd) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.3, tonhoehe: 0.9);
      if (n == 20) Klang.instanz.spiele('hand_nagel', varianten: 1, laut: 0.6);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false);
  late final _duInnen = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    if (a.i == 0) {
      // Hier geht es um den Boden: Der Horizont rückt nach oben.
      final b = buehne(c, s, sicht: 62, boden: 0.42, bodenSchmal: 0.32);
      _maleSpuren(c, b, a);
      vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    } else {
      final b = buehne(c, s, sicht: 62);
      switch (a.i) {
        case _bericht:
          _maleBericht(c, b, a);
        case _loch:
          _maleLoch(c, b, a);
        case _nagel:
          _maleNagel(c, b, a);
        default:
          break;
      }
      vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Sieben Spuren, eine gehört einem Fuchs

  /// Von wo nach wo, dazwischen der Bogen. Seitlich in Anteilen der halben Breite, die Tiefe in Einheiten.
  static const _wege = [
    (Offset(-1.0, 7), Offset(-0.2, 9), Offset(0.62, 1.2)),
    (Offset(-0.62, 26), Offset(-0.5, 12), Offset(-0.56, 1.2)),
    (Offset(1.0, 17), Offset(0.4, 14), Offset(0.7, 1.2)),
    (Offset(0.12, 30), Offset(0.16, 14), Offset(0.08, 1.2)),
    (Offset(-1.0, 16), Offset(0, 22), Offset(1.0, 9)),
    (Offset(-0.2, 30), Offset(-0.44, 10), Offset(-0.98, 3.4)),
    (Offset(0.96, 28), Offset(0.3, 5), Offset(-0.34, 2)),
  ];

  static Offset _bogen(Offset p, Offset q, Offset r, double w) => Offset.lerp(Offset.lerp(p, q, w), Offset.lerp(q, r, w), w)!;

  void _maleSpuren(Canvas c, Buehne b, Ankunftsstand a) {
    final weit = b.breit > 100, m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, halb = math.min(m * 0.96, 74.0);
    Burg.hof(c, b, weit ? m : m - 16, t, tag: 0.06);
    for (final (i, (von, mitte, bis)) in _wege.indexed) {
      final fuchs = i == 6, an = n > i ? (n == i + 1 ? sanft(da, 0, 0.4) : 1.0) : 0.0, f = Burg.bunt[i % 5];
      final p = Offset(m + von.dx * halb, von.dy), q = Offset(m + mitte.dx * halb, mitte.dy), r = Offset(m + bis.dx * halb, bis.dy);
      final zahl = fuchs ? 26 : 17;
      for (var k = 0; k <= zahl; k++) {
        final w = k / zahl, o = _bogen(p, q, r, w), g = 0.42 + 0.042 * o.dy, seite = (k.isEven ? -1.0 : 1.0) * g * (fuchs ? 0.5 : 1.1), leuchtet = an > 0 && w <= an;
        final farbe = leuchtet ? mische(const Color(0xFF3A5284), f, 0.92) : const Color(0xFF55709F);
        if (fuchs) {
          c.drawOval(Rect.fromCenter(center: o + Offset(seite, 0.3 * seite), width: 1.3 * g, height: 0.8 * g), Paint()..color = farbe);
          for (var z = -1; z <= 1; z++) {
            c.drawCircle(o + Offset(seite + 0.5 * z * g, 0.3 * seite - 0.75 * g), 0.22 * g, Paint()..color = farbe);
          }
        } else {
          c
            ..drawOval(Rect.fromCenter(center: o + Offset(seite, 0.35 * seite), width: 2.5 * g, height: 1.1 * g), Paint()..color = farbe)
            ..drawOval(Rect.fromCenter(center: o + Offset(seite - 1.5 * g, 0.35 * seite + 0.1), width: 1.1 * g, height: 0.8 * g), Paint()..color = farbe);
        }
      }
      if (an > 0.6 && !fuchs) {
        final o = _bogen(p, q, r, 0.5) + const Offset(0, -3.4), w = sanft(an, 0.6, 1);
        c.drawCircle(o, 2.4 * w, Paint()..color = f);
        if (w > 0.5) schreibe(c, '${i + 1}', o, gross: 3.4 * w, farbe: Burg.tinte);
      }
    }
    // Die siebte gehört dem hier.
    final kommt = n >= 7 ? Curves.easeOutBack.transform(sanft(da, 0.3, 0.7)) : 0.0, fx = m - 0.34 * halb - 4;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(fx - 14, -40, fx + 14, 1.6))
      ..translate(fx, 1.4 + 13 * (1 - kommt));
    if (kommt > 0) {
      const rot = Color(0xFFE0762E), hell = Color(0xFFF7EFDE);
      c
        ..drawPath(Path()..moveTo(4, 0)..quadraticBezierTo(12, -1, 11, -8)..quadraticBezierTo(8.4, -5, 4, -4)..close(), Paint()..color = rot)
        ..drawPath(Path()..moveTo(11, -8)..quadraticBezierTo(10.6, -5.4, 8.4, -4.6)..quadraticBezierTo(9.4, -6.6, 11, -8)..close(), Paint()..color = hell)
        ..drawPath(Path()..moveTo(-4.4, 0)..quadraticBezierTo(-4.8, -7, 0, -7.6)..quadraticBezierTo(5.6, -7, 5.4, 0)..close(), Paint()..color = rot)
        ..drawPath(Path()..moveTo(-2, 0)..quadraticBezierTo(-1.8, -5, 0, -5.4)..quadraticBezierTo(1.8, -5, 2, 0)..close(), Paint()..color = hell)
        ..save()
        ..translate(-0.4, -9)
        ..rotate(0.12 * math.sin(t * 1.4))
        ..drawPath(Path()..moveTo(-4.2, -1.4)..lineTo(-4, -6)..lineTo(-1, -3)..lineTo(1, -3)..lineTo(4, -6)..lineTo(4.2, -1.4)..quadraticBezierTo(3, 2, 0, 3.4)..quadraticBezierTo(-3, 2, -4.2, -1.4)..close(), Paint()..color = rot)
        ..drawPath(Path()..moveTo(-3.8, 0)..quadraticBezierTo(-1, 0.2, 0, 3.4)..quadraticBezierTo(1, 0.2, 3.8, 0)..quadraticBezierTo(2.4, 2.6, 0, 3.4)..quadraticBezierTo(-2.4, 2.6, -3.8, 0)..close(), Paint()..color = hell)
        ..drawCircle(const Offset(0, 3), 0.7, Paint()..color = Burg.tinte);
      final blinzelt = (t % 2.9) < 0.14;
      for (final s in const [-1.8, 1.8]) {
        blinzelt ? c.drawLine(Offset(s - 0.5, -0.8), Offset(s + 0.5, -0.8), strich(Burg.tinte, 0.35)) : c.drawCircle(Offset(s, -0.8), 0.5, Paint()..color = Burg.tinte);
      }
      c.restore();
    }
    c.restore();
    // Schneehügel, hinter dem er wohnt.
    c.drawPath(Path()..moveTo(fx - 13, 2.4)..quadraticBezierTo(fx - 6, -3.4, fx + 1, -2.6)..quadraticBezierTo(fx + 9, -2.4, fx + 14, 2.4)..close(), Paint()..color = const Color(0xFFA9BEE2));
    // Und du, am Rand, mit der Nase nach unten.
    final dx = weit ? m - 55 : m + 20;
    c
      ..save()
      ..translate(dx, weit ? 13 : 8.4)
      ..scale(weit ? 1.1 : -0.9, weit ? 1.1 : 0.9);
    _du.male(c, weg: 0, tempo: 0, licht: 0.62, zeit: t, beugt: 0.12, nickt: 0.18 - 0.2 * kommt, hand: Offset.lerp(const Offset(3, -12.6), const Offset(8.6, -14), n > 0 ? 0.5 + 0.5 * stoss(da, 0.35) : 0), andere: const Offset(1.4, -11.8));
    c.restore();
    schnee(c, b, t, flocken: 34, wind: 2, tempo: 5, farbe: const Color(0x99FFFFFF));
  }

  // ------------------------------------------------------------------ Er stimmt. Beim letzten Mal hat er auch gestimmt

  static void _haken(Canvas c, Offset o, double auf, {double g = 1}) {
    if (auf <= 0) return;
    final p = [Offset(-2.2 * g, 0), Offset(-0.6 * g, 1.8 * g), Offset(2.8 * g, -2.6 * g)];
    final w = Path()..moveTo(o.dx + p[0].dx, o.dy + p[0].dy), eins = sanft(auf, 0, 0.35), zwei = sanft(auf, 0.35, 1);
    final q = Offset.lerp(p[0], p[1], eins)!;
    w.lineTo(o.dx + q.dx, o.dy + q.dy);
    if (zwei > 0) {
      final r = Offset.lerp(p[1], p[2], zwei)!;
      w.lineTo(o.dx + r.dx, o.dy + r.dy);
    }
    c.drawPath(w, strich(const Color(0xFF2E9E5B), 1.1 * g));
  }

  void _maleBericht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, oy = weit ? -27.0 : -35.0;
    Burg.raum(c, b, m + 21, t, an: 0.34, kerzen: 0.7);
    schein(c, Offset(m, oy), 58, Burg.warm, 0.42);
    // Der letzte rutscht dahinter hervor. Auch er hat nur Haken, und unten fehlt ihm ein Stück.
    final alt = n >= 4 ? Curves.easeOutBack.transform(sanft(da, 0, 0.45)) : 0.0;
    if (alt > 0) {
      final o = Offset(m - (weit ? 30 : 13.5) * alt, oy - (weit ? 1 : 10) * alt);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(-0.16 * alt);
      final blatt = Path()..moveTo(-13, -18)..lineTo(13, -18)..lineTo(13, 9);
      for (var i = 0; i <= 8; i++) {
        blatt.lineTo(13 - 3.25 * i, 9 + (i.isEven ? 0.8 : -0.8) + 1.2 * wuerfel(i + 2));
      }
      c
        ..drawPath(blatt.shift(const Offset(0.8, 1)), Paint()..color = const Color(0x55000000))
        ..drawPath(blatt..close(), Paint()..color = const Color(0xFFEBDDBD))
        ..drawRect(const Rect.fromLTRB(-10, -15, 2, -13), Paint()..color = const Color(0xFF5A5468));
      for (var i = 0; i < 3; i++) {
        Burg.zeile(c, Offset(-10, -8.4 + 6.4 * i), 13 + 2.0 * i, const Color(0xFF6A6480), saat: i + 30);
        _haken(c, Offset(9, -9 + 6.4 * i), sanft(da, 0.45 + 0.08 * i, 0.7 + 0.08 * i), g: 0.9);
      }
      c.restore();
    }
    c
      ..save()
      ..translate(m + (weit ? 8 : 5) * alt, oy + 1.5 * alt)
      ..rotate(0.03 + 0.05 * alt);
    Burg.zettel(c, Offset.zero, 32, 42, drauf: (c) {
      c.drawRect(const Rect.fromLTRB(-12.4, -17, 5, -14.4), Paint()..color = const Color(0xFF2A2036));
      for (var i = 0; i < 3; i++) {
        final y = -8.0 + 9.4 * i;
        Burg.zeile(c, Offset(-12.4, y), 17 - 2.0 * i, const Color(0xFF38405E), saat: i, d: 0.7);
        Burg.zeile(c, Offset(-12.4, y + 3.8), 12 + 3.0 * i, const Color(0xFF38405E), saat: i + 9, d: 0.7);
        c.drawRect(Rect.fromLTRB(8, y - 1.6, 13, y + 3.4), strich(const Color(0xFF9A93A8), 0.4));
        _haken(c, Offset(10.4, y + 0.8), n > i ? (n == i + 1 ? sanft(da, 0, 0.35) : 1) : 0, g: 1.3);
      }
    });
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Ein Loch, und ein Satz ohne Punkt

  void _maleLoch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.16 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_loch), f = a.fertigHer(_loch);
    Burg.raum(c, b, m + 21, t, an: 0.24, kerzen: 0.2);
    final kx = m + (weit ? 21 : 9), ky = weit ? 6.0 : 4.0, flamme = Offset(kx, ky - (weit ? 34 : 38));
    schein(c, flamme, 58, Burg.warm, 0.66 + 0.04 * math.sin(t * 9));
    Burg.kerze(c, Offset(kx, ky), t, hoch: weit ? 32 : 36);
    // Der Zettel steigt vor die Flamme. Dann ist er plötzlich ganz hell.
    final zeigt = sanft(p, 0.5, 1), o = Offset(kx - (weit ? 5 : 3), flamme.dy + 30 - 29 * p + 0.4 * math.sin(t * 1.4)), g = weit ? 1.0 : 0.94;
    // Ein Punkt Licht wandert auf die andere Wand.
    final zz = Offset(m - (weit ? 38 : 21), flamme.dy + 7);
    if (p > 0.75) {
      final w = sanft(p, 0.75, 1), von = o + const Offset(0, -0.6);
      c
        ..drawPath(Path()..moveTo(von.dx, von.dy - 0.7)..lineTo(zz.dx, zz.dy - 3)..lineTo(zz.dx, zz.dy + 3)..lineTo(von.dx, von.dy + 0.7)..close(), Paint()..color = const Color(0xFFFFE9B0).withValues(alpha: 0.24 * w))
        ..drawOval(Rect.fromCenter(center: zz, width: 5, height: 6.6), Paint()..color = const Color(0xFFFFF3C8).withValues(alpha: 0.9 * w));
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..rotate(-0.05);
    // Eine Hand von unten, dann das Papier, dann der Daumen davor.
    c
      ..drawLine(const Offset(-15, 24), const Offset(-30, 46), strich(Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), 9))
      ..drawOval(const Rect.fromLTRB(-20, 12, -8, 25), Paint()..color = _haut);
    final r = Rect.fromCenter(center: Offset.zero, width: 38, height: 29);
    final blatt = Path()..fillType = PathFillType.evenOdd..moveTo(r.left, r.top)..lineTo(-3.4, r.top)..lineTo(-1.6, r.top + 3.4)..lineTo(0.8, r.top)..lineTo(r.right, r.top)..lineTo(r.right, r.bottom)..lineTo(r.left, r.bottom)..close()..addOval(Rect.fromCenter(center: const Offset(0, -0.6), width: 1.9, height: 1.9));
    c
      ..drawPath(blatt, Paint()..color = mische(const Color(0xFFD9C08E), const Color(0xFFFFEFC0), zeigt))
      ..drawCircle(const Offset(0, -0.6), 1.5, strich(const Color(0xFFA85A2C), 0.7))
      ..save()
      ..clipPath(blatt);
    schein(c, const Offset(4, -1), 15, Colors.white, 0.7 * zeigt);
    for (var i = 0; i < 5; i++) {
      final y = -9.4 + 4.9 * i;
      if (i == 2) {
        Burg.zeile(c, Offset(-15.4, y), 11.4, const Color(0xFF3A2C24), saat: i, d: 0.75);
        Burg.zeile(c, Offset(3.6, y), 11, const Color(0xFF3A2C24), saat: i + 5, d: 0.75);
      } else {
        // Die letzte Zeile läuft bis an den Rand und hört einfach auf.
        Burg.zeile(c, Offset(-15.4, y), i == 4 ? 34.6 : 24 + 5 * wuerfel(i + 3), const Color(0xFF3A2C24), saat: i, d: 0.75);
      }
    }
    c
      ..restore()
      ..drawLine(const Offset(-15, 17), const Offset(-12.4, 11), strich(_haut, 4.2));
    if (f > 0) {
      final w = sanft(f, 0.3, 0.8);
      c.drawArc(Rect.fromCenter(center: const Offset(18.8, 10.4), width: 9, height: 7), -0.6, 2 * math.pi * w, false, strich(const Color(0xFFD63A4A), 0.9));
    }
    c
      ..restore()
      ..restore();
  }

  Color get _haut => Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));

  // ------------------------------------------------------------------ Mindestens zehnmal daran vorbeigelaufen

  void _maleNagel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(_nagel), f = a.fertigHer(_nagel), kx = m + (weit ? 34 : 17), nx = kx - (weit ? 32 : 25), ny = -25.0;
    Burg.raum(c, b, kx - 21, t, an: 0.44, kerzen: 0.5);
    Burg.kellerhals(c, kx, t, offen: 0.12);
    // Das Brett. Ein langer Nagel, ein paar Zettel darauf, von der Seite sieht man nur Kanten.
    final hell = sanft(p, 0.52, 0.64);
    schein(c, Offset(nx, ny), 17, Burg.warm, 0.1 + 0.6 * hell);
    c
      ..drawRRect(RRect.fromLTRBR(nx - 6.4, ny - 8, nx + 6.4, ny + 9, const Radius.circular(0.8)), Paint()..color = Burg.holz)
      ..drawRRect(RRect.fromLTRBR(nx - 6.4, ny - 8, nx + 6.4, ny + 9, const Radius.circular(0.8)), strich(Burg.balken, 0.6))
      ..drawLine(Offset(nx - 5, ny + 4), Offset(nx + 4, ny + 4.4), strich(const Color(0x55302018), 0.4));
    for (var i = 0; i < 4; i++) {
      Burg.zettel(c, Offset(nx + 0.3 * i - 0.4, ny + 1.8 - 0.3 * i), 7.4, 8.4, winkel: const [-0.16, 0.12, -0.05, 0.07][i] + 0.02 * math.sin(t * 1.3 + i), farbe: mische(const Color(0xFFE0D0AC), const Color(0xFFFFF8E6), i / 3), drauf: i < 3 ? null : (c) {
        for (var k = 0; k < 3; k++) {
          Burg.zeile(c, Offset(-2.6, 0.4 + 1.5 * k), 5 - 1.2 * k, const Color(0xFF5A5468), saat: k, d: 0.32);
        }
      });
    }
    c
      ..drawLine(Offset(nx, ny - 0.6), Offset(nx - 5.4, ny - 2.6), strich(const Color(0xFF6E7890), 1.1))
      ..drawLine(Offset(nx, ny - 0.9), Offset(nx - 5, ny - 2.7), strich(const Color(0xFFD5DEE8), 0.35))
      ..drawCircle(Offset(nx - 5.5, ny - 2.6), 1, Paint()..color = const Color(0xFF8E98B0));
    if (f > 0) {
      final w = sanft(f, 0, 0.3) * (0.6 + 0.4 * math.sin(t * 5)), o = Offset(nx - 5.5, ny - 2.8);
      for (var i = 0; i < 4; i++) {
        final g = i * math.pi / 2 + 0.3;
        c.drawLine(o + Offset(math.cos(g), math.sin(g)) * 1.8, o + Offset(math.cos(g), math.sin(g)) * (1.8 + 3 * w), strich(const Color(0xFFFFF3C8), 0.5));
      }
    }
    // Die ganze Nacht: hin, her, hin, her. Neun Schatten, der zehnte bist du.
    final von = weit ? m - 62 : m - 27, hinten = kx - (weit ? 4 : 2), halt = nx + 11.6;
    final x = p < 0.5 ? von + (hinten - von) * (p / 0.5) : p < 0.6 ? hinten : hinten + (halt - hinten) * ((p - 0.6) / 0.4), zurueck = p >= 0.56, geht = (p > 0.01 && p < 0.5) || (p > 0.6 && p < 0.99);
    final schatten = (sanft(p, 0.04, 0.5) * 9).floor();
    for (var i = 0; i < schatten; i++) {
      final sx = von + (hinten - von) * (0.08 + 0.84 * ((i * 0.37) % 1));
      c
        ..drawOval(Rect.fromCenter(center: Offset(sx - 2.4, 5 + 0.7 * (i % 3)), width: 3, height: 1), Paint()..color = const Color(0x55101426))
        ..drawOval(Rect.fromCenter(center: Offset(sx + 2.6, 4.2 + 0.7 * (i % 3)), width: 3, height: 1), Paint()..color = const Color(0x55101426));
      // Strichliste an der Wand.
      final lx = nx - 8 + (i % 5) * 2.0 + (i >= 5 ? 11.4 : 0), ly = ny - 13.6;
      if (i % 5 == 4) {
        c.drawLine(Offset(lx - 9, ly + 1.6), Offset(lx - 0.6, ly - 2), strich(Burg.creme, 0.5));
      } else {
        c.drawLine(Offset(lx, ly - 2), Offset(lx - 0.2, ly + 1.8), strich(Burg.creme, 0.5));
      }
    }
    if (f > 0) c.drawLine(Offset(nx - 8 + 8 + 11.4 - 9, ny - 12), Offset(nx - 8 + 8 + 11.4 - 0.6, ny - 15.6), strich(const Color(0xFFFFCF7A).withValues(alpha: sanft(f, 0.1, 0.4)), 0.7));
    if (p >= 0.5 && p < 0.66) blase(c, Offset(x + 2, -26), '!', sanft(p, 0.5, 0.54) * (1 - sanft(p, 0.62, 0.66)), gross: 5.4, links: !weit);
    c
      ..save()
      ..translate(x, 3.4)
      ..scale(zurueck ? -1 : 1, 1);
    _duInnen.male(c, weg: zurueck ? -x : x, tempo: geht ? (zurueck ? 0.6 : 1) : 0, licht: 0.95, zeit: t, nickt: f > 0 ? -0.08 : 0.04, hand: f > 0 ? Offset.lerp(const Offset(3, -12.6), const Offset(8.4, -23), sanft(f, 0.2, 0.7)) : null);
    c
      ..restore()
      ..restore();
  }
}
