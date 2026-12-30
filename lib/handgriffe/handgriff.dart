/// Handgriffe: Szenen, in denen man selbst Hand anlegt. Spuren suchen, einen
/// zerrissenen Brief zusammenlegen, einen Abdruck sichern, den Tathergang
/// nachstellen. Jede Szene wird aus einer JSON-Beschreibung gebaut und meldet
/// ein [HandgriffErgebnis]. Sie kennt weder Akte noch Kapitel: Was ein Fund für
/// den Fall bedeutet, entscheidet, wer sie aufruft.
library;

/// Was bei einem Handgriff herausgekommen ist.
class HandgriffErgebnis {
  const HandgriffErgebnis({required this.geschafft, required this.guete, this.gefunden = const {}});

  final bool geschafft;

  /// 3 ohne Hilfe, 2 mit einem Tipp oder kleinen Fehlern, 1 mit viel Hilfe, 0 nicht geschafft.
  final int guete;

  /// Kennungen dessen, was gefunden, gesichert oder erkannt wurde.
  final Set<String> gefunden;

  @override
  String toString() => 'HandgriffErgebnis($geschafft, Güte $guete, $gefunden)';
}

/// Die Arten von Handgriffen, mit dem Wort, das im Feld `handgriff` steht.
enum HandgriffArt {
  /// Das Licht einer einzigen Kerze über drehbare Spiegel lenken, bis es in den richtigen Wandspiegel fällt.
  spiegellicht,

  /// Korken in die Taschen einer Weste stecken und eine Puppe ins Wasser kurbeln, bis sie aufrecht schwimmt.
  schwimmprobe,

  /// Acht gleiche Masken im dunklen Saal: mit der Laterne danebenleuchten und sehen, wer nicht stillstehen kann.
  statuen,

  /// Mit dem Sprachrohr über einen Kanal rufen: das Wort wählen, das ankommt, Luft holen und die Windpause abpassen.
  zuruf,

  /// Tanzen lernen: Fuß um Fuß auf die goldenen Schuhe treten, die Spieluhr spielt nur so weit, wie man tanzt.
  tanz,

  /// Zwei Blätter unter einem Glas mit Naht verschieben, bis sich zwei halbe Buchstaben zu einem fügen, und sagen, ob sie gleich sind.
  doppellupe,
  augen,

  /// Papierstreifen ziehen, bis die richtige Frage dasteht, und sie jemandem stellen, der alles wörtlich nimmt.
  fragestreifen,
  /// Von drinnen auf das Milchglas der Haustür sehen: Leute beiseiteschicken, die Scheibe freiwischen, einen Satz flüstern.
  milchglas,

  /// Stecker mit baumelnden Kabeln in eine alte Leiste stecken, bis es dunkel wird.
  steckdosen,

  /// Eine Reihe Krapfen aufessen, nur nicht den mit dem Senf. Jemand weiß, welcher es ist, und kann schlecht lügen.
  krapfen,

  /// Eine Pappfigur durch ein aufgeschnittenes Theater stellen, bis man merkt, dass es zwei sind.
  zweimonde,

  /// Einen Tisch decken und in den Fenstern des Hauses nachsehen, für wie viele.
  tischdecken,

  /// Mit der Stoppuhr messen, welche Uhr wem hinterhergeht (`stoppuhr_spiel.dart`).
  stoppuhr,

  /// Die Zeichen einer Legende auf einer alten Karte wiederfinden, bis eines übrig bleibt (`landkarte_spiel.dart`).
  landkarte,

  /// Halbe Sätze Schnitt an Schnitt legen und gegen das Licht ansehen (`haelften_spiel.dart`).
  haelften,

  /// Hineinsehen, zuhören und jedem das Seine in die Hand geben (`verteilen_spiel.dart`).
  verteilen,

  /// Einen Strich wegradieren und den halben Satz darüber zu Ende schreiben (`nachtragen_spiel.dart`).
  nachtragen,

  /// Kleine Figuren mit einer Laterne durch ein aufgeschnittenes Haus tragen und dorthin stellen, wo sie waren (`querschnitt_spiel.dart`).
  querschnitt,

  /// Am Bund den Schlüssel finden, dessen Bart zum Schloss passt, und ihn herumdrehen (`schluesselbund_spiel.dart`).
  schluesselbund,

  /// Sicherungen herausdrehen und nachsehen, wo im Haus das Licht ausgeht (`hausstrom_spiel.dart`).
  hausstrom,

  /// Den Kopfhörer in eine Buchse stecken und hören, wo das Mikrofon hängt (`kopfhoerer_spiel.dart`).
  kopfhoerer,

  /// Aus einem Eierschneider und drei anderen Sachen ein Radio bauen (`radiobau_spiel.dart`).
  radiobau,

  /// Ein Haus liegt auf einer Tastatur: zum Ton das Zimmer finden und umgekehrt (`tastenplan_spiel.dart`).
  tastenplan,

  /// Jemanden wörtlich entlasten: jedem Verdacht auf der Waage sein Gewicht nehmen, dann den Namen streichen (`entlasten_spiel.dart`).
  entlasten,

  /// Ein Klappbuch: Gesicht, Kostüm und Beine einzeln umblättern, bis sie zusammengehören (`klappbuch_spiel.dart`).
  klappbuch,

  /// Zusammengerollte Pläne: aufziehen, die Ecken beschweren, ansehen, in die richtige Röhre stecken (`planrolle_spiel.dart`).
  planrolle,

  /// Zwei Tonspuren übereinanderschieben, bis sich auslöscht, was in beiden steckt (`gegenton_spiel.dart`).
  gegenton,

  /// Ein Papagei macht mehrere Leute durcheinander nach: Wörter fangen, Stimmen erkennen (`papagei_spiel.dart`).
  papagei,

  /// Namensschilder an ein altes Schaltpult schrauben: Stecker ansehen, hineinhören, Schrauben drehen (`anschrauben_spiel.dart`).
  anschrauben,

  /// Halbe Sätze rund um einen Tisch: ein Blatt neben das andere legen und hinüberlesen (`tischrunde_spiel.dart`).
  tischrunde,

  /// Zeichen am Rand eines Souffleurbuchs: ausprobieren, was sie auf der Bühne bewirken (`regiebuch_spiel.dart`).
  regiebuch,

  /// Von Tür zu Tür: lauschen, durch den Briefschlitz schauen, jedem das Seine bringen (`treppenhaus_spiel.dart`).
  treppenhaus,

  /// Alte Dinge ohne Namen: ausprobieren, wofür sie gut sind, und sie dann benutzen (`ausprobieren_spiel.dart`).
  ausprobieren,

  /// Ein Fest voller Leute, die sich nicht trauen: ansprechen, zuschauen, zueinander führen (`zuzweit_spiel.dart`).
  zuzweit,

  /// Eine Durchsage, die alle hören und nur einer versteht: Zettel ans Mikrofon ziehen und sehen, was beide denken (`doppelsinn_spiel.dart`).
  doppelsinn,

  /// Einen Schal lesen: zu jeder Stunde dasselbe Stück nachstricken, locker, fest, mit gefallener Masche (`stricken_spiel.dart`).
  stricken,

  /// Kerzen mit Kerben: die Zeit zurückdrehen und jede löschen, sobald sie wieder ganz ist (`kerzen_spiel.dart`).
  kerzen,

  /// Als Briefträger klingeln, hinsehen, was geschieht, und den Stempel suchen, der das ohne Worte sagt (`zustellen_spiel.dart`).
  zustellen,

  /// Falsche Geständnisse nachspielen: halten, loslassen und sehen, wer aufwacht und was herunterfällt (`nachstellen_spiel.dart`).
  nachstellen,

  /// Bilderschrift, die mitspielt: ein Zeichen auf ein anderes ziehen (`zauberwand_spiel.dart`).
  zauberwand,

  /// Das Loch in der Vorschrift finden und etwas hindurchwerfen (`schlupfloch_spiel.dart`).
  schlupfloch,

  /// Mit Hörrohr und Lupe herausfinden, zu wem welche Karteikarte gehört (`sprechstunde_spiel.dart`).
  sprechstunde,

  /// An lauter geschlossenen Türen horchen und die Leute mit genau dem Richtigen auf die Straße holen (`herauslocken_spiel.dart`).
  herauslocken,

  /// Einen Chor dirigieren, der versprochen hat, nichts zu sagen, und nur mit Liedern antwortet (`dirigieren_spiel.dart`).
  dirigieren,

  /// Einen gefundenen Fleck selbst noch einmal machen: tropfen, reiben, aufdrücken (`fleckenprobe_spiel.dart`).
  fleckenprobe,

  /// Jemandem Zeichen mit den eigenen Händen nachmachen und dann selbst ohne Ton etwas sagen (`zeichensprache_spiel.dart`).
  zeichensprache,

  /// Mit dem Bleistift mitschreiben, solange etwas zu hören ist, und die Zettel vergleichen (`mitschrift_spiel.dart`).
  mitschrift,

  /// Die Leiste eines Bildschirmfotos nachbauen, bis keine Naht mehr zu sehen ist, und sagen, wessen Handy so aussieht (`zwilling_spiel.dart`).
  zwilling,

  /// Fundstücke auf ihren Tag im Dienstplan legen und ausradierte Sterne freireiben, bis ein Tag übrig bleibt (`wochenplan_spiel.dart`).
  wochenplan,

  /// Getipptes auf einer alten Schreibmaschine nachtippen und vergleichen (`schreibprobe_spiel.dart`).
  schreibprobe,

  /// Mit einem Schuh in der Hand einen Weg nachklopfen, bis er klingt wie der gehörte (`laufweg_spiel.dart`).
  laufweg,

  /// Regeln einer Hausordnung auf Dinge im Zimmer legen und beweisen, dass sie gerade gelten (`hausordnung_spiel.dart`).
  hausordnung,

  /// Ein bewegtes Foto auf einem Handy vor und zurück spulen und einkreisen, was seltsam ist (`handyfoto_spiel.dart`).
  handyfoto,

  /// Leere Kleiderbügel durchgehen und die Notizen an den Schildchen einer Quittung zuordnen, bis eines übrig bleibt (`kleiderstange_spiel.dart`).
  kleiderstange,

  /// Tücher langsam über eine Hand ziehen, bis eines sich anfühlt wie damals im Dunkeln (`tuchprobe_spiel.dart`).
  tuchprobe,

  /// Figuren aus Kastanien anstupsen, anleuchten und losschicken, bis man weiß, von wem ein paar Sätze reden (`kastanien_spiel.dart`).
  kastanien,

  /// Papier schneiden, reißen und falten, bis die eigene Kante aussieht wie eine alte (`kantenprobe_spiel.dart`).
  kantenprobe,

  /// Geräusche nachmachen und ihre Zacken auf einem alten Messstreifen suchen (`laermstreifen_spiel.dart`).
  laermstreifen,

  /// Einen Koffer packen, bis alles hineinpasst, und den Deckel zudrücken (`packen_spiel.dart`).
  packen,

  /// Auf einem vergilbten Gruppenbild mit Lupe und blauem Glas nachsehen, wer was trägt (`stofflupe_spiel.dart`).
  stofflupe,

  /// Auf einer Leiter mit Laterne an einer Bücherwand entlangfahren und das richtige Buch finden (`buecherwand_spiel.dart`).
  buecherwand,

  /// Auf einer Rechenmaschine mit Kurbel nachrechnen (`kurbelrechner_spiel.dart`).
  kurbelrechner,

  /// Einen in Wellen zerschnittenen Bogen zusammenlegen und an der Farbe des Papiers sein Alter ablesen (`kerbzettel_spiel.dart`).
  kerbzettel,

  /// Einen Umriss aus schwarzem Papier schneiden, möglichst ohne abzusetzen (`scherenschnitt_spiel.dart`).
  scherenschnitt,

  /// Nachts mit der Laterne Spuren im Schnee lesen (`faehrte_spiel.dart`).
  faehrte,

  /// Tonband schneiden und kleben: die richtige Karte nehmen, das Band ziehen, schräg schneiden, den Streifen festreiben.
  klebelade,

  /// An der Uhr drehen: Ein Nachmittag am Schreibtisch läuft wie ein Film mit Lücken, und man sagt, wessen Hand es war.
  zeitraffer,

  /// Am Telefon eine Meldung machen und mit dem Bleistift alles streichen, was keiner braucht.
  kuerzen,

  /// Drahtknäuel im Lampenlicht drehen, bis ihr Schatten ein Bild wird, und die Bilder in die richtige Reihenfolge bringen.
  drahtschatten,

  /// Zettel mit Magneten an eine Tafel hängen, dahin, wo ihre Spuren sind, und sie festhalten, wenn jemand dagegentanzt.
  magnettafel,

  /// Ein Protokoll auf der Schreibmaschine tippen, mit beiden Händen im Wechsel.
  protokoll,

  /// Eine Stelle aus der Nähe absuchen: Lupe, Lampe, UV-Licht, Pinsel.
  nahaufnahme,

  /// Ein zerrissenes Schriftstück aus Schnipseln zusammenlegen.
  brief,

  /// Einen Fingerabdruck einstauben, abziehen und in der Kartei vergleichen.
  abdruck,

  /// Figuren und Gegenstände an ihre Plätze stellen und die Tat nachspielen.
  tathergang,

  /// Ein Schloss mit Spanner und Haken öffnen.
  dietrich,

  /// Einen Tresor nach Gehör öffnen.
  tresor,

  /// Ein Tonband abhören, den Schnitt finden, das fehlende Stück einsetzen.
  tonband,

  /// Eine Melodie auf dem Klavier nachspielen.
  klavier,

  /// Eine verstellte Stimme klar machen und erkennen, wem sie gehört.
  stimmprobe,

  /// An einem alten Funkgerät Stimmen und Morsezeichen suchen und mitschreiben.
  funk,

  /// Mit einem Glas an der Wand einem Gespräch folgen, das nebenan umhergeht.
  wand,

  /// Herausfinden, womit die Geräusche auf einem Band gemacht sind.
  geraeusche,

  /// Wach liegen, zuhören und nachzeichnen, wo jemand durchs Haus ging.
  schritte,

  /// Mit einer Person reden: Ton treffen, im Gesicht lesen, Schweigen aushalten.
  befragen,

  /// Zettel an der Wand in die richtige Reihenfolge hängen.
  reihe,

  /// Wollfäden zwischen Karten spannen, die zusammengehören.
  faeden,

  /// Den Stempel auf die Aussagen drücken, die stimmen.
  stempel,

  /// Ein Schloss mit Rädchen aufdrehen.
  zahlenschloss,

  /// Eine Geheimschrift mit zwei Pappscheiben lesen.
  scheibe,

  /// Leute so an einen Tisch setzen, dass jeder Wunsch erfüllt ist.
  tischordnung,

  /// Karten in die Hand nehmen, und darauf kommen, dass sie zwei Seiten haben.
  wenden,

  /// Ein Tier mit etwas Leckerem ans Ziel locken.
  locken,

  /// Im Nebel mit der Hand an einem warmen Rohr entlang, bis man dort ist, wo jemand anders auch war.
  leitung,

  /// Lampen in einem Stollen aufhängen, bis alles hell ist und keine die andere blendet.
  lampen,

  /// Durch die Wand klopfen und verstehen, was zurückgeklopft wird.
  klopfen,

  /// Sternbilder am gedrehten Himmel nachziehen und daraus eine Richtung lesen.
  sterne,

  /// Mit einem Magneten an der Leine im trüben Wasser angeln.
  magnet,

  /// Den Blicken in einem Bild mit einem Faden folgen, später den abgeschnittenen Rand anlegen.
  blicke,

  /// Neben dem Hammer stehen und sehen, wer im Saal wirklich bietet.
  gebote,

  /// Durch ein Fernrohr schwenken, scharf stellen und finden, wer wo sitzt.
  fernrohr,

  /// Nichts tun, bis ein junger Falke sich traut.
  stille,

  /// An etwas vorbeisehen, um es zu erkennen.
  daneben,

  /// Mit verbundenen Augen nach Gehör jemanden fangen und erraten, wer es ist.
  blindekuh,

  /// Mit dem Bleistift über ein leeres Blatt reiben, bis die durchgedrückte Schrift zu lesen ist.
  schraffur,

  /// Die Glühbirnen an einem Schminkspiegel herausdrehen, bis es jemandem nicht mehr zu hell ist.
  gluehbirnen,

  /// Mit der Schere an einer Kante entlang, bis ein Brief oder ein Buch aufgeht.
  aufschneiden,

  /// Ein Streichholz anreißen und das Licht mit Wunderkerzen von Paar zu Paar weitergeben.
  wunderkerzen,

  /// Im Takt einer Uhr klopfen, bis alle, die mitzählen, dasselbe rufen.
  takt,

  /// Einen Schleifstein treten und eine Schere daran stumpf machen.
  schleifen,

  /// An einer alten Telefonvermittlung hineinhorchen, verbinden und kurbeln.
  vermittlung,

  /// Einen schweren Regler am Mischpult hochschieben und die Nadel im Grünen halten.
  regler,

  /// Kaffee oder Tee einschenken, jede Tasse bis zum Strich.
  einschenken,

  /// Eine vertrocknete Pflanze gießen, bis die Erde satt ist und freigibt, was darin steckt.
  giessen,

  /// Mit offenen Augen die Leiche spielen und nur blinzeln, wenn das rote Licht aus ist.
  zwinkern,

  /// Mit der Laterne eine Wand voller Bilderschrift absuchen.
  bilderschrift,

  /// Eingezogenen Gartenzwergen die Schilder umhängen, die zu ihnen passen.
  zwerge,

  /// Einen nassen Hut vor dem Ofen drehen, bis er überall trocken ist.
  trocknen,

  /// Zu zweit eine Torte auf einem Brett tragen, ohne dass sie rutscht.
  tragen,

  /// Den Streifen eines Temperaturschreibers zurückwickeln und Stellen darauf finden.
  kurve,

  /// Am Sicherungskasten ausprobieren, was zusammen laufen darf.
  sicherungen,

  /// Eine Taschenuhr aufmachen, in der richtigen Reihenfolge.
  taschenuhr,

  /// Im Dunkeln eine Uhr ohne Glas mit dem Daumen lesen.
  tasten,

  /// Rollen auf eine große Waage legen, auf der schon jemand sitzt, und die finden, die nicht zum Buch passt.
  waage,

  /// Bilder ohne Datum nach dem ordnen, was auf ihnen wächst: eine Hecke, das Wasser im Eimer, ein Kind.
  bilderreihe,

  /// Geräusche anhören und so ordnen, wie sie zu hören waren. Dann läuft das Band und stolpert, wo es nicht stimmt.
  hoerfolge,

  /// Erraten, was jemand ohne Worte vormacht, und die passende Karte hochhalten.
  pantomime,

  /// Kasse machen: Münzen in ihre Rinnen wischen, mit dem Zettel vergleichen und hören, wer eine mitgenommen hat.
  kasse,

  /// Jemandem mit verbundenen Augen etwas in die Faust geben und daran ziehen. Beim richtigen Ding wird es ein Tauziehen.
  faust,

  /// Leute in eine Reihe stellen, jeden nach seinem Wunsch, und dann gemeinsam ein Kabel anpacken oder im Dunkeln einander die Hand geben.
  kette,

  /// Im Dunkeln mit einem Blitz festhalten, wer durch eine Tür geht (`BlitzSpiel`).
  blitz,

  /// Jemandes Weg im Dunkeln noch einmal gehen, mit den eigenen Füßen und Händen (`DunkelgangSpiel`).
  dunkelgang,

  /// Jemandem diktieren, der langsam schreibt und manches falsch hört (`DiktatSpiel`).
  diktat,

  /// Den Abend eines Butlers mit seinen weißen Handschuhen noch einmal gehen, Zeile für Zeile (`DienstSpiel`).
  dienst,

  /// Jemandem auf der Bühne den richtigen Satz ins Ohr flüstern, und an einer Stelle schweigen.
  souffleur,

  /// Eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild selbst nachspielen (`ComicSpiel`).
  comic,

  /// Zerknüllte Briefanfänge aufziehen, glatt streichen und den Satz darin finden, der stimmt (`KnuellSpiel`).
  knuell,

  /// Papierstreifen aneinanderlegen, bis die Risskanten passen, auch verkohlte und solche in Spiegelschrift.
  streifen,

  /// Kochen von Hand, nach einem Rezept, das jemand nur ungefähr verrät.
  kochen,

  /// Eine Maschine von Hand in Gang setzen, Teil für Teil.
  maschine,

  /// Eine Probe im Reagenzglas: wärmen, tropfen, zählen, Papier eintauchen.
  chemie,

  /// Etwas zusammensetzen, putzen, anzünden, festhalten: Stück für Stück mit der Hand, wie [maschine].
  handwerk,

  /// Eine Nummer vom Zettel erraten und auf einer Wählscheibe wählen.
  waehlscheibe,

  /// Weichen stellen und Büchsen durch eine alte Rohrpost schicken.
  rohrpost,

  /// Einem Schiff mit Lampen etwas zublinken und lesen, was es antwortet.
  blinken,

  /// Zwei Taue verbinden: das Ende führen und an jeder Kreuzung drüber oder drunter wählen.
  knoten;

  static HandgriffArt? von(Object? wort) {
    for (final a in values) {
      if (a.name == wort) return a;
    }
    return null;
  }
}

/// Liest Felder aus der Beschreibung einer Szene, nachsichtig bei Zahlen.
extension SzenenFelder on Map<String, Object?> {
  String text(String feld, [String sonst = '']) => this[feld] is String ? this[feld]! as String : sonst;
  double zahl(String feld, [double sonst = 0]) => this[feld] is num ? (this[feld]! as num).toDouble() : sonst;
  int ganz(String feld, [int sonst = 0]) => this[feld] is num ? (this[feld]! as num).round() : sonst;
  bool ja(String feld, [bool sonst = false]) => this[feld] is bool ? this[feld]! as bool : sonst;
  List<Map<String, Object?>> liste(String feld) => [
    for (final e in (this[feld] as List?) ?? const [])
      if (e is Map) e.cast<String, Object?>(),
  ];
  List<String> worte(String feld) => [
    for (final e in (this[feld] as List?) ?? const [])
      if (e is String) e,
  ];
}
