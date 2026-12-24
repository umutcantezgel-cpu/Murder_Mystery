import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube, maleText;
import 'maschinen.dart';
import 'stift.dart';

/// Das Steuerpult der Seilbahn. Vor dem Fenster hängen vierhundertfünfzig Meter Seil.
class Seilbahn extends Maschinenbild {
  Seilbahn(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(104, 55));

  @override
  late final teile = hoch
      ? const {
          'riegel': Maschinenteil(Offset(6.5, 70), weg: Offset(13, 0), griff: 6.5),
          'glocke': Maschinenteil(Offset(28, 62), weg: Offset(0, 8), griff: 7),
          'bremse': Maschinenteil(Offset(43, 69), weg: Offset(0, -23), griff: 7),
        }
      : const {
          'riegel': Maschinenteil(Offset(63, 39), weg: Offset(13, 0), griff: 6.5),
          'glocke': Maschinenteil(Offset(82, 33), weg: Offset(0, 9), griff: 7),
          'bremse': Maschinenteil(Offset(97, 45), weg: Offset(0, -31), griff: 7),
        };

  Rect get _fenster => hoch ? const Rect.fromLTRB(2, 2, 48, 32) : const Rect.fromLTRB(1, 2, 55, 50);
  Rect get _pult => hoch ? const Rect.fromLTRB(-0.5, 36, 50.5, 77) : const Rect.fromLTRB(58, 1, 104, 53);
  Rect get _schild => hoch ? const Rect.fromLTRB(3, 40, 17, 62) : const Rect.fromLTRB(61, 5, 74, 31.5);
  Offset get _zaehler => hoch ? const Offset(29, 43) : const Offset(83, 8.5);
  Offset get _glocke => hoch ? const Offset(28, 54) : const Offset(82, 22);

  /// Das Seil von der Bergstation oben links ins Tal.
  Offset _seil(double k) {
    final f = _fenster, a = f.topLeft + Offset(f.width * 0.1, f.height * 0.16), b = f.topLeft + Offset(f.width * 0.8, f.height * 0.52);
    return Offset.lerp(a, b, k)! + Offset(0, f.height * 0.1 * math.sin(k * math.pi));
  }

  /// Die Umlenkrolle über der Rampe im Tal.
  Offset get _mast => _seil(1) + Offset(_fenster.width * 0.15, 0.6);

  @override
  String klang(String teil) => teil == 'bremse' ? 'hand_bremse' : 'riegel';

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => s.faehrt && s.wert('bremse') > 0.1 ? {'quelle_seilrad': (laut: 0.5, tonhoehe: 0.8 + 0.25 * s.wert('bremse'))} : const {};

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 81), z = s.z;
    // Die Hütte: Bretter, innen warm.
    for (var x = alles.left - 2, i = 0; x < alles.right + 8; x += 7.4, i++) {
      maleHolz(s, Path()..addRect(Rect.fromLTWH(x, alles.top - 1, 7.1, alles.height + 2)), misch(const Color(0xFF7A5636), const Color(0xFF654427), z.naechste()), h: 0.3);
    }
    final f = _fenster, r = RRect.fromRectAndRadius(f, const Radius.circular(0.6));
    s
      ..schatten(Path()..addRRect(r.inflate(1.6)), h: 1.2)
      ..koerper(Path()..addRRect(r.inflate(1.6)), const Color(0xFF9A7146), h: 0, glanz: 0.25);
    c
      ..save()
      ..clipRRect(r)
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF131C33), Color(0xFF2C3B5C), Color(0xFF5B6B8A)], const [0, 0.6, 1]));
    for (var i = 0; i < 40; i++) {
      s.kreis(Offset(z.zwischen(f.left, f.right), z.zwischen(f.top, f.center.dy)), z.zwischen(0.06, 0.16), const Color(0xAAFFFFFF));
    }
    void berg(double basis, List<double> zacken, Color farbe, Color schnee) {
      final p = Path()..moveTo(f.left, f.bottom);
      for (final (i, y) in zacken.indexed) {
        p.lineTo(f.left + f.width * i / (zacken.length - 1), f.top + f.height * (basis - y));
      }
      p
        ..lineTo(f.right, f.bottom)
        ..close();
      c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(0, f.top + f.height * (basis - 0.4)), Offset(0, f.bottom), [schnee, farbe], const [0, 0.7]));
    }

    berg(0.74, const [0.5, 0.38, 0.42, 0.24, 0.3, 0.16, 0.22, 0.12], const Color(0xFF2B3A58), const Color(0xFFA9B7CF));
    berg(0.96, const [0.36, 0.26, 0.2, 0.22, 0.13, 0.1, 0.12, 0.05], const Color(0xFF3B4A68), const Color(0xFFD6DFEC));
    // Tannen am Hang.
    for (var i = 0; i < 16; i++) {
      final x = f.left + f.width * z.zwischen(0, 0.72), y = f.bottom - f.height * z.zwischen(0.02, 0.2), h = z.zwischen(2.4, 5);
      for (var k = 0; k < 3; k++) {
        c.drawPath(vieleck([Offset(x - h * (0.36 - k * 0.09), y - h * k * 0.26), Offset(x, y - h * (0.48 + k * 0.26)), Offset(x + h * (0.36 - k * 0.09), y - h * k * 0.26)]), Paint()..color = misch(const Color(0xFF1B2C2C), const Color(0xFFB9C9D8), k * 0.16));
      }
    }
    // Bergstation und die Rampe im Tal.
    final oben = _seil(0), rampe = _seil(1);
    s
      ..koerper(vieleck([oben + const Offset(-6, -2.4), oben + const Offset(-1.6, -5), oben + const Offset(1.8, -2.4)]), const Color(0xFFE6ECF4), h: 0)
      ..koerper(Path()..addRect(Rect.fromLTRB(oben.dx - 5.2, oben.dy - 2.4, oben.dx + 1, oben.dy + 3)), const Color(0xFF3A2C22), h: 0);
    s
      ..strich(_mast, Offset(_mast.dx, f.bottom), const Color(0xFF2E241C), 1.3)
      ..kreis(_mast, 1.3, const Color(0xFF23262E))
      ..kreis(_mast, 0.5, const Color(0xFF6A7180));
    c.drawPath(Path()..moveTo(rampe.dx + 4, rampe.dy + 6.4)..lineTo(f.right, rampe.dy + 6.4)..lineTo(f.right, f.bottom)..lineTo(rampe.dx + 6, f.bottom)..close(), Paint()..color = const Color(0xFF4A3524));
    maleHolz(s, Path()..addRect(Rect.fromLTRB(rampe.dx + 3, rampe.dy + 5.6, f.right, rampe.dy + 7)), const Color(0xFF8A6238), h: 0.3);
    c
      ..drawLine(oben, rampe, Paint()..color = const Color(0x00000000))
      ..restore();
    // Das Pult: grün gehämmertes Blech aus einer Zeit, als Farbe noch schwer war.
    final p = Path()..addRRect(RRect.fromRectAndRadius(_pult, const Radius.circular(1.8)));
    s
      ..koerper(p, const Color(0xFF4E6F62), h: 1.6, glanz: 0.2, tief: 0.35, kante: 0.4)
      ..koernung(p, 320, const Color(0x1AFFFFFF), const Color(0x22000000), r: 0.4);
    for (final o in [_pult.topLeft + const Offset(1.6, 1.6), _pult.topRight + const Offset(-1.6, 1.6), _pult.bottomLeft + const Offset(1.6, -1.6), _pult.bottomRight + const Offset(-1.6, -1.6)]) {
      maleSchraube(s, o, 0.6);
    }
    // Das Emailschild mit fünf Zeilen, und ein Kreuzchen, wo etwas fehlt.
    final e = _schild;
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(e, const Radius.circular(1.2))), const Color(0xFFF0ECDF), h: 0.6, glanz: 0.3, tief: 0.12, kante: 0.3);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(e.deflate(1), const Radius.circular(0.8))), const Color(0xFF2E5A85), 0.4);
    for (var i = 0; i < 5; i++) {
      final y = e.top + 3.4 + i * (e.height - 6.4) / 4;
      maleText(c, '${i + 1}', Offset(e.left + 2.8, y), 2.1, const Color(0xFF2E5A85), schrift: MSchriftFamilie.titel);
      s.strich(Offset(e.left + 4.8, y), Offset(e.right - z.zwischen(1.8, 4), y), const Color(0xFF3A3A3A), 0.7);
    }
    final k = Offset(e.right - 2.4, e.top + 3.4 + 1.5 * (e.height - 6.4) / 4);
    s
      ..strich(k - const Offset(0.8, 0.8), k + const Offset(0.8, 0.8), const Color(0xFF6A6A6A), 0.26)
      ..strich(k + const Offset(0.8, -0.8), k + const Offset(-0.8, 0.8), const Color(0xFF6A6A6A), 0.26);
    // Der Schlitz für den Riegel.
    final t = teile['riegel']!, mitte = t.ort + t.weg / 2;
    s
      ..koerper(eckPfad(mitte, t.weg.dx + 7, 6, 1.2), const Color(0xFF2F3A38), h: 0.3)
      ..koerper(eckPfad(mitte, t.weg.dx + 4, 2, 0.8), const Color(0xFF0E1211), h: 0);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 82), f = _fenster, t = l.t, bei = spiel.schritte.where((x) => x.art == Bedienung.halten).firstOrNull?.bei ?? 112;
    c
      ..save()
      ..clipRect(f);
    // Das Seil schwingt ein wenig, die Gondel hängt daran.
    final k = spiel.geschafft ? 1.0 : (spiel.zahl / bei).clamp(0.0, 1.02), schwankt = l.ruhig ? 0.0 : math.sin(t * 2.1) * 0.07 + 0.5 * math.exp(-l.stoss * 2) * math.sin(l.stoss * 14);
    final weg = Path()..moveTo(_seil(0).dx, _seil(0).dy);
    for (var i = 1; i <= 24; i++) {
      final q = _seil(i / 24);
      weg.lineTo(q.dx, q.dy);
    }
    weg.lineTo(_mast.dx, _mast.dy);
    s
      ..linie(weg.shift(const Offset(0, -0.8)), const Color(0xCC0C0F18), 0.3)
      ..linie(weg, const Color(0xCC0C0F18), 0.24);
    // Oben brennt ein Licht. Wenn jemand antwortet, geht es kurz an und aus.
    final o = _seil(0) + const Offset(-2.4, 0.4), hell = l.antwort < 0.5 ? 1.0 - l.antwort : 0.25;
    s
      ..kreis(o, 0.8, Color.fromRGBO(255, 214, 130, 0.5 + 0.5 * hell))
      ..hauch(o, 3 + 5 * hell, Color.fromRGBO(255, 214, 130, 0.35 + 0.5 * hell));
    final q = _seil(k), gross = (hoch ? 0.62 : 0.8) * (0.5 + 0.5 * k);
    c
      ..save()
      ..translate(q.dx, q.dy)
      ..scale(gross)
      ..rotate(schwankt);
    s
      ..strich(Offset.zero, const Offset(0, 5), const Color(0xFF15181F), 0.6)
      ..kreis(Offset.zero, 0.9, const Color(0xFF2A2D35))
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-5.6, 6, 5.6, 14), const Radius.circular(1))), const Color(0xFFB4502E), h: 0, glanz: 0.25, tief: 0.35)
      ..koerper(Path()..moveTo(-6.6, 6.4)..quadraticBezierTo(0, 1.6, 6.6, 6.4)..close(), const Color(0xFFEDF2F8), h: 0)
      ..koerper(eckPfad(const Offset(0, 9.4), 8.4, 3.4, 0.4), const Color(0xFF2A2018), h: 0);
    c.restore();
    // Schnee, mal näher, mal weiter weg.
    for (var i = 0; i < 70; i++) {
      final v = 3 + (i % 5) * 1.6, x = f.left + ((i * 37.7 + (l.ruhig ? 0 : t) * (1.4 + i % 3) + 2 * math.sin(t * 0.7 + i)) % f.width), y = f.top + ((i * 23.3 + (l.ruhig ? 0 : t) * v) % f.height);
      c.drawCircle(Offset(x, y), 0.14 + (i % 5) * 0.075, Paint()..color = const Color(0xCCFFFFFF));
    }
    c.restore();
    // Sprossen und Spiegelung.
    s
      ..koerper(Path()..addRect(Rect.fromCenter(center: f.center, width: 1.1, height: f.height)), const Color(0xFF9A7146), h: 0.2)
      ..koerper(Path()..addRect(Rect.fromCenter(center: Offset(f.center.dx, f.bottom + 0.4), width: f.width + 3, height: 1.8)), const Color(0xFFAD8350), h: 0.5);
    c.drawPath(vieleck([f.topLeft + const Offset(4, 0), f.topLeft + const Offset(9, 0), f.topLeft + Offset(1, f.height * 0.6), f.topLeft + Offset(0, f.height * 0.6), f.topLeft + Offset(0, f.height * 0.36)]), Paint()..color = const Color(0x14FFFFFF));
    // Das Zählwerk, drei Klappen.
    s.koerper(eckPfad(_zaehler, 19, 9.4, 1), const Color(0xFF23282A), h: 0.6, kante: 0.3);
    final n = spiel.geschafft ? bei.round() : spiel.zahl.floor();
    for (var i = 0; i < 3; i++) {
      final m = _zaehler + Offset((i - 1) * 5.8, 0);
      s.koerper(eckPfad(m, 5, 7.4, 0.5), const Color(0xFFF0E9D6), h: 0, glanz: 0.1, tief: 0.14);
      maleText(c, n.toString().padLeft(3, '0')[i], m, 5.8, const Color(0xFF1D1A16), schrift: MSchriftFamilie.titel);
      s.strich(m - const Offset(2.4, 0), m + const Offset(2.4, 0), const Color(0x55000000), 0.22);
    }
    // Die Klingel und ihr Zug.
    final zug = teile['glocke']!, unten = zug.ort + zug.weg * l.seil + Offset(math.sin(t * 40) * 0.5 * (l.wackelt['glocke'] ?? 0), 0), schlag = math.exp(-l.schlag * 4) * math.sin(l.schlag * 32) * 0.16;
    s.strang(Path()..moveTo(_glocke.dx, _glocke.dy + 1)..lineTo(unten.dx, unten.dy), const Color(0xFFD9C08C), 0.7, h: 0.5);
    c
      ..save()
      ..translate(_glocke.dx, _glocke.dy - 4)
      ..rotate(schlag);
    s
      ..metall(Path()..moveTo(-6, 6)..cubicTo(-5.4, 1, -4.4, -2.6, 0, -2.6)..cubicTo(4.4, -2.6, 5.4, 1, 6, 6)..quadraticBezierTo(0, 7.8, -6, 6)..close(), const Color(0xFFD9A544), h: 0.9)
      ..metall(kreisPfad(const Offset(0, -3.2), 1.2), const Color(0xFFC08D34), h: 0.3);
    c.restore();
    if (l.schlag < 0.6) s.linie(kreisPfad(_glocke, 6 + 9 * l.schlag), Color.fromRGBO(255, 224, 150, 0.7 * (1 - l.schlag / 0.6)), 0.3);
    s
      ..koerper(gedreht(Path()..moveTo(-2, 0)..quadraticBezierTo(0, -2.6, 2, 0)..quadraticBezierTo(2.6, 3.4, 0, 4.4)..quadraticBezierTo(-2.6, 3.4, -2, 0)..close(), 0, unten), const Color(0xFF8A3A2A), h: 0.9, glanz: 0.4)
      ..kreis(unten + const Offset(-0.7, 0.6), 0.5, const Color(0x77FFFFFF));
    // Der Riegel gleitet, die Bremse will sachte bewegt werden.
    final r = teile['riegel']!, ro = r.ort + r.weg * spiel.wert('riegel') + Offset(0, math.sin(t * 40) * 0.5 * (l.wackelt['riegel'] ?? 0));
    s
      ..metall(eckPfad(ro + const Offset(-1, 0), 8, 2.6, 0.8), const Color(0xFFB9BEC0), h: 0.5)
      ..koerper(kreisPfad(ro, 2.4), const Color(0xFFD9A544), h: 1, glanz: 0.5, tief: 0.4)
      ..kreis(ro - const Offset(0.7, 0.8), 0.6, const Color(0x88FFFFFF));
    final b = teile['bremse']!;
    maleHebel(c, b.ort, b.ort + b.weg, b.ort + b.weg * spiel.wert('bremse') + Offset(math.sin(t * 40) * 0.5 * (l.wackelt['bremse'] ?? 0), 0), const Color(0xFF23282A));
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final f = _fenster, o = ecke + f.center * m, u = ecke + Offset(_pult.center.dx, _pult.top + 6) * m;
    c
      ..drawRect(Offset.zero & g, Paint()..blendMode = BlendMode.softLight..shader = ui.Gradient.radial(u, 60 * m, const [Color(0x88FFCB82), Color(0x00FFCB82)]))
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o + (u - o) * 0.5, g.longestSide * 0.72, const [Color(0x00000000), Color(0x99070608)], const [0.45, 1]));
  }
}
