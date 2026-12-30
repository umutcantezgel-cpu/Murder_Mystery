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

/// Neunundzwanzig Grad um acht Uhr früh: Eiswürfel für Marlies, eine Kasse, die stimmt, ein sehr hoher Turm, Walter in
/// Badehose und ein Drehkreuz.
class AnkunftFreibad extends Ankunftsbild {
  AnkunftFreibad(super.look);

  static const _eis = 0, _kasse = 1, _turm = 2, _walter = 3, _kreuz = 4;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_freibadstill', 'atmo_wind', 'atmo_altstadt', 'atmo_freibad'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _eis,
      nach: 2.2,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g19_eis, Icons.ac_unit_rounded, mal: 3, pause: 0.9, ab: 0.8, klang: (_) {
        Klang.instanz.spiele('regung_glas', varianten: 2, laut: 0.5);
        Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 560));
      }),
    ),
    Augenblick(
      zeile: _kasse,
      nach: 2.6,
      schnitt: true,
      klang: () => Klang.instanz.spiele('telefon', laut: 0.4),
      tat: Tat.tippen((l) => l.ankunft_g19_kasse, Icons.point_of_sale_rounded, mal: 3, pause: 1.1, ab: 1.2, klang: (_) {
        Klang.instanz.spiele('ding_lade', laut: 0.6);
        Klang.instanz.spiele('eigen_kleingeld', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 260));
        Klang.instanz.spiele('tisch_glocke', varianten: 2, laut: 0.4, nach: const Duration(milliseconds: 800));
      }),
    ),
    Augenblick(
      zeile: _turm,
      nach: 3,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g19_hoch, Icons.keyboard_double_arrow_up_rounded, dauer: 7, ab: 0.8, klang: (z) {
        if (z % 4 == 3) Klang.instanz.spiele('stufe', varianten: 4, laut: 0.35, spuerbar: false);
        if (z == 20) Klang.instanz.spiele('gitter', varianten: 2, laut: 0.6, nach: const Duration(milliseconds: 300));
      }),
    ),
    Augenblick(
      zeile: _walter,
      nach: 2.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g19_gehen, Icons.directions_walk_rounded, dauer: 7, ab: 0.5, klang: (z) => Klang.instanz.spiele(z.isEven ? 'gang_schlappen' : 'schritt_stein', varianten: 4, laut: 0.45, spuerbar: false)),
    ),
    Augenblick(
      zeile: _kreuz,
      nach: 3,
      tat: Tat.tippen((l) => l.ankunft_g19_kreuz, Icons.rotate_right_rounded, mal: 3, pause: 1.1, ab: 1, klang: (n) {
        Klang.instanz.spiele('rasten', varianten: 3, laut: 0.8);
        if (n == 2) Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 700));
        if (n == 3) Klang.instanz.spiele('bunt_jubel', laut: 0.3, nach: const Duration(milliseconds: 900));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _ilse = Mensch('#3F7F93', '#f0c9a8', '#9b9792', kopf: 'bun', kleid: true, breit: 0.94), _barbauch = Mensch('#eac3a6', '#eac3a6', '#9d9a94');
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _papier = Color(0xFFFBF4E2), _rot = Color(0xFFC0503C), _haut = Color(0xFFEAC3A6), _post = Color(0xFFE0B22E);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _eis:
        _schuessel(c, b, a, schmal);
      case _kasse:
        _sieStimmt(c, b, a, schmal);
      case _turm:
        _derZehner(c, b, a, schmal);
      case _walter:
        _inBadehose(c, b, a, schmal);
      default:
        _amZaun(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  List<String> _zitate(int zeile) => [for (final m in RegExp('[„“](.+?)[“”]').allMatches(saetze[zeile])) m.group(1)!.replaceFirst(RegExp(r'[,.]$'), '')];

  /// Die Luft über heißem Stein flimmert.
  static void _flimmern(Canvas c, Buehne b, double y, double t) {
    for (var i = 0; i < 5; i++) {
      final p = Path()..moveTo(-4, y - i * 2.2);
      for (var x = -4.0; x < b.breit + 6; x += 3) {
        p.lineTo(x, y - i * 2.2 + 0.5 * math.sin(x * 0.5 + t * 4 + i * 2));
      }
      c.drawPath(p, strich(Colors.white.withValues(alpha: 0.13 - 0.02 * i), 0.7));
    }
  }

  // ------------------------------------------------------------------ Die Füße in der Schüssel

  void _schuessel(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.1 : 1.3, () {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal;
    Haus.buero(c, b, m);
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0x2EFFC060));
    Haus.fenster(c, Rect.fromLTWH(m - (schmal ? 25 : 37), -41, 17, 23), (c, r) {
      verlauf(c, r, Jahr.hitze);
      Jahr.sonne(c, r.center + const Offset(1, -2), 3.4);
    });
    // Neunundzwanzig Grad, um acht.
    final th = Offset(m + (schmal ? 3 : 0), -33);
    c
      ..drawRRect(RRect.fromLTRBR(th.dx - 3.4, th.dy - 9, th.dx + 3.4, th.dy + 9, const Radius.circular(1.4)), Paint()..color = _papier)
      ..drawLine(th + const Offset(0, -7), th + const Offset(0, 5), strich(const Color(0xFFD9CFBA), 1.4))
      ..drawLine(th + Offset(0, -3.4 + 0.2 * math.sin(t)), th + const Offset(0, 5), strich(_rot, 1.1))
      ..drawCircle(th + const Offset(0, 6), 1.5, Paint()..color = _rot);
    schreibe(c, '29°', th + const Offset(0, 11.4), gross: 3.4, farbe: _papier, stil: _titel);
    // Der Ventilator gibt sein Bestes.
    final v = Offset(m + (schmal ? 19 : 27), -20);
    Haus.tisch(c, m + 9, m + (schmal ? 30 : 38));
    c
      ..drawLine(v + const Offset(0, 1), v + const Offset(0, 9), strich(const Color(0xFF3A3640), 0.9))
      ..drawOval(Rect.fromCenter(center: v + const Offset(0, 9), width: 7, height: 1.6), Paint()..color = const Color(0xFF3A3640))
      ..drawCircle(v, 6, strich(const Color(0xFF6A7482), 0.6))
      ..save()
      ..translate(v.dx, v.dy)
      ..rotate(t * 14);
    for (var i = 0; i < 3; i++) {
      c
        ..rotate(math.pi * 2 / 3)
        ..drawOval(const Rect.fromLTRB(0.4, -1.4, 5.2, 1.4), Paint()..color = const Color(0xCCBFD6DE));
    }
    c.restore();
    c.drawCircle(v, 1.1, Paint()..color = const Color(0xFF3A3640));
    // Daneben das Telefon und das Gummibärchen. Es war einmal eins.
    final tel = Offset(m + 13.6, -11.2), weich = (0.12 * t + 0.16 * n).clamp(0.0, 0.92), bz = Offset(m + 18.6, -11.2);
    c
      ..drawPath(Path()..moveTo(tel.dx - 3.2, tel.dy)..lineTo(tel.dx - 2, tel.dy - 2.6)..lineTo(tel.dx + 2, tel.dy - 2.6)..lineTo(tel.dx + 3.2, tel.dy)..close(), Paint()..color = const Color(0xFF17131A))
      ..drawArc(Rect.fromCenter(center: tel + const Offset(0, -2), width: 7.4, height: 4), math.pi * 1.1, math.pi * 0.8, false, strich(const Color(0xFF17131A), 1.1))
      ..drawOval(Rect.fromCenter(center: bz, width: 1.8 + 5 * weich, height: 0.9), Paint()..color = const Color(0xFFD8343C))
      ..save()
      ..translate(bz.dx, bz.dy)
      ..scale(1 + 0.4 * weich, 1 - 0.78 * weich);
    final baer = Paint()..color = const Color(0xFFD8343C);
    c
      ..drawOval(const Rect.fromLTRB(-1.3, -3, 1.3, 0.2), baer)
      ..drawCircle(const Offset(0, -3.7), 1.15, baer)
      ..drawCircle(const Offset(-0.9, -4.6), 0.45, baer)
      ..drawCircle(const Offset(0.9, -4.6), 0.45, baer)
      ..drawOval(const Rect.fromLTRB(-0.6, -2.6, -0.1, -1.2), Paint()..color = const Color(0x80FFFFFF))
      ..restore();
    // Marlies, und ihre Füße, denen es am besten geht.
    final mx = m - 1.5, sch = Offset(mx + 6, 2.4), platsch = n > 0 ? stoss(a.seit - 0.56, 0.5) : 0.0;
    Haus.stuhl(c, mx - 0.6);
    c.drawOval(Rect.fromCenter(center: sch + const Offset(0, -3.8), width: 14, height: 3), Paint()..color = const Color(0xFF8FC4DC));
    Leute.marlies.sitze(c, Offset(mx, 0.6), zeit: t, nickt: -0.14 * platsch + 0.05, beugt: -0.04, augenZu: platsch < 0.1 && t % 5 > 3, hand: Offset(3.8 + 0.9 * math.sin(t * 9), -21), inDerHand: (c) => c.drawPath(Path()..moveTo(0, 0)..lineTo(-2.4, -5)..quadraticBezierTo(1, -7.4, 4, -4.4)..close(), Paint()..color = const Color(0xFFD9A0B4)));
    c
      ..drawPath(Path()..moveTo(sch.dx - 7.4, sch.dy - 4)..quadraticBezierTo(sch.dx - 6, sch.dy + 1.4, sch.dx, sch.dy + 1.4)..quadraticBezierTo(sch.dx + 6, sch.dy + 1.4, sch.dx + 7.4, sch.dy - 4)..close(), Paint()..color = _papier)
      ..drawLine(sch + const Offset(-7.2, -3.8), sch + const Offset(7.2, -3.8), strich(const Color(0xFF4C7A9A), 0.7));
    for (var i = 0; i < n; i++) {
      if (i == n - 1 && a.seit < 0.56) continue;
      c
        ..save()
        ..translate(sch.dx - 4 + i * 4 + 0.4 * math.sin(t * 2 + i), sch.dy - 4.6 + 0.3 * math.sin(t * 3 + i))
        ..rotate(0.4 * i)
        ..drawRRect(RRect.fromLTRBR(-1.1, -1.1, 1.1, 1.1, const Radius.circular(0.4)), Paint()..color = const Color(0xCCEAF6FF))
        ..restore();
    }
    if (platsch > 0) {
      for (var i = 0; i < 9; i++) {
        final w = -math.pi * (0.15 + 0.7 * i / 8), z = a.seit - 0.56;
        c.drawCircle(sch + Offset(math.cos(w) * 16 * z, -4 + math.sin(w) * 26 * z + 50 * z * z), 0.5, Paint()..color = const Color(0xFF8FC4DC));
      }
    }
    // Du wirfst. Das Eis nimmt einen schönen Bogen.
    final dx = m - (schmal ? 17 : 24), wirft = n > 0 ? stoss(a.seit, 0.5) : 0.0;
    if (n > 0 && a.seit < 0.56) {
      final v = a.seit / 0.56, o = Offset.lerp(Offset(dx + 7, -20), sch + const Offset(-1, -4), v)! + Offset(0, -16 * math.sin(v * math.pi));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(a.seit * 12)
        ..drawRRect(RRect.fromLTRBR(-1.2, -1.2, 1.2, 1.2, const Radius.circular(0.4)), Paint()..color = const Color(0xFFDCF0FA))
        ..restore();
    }
    c
      ..save()
      ..translate(dx, 3.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.04, hand: Offset.lerp(const Offset(4, -14), const Offset(7, -21), wirft)!, andere: const Offset(5.6, -13), inDerAnderen: (c) {
      c
        ..drawPath(Path()..moveTo(-2.4, -2.4)..lineTo(3.4, -2.4)..lineTo(2.8, 2.6)..lineTo(-1.8, 2.6)..close(), Paint()..color = const Color(0xFFB4BEC8))
        ..drawRect(const Rect.fromLTRB(-1.4, -3.8, 0.6, -2.2), Paint()..color = const Color(0xFFDCF0FA))
        ..drawRect(const Rect.fromLTRB(0.6, -3.4, 2.4, -2.2), Paint()..color = const Color(0xFFEAF6FF));
    });
    c.restore();
  });

  // ------------------------------------------------------------------ Und seit Mittwoch stimmt sie

  void _sieStimmt(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, k = m - (schmal ? 0 : 14), z = _zitate(_kasse);
    Jahr.himmel(c, b, Jahr.hitze);
    Jahr.baum(c, Offset(k - 38, 1), 46, laub: const Color(0xFF5F9A46), t: t);
    if (!schmal) Jahr.baum(c, Offset(k + 44, 1), 38, laub: const Color(0xFF6CA652), t: t, saat: 3);
    c.drawRect(Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), Paint()..color = const Color(0xFFCDBB94));
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFFD9C8A0), Color(0xFF7A6A50), Color(0xFF17131A)], const [0, 0.42, 1]);
    // Das Kassenhäuschen mit der Klappe, und darin Ilse und die Kasse.
    c
      ..drawRect(Rect.fromLTRB(k - 23, -38, k + 23, 1.6), Paint()..color = const Color(0xFF7FB4C4))
      ..drawRect(Rect.fromLTRB(k - 19, -32, k + 19, -12), Paint()..color = const Color(0xFF3E5A68));
    schein(c, Offset(k, -30), 22, const Color(0xFFFFF0C8), 0.5);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(k - 19, -32, k + 19, -12));
    final zeigt = n > 0 ? stoss(a.seit, 0.9) : 0.0;
    _ilse.male(c, Offset(k - 8, -2.4), zeit: t, nickt: n > 0 ? 0.12 * math.sin(a.seit * 9) * math.max(0, 1 - a.seit * 0.7) : 0.02, hand: Offset.lerp(const Offset(6, -13), const Offset(9.4, -15.4), zeigt)!, andere: const Offset(1.2, -23.6), inDerAnderen: _hoerer);
    c.restore();
    final lade = n > 0 ? sanft(a.seit, 0, 0.16) * (1 - sanft(a.seit, 0.62, 0.8)) : 0.0, kx = k + 9;
    c
      ..drawRect(Rect.fromLTRB(kx - 6 - 1.4 * lade, -15.4, kx + 6 - 1.4 * lade, -12.4), Paint()..color = const Color(0xFF6A5A4A))
      ..drawRRect(RRect.fromLTRBR(kx - 6, -21.4, kx + 6, -15, const Radius.circular(1)), Paint()..color = const Color(0xFFB2333C))
      ..drawPath(Path()..moveTo(kx - 4.6, -21)..lineTo(kx - 3, -26.6)..lineTo(kx + 4.4, -26.6)..lineTo(kx + 5.4, -21)..close(), Paint()..color = const Color(0xFF8E2A32))
      ..drawRRect(RRect.fromLTRBR(kx - 2.4, -25.8, kx + 4, -22.6, const Radius.circular(0.4)), Paint()..color = const Color(0xFF17131A));
    if (n > 0 && a.seit > 0.75) {
      c.drawPath(Path()..moveTo(kx - 0.6, -24.2)..lineTo(kx + 0.5, -23.2)..lineTo(kx + 2.4, -25.2), strich(const Color(0xFF8FE08A), 0.7));
    } else if (n > 0) {
      schreibe(c, '${(a.seit * 977).floor() % 90 + 10}', Offset(kx + 0.8, -24.2), gross: 2.4, farbe: const Color(0xFFFFD98A), stil: _titel);
    }
    if (lade > 0.2) {
      for (var i = 0; i < 6; i++) {
        final v = (a.seit * 2.4 + wuerfel(i)) % 1;
        c.drawCircle(Offset(kx - 5 + 10 * wuerfel(i + 4), -15 - 9 * math.sin(v * math.pi)), 0.8, Paint()..color = const Color(0xFFE8C040));
      }
    }
    c
      ..drawRect(Rect.fromLTRB(k - 21, -12.4, k + 21, -10.4), Paint()..color = _papier)
      ..drawRect(Rect.fromLTRB(k - 25, -40, k + 25, -38), Paint()..color = const Color(0xFF4E8494));
    // Die Markise.
    for (var i = 0; i < 10; i++) {
      final x = k - 25 + i * 5.0;
      c.drawPath(Path()..moveTo(x + 1.5, -40)..lineTo(x + 5.6, -40)..lineTo(x + 5, -33.4)..quadraticBezierTo(x + 2.5, -31.4, x, -33.4)..close(), Paint()..color = i.isEven ? _papier : _rot);
    }
    c.drawRRect(RRect.fromLTRBR(k - 12, -48, k + 12, -40.4, const Radius.circular(1)), Paint()..color = const Color(0xFF2D6FA8));
    schreibe(c, l.ankunft_g19_schildkasse, Offset(k, -44.2), gross: 4.6, farbe: _papier, stil: _titel, breite: 22);
    // Die Tafel mit den Abenden. Drei Haken, das gab es noch nie.
    final ta = Rect.fromLTWH(k - 18, -8.6, 36, 8);
    c
      ..drawRect(ta, Paint()..color = const Color(0xFF2B3A3A))
      ..drawRect(ta, strich(const Color(0xFF9A6540), 0.8));
    for (var i = 0; i < 6; i++) {
      final o = Offset(ta.left + 3.6 + i * 5.8, ta.center.dy);
      if (i < 3) {
        c
          ..drawLine(o + const Offset(-1.4, -1.4), o + const Offset(1.4, 1.4), strich(const Color(0xFFE08A7A), 0.6))
          ..drawLine(o + const Offset(1.4, -1.4), o + const Offset(-1.4, 1.4), strich(const Color(0xFFE08A7A), 0.6));
      } else if (n > i - 3 && (n > i - 2 || a.seit > 0.8)) {
        c.drawPath(Path()..moveTo(o.dx - 1.7, o.dy)..lineTo(o.dx - 0.4, o.dy + 1.5)..lineTo(o.dx + 2, o.dy - 1.8), strich(const Color(0xFF9CE09A), 0.7));
      }
    }
    // Du hörst mit, bei Marlies am Hörer.
    final o = schmal ? Offset(b.breit - 13, -b.hoch * 0.86 + 6) : Offset(m + 37, -30.0), r = schmal ? 11.0 : 15.0;
    c
      ..drawCircle(o, r + 1, Paint()..color = _papier)
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)));
    c.drawRect(Rect.fromCircle(center: o, radius: r), Paint()..color = const Color(0xFF7A6A7C));
    c
      ..translate(o.dx + 1, o.dy + (schmal ? 20 : 24))
      ..scale(schmal ? 1.05 : 1.3);
    Leute.marlies.male(c, Offset.zero, zeit: t, links: true, nickt: 0.05 + 0.06 * stoss((t + 1) % 4, 0.7), hand: const Offset(1.4, -23.4), inDerHand: _hoerer);
    c.restore();
    if (z.length < 3) return;
    blase(c, Offset(k - 4, -26), z[0], sanft(t - _anfang(a), 0.8, 1.1) * (n == 0 ? 1 : 1 - sanft(a.seit, 0, 0.2)), gross: schmal ? 3 : 3.2, links: false);
    if (n == 1 || n == 2 && a.seit < 0.3) blase(c, o + Offset(-r * 0.5, -r * 0.1), z[1], n == 1 ? sanft(a.seit, 0.5, 0.8) : 1 - sanft(a.seit, 0, 0.3), gross: 3, links: true);
    if (n >= 2) blase(c, Offset(k - 4, -26), z[2], sanft(n == 2 ? a.seit : 9, 0.6, 0.9), gross: 3.6);
  }

  double _anfang(Ankunftsstand a) => a.zeit - a.her(_kasse);

  static void _hoerer(Canvas c) => c
    ..drawLine(const Offset(-0.9, -0.2), const Offset(0.7, 2.9), strich(const Color(0xFF17131A), 0.8))
    ..drawCircle(const Offset(-0.8, -0.2), 0.85, Paint()..color = const Color(0xFF17131A))
    ..drawCircle(const Offset(1, 3), 0.8, Paint()..color = const Color(0xFF17131A));

  // ------------------------------------------------------------------ Seit zwei Wochen gesperrt

  void _derZehner(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = Curves.easeInOut.transform(a.weit), f = a.fertigHer(_turm), m = b.breit * 0.5, oben = 150 - b.hoch * 0.42, y = oben * u;
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, b.tief), [mische(Jahr.hitze[1], Jahr.hitze[0], u), mische(Jahr.hitze[2], Jahr.hitze[1], u)]);
    Jahr.sonne(c, Offset(m - (schmal ? 14 : 34), -b.hoch * 0.7 + 14 * (1 - u)), 5);
    for (var i = 0; i < 5; i++) {
      Jahr.wolke(c, Offset((i * 37 + 12 + t * 0.7) % (b.breit + 30) - 14, -30.0 - i * 27 + y * 0.8), 1 + 0.3 * (i % 3));
    }
    c
      ..save()
      ..translate(0, y);
    // Unten: Wiese, Schirme, Becken.
    Jahr.zeile(c, b, 20, hoch: 20, saat: 9, fern: 0.6);
    c.drawPath(huegel(-4, b.breit + 6, 7, 3, 21, 2), Paint()..color = const Color(0xFF7FA653));
    for (var i = 0; i < 5; i++) {
      _schirm(c, Offset(6 + i * b.breit / 4.6, 0.6), i, t);
    }
    c
      ..drawRect(Rect.fromLTRB(-60, 0, b.breit + 60, 4), Paint()..color = const Color(0xFFE6DCC2))
      ..drawRect(Rect.fromLTRB(-60, 4, b.breit + 60, b.tief + 200), Paint()..color = const Color(0xFF3FA6C4));
    Jahr.wasser(c, b, 4, t, oben: const Color(0xFF7FD0DE), unten: const Color(0xFF2F8CB0));
    // Der Turm: Beton, Leiter, Bretter.
    final x = m + (schmal ? 9 : 20);
    c
      ..drawRect(Rect.fromLTRB(x, -152, x + 9, 4), Paint()..color = const Color(0xFFD9D2C4))
      ..drawRect(Rect.fromLTRB(x + 6, -152, x + 9, 4), Paint()..color = const Color(0xFFB9B0A2));
    for (var s = 0; s < 44; s++) {
      c.drawLine(Offset(x + 12, -s * 3.6), Offset(x + 15.4, -s * 3.6), strich(const Color(0xFF7C8894), 0.5));
    }
    c
      ..drawLine(Offset(x + 12, 2), Offset(x + 12, -160), strich(const Color(0xFF7C8894), 0.7))
      ..drawLine(Offset(x + 15.4, 2), Offset(x + 15.4, -160), strich(const Color(0xFF7C8894), 0.7));
    for (final (hoch, name, lang) in const [(15.0, '1', 14.0), (45.0, '3', 17.0), (75.0, '5', 19.0), (150.0, '10', 24.0)]) {
      final r = Rect.fromLTRB(x - lang, -hoch - 1.6, x + 12, -hoch);
      c
        ..drawRect(r, Paint()..color = const Color(0xFFEDE6D6))
        ..drawRect(Rect.fromLTRB(r.left, r.bottom, r.right, r.bottom + 0.8), Paint()..color = const Color(0xFF9A9284))
        ..drawRect(Rect.fromLTRB(r.left, r.top, r.left + 3, r.bottom), Paint()..color = _rot);
      for (final h in const [4.0, 8.0]) {
        c.drawLine(Offset(x - lang * 0.4, r.top - h), Offset(x + 12, r.top - h), strich(const Color(0xFF4C7A9A), 0.6));
      }
      for (final dx in [-lang * 0.4, 0.0, 6.0, 12.0]) {
        c.drawLine(Offset(x + dx, r.top), Offset(x + dx, r.top - 8), strich(const Color(0xFF4C7A9A), 0.6));
      }
      c.drawRRect(RRect.fromLTRBR(x + 1, r.bottom + 2, x + 8, r.bottom + 9, const Radius.circular(1)), Paint()..color = const Color(0xFF2D6FA8));
      schreibe(c, name, Offset(x + 4.5, r.bottom + 5.6), gross: 5.4, farbe: _papier, stil: _titel);
    }
    // Oben hängt Band, und ein Schild. Mehr steht nicht darauf.
    final band = Path()..moveTo(x - 9.6, -157)..quadraticBezierTo(x + 1, -153 + 0.8 * math.sin(t * 3), x + 12, -157);
    c
      ..drawPath(band, strich(_papier, 1.5))
      ..drawPath(Path()..addPath(band, Offset.zero), strich(_rot, 1.5)..strokeCap = StrokeCap.butt);
    for (var i = 0; i < 5; i++) {
      final v = (i + 0.5) / 5, p = Offset(x - 9.6 + 21.6 * v, -157 + (4 + 0.8 * math.sin(t * 3)) * 2 * v * (1 - v));
      c.drawLine(p + const Offset(-1.1, 0), p + const Offset(1.1, 0), strich(_papier, 1.5)..strokeCap = StrokeCap.butt);
    }
    final w = 0.05 * math.sin(t * 1.7) + 0.12 * stoss(f - 0.3, 0.5);
    c
      ..save()
      ..translate(x + 1, -155.4)
      ..rotate(w)
      ..drawLine(Offset.zero, const Offset(-4, 3), strich(const Color(0xFF3A3640), 0.3))
      ..drawLine(Offset.zero, const Offset(4, 3), strich(const Color(0xFF3A3640), 0.3))
      ..drawRect(const Rect.fromLTRB(-9.6, 3, 9.6, 10), Paint()..color = _papier)
      ..drawRect(const Rect.fromLTRB(-9, 3.6, 9, 9.4), strich(_rot, 0.5));
    schreibe(c, l.ankunft_g19_gesperrt, const Offset(0, 6.6), gross: 4, farbe: _rot, stil: _titel, breite: 18);
    c.restore();
    // Wimpel von ganz oben bis ganz unten, weil heute Jubiläum ist.
    final wimpel = [const Color(0xFFE0B22E), _rot, const Color(0xFF3F7A56), _papier, const Color(0xFF5A6EA8)];
    c.drawLine(Offset(x - 24, -151), Offset(x - 84, 2), strich(_papier, 0.3));
    for (var i = 1; i < 34; i++) {
      final p = Offset.lerp(Offset(x - 24, -151), Offset(x - 84, 2), i / 34)!;
      c.drawPath(Path()..moveTo(p.dx, p.dy)..lineTo(p.dx - 2, p.dy + 4)..lineTo(p.dx + 1.4 + 0.6 * math.sin(t * 5 + i), p.dy + 5.4)..close(), Paint()..color = wimpel[i % 5]);
    }
    c
      ..drawLine(Offset(x + 2, -151), Offset(x + 2, -176), strich(const Color(0xFF7C8894), 0.7))
      ..drawPath(Path()..moveTo(x + 2, -176)..quadraticBezierTo(x - 6, -178 + math.sin(t * 4), x - 13, -174 + math.sin(t * 4 + 1))..lineTo(x - 13, -165.6 + math.sin(t * 4 + 1))..quadraticBezierTo(x - 6, -169 + math.sin(t * 4), x + 2, -166.4)..close(), Paint()..color = const Color(0xFFE0B22E));
    schreibe(c, '75', Offset(x - 6, -171.4 + math.sin(t * 4)), gross: 5, farbe: const Color(0xFF3A2A14), stil: _titel);
    // Du, ganz unten, mit dem Kopf im Nacken.
    c
      ..save()
      ..translate(m - (schmal ? 13 : 24), 2.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.5 * sanft(u, 0, 0.12) - 0.1, beugt: -0.1 * sanft(u, 0, 0.12));
    c
      ..restore()
      ..restore();
    // Schwalben, dort oben.
    for (var i = 0; i < 4; i++) {
      final z = t * (0.7 + 0.12 * i) + i * 1.7, o = Offset(m - 10 + 26 * math.cos(z), -b.hoch * 0.62 + 7 * math.sin(z * 1.4 + i)), s = 1.4 * math.sin(t * 9 + i);
      c.drawPath(Path()..moveTo(o.dx - 2.6, o.dy - s)..quadraticBezierTo(o.dx - 1, o.dy - 0.8, o.dx, o.dy)..quadraticBezierTo(o.dx + 1, o.dy - 0.8, o.dx + 2.6, o.dy - s), strich(const Color(0xFF2B3050).withValues(alpha: sanft(u, 0.5, 0.9)), 0.6));
    }
  }

  static void _schirm(Canvas c, Offset o, int i, double t) {
    final f = const [_rot, Color(0xFFE0B22E), Color(0xFF2D8FA8), Color(0xFF3F7A56), Color(0xFFD46A8C)][i % 5];
    c
      ..drawLine(o, o + const Offset(0, -13), strich(_papier, 0.7))
      ..drawPath(Path()..moveTo(o.dx - 8, o.dy - 10.6)..quadraticBezierTo(o.dx - 5, o.dy - 17, o.dx, o.dy - 17)..quadraticBezierTo(o.dx + 5, o.dy - 17, o.dx + 8, o.dy - 10.6)..close(), Paint()..color = f)
      ..drawPath(Path()..moveTo(o.dx - 2.8, o.dy - 10.6)..quadraticBezierTo(o.dx - 2, o.dy - 16, o.dx, o.dy - 17)..quadraticBezierTo(o.dx + 2, o.dy - 16, o.dx + 2.8, o.dy - 10.6)..close(), Paint()..color = _papier)
      ..drawRRect(RRect.fromLTRBR(o.dx - 7, o.dy - 1, o.dx + 6, o.dy + 0.4, const Radius.circular(0.5)), Paint()..color = mische(f, Colors.white, 0.4));
  }

  // ------------------------------------------------------------------ Badehose, Dienstmütze, Posttasche

  /// Walter, wie er im Hochsommer zustellt. Oben die Figur, unten zwei Beine, die lange keine Sonne gesehen haben.
  static void _walterImSommer(Canvas c, Offset o, double t, {double weg = 0, double tempo = 0, double nickt = 0, Offset? hand, bool tasche = true}) {
    final ph = (weg / 13) % 1, wippt = -0.4 * tempo * math.sin(ph * 4 * math.pi).abs();
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawOval(Rect.fromCenter(center: const Offset(1.2, 0.5), width: 14, height: 1.5), Paint()..color = const Color(0x59000000));
    for (final (i, q) in [(ph + 0.5) % 1, ph].indexed) {
      final steht = q < 0.62, v = steht ? q / 0.62 : (q - 0.62) / 0.38, fuss = Offset(steht ? 4.6 * tempo * (1 - 2 * v) : 4.6 * tempo * (2 * v - 1), steht ? 0 : -2.4 * tempo * math.sin(v * math.pi)), f = i == 0 ? mische(_haut, Colors.black, 0.16) : _haut;
      bein(c, Offset(i == 0 ? -0.5 : 0.5, -9.6 + wippt), fuss + const Offset(0, -0.9), 4.7, strich(f, 1.9));
      c
        ..drawRRect(RRect.fromLTRBR(fuss.dx - 1.6, fuss.dy - 0.4, fuss.dx + 3, fuss.dy + 0.6, const Radius.circular(0.4)), Paint()..color = const Color(0xFF7A5C3E))
        ..drawLine(fuss + const Offset(0.6, -0.4), fuss + const Offset(1.8, -1.4), strich(const Color(0xFF7A5C3E), 0.5));
    }
    c
      ..save()
      ..clipRect(const Rect.fromLTRB(-30, -40, 30, -12.4));
    _barbauch.male(c, Offset.zero, zeit: t, weg: weg, tempo: tempo, nickt: nickt, hand: hand, hutDafuer: (c) => schirmmuetze(c, const Color(0xFF33466E), bahn: true));
    c.restore();
    // Die Badehose: Wolle, geringelt, mit Bündchen.
    final hose = Path()
      ..moveTo(-3.6, -15 + wippt)
      ..lineTo(3, -15 + wippt)
      ..lineTo(3.6 + 1.6 * tempo, -8 + wippt)
      ..lineTo(0.4, -7.8 + wippt)
      ..lineTo(-3.9 - 1.4 * tempo, -8 + wippt)
      ..close();
    c
      ..save()
      ..clipPath(hose)
      ..drawRect(const Rect.fromLTRB(-8, -18, 8, -4), Paint()..color = _papier);
    for (var i = 0; i < 5; i++) {
      c.drawRect(Rect.fromLTWH(-8, -15 + i * 2.6 + wippt, 16, 1.3), Paint()..color = const Color(0xFF2D6FA8));
    }
    c.restore();
    if (tasche) _posttasche(c, Offset(-4.4, -12 + wippt), t, tempo);
    c.restore();
  }

  static void _posttasche(Canvas c, Offset o, double t, double tempo) {
    final p = 0.08 * math.sin(t * 7) * tempo;
    c
      ..drawLine(const Offset(1.4, -20.4), o + const Offset(0, -2.4), strich(const Color(0xFF7A5430), 0.7))
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(p)
      // Das halbe Blatt sieht heraus. Es wäre gern woanders.
      ..drawPath(Path()..moveTo(-1.6, -1.6)..lineTo(-2, -5.6 - 0.4 * math.sin(t * 5))..lineTo(-0.9, -5)..lineTo(-0.2, -6)..lineTo(0.7, -5.1)..lineTo(1.4, -5.8 + 0.4 * math.sin(t * 5))..lineTo(1.6, -1.6)..close(), Paint()..color = _papier)
      ..drawRRect(RRect.fromLTRBR(-4.4, -2.4, 3.8, 4.4, const Radius.circular(1)), Paint()..color = _post)
      ..drawPath(Path()..moveTo(-4.6, -2.4)..lineTo(4, -2.4)..lineTo(3.4, 1.2)..lineTo(-4, 1.2)..close(), Paint()..color = mische(_post, Colors.black, 0.14))
      ..drawRect(const Rect.fromLTRB(-1, 0.6, 0.4, 2), Paint()..color = const Color(0xFF7A5430))
      ..restore();
  }

  void _inBadehose(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, weit = schmal ? 78.0 : 96.0, weg = weit * u, f = a.fertigHer(_walter);
    Jahr.himmel(c, b, Jahr.hitze);
    Jahr.sonne(c, Offset(b.breit * 0.76, -b.hoch * 0.84), 6);
    Jahr.zeile(c, b, 20 + weg * 0.4, hoch: 44, saat: 21, fern: 0.5);
    Jahr.zeile(c, b, weg, hoch: 34, saat: 22, nah: true);
    Jahr.pflaster(c, b, weg, farbe: const Color(0xFFC9B493));
    _flimmern(c, b, 1, t);
    c
      ..save()
      ..translate(-weg, 0);
    // Alles, was kann, liegt im Schatten.
    for (final (x, was) in const [(16.0, 0), (58.0, 1), (92.0, 2), (128.0, 0), (166.0, 1)]) {
      if (x - weg < -20 || x - weg > b.breit + 20) continue;
      switch (was) {
        case 0:
          // Ein Hund. Mehr als hecheln ist heute nicht drin.
          c
            ..drawPath(Path()..moveTo(x - 10, -14)..lineTo(x + 12, -14)..lineTo(x + 15, -8.6)..lineTo(x - 13, -8.6)..close(), Paint()..color = const Color(0xFF3F7A56))
            ..drawOval(Rect.fromLTRB(x - 9, 0.4, x + 10, 2.8), Paint()..color = const Color(0x40000000))
            ..drawOval(Rect.fromLTRB(x - 6, -3.6 + 0.2 * math.sin(t * 8), x + 5, 1.6), Paint()..color = const Color(0xFF9A6540))
            ..drawOval(Rect.fromLTRB(x + 3, -4, x + 8.4, -0.4), Paint()..color = const Color(0xFF9A6540))
            ..drawPath(Path()..moveTo(x + 4, -3.8)..lineTo(x + 3, -0.6)..lineTo(x + 5, -1.4)..close(), Paint()..color = const Color(0xFF6A4228))
            ..drawCircle(Offset(x + 8.4, -2.6), 0.5, Paint()..color = const Color(0xFF221C1C))
            ..drawOval(Rect.fromLTRB(x + 6.8, -1, x + 8.2, 0.8 + 0.5 * math.sin(t * 9)), Paint()..color = const Color(0xFFE08A94))
            ..drawLine(Offset(x + 5.8, -2.8), Offset(x + 6.6, -2.8), strich(const Color(0xFF221C1C), 0.3));
        case 1:
          // Ein Eis, das es nicht geschafft hat.
          c
            ..drawOval(Rect.fromCenter(center: Offset(x, 2.4), width: 11 + math.sin(t * 0.5), height: 2.2), Paint()..color = const Color(0xFFF2A8B8))
            ..drawPath(Path()..moveTo(x - 1.8, 2)..lineTo(x + 5.4, -1.6)..lineTo(x + 0.6, 2.8)..close(), Paint()..color = const Color(0xFFD9A45A))
            ..drawCircle(Offset(x - 1.4, 1.4), 1.6, Paint()..color = const Color(0xFFF2A8B8));
        default:
          // Eine Sonnenblume, die sich weggedreht hat.
          c
            ..drawPath(Path()..moveTo(x - 3.4, 1)..lineTo(x - 2.6, -5)..lineTo(x + 2.6, -5)..lineTo(x + 3.4, 1)..close(), Paint()..color = const Color(0xFFB2644A))
            ..drawPath(Path()..moveTo(x, -5)..quadraticBezierTo(x - 0.6, -18, x + 4, -18)..quadraticBezierTo(x + 6.6, -17, x + 6.4, -13.6), strich(const Color(0xFF4E7A34), 0.9))
            ..drawCircle(Offset(x + 6.4, -12.6), 3, Paint()..color = const Color(0xFFF2C230))
            ..drawCircle(Offset(x + 6.4, -12), 1.5, Paint()..color = const Color(0xFF6A4228));
      }
    }
    c.restore();
    final dx = b.breit * (schmal ? 0.24 : 0.34);
    c
      ..save()
      ..translate(dx, 3.6);
    _du.male(c, weg: weg, tempo: a.tempo * 0.7, licht: 1, zeit: t, beugt: 0.06, nickt: 0.06, hand: Offset(3.4 + 0.7 * math.sin(t * 11), -20.6), inDerHand: (c) => c.drawRect(const Rect.fromLTRB(-0.4, -3, 3.4, 1), Paint()..color = _papier));
    c.restore();
    _walterImSommer(c, Offset(dx + (schmal ? 17 : 21), 2.8), t, weg: weg, tempo: a.tempo * 0.8, nickt: f > 0.2 ? -0.06 : 0, hand: f > 0.2 ? Offset(3.4, -22 - 0.8 * stoss(f - 0.4, 0.5)) : null);
    // Schweiß, bei dir. Walter hat keinen, er hat eine Badehose.
    for (var i = 0; i < 2; i++) {
      final v = (t * 0.8 + i / 2) % 1;
      c.drawCircle(Offset(dx - 2.6 - 3 * v, -23 + 9 * v * v), 0.5, Paint()..color = const Color(0xFF9CD0EA).withValues(alpha: 1 - v));
    }
  }

  // ------------------------------------------------------------------ Drinnen riecht es nach Ferien

  void _amZaun(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.02 : 1.2, () {
    final t = a.zeit, n = a.mal, m = b.breit * 0.5 + (schmal ? 0 : 2), f = a.fertigHer(_kreuz), je = schmal ? 0.8 : 1.0;
    Jahr.himmel(c, b, Jahr.hitze);
    Jahr.wolke(c, Offset(m - 30 + t * 0.4, -44), 1.1);
    c.drawPath(huegel(-30, b.breit + 40, 12, 4, 26, 1), Paint()..color = const Color(0xFF7FA653));
    for (var i = 0; i < 6; i++) {
      Jahr.baum(c, Offset(m - 50 + i * 21, -5), 20 + 5.0 * (i % 3), laub: const Color(0xFF5F9A46), t: t, saat: i);
    }
    // Das Becken hinter dem Zaun, mit Köpfen und Bällen.
    c
      ..drawRect(Rect.fromLTRB(-60, -9, b.breit + 60, 2), Paint()..color = const Color(0xFF55BCD2))
      ..drawRect(Rect.fromLTRB(-60, -9.6, b.breit + 60, -8.4), Paint()..color = const Color(0xFFE6DCC2));
    for (var i = 0; i < 7; i++) {
      final x = m - 46 + i * 15 + 2 * math.sin(t * 0.6 + i), y = -4.6 + 0.5 * math.sin(t * 2 + i);
      c
        ..drawOval(Rect.fromCenter(center: Offset(x, y + 1.6), width: 6, height: 1.2), Paint()..color = const Color(0x99FFFFFF))
        ..drawCircle(Offset(x, y), 1.7, Paint()..color = const [Color(0xFFEFC9A6), Color(0xFFC98D66), Color(0xFFA8683F)][i % 3])
        ..drawArc(Rect.fromCircle(center: Offset(x, y - 0.2), radius: 1.7), math.pi, math.pi, true, Paint()..color = const [_rot, Color(0xFFE0B22E), Color(0xFF2D6FA8), Color(0xFF3F7A56)][i % 4]);
    }
    final ball = Offset(m + 12 + 14 * math.sin(t * 0.7), -14 - 9 * math.sin(t * 2.1).abs());
    c
      ..drawCircle(ball, 2, Paint()..color = _papier)
      ..drawArc(Rect.fromCircle(center: ball, radius: 2), t * 3, 1.6, true, Paint()..color = _rot);
    // Heißer Boden davor.
    verlauf(c, Rect.fromLTRB(-60, 1, b.breit + 60, b.tief + 1), const [Color(0xFF8A8288), Color(0xFF4A444C), Color(0xFF17131A)], const [0, 0.42, 1]);
    // Der Zaun.
    final zaun = Path();
    for (var i = -10; i < b.breit / 4 + 30; i++) {
      final x = i * 4.0;
      zaun
        ..moveTo(x, -18)
        ..lineTo(x + 19, 1)
        ..moveTo(x + 19, -18)
        ..lineTo(x, 1);
    }
    c
      ..save()
      ..clipPath(Path()..addRect(Rect.fromLTRB(-20, -18, m - 13, 1))..addRect(Rect.fromLTRB(m + 13, -18, b.breit + 20, 1)))
      ..drawPath(zaun, strich(const Color(0x99E6ECEF), 0.3))
      ..restore();
    for (final x in [m - 52, m - 32, m - 13, m + 13, m + 32, m + 52]) {
      c.drawLine(Offset(x, -19), Offset(x, 1.4), strich(const Color(0xFF7C8894), 1));
    }
    c
      ..drawLine(Offset(-20, -18.4), Offset(m - 13, -18.4), strich(const Color(0xFF7C8894), 0.8))
      ..drawLine(Offset(m + 13, -18.4), Offset(b.breit + 20, -18.4), strich(const Color(0xFF7C8894), 0.8));
    // Der Bogen über dem Eingang.
    c
      ..drawLine(Offset(m - 13, 1), Offset(m - 13, -38), strich(const Color(0xFF2D6FA8), 1.6))
      ..drawLine(Offset(m + 13, 1), Offset(m + 13, -38), strich(const Color(0xFF2D6FA8), 1.6))
      ..drawRRect(RRect.fromLTRBR(m - 21, -48, m + 21, -36.6, const Radius.circular(1.4)), Paint()..color = const Color(0xFF2D6FA8))
      ..drawRRect(RRect.fromLTRBR(m - 20.2, -47.2, m + 20.2, -37.4, const Radius.circular(1)), strich(_papier, 0.4));
    schreibe(c, l.ankunft_g19_fest, Offset(m, -42.2), gross: 3.7, farbe: _papier, stil: _titel, breite: 40);
    for (var i = 0; i < 9; i++) {
      final x = m - 20 + i * 5.0;
      c.drawPath(Path()..moveTo(x - 1.6, -36.4)..lineTo(x + 1.6, -36.4)..lineTo(x + 0.4 * math.sin(t * 4 + i), -32.6)..close(), Paint()..color = [const Color(0xFFE0B22E), _rot, _papier][i % 3]);
    }
    // Milo ist schon drin und zeigt seine Dauerkarte.
    Leute.milo.male(c, Offset(m + (schmal ? 20 : 34), 1.4), zeit: t, links: true, nickt: -0.05, hand: Offset(4 + 0.8 * math.sin(t * 8), -23), inDerHand: (c) => c.drawRRect(RRect.fromLTRBR(-1.6, -3.4, 2.8, 0, const Radius.circular(0.4)), Paint()..color = const Color(0xFFF2C230)));
    // Drei Drehungen: du, Walter, und dann noch einmal Walter.
    final du1 = sanft(n == 1 ? a.seit : n > 1 ? 9 : 0, 0.1, 1), w1 = n < 2 ? 0.0 : sanft(n == 2 ? a.seit : 9, 0.1, 0.6), w2 = n < 3 ? 0.0 : sanft(a.seit, 0.1, 0.9), zuckt = n == 2 && a.seit > 0.6 ? 0.9 * math.sin(a.seit * 14) * math.exp(-(a.seit - 0.6) * 1.6) : 0.0;
    final weit = schmal ? 20.0 : 32.0, durch = schmal ? 5.6 : 9.6, dich = m - 12 * je + weit * du1, walter = m - 28 * je + 24 * je * w1 + durch * w2 + zuckt;
    void kreuz() {
      final w = (n == 0 ? 0 : (n - 1 + sanft(a.seit, 0.1, 0.6)) * math.pi * 2 / 3);
      for (var i = 0; i < 3; i++) {
        final q = w + i * math.pi * 2 / 3, x = math.cos(q) * 7.4, tiefe = math.sin(q);
        c.drawLine(Offset(m, -11), Offset(m + x, -11 + tiefe * 1.6), strich(mische(const Color(0xFFD7DEE4), const Color(0xFF6A7482), 0.5 - 0.5 * tiefe), 1.2));
      }
      c
        ..drawRRect(RRect.fromLTRBR(m - 1.5, -13.4, m + 1.5, 2.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFF5E6A76))
        ..drawCircle(Offset(m, -13.4), 1.7, Paint()..color = _rot);
    }

    final hintenDu = du1 > 0.3;
    if (hintenDu) {
      c
        ..save()
        ..translate(dich, 2);
      _du.male(c, weg: weit * du1, tempo: du1 > 0 && du1 < 1 ? 0.8 : 0, licht: 1, zeit: t, nickt: n >= 2 && f < 0 ? -0.05 : 0.02);
      c.restore();
    }
    // Die Tasche bleibt erst einmal draußen.
    final haengt = n == 2 && a.seit > 0.4;
    if (!haengt) kreuz();
    _walterImSommer(c, Offset(walter, 3.4), t, weg: 24 * w1 + durch * w2, tempo: (w1 > 0 && w1 < 1) || (w2 > 0 && w2 < 1) ? 0.8 : 0, nickt: haengt ? 0.2 : 0, hand: haengt ? const Offset(-3, -13) : null);
    if (haengt) kreuz();
    if (!hintenDu) {
      c
        ..save()
        ..translate(dich, 4.2);
      _du.male(c, weg: weit * du1, tempo: du1 > 0 && du1 < 1 ? 0.8 : 0, licht: 1, zeit: t);
      c.restore();
    }
    _flimmern(c, b, 1, t);
    // Einer ist vom Beckenrand gesprungen. Das war verboten.
    if (f > 0.7) {
      final z = f - 0.7;
      for (var i = 0; i < 16; i++) {
        final w = -math.pi * (0.2 + 0.6 * i / 15), v = 18 + 14 * wuerfel(i);
        c.drawCircle(Offset(m - 24, -6) + Offset(math.cos(w) * v * z, math.sin(w) * v * z + 26 * z * z), 0.8, Paint()..color = const Color(0xFFDCF4FA).withValues(alpha: (1 - z / 1.4).clamp(0.0, 1.0)));
      }
    }
  });
}
