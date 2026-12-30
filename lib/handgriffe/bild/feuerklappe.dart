import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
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
  late final teile = {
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
    _haufen(s, _meine, 13);
    _haufen(s, _seine, 13);
  }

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
    _maleKlappe(c, s, spiel.wert('klappe'), k, l);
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
  void _maleKlappe(Canvas c, Stift s, double w, double k, Maschinenlage l) {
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
          ..linie(Path()..moveTo(q(0.22, v).dx, q(0.22, v).dy)..lineTo(q(0.64, v).dx, q(0.64, v).dy), Color.fromRGBO(255, 130, 50, 0.4 + 0.5 * k), 0.7);
      }
      s
        ..metall(eckPfad(q(0.86, 0.5), 2 * (1 - w), 9, 0.9), _messing, h: 1.2)
        ..metall(kreisPfad(q(0.86, 0.2), 0.8), _messing, h: 0.3)
        ..metall(kreisPfad(q(0.86, 0.8), 0.8), _messing, h: 0.3);
    } else {
      s
        ..hauch(q(0.1, 0.5), r.height * 0.5, Color.fromRGBO(255, 140, 60, 0.2 + 0.3 * k))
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
