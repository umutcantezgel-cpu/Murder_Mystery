import 'dart:ui';

/// Etwas Flaches auf dem Boden, das sich nur dreht, wächst oder verblasst: ein Schatten, ein Ring, ein Schein.
///
/// Einmal gemalt, liegt es danach als Bild da. Im Browser kostet jeder Pfad so viel wie viele Bilder.
class Flachbild {
  /// [malen] füllt [feld]; [dichte] sind die Bildpunkte je Einheit des Feldes.
  Flachbild(this.feld, this.malen, {this.dichte = const Offset(160, 160)});

  final Rect feld;
  final Offset dichte;
  final void Function(Canvas c) malen;

  late final Image? _bild = () {
    final aufnahme = PictureRecorder();
    malen(
      Canvas(aufnahme)
        ..scale(dichte.dx, dichte.dy)
        ..translate(-feld.left, -feld.top),
    );
    final p = aufnahme.endRecording();
    try {
      return p.toImageSync((feld.width * dichte.dx).round(), (feld.height * dichte.dy).round());
    } catch (_) {
      return null;
    } finally {
      p.dispose();
    }
  }();

  /// Legt das Bild auf [c], wie es dort gerade steht.
  void lege(Canvas c, {double deckung = 1, FilterQuality guete = FilterQuality.medium, ColorFilter? licht}) {
    final b = _bild, farbe = Color.fromRGBO(0, 0, 0, deckung.clamp(0.0, 1.0));
    if (b == null) {
      c.saveLayer(
        feld,
        Paint()
          ..color = farbe
          ..colorFilter = licht,
      );
      malen(c);
      c.restore();
      return;
    }
    c.drawImageRect(
      b,
      Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
      feld,
      Paint()
        ..color = farbe
        ..colorFilter = licht
        ..filterQuality = guete,
    );
  }
}
