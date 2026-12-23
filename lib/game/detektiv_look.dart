import 'package:mordakte_core/mordakte_core.dart';

import 'scene/figur_rig.dart';
import 'scene/figure_painter.dart';

/// Der Detektiv als Detektivin (`w`) oder Detektiv (`m`), wie am Anfang des Abends gewählt: im
/// Spiel auf der Karte und auf den Fotoabzügen, im Druck auf den Porträts. Beide tragen dieselbe
/// Kleidung und denselben Hut. `m` und `null` sind die Figur aus dem Kanon.
///
/// Der Zeichner leitet Frisur und Brille aus dem Hash der Farben ab. Damit die Detektivin unter
/// dem Hut lange Haare zeigt und ihre Brille behält, weicht ihre Haarfarbe um wenige Stufen im
/// Blaukanal ab ([detektivinHaar]); das Auge sieht das nicht.
LookDef detektivLook(Map<String, Object?> detektiv, String? g) {
  final look = renderLook(detektiv);
  if (g != 'w') return LookDef.fromJson({...look, 'gender': ?g});
  return LookDef.fromJson({...look, 'gender': 'w', 'hair': ?detektivinHaar(look)});
}

/// Die nächstgelegene Haarfarbe, mit der die Detektivin lange Haare hat und die Brille der
/// Kanonfigur behält; ohne passende Farbe die aus dem Kanon.
String? detektivinHaar(Map<String, Object?> look) {
  final haar = look['hair'];
  if (haar is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(haar)) return haar is String ? haar : null;
  FigurAussehen gezeichnet(Map<String, Object?> l) => aussehenAus(FigureLook.fromLook(LookDef.fromJson(l.cast<String, dynamic>())));
  final brille = gezeichnet(look).brille;
  final blau = int.parse(haar.substring(5), radix: 16);
  for (var weite = 0; weite <= 24; weite++) {
    for (final b in {blau - weite, blau + weite}) {
      if (b < 0 || b > 255) continue;
      final farbe = '${haar.substring(0, 5)}${b.toRadixString(16).padLeft(2, '0')}';
      final a = gezeichnet({...look, 'gender': 'w', 'hair': farbe});
      if (a.frisur == Frisur.lang && a.brille == brille) return farbe;
    }
  }
  return haar;
}
