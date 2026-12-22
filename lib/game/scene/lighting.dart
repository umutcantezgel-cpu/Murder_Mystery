import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'palette.dart';

enum LightMode { day, council, night }

/// Eine Lichtquelle auf dem Boden der Szene.
class SceneLight {
  final double x, y;
  final double radius;

  /// Taschenlampe in Blickrichtung (Radiant), sonst `null`.
  final double? cone;
  final double strength;
  final Color farbe;

  const SceneLight(this.x, this.y, this.radius, {this.cone, this.strength = 1, this.farbe = const Color(0xFFFFF0D2)});
}

/// Ein Licht-Prop mit warmem Schein.
class GlowLight {
  final double x, y, z;
  final double radius;
  final Color color;
  final double strength;

  const GlowLight(this.x, this.y, this.z, this.radius, this.color, this.strength);
}

/// Fenster an der Innenseite einer Wand: Mitte der Unterkante bei ([x], [y]),
/// Blick nach Süden ([sued]) oder Osten.
class FensterLicht {
  final double x, y;
  final bool sued;

  const FensterLicht(this.x, this.y, {required this.sued});
}

/// Farbiges Licht: Eine Lichtkarte (eine saveLayer pro Frame) sammelt das
/// Umgebungslicht und alle Lampen in ihren Farben und wird mit der Szene
/// multipliziert. Schatten sind dadurch kühl, Lampenlicht ist warm, und die
/// Farben der Räume bleiben satt statt grau. Lampen leuchten vor allem ihren
/// eigenen Raum aus, durch Türen fällt nur wenig.
class LightingRenderer {
  final ScenePalette pal;

  LightingRenderer(this.pal);

  static const _black = Color(0xFF000000);

  /// Umgebungslicht der Lichtkarte für [dunkel] (0 hell … 1 finster).
  Color umgebungslicht(LightMode mode, double dunkel) {
    final rest = (1 - dunkel).clamp(0.0, 1.0);
    final ton = mode == LightMode.night ? mix(const Color(0xFF8FA4E0), pal.wallTop, 0.16) : mix(const Color(0xFFFFD9A8), pal.light, 0.4);
    // Auf gleiche Helligkeit normiert: dunkle Paletten werden nicht finsterer.
    final k = (mode == LightMode.night ? 0.72 : 0.9) * (0.17 + 0.83 * rest) / math.max(0.05, luminance(ton));
    return Color.from(alpha: 1, red: (ton.r * k).clamp(0.0, 1.0), green: (ton.g * k).clamp(0.0, 1.0), blue: (ton.b * k).clamp(0.0, 1.0));
  }

  void render(
    Canvas c,
    Rect view, {
    required LightMode mode,
    required double darkness,
    required List<SceneLight> lights,
    required List<RoomDef> litRooms,
    required List<GlowLight> glows,
    double flash = 0,
    double dayTint = 0.1,
    List<RoomDef> raeume = const [],
    List<FensterLicht> fenster = const [],
    Color fensterFarbe = const Color(0xFF9DB8F2),
    double zeit = 0,
  }) {
    if (mode == LightMode.day) {
      if (dayTint > 0.005) {
        c.drawRect(view, Paint()..color = withAlpha(mix(pal.fog, const Color(0xFF0A1020), 0.3), dayTint));
      }
      _fensterBahnen(c, fenster, fensterFarbe, 0.2);
      _glows(c, glows, 0.35);
      return;
    }
    final grund = umgebungslicht(mode, darkness);
    c.saveLayer(view, Paint()..blendMode = BlendMode.multiply);
    c.drawRect(view, Paint()..color = mix(grund, const Color(0xFFE6EEFF), flash * 0.75));
    final p = Paint()..blendMode = BlendMode.plus;
    for (final r in litRooms) {
      _raumHell(c, r, p);
    }
    _fensterBahnen(c, fenster, fensterFarbe, mode == LightMode.night ? 0.5 : 0.2);
    for (final l in lights) {
      final raum = _raumVon(raeume, l.x, l.y);
      if (l.cone != null) {
        _kegel(c, l, p);
      }
      _schein(c, l.x, l.y, 0.7, l.radius, l.farbe, 0.92 * l.strength, raum, p);
    }
    for (final g in glows) {
      final r = g.radius * (mode == LightMode.council ? 1.9 : 1.6);
      _schein(c, g.x, g.y, g.z, r, mix(g.color, const Color(0xFFFFDFC0), 0.45), 0.84 * g.strength, _raumVon(raeume, g.x, g.y), p);
    }
    c.restore();
    _glows(c, glows, mode == LightMode.night ? 1.0 : 0.7);
  }

  RoomDef? _raumVon(List<RoomDef> raeume, double x, double y) {
    for (final r in raeume) {
      if (x >= r.x && x < r.x + r.w && y >= r.y && y < r.y + r.h) return r;
    }
    return null;
  }

  /// Lichtschein einer Lampe: ein Kreis auf dem Boden und ein Schein in Höhe
  /// der Lampe, der Wände und Figuren trifft. Im Innenraum endet er zum
  /// größten Teil an den eigenen Wänden.
  void _schein(Canvas c, double x, double y, double z, double radius, Color farbe, double k, RoomDef? raum, Paint p) {
    final innen = raum != null && !raum.outdoor;
    void malen(double a) {
      final o = Iso.toScreen(x, y);
      c.save();
      c.translate(o.dx, o.dy);
      Iso.applyGround(c);
      p.shader = Gradient.radial(
        Offset.zero,
        radius,
        [withAlpha(farbe, a), withAlpha(farbe, a * 0.72), withAlpha(farbe, a * 0.26), withAlpha(farbe, 0)],
        const [0.0, 0.34, 0.7, 1.0],
      );
      c.drawCircle(Offset.zero, radius, p);
      c.restore();
      final h = Iso.toScreen(x, y, z + 0.25), rh = radius * 30;
      p.shader = Gradient.radial(h, rh, [withAlpha(farbe, a * 0.55), withAlpha(farbe, a * 0.2), withAlpha(farbe, 0)], const [0.0, 0.5, 1.0]);
      c.drawCircle(h, rh, p);
    }

    if (!innen) {
      malen(k * 0.8);
      return;
    }
    malen(k * 0.2);
    for (final (grow, a) in const [(0.3, 0.2), (0.0, 0.6)]) {
      c.save();
      c.clipPath(_roomPath(raum, grow));
      malen(k * a);
      c.restore();
    }
  }

  void _kegel(Canvas c, SceneLight l, Paint p) {
    final o = Iso.toScreen(l.x, l.y);
    c.save();
    c.translate(o.dx, o.dy);
    Iso.applyGround(c);
    final len = l.radius * 1.75;
    // Drei Kegel ineinander: weicher Rand ohne Weichzeichner.
    for (final (halb, a) in const [(0.56, 0.2), (0.46, 0.26), (0.34, 0.32)]) {
      final path = Path()..moveTo(0, 0);
      for (var i = 0; i <= 10; i++) {
        final ang = l.cone! - halb + i * (halb * 2 / 10);
        path.lineTo(math.cos(ang) * len, math.sin(ang) * len);
      }
      path.close();
      p.shader = Gradient.radial(
        Offset.zero,
        len,
        [withAlpha(l.farbe, a * l.strength), withAlpha(l.farbe, a * 0.8 * l.strength), withAlpha(l.farbe, 0)],
        const [0.0, 0.55, 1.0],
      );
      c.drawPath(path, p);
    }
    c.restore();
  }

  /// Licht von draußen: schräge Bahnen mit dem Schatten des Fensterkreuzes.
  void _fensterBahnen(Canvas c, List<FensterLicht> fenster, Color farbe, double k) {
    if (fenster.isEmpty) return;
    final p = Paint()..blendMode = BlendMode.plus;
    for (final f in fenster) {
      Offset s(double laengs, double tief) => f.sued ? Iso.toScreen(f.x + laengs + tief * 0.42, f.y + tief) : Iso.toScreen(f.x + tief, f.y + laengs + tief * 0.42);
      p.shader = Gradient.linear(s(0, 0.2), s(0, 2.5), [withAlpha(farbe, k), withAlpha(farbe, k * 0.55), withAlpha(farbe, 0)], const [0, 0.5, 1]);
      for (final (a, b) in const [(-0.3, -0.03), (0.03, 0.3)]) {
        for (final (t0, t1) in const [(0.35, 0.95), (1.02, 1.62), (1.69, 2.4)]) {
          c.drawPath(Path()..addPolygon([s(a, t0), s(b, t0), s(b, t1), s(a, t1)], true), p);
        }
      }
      // Das Fenster selbst leuchtet leicht in den Raum.
      final m = f.sued ? Iso.toScreen(f.x, f.y, 0.98) : Iso.toScreen(f.x, f.y, 0.98);
      p.shader = Gradient.radial(m, 54, [withAlpha(farbe, k * 0.8), withAlpha(farbe, k * 0.22), withAlpha(farbe, 0)], const [0, 0.5, 1]);
      c.drawCircle(m, 54, p);
    }
  }

  Path _roomPath(RoomDef r, double grow) {
    final x0 = r.x - 1 - grow, y0 = r.y - 1 - grow;
    final x1 = r.x + r.w + grow, y1 = r.y + r.h + grow;
    final h = 1.6 + grow * 0.5;
    // Die hinteren Mauern samt Ecksteinen, davor der Boden.
    return Path()
      ..addPolygon([
        Iso.toScreen(x0, y1, 0),
        Iso.toScreen(x0, y1 + 1, h),
        Iso.toScreen(x0, y0, h),
        Iso.toScreen(x1 + 1, y0, h),
        Iso.toScreen(x1, y0, 0),
        Iso.toScreen(x1, y1, 0),
      ], true);
  }

  /// Hell erleuchteter Raum: Boden und hintere Wände, weich auslaufend.
  void _raumHell(Canvas c, RoomDef r, Paint p) {
    final farbe = mix(pal.light, const Color(0xFFFFF4E0), 0.45);
    p.shader = null;
    for (final (grow, a) in const [(0.6, 0.08), (0.3, 0.12), (0.0, 0.62)]) {
      p.color = withAlpha(farbe, a);
      c.drawPath(_roomPath(r, grow), p);
    }
    p.color = _black;
  }

  void _glows(Canvas c, List<GlowLight> glows, double k) {
    if (glows.isEmpty) return;
    final p = Paint()..blendMode = BlendMode.plus;
    for (final g in glows) {
      final o = Iso.toScreen(g.x, g.y, g.z);
      final r = g.radius * 26;
      p.shader = Gradient.radial(
        o,
        r,
        [withAlpha(g.color, 0.42 * k * g.strength), withAlpha(g.color, 0.15 * k * g.strength), withAlpha(g.color, 0.04 * k * g.strength), withAlpha(g.color, 0)],
        const [0, 0.22, 0.55, 1],
      );
      c.drawCircle(o, r, p);
    }
  }
}
