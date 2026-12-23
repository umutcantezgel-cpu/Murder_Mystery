import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../../ui/pfade.dart';
import '../iso_math.dart';
import 'palette.dart';
import 'schatten.dart';
import 'static_scene.dart';
import 'wall_painter.dart' show kWallTall;

/// Morgen draußen: Die Sonne steht tief links im Bild. Sie wirft lange, kühle
/// Schatten, hellt die nachtdunklen Farben der Karte auf und zeichnet Bahnen
/// in den Dunst.
class Morgensonne {
  Morgensonne(this.scene) : _schatten = _bauen(scene), _innen = _innenFlaeche(scene.map);

  final StaticScene scene;

  /// Zwischen hellen Hauswänden reicht weniger Licht, und bei Nebel, Regen und
  /// Schnee kommt die Sonne in der Stadt gar nicht durch.
  late final bool _stadt = scene.map.bauten.isNotEmpty;
  late final bool _truebe = _stadt && const {'fog', 'rain', 'snow'}.contains(scene.scenario.theme.weather);

  /// Schattenfläche in Bodenkoordinaten (Kacheln), alles in einem Stück.
  final Path _schatten;
  final Path _innen;

  /// Himmel jenseits der Karte: Morgendunst statt der dunklen Aktenfarbe.
  static const dunstMitte = Color(0xFF93A09B), dunstRand = Color(0xFF55636C);

  static Path _bauen(StaticScene scene) {
    final weg = Path();
    void kasten(Rect f, double hoehe) => weg.addPolygon(schattenHuelle(f, _versatz(hoehe)), true);
    void rund(Offset m, double r, double z, {double laengs = 1.25}) {
      weg.addPath(
        Path()..addOval(Rect.fromCenter(center: Offset.zero, width: r * 2 * laengs, height: r * 2)),
        m + _versatz(z),
        matrix4: _drehung,
      );
    }

    void baum(double x, double y, double g) {
      kasten(Rect.fromCenter(center: Offset(x, y), width: 0.12 * g, height: 0.12 * g), 1.1 * g);
      rund(Offset(x, y), 0.46 * g, 1.15 * g);
      rund(Offset(x, y), 0.36 * g, 1.75 * g);
    }

    for (final d in scene.drawables) {
      final x = d.x.toDouble(), y = d.y.toDouble();
      final p = d.prop;
      if (d.kind == StaticKind.wall) {
        // Abgesenkte Wände werfen, was man von ihnen sieht.
        kasten(Rect.fromLTWH(x, y, 1, 1), d.lowPicture != null || d.height < 1 ? 0.55 : d.height);
      } else if (p != null && (scene.map.roomAt(d.x, d.y)?.outdoor ?? false)) {
        switch (p.type) {
          case 'tree':
            baum(x + 0.5, y + 0.5, 1);
          case 'bush':
            rund(Offset(x + 0.5, y + 0.5), 0.36, 0.3);
          case 'party_laterne':
            kasten(Rect.fromLTWH(x + 0.46, y + 0.46, 0.08, 0.08), 1.9);
            rund(Offset(x + 0.5, y + 0.5), 0.1, 1.8);
          case 'car':
            kasten(Rect.fromLTRB(x - 0.24, y + 0.08, x + 1.24, y + 0.92), 0.8);
          case _ when p.spec.blocks:
            kasten(Rect.fromLTRB(x + 0.06, y + 0.12, x + 0.94, y + 0.88), math.min(d.height, 1.6));
        }
      }
    }
    // Die Bäume der Kulisse sind mit dem Gelände gemalt: Nur wer auf freie
    // Wiese wirft, wirft überhaupt, sonst läge der Schatten auf dem Nachbarn.
    final baeume = scene.kulisse?.baeume ?? const <({double x, double y, double groesse})>[];
    for (final b in baeume) {
      final m = Offset(b.x, b.y), v = _versatz(1.5 * b.groesse);
      final trifft = baeume.any((a) => a != b && [1.0, 0.5].any((k) => (Offset(a.x, a.y) - m - v * k - const Offset(0.5, 0.5)).distance < 1.3));
      if (!trifft) baum(b.x, b.y, b.groesse);
    }
    return weg;
  }

  static Offset _versatz(double hoehe) {
    final w = sonnenWurf(hoehe);
    return Offset(w.dx, w.dy) * w.laenge;
  }

  /// Drehung in die Richtung des Lichts (Laub wirft längliche Schatten).
  static Float64List get _drehung {
    final w = sonnenWurf(1), n = math.sqrt(w.dx * w.dx + w.dy * w.dy), c = w.dx / n, s = w.dy / n;
    return Float64List.fromList([c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  }

  /// Alles außer den Innenräumen, in Bodenkoordinaten.
  static Path _innenFlaeche(MapDef m) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(-60, -60, m.width + 120, m.height + 120));
    for (final r in m.rooms) {
      if (!r.outdoor) p.addRect(Rect.fromLTWH(r.x.toDouble(), r.y.toDouble(), r.w.toDouble(), r.h.toDouble()));
    }
    return p;
  }

  /// Schatten auf dem Boden, unter allen Dingen (Welt-Bildkoordinaten).
  void boden(Canvas c) {
    c.save();
    Iso.applyGround(c);
    c.clipPath(_innen);
    c.drawPath(
      _schatten,
      Paint()
        ..blendMode = BlendMode.multiply
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.05)
        ..color = _truebe ? const Color(0xFFBAC0CE) : const Color(0xFF6C7596),
    );
    c.restore();
  }

  /// Alles außer den Innenräumen samt ihren hinteren Wänden, in Welt-
  /// Bildkoordinaten: Drinnen kommt die Sonne nicht an.
  late final Path _frei = () {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(scene.worldBounds.inflate(4000));
    // Abgesenkte Wände verdecken nichts: Dahinter liegt wieder Sonne.
    final flach = {for (final d in scene.drawables) if (d.kind == StaticKind.wall && (d.lowPicture != null || d.height < 1)) Pt(d.x, d.y)};
    final innen = Path();
    for (final r in scene.map.rooms) {
      if (r.outdoor) continue;
      final x0 = r.x.toDouble(), y0 = r.y.toDouble(), x1 = x0 + r.w, y1 = y0 + r.h;
      final nord = flach.contains(Pt(r.x, r.y - 1)) ? 0.55 : kWallTall, west = flach.contains(Pt(r.x - 1, r.y)) ? 0.55 : kWallTall;
      innen.addPolygon([
        Iso.toScreen(x0, y1),
        Iso.toScreen(x0, y1, west),
        Iso.toScreen(x0, y0, west),
        Iso.toScreen(x0, y0, nord),
        Iso.toScreen(x1, y0, nord),
        Iso.toScreen(x1, y0),
        Iso.toScreen(x1, y1),
      ], true);
    }
    return verschneide(PathOperation.difference, p, innen);
  }();

  /// Belichtung im Freien: hebt die dunklen Farben der Karte an, die Lichter
  /// wärmer.
  void belichten(Canvas c, Rect view) {
    c.save();
    c.clipPath(_frei);
    c.drawRect(
      view,
      Paint()
        ..blendMode = BlendMode.colorDodge
        ..color = _truebe
            ? const Color(0xFF2E3033)
            : _stadt
            ? const Color(0xFF453C2B)
            : const Color(0xFF685D47),
    );
    c.restore();
  }

  /// Schräge Lichtbahnen im Dunst; sie atmen langsam mit der Zeit [t].
  void bahnen(Canvas c, Rect view, double t) {
    if (_truebe) return;
    const abstand = 300.0, neigung = 0.62;
    final p = Paint()..blendMode = BlendMode.plus;
    // Jede Bahn läuft von links oben nach rechts unten und liegt fest in der Welt.
    double ort(Offset o) => o.dy - o.dx * neigung;
    final ecken = [view.topLeft, view.topRight, view.bottomLeft, view.bottomRight].map(ort);
    final von = (ecken.reduce(math.min) / abstand).floor() - 1, bis = (ecken.reduce(math.max) / abstand).ceil() + 1;
    for (var i = von; i <= bis; i++) {
      final h = ((i * 7919) & 0xff) / 255;
      final breit = 46 + h * 70, y0 = i * abstand + h * 120;
      final k = (0.11 + 0.06 * h) * (0.75 + 0.25 * math.sin(t * 0.23 + i * 1.7));
      final a = Offset(view.left, view.left * neigung + y0), b = Offset(view.right, view.right * neigung + y0);
      const sonne = Color(0xFFFFDFA0);
      p.shader = Gradient.linear(
        a,
        a + Offset(-neigung, 1) / math.sqrt(1 + neigung * neigung) * breit,
        [withAlpha(sonne, 0), withAlpha(sonne, k), withAlpha(sonne, k * 0.8), withAlpha(sonne, 0)],
        const [0, 0.3, 0.62, 1],
      );
      final q = breit * math.sqrt(1 + neigung * neigung);
      c.drawPath(Path()..addPolygon([a, b, b.translate(0, q), a.translate(0, q)], true), p);
    }
  }
}
