/// Beispielszenen für Tests und Bildwerkstatt, zugleich Vorlage für das Format.
library;

/// Ein Arbeitszimmer: Papiere wegschieben, UV-Licht, Lupe.
const schreibtischSzene = <String, Object?>{
  'handgriff': 'nahaufnahme',
  'titel': 'Der Schreibtisch',
  'auftrag': 'Jemand hat hier gesucht. Finde, was er übersehen hat.',
  'grund': 'schreibtisch',
  'funde': [
    {'id': 'halbes_blatt', 'was': 'halbblatt', 'x': 34, 'y': 40, 'gross': 1.3, 'name': 'Ein halbes Blatt', 'text': 'Unten ist es sauber abgeschnitten. Wer schneidet einen Brief entzwei?'},
    {'id': 'haar', 'was': 'haar', 'x': 74, 'y': 22, 'gross': 0.5, 'sicht': 'lupe', 'name': 'Ein rotblondes Haar', 'text': 'Es klebt am Rand der Lederauflage.'},
    {'id': 'fingerabdruck', 'was': 'fingerabdruck', 'x': 72, 'y': 74, 'gross': 1.5, 'sicht': 'uv', 'name': 'Ein abgewischter Abdruck', 'text': 'Hier hat jemand gründlich geputzt. Nicht gründlich genug.'},
    {'id': 'siegel', 'was': 'siegel', 'x': 24, 'y': 80, 'noetig': false, 'name': 'Ein Stück Siegellack', 'text': 'Noch weich an der Unterseite.'},
  ],
  'dinge': [
    {'was': 'papiere', 'lose': true, 'ueber': 'halbes_blatt', 'dreh': 8, 'gross': 1.15},
    {'was': 'taschentuch', 'lose': true, 'ueber': 'siegel', 'gross': 0.9},
    {'was': 'tintenfass', 'x': 86, 'y': 8, 'text': 'Die Tinte ist noch feucht.'},
    {'was': 'fuellfeder', 'x': 58, 'y': 7, 'dreh': -14},
    {'was': 'buch', 'x': 84, 'y': 48, 'dreh': 5, 'text': 'Ein Kassenbuch. Die letzten Seiten sind leer.'},
    {'was': 'brille', 'x': 44, 'y': 64, 'dreh': 12, 'text': 'Eine Lesebrille.'},
    {'was': 'tassenrand', 'x': 55, 'y': 88},
  ],
};

/// Nachts im Garten: nur die Lampe, Abdrücke im Streiflicht.
const gartenSzene = <String, Object?>{
  'handgriff': 'nahaufnahme',
  'titel': 'Das Beet unter dem Fenster',
  'auftrag': 'Es ist stockdunkel. Leuchte flach über den Boden.',
  'grund': 'erde',
  'licht': 'dunkel',
  'funde': [
    {'id': 'schuh', 'was': 'schuhabdruck', 'x': 66, 'y': 34, 'gross': 1.6, 'dreh': 18, 'sicht': 'lampe', 'name': 'Ein Schuhabdruck', 'text': 'Tief eingedrückt. Hier stand jemand lange still.'},
    {'id': 'knopf', 'was': 'knopf', 'x': 30, 'y': 66, 'gross': 1.4, 'name': 'Ein Hornknopf', 'text': 'Ein Faden hängt noch daran.'},
    {'id': 'fetzen', 'was': 'stofffetzen', 'x': 78, 'y': 78, 'gross': 1.3, 'name': 'Ein Fetzen Stoff', 'text': 'Am Rosendorn hängen geblieben.'},
  ],
  'dinge': [
    {'was': 'laub', 'lose': true, 'ueber': 'knopf'},
    {'was': 'laub', 'lose': true, 'x': 76, 'y': 58, 'gross': 0.9},
    {'was': 'zweig', 'x': 40, 'y': 20, 'gross': 1.3},
  ],
  'streu': ['blatt', 'ahornblatt', 'kiesel', 'zweig'],
  'menge': 14,
};

/// Eine Grabung: Sand wegpinseln.
const grabungSzene = <String, Object?>{
  'handgriff': 'nahaufnahme',
  'titel': 'Planquadrat sieben',
  'auftrag': 'Pinsle vorsichtig frei, was der Sand verdeckt.',
  'grund': 'erde',
  'rahmen': 'grube',
  'belag': 'sand',
  'funde': [
    {'id': 'papyrus', 'was': 'papyrus', 'x': 34, 'y': 34, 'gross': 1.5, 'sicht': 'pinsel', 'name': 'Ein Stück Papyrus', 'text': 'Ein Zeichen ist rot.'},
    {'id': 'skarabaeus', 'was': 'skarabaeus', 'x': 70, 'y': 60, 'gross': 1.4, 'sicht': 'pinsel', 'name': 'Ein Skarabäus', 'text': 'Auf der Unterseite fehlt der Staub. Er liegt erst seit gestern hier.'},
    {'id': 'scherbe', 'was': 'tonscherbe', 'x': 30, 'y': 74, 'gross': 1.4, 'sicht': 'pinsel', 'name': 'Eine Scherbe', 'text': 'Sie passt zum Krug im Zelt.'},
  ],
};

/// Ein zerrissener Brief aus dem Papierkorb, zwei fremde Schnipsel dazwischen.
const briefSzene = <String, Object?>{
  'handgriff': 'brief',
  'id': 'brief_ganz',
  'titel': 'Aus dem Papierkorb',
  'auftrag': 'Jemand hat diesen Brief zerrissen. Leg ihn wieder zusammen.',
  'grund': 'schreibtisch',
  'teile': 9,
  'fremd': 2,
  'schrift': 'hand',
  'kopf': 'Montag, spät',
  'text': 'Liebe Adele,\n\nich habe es mir anders überlegt. Komm nicht zum Ball, komm an die Gartenpforte. Um halb elf, wenn alle bei der Musik sind.\n\nBring den kleinen Schlüssel mit. Er weiß nicht, dass du ihn hast, und das soll so bleiben.\n\nVerbrenne diesen Brief.',
  'gruss': 'Dein K.',
  'stellen': [
    {'id': 'gartenpforte', 'worte': 'komm an die Gartenpforte', 'name': 'Die Gartenpforte', 'text': 'Die beiden waren also verabredet, und zwar nicht im Ballsaal.'},
    {'id': 'schluessel', 'worte': 'Bring den kleinen Schlüssel mit', 'name': 'Der kleine Schlüssel', 'text': 'Adele hatte einen Schlüssel, von dem niemand wissen sollte.'},
  ],
};

/// Die linke Hälfte eines sauber zerschnittenen Blatts, mit Maschine geschrieben.
const haelfteSzene = <String, Object?>{
  'handgriff': 'brief',
  'id': 'halbe_nachricht',
  'titel': 'Die eine Hälfte',
  'auftrag': 'Vier Streifen, sauber geschnitten. Was stand hier?',
  'ende': 'Die rechte Hälfte fehlt. Jemand hat sie mitgenommen.',
  'grund': 'samt',
  'teile': 4,
  'rand': 'geschnitten',
  'haelfte': 'links',
  'format': 'quer',
  'schrift': 'maschine',
  'text': 'WER BEIDE HÄLFTEN HAT, DER KENNT DEN NAMEN.\nSUCHE DEN VOGEL MIT DER SCHERE.\nER SITZT, WO DIE ZEIT STEHEN BLEIBT.',
  'zier': [
    {'was': 'siegel', 'x': 18, 'y': 84, 'gross': 0.8},
  ],
};

/// Ein Glas mit einem klaren und einem verwischten Abdruck, fünf Karten in der Kartei.
const glasSzene = <String, Object?>{
  'handgriff': 'abdruck',
  'titel': 'Das zweite Glas',
  'auftrag': 'Ein Glas zu viel auf dem Tisch. Wer hat daraus getrunken?',
  'ende': 'Das zweite Glas gehört also dem Gärtner. Er sagte, er sei nie im Haus gewesen.',
  'ding': 'trinkglas',
  'grund': 'samt',
  'abdruecke': [
    {'id': 'daumen', 'x': 36, 'y': 46, 'dreh': -18, 'person': 'gaertner', 'name': 'Daumen, linke Seite', 'text': 'Der Abdruck passt in jedem Punkt.'},
    {'id': 'rutscher', 'x': 66, 'y': 62, 'dreh': 24, 'person': 'koechin', 'verwischt': true},
  ],
  'kartei': [
    {'id': 'koechin', 'name': 'Martha Kern', 'text': 'Köchin'},
    {'id': 'neffe', 'name': 'Emil Vogt', 'text': 'Neffe'},
    {'id': 'gaertner', 'name': 'Anton Raab', 'text': 'Gärtner'},
    {'id': 'aerztin', 'name': 'Dr. Lore Hahn', 'text': 'Ärztin'},
    {'id': 'pfarrer', 'name': 'Josef Lind', 'text': 'Pfarrer'},
  ],
};

/// Drei Augenblicke in der Halle und im Salon von Ravensmoor.
const hallenSzene = <String, Object?>{
  'handgriff': 'tathergang',
  'id': 'halle_geklaert',
  'titel': 'Zehn Minuten in der Halle',
  'auftrag': 'Stell nach, wer wann wo stand.',
  'ende': 'Tilly war um zehn vor neun allein an der Standuhr. Sie hat gesehen, wer aus dem Salon kam.',
  'figuren': ['butler', 'zofe', 'witwe'],
  'tuer': 'vor_dem_portal',
  'plaetze': [
    {'id': 'garderobe', 'ort': 'an_der_garderobe', 'name': 'Garderobe'},
    {'id': 'uhr', 'ort': 'an_der_standuhr', 'name': 'Standuhr'},
    {'id': 'treppe', 'ort': 'am_treppenaufgang', 'name': 'Treppe'},
    {'id': 'kamin', 'ort': 'am_salonkamin', 'name': 'Kamin'},
    {'id': 'karten', 'ort': 'am_kartentisch', 'name': 'Kartentisch'},
  ],
  'aussagen': [
    'Pell: „Um zwanzig vor neun nahm ich Lady Constance an der Garderobe den Mantel ab.“',
    'Lady Constance: „Danach saß ich am Kamin, bis der Gong schlug.“',
    'Tilly: „Die Standuhr habe ich aufgezogen, als Pell schon oben an der Treppe war.“',
  ],
  'momente': [
    {'zeit': '20:40', 'text': 'Der letzte Gast kommt an.', 'loesung': {'butler': 'garderobe', 'witwe': 'garderobe', 'zofe': '-'}, 'einwaende': {'zofe': 'Tilly half da noch in der Küche. Mrs Hobbs hat es bestätigt.'}},
    {'zeit': '20:45', 'text': 'Im Salon wird Tee gereicht.', 'loesung': {'butler': 'treppe', 'witwe': 'kamin', 'zofe': 'uhr'}},
    {'zeit': '20:50', 'text': 'Der Gong schlägt.', 'loesung': {'witwe': 'kamin', 'zofe': 'uhr', 'butler': '-'}},
  ],
};

/// Die Tür zum Weinkeller, vier Stifte.
const schlossSzene = <String, Object?>{
  'handgriff': 'dietrich',
  'id': 'kammer_offen',
  'titel': 'Die Kammer unter der Treppe',
  'auftrag': 'Öffne das Schloss mit Haken und Spanner.',
  'ende': 'Das Schloss gibt nach. Dahinter riecht es nach Bohnerwachs und altem Papier.',
  'stifte': 5,
};

/// Ein Wandtresor, den man nach Gehör öffnet.
const tresorSzene = <String, Object?>{
  'handgriff': 'tresor',
  'id': 'tresor_offen',
  'titel': 'Der Tresor hinter dem Bild',
  'auftrag': 'Lausch am Rad und öffne die Tür.',
  'ende': 'Im Tresor liegen ein Bündel Briefe und ein Schlüssel, den niemand vermisst hat.',
  'folge': [72, 18, 45],
  'notizen': ['Der Vormieter hat das Rad immer zuerst nach rechts gedreht.'],
  'inhalt': [
    {'was': 'brief', 'x': 38, 'y': 44, 'dreh': -12, 'gross': 1.2},
    {'was': 'umschlag', 'x': 60, 'y': 56, 'dreh': 9},
    {'was': 'schluessel', 'x': 48, 'y': 70, 'dreh': 30},
  ],
};

/// Zettel in die richtige Reihenfolge hängen.
const reiheSzene = <String, Object?>{
  'handgriff': 'reihe',
  'id': 'abend_im_gasthof',
  'titel': 'Der Abend im Gasthof',
  'text': ['Vier Leute erzählen vom selben Abend. Jeder kennt nur ein Stück. In welcher Reihenfolge geschah es?'],
  'teile': [
    'Der Koch stellt die Suppe warm und schließt die Küche ab.',
    'Im Gang fällt die Lampe aus.',
    'Jemand rüttelt an der Küchentür.',
    'Der Hund schlägt an, aber nur ein einziges Mal.',
    'Um halb zwölf steht die Küchentür offen, und die Suppe ist kalt.',
  ],
};

/// Fäden zwischen Karten, mit Hinweisen zum Durchstreichen.
const faedenSzene = <String, Object?>{
  'handgriff': 'faeden',
  'id': 'vier_zimmer',
  'titel': 'Vier Zimmer, vier Gäste',
  'text': ['Wer wohnt wo? Die Wirtin hat das Gästebuch verloren, aber sie erinnert sich an einiges.'],
  'links': ['Die Pianistin', 'Der Vertreter für Knöpfe', 'Der pensionierte Lotse', 'Die Schwester des Wirts'],
  'rechts': ['Zimmer eins, mit dem Balkon', 'Zimmer zwei, neben der Treppe', 'Zimmer drei, das nie jemand will', 'Die Kammer unter dem Dach'],
  'hinweise': ['Wer Klavier spielt, bekommt immer das Zimmer mit dem Balkon.', 'Der Lotse will von niemandem etwas geschenkt und nimmt, was keiner will.', 'Die Familie schläft oben.'],
};

/// Zwei von fünf Aussagen stimmen.
const stempelSzene = <String, Object?>{
  'handgriff': 'stempel',
  'id': 'nasser_mantel',
  'titel': 'Der nasse Mantel',
  'text': ['An der Garderobe hängt ein Mantel. Die Schultern sind nass, der Saum ist trocken. In der Tasche steckt eine Fahrkarte von heute früh. Was ist damit bewiesen?'],
  'optionen': [
    'Der Mantel war heute im Regen.',
    'Sein Besitzer ist durch eine Pfütze gelaufen.',
    'Jemand hat heute früh eine Fahrkarte gekauft.',
    'Der Besitzer ist mit dem Zug gekommen.',
    'Der Mantel gehört dem Lotsen.',
  ],
  'loesung': [0, 2],
};

/// Vier Rädchen mit Buchstaben, erst Hilfen, dann hilft der Tipp selbst.
const zahlenschlossSzene = <String, Object?>{
  'handgriff': 'zahlenschloss',
  'id': 'kassette',
  'titel': 'Die kleine Kassette',
  'text': ['Vier Rädchen, blank gegriffen. Auf dem Deckel klebt ein Zettel: So viele Tage hat ein Jahr, und davor eine Null.'],
  'hilfen': ['Ein gewöhnliches Jahr, kein Schaltjahr.', 'Null, drei, sechs, fünf.'],
  'loesung': '0365',
};

/// Ein Satz, um fünf Buchstaben verschoben.
const scheibeSzene = <String, Object?>{
  'handgriff': 'scheibe',
  'id': 'zettel_im_schuh',
  'titel': 'Der Zettel im Schuh',
  'text': ['Zwei Scheiben aus Pappe, eine Musterklammer und ein Satz, den niemand lesen soll.'],
  'schluessel': 5,
  'klartext': 'DER SCHLUESSEL LIEGT UNTER DER DRITTEN STUFE',
};

const sterneSzene = <String, Object?>{
  'handgriff': 'sterne',
  'id': 'wo_ist_sueden',
  'titel': 'Wo ist Süden?',
  'auftrag': 'Das Schiff treibt. Der Himmel nicht.',
  'nord': 135,
  'schritte': [
    {'bild': 'wagen', 'name': 'Großer Wagen', 'text': 'Vier Räder, eine Deichsel, kein Fahrer.'},
    {'pol': true, 'name': 'Polarstern', 'text': 'Da ist er. Kleiner, als alle sagen.'},
    {'richtung': 'sued', 'name': 'Süden', 'text': 'Süden liegt hinten links.', 'warum': 'Dort liegt es nicht.'},
    {'bild': 'schwan', 'name': 'Schwan', 'text': ''},
    {'bild': 'kassiopeia', 'name': 'Kassiopeia', 'text': ''},
  ],
};

const magnetSzene = <String, Object?>{
  'handgriff': 'magnet',
  'id': 'im_see_angeln',
  'titel': 'Was hängt da unten?',
  'auftrag': 'Tilda leiht dir ihren Magneten.',
  'funde': [
    {'id': 'glas', 'was': 'einmachglas', 'x': 68, 'tief': 58, 'schwer': 2, 'muss': true, 'text': 'Kein Kompott. Etwas aus Messing.'},
    {'id': 'loeffel', 'was': 'loeffel', 'x': 24, 'tief': 95, 'schwer': 1, 'text': 'Ein Löffel. Er vermisst seit Jahren eine Suppe.'},
    {'id': 'glocke', 'was': 'glocke', 'x': 45, 'tief': 95, 'schwer': 3, 'text': 'Eine Glocke.'},
    {'id': 'bund', 'was': 'schluesselbund', 'x': 84, 'tief': 95, 'schwer': 1, 'muss': true, 'text': 'Drei Schlüssel für drei fremde Türen.'},
  ],
};

const blickeSzene = <String, Object?>{
  'handgriff': 'blicke',
  'id': 'wohin_sie_schauen',
  'titel': 'Wohin sie schauen',
  'auftrag': 'Neun Leute, neun Blicke. Worüber lachen sie?',
  'tafel': 'Alle lachen über',
  'blicke': [
    {'id': 'vater', 'name': 'Vater Haferkamp', 'text': 'Er hält sich den Bauch.'},
    {'id': 'edda', 'name': 'Edda', 'text': ''},
    {'id': 'vetter', 'name': 'Vetter Kuno', 'text': ''},
    {'id': 'oma', 'name': 'Oma Lotte', 'text': ''},
    {'id': 'renate', 'name': 'Renate', 'text': ''},
    {'id': 'gisbert', 'name': 'Gisbert', 'text': 'Er schaut nicht mit. Er schaut Renate an.'},
    {'id': 'schorsch', 'name': 'Schorsch', 'text': ''},
    {'id': 'kind', 'name': 'Klärchen', 'text': ''},
    {'id': 'tante', 'name': 'Tante Trude', 'text': ''},
  ],
};

const randSzene = <String, Object?>{
  'handgriff': 'blicke',
  'id': 'der_rand',
  'rand': true,
  'titel': 'Vierzig Zentimeter',
  'auftrag': 'Seit dreiundvierzig Jahren aufgerollt.',
  'tafel': 'Alle lachen über',
  'tafel_rest': 'den Hund hinter Ansgar.',
  'ausgerollt': 'Eine Girlande, ein Gesicht, eine Karte. Und ganz unten ein Hund.',
};

/// Ein Quittungsblock, das oberste Blatt ist leer.
const schraffurSzene = <String, Object?>{
  'handgriff': 'schraffur',
  'id': 'block',
  'titel': 'Der Quittungsblock',
  'auftrag': 'Reib mit dem Bleistift über das leere Blatt.',
  'text': 'Miete Gewölbekeller\nein Abend\nBetrag: 0 Euro\nBitte abheften und\nnicht darüber reden.',
  'gruss': 'Schneider',
  'stellen': [
    {'id': 'null', 'worte': '0 Euro', 'name': 'Null Euro', 'text': 'Eine Null, so rund und groß, als hätte er dabei gelächelt.'},
    {'id': 'reden', 'worte': 'nicht darüber reden', 'name': 'Nicht darüber reden', 'text': 'Das hat er zweimal unterstrichen.', 'noetig': false},
  ],
};

/// Links am Schminkspiegel, oben ist es schon dunkel.
const birnenSzene = <String, Object?>{
  'handgriff': 'gluehbirnen',
  'id': 'birnen',
  'titel': 'Sechs Birnen links',
  'auftrag': 'Links herum. Lass dir Zeit.',
  'seite': 'links',
  'dunkel': ['oben'],
};

const kerzenSzene = <String, Object?>{
  'handgriff': 'wunderkerzen',
  'id': 'kerzen',
  'titel': 'Von Hand zu Hand',
  'auftrag': 'Ein einziges Streichholz.',
  'paare': [
    {'a': 'wenk', 'b': 'enzo', 'text': 'Null.'},
    {'a': 'nothnagel', 'b': 'burgwart', 'text': 'Eins.'},
    {'a': 'habicht', 'b': 'sommerfeld', 'text': 'Zwei.'},
    {'a': 'rosi', 'b': 'can', 'text': 'Drei.'},
    {'a': 'yilmaz', 'b': 'kubin', 'text': 'Vier.'},
    {'a': 'tine', 'b': 'petersen', 'text': 'Fünf.'},
    {'a': 'swantje', 'b': 'frank', 'text': 'Sechs.'},
    {'a': 'marlies', 'b': 'hedda', 'text': ''},
  ],
};

const taktSzene = <String, Object?>{
  'handgriff': 'takt',
  'id': 'takt',
  'titel': 'Alle zusammen',
  'auftrag': 'Klopf im Takt der Uhr.',
  'von': 9,
  'zaehler': [
    {'bild': 'tuer', 'zahl': 9, 'text': 'Das Foyer hört auf dich.', 'raus': 'Das Foyer ist sich nicht mehr sicher.'},
    {'bild': 'fenster', 'zahl': 8, 'text': 'Die Stadt auch.'},
    {'bild': 'lautsprecher', 'zahl': 6, 'text': 'Station drei auch.'},
  ],
};

/// Unter einem Klumpen liegt ein Fingerhut, ein Schild steckt schief in der Erde, eine Wurzel darf man übersehen.
const giessSzene = <String, Object?>{
  'handgriff': 'giessen',
  'id': 'giessen',
  'titel': 'Was das Wasser freispült',
  'auftrag': 'Das Wasser steht erst, dann sinkt es.',
  'funde': [
    {'id': 'hut', 'was': 'fingerhut', 'x': 66, 'y': 62, 'gross': 0.8, 'farbe': 'C0282D', 'klumpen': true, 'titel': 'Etwas Rotes', 'text': 'Klein, rund und hohl.'},
    {'id': 'schild', 'was': 'pflanzschild', 'x': 22, 'y': 56, 'gross': 0.7, 'schief': true, 'titel': 'Das schiefe Schild', 'text': 'Mag morgens Sonne.'},
    {'id': 'wurzel', 'was': 'faden', 'x': 84, 'y': 36, 'gross': 0.7, 'noetig': false, 'titel': 'Eine neue Wurzel', 'text': 'Weiß und dünn wie ein Haar.'},
  ],
  'ende': 'Die Blätter heben sich.',
};

const schleifSzene = <String, Object?>{
  'handgriff': 'schleifen',
  'id': 'schleifen',
  'titel': 'Falsch herum',
  'auftrag': 'Quer an den Stein.',
  'wechsel': 'Jetzt die andere.',
};

const schnittSzene = <String, Object?>{
  'handgriff': 'aufschneiden',
  'id': 'schnitt',
  'titel': 'Aufmachen',
  'auftrag': 'Ganz langsam, an der Kante.',
  'was': 'lavendel',
  'text': 'Für Walter.',
  'ende': 'Es riecht nach Lavendel.',
};

/// Drei Gäste im Kreis, einer steht nur auf der Liste.
const kuhSzene = <String, Object?>{
  'handgriff': 'blindekuh',
  'id': 'kuh',
  'titel': 'Generalprobe',
  'gaeste': [
    {'id': 'baran', 'text': 'Bumm, tss', 'klang': 'regung_summen', 'zeilen': ['Bumm, tss, bumm. Es kommt aus zwei großen Kopfhörern.', 'Die Finger trommeln auf deiner Handfläche einfach weiter.', 'Ein Kabel, zweimal um den Ellenbogen gewickelt.'], 'pech': '„Ich? Nein! Aber der Rhythmus stimmt!“', 'antwort': 'Nicht an die Kopfhörer! Die waren teurer als mein Bett.'},
    {'id': 'olli', 'text': 'Knarz', 'klang': 'regung_stuhl', 'zeilen': ['Jemand atmet, sehr weit über deinem Kopf.', 'Zwei riesige Hände. Sie halten so still, als könnten sie etwas kaputt machen.', 'Eine Weste mit vielen Taschen.'], 'pech': '', 'antwort': 'Tut mir leid. Ich habe versucht, klein zu sein.'},
    {'id': 'enes', 'text': 'Klirr', 'klang': 'regung_glas', 'zeilen': ['Ein Löffel klingelt leise in einem Glas.', 'In der einen Hand ein Teeglas. Es ist noch voll.', 'Eine Schürze.'], 'pech': '', 'antwort': 'Kein Tropfen daneben! Trink erst mal einen Schluck.'},
  ],
  'auch': ['tim'],
};

const geboteSzene = <String, Object?>{
  'handgriff': 'gebote',
  'id': 'wer_bietet',
  'titel': 'Zum Ersten, zum Zweiten',
  'auftrag': 'Wer bietet, schaut den Hammer an.',
  'start': 400,
  'leute': ['nachtweih', 'zobel', 'edda', 'siebenhaar', 'fatma', 'renate', 'gisbert', 'milo'],
  'gebote': [
    {
      'wer': 'zobel',
      'geste': 'karte',
      'preis': 450,
      'text': 'Vierhundertfünfzig, ganz hinten.',
      'schauen': ['renate'],
      'nebenbei': [
        {'wer': 'edda', 'geste': 'faecher'},
        {'wer': 'milo', 'geste': 'winken'},
        {'wer': 'nachtweih', 'geste': 'strecken'},
      ],
    },
    {
      'wer': 'siebenhaar',
      'geste': 'buch',
      'preis': 600,
      'text': '',
      'schauen': <String>[],
      'nebenbei': [
        {'wer': 'gisbert', 'geste': 'nase'},
        {'wer': 'zobel', 'geste': 'niesen'},
        {'wer': 'fatma', 'geste': 'karte'},
      ],
    },
    {
      'wer': 'bild',
      'geste': 'finger',
      'preis': 650,
      'text': '',
      'schauen': <String>[],
      'nebenbei': [
        {'wer': 'edda', 'geste': 'faecher'},
        {'wer': 'nachtweih', 'geste': 'niesen'},
        {'wer': 'milo', 'geste': 'winken'},
      ],
    },
  ],
  'proteste': [
    {'wer': 'edda', 'text': 'Mir ist nur warm.'},
  ],
};

/// Die letzten fünf Fuhren einer Nacht. Die ersten vier zwingen die fünfte dorthin, wo keiner nachsieht.
const rohrpostSzene = <String, Object?>{
  'handgriff': 'rohrpost',
  'id': 'die_letzten_fuenf',
  'titel': 'Die letzten fünf Fuhren',
  'auftrag': 'Stell die Weichen wie in jener Nacht.',
  'weichen': [
    {'id': 'w1', 'x': 50, 'y': 90, 'links': 'w2', 'rechts': 'w3', 'steht': 'rechts'},
    {'id': 'w2', 'x': 26, 'y': 75, 'links': 'w4', 'rechts': 'schwester', 'steht': 'rechts'},
    {'id': 'w3', 'x': 77, 'y': 77, 'links': 'w5', 'rechts': 'w6'},
    {'id': 'w4', 'x': 18, 'y': 50, 'links': 'kueche', 'rechts': 'klavier', 'steht': 'rechts'},
    {'id': 'w5', 'x': 64, 'y': 59, 'links': 'schwester', 'rechts': 'klavier', 'rechts_ueber': [[73, 59], [73, 29], [33, 29]]},
    {'id': 'w6', 'x': 87, 'y': 50, 'links': 'pforte', 'rechts': 'hoehe'},
  ],
  'stationen': [
    {'id': 'kueche', 'x': 8, 'y': 26, 'name': 'Teeküche'},
    {'id': 'klavier', 'x': 33, 'y': 14, 'name': 'Klavier', 'still': true},
    {'id': 'schwester', 'x': 50, 'y': 48, 'name': 'Schwestern'},
    {'id': 'pforte', 'x': 81, 'y': 32, 'name': 'Pforte'},
    {'id': 'hoehe', 'x': 94, 'y': 14, 'name': 'Tannenhöhe'},
  ],
  'buechsen': [
    {'nach': 'kueche', 'name': 'Leere Kanne', 'text': 'Klack. Jemand sagt danke.'},
    {'nach': 'hoehe', 'name': 'Ein Wort', 'text': 'Klack, ganz weit oben.'},
    {'nach': 'schwester', 'name': 'Handtücher', 'text': 'Klack. Warm.'},
    {'nach': 'schwester', 'name': 'Handtücher', 'text': 'Klack. Noch wärmer.'},
    {'nach': 'klavier', 'name': 'Ein halbes Blatt', 'text': 'Kein Klack. Aber irgendwo klirrt ein Ton.', 'offen': true},
  ],
};

/// Eine Frage ist gestellt. Jetzt hilft nur noch, nichts zu sagen.
const sesselSzene = <String, Object?>{
  'handgriff': 'stille',
  'bild': 'sessel',
  'titel': 'Und jetzt still sein',
  'auftrag': 'Du hast gefragt. Mehr kannst du nicht tun.',
  'schreck': '„Zu früh“, sagt sie zum Fenster.',
  'momente': [
    {'text': 'Sie sieht zum Mast.', 'knopf': 'Etwas Nettes sagen'},
    {'text': 'Sie nimmt die Brille ab und setzt sie wieder auf.', 'knopf': 'Husten'},
    {'text': 'Im Heizkörper tickt es.', 'knopf': 'Die Frage erklären'},
    {'text': 'Sie atmet ein.', 'knopf': 'Ihren Satz beenden'},
  ],
};

/// Eine Nummer, die jemand lieber umschrieben hat.
const waehlSzene = <String, Object?>{
  'handgriff': 'waehlscheibe',
  'id': 'waehlscheibe',
  'titel': 'Die Nummer vom Schloss',
  'auftrag': 'Lies den Zettel und wähl.',
  'nummer': '2410',
  'farbe': 'grau',
  'zettel': ['Zwei Türme, vier Ecken,', 'ein Herr, null Geduld.'],
  'falsch': ['Der Zahnarzt.', 'Die Zeitansage.'],
};

/// Fünf Schritte einer Probe.
const chemieSzene = <String, Object?>{
  'handgriff': 'chemie',
  'id': 'probe',
  'titel': 'Die Probe',
  'auftrag': 'Mach die Probe.',
  'schritte': [
    {'id': 'tee', 'text': 'Tee hinein.'},
    {'id': 'flamme', 'text': 'Wärmen.', 'frueh': 'Leer wird es nur schwarz.'},
    {'id': 'tropfen', 'text': 'Ein Tropfen.', 'frueh': 'Erst warm.'},
    {'id': 'zaehlen', 'text': 'Zählen.', 'gut': 'Zwanzig.'},
    {'id': 'papier', 'text': 'Eintauchen.', 'frueh': 'Zuletzt.'},
  ],
  'rufe': [
    {'id': 'zuviel', 'text': 'Zwei!'},
    {'id': 'eile', 'text': 'Langsam.'},
  ],
};

/// Drei Maschinen, je eine Anleitung.
const notstromSzene = <String, Object?>{
  'handgriff': 'maschine',
  'bild': 'notstrom',
  'id': 'notstrom',
  'titel': 'Notstrom',
  'auftrag': 'Bring das Aggregat in Gang.',
  'anfang': 'Es ist dunkel.',
  'schritte': [
    {'id': 'hahn', 'art': 'drehen', 'mal': 2, 'text': 'Hahn auf.'},
    {'id': 'klappe', 'text': 'Klappe auf.', 'frueh': 'Erst trinken.'},
    {'id': 'kurbel', 'art': 'kurbeln', 'mal': 3, 'kraeftig': true, 'text': 'Dreimal.', 'gut': 'Er läuft.'},
    {'id': 'hebel', 'text': 'Hebel hoch.', 'frueh': 'Erst husten.'},
    {'id': 'zaehlen', 'teil': 'hebel', 'art': 'warten', 'sek': 5},
  ],
};
const seilbahnSzene = <String, Object?>{
  'handgriff': 'maschine',
  'bild': 'seilbahn',
  'id': 'seilbahn',
  'titel': 'Seilbahn',
  'auftrag': 'Hol die Gondel herunter.',
  'schritte': [
    {'id': 'riegel', 'text': 'Riegel lösen.'},
    {'id': 'glocke', 'art': 'laeuten', 'mal': 3, 'text': 'Dreimal läuten.'},
    {'id': 'antwort', 'teil': 'glocke', 'art': 'warten', 'sek': 6, 'text': 'Warten.'},
    {'id': 'auf', 'teil': 'bremse', 'langsam': true, 'text': 'Bremse auf.', 'frueh': 'Noch nicht.'},
    {'id': 'zu', 'teil': 'bremse', 'art': 'halten', 'nach': 0, 'bei': 112, 'text': 'Bremse zu.'},
  ],
  'rufe': [
    {'id': 'zukurz', 'text': 'Suppe.'},
    {'id': 'zuweit', 'text': 'Rums.'},
    {'id': 'ungeduld', 'text': 'Das Kreuzchen.'},
  ],
};
const aufzugSzene = <String, Object?>{
  'handgriff': 'maschine',
  'bild': 'aufzug',
  'id': 'aufzug',
  'titel': 'Aufzug',
  'auftrag': 'Kurbel jemanden nach oben.',
  'schritte': [
    {'id': 'kurbel', 'text': 'Kurbel einstecken.'},
    {'id': 'auf', 'teil': 'bremse', 'text': 'Bremse auf.', 'frueh': 'Erst die Kurbel.'},
    {'id': 'welle', 'art': 'kurbeln', 'mal': 10, 'text': 'Kurbeln.', 'gut': 'Halt!', 'frueh': 'Klemmt.'},
    {'id': 'zu', 'teil': 'bremse', 'nach': 0, 'text': 'Bremse zu.'},
    {'id': 'tuer', 'text': 'Tür auf.', 'frueh': 'Finger weg.'},
  ],
};

/// Handwerk: wischen, tragen, schrauben, klopfen, festhalten.
const uhrwerkSzene = <String, Object?>{
  'handgriff': 'handwerk',
  'bild': 'uhrwerk',
  'id': 'uhrwerk',
  'titel': 'Uhrwerk',
  'auftrag': 'Setz die Uhr zusammen.',
  'schritte': [
    {'id': 'mohn', 'teil': 'platte', 'art': 'wischen', 'text': 'Ausbürsten.'},
    {'id': 'federhaus', 'art': 'tragen', 'text': 'Federhaus.', 'frueh': 'Erst der Mohn.'},
    {'id': 'raeder', 'teil': 'rad1,rad2,rad3', 'art': 'tragen', 'langsam': true, 'text': 'Räder.'},
    {'id': 'unruh', 'art': 'tragen'},
    {'id': 'blatt', 'art': 'tragen', 'frueh': 'Das ist noch das Tablett.'},
    {'id': 'schrauben', 'teil': 'schraube1,schraube2', 'art': 'drehen', 'mal': 1},
    {'id': 'kurz', 'art': 'tragen'},
    {'id': 'lang', 'art': 'tragen'},
  ],
  'rufe': [
    {'id': 'uebrig', 'text': 'Keiner weiß, wohin.'},
    {'id': 'eile', 'text': 'Ruhige Hände.'},
  ],
};
const abfahrtSzene = <String, Object?>{
  'handgriff': 'maschine',
  'bild': 'abfahrt',
  'id': 'abfahrt',
  'titel': 'Abfahrt',
  'auftrag': 'Lass den Zug abfahren.',
  'gaeste': ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
  'schritte': [
    {'id': 'leute', 'teil': 'gast1,gast2,gast3,gast4,gast5,gast6,gast7,gast8', 'art': 'klopfen', 'mal': 1},
    {'id': 'gurt'},
    {'id': 'bremse', 'art': 'drehen', 'mal': 2},
    {'id': 'laterne', 'art': 'drehen', 'mal': 0.5},
    {'id': 'pfeife', 'art': 'druecken', 'sek': 2.4},
    {'id': 'boden', 'art': 'druecken', 'sek': 3},
  ],
};

/// Zwiebelbrot: schneiden, streuen, gießen, kneten, formen, zudecken.
const kochenSzene = <String, Object?>{
  'handgriff': 'kochen',
  'id': 'kochen',
  'titel': 'Zwiebelbrot',
  'auftrag': 'Back das Brot, bevor alle verhungern.',
  'gefaess': 'schuessel',
  'ort': 'zelt',
  'anfang': 'Alle sehen dir zu.',
  'schritte': [
    {'id': 'zwiebeln', 'tat': 'schneiden', 'anzahl': 3, 'name': 'Zwiebeln', 'text': 'Drei Zwiebeln.', 'gut': 'Alle weinen.'},
    {'id': 'mehl', 'tat': 'streuen', 'name': 'Mehl', 'text': 'Mehl und Wasser.', 'frueh': 'Noch kein Mehl.'},
    {'id': 'wasser', 'tat': 'giessen', 'mit': true, 'name': 'Wasser', 'text': 'Mehl und Wasser.'},
    {'id': 'kneten', 'tat': 'kneten', 'runden': 8, 'text': 'Kneten.', 'gut': 'Glatt.'},
    {'id': 'platte', 'tat': 'formen', 'anzahl': 8, 'name': 'Eisenplatte', 'text': 'Acht Fladen.', 'frueh': 'Noch keine Platte.'},
    {'id': 'deckel', 'tat': 'deckel', 'sek': 4, 'name': 'Deckel', 'text': 'Deckel darauf.', 'gut': 'Fertig.'},
  ],
  'rufe': [
    {'id': 'nachsehen', 'text': 'Finger weg.'},
    {'id': 'weint', 'text': 'Du siehst nichts.'},
  ],
};

/// Eine Taschenuhr von hinten, fünf Schritte bis zum leeren Gehäuse.
const taschenuhrSzene = <String, Object?>{
  'handgriff': 'taschenuhr',
  'id': 'taschenuhr',
  'titel': 'Eine Uhr aufmachen',
  'auftrag': 'Öffne die Uhr, ohne dass die Feder erschrickt.',
  'anfang': 'Sie tickt wieder.',
  'schritte': [
    {'id': 'krone', 'text': 'Die Krone herausziehen.', 'gut': 'Still.'},
    {'id': 'deckel', 'text': 'Den Deckel anheben.', 'gut': 'Klack.'},
    {'id': 'feder', 'text': 'Die Feder entspannen.', 'gut': 'Sie schläft.'},
    {'id': 'schrauben', 'text': 'Die Schrauben lösen.', 'gut': 'Alle drei.'},
    {'id': 'werk', 'text': 'Das Werk herausheben.', 'gut': 'Leer.'},
  ],
  'zufrueh': {'deckel': 'Sie tickt noch.', 'schrauben': 'Die Feder ist wach.', 'werk': 'Es hängt fest.', 'eile': 'Langsam.'},
};

/// Zwei Uhren im Dunkeln, die zweite liegt schief in der Hand.
const tastenSzene = <String, Object?>{
  'handgriff': 'tasten',
  'id': 'tasten',
  'titel': 'Wie spät ist es?',
  'auftrag': 'Lies die Uhr mit dem Daumen.',
  'uhren': [
    {'um': '9:30', 'dreh': 0, 'text': 'Halb zehn.'},
    {'um': '9:45', 'dreh': 130, 'vor': 'Noch einmal.', 'text': 'Viertel vor zehn.'},
  ],
};

/// Drei Rollen, und wer nicht herunterwill, wiegt achtundvierzig.
const waageSzene = <String, Object?>{
  'handgriff': 'waage',
  'id': 'waage',
  'titel': 'Eine wiegt zu viel',
  'auftrag': 'Wieg nach: Welche Rolle lügt?',
  'mit_wiegt': 48,
  'allein': 'Achtundvierzig.',
  'rollen': [
    {'id': 'eins', 'buch': 12, 'wiegt': 12, 'text': 'Eins.'},
    {'id': 'zwei', 'buch': 9, 'wiegt': 9, 'text': 'Zwei.'},
    {'id': 'drei', 'buch': 21, 'wiegt': 63, 'text': 'Drei.'},
  ],
};

/// Sechsmal dieselbe Wiese, und die Hecke wächst.
const bilderreiheSzene = <String, Object?>{
  'handgriff': 'bilderreihe',
  'id': 'bilderreihe',
  'titel': 'Die Hecke wächst',
  'auftrag': 'Häng die Fotos auf, das älteste zuerst.',
  'bild': 'fotos',
  'falsch': ['Die Hecke wird kleiner.'],
  'bilder': [
    {'id': 'loch', 'text': 'Ein Loch.'},
    {'id': 'turm', 'text': 'Ein Turm.'},
    {'id': 'kasse', 'text': 'Eine Kasse.'},
    {'id': 'bagger', 'text': 'Ein Bagger.'},
    {'id': 'band', 'text': 'Ein Band.'},
    {'id': 'jubel', 'text': 'Luftballons.'},
  ],
};

/// Fünf Geräusche in der Nacht, und eines davon ruft.
const hoerfolgeSzene = <String, Object?>{
  'handgriff': 'hoerfolge',
  'id': 'hoerfolge',
  'titel': 'Eine Minute im Dunkeln',
  'auftrag': 'Leg die Geräusche in die richtige Reihenfolge.',
  'bild': 'dunkel',
  'falsch': ['So herum erschrickt keiner.'],
  'bilder': [
    {'id': 'knall', 'text': 'Ein Knall.'},
    {'id': 'tuer', 'text': 'Eine Tür.'},
    {'id': 'ruf', 'ruf': 'Hab ich dich!', 'wer': 'burgwart', 'text': 'Eine Stimme.'},
    {'id': 'dosen', 'text': 'Dosen.'},
    {'id': 'ketten', 'text': 'Ketten.'},
  ],
};

/// Zweimal raten, fünf Karten.
const pantomimeSzene = <String, Object?>{
  'handgriff': 'pantomime',
  'id': 'pantomime',
  'titel': 'Poldi ohne Ton',
  'auftrag': 'Errate, was Poldi zeigt.',
  'wer': 'poldi',
  'ende': 'Er verbeugt sich.',
  'falsch': ['Nein.'],
  'runden': [
    {'id': 'tasse', 'gesten': 'trinken,ruehren,heiss', 'text': 'Er hat Durst.', 'gut': 'Eine Tasse.'},
    {'id': 'uhr', 'gesten': 'uhr,ohr,drehen', 'text': 'Er hat es eilig.', 'gut': 'Eine Uhr.'},
  ],
  'karten': [
    {'id': 'kerze', 'name': 'Kerze', 'falsch': 'Er pustet. Aber nur aus Höflichkeit.'},
    {'id': 'tasse', 'was': 'teetasse', 'name': 'Teetasse'},
    {'id': 'glocke', 'name': 'Glocke'},
    {'id': 'uhr', 'was': 'armbanduhr', 'name': 'Armbanduhr'},
    {'id': 'pinsel', 'name': 'Pinsel'},
  ],
};

/// Zwei Häufchen, im zweiten fehlt ein Zwei-Cent-Stück, und zwei Leute gehen vorbei.
const faustSzene = <String, Object?>{
  'handgriff': 'faust',
  'id': 'faust',
  'titel': 'Was war das?',
  'auftrag': 'Zieh an jedem Ding.',
  'loesung': 'gurt',
  'sekunden': 3,
  'staerke': 0.5,
  'danach': 'Breit, mit Fäden.',
  'dinge': [
    {'id': 'kordel', 'form': 'kordel', 'name': 'Kordel', 'text': 'Eine Schnur.', 'falsch': 'Zu rund.'},
    {'id': 'guertel', 'form': 'leder', 'name': 'Gürtel', 'text': 'Kühl.', 'falsch': 'Zu glatt.'},
    {'id': 'gurt', 'form': 'gurt', 'name': 'Gurt', 'text': 'Hm.'},
  ],
};

const dunkelgangSzene = <String, Object?>{
  'handgriff': 'dunkelgang',
  'id': 'dunkelgang',
  'titel': 'Zehn Schritte',
  'auftrag': 'Geh den Weg nach.',
  'stationen': [
    {'id': 'aufbruch', 'text': 'Geh hin.'},
    {'id': 'klappe', 'text': 'Es wird dunkel.'},
    {'id': 'stoss', 'text': 'Entschuldigung.'},
    {'id': 'licht', 'text': 'Kerzen.'},
    {'id': 'gurt', 'text': 'Halt!'},
    {'id': 'greifen', 'text': 'Das Nächstbeste.'},
    {'id': 'schluessel', 'text': 'Weg hier.'},
    {'id': 'brot', 'text': 'Eine Hand.'},
  ],
  'acht': 'Schritt acht.',
  'satz': 'Nicht anfassen.',
  'fort': 'Nur Luft.',
};

const augenSzene = <String, Object?>{
  'handgriff': 'augen',
  'id': 'augen',
  'titel': 'Was war am Abend noch da?',
  'ort': 'arbeitszimmer',
  'anfang': 'Schließ die Augen.',
  'dinge': [
    {'id': 'oeffner', 'wann': 'damals', 'text': 'Hier lag der Brieföffner.'},
    {'id': 'soldat', 'wann': 'damals', 'text': 'Hier stand einer.'},
    {'id': 'brief', 'wann': 'damals', 'text': 'Hier lag ein Bogen Papier.'},
    {'id': 'hirsch', 'text': 'Er ist noch da.'},
    {'id': 'soldaten', 'text': 'Zweiundzwanzig.'},
    {'id': 'feuer'},
    {'id': 'lampe'},
    {'id': 'tinte'},
    {'id': 'kassette'},
    {'id': 'buch'},
    {'id': 'kerzen'},
    {'id': 'siegellack'},
    {'id': 'fenster'},
  ],
};

const tanzSzene = <String, Object?>{
  'handgriff': 'tanz',
  'id': 'tanz',
  'titel': 'Eins, zwei, drei',
  'auftrag': 'Tritt auf den goldenen Schuh, wenn der Ring ihn erreicht.',
  'wer': 'tazio',
  'schuhe': 'stiefel',
  'anfang': 'Ich tanze vor.',
  'figuren': [
    {'id': 'schritt', 'titel': 'Der Schritt', 'bahn': 'gerade', 'schritte': ['r', 'l', '-', 'r', 'l', '-'], 'text': 'Zwei Schritte, eine Pause.', 'gut': 'Schön.', 'nochmal': 'Noch einmal.'},
    {'id': 'kreis', 'titel': 'Der Hüpfer', 'bahn': 'kreis', 'schritte': ['l', 'r', 'l', 'h', '-', 'v'], 'text': 'Und hier hüpft man.', 'gut': 'Da!', 'nochmal': 'Fast.'},
  ],
};

const statuenSzene = <String, Object?>{
  'handgriff': 'statuen',
  'id': 'statuen',
  'titel': 'Acht Statuen',
  'auftrag': 'Vier von ihnen können nicht stillstehen. Wer ist wer?',
  'wer': 'eusebio',
  'anfang': 'Ich ziehe sie auf, und dann bin ich auch eine.',
  'statuen': [
    {'id': 'bettina', 'name': 'Bettina', 'irrtum': 'Ich bin es nur.'},
    {'id': 'nico', 'name': 'Nico', 'art': 'knistert', 'merkmal': 'knistert beim Atmen', 'gut': 'Das ist nur die Luft!', 'irrtum': 'Ich? Ich stehe doch!'},
    {'id': 'oreste', 'name': 'Oreste', 'irrtum': 'Ich ruhe.'},
    {'id': 'tazio', 'name': 'Tazio', 'art': 'wippt', 'merkmal': 'hört nie auf zu zählen', 'gut': 'Der Fuß war es, nicht ich.', 'irrtum': 'Unerhört!'},
    {'id': 'ginevra', 'name': 'Ginevra', 'art': 'kichert', 'merkmal': 'denkt immer an etwas Lustiges', 'gut': 'Entschuldigung!', 'irrtum': 'Falsch! Aber schön.'},
    {'id': 'eusebio', 'name': 'Eusebio', 'irrtum': 'Ich melde mich.'},
    {'id': 'fiammetta', 'name': 'Fiammetta', 'art': 'niest', 'merkmal': 'hat Gips in der Nase', 'gut': 'Hatschi! Ja, ich!', 'irrtum': 'Nein!'},
    {'id': 'aurora', 'name': 'Aurora', 'irrtum': 'Ich übe Schweigen, mein Schatz.'},
  ],
  'ende': 'Vier von acht.',
};

const zurufSzene = <String, Object?>{
  'handgriff': 'zuruf',
  'id': 'zuruf',
  'titel': 'Über das Wasser',
  'auftrag': 'Ruf hinüber, was ankommt.',
  'drueben': 'grimani',
  'anfang': 'Hinter dem Wasser stehen drei mit einer Laterne.',
  'verweht': 'Was? Der Wind redet dazwischen!',
  'rufe': [
    {
      'id': 'was',
      'frage': 'Was ist geschehen?',
      'antwort': 'Der Graf? Tot?!',
      'worte': [
        {'id': 'lebt', 'text': 'ER LEBT NICHT MEHR', 'echo': 'Er liebt Nichte mehr?'},
        {'id': 'graf', 'text': 'GRAF TOT', 'richtig': true},
        {'id': 'verschieden', 'text': 'VERSCHIEDEN', 'echo': 'Verschieden? Wovon?'},
      ],
    },
    {
      'id': 'wo',
      'frage': 'Wo liegt er?',
      'antwort': 'Bei den Büchern!',
      'worte': [
        {'id': 'saal', 'text': 'BUCHSAAL', 'richtig': true},
        {'id': 'bibliothek', 'text': 'BIBLIOTHEK', 'echo': 'Bei der Apotheke?'},
        {'id': 'lesezimmer', 'text': 'LESEZIMMER', 'echo': 'Nebelzimmer?'},
      ],
    },
  ],
  'ende': 'Drüben setzt sich einer auf seinen Hut.',
};

const schwimmprobeSzene = <String, Object?>{
  'handgriff': 'schwimmprobe',
  'id': 'schwimmprobe',
  'titel': 'Sieben Westen',
  'auftrag': 'Steck die Korken so in die Weste, dass die Puppe aufrecht schwimmt.',
  'anfang': 'Im Bootshaus steht ein Zuber voll Wasser. Daneben hängt eine Puppe am Seil.',
  'wer': 'nico',
  'schief': 'Er liegt auf der Seite. So schläft man, so schwimmt man nicht.',
  'tief': 'Der Hut ist trocken. Die Nase nicht.',
  'sinkt': 'Er steht unten. Er sieht sich um.',
  'puppen': [
    {'art': 'kartoffel', 'name': 'Signor Patata', 'text': 'Das ist Signor Patata. Er hat Angst vor Wasser.', 'gut': 'Er schwimmt! Er lächelt sogar!', 'korken': 4},
    {'art': 'holz', 'name': 'Der Hauptmann', 'text': 'Der Hauptmann nimmt seinen Säbel nie ab.', 'gut': 'Aufrecht wie bei der Parade.', 'korken': 3, 'lasten': ['saebel']},
    {'art': 'sack', 'name': 'Der Gondoliere', 'text': 'Hohe Stiefel und eine Laterne.', 'gut': 'Und die Laterne brennt noch.', 'korken': 3, 'lasten': ['laterne', 'stiefel']},
  ],
  'ende': 'Drei Puppen sind trocken hinter den Ohren.',
};

const spiegellichtSzene = <String, Object?>{
  'handgriff': 'spiegellicht',
  'id': 'spiegellicht',
  'titel': 'Eine Kerze im Spiegelgang',
  'auftrag': 'Dreh die Spiegel, bis das Licht auf die neunte Maske fällt.',
  'anfang': 'Alle Kerzen sind aus. Nur deine brennt noch.',
  'verschwindet': true,
  'karte': [
    '###F##E#####',
    '#.#2..0.3.0#',
    'D.3........A',
    '>.0.#......#',
    '#.....#.d..B',
    'C.2.......0#',
    '############',
  ],
  'spiegel': [
    {'id': 'A', 'wer': 'tazio', 'name': 'Tazio', 'text': 'Tazio verbeugt sich vor dem Licht.', 'haar': '2a1a12'},
    {'id': 'B', 'was': 'krapfen', 'name': 'Ein Krapfen', 'text': 'Ein Krapfen. Er war es nicht.'},
    {'id': 'C', 'wer': 'aurora', 'name': 'Aurora', 'text': 'Nicht ins Gesicht, Liebling.', 'sagt': 'aurora', 'haar': 'b0202a'},
    {'id': 'D', 'wer': 'oreste', 'name': 'Oreste', 'text': 'Oreste zählt den Puls einer Palme.', 'haar': '6a6a6a'},
    {'id': 'E', 'wer': 'nico', 'name': 'Nico', 'text': 'Nico hält sich an einem Vorhang fest.', 'haar': '3a2a1a'},
    {'id': 'F', 'was': 'neunter', 'name': 'Die neunte Maske', 'text': 'Da steht jemand. Er hat die Maske noch auf.', 'ziel': true},
  ],
  'ende': 'Er hat genickt wie ein Gastgeber. Dann war der Spiegel leer.',
};

const doppellupeSzene = <String, Object?>{
  'handgriff': 'doppellupe',
  'id': 'doppellupe',
  'titel': 'Dasselbe e, dieselbe Hand?',
  'auftrag': 'Haben beide Blätter dieselbe Maschine gesehen?',
  'blaetter': [
    {'name': 'Das Schildchen', 'papier': 'schild', 'fehler': 'e:haengt', 'text': 'Can, Nachteule\nHinter der Bühne\nBitte persönlich'},
    {'name': 'Deine Abschrift', 'papier': 'bogen', 'fehler': 'e:haengt,N:ecke,.:loch3', 'text': 'Can, Nachteule\nNoch einmal, langsam.\nNacht. Eule. Nachteule.'},
  ],
  'paare': [
    {'zeichen': 'e', 'gleich': true, 'gut': 'Beide hängen.'},
    {'zeichen': 'N', 'gleich': false, 'gut': 'Eine Schwester.'},
  ],
  'stelle': {'blatt': 'links', 'frage': 'Wo steht, wie der Brief ankommen soll?', 'zeile': 'Bitte persönlich', 'gut': 'Nicht mit der Post.'},
  'falsch': ['Sieh hin.'],
  'gewoehnlich': ['Ganz gewöhnlich.'],
};

const klebeladeSzene = <String, Object?>{
  'handgriff': 'klebelade',
  'id': 'klebelade',
  'titel': 'Der Sendeplan',
  'auftrag': 'Was war zuerst?',
  'verkehrt': 'Umdrehen, bitte.',
  'zart': 'Langsam.',
  'daneben': 'Halt.',
  'stuecke': [
    {'id': 'gabeln', 'zeichen': 'gabel', 'klang': 'tisch_besteck', 'text': 'Zwölf Gabeln für jeden. Radio gibt es noch nicht.', 'gut': 'Es klirrt.'},
    {'id': 'wueste', 'zeichen': 'duene', 'klang': 'schritt_sand', 'text': 'Eine Woche in der Wüste.', 'gut': 'Sand.', 'verkehrt': true, 'frueh': 'Erst die Gabeln.'},
    {'id': 'klavier', 'zeichen': 'note', 'klang': 'taste_klavier_69', 'text': 'Klavier im Schnee.', 'gut': 'Musik.'},
    {'id': 'fernseher', 'zeichen': 'fernseher', 'klang': '', 'text': 'Bitte warten. Das ganze Land sitzt vor dem Fernseher.', 'gut': 'Schritte.'},
    {'id': 'motel', 'zeichen': 'palme', 'klang': 'donner', 'text': 'Mein altes Band.', 'gut': 'Regen.', 'zart': true, 'frueh': 'Das kommt zuletzt.'},
  ],
};

const zeitrafferSzene = <String, Object?>{
  'handgriff': 'zeitraffer',
  'id': 'zeitraffer',
  'titel': 'Zwei Briefe',
  'auftrag': 'Was geschah wann?',
  'von': '16.00',
  'streifen': 'Pell ist nicht mein Sohn.',
  'schritte': [
    {'id': 'feder', 'was': 'feder', 'um': '16.45', 'text': 'Er schreibt.', 'nachher': 'Das Blatt ist fort.'},
    {'id': 'schere', 'was': 'schere', 'um': '17.00', 'text': 'Jemand schneidet.', 'nachher': 'Nur noch ein Streifen.', 'frueh': 'Noch nichts zu schneiden.'},
    {'id': 'suche', 'was': 'suche', 'um': '19.30', 'text': 'Er sucht.', 'nachher': 'Alles steht offen.'},
    {'id': 'ordnung', 'was': 'ordnung', 'um': '21.30', 'text': 'Pell räumt auf.', 'nachher': 'Wieder Ordnung.', 'frueh': 'Es ist noch ordentlich.'},
    {'id': 'tee', 'was': 'tee', 'um': '22.00', 'text': 'Pell bringt Tee.', 'nachher': 'Ein ganzer Brief.'},
    {'id': 'donner', 'was': 'donner', 'um': '23.10', 'text': 'Es donnert.', 'nachher': 'Nur noch der Kamin.'},
    {'id': 'besuch', 'was': 'besuch', 'um': '23.12', 'text': 'Jemand steht da.', 'nachher': 'Der Brief ist fort.', 'frueh': 'Es ist noch hell.'},
  ],
};

const faehrteSzene = <String, Object?>{
  'handgriff': 'faehrte',
  'id': 'faehrte',
  'titel': 'Wer war auf dem Hof?',
  'auftrag': 'Zwei Spuren im Weiß.',
  'boden': 'schnee',
  'start': 'keller',
  'anfang': 'Leuchte.',
  'suche': '50.5,18,8',
  'suchen': 'War sonst noch jemand hier?',
  'leer': 'Nichts.',
  'folge': ['hin', 'her'],
  'gereiht': 'Erst ins Torhaus, dann in den Turm.',
  'frage': 'Wo ist er jetzt?',
  'wo': 'turm',
  'da': 'Da oben.',
  'spuren': [
    {'id': 'hin', 'wer': 'nora', 'luecke': 1, 'punkte': '17.5,42;24,38;32,33*3;26,24;18,16', 'text': 'Zum Torhaus.', 'halt': 'Hier stand jemand.', 'lupe': 'Eine Lücke.'},
    {'id': 'her', 'wer': 'nora', 'luecke': 1, 'punkte': '17.6,15.6;25,21;40,22.5;56,25;71.5,18', 'text': 'Zum Turm.', 'lupe': 'Dieselbe Lücke.'},
    {'id': 'fuchs', 'art': 'pfote', 'muss': 0, 'punkte': '72,41;40,37;28,32;6,28', 'text': 'Pfoten.'},
  ],
};

const kurbelrechnerSzene = <String, Object?>{
  'handgriff': 'kurbelrechner',
  'id': 'kurbelrechner',
  'titel': 'Vier Rechnungen',
  'auftrag': 'Kurble nach.',
  'komma': 2,
  'geld': '€',
  'zettel': [
    {'titel': 'Miete', 'ware': 'Wochen', 'stueck': 4, 'preis': 9000, 'bezahlt': 36000},
    {'titel': 'Schwarze Umschläge', 'ware': 'Stück', 'stueck': 100, 'preis': 20, 'bezahlt': 2000},
    {'titel': 'Fracht', 'ware': 'Kisten', 'stueck': 11, 'preis': 1202, 'bezahlt': 13220},
    {'titel': 'Lilien', 'ware': 'Stück', 'stueck': 12, 'preis': 300, 'bezahlt': 3600},
  ],
  'anfang': 'Irgendwo fehlen zwei Cent.',
  'stimmt': 'Die stimmt.',
  'fehlt': 'Das ist mehr als bezahlt.',
  'ganz': 'Zwei Cent!',
};

/// Dieselbe Maschine rechnet auch rückwärts: Was müsste heute noch in der Flasche sein?
const kurbelrechnerFlasche = <String, Object?>{
  'handgriff': 'kurbelrechner',
  'id': 'kurbelrechner_flasche',
  'titel': 'Die Flasche',
  'auftrag': 'Zieh drei Tropfen für jeden Tag ab.',
  'heute': 300,
  'zettel': [
    {'titel': 'Tropfen', 'stueck': 100, 'preis': 3, 'voll': 600},
  ],
  'ganz': 'Genau am Strich.',
};

const buecherwandSzene = <String, Object?>{
  'handgriff': 'buecherwand',
  'id': 'buecherwand',
  'titel': 'Tausend Bücher',
  'auftrag': 'Such das Buch über Wälder.',
  'saat': 3,
  'streifen': true,
  'faecher': [
    {
      'name': 'Gesetze',
      'baende': [
        {'titel': 'Recht und Ordnung', 'text': 'Der dritte Band fehlt.'},
        {'titel': 'Wem gehört der Zaun?'},
      ],
    },
    {
      'name': 'Gesundheit',
      'baende': [
        {'titel': 'Husten und wie man ihn loswird'},
        {'titel': 'Gesund durch Nebel'},
      ],
    },
    {
      'name': 'Holz',
      'baende': [
        {'titel': 'Eichentische und ihre Beine'},
        {'titel': 'Unsere alten Wälder', 'gesucht': 0},
        {'titel': 'Das Klavier von innen', 'gesucht': 1},
      ],
    },
    {
      'name': 'Küche',
      'baende': [
        {'titel': 'Pudding für jeden Anlass'},
        {'titel': 'Was noch gut ist'},
      ],
    },
  ],
  'fragen': ['Such das Buch über Wälder.', 'Und jetzt das über Klaviere.'],
  'anfang': 'Eine Leiter, eine Laterne.',
  'klemmt': 'Es klemmt.',
  'ganz': 'Etwas segelt heraus.',
};

const stofflupeSzene = <String, Object?>{
  'handgriff': 'stofflupe',
  'id': 'stofflupe',
  'titel': 'Wer trägt grüne Wolle?',
  'auftrag': 'Zwei müssen es sein.',
  'anfang': 'Alles ist golden.',
  'zettel': 'Um sieben, vor der Suppe',
  'proben': [
    {'name': 'Wolle, glatt', 'stoff': 'strick'},
    {'name': 'Wolle, Zopf', 'stoff': 'zopf'},
    {'name': 'Cord', 'stoff': 'cord'},
    {'name': 'Filz', 'stoff': 'filz'},
  ],
  'leute': [
    {'name': 'Ada', 'stueck': 'pulli', 'stoff': 'strick', 'farbe': '6b7a35', 'gesucht': true, 'tut': 'ruft', 'text': 'Glatt wie ein Blatt.'},
    {'name': 'Bo', 'stueck': 'weste', 'stoff': 'cord', 'farbe': '4a6b3a', 'unter': 'd8d2c4', 'text': 'Das ist Cord.'},
    {'name': 'Cem', 'stueck': 'latzhose', 'stoff': 'jeans', 'farbe': 'd0a03a', 'unter': '5b7f9c'},
    {'name': 'Dora', 'stueck': 'blazer', 'stoff': 'fischgrat', 'farbe': '55585f', 'beiwerk': 'einstecktuch,brosche'},
    {'name': 'Emil', 'stueck': 'jacke', 'stoff': 'daune', 'farbe': '2e4a7a', 'kopf': 'muetze', 'kopfstoff': 'strick', 'kopffarbe': '8a8d92', 'blick': 'kopf'},
    {'name': 'Fee', 'stueck': 'kleid', 'stoff': 'baumwolle', 'farbe': '34558a', 'tuch': 'c8662e', 'muster': 'fuchs', 'blick': 'tuch'},
    {'name': 'Gus', 'stueck': 'hemd', 'stoff': 'karo', 'farbe': '4f7a4a', 'kopf': 'hut', 'kopfstoff': 'filz', 'kopffarbe': '5a4630'},
    {'name': 'Hanna', 'stueck': 'strickjacke', 'stoff': 'zopf', 'farbe': '2f5d43', 'gesucht': true, 'tut': 'schreibt'},
    {'name': 'Ivo', 'stueck': 'kapuze', 'stoff': 'baumwolle', 'farbe': '2a2a2e', 'beiwerk': 'kopfhoerer', 'tut': 'schlaeft'},
  ],
  'ganz': 'Zwei Kringel.',
};

const packenSzene = <String, Object?>{
  'handgriff': 'packen',
  'id': 'packen',
  'titel': 'Alles muss mit',
  'auftrag': 'Pack den Koffer.',
  'anfang': 'Wer hat das gefaltet?',
  'zettel': 'Ada',
  'breite': 5,
  'hoehe': 5,
  'dinge': [
    {'was': 'hemd', 'farbe': 'cfe0ea', 'dreh': 1, 'text': 'Der Ärmel schaut heraus.'},
    {'was': 'pullover', 'farbe': '7a4038'},
    {'was': 'schirm', 'dreh': 2},
    {'was': 'zahnbuerste', 'dreh': 1},
    {'was': 'leuchter', 'nein': true, 'text': 'Viel zu schwer.'},
    {'was': 'socken', 'zahl': 3, 'text': 'Drei Paar.'},
    {'was': 'apfel'},
  ],
  'ganz': 'Der Deckel ist unten.',
};

const laermstreifenSzene = <String, Object?>{
  'handgriff': 'laermstreifen',
  'id': 'laermstreifen',
  'titel': 'Der Lärmschreiber',
  'auftrag': 'Was steht auf dem Streifen?',
  'anfang': 'Der Streifen von gestern.',
  'uhr': 20,
  'von': -8,
  'bis': 14,
  'taub': [4.6, 12.4],
  'laute': [
    {'name': 'Glocke', 'zettel': 'Die Glocke um acht', 'bild': 'glocke', 'geste': 'schuetteln', 'form': 'glocke', 'klang': 'glocke', 'minute': 0, 'text': 'Der große Bogen.'},
    {'name': 'Löffel', 'zettel': 'Der Löffel, gleich danach', 'bild': 'loeffel', 'geste': 'ruehren', 'form': 'ruehren', 'klang': 'szene_ruehren', 'minute': 1, 'ende': 3},
    {'name': 'Bleistift', 'zettel': 'Der Bleistift, sieben nach acht', 'bild': 'bleistift', 'geste': 'fallen', 'form': 'klack', 'klang': 'stiftfall', 'minute': 7, 'fehlt': true, 'text': 'Davon steht nichts da.'},
    {'name': 'Nase', 'zettel': 'Ein Schniefen, neun nach acht', 'bild': 'taschentuch', 'geste': 'halten', 'form': 'schniefen', 'klang': 'eigen_schnief', 'minute': 9, 'fehlt': true},
    {'name': 'Tür', 'zettel': 'Dreimal klopfen, fünf vor acht', 'bild': 'schatulle', 'geste': 'klopfen', 'form': 'klopfen', 'klang': 'klopfen', 'minute': -5},
  ],
  'echos': [
    {'laut': 2, 'minute': -3},
  ],
  'andere': [
    {'form': 'zacken', 'minute': 4},
    {'form': 'niesen', 'minute': -2},
  ],
  'ganz': 'Danach war das Gerät taub.',
};

const kantenprobeSzene = <String, Object?>{
  'handgriff': 'kantenprobe',
  'id': 'kantenprobe',
  'titel': 'Vierhundert Zettel',
  'auftrag': 'Womit wurde das Papier abgetrennt?',
  'anfang': 'Probier es aus.',
  'werkzeuge': ['schere', 'hand', 'lineal', 'falz', 'zacken'],
  'kanten': [
    {'art': 'schere', 'name': 'Gutschein', 'zeile': 'Ein Kuchen', 'text': 'Glatt, mit Hopser.'},
    {'art': 'lineal', 'name': 'Zettel', 'zeile': 'Rosen gießen. Zweimal.', 'text': 'Gerade und flauschig.'},
  ],
  'nochmal': ['Einmal nett sein.', 'Dann noch einmal.'],
  'ganz': 'Es geht wie von selbst.',
};

const kastanienSzene = <String, Object?>{
  'handgriff': 'kastanien',
  'id': 'kastanien',
  'titel': 'Wer war es?',
  'auftrag': 'Zu wem passen alle Sätze?',
  'anfang': 'Fünf aus Kastanien.',
  'figuren': [
    {'art': 'mann', 'name': 'Mann'},
    {'art': 'dackel', 'name': 'Dackel', 'rufen': 'Zwei Sekunden. Davon eine für die Kurve.'},
    {'art': 'schildkroete', 'name': 'Schildkröte'},
    {'art': 'zwerg', 'name': 'Zwerg'},
    {'art': 'kuerbis', 'name': 'Kürbis'},
  ],
  'saetze': [
    {'probe': 'kopf', 'soll': 'ein', 'text': 'Der Kopf war weg.'},
    {'probe': 'kippen', 'soll': 'hilfe', 'text': 'Umgedreht, und es ging weiter.'},
    {'probe': 'licht', 'soll': 'unten', 'text': 'Blinzelte von unten nach oben.'},
    {'probe': 'rufen', 'soll': 'halbe', 'text': 'Eine halbe Stunde für zwölf Meter.'},
  ],
  'ganz': 'Viermal richtig.',
};

/// Mit nur einer Figur kommt jeder Satz auf einen von zwei Haufen.
const kastanienmannSzene = <String, Object?>{
  'handgriff': 'kastanien',
  'id': 'kastanienmann',
  'titel': 'Ein Mann mit Hut?',
  'auftrag': 'Was passt zu ihm?',
  'links': 'Ein Mann mit Hut',
  'rechts': 'Jemand anders',
  'figuren': [
    {'art': 'mann', 'name': 'Mann'},
  ],
  'saetze': [
    {'probe': 'kopf', 'soll': 'ein', 'text': 'Der Kopf war weg.', 'danach': 'Nur der Hut rutscht.'},
    {'probe': 'streichen', 'soll': 'ja', 'text': 'Strich den Zaun.'},
    {'probe': 'kippen', 'soll': 'hilfe', 'text': 'Umgedreht, und es ging weiter.'},
    {'probe': 'bahn', 'soll': 'ja', 'text': 'Kam mit der Linie vier.'},
    {'probe': 'licht', 'soll': 'unten', 'text': 'Blinzelte von unten nach oben.'},
    {'probe': 'rufen', 'soll': 'halbe', 'text': 'Eine halbe Stunde für zwölf Meter.'},
    {'probe': 'hut', 'soll': 'ja', 'text': 'Trug immer einen Hut.'},
  ],
};

const tuchprobeSzene = <String, Object?>{
  'handgriff': 'tuchprobe',
  'id': 'tuchprobe',
  'titel': 'Im Dunkeln',
  'auftrag': 'Welches Tuch war es?',
  'wer': 'karl',
  'anfang': 'Kein Gewicht. Warm. Und am Ende ein Knoten.',
  'tuecher': [
    {'art': 'boa', 'name': 'Federboa', 'text': 'Das kitzelt.'},
    {'art': 'seide', 'name': 'Seidenschal', 'text': 'Kalt wie ein Fisch.'},
    {'art': 'tischdecke', 'name': 'Tischdecke'},
    {'art': 'stola', 'name': 'Schultertuch'},
  ],
  'saetze': [
    {'gefuehl': 'gewicht', 'soll': 'leicht', 'text': 'Kein Gewicht.'},
    {'gefuehl': 'waerme', 'soll': 'warm', 'text': 'Warm.'},
    {'gefuehl': 'faden', 'soll': 'gedreht', 'text': 'Dünne Würmchen, in sich gedreht.'},
    {'gefuehl': 'ende', 'soll': 'knoten', 'text': 'Ganz am Ende ein Knoten.'},
  ],
  'ganz': 'Das war es.',
};

const kleiderstangeSzene = <String, Object?>{
  'handgriff': 'kleiderstange',
  'id': 'kleiderstange',
  'titel': 'Eines zu viel',
  'auftrag': 'Was steht nicht auf der Quittung?',
  'wer': 'thea',
  'anfang': 'Vier Bügel und ein Schildchen ohne Bügel.',
  'kopf': 'Frohe Pilze',
  'zeilen': [
    {'text': 'Ein Pirat'},
    {'text': 'Zwei Musketiere', 'zahl': 2},
    {'text': 'Ein Koch'},
  ],
  'schilder': [
    {'was': 'pulver', 'name': 'Koch', 'text': 'Die Mütze nur lüften.', 'zu': 2},
    {'was': 'feder', 'name': 'Musketier', 'text': 'Die Feder knickt im Auto.', 'zu': 1},
    {'was': 'augenklappe', 'name': 'Pirat', 'text': 'Die Klappe kommt links.', 'zu': 0},
    {'was': 'handschuh', 'name': 'Musketier', 'text': 'Einer für alle.', 'zu': 1},
    {'was': 'briefmarke', 'name': 'Briefträger', 'text': 'Klingelt immer zweimal.', 'boden': true},
  ],
  'ganz': 'Der Briefträger ist übrig.',
};

const handyfotoSzene = <String, Object?>{
  'handgriff': 'handyfoto',
  'id': 'handyfoto',
  'titel': 'Zwei Sekunden',
  'auftrag': 'Drei Dinge sind seltsam.',
  'anfang': 'Niemand hat beim Knipsen hingesehen.',
  'uhrzeit': '23:51',
  'mantel': '#A23560',
  'dinge': [
    {'art': 'umschlag', 'text': 'Ein Umschlag, fest umarmt.'},
    {'art': 'finger', 'text': 'Ein Finger, der recht hat.'},
    {'art': 'gesicht', 'text': 'Da schaut jemand zur Seite.'},
    {'art': 'daumen', 'text': 'Ein Daumen vor der Linse.'},
    {'art': 'fenster', 'text': 'Ein Kellerfenster.'},
    {'art': 'vorhang', 'text': 'Ein Vorhang.'},
    {'art': 'tasche', 'text': 'Viel zu schwer.', 'von': 34, 'bis': 100, 'seltsam': true},
    {'art': 'glitzer', 'text': 'Es glitzert.', 'von': 50, 'bis': 62, 'seltsam': true},
    {'art': 'gemaelde', 'text': 'Er zwinkert.', 'von': 70, 'bis': 84, 'seltsam': true},
  ],
};

const hausordnungSzene = <String, Object?>{
  'handgriff': 'hausordnung',
  'id': 'hausordnung',
  'titel': 'Paragrafenreiten',
  'auftrag': 'Drei Genehmigungen, bitte.',
  'wer': 'schneider',
  'anfang': 'Der Stempel ist frisch.',
  'wirkt': true,
  'zimmer': {'himmel': 'regen', 'zug': true, 'uhr': '12:20', 'tag': 2, 'grad': 6, 'durst': true, 'tropft': true},
  'sehen': {'fenster': 'Es regnet.', 'streifen': 'Er flattert.', 'uhr': 'Mittag.', 'kalender': 'Dienstag.'},
  'regeln': [
    {'nr': 4, 'text': 'Vier: Bei Nacht ist das Licht zu löschen.', 'ding': 'lampe', 'wenn': 'nacht', 'fragen': ['Ist denn Nacht?'], 'gut': 'Gut.'},
    {'nr': 11, 'text': 'Elf: Bei Regen ist das Licht zu löschen. Es spiegelt sonst.', 'ding': 'lampe', 'wenn': 'regen', 'fragen': ['Regnet es denn?'], 'gut': 'Es regnet. Genehmigt.'},
    {'nr': 17, 'text': 'Siebzehn: Bei Zugluft ist der Vorhang zu schließen, nur nicht am Sonntag.', 'ding': 'vorhang', 'wenn': 'zug', 'ausser': 'sonntag', 'fragen': ['Zieht es denn?', 'Und ist auch wirklich nicht Sonntag?'], 'gut': 'Genehmigt.'},
    {'nr': 23, 'text': 'Dreiundzwanzig: Zur Mittagszeit schweigt das Radio.', 'ding': 'radio', 'wenn': 'mittag', 'fragen': ['Ist denn Mittag?'], 'gut': 'Mahlzeit.'},
    {'nr': 30, 'text': 'Dreißig: Bei Kälte darf der Ofen brennen.', 'ding': 'ofen', 'wenn': 'kaelte', 'nebenbei': true, 'fragen': ['Ist es denn kalt?'], 'gut': 'Brr.'},
    {'nr': 41, 'text': 'Einundvierzig: Suppe ist kein Geschenk.', 'nein': 'Haben Sie Suppe dabei?'},
  ],
};

const laufwegSzene = <String, Object?>{
  'handgriff': 'laufweg',
  'id': 'laufweg',
  'titel': 'Wer schlich zum Klavier?',
  'auftrag': 'Klopf den Weg nach.',
  'person': 'schneider',
  'boden': ['.1.2.', 'sspp.', 'sspdT', 'stt.w', 'g.3.K'],
  'ziel': [2, 2],
  'gehoert': 'ppp|ptt',
  'auch': [1],
  'tueren': [
    {'nr': 1, 'name': 'Küche'},
    {'nr': 2, 'name': 'Salon'},
    {'nr': 3, 'name': 'Garten'},
  ],
  'wege': [
    {'von': 1, 'nach': 1, 'klang': 'spp|pps', 'text': 'Aus der Küche klingt es nach Fliesen.'},
    {'von': 2, 'nach': 3, 'text': 'Vom Salon in den Garten.'},
  ],
  'fehlt': 'Und aus der Küche?',
};

const schreibprobeSzene = <String, Object?>{
  'handgriff': 'schreibprobe',
  'id': 'schreibprobe',
  'titel': 'Klapperkiste',
  'maschine': {'e': 'fehlt', 'a': 'hoch'},
  'proben': 1,
  'zettel': [
    {'text': 'Kaffee gibt es immer, auch am Abend.'},
    {'text': 'Bitte gleich anhören. L.', 'form': 'etikett', 'macken': <String, String>{}, 'gut': 'Hier sitzt jedes e.'},
    {'text': 'Wer Hunger hat, soll klopfen.'},
  ],
};

const wochenplanSzene = <String, Object?>{
  'handgriff': 'wochenplan',
  'id': 'wochenplan',
  'titel': 'Wann war das?',
  'von': '12-14',
  'bis': '1-10',
  'dienst': [
    {'wer': 'Immel', 'von': '12-14', 'bis': '1-2'},
    {'wer': 'Dombrowsky', 'von': '1-4', 'bis': '1-9'},
  ],
  'frei': ['12-25', '12-26', '1-1'],
  'sterne': ['12-22:12-31'],
  'kritzel': {'12-16': 'schneemann', '1-5': 'dackel'},
  'mitte': {'bild': 'broetchentuete', 'name': 'Tüte'},
  'funde': [
    {'name': 'Kranz', 'bild': 'adventskranz', 'tag': '12-20', 'seite': 'nach', 'text': 'Der Kranz flog am vierten Advent hinaus.', 'falsch': 'Das ist der letzte Sonntag vor Heiligabend.'},
    {'name': 'Luftschlangen', 'bild': 'luftschlangen', 'tag': '12-31', 'seite': 'vor', 'text': 'Die sind von Silvester.', 'falsch': 'Silvester ist der letzte Tag im Jahr.'},
  ],
};

const zwillingSzene = <String, Object?>{
  'handgriff': 'zwilling',
  'id': 'zwilling',
  'titel': 'Wessen Handy?',
  'uhr': '23:14',
  'dunkel': true,
  'tasten': true,
  'farbe': {'grad': 150, 'stark': 45},
  'farbtext': 'Dunkelgrün. Fast, als sollte es leuchten.',
  'frage': 'Wer von den vieren hat so ein Handy?',
  'regler': [
    {'was': 'schrift', 'von': 4, 'ziel': 66},
    {'was': 'akku', 'von': 99, 'ziel': 3},
  ],
  'leute': [
    {'wer': 'schneider', 'name': 'Schneider', 'was': 'schrift', 'ab': 0, 'bis': 14, 'text': 'Das hat noch Tasten.', 'falsch': 'Mit Tasten geht so ein Bild nicht.'},
    {'wer': 'ebert', 'name': 'Ebert', 'was': 'schrift', 'ab': 18, 'bis': 30, 'text': 'So riesig schreibt nur Frau Ebert.', 'falsch': 'Um elf schläft sie längst.', 'look': {'hair': '#c9c4bb', 'gender': 'w'}},
    {'wer': 'ahmet', 'name': 'Ahmet', 'was': 'akku', 'ab': 85, 'bis': 100, 'text': 'Fast voll, das ist Ahmet.', 'falsch': 'Bei drei Prozent wäre Ahmet umgefallen.'},
    {'wer': 'can', 'name': 'Can', 'richtig': true},
  ],
};

const mitschriftSzene = <String, Object?>{
  'handgriff': 'mitschrift',
  'id': 'mitschrift',
  'titel': 'Gestern und heute',
  'ort': 'feldbett',
  'klang': 'szene_grammophon',
  'pausenklang': 'szene_kurbel',
  'name': 'Heute',
  'folge': [9.4, -3.6, 5.4],
  'zeichen': [0.6, 13.6],
  'dann': 'Das hier ist von gestern.',
  'frage': 'Was war gestern anders? Kreis zwei Stellen ein.',
  'falsch': 'Das klang gestern genauso.',
  'blaetter': [
    {'name': 'Donnerstag', 'folge': [18.4], 'klang': 'szene_haengt', 'kreis': 0.769},
  ],
  'ziele': [
    {'blatt': -1, 'von': 9.4, 'bis': 13.0, 'text': 'Da ist jemand aufgestanden.'},
    {'blatt': 0, 'von': 2.4, 'bis': 18, 'text': 'Lauter Monde.'},
  ],
};

const verteilenSzene = <String, Object?>{
  'handgriff': 'verteilen',
  'id': 'verteilen',
  'titel': 'Wem gehört das?',
  'leute': [
    {'wer': 'marlies', 'name': 'Marlies', 'vor': 'Ich lasse nie etwas liegen.', 'dank': 'Ach, da ist sie.'},
    {'wer': 'enzo', 'name': 'Enzo', 'dank': 'Mein Löffel!', 'nein': 'Das kann man nicht essen.'},
    {'wer': 'kubin', 'name': 'Herr Kubin', 'dank': 'Den habe ich gesucht.'},
    {'wer': 'hedda', 'name': 'Hedda', 'vor': 'Ich habe nichts abgegeben.', 'dank': 'Ich? Ich habe alles bei mir.', 'nein': 'Nein, danke.'},
  ],
  'dinge': [
    {'bild': 'apothekertasche', 'name': 'Eine braune Tasche', 'text': 'Ein Kochlöffel und eine Serviette.', 'drin': ['kochloeffel', 'tuch'], 'wem': 'enzo'},
    {'bild': 'ledermappe', 'name': 'Eine schwarze Mappe', 'text': 'Lauter Durchschläge.', 'drin': ['papiere'], 'wem': 'marlies'},
    {'bild': 'eimer', 'name': 'Ein Eimer', 'haube': true, 'text': 'Darunter klappert Werkzeug.', 'drin': ['schraubenzieher', 'schraube'], 'wem': 'kubin'},
  ],
};

const nachtragenSzene = <String, Object?>{
  'handgriff': 'nachtragen',
  'id': 'nachtragen',
  'titel': 'Nach der Pause',
  'strich': true,
  'saetze': [
    {'halb': '„Du bekommst nichts …“', 'rest': '„… was du nicht schon hast.“', 'bild': 'umschlag', 'dazu': 'Das war nett gemeint.'},
    {'halb': 'Er sah seinen Namen, durchgestrichen', 'rest': 'Er sollte größer werden', 'alt': 'Man wollte ihn loswerden', 'bild': 'bleistift'},
    {'halb': '„Ich komme nie wieder …“', 'rest': '„… zu spät.“', 'bild': 'armbanduhr'},
  ],
  'uebrig': [
    {'bild': 'kuchenstueck', 'text': 'Am Montag gibt es Bienenstich.'},
  ],
  'anfang': 'Drei Sätze, die keine sind.',
  'sauber': 'Da kommt noch etwas.',
  'falsch': 'Das stolpert.',
  'ganz': 'Jetzt steht alles da.',
};

const schluesselbundSzene = <String, Object?>{
  'handgriff': 'schluesselbund',
  'id': 'schluesselbund',
  'titel': 'Ein schwerer Bund',
  'schloesser': [
    {'ort': 'tor', 'name': 'Tor', 'stoff': 'rost', 'bart': '1011', 'gang': 'schwer', 'text': 'Das alte Tor.', 'auf': 'Das Tor ächzt.'},
    {'ort': 'tuer', 'name': 'Hoftür', 'stoff': 'eisen', 'bart': '1101', 'auf': 'Die Tür ist offen.'},
    {'ort': 'vitrine', 'name': 'Vitrine', 'stoff': 'messing', 'stiel': 'hohl', 'bart': '101', 'auf': 'Ein Klick.'},
    {'ort': 'kasten', 'name': 'Kasten', 'stoff': 'grau', 'stiel': 'flach', 'bart': '101', 'gang': 'leise', 'auf': 'Haken an Haken.'},
  ],
  'schluessel': [
    {'griff': 'brezel', 'stoff': 'kupfer', 'stiel': 'hohl', 'bart': '111', 'lang': 17, 'text': 'Eine Brezel.'},
    {'griff': 'herz', 'stoff': 'eisen', 'bart': '0111', 'lang': 22, 'text': 'Ein Herz.'},
    {'griff': 'scheibe', 'stoff': 'grau', 'stiel': 'flach', 'bart': '101', 'lang': 10, 'text': 'Winzig und flach.'},
    {'griff': 'ring', 'stoff': 'rost', 'bart': '1011', 'lang': 26, 'text': 'Lang wie eine Hand.'},
    {'griff': 'raute', 'stoff': 'messing', 'bart': '101', 'lang': 16, 'text': 'Voll und gelb.'},
    {'griff': 'oval', 'stoff': 'eisen', 'bart': '1101', 'lang': 20, 'blank': true, 'text': 'Blank vom Drehen.'},
    {'griff': 'oval', 'stoff': 'grau', 'stiel': 'flach', 'bart': '110', 'lang': 12, 'text': 'Auch flach.'},
    {'griff': 'krone', 'stoff': 'rost', 'bart': '1111', 'lang': 23, 'text': 'Eine Krone.'},
    {'griff': 'klee', 'stoff': 'messing', 'stiel': 'hohl', 'bart': '101', 'lang': 14, 'text': 'Zierlich und hohl.'},
  ],
  'ganz': 'Vier von neun.',
};

const kerbkerzenSzene = <String, Object?>{
  'handgriff': 'kerzen',
  'id': 'kerzen',
  'titel': 'Kerzen lügen nicht',
  'jetzt': '1:30',
  'strom': '23:10',
  'gewitter': true,
  'kerzen': [
    {'um': '22:30', 'halter': 'griff', 'name': 'Lady Constance', 'zeit': 'halb elf', 'danach': 'Halb elf. Alle sind wieder ganz.'},
    {'um': '23:10', 'halter': 'leuchter', 'name': 'Kartentisch', 'zeit': 'zehn nach elf'},
    {'um': '0:30', 'halter': 'tasse', 'name': 'Küche', 'zeit': 'halb eins'},
    {'um': '1:00', 'halter': 'teller', 'name': 'Speisesaal', 'zeit': 'ein Uhr', 'danach': 'Ein Uhr. Genau wie gesagt.'},
  ],
};

const zauberwandSzene = <String, Object?>{
  'handgriff': 'zauberwand',
  'id': 'zauberwand',
  'titel': 'Was wirklich an der Wand steht',
  'zeilen': [
    {'bilder': 'zwiebel,messer', 'text': 'Nimm zwei Zwiebeln und schneide sie klein.'},
    {'bilder': 'auge', 'text': 'Dabei wirst du weinen.'},
    {'bilder': 'aehre,welle,haende', 'text': 'Knete Mehl und Wasser.'},
    {'bilder': 'ofen,strich', 'text': 'Wer die Ofentür einmal öffnet, dem geht das Feuer aus.'},
  ],
  'zeichen': [
    {'id': 'zwiebel', 'bild': 'zwiebel', 'reihe': 0},
    {'id': 'zwiebel2', 'bild': 'zwiebel', 'reihe': 0},
    {'id': 'messer', 'bild': 'messer', 'reihe': 0},
    {'id': 'auge', 'bild': 'auge', 'reihe': 1},
    {'id': 'vogel', 'bild': 'vogel', 'reihe': 1, 'text': 'Ein Vogel.'},
    {'id': 'aehre', 'bild': 'aehre', 'reihe': 2},
    {'id': 'welle', 'bild': 'welle', 'reihe': 2},
    {'id': 'haende', 'bild': 'haende', 'reihe': 2},
    {'id': 'ofen', 'bild': 'ofen', 'reihe': 3},
    {'id': 'strich', 'bild': 'strich', 'reihe': 3, 'text': 'Ein Strich.'},
  ],
  'regeln': [
    {'was': 'messer', 'auf': 'zwiebel', 'wird': 'zwiebel_klein', 'mal': 2, 'zeile': 1, 'texte': [{'text': 'Die erste.'}, {'text': 'Die zweite.'}]},
    {'was': 'zwiebel_klein', 'auf': 'auge', 'wird': 'auge_weint', 'zeile': 2, 'texte': [{'text': 'Es läuft über.'}]},
    {'was': 'aehre', 'auf': 'haende', 'wird': 'haende_mehl', 'rest': 'weg', 'texte': [{'text': 'Mehl.'}]},
    {'was': 'aehre', 'auf': 'haende_wasser', 'wird': 'haende_beides', 'rest': 'weg', 'texte': [{'text': 'Es klebt.'}]},
    {'was': 'welle', 'auf': 'haende', 'wird': 'haende_wasser', 'rest': 'weg', 'texte': [{'text': 'Wasser.'}]},
    {'was': 'welle', 'auf': 'haende_mehl', 'wird': 'haende_beides', 'rest': 'weg', 'texte': [{'text': 'Es klebt.'}]},
    {'auf': 'haende_beides', 'wird': 'teig', 'mal': 3, 'zeile': 3, 'texte': [{'text': 'Kneten.'}]},
    {'was': 'teig', 'auf': 'ofen', 'wird': 'ofen_brot', 'rest': 'haende', 'texte': [{'text': 'Tür zu.'}]},
    {'auf': 'ofen_brot', 'wird': 'ofen_aus', 'zeile': 4, 'malt': 'strich', 'texte': [{'text': 'Feuer aus.'}]},
  ],
  'stumm': [
    {'text': 'Nichts.'},
  ],
};

const schlupflochSzene = <String, Object?>{
  'handgriff': 'schlupfloch',
  'id': 'schlupfloch',
  'titel': 'Drei Fälle für Band zwei',
  'wer': 'bodkin',
  'band': 'Band zwei',
  'verboten': 'Genau hier steht, dass es verboten ist.',
  'nein': [
    {'text': 'Dieser Satz ist dicht.'},
    {'text': 'Da kommt nichts durch.'},
  ],
  'sachen': [
    {'id': 'socken', 'bild': 'socken', 'name': 'Elf Paar Socken', 'vorher': 'Ein Paar zu viel', 'nachher': 'Gehört zu den Füßen', 'sagt': 'Elf Paar Socken. Erlaubt sind zehn.', 'gut': 'Ein Paar trägt er.'},
    {'id': 'soldat', 'bild': 'zinnsoldat', 'name': 'Ein Zinnsoldat', 'vorher': 'Spielzeug', 'nachher': 'Besucher', 'sagt': 'Ein Zinnsoldat. Spielzeug ist verboten.', 'gut': 'Er steht stramm.'},
    {'id': 'apfel', 'bild': 'apfel', 'name': 'Ein polierter Apfel', 'vorher': 'Speise', 'nachher': 'Arznei', 'sagt': 'Speisen gibt es nur aus der Küche.', 'gut': 'Einen am Tag.'},
  ],
  'seiten': [
    {
      'titel': 'Besuch',
      'saetze': [
        {'text': 'Besuch kommt am ersten Sonntag im Monat.'},
        {'text': '|Angehörige des Heeres| dürfen jederzeit herein.', 'fuer': 'soldat'},
      ],
    },
    {
      'titel': 'Krankheit',
      'saetze': [
        {'text': '|Was verordnet ist|, darf der Kranke behalten.', 'fuer': 'apfel'},
        {'text': 'Geniest wird nach links.'},
      ],
    },
    {
      'titel': 'Speisen und Spiel',
      'saetze': [
        {'text': 'Speisen gibt es nur aus der Küche.', 'gegen': 'apfel'},
        {'text': 'Spielzeug ist verboten.', 'gegen': 'soldat'},
      ],
    },
    {
      'titel': 'Wäsche',
      'saetze': [
        {'text': 'In den Koffer gehören höchstens zehn Paar Socken.', 'gegen': 'socken'},
        {'text': '|Was jemand anhat|, wird nicht gezählt.', 'fuer': 'socken'},
      ],
    },
  ],
};

const sprechstundeSzene = <String, Object?>{
  'handgriff': 'sprechstunde',
  'id': 'sprechstunde',
  'titel': 'Patienten auf Ravensmoor',
  'patienten': [
    {'wer': 'silas', 'name': 'Silas', 'tut': 'husten', 'sagt': 'Mir fehlt nichts.', 'befunde': [{'wo': 'lunge', 'ist': 'regen', 'text': 'Das hört man deutlich.'}, {'wo': 'hand', 'ist': 'erde', 'text': 'Das hört man deutlich.'}, {'wo': 'ohr', 'ist': 'lang', 'text': 'Das hört man deutlich.'}]},
    {'wer': 'pell', 'name': 'Pell', 'tut': 'neigt', 'sagt': 'Mir fehlt nichts.', 'befunde': [{'wo': 'augen', 'ist': 'muede', 'text': 'Das hört man deutlich.'}, {'wo': 'herz', 'ist': 'leise', 'text': 'Das hört man deutlich.'}, {'wo': 'ohr', 'ist': 'kerbe', 'text': 'Das hört man deutlich.'}]},
    {'wer': 'constance', 'name': 'Lady Constance', 'tut': 'schlaefe', 'sagt': 'Mir fehlt nichts.', 'befunde': [{'wo': 'stirn', 'ist': 'gewitter', 'text': 'Das hört man deutlich.'}, {'wo': 'herz', 'ist': 'ok', 'text': 'Das hört man deutlich.'}, {'wo': 'ohr', 'ist': 'perle', 'text': 'Das hört man deutlich.'}]},
    {'wer': 'julian', 'name': 'Julian', 'tut': 'bauch', 'sagt': 'Mir fehlt nichts.', 'befunde': [{'wo': 'bauch', 'ist': 'rennen', 'text': 'Das hört man deutlich.'}, {'wo': 'herz', 'ist': 'galoppiert', 'text': 'Das hört man deutlich.'}, {'wo': 'ohr', 'ist': 'spitz', 'text': 'Das hört man deutlich.'}]},
  ],
  'kartei': [
    {'text': 'Migräne, wenn es zu still ist.', 'wem': 'constance'},
    {'text': 'Husten seit September.', 'wem': 'silas'},
    {'text': 'Magenweh vor jedem Rennen. Danach auch.', 'wem': 'julian'},
    {'text': 'Schläft kaum. Klagt nie.', 'wem': 'pell'},
  ],
};

const herauslockenSzene = <String, Object?>{
  'handgriff': 'herauslocken',
  'id': 'herauslocken',
  'titel': 'Elf Türen in zwanzig Minuten',
  'von': '17:40',
  'bis': '18:00',
  'mittel': [
    {'id': 'ofen', 'art': 'rufen', 'text': '„Ihr Ofen piept!“', 'wer': 'jette'},
    {'id': 'klingel', 'art': 'klingel', 'text': 'Eine Fahrradklingel, die hakt'},
    {'id': 'hund', 'art': 'bellen', 'text': 'Dreimal Bellen'},
    {'id': 'brot', 'art': 'duft', 'was': 'brot', 'text': 'Frisches Brot'},
    {'id': 'orgel', 'art': 'spielen', 'text': 'Eine Drehorgel'},
    {'id': 'katze', 'art': 'miau', 'text': 'Zweimal Miau'},
  ],
  'tueren': [
    {'wer': 'mandel', 'name': 'Frau Mandel', 'tut': 'backt', 'lockt': 'ofen', 'lausch': 'Drinnen ist etwas zu hören.', 'kommt': 'Ich komme ja schon!', 'nein': 'Jetzt nicht!'},
    {'wer': 'tietjen', 'name': 'Herr Tietjen', 'tut': 'schraubt', 'lockt': 'klingel', 'lausch': 'Drinnen ist etwas zu hören.', 'kommt': 'Ich komme ja schon!', 'nein': 'Jetzt nicht!'},
    {'wer': 'grabowski', 'name': 'Herr Grabowski', 'tut': 'blaettert', 'lockt': 'hund', 'lausch': 'Drinnen ist etwas zu hören.', 'kommt': 'Ich komme ja schon!', 'nein': 'Jetzt nicht!'},
    {'wer': 'lutz', 'name': 'Nachtschwester Lutz', 'tut': 'schlaeft', 'lockt': 'brot', 'lausch': 'Drinnen ist etwas zu hören.', 'kommt': 'Ich komme ja schon!', 'nein': 'Jetzt nicht!'},
    {'wer': 'walter', 'name': 'Walter', 'tut': 'tanzt', 'lockt': 'orgel', 'lausch': 'Drinnen ist etwas zu hören.', 'kommt': 'Ich komme ja schon!', 'nein': 'Jetzt nicht!'},
    {'wer': 'rieke', 'name': 'Rieke', 'tut': 'strickt', 'lockt': 'katze', 'lausch': 'Drinnen ist etwas zu hören.', 'kommt': 'Ich komme ja schon!', 'nein': 'Jetzt nicht!'},
  ],
};

const dirigierenSzene = <String, Object?>{
  'handgriff': 'dirigieren',
  'id': 'dirigieren',
  'titel': 'Kein Wort gesagt',
  'wer': 'boettcher',
  'falsch': 'Ein schönes Lied. Aber danach haben Sie nicht gefragt.',
  'ertappt': 'Wir bewundern nur die Sterne!',
  'fragen': [
    {'lied': 'koenigskinder', 'text': 'Für wie viele Leute ist der Tisch?', 'gut': 'Einer hält zwei Finger hoch.'},
    {'lied': 'laterne', 'text': 'Wer hat Sie zum Singen bestellt?', 'gut': 'Das summen sie am leisesten.'},
    {'lied': 'gedanken', 'text': 'Warum sagen Sie es nicht einfach?', 'gut': 'Drei haben die Augen zu.'},
  ],
  'lieder': [
    {'lied': 'gedanken', 'titel': '„Die Gedanken sind frei“'},
    {'lied': 'koenigskinder', 'titel': '„Es waren zwei Königskinder“'},
    {'lied': 'laterne', 'titel': '„Ich geh mit meiner Laterne“'},
    {'lied': 'mond', 'titel': '„Der Mond ist aufgegangen“'},
  ],
};

const nachstellenSzene = <String, Object?>{
  'handgriff': 'nachstellen',
  'id': 'nachstellen',
  'titel': 'Fünf Leute, die es nicht waren',
  'gestaendnisse': [
    {'wer': 'waiter', 'art': 'gong', 'name': 'Morel', 'sagt': 'Ganz leise, versprochen.', 'leise': 'Das war leise!', 'laut': 'Das war etwas weniger leise.', 'grund': 'Davon wäre der ganze Zug aufgewacht', 'ende': 'Dann nehmen Sie ein Frühstück.'},
    {'wer': 'student', 'art': 'schnarchen', 'name': 'Lukas', 'sagt': 'Halten Sie sich fest!', 'leise': 'Das war das Vorwort.', 'laut': 'Eine Socke!', 'grund': 'Davon fällt niemandem etwas auf den Kopf', 'ende': 'Ich war lauter.'},
    {'wer': 'watchmaker', 'art': 'uhr', 'um': '0:57', 'mit': 'waiter', 'name': 'Brändli', 'sagt': 'Lassen Sie die Uhr laufen.', 'grund': 'Da stieß er gerade gegen Herrn Morel', 'ende': 'Wieder pünktlich.'},
    {'wer': 'conductor', 'art': 'kisten', 'um': '0:55', 'zahl': 6, 'name': 'Huber', 'sagt': 'Ich musste ein wenig räumen.', 'grund': 'Ihm lagen sechs Kisten im Weg', 'ende': 'Wie spät ist es?'},
    {'wer': 'countess', 'art': 'schreien', 'name': 'Die Gräfin', 'sagt': 'Lernen Sie etwas.', 'leise': 'Der Hut sitzt noch.', 'laut': 'Das war ich!', 'grund': 'Keine der Stimmen war ihre', 'ende': 'Ohne jede Ausbildung.'},
  ],
};

const zustellenSzene = <String, Object?>{
  'handgriff': 'zustellen',
  'id': 'zustellen',
  'titel': 'Neunzehn Sprachen',
  'tueren': [
    {'was': 'zurueck', 'name': 'Frau Sedlak', 'klingelt': 'Dreimal hinein, dreimal heraus.', 'danach': 'Annahme verweigert.'},
    {'was': 'porto', 'name': 'Professor Lindner', 'klingelt': 'Er hat jede Tasche umgedreht.', 'danach': 'Porto fehlt.'},
    {'was': 'umzug', 'name': 'Familie Marek', 'klingelt': 'So hallt es nur ohne Teppich.', 'danach': 'Empfänger verzogen.'},
  ],
  'stempel': [
    {'was': 'umzug', 'wort': 'Empfänger verzogen', 'falsch': 'Hier sind die Zimmer nicht leer.'},
    {'was': 'zurueck', 'wort': 'Annahme verweigert', 'falsch': 'Geschoben hat hier niemand etwas.'},
    {'was': 'trauer', 'wort': 'Empfänger verstorben', 'falsch': 'Um Himmels willen, nein!'},
    {'was': 'porto', 'wort': 'Porto fehlt'},
  ],
  'frage': {'was': 'umzug', 'zahl': 4, 'text': 'Und diese vier?', 'nein': 'Nein. Sehen Sie den Pfeil an.'},
};

const strickenSzene = <String, Object?>{
  'handgriff': 'stricken',
  'id': 'stricken',
  'titel': 'Was der Schal erzählt',
  'garne': [
    {'id': 'rosa', 'farbe': 'E493AC'},
    {'id': 'weiss', 'farbe': 'F1EBDD'},
  ],
  'stuecke': [
    {'garn': 'rosa', 'art': 'locker', 'stunde': 'Am Nachmittag', 'name': 'Lockere Maschen', 'danach': 'Da hat sie noch gesummt.'},
    {'garn': 'rosa', 'art': 'fest', 'stunde': 'Nach der Rede', 'name': 'Fest wie ein Fußabtreter', 'danach': 'Keine Nadel kommt hindurch.'},
    {'garn': 'rosa', 'art': 'gefallen', 'stunde': 'Der Waschbär', 'name': 'Eine gefallene Masche'},
    {'garn': 'weiss', 'art': 'gleich', 'stunde': 'Die Ruheprobe', 'name': 'Elf weiße Reihen'},
    {'garn': 'weiss', 'art': 'halb', 'stunde': 'Es läutet nicht', 'name': 'Eine halbe Reihe'},
  ],
};

const doppelsinnSzene = <String, Object?>{
  'handgriff': 'doppelsinn',
  'id': 'doppelsinn',
  'titel': 'Durch die Blume',
  'freund_name': 'Hein',
  'freund_ort': 'boot',
  'fremd_name': 'Frau Ohlsen',
  'fremd_ort': 'amt',
  'botschaften': [
    {'id': 'flut', 'text': 'Das Wasser reicht.'},
    {'id': 'essen', 'text': 'Iss etwas.'},
  ],
  'saetze': [
    {'art': 'klar', 'freund': 'flut', 'fremd': 'boot', 'text': 'Achtung, Boot. Das Wasser reicht.', 'folge': 'Sie nimmt den Bleistift.'},
    {'fuer': 'essen', 'freund': 'fruehstuecksei', 'fremd': 'kuchenstueck', 'text': 'Das Büfett ist eröffnet.', 'folge': 'Er isst.'},
    {'fuer': 'flut', 'freund': 'flut', 'fremd': 'krone', 'text': 'Hoher Besuch kommt.', 'folge': 'Er versteht.'},
    {'art': 'wirr', 'freund': 'gurke', 'fremd': 'gurke', 'text': 'Die Gurken sind heute besonders lang.'},
  ],
};

const zuzweitSzene = <String, Object?>{
  'handgriff': 'zuzweit',
  'id': 'zuzweit',
  'titel': 'Immer zwei',
  'ort': 'terrasse',
  'gaeste': [
    {'id': 'a', 'name': 'Anna', 'text': 'Anna tippt.', 'geste': 'tippen', 'falsch': 'Anna schaut weg.'},
    {'id': 'b', 'name': 'Bert', 'text': 'Bert mischt.', 'geste': 'mischen'},
    {'id': 'c', 'name': 'Cleo', 'text': 'Cleo spielt.', 'geste': 'klavier'},
    {'id': 'd', 'name': 'Dora', 'text': 'Dora hebt.', 'geste': 'heben'},
    {'id': 'e', 'name': 'Emil', 'text': 'Emil tippt auch.', 'geste': 'daumen'},
    {'id': 'f', 'name': 'Fips', 'text': 'Fips mischt auch.', 'geste': 'mischen'},
    {'id': 'g', 'name': 'Gerd', 'text': 'Gerd stimmt.', 'geste': 'drehen'},
    {'id': 'h', 'name': 'Hans', 'text': 'Hans hebt auch.', 'geste': 'heben'},
  ],
  'paare': [
    {'a': 'a', 'b': 'e', 'text': 'Zwölf Finger.'},
    {'a': 'b', 'b': 'f', 'text': 'Ein Spiel.'},
    {'a': 'c', 'b': 'g', 'text': 'Ein Klavier.'},
    {'a': 'd', 'b': 'h', 'text': 'Eine Kiste.'},
  ],
};

const ausprobierenSzene = <String, Object?>{
  'handgriff': 'ausprobieren',
  'id': 'ausprobieren',
  'titel': 'Was ist das?',
  'faelle': [
    {'id': 'tee', 'text': 'Der Bart hängt im Tee.', 'gut': 'Trocken.', 'falsch': {'dochtschere': 'Jetzt ist er halb.'}},
    {'id': 'kerze', 'text': 'Die Flamme benimmt sich nicht.'},
    {'id': 'socke', 'text': 'Ein Loch.'},
    {'id': 'handschuh', 'text': 'Zu eng.'},
    {'id': 'stiefel', 'text': 'Zu nass.'},
    {'id': 'ohr', 'text': 'Wie bitte?'},
    {'id': 'ruecken', 'text': 'Es juckt.'},
    {'id': 'nuss', 'text': 'Zu hart.'},
  ],
  'dinge': [
    {'id': 'knecht', 'name': 'Stiefelknecht', 'text': 'Ein Brett mit einer Kerbe.', 'falsch': 'Das Brett ist im Weg.'},
    {'id': 'tasse', 'name': 'Schnurrbarttasse', 'text': 'Eine Tasse mit Dach.'},
    {'id': 'rohr', 'name': 'Hörrohr'},
    {'id': 'pilz', 'name': 'Stopfpilz'},
    {'id': 'kratzer', 'name': 'Rückenkratzer'},
    {'id': 'dochtschere', 'name': 'Dochtschere'},
    {'id': 'knacker', 'name': 'Nussknacker'},
    {'id': 'weiter', 'name': 'Handschuhweiter'},
  ],
};

const treppenhausSzene = <String, Object?>{
  'handgriff': 'treppenhaus',
  'id': 'treppenhaus',
  'titel': 'Wem gehört das?',
  'tueren': [
    {'id': 'a', 'name': 'Amsel', 'farbe': '6b4a34', 'kopf': 'dutt', 'klang': '60,62,64,_', 'hoert': 'Jemand übt Klavier.', 'drin': 'metronom', 'sieht': 'Ein Metronom.', 'gut': 'Das Klavier spielt weiter.', 'falsch': 'Ein falscher Ton.'},
    {'id': 'b', 'name': 'Biber', 'farbe': '3f5a6b', 'kopf': 'muetze', 'klang': 'ding_poch,_', 'hoert': 'Es hämmert.', 'drin': 'zollstock', 'sieht': 'Ein Zollstock.', 'deko': 'stiefel'},
    {'id': 'c', 'name': 'Clown', 'farbe': '7a4e5e', 'kopf': 'locken', 'klang': 'tisch_hupe', 'hoert': 'Es hupt.'},
    {'id': 'd', 'name': 'Dachs', 'farbe': '5e6b3f', 'kopf': 'kind', 'klang': 'eigen_kicher,_,_'},
  ],
  'dinge': [
    {'id': 'noten', 'wem': 'a', 'papier': 'noten', 'zeile': '… mit beiden Händen.', 'text': 'Notenpapier.'},
    {'id': 'saege', 'wem': 'b', 'bild': 'saege', 'text': 'Eine Säge.'},
    {'id': 'nase', 'wem': 'c', 'bild': 'tomate', 'text': 'Eine Tomate zum Aufsetzen.'},
    {'id': 'blatt', 'wem': 'd', 'papier': 'lineal', 'zeile': '… sonst mache ich es eben selbst.'},
  ],
};

const regiebuchSzene = <String, Object?>{
  'handgriff': 'regiebuch',
  'id': 'regiebuch',
  'titel': 'Geschrieben, damit man schweigen kann',
  'zeichen': [
    {'id': 'bogen', 'tat': 'luft', 'text': 'Ein Bogen.', 'gut': 'Luft holen.'},
    {'id': 'punkte', 'tat': 'warten'},
    {'id': 'kringel', 'tat': 'fluestern'},
    {'id': 'dach', 'tat': 'vorhang'},
    {'id': 'sterne', 'tat': 'schnee'},
  ],
  'zeilen': [
    {'text': 'Ich laufe meinem Arzt davon.', 'zeichen': 'punkte', 'rolle': 'komiker', 'bild': 'saal'},
    {'text': 'Durch den Saal, über den Hof und wieder hinunter, weil ich den Schlüssel vergessen hatte.', 'zeichen': 'bogen', 'rolle': 'dame', 'bild': 'schloss'},
    {'text': 'Der Wolf schlief ein, und', 'zeichen': 'kringel', 'rolle': 'dame', 'bild': 'wald', 'wort': 'unterdessen'},
    {'text': 'Schüttle mein Bett gut auf.', 'zeichen': 'sterne', 'rolle': 'holle', 'bild': 'winter'},
    {'text': 'Lebt wohl, ihr alten Mauern.', 'zeichen': 'dach', 'rolle': 'graf', 'bild': 'schloss'},
    {'text': 'Ich wollte sie nicht unterbrechen.', 'zeichen': 'punkte', 'rolle': 'graf', 'bild': 'saal'},
  ],
};

const tischrundeSzene = <String, Object?>{
  'handgriff': 'tischrunde',
  'id': 'tischrunde',
  'titel': 'Unten fängt es an, nebenan hört es auf',
  'liegt': 2,
  'stapel': 'd,b,c',
  'blaetter': [
    {'id': 'z', 'zu': true},
    {'id': 'a', 'unten': 'Mein Bruder kann fliegen.'},
    {'id': 'b', 'oben': 'Aber nur die Treppe hinunter.', 'unten': 'Die Pflanze braucht kaum Wasser.'},
    {'id': 'c', 'oben': 'Sie ist aus Plastik.', 'unten': 'Ich bin pünktlich losgegangen.'},
    {'id': 'd', 'oben': 'Leider in die andere Richtung.'},
  ],
};

const anschraubenSzene = <String, Object?>{
  'handgriff': 'anschrauben',
  'id': 'anschrauben',
  'titel': 'Schilder für ein Schaltpult',
  'orte': [
    {'id': 'a', 'spur': 'lavendel', 'text': 'Hinter der Buchse steckt Lavendel.', 'hoert': 'Eine Schublade geht auf.', 'klang': 'schublade'},
    {'id': 'b', 'spur': 'lineal', 'text': 'Die Schnur ist mit dem Lineal gekürzt.', 'hoert': 'Es tickt genau im Takt.', 'klang': 'ticken'},
    {'id': 'c', 'spur': 'vogel', 'text': 'Am Stecker hängt ein Vogel aus Papier.'},
    {'id': 'd', 'text': 'Nagelneu. Den hat noch niemand benutzt.'},
  ],
  'schilder': [
    {'id': 'winkel', 'name': 'Winkel', 'ort': 'b', 'text': 'Kommt nie zu spät.', 'gut': 'Auf die Sekunde.'},
    {'id': 'falz', 'name': 'Falz', 'ort': 'c'},
    {'id': 'adele', 'name': 'Adele', 'ort': 'a'},
  ],
};

const papageiSzene = <String, Object?>{
  'handgriff': 'papagei',
  'id': 'papagei',
  'titel': 'Fünf Stimmen in einem Vogel',
  'stimmen': [
    {'id': 'tams', 'satz': '„Erst essen, dann fragen.“', 'ding': 'fischtuete', 'name': 'Frau Tams aus der Fischbude', 'text': 'Noch warm', 'gut': 'Genau so hat sie dich begrüßt'},
    {'id': 'ohlsen', 'satz': '„Mir hat keiner was gesagt.“', 'ding': 'buch', 'name': 'Frau Ohlsen mit dem Buch'},
    {'id': 'hein', 'satz': '„Ja, ja, und noch mal ja.“', 'ding': 'pantoffelspur', 'name': 'Einer, den dir keiner genannt hat'},
  ],
  'runden': [
    {'stimmen': ['tams', 'ohlsen'], 'eigen': 'Zucker!'},
    {'stimmen': ['hein'], 'eigen': 'Kuckuck! Zucker!'},
  ],
};

const fleckenprobeSzene = <String, Object?>{
  'handgriff': 'fleckenprobe',
  'id': 'fleckenprobe',
  'titel': 'Rot und braun',
  'zeug': [
    {'id': 'dose', 'name': 'Wojteks Dose', 'bild': 'dose', 'farbe': '#6B3F20', 'sorte': 'creme', 'text': 'Braun, weich, riecht nach Terpentin'},
    {'id': 'kerze', 'name': 'Rote Kerze', 'bild': 'kerze', 'farbe': '#B23A2E', 'sorte': 'wachs', 'text': 'Rot, hart, riecht nach Honig'},
  ],
  'flecken': [
    {'id': 'handschuh', 'name': 'Handschuh', 'grund': 'handschuh', 'teile': ['dose:gerieben'], 'text': 'Eingerieben, tief in den Fasern'},
    {'id': 'boden', 'name': 'Fußboden', 'grund': 'holz', 'teile': ['kerze:getropft'], 'text': 'Getropft, in runden Perlen'},
    {'id': 'deckchen', 'name': 'Tischdecke', 'grund': 'kariert', 'teile': ['kerze:gedrueckt', 'dose:getropft'], 'text': 'Beides'},
  ],
};

const gegentonSzene = <String, Object?>{
  'handgriff': 'gegenton',
  'id': 'gegenton',
  'titel': 'Echt oder aus der Box?',
  'versatz': 31,
  'laut': 0.8,
  'lautstart': 1.45,
  'laute': [
    {'id': 'wind', 'kurz': 'Wind', 'text': 'Der Wind kam aus der Box.', 'form': 'wind', 'um': 6, 'lang': 92, 'stark': 0.2, 'band': true},
    {'id': 'knall', 'kurz': 'Knall', 'text': 'Der Knall, und alles ist dunkel', 'form': 'knall', 'um': 18, 'lang': 9, 'stark': 0.95, 'klang': 'knall'},
    {'id': 'klimpern', 'kurz': 'Klimpern', 'text': 'Ein Klimpern', 'form': 'klimpern', 'um': 30, 'lang': 9, 'stark': 0.6, 'klang': 'szene_klimpern'},
    {'id': 'ruf', 'kurz': 'Ruf', 'text': 'Eine tiefe Stimme ruft', 'form': 'ruf', 'um': 41, 'lang': 9, 'stark': 0.75, 'wer': 'burgwart', 'ruf': 'Hab ich dich!'},
    {'id': 'ketten', 'kurz': 'Ketten', 'text': 'Aus der Box, nach anderthalb Minuten', 'form': 'rasseln', 'um': 56, 'lang': 20, 'stark': 0.8, 'klang': 'kette', 'band': true},
    {'id': 'tuer', 'kurz': 'Tür', 'text': 'Und unter den Ketten quietscht noch einmal die Tür.', 'form': 'quietschen', 'um': 63, 'lang': 10, 'stark': 0.45, 'klang': 'tuer_quietsch'},
    {'id': 'schrei', 'kurz': 'Schrei', 'text': 'Aus der Box, nach drei Minuten', 'form': 'schrei', 'um': 83, 'lang': 13, 'stark': 0.95, 'klang': 'szene_schrei', 'band': true},
  ],
};

const planrolleSzene = <String, Object?>{
  'handgriff': 'planrolle',
  'id': 'planrolle',
  'titel': 'Fünf Schildchen, fünf Pläne',
  'gewichte': ['tintenfass', 'skarabaeus'],
  'plaene': [
    {'id': 'suedschacht', 'bild': 'maenner', 'name': 'Südschacht', 'text': 'Zwölf winzige Männer klettern heraus.'},
    {'id': 'vorkammer', 'bild': 'waechter', 'name': 'Vorkammer', 'text': 'Zwei steinerne Wächter. Der linke schielt.'},
    {'id': 'ofenwand', 'bild': 'zwiebeln', 'name': 'Ofenwand', 'text': 'Drei runde Zeichen mit Büscheln.', 'schrift': 'Tut mir leid.'},
    {'id': 'lager', 'bild': 'zelte', 'name': 'Lager', 'text': 'Acht Zelte. In jedem brennt eine Lampe.'},
    {'id': 'zufahrt', 'bild': 'kamelpfad', 'name': 'Zufahrt', 'text': 'Sehr viel Sand, ein Lastwagen und ein beleidigtes Kamel.'},
  ],
  'rohre': [
    {'id': 'nordfluegel', 'name': 'Nordflügel', 'klappert': 'Hier steckt schon etwas. Es klappert.'},
  ],
};

const klappbuchSzene = <String, Object?>{
  'handgriff': 'klappbuch',
  'id': 'klappbuch',
  'titel': 'Wer steckt worunter?',
  'figuren': [
    {'id': 'sacht', 'kleid': 'eule', 'beine': 'luke', 'name': 'Frau Sacht', 'dazu': 'die Souffleuse', 'als': 'Die Eule', 'tut': 'Sagt fremde Sätze zu Ende.', 'text': 'Die kennt jeden Satz.', 'wer': 'milo'},
    {'id': 'krall', 'kleid': 'schneemann', 'beine': 'schnee', 'name': 'Herr Krall', 'dazu': 'von der Bühnentechnik', 'als': 'Der Schneemann', 'tut': 'Kennt Schnee nach Nummern.'},
    {'id': 'kubin', 'kleid': 'anzug', 'beine': 'heizung', 'name': 'Herr Kubin', 'dazu': 'der Hausmeister', 'als': 'Der Herr mit dem Scheitel', 'tut': 'Sagt erst Nein und klopft den Heizkörper ab.'},
    {'id': 'petersen', 'kleid': 'overall', 'beine': 'gong', 'name': 'Herr Petersen', 'dazu': 'erster Stock links', 'als': 'Der Mann im Overall', 'tut': 'Entschuldigt sich bei einem Gong.'},
  ],
  'irrt': [
    {'kopf': 'kubin', 'kleid': 'petersen', 'text': 'Der Hausmeister als Hausmeister?', 'wer': 'milo'},
  ],
};

const entlastenSzene = <String, Object?>{
  'handgriff': 'entlasten',
  'id': 'entlasten',
  'titel': 'Gegen Dale, für Dale',
  'name': 'Dale Whitmore',
  'lasten': [
    {'id': 'stiefel', 'was': 'stiefel', 'name': 'Stiefel', 'text': 'Er besitzt Cowboystiefel.', 'leicht': 'Ich trage die nie.', 'wer': 'dale'},
    {'id': 'police', 'was': 'papiere', 'name': 'Police', 'text': 'Er hat Luckys Leben versichert.'},
    {'id': 'vorhang', 'was': 'vorhanghand', 'name': 'Vorhang', 'text': 'Am Vorhang ist eine Hand mit einem breiten Ring.'},
    {'id': 'allein', 'was': 'uhr', 'name': 'Allein', 'text': 'Er war um zehn nach zwölf allein.'},
  ],
  'gegen': [
    {'was': 'leerehand', 'name': 'Leere Finger', 'text': 'An seinen Fingern steckt gar nichts.', 'gegen': 'vorhang'},
    {'was': 'laechelknopf', 'name': 'Ehrliches Gesicht', 'text': 'Ein ehrliches Gesicht.', 'falsch': 'Das wiegt leider nichts.'},
    {'was': 'preisetikett', 'name': 'Preisschild', 'text': 'Das Preisschild klebt noch an der Sohle.', 'gegen': 'stiefel'},
    {'was': 'wildlederschuh', 'name': 'Trockene Schuhe', 'text': 'Seine Schuhe waren nie im Regen.', 'gegen': 'allein'},
    {'was': 'stempel', 'name': 'Kein Stempel', 'text': 'Ohne Stempel zahlt niemand einen Cent.', 'gegen': 'police'},
  ],
  'rest': [
    {'text': 'Ein breiter Ring'},
    {'text': 'Eine große Hand'},
  ],
  'wackelt': [
    {'text': 'Bitte nicht wackeln!', 'wer': 'dale'},
  ],
};

const tastenplanSzene = <String, Object?>{
  'handgriff': 'tastenplan',
  'id': 'tastenplan',
  'titel': 'Ein Haus mit Tasten',
  'rand': 'Bitte nur einmal anschlagen.',
  'raeume': [
    {'id': 'zimmer', 'name': 'Heddas Zimmer', 'seite': 'berg', 'b': 10, 'bild': 'bett', 'text': 'Der tiefste Ton im ganzen Haus.'},
    {'id': 'schwester', 'name': 'Schwestern', 'seite': 'berg', 'b': 8, 'bild': 'schreibtisch'},
    {'id': 'tages', 'name': 'Tagesraum', 'seite': 'berg', 'b': 12, 'bild': 'klavier'},
    {'id': 'winter', 'name': 'Wintergarten', 'seite': 'berg', 'b': 9, 'bild': 'palme'},
    {'id': 'keller', 'name': 'Keller', 'seite': 'tal', 'b': 11, 'bild': 'kessel'},
    {'id': 'kueche', 'name': 'Teeküche', 'seite': 'tal', 'b': 7, 'bild': 'tassen'},
    {'id': 'eingang', 'name': 'Eingang', 'seite': 'tal', 'b': 12, 'bild': 'pforte', 'text': 'An der Pforte. Hoch und schwarz.'},
    {'id': 'terrasse', 'name': 'Terrasse', 'seite': 'tal', 'b': 9, 'bild': 'bank'},
  ],
  'hoert': 'zimmer,eingang,winter',
  'runde': [
    {'raum': 'kueche', 'text': 'Vierzig Tassen und ein Ton.'},
    {'raum': 'zimmer', 'text': 'Der tiefste, den er hat.'},
  ],
  'eile': 8,
};

const radiobauSzene = <String, Object?>{
  'handgriff': 'radiobau',
  'id': 'radiobau',
  'titel': 'Was wird woraus?',
  'teile': [
    {'was': 'batterie', 'platz': 'strom', 'name': 'Klingelbatterie', 'text': 'Die vermisst niemand.', 'wer': 'student'},
    {'was': 'socken', 'name': 'Socken', 'falsch': 'Die können leider gar nichts.', 'wer': 'student'},
    {'was': 'eierschneider', 'platz': 'antenne', 'name': 'Eierschneider', 'falsch': 'Dort schneidet er nur die Luft in Scheiben.', 'wer': 'student'},
    {'was': 'trichter', 'platz': 'lautsprecher', 'name': 'Blechtrichter'},
    {'was': 'kristall', 'platz': 'detektor', 'name': 'Kristall aus der Manteltasche'},
    {'was': 'loeffel', 'name': 'Suppenlöffel'},
  ],
  'plaetze': 'antenne,lautsprecher,strom,detektor',
  'plus': 'rechts',
  'saat': 5,
  'zittern': 2,
  'flecken': [
    {'richtig': true, 'klang': 'quelle_grammophon', 'text': 'Buonasera!'},
    {'klang': 'quelle_pfeifton', 'hoehe': 0.8, 'text': 'Hier pfeift es.'},
    {'klang': 'quelle_funk', 'text': 'Hier knackt es.'},
  ],
  'wackelt': [
    {'text': 'Da war jemand!', 'wer': 'student'},
  ],
};

const kopfhoererSzene = <String, Object?>{
  'handgriff': 'kopfhoerer',
  'id': 'kopfhoerer',
  'titel': 'Fünf Regler',
  'regler': [
    {'nr': '3', 'ort': 'foyer', 'name': 'Foyer', 'text': 'Achtzig Leute, die alle gleichzeitig nicht husten', 'dazu': 'Einer wickelt ein Bonbon aus.', 'wer': 'hedda'},
    {'nr': '5', 'ort': 'studio', 'name': 'Studio eins', 'text': 'Neun Stühle, einer davon wackelt'},
    {'nr': '8', 'ort': 'bergstation', 'name': 'Bergstation', 'text': 'Ein Seil, das singt', 'wackelt': true},
    {'nr': '9', 'ort': 'telefon', 'name': 'Telefonleitungen', 'text': 'Fünfmal Tuten'},
    {'nr': '12', 'ort': 'kabine', 'name': 'Kabine', 'text': 'Ein einzelner Mensch, der zu hoch atmet', 'leise': true},
  ],
  'bilder': 'telefon,foyer,kabine,bergstation,studio',
  'ganz': 'Fünf Schilder kleben.',
};

const hausstromSzene = <String, Object?>{
  'handgriff': 'hausstrom',
  'id': 'hausstrom',
  'titel': 'Fünf Sicherungen',
  'leitungen': [
    {'geraet': 'kuehlschrank', 'name': 'Kühlschrank', 'zettel': 'Weint im Sommer und brummt im Winter', 'aus': 'Der Kühlschrank seufzt.'},
    {'geraet': 'fahrstuhl', 'name': 'Fahrstuhl', 'zettel': 'Geht hinauf und kommt nie an', 'aus': 'Im Schacht wird es finster.'},
    {'geraet': 'laterne', 'name': 'Laterne', 'zettel': 'Steht die ganze Nacht im Hof und wartet auf niemanden', 'aus': 'Man sieht die Sterne.'},
    {'geraet': 'heizkessel', 'name': 'Heizkessel', 'zettel': 'Wärmt das ganze Haus und will keinen Dank', 'aus': 'Das Feuer legt sich.'},
    {'geraet': 'klingel', 'name': 'Klingeln', 'zettel': 'Meldet Besuch, meistens falschen', 'aus': 'Es läutet nicht mehr.'},
  ],
  'haus': 'fahrstuhl,kuehlschrank,laterne,heizkessel,klingel',
  'zuletzt': 'fahrstuhl',
  'frage': 'Jetzt bleibt eine draußen, die vom Fahrstuhl.',
  'falsch': 'Die nicht.',
  'ganz': 'Die bleibt draußen.',
};

const zeichenspracheSzene = <String, Object?>{
  'handgriff': 'zeichensprache',
  'id': 'zeichensprache',
  'titel': 'Ohne Ton',
  'wer': 'hedda',
  'zeichen': [
    {'id': 'vogel', 'name': 'Vogel', 'text': 'Das ist ein Schnabel.', 'da': 'Ein Kind macht mit.'},
    {'id': 'still', 'name': 'ganz still', 'text': 'Ein Finger genügt.'},
    {'id': 'danke', 'name': 'danke schön', 'text': 'Höflich.'},
    {'id': 'springt', 'name': 'er springt', 'text': 'Hopp.'},
    {'id': 'beifall', 'name': 'Beifall', 'text': 'Alle Finger wackeln.'},
  ],
  'satz': 'vogel,springt,still,beifall,danke',
  'anfang': 'Schau genau hin.',
  'danach': 'Jetzt du.',
  'falsch': ['Das hieß Gurke.', 'Das hieß gar nichts.'],
  'ganz': 'Kein Wort zu viel.',
};

const querschnittSzene = <String, Object?>{
  'handgriff': 'querschnitt',
  'id': 'querschnitt',
  'titel': 'Das Haus bei Nacht',
  'form': 'haus',
  'plaetze': [
    {'raum': 'bett', 'text': 'Oben, im Bett', 'wer': 'hedda', 'geste': 'schlafen', 'sagt': 'Ich habe geschlafen.', 'nein': 'Hier ist kein Kissen.', 'da': 'Sie schläft schon wieder.'},
    {'raum': 'tuer', 'text': 'Oben, vor der Tür', 'wer': 'enzo', 'sagt': 'Ich stand Wache.'},
    {'raum': 'kueche', 'text': 'In der Küche', 'wer': 'bruno', 'sagt': 'Ich hatte Hunger.'},
    {'raum': 'karten', 'text': 'Am Kartentisch'},
  ],
  'anfang': 'Drei Leute, vier Zimmer.',
  'falsch': 'Hier war jemand anders.',
  'ganz': 'Alle stehen.',
};

const haelftenSzene = <String, Object?>{
  'handgriff': 'haelften',
  'id': 'haelften',
  'titel': 'Halbe Sätze',
  'auftrag': 'Leg sie zusammen.',
  'paare': [
    {'links': '„Ich komme nicht …“', 'rechts': '„… ohne Kuchen.“'},
    {'links': '„Der Hund muss weg …“', 'rechts': '„… von der Heizung.“'},
    {'links': '„Lass mich nie wieder …“', 'rechts': '„… so lange auf dich warten.“'},
    {'links': '„Du bist mir zu …“', 'rechts': '„… wenig hier.“'},
  ],
  'anfang': 'Vier Blätter liegen da.',
  'falsch': 'Da stolpert etwas.',
  'ganz': 'So war es gemeint.',
};

const kerbzettelSzene = <String, Object?>{
  'handgriff': 'kerbzettel',
  'id': 'kerbzettel',
  'titel': 'Der Kerbzettel',
  'auftrag': 'Leg die Stücke zusammen.',
  'spalten': 4,
  'lose': 2,
  'rest': true,
  'wappen': true,
  'jahre': '1891,1927,1961,0',
  'stuecke': [
    {'text': 'We', 'jahr': 1927, 'dazu': 'Von damals.'},
    {'text': 'never lie. We', 'jahr': 0, 'dazu': 'Ganz frisch.'},
    {'text': 'only cut. What', 'jahr': 0, 'sagt': 'Das dritte Stück.', 'dazu': 'Auch frisch.'},
    {'text': 'we leave out is no', 'jahr': 1891, 'sagt': 'Der Zacken greift.', 'dazu': 'Uralt.'},
  ],
  'anfang': 'Merle hält den Atem an.',
  'faecher': 'Merle klappt einen Fächer auf.',
  'zuerst': 'Das älteste stammt aus der Mitte.',
  'zuletzt': 'Der Anfang kam zuletzt.',
};

const scherenschnittSzene = <String, Object?>{
  'handgriff': 'scherenschnitt',
  'id': 'scherenschnitt',
  'titel': 'Das Loch',
  'auftrag': 'Zähl ab, wer fehlt.',
  'motiv': 'hedda',
  'reihe': 'Gerda, Ilse, ich, Traudl, ?, Rosi, Annegret',
  'anfang': 'Von links nach rechts.',
  'loch': 'Hier fehlt jemand.',
  'schere': 'Jetzt du.',
  'abgesetzt': 'Das sieht man.',
  'glatt': 'In einem Zug.',
  'kerben': 'Mit Kerben.',
};

const landkarteSzene = <String, Object?>{
  'handgriff': 'landkarte',
  'id': 'landkarte',
  'titel': 'Fünf Zeichen',
  'auftrag': 'Leg jedes Zeichen an seinen Platz.',
  'anfang': 'Fast alles ist verblasst.',
  'ort': '33,49,Unterschartental',
  'wald': '12,32,12;10,46,9',
  'wort': 'höhe',
  'nirgends': 'Hier fährt nichts mit Kästchen.',
  'rest': 'Eins bleibt übrig.',
  'fetzen': 'Da klemmt etwas.',
  'zeichen': [
    {'id': 'bahn', 'art': 'zug', 'wo': '65,18;56,21;50,28;55,35;48,40;40,42;35,48', 'text': 'Dicke Linie: Eisenbahn', 'da': 'Endstation.'},
    {'id': 'weg', 'art': 'wanderer', 'wo': '31,49;25,45;20,40;13,39;9,33;14,27;12,20', 'text': 'Gestrichelt: Wanderweg', 'da': 'In den Wald.'},
    {'id': 'haus', 'art': 'huette', 'wo': '22,32;40,24', 'text': 'Kleines Haus: Schutzhütte', 'da': 'Zwei Lichter.'},
    {'id': 'kasten', 'art': 'seilbahn', 'text': 'Mit Kästchen: Materialseilbahn', 'da': 'Über die Kante.'},
    {'id': 'ente', 'art': 'ente', 'wo': '52,49', 'text': 'Ente: Badesee, geschlossen', 'da': 'Sie ist da.'},
  ],
};

const stoppuhrSzene = <String, Object?>{
  'handgriff': 'stoppuhr',
  'id': 'stoppuhr',
  'titel': 'Vierzig Uhren',
  'auftrag': 'Miss nach.',
  'anfang': 'Drück, wenn es schlägt.',
  'gleich': 'Alle gleich spät.',
  'frage': 'Nach wem gehen sie?',
  'wem': 'radio',
  'ja': 'Nach dem Radio.',
  'nein': 'Dann wären sie pünktlich.',
  'werke': [
    {'id': 'kirche', 'nach': 0},
    {'id': 'telefon', 'nach': 0, 'text': 'Pünktlich.'},
    {'id': 'kuckuck', 'nach': 5, 'text': 'Der Kuckuck kommt spät.'},
    {'id': 'mond', 'nach': 5, 'text': 'Der Mond auch.'},
    {'id': 'standuhr', 'nach': 5, 'text': 'Das Rathaus auch.'},
    {'id': 'radio', 'nach': 5, 'text': 'Und das Radio.'},
  ],
};

const tischdeckenSzene = <String, Object?>{
  'handgriff': 'tischdecken',
  'id': 'tischdecken',
  'titel': 'Wie viele Teller?',
  'auftrag': 'Deck die Tafel.',
  'gaeste': ['petersen', 'yilmaz', 'sommerfeld', 'brenner', 'milo', 'kubin', 'marlies', 'ich'],
  'anfang': 'Wer wohnt da eigentlich?',
  'fenster': [
    {'id': 'dritter', 'leute': ['brenner', 'milo'], 'text': 'Oben wohnen zwei.'},
    {'id': 'zweiter', 'leute': ['sommerfeld'], 'ding': 'klavier', 'text': 'Ein Klavier mit einer Dame.'},
    {'id': 'links', 'leute': ['petersen'], 'text': 'Links Petersen.'},
    {'id': 'rechts', 'leute': ['yilmaz'], 'text': 'Rechts Yilmaz.'},
    {'id': 'unten', 'leute': ['kubin'], 'text': 'Unten Kubin.'},
    {'id': 'keller', 'leute': <String>[], 'ding': 'kessel', 'text': 'Der Kessel.'},
  ],
  'zuwenig': 'Da fehlt noch jemand.',
  'mitte': 'Und dann einen mehr.',
  'hocker': 'Das Klavier isst nicht mit.',
  'stimmt': 'Stimmt.',
  'loeffel': 'Jetzt die Löffel.',
  'servietten': 'Und die Servietten.',
  'gedeckt': 'Gedeckt.',
};

const zweimondeSzene = <String, Object?>{
  'handgriff': 'zweimonde',
  'id': 'zweimonde',
  'titel': 'So schnell geht kein Mond',
  'auftrag': 'Stell den Mond dahin, wo man ihn gesehen hat.',
  'anfang': 'Ein Karton wird zum Theater.',
  'falsch': 'Dort hat ihn niemand gesehen.',
  'seite': 'Falsch herum.',
  'zugleich': 'Er ist doch schon unten.',
  'doppelt': 'Es sind zwei.',
  'welche': 'Wo war der andere?',
  'nein': 'Das war der erste.',
  'zwei': 'Zwei Abende.',
  'sichtungen': [
    {'id': 'wetter', 'um': '20.00', 'ort': 'fundus', 'bauch': 'links', 'text': 'Acht Uhr, im Fundus.', 'gut': 'Unter dem Dach.'},
    {'id': 'walter', 'um': '21.00', 'ort': 'foyer', 'bauch': 'links', 'text': 'Neun Uhr, am Kuchen.'},
    {'id': 'enzo', 'um': '21.15', 'ort': 'saal', 'bauch': 'rechts', 'text': 'Viertel nach neun, im Saal.'},
    {'id': 'umschlag', 'um': '21.30', 'ort': 'unten', 'bauch': 'links', 'text': 'Halb zehn, unter die Bühne.'},
    {'id': 'milo', 'um': '21.30', 'ort': 'strasse', 'bauch': 'rechts', 'text': 'Halb zehn, draußen.'},
  ],
};

const krapfenSzene = <String, Object?>{
  'handgriff': 'krapfen',
  'id': 'krapfen',
  'titel': 'In welchem ist der Senf?',
  'auftrag': 'Iss alle, nur nicht den mit dem Senf.',
  'wer': 'milo',
  'aussehen': {'coat': '#2f5a8a', 'hair': '#5b3a22', 'hat': 'cap', 'build': 'child', 'gender': 'm'},
  'senf': 'ohne',
  'anfang': 'Er liegt nicht am Rand.',
  'pech': 'Senf.',
  'neu': 'Ein neues Blech.',
  'uebrig': 'Einer liegt noch da.',
  'krapfen': [
    {'id': 'zucker', 'text': 'Zucker bis an die Ohren.'},
    {'id': 'glasur', 'text': 'Die Glasur knackt.'},
    {'id': 'ohne'},
    {'id': 'kirsche', 'text': 'Erst die Kirsche.'},
  ],
};

const steckdosenSzene = <String, Object?>{
  'handgriff': 'steckdosen',
  'id': 'steckdosen',
  'titel': 'Zu viel für eine Steckdose',
  'grenze': 3500,
  'hell': 'Es bleibt hell.',
  'zuviel': 'Einer von den dreien ist unschuldig.',
  'wieder': 'Noch einmal.',
  'knall': 'Genau wie um zwei vor zwölf.',
  'geraete': [
    {'id': 'teekocher', 'watt': 1800, 'fest': true},
    {'id': 'kaffee', 'watt': 1400, 'text': 'Sie gurgelt.'},
    {'id': 'handy', 'watt': 20, 'text': 'Drei Prozent.'},
    {'id': 'verstaerker', 'watt': 600, 'text': 'Er brummt.'},
    {'id': 'kette', 'watt': 40, 'text': 'Sie gibt sich Mühe.'},
  ],
};

const milchglasSzene = <String, Object?>{
  'handgriff': 'milchglas',
  'id': 'milchglas',
  'titel': 'Durch eine geschlossene Tür',
  'bleibt': 'rieke',
  'aussehen': {
    'rieke': {'coat': '#6b5a3a', 'hair': '#3a2a22', 'gender': 'w'},
    'milo': {'coat': '#a8542f', 'hair': '#b06a2c', 'build': 'child', 'gender': 'm'},
  },
  'falsch': 'Ich auch?',
  'allein': 'Jetzt steht nur noch eine da.',
  'damals': 'Dieselbe Tür, früher.',
  'heute': 'Dann ist wieder Abend.',
  'stimmt': 'Drinnen hebt jemand den Kopf.',
  'schatten': [
    {'id': 'mandel', 'text': 'Drinnen kommt an: Wir klagen alle!'},
    {'id': 'noack', 'text': 'Drinnen kommt an: Kein Geld mehr!'},
    {'id': 'milo', 'text': 'Drinnen kommt an: Wir sind wütend!', 'wieder': 'Milo schaut noch einmal herein.'},
  ],
  'worte': [
    {'text': 'Guten Abend.', 'sagt': 'Das stimmt auf die Minute.'},
    {'text': 'Guten Morgen.', 'gut': true},
    {'text': 'Ist da jemand?', 'sagt': 'Das fragt sie sich auch.'},
  ],
};

const fragestreifenSzene = <String, Object?>{
  'handgriff': 'fragestreifen',
  'id': 'fragestreifen',
  'titel': 'Die richtige Frage',
  'wer': 'zofe',
  'aussehen': {'coat': '#9BB0C4', 'hair': '#a04a2c', 'gender': 'w', 'hat': 'bun'},
  'stimmt': 'Die Schlüssel klirren nicht mehr.',
  'streifen': [
    {'id': 'wort', 'worte': [
      {'id': 'papier', 'text': 'Welches Papier', 'richtig': true},
      {'id': 'womit', 'text': 'Womit'},
      {'id': 'oft', 'text': 'Wie oft'},
      {'id': 'warum', 'text': 'Warum'},
    ]},
    {'id': 'wer', 'worte': [
      {'id': 'crane', 'text': 'hat Mr Crane', 'richtig': true},
      {'id': 'katze', 'text': 'hat die Katze'},
      {'id': 'lord', 'text': 'hat Seine Lordschaft'},
    ]},
    {'id': 'tat', 'worte': [
      {'id': 'geschnitten', 'text': 'am Mittwoch geschnitten?', 'richtig': true},
      {'id': 'gefressen', 'text': 'am Mittwoch gefressen?'},
    ]},
  ],
  'sagt': [
    {'wenn': {'wort': 'papier', 'wer': 'katze', 'tat': 'gefressen'}, 'text': 'Den Speiseplan. Nur die Ecke mit dem Fisch.'},
    {'wenn': {'wer': 'katze'}, 'text': 'Das sagt sie keinem.'},
    {'wenn': {}, 'text': 'Das hat noch niemand gefragt.'},
  ],
};

const kuerzenSzene = <String, Object?>{
  'handgriff': 'kuerzen',
  'id': 'kuerzen',
  'titel': 'Der Abend, der Reihe nach',
  'auftrag': 'Welcher Satz kommt als Nächstes?',
  'aussehen': {'hair': '#8d857a', 'gender': 'm', 'feature': 'Brille'},
  'zulang': 'Kürzer!',
  'fehlt': ['Da fehlt etwas.'],
  'weg': 'Es knackt.',
  'wieder': 'Na endlich.',
  'saetze': [
    {'id': 'dolch', 'lang': 'Also, ich drücke so ganz nebenbei den Theaterdolch an, und er klickt sogar richtig nett.', 'kurz': 'Ich drücke den Theaterdolch an, er klickt.', 'gut': 'Er klickt.'},
    {'id': 'tausch', 'lang': 'Jemand, weiß der Himmel wer, legt ganz heimlich den echten Brieföffner an seine Stelle.', 'kurz': 'Jemand legt den echten Brieföffner an seine Stelle.', 'frueh': 'An wessen Stelle?'},
    {'id': 'hand', 'lang': 'Seine Hand, Chef, rutscht dann ganz langsam von der Lehne.', 'kurz': 'Seine Hand rutscht von der Lehne.', 'gut': 'Ich weiß.', 'frueh': 'Halt.'},
  ],
};

const drahtschattenSzene = <String, Object?>{
  'handgriff': 'drahtschatten',
  'id': 'drahtschatten',
  'titel': 'Donnerstag, der Reihe nach',
  'auftrag': 'Dreh den Draht.',
  'kopf': 'Protokoll',
  'ordnung': 'Jetzt die Reihenfolge.',
  'stimmt': 'Es stimmt.',
  'figuren': [
    {'id': 'hammer', 'motiv': 'hammer', 'text': 'Clara nimmt den Hammer.', 'gut': 'Der Hammer.'},
    {'id': 'grammophon', 'motiv': 'grammophon', 'text': 'Sie stellt die Musik an.', 'frueh': 'Das Kissen war schon leer.'},
    {'id': 'kurbel', 'motiv': 'kurbel', 'text': 'Sie dreht die Kurbel am Telefon.', 'gut': 'Das Telefon.', 'frueh': 'Noch nicht.'},
    {'id': 'siegel', 'motiv': 'siegel', 'text': 'Sie schließt die Tür.', 'frueh': 'Erst klingelte es.'},
  ],
};

const magnettafelSzene = <String, Object?>{
  'handgriff': 'magnettafel',
  'id': 'magnettafel',
  'titel': 'Der Ablaufplan',
  'auftrag': 'Häng die Magnete zurück.',
  'tanz': 'Nicht an die Wand!',
  'haengt': 'Alles hängt!',
  'zettel': [
    {'id': 'nachtisch', 'um': '21.00', 'text': 'Nachtisch', 'bild': 'eisbecher', 'spur': 'sahne', 'gut': 'Der zweite!', 'falsch': 'Da ist Sahne!'},
    {'id': 'pause', 'um': '21.30', 'text': 'Pause zum Aufatmen', 'bild': 'teetasse'},
    {'id': 'kerzen', 'um': '22.00', 'text': 'Herr Schneider zündet die Kerzen an', 'bild': 'kerze', 'spur': 'leuchter', 'falsch': 'Drei Arme!'},
    {'id': 'kamin', 'um': '23.30', 'text': 'Kamin', 'bild': 'scheit', 'spur': 'russ'},
    {'id': 'torte', 'um': '00.00', 'text': 'Torte', 'bild': 'torte', 'spur': 'hut', 'falsch': 'Da ist ein Hut!'},
    {'id': 'aufraeumen', 'um': '00.30', 'text': 'Aufräumen', 'bild': 'muellsack'},
  ],
};

const protokollSzene = <String, Object?>{
  'handgriff': 'protokoll',
  'id': 'protokoll',
  'titel': 'Was wirklich war',
  'auftrag': 'Tippe das Protokoll.',
  'kopf': 'Punkt eins: Was wirklich war.',
  'rand': 'Halt!',
  'klemmt': 'Verhakt!',
  'trocken': 'Das Band ist müde!',
  'zart': 'Viel zu zart!',
  'saetze': [
    {'id': 'kiste', 'text': 'Ottilie gräbt Albert ein, schreibt einen Brief und zieht fort.', 'gut': 'Eingegraben!'},
    {'id': 'fruehstueck', 'text': 'Albert wacht auf, bevor ihn jemand weckt, und geht frühstücken.', 'frueh': 'Noch nicht!'},
    {'id': 'loch', 'text': 'Rüdiger findet ein Loch und bittet darum, dass eine Zeile verschwindet.', 'frueh': 'Moment!'},
    {'id': 'sitzung', 'text': 'Halm liest die obere Hälfte vor, und Hilde erklärt den Namen.', 'gut': 'Elf Minuten!'},
    {'id': 'frage', 'text': 'Jemand fragt.', 'gut': 'Der hält!', 'frueh': 'Nein!'},
  ],
};

const diktatSzene = <String, Object?>{
  'handgriff': 'diktat',
  'id': 'diktat',
  'titel': 'Der ganze Sachverhalt',
  'auftrag': 'Diktiere, was geschah.',
  'kopf': 'Sachverhalt',
  'schnell': 'Langsam.',
  'halb': 'Punkt?',
  'offen': 'Da stimmt etwas nicht.',
  'falsch': ['Das stimmt so.'],
  'saetze': [
    {'id': 'taler', 'kurz': 'Der Taler', 'text': 'Beim großen Gelächter verschwand der Taler aus Versehen in einer Strickjacke.', 'gut': 'Ach so, der Taler.', 'hoert': 'Beim großen Gelächter verschwand der Falter aus Versehen in einer Strickjacke.'},
    {'id': 'heft', 'kurz': 'Das Heft', 'text': 'Merle fand in ihrem Heft einen halben Satz und bekam Angst.', 'gut': 'Kein Schatz.', 'frueh': 'Welches Heft?', 'hoert': 'Merle fand in ihrem Heft einen halben Schatz und bekam Angst.'},
    {'id': 'zwei', 'kurz': 'Zwei Minuten', 'text': 'Sie legte ihn trotzdem zurück, zwei Minuten zu früh.', 'gut': 'Zu früh.'},
    {'id': 'ganz', 'kurz': 'Der ganze Satz', 'text': 'Heute früh um sieben hat er ihr den ganzen Satz vorgelesen.', 'gut': 'Den ganzen.', 'frueh': 'Heute?'},
  ],
};

const dienstSzene = <String, Object?>{
  'handgriff': 'dienst',
  'id': 'dienst',
  'titel': 'Der wahre Mittwoch',
  'auftrag': 'Geh den Abend nach.',
  'kopf': 'Mittwoch',
  'klirrt': 'Das hat man oben gehört.',
  'zeilen': [
    {'id': 'tee', 'was': 'tee', 'um': '10.00', 'text': 'Tee ins Arbeitszimmer.', 'gut': 'Heiß.', 'nie': 'Keine Milch.'},
    {'id': 'loeffel', 'was': 'loeffel', 'um': '10.30', 'text': 'Zwölf Löffel bereitlegen.', 'gut': 'Zwölf.', 'frueh': 'Erst der Tee.'},
    {'id': 'schluessel', 'was': 'schluessel', 'um': '11.05', 'text': 'Durch die Halle. Leise.', 'gut': 'Fast kein Laut.'},
    {'id': 'donner', 'was': 'donner', 'um': '11.10', 'text': 'Zum Donner.', 'gut': 'Dunkel.', 'frueh': 'Noch ist es still.'},
    {'id': 'lampen', 'was': 'lampen', 'um': '11.20', 'text': 'Alle Lampen anzünden. Eine nicht.', 'gut': 'Vier Lampen.', 'nie': 'Diese nicht.'},
    {'id': 'silber', 'was': 'silber', 'um': '11.25', 'text': 'Silber zu Silber.', 'gut': 'Es glänzt.'},
    {'id': 'kissen', 'was': 'kissen', 'um': '11.35', 'text': 'Das Kissen aufschütteln.', 'gut': 'Rund.'},
    {'id': 'klopfen', 'was': 'klopfen', 'um': '11.40', 'text': 'Anklopfen. Zweimal.', 'gut': 'Niemand.'},
  ],
};

const souffleurSzene = <String, Object?>{
  'handgriff': 'souffleur',
  'id': 'souffleur',
  'titel': 'Der leise König',
  'auftrag': 'Flüstere, was fehlt.',
  'karten': [
    {'id': 'fenster', 'geste': 'fenster', 'text': 'Macht die Fenster auf.', 'tut': 'Zwei Flügel gehen auf.'},
    {'id': 'furcht', 'geste': 'drohen', 'text': 'Man soll mich fürchten.', 'tut': 'Eine Faust.', 'falsch': 'Zu laut für hier.'},
    {'id': 'krone', 'geste': 'krone', 'text': 'Wer kennt mich ohne Krone?', 'tut': 'Die Krone kommt ab.', 'pause': true},
    {'id': 'platz', 'geste': 'platz', 'text': 'Dann setz dich zu mir.', 'tut': 'Da ist noch Platz.'},
  ],
  'psst': 'Pst.',
  'falsch': ['Das kommt später.'],
};

const comicSzene = <String, Object?>{
  'handgriff': 'comic',
  'id': 'comic',
  'titel': 'Der Weg des Blattes',
  'auftrag': 'Kleb ein, was als Nächstes kam.',
  'ort': 'schnee',
  'quietscht': 'Quietsch.',
  'bilder': [
    {'id': 'brief', 'was': 'brief', 'text': 'Es kommt Post', 'gut': 'Schwarze Tinte.'},
    {'id': 'tuch', 'was': 'taschentuch', 'text': 'Jemand putzt', 'gut': 'Sauber.', 'frueh': 'Erst die Post.'},
    {'id': 'zehen', 'was': 'zehen', 'text': 'Jemand schleicht', 'gut': 'Leise.', 'frueh': 'Erst der Staub.'},
    {'id': 'tuer', 'was': 'tuer', 'text': 'Eine Tür geht zu', 'gut': 'Noch leiser.', 'frueh': 'Die Tür steht noch offen.'},
    {'id': 'wiegen', 'was': 'wiegen', 'text': 'Jemand wiegt etwas', 'gut': 'Zu leicht.'},
    {'id': 'karl', 'was': 'seilbahn', 'text': 'Jemand hält eine Tür auf', 'gut': 'Danke.', 'frueh': 'Erst die andere Tür.'},
  ],
};

const knuellSzene = <String, Object?>{
  'handgriff': 'knuell',
  'id': 'knuell',
  'titel': 'Dürfte ich',
  'auftrag': 'Streich die Blätter glatt.',
  'blaetter': [
    {'id': 'gruss', 'papier': 'karo', 'text': 'Guten Morgen, Herr Schneider.', 'gut': 'Damit fängt es an.', 'falsch': [{'text': 'Hallo, Sie da!', 'sagt': 'Lieber nicht.'}, {'text': 'Sehr geehrte Schatulle,', 'sagt': 'Sie antwortet nicht.'}]},
    {'id': 'leid', 'papier': 'serviette', 'text': 'Es tut mir leid.', 'gut': 'Der ist es.', 'frueh': 'Erst der Gruß.', 'falsch': [{'text': 'Es war der Kerzenständer.', 'sagt': 'Der war es nicht.'}]},
    {'id': 'frage', 'papier': 'skizze', 'text': 'Dürfte ich vielleicht einmal Ihre Schatulle zeichnen?', 'gut': 'Ein Fragezeichen.', 'frueh': 'Die Frage kommt zum Schluss.', 'falsch': [{'text': 'Dürfte ich vielleicht', 'sagt': 'Da hört es auf.'}, {'text': 'Ich zeichne jetzt.', 'sagt': 'Das ist keine Frage.'}]},
  ],
  'fremde': [{'id': 'drache', 'papier': 'tuete', 'text': 'Ein Drache.'}],
  'reisst': 'Ratsch.',
  'unterschrift': 'Fatma',
};

const blitzSzene = <String, Object?>{
  'handgriff': 'blitz',
  'id': 'blitz',
  'titel': 'Wer geht da?',
  'auftrag': 'Blitze, sobald die Tür aufgeht.',
  'gaenge': [
    {'wer': 'annika', 'name': 'Annika', 'uhr': [23, 50], 'ruf': 'Los!', 'text': 'Annika geht.'},
    {'wer': 'annika', 'name': 'Annika', 'uhr': [23, 51], 'zurueck': true, 'text': 'Annika kommt.'},
    {'wer': 'azad', 'name': 'Azad', 'uhr': [23, 52], 'art': 'klemmt', 'traegt': 'tasche', 'gang': 'gummi', 'text': 'Azad hängt fest.'},
    {'wer': 'emre', 'name': 'Emre', 'uhr': [23, 52], 'art': 'sucht', 'text': 'Emre sucht.'},
    {'wer': 'azad', 'name': 'Azad', 'uhr': [23, 53], 'art': 'zoegert', 'traegt': 'handy', 'text': 'Azad zögert.'},
    {'wer': 'kamil', 'name': 'Kamil', 'uhr': [23, 56], 'art': 'schleicht', 'traegt': 'licht', 'gang': 'socke', 'text': 'Kamil schleicht.'},
  ],
  'suppe': 'Suppe.',
  'falsch': ['Mauer.'],
};

const kettenSzene = <String, Object?>{
  'handgriff': 'kette',
  'id': 'kette',
  'titel': 'Alle an ein Kabel',
  'auftrag': 'Frag sie, wo sie stehen wollen.',
  'leute': [
    {'id': 'enzo', 'name': 'Enzo', 'wunsch': 'Ganz vorn.', 'text': 'Enzo hält.'},
    {'id': 'frank', 'name': 'Frank', 'wunsch': 'Hinter Enzo.', 'falsch': 'Frank greift daneben.'},
    {'id': 'station', 'name': 'Station drei', 'gruppe': true, 'wunsch': 'In die Mitte.'},
    {'id': 'merle', 'name': 'Merle', 'wunsch': 'Neben den Burgwart.'},
    {'id': 'burgwart', 'name': 'Burgwart', 'wunsch': 'Ganz hinten.'},
  ],
  'falsch': ['Da reißt es.'],
};

const kasseSzene = <String, Object?>{
  'handgriff': 'kasse',
  'id': 'kasse',
  'titel': 'Kassensturz',
  'auftrag': 'Zähl nach.',
  'ende': 'Alles wieder da.',
  'falsch': ['Nein, nein.'],
  'gang': 'Hör auf die Schritte.',
  'klebt': 'Da klebt sie.',
  'haufen': [
    {'id': 'eintritt', 'name': 'Eintritt', 'worin': 'korb', 'soll': [2, 1, 0, 3, 0, 0, 0, 1], 'fremd': ['knopf'], 'text': 'Das Körbchen.', 'fund': 'Ein Knopf.', 'gut': 'Stimmt.'},
    {'id': 'hilde', 'name': 'Hilde', 'worin': 'teller', 'soll': [0, 1, 0, 2, 0, 0, 4, 1], 'ist': [0, 1, 0, 2, 0, 0, 3, 1], 'schein': 10, 'gut': 'Hier fehlt eins.'},
  ],
  'gaenger': [
    {'wer': 'hannes', 'gang': 'stiefel', 'klang': 'regung_geschirr', 'wo': 'guertel', 'wort': 'Klapper!', 'sohle': 'stiefel', 'klebt': 'blatt', 'text': 'Nur ein Blatt.'},
    {'wer': 'hilde', 'gang': 'schlappen', 'klang': 'muenze', 'wo': 'links', 'wort': 'Klick!', 'sohle': 'pantoffel', 'hat': true, 'text': 'Da ist sie.'},
  ],
};

/// Vier Streifen, die an drei Kanten zusammenpassen.
const streifenSzene = <String, Object?>{
  'handgriff': 'streifen',
  'id': 'streifen',
  'titel': 'Vier schmale Streifen',
  'auftrag': 'Füge die vier Streifen zusammen.',
  'bild': 'maschine',
  'zeilen': ['In dieser Zeit hat nie ein Blatt gefehlt.', 'Auch das letzte hat nicht sie hinausgetragen.', 'Das weiß ich, denn ich habe es gehört.', 'Ich bitte das Haus, sie zu behalten.'],
};

/// Sechs Dinge wollen Strom, vier dürfen.
const sicherungsSzene = <String, Object?>{
  'handgriff': 'sicherungen',
  'id': 'sicherungen',
  'titel': 'Zehn und nicht mehr',
  'auftrag': 'Vier Dinge sollen laufen, ohne dass es knallt.',
  'grenze': 10,
  'anzahl': 4,
  'knall': ['Es knallt.', 'Es knallt noch einmal.'],
  'verbraucher': [
    {'id': 'kette', 'name': 'Lichterkette', 'braucht': 1, 'text': 'Oh.'},
    {'id': 'kessel', 'name': 'Punschkessel', 'braucht': 7, 'text': 'Es blubbert.'},
    {'id': 'kuehlschrank', 'name': 'Kühlschrank', 'braucht': 3, 'text': 'Er schüttelt sich.'},
    {'id': 'treppe', 'name': 'Treppe', 'braucht': 4, 'text': 'Es wird hell.'},
    {'id': 'strahler', 'name': 'Heizstrahler', 'braucht': 8, 'text': 'Es knistert.'},
    {'id': 'verstaerker', 'name': 'Verstärker', 'braucht': 2, 'text': 'Er brummt.'},
  ],
};

/// Ein Tag und eine Nacht auf der Rolle eines Temperaturschreibers.
const kurvenSzene = <String, Object?>{
  'handgriff': 'kurve',
  'id': 'kurve',
  'titel': 'Was die Nadel weiß',
  'auftrag': 'Steck die Fähnchen an die richtigen Stellen.',
  'von': 14,
  'bis': 31,
  'falsch': ['Da war es einfach nur warm.'],
  'merkmale': [
    {'id': 'handschuhe', 'art': 'dellen', 'um': 15.5, 'lang': 1.5, 'tief': 0.18, 'n': 3, 'name': 'Handschuhe', 'text': 'Drei nasse Handschuhe, einer nach dem anderen.', 'gut': 'Für jeden eine Delle.'},
    {'id': 'staub', 'art': 'krakel', 'um': 20.5, 'lang': 0.5, 'tief': 0.16, 'name': 'Staubtuch', 'text': 'Jemand hat das Kästchen abgestaubt.', 'gut': 'Sie ist kitzlig.'},
    {'id': 'nacht', 'art': 'stufe', 'um': 22, 'lang': 0.3, 'tief': 0.14, 'gut': 'Hier wurde zurückgedreht.'},
    {'id': 'kalt', 'art': 'absturz', 'um': 27, 'lang': 0.34, 'tief': 0.42, 'name': 'Kalt!', 'text': 'Wo wurde es im ganzen Haus kalt?', 'gut': 'Um drei.'},
  ],
};

/// Eine Torte mit Zinnen, zu zweit durch die ganze Burg.
const trageSzene = <String, Object?>{
  'handgriff': 'tragen',
  'id': 'tragen',
  'titel': 'Drei Stockwerke',
  'auftrag': 'Trag die Torte hinüber, ohne dass sie rutscht.',
  'mit': 'enzo',
  'rutscht': ['Halt!', 'Noch einmal halt!'],
  'weg': [
    {'art': 'gerade', 'sek': 3, 'text': 'Hoch.'},
    {'art': 'links', 'sek': 4.5, 'text': 'Links herum.'},
    {'art': 'stufe', 'sek': 4, 'text': 'Stufen.'},
    {'art': 'tuer', 'sek': 5, 'text': 'Nicht atmen.'},
    {'art': 'rechts', 'sek': 4.5, 'text': 'Rechts herum.'},
    {'art': 'beine', 'sek': 5, 'text': 'Beine!'},
    {'art': 'gerade', 'sek': 3},
  ],
};

/// Ein Hut, der in einer Teekanne gelandet ist.
const trockenSzene = <String, Object?>{
  'handgriff': 'trocknen',
  'id': 'trocknen',
  'titel': 'Der Hut am Ofen',
  'auftrag': 'Dreh den Hut, bis er überall trocken ist.',
  'brenzlig': ['Es riecht nach Toast.', 'Schon wieder.'],
  'kleiner': ['Ein Kinderhut.', 'Ein Katzenhut.', 'Ein Eierwärmer.'],
};

/// Zwölf Zwerge ohne Schild. Drei davon haben dieselbe Nummer auf dem Fuß.
const zwergeSzene = <String, Object?>{
  'handgriff': 'zwerge',
  'id': 'zwerge',
  'titel': 'Zwölf Schilder',
  'auftrag': 'Häng jedem Zwerg sein Schild um.',
  'falsch': ['Das passt nicht.', 'Das auch nicht.'],
  'zwerge': [
    {'id': 'angelt', 'nr': 8, 'text': 'Fischt ohne Gewässer.', 'gut': 'Der Fisch ist aus Gips.'},
    {'id': 'winkt', 'nr': 22, 'text': 'Unerlaubtes Winken.'},
    {'id': 'pilz', 'nr': 5, 'text': 'Dauersitz ohne Baugenehmigung.'},
    {'id': 'trompetet', 'nr': 17, 'text': 'Hält die Mittagsruhe nicht ein.'},
    {'id': 'zunge', 'nr': 22, 'text': 'Hat dem Vorsitzenden die Zunge gezeigt.'},
    {'id': 'bart', 'nr': 11, 'text': 'Überschreitet die erlaubte Wuchshöhe.'},
    {'id': 'ruecken', 'nr': 3, 'text': 'Kehrt dem Vorsitzenden den Rücken zu.'},
    {'id': 'giesst', 'nr': 29, 'text': 'Gießt vor acht Uhr abends.'},
    {'id': 'dritter', 'nr': 22, 'text': 'Dritter Zwerg in einem Garten.'},
    {'id': 'schlaeft', 'nr': 14, 'text': 'Hält die Mittagsruhe den ganzen Tag ein.'},
    {'id': 'farbe', 'nr': 6, 'text': 'Farbe nicht genehmigt.'},
    {'id': 'liest', 'nr': 26, 'text': 'Liest die Blattlaus.'},
  ],
};

/// Dreimal dasselbe Zeichen, einmal davon unter Staub.
const bilderschriftSzene = <String, Object?>{
  'handgriff': 'bilderschrift',
  'id': 'bilderschrift',
  'titel': 'Die Wand mit dem Fluch',
  'auftrag': 'Such das runde Zeichen mit dem Büschel.',
  'gesucht': 'zwiebel',
  'wand':
      'vogel,schilf,welle,tuer,auge,mund,eule,zwiebel,korb,arm,schilf,sonne,brot,welle,knospe,schlange,bein,topf,feder,kaefer,mund,welle*,schleife,vogel,'
      'topf,arm,sonne,schilf,zwiebel*,tuer,auge,eule,welle,korb,knospe,brot,schlange,mund,topf*,feder,bein,schilf,sonne,vogel,zwiebel,tuer,welle,kaefer',
  'zeichen': [
    {'id': 'vogel', 'text': 'Ein Vogel.'},
    {'id': 'topf', 'text': 'Ein Topf.'},
  ],
  'funde': ['Das erste.', 'Das zweite.', 'Das dritte.'],
};

/// Lord Ashcombe ist tot. Er darf nur nicht blinzeln.
const zwinkerSzene = <String, Object?>{
  'handgriff': 'zwinkern',
  'id': 'zwinkern',
  'titel': 'Lord Ashcombe ist tot',
  'auftrag': 'Nicht blinzeln, solange das rote Licht brennt.',
  'leute': ['bruno', 'enzo'],
  'schnitt': ['Schnitt!', 'Noch einmal!'],
  'einstellungen': [
    {'sek': 3.4, 'text': 'Ruhe bitte.', 'gut': 'Gestorben.'},
    {'sek': 4.6, 'stoert': 'staub', 'text': 'Staub rieselt.'},
    {'sek': 5.6, 'stoert': 'fliege', 'text': 'Eine Fliege.'},
  ],
};

/// Eine für dich und eine für den, der reden soll. Die zweite ist sehr voll.
const einschenkSzene = <String, Object?>{
  'handgriff': 'einschenken',
  'id': 'einschenken',
  'titel': 'Zwei Tassen',
  'auftrag': 'Schenk beide ein.',
  'ort': 'diner',
  'kanne': 'glas',
  'verschuettet': 'Marcy reicht dir einen Lappen.',
  'tassen': [
    {'id': 'du', 'name': 'Du', 'ziel': 0.7, 'text': 'Eine für dich.'},
    {'id': 'gast', 'name': 'Wer reden will', 'ziel': 0.9, 'text': 'Und eine für den Hocker daneben.'},
  ],
};

/// Kurz vor elf. Der letzte Regler ist ein Mikrofon.
const reglerSzene = <String, Object?>{
  'handgriff': 'regler',
  'id': 'regler',
  'titel': 'Regler zwölf',
  'auftrag': 'Hören und dann schieben.',
  'schilder': ['3', '5', '8', '9', '12'],
  'hoert': 'Da ist sie.',
  'pfeift': 'Es pfeift im ganzen Haus.',
  'nochmal': 'Die Uhr geht vor.',
};

/// Zwei wollen verbunden werden, einer will nur, dass jemand zuhört. Danach ruft man selbst an.
const schrankSzene = <String, Object?>{
  'handgriff': 'vermittlung',
  'id': 'vermittlung',
  'titel': 'Drei auf einmal',
  'auftrag': 'Steck jeden dorthin, wo er hinwill.',
  'leitungen': [
    {'id': 'crane', 'name': 'Crane', 'ruf': 'Ist der Ofen aus?', 'nach': 'foyer', 'gut': 'Im Foyer atmet jemand auf.'},
    {'id': 'wren', 'name': 'Wren', 'ruf': 'Geht es ihr gut? Ich warte.'},
    {'id': 'regie', 'name': 'Regie', 'ruf': 'Deine eigene Schnur.', 'nach': 'gondel'},
  ],
  'anschluesse': [
    {'id': 'studio', 'name': 'Studio', 'falsch': 'Da drin ist alles auf Sendung!'},
    {'id': 'foyer', 'name': 'Foyer', 'falsch': 'Im Foyer ist sie nicht.'},
    {'id': 'gondel', 'name': '', 'falsch': ''},
  ],
  'kurbel': 'Jetzt die Kurbel.',
};

/// Achtundzwanzig Lampen am Kai, ein Wort für ein Schiff, und eine Antwort.
const blinkenSzene = <String, Object?>{
  'handgriff': 'blinken',
  'titel': 'Vier Buchstaben aus Licht',
  'auftrag': 'Alle Lampen gleichzeitig. Kurz oder lang.',
  'schritte': [
    {'sende': 'POST', 'text': 'Alle halten den Atem an.'},
    {'lies': 'K', 'text': '„Kommen“, sagt Herr Kessler.'},
  ],
};

/// Ein dünnes Tau, ein dickes, und ein Aal.
const knotenSzene = <String, Object?>{
  'handgriff': 'knoten',
  'titel': 'Der zwölfte Knoten',
  'auftrag': 'Das dünne Ende macht die ganze Arbeit.',
  'spruch': ['Der Aal kommt unten aus dem Teich,', 'schwimmt hinten um die Pfähle gleich', 'und schlüpft noch unter sich, ganz weich.'],
  'fehler': [
    {'id': 'teich', 'text': 'Von oben in den Teich, das ist kein Aal, das ist ein Stein.'},
    {'id': 'baeume', 'text': 'Hinten um beide Pfähle, sonst fährt das Boot allein.'},
    {'id': 'selbst', 'text': 'Unter sich, aber über die Pfähle. Nur unter sich.'},
  ],
};

/// Er liest ein Wort. Dabei stört man nicht.
const relingSzene = <String, Object?>{
  'handgriff': 'stille',
  'bild': 'reling',
  'titel': 'Er liest',
  'auftrag': 'Es ist nur ein Wort. Lass ihm Zeit.',
  'schreck': 'Er sieht auf und hält die Karte fest.',
  'momente': [
    {'text': 'Er liest.', 'knopf': 'Rufen'},
    {'text': 'Er liest noch einmal von vorn.', 'knopf': 'Winken'},
    {'text': 'Schnee fällt auf die Karte. Er wischt ihn weg.', 'knopf': 'Fragen, ob er fertig ist'},
    {'text': 'Er wischt sich über das Gesicht.', 'knopf': 'Etwas Nettes sagen'},
    {'text': 'Er sieht herunter.', 'knopf': 'Zuerst reden'},
  ],
};
