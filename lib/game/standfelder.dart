import 'dart:ui';

import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;

/// Stellen im Browser, an denen jemand steht, ohne sich von der Stelle zu rühren.
///
/// Um eine bewegte Figur entsteht die Welt in jedem Bild neu: Boden, Schatten, Ringe, Möbel dahinter und davor. Steht dort
/// jemand nur da, sieht das von Bild zu Bild fast gleich aus. Solche Felder werden im Ganzen aufgehoben und der Reihe nach
/// erneuert. Atmen, Blinzeln und das Pulsen der Ringe laufen dadurch auf einem langsamen Rechner etwas gröber.
class Standfelder {
  final Map<Rect, _Feld> _da = {};
  final Set<Rect> _dran = {};
  int _bild = 0;

  /// So viele Felder wurden bisher gemalt (Tests).
  @visibleForTesting
  int gemalt = 0;

  /// Ein neues Bild beginnt. [zeichnet] ist die Zeit in Millisekunden, die der Browser zuletzt für eines brauchte. Solange
  /// der Detektiv [geht], bleibt auf einem langsamen Rechner fast alles für seine Schritte. Wer sich dann dreht, bekommt sein
  /// Feld nur, wenn gerade [felder] dran sind, sonst entstünde im selben Bild auch noch jemand außerhalb.
  void beginne(double zeichnet, {bool geht = false, bool felder = true}) {
    _bild++;
    _da.removeWhere((_, f) {
      final weg = f.gezeigt < _bild - 1;
      if (weg) f.loesche();
      return weg;
    });
    final eilig = _da.values.any((f) => f.eilt);
    _dran
      ..clear()
      ..addAll((_da.keys.toList()..sort((a, b) {
              final x = _da[a]!, y = _da[b]!;
              return x.eilt != y.eilt ? (x.eilt ? -1 : 1) : x.gemalt.compareTo(y.gemalt);
            }))
          .take(zeichnet <= 25 ? 2 : (eilig ? (felder ? 1 : 0) : (geht ? (_bild % 10 == 0 ? 1 : 0) : (zeichnet > 60 ? _bild % 2 : 1)))));
    for (final f in _da.values) {
      f.eilt = false;
    }
  }

  /// Zeigt [feld] aus dem aufgehobenen Bild. [stand] nennt alles, was man sofort sehen muss, [dichte] die Bildpunkte je
  /// Welt-Bildpunkt. Mit [licht] liegt gleich das feste Licht der Nacht darauf. `false` heißt, dass keines entstehen konnte
  /// und der Aufrufer selbst malt.
  bool zeige(Canvas c, Rect feld, List<Object?> stand, double dichte, void Function(Canvas c) malen, {({int stand, void Function(Canvas c) lege})? licht}) {
    final f = (_da[feld] ??= _Feld())..gezeigt = _bild;
    // Im selben Raster wie die Stücke des Ortes: So sieht man die Naht nicht.
    final ecke = Offset((feld.left * dichte).floorToDouble(), (feld.top * dichte).floorToDouble()) / dichte;
    Image? bild(void Function(Canvas c) malen) {
      final aufnahme = PictureRecorder();
      malen(
        Canvas(aufnahme)
          ..scale(dichte)
          ..translate(-ecke.dx, -ecke.dy),
      );
      final p = aufnahme.endRecording();
      try {
        return p.toImageSync(((feld.right - ecke.dx) * dichte).ceil(), ((feld.bottom - ecke.dy) * dichte).ceil());
      } catch (_) {
        return null; // Dann malt es eben der Aufrufer.
      } finally {
        p.dispose();
      }
    }

    void lege(Canvas c, Image b) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromLTWH(ecke.dx, ecke.dy, b.width / dichte, b.height / dichte), _deckend);

    if (f.bild == null || _dran.contains(feld) || !listEquals(f.stand, stand)) {
      f.loesche();
      f.bild = bild(malen);
      gemalt++;
      f
        ..stand = stand
        ..gemalt = _bild;
    }
    final b = f.bild;
    if (b == null) return false;
    if (licht == null) {
      lege(c, b);
      return true;
    }
    if (f.hell == null || f.hellFuer != licht.stand) {
      f.hell?.dispose();
      f.hellFuer = licht.stand;
      f.hell = bild((c) {
        lege(c, b);
        licht.lege(c);
      });
    }
    if (f.hell case final hell?) lege(c, hell);
    return f.hell != null;
  }

  /// In diesem Feld dreht sich jemand um: Es kommt vor den anderen an die Reihe.
  void eilt(Rect feld) => _da[feld]?.eilt = true;

  static final _deckend = Paint()
    ..blendMode = BlendMode.src
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;

  /// Vergisst alle, etwa an einem anderen Ort.
  void vergiss() {
    for (final f in _da.values) {
      f.loesche();
    }
    _da.clear();
    _dran.clear();
  }
}

class _Feld {
  Image? bild;

  /// Dasselbe im Licht der Nacht und für welches.
  Image? hell;
  int hellFuer = 0;

  /// In welchem Bild zuletzt gemalt und gezeigt.
  int gemalt = -1, gezeigt = 0;
  bool eilt = false;
  List<Object?> stand = const [];

  void loesche() {
    bild?.dispose();
    hell?.dispose();
    bild = hell = null;
  }
}
