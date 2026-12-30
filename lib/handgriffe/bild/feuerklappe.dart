import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Die Feuerung vom Dampfkessel, von vorn. Zwei schaufeln abwechselnd: eine Schaufel du, eine Schaufel er. Mit jeder
/// Schaufel steigt der Zeiger, und mit jeder redet es sich leichter.
class Feuerklappe extends Maschinenbild {
  Feuerklappe(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  Rect get _loch => hoch ? const Rect.fromLTWH(11, 27, 28, 19) : const Rect.fromLTWH(38, 22, 30, 19.5);
  Offset get _uhr => hoch ? const Offset(25, 11.5) : const Offset(53, 9);
  Offset get _meine => hoch ? const Offset(12, 70) : const Offset(16, 48);
  Offset get _seine => hoch ? const Offset(38, 70) : const Offset(90, 48);
  double get _boden => hoch ? 58 : 48;
  Offset get _glut => Offset(_loch.center.dx, _loch.bottom - 3);

  static const _laden = 4;

  @override
  Map<String, Maschinenteil> get teile => _teile;
  late final _teile = {
    'klappe': Maschinenteil(Offset(_loch.right - 3, _loch.center.dy), weg: Offset(hoch ? -31.5 : -36.5, 0), griff: 7),
    for (var i = 1; i <= _laden; i++) 'kohle$i': Maschinenteil(_meine + const Offset(0, -5), weg: _glut - _meine + const Offset(0, 3), griff: 11, naehe: 13),
    for (var i = 1; i <= _laden; i++) 'er$i': Maschinenteil(_seine + const Offset(0, -5), griff: 11),
    'zug': Maschinenteil(Offset(_loch.center.dx, _loch.bottom + 7), griff: 6.5),
  };

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil == 'klappe' || teil == 'zug') return true;
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    if (i < 0) return false;
    final z = teil.startsWith('kohle') ? 'kohle' : 'er';
    return i == s.stand || i > s.stand && !s.schritte.skip(s.stand).takeWhile((x) => !x.teile.contains(teil)).any((x) => x.teil.startsWith(z));
  }

  @override
  String klang(String teil) => switch (teil) { 'klappe' => 'tuer_eisen', 'zug' => 'hand_rad', _ => 'hand_scheit' };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => {'quelle_kamin': (laut: 0.25 + 0.4 * _kraft(s), tonhoehe: 0.8)};

  /// Wie viel schon im Feuer liegt, null bis eins.
  double _kraft(MaschinenSpiel s) {
    var n = 0.0;
    for (final (i, x) in s.schritte.indexed) {
      if (x.teil.startsWith('kohle') || x.teil.startsWith('er')) n += i < s.stand ? 1 : (i == s.stand && x.art == Bedienung.warten ? (s.wartet / x.sek).clamp(0.0, 1.0) * 0.5 : 0);
    }
    final von = s.schritte.where((x) => x.teil.startsWith('kohle') || x.teil.startsWith('er')).length;
    return von == 0 ? 0 : n / von;
  }

  static const _eisen = Color(0xFF3F4448), _messing = Color(0xFFC99A45);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 911), z = s.z;
    maleKellerwand(c, alles, 912, farbe: const Color(0xFF7A5240));
    final x = _loch.center.dx, b = hoch ? 25.5 : 34.0;
    // Der Bauch vom Kessel.
    final k = Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - b, alles.top - 4, x + b, _boden + 2), topLeft: const Radius.circular(14), topRight: const Radius.circular(14)));
    s.schatten(k, h: 3, staerke: 0.7);
    c.drawPath(k, Paint()..shader = ui.Gradient.linear(Offset(x - b, 0), Offset(x + b, 0), [ton(_eisen, -0.3), ton(_eisen, 0.24), _eisen, ton(_eisen, -0.55)], const [0, 0.26, 0.6, 1]));
    c
      ..save()
      ..clipPath(k);
    for (var i = 0; i < 50; i++) {
      s.hauch(Offset(z.zwischen(x - b, x + b), z.zwischen(alles.top, _boden)), z.zwischen(1.5, 5), i.isEven ? const Color(0x14C88A5A) : const Color(0x1E000000));
    }
    for (final y in [_loch.top - 5.6, _loch.bottom + 13]) {
      s.koerper(Path()..addRect(Rect.fromLTRB(x - b, y - 1.7, x + b, y + 1.7)), ton(_eisen, 0.06), h: 0.6, glanz: 0.2);
      for (var n = x - b + 2.4; n < x + b; n += 4.3) {
        s.metall(kreisPfad(Offset(n, y), 0.75), ton(_eisen, 0.24), h: 0.3);
      }
    }
    c.restore();
    // Rohre nach oben, das linke ist warm.
    for (final (dx, f) in [(-b + 5.5, const Color(0xFFB0643A)), (b - 5.5, const Color(0xFF6E5A4A))]) {
      if (!hoch) s.metall(eckPfad(Offset(x + dx * 1.42, (alles.top + _boden) / 2 - 4), 4.4, _boden - alles.top + 10, 1), f, h: 1);
    }
    // Der Rahmen um die Klappe.
    s
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(_loch.inflate(3), const Radius.circular(2.4))), ton(_eisen, 0.12), h: 0.9)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(_loch, const Radius.circular(1))), const Color(0xFF120806), h: 0);
    for (final o in [_loch.inflate(1.6).topLeft, _loch.inflate(1.6).topRight, _loch.inflate(1.6).bottomLeft, _loch.inflate(1.6).bottomRight]) {
      s.metall(kreisPfad(o, 0.8), _messing, h: 0.3);
    }
    // Der Boden, schwarz vom Staub.
    c.drawRect(Rect.fromLTRB(alles.left, _boden, alles.right, alles.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, _boden), Offset(0, alles.bottom), const [Color(0xFF5B4A40), Color(0xFF241A18)]));
    for (var i = 0; i < 24; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(_boden + 1, alles.bottom)), r = z.zwischen(0.3, 0.9);
      s.koerper(s.klecks(o, r, r * 0.7, ecken: 6, eckig: true), const Color(0xFF1D1A1C), h: 0.3, glanz: 0.4);
    }
    _davor(s);
  }

  /// Was vor dem Kessel auf dem Boden steht.
  void _davor(Stift s) {
    _haufen(s, _meine, 13);
    _haufen(s, _seine, 13);
  }

  /// Glüht es hinter der Klappe?
  double _glimmt(MaschinenSpiel s) => 1;

  void _haufen(Stift s, Offset o, double b) {
    final z = s.z;
    s.hauch(o + const Offset(0, 3), b, const Color(0x99000000));
    for (var r = 0; r < 5; r++) {
      final n = 8 - r, y = o.dy + 4 - r * 2.3;
      for (var i = 0; i < n; i++) {
        final q = Offset(o.dx + (i - (n - 1) / 2) * 3.1 + z.zwischen(-0.6, 0.6), y + z.zwischen(-0.6, 0.6));
        _kohle(s, q, z.zwischen(1.7, 2.5));
      }
    }
  }

  void _kohle(Stift s, Offset q, double r) {
    s
      ..koerper(s.klecks(q, r, r * 0.84, ecken: 7, unruhe: 0.2, eckig: true), ton(const Color(0xFF29272B), s.z.zwischen(-0.2, 0.14)), h: 0.5, glanz: 0.5, tief: 0.4, kante: 0.1)
      ..strich(q + Offset(-r * 0.4, -r * 0.3), q + Offset(r * 0.1, -r * 0.5), const Color(0x44FFFFFF), 0.24);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 913), k = _kraft(spiel), t = l.ruhig ? 1.3 : l.t;
    _maleFeuer(c, s, k, t);
    _maleKlappe(c, s, spiel.wert('klappe'), k, l, _glimmt(spiel));
    _maleUhr(s, k, spiel, l);
    _maleZug(c, s, spiel, l);
    final j = spiel.jetzt;
    // Meine Schaufel. Sie steckt im Haufen, bis man sie nimmt.
    final meins = j != null && j.teil.startsWith('kohle') ? j.teil : null;
    final o = meins == null ? _meine + const Offset(2, -8) : wo(meins, spiel, l), voll = meins != null && l.frei[meins] != null;
    _schaufel(c, s, o + Offset(0.5 * math.sin(l.t * 40) * (l.wackelt[meins ?? ''] ?? 0), 0), voll ? 0 : (hoch ? -0.5 : -0.35), voll: voll, links: true);
    // Seine. Er braucht keine Eile.
    var p = _seine + const Offset(-2, -8), w = hoch ? 0.5 : 0.35, seine = false, arm = false;
    if (j?.art == Bedienung.warten && j!.teil.startsWith('er')) {
      final u = (spiel.wartet / j.sek).clamp(0.0, 1.0), a = _seine + const Offset(-1, -5), z = _glut + const Offset(3, -1);
      double glatt(double x) => x * x * (3 - 2 * x);
      arm = u > 0.02;
      if (u < 0.2) {
        p = Offset.lerp(p, a, glatt(u / 0.2))!;
      } else if (u < 0.65) {
        final f = glatt((u - 0.2) / 0.45);
        p = Offset.lerp(a, z, f)! + Offset(0, -9 * math.sin(f * math.pi));
        w = 0.35 * (1 - f);
        seine = true;
      } else {
        final f = glatt((u - 0.65) / 0.35);
        p = Offset.lerp(z, _seine + const Offset(-2, -8), f)!;
      }
    }
    _schaufel(c, s, p, w, voll: seine, links: false, arm: arm);
  }

  void _maleFeuer(Canvas c, Stift s, double k, double t) {
    final r = _loch;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)));
    s
      ..hauch(_glut, r.width * (0.5 + 0.3 * k), Color.fromRGBO(255, 110, 30, 0.35 + 0.4 * k))
      ..hauch(_glut + const Offset(0, 2), r.width * 0.36, const Color(0x88FFC060));
    for (final (hell, farbe, f) in const [(0, Color(0xFFD9481A), 1.0), (1, Color(0xFFF58A24), 0.74), (2, Color(0xFFFFD66A), 0.46)]) {
      for (var i = 0; i < 7; i++) {
        final x = r.left + r.width * (i + 0.5) / 7, h = r.height * f * (0.28 + 0.62 * k) * (0.78 + 0.22 * math.sin(t * (5 + i * 0.7) + i * 2.3 + hell)), n = 1.4 * math.sin(t * 3.1 + i * 1.7);
        c.drawPath(
          Path()
            ..moveTo(x - 2.7 * f - 0.4, r.bottom + 1)
            ..cubicTo(x - 3.4 * f, r.bottom - h * 0.45, x - 0.6 + n * 0.4, r.bottom - h * 0.55, x + n, r.bottom - h)
            ..cubicTo(x + 1.6 + n * 0.3, r.bottom - h * 0.6, x + 3.4 * f, r.bottom - h * 0.4, x + 2.7 * f + 0.4, r.bottom + 1)
            ..close(),
          Paint()..color = farbe.withValues(alpha: 0.86),
        );
      }
    }
    final z = Stift(c, 917);
    for (var i = 0; i < 16; i++) {
      final q = Offset(r.left + r.width * (i + 0.5) / 16, r.bottom - 0.4 - z.z.zwischen(0, 1.7)), g = 0.5 + 0.5 * math.sin(t * 2 + i * 1.9);
      z.koerper(z.klecks(q, 1.7, 1.3, ecken: 7, eckig: true), Color.lerp(const Color(0xFF3A1410), const Color(0xFFFF7A2A), 0.25 + 0.55 * g)!, h: 0.2, glanz: 0.3);
    }
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xAA0A0402), Color(0x000A0402)], const [0, 0.6]));
    c.restore();
  }

  /// Die Klappe hängt links in den Angeln.
  void _maleKlappe(Canvas c, Stift s, double w, double k, Maschinenlage l, double glimmt) {
    final r = _loch.inflate(0.7), b = r.width * math.cos(w * math.pi * 0.86), auf = w > 0.5;
    c
      ..save()
      ..translate(r.left + 0.3 * math.sin(l.t * 40) * (l.wackelt['klappe'] ?? 0), r.top);
    final d = math.sin(w * math.pi * 0.86) * 2.2, p = vieleck([Offset.zero, Offset(b, -d), Offset(b, r.height + d), Offset(0, r.height)]);
    s.schatten(p, h: 1.4, staerke: 0.6);
    s.koerper(p, auf ? const Color(0xFF5A3A2C) : ton(_eisen, 0.04), h: 0, glanz: 0.2, tief: 0.34, kante: 0.24);
    Offset q(double u, double v) => Offset(b * u, -d * u + (r.height + 2 * d * u) * v);
    if (!auf) {
      // Vier Luftschlitze, durch die es glüht, und ein Griff.
      for (var i = 0; i < 4; i++) {
        final v = 0.26 + i * 0.16;
        s
          ..linie(Path()..moveTo(q(0.2, v).dx, q(0.2, v).dy)..lineTo(q(0.66, v).dx, q(0.66, v).dy), const Color(0xFF140A08), 1.3)
          ..linie(Path()..moveTo(q(0.22, v).dx, q(0.22, v).dy)..lineTo(q(0.64, v).dx, q(0.64, v).dy), Color.fromRGBO(255, 130, 50, (0.4 + 0.5 * k) * glimmt), 0.7);
      }
      s
        ..metall(eckPfad(q(0.86, 0.5), 2 * (1 - w), 9, 0.9), _messing, h: 1.2)
        ..metall(kreisPfad(q(0.86, 0.2), 0.8), _messing, h: 0.3)
        ..metall(kreisPfad(q(0.86, 0.8), 0.8), _messing, h: 0.3);
    } else {
      s
        ..hauch(q(0.1, 0.5), r.height * 0.5, Color.fromRGBO(255, 140, 60, (0.2 + 0.3 * k) * glimmt))
        ..linie(vieleck([q(0.14, 0.14), q(0.86, 0.14), q(0.86, 0.86), q(0.14, 0.86)]), const Color(0x66200E08), 0.5);
      // Innen sitzt ein Riegel. An dem zieht man sie wieder zu.
      if (w > 0.8) {
        final o = Offset(teile['klappe']!.ort.dx + teile['klappe']!.weg.dx * w - r.left, r.height / 2);
        s
          ..metall(eckPfad(o, 2, 7, 0.8), _messing, h: 0.9)
          ..metall(kreisPfad(o, 1.5), ton(_messing, 0.1), h: 0.6);
      }
    }
    c.restore();
    for (final v in [0.2, 0.8]) {
      s.metall(eckPfad(Offset(r.left - 0.6, r.top + r.height * v), 2, 3.6, 0.7), _messing, h: 0.6);
    }
  }

  void _maleUhr(Stift s, double k, MaschinenSpiel spiel, Maschinenlage l) {
    final o = _uhr, r = hoch ? 8.0 : 7.0;
    s
      ..metall(eckPfad(o + Offset(0, r + 1), 3, 4, 0.4), _messing, h: 0.6)
      ..metall(kreisPfad(o, r), _messing, h: 1)
      ..koerper(kreisPfad(o, r * 0.84), const Color(0xFFF2EBD8), h: 0, glanz: 0.1, tief: 0.12);
    const von = math.pi * 0.8, weit = math.pi * 1.4;
    s.c
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.62), von + weit * 0.62, weit * 0.24, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.14..color = const Color(0xFF5E9A62))
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.62), von + weit * 0.88, weit * 0.12, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.14..color = const Color(0xFFB8402E));
    for (var i = 0; i <= 14; i++) {
      final d = Offset.fromDirection(von + weit * i / 14);
      s.strich(o + d * r * (i.isEven ? 0.6 : 0.67), o + d * r * 0.76, const Color(0xFF2A2420), 0.22);
    }
    final w = von + weit * (0.16 + 0.58 * k) + (l.ruhig ? 0 : 0.02 * math.sin(l.t * 7)), d = Offset.fromDirection(w);
    s
      ..strich(o - d * r * 0.16, o + d * r * 0.66, const Color(0xFF8E2018), 0.55)
      ..metall(kreisPfad(o, r * 0.11), _messing, h: 0.3)
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: r * 0.74), math.pi * 1.1, 1), const Color(0x99FFFFFF), 0.5);
  }

  void _maleZug(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l) {
    final o = teile['zug']!.ort, w = (l.winkel['zug'] ?? 0) * 0.5 + spiel.wert('zug') * 0.7;
    s.koerper(kreisPfad(o, 5.2), const Color(0xFF1A1416), h: 0);
    if (spiel.wert('zug') > 0) s.hauch(o, 5, Color.fromRGBO(255, 130, 50, 0.5 * spiel.wert('zug')));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    for (var i = 0; i < 4; i++) {
      s.metall(gedreht(Path()..moveTo(1, -1.4)..lineTo(4.6, -2.6)..lineTo(4.6, 2.2)..lineTo(1, 1.4)..close(), i * math.pi / 2), ton(_eisen, 0.2), h: 0.5);
    }
    s.metall(kreisPfad(Offset.zero, 1.6), _messing, h: 0.7);
    c.restore();
    s.linie(kreisPfad(o, 5.2), ton(_eisen, 0.3), 0.8);
  }

  /// Eine Kohlenschaufel, das Blatt ist bei [o], der Stiel geht nach unten außen. Mit [arm] hält sie jemand mit hochgekrempeltem Ärmel.
  void _schaufel(Canvas c, Stift s, Offset o, double w, {required bool voll, required bool links, bool arm = false}) {
    final k = links ? -1.0 : 1.0;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k, 1)
      ..rotate((links ? -1 : 1) * w + 0.75);
    // Der Stiel mit dem Griff.
    s
      ..koerper(eckPfad(const Offset(15, 0), 21, 1.9, 0.9), const Color(0xFF8A5A32), h: 0.9, glanz: 0.34)
      ..koerper(eckPfad(const Offset(26, 0), 2, 6, 0.9), const Color(0xFF6E4526), h: 0.9, glanz: 0.3);
    s
      ..metall(vieleck(const [Offset(5.4, -1.4), Offset(5.4, 1.4), Offset(3.4, 4.6), Offset(-5.4, 5), Offset(-6.6, 3.6), Offset(-6.6, -3.6), Offset(-5.4, -5), Offset(3.4, -4.6)]), const Color(0xFF80868B), h: 1.3)
      ..linie(Path()..moveTo(-6, -3.6)..lineTo(-6, 3.6), const Color(0xAAFFFFFF), 0.3);
    if (voll) {
      final z = Stift(c, links ? 921 : 923);
      for (final (x, y, r) in const [(-3.4, -2.0, 2.2), (0.2, -2.2, 2.3), (-3.0, 2.0, 2.2), (0.8, 1.8, 2.2), (-1.4, 0.0, 2.6)]) {
        _kohle(z, Offset(x, y), r);
      }
    }
    if (arm) {
      // Kaspars Faust und der Ärmel. Der Arm kommt von unten rechts ins Bild.
      const haut = Color(0xFFC98F6C);
      s
        ..koerper(vieleck(const [Offset(23, -2.4), Offset(21.6, 1.8), Offset(33, 10.4), Offset(36.4, 4)]), haut, h: 1, glanz: 0.16)
        ..koerper(vieleck(const [Offset(35.4, 1.4), Offset(31, 11), Offset(80, 44), Offset(92, 22)]), const Color(0xFFD9D2C2), h: 1.2, glanz: 0.14, tief: 0.26)
        ..linie(Path()..moveTo(37.4, 2.6)..lineTo(33, 12.2), const Color(0x55403020), 0.4)
        ..linie(Path()..moveTo(44, 8)..quadraticBezierTo(48, 14, 45, 18)..moveTo(56, 12)..quadraticBezierTo(60, 20, 57, 26), const Color(0x33403020), 0.6)
        ..koerper(s.klecks(const Offset(22.2, 0.2), 3, 2.7, unruhe: 0.08), haut, h: 0.9, glanz: 0.2);
      for (var i = 0; i < 3; i++) {
        s.strich(Offset(20.8 + i * 1.3, -2), Offset(20.7 + i * 1.3, 0.8), const Color(0x66502C1C), 0.26);
      }
      s
        ..hauch(const Offset(29, 4.6), 2, const Color(0x55201814))
        ..hauch(const Offset(21, 1), 1.6, const Color(0x44201814));
    }
    c.restore();
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final auf = spiel.wert('klappe'), k = (0.25 + 0.75 * auf) * (0.4 + 0.6 * _kraft(spiel)), t = l.ruhig ? 1.0 : 0.94 + 0.06 * math.sin(l.t * 8) * math.sin(l.t * 2.7), o = ecke + _glut * m;
    c
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, 66 * m, [Color.fromRGBO(16, 8, 14, 0.1 * (1 - k)), Color.fromRGBO(16, 8, 14, 0.5 - 0.2 * k)], const [0.2, 1]))
      ..drawCircle(o, 58 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 58 * m, [Color.fromRGBO(255, 130, 50, 0.26 * k * t), const Color(0x00FF8232)]));
  }
}

/// Derselbe Kessel, aber kalt. Hinter der Klappe steckt mehr Kohle, als hineinpasst, denn jeder hat es gut gemeint. Man räumt aus,
/// rüttelt den Rost, zieht die Asche, legt neu an, und dann kommt das Schwerste: eine Schaufel, und warten.
class Kesselbauch extends Feuerklappe {
  Kesselbauch(super.frei, super.g);

  static const _fuhren = 4;

  @override
  Offset get _seine => hoch ? const Offset(38, 72) : const Offset(94, 49);
  @override
  Offset get _meine => hoch ? const Offset(12, 72) : const Offset(14, 48);

  @override
  Map<String, Maschinenteil> get teile => _dinge;
  late final _dinge = {
    'klappe': Maschinenteil(Offset(_loch.right - 3, _loch.center.dy), weg: Offset(hoch ? -31.5 : -36.5, 0), griff: 7),
    for (var i = 0; i < _fuhren; i++) 'fuhre${i + 1}': Maschinenteil(_inne(i), weg: _meine + Offset(i.isEven ? -2 : 3, -7) - _inne(i), griff: 8, naehe: 12),
    'ruettel': Maschinenteil(hoch ? const Offset(43.4, 43) : const Offset(75.6, 38.4), griff: 6),
    'zug': Maschinenteil(hoch ? const Offset(44.6, 30.5) : const Offset(77.4, 25), griff: 6),
    'asche': Maschinenteil(_lade, weg: Offset(0, hoch ? 9 : 7), griff: 8),
    'spaene': Maschinenteil(_seine + const Offset(-5, -8), weg: _glut + const Offset(0, -0.5) - _seine - const Offset(-5, -8), griff: 6, naehe: 11),
    'scheit1': Maschinenteil(_seine + const Offset(3, -9), weg: _glut + const Offset(-4.4, -2.6) - _seine - const Offset(3, -9), griff: 6, naehe: 11),
    'scheit2': Maschinenteil(_seine + const Offset(5, -5), weg: _glut + const Offset(4, -3.2) - _seine - const Offset(5, -5), griff: 6, naehe: 11),
    'streichholz': Maschinenteil(_seine + const Offset(-3, 5.4), weg: _glut + const Offset(2, 1.6) - _seine - const Offset(-3, 5.4), griff: 6.5, naehe: 11),
    'kohle': Maschinenteil(_meine + const Offset(0, -5), weg: _glut - _meine + const Offset(0, 3), griff: 11, naehe: 13),
    'glut': Maschinenteil(_loch.center, griff: 14),
  };

  Offset get _lade => Offset(_loch.center.dx, _loch.bottom + (hoch ? 7.4 : 6.6));
  Offset _inne(int i) => Offset(_loch.left + _loch.width * const [0.3, 0.7, 0.34, 0.68][i], _loch.top + _loch.height * const [0.32, 0.36, 0.7, 0.74][i]);

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil.startsWith('fuhre')) {
      final i = int.parse(teil.substring(5));
      return s.wert('klappe') > 0.9 && s.wert(teil) < 1 && [for (var k = 1; k < i; k++) s.wert('fuhre$k')].every((x) => x >= 1);
    }
    return switch (teil) {
      'kohle' => s.wert('streichholz') >= 1 && s.wert('kohle') < 1,
      'glut' => s.wert('kohle') >= 1,
      'spaene' || 'scheit1' || 'scheit2' || 'streichholz' => s.wert(teil) < 1,
      _ => true,
    };
  }

  @override
  String klang(String teil) => switch (teil) {
    'klappe' => 'tuer_eisen',
    'zug' || 'ruettel' => 'hand_rad',
    'asche' => 'schublade',
    'spaene' => 'hand_spaene',
    'streichholz' => 'streichholz',
    _ => 'hand_scheit',
  };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => {if (_glimmt(s) > 0) 'quelle_kamin': (laut: 0.15 + 0.5 * _kraft(s), tonhoehe: 0.9)};

  @override
  double _glimmt(MaschinenSpiel s) => s.wert('streichholz') >= 1 ? 1 : 0;

  @override
  double _kraft(MaschinenSpiel s) {
    if (s.wert('streichholz') < 1) return 0;
    final j = s.jetzt, w = Maschinenbild.getan('glut', s) ? 1.0 : (j != null && j.teil == 'glut' ? (s.wartet / j.sek).clamp(0.0, 1.0) : 0.0);
    return 0.16 + 0.14 * s.wert('kohle').clamp(0.0, 1.0) + 0.6 * w;
  }

  @override
  void _davor(Stift s) {
    // Links eine Kiste für alles, was zu viel ist, rechts ein Korb mit Spänen und Holz.
    for (final (o, links) in [(_meine, true), (_seine, false)]) {
      s.hauch(o + const Offset(0, 4), 13, const Color(0x99000000));
      if (links) {
        s.koerper(eckPfad(o + const Offset(0, -2), 21, 9, 0.6), const Color(0xFF1A1210), h: 0);
      } else {
        s.koerper(ovalPfad(o + const Offset(0, -4), 21, 7), const Color(0xFF2E1C10), h: 0);
      }
    }
  }

  /// Die Vorderseite von Kiste und Korb liegt über dem, was darin ist.
  void _randVorn(Stift s) {
    final o = _meine, k = _seine;
    maleHolz(s, eckPfad(o + const Offset(0, 4.6), 22, 5, 0.4), const Color(0xFF6E4A2C), h: 0.8);
    maleHolz(s, eckPfad(o + const Offset(0, 9.4), 22, 4.4, 0.4), const Color(0xFF64422A), h: 0.6);
    for (final x in const [-9.6, 9.6]) {
      s
        ..metall(eckPfad(o + Offset(x, 6.8), 2.2, 10, 0.4), Feuerklappe._eisen, h: 0.5)
        ..metall(kreisPfad(o + Offset(x, 4.4), 0.5), Feuerklappe._messing, h: 0.2)
        ..metall(kreisPfad(o + Offset(x, 9.4), 0.5), Feuerklappe._messing, h: 0.2);
    }
    final korb = Path()
      ..moveTo(k.dx - 10.6, k.dy - 3)
      ..quadraticBezierTo(k.dx, k.dy + 2.4, k.dx + 10.6, k.dy - 3)
      ..lineTo(k.dx + 8.4, k.dy + 9)
      ..quadraticBezierTo(k.dx, k.dy + 13, k.dx - 8.4, k.dy + 9)
      ..close();
    s.koerper(korb, const Color(0xFFA9773F), h: 1, glanz: 0.2, tief: 0.34);
    s.c
      ..save()
      ..clipPath(korb);
    for (var y = 0; y < 7; y++) {
      for (var x = -6; x < 7; x++) {
        final q = Offset(k.dx + x * 2 + (y.isEven ? 0 : 1), k.dy - 2.4 + y * 2.1 + 0.02 * (12 - x * x));
        s.koerper(eckPfad(q, 1.9, 1.5, 0.6), y.isEven ? const Color(0xFFB9854A) : const Color(0xFF94652F), h: 0.1, glanz: 0.18, tief: 0.24);
      }
    }
    s.c.restore();
    s.strang(Path()..moveTo(k.dx - 10.8, k.dy - 3)..quadraticBezierTo(k.dx, k.dy + 2.4, k.dx + 10.8, k.dy - 3), const Color(0xFFC08C4E), 1.5);
  }

  /// Eine Fuhre: ein paar Brocken, und daran sieht man, von wem sie ist.
  void _fuhre(Stift s, int i, Offset o) {
    final z = Stift(s.c, 931 + i);
    if (i == 2) {
      // Zwölf Stück, abgezählt, auf einem Bogen Papier mit einer Linie darunter.
      z.papier(eckPfad(o, 11.4, 9, 0.2), const Color(0xFFE9DFC6), h: 0.4);
      for (var n = 0; n < 12; n++) {
        _kohle(z, o + Offset(-3.9 + (n % 4) * 2.6, -2.7 + (n ~/ 4) * 2.3), 1.12);
      }
      z
        ..strich(o + const Offset(-4.8, 3.6), o + const Offset(4.8, 3.6), const Color(0xFF5B3F8C), 0.2)
        ..strich(o + const Offset(-4.8, 4), o + const Offset(4.8, 4), const Color(0xFF5B3F8C), 0.2);
      return;
    }
    for (final (x, y, r) in const [(-3.6, 1.6, 2.6), (3.4, 1.8, 2.5), (-0.2, 2.6, 2.7), (-2.0, -1.8, 2.7), (2.2, -1.6, 2.8)]) {
      _kohle(z, o + Offset(x, y), r);
    }
    switch (i) {
      case 0:
        // Eine rote Schleife. Gute Besserung.
        const rot = Color(0xFFC8303A);
        z
          ..strang(Path()..moveTo(o.dx - 5.4, o.dy + 0.6)..quadraticBezierTo(o.dx, o.dy - 1.6, o.dx + 5.4, o.dy + 0.4), rot, 1)
          ..koerper(Path()..moveTo(o.dx, o.dy - 0.8)..cubicTo(o.dx - 2, o.dy - 5.4, o.dx - 6, o.dy - 3.4, o.dx, o.dy - 0.8)..close(), rot, h: 0.4, glanz: 0.3)
          ..koerper(Path()..moveTo(o.dx, o.dy - 0.8)..cubicTo(o.dx + 2, o.dy - 5.4, o.dx + 6, o.dy - 3.4, o.dx, o.dy - 0.8)..close(), rot, h: 0.4, glanz: 0.3)
          ..strang(Path()..moveTo(o.dx, o.dy - 0.6)..quadraticBezierTo(o.dx - 1.4, o.dy + 2, o.dx - 2.6, o.dy + 3.2), rot, 0.8)
          ..strang(Path()..moveTo(o.dx, o.dy - 0.6)..quadraticBezierTo(o.dx + 1.2, o.dy + 2.2, o.dx + 2.8, o.dy + 2.8), rot, 0.8)
          ..koerper(kreisPfad(o + const Offset(0, -0.8), 0.8), ton(rot, -0.12), h: 0.3, glanz: 0.3);
      case 1:
        // Eine Rose, auf Kohle gemalt.
        final q = o + const Offset(0, -0.6);
        for (var b = 0; b < 5; b++) {
          final d = Offset.fromDirection(b * math.pi * 0.4 - 1.5);
          z.koerper(ovalPfad(q + d * 1.4, 2.1, 1.8), const Color(0xFFE58AA6), h: 0.06, glanz: 0.2);
        }
        z
          ..koerper(kreisPfad(q, 1), const Color(0xFFCB5478), h: 0.06, glanz: 0.2)
          ..koerper(gedreht(eckPfad(Offset.zero, 2.6, 1.1, 0.5), 0.6, q + const Offset(2.7, 1.9)), const Color(0xFF6E9A5C), h: 0.05)
          ..koerper(gedreht(eckPfad(Offset.zero, 2.6, 1.1, 0.5), 2.5, q + const Offset(-2.7, 1.9)), const Color(0xFF6E9A5C), h: 0.05);
      case _:
        // Eine Ansichtskarte mit einem Turm darauf.
        s.c
          ..save()
          ..translate(o.dx, o.dy - 1.2)
          ..rotate(-0.16);
        z
          ..papier(eckPfad(Offset.zero, 9.4, 6.4, 0.2), const Color(0xFFF1E6CC), h: 0.5)
          ..koerper(eckPfad(const Offset(-1.8, 0), 4.4, 5.2, 0.1), const Color(0xFF9CC0D2), h: 0, glanz: 0.1)
          ..linie(Path()..moveTo(-3.4, 2.3)..quadraticBezierTo(-2, 0.6, -1.8, -2.2)..quadraticBezierTo(-1.6, 0.6, -0.2, 2.3)..moveTo(-2.7, 0.9)..lineTo(-0.9, 0.9)..moveTo(-2.2, -0.5)..lineTo(-1.4, -0.5), const Color(0xFF54453A), 0.34)
          ..schrift(const Rect.fromLTRB(1, -1.6, 4, 1.8), 4, const Color(0xAA3A3250));
        s.c.restore();
    }
  }

  void _scheit(Stift s, Offset o, double w, {required bool brennt}) {
    s.c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    s
      ..koerper(eckPfad(Offset.zero, 13, 3.6, 1.2), const Color(0xFF7A5230), h: 0.7, glanz: 0.2, tief: 0.4)
      ..koerper(ovalPfad(const Offset(6, 0), 2.2, 3.5), const Color(0xFFD9B27C), h: 0.1, glanz: 0.1)
      ..linie(ovalPfad(const Offset(6, 0), 1.2, 2), const Color(0x887A5230), 0.2)
      ..linie(Path()..moveTo(-5, -0.8)..quadraticBezierTo(0, -0.2, 4, -0.9)..moveTo(-4.4, 0.9)..quadraticBezierTo(-1, 0.5, 3.6, 1), const Color(0x66301C0C), 0.24);
    if (brennt) s.linie(Path()..moveTo(-6, 1.5)..lineTo(4.6, 1.6), const Color(0xAAFF9A3C), 0.6);
    s.c.restore();
  }

  void _spaene(Stift s, Offset o, {required bool brennt}) {
    final z = Stift(s.c, 941);
    for (var i = 0; i < 16; i++) {
      final q = o + Offset(z.z.zwischen(-6, 6), z.z.zwischen(-1.4, 1.4)), w = z.z.zwischen(0, 3), r = z.z.zwischen(1, 1.9);
      z.linie(Path()..addArc(Rect.fromCenter(center: q, width: r * 2, height: r * 1.3), w, 4), Color.lerp(const Color(0xFFE2BE86), const Color(0xFFFFB040), brennt ? 0.7 : 0.0)!, 0.5);
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 943), r = _loch, k = _kraft(spiel), t = l.ruhig ? 1.3 : l.t, glimmt = _glimmt(spiel) > 0, auf = spiel.wert('klappe');
    final fort = [for (var i = 1; i <= _fuhren; i++) spiel.wert('fuhre$i') >= 1], leer = fort.every((x) => x), asche = spiel.wert('ruettel') < 0.99;
    if (glimmt) {
      _maleFeuer(c, s, k, t);
    }
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)));
    if (!glimmt) {
      // Hinten ist es schwarz. Unten liegt der Rost, und darauf grau, was von der Nacht übrig ist.
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF0B0A0E), Color(0xFF1E1A1C)]));
      for (var x = r.left + 1.6; x < r.right; x += 2.9) {
        s.metall(eckPfad(Offset(x, r.bottom - 1.2), 1.3, 3, 0.4), const Color(0xFF5A5654), h: 0.3);
      }
      if (asche) {
        final z = Stift(c, 945);
        for (var i = 0; i < 26; i++) {
          z.koerper(z.klecks(Offset(z.z.zwischen(r.left, r.right), r.bottom - z.z.zwischen(0.4, 3.4)), z.z.zwischen(1.2, 2.4), z.z.zwischen(0.7, 1.3), ecken: 8), ton(const Color(0xFF8E8884), z.z.zwischen(-0.3, 0.2)), h: 0.2, glanz: 0.1);
        }
      }
    }
    // Die acht Schaufeln, die einer nach dem anderen dazugelegt hat.
    if (!leer) {
      final z = Stift(c, 947), hoehe = r.height * (0.98 - 0.22 * fort.where((x) => x).length);
      for (var i = 0; i < 120; i++) {
        final q = Offset(z.z.zwischen(r.left - 1, r.right + 1), r.bottom - z.z.zwischen(0, 1) * hoehe), g = z.z.zwischen(1.7, 2.9);
        _kohle(z, q, g);
      }
    }
    for (var i = _fuhren - 1; i >= 0; i--) {
      if (!fort[i] && l.frei['fuhre${i + 1}'] == null) _fuhre(s, i, _inne(i));
    }
    if (spiel.wert('spaene') >= 1) _spaene(s, _glut + const Offset(0, -0.5), brennt: glimmt);
    if (spiel.wert('scheit1') >= 1) _scheit(s, _glut + const Offset(-3.6, -2.4), 0.16, brennt: glimmt);
    if (spiel.wert('scheit2') >= 1) _scheit(s, _glut + const Offset(3.4, -3.6), -0.22, brennt: glimmt);
    if (glimmt) {
      // Vor dem Holz züngelt es auch.
      for (var i = 0; i < 6; i++) {
        final x = r.left + r.width * (i + 0.7) / 6.6, h = (2.6 + 5 * k) * (0.8 + 0.2 * math.sin(t * (6 + i) + i * 2)), n = 0.9 * math.sin(t * 3.4 + i * 1.9);
        c.drawPath(
          Path()
            ..moveTo(x - 1.3, r.bottom + 0.6)
            ..quadraticBezierTo(x - 1.6, r.bottom - h * 0.5, x + n, r.bottom - h)
            ..quadraticBezierTo(x + 1.7, r.bottom - h * 0.5, x + 1.3, r.bottom + 0.6)
            ..close(),
          Paint()..color = i.isEven ? const Color(0xDDFFC24A) : const Color(0xCCF58A24),
        );
      }
      if (spiel.wert('kohle') >= 1) {
        final z = Stift(c, 949);
        for (var i = 0; i < 9; i++) {
          _kohle(z, Offset(_glut.dx - 6 + i * 1.5, r.bottom - 1.4 - z.z.zwischen(0, 1.6)), z.z.zwischen(1.2, 1.7));
        }
        c.drawRect(r, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(_glut, 16, [Color.fromRGBO(255, 110, 30, 0.5 * k), const Color(0x00FF6E1E)]));
      }
    }
    c.restore();
    // Beim Öffnen rollt einem das Zuviel entgegen.
    if (auf > 0.25) {
      final z = Stift(c, 951), f = ((auf - 0.25) / 0.75).clamp(0.0, 1.0);
      for (var i = 0; i < 9; i++) {
        final ziel = Offset(r.left + r.width * (0.1 + 0.8 * z.z.naechste()), _boden + (hoch ? z.z.zwischen(1.6, 4) : z.z.zwischen(4.5, 9))), g = z.z.zwischen(1.2, 2.1), u = (f * 1.5 - z.z.zwischen(0, 0.5)).clamp(0.0, 1.0);
        if (u > 0) _kohle(z, Offset(ziel.dx, ui.lerpDouble(r.bottom, ziel.dy, u * u)!), g);
      }
    }
    _maleAsche(c, s, spiel.wert('asche'), !asche, l);
    _maleKlappe(c, s, auf, k, l, glimmt ? 1 : 0);
    _maleUhr(s, glimmt ? k * 0.84 : -0.27, spiel, l);
    _reif(s, _uhr, hoch ? 8.0 : 7.0, 1 - k * 1.4);
    _maleZug(c, s, spiel, l);
    _maleRuettel(c, s, l, spiel);
    // Die Kiste wird voll, der Korb wird leer.
    final voll = fort.where((x) => x).length;
    if (voll > 0) {
      final z = Stift(c, 953);
      for (var i = 0; i < voll * 9; i++) {
        _kohle(z, _meine + Offset(z.z.zwischen(-9, 9), 3 - z.z.zwischen(0, 1) * (2 + voll * 2.1)), z.z.zwischen(1.4, 2.3));
      }
      for (var i = 0; i < _fuhren; i++) {
        if (fort[i]) {
          c
            ..save()
            ..translate(_meine.dx + const [-6.0, 6.2, 0.4, -1.0][i], _meine.dy + const [-2.6, -3.0, -3.6, -7.4][i])
            ..scale(0.74);
          _fuhre(s, i, Offset.zero);
          c.restore();
        }
      }
    }
    if (spiel.wert('scheit2') < 1 && l.frei['scheit2'] == null) _scheit(s, teile['scheit2']!.ort, -0.5, brennt: false);
    if (spiel.wert('scheit1') < 1 && l.frei['scheit1'] == null) _scheit(s, teile['scheit1']!.ort, -0.9, brennt: false);
    if (spiel.wert('spaene') < 1 && l.frei['spaene'] == null) _spaene(s, teile['spaene']!.ort + const Offset(0, 2), brennt: false);
    _randVorn(s);
    if (spiel.wert('streichholz') < 1) {
      final o = wo('streichholz', spiel, l), an = l.frei['streichholz'] != null;
      s.koerper(gedreht(eckPfad(Offset.zero, 6, 3.6, 0.3), 0.2, teile['streichholz']!.ort + const Offset(5, 1.6)), const Color(0xFFB8873C), h: 0.5, glanz: 0.2);
      s
        ..strich(o + const Offset(-3, 1.8), o + const Offset(2, -1.2), const Color(0xFFE6CFA0), 0.6)
        ..koerper(ovalPfad(o + const Offset(2.3, -1.4), 1.3, 1), const Color(0xFFB0382A), h: 0.1, glanz: 0.3);
      if (an) {
        s
          ..hauch(o + const Offset(2.6, -3), 6, const Color(0x66FFB040))
          ..koerper(Path()..moveTo(o.dx + 1.5, o.dy - 1.4)..quadraticBezierTo(o.dx + 1.2, o.dy - 3.8, o.dx + 2.6 + 0.3 * math.sin(t * 9), o.dy - 6)..quadraticBezierTo(o.dx + 4, o.dy - 3.6, o.dx + 3.2, o.dy - 1.4)..close(), const Color(0xFFFFC24A), h: 0, glanz: 0.5);
      }
    }
    // Was gerade getragen wird.
    for (var i = 0; i < _fuhren; i++) {
      if (l.frei['fuhre${i + 1}'] != null) _fuhre(s, i, wo('fuhre${i + 1}', spiel, l));
    }
    if (l.frei['spaene'] != null) _spaene(s, wo('spaene', spiel, l), brennt: false);
    if (l.frei['scheit1'] != null) _scheit(s, wo('scheit1', spiel, l), -0.4, brennt: false);
    if (l.frei['scheit2'] != null) _scheit(s, wo('scheit2', spiel, l), -0.3, brennt: false);
    if (glimmt && spiel.wert('kohle') < 1) {
      final frei = l.frei['kohle'] != null;
      _schaufel(c, s, frei ? wo('kohle', spiel, l) : _meine + const Offset(4, -11), frei ? 0 : (hoch ? -0.5 : -0.35), voll: frei, links: true);
    }
  }

  /// Der Aschekasten unter der Klappe.
  void _maleAsche(Canvas c, Stift s, double w, bool voll, Maschinenlage l) {
    final o = _lade + Offset(0, (hoch ? 9 : 7) * w), b = hoch ? 20.0 : 19.0;
    if (w > 0.02) {
      final oben = _lade.dy - 2.4;
      s.koerper(Path()..addRect(Rect.fromLTRB(o.dx - b / 2, oben, o.dx + b / 2, o.dy)), const Color(0xFF17120F), h: 0.8);
      if (voll) {
        final z = Stift(c, 957);
        c
          ..save()
          ..clipRect(Rect.fromLTRB(o.dx - b / 2 + 0.6, oben, o.dx + b / 2 - 0.6, o.dy));
        for (var i = 0; i < 40; i++) {
          z.koerper(z.klecks(Offset(o.dx + z.z.zwischen(-b / 2, b / 2), z.z.zwischen(oben + 1, o.dy)), z.z.zwischen(1, 2), z.z.zwischen(0.6, 1.1), ecken: 8), ton(const Color(0xFFA39C96), z.z.zwischen(-0.24, 0.2)), h: 0.1, glanz: 0.08);
        }
        c.restore();
      }
    }
    final q = o + Offset(0.3 * math.sin(l.t * 40) * (l.wackelt['asche'] ?? 0), 0);
    s
      ..koerper(eckPfad(q, b, 5, 0.6), ton(Feuerklappe._eisen, 0.1), h: 0.9, glanz: 0.24)
      ..metall(eckPfad(q + const Offset(0, 0.2), 6, 1.4, 0.7), Feuerklappe._messing, h: 0.8);
  }

  /// Der Hebel, mit dem man den Rost rüttelt.
  void _maleRuettel(Canvas c, Stift s, Maschinenlage l, MaschinenSpiel spiel) {
    final o = teile['ruettel']!.ort, w = (l.winkel['ruettel'] ?? 0);
    s.metall(kreisPfad(o, 2.2), Feuerklappe._eisen, h: 0.4);
    maleKurbel(c, o, w + 0.6, 4.4);
  }

  /// Reif am Rand, solange es kalt ist.
  void _reif(Stift s, Offset o, double r, double viel) {
    if (viel <= 0) return;
    final z = Stift(s.c, 959), f = viel.clamp(0.0, 1.0);
    for (var i = 0; i < 90; i++) {
      final w = z.z.zwischen(0, math.pi * 2), d = r * (1.02 - 0.34 * z.z.naechste() * z.z.naechste());
      z.kreis(o + Offset.fromDirection(w, d), z.z.zwischen(0.14, 0.5), Color.fromRGBO(232, 242, 255, 0.55 * f));
    }
    for (var i = 0; i < 70; i++) {
      final q = Offset(z.z.zwischen(_loch.left - 14, _loch.right + 14), _loch.top - 5.6 - z.z.zwischen(-1.4, 2.4));
      z.kreis(q, z.z.zwischen(0.16, 0.5), Color.fromRGBO(226, 238, 255, 0.4 * f));
    }
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final k = _kraft(spiel), t = l.ruhig ? 1.0 : 0.94 + 0.06 * math.sin(l.t * 8) * math.sin(l.t * 2.7), o = ecke + _glut * m;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(ecke + (_loch.center) * m, 74 * m, [Color.fromRGBO(120, 160, 220, 0.1 * (1 - k)), Color.fromRGBO(12, 14, 30, 0.52 - 0.14 * k)], const [0.1, 1]));
    if (k > 0) {
      c.drawCircle(o, 58 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 58 * m, [Color.fromRGBO(255, 130, 50, 0.34 * k * t), const Color(0x00FF8232)]));
    }
  }
}
