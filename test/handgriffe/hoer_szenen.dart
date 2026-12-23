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
