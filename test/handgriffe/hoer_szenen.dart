/// Beispielszenen zum Hören, zugleich Vorlage für das Format.
library;

/// Ein Tonband mit einem Schnitt; drei Schnipsel lagen im Papierkorb.
const tonbandSzene = <String, Object?>{
  'handgriff': 'tonband',
  'id': 'band_ganz',
  'titel': 'Das Band aus Studio drei',
  'auftrag': 'Jemand hat etwas herausgeschnitten. Finde die Stelle.',
  'ende': 'Jetzt ist der Satz wieder da. Um halb elf war noch jemand im Studio.',
  'saetze': [
    {'wer': 'a', 'name': 'Tontechniker', 'text': 'Zweiundzwanzig Uhr fünfzehn. Studio drei. Probe für morgen.'},
    {'wer': 'b', 'name': 'Sprecherin', 'text': 'Ich lese noch einmal ab der zweiten Seite.', 'knackt': true},
    {'wer': 'a', 'name': 'Tontechniker', 'text': 'Moment. Da klopft jemand.', 'schnitt': true},
    {'wer': 'b', 'name': 'Sprecherin', 'text': 'Können wir jetzt bitte weitermachen?'},
    {'wer': 'a', 'name': 'Tontechniker', 'text': 'Natürlich. Band läuft.'},
  ],
  'schnipsel': [
    {'wer': 'c', 'name': 'Unbekannt', 'text': 'Der Kaffee ist alle.', 'warum': 'Dafür klopft niemand an ein Studio. Und die Uhr stolpert noch.'},
    {'wer': 'c', 'name': 'Unbekannt', 'text': 'Ich brauche den Schlüssel zum Archiv. Nur für zehn Minuten.', 'nach': 2},
    {'wer': 'b', 'name': 'Sprecherin', 'text': 'Guten Abend, meine Damen und Herren.'},
  ],
};

/// Die Kennmelodie einer Sendung, am Klavier nachgespielt. Eine Taste ist stumm.
const klavierSzene = <String, Object?>{
  'handgriff': 'klavier',
  'id': 'melodie',
  'titel': 'Das Klavier in der Kantine',
  'auftrag': 'Spiel die Kennmelodie. Eine Taste will nicht.',
  'ende': 'Die Melodie stimmt. Und jetzt weißt du auch, warum sie seit Jahren niemand mehr gespielt hat.',
  'melodie': ['D5', 'F5', 'C#6', 'A5:2', 'Bb5', 'G5', 'E5', 'D5:2'],
  'tempo': 112,
  'stumm': ['A5'],
  'versteck': {'id': 'schluessel', 'was': 'schluessel', 'name': 'Ein kleiner Schlüssel', 'text': 'Er klemmte unter der Taste, in Papier gewickelt.'},
};

/// Ein verstellter Anruf und drei, die es gewesen sein können.
const stimmprobeSzene = <String, Object?>{
  'handgriff': 'stimmprobe',
  'id': 'anruferin',
  'titel': 'Der Anruf um halb elf',
  'auftrag': 'Jemand hat die Stimme verstellt. Hol sie zurück.',
  'ende': 'Also doch. Wer so anruft, will nicht drohen. Sie wollte warnen.',
  'kapitel': 'sendeschluss_01',
  'tempo': 0.72,
  'anruf': {'wer': 'greta', 'name': 'Unbekannt', 'text': 'Lassen Sie heute Abend die Finger von dem roten Licht. Ich sage das nur einmal.'},
  'personen': [
    {'id': 'thea', 'name': 'Thea', 'text': 'Um halb elf saß ich in der Maske und habe Tee getrunken.', 'warum': 'Theas Linien liegen anders. Außerdem hört man bei ihr immer den Teelöffel.'},
    {'id': 'greta', 'name': 'Greta', 'text': 'Ich habe an dem Abend mit niemandem telefoniert.'},
    {'id': 'bruno', 'name': 'Bruno', 'text': 'Das Telefon im Flur geht doch seit Wochen nicht.', 'warum': 'Bruno ist viel tiefer. Seine Linien stehen dichter.'},
  ],
};

/// Ein altes Funkgerät: zwei Stimmen, ein Morsezeichen, ein Sender, der nur ablenkt.
const funkSzene = <String, Object?>{
  'handgriff': 'funk',
  'id': 'funkspruch',
  'titel': 'Das Funkgerät im Bootshaus',
  'auftrag': 'Drei Schiffe funken heute Nacht. Eines davon lügt.',
  'ende': 'Kein Nebel, kein Leuchtturm. Die Möwe lag die ganze Nacht im Hafen.',
  'von': 3,
  'bis': 8,
  'sender': [
    {'bei': 22, 'wer': 'a', 'name': 'Kutter Hanna', 'text': 'Hier Hanna. Wir liegen vor der Sandbank und sehen nichts. Nebel bis unter die Reling.'},
    {'bei': 47, 'wer': 'b', 'name': 'Landfunk', 'text': 'Und nun die Preise für Kartoffeln und Rüben.', 'pflicht': false},
    {'bei': 64, 'wandert': 2.5, 'wer': 'c', 'name': 'Yacht Möwe', 'text': 'Hier Möwe. Klare Sicht. Wir sehen den Leuchtturm und fahren weiter nach Norden.'},
    {'bei': 86, 'name': 'Leuchtturm', 'morse': 'LICHT AUS'},
  ],
  'frage': 'Wer sagt nicht die Wahrheit?',
  'antworten': [
    {'text': 'Der Kutter Hanna', 'warum': 'Nebel meldet auch der Leuchtturm: Er hat das Licht gelöscht.'},
    {'text': 'Die Yacht Möwe', 'richtig': true},
    {'text': 'Der Leuchtturm', 'warum': 'Ein Leuchtturm hat keinen Grund, sein eigenes Licht zu leugnen.'},
  ],
};

/// Ein Streit hinter der Wand. Drei Sätze davon zählen.
const wandSzene = <String, Object?>{
  'handgriff': 'wand',
  'id': 'streit',
  'titel': 'Zimmer sieben',
  'auftrag': 'Nebenan streiten zwei. Finde heraus, worum es geht.',
  'ende': 'Um Geld ging es nie. Es ging um einen Brief, der nicht ankommen sollte.',
  'gespraech': [
    {'wer': 'a', 'name': 'Frau', 'text': 'Du hast gesagt, er ist verbrannt.', 'wichtig': true, 'wo': [0.2, 0.4], 'bis': [0.35, 0.5]},
    {'wer': 'b', 'name': 'Mann', 'text': 'Leiser. Die Wände hier sind aus Papier.', 'wo': [0.75, 0.6]},
    {'wer': 'a', 'name': 'Frau', 'text': 'Der Brief liegt im Klavier. Ich habe ihn selbst gesehen.', 'wichtig': true, 'bis': [0.6, 0.35]},
    {'wer': 'b', 'name': 'Mann', 'text': 'Dann hol ihn. Heute noch, bevor sie spielt.', 'wichtig': true, 'laut': 0.6, 'bis': [0.85, 0.3]},
  ],
  'frage': 'Wo ist der Brief?',
  'antworten': [
    {'text': 'Verbrannt', 'warum': 'Das hat er behauptet. Sie weiß es besser.'},
    {'text': 'Im Klavier', 'richtig': true},
    {'text': 'Bei ihm in der Tasche', 'warum': 'Dann müsste niemand ihn holen.'},
  ],
};

/// Ein Tonband voller Beweise, und auf dem Tisch liegt, womit sie gemacht sind.
const geraeuscheSzene = <String, Object?>{
  'handgriff': 'geraeusche',
  'id': 'hoerspiel',
  'titel': 'Der Tisch des Geräuschemachers',
  'auftrag': 'Womit ist das Band gemacht?',
  'ende': 'Kein Gewitter, keine Kutsche. Nur ein Tisch und zwei geschickte Hände.',
  'band': [
    {'klang': 'donner2', 'text': 'Es donnert'},
    {'klang': 'szene_regen', 'text': 'Regen am Fenster'},
    {'klang': 'szene_hufe', 'text': 'Eine Kutsche fährt vor'},
    {'klang': 'szene_schneeschritte', 'text': 'Schritte im Schnee'},
    {'klang': 'fern_bahn1', 'text': 'Ganz hinten fährt eine Bahn', 'echt': true},
  ],
  'dinge': [
    {'id': 'nuss', 'was': 'kokosnuss', 'name': 'Zwei halbe Kokosnüsse', 'klang': 'szene_hufe'},
    {'id': 'blech', 'was': 'donnerblech', 'name': 'Ein Blech', 'klang': 'donner2'},
    {'id': 'sieb', 'was': 'erbsensieb', 'name': 'Sieb mit Erbsen', 'klang': 'szene_regen'},
    {'id': 'beutel', 'was': 'staerkebeutel', 'name': 'Beutel mit Stärke', 'klang': 'szene_schneeschritte'},
    {'id': 'handschuh', 'was': 'handschuh', 'name': 'Lederhandschuhe', 'klang': 'szene_fluegel', 'warum': 'Handschuhe klatschen wie Flügel. Hier flattert aber nichts.'},
    {'id': 'wind', 'was': 'windmaschine', 'name': 'Trommel mit Kurbel', 'klang': 'szene_wind'},
  ],
  'frage': 'Was beweist das Band?',
  'antworten': [
    {'text': 'In der Nacht gab es ein Gewitter.', 'warum': 'Der Donner kommt aus einem Blech.'},
    {'text': 'Es wurde dort aufgenommen, wo man die Bahn hört.', 'richtig': true},
    {'text': 'Jemand kam mit der Kutsche.', 'warum': 'Die Kutsche waren zwei Kokosnüsse.'},
  ],
};

/// Eine Pension bei Nacht: Man liegt im Gastzimmer und hört jemanden gehen.
const schritteSzene = <String, Object?>{
  'handgriff': 'schritte',
  'id': 'nachtweg',
  'titel': 'Schritte in der Nacht',
  'auftrag': 'Wohin ging er?',
  'ende': 'Er war im Keller, und er wusste genau, welche Diele knarrt.',
  'hoerer': 'zimmer',
  'raeume': [
    {'id': 'kueche', 'name': 'Küche', 'boden': 'stein', 'x': 0, 'y': 0, 'b': 5, 'h': 4},
    {'id': 'flur', 'name': 'Flur', 'boden': 'holz', 'x': 5, 'y': 0, 'b': 3, 'h': 8},
    {'id': 'salon', 'name': 'Salon', 'boden': 'teppich', 'x': 0, 'y': 4, 'b': 5, 'h': 4},
    {'id': 'zimmer', 'name': 'Dein Zimmer', 'boden': 'holz', 'x': 8, 'y': 0, 'b': 4, 'h': 4},
    {'id': 'bad', 'name': 'Bad', 'boden': 'stein', 'x': 8, 'y': 4, 'b': 4, 'h': 4},
    {'id': 'hof', 'name': 'Hof', 'boden': 'kies', 'x': 0, 'y': 8, 'b': 8, 'h': 3},
    {'id': 'schuppen', 'name': 'Schuppen', 'boden': 'stein', 'x': 8, 'y': 8, 'b': 4, 'h': 3},
  ],
  'tueren': [
    {'von': 'kueche', 'nach': 'flur', 'art': 'vorhang'},
    {'von': 'salon', 'nach': 'flur', 'art': 'tuer'},
    {'von': 'kueche', 'nach': 'salon', 'art': 'offen'},
    {'von': 'flur', 'nach': 'zimmer', 'art': 'tuer'},
    {'von': 'flur', 'nach': 'bad', 'art': 'schwelle'},
    {'von': 'salon', 'nach': 'hof', 'art': 'glas'},
    {'von': 'flur', 'nach': 'hof', 'art': 'tuer'},
    {'von': 'hof', 'nach': 'schuppen', 'art': 'gitter'},
  ],
  'weg': ['bad', 'flur', 'kueche', 'salon', 'hof', 'schuppen'],
  'gang': {'takt': 0.6, 'hinkt': true},
  'unterwegs': [
    {'bei': 2, 'klang': 'muenze', 'text': 'etwas klimpert'},
  ],
  'frage': 'Was weißt du jetzt über ihn?',
  'antworten': [
    {'text': 'Er zieht ein Bein nach.', 'richtig': true},
    {'text': 'Er geht am Stock.', 'warum': 'Einen Stock hätte man gehört.'},
    {'text': 'Er war zum ersten Mal hier.', 'warum': 'Er ging im Dunkeln, ohne anzustoßen.'},
  ],
  'notizen': ['Die Schwelle zum Bad knarrt immer.'],
};
