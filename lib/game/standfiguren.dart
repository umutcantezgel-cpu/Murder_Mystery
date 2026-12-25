import 'dart:ui';

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Leute, die nur dastehen, im Browser.
///
/// Eine Figur besteht aus über hundert Pfaden. Der Browser zerlegt jeden davon in jedem Bild neu, bei sechs Leuten im
/// Raum ist das der größte Teil der Arbeit. Wer atmet, sich umsieht oder in ein Heft schreibt, wird deshalb der Reihe
/// nach neu gemalt, ein oder zwei Leute je Bild; dazwischen steht das letzte Bild von ihm da. Wer geht oder spricht, hat
/// hier nichts verloren.
class Standfiguren {
  final Map<String, _Standfigur> _da = {};
  final Set<String> _dran = {};
  int _bild = 0;
  double _mass = 1;
  Offset _rast = Offset.zero;

  /// So viele Figuren wurden bisher gemalt (Tests).
  @visibleForTesting
  int gemalt = 0;

  /// Ein neues Bild beginnt. [c] zeigt schon den Ausschnitt der Welt, [zeichnet] ist die Zeit in Millisekunden, die der
  /// Browser zuletzt für ein Bild brauchte.
  void beginne(Canvas c, double zeichnet) {
    _bild++;
    final m = c.getTransform();
    _mass = m[0].abs().clamp(0.5, 6.0);
    _rast = Offset(m[12], m[13]);
    _da.removeWhere((_, f) {
      final weg = _bild - f.gezeigt > 240;
      if (weg) f.bild?.dispose();
      return weg;
    });
    final frei = zeichnet > 60 ? _bild % 2 : (zeichnet > 25 ? 1 : 2);
    _dran
      ..clear()
      ..addAll(([for (final e in _da.entries) if (!e.value.starr && _bild - e.value.gezeigt < 4) e]..sort((a, b) => a.value.gemalt.compareTo(b.value.gemalt))).take(frei).map((e) => e.key));
  }

  /// Zeigt [id] mit den Füßen bei [o]. [malen] malt die Figur in das Feld [feld] der Welt.
  ///
  /// [starr] heißt, dass sich an ihr sonst nichts regt. [stand] nennt, was man sofort sehen muss (womit jemand beschäftigt ist, was er trägt), [blick] die Richtung: Dreht sich
  /// jemand um, geht das nicht in Schritten.
  void zeige(Canvas c, String id, Offset o, Rect feld, {bool starr = false, required Object stand, required double blick, required void Function(Canvas c) malen}) {
    final f = _da.putIfAbsent(id, _Standfigur.new)
      ..gezeigt = _bild
      ..starr = starr;
    final alt = f.bild;
    if (alt == null || (f.gemalt != _bild && (_dran.contains(id) || f.stand != stand || (f.blick - blick).abs() > (starr ? 0.001 : 0.09)))) {
      // Auf ganzen Bildpunkten begonnen, liegt das Bild genau so da, wie es gemalt wurde.
      final ecke = Offset(((feld.left * _mass + _rast.dx).floorToDouble() - _rast.dx) / _mass, ((feld.top * _mass + _rast.dy).floorToDouble() - _rast.dy) / _mass);
      final w = ((feld.right - ecke.dx) * _mass).ceil(), h = ((feld.bottom - ecke.dy) * _mass).ceil();
      final aufnahme = PictureRecorder();
      malen(
        Canvas(aufnahme)
          ..scale(_mass)
          ..translate(-ecke.dx, -ecke.dy),
      );
      final p = aufnahme.endRecording();
      Image? neu;
      try {
        neu = p.toImageSync(w, h);
      } catch (_) {
        // Ohne Bild wird sie eben direkt gemalt.
      } finally {
        p.dispose();
      }
      alt?.dispose();
      gemalt++;
      f
        ..bild = neu
        ..gemalt = _bild
        ..stand = stand
        ..blick = blick
        ..versatz = ecke - o
        ..mass = _mass;
      if (neu == null) return malen(c);
    }
    final b = f.bild!;
    final ecke = o + f.versatz;
    c.drawImageRect(
      b,
      Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
      Rect.fromLTWH(ecke.dx, ecke.dy, b.width / f.mass, b.height / f.mass),
      _farbe,
    );
  }

  static final _farbe = Paint()
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;

  /// Vergisst alle, etwa an einem anderen Ort.
  void vergiss() {
    for (final f in _da.values) {
      f.bild?.dispose();
    }
    _da.clear();
    _dran.clear();
  }
}

class _Standfigur {
  Image? bild;
  bool starr = false;

  /// In welchem Bild zuletzt gemalt und gezeigt.
  int gemalt = -1, gezeigt = 0;
  Object? stand;
  double blick = 0, mass = 1;
  Offset versatz = Offset.zero;
}
