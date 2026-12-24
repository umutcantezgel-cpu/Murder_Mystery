import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../maschine_spiel.dart';
import 'geraet.dart' show maleSchraube, maleText;
import 'maschinen.dart';
import 'stift.dart';

/// Das Aggregat im Heizungsraum. Es ist kein Morgenmensch.
class Notstrom extends Maschinenbild {
  Notstrom(Rect frei, Size g) : super(frei, g, const Size(50, 76), const Size(98, 56));

  @override
  late final teile = hoch
      ? const {
          'hahn': Maschinenteil(Offset(14, 28), griff: 7),
          'klappe': Maschinenteil(Offset(37.5, 21.5), weg: Offset(0, -13.5), griff: 6.5),
          'kurbel': Maschinenteil(Offset(17.5, 53), griff: 14.5),
          'hebel': Maschinenteil(Offset(41.5, 64), weg: Offset(0, -20), griff: 6.5),
        }
      : const {
          'hahn': Maschinenteil(Offset(16, 29), griff: 7),
          'klappe': Maschinenteil(Offset(81, 17), weg: Offset(0, -9.5), griff: 6.5),
          'kurbel': Maschinenteil(Offset(45, 32), griff: 15),
          'hebel': Maschinenteil(Offset(86, 50.5), weg: Offset(0, -15), griff: 6.5),
        };

  Rect get _tank => hoch ? const Rect.fromLTRB(3, 4, 25, 20) : const Rect.fromLTRB(4, 4, 28, 21);
  Rect get _gitter => hoch ? const Rect.fromLTRB(29, 4, 46, 25) : const Rect.fromLTRB(68, 4, 94, 19.5);
  Offset get _auspuff => hoch ? const Offset(29, 38) : const Offset(63, 14);

  @override
  String get rundenklang => 'scheppern';

  @override
  String klang(String teil) => switch (teil) {
    'hahn' => 'ding_hahn',
    'klappe' => 'gitter',
    _ => 'hand_beschlag',
  };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => s.wert('kurbel') < 1 ? const {} : {'quelle_notstrom': (laut: s.geschafft ? 0.6 : 0.4, tonhoehe: s.geschafft ? 1.0 : 0.85)};

  @override
  void hinten(Canvas c, Rect alles) {
    maleKellerwand(c, alles, 71);
    final s = Stift(c, 72), r = Rect.fromLTRB(-1, 0, hoch ? 51 : 99, hoch ? 76 : 57), k = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6)));
    // Rohre, die irgendwohin gehören.
    for (final (y, d) in const [(3.0, 2.6), (9.0, 1.7)]) {
      s.strang(Path()..moveTo(alles.left - 3, alles.top + y)..lineTo(alles.right + 3, alles.top + y + 1), const Color(0xFF8A7A62), d, h: 0.8);
    }
    s
      ..schatten(k, h: 2.4, staerke: 0.7)
      ..koerper(k, const Color(0xFF7D8588), h: 0, glanz: 0.2, tief: 0.35, kante: 0.4)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(1.7), const Radius.circular(1))), const Color(0xFF4B5256), h: 0, glanz: -0.1, tief: -0.12, kante: 0.3);
    for (final o in [r.topLeft + const Offset(0.9, 0.9), r.topRight + const Offset(-0.9, 0.9), r.bottomLeft + const Offset(0.9, -0.9), r.bottomRight + const Offset(-0.9, -0.9)]) {
      maleSchraube(s, o, 0.5);
    }
    // Leitungen zwischen den Teilen.
    final h = teile['hahn']!.ort, a = teile['kurbel']!.ort;
    s
      ..strang(Path()..moveTo(_tank.center.dx, _tank.bottom - 1)..lineTo(h.dx, h.dy)..lineTo(h.dx, h.dy + 6)..quadraticBezierTo(h.dx, a.dy - 14, a.dx - 3, a.dy - 9), const Color(0xFFB9803E), 1.9, h: 0.7)
      ..strang(Path()..moveTo(_gitter.left + 4, _gitter.bottom)..cubicTo(_gitter.left + 3, a.dy - 14, a.dx + 14, a.dy - 18, a.dx + 9, a.dy - 9), const Color(0xFF2E3234), 3.4, h: 0.8);
    // Der Motor: ein Block mit Kühlrippen.
    final block = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: a + const Offset(0, 1.5), width: 31, height: 28), const Radius.circular(2.6)));
    s.koerper(block, const Color(0xFF55704F), h: 1.6, glanz: 0.22, tief: 0.4);
    for (var i = 0; i < 9; i++) {
      s.koerper(eckPfad(a + Offset(0, -10.4 + i * 3), 30, 1.1, 0.4), const Color(0xFF66855E), h: 0.3, glanz: 0.25, kante: 0.08);
    }
    s
      ..koerper(eckPfad(a + const Offset(0, -14.5), 16, 5, 1), const Color(0xFF3E5239), h: 0.6)
      ..strang(Path()..moveTo(a.dx + 9, a.dy - 13)..lineTo(_auspuff.dx, a.dy - 15)..lineTo(_auspuff.dx, _auspuff.dy), const Color(0xFF7A5B45), 2.6, h: 0.7);
    // Der Tank mit Schauglas.
    final t = Path()..addRRect(RRect.fromRectAndRadius(_tank, const Radius.circular(5)));
    s.koerper(t, const Color(0xFFB4502E), h: 1.4, glanz: 0.3, tief: 0.4);
    for (final x in [_tank.left + 5, _tank.right - 5]) {
      s.koerper(eckPfad(Offset(x, _tank.center.dy), 1.2, _tank.height, 0.2), const Color(0xFF8E3E22), h: 0.2, kante: 0.1);
    }
    s
      ..metall(ovalPfad(_tank.topCenter + const Offset(-3, 0.6), 6, 2.6), const Color(0xFF9BA0A2), h: 0.4)
      ..koerper(eckPfad(_tank.center + const Offset(1, 0), 4, _tank.height - 5, 1.6), const Color(0xFF2A1C16), h: 0);
    // Der Rahmen um die Lüftungsklappe.
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(_gitter.inflate(1.2), const Radius.circular(1))), const Color(0xFF6A7174), h: 0.8);
    c.drawRect(_gitter, Paint()..color = const Color(0xFF14181A));
    // Wohin der Hebel den Strom schickt: unten schläft er, oben geht er ins Haus.
    final b = teile['hebel']!, oben = b.ort + b.weg - const Offset(0, 7), unten = b.ort + const Offset(0, 6.6);
    s.koerper(eckPfad(Offset.lerp(oben, unten, 0.5)!, 12.6, (unten - oben).dy + 7, 1), const Color(0xFF5E666A), h: 0.6, glanz: 0.18);
    s.linie(Path()..moveTo(oben.dx - 2.4, oben.dy + 2)..lineTo(oben.dx - 2.4, oben.dy - 0.4)..lineTo(oben.dx, oben.dy - 2.4)..lineTo(oben.dx + 2.4, oben.dy - 0.4)..lineTo(oben.dx + 2.4, oben.dy + 2)..close(), const Color(0xFFF1E3B4), 0.55);
    s.linie(Path()..addArc(Rect.fromCircle(center: unten, radius: 1.7), 0.6, 4.6)..arcTo(Rect.fromCircle(center: unten + const Offset(1, -0.7), radius: 1.5), 4.5, -3.6, false), const Color(0xAAF1E3B4), 0.45);
    // Der Boden, damit das Ganze irgendwo steht.
    if (alles.bottom > r.bottom + 4) {
      c.drawRect(Rect.fromLTRB(alles.left, r.bottom + 3.4, alles.right, alles.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, r.bottom + 3), Offset(0, alles.bottom), const [Color(0xFF4A463F), Color(0xFF23211E)]));
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 73), laeuft = spiel.wert('kurbel') >= 1, t = l.t, bebt = laeuft && !l.ruhig ? 0.16 : 0.45 * math.exp(-l.runde * 5);
    final a = teile['kurbel']!.ort + Offset(math.sin(t * 61), math.cos(t * 53)) * bebt;
    // Was im Schauglas steht, sinkt ein Stück, sobald der Hahn offen ist.
    final glas = Rect.fromCenter(center: _tank.center + const Offset(1, 0), width: 2.8, height: _tank.height - 6.4), hahn = spiel.wert('hahn');
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(glas.left, glas.top + glas.height * (0.2 + 0.18 * hahn + 0.02 * math.sin(t * 3) * hahn), glas.right, glas.bottom), const Radius.circular(1)), Paint()..color = const Color(0xFFE2A83C));
    c.drawLine(glas.topLeft + const Offset(0.7, 0.6), glas.bottomLeft + const Offset(0.7, -0.6), Paint()..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = const Color(0x77FFFFFF));
    // Tropfen im Rohr, wenn er trinkt.
    if (hahn > 0) {
      final h = teile['hahn']!.ort;
      for (var i = 0; i < 3; i++) {
        final k = (t * 0.8 + i / 3) % 1;
        c.drawOval(Rect.fromCenter(center: Offset(h.dx, h.dy + 2 + 8 * k), width: 0.8, height: 1.5), Paint()..color = Color.fromRGBO(255, 214, 120, 0.75 * hahn * math.sin(k * math.pi)));
      }
    }
    // Der Hahn.
    final h = teile['hahn']!.ort, w = l.winkel['hahn'] ?? 0, wh = 0.12 * math.sin(t * 40) * (l.wackelt['hahn'] ?? 0);
    s.metall(kreisPfad(h, 2.4), const Color(0xFFC79A4A), h: 0.5);
    for (var k = 0; k < 4; k++) {
      s.koerper(gedreht(eckPfad(const Offset(2.6, 0), 4.6, 1.5, 0.7), w + wh + k * math.pi / 2, h), const Color(0xFFC23F2A), h: 0.7, glanz: 0.4);
    }
    s.metall(kreisPfad(h, 1.2), const Color(0xFFE0BE74), h: 0.3);
    // Die Lamellen drehen sich auf.
    final auf = spiel.wert('klappe'), n = 6, hoehe = _gitter.height / n;
    c
      ..save()
      ..clipRect(_gitter);
    if (auf > 0.05) {
      for (var i = 0; i < 5; i++) {
        final k = (t * 0.7 + i / 5) % 1, y = _gitter.top + _gitter.height * ((i * 0.37 + 0.1) % 1);
        c.drawLine(Offset(_gitter.right - _gitter.width * k, y), Offset(_gitter.right - _gitter.width * k + 3, y), Paint()..strokeWidth = 0.3..strokeCap = StrokeCap.round..color = Color.fromRGBO(210, 230, 240, 0.6 * auf * math.sin(k * math.pi)));
      }
    }
    for (var i = 0; i < n; i++) {
      final y = _gitter.top + hoehe * (i + 0.5), d = hoehe * (1.02 - 0.84 * auf);
      s.koerper(eckPfad(Offset(_gitter.center.dx, y), _gitter.width, d, 0.3), const Color(0xFF8C959A), h: 0.4, glanz: 0.3, tief: 0.35, kante: 0.12);
    }
    c.restore();
    final g = teile['klappe']!, go = g.ort + g.weg * auf + Offset(math.sin(t * 40) * 0.5 * (l.wackelt['klappe'] ?? 0), 0);
    s
      ..metall(eckPfad(Offset(g.ort.dx, (g.ort.dy + (g.ort + g.weg).dy) / 2), 0.9, g.weg.dy.abs() + 3, 0.4), const Color(0xFF9EA3A6), h: 0.3)
      ..koerper(eckPfad(go, 8.4, 3, 1.4), const Color(0xFFD9A544), h: 1, glanz: 0.4, tief: 0.35);
    // Schwungrad und Kurbel. Läuft er, dreht sich das Rad von allein.
    final dreh = laeuft ? t * (l.ruhig ? 0 : 17) : l.winkel['kurbel'] ?? 0;
    s.metall(kreisPfad(a, 11.4), const Color(0xFF6C7276), h: 1);
    s.koerper(kreisPfad(a, 9), const Color(0xFF3B4043), h: 0);
    for (var k = 0; k < 5; k++) {
      s.metall(gedreht(eckPfad(const Offset(5, 0), 9, 2, 0.5), dreh + k * math.pi * 0.4, a), const Color(0xFF7D8488), h: 0.2);
    }
    if (laeuft) {
      c.drawCircle(a, 10.2, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0x33FFFFFF));
      s
        ..metall(kreisPfad(a, 2.5), const Color(0xFFA9AEB0), h: 0.4)
        ..kreis(a, 0.9, const Color(0xFF3A3C3E));
    } else {
      maleKurbel(c, a, dreh + 0.1 * math.sin(t * 40) * (l.wackelt['kurbel'] ?? 0), 11.5);
    }
    // Er hustet.
    maleWoelkchen(c, _auspuff, l.runde / 1.1);
    if (laeuft) {
      for (var i = 0; i < 2; i++) {
        maleWoelkchen(c, _auspuff, (t * 0.9 + i / 2) % 1);
      }
    }
    final b = teile['hebel']!, rueck = math.sin(t * 40) * 0.5 * (l.wackelt['hebel'] ?? 0);
    maleHebel(c, b.ort, b.ort + b.weg, b.ort + b.weg * spiel.wert('hebel') + Offset(rueck, 0), const Color(0xFFC23F2A));
    // Die Kontrolllampe.
    final o = hoch ? const Offset(30.6, 31) : const Offset(70, 32);
    s
      ..metall(kreisPfad(o, 2.1), const Color(0xFF8F9497), h: 0.4)
      ..koerper(kreisPfad(o, 1.5), laeuft ? const Color(0xFF7BE38A) : const Color(0xFF2E4A34), h: 0, glanz: 0.4);
    if (laeuft) s.hauch(o, 5, const Color(0x557BE38A));
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final wartet = spiel.jetzt?.art == Bedienung.warten, an = !spiel.geschafft ? 0.0 : l.ruhig ? 1.0 : (spiel.vorbei < 0.12 ? 0.7 : spiel.vorbei < 0.3 ? 0.15 : spiel.vorbei < 0.42 ? 0.9 : spiel.vorbei < 0.55 ? 0.4 : 1.0);
    final r = Offset.zero & g;
    if (an < 1) {
      // Eine Taschenlampe, mehr gibt es nicht. Beim Zählen lässt man sie aus.
      final lampe = wartet || spiel.geschafft ? 0.0 : 1.0, k = 30 * m;
      c.drawRect(
        r,
        Paint()..shader = ui.Gradient.radial(l.lampe, k, [Color.fromRGBO(4, 6, 12, (0.97 - 0.95 * lampe) * (1 - an)), Color.fromRGBO(4, 6, 12, (0.97 - 0.75 * lampe) * (1 - an)), Color.fromRGBO(4, 6, 12, (0.975 - 0.065 * lampe) * (1 - an))], const [0, 0.55, 1]),
      );
      if (lampe > 0) c.drawCircle(l.lampe, k * 0.8, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(l.lampe, k * 0.8, const [Color(0x2EFFE9BE), Color(0x00FFE9BE)]));
      final s = Stift(c, 1), o = ecke + (hoch ? const Offset(30.6, 31) : const Offset(70, 32)) * m;
      if (spiel.wert('kurbel') >= 1) s.hauch(o, 6 * m, const Color(0x887BE38A));
    } else {
      c.drawRect(r, Paint()..blendMode = BlendMode.softLight..color = const Color(0x55FFE2A8));
    }
    if (wartet) {
      final s = spiel.jetzt!, n = s.sek.round(), i = (spiel.wartet / s.sek * n).floor().clamp(0, n - 1), u = spiel.wartet / s.sek * n - i;
      maleText(c, '${i + 1}', Offset(g.width / 2, ecke.dy + (hoch ? 34 : 24) * m), (15 + 2 * u) * m, Color.fromRGBO(240, 226, 190, 0.62 * math.sin(u.clamp(0.0, 1.0) * math.pi)), schrift: MSchriftFamilie.titel);
    }
  }
}
