import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/unruh/haus.dart';

/// Bringt eine Aufgabe des Tages im Spielstand zu Ende, als hätte man sie gespielt.
void erledige(MetaStore m, String id) {
  final tag = Nachtkalender.schreibe(Nachtkalender.heute), kennung = Nachtkalender.kennung(Nachtkalender.heute);
  switch (id) {
    case 'fall':
      m.setzeTagesfall(tag, 'probe', 2);
    case 'wort':
      m.zeitung.merkeKreuzwort(tag, 3, 200);
    case 'zug':
      m.augenzeuge.merkeTag(tag, 8);
    case 'nacht':
      m.merkeNacht(kennung, 3);
    case 'tisch':
      m.passagiere.merkeTag(tag, 3);
    case 'runde':
      for (var i = 0; i < 5; i++) {
        m.kabinett.merkeTag(tag, i, 3, 20);
      }
    case 'band':
      m.merkeBand(kennung, 3);
    case 'kurz':
      m.merkeKurzkrimi(1, kennung, 3, geloest: true);
    case 'schrank':
      m.unruh.merke(Bauplan.des(tag).kennung, 3);
    case 'sender':
      m.merkePeilung(kennung, 3, null);
    default:
      throw ArgumentError('Unbekannte Aufgabe: $id');
  }
}
