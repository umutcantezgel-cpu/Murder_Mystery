/// Was man in einem Kapitel tut, bleibt in der Welt zu sehen: der Kaktus am Fenster, die Kerze auf der Anrichte,
/// die Fotos nebeneinander auf dem Tisch. Rein zum Ansehen: Hier liegt nie etwas, das nicht der Text des
/// Handgriffs selbst dort hinlegt, und nichts davon ist ein Hinweis.
library;

import 'dart:math' as math;

/// [was] (Name aus `fundstuecke`) steht oder liegt an einer Stelle, sobald [nach] geschehen ist.
class Bleibt {
  const Bleibt(this.was, this.nach, {this.bei, this.wo, this.dx = 0, this.dy = 0, this.z, this.gross = 9, this.liegt = false, this.dreh = 0, this.farbe, this.zahl = 1, this.reihe = 0.16, this.richtung = -math.pi / 4});
  final String was;

  /// Merkmal des Stands, meist `griff:<Stelle>.<Handgriff>`; mit `!` davor umgekehrt.
  final String nach;

  /// Kennung der Stelle, auf deren Möbel es steht; ohne Angabe die aus [nach].
  final String? bei;

  /// Ein eigener Punkt der Karte statt einer Stelle.
  final (double, double)? wo;

  /// Verschoben in Kacheln, vom Mittelpunkt des Möbels aus.
  final double dx, dy;

  /// Höhe über dem Boden; ohne Angabe die Oberkante des Möbels.
  final double? z;

  /// Länge der längeren Seite in Bildpunkten. Ein Erwachsener ist etwa 58 hoch.
  final double gross;

  /// Papier und Stoff liegen flach, alles andere steht.
  final bool liegt;
  final double dreh;
  final String? farbe;

  /// Mehrere davon nebeneinander, mit [reihe] Kacheln Abstand.
  final int zahl;
  final double reihe;

  /// Wohin die Reihe läuft (Bogenmaß in Kacheln): von selbst quer im Bild, mit 0 nach Osten.
  final double richtung;

  String get stelle => bei ?? nach.replaceFirst('!', '').split(':').last.split('.').first;

  /// Versatz des [i]-ten Stücks in der Reihe.
  (double, double) versatz(int i) {
    final k = (i - (zahl - 1) / 2) * reihe;
    return (dx + k * math.cos(richtung), dy + k * math.sin(richtung));
  }
}

const bleibendes = <String, List<Bleibt>>{
  'abendfrieden_03': [Bleibt('schal', 'griff:theke3.lesen3', gross: 17, liegt: true)],
  'abendfrieden_08': [Bleibt('zettel', 'griff:zettel8.vergleich8', wo: (10.5, 4.5), gross: 8, liegt: true, zahl: 5)],
  'blue_palm_01': [Bleibt('tasse', 'griff:kaffeekanne.zwei', zahl: 2, gross: 7, reihe: 0.3), Bleibt('tasse', 'griff:kaffeekanne.warten', zahl: 2, gross: 7, reihe: 0.3, dy: 0.3)],
  'blue_palm_02': [Bleibt('tasse', 'griff:kanne2.kochen', zahl: 7, gross: 7, reihe: 0.2)],
  'geschichte_01': [
    Bleibt('kaktus', 'griff:dein_schreibtisch.kaktus', wo: (1.1, 5.15), z: 0.68, gross: 15),
    Bleibt('notizbuch', 'griff:dein_schreibtisch.buch', dx: 0.2, dy: 0.16, gross: 10, liegt: true),
  ],
  'geschichte_12': [Bleibt('buch', 'griff:empfang12.haus12', gross: 11, liegt: true), Bleibt('buch', 'griff:mikro12.radio12', gross: 11, liegt: true, z: 0.5, dx: 0.24, dy: 0.2)],
  'gewoelbe_02': [Bleibt('topf', 'griff:eisen2.wachs2', wo: (18.2, 18.3), z: 0, gross: 14)],
  'gewoelbe_04': [Bleibt('mantel', 'griff:mappe4.planer4', gross: 18, liegt: true)],
  'ravensmoor_01': [Bleibt('zettel', 'griff:anrichte.karten', wo: (24, 11.42), zahl: 6, gross: 6, reihe: 1, richtung: 0)],
  'ravensmoor_04': [Bleibt('foto', 'griff:chemiekasten.deckel', zahl: 4, gross: 8, liegt: true, reihe: 0.22, dy: 0.2, dx: 0.2)],
  'ravensmoor_06': [Bleibt('schachfigur', 'griff:hallentisch.nachstellen', zahl: 5, gross: 9)],
  'schlosskeller_02': [Bleibt('kerze', 'griff:tatort.kerze', gross: 11, dreh: 0.12)],
  'schlosskeller_07': [Bleibt('decke', 'griff:feuer.decke', z: 0, gross: 24, liegt: true, farbe: '#4A5568')],
  'sendeschluss_03': [Bleibt('scherbe', 'griff:kieskiste.graben', gross: 8)],
  'sendeschluss_04': [Bleibt('zettel', 'griff:papiere.glaetten', gross: 10, liegt: true)],
  'sendeschluss_05': [Bleibt('ladenschild', 'griff:stuhl.schild', gross: 10)],
  'siegel_06': [Bleibt('kiesel', 'griff:tafel_3.legen', zahl: 5, gross: 5)],
  'siegel_08': [Bleibt('papierkranich', 'griff:papiervogel.falten', gross: 10)],
  'siegel_09': [
    Bleibt('foto', 'griff:dienstbuch.vergleichen', gross: 9, liegt: true, dx: -0.1, dy: 0.1),
    Bleibt('skizzenbuch', 'griff:dienstbuch.vergleichen', gross: 11, liegt: true, dx: 0.12, dy: -0.12),
    Bleibt('strohhut', 'griff:kammertruhe.schloss', gross: 13),
  ],
};
