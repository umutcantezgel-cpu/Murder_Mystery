import 'handgriff.dart';

/// Eine Antwort zur Schlussfrage eines Rätsels zum Hören.
class Antwort {
  const Antwort(this.text, {required this.richtig, this.warum = ''});

  final String text;
  final bool richtig;

  /// Warum sie nicht stimmt, in Worten der Beschreibung.
  final String warum;
}

/// Was man gehört hat, will auch verstanden sein: `frage` und `antworten` am
/// Ende einer Szene. Ohne Antworten ist sie sofort erledigt.
class SchlussFrage {
  SchlussFrage(Map<String, Object?> szene)
      : frage = szene.text('frage'),
        antworten = [for (final a in szene.liste('antworten')) Antwort(a.text('text'), richtig: a.ja('richtig'), warum: a.text('warum'))];

  final String frage;
  final List<Antwort> antworten;
  final Set<int> gestrichen = {};
  int? wahl;
  int fehler = 0;

  bool get gestellt => antworten.any((a) => a.richtig);

  void waehle(int i) {
    if (i >= 0 && i < antworten.length && !gestrichen.contains(i)) wahl = i;
  }

  /// Nächste Antwort, die noch offen ist.
  void blaettere(int um) {
    final n = antworten.length;
    var i = wahl ?? (um > 0 ? -1 : n);
    for (var k = 0; k < n; k++) {
      i = (i + um) % n;
      if (!gestrichen.contains(i)) return waehle(i);
    }
  }

  /// Legt sich auf die [wahl] fest. Wahr, wenn sie stimmt.
  bool lege() {
    final w = wahl;
    if (w == null) return false;
    if (antworten[w].richtig) return true;
    fehler++;
    gestrichen.add(w);
    wahl = null;
    return false;
  }

  /// Streicht eine falsche Antwort.
  void tipp() {
    final weg = antworten.indexWhere((a) => !a.richtig && !gestrichen.contains(antworten.indexOf(a)));
    if (weg < 0) return;
    gestrichen.add(weg);
    if (wahl == weg) wahl = null;
  }
}
