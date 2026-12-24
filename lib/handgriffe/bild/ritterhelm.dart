import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleSchraube;
import 'maschinen.dart';
import 'stift.dart';

/// Die Rüstung im Turm, von hinten. Der älteste Gast steht mit dem Gesicht zur Wand und lässt sich nichts anmerken.
class Ritterhelm extends Maschinenbild {
  Ritterhelm(Rect frei, Size g) : super(frei, g, const Size(50, 76), const Size(106, 56));

  double get _x => hoch ? 25 : 53;
  Offset get _kragen => Offset(_x, hoch ? 42 : 32);
  Offset get _helm => _kragen - const Offset(0, 13.3);

  @override
  late final teile = {
    'schulter': Maschinenteil(_kragen + const Offset(16, 9.6), griff: 7.5),
    'riemen': Maschinenteil(_kragen + const Offset(5.6, 6), weg: const Offset(9, 3.4), griff: 6),
    'schnalle': Maschinenteil(_kragen + const Offset(-1.6, 5.6), weg: const Offset(-6.6, 3), griff: 6),
    'helm': Maschinenteil(_helm + const Offset(6, 1), weg: const Offset(-12, 0), griff: 10),
    'heben': Maschinenteil(_helm + const Offset(0, 3), weg: Offset(0, hoch ? -15 : -10), griff: 12),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => teil == 'heben' ? s.wert('helm') >= 1 : teil != 'helm' || s.wert('helm') < 1;

  @override
  String klang(String teil) => switch (teil) {
    'schulter' => 'klopfen',
    'riemen' => 'karte',
    'schnalle' => 'schalter',
    'helm' => 'riegel',
    _ => 'scheppern',
  };

  static const _stahl = Color(0xFF9AA2A9);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 531), z = s.z;
    // Der Turmgang: runde Wand, schmales Fenster, Mondlicht.
    c.drawRect(alles, Paint()..color = const Color(0xFF3A3F4C));
    for (var y = alles.top, i = 0; y < alles.bottom; y += 6, i++) {
      for (var q = alles.left - (i.isEven ? 0 : 5.4); q < alles.right; q += 10.8) {
        s.koerper(eckPfad(Offset(q + 5.4, y + 3), 10.4, 5.7, 0.8), misch(const Color(0xFF667085), const Color(0xFF4C5466), z.naechste()), h: 0, glanz: 0.12, tief: 0.2, kante: 0.18);
      }
    }
    final f = hoch ? const Offset(8.4, 13) : const Offset(18, 18), fenster = Path()
      ..addRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: f, width: 7.6, height: 20), topLeft: const Radius.circular(3.8), topRight: const Radius.circular(3.8)));
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: f, width: 10.6, height: 23), topLeft: const Radius.circular(5.3), topRight: const Radius.circular(5.3))), const Color(0xFF7A8499), h: 0.8)
      ..koerper(fenster, const Color(0xFF1B2A4E), h: 0, glanz: 0.1, tief: 0.2);
    c
      ..save()
      ..clipPath(fenster);
    s
      ..kreis(f + const Offset(0.8, -4), 2.2, const Color(0xFFF3EBCB))
      ..hauch(f + const Offset(0.8, -4), 7, const Color(0x66F3EBCB));
    for (var i = 0; i < 7; i++) {
      s.kreis(f + Offset(z.zwischen(-3.4, 3.4), z.zwischen(-8, 9)), 0.14, const Color(0xCCFFFFFF));
    }
    c.restore();
    s.strich(f + const Offset(0, -9.8), f + const Offset(0, 10), const Color(0xFF39404F), 0.5);
    // Azras Lampe wirft von rechts einen warmen Kegel.
    c.drawRect(alles, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(_helm + const Offset(6, 4), hoch ? 42 : 52, const [Color(0x66FFCF86), Color(0x22FFB860), Color(0x00000000)], const [0, 0.55, 1]));
    // Schultern und Rücken.
    final k = _kragen, unten = alles.bottom + 2;
    final ruecken = Path()
      ..moveTo(k.dx - 12, k.dy + 3)
      ..cubicTo(k.dx - 8, k.dy + 0.6, k.dx + 8, k.dy + 0.6, k.dx + 12, k.dy + 3)
      ..cubicTo(k.dx + 16, k.dy + 14, k.dx + 14, k.dy + 26, k.dx + 11, unten)
      ..lineTo(k.dx - 11, unten)
      ..cubicTo(k.dx - 14, k.dy + 26, k.dx - 16, k.dy + 14, k.dx - 12, k.dy + 3)
      ..close();
    s
      ..metall(ruecken, _stahl, h: 1.6)
      ..linie(Path()..moveTo(k.dx, k.dy + 8)..lineTo(k.dx, unten), const Color(0x66303840), 0.5)
      ..linie(Path()..moveTo(k.dx + 0.6, k.dy + 8)..lineTo(k.dx + 0.6, unten), const Color(0x55FFFFFF), 0.24);
    for (final d in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(k.dx + d * 3, k.dy + 13)..cubicTo(k.dx + d * 7, k.dy + 14, k.dx + d * 10, k.dy + 20, k.dx + d * 9, k.dy + 30), const Color(0x44303840), 0.4);
      for (var i = 2; i >= 0; i--) {
        final o = Offset(k.dx + d * (15.4 + i * 1.5), k.dy + 7.6 + i * 5.2);
        s.metall(gedreht(Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 15 - i * 1.6, height: 11.5)), d * 0.5, o), ton(_stahl, 0.04 * i), h: 1);
      }
      maleSchraube(s, Offset(k.dx + d * 13.6, k.dy + 5), 0.7);
    }
    // Der Kragen, in dem der Helm sitzt. Innen ist nichts, nur Dunkel.
    s
      ..metall(ovalPfad(k + const Offset(0, 1.4), 19, 6.4), ton(_stahl, 0.1), h: 0.8)
      ..koerper(ovalPfad(k + const Offset(0, 0.8), 15.6, 4.4), const Color(0xFF12151B), h: 0, glanz: 0, tief: 0.2);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 532), k = _kragen, gedreht90 = spiel.wert('helm'), hub = spiel.wert('heben'), t = l.ruhig ? 0.0 : l.t;
    double ruettelt(String n) => 0.5 * math.sin(l.t * 40) * (l.wackelt[n] ?? 0);
    // Klopft man, klingt er nach. Und er nickt nicht.
    final nick = 0.35 * math.exp(-l.runde * 5) * math.sin(l.runde * 40), o = _helm + Offset(ruettelt('helm') + ruettelt('heben') + nick, teile['heben']!.weg.dy * hub);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate((spiel.geschafft && !l.ruhig ? 0.03 * math.sin(t * 2) : 0) + 0.012 * ruettelt('schulter'));
    // Innen klebt der graue Umschlag. Er kommt mit heraus.
    if (hub > 0.1) _umschlag(c, Offset(0.6, 10.5 + 5 * hub));
    _topf(c, gedreht90);
    c.restore();
    // Vorn liegt der Rand des Kragens darüber.
    if (hub < 0.12) s.metall(Path()..addArc(Rect.fromCenter(center: k + const Offset(0, 1), width: 17.6, height: 5.6), 0.05, math.pi - 0.1), ton(_stahl, 0.1), h: 0.2, kante: 0);
    s.linie(Path()..addArc(Rect.fromCenter(center: k + const Offset(0, 1), width: 17.4, height: 5.4), 0, math.pi), const Color(0xFFD5DADE), 1.3);
    _riemenwerk(c, spiel, l, ruettelt);
    // Azras Hand am Lampengriff ist nicht im Bild, aber das Licht wandert.
    if (spiel.geschafft) s.hauch(k + const Offset(0, -6), 11, const Color(0x44FFE2A0));
  }

  void _riemenwerk(Canvas c, MaschinenSpiel spiel, Maschinenlage l, double Function(String) ruettelt) {
    final s = Stift(c, 533), k = _kragen, r = spiel.wert('riemen'), auf = spiel.wert('schnalle');
    const leder = Color(0xFF6E4122), messing = Color(0xFFD2A64C);
    final links = k + const Offset(-9.4, 5), sch = wo('schnalle', spiel, l) + Offset(ruettelt('schnalle'), 0), ende = wo('riemen', spiel, l) + Offset(ruettelt('riemen'), 0);
    void band(Offset a, Offset b, Offset d, double breit) {
      final p = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(d.dx, d.dy, b.dx, b.dy);
      s
        ..strang(p, leder, breit, h: 0.7, glanz: false)
        ..linie(p, const Color(0x66E8C08A), 0.16);
    }

    // Ist die Schnalle offen, hängen beide Hälften herunter.
    if (auf >= 1) {
      band(links, k + const Offset(-10.4, 13), k + const Offset(-6, 9), 2.6);
      band(k + const Offset(9.4, 5), k + const Offset(10.6, 14), k + const Offset(6.4, 10), 2.6);
      _schnalle(s, k + const Offset(-10.2, 12.6), 0.9, messing);
      return;
    }
    band(links, sch, k + const Offset(-6, 7), 2.6);
    // Das freie Ende steckt in der Schlaufe, bis man es herauszieht.
    band(sch, k + const Offset(9.4, 5), k + const Offset(5, 8), 2.6);
    band(sch + const Offset(1, 0.2), ende, Offset((sch.dx + ende.dx) / 2, math.max(sch.dy, ende.dy) + 1.4 + 2 * r), 2.1);
    if (r < 1) {
      s.koerper(gedreht(eckPfad(Offset.zero, 1.7, 3.8, 0.5), -0.1, k + const Offset(3.4, 6.4)), const Color(0xFF4A2A14), h: 0.4);
    } else {
      s.koerper(gedreht(eckPfad(Offset.zero, 1.7, 3.8, 0.5), -0.1, k + const Offset(3.4, 6.4)), const Color(0xFF4A2A14), h: 0.3);
    }
    s.koerper(gedreht(Path()..moveTo(-1.6, -1.1)..lineTo(1, -1.1)..lineTo(2, 0)..lineTo(1, 1.1)..lineTo(-1.6, 1.1)..close(), 0.3 + 0.3 * r, ende), ton(leder, 0.08), h: 0.5);
    _schnalle(s, sch, -0.05 - 0.3 * auf, messing);
  }

  void _schnalle(Stift s, Offset o, double w, Color f) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2.1, -2.3, 2.1, 2.3), const Radius.circular(0.8)))
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.2, -1.4, 1.2, 1.4), const Radius.circular(0.4)));
    s
      ..metall(gedreht(p, w, o), f, h: 0.7)
      ..metall(gedreht(eckPfad(const Offset(0.4, 0), 3.4, 0.7, 0.3), w, o), ton(f, 0.1), h: 0.2);
  }

  /// Der Helm von hinten. [dreh] ist die Vierteldrehung: Der Kamm wandert, und von der Seite kommt das Visier.
  void _topf(Canvas c, double dreh) {
    final s = Stift(c, 534), w = dreh * math.pi / 2, form = Path()
      ..moveTo(-8.6, 13.4)
      ..cubicTo(-9.4, 9, -11.8, 4, -11.6, -1)
      ..cubicTo(-11.2, -9.6, -6, -13.6, 0, -13.6)
      ..cubicTo(6, -13.6, 11.2, -9.6, 11.6, -1)
      ..cubicTo(11.8, 4, 9.4, 9, 8.6, 13.4)
      ..quadraticBezierTo(0, 16.4, -8.6, 13.4)
      ..close();
    s.metall(form, _stahl, h: 1.6);
    c
      ..save()
      ..clipPath(form);
    // Der Kamm läuft hinten herunter und rutscht beim Drehen nach links.
    final x = -math.sin(w) * 9.4, breit = 0.5 + 1.1 * math.cos(w) + 0.5;
    s
      ..metall(Path()..moveTo(x * 0.25 - breit, -14)..quadraticBezierTo(x * 1.1 - breit, 0, x - breit * 0.6, 15)..lineTo(x + breit * 0.6, 15)..quadraticBezierTo(x * 1.1 + breit, 0, x * 0.25 + breit, -14)..close(), ton(_stahl, 0.16), h: 0.5)
      ..linie(Path()..moveTo(-12, 9.4)..quadraticBezierTo(0, 12.4, 12, 9.4), const Color(0x77303840), 0.4)
      ..linie(Path()..moveTo(-12, 9.9)..quadraticBezierTo(0, 12.9, 12, 9.9), const Color(0x55FFFFFF), 0.24);
    for (var i = 0; i < 9; i++) {
      final a = -1.25 + i * 0.31 - w;
      if (math.cos(a) < 0.1) continue;
      s.metall(kreisPfad(Offset(math.sin(a) * 9.6, 11.6 + 0.9 * math.cos(a)), 0.6), const Color(0xFFD2A64C), h: 0.2);
    }
    // Der Aufkleber: eine halbe Eule. Dreht man, verschwindet sie um die Ecke.
    final e = math.sin(0.62 - w * 1.4), sicht = math.cos(0.62 - w * 1.4);
    if (sicht > 0.15) {
      c
        ..save()
        ..translate(e * 9.8, 2)
        ..scale(sicht, 1)
        ..rotate(0.1);
      s.papier(Path()..moveTo(-2.4, -3)..lineTo(1.4, -3)..lineTo(0.7, -1.6)..lineTo(1.7, -0.2)..lineTo(0.8, 1.4)..lineTo(1.5, 3)..lineTo(-2.4, 3)..close(), const Color(0xFFF3EBD6), h: 0.1, fasern: 6);
      s
        ..koerper(Path()..moveTo(-1.9, -1.6)..lineTo(-1.5, -2.5)..lineTo(-0.7, -1.9)..lineTo(0.6, -1.9)..lineTo(0.7, 2)..quadraticBezierTo(-1, 3, -1.9, 1.4)..close(), const Color(0xFF2A2C36), h: 0)
        ..kreis(const Offset(-0.9, -0.9), 0.75, const Color(0xFFF2C24A))
        ..kreis(const Offset(-0.9, -0.9), 0.34, const Color(0xFF14161C));
      c.restore();
    }
    // Von rechts kommt das Visier mit seinen Schlitzen herein.
    if (dreh > 0.02) {
      final v = 12 - 9.6 * math.sin(w);
      final p = Path()
        ..moveTo(v, -6)
        ..quadraticBezierTo(v + 5, -7, 14, -6)
        ..lineTo(14, 8)
        ..quadraticBezierTo(v + 6, 7, v + 1.4, 5)
        ..close();
      s.metall(p, ton(_stahl, 0.08), h: 0.6);
      for (var i = 0; i < 3; i++) {
        s.strich(Offset(v + 2.6, -3.4 + i * 2.4), Offset(13, -3.8 + i * 2.6), const Color(0xFF14181E), 0.8);
      }
    }
    c
      ..drawPath(Path()..moveTo(-7.6, -7.4)..quadraticBezierTo(-9.2, -2, -7.8, 4), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..strokeCap = StrokeCap.round..color = const Color(0x55FFFFFF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
      ..restore();
  }

  /// Der graue Umschlag, der die ganze Zeit darin war.
  void _umschlag(Canvas c, Offset o) {
    final s = Stift(c, 535);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.08);
    s
      ..papier(eckPfad(Offset.zero, 9.6, 7, 0.2), const Color(0xFFA9ACB2), h: 0.6)
      ..linie(Path()..moveTo(-4.7, -3.4)..lineTo(0, 0.4)..lineTo(4.7, -3.4), const Color(0x88505560), 0.2)
      ..koerper(gedreht(eckPfad(Offset.zero, 2.2, 5.6, 0.1), 0.2, const Offset(1.6, -3.4)), const Color(0x99F2E6BC), h: 0, glanz: 0.2);
    c.restore();
  }
}
