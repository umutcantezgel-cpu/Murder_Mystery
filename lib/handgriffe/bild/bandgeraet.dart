import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleBlech, maleHolz, maleSchraube;
import 'maschinen.dart';
import 'stift.dart';

/// Das Tonbandgerät im Archiv, von oben. Sechs Tasten, davon fünf ohne Beschriftung.
class Bandgeraet extends Maschinenbild {
  Bandgeraet(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  Rect get _kasten => hoch ? const Rect.fromLTRB(0.6, 0, 49.4, 53) : const Rect.fromLTRB(1, 0, 73, 48);
  Offset get _links => hoch ? const Offset(13, 14.4) : const Offset(16.4, 15);
  Offset get _rechts => hoch ? const Offset(37, 14.4) : const Offset(46.4, 15);
  Offset get _kopf => hoch ? const Offset(25, 34.4) : const Offset(31.4, 35.6);
  Offset get _schachtel => hoch ? const Offset(14, 65) : const Offset(90, 14);
  Offset _taste(int i) => hoch ? Offset(6.7 + 7.32 * i, 47) : Offset(66, 5.8 + 7.3 * i);
  static const _r = 10.8;

  /// Hier kommt das Band von der vollen Spule, hier wird es aufgewickelt.
  Offset get _ab => _links + const Offset(-6.6, 7);
  Offset get _bis => _kopf + Offset(hoch ? -13.4 : -17, 1.4);
  Offset get _drueben => _kopf + Offset(hoch ? 14 : 18, 1);

  @override
  late final teile = {
    'spule': Maschinenteil(_schachtel, weg: _links - _schachtel, griff: 11, naehe: 9),
    'anfang': Maschinenteil(_ab, weg: _bis - _ab, griff: 6.5),
    'schlitz': Maschinenteil(_bis, weg: _drueben - _bis, griff: 6.5),
    'wickel': Maschinenteil(_rechts, griff: 11.5),
    for (var i = 0; i < 6; i++) 'taste${i + 1}': Maschinenteil(_taste(i), griff: 3.6),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'spule' => s.wert('spule') < 1,
    'anfang' => s.wert('spule') >= 1 && s.wert('anfang') < 1,
    'schlitz' => s.wert('anfang') >= 1 && s.wert('schlitz') < 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) {
    'spule' => 'rad',
    'anfang' || 'schlitz' => 'hand_band',
    'wickel' => 'spule',
    _ => 'bandtaste',
  };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => s.wert('taste3') < 1 ? const {} : {'quelle_band': (laut: 0.5, tonhoehe: 1)};

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 501), z = s.z, k = _kasten;
    // Der Archivtisch, grünes Linoleum mit alten Rändern von Tassen.
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(k.center, alles.longestSide * 0.7, const [Color(0xFF6E7F68), Color(0xFF4A5A49), Color(0xFF28332A)], const [0, 0.6, 1]));
    s.koernung(Path()..addRect(alles), 900, const Color(0x14FFFFFF), const Color(0x22000000), r: 0.12);
    for (final (o, r) in [(alles.bottomRight - const Offset(9, 8), 4.4), (alles.topRight + const Offset(-6, 8), 3.8)]) {
      c.drawArc(Rect.fromCircle(center: o, radius: r), 0.4, 5, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0x44301C0C));
    }
    // Der Kasten: Nussholz außen, Hammerschlag innen.
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(k, const Radius.circular(2.4))), const Color(0xFF6E4526), h: 2);
    maleBlech(s, Path()..addRRect(RRect.fromRectAndRadius(k.deflate(1.7), const Radius.circular(1.6))), const Color(0xFFD9D2BE));
    for (final o in [k.topLeft + const Offset(3.2, 3.2), k.topRight + const Offset(-3.2, 3.2), k.bottomLeft + const Offset(3.2, -3.2), k.bottomRight + const Offset(-3.2, -3.2)]) {
      maleSchraube(s, o, 0.6);
    }
    for (final o in [_links, _rechts]) {
      s
        ..koerper(kreisPfad(o, _r + 0.5), const Color(0xFFB9B19A), h: 0, glanz: -0.12, tief: -0.16)
        ..metall(kreisPfad(o, 2.6), const Color(0xFF9EA3A6), h: 0.6);
      for (var i = 0; i < 3; i++) {
        s.metall(gedreht(eckPfad(const Offset(2.2, 0), 2.4, 0.9, 0.3), i * math.pi * 2 / 3 - math.pi / 2, o), const Color(0xFFC9CDD0), h: 0.4);
      }
    }
    // Zwei Umlenkrollen und der Kopfträger mit seinem Schlitz.
    for (final o in [_bis, _drueben]) {
      s
        ..metall(kreisPfad(o + const Offset(0, -2.6), 1.9), const Color(0xFFB9BEC2), h: 0.7)
        ..kreis(o + const Offset(0, -2.6), 0.6, const Color(0xFF3A3C3E));
    }
    final t = eckPfad(_kopf, hoch ? 18 : 22, 8.4, 1.6);
    s
      ..koerper(t, const Color(0xFF3E4246), h: 1.2, glanz: 0.25)
      ..koerper(eckPfad(_kopf + const Offset(0, 1.2), hoch ? 18 : 22, 1.3), const Color(0xFF0E0F11), h: 0, glanz: 0)
      ..metall(eckPfad(_kopf + const Offset(-4, -1.2), 3, 3.6, 0.5), const Color(0xFFD5D9DC), h: 0.2)
      ..metall(eckPfad(_kopf + const Offset(0.2, -1.2), 3, 3.6, 0.5), const Color(0xFFD5D9DC), h: 0.2)
      ..metall(eckPfad(_kopf + const Offset(4.4, -1.2), 3, 3.6, 0.5), const Color(0xFFD5D9DC), h: 0.2);
    // Das Zettelchen an der sechsten Taste.
    final n = _taste(5) + (hoch ? const Offset(-1.4, -6.1) : const Offset(-9.6, 0.4));
    s.papier(gedreht(eckPfad(Offset.zero, hoch ? 7.4 : 9.4, 2.9, 0.1), -0.04, n), const Color(0xFFF3E9CE), h: 0.2, fasern: 10);
    s.schrift(Rect.fromCenter(center: n, width: hoch ? 5.6 : 7, height: 1.5), 1, const Color(0xFF56524C), breite: 0.2);
    // Die offene Schachtel und die Karte in Lenz' Schrift.
    final b = _schachtel, sch = eckPfad(b, 25, hoch ? 23 : 25, 0.6);
    s
      ..koerper(sch, const Color(0xFFB08B5E), h: 1.2, glanz: 0.15)
      ..koerper(eckPfad(b, 23, hoch ? 21 : 23, 0.4), const Color(0xFF7A5C3A), h: 0, glanz: -0.15, tief: -0.1);
    final q = hoch ? const Offset(38.6, 64) : const Offset(90, 35.6);
    c
      ..save()
      ..translate(q.dx, q.dy)
      ..rotate(0.06);
    s
      ..papier(eckPfad(Offset.zero, hoch ? 19 : 26, hoch ? 15 : 15.4, 0.2), const Color(0xFFF4EAD2), h: 0.4)
      ..schrift(Rect.fromCenter(center: const Offset(0, -4.6), width: hoch ? 15 : 21, height: 2.4), 1, const Color(0xFF2B4C7A), breite: 0.24)
      ..schrift(Rect.fromCenter(center: const Offset(0, 1.8), width: hoch ? 15 : 21, height: 8.4), 4, const Color(0xFF2B4C7A), breite: 0.17);
    c.restore();
    for (var i = 0; i < 24; i++) {
      s.kreis(Offset(z.zwischen(k.left + 3, k.right - 3), z.zwischen(k.top + 3, k.bottom - 3)), 0.12, const Color(0x33403420));
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 502), laeuft = spiel.wert('taste3') >= 1, t = l.ruhig ? 0.0 : l.t, dreh = laeuft ? t * 2.2 : 0.0;
    double ruettelt(String k) => 0.4 * math.sin(l.t * 40) * (l.wackelt[k] ?? 0);
    final liegt = spiel.wert('spule') >= 1, wickel = spiel.wert('wickel');
    // Das Band, so weit es schon eingelegt ist.
    if (liegt) {
      final p = Path()..moveTo(_links.dx - 8.6, _links.dy + 1), an = spiel.wert('anfang'), sl = spiel.wert('schlitz');
      final Offset ende;
      if (sl < 1) {
        ende = an < 1 ? wo('anfang', spiel, l) : wo('schlitz', spiel, l);
        if (an >= 1 && (ende - _bis).distance > 1) {
          p
            ..quadraticBezierTo(_bis.dx - 3.4, _bis.dy - 6, _bis.dx - 1, _bis.dy)
            ..quadraticBezierTo((_bis.dx + ende.dx) / 2, _bis.dy + 1.4, ende.dx, ende.dy);
        } else {
          p.quadraticBezierTo(_links.dx - 9.4, (_links.dy + ende.dy) / 2 + 3, ende.dx, ende.dy);
        }
      } else {
        p
          ..lineTo(_bis.dx - 1.9, _bis.dy - 2.6)
          ..quadraticBezierTo(_bis.dx - 1.6, _bis.dy - 0.4, _bis.dx, _kopf.dy + 1.2)
          ..lineTo(_drueben.dx, _kopf.dy + 1.2)
          ..quadraticBezierTo(_drueben.dx + 1.6, _drueben.dy - 0.4, _drueben.dx + 1.9, _drueben.dy - 2.6);
        ende = Offset.lerp(_drueben + const Offset(4, 3), _rechts + const Offset(4.6, 1), wickel > 0 ? 1 : 0)!;
        p.lineTo(ende.dx, ende.dy);
      }
      s
        ..strang(p, const Color(0xFF7A4B2C), 0.9, h: 0.4)
        ..linie(p, const Color(0x66E8C49A), 0.16);
      if (wickel == 0 || sl < 1) s.koerper(gedreht(eckPfad(Offset.zero, 2.8, 1.4, 0.3), 0.5, ende), const Color(0xFFD8372D), h: 0.3);
    }
    _spule(c, _rechts + Offset(ruettelt('wickel'), 0), (l.winkel['wickel'] ?? 0) + dreh * 1.4, 3.6 + 2.2 * wickel);
    if (liegt) _spule(c, _links, -(l.winkel['wickel'] ?? 0) * 0.6 + dreh, 9.4 - 0.6 * wickel);
    for (var i = 0; i < 6; i++) {
      final k = 'taste${i + 1}', unten = i == 2 && laeuft ? 1.0 : (l.wackelt[k] ?? 0), o = _taste(i) + Offset(0, 0.7 * unten);
      s
        ..koerper(eckPfad(_taste(i) + const Offset(0, 0.5), hoch ? 6.4 : 8, hoch ? 7.2 : 6.6, 0.8), const Color(0xFF2B2C30), h: 0, glanz: 0)
        ..koerper(eckPfad(o, hoch ? 5.6 : 7.2, hoch ? 6.2 : 5.6, 0.9), i == 2 && laeuft ? const Color(0xFFF4DFA6) : const Color(0xFFEDE6D3), h: 0.8 * (1 - unten), glanz: 0.35, tief: 0.2);
      if (i == 5) s.strich(o + const Offset(-1.2, 1.6), o + const Offset(1.2, 1.6), const Color(0x66A03020), 0.3);
    }
    // Der Pegel: ein grünes Auge, das bei Musik blinzelt.
    final a = hoch ? const Offset(25, 25.4) : const Offset(31.4, 23.4), auf = laeuft ? 0.35 + 0.3 * math.sin(t * 7).abs() + 0.2 * math.sin(t * 3.1).abs() : 0.0;
    s
      ..metall(kreisPfad(a, 2.7), const Color(0xFFB9BEC2), h: 0.4)
      ..koerper(kreisPfad(a, 2.1), laeuft ? const Color(0xFF1C4A32) : const Color(0xFF14201A), h: 0, glanz: 0.2);
    if (laeuft) {
      c
        ..drawArc(Rect.fromCircle(center: a, radius: 1.9), -math.pi / 2 + auf, 2 * math.pi - 2 * auf, true, Paint()..color = const Color(0xFF63E08C))
        ..drawCircle(a, 0.7, Paint()..color = const Color(0xFF10241A));
      s.hauch(a, 6, const Color(0x4463E08C));
      for (var i = 0; i < 4 && !l.ruhig; i++) {
        final u = (t * 0.3 + i / 4) % 1, o = _kopf + Offset(math.sin(i * 2.3 + u * 4) * 9, -3 - 26 * u);
        _note(c, o, 1.3, Color.fromRGBO(60, 44, 30, 0.75 * math.sin(u * math.pi)), i.isEven);
      }
    }
    if (!liegt) {
      final hand = l.hand == 'spule';
      if (hand) c.drawCircle(wo('spule', spiel, l) + const Offset(1.4, 3), 10.4, Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5));
      _spule(c, wo('spule', spiel, l) + Offset(ruettelt('spule'), 0), 0.4, 9.4);
    }
  }

  void _note(Canvas c, Offset o, double k, Color f, bool doppelt) {
    final p = Paint()..color = f, h = Paint()..color = f..strokeWidth = 0.34 * k..style = PaintingStyle.stroke;
    c
      ..drawOval(Rect.fromCenter(center: o, width: 1.7 * k, height: 1.2 * k), p)
      ..drawLine(o + Offset(0.75 * k, 0), o + Offset(0.75 * k, -3.6 * k), h);
    if (doppelt) {
      c
        ..drawOval(Rect.fromCenter(center: o + Offset(3 * k, -0.4 * k), width: 1.7 * k, height: 1.2 * k), p)
        ..drawLine(o + Offset(3.75 * k, -0.4 * k), o + Offset(3.75 * k, -4 * k), h)
        ..drawLine(o + Offset(0.75 * k, -3.6 * k), o + Offset(3.75 * k, -4 * k), h..strokeWidth = 0.7 * k);
    } else {
      c.drawLine(o + Offset(0.75 * k, -3.6 * k), o + Offset(2 * k, -2.2 * k), h);
    }
  }

  /// Eine Spule aus Metall, [voll] ist der Rand des Bandes darauf.
  void _spule(Canvas c, Offset o, double w, double voll) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    final s = Stift(c, 503);
    s
      ..koerper(kreisPfad(Offset.zero, _r), const Color(0x33E8EEF2), h: 0.8, glanz: 0, tief: 0)
      ..koerper(kreisPfad(Offset.zero, voll), const Color(0xFF5E3820), h: 0.3, glanz: 0.12, tief: 0.2);
    for (var r = 3.4; r < voll; r += 0.75) {
      s.linie(kreisPfad(Offset.zero, r), const Color(0x44C99868), 0.1);
    }
    c.rotate(w);
    // Drei Fenster im Flansch.
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: _r));
    for (var i = 0; i < 3; i++) {
      final a = i * 2 * math.pi / 3;
      p.addPath(
        Path()
          ..moveTo(math.cos(a - 0.62) * 4, math.sin(a - 0.62) * 4)
          ..lineTo(math.cos(a - 0.78) * 9.2, math.sin(a - 0.78) * 9.2)
          ..arcTo(Rect.fromCircle(center: Offset.zero, radius: 9.2), a - 0.78, 1.56, false)
          ..lineTo(math.cos(a + 0.62) * 4, math.sin(a + 0.62) * 4)
          ..arcTo(Rect.fromCircle(center: Offset.zero, radius: 4), a + 0.62, -1.24, false)
          ..close(),
        Offset.zero,
      );
    }
    s
      ..metall(p, const Color(0xFFC3C8CC), h: 0.2)
      ..metall(kreisPfad(Offset.zero, 2.4), const Color(0xFF9EA3A6), h: 0.2);
    for (var i = 0; i < 3; i++) {
      s.koerper(gedreht(eckPfad(const Offset(1.4, 0), 1.6, 0.8, 0.2), i * 2 * math.pi / 3 - math.pi / 2, Offset.zero), const Color(0xFF2B2C30), h: 0, glanz: 0);
    }
    c.restore();
  }
}
