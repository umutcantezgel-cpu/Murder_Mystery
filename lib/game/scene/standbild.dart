import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'static_scene.dart';

/// Standbild der Szene: Umgebung, Böden, Wände, Türen und Möbel, einmal in
/// quadratische Bildstücke gemalt.
///
/// Je Bild wird nur dort neu gezeichnet, wo sich etwas bewegt: Ein Raster aus
/// kleinen Zellen merkt sich die bewegten Stellen ([bewegt]), der Rest kommt
/// aus den Stücken ([zeichne]). Innerhalb von [lebendig] zeichnet das Spiel
/// die ganze Szene wie gewohnt, nach Tiefe sortiert. Das Ergebnis ist deshalb
/// dasselbe, als würde jedes Bild vollständig gezeichnet.
class Standbild {
  Standbild(this.scene, double aufloesung) : _pixel = math.max(64, (kante * aufloesung).round());

  /// Seite eines Bildstücks und einer Rasterzelle in Welt-Bildpunkten.
  static const kante = 256.0, zelle = 32.0;

  /// Ab diesem Anteil bewegter Zellen lohnt das Standbild nicht mehr.
  static const _grenze = 0.8;

  final StaticScene scene;
  final int _pixel;
  final Map<(int, int), _Stueck> _stuecke = {};
  final List<_Stueck> _sichtbar = [];

  Uint8List _raster = Uint8List(0);
  int _x0 = 0, _y0 = 0, _w = 0, _h = 0, _belegt = 0;
  int _bild = 0;

  /// Neu gemalte Stücke seit dem Bau (Tests, Messung).
  int gemalt = 0;

  /// Beginnt ein Bild: [sicht] ist der sichtbare Ausschnitt der Welt.
  void beginne(Rect sicht) {
    _bild++;
    _x0 = (sicht.left / zelle).floor();
    _y0 = (sicht.top / zelle).floor();
    _w = (sicht.right / zelle).ceil() - _x0;
    _h = (sicht.bottom / zelle).ceil() - _y0;
    if (_raster.length < _w * _h) {
      _raster = Uint8List(_w * _h);
    } else {
      _raster.fillRange(0, _w * _h, 0);
    }
    _belegt = 0;
    _sichtbar.clear();
  }

  /// Meldet eine Stelle, an der sich in diesem Bild etwas bewegt.
  void bewegt(Rect r) => _zellen(r, (i) {
    if (_raster[i] == 0) {
      _raster[i] = 1;
      _belegt++;
    }
    return false;
  });

  /// Liegt [r] an einer bewegten Stelle?
  bool beruehrt(Rect r) => _zellen(r, (i) => _raster[i] != 0);

  bool _zellen(Rect r, bool Function(int) f) {
    final a = math.max(0, (r.left / zelle).floor() - _x0), b = math.min(_w, (r.right / zelle).ceil() - _x0);
    final o = math.max(0, (r.top / zelle).floor() - _y0), u = math.min(_h, (r.bottom / zelle).ceil() - _y0);
    for (var y = o; y < u; y++) {
      for (var x = a; x < b; x++) {
        if (f(y * _w + x)) return true;
      }
    }
    return false;
  }

  /// Gleicht die sichtbaren Stücke mit der Szene ab und malt höchstens
  /// [hoechstens] davon neu.
  ///
  /// [stand] nennt den Zustand eines Objekts (abgesenkt, Tür offen) oder `null`,
  /// solange er sich ändert. Was vom Stück abweicht, gilt als bewegt.
  void abgleichen({
    required int? Function(StaticDrawable d) stand,
    required void Function(Canvas c, Rect feld, List<StaticDrawable> dinge) malen,
    int hoechstens = 2,
  }) {
    var frei = hoechstens;
    final sx0 = (_x0 * zelle / kante).floor(), sx1 = ((_x0 + _w) * zelle / kante).ceil();
    final sy0 = (_y0 * zelle / kante).floor(), sy1 = ((_y0 + _h) * zelle / kante).ceil();
    for (var y = sy0; y < sy1; y++) {
      for (var x = sx0; x < sx1; x++) {
        final s = _stuecke.putIfAbsent((x, y), () {
          final feld = Rect.fromLTWH(x * kante, y * kante, kante, kante);
          final dinge = [
            for (final d in scene.drawables)
              if (d.bounds.overlaps(feld)) d,
          ]..sort((a, b) => a.depth.compareTo(b.depth));
          return _Stueck(feld, dinge);
        });
        s.zuletzt = _bild;
        var neu = s.bild == null, ruhig = true;
        for (var i = 0; i < s.dinge.length; i++) {
          final ist = stand(s.dinge[i]);
          if (ist == null) {
            ruhig = false;
          } else if (ist != s.gemalt[i]) {
            neu = true;
          }
        }
        if (neu && ruhig && frei > 0) {
          frei--;
          _malen(s, stand, malen);
        }
        if (s.bild == null) {
          bewegt(s.feld);
          continue;
        }
        _sichtbar.add(s);
        for (var i = 0; i < s.dinge.length; i++) {
          final d = s.dinge[i];
          if (d.alpha < 0.99 || stand(d) != s.gemalt[i]) bewegt(d.bounds.intersect(s.feld));
        }
      }
    }
    _aufraeumen();
  }

  void _malen(_Stueck s, int? Function(StaticDrawable) stand, void Function(Canvas, Rect, List<StaticDrawable>) malen) {
    final rec = PictureRecorder();
    final c = Canvas(rec)
      ..scale(_pixel / kante)
      ..translate(-s.feld.left, -s.feld.top);
    malen(c, s.feld, s.dinge);
    final pic = rec.endRecording();
    try {
      final alt = s.bild;
      s.bild = pic.toImageSync(_pixel, _pixel);
      alt?.dispose();
      for (var i = 0; i < s.dinge.length; i++) {
        s.gemalt[i] = stand(s.dinge[i]) ?? -1;
      }
      gemalt++;
    } catch (_) {
      // Ohne Bildstück bleibt die Stelle bewegt und wird direkt gezeichnet.
    } finally {
      pic.dispose();
    }
  }

  /// Behält neben den sichtbaren nur wenige Stücke im Speicher.
  void _aufraeumen() {
    var ueber = _stuecke.values.where((s) => s.bild != null).length - _sichtbar.length - 6;
    if (ueber <= 0) return;
    final alte = _stuecke.values.where((s) => s.bild != null && s.zuletzt != _bild).toList()
      ..sort((a, b) => a.zuletzt.compareTo(b.zuletzt));
    for (final s in alte) {
      if (ueber-- <= 0) break;
      s.bild!.dispose();
      s.bild = null;
    }
  }

  /// Bewegt sich fast überall etwas, zeichnet das Spiel besser alles direkt.
  bool get lohnt => _sichtbar.isNotEmpty && _belegt < _w * _h * _grenze;

  /// Fläche der bewegten Zellen in Weltkoordinaten.
  Path get lebendig => _flaeche(1);

  Path _flaeche(int wert) {
    final p = Path();
    for (var y = 0; y < _h; y++) {
      var x = 0;
      while (x < _w) {
        if (_raster[y * _w + x] != wert) {
          x++;
          continue;
        }
        final a = x;
        while (x < _w && _raster[y * _w + x] == wert) {
          x++;
        }
        p.addRect(Rect.fromLTRB((_x0 + a) * zelle, (_y0 + y) * zelle, (_x0 + x) * zelle, (_y0 + y + 1) * zelle));
      }
    }
    return p;
  }

  static final _paint = Paint()
    ..filterQuality = FilterQuality.medium
    ..isAntiAlias = false;

  /// Zeichnet die ruhigen Stellen aus den Bildstücken.
  void zeichne(Canvas c) {
    c.save();
    if (_belegt > 0) c.clipPath(_flaeche(0), doAntiAlias: false);
    final q = Rect.fromLTWH(0, 0, _pixel.toDouble(), _pixel.toDouble());
    for (final s in _sichtbar) {
      c.drawImageRect(s.bild!, q, s.feld, _paint);
    }
    c.restore();
  }

  void dispose() {
    for (final s in _stuecke.values) {
      s.bild?.dispose();
    }
    _stuecke.clear();
    _sichtbar.clear();
  }
}

class _Stueck {
  _Stueck(this.feld, this.dinge) : gemalt = List.filled(dinge.length, -1);

  final Rect feld;
  final List<StaticDrawable> dinge;

  /// Zustand jedes Objekts beim Malen.
  final List<int> gemalt;
  Image? bild;
  int zuletzt = 0;
}
