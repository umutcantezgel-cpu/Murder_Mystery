import 'dart:ui';

import 'lighting.dart';

/// Ziehender Nebel als kleines Bild, für den Browser.
///
/// Die Schwaden decken fast den ganzen Schirm, und das Zuschneiden auf die Fläche im Freien kostet noch einmal so viel.
/// Nebel hat aber keine Kanten und zieht langsam: Ein Bild in einem Viertel der Größe gilt eine Siebtelsekunde lang.
class Ziehnebel {
  static const _res = 0.25, _raster = 32.0, _gilt = 0.15;

  Image? _bild;
  Rect _feld = Rect.zero;
  double _zeit = 0;
  Object? _ort;
  final List<Rect> _stuecke = [];

  /// So oft entstand das Bild neu (Tests).
  int gemalt = 0;

  /// Legt den Nebel über [sicht]. [malen] malt ihn über ein ganzes Feld; mit [frei] liegt er nur in den Stücken, in denen
  /// es wenigstens einen freien Punkt gibt.
  void zeichne(Canvas c, Object ort, Rect sicht, double t, void Function(Canvas c, Rect feld) malen, {bool Function(double x, double y)? frei}) {
    if (!identical(_ort, ort) || (t - _zeit).abs() > _gilt || !_feld.contains(sicht.topLeft) || !_feld.contains(sicht.bottomRight)) {
      _ort = ort;
      _zeit = t;
      // Am Raster ausgerichtet, sonst flimmern die Kanten beim Gehen.
      double auf(double v, int um) => ((v / _raster).floor() + um) * _raster;
      final feld = _feld = Rect.fromLTRB(auf(sicht.left, -1), auf(sicht.top, -1), auf(sicht.right, 2), auf(sicht.bottom, 2));
      _bild?.dispose();
      _bild = LightingRenderer.rastern(feld, _res, (c) => malen(c, feld));
      gemalt++;
      _stuecke.clear();
      frei == null ? _stuecke.add(feld) : _teileAuf(feld, frei);
    }
    final bild = _bild;
    if (bild == null) return;
    final p = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.low;
    for (final r in _stuecke) {
      final von = r.shift(-_feld.topLeft);
      if (r.overlaps(sicht)) c.drawImageRect(bild, Rect.fromLTRB(von.left * _res, von.top * _res, von.right * _res, von.bottom * _res), r, p);
    }
  }

  void _teileAuf(Rect feld, bool Function(double x, double y) frei) {
    const zelle = _raster * 2, proben = 5;
    for (var y = feld.top; y < feld.bottom; y += zelle) {
      double? von;
      for (var x = feld.left; ; x += zelle) {
        var da = false;
        for (var i = 0; x < feld.right && !da && i < proben * proben; i++) {
          da = frei(x + (i % proben + 0.5) * zelle / proben, y + (i ~/ proben + 0.5) * zelle / proben);
        }
        if (da) {
          von ??= x;
        } else if (von != null) {
          _stuecke.add(Rect.fromLTRB(von, y, x, y + zelle).intersect(feld));
          von = null;
        }
        if (x >= feld.right) break;
      }
    }
  }

  void dispose() {
    _bild?.dispose();
    _bild = null;
    _ort = null;
  }
}
