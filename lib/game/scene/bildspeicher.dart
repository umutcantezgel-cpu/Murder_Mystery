import 'bildspeicher_stub.dart' if (dart.library.js_interop) 'bildspeicher_web.dart';

/// Der Grafikspeicher im Browser.
///
/// Was einmal gezeichnet ist, hebt der Browser auf, bis eine Grenze erreicht ist, auch die Bilder von Orten, die man längst
/// verlassen hat. Auf einem Rechner mit wenig Speicher wird dadurch alles zäh, nicht nur das Spiel.
abstract final class Bildspeicher {
  /// Bevor ein neuer Ort entsteht: Weg mit dem, was am längsten niemand gesehen hat, bis nur noch der Teil [behalte] der
  /// Grenze belegt ist. `false`, wenn dabei auch Bilder eines Ortes verschwunden sein können, der noch bereitliegt.
  static bool raeume({required double behalte}) => raeumeBilder(behalte) * behalte >= 512;
}
