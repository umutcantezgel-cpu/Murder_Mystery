import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Der erste kühle Dienstag: Teekanne statt Fußschüssel, eine Direktorin, die zu allen dasselbe sagt, achtundzwanzig
/// Hefte, ein Junge, der den Mund hält, und Kuchen in achtundzwanzig Stücken. Plus eins.
class AnkunftLindenwall extends Ankunftsbild {
  AnkunftLindenwall(super.look);

  static const _dienstag = 0, _anruf = 1, _hefte = 2, _milo = 3, _kuchen = 4, _tor = 5;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_buero', 'atmo_klasse', 'atmo_buero', 'atmo_buero', 'atmo_schulhof'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _dienstag,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g21_herbst, Icons.emoji_food_beverage_rounded, mal: 2, pause: 1.1, ab: 1, klang: (n) {
        if (n == 1) Klang.instanz.spiele('tisch_wanne', varianten: 3, laut: 0.6);
        if (n == 2) {
          Klang.instanz.spiele('ding_tasse', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 260));
          Klang.instanz.spiele('telefon', laut: 0.6, nach: const Duration(milliseconds: 1100));
        }
      }),
    ),
    Augenblick(
      zeile: _anruf,
      nach: 2.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g21_lauschen, Icons.hearing_rounded, mal: 4, pause: 1.4, ab: 2, klang: (n) => Klang.instanz.spiele('regung_stuhl', varianten: 2, laut: 0.25, spuerbar: false)),
    ),
    Augenblick(
      zeile: _hefte,
      nach: 2.8,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g21_blaettern, Icons.menu_book_rounded, dauer: 8, ab: 1, klang: (z) {
        Klang.instanz.spiele('blatt', varianten: 4, laut: 0.45, spuerbar: false);
        if (z == 20) Klang.instanz.spiele('eigen_kicher', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 900));
      }),
    ),
    Augenblick(
      zeile: _milo,
      nach: 2.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g21_fragen, Icons.help_outline_rounded, mal: 3, pause: 1.6, ab: 0.8, klang: (n) {
        Klang.instanz.spiele('ding_tasse', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 1100));
      }),
    ),
    Augenblick(
      zeile: _kuchen,
      nach: 3.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g21_schneiden, Icons.bakery_dining_rounded, mal: 4, pause: 1, ab: 1, klang: (n) {
        if (n.isOdd) {
          Klang.instanz.spiele('ding_schnitt', varianten: 2, laut: 0.7);
        } else {
          for (var i = 0; i < 6; i++) {
            Klang.instanz.spiele('tisch_lineal', varianten: 2, laut: 0.4, nach: Duration(milliseconds: 60 + 110 * i));
          }
        }
        if (n == 4) Klang.instanz.spiele('regung_geschirr', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 1900));
      }),
    ),
    Augenblick(
      zeile: _tor,
      nach: 4,
      tat: Tat.halten((l) => l.ankunft_g21_hinein, Icons.school_rounded, dauer: 5, ab: 1, klang: (z) {
        if (z.isOdd) Klang.instanz.spiele('gang_stiefel', varianten: 4, laut: 0.45, spuerbar: false);
        if (z == 4) Klang.instanz.spiele('klingel_alt', varianten: 2, laut: 0.5);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _sandig = Mensch('#7C3F58', '#EBC7A8', '#8A7F86', kopf: 'bun', kleid: true, breit: 1.02, hoch: 1.02);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05, fontWeight: FontWeight.w700);
  static const _papier = Color(0xFFFBF4E2), _rot = Color(0xFFC0503C), _tinte = Color(0xFF2F4A9A), _teig = Color(0xFFE0A860), _apfel = Color(0xFFF2D27A);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _dienstag:
        _umraeumen(c, b, a, schmal);
      case _anruf:
        _telefon(c, b, a, schmal);
      case _hefte:
        _mathe(c, b, a, schmal);
      case _milo:
        _schweigen(c, b, a, schmal);
      case _kuchen:
        _bleche(c, b, a, schmal);
      default:
        _schultor(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  List<String> _zitate(int zeile) => [for (final m in RegExp('[„“](.+?),?[“”]').allMatches(saetze[zeile])) m.group(1)!];

  /// Bricht einen Satz in Zeilen von höchstens [breit] Zeichen, damit er in eine Sprechblase passt.
  static String _brich(String s, int breit) {
    final zeilen = <String>[''];
    for (final w in s.split(' ')) {
      if (zeilen.last.isNotEmpty && zeilen.last.length + w.length >= breit) zeilen.add('');
      zeilen.last += zeilen.last.isEmpty ? w : ' $w';
    }
    return zeilen.join('\n');
  }

  /// Septembermorgen vor dem Fenster: Dächer, und eine Linde, die es nicht mehr eilig hat.
  static void _aussicht(Canvas c, Rect r, double t) {
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF9DB9CE), Color(0xFFF0E0BE)]).createShader(r));
    for (var i = 0; i < 4; i++) {
      final x = r.left - 3 + i * 7.0, h = 7.0 + 3 * wuerfel(i + 40);
      c
        ..drawRect(Rect.fromLTRB(x, r.bottom - h, x + 7.4, r.bottom), Paint()..color = const [Color(0xFFC9A184), Color(0xFFB7B09A), Color(0xFFCFA090), Color(0xFFA9AEB8)][i])
        ..drawPath(Path()..moveTo(x - 0.6, r.bottom - h)..lineTo(x + 3.7, r.bottom - h - 4)..lineTo(x + 8, r.bottom - h)..close(), Paint()..color = const Color(0xFF8A5146));
    }
    for (var i = 0; i < 6; i++) {
      final v = (t * 0.12 + i * 0.17) % 1, o = Offset(r.left + r.width * ((i * 0.23 + v * 0.7) % 1), r.top + r.height * v);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(t * 1.6 + i)
        ..drawOval(const Rect.fromLTRB(-0.9, -0.45, 0.9, 0.45), Paint()..color = const [Color(0xFFE0A52E), Color(0xFFC96A34), Color(0xFFD9C04A)][i % 3])
        ..restore();
    }
  }

  static void _uhr(Canvas c, Offset o, double r, double stunde) {
    final h = stunde / 12 * math.pi * 2, m = stunde % 1 * math.pi * 2;
    c
      ..drawCircle(o, r, Paint()..color = _papier)
      ..drawCircle(o, r, strich(const Color(0xFF6D4636), 0.9));
    for (var i = 0; i < 12; i++) {
      final q = Offset(math.sin(i * math.pi / 6), -math.cos(i * math.pi / 6));
      c.drawLine(o + q * r * 0.84, o + q * r * (i % 3 == 0 ? 0.66 : 0.76), strich(const Color(0xFF6D4636), 0.35));
    }
    c
      ..drawLine(o, o + Offset(math.sin(h), -math.cos(h)) * r * 0.46, strich(const Color(0xFF2A2024), 0.8))
      ..drawLine(o, o + Offset(math.sin(m), -math.cos(m)) * r * 0.7, strich(const Color(0xFF2A2024), 0.5));
  }

  static void _kanne(Canvas c, Offset o, {double t = 0, double dampf = 1, double g = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    for (var i = 0; i < 3; i++) {
      final v = (t * 0.4 + i / 3) % 1;
      c.drawCircle(Offset(5.4 + 1.2 * math.sin(v * 6 + i), -7.4 - 7 * v), 0.8 + 1.3 * v, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - v) * dampf));
    }
    c
      ..drawArc(const Rect.fromLTRB(-7.4, -6.4, -2.4, -1.4), math.pi * 0.5, math.pi, false, strich(const Color(0xFF2F6A7A), 0.9))
      ..drawPath(Path()..moveTo(2.4, -2.4)..quadraticBezierTo(4.6, -3, 5, -6.6)..lineTo(6.2, -6.8)..quadraticBezierTo(6, -1.6, 2.6, -0.8)..close(), Paint()..color = const Color(0xFF3E8798))
      ..drawOval(const Rect.fromLTRB(-4.6, -7, 4, 0.2), Paint()..color = const Color(0xFF3E8798))
      ..drawOval(const Rect.fromLTRB(-2.4, -7.6, 1.8, -6), Paint()..color = const Color(0xFF2F6A7A))
      ..drawCircle(const Offset(-0.3, -8), 0.7, Paint()..color = const Color(0xFFE0B22E));
    for (final x in const [-2.4, -0.2, 2.0]) {
      c.drawCircle(Offset(x, -3.4), 0.6, Paint()..color = const Color(0xFFF1E6D2));
    }
    c.restore();
  }

  static void _hoerer(Canvas c) => c
    ..drawLine(const Offset(-0.9, -0.2), const Offset(0.7, 2.9), strich(const Color(0xFF17131A), 0.8))
    ..drawCircle(const Offset(-0.8, -0.2), 0.85, Paint()..color = const Color(0xFF17131A))
    ..drawCircle(const Offset(1, 3), 0.8, Paint()..color = const Color(0xFF17131A));

  static void _apparat(Canvas c, Offset o, {double klingelt = 0, double t = 0, bool ab = false}) {
    final q = o + Offset(0.5 * klingelt * math.sin(t * 42), -0.6 * klingelt * math.sin(t * 34).abs());
    c
      ..drawPath(Path()..moveTo(q.dx - 4, q.dy)..lineTo(q.dx - 2.4, q.dy - 3)..lineTo(q.dx + 2.4, q.dy - 3)..lineTo(q.dx + 4, q.dy)..close(), Paint()..color = const Color(0xFF17131A))
      ..drawCircle(q + const Offset(0, -1.5), 1.1, Paint()..color = const Color(0xFFD9CFBA));
    if (!ab) c.drawArc(Rect.fromCenter(center: q + const Offset(0, -2.2), width: 9, height: 5), math.pi * 1.1, math.pi * 0.8, false, strich(const Color(0xFF17131A), 1.3));
    if (klingelt > 0) {
      for (var i = 0; i < 2; i++) {
        c
          ..drawArc(Rect.fromCenter(center: q + const Offset(0, -3), width: 13.0 + i * 4, height: 11.0 + i * 4), -0.7, 0.8, false, strich(const Color(0xFFE0B22E).withValues(alpha: 0.7 * klingelt), 0.5))
          ..drawArc(Rect.fromCenter(center: q + const Offset(0, -3), width: 13.0 + i * 4, height: 11.0 + i * 4), math.pi - 0.1, 0.8, false, strich(const Color(0xFFE0B22E).withValues(alpha: 0.7 * klingelt), 0.5));
      }
    }
  }

  // ------------------------------------------------------------------ Teekanne statt Schüssel

  void _umraeumen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.04 : 1.2, () {
    final t = a.zeit, m = b.breit * 0.5 - (schmal ? 3 : 6), n = a.mal, weg = n == 0 ? 0.0 : (n == 1 ? sanft(a.seit, 0, 0.9) : 1.0), tee = n < 2 ? 0.0 : sanft(a.seit, 0, 0.5), geht = n == 2 && a.seit > 1.1 ? ((a.seit % 1) < 0.62 ? 1.0 : 0.0) : 0.0;
    Haus.buero(c, b, m, hell: 0.92);
    Haus.fenster(c, Rect.fromLTWH(m - (schmal ? 20 : 30), -44, 17, 24), (c, r) => _aussicht(c, r, t));
    _uhr(c, Offset(m + (schmal ? 7 : 8), -39), 5.4, 7.5);
    // Der Sommer in Form einer Schüssel. Er geht nicht von selbst.
    final bx = m - 1 - (schmal ? 34 : 46) * weg * weg;
    c
      ..drawOval(Rect.fromLTRB(bx - 9, 1.4, bx + 9, 4.4), Paint()..color = const Color(0x40000000))
      ..drawPath(Path()..moveTo(bx - 9, -3.4)..quadraticBezierTo(bx - 7.4, 3.8, bx, 3.8)..quadraticBezierTo(bx + 7.4, 3.8, bx + 9, -3.4)..close(), Paint()..color = _papier)
      ..drawOval(Rect.fromLTRB(bx - 9, -5, bx + 9, -1.8), Paint()..color = const Color(0xFF8CC8DC))
      ..drawOval(Rect.fromLTRB(bx - 9, -5, bx + 9, -1.8), strich(const Color(0xFF6FA8C4), 0.5))
      // Das Gummibärchen von neulich schwimmt noch darin.
      ..drawRRect(RRect.fromLTRBR(bx + 2 + 0.6 * math.sin(t), -4.4, bx + 4 + 0.6 * math.sin(t), -2.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFFD9503C));
    if (n == 1 && a.seit < 0.9) {
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(bx + 6 + i * 1.6, -6 - 5 * math.sin((a.seit * 1.3 + i * 0.12) % 1 * math.pi)), 0.6, Paint()..color = const Color(0xFFA9DCEA));
      }
    }
    // Der Tisch, das Telefon, und wo die Kanne hingehört.
    Haus.tisch(c, m + 12, m + 40);
    if (schmal) {
      // Am Handy ist der Tisch zu schmal für beides, da hat das Telefon sein eigenes Brett.
      c.drawRect(Rect.fromLTRB(m + 1.6, -26, m + 12.4, -24.8), Paint()..color = const Color(0xFF6A3F30));
    }
    _apparat(c, schmal ? Offset(m + 7, -26) : Offset(m + 34, -11.4), klingelt: geht, t: t);
    final kx = m + 20.5;
    if (n >= 2) _kanne(c, Offset(kx, -11.4 - 9 * (1 - tee) * (1 - tee)), t: t, dampf: tee);
    // Marlies schiebt mit dem Fuß und stellt mit der Hand.
    final mx = m + 9 - 3.4 * stoss(n == 1 ? a.seit : 9, 0.9);
    Leute.marlies.male(c, Offset(mx, 2.8), zeit: t, links: n < 2, nickt: n < 2 ? 0.16 : 0.05 - 0.12 * geht, beugt: 0.1 * stoss(n == 1 ? a.seit : 9, 0.9), hand: n < 2 ? const Offset(4.4, -11) : Offset.lerp(const Offset(5, -16), Offset(6.6, -14.6), tee)!, andere: const Offset(-1.6, -11));
    // Du bleibst im Mantel. Es zieht wieder.
    c
      ..save()
      ..translate(m - (schmal ? 16 : 25), 2.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: n == 1 ? 0.18 : 0.04, hand: const Offset(3.6, -14.4), andere: const Offset(3.2, -13.4));
    c.restore();
  });

  // ------------------------------------------------------------------ Sehr gut, mein Lieber

  void _telefon(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, z = _zitate(_anruf), ganz = Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), her = a.her(_anruf);
    final hier = schmal
        ? (Path()..addPolygon([Offset(-1, -b.hoch * 0.42), Offset(b.breit + 1, -b.hoch * 0.5), Offset(b.breit + 1, b.tief + 1), Offset(-1, b.tief + 1)], true))
        : (Path()..addPolygon([ganz.topLeft, Offset(b.breit * 0.54, ganz.top), Offset(b.breit * 0.46, ganz.bottom), ganz.bottomLeft], true));
    // Drüben: das Direktorat, mit einem Pokal, siebenhundertvierzig Namen und einem Stundenplan.
    final sx = schmal ? b.breit * 0.62 : b.breit * 0.73, sy = schmal ? -b.hoch * 0.52 : 0.0;
    c
      ..save()
      ..translate(0, sy)
      ..drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 40), Paint()..color = const Color(0xFFB9C9B4))
      ..drawRect(Rect.fromLTRB(-1, -14, b.breit + 1, 40), Paint()..color = const Color(0xFF7E9A86))
      ..drawRect(Rect.fromLTRB(-1, -14.8, b.breit + 1, -13.6), Paint()..color = const Color(0xFF5E7A68));
    final plan = Rect.fromLTWH(sx + 2, -43, 22, 15);
    c
      ..drawRect(plan.inflate(1), Paint()..color = const Color(0xFF8A5A40))
      ..drawRect(plan, Paint()..color = _papier);
    for (var i = 0; i < 5; i++) {
      for (var j = 0; j < 4; j++) {
        c.drawRect(Rect.fromLTWH(plan.left + 1 + i * 4.1, plan.top + 1.4 + j * 3.3, 3.5, 2.6), Paint()..color = const [Color(0xFFE8B0A0), Color(0xFFA9C9DC), Color(0xFFF0D890), Color(0xFFB8D8B0)][(i * 3 + j * 2) % 4]);
      }
    }
    c.drawRect(Rect.fromLTRB(sx - 24, -30, sx - 8, -28.8), Paint()..color = const Color(0xFF8A5A40));
    for (var i = 0; i < 5; i++) {
      c.drawRect(Rect.fromLTWH(sx - 23 + i * 2.4, -36.4 + (i % 2), 2, 6.4 - (i % 2)), Paint()..color = const [Color(0xFF7C3F58), Color(0xFF3E6F8F), Color(0xFFC79A2B), Color(0xFF5E8C6A), Color(0xFF8A4A3A)][i]);
    }
    c
      ..drawPath(Path()..moveTo(sx - 11, -35)..lineTo(sx - 7.6, -35)..lineTo(sx - 8.6, -31.6)..lineTo(sx - 10, -31.6)..close(), Paint()..color = const Color(0xFFE0B22E))
      ..drawRect(Rect.fromLTRB(sx - 10.4, -30.8, sx - 8.2, -30), Paint()..color = const Color(0xFF8A5A40));
    _sandig.male(c, Offset(sx, 0), zeit: t, links: true, nickt: n.isOdd ? 0.02 : 0.1 + 0.03 * math.sin(t * 6), hand: const Offset(1, -23.4), andere: Offset(4 + 1.6 * math.sin(t * 2.4), -17 - 1.5 * math.sin(t * 2.4)), amKopf: _hoerer);
    c
      ..drawRect(Rect.fromLTRB(sx - 26, -11, sx + 26, -9), Paint()..color = const Color(0xFF9A6540))
      ..drawRect(Rect.fromLTRB(sx - 24, -9, sx + 24, 40), Paint()..color = const Color(0xFF7A4A34))
      ..drawRect(Rect.fromLTRB(sx - 21, -6, sx - 2, 30), strich(const Color(0xFF5E3626), 0.7))
      ..drawRect(Rect.fromLTRB(sx + 2, -6, sx + 21, 30), strich(const Color(0xFF5E3626), 0.7));
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(sx + 8 + (i % 2) * 0.6, -12 - i * 0.9, 10, 0.8), Paint()..color = i.isEven ? _papier : const Color(0xFFD9CDB0));
    }
    c.restore();
    // Und hier: Marlies, eine Dame.
    c
      ..save()
      ..clipPath(hier);
    final m = schmal ? b.breit * 0.4 : b.breit * 0.24;
    Haus.buero(c, b, m, hell: 0.9);
    Haus.fenster(c, Rect.fromLTWH(m - (schmal ? 24 : 26), -43, 15, 22), (c, r) => _aussicht(c, r, t));
    Leute.marlies.male(c, Offset(m, 2.4), zeit: t, nickt: n >= 3 ? -0.12 : (n.isOdd ? -0.02 : 0.06), beugt: n == 3 ? -0.05 : 0, hand: const Offset(1, -23.4), andere: n == 3 ? const Offset(1.8, -15) : const Offset(4.4, -13), amKopf: _hoerer);
    Haus.tisch(c, m + 7, m + 34);
    _kanne(c, Offset(m + 14, -11.4), t: t);
    _apparat(c, Offset(m + 26, -11.4), ab: true);
    c.restore();
    c.drawPath(schmal ? (Path()..moveTo(-1, -b.hoch * 0.42)..lineTo(b.breit + 1, -b.hoch * 0.5)) : (Path()..moveTo(b.breit * 0.54, ganz.top)..lineTo(b.breit * 0.46, ganz.bottom)), strich(const Color(0xFFF7F0DF), 1.1));
    // Fünf Sätze, abwechselnd. Eine Stimme nach der anderen.
    const drueben = [true, true, false, false, true];
    if (n < z.length) {
      final auf = n == 0 ? sanft(her, 0.6, 1) : sanft(a.seit, 0, 0.3), text = _brich(z[n].replaceFirst(RegExp(r'[,.]$'), ''), schmal ? 22 : 30);
      if (drueben[math.min(n, 4)]) {
        blase(c, schmal ? Offset(sx - 1.6, sy - 19) : Offset(sx - 4, -27), text, auf, gross: schmal ? 2.7 : 3, links: true, drunter: schmal);
      } else {
        blase(c, Offset(m + 4, -24), text, auf, gross: schmal ? 2.8 : 3);
      }
    }
  }

  // ------------------------------------------------------------------ Achtundzwanzigmal derselbe Kringel

  void _mathe(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, f = a.fertigHer(_hefte), zahl = (u * 28).floor(), m = b.breit * 0.5;
    // Der Lehrertisch von oben.
    verlauf(c, Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), const [Color(0xFFB98A5E), Color(0xFF9A6A46), Color(0xFF6A4632)], const [0, 0.6, 1]);
    for (var i = 0; i < 9; i++) {
      final y = -b.hoch + i * 9.0;
      c.drawPath(Path()..moveTo(-1, y)..quadraticBezierTo(m, y + 2.4 * math.sin(i * 2.0), b.breit + 1, y + 1), strich(const Color(0x26402010), 0.6));
    }
    final spalten = 7, zeilen = 4, breit = schmal ? 8.3 : 11.4, hoch = schmal ? 11.0 : 12.4, raster = Size(spalten * breit, zeilen * hoch), l0 = m - raster.width / 2 + breit / 2, o0 = (schmal ? -b.hoch * 0.86 : -b.hoch * 0.94) + hoch / 2;
    for (var i = 0; i < 28; i++) {
      final da = ((u * 28) - i).clamp(0.0, 1.0);
      if (da <= 0) continue;
      final ziel = Offset(l0 + (i % spalten) * breit, o0 + (i ~/ spalten) * hoch), von = Offset(m + 30 * (wuerfel(i) - 0.5), b.tief * 0.6), v = Curves.easeOutCubic.transform(da), w = 0.16 * (wuerfel(i + 60) - 0.5) + 0.9 * (1 - v);
      c
        ..save()
        ..translate(ziel.dx + (von.dx - ziel.dx) * (1 - v), ziel.dy + (von.dy - ziel.dy) * (1 - v))
        ..rotate(w)
        ..scale((schmal ? 0.82 : 1) * (1 + 0.5 * (1 - v)));
      _arbeit(c, i, f, t);
      c.restore();
    }
    // Das Heft mit dem Lachen darin.
    if (f > 0.7) {
      const j = 17;
      final o = Offset(l0 + (j % spalten) * breit + 4, o0 + (j ~/ spalten) * hoch - 3);
      for (var i = 0; i < 3; i++) {
        final v = (f * 0.7 + i / 3) % 1;
        schreibe(c, l.ankunft_g21_hihi, o + Offset(3 + 7 * v, -5 * v + 3 * math.sin(v * 5 + i)), gross: 2.4 + 1.4 * v, farbe: _papier, stil: _hand, alpha: (1 - v) * sanft(f, 0.7, 1.1));
      }
    }
    // Der rote Stift gibt auf.
    final sx = schmal ? b.breit - 6 : m + raster.width / 2 + 7;
    c
      ..save()
      ..translate(sx, schmal ? -8 : -14)
      ..rotate(0.3 + 0.02 * math.sin(t * 2))
      ..drawRRect(RRect.fromLTRBR(-0.9, -10, 0.9, 8, const Radius.circular(0.5)), Paint()..color = _rot)
      ..drawPath(Path()..moveTo(-0.9, 8)..lineTo(0, 11)..lineTo(0.9, 8)..close(), Paint()..color = const Color(0xFFEBC9A0))
      ..drawRect(const Rect.fromLTRB(-0.9, -10, 0.9, -8), Paint()..color = const Color(0xFFE8A0A8))
      ..restore();
    schreibe(c, '${zahl.clamp(0, 28)}', Offset(schmal ? 9 : m - raster.width / 2 - 9, schmal ? -6 : -b.hoch * 0.5), gross: schmal ? 8 : 9, farbe: const Color(0xCCFBF4E2), stil: _titel);
  }

  /// Eine Mathearbeit, Mitte im Nullpunkt. Sechs Aufgaben, und bei der fünften der rote Kringel. Welche Zahl darunter
  /// steht, erfährt man erst in der Schule.
  static void _arbeit(Canvas c, int i, double f, double t) {
    final glimmt = f < 0 ? 0.0 : 0.5 + 0.5 * math.sin(t * 4);
    c
      ..drawRect(const Rect.fromLTRB(-4.4, -5.4, 5.2, 6.2), Paint()..color = const Color(0x33000000))
      ..drawRect(const Rect.fromLTRB(-4.8, -5.8, 4.8, 5.8), Paint()..color = i % 9 == 4 ? const Color(0xFFF6EBCF) : _papier)
      ..drawLine(const Offset(-3.4, -5.8), const Offset(-3.4, 5.8), strich(const Color(0x66C0503C), 0.12));
    for (var k = 0; k < 6; k++) {
      final y = -4.4 + k * 1.75, lang = 2.2 + 2.6 * wuerfel(i * 6 + k), farbe = i % 3 == 1 ? const Color(0xFF6A6670) : _tinte;
      schreibe(c, '${k + 1}', Offset(-2.7, y), gross: 1.5, farbe: farbe, stil: _hand);
      if (k == 4) {
        c
          ..drawPath(Path()..moveTo(-1.4, y + 0.3)..lineTo(-0.6, y - 0.5)..lineTo(0, y + 0.4)..lineTo(0.8, y - 0.4)..lineTo(1.4, y + 0.3), strich(farbe, 0.32))
          ..drawOval(Rect.fromCenter(center: Offset(0.2, y), width: 5, height: 2.1), strich(mische(_rot, const Color(0xFFFF7A50), glimmt), 0.42 + 0.14 * glimmt))
          ..drawLine(Offset(3.4, y - 0.6), Offset(4.4, y + 0.6), strich(_rot, 0.36))
          ..drawLine(Offset(4.4, y - 0.6), Offset(3.4, y + 0.6), strich(_rot, 0.36));
      } else {
        c.drawPath(Path()..moveTo(-1.6, y)..quadraticBezierTo(-1.6 + lang * 0.3, y - 0.8, -1.6 + lang * 0.5, y)..quadraticBezierTo(-1.6 + lang * 0.8, y + 0.7, -1.6 + lang, y - 0.1), strich(farbe.withValues(alpha: 0.75), 0.24));
      }
    }
    // Eine Arbeit ist mit Marmelade geschrieben.
    if (i == 10) c.drawCircle(const Offset(2.4, -3), 0.9, Paint()..color = const Color(0xB3B02A3A));
  }

  // ------------------------------------------------------------------ Ein Kind, das den Mund hält

  void _schweigen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.1 : 1.3, () {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, s = n == 0 ? 9.0 : a.seit, f = a.fertigHer(_milo);
    Haus.buero(c, b, m, hell: 0.95);
    // Gegenüber wohnt ein Hund. Den kann man loben.
    Haus.fenster(c, Rect.fromLTWH(m - 9, -48, 18, 22), (c, r) {
      _aussicht(c, r, t);
      final h = Rect.fromLTRB(r.left + 3, r.top + 8, r.right - 2, r.bottom);
      c
        ..drawRect(h, Paint()..color = const Color(0xFFD9B98C))
        ..drawRect(Rect.fromLTRB(h.left + 3, h.top + 3, h.right - 3, h.bottom - 2), Paint()..color = const Color(0xFF6F8EA4))
        ..drawRect(Rect.fromLTRB(h.left + 2, h.bottom - 2, h.right - 2, h.bottom - 0.8), Paint()..color = _papier);
      final o = Offset(h.center.dx, h.bottom - 2), wedelt = n == 2 ? 1.0 : 0.3;
      c
        ..drawLine(o + const Offset(-2.4, -1), o + Offset(-4 + 0.8 * wedelt * math.sin(t * 16), -3.4), strich(const Color(0xFF8A5A3C), 0.8))
        ..drawOval(Rect.fromLTRB(o.dx - 2.8, o.dy - 3.4, o.dx + 2, o.dy + 0.6), Paint()..color = const Color(0xFF8A5A3C))
        ..drawCircle(o + const Offset(1.4, -4), 1.8, Paint()..color = const Color(0xFF9A6A48))
        ..drawOval(Rect.fromLTRB(o.dx - 0.4, o.dy - 5.4, o.dx + 0.8, o.dy - 2.6), Paint()..color = const Color(0xFF6A4230))
        ..drawOval(Rect.fromLTRB(o.dx + 2, o.dy - 4.2, o.dx + 4, o.dy - 2.8), Paint()..color = const Color(0xFF9A6A48))
        ..drawCircle(o + const Offset(3.9, -3.7), 0.4, Paint()..color = const Color(0xFF17131A));
    });
    // Links fragt Marlies, rechts trinkt Milo.
    Haus.stuhl(c, m - 17);
    Haus.stuhl(c, m + 17, links: true);
    Leute.marlies.sitze(c, Offset(m - 17, 1), zeit: t, nickt: f > 0 ? 0.1 * math.sin(f * 5) * math.exp(-f) : 0.04, beugt: 0.14 * stoss(s, 1), hand: const Offset(6.6, -13.6), andere: const Offset(5.4, -13.2));
    final trinkt = sanft(s, 0.7, 1.05) * (1 - sanft(s, 1.9, 2.2));
    Leute.milo.sitze(c, Offset(m + 17, 1), zeit: t, links: true, sitz: 6.4, wippt: 1, nickt: -0.24 * trinkt, augenZu: trinkt > 0.5, hand: Offset.lerp(const Offset(6.4, -15), const Offset(3.4, -21.6), trinkt)!, andere: Offset.lerp(const Offset(5.6, -14.6), const Offset(2.8, -20.6), trinkt)!, inDerHand: (c) => c
      ..drawPath(Path()..moveTo(-1.8, -3)..lineTo(2, -3)..lineTo(1.6, 1)..lineTo(-1.4, 1)..close(), Paint()..color = const Color(0xFFD9503C))
      ..drawRect(const Rect.fromLTRB(-1.8, -3.4, 2, -2.6), Paint()..color = _papier));
    Haus.tischchen(c, m - 10, m + 10);
    _kanne(c, Offset(m - 1, -11.6), t: t, g: 0.9);
    // Frage, Schluck. Frage, Schluck. Frage, Hund.
    if (n > 0) blase(c, Offset(m - (schmal ? 14 : 17), -25), n == 3 ? '???' : (n == 2 ? '??' : '?'), sanft(s, 0, 0.2) * (n == 3 ? 1 : 1 - sanft(s, 2.4, 2.6)), gross: schmal ? 3.6 : 4.6, links: !schmal);
    if (n > 0 && s > 1.2) blase(c, Offset(m + (schmal ? 15 : 17), -23), '…', sanft(s, 1.9, 2.1), gross: schmal ? 4 : 5, links: schmal);
  });

  // ------------------------------------------------------------------ Zwei Bleche, achtundzwanzig Stücke, und eins

  void _bleche(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, s = a.seit, f = a.fertigHer(_kuchen), m = b.breit * 0.5;
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFFEFE4CE));
    for (var i = -1; i < b.breit / 5 + 1; i++) {
      c.drawRect(Rect.fromLTRB(i * 5.0, -b.hoch - 1, i * 5 + 2.5, b.tief + 1), Paint()..color = const Color(0x333E8798));
    }
    for (var i = 0; i < (b.hoch + b.tief) / 5 + 1; i++) {
      c.drawRect(Rect.fromLTRB(-1, -b.hoch + i * 5.0, b.breit + 1, -b.hoch + i * 5 + 2.5), Paint()..color = const Color(0x333E8798));
    }
    final br = schmal ? 38.0 : 50.0, ho = schmal ? 17.0 : 27.0;
    final bleche = schmal ? [Offset(m, -b.hoch * 0.72), Offset(m, -b.hoch * 0.72 + ho + 5)] : [Offset(m - br / 2 - 6, -b.hoch * 0.58), Offset(m + br / 2 + 1, -b.hoch * 0.58)];
    for (var i = 0; i < 2; i++) {
      final o = bleche[i], r = Rect.fromCenter(center: o, width: br, height: ho), laengs = n > i * 2 ? (n == i * 2 + 1 ? sanft(s, 0, 0.5) : 1.0) : 0.0, quer = n > i * 2 + 1 ? (n == i * 2 + 2 ? (s / 0.7).clamp(0.0, 1.0) * 6 : 6.0) : 0.0;
      c
        ..drawRRect(RRect.fromRectAndRadius(r.inflate(2.2).translate(0.8, 1.2), const Radius.circular(2)), Paint()..color = const Color(0x40000000))
        ..drawRRect(RRect.fromRectAndRadius(r.inflate(2.2), const Radius.circular(2)), Paint()..color = const Color(0xFF4A4650))
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)), Paint()..color = _teig);
      // Apfelspalten in Reihen, wie Dachziegel.
      for (var y = 0; y < (schmal ? 4 : 5); y++) {
        for (var x = 0; x < 12; x++) {
          final p = Offset(r.left + 2.2 + x * (br - 4) / 11, r.top + 2.4 + y * (ho - 4.6) / (schmal ? 3 : 4));
          c
            ..drawArc(Rect.fromCenter(center: p, width: 3.6, height: 3.4), math.pi * 0.9, math.pi * 1.1, false, strich(mische(_apfel, _teig, 0.3 * wuerfel(x * 7 + y)), 1.4))
            ..drawArc(Rect.fromCenter(center: p, width: 4.8, height: 4.6), math.pi * 1.05, math.pi * 0.8, false, strich(const Color(0x99B4513A), 0.3));
        }
      }
      for (var k = 0; k < 26; k++) {
        c.drawCircle(Offset(r.left + 1 + (br - 2) * wuerfel(k + i * 40), r.top + 1 + (ho - 2) * wuerfel(k + 90 + i * 40)), 0.28, Paint()..color = const Color(0xCCFFFFFF));
      }
      final schnitt = strich(const Color(0xFF7A4A2A), 0.7);
      if (laengs > 0) c.drawLine(Offset(r.left, o.dy), Offset(r.left + br * laengs, o.dy), schnitt);
      for (var q = 1; q <= quer.floor(); q++) {
        c.drawLine(Offset(r.left + br * q / 7, r.top), Offset(r.left + br * q / 7, r.bottom), schnitt);
      }
      // Das Messer.
      if ((n == i * 2 + 1 && s < 0.6) || (n == i * 2 + 2 && s < 0.8)) {
        final p = n == i * 2 + 1 ? Offset(r.left + br * laengs, o.dy) : Offset(r.left + br * math.min(6, quer.floor() + 1) / 7, r.top + ho * (0.2 + 0.7 * (quer % 1)));
        c
          ..drawPath(Path()..moveTo(p.dx, p.dy)..lineTo(p.dx + 11, p.dy - 7.6)..lineTo(p.dx + 12.6, p.dy - 5.4)..quadraticBezierTo(p.dx + 6, p.dy - 0.4, p.dx, p.dy)..close(), Paint()..color = const Color(0xFFD9DEE4))
          ..drawLine(Offset(p.dx + 12, p.dy - 6.6), Offset(p.dx + 19, p.dy - 11.6), strich(const Color(0xFF6A3A2A), 2.4));
      }
    }
    // Marlies zählt nach, Stück für Stück.
    if (f > 0.5 && f < 1.9) {
      final k = ((f - 0.5) / 1.4 * 28).floor().clamp(0, 27), o = bleche[k ~/ 14], j = k % 14, p = Offset(o.dx - br / 2 + (j % 7 + 0.5) * br / 7, o.dy + (j < 7 ? -ho / 4 : ho / 4));
      c.drawRect(Rect.fromCenter(center: p, width: br / 7 - 0.6, height: ho / 2 - 0.6), strich(const Color(0xFFFFF6D0), 0.7));
    }
    // Eins mehr. Es weiß, für wen.
    final plus = sanft(f, 1.9, 2.3);
    final to = schmal ? Offset(m + 10, -b.hoch * 0.72 + 2 * ho + 9.6) : Offset(m + br - 8, -5.6);
    if (plus > 0) {
      c
        ..save()
        ..translate(to.dx, to.dy)
        ..scale(0.6 + 0.4 * plus)
        ..drawCircle(const Offset(0.6, 0.8), 6.4, Paint()..color = const Color(0x33000000))
        ..drawCircle(Offset.zero, 6.4, Paint()..color = Colors.white)
        ..drawCircle(Offset.zero, 4.8, strich(const Color(0xFF3E8798), 0.4))
        ..rotate(-0.2)
        ..drawRect(const Rect.fromLTRB(-2.6, -3.4, 2.6, 3.4), Paint()..color = _teig)
        ..drawArc(const Rect.fromLTRB(-2, -3, 2, 1), math.pi * 0.9, math.pi * 1.1, false, strich(_apfel, 1.3))
        ..drawArc(const Rect.fromLTRB(-2, -0.2, 2, 3.8), math.pi * 0.9, math.pi * 1.1, false, strich(_apfel, 1.3))
        ..restore();
      schreibe(c, '28 + 1', to + Offset(-13, 0), gross: 4.4, farbe: const Color(0xFF7A4A2A), stil: _hand, alpha: plus);
    }
    // Jettes Zettel liegt schon seit August hier.
    final z = _zitate(_kuchen);
    if (z.isNotEmpty) {
      final auf = sanft(a.her(_kuchen), 0.2, 0.8), o = schmal ? Offset(m - 11, -b.hoch * 0.72 + 2 * ho + 5.4) : Offset(m - br * 0.8, -5.6);
      if (!schmal || f < 0) {
        c
          ..save()
          ..translate(o.dx, o.dy + 14 * (1 - auf))
          ..rotate(-0.05 + 0.006 * math.sin(t))
          ..drawRect(const Rect.fromLTRB(-13.4, -4.8, 14.2, 6), Paint()..color = const Color(0x33000000))
          ..drawRect(const Rect.fromLTRB(-14, -5.4, 13.6, 5.4), Paint()..color = const Color(0xFFFFF6B8));
        schreibe(c, z.first, const Offset(-0.2, 0), gross: 3.7, farbe: const Color(0xFFB4513A), stil: _hand, breite: 25);
        c.restore();
      }
    }
  }

  // ------------------------------------------------------------------ Das Schultor

  void _schultor(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, f = a.fertigHer(_tor), m = b.breit * 0.5;
    Jahr.himmel(c, b, const [Color(0xFF8FB4CE), Color(0xFFD9DEDC), Color(0xFFF2E3C4)]);
    Jahr.sonne(c, Offset(b.breit * 0.16, -b.hoch * 0.78), 4.6, farbe: const Color(0xFFFFEFC0));
    Jahr.wolke(c, Offset(b.breit * 0.3 + t * 0.3, -b.hoch * 0.86), 1);
    // Die Schule: roter Backstein, viele Fenster, eine Uhr, und auf dem Dach eine Kuppel, die niemand erwähnt.
    final tl = schmal ? m - 1 : m + 2, tr = tl + (schmal ? 18 : 22), sx = (tl + tr) / 2, breit = schmal ? 58.0 : 96.0, dach = -44.0;
    c
      ..drawArc(Rect.fromCenter(center: Offset(sx + 19, dach), width: 13, height: 15), math.pi, math.pi, true, Paint()..color = const Color(0xFF8FA0A8))
      ..drawRect(Rect.fromLTRB(sx - breit / 2, dach, sx + breit / 2, 0), Paint()..color = const Color(0xFFB4604A))
      ..drawRect(Rect.fromLTRB(sx - breit / 2 - 1, dach - 2, sx + breit / 2 + 1, dach), Paint()..color = const Color(0xFF7A3E34))
      ..drawPath(Path()..moveTo(sx - 13, dach)..lineTo(sx, dach - 11)..lineTo(sx + 13, dach)..close(), Paint()..color = const Color(0xFF9A4E3E));
    for (var y = dach + 3; y < -1; y += 3) {
      c.drawLine(Offset(sx - breit / 2, y), Offset(sx + breit / 2, y), strich(const Color(0x1A3A1410), 0.3));
    }
    _uhr(c, Offset(sx, dach - 3.6), 3.2, 7.92);
    for (var i = 0; i < (schmal ? 5 : 9); i++) {
      for (var j = 0; j < 2; j++) {
        if (j == 1 && i == (schmal ? 2 : 4)) continue;
        final r = Rect.fromLTWH(sx - breit / 2 + 4 + i * (breit - 6) / (schmal ? 5 : 9), dach + 5 + j * 14, 6.4, 9);
        c
          ..drawRect(r.inflate(0.8), Paint()..color = const Color(0xFFE8D9C0))
          ..drawRect(r, Paint()..color = const Color(0xFF7FA3B8))
          ..drawLine(r.topCenter, r.bottomCenter, strich(const Color(0xFFE8D9C0), 0.5))
          ..drawLine(r.centerLeft, r.centerRight, strich(const Color(0xFFE8D9C0), 0.5));
        // Aus einem Fenster schaut die halbe sieben b und ist sofort wieder weg.
        if (j == 0 && i >= 2 && i <= 3 && (t % 4) < 1.8) {
          final k = math.sin((t % 4) / 1.8 * math.pi);
          for (final (h, dx) in const [1.7, 4.6].indexed) {
            c.drawCircle(Offset(r.left + dx, r.bottom + 1.2 - 3 * k), 1.3, Paint()..color = h == 0 ? const Color(0xFFEFC8A8) : const Color(0xFFC9946E));
          }
        }
        c.drawRect(Rect.fromLTRB(r.left - 1.2, r.bottom + 0.6, r.right + 1.2, r.bottom + 1.8), Paint()..color = const Color(0xFFE8D9C0));
      }
    }
    // Die Tür, durch die alle müssen.
    c
      ..drawRect(Rect.fromLTRB(sx - 7, -17, sx + 7, 0), Paint()..color = const Color(0xFFE8D9C0))
      ..drawRect(Rect.fromLTRB(sx - 5.6, -15.6, sx + 5.6, 0), Paint()..color = const Color(0xFF4A2C2A))
      ..drawPath(Path()..moveTo(sx - 5.6, 0)..lineTo(sx - 2, -4)..lineTo(sx + 2, -4)..lineTo(sx + 5.6, 0)..close(), Paint()..color = const Color(0xFFC98A4E));
    // Pflaster und Linden.
    verlauf(c, Rect.fromLTRB(-1, 0, b.breit + 1, b.tief + 1), const [Color(0xFFC9B79A), Color(0xFF8A7868), Color(0xFF17131A)], const [0, 0.42, 1]);
    c.drawRect(Rect.fromLTRB(-1, -0.4, b.breit + 1, 0.8), Paint()..color = const Color(0xFFDCCBAE));
    Jahr.baum(c, Offset(schmal ? -2 : m - 47, 0.4), 40, laub: const Color(0xFFC9A83A), t: t, saat: 3);
    if (!schmal) Jahr.baum(c, Offset(m + 52, 0.4), 36, laub: const Color(0xFFB8A648), t: t, saat: 6);
    // Der Zaun links und rechts, dazwischen das Tor. Walter hält einen Flügel.
    final auf = sanft(a.her(_tor), 0.3, 1.4);
    void gitter(double l, double r) {
      for (var x = l; x <= r; x += 2.6) {
        c
          ..drawLine(Offset(x, 0.6), Offset(x, -15), strich(const Color(0xFF2F4A44), 0.6))
          ..drawCircle(Offset(x, -15.6), 0.6, Paint()..color = const Color(0xFF2F4A44));
      }
      c
        ..drawLine(Offset(l, -3), Offset(r, -3), strich(const Color(0xFF2F4A44), 0.7))
        ..drawLine(Offset(l, -12.6), Offset(r, -12.6), strich(const Color(0xFF2F4A44), 0.7));
    }

    gitter(-1, tl - 3);
    gitter(tr + 3, b.breit + 1);
    for (final x in [tl, tr]) {
      c
        ..drawRect(Rect.fromLTRB(x - 2, -21, x + 2, 1), Paint()..color = const Color(0xFFD9C6A4))
        ..drawRect(Rect.fromLTRB(x - 2.8, -22.6, x + 2.8, -21), Paint()..color = const Color(0xFFB9A684))
        ..drawCircle(Offset(x, -24.2), 1.7, Paint()..color = const Color(0xFFB9A684));
    }
    // Der Bogen mit dem Namen.
    c
      ..drawPath(Path()..moveTo(tl, -24)..quadraticBezierTo(sx, schmal ? -52 : -40, tr, -24), strich(const Color(0xFF2F4A44), 1))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(sx, schmal ? -38.6 : -32.6), width: schmal ? 23 : 25, height: 5), const Radius.circular(0.8)), Paint()..color = const Color(0xFF2F4A44));
    schreibe(c, l.ankunft_g21_schule, Offset(sx, schmal ? -38.6 : -32.6), gross: 2.5, farbe: _papier, stil: _titel, breite: 24);
    // Der linke Flügel schwingt auf, bis er fast an der Wand lehnt.
    final fl = (tr - tl - 4) * (1 - 0.72 * auf);
    for (var i = 0; i <= 5; i++) {
      c.drawLine(Offset(tr - 2 - fl * i / 5, 1.4 * auf + 0.8), Offset(tr - 2 - fl * i / 5, -15 - 1 * auf * i / 5), strich(const Color(0xFF3E6058), 0.6));
    }
    c
      ..drawLine(Offset(tr - 2, -3), Offset(tr - 2 - fl, -3 + 0.8 * auf), strich(const Color(0xFF3E6058), 0.7))
      ..drawLine(Offset(tr - 2, -13), Offset(tr - 2 - fl, -13.6), strich(const Color(0xFF3E6058), 0.7));
    // Ein paar, die zu spät sind, überholen dich und sind schon drin.
    void hinein(double x, double y, double v, void Function() wer) {
      final w = Curves.easeIn.transform(v);
      c
        ..save()
        ..translate(x + (sx - 1.5 - x) * v, y + (0.2 - y) * w)
        ..scale(1 - 0.42 * v);
      wer();
      c.restore();
    }

    for (final (i, k) in [_kind1, _kind2].indexed) {
      final v = (t * 0.34 + 0.3 + i * 0.29) % 1.7;
      if (v > 1) continue;
      final lauf = math.min(1.0, v / 0.72), x = -8 + (tl - 1) * lauf;
      hinein(x, 1.6 + i * 0.4, sanft(v, 0.72, 1), () => k.male(c, Offset.zero, zeit: t * 1.6, weg: (x + 20 * v) * 1.4, tempo: 1.5, beugt: 0.1, inDerAnderen: _ranzen, andere: const Offset(-3.4, -13)));
    }
    // Du mit zwei Blechen und einer sehr geraden Haltung. Am Ende durchs Tor.
    final start = schmal ? 4.0 : m - 44, ziel = tl - 11, x = start + (ziel - start) * u, rein = ((f - 2) / 1.6).clamp(0.0, 1.0);
    if (rein < 1) {
      hinein(x, 3.8, rein, () => _du.male(c, weg: x - start + 16 * rein, tempo: 0.8 * math.max(a.tempo, rein > 0 ? 1 : 0), licht: 1, zeit: t, nickt: -0.03, hand: const Offset(6.4, -14.4), andere: const Offset(6, -13.8), inDerHand: _zweiBleche));
    }
    Leute.walter.male(c, Offset(tr - 1.4, 3), zeit: t, links: true, nickt: f > 0 ? 0.05 : -0.04, hand: f > 0.4 ? Offset.lerp(const Offset(3, -12), const Offset(2.6, -24), sanft(f, 0.4, 0.8) * (1 - sanft(f, 1.6, 2)))! : const Offset(3, -12), andere: const Offset(-4.4, -14), hutDafuer: (c) => schirmmuetze(c, const Color(0xFF2E4A78)));
    Jahr.treiben(c, b, t, const [Color(0xFFE0A52E), Color(0xFFC96A34), Color(0xFFD9C04A)], zahl: 12, g: 0.9);
    final z = _zitate(_tor);
    if (z.isNotEmpty && u > 0.2) {
      final eins = z.first.replaceFirst(RegExp(r'[,.]$'), ''), zwei = z.length > 1 ? z[1].replaceFirst(RegExp(r'[,.]$'), '') : eins;
      if (f < 0.3) {
        blase(c, Offset(tr - (schmal ? 4 : 1), -25), eins, sanft(u, 0.2, 0.35), gross: schmal ? 2.6 : 3, links: schmal);
      } else {
        blase(c, Offset(tr - (schmal ? 4 : 1), -25), zwei, sanft(f, 0.3, 0.5), gross: 3, links: schmal);
      }
    }
  }

  static final _kind1 = Mensch('#3D6FB4', '#C9946E', '#1E1716', breit: 0.76, hoch: 0.7), _kind2 = Mensch('#D2482F', '#F0CBAA', '#C97A3A', breit: 0.78, hoch: 0.73);

  static void _ranzen(Canvas c) => c
    ..drawRRect(RRect.fromLTRBR(-3, -4, 2, 3, const Radius.circular(1.2)), Paint()..color = const Color(0xFFE0B22E))
    ..drawRect(const Rect.fromLTRB(-3, -1, 2, -0.2), Paint()..color = const Color(0xFF8A6A1E));

  static void _zweiBleche(Canvas c) {
    for (var i = 0; i < 2; i++) {
      c
        ..drawRRect(RRect.fromLTRBR(-5, -1.4 - i * 3.4, 10, 0.4 - i * 3.4, const Radius.circular(0.5)), Paint()..color = const Color(0xFF4A4650))
        ..drawRRect(RRect.fromLTRBR(-4.2, -2.6 - i * 3.4, 9.2, -1.2 - i * 3.4, const Radius.circular(0.6)), Paint()..color = _teig);
      for (var k = 0; k < 6; k++) {
        c.drawCircle(Offset(-3 + k * 2.2, -2.7 - i * 3.4), 0.6, Paint()..color = _apfel);
      }
    }
  }
}
