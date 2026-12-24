import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Der Kamin im Gewölbe: Klappe, Scheite, Späne, ein Streichholz und eine Heißluftpistole, die nicht dorthin gehört.
class Kaminfeuer extends Maschinenbild {
  Kaminfeuer(Rect frei, Size g) : super(frei, g, const Size(50, 74), const Size(104, 56));

  Offset _w(double hx, double hy, double qx, double qy) => hoch ? Offset(hx, hy) : Offset(qx, qy);

  Rect get _loch => hoch ? const Rect.fromLTRB(7.5, 25, 42.5, 52) : const Rect.fromLTRB(28, 19, 76, 45.5);
  double get _sims => hoch ? 20.5 : 15;
  Offset get _glut => Offset(_loch.center.dx, _loch.bottom - 4.6);

  Maschinenteil _von(Offset a, Offset b, double griff, {double naehe = 9}) => Maschinenteil(a, weg: b - a, griff: griff, naehe: naehe);

  @override
  late final teile = {
    'klappe': Maschinenteil(_w(45.8, 14.5, 90, 14), weg: Offset(0, hoch ? -10.5 : -10), griff: 6),
    'scheit1': _von(_w(9, 59.6, 9, 47.6), _glut + const Offset(-6.4, 1.6), 6.6),
    'scheit2': _von(_w(25.4, 58.8, 10.6, 51.8), _glut + const Offset(6.2, 1.8), 6.6),
    'scheit3': _von(_w(41.6, 59.8, 24.4, 51.4), _glut + const Offset(0.4, -1.8), 6.6),
    'nass1': Maschinenteil(_w(9.4, 67, 96, 47.6), griff: 6.4),
    'nass2': Maschinenteil(_w(26, 67.8, 93.4, 51.8), griff: 6.4),
    'spaene': _von(_w(41.6, 67.4, 80, 50.8), _glut + const Offset(0, -4.6), 5.4),
    'schachtel': Maschinenteil(Offset(_w(6.6, 0, 33, 0).dx, _sims - 2.7), weg: const Offset(9.4, 0), griff: 6),
    'streichholz': _von(Offset(_w(16, 0, 42.4, 0).dx, _sims - 2.7), _glut + const Offset(0, -5.4), 6),
    'foen': _von(Offset(_w(36, 0, 66, 0).dx, _sims - 3.6), _w(42.4, 44, 78, 37), 7),
    'abzug': Maschinenteil(_w(42.4, 44, 78, 37), griff: 7),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'schachtel' => s.wert('schachtel') < 1,
    'streichholz' => s.wert('schachtel') >= 1 && s.wert('streichholz') < 1,
    'foen' => s.wert('foen') < 1,
    'abzug' => s.wert('foen') >= 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) {
    'klappe' => 'gitter',
    'schachtel' => 'streichholz',
    'streichholz' => 'licht',
    'spaene' => 'hand_spaene',
    'foen' => 'schalter',
    'abzug' => 'hand_feuer',
    _ => 'hand_scheit',
  };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => {
    if (s.wert('streichholz') >= 1) 'quelle_kamin': (laut: s.geschafft ? 0.7 : 0.3, tonhoehe: 1),
    if (s.gedrueckt) 'quelle_haartrockner': (laut: 0.45, tonhoehe: 1.2),
  };

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 421), z = s.z, l = _loch, x = l.center.dx;
    // Alte Bruchsteine, warm und ein wenig krumm.
    c.drawRect(alles, Paint()..color = const Color(0xFF4C4238));
    void mauer(Rect r, double hoehe, Color f) {
      for (var y = r.top, i = 0; y < r.bottom; y += hoehe, i++) {
        for (var q = r.left - (i.isEven ? 0 : 4); q < r.right;) {
          final b = z.zwischen(6.5, 11);
          s.koerper(s.klecks(Offset(q + b / 2, y + hoehe / 2), b * 0.53, hoehe * 0.53, ecken: 9, unruhe: 0.07), misch(f, ton(f, -0.22), z.naechste()), h: 0.1, glanz: 0.14, tief: 0.24, kante: 0.16);
          q += b;
        }
      }
    }

    mauer(alles, 5.4, const Color(0xFF8B7B66));
    // Der Rauchfang läuft nach oben zu.
    final fang = vieleck([Offset(l.left - 3, _sims), Offset(l.left + l.width * 0.16, alles.top - 1), Offset(l.right - l.width * 0.16, alles.top - 1), Offset(l.right + 3, _sims)]);
    s.schatten(fang, h: 2.4, staerke: 0.5);
    c
      ..save()
      ..clipPath(fang);
    mauer(Rect.fromLTRB(l.left - 4, alles.top - 1, l.right + 4, _sims + 1), 4.4, const Color(0xFFA08E74));
    // Oben hängt ein Schild, das niemand mehr lesen kann.
    c
      ..restore()
      ..drawPath(fang, Paint()..shader = ui.Gradient.linear(Offset(l.left, 0), Offset(l.right, 0), const [Color(0x22FFE8C0), Color(0x00000000), Color(0x44000000)], const [0, 0.5, 1]));
    // Gewände und Öffnung.
    s.koerper(Path()..addRect(Rect.fromLTRB(l.left - 4.6, _sims, l.right + 4.6, l.bottom + 1)), const Color(0xFF9C8B73), h: 1.4, glanz: 0.18, tief: 0.3);
    for (var y = _sims + 4.6; y < l.bottom; y += 6.4) {
      for (final (a, b) in [(l.left - 4.4, l.left), (l.right, l.right + 4.4)]) {
        s.strich(Offset(a, y + z.zwischen(-0.6, 0.6)), Offset(b, y + z.zwischen(-0.6, 0.6)), const Color(0x66302418), 0.3);
      }
    }
    final loch = Path()
      ..moveTo(l.left, l.bottom)
      ..lineTo(l.left, l.top + 5)
      ..quadraticBezierTo(l.left + 1, l.top, x, l.top - 0.6)
      ..quadraticBezierTo(l.right - 1, l.top, l.right, l.top + 5)
      ..lineTo(l.right, l.bottom)
      ..close();
    s.koerper(loch, const Color(0xFF17110D), h: 0, glanz: 0, tief: 0.2, kante: 0.4);
    c
      ..save()
      ..clipPath(loch);
    // Die Rückwand: verrußte Ziegel.
    for (var y = l.top, i = 0; y < l.bottom - 5; y += 3, i++) {
      for (var q = l.left + 3 - (i.isEven ? 0 : 2.8); q < l.right - 3; q += 5.6) {
        s.koerper(eckPfad(Offset(q + 2.8, y + 1.5), 5.2, 2.6, 0.3), misch(const Color(0xFF3A2A20), const Color(0xFF241A14), z.naechste()), h: 0, glanz: 0.1, tief: 0.2, kante: 0.08);
      }
    }
    c.drawRect(l, Paint()..shader = ui.Gradient.linear(l.topCenter, l.bottomCenter, const [Color(0xDD080504), Color(0x33080504)], const [0, 0.8]));
    c.drawPath(vieleck([Offset(l.left, l.bottom), Offset(l.left + 4, l.bottom - 5.4), Offset(l.right - 4, l.bottom - 5.4), Offset(l.right, l.bottom)]), Paint()..color = const Color(0xFF4A3F35));
    for (var i = 0; i < 90; i++) {
      s.kreis(Offset(z.zwischen(l.left + 4, l.right - 4), z.zwischen(l.bottom - 5, l.bottom - 0.6)), z.zwischen(0.1, 0.4), i.isEven ? const Color(0x66C9BDAE) : const Color(0x66140E0A));
    }
    c.restore();
    // Der Balken über der Öffnung.
    maleHolz(s, eckPfad(Offset(x, _sims + 1.8), l.width + 13, 4.4, 0.7), const Color(0xFF6B4527), h: 1.4);
    // Der Fußboden davor.
    final boden = Rect.fromLTRB(alles.left, l.bottom + 1, alles.right, alles.bottom + 1);
    c.drawRect(boden, Paint()..color = const Color(0xFF5E5346));
    for (var y = boden.top, i = 0, h = 5.4; y < boden.bottom; y += h, h += 1.2, i++) {
      for (var q = boden.left - (i.isEven ? 0 : 7); q < boden.right; q += 14) {
        s.koerper(eckPfad(Offset(q + 7, y + h / 2), 13.6, h - 0.4, 0.6), misch(const Color(0xFF7C6F5E), const Color(0xFF66594A), z.naechste()), h: 0, glanz: 0.12, tief: 0.16, kante: 0.16);
      }
    }
    c.drawRect(Rect.fromLTRB(l.left - 4.6, boden.top, l.right + 4.6, boden.top + 2.4), Paint()..shader = ui.Gradient.linear(Offset(0, boden.top), Offset(0, boden.top + 2.4), const [Color(0x66000000), Color(0x00000000)]));
    // Eine Pfütze unter dem nassen Holz.
    for (final k in ['nass1', 'nass2']) {
      final o = teile[k]!.ort + const Offset(0.6, 1.6);
      c.drawPath(s.klecks(o, 8, 2.4, unruhe: 0.2), Paint()..color = const Color(0x55182028));
      c.drawPath(s.klecks(o + const Offset(-0.6, -0.2), 6.4, 1.7, unruhe: 0.2), Paint()..color = const Color(0x2ECFE4F2));
    }
    // Der Schlitz für die Klappe, mit einem Pfeil nach oben.
    final k = teile['klappe']!;
    s.koerper(eckPfad(k.ort + k.weg / 2, 7, k.weg.dy.abs() + 9, 1), const Color(0xFF3C3A38), h: 0.8, glanz: 0.2);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 422), t = l.ruhig ? 3.0 : l.t, h = _loch, auf = spiel.wert('klappe');
    double zittert(String k) => 0.06 * math.sin(l.t * 40) * (l.wackelt[k] ?? 0);
    final k = teile['klappe']!, brennt = spiel.wert('streichholz') >= 1, glut = !brennt ? 0.0 : (0.24 + 0.5 * spiel.wert('abzug') + (spiel.geschafft ? 0.26 : 0)).clamp(0.0, 1.0);
    // Im Rauchfang geht oben ein Streifen Nacht auf.
    c
      ..save()
      ..clipRect(Rect.fromLTRB(h.left + 5, h.top + 0.6, h.right - 5, h.top + 6))
      ..drawOval(Rect.fromCenter(center: Offset(h.center.dx, h.top + 1.8), width: h.width * 0.42, height: 4.4 * auf), Paint()..color = Color.fromRGBO(110, 140, 185, 0.75 * auf))
      ..restore();
    if (auf > 0.4) {
      for (var i = 0; i < 4; i++) {
        final u = (t * 0.5 + i / 4) % 1, x = h.center.dx + math.sin(i * 2.4 + u * 3) * 4;
        c.drawLine(Offset(x, h.bottom - 8 - 14 * u), Offset(x, h.bottom - 10.4 - 14 * u), Paint()..strokeWidth = 0.22..strokeCap = StrokeCap.round..color = Color.fromRGBO(210, 225, 240, 0.28 * math.sin(u * math.pi)));
      }
    }
    if (glut > 0) _schein(c, glut, t);
    // Was im Kamin liegt.
    for (final e in const [('scheit1', 0.06), ('scheit2', -0.09), ('scheit3', 0.03)]) {
      if (spiel.wert(e.$1) >= 1) _scheit(c, wo(e.$1, spiel, l), e.$2, e.$1.hashCode & 7, glut: glut);
    }
    if (spiel.wert('spaene') >= 1) _spaene(c, wo('spaene', spiel, l), verbrannt: glut > 0.4);
    if (glut > 0) _feuer(c, _glut + const Offset(0, -1.5), glut, t);
    maleHebel(c, k.ort, k.ort + k.weg, k.ort + k.weg * auf + Offset(12 * zittert('klappe'), 0), const Color(0xFF2E2A28));
    // Was noch auf dem Boden und auf dem Sims liegt.
    for (final e in const [('scheit1', 0.05), ('scheit2', -0.04), ('scheit3', 0.08)]) {
      if (spiel.wert(e.$1) < 1 && l.hand != e.$1) _scheit(c, wo(e.$1, spiel, l), e.$2 + zittert(e.$1), e.$1.hashCode & 7);
    }
    _scheit(c, teile['nass1']!.ort, 0.03 + zittert('nass1'), 3, nass: true);
    _scheit(c, teile['nass2']!.ort, -0.05 + zittert('nass2'), 5, nass: true);
    for (final (i, k) in ['nass1', 'nass2'].indexed) {
      final u = (t * 0.45 + i * 0.5) % 1, o = teile[k]!.ort + Offset(-3 + 5.0 * i, 2 + 1.5 * u);
      c.drawOval(Rect.fromCenter(center: o, width: 0.6, height: 1), Paint()..color = Color.fromRGBO(205, 230, 245, 0.85 * (1 - u)));
    }
    if (spiel.wert('spaene') < 1 && l.hand != 'spaene') _spaene(c, wo('spaene', spiel, l), w: zittert('spaene'));
    // Die Schachtel mit der Reibfläche, daneben das Hölzchen.
    final da = teile['schachtel']!, reibt = spiel.wert('schachtel');
    s
      ..koerper(eckPfad(da.ort + const Offset(3.4, 1.3), 9, 2.6, 0.2), const Color(0xFFB8422E), h: 0.5, glanz: 0.25)
      ..koerper(eckPfad(da.ort + const Offset(3.4, 0.3), 8.6, 0.8, 0.1), const Color(0xFF4A3024), h: 0, glanz: 0.05)
      ..koerper(eckPfad(da.ort + const Offset(3.4, 1.7), 3.6, 1.2, 0.1), const Color(0xFFF0DFB0), h: 0);
    if (reibt < 1) {
      _hoelzchen(c, da.ort + da.weg * reibt + const Offset(0, -0.2), 0, t);
      if (reibt > 0.15) s.hauch(da.ort + da.weg * reibt, 2.4, const Color(0x99FFC860));
    } else if (spiel.wert('streichholz') < 1 && l.hand != 'streichholz') {
      _hoelzchen(c, wo('streichholz', spiel, l) + const Offset(0, -0.4), 1, t);
    }
    if (spiel.wert('foen') < 1 && l.hand != 'foen') _pistole(c, wo('foen', spiel, l), 0, zittert('foen'));
    if (spiel.wert('foen') >= 1) {
      final o = teile['abzug']!.ort, blaest = spiel.gedrueckt;
      _pistole(c, o + (blaest ? Offset(0.15 * math.sin(t * 60), 0) : Offset.zero), 1, hoch ? 0.12 : 0.1);
      if (blaest) {
        for (var i = 0; i < 9; i++) {
          final u = (t * 2.4 + i / 9) % 1, a = o + const Offset(-6.6, -2), b = _glut + Offset(2, -6 + math.sin(i * 2.0) * 3);
          final q = Offset.lerp(a, b, u)!;
          c.drawLine(q, q + const Offset(-1.8, 0.3), Paint()..strokeWidth = 0.3..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 214, 160, 0.6 * math.sin(u * math.pi)));
        }
      }
    }
    final hand = l.hand;
    if (hand != null && (hand == 'streichholz' || spiel.wert(hand) < 1)) {
      final o = wo(hand, spiel, l);
      switch (hand) {
        case 'scheit1' || 'scheit2' || 'scheit3':
          _scheit(c, o, 0.02, hand.hashCode & 7, hoehe: 2.6);
        case 'spaene':
          _spaene(c, o, hoehe: 2);
        case 'streichholz' when spiel.wert('streichholz') < 1:
          _hoelzchen(c, o, 1, t);
        case 'foen':
          _pistole(c, o, 0.6, 0.06, hoehe: 2.4);
      }
    }
  }

  void _scheit(Canvas c, Offset o, double w, int samen, {bool nass = false, double glut = 0, double hoehe = 0.7}) {
    final s = Stift(c, 430 + samen), z = s.z, f = misch(nass ? const Color(0xFF4A3626) : const Color(0xFF9A6F43), const Color(0xFF1E130C), glut * 0.55);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final p = Path()
      ..moveTo(-7, -1.9)
      ..quadraticBezierTo(0, -2.7, 6, -2.1)
      ..lineTo(6, 2.1)
      ..quadraticBezierTo(0, 2.6, -7, 2)
      ..close();
    s.koerper(p, f, h: hoehe, glanz: 0.18, tief: 0.4);
    c
      ..save()
      ..clipPath(p);
    for (var i = 0; i < 11; i++) {
      final x = z.zwischen(-7, 4), y = z.zwischen(-2.1, 2), b = z.zwischen(1.5, 5);
      s.linie(Path()..moveTo(x, y)..quadraticBezierTo(x + b / 2, y + z.zwischen(-0.4, 0.4), x + b, y), i.isEven ? ton(f, -0.45) : ton(f, 0.22), 0.22);
    }
    if (nass) c.drawRect(const Rect.fromLTRB(-7, -2.2, 6, -1.3), Paint()..color = const Color(0x55DCEBF5));
    c.restore();
    final q = ovalPfad(const Offset(6, 0), 2.6, 4.3);
    s.koerper(q, misch(nass ? const Color(0xFF8A6A48) : const Color(0xFFDDB27A), const Color(0xFF3A1C0C), glut * 0.5), h: 0, glanz: 0.16, tief: 0.14);
    for (final r in const [0.72, 0.44, 0.18]) {
      s.linie(ovalPfad(const Offset(6, 0), 2.6 * r, 4.3 * r), const Color(0x885A3A1C), 0.18);
    }
    if (glut > 0) {
      for (var i = 0; i < 6; i++) {
        s.strich(Offset(-6 + i * 2.1, -1.9 + (i % 3) * 0.3), Offset(-4.9 + i * 2.1, -1.8 + (i % 2) * 0.4), Color.fromRGBO(255, 130, 40, 0.8 * glut), 0.4);
      }
    }
    c.restore();
  }

  void _spaene(Canvas c, Offset o, {double w = 0, bool verbrannt = false, double hoehe = 0.6}) {
    final s = Stift(c, 441), z = s.z;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    if (hoehe > 1) c.drawOval(const Rect.fromLTRB(-3, 1.4, 6, 4.6), Paint()..color = const Color(0x44000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2));
    for (var i = 0; i < 17; i++) {
      final a = Offset(z.zwischen(-3.8, 3.8), z.zwischen(-1.4, 1.5)), r = z.zwischen(0.7, 1.4), d = z.zwischen(0, 6);
      final p = Path()..addArc(Rect.fromCenter(center: a, width: r * 2.4, height: r * 1.5), d, z.zwischen(3, 5));
      s.strang(p, verbrannt ? const Color(0xFF4A2A18) : misch(const Color(0xFFF0CD90), const Color(0xFFCC9A58), z.naechste()), 0.5, h: 0.2, glanz: !verbrannt);
    }
    c.restore();
  }

  void _hoelzchen(Canvas c, Offset o, double an, double t) {
    final s = Stift(c, 442);
    s
      ..strang(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx + 5.4, o.dy + 2.2), const Color(0xFFE6C78E), 0.6)
      ..koerper(ovalPfad(o, 1.3, 1.1), an > 0 ? const Color(0xFF2A1A14) : const Color(0xFFB8322A), h: 0.2);
    if (an > 0) {
      s.hauch(o + const Offset(0, -1.4), 9, const Color(0x55FFC060));
      _zunge(c, o + const Offset(0, 0.3), 1.2, 4 + 0.5 * math.sin(t * 13), math.sin(t * 8) * 0.4, 1);
    }
  }

  void _zunge(Canvas c, Offset o, double b, double h, double neig, double a) {
    Path p(double k) => Path()
      ..moveTo(o.dx - b * k, o.dy - h * 0.14 * (1 - k))
      ..cubicTo(o.dx - b * 1.2 * k, o.dy - h * 0.42 * k, o.dx - b * 0.2 + neig * 0.4, o.dy - h * 0.6 * k, o.dx + neig, o.dy - h * k)
      ..cubicTo(o.dx + b * 0.4 + neig * 0.4, o.dy - h * 0.6 * k, o.dx + b * 1.25 * k, o.dy - h * 0.4 * k, o.dx + b * k, o.dy - h * 0.14 * (1 - k))
      ..quadraticBezierTo(o.dx, o.dy + b * 0.7 * k, o.dx - b * k, o.dy - h * 0.14 * (1 - k))
      ..close();
    c
      ..drawPath(p(1), Paint()..color = Color.fromRGBO(255, 112, 26, 0.72 * a))
      ..drawPath(p(0.7), Paint()..color = Color.fromRGBO(255, 178, 52, 0.85 * a))
      ..drawPath(p(0.4), Paint()..color = Color.fromRGBO(255, 243, 190, 0.92 * a));
  }

  void _feuer(Canvas c, Offset o, double k, double t) {
    const n = 7;
    for (var i = 0; i < n; i++) {
      final x = (i - (n - 1) / 2) * 2.5 * (0.5 + k * 0.7), mitte = 1 - (i - (n - 1) / 2).abs() / n * 1.5;
      final f = 0.72 + 0.2 * math.sin(t * (6.1 + i) + i * 1.9) + 0.12 * math.sin(t * 11.3 + i * 4);
      _zunge(c, o + Offset(x, -0.6 + (i.isEven ? 0.8 : 0)), 1.1 + 1.5 * k, (3 + 13 * k) * mitte * f, math.sin(t * 4 + i) * 1.3, 0.55 + 0.4 * k);
    }
    for (var i = 0; i < 8; i++) {
      final u = (t * (0.5 + 0.06 * i) + i * 0.37) % 1;
      c.drawCircle(o + Offset(math.sin(i * 2.7 + u * 5) * (3 + 3 * u), -3 - 17 * u * k), 0.24, Paint()..color = Color.fromRGBO(255, 190, 90, (1 - u) * k));
    }
  }

  void _schein(Canvas c, double k, double t) {
    final o = _glut + const Offset(0, -3), r = 24 * (0.9 + 0.05 * math.sin(t * 9));
    c.drawCircle(o, r, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, r, [Color.fromRGBO(255, 130, 40, 0.42 * k), const Color(0x00FF8228)]));
  }

  /// Eine Heißluftpistole aus dem Baumarkt, die Düse nach links. Mit [an] glüht sie vorn.
  void _pistole(Canvas c, Offset o, double an, double w, {double hoehe = 0.6}) {
    final s = Stift(c, 443);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    const rot = Color(0xFFD9542B), schwarz = Color(0xFF2B2C30);
    s
      ..strang(Path()..moveTo(4.4, 3.4)..cubicTo(6, 6.4, 8.6, 5, 10.5, 7.4), schwarz, 0.7)
      ..metall(vieleck(const [Offset(-7, -1.9), Offset(-3.4, -2.3), Offset(-3.4, 0.3), Offset(-7, -0.1)]), const Color(0xFFB9BEC2), h: hoehe)
      ..koerper(Path()..addRRect(RRect.fromLTRBAndCorners(-3.8, -3, 5.4, 0.9, topRight: const Radius.circular(1.9), bottomRight: const Radius.circular(1.4), topLeft: const Radius.circular(0.4), bottomLeft: const Radius.circular(0.4))), rot, h: hoehe, glanz: 0.35)
      ..koerper(vieleck(const [Offset(0.8, 0.6), Offset(4.2, 0.6), Offset(5.6, 4.6), Offset(2.6, 5)]), schwarz, h: hoehe * 0.6, glanz: 0.25)
      ..koerper(eckPfad(const Offset(0.7, 1.7), 1.1, 1.8, 0.4), const Color(0xFFF0C23A), h: 0.1);
    for (var i = 0; i < 3; i++) {
      s.strich(Offset(2 + i * 0.9, -2.2), Offset(2 + i * 0.9, -0.2), const Color(0x88301008), 0.3);
    }
    if (an >= 1) s.hauch(const Offset(-7, -1), 2.6, const Color(0x99FFA040));
    c.restore();
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    // Es ist Nacht im Gewölbe. Jede Flamme macht es ein Stück heller, und am Ende kommt der Rauch.
    final t = l.ruhig ? 3.0 : l.t, k = spiel.wert('streichholz') < 1 ? 0.0 : 0.35 + 0.35 * spiel.wert('abzug') + (spiel.geschafft ? 0.3 : 0), o = ecke + _glut * m;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, 62 * m, [Color.fromRGBO(12, 8, 20, 0.1 * (1 - k)), Color.fromRGBO(12, 8, 20, 0.36 - 0.1 * k)], const [0.2, 1]));
    if (k > 0) c.drawCircle(o, 52 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 52 * m, [Color.fromRGBO(255, 140, 50, 0.22 * k * (0.92 + 0.08 * math.sin(t * 10))), const Color(0x00FF8C32)]));
    if (!spiel.geschafft) return;
    final rauch = ((spiel.vorbei - 0.5) / 2.2).clamp(0.0, 1.0), s = ecke + Offset(_loch.center.dx, _loch.top + 1) * m;
    for (var i = 0; i < 12; i++) {
      final u = (t * 0.16 + i / 12) % 1, q = s + Offset(math.sin(i * 2.1 + t * 0.5) * (8 + 12 * u), 1 - 20 * u) * m, r = (3 + 9 * u) * m;
      c.drawCircle(q, r, Paint()..shader = ui.Gradient.radial(q, r, [Color.fromRGBO(150, 145, 140, 0.4 * rauch * math.sin(u * math.pi)), const Color(0x00968F8C)]));
    }
  }
}
