import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../augen_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'stift.dart';

/// Ein Ort, den es zweimal gibt: in der Erinnerung und jetzt. Er weiß, wo jedes Ding steht, und malt sich mit und ohne.
abstract class Augenplan {
  Augenplan(this.frei, this.flaeche, this.dinge);

  factory Augenplan.fuer(String ort, Rect frei, Size flaeche, List<Augending> dinge, {int felder = 9}) => switch (ort) {
    'arbeitszimmer' => Arbeitszimmer(frei, flaeche, dinge),
    _ => Kramtablett(frei, flaeche, dinge, felder, silber: ort == 'silbertablett'),
  };

  final Rect frei;
  final Size flaeche;
  final List<Augending> dinge;

  bool get hoch => flaeche.height > flaeche.width * 0.9;

  /// Wo jedes Ding steht. Was in dieser Größe nicht zu sehen ist, fehlt hier.
  Map<String, Rect> get stellen;

  /// Was der Kreidering umfasst.
  Rect? ring(Augending d) => stellen[d.id];

  /// Der Knopf mit dem Auge, für alle, die nicht gedrückt halten können.
  Offset get auge;

  /// Hier fällt am Ende ein Tropfen, sonst nirgends.
  (Offset, double)? get tropfen => null;

  void male(Canvas c, {required bool damals});

  bool da(String id, bool damals) => dinge.any((d) => d.id == id && (d.wann == Augenwann.immer || (d.wann == Augenwann.damals) == damals));

  /// Das kleinste Ding unter dem Finger.
  Augending? bei(Offset p, {double rand = 1.6}) {
    Augending? n;
    var klein = double.infinity;
    for (final d in dinge) {
      final r = stellen[d.id];
      if (r == null) continue;
      final f = r.width * r.height, g = r.inflate(math.max(rand, (5.6 - math.min(r.width, r.height)) / 2));
      if (g.contains(p) && f < klein) {
        klein = f;
        n = d;
      }
    }
    return n;
  }

  static void _an(Canvas c, Offset o, double k, double w, VoidCallback male) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    male();
    c.restore();
  }
}

/// Lord Edmunds Arbeitszimmer vom Kamin aus: der Hirsch, die Zinnsoldaten, das Feuer, und davor (quer daneben) der Schreibtisch.
class Arbeitszimmer extends Augenplan {
  Arbeitszimmer(super.frei, super.flaeche, super.dinge) {
    final w = flaeche.width, h = flaeche.height;
    if (hoch) {
      _k = w / 50;
      _kamin = Offset(0, frei.top + 1.5);
      _m = w / 54;
      _tisch = Offset(0, h - 16 - 35 * _m);
    } else {
      final o = frei.top + 0.6;
      _k = math.min((h - o) / 56, w * 0.46 / 50);
      _kamin = Offset(w * 0.015, o);
      _m = math.min(w * 0.5 / 54, (h - o) / 44);
      _tisch = Offset(w * 0.945 - 54 * _m, h - 31.5 * _m);
    }
  }

  /// Kamin und Schreibtisch haben je eigene Maße: 50 mal 62 und 54 mal 40 Einheiten.
  late final double _k, _m;
  late final Offset _kamin, _tisch;

  Rect _amKamin(double x0, double y0, double x1, double y1) => Rect.fromLTRB(x0, y0, x1, y1).scaled(_k).shift(_kamin);
  Rect _amTisch(double x0, double y0, double x1, double y1) => Rect.fromLTRB(x0, y0, x1, y1).scaled(_m).shift(_tisch);

  static const _soldat = Offset(31, 30.2), _soldatK = 0.5;

  /// Hochkant steht der Schreibtisch davor, dann brennt es ein wenig weiter oben.
  double get _glut => hoch ? 50 : 53;

  @override
  late final stellen = {
    'hirsch': _amKamin(14, 0, 36, 20),
    'soldaten': _amKamin(4, 21, 46, 28.4),
    'soldat': _amKamin(28.6, 22.8, 33.4, 31),
    'oeffner': _amKamin(8.4, 28.8, 19.6, 31.2),
    'kerzen': _amKamin(0, 14, 4.6, 30),
    'feuer': _amKamin(11, 41, 39, hoch ? 54 : 60),
    'lampe': _amTisch(3.4, -11, 13.6, 8.6),
    'tinte': _amTisch(36, 3.4, 42.4, 9.4),
    'kassette': _amTisch(43, 6, 53, 14.4),
    'brief': _amTisch(18.4, 8.4, 31.6, 20),
    'buch': _amTisch(2, 13.4, 13, 24),
    'siegellack': _amTisch(39, 18, 48, 24),
    if (!hoch) 'fenster': _fenster,
  };

  Rect get _fenster {
    final r = _tisch.dx + 17 * _m, b = _tisch.dy + 1.4 * _m;
    return Rect.fromLTRB(r, frei.top - 2, r + 19 * _m, b);
  }

  @override
  Offset get auge => hoch ? _kamin + const Offset(45, 4.6) * _k : Offset(_kamin.dx + 50 * _k + (_tisch.dx - _kamin.dx - 50 * _k) / 2 + 1, frei.top + 5);

  @override
  (Offset, double)? get tropfen => (_tisch + const Offset(23.4, 28.6) * _m, 6 * _m);

  @override
  void male(Canvas c, {required bool damals}) {
    final s = Stift(c, 1903), raum = Offset.zero & flaeche;
    _wand(s, raum);
    if (!hoch) _malFenster(s, _fenster, damals);
    c
      ..save()
      ..translate(_kamin.dx, _kamin.dy)
      ..scale(_k);
    _malKamin(Stift(c, 77), damals);
    c.restore();
    // Fußboden vor dem Kamin, quer.
    if (!hoch) {
      final y = _kamin.dy + 60 * _k;
      if (y < flaeche.height) maleHolz(s, Path()..addRect(Rect.fromLTRB(-1, y, flaeche.width + 1, flaeche.height + 1)), const Color(0xFF4A3020), h: 0.4);
    }
    c
      ..save()
      ..translate(_tisch.dx, _tisch.dy)
      ..scale(_m);
    _malTisch(Stift(c, 78), damals);
    c.restore();
    _licht(c, raum, damals);
  }

  /// Dunkelgrüne Tapete mit einem Muster, das jemand 1880 modern fand, darunter Holz.
  void _wand(Stift s, Rect raum) {
    final c = s.c;
    c.drawRect(raum, Paint()..color = const Color(0xFF3E5546));
    for (var y = 0.0, z = 0; y < raum.height + 8; y += 7.2, z++) {
      for (var x = z.isEven ? 0.0 : 4.6; x < raum.width + 8; x += 9.2) {
        final o = Offset(x, y);
        final p = Path()
          ..moveTo(o.dx, o.dy - 3)
          ..cubicTo(o.dx + 2.2, o.dy - 1.6, o.dx + 1.4, o.dy + 0.4, o.dx, o.dy + 2.6)
          ..cubicTo(o.dx - 1.4, o.dy + 0.4, o.dx - 2.2, o.dy - 1.6, o.dx, o.dy - 3);
        s
          ..linie(p, const Color(0x2EC9D6A8), 0.3)
          ..kreis(o + const Offset(0, -0.6), 0.5, const Color(0x2EC9D6A8))
          ..linie(Path()..moveTo(o.dx - 2.4, o.dy + 1.8)..quadraticBezierTo(o.dx, o.dy + 4, o.dx + 2.4, o.dy + 1.8), const Color(0x20C9D6A8), 0.24);
      }
    }
  }

  void _malFenster(Stift s, Rect r, bool damals) {
    final c = s.c;
    s
      ..koerper(Path()..addRect(r.inflate(1.2)), const Color(0xFF4A3526), h: 0.8)
      ..koerper(Path()..addRect(r), const Color(0xFF1B2431), h: 0);
    c
      ..save()
      ..clipRect(r)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, damals ? const [Color(0xFF5A5878), Color(0xFFB88A72)] : const [Color(0xFF0E1420), Color(0xFF243048)]));
    // Der Park, und davor der Regen.
    for (var i = 0; i < 6; i++) {
      final x = r.left + r.width * (0.06 + i * 0.19), h = r.height * s.z.zwischen(0.28, 0.5);
      c.drawOval(Rect.fromLTWH(x - 3, r.bottom - h, 6.4, h * 1.5), Paint()..color = damals ? const Color(0xFF3A3A44) : const Color(0xFF0A0E16));
    }
    for (var i = 0; i < 60; i++) {
      final o = Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom)), l = s.z.zwischen(0.6, 2.2);
      c.drawLine(o, o + Offset(-l * 0.16, l), Paint()
        ..strokeWidth = 0.1
        ..color = const Color(0x66C8D4E8));
    }
    c.restore();
    s
      ..strich(r.topCenter, r.bottomCenter, const Color(0xFF4A3526), 0.7)
      ..strich(Offset(r.left, r.top + r.height * 0.42), Offset(r.right, r.top + r.height * 0.42), const Color(0xFF4A3526), 0.6);
    // Schwere Vorhänge.
    for (final v in const [-1.0, 1.0]) {
      final x = v < 0 ? r.left - 1.4 : r.right + 1.4, b = 4.6;
      final p = Path()
        ..moveTo(x - v * 1.6, r.top - 2)
        ..lineTo(x - v * (b + 1), r.top - 2)
        ..cubicTo(x - v * b, r.center.dy - 3, x - v * 2, r.center.dy + 2, x - v * 2.6, r.bottom + 1.6)
        ..lineTo(x + v * 1.8, r.bottom + 1.6)
        ..lineTo(x + v * 1.8, r.top - 2)
        ..close();
      s.koerper(p, const Color(0xFF7A4A32), h: 0.6);
      c
        ..save()
        ..clipPath(p);
      for (var i = 0; i < 5; i++) {
        final u = x + v * 1.4 - v * i * 1.3;
        s.linie(Path()..moveTo(u, r.top - 2)..quadraticBezierTo(u + v * 0.6, r.center.dy, u + v * 0.4, r.bottom + 2), const Color(0x44200C04), 0.5);
      }
      c.restore();
      s.koerper(eckPfad(Offset(x - v * 0.6, r.center.dy + 2.2), 4.4, 0.9, 0.4), const Color(0xFFC79A3F), h: 0.2);
    }
    s.koerper(eckPfad(Offset(r.center.dx, r.top - 2.2), r.width + 9, 1, 0.5), const Color(0xFFB08A3E), h: 0.5);
  }

  void _malKamin(Stift s, bool damals) {
    final c = s.c;
    const stein = Color(0xFFB4A996);
    // Der Kaminvorsprung, ein wenig heller als die Wand.
    c.drawRect(const Rect.fromLTRB(-1, 28, 51, 80), Paint()..color = const Color(0xFF55483C));
    _hirsch(s);

    // Öffnung mit Ziegeln und Feuer.
    final loch = Path()..addRRect(RRect.fromLTRBAndCorners(10, 39.4, 40, 80, topLeft: const Radius.circular(7), topRight: const Radius.circular(7)));
    c
      ..save()
      ..clipPath(loch)
      ..drawPath(loch, Paint()..color = const Color(0xFF1C1410));
    for (var y = 39.0, z = 0; y < 62; y += 2.4, z++) {
      for (var x = z.isEven ? 8.0 : 10.4; x < 42; x += 4.8) {
        s.koerper(eckPfad(Offset(x + 2.3, y + 1.1), 4.4, 2, 0.2), misch(const Color(0xFF5A3A2C), const Color(0xFF32241E), s.z.naechste()), h: 0.1, glanz: 0.05);
      }
    }
    c.drawRect(const Rect.fromLTRB(9, 38, 41, 62), Paint()..shader = ui.Gradient.linear(const Offset(0, 39), const Offset(0, 60), const [Color(0xDD0A0705), Color(0x550A0705)]));
    // Rost, Scheite, Feuer.
    for (final (x, w) in const [(18.0, 0.12), (31.0, -0.1), (25.0, 0.03)]) {
      Augenplan._an(c, Offset(x, _glut + (damals ? -0.4 : 1)), damals ? 0.86 : 0.7, w, () {
        s
          ..koerper(eckPfad(Offset.zero, 17, 3.6, 1.6), damals ? const Color(0xFF4A2F20) : const Color(0xFF26201E), h: 0.5)
          ..koerper(ovalPfad(const Offset(8, 0), 1.6, 3.4), damals ? const Color(0xFF9A6E48) : const Color(0xFF38302C), h: 0);
      });
    }
    if (damals) {
      for (var i = 0; i < 9; i++) {
        final x = 25 + (i - 4) * 2.8, m = 1 - (i - 4).abs() / 6, h = (5 + 7.4 * m) * (i.isEven ? 1 : 0.72);
        _zunge(c, Offset(x, _glut), 1.5 + 0.7 * m, h, s.z.zwischen(-1, 1));
      }
      s.hauch(Offset(25, _glut - 4), 17, const Color(0x55FF9A3C));
    } else {
      // Glut, und darüber schwarze Flocken: Hier ist Papier verbrannt.
      for (var i = 0; i < 26; i++) {
        final o = Offset(s.z.zwischen(15, 35), _glut + s.z.zwischen(0.4, 3));
        s
          ..kreis(o, s.z.zwischen(0.3, 0.8), const Color(0xFF3A2C26))
          ..hauch(o, s.z.zwischen(0.6, 1.5), i % 3 == 0 ? const Color(0xCCFF8A3A) : const Color(0x55E06A2A));
      }
      for (final (x, y, w, g) in const [(18.0, -0.6, 0.3, 1.0), (24.0, -1.4, -0.2, 1.2), (30.0, -0.4, 0.5, 0.9), (34.0, 1.6, -0.4, 0.8), (21.0, 2.0, 0.1, 0.8)]) {
        Augenplan._an(c, Offset(x, _glut + y), g, w, () {
          s
            ..koerper(vieleck(const [Offset(-2.4, -0.8), Offset(-0.6, -1.5), Offset(1.8, -1.1), Offset(2.6, 0.2), Offset(1, 1.2), Offset(-1.6, 1)]), const Color(0xFF17151A), h: 0.2, glanz: 0.12)
            ..strich(const Offset(-1.4, -0.2), const Offset(1.4, -0.4), const Color(0x667A7884), 0.14)
            ..strich(const Offset(-1.2, 0.4), const Offset(0.8, 0.3), const Color(0x667A7884), 0.14);
        });
      }
    }
    // Der eiserne Rost davor.
    for (var i = 0; i < 9; i++) {
      s.strich(Offset(13 + i * 3, _glut + 1.4), Offset(13 + i * 3, _glut + 5), const Color(0xFF17181C), 0.5);
    }
    s
      ..strich(Offset(11.6, _glut + 1.6), Offset(38.4, _glut + 1.6), const Color(0xFF24262C), 0.8)
      ..strich(Offset(11.6, _glut + 4.8), Offset(38.4, _glut + 4.8), const Color(0xFF24262C), 0.8);
    c.restore();

    // Pfosten, Fries und Sims aus Stein.
    for (final x in const [2.4, 40.0]) {
      s.koerper(Path()..addRect(Rect.fromLTRB(x, 38, x + 7.6, 80)), stein, h: 0.7);
      for (final d in const [1.9, 3.8, 5.7]) {
        s
          ..strich(Offset(x + d, 41), Offset(x + d, 80), const Color(0x55302418), 0.5)
          ..strich(Offset(x + d + 0.4, 41), Offset(x + d + 0.4, 80), const Color(0x55FFF4E0), 0.2);
      }
    }
    s
      ..linie(loch, const Color(0xFF8A806E), 1.1)
      ..koerper(Path()..addRect(const Rect.fromLTRB(1.4, 34, 48.6, 39.2)), ton(stein, -0.06), h: 0.6);
    // Das Wappen: ein Rabe, der sich den Rücken kratzt. Oder etwas Edleres.
    s.koerper(Path()
      ..moveTo(22, 34.4)
      ..lineTo(28, 34.4)
      ..lineTo(28, 37)
      ..quadraticBezierTo(27.4, 39.6, 25, 40.6)
      ..quadraticBezierTo(22.6, 39.6, 22, 37)
      ..close(), ton(stein, 0.1), h: 0.4);
    s
      ..koerper(ovalPfad(const Offset(24.8, 37.4), 2.6, 1.7), const Color(0xFF3A3530), h: 0.1)
      ..kreis(const Offset(26, 36.2), 0.6, const Color(0xFF3A3530))
      ..linie(vieleck(const [Offset(26.5, 36), Offset(27.3, 36.3), Offset(26.5, 36.5)]), const Color(0xFF3A3530), 0.24)
      ..strich(const Offset(24, 38), const Offset(22.8, 38.8), const Color(0xFF3A3530), 0.5);
    for (final x in const [6.0, 13.0, 37.0, 44.0]) {
      s
        ..koerper(kreisPfad(Offset(x, 36.6), 1.5), ton(stein, 0.06), h: 0.2)
        ..kreis(Offset(x, 36.6), 0.5, const Color(0x66302418));
    }
    // Die Platte: oben sieht man auf den Staub, vorn auf die Kante.
    final platte = vieleck(const [Offset(1, 25.6), Offset(49, 25.6), Offset(51, 31.6), Offset(-1, 31.6)]);
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(-1.2, 31.4, 51.2, 34.4)), stein, h: 1.1, glanz: 0.24)
      ..koerper(platte, ton(stein, 0.14), h: 0, glanz: 0.1)
      ..koernung(platte, 700, const Color(0x66FFFAF0), const Color(0x33584C3C), r: 0.12);
    // Wo etwas lag, liegt kein Staub.
    void sauber(Path p) {
      c.drawPath(p, Paint()
        ..color = const Color(0xCC8B7C66)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.09));
      s.linie(p, const Color(0x66FFFAF0), 0.12);
    }

    sauber(eckPfad(const Offset(14, 30), 10.4, 0.9, 0.4));
    sauber(ovalPfad(_soldat + const Offset(0.1, 0.3), 3.1, 1));

    // Zweiundzwanzig in zwei Reihen.
    void soldat(Offset o, double k, int samen) => Augenplan._an(c, o - Offset(0, 7.1 * k), k, 0, () => maleFundstueck(c, 'zinnsoldat', samen));
    for (var i = 0; i < 11; i++) {
      soldat(Offset(7 + i * 3.72, 26.6), 0.4, 300 + i);
    }
    for (var i = 0; i < 11; i++) {
      soldat(Offset(5.4 + i * 3.72, 28.3), 0.43, 320 + i);
    }
    if (da('soldat', damals)) soldat(_soldat, _soldatK, 345);
    if (da('oeffner', damals)) Augenplan._an(c, const Offset(14, 29.9), 0.56, 0.02, () => brieftoeffner(s));

    // Kerzen an beiden Enden.
    for (final x in const [2.3, 47.7]) {
      final o = Offset(x, 29.6), h = damals ? 11.0 : 5.4;
      s
        ..metall(ovalPfad(o + const Offset(0, 0.4), 4.4, 1.5), const Color(0xFFC79A3F), h: 0.4)
        ..metall(eckPfad(o + const Offset(0, -1.4), 0.9, 3, 0.3), const Color(0xFFC79A3F), h: 0.2)
        ..metall(ovalPfad(o + const Offset(0, -3), 2.8, 1), const Color(0xFFC79A3F), h: 0.2)
        ..koerper(eckPfad(o + Offset(0, -3 - h / 2), 1.7, h, 0.4), const Color(0xFFF2E6C8), h: 0.3)
        ..strang(Path()..moveTo(x + 0.7, o.dy - 2.6 - h)..lineTo(x + 0.8, o.dy - 1.4 - h * 0.6), const Color(0xFFF2E6C8), 0.5, h: 0.1)
        ..strich(o + Offset(0, -3 - h), o + Offset(0.1, -4 - h), const Color(0xFF2A2420), 0.24);
      if (damals) {
        s.hauch(o + Offset(0, -5 - h), 6, const Color(0x66FFC46A));
        _zunge(c, o + Offset(0, -3.6 - h), 0.62, 2.9, 0.1);
      }
    }
  }

  /// Blank und schwer, mit dem Raben am Griff.
  static void brieftoeffner(Stift s) {
    const silber = Color(0xFFC9CED4);
    final klinge = Path()
      ..moveTo(-2.6, -0.8)
      ..lineTo(7.4, -0.7)
      ..quadraticBezierTo(9.4, -0.4, 10, 0.2)
      ..quadraticBezierTo(9, 0.7, 7.4, 0.8)
      ..lineTo(-2.6, 0.9)
      ..close();
    s
      ..metall(klinge, silber, h: 0.5)
      ..strich(const Offset(-2, 0.05), const Offset(9.2, 0.15), const Color(0xAAFFFFFF), 0.2)
      ..metall(eckPfad(const Offset(-6, 0), 7.4, 2, 0.9), const Color(0xFF9AA2AA), h: 0.6)
      ..metall(eckPfad(const Offset(-2.4, 0), 0.9, 3, 0.4), silber, h: 0.4)
      ..metall(ovalPfad(const Offset(-9.2, 0), 2.6, 2.8), silber, h: 0.5)
      ..kreis(const Offset(-9.2, 0.1), 0.7, const Color(0xFF3A3E46));
  }

  static void _zunge(Canvas c, Offset o, double b, double h, double neig) {
    Path p(double k) => Path()
      ..moveTo(o.dx - b * k, o.dy - h * 0.14 * (1 - k))
      ..cubicTo(o.dx - b * 1.2 * k, o.dy - h * 0.42 * k, o.dx - b * 0.2 + neig * 0.4, o.dy - h * 0.6 * k, o.dx + neig, o.dy - h * k)
      ..cubicTo(o.dx + b * 0.4 + neig * 0.4, o.dy - h * 0.6 * k, o.dx + b * 1.25 * k, o.dy - h * 0.4 * k, o.dx + b * k, o.dy - h * 0.14 * (1 - k))
      ..quadraticBezierTo(o.dx, o.dy + b * 0.7 * k, o.dx - b * k, o.dy - h * 0.14 * (1 - k))
      ..close();
    c
      ..drawPath(p(1), Paint()..color = const Color(0xC8FF7A22))
      ..drawPath(p(0.7), Paint()..color = const Color(0xDDFFB43A))
      ..drawPath(p(0.4), Paint()..color = const Color(0xEEFFF2C0));
  }

  /// Er sieht ein wenig beleidigt aus.
  static void _hirsch(Stift s) {
    final c = s.c;
    const fell = Color(0xFF8A6240), hell = Color(0xFFC8A67C), horn = Color(0xFFD8C6A0), dunkel = Color(0xFF2A1C14);
    maleHolz(s, Path()
      ..moveTo(18.6, 8)
      ..quadraticBezierTo(25, 5.4, 31.4, 8)
      ..lineTo(31.4, 15.6)
      ..quadraticBezierTo(30, 20, 25, 21.6)
      ..quadraticBezierTo(20, 20, 18.6, 15.6)
      ..close(), const Color(0xFF5E3C26), h: 0.8);
    for (final v in const [-1.0, 1.0]) {
      Offset o(double x, double y) => Offset(25 + v * x, y);
      void ast(List<Offset> p, double b) => s.strang(Path()
        ..moveTo(p[0].dx, p[0].dy)
        ..quadraticBezierTo(p[1].dx, p[1].dy, p[2].dx, p[2].dy), horn, b, h: 0.5);
      ast([o(1.4, 8.4), o(6.4, 8.8), o(8, 4.4)], 1.15);
      ast([o(8, 4.4), o(9, 0.8), o(5.6, -1.8)], 0.95);
      ast([o(3, 8.2), o(3.2, 5.6), o(2.2, 3.6)], 0.7);
      ast([o(7.4, 6.2), o(10.4, 5.4), o(11.2, 2.4)], 0.7);
      ast([o(8.4, 2.2), o(10.4, 1), o(10.4, -1.2)], 0.62);
      // Die Ohren hängen. Das sagt schon alles.
      s
        ..koerper(Path()
          ..moveTo(o(2.2, 9.4).dx, 9.4)
          ..quadraticBezierTo(o(5.4, 8.8).dx, 8.8, o(6.8, 12).dx, 12)
          ..quadraticBezierTo(o(4, 12.4).dx, 12.4, o(2.4, 11).dx, 11)
          ..close(), fell, h: 0.3)
        ..koerper(Path()
          ..moveTo(o(3, 9.9).dx, 9.9)
          ..quadraticBezierTo(o(5, 9.7).dx, 9.7, o(5.9, 11.5).dx, 11.5)
          ..quadraticBezierTo(o(4.2, 11.6).dx, 11.6, o(3, 10.7).dx, 10.7)
          ..close(), const Color(0xFFD8B8A0), h: 0);
    }
    s
      ..koerper(vieleck(const [Offset(21.8, 11), Offset(28.2, 11), Offset(29.4, 19), Offset(25, 20.8), Offset(20.6, 19)]), ton(fell, -0.24), h: 0.5)
      ..koerper(Path()
        ..moveTo(21.8, 9)
        ..quadraticBezierTo(25, 6.8, 28.2, 9)
        ..cubicTo(28.8, 12, 27.2, 14, 26.9, 16.6)
        ..quadraticBezierTo(25, 19, 23.1, 16.6)
        ..cubicTo(22.8, 14, 21.2, 12, 21.8, 9)
        ..close(), fell, h: 0.6)
      ..koerper(ovalPfad(const Offset(25, 16.2), 3.6, 3.2), hell, h: 0, kante: 0)
      ..koerper(ovalPfad(const Offset(25, 15.4), 2.2, 1.3), dunkel, h: 0.1, glanz: 0.4)
      ..linie(Path()..moveTo(23.8, 17.5)..quadraticBezierTo(25, 16.7, 26.2, 17.5), dunkel, 0.22);
    c.drawPath(Path()..moveTo(25, 8.4)..lineTo(24.4, 13.6)..lineTo(25.6, 13.6)..close(), Paint()..color = const Color(0x55E8CDA8));
    for (final v in const [-1.0, 1.0]) {
      final m = Offset(25 + v * 2, 11.4);
      s
        ..koerper(ovalPfad(m, 1.5, 1.2), dunkel, h: 0, glanz: 0.1)
        // Er schaut weg, und die Lider sind halb unten.
        ..kreis(m + const Offset(-0.3, 0.16), 0.17, const Color(0xEEFFFFFF))
        ..koerper(Path()
          ..moveTo(m.dx - 0.95, m.dy - 0.04)
          ..quadraticBezierTo(m.dx, m.dy - 1.1, m.dx + 0.95, m.dy - 0.04)
          ..close(), ton(fell, -0.18), h: 0, kante: 0.1)
        ..strich(m + Offset(v * 1.2, -1.2), m + Offset(-v * 0.9, -0.8), dunkel, 0.3);
    }
    s
      ..koerper(eckPfad(const Offset(25, 20.4), 5.6, 1.5, 0.3), const Color(0xFFC79A3F), h: 0.2)
      ..strich(const Offset(23.2, 20.4), const Offset(26.8, 20.4), const Color(0xFF6A4E1E), 0.24);
  }

  void _malTisch(Stift s, bool damals) {
    final c = s.c;
    const holz = Color(0xFF6B4128);
    // Vorderseite mit zwei Schubladen, dann die Platte.
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-1, 26, 55, 60)), ton(holz, -0.24), h: 0.8);
    for (final x in const [12.6, 41.4]) {
      s
        ..koerper(eckPfad(Offset(x, 34), 21, 7, 0.5), ton(holz, -0.1), h: 0.2)
        ..metall(eckPfad(Offset(x, 34), 4.4, 1.2, 0.6), const Color(0xFFC79A3F), h: 0.4);
    }
    final platte = vieleck(const [Offset(3.4, 1.6), Offset(50.6, 1.6), Offset(55, 25.6), Offset(-1, 25.6)]);
    maleHolz(s, platte, holz, h: 0.8);
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(-1.4, 25.4, 55.4, 28)), ton(holz, 0.06), h: 0.7, glanz: 0.24)
      ..koerper(vieleck(const [Offset(7, 3.4), Offset(47, 3.4), Offset(50, 23.6), Offset(4, 23.6)]), const Color(0xFF2F5244), h: 0)
      ..linie(vieleck(const [Offset(7.8, 4.1), Offset(46.2, 4.1), Offset(49, 22.9), Offset(5, 22.9)]), const Color(0xAAC9A14A), 0.18);

    // Die Schreibunterlage.
    final unterlage = vieleck(const [Offset(15.6, 7), Offset(34.4, 7), Offset(36.4, 21.8), Offset(13.6, 21.8)]);
    s.koerper(unterlage, const Color(0xFF9C5A3A), h: 0.4);
    s.koernung(unterlage, 300, const Color(0x22FFE0B0), const Color(0x44200C04));

    if (!damals) {
      // Das Rechteck, auf dem der Brief lag, ist sauber geblieben. Die Tinte ist außen herum gelaufen.
      final platz = vieleck(const [Offset(19.8, 9.3), Offset(30.4, 9.3), Offset(31.2, 19.8), Offset(18.8, 19.8)]);
      s
        ..koerper(platz, const Color(0xFFB4704C), h: 0, kante: 0.12)
        ..koerper(Path()
          ..moveTo(38.4, 7)
          ..cubicTo(35, 5.6, 33, 8.4, 32.4, 11)
          ..cubicTo(31.4, 14, 33, 17, 32.2, 19.6)
          ..cubicTo(31.6, 21.4, 27, 20.4, 25.4, 21.4)
          ..cubicTo(24.2, 22.4, 24.4, 24.6, 24.2, 26)
          ..lineTo(24, 28.2)
          ..quadraticBezierTo(23.4, 29, 22.9, 28.2)
          ..lineTo(22.6, 25.6)
          ..cubicTo(22.4, 22.6, 23.4, 20.4, 26, 20.2)
          ..cubicTo(29, 20, 30.6, 20, 30.9, 18)
          ..cubicTo(31.2, 15, 29.8, 13, 31.2, 9.8)
          ..cubicTo(32.6, 6.4, 35.4, 3.6, 38.6, 5)
          ..close(), const Color(0xFF1C2A55), h: 0.1, glanz: 0.5, kante: 0.12)
        ..strich(const Offset(33.4, 8.6), const Offset(32, 11.8), const Color(0x99B8C8F4), 0.3)
        ..strich(const Offset(31.7, 14), const Offset(31.8, 17.6), const Color(0x77B8C8F4), 0.24);
    }
    if (da('brief', damals)) {
      Augenplan._an(c, const Offset(25, 14.6), 1, 0.05, () {
        s.koerper(vieleck(const [Offset(-5.2, -5.4), Offset(5, -5.4), Offset(5.8, 5.2), Offset(-6, 5.2)]), const Color(0xFFF2E8CE), h: 0.3);
        for (var i = 0; i < 7; i++) {
          s.linie(Path()
            ..moveTo(-4.4, -4.2 + i * 1.3)
            ..cubicTo(-2, -4.5 + i * 1.3, 0, -3.9 + i * 1.3, 4.4 - (i * 7 % 3) * 0.6, -4.2 + i * 1.3), const Color(0xCC2A3870), 0.24);
        }
      });
      // Das Löschblatt liegt schräg darüber: Du solltest es nicht sehen.
      Augenplan._an(c, const Offset(26.4, 15.8), 1, -0.16, () {
        s
          ..koerper(vieleck(const [Offset(-4.6, -4.2), Offset(5, -4.2), Offset(5.8, 4.4), Offset(-5.2, 4.4)]), const Color(0xFFE79FA8), h: 0.4)
          ..koernung(eckPfad(const Offset(0, 0), 10, 8), 120, const Color(0x55FFFFFF), const Color(0x33803040));
        for (final (x, y, r) in const [(-2.0, -1.0, 0.7), (1.6, 1.2, 0.5), (2.6, -2.0, 0.36), (-0.6, 2.4, 0.4)]) {
          s.kreis(Offset(x, y), r, const Color(0x552A3870));
        }
      });
    }

    // Die Lampe.
    if (da('lampe', damals)) {
      s
        ..metall(ovalPfad(const Offset(8.6, 7), 7.4, 2.8), const Color(0xFFB98A36), h: 0.6)
        ..metall(eckPfad(const Offset(8.6, 3), 1.3, 7, 0.5), const Color(0xFFB98A36), h: 0.3)
        ..metall(ovalPfad(const Offset(8.6, 1.4), 5, 3.2), const Color(0xFFC79A3F), h: 0.4)
        ..glas(eckPfad(const Offset(8.6, -5), 2.6, 11, 1.1), const Color(0xFFE8EEF0), h: 0.2, dichte: damals ? 0.5 : 0.24);
      if (damals) _zunge(c, const Offset(8.6, -1), 0.7, 4, 0.1);
      final schirm = Path()
        ..moveTo(6.4, -9.4)
        ..lineTo(10.8, -9.4)
        ..quadraticBezierTo(13.4, -7, 14, -2.6)
        ..quadraticBezierTo(8.6, -1.2, 3.2, -2.6)
        ..quadraticBezierTo(3.8, -7, 6.4, -9.4)
        ..close();
      s.koerper(schirm, damals ? const Color(0xFF7FC08A) : const Color(0xFF2F6A4A), h: 0.6, glanz: 0.36);
      if (damals) s.hauch(const Offset(8.6, -3), 13, const Color(0x66FFE09A));
    }

    // Das Tintenfass: aufrecht, oder auf der Seite.
    if (da('tinte', damals)) {
      void fass() {
        s
          ..glas(eckPfad(const Offset(0, 0), 4.6, 3.8, 0.7), const Color(0xFF9FB8D8), h: 0.5, dichte: 0.55)
          ..koerper(eckPfad(const Offset(0, 0.7), 3.8, 2, 0.4), const Color(0xFF1F2E5E), h: 0, glanz: 0.4)
          ..metall(eckPfad(const Offset(0, -2.3), 2.6, 1, 0.3), const Color(0xFFC79A3F), h: 0.2);
      }

      if (damals) {
        c
          ..save()
          ..translate(39.2, 6.6);
        fass();
        s
          ..metall(ovalPfad(const Offset(0, -3.1), 2.6, 1), const Color(0xFFD9B45A), h: 0.2)
          // Die Feder steckt noch darin.
          ..strang(Path()..moveTo(0.4, -3)..quadraticBezierTo(2.6, -7, 3, -11), const Color(0xFF4A2D1B), 0.44);
        c.restore();
      } else {
        Augenplan._an(c, const Offset(39.6, 6.8), 1, -1.75, fass);
        Augenplan._an(c, const Offset(38, 15.6), 1, 0.34, () => maleFundstueck(c, 'fuellfeder', 12));
      }
    }

    // Die eiserne Kassette.
    if (da('kassette', damals)) {
      const eisen = Color(0xFF5E666E);
      if (damals) {
        s.koerper(vieleck(const [Offset(43.4, 7), Offset(52, 7), Offset(53, 10), Offset(42.8, 10)]), ton(eisen, 0.16), h: 0.3);
      } else {
        s
          ..koerper(vieleck(const [Offset(43.6, 2.6), Offset(52, 2.6), Offset(52.4, 8), Offset(43.2, 8)]), ton(eisen, -0.1), h: 0.5)
          ..koerper(vieleck(const [Offset(43.4, 7.6), Offset(52, 7.6), Offset(53, 10.2), Offset(42.8, 10.2)]), const Color(0xFF221F22), h: 0);
        Augenplan._an(c, const Offset(47.6, 9), 0.3, 0.2, () => maleFundstueck(c, 'rose', 9));
      }
      s
        ..metall(Path()..addRect(const Rect.fromLTRB(42.8, 10, 53, 14.6)), eisen, h: 0.7)
        ..koerper(eckPfad(const Offset(47.9, 11.6), 1.8, 2.2, 0.3), const Color(0xFFB98A36), h: 0.2)
        ..kreis(const Offset(47.9, 11.7), 0.36, const Color(0xFF1C1A1C));
      for (final x in const [43.8, 52.0]) {
        s
          ..kreis(Offset(x, 10.9), 0.3, const Color(0xFFA8B0B8))
          ..kreis(Offset(x, 13.7), 0.3, const Color(0xFFA8B0B8));
      }
    }

    // Das Kochbuch mit seinem Zettel, und das Siegelwachs für Mitternacht.
    if (da('buch', damals)) {
      Augenplan._an(c, const Offset(7.6, 18.6), 1, -0.12, () {
        s
          ..koerper(vieleck(const [Offset(-4.4, -4.2), Offset(4.6, -4.2), Offset(5, 4.4), Offset(-4.8, 4.4)]), const Color(0xFFE6DCC0), h: 0.9)
          ..koerper(vieleck(const [Offset(-4.6, -4.6), Offset(4.4, -4.6), Offset(4.7, 3.7), Offset(-5, 3.7)]), const Color(0xFFB6793A), h: 0.2)
          ..koerper(eckPfad(const Offset(-0.1, -0.8), 5.6, 3.8, 0.3), const Color(0xFFF0E4C4), h: 0)
          ..linie(ovalPfad(const Offset(-0.1, -0.7), 1.9, 2.5), const Color(0xFF8A6A3A), 0.3)
          ..koerper(eckPfad(const Offset(5, -2), 2.4, 1.6), const Color(0xFFF7F0DC), h: 0.2);
      });
    }
    if (da('siegellack', damals)) {
      Augenplan._an(c, const Offset(43, 20.6), 1, -0.3, () {
        s
          ..koerper(eckPfad(Offset.zero, 7.4, 1.5, 0.4), const Color(0xFFC0503A), h: 0.4, glanz: 0.4)
          ..strich(const Offset(3.5, 0), const Offset(4.4, -0.2), const Color(0xFF2A2420), 0.24);
      });
      s
        ..koerper(kreisPfad(const Offset(47.4, 21.8), 1.3), const Color(0xFF6A3A24), h: 0.7)
        ..metall(kreisPfad(const Offset(47.4, 21.6), 0.8), const Color(0xFFC79A3F), h: 0.2);
    }
  }

  void _licht(Canvas c, Rect raum, bool damals) {
    final feuer = _kamin + Offset(25, _glut - 4) * _k, lampe = _tisch + const Offset(8.6, -3) * _m, weit = math.max(flaeche.width, flaeche.height);
    void mal(Offset o, double r, List<Color> f, BlendMode m) => c.drawRect(raum, Paint()
      ..blendMode = m
      ..shader = ui.Gradient.radial(o, r, f, const [0, 0.5, 1]));
    if (damals) {
      mal(raum.center, weit * 0.72, const [Color(0xFFFFF4DE), Color(0xFFF2CE98), Color(0xFF9A6A44)], BlendMode.multiply);
      mal(feuer, 34 * _k, const [Color(0x44FF9A40), Color(0x18FF9A40), Color(0x00FF9A40)], BlendMode.plus);
      mal(lampe, 26 * _m, const [Color(0x33FFD890), Color(0x12FFD890), Color(0x00FFD890)], BlendMode.plus);
    } else {
      mal(raum.center, weit * 0.66, const [Color(0xFFDCE4F0), Color(0xFF9CABC4), Color(0xFF4A566E)], BlendMode.multiply);
      mal(feuer + Offset(0, 5 * _k), 13 * _k, const [Color(0x30FF7A30), Color(0x10FF7A30), Color(0x00FF7A30)], BlendMode.plus);
    }
  }
}

extension on Rect {
  Rect scaled(double k) => Rect.fromLTRB(left * k, top * k, right * k, bottom * k);
}

/// Ein Tablett mit lauter Dingen, das alte Spiel vom Kindergeburtstag.
class Kramtablett extends Augenplan {
  Kramtablett(super.frei, super.flaeche, super.dinge, int felder, {this.silber = false}) {
    final n = dinge.fold(felder, (n, d) => math.max(n, d.platz + 1)), kurz = n <= 12 ? 3 : 4, lang = (n / kurz).ceil();
    _spalten = hoch ? kurz : lang;
    _reihen = hoch ? lang : kurz;
    final oben = frei.top + (hoch ? 10 : 1), unten = flaeche.height - (hoch ? 21 : 4);
    final platz = hoch ? Rect.fromLTRB(4, oben, flaeche.width - 4, unten) : Rect.fromLTRB(flaeche.width * 0.45, oben, flaeche.width - 13, unten);
    _zelle = math.min(math.min((platz.width - 5) / _spalten, (platz.height - 5) / _reihen), 17);
    tablett = Rect.fromCenter(center: platz.center, width: _zelle * _spalten + 5, height: _zelle * _reihen + 5);
  }

  /// Ein silbernes Tablett mit Spitzendecke auf rotem Samt, für die Zeit vor den Kindergeburtstagen.
  final bool silber;

  late final int _spalten, _reihen;
  late final double _zelle;
  late final Rect tablett;

  @override
  Rect? ring(Augending d) => stellen[d.id]?.deflate(1.3);

  Offset _mitte(int n) => tablett.topLeft + Offset(2.5 + (n % _spalten + 0.5) * _zelle, 2.5 + (n ~/ _spalten + 0.5) * _zelle);

  double _k(Augending d) {
    final f = fundstuecke[d.was]!, w = d.dreh * math.pi / 180, b = f.breite * math.cos(w).abs() + f.hoehe * math.sin(w).abs(), h = f.breite * math.sin(w).abs() + f.hoehe * math.cos(w).abs();
    return math.min(_zelle * 0.86 / math.max(b, h), 1.5);
  }

  @override
  late final stellen = {
    for (final d in dinge) d.id: Rect.fromCenter(center: _mitte(d.platz), width: _zelle * 0.86, height: _zelle * 0.86),
  };

  @override
  Offset get auge => hoch ? Offset(flaeche.width - 9, frei.top + 4) : Offset(flaeche.width - 7, frei.top + 6);

  @override
  void male(Canvas c, {required bool damals}) {
    final s = Stift(c, 515), raum = Offset.zero & flaeche;
    if (silber) {
      _maleSilber(s, raum);
    } else {
      maleHolz(s, Path()..addRect(raum.inflate(1)), const Color(0xFF7A5236), h: 0);
      s.koerper(eckPfad(tablett.center, tablett.width + 3, tablett.height + 3, 3), const Color(0xFFA8762E), h: 1.4);
      final innen = eckPfad(tablett.center, tablett.width, tablett.height, 2);
      s
        ..koerper(innen, const Color(0xFFDCD2BA), h: 0)
        ..koernung(innen, 900, const Color(0x44FFFFFF), const Color(0x227A6A4A));
    }
    for (final (i, d) in dinge.indexed) {
      if (!da(d.id, damals)) continue;
      Augenplan._an(c, _mitte(d.platz), _k(d), d.dreh * math.pi / 180, () => maleFundstueck(c, d.was, 700 + i));
    }
    final weit = math.max(flaeche.width, flaeche.height) * 0.7;
    c.drawRect(raum, Paint()
      ..blendMode = BlendMode.multiply
      ..shader = ui.Gradient.radial(raum.center, weit, damals ? const [Color(0xFFFFF4DE), Color(0xFFF6DDB4), Color(0xFFB08A60)] : const [Color(0xFFE4EAF4), Color(0xFFB4C0D6), Color(0xFF5E6A84)], const [0, 0.5, 1]));
  }

  /// Roter Samt mit Knöpfen, darauf Silber mit Perlrand, Griffen und einer Decke aus Spitze.
  void _maleSilber(Stift s, Rect raum) {
    const samt = Color(0xFF7C2230);
    s.koerper(Path()..addRect(raum.inflate(1)), samt, h: 0, kante: 0);
    const weite = 17.0;
    for (var y = 0; y * weite * 0.8 < raum.height + weite; y++) {
      for (var x = 0; x * weite < raum.width + weite; x++) {
        final o = Offset((x + (y.isOdd ? 0.5 : 0)) * weite, y * weite * 0.8);
        for (final d in const [Offset(weite / 2, weite * 0.8), Offset(-weite / 2, weite * 0.8)]) {
          s
            ..strich(o, o + d, const Color(0x552A060E), 0.5)
            ..strich(o + const Offset(0.4, 0.3), o + d + const Offset(0.4, 0.3), const Color(0x22FFC8C0), 0.3);
        }
        s
          ..hauch(o, 2.4, const Color(0x66200408))
          ..koerper(kreisPfad(o, 0.8), ton(samt, 0.16), h: 0.2, glanz: 0.5);
      }
    }
    final b = tablett.width + 5, h = tablett.height + 5, m = tablett.center;
    for (final k in const [-1.0, 1.0]) {
      final o = hoch ? m + Offset(0, k * (h / 2 + 0.6)) : m + Offset(k * (b / 2 + 0.6), 0);
      s.strang(gedreht(Path()..addArc(Rect.fromCenter(center: Offset.zero, width: 16, height: 6), k < 0 ? math.pi : 0, math.pi), hoch ? 0 : -math.pi / 2, o), const Color(0xFFB9C0C8), 1.3);
    }
    s
      ..metall(eckPfad(m, b, h, 5), const Color(0xFFC6CCD4), h: 1.4)
      ..koerper(eckPfad(m, b - 2.6, h - 2.6, 4), const Color(0xFF9EA7B2), h: 0);
    // Perlen den ganzen Rand entlang.
    for (final z in (eckPfad(m, b - 1.3, h - 1.3, 4.5)).computeMetrics()) {
      final n = (z.length / 1.7).round();
      for (var i = 0; i < n; i++) {
        final o = z.getTangentForOffset(z.length * i / n)!.position;
        s
          ..kreis(o + const Offset(0.1, 0.14), 0.62, const Color(0x55202830))
          ..kreis(o, 0.56, const Color(0xFFE4E9EE))
          ..kreis(o - const Offset(0.16, 0.16), 0.2, const Color(0xFFFFFFFF));
      }
    }
    // Die Decke hat Bogen am Rand, in jedem Bogen ein Loch.
    final decke = eckPfad(m, b - 5, h - 5, 3);
    for (final z in decke.computeMetrics()) {
      final n = (z.length / 3.4).round();
      for (var i = 0; i < n; i++) {
        final o = z.getTangentForOffset(z.length * (i + 0.5) / n)!.position;
        s
          ..kreis(o, 1.75, const Color(0xFFF2ECDF))
          ..kreis(o + (o - m) / (o - m).distance * 0.7, 0.42, const Color(0xFF9EA7B2));
      }
    }
    s
      ..koerper(decke, const Color(0xFFF5F0E4), h: 0, kante: 0.05)
      ..koernung(decke, 900, const Color(0x44FFFFFF), const Color(0x18807050));
  }
}

/// Lider, Nebel und Blick.
class Augenmaler {
  const Augenmaler._();

  /// Die Lider, [zu] von null bis eins. Von innen sind sie vor allem dunkel.
  static void lider(Canvas c, Size f, double zu) {
    if (zu <= 0) return;
    final w = f.width, h = f.height, k = Curves.easeInOut.transform(zu.clamp(0.0, 1.0));
    final treff = h * 0.56, rand = h * 0.5, dunkel = Paint()..color = const Color(0xFF120C0A);
    // Oben kommt das größere Lid.
    final yo = -h * 0.12 + (treff + h * 0.12) * k, ro = -h * 0.02 + (rand + h * 0.02) * k, yu = h * 1.1 - (h * 1.1 - treff) * k, ru = h * 1.02 - (h * 1.02 - rand) * k;
    Path oben(double d) => Path()
      ..moveTo(-2, -2)
      ..lineTo(-2, ro + d)
      ..quadraticBezierTo(w / 2, 2 * yo - ro + d, w + 2, ro + d)
      ..lineTo(w + 2, -2)
      ..close();
    Path unten(double d) => Path()
      ..moveTo(-2, h + 2)
      ..lineTo(-2, ru - d)
      ..quadraticBezierTo(w / 2, 2 * yu - ru - d, w + 2, ru - d)
      ..lineTo(w + 2, h + 2)
      ..close();
    for (final d in const [5.0, 3.2, 1.6]) {
      final weich = Paint()..color = const Color(0x55120C0A);
      c
        ..drawPath(oben(d), weich)
        ..drawPath(unten(d), weich);
    }
    c
      ..drawPath(oben(0), dunkel)
      ..drawPath(unten(0), dunkel);
    // Wimpern.
    if (k < 1) {
      final p = Paint()
        ..color = const Color(0xDD120C0A)
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 22; i++) {
        final u = (i + 0.5) / 22, x = w * u, y = (1 - u) * (1 - u) * ro + 2 * (1 - u) * u * (2 * yo - ro) + u * u * ro, l = 3.2 + 2.2 * math.sin(u * math.pi);
        c.drawLine(Offset(x, y - 0.6), Offset(x + (u - 0.5) * 5, y + l), p..strokeWidth = 0.5);
      }
    }
  }

  /// Ein weicher runder Ausschnitt aus [bild].
  static void blick(Canvas c, ui.Image bild, Size f, Offset m, double r, double a, {double weich = 0.6}) {
    if (a <= 0) return;
    final kreis = Rect.fromCircle(center: m, radius: r), k = bild.width / f.width;
    // Die Ränder liegen draußen, sonst sieht man ein feines Quadrat.
    c
      ..saveLayer(kreis.inflate(1), Paint()..color = Color.fromRGBO(0, 0, 0, a))
      ..drawImageRect(bild, Rect.fromLTRB(kreis.left * k, kreis.top * k, kreis.right * k, kreis.bottom * k), kreis, Paint()..filterQuality = FilterQuality.medium)
      ..drawRect(kreis.inflate(2), Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(m, r, const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], [0, weich, 1]))
      ..restore();
  }

  /// Ein Ring aus Kreide um das, was anders ist. [a] von null bis eins: Er wird gerade gezogen.
  static void ring(Canvas c, Rect r, double a, {bool neu = false}) {
    if (a <= 0) return;
    final p = Path();
    for (var i = 0; i <= 40 * a; i++) {
      final w = -2 + i / 40 * 6.6, d = 1 + 0.05 * math.sin(i * 1.3) + i * 0.0016;
      final o = r.center + Offset(math.cos(w) * (r.width / 2 + 1.5) * d, math.sin(w) * (r.height / 2 + 1.5) * d);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    for (final (b, f) in [(1.1, const Color(0x66201408)), (0.55, neu ? const Color(0xFF9FD8F0) : const Color(0xFFFFD978))]) {
      c.drawPath(p, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = f);
    }
  }

  /// Der Knopf: ein Auge, offen oder zu.
  static void auge(Canvas c, Offset m, double zu, bool gedrueckt, double puls) {
    final s = Stift(c, 5);
    if (puls > 0) c.drawCircle(m, 4.6 + 1.6 * puls, Paint()..color = Color.fromRGBO(255, 217, 120, 0.4 * (1 - puls)));
    s
      ..koerper(kreisPfad(m, 4.2), gedrueckt ? const Color(0xFFC9A860) : const Color(0xFFE9DFC8), h: gedrueckt ? 0.2 : 0.8, glanz: 0.3)
      ..linie(kreisPfad(m, 3.7), const Color(0x55604020), 0.16);
    const tinte = Color(0xFF3A2A1E);
    final auf = 1 - zu.clamp(0.0, 1.0), h = 1.7 * auf;
    if (auf > 0.05) {
      final form = Path()
        ..moveTo(m.dx - 2.8, m.dy)
        ..quadraticBezierTo(m.dx, m.dy - h * 2, m.dx + 2.8, m.dy)
        ..quadraticBezierTo(m.dx, m.dy + h * 1.7, m.dx - 2.8, m.dy)
        ..close();
      c
        ..drawPath(form, Paint()..color = const Color(0xFFFFFDF6))
        ..save()
        ..clipPath(form)
        ..drawCircle(m, 1.15, Paint()..color = const Color(0xFF4E7A5E))
        ..drawCircle(m, 0.6, Paint()..color = tinte)
        ..drawCircle(m + const Offset(-0.35, -0.4), 0.26, Paint()..color = const Color(0xFFFFFFFF))
        ..restore();
      s.linie(form, tinte, 0.34);
    } else {
      s.linie(Path()..moveTo(m.dx - 2.8, m.dy - 0.2)..quadraticBezierTo(m.dx, m.dy + 1.8, m.dx + 2.8, m.dy - 0.2), tinte, 0.4);
      for (final x in const [-1.8, -0.6, 0.6, 1.8]) {
        s.strich(m + Offset(x, 0.7 - x.abs() * 0.16), m + Offset(x * 1.3, 1.9 - x.abs() * 0.2), tinte, 0.3);
      }
    }
  }
}
