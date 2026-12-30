import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Ein Schokoladennikolaus mit zwei langen Hasenohren und ein Bogen rotes Papier. Falten, schneiden, Stern darauf,
/// und dann ist die Mütze hoch genug für beide Ohren. Fast.
class Nikolausmuetze extends Maschinenbild {
  Nikolausmuetze(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  /// Wo der Nikolaus steht (Mitte seiner Stirn) und wo gebastelt wird.
  Offset get _kopf => hoch ? const Offset(25, 24) : const Offset(80, 28);
  Offset get _tisch => hoch ? const Offset(22, 68) : const Offset(30, 31);
  static const _papier = Size(26, 27), _hut = Offset(0, 14.2);

  @override
  late final teile = {
    'falz': Maschinenteil(_tisch + Offset(_papier.width / 2 - 1.5, 0), weg: Offset(-_papier.width + 3, 0), griff: 7),
    'schere': Maschinenteil(_tisch + const Offset(-10.5, 10), weg: const Offset(9.6, -23.5), griff: 7),
    'stern': Maschinenteil(_tisch + (hoch ? const Offset(20, -9) : const Offset(20, 14)), weg: hoch ? const Offset(-20, 11) : const Offset(-20, -12), griff: 6, naehe: 6),
    'fest': Maschinenteil(_tisch + const Offset(0, 2), griff: 7),
    'muetze': Maschinenteil(_tisch, weg: _kopf - _hut - _tisch, griff: 11, naehe: 9),
    'ohr': Maschinenteil(_kopf + const Offset(11, -15), griff: 6.5),
    'schwanz': Maschinenteil(_kopf + const Offset(9.4, 24), griff: 5),
  };

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil == 'schwanz') return true;
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    return i >= 0 && (i <= s.stand || teil == 'stern') && (teil != 'stern' || s.wert('stern') < 1);
  }

  @override
  String klang(String teil) => switch (teil) {
    'falz' => 'zettel',
    'schere' => 'regung_schere',
    'stern' => 'karte',
    'fest' => 'hand_streichen',
    'muetze' => 'hand_tuch',
    _ => 'hand_teig',
  };

  @override
  String antwort(String teil) => 'stiftfall';

  static const _rot = Color(0xFFC0313B), _weiss = Color(0xFFF7F1E6), _gold = Color(0xFFE2B34A), _schoko = Color(0xFF5A3320);

  /// Die Bischofsmütze um den Nullpunkt: unten gerade, oben spitz.
  static final _form = Path()
    ..moveTo(-9.6, 11)
    ..quadraticBezierTo(-12.4, 0, -8.4, -7)
    ..quadraticBezierTo(-4.6, -12, 0, -16)
    ..quadraticBezierTo(4.6, -12, 8.4, -7)
    ..quadraticBezierTo(12.4, 0, 9.6, 11)
    ..quadraticBezierTo(0, 9, -9.6, 11)
    ..close();

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 921), z = s.z;
    // Hinten kalte Kacheln mit Eisblumen, vorn das Brett.
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(alles.topCenter, alles.bottomCenter, const [Color(0xFF9DB4C2), Color(0xFF6E8798)]));
    for (var y = alles.top; y < alles.bottom; y += 9) {
      for (var x = alles.left; x < alles.right; x += 9) {
        s.koerper(eckPfad(Offset(x + 4.5, y + 4.5), 8.5, 8.5, 0.5), Color.lerp(const Color(0xFFB9CBD6), const Color(0xFF9FB5C3), z.naechste())!, h: 0.1, glanz: 0.22, tief: 0.08, kante: 0.1);
      }
    }
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom * 0.5)), r = z.zwischen(0.8, 2.6), w = z.zwischen(0, 1);
      for (var k = 0; k < 6; k++) {
        s.strich(o, o + Offset.fromDirection(w + k * math.pi / 3, r), const Color(0x77F4FAFF), 0.16);
      }
    }
    final brett = _kopf.dy + 27, holz = const Color(0xFFA8794C);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left, brett, alles.right, alles.bottom)), holz, h: 0);
    c.drawRect(Rect.fromLTWH(alles.left, brett, alles.width, 0.4), Paint()..color = const Color(0x99FFF0D0));
    if (!hoch) {
      // Quer liegt der Bogen auf einem Tablett neben dem Regal.
      final r = Rect.fromCenter(center: _tisch, width: 56, height: 50);
      s.schatten(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(3))), h: 1.6, staerke: 0.8);
      maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(3))), const Color(0xFFC79A66), h: 1);
      s.linie(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(1.4), const Radius.circular(2))), const Color(0x55402410), 0.4);
    }
    // Die anderen warten in der Reihe, alle mit Ohren.
    for (final (x, k) in hoch ? const [(6.0, 0.5), (44.0, 0.5)] : const [(63.0, 0.52), (97.5, 0.52), (109.0, 0.52)]) {
      final h = Offset(x, brett - 24.6 * k);
      _ohren(s, h, k, 1, 0);
      _figur(s, h, k);
    }
    // Schnipsel, Garn und ein Töpfchen Leim.
    final l = _tisch + (hoch ? const Offset(20, 9) : const Offset(-21, -16));
    s
      ..koerper(kreisPfad(l, 4), const Color(0xFFE9E2D2), h: 1, glanz: 0.25)
      ..koerper(kreisPfad(l, 3), const Color(0xFFF6EFD9), h: 0, glanz: 0.2, tief: -0.1);
    for (var i = 0; i < 14; i++) {
      final o = _tisch + Offset(z.zwischen(-24, 24), z.zwischen(15, 21));
      s.koerper(gedreht(vieleck(const [Offset(-1, -0.4), Offset(0.8, -0.6), Offset(0.3, 0.7)]), z.zwischen(0, 6), o), i % 3 == 0 ? _gold : _rot, h: 0.15);
    }
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(Offset.lerp(_kopf, _tisch, 0.5)!, alles.longestSide * 0.7, const [Color(0x18FFE2B0), Color(0x20102030), Color(0xB0060C14)], const [0, 0.55, 1]));
  }

  /// Zwei Hasenohren über der Stirn bei [o]. [frei] sagt, wie viel vom rechten noch zu sehen ist.
  void _ohren(Stift s, Offset o, double k, double frei, double knick) {
    for (final links in const [true, false]) {
      final d = links ? -1.0 : 1.0, h = links ? 1.0 : frei;
      if (h <= 0.02) continue;
      final p = Path()
        ..moveTo(d * 1.2, 1)
        ..cubicTo(d * 1.6, -8, d * 2.6, -17, d * 4.6, -18.4)
        ..cubicTo(d * 7.6, -18, d * 7.4, -7, d * 5.6, 1)
        ..close();
      final m = Path()
        ..moveTo(d * 2.7, -2)
        ..cubicTo(d * 3, -8, d * 3.8, -14, d * 4.8, -15.6)
        ..cubicTo(d * 6, -14, d * 5.6, -7, d * 4.6, -2)
        ..close();
      s.c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(k, k * h)
        ..rotate(links ? 0 : knick);
      s
        ..koerper(p, _schoko, h: 0.7, glanz: 0.5, tief: 0.35)
        ..koerper(m, const Color(0xFFE3A9A0), h: 0, glanz: 0.12, tief: 0.2, kante: 0);
      s.c.restore();
    }
  }

  void _figur(Stift s, Offset o, double k) {
    s.c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    s
      // Der Hase hat auch hinten etwas dagelassen.
      ..koerper(kreisPfad(const Offset(10, 18), 2.4), const Color(0xFFF3ECE0), h: 0.5)
      ..koerper(
        Path()
          ..moveTo(-6.6, 6)
          ..cubicTo(-11.6, 10, -12, 20, -11, 26)
          ..lineTo(11, 26)
          ..cubicTo(12, 20, 11.6, 10, 6.6, 6)
          ..close(),
        _rot,
        h: 1.2,
        glanz: 0.5,
        tief: 0.35,
      )
      ..koerper(Path()..moveTo(-11.2, 23.4)..quadraticBezierTo(0, 25.4, 11.2, 23.4)..lineTo(11, 26.4)..quadraticBezierTo(0, 28, -11, 26.4)..close(), _weiss, h: 0.3)
      ..koerper(ovalPfad(const Offset(0, 1.6), 16, 14.4), _schoko, h: 1, glanz: 0.45, tief: 0.32)
      ..koerper(ovalPfad(const Offset(0, 1.8), 12.4, 10), const Color(0xFFF0C9A4), h: 0, glanz: 0.12, tief: 0.12, kante: 0);
    final bart = Path()
      ..moveTo(-6.8, 2.4)
      ..cubicTo(-9, 9, -5, 16, 0, 18)
      ..cubicTo(5, 16, 9, 9, 6.8, 2.4)
      ..quadraticBezierTo(3.6, 5.4, 0, 4.2)
      ..quadraticBezierTo(-3.6, 5.4, -6.8, 2.4)
      ..close();
    s.koerper(bart, _weiss, h: 0.5, glanz: 0.2, tief: 0.18);
    for (final x in const [-4.2, -1.6, 1.4, 4.0]) {
      s.linie(Path()..moveTo(x, 6.4)..quadraticBezierTo(x * 1.2, 10, x * 0.5, 14.4), const Color(0x55A99C88), 0.3);
    }
    for (final x in const [-2.6, 2.6]) {
      s
        ..kreis(Offset(x, -0.2), 0.72, const Color(0xFF2A1A12))
        ..kreis(Offset(x - 0.22, -0.45), 0.22, const Color(0xE6FFFFFF))
        ..hauch(Offset(x * 1.7, 2.2), 1.6, const Color(0x55E0605A));
    }
    s
      ..kreis(const Offset(0, 1.7), 0.95, const Color(0xFFE79A86))
      ..linie(Path()..moveTo(-1.8, 5.4)..quadraticBezierTo(0, 6.8, 1.8, 5.4), const Color(0xFF8A4A3A), 0.4);
    for (var i = 0; i < 3; i++) {
      s.metall(kreisPfad(Offset(0, 19.4 + i * 2.1), 0.62), _gold, h: 0.2);
    }
    s.c.restore();
  }

  void _stern(Stift s, Offset o, double r) => s.metall(vieleck([for (var i = 0; i < 10; i++) o + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? r : r * 0.44)]), _gold, h: 0.35);

  void _maleMuetze(Stift s, Offset o, {required bool stern, double h = 0.5}) {
    s.c
      ..save()
      ..translate(o.dx, o.dy);
    s.papier(_form, _rot, h: h, fasern: 20);
    s
      ..linie(Path()..moveTo(-9.6, 9.4)..quadraticBezierTo(0, 7.4, 9.6, 9.4), _gold, 1.1)
      ..linie(Path()..moveTo(0, -14)..lineTo(0, 7.6), const Color(0x44700E18), 0.35);
    if (stern) _stern(s, const Offset(0, 1), 4.4);
    s.c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 922), oben = spiel.wert('muetze') >= 1, ohr = spiel.wert('ohr');
    double w(String t) => spiel.wert(t);
    final wippt = l.ruhig ? 0.0 : 0.05 * math.sin(l.t * 2.1);
    if (!oben) _ohren(s, _kopf - const Offset(0, 3), 1, 1, wippt + 0.1 * math.sin(l.t * 40) * (l.wackelt['schwanz'] ?? 0));
    _figur(s, _kopf, 1);
    if (oben) {
      if (ohr < 1) {
        // Eins schaut noch heraus und winkt.
        c
          ..save()
          ..translate(_kopf.dx + 8.4, _kopf.dy - 8.4)
          ..rotate(0.62 + wippt * 3 + (l.runde < 0.25 ? 0.25 : 0))
          ..scale(1.25, 1.4 - ohr * 0.9);
        s
          ..koerper(Path()..moveTo(-1.6, 1)..cubicTo(-2, -6, -1.6, -11, 0, -12)..cubicTo(2.6, -11, 2.4, -5, 1.8, 1)..close(), _schoko, h: 0.7, glanz: 0.5, tief: 0.35)
          ..koerper(Path()..moveTo(-0.6, -1.6)..cubicTo(-0.8, -6, -0.4, -9, 0.2, -9.8)..cubicTo(1.3, -9, 1.2, -5, 0.8, -1.6)..close(), const Color(0xFFE3A9A0), h: 0, kante: 0);
        c.restore();
      }
      _maleMuetze(s, _kopf - _hut, stern: true, h: 0.7);
    } else {
      _werkstueck(c, s, spiel, l);
    }
    // Der Stern wartet daneben, bis er dran ist.
    if (w('stern') < 1) _stern(s, wo('stern', spiel, l), 4.4);
    if (w('schere') < 1) _schere(c, s, spiel, l);
    if (spiel.geschafft && !l.ruhig) s.hauch(_kopf, 22, Color.fromRGBO(255, 226, 170, 0.16 * (0.5 + 0.5 * math.sin(l.t * 2.4)) * math.min(1, spiel.vorbei)));
  }

  /// Was auf dem Tisch liegt: der Bogen, halb gefaltet, halb geschnitten oder fertig.
  void _werkstueck(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l) {
    final falz = spiel.wert('falz'), schnitt = spiel.wert('schere'), o = spiel.wert('schere') >= 1 ? wo('muetze', spiel, l) : _tisch, b = _papier.width / 2, h = _papier.height / 2 + 1.6;
    if (schnitt >= 1) {
      _maleMuetze(s, o + Offset(0.5 * math.sin(l.t * 40) * (l.wackelt['muetze'] ?? 0), 0), stern: spiel.wert('stern') >= 1, h: l.hand == 'muetze' ? 1.6 : 0.5);
      if (spiel.gedrueckt && spiel.jetzt?.teil == 'fest') s.hauch(_tisch + const Offset(0, 1), 8, const Color(0x55FFE9B0));
      return;
    }
    s.papier(Path()..addRect(Rect.fromLTRB(o.dx - b, o.dy - h - 2, o.dx, o.dy + h - 2)), _rot, h: 0.4, fasern: 40);
    // Die rechte Hälfte klappt herüber und wird dabei schmal.
    final x = b * math.cos(falz * math.pi), hebt = math.sin(falz * math.pi) * 3;
    s.papier(vieleck([o + Offset(0, -h - 2), o + Offset(x, -h - 2 - hebt), o + Offset(x, h - 2 - hebt), o + Offset(0, h - 2)]), falz > 0.5 ? ton(_rot, 0.16) : _rot, h: 0.4 + hebt * 0.5, fasern: 40);
    s.linie(Path()..moveTo(o.dx, o.dy - h - 2)..lineTo(o.dx, o.dy + h - 2), const Color(0x88700E18), 0.3);
    if (falz < 1) return;
    // Eine Bleistiftlinie zeigt, wo die Schere entlangmuss. Was hinter ihr liegt, fällt ab.
    final linie = Path()..moveTo(o.dx - 9.6, o.dy + 11)..quadraticBezierTo(o.dx - 12.4, o.dy, o.dx - 8.4, o.dy - 7)..quadraticBezierTo(o.dx - 4.6, o.dy - 12, o.dx, o.dy - 16);
    final m = linie.computeMetrics().first;
    for (var i = 0.0; i < m.length; i += 1.6) {
      c.drawPath(m.extractPath(i, i + 0.9), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0xCCFFE9D6));
    }
    if (schnitt > 0) c.drawPath(m.extractPath(0, m.length * schnitt), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0xFF4A0A12));
  }

  void _schere(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l) {
    final dran = spiel.jetzt?.teil == 'schere', w = spiel.wert('schere');
    final o = dran ? wo('schere', spiel, l) + Offset(-2.6 * math.sin(w * math.pi), 0) : _tisch + (hoch ? const Offset(-12, 17) : const Offset(-20, 13));
    final auf = dran && !l.ruhig ? 0.18 + 0.14 * math.sin((w * 9 + l.t * (spiel.fasst == 'schere' ? 5 : 0)) * 2) : 0.2;
    c
      ..save()
      ..translate(o.dx + 0.5 * math.sin(l.t * 40) * (l.wackelt['schere'] ?? 0), o.dy)
      ..rotate(dran ? -1.15 : 0.5);
    for (final d in const [-1.0, 1.0]) {
      c
        ..save()
        ..rotate(auf * d);
      s
        ..metall(vieleck([const Offset(9, 0), Offset(0, -0.9 * d), Offset(-3, -0.8 * d), Offset(-3, 0.6 * d), Offset(0, 0.8 * d)]), const Color(0xFFC3C9CE), h: 0.6)
        ..strang(Path()..addOval(Rect.fromCenter(center: Offset(-6.4, 1.5 * d), width: 6, height: 3.8)), const Color(0xFF2E3338), 0.9, h: 0.6);
      c.restore();
    }
    s.metall(kreisPfad(Offset.zero, 0.6), const Color(0xFFE2B34A), h: 0.2);
    c.restore();
  }
}
