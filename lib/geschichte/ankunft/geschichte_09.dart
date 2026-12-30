import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Ist schon Donnerstag?: zwei Cent, die immer fehlen, eine Schere, ein neunter Stuhl und ein langer Weg durch den Schnee,
/// auf dem Marlies eine Frage nicht gestellt hat.
class AnkunftMittwochs extends Ankunftsbild {
  AnkunftMittwochs(super.look);

  static const _marken = 0, _schere = 1, _bus = 2, _tee = 3, _weiter = 4;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_studio', 'atmo_schnee', 'atmo_schnee', 'atmo_hanghaus'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 3,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g9_kleben, Icons.local_post_office_outlined, mal: 3, pause: 0.8, ab: 1.4, klang: (n) {
        Klang.instanz
          ..spiele('zettel', laut: 0.5)
          ..spiele('stempel', varianten: 3, laut: 0.8, nach: const Duration(milliseconds: 420));
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 4.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g9_schneiden, Icons.content_cut_rounded, mal: 3, pause: 0.8, ab: 1.2, klang: (_) => Klang.instanz.spiele('ding_schnitt', laut: 0.8)),
    ),
    Augenblick(
      zeile: 2,
      nach: 1,
      klang: () => Klang.instanz.einmal('szene_busfort', laut: 0.5, nach: const Duration(milliseconds: 900)),
      tat: Tat.halten((l) => l.ankunft_g9_gehen, Icons.directions_walk_rounded, dauer: 7, ab: 3, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.55, spuerbar: false)),
    ),
    Augenblick(
      zeile: 3,
      nach: 2,
      tat: Tat.tippen((l) => l.ankunft_g9_tee, Icons.emoji_food_beverage_outlined, mal: 2, pause: 1.2, ab: 0.8, klang: (n) => Klang.instanz.spiele(n == 1 ? 'hand_becher' : 'eigen_seufzt', laut: n == 1 ? 0.7 : 0.5)),
    ),
    Augenblick(
      zeile: 4,
      nach: 2.4,
      tat: Tat.halten((l) => l.ankunft_g9_hinterher, Icons.directions_walk_rounded, dauer: 6.5, ab: 1.4, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.55, spuerbar: false)),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.05), _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _marken:
        _zweiCent(c, b, a, schmal);
      case _schere:
        _heddasSchere(c, b, a, schmal);
      default:
        _zuFuss(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Zwei Cent

  void _zweiCent(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, f = a.fertigHer(_marken);
    // Eine Tischplatte von oben, mit Lampenlicht darauf.
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF5E3E2E));
    for (var i = 0; i < 12; i++) {
      final y = -b.hoch + i * 13.0;
      c
        ..drawLine(Offset(-1, y), Offset(b.breit + 1, y), strich(const Color(0xFF432B20), 0.5))
        ..drawLine(Offset(b.breit * wuerfel(i), y + 5), Offset(b.breit * wuerfel(i) + 26, y + 5.4), strich(const Color(0x33301C14), 0.5));
    }
    schein(c, Offset(m, -34), schmal ? 60 : 84, const Color(0xFFFFE0A0), 0.42);
    final orte = schmal ? const [(-13.5, -52.0, -0.09), (13.0, -46.0, 0.07), (-3.0, -19.0, -0.03)] : const [(-39.0, -33.0, -0.07), (0.0, -35.0, 0.03), (39.0, -32.0, 0.08)];
    for (final (i, (x, y, w)) in orte.indexed) {
      c
        ..save()
        ..translate(m + x, y)
        ..rotate(w)
        ..scale(schmal ? 0.86 : 1.06);
      _rechnung(c, i);
      if (a.mal > i) _marke(c, i, a.mal == i + 1 ? a.seit : 9);
      c.restore();
    }
    // Und so sieht der Absender aus. Immer derselbe.
    if (f > 0.9) {
      final w = sanft(f, 0.9, 1.35), o = Offset(m + (schmal ? 6 : 0), (schmal ? -34.0 : -16) + 40 * (1 - w));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(-0.07 + 0.01 * math.sin(t * 1.4))
        ..drawRect(const Rect.fromLTRB(-20, -11, 22.6, 13.6), Paint()..color = const Color(0x4D000000))
        ..drawRect(const Rect.fromLTRB(-21.6, -12.4, 21.6, 12.4), Paint()..color = const Color(0xFFF4EBD8))
        ..drawPath(Path()..moveTo(-21.6, -12.4)..lineTo(0, 2)..lineTo(21.6, -12.4), strich(const Color(0xFFD6C7A8), 0.5));
      schreibe(c, l.ankunft_g9_absender, const Offset(0, 1.6), gross: 4.6, farbe: const Color(0xFF3A3F6E), stil: _hand, breite: 40);
      c.restore();
    }
  }

  void _rechnung(Canvas c, int i) {
    c
      ..drawRect(const Rect.fromLTRB(-13.4, -17.4, 16, 20.4), Paint()..color = const Color(0x40000000))
      ..drawRect(const Rect.fromLTRB(-15, -19, 15, 19), Paint()..color = const Color(0xFFF7F0DF))
      ..drawRect(const Rect.fromLTRB(-15, -19, 15, -12.4), Paint()..color = const Color(0xFF2F4F56));
    schreibe(c, l.ankunft_g9_kontor, const Offset(0, -15.6), gross: 3.6, farbe: const Color(0xFFF1E6D2), stil: _titel, breite: 28);
    for (var k = 0; k < 6; k++) {
      final y = -9 + k * 2.6, laenge = 9 + 7 * wuerfel(i * 9 + k);
      c
        ..drawLine(Offset(-12.6, y), Offset(-12.6 + laenge, y), strich(const Color(0xFFB8AE9C), 0.7))
        ..drawLine(Offset(12.6 - 3 - 2 * wuerfel(i * 5 + k), y), Offset(12.6, y), strich(const Color(0xFF8C8374), 0.7));
    }
    c.drawLine(const Offset(-12.6, 6.8), const Offset(12.6, 6.8), strich(const Color(0xFF6A6258), 0.35));
    schreibe(c, l.ankunft_g9_fehlt, const Offset(-4.4, 12.4), gross: 2.8, farbe: const Color(0xFFB2333C), breite: 16);
  }

  static void _marke(Canvas c, int i, double seit) {
    final w = Curves.easeIn.transform((seit / 0.3).clamp(0.0, 1.0)), f = const [Color(0xFF3F6B8A), Color(0xFF5E8A5A), Color(0xFFA3563C)][i];
    c
      ..save()
      ..translate(9 + 6 * (1 - w), 12.6 - 16 * (1 - w))
      ..scale(1 + 0.9 * (1 - w))
      ..rotate(0.08 - i * 0.07 + 0.5 * (1 - w))
      ..drawRect(const Rect.fromLTRB(-4, -5, 4, 5), Paint()..color = const Color(0xFFFDF8EC));
    final zacken = <Offset>[for (var k = 0; k < 6; k++) ...[Offset(-3.4 + k * 1.36, -5), Offset(-3.4 + k * 1.36, 5)], for (var k = 0; k < 7; k++) ...[Offset(-4, -4.2 + k * 1.4), Offset(4, -4.2 + k * 1.4)]];
    for (final z in zacken) {
      c.drawCircle(z, 0.36, Paint()..color = const Color(0xFFF7F0DF));
    }
    c
      ..drawRect(const Rect.fromLTRB(-3, -4, 3, 4), Paint()..color = f)
      ..drawPath(Path()..moveTo(-3, 4)..lineTo(-3, 1.6)..lineTo(-0.8, -0.8)..lineTo(0.8, 1)..lineTo(3, -0.6)..lineTo(3, 4)..close(), Paint()..color = mische(f, Colors.white, 0.35));
    schreibe(c, '2', const Offset(1.6, -2), gross: 3, farbe: const Color(0xFFFDF8EC), stil: _titel);
    if (seit > 0.42) {
      final p = strich(const Color(0xB32A2430), 0.4);
      c
        ..drawCircle(const Offset(-3.4, -2.6), 3.2, p)
        ..drawCircle(const Offset(-3.4, -2.6), 2.2, p);
      for (var k = 0; k < 3; k++) {
        c.drawLine(Offset(-0.4, -3.8 + k * 1.2), Offset(4.4, -3.4 + k * 1.2), p);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Fünfundzwanzig Jahre lang die Schere

  void _heddasSchere(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, f = a.fertigHer(_schere), g = schmal ? 1.0 : 1.3;
    heran(c, m, g, () {
      c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0xFF3E3A4C));
      // Gelochte Platten an der Wand, ein Regal voller Bänder.
      for (var x = -57.0; x < b.breit + 60; x += 3) {
        c.drawLine(Offset(x, -b.hoch), Offset(x, -15), strich(const Color(0x33201C2A), 0.4));
      }
      c.drawRect(Rect.fromLTRB(-60, -15, b.breit + 60, 1), Paint()..color = const Color(0xFF2C2936));
      verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFF5A4438), Color(0xFF2E221E), Color(0xFF17110F)], const [0, 0.35, 1]);
      for (final y in const [-44.0, -55.0]) {
        c.drawRect(Rect.fromLTRB(m - 27, y, m + 29, y + 1.1), Paint()..color = const Color(0xFF6D4636));
        for (var i = 0; i < 15; i++) {
          final h = 7 + 1.4 * wuerfel(i + y), x = m - 26 + i * 3.6;
          c
            ..drawRect(Rect.fromLTRB(x, y - h, x + 3, y), Paint()..color = const [Color(0xFF7A3B48), Color(0xFF3F5E78), Color(0xFF8A7A4C), Color(0xFF4E6A5A), Color(0xFFB9A98E)][(wuerfel(i * 3 + y) * 5).floor()])
            ..drawRect(Rect.fromLTRB(x + 0.6, y - h * 0.7, x + 2.4, y - h * 0.4), Paint()..color = const Color(0xFFE8DCC2));
        }
      }
      // Das rote Licht über der Maschine, das große Tonbandgerät mit zwei Spulen.
      final x0 = m + 12, n = a.mal, dreht = t * 0.8 + n * 1.4 + 2.6 * (n > 0 ? sanft(a.seit, 0.35, 1.1) : 0);
      c
        ..drawRRect(RRect.fromLTRBR(x0 - 17, -36, x0 + 15, -13, const Radius.circular(1.6)), Paint()..color = const Color(0xFFB9BDB4))
        ..drawRRect(RRect.fromLTRBR(x0 - 16, -35, x0 + 14, -14, const Radius.circular(1)), Paint()..color = const Color(0xFF8E948E));
      final o1 = Offset(x0 - 8.6, -27.4), o2 = Offset(x0 + 6.6, -27.4);
      c.drawPath(Path()..moveTo(o1.dx - 4.6, o1.dy + 3)..lineTo(x0 - 5, -16.6)..lineTo(x0 + 3, -16.6)..lineTo(o2.dx + 4.6, o2.dy + 3), strich(const Color(0xFF4A2A20), 0.6));
      _spule(c, o1, 5.6 - n * 0.3, dreht);
      _spule(c, o2, 4.4 + n * 0.3, dreht * 1.2);
      for (var i = 0; i < 3; i++) {
        c.drawRect(Rect.fromLTRB(x0 - 4.4 + i * 2.6, -18.4, x0 - 2.8 + i * 2.6, -15.4), Paint()..color = const Color(0xFF3A3E3E));
      }
      c.drawCircle(Offset(x0 + 11.6, -16.4), 0.9, Paint()..color = const Color(0xFFE2453C));
      c
        ..drawRect(Rect.fromLTRB(m - 8, -13.2, m + 30, -11.4), Paint()..color = const Color(0xFF8A5A42))
        ..drawRect(Rect.fromLTRB(m - 5, -11.4, m - 3.4, 1), Paint()..color = const Color(0xFF5A3A2C))
        ..drawRect(Rect.fromLTRB(m + 26, -11.4, m + 27.6, 1), Paint()..color = const Color(0xFF5A3A2C));
      // Das Band läuft zu ihr herüber, und schnipp.
      final schnipp = stoss(a.seit, 0.34), hx = m - 13.0, y = -15.8;
      final ende = n > 0 && a.seit < 0.9 ? m - 3.4 + 0 : m - 3.4 - 5.6 * (n == 0 ? 1 : sanft(a.seit, 0.9, 1.4));
      c.drawLine(Offset(x0 - 5, -16.6), Offset(ende, y), strich(const Color(0xFF4A2A20), 0.7));
      // Was sie abschneidet, liegt am Boden und wird mehr.
      for (var k = 0; k < n; k++) {
        final faellt = k == n - 1 ? sanft(a.seit, 0.1, 0.8) : 1.0, o = Offset(m - 4.6 - k * 5.6 * faellt, y + (y.abs() + 1.6 + k % 2) * faellt);
        final p = Path()..moveTo(o.dx - 3, o.dy);
        for (var q = 0; q < 26; q++) {
          p.lineTo(o.dx - 3 + q * 0.26 + 1.1 * math.sin(q * 0.9 + k), o.dy - 1 + 1.1 * math.cos(q * 0.9 + k));
        }
        c.drawPath(p, strich(const Color(0xFF6A3E2C), 0.45));
      }
      schein(c, Offset(m - 4, -20), 20, const Color(0xFFFFE0A0), 0.3);
      Leute.hedda.male(
        c,
        Offset(hx, 1.6),
        zeit: t,
        nickt: 0.16 + 0.05 * schnipp,
        beugt: 0.05,
        hand: Offset(8 + 0.4 * schnipp, -18.4),
        andere: const Offset(6, -17),
        inDerHand: (c) {
          for (final s in const [-1.0, 1.0]) {
            final w = s * (0.34 * (1 - schnipp));
            c
              ..save()
              ..rotate(w)
              ..drawLine(Offset.zero, const Offset(5, 0), strich(const Color(0xFFD5DCE2), 0.8))
              ..drawCircle(Offset(-1.4, s * 0.9), 1, strich(const Color(0xFF2B2430), 0.6))
              ..restore();
          }
        },
      );
    });
    // Und ganz oben im Haus auf dem Berg stehen neun Stühle.
    if (f > 1.2) {
      final w = sanft(f, 1.2, 2);
      c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = Color.fromRGBO(15, 12, 20, w));
      if (w > 0.6) {
        final da = sanft(w, 0.6, 1), an = sanft(f, 2.2, 2.7), schritt = schmal ? 6.7 : 12.0, x9 = m + 4 * schritt;
        c.drawPath(Path()..moveTo(x9 - 1.6, -b.hoch)..lineTo(x9 + 1.6, -b.hoch)..lineTo(x9 + 9, 2)..lineTo(x9 - 9, 2)..close(), Paint()..color = const Color(0xFFFFE3A0).withValues(alpha: 0.2 * an));
        c.drawOval(Rect.fromCenter(center: Offset(x9, 1.2), width: 18, height: 3.6), Paint()..color = const Color(0xFFFFE3A0).withValues(alpha: 0.24 * an));
        for (var i = 0; i < 9; i++) {
          final x = m + (i - 4) * schritt, letzter = i == 8, hell = letzter ? 0.25 + 0.75 * an : 0.24;
          _stuhlVorn(c, Offset(x, 1), mische(const Color(0xFF15111B), const Color(0xFFB98A5C), hell * da), schmal ? 0.92 : 1.3);
          schreibe(c, '${i + 1}', Offset(x, schmal ? -14.4 : -21), gross: schmal ? 2.6 : 3.6, farbe: const Color(0xFFF1E6D2), stil: _titel, alpha: (letzter ? 0.4 + 0.6 * an : 0.3) * da);
        }
      }
    }
  }

  static void _spule(Canvas c, Offset o, double voll, double w) {
    c
      ..drawCircle(o, 6.6, Paint()..color = const Color(0xFFDDE1DB))
      ..drawCircle(o, voll, Paint()..color = const Color(0xFF4A2A20))
      ..drawCircle(o, 2.4, Paint()..color = const Color(0xFFDDE1DB));
    for (var i = 0; i < 3; i++) {
      final r = w + i * math.pi * 2 / 3;
      c.drawLine(o + Offset(math.cos(r), math.sin(r)) * 2, o + Offset(math.cos(r), math.sin(r)) * 6.2, strich(const Color(0xFFB9BDB4), 1));
    }
    c.drawCircle(o, 0.8, Paint()..color = const Color(0xFF3A3E3E));
  }

  static void _stuhlVorn(Canvas c, Offset o, Color f, double g) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRRect(RRect.fromLTRBR(-3, -13.6, 3, -9.4, const Radius.circular(0.8)), Paint()..color = f)
      ..drawRect(const Rect.fromLTRB(-2.8, -10, -2, 0), Paint()..color = f)
      ..drawRect(const Rect.fromLTRB(2, -10, 2.8, 0), Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(-3.4, -6.8, 3.4, -5.2, const Radius.circular(0.5)), Paint()..color = mische(f, Colors.white, 0.1))
      ..restore();
  }

  // ------------------------------------------------------------------ Den Rest zu Fuß

  static const _bisTee = 96.0, _bisTor = 188.0;

  void _zuFuss(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, weg = _bisTee * a.anteil(_bus) + (_bisTor - _bisTee) * a.anteil(_weiter), m = b.breit * (schmal ? 0.4 : 0.42), steil = 0.13 * sanft(weg, 4, 50) * (1 - sanft(weg, 150, 184));
    Winter.himmel(c, b);
    for (var i = 0; i < 30; i++) {
      c.drawCircle(Offset(b.breit * wuerfel(i + 9), -b.hoch * (0.45 + 0.55 * wuerfel(i + 33))), 0.16 + 0.2 * wuerfel(i), Paint()..color = Colors.white.withValues(alpha: 0.5));
    }
    // Hügel mit Wald, dahinter noch einer.
    for (final (k, (tief, farbe)) in const [(0.12, Color(0xFF36446E)), (0.3, Color(0xFF28355A))].indexed) {
      final p = Path()..moveTo(-1, 40), tannen = Path();
      double h(double x) => -(24 - k * 9) - 7 * math.sin((x + weg * tief) * 0.035 + k * 2) - 0.1 * weg * tief - steil * 40;
      for (var x = -1.0; x <= b.breit + 4; x += 4) {
        p.lineTo(x, h(x));
      }
      c.drawPath(p..lineTo(b.breit + 4, 40)..close(), Paint()..color = farbe);
      for (var i = ((weg * tief) / 4.4 - 2).floor(); i * 4.4 - weg * tief < b.breit + 4; i++) {
        if (wuerfel(i + k * 70) < 0.3) continue;
        final x = i * 4.4 - weg * tief, g = (4 + 3 * wuerfel(i + k * 9)) * (1 + 0.4 * k);
        tannen
          ..moveTo(x - g * 0.28, h(x) + 1)
          ..lineTo(x, h(x) - g)
          ..lineTo(x + g * 0.28, h(x) + 1)
          ..close();
      }
      c.drawPath(tannen, Paint()..color = mische(farbe, const Color(0xFF0C1226), 0.3));
    }
    schnee(c, b, t, flocken: 60, wind: -5, tempo: 7);

    // Der Weg geht bergauf, und mit ihm alles, was daran steht.
    c
      ..save()
      ..translate(m, 0)
      ..skew(0, -steil)
      ..translate(-m, 0);
    double x(double welt) => welt - weg + m;
    if (x(34) > -30) _kapelle(c, x(34), t);
    for (var i = 0; i < 26; i++) {
      final w = 56.0 + i * 8.6;
      if (w > 150 && w < 262 || x(w) < -14 || x(w) > b.breit + 14) continue;
      Winter.tanne(c, Offset(x(w), 0.4), 25 + 16 * wuerfel(i + 2));
    }
    if (x(_bisTor) < b.breit + 60) _hausAmHang(c, x(_bisTor + (schmal ? 30 : 42)), t, schmal);
    Winter.boden(c, b, weg);
    c.drawRect(Rect.fromLTRB(-60, b.tief, b.breit + 60, b.tief + 30), Paint()..color = const Color(0xFF232C48));
    if (a.i == _bus) _derBus(c, b, x(-13), a.her(_bus));
    for (final w in const [-24.0, 74.0, 146.0]) {
      if (x(w) > -30 && x(w) < b.breit + 30) Winter.laterne(c, Offset(x(w), 0.8), zeit: t);
    }
    // Marlies vorneweg, ihre Kanne unter dem Arm und ihre zweitbeste Laune.
    final aus = a.i == _bus ? sanft(a.her(_bus), 0.2, 1.1) : 1.0, eilt = a.i == _weiter ? 7 * sanft(a.her(_weiter), 0.4, 1.3) * (1 - sanft(a.weit, 0.55, 0.95)) : 0.0;
    final abstand = 13.5 + eilt + (a.i == _tee ? 2.6 * sanft(a.her(_tee), 0.2, 0.7) : a.i == _weiter ? 2.6 * (1 - sanft(a.her(_weiter), 0.4, 1.3)) : 0), geht = a.i == _tee ? 0.0 : a.tempo, mx = m + abstand - 16 * (1 - aus), dx = m - 13 * (1 - sanft(aus, 0.3, 1));
    Winter.spuren(c, b, weg, -4, weg + m, 3.4);
    final gibt = a.i == _tee ? (a.mal == 0 ? sanft(a.her(_tee), 0.4, 0.9) : 1.0) : 0.0, trinkt = a.i == _tee && a.mal == 2 ? sanft(a.seit, 0, 0.4) * (1 - sanft(a.seit, 1.8, 2.3)) : 0.0;
    final eigen = eilt > 0 && a.tempo < 0.2 ? 0.8 * (1 - sanft(a.her(_weiter), 1.2, 1.6)) : 0.0;
    final giesst = a.i == _tee && a.mal == 1 ? sanft(a.seit, 0, 0.2) * (1 - sanft(a.seit, 0.8, 1)) : 0.0;
    Leute.marlies.male(
      c,
      Offset(mx, 2),
      zeit: t,
      links: a.i == _tee && a.her(_tee) > 0.25,
      weg: weg + mx - m,
      tempo: math.max(math.max(geht, eigen), aus < 1 ? 0.8 : 0),
      licht: 0.72,
      nickt: a.i == _weiter ? -0.1 : 0.03,
      hand: gibt > 0 ? Offset(4 + 3.4 * gibt, -13 - 4.6 * gibt) : const Offset(3.4, -13),
      andere: const Offset(3, -12.6),
      inDerHand: (c) => _kanne(c, 0.9 * giesst),
    );
    c
      ..save()
      ..translate(dx, 2.6);
    _du.male(
      c,
      weg: weg + dx - m,
      tempo: math.max(geht, aus < 1 ? 0.8 : 0),
      licht: 0.72,
      zeit: t,
      nickt: a.i == _tee ? -0.16 * trinkt : 0.08,
      hand: a.i == _tee && a.her(_tee) > 0.6 ? Offset.lerp(const Offset(6, -14.6), const Offset(3.6, -21), trinkt) : null,
      inDerHand: a.i == _tee && a.her(_tee) > 0.6
          ? (c) {
              c.drawRect(const Rect.fromLTRB(-0.6, -1.6, 1.9, 0.8), Paint()..color = const Color(0xFFD5DCE2));
              if (a.mal > 0) {
                for (var i = 0; i < 2; i++) {
                  final w = (t * 0.6 + i * 0.5) % 1;
                  c.drawCircle(Offset(0.6 + 1.6 * math.sin(w * 5 + i), -2.4 - 6 * w), 0.6 + 1.2 * w, Paint()..color = Colors.white.withValues(alpha: 0.4 * (1 - w)));
                }
              }
            }
          : null,
    );
    c.restore();
    for (var i = 0; i < 2; i++) {
      final w = (t * 0.5 + i * 0.5) % 1, von = i == 0 ? Offset(dx + 4.6, -20) : Offset(mx + 3.6, -17.6);
      if (a.i != _tee) c.drawCircle(von + Offset(4 * w, -2.6 * w), 0.7 + 1.5 * w, Paint()..color = Colors.white.withValues(alpha: 0.28 * (1 - w)));
    }
    // „Danach habe ich nicht gefragt.“
    if (a.i == _weiter) blase(c, Offset(dx + 3, -25), '?', sanft(a.her(_weiter), 0.2, 0.45) * (1 - sanft(a.weit, 0.12, 0.2)), gross: 4.4, links: schmal);
    c.restore();
    schnee(c, b, t + 40, flocken: 36, wind: -9, tempo: 12);
  }

  /// Marlies' Thermoskanne, kariert.
  static void _kanne(Canvas c, double kippt) {
    c
      ..save()
      ..rotate(kippt)
      ..drawRRect(RRect.fromLTRBR(-0.4, -5.6, 3, 2.4, const Radius.circular(0.6)), Paint()..color = const Color(0xFFA3363C))
      ..drawRect(const Rect.fromLTRB(0.9, -5.6, 1.6, 2.4), Paint()..color = const Color(0xFF2F5A4A))
      ..drawRect(const Rect.fromLTRB(-0.4, -3.6, 3, -2.9), Paint()..color = const Color(0xFF2F5A4A))
      ..drawRect(const Rect.fromLTRB(-0.4, -0.4, 3, 0.3), Paint()..color = const Color(0xFFE6D8B8))
      ..drawRect(const Rect.fromLTRB(0, -7, 2.6, -5.6), Paint()..color = const Color(0xFFD5DCE2));
    if (kippt > 0.7) c.drawPath(Path()..moveTo(1.4, -7)..quadraticBezierTo(2.2, -8.6, 4, -8.8), strich(const Color(0xFF9A5A2A), 0.5));
    c.restore();
  }

  /// Der letzte Bus: hält, seufzt und dreht um.
  void _derBus(Canvas c, Buehne b, double x, double her) {
    final weg = her < 1.5 ? 0.0 : 90 * math.pow((her - 1.5) / 2.4, 2).toDouble();
    if (x - weg < -60) return;
    const gelb = Color(0xFFE0A93A), tief = Color(0xFFA8752A);
    c
      ..save()
      ..translate(x - weg, 0.6 + 0.12 * math.sin(her * 30));
    c.drawPath(Path()..moveTo(-46, -7)..lineTo(-76, -15)..lineTo(-76, 3)..lineTo(-46, -4)..close(), Paint()..color = const Color(0xFFFFF0B8).withValues(alpha: 0.18));
    c
      ..drawRRect(RRect.fromLTRBR(-47, -29, 1, -2.6, const Radius.circular(3)), Paint()..color = gelb)
      ..drawRect(const Rect.fromLTRB(-47, -11, 1, -9.8), Paint()..color = tief)
      ..drawPath(Path()..moveTo(-46, -28.6)..quadraticBezierTo(-44, -32, -38, -31.6)..lineTo(-6, -31.6)..quadraticBezierTo(0, -31.6, 0.4, -28.6)..close(), Paint()..color = Winter.weiss);
    for (var i = 0; i < 4; i++) {
      c.drawRRect(RRect.fromLTRBR(-44.6 + i * 8.2, -25.6, -37.4 + i * 8.2, -13.4, const Radius.circular(1)), Paint()..color = const Color(0xFFFFE0A0));
    }
    final zu = sanft(her, 1.1, 1.5);
    c
      ..drawRect(const Rect.fromLTRB(-10.6, -25.6, -2, -3.4), Paint()..color = const Color(0xFFFFEBBE))
      ..drawRect(Rect.fromLTRB(-10.6, -25.6, -10.6 + 4.3 * zu + 0.6, -3.4), Paint()..color = tief)
      ..drawRect(Rect.fromLTRB(-2 - 4.3 * zu - 0.6, -25.6, -2, -3.4), Paint()..color = tief);
    for (final r in const [-38.0, -16.0]) {
      c
        ..drawCircle(Offset(r, -2.8), 4, Paint()..color = const Color(0xFF17131A))
        ..drawCircle(Offset(r, -2.8), 1.7, Paint()..color = const Color(0xFF8C96A2));
    }
    c
      ..drawCircle(const Offset(-46.4, -6), 1.2, Paint()..color = const Color(0xFFFFF6D8))
      ..drawRect(const Rect.fromLTRB(0, -8, 1.2, -5.4), Paint()..color = const Color(0xFFE2453C))
      ..restore();
  }

  /// Die kleine Kapelle an der Endhaltestelle.
  static void _kapelle(Canvas c, double x, double t) {
    const wand = Color(0xFF8C93B0);
    c
      ..drawRect(Rect.fromLTRB(x - 10, -20, x + 10, 1), Paint()..color = wand)
      ..drawPath(Path()..moveTo(x - 10, -20)..lineTo(x, -33)..lineTo(x + 10, -20)..close(), Paint()..color = wand)
      ..drawRect(Rect.fromLTRB(x - 2.8, -41, x + 2.8, -29), Paint()..color = mische(wand, Colors.black, 0.12))
      ..drawPath(Path()..moveTo(x - 3.8, -40.6)..lineTo(x, -49)..lineTo(x + 3.8, -40.6)..close(), Paint()..color = Winter.weiss)
      ..drawPath(Path()..moveTo(x - 12, -18.6)..lineTo(x, -35)..lineTo(x + 12, -18.6)..lineTo(x + 9.8, -18.6)..lineTo(x, -32)..lineTo(x - 9.8, -18.6)..close(), Paint()..color = Winter.weiss)
      ..drawPath(Path()..moveTo(x - 1.4, -34)..quadraticBezierTo(x, -38.6, x + 1.4, -34)..close(), Paint()..color = const Color(0xFFC79A3C))
      ..drawRRect(RRect.fromLTRBAndCorners(x - 3.4, -11.6, x + 3.4, 0, topLeft: const Radius.circular(3.4), topRight: const Radius.circular(3.4)), Paint()..color = const Color(0xFF4A3026));
    for (final dx in const [-6.8, 6.8]) {
      c.drawRRect(RRect.fromLTRBAndCorners(x + dx - 1.3, -13, x + dx + 1.3, -6.6, topLeft: const Radius.circular(1.3), topRight: const Radius.circular(1.3)), Paint()..color = const Color(0xFFFFCE7E));
    }
    schein(c, Offset(x, -13), 17, const Color(0xFFFFD489), 0.3);
    // Das Haltestellenschild.
    c
      ..drawLine(Offset(x - 17, 0.6), Offset(x - 17, -19), strich(const Color(0xFF1B2236), 0.8))
      ..drawCircle(Offset(x - 17, -21), 3.4, Paint()..color = const Color(0xFFE0A93A))
      ..drawCircle(Offset(x - 17, -21), 2.4, strich(const Color(0xFF2F5A4A), 0.7))
      ..drawOval(Rect.fromCenter(center: Offset(x - 17, -24.4), width: 5, height: 1.6), Paint()..color = Winter.weiss);
  }

  /// Das Haus am Hang: drei Stockwerke, fast alles schläft. Im dritten läuft jemand hin und her.
  void _hausAmHang(Canvas c, double x, double t, bool schmal) {
    const wand = Color(0xFF5E6488), kante = Color(0xFF7E84A6), dunkel = Color(0xFF2B3357);
    final br = schmal ? 24.0 : 34.0;
    c
      ..drawRect(Rect.fromLTRB(x - br, -46, x + br, 1), Paint()..color = wand)
      ..drawPath(Path()..moveTo(x - br - 3, -45)..lineTo(x - br + 9, -58)..lineTo(x + br - 9, -58)..lineTo(x + br + 3, -45)..close(), Paint()..color = Winter.weiss)
      ..drawPath(Path()..moveTo(x - 8, -50)..lineTo(x, -60)..lineTo(x + 8, -50)..lineTo(x + 8, -45)..lineTo(x - 8, -45)..close(), Paint()..color = kante)
      ..drawPath(Path()..moveTo(x - 9.4, -49)..lineTo(x, -61.6)..lineTo(x + 9.4, -49)..lineTo(x + 7.4, -49)..lineTo(x, -58.6)..lineTo(x - 7.4, -49)..close(), Paint()..color = Winter.weiss);
    for (final y in const [-31.0, -16.0]) {
      c.drawRect(Rect.fromLTRB(x - br, y, x + br, y + 0.9), Paint()..color = kante);
    }
    final n = schmal ? 5 : 7, w = br * 2 / n;
    for (var s = 0; s < 3; s++) {
      for (var i = 0; i < n; i++) {
        if (s == 0 && i == n ~/ 2) continue;
        final r = Rect.fromLTRB(x - br + i * w + w * 0.24, -12.4 - s * 15, x - br + (i + 1) * w - w * 0.24, -3.6 - s * 15), an = s == 2 || (s == 0 && i == 1) || (s == 1 && i == n - 2);
        c
          ..drawRect(r.inflate(0.6), Paint()..color = kante)
          ..drawRect(r, Paint()..color = an ? const Color(0xFFFFD78C) : dunkel);
        if (s == 2) {
          // Hin und her, hinter allen Fenstern der Station drei.
          final p = x + br * 0.94 * math.sin(t * 0.9), q = x - br * 0.8 * math.sin(t * 0.66 + 1);
          for (final px in [p, q]) {
            if ((px - r.center.dx).abs() > r.width) continue;
            c
              ..save()
              ..clipRect(r)
              ..drawCircle(Offset(px, r.top + 3.2), 1.5, Paint()..color = const Color(0xFF7A5030))
              ..drawRRect(RRect.fromLTRBR(px - 2, r.top + 4.6, px + 2, r.bottom + 2, const Radius.circular(1.4)), Paint()..color = const Color(0xFF7A5030))
              ..restore();
          }
        }
        c
          ..drawRect(Rect.fromLTRB(r.center.dx - 0.2, r.top, r.center.dx + 0.2, r.bottom), Paint()..color = kante)
          ..drawRect(Rect.fromLTRB(r.left - 0.9, r.bottom, r.right + 0.9, r.bottom + 0.9), Paint()..color = Winter.weiss);
      }
    }
    c
      ..drawRect(Rect.fromLTRB(x - 4.6, -14, x + 4.6, 0), Paint()..color = const Color(0xFF3A2C34))
      ..drawRect(Rect.fromLTRB(x - 3, -12.6, x + 3, -5), Paint()..color = const Color(0xFFFFCE7E))
      ..drawRect(Rect.fromLTRB(x - 7, -16.6, x + 7, -14.6), Paint()..color = Winter.weiss);
    schein(c, Offset(x, -8), 16, const Color(0xFFFFD489), 0.4);
    // Das Gartentor mit seinem Schild.
    final tx = x - br - 5;
    c
      ..drawRect(Rect.fromLTRB(tx - 1.6, -30, tx + 1, 1), Paint()..color = const Color(0xFF454C70))
      ..drawOval(Rect.fromCenter(center: Offset(tx - 0.3, -42.6), width: 4.4, height: 2), Paint()..color = Winter.weiss)
      ..drawRRect(RRect.fromLTRBR(tx - 13, -42, tx + 9, -32, const Radius.circular(1)), Paint()..color = const Color(0xFF2F5A4A))
      ..drawRect(Rect.fromLTRB(tx - 0.9, -32, tx + 0.3, -30), Paint()..color = const Color(0xFF1B2236))
      ..drawRect(Rect.fromLTRB(tx - 13.4, -43, tx + 9.4, -41.6), Paint()..color = Winter.weiss);
    schreibe(c, l.ankunft_g9_haus, Offset(tx - 2, -36.9), gross: 3, farbe: const Color(0xFFF1E6D2), stil: _titel, breite: 21);
  }
}
