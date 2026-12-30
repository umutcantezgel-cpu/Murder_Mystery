import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Das rote Siegel, April 1927: Eidechsen auf Zehenspitzen, ein Prospekt auf einem Berliner Schreibtisch, sechs Tonnen
/// Sand und eine Tür im Fels, zu der man auf keinen Fall hinsehen will.
class AnkunftSiegel extends Ankunftsbild {
  AnkunftSiegel(super.look);

  static const _hitze = 0, _berlin = 1, _prospekt = 2, _sieben = 3, _brand = 4, _tuer = 5;

  @override
  List<String> get atmo => const ['atmo_wueste', 'atmo_regen', 'atmo_regen', 'atmo_grabung', 'atmo_grabung', 'atmo_wueste'];

  @override
  late final List<Augenblick> ablauf = [
    const Augenblick(zeile: 0, nach: 0.9, schnitt: true),
    Augenblick(zeile: 1, nach: 0.4, klang: () => Klang.instanz.spiele('ding_buch', laut: 0.5)),
    Augenblick(
      zeile: 2,
      nach: 1.2,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_sg_prospekt, Icons.menu_book_rounded, mal: 1, klang: (_) => Klang.instanz.spiele('zettel', varianten: 3, laut: 0.8)),
    ),
    Augenblick(
      zeile: 3,
      nach: 1.6,
      tat: Tat.wischen((l) => l.ankunft_sg_sieben, Icons.grain_rounded, mal: 4, hin: const Rect.fromLTRB(0.38, 0.4, 0.68, 0.5), klang: (n) {
        if (n == 20) {
          Klang.instanz.spiele('muenze', varianten: 3, laut: 0.7);
        } else if (n.isEven) {
          Klang.instanz.spiele('schritt_sand', varianten: 5, laut: 0.6, spuerbar: false);
        }
      }),
    ),
    Augenblick(zeile: 4, nach: 0.6, klang: () => Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.25, tonhoehe: 1.7)),
    Augenblick(
      zeile: 5,
      nach: 1.6,
      tat: Tat.tippen((l) => l.ankunft_sg_wegsehen, Icons.visibility_off_outlined, mal: 1, ab: 2.2, klang: (_) => Klang.instanz.spiele('ding_tasse', varianten: 2, laut: 0.7)),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _leute = [
    for (final (c, h, f, k) in const [('#c9b48a', 'fedora', '#6b5a48', 'suit'), ('#a8643f', 'cloche', '#3b2a22', 'dress'), ('#7d8a5c', 'cap', '#1f1a18', 'suit')]) Fussgaenger(LookDef(coat: c, hat: h, hair: f, outfit: k), karton: false, schal: false),
  ];

  static final _fels = aufnahme(_maleFels);

  /// Tageszeit: 0 greller Nachmittag, 1 Abendrot, 2 Nacht.
  static double _stunde(Ankunftsstand a) => switch (a.i) {
    <= _prospekt => 0,
    _sieben => 0.45 * a.weit,
    _brand => 0.45 + 0.55 * sanft(a.her(_brand), 0, 3.5),
    _ => 1 + sanft(a.her(_tuer), 0.2, 4.5),
  };

  static Color _zeitig(double h, Color tag, Color abend, Color nacht) => h < 1 ? mische(tag, abend, h) : mische(abend, nacht, h - 1);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) => switch (a.i) {
    _berlin || _prospekt => _maleBerlin(c, s, a),
    _ => _maleTal(c, s, a),
  };

  // ------------------------------------------------------------------ Das Tal

  void _maleTal(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 80), t = a.zeit, h = _stunde(a), nacht = (h - 1).clamp(0.0, 1.0);
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), [
      _zeitig(h, const Color(0xFF5BB4CF), const Color(0xFF5A4A82), const Color(0xFF0B1030)),
      _zeitig(h, const Color(0xFFA9DCDA), const Color(0xFFD9695A), const Color(0xFF1C2350)),
      _zeitig(h, const Color(0xFFFBE8B8), const Color(0xFFFFB45C), const Color(0xFF3E3A6B)),
    ]);
    // Sonne, dann Sterne und Mond.
    final sonne = Offset(b.breit * (0.72 - 0.4 * math.min(1, h)), -b.hoch * 0.84 + (b.hoch * 0.84 - 22) * math.min(1.25, h * 1.1));
    if (h < 1.15) {
      schein(c, sonne, 44, _zeitig(h, const Color(0xFFFFFBE0), const Color(0xFFFFD27A), const Color(0xFFFFD27A)), 0.8);
      c.drawCircle(sonne, 5.6, Paint()..color = _zeitig(h, const Color(0xFFFFFDF0), const Color(0xFFFFE3A0), const Color(0xFFFFE3A0)));
    }
    if (nacht > 0) {
      for (var i = 0; i < 90; i++) {
        final o = Offset(wuerfel(i) * b.breit, -b.hoch * (0.3 + 0.7 * wuerfel(i + 200))), g = 0.22 + 0.4 * wuerfel(i + 77), f = 0.6 + 0.4 * math.sin(t * (1 + 2 * wuerfel(i + 5)) + i);
        c.drawCircle(o, g, Paint()..color = Color.fromRGBO(255, 248, 225, nacht * f));
      }
    }
    // Beim letzten Satz rückt der Fels mit der Tür ins Bild.
    final schwenk = 15 * sanft(a.i == _tuer ? a.her(_tuer) : 0, 0.3, 3.2), fx = b.breit * 0.79 - schwenk;
    c
      ..save()
      ..translate(fx, 0)
      ..drawPicture(_fels)
      ..restore();
    if (h > 0) {
      final f = _zeitig(h, const Color(0x00A03A3A), const Color(0x33A03A3A), const Color(0xA6101638));
      verlauf(c, Rect.fromLTRB(0, -58, b.breit, 1), [f.withValues(alpha: 0), f, f], const [0, 0.3, 1]);
    }
    _tuerImFels(c, fx, a, nacht, t);
    verlauf(c, Rect.fromLTRB(0, 0, b.breit, b.tief + 1), [
      _zeitig(h, const Color(0xFFF3D397), const Color(0xFFDB8E5A), const Color(0xFF39406B)),
      _zeitig(h, const Color(0xFFC98C4C), const Color(0xFF7E4035), const Color(0xFF14172E)),
    ]);
    _wellen(c, b, h);
    final licht = h < 1 ? 1.0 - 0.15 * h : 0.85 - 0.45 * nacht, x = b.breit * 0.4 - schwenk * 0.6;
    _zelt(c, Offset(x - 33, 0), h, t);
    if (h < 0.2) _flimmern(c, b, t);
    // Das Sieb hängt an drei Stangen vor dir.
    final ruettelt = a.i == _sieben ? math.min(1.0, (a.getan - a.weit) * 26) : 0.0, sx = a.i == _sieben ? (a.hand != null ? ((a.hand!.dx - 0.5) * 16).clamp(-3.4, 3.4) : 0) * 1.0 + ruettelt * 0.9 * math.sin(t * 34) : 0.0;
    _sieb(c, Offset(x + 14, 0), sx, ruettelt, a, h, t);
    _strichliste(c, Offset(x - 15.5, 0), a, h);
    if (a.i == _hitze) {
      _eidechse(c, Offset(x + 22 + a.zeit * 2.6 % 40, 4.6), t, 1);
      _eidechse(c, Offset(x + 6 + (a.zeit * 2.2 + 9) % 52, 8), t + 0.8, 0.85);
      _eidechse(c, Offset(x - 26 + a.zeit * 2.4 % 46, 6.6), t + 1.7, 0.7);
    }
    _brandt(c, Offset(x, 0.6), a, sx, licht, t);
    if (a.i == _tuer) _lagerfeuer(c, Offset(fx - 22, 1.4), nacht, t);
    if (a.i == _sieben && a.fertigHer(_sieben) >= 0) _knopf(c, s, b, Offset(x + 14, -17), a.fertigHer(_sieben), t);
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _maleFels(Canvas c) {
    // Drei Stufen Fels, von hinten nach vorn wärmer.
    c
      ..drawPath(Path()..moveTo(-160, 1)..lineTo(-160, -16)..lineTo(-138, -22)..lineTo(-122, -19)..lineTo(-104, -28)..lineTo(-84, -30)..lineTo(-70, -26)..lineTo(-44, -38)..lineTo(-10, -44)..lineTo(30, -42)..lineTo(90, -46)..lineTo(90, 1)..close(), Paint()..color = const Color(0xFFE3B17A))
      ..drawPath(Path()..moveTo(-90, 1)..lineTo(-78, -9)..lineTo(-58, -12)..lineTo(-44, -22)..lineTo(-32, -24)..lineTo(-27, -40)..lineTo(-12, -47)..lineTo(6, -46)..lineTo(16, -50)..lineTo(44, -48)..lineTo(90, -52)..lineTo(90, 1)..close(), Paint()..color = const Color(0xFFCF8C52));
    final schatten = Paint()..color = const Color(0xFFB06E3D);
    for (final (x, y, w, h) in const [(-26.0, -36.0, 3.4, 30.0), (-15.0, -45.0, 2.6, 24.0), (13.0, -47.0, 3.0, 42.0), (24.0, -48.0, 2.2, 30.0), (36.0, -47.0, 3.4, 44.0), (52.0, -48.0, 2.6, 40.0)]) {
      c.drawPath(Path()..moveTo(x, y)..lineTo(x + w, y + 1.6)..lineTo(x + w * 0.7, y + h)..lineTo(x - 0.6, y + h - 2)..close(), schatten);
    }
    for (var i = 0; i < 12; i++) {
      final y = -40 + i * 3.4, x = -24 + 60 * wuerfel(i);
      c.drawLine(Offset(x, y), Offset(x + 5 + 9 * wuerfel(i + 4), y + 0.4), strich(const Color(0xFFB9753F), 0.35));
    }
    // Geröll am Fuß.
    for (var i = 0; i < 16; i++) {
      final x = -60 + wuerfel(i + 40) * 130, r = 1 + 2.4 * wuerfel(i + 60);
      c.drawPath(Path()..moveTo(x - r * 1.4, 0.6)..lineTo(x - r * 0.8, -r)..lineTo(x + r * 0.4, -r * 1.2)..lineTo(x + r * 1.4, 0.6)..close(), Paint()..color = i.isEven ? const Color(0xFFC07B45) : const Color(0xFFA9683A));
    }
  }

  /// Seit dreitausend Jahren zu. Nachts glimmt das Siegel ein bisschen, wenn niemand hinsieht.
  static void _tuerImFels(Canvas c, double fx, Ankunftsstand a, double nacht, double t) {
    final d = nacht * 0.55;
    Color f(Color x) => mische(x, const Color(0xFF14183A), d);
    c
      ..save()
      ..translate(fx, 0)
      ..drawPath(Path()..moveTo(-10.4, 0.8)..lineTo(-8.4, -25)..lineTo(8.4, -25)..lineTo(10.4, 0.8)..close(), Paint()..color = f(const Color(0xFFE7BE86)))
      ..drawRect(const Rect.fromLTRB(-10.6, -29, 10.6, -25), Paint()..color = f(const Color(0xFFEFCB95)))
      ..drawRect(const Rect.fromLTRB(-10.6, -25.6, 10.6, -24.8), Paint()..color = f(const Color(0xFFB37B45)))
      ..drawPath(Path()..moveTo(-6.6, 0.8)..lineTo(-5.4, -22)..lineTo(5.4, -22)..lineTo(6.6, 0.8)..close(), Paint()..color = f(const Color(0xFF8C5A34)))
      ..drawLine(const Offset(0, -22), const Offset(0, 0.8), strich(f(const Color(0xFF5E3920)), 0.5));
    // Flügelsonne über dem Sturz.
    c
      ..drawCircle(const Offset(0, -27), 1.3, Paint()..color = f(const Color(0xFFC9512F)))
      ..drawPath(Path()..moveTo(-1.6, -27)..quadraticBezierTo(-5, -28.6, -8.6, -27.4)..quadraticBezierTo(-5, -26, -1.6, -26.6)..close(), Paint()..color = f(const Color(0xFF3E7C8C)))
      ..drawPath(Path()..moveTo(1.6, -27)..quadraticBezierTo(5, -28.6, 8.6, -27.4)..quadraticBezierTo(5, -26, 1.6, -26.6)..close(), Paint()..color = f(const Color(0xFF3E7C8C)));
    for (var i = 0; i < 8; i++) {
      for (final x in const [-9.2, 8.2]) {
        final y = -22.6 + i * 2.8;
        i % 3 == 0 ? c.drawCircle(Offset(x + 0.5, y), 0.55, strich(f(const Color(0xFF9A6638)), 0.3)) : c.drawLine(Offset(x, y), Offset(x + 1.1, y + (i % 3 - 1.5)), strich(f(const Color(0xFF9A6638)), 0.35));
      }
    }
    final glimmt = nacht * (0.45 + 0.25 * math.sin(t * 1.8));
    schein(c, const Offset(0, -11.5), 13, const Color(0xFFFF5A3C), glimmt);
    c
      ..drawLine(const Offset(-4.6, -13), const Offset(4.6, -10), strich(f(const Color(0xFFD9C79A)), 0.6))
      ..drawLine(const Offset(-4.6, -10), const Offset(4.6, -13), strich(f(const Color(0xFFD9C79A)), 0.6))
      ..drawCircle(const Offset(0, -11.5), 2.2, Paint()..color = mische(const Color(0xFFB3232C), const Color(0xFFFF6A4C), glimmt))
      ..drawCircle(const Offset(0, -11.5), 1.3, strich(const Color(0xFF7D141E), 0.35))
      ..restore();
  }

  static void _wellen(Canvas c, Buehne b, double h) {
    final hell = _zeitig(h, const Color(0xFFFCE4B2), const Color(0xFFF0AD74), const Color(0xFF515A8C)), dunkel = _zeitig(h, const Color(0xFFD9A763), const Color(0xFFA85C45), const Color(0xFF252B50));
    for (var i = 0; i < 26; i++) {
      final x = wuerfel(i + 9) * b.breit, y = 2 + 20 * wuerfel(i + 21), w = 6 + 12 * wuerfel(i + 31);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + w / 2, y - 1.3, x + w, y), strich(i.isEven ? hell : dunkel, 0.45));
    }
  }

  static void _flimmern(Canvas c, Buehne b, double t) {
    for (var i = 0; i < 7; i++) {
      final y = -1.5 - i * 1.5, p = Path()..moveTo(0, y);
      for (var x = 0.0; x <= b.breit; x += 3) {
        p.lineTo(x, y + 0.5 * math.sin(x * 0.4 + t * (5 + i) + i));
      }
      c.drawPath(p, strich(const Color(0x26FFFFFF), 0.5));
    }
  }

  static void _zelt(Canvas c, Offset o, double h, double t) {
    final hell = _zeitig(h, const Color(0xFFFFF7E3), const Color(0xFFF6C595), const Color(0xFF6C719E)), dunkel = _zeitig(h, const Color(0xFFDCC9A0), const Color(0xFFC07E62), const Color(0xFF454A78));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawOval(const Rect.fromLTRB(-18, -1, 22, 2.4), Paint()..color = const Color(0x33000000))
      ..drawPath(Path()..moveTo(-17, 0.6)..lineTo(-3, -24)..lineTo(11, 0.6)..close(), Paint()..color = hell)
      ..drawPath(Path()..moveTo(-3, -24)..lineTo(11, 0.6)..lineTo(20, 0.6)..lineTo(6, -22)..close(), Paint()..color = dunkel)
      ..drawPath(Path()..moveTo(-6.4, 0.6)..lineTo(-3, -16)..lineTo(0.6, 0.6)..close(), Paint()..color = _zeitig(h, const Color(0xFF6B5235), const Color(0xFF5A3230), const Color(0xFFF2B45A)))
      ..drawLine(const Offset(-3, -24), const Offset(-3, -31), strich(const Color(0xFF6B4A2C), 0.6));
    final w = Path()..moveTo(-3, -31);
    for (var i = 1; i <= 6; i++) {
      w.lineTo(-3 + i * 1.5, -31 + i * 0.28 + 0.5 * math.sin(t * 5 - i));
    }
    for (var i = 6; i >= 1; i--) {
      w.lineTo(-3 + i * 1.5, -27.6 - i * 0.28 + 0.5 * math.sin(t * 5 - i));
    }
    c
      ..drawPath(w..lineTo(-3, -27.6)..close(), Paint()..color = _zeitig(h, const Color(0xFFC8372F), const Color(0xFFA82F35), const Color(0xFF6A2B4E)))
      ..restore();
  }

  void _sieb(Canvas c, Offset o, double sx, double ruettelt, Ankunftsstand a, double h, double t) {
    final holz = _zeitig(h, const Color(0xFF8A5A33), const Color(0xFF6E3E2C), const Color(0xFF2C2A4A)), sand = _zeitig(h, const Color(0xFFE9BE78), const Color(0xFFC77C4C), const Color(0xFF343A64)), hell = _zeitig(h, const Color(0xFFF9DDA2), const Color(0xFFEDA06A), const Color(0xFF4A5284));
    final haufen = a.i >= _sieben ? 0.25 + 0.75 * a.anteil(_sieben) : 0.18;
    c
      ..save()
      ..translate(o.dx, o.dy)
      // Der Haufen wächst.
      ..drawPath(Path()..moveTo(-12 - 3 * haufen, 1)..quadraticBezierTo(-3, -2 - 9.5 * haufen, 0, -1.6 - 9 * haufen)..quadraticBezierTo(4, -2 - 9 * haufen, 13 + 3 * haufen, 1)..close(), Paint()..color = sand)
      ..drawPath(Path()..moveTo(-12 - 3 * haufen, 1)..quadraticBezierTo(-3, -2 - 9.5 * haufen, 0, -1.6 - 9 * haufen)..quadraticBezierTo(-2, -3 * haufen, -6, 1)..close(), Paint()..color = hell)
      ..drawLine(const Offset(-9, 1), const Offset(0.6, -31), strich(holz, 1))
      ..drawLine(const Offset(11, 1), const Offset(-0.6, -31), strich(holz, 1))
      ..drawLine(const Offset(3, 0), const Offset(0, -31), strich(mische(holz, const Color(0xFF000000), 0.25), 0.9))
      ..drawLine(const Offset(0, -29), Offset(-7 + sx, -14.6), strich(const Color(0xFFD9C79A), 0.35))
      ..drawLine(const Offset(0, -29), Offset(7 + sx, -14.6), strich(const Color(0xFFD9C79A), 0.35));
    if (ruettelt > 0.02) {
      for (var i = 0; i < 46; i++) {
        final f = (t * (1.7 + wuerfel(i)) + wuerfel(i + 60)) % 1;
        c.drawCircle(Offset(-6 + sx + 12 * wuerfel(i + 7), -12 + f * (11 - 8 * haufen)), 0.26, Paint()..color = (i.isEven ? hell : sand).withValues(alpha: math.min(1, ruettelt * 1.4)));
      }
      schein(c, Offset(0, -3), 15, hell, 0.3 * ruettelt);
    }
    // Rahmen mit Netz, darin der Rest der Ladung.
    final voll = a.i < _sieben ? 1.0 : 1 - a.anteil(_sieben);
    c
      ..drawPath(Path()..moveTo(-7 + sx, -14.4)..quadraticBezierTo(sx, -14.4 - 6 * voll, 7 + sx, -14.4)..close(), Paint()..color = sand)
      ..drawRect(Rect.fromLTRB(-8 + sx, -14.8, 8 + sx, -12), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(-8 + sx, -14.8, 8 + sx, -14.1), Paint()..color = mische(holz, const Color(0xFFFFE0A8), 0.25))
      ..restore();
  }

  /// Sechs Tage, sechs Striche an einem Brett. Neben dem Dienstag ist ein Knopf gemalt.
  static void _strichliste(Canvas c, Offset o, Ankunftsstand a, double h) {
    final brett = _zeitig(h, const Color(0xFFA9743F), const Color(0xFF8A5038), const Color(0xFF35355E)), kreide = _zeitig(h, const Color(0xFFFFF6E0), const Color(0xFFFFE2C0), const Color(0xFFB9BEE0));
    final n = a.i > _sieben ? 6 : a.i == _sieben ? (a.weit * 6).ceil().clamp(1, 6) : 1;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.05)
      ..drawRect(const Rect.fromLTRB(-0.7, -9, 0.7, 1), Paint()..color = mische(brett, const Color(0xFF000000), 0.3))
      ..drawRRect(RRect.fromLTRBR(-6.6, -16, 6.6, -8.4, const Radius.circular(0.6)), Paint()..color = brett);
    for (var i = 0; i < n; i++) {
      i == 4 ? c.drawLine(const Offset(-5.4, -10), const Offset(0.6, -14), strich(kreide, 0.5)) : c.drawLine(Offset(-4.8 + (i == 5 ? 4 : i) * 1.6, -14.2), Offset(-4.9 + (i == 5 ? 4 : i) * 1.6, -10), strich(kreide, 0.5));
    }
    if (n >= 5) {
      c
        ..drawCircle(const Offset(4.6, -12), 1, strich(kreide, 0.4))
        ..drawCircle(const Offset(4.3, -12), 0.16, Paint()..color = kreide)
        ..drawCircle(const Offset(4.9, -12), 0.16, Paint()..color = kreide);
    }
    c.restore();
  }

  void _brandt(Canvas c, Offset o, Ankunftsstand a, double sx, double licht, double t) {
    final rot = a.i >= _brand ? 1.0 : a.i == _sieben ? 0.7 * a.weit : 0.25, weg = a.i == _tuer ? a.anteil(_tuer) : 0.0, siebt = a.i == _sieben && a.fertigHer(_sieben) < 0;
    // Erst schaut man doch ein kleines bisschen hin. Dann nicht mehr.
    final dreh = weg < 0.5 ? 1 - weg * 2 : -(weg * 2 - 1);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(dreh.abs() < 0.06 ? 0.06 : dreh, 1);
    final wippt = a.i == _brand ? stoss((a.her(_brand) - 0.8) % 1.6, 0.5) * 0.9 : 0.0;
    void tasse(Canvas c) {
      c
        ..drawPath(Path()..moveTo(-1.2, -1.8)..lineTo(1.4, -1.8)..lineTo(1, 0.8)..lineTo(-0.8, 0.8)..close(), Paint()..color = const Color(0xFFF3EEE0))
        ..drawPath(Path()..moveTo(0, -2.6)..quadraticBezierTo(0.9, -3.8, 0, -5)..quadraticBezierTo(-0.9, -6.2, 0, -7.4), strich(const Color(0x66FFFFFF), 0.35));
    }

    _du.male(
      c,
      weg: 0,
      tempo: 0,
      licht: licht,
      zeit: t,
      beugt: wippt * 0.03,
      nickt: siebt ? 0.16 : 0,
      hand: siebt ? Offset(6.4 + sx, -14) : (a.i >= _brand ? const Offset(4.2, -17.4) : null),
      andere: siebt ? Offset(6.6 + sx, -13.4) : null,
      inDerHand: a.i >= _brand ? tasse : null,
      amKopf: (c) {
        final p = Paint()..color = const Color(0xFFE0523F).withValues(alpha: 0.75 * rot);
        c
          ..drawPath(Path()..moveTo(2, -0.9)..lineTo(3.1, 0.5)..quadraticBezierTo(2.8, 1, 2, 0.8)..close(), p)
          ..drawOval(const Rect.fromLTRB(0.3, 0.2, 1.7, 1.2), Paint()..color = const Color(0xFFE0523F).withValues(alpha: 0.4 * rot));
      },
    );
    if (wippt > 0.1) {
      // Die Stiefel quietschen.
      for (final v in const [-0.5, 0.0, 0.5]) {
        c.drawLine(Offset(5.4, -1.4 + v * 2), Offset(7.2 + wippt, -1.8 + v * 4), strich(const Color(0xCCFFF3D0), 0.35));
      }
    }
    c.restore();
  }

  static void _eidechse(Canvas c, Offset o, double t, double g) {
    const f = Color(0xFF6F8F4E), d = Color(0xFF4C6B38);
    final hupf = (math.sin(t * 9)).abs() * 1.1;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawOval(const Rect.fromLTRB(-5, -0.4, 5, 0.6), Paint()..color = const Color(0x33000000));
    // Immer zwei Füße in der Luft: Der Sand ist heiß.
    for (final (i, x) in const [-2.6, -1.4, 1.8, 3.0].indexed) {
      final hoch = math.max(0.0, math.sin(t * 9 + (i.isEven ? 0 : math.pi))) * 1.5;
      c.drawPath(Path()..moveTo(x, -3 - hupf * 0.3)..lineTo(x + 0.7, -1.8 - hoch * 0.6)..lineTo(x + 0.3, -hoch)..lineTo(x + 1.1, -hoch - 0.1), strich(d, 0.45));
    }
    c
      ..drawPath(
        Path()
          ..moveTo(-11, -2.2 - math.sin(t * 5) * 0.8)
          ..quadraticBezierTo(-6.6, -5 + math.sin(t * 5), -3, -4.2 - hupf * 0.3)
          ..quadraticBezierTo(1, -5.2 - hupf * 0.3, 4, -4.4 - hupf * 0.3)
          ..quadraticBezierTo(6, -6 - hupf * 0.3, 7.8, -4.4 - hupf * 0.3)
          ..quadraticBezierTo(6.4, -3.2 - hupf * 0.3, 4, -2.9 - hupf * 0.3)
          ..quadraticBezierTo(0, -2.2 - hupf * 0.3, -3, -2.8 - hupf * 0.3)
          ..quadraticBezierTo(-7, -3, -11, -2.2 - math.sin(t * 5) * 0.8)
          ..close(),
        Paint()..color = f,
      )
      ..drawCircle(Offset(6, -4.8 - hupf * 0.3), 0.32, Paint()..color = const Color(0xFF1B2212))
      ..restore();
  }

  static void _knopf(Canvas c, Size s, Buehne b, Offset von, double her, double t) {
    final auf = Curves.easeOutBack.transform((her / 0.7).clamp(0.0, 1.0)), o = von + Offset(0, -13.0 * auf);
    schein(c, o, 17 * auf, const Color(0xFFFFF3C4), 0.8);
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4 + t * 0.6, v = Offset(math.cos(w), math.sin(w));
      c.drawLine(o + v * 7.4 * auf, o + v * (9.4 + math.sin(t * 5 + i)) * auf, strich(const Color(0xFFFFE9A8), 0.6));
    }
    c
      ..drawCircle(o + const Offset(0.4, 0.7), 5.2 * auf, Paint()..color = const Color(0x55000000))
      ..drawCircle(o, 5.2 * auf, Paint()..color = const Color(0xFF4E6E8E))
      ..drawCircle(o, 4 * auf, strich(const Color(0xFF7C9DBC), 0.6 * auf));
    for (final v in const [Offset(-1.1, -1.1), Offset(1.1, -1.1), Offset(-1.1, 1.1), Offset(1.1, 1.1)]) {
      c.drawCircle(o + v * auf, 0.62 * auf, Paint()..color = const Color(0xFF22303F));
    }
  }

  void _lagerfeuer(Canvas c, Offset o, double nacht, double t) {
    if (nacht <= 0) return;
    schein(c, o + const Offset(0, -4), 34, const Color(0xFFFF9A3C), 0.55 * nacht);
    // Alle anderen sehen zur Tür.
    for (final (i, x) in const [-15.0, -9.0, 9.0].indexed) {
      c
        ..save()
        ..translate(o.dx + x, o.dy + 0.4 * i)
        ..scale(0.92);
      _leute[i].male(c, weg: 0, tempo: 0, licht: 0.35, zeit: t + i, nickt: -0.12 + 0.05 * math.sin(t * 0.7 + i * 2), hand: i == 1 ? Offset(8.4, -18.6 + 0.4 * math.sin(t * 2)) : null);
      c.restore();
    }
    for (final (w, h, f) in const [(3.6, 9.0, Color(0xFFE8562B)), (2.4, 6.6, Color(0xFFFF9A3C)), (1.3, 4.0, Color(0xFFFFE08A))]) {
      final z = math.sin(t * 9 + w) * 0.8;
      c.drawPath(Path()..moveTo(o.dx - w, o.dy)..quadraticBezierTo(o.dx - w * 1.1, o.dy - h * 0.5, o.dx + z, o.dy - h * nacht)..quadraticBezierTo(o.dx + w * 1.2, o.dy - h * 0.45, o.dx + w, o.dy)..close(), Paint()..color = f);
    }
    c
      ..drawLine(o + const Offset(-4.4, 0.8), o + const Offset(4, -0.6), strich(const Color(0xFF3B2418), 1.1))
      ..drawLine(o + const Offset(-4, -0.6), o + const Offset(4.4, 0.8), strich(const Color(0xFF4E3020), 1.1));
  }

  // ------------------------------------------------------------------ Berlin

  void _maleBerlin(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 92, boden: 0.6, bodenSchmal: 0.5), t = a.zeit, m = b.breit / 2;
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), const [Color(0xFF2C3036), Color(0xFF434A50)]);
    // Fenster mit Regen, dahinter Dächer und noch mehr Dächer.
    final f = Rect.fromCenter(center: Offset(m, -34), width: 46, height: 42);
    c
      ..drawRect(f.inflate(2), Paint()..color = const Color(0xFF5C5348))
      ..save()
      ..clipRect(f);
    verlauf(c, f, const [Color(0xFF5E6B74), Color(0xFF8A949A)]);
    for (var i = 0; i < 9; i++) {
      final x = f.left - 2 + i * 6.0, h = 10 + 12 * wuerfel(i + 3);
      c.drawRect(Rect.fromLTRB(x, f.bottom - h, x + 7, f.bottom), Paint()..color = i.isEven ? const Color(0xFF49545C) : const Color(0xFF3D474F));
    }
    for (var i = 0; i < 40; i++) {
      final x = f.left + wuerfel(i) * 48, y = f.top + (wuerfel(i + 50) * 46 + t * 46) % 46;
      c.drawLine(Offset(x, y), Offset(x - 1, y + 4), strich(const Color(0x66DDE6EC), 0.25));
    }
    c
      ..restore()
      ..drawRect(Rect.fromCenter(center: f.center, width: 1.6, height: 42), Paint()..color = const Color(0xFF5C5348))
      ..drawRect(Rect.fromCenter(center: f.center, width: 46, height: 1.6), Paint()..color = const Color(0xFF5C5348));
    // Schreibtisch: Akten links und rechts, neun Jahre hoch.
    c
      ..drawRect(Rect.fromLTRB(0, -3, b.breit, 1), Paint()..color = const Color(0xFF6B4A30))
      ..drawRect(Rect.fromLTRB(0, 1, b.breit, b.tief + 1), Paint()..color = const Color(0xFF4A3222));
    for (final (seite, n) in const [(-1.0, 13), (1.0, 10)]) {
      for (var i = 0; i < n; i++) {
        final x = m + seite * 36 + (wuerfel(i + n) - 0.5) * 4, y = -3 - i * 2.9;
        c
          ..drawRect(Rect.fromLTRB(x - 10, y - 2.8, x + 10, y), Paint()..color = [const Color(0xFF9A8259), const Color(0xFF7C6A4C), const Color(0xFFA9936A), const Color(0xFF6E5A45)][i % 4])
          ..drawRect(Rect.fromLTRB(x - 9.4, y - 2.1, x + 10.6, y - 0.7), Paint()..color = const Color(0xFFE6DCC2))
          ..drawRect(Rect.fromLTRB(x - 3, y - 2.8, x - 1.6, y), Paint()..color = const Color(0xFF8E2B2B));
      }
    }
    // Die Lampe macht einen Kegel genau auf den Prospekt.
    c.drawPath(Path()..moveTo(m - 6, -b.hoch)..lineTo(m + 6, -b.hoch)..lineTo(m + 32, b.tief * 0.6)..lineTo(m - 32, b.tief * 0.6)..close(), Paint()..shader = ui.Gradient.linear(Offset(m, -b.hoch), Offset(m, b.tief * 0.6), const [Color(0x00FFE2A0), Color(0x4DFFE2A0)]));
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
    _malProspekt(c, s, a);
  }

  void _malProspekt(Canvas c, Size s, Ankunftsstand a) {
    final auf = Curves.easeInOutCubic.transform(a.anteil(_prospekt).clamp(0.0, 1.0)), schmal = s.width < s.height, h = schmal ? s.height * 0.32 : s.height * 0.56, da = Curves.easeOutBack.transform(((a.her(_berlin) - 1.6) / 0.6).clamp(0.0, 1.0));
    if (da <= 0) return;
    // Zugeklappt ist er halb so breit und dreht sich um den Falz.
    c
      ..save()
      ..translate(s.width / 2, s.height * (schmal ? 0.32 : 0.39))
      ..scale(h / 100 * da)
      ..rotate(-0.05 * (1 - auf))
      ..translate(-33 * (1 - auf), 0);
    const w = 66.0;
    if (auf > 0) {
      c
        ..drawRect(const Rect.fromLTRB(1.5, -48, w + 1.5, 52), Paint()..color = const Color(0x55000000))
        ..drawRect(const Rect.fromLTRB(0, -50, w, 50), Paint()..color = const Color(0xFFF6E8C6));
      _innen(c, a);
    }
    final kipp = math.cos(auf * math.pi);
    c
      ..save()
      ..scale(kipp.abs() < 0.03 ? 0.03 : kipp.abs(), 1);
    if (kipp >= 0) {
      // Vorderseite.
      const r = Rect.fromLTRB(0, -50, w, 50);
      c.drawRect(r.shift(const Offset(1.5, 2)), Paint()..color = const Color(0x55000000));
      _nachthimmel(c, r, a.zeit);
      final titel = zitat(2).replaceAll(RegExp(r'[.,]$'), '');
      schreibe(c, titel, const Offset(33, -33), gross: 10.5, farbe: const Color(0xFFF6D98A), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1), breite: 58);
    } else {
      // Die Innenseite des Deckels liegt jetzt links.
      const r = Rect.fromLTRB(-w, -50, 0, 50);
      c.drawRect(r.shift(const Offset(1.5, 2)), Paint()..color = const Color(0x55000000));
      _nachthimmel(c, r, a.zeit);
      c.drawRect(const Rect.fromLTRB(-3, -50, 0, 50), Paint()..color = const Color(0x33000000));
    }
    c
      ..restore()
      ..restore();
  }

  static void _nachthimmel(Canvas c, Rect r, double t) {
    verlauf(c, r, const [Color(0xFF16204E), Color(0xFF2E4A86), Color(0xFFE59A5C)], const [0, 0.6, 1]);
    for (var i = 0; i < 26; i++) {
      final o = Offset(r.left + 3 + (r.width - 6) * wuerfel(i + 1), r.top + 4 + r.height * 0.55 * wuerfel(i + 33));
      c.drawCircle(o, 0.4 + 0.7 * wuerfel(i + 12) * (0.7 + 0.3 * math.sin(t * 3 + i)), Paint()..color = const Color(0xFFFFF3CF));
    }
    final m = r.center.dx, u = r.bottom;
    c
      ..drawPath(Path()..moveTo(r.left, u - 18)..quadraticBezierTo(m - 10, u - 30, m + 6, u - 20)..quadraticBezierTo(m + 20, u - 28, r.right, u - 16)..lineTo(r.right, u)..lineTo(r.left, u)..close(), Paint()..color = const Color(0xFF8E4F3A))
      ..drawPath(Path()..moveTo(m - 15, u - 8)..lineTo(m - 4, u - 27)..lineTo(m + 7, u - 8)..close(), Paint()..color = const Color(0xFFF6E8C6))
      ..drawPath(Path()..moveTo(m - 7, u - 8)..lineTo(m - 4, u - 20)..lineTo(m - 1, u - 8)..close(), Paint()..color = const Color(0xFFF2A94A))
      ..drawRect(Rect.fromLTRB(r.left, u - 8, r.right, u), Paint()..color = const Color(0xFFD98E52));
  }

  /// Rechts innen: die Tasse Tee und eine Schaufel, beides inbegriffen.
  static void _innen(Canvas c, Ankunftsstand a) {
    const tinte = Color(0xFF7A3B2A);
    final t = a.zeit;
    c
      ..drawRect(const Rect.fromLTRB(5, -45, 61, 45), strich(tinte, 0.6))
      ..drawOval(const Rect.fromLTRB(15, -4, 51, 5), Paint()..color = const Color(0xFFD9C08C))
      ..drawPath(Path()..moveTo(20, -21)..lineTo(44, -21)..quadraticBezierTo(43, -2, 36, 1)..lineTo(28, 1)..quadraticBezierTo(21, -2, 20, -21)..close(), Paint()..color = const Color(0xFF3E7C8C))
      ..drawOval(const Rect.fromLTRB(20, -23.4, 44, -18.6), Paint()..color = const Color(0xFFB5622E))
      ..drawArc(const Rect.fromLTRB(39, -18, 51, -6), -1.6, 3.4, false, strich(const Color(0xFF3E7C8C), 2.2));
    for (var i = 0; i < 3; i++) {
      final x = 26.0 + i * 6, w = math.sin(t * 2 + i) * 1.2;
      c.drawPath(Path()..moveTo(x, -26)..quadraticBezierTo(x + 3 + w, -30, x, -34)..quadraticBezierTo(x - 3 - w, -38, x, -41), strich(const Color(0x887A3B2A), 0.8));
    }
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(12, 15.0 + i * 4.4), Offset(i == 3 ? 36 : 54, 15.0 + i * 4.4), strich(const Color(0x997A3B2A), 0.7));
    }
    // Vierzehn Kästchen für vierzehn Tage.
    for (var i = 0; i < 14; i++) {
      c.drawRect(Rect.fromLTWH(11.5 + i * 3.15, 35, 2.2, 2.2), strich(tinte, 0.4));
    }
  }
}
