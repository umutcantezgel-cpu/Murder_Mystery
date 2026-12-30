import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Pt;

import '../iso_math.dart';
import '../szenen_erweiterung.dart';
import 'figure_painter.dart';
import 'palette.dart';
import 'regie_zeichen.dart';
import 'static_scene.dart';

/// Wer nicht mehr aufsteht: Die Figur liegt oder sitzt mit geschlossenen Augen da,
/// wo man sie gefunden hat. Eine Decke liegt über ihr oder auf ihrem Schoß.
abstract final class RuhestattMaler {
  /// Feld des Bildes und Tiefe, in der es gemalt wird.
  static ({Rect feld, double tiefe}) lage(StaticScene scene, Ruhestatt r) {
    final o = Iso.toScreen(r.x, r.y, r.hoehe);
    final moebel = scene.propAt[Pt(r.x.floor(), r.y.floor())];
    final tiefe = r.x + r.y;
    return (feld: Rect.fromLTRB(o.dx - 44, o.dy - (r.sitzt ? 74 : 40), o.dx + 44, o.dy + 26), tiefe: moebel == null ? tiefe : math.max(tiefe, moebel.depth + 0.01));
  }

  static void male(Canvas c, FigurePainter figur, StaticScene scene, Ruhestatt r, FigureLook look, {required void Function(StaticDrawable) moebel}) =>
      r.sitzt ? _sitzend(c, figur, scene, r, look, moebel) : _liegend(c, figur, r, look);

  static void _liegend(Canvas c, FigurePainter figur, Ruhestatt r, FigureLook look) {
    final o = Iso.toScreen(r.x, r.y, r.hoehe);
    schatten(c, o);
    RegieZeichen.inHaltung(c, o, 1, () {
      final decke = r.decke;
      if (decke == null) return figur.standing(c, o, look, facing: math.pi / 4, shadow: false, schlaeft: true);
      c.save();
      c.translate(o.dx, o.dy);
      _tuch(c, decke);
      c.restore();
    });
  }

  /// Schatten entlang des Körpers.
  static void schatten(Canvas c, Offset o) {
    c.save();
    c.translate(o.dx, o.dy + 1);
    c.rotate(math.atan2(Iso.halfH, Iso.halfW));
    c.scale(1, 0.27);
    c.drawCircle(Offset.zero, 34, Paint()..shader = Gradient.radial(Offset.zero, 34, [withAlpha(_schwarz, 0.55), withAlpha(_schwarz, 0)], const [0.45, 1]));
    c.restore();
  }

  static const _wolle = [Color(0xFFA8453E), Color(0xFF3F6E8C), Color(0xFFC08A3A), Color(0xFF5B7D52), Color(0xFF80588F)];

  /// Eine karierte Wolldecke bis zur Brust für alle, die nur schlafen: Sie hebt und senkt sich mit dem Atem.
  /// Gemalt wird im gekippten Bild der liegenden Figur mit den Füßen bei [o].
  static void zudecken(Canvas c, Offset o, int welche, double t, {bool klein = false}) {
    final f = _wolle[welche % _wolle.length], atem = math.sin(t * 1.2) * 0.7;
    c.save();
    c.translate(o.dx, o.dy);
    // Kindern reicht sie sonst bis über die Nase.
    if (klein) c.scale(0.92, 0.74);
    final form = Path()
      ..moveTo(12.5 + atem, -37)
      ..cubicTo(14.5 + atem, -26, 11.5, -14, 11, -4)
      ..cubicTo(11, 2, 8, 6, 3, 6)
      ..cubicTo(-5, 8.5, -13, 8, -18, 5.5)
      ..cubicTo(-16.5, 0, -20.5, -5, -18.5, -11)
      ..cubicTo(-17, -17, -21, -23, -18.5, -29)
      ..cubicTo(-17.5, -33, -18.5, -36, -16.5, -39)
      ..cubicTo(-7, -42 - atem, 4, -41.5 - atem, 12.5 + atem, -37)
      ..close();
    c.drawPath(form, Paint()..shader = Gradient.linear(const Offset(13, 0), const Offset(-20, 0), [shade(f, 0.16), f, shade(f, -0.2), shade(f, -0.42)], const [0, 0.35, 0.62, 1]));
    c.save();
    c.clipPath(form);
    final hell = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = withAlpha(shade(f, 0.6), 0.4);
    final dunkel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = withAlpha(shade(f, -0.6), 0.35);
    for (var y = -34.0; y < 8; y += 9) {
      c.drawPath(Path()..moveTo(-22, y)..quadraticBezierTo(-4, y - 3 - atem, 16, y + 1), dunkel);
      c.drawPath(Path()..moveTo(-22, y + 3)..quadraticBezierTo(-4, y - atem, 16, y + 4), hell);
    }
    for (final x in const [-12.0, -3.0, 6.0]) {
      c.drawPath(Path()..moveTo(x, -42)..quadraticBezierTo(x + 2.5, -18, x, 9), dunkel);
      c.drawPath(Path()..moveTo(x + 2.8, -42)..quadraticBezierTo(x + 5, -18, x + 2.6, 9), hell);
    }
    // Umgeschlagener Rand an der Brust.
    c.drawPath(
        Path()
          ..moveTo(-20, -37.5)
          ..quadraticBezierTo(-2, -41.5 - atem, 15, -35.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.6
          ..color = shade(f, 0.42));
    c.restore();
    c.drawPath(
        form,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = withAlpha(shade(f, -0.75), 0.85));
    c.restore();
  }

  /// Ein Tuch über der ganzen Person: Darunter zeichnen sich Kopf, Schultern und Füße ab.
  static void _tuch(Canvas c, Color f) {
    // Links hängt das Tuch in Falten herab.
    final form = Path()
      ..moveTo(6.5, -56)
      ..cubicTo(9, -52, 9.5, -47, 12, -42)
      ..cubicTo(13.5, -30, 10.5, -18, 9, -6)
      ..cubicTo(9.5, 0, 7.5, 4.5, 3, 4.5)
      ..cubicTo(-4, 7, -13, 8, -20, 5.5)
      ..cubicTo(-18, 1, -23.5, -3, -21.5, -8)
      ..cubicTo(-19.5, -12, -25, -17, -22.5, -22)
      ..cubicTo(-20.5, -27, -26, -31, -23.5, -37)
      ..cubicTo(-21, -42, -25.5, -46, -23, -52)
      ..cubicTo(-17, -57, -11, -60, -5, -60.5)
      ..cubicTo(-0.5, -62, 4, -60.5, 6.5, -56)
      ..close();
    c.drawPath(form, Paint()..shader = Gradient.linear(const Offset(12, 0), const Offset(-24, 0), [shade(f, 0.12), f, shade(f, -0.22), shade(f, -0.36), shade(f, -0.5)], const [0, 0.3, 0.55, 0.62, 1]));
    c.save();
    c.clipPath(form);
    // Kopf, Schultern, Hände und Fußspitzen heben das Tuch an.
    void woelbung(Offset m, double breit, double lang, double hell) {
      c.save();
      c.translate(m.dx, m.dy);
      c.scale(breit, lang);
      c.drawCircle(Offset.zero, 1, Paint()..shader = Gradient.radial(const Offset(0.25, 0), 1, [withAlpha(shade(f, 0.3), hell), withAlpha(shade(f, 0.3), 0)]));
      c.restore();
    }

    woelbung(const Offset(0, -51), 8, 8, 0.8);
    woelbung(const Offset(0, -33), 11, 11, 0.45);
    woelbung(const Offset(1, -15), 7, 13, 0.3);
    woelbung(const Offset(2, -0.5), 5, 4.5, 0.65);
    final falte = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void linie(double y, double weit, double bogen, double staerke, double deutlich) => c.drawPath(
        Path()
          ..moveTo(-25, y)
          ..quadraticBezierTo(-14, y + bogen, weit, y + bogen * 0.3),
        falte
          ..strokeWidth = staerke
          ..color = withAlpha(shade(f, -0.65), deutlich));
    // Unter dem Kinn sinkt das Tuch ein, sonst fällt es vom Körper herab.
    linie(-43.5, 7, 1.6, 1.3, 0.5);
    for (final (y, weit, bogen) in const [(-48.0, -9.0, 1.0), (-34.0, -6.0, -2.0), (-28.0, -10.0, 1.5), (-19.0, -4.0, 2.0), (-12.5, -10.0, -1.0), (-4.0, -3.0, -1.6), (1.0, -9.0, 1.2)]) {
      linie(y, weit, bogen, 1, 0.42);
    }
    c.restore();
    c.drawPath(form, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = withAlpha(shade(f, -0.7), 0.8));
  }

  static void _sitzend(Canvas c, FigurePainter figur, StaticScene scene, Ruhestatt r, FigureLook look, void Function(StaticDrawable) moebel) {
    final platz = scene.sitzplatz(r.x, r.y), sitz = platz?.sitz;
    if (platz == null || sitz == null) return _liegend(c, figur, r, look);
    final o = Iso.toScreen(r.x, r.y) + sitz.versatz;
    void teil(SitzTeil t) => figur.standing(c, o, look, facing: sitz.blick, kopf: sitz.blick, sitz: sitz.hoehe, teil: t, shadow: false, schlaeft: true);
    if (sitz.davor) {
      teil(SitzTeil.beine);
      moebel(platz);
      teil(SitzTeil.rumpf);
    } else {
      teil(SitzTeil.ganz);
    }
    _aufDemSchoss(c, o, sitz.blick, sitz.hoehe, r);
    if (sitz.davor) {
      c.save();
      c.clipPath(sitz.lehne(platz.x, platz.y));
      moebel(platz);
      c.restore();
    }
  }

  /// Decke über den Knien oder ein Hut darauf. [blick] zeigt, wohin die Knie zeigen.
  static void _aufDemSchoss(Canvas c, Offset o, double blick, double hoehe, Ruhestatt r) {
    final d = Iso.facingToScreen(blick), seite = d.dx < 0 ? -1.0 : 1.0;
    c.save();
    c.translate(o.dx, o.dy - hoehe - 3.5);
    c.scale(seite, 1);
    if (r.decke case final f?) {
      final ab = hoehe * 0.72;
      final form = Path()
        ..moveTo(-7.5, -4.5)
        ..quadraticBezierTo(-1, -8, 5, -5)
        ..lineTo(14, -0.5)
        ..quadraticBezierTo(16.5, 1, 16, 4)
        ..lineTo(15.5, 4 + ab)
        ..quadraticBezierTo(11, 6.5 + ab, 6, 8 + ab)
        ..quadraticBezierTo(3, 4 + ab, 0, 4 + ab * 0.8)
        ..quadraticBezierTo(-5, 3 + ab * 0.5, -8.5, 4)
        ..close();
      c.drawPath(form, Paint()..shader = Gradient.linear(const Offset(0, -7), Offset(3, 8 + ab), [shade(f, 0.16), f, shade(f, -0.34)], const [0, 0.42, 1]));
      c.save();
      c.clipPath(form);
      final falte = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round
        ..color = withAlpha(shade(f, -0.6), 0.45);
      c.drawPath(Path()..moveTo(6, 4)..quadraticBezierTo(7.5, 8, 6.5, 9 + ab), falte);
      c.drawPath(Path()..moveTo(11.5, 3)..quadraticBezierTo(12.5, 7, 11.5, 8 + ab), falte);
      if (r.blumen) {
        for (final (x, y) in const [(-4.0, -2.6), (1.2, -3.8), (5.4, -0.6), (0.2, 1.6), (10.6, 1.0), (13.6, 5.2), (9.2, 6.4), (4.4, 5.2), (11.8, 10.6), (7.4, 11.4)]) {
          _gaensebluemchen(c, Offset(x, y));
        }
      }
      c.restore();
      c.drawPath(form, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = withAlpha(shade(f, -0.65), 0.7));
    }
    if (r.hut case final f?) {
      c.translate(9.5, -1.5);
      c.drawOval(Rect.fromCenter(center: const Offset(0, 1), width: 15, height: 6.6), Paint()..color = withAlpha(_schwarz, 0.3));
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 15, height: 6.4), Paint()..shader = Gradient.linear(const Offset(-7, -3), const Offset(7, 3), [shade(f, 0.15), shade(f, -0.2)]));
      final kopf = Path()
        ..moveTo(-4.4, -0.2)
        ..cubicTo(-4.4, -5.6, -2.4, -6.8, 0, -5.8)
        ..cubicTo(2.4, -6.8, 4.4, -5.6, 4.4, -0.2)
        ..quadraticBezierTo(0, 2, -4.4, -0.2)
        ..close();
      c.drawPath(kopf, Paint()..shader = Gradient.linear(const Offset(-4, -5), const Offset(4, 0), [shade(f, 0.2), shade(f, -0.22)]));
      c.drawPath(
          Path()
            ..moveTo(-4.4, -1.4)
            ..quadraticBezierTo(0, 0.9, 4.4, -1.4),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = shade(f, -0.6));
    }
    c.restore();
  }

  static void _gaensebluemchen(Canvas c, Offset m) {
    final blatt = Paint()..color = const Color(0xFFF4F1E6);
    for (var i = 0; i < 5; i++) {
      final w = i * 2 * math.pi / 5;
      c.drawCircle(m + Offset(math.cos(w) * 1.05, math.sin(w) * 0.85), 0.62, blatt);
    }
    c.drawCircle(m, 0.6, Paint()..color = const Color(0xFFE8B93A));
  }

  static const _schwarz = Color(0xFF000000);
}
