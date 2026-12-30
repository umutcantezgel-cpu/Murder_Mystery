import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Ein beschlagener Rasierspiegel an einer Bretterwand, davor ein Bord mit einem Leimtopf, einem fuchsroten Bart, zwei Augenbrauen
/// und einer Melone. Frei wischen, Leim auf die Lippe, Bart daran, und am Schluss die Spitzen zwirbeln. Das Gesicht bleibt im
/// Halbdunkel. Über die Schulter schaut der Nachtwächter und leuchtet.
class Rasierspiegel extends Maschinenbild {
  Rasierspiegel(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  /// Mitte und Größe des Spiegels. Das Gesicht misst darin immer gleich viel.
  Offset get _m => hoch ? const Offset(25, 25) : const Offset(35, 28.5);
  double get _r => hoch ? 21.5 : 25;
  double get _k => _r / 25;
  Offset _im(double x, double y) => _m + Offset(x, y) * _k;

  /// Wo das Bord liegt und was darauf wartet.
  Offset get _leim => hoch ? const Offset(9, 60) : const Offset(72, 15);
  Offset get _bart => hoch ? const Offset(27, 61) : const Offset(90, 17);
  Offset get _hut => hoch ? const Offset(13, 75) : const Offset(77, 42);
  Offset _braue(int i) => hoch ? Offset(42, 56.0 + i * 5) : Offset(95.0, 33.0 + i * 6);

  late final Offset _lippe = _im(0, 6), _stirn = _im(0, -11.5);
  Offset _auge(int i) => _im(i == 0 ? -4.6 : 4.6, -3.9);

  @override
  late final teile = {
    'glas': Maschinenteil(_m, griff: 14, flecken: [
      for (var y = -20.0; y <= 20; y += 5)
        for (var x = -20.0; x <= 20; x += 5.4)
          if (Offset(x, y).distance < 21) _im(x, y),
    ]),
    'pinsel': Maschinenteil(_leim, weg: _lippe - _leim, griff: 7, naehe: 7),
    'bart': Maschinenteil(_bart, weg: _im(0, 8.6) - _bart, griff: 8, naehe: 8),
    'fest': Maschinenteil(_im(0, 9), griff: 9),
    for (final i in const [0, 1]) 'braue${i + 1}': Maschinenteil(_braue(i), weg: _auge(i) - _braue(i), griff: 5, naehe: 6),
    'hut': Maschinenteil(_hut, weg: _stirn - _hut, griff: 9, naehe: 8),
    'zwirbel': Maschinenteil(_im(8.6, 7.6), weg: Offset(1.2, -5.4) * _k, griff: 6),
    'laterne': Maschinenteil(_im(17.4, 2), griff: 4.5),
    'seife': Maschinenteil(hoch ? const Offset(41, 76) : const Offset(99, 50), griff: 5),
  };

  @override
  double get lappen => 5.6;

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil == 'laterne' || teil == 'seife') return true;
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    if (i < 0) return false;
    if (teil == 'fest' || teil == 'zwirbel') return i <= s.stand;
    return s.wert(teil) < 1;
  }

  @override
  String klang(String teil) => switch (teil) {
    'pinsel' => 'tau',
    'bart' || 'braue1' || 'braue2' => 'hand_teig',
    'hut' => 'hand_tuch',
    'laterne' => 'regung_glas',
    _ => 'hand_streichen',
  };

  @override
  String wischklang(String teil) => 'hand_streichen';

  @override
  String antwort(String teil) => 'stiftfall';

  static const _messing = Color(0xFFC79A4A), _haut = Color(0xFFB98A6C);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 941), z = s.z;
    // Bretter, von Hand gestrichen, und das Licht vom kleinen Ofen.
    var x = alles.left;
    while (x < alles.right) {
      final b = z.zwischen(7, 9.4);
      maleHolz(s, Path()..addRect(Rect.fromLTWH(x, alles.top, b - 0.25, alles.height)), Color.lerp(const Color(0xFF6B5440), const Color(0xFF7D6249), z.naechste())!, h: 0.2);
      x += b;
    }
    // Der Rahmen aus Messing. Was im Spiegel ist, kommt später.
    s
      ..schatten(kreisPfad(_m, _r + 2.4), h: 2, staerke: 0.9)
      ..metall(kreisPfad(_m, _r + 2.4), _messing, h: 1)
      ..metall(kreisPfad(_m, _r + 1.2), ton(_messing, -0.22), h: 0)
      ..kreis(_m, _r + 0.4, const Color(0xFF2A1E16));
    for (var i = 0; i < 20; i++) {
      s.metall(kreisPfad(_m + Offset.fromDirection(i * math.pi / 10, _r + 1.9), 0.42), ton(_messing, 0.12), h: 0.15);
    }
    // Das Bord.
    if (hoch) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left, 53, alles.right, alles.bottom)), const Color(0xFFA07A50), h: 1.6);
      c.drawRect(Rect.fromLTWH(alles.left, 53, alles.width, 0.35), Paint()..color = const Color(0x99FFE8C0));
    } else {
      final r = RRect.fromRectAndRadius(const Rect.fromLTRB(64.5, 7.5, 104.5, 57), const Radius.circular(2));
      maleHolz(s, Path()..addRRect(r), const Color(0xFFA07A50), h: 1.6);
      s.linie(Path()..addRRect(r.deflate(1.2)), const Color(0x55402410), 0.35);
    }
    // Ein Handtuch, weil Balduin ordentlich ist, und darauf der Topf mit dem Leim.
    final tuch = Rect.fromCenter(center: Offset.lerp(_leim, _bart, 0.55)! + const Offset(0, 1), width: hoch ? 43 : 35, height: 15);
    s.koerper(gedreht(eckPfad(Offset.zero, tuch.width, tuch.height, 0.8), -0.02, tuch.center), const Color(0xFFE6E0D2), h: 0.5, glanz: 0.12, tief: 0.12);
    for (final d in const [-1.0, 1.0]) {
      s.strich(tuch.center + Offset(d * tuch.width * 0.44, -6.6), tuch.center + Offset(d * tuch.width * 0.44, 6.8), const Color(0x99A83A40), 0.8);
    }
    s
      ..koerper(kreisPfad(_leim, 4.6), const Color(0xFF7B8FA0), h: 1.2, glanz: 0.3)
      ..koerper(kreisPfad(_leim, 3.6), const Color(0xFFE9D9A8), h: 0, glanz: 0.45, tief: -0.1);
    // Seife mit einem Abdruck von einem großen Daumen.
    final o = teile['seife']!.ort;
    s
      ..koerper(ovalPfad(o, 9, 6.4), const Color(0xFFEDE7DB), h: 0.6)
      ..koerper(gedreht(eckPfad(Offset.zero, 6.2, 4, 1.4), 0.12, o), const Color(0xFFC9D8B8), h: 0.7, glanz: 0.3)
      ..kreis(o + const Offset(0.4, 0), 1, const Color(0x33566B48));
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(Offset.lerp(_m, _leim, 0.4)!, alles.longestSide * 0.68, const [Color(0x22FFC67A), Color(0x22140C10), Color(0xC00C0810)], const [0, 0.5, 1]));
  }

  void _maleBraue(Stift s, Offset o, double k, bool links, {double hebt = 0}) {
    s.c
      ..save()
      ..translate(o.dx, o.dy - hebt)
      ..scale((links ? -k : k) * 1.12, k * 1.3);
    final p = Path()
      ..moveTo(-3.2, 0.9)
      ..quadraticBezierTo(-1.4, -2, 3.6, -0.6)
      ..lineTo(4.2, 0.5)
      ..quadraticBezierTo(0, -0.1, -2.6, 1.6)
      ..close();
    s.koerper(p, _fuchs, h: 0.35, glanz: 0.24, tief: 0.3);
    for (var i = 0; i < 9; i++) {
      final x = -2.8 + i * 0.8;
      s.strich(Offset(x, 1), Offset(x + 0.9, -1.4 + (i - 4).abs() * 0.12), i.isEven ? const Color(0x99F09A5C) : const Color(0x887A2A12), 0.24);
    }
    s.c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 942);
    double w(String t) => spiel.wert(t);
    final t = l.ruhig ? 0.0 : l.t, atmet = 0.25 * math.sin(t * 1.3), schief = w('bart') >= 1 && w('fest') < 1;
    c
      ..save()
      ..clipPath(kreisPfad(_m, _r))
      ..translate(_m.dx, _m.dy)
      ..scale(_k);
    _stube(c, s, spiel, l, t);
    // Mantel und Schal, dann der Kopf. Mehr als einen Umriss verrät das Licht nicht.
    s
      ..koerper(Path()..moveTo(-21, 27)..cubicTo(-20, 17, -12, 14.6, -5, 13.6)..lineTo(5, 13.6)..cubicTo(12, 14.6, 20, 17, 21, 27)..close(), const Color(0xFF4A4438), h: 0.8, glanz: 0.12, tief: 0.4)
      ..koerper(eckPfad(Offset(0, 12.6 + atmet * 0.3), 9, 8, 3), ton(_haut, -0.3), h: 0);
    final schal = Path()
      ..moveTo(-9.6, 13)
      ..quadraticBezierTo(0, 19.4, 9.6, 13)
      ..lineTo(10.6, 17.6)
      ..quadraticBezierTo(0, 24, -10.6, 17.6)
      ..close();
    s.koerper(schal, const Color(0xFF8A7444), h: 0.6);
    c
      ..save()
      ..clipPath(schal);
    for (var i = -6; i < 7; i++) {
      s
        ..strich(Offset(i * 2.2 - 2, 11), Offset(i * 2.2 + 2, 25), const Color(0x885A2E22), 0.6)
        ..strich(Offset(i * 2.2 + 2, 11), Offset(i * 2.2 - 2, 25), const Color(0x665A2E22), 0.6);
    }
    c
      ..restore()
      ..translate(0, atmet);
    s
      ..koerper(ovalPfad(const Offset(0, -5.6), 21.4, 22.4), const Color(0xFF33251E), h: 0.4, glanz: 0.12, tief: 0.4)
      ..koerper(ovalPfad(const Offset(-9.2, 0.6), 3, 4.6), ton(_haut, -0.22), h: 0)
      ..koerper(ovalPfad(const Offset(9.2, 0.6), 3, 4.6), ton(_haut, -0.1), h: 0);
    final kopf = Path()
      ..moveTo(-8.8, -6)
      ..cubicTo(-9.6, 3, -7.6, 9.6, 0, 12.4)
      ..cubicTo(7.6, 9.6, 9.6, 3, 8.8, -6)
      ..quadraticBezierTo(4, -10.4, -1.6, -9.4)
      ..quadraticBezierTo(-6, -9.2, -8.8, -6)
      ..close();
    s.koerper(kopf, _haut, h: 0.3, glanz: 0.14, tief: 0.3);
    // Die Laterne steht rechts, links bleibt es dunkel.
    c
      ..save()
      ..clipPath(kopf)
      ..drawRect(const Rect.fromLTRB(-12, -14, 12, 14), Paint()..shader = ui.Gradient.linear(const Offset(-9, 0), const Offset(9, 1), const [Color(0xC8201410), Color(0x55201410), Color(0x22FFC074)], const [0, 0.55, 1]))
      ..restore();
    final blinzelt = !l.ruhig && (t % 4.3) < 0.12, staunt = w('bart') >= 1 ? 0.5 : 0.0;
    for (final x in const [-4.0, 4.0]) {
      s.koerper(ovalPfad(Offset(x, -0.4), 3.4, blinzelt ? 0.4 : 2.1 + staunt), const Color(0xFFF1E6D6), h: 0, kante: 0);
      if (blinzelt) continue;
      final blick = l.hand == null ? 0.35 * math.sin(t * 0.7) : 0.6;
      s
        ..kreis(Offset(x + blick, -0.3), 0.98, const Color(0xFF3A2A20))
        ..kreis(Offset(x + blick + 0.32, -0.62), 0.3, const Color(0xEEFFFFFF));
    }
    for (final (i, x) in const [-4.4, 4.4].indexed) {
      if (w('braue${i + 1}') < 1) s.linie(Path()..moveTo(x - 2, -2.9)..quadraticBezierTo(x, -3.8 - staunt, x + 2, -2.9), const Color(0xFF33251E), 0.5);
    }
    s
      ..linie(Path()..moveTo(0.4, 0)..quadraticBezierTo(1.7, 2.6, 0.4, 3.3)..lineTo(-0.7, 3.2), const Color(0x99603824), 0.4)
      ..linie(Path()..moveTo(-2.4, 7)..quadraticBezierTo(0, spiel.geschafft ? 8.2 : 7.2, 2.4, 6.9), const Color(0xFF7A4636), 0.5);
    if (w('pinsel') >= 1 && w('bart') < 1) {
      s
        ..koerper(s.klecks(const Offset(0, 5), 3, 0.8, unruhe: 0.1), const Color(0xCCF2E6BC), h: 0, glanz: 0.5)
        ..hauch(Offset(1 + 0.4 * math.sin(t * 2), 4.7), 1.1, const Color(0x99FFFFFF));
    }
    c.restore();
    // Was schon im Gesicht sitzt, macht jede Bewegung mit.
    final hoehe = Offset(0, atmet * _k);
    if (w('bart') >= 1) {
      final o = _im(0, 7.4) + hoehe, wippt = schief ? 0.42 + 0.06 * math.sin(t * 2.4) - (spiel.gedrueckt && spiel.jetzt?.teil == 'fest' ? 0.4 : 0) : 0.02 * math.sin(t * 1.3);
      c
        ..save()
        ..clipPath(kreisPfad(_m, _r))
        ..translate(o.dx - (schief ? 1.4 : 0), o.dy + (schief ? 1.2 : 0));
      maleFalschenBart(s, _k * 0.95, hoch: w('zwirbel'), haengt: wippt);
      c.restore();
    }
    final hebt = spiel.geschafft && !l.ruhig ? math.max(0.0, math.sin(t * 2.2)) * 1.3 : 0.0;
    for (final i in const [0, 1]) {
      if (w('braue${i + 1}') >= 1) _maleBraue(s, _auge(i) + hoehe, _k * 0.95, i == 0, hebt: i == 1 ? hebt : 0);
    }
    if (w('hut') >= 1) {
      c
        ..save()
        ..clipPath(kreisPfad(_m, _r));
      maleMelone(s, _stirn + hoehe + Offset(0, 3.2 * _k), _k * 0.98);
      c.restore();
    }
    _beschlag(c, s, spiel);
    // Ein Glanz quer über das Glas.
    c
      ..save()
      ..clipPath(kreisPfad(_m, _r))
      ..drawPath(vieleck([_im(-20, -4), _im(-3, -26), _im(3, -26), _im(-22, 6)]), Paint()..color = const Color(0x12FFFFFF))
      ..restore();
    c.drawCircle(_m, _r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = const Color(0x99140C08));

    // Was noch auf dem Bord liegt oder gerade unterwegs ist.
    Offset zittert(String n) => Offset(0.5 * math.sin(l.t * 40) * (l.wackelt[n] ?? 0), 0);
    if (w('hut') < 1) maleMelone(s, wo('hut', spiel, l) + zittert('hut'), l.hand == 'hut' ? 0.95 : 0.82);
    for (final i in const [0, 1]) {
      final n = 'braue${i + 1}';
      if (w(n) < 1) _maleBraue(s, wo(n, spiel, l) + zittert(n), 0.95, i == 0);
    }
    if (w('bart') < 1) {
      final o = wo('bart', spiel, l) + zittert('bart');
      c
        ..save()
        ..translate(o.dx, o.dy - 2);
      maleFalschenBart(s, l.hand == 'bart' ? 0.95 : 0.84);
      c.restore();
    }
    _pinsel(c, s, w('pinsel') < 1 ? wo('pinsel', spiel, l) + zittert('pinsel') : _leim, l.hand == 'pinsel');
    if (spiel.geschafft && !l.ruhig) s.hauch(_m, _r, Color.fromRGBO(255, 214, 150, 0.14 * (0.5 + 0.5 * math.sin(l.t * 2.4)) * math.min(1, spiel.vorbei)));
  }

  /// Was hinter einem zu sehen ist: die Stube, eine Laterne und der, der sie hält. Je mehr Bart, desto weniger ist von ihm zu sehen.
  void _stube(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l, double t) {
    c.drawRect(const Rect.fromLTRB(-27, -27, 27, 27), Paint()..shader = ui.Gradient.radial(const Offset(16, 2), 40, const [Color(0xFFB0793E), Color(0xFF5B3C28), Color(0xFF1C1318)], const [0, 0.42, 1]));
    for (var x = -26.0; x < 27; x += 6.4) {
      s.strich(Offset(x, -27), Offset(x, 27), const Color(0x44140C08), 0.4);
    }
    final weg = (spiel.wert('bart') * 3 + spiel.wert('hut') * 5 + spiel.wert('zwirbel') * 2.4).toDouble(), o = Offset(15.6, -6 + weg + 0.3 * math.sin(t * 1.7));
    const grau = Color(0xFFB9B2A8), gesicht = Color(0xFFD9A583);
    s
      ..koerper(Path()..moveTo(o.dx - 8, 27)..cubicTo(o.dx - 8, o.dy + 9, o.dx - 4, o.dy + 7, o.dx, o.dy + 6.6)..cubicTo(o.dx + 6, o.dy + 7, o.dx + 9, o.dy + 10, o.dx + 10, 27)..close(), const Color(0xFF6A3E2A), h: 0.4, tief: 0.3)
      ..koerper(ovalPfad(o, 11.4, 12.6), gesicht, h: 0.4, glanz: 0.2, tief: 0.3)
      ..koerper(Path()..moveTo(o.dx - 6, o.dy - 2.4)..cubicTo(o.dx - 6, o.dy - 9, o.dx + 6, o.dy - 9, o.dx + 6, o.dy - 2.4)..quadraticBezierTo(o.dx, o.dy - 5, o.dx - 6, o.dy - 2.4)..close(), const Color(0xFF4A3A34), h: 0.3)
      ..koerper(Path()..moveTo(o.dx - 4.6, o.dy + 4)..quadraticBezierTo(o.dx - 2, o.dy + 0.8, o.dx, o.dy + 2)..quadraticBezierTo(o.dx + 2, o.dy + 0.8, o.dx + 4.6, o.dy + 4)..quadraticBezierTo(o.dx, o.dy + 4.6, o.dx - 4.6, o.dy + 4)..close(), grau, h: 0.3)
      ..kreis(Offset(o.dx, o.dy + 1.4), 1.2, const Color(0xFFE08E72));
    final gross = 0.62 + 0.3 * math.min(1, weg / 5);
    for (final x in const [-2.3, 2.3]) {
      s
        ..kreis(o + Offset(x, -1), gross * 1.5, const Color(0xFFF6EFE4))
        ..kreis(o + Offset(x - 0.3, -0.9), 0.62, const Color(0xFF2A1A12));
    }
    // Die Laterne zittert, sobald jemand Fremdes im Spiegel steht.
    final z = 0.12 + 0.3 * math.min(1, weg / 6) + 0.6 * (l.wackelt['laterne'] ?? 0), q = Offset(17.4 + z * math.sin(t * 13), 5 + z * math.cos(t * 11)), an = 1 + 0.07 * math.sin(t * 9);
    s
      ..hauch(q, 11 * an, const Color(0x88FFCB7C))
      ..koerper(eckPfad(q, 5, 6.6, 0.8), const Color(0xFF4A3A2C), h: 0.5)
      ..koerper(eckPfad(q, 3.6, 5, 0.5), const Color(0xFFFFE0A0), h: 0, glanz: 0.5, tief: -0.1)
      ..koerper(Path()..moveTo(q.dx, q.dy - 1.8 * an)..quadraticBezierTo(q.dx + 1.3, q.dy + 0.8, q.dx, q.dy + 1.6)..quadraticBezierTo(q.dx - 1.3, q.dy + 0.8, q.dx, q.dy - 1.8 * an)..close(), const Color(0xFFF09A3A), h: 0)
      ..linie(Path()..addArc(Rect.fromCenter(center: q - const Offset(0, 3.6), width: 4, height: 4), math.pi, math.pi), const Color(0xFF6A5238), 0.5);
  }

  /// Der Dampf vom Ofen auf dem Glas. Wo der Ärmel war, sieht man etwas.
  void _beschlag(Canvas c, Stift s, MaschinenSpiel spiel) {
    final weg = spiel.sauber['glas'] ?? const <int>{};
    if (spiel.wert('glas') >= 1) return;
    final flecken = teile['glas']!.flecken;
    c
      ..save()
      ..clipPath(kreisPfad(_m, _r))
      ..saveLayer(Rect.fromCircle(center: _m, radius: _r), Paint())
      ..drawCircle(_m, _r, Paint()..shader = ui.Gradient.radial(_im(6, 0), _r * 1.3, const [Color(0xF2D9C3A4), Color(0xF5B4A894)]));
    for (var i = 0; i < 60; i++) {
      final o = _im(s.z.zwischen(-24, 24), s.z.zwischen(-24, 24));
      s
        ..kreis(o, s.z.zwischen(0.16, 0.5), const Color(0x66FFFFFF))
        ..kreis(o + const Offset(0.1, 0.14), 0.16, const Color(0x445A4A38));
    }
    for (final (i, o) in flecken.indexed) {
      if (!weg.contains(i)) continue;
      c.drawCircle(o, 5 * _k, Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = ui.Gradient.radial(o, 5 * _k, const [Color(0xFFFFFFFF), Color(0xEEFFFFFF), Color(0x00FFFFFF)], const [0, 0.55, 1]));
    }
    c
      ..restore()
      ..restore();
  }

  void _pinsel(Canvas c, Stift s, Offset o, bool hand) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(hand ? 0.5 : 0.9);
    s
      ..koerper(vieleck(const [Offset(-0.7, -11), Offset(0.7, -11), Offset(0.95, -2.4), Offset(-0.95, -2.4)]), const Color(0xFF9A3C34), h: hand ? 1.4 : 0.6, glanz: 0.4)
      ..metall(eckPfad(const Offset(0, -2), 2.1, 1.8, 0.2), const Color(0xFFC9CDD0), h: 0.2)
      ..koerper(Path()..moveTo(-1.1, -1.2)..quadraticBezierTo(-1.4, 1.4, 0, 3)..quadraticBezierTo(1.4, 1.4, 1.1, -1.2)..close(), const Color(0xFFE6D29A), h: 0.2);
    c.restore();
  }
}

const _fuchs = Color(0xFFC2542A), _filz = Color(0xFF34303A);

/// Ein falscher Bart, fuchsrot, mit der Oberlippe bei null. [hoch] sagt, wie sehr die Spitzen gezwirbelt sind.
void maleFalschenBart(Stift s, double k, {double hoch = 0, double haengt = 0}) {
  s.c
    ..save()
    ..scale(k)
    ..rotate(haengt);
  // Ein Bart wie ein Besen: unten breit und zottig.
  final u = <Offset>[const Offset(-7.4, -4.2)];
  for (var i = 0; i <= 16; i++) {
    final x = -8.6 + 17.2 * i / 16, t = 1 - math.pow(x.abs() / 8.6, 2.4).toDouble();
    u.add(Offset(x, 1.5 + 8.6 * t + (i.isEven ? 1.1 : -0.7)));
  }
  u.add(const Offset(7.4, -4.2));
  final p = Path()..moveTo(u.first.dx, u.first.dy);
  for (final o in u.skip(1)) {
    p.lineTo(o.dx, o.dy);
  }
  p
    ..quadraticBezierTo(4.6, -1.6, 2.6, -0.4)
    ..quadraticBezierTo(0, 1, -2.6, -0.4)
    ..quadraticBezierTo(-4.6, -1.6, -7.4, -4.2)
    ..close();
  s.koerper(p, _fuchs, h: 0.6, glanz: 0.24, tief: 0.34);
  for (var i = 0; i < 34; i++) {
    final x = -7.6 + 15.2 * i / 33, t = 1 - math.pow(x.abs() / 8.6, 2.4).toDouble();
    s.linie(Path()..moveTo(x * 0.86, -1.2 + 0.05 * x * x * (x.abs() > 5 ? -1 : 0.4))..quadraticBezierTo(x * 0.95 + (i % 3 - 1) * 0.6, 3, x * 1.04, 1.2 + 7.6 * t), i % 3 == 0 ? const Color(0x99F09A5C) : const Color(0x887A2A12), 0.26);
  }
  // Der Schnurrbart darüber, links und rechts eine Spitze.
  for (final d in const [-1.0, 1.0]) {
    final h = hoch * 4.6;
    final b = Path()
      ..moveTo(0, -2.6)
      ..cubicTo(d * 3, -4.8, d * 6.4, -3.2, d * 8.2, -0.9 - h * 0.5)
      ..cubicTo(d * 9, -0.2 - h * 0.7, d * 10.2, -0.8 - h, d * 10.8, -1.4 - h * 1.25)
      ..cubicTo(d * 10.6, 0.6 - h * 0.8, d * 8.4, 1.8 - h * 0.2, d * 6, 0.9)
      ..cubicTo(d * 3.6, 0.6, d * 1.6, 0, 0, -0.9)
      ..close();
    s.koerper(b, ton(_fuchs, 0.08), h: 0.4, glanz: 0.3, tief: 0.26);
    for (var i = 0; i < 7; i++) {
      final t = i / 7;
      s.linie(Path()..moveTo(d * (0.6 + t * 4), -2.8 + t * 0.4)..quadraticBezierTo(d * (4 + t * 2), -2.4 + t, d * (7 + t * 2), -0.6 - h * (0.4 + t * 0.4)), i.isEven ? const Color(0x88F4A66A) : const Color(0x777A2A12), 0.24);
    }
  }
  s.c.restore();
}

/// Eine Melone, von vorn gesehen, mit der Krempe bei [o].
void maleMelone(Stift s, Offset o, double k) {
  s.c
    ..save()
    ..translate(o.dx, o.dy)
    ..scale(k);
  s
    ..koerper(
      Path()
        ..moveTo(-8.8, 1.4)
        ..cubicTo(-9.6, -7, -6.4, -11.6, 0, -11.6)
        ..cubicTo(6.4, -11.6, 9.6, -7, 8.8, 1.4)
        ..close(),
      _filz,
      h: 0.9,
      glanz: 0.3,
      tief: 0.35,
    )
    ..koerper(Path()..moveTo(-9, -1.8)..quadraticBezierTo(0, 0.4, 9, -1.8)..lineTo(8.8, 1.4)..quadraticBezierTo(0, 3.4, -8.8, 1.4)..close(), const Color(0xFF6E2630), h: 0)
    ..koerper(
      Path()
        ..moveTo(-13.4, 0.2)
        ..quadraticBezierTo(-12.6, 3.4, 0, 3.8)
        ..quadraticBezierTo(12.6, 3.4, 13.4, 0.2)
        ..quadraticBezierTo(8, 2, 0, 2)
        ..quadraticBezierTo(-8, 2, -13.4, 0.2)
        ..close(),
      ton(_filz, 0.06),
      h: 0.6,
      glanz: 0.3,
    );
  s.c.restore();
}
