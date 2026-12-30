import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart';
import '../../ui/pfade.dart' show verschneide;
import '../handgriff.dart';
import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Derselbe Plan zweimal, an einem Fenster im Winter. Der eine ist ganz, der andere angefressen. Man klappt den ganzen auf,
/// hält ihn an die Scheibe, legt den anderen darüber und wartet, bis die Sonne kommt. Dann steht da, was gefehlt hat.
/// Die Zeilen kommen aus der Szene (`zeilen`): das Wort, das auf beiden steht, und der Rest, der nur auf einem steht.
class Zweiplaene extends Maschinenbild {
  Zweiplaene(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  /// Die Scheibe, und wo die Pläne hängen und liegen.
  Rect get _fenster => hoch ? const Rect.fromLTWH(3, 4, 44, 50) : const Rect.fromLTWH(24, 2, 58, 46);
  Offset get _mitte => hoch ? const Offset(25, 30) : const Offset(53, 25);
  Offset get _neu => hoch ? const Offset(13.5, 71) : const Offset(12.5, 42);
  Offset get _alt => hoch ? const Offset(37.5, 72) : const Offset(94, 42);
  double get _bank => hoch ? 57 : 50;

  /// Am Fenster hängen sie größer da, als sie auf der Bank liegen.
  double get _gross => hoch ? 1.04 : 1.24;
  double get _klein => hoch ? 0.6 : 0.54;
  static const _b = 38.0, _h = 31.0;

  @override
  late final teile = {
    'vorhang': Maschinenteil(_fenster.topRight + Offset(hoch ? -12 : -14, 22), weg: Offset(hoch ? 11 : 15, 0), griff: 9),
    'falte1': Maschinenteil(_neu + const Offset(-6, 4), weg: const Offset(13, 0), griff: 7),
    'falte2': Maschinenteil(_neu + const Offset(0, 5), weg: const Offset(0, -11), griff: 7),
    'neu': Maschinenteil(_neu, weg: _mitte - _neu, griff: 10, naehe: 13),
    'alt': Maschinenteil(_alt, weg: _mitte - _alt, griff: 10, naehe: 9),
    'sonne': Maschinenteil(_mitte + const Offset(0, -6), griff: 12),
    'stall': Maschinenteil(_mitte + Offset(13.4, 1.6) * _gross, griff: 6),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'neu' => s.wert('falte1') >= 1 && s.wert('falte2') >= 1 && s.wert('neu') < 1,
    'falte2' => s.wert('falte1') >= 1 && s.wert('neu') < 1,
    'falte1' => s.wert('neu') < 1,
    'alt' => s.wert('alt') < 1,
    'sonne' => s.wert('alt') >= 1,
    'stall' => s.getan('sonne'),
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) { 'vorhang' => 'vorhang', 'stall' => 'licht', _ => 'hand_blatt' };

  static const _papier = Color(0xFFF1E7CC), _tinte = Color(0xFF7B4B33);

  double _tag(MaschinenSpiel s) {
    if (s.geschafft || s.getan('sonne')) return 1;
    final j = s.jetzt;
    return j?.teil == 'sonne' ? 0.12 + 0.88 * (s.wartet / j!.sek).clamp(0.0, 1.0) : 0.12;
  }

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1311);
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(alles.topLeft, alles.bottomRight, const [Color(0xFF7E3F3A), Color(0xFF4A2226)]));
    // Eine Tapete mit kleinen Rosen.
    for (var y = alles.top, i = 0; y < alles.bottom; y += 6, i++) {
      for (var x = alles.left + (i.isEven ? 0 : 3.5); x < alles.right; x += 7) {
        s
          ..kreis(Offset(x, y), 0.7, const Color(0x33F2B8A0))
          ..kreis(Offset(x + 0.2, y - 0.1), 0.35, const Color(0x44FFE0C8));
      }
    }
    // Die Fensterbank.
    maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left, _bank, alles.right, alles.bottom + 4)), const Color(0xFF7A5232), h: 1.4);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 1313), tag = _tag(spiel), z = spiel.szene.worte('zeilen');
    _maleHimmel(c, s, tag, l);
    final neu = spiel.wert('neu') >= 1, alt = spiel.wert('alt') >= 1;
    // Was an der Scheibe hängt, leuchtet mit ihr.
    if (neu) _malePlan(c, s, _mitte, _gross, spiel, l, z, ganz: true, licht: tag);
    if (alt) _malePlan(c, s, _mitte, _gross, spiel, l, z, ganz: false, licht: tag);
    _maleRahmen(s);
    _maleVorhang(c, s, spiel.wert('vorhang'), l);
    if (!neu) _malePlan(c, s, spiel.wert('falte2') >= 1 ? wo('neu', spiel, l) : _neu, spiel.wert('falte2') >= 1 && l.hand == 'neu' ? _gross * 0.96 : _klein, spiel, l, z, ganz: true, licht: 0);
    if (!alt) _malePlan(c, s, wo('alt', spiel, l), l.hand == 'alt' ? _gross * 0.96 : _klein, spiel, l, z, ganz: false, licht: 0);
  }

  void _maleHimmel(Canvas c, Stift s, double tag, Maschinenlage l) {
    final r = _fenster;
    c
      ..save()
      ..clipRect(r);
    final oben = Color.lerp(const Color(0xFF16233F), const Color(0xFF7FA8CC), tag)!, unten = Color.lerp(const Color(0xFF3C4A6E), const Color(0xFFFFD9A0), tag)!;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, Offset(0, r.bottom - 8), [oben, unten]));
    // Die Sonne kommt hinter den Dächern hervor.
    final o = Offset(r.center.dx + r.width * 0.12, r.bottom - 6 - 17 * tag);
    s
      ..hauch(o, 30, Color.fromRGBO(255, 214, 140, 0.8 * tag))
      ..hauch(o, 12, Color.fromRGBO(255, 244, 214, tag));
    if (tag > 0.2) s.kreis(o, 4.2, Color.fromRGBO(255, 250, 232, ((tag - 0.2) * 2).clamp(0.0, 1.0)));
    // Dächer mit Schnee, und eins mit einem hohen Schornstein.
    final haus = Color.lerp(const Color(0xFF141B2E), const Color(0xFF6B5A66), tag)!, schnee = Color.lerp(const Color(0xFF5C6C92), const Color(0xFFFFF1E0), tag)!;
    for (final (x, y, b) in [(0.0, 12.0, 0.24), (0.2, 15.0, 0.2), (0.38, 10.0, 0.22), (0.62, 13.0, 0.24), (0.82, 16.0, 0.26)]) {
      final a = r.left + r.width * x, w = r.width * b, t = r.bottom - y;
      c.drawPath(Path()..moveTo(a, r.bottom)..lineTo(a, t + 4)..lineTo(a + w / 2, t)..lineTo(a + w, t + 4)..lineTo(a + w, r.bottom)..close(), Paint()..color = haus);
      s.linie(Path()..moveTo(a - 0.6, t + 4)..lineTo(a + w / 2, t)..lineTo(a + w + 0.6, t + 4), schnee, 1.3);
      s.kreis(Offset(a + w * 0.5, t + 6.4), 0.8, Color.lerp(const Color(0xFFFFC76A), const Color(0xFF8A7A80), tag)!);
    }
    final kx = r.left + r.width * 0.5;
    c.drawRect(Rect.fromLTRB(kx, r.bottom - 24, kx + 3, r.bottom - 8), Paint()..color = haus);
    s.strich(Offset(kx - 0.3, r.bottom - 24), Offset(kx + 3.3, r.bottom - 24), schnee, 1);
    // Es schneit nur noch ein bisschen.
    for (var i = 0; i < 16; i++) {
      final u = (i * 0.137 + (l.ruhig ? 0 : l.t * (0.03 + 0.004 * (i % 5)))) % 1.0;
      s.kreis(Offset(r.left + r.width * ((i * 0.618 + 0.02 * math.sin(l.t + i)) % 1.0), r.top + r.height * u), 0.28 + 0.1 * (i % 3), Color.fromRGBO(255, 255, 255, 0.7));
    }
    // Eisblumen in den Ecken, die langsam verschwinden.
    for (final e in [r.topLeft, r.bottomLeft, r.bottomRight]) {
      s.hauch(e, 13, Color.fromRGBO(226, 238, 252, 0.55 - 0.35 * tag));
    }
    c.restore();
  }

  void _maleRahmen(Stift s) {
    final r = _fenster;
    const f = Color(0xFFE9E0CE);
    for (final x in [
      Rect.fromLTRB(r.left - 2.4, r.top - 2.4, r.right + 2.4, r.top + 1),
      Rect.fromLTRB(r.left - 2.4, r.bottom - 1, r.right + 2.4, r.bottom + 2.6),
      Rect.fromLTRB(r.left - 2.4, r.top - 2.4, r.left + 1, r.bottom + 2.6),
      Rect.fromLTRB(r.right - 1, r.top - 2.4, r.right + 2.4, r.bottom + 2.6),
    ]) {
      s.koerper(Path()..addRect(x), f, h: 0.6, glanz: 0.2);
    }
  }

  void _maleVorhang(Canvas c, Stift s, double w, Maschinenlage l) {
    final r = _fenster;
    for (final links in [true, false]) {
      final double b = r.width * (links ? 0.13 : 0.86 - 0.72 * w), x = links ? r.left - 3 : r.right + 3 - b;
      final p = Path()
        ..moveTo(x, r.top - 4)
        ..lineTo(x + b, r.top - 4)
        ..lineTo(x + b, r.bottom + 4);
      const falten = 7;
      for (var i = falten; i > 0; i--) {
        final a = x + b * i / falten, e = x + b * (i - 1) / falten;
        p.quadraticBezierTo((a + e) / 2, r.bottom + 4 + (i.isEven ? 1.4 : -0.6), e, r.bottom + 4);
      }
      p.close();
      s.koerper(p, const Color(0xFF8E2F3A), h: 1.2, glanz: 0.16, tief: 0.3);
      for (var i = 1; i < falten; i++) {
        final u = x + b * i / falten, z = 0.5 * math.sin(l.t * 30 + i) * (l.wackelt['vorhang'] ?? 0);
        s
          ..linie(Path()..moveTo(u, r.top - 3)..quadraticBezierTo(u + 0.6 + z, r.center.dy, u, r.bottom + 3.6), const Color(0x552A0810), b / falten * 0.4)
          ..linie(Path()..moveTo(u - b / falten * 0.4, r.top - 3)..quadraticBezierTo(u + z, r.center.dy, u - b / falten * 0.4, r.bottom + 3.6), const Color(0x33FFC8B8), b / falten * 0.24);
      }
      s.metall(eckPfad(Offset(x + b / 2, r.top + 24), math.min(b, 9.0) + 0.4, 1.4, 0.7), const Color(0xFFD0A24A), h: 0.4);
    }
    s.metall(eckPfad(Offset(r.center.dx, r.top - 4), r.width + 14, 1.8, 0.9), const Color(0xFFC99A45), h: 1);
  }

  static Path _rand({required bool ganz}) {
    final p = Path()..addRect(const Rect.fromLTRB(-_b / 2, -_h / 2, _b / 2, _h / 2));
    if (ganz) return p;
    // Unten sind lauter kleine runde Bisse.
    final biss = Path();
    for (final (x, y, r) in const [(-18.6, 7.6, 3.2), (-14.6, 8.0, 3.4), (-10.2, 7.8, 3.6), (-5.6, 8.2, 3.6), (-1.0, 7.8, 3.6), (3.6, 7.4, 3.6), (7.8, 6.0, 3.6), (11.4, 3.0, 3.8), (15.0, 1.2, 3.8), (19.0, -1.6, 3.4)]) {
      biss.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
      biss.addRect(Rect.fromLTRB(x - r, y, x + r, _h));
    }
    return verschneide(PathOperation.difference, p, biss);
  }

  late final _ganz = _rand(ganz: true), _angefressen = _rand(ganz: false);

  /// Ein Bauplan. Der ganze lässt sich falten, der andere hat unten keinen Rand mehr.
  void _malePlan(Canvas c, Stift s, Offset o, double k, MaschinenSpiel spiel, Maschinenlage l, List<String> z, {required bool ganz, required double licht}) {
    final haengt = licht > 0, f1 = ganz ? spiel.wert('falte1') : 1.0, f2 = ganz ? spiel.wert('falte2') : 1.0;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k)
      ..rotate(haengt ? 0 : (ganz ? -0.05 : 0.07));
    if (f1 < 1 || f2 < 1) {
      _maleGefaltet(c, s, f1, f2);
      c.restore();
      return;
    }
    final p = ganz ? _ganz : _angefressen, a = haengt ? (ganz ? 0.92 - 0.34 * licht : 0.72) : 1.0, f = ganz || !haengt ? _papier : ton(_papier, -0.16);
    if (!haengt) s.schatten(p, h: 1.4);
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(-_b / 2, -_h / 2), const Offset(_b / 2, _h / 2), [ton(f, 0.2).withValues(alpha: a), f.withValues(alpha: a), ton(f, -0.08).withValues(alpha: a)], const [0, 0.5, 1]));
    c
      ..save()
      ..clipPath(p);
    for (final (von, bis) in const [(Offset(0, -_h / 2), Offset(0, _h / 2)), (Offset(-_b / 2, 0), Offset(_b / 2, 0))]) {
      s.strich(von, bis, const Color(0x22503A20), 0.3);
    }
    _maleBau(c, s, stall: ganz);
    _maleWorte(c, z, ganz: ganz, licht: licht);
    c.restore();
    s.linie(p, ton(_papier, -0.4).withValues(alpha: 0.6), 0.16);
    if (haengt && ganz) {
      for (final e in const [Offset(-_b / 2 + 1.4, -_h / 2 + 1.2), Offset(_b / 2 - 1.4, -_h / 2 + 1.2)]) {
        s.metall(kreisPfad(e, 0.8), const Color(0xFFC99A45), h: 0.3);
      }
    }
    c.restore();
  }

  void _maleGefaltet(Canvas c, Stift s, double f1, double f2) {
    // Erst nach rechts aufklappen, dann nach oben.
    final halb = Rect.fromLTRB(-_b / 2, f2 > 0 ? -_h / 2 * f2 : 0, f1 >= 1 ? _b / 2 : _b / 2 * (-1 + 2 * f1).clamp(-1.0, 1.0), _h / 2);
    final unten = Path()..addRect(Rect.fromLTRB(-_b / 2, 0, f1 >= 1 ? _b / 2 : 0, _h / 2));
    s.papier(unten, _papier, h: 1, fasern: 60);
    if (f1 < 1) {
      final x = _b / 2 * (2 * f1 - 1), t = Path()..addPolygon([const Offset(0, 0), Offset(x, -2.4 * math.sin(f1 * math.pi)), Offset(x, _h / 2 - 2.4 * math.sin(f1 * math.pi)), const Offset(0, _h / 2)], true);
      s.papier(t, f1 < 0.5 ? ton(_papier, -0.06) : _papier, h: 0.8 + 1.4 * math.sin(f1 * math.pi), fasern: 40);
      if (f1 < 0.5) s.schrift(Rect.fromLTRB(math.min(x, 0) + 2, 3, math.max(x, 0) - 2, 6), 1, _tinte.withValues(alpha: 0.7), breite: 0.3);
    } else {
      final y = _h / 2 * (1 - 2 * f2), t = Path()..addPolygon([const Offset(-_b / 2, 0), const Offset(_b / 2, 0), Offset(_b / 2 + 1.6 * math.sin(f2 * math.pi), y), Offset(-_b / 2 - 1.6 * math.sin(f2 * math.pi), y)], true);
      c
        ..save()
        ..clipPath(unten);
      _maleBau(c, s, stall: true);
      c.restore();
      s.papier(t, f2 < 0.5 ? ton(_papier, -0.06) : _papier, h: 0.8 + 1.4 * math.sin(f2 * math.pi), fasern: 60);
    }
    s.linie(Path()..addRect(halb), const Color(0x11503A20), 0.1);
  }

  /// Das neue Kesselhaus: große Fenster, ein hoher Schornstein, und rechts etwas Kleines mit einem eigenen Dach.
  void _maleBau(Canvas c, Stift s, {required bool stall}) {
    c
      ..save()
      ..translate(0, -2.8);
    _maleHaus(c, s, stall: stall);
    c.restore();
  }

  void _maleHaus(Canvas c, Stift s, {required bool stall}) {
    const l = _tinte;
    s
      ..strich(const Offset(-17, 5.6), const Offset(18, 5.6), l, 0.26)
      ..linie(Path()..addRect(const Rect.fromLTRB(-13.6, -4.6, 6, 5.6)), l, 0.34)
      ..linie(Path()..moveTo(-14.8, -4.6)..lineTo(-3.8, -9.6)..lineTo(7.2, -4.6)..close(), l, 0.34)
      ..linie(Path()..addRect(const Rect.fromLTRB(1.6, -12, 3.8, -6.2)), l, 0.28);
    for (final x in const [-12.0, -5.8, 0.4]) {
      final f = Path()
        ..moveTo(x, 4.4)
        ..lineTo(x, -1.2)
        ..quadraticBezierTo(x + 2.1, -4, x + 4.2, -1.2)
        ..lineTo(x + 4.2, 4.4)
        ..close();
      c.drawPath(f, Paint()..color = const Color(0x40E8AE4C));
      s
        ..linie(f, l, 0.28)
        ..strich(Offset(x + 2.1, -2.6), Offset(x + 2.1, 4.4), l, 0.18)
        ..strich(Offset(x, 0.4), Offset(x + 4.2, 0.4), l, 0.18)
        ..strich(Offset(x, 2.4), Offset(x + 4.2, 2.4), l, 0.18);
    }
    // Der Anbau. Auf dem angefressenen Plan sieht man davon nur eine halbe Dachkante.
    s
      ..linie(Path()..moveTo(8.4, 0.4)..lineTo(12.8, -2.6)..lineTo(17.6, 0.6), l, 0.3)
      ..linie(Path()..addRect(const Rect.fromLTRB(9.2, 0.4, 16.8, 5.6)), l, 0.3);
    if (!stall) return;
    s.linie(Path()..moveTo(11.2, 5.6)..lineTo(11.2, 2.6)..quadraticBezierTo(13, 1, 14.8, 2.6)..lineTo(14.8, 5.6), l, 0.28);
    // Zweimal um sich selbst gedreht, mit einem lustigen Ende.
    s.linie(
      Path()
        ..moveTo(12.0, 4.9)
        ..cubicTo(11.6, 3.6, 13.8, 3.2, 13.7, 4.3)
        ..cubicTo(13.6, 5.2, 12.2, 4.9, 12.7, 4.1)
        ..cubicTo(13.2, 3.4, 14.2, 3.9, 14.6, 3.3),
      const Color(0xFFB0506A),
      0.34,
    );
  }

  final _satz = <String, TextPainter>{};

  TextPainter _wort(String t, double grad, Color f) => _satz['$t|$grad|${f.toARGB32()}'] ??= TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1, fontWeight: FontWeight.w700, color: f)),
    textDirection: TextDirection.ltr,
  )..layout();

  void _maleWorte(Canvas c, List<String> z, {required bool ganz, required double licht}) {
    if (z.isEmpty) return;
    const f = Color(0xFF6A3518);
    c
      ..save()
      ..translate(-17.8, -3.4)
      ..rotate(-0.2);
    final gross = _wort(z.first, 5.2, f);
    c.scale(math.min(1, 19 / gross.width));
    gross.paint(c, const Offset(0, -6));
    c.restore();
    if (!ganz) return;
    // Der Rest der Zeile. Bei Sonne leuchtet er durch.
    final u = ((licht - 0.35) / 0.5).clamp(0.0, 1.0);
    var y = 5.0;
    for (final (i, t) in z.skip(1).take(3).indexed) {
      final p = _wort(t, 3.4, f), k = math.min(1.0, 33 / p.width), x = -17.0 + i * 1.2;
      c
        ..save()
        ..translate(x, y)
        ..rotate(-0.035)
        ..scale(k);
      if (u > 0) {
        c.saveLayer(Rect.fromLTWH(-3, -3, p.width + 6, p.height + 6), Paint()..color = Color.fromRGBO(255, 255, 255, u)..imageFilter = ui.ImageFilter.blur(sigmaX: 0.8 * m, sigmaY: 0.8 * m));
        _wort(t, 3.4, const Color(0xFFFFB347)).paint(c, Offset.zero);
        c.restore();
      }
      p.paint(c, Offset.zero);
      c.restore();
      y += 3.1;
    }
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final tag = _tag(spiel), auf = spiel.wert('vorhang'), k = tag * (0.2 + 0.8 * auf), o = ecke + _mitte * m;
    c
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, 74 * m, [Color.fromRGBO(18, 12, 26, 0.24 * (1 - k)), Color.fromRGBO(18, 12, 26, 0.66 - 0.42 * k)], const [0.25, 1]))
      ..drawCircle(o, 70 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 70 * m, [Color.fromRGBO(255, 206, 130, 0.13 * k), const Color(0x00FFCE82)]));
    if (!spiel.getan('stall')) return;
    // Zum Schluss schaut noch jemand über die Fensterbank. Es hat etwas gehört, das mit ihm zu tun hat.
    final s = Stift(c, 1319), b = ecke + (hoch ? const Offset(25, 88) : const Offset(53, 62)) * m;
    c
      ..save()
      ..translate(b.dx, b.dy - (hoch ? 4 : 5) * m * (l.ruhig ? 1 : (spiel.vorbei / 0.8).clamp(0.0, 1.0)))
      ..scale(m * (hoch ? 1.0 : 1.15));
    _maleGucker(s, l);
    c.restore();
  }

  /// Trüffel von vorn: zwei Ohren, ein Rüssel und sehr viel Hoffnung.
  void _maleGucker(Stift s, Maschinenlage l) {
    const f = Color(0xFFE9A79A);
    final zu = !l.ruhig && (l.t % 3.4) < 0.14;
    for (final k in const [-1.0, 1.0]) {
      final w = l.ruhig ? 0.0 : 0.5 * math.sin(l.t * 2 + k);
      s
        ..koerper(Path()..moveTo(k * 2, -4.6)..quadraticBezierTo(k * 4.2, -9.4 + w, k * 7.2, -7 + w)..quadraticBezierTo(k * 7, -3.6, k * 5, -2)..close(), ton(f, -0.1), h: 0.5, glanz: 0.2)
        ..koerper(Path()..moveTo(k * 3.2, -4.8)..quadraticBezierTo(k * 4.6, -7.6 + w, k * 6.2, -6.4 + w)..quadraticBezierTo(k * 6, -4, k * 4.8, -3)..close(), const Color(0xFFCF7F78), h: 0, kante: 0);
    }
    s
      ..koerper(ovalPfad(const Offset(0, 0), 12.6, 11.6), f, h: 0.8, glanz: 0.26, tief: 0.28)
      ..koerper(s.klecks(const Offset(-3.2, -3), 1.9, 1.6, unruhe: 0.16), const Color(0x996B5048), h: 0, kante: 0)
      ..koerper(ovalPfad(const Offset(0, 1.9), 6, 4.2), const Color(0xFFDD8F86), h: 0.6, glanz: 0.26);
    for (final k in const [-1.0, 1.0]) {
      s.koerper(ovalPfad(Offset(k * 1.1, 1.9), 0.9, 1.5), const Color(0xFF7A3E38), h: 0, kante: 0);
      if (zu) {
        s.strich(Offset(k * 3 - 0.7, -1.7), Offset(k * 3 + 0.7, -1.7), const Color(0xFF2A1814), 0.3);
      } else {
        s
          ..kreis(Offset(k * 3, -1.8), 0.8, const Color(0xFF1A1210))
          ..kreis(Offset(k * 3 - 0.22, -2.1), 0.28, const Color(0xEEFFFFFF));
      }
    }
  }
}
