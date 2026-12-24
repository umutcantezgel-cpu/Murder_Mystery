// Misst die wirkliche Form der gezeichneten Dinge, für `lib/handgriffe/bild/umrisse.g.dart`.
import 'dart:ui' as ui;

import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/umriss.dart';

const _fein = 5;

/// Das Raster von [was] als 64 Hexziffern. Null bei Spuren, bei durchsichtigen Dingen und bei
/// allem, was sein Rechteck fast ausfüllt.
Future<String?> misstUmriss(String was) async {
  final d = fundstuecke[was]!, px = Umriss.seite * _fein;
  if (d.spur || d.eben) return null;
  final r = ui.PictureRecorder(), c = ui.Canvas(r);
  c
    ..translate(px / 2, px / 2)
    ..scale(px / d.breite, px / d.hoehe);
  maleFundstueck(c, was, 7);
  final bild = await r.endRecording().toImage(px, px);
  final daten = (await bild.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  bild.dispose();
  var voll = 0;
  final zeilen = StringBuffer();
  for (var y = 0; y < Umriss.seite; y++) {
    var zeile = 0;
    for (var x = 0; x < Umriss.seite; x++) {
      var n = 0;
      for (var i = 0; i < _fein * _fein; i++) {
        // Der weiche Schatten zählt nicht zum Ding.
        if (daten.getUint8(((y * _fein + i ~/ _fein) * px + x * _fein + i % _fein) * 4 + 3) > 190) n++;
      }
      final an = n >= _fein * _fein * 0.36;
      if (an) voll++;
      zeile = zeile << 1 | (an ? 1 : 0);
    }
    zeilen.write(zeile.toRadixString(16).padLeft(4, '0'));
  }
  final anteil = voll / (Umriss.seite * Umriss.seite);
  return anteil < 0.08 || anteil > 0.72 ? null : zeilen.toString();
}
