import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Die Stimme im Vorzimmer: ein Schild auf der Treppe, ein Kerzenständer aus weichem Bleistift, Fatmas erster Tag, und
/// etwas Schwarzes in deiner Tasche.
class AnkunftVorzimmer extends Ankunftsbild {
  AnkunftVorzimmer(super.look);

  static const _schild = 0, _stift = 1, _papier = 3;

  @override
  List<String> get atmo => const ['atmo_haus', 'atmo_haus', 'atmo_buero'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.4,
      tat: Tat.tippen((l) => l.ankunft_g2_nageln, Icons.hardware_rounded, mal: 3, ab: 1, klang: (n) {
        Klang.instanz.spiele('hand_nagel', laut: 0.7);
        if (n == 3) Klang.instanz.einmal('szene_einerlacht', laut: 0.6, nach: const Duration(milliseconds: 700));
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.6,
      schnitt: true,
      tat: Tat.wischen((l) => l.ankunft_g2_zeichnen, Icons.edit_rounded, mal: 4, ab: 3, hin: const Rect.fromLTRB(0.35, 0.2, 0.65, 0.6), klang: (n) {
        if (n % 3 == 1) Klang.instanz.spiele('buntstift', laut: 0.5, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 1.8,
      tat: Tat.tippen((l) => l.ankunft_g2_geben, Icons.back_hand_rounded, mal: 3, pause: 1, ab: 0.8, klang: (n) {
        switch (n) {
          case 1:
            Klang.instanz.spiele('eigen_schluessel', laut: 0.7, nach: const Duration(milliseconds: 420));
          case 2:
            Klang.instanz.spiele('pass_licht_an', laut: 0.6, nach: const Duration(milliseconds: 460));
          default:
            Klang.instanz.spiele('ding_tasse', laut: 0.7, nach: const Duration(milliseconds: 440));
        }
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 3.6,
      tat: Tat.tippen((l) => l.ankunft_g2_tasche, Icons.search_rounded, mal: 1, ab: 1.6, klang: (_) {
        Klang.instanz.spiele('blatt', varianten: 4, laut: 0.5);
        Klang.instanz.spiele('regung_stoff', laut: 0.5, nach: const Duration(milliseconds: 2500));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 66), schmal = s.width < s.height;
    a.i <= _stift ? _treppe(c, b, a, schmal) : _buero(c, b, a, schmal);
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Auf der Treppe

  void _treppe(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * (schmal ? 0.48 : 0.46), her = a.her(_stift), zeichnet = a.i == _stift, nah = zeichnet ? sanft(her, 1.8, 3.2) : 0.0;
    // Zum Zeichnen rückt das Bild ganz nah an das Schild.
    final z = 1 + (schmal ? 0.75 : 1.25) * nah, blick = Offset(m, -31);
    c
      ..save()
      ..translate(blick.dx + (b.breit / 2 - blick.dx) * nah, blick.dy + (-b.hoch * (schmal ? 0.52 : 0.47) - blick.dy) * nah)
      ..scale(z)
      ..translate(-blick.dx, -blick.dy);
    Haus.treppenhaus(c, b, m + (schmal ? 22 : 34));
    // Oben rechts fällt Tageslicht durchs Treppenfenster.
    c.drawPath(
      Path()
        ..moveTo(m + 60, -b.hoch)
        ..lineTo(m + 84, -b.hoch)
        ..lineTo(m + 30, 0)
        ..lineTo(m - 6, 0)
        ..close(),
      Paint()..color = const Color(0x24FFF6D8),
    );
    Haus.bueste(c, Offset(m - (schmal ? 26 : 38), 0));
    _dasSchild(c, Offset(m, -31), a);

    if (!zeichnet) {
      // Herr Kubin steht auf seiner Trittleiter und schlägt zu.
      final schlag = stoss(a.seit, 0.34), fertig = a.mal >= 3 ? a.seit : -1.0, lacht = fertig > 0.7 ? 0.14 * math.sin(fertig * 15).abs() * (1 - sanft(fertig, 2.2, 3)) : 0.0;
      _tritt(c, Offset(m - 16.5, 0.6));
      Leute.kubin.male(
        c,
        Offset(m - 16, -5.2),
        zeit: t,
        nickt: -0.22 + lacht,
        beugt: -0.06 * lacht,
        hand: fertig > 0.5 ? const Offset(1, -10) : Offset(6 - 4 * (1 - schlag), -25.4 - 5.4 * (1 - schlag)),
        andere: fertig > 0.5 ? null : const Offset(7.4, -24),
        inDerHand: (c) => c
          ..save()
          ..rotate(fertig > 0.5 ? 1.5 : -0.5 + 0.9 * schlag)
          ..drawRect(const Rect.fromLTRB(-0.4, -5.4, 0.4, 1), Paint()..color = const Color(0xFFB98A54))
          ..drawRRect(RRect.fromLTRBR(-1.5, -6.8, 1.9, -5, const Radius.circular(0.3)), Paint()..color = const Color(0xFF5A6068))
          ..restore(),
      );
      if (schlag > 0.6) {
        for (var i = 0; i < 6; i++) {
          final w = i * 1.05, o = Offset(m - 10.6, -38);
          c.drawLine(o + Offset(math.cos(w), math.sin(w)) * 1.6, o + Offset(math.cos(w), math.sin(w)) * 3.2, strich(const Color(0xFFFFE27A), 0.4));
        }
      }
    } else {
      // Fatma kommt, liest, schluckt.
      final kommt = sanft(her, 0, 1.5), x = -14 + (m - 15 + 14) * kommt, liest = sanft(her, 1.5, 1.9), schluckt = stoss(her - 2.3, 0.5);
      final spitze = a.i == _stift && her > 3 ? _stiftBei(a, Offset(m, -31)) : null;
      Leute.fatma.male(
        c,
        Offset(x, 1),
        zeit: t,
        weg: x + 14,
        tempo: kommt < 1 ? 0.9 * (1 - (2 * kommt - 1).abs() * 0.4) : 0,
        nickt: -0.24 * liest + 0.2 * schluckt,
        hand: spitze == null ? null : Offset((spitze.dx - x - 1.6) / 0.96, (spitze.dy - 1 + 1.4) / 0.98),
        inDerHand: spitze == null ? null : (c) => c
          ..drawLine(const Offset(-0.6, 0.6), const Offset(1.4, -1.2), strich(const Color(0xFFF2B63C), 0.7))
          ..drawLine(const Offset(1.4, -1.2), const Offset(1.8, -1.6), strich(const Color(0xFF2B2430), 0.5)),
      );
    }
    c.restore();
  }

  static void _tritt(Canvas c, Offset o) {
    final p = strich(const Color(0xFFB98A54), 1);
    c
      ..drawLine(o + const Offset(-4.6, 0), o + const Offset(-3, -5.4), p)
      ..drawLine(o + const Offset(4.6, 0), o + const Offset(3, -5.4), p)
      ..drawLine(o + const Offset(-4, -2.4), o + const Offset(4, -2.4), p)
      ..drawRect(Rect.fromLTRB(o.dx - 5, o.dy - 6.2, o.dx + 5, o.dy - 5), Paint()..color = const Color(0xFFD0A468));
  }

  /// Der Kerzenständer unter dem Satz, in einem Zug. Nullpunkt ist die Mitte des Schilds.
  static final Path _kerze = Path()
    ..moveTo(-4.4, 8.2)
    ..quadraticBezierTo(0, 7.2, 4.4, 8.2)
    ..quadraticBezierTo(0, 9.2, -4.4, 8.2)
    ..moveTo(-0.7, 7.6)
    ..cubicTo(-1.6, 6.4, 0.2, 6, -0.6, 4.8)
    ..moveTo(0.7, 7.6)
    ..cubicTo(1.6, 6.4, -0.2, 6, 0.6, 4.8)
    ..moveTo(-2, 4.8)
    ..quadraticBezierTo(0, 5.8, 2, 4.8)
    ..lineTo(1.6, 4.2)
    ..lineTo(-1.6, 4.2)
    ..close()
    ..moveTo(-0.9, 4.2)
    ..lineTo(-0.9, 0.6)
    ..quadraticBezierTo(0, 0.2, 0.9, 0.6)
    ..lineTo(0.9, 4.2)
    ..moveTo(0, 0.5)
    ..lineTo(0, -0.1)
    ..moveTo(0, -0.1)
    ..cubicTo(-1.5, -1.2, 0, -2, 0, -3)
    ..cubicTo(0, -2, 1.5, -1.2, 0, -0.1)
    ..moveTo(4.2, 7.4)
    ..cubicTo(6.6, 6.6, 6, 4.8, 4, 5.6);
  static final _zuege = _kerze.computeMetrics().toList();
  static final double _laenge = _zuege.fold(0, (n, z) => n + z.length);

  Offset _stiftBei(Ankunftsstand a, Offset o) {
    var rest = _laenge * a.weit.clamp(0.001, 0.999);
    for (final z in _zuege) {
      if (rest <= z.length) return o + const Offset(0, 1.4) + z.getTangentForOffset(rest)!.position;
      rest -= z.length;
    }
    return o;
  }

  void _dasSchild(Canvas c, Offset o, Ankunftsstand a) {
    // Drei Schläge, und mit jedem hängt es gerader.
    final n = a.i > _schild ? 3.0 : a.mal - 1 + sanft(a.seit, 0.12, 0.3), schief = a.i > _schild ? 0.0 : (a.mal == 0 ? 0.16 : 0.16 * (1 - n / 3)) + 0.03 * math.sin(a.seit * 26) * math.exp(-a.seit * 7);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..translate(-12.2, -7.3)
      ..rotate(schief)
      ..translate(12.2, 7.3)
      ..drawRRect(RRect.fromLTRBR(-13.4, -8.4, 14.6, 12.6, const Radius.circular(0.8)), Paint()..color = const Color(0x33000000))
      ..drawRRect(RRect.fromLTRBR(-14, -9, 14, 12, const Radius.circular(0.8)), Paint()..color = const Color(0xFFFBF4E2))
      ..drawRRect(RRect.fromLTRBR(-13.2, -8.2, 13.2, 11.2, const Radius.circular(0.5)), strich(const Color(0xFF2F5A54), 0.45));
    schreibe(c, zitat(_schild), const Offset(0, -4), gross: 2.7, farbe: const Color(0xFF2B2430), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), breite: 24);
    c.drawCircle(const Offset(-12.2, -7.3), 0.55, Paint()..color = const Color(0xFF5A6068));
    if (a.i > _schild || a.mal >= 1) c.drawCircle(const Offset(12.2, -7.3), 0.55, Paint()..color = const Color(0xFF5A6068));
    if (a.i == _stift && a.weit > 0) {
      var rest = _laenge * a.weit;
      final grau = strich(const Color(0xFF5B5560), 0.42), p = Path();
      for (final z in _zuege) {
        if (rest <= 0) break;
        p.addPath(z.extractPath(0, math.min(rest, z.length)), Offset.zero);
        rest -= z.length;
      }
      c
        ..save()
        ..translate(0, 1.4)
        ..drawPath(p, grau)
        ..drawPath(p, strich(const Color(0x335B5560), 1.1))
        ..restore();
      // Fertig, und für einen Augenblick brennt sie wirklich.
      final f = a.fertigHer(_stift);
      if (f > 0) schein(c, const Offset(0, -0.6), 9, const Color(0xFFFFC84A), 0.7 * stoss(f, 2.4) * (0.85 + 0.15 * math.sin(f * 23)));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Ihr erster Tag

  void _buero(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_papier), inne = a.i == _papier, nah = inne ? sanft(her, 0.2, 1.6) : 0.0, dich = m - (schmal ? 27 : 40);
    // Am Ende bleibt das Bild bei dir und deiner Tasche.
    final z = 1 + (schmal ? 0.7 : 0.9) * nah;
    c
      ..save()
      ..translate((dich + 1) + (m - (schmal ? 4 : 10) - dich - 1) * nah, -12 - (schmal ? 10 : 5) * nah)
      ..scale(z)
      ..translate(-(dich + 1), 12);
    Haus.buero(c, b, m, hell: 0.75);
    Haus.fenster(c, Rect.fromLTRB(m - (schmal ? 18 : 30), -50, m + (schmal ? 0 : -6), -20), (c, r) => Haus.daecher(c, r, nacht: 0.05));
    // Siebzehn alte Tassen an ihren Haken, und ein neuer Haken.
    final bord = Offset(m + (schmal ? 6 : 4), -42);
    c.drawRect(Rect.fromLTWH(bord.dx - 1.4, bord.dy - 1, 35, 1.2), Paint()..color = const Color(0xFF6D4636));
    c.drawRect(Rect.fromLTWH(bord.dx - 1.4, bord.dy + 8.4, 35, 1.2), Paint()..color = const Color(0xFF6D4636));
    const bunt = [Color(0xFFB5533C), Color(0xFF3F6B8A), Color(0xFFC79A3C), Color(0xFF5E8A5A), Color(0xFF7A5C8A), Color(0xFF8A6A54)];
    for (var i = 0; i < 18; i++) {
      final o = bord + Offset(1.4 + (i % 9) * 3.8, i < 9 ? 1.6 : 11);
      c.drawArc(Rect.fromCircle(center: o, radius: 0.7), 0, math.pi, false, strich(i == 17 ? const Color(0xFFFFE27A) : const Color(0xFF3A2621), 0.4));
      if (i < 17) Haus.tasse(c, o + const Offset(-1.2, 4), mische(bunt[i % 6], const Color(0xFF6A5A50), 0.25), g: 0.86);
    }
    final glanz = !inne && a.mal == 0 ? 0.5 + 0.5 * math.sin(t * 3) : 0.0;
    schein(c, bord + const Offset(1.4 + 8 * 3.8, 11.6), 4, const Color(0xFFFFE27A), 0.5 * glanz);
    Haus.tisch(c, m - 14, m + 16);
    // Papiere und eine Schreibtischlampe.
    c
      ..drawRect(Rect.fromLTRB(m - 11, -12, m - 4, -11.4), Paint()..color = Haus.creme)
      ..drawRect(Rect.fromLTRB(m - 10.4, -12.7, m - 3.6, -12), Paint()..color = const Color(0xFFE0D2B6))
      ..drawLine(Offset(m + 10, -11.4), Offset(m + 10, -18), strich(Haus.messing, 0.6))
      ..drawPath(Path()..moveTo(m + 6.4, -17.6)..quadraticBezierTo(m + 10, -23, m + 13.6, -17.6)..close(), Paint()..color = const Color(0xFF2F6A5A));

    final n = inne ? 3 : a.mal, flug = inne ? 1.0 : sanft(a.seit, 0.1, 0.55), gibt = inne ? 0.0 : stoss(a.seit, 0.9);
    final fx = m - (schmal ? 11.0 : 19.0), mx = m + 21.0;
    // Fatma nimmt, was kommt: Schlüssel, Lampe, Tasse.
    final dreht = inne ? sanft(her, 0, 0.1) * (a.mal > 0 ? sanft(a.seit, 2.0, 2.3) : 0) : 0.0;
    void hand1(Canvas c) {
      if (n > 2 || n == 2 && flug >= 1) _taschenlampe(c, (0.9 + 0.1 * math.sin(t * 2)) * (1 - dreht));
      if (n > 1 || n == 1 && flug >= 1) _schluessel(c);
    }

    Leute.fatma.male(
      c,
      Offset(fx, 1.4),
      zeit: t,
      links: dreht > 0.5,
      nickt: inne ? 0.06 : -0.05 + 0.16 * stoss(a.seit - 0.5, 0.5),
      hand: Offset(5.4, -13.6 - 1.4 * gibt),
      andere: n >= 3 ? const Offset(5.8, -16.4) : null,
      inDerHand: hand1,
      inDerAnderen: n > 3 || n == 3 && flug >= 1 ? (c) => Haus.tasse(c, const Offset(1.4, 1.2), const Color(0xFFD6437F), nummer: '18', gespiegelt: dreht > 0.5, g: 1.35) : null,
    );
    Leute.marlies.male(
      c,
      Offset(mx, 1.4),
      zeit: t,
      links: true,
      nickt: 0.1 * gibt,
      beugt: 0.16 * gibt,
      hand: Offset(4 + 4.6 * gibt, -14 - 2 * gibt),
      inDerHand: n >= 3 ? null : (c) => switch (n) {
        0 => _schluessel(c),
        1 => _taschenlampe(c, 0),
        _ => Haus.tasse(c, const Offset(1, 1), const Color(0xFFD6437F), g: 1.2),
      },
    );
    if (!inne && n > 0 && flug < 1) {
      final p = Offset.lerp(Offset(mx - 8, -16), Offset(fx + 6, -14), flug)! + Offset(0, -12 * math.sin(flug * math.pi));
      c
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(flug * math.pi * 2 * (n == 3 ? 0 : 1));
      switch (n) {
        case 1:
          _schluessel(c);
        case 2:
          _taschenlampe(c, 0);
        default:
          Haus.tasse(c, const Offset(0, 1.6), const Color(0xFFD6437F), nummer: '18', g: 1.35);
      }
      c.restore();
    }
    if (!inne && n == 3 && a.seit > 0.5) {
      final f = a.seit - 0.5;
      schein(c, Offset(fx + 7, -16), 11, const Color(0xFFFFE9A8), 0.5 * (1 - sanft(f, 1, 2.6)));
      for (var i = 0; i < 7; i++) {
        final w = i * 0.9 + 0.3, d = 4 + 7 * sanft(f, 0, 0.8);
        c.drawCircle(Offset(fx + 7, -16) + Offset(math.cos(w), math.sin(w)) * d, 0.5 * (1 - sanft(f, 0.4, 1.2)), Paint()..color = const Color(0xFFFFE27A));
      }
    }
    _dich(c, Offset(dich, 1.8), a, inne, t);
    c.restore();
  }

  void _dich(Canvas c, Offset o, Ankunftsstand a, bool inne, double t) {
    final s = inne && a.mal > 0 ? a.seit : -1.0, raus = s < 0 ? 0.0 : sanft(s, 0.1, 0.7) * (1 - sanft(s, 2.3, 2.7));
    c
      ..save()
      ..translate(o.dx, o.dy);
    final hand = !inne ? null : Offset(2.2 + 3.4 * raus, -9.6 - 5 * raus);
    _du.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.95,
      zeit: t,
      nickt: 0.3 * raus + (s > 2.4 ? -0.1 * sanft(s, 2.4, 2.8) : 0),
      hand: hand,
      inDerHand: raus > 0.05 ? (c) => _schwarz(c, raus) : null,
    );
    // Die Manteltasche liegt über der Hand, solange sie darin steckt. Eine Ecke schaut immer heraus.
    if (raus < 0.4) {
      c
        ..save()
        ..translate(1, -10.4)
        ..rotate(-0.12);
      if (raus < 0.05) c.drawPath(Path()..moveTo(0.2, 0.4)..lineTo(0.7, -1.3)..lineTo(1.9, -0.9)..lineTo(2, 0.4)..close(), Paint()..color = const Color(0xFF14111A));
      c
        ..drawRRect(RRect.fromLTRBR(-0.8, 0, 2.3, 2.6, const Radius.circular(0.5)), Paint()..color = mische(_mantel, Colors.black, 0.06))
        ..drawLine(const Offset(-0.8, 0), const Offset(2.3, 0), strich(mische(_mantel, Colors.black, 0.4), 0.28))
        ..restore();
    }
    c.restore();
  }

  late final _mantel = Color(0xFF000000 | int.parse(look.coat.replaceFirst('#', ''), radix: 16));

  /// Ein geschnittenes Stück Papier. Wen es zeigt, sieht man hier noch nicht.
  static void _schwarz(Canvas c, double wie) {
    c
      ..save()
      ..rotate(-0.16)
      ..scale(0.7 + 0.5 * wie)
      ..drawPath(
        Path()
          ..moveTo(-1.6, 0.6)
          ..lineTo(-1.8, -3.4)
          ..cubicTo(-1.4, -5.4, 0.6, -5.8, 1.3, -4.4)
          ..lineTo(1.4, -3.4)
          ..lineTo(2, -2.6)
          ..lineTo(1.4, -2.3)
          ..lineTo(1.3, -1.2)
          ..quadraticBezierTo(0.6, -0.8, 1.6, 0.6)
          ..close(),
        Paint()..color = const Color(0xFF14111A),
      )
      ..drawLine(const Offset(-1.4, -3.2), const Offset(-1.2, 0.2), strich(const Color(0x40FFFFFF), 0.2))
      ..restore();
  }

  static void _schluessel(Canvas c) {
    final p = strich(Haus.messing, 0.55);
    c
      ..drawCircle(const Offset(0.4, 1.2), 1, p)
      ..drawLine(const Offset(0.4, 2.2), const Offset(0.4, 5), p)
      ..drawLine(const Offset(0.4, 4.9), const Offset(1.4, 4.9), p)
      ..drawLine(const Offset(0.4, 4), const Offset(1.2, 4), p);
  }

  static void _taschenlampe(Canvas c, double an) {
    if (an > 0) c.drawPath(Path()..moveTo(3.4, -0.6)..lineTo(20, -7)..lineTo(20, 5)..lineTo(3.4, 0.6)..close(), Paint()..color = Color.fromRGBO(255, 236, 160, 0.22 * an));
    c
      ..drawRRect(RRect.fromLTRBR(-1.6, -0.7, 2.2, 0.7, const Radius.circular(0.4)), Paint()..color = const Color(0xFF3A4650))
      ..drawPath(Path()..moveTo(2.2, -0.7)..lineTo(3.4, -1.3)..lineTo(3.4, 1.3)..lineTo(2.2, 0.7)..close(), Paint()..color = const Color(0xFF9AA6AE))
      ..drawCircle(const Offset(0.4, -0.7), 0.3, Paint()..color = const Color(0xFFD9403C));
  }
}
