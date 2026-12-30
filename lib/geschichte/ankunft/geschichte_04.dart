import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Es hat mich keiner gefragt: drei Abende mit einem Buch, ein Taschentuch, das Nachtradio und fünf Mappen, ein Finger,
/// ein Staubtuch und Kaffee für alle.
class AnkunftKeinerGefragt extends Ankunftsbild {
  AnkunftKeinerGefragt(super.look);

  static const _buch = 0, _satz = 1, _nacht = 2, _finger = 3, _staub = 4, _morgen = 5;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_buero', 'atmo_haus', 'atmo_haus', 'atmo_haus', 'atmo_morgen'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g4_blaettern, Icons.menu_book_rounded, mal: 3, pause: 1.1, ab: 0.8, klang: (n) {
        Klang.instanz.spiele('blatt', varianten: 4, laut: 0.7);
        Klang.instanz.spiele('kal_abriss', varianten: 3, laut: 0.4, nach: const Duration(milliseconds: 420));
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 3.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g4_taschentuch, Icons.volunteer_activism_outlined, mal: 1, ab: 3.4, klang: (_) {
        Klang.instanz.spiele('hand_tuch', varianten: 3, laut: 0.5);
        Klang.instanz.einmal('szene_schneuzen', laut: 0.7, nach: const Duration(milliseconds: 900));
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g4_lauschen, Icons.hearing_rounded, dauer: 5, ab: 1.2, klang: (n) {
        if (n % 4 == 0) Klang.instanz.spiele('figur', varianten: 3, laut: 0.4, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 1.4,
      tat: Tat.tippen((l) => l.ankunft_g4_ausschalten, Icons.touch_app_outlined, mal: 1, ab: 1, klang: (_) => Klang.instanz.einmal('szene_klick', laut: 0.9, nach: const Duration(milliseconds: 420))),
    ),
    Augenblick(
      nach: 1.4,
      schnitt: true,
      tat: Tat.wischen((l) => l.ankunft_g4_abstauben, Icons.cleaning_services_outlined, mal: 3, hin: const Rect.fromLTRB(0.32, 0.2, 0.66, 0.42), klang: (n) {
        if (n % 5 == 1) Klang.instanz.spiele('hand_streichen', varianten: 3, laut: 0.4, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: 4,
      nach: 3.2,
      tat: Tat.tippen((l) => l.ankunft_g4_kaffee, Icons.coffee_rounded, mal: 4, pause: 0.9, ab: 0.9, klang: (n) => Klang.instanz.einmal('szene_einschenken', laut: 0.6)),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  late final _mantel = Color(0xFF000000 | int.parse(look.coat.replaceFirst('#', ''), radix: 16));
  late final _haut = Color(0xFF000000 | int.parse(look.skin.replaceFirst('#', ''), radix: 16));

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    c.save();
    switch (a.i) {
      case _buch:
        _abende(c, b, a, schmal);
      case _satz:
        _letzteSeite(c, b, a, schmal);
      case _nacht:
        _mitternacht(c, b, a, schmal);
      case _finger || _staub:
        _aus(c, b, a, schmal);
      default:
        _kaffee(c, b, a, schmal);
    }
    c.restore();
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _naeher(Canvas c, Buehne b, bool schmal) {
    if (schmal) return;
    c
      ..translate(b.breit / 2, 2)
      ..scale(1.26)
      ..translate(-b.breit / 2, 0);
  }

  // ------------------------------------------------------------------ Drei Abende

  void _abende(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, um = n == 0 ? 1.0 : sanft(a.seit, 0, 0.7), abend = math.min(n, 2);
    _naeher(c, b, schmal);
    Haus.buero(c, b, m, hell: 0.3);
    // Jeden Abend sieht das Fenster anders aus.
    Haus.fenster(c, Rect.fromLTRB(m - (schmal ? 27 : 45), -52, m - (schmal ? 9 : 21), -24), (c, r) {
      Haus.daecher(c, r, nacht: 1);
      if (abend == 0) c.drawCircle(Offset(r.left + 5, r.top + 6), 2.4, Paint()..color = const Color(0xFFF2EBD0));
      if (abend == 1) {
        for (var i = 0; i < 26; i++) {
          final y = r.top + (wuerfel(i) * 30 + t * 34) % 30, x = r.left + wuerfel(i + 40) * r.width;
          c.drawLine(Offset(x, y), Offset(x - 0.5, y + 2.6), strich(const Color(0x99B8CCE8), 0.25));
        }
      }
      if (abend == 2) {
        for (var i = 0; i < 16; i++) {
          c.drawCircle(Offset(r.left + wuerfel(i + 3) * r.width, r.top + wuerfel(i + 60) * 13), 0.22, Paint()..color = Colors.white.withValues(alpha: 0.5 + 0.5 * math.sin(t * 2 + i)));
        }
      }
    });
    Haus.kalender(c, Offset(m + (schmal ? 18 : 32), -34), const ['30', '1', '2'][abend], hell: 0.6);
    if (n > 0 && a.seit > 0.4 && a.seit < 1.5) {
      // Das alte Blatt segelt davon.
      final w = a.seit - 0.4;
      c
        ..save()
        ..translate(m + (schmal ? 18 : 32) + 3 * math.sin(w * 6), -33 + 26 * w)
        ..rotate(0.5 * math.sin(w * 7))
        ..drawRect(const Rect.fromLTRB(-4, -4, 4, 4), Paint()..color = const Color(0xFFD9D0BE).withValues(alpha: 1 - sanft(w, 0.7, 1.1)))
        ..restore();
    }
    Haus.lampe(c, b, m, -b.hoch * 0.86, an: 0.9);
    final x = schmal ? 0.86 : 1.0, blick = 0.16 + 0.05 * math.sin(t * 0.7);
    // Alle beugen sich über dasselbe Buch. An jedem Abend ein Stück tiefer.
    void du() {
      c
        ..save()
        ..translate(m - 22 * x, 3);
      _du.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, nickt: blick, beugt: 0.05 * n, hand: Offset(6 + 2.4 * stoss(a.seit, 0.7), -16.4));
      c.restore();
    }

    du();
    Leute.fatma.male(c, Offset(m - 11 * x, 2.6), zeit: t, licht: 0.95, nickt: blick + 0.03, beugt: 0.04 * n, hand: const Offset(4, -15.4));
    Leute.marlies.male(c, Offset(m + 11 * x, 1.4), zeit: t, links: true, licht: 0.95, nickt: blick - 0.04, beugt: 0.03 * n, hand: const Offset(5, -15.4));
    Leute.merle.male(c, Offset(m + 22 * x, 3), zeit: t, links: true, licht: 0.9, nickt: blick + 0.05, beugt: 0.05 * n, hand: const Offset(4.6, -15.8), andere: const Offset(5.4, -15.4));
    Haus.tafel(c, m - 29 * x, m + 29 * x, hell: 0.8);
    // Tee, Kekse, und eine Kerze, die jeden Abend kürzer ist.
    final h = 6.4 - 2 * n;
    c
      ..drawRect(Rect.fromLTRB(m - 1 - 13, -11.8, m + 1.6 - 13, -11.2), Paint()..color = Haus.messing)
      ..drawRect(Rect.fromLTRB(m - 13.4, -11.6 - h, m - 12, -11.6), Paint()..color = Haus.creme);
    schein(c, Offset(m - 12.7, -13.4 - h), 8, const Color(0xFFFFC46A), 0.5 + 0.06 * math.sin(t * 11));
    c.drawOval(Rect.fromCenter(center: Offset(m - 12.7, -13 - h), width: 0.9, height: 2.2 + 0.2 * math.sin(t * 13)), Paint()..color = const Color(0xFFFFE27A));
    for (final (dx, f) in const [(-19.0, Color(0xFFB5533C)), (15.0, Color(0xFF8FB7CC)), (21.0, Color(0xFF3F7A56))]) {
      Haus.tasse(c, Offset(m + dx * x, -11), f, g: 0.95, dampf: 0.7, zeit: t + dx);
    }
    _offenesBuch(c, Offset(m, -11.4), (n - 1 + um).clamp(0.0, 3.0) / 3, n > 0 && um < 1 ? um : null);
  }

  /// Vales Dienstbuch, aufgeschlagen, von vorn. [weit]: wie viel schon links liegt; [um]: das Blatt, das gerade wandert.
  static void _offenesBuch(Canvas c, Offset o, double weit, double? um) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawPath(Path()..moveTo(-9, 0.6)..lineTo(9, 0.6)..lineTo(8.4, -0.6)..lineTo(-8.4, -0.6)..close(), Paint()..color = const Color(0xFF5A2A24));
    final l = 0.6 + 2.4 * weit, r = 3 - 2.4 * weit;
    for (final (seite, dick) in [(-1.0, l), (1.0, r)]) {
      c.drawPath(
        Path()
          ..moveTo(0, -0.4)
          ..lineTo(0, -1 - dick * 0.6)
          ..quadraticBezierTo(seite * 3, -2.4 - dick, seite * 8.2, -0.9 - dick * 0.7)
          ..lineTo(seite * 8.4, -0.4)
          ..close(),
        Paint()..color = seite < 0 ? const Color(0xFFF3E9D3) : const Color(0xFFE6D9BD),
      );
      for (var i = 1; i < 4; i++) {
        c.drawLine(Offset(seite * 8.2, -0.4 - dick * 0.18 * i), Offset(seite * 3, -0.8 - dick * 0.24 * i), strich(const Color(0x40604830), 0.16));
      }
    }
    if (um != null) {
      final w = math.pi * um;
      c.drawPath(
        Path()
          ..moveTo(0, -2)
          ..quadraticBezierTo(4 * math.cos(w) - 1.5 * math.sin(w), -3 - 5 * math.sin(w), 8 * math.cos(w), -2.4 - 7 * math.sin(w)),
        strich(const Color(0xFFFFF6DF), 0.7),
      );
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Die letzte Seite

  void _letzteSeite(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_satz), da = sanft(her, 0.1, 0.9), f = a.mal > 0 ? a.seit : -1.0;
    Haus.buero(c, b, m, hell: 0.16);
    schein(c, Offset(m, -34), 50, const Color(0xFFFFC46A), 0.26);
    // Die Seite, so nah, dass man die Feder kratzen hört.
    final o = schmal ? Offset(m, -52) : Offset(m - 20, -31), w = schmal ? 50.0 : 52.0, h = schmal ? 28.0 : 36.0;
    c
      ..save()
      ..translate(o.dx, o.dy + 6 * (1 - da))
      ..rotate(-0.03)
      ..drawRect(Rect.fromLTRB(-w / 2 + 1, -h / 2 + 1.4, w / 2 + 1, h / 2 + 1.4), Paint()..color = const Color(0x66000000))
      ..drawRect(Rect.fromLTRB(-w / 2, -h / 2, w / 2, h / 2), Paint()..color = const Color(0xFFF1E6CC));
    verlauf(c, Rect.fromLTRB(-w / 2, -h / 2, -w / 2 + 5, h / 2), const [Color(0x00000000), Color(0x00000000)]);
    c.drawRect(Rect.fromLTRB(-w / 2, -h / 2, -w / 2 + 2.4, h / 2), Paint()..color = const Color(0x1F402414));
    for (var i = 0; i < 6; i++) {
      final y = -h / 2 + 6 + i * (h - 9) / 5;
      c.drawLine(Offset(-w / 2 + 5, y + 2.4), Offset(w / 2 - 4, y + 2.4), strich(const Color(0x2E3A5A8A), 0.2));
    }
    schreibe(c, zitat(_satz), const Offset(1, 0), gross: schmal ? 4.6 : 5.4, farbe: const Color(0xFF2A2E48), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.25), breite: w - 10, alpha: sanft(her, 0.6, 1.6));
    c.restore();

    // Merle, ganz nah. Sie hält sich tapfer, bis das Taschentuch kommt.
    final kommt = f < 0 ? 0.0 : sanft(f, 0, 0.6), putzt = f < 0 ? 0.0 : sanft(f, 0.6, 0.9) * (1 - sanft(f, 1.9, 2.3)), sorry = f < 0 ? 0.0 : sanft(f, 2.4, 2.9), g = schmal ? 1.35 : 1.9;
    final mo = schmal ? Offset(m + 12, 10) : Offset(m + 34, 18), beb = f < 0 ? 0.06 * math.sin(her * 9) * sanft(her, 2, 3) : 0.0;
    c
      ..save()
      ..translate(mo.dx, mo.dy)
      ..scale(g);
    Leute.merle.male(
      c,
      Offset.zero,
      zeit: t,
      links: true,
      nickt: 0.14 + beb + 0.12 * putzt * (1 + 0.6 * math.sin(f * 22)) + 0.2 * sorry,
      beugt: 0.05 * putzt,
      augenZu: putzt > 0.4,
      hand: Offset.lerp(Offset.lerp(const Offset(2, -11), const Offset(6.6, -17), kommt), Offset.lerp(const Offset(4.4, -22.2), const Offset(5.6, -17), sorry), f < 0 ? 0 : sanft(f, 0.6, 0.9)),
      inDerHand: kommt >= 1 ? (c) => _tuch(c, 1 - 0.4 * putzt, t) : null,
      amKopf: (c) {
        if (f < 0.7) c.drawCircle(Offset(1.7, 0.35 + 0.5 * ((t * 0.5) % 1)), 0.2, Paint()..color = const Color(0xFF9CC8E8).withValues(alpha: 1 - (t * 0.5) % 1));
        c.drawCircle(const Offset(2.7, 0.45), 0.55, Paint()..color = const Color(0x59D9483C));
      },
    );
    c.restore();
    if (f >= 0 && kommt < 1) {
      final p = Offset.lerp(Offset(m - 10, 12), mo + Offset(-7, -17) * g, kommt)! + Offset(0, -9 * math.sin(kommt * math.pi));
      c
        ..save()
        ..translate(p.dx, p.dy)
        ..scale(-g, g);
      _tuch(c, 1, t * 3);
      c.restore();
    }
    if (putzt > 0.3) {
      final p = strich(const Color(0xFFFFF1CE).withValues(alpha: 0.8 * putzt), 0.6), k = mo + Offset(-6, -22) * g;
      for (var i = 0; i < 4; i++) {
        final w = math.pi + (i - 1.5) * 0.42, d = Offset(math.cos(w), math.sin(w)), r = 3 + 2 * ((f * 3 + i * 0.3) % 1);
        c.drawLine(k + d * r, k + d * (r + 2.4), p);
      }
    }
    blase(c, mo + Offset(-3, -27.4) * g, l.ankunft_g3_verzeihung, sorry, gross: schmal ? 3.6 : 4, links: true);
  }

  static void _tuch(Canvas c, double weit, double t) {
    c
      ..drawPath(
        Path()
          ..moveTo(-1, -0.6)
          ..quadraticBezierTo(1.6, -1.8, 3 * weit, -0.4)
          ..quadraticBezierTo(2.6 + 0.3 * math.sin(t * 5), 1.6, 2.2 * weit, 3.4 * weit)
          ..quadraticBezierTo(0.6, 2.4, -1.2, 3 * weit)
          ..close(),
        Paint()..color = const Color(0xFFF7F4EC),
      )
      ..drawLine(Offset(2 * weit, 2.6 * weit), Offset(-0.9, 2.3 * weit), strich(const Color(0xFF6E9CC0), 0.25));
  }

  // ------------------------------------------------------------------ Fünf Mappen

  static const _mappen = [Color(0xFFC8783A), Color(0xFF5F8FB4), Color(0xFF7A9A5A), Color(0xFF3FA6A0), Color(0xFFB8648A)];

  void _mitternacht(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, w = a.weit, f = a.fertigHer(_nacht), schaut = f > 0.25;
    Haus.buero(c, b, m, hell: 0.05);
    final sx = m + (schmal ? 17 : 32), rx = m - (schmal ? 17 : 24);
    Haus.schrank(c, Offset(sx, 0), hell: 0.35, schloesser: 0, drinnen: (c) {
      // Sobald sie die Mappen nennt, sieht man sie durch das Holz.
      for (var i = 0; i < 5; i++) {
        final an = sanft(w * 5.4, i * 1.0, i + 0.8);
        if (an <= 0) continue;
        final r = Rect.fromLTWH(-8 + i * 3.3, -26 + (i.isOdd ? 0.8 : 0), 2.8, 13);
        schein(c, r.center, 7, _mappen[i], 0.5 * an);
        c
          ..drawRect(r, Paint()..color = _mappen[i].withValues(alpha: 0.9 * an))
          ..drawRect(Rect.fromLTWH(r.left + 0.5, r.top + 2.4, 1.8, 4), Paint()..color = const Color(0xFFF7EFDC).withValues(alpha: 0.9 * an));
      }
      if (w > 0.05) c.drawRect(const Rect.fromLTRB(-9.4, -13, 9.4, -12.2), Paint()..color = const Color(0xFF6A4A3E).withValues(alpha: math.min(1, w * 3)));
    });
    Haus.tisch(c, rx - 15, rx + 15, farbe: const Color(0xFF4A3230));
    schein(c, Offset(rx, -19), 30, const Color(0xFFFFC46A), 0.3);
    Haus.radio(c, Offset(rx, -11.4), sender: 0.74, auge: 0.7 + 0.3 * w, g: 1.3);
    // Ihre Stimme wandert vom Radio zum Schrank.
    for (var i = 0; i < 3; i++) {
      final v = (t * 0.45 + i / 3) % 1, r = 5 + (sx - rx - 8) * v;
      if (f < 0 || v < 0.6) c.drawArc(Rect.fromCircle(center: Offset(rx, -20), radius: r), -0.5, 1, false, strich(const Color(0xFFFFE3A0).withValues(alpha: 0.5 * math.sin(v * math.pi) * (0.3 + 0.7 * a.tempo)), 0.5));
    }
    // Vier, die auf das Radio schauen, und dann alle auf einmal woandershin.
    final nick = f < 0 ? 0.03 * math.sin(t * 1.3) : -0.1 * stoss(f - 0.2, 0.7), x = schmal ? 0.62 : 1.0;
    if (!schmal) {
      c
        ..save()
        ..translate(rx - 22, 2.4);
      _du.male(c, weg: 0, tempo: 0, licht: 0.5, zeit: t, nickt: nick);
      c.restore();
    }
    Leute.fatma.male(c, Offset(rx + 19 * x, 1.4), zeit: t, links: !schaut, licht: 0.5, nickt: nick);
    Leute.marlies.male(c, Offset(rx + (schmal ? 21 : 30), 2.2), zeit: t, links: !schaut, licht: 0.5, nickt: nick - 0.05, hand: const Offset(4, -12.4), andere: const Offset(4.4, -12));
    if (!schmal) Leute.merle.male(c, Offset(rx + 40, 3), zeit: t, links: !schaut, licht: 0.5, nickt: nick);
    if (f > 0.4) schreibe(c, '5', Offset(sx, -50), gross: 8, farbe: const Color(0xFFFFE9B8), alpha: sanft(f, 0.4, 0.8));
  }

  // ------------------------------------------------------------------ Mit einem Finger

  void _aus(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, f = a.i == _finger ? (a.mal > 0 ? a.seit : -1.0) : 99.0, aus = f < 0 ? 0.0 : sanft(f, 0.42, 0.5), wischt = a.i == _staub, w = a.weit;
    Haus.buero(c, b, m, hell: 0.05 + 0.1 * aus);
    const g = 2.3;
    final rx = m - (schmal ? 6 : 8), oben = -8.0;
    // Nah an der Kommode, auf der das Radio steht.
    c.drawRect(Rect.fromLTRB(rx - 34, oben, rx + 34, b.tief), Paint()..color = const Color(0xFF3B2628));
    c.drawRect(Rect.fromLTRB(rx - 35.4, oben - 1.4, rx + 35.4, oben + 1), Paint()..color = const Color(0xFF573A34));
    schein(c, Offset(rx, oben - 14), 40, const Color(0xFFFFC46A), 0.34 * (1 - aus));
    if (aus > 0) schein(c, Offset(rx + 8, -46), 44, const Color(0xFF9CB4E8), 0.16);
    Haus.radio(c, Offset(rx, oben - 1), sender: 0.74, auge: 1 - 0.9 * aus, an: 1 - aus, g: g);
    // Staub liegt darauf, seit wann, weiß keiner.
    final o = Offset(rx, oben - 1 - 11 * g), zug = wischt ? (1 - (((w * 3) % 2) - 1).abs()) : 0.0, tx = wischt ? (w >= 1 ? 1.0 : -1 + 2 * zug) : 1.0, breit = 7.4 * g;
    if (aus > 0) {
      for (var i = 0; i < 60; i++) {
        final x = (wuerfel(i) * 2 - 1) * breit, frei = wischt && w > (0.1 + 0.8 * wuerfel(i + 200));
        if (!frei) {
          c.drawCircle(o + Offset(x, -0.3 - 0.8 * wuerfel(i + 9)), 0.35 + 0.4 * wuerfel(i + 77), Paint()..color = const Color(0xFFB9B2B8).withValues(alpha: 0.8 * aus));
        } else {
          final v = (w - 0.1 - 0.8 * wuerfel(i + 200)) * 6;
          if (v < 1) c.drawCircle(o + Offset(x + 6 * v * (wuerfel(i + 5) - 0.3), -1 - 9 * v + 7 * v * v), 0.4, Paint()..color = const Color(0xFFD8D2D8).withValues(alpha: 0.8 * (1 - v)));
        }
      }
    }
    // Marlies steht rechts daneben, groß im Bild.
    const mg = 1.9;
    final mx = rx + (schmal ? 26 : 32), fuss = Offset(mx, oben + 24.0);
    Offset zu(Offset ziel) => Offset(-(ziel.dx - fuss.dx) / mg / 0.9, (ziel.dy - fuss.dy) / mg / 0.88);
    final knopf = Offset(rx + 7.1 * g + 1.2, oben - 1 - 2.4 * g), ruhe = Offset(mx - 6, oben - 2);
    final hand = wischt ? o + Offset(tx * breit * 0.9 + (w >= 1 ? 3 : 0), -1.4) : Offset.lerp(ruhe, knopf, f < 0 ? 0.35 + 0.05 * math.sin(t * 2) : sanft(f, 0, 0.4) * (1 - 0.5 * sanft(f, 0.8, 1.2)))!;
    // Reicht der Arm nicht, beugt sie sich vor.
    final weitWeg = math.max(0.0, mx - 13 - hand.dx);
    c
      ..save()
      ..translate(fuss.dx - weitWeg * 0.8, fuss.dy)
      ..scale(mg);
    final z = zu(hand + Offset(weitWeg * 0.8, 0));
    Leute.marlies.male(
      c,
      Offset.zero,
      zeit: t,
      links: true,
      licht: 0.75 - 0.2 * aus,
      nickt: 0.12 + (wischt ? 0.05 * math.sin(w * 18) : 0),
      hand: z,
      inDerHand: wischt
          ? (c) => c.drawPath(Path()..moveTo(-1.8, -1)..lineTo(2.4, -1.2)..lineTo(2.8 + 0.4 * math.sin(t * 9), 1.8)..lineTo(-0.4, 2.2)..close(), Paint()..color = const Color(0xFFE9C95A))
          : (c) => c.drawLine(Offset.zero, const Offset(2.4, 0.2), strich(const Color(0xFFF2D2BD), 0.7)),
    );
    c.restore();
    if (aus > 0 && f < 1) {
      for (var i = 0; i < 6; i++) {
        final d = Offset(math.cos(i * 1.05), math.sin(i * 1.05)), v = f - 0.42;
        c.drawLine(knopf + d * (2 + 7 * v), knopf + d * (3.4 + 12 * v), strich(const Color(0xCCFFE3A0), 0.6));
      }
    }
    if (wischt && w >= 1) {
      final v = a.fertigHer(_staub), p = o + const Offset(-8, 1.4);
      for (var i = 0; i < 4; i++) {
        final d = Offset(math.cos(i * math.pi / 2), math.sin(i * math.pi / 2)), s = stoss(v - 0.1, 0.9);
        if (s > 0) c.drawLine(p + d, p + d * (1 + 3.4 * s), strich(const Color(0xFFFFF1CE), 0.7 * s));
      }
    }
  }

  // ------------------------------------------------------------------ Kaffee für alle

  void _kaffee(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, f = a.fertigHer(_morgen), x = schmal ? 0.82 : 1.0, still = f < 0 ? 0.0 : sanft(f, 1.5, 1.8);
    _naeher(c, b, schmal);
    Haus.buero(c, b, m, hell: 1);
    Haus.fenster(c, Rect.fromLTRB(m - (schmal ? 13 : 16), -54, m + (schmal ? 13 : 16), -28), (c, r) => Haus.daecher(c, r));
    c.drawPath(Path()..moveTo(m - 14, -28)..lineTo(m + 14, -28)..lineTo(m + 34, 2)..lineTo(m - 2, 2)..close(), Paint()..color = const Color(0x2EFFF1C0));
    Haus.kalender(c, Offset(m + (schmal ? 23 : 34), -36), '3');
    final platz = [-21.0 * x, -7.4 * x, 7.4 * x, 21.0 * x];
    double nick(int i) => f < 0 ? (n > i ? 0.04 * math.sin(t * 2 + i) : 0.12) : (still > 0.5 ? -0.02 : 0.07 * math.sin(t * 5 + i * 2));
    Offset hand(int i) => n > i && !(n == i + 1 && a.seit < 0.8) ? const Offset(4.6, -16.2) : const Offset(3, -14.6);
    Leute.fatma.male(c, Offset(m + platz[0], 2.8), zeit: t, nickt: nick(0), hand: hand(0));
    Leute.marlies.male(c, Offset(m + platz[1], 1.4), zeit: t, nickt: nick(1), hand: hand(1));
    Leute.can.male(c, Offset(m + platz[2], 3), zeit: t, links: true, nickt: nick(2), hand: hand(2));
    Leute.merle.male(c, Offset(m + platz[3], 3), zeit: t, links: true, nickt: nick(3), hand: hand(3));
    Haus.tafel(c, m - 29 * x, m + 29 * x);
    // Brötchen im Korb.
    for (var i = 0; i < 5; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(m + 22 * x + i * 1.7, -12.6 - (i.isOdd ? 1.2 : 0)), width: 3.2, height: 2.2), Paint()..color = i.isEven ? const Color(0xFFD69A4E) : const Color(0xFFC4863E));
    }
    c.drawPath(Path()..moveTo(m + 22 * x - 2.2, -12.4)..lineTo(m + 22 * x + 9, -12.4)..lineTo(m + 22 * x + 7.8, -9.8)..lineTo(m + 22 * x - 1, -9.8)..close(), Paint()..color = const Color(0xFFA87A42));
    const bunt = [Color(0xFFD6437F), Color(0xFF8FB7CC), Color(0xFFE2A93A), Color(0xFF3F7A56)];
    Offset tasse(int i) => Offset(m + platz[i] + (i < 2 ? 5.4 : -5.4) * x, -10.6);
    for (var i = 0; i < 4; i++) {
      Haus.tasse(c, tasse(i), bunt[i], g: 1.2, dampf: n > i ? (n == i + 1 ? sanft(a.seit, 0.5, 0.9) : 1) : 0, zeit: t + i * 3);
    }
    // Deine Hand schenkt ein.
    if (f < 0.9) {
      final dran = math.max(0, n - 1), von = n < 2 ? tasse(0) + const Offset(6, 4) : tasse(dran - 1), ziel = tasse(math.min(n == 0 ? 0 : dran, 3));
      final k = Offset.lerp(von, ziel, n == 0 ? 0 : sanft(a.seit, 0, 0.25))! + Offset(4.6, -8.4 + 26 * (f < 0 ? 1 - sanft(a.her(_morgen), 0.3, 0.9) : sanft(f, 0.3, 0.9))), giesst = n > 0 ? sanft(a.seit, 0.2, 0.32) * (1 - sanft(a.seit, 0.65, 0.78)) : 0.0;
      c
        ..drawPath(Path()..moveTo(k.dx + 12, b.tief)..quadraticBezierTo(k.dx + 13, k.dy + 16, k.dx + 5.4, k.dy + 1.6), strich(mische(_mantel, Colors.black, 0.14), 5))
        ..drawCircle(k + const Offset(4.4, 0.4), 2, Paint()..color = _haut);
      if (giesst > 0.1) c.drawLine(k + const Offset(-4.6, 0.6), Offset(ziel.dx, ziel.dy - 3.6), strich(const Color(0xFF4A2A18), 0.7 * giesst));
      c
        ..save()
        ..translate(k.dx, k.dy)
        ..rotate(-0.5 * giesst)
        ..drawPath(Path()..moveTo(-2.4, 0)..lineTo(-5, -2.8)..lineTo(-4.2, -3.2)..lineTo(-1.8, -1.4)..close(), Paint()..color = const Color(0xFF3F6FA0))
        ..drawRRect(RRect.fromLTRBAndCorners(-3, -4.4, 3, 3.4, topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6), bottomLeft: const Radius.circular(0.8), bottomRight: const Radius.circular(0.8)), Paint()..color = const Color(0xFF4A7FB4))
        ..drawArc(const Rect.fromLTRB(1.6, -3, 5.6, 2), -math.pi / 2, math.pi, false, strich(const Color(0xFF3F6FA0), 0.8))
        ..drawRect(const Rect.fromLTRB(-2.6, -5, 2.6, -4.2), Paint()..color = const Color(0xFF3F6FA0))
        ..drawCircle(const Offset(0, -5.4), 0.7, Paint()..color = const Color(0xFF2B2430))
        ..restore();
    }
    // Alle reden durcheinander, und dann auf einmal nicht mehr.
    if (f > 0.2) {
      for (var i = 0; i < 4; i++) {
        final auf = sanft(f, 0.2 + 0.18 * i, 0.4 + 0.18 * i) * (1 - still), o = Offset(m + platz[i] + (i < 2 ? 2 : -2), const [-25.0, -28.0, -37.0, -25.0][i]);
        if (auf <= 0.02) continue;
        final g = Curves.easeOutBack.transform(auf);
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(i < 2 ? g : -g, g)
          ..drawRRect(RRect.fromLTRBR(-1, -8.6, 9, -2.6, const Radius.circular(1.8)), Paint()..color = const Color(0xFFF7F0DF))
          ..drawPath(Path()..moveTo(0, 0)..lineTo(1, -3)..lineTo(3.6, -3)..close(), Paint()..color = const Color(0xFFF7F0DF));
        for (var k = 0; k < 2; k++) {
          c.drawLine(Offset(0.6, -7 + k * 2.2), Offset(4 + 3.4 * (0.5 + 0.5 * math.sin(t * 6 + i * 2 + k)), -7 + k * 2.2), strich(const Color(0xFF8A7A70), 0.6));
        }
        c.restore();
      }
    }
  }
}
