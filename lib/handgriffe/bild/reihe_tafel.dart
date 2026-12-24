import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart';
import '../../stil/schriften.dart' show MSchriftFamilie;
import '../../ui/widgets/portrait.dart';
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Sechs Fotos von einer Feier im Schlosskeller, aus einem kleinen Drucker, der nur Schwarz kann und keine Uhrzeit. Auf jedem
/// hält jemand denselben Teller ins Bild, und das Mandelgebäck darauf wird nicht mehr.
abstract final class Reihentafel {
  static const _haufen = {
    'glas': [5, 4, 3, 2, 1],
    'kerzen': [5, 4, 3],
    'ritter': [5, 3],
    'russ': [5, 1],
    'umschlag': [3],
    'samt': <int>[],
  };
  static Iterable<String> get motive => _haufen.keys;

  static const _bild = Rect.fromLTWH(0, 0, 36, 34);
  static const _tinte = Color(0xFF20242E), _papier = Color(0xFFF3F1EA);
  static const _magnete = [Color(0xFFD9503C), Color(0xFFE8B23A), Color(0xFF3F8FB0), Color(0xFF6FA85A), Color(0xFFB06AA6), Color(0xFFE07A3C)];
  static final _figuren = FigurePainter();

  /// Ein Zettel um seine Mitte, 38 mal 42.
  static void male(Canvas c, String motiv, int i, LookDef? Function(String) look) {
    final s = Stift(c, 410 + i), z = s.z;
    // Unten abgerissen, an den kleinen Zähnen des Druckers.
    final rand = <Offset>[const Offset(-18.6, -20.4), const Offset(18.6, -20.4)];
    for (var x = 18.6; x > -18.6; x -= 0.93) {
      rand
        ..add(Offset(x, 20.2 + z.zwischen(-0.08, 0.08)))
        ..add(Offset(x - 0.46, 19.6));
    }
    rand.add(const Offset(-18.6, 20.2));
    s.papier(vieleck(rand), _papier, h: 0.8, fasern: 16);
    c
      ..save()
      ..translate(-_bild.width / 2, -19.3)
      ..clipRect(_bild);
    _druck(c, () {
      switch (motiv) {
        case 'glas':
          _glas(c, s, look);
        case 'kerzen':
          _kerzen(c, s, look);
        case 'ritter':
          _selbst(c, s, look);
        case 'russ':
          _russ(c, s, look);
        case 'umschlag':
          _umschlag(c, s, look);
        default:
          _samt(c, s);
      }
      _teller(c, s, _haufen[motiv] ?? const [], motiv);
      if (motiv == 'russ') _flocken(s, 80);
    });
    c.restore();
    _fuss(c, s);
    s
      ..metall(kreisPfad(const Offset(0, -18.3), 1.9), ton(_magnete[i % _magnete.length], -0.15), h: 0.9, kante: 0)
      ..koerper(kreisPfad(const Offset(0, -18.4), 1.66), _magnete[i % _magnete.length], h: 0, glanz: 0.34)
      ..kreis(const Offset(-0.55, -18.95), 0.42, const Color(0xB3FFFFFF));
  }

  /// Wo sonst die Uhrzeit steht.
  static void _fuss(Canvas c, Stift s) {
    final t = TextPainter(
      text: const TextSpan(text: '--:--', style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 3.4, height: 1, letterSpacing: 0.3, color: _tinte)),
      textDirection: TextDirection.ltr,
    )..layout();
    t
      ..paint(c, Offset(17.4 - t.width, 15.5))
      ..dispose();
    s.schrift(const Rect.fromLTRB(-17.4, 15.6, 2, 18.8), 2, _tinte.withValues(alpha: 0.7), gedruckt: true);
  }

  // ------------------------------------------------------------------ Der Drucker

  static ColorFilter _grau() {
    const zeile = [0.36, 0.52, 0.12, 0.0, 0.0];
    return const ColorFilter.matrix([...zeile, ...zeile, ...zeile, 0, 0, 0, 1, 0]);
  }

  static ColorFilter _hart(double k) {
    final m = 255 * (0.5 - 0.5 * k);
    return ColorFilter.matrix([k, 0, 0, 0, m, 0, k, 0, 0, m, 0, 0, k, 0, m, 0, 0, 0, 1, 0]);
  }

  static ColorFilter _farbe() {
    double d(double a, double b) => b - a;
    return ColorFilter.matrix([
      d(_tinte.r, _papier.r), 0, 0, 0, _tinte.r * 255, //
      0, d(_tinte.g, _papier.g), 0, 0, _tinte.g * 255, //
      0, 0, d(_tinte.b, _papier.b), 0, _tinte.b * 255, //
      0, 0, 0, 1, 0,
    ]);
  }

  /// Ein Punkt des Rasters, in der Mitte hell.
  static final _punkt = rastere(const Size(32, 32), (c) {
    const r = Rect.fromLTWH(0, 0, 32, 32);
    c
      ..drawRect(r, Paint()..color = const Color(0xFF000000))
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, 22, const [Color(0xFFFFFFFF), Color(0xFF000000)]));
  });

  /// Grau, in Punkte zerlegt und mit blauschwarzer Tinte.
  static void _druck(Canvas c, VoidCallback male) {
    const weit = 0.5;
    c
      ..saveLayer(_bild, Paint()..colorFilter = _farbe())
      ..saveLayer(_bild, Paint()..colorFilter = _hart(2.6))
      ..saveLayer(_bild, Paint()..colorFilter = _grau());
    male();
    c
      ..restore()
      ..drawRect(
        _bild,
        Paint()
          ..color = const Color(0x40000000)
          ..shader = ui.ImageShader(_punkt, TileMode.repeated, TileMode.repeated, ((Matrix4.identity()..rotateZ(math.pi / 4))..scaleByDouble(weit / 32, weit / 32, 1, 1)).storage, filterQuality: FilterQuality.medium),
      )
      ..restore()
      // Zwei Punkte im Druckkopf sind seit Jahren kaputt.
      ..drawRect(const Rect.fromLTWH(27.3, 0, 0.12, 34), Paint()..color = const Color(0xCCFFFFFF))
      ..drawRect(const Rect.fromLTWH(5.1, 0, 0.09, 34), Paint()..color = const Color(0x99FFFFFF))
      ..restore();
  }

  // ------------------------------------------------------------------ Der Teller

  static const _platz = Offset(25.4, 29.4);

  /// Reihe für Reihe gestapelt, und irgendeine Hand hält ihn hoch.
  static void _teller(Canvas c, Stift s, List<int> haufen, String motiv) {
    const o = _platz;
    final nr = _haufen.keys.toList().indexOf(motiv), russig = nr >= 3;
    // Ein heller Hof trennt ihn vom Bild dahinter.
    c.drawOval(Rect.fromCenter(center: o - const Offset(0, 1.6), width: 20, height: 9.4), Paint()
      ..color = const Color(0x99FFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    // Unterarm und Finger, jedes Mal ein anderer Ärmel.
    final stoff = const [Color(0xFF8C8C8C), Color(0xFF3A3A3A), Color(0xFFD8D8D8), Color(0xFF555555), Color(0xFFB8B8B8), Color(0xFF6E6E6E)][nr % 6];
    s
      ..koerper(vieleck([o + const Offset(-1.6, 3.4), o + const Offset(4.6, 2.2), o + const Offset(9.5, 9), o + const Offset(1.6, 9)]), stoff, h: 0.4)
      ..koerper(gedreht(eckPfad(Offset.zero, 6.4, 1.5, 0.5), -0.2, o + const Offset(1.5, 3.2)), ton(stoff, 0.3), h: 0.2);
    s
      ..koerper(ovalPfad(o, 18.4, 5.2), const Color(0xFFF2F2F2), h: 0.6, glanz: 0.3, tief: 0.34, kante: 0.3)
      ..linie(ovalPfad(o - const Offset(0, 0.2), 13.6, 3.4), const Color(0xFF9A9A9A), 0.24)
      ..linie(ovalPfad(o, 16.8, 4.5), const Color(0xFF6A6A6A), 0.2);
    for (final (x, w) in const [(-4.8, 0.5), (-2.4, 0.2)]) {
      s.koerper(gedreht(eckPfad(Offset.zero, 1.7, 3.2, 0.85), w, o + Offset(x + 3.4, 2.5)), const Color(0xFFC9C9C9), h: 0.15);
    }
    if (haufen.isEmpty) {
      // Krümel, und eine Mandel, die sich keiner zu nehmen traut.
      for (var k = 0; k < 26; k++) {
        final w = s.z.naechste() * 2 * math.pi, r = math.sqrt(s.z.naechste());
        s.kreis(o + Offset(math.cos(w) * r * 6, math.sin(w) * r * 1.4 - 0.2), s.z.zwischen(0.1, 0.24), const Color(0xFF505050));
      }
      _mandel(s, o + const Offset(1.4, -0.4), 1.1, 0.7);
      return;
    }
    for (final (reihe, n) in haufen.indexed) {
      for (var k = 0; k < n; k++) {
        final q = o + Offset((k - (n - 1) / 2) * 2.9 + (haufen.length == 2 && reihe == 1 ? 0.6 : 0), -1.5 - reihe * 2.15);
        _gebaeck(c, s, q, biss: motiv == 'ritter' && reihe == 1 && k == n - 1, russig: russig);
      }
    }
  }

  static void _gebaeck(Canvas c, Stift s, Offset q, {bool biss = false, bool russig = false}) {
    final p = Path()
      ..moveTo(q.dx - 1.6, q.dy + 1)
      ..cubicTo(q.dx - 1.9, q.dy - 1.5, q.dx + 1.9, q.dy - 1.5, q.dx + 1.6, q.dy + 1)
      ..quadraticBezierTo(q.dx, q.dy + 1.6, q.dx - 1.6, q.dy + 1)
      ..close();
    s
      ..koerper(p, const Color(0xFFC4C4C4), h: 0.25, glanz: 0.5, tief: 0.4, kante: 0)
      ..linie(p, const Color(0xFF3A3A3A), 0.18);
    _mandel(s, q - const Offset(0.1, 0.5), 0.8, 0.5);
    if (biss) {
      for (final d in const [Offset(1.5, -0.9), Offset(1.8, 0), Offset(1.1, -1.3)]) {
        s.kreis(q + d, 0.62, const Color(0xFFF4F4F4));
      }
    }
    if (russig) {
      for (var k = 0; k < 4; k++) {
        s.kreis(q + Offset(s.z.zwischen(-1.3, 1.3), s.z.zwischen(-0.6, 0.8)), s.z.zwischen(0.14, 0.3), const Color(0xFF101010));
      }
    }
  }

  static void _mandel(Stift s, Offset q, double b, double w) {
    final p = Path()
      ..moveTo(-b * 0.8, 0)
      ..quadraticBezierTo(0, -b * 0.75, b * 0.9, 0)
      ..quadraticBezierTo(0, b * 0.75, -b * 0.8, 0)
      ..close();
    s.koerper(gedreht(p, w, q), const Color(0xFF6E6E6E), h: 0.1, kante: 0.1);
  }

  // ------------------------------------------------------------------ Was im Keller steht

  static void _mauer(Canvas c, Stift s, {double boden = 27, Color f = const Color(0xFFB4B4B4)}) {
    c.drawRect(_bild, Paint()..color = ton(f, -0.45));
    for (var y = -0.5, reihe = 0; y < boden; reihe++) {
      final h = 3.1 + s.z.naechste() * 0.8;
      for (var x = -s.z.naechste() * 5; x < 36;) {
        final b = 4 + s.z.naechste() * 3.6;
        s.koerper(eckPfad(Offset(x + b / 2, y + h / 2), b - 0.32, h - 0.32, 0.4), ton(f, s.z.zwischen(-0.16, 0.14)), h: 0, glanz: 0.12, tief: 0.14);
        x += b;
      }
      y += h;
    }
    c
      ..drawRect(Rect.fromLTRB(0, boden, 36, 34), Paint()..shader = ui.Gradient.linear(Offset(0, boden), const Offset(0, 34), const [Color(0xFF7C7C7C), Color(0xFFA8A8A8)]))
      ..drawRect(Rect.fromLTRB(0, boden - 2, 36, boden), Paint()..shader = ui.Gradient.linear(Offset(0, boden - 2), Offset(0, boden), const [Color(0x00000000), Color(0x66000000)]));
    for (var x = -14.0; x < 50; x += 7) {
      s.strich(Offset(18 + (x - 18) * 0.8, boden), Offset(x, 34), const Color(0x66303030), 0.2);
    }
    // Es wird nach außen dunkler, wie auf jedem Handyfoto im Keller.
    c.drawRect(_bild, Paint()..shader = ui.Gradient.radial(const Offset(20, 13), 26, const [Color(0x00000000), Color(0x00000000), Color(0x99000000)], const [0, 0.5, 1]));
  }

  /// Der älteste Gast. [o] ist die Mitte zwischen seinen Füßen, er ist 25 hoch.
  static void _ritter(Canvas c, Stift s, Offset o, {double k = 1}) {
    const stahl = Color(0xFFD2D2D2), dunkel = Color(0xFF303030);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    // Hellebarde.
    s
      ..strang(Path()..moveTo(6.2, 0)..lineTo(6.2, -27), const Color(0xFF6A5030), 0.5, h: 0.3)
      ..metall(vieleck(const [Offset(5.8, -27), Offset(6.2, -31), Offset(6.6, -27)]), stahl)
      ..metall(Path()..moveTo(6.5, -26.6)..quadraticBezierTo(10, -27.4, 10.2, -23.4)..quadraticBezierTo(8, -24.6, 6.5, -23.8)..close(), stahl);
    for (final x in const [-1.0, 1.0]) {
      s
        ..metall(eckPfad(Offset(x * 1.9, -5.4), 2.7, 9.4, 1), stahl)
        ..metall(kreisPfad(Offset(x * 1.9, -7.8), 1.4), stahl)
        ..metall(ovalPfad(Offset(x * 2.3, -0.7), 3.9, 1.8), stahl)
        ..metall(eckPfad(Offset(x * 5.1, -14.4), 2.2, 7.6, 1), stahl)
        ..metall(kreisPfad(Offset(x * 5.3, -10.2), 1.4), stahl);
    }
    final brust = Path()
      ..moveTo(-3.9, -18.6)
      ..quadraticBezierTo(-4.6, -13, -2.8, -10.4)
      ..lineTo(-3.9, -8.4)
      ..lineTo(3.9, -8.4)
      ..lineTo(2.8, -10.4)
      ..quadraticBezierTo(4.6, -13, 3.9, -18.6)
      ..close();
    s
      ..metall(brust, stahl, h: 0.5)
      ..linie(Path()..moveTo(0, -18)..lineTo(0, -10.6), const Color(0x99303030), 0.2)
      ..linie(Path()..moveTo(-2.9, -10.4)..lineTo(2.9, -10.4), dunkel, 0.3);
    for (final x in const [-1.0, 1.0]) {
      s.metall(ovalPfad(Offset(x * 4.7, -18), 4, 3.3), stahl);
    }
    // Der Helm: ein Kübel mit Grat, zwei Schlitzen und einer Reihe Löcher.
    final helm = Path()
      ..moveTo(-2.7, -19)
      ..lineTo(-2.9, -23)
      ..quadraticBezierTo(-2.6, -26, 0, -26.2)
      ..quadraticBezierTo(2.6, -26, 2.9, -23)
      ..lineTo(2.7, -19)
      ..quadraticBezierTo(0, -17.8, -2.7, -19)
      ..close();
    s
      ..metall(helm, stahl, h: 0.5)
      ..strich(const Offset(0, -26.1), const Offset(0, -18.6), const Color(0x99303030), 0.24)
      ..strich(const Offset(-2.3, -23), const Offset(-0.4, -22.8), const Color(0xFF080808), 0.6)
      ..strich(const Offset(2.3, -23), const Offset(0.4, -22.8), const Color(0xFF080808), 0.6);
    for (final x in const [-1.7, -0.9, 0.9, 1.7]) {
      s
        ..kreis(Offset(x, -20.9), 0.2, const Color(0xFF080808))
        ..kreis(Offset(x, -20.1), 0.2, const Color(0xFF080808));
    }
    c.restore();
  }

  /// Der Glaskasten auf seinem Sockel, um die Mitte seines Fußes. Er ist 15 breit und 22 hoch.
  static void _vitrine(Canvas c, Stift s, Offset o, {bool sprung = true, bool tuch = false, double k = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-6.6, -11, 6.6, 0)), const Color(0xFF5E5E5E), h: 0.6);
    s
      ..linie(Path()..addRect(const Rect.fromLTRB(-5.2, -9, -0.6, -1.6)), const Color(0xFF2A2A2A), 0.24)
      ..linie(Path()..addRect(const Rect.fromLTRB(0.6, -9, 5.2, -1.6)), const Color(0xFF2A2A2A), 0.24);
    c.drawRect(const Rect.fromLTRB(-7, -22, 7, -11), Paint()..color = const Color(0xFF262626));
    // Samt, darauf das, worum es geht.
    s.koerper(Path()..moveTo(-6.6, -11)..lineTo(-5.4, -13.4)..quadraticBezierTo(0, -14.6, 5.4, -13.4)..lineTo(6.6, -11)..close(), const Color(0xFF6A6A6A), h: 0);
    if (tuch) {
      final p = Path()
        ..moveTo(-5.4, -11.8)
        ..quadraticBezierTo(-4.6, -13.6, -3.7, -17.4)
        ..quadraticBezierTo(0, -19, 3.7, -17.4)
        ..quadraticBezierTo(4.6, -13.6, 5.4, -11.8)
        ..quadraticBezierTo(4, -11.2, 3, -11.9)
        ..quadraticBezierTo(1.4, -11, 0, -11.8)
        ..quadraticBezierTo(-1.6, -11, -3, -11.9)
        ..quadraticBezierTo(-4.2, -11.2, -5.4, -11.8)
        ..close();
      s.koerper(p, const Color(0xFF9C9C9C), h: 0.3, glanz: 0.35, tief: 0.5);
      for (final x in const [-2.6, 0.2, 2.8]) {
        s.linie(Path()..moveTo(x * 0.9, -17.2)..quadraticBezierTo(x * 1.1, -14, x * 1.3, -12), const Color(0xAA303030), 0.34);
      }
    } else {
      s
        ..hauch(const Offset(0, -15), 7, const Color(0x99FFFFFF))
        ..metall(eckPfad(const Offset(0, -14.6), 7, 3.6, 0.3), const Color(0xFFE8E8E8), h: 0.4)
        ..metall(Path()..moveTo(-3.8, -16.4)..quadraticBezierTo(0, -19, 3.8, -16.4)..close(), const Color(0xFFF4F4F4), h: 0.2)
        ..metall(kreisPfad(const Offset(0, -15), 0.8), const Color(0xFFB0B0B0));
      for (final x in const [-2.4, 2.4]) {
        s.linie(kreisPfad(Offset(x, -14.5), 0.8), const Color(0xFF505050), 0.2);
      }
      // Es glänzt.
      for (final (q, l) in const [(Offset(2.9, -17.4), 1.9), (Offset(-3.4, -15.6), 1.2)]) {
        s
          ..strich(q - Offset(l, 0), q + Offset(l, 0), const Color(0xFFFFFFFF), 0.26)
          ..strich(q - Offset(0, l), q + Offset(0, l), const Color(0xFFFFFFFF), 0.26)
          ..kreis(q, 0.42, const Color(0xFFFFFFFF));
      }
    }
    final glas = Path()..addRect(const Rect.fromLTRB(-7, -22, 7, -11));
    s.glas(glas, const Color(0xFFC8C8C8), h: 0, dichte: 0.08);
    for (final r in const [Rect.fromLTRB(-7.4, -22.8, 7.4, -21.8), Rect.fromLTRB(-7.4, -11.5, 7.4, -10.5), Rect.fromLTRB(-7.4, -22, -6.7, -11), Rect.fromLTRB(6.7, -22, 7.4, -11)]) {
      s.koerper(Path()..addRect(r), const Color(0xFF8A8A8A), h: 0.2);
    }
    if (sprung) {
      const m = Offset(-4.4, -18.6);
      for (final e in const [Offset(-6.6, -21), Offset(-6.6, -16.4), Offset(-1.6, -21.6), Offset(1.4, -16.2), Offset(-3.2, -13)]) {
        final q = Offset.lerp(m, e, 0.5)! + Offset(s.z.zwischen(-0.5, 0.5), s.z.zwischen(-0.5, 0.5));
        s.linie(Path()..moveTo(m.dx, m.dy)..lineTo(q.dx, q.dy)..lineTo(e.dx, e.dy), const Color(0xFFFFFFFF), 0.24);
      }
    }
    c.restore();
  }

  static void _figur(Canvas c, LookDef l, Offset o, double k, {double zeit = 1, double blick = math.pi / 4, Taetigkeit tat = Taetigkeit.keine, double dreh = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreh)
      ..scale(k);
    _figuren.standing(c, Offset.zero, FigureLook.fromLook(l), facing: blick, ruhe: zeit, shadow: dreh == 0, taetigkeit: tat, taetigkeitsGrad: tat == Taetigkeit.keine ? 0 : 1, taetigkeitsZeit: zeit);
    c.restore();
  }

  static const _rechts = -math.pi / 4, _links = math.pi * 3 / 4, _weg = math.pi * 5 / 4;

  // ------------------------------------------------------------------ Die sechs Bilder

  static void _glas(Canvas c, Stift s, LookDef? Function(String) look) {
    _mauer(c, s);
    _ritter(c, s, const Offset(5.6, 29.4));
    _vitrine(c, s, const Offset(27, 28.6));
    // Sie dachte, der Ritter sei ein Mensch. Er dachte gar nichts.
    _figur(c, look('selin') ?? const LookDef(coat: '#b0a8c0', hair: '#7a5638', build: 'small'), const Offset(12.6, 32.6), 0.37, dreh: 0.34, tat: Taetigkeit.hurra, blick: _rechts + 0.5, zeit: 0.4);
    for (final w in const [-2.5, -2.0, -1.5, -1.0]) {
      final r = Offset(math.cos(w), math.sin(w));
      s.strich(const Offset(21, 9.6) + r * 2.4, const Offset(21, 9.6) + r * 4.2, const Color(0xFFFFFFFF), 0.5);
    }
  }

  static void _kerzen(Canvas c, Stift s, LookDef? Function(String) look) {
    _mauer(c, s, f: const Color(0xFF6E6E6E));
    s.hauch(const Offset(24, 9), 17, const Color(0xCCFFFFFF));
    _figur(c, look('schneider') ?? const LookDef(coat: '#5a4a3a', hair: '#9a9a96', build: 'broad'), const Offset(7, 36), 0.48, blick: _rechts + 0.35, tat: Taetigkeit.geben, zeit: 0.6);
    // Ein langes Streichholz, damit es feierlicher aussieht.
    s
      ..strich(const Offset(11, 20), const Offset(16.8, 9.2), const Color(0xFF101010), 0.7)
      ..strich(const Offset(11, 20), const Offset(16.8, 9.2), const Color(0xFFF0F0F0), 0.42);
    // Die Anrichte, und darauf das Schwerste, was je poliert wurde.
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(14.6, 21.4, 37, 35)), const Color(0xFF4A4A4A), h: 0.5);
    s.koerper(Path()..addRect(const Rect.fromLTRB(13.8, 20.2, 37, 21.8)), const Color(0xFF7A7A7A), h: 0.5);
    const messing = Color(0xFFE2E2E2);
    s
      ..metall(ovalPfad(const Offset(22, 20.2), 6.4, 1.7), messing)
      ..metall(eckPfad(const Offset(22, 16.6), 1, 6.6, 0.3), messing)
      ..metall(kreisPfad(const Offset(22, 17.4), 1), messing);
    for (final x in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(22, 17)..cubicTo(22 + x * 3, 18, 22 + x * 5, 16.4, 22 + x * 4.9, 13.6), messing, 0.8);
    }
    for (final (i, x) in const [17.1, 22.0, 26.9].indexed) {
      final f = Offset(x, i == 0 ? 7.8 : 7.2);
      s
        ..hauch(f, i == 0 ? 2.4 : 4.4, const Color(0xE6FFFFFF))
        ..metall(ovalPfad(Offset(x, 13.4), 2.6, 0.9), messing)
        ..koerper(eckPfad(Offset(x, 10.8), 1.4, 5, 0.2), const Color(0xFF6A6A6A), h: 0.2, kante: 0.24)
        ..koerper(Path()..moveTo(f.dx, f.dy - 2)..quadraticBezierTo(f.dx + 1.3, f.dy + 0.4, f.dx, f.dy + 0.9)..quadraticBezierTo(f.dx - 1.3, f.dy + 0.4, f.dx, f.dy - 2)..close(), const Color(0xFFFFFFFF), h: 0, kante: 0)
        ..linie(Path()..moveTo(f.dx, f.dy - 2)..quadraticBezierTo(f.dx + 1.3, f.dy + 0.4, f.dx, f.dy + 0.9)..quadraticBezierTo(f.dx - 1.3, f.dy + 0.4, f.dx, f.dy - 2), const Color(0xFF4A4A4A), 0.16);
    }
  }

  static void _selbst(Canvas c, Stift s, LookDef? Function(String) look) {
    _mauer(c, s);
    _vitrine(c, s, const Offset(29, 25), k: 0.86);
    _ritter(c, s, const Offset(4.6, 31), k: 1.02);
    final l = look('enes') ?? const LookDef(coat: '#5a7a5a', hair: '#4a3222');
    final m = PortraitPainter(look: l, background: false, fein: true, miene: const Miene(hoch: 1.1, aussen: 0.4, weite: 0.86, unterlid: 0.7, winkel: 1, breite: 1.1), mund: 0.55), ma = m.masse(500);
    c
      ..save()
      ..translate(3.6, 7.4)
      ..rotate(-0.07)
      ..scale(27 / 500);
    // Der Blitz trifft ihn aus einer Armlänge.
    c.saveLayer(null, Paint()..colorFilter = const ColorFilter.matrix([1.14, 0, 0, 0, 4, 0, 1.14, 0, 0, 4, 0, 0, 1.14, 0, 4, 0, 0, 0, 1, 0]));
    m.paint(c, const Size(500, 500));
    c.restore();
    c
      ..scale(5)
      ..translate(50, ma.hoch)
      ..scale(ma.mass)
      ..translate(-50, -50);
    // Die Zunge gilt dem Ritter.
    final z = Path()
      ..moveTo(50 + ma.dreh * 0.8 - 2.7, ma.mund + 0.6)
      ..cubicTo(50 + ma.dreh * 0.8 - 3.2, ma.mund + 8.4, 50 + ma.dreh * 0.8 + 3.4, ma.mund + 8.4, 50 + ma.dreh * 0.8 + 2.9, ma.mund + 0.6)
      ..close();
    s
      ..koerper(z, const Color(0xFFDADADA), h: 0.3, kante: 0)
      ..linie(z, const Color(0xFF3A3A3A), 0.6)
      ..strich(Offset(50 + ma.dreh * 0.8, ma.mund + 1.4), Offset(50 + ma.dreh * 0.8 + 0.1, ma.mund + 5), const Color(0xFF6A6A6A), 0.5);
    c.restore();
  }

  static void _russ(Canvas c, Stift s, LookDef? Function(String) look) {
    _mauer(c, s, f: const Color(0xFF9A9A9A));
    // Der Kamin, und was herauskommt.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(1, 9, 19, 28)), const Color(0xFFC8C8C8), h: 0.6)
      ..koerper(Path()..addRect(const Rect.fromLTRB(-0.4, 7.4, 20.4, 9.8)), const Color(0xFFDCDCDC), h: 0.6);
    c.drawPath(Path()..moveTo(4, 28)..lineTo(4, 17)..quadraticBezierTo(10, 10.6, 16, 17)..lineTo(16, 28)..close(), Paint()..shader = ui.Gradient.radial(const Offset(10, 25), 12, const [Color(0xFFF2F2F2), Color(0xFF9A9A9A), Color(0xFF303030)], const [0, 0.55, 1]));
    for (final (x, y, r) in const [(29.6, 2.4, 3.4), (24.6, 1.4, 4.0), (25.6, 5.0, 3.0), (2.0, 5.6, 3.6), (6.4, 2.0, 4.2), (13.0, 1.6, 4.4), (19.4, 3.0, 4.2), (4.6, 9.6, 2.8), (15.8, 9.0, 3.2), (10.0, 6.8, 4.0), (7.4, 12.6, 2.4), (12.6, 12.8, 2.6), (10.0, 15.4, 1.8)]) {
      s.koerper(s.klecks(Offset(x, y), r, r * 0.92, ecken: 11, unruhe: 0.1), const Color(0xFF3C3C3C), h: 0.3, glanz: 0.34, tief: 0.7, kante: 0.34);
    }
    _figur(c, look('schneider') ?? const LookDef(coat: '#5a4a3a', hair: '#9a9a96', build: 'broad'), const Offset(28, 31), 0.36, blick: _links - 0.4, tat: Taetigkeit.hurra, zeit: 0.7);
    // Hana, ganz und gar.
    c.saveLayer(_bild, Paint()..colorFilter = const ColorFilter.matrix([0.13, 0, 0, 0, 6, 0, 0.13, 0, 0, 6, 0, 0, 0.13, 0, 6, 0, 0, 0, 1, 0]));
    _figur(c, look('meryem') ?? const LookDef(coat: '#a05a40', hair: '#8a3b1e'), const Offset(10, 35.4), 0.42, tat: Taetigkeit.hurra, zeit: 1.2);
    c.restore();
    for (final x in const [-1.5, 1.5]) {
      s
        ..kreis(Offset(10 + x, 14.6), 1, const Color(0xFFFFFFFF))
        ..kreis(Offset(10 + x * 0.9, 14.7), 0.42, const Color(0xFF000000));
    }
  }

  static void _flocken(Stift s, int n) {
    for (var k = 0; k < n; k++) {
      final o = Offset(s.z.naechste() * 36, s.z.naechste() * 34);
      s.c.drawPath(s.klecks(o, s.z.zwischen(0.14, 0.42), s.z.zwischen(0.1, 0.28), ecken: 6), Paint()..color = const Color(0xE6101010));
    }
  }

  static void _umschlag(Canvas c, Stift s, LookDef? Function(String) look) {
    _mauer(c, s, boden: 24);
    // Der Durchgang, und wer da gerade herauskommt.
    final bogen = Path()
      ..moveTo(12.4, 24.4)
      ..lineTo(12.4, 9)
      ..quadraticBezierTo(18, 1.6, 23.6, 9)
      ..lineTo(23.6, 24.4)
      ..close();
    s.koerper(bogen, const Color(0xFFD8D8D8), h: 0.4);
    c
      ..save()
      ..translate(18, 24.4)
      ..scale(0.82, 0.88)
      ..translate(-18, -24.4)
      ..drawPath(bogen, Paint()..color = const Color(0xFF1C1C1C))
      ..restore();
    s.hauch(const Offset(18, 14), 9, const Color(0xE6FFFFFF));
    final f = look('fatma') ?? const LookDef(coat: '#8a2a4a', hat: 'kopftuch', headColor: '#9A8C98', build: 'slim', outfit: 'dress');
    _figur(c, f, const Offset(17.4, 25.4), 0.27, blick: math.pi / 4 - 0.4, zeit: 2);
    s
      ..linie(Path()..moveTo(16.2, 16)..lineTo(20.4, 19.4), const Color(0xFF101010), 0.44)
      ..koerper(Path()..moveTo(18.8, 18.8)..lineTo(22.6, 18.8)..quadraticBezierTo(23.4, 23.2, 20.8, 23.4)..quadraticBezierTo(18, 23.2, 18.8, 18.8)..close(), const Color(0xFFB4B4B4), h: 0.4)
      ..strich(const Offset(18.8, 19.4), const Offset(22.6, 19.4), const Color(0xFF202020), 0.3);
    for (final (q, l) in const [(Offset(16, 18.6), 0.9), (Offset(17.2, 21), 0.6)]) {
      s
        ..strich(q - Offset(l, 0), q + Offset(l, 0), const Color(0xFFFFFFFF), 0.24)
        ..strich(q - Offset(0, l), q + Offset(0, l), const Color(0xFFFFFFFF), 0.24);
    }
    // Vorn wird gestritten, und niemand schaut nach hinten.
    _figur(c, look('schneider') ?? const LookDef(coat: '#5a4a3a', hair: '#9a9a96', build: 'broad'), const Offset(5.4, 37), 0.5, blick: _rechts + 0.3, tat: Taetigkeit.reden, zeit: 0.8);
    _figur(c, look('ahmet') ?? const LookDef(coat: '#3a4a6a', hair: '#1b1212', build: 'slim'), const Offset(30.6, 35), 0.48, blick: _links - 0.3, zeit: 1.4);
    s.koerper(gedreht(eckPfad(Offset.zero, 6, 4, 0.2), -0.18, const Offset(27.6, 21)), const Color(0xFFF0F0F0), h: 0.4, kante: 0.3);
    s.linie(Path()..moveTo(24.8, 19.8)..lineTo(27.7, 21.6)..lineTo(30.1, 18.8), const Color(0xFF6A6A6A), 0.24);
  }

  static void _samt(Canvas c, Stift s) {
    _mauer(c, s);
    _ritter(c, s, const Offset(5.6, 29.4));
    _vitrine(c, s, const Offset(27, 28.6), tuch: true);
    // Von hinten: Hut, Mantel, Ratlosigkeit.
    _figur(c, const LookDef(coat: '#c8b48c', hair: '#5a4632', hat: 'fedora', headColor: '#4a4034'), const Offset(15, 37), 0.43, blick: _weg + 0.5, zeit: 1);
  }

  // ------------------------------------------------------------------ Die Tafel

  /// Tugbas Tafel: grün, mit Holzrahmen, und schon einmal gründlich gewischt.
  static void raum(Canvas c, Stift s, Rect r) {
    s.koerper(Path()..addRect(r.inflate(2)), const Color(0xFF2E4F46), h: 0, glanz: 0.08, tief: 0.24);
    // Wischspuren von Tagen mit weniger Aufregung.
    for (var k = 0; k < 26; k++) {
      final o = Offset(s.z.naechste() * r.width, s.z.naechste() * r.height), l = s.z.zwischen(14, 40), w = s.z.zwischen(-0.25, 0.25);
      c.drawPath(
        Path()..moveTo(o.dx - l / 2, o.dy)..quadraticBezierTo(o.dx, o.dy + l * w, o.dx + l / 2, o.dy + s.z.zwischen(-2, 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.z.zwischen(2, 5)
          ..color = const Color(0x0DFFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
      );
    }
    s
      ..hauch(Offset(r.width * 0.3, r.height * 0.1), r.longestSide * 0.5, const Color(0x30FFE9B8))
      ..hauch(Offset(r.width, r.height), r.longestSide * 0.5, const Color(0x55000000));
    // Die Ablage mit Kreide, einem Schwamm und den Magneten, die heute keiner braucht.
    final y = r.height * (r.height > r.width ? 0.86 : 0.93);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, y, r.width + 2, r.height + 3)), const Color(0xFF8A5E38), h: 0.9);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, -2, r.width + 2, 0.9)), const Color(0xFF8A5E38), h: 0.7);
    final m = y - 0.1;
    s
      ..koerper(eckPfad(Offset(r.width * 0.14, m), 7.4, 2.8, 0.8), const Color(0xFFE8C255), h: 0.5)
      ..koerper(eckPfad(Offset(r.width * 0.3, m + 0.7), 4.6, 1, 0.4), const Color(0xFFF2F0EA), h: 0.3)
      ..koerper(eckPfad(Offset(r.width * 0.3 + 5.4, m + 0.7), 2.6, 1, 0.4), const Color(0xFFE79AA8), h: 0.3);
    for (final (k, x) in const [0.66, 0.72, 0.8].indexed) {
      s
        ..koerper(kreisPfad(Offset(r.width * x, m + 0.2), 1.3), _magnete[(k * 2 + 1) % 6], h: 0.4)
        ..kreis(Offset(r.width * x - 0.4, m - 0.2), 0.3, const Color(0xAAFFFFFF));
    }
  }
}
