import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// So hoch liegt der Wagenboden über den Gleisen (in Höheneinheiten).
const double kWagenHoch = 0.85;

/// Höhe des Geländers an einer offenen Plattform.
const double kGelaenderHoch = 0.74;

/// Lack und Zierlinien der Wagen: tiefes Blau mit Gold.
const Color kWagenblau = Color(0xFF27427C);
const Color kWagengold = Color(0xFFD9B45A);

/// Liest aus dem Raumplan, wie der Zug aufgebaut ist (Kulisse `gleis`): wo ein
/// Wagen endet, wo ein Übergang mit Faltenbalg liegt und wo eine offene
/// Plattform ein Geländer hat. Nur Darstellung, begehbar bleibt alles wie im
/// Plan.
class Zug {
  Zug._(this.map);

  static Zug? aus(MapDef map, String kulisse) => kulisse == 'gleis' ? Zug._(map) : null;

  final MapDef map;

  static const _nachbarn = [(0, 1), (1, 0), (0, -1), (-1, 0), (1, 1), (1, -1), (-1, -1), (-1, 1)];

  bool _wand(int x, int y) {
    final c = map.charAt(x, y);
    return c == TileChar.wall || c == TileChar.window;
  }

  bool _leer(int x, int y) => map.charAt(x, y) == TileChar.void_;

  /// Wandkachel, die nur an eine offene Plattform grenzt: hier steht ein
  /// Geländer. Der Wert ist die Richtung zur Plattform (Bits nach [_nachbarn]).
  int gelaender(int x, int y) {
    if (!_wand(x, y)) return 0;
    var bits = 0;
    for (final (i, (dx, dy)) in _nachbarn.indexed) {
      final r = map.roomAt(x + dx, y + dy);
      if (r == null) continue;
      if (!r.outdoor) return 0;
      bits |= 1 << i;
    }
    return bits;
  }

  /// Schmaler Durchgang zwischen zwei Wagen: Faltenbalg statt Blechwand.
  bool balg(RoomDef? r) => r != null && !r.outdoor && math.min(r.w, r.h) == 1 && r.floor == 'metal';

  /// Stoßstelle zweier Wagen: eine Wandspalte über die ganze Wagentiefe.
  bool fuge(int x, int y) {
    bool zu(int j) => _wand(x, j) || map.charAt(x, j) == TileChar.door || map.charAt(x, j) == TileChar.lockedDoor;
    if (!zu(y) || gelaender(x, y) != 0) return false;
    var oben = y, unten = y;
    while (zu(oben - 1)) {
      oben--;
    }
    while (zu(unten + 1)) {
      unten++;
    }
    if (unten - oben < 4) return false;
    bool raum(int dx) => [for (var j = oben + 1; j < unten; j++) map.roomAt(x + dx, j)].any((r) => r != null && !r.outdoor);
    return raum(-1) && raum(1);
  }

  /// Vorderseiten (y-Kante) und Ostenden (x-Kante) der Wagen.
  late final List<({double kante, double von, double bis, List<double> fugen, bool plattform})> fronten = _suche(sued: true);
  late final List<({double kante, double von, double bis, List<double> fugen, bool plattform})> enden = _suche(sued: false);

  List<({double kante, double von, double bis, List<double> fugen, bool plattform})> _suche({required bool sued}) {
    final out = <({double kante, double von, double bis, List<double> fugen, bool plattform})>[];
    final aussen = sued ? map.height : map.width, innen = sued ? map.width : map.height;
    for (var k = 0; k < aussen; k++) {
      var start = -1;
      for (var i = 0; i <= innen; i++) {
        final x = sued ? i : k, y = sued ? k : i;
        final drin = i < innen && !_leer(x, y) && gelaender(x, y) == 0 && _leer(x + (sued ? 0 : 1), y + (sued ? 1 : 0));
        if (drin && start < 0) start = i;
        if (!drin && start >= 0) {
          out.add((
            kante: k + 1.0,
            von: start.toDouble(),
            bis: i.toDouble(),
            fugen: [
              if (sued)
                for (var j = start + 1; j < i - 1; j++)
                  if (fuge(j, k)) j + 0.5,
            ],
            plattform: false,
          ));
          start = -1;
        }
      }
    }
    // Offene Plattformen ragen ein Stück über ihre Bodenkacheln hinaus.
    for (final r in map.rooms) {
      if (!r.outdoor) continue;
      if (sued && gelaender(r.x, r.y + r.h) != 0) {
        final links = gelaender(r.x - 1, r.y) != 0 ? 0.2 : 0.0, rechts = gelaender(r.x + r.w, r.y) != 0 ? 0.2 : 0.0;
        out.add((kante: r.y + r.h + 0.2, von: r.x - links, bis: r.x + r.w + rechts, fugen: const [], plattform: true));
      }
      if (!sued && gelaender(r.x + r.w, r.y) != 0) {
        out.add((kante: r.x + r.w + 0.2, von: r.y - 0.2, bis: r.y + r.h + 0.2, fugen: const [], plattform: true));
      }
    }
    return out;
  }
}

/// Zeichnet alles, was den Zug von außen ausmacht: Wagenkästen, Fahrwerk,
/// Puffer, Faltenbälge und das Geländer der Plattform.
class ZugMaler {
  ZugMaler(this.pal, {required this.schnee});

  final ScenePalette pal;
  final bool schnee;

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);
  static const _eisen = Color(0xFF20242C);
  static const _stahl = Color(0xFF6E7682);
  static const _firn = Color(0xFFDDE6F2);
  static const _eis = Color(0xFFB9D3EE);

  static void _ebene(Canvas c, Offset fuss, Offset laengs, void Function() draw) {
    c.save();
    c.transform(Float64List.fromList([laengs.dx, laengs.dy, 0, 0, 0, -Iso.unitZ, 0, 0, 0, 0, 1, 0, fuss.dx, fuss.dy, 0, 1]));
    draw();
    c.restore();
  }

  static Rect _r(double u0, double u1, double z0, double z1) => Rect.fromLTRB(u0, z0, u1, z1);

  static void _verlauf(Canvas c, Rect r, Color oben, Color unten) =>
      c.drawRect(r, Paint()..shader = Gradient.linear(Offset(0, r.bottom), Offset(0, r.top), [oben, unten]));

  // --- Wagenkasten (Wandseiten nach außen) -----------------------------------

  /// Blech in Wagenfarbe von [z0] bis [z1]; [sockel] ist die Höhe über dem
  /// Wagenboden, auf die sich die Zierlinien beziehen.
  static void blech(Canvas c, double u0, double u1, double z0, double z1, double Function(double) z, Color Function(Color) d) {
    final blau = d(kWagenblau), gold = d(kWagengold);
    _verlauf(c, _r(u0, u1, z(z0), z(z1)), shade(blau, 0.16), shade(blau, -0.22));
    void linie(double a, double b, Color f) {
      if (b <= z0 || a >= z1) return;
      c.drawRect(_r(u0, u1, z(math.max(a, z0)), z(math.min(b, z1))), Paint()..color = f);
    }

    // Oben ein cremefarbener Streifen mit Gold, unten eine zweite Linie.
    linie(0.13, 0.27, shade(d(const Color(0xFFD8CCAA)), -0.06));
    linie(0.105, 0.135, gold);
    linie(0.085, 0.105, withAlpha(_black, 0.35));
    linie(-0.2, -0.175, gold);
    linie(-0.215, -0.2, withAlpha(_black, 0.35));
    linie(-0.27, -0.235, shade(blau, -0.45));
  }

  /// Außenhaut eines Wagens an einer Wandkachel; bei [fuge] mit Faltenbalg.
  /// Mit [schnitt] ist es die aufgeschnittene Stirn einer hohen Wand.
  static void aussenhaut(Canvas c, double h, Color Function(Color) d, {required bool fuge, required int lauf, Color? schnitt}) {
    const ueber = 0.012;
    if (schnitt != null) {
      _verlauf(c, _r(-ueber, 1 + ueber, 0, h), d(shade(schnitt, 0.16)), d(shade(schnitt, -0.1)));
      if (fuge) _falten(c, 0.24, 0.76, 0, h, d);
      return;
    }
    blech(c, -ueber, 1 + ueber, 0, h, (z) => z, d);
    final naht = Paint()..color = withAlpha(_black, 0.28);
    if (lauf.isEven) c.drawRect(_r(0, 0.018, 0, h), naht);
    if (fuge) _falten(c, 0.32, 0.68, 0, h, d);
  }

  /// Faltenbalg: dunkles Leder in engen Falten.
  static void _falten(Canvas c, double u0, double u1, double z0, double z1, Color Function(Color) d, {double breite = 0.072}) {
    final leder = d(const Color(0xFF2A2624));
    c.drawRect(_r(u0, u1, z0, z1), Paint()..color = shade(leder, -0.4));
    final n = math.max(1, ((u1 - u0) / breite).round());
    final b = (u1 - u0) / n;
    for (var i = 0; i < n; i++) {
      final a = u0 + i * b;
      c.drawRect(_r(a, a + b * 0.42, z0, z1), Paint()..color = shade(leder, 0.22));
      c.drawRect(_r(a + b * 0.42, a + b * 0.72, z0, z1), Paint()..color = leder);
    }
  }

  /// Wandseite im Faltenbalg des Übergangs.
  static void balg(Canvas c, double h, Color Function(Color) d) {
    const ueber = 0.012;
    _falten(c, 0, 1, 0, h, d, breite: 1 / 9);
    c.drawRect(_r(-ueber, 1 + ueber, 0, 0.07), Paint()..color = d(_eisen));
    if (h > 1) {
      c.drawRect(_r(-ueber, 1 + ueber, h - 0.12, h), Paint()..color = d(shade(_eisen, 0.1)));
      c.drawRect(_r(-ueber, 1 + ueber, h - 0.135, h - 0.12), Paint()..color = d(kWagengold));
    }
  }

  /// Spalt zwischen zwei Wagen, von oben auf der Schnittfläche der Wand.
  static void fugenkrone(Canvas c, double x, double y, double h) {
    const e = 0.008;
    Offset p(double u, double v) => Iso.toScreen(x + u, y + v, h);
    void band(double a, double b, Color f) => c.drawPath(Path()..addPolygon([p(a, -e), p(b, -e), p(b, 1 + e), p(a, 1 + e)], true), Paint()..color = f);
    band(0.24, 0.76, const Color(0xFF0C0D11));
    for (var i = 0; i < 5; i++) {
      band(0.28 + i * 0.094, 0.325 + i * 0.094, const Color(0xFF3B3633));
    }
    band(0.22, 0.25, withAlpha(kWagengold, 0.55));
    band(0.75, 0.78, withAlpha(kWagengold, 0.55));
  }

  // --- Unter den Wagen -------------------------------------------------------

  /// Alles unterhalb des Wagenbodens. Gezeichnet in den Koordinaten der
  /// Kulisse: Dort liegt der Boden der Landschaft bei z = 0 und der Wagenboden
  /// bei [kWagenHoch].
  void untenrum(Canvas c, Zug zug) {
    for (final e in zug.enden) {
      _ende(c, e.kante, e.von, e.bis, plattform: e.plattform);
    }
    for (final f in zug.fronten) {
      _front(c, f.kante, f.von, f.bis, f.fugen, plattform: f.plattform);
    }
  }

  void _front(Canvas c, double y, double von, double bis, List<double> fugen, {required bool plattform}) {
    const h = kWagenHoch;
    final rng = Rng((y * 131 + von * 17).round());
    Color d(Color f) => f;
    // Schatten auf dem Boden vor dem Wagen.
    c.drawPath(
      Path()..addPolygon([Iso.toScreen(von, y), Iso.toScreen(bis, y), Iso.toScreen(bis, y + 0.7), Iso.toScreen(von + 0.7, y + 0.7)], true),
      Paint()..shader = Gradient.linear(Iso.toScreen(von, y), Iso.toScreen(von + 0.35, y + 0.35), [withAlpha(const Color(0xFF0B1428), 0.6), withAlpha(const Color(0xFF0B1428), 0)]),
    );
    _ebene(c, Iso.toScreen(0, y), const Offset(Iso.halfW, Iso.halfH), () {
      _verlauf(c, _r(von, bis, 0, h), const Color(0xFF07080B), const Color(0xF2111620));
    });
    final teile = [von, ...fugen, bis];
    // Fahrwerk etwas zurückgesetzt.
    _ebene(c, Iso.toScreen(0, y - 0.16), const Offset(Iso.halfW, Iso.halfH), () {
      for (var i = 0; i + 1 < teile.length; i++) {
        final a = teile[i], b = teile[i + 1];
        if (plattform) {
          _trittstufen(c, a + 0.9, breit: 1.0);
          continue;
        }
        if (b - a < 4) continue;
        final links = a + 1.75, rechts = b - 1.6;
        _drehgestell(c, links);
        _drehgestell(c, rechts);
        _kaesten(c, links + 1.2, rechts - 1.15, i);
      }
    });
    _ebene(c, Iso.toScreen(0, y), const Offset(Iso.halfW, Iso.halfH), () {
      if (plattform) {
        _verlauf(c, _r(von, bis, h - 0.16, h), shade(_eisen, 0.3), _eisen);
        c.drawRect(_r(von, bis, h - 0.03, h), Paint()..color = _firn);
      } else {
        blech(c, von, bis, -0.27, 0, (z) => h + z, d);
        for (var x = von.ceil(); x < bis; x += 2) {
          c.drawRect(_r(x.toDouble(), x + 0.018, h - 0.235, h), Paint()..color = withAlpha(_black, 0.28));
        }
        for (final f in fugen) {
          _falten(c, f - 0.18, f + 0.18, 0.22, h, d);
          _puffer(c, f);
        }
        for (final x in [von + 0.5, for (final f in fugen) ...[f - 0.75, f + 0.75], bis - 0.5]) {
          _tritt(c, x);
        }
      }
      if (schnee) {
        _eiszapfen(c, rng, von, bis, h - (plattform ? 0.16 : 0.27));
        _wehe(c, rng, von, bis, plattform ? 0.1 : 0.16);
      }
    });
  }

  /// Stirnseite am Ende eines Wagens: Puffer, Kupplung, Schläuche.
  void _ende(Canvas c, double x, double von, double bis, {required bool plattform}) {
    const h = kWagenHoch;
    final rng = Rng((x * 71 + von * 29).round());
    Color d(Color f) => shade(f, -0.24);
    final b = bis - von;
    void ebene(double vor, void Function() draw) => _ebene(c, Iso.toScreen(x + vor, bis), const Offset(Iso.halfW, -Iso.halfH), draw);
    c.drawPath(
      Path()..addPolygon([Iso.toScreen(x, von), Iso.toScreen(x + 0.7, von + 0.7), Iso.toScreen(x + 0.7, bis), Iso.toScreen(x, bis)], true),
      Paint()..shader = Gradient.linear(Iso.toScreen(x, bis), Iso.toScreen(x + 0.35, bis - 0.35), [withAlpha(const Color(0xFF0B1428), 0.5), withAlpha(const Color(0xFF0B1428), 0)]),
    );
    // Schmale Enden gehören zum Übergang: der Balg reicht bis fast zum Gleis.
    if (b < 4) {
      ebene(0, () {
        _verlauf(c, _r(0, b, 0, h), const Color(0xFF07080B), const Color(0xE6111620));
        _falten(c, 0, b, 0.2, h, d, breite: 1 / 9);
        c.drawRect(_r(0, b, 0.16, 0.22), Paint()..color = d(_eisen));
      });
      return;
    }
    ebene(0, () {
      _verlauf(c, _r(0, b, 0, h), const Color(0xFF050609), const Color(0xF20D1119));
      // Achse und Räder im Dunkel.
      for (final u in [b * 0.26, b * 0.74]) {
        c.drawOval(Rect.fromCenter(center: Offset(u, 0.27), width: 0.2, height: 0.54), Paint()..color = d(_stahl));
        c.drawOval(Rect.fromCenter(center: Offset(u + 0.04, 0.27), width: 0.14, height: 0.46), Paint()..color = d(_eisen));
      }
      c.drawRect(_r(b * 0.26, b * 0.74, 0.24, 0.3), Paint()..color = d(shade(_eisen, 0.15)));
      blech(c, 0, b, -0.27, 0, (z) => h + z, d);
      c.drawRect(_r(0, b, h - 0.42, h - 0.27), Paint()..color = d(shade(_eisen, 0.12)));
      c.drawRect(_r(0, b, h - 0.285, h - 0.27), Paint()..color = d(shade(_stahl, 0.2)));
      // Haken und Kuppelkette in der Mitte.
      final eisen = Paint()
        ..color = d(_stahl)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05;
      for (var i = 0; i < 4; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(b / 2, h - 0.38 - i * 0.085), width: i.isEven ? 0.09 : 0.05, height: 0.11), eisen);
      }
      // Bremsschlauch.
      c.drawPath(
        Path()
          ..moveTo(b / 2 + 0.55, h - 0.36)
          ..quadraticBezierTo(b / 2 + 0.6, h - 0.75, b / 2 + 0.3, h - 0.62),
        Paint()
          ..color = d(const Color(0xFF3A3330))
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.05,
      );
      if (schnee) {
        _eiszapfen(c, rng, 0, b, h - 0.42);
        _wehe(c, rng, 0, b, 0.13);
      }
    });
    // Puffer stehen vor: Hülse und Teller.
    for (final u in [b * 0.24, b * 0.76]) {
      const z = kWagenHoch - 0.35;
      for (var i = 0; i <= 5; i++) {
        ebene(0.07 * i, () {
          final r = i == 5 ? 0.21 : 0.1;
          c.drawOval(Rect.fromCenter(center: Offset(u, z), width: r * 2.1, height: r * 2), Paint()..color = d(shade(_stahl, i == 5 ? -0.25 : -0.5 + i * 0.06)));
          if (i < 5) return;
          c.drawOval(Rect.fromCenter(center: Offset(u, z), width: r * 1.86, height: r * 1.76), Paint()..color = d(shade(_stahl, 0.18)));
          c.drawOval(Rect.fromCenter(center: Offset(u - 0.02, z + 0.03), width: r * 0.9, height: r * 0.8), Paint()..color = d(shade(_stahl, 0.42)));
          if (schnee) c.drawArc(Rect.fromCenter(center: Offset(u, z), width: r * 2.1, height: r * 2.1), 0.5, 2.1, false, Paint()..color = _firn..style = PaintingStyle.stroke..strokeWidth = 0.045);
        });
      }
    }
  }

  /// Drehgestell mit zwei Rädern, Rahmen, Achslagern und Federn.
  void _drehgestell(Canvas c, double m) {
    const r = 0.3;
    for (final u in [m - 0.62, m + 0.62]) {
      final o = Offset(u, r);
      Rect kreis(double f) => Rect.fromCenter(center: o, width: r * 2.2 * f, height: r * 2 * f);
      c.drawOval(kreis(1), Paint()..color = const Color(0xFF9AA3B0));
      c.drawOval(kreis(0.93), Paint()..color = const Color(0xFF3B414D));
      c.drawOval(kreis(0.76), Paint()..color = const Color(0xFF191C23));
      final speiche = Paint()
        ..color = const Color(0xFF59606D)
        ..strokeWidth = 0.045;
      for (var i = 0; i < 5; i++) {
        final a = 0.3 + i * math.pi / 5;
        final s = Offset(math.cos(a) * r * 0.8, math.sin(a) * r * 0.74);
        c.drawLine(o - s, o + s, speiche);
      }
      c.drawOval(kreis(0.3), Paint()..color = const Color(0xFF8A93A0));
    }
    // Rahmen mit Achslagern; die Mitte federt.
    final rahmen = Paint()..color = const Color(0xFF2C313B);
    c.drawPath(
      Path()
        ..moveTo(m - 1.02, 0.46)
        ..lineTo(m - 0.42, 0.46)
        ..lineTo(m - 0.26, 0.3)
        ..lineTo(m + 0.26, 0.3)
        ..lineTo(m + 0.42, 0.46)
        ..lineTo(m + 1.02, 0.46)
        ..lineTo(m + 1.02, 0.57)
        ..lineTo(m - 1.02, 0.57)
        ..close(),
      rahmen,
    );
    c.drawRect(_r(m - 1.02, m + 1.02, 0.55, 0.575), Paint()..color = const Color(0xFF5A6270));
    for (final u in [m - 0.62, m + 0.62]) {
      c.drawRRect(RRect.fromRectAndRadius(_r(u - 0.1, u + 0.1, 0.22, 0.5), const Radius.circular(0.03)), Paint()..color = const Color(0xFF3E4552));
      c.drawRect(_r(u - 0.07, u + 0.07, 0.3, 0.33), Paint()..color = const Color(0xFF767F8D));
    }
    final feder = Paint()
      ..color = const Color(0xFF767F8D)
      ..strokeWidth = 0.03;
    for (var i = 0; i < 4; i++) {
      final b = 0.22 - i * 0.045;
      c.drawLine(Offset(m - b, 0.35 + i * 0.045), Offset(m + b, 0.35 + i * 0.045), feder);
    }
  }

  /// Zwischen den Drehgestellen: Batteriekasten, Gasbehälter, Sprengwerk.
  void _kaesten(Canvas c, double a, double b, int nr) {
    if (b - a < 1.2) return;
    final m = (a + b) / 2;
    final stange = Paint()
      ..color = const Color(0xFF565E6B)
      ..strokeWidth = 0.035;
    c.drawLine(Offset(a - 0.1, 0.56), Offset(a + 0.45, 0.2), stange);
    c.drawLine(Offset(a + 0.45, 0.2), Offset(b - 0.45, 0.2), stange);
    c.drawLine(Offset(b - 0.45, 0.2), Offset(b + 0.1, 0.56), stange);
    final breit = math.min(1.3, b - a - 0.7);
    if (nr.isEven) {
      final r = _r(m - breit / 2, m + breit / 2, 0.24, 0.58);
      c.drawRect(r, Paint()..color = const Color(0xFF2F3541));
      c.drawRect(_r(r.left, r.right, 0.55, 0.58), Paint()..color = schnee ? _firn : const Color(0xFF565E6B));
      for (var i = 0; i < 2; i++) {
        final t = _r(r.left + 0.06 + i * breit / 2, r.left + breit / 2 - 0.03 + i * breit / 2, 0.28, 0.52);
        c.drawRect(t, Paint()..color = const Color(0xFF3C4452));
        c.drawRect(_r(t.center.dx - 0.05, t.center.dx + 0.05, 0.42, 0.445), Paint()..color = const Color(0xFF8A93A0));
      }
    } else {
      final r = RRect.fromRectAndRadius(_r(m - breit / 2, m + breit / 2, 0.24, 0.52), const Radius.circular(0.13));
      c.drawRRect(r, Paint()..shader = Gradient.linear(const Offset(0, 0.52), const Offset(0, 0.24), const [Color(0xFF6A7382), Color(0xFF20242C)]));
      for (final u in [m - breit * 0.28, m + breit * 0.28]) {
        c.drawRect(_r(u - 0.025, u + 0.025, 0.23, 0.6), Paint()..color = const Color(0xFF171A20));
      }
    }
  }

  void _puffer(Canvas c, double m) {
    for (final s in const [-1, 1]) {
      c.drawRect(Rect.fromLTRB(math.min(m, m + s * 0.3), 0.46, math.max(m, m + s * 0.3), 0.54), Paint()..color = const Color(0xFF4A515E));
      c.drawRect(Rect.fromLTRB(m + s * 0.04 - 0.02, 0.38, m + s * 0.04 + 0.02, 0.62), Paint()..color = const Color(0xFF8A93A0));
    }
  }

  /// Aufstieg am Wagenende: zwei Stufen an Laschen.
  void _tritt(Canvas c, double m) {
    final lasche = Paint()
      ..color = const Color(0xFF3A414D)
      ..strokeWidth = 0.035;
    for (final u in [m - 0.19, m + 0.19]) {
      c.drawLine(Offset(u, 0.16), Offset(u, kWagenHoch - 0.26), lasche);
    }
    for (final z in const [0.18, 0.38]) {
      c.drawRect(_r(m - 0.22, m + 0.22, z, z + 0.05), Paint()..color = const Color(0xFF59616E));
      c.drawRect(_r(m - 0.22, m + 0.22, z + 0.035, z + (schnee ? 0.075 : 0.05)), Paint()..color = schnee ? _firn : const Color(0xFF8A93A0));
    }
  }

  void _trittstufen(Canvas c, double m, {required double breit}) {
    for (final (z, vor) in const [(0.12, 0.0), (0.34, 0.06), (0.54, 0.12)]) {
      final r = _r(m - breit / 2 + vor, m + breit / 2 - vor, z, z + 0.07);
      c.drawRect(r, Paint()..color = const Color(0xFF4A515E));
      c.drawRect(_r(r.left, r.right, z + 0.045, z + 0.08), Paint()..color = schnee ? _firn : const Color(0xFF8A93A0));
    }
  }

  void _eiszapfen(Canvas c, Rng rng, double von, double bis, double z) {
    for (var u = von + 0.2; u < bis - 0.1; u += 0.22 + rng.nextDouble() * 0.7) {
      for (var i = 0; i < 1 + rng.nextInt(3); i++) {
        final x = u + i * 0.075, l = 0.05 + rng.nextDouble() * 0.12, b = 0.016 + rng.nextDouble() * 0.012;
        c.drawPath(Path()..addPolygon([Offset(x - b, z), Offset(x + b, z), Offset(x, z - l)], true), Paint()..color = withAlpha(_eis, 0.8));
      }
    }
  }

  /// Schneewehe am Fuß: Der Zug steckt fest.
  void _wehe(Canvas c, Rng rng, double von, double bis, double hoch) {
    final p0 = rng.nextDouble() * 6;
    double z(double u) => hoch * (0.55 + 0.3 * math.sin(u * 0.9 + p0) + 0.25 * math.sin(u * 2.3 + p0 * 2));
    final pfad = Path()..moveTo(von - 0.05, -0.02);
    pfad.lineTo(von - 0.05, z(von));
    for (var u = von; u < bis; u += 0.12) {
      pfad.lineTo(u, z(u));
    }
    pfad
      ..lineTo(bis + 0.03, z(bis))
      ..lineTo(bis + 0.03, -0.02)
      ..close();
    c.drawPath(pfad, Paint()..shader = Gradient.linear(Offset(0, hoch * 1.1), Offset.zero, [_firn, mix(_firn, const Color(0xFF8FA3C2), 0.55)]));
  }

  // --- Geländer der offenen Plattform ----------------------------------------

  /// Geländer auf einer Randkachel; [bits] nach [Zug.gelaender].
  void gelaender(Canvas c, int kx, int ky, int bits) {
    final pen = IsoPen(c, kx.toDouble(), ky.toDouble());
    final s = bits & 1 != 0, o = bits & 2 != 0, n = bits & 4 != 0, w = bits & 8 != 0;
    // Riffelblech des Rands, etwas verschneit.
    void rand(double u0, double v0, double u1, double v1) {
      pen.poly([pen.w(u0, v0, 0), pen.w(u1, v0, 0), pen.w(u1, v1, 0), pen.w(u0, v1, 0)], pen.fill(const Color(0xFF39404C)));
      if (schnee) {
        weicherFleck(c, pen.w((u0 + u1) / 2, (v0 + v1) / 2, 0), math.max(u1 - u0, 0.3) * 17, math.max(v1 - v0, 0.3) * 13, 0, _firn, 0.8);
      }
    }

    const i = 0.2;
    if (s) rand(0, 1 - i, 1, 1);
    if (n) rand(0, 0, 1, i);
    if (o) rand(1 - i, 0, 1, 1);
    if (w) rand(0, 0, i, 1);
    final ecke = !s && !o && !n && !w;
    if (ecke) {
      final u0 = bits & (16 | 32) != 0 ? 1 - i : 0.0, v0 = bits & (16 | 128) != 0 ? 1 - i : 0.0;
      rand(u0, v0, u0 + i, v0 + i);
    }
    // Felder von hinten nach vorn.
    const a = 1 - i + 0.04, b = i - 0.04;
    if (s) _feldlauf(pen, const Offset(0, a), const Offset(1, a));
    if (o) _feldlauf(pen, const Offset(a, 0), const Offset(a, 1));
    if (n) _feldlauf(pen, const Offset(0, b), const Offset(1, b));
    if (w) _feldlauf(pen, const Offset(b, 0), const Offset(b, 1));
    if (ecke) {
      final u = bits & (16 | 32) != 0 ? a : b, v = bits & (16 | 128) != 0 ? a : b;
      final e = Offset(u, v), zuX = Offset(u > 0.5 ? 1 : 0, v), zuY = Offset(u, v > 0.5 ? 1 : 0);
      _feldlauf(pen, e, zuX, kurz: true);
      _feldlauf(pen, e, zuY, kurz: true);
      _pfosten(pen, e);
    }
  }

  void _feldlauf(IsoPen pen, Offset a, Offset b, {bool kurz = false}) {
    final c = pen.c;
    Offset p(double t, double z) {
      final q = Offset.lerp(a, b, t)!;
      return pen.w(q.dx, q.dy, z);
    }

    const dunkel = Color(0xFF141820), licht = Color(0xFF6F7C90);
    void stab(double t0, double z0, double t1, double z1, double d) {
      c.drawLine(p(t0, z0), p(t1, z1), pen.stroke(dunkel, d + 0.9));
      c.drawLine(p(t0, z0).translate(-0.35, -0.35), p(t1, z1).translate(-0.35, -0.35), pen.stroke(licht, d * 0.55));
    }

    if (!kurz) {
      for (var i = 0; i < 6; i++) {
        final t = (i + 0.5) / 6;
        stab(t, 0.06, t, 0.42, 1.1);
      }
      // Ringe zwischen Mittel- und Handlauf.
      for (var i = 0; i < 3; i++) {
        final t = (i + 0.5) / 3;
        final ring = Path();
        for (var k = 0; k <= 16; k++) {
          final w = k * math.pi / 8;
          final q = p(t + math.cos(w) * 0.11, 0.52 + math.sin(w) * 0.09);
          k == 0 ? ring.moveTo(q.dx, q.dy) : ring.lineTo(q.dx, q.dy);
        }
        c.drawPath(ring, pen.stroke(dunkel, 1.9));
        c.drawPath(ring, pen.stroke(licht, 0.8));
      }
    }
    stab(0, 0.06, 1, 0.06, 1.4);
    stab(0, 0.42, 1, 0.42, 1.4);
    // Handlauf aus Messing, darauf Schnee.
    c.drawLine(p(0, 0.635), p(1, 0.635), pen.stroke(shade(kWagengold, -0.55), 3.6));
    c.drawLine(p(0, 0.65), p(1, 0.65), pen.stroke(kWagengold, 2.0));
    if (schnee) {
      c.drawLine(p(0, 0.685), p(1, 0.685), pen.stroke(shade(const Color(0xFF8FA3C2), 0.1), 2.8));
      c.drawLine(p(0, 0.7), p(1, 0.7), pen.stroke(_firn, 2.0));
    }
    if (!kurz) _pfosten(pen, a);
  }

  void _pfosten(IsoPen pen, Offset q) {
    final c = pen.c;
    final u = pen.w(q.dx, q.dy, 0), o = pen.w(q.dx, q.dy, 0.68);
    c.drawLine(u, o, pen.stroke(const Color(0xFF141820), 4.2));
    c.drawLine(u.translate(-0.6, 0), o.translate(-0.6, 0), pen.stroke(const Color(0xFF7D8A9E), 1.4));
    c.drawCircle(o.translate(0, -1.6), 3.0, pen.fill(shade(kWagengold, -0.35)));
    c.drawCircle(o.translate(-0.5, -2.2), 1.9, pen.fill(shade(kWagengold, 0.15)));
    if (schnee) c.drawOval(Rect.fromCenter(center: o.translate(0, -3.9), width: 5, height: 2.4), pen.fill(_firn));
  }

  /// Rote Zuglaterne, die außen am Geländer hängt (Fuß bei [x], [y]).
  void schlusslaterne(Canvas c, double x, double y) {
    final pen = IsoPen(c, x - 0.5, y - 0.5);
    pen.cylinder(0.5, 0.5, 0.012, 0.52, 0.66, _eisen);
    pen.box(0.4, 0.4, 0.6, 0.6, 0.24, 0.52, const Color(0xFF8E1B16), edge: const Color(0xFF17191F), top: _eisen);
    final m = pen.p(0.5, 0.6, 0.38), n = pen.p(0.6, 0.5, 0.38);
    for (final o in [m, n]) {
      c.drawCircle(o, 3.4, pen.fill(const Color(0xFFFF4B36)));
      c.drawCircle(o, 1.7, pen.fill(mix(const Color(0xFFFF4B36), _white, 0.6)));
    }
    pen.cylinder(0.5, 0.5, 0.1, 0.52, 0.6, _eisen, rTop: 0.03);
  }
}
