import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Der elfte November: Etwas in der Luft wird Schnee, eine Dose bleibt zu, eine Karte ist nur zur Hälfte da, und der
/// letzte Bus lässt euch unter dem Haus am Hang stehen.
class AnkunftMartinsabend extends Ankunftsbild {
  AnkunftMartinsabend(super.look);

  static const _luft = 0, _dose = 1, _karte = 2, _wort = 3, _hang = 4;

  @override
  List<String> get atmo => const ['atmo_wind', 'atmo_wagen', 'atmo_wagen', 'atmo_schulhof', 'atmo_hanghaus'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _luft,
      nach: 3.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g23_hochsehen, Icons.keyboard_double_arrow_up_rounded, dauer: 6, ab: 1, klang: (z) {
        if (z == 10) Klang.instanz.spiele('turmglocke', laut: 0.5);
        if (z == 20) Klang.instanz.spiele('eigen_reif', varianten: 2, laut: 0.5);
      }),
    ),
    Augenblick(
      zeile: _dose,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g23_dose, Icons.cookie_outlined, mal: 3, pause: 1, ab: 1, klang: (n) {
        Klang.instanz.spiele('eigen_deckel', varianten: 2, laut: 0.5);
        Klang.instanz.spiele('tisch_knoechel', varianten: 4, laut: 0.6, nach: const Duration(milliseconds: 340));
      }),
    ),
    Augenblick(
      zeile: _karte,
      nach: 3.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g23_auspacken, Icons.backpack_rounded, mal: 3, pause: 1, ab: 1, klang: (n) {
        if (n == 1) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.7);
        if (n == 2) Klang.instanz.spiele('zettel', varianten: 3, laut: 0.7);
        if (n == 3) Klang.instanz.spiele('karte', varianten: 3, laut: 0.8);
      }),
    ),
    Augenblick(
      zeile: _wort,
      nach: 3.2,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g23_november, Icons.event_available_rounded, dauer: 6, ab: 1.6, klang: (z) {
        if (z == 3 || z == 8) Klang.instanz.spiele('boden_laub', varianten: 4, laut: 0.4, spuerbar: false);
        if (z == 17) Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.5, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: _hang,
      nach: 4,
      schnitt: true,
      klang: () => Klang.instanz.spiele('strab_bremse', laut: 0.4),
      tat: Tat.tippen((l) => l.ankunft_g23_aussteigen, Icons.directions_bus_rounded, mal: 3, pause: 1.2, ab: 1.6, klang: (n) {
        Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.8, nach: const Duration(milliseconds: 420));
        if (n == 3) {
          Klang.instanz.spiele('strab_anfahrt', laut: 0.4, nach: const Duration(milliseconds: 1700));
        }
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: true);
  static final _miloWinter = Mensch('#C8782E', '#efc9a6', '#5e3c23', kopf: 'beret', tuch: '#3D6FB4', breit: 0.8, hoch: 0.74, schal: true);
  static final _fahrer = Mensch('#3E4C59', '#e6bf9d', '#8d8a86', kopf: 'cap');
  static const _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05, fontWeight: FontWeight.w700);
  static const _papier = Color(0xFFFBF4E2), _rot = Color(0xFFC0503C), _tinte = Color(0xFF2F4A7A);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _luft:
        _himmel(c, b, a, schmal);
      case _dose:
        _imBus(c, b, a, schmal);
      case _karte:
        _rucksack(c, b, a, schmal);
      case _wort:
        _versprochen(c, b, a, schmal);
      default:
        _ausgestiegen(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  List<String> _zitate(int zeile) => [for (final m in RegExp('[„“](.+?)[“”]').allMatches(saetze[zeile])) m.group(1)!.replaceFirst(RegExp(r'[,.]$'), '')];

  /// Eine Flocke mit sechs Armen, wie man sie nur sieht, wenn man sehr nach oben schaut.
  static void _flocke(Canvas c, Offset o, double r, double w, Color f) {
    final p = strich(f, r * 0.16);
    for (var i = 0; i < 6; i++) {
      final a = w + i * math.pi / 3, q = Offset(math.cos(a), math.sin(a));
      c.drawLine(o, o + q * r, p);
      for (final s in const [-0.7, 0.7]) {
        c.drawLine(o + q * r * 0.56, o + q * r * 0.56 + Offset(math.cos(a + s), math.sin(a + s)) * r * 0.36, p);
      }
    }
  }

  // ------------------------------------------------------------------ Um vier Uhr beschließt es, Schnee zu sein

  void _himmel(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, f = a.fertigHer(_luft), m = b.breit * 0.5, hoch = 26 * Curves.easeInOut.transform(sanft(u, 0, 0.5)) * (1 - sanft(f, 0.6, 2.4)), dunkel = 0.3 + 0.5 * u, schneit = f < 0 ? 0.0 : f;
    Jahr.himmel(c, b, [mische(const Color(0xFF6A7488), const Color(0xFF3A4260), dunkel), mische(const Color(0xFF9A9EA8), const Color(0xFF6A6E8A), dunkel), mische(const Color(0xFFD0C8BC), const Color(0xFFB09AA0), dunkel)]);
    // Etwas liegt in der Luft. Es ist groß und grau und denkt nach.
    for (var i = 0; i < 9; i++) {
      final x = ((wuerfel(i) * (b.breit + 60) + t * (0.6 + 0.5 * wuerfel(i + 9))) % (b.breit + 60)) - 30, y = -b.hoch * (0.62 + 0.34 * wuerfel(i + 20)) + hoch * 0.4;
      Jahr.wolke(c, Offset(x, y), 2 + 1.4 * wuerfel(i + 40), farbe: mische(const Color(0xFF8A92A6), const Color(0xFF565E7C), 0.3 + 0.5 * wuerfel(i + 60)).withValues(alpha: 0.9));
    }
    c
      ..save()
      ..translate(0, hoch);
    Jahr.zeile(c, b, 14, hoch: 36, saat: 12, fern: 0.3, dunst: const Color(0xFF8A8EA4), licht: 0.25 + 0.4 * u, dunkel: 0.3 + 0.2 * u, schnee: 0.5 * sanft(schneit, 1.5, 3.4));
    // Der Rathausturm sagt, wann es so weit ist.
    final tx = m + (schmal ? 10 : 26);
    c
      ..drawRect(Rect.fromLTRB(tx - 6, -56, tx + 6, 0), Paint()..color = const Color(0xFF7A6E78))
      ..drawPath(Path()..moveTo(tx - 7.4, -56)..lineTo(tx, -74)..lineTo(tx + 7.4, -56)..close(), Paint()..color = const Color(0xFF4A4A5E));
    final o = Offset(tx, -49), st = 3.1 + 0.9 * u, h = st / 12 * math.pi * 2, mi = st % 1 * math.pi * 2;
    schein(c, o, 9, const Color(0xFFFFE0A0), 0.4);
    c.drawCircle(o, 4.6, Paint()..color = const Color(0xFFFFF0C8));
    for (var i = 0; i < 12; i++) {
      final q = Offset(math.sin(i * math.pi / 6), -math.cos(i * math.pi / 6));
      c.drawLine(o + q * 4, o + q * (i % 3 == 0 ? 3 : 3.5), strich(const Color(0xFF3A3448), 0.35));
    }
    c
      ..drawLine(o, o + Offset(math.sin(h), -math.cos(h)) * 2.2, strich(const Color(0xFF3A3448), 0.8))
      ..drawLine(o, o + Offset(math.sin(mi), -math.cos(mi)) * 3.4, strich(const Color(0xFF3A3448), 0.5));
    verlauf(c, Rect.fromLTRB(-1, 0, b.breit + 1, b.tief + 30), const [Color(0xFF7A7684), Color(0xFF4A4658), Color(0xFF17151B)], const [0, 0.35, 1]);
    // Es ist Martinstag. Die Kleinen gehen schon mit Laternen vorbei und sehen genauso nach oben.
    final lauf = 0.8 * t;
    for (var i = 0; i < (schmal ? 4 : 6); i++) {
      final x = m - (schmal ? 26 : 52) + i * 9.0 + lauf * 0.5, wer = _kinder[i % 3], farbe = const [Color(0xFFF2B53A), Color(0xFFE0703A), Color(0xFF7FB8D0), Color(0xFFD9607A)][i % 4], lampe = Offset(x + 6.4, -9.4 + 0.5 * math.sin(t * 2 + i));
      schein(c, lampe, 9, farbe, 0.5);
      wer.male(c, Offset(x, 2 + 0.5 * (i % 2)), zeit: t + i, weg: x * 1.2, tempo: 0.35, licht: 0.72, nickt: -0.22 * sanft(u, 0.3, 0.7), hand: const Offset(5.4, -16.4), inDerHand: (c) => c.drawLine(Offset.zero, const Offset(3.4, -0.6), strich(const Color(0xFF6A4634), 0.5)));
      c
        ..drawCircle(lampe, 2.2, Paint()..color = mische(farbe, Colors.white, 0.25))
        ..drawCircle(lampe, 2.2, strich(mische(farbe, Colors.black, 0.2), 0.4))
        ..drawLine(lampe + const Offset(0, -2.2), lampe + const Offset(0.2, -3.6), strich(const Color(0xFF3A3448), 0.25));
    }
    // Und du, mit dem Kopf im Nacken.
    c
      ..save()
      ..translate(m + (schmal ? 19 : 22), 3.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, nickt: -0.34 * sanft(u, 0.1, 0.4), hand: f > 0.9 ? const Offset(6, -15.4) : null);
    c
      ..restore()
      ..restore();
    // Die erste Flocke hat es nicht eilig. Die anderen haben auf sie gewartet.
    if (f >= 0) {
      final v = (f / 2.4).clamp(0.0, 1.0), von = Offset(m + (schmal ? 14 : 20), -b.hoch + 4), nach = Offset(m + (schmal ? 25 : 28), -12.4), p = Offset.lerp(von, nach, Curves.easeInOut.transform(v))! + Offset(5 * math.sin(v * 9) * (1 - v), 0);
      if (v < 1) _flocke(c, p, 2.4 - 1.2 * v, t * 0.8, Colors.white);
      if (f > 1.6) schnee(c, b, t, flocken: (90 * sanft(f, 1.6, 3)).round(), wind: 3, tempo: 7);
    }
  }

  static final _kinder = [
    Mensch('#3D6FB4', '#C9946E', '#1E1716', kopf: 'beret', breit: 0.7, hoch: 0.62, schal: true),
    Mensch('#B0863E', '#F0CBAA', '#C97A3A', breit: 0.7, hoch: 0.66, schal: true),
    Mensch('#7A5A86', '#EBC7A8', '#5E3C23', kopf: 'cap', breit: 0.68, hoch: 0.6, schal: true),
  ];

  // ------------------------------------------------------------------ Der Bus, von innen

  /// Haltestangen, Fenster mit Schnee davor, gepolsterte Bänke. [licht] 0 bis 1.
  void _bus(Canvas c, Buehne b, double t, bool schmal, {double licht = 1, double tempo = 1}) {
    final wand = mische(const Color(0xFF2A3040), const Color(0xFFD9CDB0), licht);
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, b.tief + 1), Paint()..color = wand);
    final br = schmal ? 26.0 : 34.0;
    for (var i = -2; i * (br + 5) < b.breit + 60; i++) {
      final r = Rect.fromLTWH(i * (br + 5) + 2, -45, br, 25);
      c
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)))
        ..drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF232C50), Color(0xFF6A6E92)]).createShader(r));
      // Tannen ziehen vorbei, eine wie die andere.
      for (var k = 0; k < 7; k++) {
        final x = r.left + ((wuerfel(k + i * 9) * 60 - t * 9 * tempo) % 60) - 10;
        Winter.tanne(c, Offset(x, r.bottom + 2), 13 + 8 * wuerfel(k + 31), schnee: 0.8);
      }
      for (var k = 0; k < 16; k++) {
        final x = r.left + ((wuerfel(k + 70 + i * 5) * br * 1.4 - t * (16 + 10 * wuerfel(k)) * tempo) % (br * 1.4)), y = r.top + ((wuerfel(k + 120) * 25 + t * 7) % 25);
        c.drawCircle(Offset(x, y), 0.4 + 0.3 * wuerfel(k), Paint()..color = const Color(0xE6FFFFFF));
      }
      c
        ..drawRect(Rect.fromLTRB(r.left, r.bottom - 2, r.right, r.bottom), Paint()..color = const Color(0x99FFFFFF))
        ..restore()
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), strich(mische(const Color(0xFF1A2030), const Color(0xFF6A5A4A), licht), 1.3));
    }
    c
      ..drawRect(Rect.fromLTRB(-60, -16.4, b.breit + 60, 2), Paint()..color = mische(const Color(0xFF20283A), const Color(0xFFB5503C), licht))
      ..drawRect(Rect.fromLTRB(-60, -17.4, b.breit + 60, -16.2), Paint()..color = mische(const Color(0xFF30384A), const Color(0xFFE9DCC0), licht))
      ..drawRect(Rect.fromLTRB(-60, -51, b.breit + 60, -49.6), Paint()..color = const Color(0xFFC9B46A));
    // Der Boden, geriffelt und nass vom Schnee.
    verlauf(c, Rect.fromLTRB(-60, 2, b.breit + 60, b.tief + 1), [mische(const Color(0xFF1C2230), const Color(0xFF7A6A62), licht), const Color(0xFF17131A)], const [0, 0.6]);
    if (licht > 0.3) {
      for (var i = 0; i < (schmal ? 2 : 4); i++) {
        final o = Offset(b.breit * (i + 0.5) / (schmal ? 2 : 4), -b.hoch + (schmal ? 14 : 3));
        schein(c, o, 24, const Color(0xFFFFE6B0), 0.3 * licht);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 13, height: 2), const Radius.circular(1)), Paint()..color = const Color(0xFFFFF3CF));
      }
    }
  }

  /// Eine Bank für zwei, der Sitz liegt da, wo man sich mit [Mensch.sitze] hinsetzt.
  static void _polster(Canvas c, double x, {double breit = 17}) => c
    ..drawRRect(RRect.fromLTRBR(x - 6.4, -20, x - 2.2, -4, const Radius.circular(1.8)), Paint()..color = const Color(0xFF2F6A5A))
    ..drawRRect(RRect.fromLTRBR(x - 5, -7, x - 5 + breit, -3.6, const Radius.circular(1.4)), Paint()..color = const Color(0xFF3B7E6B))
    ..drawRect(Rect.fromLTRB(x - 3, -3.8, x - 1.6, 3), Paint()..color = const Color(0xFF3A3640))
    ..drawRect(Rect.fromLTRB(x - 8 + breit, -3.8, x - 6.6 + breit, 3), Paint()..color = const Color(0xFF3A3640));

  static void _keksdose(Canvas c, Offset o, {double auf = 0}) {
    final r = Rect.fromCenter(center: o, width: 9.4, height: 5);
    c
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)), Paint()..color = _rot)
      ..drawRect(Rect.fromLTRB(r.left, o.dy - 0.9, r.right, o.dy + 1.1), Paint()..color = _papier);
    for (var i = 0; i < 4; i++) {
      _flocke(c, Offset(r.left + 1.6 + i * 2.1, o.dy + 0.1), 0.8, 0.3, _rot);
    }
    if (auf > 0) schein(c, Offset(o.dx - 1, r.top - 1), 6, const Color(0xFFFFD98A), 0.8 * auf);
    c
      ..save()
      ..translate(r.right, r.top)
      ..rotate(0.42 * auf)
      ..drawRRect(RRect.fromLTRBR(-9.8, -1.5, 0.4, 0.3, const Radius.circular(0.6)), Paint()..color = const Color(0xFFD9695A))
      ..restore();
  }

  // ------------------------------------------------------------------ Damit du nicht hineinsiehst

  void _imBus(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.14 : 1.4, () {
    final t = a.zeit, n = a.mal, s = n == 0 ? 9.0 : a.seit, m = b.breit * 0.5, ruck = 0.3 * math.sin(t * 9) * math.sin(t * 2.3);
    _bus(c, b, t, schmal);
    c
      ..save()
      ..translate(0, ruck);
    final lupft = sanft(s, 0, 0.24) * (1 - sanft(s, 0.3, 0.42)), klaps = stoss(s - 0.3, 0.4), x = m - (schmal ? 11 : 13);
    _polster(c, x, breit: 32);
    // Marlies sieht nicht hin. Sie weiß es trotzdem.
    final wo = Offset(x + 6.6, -10.4);
    c
      ..save()
      ..translate(x, 2.4);
    _du.sitze(c, licht: 1, zeit: t, sitz: 6.6, nickt: 0.14 + 0.16 * lupft, beugt: 0.1 * lupft, hand: Offset(3.2 + 0.4 * lupft, -13.6 - 2.4 * lupft), andere: const Offset(4, -11.4));
    c.restore();
    _keksdose(c, wo, auf: lupft);
    Leute.marlies.sitze(c, Offset(x + 21, 2.4), zeit: t, links: true, sitz: 6.6, nickt: n == 3 && s > 0.5 ? -0.12 : 0.02, hand: Offset(15.4, -14.6 - 6 * sanft(s, 0.1, 0.26) * (1 - sanft(s, 0.28, 0.36))), andere: const Offset(5, -12));
    if (klaps > 0) {
      for (var i = 0; i < 4; i++) {
        final w = -math.pi * (0.2 + 0.2 * i), q = Offset(math.cos(w), math.sin(w));
        c.drawLine(wo + const Offset(0, -4) + q * 4.4, wo + const Offset(0, -4) + q * 6.8, strich(_papier.withValues(alpha: klaps), 0.6));
      }
    }
    // Was man in der kurzen Zeit gesehen hat.
    if (n > 0 && s > 0.1) {
      final auf = sanft(s, 0.16, 0.3) * (n == 3 ? 1 : 1 - sanft(s, 2.4, 2.7)), spitze = Offset(x + 1, -24.6), mitte = spitze + const Offset(8.4, -8.4) * auf;
      blase(c, spitze, '\u00A0' * 10, auf, gross: 5);
      if (auf > 0.4) {
        c
          ..save()
          ..translate(mitte.dx, mitte.dy)
          ..scale(auf);
        if (n >= 1) c.drawArc(const Rect.fromLTRB(-5.4, -2.4, -0.8, 2.2), -0.6, n == 1 ? 1.2 : (n == 2 ? 2.6 : 4.2), true, Paint()..color = const Color(0xFF9A5A34));
        if (n == 3) {
          c
            ..drawPath(Path()..moveTo(3, 2)..cubicTo(-1, -0.6, 0.8, -3.4, 3, -1.4)..cubicTo(5.2, -3.4, 7, -0.6, 3, 2)..close(), Paint()..color = const Color(0xFF9A5A34))
            ..drawPath(Path()..moveTo(3, 1.2)..cubicTo(0.2, -0.6, 1.4, -2.6, 3, -1)..cubicTo(4.6, -2.6, 5.8, -0.6, 3, 1.2), strich(Colors.white, 0.4));
        }
        c.restore();
      }
    }
    // Milo hat den Fensterplatz und den Nordpol auf dem Rücken.
    final mx = schmal ? x + 38 : x + 42;
    _polster(c, mx);
    _miloWinter.sitze(c, Offset(mx, 2.4), zeit: t, sitz: 6.6, wippt: 1, nickt: n > 0 ? 0.05 : -0.06, hand: const Offset(5, -14), andere: const Offset(4, -13.4));
    _sack(c, Offset(mx + 9, -9.4), 0.8);
    // Haltestangen und Schlaufen schwingen mit.
    for (var i = 0; i < (schmal ? 3 : 7); i++) {
      final sx = m + (i - (schmal ? 1 : 3)) * 19.0, w = 0.16 * math.sin(t * 2.4 + i * 0.4);
      c
        ..save()
        ..translate(sx, -50)
        ..rotate(w)
        ..drawLine(Offset.zero, const Offset(0, 5), strich(const Color(0xFF7A5A3A), 0.6))
        ..drawArc(const Rect.fromLTRB(-1.8, 5, 1.8, 8.8), 0, math.pi * 2, false, strich(const Color(0xFF7A5A3A), 0.7))
        ..restore();
    }
    c.restore();
  });

  /// Milos Rucksack, gepackt für den Nordpol. Mitte in [o].
  static void _sack(Canvas c, Offset o, double g, {double offen = 0, bool banane = true, bool brief = true}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    if (brief) {
      c
        ..save()
        ..translate(1.6, -8.2)
        ..rotate(0.12)
        ..drawRect(const Rect.fromLTRB(-3, -3, 3, 3), Paint()..color = _papier)
        ..drawPath(Path()..moveTo(-3, -3)..lineTo(0, -0.4)..lineTo(3, -3), strich(const Color(0xFFB9A67E), 0.35))
        ..restore();
    }
    if (banane) c.drawArc(const Rect.fromLTRB(-6, -12.6, 1, -5), 1.6, 2, false, strich(const Color(0xFFF0C93A), 1.7));
    c
      ..drawRRect(RRect.fromLTRBR(-7, -7, 7, 8, const Radius.circular(3.4)), Paint()..color = const Color(0xFF3F7A56))
      ..drawRRect(RRect.fromLTRBR(-5, 0.6, 5, 7, const Radius.circular(1.6)), Paint()..color = const Color(0xFF356A4A))
      ..drawRRect(RRect.fromLTRBR(-9.4, -1, -6.4, 6.4, const Radius.circular(1.4)), Paint()..color = const Color(0xFF4A8A66))
      ..drawRRect(RRect.fromLTRBR(6.4, -1, 9.4, 6.4, const Radius.circular(1.4)), Paint()..color = const Color(0xFF4A8A66))
      // Schlafsack obendrauf, Becher an der Seite. Man weiß nie, wie lange Besuche dauern.
      ..drawRRect(RRect.fromLTRBR(-7.6, 7, 7.6, 10.4, const Radius.circular(1.7)), Paint()..color = const Color(0xFFB4513A))
      ..drawRect(const Rect.fromLTRB(-4, 7, -3, 10.4), Paint()..color = const Color(0xFF3A3640))
      ..drawRect(const Rect.fromLTRB(3, 7, 4, 10.4), Paint()..color = const Color(0xFF3A3640));
    if (offen < 1) {
      c
        ..save()
        ..translate(0, -6)
        ..scale(1, 1 - 1.7 * offen)
        ..drawPath(Path()..moveTo(-7, 0)..quadraticBezierTo(0, -3, 7, 0)..lineTo(5.6, 5)..quadraticBezierTo(0, 7, -5.6, 5)..close(), Paint()..color = const Color(0xFF4F9470))
        ..drawRect(const Rect.fromLTRB(-0.7, 3.6, 0.7, 7), Paint()..color = const Color(0xFFD7AE5C))
        ..restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Dann ist sie abgeschnitten

  void _rucksack(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, m = b.breit * 0.5;
    double seit(int k) => n < k ? 0 : (n == k ? sanft(a.seit, 0, 0.5) : 1);
    _bus(c, b, t, schmal, licht: 0.9);
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0x4D17131A));
    // Der Rucksack ganz nah, auf Milos Knien.
    final g = schmal ? 2.0 : 2.3, sx = m - (schmal ? 0 : 34), sy = schmal ? -12.0 : -17.0;
    final heraus1 = seit(1), heraus2 = seit(2), karte = seit(3);
    if (heraus1 == 0) {
      _sack(c, Offset(sx, sy), g);
    } else {
      _sack(c, Offset(sx, sy), g, offen: 1, banane: false, brief: heraus2 == 0);
    }
    // Erst die Banane.
    if (n >= 1) {
      final o = Offset.lerp(Offset(sx - 5, sy - 18), Offset(schmal ? m - 21 : sx - 30, schmal ? -14 : -9), heraus1)! + Offset(0, -9 * math.sin(heraus1 * math.pi));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(-0.4 * heraus1)
        ..drawArc(const Rect.fromLTRB(-7, -9, 7, 5), 0.4, 2.3, false, strich(const Color(0xFFF0C93A), 3.4))
        ..drawArc(const Rect.fromLTRB(-7, -9, 7, 5), 0.4, 0.1, false, strich(const Color(0xFF6A4A1E), 2.2))
        ..restore();
    }
    // Dann der Umschlag, dann die Karte. Was fehlt, fehlt mit einem geraden Schnitt.
    final kx = schmal ? m : m + 26, ky = schmal ? -b.hoch * 0.6 : -b.hoch * 0.56, w = schmal ? 26.0 : 32.0;
    if (n >= 2) {
      final o = Offset.lerp(Offset(sx + 4, sy - 18), Offset(kx, ky + 5), heraus2)!;
      if (karte > 0) {
        c
          ..save()
          ..translate(kx, ky + 5 - 14 * karte)
          ..rotate(-0.03 + 0.008 * math.sin(t));
        _halbeKarte(c, w - 4);
        c.restore();
      }
      c
        ..save()
        ..translate(o.dx, o.dy + 7 * karte)
        ..rotate(0.1 * (1 - heraus2))
        ..scale(0.3 + 0.7 * heraus2)
        ..drawRect(Rect.fromLTRB(-w + 1, -5, w + 1, 13), Paint()..color = const Color(0x40000000))
        ..drawRect(Rect.fromLTRB(-w, -6, w, 12), Paint()..color = _papier)
        ..drawPath(Path()..moveTo(-w, 12)..lineTo(-4, 1)..lineTo(4, 1)..lineTo(w, 12), strich(const Color(0xFFC9B88E), 0.4))
        ..drawPath(Path()..moveTo(-w, -6)..lineTo(-3, 3)..quadraticBezierTo(0, 4.4, 3, 3)..lineTo(w, -6), strich(const Color(0xFFB9A67E), 0.6));
      // Milo hat ein Fragezeichen auf die Klappe gemalt und wieder ausradiert.
      schreibe(c, '?', const Offset(0, 8), gross: 5, farbe: const Color(0x33201810), stil: _hand);
      c.restore();
    }
  }

  /// Die obere Hälfte einer Postkarte, Rückseite: ein Satz, eine Marke, und unten ein Schnitt.
  void _halbeKarte(Canvas c, double w) {
    c
      ..drawRect(Rect.fromLTRB(-w + 0.8, -8, w + 0.8, 13), Paint()..color = const Color(0x4D000000))
      ..drawRect(Rect.fromLTRB(-w, -9, w, 12), Paint()..color = const Color(0xFFF7ECD2))
      ..drawLine(const Offset(5, -7.4), const Offset(5, 12), strich(const Color(0xFFC9B88E), 0.4));
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(7, 2.0 + i * 3), Offset(w - 3, 2.0 + i * 3), strich(const Color(0xFFC9B88E), 0.3));
    }
    // Marke mit einem Schiff, Stempel mit Wellen.
    final r = Rect.fromLTRB(w - 9, -7.6, w - 2, -0.4);
    c
      ..drawRect(r, Paint()..color = const Color(0xFF7FB0C8))
      ..drawRect(r, strich(Colors.white, 0.8))
      ..drawPath(Path()..moveTo(r.left + 1.4, r.bottom - 2.6)..lineTo(r.right - 1.4, r.bottom - 2.6)..lineTo(r.right - 2.4, r.bottom - 1.2)..lineTo(r.left + 2.2, r.bottom - 1.2)..close(), Paint()..color = const Color(0xFF2B2A38))
      ..drawLine(Offset(r.center.dx, r.bottom - 2.6), Offset(r.center.dx, r.top + 1.6), strich(const Color(0xFF2B2A38), 0.4));
    for (var i = 0; i < 3; i++) {
      c.drawPath(Path()..moveTo(8, -6 + i * 1.6)..quadraticBezierTo(11, -7 + i * 1.6, 14, -6 + i * 1.6)..quadraticBezierTo(17, -5 + i * 1.6, 20, -6 + i * 1.6), strich(const Color(0x803A3640), 0.35));
    }
    final z = _zitate(_karte).firstOrNull;
    if (z != null) schreibe(c, z, Offset((5 - w) / 2, -1.4), gross: 4.6, farbe: _tinte, stil: _hand, breite: w + 2);
    // Die Schnittkante.
    c.drawLine(Offset(-w, 12), Offset(w, 12), Paint()
      ..color = const Color(0xFFB9A67E)
      ..strokeWidth = 0.5);
    for (var i = 0; i < 9; i++) {
      c.drawLine(Offset(-w + 2 + i * w * 0.22, 13.4), Offset(-w + 4 + i * w * 0.22, 13.4), strich(const Color(0x99FBF4E2), 0.4));
    }
  }

  // ------------------------------------------------------------------ Jetzt ist November

  void _versprochen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.1 : 1.3, () {
    final t = a.zeit, u = a.weit, m = b.breit * 0.5, f = a.fertigHer(_wort), z = _zitate(_wort), her = a.her(_wort);
    // Derselbe Schulhof, dasselbe Versprechen. Nur das Jahr geht weiter.
    final kalt = sanft(u, 0.1, 0.9);
    Jahr.himmel(c, b, [for (var i = 0; i < 3; i++) mische(const [Color(0xFF7FA8C4), Color(0xFFC9D6D6), Color(0xFFF2E3C4)][i], const [Color(0xFF39426A), Color(0xFF6E7296), Color(0xFFB9A8B4)][i], kalt)]);
    if (kalt < 0.9) Jahr.sonne(c, Offset(m - (schmal ? 8 : 12) + 5 * u, -b.hoch * 0.66 + 10 * u), 4.6 * (1 - kalt), farbe: const Color(0xFFFFEFC0));
    // Die Schulmauer und das Fenster, in dem abends Licht ist.
    c
      ..drawRect(Rect.fromLTRB(m + 8, -44, m + 90, 0), Paint()..color = mische(const Color(0xFFB4604A), const Color(0xFF5A3F4E), kalt))
      ..drawRect(Rect.fromLTRB(m + 7, -46, m + 91, -44), Paint()..color = mische(const Color(0xFF7A3E34), Winter.weiss, kalt));
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTWH(m + 13 + i * 13, -38, 7, 10);
      c
        ..drawRect(r.inflate(0.8), Paint()..color = mische(const Color(0xFFE8D9C0), const Color(0xFF8A8296), kalt))
        ..drawRect(r, Paint()..color = mische(const Color(0xFF7FA3B8), i == 1 || i == 2 ? const Color(0xFFFFD98A) : const Color(0xFF2B3350), kalt))
        ..drawLine(r.topCenter, r.bottomCenter, strich(mische(const Color(0xFFE8D9C0), const Color(0xFF8A8296), kalt), 0.5));
    }
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), [mische(const Color(0xFFC9B79A), const Color(0xFFC6D2E6), kalt), mische(const Color(0xFF8A7868), const Color(0xFF6E7EA4), kalt), const Color(0xFF17131A)], const [0, 0.42, 1]);
    // Die Linde verliert dabei alles, was sie hat, und bekommt dafür etwas Weißes.
    final bx = m - (schmal ? 20 : 34), blatt = 1 - sanft(u, 0.12, 0.55);
    Jahr.baum(c, Offset(bx, 0.6), 44, t: t, saat: 3);
    if (blatt > 0) {
      c.saveLayer(Rect.fromLTRB(bx - 26, -52, bx + 26, 2), Paint()..color = Color.fromRGBO(0, 0, 0, blatt));
      Jahr.baum(c, Offset(bx, 0.6), 44, laub: mische(const Color(0xFFD9A93A), const Color(0xFFB4683A), 1 - blatt), t: t, saat: 3);
      c.restore();
    }
    for (var i = 0; i < 60; i++) {
      final los = 0.12 + 0.42 * wuerfel(i), v = ((u - los) / 0.22).clamp(0.0, 1.0);
      if (v <= 0) continue;
      final w = wuerfel(i + 80) * math.pi * 2, r = 12 * math.sqrt(wuerfel(i + 160)), x = bx + math.cos(w) * r + 6 * v * wuerfel(i + 7), y = -32 + math.sin(w) * r * 0.8 + (33.5 - math.sin(w) * r * 0.8 + 3 * wuerfel(i + 4)) * v * v;
      if (kalt > 0.95 && v >= 1) continue;
      c
        ..save()
        ..translate(x, y)
        ..rotate(v < 1 ? t * 4 + i : i * 0.7)
        ..drawOval(const Rect.fromLTRB(-1, -0.45, 1, 0.45), Paint()..color = const [Color(0xFFE0A52E), Color(0xFFC96A34), Color(0xFFA8482E)][i % 3].withValues(alpha: 1 - sanft(kalt, 0.8, 0.95)))
        ..restore();
    }
    if (kalt > 0.6) {
      for (final (x, y) in const [(-0.24, 0.72), (0.22, 0.76), (-0.12, 0.9), (0.1, 0.94), (-0.3, 0.6), (0.3, 0.62)]) {
        c.drawLine(Offset(bx, 0.6 - 44 * (y - 0.28)) + const Offset(0, -0.7), Offset(bx + x * 44, 0.6 - y * 44 - 0.7), strich(Colors.white.withValues(alpha: sanft(kalt, 0.6, 1)), 0.8));
      }
      Winter.boden(c, b, 5, ab: 1.4 - 0.8 * sanft(kalt, 0.6, 1));
    }
    // Ihr zwei. Im September ohne Schal.
    final druck = f < 0 ? 0.0 : sanft(f, 0.3, 0.7), dx = m - 3, winter = kalt > 0.5;
    (winter ? _miloWinter : Leute.milo).male(c, Offset(dx + 13, 3), zeit: t, links: true, nickt: -0.16, hand: Offset.lerp(const Offset(3, -12), const Offset(8.4, -17), her < 1 ? sanft(her, 0.6, 1) : (f < 0 ? 1 - sanft(u, 0, 0.1) : druck))!, andere: const Offset(-2.6, -12));
    c
      ..save()
      ..translate(dx - 6, 3.4);
    (winter ? _du : _duHerbst).male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.14, hand: Offset.lerp(const Offset(3, -11.4), const Offset(8.4, -13.4), her < 1 ? sanft(her, 0.6, 1) : (f < 0 ? 1 - sanft(u, 0, 0.1) : druck))!);
    c.restore();
    if (kalt > 0.4) schnee(c, b, t, flocken: (80 * sanft(kalt, 0.4, 1)).round(), wind: 3, tempo: 7);
    if (z.isNotEmpty) blase(c, Offset(dx + 11, -20), z.first.replaceFirst(' fragen', '\nfragen'), sanft(her, 0.3, 0.6) * (1 - sanft(u, 0.08, 0.14)), gross: 2.9, links: schmal);
    if (z.length > 1) blase(c, Offset(dx + 11, -20), z[1], sanft(f, 0.5, 0.8), gross: 3.6, links: schmal);
  });

  late final _duHerbst = Fussgaenger(look, karton: false, schal: false);

  // ------------------------------------------------------------------ Nach mir kommt nur noch Wetter

  void _ausgestiegen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, m = b.breit * 0.5, f = a.fertigHer(_hang), her = a.her(_hang), kommt = 1 - Curves.easeOutCubic.transform((her / 1.5).clamp(0.0, 1.0)), fort = f < 1.7 ? 0.0 : 5 * (f - 1.7) * (f - 1.7);
    verlauf(c, Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 2), const [Color(0xFF151B34), Color(0xFF2E3860), Color(0xFF6A6A90)], const [0, 0.55, 1]);
    // Der Hang, und oben das Haus. Alle Fenster an, als hätte es auf euch gewartet.
    final hx = schmal ? m + 13 : m + 40, hy = schmal ? -30.0 : -26.0;
    c
      ..drawPath(Path()..moveTo(-1, -8)..quadraticBezierTo(hx - 40, -10, hx - 18, hy + 1)..lineTo(hx + 20, hy + 1)..quadraticBezierTo(hx + 34, hy + 8, b.breit + 1, -12)..lineTo(b.breit + 1, 4)..lineTo(-1, 4)..close(), Paint()..color = const Color(0xFF8E9CC2))
      ..drawPath(Path()..moveTo(-1, -5)..quadraticBezierTo(hx - 34, -3, hx + 4, -10)..quadraticBezierTo(hx + 26, -13, b.breit + 1, -7)..lineTo(b.breit + 1, 4)..lineTo(-1, 4)..close(), Paint()..color = const Color(0xFFA9B6D6));
    for (final (x, h) in const [(-31.0, 17.0), (-25.0, 12.0), (25.0, 19.0), (31.0, 14.0)]) {
      Winter.tanne(c, Offset(hx + x, hy + 5 + x.abs() * 0.24), h);
    }
    schein(c, Offset(hx, hy - 10), 30, const Color(0xFFFFD98A), 0.3);
    c
      ..drawRect(Rect.fromLTRB(hx - 17, hy - 17, hx + 17, hy + 1.4), Paint()..color = const Color(0xFF5A4A5E))
      ..drawPath(Path()..moveTo(hx - 19, hy - 16)..lineTo(hx - 12, hy - 26)..lineTo(hx + 12, hy - 26)..lineTo(hx + 19, hy - 16)..close(), Paint()..color = Winter.weiss)
      ..drawPath(Path()..moveTo(hx - 5, hy - 22)..lineTo(hx, hy - 31)..lineTo(hx + 5, hy - 22)..close(), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(hx - 4, hy - 23, hx + 4, hy - 16), Paint()..color = const Color(0xFF6A586E))
      ..drawCircle(Offset(hx, hy - 20), 1.8, Paint()..color = const Color(0xFFFFE09A));
    for (var i = 0; i < 6; i++) {
      for (var j = 0; j < 2; j++) {
        if (j == 1 && (i == 2 || i == 3)) continue;
        final r = Rect.fromLTWH(hx - 15.4 + i * 5.4, hy - 13.6 + j * 7.4, 3.4, 4.6);
        c
          ..drawRect(r, Paint()..color = const Color(0xFFFFD98A))
          ..drawLine(r.topCenter, r.bottomCenter, strich(const Color(0xFF5A4A5E), 0.4));
      }
    }
    c
      ..drawRect(Rect.fromLTRB(hx - 2.4, hy - 6.6, hx + 2.4, hy + 1.4), Paint()..color = const Color(0xFF8A4A3A))
      ..drawCircle(Offset(hx + 1.4, hy - 2.6), 0.4, Paint()..color = const Color(0xFFD7AE5C));
    // Der Weg hinauf, mit Laternen.
    for (var i = 0; i < 4; i++) {
      final v = i / 3.4, o = Offset(hx - 26 + 25 * v + 5 * math.sin(v * 6), -3 + (hy + 3) * v);
      schein(c, o + Offset(0, -4 + 1.5 * v), 5 - 2 * v, const Color(0xFFFFD98A), 0.6);
      c
        ..drawLine(o, o + Offset(0, -4 + 1.5 * v), strich(const Color(0xFF1A2036), 0.4))
        ..drawCircle(o + Offset(0, -4 + 1.5 * v), 0.7, Paint()..color = const Color(0xFFFFF0C0));
    }
    Winter.boden(c, b, 0, ab: 0);
    // Haltestelle.
    final px = schmal ? 5.0 : m - 47;
    c
      ..drawLine(Offset(px, 2), Offset(px, -26), strich(const Color(0xFF2B2A38), 0.9))
      ..drawCircle(Offset(px, -28.6), 3.6, Paint()..color = const Color(0xFFF2C230))
      ..drawCircle(Offset(px, -28.6), 3.6, strich(const Color(0xFF3F7A56), 0.9));
    schreibe(c, 'H', Offset(px, -28.6), gross: 4, farbe: const Color(0xFF3F7A56), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
    // Der Bus. Das Licht im Gang geht aus, bevor er wieder fährt.
    final x0 = (schmal ? m - 13 : m - 14) - 90 * kommt + fort, gang = 1 - sanft(her, 2, 2.3), tuer = sanft(her, 1.5, 1.9) * (1 - sanft(f, 1.1, 1.5));
    _busAussen(c, Offset(x0, 2.4), t, gang: gang, tuer: tuer, dreh: x0, schmal: schmal);
    // Ausgestiegen wird nach Dringlichkeit: Marlies, Milo, du. Die Dose geht zuerst.
    final tx = x0 + 21 - fort;
    void raus(int k, double ziel, void Function(double geht) wer) {
      if (n < k) return;
      final v = n == k ? sanft(a.seit, 0.1, 1.1) : 1.0;
      c
        ..save()
        ..translate(tx + (ziel - tx) * v, 1.4 + 3.4 * v - 3.4 * (1 - v));
      wer(v);
      c.restore();
    }

    double spurt(double v) => v > 0 && v < 1 ? 0.8 : 0;
    raus(1, tx + (schmal ? 13 : 22), (v) => Leute.marlies.male(c, Offset.zero, zeit: t, weg: 14 * v, tempo: spurt(v), licht: 0.85, nickt: -0.12, hand: const Offset(5, -14), inDerHand: (c) => _keksdose(c, const Offset(1, 0))));
    raus(2, tx + (schmal ? 5 : 11), (v) => _miloWinter.male(c, Offset.zero, zeit: t, weg: 14 * v, tempo: spurt(v), licht: 0.85, nickt: -0.24, andere: const Offset(-3.6, -14), inDerAnderen: (c) => _sack(c, const Offset(-1.6, -1), 0.62)));
    raus(3, tx - (schmal ? 5 : 1), (v) => _du.male(c, weg: -14 * v, tempo: spurt(v), licht: 0.85, zeit: t, nickt: -0.14));
    schnee(c, b, t, flocken: 110, wind: 5 + 8 * sanft(f, 1.5, 3), tempo: 8);
    final z = _zitate(_hang), auf = Offset(x0 + (schmal ? 25 : 36), -27);
    if (z.isNotEmpty) blase(c, auf, z.first, sanft(her, 2.2, 2.5) * (n == 0 ? 1 : 1 - sanft(n == 1 ? a.seit : 9, 0, 0.3)), gross: schmal ? 2.6 : 3.2, links: true);
    if (z.length > 1 && f > 0) blase(c, auf, schmal ? z[1].replaceFirst(' nur', '\nnur') : z[1], sanft(f, 0.2, 0.5) * (1 - sanft(f, 2.6, 2.9)), gross: schmal ? 2.6 : 3.2, links: true);
  }

  /// Der Überlandbus von der Seite, Räder auf [o], fährt nach rechts. [gang] ist das Licht drinnen, [tuer] 0 bis 1 offen.
  void _busAussen(Canvas c, Offset o, double t, {required double gang, required double tuer, required double dreh, required bool schmal}) {
    final lang = schmal ? 58.0 : 84.0, vorn = schmal ? 30.0 : 42.0, r = Rect.fromLTRB(o.dx + vorn - lang, o.dy - 30, o.dx + vorn, o.dy - 3.4), innen = mische(const Color(0xFF20283E), const Color(0xFFFFE6A8), gang);
    // Scheinwerfer in den Schnee.
    c.drawPath(Path()..moveTo(r.right - 0.4, o.dy - 9)..lineTo(r.right + 34, o.dy - 15)..lineTo(r.right + 34, o.dy + 4)..lineTo(r.right - 0.4, o.dy - 6)..close(), Paint()..shader = const LinearGradient(colors: [Color(0x99FFF0C0), Color(0x00FFF0C0)]).createShader(Rect.fromLTRB(r.right, o.dy - 15, r.right + 34, o.dy + 4)));
    c
      ..drawOval(Rect.fromLTRB(r.left + 2, o.dy - 1.4, r.right - 2, o.dy + 2), Paint()..color = const Color(0x4D101830))
      ..drawRRect(RRect.fromRectAndCorners(r, topLeft: const Radius.circular(3), topRight: const Radius.circular(6), bottomLeft: const Radius.circular(1.6), bottomRight: const Radius.circular(2)), Paint()..color = const Color(0xFFE6DAC2))
      ..drawRect(Rect.fromLTRB(r.left, o.dy - 13, r.right, o.dy - 5), Paint()..color = const Color(0xFFB5503C))
      ..drawPath(Path()..moveTo(r.left + 1, r.top + 1.4)..quadraticBezierTo(r.left + lang * 0.3, r.top - 3.4, r.left + lang * 0.6, r.top - 1.6)..quadraticBezierTo(r.right - 6, r.top - 2.6, r.right - 3, r.top + 1.6)..close(), Paint()..color = Winter.weiss);
    final f = schmal ? 3 : 5, fb = schmal ? 9.6 : 11.0;
    for (var i = 0; i < f; i++) {
      final w = RRect.fromRectAndRadius(Rect.fromLTWH(r.left + 3 + i * (fb + 1.6), r.top + 4, fb, 10), const Radius.circular(1.4));
      c.drawRRect(w, Paint()..color = innen);
    }
    // Der Fahrer in seiner Kanzel.
    final kanzel = RRect.fromRectAndCorners(Rect.fromLTRB(r.right - 9, r.top + 3.4, r.right - 0.8, r.top + 15), topLeft: const Radius.circular(1), topRight: const Radius.circular(4.6));
    c
      ..drawRRect(kanzel, Paint()..color = const Color(0xFF8FA6BE))
      ..save()
      ..clipRRect(kanzel);
    _fahrer.male(c, Offset(r.right - 6, o.dy + 4), zeit: t, licht: 0.9, nickt: 0.04);
    c.restore();
    // Die Tür. Erst dunkel, dann ein Rechteck aus Licht.
    final tl = o.dx + 21 - 4.6, tr = o.dx + 21 + 4.6;
    c.drawRect(Rect.fromLTRB(tl, r.top + 4, tr, o.dy - 3.6), Paint()..color = mische(const Color(0xFF5A6A80), innen, math.max(tuer, 0.3)));
    for (final s in const [-1.0, 1.0]) {
      final w = 4.6 * (1 - 0.8 * tuer), l = s < 0 ? tl : tr - w;
      c
        ..drawRect(Rect.fromLTWH(l, r.top + 4, w, 22.6), Paint()..color = const Color(0xFF8A3B30))
        ..drawRect(Rect.fromLTWH(l + w * 0.2, r.top + 6, w * 0.6, 12), Paint()..color = const Color(0xFF9FB4C8));
    }
    for (final x in [r.left + lang * 0.16, o.dx + 9]) {
      final q = Offset(x, o.dy - 3.6);
      c
        ..drawCircle(q, 4.4, Paint()..color = const Color(0xFF17151B))
        ..drawCircle(q, 2, Paint()..color = const Color(0xFFB9BEC8));
      for (var i = 0; i < 3; i++) {
        final w = dreh / 4.4 + i * math.pi / 1.5;
        c.drawLine(q, q + Offset(math.cos(w), math.sin(w)) * 2, strich(const Color(0xFF5A5E6A), 0.5));
      }
    }
    c
      ..drawCircle(Offset(r.right - 1.4, o.dy - 7.6), 1.3, Paint()..color = const Color(0xFFFFF6D0))
      ..drawRect(Rect.fromLTRB(r.left - 0.2, o.dy - 10, r.left + 1, o.dy - 6.6), Paint()..color = const Color(0xFFE0402E));
  }
}
