import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Eine Kiste voller Ofenrohre, von vorn. Klopft man daran, klingt jedes anders. Nur eins sagt nichts: Darin steckt etwas.
/// Es ist in einen Putzlappen gewickelt, und um den Lappen läuft ein Bindfaden.
class Rohrkiste extends Maschinenbild {
  Rohrkiste(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  Rect get _kiste => hoch ? const Rect.fromLTWH(3, 4, 44, 42) : const Rect.fromLTWH(4, 5, 60, 46);
  Offset get _sack => hoch ? const Offset(25, 67) : const Offset(85.5, 34);
  double get _boden => hoch ? 38 : 27;

  /// Mitte, Halbmesser und Ton von jedem Rohr.
  late final _rohre = <String, (Offset, double, int)>{
    if (hoch) ...{
      'rohr1': (const Offset(12.4, 36.4), 6.2, 69),
      'rohr2': (const Offset(24.4, 37.6), 5.0, 75),
      'rohr3': (const Offset(39.6, 38.6), 4.2, 87),
      'rohr4': (const Offset(10.8, 24.2), 5.2, 75),
      'rohr5': (const Offset(39.6, 11.6), 4.8, 81),
      'rohr6': (const Offset(24.2, 12.0), 6.2, 69),
      'rohr7': (const Offset(11.4, 12.4), 5.2, 81),
    } else ...{
      'rohr1': (const Offset(15.4, 41.4), 7.0, 63),
      'rohr2': (const Offset(29.4, 43.0), 5.4, 75),
      'rohr3': (const Offset(57.4, 43.6), 4.6, 87),
      'rohr4': (const Offset(13.2, 26.8), 6.4, 69),
      'rohr5': (const Offset(57.4, 14.4), 4.8, 81),
      'rohr6': (const Offset(41.6, 14.2), 6.6, 69),
      'rohr7': (const Offset(26.6, 15.4), 6.0, 75),
      'rohr8': (const Offset(14.2, 14.0), 4.8, 87),
    },
  };
  Offset get _dick => hoch ? const Offset(28.4, 25.0) : const Offset(39.4, 29.6);
  double get _dickR => hoch ? 7.6 : 9.4;

  @override
  late final teile = {
    for (final e in _rohre.entries) e.key: Maschinenteil(e.value.$1, griff: e.value.$2),
    'dick': Maschinenteil(_dick, griff: _dickR),
    'lappen': Maschinenteil(_dick + const Offset(0, 2), weg: const Offset(0, 11), griff: 8),
    'buendel': Maschinenteil(_dick + const Offset(0, 5), weg: _sack - _dick - const Offset(0, 5), griff: 9, naehe: 12),
    'schnur': Maschinenteil(_sack + const Offset(3, -1), weg: Offset(hoch ? 15 : 14, -5), griff: 6),
    'zipfel1': Maschinenteil(_sack + const Offset(-3, -4), weg: const Offset(-10, -9), griff: 6),
    'zipfel2': Maschinenteil(_sack + const Offset(3, 4), weg: const Offset(10, 9), griff: 6),
    'russ': Maschinenteil(_sack, griff: 9, flecken: [
      for (final o in const [Offset(-3.6, -5.6), Offset(1.2, -6.2), Offset(4.2, -3.4), Offset(-1.6, -2), Offset(-4.4, 0.6), Offset(2.2, 1), Offset(-2.4, 4.4), Offset(1.4, 5.8), Offset(4.4, 4.2)]) _sack + o * _gross,
    ]),
  };

  /// Auf dem Sack liegt es näher vor den Augen als in der Kiste.
  static const _gross = 1.22;

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'lappen' => s.wert('dick') >= 1 && s.wert('lappen') < 1,
    'buendel' => s.wert('lappen') >= 1 && s.wert('buendel') < 1,
    'schnur' => s.wert('buendel') >= 1,
    'zipfel1' || 'zipfel2' => s.wert('schnur') >= 1,
    'russ' => s.wert('zipfel1') + s.wert('zipfel2') >= 2,
    _ => true,
  };

  @override
  int? rohrton(String teil) => _rohre[teil]?.$3;

  @override
  String klang(String teil) => switch (teil) { 'dick' => 'klopfen', 'schnur' => 'faden_ab', 'buendel' => 'ding_buch', 'russ' => 'hand_streichen', _ => 'hand_tuch' };

  @override
  String wischklang(String teil) => 'hand_tuch';

  static const _blech = Color(0xFF4A4F55), _lappen = Color(0xFF8D8A84), _blau = Color(0xFF27488F), _gold = Color(0xFFD9A93F);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1211), z = s.z, k = _kiste;
    // Eine Bretterwand, davor ein Boden aus Dielen.
    const holz = Color(0xFF6B4A33);
    for (var x = alles.left - z.zwischen(0, 5), i = 0; x < alles.right; x += 9.4, i++) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(x, alles.top, x + 9.1, _boden)), ton(holz, -0.28 + 0.08 * (i % 3)), h: 0);
    }
    c.drawRect(Rect.fromLTRB(alles.left, alles.top, alles.right, _boden), Paint()..shader = ui.Gradient.linear(Offset(0, alles.top), Offset(0, _boden), const [Color(0x66120A08), Color(0x22120A08)]));
    for (var y = _boden, i = 0; y < alles.bottom; y += 6.6, i++) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left, y, alles.right, y + 6.3)), ton(const Color(0xFF7A5638), -0.12 + 0.07 * (i % 2)), h: 0);
    }
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(_boden + 3, alles.bottom));
      s.koerper(gedreht(ovalPfad(Offset.zero, 1.5, 0.9), z.zwischen(0, math.pi), o), const Color(0xFF5A3018), h: 0.24, glanz: 0.3);
    }
    // Die Kiste: hinten dunkel, rundherum Bretter.
    s
      ..schatten(Path()..addRect(k), h: 2.4, staerke: 0.75)
      ..koerper(Path()..addRect(k), const Color(0xFF1C120D), h: 0);
    c.drawRect(k, Paint()..shader = ui.Gradient.linear(k.topCenter, k.bottomCenter, const [Color(0xCC080504), Color(0x22080504)]));
    for (final e in _rohre.entries) {
      _rohr(c, e.value.$1, e.value.$2, e.key.hashCode % 7 / 7);
    }
    _rohr(c, _dick, _dickR, 0.4, dick: true);
    const rand = Color(0xFFA57C4C);
    for (final r in [
      Rect.fromLTRB(k.left - 2.4, k.bottom - 1.2, k.right + 2.4, k.bottom + 3.6),
      Rect.fromLTRB(k.left - 2.4, k.top - 3.4, k.right + 2.4, k.top + 1),
      Rect.fromLTRB(k.left - 2.4, k.top - 3.4, k.left + 1.6, k.bottom + 3.6),
      Rect.fromLTRB(k.right - 1.6, k.top - 3.4, k.right + 2.4, k.bottom + 3.6),
    ]) {
      maleHolz(s, Path()..addRect(r), rand, h: 0.9);
    }
    for (final o in [k.topLeft + const Offset(-0.4, -1.2), k.topRight + const Offset(0.4, -1.2), k.bottomLeft + const Offset(-0.4, 1.4), k.bottomRight + const Offset(0.4, 1.4)]) {
      s.metall(kreisPfad(o, 0.6), const Color(0xFF7A7F84), h: 0.2);
    }
    _maleSack(c, s);
  }

  /// Ein praller Kakaosack, von oben. Er ist der Tisch.
  void _maleSack(Canvas c, Stift s) {
    final o = _sack, b = hoch ? 22.5 : 19.0, h = hoch ? 17.0 : 20.5;
    final p = Stift.weich([
      for (var i = 0; i < 16; i++)
        o + Offset(math.cos(i / 16 * math.pi * 2) * b * (1 + 0.1 * math.pow(math.sin(i / 8 * math.pi * 2), 2)), math.sin(i / 16 * math.pi * 2) * h * (1 + 0.1 * math.pow(math.sin(i / 8 * math.pi * 2), 2))),
    ]);
    s.koerper(p, const Color(0xFFB08C5C), h: 2.2, glanz: 0.24, tief: 0.42);
    c
      ..save()
      ..clipPath(p);
    for (var x = o.dx - b * 1.2; x < o.dx + b * 1.2; x += 0.9) {
      s.linie(Path()..moveTo(x, o.dy - h * 1.3)..quadraticBezierTo(x + (x - o.dx) * 0.12, o.dy, x, o.dy + h * 1.3), const Color(0x22402410), 0.22);
    }
    for (var y = o.dy - h * 1.2; y < o.dy + h * 1.2; y += 0.9) {
      s.linie(Path()..moveTo(o.dx - b * 1.3, y)..quadraticBezierTo(o.dx, y + (y - o.dy) * 0.12, o.dx + b * 1.3, y), const Color(0x22FFF0D0), 0.2);
    }
    for (final (x, y, x2, y2) in [(-0.9, -0.5, -0.5, -0.7), (0.6, -0.8, 0.86, -0.4), (-0.8, 0.6, -0.4, 0.84), (0.5, 0.8, 0.88, 0.46)]) {
      s.linie(Path()..moveTo(o.dx + x * b, o.dy + y * h)..quadraticBezierTo(o.dx + (x + x2) * 0.44 * b, o.dy + (y + y2) * 0.44 * h, o.dx + x2 * b, o.dy + y2 * h), const Color(0x55402410), 0.7);
    }
    c.restore();
  }

  /// Das offene Ende von einem Rohr.
  void _rohr(Canvas c, Offset o, double r, double dreh, {bool dick = false}) {
    final s = Stift(c, (o.dx * 31 + o.dy).round()), f = misch(_blech, const Color(0xFF5E4A3E), dreh * 0.6);
    s.metall(kreisPfad(o, r), f, h: 1.1);
    // Wie es nach hinten ins Dunkle läuft.
    for (var i = 0; i < 5; i++) {
      final k = 1 - i * 0.05;
      c.drawCircle(o + Offset(0.12, 0.2) * i.toDouble(), r * 0.86 * k, Paint()..color = misch(ton(f, 0.12), const Color(0xFF070506), 0.2 + i * 0.2));
    }
    c.drawCircle(
      o + const Offset(0.6, 1),
      r * 0.66,
      Paint()..shader = ui.Gradient.radial(o + Offset(-r * 0.1, r * 0.2), r * 0.7, const [Color(0xFF040304), Color(0x00040304)], const [0.6, 1]),
    );
    s
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: r * 0.93), math.pi * 1.05, 1.3), const Color(0xAAE6ECF0), r * 0.05)
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: r * 0.8), 0.3, 1.5), const Color(0x44DCE4EA), r * 0.06);
    // Die Naht.
    final d = Offset.fromDirection(dreh * 6.2);
    s.strich(o + d * r * 0.86, o + d * r, const Color(0xFF17181A), 0.3);
    for (var i = 0; i < 3; i++) {
      s.hauch(o + Offset.fromDirection(dreh * 6 + i * 2.1, r * 0.92), r * 0.24, const Color(0x44A0522A));
    }
    if (dick) s.hauch(o + Offset(0, r * 0.7), r * 0.5, const Color(0x55100C0C));
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 1213);
    // Was beim Anklopfen zittert.
    for (final e in [..._rohre.entries.map((e) => (e.key, e.value.$1, e.value.$2)), ('dick', _dick, _dickR)]) {
      final w = l.wackelt[e.$1] ?? 0;
      if (w <= 0) continue;
      for (var i = 0; i < 3; i++) {
        final u = (1 - w) * 1.4 - i * 0.22;
        if (u > 0 && u < 1) s.linie(kreisPfad(e.$2, e.$3 * (1 + 0.5 * u)), Color.fromRGBO(255, 236, 200, 0.5 * (1 - u) * w), 0.4);
      }
    }
    final zu = spiel.wert('dick') >= 1, zieh = spiel.wert('lappen'), trag = spiel.wert('buendel');
    if (zu && zieh < 1) _maleZipfelImRohr(c, s, zieh, l);
    if (zieh >= 1) {
      final o = trag >= 1 ? _sack : wo('buendel', spiel, l), auf = trag >= 1;
      if (!auf && l.frei['buendel'] == null) {
        // Es liegt noch halb im Rohr.
        c
          ..save()
          ..clipRect(Rect.fromLTRB(_dick.dx - 12, _dick.dy - _dickR * 0.5, _dick.dx + 12, _dick.dy + 24));
        _maleBuendel(c, s, o, 0.86, spiel, l);
        c.restore();
      } else {
        _maleBuendel(c, s, o, auf ? _gross : 1, spiel, l);
      }
    }
  }

  void _maleZipfelImRohr(Canvas c, Stift s, double w, Maschinenlage l) {
    final o = _dick + const Offset(0, 1), y = 11 * w, z = 0.4 * math.sin(l.t * 36) * (l.wackelt['lappen'] ?? 0);
    c
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: _dick, radius: _dickR * 0.82))..addRect(Rect.fromLTRB(_dick.dx - 8, _dick.dy + _dickR * 0.3, _dick.dx + 8, _dick.dy + 26)));
    final p = Path()
      ..moveTo(o.dx - 4.6, o.dy - 3)
      ..cubicTo(o.dx - 5.4 + z, o.dy + 1 + y * 0.5, o.dx - 3.4, o.dy + 2 + y * 0.8, o.dx - 1.2 + z, o.dy + 4.6 + y)
      ..quadraticBezierTo(o.dx + 1 + z, o.dy + 6 + y, o.dx + 2.2, o.dy + 3.8 + y)
      ..cubicTo(o.dx + 4, o.dy + 2 + y * 0.7, o.dx + 5.6, o.dy + 0.6 + y * 0.4, o.dx + 4.4, o.dy - 3)
      ..close();
    s.koerper(p, _lappen, h: 0.9, glanz: 0.2, tief: 0.4);
    for (final (a, b) in const [(-2.4, -0.8), (0.4, 0.4), (2.6, 1.4)]) {
      s.linie(Path()..moveTo(o.dx + a, o.dy - 2)..quadraticBezierTo(o.dx + a - 0.5, o.dy + 1 + y * 0.5, o.dx + b + z, o.dy + 3.6 + y), const Color(0x552A2624), 0.4);
    }
    c
      ..drawRect(Rect.fromLTRB(o.dx - 8, o.dy - 6, o.dx + 8, o.dy + 2.6), Paint()..shader = ui.Gradient.linear(Offset(0, o.dy - 4), Offset(0, o.dy + 2.6), const [Color(0xE6050404), Color(0x00050404)]))
      ..restore();
  }

  /// Das Bündel: ein graues Tuch, vier Zipfel, eine Schnur. Darin liegt ein Buch.
  void _maleBuendel(Canvas c, Stift s, Offset o, double k, MaschinenSpiel spiel, Maschinenlage l) {
    double glatt(double x) => x * x * (3 - 2 * x);
    final a = glatt(spiel.wert('zipfel1')), b = glatt(spiel.wert('zipfel2')), schnur = spiel.wert('schnur');
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k)
      ..rotate(-0.06 + 0.02 * math.sin(l.t * 30) * (l.wackelt['buendel'] ?? 0));
    const x = 6.6, y = 8.4;
    const ecken = [Offset(-x, -y), Offset(x, -y), Offset(x, y), Offset(-x, y)];
    final p = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-x, -y, x, y), const Radius.circular(1.6)));
    s.koerper(p, ton(_lappen, -0.12), h: 1.4, tief: 0.34);
    // Offene Zipfel liegen unter dem Buch, geschlossene darüber.
    void zipfel(int i, double w) {
      final e = ecken[i], f = ecken[(i + 1) % 4], m = (e + f) / 2, aussen = m * 2.02, innen = m * -0.06, q = Offset.lerp(innen, aussen, w)!;
      final t = Path()
        ..moveTo(e.dx, e.dy)
        ..quadraticBezierTo((e.dx + q.dx) / 2 + (w > 0.5 ? 0.5 : -0.3), (e.dy + q.dy) / 2 + 0.4, q.dx, q.dy)
        ..quadraticBezierTo((f.dx + q.dx) / 2 + 0.3, (f.dy + q.dy) / 2 - 0.4, f.dx, f.dy)
        ..close();
      s
        ..koerper(t, w > 0.5 ? ton(_lappen, 0.12) : ton(_lappen, 0.02 - 0.05 * i), h: 0.5 + math.sin(w * math.pi) * 1.4, glanz: 0.2, tief: 0.26)
        ..linie(Path()..moveTo(m.dx, m.dy)..quadraticBezierTo((m.dx + q.dx) / 2 + 0.4, (m.dy + q.dy) / 2 + 0.3, q.dx * 0.92, q.dy * 0.92), const Color(0x332A2624), 0.35);
      if (i == 2) s.hauch(Offset.lerp(m, q, 0.5)!, 2, const Color(0x55201A18));
    }

    // Oben und links gehören zum ersten Zipfel, unten und rechts zum zweiten.
    final wie = [(0, a), (3, a), (2, b), (1, b)];
    for (final (i, w) in wie) {
      if (w > 0.5) zipfel(i, w);
    }
    if (a > 0 || b > 0) _maleBuch(c, s, spiel);
    for (final (i, w) in wie) {
      if (w <= 0.5) zipfel(i, w);
    }
    if (schnur < 1) _maleSchnur(s, schnur);
    c.restore();
  }

  void _maleSchnur(Stift s, double w) {
    const f = Color(0xFFCBA96E);
    final d = Offset(hoch ? 15.0 : 14.0, -5) * w;
    if (w < 0.55) {
      final k = 1 - w * 1.2;
      s
        ..strang(Path()..moveTo(-6.8, 0.4)..quadraticBezierTo(0, 0.9 + w * 4, 6.8, 0.2), f, 0.55, h: 0.3)
        ..strang(Path()..moveTo(0.2, -8.6)..quadraticBezierTo(0.6 + w * 4, 0, -0.1, 8.6), f, 0.55, h: 0.3)
        ..strang(Path()..moveTo(0.3, 0.6)..cubicTo(-5 * k, -4.4 * k, -6.4 * k, 1.4, 0.3, 0.6), f, 0.5, h: 0.4);
    }
    s
      ..strang(Path()..moveTo(0.3 + d.dx * 0.6, 0.6 + d.dy * 0.6)..cubicTo(5 + d.dx, -5.6 + d.dy, 7 + d.dx, 0.8 + d.dy, 2.6 + d.dx, 0.4 + d.dy), f, 0.5, h: 0.4)
      ..strang(Path()..moveTo(0.3 + d.dx * 0.3, 0.6 + d.dy * 0.4)..quadraticBezierTo(2 + d.dx, 3 + d.dy, 4.6 + d.dx, 3.4 + d.dy), f, 0.5, h: 0.4)
      ..koerper(kreisPfad(Offset(0.3 + d.dx * 0.6, 0.6 + d.dy * 0.6), 0.75), f, h: 0.3);
  }

  void _maleBuch(Canvas c, Stift s, MaschinenSpiel spiel) {
    const r = Rect.fromLTRB(-5.2, -7, 5.2, 7);
    // Streifen, die oben und rechts herausschauen.
    final z = Stift(c, 1217);
    for (var i = 0; i < 6; i++) {
      final x = -4 + i * 1.5 + z.z.zwischen(-0.3, 0.3);
      z.papier(gedreht(eckPfad(Offset(0, -z.z.zwischen(0.2, 0.9)), 1.1, 3), z.z.zwischen(-0.14, 0.14), Offset(x, -7.2)), ton(const Color(0xFFF0E4C6), z.z.zwischen(-0.1, 0.2)), h: 0.2, fasern: 6);
    }
    for (var i = 0; i < 4; i++) {
      z.papier(gedreht(eckPfad(Offset(z.z.zwischen(0.1, 0.8), 0), 3, 1.1), z.z.zwischen(-0.12, 0.12), Offset(5.2, -4.4 + i * 2.9)), ton(const Color(0xFFEBDDBB), z.z.zwischen(-0.1, 0.2)), h: 0.2, fasern: 6);
    }
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.35, 0.4)), const Radius.circular(0.5))), const Color(0xFFE9DDBE), h: 0.9, glanz: 0.1)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6))), _blau, h: 0, glanz: 0.22, tief: 0.34)
      ..linie(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.55), const Radius.circular(0.4))), _gold, 0.36)
      ..strich(const Offset(-3.9, -6.6), const Offset(-3.9, 6.6), const Color(0x55101C3C), 0.4);
    // Ein kleiner Stern in Gold.
    s.metall(
      vieleck([for (var i = 0; i < 10; i++) const Offset(0.6, -1.4) + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? 2.1 : 0.9)]),
      _gold,
      h: 0.15,
    );
    s.strich(const Offset(-1.6, 2.6), const Offset(2.8, 2.4), _gold, 0.3);
    if (spiel.wert('russ') >= 1) {
      s.linie(Path()..moveTo(-4.4, -6)..lineTo(-1, -6.4), const Color(0x77FFFFFF), 0.3);
      return;
    }
    final weg = spiel.sauber['russ'] ?? const <int>{};
    for (final (i, o) in teile['russ']!.flecken.indexed) {
      if (weg.contains(i)) continue;
      c
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6)));
      s
        ..hauch((o - _sack) / _gross, 3.6, const Color(0xEE17130F))
        ..hauch((o - _sack) / _gross + const Offset(0.6, 0.5), 2.4, const Color(0xCC17130F));
      c.restore();
    }
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final u = spiel.wert('buendel'), o = ecke + Offset.lerp(_kiste.center, _sack, u)! * m, t = l.ruhig ? 1.0 : 0.96 + 0.04 * math.sin(l.t * 6.1) * math.sin(l.t * 2.3);
    c
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, 74 * m, const [Color(0x00100A0C), Color(0x99100A0C)], const [0.3, 1]))
      ..drawCircle(o, 46 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 46 * m, [Color.fromRGBO(255, 190, 110, 0.16 * t), const Color(0x00FFBE6E)]));
  }
}
