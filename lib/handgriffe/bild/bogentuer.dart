import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Die Bogentür mit dem geschnitzten Vogel und ihrer Schramme. Davor liegt ein Verbandskasten für Türen.
class Bogentuer extends Maschinenbild {
  Bogentuer(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  Offset _w(double hx, double hy, double qx, double qy) => hoch ? Offset(hx, hy) : Offset(qx, qy);

  Offset get _schramme => _w(25, 11, 36, 8.2);
  Offset get _vogel => _w(25, 29, 36, 23.6);
  Offset get _ranke => _w(25, 45.6, 36, 39.6);
  double get _bank => hoch ? 52.5 : 9;

  /// Wo die Schramme das Holz aufgerissen hat.
  Offset _riss(double k) => _schramme + Offset(-14 + 28 * k, 1.6 * math.sin(k * 5) - 2.4 * k + 1);

  late final List<Offset> _wachs = () {
    final z = MaterialZufall(521);
    return [for (var i = 0; i < 30; i++) _riss((i + 0.5) / 30) + Offset(z.zwischen(-0.8, 0.8), z.zwischen(-1.3, 1.3))];
  }();
  late final List<Offset> _staub = () {
    final z = MaterialZufall(522);
    return [for (var i = 0; i < 40; i++) _riss(z.naechste()) + Offset(z.zwischen(-1.6, 1.6), z.zwischen(-2.6, 3.4))];
  }();

  Maschinenteil _von(Offset a, Offset b, double griff, {double naehe = 8}) => Maschinenteil(a, weg: b - a, griff: griff, naehe: naehe);
  Offset _loch(int i) => _ranke + Offset(i == 0 ? -8 : 8, 0);

  @override
  late final teile = {
    'schramme': Maschinenteil(_schramme, griff: 15, flecken: _wachs),
    'staub': Maschinenteil(_schramme, griff: 15, flecken: _staub),
    'spachtel': Maschinenteil(_w(6, 60.4, 75, 16), griff: 7),
    'pinsel': Maschinenteil(_w(14.6, 60.4, 85, 16), griff: 6),
    'oel': _von(_w(23.4, 60, 96, 16.6), _schramme + const Offset(2.4, -4.6), 6),
    'ranke': _von(_w(38.6, 58, 82, 35), _ranke, 8),
    'nagel1': _von(_w(34.4, 67, 95, 34), _loch(0), 5),
    'nagel2': _von(_w(42.6, 67, 100.6, 36), _loch(1), 5),
    'loch1': Maschinenteil(_loch(0), griff: 5.5),
    'loch2': Maschinenteil(_loch(1), griff: 5.5),
  };

  @override
  Map<String, String> get statt => const {'spachtel': 'schramme', 'pinsel': 'staub'};

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'loch1' || 'loch2' => s.wert('nagel1') >= 1 && s.wert('nagel2') >= 1,
    // Gewischt wird an der Tür, aber nur mit dem, was gerade dran ist.
    'staub' => s.wert('schramme') >= 1 && s.wert('staub') < 1,
    'schramme' => s.wert('schramme') < 1,
    _ => true,
  };

  @override
  String wischklang(String teil) => teil == 'schramme' ? 'hand_kratzen' : 'hand_pinsel';

  @override
  String klang(String teil) => switch (teil) {
    'oel' => 'hand_oel',
    'ranke' => 'hand_beschlag',
    'nagel1' || 'nagel2' => 'nadel',
    'loch1' || 'loch2' => 'hand_nagel',
    _ => 'stufe',
  };

  @override
  double get lappen => 3.6;

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 511), z = s.z, tuer = hoch ? Rect.fromLTRB(2.4, alles.top - 2, 47.6, 50.6) : Rect.fromLTRB(5, alles.top - 2, 67, alles.bottom + 2), x = tuer.center.dx;
    // Sandstein um den Bogen.
    c.drawRect(alles, Paint()..color = const Color(0xFFB59C76));
    for (var y = alles.top, i = 0; y < alles.bottom; y += 7, i++) {
      for (var q = alles.left - (i.isEven ? 0 : 6); q < alles.right; q += 12) {
        s.koerper(eckPfad(Offset(q + 6, y + 3.5), 11.7, 6.7, 0.5), misch(const Color(0xFFC2A980), const Color(0xFFA88E69), z.naechste()), h: 0, glanz: 0.12, tief: 0.16, kante: 0.18);
      }
    }
    // Die Tür: fünf Bohlen aus dunkler Eiche.
    s.schatten(Path()..addRect(tuer.inflate(1)), h: 1.6, staerke: 0.7);
    const eiche = Color(0xFF6A4426);
    final n = hoch ? 5 : 6, b = tuer.width / n;
    for (var i = 0; i < n; i++) {
      maleHolz(s, Path()..addRect(Rect.fromLTWH(tuer.left + i * b + 0.1, tuer.top, b - 0.2, tuer.height)), misch(eiche, const Color(0xFF7D5331), z.naechste()), h: 0.2);
    }
    for (var i = 0; i < 60; i++) {
      final o = Offset(z.zwischen(tuer.left + 1, tuer.right - 1), z.zwischen(alles.top, tuer.bottom - 4)), lang = z.zwischen(3, 10);
      s.linie(Path()..moveTo(o.dx, o.dy)..relativeQuadraticBezierTo(z.zwischen(-0.5, 0.5), lang / 2, 0, lang), i.isEven ? const Color(0x33201008) : const Color(0x1EF0C890), 0.18);
    }
    // Die Rille der Schramme, heller, wo das Holz frisch ist.
    final riss = Path()..moveTo(_riss(0).dx, _riss(0).dy), breit = Path();
    for (var i = 1; i <= 24; i++) {
      riss.lineTo(_riss(i / 24).dx, _riss(i / 24).dy);
    }
    breit.addPath(riss, Offset.zero);
    s
      ..linie(breit, const Color(0xFF3A2010), 2.3)
      ..linie(breit.shift(const Offset(0.1, 0.3)), const Color(0xFFC79660), 1.2)
      ..linie(breit.shift(const Offset(0, -0.4)), const Color(0xFF4A2A14), 0.4);
    for (var i = 0; i < 16; i++) {
      final o = _riss(z.naechste());
      s.strich(o, o + Offset(z.zwischen(-2, 2), z.zwischen(-0.8, 0.8)), const Color(0xAAD9AE78), 0.18);
    }
    _schnitzvogel(c, _vogel, 1);
    // Wo die Ranke hingehört, ist das Holz heller, mit zwei alten Löchern.
    s
      ..linie(_rankenpfad(_ranke), const Color(0x55E8C08A), 1.6)
      ..kreis(_loch(0), 0.75, const Color(0xFF1C0E06))
      ..kreis(_loch(1), 0.75, const Color(0xFF1C0E06));
    // Das Tuch mit dem Werkzeug.
    final tuch = hoch ? Rect.fromLTRB(1, _bank, 49, 73) : Rect.fromLTRB(70, _bank - 3, 105, 45), p = s.blatt(tuch.width, tuch.height, wellig: 0.5).shift(tuch.center);
    if (hoch) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left, 50.8, alles.right, alles.bottom + 1)), const Color(0xFF8A6238), h: 1);
    } else {
      maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(tuch.inflate(1.6), const Radius.circular(1))), const Color(0xFF8A6238), h: 1.4);
    }
    s.koerper(p, const Color(0xFFD9D2C2), h: 0.5, glanz: 0.18, tief: 0.12);
    c
      ..save()
      ..clipPath(p);
    for (var i = -3; i < 30; i++) {
      s.strich(Offset(tuch.left + i * 5, tuch.top), Offset(tuch.left + i * 5, tuch.bottom), const Color(0x33A8483A), 0.9);
      s.strich(Offset(tuch.left, tuch.top + i * 5), Offset(tuch.right, tuch.top + i * 5), const Color(0x33A8483A), 0.9);
    }
    c
      ..restore()
      ..drawRect(alles, Paint()..shader = ui.Gradient.radial(Offset(x, hoch ? 24 : 26), alles.longestSide * 0.62, const [Color(0x22FFE0A0), Color(0x00000000), Color(0x66140A04)], const [0, 0.5, 1]));
  }

  /// Der Vogel im Holz. [froh] geht von beleidigt bis versöhnt.
  void _schnitzvogel(Canvas c, Offset o, double alpha) {
    final s = Stift(c, 512);
    c
      ..save()
      ..translate(o.dx, o.dy);
    const holz = Color(0xFF80542F), dunkel = Color(0xFF4A2C16);
    s.koerper(eckPfad(Offset.zero, 27, 25, 2.4), const Color(0xFF5E3B20), h: 0, glanz: -0.16, tief: -0.12, kante: 0.4);
    // Zwei Zweige rahmen ihn ein.
    for (final d in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(d * 2, 11)..cubicTo(d * 9, 10.5, d * 12, 4, d * 11, -8), holz, 0.9, h: 0.4);
      for (var i = 0; i < 6; i++) {
        final k = i / 5, q = Offset(d * (4 + 7.6 * math.sin(k * 1.4)), 10.4 - 17 * k);
        s.koerper(gedreht(Path()..moveTo(0, 0)..quadraticBezierTo(1.4, -1.4, 0, -3.8)..quadraticBezierTo(-1.4, -1.4, 0, 0)..close(), d * (i.isEven ? 1.2 : -0.5), q), ton(holz, 0.06), h: 0.25);
      }
    }
    // Schwanz, Leib, Flügel, Kopf.
    s
      ..koerper(Path()..moveTo(-4, 3)..lineTo(-10.4, 8.6)..lineTo(-7.6, 9)..lineTo(-6.6, 10.4)..lineTo(-1, 5.6)..close(), holz, h: 0.4)
      ..koerper(Path()..moveTo(-5.4, 2)..cubicTo(-5, -3, -1, -6, 3, -5.4)..cubicTo(7, -4.4, 7.4, 2, 4, 5.4)..cubicTo(1, 8, -5, 7, -5.4, 2)..close(), ton(holz, 0.05), h: 0.7, glanz: 0.22)
      ..koerper(kreisPfad(const Offset(3.6, -5.8), 3.7), ton(holz, 0.08), h: 0.5, glanz: 0.24)
      ..koerper(vieleck(const [Offset(6.8, -6.8), Offset(10.6, -5.2), Offset(6.8, -4.6)]), const Color(0xFFA9743F), h: 0.3)
      ..koerper(Path()..moveTo(-4.4, 0.6)..cubicTo(-1, -3.4, 3, -2.8, 3.6, 0)..cubicTo(2.6, 3.6, -2.6, 5, -7.4, 5)..close(), const Color(0xFF8E6036), h: 0.5, glanz: 0.2);
    for (var i = 0; i < 4; i++) {
      s.linie(Path()..moveTo(2.6 - i * 1.7, 0.2 + i * 0.5)..quadraticBezierTo(0.6 - i * 1.7, 3 + i * 0.2, -3 - i * 0.9, 4 + i * 0.2), dunkel, 0.3);
    }
    s
      ..strang(Path()..moveTo(0.4, 6.8)..lineTo(0.2, 9.6), dunkel, 0.6, h: 0.2)
      ..strang(Path()..moveTo(2.6, 6)..lineTo(2.8, 9.4), dunkel, 0.6, h: 0.2)
      ..kreis(const Offset(4.6, -6.3), 0.8, const Color(0xFF241208))
      ..kreis(const Offset(4.4, -6.6), 0.22, const Color(0xCCFFE6C0));
    c.restore();
  }

  Path _rankenpfad(Offset o) => Path()
    ..moveTo(o.dx - 8, o.dy)
    ..cubicTo(o.dx - 5.4, o.dy - 4.4, o.dx - 2.6, o.dy + 4.4, o.dx, o.dy)
    ..cubicTo(o.dx + 2.6, o.dy - 4.4, o.dx + 5.4, o.dy + 4.4, o.dx + 8, o.dy);

  void _beschlag(Canvas c, Offset o, double w, {double hoehe = 0.6}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final s = Stift(c, 513);
    const eisen = Color(0xFF3B4046);
    s.strang(_rankenpfad(Offset.zero), eisen, 1.2, h: hoehe);
    for (final (x, y, d) in const [(-4.6, -1.6, -0.7), (-1.6, 1.8, 2.3), (2.2, -1.8, 0.5), (5.2, 1.7, 2.6)]) {
      s.koerper(gedreht(Path()..moveTo(0, 0)..cubicTo(2, -0.8, 2, -2.6, 0, -3.8)..cubicTo(-2, -2.6, -2, -0.8, 0, 0)..close(), d, Offset(x, y)), eisen, h: hoehe * 0.6, glanz: 0.3);
    }
    for (final x in const [-8.0, 8.0]) {
      s
        ..metall(kreisPfad(Offset(x, 0), 1.7), const Color(0xFF5A6068), h: hoehe * 0.6)
        ..kreis(Offset(x, 0), 0.7, const Color(0xFF14100C));
    }
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 514), z = s.z, t = l.ruhig ? 0.0 : l.t, zeiger = (l.lampe - ecke) / m;
    double ruettelt(String k) => 0.08 * math.sin(l.t * 40) * (l.wackelt[k] ?? 0);
    final weg = spiel.sauber['schramme'] ?? const <int>{}, ab = spiel.wert('schramme') >= 1, sauber = spiel.wert('staub') >= 1, geoelt = spiel.wert('oel') >= 1;
    // Das falsche Wachs: viel zu gelb, wie Käse.
    if (!ab) {
      final p = Path(), glanz = Path();
      for (final (i, o) in _wachs.indexed) {
        final k = s.klecks(o, 1.5, 1.3, ecken: 8);
        if (weg.contains(i)) continue;
        p.addPath(k, Offset.zero);
        if (i % 3 == 0) glanz.addPath(ovalPfad(o + const Offset(-0.3, -0.7), 1.5, 0.45), Offset.zero);
      }
      s.koerper(p, const Color(0xFFE9B940), h: 0.3, glanz: 0.22, tief: 0.24, kante: 0);
      c.drawPath(glanz, Paint()..color = const Color(0x88FFF6CC));
    }
    // Danach ist überall Staub.
    if (!sauber) {
      final fort = spiel.sauber['staub'] ?? const <int>{};
      for (final (i, o) in _staub.indexed) {
        final k = z.zwischen(0.5, 1.1);
        if (fort.contains(i) || !ab && i >= weg.length * 1.3) continue;
        s
          ..hauch(o, 1.6 * k, const Color(0x77E9DCC0))
          ..kreis(o + Offset(0.3 * k, 0.2), 0.28 * k, const Color(0xCCF0D890));
      }
    }
    if (geoelt) {
      // Geöltes Holz ist dunkler und glänzt. Von der Schramme bleibt ein feiner Strich.
      final p = Path()..moveTo(_riss(0).dx, _riss(0).dy);
      for (var i = 1; i <= 24; i++) {
        p.lineTo(_riss(i / 24).dx, _riss(i / 24).dy);
      }
      c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = const Color(0xCC5C381D)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
      s
        ..linie(p, const Color(0xFF6A4326), 2.4)
        ..linie(p, const Color(0xCC3E220F), 0.3)
        ..linie(p.shift(const Offset(0, 0.36)), const Color(0x55FFDCA8), 0.16);
    }
    if (spiel.wert('ranke') >= 1) _beschlag(c, wo('ranke', spiel, l), 0);
    for (final i in const [1, 2]) {
      if (spiel.wert('nagel$i') >= 1) _nagel(s, wo('nagel$i', spiel, l), 1 - spiel.wert('loch$i'), steckt: true);
    }
    // Was noch auf dem Tuch liegt.
    if (!ab) _spachtel(c, l.hand == 'schramme' ? zeiger : teile['spachtel']!.ort, l.hand == 'schramme' ? 0.5 + 0.1 * math.sin(t * 20) : 0.15 + ruettelt('schramme'));
    if (ab) _spachtel(c, teile['spachtel']!.ort, 0.15);
    _pinsel(c, l.hand == 'staub' ? zeiger : teile['pinsel']!.ort, l.hand == 'staub' ? 0.5 + 0.2 * math.sin(t * 16) : -0.08 + ruettelt('staub'));
    if (spiel.wert('ranke') < 1 && l.hand != 'ranke') _beschlag(c, wo('ranke', spiel, l), 0.1 + ruettelt('ranke'));
    for (final i in const [1, 2]) {
      if (spiel.wert('nagel$i') < 1 && l.hand != 'nagel$i') _nagel(s, wo('nagel$i', spiel, l), 1);
    }
    final oel = geoelt && l.frei['oel'] == null ? teile['oel']!.ort : wo('oel', spiel, l), kipp = l.hand == 'oel' ? ((teile['oel']!.ort.dy - oel.dy).abs() / 30).clamp(0.0, 1.0) * 1.9 : 0.0;
    _flasche(c, oel, kipp + ruettelt('oel'), geoelt ? 0.55 : 0.8);
    switch (l.hand) {
      case 'ranke' when spiel.wert('ranke') < 1:
        _beschlag(c, wo('ranke', spiel, l), 0.04, hoehe: 2);
      case 'nagel1' || 'nagel2' when spiel.wert(l.hand!) < 1:
        _nagel(s, wo(l.hand!, spiel, l), 1, steckt: true);
    }
    // Der Vogel blinzelt, wenn alles gut ist.
    if (spiel.geschafft && !l.ruhig && (l.t % 2.6) < 0.16) s.strich(_vogel + const Offset(3.8, -6.3), _vogel + const Offset(5.4, -6.2), const Color(0xFF80542F), 1.3);
  }

  /// Ein geschmiedeter Nagel, von vorn mit Kopf, auf dem Tuch von der Seite.
  void _nagel(Stift s, Offset o, double raus, {bool steckt = false}) {
    if (!steckt) {
      s
        ..metall(vieleck([o + const Offset(-0.5, -2), o + const Offset(0.5, -2), o + const Offset(0.1, 3.4)]), const Color(0xFF6B7078), h: 0.4)
        ..metall(ovalPfad(o + const Offset(0, -2.2), 2.4, 1.3), const Color(0xFF5A6068), h: 0.4);
      return;
    }
    final k = o + Offset(-0.9 * raus, -1.8 * raus);
    if (raus > 0.05) s.strich(o, k, const Color(0xFF6B7078), 0.8);
    s
      ..metall(vieleck([for (var i = 0; i < 6; i++) k + Offset.fromDirection(i * math.pi / 3 + 0.2, 1.35)]), const Color(0xFF5A6068), h: 0.3 + 0.8 * raus)
      ..kreis(k - const Offset(0.3, 0.3), 0.34, const Color(0x99FFFFFF));
  }

  void _spachtel(Canvas c, Offset o, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final s = Stift(c, 515);
    s
      ..metall(vieleck(const [Offset(-2.1, -1), Offset(2.1, -1), Offset(1.1, 4.6), Offset(-1.1, 4.6)]), const Color(0xFFC9CDD0), h: 0.5)
      ..koerper(eckPfad(const Offset(0, 8.2), 2.4, 7.6, 1.1), const Color(0xFF9A3E2C), h: 0.7, glanz: 0.35)
      ..metall(kreisPfad(const Offset(0, 10.2), 0.4), const Color(0xFFD8B25E), h: 0);
    c.restore();
  }

  void _pinsel(Canvas c, Offset o, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final s = Stift(c, 516);
    s
      ..koerper(Path()..moveTo(-1.9, 1.4)..quadraticBezierTo(-2.4, -1.4, -1.8, -3.4)..lineTo(1.8, -3.2)..quadraticBezierTo(2.4, -1.4, 1.9, 1.4)..close(), const Color(0xFFE4D0A4), h: 0.4)
      ..metall(eckPfad(const Offset(0, 2.2), 4, 2, 0.3), const Color(0xFFB9BEC2), h: 0.4)
      ..koerper(Path()..moveTo(-1.6, 3.2)..quadraticBezierTo(-0.6, 6, -0.9, 11.4)..lineTo(0.9, 11.4)..quadraticBezierTo(0.6, 6, 1.6, 3.2)..close(), const Color(0xFF3F6E5A), h: 0.6, glanz: 0.35);
    for (var i = -2; i <= 2; i++) {
      s.strich(Offset(i * 0.7, 1), Offset(i * 0.75, -2.8), const Color(0x669A7C48), 0.16);
    }
    c.restore();
  }

  void _flasche(Canvas c, Offset o, double w, double voll) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final s = Stift(c, 517), p = Path()
      ..moveTo(-0.9, -5.4)
      ..lineTo(0.9, -5.4)
      ..lineTo(0.9, -3.4)
      ..quadraticBezierTo(3, -2.8, 3, -1)
      ..lineTo(3, 5)
      ..quadraticBezierTo(3, 6, 2, 6)
      ..lineTo(-2, 6)
      ..quadraticBezierTo(-3, 6, -3, 5)
      ..lineTo(-3, -1)
      ..quadraticBezierTo(-3, -2.8, -0.9, -3.4)
      ..close();
    s.schatten(p, h: 0.7);
    c
      ..save()
      ..clipPath(p)
      ..drawRect(Rect.fromLTRB(-3, 6 - 9 * voll, 3, 6), Paint()..color = const Color(0xDDE0A83A))
      ..restore();
    s
      ..glas(p, const Color(0xFFD8E6D0), h: 0, dichte: 0.22)
      ..koerper(eckPfad(const Offset(0, -6), 2.2, 1.8, 0.4), const Color(0xFFB98A52), h: 0.2)
      ..papier(eckPfad(const Offset(0, 2), 4.6, 3.4, 0.1), const Color(0xFFF3E9CE), h: 0.1, fasern: 6)
      ..schrift(const Rect.fromLTWH(-1.8, 0.9, 3.6, 2), 2, const Color(0xFF3A3430), breite: 0.14);
    c.restore();
    if (w > 1.4) s.koerper(Path()..addOval(Rect.fromCenter(center: o + const Offset(5.6, 3.4), width: 1, height: 1.5)), const Color(0xFFE0A83A), h: 0, glanz: 0.5);
  }
}
