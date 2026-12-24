import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../stil/stil.dart' show MSchriftFamilie;
import '../../ui/widgets/portrait.dart';
import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube, maleText;
import 'maschinen.dart';
import 'stift.dart';

/// Hubers Reich am Ende des Zugs: Fahrgäste hinter Glas, sechs Kisten, Bremse, Laterne, Pfeife und der Boden, den er fragt.
class Abfahrt extends Maschinenbild {
  Abfahrt(Rect frei, Size g) : super(frei, g, const Size(50, 78), const Size(106, 55));

  Rect get _fenster => hoch ? const Rect.fromLTRB(1.6, 2, 48.4, 22) : const Rect.fromLTRB(2, 2.4, 73, 20);
  Rect get _kisten => hoch ? const Rect.fromLTRB(2, 30, 30, 51.6) : const Rect.fromLTRB(3, 27, 38, 52);
  Offset get _bremse => hoch ? const Offset(40, 40) : const Offset(52.5, 39);
  Offset get _laterne => hoch ? const Offset(9.4, 63.4) : const Offset(72, 40);
  Offset get _pfeife => hoch ? const Offset(24, 62.4) : const Offset(85, 13.5);
  Offset get _boden => hoch ? const Offset(40.4, 66) : const Offset(94, 45);

  static const _koepfe = 7;
  Offset _kopf(int i) => i < _koepfe
      ? Offset(_fenster.left + _fenster.width * (0.075 + 0.142 * i), _fenster.bottom - _fenster.height * (hoch ? 0.46 : 0.42))
      : Offset(_fenster.left + _fenster.width * 0.5, _fenster.bottom - _fenster.height * 0.08);
  double get _gross => math.min(_fenster.width / 5.4, _fenster.height * 0.86);

  @override
  late final teile = {
    for (var i = 0; i <= _koepfe; i++) 'gast${i + 1}': Maschinenteil(_kopf(i), griff: hoch ? 3.6 : 5),
    'gurt': Maschinenteil(Offset(_kisten.left + 1, _kisten.center.dy + 0.6), weg: Offset(_kisten.width - 1, 0), griff: 6.5),
    'bremse': Maschinenteil(_bremse, griff: 10),
    'laterne': Maschinenteil(_laterne, griff: 7.5),
    'pfeife': Maschinenteil(_pfeife, griff: 6.5),
    'boden': Maschinenteil(_boden, griff: 8.5),
  };

  @override
  String get rundenklang => 'szene_quietschen';

  @override
  String klang(String teil) => switch (teil) {
    'gurt' => 'hand_gurt',
    'bremse' => 'hand_bremse',
    'laterne' => 'schalter',
    'pfeife' => 'stufe',
    'boden' => 'erfolg',
    _ => 'tippen',
  };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => {
    if (s.gedrueckt && s.jetzt?.teil == 'pfeife') 'quelle_pfeifton': (laut: 0.35, tonhoehe: 1.5),
    if (s.gedrueckt && s.jetzt?.teil == 'boden' || s.geschafft) 'quelle_seilrad': (laut: s.geschafft ? 0.55 : 0.12 + 0.3 * s.wert('boden'), tonhoehe: 0.6),
  };

  final _bilder = <int, ui.Image>{};

  @override
  void dispose() {
    for (final b in _bilder.values) {
      b.dispose();
    }
    _bilder.clear();
  }

  ui.Image _portraet(LookDef look, int i, PortraitStimmung s) => _bilder.putIfAbsent(i * 2 + (s == PortraitStimmung.freundlich ? 1 : 0), () => rastere(const Size.square(150), (c) => PortraitPainter(look: look, background: false, stimmung: s).paint(c, const Size.square(150))));

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 461), z = s.z;
    // Grün gestrichenes Holz, unten dunkler, wie es sich für einen Dienstwagen gehört.
    final leiste = hoch ? 26.2 : 23.5;
    for (var x = alles.left - 1, i = 0; x < alles.right + 6; x += 5.4, i++) {
      final r = Rect.fromLTWH(x, alles.top - 1, 5.2, alles.height + 2);
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.topRight, const [Color(0xFF4E7566), Color(0xFF3F6256), Color(0xFF2C463D)], const [0, 0.86, 1]));
      for (var k = 0; k < 4; k++) {
        final y = z.zwischen(alles.top, alles.bottom), lang = z.zwischen(4, 14);
        s.linie(Path()..moveTo(x + z.zwischen(0.6, 4.6), y)..relativeQuadraticBezierTo(z.zwischen(-0.4, 0.4), lang / 2, 0, lang), const Color(0x1E10201A), 0.2);
      }
    }
    maleHolz(s, eckPfad(Offset(alles.center.dx, leiste), alles.width + 4, 2, 0.4), const Color(0xFF7A4C28), h: 0.8);
    // Der Rahmen um das Fenster zum Wagen.
    final f = _fenster;
    s
      ..schatten(Path()..addRRect(RRect.fromRectAndRadius(f.inflate(1.5), const Radius.circular(1.4))), h: 1)
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(f.inflate(1.5), const Radius.circular(1.4))), const Color(0xFFC49A4C), h: 0.4);
    for (final o in [f.topLeft, f.topRight, f.bottomLeft, f.bottomRight]) {
      maleSchraube(s, o + Offset(o.dx < f.center.dx ? -0.7 : 0.7, o.dy < f.center.dy ? -0.7 : 0.7), 0.42);
    }
    // Drei Haken und das Brett mit der Bremse.
    s
      ..metall(kreisPfad(_bremse, 9.8), const Color(0xFF5B5E60), h: 0.8)
      ..koerper(kreisPfad(_bremse, 8.8), const Color(0xFF33403B), h: 0, glanz: 0, tief: 0.2);
    for (final o in [_laterne - const Offset(0, 8.6), _pfeife - const Offset(0, 6.6)]) {
      s
        ..metall(kreisPfad(o - const Offset(0, 0.6), 1.5), const Color(0xFFC49A4C), h: 0.4)
        ..strang(Path()..moveTo(o.dx, o.dy - 0.4)..cubicTo(o.dx, o.dy + 1.8, o.dx + 1.8, o.dy + 1.8, o.dx + 1.7, o.dy + 0.2), const Color(0xFFD8B25E), 0.7);
    }
    // Der Boden: Bohlen, von vielen Schuhen blank, und eine Messingplatte.
    final b = _boden, r = Rect.fromCenter(center: b, width: hoch ? 18 : 22, height: hoch ? 15 : 14);
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8))), const Color(0xFF7D5531), h: 1);
    for (var i = 1; i < 4; i++) {
      s.strich(Offset(r.left + 0.6, r.top + r.height * i / 4), Offset(r.right - 0.6, r.top + r.height * i / 4), const Color(0xAA2A1808), 0.35);
    }
    for (final o in [r.topLeft + const Offset(1.4, 1.4), r.topRight + const Offset(-1.4, 1.4), r.bottomLeft + const Offset(1.4, -1.4), r.bottomRight + const Offset(-1.4, -1.4)]) {
      maleSchraube(s, o, 0.45);
    }
    // Die Haken, an denen der Gurt gleich hält.
    final k = _kisten;
    for (final x in [k.left - 0.4, k.right + 0.6]) {
      s.metall(eckPfad(Offset(x, k.center.dy + 0.6), 1.6, 4.4, 0.4), const Color(0xFF9EA3A6), h: 0.5);
    }
    // Sechs Kisten, zwei Reihen, jede mit ihrem Zettel.
    const farben = [Color(0xFFB98A52), Color(0xFFA5743E), Color(0xFFC29A62)];
    final kb = k.width / 3, kh = k.height / 2;
    for (var i = 5; i >= 0; i--) {
      final q = Rect.fromLTWH(k.left + (i % 3) * kb + 0.3, k.top + (i ~/ 3) * kh + 0.2, kb - 0.6, kh - 0.4), p = Path()..addRRect(RRect.fromRectAndRadius(q, const Radius.circular(0.4)));
      maleHolz(s, p, farben[i % 3], h: 0.9);
      for (final y in [q.top + 1, q.bottom - 1]) {
        maleHolz(s, eckPfad(Offset(q.center.dx, y), q.width, 1.5, 0.2), ton(farben[i % 3], 0.08), h: 0.2);
      }
      s
        ..papier(gedreht(eckPfad(Offset.zero, 4.4, 2.8, 0.1), z.zwischen(-0.09, 0.09), q.center + const Offset(0, -1.4)), const Color(0xFFF1E6CB), h: 0.15, fasern: 8)
        ..schrift(Rect.fromCenter(center: q.center + const Offset(0, -1.4), width: 3.4, height: 1.7), 2, const Color(0xFF3A3430), breite: 0.14);
    }
  }

  /// Berge im Morgenlicht. Sobald er fährt, ziehen sie vorbei.
  void _landschaft(Canvas c, Rect f, double weg) {
    c.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF8FC4EA), Color(0xFFDDEFF8), Color(0xFFFFF1D8)], const [0, 0.62, 1]));
    void kette(double tempo, double basis, double hoehe, Color licht, Color schatten, int samen) {
      final p = Path()..moveTo(f.left, f.bottom), schnee = Path();
      const schritt = 7.0;
      final ab = -(weg * tempo) % schritt, erst = ((weg * tempo) / schritt).floor();
      for (var i = -1; i <= f.width / schritt + 2; i++) {
        double hoch(int n) => hoehe * (0.45 + 0.55 * ((math.sin((n + samen) * 12.9898) * 43758.5453) % 1).abs());
        final x = f.left + ab + i * schritt, y = f.bottom - f.height * basis - hoch(erst + i);
        final tx = x + schritt / 2, ty = f.bottom - f.height * basis - hoehe * 0.12;
        p
          ..lineTo(x, y)
          ..lineTo(tx, ty);
        schnee.addPolygon([Offset(x, y), Offset(x + 1.3, y + (ty - y) * 0.42), Offset(x + 0.4, y + (ty - y) * 0.36), Offset(x - 0.4, y + (ty - y) * 0.5), Offset(x - 1.5, y + (ty - y) * 0.44)], true);
      }
      p
        ..lineTo(f.right + 9, f.bottom)
        ..lineTo(f.left - 9, f.bottom)
        ..close();
      c
        ..drawPath(p, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, [licht, schatten]))
        ..drawPath(schnee, Paint()..color = const Color(0xEEFFFFFF));
    }

    kette(0.35, 0.36, f.height * 0.5, const Color(0xFFA9BFD6), const Color(0xFF7D97B4), 3);
    kette(0.8, 0.14, f.height * 0.42, const Color(0xFFDDE8F2), const Color(0xFF9FB6CC), 17);
  }

  void _hund(Canvas c, Offset o, double auf, double t) {
    final s = Stift(c, 466);
    c
      ..save()
      ..translate(o.dx, o.dy + 4.4 * (1 - auf))
      ..scale(hoch ? 0.8 : 0.9);
    const braun = Color(0xFFA9683A), hell = Color(0xFFF3E6CF), dunkel = Color(0xFF6E3F20);
    final ohr = 0.1 * math.sin(t * 5) * auf;
    s
      ..koerper(ovalPfad(const Offset(0, 4), 8.6, 9), hell, h: 0, tief: 0.2)
      ..koerper(ovalPfad(const Offset(0, -1), 7.4, 6.8), braun, h: 0.2, glanz: 0.2, tief: 0.25)
      ..koerper(ovalPfad(const Offset(0, 0.7), 3.9, 4), hell, h: 0, tief: 0.14)
      ..koerper(gedreht(ovalPfad(const Offset(0, 1.6), 2.4, 5), 0.42 + ohr, const Offset(-3.4, -3)), dunkel, h: 0.2)
      ..koerper(gedreht(ovalPfad(const Offset(0, 1.6), 2.4, 5), -0.42 - ohr, const Offset(3.4, -3)), dunkel, h: 0.2)
      ..koerper(ovalPfad(const Offset(0, 0.2), 1.7, 1.2), const Color(0xFF1E1614), h: 0, glanz: 0.5)
      ..linie(Path()..moveTo(-1.3, 1.7)..quadraticBezierTo(-0.5, 2.4, 0, 1.4)..quadraticBezierTo(0.5, 2.4, 1.3, 1.7), const Color(0xFF3A2418), 0.26);
    for (final x in const [-1.7, 1.7]) {
      s
        ..kreis(Offset(x, -1.7), 0.72, const Color(0xFF1E1410))
        ..kreis(Offset(x - 0.2, -1.95), 0.22, const Color(0xFFFFFFFF));
    }
    c.restore();
    // Die Pfoten liegen immer schon auf dem Fensterbrett.
    for (final x in const [-3, 3]) {
      final p = Offset(o.dx + x, _fenster.bottom - 0.9);
      s.koerper(ovalPfad(p, 2.9, 1.9), hell, h: 0.25, tief: 0.16);
      for (final d in const [-0.5, 0.45]) {
        s.strich(p + Offset(d, -0.1), p + Offset(d, 0.7), const Color(0x887A5030), 0.2);
      }
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 462), f = _fenster, t = l.ruhig ? 1.0 : l.t, faehrt = spiel.geschafft ? spiel.vorbei : 0.0;
    double ruettelt(String k) => 0.5 * math.sin(l.t * 40) * (l.wackelt[k] ?? 0);
    final gezaehlt = [for (final k in spiel.werte.keys) if (k.startsWith('gast') && spiel.wert(k) >= 1) k];
    // Fahrgäste vor dem Fenster zum Tal.
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8)));
    _landschaft(c, f, l.ruhig ? 0 : 5 * faehrt * faehrt);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(f.left, f.top, f.right, f.top + 1.2)), const Color(0xFF8A5A30), h: 0.3);
    for (var i = 0; i < math.min(_koepfe, l.gaeste.length); i++) {
      final k = 'gast${i + 1}', nr = gezaehlt.indexOf(k), da = nr >= 0, nickt = nr == gezaehlt.length - 1 ? 0.9 * math.exp(-l.runde * 4) * math.sin(l.runde * 13).abs() : 0.0;
      final o = _kopf(i) + Offset(0, (i.isEven ? 0.2 : 1.2) - nickt + (faehrt > 0 && !l.ruhig ? 0.12 * math.sin(t * 9 + i) : 0)), r = Rect.fromCenter(center: o + Offset(0, _gross * 0.1), width: _gross, height: _gross);
      final b = _portraet(l.gaeste[i], i, da ? PortraitStimmung.freundlich : PortraitStimmung.ruhig);
      c.drawImageRect(b, const Rect.fromLTWH(0, 0, 150, 150), r, Paint()..filterQuality = FilterQuality.medium);
    }
    // Die Lehne der Bank davor: roter Samt mit Knöpfen.
    final lehne = Rect.fromLTRB(f.left - 1, f.bottom - f.height * (hoch ? 0.19 : 0.1), f.right + 1, f.bottom + 1);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(lehne, const Radius.circular(1.2))), const Color(0xFF96402F), h: 0.6, glanz: 0.25, tief: 0.25);
    for (var x = f.left + 3.2; x < f.right; x += 6.4) {
      s
        ..hauch(Offset(x, lehne.top + 2.2), 2, const Color(0x44200806))
        ..kreis(Offset(x, lehne.top + 2), 0.42, const Color(0xFFD8A24E));
    }
    final hund = 'gast${_koepfe + 1}', dran = gezaehlt.contains(hund);
    _hund(c, _kopf(_koepfe) + Offset(0, dran ? -1.6 : 0), dran ? 1 - 0.6 * math.exp(-l.runde * 7) * (gezaehlt.last == hund ? 1 : 0) : 0.12, t);
    // Das Glas spiegelt ein wenig.
    c.drawPath(vieleck([Offset(f.left + f.width * 0.1, f.top), Offset(f.left + f.width * 0.2, f.top), Offset(f.left + f.width * 0.08, f.bottom), Offset(f.left - f.width * 0.02, f.bottom)]), Paint()..color = const Color(0x22FFFFFF));
    for (final (i, k) in gezaehlt.indexed) {
      final n = int.parse(k.substring(4)) - 1, o = n < _koepfe ? Offset(math.min(_kopf(n).dx + _gross * 0.2, f.right - 2.4), f.top + 3.2 + (n.isEven ? 0 : 0.8)) : Offset(_kopf(n).dx + 5, f.bottom - 2.4);
      s
        ..kreis(o, 1.7, const Color(0xE6F6EBD0))
        ..linie(kreisPfad(o, 1.7), const Color(0xFF7A4C28), 0.2);
      maleText(c, '${i + 1}', o, 2.5, const Color(0xFF3A2414), schrift: MSchriftFamilie.titel);
    }
    c.restore();
    _gurt(c, s, spiel, l);
    // Das Handrad der Bremse.
    final w = (l.winkel['bremse'] ?? 0) + 0.14 * ruettelt('bremse'), ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: _bremse, radius: 8.2))
      ..addOval(Rect.fromCircle(center: _bremse, radius: 6.3));
    for (var i = 0; i < 4; i++) {
      s.metall(gedreht(eckPfad(const Offset(3.6, 0), 6.4, 1.4, 0.5), w + i * math.pi / 2, _bremse), const Color(0xFFB03A2A), h: 0.5);
    }
    s
      ..koerper(ring, const Color(0xFFC8432F), h: 1, glanz: 0.35, tief: 0.4)
      ..metall(kreisPfad(_bremse, 1.9), const Color(0xFFB9BEC2), h: 0.4)
      ..koerper(kreisPfad(_bremse + Offset.fromDirection(w - 0.6, 7.2), 1.6), const Color(0xFF2B2626), h: 1, glanz: 0.5);
    _lampe(c, s, spiel, l, t);
    _trillerpfeife(c, spiel, l, t, ruettelt('pfeife'));
    // Die Hand auf dem Boden, und was er antwortet.
    final b = _boden, druck = spiel.gedrueckt && spiel.jetzt?.teil == 'boden', stark = spiel.geschafft ? 1.0 : spiel.wert('boden');
    if (druck || spiel.geschafft) {
      for (var i = 0; i < 3; i++) {
        final u = (t * 1.1 + i / 3) % 1;
        c.drawOval(Rect.fromCenter(center: b, width: 8 + 9 * u, height: 6 + 7 * u), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = Color.fromRGBO(255, 220, 150, 0.6 * stark * (1 - u)));
      }
    }
    _hand(c, b + Offset(ruettelt('boden') + (druck && !l.ruhig ? 0.12 * math.sin(l.t * 50) : 0), 0), druck);
  }

  void _gurt(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l) {
    final teil = teile['gurt']!, k = spiel.wert('gurt'), o = teil.ort + teil.weg * k + Offset(0, 0.6 * math.sin(l.t * 40) * (l.wackelt['gurt'] ?? 0)), y = teil.ort.dy, haengt = 6.0 * (1 - k);
    final p = Path()
      ..moveTo(_kisten.left - 0.4, y)
      ..quadraticBezierTo((_kisten.left + o.dx) / 2, y + haengt * 0.5, o.dx, o.dy);
    s
      ..strang(p, const Color(0xFF6B4A2C), 2.2, h: 0.6, glanz: false)
      ..linie(p, const Color(0x88E8D3A2), 0.16)
      ..metall(eckPfad(o, 3.4, 3.8, 0.7), const Color(0xFFD8B25E), h: 0.8)
      ..koerper(eckPfad(o, 1.6, 2, 0.3), const Color(0xFF4A3420), h: 0);
    if (k < 0.05) {
      // Lose hängt das Ende herunter.
      s.strang(Path()..moveTo(o.dx, o.dy + 1.6)..quadraticBezierTo(o.dx + 1.6, o.dy + 5, o.dx + 0.2, o.dy + 8), const Color(0xFF6B4A2C), 1.8, h: 0.4, glanz: false);
    }
  }

  void _lampe(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l, double t) {
    final o = _laterne, k = spiel.wert('laterne'), w = 0.05 * math.sin(l.t * 40) * (l.wackelt['laterne'] ?? 0);
    const rot = Color(0xFFE5432E), gruen = Color(0xFF3FD477);
    c
      ..save()
      ..translate(o.dx, o.dy - 8)
      ..rotate(w + (spiel.geschafft && !l.ruhig ? 0.04 * math.sin(t * 3) : 0));
    s
      ..strang(Path()..moveTo(-3.6, 5)..cubicTo(-3.6, -1.6, 3.6, -1.6, 3.6, 5), const Color(0xFF8F9497), 0.6)
      ..metall(vieleck(const [Offset(-3.4, 4.4), Offset(-1.6, 2.2), Offset(1.6, 2.2), Offset(3.4, 4.4)]), const Color(0xFF4A5054), h: 0.5)
      ..metall(eckPfad(const Offset(0, 9), 9, 9.2, 1), const Color(0xFF5A6166), h: 1)
      ..metall(eckPfad(const Offset(0, 14.4), 10.4, 1.8, 0.6), const Color(0xFF4A5054), h: 0.5);
    // Die Scheibe dreht sich: erst Rot, dann eine schmale Kante, dann Grün.
    final cos = math.cos(k * math.pi), f = cos > 0 ? rot : gruen, b = 6.4 * math.max(0.06, cos.abs());
    s
      ..koerper(kreisPfad(const Offset(0, 9), 3.8), const Color(0xFF14100E), h: 0)
      ..koerper(ovalPfad(const Offset(0, 9), b, 6.4), f, h: 0, glanz: 0.5, tief: 0.3)
      ..hauch(const Offset(0, 9), 8.5, f.withValues(alpha: 0.5 * cos.abs()))
      ..kreis(Offset(-b * 0.18, 7.8), 0.8 * cos.abs(), const Color(0xAAFFFFFF));
    c.restore();
  }

  void _trillerpfeife(Canvas c, MaschinenSpiel spiel, Maschinenlage l, double t, double wackelt) {
    final o = _pfeife + Offset(wackelt, 0), blaest = spiel.gedrueckt && spiel.jetzt?.teil == 'pfeife', s = Stift(c, 464);
    s.strang(Path()..moveTo(_pfeife.dx + 0.8, _pfeife.dy - 5.6)..quadraticBezierTo(o.dx + 3.4, o.dy - 4, o.dx + 3.5, o.dy - 0.8), const Color(0xFFB9BEC2), 0.4);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(blaest && !l.ruhig ? 0.03 * math.sin(l.t * 60) : 0);
    s
      ..metall(
        Path()
          ..moveTo(-6, -1.7)
          ..lineTo(1, -2.4)
          ..arcToPoint(const Offset(1, 3.6), radius: const Radius.circular(3), clockwise: true)
          ..arcToPoint(const Offset(-1.8, 0.9), radius: const Radius.circular(3), clockwise: true)
          ..lineTo(-6, 0.7)
          ..close(),
        const Color(0xFFE0BE62),
        h: 0.8,
      )
      ..koerper(vieleck(const [Offset(-2.6, -2.1), Offset(-0.8, -2.25), Offset(-1.2, -0.9)]), const Color(0xFF3A2A14), h: 0)
      ..koerper(kreisPfad(const Offset(1, 0.6), 1.2), const Color(0xFF8A6A2E), h: 0, glanz: 0.3)
      ..metall(kreisPfad(const Offset(4.1, -0.4), 0.8), const Color(0xFFB9BEC2), h: 0.2);
    c.restore();
    if (blaest) {
      for (var i = 0; i < 3; i++) {
        final u = (t * 2 + i / 3) % 1;
        c.drawArc(Rect.fromCircle(center: o + const Offset(-1.8, -2), radius: 2 + 7 * u), -2.5, 1.9, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 244, 214, 0.85 * (1 - u)));
      }
    }
  }

  /// Eine aufgelegte Hand, von oben gesehen. Solange niemand drückt, ist es nur ein blanker Abdruck im Holz.
  void _hand(Canvas c, Offset o, bool druck) {
    final p = Path()..addOval(Rect.fromCenter(center: const Offset(0, 1.6), width: 5.6, height: 6));
    for (final (x, y, w, lang) in const [(-2.3, -1.4, -0.24, 5.0), (-0.8, -2.4, -0.06, 5.8), (0.8, -2.3, 0.08, 5.5), (2.2, -1.2, 0.26, 4.6), (-3.5, 1.4, -0.95, 4.2)]) {
      p.addPath(gedreht(eckPfad(Offset(0, -lang * 0.28), 1.6, lang, 0.8), w, Offset(x, y)), Offset.zero);
    }
    c
      ..save()
      ..translate(o.dx, o.dy);
    final s = Stift(c, 465);
    if (druck) {
      s.koerper(p, const Color(0xFFE2B48E), h: 0.5, glanz: 0.18, tief: 0.24, kante: 0);
    } else {
      c.drawPath(p, Paint()..color = const Color(0x66FFE6B8));
    }
    c.restore();
  }
}
