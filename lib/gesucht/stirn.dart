import '../geraet/schwerkraft.dart';

/// Was die Person mit dem Handy an der Stirn sagt, ohne etwas zu sagen.
enum Wink { richtig, weiter }

/// Erkennt am Lagesensor, wie das Handy vor der Stirn steht und wann genickt wird. Das Glas zeigt dabei zu den anderen:
/// Beim Nicken sieht es zum Boden, mit dem Kopf im Nacken zur Decke. Danach muss es erst wieder aufrecht stehen.
class Stirnlage {
  /// Ab hier gilt es als gekippt (rund siebenunddreißig Grad) und bis hierher als aufrecht (rund zwanzig).
  static const gekippt = 0.6, aufrechtBis = 0.35;

  /// Anteil je Messung (fünfzig in der Sekunde): ein Wackler ist noch kein Nicken.
  static const _glatt = 0.35;

  double? _z;
  bool _bereit = false;

  /// So viele Vierteldrehungen im Uhrzeigersinn, bis die Schrift für die anderen gerade steht.
  int drehung = 0;

  bool get aufrecht => (_z ?? 1).abs() < aufrechtBis;

  Wink? messung(Oben oben) {
    final z = _z = _z == null ? oben.z : _z! + (oben.z - _z!) * _glatt;
    if (z.abs() < aufrechtBis) {
      _bereit = true;
      if (oben.x.abs() > 0.8) {
        drehung = oben.x > 0 ? 1 : 3;
      } else if (oben.y.abs() > 0.8) {
        drehung = oben.y > 0 ? 0 : 2;
      }
      return null;
    }
    if (!_bereit || z.abs() < gekippt) return null;
    _bereit = false;
    return z < 0 ? Wink.richtig : Wink.weiter;
  }
}
