import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/figure_painter.dart';
import '../../stil/stil.dart' show MSchriftFamilie;
import '../dunkelgang_spiel.dart';
import 'stift.dart';

/// Von wo man in den Keller sieht. Maße in Metern, der Weg führt in die Tiefe.
class Gangblick {
  Gangblick(this.g, {required this.tiefe, this.dreh = 0, this.neigung = 0, this.seite = 0, this.wipp = 0});

  final Size g;

  /// Wie tief die Kamera schon im Raum steht, wie weit sie zur Seite sieht und wie weit nach unten.
  final double tiefe, dreh, neigung, seite, wipp;

  static const auge = 1.5;
  late final hoch = g.height > g.width;
  late final brenn = math.min(g.width * 1.05, g.height * 0.95);
  late final horizont = g.height * (hoch ? 0.42 : 0.4) - neigung * g.height * 0.24 + wipp;
  double mass(double z) => brenn / math.max(z - tiefe, 0.05);
  Offset ort(double x, double y, double z) {
    final s = mass(z);
    return Offset(g.width / 2 + (x - seite) * s + dreh * g.width, horizont + (auge - y) * s);
  }

  /// Der Punkt in der Ebene [z], auf den [p] am Schirm zeigt.
  Offset zurueck(Offset p, double z) {
    final s = mass(z);
    return Offset((p.dx - g.width / 2 - dreh * g.width) / s + seite, auge - (p.dy - horizont) / s);
  }
}

/// Was der Maler über die Leute wissen muss.
class Gangleute {
  const Gangleute({required this.ich, required this.packt, required this.haelt, required this.gaeste});

  final FigureLook ich, packt, haelt;
  final List<FigureLook> gaeste;
}

/// Alles, was sich zwischen zwei Bildern ändert.
class Gangstand {
  const Gangstand({required this.spiel, required this.zeit, required this.hell, required this.schein, required this.blitz, required this.zuckt, required this.fuss, this.ruhig = false});

  final DunkelgangSpiel spiel;

  /// [hell]: das Licht im Saal, [schein]: das der Kerzen, [blitz]: der Augenblick danach, [zuckt]: ein Ruck am Gurt, [fuss]: wie weit der Tritt ist.
  final double zeit, hell, schein, blitz, zuckt, fuss;
  final bool ruhig;
}

abstract final class Gangmaler {
  /// Wo die Kamera nach jedem Schritt steht.
  static const _weg = [0.0, 0.75, 1.5, 2.2, 2.9, 3.6, 4.15, 6.2, 7, 7.8, 8.5];
  static const theke = 5.3, anrichte = 9.9, _leuchterTiefe = 10.0;
  static const _stein = Color(0xFFC09A70), _nacht = Color(0xFF07070E), _messing = Color(0xFFD9A93E), _holz = Color(0xFF7B4A2C);
  static final _figur = FigurePainter();

  static double tiefe(double schritte) {
    final i = schritte.floor().clamp(0, _weg.length - 2);
    return ui.lerpDouble(_weg[i], _weg[i + 1], Curves.easeInOut.transform((schritte - i).clamp(0.0, 1.0)))!;
  }

  /// Der Weg zurück führt in dieselbe Richtung, nur ohne Theke: Umgesehen hat sich niemand.
  static bool zurueck(DunkelgangSpiel s) => s.stueck.index > Gangstueck.schluessel.index || s.stueck == Gangstueck.schluessel && s.teil == 1;

  static Gangblick blick(Size g, Gangstand s) {
    final p = s.spiel, um = zurueck(p), nah = p.stueck == Gangstueck.greifen || p.stueck == Gangstueck.gurt || p.stueck == Gangstueck.schluessel && !um;
    final an = um ? 0.0 : ((p.gegangen - 8) / 2).clamp(0.0, 1.0), ruck = s.zuckt * math.sin(s.zeit * 40) * 0.02;
    return Gangblick(
      g,
      tiefe: um ? 1 + p.lauf * 0.8 : tiefe(p.gegangen),
      dreh: um ? 0 : (p.stueck.index < Gangstueck.licht.index ? 0 : (p.stueck == Gangstueck.licht && p.teil == 0 ? p.dreh : 0)) + ruck + (p.stueck == Gangstueck.gurt ? p.t * 0.12 - 0.02 : 0),
      neigung: 0.6 * Curves.easeInOut.transform(an) + (nah ? 0.1 : 0),
      seite: 0.12 * math.sin((um ? p.lauf : p.gegangen) * math.pi) * (s.ruhig ? 0 : 1) + (nah ? 0.08 : 0),
      wipp: s.ruhig ? 0 : -math.sin(s.fuss * math.pi) * 0.9,
    );
  }

  // -------------------------------------------------------------------- Raum

  static Color _ferne(Color f, double d) => misch(ton(f, -0.02), const Color(0xFF3A2620), (d / 12).clamp(0.0, 0.85));

  static void raum(Canvas c, Gangblick b, Gangstand s, Gangleute leute) {
    final p = s.spiel, um = zurueck(p), ganz = (Offset.zero & b.g).inflate(b.g.longestSide * 0.2), st = Stift(c, 5);
    c.drawRect(ganz, Paint()..color = const Color(0xFF3A2620));
    // Der Boden, mit Fugen, die zusammenlaufen.
    final h = b.horizont;
    c.drawRect(Rect.fromLTRB(ganz.left, h, ganz.right, ganz.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, h), Offset(0, b.g.height), const [Color(0xFF4A3026), Color(0xFFA88260)]));
    const fuge = Color(0x66301C14);
    for (var x = -3; x <= 3; x++) {
      st.strich(b.ort(x * 0.8 + 0.4, 0, b.tiefe + 11), b.ort(x * 0.8 + 0.4, 0, b.tiefe + 0.7), fuge, 0.3);
    }
    for (var z = (b.tiefe + 0.8).ceilToDouble(); z < b.tiefe + 10; z += 1) {
      st.strich(b.ort(-4, 0, z), b.ort(4, 0, z), fuge, (0.05 * b.mass(z)).clamp(0.12, 0.5));
    }
    if (!um) _zahlen(c, b, p);
    // Von hinten nach vorn: Bögen, Leute, Theke.
    final lagen = <(double, void Function())>[
      for (var i = 0; i < 6; i++) (0.9 + i * 1.95, () => _bogen(c, b, 0.9 + i * 1.95, i)),
      if (!um) (anrichte, () => _anrichte(c, b, s)),
      if (!um) (theke, () => _theke(c, b, p.stueck == Gangstueck.klappe ? p.t : (p.stueck.index > Gangstueck.klappe.index ? 1 : 0))),
      for (final (i, l) in leute.gaeste.indexed) (1.9 + (i ~/ 2) * 1.95 + (i.isOdd ? 0.35 : 0), () => _gast(c, b, l, i, s)),
      if (!um)
        for (final (x, z) in const [(-1.55, 1.2), (1.55, 1.5), (-1.5, 3.1)]) (z, () => _tafel(c, b, x, z)),
      for (final (x, z) in const [(-1.0, 1.7), (1.0, 3.6), (-1.0, 7.0)]) (z, () => _laterne(c, b, x, z, s.hell)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    for (final (z, male) in lagen) {
      if (z - b.tiefe > 0.42) male();
    }
  }

  /// Mit Kreide auf dem Boden: die Schritte, einer nach dem anderen.
  static void _zahlen(Canvas c, Gangblick b, DunkelgangSpiel p) {
    for (var i = DunkelgangSpiel.schritte; i > 0; i--) {
      final z = _weg[i] + 1.25, s = b.mass(z);
      if (z - b.tiefe < 0.8 || z > theke - 0.2 && z < theke + 0.8) continue;
      final o = b.ort(0, 0, z), t = TextPainter(text: TextSpan(text: '$i', style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 0.62 * s, height: 1, fontWeight: FontWeight.w700, color: Color.fromRGBO(255, 250, 236, i <= p.getan ? 0.3 : 0.85))), textDirection: TextDirection.ltr)..layout();
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(1, 0.42);
      t.paint(c, Offset(-t.width / 2, -t.height / 2));
      c.restore();
      t.dispose();
    }
  }

  static void _bogen(Canvas c, Gangblick b, double z, int i) {
    const halb = 1.95, kaempfer = 1.75;
    final l = b.ort(-halb, 0, z), r = b.ort(halb, 0, z), k = b.ort(halb, kaempfer, z).dy, s = b.mass(z), d = z - b.tiefe, f = _ferne(_stein, d);
    final ganz = (Offset.zero & b.g).inflate(24);
    final innen = Rect.fromLTRB(l.dx, k - 1.15 * s, r.dx, k + 1.15 * s);
    final wand = Path()
      ..moveTo(ganz.left - 60, ganz.top - 60)
      ..lineTo(ganz.right + 60, ganz.top - 60)
      ..lineTo(ganz.right + 60, r.dy)
      ..lineTo(r.dx, r.dy)
      ..lineTo(r.dx, k)
      ..arcTo(innen, 0, -math.pi, false)
      ..lineTo(l.dx, l.dy)
      ..lineTo(ganz.left - 60, l.dy)
      ..close();
    c.drawPath(wand, Paint()..shader = ui.Gradient.radial(Offset((l.dx + r.dx) / 2, k), math.max(3.6 * s, 1), [ton(f, 0.12), f, ton(f, -0.45)], const [0.4, 0.6, 1]));
    // Die Kante bekommt Licht, dahinter liegt Schatten.
    final kante = Path()
      ..moveTo(r.dx, r.dy)
      ..lineTo(r.dx, k)
      ..arcTo(innen, 0, -math.pi, false)
      ..lineTo(l.dx, l.dy);
    final st = Stift(c, 60 + i);
    st.linie(kante, ton(f, -0.4), 0.11 * s);
    st.linie(kante, ton(f, 0.3), 0.035 * s);
    if (d > 7) return;
    final fuge = ton(f, -0.32).withValues(alpha: 0.7), m = Offset((l.dx + r.dx) / 2, k);
    for (var n = 0; n <= 10; n++) {
      final w = -math.pi * n / 10, a = Offset(math.cos(w) * innen.width / 2, math.sin(w) * innen.height / 2);
      st.strich(m + a * 1.03, m + a * 1.25, fuge, 0.03 * s);
    }
    st.linie(Path()..addArc(Rect.fromCenter(center: m, width: innen.width * 1.25, height: innen.height * 1.25), 0, -math.pi), fuge, 0.03 * s);
    for (var n = 1; n < 4; n++) {
      final y = l.dy - n * 0.45 * s;
      st
        ..strich(Offset(l.dx, y), Offset(l.dx - (n.isOdd ? 0.75 : 0.5) * s, y), fuge, 0.03 * s)
        ..strich(Offset(r.dx, y), Offset(r.dx + (n.isEven ? 0.75 : 0.5) * s, y), fuge, 0.03 * s);
    }
  }

  static void _kiste(Canvas c, Gangblick b, double x0, double x1, double y0, double y1, double z0, double z1, Color f) {
    final st = Stift(c, 9);
    Path flaeche(List<Offset> o) => vieleck(o);
    if (x0 > b.seite) c.drawPath(flaeche([b.ort(x0, y0, z0), b.ort(x0, y1, z0), b.ort(x0, y1, z1), b.ort(x0, y0, z1)]), Paint()..color = ton(f, -0.38));
    if (x1 < b.seite) c.drawPath(flaeche([b.ort(x1, y0, z0), b.ort(x1, y1, z0), b.ort(x1, y1, z1), b.ort(x1, y0, z1)]), Paint()..color = ton(f, -0.38));
    if (y1 < Gangblick.auge) c.drawPath(flaeche([b.ort(x0, y1, z0), b.ort(x1, y1, z0), b.ort(x1, y1, z1), b.ort(x0, y1, z1)]), Paint()..color = ton(f, 0.16));
    final vorn = flaeche([b.ort(x0, y0, z0), b.ort(x1, y0, z0), b.ort(x1, y1, z0), b.ort(x0, y1, z0)]);
    c.drawPath(vorn, Paint()..color = f);
    st.strich(b.ort(x0, y1, z0), b.ort(x1, y1, z0), ton(f, 0.36), 0.02 * b.mass(z0));
  }

  static void _tafel(Canvas c, Gangblick b, double x, double z) {
    final s = b.mass(z);
    _kiste(c, b, x - 0.5, x + 0.5, 0, 0.78, z, z + 1.2, const Color(0xFFA7443A));
    _kiste(c, b, x - 0.53, x + 0.53, 0.72, 0.8, z - 0.03, z + 1.25, const Color(0xFFEFE4CC));
    final st = Stift(c, 21);
    for (final (dx, dz, f) in const [(-0.25, 0.3, Color(0xFFD98C3A)), (0.2, 0.55, Color(0xFFB5472F)), (-0.1, 0.9, Color(0xFFD98C3A))]) {
      final o = b.ort(x + dx, 0.8, z + dz), k = b.mass(z + dz);
      st
        ..koerper(ovalPfad(o, 0.24 * k, 0.09 * k), const Color(0xFFFAF4E6), h: 0.02 * s)
        ..koerper(ovalPfad(o - Offset(0, 0.03 * k), 0.13 * k, 0.09 * k), f, h: 0);
    }
  }

  static void _gast(Canvas c, Gangblick b, FigureLook l, int i, Gangstand s) {
    if (s.hell < 0.03) return;
    final z = 1.9 + (i ~/ 2) * 1.95 + (i.isOdd ? 0.35 : 0), o = b.ort(i.isEven ? -1.45 : 1.45, 0, z), k = b.mass(z) * 1.68 / 58;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    _figur.standing(c, Offset.zero, l, facing: i.isEven ? 0.1 : 1.5, ruhe: s.zeit + i * 1.7, taetigkeit: const [Taetigkeit.reden, Taetigkeit.tasse, Taetigkeit.zuhoeren, Taetigkeit.lachen][i % 4], taetigkeitsGrad: 1, taetigkeitsZeit: s.zeit + i);
    c.restore();
  }

  static void _laterne(Canvas c, Gangblick b, double x, double z, double hell) {
    final o = b.ort(x, 2.35, z), s = b.mass(z), st = Stift(c, 31);
    st
      ..strich(o - Offset(0, 1.4 * s), o - Offset(0, 0.16 * s), const Color(0xFF2A1C16), 0.025 * s)
      ..koerper(vieleck([o + Offset(-0.1, 0.16) * s, o + Offset(0.1, 0.16) * s, o + Offset(0.13, -0.1) * s, o + Offset(-0.13, -0.1) * s]), Color.lerp(const Color(0xFF3A3A48), const Color(0xFFFFE6A0), hell)!, h: 0)
      ..koerper(vieleck([o + Offset(-0.16, -0.09) * s, o + Offset(0.16, -0.09) * s, o + Offset(0, -0.22) * s]), const Color(0xFF4A342A), h: 0);
    if (hell > 0) {
      c.drawCircle(o, 1.1 * s, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(o, 1.1 * s, [Color.fromRGBO(255, 196, 96, 0.42 * hell), const Color(0x00FFC460)]));
    }
  }

  static void _theke(Canvas c, Gangblick b, double auf) {
    const l = -0.48, r = 0.48, h = 1.02;
    _kiste(c, b, -3.2, l, 0, h, theke, theke + 0.5, _holz);
    _kiste(c, b, r, 3.2, 0, h, theke, theke + 0.5, _holz);
    final st = Stift(c, 41), s = b.mass(theke);
    for (final x in [-1.5, -0.85, 0.85, 1.5]) {
      final o = b.ort(x, 0.5, theke);
      st.linie(eckPfad(o, 0.5 * s, 0.66 * s, 0.04 * s), ton(_holz, -0.35), 0.025 * s);
    }
    for (final (x, f) in const [(-1.0, Color(0xFFBFD8DC)), (-0.8, Color(0xFFBFD8DC)), (0.75, Color(0xFFBFD8DC)), (1.1, Color(0xFFB88A4A))]) {
      final o = b.ort(x, h, theke + 0.25), k = b.mass(theke + 0.25);
      st.koerper(vieleck([o + Offset(-0.035, 0) * k, o + Offset(0.035, 0) * k, o + Offset(0.05, -0.15) * k, o + Offset(-0.05, -0.15) * k]), f.withValues(alpha: 0.8), h: 0);
    }
    // Die Klappe dreht sich um ihre linke Kante, das Türchen darunter schwingt weg.
    final w = auf * 1.75, x = l + (r - l) * math.cos(w), y = h + (r - l) * math.sin(w);
    if (auf < 0.9) {
      final t = vieleck([b.ort(l, 0.08, theke), b.ort(l + (r - l) * (1 - auf), 0.08, theke), b.ort(l + (r - l) * (1 - auf), h - 0.06, theke), b.ort(l, h - 0.06, theke)]);
      c.drawPath(t, Paint()..color = ton(_holz, -0.12));
      st.linie(t, ton(_holz, -0.45), 0.025 * s);
    }
    final brett = vieleck([b.ort(l, h, theke - 0.03), b.ort(x, y, theke - 0.03), b.ort(x, y, theke + 0.5), b.ort(l, h, theke + 0.5)]);
    c.drawPath(brett, Paint()..color = ton(_holz, 0.22));
    st
      ..linie(brett, ton(_holz, -0.4), 0.02 * s)
      ..strich(b.ort(l, h - 0.02, theke - 0.03), b.ort(x, y - 0.02, theke - 0.03), ton(_holz, 0.05), 0.06 * s);
    if (auf < 0.98) {
      final o = b.ort(l + (x - l) * 0.86, h + (y - h) * 0.86, theke + 0.2);
      st.linie(ovalPfad(o, 0.13 * s, 0.05 * s), _messing, 0.03 * s);
    }
  }

  // ---------------------------------------------------------------- Anrichte

  static void _anrichte(Canvas c, Gangblick b, Gangstand s) {
    const z = anrichte, h = 0.88;
    // Die Wand dahinter.
    c.drawPath(vieleck([b.ort(-3, 0, 11), b.ort(3, 0, 11), b.ort(3, 3.4, 11), b.ort(-3, 3.4, 11)]), Paint()..color = const Color(0xFF6E4C3A));
    _kiste(c, b, -1.15, 1.15, 0, h, z, z + 0.55, const Color(0xFF6A3B22));
    final st = Stift(c, 51), m = b.mass(z);
    for (final x in [-0.75, 0.0, 0.75]) {
      st
        ..linie(eckPfad(b.ort(x, 0.42, z), 0.6 * m, 0.6 * m, 0.04 * m), const Color(0xFF46240F), 0.02 * m)
        ..kreis(b.ort(x + 0.2, 0.44, z), 0.022 * m, _messing);
    }
    // Ein Läufer, damit es festlich ist.
    c.drawPath(vieleck([b.ort(-0.95, h + 0.005, z + 0.06), b.ort(0.95, h + 0.005, z + 0.06), b.ort(0.95, h + 0.005, z + 0.46), b.ort(-0.95, h + 0.005, z + 0.46)]), Paint()..color = const Color(0xFFEDE1C6));
    final p = s.spiel, k = b.mass(_leuchterTiefe);
    for (final (i, d) in DunkelgangSpiel.dinge.indexed) {
      final a = p.fort.contains(i) ? 0.0 : 1.0;
      if (a > 0) _ding(st, i, b.ort(d.dx, h, _leuchterTiefe), k);
    }
    if (!p.kerzenAus) leuchter(c, b.ort(DunkelgangSpiel.leuchter.dx, h, _leuchterTiefe), k, s.ruhig ? 0 : s.zeit, s.schein);
  }

  /// Teller, Glas, Serviette, Schüssel.
  static void _ding(Stift st, int i, Offset o, double k) {
    switch (i) {
      case 0:
        for (var n = 0; n < 4; n++) {
          st.koerper(ovalPfad(o - Offset(0, (0.015 + n * 0.02) * k), 0.3 * k, 0.07 * k), const Color(0xFFF2EBDD), h: 0.1);
        }
      case 1:
        st
          ..koerper(vieleck([o + Offset(-0.035, 0) * k, o + Offset(0.035, 0) * k, o + Offset(0.055, -0.19) * k, o + Offset(-0.055, -0.19) * k]), const Color(0xCCBFD8DC), h: 0.1)
          ..koerper(ovalPfad(o - Offset(0, 0.09 * k), 0.075 * k, 0.03 * k), const Color(0xFFC46A3A), h: 0);
      case 2:
        st.koerper(vieleck([o + Offset(-0.1, 0) * k, o + Offset(0.1, 0) * k, o + Offset(0, -0.17) * k]), const Color(0xFFD9E3EA), h: 0.1);
      case _:
        st
          ..koerper(
            Path()
              ..moveTo(o.dx - 0.17 * k, o.dy - 0.13 * k)
              ..quadraticBezierTo(o.dx - 0.12 * k, o.dy, o.dx, o.dy)
              ..quadraticBezierTo(o.dx + 0.12 * k, o.dy, o.dx + 0.17 * k, o.dy - 0.13 * k)
              ..close(),
            const Color(0xFF7FA6B8),
            h: 0.1,
          )
          ..koerper(ovalPfad(o - Offset(0, 0.13 * k), 0.34 * k, 0.07 * k), const Color(0xFFE2A94C), h: 0);
    }
  }

  /// Drei Arme, frisch poliert, in Zentimetern. [schein]: Wie hell die Kerzen brennen.
  static void leuchter(Canvas c, Offset fuss, double k, double zeit, double schein) {
    final st = Stift(c, 61);
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..scale(k / 100);
    st.metall(ovalPfad(const Offset(0, -1), 21, 5), _messing, h: 0);
    final arme = Path()
      ..moveTo(0, -27)
      ..cubicTo(-5, -20, -17, -22, -17, -36)
      ..moveTo(0, -27)
      ..cubicTo(5, -20, 17, -22, 17, -36);
    st
      ..linie(arme, ton(_messing, -0.45), 3.4)
      ..linie(arme, _messing, 2.4)
      ..linie(arme.shift(const Offset(-0.5, -0.5)), ton(_messing, 0.55), 0.7)
      ..metall(
        Path()
          ..moveTo(-8, -2)
          ..quadraticBezierTo(-2, -6, -2.2, -14)
          ..quadraticBezierTo(-5, -18, -1.9, -22)
          ..lineTo(-1.7, -40)
          ..lineTo(1.7, -40)
          ..lineTo(1.9, -22)
          ..quadraticBezierTo(5, -18, 2.2, -14)
          ..quadraticBezierTo(2, -6, 8, -2)
          ..close(),
        _messing,
        h: 0,
      );
    for (final (i, (x, y)) in const [(-17.0, -36.0), (0.0, -40.0), (17.0, -36.0)].indexed) {
      st
        ..koerper(Path()..addRRect(RRect.fromLTRBR(x - 2.1, y - 15, x + 2.1, y, const Radius.circular(0.8))), const Color(0xFFB23A32), h: 0)
        ..metall(ovalPfad(Offset(x, y), 9, 3), _messing, h: 0)
        ..strich(Offset(x, y - 15), Offset(x, y - 16.6), const Color(0xFF2A1C14), 0.5);
      if (schein <= 0) continue;
      final hoch = 5.4 * (1 + 0.12 * math.sin(zeit * 9 + i * 2) + 0.06 * math.sin(zeit * 23 + i)), f = Offset(x + 0.4 * math.sin(zeit * 7 + i), y - 18);
      st
        ..hauch(f, 9, Color.fromRGBO(255, 176, 70, 0.55 * schein))
        ..hauch(f, 4.5, Color.fromRGBO(255, 220, 140, 0.7 * schein));
      Path flamme(double b, double h) => Path()
        ..moveTo(f.dx, f.dy - h)
        ..quadraticBezierTo(f.dx + b, f.dy + 1, f.dx, f.dy + 2.4)
        ..quadraticBezierTo(f.dx - b, f.dy + 1, f.dx, f.dy - h);
      c
        ..drawPath(flamme(3.2, hoch), Paint()..color = Color.fromRGBO(255, 196, 84, schein))
        ..drawPath(flamme(1.7, hoch * 0.6), Paint()..color = Color.fromRGBO(255, 248, 214, schein));
    }
    c.restore();
  }

  // -------------------------------------------------------------- Dunkelheit

  /// Legt die Nacht über alles. Nur um die Kerzen herum bleibt etwas übrig.
  static void nacht(Canvas c, Gangblick b, Gangstand s) {
    // Größer als der Schirm, denn beim Stolpern kippt das ganze Bild.
    final ganz = (Offset.zero & b.g).inflate(b.g.longestSide * 0.2), d = 1 - s.hell;
    if (d <= 0) return;
    final um = zurueck(s.spiel), schein = um || s.spiel.kerzenAus ? 0.0 : s.schein;
    if (schein > 0.01) {
      final o = b.ort(DunkelgangSpiel.leuchter.dx, 1.35, _leuchterTiefe), r = (b.mass(_leuchterTiefe) * 1.15 + b.g.shortestSide * 0.12) * (1 + (s.ruhig ? 0 : 0.02 * math.sin(s.zeit * 8)));
      c
        ..drawRect(ganz, Paint()..shader = ui.Gradient.radial(o, r, [_nacht.withValues(alpha: d * (1 - 0.92 * schein)), _nacht.withValues(alpha: d * (1 - 0.6 * schein)), _nacht.withValues(alpha: d * 0.97)], const [0, 0.45, 1]))
        ..drawRect(
          ganz,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(o, r * 1.1, [Color.fromRGBO(255, 160, 60, 0.24 * schein * d), const Color(0x00FFA03C)]),
        );
    } else {
      c.drawRect(ganz, Paint()..color = _nacht.withValues(alpha: d * (um ? 0.9 : 0.975)));
    }
  }

  // ------------------------------------------------------------------- Füße

  static Offset fuss(Gangblick b, bool links) {
    // Dicht vor der Theke sieht man die eigenen Füße kaum noch.
    final davor = b.tiefe < theke ? ((b.tiefe - 3.1) / 1).clamp(0.0, 1.0) : 0.0;
    return Offset(b.g.width / 2 + (links ? -1 : 1) * (b.hoch ? 8 : 9), b.g.height * (b.hoch ? 0.715 : 0.8) + davor * 15);
  }

  /// Die eigenen Schuhe von oben. Der, der eben auftritt, ist ein Stück voraus.
  static void fuesse(Canvas c, Gangblick b, Gangstand s, FigureLook ich) {
    final p = s.spiel, k = b.hoch ? 1.0 : 0.82, a = 0.22 + 0.78 * math.max(s.hell, 0);
    for (final links in [true, false]) {
      // Dran war zuletzt der andere.
      final geht = links != p.links, u = geht ? s.fuss : 0.0, kipp = p.kipp * (links ? -1 : 1);
      final o = fuss(b, links) + Offset(kipp * 1.5, -math.sin(u * math.pi) * 9 * k + p.kipp * (links ? -3 : 5)), st = Stift(c, 71);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate((links ? -0.07 : 0.07) + p.kipp * 0.16)
        ..scale(k * (1 + 0.1 * math.sin(u * math.pi)));
      Color f(Color x) => misch(_nacht, x, a);
      final schuh = Path()
        ..moveTo(-3, 4)
        ..cubicTo(-3.8, -2, -3.4, -7.6, 0, -8)
        ..cubicTo(3.4, -7.6, 3.8, -2, 3, 4)
        ..quadraticBezierTo(0, 6.4, -3, 4)
        ..close();
      st
        ..schatten(schuh, h: 1 + 1.6 * math.sin(u * math.pi), staerke: 0.5)
        ..koerper(gedreht(schuh, 0, const Offset(0, 0.5)), f(const Color(0xFFE8DEC8)), h: 0)
        ..koerper(schuh.transform((Matrix4.diagonal3Values(0.88, 0.94, 1)).storage), f(const Color(0xFF8E3B4C)), h: 0);
      for (var i = 0; i < 3; i++) {
        st.strich(Offset(-1.3, -4 + i * 1.7), Offset(1.3, -4.5 + i * 1.7), f(const Color(0xFFF4EDDC)), 0.42);
      }
      st.koerper(
        Path()
          ..moveTo(-3.6, 1.6)
          ..quadraticBezierTo(0, -0.6, 3.6, 1.6)
          ..lineTo(links ? 9 : 5, 60)
          ..lineTo(links ? -5 : -9, 60)
          ..close(),
        f(const Color(0xFF3C4A66)),
        h: 0.4,
      );
      st.linie(
        Path()
          ..moveTo(-3.5, 3.2)
          ..quadraticBezierTo(0, 1, 3.5, 3.2),
        f(const Color(0xFF28344C)),
        0.3,
      );
      c.restore();
    }
  }

  /// Zeigt, welcher Fuß dran ist.
  static void fussring(Canvas c, Gangblick b, bool links, double zeit) {
    final u = zeit % 1.2 / 1.2, f = fuss(b, links) - const Offset(0, 11), o = b.hoch ? f : Offset(f.dx, math.min(f.dy, b.g.height * 0.64));
    c
      ..drawOval(Rect.fromCenter(center: o, width: 7, height: 4.4), Paint()..color = const Color(0x55FFE3A0))
      ..drawOval(
        Rect.fromCenter(center: o, width: 7 + 6 * u, height: 4.4 + 3.6 * u),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.45
          ..color = Color.fromRGBO(255, 226, 150, 1 - u),
      );
  }

  // ------------------------------------------------------------------- Leute

  /// Das leuchtende Gesicht. Es kommt sehr schnell näher und hat selbst Angst.
  static void maske(Canvas c, Gangblick b, double t) {
    if (t <= 0.04 || t >= 1) return;
    final u = Curves.easeIn.transform(t), g = b.g, o = Offset(g.width * (0.82 - 0.32 * u), g.height * (0.36 + 0.02 * math.sin(t * 40))), r = 1.2 + g.shortestSide * 0.34 * u * u;
    c.drawCircle(o, r * 2.1, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(o, r * 2.1, const [Color(0x6688FFB0), Color(0x0088FFB0)]));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.12 * math.sin(t * 30))
      ..scale(r);
    final st = Stift(c, 81);
    st
      ..koerper(
        Path()
          ..moveTo(-1.25, 1.3)
          ..cubicTo(-1.5, -1.6, 1.5, -1.6, 1.25, 1.3)
          ..close(),
        const Color(0xFF15161F),
        h: 0,
      )
      ..kreis(const Offset(0, 0.05), 0.92, const Color(0xFFC9FFD2))
      ..kreis(const Offset(0, 0.05), 0.8, const Color(0xFFE6FFE4));
    for (final x in [-0.32, 0.32]) {
      st.koerper(ovalPfad(Offset(x, -0.12), 0.3, 0.42), const Color(0xFF10131A), h: 0);
    }
    st.linie(
      Path()
        ..moveTo(-0.42, 0.42)
        ..quadraticBezierTo(-0.1, 0.72, 0.44, 0.34),
      const Color(0xFF10131A),
      0.09,
    );
    c.restore();
  }

  static Color _imSchein(Color f, double schein) => misch(_nacht, misch(f, const Color(0xFFFFB45A), 0.18), 0.25 + 0.75 * schein);

  /// Eine Faust, die etwas festhält. Der Arm geht nach rechts.
  static void _faust(Stift st, Color haut, Color aermel, double schein) {
    final h = _imSchein(haut, schein), a = _imSchein(aermel, schein);
    st
      ..koerper(vieleck(const [Offset(6, -4), Offset(6, 4.4), Offset(96, 20), Offset(96, -15)]), a, h: 0.8)
      ..koerper(eckPfad(const Offset(6.2, 0.2), 2.4, 9, 0.8), _imSchein(const Color(0xFFF1EBDD), schein), h: 0.2)
      ..koerper(eckPfad(const Offset(0.8, 0), 9.4, 8.4, 3), h, h: 0.5);
    for (final y in [-2.1, 0.0, 2.1]) {
      st.strich(Offset(-3.6, y), Offset(0.4, y), ton(h, -0.4), 0.36);
    }
    st.koerper(gedreht(eckPfad(Offset.zero, 5.6, 2.8, 1.4), -0.5, const Offset(1.2, -3.6)), ton(h, 0.05), h: 0.2);
  }

  /// Der Gurt über der Schulter, und eine Hand, die ihn nicht loslässt.
  static void gurt(Canvas c, Gangblick b, Gangstand s, Gangleute leute) {
    final g = b.g, p = s.spiel, da = p.wartet ? 0.0 : 1.0, zug = p.stueck == Gangstueck.gurt ? p.t : 1.0, st = Stift(c, 91);
    final unten = Offset(g.width * (b.hoch ? 0.06 : 0.2) - 5 * zug, g.height * (b.hoch ? 0.88 : 1.12)), hand = Offset(g.width * (b.hoch ? 0.76 : 0.68) - 7 * zug + s.zuckt * math.sin(s.zeit * 40), g.height * (b.hoch ? 0.52 : 0.52) - 2 * zug);
    if (da == 0) return;
    final locker = 9 * (1 - zug), m = Offset.lerp(unten, hand, 0.5)! + Offset(0, locker), weg = Path()
      ..moveTo(unten.dx, unten.dy)
      ..quadraticBezierTo(m.dx, m.dy, hand.dx, hand.dy), stoff = _imSchein(const Color(0xFF6E5A3C), s.schein);
    st
      ..linie(weg, const Color(0xAA000000), 5.4)
      ..linie(weg, stoff, 4.6)
      ..linie(weg.shift(const Offset(-0.4, -1.6)), ton(stoff, 0.2), 0.28)
      ..linie(weg.shift(const Offset(0.4, 1.6)), ton(stoff, -0.3), 0.28);
    // Die Naht gibt nach, Faden für Faden.
    final naht = Offset.lerp(unten, hand, b.hoch ? 0.28 : 0.46)! + Offset(0, locker * (b.hoch ? 0.6 : 0.5)), w = (hand - unten).direction;
    c
      ..save()
      ..translate(naht.dx, naht.dy)
      ..rotate(w);
    for (var i = 0; i < 6; i++) {
      final y = -2 + i * 0.8, ab = i < p.risse * 2;
      if (ab) {
        st
          ..linie(Path()..moveTo(-1.6, y)..quadraticBezierTo(-0.8, y - 1.4, -0.4, y - 0.8), _imSchein(const Color(0xFFF1E3BE), s.schein), 0.24)
          ..linie(Path()..moveTo(1.6, y)..quadraticBezierTo(0.8, y + 1.2, 0.5, y + 0.6), _imSchein(const Color(0xFFF1E3BE), s.schein), 0.24);
      } else {
        st.strich(Offset(-1.6, y), Offset(1.6, y), _imSchein(const Color(0xFFF1E3BE), s.schein), 0.26);
      }
    }
    if (p.risse > 0) st.koerper(ovalPfad(Offset.zero, 0.5 + p.risse * 0.7, 1.6 * p.risse), _nacht, h: 0);
    c
      ..restore()
      ..save()
      ..translate(hand.dx, hand.dy)
      ..rotate(-0.12 + 0.1 * zug)
      ..scale(b.hoch ? 0.95 : 0.9);
    _faust(st, leute.packt.skin, leute.packt.coat, s.schein);
    c.restore();
  }

  /// Der Satz vom Handy. Er wird mit jedem Ruck größer.
  static void satz(Canvas c, Gangblick b, String text, double a, double gross) {
    if (a <= 0 || text.isEmpty) return;
    final g = b.g, breit = b.hoch ? g.width * 0.78 : 39.0, t = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierMaschine, fontSize: b.hoch ? 3.3 : 2.6, height: 1.25, color: Color.fromRGBO(226, 232, 244, a))),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: breit - 6);
    final o = b.hoch ? Offset(g.width / 2, g.height * 0.18) : Offset(math.max(g.width / 2 - 34, 27), g.height * 0.33);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(gross);
    final r = Rect.fromCenter(center: Offset.zero, width: t.width + 6, height: t.height + 4);
    c.drawPath(
      Path()
        ..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(2.2)))
        ..addPolygon([r.bottomLeft + const Offset(1.4, -2.6), r.bottomLeft + const Offset(-1.6, 1), r.bottomLeft + const Offset(4, -0.2)], true),
      Paint()..color = Color.fromRGBO(92, 100, 118, 0.62 * a),
    );
    t.paint(c, Offset(-t.width / 2, -t.height / 2));
    c.restore();
    t.dispose();
  }

  /// Fatmas rechte Hand mit dem breiten Silberring, offen, Fingerspitzen bei [o]. [zu]: Wie weit sie zugreift.
  static void eigeneHand(Canvas c, Offset o, double k, FigureLook ich, double licht, {double zu = 0, double w = 0, bool ring = true}) {
    final st = Stift(c, 101), h = _imSchein(ich.skin, licht);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    st.koerper(vieleck(const [Offset(-3, 13), Offset(3.4, 13), Offset(11, 120), Offset(-10, 120)]), _imSchein(ich.coat, licht), h: 0.6);
    st.koerper(eckPfad(const Offset(0.2, 13.4), 8, 3, 1), _imSchein(ton(ich.coat, 0.2), licht), h: 0.2);
    for (final (i, (x, l, d)) in const [(-2.7, 5.8, -0.12), (-0.9, 7, -0.03), (0.9, 6.6, 0.05), (2.6, 5.2, 0.14)].indexed) {
      final lang = l * (1 - 0.45 * zu);
      st.koerper(gedreht(Path()..addRRect(RRect.fromLTRBR(-0.85, -lang, 0.85, 1.4, const Radius.circular(0.85))), d, Offset(x, 6)), ton(h, i.isEven ? 0 : 0.04), h: 0.25);
      if (i == 2 && ring) st.metall(gedreht(eckPfad(Offset(0, -lang * 0.32), 2, 1.3, 0.3), d, Offset(x, 6)), _imSchein(const Color(0xFFDDE3EA), licht), h: 0.1);
    }
    st
      ..koerper(eckPfad(const Offset(0, 9), 7.4, 7.4, 2.6), h, h: 0.3)
      ..koerper(gedreht(Path()..addRRect(RRect.fromLTRBR(-1, -4.6, 1, 1.6, const Radius.circular(1))), -0.95 + 0.7 * zu, const Offset(-3, 9.6)), ton(h, 0.03), h: 0.3);
    c.restore();
  }

  /// Der Augenblick, den niemand sieht: Drei Flammen ziehen Striche, drei Tropfen fallen, dann ist es aus.
  static void schlag(Canvas c, Size g, double t) {
    if (t <= 0) return;
    final u = 1 - t, a = (t * 1.6).clamp(0.0, 1.0), m = Offset(g.width * 0.62, g.height * 0.38), st = Stift(c, 111);
    for (var i = 0; i < 3; i++) {
      final r = g.shortestSide * (0.34 + i * 0.09), w = -2.4 + math.min(u * 6, 2.4);
      c.drawArc(Rect.fromCircle(center: m + Offset(0, g.shortestSide * 0.3), radius: r), -2.4, math.max(w + 2.4, 0.01), false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.5 - i * 0.3
        ..color = Color.fromRGBO(255, 214 - i * 20, 130, a * 0.9));
      final f = Offset(g.width * (0.3 + i * 0.05), g.height * (0.4 + 0.5 * u * u) + i * 3);
      st.kreis(f, 0.7, Color.fromRGBO(255, 190, 110, a));
    }
  }

  // --------------------------------------------------------------- Schlüssel

  static void bund(Canvas c, Offset o, double k, double licht, {double w = 0, double pendelt = 0}) {
    final st = Stift(c, 121), m = _imSchein(_messing, licht), e = _imSchein(const Color(0xFFB9C0CA), licht);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    for (var i = 0; i < 5; i++) {
      c
        ..save()
        ..translate(0, 3.2)
        ..rotate((i - 2) * 0.34 + pendelt * (0.6 + i * 0.12));
      final f = i.isEven ? m : e, l = 8.0 + (i * 3 % 4);
      st
        ..linie(ovalPfad(const Offset(0, 2.4), 3, 3.4), f, 0.9)
        ..metall(eckPfad(Offset(0, 4 + l / 2), 1, l, 0.3), f, h: 0.2)
        ..metall(Path()..addRect(Rect.fromLTWH(0.3, 2.4 + l, 2.2, 0.9))..addRect(Rect.fromLTWH(0.3, 0.8 + l, 1.6, 0.8)), f, h: 0.1);
      c.restore();
    }
    st.linie(kreisPfad(Offset.zero, 3.4), m, 0.9);
    // Der alte Ring mit der Neun.
    st.metall(kreisPfad(const Offset(-4.6, 1.4), 2.4), m, h: 0.2);
    final t = TextPainter(text: TextSpan(text: '9', style: TextStyle(fontFamily: MSchriftFamilie.papierMaschine, fontSize: 3, height: 1, color: ton(m, -0.6))), textDirection: TextDirection.ltr)..layout();
    t.paint(c, Offset(-4.6 - t.width / 2, 1.4 - t.height / 2));
    t.dispose();
    c.restore();
  }

  /// Nur ein Stück Gürtel im Dunkeln, und daran der Bund.
  static void guertel(Canvas c, Gangblick b, Gangstand s, Gangleute leute) {
    final g = b.g, m = Offset(g.width / 2, g.height * (b.hoch ? 0.4 : 0.34)), st = Stift(c, 131), p = s.spiel;
    c.drawCircle(m, g.shortestSide * 0.6, Paint()..shader = ui.Gradient.radial(m, g.shortestSide * 0.6, const [Color(0x446A86B4), Color(0x006A86B4)]));
    final stoff = _imSchein(leute.packt.coat, 0.3), leder = _imSchein(const Color(0xFF6A4226), 0.42);
    c.saveLayer(null, Paint());
    st
      ..koerper(eckPfad(m + const Offset(0, -9), 60, 22, 4), stoff, h: 0)
      ..koerper(eckPfad(m, 64, 6, 0.6), leder, h: 0.6);
    for (var x = -28.0; x < 30; x += 2.4) {
      st
        ..strich(m + Offset(x, -2.3), m + Offset(x + 1.2, -2.3), ton(leder, 0.3), 0.2)
        ..strich(m + Offset(x, 2.3), m + Offset(x + 1.2, 2.3), ton(leder, 0.3), 0.2);
    }
    // Zum Rand hin sieht man nichts mehr.
    c
      ..drawRect(Offset.zero & g, Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(m, 27, const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], const [0, 0.35, 1]))
      ..restore();
    final zug = p.t * 9;
    st
      ..metall(eckPfad(m + Offset(0, zug * 0.12), 3.4, 7.4, 1.2), _imSchein(_messing, 0.5), h: 0.4)
      ..linie(
        Path()
          ..moveTo(m.dx, m.dy + 2.6)
          ..lineTo(m.dx, m.dy + 5 + zug),
        _imSchein(const Color(0xFFC9CED6), 0.5),
        0.9,
      );
    bund(c, m + Offset(0, 8.4 + zug), 1, 0.62, pendelt: s.ruhig ? 0 : 0.08 * math.sin(s.zeit * 3) * (1 - p.t));
    eigeneHand(c, m + Offset(1, 13 + zug), 0.92, leute.ich, 0.42, zu: p.haelt || p.selbst ? 0.9 : 0.2);
  }

  // -------------------------------------------------------------------- Brot

  static Offset brotOrt(Gangblick b) => Offset(b.g.width / 2, b.g.height * (b.hoch ? 0.42 : 0.44));

  /// Wieder am Tisch: ein Brot, eine Hand und langsam auch das Licht.
  static void tisch(Canvas c, Gangblick b, Gangstand s, Gangleute leute) {
    final g = b.g, p = s.spiel, m = brotOrt(b), st = Stift(c, 141), hell = 0.42 + 0.58 * s.hell, drin = p.teil == 1;
    Color f(Color x) => _imSchein(x, hell);
    c.drawRect(Offset.zero & g, Paint()..color = f(const Color(0xFFEFE4CC)));
    for (var i = 0; i < 12; i++) {
      final x = g.width * (i + 0.5) / 12;
      c.drawRect(Rect.fromLTRB(x, 0, x + g.width / 24, g.height), Paint()..color = f(const Color(0xFFD98C7C)).withValues(alpha: 0.35));
      final y = g.height * (i + 0.5) / 12;
      c.drawRect(Rect.fromLTRB(0, y, g.width, y + g.height / 24), Paint()..color = f(const Color(0xFFD98C7C)).withValues(alpha: 0.3));
    }
    st
      ..koerper(ovalPfad(m + const Offset(-20, 13), 13, 12), f(const Color(0xFFFAF4E6)), h: 0.8)
      ..koerper(ovalPfad(m + const Offset(-20, 13), 9, 8), f(const Color(0xFFB5672F)), h: 0)
      ..koerper(eckPfad(m + const Offset(0, 1), 40, 25, 1.6), f(const Color(0xFF9A6A3E)), h: 1)
      ..koerper(gedreht(eckPfad(Offset.zero, 34, 20, 2), 0.06, m + const Offset(3, 3)), f(const Color(0xFF4E78A8)), h: 0.5);
    // Das Kastenbrot. Oben ist es eingeschnitten, da passt ein Bund hinein.
    final laib = Path()
      ..moveTo(m.dx - 14, m.dy + 6)
      ..cubicTo(m.dx - 16, m.dy - 9, m.dx - 10, m.dy - 9.4, m.dx, m.dy - 9)
      ..cubicTo(m.dx + 10, m.dy - 9.4, m.dx + 16, m.dy - 9, m.dx + 14, m.dy + 6)
      ..quadraticBezierTo(m.dx, m.dy + 9, m.dx - 14, m.dy + 6)
      ..close();
    st
      ..koerper(laib, f(const Color(0xFFA8622C)), h: 1)
      ..koernung(laib, 90, f(const Color(0xFFE2B070)), f(const Color(0xFF6E3A16)), r: 0.2)
      ..koerper(ovalPfad(m, 15, 5.4), f(const Color(0xFFE9C892)), h: 0)
      ..koerper(ovalPfad(m + const Offset(0, 0.4), 12, 3.4), f(const Color(0xFF3A2010)), h: 0);
    if (drin) {
      c
        ..save()
        ..clipPath(ovalPfad(m + const Offset(0, 0.4), 12, 3.4));
      bund(c, m + const Offset(0, -0.4), 0.7, hell * 0.8);
      c
        ..restore()
        ..drawPath(
          Path()
            ..addArc(Rect.fromCenter(center: m + const Offset(0, 0.4), width: 12, height: 3.4), 0, math.pi)
            ..close(),
          Paint()..color = f(const Color(0xFFA8622C)).withValues(alpha: 0.55),
        );
      _haende(c, b, s, leute, hell);
    } else {
      final o = m + p.hand * g.shortestSide;
      bund(c, o, 0.9, hell, pendelt: s.ruhig ? 0 : 0.1 * math.sin(s.zeit * 5));
      eigeneHand(c, o + const Offset(1, 1), 0.95, leute.ich, hell, zu: 0.9);
    }
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(m, g.longestSide * (0.42 + 0.5 * s.hell), [const Color(0x00070710), _nacht.withValues(alpha: 0.95 * (1 - s.hell) + 0.2 * s.hell)], const [0.25, 1]));
  }

  static Offset haltOrt(Gangblick b) => brotOrt(b) + Offset(0, b.hoch ? 28 : 15);

  /// Emines Hand liegt offen da. Eine zweite legt sich hinein.
  static void _haende(Canvas c, Gangblick b, Gangstand s, Gangleute leute, double hell) {
    final p = s.spiel, o = haltOrt(b), an = Curves.easeOut.transform((p.t * 5).clamp(0.0, 1.0)), st = Stift(c, 151);
    // Von rechts, ruhig, die Finger nach links.
    c
      ..save()
      ..translate(o.dx + 2, o.dy);
    final h = _imSchein(leute.haelt.skin, hell), a = _imSchein(leute.haelt.coat, hell);
    void hand(Color h, Color a) {
      st
        ..koerper(vieleck(const [Offset(9, -4), Offset(9, 4.4), Offset(70, 12), Offset(70, -9)]), a, h: 0.8)
        ..koerper(eckPfad(const Offset(9.4, 0.2), 2.4, 9.2, 0.8), ton(a, 0.25), h: 0.2);
      for (final (i, (y, l)) in const [(-2.9, 7.0), (-1.0, 8.4), (0.9, 8.0), (2.7, 6.4)].indexed) {
        st.koerper(gedreht(Path()..addRRect(RRect.fromLTRBR(-l, -0.95, 2, 0.95, const Radius.circular(0.95))), (i - 1.5) * -0.05, Offset(1.5, y)), ton(h, i.isEven ? 0 : 0.04), h: 0.25);
      }
      st.koerper(eckPfad(const Offset(4.8, 0), 9, 8, 2.8), h, h: 0.3);
    }

    hand(h, a);
    c.restore();
    // Die eigene kommt von links unten und legt sich darauf.
    final zittert = s.ruhig ? 0.0 : math.sin(s.zeit * 31) * 0.35 * (1 - p.t);
    c
      ..save()
      ..translate(o.dx - 1 - 14 * (1 - an) + zittert, o.dy - 1.4 + 5 * (1 - an))
      ..scale(-1, 1)
      ..rotate(0.1);
    hand(_imSchein(leute.ich.skin, hell), _imSchein(leute.ich.coat, hell));
    st.metall(gedreht(eckPfad(Offset.zero, 1.5, 2.1, 0.3), 0, const Offset(-1.6, 0.9)), _imSchein(const Color(0xFFDDE3EA), hell), h: 0.1);
    c.restore();
    // Und der Daumen der anderen schließt sich darüber.
    if (an > 0) {
      c
        ..save()
        ..translate(o.dx + 5.4, o.dy - 3.4)
        ..rotate(-0.25 - 0.75 * p.t);
      st.koerper(Path()..addRRect(RRect.fromLTRBR(-6.4, -1.1, 1.4, 1.1, const Radius.circular(1.1))), ton(h, 0.05), h: 0.35);
      c.restore();
    }
  }
}
