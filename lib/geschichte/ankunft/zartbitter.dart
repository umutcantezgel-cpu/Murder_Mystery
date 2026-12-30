import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Dezember 1908 in Mandelbruck: eine Kirche, die man nur hört, ein Schrank, in dem überall etwas fehlt, ein Freudensprung,
/// ein Satz bei Regen, eine Straße, die einen an der Nase nimmt, und ein Schneehaufen mit zwei Laternen.
class AnkunftMandelbruck extends Ankunftsbild {
  AnkunftMandelbruck(super.look);

  static const _glocke = 0, _schrank = 1, _frei = 2, _zettel = 3, _duft = 4, _schachtel = 5;

  @override
  List<String> get atmo => const ['atmo_schnee', 'atmo_buero', 'atmo_buero', 'atmo_regen', 'atmo_schnee', 'atmo_schnee'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _glocke,
      nach: 3.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_zb_hoeren, Icons.hearing_rounded, mal: 2, pause: 2.2, ab: 1.6, klang: (n) => Klang.instanz.spiele('turmglocke', laut: 0.8, spuerbar: false)),
    ),
    Augenblick(
      zeile: _schrank,
      nach: 2.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_zb_schublade, Icons.unfold_more_rounded, mal: 3, pause: 1.1, ab: 1, klang: (n) => Klang.instanz.spiele('schublade', varianten: 3, laut: 0.8)),
    ),
    Augenblick(
      zeile: _frei,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_zb_huepfen, Icons.keyboard_double_arrow_up_rounded, mal: 3, pause: 1.25, klang: (n) {
        Klang.instanz.spiele('regung_fuss', varianten: 2, laut: 0.7, nach: Duration(milliseconds: 620 + n * 90));
        if (n == 3) {
          Klang.instanz.spiele('bunt_jubel', laut: 0.35, spuerbar: false);
          Klang.instanz.spiele('schublade', varianten: 3, laut: 0.9, nach: const Duration(milliseconds: 900));
        }
      }),
    ),
    Augenblick(
      zeile: _zettel,
      nach: 2.2,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_zb_schreiben, Icons.edit_rounded, dauer: 6, ab: 1.4, klang: (z) {
        if (z % 3 == 1) Klang.instanz.spiele('feder', varianten: 3, laut: 0.6, spuerbar: false);
        if (z % 4 == 3) Klang.instanz.spiele('eigen_bonbon', varianten: 2, laut: 0.4, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: _duft,
      nach: 2.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_zb_atmen, Icons.air_rounded, dauer: 5.5, ab: 1.2, klang: (z) {
        if (z == 1 || z == 8) Klang.instanz.spiele('eigen_schnief', varianten: 2, laut: 0.4, spuerbar: false);
        if (z == 19) Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.9);
      }),
    ),
    Augenblick(
      zeile: _schachtel,
      nach: 4.2,
      tat: Tat.tippen((l) => l.ankunft_zb_tasche, Icons.back_hand_rounded, mal: 3, pause: 1.6, ab: 2.4, klang: (n) {
        if (n == 1) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.7);
        if (n == 2) Klang.instanz.spiele('eigen_deckel', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 500));
        if (n == 3) {
          Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.8, nach: const Duration(milliseconds: 1500));
          Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.6, nach: const Duration(milliseconds: 1750));
        }
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  late final _draussen = Fussgaenger(look, karton: false);
  /// Kastanienbrauner Mantel mit Messingknöpfen, wie im Kapitel.
  static final _balduin = Mensch('#8B4A24', '#E8C3A2', '#A39E96', kopf: 'cap', breit: 1.1, hoch: 0.98);

  static const _papier = Color(0xFFFBF4E2), _rot = Color(0xFF9E2B35), _tinte = Color(0xFF5A3A26), _flocke = Color(0xFFF4F7FA), _eisen = Color(0xFF2A2A34);
  static const _kakao = Color(0xFF7A4A2C), _ziegel = Color(0xFF8E4B3C), _warm = Color(0xFFFFCE7E);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.1);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _glocke:
        _kirche(c, b, a, schmal);
      case _schrank:
        _faelle(c, b, a, schmal);
      case _frei:
        _sprung(c, b, a, schmal);
      case _zettel:
        _satz(c, b, a, schmal);
      case _duft:
        _strasse(c, b, a, schmal);
      default:
        _tor(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Zwei Uhr, und nichts als Weiß

  void _kirche(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, m = b.breit * 0.5, kx = schmal ? m + 6 : m + 14, tg = schmal ? 1.0 : 0.8, glocke = Offset(kx, -43 * tg);
    final seit = n == 0 ? 99.0 : a.seit;
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 2), const [Color(0xFF9FB0C2), Color(0xFFC6D0DA), Color(0xFFE6E9EC)]);
    Jahr.zeile(c, b, 11, hoch: 30, saat: 3, fern: 0.35, dunst: const Color(0xFFC9D3DD), schnee: 1, licht: 0.5);
    Jahr.zeile(c, b, 40, hoch: 18, saat: 9, schnee: 1, nah: true, licht: 0.7);
    c
      ..save()
      ..translate(kx, 0)
      ..scale(tg);
    _turm(c, 0, const Offset(0, -43), n == 0 ? 0.03 * math.sin(t * 1.3) : 0.75 * math.sin(seit * 5.2 + 1.2) * math.exp(-seit * 0.55), n, seit);
    c.restore();
    // Der Vorhang aus Schnee. Jeder Schlag bläst ein Loch hinein, durch das man die Kirche einen Augenblick lang sieht.
    final auf = n == 0 ? 0.0 : math.exp(-math.max(0, seit - 0.7) * 0.42) * sanft(seit, 0, 0.25), rand = (12 + 95 * sanft(seit, 0, 1.6)) * (schmal ? 0.8 : 1), dicht = 0.965 - (n >= 2 ? 0.16 : 0);
    const weiss = Color(0xFFE3E8EE);
    c.drawRect(
      Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 3),
      Paint()..shader = ui.Gradient.radial(glocke, math.max(20, rand), [weiss.withValues(alpha: dicht - 0.86 * auf), weiss.withValues(alpha: dicht - 0.7 * auf), weiss.withValues(alpha: 0.965)], const [0, 0.6, 1]),
    );
    if (n > 0) {
      for (var i = 0; i < 3; i++) {
        final z = seit - i * 0.34, r = z * 34;
        if (z > 0 && z < 2.4) c.drawCircle(glocke, r, strich(const Color(0xFFB58A3C).withValues(alpha: 0.55 * (1 - z / 2.4)), 0.9));
      }
      schreibe(c, l.ankunft_zb_dong, Offset(schmal ? m - 14 : kx - 34, (schmal ? -56 : -48) - 5 * sanft(seit, 0, 2.4)), gross: 9 + 2 * sanft(seit, 0, 0.3), farbe: const Color(0xFF8A6430), stil: _titel, winkel: n == 1 ? -0.12 : 0.08, alpha: (1 - sanft(seit, 1.3, 2.4)) * sanft(seit, 0, 0.12));
    }
    Winter.boden(c, b, 20);
    // Wer da steht, hält erst einmal die Hand ans Ohr.
    final x = schmal ? m - 13 : m - 30, lauscht = sanft(a.her(_glocke), 0.4, 1.2);
    c
      ..save()
      ..translate(x, 3);
    _draussen.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: -0.12 * lauscht + 0.05 * stoss(seit, 0.4), beugt: 0.05 * lauscht, hand: Offset.lerp(const Offset(0.6, -10.2), const Offset(2.6, -23.4), lauscht));
    c.restore();
    schnee(c, b, t, flocken: schmal ? 210 : 330, wind: 4 + 16 * stoss(seit, 1.4), tempo: 13, farbe: const Color(0xFFFFFFFF));
  }

  /// Die Kirche von Mandelbruck: ein Turm mit Zwiebel, in der offenen Stube schwingt die Glocke.
  void _turm(Canvas c, double x, Offset g, double schwingt, int n, double seit) {
    const stein = Color(0xFFCDBFA6), tief = Color(0xFF9C8C78), dach = Color(0xFF4E6E66);
    c
      // Das Schiff dahinter.
      ..drawRect(Rect.fromLTRB(x + 6, -24, x + 44, 0), Paint()..color = const Color(0xFFBFB19A))
      ..drawPath(Path()..moveTo(x + 4, -23.6)..lineTo(x + 10, -36)..lineTo(x + 42, -36)..lineTo(x + 47, -23.6)..close(), Paint()..color = _flocke);
    for (var i = 0; i < 4; i++) {
      c.drawRRect(RRect.fromLTRBAndCorners(x + 14 + i * 7.6, -19, x + 17.4 + i * 7.6, -7, topLeft: const Radius.circular(1.7), topRight: const Radius.circular(1.7)), Paint()..color = _warm);
    }
    c
      ..drawRect(Rect.fromLTRB(x - 8, g.dy - 9, x + 8, 0), Paint()..color = stein)
      ..drawRect(Rect.fromLTRB(x + 4, g.dy - 9, x + 8, 0), Paint()..color = tief)
      ..drawRRect(RRect.fromLTRBAndCorners(x - 5, g.dy - 6, x + 5, g.dy + 7, topLeft: const Radius.circular(5), topRight: const Radius.circular(5)), Paint()..color = const Color(0xFF3B3440))
      ..drawRect(Rect.fromLTRB(x - 9, g.dy + 7, x + 9, g.dy + 8.6), Paint()..color = tief)
      ..drawRect(Rect.fromLTRB(x - 9.4, g.dy - 10.6, x + 9.4, g.dy - 8.4), Paint()..color = tief);
    // Das Portal, mit einer Schneewehe davor.
    c
      ..drawRRect(RRect.fromLTRBAndCorners(x - 4.4, -14, x + 4.4, 0, topLeft: const Radius.circular(4.4), topRight: const Radius.circular(4.4)), Paint()..color = tief)
      ..drawRRect(RRect.fromLTRBAndCorners(x - 3.4, -12.8, x + 3.4, 0, topLeft: const Radius.circular(3.4), topRight: const Radius.circular(3.4)), Paint()..color = const Color(0xFF6A3B34))
      ..drawLine(Offset(x, -12.8), Offset(x, 0), strich(const Color(0xFF4A2A26), 0.4));
    // Die Glocke.
    c
      ..save()
      ..translate(g.dx, g.dy - 5)
      ..rotate(schwingt)
      ..drawLine(Offset.zero, const Offset(0, 9.6), strich(const Color(0xFF6A4A22), 0.8))
      ..drawCircle(Offset(-schwingt * 3, 9.8), 0.9, Paint()..color = const Color(0xFF6A4A22))
      ..drawPath(Path()..moveTo(-1.6, 1.2)..quadraticBezierTo(-2.4, 6, -4, 8.6)..lineTo(4, 8.6)..quadraticBezierTo(2.4, 6, 1.6, 1.2)..quadraticBezierTo(0, -0.4, -1.6, 1.2)..close(), Paint()..color = const Color(0xFFC99A3E))
      ..drawLine(const Offset(-3.6, 7.6), const Offset(3.6, 7.6), strich(const Color(0xFF8A6430), 0.6))
      ..restore();
    // Die Zwiebel und ihr Schnee. Beim zweiten Schlag hält der sich nicht mehr.
    final o = Offset(x, g.dy - 10.4);
    final zwiebel = Path()..moveTo(o.dx - 7.6, o.dy)..cubicTo(o.dx - 13, o.dy - 7, o.dx - 5, o.dy - 11, o.dx, o.dy - 18)..cubicTo(o.dx + 5, o.dy - 11, o.dx + 13, o.dy - 7, o.dx + 7.6, o.dy)..close();
    c
      ..drawPath(zwiebel, Paint()..color = dach)
      ..drawLine(o + const Offset(0, -17), o + const Offset(0, -23), strich(const Color(0xFFB58A3C), 0.6))
      ..drawCircle(o + const Offset(0, -21), 1, Paint()..color = const Color(0xFFD7AE5C));
    final rutscht = n >= 2 ? seit : 0.0, y = 40 * rutscht * rutscht;
    if (y < 60) {
      c
        ..save()
        ..translate(-4 * rutscht, y)
        ..drawPath(Path()..moveTo(o.dx - 9.4, o.dy - 5)..cubicTo(o.dx - 7, o.dy - 11, o.dx - 3, o.dy - 13, o.dx, o.dy - 18.4)..cubicTo(o.dx + 2.4, o.dy - 14, o.dx + 5, o.dy - 11.4, o.dx + 6.4, o.dy - 8.6)..quadraticBezierTo(o.dx + 1, o.dy - 9.6, o.dx - 2, o.dy - 6.6)..quadraticBezierTo(o.dx - 6, o.dy - 7, o.dx - 9.4, o.dy - 5)..close(), Paint()..color = _flocke)
        ..restore();
    }
    // Die Uhr hat immer recht: zwei.
    final u = Offset(x, g.dy + 15.4);
    c
      ..drawCircle(u, 5, Paint()..color = const Color(0xFF8A6430))
      ..drawCircle(u, 4.2, Paint()..color = _papier)
      ..drawLine(u, u + const Offset(0, -3.4), strich(_eisen, 0.6))
      ..drawLine(u, u + const Offset(1.9, -1.1), strich(_eisen, 0.8));
  }

  // ------------------------------------------------------------------ Überall fehlt etwas

  static const _spalten = 4, _reihen = 5, _kb = 9.6, _kh = 7.4;

  /// Vales Schrank mit den vielen Schubladen, Mitte unten in [o]. [auf] sagt je Schublade, wie weit sie offen steht.
  void _kommode(Canvas c, Offset o, double Function(int spalte, int reihe) auf) {
    const h = Color(0xFF5A3A30), k = Color(0xFF74493A), w = _spalten * _kb / 2 + 1.6, hoch = _reihen * _kh + 4;
    c
      ..drawRect(Rect.fromLTRB(o.dx - w, o.dy - hoch, o.dx + w, o.dy), Paint()..color = h)
      ..drawRect(Rect.fromLTRB(o.dx - w - 1, o.dy - hoch - 1.8, o.dx + w + 1, o.dy - hoch + 0.4), Paint()..color = k)
      ..drawRect(Rect.fromLTRB(o.dx - w - 0.6, o.dy - 1.8, o.dx + w + 0.6, o.dy + 0.6), Paint()..color = const Color(0xFF3C2720));
    for (var r = 0; r < _reihen; r++) {
      for (var s = 0; s < _spalten; s++) {
        final f = Rect.fromLTWH(o.dx - w + 1.6 + s * _kb + 0.5, o.dy - hoch + 1.6 + r * _kh + 0.5, _kb - 1, _kh - 1), z = auf(s, r);
        if (z > 0) c.drawRect(f, Paint()..color = const Color(0xFF1E1416));
        final v = f.shift(Offset(0, 3.4 * z)).inflate(0.7 * z);
        c
          ..drawRect(v, Paint()..color = mische(k, const Color(0xFF9A6A4E), z))
          ..drawRect(v.deflate(0.9), strich(h, 0.3))
          ..drawRect(Rect.fromCenter(center: v.center + const Offset(0, -1.3), width: 4.6, height: 1.9), Paint()..color = _papier)
          ..drawLine(v.center + const Offset(-1.6, -1.3), v.center + const Offset(1.4, -1.3), strich(const Color(0xFF8C8698), 0.25))
          ..drawCircle(v.center + const Offset(0, 1.5), 0.75, Paint()..color = Haus.messing);
      }
    }
  }

  void _faelle(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final m = b.breit * 0.5;
    heran(c, m, schmal ? 1 : 1.12, () => _faelleNah(c, b, a, schmal, m));
  }

  void _faelleNah(Canvas c, Buehne b, Ankunftsstand a, bool schmal, double m) {
    final t = a.zeit, n = a.mal, kx = schmal ? m + 7 : m + 8;
    double seit(int k) => n < k ? 0 : (n == k ? a.seit : 9);
    Haus.buero(c, b, m, hell: 0.85);
    if (!schmal) {
      Haus.fenster(c, Rect.fromLTRB(m - 62, -44, m - 42, -18), (c, r) {
        Haus.daecher(c, r, weiss: true);
        Haus.flocken(c, r, t);
      });
      Haus.lampe(c, b, m + 52, -30, an: 0.8);
    }
    const orte = [(1, 0), (3, 2), (0, 2)];
    _kommode(c, Offset(kx, 0), (s, r) {
      for (var i = 0; i < 3; i++) {
        if (orte[i] == (s, r)) return sanft(seit(i + 1), 0, 0.35);
      }
      return 0;
    });
    // Was darin liegt, kommt heraus und zeigt, wo es aufhört.
    for (var i = 0; i < 3; i++) {
      final z = Curves.easeOutBack.transform(sanft(seit(i + 1), 0.2, 0.7));
      if (z <= 0) continue;
      final (s, r) = orte[i];
      final von = Offset(kx - _spalten * _kb / 2 + (s + 0.5) * _kb, -_reihen * _kh - 4 + 1.6 + (r + 0.7) * _kh), hin = von + Offset(0, -10 - 0.5 * math.sin(t * 2 + i));
      c
        ..save()
        ..translate(hin.dx, von.dy + (hin.dy - von.dy) * z)
        ..scale(z * (schmal ? 1.15 : 1.25));
      schein(c, Offset.zero, 9, const Color(0xFFFFE6A8), 0.5);
      _halbes(c, i, t);
      c.restore();
    }
    final x = schmal ? m - 20 : m - 23, greift = n == 0 || n > 3 ? 0.0 : stoss(math.min(a.seit, 1), 1), ruht = sanft(seit(3), 1, 1.6);
    c
      ..save()
      ..translate(x, 1.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.1 * greift + 0.12 * ruht, hand: Offset.lerp(Offset.lerp(const Offset(0.6, -10.2), const Offset(7, -17), greift), const Offset(2.6, -21.4), ruht));
    c.restore();
    if (n >= 3) blase(c, Offset(x + 2, -28), l.ankunft_zb_hm, sanft(seit(3), 1.2, 1.5), gross: 3.4);
  }

  /// Eine Tasse ohne Henkel, eine Uhr ohne Zeiger, ein Bild, dem ein Stück fehlt. Gestrichelt steht da, was hingehört.
  void _halbes(Canvas c, int i, double t) {
    final fehlt = strich(_rot.withValues(alpha: 0.55 + 0.45 * math.sin(t * 5)), 0.5);
    void gestrichelt(Path p) {
      for (final z in p.computeMetrics()) {
        for (var s = 0.0; s < z.length; s += 1.7) {
          c.drawPath(z.extractPath(s, s + 1), fehlt);
        }
      }
    }

    switch (i) {
      case 0:
        c
          ..drawPath(Path()..moveTo(-3.6, -2.6)..quadraticBezierTo(-3.4, 2.8, -1.2, 3)..lineTo(1.2, 3)..quadraticBezierTo(3.4, 2.8, 3.6, -2.6)..close(), Paint()..color = const Color(0xFF6FA3B8))
          ..drawOval(const Rect.fromLTRB(-3.6, -3.4, 3.6, -1.8), Paint()..color = _papier)
          ..drawLine(const Offset(-2.8, 0), const Offset(2.8, 0), strich(_papier, 0.5));
        gestrichelt(Path()..moveTo(3.4, -1.4)..cubicTo(7, -2.4, 7, 2.6, 2.6, 1.6));
      case 1:
        c
          ..drawCircle(Offset.zero, 4.4, Paint()..color = Haus.messing)
          ..drawCircle(Offset.zero, 3.6, Paint()..color = _papier);
        for (var k = 0; k < 12; k++) {
          final w = k * math.pi / 6;
          c.drawLine(Offset(math.sin(w), math.cos(w)) * 2.9, Offset(math.sin(w), math.cos(w)) * 3.4, strich(_eisen, 0.35));
        }
        gestrichelt(Path()..moveTo(0, 0)..lineTo(0, -2.8)..moveTo(0, 0)..lineTo(2, 1));
      default:
        const r = Rect.fromLTRB(-4.6, -3.8, 4.6, 3.8);
        c
          ..drawRect(r.inflate(0.8), Paint()..color = const Color(0xFF8A6430))
          ..drawRect(r, Paint()..color = const Color(0xFF8FB6C8))
          ..drawPath(Path()..moveTo(-4.6, 3.8)..lineTo(-4.6, 1)..quadraticBezierTo(-1, -1.8, 4.6, 1.4)..lineTo(4.6, 3.8)..close(), Paint()..color = const Color(0xFF7FA653))
          ..drawCircle(const Offset(-2.4, -1.8), 1, Paint()..color = const Color(0xFFFFE6A8));
        final loch = Path()..moveTo(0.4, -2)..lineTo(3.6, -2)..lineTo(3.6, 1.4)..lineTo(2.6, 1.4)..arcToPoint(const Offset(1.4, 1.4), radius: const Radius.circular(0.7))..lineTo(0.4, 1.4)..close();
        c.drawPath(loch, Paint()..color = const Color(0xFF3A2620));
        gestrichelt(loch);
    }
  }

  // ------------------------------------------------------------------ Heute frei

  void _sprung(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final m = b.breit * 0.5;
    heran(c, m, schmal ? 1 : 1.12, () => _sprungNah(c, b, a, schmal, m));
  }

  void _sprungNah(Canvas c, Buehne b, Ankunftsstand a, bool schmal, double m) {
    final t = a.zeit, n = a.mal, dauer = 0.7 + n * 0.1, hoch = const [0.0, 6.0, 11.0, 21.0][math.min(n, 3)], z = n == 0 ? 1.0 : (a.seit / dauer).clamp(0.0, 1.0), y = 4 * hoch * z * (1 - z), landet = n == 0 ? 0.0 : stoss(a.seit - dauer, 0.3);
    final kracht = n >= 3 && a.seit > dauer ? math.exp(-(a.seit - dauer) * 4) : 0.0;
    c
      ..save()
      ..translate(0, 0.9 * kracht * math.sin(t * 60));
    Haus.buero(c, b, m, hell: 1);
    Haus.fenster(c, schmal ? Rect.fromLTRB(m - 29, -46, m - 14, -24) : Rect.fromLTRB(m - 58, -44, m - 38, -18), (c, r) {
      Haus.daecher(c, r, weiss: true);
      Haus.flocken(c, r, t);
    });
    if (!schmal) Haus.kalender(c, Offset(m - 27, -31), '5');
    final kx = schmal ? m + 19 : m + 36, raus = n >= 3 ? sanft(a.seit, dauer, dauer + 0.2) : 0.0;
    _kommode(c, Offset(kx, 0), (s, r) => raus * (0.35 + 0.65 * wuerfel(s * 5 + r * 3)));
    // Die Lampe pendelt, wenn der Hut sie trifft.
    final x = schmal ? m - 8 : m - 6, trifft = n >= 3 ? math.max(0.0, a.seit - dauer * 0.55) : 0.0, pendel = trifft > 0 ? 0.5 * math.sin(trifft * 6) * math.exp(-trifft * 0.7) : 0.0, ly = -b.hoch - 2.0, lang = b.hoch - (schmal ? 52 : 47.0);
    c
      ..save()
      ..translate(x + 3, ly)
      ..rotate(pendel);
    schein(c, Offset(0, lang + 3), 20, const Color(0xFFFFE2A0), 0.5);
    c
      ..drawLine(Offset.zero, Offset(0, lang), strich(const Color(0xFF3C2720), 0.5))
      ..drawPath(Path()..moveTo(-1.6, lang)..lineTo(1.6, lang)..lineTo(6, lang + 4)..lineTo(-6, lang + 4)..close(), Paint()..color = const Color(0xFF2F6A5A))
      ..drawCircle(Offset(0, lang + 4.2), 1.5, Paint()..color = const Color(0xFFFFF0C0));
    // Der Hut bleibt gleich oben.
    if (trifft > 0) _hut(c, Offset(0, lang - 0.4), 0.14);
    c.restore();
    // Der Schatten bleibt unten, der Rest nicht.
    c.drawOval(Rect.fromCenter(center: Offset(x + 1, 2.4), width: 15 - y * 0.3, height: 1.6), Paint()..color = const Color(0x59000000));
    c
      ..save()
      ..translate(x, 2 - y)
      ..scale(1 + 0.08 * landet, 1 - 0.1 * landet);
    final arme = n == 0 ? 0.0 : (z < 1 ? 1.0 : 1 - sanft(a.seit, dauer + 0.2, dauer + 0.7)), ohne = trifft > 0;
    void brief(Canvas c) => c
      ..save()
      ..rotate(-0.2)
      ..drawRect(const Rect.fromLTRB(-2, -3.4, 2.4, 1), Paint()..color = _papier)
      ..drawLine(const Offset(-1.3, -2.2), const Offset(1.7, -2.2), strich(_tinte, 0.3))
      ..drawLine(const Offset(-1.3, -1.2), const Offset(1.2, -1.2), strich(_tinte, 0.3))
      ..restore();
    _du.male(
      c,
      weg: z < 1 && n > 0 ? 3.2 : 0,
      tempo: z < 1 && n > 0 ? 0.9 : 0,
      licht: 1,
      zeit: t,
      nickt: -0.16 * arme,
      hand: Offset.lerp(const Offset(5.4, -15.4), Offset(5.6, -28 + math.sin(t * 16) * 0.8), arme),
      andere: Offset.lerp(const Offset(0.6, -10.4), Offset(-5.6, -27 - math.sin(t * 16) * 0.8), arme),
      inDerHand: brief,
      hutDafuer: ohne ? (_) {} : null,
    );
    c.restore();
    if (n >= 1 && n < 3) blase(c, Offset(x + 5, (schmal ? -29 : -28) - y), l.ankunft_zb_gewonnen, stoss(a.seit, 1.3) > 0 ? math.min(1, stoss(a.seit, 1.3) * 3) : 0, gross: n == 1 ? 3 : 3.8, links: schmal);
    if (n >= 3) {
      for (var i = 0; i < 46; i++) {
        final q = a.seit - 0.15 * wuerfel(i), w = -math.pi / 2 + (wuerfel(i + 60) - 0.5) * 2.2, v = 18 + 26 * wuerfel(i + 120);
        if (q <= 0) continue;
        final p = Offset(x + math.cos(w) * v * (1 - math.exp(-q * 1.6)) + math.sin(q * 4 + i) * 1.2, math.min(6.0 * wuerfel(i + 9), -26 + math.sin(w) * v * (1 - math.exp(-q * 1.8)) + 7 * q * q));
        c
          ..save()
          ..translate(p.dx, p.dy)
          ..rotate(q * 5 + i)
          ..drawRect(const Rect.fromLTRB(-0.8, -0.45, 0.8, 0.45), Paint()..color = const [_rot, Haus.messing, Color(0xFF3F6A86), _papier, Color(0xFF7FA653)][i % 5])
          ..restore();
      }
    }
    c.restore();
  }

  void _hut(Canvas c, Offset o, double winkel) {
    final f = Color(int.parse('FF${look.coat.replaceFirst('#', '')}', radix: 16));
    final h = mische(f, Colors.black, 0.35);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..drawPath(Path()..moveTo(-2.7, 0)..lineTo(-2.3, -3)..quadraticBezierTo(0, -4, 2.3, -3)..lineTo(2.7, 0)..close(), Paint()..color = h)
      ..drawRect(const Rect.fromLTRB(-2.7, -1.1, 2.7, -0.1), Paint()..color = mische(h, Colors.black, 0.4))
      ..drawRRect(RRect.fromLTRBR(-4.9, -0.3, 4.9, 0.7, const Radius.circular(0.5)), Paint()..color = h)
      ..restore();
  }

  // ------------------------------------------------------------------ Ein Satz, weil es regnet

  void _satz(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final m = b.breit * 0.5;
    heran(c, m, schmal ? 1 : 1.15, () => _satzNah(c, b, a, schmal, m));
  }

  void _satzNah(Canvas c, Buehne b, Ankunftsstand a, bool schmal, double m) {
    final t = a.zeit, w = a.weit, fertig = a.fertigHer(_zettel);
    Haus.buero(c, b, m, hell: 0.62);
    // Oktober vor dem Fenster.
    final f = schmal ? Rect.fromLTRB(m - 28, -36, m + 2, -14.6) : Rect.fromLTRB(m - 12, -50, m + 22, -18);
    Haus.fenster(c, f, (c, r) {
      verlauf(c, r, const [Color(0xFF5C6C7E), Color(0xFF93A0AA)]);
      for (var i = 0; i < 8; i++) {
        final x = r.left - 2 + i * 5.4, h = 8 + 8 * wuerfel(i + 3);
        c
          ..drawRect(Rect.fromLTRB(x, r.bottom - h, x + 5.2, r.bottom), Paint()..color = const Color(0xFF6E6A72))
          ..drawPath(Path()..moveTo(x - 0.4, r.bottom - h)..lineTo(x + 2.6, r.bottom - h - 3)..lineTo(x + 5.6, r.bottom - h)..close(), Paint()..color = const Color(0xFF6A4644));
      }
      final p = Path();
      for (var i = 0; i < 46; i++) {
        final y = r.top + (wuerfel(i) * r.height + t * (34 + 12 * wuerfel(i + 7))) % r.height, x = r.left + wuerfel(i + 90) * r.width;
        p
          ..moveTo(x, y)
          ..lineTo(x - 0.7, y + 3);
      }
      c.drawPath(p, strich(const Color(0x99DCE8F0), 0.3));
      // Drei Tropfen laufen um die Wette.
      for (var i = 0; i < 3; i++) {
        final q = (t * (0.09 + 0.03 * i) + i * 0.3) % 1, x = r.left + r.width * (0.16 + 0.2 * i);
        c
          ..drawLine(Offset(x, r.top), Offset(x + math.sin(q * 9) * 0.5, r.top + r.height * q), strich(const Color(0x33FFFFFF), 0.5))
          ..drawOval(Rect.fromCenter(center: Offset(x + math.sin(q * 9) * 0.5, r.top + r.height * q), width: 1.2, height: 1.8), Paint()..color = const Color(0xB3EAF4FA));
      }
    });
    final x = schmal ? m + 15 : m + 24, tl = x - (schmal ? 38 : 40), tr = x - 3.4, kx = x - (schmal ? 25 : 27);
    Haus.stuhl(c, x, links: true);
    // Neun Pralinen, ein Satz. Beides geht auf.
    const zahl = 9;
    final weg = math.min(zahl, (w * (zahl + 0.4)).floor()), kaut = w > 0 && fertig < 0 ? (w * (zahl + 0.4)) % 1 : 1.0;
    c
      ..save()
      ..translate(x, 0.8)
      ..scale(-1, 1);
    final schreibt = w > 0 && fertig < 0, hand = Offset(12.6 + 0.8 * math.sin(w * 60), -14.6 + 0.4 * math.sin(w * 97));
    _du.sitze(
      c,
      licht: 0.95,
      zeit: t,
      nickt: schreibt ? 0.2 + 0.05 * math.sin(t * 9) : (fertig > 0 ? -0.1 * sanft(fertig, 0.3, 0.8) : 0.14),
      hand: hand,
      andere: Offset.lerp(const Offset(17, -14), const Offset(5, -22.6), kaut < 0.4 ? sanft(kaut, 0.05, 0.3) : 1 - sanft(kaut, 0.6, 0.9))!,
      inDerHand: (c) => c
        ..drawLine(const Offset(0.4, 0.6), const Offset(-2.4, -6), strich(const Color(0xFFE9DDC4), 0.8))
        ..drawPath(Path()..moveTo(-1.2, -3)..quadraticBezierTo(-5.4, -6, -3.4, -10)..quadraticBezierTo(-0.6, -7, -1, -3.4)..close(), Paint()..color = const Color(0xFFF4F0E4)),
      inDerAnderen: kaut < 0.45 && schreibt ? (c) => c.drawCircle(const Offset(0.6, -0.6), 1, Paint()..color = _kakao) : null,
    );
    c.restore();
    Haus.tisch(c, tl, tr);
    // Der Zettel auf dem Tisch und die Schachtel daneben.
    c.drawPath(Path()..moveTo(x - 15.6, -11.7)..lineTo(x - 8.6, -11.7)..lineTo(x - 9.4, -12.3)..lineTo(x - 14.8, -12.3)..close(), Paint()..color = _papier);
    _offen(c, Offset(kx, -11.6), zahl - weg, schmal ? 1 : 1.05);
    // Derselbe Zettel, groß genug zum Mitlesen.
    final zw = schmal ? 54.0 : 52.0, zh = schmal ? 24.0 : 29.0, z = Offset(schmal ? m : m - 42, schmal ? -52 : -38), da = sanft(a.her(_zettel), 0.3, 0.9);
    c
      ..save()
      ..translate(z.dx, z.dy + 4 * (1 - da))
      ..rotate(-0.035)
      ..drawRect(Rect.fromCenter(center: const Offset(0.7, 1), width: zw, height: zh), Paint()..color = const Color(0x59000000))
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: zw, height: zh), Paint()..color = _papier)
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: zw - 2.4, height: zh - 2.4), strich(_rot, 0.35));
    schreibe(c, zitat(_zettel), Offset(0, -zh * 0.24), gross: schmal ? 3.2 : 3.5, farbe: _tinte, breite: zw - 7);
    // Was da steht, liest später jemand anderes.
    for (var r = 0; r < 3; r++) {
      final y = zh * (0.06 + 0.15 * r), von = -zw * 0.42, bis = von + zw * 0.84 * (r == 2 ? 0.62 : 1), an = (w * 3 - r).clamp(0.0, 1.0);
      c.drawLine(Offset(von, y + 1.3), Offset(zw * 0.42, y + 1.3), strich(const Color(0x338C6A4A), 0.25));
      if (an <= 0) continue;
      final p = Path()..moveTo(von, y);
      for (var s = von; s <= von + (bis - von) * an; s += 0.5) {
        final wort = math.sin(s * 0.52 + r * 2) > -0.86;
        final h = y - (wort ? (0.5 + 0.9 * wuerfel((s * 2).floor() + r * 60)) * math.sin(s * 3.6).abs() : 0);
        wort ? p.lineTo(s, h) : p.moveTo(s, y);
      }
      c.drawPath(p, strich(const Color(0xFF2F3E6A), 0.45));
      if (an < 1) c.drawCircle(Offset(von + (bis - von) * an, y - 0.3), 0.5, Paint()..color = const Color(0xFF2F3E6A));
    }
    c.restore();
  }

  /// Die offene Schachtel von der Seite, Mitte unten in [o], mit [voll] Pralinen.
  void _offen(Canvas c, Offset o, int voll, double g) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      // Der Deckel lehnt dahinter.
      ..drawPath(Path()..moveTo(-8, -2.4)..lineTo(-6.8, -10.8)..lineTo(6.8, -10.8)..lineTo(8, -2.4)..close(), Paint()..color = _rot)
      ..drawPath(Path()..moveTo(-7, -3)..lineTo(-6, -10)..lineTo(6, -10)..lineTo(7, -3)..close(), strich(Haus.messing, 0.35))
      ..drawOval(Rect.fromCenter(center: const Offset(0, -6.8), width: 8.4, height: 4), Paint()..color = _papier);
    schreibe(c, 'H & S', const Offset(0, -6.8), gross: 2.5, farbe: _rot, stil: _titel);
    for (var i = 0; i < voll; i++) {
      final hinten = i < 5, p = Offset(hinten ? -6 + i * 3.0 : -4.5 + (i - 5) * 3.0, hinten ? -3.8 : -3.1);
      c
        ..drawOval(Rect.fromCenter(center: p, width: 2.7, height: 2.3), Paint()..color = const [_kakao, Color(0xFF4A2A1C), Color(0xFFC99A6A)][i % 3])
        ..drawCircle(p + const Offset(0, -0.8), 0.5, Paint()..color = i.isEven ? const Color(0xFFE9A7B4) : _papier);
    }
    c
      ..drawRect(const Rect.fromLTRB(-8, -2.6, 8, 0), Paint()..color = _rot)
      ..drawRect(const Rect.fromLTRB(-8, -2.6, 8, -2), Paint()..color = const Color(0xFFC4505A))
      ..drawRect(const Rect.fromLTRB(-0.6, -2.6, 0.6, 0), Paint()..color = Haus.messing)
      ..restore();
  }

  // ------------------------------------------------------------------ Die Fabrik

  /// Himmel, Fabrik und Tor. Das Tor steht mit der Mitte in [x].
  void _fabrik(Canvas c, Buehne b, double x, double t, {double winkt = 0}) {
    verlauf(c, Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 2), const [Color(0xFF8496AC), Color(0xFFB4C0CC), Color(0xFFE2E2DE)]);
    Jahr.zeile(c, b, 70 - x, hoch: 26, saat: 21, fern: 0.55, dunst: const Color(0xFFC3CDD6), schnee: 1, licht: 0.4);
    // Der Schornstein raucht Kringel.
    for (var i = 0; i < 7; i++) {
      final v = (t * 0.09 + i / 7) % 1, p = Offset(x + 25 - 26 * v + 2 * math.sin(v * 7 + i), -55 - 22 * v);
      c.drawCircle(p, 2 + 6 * v, Paint()..color = const Color(0xFFB98E6C).withValues(alpha: 0.42 * (1 - v)));
    }
    c
      ..drawPath(Path()..moveTo(x + 22, -30)..lineTo(x + 23, -54)..lineTo(x + 27, -54)..lineTo(x + 28, -30)..close(), Paint()..color = const Color(0xFF7C4236))
      ..drawRect(Rect.fromLTRB(x + 22.2, -55, x + 27.8, -53), Paint()..color = _flocke)
      ..drawRect(Rect.fromLTRB(x - 27, -33, x + 34, 0), Paint()..color = const Color(0xFFA25E4C))
      ..drawPath(Path()..moveTo(x - 29, -32.6)..lineTo(x - 22, -40)..lineTo(x + 30, -40)..lineTo(x + 36, -32.6)..close(), Paint()..color = _flocke);
    // Der Giebel in der Mitte, und dahinter steht jemand und winkt. Er glaubt, man bemerkt es nicht.
    c
      ..drawRect(Rect.fromLTRB(x - 8, -40, x + 8, -28), Paint()..color = const Color(0xFFA25E4C))
      ..drawPath(Path()..moveTo(x - 10, -39)..lineTo(x, -48)..lineTo(x + 10, -39)..close(), Paint()..color = _flocke)
      ..drawPath(Path()..moveTo(x - 6.6, -39)..lineTo(x, -45)..lineTo(x + 6.6, -39)..close(), Paint()..color = const Color(0xFFA25E4C));
    final f = Rect.fromLTRB(x - 3.6, -38.6, x + 3.6, -31);
    c
      ..drawRect(f.inflate(0.7), Paint()..color = _papier)
      ..drawRect(f, Paint()..color = _warm)
      ..save()
      ..clipRect(f)
      ..drawOval(Rect.fromCenter(center: Offset(x - 0.6, -29.6), width: 6, height: 5.6), Paint()..color = const Color(0xFFF2EDE2))
      ..drawLine(Offset(x + 1.2, -31), Offset(x + 2.2 + 0.7 * math.sin(t * 7) * winkt, -35.4), strich(const Color(0xFFF2EDE2), 1))
      ..drawCircle(Offset(x + 2.2 + 0.7 * math.sin(t * 7) * winkt, -35.8), 0.7, Paint()..color = const Color(0xFFE8B99A))
      ..drawCircle(Offset(x - 0.6, -34.2), 1.8, Paint()..color = const Color(0xFFE8B99A))
      ..drawArc(Rect.fromCircle(center: Offset(x - 0.6, -34.2), radius: 1.7), 0.1, math.pi - 0.2, false, strich(const Color(0xFFFFFFFF), 0.9))
      ..restore()
      ..drawLine(Offset(x, f.top), Offset(x, f.bottom), strich(_papier, 0.35));
    for (var i = 0; i < 6; i++) {
      final fx = x - 23.6 + i * 9.4 + (i > 2 ? 3 : 0);
      if ((fx + 2.4 - x).abs() < 8) continue;
      for (final y in const [-28.0, -17.0]) {
        c
          ..drawRRect(RRect.fromLTRBAndCorners(fx, y, fx + 4.8, y + 7.6, topLeft: const Radius.circular(2.4), topRight: const Radius.circular(2.4)), Paint()..color = _warm)
          ..drawLine(Offset(fx + 2.4, y), Offset(fx + 2.4, y + 7.6), strich(const Color(0xFF6A3B34), 0.35))
          ..drawLine(Offset(fx, y + 3.6), Offset(fx + 4.8, y + 3.6), strich(const Color(0xFF6A3B34), 0.35))
          ..drawRect(Rect.fromLTRB(fx - 0.5, y + 7.4, fx + 5.3, y + 8.3), Paint()..color = _flocke);
      }
    }
    Winter.boden(c, b, 20);
    _gitter(c, x, b);
  }

  void _gitter(Canvas c, double x, Buehne b) {
    // Mauer links und rechts, mit Hauben aus Schnee.
    void mauer(double l, double r) {
      c.drawRect(Rect.fromLTRB(l, -13, r, 1.6), Paint()..color = _ziegel);
      for (var y = 0; y < 5; y++) {
        for (var k = l - (y.isOdd ? 2.4 : 0); k < r; k += 4.8) {
          c.drawRect(Rect.fromLTRB(math.max(l, k), -12.6 + y * 2.8, math.min(r, k + 4.4), -10.2 + y * 2.8), strich(const Color(0xFF733A30), 0.25));
        }
      }
      c.drawRRect(RRect.fromLTRBR(l - 0.4, -15, r + 0.4, -12.4, const Radius.circular(1.2)), Paint()..color = _flocke);
    }

    mauer(-61, x - 14);
    mauer(x + 14, b.breit + 61);
    // Der Bogen mit dem Namen.
    c
      ..drawPath(Path()..moveTo(x - 12, -24)..quadraticBezierTo(x, -35, x + 12, -24), strich(_eisen, 1))
      ..drawPath(Path()..moveTo(x - 12, -21)..quadraticBezierTo(x, -30, x + 12, -21), strich(_eisen, 0.7))
      ..drawPath(Path()..moveTo(x - 11, -24.6)..quadraticBezierTo(x, -36.6, x + 11, -24.6)..quadraticBezierTo(x, -34.4, x - 11, -24.6)..close(), Paint()..color = _flocke);
    const name = 'HIMMELREICH';
    for (var i = 0; i < name.length; i++) {
      final q = 0.13 + 0.74 * (i + 0.5) / name.length, p = Offset(x - 12 + 24 * q, -22.4 - 20 * q * (1 - q));
      schreibe(c, name[i], p, gross: 2.7, farbe: const Color(0xFFE2B765), stil: _titel, winkel: (q - 0.5) * 1.1);
    }
    // Zwei Flügel aus Stäben, mit je einem Herz aus Schmiedeeisen, das auch eine Kakaobohne sein kann.
    for (final v in const [-1.0, 1.0]) {
      for (var i = 0; i < 6; i++) {
        final sx = x + v * (0.8 + i * 2);
        c
          ..drawLine(Offset(sx, 1.2), Offset(sx, -18 - 1.6 * (5 - i) * 0.4), strich(_eisen, 0.6))
          ..drawPath(Path()..moveTo(sx - 0.7, -18 - 0.64 * (5 - i))..lineTo(sx, -20 - 0.64 * (5 - i))..lineTo(sx + 0.7, -18 - 0.64 * (5 - i))..close(), Paint()..color = _eisen);
      }
      c
        ..drawLine(Offset(x + v * 0.6, -3), Offset(x + v * 11.4, -3), strich(_eisen, 0.9))
        ..drawLine(Offset(x + v * 0.6, -15), Offset(x + v * 11.4, -15), strich(_eisen, 0.9))
        ..drawOval(Rect.fromCenter(center: Offset(x + v * 6, -9), width: 5.4, height: 7.4), Paint()..color = const Color(0xFF7C5A2E))
        ..drawPath(Path()..moveTo(x + v * 6, -12.4)..quadraticBezierTo(x + v * 6 + 1.4, -9, x + v * 6, -5.6), strich(const Color(0xFFE2B765), 0.5))
        ..drawRect(Rect.fromLTRB(x + v * 13 - 1.9, -23, x + v * 13 + 1.9, 1.8), Paint()..color = _ziegel)
        ..drawRect(Rect.fromLTRB(x + v * 13 - 2.6, -24, x + v * 13 + 2.6, -22.4), Paint()..color = const Color(0xFFD9CBB0))
        ..drawPath(Path()..moveTo(x + v * 13 - 2.8, -23.8)..quadraticBezierTo(x + v * 13, -28.4, x + v * 13 + 2.8, -23.8)..close(), Paint()..color = _flocke);
    }
  }

  // ------------------------------------------------------------------ Der Nase nach

  void _strasse(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, w = a.weit, m = b.breit * 0.5, fertig = a.fertigHer(_duft), weite = schmal ? 26.0 : 62.0;
    // Auf dem Handy fährt die Straße mit, am PC sieht man sie ganz.
    final tor = schmal ? m + 58 - 42 * sanft(w, 0.1, 1) : m + 34, x = (schmal ? m - 20 : m - 50) + weite * (schmal ? 0.35 : 0.8) * sanft(w, 0.14, 1);
    _fabrik(c, b, tor, t);
    final hebt = 7.5 * sanft(w, 0.08, 0.3) * (fertig < 0 ? 1 : 1 - sanft(fertig, 0, 0.28)), plumps = fertig < 0 ? 0.0 : stoss(fertig - 0.24, 0.3), nase = Offset(x + 6.4, -24.5 - hebt);
    // Der Duft: vier Bänder, die sich vom Tor bis zur Nase kringeln.
    final da = sanft(a.her(_duft), 0.2, 1.2), hin = 0.5 + 0.5 * sanft(w, 0, 0.12);
    for (var i = 0; i < 4; i++) {
      final p = Path(), von = Offset(tor + 1, -14.0 - i * 4), bis = Offset.lerp(Offset(tor - 16, -20.0 - i * 3), nase, hin)!, rest = fertig < 0 ? 1.0 : 1 - sanft(fertig, 0.2, 1);
      for (var s = 0; s <= 40; s++) {
        final q = s / 40, eng = math.sin(q * math.pi), o = Offset.lerp(von, bis, q)! + Offset(0, (3.4 + i * 0.7) * eng * math.sin(q * 9 - t * 3.2 + i * 1.4) + (i - 1.5) * 3 * (1 - q) * eng);
        s == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      final f = const [Color(0xFF7A4A2C), Color(0xFFB07A4E), Color(0xFF8E5A38), Color(0xFFD0A074)][i];
      c.drawPath(p, strich(f.withValues(alpha: 0.6 * da * rest), 1.9 - i * 0.25));
    }
    final sx = 14 - hebt * 0.6;
    c.drawOval(Rect.fromCenter(center: Offset(x + 1, 3.4), width: sx, height: 1.6), Paint()..color = const Color(0x40203050));
    c
      ..save()
      ..translate(x, 3 - hebt + 0.5 * math.sin(t * 3) * math.min(1, hebt / 4))
      ..scale(1 + 0.06 * plumps, 1 - 0.09 * plumps);
    final schwebt = math.min(1.0, hebt / 7.5);
    _draussen.male(c, weg: t * 5 * schwebt, tempo: 0.35 * schwebt, licht: 0.95, zeit: t, nickt: -0.22 * schwebt, beugt: 0.34 * schwebt, augenZu: schwebt > 0.3, hand: Offset.lerp(const Offset(0.6, -10.2), const Offset(-4.6, -14.6), schwebt), andere: Offset.lerp(const Offset(0.6, -10.4), const Offset(-5.4, -17), schwebt));
    c.restore();
    if (fertig > 0.24) {
      for (var i = 0; i < 12; i++) {
        final q = fertig - 0.24, v = i.isEven ? 1.0 : -1.0;
        if (q < 0.7) c.drawCircle(Offset(x + 1 + v * (4 + q * (10 + 8 * wuerfel(i))), 2.4 - 14 * q * (0.7 - q) * (1 + wuerfel(i + 4))), 0.9, Paint()..color = _flocke.withValues(alpha: 1 - q / 0.7));
      }
    }
    schnee(c, b, t, flocken: schmal ? 90 : 170, wind: -5, tempo: 10);
    // Sogar der Schnee.
    schnee(c, b, t + 31, flocken: schmal ? 26 : 44, wind: -5, tempo: 9, farbe: const Color(0xE69A6A46));
  }

  // ------------------------------------------------------------------ Man soll eine Schachtel nie wegwerfen

  void _tor(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final m = b.breit * 0.5;
    heran(c, m, schmal ? 1 : 1.2, () => _torNah(c, b, a, schmal, m));
  }

  void _torNah(Canvas c, Buehne b, Ankunftsstand a, bool schmal, double m) {
    final t = a.zeit, n = a.mal, tor = schmal ? m + 9 : m + 8, x = schmal ? m - 17 : m - 24, bx = schmal ? m + 11 : m + 25;
    double seit(int k) => n < k ? 0 : (n == k ? a.seit : 9);
    _fabrik(c, b, tor, t, winkt: 1);
    // Der Schneehaufen am Tor. Er hat zwei Laternen, und wenn es lange genug schneit, macht er die Augen auf.
    final auf = sanft(seit(3), 1.4, 1.75), blinzelt = n >= 2 && seit(2) > 0.9 && (t * 0.5) % 1 > 0.1 ? 1.0 : 0.0;
    void laterne(Canvas c) {
      schein(c, const Offset(0, 4), 10, const Color(0xFFFFC766), 0.6 + 0.08 * math.sin(t * 7));
      c
        ..drawArc(const Rect.fromLTRB(-1.4, -0.8, 1.4, 2.4), math.pi, math.pi, false, strich(_eisen, 0.4))
        ..drawPath(Path()..moveTo(-1.9, 2)..lineTo(1.9, 2)..lineTo(1.2, 0.8)..lineTo(-1.2, 0.8)..close(), Paint()..color = _eisen)
        ..drawRect(const Rect.fromLTRB(-1.6, 2, 1.6, 6), Paint()..color = const Color(0xFFFFE2A0))
        ..drawRect(const Rect.fromLTRB(-1.6, 2, 1.6, 6), strich(_eisen, 0.4))
        ..drawOval(const Rect.fromLTRB(-0.6, 3, 0.6, 5.2), Paint()..color = const Color(0xFFFFFFFF))
        ..drawRect(const Rect.fromLTRB(-1.9, 5.8, 1.9, 6.8), Paint()..color = _eisen);
    }

    if (auf > 0) {
      final gruss = sanft(seit(3), 1.9, 2.3);
      _balduin.male(
        c,
        Offset(bx, 3.4),
        zeit: t,
        links: true,
        nickt: 0.1 * stoss(seit(3) - 2.2, 0.6),
        hand: Offset(6.6, -13.6 - 4 * gruss),
        andere: const Offset(-4.6, -12),
        inDerHand: laterne,
        inDerAnderen: laterne,
        amKopf: (c) => c.drawPath(Path()..moveTo(0.4, 1.2)..quadraticBezierTo(2.4, 0.2, 4.4, 1.4)..quadraticBezierTo(2.8, 2.6, 0.4, 1.9)..close(), Paint()..color = const Color(0xFFA39E96)),
      );
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset(bx - 1.6, -17 + i * 2.6), 0.42, Paint()..color = Haus.messing);
      }
    }
    _haufen(c, Offset(bx, 3.6), auf, seit(3) - 1.4, t, blinzelt, laterne);

    // Taschen leer, Schachtel leer. Aber sie passt.
    final klopft = n == 1 ? stoss(seit(1) % 0.4, 0.4) * (seit(1) < 1.2 ? 1 : 0) : 0.0, holt = sanft(seit(2), 0, 0.4), deckel = sanft(seit(2), 0.5, 0.85), setzt = sanft(seit(3), 0, 0.55);
    c
      ..save()
      ..translate(x, 3);
    final mitte = Offset.lerp(const Offset(8.2, -15.6), const Offset(1, -29.4), setzt)!;
    void kiste() {
      c
        ..save()
        ..translate(mitte.dx, mitte.dy)
        ..scale(0.72 * holt)
        ..rotate(-0.05 + 0.03 * math.sin(t * 2));
      if (setzt < 0.5) {
        // Offen und leer: Rüschenpapier, ein Krümel und gleich ein bisschen Schnee.
        c
          ..save()
          ..translate(-7.6, -2.6)
          ..rotate(-1.9 * deckel)
          ..drawRect(const Rect.fromLTRB(0, -1.8, 15.2, 0), Paint()..color = const Color(0xFF7E1F2A))
          ..restore();
        if (deckel > 0.5) {
          c
            ..drawOval(const Rect.fromLTRB(-7, -3.4, 7, -1.8), Paint()..color = const Color(0xFFF1E6D2))
            ..drawCircle(const Offset(2.4, -2.8), 0.5, Paint()..color = _kakao);
          final faellt = (seit(2) - 0.9).clamp(0.0, 9.0), y = -16 + 11 * faellt;
          if (y < -2.6) c.drawCircle(Offset(-2 + math.sin(faellt * 6), y), 0.9, Paint()..color = Colors.white);
        }
        c
          ..drawRect(const Rect.fromLTRB(-7.6, -2.6, 7.6, 2.4), Paint()..color = _rot)
          ..drawRect(const Rect.fromLTRB(-0.7, -2.6, 0.7, 2.4), Paint()..color = Haus.messing);
      } else {
        // Umgedreht: ein Dach.
        final liegt = 2.6 * sanft(seit(3), 0.6, 4);
        c
          ..drawPath(Path()..moveTo(-8, -2.2)..quadraticBezierTo(-6, -2.8 - liegt * 1.3, 0, -2.8 - liegt * 1.6)..quadraticBezierTo(6, -2.8 - liegt * 1.3, 8, -2.2)..close(), Paint()..color = _flocke)
          ..drawRect(const Rect.fromLTRB(-7.6, -2.4, 7.6, 2.6), Paint()..color = _rot)
          ..drawRect(const Rect.fromLTRB(-0.7, -2.4, 0.7, 2.6), Paint()..color = Haus.messing)
          ..drawRect(const Rect.fromLTRB(-8, 1.8, 8, 2.8), Paint()..color = const Color(0xFF7E1F2A));
      }
      c.restore();
    }

    final haelt = Offset.lerp(const Offset(6.4, -14.6), Offset(4.4, -23 - 1.4 * (1 - sanft(seit(3), 1.6, 2))), setzt)!, ruhig = sanft(seit(3), 0.9, 1.3);
    _draussen.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.95,
      zeit: t,
      nickt: n == 1 ? 0.24 : (n == 2 ? 0.2 : 0),
      hand: holt > 0 ? Offset.lerp(haelt, const Offset(0.6, -10.2), ruhig) : Offset(3.4 - 2 * klopft, -12.4 + klopft),
      andere: holt > 0 ? Offset.lerp(Offset.lerp(const Offset(9.4, -14), const Offset(-2.4, -26), setzt), const Offset(0.6, -10.4), ruhig) : Offset(-3.6 + 2 * klopft, -12.6 + klopft),
      ohneHut: setzt > 0.5,
    );
    if (holt > 0) kiste();
    c.restore();
    if (n == 1) blase(c, Offset(x + 3, -28), l.ankunft_zb_notizbuch, sanft(seit(1), 0.8, 1.1), gross: 3.2);
    if (n >= 3) blase(c, Offset(bx - 3, -29), l.ankunft_zb_gruessgott, sanft(seit(3), 2.2, 2.5), gross: schmal ? 3.1 : 3.4, links: true);
    schnee(c, b, t, flocken: schmal ? 110 : 190, wind: -3, tempo: 9);
  }

  /// Eingeschneit von der Mütze bis zu den Stiefeln, Mitte unten im Nullpunkt.
  static final _schneemann = Path()
    ..moveTo(-10, 0.6)
    ..cubicTo(-10, -2.4, -7.6, -3, -7.2, -5)
    ..cubicTo(-6.6, -9, -8.2, -13, -6, -16)
    ..cubicTo(-5.4, -17.4, -4.6, -17.6, -3.8, -18)
    ..cubicTo(-5.4, -21, -4.6, -24.6, -2.6, -25.6)
    ..cubicTo(-1, -27.8, 2.2, -27.4, 3.4, -25.2)
    ..cubicTo(4.8, -23.6, 5, -20.6, 3.8, -18)
    ..cubicTo(6, -17.4, 7, -15.4, 7, -13)
    ..cubicTo(7.4, -10, 6.8, -7.4, 7.8, -5)
    ..cubicTo(8.4, -3, 10.4, -2.4, 10.6, 0.6)
    ..close();

  /// Ein Haufen Schnee in Menschengröße. [auf] lässt ihn zusammenfallen, [seit] Sekunden ist das her.
  void _haufen(Canvas c, Offset o, double auf, double seit, double t, double blinzelt, void Function(Canvas c) laterne) {
    if (auf < 1) {
      final h = 25.0 * (1 - auf);
      if (auf <= 0) {
        for (final v in const [-8.2, 8.4]) {
          c
            ..save()
            ..translate(o.dx + v, o.dy - 14);
          laterne(c);
          c.restore();
        }
      }
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(1 + 0.3 * auf, h / 25)
        ..drawPath(_schneemann, Paint()..color = const Color(0xFFCBD6E4))
        ..clipPath(_schneemann)
        ..drawPath(_schneemann.shift(const Offset(-2.4, -0.8)), Paint()..color = _flocke)
        ..restore();
      // Zwei Augen, ganz kurz.
      if (blinzelt > 0 && auf <= 0) {
        for (final v in const [-3.0, -0.6]) {
          c
            ..drawOval(Rect.fromCenter(center: Offset(o.dx + v, o.dy - 20), width: 1.7, height: 2.1), Paint()..color = Colors.white)
            ..drawCircle(Offset(o.dx + v - 0.3, o.dy - 19.9), 0.55, Paint()..color = _eisen)
            ..drawArc(Rect.fromCenter(center: Offset(o.dx + v, o.dy - 20), width: 1.8, height: 2.2), math.pi, math.pi, false, strich(const Color(0xFF8FA0B8), 0.35));
        }
      }
    }
    if (seit > 0) {
      // Was herunterkam, liegt jetzt um seine Stiefel.
      final g = sanft(seit, 0.1, 0.5);
      c.drawPath(Path()..moveTo(o.dx - 11 * g, o.dy + 1)..quadraticBezierTo(o.dx - 6, o.dy - 3.4 * g, o.dx, o.dy - 2 * g)..quadraticBezierTo(o.dx + 6, o.dy - 3.8 * g, o.dx + 11 * g, o.dy + 1)..close(), Paint()..color = _flocke);
      for (var i = 0; i < 18; i++) {
        final v = (wuerfel(i) - 0.5) * 26, q = seit;
        if (q < 0.9) c.drawCircle(Offset(o.dx + v * q * 1.4, o.dy - 6 - 20 * wuerfel(i + 30) - 10 * q + 40 * q * q), 0.6 + 0.8 * wuerfel(i + 60), Paint()..color = _flocke.withValues(alpha: 1 - q / 0.9));
      }
    }
  }
}
