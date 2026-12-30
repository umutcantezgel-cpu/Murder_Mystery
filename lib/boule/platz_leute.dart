import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../game/scene/figure_painter.dart';
import '../game/scene/kleintiere.dart';
import '../game/szenen_erweiterung.dart' show Kleines;
import 'platz_bild.dart';
import 'regeln.dart';

/// Wer am Bouleplatz zusieht: wer gerade nicht wirft, die Nachbarn auf der Bank, und die Gans vom Teich.
class Platzgast {
  Platzgast(FigureLook this.look, {required this.x, required this.y, this.sitzt = false, this.versatz = 0}) : zielX = x, zielY = y;
  Platzgast.gans({required this.x, required this.y}) : look = null, sitzt = false, versatz = 0, zielX = x, zielY = y;

  final FigureLook? look;
  final bool sitzt;

  /// Damit nicht alle im selben Augenblick atmen.
  final double versatz;
  double x, y, zielX, zielY, tempo = 2.7;

  /// Wohin er schaut, auf dem Bildschirm: nach rechts und auf uns zu.
  double blickX = 0.8, blickY = 0.45;

  /// Und wohin, wenn er angekommen ist.
  double ruheX = 0.8, ruheY = 0.45;
  double schritt = 0, gang = 0;
  Taetigkeit tut = Taetigkeit.keine;
  double _tutNoch = 0, grad = 0, tutZeit = 0;

  static const hoehe = 1.72;

  /// Hier wartet, wer nicht dran ist, und von dort geht man zum Werfen.
  static const wartet = (-2.62, 6.7), vorn = (-3.2, -0.6);

  void geh((double, double) wohin, {bool gleich = false}) {
    zielX = wohin.$1;
    zielY = wohin.$2;
    if (gleich) {
      x = zielX;
      y = zielY;
    }
  }

  void reagiert(Taetigkeit was, [double dauer = 3.4]) {
    tut = was;
    tutZeit = 0;
    _tutNoch = dauer;
  }

  /// Einen Augenblick weiter. Wahr, wenn sich etwas bewegt hat, das man sehen muss.
  bool weiter(double dt) {
    final dx = zielX - x, dy = zielY - y, weg = math.sqrt(dx * dx + dy * dy);
    final geht = weg > 0.02;
    if (geht) {
      final s = math.min(weg, tempo * dt);
      x += dx / weg * s;
      y += dy / weg * s;
      schritt += s * (look == null ? 3.4 : 5.2);
      gang = math.min(1, gang + dt * 6);
      final l = math.sqrt(dx * dx + dy * dy * 0.3);
      if (l > 0.001) {
        blickX = dx / l;
        blickY = -dy * 0.55 / l;
      }
    } else if (gang > 0) {
      gang = math.max(0, gang - dt * 6);
      if (look != null) {
        blickX = ruheX;
        blickY = ruheY;
      }
    }
    if (tut != Taetigkeit.keine) {
      tutZeit += dt;
      _tutNoch -= dt;
      grad = (_tutNoch > 0 ? math.min(1.0, grad + dt * 4) : math.max(0.0, grad - dt * 4));
      if (_tutNoch <= 0 && grad == 0) tut = Taetigkeit.keine;
    }
    return geht || gang > 0 || tut != Taetigkeit.keine;
  }

  static final _maler = FigurePainter();

  /// Aus der Blickrichtung auf dem Bildschirm die der Karte.
  static double _karte(double sx, double sy) => math.atan2(sy - sx / 2, sy + sx / 2);

  /// Hochkant ist neben dem Platz kein Raum. Dort stehen und sitzen alle hinter seinem Ende.
  (double, double) ort(bool schmal) {
    if (!schmal || x.abs() < Platz.breite / 2 || look == null) return (x, y);
    return sitzt ? (x + bankSchmal.$1, y + bankSchmal.$2) : (-1.15 - (wartet.$2 - y) / (wartet.$2 - vorn.$2) * 2.8, 11.7);
  }

  static const bankSchmal = (-2.35, 2.35);

  void male(Canvas c, Auge a, Platzlicht l, double zeit) {
    final (x, y) = ort(a.schmal);
    if (a.tief(y, 0.9) < 1.2) return;
    final fuss = a.p(x, y), m = a.mass(y, 0.9);
    if (fuss.dx < -m || fuss.dx > a.s.width + m || a.p(x, y, 2.2).dy > a.s.height) return;
    // Von schräg oben ist man kürzer.
    final hoch = (fuss.dy - a.p(x, y, hoehe).dy) / hoehe;
    if (look == null) {
      final g = m * 0.62 / 30;
      c
        ..save()
        ..translate(fuss.dx, fuss.dy)
        ..scale(g, hoch / m * g);
      Kleintiere.male(c, Offset.zero, Kleines('gans', 'gans', 0, 0, blick: _karte(blickX, blickY), schritt: schritt, tut: gang > 0 ? 'laeuft' : ((zeit / 7).floor().isEven ? 'frisst' : 'sitzt')), zeit);
      c.restore();
      return;
    }
    const einheit = 1 / 60 * hoehe;
    c.drawOval(
      Rect.fromCenter(center: fuss.translate(m * 0.1, 0), width: m * (sitzt ? 0.7 : 0.62), height: m * 0.2),
      Paint()..shader = ui.Gradient.radial(fuss.translate(m * 0.1, 0), m * 0.31, const [Color(0x77101608), Color(0x00101608)], null, TileMode.clamp, _flach(fuss, 0.33)),
    );
    // Über die fertige Figur, nicht über ihre Farben: Aus denen leitet sie Frisur und Brille ab.
    final ton = l.abend ? const Color(0xFF6E7597) : (l.daemmert ? const Color(0xFFEBCBC4) : (l.nass ? const Color(0xFFC3CCD2) : null));
    if (ton != null) c.saveLayer(Rect.fromCenter(center: fuss.translate(0, -hoch), width: m * 1.6, height: hoch * 2.6), Paint()..colorFilter = ColorFilter.mode(ton, BlendMode.modulate));
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..scale(m * einheit, hoch * einheit);
    final f = _karte(blickX, blickY);
    _maler.standing(c, Offset.zero, look!, facing: f, walk: schritt, moveAmt: gang, shadow: false, ruhe: zeit + versatz, taetigkeit: tut, taetigkeitsGrad: grad, taetigkeitsZeit: tutZeit, sitz: sitzt ? 0.46 / einheit : null, kopf: sitzt ? f : null);
    c.restore();
    if (ton != null) c.restore();
  }

  static Float64List _flach(Offset o, double h) => (Matrix4.identity()
        ..translateByDouble(o.dx, o.dy, 0, 1)
        ..scaleByDouble(1, h, 1, 1)
        ..translateByDouble(-o.dx, -o.dy, 0, 1))
      .storage;
}
