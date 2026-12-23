import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'palette.dart';

/// Ein Schwimmbecken aus zusammenhängenden `becken`-Kacheln.
///
/// Die Kacheln bleiben begehbar, wie der Raumplan es vorsieht: Wer hindurch
/// geht, watet bis zu den Oberschenkeln im Wasser ([tiefe]). Das Becken selbst
/// liegt fest im Bodenbild, nur Lichtnetze und Ringe bewegen sich ([glanz]).
class Becken {
  Becken(this.feld);

  /// Fläche in Weltkoordinaten (Kacheln).
  final Rect feld;

  /// Wasserspiegel und Grund unter der Bodenebene, in Höheneinheiten.
  static const double spiegel = -0.12, grund = -0.44;

  static const _tuerkis = Color(0xFF2FB9BE);
  static const _hell = Color(0xFF9BF0E6);
  static const _white = Color(0xFFFFFFFF);

  /// Alle Becken der Karte; nur rechteckige Flächen gelten.
  static List<Becken> aus(Iterable<PropDef> props) => [
        for (final f in felder(props, 'becken')) Becken(f),
      ];

  /// Rechtecke aus zusammenhängenden Kacheln der Art [typ].
  static List<Rect> felder(Iterable<PropDef> props, String typ) {
    final offen = {for (final p in props) if (p.type == typ) Pt(p.x, p.y)};
    final out = <Rect>[];
    while (offen.isNotEmpty) {
      final start = offen.reduce((a, b) => a.y < b.y || (a.y == b.y && a.x < b.x) ? a : b);
      var r = start.x, u = start.y;
      while (offen.contains(Pt(r + 1, start.y))) {
        r++;
      }
      while ([for (var x = start.x; x <= r; x++) x].every((x) => offen.contains(Pt(x, u + 1)))) {
        u++;
      }
      for (var y = start.y; y <= u; y++) {
        for (var x = start.x; x <= r; x++) {
          offen.remove(Pt(x, y));
        }
      }
      out.add(Rect.fromLTRB(start.x.toDouble(), start.y.toDouble(), r + 1.0, u + 1.0));
    }
    return out;
  }

  /// Wie tief man bei ([x], [y]) steht (0 = am Rand); über Stufen am Rand
  /// geht es weich hinein.
  double tiefe(double x, double y) {
    if (!feld.contains(Offset(x, y))) return 0;
    final rand = [x - feld.left, feld.right - x, y - feld.top, feld.bottom - y].reduce(math.min);
    final k = (rand / 0.45).clamp(0.0, 1.0);
    return -grund * k * k * (3 - 2 * k);
  }

  /// Zeichnet das Becken in das Bodenbild (Canvas auf der Bodenebene).
  void boden(Canvas c, ScenePalette pal) {
    final r = feld;
    // Umrandung: helle Decksteine mit Mosaikband
    final rand = r.inflate(0.16);
    c.drawRRect(RRect.fromRectAndRadius(rand.shift(const Offset(0.03, 0.03)), const Radius.circular(0.05)), Paint()..color = const Color(0x55000000));
    c.drawRRect(RRect.fromRectAndRadius(rand, const Radius.circular(0.05)), Paint()..color = const Color(0xFFD9D3C4));
    final fuge = Paint()
      ..color = const Color(0x55706A5C)
      ..strokeWidth = 0.014;
    for (var x = r.left; x <= r.right + 0.01; x += 0.5) {
      c.drawLine(Offset(x, rand.top), Offset(x, r.top), fuge);
      c.drawLine(Offset(x, r.bottom), Offset(x, rand.bottom), fuge);
    }
    for (var y = r.top; y <= r.bottom + 0.01; y += 0.5) {
      c.drawLine(Offset(rand.left, y), Offset(r.left, y), fuge);
      c.drawLine(Offset(r.right, y), Offset(rand.right, y), fuge);
    }
    c.save();
    c.clipRect(r);
    // Auf der Bodenebene heißt „tiefer": im Bild nach unten, also (+d, +d).
    double ab(double z) => -z * Iso.unitZ / (2 * Iso.halfH);
    final dw = ab(spiegel), dg = ab(grund);
    // Beckenwände im Norden und Westen: gemauert mit kleinen Kacheln
    c.drawRect(r, Paint()..color = const Color(0xFF16646F));
    c.drawPath(Path()..addPolygon([r.topLeft, r.topRight, r.topRight + Offset(dw, dw), r.topLeft + Offset(dw, dw)], true), Paint()..color = const Color(0xFF9CD6D6));
    c.drawPath(Path()..addPolygon([r.topLeft, r.bottomLeft, r.bottomLeft + Offset(dw, dw), r.topLeft + Offset(dw, dw)], true), Paint()..color = const Color(0xFF6FB4BA));
    final band = Paint()
      ..color = const Color(0xCC1F5F8C)
      ..strokeWidth = 0.035;
    c.drawLine(r.topLeft + Offset(dw * 0.45, dw * 0.45), r.topRight + Offset(dw * 0.45, dw * 0.45), band);
    c.drawLine(r.topLeft + Offset(dw * 0.45, dw * 0.45), r.bottomLeft + Offset(dw * 0.45, dw * 0.45), band);
    // Wasser: Grund schimmert durch, zur Mitte hin tiefer
    final w = r.shift(Offset(dw, dw));
    c.clipRect(w);
    c.drawRect(w, Paint()..shader = Gradient.linear(w.topLeft, w.bottomRight, const [Color(0xFF3CC3C6), Color(0xFF1F9AA8), Color(0xFF17788C)], const [0, 0.5, 1]));
    final g = r.shift(Offset(dg, dg));
    final kachel = Paint()
      ..color = withAlpha(const Color(0xFF0E5566), 0.28)
      ..strokeWidth = 0.012;
    for (var x = g.left - 1; x < g.right + 1; x += 0.25) {
      c.drawLine(Offset(x, w.top), Offset(x, w.bottom), kachel);
    }
    for (var y = g.top - 1; y < g.bottom + 1; y += 0.25) {
      c.drawLine(Offset(w.left, y), Offset(w.right, y), kachel);
    }
    // Wände unter Wasser
    c.drawPath(Path()..addPolygon([w.topLeft, w.topRight, g.topRight, g.topLeft], true), Paint()..color = withAlpha(const Color(0xFF7FE0DC), 0.55));
    c.drawPath(Path()..addPolygon([w.topLeft, w.bottomLeft, g.bottomLeft, g.topLeft], true), Paint()..color = withAlpha(const Color(0xFF178C9A), 0.5));
    // Zwei dunkle Bahnlinien am Grund
    final bahn = Paint()..color = withAlpha(const Color(0xFF0B3F5C), 0.5);
    for (final k in const [0.33, 0.67]) {
      final y = g.top + r.height * k;
      c.drawRect(Rect.fromLTRB(g.left + 0.4, y - 0.05, g.right - 0.5, y + 0.05), bahn);
    }
    // Unterwasserlampen in der Nordwand
    for (final x in _lampen) {
      final m = Offset(x + (dw + dg) / 2, r.top + (dw + dg) / 2);
      c.drawCircle(m, 1.5, Paint()..shader = Gradient.radial(m, 1.5, [withAlpha(_hell, 0.75), withAlpha(_tuerkis, 0.25), withAlpha(_tuerkis, 0)], const [0, 0.4, 1]));
      c.drawCircle(m, 0.09, Paint()..color = const Color(0xFFF2FFF8));
    }
    c.restore();
    // Einlaufrost (Skimmer) in der Mitte des Südrands
    final s = Rect.fromCenter(center: Offset(r.center.dx - 0.5, r.bottom + 0.08), width: 0.5, height: 0.11);
    c.drawRect(s, Paint()..color = const Color(0xFF6E7A7C));
    for (var i = 1; i < 6; i++) {
      final x = s.left + s.width * i / 6;
      c.drawLine(Offset(x, s.top), Offset(x, s.bottom), Paint()
        ..color = const Color(0xFF2A3236)
        ..strokeWidth = 0.02);
    }
  }

  /// Orte der Unterwasserlampen (x) an der Nordwand.
  List<double> get _lampen => [feld.left + feld.width * 0.25, feld.left + feld.width * 0.72];

  /// Chromleiter an der Ostseite, in Weltkoordinaten auf dem Bildschirm.
  void leiter(Canvas c) {
    final x = feld.right, y = feld.center.dy;
    final rohr = Paint()
      ..color = const Color(0xFFDDE4E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final d in const [-0.22, 0.16]) {
      final o = Iso.toScreen(x + 0.12, y + d), h = Iso.toScreen(x + 0.1, y + d, 0.36), v = Iso.toScreen(x - 0.1, y + d, 0.34), u = Iso.toScreen(x - 0.1, y + d, spiegel);
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..lineTo(h.dx, h.dy)
          ..quadraticBezierTo((h.dx + v.dx) / 2, math.min(h.dy, v.dy) - 3.5, v.dx, v.dy)
          ..lineTo(u.dx, u.dy),
        rohr,
      );
    }
    c.drawLine(Iso.toScreen(x - 0.1, y - 0.22, 0.05), Iso.toScreen(x - 0.1, y + 0.16, 0.05), rohr..strokeWidth = 1.4);
  }

  static double _hash(int a, int b) {
    var n = (a * 374761393 + b * 668265263) & 0x7fffffff;
    n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff;
    return (n & 0xffff) / 0xffff;
  }

  /// Lichtnetz auf dem Wasser, bei [regen] dazu Ringe von Tropfen. Nur
  /// aufhellend, über der fertigen Welt gezeichnet.
  void glanz(Canvas c, Rect cull, double t, {required bool regen, double kraft = 1}) {
    final ecken = [
      Iso.toScreen(feld.left, feld.top, spiegel),
      Iso.toScreen(feld.right, feld.top, spiegel),
      Iso.toScreen(feld.right, feld.bottom, spiegel),
      Iso.toScreen(feld.left, feld.bottom, spiegel),
    ];
    final rahmen = Rect.fromLTRB(ecken[3].dx, ecken[0].dy, ecken[1].dx, ecken[2].dy);
    if (!cull.overlaps(rahmen)) return;
    c.save();
    c.clipPath(Path()..addPolygon(ecken, true));
    final netz = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.plus;
    final path = Path();
    for (var y = 0; y < feld.height * 2; y++) {
      for (var x = 0; x < feld.width * 1.5; x++) {
        final a = _hash(x, y * 3 + 1), b = _hash(x + 7, y * 5 + 2);
        final wx = feld.left + (x + a) / 1.5 + math.sin(t * (0.5 + b * 0.4) + a * 9) * 0.1;
        final wy = feld.top + (y + b) / 2 + math.cos(t * (0.45 + a * 0.4) + b * 9) * 0.08;
        final l = 0.14 + 0.1 * math.sin(t * 0.8 + a * 20);
        final p = Iso.toScreen(wx - l, wy + l * 0.6, spiegel), q = Iso.toScreen(wx + l, wy - l * 0.5, spiegel);
        final m = Iso.toScreen(wx + 0.05, wy + 0.12, spiegel);
        path
          ..moveTo(p.dx, p.dy)
          ..quadraticBezierTo(m.dx, m.dy, q.dx, q.dy);
      }
    }
    netz
      ..strokeWidth = 1.1
      ..color = withAlpha(_hell, 0.28 * kraft);
    c.drawPath(path, netz);
    if (regen) {
      final n = (feld.width * feld.height * 1.1).round();
      for (var i = 0; i < n; i++) {
        final dauer = 0.8 + _hash(i, 3) * 0.7;
        final z = t / dauer + _hash(i, 4);
        final k = z % 1.0, runde = z.floor();
        final o = Iso.toScreen(feld.left + _hash(i, runde) * feld.width, feld.top + _hash(i + 50, runde) * feld.height, spiegel);
        netz
          ..strokeWidth = 0.8
          ..color = withAlpha(_white, 0.5 * (1 - k) * kraft);
        c.drawOval(Rect.fromCenter(center: o, width: 3 + k * 13, height: 1.5 + k * 6.5), netz);
      }
    }
    c.restore();
  }

  /// Zeichnet eine Figur bei [o], die [t] tief im Wasser steht: abgesenkt,
  /// am Wasserspiegel abgeschnitten, mit Ringen um die Beine.
  static void waten(Canvas c, Offset o, double tief, double zeit, void Function() malen) {
    if (tief <= 0.01) return malen();
    final senk = tief * Iso.unitZ;
    final w = o.translate(0, -spiegel * Iso.unitZ);
    final unterWasser = senk > -spiegel * Iso.unitZ;
    c.save();
    if (unterWasser) {
      c.clipPath(
        Path()
          ..addRect(Rect.fromLTRB(o.dx - 90, o.dy - 160, o.dx + 90, w.dy))
          ..addOval(Rect.fromCenter(center: w, width: 26, height: 9)),
      );
    }
    c.translate(0, senk);
    malen();
    c.restore();
    if (!unterWasser) return;
    final ring = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 2; i++) {
      final k = (zeit * 0.55 + i * 0.5) % 1.0;
      ring
        ..strokeWidth = 1.2 - k * 0.5
        ..color = withAlpha(const Color(0xFFD8FFF8), 0.55 * (1 - k));
      c.drawArc(Rect.fromCenter(center: w, width: 26 + k * 20, height: 9 + k * 9), 0.1, math.pi - 0.2, false, ring);
    }
  }
}
