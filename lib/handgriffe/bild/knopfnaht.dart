import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'grosserhahn.dart';
import 'maschinen.dart';
import 'stift.dart';

/// Eine Weste mit fünf Knöpfen und einer Lücke. Oben fehlt einer. Man fädelt Bindfaden ein, legt den Knopf hin, näht ihn an,
/// wickelt den Faden herum, zieht fest und beißt ihn ab, denn eine Schere hat hier niemand. Dann geht die Weste zu.
class Knopfnaht extends Maschinenbild {
  Knopfnaht(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  /// Wo der Knopf hingehört, und wo er zuerst liegt.
  Offset get _ort => hoch ? const Offset(31, 27) : const Offset(53, 21);
  Offset get _knopf => hoch ? const Offset(43, 60) : const Offset(92, 44);
  Offset get _nadel => hoch ? const Offset(12, 62) : const Offset(16, 21);
  Offset get _rolle => hoch ? const Offset(12, 78) : const Offset(14, 47);
  Offset get _zug => hoch ? const Offset(7, -14) : const Offset(13, -9);
  static const _r = 6.4;

  @override
  late final teile = {
    'faden': Maschinenteil(_rolle + const Offset(8, -3), weg: _nadel + const Offset(5.6, -0.4) - _rolle - const Offset(8, -3), griff: 7, naehe: 4.5),
    'knopf': Maschinenteil(_knopf, weg: _ort - _knopf, griff: 7, naehe: 6),
    'stich': Maschinenteil(_ort + const Offset(0, 1), griff: 9),
    'wickeln': Maschinenteil(_ort, griff: 11),
    'fest': Maschinenteil(_ort + const Offset(7, -3), weg: _zug, griff: 7),
    'ab': Maschinenteil(_ort + const Offset(9, -4), griff: 7),
    'zu': Maschinenteil(_ort + Offset(hoch ? 13 : 15, 7), weg: const Offset(-11, 0), griff: 9),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'faden' => s.wert('faden') < 1,
    'knopf' => s.wert('knopf') < 1,
    'stich' => s.wert('knopf') >= 1 && s.wert('stich') < 1,
    'wickeln' => s.wert('stich') >= 1 && s.wert('wickeln') < 1,
    'fest' => s.wert('wickeln') >= 1 && s.wert('fest') < 1,
    'ab' => s.wert('fest') >= 1 && s.wert('ab') < 1,
    'zu' => s.wert('ab') >= 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) { 'faden' => 'stiftsitz', 'knopf' => 'knopf', 'stich' => 'nadelstich', 'fest' => 'faden_ab', 'ab' => 'faden_reisst', 'zu' => 'knopf', _ => 'hand_tuch' };

  @override
  String get rundenklang => 'hand_tuch';

  static const _stoff = Color(0xFF3D4A3C), _garn = Color(0xFFCDA96A);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1511), z = s.z;
    // Ein helles Hemd, und darüber die gute Weste.
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(alles.topLeft, alles.bottomRight, const [Color(0xFFD9D3C5), Color(0xFFA9A192)]));
    for (var x = alles.left; x < alles.right; x += 3.4) {
      s.strich(Offset(x, alles.top), Offset(x + 1, alles.bottom), const Color(0x22707A8A), 0.5);
    }
    for (var i = 0; i < 7; i++) {
      final y = z.zwischen(alles.top, alles.bottom);
      s.linie(Path()..moveTo(alles.left, y)..quadraticBezierTo(alles.center.dx, y + z.zwischen(-8, 8), alles.right, y + z.zwischen(-6, 6)), const Color(0x22403828), 2);
    }
    _maleTeil(c, s, alles, links: true, auf: 0);
  }

  /// Eine Seite der Weste. Links liegt unten, dort sitzen die Knöpfe. Rechts sind die Knopflöcher.
  void _maleTeil(Canvas c, Stift s, Rect alles, {required bool links, required double auf}) {
    final x = _ort.dx, p = Path();
    if (links) {
      p
        ..moveTo(alles.left - 2, alles.top - 2)
        ..lineTo(x - 18, alles.top - 2)
        ..quadraticBezierTo(x - 10, _ort.dy - 16, x + 7, _ort.dy - 9)
        ..lineTo(x + 7, alles.bottom + 2)
        ..lineTo(alles.left - 2, alles.bottom + 2)
        ..close();
    } else {
      final e = x - 7 + auf;
      p
        ..moveTo(alles.right + 2, alles.top - 2)
        ..lineTo(x + 20, alles.top - 2)
        ..quadraticBezierTo(math.max(e + 14, x + 12), _ort.dy - 16, e, _ort.dy - 9)
        ..lineTo(e + auf * 0.12, alles.bottom + 2)
        ..lineTo(alles.right + 2, alles.bottom + 2)
        ..close();
    }
    s.koerper(p, _stoff, h: links ? 1 : 1.8, glanz: 0.16, tief: 0.3);
    c
      ..save()
      ..clipPath(p);
    final z = Stift(c, links ? 1513 : 1515), b = p.getBounds();
    for (var i = -40; i < 90; i++) {
      z.strich(Offset(b.left + i * 2.2, b.top), Offset(b.left + i * 2.2 - 30, b.bottom), const Color(0x14FFFFFF), 0.5);
    }
    for (var i = 0; i < 400; i++) {
      final o = Offset(z.z.zwischen(b.left, b.right), z.z.zwischen(b.top, b.bottom));
      z.strich(o, o + const Offset(-0.5, 0.9), i.isEven ? const Color(0x22000000) : const Color(0x1AFFFFFF), 0.14);
    }
    c.restore();
    // Die Naht am Rand, immer wieder ausgebessert.
    final kante = links ? x + 5.6 : x - 5.6 + auf;
    for (var y = _ort.dy - 7; y < alles.bottom + 2; y += 1.7) {
      z.strich(Offset(kante + (links ? 0 : auf * 0.12 * (y - _ort.dy) / 40), y), Offset(kante + (links ? 0 : auf * 0.12 * (y - _ort.dy) / 40), y + 0.9), ton(_garn, -0.1), 0.24);
    }
  }

  /// Die Mitten der Knöpfe unter dem ersten.
  List<Offset> get _andere => [for (var i = 1; i < 6; i++) _ort + Offset(0, i * (hoch ? 16.5 : 17.5))];

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 1517), zu = spiel.wert('zu'), glatt = zu * zu * (3 - 2 * zu), auf = (hoch ? 21.0 : 26.0) * (1 - glatt), genaeht = spiel.wert('stich'), da = spiel.wert('knopf') >= 1;
    // Die anderen fünf, unter der rechten Seite verborgen, bis sie zugeht.
    for (final o in _andere) {
      _maleKnopf(c, s, o);
    }
    if (!da) {
      // Oben hängt nur noch ein Stück Faden.
      s
        ..hauch(_ort, 5, const Color(0x33000000))
        ..strang(Path()..moveTo(_ort.dx - 0.4, _ort.dy)..cubicTo(_ort.dx + 2, _ort.dy + 1, _ort.dx - 1, _ort.dy + 3.4, _ort.dx + 2.4, _ort.dy + 4.6), _garn, 0.5)
        ..kreis(_ort, 0.7, const Color(0xFF14180F));
    }
    if (zu < 1) {
      if (da) _maleNaehknopf(c, s, spiel, l, genaeht);
      _maleTeil(c, s, alles, links: false, auf: auf);
      _maleLoecher(s, auf);
    } else {
      _maleTeil(c, s, alles, links: false, auf: 0);
      _maleLoecher(s, 0);
      for (final o in _andere) {
        _maleKnopf(c, s, o);
      }
      _maleKnopf(c, s, _ort, neu: true);
    }
    _maleWerkzeug(c, s, spiel, l, da: da);
  }

  void _maleLoecher(Stift s, double auf) {
    for (final o in [_ort, ..._andere]) {
      final q = Offset(o.dx + (auf > 0 ? -3.2 + auf + 0.12 * auf * (o.dy - _ort.dy) / 40 : 0), o.dy);
      s
        ..linie(Path()..moveTo(q.dx - 2.6, q.dy)..lineTo(q.dx + 2.6, q.dy), ton(_garn, -0.24), 1.7)
        ..linie(Path()..moveTo(q.dx - 2.2, q.dy)..lineTo(q.dx + 2.2, q.dy), const Color(0xFF12160F), 0.8);
    }
  }

  void _maleKnopf(Canvas c, Stift s, Offset o, {bool neu = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    GrosserHahn.maleFlammenknopf(s, _r * 0.86);
    if (neu) s.hauch(const Offset(-1.6, -2), 3, const Color(0x55FFF0C0));
    c.restore();
  }

  /// Beim Nähen kippt der Knopf nach oben weg, damit man an die Öse kommt. Erst beim Festziehen legt er sich hin.
  void _maleNaehknopf(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l, double genaeht) {
    final w = spiel.wert('wickeln'), f = spiel.wert('fest'), z = 0.3 * math.sin(l.t * 30) * (l.wackelt['stich'] ?? 0), k = 1 - f * f * (3 - 2 * f);
    c
      ..save()
      ..translate(_ort.dx + z, _ort.dy);
    s
      ..hauch(const Offset(0, 2.4), 5, const Color(0x44000000))
      ..linie(kreisPfad(const Offset(0, -0.4), 1.5), const Color(0xFF8A6420), 0.9)
      ..linie(kreisPfad(const Offset(-0.1, -0.5), 1.5), const Color(0xFFE2B95C), 0.4);
    final n = genaeht >= 1 ? 4 : (genaeht * 4).round();
    for (var i = 0; i < n; i++) {
      final r = i.isEven ? -1.0 : 1.0, d = i > 1 ? 1.1 : 0.0;
      s.strang(Path()..moveTo(0, 0.4)..quadraticBezierTo(r * (1.4 + d * 0.5), 0.8, r * (2.2 + d), 3.4 - d * 0.5), _garn, 0.62, h: 0.3);
    }
    for (var i = 0; i < (w * 5).ceil(); i++) {
      s.linie(Path()..moveTo(-1.8 - i * 0.1, 1.2 + i * 0.44)..quadraticBezierTo(0, 2.2 + i * 0.44, 1.8 + i * 0.1, 1.1 + i * 0.44), i.isEven ? ton(_garn, 0.1) : ton(_garn, -0.2), 0.55);
    }
    c
      ..translate(-1.4 * k, -7.6 * k)
      ..rotate(-0.18 * k)
      ..scale(1, 1 - 0.2 * k);
    GrosserHahn.maleFlammenknopf(s, _r);
    c.restore();
  }

  void _maleWerkzeug(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l, {required bool da}) {
    final j = spiel.jetzt, ab = spiel.wert('ab') >= 1, fest = spiel.wert('fest'), drin = spiel.wert('faden') >= 1;
    _maleRolle(s, drin);
    if (!da) {
      final o = wo('knopf', spiel, l);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.4 * (1 - ((o - _knopf).distance / 20).clamp(0.0, 1.0)));
      GrosserHahn.maleFlammenknopf(s, _r);
      c.restore();
    }
    // Das Ende vom Faden, bis es im Öhr steckt.
    if (!drin) {
      final e = wo('faden', spiel, l);
      s
        ..strang(Path()..moveTo(_rolle.dx + 4, _rolle.dy - 2)..quadraticBezierTo((_rolle.dx + e.dx) / 2, math.max(_rolle.dy, e.dy) + 3, e.dx, e.dy), _garn, 0.7)
        ..koerper(kreisPfad(e, 0.8), ton(_garn, 0.2), h: 0.3);
      if (l.hand != 'faden') s.linie(kreisPfad(e, 2.4), const Color(0x66FFF0D0), 0.3);
      _maleNadel(c, s, _nadel, -0.12, null);
      return;
    }
    if (ab) return;
    // Beim Nähen steckt die Nadel im Knopf, beim Festziehen hängt sie am Faden.
    final stiche = (spiel.wert('stich') * 4).round();
    if (j?.teil == 'stich') {
      // Mal links, mal rechts neben der Öse.
      final r = stiche.isEven ? -1.0 : 1.0, q = _ort + Offset(r * 2.4, 3), t = l.ruhig ? 1.0 : (l.runde / 0.3).clamp(0.0, 1.0), d = Offset(0.86, 0.5) * (8.4 + 6 * (1 - t));
      _maleNadel(c, s, q + d, math.atan2(d.dy, d.dx), null);
      s.strang(Path()..moveTo(q.dx + d.dx + 5, q.dy + d.dy + 2.8)..cubicTo(q.dx + d.dx + 11, q.dy + d.dy + 7, _ort.dx + 22, _ort.dy + 2, _ort.dx + 0.6, _ort.dy + 0.4), _garn, 0.55);
    } else if (da) {
      final z = _ort + const Offset(7, -3) + _zug * fest;
      s.strang(Path()..moveTo(_ort.dx + 1.6 + 3 * fest, _ort.dy + 2 - 3 * fest)..quadraticBezierTo(_ort.dx + 7, _ort.dy + 5 * (1 - fest), z.dx, z.dy), _garn, 0.6);
      if (j?.teil == 'ab') {
        // Hier beißt gleich jemand zu.
        final q = _ort + const Offset(9, -4);
        s.linie(kreisPfad(q, 1.8), const Color(0x99FFF0D0), 0.3);
      }
      _maleNadel(c, s, z + const Offset(4.6, -3.4), -0.64, null);
    } else {
      _maleNadel(c, s, _nadel, -0.12, _rolle);
    }
  }

  /// Eine große Nadel, das Öhr ist rechts.
  void _maleNadel(Canvas c, Stift s, Offset o, double w, Offset? von) {
    if (von != null) s.strang(Path()..moveTo(von.dx + 4, von.dy - 2)..quadraticBezierTo(o.dx + 16, (von.dy + o.dy) / 2, o.dx + 5.6, o.dy - 0.4), _garn, 0.6);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    s
      ..metall(Path()..moveTo(-8.4, 0)..lineTo(4, -0.62)..quadraticBezierTo(7.2, -1.1, 7.4, 0)..quadraticBezierTo(7.2, 1.1, 4, 0.62)..close(), const Color(0xFFBCC2C6), h: 0.7)
      ..koerper(ovalPfad(const Offset(5.6, 0), 2.2, 0.8), const Color(0xFF20241C), h: 0);
    c.restore();
  }

  /// Die Rolle Bindfaden, die größte, die es zu kaufen gibt.
  void _maleRolle(Stift s, bool drin) {
    final o = _rolle;
    s
      ..koerper(kreisPfad(o, hoch ? 7.4 : 8.4), _garn, h: 1.8, glanz: 0.24, tief: 0.4)
      ..c.save();
    s.c.clipPath(kreisPfad(o, hoch ? 7.4 : 8.4));
    for (var i = 0; i < 13; i++) {
      final a = -9 + i * 1.5;
      s
        ..linie(Path()..moveTo(o.dx - 9, o.dy + a)..quadraticBezierTo(o.dx, o.dy + a - 5, o.dx + 9, o.dy + a + 2), ton(_garn, i.isEven ? -0.24 : 0.14), 0.36)
        ..linie(Path()..moveTo(o.dx + a, o.dy - 9)..quadraticBezierTo(o.dx + a + 5, o.dy, o.dx + a - 2, o.dy + 9), ton(_garn, i.isEven ? -0.2 : 0.16).withValues(alpha: 0.7), 0.32);
    }
    s.c.restore();
    s.papier(gedreht(eckPfad(Offset.zero, 7, 3.4), -0.2, o + const Offset(0, 1)), const Color(0xFFF1E7CC), h: 0.3, fasern: 10);
    s.schrift(Rect.fromCenter(center: o + const Offset(0, 1), width: 5, height: 2.2), 2, const Color(0xCC74401F), breite: 0.16);
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final o = ecke + _ort * m, t = l.ruhig ? 1.0 : 0.96 + 0.04 * math.sin(l.t * 5.3) * math.sin(l.t * 2.1);
    c
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, 80 * m, const [Color(0x00180E08), Color(0x99180E08)], const [0.3, 1]))
      ..drawCircle(o, 50 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 50 * m, [Color.fromRGBO(255, 180, 100, 0.2 * t), const Color(0x00FFB464)]));
  }
}
