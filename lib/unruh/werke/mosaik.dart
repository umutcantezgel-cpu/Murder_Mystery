import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Neun Kacheln, jede lässt sich drehen. Das fertige Bild steht nur im Handbuch, und jemand muss es beschreiben.
typedef Muster = ({List<int> arten, List<int> drehung});

class Musterbuch {
  Musterbuch(Rng r) {
    bilder = [
      for (var i = 0; i < anzahl; i++) (arten: [for (var k = 0; k < kacheln; k++) r.nextInt(arten)], drehung: [for (var k = 0; k < kacheln; k++) r.nextInt(4)]),
    ];
    final n = [for (var i = 0; i < namen; i++) i];
    r.shuffle(n);
    name = n.take(anzahl).toList();
  }

  /// Eine Ecke gefüllt (Dreieck), Viertelkreis, schmaler Bogen.
  static const anzahl = 6, kacheln = 9, arten = 3, namen = 12;
  late final List<Muster> bilder;

  /// Wie jedes Muster heißt, als Nummer im Vorrat.
  late final List<int> name;
}

class Mosaikfach extends Fach {
  Mosaikfach(Musterbuch buch, Rng r) : super(Werk.mosaik) {
    final i = r.nextInt(Musterbuch.anzahl);
    name = buch.name[i];
    muster = buch.bilder[i];
    do {
      anfang = [for (var k = 0; k < Musterbuch.kacheln; k++) r.nextInt(4)];
    } while (Iterable<int>.generate(Musterbuch.kacheln).where((k) => anfang[k] == muster.drehung[k]).length > 3);
  }

  late final int name;
  late final Muster muster;
  late List<int> anfang;

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == Musterbuch.kacheln && was.every((d) => d >= 0 && d < 4);
  @override
  Antwort tu(Seite seite, List<int> was, int rest) => Iterable<int>.generate(was.length).every((k) => was[k] == muster.drehung[k]) ? offen() : Antwort.falsch;
  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [...muster.drehung]);
}
