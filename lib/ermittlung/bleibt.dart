/// Was man in einem Kapitel tut, bleibt in der Welt zu sehen: der Kaktus am Fenster, die Kerze auf der Anrichte,
/// die Fotos nebeneinander auf dem Tisch. Rein zum Ansehen: Hier liegt nie etwas, das nicht der Text des
/// Handgriffs selbst dort hinlegt, und nichts davon ist ein Hinweis.
library;

import 'dart:math' as math;

/// [was] (Name aus `fundstuecke`) steht oder liegt an einer Stelle, sobald [nach] geschehen ist.
class Bleibt {
  const Bleibt(this.was, this.nach, {this.bei, this.wo, this.dx = 0, this.dy = 0, this.z, this.gross = 9, this.liegt = false, this.dreh = 0, this.farbe, this.zahl = 1, this.reihe = 0.16, this.richtung = -math.pi / 4});
  final String was;

  /// Merkmal des Stands, meist `griff:<Stelle>.<Handgriff>`, auch `stelle:`, `ereignis:` oder `verhoer:`; mit `!` davor umgekehrt. Leer: immer.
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
  // Halms letztes Geschenk: erst frisch umgetopft im Trockenen, später mit hängenden Blättern, denn immer kommt etwas dazwischen.
  'abendfrieden_02': [
    Bleibt('tomatentopf', 'ereignis:e_chefin', wo: (8.8, 5.0), z: 0, gross: 19),
    Bleibt('stiefel', 'ereignis:e_chefin', wo: (8.8, 5.0), z: 0, gross: 15, zahl: 2, reihe: 0.8, farbe: '3E6B4A'),
  ],
  'abendfrieden_03': [Bleibt('schal', 'griff:theke3.lesen3', gross: 17, liegt: true)],
  'abendfrieden_06': [Bleibt('tomatentopf_schlaff', '', wo: (8.8, 5.0), z: 0, gross: 19)],
  // Die Tomate für Parzelle dreizehn steht den ganzen Morgen neben dem Klappstuhl, bis jemand sie gießt.
  'abendfrieden_07': [
    Bleibt('tomatentopf_schlaff', '!griff:topf7.giessen7', wo: (12.15, 13.9), z: 0, gross: 19),
    Bleibt('tomatentopf', 'griff:topf7.giessen7', wo: (12.15, 13.9), z: 0, gross: 19),
    // Vor dem leeren Stuhl steht ein Gedeck, und später Kasimir.
    Bleibt('teller', '', wo: (16.2, 13.5), gross: 13, liegt: true),
    Bleibt('tasse', '', wo: (16.25, 13.2), gross: 7),
    Bleibt('gartenzwerg', 'ereignis:e_tisch', wo: (17.0, 13.2), gross: 25),
  ],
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
  'zartbitter_01': [Bleibt('zettel', 'griff:tafelkarten.verteilen', wo: (26, 14.75), z: 0.62, zahl: 8, gross: 5, reihe: 0.34, richtung: 0)],
  'zartbitter_02': [
    Bleibt('teller', 'griff:kakaotasse.zudecken', wo: (26.55, 14.72), z: 0.62, gross: 7, liegt: true),
    Bleibt('eis', 'griff:eisstelle.tragen', wo: (13.4, 9.6), z: 0, gross: 24),
    Bleibt('halbblatt', 'griff:papiere.legen', wo: (25.75, 14.75), z: 0.62, zahl: 3, gross: 8, liegt: true, reihe: 0.3, richtung: 0),
  ],
  'zartbitter_03': [
    Bleibt('marzipanigel', 'griff:kasten.igel', wo: (25.3, 24.7), gross: 8),
    Bleibt('zettel', 'griff:spielzettel.ordnen', wo: (22.5, 26.5), zahl: 6, gross: 6, liegt: true, reihe: 0.15),
    Bleibt('rose', 'griff:beiihm.rose', wo: (14.4, 3.6), gross: 7, liegt: true, farbe: '#F6EFE6'),
  ],
  'zartbitter_04': [Bleibt('nikolaus', 'griff:bastel.muetze', wo: (19.5, 6.5), gross: 13, zahl: 3, reihe: 0.22), Bleibt('tasse', 'griff:tafel4.setzen', wo: (25.9, 14.8), z: 0.62, gross: 7)],
  'zartbitter_06': [Bleibt('lochrand', 'griff:uhr6.auf', wo: (2.6, 24.6), gross: 9)],
  'zartbitter_07': [
    Bleibt('schokoplatte', 'griff:boden7.heben', wo: (13.4, 9.5), z: 0, zahl: 3, gross: 13, liegt: true, reihe: 0.12),
    Bleibt('stiefel', 'griff:reihe7.wenden', wo: (21.5, 10.2), z: 0, zahl: 8, gross: 12, reihe: 0.3, richtung: 0),
  ],
  'zartbitter_08': [
    Bleibt('tasse', 'griff:tafel8.kakao', wo: (26, 14.85), z: 0.62, zahl: 7, gross: 6, reihe: 0.36, richtung: 0),
    Bleibt('zettel', 'griff:tafel8.zettel', wo: (26, 14.6), z: 0.62, zahl: 8, gross: 5, liegt: true, reihe: 0.3, richtung: 0),
    Bleibt('bauplan', 'griff:fenster8.plaene', wo: (26.7, 16.6), z: 0, gross: 17, liegt: true),
  ],
  'zartbitter_09': [
    // Solange er kalt ist, steht die Glut der Feuertür unter Reif.
    Bleibt('eisklappe', '!griff:kessel11.warten', wo: (5.46, 2.86), z: 0.24, gross: 17),
    Bleibt('kohle', 'griff:kessel9.auf', wo: (5.7, 3.4), z: 0, zahl: 2, gross: 7, reihe: 0.4),
    Bleibt('kohle', 'griff:kessel10.ausraeumen', wo: (4.3, 3.35), z: 0, zahl: 5, gross: 9, reihe: 0.16),
    Bleibt('kuchenstueck', 'griff:kuchen9.stueck', wo: (26, 14.8), z: 0.62, zahl: 7, gross: 7, reihe: 0.36, richtung: 0),
    Bleibt('loeffel', 'griff:kuchen9.platz', wo: (24.45, 14.8), z: 0.62, gross: 7, liegt: true),
  ],
  'maskenball_01': [
    Bleibt('weissmaske', 'griff:werktisch.bauen', gross: 12, dx: 0.1),
    Bleibt('teller', 'griff:zuckertisch.verteilen', wo: (15.5, 15.5), z: 0.62, zahl: 3, gross: 7, liegt: true, reihe: 0.5, richtung: 0),
    Bleibt('wasserschuessel', 'griff:stufen.stiefel', gross: 10, liegt: true),
  ],
  'maskenball_02': [
    Bleibt('blatt', 'griff:pult.reiben', gross: 8, liegt: true),
    Bleibt('sonnenmaske', 'griff:gang.haken', gross: 13, dx: 0.2),
    Bleibt('sprachrohr', 'griff:laterne.rufen', wo: (20.4, 28.3), z: 0, gross: 15, liegt: true, dreh: 0.4),
  ],
  'maskenball_03': [
    Bleibt('spiegel', 'griff:casanova.locken', wo: (24.6, 14.6), z: 0, gross: 15),
    Bleibt('halbblatt', 'griff:vergleich.legen', wo: (12.8, 14.7), z: 0.62, gross: 7, liegt: true),
    Bleibt('eselsmaske', 'griff:truhe.boden', wo: (10.4, 24.4), z: 0, gross: 12, liegt: true, zahl: 3, reihe: 0.6, richtung: 0),
  ],
  'maskenball_04': [
    Bleibt('ruderfigur', '!ereignis:e_schwimmt', wo: (24.6, 21.3), z: 0, gross: 60),
    Bleibt('besenfigur', 'ereignis:e_besen', wo: (5.9, 16.1), z: 0, gross: 56),
    Bleibt('titelknuell', 'ereignis:e_versteck', wo: (3.8, 15.7), z: 0, gross: 5, liegt: true),
    Bleibt('kartoffel', 'ereignis:e_schwimmt', wo: (29.4, 24.3), z: 0, gross: 6, liegt: true),
    Bleibt('korkweste', 'griff:kiste.klein', wo: (28.4, 20.6), z: 0.6, gross: 11, liegt: true),
  ],
  'maskenball_05': [
    Bleibt('honigmilch', '!ereignis:e_mitternacht', wo: (8.7, 11.3), z: 0.5, gross: 9),
    Bleibt('apothekertasche', '!ereignis:e_sammeln', wo: (15.5, 13.6), z: 0.9, gross: 17),
    Bleibt('weissmaske', '!ereignis:e_sammeln', wo: (13.6, 14.7), z: 0.62, gross: 9, liegt: true, zahl: 3, reihe: 0.3),
    Bleibt('goldspiegel', 'ereignis:e_bettina', wo: (28.5, 2.6), z: 0, gross: 60),
    Bleibt('silbertablett', 'verhoer:v_aurora', wo: (21.6, 8.6), z: 0.5, gross: 20, liegt: true),
    Bleibt('stoffkorb', 'ereignis:e_mitternacht', wo: (17.8, 11.4), z: 0, gross: 17),
    Bleibt('weissmaske', 'ereignis:e_mitternacht', wo: (14.1, 11.7), z: 0, gross: 9, liegt: true, zahl: 2, reihe: 0.3),
  ],
};
