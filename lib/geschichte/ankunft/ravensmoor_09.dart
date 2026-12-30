import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, Freitag früh: Silas schweigt den ganzen Weg, aus dem Nebel kommt eine Mauer, und auf der Bank sitzt schon jemand.
class AnkunftFuerAmbrose extends Ankunftsbild {
  AnkunftFuerAmbrose(super.look);

  static const _schweigen = 0, _mauer = 1, _blatt = 2, _bank = 3;

  @override
  List<String> get atmo => const ['atmo_moor', 'atmo_moor', 'atmo_keller', 'atmo_gefaengnis'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_ra9_zuhoeren, Icons.hearing_rounded, dauer: 5, klang: (n) {
      if (n % 6 == 1) Klang.instanz.spiele('pass_ruder', varianten: 2, laut: 0.35);
    })),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, klang: () => Klang.instanz.einmal('szene_fegtfern', laut: 0.8, nach: const Duration(milliseconds: 500)), tat: Tat.ziehen((l) => l.ankunft_ra9_seil, Icons.anchor_rounded, richtung: AxisDirection.left, dauer: 2.6, ab: 0.6, klang: (n) {
      if (n == 1 || n == 10) Klang.instanz.spiele('tau', varianten: 2, laut: 0.6);
      if (n == 20) Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.5);
    })),
    Augenblick(zeile: 2, nach: 1.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_ra9_nachsehen, Icons.nightlight_outlined, mal: 3, pause: 1.5, klang: (_) => Klang.instanz.spiele('hand_blatt', varianten: 2, laut: 0.6))),
    Augenblick(zeile: 3, nach: 2.4, tat: Tat.halten((l) => l.ankunft_ra9_hin, Icons.directions_walk_rounded, dauer: 3.6, ab: 1, klang: (n) {
      if (n % 4 == 1) Klang.instanz.spiele('schritt_kies', varianten: 5, laut: 0.35);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  static const _grau = Color(0xFFC3C7CA), _wasser = Color(0xFF8E9BA2);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _schweigen:
        _maleSchweigen(c, b, a);
      case _mauer:
        _maleMauer(c, b, a);
      case _blatt:
        _maleBlatt(c, b, a);
      default:
        _maleBank(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _himmel(Canvas c, Buehne b, {bool wasser = true}) {
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, 1), const [Color(0xFF9AA2AA), Color(0xFFD9DADA)]);
    if (wasser) verlauf(c, Rect.fromLTRB(-2, -10, b.breit + 2, b.tief + 1), const [Color(0xFFCFD3D3), _wasser, Color(0xFF4F5A62)], const [0, 0.4, 1]);
  }

  // ------------------------------------------------------------------ Aufmerksam zugehört

  /// Eine Blase mit drei Punkten: Mehr sagt er nicht.
  static void _punkte(Canvas c, Offset o, double g, double wie) {
    if (wie <= 0.01) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(
        Path()
          ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-5, -3, 5, 3), const Radius.circular(2.4)))
          ..moveTo(-1, 2.6)
          ..lineTo(-2.4, 5.4)
          ..lineTo(1.6, 2.6)
          ..close(),
        Paint()..color = const Color(0xFFF7F0DF).withValues(alpha: wie),
      );
    for (final x in const [-2.4, 0.0, 2.4]) {
      c.drawCircle(Offset(x, 0), 0.62, Paint()..color = Villa.tinte.withValues(alpha: wie));
    }
    c.restore();
  }

  void _maleSchweigen(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, p = a.anteil(_schweigen);
    _himmel(c, b);
    // Schatten von Schilf und Pfählen, die im Nebel vorbeiziehen.
    for (var i = 0; i < 5; i++) {
      final x = b.breit + 16 - (t * 2.2 + 26 * p + i * 43) % (b.breit + 36), f = const Color(0xFF7F8990).withValues(alpha: 0.5);
      if (i.isEven) {
        c.drawRect(Rect.fromLTRB(x, -14, x + 1.8, -4), Paint()..color = f);
      } else {
        for (var k = 0; k < 4; k++) {
          c.drawPath(Path()..moveTo(x + k * 1.2, -4)..quadraticBezierTo(x + k * 1.4, -10, x + k * 1.8, -13 - 2 * wuerfel(i * 5 + k)), strich(f, 0.5));
        }
      }
    }
    Villa.nebel(c, b, -14, 22, t * 3, 0.6);
    final schlag = (t * 0.26 + 0.5 * p) % 1, arm = 3 + 2.6 * math.cos(schlag * 2 * math.pi);
    c
      ..save()
      ..translate(m, 4);
    Villa.kahn(c, Offset.zero, t, (c) {
      c.clipRect(const Rect.fromLTRB(-40, -60, 40, -4));
      Villa.silas.sitze(c, const Offset(9, 1.8), zeit: t, links: true, licht: 0.8, sitz: 6.4, beugt: -0.12 * math.cos(schlag * 2 * math.pi), hand: Offset((9 - arm) / 1.14, -13), andere: Offset((9 - arm) / 1.14 - 0.8, -12.6));
      c
        ..save()
        ..translate(-13, 1.8);
      // Du nickst zu jedem Satz, den er nicht sagt.
      final nick = [0.24, 0.5, 0.78].map((k) => (1 - (p - k).abs() / 0.07).clamp(0.0, 1.0)).reduce(math.max);
      _du.sitze(c, licht: 0.85, zeit: t, sitz: 6.4, nickt: 0.26 * nick, hand: const Offset(5, -13.4), andere: const Offset(4.4, -13.2));
      c.restore();
    }, schlag: schlag, wasser: const Color(0xFFA3AEB2));
    c.restore();
    // Sein Schweigen, in drei Absätzen.
    for (final (i, k) in const [0.12, 0.4, 0.68].indexed) {
      final da = sanft(p, k, k + 0.06), weg = i < 2 ? sanft(p, k + 0.22, k + 0.3) : 0.0;
      _punkte(c, Offset(m + 6.4 - 1.6 * i, -31 - 2.4 * i - 5 * weg + 0.4 * math.sin(t * 1.3 + i)), (0.95 + 0.2 * i) * (0.6 + 0.4 * da), da * (1 - weg));
    }
    Villa.nebel(c, b, 9, 16, -t * 4, 0.7);
  }

  // ------------------------------------------------------------------ Eine Mauer

  /// Grau, hoch und sehr sauber gefegt. [von] bis [bis], oben offen.
  static void _mauerMalen(Canvas c, Buehne b, double von, double bis, double fuss) {
    const stein = Color(0xFF8E9197);
    c.drawRect(Rect.fromLTRB(von, -b.hoch - 1, bis, fuss), Paint()..color = stein);
    final fuge = strich(const Color(0xFF7B7E85), 0.45);
    for (var y = fuss; y > -b.hoch - 6; y -= 6) {
      c.drawLine(Offset(von, y), Offset(bis, y), fuge);
      for (var x = von + (((fuss - y) / 6).round().isEven ? 0 : 6); x < bis; x += 12) {
        c.drawLine(Offset(x, y), Offset(x, y - 6), fuge);
        if (wuerfel(x * 3 + y) > 0.8) c.drawRect(Rect.fromLTRB(x + 0.4, y - 5.7, math.min(bis, x + 11.6), y - 0.3), Paint()..color = const Color(0x14000000));
      }
    }
    c.drawRect(Rect.fromLTRB(von, fuss - 2.4, bis, fuss), Paint()..color = const Color(0xFF75787F));
  }

  void _maleMauer(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, p = a.anteil(_mauer), steg = m - (b.breit > 100 ? 22 : 15), kahn = steg + 27 + 30 * (1 - p), zug = a.tempo;
    _himmel(c, b);
    _mauerMalen(c, b, -2, steg + 4, 0);
    // Ein Besen lehnt da. Jemand nimmt das ernst.
    c
      ..drawLine(Offset(steg - 19, 0.4), Offset(steg - 15, -19), strich(const Color(0xFFB98B5C), 0.8))
      ..drawPath(Path()..moveTo(steg - 21.4, 2)..lineTo(steg - 16.6, 2)..lineTo(steg - 18, -3.6)..lineTo(steg - 19.4, -3.6)..close(), Paint()..color = const Color(0xFFC7A255));
    // Der Steg mit dem eisernen Ring.
    c
      ..drawRect(Rect.fromLTRB(-2, 1, steg + 4, 3.4), Paint()..color = const Color(0xFFB4B7BA))
      ..drawRect(Rect.fromLTRB(-2, 3.4, steg + 4, b.tief + 1), Paint()..color = const Color(0xFF7D8187))
      ..drawCircle(Offset(steg, -1.4), 1.7, strich(const Color(0xFF3A3D44), 0.8));
    // Der Nebel gibt die Mauer erst nach und nach her.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, 5), Paint()..color = _grau.withValues(alpha: 0.86 * (1 - sanft(p, 0, 0.9))));
    Villa.nebel(c, b, -20, 34, t * 2, 0.75 * (1 - 0.7 * p));
    // Der Kahn am Seil, vorn ziehst du ihn Hand über Hand heran.
    final ruck = math.sin(p * 26) * zug;
    c
      ..save()
      ..translate(kahn, 6)
      ..scale(-1, 1);
    Villa.kahn(c, Offset.zero, t, (c) {
      c.clipRect(const Rect.fromLTRB(-40, -60, 40, -4));
      Villa.silas.sitze(c, const Offset(-10, 1.8), zeit: t, licht: 0.85, sitz: 6.4, hand: const Offset(5, -13.4));
      c
        ..save()
        ..translate(10, 0);
      _du.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, beugt: -0.1 * p.clamp(0, 1) * (1 - p) * 4 + 0.05 * ruck, hand: Offset(7 - 1.6 * ruck, -14.4), andere: Offset(5.6 + 1.6 * ruck, -13.6));
      c.restore();
    }, schlag: 0.25, wasser: const Color(0xFFA3AEB2));
    c.restore();
    final hand = Offset(kahn - 17 + 1.6 * ruck, -8.6), h = (hand.dx - steg) * 0.16 * (1 - 0.7 * zug);
    c.drawPath(Path()..moveTo(steg, -0.6)..quadraticBezierTo((steg + hand.dx) / 2, h, hand.dx, hand.dy), strich(const Color(0xFFD9C08A), 0.7));
    Villa.nebel(c, b, 11, 14, -t * 3, 0.6);
  }

  // ------------------------------------------------------------------ Dreimal in der Nacht

  void _maleBlatt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.25 : 1), m = b.breit / 2, t = a.zeit, mal = a.mal, fertig = a.fertigHer(_blatt);
    // Beim dritten Mal bleibt es draußen, damit man es lesen kann.
    final hoch = mal == 0 ? 0.0 : mal < 3 ? sanft(a.seit, 0, 0.4) * (1 - sanft(a.seit, 1.05, 1.45)) : sanft(a.seit, 0, 0.45), mond = mal == 0 ? 0.0 : mal - 1 + sanft(a.seit, 0, 0.9);
    Villa.raum(c, b, m, ton: const Color(0xFF4A5E7A), hell: 0.1);
    final r = Rect.fromLTRB(m + 2, -50, m + 26, -18);
    Villa.fenster(c, r, (c, r) {
      Villa.flut(c, r, t, hell: 0);
      for (var i = 0; i < 12; i++) {
        c.drawCircle(Offset(r.left + r.width * wuerfel(i), r.top + 14 * wuerfel(i + 20)), 0.22 + 0.2 * wuerfel(i + 7), Paint()..color = Colors.white.withValues(alpha: 0.5 + 0.4 * math.sin(t * 2 + i)));
      }
      // Der Mond rückt weiter, jedes Mal ein Stück.
      final o = Offset(r.left + 4 + 5.4 * mond, r.top + 9 - 4 * math.sin(0.5 + mond * 0.75));
      schein(c, o, 9, const Color(0xFFE9EEFF), 0.6);
      c
        ..drawCircle(o, 2.8, Paint()..color = const Color(0xFFF4F1E0))
        ..drawCircle(o + const Offset(0.8, -0.5), 0.6, Paint()..color = const Color(0x22000000));
    }, hell: 0.25, vorhang: const Color(0xFF3E4C74));
    // Dein Mantel am Haken. In der Tasche steckt das Blatt.
    final mantel = mische(Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), Villa.tinte, 0.28), x = m - 14;
    c
      ..drawRect(Rect.fromLTRB(x - 12, -47, x + 12, -44.6), Paint()..color = Villa.eiche(0.4))
      ..drawPath(Path()..moveTo(x, -45)..quadraticBezierTo(x + 2.6, -42, x, -41.4), strich(Villa.messing, 0.9))
      ..drawPath(
        Path()
          ..moveTo(x - 2.4, -42)
          ..quadraticBezierTo(x, -40.4, x + 2.4, -42)
          ..quadraticBezierTo(x + 9, -40, x + 9.6, -34)
          ..quadraticBezierTo(x + 10.6, -20, x + 12, -4)
          ..quadraticBezierTo(x, -1.6, x - 12, -4)
          ..quadraticBezierTo(x - 10.6, -20, x - 9.6, -34)
          ..quadraticBezierTo(x - 9, -40, x - 2.4, -42)
          ..close(),
        Paint()..color = mantel,
      )
      ..drawLine(Offset(x + 0.2, -39), Offset(x + 0.6, -3), strich(mische(mantel, Colors.black, 0.35), 0.5));
    for (var i = 0; i < 3; i++) {
      c.drawCircle(Offset(x + 2.4, -32.0 + 7 * i), 0.8, Paint()..color = mische(mantel, Colors.white, 0.35));
    }
    // Eine Hand holt es heraus, sieht nach, steckt es wieder ein.
    final tasche = Offset(x + 5.4, -17), blatt = Offset(x + 5.4 + 8.6 * hoch, -17.6 - 11 * hoch), gross = 0.42 + 0.58 * hoch;
    c
      ..save()
      ..clipPath(hoch > 0.4 ? (Path()..addRect(Rect.fromLTRB(-4, -b.hoch, b.breit + 4, b.tief))) : (Path()..addRect(Rect.fromLTRB(x - 14, -b.hoch, b.breit, -16.4))))
      ..translate(blatt.dx, blatt.dy)
      ..rotate(0.06 - 0.1 * hoch)
      ..scale(gross)
      ..drawRect(const Rect.fromLTRB(-15.4, -9.4, 16.6, 10.6), Paint()..color = const Color(0x44000000))
      ..drawRect(const Rect.fromLTRB(-16, -10, 16, 10), Paint()..color = const Color(0xFFF6EFDC))
      ..drawLine(const Offset(-16, 0), const Offset(16, 0), strich(const Color(0xFFDCD0B4), 0.4))
      ..drawPath(Path()..moveTo(9.4, -10)..lineTo(16, -10)..lineTo(16, -4)..close(), Paint()..color = const Color(0xFFE2D7BC));
    schreibe(c, zitat(2), const Offset(-0.6, -0.4), gross: 3.7, farbe: Villa.tinte, breite: 27);
    c.restore();
    c
      ..drawPath(Path()..moveTo(tasche.dx - 5.4, -17)..lineTo(tasche.dx + 5, -16)..lineTo(tasche.dx + 5.4, -7.4)..lineTo(tasche.dx - 5, -8.4)..close(), Paint()..color = mische(mantel, Colors.white, 0.07))
      ..drawLine(Offset(tasche.dx - 5.4, -17), Offset(tasche.dx + 5, -16), strich(mische(mantel, Colors.black, 0.4), 0.7));
    if (hoch > 0.02) {
      final h = blatt + Offset(-3 * gross, 11.4 * gross), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
      c
        ..drawLine(h + const Offset(-1, 1.4), Offset(h.dx - 7, b.tief + 4), strich(const Color(0xFFE4E0EA), 6))
        ..drawCircle(h, 3.1, Paint()..color = haut)
        ..drawLine(h + const Offset(1.6, -1), h + const Offset(3, -4.6), strich(haut, 1.7));
    }
    Villa.dunkel(c, b, Offset(m, -26), 76, 0.5 - 0.3 * hoch);
    // Wie oft schon.
    if (mal > 0) schreibe(c, '$mal×', Offset(m + 21, -8), gross: 5.4 + 2 * stoss(a.seit, 0.4), farbe: Villa.papier, alpha: 0.85 * (fertig > 0 ? 1 : sanft(a.seit, 0, 0.3)));
    c.restore();
  }

  // ------------------------------------------------------------------ Die Bank vor dem Tor

  void _maleBank(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, p = a.anteil(_bank), da = 0.2 + 0.8 * sanft(p, 0.2, 1), breit = b.breit > 100;
    _himmel(c, b, wasser: false);
    _mauerMalen(c, b, -2, b.breit + 2, 0);
    // Das Tor mit der kleinen Tür darin.
    final tor = m + (breit ? 40 : 25);
    c
      ..drawPath(Path()..moveTo(tor - 15, 0)..lineTo(tor - 15, -30)..arcToPoint(Offset(tor + 15, -30), radius: const Radius.circular(15))..lineTo(tor + 15, 0)..close(), Paint()..color = const Color(0xFF5E6168))
      ..drawPath(Path()..moveTo(tor - 12.6, 0)..lineTo(tor - 12.6, -30)..arcToPoint(Offset(tor + 12.6, -30), radius: const Radius.circular(12.6))..lineTo(tor + 12.6, 0)..close(), Paint()..color = const Color(0xFF3E4A46));
    for (var i = -2; i <= 2; i++) {
      c.drawLine(Offset(tor + i * 4.6, -40.0 + 2.6 * i.abs()), Offset(tor + i * 4.6, 0), strich(const Color(0xFF2E3835), 0.6));
    }
    for (final y in const [-30.0, -3.6]) {
      c.drawRect(Rect.fromLTRB(tor - 12.6, y, tor + 12.6, y + 1.6), Paint()..color = const Color(0xFF2A3230));
    }
    c
      ..drawRect(Rect.fromLTRB(tor - 7, -25, tor + 3, -1), strich(const Color(0xFF232A28), 0.7))
      ..drawRect(Rect.fromLTRB(tor - 4.4, -21, tor + 0.4, -18), Paint()..color = const Color(0xFF1B201F));
    verlauf(c, Rect.fromLTRB(-2, 0, b.breit + 2, b.tief + 1), const [Color(0xFFB9BBBD), Color(0xFF6E7278), Color(0xFF3E4046)], const [0, 0.5, 1]);
    // Frisch gefegt: Die Bögen des Besens sieht man noch.
    for (var i = 0; i < 9; i++) {
      c.drawArc(Rect.fromCenter(center: Offset(m - 66 + i * 17, 7), width: 18, height: 7), math.pi * 1.1, math.pi * 0.8, false, strich(const Color(0x26FFFFFF), 0.6));
    }
    // Die Bank, und darauf jemand, den man leicht übersieht.
    final x = m + (breit ? 8 : 2);
    c
      ..drawRect(Rect.fromLTRB(x - 11, -7.4, x + 11, -6), Paint()..color = const Color(0xFF6E5A48))
      ..drawRect(Rect.fromLTRB(x - 11, -13.4, x + 11, -11.8), Paint()..color = const Color(0xFF7C6752));
    for (final dx in const [-9.4, 8.2]) {
      c.drawRect(Rect.fromLTRB(x + dx, -13.4, x + dx + 1.2, 1), Paint()..color = const Color(0xFF3A3D44));
    }
    c.saveLayer(Rect.fromLTRB(x - 14, -30, x + 16, 4), Paint()..color = Color.fromRGBO(0, 0, 0, da.clamp(0.0, 1.0)));
    Villa.tilly.sitze(c, Offset(x, 0.8), zeit: t, links: true, licht: 0.95, sitz: 7.6, nickt: 0.12 - 0.2 * sanft(p, 0.7, 1), hand: const Offset(5.4, -15.6), andere: const Offset(3.6, -15.8));
    c
      ..drawRRect(RRect.fromLTRBR(x - 9.4, -16.6, x - 0.8, -10.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF9A6A48))
      ..drawArc(Rect.fromLTRB(x - 6.8, -18.6, x - 3.4, -15), math.pi, math.pi, false, strich(const Color(0xFF5A3724), 0.6))
      ..drawRect(Rect.fromLTRB(x - 8.4, -16.6, x - 7.4, -10.4), Paint()..color = const Color(0xFF6E4630))
      ..drawRect(Rect.fromLTRB(x - 2.8, -16.6, x - 1.8, -10.4), Paint()..color = const Color(0xFF6E4630))
      ..drawCircle(Offset(x - 3.4, -16.4), 1.1, Paint()..color = const Color(0xFFF2D6C0))
      ..restore();
    // Du kommst von links durch den Nebel.
    c
      ..save()
      ..translate(m - (breit ? 44 : 34) + (breit ? 30 : 16) * p, 2);
    _du.male(c, weg: (breit ? 30 : 16) * p, tempo: a.tempo * 0.75, licht: 0.95, zeit: t, nickt: 0.1 * p);
    c.restore();
    Villa.nebel(c, b, -8, 22, t * 2.4, 0.62 * (1 - 0.6 * p));
    Villa.nebel(c, b, 7, 13, -t * 3, 0.6);
  }
}
