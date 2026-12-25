import 'package:mordakte_core/mordakte_core.dart' show Rng;

/// Was in einem Schrank im Haus Unruh steckt. Die Reihenfolge ist die im Handbuch.
enum Werk {
  schnuere(45),
  zeichen(60),
  papagei(55),
  glocke(45),
  maus(75),
  ahnen(75),
  kommode(75),
  rohrpost(45),
  mosaik(80),
  hebel(40),
  spieluhr(55),
  wetterhaus(45);

  const Werk(this.sekunden);

  /// So lange braucht ein eingespieltes Paar dafür ungefähr.
  final int sekunden;

  /// Hier muss auch etwas tun, wer das Handbuch hat. Ohne Verbindung geht das nicht.
  bool get zuZweit => this == rohrpost || this == hebel;
}

/// Wer etwas tut: die Person vor dem Schrank oder jemand mit dem Handbuch.
enum Seite { schrank, buch }

/// Was ein Handgriff bewirkt hat.
enum Antwort {
  /// Passt hier nicht und ändert nichts.
  nichts,

  /// Richtig, aber das Werk ist noch nicht offen.
  weiter,
  fertig,
  falsch,
}

enum Wappentier { eule, fuchs, hase, fisch }

/// Was außen am Schrank zu sehen ist und im Handbuch eine Rolle spielt.
class Aussen {
  const Aussen({required this.schild, required this.kerzen, required this.wappen});

  factory Aussen.zufall(Rng r) => Aussen(schild: 12 + r.nextInt(87), kerzen: r.nextInt(5), wappen: r.pick(Wappentier.values));

  /// Die Nummer auf dem Messingschild, die Zahl der brennenden Kerzen und das geschnitzte Tier obendrauf.
  final int schild, kerzen;
  final Wappentier wappen;
}

/// Ein Fach des Schranks: was darin zu sehen ist, wie weit es ist und was als Nächstes stimmt.
abstract class Fach {
  Fach(this.werk);
  final Werk werk;
  bool fertig = false;

  /// So viele Schritte sind geschafft, von [schritte].
  int get stand => fertig ? schritte : 0;
  int get schritte => 1;

  /// Kommt dieser Handgriff hier überhaupt vor?
  bool darf(Seite seite, List<int> was);

  /// Führt ihn aus. [rest] sind die Sekunden, die dabei auf der Uhr standen.
  Antwort tu(Seite seite, List<int> was, int rest);

  /// Der nächste richtige Handgriff. Für Tests und für den Tipp.
  (Seite, List<int>) loesung(int rest);

  Antwort offen() {
    fertig = true;
    return Antwort.fertig;
  }
}

/// Wonach eine Regel im Handbuch fragt.
enum Frage {
  /// Keine, genau eine, mindestens zwei Schnüre in der Farbe [Bedingung.wert].
  keine,
  genauEine,
  mehrere,
  erste,
  letzte,

  /// Der Knopf der Glocke: seine Farbe, das Wort darauf.
  farbe,
  wort,

  /// Außen am Schrank.
  ungerade,
  kerzen,
  wappen,
}

class Bedingung {
  const Bedingung(this.frage, [this.wert = 0]);
  final Frage frage;
  final int wert;

  bool gilt({required Aussen aussen, List<int> schnuere = const [], int farbe = -1, int wort = -1}) {
    int wieViele() => schnuere.where((s) => s == wert).length;
    return switch (frage) {
      Frage.keine => wieViele() == 0,
      Frage.genauEine => wieViele() == 1,
      Frage.mehrere => wieViele() > 1,
      Frage.erste => schnuere.first == wert,
      Frage.letzte => schnuere.last == wert,
      Frage.farbe => farbe == wert,
      Frage.wort => wort == wert,
      Frage.ungerade => aussen.schild.isOdd,
      Frage.kerzen => aussen.kerzen > wert,
      Frage.wappen => aussen.wappen.index == wert,
    };
  }

  /// Etwas, das außen am Schrank steht.
  factory Bedingung.aussen(Rng r) => switch (r.nextInt(3)) {
    0 => const Bedingung(Frage.ungerade),
    1 => Bedingung(Frage.kerzen, 1 + r.nextInt(2)),
    _ => Bedingung(Frage.wappen, r.nextInt(Wappentier.values.length)),
  };
}
