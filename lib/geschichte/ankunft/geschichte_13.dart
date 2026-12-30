import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Von wem?: eine Treppe ohne Licht, ein Christbaum, der seit gestern hinausmuss, und neunundneunzig Bücher voller halber
/// Sätze, die jemand austragen sollte.
class AnkunftVonWem extends Ankunftsbild {
  AnkunftVonWem(super.look);

  static const _dunkel = 0, _baum = 1, _buecher = 2;

  @override
  List<String> get atmo => const ['atmo_haus', 'atmo_buero'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.6,
      schnitt: true,
      klang: () => Klang.instanz.spiele('schalter', varianten: 3, laut: 0.6, nach: const Duration(milliseconds: 900)),
      tat: Tat.wischen((l) => l.ankunft_g13_leuchten, Icons.flashlight_on_rounded, mal: 4, ab: 2, hin: const Rect.fromLTRB(0.24, 0.1, 0.78, 0.58)),
    ),
    Augenblick(
      zeile: 1,
      nach: 2,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g13_tippen, Icons.park_rounded, mal: 3, pause: 1, ab: 1.6, klang: (n) {
        if (n == 3) {
          Klang.instanz.einmal('szene_baumnadelt', laut: 0.9);
          return;
        }
        Klang.instanz.spiele('sache_schelle', varianten: 3, laut: 0.5);
        Klang.instanz.spiele('nadel', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 260), spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 0.8,
      tat: Tat.halten((l) => l.ankunft_g13_entlang, Icons.menu_book_rounded, dauer: 8.5, ab: 0.8, klang: (z) {
        if (z.isEven) Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.35, spuerbar: false);
        if (z % 5 == 3) Klang.instanz.spiele('hand_buecher', varianten: 2, laut: 0.3, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 2.4,
      tat: Tat.tippen((l) => l.ankunft_g13_geben, Icons.mark_email_unread_outlined, mal: 3, pause: 0.9, ab: 0.6, klang: (_) {
        Klang.instanz.spiele('blatt', varianten: 4, laut: 0.6);
        Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.4, nach: const Duration(milliseconds: 750));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false), _duDrin = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _dunkel:
        _treppe(c, b, a, schmal);
      case _baum:
        _christbaum(c, b, a, schmal);
      default:
        _tafel(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Im Treppenhaus fehlt eine Glühbirne

  void _treppe(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, w = a.weit, kommt = sanft(t, 0.1, 1.4), an = sanft(t, 1.6, 1.8);
    Haus.treppenhaus(c, b, m + (schmal ? 13 : 24), hell: 0.62);
    Haus.bueste(c, Offset(m + (schmal ? 4 : 6), 0), hell: 0.8);
    // Briefkästen, einer davon steht immer offen.
    final kx = m - (schmal ? 23.0 : 52.0);
    for (var i = 0; i < 6; i++) {
      final r = Rect.fromLTWH(kx + (i % 3) * 7.6, -34 + (i ~/ 3) * 9.0, 6.8, 8);
      c
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6)), Paint()..color = const [Color(0xFFB08A4A), Color(0xFF9A7A44), Color(0xFFA8844A)][i % 3])
        ..drawRect(Rect.fromLTWH(r.left + 1, r.top + 1.4, 4.8, 1), Paint()..color = const Color(0xFF3A2A20))
        ..drawCircle(Offset(r.right - 1.3, r.bottom - 2), 0.4, Paint()..color = const Color(0xFF3A2A20));
      if (i == 4) c.drawRect(Rect.fromLTWH(r.left + 1.6, r.top - 0.4, 3.4, 2.6), Paint()..color = const Color(0xFFF1E6D2));
    }
    // Das Kabel, die Fassung, und darin: nichts.
    final fassung = Offset(m - (schmal ? 6 : 12) + 0.5 * math.sin(t * 0.9), -b.hoch * 0.72);
    c
      ..drawLine(Offset(m - (schmal ? 6 : 12), -b.hoch - 1), fassung, strich(const Color(0xFF17131A), 0.5))
      ..drawPath(Path()..moveTo(fassung.dx - 6.4, fassung.dy + 1)..quadraticBezierTo(fassung.dx, fassung.dy - 7, fassung.dx + 6.4, fassung.dy + 1)..close(), Paint()..color = const Color(0xFF3F7A6A))
      ..drawRect(Rect.fromCenter(center: fassung + const Offset(0, 2), width: 3, height: 3), Paint()..color = const Color(0xFFD7AE5C))
      ..drawOval(Rect.fromCenter(center: fassung + const Offset(0, 3.6), width: 3, height: 0.9), Paint()..color = const Color(0xFF17131A));
    // Du stehst unten und suchst mit der Taschenlampe.
    final x = (schmal ? m - 21 : m - 27) - 16 * (1 - kommt), wo = a.hand ?? (a.spuren.isEmpty ? null : a.spuren.last);
    final ruhe = fassung + const Offset(0, 1), frei = wo == null ? Offset(m + (schmal ? 6 : 12), -14) : Offset(wo.dx * b.breit, wo.dy * (b.hoch + b.tief) - b.hoch), ziel = Offset.lerp(frei, ruhe, a.fertigHer(_dunkel) < 0 ? 0 : sanft(a.fertigHer(_dunkel), 0, 0.7))!;
    final schulter = Offset(x, -19), richtung = (ziel - schulter).direction.clamp(-1.5, 0.7), hand = Offset(8.4 * math.cos(richtung), -19.4 + 8.4 * math.sin(richtung));
    c
      ..save()
      ..translate(x, 1.4);
    _du.male(c, weg: 16 * kommt, tempo: kommt < 1 ? 0.7 : 0, licht: 0.7, zeit: t, nickt: (richtung * 0.3).clamp(-0.3, 0.2), hand: an > 0 ? hand : null, inDerHand: an <= 0
        ? null
        : (c) => c
            ..save()
            ..rotate(richtung)
            ..drawRRect(RRect.fromLTRBR(-0.8, -0.9, 3.6, 0.9, const Radius.circular(0.4)), Paint()..color = const Color(0xFF5A6068))
            ..drawPath(Path()..moveTo(3.4, -0.9)..lineTo(5.2, -1.7)..lineTo(5.2, 1.7)..lineTo(3.4, 0.9)..close(), Paint()..color = const Color(0xFFB9C1C9))
            ..restore());
    c.restore();
    // Alles andere bleibt dunkel. Wohin man schon geleuchtet hat, daran gewöhnen sich die Augen.
    final lampe = Offset(x, 1.4) + hand + Offset(math.cos(richtung), math.sin(richtung)) * 5, r = schmal ? 17.0 : 20.0, dunkel = 0.93 - 0.3 * w;
    if (an > 0) {
      final q = Offset(-math.sin((ziel - lampe).direction), math.cos((ziel - lampe).direction));
      c.drawPath(Path()..moveTo(lampe.dx, lampe.dy)..lineTo(ziel.dx + q.dx * r * 0.7, ziel.dy + q.dy * r * 0.7)..lineTo(ziel.dx - q.dx * r * 0.7, ziel.dy - q.dy * r * 0.7)..close(), Paint()..shader = LinearGradient(begin: Alignment(lampe.dx < ziel.dx ? -1 : 1, lampe.dy < ziel.dy ? -1 : 1), end: Alignment(lampe.dx < ziel.dx ? 1 : -1, lampe.dy < ziel.dy ? 1 : -1), colors: [const Color(0xFFFFF0B8).withValues(alpha: 0.42 * an), const Color(0x00FFF0B8)]).createShader(Rect.fromPoints(lampe, ziel).inflate(1)));
    }
    final alles = Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), gross = r * (1 + 0.6 * w) * math.max(0.02, an);
    c.drawRect(
      alles,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0x00080A16), const Color(0x00080A16), const Color(0xFF080A16).withValues(alpha: dunkel * 0.75), const Color(0xFF080A16).withValues(alpha: dunkel)],
          stops: const [0, 0.5, 0.78, 1],
        ).createShader(Rect.fromCircle(center: ziel, radius: gross * 1.4)),
    );
    if (an > 0) schein(c, ziel, r * 1.1, const Color(0xFFFFF0B8), 0.24 * an);
  }

  // ------------------------------------------------------------------ Der Christbaum steht noch

  void _christbaum(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, st = stoss(a.seit, 0.7);
    heran(c, m, schmal ? 1 : 1.12, () {
      Haus.buero(c, b, m, hell: 0.9);
      if (!schmal) Haus.fenster(c, Rect.fromLTWH(m + 40, -47, 22, 28), (c, r) => Haus.daecher(c, r, weiss: true, zeit: t));
      if (!schmal) Haus.schrank(c, Offset(m - 54, 0), schloesser: 0);
      Haus.kalender(c, Offset(m + (schmal ? 25 : 30), -36), '7');
      // Unter dem Baum liegt, was gestern noch oben hing.
      final h = 2.0 + 1.3 * n;
      c.drawPath(Path()..moveTo(m - 24, 1.4)..quadraticBezierTo(m - 4, 1.4 - 2 * h, m + 14, 1.4)..close(), Paint()..color = const Color(0xFF4F6B3A));
      for (var i = 0; i < 60 + 50 * n; i++) {
        final o = Offset(m - 4 + (wuerfel(i) - 0.5) * (36 + 4 * n), 2.4 - 1.6 * h * wuerfel(i + 7) * (1 - 1.6 * (wuerfel(i) - 0.5).abs()));
        c.drawLine(o, o + Offset(1.3 * math.cos(i * 1.7), 0.7 * math.sin(i * 1.7)), strich(i % 4 == 0 ? const Color(0xFF8A9A4A) : const Color(0xFF5E7E44), 0.28));
      }
      _tanne(c, Offset(m - 4, 1), t, n, st, a.seit);
      // Nadeln im Fall.
      if (a.seit < 1.6 && n > 0) {
        for (var i = 0; i < 70; i++) {
          final v = a.seit * 1.5 - 0.5 * wuerfel(i + 3), y = -46 + 40 * wuerfel(i + 11) + 34 * v * v;
          if (v <= 0 || y > 1.4) continue;
          final o = Offset(m - 4 + (wuerfel(i) - 0.5) * (10 + 26 * wuerfel(i + 11)), y);
          c.drawLine(o, o + Offset(1.4 * math.cos(i + v * 6), 1.4 * math.sin(i + v * 6)), strich(const Color(0xFF6E8E4E), 0.32));
        }
      }
      // Marlies hat es sich überlegt. Morgen.
      final mx = m + (schmal ? 19.0 : 24.0);
      Leute.marlies.male(c, Offset(mx, 1.6), zeit: t, links: true, nickt: n == 0 ? -0.12 : 0.02 + 0.1 * stoss(a.seit - 0.6, 0.6), hand: const Offset(3.4, -13), andere: const Offset(4.4, -12.4), inDerHand: (c) => Haus.tasse(c, const Offset(1.2, 1.6), const Color(0xFFD6437F), g: 1.1, dampf: 0.8, zeit: t));
      blase(c, Offset(mx - 2, -25.6), l.ankunft_g13_morgen, n == 0 ? 0 : sanft(a.seit, 0.5, 0.8), gross: 3.2 + 0.3 * n, links: true);
      c
        ..save()
        ..translate(m - (schmal ? 24 : 27), 2.2);
      final vor = stoss(a.seit, 0.5);
      _duDrin.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.1, hand: Offset(5.4 + 5 * vor, -17 - 2 * vor));
      c.restore();
    });
  }

  /// Ein Christbaum im Januar: ein bisschen durchsichtig, der Stern hängt schief.
  void _tanne(Canvas c, Offset o, double t, int n, double st, double seit) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(0.92)
      ..rotate(0.025 * math.sin(seit * 18) * math.max(0, 1 - seit * 1.1))
      ..drawRect(const Rect.fromLTRB(-1.4, -9, 1.4, -1), Paint()..color = const Color(0xFF5A3A2C))
      ..drawPath(Path()..moveTo(-6, 0.4)..lineTo(-4.6, -3.6)..lineTo(4.6, -3.6)..lineTo(6, 0.4)..close(), Paint()..color = const Color(0xFFA8412F));
    final satt = mische(const Color(0xFF3E6B46), const Color(0xFF7E8A54), 0.2 + 0.22 * n);
    for (var i = 0; i < 5; i++) {
      final u = -6.0 - i * 8.6, w = 17.5 - i * 3.1, oben = u - 13;
      final p = Path()..moveTo(0, oben);
      for (var k = 0; k <= 8; k++) {
        final x = w - 2 * w * k / 8;
        p.lineTo(x, u + (k.isEven ? 1.4 : -1.2) - 1.6 * (x / w).abs() * (1 - (x / w).abs()));
      }
      c.drawPath(p..close(), Paint()..color = mische(satt, Colors.black, 0.16 * (4 - i) / 4));
      // Wo es kahl wird, sieht man die Äste.
      for (var k = 0; k < 2 + n; k++) {
        final x = (wuerfel(i * 9 + k) - 0.5) * w * 1.3;
        c.drawLine(Offset(x * 0.2, u - 6), Offset(x, u - 0.6), strich(const Color(0xFF6A4A34), 0.4));
      }
    }
    // Kugeln, Lametta, eine Kette, die noch leuchtet.
    const bunt = [Color(0xFFD6437F), Color(0xFFE3BE6A), Color(0xFF6FA8C6), Color(0xFFC0392B)];
    for (var i = 0; i < 15; i++) {
      final e = i % 5, w = 14.5 - e * 2.9, k = (wuerfel(i + 20) * 2 - 1) * w * 0.86, p = Offset(k, -7.4 - e * 8.6 - 3 * wuerfel(i + 2)), sw = 0.9 * math.sin(seit * 14 + i) * math.max(0, 1 - seit);
      if (i.isEven) {
        c
          ..drawLine(p + const Offset(0, -2), p + Offset(sw, 0), strich(const Color(0xFFD7AE5C), 0.2))
          ..drawCircle(p + Offset(sw, 0), 1.35, Paint()..color = bunt[i % 4])
          ..drawCircle(p + Offset(sw - 0.4, -0.4), 0.35, Paint()..color = const Color(0xCCFFFFFF));
      } else {
        final an = 0.6 + 0.4 * math.sin(t * 2.2 + i * 1.9);
        schein(c, p, 3.4, const Color(0xFFFFE08A), 0.6 * an);
        c.drawCircle(p, 0.5, Paint()..color = const Color(0xFFFFF6CC));
      }
    }
    c
      ..translate(0, -54)
      ..rotate(0.2 + 0.16 * n);
    final stern = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 3.8 : 1.6, w = -math.pi / 2 + i * math.pi / 5;
      i == 0 ? stern.moveTo(r * math.cos(w), r * math.sin(w)) : stern.lineTo(r * math.cos(w), r * math.sin(w));
    }
    c
      ..drawPath(stern..close(), Paint()..color = const Color(0xFFE3BE6A))
      ..restore();
  }

  // ------------------------------------------------------------------ Neunundneunzig Bücher, Rücken an Rücken

  static const _laenge = 236.0, _platte = -12.6;

  void _tafel(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, u = a.anteil(_buecher), ende = a.i > _buecher, x = 8 + (_laenge - 34) * u, blick = (x - m + (schmal ? 11 : 14)).clamp(0.0, _laenge + 34 - b.breit * (schmal ? 0.9 : 0.96)).toDouble();
    final gib = ende ? a.mal : 0;
    c
      ..save()
      ..translate(-blick, 0);
    // Wände und Dielen reichen über die ganze Tafel.
    final weit = (e: b.e, y0: b.y0, breit: _laenge + 40, hoch: b.hoch, tief: b.tief);
    Haus.buero(c, weit, 0, hell: 0.82);
    for (final (i, fx) in const [26.0, 84.0, 142.0].indexed) {
      if (fx + 24 < blick || fx > blick + b.breit) continue;
      Haus.fenster(c, Rect.fromLTWH(fx, -47, 20, 27), (c, r) => Haus.daecher(c, r, weiss: true, zeit: t + i * 5));
    }
    for (final lx in const [64.0, 122.0, 180.0]) {
      Haus.lampe(c, weit, lx, -b.hoch * 0.78, an: 0.5, schirm: const Color(0xFF9A3B4F));
    }
    _ofen(c, const Offset(_laenge + 12, 0), t);
    // Du gehst dahinter entlang und liest die Rücken.
    final geht = a.i == _buecher ? a.tempo : 0.0;
    if (ende) {
      final wx = _laenge - 9.0, auf = sanft(a.her(_buecher + 1), 0, 0.7);
      Leute.walter.male(c, Offset(wx + 14 * (1 - auf), -1), zeit: t, links: true, weg: 14 * (1 - auf), tempo: auf < 1 ? 0.7 : 0, nickt: 0.08 + 0.06 * stoss(a.seit - 0.7, 0.4), hand: const Offset(6.6, -15.4), andere: const Offset(2.4, -16), inDerHand: (c) => _tasche(c, gib + sanft(a.seit, 0.6, 0.8) - 1));
    }
    c
      ..save()
      ..translate(x, -1);
    _duDrin.male(c, weg: x, tempo: geht, licht: 1, zeit: t, nickt: 0.2, hand: ende ? Offset(7 + 2.4 * stoss(a.seit, 0.5), -15.6 - 2 * stoss(a.seit, 0.5)) : Offset(6.4, -16.4 + 0.5 * math.sin(x * 0.9)));
    c.restore();
    _dieBuecher(c, t, blick, b.breit, ende ? gib : 0, a.seit);
    // Halbe Blätter fliegen in Walters Tasche.
    if (gib > 0 && a.seit < 1) {
      final v = sanft(a.seit, 0.1, 0.8), von = Offset(x + 9, _platte - 11), nach = const Offset(_laenge - 15.4, -17), o = Offset.lerp(von, nach, v)! + Offset(0, -14 * math.sin(v * math.pi));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.5 * math.sin(v * 7))
        ..scale(1.5 - 0.6 * v);
      _halbesBlatt(c);
      c.restore();
    }
    c.restore();
  }

  void _dieBuecher(Canvas c, double t, double blick, double breit, int gib, double seit) {
    // Das Tischtuch, die Platte, darauf die Bücher in einer Reihe. Kein Teller mehr.
    c
      ..drawRect(const Rect.fromLTRB(3, _platte + 0.6, _laenge - 3, 5.4), Paint()..color = const Color(0xFFCDBE9E))
      ..drawRect(const Rect.fromLTRB(1, _platte - 0.4, _laenge - 1, _platte + 2.4), Paint()..color = const Color(0xFFE9DDC4));
    for (var x = 9.0; x < _laenge - 4; x += 7.5) {
      if (x < blick - 2 || x > blick + breit + 2) continue;
      c.drawLine(Offset(x, _platte + 3), Offset(x, 5.2), strich(const Color(0x33403024), 0.5));
    }
    const leder = [Color(0xFF6B2F35), Color(0xFF2F4A5E), Color(0xFF3F5E42), Color(0xFF7A5A34), Color(0xFF4A3A5A), Color(0xFF8A4A34)];
    const w = (_laenge - 26) / 99;
    for (var i = 0; i < 99; i++) {
      final x = 5 + i * w;
      if (x < blick - 3 || x > blick + breit + 3) continue;
      final h = 9.4 + 1.8 * wuerfel(i + 4), f = leder[(wuerfel(i) * 6).floor()], r = Rect.fromLTRB(x + 0.05, _platte - h, x + w - 0.05, _platte - 0.3);
      c
        ..drawRect(r, Paint()..color = f)
        ..drawRect(Rect.fromLTRB(r.left, r.top + 1, r.right, r.top + 1.35), Paint()..color = const Color(0x99E3BE6A))
        ..drawRect(Rect.fromLTRB(r.left, r.bottom - 1.5, r.right, r.bottom - 1.15), Paint()..color = const Color(0x99E3BE6A))
        ..drawRect(Rect.fromLTRB(r.left + 0.25, r.top + 2.2, r.right - 0.25, r.top + 4.6), Paint()..color = const Color(0xFFF1E6D2));
      schreibe(c, '${i + 1}', Offset(r.center.dx, r.top + 3.4), gross: 1.35, farbe: const Color(0xFF2B2430), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
    }
  }

  static void _halbesBlatt(Canvas c) {
    final p = Path()
      ..moveTo(-3, -2.6)
      ..lineTo(3, -2.6)
      ..lineTo(3, 1.6);
    for (var i = 1; i <= 8; i++) {
      p.lineTo(3 - i * 0.75, i.isEven ? 1.7 : 2.6);
    }
    c.drawPath(p..close(), Paint()..color = const Color(0xFFFBF4E2));
    for (final (y, l) in const [(-1.6, 2.2), (-0.6, 1.6), (0.4, 2.3)]) {
      c.drawLine(Offset(-2.3, y), Offset(l, y), strich(const Color(0xFF3F5A86), 0.3));
    }
  }

  /// Walters Posttasche, die Klappe offen. Je voller, desto mehr Ecken sehen heraus.
  static void _tasche(Canvas c, double voll) {
    for (var i = 0; i < voll.round(); i++) {
      c
        ..save()
        ..translate(-1.8 + i * 1.8, -0.6 - 0.5 * i)
        ..rotate(-0.3 + 0.3 * i)
        ..scale(0.7);
      _halbesBlatt(c);
      c.restore();
    }
    c
      ..drawRRect(RRect.fromLTRBR(-5, 0, 5, 8.6, const Radius.circular(1)), Paint()..color = const Color(0xFF8A5230))
      ..drawRRect(RRect.fromLTRBR(-4.2, 2.6, 4.2, 7.6, const Radius.circular(0.8)), strich(const Color(0xFF5E3620), 0.4))
      ..drawRect(const Rect.fromLTRB(-0.8, 1.6, 0.8, 3.8), Paint()..color = const Color(0xFFD7AE5C));
  }

  /// Der Kachelofen am Ende der Tafel. Er macht, was er kann.
  static void _ofen(Canvas c, Offset o, double t) {
    final r = Rect.fromLTRB(o.dx - 9, -42, o.dx + 13, 0.6);
    c
      ..drawRect(Rect.fromLTRB(o.dx - 1, -90, o.dx + 5, -42), Paint()..color = const Color(0xFF3F6A60))
      ..drawRect(r, Paint()..color = const Color(0xFF4F8478))
      ..drawRect(Rect.fromLTRB(r.left - 1.6, -44, r.right + 1.6, -41), Paint()..color = const Color(0xFF6AA396));
    for (var y = -40.0; y < -1; y += 6.6) {
      for (var x = r.left + 0.6; x < r.right - 4; x += 7.2) {
        c.drawRect(Rect.fromLTWH(x, y, 6.4, 5.8), strich(const Color(0xFF3A675C), 0.5));
      }
    }
    final glut = 0.8 + 0.2 * math.sin(t * 5) * math.sin(t * 3.1), tuer = Offset(o.dx + 2, -10);
    schein(c, tuer, 24, const Color(0xFFFF9A4A), 0.42 * glut);
    c
      ..drawRect(Rect.fromCenter(center: tuer, width: 11, height: 9), Paint()..color = const Color(0xFF17131A))
      ..drawRect(Rect.fromCenter(center: tuer, width: 8.4, height: 6), Paint()..color = mische(const Color(0xFFB0401E), const Color(0xFFFFB04A), glut));
    for (var i = -1; i <= 1; i++) {
      c.drawLine(tuer + Offset(i * 2.4, -3), tuer + Offset(i * 2.4, 3), strich(const Color(0xFF17131A), 0.7));
    }
  }
}
