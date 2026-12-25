import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show PropDef;

import '../iso_math.dart';
import 'prop_painter.dart';

/// Worauf jemand sitzt, der keinen Stuhl hat: die Kiste, der Hocker, der eigene Koffer oder der Boden.
/// Es gehört zur Figur und verschwindet mit ihr.
enum Sitzgelegenheit {
  kiste('crate', null, 0.62, 0.6),
  hocker('crate', 'schemel', 0.95, 0.36),
  koffer('crate', 'ueberseekoffer', 0.8, 0.4),
  kissen('crate', 'sitzkissen', 0.9, 0.2),
  boden(null, null, 1, 0.07);

  const Sitzgelegenheit(this._art, this._gestalt, this._mass, this._z);
  final String? _art, _gestalt;
  final double _mass, _z;

  /// Höhe der Sitzfläche in Bildpunkten bei Zoom 1.
  double get hoehe => _z * _mass * Iso.unitZ;

  /// Zeichnet sie mit der Mitte ihrer Standfläche bei [o].
  void male(Canvas c, Offset o, PropPainter maler, {required bool east}) {
    if (_art == null) return;
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(_mass);
    final m = Iso.toScreen(0.5, 0.5);
    c.translate(-m.dx, -m.dy);
    maler.paint(c, PropDef(type: _art, x: 0, y: 0, gestalt: _gestalt), east: east);
    c.restore();
  }
}
