import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleBlech, maleSchraube;
import 'maschinen.dart';
import 'stift.dart';

/// Eine Röhre des Schildes: ihr Weg, ihre Farbe, und ob sie seit sieben Jahren dunkel ist.
typedef _Roehre = ({Path weg, bool blau, bool dunkel});

/// Das Schild vom Motel und an seinem Fuß der Kasten mit der leeren Klemme. Gus hält die Taschenlampe.
class Neonschild extends Maschinenbild {
  Neonschild(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  Rect get _schild => hoch ? const Rect.fromLTRB(1, 0.6, 49, 24.6) : const Rect.fromLTRB(1, 1, 57, 29);
  Rect get _kasten => hoch ? const Rect.fromLTRB(12.4, 29, 39.4, 60) : const Rect.fromLTRB(69, 4, 96, 40);
  Offset get _leer => Offset(_kasten.center.dx, _kasten.top + 14);
  Offset get _hebel => hoch ? const Offset(6, 44.4) : const Offset(62.4, 20);
  Offset get _palme => hoch ? const Offset(39.4, 68) : const Offset(46, 37.4);
  Offset get _lappen => hoch ? const Offset(12.6, 67.6) : const Offset(19, 38.4);

  /// Was vom Meer noch im Kasten ist: eine Pfütze unten und Tropfen an der Rückwand.
  late final List<Offset> _nass = () {
    final z = MaterialZufall(701), k = _kasten.deflate(3);
    return [
      for (var i = 0; i < 16; i++) Offset(k.left + k.width * (i + 0.5) / 16, k.bottom - z.zwischen(0.6, 5)),
      for (var i = 0; i < 14; i++) Offset(z.zwischen(k.left + 1, k.right - 1), z.zwischen(_leer.dy + 5, k.bottom - 6)),
    ];
  }();

  Offset get _draht => Offset(_kasten.right - 6.4, _leer.dy + 9);
  Offset get _angel => Offset(_kasten.right + 0.4, _kasten.center.dy);
  double get _auf => hoch ? 9 : 8.6;

  @override
  late final teile = {
    'aus': Maschinenteil(_hebel + const Offset(0, -7), weg: const Offset(0, 14), griff: 6),
    'an': Maschinenteil(_hebel + const Offset(0, 7), weg: const Offset(0, -14), griff: 6),
    'wasser': Maschinenteil(Offset(_kasten.center.dx, _kasten.bottom - 6), griff: 8, flecken: _nass),
    'schwamm': Maschinenteil(_lappen, griff: 7),
    'draht': Maschinenteil(_draht, weg: _leer + const Offset(0, 1.6) - _draht, griff: 5.5, naehe: 5),
    'theodora': Maschinenteil(_palme + const Offset(-1, -2.4), weg: _leer - _palme - const Offset(-1, -2.4), griff: 8, naehe: 6),
    'schraube': Maschinenteil(_leer, griff: 6),
    'klemme1': Maschinenteil(_leer - const Offset(7.4, 0), griff: 3.4),
    'klemme2': Maschinenteil(_leer + const Offset(7.4, 0), griff: 3.4),
    'deckel': Maschinenteil(_angel + Offset(_auf - 1.6, 4), weg: Offset(-_kasten.width - _auf + 3.4, 0), griff: 7),
    'eidechse': Maschinenteil(hoch ? const Offset(5.6, 61.4) : const Offset(101, 47), griff: 4.5),
  };

  @override
  Map<String, String> get statt => const {'schwamm': 'wasser', 'klemme2': 'klemme1'};

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'aus' => s.wert('aus') < 1,
    'an' => s.wert('aus') >= 1,
    'wasser' || 'schwamm' => s.wert('wasser') < 1,
    'draht' => s.wert('draht') < 1,
    'theodora' => s.wert('theodora') < 1,
    'schraube' => s.wert('theodora') >= 1 && s.wert('deckel') < 1,
    'klemme1' || 'klemme2' => s.wert('deckel') < 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) {
    'aus' || 'an' => 'schalter',
    'draht' => 'faden_ab',
    'theodora' => 'rad',
    'schraube' => 'schlossauf',
    'deckel' => 'schublade',
    'wasser' => 'tau',
    _ => 'stufe',
  };

  @override
  double get lappen => 4;

  bool _strom(MaschinenSpiel s) => s.wert('aus') < 0.6 || s.wert('an') > 0.6;

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => _strom(s) ? {'quelle_neon': (laut: s.geschafft ? 0.8 : 0.45, tonhoehe: 1)} : const {};

  // ------------------------------------------------------------------ Das Schild

  /// Die Röhren von „Blue Palm“, „MOTEL“ und der Palme, in Einheiten der Maschine.
  late final List<_Roehre> _roehren = () {
    final r = <_Roehre>[], k = hoch ? 0.98 : 1.16;
    Path b(String z) => switch (z) {
      'B' => Path()..moveTo(0, 0)..lineTo(0, -8)..cubicTo(4.8, -8.6, 4.8, -4.2, 0.2, -4.3)..cubicTo(5.8, -4.6, 5.8, 0.4, 0, 0),
      'l' => Path()..moveTo(0, -8.4)..lineTo(0, -1.5)..quadraticBezierTo(0, 0, 1.4, 0),
      'u' => Path()..moveTo(0, -4.4)..lineTo(0, -1.8)..cubicTo(0, 0.5, 3.2, 0.5, 3.2, -1.8)..lineTo(3.2, -4.4)..moveTo(3.2, -1.8)..quadraticBezierTo(3.2, 0, 4.4, 0),
      'e' => Path()..moveTo(0.2, -2.3)..lineTo(3.6, -2.3)..cubicTo(3.7, -5.2, 0, -5.3, 0, -2.2)..cubicTo(0, 0.6, 2.8, 0.5, 3.6, -0.8),
      'P' => Path()..moveTo(0, 0)..lineTo(0, -8)..cubicTo(5.6, -8.8, 5.6, -3.2, 0.2, -3.7),
      'a' => Path()..moveTo(3.4, -4.2)..lineTo(3.4, -1.5)..quadraticBezierTo(3.4, 0, 4.6, 0)..moveTo(3.4, -2.2)..cubicTo(3.4, -5.2, 0, -5.2, 0, -2.1)..cubicTo(0, 0.7, 3.4, 0.7, 3.4, -2.2),
      _ => Path()..moveTo(0, 0)..lineTo(0, -4.4)..moveTo(0, -2.6)..cubicTo(0, -5, 2.9, -5, 2.9, -2.6)..lineTo(2.9, 0)..moveTo(2.9, -2.6)..cubicTo(2.9, -5, 5.8, -5, 5.8, -2.6)..lineTo(5.8, -1.4)..quadraticBezierTo(5.8, 0, 7, 0),
    };
    const weit = {'B': 6.0, 'l': 2.5, 'u': 5.3, 'e': 4.7, 'P': 5.4, 'a': 5.6, 'm': 7.0};
    var x = 0.0;
    final oben = _schild.topLeft + (hoch ? const Offset(3.4, 12) : const Offset(4.4, 14.2));
    for (final (i, z) in 'Blue Palm'.split('').indexed) {
      if (z == ' ') {
        x += 2.4;
        continue;
      }
      // Geneigt wie eine Unterschrift.
      final m = Matrix4.identity()
        ..translateByDouble(oben.dx, oben.dy, 0, 1)
        ..scaleByDouble(k, k, 1, 1)
        ..setEntry(0, 1, -0.2 * k);
      m.setEntry(0, 3, oben.dx + x * k);
      r.add((weg: b(z).transform(m.storage), blau: false, dunkel: i > 6));
      x += weit[z]!;
    }
    // Darunter, gerade und blau.
    final h = hoch ? 5.6 : 6.6, w = hoch ? 4.2 : 5.0, von = _schild.topLeft + (hoch ? const Offset(4, 20.4) : const Offset(5, 24));
    final motel = [
      Path()..moveTo(0, 0)..lineTo(0, -h)..lineTo(w / 2, -h * 0.4)..lineTo(w, -h)..lineTo(w, 0),
      Path()..addOval(Rect.fromLTRB(0, -h, w, 0)),
      Path()..moveTo(0, -h)..lineTo(w, -h)..moveTo(w / 2, -h)..lineTo(w / 2, 0),
      Path()..moveTo(w, -h)..lineTo(0.3, -h)..lineTo(0.3, 0)..lineTo(w, 0)..moveTo(0.3, -h / 2)..lineTo(w * 0.8, -h / 2),
      Path()..moveTo(0.3, -h)..lineTo(0.3, 0)..lineTo(w, 0),
    ];
    for (final (i, p) in motel.indexed) {
      r.add((weg: p.shift(von + Offset(i * w * 1.56, 0)), blau: true, dunkel: false));
    }
    // Die Palme: Stamm und fünf Wedel.
    final p = _schild.bottomRight + (hoch ? const Offset(-7.4, -2.8) : const Offset(-8.6, -3)), g = hoch ? 0.56 : 0.68;
    Offset o(double x, double y) => p + Offset(x, y) * g;
    final stamm = Path()..moveTo(o(-1.4, 0).dx, o(-1.4, 0).dy)..quadraticBezierTo(o(-1, -6).dx, o(-1, -6).dy, o(1.4, -11).dx, o(1.4, -11).dy), kr = o(1.4, -11);
    r.add((weg: stamm, blau: false, dunkel: false));
    for (final (cx, cy, ex, ey) in const [(-4.0, -15.0, -7.0, -9.4), (-1.6, -17.6, -5.6, -14.6), (3.0, -18.0, 7.6, -15.0), (6.6, -14.6, 8.8, -9.0), (4.0, -10.0, 5.6, -6.0)]) {
      r.add((weg: Path()..moveTo(kr.dx, kr.dy)..quadraticBezierTo(o(cx, cy).dx, o(cx, cy).dy, o(ex, ey).dx, o(ex, ey).dy), blau: true, dunkel: false));
    }
    return r;
  }();

  static const _rosa = Color(0xFFFF4FA0), _blau = Color(0xFF3FC8FF);

  /// Leuchtende Röhren als Bild: einmal gemalt, danach nur noch aufgelegt.
  final _licht = <bool, ui.Image>{};
  static const _punkte = 13.0;
  Rect get _hof => _schild.inflate(7);

  ui.Image _leuchten(bool dunkel) => _licht.putIfAbsent(dunkel, () {
    final h = _hof;
    return rastere(h.size * _punkte, (c) {
      c
        ..scale(_punkte)
        ..translate(-h.left, -h.top);
      void zug(Path p, Color f, double b, double weich) => c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = b
          ..color = f
          ..maskFilter = weich > 0 ? MaskFilter.blur(BlurStyle.normal, weich) : null,
      );
      for (final r in _roehren.where((r) => r.dunkel == dunkel)) {
        final f = r.blau ? _blau : _rosa;
        zug(r.weg, f.withValues(alpha: 0.4), 4.4, 2.4);
        zug(r.weg, f.withValues(alpha: 0.85), 1.7, 0.6);
        zug(r.weg, misch(f, const Color(0xFFFFFFFF), 0.35), 0.95, 0);
        zug(r.weg, const Color(0xF2FFFFFF), 0.4, 0);
      }
    });
  });

  @override
  void dispose() {
    for (final b in _licht.values) {
      b.dispose();
    }
    _licht.clear();
  }

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 702), z = s.z, sch = _schild, k = _kasten;
    // Ein Morgen am Meer, sehr sauber gewaschen.
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(alles.topCenter, alles.bottomCenter, const [Color(0xFF6FB9D6), Color(0xFFBFE3E4), Color(0xFFFBE6C4)], const [0, 0.55, 1]));
    for (final (x, y, r) in hoch ? const [(4.0, -6.0, 4.0), (42.0, -9.0, 5.0)] : const [(12.0, 34.0, 4.0), (45.0, 33.0, 5.0)]) {
      for (var i = 0; i < 4; i++) {
        s.hauch(Offset(x + i * r * 0.8 - r, y + (i.isEven ? 0 : -r * 0.3)), r, const Color(0xCCFFFFFF));
      }
    }
    // Der Turm: rosa Putz, wie ihn nur Motels tragen.
    final turm = hoch ? Rect.fromLTRB(1.6, 20, alles.right + 2, alles.bottom + 2) : Rect.fromLTRB(54, alles.top - 2, alles.right + 2, alles.bottom + 2);
    if (!hoch) {
      final meer = Rect.fromLTRB(alles.left, 37.5, 55, alles.bottom + 1);
      c.drawRect(meer, Paint()..shader = ui.Gradient.linear(meer.topCenter, meer.bottomCenter, const [Color(0xFF3FA6A8), Color(0xFF2A7C8A)]));
      for (var i = 0; i < 26; i++) {
        final o = Offset(z.zwischen(meer.left, meer.right), z.zwischen(38, 41));
        s.strich(o, o + Offset(z.zwischen(1, 4), 0), const Color(0x66FFFFFF), 0.16);
      }
      // Die Mauer davor, auf der man Werkzeug ablegen kann.
      s.koerper(Path()..addRect(Rect.fromLTRB(alles.left - 1, 40.6, 55, alles.bottom + 2)), const Color(0xFFE8DCC4), h: 1);
      s.strich(Offset(alles.left, 41.6), const Offset(54, 41.6), const Color(0x55FFFFFF), 0.5);
    }
    s
      ..koerper(Path()..addRect(turm), const Color(0xFFE79A90), h: 1.6, glanz: 0.1, tief: 0.14)
      ..koernung(Path()..addRect(turm), 900, const Color(0x2EFFFFFF), const Color(0x22702820), r: 0.16);
    for (var i = 0; i < 5; i++) {
      // Wo der Sturm den Putz mitgenommen hat.
      final o = Offset(z.zwischen(turm.left + 2, math.min(turm.right, hoch ? 50 : 106)), z.zwischen(hoch ? 58 : 6, hoch ? 76 : 52));
      s.koerper(s.klecks(o, z.zwischen(0.8, 2), z.zwischen(0.6, 1.4), unruhe: 0.3), const Color(0xFFCDB79C), h: -0.1, glanz: 0);
    }
    if (hoch) {
      // Das Fensterbrett unter dem Kasten.
      s.koerper(Path()..addRect(Rect.fromLTRB(alles.left - 1, 70.4, alles.right + 1, alles.bottom + 2)), const Color(0xFFE8DCC4), h: 1.2);
      s.strich(Offset(alles.left, 71.2), Offset(alles.right, 71.2), const Color(0x66FFFFFF), 0.4);
    }
    // Das Schild: türkises Blech mit einem Rand aus Creme.
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(sch, const Radius.circular(3.4))), const Color(0xFFF3E6C8), h: 1.8, glanz: 0.2)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(sch.deflate(1.1), const Radius.circular(2.6))), const Color(0xFF123F4C), h: -0.2, glanz: 0.14, tief: 0.2);
    final innen = Path()..addRRect(RRect.fromRectAndRadius(sch.deflate(1.1), const Radius.circular(2.6)));
    c
      ..save()
      ..clipPath(innen)
      ..drawRect(sch, Paint()..shader = ui.Gradient.linear(sch.topLeft, sch.bottomRight, const [Color(0x2290D8E0), Color(0x00000000), Color(0x44000810)], const [0, 0.5, 1]));
    for (var i = 0; i < 12; i++) {
      final o = Offset(z.zwischen(sch.left, sch.right), i.isEven ? sch.top + z.zwischen(1, 2.4) : sch.bottom - z.zwischen(1, 2.4));
      s.hauch(o, z.zwischen(0.8, 2.2), const Color(0x55A86A3A));
    }
    c.restore();
    for (final o in [sch.topLeft + const Offset(2.6, 2.6), sch.topRight + const Offset(-2.6, 2.6), sch.bottomLeft + const Offset(2.6, -2.6), sch.bottomRight + const Offset(-2.6, -2.6)]) {
      maleSchraube(s, o, 0.5);
    }
    // Die Röhren ohne Licht: milchiges Glas, von kleinen Haltern getragen.
    for (final r in _roehren) {
      s
        ..linie(r.weg.shift(const Offset(0.3, 0.5)), const Color(0x66000A10), 1.1)
        ..linie(r.weg, r.dunkel ? const Color(0xFF8E9A9C) : const Color(0xFFB9C4C6), 0.95)
        ..linie(r.weg.shift(const Offset(-0.12, -0.18)), const Color(0xAAF4FAFA), 0.24);
      for (final m in r.weg.computeMetrics()) {
        final t = m.getTangentForOffset(m.length * 0.5);
        if (t != null) s.kreis(t.position, 0.62, const Color(0x99606A6C));
      }
    }
    // Das Rohr mit den Leitungen, vom Schild in den Kasten.
    final rohr = hoch ? (Path()..moveTo(k.center.dx, sch.bottom - 0.2)..lineTo(k.center.dx, k.top + 1)) : (Path()..moveTo(sch.right - 0.4, 14)..lineTo(64, 14)..quadraticBezierTo(66, 14, 66, 12)..lineTo(66, 9.6)..quadraticBezierTo(66, 7.6, 68, 7.6)..lineTo(k.left + 1, 7.6));
    s.strang(rohr, const Color(0xFF9BA3A5), 2.4, h: 0.7);
    // Und eins vom Hauptschalter hinüber.
    s.strang(Path()..moveTo(_hebel.dx, _hebel.dy + 3)..lineTo(k.left + 1, _hebel.dy + 3), const Color(0xFF9BA3A5), 1.8, h: 0.5);
    // Der Kasten.
    maleBlech(s, Path()..addRRect(RRect.fromRectAndRadius(k, const Radius.circular(1.2))), const Color(0xFF8FA39C), h: 1.8);
    final i = k.deflate(1.6);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(i, const Radius.circular(0.7))), const Color(0xFF3E4A48), h: -0.4, glanz: 0.06, tief: 0.2)
      ..koernung(Path()..addRect(i), 120, const Color(0x18FFFFFF), const Color(0x33000000), r: 0.1);
    c.drawRect(i, Paint()..shader = ui.Gradient.linear(i.topCenter, i.bottomCenter, const [Color(0x88000000), Color(0x11000000), Color(0x33000000)], const [0, 0.35, 1]));
    // Salz von sieben Jahren, bis dahin stand das Meer.
    s.linie(s.klecks(Offset(k.center.dx, k.bottom - 6), k.width * 0.4, 4, unruhe: 0.12), const Color(0x33E8F0EA), 0.3);
    // Drei Sicherungen, zwei davon alte Bekannte.
    for (var n = 0; n < 3; n++) {
      final o = Offset(k.center.dx - 7.4 + 7.4 * n, k.top + 5);
      s
        ..koerper(kreisPfad(o, 2), const Color(0xFFE9E2D0), h: 0.6, glanz: 0.35)
        ..metall(kreisPfad(o, 1.1), const Color(0xFFC9A85C), h: 0.1)
        ..kreis(o, 0.46, n == 0 ? const Color(0xFF6FB56A) : const Color(0xFFD9C04A));
    }
    // Die Leiste mit den drei Klemmen. Die mittlere ist seit sieben Jahren leer.
    final l = _leer;
    s.koerper(eckPfad(l, 21.6, 6.4, 0.8), const Color(0xFF2A2522), h: 0.8, glanz: 0.2);
    for (final x in const [-7.4, 0.0, 7.4]) {
      final o = l + Offset(x, 0);
      s.metall(eckPfad(o, 5.4, 4.6, 0.4), x == 0 ? const Color(0xFFB08A4A) : const Color(0xFFC9A85C), h: 0.3);
      if (x == 0) {
        s
          ..kreis(o, 1.15, const Color(0xFF14100C))
          ..linie(kreisPfad(o, 1.35), const Color(0x885A3A18), 0.3);
      } else {
        // Von oben kommt ein Draht, unten geht einer weg.
        s
          ..strang(Path()..moveTo(o.dx, k.top + 7)..quadraticBezierTo(o.dx + x * 0.1, l.dy - 5, o.dx, l.dy - 2), x < 0 ? const Color(0xFFD9A03A) : const Color(0xFF4A86A8), 0.9)
          ..strang(Path()..moveTo(o.dx, l.dy + 2)..quadraticBezierTo(o.dx - x * 0.24, l.dy + 6, o.dx - x * 0.1, l.dy + 9), x < 0 ? const Color(0xFFD9A03A) : const Color(0xFF4A86A8), 0.9)
          ..metall(kreisPfad(o, 1.7), const Color(0xFFD0D5D8), h: 0.4);
        s.strich(o + const Offset(-1.1, 0.5), o + const Offset(1.1, -0.5), const Color(0xFF3A3C3E), 0.4);
      }
    }
    s.strang(Path()..moveTo(l.dx, k.top + 7)..quadraticBezierTo(l.dx - 0.8, l.dy - 5, l.dx, l.dy - 2), const Color(0xFFC25A7A), 0.9);
    // Der Hauptschalter in seinem Schlitz, mit Strich und Kreis.
    s
      ..koerper(eckPfad(_hebel, 8.4, 24, 1.4), const Color(0xFF5E6668), h: 1.2, glanz: 0.22)
      ..koerper(eckPfad(_hebel, 2, 17, 1), const Color(0xFF0E0F11), h: 0, glanz: 0)
      ..strich(_hebel + const Offset(2.7, -8.2), _hebel + const Offset(2.7, -5.8), const Color(0xFF9FE0A0), 0.6)
      ..linie(kreisPfad(_hebel + const Offset(2.7, 7), 0.95), const Color(0xFFF0B0A0), 0.5);
    for (final d in const [-1.0, 1.0]) {
      maleSchraube(s, _hebel + Offset(0, d * 10.6), 0.55);
    }
    // Gus' Hand. Sie kommt von rechts unten und zittert ein bisschen.
    _hand(c, _palme);
  }

  /// Eine offene Hand mit Hemdsärmel, der Handteller zeigt nach oben.
  void _hand(Canvas c, Offset o) {
    const haut = Color(0xFFD9A07A), dunkel = Color(0xFFB97C58);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(hoch ? 0.12 : -0.06);
    final s = Stift(c, 703);
    // Der Ärmel: Palmen auf Gelb.
    final a = Path()..moveTo(6, -4.4)..lineTo(24, -5.4)..lineTo(24, 9)..lineTo(6.6, 6.2)..quadraticBezierTo(5.2, 1, 6, -4.4)..close();
    s
      ..strang(Path()..moveTo(12, 1)..lineTo(3, 0.8), haut, 6.6, h: 1, glanz: false)
      ..koerper(a, const Color(0xFFE9C45A), h: 0.9, glanz: 0.18);
    c
      ..save()
      ..clipPath(a);
    for (final (x, y) in const [(9.6, -1.0), (12.4, 4.4), (16.0, -2.4), (19.4, 3.0)]) {
      for (final w in const [-0.9, -0.3, 0.3, 0.9]) {
        s.strich(Offset(x, y), Offset(x + 2 * math.sin(w), y - 2 * math.cos(w)), const Color(0xAA2F7A5A), 0.5);
      }
    }
    c.restore();
    // Vier Finger, der Teller, der Daumen.
    for (final (y, l) in const [(-3.0, 9.0), (-0.8, 10.2), (1.5, 9.8), (3.6, 8.2)]) {
      s.strang(Path()..moveTo(-1, y * 0.9)..quadraticBezierTo(-l * 0.6, y - 0.4, -l, y - 1.2), y > 0 ? haut : misch(haut, dunkel, 0.18), 2.3, h: 0.5, glanz: false);
    }
    s
      ..koerper(eckPfad(const Offset(1.6, 0.4), 9.6, 9, 3.6), haut, h: 0.7, glanz: 0.2, tief: 0.16)
      ..strang(Path()..moveTo(3, -3.4)..quadraticBezierTo(0.4, -6.4, -2.6, -6.6), haut, 2.7, h: 0.6, glanz: false)
      ..linie(Path()..moveTo(-2.4, -1.4)..quadraticBezierTo(1, 0.4, 3.4, 3.6), const Color(0x66905030), 0.24)
      ..linie(Path()..moveTo(-2.6, 0.6)..quadraticBezierTo(0, 1.6, 1.6, 4), const Color(0x55905030), 0.2);
    c.restore();
  }

  /// Theodora von der Seite: achtzehn Zentimeter, verzinkt.
  void _theodora(Canvas c, Offset o, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final s = Stift(c, 704), p = Path()..moveTo(-4.4, -0.9);
    for (var x = -4.4; x < 6; x += 0.8) {
      p
        ..lineTo(x + 0.4, -1.25)
        ..lineTo(x + 0.8, -0.85);
    }
    p.lineTo(7.8, 0);
    for (var x = 6.0; x > -4.4; x -= 0.8) {
      p
        ..lineTo(x - 0.4, 1.25)
        ..lineTo(x - 0.8, 0.85);
    }
    p.close();
    s.metall(p, const Color(0xFFC9D2D6), h: 0.6);
    for (var x = -3.8; x < 6; x += 0.8) {
      s.strich(Offset(x, -1), Offset(x + 0.4, 1), const Color(0x88485258), 0.18);
    }
    s
      ..metall(eckPfad(const Offset(-5.8, 0), 3, 4.6, 0.7), const Color(0xFFDDE4E7), h: 0.7)
      ..strich(const Offset(-6.9, -1.7), const Offset(-6.9, 1.7), const Color(0xAAFFFFFF), 0.3);
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 705), t = l.ruhig ? 0.0 : l.t, k = _kasten, i = k.deflate(1.6);
    double ruettelt(String x) => 0.4 * math.sin(l.t * 40) * (l.wackelt[x] ?? 0);
    _leuchte(c, spiel, l);
    // Der Hebel des Hauptschalters.
    final um = spiel.wert('aus') >= 1, griff = _hebel + Offset(ruettelt(um ? 'an' : 'aus'), um ? 7 - 14 * spiel.wert('an') : -7 + 14 * spiel.wert('aus'));
    s
      ..metall(eckPfad(griff, 5.4, 2.2, 0.6), const Color(0xFFAEB4B7), h: 0.7)
      ..koerper(eckPfad(griff + const Offset(0, -0.2), 7.4, 3.8, 1.5), const Color(0xFFD8372D), h: 1.2, glanz: 0.45, tief: 0.35);
    s.strich(griff + const Offset(-2.2, -1.2), griff + const Offset(1.6, -1.2), const Color(0x88FFFFFF), 0.4);
    // Eine Eidechse hat den besten Platz an der Wand.
    _eidechse(c, teile['eidechse']!.ort + Offset(0, ruettelt('eidechse')), l.wackelt['eidechse'] ?? 0, t);
    if (spiel.wert('deckel') < 1) {
      _wasser(c, spiel, t);
      // Der dritte Draht, mit blankem Ende.
      final liegt = spiel.wert('draht') >= 1, ende = wo('draht', spiel, l) + Offset(ruettelt('draht'), 0), wurzel = Offset(i.right - 2.4, i.bottom - 1.6);
      final p = Path()..moveTo(wurzel.dx, wurzel.dy);
      liegt ? p.cubicTo(wurzel.dx - 1, _leer.dy + 12, _leer.dx + 1, _leer.dy + 11, ende.dx, ende.dy) : p.cubicTo(wurzel.dx + 1, (wurzel.dy + ende.dy) / 2, ende.dx + 1.6, ende.dy + 5, ende.dx, ende.dy);
      s
        ..strang(p, const Color(0xFFC25A7A), 1, h: 0.4)
        ..strang(Path()..moveTo(ende.dx, ende.dy + 0.4)..lineTo(ende.dx, ende.dy - 2.2), const Color(0xFFE0955A), 0.55, h: 0.2);
      for (final x in const [-0.4, 0.4]) {
        s.strich(ende + Offset(x * 0.4, -1), ende + Offset(x, -2.6), const Color(0xFFE8A468), 0.2);
      }
      if (spiel.wert('theodora') >= 1) {
        // Sie steckt, von vorn gesehen. Mit jeder Umdrehung kommt sie der Klemme näher.
        final tief = spiel.wert('schraube'), o = _leer + Offset(1.5, -1.9) * (1 - tief) + Offset(ruettelt('schraube'), 0);
        s
          ..strang(Path()..moveTo(_leer.dx, _leer.dy)..lineTo(o.dx, o.dy), const Color(0xFFAEB8BC), 2, h: 0.2)
          ..metall(vieleck([for (var n = 0; n < 6; n++) o + Offset(math.cos(n * math.pi / 3 + (l.winkel['schraube'] ?? 0)), math.sin(n * math.pi / 3 + (l.winkel['schraube'] ?? 0))) * 2.7]), const Color(0xFFDDE4E7), h: 0.4 + 1.6 * (1 - tief))
          ..koerper(gedreht(eckPfad(Offset.zero, 3.4, 0.7, 0.2), (l.winkel['schraube'] ?? 0) + 0.5, o), const Color(0xFF3A4246), h: 0, glanz: 0)
          ..kreis(o - const Offset(0.9, 1), 0.4, const Color(0xCCFFFFFF));
        if (tief >= 1) {
          final b = 0.5 + 0.5 * math.sin(t * 3);
          s.kreis(o - const Offset(1.2, 1.2), 0.3 + 0.3 * b, const Color(0xFFFFFFFF));
        }
      }
    }
    _deckel(c, spiel.wert('deckel'), ruettelt('deckel'));
    if (spiel.wert('wasser') < 1) _schwamm(c, spiel, l);
    if (spiel.wert('theodora') < 1) {
      final traegt = l.hand == 'theodora' || l.frei['theodora'] != null, zittert = l.ruhig || traegt ? 0.0 : 0.14 * math.sin(t * 23) * (0.5 + 0.5 * math.sin(t * 1.3));
      final o = wo('theodora', spiel, l) + Offset(zittert + ruettelt('theodora'), 0);
      if (traegt) c.drawCircle(o + const Offset(1, 2.6), 5, Paint()..color = const Color(0x44000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4));
      _theodora(c, o, traegt ? -0.5 : 0.12);
    }
  }

  /// Erst leuchtet „Blue Pa“, dann nichts, am Ende alles, nach einigem Flackern.
  void _leuchte(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    double alt, neu;
    if (spiel.geschafft) {
      final v = spiel.vorbei;
      double an(double ab) => v < ab ? 0 : v > ab + 0.7 || l.ruhig ? 1 : (math.sin(v * 47 + ab * 9) + math.sin(v * 31) > 0.1 ? 0.9 : 0.12);
      alt = an(0.15);
      neu = an(0.65);
    } else {
      alt = _strom(spiel) ? (l.ruhig || math.sin(l.t * 17) < 0.96 ? 0.9 : 0.35) : 0;
      neu = 0;
    }
    final h = _hof;
    for (final (d, a) in [(false, alt), (true, neu)]) {
      if (a <= 0) continue;
      final b = _leuchten(d);
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), h, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, a));
    }
  }

  /// Der Rest vom Meer. Was gewischt ist, ist weg.
  void _wasser(Canvas c, MaschinenSpiel spiel, double t) {
    final w = spiel.wert('wasser');
    if (w >= 1) return;
    final s = Stift(c, 706), i = _kasten.deflate(1.7), weg = spiel.sauber['wasser'] ?? const <int>{}, hoehe = 6.4 * (1 - w), y = i.bottom - hoehe;
    c
      ..save()
      ..clipPath(Path()..addRRect(RRect.fromRectAndRadius(i, const Radius.circular(0.7))));
    if (hoehe > 0.3) {
      final p = Path()..moveTo(i.left, y);
      for (var x = 0.0; x <= i.width; x += i.width / 12) {
        p.lineTo(i.left + x, y + 0.3 * math.sin(x * 0.7 + t * 2.4));
      }
      p
        ..lineTo(i.right, i.bottom)
        ..lineTo(i.left, i.bottom)
        ..close();
      c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(0, y), i.bottomCenter, const [Color(0xAA7FD6D0), Color(0xCC1F7480)]));
      s.linie(Path()..moveTo(i.left + 1, y + 0.3)..lineTo(i.right - 3, y + 0.2), const Color(0x99FFFFFF), 0.22);
      // Eine Muschel, ein Halm und ein sehr kleiner Krebs.
      final m = Offset(i.left + 5, i.bottom - 1.1);
      s.koerper(Path()..moveTo(m.dx - 1.7, m.dy + 0.9)..quadraticBezierTo(m.dx, m.dy - 2.8, m.dx + 1.7, m.dy + 0.9)..close(), const Color(0xFFF3D9C4), h: 0.2);
      for (final d in const [-0.8, 0.0, 0.8]) {
        s.strich(m + const Offset(0, 0.8), m + Offset(d, -0.7), const Color(0x99C08A70), 0.16);
      }
      final kr = Offset(i.center.dx + 3 + 1.4 * math.sin(t * 0.9), i.bottom - 1);
      for (final d in const [-1.0, 1.0]) {
        s
          ..strich(kr + Offset(d * 0.8, 0.1), kr + Offset(d * 1.9, 0.8), const Color(0xFFE08A3A), 0.24)
          ..strich(kr + Offset(d * 0.8, -0.2), kr + Offset(d * 1.8, -0.8), const Color(0xFFE08A3A), 0.24)
          ..kreis(kr + Offset(d * 1.9, -1), 0.42, const Color(0xFFE9A04E));
      }
      s
        ..koerper(ovalPfad(kr, 2.2, 1.4), const Color(0xFFE9A04E), h: 0.2)
        ..kreis(kr + const Offset(-0.35, -0.5), 0.16, const Color(0xFF1A1410))
        ..kreis(kr + const Offset(0.35, -0.5), 0.16, const Color(0xFF1A1410));
    }
    for (final (n, o) in _nass.indexed) {
      if (n < 16 || weg.contains(n)) continue;
      final r = 0.7 + 0.5 * ((n * 37) % 10) / 10;
      s
        ..koerper(Path()..moveTo(o.dx, o.dy - r * 2)..cubicTo(o.dx + r * 1.2, o.dy - r * 0.4, o.dx + r, o.dy + r, o.dx, o.dy + r)..cubicTo(o.dx - r, o.dy + r, o.dx - r * 1.2, o.dy - r * 0.4, o.dx, o.dy - r * 2)..close(), const Color(0xAA9FE0DE), h: 0.15, glanz: 0.5)
        ..kreis(o - Offset(r * 0.3, r * 0.1), r * 0.24, const Color(0xDDFFFFFF));
    }
    c.restore();
  }

  void _schwamm(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final wischt = l.hand == 'wasser', o = wischt ? (l.lampe - ecke) / m : _lappen, s = Stift(c, 707);
    if (wischt) c.drawOval(Rect.fromCenter(center: o + const Offset(0.8, 1.8), width: 10, height: 6), Paint()..color = const Color(0x44000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1));
    final p = gedreht(eckPfad(Offset.zero, 9.4, 5.8, 1.5), wischt ? 0.2 * math.sin(l.t * 9) : -0.1, o);
    s.koerper(p, const Color(0xFFF0C64A), h: wischt ? 1 : 0.8, glanz: 0.16);
    for (var n = 0; n < 20; n++) {
      final q = Offset(((n * 53) % 80) / 10 - 4, ((n * 31) % 46) / 10 - 2.3);
      s.kreis(o + q, 0.2 + ((n * 17) % 5) / 16, const Color(0x55A87820));
    }
  }

  /// Der Deckel an seiner Angel. Offen sieht man die Innenseite mit dem Schaltplan, zu die Außenseite mit dem Blitz.
  void _deckel(Canvas c, double zu, double dx) {
    final s = Stift(c, 708), k = _kasten, x = _angel.dx + _auf - (k.width + _auf + 0.8) * zu + dx, breit = _angel.dx - x, schraeg = 2 * math.sin(zu * math.pi).abs() + 0.9 * (1 - zu);
    if (breit.abs() < 0.4) return;
    final p = vieleck([Offset(_angel.dx, k.top), Offset(x, k.top - schraeg), Offset(x, k.bottom + schraeg), Offset(_angel.dx, k.bottom)]);
    final aussen = breit > 0;
    if (!aussen) {
      s.koerper(p, const Color(0xFF7A8E88), h: 1.2, glanz: 0.16);
      final r = Rect.fromLTRB(_angel.dx + 1.4, k.top + 5, x - 1.2, k.top + 21);
      if (r.width > 1) {
        s
          ..papier(Path()..addRect(r), const Color(0xFFF1E8CC), h: 0.15, fasern: 6)
          ..schrift(r.deflate(0.9), 6, const Color(0xFF5A6A8A), breite: 0.16);
      }
    } else {
      maleBlech(s, p, const Color(0xFF9DB3AB), h: 1.6);
      s.linie(p, const Color(0x55203030), 0.3);
      final o = Offset(x + breit * 0.5, k.center.dy - 3), f = breit / k.width;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(f, 1);
      s
        ..koerper(vieleck(const [Offset(0, -6.4), Offset(6.8, 5), Offset(-6.8, 5)]), const Color(0xFFF2C230), h: 0.2)
        ..linie(vieleck(const [Offset(0, -5), Offset(5.4, 4.2), Offset(-5.4, 4.2)]), const Color(0xFF1C1810), 0.5)
        ..koerper(vieleck(const [Offset(0.9, -3.4), Offset(-1.9, 0.9), Offset(-0.2, 0.9), Offset(-1, 3.6), Offset(1.9, -0.4), Offset(0.2, -0.4)]), const Color(0xFF1C1810), h: 0);
      // Darunter ein Streifen Klebeband. Hier wohnt jemand.
      s.papier(gedreht(eckPfad(Offset.zero, 13, 3, 0.1), 0.03, const Offset(0, 9.4)), const Color(0xFFF6F0DA), h: 0.1, fasern: 5);
      s.schrift(Rect.fromCenter(center: const Offset(0, 9.4), width: 9.6, height: 1.6), 1, const Color(0xFF2B4C7A), breite: 0.26);
      c.restore();
      s.metall(eckPfad(Offset(x + 1.8 * f, k.center.dy + 4), 1.5, 4.6, 0.7), const Color(0xFFD0D5D8), h: 0.6);
    }
    for (final y in [k.top + 4, k.bottom - 4]) {
      s.metall(eckPfad(Offset(_angel.dx, y), 1.4, 3.2, 0.5), const Color(0xFFC3C8CC), h: 0.4);
    }
  }

  void _eidechse(Canvas c, Offset o, double munter, double t) {
    final s = Stift(c, 709), w = 0.12 * math.sin(t * 1.4) + 0.5 * munter;
    const f = Color(0xFF7DAA4E);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(hoch ? 0.5 : -1.1);
    s.strang(Path()..moveTo(0.6, 1.4)..cubicTo(1.4, 3.2, -1.2 - w * 3, 4, 0.4 + w * 4, 6), f, 0.7, h: 0.3);
    for (final (y, d) in const [(-0.9, -1.0), (-0.9, 1.0), (1.1, -1.0), (1.1, 1.0)]) {
      s.strang(Path()..moveTo(0, y)..quadraticBezierTo(d * 1.7, y - 0.5, d * 2, y + (y < 0 ? -1 : 0.9)), f, 0.45, h: 0.2);
    }
    s
      ..koerper(ovalPfad(const Offset(0, 0.1), 1.7, 4), f, h: 0.4, glanz: 0.3)
      ..koerper(Path()..moveTo(-0.8, -1.7)..quadraticBezierTo(0, -4.4, 0.8, -1.7)..close(), const Color(0xFF8CBB58), h: 0.3)
      ..strich(const Offset(0, -1.4), const Offset(0, 1.7), const Color(0x66406020), 0.3)
      ..kreis(const Offset(-0.5, -2.3), 0.2, const Color(0xFF15180C))
      ..kreis(const Offset(0.5, -2.3), 0.2, const Color(0xFF15180C));
    c.restore();
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    // Gus leuchtet immer dahin, wo die Hand gerade ist.
    if (spiel.wert('deckel') < 0.9) {
      final i = _kasten.deflate(1.6), r = Rect.fromLTRB(ecke.dx + i.left * m, ecke.dy + i.top * m, ecke.dx + i.right * m, ecke.dy + i.bottom * m);
      final o = Offset(l.lampe.dx.clamp(r.left, r.right), l.lampe.dy.clamp(r.top, r.bottom));
      c.drawRect(r, Paint()..shader = ui.Gradient.radial(o, 15 * m, const [Color(0x40FFE6A0), Color(0x22FFE6A0), Color(0x55000A0A)], const [0, 0.5, 1]));
    }
    if (spiel.geschafft) {
      // Der Schein auf allem darunter.
      final k = math.min(1.0, math.max(0.0, spiel.vorbei - 0.6)), o = ecke + _schild.center * m;
      c.drawCircle(o, 46 * m, Paint()..shader = ui.Gradient.radial(o, 46 * m, [_rosa.withValues(alpha: 0), _rosa.withValues(alpha: 0.2 * k), _blau.withValues(alpha: 0)], const [0.2, 0.6, 1]));
    }
  }
}
