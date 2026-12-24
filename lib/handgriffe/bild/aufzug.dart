import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../app/theme.dart' show hexColor;
import '../../stil/stil.dart' show MSchriftFamilie;
import '../../ui/widgets/portrait.dart';
import '../maschine_spiel.dart';
import 'geraet.dart' show maleSchraube, maleText;
import 'maschinen.dart';
import 'stift.dart';

/// Ein alter Fahrstuhl von außen. Hinter dem runden Fenster steckt jemand fest, ein Stück zu tief.
class Aufzug extends Maschinenbild {
  Aufzug(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(100, 55));

  @override
  late final teile = hoch
      ? const {
          'kurbel': Maschinenteil(Offset(43, 11), weg: Offset(-24, 48.5), griff: 7),
          'welle': Maschinenteil(Offset(19, 59.5), griff: 15),
          'bremse': Maschinenteil(Offset(43, 71), weg: Offset(0, -21), griff: 7),
          'tuer': Maschinenteil(Offset(26.5, 27), weg: Offset(-22, 0), griff: 7),
        }
      : const {
          'kurbel': Maschinenteil(Offset(80, 10), weg: Offset(-22, 20), griff: 7),
          'welle': Maschinenteil(Offset(58, 30), griff: 15.5),
          'bremse': Maschinenteil(Offset(92, 47), weg: Offset(0, -28), griff: 7),
          'tuer': Maschinenteil(Offset(30, 30), weg: Offset(-24, 0), griff: 7),
        };

  Rect get _tuer => hoch ? const Rect.fromLTRB(3, 6, 31, 42) : const Rect.fromLTRB(4, 7, 36, 53);
  Offset get _bullauge => hoch ? const Offset(15.5, 17.5) : const Offset(18, 22);
  double get _r => hoch ? 6.6 : 7.6;

  /// Die Welle hat ohne Kurbel keinen Griff, und die Kurbel hängt danach nicht mehr am Haken.
  @override
  bool da(String teil, MaschinenSpiel s) => teil == 'welle' ? s.wert('kurbel') >= 1 : teil != 'kurbel' || s.wert('kurbel') < 1;

  @override
  String get rundenklang => 'szene_quietschen';

  @override
  String klang(String teil) => switch (teil) {
    'bremse' => 'hand_bremse',
    'tuer' => 'gitter',
    _ => 'riegel',
  };

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 91), z = s.z;
    // Treppenhaus: unten Ölfarbe, oben Putz, dazwischen ein Strich.
    final grenze = hoch ? 46.0 : 34.0;
    c
      ..drawRect(alles, Paint()..color = const Color(0xFFCBBE9E))
      ..drawRect(Rect.fromLTRB(alles.left, grenze, alles.right, alles.bottom), Paint()..color = const Color(0xFF6F8A7C))
      ..drawRect(Rect.fromLTRB(alles.left, grenze, alles.right, grenze + 0.7), Paint()..color = const Color(0xFF3E5148));
    s.koernung(Path()..addRect(alles), 700, const Color(0x22FFFFFF), const Color(0x18000000), r: 0.5);
    for (var i = 0; i < 5; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, grenze));
      s.linie(Path()..moveTo(o.dx, o.dy)..relativeLineTo(z.zwischen(-3, 3), z.zwischen(2, 5))..relativeLineTo(z.zwischen(-2, 3), z.zwischen(1, 4)), const Color(0x44463A24), 0.18);
    }
    // Der Türrahmen und dahinter die Kabine.
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(_tuer.inflate(2.4), const Radius.circular(1))), const Color(0xFF5B4632), h: 1.4, glanz: 0.25, tief: 0.35);
    c.drawRect(_tuer, Paint()..color = const Color(0xFF14100C));
    // Die Stockwerke über der Tür.
    final a = Offset(_tuer.center.dx, _tuer.top - 1.6);
    s.koerper(Path()..addArc(Rect.fromCircle(center: a, radius: 5.6), math.pi, math.pi)..close(), const Color(0xFFD9B469), h: 0.6, glanz: 0.35);
    for (var i = 0; i < 4; i++) {
      final w = math.pi * (1.14 + 0.24 * i), o = a + Offset(math.cos(w), math.sin(w)) * 4.1;
      i == 0 ? s.kreis(o, 0.5, const Color(0xFF3A2A18)) : maleText(c, '$i', o, 2, const Color(0xFF3A2A18), schrift: MSchriftFamilie.titel);
    }
    // Das Windwerk: Platte, Trommel, Lager.
    final w = teile['welle']!.ort, platte = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: w, width: 34, height: 31), const Radius.circular(2)));
    s.koerper(platte, const Color(0xFF7A8488), h: 1.4, glanz: 0.22, tief: 0.35, kante: 0.4);
    for (final (x, y) in const [(-15.4, -14.0), (15.4, -14.0), (-15.4, 14.0), (15.4, 14.0)]) {
      maleSchraube(s, w + Offset(x, y), 0.7);
    }
    // Der Haken für die Kurbel.
    final h = teile['kurbel']!.ort;
    s
      ..koerper(eckPfad(h + const Offset(0, -4), 7, 5, 1), const Color(0xFF5B4632), h: 0.6)
      ..strang(Path()..moveTo(h.dx, h.dy - 4.6)..quadraticBezierTo(h.dx + 2.6, h.dy - 2, h.dx, h.dy - 0.6), const Color(0xFF9EA3A6), 0.9, h: 0.5);
    if (alles.bottom > (hoch ? 77 : 55) + 2) {
      final y = hoch ? 76.5 : 54.6;
      c.drawRect(Rect.fromLTRB(alles.left, y, alles.right, alles.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, alles.bottom), const [Color(0xFF8A7A62), Color(0xFF3A3228)]));
    }
  }

  void _kabine(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 92), t = _tuer, hub = spiel.wert('welle'), tief = (1 - hub) * (hoch ? 9.5 : 11), auf = spiel.wert('tuer');
    c
      ..save()
      ..clipRect(t)
      ..drawRect(t, Paint()..color = const Color(0xFF1A1511))
      ..translate(0, tief);
    // Innen ist es warm, und an der Decke hängen Sterne.
    c.drawRect(t.inflate(0.5), Paint()..shader = ui.Gradient.linear(t.topCenter, t.bottomCenter, const [Color(0xFFD9B27A), Color(0xFF9A6B3E), Color(0xFF6B4526)], const [0, 0.6, 1]));
    for (var x = t.left; x < t.right; x += 5.6) {
      s.strich(Offset(x, t.top), Offset(x, t.bottom), const Color(0x333A2412), 0.3);
    }
    final kopf = _bullauge + const Offset(0, 1.6), gross = _r * 2.5;
    if (l.wer != null) {
      final r = Rect.fromCenter(center: kopf + Offset(0, gross * 0.1), width: gross, height: gross);
      c
        ..save()
        ..translate(r.left, r.top);
      PortraitPainter(look: l.wer!, background: false, stimmung: spiel.wert('tuer') > 0.5 ? PortraitStimmung.freundlich : PortraitStimmung.ruhig, lid: !l.ruhig && (l.t % 3.4) < 0.12 ? 1 : 0).paint(c, Size.square(gross));
      c.restore();
      _anzug(s, r, t.bottom + 2, hexColor(l.wer!.coat));
    }
    for (var i = 0; i < 15; i++) {
      final x = t.left + 1.6 + (i * 7 % 15) / 14 * (t.width - 3.2), lang = 2.2 + (i * 5.1) % 7, w = l.ruhig ? 0.0 : math.sin(l.t * 1.3 + i) * 0.4, o = Offset(x + w, t.top + lang), k = 0.9 + (i % 3) * 0.3;
      s.strich(Offset(x, t.top), o, const Color(0x99FFFFFF), 0.08);
      c.drawPath(
        vieleck([for (var e = 0; e < 10; e++) o + Offset(math.sin(e * math.pi / 5 + w), -math.cos(e * math.pi / 5 + w)) * (e.isEven ? k : k * 0.45)]),
        Paint()..color = misch(const Color(0xFF8FC6E8), const Color(0xFFCDE8F7), (i % 4) / 4),
      );
    }
    c
      ..drawRect(Rect.fromLTRB(t.left, t.top - 14, t.right, t.top), Paint()..color = const Color(0xFF3A2A1C))
      ..restore();
    if (auf <= 0) return;
    c.drawRect(t, Paint()..blendMode = BlendMode.plus..color = Color.fromRGBO(255, 200, 120, 0.08 * auf));
  }

  /// Unter der Büste [r] geht der Anzug bis [boden] weiter: Ärmel, Knöpfe, und das Hemd läuft spitz zu.
  void _anzug(Stift s, Rect r, double boden, Color farbe) {
    final x = r.center.dx, y = r.bottom - 0.05, g = r.width, tuch = ton(farbe, -0.1);
    for (final d in const [-1.0, 1.0]) {
      s
        ..koerper(
          Path()
            ..moveTo(x, y)
            ..lineTo(x + d * g * 0.36, y)
            ..lineTo(x + d * g * 0.38, boden)
            ..lineTo(x, boden)
            ..close(),
          tuch,
          h: 0,
          glanz: 0,
          tief: 0.3,
          kante: 0,
        )
        ..koerper(
          Path()
            ..moveTo(x + d * g * 0.34, y)
            ..lineTo(x + d * g * 0.5, y)
            ..quadraticBezierTo(x + d * g * 0.56, y + g * 0.4, x + d * g * 0.53, y + g * 0.95)
            ..lineTo(x + d * g * 0.39, y + g * 0.95)
            ..close(),
          tuch,
          h: 0.6,
          glanz: 0.04,
          tief: 0.34,
          kante: 0,
        )
        ..koerper(ovalPfad(Offset(x + d * g * 0.46, y + g * 1.02), g * 0.075, g * 0.1), const Color(0xFFE2B592), h: 0.3, glanz: 0.2);
    }
    s
      ..koerper(vieleck([Offset(x - g * 0.12, y), Offset(x + g * 0.12, y), Offset(x + g * 0.01, y + g * 0.24)]), const Color(0xFFEDEAE2), h: 0, tief: 0.14)
      ..strich(Offset(x + g * 0.01, y + g * 0.24), Offset(x + g * 0.02, boden), const Color(0x66000000), 0.25);
    for (var i = 0; i < 3; i++) {
      s.koerper(kreisPfad(Offset(x - g * 0.03, y + g * (0.34 + i * 0.22)), 0.42), const Color(0xFFC9A052), h: 0.2);
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 93), t = l.t, auf = spiel.wert('tuer'), d = _tuer;
    _kabine(c, spiel, l);
    // Die Schiebetür mit dem Bullauge.
    c
      ..save()
      ..clipRect(d)
      ..translate(-d.width * 0.94 * auf + math.sin(t * 40) * 0.4 * (l.wackelt['tuer'] ?? 0), 0);
    final blatt = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(d)
      ..addOval(Rect.fromCircle(center: _bullauge, radius: _r));
    s.koerper(blatt, const Color(0xFF8E4A34), h: 0, glanz: 0.2, tief: 0.3);
    for (var x = d.left + 4; x < d.right; x += 6) {
      // Die Rillen im Blech enden am Fensterrahmen.
      final w = x - _bullauge.dx, r = _r + 1.2, h = w.abs() < r ? math.sqrt(r * r - w * w) : 0.0;
      for (final (dx, f) in const [(0.0, Color(0x33000000)), (0.4, Color(0x22FFFFFF))]) {
        final q = Paint()..color = f;
        c
          ..drawRect(Rect.fromLTRB(x + dx, d.top, x + dx + 0.4, _bullauge.dy - h), q)
          ..drawRect(Rect.fromLTRB(x + dx, _bullauge.dy + h, x + dx + 0.4, d.bottom), q);
      }
    }
    s.linie(kreisPfad(_bullauge, _r + 0.7), const Color(0xFFC9A052), 1.5);
    s.linie(kreisPfad(_bullauge, _r + 0.7), const Color(0x66FFFFFF), 0.3);
    for (var i = 0; i < 8; i++) {
      s.kreis(_bullauge + Offset(math.cos(i * math.pi / 4 + 0.4), math.sin(i * math.pi / 4 + 0.4)) * (_r + 0.7), 0.34, const Color(0xFF6B4A1E));
    }
    c.drawPath(Path()..addArc(Rect.fromCircle(center: _bullauge, radius: _r * 0.8), -2.7, 0.9), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8..strokeCap = StrokeCap.round..color = const Color(0x55FFFFFF));
    final griff = teile['tuer']!.ort;
    s
      ..metall(eckPfad(griff, 1.8, 9, 0.9), const Color(0xFFD9B469), h: 0.8)
      ..kreis(griff - const Offset(0.4, 3), 0.4, const Color(0x99FFFFFF));
    c.restore();
    // Der Zeiger über der Tür steht erst zwischen den Stockwerken, am Ende genau auf der Eins.
    final a = Offset(d.center.dx, d.top - 1.6), z = math.pi * (1.14 + 0.24 * (0.45 + 0.55 * spiel.wert('welle')));
    s
      ..strich(a, a + Offset(math.cos(z), math.sin(z)) * 4.8, const Color(0xFF8A2A1A), 0.5)
      ..kreis(a, 0.7, const Color(0xFF3A2A18));
    // Trommel, Seil, Vierkant.
    final w = teile['welle']!.ort, sitzt = spiel.wert('kurbel') >= 1, dreh = l.winkel['welle'] ?? 0;
    s
      ..metall(kreisPfad(w, 12), const Color(0xFF9BA2A5), h: 1)
      ..koerper(kreisPfad(w, 9.6), const Color(0xFF5B4632), h: 0);
    for (var i = 0; i < 5; i++) {
      s.linie(kreisPfad(w, 5.4 + i * 0.95), i.isEven ? const Color(0xFFC9B083) : const Color(0xFF9A8458), 0.7);
    }
    for (var i = 0; i < 6; i++) {
      s.kreis(w + Offset(math.cos(dreh + i * math.pi / 3), math.sin(dreh + i * math.pi / 3)) * 10.8, 0.7, const Color(0xFF3A3F42));
    }
    s
      ..metall(kreisPfad(w, 3.6), const Color(0xFFB4B9BB), h: 0.4)
      ..koerper(gedreht(eckPfad(Offset.zero, 2.6, 2.6, 0.2), dreh, w), const Color(0xFF24282A), h: 0);
    // Die Bremsbacke gibt die Trommel frei.
    final b = spiel.wert('bremse');
    c.drawPath(Path()..addArc(Rect.fromCircle(center: w + Offset(0.3 + 1.6 * b, 0), radius: 13), -0.75, 1.5), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round..color = const Color(0xFFB4502E));
    final h = teile['bremse']!;
    maleHebel(c, h.ort, h.ort + h.weg, h.ort + h.weg * b + Offset(math.sin(t * 40) * 0.5 * (l.wackelt['bremse'] ?? 0), 0), const Color(0xFFB4502E));
    // Die Kurbel hängt am Haken, wandert und sitzt.
    final k = teile['kurbel']!, o = k.ort + k.weg * spiel.wert('kurbel');
    maleKurbel(c, o, sitzt ? dreh : math.pi / 2 + 0.05 * math.sin(t * 2) + 0.4 * math.sin(t * 40) * (l.wackelt['kurbel'] ?? 0) * 0.3, 11);
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final o = ecke + _tuer.center * m;
    c
      ..drawRect(Offset.zero & g, Paint()..blendMode = BlendMode.softLight..shader = ui.Gradient.radial(o, 70 * m, [Color.fromRGBO(255, 214, 150, 0.4 + 0.3 * spiel.wert('tuer')), const Color(0x00FFD696)]))
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(Offset(g.width / 2, g.height * 0.45), g.longestSide * 0.7, const [Color(0x00000000), Color(0x99090604)], const [0.45, 1]));
  }
}
