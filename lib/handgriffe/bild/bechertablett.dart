import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube;
import 'maschinen.dart';
import 'stift.dart';

/// Drei Uhr nachts: elf Becher auf einer Holztruhe, einer davon wackelt, und alle anderen schlafen.
class Bechertablett extends Maschinenbild {
  Bechertablett(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  Rect get _truhe => hoch ? const Rect.fromLTRB(6, 29, 44, 49) : const Rect.fromLTRB(4, 25, 46, 47);
  Rect get _stapel => hoch ? const Rect.fromLTRB(2, 64, 38, 75) : const Rect.fromLTRB(64, 34, 102, 46);
  Rect get _stein => hoch ? const Rect.fromLTRB(40, 60, 51, 75) : const Rect.fromLTRB(50.6, 37, 61, 46);

  /// Mitte der Unterkante des Tabletts.
  Offset get _unten => _truhe.topCenter - const Offset(0, 0.3);
  Offset get _oben => _unten - const Offset(0, 6.4);
  Offset get _decke => Offset(_stapel.center.dx, _stapel.top + 0.8);

  /// Wo die elf Becher stehen, und welcher wackelt.
  static final _becher = [for (var i = 0; i < 5; i++) Offset(-10.8 + 5.4 * i, -2.8), for (var i = 0; i < 6; i++) Offset(-13.5 + 5.4 * i, -1)];
  static const _wackler = 9;
  static const _farben = [Color(0xFF5E7F9A), Color(0xFFC98A4B), Color(0xFF7A9A6A), Color(0xFFD7C9A8), Color(0xFF8C6A8E)];

  @override
  late final teile = {
    'zettel': Maschinenteil(_stapel.topLeft + Offset(hoch ? 9 : 11, 0.4), weg: _unten + _becher[_wackler] + const Offset(0, 0.6) - _stapel.topLeft - Offset(hoch ? 9 : 11, 0.4), griff: 6.5, naehe: 9),
    'wackler': Maschinenteil(_unten + _becher[_wackler] - const Offset(0, 2.6), griff: 3.4),
    'links': Maschinenteil(_unten + const Offset(-18.6, -1.6), griff: 5.5),
    'rechts': Maschinenteil(_unten + const Offset(18.6, -1.6), griff: 5.5),
    'heben': Maschinenteil(_unten - const Offset(0, 3), weg: _oben - _unten, griff: 13),
    'tablett': Maschinenteil(_oben, weg: _decke - _oben, griff: 15, naehe: 9),
    'stein': Maschinenteil(_stein.center, griff: 6),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'zettel' => s.wert('zettel') < 1,
    'wackler' => s.wert('zettel') < 1,
    'links' || 'rechts' => s.wert('heben') <= 0,
    'heben' => s.wert('heben') < 1,
    'tablett' => s.wert('heben') >= 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) {
    'zettel' => 'karte',
    'links' || 'rechts' => 'stufe',
    _ => 'hand_becher',
  };

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 561), z = s.z, boden = hoch ? 47.0 : 42.0;
    // Der Gewölbekeller bei Nacht, blaue Steine, ein bisschen Glut von irgendwoher.
    c.drawRect(alles, Paint()..color = const Color(0xFF262C3E));
    for (var y = alles.top, i = 0; y < boden; y += 5.4, i++) {
      for (var x = alles.left - (i.isEven ? 0 : 5); x < alles.right; x += 10) {
        s.koerper(eckPfad(Offset(x + 5, y + 2.7), 9.6, 5.1, 0.9), misch(const Color(0xFF4B546E), const Color(0xFF39415A), z.naechste()), h: 0, glanz: 0.1, tief: 0.2, kante: 0.16);
      }
    }
    // Ein Bogen, dahinter die Treppe nach oben.
    final m = hoch ? const Offset(25, 25) : const Offset(82, 28), breite = hoch ? 34.0 : 32.0, bogen = Path()
      ..moveTo(m.dx - breite / 2, boden)
      ..lineTo(m.dx - breite / 2, m.dy - 6)
      ..arcToPoint(Offset(m.dx + breite / 2, m.dy - 6), radius: Radius.circular(breite / 2))
      ..lineTo(m.dx + breite / 2, boden)
      ..close();
    s.koerper(bogen, const Color(0xFF161A28), h: 0, glanz: 0, tief: 0.2);
    c
      ..save()
      ..clipPath(bogen);
    for (var i = 0; i < 7; i++) {
      s.koerper(Path()..addRect(Rect.fromLTWH(m.dx - breite / 2 + i * 4.4, boden - 3.2 * (i + 1), breite, 3.4)), misch(const Color(0xFF2C3348), const Color(0xFF485270), i / 7), h: 0.3, glanz: 0.14);
    }
    s.hauch(Offset(m.dx + breite / 2, m.dy - 14), 18, const Color(0x44F0C070));
    c.restore();
    s.linie(bogen, const Color(0x553A4460), 0.8);
    c.drawRect(Rect.fromLTRB(alles.left, boden, alles.right, alles.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, alles.bottom), const [Color(0xFF3A4054), Color(0xFF1C2030)]));
    for (var y = boden, i = 0; y < alles.bottom; y += 5 + i, i++) {
      s.strich(Offset(alles.left, y), Offset(alles.right, y), const Color(0x44101420), 0.4);
      for (var x = alles.left + (i.isEven ? 4 : 11); x < alles.right; x += 14) {
        s.strich(Offset(x, y), Offset(x - 1, y + 5 + i), const Color(0x44101420), 0.4);
      }
    }
    // Die Truhe.
    final t = _truhe;
    s.schatten(Path()..addRect(t), h: 1.6);
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(t, const Radius.circular(0.8))), const Color(0xFF6B4A30), h: 0.6);
    for (var i = 1; i < 4; i++) {
      s.strich(Offset(t.left, t.top + 5 + i * 3.8), Offset(t.right, t.top + 5 + i * 3.8), const Color(0x66201208), 0.3);
    }
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(t.left - 1.2, t.top, t.right + 1.2, t.top + 4.4), const Radius.circular(0.8))), const Color(0xFF7D5838), h: 0.8);
    for (final x in [t.left + 5, t.right - 5]) {
      s.metall(Path()..addRect(Rect.fromLTRB(x - 1.2, t.top, x + 1.2, t.bottom)), const Color(0xFF50545C), h: 0.3);
      for (final y in [t.top + 2, t.top + 8, t.bottom - 3]) {
        maleSchraube(s, Offset(x, y), 0.5);
      }
    }
    s
      ..metall(eckPfad(Offset(t.center.dx, t.top + 5.4), 5, 5.6, 0.8), const Color(0xFF8A7444), h: 0.4)
      ..kreis(Offset(t.center.dx, t.top + 5), 0.7, const Color(0xFF14100C))
      ..strich(Offset(t.center.dx, t.top + 5), Offset(t.center.dx, t.top + 7), const Color(0xFF14100C), 0.6);
    // Der Stein. Er sieht harmlos aus.
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(_stein, const Radius.circular(1.2))), const Color(0xFF6A7288), h: 0.9, glanz: 0.18, tief: 0.24)
      ..koernung(Path()..addRect(_stein.deflate(0.6)), 50, const Color(0x33FFFFFF), const Color(0x44000000), r: 0.16);
    // Der Stapel Decken: Karos, Streifen, eine mit Sternen.
    final d = _stapel, n = hoch ? 3 : 4, h = d.height / n;
    s.schatten(Path()..addRRect(RRect.fromRectAndRadius(d, const Radius.circular(2))), h: 1);
    const stoffe = [Color(0xFF9A4F48), Color(0xFF4F7A78), Color(0xFFC79A58), Color(0xFF5F6296)];
    for (var i = n - 1; i >= 0; i--) {
      final r = Rect.fromLTRB(d.left + z.zwischen(-0.8, 0.8), d.top + i * h, d.right + z.zwischen(-0.8, 0.8), d.top + (i + 1) * h + 0.6), p = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(h * 0.48)));
      s.koerper(p, stoffe[i], h: 0.4, glanz: 0.2, tief: 0.26);
      c
        ..save()
        ..clipPath(p);
      for (var x = r.left + 2; x < r.right; x += i.isEven ? 4 : 6) {
        i.isEven ? s.strich(Offset(x, r.top), Offset(x, r.bottom), const Color(0x44FFF0D8), 0.7) : s.kreis(Offset(x, r.center.dy), 0.5, const Color(0x88FFF0C0));
      }
      s.strich(Offset(r.left, r.center.dy + 0.3), Offset(r.right, r.center.dy + 0.3), const Color(0x44180C08), 0.24);
      c.restore();
    }
    // Eine Grubenlampe spendet das bisschen Licht, das es gibt.
    final q = hoch ? const Offset(46.4, 45.6) : const Offset(53, 21);
    if (!hoch) s.strich(Offset(q.dx, alles.top), Offset(q.dx, q.dy - 3), const Color(0xFF20242E), 0.4);
    s
      ..metall(eckPfad(q + const Offset(0, 2.4), 4, 1.6, 0.4), const Color(0xFF9A7E44), h: 0.3)
      ..glas(eckPfad(q, 3, 3.6, 0.6), const Color(0xFFFFE3A0), h: 0, dichte: 0.6)
      ..metall(eckPfad(q + const Offset(0, -2.4), 3.6, 1.4, 0.5), const Color(0xFF9A7E44), h: 0.2)
      ..koerper(ovalPfad(q + const Offset(0, 0.3), 1, 2), const Color(0xFFFFF6D0), h: 0);
    c.drawRect(alles, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(q, hoch ? 40 : 52, const [Color(0x88FFC060), Color(0x33E09040), Color(0x00000000)], const [0, 0.4, 1]));
  }

  void _tasse(Stift s, Offset fuss, Color f, {double w = 0}) {
    s.c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..rotate(w);
    s
      ..linie(Path()..addArc(const Rect.fromLTRB(1.2, -4.6, 3.6, -1.5), -1.5, 3), ton(f, -0.1), 0.6)
      ..koerper(Path()..moveTo(-2.2, -5.4)..lineTo(2.2, -5.4)..lineTo(1.9, -0.6)..quadraticBezierTo(1.8, 0, 1.2, 0)..lineTo(-1.2, 0)..quadraticBezierTo(-1.8, 0, -1.9, -0.6)..close(), f, h: 0.3, glanz: 0.22, tief: 0.26)
      ..strich(const Offset(-2.05, -3.6), const Offset(2.05, -3.6), const Color(0x55FFF4DC), 0.5)
      ..koerper(ovalPfad(const Offset(0, -5.4), 4.4, 1.3), ton(f, 0.1), h: 0, glanz: 0.1)
      ..koerper(ovalPfad(const Offset(0, -5.3), 3.5, 0.9), const Color(0xFF2A1A18), h: 0, glanz: 0.1);
    s.c.restore();
  }

  void _handschuh(Canvas c, Offset o, double seite) {
    final s = Stift(c, 563);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(seite, 1);
    const wolle = Color(0xFF3E6E72);
    s
      ..koerper(gedreht(eckPfad(const Offset(-5, 0), 9, 5, 1.6), -0.5, Offset.zero), const Color(0xFF54483E), h: 0.8)
      ..koerper(Path()..moveTo(-3, -2.6)..cubicTo(0, -4.2, 3.4, -3, 4, -0.6)..cubicTo(4.4, 1.4, 2, 2.6, 0, 2.4)..cubicTo(-2, 2.8, -3.8, 1.6, -3.6, 0)..close(), wolle, h: 0.6)
      ..koerper(gedreht(eckPfad(Offset.zero, 4.4, 1.9, 0.9), 0.25, const Offset(2.4, -2.8)), ton(wolle, 0.08), h: 0.4);
    for (var i = 0; i < 3; i++) {
      s.strich(Offset(1 + i * 0.9, -0.8), Offset(1.4 + i * 0.9, 1.6), const Color(0x44102428), 0.24);
    }
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 562), t = l.ruhig ? 0.0 : l.t, fest = spiel.wert('zettel') >= 1, oben = spiel.wert('heben') >= 1;
    final ab = spiel.wert('tablett') >= 1 && l.frei['tablett'] == null, o = wo(oben ? 'tablett' : 'heben', spiel, l) + (oben ? Offset.zero : const Offset(0, 3)), schreck = math.max(l.wackelt['tablett'] ?? 0, l.wackelt['heben'] ?? 0);
    // Der Zettel: erst ein Blatt, dann ein Eckchen unter dem Becher.
    final zettel = wo('zettel', spiel, l);
    void blatt() {
      c
        ..save()
        ..translate(zettel.dx, zettel.dy)
        ..rotate(-0.12 + 0.05 * math.sin(l.t * 40) * (l.wackelt['zettel'] ?? 0));
      s
        ..papier(eckPfad(Offset.zero, 8.6, 5.4, 0.1), const Color(0xFFF6ECD2), h: 0.4, fasern: 14)
        ..schrift(const Rect.fromLTWH(-3.4, -1.8, 6.8, 3.4), 2, const Color(0xFF7A3A5A), breite: 0.24);
      c.restore();
    }

    if (!fest && l.hand != 'zettel') blatt();
    // Das Tablett mit seinen elf Bechern.
    final neigung = 0.02 * math.sin(l.t * 30) * schreck + (l.hand == 'tablett' && !l.ruhig ? 0.008 * math.sin(l.t * 5) : 0);
    if (oben && !ab) c.drawOval(Rect.fromCenter(center: Offset(o.dx, math.max(o.dy + 6, _truhe.top + 1)), width: 34, height: 3), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(neigung);
    const messing = Color(0xFFB08A48);
    s
      ..metall(ovalPfad(const Offset(0, -2.2), 37, 4.6), ton(messing, 0.05), h: spiel.wert('heben') * 0.4)
      ..koerper(ovalPfad(const Offset(0, -2.3), 34.6, 3.7), const Color(0xFF7D602E), h: 0, glanz: 0.1, tief: 0.1);
    for (final (i, b) in _becher.indexed) {
      final kipp = i == _wackler && !fest ? 0.11 * math.sin(t * 7) + 0.03 : 0.0, zittert = 0.09 * schreck * math.sin(l.t * 38 + i * 1.7);
      if (i == _wackler && fest) s.koerper(vieleck([b + const Offset(-1.8, 0.5), b + const Offset(2.4, 0.5), b + const Offset(2.2, -0.3)]), const Color(0xFFF6ECD2), h: 0);
      _tasse(s, b, _farben[i * 3 % _farben.length], w: kipp + zittert);
    }
    s.metall(Path()..addPath(Path()..moveTo(-18.5, -2.2)..quadraticBezierTo(0, 2.4, 18.5, -2.2)..lineTo(18.2, -1.2)..quadraticBezierTo(0, 3.6, -18.2, -1.2)..close(), Offset.zero), messing, h: 0.3);
    for (final d in const [-1.0, 1.0]) {
      s.linie(Path()..addArc(Rect.fromCenter(center: Offset(d * 18.6, -2), width: 3.4, height: 3), d < 0 ? math.pi / 2 : -math.pi / 2, math.pi), messing, 0.8);
      if (spiel.wert(d < 0 ? 'links' : 'rechts') >= 1 && !ab) _handschuh(c, Offset(d * 19, -1.4), -d);
    }
    // Der letzte Becher sagt leise Pling.
    if (ab && !l.ruhig) {
      final u = (spiel.vorbei * 1.4).clamp(0.0, 1.0);
      for (var i = 0; i < 5 && u < 1; i++) {
        final w = -math.pi / 2 + (i - 2) * 0.5, b = _becher[_wackler] - const Offset(0, 6);
        s.strich(b + Offset.fromDirection(w, 1.4 + 2 * u), b + Offset.fromDirection(w, 2.6 + 3.4 * u), Color.fromRGBO(255, 232, 170, 1 - u), 0.3);
      }
    }
    c.restore();
    if (!fest && l.hand == 'zettel') blatt();
    // Oben schläft jemand, und zwar hörbar.
    if (!l.ruhig) {
      final q = hoch ? const Offset(33, 14) : const Offset(90, 15);
      for (var i = 0; i < 3; i++) {
        final u = (t * 0.22 + i / 3) % 1, k = 0.8 + 1.5 * u, z = q + Offset(3 * math.sin(u * 5 + i) + 4 * u, -10 * u);
        s.linie(Path()..moveTo(z.dx - k, z.dy - k)..lineTo(z.dx + k, z.dy - k)..lineTo(z.dx - k, z.dy + k)..lineTo(z.dx + k, z.dy + k), Color.fromRGBO(210, 220, 250, 0.6 * math.sin(u * math.pi)), 0.36);
      }
    }
  }
}
