import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figur_rig.dart' show Frisur;
import '../../game/scene/figure_painter.dart' show FigureLook, aussehenAus;
import '../../geschichte/schattenriss.dart';

/// Ein Gesicht von der Seite, wie Miss Wren es schneidet: der Kopf aus [SchattenrissMaler], dazu, was jemand trägt.
class Seitenbild {
  const Seitenbild(this.profil, {this.hals = 0, this.neigung = 0});

  final Profil profil;

  /// So viel länger ist der Hals, und so weit neigt sich der Kopf.
  final double hals, neigung;
}

Papierstueck _kreis(double x, double y, double r, {bool luft = false, double hoch = 1}) => Papierstueck([for (var i = 0; i < 10; i++) Offset(x + r * math.cos(i * math.pi / 5), y + r * hoch * math.sin(i * math.pi / 5))], luft: luft);
Papierstueck _linie(List<Offset> p, double b, {bool luft = false}) => Papierstueck(p, strich: b, luft: luft, offen: true);

const _kurz = Papierstueck([Offset(68, 28), Offset(60, 13), Offset(40, 9), Offset(24, 18), Offset(18, 36), Offset(23, 54), Offset(32, 58), Offset(38, 42), Offset(54, 29)]);
const _lang = Papierstueck([Offset(68, 28), Offset(60, 12), Offset(40, 8), Offset(22, 17), Offset(13, 36), Offset(14, 58), Offset(10, 78), Offset(20, 94), Offset(36, 94), Offset(42, 74), Offset(42, 48), Offset(54, 30)]);
const _glatt = Papierstueck([Offset(67, 27), Offset(58, 14), Offset(40, 11), Offset(25, 20), Offset(18, 38), Offset(23, 58), Offset(33, 62), Offset(40, 42), Offset(54, 28)]);
const _dutt = Papierstueck([Offset(26, 17), Offset(15, 9), Offset(5, 14), Offset(4, 26), Offset(13, 33), Offset(23, 29)]);
const _zopf = Papierstueck([Offset(22, 34), Offset(12, 42), Offset(9, 54), Offset(13, 62), Offset(7, 72), Offset(11, 82), Offset(6, 98), Offset(14, 94), Offset(19, 82), Offset(16, 72), Offset(22, 62), Offset(20, 52), Offset(28, 44)]);
const _locken = Papierstueck([Offset(68, 27), Offset(65, 15), Offset(55, 12), Offset(47, 6), Offset(37, 11), Offset(27, 11), Offset(22, 21), Offset(15, 29), Offset(19, 40), Offset(17, 50), Offset(27, 57), Offset(36, 46), Offset(54, 29)]);
const _bart = Papierstueck([Offset(46, 56), Offset(58, 62), Offset(68, 60), Offset(77, 62), Offset(79, 72), Offset(77, 86), Offset(66, 95), Offset(56, 87), Offset(46, 74)]);
const _schnurrbart = Papierstueck([Offset(68, 58), Offset(77, 59), Offset(84, 65), Offset(76, 65), Offset(68, 63)]);

/// Die acht aus dem Lager bei der Grabung, so, wie sie auf der Wäscheleine hängen.
final lagerbilder = <String, Seitenbild>{
  // Kinn hoch, Hut mit Schleier, ein aufgeklappter Fächer.
  'adelheid': Seitenbild(
    Profil(nase: 6, naseTief: -2, kinn: 3, fuelle: 5, zusatz: [
      _glatt,
      const Papierstueck([Offset(18, 46), Offset(15, 28), Offset(28, 11), Offset(48, 6), Offset(66, 12), Offset(73, 27), Offset(87, 36), Offset(85, 40), Offset(66, 37), Offset(42, 40)]),
      const Papierstueck([Offset(17, 40), Offset(42, 34), Offset(74, 30), Offset(74, 33), Offset(42, 37.4), Offset(17, 43.5)], luft: true, eckig: true),
      for (final x in const [0.0, 4.5, 9.0]) _linie([Offset(74 + x, 38), Offset(76 + x, 52), Offset(73 + x, 68 - x * 0.5)], 0.7),
      for (final y in const [0.0, 7.0, 14.0, 21.0]) _linie([Offset(70, 44 + y), Offset(86 - y * 0.12, 42 + y)], 0.7),
      Papierstueck([const Offset(82, 116), for (var i = 0; i <= 8; i++) Offset(82 + 27 * math.cos(-2.75 + i * 0.31), 116 + 27 * math.sin(-2.75 + i * 0.31))], eckig: true),
      for (var i = 1; i < 8; i++) _linie([Offset(82 + 8 * math.cos(-2.75 + i * 0.31), 116 + 8 * math.sin(-2.75 + i * 0.31)), Offset(82 + 25 * math.cos(-2.75 + i * 0.31), 116 + 25 * math.sin(-2.75 + i * 0.31))], 0.8, luft: true),
    ]),
    neigung: -0.1,
  ),
  // Ein Stift quer zwischen den Zähnen.
  'clara': Seitenbild(
    Profil(nase: 6, schmal: 2, zusatz: [
      _glatt,
      _dutt,
      _linie(const [Offset(60, 66.5), Offset(93, 61.5)], 3.2),
      const Papierstueck([Offset(92, 60), Offset(98.5, 60.7), Offset(92.5, 63.4)], eckig: true),
      _linie(const [Offset(52, 67.6), Offset(66, 65.6)], 1.2, luft: true),
    ]),
  ),
  // Ein Schal mit sieben Quasten. Der Kopf ist ein wenig geneigt, als hörte er zu.
  'idris': Seitenbild(
    Profil(nase: 9, kinn: 2, schmal: 1, zusatz: [
      _kurz,
      const Papierstueck([Offset(18, 36), Offset(20, 18), Offset(42, 8), Offset(64, 15), Offset(71, 28), Offset(87, 33), Offset(88, 36.5), Offset(68, 36), Offset(46, 36), Offset(22, 41)]),
      _linie(const [Offset(22, 38), Offset(46, 32.5), Offset(70, 32)], 1.1, luft: true),
      const Papierstueck([Offset(24, 80), Offset(58, 84), Offset(70, 92), Offset(68, 102), Offset(44, 101), Offset(20, 95)]),
      _linie(const [Offset(24, 82), Offset(58, 87), Offset(69, 94)], 1.1, luft: true),
      _linie(const [Offset(20, 95), Offset(44, 101.5), Offset(67, 102)], 1.1, luft: true),
      for (var i = 0; i < 7; i++) ...[_linie([Offset(25 + i * 7.2, 98 + i * 0.9), Offset(25 + i * 7.2, 104 + i * 0.6)], 1, luft: true), _kreis(25 + i * 7.2, 107 + i * 0.6, 2.2, luft: true, hoch: 1.4)],
    ]),
    neigung: 0.1,
  ),
  // Kräftiger Nacken, Schutzbrille auf der Stirn, ein Bleistift hinter dem Ohr.
  'konrad': Seitenbild(
    Profil(nase: 8, kinn: 4, fuelle: 9, stirn: 1, zusatz: [
      _kurz,
      const Papierstueck([Offset(20, 48), Offset(34, 56), Offset(38, 88), Offset(22, 98), Offset(14, 80)]),
      const Papierstueck([Offset(63, 18), Offset(73, 13), Offset(83, 18), Offset(84, 30), Offset(75, 34), Offset(65, 30)]),
      const Papierstueck([Offset(69, 20), Offset(75, 17), Offset(80, 21), Offset(80, 28), Offset(74, 30.5), Offset(69, 27)], luft: true),
      _linie(const [Offset(64, 24), Offset(42, 24), Offset(20, 34)], 1.3, luft: true),
      _linie(const [Offset(8, 58), Offset(56, 40)], 3.4),
      _linie(const [Offset(24, 52), Offset(56, 40)], 1.3, luft: true),
      const Papierstueck([Offset(9, 56), Offset(2, 60.5), Offset(9.5, 59.8)], eckig: true),
    ]),
  ),
  // Ein Tuch um das Haar, die Nase sehr gerade.
  'nadia': Seitenbild(
    Profil(nase: 9, naseTief: -1, schmal: 1, zusatz: [
      const Papierstueck([Offset(69, 29), Offset(62, 13), Offset(42, 7), Offset(22, 14), Offset(12, 36), Offset(15, 60), Offset(24, 80), Offset(40, 92), Offset(56, 90), Offset(60, 82), Offset(48, 70), Offset(45, 48), Offset(56, 34)]),
      const Papierstueck([Offset(20, 74), Offset(8, 82), Offset(4, 98), Offset(14, 100), Offset(27, 86)]),
      _linie(const [Offset(67, 31), Offset(54, 37), Offset(46, 50), Offset(49, 70), Offset(60, 83)], 1.3, luft: true),
      _linie(const [Offset(30, 18), Offset(22, 40), Offset(28, 66)], 0.8, luft: true),
    ]),
  ),
  // Zu langer Hals, Pflaster auf der Nase, der Mund steht offen.
  'pip': Seitenbild(
    Profil(nase: 5, schmal: 5, kinn: -1, zusatz: [
      const Papierstueck([Offset(62, 28), Offset(64, 12), Offset(54, 15), Offset(50, 3), Offset(42, 12), Offset(32, 4), Offset(32, 16), Offset(20, 14), Offset(25, 28), Offset(17, 36), Offset(25, 44), Offset(26, 58), Offset(35, 58), Offset(40, 42), Offset(52, 31)], eckig: true),
      const Papierstueck([Offset(76, 60.5), Offset(61, 65), Offset(76, 71)], luft: true, eckig: true),
      const Papierstueck([Offset(62, 49), Offset(74, 52.5), Offset(73, 57), Offset(61, 53.5)], luft: true, eckig: true),
      _linie(const [Offset(66.6, 51), Offset(65.8, 54.5)], 0.7),
      _linie(const [Offset(69.4, 51.8), Offset(68.6, 55.3)], 0.7),
    ]),
    hals: 11,
  ),
  // Ein Kopfhörer auf einem Ohr, das Kinn wippt sogar auf dem Papier.
  'yusuf': Seitenbild(
    Profil(nase: 8, naseTief: 1, kinn: 4, zusatz: [
      _locken,
      _linie(const [Offset(43, 44), Offset(33, 22), Offset(42, 2), Offset(62, 7)], 4.2),
      _kreis(44, 52, 10.5),
      _kreis(44, 52, 9, luft: true),
      _kreis(44, 52, 6.6),
      _linie(const [Offset(42, 43), Offset(35, 24), Offset(40, 9)], 1.2, luft: true),
      _linie(const [Offset(46, 62), Offset(50, 76), Offset(44, 92), Offset(50, 116)], 1.1, luft: true),
    ]),
    neigung: -0.06,
  ),
  // Ein Bleistift im Hutband, der ganze Kopf ein Fragezeichen.
  'harriet': Seitenbild(
    Profil(nase: 6, naseTief: -1, stirn: 1, kinn: -1, schmal: 2, zusatz: [
      _lang,
      const Papierstueck([Offset(18, 36), Offset(8, 26), Offset(14, 13), Offset(34, 5), Offset(56, 6), Offset(72, 15), Offset(76, 26), Offset(68, 32), Offset(44, 33)]),
      const Papierstueck([Offset(20, 33.5), Offset(44, 30), Offset(70, 28), Offset(70, 31), Offset(44, 33.4), Offset(20, 37)], luft: true, eckig: true),
      _linie(const [Offset(38, 34), Offset(27, 2)], 3.6),
      _linie(const [Offset(37.4, 32), Offset(29.6, 9)], 1.2, luft: true),
      const Papierstueck([Offset(25.4, 3), Offset(25, -5), Offset(29, 2)], eckig: true),
    ]),
    neigung: 0.07,
  ),
};

/// Woran man jemanden von der Seite erkennt. Wer dasselbe hat wie ein anderer, sieht als Schattenriss genauso aus.
String risszeichen(LookDef l) {
  final a = aussehenAus(FigureLook.fromLook(l));
  final haar = switch (a.frisur) {
    _ when a.hut == 'bun' => 'dutt',
    Frisur.zopf || Frisur.glatze || Frisur.lang || Frisur.zurueck => a.frisur.name,
    Frisur.locken || Frisur.peruecke => 'locken',
    _ => 'kurz',
  };
  return '${a.hut}/$haar/${a.brille}/${a.bart}';
}

/// Schneidet jemanden so, wie ihn auch [PortraitPainter] malt: Hut, Haar, Bart, Brille und Statur.
Seitenbild seitenbildVon(LookDef l) {
  final a = aussehenAus(FigureLook.fromLook(l)), frau = a.weiblich;
  return Seitenbild(
    Profil(
      nase: frau ? 6 : 8,
      kinn: frau ? -1 : 2,
      fuelle: l.build == 'broad' ? 9 : l.build == 'small' ? 4 : 0,
      schmal: l.build == 'slim' ? 4 : l.build == 'tall' ? 3 : 0,
      zusatz: [
        ...switch (a.frisur) {
          _ when a.hut == 'bun' => const [_glatt, _dutt],
          Frisur.lang => const [_lang],
          Frisur.zopf => const [_glatt, _zopf],
          Frisur.locken || Frisur.peruecke => const [_locken],
          Frisur.zurueck => const [_glatt],
          Frisur.glatze => const <Papierstueck>[],
          _ => const [_kurz],
        },
        ...switch (a.hut) {
          'beret' => const [
            Papierstueck([Offset(18, 36), Offset(8, 26), Offset(14, 13), Offset(34, 5), Offset(56, 6), Offset(72, 15), Offset(76, 26), Offset(68, 32), Offset(44, 33)]),
            Papierstueck([Offset(37, 6), Offset(38, -1), Offset(42, -1), Offset(42, 7)], eckig: true),
          ],
          'bowler' => const [
            Papierstueck([Offset(22, 32), Offset(21, 14), Offset(36, 2), Offset(56, 3), Offset(68, 15), Offset(69, 30)]),
            Papierstueck([Offset(10, 29), Offset(20, 33), Offset(46, 31), Offset(70, 30), Offset(83, 27), Offset(80, 33), Offset(60, 36), Offset(30, 38), Offset(14, 35)]),
          ],
          'cloche' => const [
            Papierstueck([Offset(16, 52), Offset(14, 30), Offset(26, 11), Offset(48, 5), Offset(66, 12), Offset(74, 30), Offset(80, 40), Offset(68, 39), Offset(44, 44), Offset(26, 58)]),
            Papierstueck([Offset(16, 42), Offset(44, 35), Offset(75, 31), Offset(76, 34), Offset(44, 38.6), Offset(16, 46)], luft: true, eckig: true),
          ],
          'cap' => const [
            Papierstueck([Offset(18, 38), Offset(18, 20), Offset(40, 9), Offset(62, 14), Offset(71, 28), Offset(89, 33), Offset(90, 36.5), Offset(68, 36), Offset(46, 36), Offset(22, 42)]),
          ],
          'fedora' || 'hat' => const [
            Papierstueck([Offset(24, 33), Offset(26, 9), Offset(40, 3), Offset(50, 8), Offset(61, 4), Offset(68, 12), Offset(69, 31), Offset(90, 34), Offset(92, 37), Offset(68, 38), Offset(26, 39), Offset(6, 41), Offset(5, 37)]),
            Papierstueck([Offset(25, 30), Offset(69, 27.5), Offset(69, 30), Offset(25, 33)], luft: true, eckig: true),
          ],
          _ => const <Papierstueck>[],
        },
        if (a.bart == 2) _bart,
        if (a.bart == 1) _schnurrbart,
        if (a.brille) ...[
          _linie(const [Offset(40, 46), Offset(70, 45)], 1.3, luft: true),
          const Papierstueck([Offset(69, 41), Offset(79, 41.5), Offset(80, 51), Offset(71, 51.5)], strich: 1.8),
        ],
      ],
    ),
    hals: l.build == 'tall' ? 6 : 0,
  );
}

abstract final class Seitenmaler {
  static const papier = Color(0xFF1B1720), karte = Color(0xFFF4EBD7);

  /// Malt das Bild ohne Karte in ein Feld von hundert mal hundertfünfundzwanzig. Unten ist der winzige Zacken, den die Schere immer an derselben Stelle lässt.
  static void male(Canvas c, Seitenbild s, {Color farbe = papier, Color grund = karte}) {
    final kopf = SchattenrissMaler.kopf(s.profil), p = Paint()..color = farbe, h = Paint()..color = grund;
    final unten = Path()
      ..addPolygon(const [Offset(-20, 84), Offset(120, 84), Offset(120, 122), Offset(57, 122), Offset(55.4, 118.6), Offset(54, 122), Offset(-20, 122)], true);
    void stuecke() {
      for (final z in s.profil.zusatz) {
        final weg = z.eckig ? (Path()..addPolygon(z.punkte, !z.offen)) : SchattenrissMaler.kurve(z.punkte, zu: !z.offen);
        final f = z.luft ? h : p;
        if (z.strich case final b?) {
          c.drawPath(
            weg,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = b
              ..color = f.color,
          );
        } else {
          c.drawPath(weg, f);
        }
      }
    }

    c
      ..save()
      ..clipPath(unten)
      ..drawPath(kopf, p)
      ..restore();
    c
      ..save()
      ..translate(46, 90)
      ..rotate(s.neigung)
      ..translate(-46, -90 - s.hals);
    // Kopf und Hals aus einem Stück; bei einem langen Hals schiebt sich ein Stück dazwischen.
    if (s.hals > 0) c.drawRect(Rect.fromLTRB(35, 80, 57 - s.profil.schmal * 0.5, 94 + s.hals), p);
    c
      ..save()
      ..clipRect(const Rect.fromLTRB(-30, -30, 130, 90))
      ..drawPath(kopf, p)
      ..restore();
    stuecke();
    c.restore();
  }

  /// Eine Karte mit dem Bild darauf, [r] im Verhältnis vier zu fünf.
  static void vorn(Canvas c, Rect r, Seitenbild s) {
    _karte(c, r, karte);
    c
      ..save()
      ..clipRect(r.deflate(r.width * 0.03))
      ..translate(r.left + r.width * 0.09, r.top + r.height * 0.1)
      ..scale(r.width * 0.82 / 100);
    male(c, s);
    c.restore();
    _rand(c, r, const Color(0x669A7B45));
  }

  /// Die Rückseite: schwarzes Papier, darauf der Abdruck vom Leim.
  static void hinten(Canvas c, Rect r) {
    _karte(c, r, const Color(0xFF26222C));
    _rand(c, r, const Color(0x33FFFFFF));
  }

  static void _karte(Canvas c, Rect r, Color f) {
    c
      ..drawRect(r.shift(Offset(r.width * 0.02, r.width * 0.035)), Paint()..color = const Color(0x44000000))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [Color.lerp(f, const Color(0xFFFFFFFF), 0.12)!, Color.lerp(f, const Color(0xFF000000), 0.08)!]));
  }

  static void _rand(Canvas c, Rect r, Color f) => c.drawRect(
    r.deflate(r.width * 0.045),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r.width * 0.008
      ..color = f,
  );
}
