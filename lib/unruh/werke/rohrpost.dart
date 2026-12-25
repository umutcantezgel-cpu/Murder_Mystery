import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Ein Schlüssel: das Zeichen am Griff und je Zacken eine Höhe von 0 bis 2.
typedef Schluessel = ({int griff, List<int> bart});

/// Am Schrank ist ein Schloss, im anderen Zimmer hängen zwölf Schlüssel. Wer das Handbuch hat, schickt einen mit der Rohrpost.
class Schluesselbrett {
  Schluesselbrett(Rng r) {
    final alle = <Schluessel>[];
    for (var g = 0; g < griffe; g++) {
      final baerte = [for (var i = 0; i < 27; i++) [i ~/ 9, i ~/ 3 % 3, i % 3]];
      r.shuffle(baerte);
      // Ganz ohne Zacken wäre es zu leicht zu beschreiben.
      alle.addAll([for (final b in baerte.where((b) => b.any((h) => h > 0)).take(anzahl ~/ griffe)) (griff: g, bart: b)]);
    }
    r.shuffle(alle);
    haken = alle;
  }

  /// Kreis, Herz, Kleeblatt, Krone.
  static const anzahl = 12, griffe = 4;
  late final List<Schluessel> haken;
}

class Rohrpostfach extends Fach {
  Rohrpostfach(Schluesselbrett brett, Rng r) : super(Werk.rohrpost) {
    passender = r.nextInt(Schluesselbrett.anzahl);
    schloss = brett.haken[passender];
  }

  late final int passender;
  late final Schluessel schloss;

  /// Was zuletzt mit der Rohrpost kam und nicht passte.
  int? klemmt;

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.buch && was.length == 1 && was.first >= 0 && was.first < Schluesselbrett.anzahl;
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if (was.first == passender) return offen();
    klemmt = was.first;
    return Antwort.falsch;
  }

  @override
  (Seite, List<int>) loesung(int rest) => (Seite.buch, [passender]);
}
