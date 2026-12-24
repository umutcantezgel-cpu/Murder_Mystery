part of 'portrait.dart';

/// Alles, woran man eine Figur im Bild erkennt.
Object _merkmale(LookDef k) => (k.coat, k.skin, k.hair, k.hat, k.build, k.outfit, k.headColor, k.gender, k.clothing, k.feature);

/// Fertige Bilder ruhender Büsten für den Browser.
///
/// Eine Büste besteht aus Hunderten Strichen und Verläufen. Im Browser malt Flutter sie bei jedem
/// Bild der Seite neu, auch wenn sich nur der Textcursor regt. Hier entsteht jede einmal und liegt
/// dann als Bild bereit; die am längsten nicht gebrauchten gehen zuerst.
abstract final class _Standfotos {
  static final _bilder = <Object, ui.Image>{};
  static int _punkte = 0;

  /// Zusammen höchstens 12 Millionen Bildpunkte, also rund 48 MB.
  static const _platz = 12000000;

  /// Das Bild zu [maler], sonst `null`, wenn es sich nicht rastern lässt.
  static ui.Image? von(PortraitPainter maler, Size size, double dichte) {
    final b = (size.width * dichte).ceil(), h = (size.height * dichte).ceil();
    if (b < 1 || h < 1 || b * h > _platz ~/ 3) return null;
    final schluessel = (
      _merkmale(maler.look),
      (maler.background, maler.accent, maler.stimmung, maler.miene, maler.lid, maler.mund, maler.kante, maler.fein),
      (b, h),
    );
    if (_bilder.remove(schluessel) case final da?) return _bilder[schluessel] = da;
    final r = ui.PictureRecorder();
    maler.paint(Canvas(r)..scale(dichte), size);
    final p = r.endRecording();
    try {
      final bild = p.toImageSync(b, h);
      _punkte += b * h;
      while (_punkte > _platz && _bilder.isNotEmpty) {
        final alt = _bilder.remove(_bilder.keys.first)!;
        _punkte -= alt.width * alt.height;
        alt.dispose();
      }
      return _bilder[schluessel] = bild;
    } catch (_) {
      return null;
    } finally {
      p.dispose();
    }
  }
}

/// Zeichnet eine ruhende Büste aus [_Standfotos].
class _Fotomaler extends CustomPainter {
  _Fotomaler(this.maler, this.dichte);

  final PortraitPainter maler;
  final double dichte;

  @override
  void paint(Canvas canvas, Size size) {
    final bild = _Standfotos.von(maler, size, dichte);
    if (bild == null) return maler.paint(canvas, size);
    final (b, h) = (bild.width.toDouble(), bild.height.toDouble());
    canvas.drawImageRect(bild, Rect.fromLTWH(0, 0, b, h), Rect.fromLTWH(0, 0, b / dichte, h / dichte), Paint()..filterQuality = FilterQuality.medium);
  }

  @override
  bool shouldRepaint(_Fotomaler alt) => alt.dichte != dichte || maler.shouldRepaint(alt.maler);
}
