import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Keine Spur im Schnee: zu fünft im Zug mit einer Kiste, die nicht stillhält, eine Frage, die noch nie jemand gestellt
/// hat, eine, die man nicht stellen konnte, und ganz oben im Wald ein Licht.
class AnkunftKeineSpur extends Ankunftsbild {
  AnkunftKeineSpur(super.look);

  static const _kiste = 0, _schalter = 1, _marlies = 2, _licht = 3, _halt = 4, _still = 5;

  @override
  List<String> get atmo => const ['atmo_zug', 'atmo_bahnhof', 'atmo_buero', 'atmo_zug', 'atmo_bahnsteig', 'atmo_schnee'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 2.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g6_halten, Icons.back_hand_outlined, mal: 3, pause: 1.1, ab: 2, klang: (n) {
        Klang.instanz.spiele('hand_kiste', varianten: 2, laut: 0.8);
        if (n == 3) Klang.instanz.spiele('hand_gurt', varianten: 2, laut: 0.8, nach: const Duration(milliseconds: 900));
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 2.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g6_fragen, Icons.menu_book_rounded, mal: 3, pause: 0.7, ab: 2.4, klang: (n) {
        Klang.instanz.spiele('hand_blatt', laut: 0.7);
        if (n == 3) Klang.instanz.spiele('stempel', varianten: 3, laut: 0.8, nach: const Duration(milliseconds: 1200));
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 2,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g6_warum, Icons.question_mark_rounded, mal: 2, pause: 1, ab: 2.1, klang: (n) {
        Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.6);
        if (n == 2) Klang.instanz.spiele('tuer', laut: 0.9, nach: const Duration(milliseconds: 850));
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 3,
      schnitt: true,
      tat: Tat.wischen((l) => l.ankunft_g6_wischen, Icons.waving_hand_outlined, mal: 3, ab: 0.8, hin: const Rect.fromLTRB(0.28, 0.18, 0.72, 0.46), klang: (n) {
        if (n % 5 == 1) Klang.instanz.spiele('hand_streichen', varianten: 2, laut: 0.4, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: 4,
      nach: 1.6,
      klang: () => Klang.instanz.einmal('szene_lautsprecheran', laut: 0.5),
      tat: Tat.tippen((l) => l.ankunft_g6_aussteigen, Icons.directions_walk_rounded, mal: 5, pause: 0.55, ab: 1.6, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.6)),
    ),
    Augenblick(zeile: 5, nach: 3, klang: () => Klang.instanz.einmal('szene_lautsprecherknackt', laut: 0.6)),
  ];

  late final _du = Fussgaenger(look, karton: false);
  late final _duDrin = Fussgaenger(look, karton: false, schal: false);
  static final _beamter = Mensch('#35466B', '#e6bf9d', '#8d8a86', kopf: 'cap');

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _kiste:
        _imZug(c, b, a, schmal);
      case _schalter:
        _amSchalter(c, b, a, schmal);
      case _marlies:
        _schnell(c, b, a, schmal);
      case _licht:
        _scheibe(c, b, a, schmal);
      default:
        _endstation(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Rückt eine kleine Szene am PC näher heran.
  static void _nah(Canvas c, double m, double g, void Function() male) {
    c
      ..save()
      ..translate(m, 1)
      ..scale(g)
      ..translate(-m, 0);
    male();
    c.restore();
  }

  // ------------------------------------------------------------------ Zu fünft um eine Kiste

  double _rutsch = 0, _letzte = -1;

  void _imZug(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => _nah(c, b.breit * 0.5, schmal ? 1 : 1.3, () {
    final t = a.zeit, m = b.breit * 0.5, f = a.fertigHer(_kiste), gurt = f < 0 ? 0.0 : sanft(f, 0.5, 1.1);
    // Jede Kurve will die Kiste woanders haben. Der Wagen lehnt sich mit.
    final kurve = math.sin(t * 1.15) * (1 - 0.8 * gurt), haelt = a.mal > 0 && a.seit < 0.9;
    final s = _letzte < 0 ? 0.0 : (t - _letzte).clamp(0.0, 0.1);
    _letzte = t;
    _rutsch += ((haelt || gurt > 0 ? 0 : -5.4 * kurve) - _rutsch) * (1 - math.exp(-s * (haelt ? 14 : 3.4)));
    final ruckt = 0.16 * math.sin(t * 11) * math.sin(t * 2.3), x = _rutsch;

    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, b.tief + 1), Paint()..color = const Color(0xFF6E4A3A));
    // Draußen zieht der Wald vorbei.
    for (var i = -1; i <= 1; i++) {
      final r = Rect.fromLTRB(m + i * 41 - 17, -41, m + i * 41 + 17, -20);
      if (r.right < -20 || r.left > b.breit + 20) continue;
      _fahrt(c, r, t);
      c
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), strich(const Color(0xFFE9DCC0), 1.6))
        ..drawLine(Offset(r.left, r.top + 5), Offset(r.right, r.top + 5), strich(const Color(0xFFE9DCC0), 0.7));
    }
    // Wand: oben Creme, unten Holz, dazwischen die Leiste.
    final wand = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, -13));
    for (var i = -1; i <= 1; i++) {
      wand.addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(m + i * 41 - 17.6, -41.6, m + i * 41 + 17.6, -19.4), const Radius.circular(3.4)));
    }
    c
      ..drawPath(wand, Paint()..color = const Color(0xFFC9B793))
      ..drawRect(Rect.fromLTRB(-60, -13, b.breit + 60, 0), Paint()..color = const Color(0xFF7C4A36))
      ..drawRect(Rect.fromLTRB(-60, -13.6, b.breit + 60, -12.6), Paint()..color = const Color(0xFF9A6446))
      // Gepäcknetz und Decke.
      ..drawRect(Rect.fromLTRB(-60, -47, b.breit + 60, -46.2), Paint()..color = const Color(0xFF9C7A3C))
      ..drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, -56), Paint()..color = const Color(0xFFE2D6BA));
    for (var i = -6; i < b.breit / 5 + 6; i++) {
      c.drawLine(Offset(i * 5.0, -46.6), Offset(i * 5.0 + 5, -49), strich(const Color(0x809C7A3C), 0.3));
    }
    for (final (i, dx) in const [-34.0, -14.0, 14.0, 34.0].indexed) {
      // Zwei Koffer und Halteschlaufen, die mit den Kurven schwingen.
      if (i == 0 || i == 3) {
        c
          ..drawRRect(RRect.fromLTRBR(m + dx - 6, -54, m + dx + 6, -47, const Radius.circular(1)), Paint()..color = i == 0 ? const Color(0xFF8C5A3A) : const Color(0xFF4C6A5E))
          ..drawRect(Rect.fromLTRB(m + dx - 3.4, -54, m + dx - 2.4, -47), Paint()..color = const Color(0x40000000))
          ..drawRect(Rect.fromLTRB(m + dx + 2.4, -54, m + dx + 3.4, -47), Paint()..color = const Color(0x40000000));
      }
    }
    for (final dx in const [-41.0, -20.5, 20.5, 41.0]) {
      final w = 0.24 * kurve + 0.03 * math.sin(t * 6 + dx);
      c
        ..save()
        ..translate(m + dx, -46)
        ..rotate(w)
        ..drawLine(Offset.zero, const Offset(0, 5), strich(const Color(0xFF4A3026), 0.6))
        ..drawOval(const Rect.fromLTRB(-1.3, 5, 1.3, 8), strich(const Color(0xFF4A3026), 0.7))
        ..restore();
    }
    schein(c, Offset(m, -50), 46, const Color(0xFFFFE3A0), 0.34);
    c.drawRRect(RRect.fromLTRBR(m - 5, -56.6, m + 5, -54.8, const Radius.circular(0.8)), Paint()..color = const Color(0xFFFFF0C4));
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFF6A5148), Color(0xFF3A2A28), Color(0xFF1B1210)], const [0, 0.35, 1]);

    c
      ..save()
      ..translate(0, ruckt);
    final aussen = schmal ? 21.4 : 23.0, innen = schmal ? 16.2 : 17.4;
    _bank(c, m - aussen - 4.4, links: true);
    _bank(c, m + aussen + 4.4);
    final lehnt = 0.09 * kurve;
    // Hinten Can und Merle, vorn Fatma und du, und auf dem Klappsitz Tamme.
    Leute.can.sitze(c, Offset(m - aussen, -1), zeit: t, licht: 0.9, beugt: lehnt, nickt: 0.06 - 0.1 * stoss((t + 1) % 5, 0.8), wippt: gurt < 0.5 ? 1 : 0);
    Leute.merle.sitze(c, Offset(m + aussen, -1), zeit: t, links: true, licht: 0.9, beugt: -lehnt, nickt: 0.05);
    if (!schmal) {
      _klappsitz(c, Offset(m + aussen + 12.6, 0.4));
      Leute.tamme.sitze(c, Offset(m + aussen + 12.6, 0.4), zeit: t, links: true, beugt: -lehnt + 0.12 * gurt, nickt: 0.08);
    }
    _maleKiste(c, Offset(m + x, 0.8), schwankt: 0.012 * math.sin(t * 9));
    final greift = haelt ? sanft(a.seit, 0, 0.12) * (1 - sanft(a.seit, 0.6, 0.9)) : 0.0;
    c
      ..save()
      ..translate(m - innen - 1, 1);
    _duDrin.sitze(c, licht: 1, zeit: t, beugt: lehnt + 0.24 * greift, nickt: 0.04, hand: Offset.lerp(const Offset(5.2, -13.4), const Offset(8.6, -17), greift)!, andere: Offset.lerp(const Offset(4.4, -13.2), const Offset(8.4, -14.6), greift)!);
    c.restore();
    Leute.fatma.sitze(c, Offset(m + innen + 1, 1), zeit: t, links: true, beugt: -lehnt + 0.16 * greift, nickt: 0.05, hand: Offset.lerp(const Offset(5.2, -13.4), const Offset(8.6, -17), greift)!);
    if (schmal) {
      _klappsitz(c, Offset(m + 28.6, 5.4));
      Leute.tamme.sitze(c, Offset(m + 28.6, 5.4), zeit: t, links: true, beugt: -lehnt + 0.12 * gurt, nickt: 0.08);
    }
    // Dann hat Tamme genug und schnallt sie an.
    if (gurt > 0) {
      final p = strich(const Color(0xFF2F3A4C), 1.3), hoch = 14.6 * gurt;
      c
        ..drawPath(Path()..moveTo(m + 11, 2)..lineTo(m + 8.2, 0.8 - hoch * 0.96)..lineTo(m + 8 - 16 * sanft(f, 0.9, 1.2), 0.8 - hoch * 0.98), p)
        ..drawPath(Path()..moveTo(m - 8, 0.8 - 14.4 * sanft(f, 1.15, 1.2))..lineTo(m - 8 - 3 * sanft(f, 1.15, 1.35), 0.8 - 14.4 + 15.8 * sanft(f, 1.15, 1.35)), strich(const Color(0xFF2F3A4C), sanft(f, 1.15, 1.2) * 1.3 + 0.01));
      if (f > 1.3) {
        c
          ..drawRRect(RRect.fromLTRBR(m - 1.8, -14.8, m + 1.8, -12.6, const Radius.circular(0.4)), Paint()..color = const Color(0xFFC0C7CF))
          ..drawRect(Rect.fromLTRB(m - 0.8, -14.2, m + 0.8, -13.2), Paint()..color = const Color(0xFFC0392B));
      }
    }
    c.restore();
  });

  /// Was am Fenster vorbeizieht: Mond, ferne Hänge, nahe Tannen und Schnee, der waagrecht fliegt.
  static void _fahrt(Canvas c, Rect r, double t) {
    c
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF141C36), Color(0xFF3B4A78)]);
    final hang = Path()..moveTo(r.left - 1, r.bottom), nah = Path();
    for (var x = r.left - 1; x <= r.right + 3; x += 3) {
      hang.lineTo(x, r.bottom - 9 - 3 * math.sin((x + t * 5) * 0.09) - 1.6 * math.sin((x + t * 5) * 0.23));
    }
    hang
      ..lineTo(r.right + 3, r.bottom)
      ..close();
    c.drawPath(hang, Paint()..color = const Color(0xFF8C9CC4));
    final weg = t * 46;
    for (var i = ((r.left + weg) / 7 - 2).floor(); i * 7 - weg < r.right + 6; i++) {
      final x = i * 7 - weg, h = 12 + 9 * wuerfel(i);
      nah
        ..moveTo(x - h * 0.24, r.bottom + 1)
        ..lineTo(x, r.bottom - h)
        ..lineTo(x + h * 0.24, r.bottom + 1)
        ..close();
    }
    c.drawPath(nah, Paint()..color = const Color(0xFF1B2C3E));
    for (var i = 0; i < 9; i++) {
      final x = r.right - (t * (60 + 30 * wuerfel(i)) + 50 * wuerfel(i + 3)) % (r.width + 10), y = r.top + r.height * wuerfel(i + 9);
      c.drawLine(Offset(x, y), Offset(x + 3.4, y - 0.4), strich(const Color(0x99FFFFFF), 0.35));
    }
    c.restore();
  }

  static void _bank(Canvas c, double x, {bool links = false}) {
    c
      ..save()
      ..translate(x, 0)
      ..scale(links ? 1 : -1, 1)
      ..drawRRect(RRect.fromLTRBR(-2.4, -21, 1.4, -4, const Radius.circular(1.2)), Paint()..color = const Color(0xFF2F5A50))
      ..drawRRect(RRect.fromLTRBR(-2.4, -7.2, 13.6, -4.2, const Radius.circular(1.2)), Paint()..color = const Color(0xFF3B6E62))
      ..drawRect(const Rect.fromLTRB(-1.4, -4.2, 0.4, 0.6), Paint()..color = const Color(0xFF3A2A28))
      ..drawRect(const Rect.fromLTRB(9.4, -4.2, 11, 0.6), Paint()..color = const Color(0xFF3A2A28))
      ..restore();
  }

  static void _klappsitz(Canvas c, Offset o) => c
    ..drawRRect(RRect.fromLTRBR(o.dx - 6, o.dy - 6.6, o.dx + 5.4, o.dy - 5, const Radius.circular(0.8)), Paint()..color = const Color(0xFF3B6E62))
    ..drawLine(o + const Offset(4.4, -5), o + const Offset(-1, 0), strich(const Color(0xFF3A2A28), 0.9))
    ..drawLine(o + const Offset(-2, -5), o + const Offset(4, 0), strich(const Color(0xFF3A2A28), 0.9));

  /// Die Kiste von Blattgold, achtunddreißig Kilo, zugenagelt.
  void _maleKiste(Canvas c, Offset o, {double schwankt = 0, double g = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..rotate(schwankt)
      ..drawOval(const Rect.fromLTRB(-9, -0.6, 9, 1.2), Paint()..color = const Color(0x59000000))
      ..drawRect(const Rect.fromLTRB(-8, -13.6, 8, 0), Paint()..color = const Color(0xFFB98A52));
    for (var i = 1; i < 4; i++) {
      c.drawLine(Offset(-8, -13.6 + i * 3.4), Offset(8, -13.6 + i * 3.4), strich(const Color(0xFF8E6538), 0.35));
    }
    c
      ..drawRect(const Rect.fromLTRB(-8, -13.6, -5.8, 0), Paint()..color = const Color(0xFFCB9C62))
      ..drawRect(const Rect.fromLTRB(5.8, -13.6, 8, 0), Paint()..color = const Color(0xFFCB9C62))
      ..drawRect(const Rect.fromLTRB(-8.6, -14.6, 8.6, -13.2), Paint()..color = const Color(0xFFD5A86C));
    for (final e in const [Offset(-6.9, -12), Offset(6.9, -12), Offset(-6.9, -1.4), Offset(6.9, -1.4)]) {
      c.drawCircle(e, 0.35, Paint()..color = const Color(0xFF5A6068));
    }
    // Ein halbes Blatt, golden, und der Name.
    c.drawPath(Path()..moveTo(0, -12.2)..quadraticBezierTo(3.6, -9.6, 0, -6)..close(), Paint()..color = const Color(0xFFE8B93C));
    schreibe(c, l.ankunft_g6_kiste, const Offset(0, -3.4), gross: 2.1, farbe: const Color(0xFF4A3020), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1), breite: 30);
    c.restore();
  }

  // ------------------------------------------------------------------ Ist das verboten?

  void _amSchalter(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => _nah(c, b.breit * 0.5, schmal ? 1 : 1.24, () {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_schalter), f = a.fertigHer(_schalter);
    // Eine alte Schalterhalle: grüne Kacheln, darüber Putz, eine Uhr auf kurz vor sieben.
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0xFFB9AC8E));
    for (var r = 0; r < 5; r++) {
      for (var i = -12; i < b.breit / 5 + 12; i++) {
        c.drawRect(Rect.fromLTWH(i * 5.0 + (r.isEven ? 0 : 2.5) + 0.2, -4.6 - r * 4.4, 4.6, 4), Paint()..color = mische(const Color(0xFF4E7A6C), const Color(0xFF5E8C7A), wuerfel(i * 7 + r * 31)));
      }
    }
    c.drawRect(Rect.fromLTRB(-60, -23.2, b.breit + 60, -22), Paint()..color = const Color(0xFF365A4E));
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFF8A7F70), Color(0xFF4A4038), Color(0xFF1B1612)], const [0, 0.35, 1]);
    final u = Offset(m - (schmal ? 17 : 24), -45);
    c
      ..drawCircle(u, 5.4, Paint()..color = const Color(0xFF2F2A2C))
      ..drawCircle(u, 4.7, Paint()..color = const Color(0xFFF4ECD8))
      ..drawLine(u, u + const Offset(-1.6, 2), strich(const Color(0xFF2F2A2C), 0.7))
      ..drawLine(u, u + const Offset(-1.4, -3.4), strich(const Color(0xFF2F2A2C), 0.5));
    // Der Schalter: ein Fenster mit Bogen, dahinter sein Beamter.
    final sx = m + 14, r = Rect.fromLTRB(sx - 11, -39, sx + 11, -13);
    final bogen = Path()..moveTo(r.left, r.bottom)..lineTo(r.left, r.top + 4)..quadraticBezierTo(sx, r.top - 6, r.right, r.top + 4)..lineTo(r.right, r.bottom)..close();
    c
      ..drawPath(bogen, strich(const Color(0xFF6A4634), 4))
      ..drawPath(bogen, Paint()..color = const Color(0xFFFFDC9A))
      ..save()
      ..clipPath(bogen);
    for (var i = 0; i < 15; i++) {
      c.drawRect(Rect.fromLTWH(sx - 10 + (i % 5) * 4.2, -37 + (i ~/ 5) * 4.6, 3.4, 3.8), Paint()..color = mische(const Color(0xFFC79A5C), const Color(0xFFE2C48E), wuerfel(i + 4)));
    }
    // Er blättert. Er hat das noch nie nachschlagen müssen.
    final zuckt = f < 0 ? 0.0 : sanft(f, 0.5, 0.8), blickt = f < 0 ? 0.32 : 0.32 * (1 - zuckt);
    _beamter.male(c, Offset(sx + 4, 0.6 - 0.8 * stoss(f - 0.5, 0.5)), zeit: t, links: true, nickt: blickt, hand: Offset(6 + 1.4 * stoss(a.seit, 0.5), -13.6 - 3 * stoss(a.seit, 0.5) - 3 * stoss(f - 0.95, 0.4)), andere: const Offset(5, -13.4));
    c
      ..restore()
      ..drawRect(Rect.fromLTRB(sx - 13.6, -13.4, sx + 13.6, -11.4), Paint()..color = const Color(0xFF8A5A42))
      ..drawRect(Rect.fromLTRB(sx - 12.4, -11.4, sx + 12.4, 0.6), Paint()..color = const Color(0xFF6A4634))
      ..drawRect(Rect.fromLTRB(sx - 10, -9.6, sx + 10, -1.4), strich(const Color(0xFF4F3428), 0.6));
    _heft(c, Offset(sx - 4, -13.4), a, f);
    schreibe(c, l.ankunft_g6_schalter, Offset(sx, -45.6), gross: 3, farbe: const Color(0xFF3A2C28), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1), breite: 40);
    // Can fragt, und die Kiste steht so lange auf der Waage.
    final wx = m - (schmal ? 18.2 : 25), zx = wx - (schmal ? 8.8 : 9.7);
    c
      ..drawRect(Rect.fromLTRB(wx - 10, 0.2, wx + 10, 2), Paint()..color = const Color(0xFF3F4A56))
      ..drawRect(Rect.fromLTRB(zx - 0.9, -20, zx + 0.9, 1), Paint()..color = const Color(0xFF3F4A56));
    final z = Offset(zx, -23), wiegt = sanft(her, 0.3, 1.4), pendelt = 0.16 * math.exp(-math.max(0, her - 1.2) * 1.6) * math.sin(her * 9);
    c
      ..drawCircle(z, 4.4, Paint()..color = const Color(0xFF3F4A56))
      ..drawCircle(z, 3.7, Paint()..color = const Color(0xFFF4ECD8))
      ..save()
      ..translate(z.dx, z.dy)
      ..rotate(-2.2 + 2.6 * wiegt + pendelt)
      ..drawLine(Offset.zero, const Offset(0, -3), strich(const Color(0xFFC0392B), 0.5))
      ..restore();
    schreibe(c, l.ankunft_g6_kilo, z + const Offset(0, 1.9), gross: 1.5, farbe: const Color(0xFF3A2C28));
    _maleKiste(c, Offset(wx + 0.6, 0.2 - 1.6 * (1 - sanft(her, 0, 0.35))));
    Leute.can.male(c, Offset(m - (schmal ? 6 : 6.6), 2.2), zeit: t, nickt: f > 1.4 ? -0.1 : 0.02, hand: her > 0.8 && a.mal == 0 ? Offset(5.6, -15.4 - 0.6 * math.sin(t * 5)) : null);
    blase(c, Offset(m - 4, -27.6), l.ankunft_g6_verboten, sanft(her, 1, 1.3) * (1 - sanft(f, 1.2, 1.4)), gross: schmal ? 2.9 : 3.3, links: true);
    blase(c, Offset(sx - 1, -24), l.ankunft_g6_nein, sanft(f, 1.5, 1.8), gross: 3.3, links: true);
  });

  /// Das dicke Heft mit allen Vorschriften. Bei jedem Druck fliegt ein Schwung Seiten.
  void _heft(Canvas c, Offset o, Ankunftsstand a, double f) {
    final links = [0.4, 0.9, 1.4, 1.9][math.min(3, a.mal)], rechts = 2.3 - links;
    c
      ..drawPath(Path()..moveTo(o.dx - 7, o.dy)..lineTo(o.dx - 6.6, o.dy - links)..quadraticBezierTo(o.dx - 3, o.dy - links - 0.9, o.dx, o.dy - 0.5)..lineTo(o.dx, o.dy)..close(), Paint()..color = const Color(0xFFF1E6D2))
      ..drawPath(Path()..moveTo(o.dx + 7, o.dy)..lineTo(o.dx + 6.6, o.dy - rechts)..quadraticBezierTo(o.dx + 3, o.dy - rechts - 0.9, o.dx, o.dy - 0.5)..lineTo(o.dx, o.dy)..close(), Paint()..color = const Color(0xFFE6D8BE))
      ..drawRect(Rect.fromLTRB(o.dx - 7.4, o.dy - 0.4, o.dx + 7.4, o.dy + 0.1), Paint()..color = const Color(0xFF7A2C38));
    if (a.mal > 0 && a.seit < 0.62) {
      for (var i = 0; i < 4; i++) {
        final w = ((a.seit - i * 0.05) / 0.42).clamp(0.0, 1.0);
        if (w <= 0 || w >= 1) continue;
        final winkel = math.pi * Curves.easeInOut.transform(w), spitze = o + Offset(6.8 * math.cos(winkel), -6.8 * math.sin(winkel) - 0.8);
        c.drawPath(Path()..moveTo(o.dx, o.dy - 0.6)..quadraticBezierTo(o.dx + 3 * math.cos(winkel) + 1.4 * math.sin(winkel), o.dy - 0.6 - 4.4 * math.sin(winkel), spitze.dx, spitze.dy), strich(i.isEven ? const Color(0xFFF7EFDF) : const Color(0xFFDCCDB0), 0.5));
      }
    }
  }

  // ------------------------------------------------------------------ So schnell gesagt

  void _schnell(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => _nah(c, b.breit * 0.5, schmal ? 1 : 1.24, () {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_marlies), f = a.fertigHer(_marlies);
    Haus.buero(c, b, m, hell: 0.55);
    final tx = m + (schmal ? 20 : 25), zu = f < 0 ? 0.0 : sanft(f, 0.72, 0.86);
    // Die Tür zum Archiv steht offen, dahinter brennt ihre Lampe.
    final auf = a.mal < 1 ? 0.25 : math.max(0.0, 1 - zu);
    Haus.tuer(c, Offset(tx, 0), auf: auf, licht: 0.9 * (1 - zu));
    if (zu > 0) {
      // Bums. Der Kalender wackelt noch.
      for (var i = 0; i < 5; i++) {
        final w = sanft(f, 0.84, 1.3), r = -0.5 - i * 0.55;
        if (w < 1) c.drawLine(Offset(tx, -14) + Offset(math.cos(r), math.sin(r)) * (11 + 5 * w), Offset(tx, -14) + Offset(math.cos(r), math.sin(r)) * (12.6 + 6 * w), strich(const Color(0xFFF1E6D2).withValues(alpha: 1 - w), 0.6));
      }
    }
    c
      ..save()
      ..translate(m - 2, -40)
      ..rotate(zu > 0 && f < 2.6 ? 0.12 * math.exp(-(f - 0.8) * 2.4) * math.sin(f * 16) : 0);
    Haus.kalender(c, Offset.zero, '10', hell: 0.8);
    c.restore();
    // Sie sagt es in einem Atemzug und ist schon unterwegs.
    final n = a.mal, geht = n == 0 ? 0.0 : n == 1 ? 0.5 * sanft(a.seit, 0.05, 0.7) : 0.5 + 0.5 * sanft(a.seit, 0.05, 0.7);
    final start = m + 1.0, x = start + (tx - start) * geht, laeuft = n > 0 && a.seit < 0.7 ? 1.0 : 0.0;
    if (geht < 0.99) {
      Leute.marlies.male(c, Offset(x, 1.6), zeit: t, links: n == 0, weg: (x - start) * 1.6, tempo: laeuft, nickt: n == 0 ? 0.1 * math.sin(her * 22) * (her < 1.4 && her > 0.4 ? 1 : 0) : 0.12, hand: n == 0 ? Offset(4.6, -15 - 1.4 * math.sin(her * 20) * (her < 1.4 ? 1 : 0)) : null);
      if (laeuft > 0) {
        for (var i = 0; i < 3; i++) {
          c.drawLine(Offset(x - 6 - i * 1.4, -6 - i * 5), Offset(x - 11 - i * 1.4, -6 - i * 5), strich(const Color(0x66F1E6D2), 0.5));
        }
      }
    }
    // Der Finger geht hoch, der Mund geht auf, und dann ist sie weg.
    final hebt = n == 0 ? 0.0 : 1 - 0.75 * sanft(f, 1.3, 1.9);
    c
      ..save()
      ..translate(m - (schmal ? 17 : 19), 2);
    _duDrin.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: n > 0 ? -0.08 : 0.04, beugt: 0.05 * hebt, hand: hebt > 0 ? Offset(2 + 4 * hebt, -11 - 10.6 * hebt) : null);
    c.restore();
    blase(c, Offset(m + (schmal ? 1 : -2), -23.6), l.ankunft_g6_schnell, sanft(her, 0.5, 0.62) * (1 - sanft(her, 1.9, 2)) * (n == 0 ? 1 : 0), gross: schmal ? 2.6 : 2.9, links: schmal);
    final spitze = Offset(m - (schmal ? 14 : 16), -26);
    if (n == 1) blase(c, spitze, l.ankunft_g6_wa, sanft(a.seit, 0.1, 0.24), gross: 3.2);
    if (n == 2) blase(c, spitze, f > 1.35 ? l.ankunft_g6_warumleise : l.ankunft_g6_waru, f > 1.35 ? sanft(f, 1.35, 1.6) : sanft(a.seit, 0.1, 0.24), gross: f > 1.35 ? 2.7 : 3.2);
  });

  // ------------------------------------------------------------------ Ganz oben brennt ein Licht

  void _scheibe(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, f = a.fertigHer(_licht), frei = f < 0 ? 0.0 : sanft(f, 0, 0.9), her = a.her(_licht);
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF3A2A28));
    final br = schmal ? 29.0 : 54.0, r = Rect.fromLTRB(m - br, -b.hoch * 0.86, m + br, -13);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)));
    _berg(c, r, t, schmal);
    // Beschlagen, bis eine Hand darüberwischt.
    if (frei < 1) {
      c.saveLayer(r, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - frei));
      verlauf(c, r, const [Color(0xF26F7C98), Color(0xF29AA5BC), Color(0xF2B8BFCE)]);
      for (var i = 0; i < 16; i++) {
        final x = r.left + r.width * wuerfel(i + 3), y = r.top + r.height * wuerfel(i + 60);
        c.drawLine(Offset(x, y), Offset(x + 0.3, y + 3 + 5 * wuerfel(i)), strich(const Color(0x4DFFFFFF), 0.4));
      }
      final weg = Paint()..blendMode = BlendMode.clear, gr = schmal ? 7.5 : 8.5;
      for (final (i, o) in a.spuren.indexed) {
        final p = Offset(o.dx * b.breit, o.dy * (b.hoch + b.tief) - b.hoch);
        c.drawOval(Rect.fromCenter(center: p, width: gr * (1.8 + 0.3 * wuerfel(i)), height: gr * (1.5 + 0.3 * wuerfel(i + 5))), weg);
      }
      c.restore();
    }
    c.restore();
    c
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), strich(const Color(0xFFC9B793), 2.6))
      ..drawRRect(RRect.fromRectAndRadius(r.deflate(1.4), const Radius.circular(3)), strich(const Color(0xFF8A6A48), 0.5));
    // Vor der Scheibe: Merle zeigt hinauf. Du schaust. Keiner sagt etwas.
    final zeigt = f < 0 ? 0.0 : sanft(f, 0.4, 0.9), wischt = a.hand != null && a.weit < 1;
    verlauf(c, Rect.fromLTRB(-1, -13, b.breit + 1, b.tief + 1), const [Color(0xFF7C4A36), Color(0xFF3A2420), Color(0xFF1B1210)], const [0, 0.4, 1]);
    c.drawRect(Rect.fromLTRB(-1, -13.4, b.breit + 1, -11.8), Paint()..color = const Color(0xFF9A6446));
    final wippt = 0.2 * math.sin(t * 10) * math.sin(t * 2.1), mx = m - (schmal ? 20 : 33), dx = m + (schmal ? 21 : 33);
    if (!schmal) {
      Leute.can.male(c, Offset(mx - 13, 7 + wippt), zeit: t, licht: 0.6, nickt: -0.12 * zeigt);
      Leute.fatma.male(c, Offset(dx + 13, 7 + wippt), zeit: t, links: true, licht: 0.6, nickt: -0.1 * zeigt);
    }
    Leute.merle.male(c, Offset(mx, 8 + wippt), zeit: t, licht: 0.66 + 0.1 * zeigt, nickt: -0.18 * zeigt, hand: Offset.lerp(const Offset(2, -11), const Offset(7.4, -26), zeigt));
    c
      ..save()
      ..translate(dx, 8 + wippt)
      ..scale(-1, 1);
    final o = a.hand, h = wischt && o != null ? Offset(dx - o.dx * b.breit, o.dy * (b.hoch + b.tief) - b.hoch - 8) : null;
    _duDrin.male(c, weg: 0, tempo: 0, licht: 0.66 + 0.1 * zeigt, zeit: t, nickt: -0.16 * zeigt, hand: f < 0 && her > 0.8 ? h ?? Offset(7, -25 + math.sin(t * 3)) : null);
    c.restore();
  }

  /// Ein Hang voller Tannen, und wo der Wald aufhört, ein einziges Fenster.
  static void _berg(Canvas c, Rect r, double t, bool schmal) {
    verlauf(c, r, const [Color(0xFF0D1428), Color(0xFF2A3560), Color(0xFF55629A)]);
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(r.left + r.width * wuerfel(i + 90), r.top + r.height * 0.5 * wuerfel(i + 140)), 0.2 + 0.2 * wuerfel(i), Paint()..color = Colors.white.withValues(alpha: 0.4 + 0.4 * math.sin(t * 1.4 + i).abs()));
    }
    // Der Gipfel steht fast still, der Wald davor zieht.
    final g = Offset(r.left + r.width * (schmal ? 0.6 : 0.62), r.top + r.height * 0.24);
    double hoehe(double x) {
      final d = (x - g.dx).abs() / r.width;
      return g.dy + r.height * (1.18 * d - 0.3 * d * d) + 0.8 * math.sin(x * 0.7);
    }

    final berg = Path()..moveTo(r.left, r.bottom);
    for (var x = r.left; x <= r.right + 1; x += 1.5) {
      berg.lineTo(x, hoehe(x));
    }
    c.drawPath(berg..lineTo(r.right + 1, r.bottom)..close(), Paint()..shader = ui.Gradient.linear(Offset(0, g.dy), Offset(0, r.bottom), const [Color(0xFFB9C6E6), Color(0xFF6F7FAE)]));
    for (var reihe = 0; reihe < 4; reihe++) {
      final p = Path(), weg = t * (1.2 + reihe * 2.6), w = 4.2 + reihe * 1.9, unten = r.height * (0.3 + 0.2 * reihe);
      for (var i = ((r.left + weg) / w - 1).floor(); i * w - weg < r.right + 4; i++) {
        final x = i * w - weg, y = math.max(hoehe(x) + 5.6, g.dy + unten + r.height * 0.05 * math.sin(x * 0.12 + reihe)), h = (4 + reihe * 2.4) * (0.8 + 0.5 * wuerfel(i + reihe * 50));
        p
          ..moveTo(x - h * 0.28, y + 1)
          ..lineTo(x, y - h)
          ..lineTo(x + h * 0.28, y + 1)
          ..close();
      }
      c.drawPath(p, Paint()..color = mische(const Color(0xFF4A5E86), const Color(0xFF111C2E), reihe / 3));
    }
    // Das Licht.
    final an = 0.82 + 0.18 * math.sin(t * 2.2), h = g + const Offset(0, 0.6);
    schein(c, h, 15, const Color(0xFFFFD489), 0.62 * an);
    c
      ..drawPath(Path()..moveTo(h.dx - 3, h.dy + 1)..lineTo(h.dx - 3, h.dy - 2)..lineTo(h.dx, h.dy - 4)..lineTo(h.dx + 3, h.dy - 2)..lineTo(h.dx + 3, h.dy + 1)..close(), Paint()..color = const Color(0xFF1A2236))
      ..drawRect(Rect.fromLTRB(h.dx - 0.9, h.dy - 1.8, h.dx + 0.9, h.dy + 0.2), Paint()..color = const Color(0xFFFFE7A6));
    // Nahe Stämme huschen vorbei, und waagrecht der Schnee.
    for (var i = 0; i < 2; i++) {
      final x = r.right + 20 - (t * 58 + i * 71) % (r.width + 90);
      c.drawPath(Path()..moveTo(x - 7, r.bottom + 1)..lineTo(x, r.bottom - r.height * 0.52)..lineTo(x + 7, r.bottom + 1)..close(), Paint()..color = const Color(0xFF0B1322));
    }
    for (var i = 0; i < 16; i++) {
      final x = r.right - (t * (40 + 30 * wuerfel(i)) + 90 * wuerfel(i + 3)) % (r.width + 10), y = r.top + r.height * wuerfel(i + 9);
      c.drawLine(Offset(x, y), Offset(x + 2.6, y - 0.5), strich(const Color(0x99FFFFFF), 0.4));
    }
  }

  // ------------------------------------------------------------------ Endstation

  /// Wann wer ausgestiegen ist.
  final _raus = <double>[];

  void _endstation(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, still = a.i == _still ? a.her(_still) : -1.0, tuer = schmal ? m - 21 : m - 25, dunkel = still < 0 ? 0.0 : sanft(still, 0.6, 3);
    final soll = a.i == _halt ? a.mal : 5;
    while (_raus.length < soll) {
      _raus.add(a.i == _halt && _raus.length == soll - 1 ? t - a.seit : t - 9);
    }
    Winter.himmel(c, b);
    // Der Berg hinter dem Bahnhof, mit demselben Licht.
    final g = Offset(m + (schmal ? 8 : 30), -b.hoch * 0.74);
    final berg = Path()..moveTo(-1, 1);
    for (var x = -1.0; x <= b.breit + 3; x += 3) {
      berg.lineTo(x, math.min(-16, g.dy + (x - g.dx).abs() * 0.62 + 1.4 * math.sin(x * 0.4)));
    }
    c.drawPath(berg..lineTo(b.breit + 3, 1)..close(), Paint()..color = const Color(0xFF46557F));
    final wald = Path();
    for (var i = 0; i < b.breit / 2.6; i++) {
      final x = i * 2.6, grenze = math.min(-14.0, g.dy + 7 + (x - g.dx).abs() * 0.62);
      for (var k = 0; k < 4; k++) {
        final y = grenze + (k + wuerfel(i * 5 + k)) * 6.4, h = 5 + 3 * wuerfel(i + k * 9);
        if (y > -8) break;
        wald
          ..moveTo(x - h * 0.26, y)
          ..lineTo(x, y - h)
          ..lineTo(x + h * 0.26, y)
          ..close();
      }
    }
    c.drawPath(wald, Paint()..color = const Color(0xFF22314E));
    schein(c, g, 13 + 5 * dunkel, const Color(0xFFFFD489), 0.55 + 0.25 * dunkel);
    c
      ..drawPath(Path()..moveTo(g.dx - 2.6, g.dy + 1.6)..lineTo(g.dx - 2.6, g.dy - 1.4)..lineTo(g.dx, g.dy - 3.2)..lineTo(g.dx + 2.6, g.dy - 1.4)..lineTo(g.dx + 2.6, g.dy + 1.6)..close(), Paint()..color = const Color(0xFF18203A))
      ..drawRect(Rect.fromLTRB(g.dx - 0.8, g.dy - 1.2, g.dx + 0.8, g.dy + 0.6), Paint()..color = const Color(0xFFFFE7A6));
    schnee(c, b, t, flocken: 60, wind: -3, tempo: 7);
    _wagen(c, b, tuer, a, dunkel);
    Winter.boden(c, b, 0);
    if (dunkel < 1) c.drawPath(Path()..moveTo(tuer - 4, 0.4)..lineTo(tuer + 4, 0.4)..lineTo(tuer + 9, 8)..lineTo(tuer - 8, 8)..close(), Paint()..color = const Color(0xFFFFD489).withValues(alpha: 0.4 * (1 - dunkel)));

    // Der Lautsprecher am Mast. Er spricht, dann knackt er, dann schneit es weiter.
    final lx = b.breit - (schmal ? 5 : m - 53), kopf = Offset(lx - 3, -36), spricht = a.i == _halt ? sanft(a.her(_halt), 0.3, 0.6) * (1 - sanft(a.her(_halt), 6, 6.6)) : 0.0;
    c
      ..drawLine(Offset(lx, 0.6), Offset(lx, -41), strich(const Color(0xFF1B2236), 1.3))
      ..drawLine(Offset(lx, -36), Offset(lx - 3, -36), strich(const Color(0xFF1B2236), 1))
      ..drawPath(Path()..moveTo(kopf.dx, kopf.dy - 1.6)..lineTo(kopf.dx - 6, kopf.dy - 4)..lineTo(kopf.dx - 6, kopf.dy + 4.6)..lineTo(kopf.dx, kopf.dy + 1.8)..close(), Paint()..color = const Color(0xFF8C98AE))
      ..drawOval(Rect.fromCenter(center: kopf + const Offset(-6, 0.3), width: 2.2, height: 8.8), Paint()..color = const Color(0xFF2B3550))
      ..drawPath(Path()..moveTo(kopf.dx - 6, kopf.dy - 4)..quadraticBezierTo(kopf.dx - 2.6, kopf.dy - 4.6, kopf.dx + 0.4, kopf.dy - 1.6)..lineTo(kopf.dx - 0.2, kopf.dy - 1.2)..close(), Paint()..color = Winter.weiss)
      ..drawOval(Rect.fromCenter(center: Offset(lx, -41.2), width: 3.4, height: 1.6), Paint()..color = Winter.weiss);
    for (var i = 0; i < 3 && spricht > 0; i++) {
      final v = (t * 0.7 + i / 3) % 1;
      c.drawArc(Rect.fromCircle(center: kopf + const Offset(-6, 0.3), radius: 3 + 11 * v), math.pi - 0.6, 1.2, false, strich(const Color(0xFFFFE3A0).withValues(alpha: 0.8 * (1 - v) * spricht), 0.6));
    }
    if (still >= 0 && still < 1.2) {
      for (var i = 0; i < 4; i++) {
        final r = math.pi * (0.75 + i * 0.17), w = sanft(still, 0, 0.6);
        c.drawLine(kopf + const Offset(-6, 0) + Offset(math.cos(r), -math.sin(r)) * (4 + 2 * w), kopf + const Offset(-6, 0) + Offset(math.cos(r), -math.sin(r)) * (5.4 + 3 * w), strich(const Color(0xFFFFE3A0).withValues(alpha: 1 - w), 0.5));
      }
    }

    // Einer nach dem anderen steigt aus: Merle, Can, Fatma, du, und Tamme mit der Kiste.
    final ziel = schmal ? const [42.0, 34.2, 26.4, 18.8, 1.0] : const [56.0, 45.0, 34.0, 22.0, 3.0];
    for (var j = 4; j >= 0; j--) {
      if (j >= _raus.length) continue;
      final w = t - _raus[j], dauer = 0.5 + ziel[j] / 24, geht = ((w - 0.15) / dauer).clamp(0.0, 1.0), x = tuer + ziel[j] * geht, y = -2.6 + (4.6 + (j.isEven ? 0.8 : 0)) * sanft(w, 0.05, 0.4), auf = still < 0 ? 0.0 : sanft(still, 0.4 + j * 0.12, 1.1 + j * 0.12), nick = -0.2 * auf, hell = 0.75 - 0.18 * dunkel;
      final tempo = geht < 1 ? 1.0 : 0.0, weg = ziel[j] * geht;
      switch (j) {
        case 0:
          Leute.merle.male(c, Offset(x, y), zeit: t, weg: weg, tempo: tempo, licht: hell, nickt: nick);
        case 1:
          Leute.can.male(c, Offset(x, y), zeit: t, weg: weg, tempo: tempo, licht: hell, nickt: nick);
        case 2:
          Leute.fatma.male(c, Offset(x, y), zeit: t, weg: weg, tempo: tempo, licht: hell, nickt: nick);
        case 3:
          c
            ..save()
            ..translate(x, y);
          _du.male(c, weg: weg, tempo: tempo, licht: hell, zeit: t, nickt: nick);
          c.restore();
        default:
          _maleKiste(c, Offset(x + 8.6, y - 0.6), g: 0.82);
          Leute.tamme.male(c, Offset(x - 2, y + 0.4), zeit: t, weg: weg, tempo: tempo, licht: hell, nickt: nick, hand: const Offset(5, -13), andere: const Offset(5.4, -12));
      }
    }
    schnee(c, b, t + 40, flocken: 36, wind: -5, tempo: 12);
  }

  /// Der Zug, der nur aus einem einzigen Wagen besteht. Am Ende geht ein Fenster nach dem anderen aus.
  static void _wagen(Canvas c, Buehne b, double tuer, Ankunftsstand a, double dunkel) {
    const rot = Color(0xFF9A3438), tief = Color(0xFF6E2229), creme = Color(0xFFE6D8B8);
    final l = tuer - 30, r = tuer + 58;
    c
      ..drawRect(Rect.fromLTRB(-1, -3, b.breit + 1, 1), Paint()..color = const Color(0xFF1A2136))
      ..drawRRect(RRect.fromLTRBR(l, -35, r, -4, const Radius.circular(4)), Paint()..color = rot)
      ..drawRRect(RRect.fromLTRBAndCorners(l, -35, r, -17, topLeft: const Radius.circular(4), topRight: const Radius.circular(4)), Paint()..color = creme)
      ..drawRect(Rect.fromLTRB(l + 0.4, -17.4, r - 0.4, -16.4), Paint()..color = tief)
      ..drawPath(Path()..moveTo(l - 1, -34)..quadraticBezierTo(l + 2, -38.6, l + 10, -38.8)..lineTo(r - 10, -38.8)..quadraticBezierTo(r - 2, -38.6, r + 1, -34)..close(), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(l + 1, -34.6, r - 1, -33.6), Paint()..color = const Color(0xFF7E8AA8));
    for (var i = 0; i < 8; i++) {
      final x = l + 4 + i * 10.4;
      if (x > tuer - 13 && x < tuer + 5.4) continue;
      final an = 1 - ((dunkel * 8.4 - i * 0.9).clamp(0.0, 1.0));
      final f = Rect.fromLTRB(x, -31, x + 8, -19.6);
      if (f.right > r - 2) break;
      c
        ..drawRRect(RRect.fromRectAndRadius(f.inflate(0.7), const Radius.circular(1.6)), Paint()..color = tief)
        ..drawRRect(RRect.fromRectAndRadius(f, const Radius.circular(1.2)), Paint()..color = mische(const Color(0xFF26304E), const Color(0xFFFFD88C), an))
        ..drawLine(Offset(f.left, -28), Offset(f.right, -28), strich(tief, 0.4));
    }
    final an = 1 - ((dunkel * 8.4 - 7).clamp(0.0, 1.0)), t = Rect.fromLTRB(tuer - 4.6, -31.4, tuer + 4.6, -2.6);
    c
      ..drawRect(t.inflate(0.8), Paint()..color = tief)
      ..drawRect(t, Paint()..color = mische(const Color(0xFF1A2136), const Color(0xFFFFCF80), an))
      ..drawRect(Rect.fromLTRB(tuer - 5.6, -2.6, tuer + 5.6, -1.4), Paint()..color = const Color(0xFF3A4562));
    // Räder, halb im Schnee, und vorn der Scheinwerfer.
    for (final x in [l + 10, l + 18, r - 18, r - 10]) {
      c
        ..drawCircle(Offset(x, -2.4), 3, Paint()..color = const Color(0xFF141A2C))
        ..drawCircle(Offset(x, -2.4), 1.2, Paint()..color = const Color(0xFF3A4562));
    }
    schein(c, Offset(r - 1.4, -10), 12, const Color(0xFFFFEFC0), 0.6 * an);
    c.drawCircle(Offset(r - 1.4, -10), 1.4, Paint()..color = mische(const Color(0xFF3A4562), const Color(0xFFFFF4D0), an));
  }
}
