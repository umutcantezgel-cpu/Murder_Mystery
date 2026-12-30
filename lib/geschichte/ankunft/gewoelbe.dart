import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Das Gewölbe, ein Samstag im Januar: aus dem Eisnebel hinauf zur Burg, Freunde auf der Mauer, ein Zettel unter der
/// Lupe und ein Mann, der zwei Worte sagt und genauso viele zurückhaben will.
class AnkunftGewoelbe extends Ankunftsbild {
  AnkunftGewoelbe(super.look);

  static const _steigen = 0, _freunde = 1, _zettel = 2, _tor = 3;

  @override
  List<String> get atmo => const ['atmo_wind'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 0.5,
      tat: Tat.halten((l) => l.ankunft_gw_hinauf, Icons.landscape_outlined, dauer: 8.5, klang: (n) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.5, spuerbar: false)),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.6,
      tat: Tat.tippen((l) => l.ankunft_gw_winken, Icons.waving_hand_outlined, mal: 2, pause: 0.9, ab: 1.6, klang: (n) => Klang.instanz.spiele('bunt_jubel', laut: 0.5)),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.2,
      klang: () => Klang.instanz.spiele('zettel', varianten: 3, laut: 0.7),
      tat: Tat.wischen((l) => l.ankunft_gw_lupe, Icons.search_rounded, mal: 2, hin: const Rect.fromLTRB(0.36, 0.26, 0.64, 0.44), klang: (n) {
        if (n == 20) Klang.instanz.spiele('stift', varianten: 3, laut: 0.6, nach: const Duration(milliseconds: 500));
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 2.4,
      tat: Tat.tippen((l) => l.ankunft_gw_glueckauf, Icons.chat_bubble_outline_rounded, mal: 1, ab: 2.2, klang: (_) {
        Klang.instanz.spiele('schlossauf', laut: 0.7, nach: const Duration(milliseconds: 900));
        Klang.instanz.spiele('tuer_eisen', varianten: 2, laut: 0.8, nach: const Duration(milliseconds: 1500));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  static final _gaeste = [
    for (final (c, h, f, s) in const [('#3f7a5a', 'none', '#8a6a45', '#efd0b4'), ('#c9962f', 'none', '#c9a35a', '#e8c4a2'), ('#b8443c', 'none', '#9a7a52', '#eacbab'), ('#38567e', 'cap', '#b58b55', '#e9c7a5'), ('#7a4a86', 'none', '#2a1a14', '#c99872'), ('#2d8a8a', 'none', '#0f0c0b', '#bf8a63')])
      Fussgaenger(LookDef(coat: c, hat: h, hair: f, skin: s), karton: false),
  ];
  static final _wart = Fussgaenger(const LookDef(coat: '#4e5a3c', hat: 'cap', hair: '#a9a49a', skin: '#e2b594'), karton: false, schal: false);

  static const _weg = 128.0, _stein = Color(0xFF55658F), _dunkel = Color(0xFF364469), _fuge = Color(0xFF2C385A), _schnee = Color(0xFFDDE9F8), _warm = Color(0xFFFFCF7A);
  static final _tanne = aufnahme(_maleTanne);
  static final _mauer = aufnahme(_maleMauer);
  static final _turm = aufnahme(_maleTurm);
  static final _berge = aufnahme(_maleBerge);

  /// Wie hoch der Weg an dieser Stelle liegt: ein Hang, der oben vor dem Tor flach ausläuft.
  static double _hang(double p) => -0.27 * (p - 9 * math.log(1 + math.exp((p - 108) / 9)));

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 70), t = a.zeit, w = a.anteil(_steigen), weg = _weg * w, schmal = s.width < s.height;
    final x0 = b.breit * (schmal ? 0.2 : 0.28), torX = _weg + (schmal ? 36 : 46), hier = _hang(weg);
    _himmel(c, b, t, w);
    // Das Nebelmeer sinkt, während du steigst, und das Städtchen darin versinkt.
    final nebelY = -13.0 - 26 * (1 - Curves.easeInOut.transform((w * 1.25).clamp(0.0, 1.0)));
    _nebelmeer(c, b, nebelY, b.breit * (schmal ? 0.62 : 0.1) - w * 6, w, t);

    // Bei den Freunden und am Tor rückt das Bild näher heran.
    final auf = a.i == _freunde ? sanft(a.her(_freunde), 0.1, 1.6) : a.i == _zettel ? 1 - sanft(a.her(_zettel), 0, 0.8) : 0.0, tor = a.i == _tor ? sanft(a.her(_tor), 0.1, 1.7) : 0.0;
    final mauerX = x0 + torX - weg - 30, naeher = 1 + (schmal ? 0.24 : 0.5) * auf + (schmal ? 0.3 : 0.4) * tor;
    // Der Boden bleibt dabei, wo er ist.
    final blick = Offset(b.breit / 2 + (mauerX + (schmal ? 0 : -4) - b.breit / 2) * auf + ((x0 + torX - weg + x0) / 2 - b.breit / 2) * tor, -b.hoch * 0.46 * (auf + tor > 0 && schmal ? 1 / naeher : 1) + (schmal ? 0 : (b.hoch * 0.46 - 27) * auf + (b.hoch * 0.46 - 19) * tor));
    c
      ..save()
      ..translate(b.breit / 2, -b.hoch * 0.46)
      ..scale(naeher)
      ..translate(-blick.dx, -blick.dy);
    void stelle(double p, double hoch, ui.Picture was, [double g = 1]) {
      final x = x0 + p - weg;
      if (x < -70 || x > b.breit + 70) return;
      c
        ..save()
        ..translate(x, _hang(p) - hier + hoch)
        ..scale(g, g)
        ..drawPicture(was)
        ..restore();
    }

    for (var i = 0; i < 13; i++) {
      stelle(-34 + i * 13.5 + 5 * wuerfel(i), -4.5, _tanne, 0.62 + 0.25 * wuerfel(i + 5));
    }
    final kante = Offset(x0 + torX - 13 - weg, _hang(torX - 13) - hier - 26);
    if (a.i >= _freunde || w > 0.7) _oben(c, kante, a, t);
    stelle(torX - 13, 0, _mauer);
    if (w > 0.4) _davor(c, kante, a, t);
    stelle(torX, 0, _turm);
    _torweg(c, Offset(x0 + torX - weg, _hang(torX) - hier), a);
    _boden(c, b, x0, weg, hier);
    for (final (p, g) in const [(-20.0, 1.25), (30.0, 1.1), (66.0, 1.3), (92.0, 0.95)]) {
      stelle(p, 0.5, _tanne, g);
    }
    if (a.i == _tor || w > 0.6) _derWart(c, Offset(x0 + torX - 11 - weg, _hang(torX - 11) - hier + 1.4), a, t);
    _dich(c, Offset(x0, 1.6), a, weg, w, t);
    if (tor > 0) {
      final sagt = sanft(a.her(_tor), 1.5, 1.9), du = a.mal > 0 ? sanft(a.seit, 0, 0.35) : 0.0;
      blase(c, Offset(x0 + torX - 14.5 - weg, _hang(torX - 11) - hier - 27.5), zitat(3), sagt * (1 - sanft(a.mal > 0 ? a.seit : 0, 0, 0.2)), gross: 3, links: true);
      if (du > 0) blase(c, Offset(x0 + 2.5, -28.4), zitat(3), du, gross: 3);
    }
    c.restore();

    // Unten steckst du selbst noch im Nebel.
    final dick = (1 - sanft(w, 0.1, 0.5)) * 0.86;
    if (dick > 0.01) {
      final o = nebelY - 4;
      verlauf(c, Rect.fromLTRB(-1, o - 10, b.breit + 1, b.tief + 1), [const Color(0x00D5E3F4), Color.fromRGBO(213, 227, 244, dick), Color.fromRGBO(196, 212, 236, dick * 0.92)], const [0, 0.24, 1]);
      for (var i = 0; i < 5; i++) {
        final x = (i * 41.0 + t * (2 + i) - weg * 0.7) % (b.breit + 60) - 30;
        schein(c, Offset(x, o + 6 + 9 * wuerfel(i)), 22, const Color(0xFFEFF6FF), 0.4 * dick);
      }
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
    if (a.i == _zettel || a.i == _tor && a.her(_tor) < 0.5) _maleZettel(c, s, a);
  }

  static void _himmel(Canvas c, Buehne b, double t, double w) {
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 6), const [Color(0xFF12265E), Color(0xFF2450A0), Color(0xFF6E9CD8), Color(0xFFF2C9A8)], const [0, 0.42, 0.78, 1]);
    // Wie aus Glas: zwei breite Spiegelungen laufen schräg darüber und wandern, wenn du steigst.
    for (final (x, d, h) in const [(0.12, 13.0, 0.07), (0.27, 4.0, 0.09), (0.74, 20.0, 0.055)]) {
      final o = b.breit * x - w * 10;
      c.drawPath(
        Path()
          ..moveTo(o + 30, -b.hoch - 1)
          ..lineTo(o + 30 + d, -b.hoch - 1)
          ..lineTo(o + d - 18, 6)
          ..lineTo(o - 18, 6)
          ..close(),
        Paint()..shader = ui.Gradient.linear(Offset(0, -b.hoch), const Offset(0, 0), [Color.fromRGBO(255, 255, 255, h * 1.6), Color.fromRGBO(255, 255, 255, h * 0.2)]),
      );
    }
    for (var i = 0; i < 34; i++) {
      final y = -b.hoch + b.hoch * 0.55 * wuerfel(i + 30), f = 0.5 + 0.5 * math.sin(t * (1 + wuerfel(i)) + i * 2);
      c.drawCircle(Offset(b.breit * wuerfel(i), y), 0.16 + 0.16 * wuerfel(i + 60), Paint()..color = Color.fromRGBO(255, 255, 255, (0.3 + 0.6 * f) * (0.4 + 0.6 * -y / b.hoch)));
    }
    final mond = Offset(b.breit * 0.13, -b.hoch * 0.7);
    schein(c, mond, 17, const Color(0xFFE8F0FF), 0.4);
    c
      ..saveLayer(Rect.fromCircle(center: mond, radius: 5), Paint())
      ..drawCircle(mond, 4, Paint()..color = const Color(0xFFF6F3E4))
      ..drawCircle(mond + const Offset(1.9, -1), 3.6, Paint()..blendMode = BlendMode.clear)
      ..restore()
      ..save()
      ..translate(-20 - w * 18, 4 + w * 5)
      ..drawPicture(_berge)
      ..restore();
  }

  static void _maleBerge(Canvas c) {
    c
      ..drawPath(huegel(-20, 260, 16, 13, 40, 1), Paint()..color = const Color(0xFF5E7DBE))
      ..drawPath(huegel(-20, 260, 9, 10, 27, 4), Paint()..color = const Color(0xFF42609F));
    // Tannenkanten auf dem vorderen Rücken.
    final p = Path();
    for (var x = -20.0; x < 260; x += 2.6) {
      final y = -9 - 10 * (math.sin(x / 27 + 4) * 0.6 + math.sin(x / 27 * 2 + 12) * 0.28 + math.sin(x / 27 * 5 + 4) * 0.12), h = 1.6 + 2 * wuerfel(x);
      p
        ..moveTo(x - 1.3, y + 1)
        ..lineTo(x, y - h)
        ..lineTo(x + 1.3, y + 1)
        ..close();
    }
    c.drawPath(p, Paint()..color = const Color(0xFF42609F));
  }

  /// Milch bis zum Rand, und darin ein Kirchturm, der langsam untergeht.
  static void _nebelmeer(Canvas c, Buehne b, double y, double x, double w, double t) {
    final tiefer = 13.0 * sanft(w, 0.35, 1);
    if (y > -34) {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(-1, -b.hoch, b.breit + 1, y + 1))
        ..translate(x, y + tiefer);
      const haus = Color(0xFF35497E), dach = Color(0xFFC8D8F0);
      for (final (dx, h, br) in const [(-15.0, 5.0, 7.0), (-7.0, 7.0, 6.0), (9.0, 6.0, 7.0), (17.0, 4.0, 8.0)]) {
        c
          ..drawRect(Rect.fromLTRB(dx, -h, dx + br, 2), Paint()..color = haus)
          ..drawPath(Path()..moveTo(dx - 0.8, -h)..lineTo(dx + br / 2, -h - 3.6)..lineTo(dx + br + 0.8, -h)..close(), Paint()..color = dach)
          ..drawRect(Rect.fromLTRB(dx + br / 2 - 0.6, -h + 1.4, dx + br / 2 + 0.6, -h + 3), Paint()..color = _warm);
      }
      c
        ..drawRect(const Rect.fromLTRB(1, -13, 6.4, 2), Paint()..color = haus)
        ..drawPath(Path()..moveTo(0.2, -13)..lineTo(3.7, -25)..lineTo(7.2, -13)..close(), Paint()..color = dach)
        ..drawCircle(const Offset(3.7, -10), 1.2, Paint()..color = _warm)
        ..drawLine(const Offset(3.7, -25), const Offset(3.7, -27.4), strich(const Color(0xFFE8C46A), 0.4))
        ..drawCircle(const Offset(3.7, -27.6), 0.6, Paint()..color = const Color(0xFFE8C46A))
        ..restore();
    }
    Path welle(double ab, double hoch, double saat) {
      final p = Path()..moveTo(-1, b.tief + 1);
      for (var i = 0; i <= 40; i++) {
        final x = b.breit * i / 40;
        p.lineTo(x, ab + hoch * (math.sin(x * 0.09 + t * 0.35 + saat) * 0.6 + math.sin(x * 0.21 - t * 0.28 + saat * 2) * 0.4));
      }
      return p
        ..lineTo(b.breit + 1, b.tief + 1)
        ..close();
    }

    c
      ..drawPath(welle(y, 1.1, 1), Paint()..color = const Color(0xFFBCD0EC))
      ..drawPath(welle(y + 3, 1.3, 3), Paint()..color = const Color(0xFFD6E4F6))
      ..drawPath(welle(y + 8, 1.6, 6), Paint()..color = const Color(0xFFEDF4FD));
    // Ringe, wo der Löffel eintaucht.
    if (tiefer > 0.5) {
      for (var i = 0; i < 3; i++) {
        final r = (t * 0.25 + i / 3) % 1;
        c.drawOval(Rect.fromCenter(center: Offset(x + 4, y + 1.2), width: 9 + 20 * r, height: 1.4 + 2.6 * r), strich(const Color(0xFFFFFFFF).withValues(alpha: 0.75 * (1 - r)), 0.35));
      }
    }
  }

  static void _maleTanne(Canvas c) {
    c.drawRect(const Rect.fromLTRB(-0.9, -4, 0.9, 1), Paint()..color = const Color(0xFF2A2538));
    for (final (y, b, h) in const [(-2.6, 7.6, 11.0), (-9.0, 6.0, 10.0), (-15.0, 4.4, 9.0)]) {
      c
        ..drawPath(Path()..moveTo(-b, y)..quadraticBezierTo(-b * 0.4, y - h * 0.4, 0, y - h)..quadraticBezierTo(b * 0.4, y - h * 0.4, b, y)..quadraticBezierTo(b * 0.5, y + 1.6, 0, y + 0.6)..quadraticBezierTo(-b * 0.5, y + 1.6, -b, y)..close(), Paint()..color = const Color(0xFF1F3B5C))
        ..drawPath(Path()..moveTo(-b, y)..quadraticBezierTo(-b * 0.4, y - h * 0.4, 0, y - h)..quadraticBezierTo(b * 0.12, y - h * 0.55, -b * 0.15, y - h * 0.38)..quadraticBezierTo(-b * 0.2, y - h * 0.2, -b * 0.55, y - h * 0.12)..close(), Paint()..color = _schnee);
    }
  }

  static void _boden(Canvas c, Buehne b, double x0, double weg, double hier) {
    Path bis(double runter) {
      final p = Path()..moveTo(-60, b.tief + 40);
      for (var x = -60.0; x <= b.breit + 60; x += 4) {
        p.lineTo(x, _hang(x - x0 + weg) - hier + runter + 0.4 * math.sin((x + weg) * 0.21));
      }
      return p
        ..lineTo(b.breit + 60, b.tief + 40)
        ..close();
    }

    c
      ..drawPath(bis(-1.4), Paint()..color = const Color(0xFF9DB6DC))
      ..drawPath(bis(0.4), Paint()..color = _schnee)
      ..drawPath(bis(5), Paint()..color = const Color(0xFFB4C8E8))
      ..drawPath(bis(11), Paint()..color = const Color(0xFF7F9ACA));
    // Deine Spuren bleiben.
    final spur = Paint()..color = const Color(0xFF8AA3D0);
    for (var i = 0; i < 26; i++) {
      final p = weg - (weg % 7.5) - i * 7.5, x = x0 + p - weg - 2;
      if (p < 2 || x < -10) break;
      c.drawOval(Rect.fromCenter(center: Offset(x, _hang(p) - hier + (i.isEven ? 2.2 : 3.4)), width: 2.6, height: 0.9), spur);
    }
  }

  // ------------------------------------------------------------------ Die Burg

  static void _steine(Canvas c, Rect r, double saat) {
    c.drawRect(r, Paint()..color = _stein);
    var n = 0;
    for (var y = r.top + 2.4; y < r.bottom; y += 3.4, n++) {
      for (var x = r.left + (n.isEven ? 0 : 3); x < r.right; x += 6) {
        final w = wuerfel(x * 3 + y * 7 + saat);
        if (w > 0.62) c.drawRRect(RRect.fromLTRBR(math.max(x, r.left + 0.3), y, math.min(x + 4.4, r.right - 0.3), y + 2.2, const Radius.circular(0.6)), Paint()..color = w > 0.82 ? const Color(0xFF6C7DA8) : const Color(0xFF475782));
      }
    }
  }

  static void _zinnen(Canvas c, double von, double bis, double y) {
    for (var x = von; x < bis - 2; x += 7.4) {
      c
        ..drawRect(Rect.fromLTRB(x, y - 5, x + 4.4, y + 0.2), Paint()..color = _stein)
        ..drawRect(Rect.fromLTRB(x + 3.4, y - 5, x + 4.4, y), Paint()..color = _dunkel)
        ..drawRRect(RRect.fromLTRBR(x - 0.4, y - 6.2, x + 4.8, y - 4.6, const Radius.circular(0.8)), Paint()..color = _schnee);
    }
  }

  /// Die Ringmauer links vom Tor, ihr rechtes Ende liegt im Nullpunkt. Oben ist sie 26 hoch, die Zinnen davor malt
  /// [_oben], damit jemand dahinter stehen kann.
  static void _maleMauer(Canvas c) {
    _steine(c, const Rect.fromLTRB(-56, -26, 1, 30), 3);
    c
      ..drawRect(const Rect.fromLTRB(-56, -26, -54, 30), Paint()..color = _dunkel)
      // Efeu und zwei Schießscharten.
      ..drawRect(const Rect.fromLTRB(-44, -16, -43, -10), Paint()..color = _fuge)
      ..drawRect(const Rect.fromLTRB(-20, -16, -19, -10), Paint()..color = _fuge);
    for (var i = 0; i < 46; i++) {
      final h = wuerfel(i), x = -35 + 6 * (wuerfel(i + 50) - 0.5) * (1.4 - h);
      c.drawCircle(Offset(x, 4 - h * 26), 0.9 + 0.7 * wuerfel(i + 90), Paint()..color = i % 5 == 0 ? _schnee : const Color(0xFF2C5A4C));
    }
  }

  static void _maleTurm(Canvas c) {
    _steine(c, const Rect.fromLTRB(-13, -46, 15, 30), 8);
    c
      ..drawRect(const Rect.fromLTRB(11, -46, 15, 30), Paint()..color = _dunkel)
      ..drawRect(const Rect.fromLTRB(-14.4, -48, 16.4, -45), Paint()..color = _dunkel);
    _zinnen(c, -14.4, 17, -48);
    // Spitzdach mit Fahne.
    c
      ..drawPath(Path()..moveTo(-9, -50)..lineTo(1, -68)..lineTo(11, -50)..close(), Paint()..color = const Color(0xFF7A3B4C))
      ..drawPath(Path()..moveTo(-9, -50)..lineTo(1, -68)..lineTo(-1.6, -56)..lineTo(-3.4, -53)..close(), Paint()..color = _schnee)
      ..drawLine(const Offset(1, -68), const Offset(1, -75), strich(_fuge, 0.5));
    // Zwei Fenster, darunter das Wappen: Schlägel und Eisen.
    for (final x in const [-7.4, 5.4]) {
      schein(c, Offset(x + 1.6, -37), 9, _warm, 0.4);
      c
        ..drawRRect(RRect.fromLTRBAndCorners(x - 0.6, -41.6, x + 3.8, -33, topLeft: const Radius.circular(2.2), topRight: const Radius.circular(2.2)), Paint()..color = _fuge)
        ..drawRRect(RRect.fromLTRBAndCorners(x, -41, x + 3.2, -33.6, topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6)), Paint()..color = const Color(0xFFFFDD94))
        ..drawRect(Rect.fromLTRB(x + 1.4, -41, x + 1.8, -33.6), Paint()..color = _fuge)
        ..drawRRect(RRect.fromLTRBR(x - 1, -33.4, x + 4.2, -32.4, const Radius.circular(0.5)), Paint()..color = _schnee);
    }
    c
      ..drawPath(Path()..moveTo(-3, -31.6)..lineTo(5, -31.6)..lineTo(5, -26.6)..quadraticBezierTo(4.4, -23.8, 1, -22.6)..quadraticBezierTo(-2.4, -23.8, -3, -26.6)..close(), Paint()..color = const Color(0xFFE8D9A8))
      ..drawLine(const Offset(-1, -25), const Offset(3, -30), strich(const Color(0xFF4A3420), 0.6))
      ..drawLine(const Offset(3, -25), const Offset(-1, -30), strich(const Color(0xFF4A3420), 0.6))
      ..drawLine(const Offset(2.2, -30.8), const Offset(4, -29.2), strich(const Color(0xFF33415F), 1.1))
      ..drawLine(const Offset(-2, -29.2), const Offset(-0.2, -30.8), strich(const Color(0xFF33415F), 1.1));
  }

  /// Das Tor im Turm. Es geht erst auf, wenn du die richtigen zwei Worte gesagt hast.
  static void _torweg(Canvas c, Offset o, Ankunftsstand a) {
    final auf = a.i == _tor && a.mal > 0 ? sanft(a.seit, 1.2, 2.9) : 0.0, bogen = RRect.fromLTRBAndCorners(-6, -20, 8, 2, topLeft: const Radius.circular(7), topRight: const Radius.circular(7));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRRect(bogen.inflate(1.7), Paint()..color = _dunkel)
      ..clipRRect(bogen)
      ..drawRect(const Rect.fromLTRB(-6, -20, 8, 2), Paint()..shader = ui.Gradient.radial(const Offset(1, -7), 15, const [Color(0xFFFFE7AE), Color(0xFFE88F3C), Color(0xFF6B2E2C)], const [0, 0.5, 1]));
    // Drinnen: ein Hof mit Lichterkette.
    c.drawPath(Path()..moveTo(-6, -15)..quadraticBezierTo(1, -11, 8, -15), strich(const Color(0xFF6B2E2C), 0.3));
    for (var i = 0; i < 6; i++) {
      final x = -5.0 + i * 2.4;
      c.drawCircle(Offset(x, -15 + 2 * (1 - (x - 1) * (x - 1) / 49)), 0.55, Paint()..color = const Color(0xFFFFFBE0));
    }
    for (final seite in const [-1.0, 1.0]) {
      final br = 7 * (1 - auf * 0.86), x = seite < 0 ? -6.0 : 8 - br;
      c
        ..drawRect(Rect.fromLTWH(x, -20, br, 22), Paint()..color = mische(const Color(0xFF6A4430), const Color(0xFF3C2520), auf))
        ..drawRect(Rect.fromLTWH(x, -14.6, br, 1), Paint()..color = const Color(0xFF2A2A38))
        ..drawRect(Rect.fromLTWH(x, -4.6, br, 1), Paint()..color = const Color(0xFF2A2A38));
      for (var i = 1; i < 3; i++) {
        c.drawLine(Offset(x + br * i / 3, -20), Offset(x + br * i / 3, 2), strich(const Color(0xFF452A20), 0.3));
      }
      c.drawCircle(Offset(seite < 0 ? x + br - 1.2 : x + 1.2, -8.6), 0.9, strich(const Color(0xFFD7AE5C), 0.4));
    }
    c.restore();
    if (auf > 0) {
      schein(c, o + const Offset(1, -8), 26, _warm, 0.55 * auf);
      c.drawPath(Path()..moveTo(o.dx - 6, o.dy + 0.6)..lineTo(o.dx + 8, o.dy + 0.6)..lineTo(o.dx + 4, o.dy + 8)..lineTo(o.dx - 26, o.dy + 8)..close(), Paint()..color = _warm.withValues(alpha: 0.4 * auf));
    }
    // Laternen neben dem Bogen.
    for (final x in const [-9.6, 11.4]) {
      final m = o + Offset(x, -17);
      schein(c, m, 11, _warm, 0.55);
      c
        ..drawRect(Rect.fromCenter(center: m, width: 2.2, height: 3.2), Paint()..color = const Color(0xFF23202A))
        ..drawRect(Rect.fromCenter(center: m, width: 1.4, height: 2.2), Paint()..color = const Color(0xFFFFF0C0));
    }
  }

  /// Oben auf der Mauer: Sechs Leute, eine Torte und eine Wimpelkette. [o] ist die Mauerkante am Turm.
  static void _oben(Canvas c, Offset o, Ankunftsstand a, double t) {
    final h = a.i == _freunde ? a.her(_freunde) : a.i > _freunde ? 99.0 : -1.0, wink = a.i == _freunde && a.mal > 0 ? 1 - sanft(a.seit, 1.2, 2.2) : 0.0;
    c
      ..save()
      ..translate(o.dx, o.dy);
    // Wimpel zwischen zwei Stangen.
    c
      ..drawLine(const Offset(-52, 0), const Offset(-52, -25), strich(_fuge, 0.6))
      ..drawLine(const Offset(-2, 0), const Offset(-2, -25), strich(_fuge, 0.6));
    double seil(double x) => -25 + 6 * (1 - (x + 27) * (x + 27) / 625) + 0.4 * math.sin(t * 2 + x * 0.2);
    final faden = Path()..moveTo(-52, -25);
    for (var x = -52.0; x <= -2; x += 5) {
      faden.lineTo(x, seil(x));
    }
    c.drawPath(faden, strich(const Color(0xFFEDE3CC), 0.25));
    for (var i = 0; i < 12; i++) {
      final x = -50.0 + i * 4.1, y = seil(x), schwingt = 0.5 * math.sin(t * 3 + i);
      c.drawPath(Path()..moveTo(x - 1.5, y)..lineTo(x + 1.5, y)..lineTo(x + schwingt, y + 3.6)..close(), Paint()..color = _bunt[i % 5]);
    }
    if (h >= 0) {
      for (final (i, g) in _gaeste.indexed) {
        final da = Curves.easeOutBack.transform(((h - 0.3 - i * 0.16) / 0.5).clamp(0.0, 1.0));
        if (da <= 0) continue;
        final x = -48.0 + i * 7.6 + (i > 2 ? 3.6 : 0), huepft = wink * 1.6 * math.sin(t * 9 + i * 1.3).abs();
        c
          ..save()
          ..translate(x, 9 + 20 * (1 - da) - huepft)
          ..scale(i > 3 || i == 1 ? -0.92 : 0.92, 0.92);
        g.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t + i, hand: wink > 0.05 ? Offset(3.4 + 1.7 * math.sin(t * 11 + i), -28.6) : (i.isEven ? Offset(2 + 1.2 * math.sin(t * 5 + i), -27.6) : null), andere: wink > 0.4 && i.isOdd ? Offset(-3 + math.sin(t * 10), -28) : null);
        c.restore();
      }
      _torte(c, const Offset(-22.6, -5.4), h, t);
    }
    c.restore();
  }

  static const _bunt = [Color(0xFFE85D75), Color(0xFFFFD35C), Color(0xFF5CC8B0), Color(0xFFF7F1E4), Color(0xFF8C7BE0)];

  /// Die Zinnen vor den Leuten, und was über die Mauer fällt.
  static void _davor(Canvas c, Offset o, Ankunftsstand a, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    _zinnen(c, -55, 0, 0);
    // Konfetti rieselt nach jedem Winken über die Mauer.
    if (a.i == _freunde && a.mal > 0) {
      for (var i = 0; i < 60; i++) {
        final z = a.seit * (0.7 + 0.5 * wuerfel(i)), x = -50 + 50 * wuerfel(i + 20) + math.sin(z * 4 + i) * 1.6, y = -30 - 12 * math.sin(math.min(1.0, z * 1.8) * math.pi / 2) + 15 * z * z * 0.7 + 6 * wuerfel(i + 40);
        if (y > 30) continue;
        c
          ..save()
          ..translate(x, y)
          ..rotate(z * 6 + i)
          ..drawRect(const Rect.fromLTRB(-0.7, -0.35, 0.7, 0.35), Paint()..color = _bunt[i % 5])
          ..restore();
      }
    }
    c.restore();
  }

  static void _torte(Canvas c, Offset o, double h, double t) {
    final da = Curves.easeOutBack.transform(((h - 1.1) / 0.5).clamp(0.0, 1.0));
    if (da <= 0) return;
    c
      ..save()
      ..translate(o.dx, o.dy + 9 * (1 - da))
      ..drawRRect(RRect.fromLTRBR(-5, -4.6, 5, 1, const Radius.circular(0.8)), Paint()..color = const Color(0xFFF7E3D0))
      ..drawRRect(RRect.fromLTRBR(-5.2, -5.4, 5.2, -3.4, const Radius.circular(1)), Paint()..color = const Color(0xFFE85D75))
      ..drawRect(const Rect.fromLTRB(-5, -1.8, 5, -1.2), Paint()..color = const Color(0xFFE85D75));
    schein(c, const Offset(0, -8), 13, _warm, 0.6 * sanft(h, 1.6, 2.2));
    for (var i = 0; i < 6; i++) {
      final x = -3.9 + i * 1.56, an = h > 1.6 + i * 0.1;
      c.drawRect(Rect.fromLTRB(x - 0.25, -8, x + 0.25, -5.2), Paint()..color = i.isEven ? const Color(0xFF5CC8B0) : const Color(0xFFFFD35C));
      if (an) c.drawOval(Rect.fromCenter(center: Offset(x + 0.15 * math.sin(t * 12 + i), -9), width: 0.8, height: 1.6), Paint()..color = const Color(0xFFFFF3B0));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Leute am Tor

  void _dich(Canvas c, Offset o, Ankunftsstand a, double weg, double w, double t) {
    final winkt = a.i == _freunde && a.mal > 0 ? 1 - sanft(a.seit, 0.9, 1.4) : 0.0, gruesst = a.i == _tor && a.mal > 0 ? stoss(a.seit, 1.4) : 0.0;
    c
      ..save()
      ..translate(o.dx, o.dy);
    _du.male(
      c,
      weg: weg,
      tempo: a.i == _steigen ? a.tempo : 0,
      licht: 0.55 + 0.35 * w,
      zeit: t,
      nickt: a.i == _freunde ? -0.24 : 0.12 * gruesst,
      beugt: a.i == _steigen ? 0.11 * a.tempo : 0,
      hand: winkt > 0.05 ? Offset(3 + 1.8 * math.sin(t * 11), -28) : gruesst > 0.05 ? Offset(3.4 + 1.5 * gruesst, -19 - 6 * gruesst) : null,
    );
    // Der Atem steht in der Luft.
    final h = (t * 0.45) % 1;
    schein(c, Offset(4.4 + h * 5, -23 - h * 2), 1.3 + h * 3, const Color(0xFFFFFFFF), 0.5 * (1 - h));
    c.restore();
  }

  void _derWart(Canvas c, Offset o, Ankunftsstand a, double t) {
    final h = a.i == _tor ? a.her(_tor) : 0.0, hebt = sanft(h, 0.9, 1.4) * (1 - sanft(h, 3.2, 3.8)), froh = a.i == _tor && a.mal > 0 ? sanft(a.seit, 0.2, 0.6) : 0.0, wippt = math.max(hebt, froh);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(-1.06, 1.06);
    _wart.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.95,
      zeit: t,
      nickt: 0.16 * stoss(a.i == _tor && a.mal > 0 ? a.seit - 0.3 : -1, 0.7),
      hand: hebt > 0.02 ? Offset(2.4 + 2.4 * hebt, -13 - 13 * hebt) : const Offset(2.4, -11.6),
      andere: const Offset(1.6, -12),
      amKopf: (c) {
        // Bart, und Augenbrauen wie zwei kleine Besen: ein Stiel, davor die Borsten.
        c.drawPath(Path()..moveTo(-0.7, 0.8)..quadraticBezierTo(1, 0.6, 2.5, 1.0)..quadraticBezierTo(2.7, 3.6, 0.9, 4.2)..quadraticBezierTo(-0.7, 3, -0.7, 0.8)..close(), Paint()..color = const Color(0xFFC9C4B8));
        for (final (x, y, g) in [(0.7, -0.78 - 0.3 * wippt, 1.0), (1.9, -0.85 - 0.3 * wippt, 0.7)]) {
          c
            ..save()
            ..translate(x, y)
            ..scale(g)
            ..rotate(-0.1 - 0.3 * wippt);
          for (var i = 0; i < 7; i++) {
            c.drawLine(const Offset(0, 0), Offset(2.0 + 0.25 * (i % 2), -0.75 + i * 0.25), strich(i.isEven ? const Color(0xFFF0EBDD) : const Color(0xFFB7AF9E), 0.26));
          }
          c
            ..drawLine(const Offset(0.5, -0.3), const Offset(0.5, 0.3), strich(const Color(0xFF8A5A34), 0.3))
            ..restore();
        }
      },
    );
    // Der Schlüsselbund am Gürtel.
    c
      ..drawCircle(const Offset(-2.4, -12), 1.2, strich(const Color(0xFFE2C46C), 0.35))
      ..drawLine(const Offset(-2.8, -11), const Offset(-3.2, -8.4), strich(const Color(0xFFE2C46C), 0.6))
      ..drawLine(const Offset(-2.1, -11), const Offset(-1.8, -8.8), strich(const Color(0xFFC9A64A), 0.6))
      ..restore();
  }

  // ------------------------------------------------------------------ Der Zettel unter der Lupe

  void _maleZettel(Canvas c, Size s, Ankunftsstand a) {
    final geht = a.i == _tor ? sanft(a.her(_tor), 0, 0.45) : 0.0, da = Curves.easeOutBack.transform((a.her(_zettel) / 0.6).clamp(0.0, 1.0)), schmal = s.width < s.height, fertig = a.fertigHer(_zettel);
    final h = schmal ? s.width * 0.8 : s.height * 0.62, mitte = Offset(s.width / 2, s.height * (schmal ? 0.33 : 0.36)), text = zitat(2), k = h / 100;
    c
      ..drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(10, 14, 34, 0.5 * da.clamp(0, 1) * (1 - geht)))
      ..save()
      ..translate(mitte.dx, mitte.dy + s.height * (1 - da + geht))
      ..scale(k);
    // Einmal gefaltet, mit Knick.
    final blatt = Path()..moveTo(-54, -36)..lineTo(-20, -38)..lineTo(30, -36.6)..lineTo(54, -38)..lineTo(53, 2)..lineTo(54, 37)..lineTo(10, 38)..lineTo(-30, 36.6)..lineTo(-53, 38)..lineTo(-54, 6)..close();
    void inhalt(Canvas c, double gross, Color farbe) {
      c
        ..drawPath(blatt, Paint()..color = const Color(0xFFFBF4E0))
        ..drawRect(Rect.fromLTRB(-54, 0, 54, 38), Paint()..color = const Color(0x0F6B4A2A))
        ..drawLine(const Offset(-53.6, 0), const Offset(53.4, 0), strich(const Color(0x336B4A2A), 0.5));
      for (var i = 0; i < 5; i++) {
        c.drawLine(Offset(-50, -27.0 + i * 13), Offset(50, -27.0 + i * 13), strich(const Color(0x226E8FC9), 0.4));
      }
      schreibe(c, text, const Offset(0, -6), gross: gross, farbe: farbe, stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.1), breite: 104);
      schreibe(c, 'M.', const Offset(40, 26), gross: 8, farbe: const Color(0xFF6B1F2A), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1));
    }

    final gross = 4.6 + 6.4 * (fertig >= 0 ? sanft(fertig, 0, 0.6) : 0);
    c.drawPath(blatt.shift(const Offset(1.6, 2.6)), Paint()..color = const Color(0x55000000));
    inhalt(c, gross, const Color(0xFF2B2A44));
    if (fertig >= 0) {
      for (var i = 0; i < 2; i++) {
        final z = sanft(fertig, 0.5 + i * 0.55, 0.9 + i * 0.55), y = 3.4 + i * 3.4;
        if (z > 0) c.drawPath(Path()..moveTo(-44, y)..quadraticBezierTo(-44 + 44 * z, y - 1.6, -44 + 88 * z, y + 0.6 * (i.isEven ? 1 : -1)), strich(const Color(0xFFC9303A), 1.4));
      }
    }
    // Die Lupe: Darunter ist alles gut doppelt so groß.
    final weg = fertig >= 0 ? sanft(fertig, 0.1, 0.8) : 0.0, wo = a.hand ?? (a.spuren.isEmpty ? const Offset(0.7, 0.5) : a.spuren.last);
    final o = Offset((wo.dx * s.width - mitte.dx) / k, (wo.dy * s.height - mitte.dy) / k) + Offset(50 * weg, 70 * weg), blick = Offset(o.dx.clamp(-60.0, 60.0), o.dy.clamp(-44.0, 44.0));
    const radius = 17.0;
    if (weg < 1) {
      final griff = Path()..moveTo(o.dx + 12.4, o.dy + 12.4)..lineTo(o.dx + 32, o.dy + 32);
      c
        ..drawPath(griff.shift(const Offset(1, 2)), strich(const Color(0x44000000), 6))
        ..drawPath(griff, strich(const Color(0xFF6A3A2A), 5.4))
        ..save()
        ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: radius)))
        ..drawRect(Rect.fromCircle(center: o, radius: radius), Paint()..color = const Color(0xFF27345A))
        ..translate(o.dx, o.dy)
        ..scale(2.6)
        ..translate(-blick.dx, -blick.dy);
      inhalt(c, gross, const Color(0xFF16152C));
      c
        ..restore()
        ..drawCircle(o, radius, Paint()..color = const Color(0x14A8D8FF))
        ..drawCircle(o, radius, strich(const Color(0xFFD7AE5C), 2.4))
        ..drawArc(Rect.fromCircle(center: o, radius: radius - 3.4), -2.6, 0.9, false, strich(const Color(0x99FFFFFF), 1.4));
    }
    c.restore();
  }
}
