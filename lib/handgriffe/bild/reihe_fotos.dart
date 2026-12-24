import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart';
import 'stift.dart';

/// Sechsmal dieselbe Wiese im Freibad, vom ersten Spatenstich bis zum fünfzigsten Geburtstag. Immer vom selben Fleck aus
/// geknipst: links der Turm, rechts das Kassenhaus, davor das, was wächst. Vierzig breit, dreißig hoch.
abstract final class Reihenfotos {
  static final _figuren = FigurePainter();
  static const _boden = 15.0;

  static void male(Canvas c, String motiv, LookDef? Function(String) look) {
    const bild = Rect.fromLTWH(0, 0, 40, 30);
    final i = const {'loch': 0, 'turm': 1, 'kasse': 2, 'bagger': 3, 'band': 4, 'jubel': 5}[motiv] ?? 0, s = Stift(c, 7);
    c.saveLayer(bild, Paint()..colorFilter = _alt[i]);
    _wiese(c, s, i);
    switch (i) {
      case 0:
        _loch(c, s);
      case 1:
        _becken(s, voll: true);
        _turm(s, 8, geruest: true);
        _kassenhaus(c, s, i, look);
      case 2:
        _becken(s, voll: true);
        _turm(s, 8);
        _kassenhaus(c, s, i, look);
      case 3:
        _turm(s, 8);
        _kassenhaus(c, s, i, look);
        _bagger(c, s);
      case 4:
        _turm(s, 20.5, klein: true);
        _kassenhaus(c, s, i, look);
        _halle(c, s);
      case 5:
        _turm(s, 20.5, klein: true);
        _kassenhaus(c, s, i, look);
        _halle(c, s, fest: true);
    }
    c.restore();
    _alterung(c, s, i, bild);
  }

  // --- Farben der Zeit ---------------------------------------------------------

  static ColorFilter _matrix(double sepia, double hell, double satt, {double rot = 0, double blau = 0}) {
    // Erst entsättigt, dann braun eingefärbt.
    const l = [0.3, 0.59, 0.11];
    List<double> zeile(int k, double ziel, double plus) => [
      for (var j = 0; j < 3; j++) ((j == k ? satt : 0) + l[j] * (1 - satt)) * (1 - sepia) + l[j] * sepia * ziel,
      0,
      hell * 255 + plus,
    ];
    return ColorFilter.matrix([...zeile(0, 1.1, rot), ...zeile(1, 0.94, 0), ...zeile(2, 0.72, blau), 0, 0, 0, 1, 0]);
  }

  static final _alt = [
    _matrix(0.95, 0.04, 0.1),
    _matrix(0.85, 0.03, 0.2),
    _matrix(0.35, 0.02, 0.45, rot: 6),
    _matrix(0.18, 0.03, 0.75, rot: 14, blau: -10),
    _matrix(0.05, 0.01, 0.95, rot: 10, blau: 4),
    _matrix(0, 0, 1.08),
  ];

  static void _alterung(Canvas c, Stift s, int i, Rect r) {
    c.drawRect(r, Paint()..shader = RadialGradient(radius: 0.85, colors: [const Color(0x00000000), Color.fromRGBO(40, 24, 8, 0.34 - i * 0.045)], stops: const [0.62, 1]).createShader(r));
    if (i < 3) {
      for (var k = 0; k < 14 - i * 4; k++) {
        s.kreis(Offset(s.z.naechste() * 40, s.z.naechste() * 30), 0.05 + s.z.naechste() * 0.14, const Color(0x66FFF6E0));
      }
      // Ein Knick in der Ecke.
      s
        ..strich(Offset(40, 5.0 - i), Offset(35.0 + i, 0), const Color(0x88FFF8E8), 0.12)
        ..strich(Offset(40, 5.2 - i), Offset(34.8 + i, 0), const Color(0x44402008), 0.12);
    }
    if (i == 3) {
      // Hier hat einmal Licht in die Kamera geschienen.
      c.drawRect(r, Paint()..shader = const LinearGradient(colors: [Color(0x66FF9A4A), Color(0x00FF9A4A)], stops: [0, 0.22]).createShader(r));
    }
  }

  // --- Was bleibt ----------------------------------------------------------------

  static void _wiese(Canvas c, Stift s, int i) {
    const r = Rect.fromLTWH(0, 0, 40, 30);
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF7DB4DA), Color(0xFFD8E8EC)], stops: [0, 0.5]).createShader(r));
    for (final (x, y, g) in const [(7.0, 4.0, 1.0), (18.0, 2.6, 0.7), (33.0, 4.6, 1.1)]) {
      final x2 = (x + i * 5.3) % 40;
      for (final (dx, dy, q) in const [(-1.6, 0.3, 1.0), (0.0, 0.0, 1.5), (1.7, 0.4, 1.0)]) {
        s.kreis(Offset(x2 + dx * g, y + dy * g), q * g, const Color(0xCCFFFFFF));
      }
    }
    // Die Bäume hinten werden auch größer, aber darauf achtet niemand.
    for (var k = 0; k < 11; k++) {
      final x = k * 4.1 + s.z.naechste() * 2 - 1, h = 2.2 + s.z.naechste() * 1.4 + i * 0.32;
      s
        ..kreis(Offset(x, _boden - h * 0.7), h * 0.72, misch(const Color(0xFF55794C), const Color(0xFF3E6242), s.z.naechste()))
        ..kreis(Offset(x - h * 0.2, _boden - h * 0.9), h * 0.42, const Color(0x3390B070));
    }
    c.drawRect(const Rect.fromLTRB(0, _boden, 40, 30), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF8DB05E), Color(0xFF5F8A42)]).createShader(const Rect.fromLTRB(0, _boden, 40, 30)));
    for (var k = 0; k < 170; k++) {
      final y = _boden + math.pow(s.z.naechste(), 0.7) * 15, x = s.z.naechste() * 40, h = 0.2 + (y - _boden) * 0.04;
      s.strich(Offset(x, y), Offset(x + (s.z.naechste() - 0.5) * 0.3, y - h), s.z.naechste() < 0.5 ? const Color(0x55CBE08E) : const Color(0x552E5226), 0.08);
    }
  }

  static void _becken(Stift s, {required bool voll}) {
    final p = vieleck(const [Offset(1, 20), Offset(17, 20), Offset(19, 24.4), Offset(-2, 24.4)]);
    s
      ..koerper(vieleck(const [Offset(0, 19.4), Offset(17.6, 19.4), Offset(20.2, 25.2), Offset(-3, 25.2)]), const Color(0xFFDCD6C8), h: 0.2)
      ..koerper(p, const Color(0xFF4FA3B8), h: 0, glanz: 0.3);
    for (var k = 0; k < 9; k++) {
      final y = 20.6 + k * 0.42, x = 1 + s.z.naechste() * 13;
      s.strich(Offset(x, y), Offset(x + 1.4 + s.z.naechste() * 2, y), const Color(0x88FFFFFF), 0.1);
    }
  }

  /// Der Zehner: eine Säule mit drei Brettern und einer Leiter.
  static void _turm(Stift s, double x, {bool geruest = false, bool klein = false}) {
    final k = klein ? 0.62 : 1.0, fuss = klein ? 15.6 : 20.0, h = 16.5 * k;
    Offset q(double dx, double dy) => Offset(x + dx * k, fuss - dy * k);
    s.koerper(vieleck([q(-0.9, 0), q(0.9, 0), q(0.7, h / k), q(-0.7, h / k)]), const Color(0xFFD9D3C4), h: 0.4);
    for (final (y, l) in const [(6.0, 3.4), (10.6, 4.0), (15.8, 5.0)]) {
      s
        ..koerper(vieleck([q(-1.6, y), q(l, y), q(l, y + 0.6), q(-1.6, y + 0.6)]), const Color(0xFFEAE6DA), h: 0.4)
        ..strich(q(-1.5, y + 0.6), q(-1.5, y + 2.1), const Color(0xFF8A9AA0), 0.12 * k)
        ..strich(q(l * 0.55, y + 0.6), q(l * 0.55, y + 2.1), const Color(0xFF8A9AA0), 0.12 * k)
        ..strich(q(-1.5, y + 2.1), q(l * 0.55, y + 2.1), const Color(0xFF8A9AA0), 0.14 * k);
    }
    s
      ..strich(q(-1.9, 0), q(-1.9, 16.4), const Color(0xFF8A9AA0), 0.14 * k)
      ..strich(q(-1.2, 0), q(-1.2, 16.4), const Color(0xFF8A9AA0), 0.14 * k);
    for (var y = 0.6; y < 16.4; y += 0.7) {
      s.strich(q(-1.9, y), q(-1.2, y), const Color(0xFF8A9AA0), 0.1 * k);
    }
    if (!geruest) return;
    // Rundherum Stangen, Bretter und Kreuze.
    const holz = Color(0xFFA87B48);
    for (final dx in const [-3.6, -0.6, 2.6, 5.8]) {
      s.strang(Path()..moveTo(x + dx, fuss + 0.6)..lineTo(x + dx, fuss - 18.4), holz, 0.3, h: 0.3);
    }
    for (var y = 3.0; y < 18.6; y += 3.8) {
      s
        ..koerper(Path()..addRect(Rect.fromLTRB(x - 4.2, fuss - y - 0.18, x + 6.4, fuss - y + 0.18)), ton(holz, 0.12), h: 0.3)
        ..strich(Offset(x - 3.6, fuss - y), Offset(x - 0.6, fuss - y - 3.6), ton(holz, -0.15), 0.18)
        ..strich(Offset(x + 5.8, fuss - y), Offset(x + 2.6, fuss - y - 3.6), ton(holz, -0.15), 0.18);
    }
  }

  // --- Das Kassenhaus und die Hecke ------------------------------------------------

  static const _haus = Rect.fromLTRB(23.6, 11.2, 34.4, 22), _fenster = Rect.fromLTRB(26, 13.8, 32, 17.6);

  static void _kassenhaus(Canvas c, Stift s, int i, LookDef? Function(String) look) {
    if (i < 5) {
      s
        ..schatten(ovalPfad(const Offset(29.4, 22.2), 13, 1.6), h: 0.6)
        ..koerper(Path()..addRect(_haus), const Color(0xFFE9DDBE), h: 0.4);
      for (var y = 12.6; y < 22; y += 1.35) {
        s.strich(Offset(_haus.left, y), Offset(_haus.right, y), const Color(0x33806A40), 0.1);
      }
      s
        ..koerper(vieleck(const [Offset(22.4, 11.6), Offset(24.6, 7.4), Offset(33.4, 7.4), Offset(35.6, 11.6)]), const Color(0xFFB4553A), h: 0.7)
        ..strich(const Offset(23.3, 9.9), const Offset(34.7, 9.9), const Color(0x55401408), 0.14)
        ..strich(const Offset(24, 8.6), const Offset(34, 8.6), const Color(0x55401408), 0.14)
        ..koerper(Path()..addRect(const Rect.fromLTRB(28.7, 5.2, 29.2, 7.6)), const Color(0xFF8A9AA0), h: 0.2)
        ..koerper(vieleck(const [Offset(29.2, 5.2), Offset(32.4, 5.9), Offset(29.2, 6.7)]), const Color(0xFF3F8FB0), h: 0.3)
        ..koerper(Path()..addRect(_fenster.inflate(0.5)), const Color(0xFFF6F2E6), h: 0.3);
      c.drawRect(_fenster, Paint()..color = const Color(0xFF3A3A38));
      if (i == 2) {
        // Herr Lindemann, viel jünger und genauso gewissenhaft.
        final mann = look('lindemann') ?? const LookDef(coat: '#3c5a78', hat: 'cap', hair: '#4a3626');
        c
          ..save()
          ..clipRect(_fenster);
        _figur(c, LookDef(coat: mann.coat, skin: mann.skin, hair: '#4a3626', hat: 'cap', build: mann.build), const Offset(29, 22.8), 0.142, zeit: 1);
        c.restore();
      } else if (i != 1) {
        s.koerper(Path()..addRect(_fenster), const Color(0xFFB8A070), h: 0);
        for (var x = _fenster.left + 1; x < _fenster.right; x += 1) {
          s.strich(Offset(x, _fenster.top), Offset(x, _fenster.bottom), const Color(0x66503818), 0.12);
        }
      }
      s.koerper(Path()..addRect(const Rect.fromLTRB(25, 17.6, 33, 18.3)), const Color(0xFFC99A5E), h: 0.5);
    }
    switch (i) {
      case 1:
        for (var k = 0; k < 5; k++) {
          final o = Offset(21.6 + k * 3.9, 24.6);
          _busch(s, o, 1.5, 2.9, k);
          // Jeder hat eine Schleife bekommen.
          s
            ..koerper(vieleck([o + const Offset(0, -1), o + const Offset(-0.95, -1.6), o + const Offset(-0.95, -0.4)]), const Color(0xFFF6F2EA), h: 0.15)
            ..koerper(vieleck([o + const Offset(0, -1), o + const Offset(0.95, -1.6), o + const Offset(0.95, -0.4)]), const Color(0xFFF6F2EA), h: 0.15)
            ..kreis(o + const Offset(0, -1), 0.28, const Color(0xFFE4DCCB));
        }
      case 2:
        for (var k = 0; k < 6; k++) {
          _busch(s, Offset(20.6 + k * 3.5, 24.3), 2.1, 5.8 - (k.isOdd ? 0.5 : 0), k);
        }
      case 3:
        for (var k = 0; k < 6; k++) {
          _busch(s, Offset(21.8 + k * 3.4, 24.4), 2.3, const [9.6, 9.0, 8.2, 8.0, 9.4, 11.0][k], k);
        }
      case 4:
        for (var k = 0; k < 9; k++) {
          _busch(s, Offset(20.4 + k * 2.6, 22.6), 2.3, 12.8 + (k % 3) * 0.7, k);
        }
      case 5:
        for (var k = 0; k < 9; k++) {
          _busch(s, Offset(20 + k * 2.6, 23), 2.5, 18.2 + (k % 3) * 0.9, k);
        }
    }
  }

  /// Ein Stück Hecke: steht mit dem Fuß bei [o], [b] halb breit, [h] hoch.
  static void _busch(Stift s, Offset o, double b, double h, int n) {
    final z = Stift(s.c, 90 + n * 7).z, p = <Offset>[];
    const ecken = 26;
    for (var k = 0; k < ecken; k++) {
      final w = k / ecken * 2 * math.pi, r = 0.92 + z.naechste() * 0.16;
      // Fast ein Kasten: Irgendwann hat sie einmal jemand geschnitten.
      double form(double v) => v.sign * math.pow(v.abs(), 0.6);
      p.add(o + Offset(form(math.cos(w)) * b * r, -h / 2 + form(math.sin(w)) * h / 2 * r));
    }
    final weich = Stift.weich(p);
    s
      ..schatten(ovalPfad(o, b * 2.1, 0.8), h: 0.3)
      ..koerper(weich, const Color(0xFF4E7F3C), h: 0.4, tief: 0.34);
    s.c
      ..save()
      ..clipPath(weich);
    for (var k = 0; k < (b * h * 9).round(); k++) {
      final q = o + Offset((z.naechste() * 2 - 1) * b, -z.naechste() * h), hell = z.naechste() * 0.6 + (q.dy < o.dy - h * 0.6 ? 0.3 : 0);
      s.c.drawOval(Rect.fromCenter(center: q, width: 0.55, height: 0.34), Paint()..color = misch(const Color(0xFF34602C), const Color(0xFF9CC065), hell).withValues(alpha: 0.8));
    }
    s.c.restore();
  }

  // --- Was jeweils los ist -----------------------------------------------------------

  static void _loch(Canvas c, Stift s) {
    // Der Zaun, Latte für Latte.
    for (final y in const [13.4, 15.0]) {
      s.koerper(Path()..addRect(Rect.fromLTRB(0, y, 40, y + 0.35)), const Color(0xFFB08A58), h: 0.2);
    }
    for (var x = 0.6; x < 40; x += 1.5) {
      s.koerper(vieleck([Offset(x, 16.6), Offset(x, 12.6), Offset(x + 0.4, 12), Offset(x + 0.8, 12.6), Offset(x + 0.8, 16.6)]), const Color(0xFFC49C66), h: 0.25);
    }
    final hinten = <int>[for (var i = 0; i < 6; i++) i];
    void leute(double y, double k, int ab) {
      for (final i in hinten) {
        final x = 4.4 + i * 6.2 + (ab == 0 ? 0 : 1.2), h = ab + i;
        final l = LookDef(
          coat: const ['#5a5a50', '#7a6a4a', '#3e4a5a', '#8a7a60', '#4a5040', '#6a5a5a'][h % 6],
          hair: const ['#3b2a20', '#8a5a2e', '#1f1a18', '#b8a27a'][h % 4],
          hat: const ['cap', 'none', 'kopftuch', 'fedora', 'none', 'cap', 'bun'][h % 7],
          build: const ['normal', 'broad', 'slim', 'tall', 'small'][h % 5],
          outfit: h % 7 == 2 || h % 7 == 6 ? 'dress' : 'suit',
        );
        _figur(c, l, Offset(x, y), k, zeit: h * 1.0, blick: i < 3 ? 0.5 : 1.0, tat: h % 5 == 3 ? Taetigkeit.winken : Taetigkeit.geben);
        // Der Spaten steht neben jedem, der Griff in Handhöhe.
        final o = Offset(x + 1.65 * k / 0.12, y);
        s
          ..strich(o, o - Offset(0, 5.4 * k / 0.12), const Color(0xFF8A6236), 0.26)
          ..strich(o - Offset(0.5, 5.4 * k / 0.12), o - Offset(-0.5, 5.4 * k / 0.12), const Color(0xFF8A6236), 0.3)
          ..metall(vieleck([o + const Offset(-0.6, -1.6), o + const Offset(0.6, -1.6), o + const Offset(0.55, 0), o + const Offset(0, 0.6), o + const Offset(-0.55, 0)]), const Color(0xFF9AA0A4), h: 0.2);
      }
    }

    leute(18.4, 0.125, 0);
    // Das Loch, sehr ernst genommen und noch nicht sehr tief.
    s
      ..koerper(s.klecks(const Offset(20, 21.6), 17, 2.9, unruhe: 0.08), const Color(0xFFA87F50), h: 0.2)
      ..koerper(s.klecks(const Offset(20, 21.7), 14.6, 2, unruhe: 0.08), const Color(0xFF5A3E24), h: 0, glanz: 0, tief: 0.4)
      ..koerper(s.klecks(const Offset(35.4, 21), 4, 2, unruhe: 0.12), const Color(0xFFB48A5A), h: 0.6);
    leute(27.6, 0.15, 6);
  }

  static void _bagger(Canvas c, Stift s) {
    const gelb = Color(0xFFE8B030);
    // Er hat schon angefangen: ein Haufen Erde und ein Graben.
    s
      ..koerper(s.klecks(const Offset(7, 25.4), 7.4, 1.2), const Color(0xFF6A4A2C), h: 0, tief: 0.4)
      ..koerper(s.klecks(const Offset(2.6, 23.4), 3.6, 2.4, unruhe: 0.12), const Color(0xFF9A7048), h: 0.5);
    // Ketten.
    s.koerper(eckPfad(const Offset(15, 23), 8.6, 2.4, 1.2), const Color(0xFF3A3A3C), h: 0.6);
    for (final x in const [11.9, 13.9, 16.1, 18.1]) {
      s.metall(kreisPfad(Offset(x, 23), 0.75), const Color(0xFF8A8A8C), h: 0.1);
    }
    s
      ..koerper(eckPfad(const Offset(15.6, 19.9), 7.6, 3.6, 0.5), gelb, h: 0.6)
      ..koerper(vieleck(const [Offset(12, 18.4), Offset(12.6, 14.2), Offset(15.6, 14.2), Offset(15.8, 18.4)]), gelb, h: 0.5)
      ..glas(vieleck(const [Offset(12.6, 18), Offset(13.1, 14.9), Offset(15, 14.9), Offset(15.1, 18)]), const Color(0xFFBFDDE4), dichte: 0.6)
      ..strich(const Offset(17, 20.4), const Offset(19, 20.4), const Color(0xFF7A5A10), 0.2)
      ..strich(const Offset(17, 19.8), const Offset(19, 19.8), const Color(0xFF7A5A10), 0.2);
    // Ausleger, Stiel und Löffel.
    s
      ..strang(Path()..moveTo(12.4, 19)..quadraticBezierTo(8.6, 13.6, 5.6, 13.4), gelb, 1.2, h: 0.5)
      ..strang(Path()..moveTo(5.6, 13.4)..lineTo(4.4, 19.4), ton(gelb, -0.1), 0.9, h: 0.5)
      ..strang(Path()..moveTo(10, 15.6)..lineTo(6.2, 14.4), const Color(0xFFC8CCD0), 0.3)
      ..koerper(vieleck(const [Offset(3.2, 19), Offset(5.8, 19), Offset(6.2, 21), Offset(4.6, 22), Offset(3, 21.2)]), const Color(0xFF6A6A6E), h: 0.4);
    for (final x in const [3.4, 4.2, 5.0]) {
      s.koerper(vieleck([Offset(x, 21.4), Offset(x + 0.5, 21.6), Offset(x + 0.1, 22.5)]), const Color(0xFF8A8A8E), h: 0.1);
    }
    _figur(c, const LookDef(coat: '#d8702a', hat: 'cap', headColor: '#f0c83a', build: 'broad'), const Offset(9.4, 28.6), 0.14, zeit: 2, tat: Taetigkeit.winken, blick: 0.5);
  }

  /// Die neue Kasse: flach, viel Glas, sehr stolz.
  static void _halle(Canvas c, Stift s, {bool fest = false}) {
    s
      ..schatten(ovalPfad(const Offset(9, 22.4), 20, 1.4), h: 0.5)
      ..koerper(Path()..addRect(const Rect.fromLTRB(-1, 12, 17, 22)), const Color(0xFFE6EAEA), h: 0.5)
      ..koerper(Path()..addRect(const Rect.fromLTRB(-1, 10.4, 18.4, 12.4)), const Color(0xFF2F86A0), h: 0.8);
    for (var x = 0.4; x < 16; x += 3.2) {
      s.glas(Path()..addRect(Rect.fromLTRB(x, 13.6, x + 2.7, 21.4)), const Color(0xFF9CCBD6), dichte: 0.6);
    }
    s
      ..koerper(eckPfad(const Offset(8.2, 11.4), 5, 1.1, 0.5), const Color(0xFFF6F2E6), h: 0.2)
      ..linie(Path()..moveTo(6.4, 11.5)..quadraticBezierTo(7, 11, 7.6, 11.5)..quadraticBezierTo(8.2, 12, 8.8, 11.5)..quadraticBezierTo(9.4, 11, 10, 11.5), const Color(0xFF2F86A0), 0.24);
    LookDef l(int h) => LookDef(coat: const ['#c84a4a', '#3a7ab0', '#e0a030', '#5a9a5a', '#8a5aa0', '#e8e4d8'][h % 6], hair: const ['#3b2a20', '#b8a27a', '#1f1a18', '#a8502a'][h % 4], skin: const ['#e8c2a4', '#b98563', '#e0b89a', '#8e5e40'][h % 4], build: const ['normal', 'tall', 'child', 'broad', 'slim'][h % 5], outfit: h.isOdd ? 'dress' : 'suit');
    if (!fest) {
      for (var i = 0; i < 4; i++) {
        _figur(c, l(i), Offset(2 + i * 4.6, 25), 0.13, zeit: i * 1.0, tat: i == 1 ? Taetigkeit.winken : Taetigkeit.keine);
      }
      // Das Band und wer es durchschneiden darf.
      for (final x in const [0.8, 18.6]) {
        s.metall(Path()..addRect(Rect.fromLTRB(x - 0.2, 22.4, x + 0.2, 27.4)), const Color(0xFFD9AE5C), h: 0.3);
      }
      final band = Path()
        ..moveTo(0.8, 23)
        ..quadraticBezierTo(9.6, 26, 18.6, 23);
      s
        ..strang(band, const Color(0xFFE05A34), 0.9, h: 0.5)
        ..koerper(vieleck(const [Offset(9.7, 24.6), Offset(7.4, 23.2), Offset(7.4, 26)]), const Color(0xFFE8683E), h: 0.3)
        ..koerper(vieleck(const [Offset(9.7, 24.6), Offset(12, 23.2), Offset(12, 26)]), const Color(0xFFE8683E), h: 0.3)
        ..kreis(const Offset(9.7, 24.6), 0.6, const Color(0xFFC84A24));
      _figur(c, const LookDef(coat: '#26262c', hair: '#8a8a88', build: 'broad'), const Offset(15.4, 28.6), 0.15, zeit: 3, tat: Taetigkeit.geben, blick: 1.2);
      s
        ..strich(const Offset(12.6, 24.1), const Offset(14.2, 24.9), const Color(0xFFD8DCE0), 0.26)
        ..strich(const Offset(12.6, 25), const Offset(14.2, 24.2), const Color(0xFFD8DCE0), 0.26);
      return;
    }
    // Fünfzig Jahre: Wimpel, eine Fünf und eine Null aus Folie, und Ballons.
    final leine = Path()
      ..moveTo(0, 9)
      ..quadraticBezierTo(12, 14.5, 24, 8);
    s.linie(leine, const Color(0xFF6A5A40), 0.14);
    const bunt = [Color(0xFFE8683E), Color(0xFFF0C040), Color(0xFF4FA3B8), Color(0xFF7FB05A), Color(0xFFD87AA8)];
    for (final m in leine.computeMetrics()) {
      for (var k = 0; k < 11; k++) {
        final o = m.getTangentForOffset(m.length * (k + 0.5) / 11)!.position;
        s.koerper(vieleck([o + const Offset(-0.75, 0), o + const Offset(0.75, 0), o + const Offset(0, 1.7)]), bunt[k % 5], h: 0.15);
      }
    }
    for (var i = 0; i < 6; i++) {
      _figur(c, l(i + 1), Offset(2.4 + i * 3.5, 26.4 + (i.isOdd ? 1.6 : 0)), 0.14, zeit: i * 1.3, tat: const [Taetigkeit.hurra, Taetigkeit.winken, Taetigkeit.lachen][i % 3]);
    }
    final zahl = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fuenf = Path()
          ..moveTo(28.4, 13.4)
          ..lineTo(25.4, 13.4)
          ..lineTo(25.1, 16.6)
          ..cubicTo(26.4, 15.8, 28.9, 16.2, 28.7, 18.4)
          ..cubicTo(28.5, 20.6, 26, 20.8, 24.9, 19.6),
        null_ = Path()..addOval(const Rect.fromLTRB(31, 13.4, 35, 20.2));
    for (final p in [fuenf, null_]) {
      c
        ..drawPath(p.shift(const Offset(0.2, 0.3)), zahl..color = const Color(0x66302008))
        ..drawPath(p, zahl..color = const Color(0xFFE0A62E));
      s.linie(p.shift(const Offset(-0.3, -0.35)), const Color(0xCCFFF0B8), 0.4);
    }
    s
      ..strich(const Offset(26.8, 21), const Offset(27, 28), const Color(0x99FFFFFF), 0.1)
      ..strich(const Offset(33, 21), const Offset(32.8, 28), const Color(0x99FFFFFF), 0.1);
    for (final (k, o) in const [Offset(22, 12), Offset(37.6, 9.6), Offset(23.6, 7.4), Offset(34.4, 6.4), Offset(29.6, 9.4), Offset(38, 17), Offset(20.6, 17.6)].indexed) {
      s
        ..linie(Path()..moveTo(o.dx, o.dy + 1.9)..quadraticBezierTo(o.dx + 0.8, o.dy + 5, o.dx - 0.2, o.dy + 8), const Color(0x99FFFFFF), 0.1)
        ..koerper(ovalPfad(o, 3, 3.6), bunt[k % 5], h: 0.4, glanz: 0.34)
        ..kreis(o + const Offset(-0.7, -0.9), 0.4, const Color(0xAAFFFFFF));
    }
  }

  static void _figur(Canvas c, LookDef l, Offset o, double k, {double zeit = 0, double blick = math.pi / 4, Taetigkeit tat = Taetigkeit.keine}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    _figuren.standing(c, Offset.zero, FigureLook.fromLook(l), facing: blick, ruhe: zeit, shadow: true, taetigkeit: tat, taetigkeitsGrad: tat == Taetigkeit.keine ? 0 : 1, taetigkeitsZeit: zeit);
    c.restore();
  }
}
