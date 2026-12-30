# Drehbuch für ein Ermittlungskapitel

Ein Kapitel ist eine Textdatei `tool/ermittlung/<akte>/<nr>.txt`, zum Beispiel `ravensmoor/01.txt`. Kennung im Spiel: `ravensmoor_01`. `python3 tool/ermittlung/bauen.py [kennung]` macht daraus `content/ermittlung/<akte>/<nr>.json` und die englische Tafel und spielt das Kapitel in Gedanken durch: Es meldet Fakten, die niemand finden kann, Ziele ohne Weg, falsche Orte, fehlendes Englisch, Wörter und geschätzte Minuten. Nur bauen, was ohne Fehler durchläuft.

Die Spielfolge steht in `reihenfolge.json`. Eine Geschichte, die noch wächst, steht dazu in `wartet.json`: Ihre Kapitel werden gebaut und geprüft, aber nirgends angeboten und nirgends mitgezählt, bis der Name dort wieder verschwindet.

## Grundregeln
- Jede lesbare Zeile steht auf Deutsch, direkt darunter mit `= ` auf Englisch.
- `//` ist ein Kommentar, leere Zeilen zählen nicht.
- `@block` beginnt einen Block, `+teil` einen Teil darin, `++unterteil` einen Teil darin. Angaben ohne Leerzeichen: `wenn=a,b`, Listen mit Komma.
- `name: Text` spricht eine Person (`ich` ist der Detektiv). Ohne Namen erzählt das Spiel. Keine Anführungszeichen um gesprochene Zeilen.
- Zeichen am Zeilenanfang: `# ` Titel, `* ` Untertitel, `? ` Hilfe, `- ` Zeile oder Wort einer Liste, `> ` Nachhaken, `! ` Bruch, Lösung oder „fehlt noch“, `$ name: json` Wert ohne Übersetzung.

## Merkmale
Alles, was man weiß oder getan hat, ist ein Merkmal. `wenn=` nennt, was gelten muss (`!x` nicht, `a|b` eins von beiden), `gibt=`, was danach gilt.
- Fakten im Notizbuch: Kennung eines `@fakt`.
- Freie Merker im Kapitel: `m_…`. Über alle Akten: `g_…` (muss man nirgends anmelden).
- Vom Spiel gesetzt: `stelle:<id>`, `griff:<stelle>.<griff>`, `thema:<person>_<id>`, `gruss:<person>`, `verhoer:<id>`, `raetsel:<id>`, `ereignis:<id>`, `wahl:<ereignis>=<option>`, `geprueft:<fakt>`, `bericht`.
- Gegenstände und Blätter für spätere Kapitel: `@fakt blatt_ravensmoor_halb schrift bleibt`. Die Kennung ist im ganzen Spiel einmalig. Ein späteres Kapitel holt sie mit `braucht=` (liegt immer im Notizbuch) oder `nimmt=` (nur, wenn man sie gefunden hat).

## Blöcke
```
@kapitel minuten=50 start=vor_dem_portal zeit=abend braucht=blatt_a nimmt=buch_b
# Titel
= Title
* Ein Satz, worum es geht.
= One sentence on what it is about.
```
`start` ist ein Ort oder Möbelstück aus `content/party/<akte>/raeume.json` oder eine Kachel `12.5/4.5`. `zeit`: `tag`, `abend`, `nacht`. `trocken` schaltet Regen und Schnee ab. `ende=` nennt Merkmale, nach denen das Kapitel endet (Vorgabe: `bericht`). `akte=ravensmoor`, wenn ein Kapitel `geschichte_01` auf der Karte einer anderen Akte spielt. `verborgen=barkasse:ereignis:zurueck` lässt einen Raum samt Möbeln und Türen auf der Karte fehlen, bis das Merkmal gilt; danach ist er da, und man kann hinein. Mehrere Räume: `verborgen=garten,steg:ereignis:da;boot:ereignis:los`. Auch ein Möbel kann fehlen, und mit `!` verschwindet es erst mitten im Kapitel: `verborgen=kaibriefkasten:!ereignis:nacht|ereignis:gefunden`. Was flach darunter liegt (Art `rug` oder `puddle`, etwa Löcher im Pflaster), kommt dann zum Vorschein.

```
@vorspann
Text, eine Zeile je Absatz.
= …
@abspann
…
@personen butler=bei_butler zofe=am_salonkamin
@neu miss_wren coat=#5b4a63 hair=#a9a4a0 hat=cloche build=small outfit=dress gender=w
# Miss Wren
= Miss Wren
* Scherenschneiderin auf Reisen
= travelling silhouette artist
```
Personen, die hier nicht stehen, sind nicht da.

```
@fakt f_quittung schrift bleibt
# Eine Quittung über vierzig Pfund
= A receipt for forty pounds
Was im Notizbuch steht. Mehrere Zeilen werden ein Absatz.
= …
- Erste Zeile des Schriftstücks
= …
- Zweite Zeile
= …
+pruefung zeilen=2 gibt=f_falsch
# Welche Zeile kann nicht stimmen?
= …
Was man daran erkennt.
= …
```
Arten: `ding`, `aussage`, `schrift`, `gedanke`. `amRand`: nicht nötig, zählt zur Gründlichkeit. `zeilen=` nennt die Nummern der richtigen Zeilen, ab eins.

```
@stelle schreibtisch ort=am_schreibtisch wenn=ereignis:tat gibt=f_x
# Der Schreibtisch
= …
Was man sieht.
= …
+griff schublade braucht=f_schluessel gibt=f_brief
# Die Schublade öffnen
= …
! Sie ist verschlossen.
= …
Was dann geschieht.
= …
+griff schloss raetsel=r_schloss
…
```
Ohne `ort=` ist die Kennung der Stelle zugleich der Ort. Jedes Möbelstück der Akte kann eine Stelle sein.

```
@gespraech butler
butler: Sie wünschen?
= …
+thema abend wenn=f_x gibt=f_y
# Wo waren Sie gestern Abend?
= …
butler: In der Küche.
= …
+zeige f_brief,f_quittung gibt=f_z
butler: Woher haben Sie das?
= …
+nichts
butler: Dazu fällt mir nichts ein.
= …
```

Verhält sich jemand nach einem Ereignis ganz anders, bekommt die Person ein zweites Gespräch mit eigener Begrüßung: `@gespraech butler wenn=!ereignis:knall` und `@gespraech butler wenn=ereignis:fund`. Es gilt das letzte, dessen Bedingung passt. Passt keines, lässt sich die Person nicht ansprechen. Die Themen heißen in beiden verschieden.
Braucht das Kapitel später etwas, das man nur im ersten Gespräch erfährt, muss es sich nachholen lassen: dieselbe Frage im zweiten Gespräch mit `wenn=!f_y gibt=f_y`. `tool/ermittlung/meiden_test.dart` findet solche Stellen.
Zuerst der Gruß, dann Fragen, dann Antworten auf vorgelegte Fakten. `nichts` geht reihum.

```
@verhoer v_butler person=butler wenn=f_a,f_b gibt=f_gestaendnis geduld=5
# Pell und die Nacht
= …
+runde
? Hilfe für diese Runde.
= …
butler: Auftakt.
= …
++satz gibt=f_nebenbei bricht=f_quittung
# Ich war die ganze Zeit in der Küche.
= …
> butler: Antwort aufs Nachhaken.
= …
! butler: Wenn der Fakt aus `bricht` den Satz widerlegt.
= …
+falsch
butler: Das beweist gar nichts.
= …
+abbruch
Die Geduld ist am Ende, die Runde beginnt von vorn.
= …
+ende
butler: Also gut.
= …
```
Drei bis vier Sätze je Runde, einer lässt sich mit einem Fakt widerlegen.

```
@raetsel r_schloss art=schloss gibt=f_x
# Titel
= …
Beschreibung.
= …
$ loesung: "1861"
? erste Hilfe
= …
! Was nach der Lösung geschieht.
= …
```
Arten und Angaben:
- `schloss`: `$ loesung: "1861"`, dazu wahlweise `$ zeichen: "ABCDEF"` (Vorgabe Ziffern).
- `reihe`: `+teile` mit `- `-losen Zeilen in der richtigen Reihenfolge (das Spiel mischt).
- `zuordnen`: `+links` und `+rechts` mit gleich vielen Zeilen, Zeile zu Zeile richtig. Mit `$ stimme: "geschichte_16"` reden die linken Karten, wenn man sie anfasst (nur wo die Stimme die Lösung nicht verrät oder selbst die Aufgabe ist).
- `gitter`: wie `zuordnen`, dazu `+hinweise` mit den Aussagen, aus denen man es schließt.
- `scheibe`: Geheimschrift mit Drehscheibe: `$ schluessel: 7` und `+klartext` mit einer Zeile.
- `auswahl`: `+optionen` und `$ loesung: [2]` (Nummern ab eins, mehrere möglich).
- `handgriff`: `$ szene: {…}` ruft eine Szene aus `lib/handgriffe/` auf.

```
@schluss f_a,f_b gibt=f_c
Was sich daraus ergibt.
= …
@ziel z_brief wenn=stelle:schreibtisch fertig=f_brief
# Finde den Brief.
= …
? Von vage …
= …
? … bis deutlich.
= …
@ereignis tat wenn=f_a gibt=m_x zeit=nacht zu=bei_edmund
# Ein Schrei
= …
Was geschieht.
= …
+personen butler=bei_edmund zofe=-
+wahl
# Was tust du?
= …
++option warten gibt=g_geduldig
# Ich warte.
= …
Was dann geschieht.
= …
```
`wetter=an` oder `wetter=aus` lässt den Regen oder Schnee der Akte mitten im Kapitel beginnen oder aufhören (mit `trocken` im Kopf beginnt es ohne). Ein Ereignis kommt von selbst, sobald `wenn` gilt. `-` heißt: Die Person geht. `zu=` ist der Ort, an dem die Szene spielt: Der Detektiv steht von der ersten Zeile an dort und bleibt danach da. Geht man erst mittendrin los („Ihr lauft alle hinunter.“), nennt `ab=3` die Zeile, mit der das Bild wechselt. Spielt eine Szene woanders als die letzte Handlung, braucht sie `zu=`, sonst liest man vom Garten und sieht das Büro.

Sitzen: Steht eine Person genau auf der Kachel eines Stuhls, Klappstuhls, Sessels, Sofas, Hockers, Theatersitzes oder einer Bank (`renate=35.5/5.5`), dann sitzt sie darauf und schaut, wohin das Möbel schaut. Kommt jemand näher, dreht sie den Kopf. Neben dem Sitz muss eine Kachel frei sein. Ansehen: `ORT=<ort> KAPITEL=geschichte/22 EREIGNIS=<id> UM=<x>/<y> flutter test --no-pub tool/bild/ort_bogen_test.dart`. Alle anderen Möbel sind keine Plätze: Wer in einem Tisch oder genau auf einem anderen stünde, den sieht man nicht, `bauen.py` meldet das.

```
@bericht wenn=f_a,f_b gibt=g_ravensmoor
# Bericht
= …
{wer} nahm {was} aus dem Sekretär.
= {wer} took {was} from the bureau.
? Hilfe
= …
+liste personen wer=2
- Tilly
= Tilly
- Pell
= Pell
+liste dinge was=3
- den Brief
= the letter
- die Kerze
= the candle
++wort wenn=f_uhr
die Uhr
= the watch
```
`wer=2`: In die Lücke `{wer}` gehört das zweite Wort der Liste. Mehrere Lücken können dieselbe Liste nutzen.

## Möbel, Lampen, Türen
Alles, was in der Spielwelt aufgeht oder leuchtet, lässt sich ohne Eintrag öffnen, schließen, löschen und anzünden. Mit `@ding` bekommt ein Möbel oder eine Tür (Kennung aus `einrichtung` oder `tueren` im Raumplan der Akte) eine Bedeutung:
```
@ding tuer_kitchen_cellar zu=f_schluessel
! Abgeschlossen. Dahinter tropft es.
= Locked. Something is dripping behind it.
@ding cabinet_9_8 gibt=f_kappe
Zwischen den Tischdecken liegt eine einzelne Socke. Sie sieht aus, als hätte sie Pläne.
= Among the tablecloths lies a single sock. It looks as if it has plans.
@ding lamp_8_1 aus
```
- Auch was nicht aufgeht (Pflanze, Bank, Auto, Rüstung), bekommt so seinen Text: Man sieht es sich einmal an. Nur flache Dinge am Boden (Papiere, Läufer) gehen nicht, dafür nimmt man eine Stelle.
- Braucht ein Ziel ein `@ding` (über `gibt=`, auch auf dem Weg über ein Ereignis), trägt es in der Welt ein goldenes Zeichen.
- Der Text steht da, wenn man es zum ersten Mal benutzt; `! ` sagt, was man merkt, solange es verschlossen ist (`zu=` nennt, was gelten muss, damit es aufgeht).
- Zustand zu Beginn: `offen` oder `aus`. In Räume, deren Türen alle verschlossen sind, führt auch „Wohin?“ nicht; Stellen darin brauchen dasselbe `wenn=`.
- Eine Stelle an einem Möbel oder an einer Tür (`ort=tuer_…`) geht vor: Dann öffnet man über die Stelle, und das Möbel bleibt danach offen stehen.
- Vier bis sechs kleine Überraschungen je Kapitel lohnen sich. Wer in Schränke sieht, soll etwas finden.

## Belauschen und Folgen
Ein Rätsel mit `art=schleichen` läuft in der Spielwelt selbst: Man duckt sich hinter Sofas und Schränke, hört Wort für Wort mit oder folgt jemandem durchs Haus. Es hängt wie jedes Rätsel an einem `+griff … raetsel=…`. Regeln und alle Felder: `docs/SPIELWELT.md`.
```
@raetsel l_crane art=schleichen gibt=f_x
# Stimmen am Kamin
= Voices by the fire
Mr Crane und Tilly stehen am Kamin. Sie haben dich nicht gehört.
= Mr Crane and Tilly are standing by the fire. They haven't heard you.
$ art: "belauschen"
$ ort: "am_salonkamin"
$ leute: ["anwalt", "zofe"]
$ schwer: "leicht"
$ ich: "am_laeufer"
+saetze
anwalt: Eine Schere vergisst nichts.
= A pair of scissors forgets nothing.
+entdeckt
anwalt: Suchen Sie etwas?
= Are you looking for something?
! Was man danach denkt.
= …
```
- Folgen: `$ art: "folgen"`, `$ wer: "zofe"`, `$ start: "am_salonkamin"`, `$ weg: ["table_14_10", {"ort": "tuer_hall_dining", "pause": 2, "umdrehen": true}]`, dazu `+verloren`.
- `ich` stellt den Detektiv zu Beginn dorthin. Wer mitmacht, muss im Kapitel irgendwo stehen.
- Wer entdeckt wird, darf es noch einmal versuchen. `wenn=entdeckt:l_crane` lässt die Leute später darauf zurückkommen: kein Muss, aber ein Vergnügen.

## Was die Leute tun, und was bleibt

Erzählt eine Begrüßung, was jemand gerade tut, sieht man es in der Welt, bis man die Person anspricht. Das steht
nicht im Drehbuch, sondern in `lib/ermittlung/taten.dart`, je Kapitel und Gespräch (`person`, das zweite `person#2`):

- `tut`: eine Bewegung aus `Taetigkeit` (`putzen`, `fegen`, `stricken`, `lesen`, `einschenken`, `telefon`, `schlafen` …)
- `traegt`: eine Sache aus `Last`
- `sitzt`: `kiste`, `hocker`, `koffer`, `kissen` oder `boden`. Steht die Person auf einem Stuhl der Karte, gilt der Stuhl.
- `kniet: true`

Was nach einer Aufgabe, einem Fund oder einem Gespräch in der Welt liegen, hängen oder stehen bleibt, steht in
`lib/ermittlung/bleibt.dart`. Beides verrät nie mehr als der Text. Bilder:

    TATEN=nachtexpress_08 flutter test --no-pub tool/bild/kapitelwelt_bogen_test.dart    # build/bild/taten.png
    BLEIBT=geschichte_01 flutter test --no-pub tool/bild/kapitelwelt_bogen_test.dart     # build/bild/bleibt.png

## Umfang und Ton
Ziel sind 45 bis 60 Minuten: rund 4.500 Wörter, 15 bis 25 Stellen, drei bis vier Rätsel, ein bis zwei Verhöre, zwei bis vier Schlüsse, eine Entscheidung. Kein Fehler versperrt den Weg, jedes Ziel hat zwei bis drei Hilfen. Sätze kurz halten, sie werden später vorgelesen. Keine Gedankenstriche, kein Alkohol, nichts Gerauchtes, kein Blut.

## Im Spiel
Route `/ermittlung/<akte>/<nr>`. In `MetaStore`: `ermittlungFertig(kapitel)` gibt Sterne und Minuten oder `null`, `merker` die gesetzten `g_…`, `mitgenommen` die Kennungen der Fakten mit `bleibt`, `setzeMerker(...)` setzt weitere. `content/ermittlung/index.json` nennt die Reihenfolge aller Kapitel.

### Handgriffe
Ein Rätsel mit `art=handgriff` öffnet eine Szene aus `lib/handgriffe/`. Alle Felder der Szenen stehen in `docs/HANDGRIFFE.md`; hier nur die Schreibweise.
```
@raetsel r_brief art=handgriff gibt=f_brief
# Der zerrissene Brief
= The torn letter
Lege die Schnipsel zusammen.
= Put the scraps together.
$ handgriff: "brief"
$ teile: 8
+text
Lieber Mr Julian,
= Dear Mr Julian,
Ich bekomme vierzig Pfund bis Freitag.
= I am owed forty pounds by Friday.
+stelle frist gibt=f_frist
# Eine Frist
= A deadline
Was man daran versteht.
= …
- vierzig Pfund bis Freitag
= forty pounds by Friday
```
- Der Text des Blocks ist der Auftrag (auf dem Handy zwei Zeilen, also kurz). `$ feld: json` setzt jedes andere Feld der Szene.
- Mehrzeilige Felder sind Teile: `+text`, `+kopf`, `+gruss`, `+ende`, `+frage`.
- Listen: `+fund id was=… x=… y=… sicht=… noetig=nein gibt=f_x`, `+ding was=… lose=ja ueber=id`, `+zier …`, `+stelle id` (die Zeile mit `- ` muss wörtlich im deutschen und im englischen Text stehen), `+abdruck id x=… y=… person=butler`, `+karte butler`, `+platz id ort=…`. `# ` ist der Name, eine Zeile ohne Zeichen der Text.
- Bilder, die anders aussehen, als sie heißen: `blatt` ist ein Laubblatt (Papier: `brief`, `zettel`, `papiere`), `karte` ist eine Spielkarte, `wasser` als Grund ein gekacheltes Becken, `foto` zeigt immer drei Leute. Als Grund gilt `dielen`, nicht `holz`. Alle Bilder auf einem Bogen: `flutter test tool/bild/fundstuecke_bogen_test.dart`.
- `gibt=` an einem Fund, einer Stelle oder einem Abdruck gilt nur, wenn man genau das gefunden hat; `gibt=` am Rätsel gilt immer.
- Tathergang: `$ figuren: ["butler","zofe"]`, `+aussagen` mit einer `- `-Zeile je Satz und je Uhrzeit ein `+moment 23:10 butler=uhr zofe=- edmund=kamin|tisch liegt=edmund`, darin der Satz zum Augenblick und Einwände mit `! butler: …`. `-` heißt „nicht hier“, wer fehlt, darf überall stehen.

- Schloss: `$ handgriff: "dietrich"`, `$ stifte: 5`. Tresor: `$ handgriff: "tresor"`, `$ folge: [72, 18, 45]`, `+notizen` mit `- `-Zeilen, `+inhalt was=brief x=… y=…`.
- Tonband: `$ handgriff: "tonband"`, je Satz `+satz greta schnitt=ja` (auch `knackt=ja`, `pause=1`) mit `# Name` und dem Satz, je Schnipsel `+schnipsel greta nach=2` (Nummer des Satzes davor, ab 0; ohne `nach` ist er falsch) mit `# Name`, Satz und `! ` (warum es der nicht ist).
- Klavier: `$ handgriff: "klavier"`, `$ melodie: ["D5","F5:2"]` (6 bis 12 Töne), `$ schwer: "mittel"`, `$ stumm: ["A5"]`, `$ vorspiel: "rohr"` (Heizungsrohre spielen vor), `+versteck brief was=brief gibt=f_x` mit `# Name` und Text.
- Stimmprobe: `$ handgriff: "stimmprobe"`, `$ tempo: 0.72`, `+anruf greta` mit `# Unbekannt` und dem Satz, je Person `+person thea` mit `# Name`, einem Satz und `! ` (warum nicht). Alle drei kommen ohne Ton aus. Wer sprechen soll, braucht im Kapitel eine Stimme.
- Funkgerät: `$ handgriff: "funk"`, je Sender `+sender nagl bei=22 wandert=2.5` mit `# Name` und dem Satz (ohne Person: `+sender bei=86 morse=SOS`, das Wort muss in beiden Sprachen passen; `pflicht=nein` lenkt nur ab).
- Wand: `$ handgriff: "wand"`, je Satz `+rede doctor wichtig=ja laut=0.6 wo=0.2/0.4 bis=0.6/0.5 stoerung=scheppern` mit `# Frau` und dem Satz.
- Geräusche: `$ handgriff: "geraeusche"`, je Stelle `+band donner2` (oder `echt=ja`) mit höchstens fünf Wörtern, je Ding `+ding blech was=donnerblech klang=donner2` mit `# Name` und auf Wunsch `! ` (warum es nicht passt).
- Fernrohr: `$ handgriff: "fernrohr"`, je Fund `+ziel vier ort=zehner gibt=f_x` mit `# Name` und einem Text. Stillhalten: `$ handgriff: "stille"`, je Versuchung `+moment wespe` mit `# Wegwedeln` (das steht auf dem Knopf) und einem Satz, mit `klang=szene_wespe` auch zu hören. Mit `$ bild: "bank"` sitzt statt des Falken jemand auf einer Bank unter dem Ahorn und rückt näher. Mit `$ bild: "sessel"` sitzt dort Hedda am Fenster, was sie sagt, wenn man zu früh redet, steht unter `+schreck`. Rohrpost: `$ handgriff: "rohrpost"`, `+weiche w1 x=50 y=90 links=w2 rechts=kueche steht=rechts` (die erste hängt am Hebel; `klemmt=ja` lässt sich nicht stellen, `rechts_ueber=73/59,73/29` führt das Rohr um Ecken), `+station kueche x=8 y=26` mit `# Name` (`still=ja`: ohne Schild, bis etwas ankommt), je Büchse der Reihe nach `+buechse nach=kueche` mit `# Was drin ist` und dem, was man hört (`offen=ja`: Das Ziel zeigt ein Fragezeichen). `bauen.py` prüft, dass es genau eine Lösung gibt. Mit `$ bild: "reling"` steht dort Arne an Deck und liest. Blinken: `$ handgriff: "blinken"`, je Schritt `+sende` (alle Lampen am Kai) oder `+lies` (das Schiff) mit `# WORT` in Großbuchstaben und dem, was danach geschieht. Knoten: `$ handgriff: "knoten"`, `+spruch` mit drei Zeilen `- ` (durch den Teich, um die Pfähle, unter sich selbst) und je ein `+fehler teich`, `+fehler baeume`, `+fehler selbst` mit einem Satz. Danebensehen: `$ handgriff: "daneben"`, je Kind `+kind carla gibt=f_x` mit `# Carla`, einer Zeile, an der man es erkennt (Farbe und Zeichen), und einer, was es dann sagt.
- Schritte: `$ handgriff: "schritte"`, `$ hoerer: "halle"`, `$ weg: ["kulisse","studio","flur"]`, `$ gang: {"takt": 0.5}`, je Raum `+raum flur boden=teppich x=0 y=13 b=23 h=2` mit `# Name`, je Tür `+tuer flur nach=studio art=tuer`, dazu `+unterwegs papier2 bei=1` mit höchstens drei Wörtern. Nur ein Weg darf so klingen, das prüft `test/ermittlung/kapitel_test.dart`.
- Lampen: `$ handgriff: "lampen"`, `$ feld: ["..#Z","#1..","..#.","A..0"]`. Genau eine Lösung, das prüft `test/handgriffe/lampen_test.dart`.
- Klopfen: `$ handgriff: "klopfen"`, `+klopft` mit `# WER` und einem Gedanken, `+klopfe` mit `++wort gut=ja`, `# ICH` und dem, was dann geschieht.
- Sterne: `$ handgriff: "sterne"`, `$ nord: 135` (wo Norden vom Bug aus liegt), der Reihe nach `+bild wagen`, `+pol`, `+richtung sued`, je mit `# Name` und dem Gedanken danach, bei der Richtung `! ` (warum eine andere nicht stimmt).
- Magnet: `$ handgriff: "magnet"`, je Ding `+fang glas was=einmachglas x=62 tief=92 schwer=2 muss=ja gibt=f_x` und darunter der Gedanke dazu. Fertig, wenn alles mit `muss=ja` oben ist.
- Blicke: `$ handgriff: "blicke"`, `+tafel` mit den zwei Hälften des Titels, je Mensch `+blick edda` mit `# Edda` und dem Gedanken darunter. Mit `$ rand: true` stattdessen `+ausgerollt`: Dann legt man den abgeschnittenen Streifen an.
- Gebote: `$ handgriff: "gebote"`, `$ start: 400`, `$ leute: "nachtweih,zobel,edda"` (von hinten links nach vorn rechts), je Gebot `+gebot zobel geste=karte preis=450 nebenbei=edda:faecher,milo:winken schauen=renate` und darunter der Satz des Auktionators, für alle und für `bild` ein `+protest edda`.
- Blinde Kuh: `$ handgriff: "blindekuh"`, `$ auch: ["tim","selin"]` (stehen zur Wahl, spielen aber nicht mit), je Gast `+gast baran klang=regung_summen` mit `# Summ, summ` (das Geräusch als Wort), drei Zeilen (Horchen, Hand, Ärmel), `! ` (falsch geraten) und `> ` (richtig geraten).
- Schraffur: `$ handgriff: "schraffur"`, `$ format: "quer"`, `+text`, `+gruss` und `+stelle id` wie beim Brief, kurze Zeilen, höchstens sechs.
- Glühbirnen: `$ handgriff: "gluehbirnen"`, `$ person: "vera"`, `$ seite: "links"`, `$ dunkel: ["oben"]`, dazu `$ miene:` und `$ nachher:`.
- Aufschneiden: `$ handgriff: "aufschneiden"`, `$ was: "lavendel"` (oder `"kranich"`, `"folie"`), dazu `$ grund:` und bei Bedarf `+text` für die Aufschrift.
- Wunderkerzen: `$ handgriff: "wunderkerzen"`, dann je Paar `+paar wenk mit=enzo`, darunter, was geschieht, wenn ihre angeht.
- Takt: `$ handgriff: "takt"`, `$ von: 9`, dann je Gruppe `+zaehler tuer zahl=9` (oder `fenster`, `lautsprecher`), darunter, was geschieht, wenn sie mitzählt, und mit `! `, wenn sie herausfällt.
- Telefon: `$ handgriff: "waehlscheibe"`, `$ nummer: "3427"`, `$ farbe: "grau"` (auch schwarz, gruen, rot, elfenbein). `+zettel` mit höchstens vier kurzen Zeilen, aus denen man die Nummer errät (in beiden Sprachen dieselbe!), dazu `+falsch`, gern mehrmals: wer abhebt, wenn man sich verwählt.
- Einschenken: `$ handgriff: "einschenken"`, dazu je Tasse `+tasse frank ziel=0.95` mit `# Frank` (Schild, darf fehlen) und einem Satz, wenn sie stimmt. `$ was: "tee"` (oder `"kakao"`), `$ gefaess: "glas"`, `$ kanne: "glas"`, `$ farbe:`, `$ tassen_farbe:`, `$ ort: "diner"`, `$ uhr: "20:10"` nach Bedarf, `+verschuettet` für den, der es sieht.
- Leiche spielen: `$ handgriff: "zwinkern"`, `$ leute: ["bruno", "enzo"]` (zwei, die zusehen), je Aufnahme `+einstellung sek=4.5 stoert=staub` (oder `fliege`, höchstens sechseinhalb Sekunden), darunter, was gerade geschieht, mit `! ` der Satz danach. `+schnitt`, gern mehrmals: wenn die Leiche geblinzelt hat.
- Grabwand: `$ handgriff: "bilderschrift"`, `$ gesucht: "zwiebel"`, `$ wand: "vogel,schilf,welle*,zwiebel"` und so weiter (48 Zeichen füllen den Schirm; ein Stern heißt: unter Staub). Je falsches Zeichen `+zeichen vogel` mit einem Satz, je Fund der Reihe nach `+fund`. Zeichen: `zwiebel`, `topf`, `knospe`, `sonne`, `auge`, `schilf`, `welle`, `mund`, `bein`, `arm`, `schlange`, `brot`, `korb`, `tuer`, `schleife`, `feder`, `kaefer`, `vogel`, `eule`.
- Zwergenregal: `$ handgriff: "zwerge"`, je Zwerg `+zwerg winkt nr=22` (die Nummer steht auf seinem Fuß), darunter, was auf dem Schild steht, mit `! `, was man denkt, wenn es wieder hängt. `+daneben`, gern mehrmals: wenn es nicht passt. Am besten sechs, acht, neun oder zwölf Zwerge. Zwerge: `winkt`, `zunge`, `dritter`, `angelt`, `schlaeft`, `trompetet`, `farbe`, `bart`, `pilz`, `giesst`, `liest`, `ruecken`.
- Hut trocknen: `$ handgriff: "trocknen"`, dazu `+brenzlig`, gern mehrmals (was jemand sagt, wenn es angebrannt riecht), und dreimal `+kleiner`: wenn er der Dame, dem Kind und der Katze nicht mehr passt.
- Torte tragen: `$ handgriff: "tragen"`, `$ mit: "tomasz"` (wer das andere Ende hält), je Wegstück `+etappe links sek=4.5` (`gerade`, `links`, `rechts`, `stufe`, `tuer`, `beine`), darunter, was er dabei sagt. `+rutscht`, gern mehrmals: wenn alle stehen bleiben müssen. Mit `$ was: "eis"` und `+anfang` ist es ein Block Eis im Flur einer Fabrik.
- Temperaturschreiber: `$ handgriff: "kurve"`, `$ von: 14`, `$ bis: 31` (Stunden seit Mitternacht, 27 ist drei Uhr in der zweiten Nacht), je Stelle `+merkmal tuer art=tal um=19 lang=0.75 tief=0.2` (`dellen` mit `n=`, `tal`, `krakel`, `stufe`, `absturz`) mit `# Haustür`, darunter, was auf dem Zettel steht, und mit `! `, was man beim Fund denkt. Ohne Zettel ist die Stelle nur da. `+daneben`, gern mehrmals.
- Sicherungskasten: `$ handgriff: "sicherungen"`, `$ grenze: 10`, `$ anzahl: 4` (so viele Dinge sollen laufen, es darf nur eine Lösung geben), je Ding `+verbraucher kessel braucht=7` (Bilder: `kette`, `kessel`, `kuehlschrank`, `treppe`, `strahler`, `verstaerker`) mit `# Punschkessel` und darunter, was beim ersten Einschalten geschieht. `+knall`, gern mehrmals.
- Taschenuhr: `$ handgriff: "taschenuhr"`, je Schritt `+schritt krone` (`krone`, `deckel`, `feder`, `schrauben`, `werk`), darunter der Zettel dazu (er kommt als Tipp) und mit `! `, was man denkt, wenn es gelungen ist. `+zufrueh deckel` (`deckel`, `schrauben`, `werk`, `eile`) und `+anfang`.
- Uhr im Dunkeln: `$ handgriff: "tasten"`, je Uhr `+uhr zweite um=9:45 dreh=130` (`dreh`: wie schief sie in der Hand liegt), darunter, was man vorher denkt, und mit `! `, was man denkt, wenn die Zeit stimmt. Nur Viertelstunden, sonst `$ raster: 5`. `+hastig` mit einem Satz für alle, die wischen statt tasten.
- Bilder ordnen: `$ handgriff: "bilderreihe"`, `$ bild: "fotos"` (oder `blaetter`, `laternen`, `daumen`, `kinder`, `tafel`, `hof`), je Bild in der richtigen Reihenfolge `+bild bagger`, darunter, was man darauf sieht. Bei Blättern dazu `wer=zobel wasser=0.5`. Dazu `+anfang` und `+daneben`, gern mehrmals. Motive stehen in `docs/HANDGRIFFE.md`.
- Geräusche ordnen: `$ handgriff: "hoerfolge"`, `$ bild: "dunkel"` (oder `spur`, `tischtuch`, `notiz`, `nebel`), je Geräusch in der richtigen Reihenfolge `+ton tuer`, darunter, was es war. Wenn jemand ruft: `+ton ruf wer=burgwart` und mit `! `, was. Mit `$ vorspiel: true` läuft zuerst alles einmal durch. Dazu `+anfang` und `+daneben`. Motive stehen in `docs/HANDGRIFFE.md`.
- Mit verbundenen Augen: `$ handgriff: "faust"`, `$ wer: "schneider"`, `$ loesung: "gurt"`, je Ding `+ding gurt form=gurt farbe=4A4F57 miene=traurig` mit `# Name`, darunter, was beim ersten Ziehen gesagt wird, und mit `! `, was es beim zweiten Mal heißt, wenn es das falsche ist. Dazu `+anfang`, `+danach` (der Merksatz, an dem man das Richtige erkennt), `+kampf`, `+reisst`, `+entgleitet`, `+kippt`. Felder: `docs/HANDGRIFFE.md`.
- Comicseite: `$ handgriff: "comic"`, `$ ort: "schnee"` (oder `"nacht"`), je Bild in der richtigen Reihenfolge `+bild hilde was=einwurf` mit `# ` und dem Satz zum Bild, darunter, was dasteht, wenn es fertig ist, mit `! `, was dasteht, wenn es noch nicht dran war. Dazu `+anfang`. Motive stehen in `docs/HANDGRIFFE.md`.
- Jemandes Weg im Dunkeln nachgehen: `$ handgriff: "dunkelgang"`, `$ wer: "fatma"`, `$ packt: "schneider"`, `$ haelt: "emine"`, `$ gaeste: ["aylin","tugba"]`, je Station `+station aufbruch` (dann `klappe`, `stoss`, `licht`, `gurt`, `greifen`, `schluessel`, `brot`), darunter, was dabei dasteht. Dazu `+anfang`, `+acht` (beim achten Schritt), `+satz` (was im Kopf immer größer wird) und `+fort` (die Hand greift ins Leere). Felder: `docs/HANDGRIFFE.md`.
- Nachts mit der Laterne Spuren lesen: `$ handgriff: "faehrte"`, `$ boden: "reif"` oder `"schnee"`, im Hof der Schokoladenfabrik dazu `$ hof: "fabrik"`, `$ start: "keller"`, `+anfang`, je Spur `+spur hin wer=burgwart punkte=17.5,42;32,33*3;18,16`, darunter, was man denkt, wenn man sie ganz gegangen ist, dazu `++halt` und `++lupe`, je Ding `+ding handschuh x=28 y=32`. Dann je nach Bedarf `$ suche: "50,18,8"` mit `+suchen` und `+leer`, `$ folge: ["hin","her"]` mit `+gereiht` und `+falsch`, `$ wo: "torhaus"` mit `+frage`, `+da` und `+nein`. Maße und Türen: `docs/HANDGRIFFE.md`.
- Mit dem Schuh in der Hand einen Weg nachklopfen: `$ handgriff: "laufweg"`, in alten Fällen `$ stil: "palazzo"`, `$ boden: ["1ppp.","ppSp.","...2."]`, `$ ziel: [1,1]`, `$ gehoert: "pp|pp"`, `$ auch: [1]` (Türen, die man ausschließen muss), dazu je Tür `+tuer nr=1` mit `# ` und dem Schild, `+weg von=1 nach=1 klang=ppp|ppp` mit dem, was man zu diesem Weg denkt, `+anfang` und `+fehlt`. Die Zeichen für Böden und Möbel stehen in `docs/HANDGRIFFE.md`.
- Zusammengerollte Pläne aufziehen und in Röhren stecken: `$ handgriff: "planrolle"`, `$ gewichte: ["tintenfass", "skarabaeus"]`. Je Plan `+plan lager bild=zelte` mit `# ` und dem Schildchen seiner Röhre, darunter, was man auf dem Blatt sieht (`wer=` sagt es, eine zweite Zeile steht klein auf dem Plan). Je Röhre ohne Plan `+rohr nordfluegel` mit `# Name`, darunter, was man sagt, wenn schon etwas darin steckt. `+anfang`.
- Zeichen an einer Wand aufeinanderziehen, bis sie lebendig werden (`zauberwand`): `$ wand: "zwiebel,messer/auge"` (Reihen mit Schrägstrich), `+zeile z1 bilder=zwiebel,messer` mit dem, was sie heißt, `+zauber schnitt was=messer auf=zwiebel wird=zwiebel_klein mal=3 zeile=1` mit einem Satz je Mal, `+glyphe vogel` für Zeichen, die zu nichts gut sind, `+stumm` mit Bemerkungen für alles andere.
- Sachen durch ein Loch in der Vorschrift werfen (`schlupfloch`): `+amtsperson bodkin` mit mindestens drei Zeilen (was auf dem Buch steht, Antwort beim verbietenden Satz, dann Antworten für alle anderen). Je Stück `+einwand apfel bild=apfel` mit fünf Zeilen (Name, Anhänger vorher, Anhänger nachher, Einwand, Antwort). Je Kapitel `+abschnitt speisen gegen=1:apfel loch=2:birne` mit Überschrift und zwei bis drei Sätzen, die dünne Stelle zwischen zwei `|`.
- Patienten untersuchen und Karteikarten verteilen (`sprechstunde`): je Patient `+patient neffe tut=bauch` mit zwei Zeilen (Name, Begrüßung), dahinter ein bis drei `+befund neffe_herz wo=herz ist=galoppiert` mit einer Zeile. Je Karte `+kartei neffe` mit einer Zeile.
- Leute vor die Tür locken (`herauslocken`): je Karte `+mittel ofen art=rufen wer=jette` mit einer Zeile, je Tür `+haustuer mandel tut=backt lockt=ofen` mit vier Zeilen (Name, was man durch die Tür hört, beim Herauskommen, beim Falschen). Wohnt dort niemand aus dem Kapitel: `$ aussehen: {"lutz": {…}, "klub": [{…}, {…}]}`. Dazu `$ von: "17:40"` und `$ bis: "18:00"`.
- Einen Chor dirigieren, der nur mit Liedern antwortet (`dirigieren`): je Frage `+singt laterne` mit drei Zeilen (die Frage, der Titel, was man sieht, wenn es passt), nur mit einem Titel liegt das Blatt bloß dabei. Dazu `+chor` mit drei Zeilen (zum falschen Lied, wenn die Laterne kommt, wenn es zu schnell geht) und `$ wer: "boettcher"`.
- Falsche Geständnisse nachspielen (`nachstellen`): je Person `+gestaendnis waiter art=gong` mit sechs Zeilen (Name, beim Aussuchen, nach einem sachten Versuch, nach einem kräftigen, der Grund mit Rotstift, was die Person dazu sagt). Bei `art=uhr um=0:57 mit=student` und `art=kisten um=0:55 zahl=6` fallen die beiden mittleren weg. Dazu auf Wunsch `$ ding: "stiefel"`.
- Ein Morgen als Briefträger (`zustellen`): `$ wer: "nagl"`, je Tür `+tuer id was=umzug` mit drei Zeilen (Name auf dem Brief, beim Klingeln, nach dem Stempel), je Stempel `+stempel id was=umzug` (was er heißt, was man hört, wenn er nicht passt), zum Schluss auf Wunsch `+brief id was=umzug zahl=4` (Frage, falsche Tür). `was` ist eines von `umzug zurueck trauer porto hund reise verwischt schlaf`.
- Kerzen mit Kerben, die Zeit läuft rückwärts (`kerzen`): `$ jetzt: "1:30"`, je Kerze `+kerze lady um=22:30 halter=griff` mit drei Zeilen: Name auf dem Schild, Uhrzeit in Worten, was man dabei merkt. Dazu `$ strom: "23:10"` und `$ gewitter: true`, wenn dabei der Strom ausfiel, und `$ kerbe: 30` für halbe Stunden.
- Ein Schal als Tagebuch (`stricken`): je Knäuel `+garn rosa farbe=E493AC`, je Stück `+stueck ring garn=rosa art=locker` mit drei Zeilen: die Stunde, wie es aussieht, was man danach sieht. `art` ist `locker`, `fest`, `gefallen`, `gleich` (elf Reihen) oder `halb` (nur das letzte). Das älteste Stück zuerst.
- Alle hören es, nur einer versteht es (`doppelsinn`): `+freund hein ort=boot` und `+fremd ohlsen ort=amt` mit dem Namen, je Nachricht `+botschaft flut` mit einer Zeile, je Zettel `+satz s1 fuer=flut freund=flut fremd=krone` (oder `art=klar`, `art=wirr`) mit zwei Zeilen: der Satz und was dabei herauskommt. Dazu `$ stimme: "marlies"` und `+anfang`.
- Lauter Leute, die sich nicht trauen (`zuzweit`): `$ ort: "terrasse"`, je Gast `+gast rosi geste=tippen` mit zwei Zeilen (Name, was man erfährt) und freiwillig einer dritten für die Falschen, je Paar `+paar rosi mit=can` mit einer. Dazu `+daneben` und `+anfang`.
- Wozu war das gut (`ausprobieren`): `+fall tee` mit zwei Zeilen (was los ist, wofür das Ding ist), `+ding tasse` mit drei (Name, wie es aussieht, was sonst damit geschieht), `+unfug fall=tee ding=dochtschere` mit einer, nur für dieses Paar. Dazu `+anfang`.
- Ohr an die Tür (`treppenhaus`): `+tuer kubin farbe=5b4636 kopf=muetze klang=hand_kratzen,_,ding_poch,_ drin=lineal deko=eimer` mit fünf Zeilen: Name, was man hört, was man sieht, richtig, falsch. `+ding blatt wem=kubin bild=saege` mit einer Zeile, oder `papier=lineal tinte=2b2f3a` mit zwei: was es ist, was darauf steht. Dazu `+anfang`.
- Zeichen im Souffleurbuch (`regiebuch`): `$ stimme: "marlies"`, `$ tempo: 0.055`, `+zeichen bogen tat=luft` (dazu `warten`, `fluestern`, `vorhang`, `schnee`) mit zwei Zeilen: was man darüber weiß, was es heißt. `+zeile zeichen=bogen rolle=dame bild=saal`: der gesprochene Text, darunter das Wort zum Vorsagen. `+patzer tat=schnee`: was man sagt, wenn das falsch war.
- Halbe Sätze im Kreis (`tischrunde`): `$ liegt: 2`, `$ stapel: "c,a,b"`, `+anfang`, `+falsch`, dann `+blatt fatma` in der richtigen Reihenfolge mit zwei Zeilen darunter: das Ende vom Satz davor, der Anfang vom nächsten. `nur=oben` oder `nur=unten`: Die andere Zeile ist umgeknickt. `zu=ja`: Es liegt mit der Schrift nach unten.
- Schilder anschrauben (`anschrauben`): `+anfang`, `+falsch`, dann `+leitung lineal spur=lineal klang=ticken` und darunter zwei Zeilen: was am Stecker auffällt, was man hört. `+schild crane ort=lineal` mit `# Crane` und darunter zwei Zeilen: wer das ist, was dasteht, wenn es fest ist. Ohne `ort=` ist es ein Schild zu viel.
- Ein Papagei macht Leute nach (`papagei`): `+anfang`, `+falsch`, dann `+stimme tams ding=fischtuete runde=1` mit `# Frau Tams aus der Fischbude` und darunter drei Zeilen: ihr Satz in Anführungszeichen, was man über das Ding sagt, was dasteht, wenn beides beisammen ist. `+eigen runde=2` mit Wörtern, die er von sich aus sagt.
- Flecken nachmachen (`fleckenprobe`): `+anfang`, dann `+zeug kerze bild=kerze farbe=B23A2E sorte=wachs` mit `# Rote Kerze` und darunter, was man beim ersten Nehmen sagt, und `+fleck boden grund=holz teile=kerze:getropft` (zwei Teile mit Komma) mit `# Der Fußboden`, darunter, was dasteht, wenn er geklärt ist.
- Zwei Tonspuren (`gegenton`): `$ versatz: 31`, `$ laut: 0.8`, `$ lautstart: 1.45`, `+anfang`, dann `+echt tuer um=64 lang=9 stark=0.45 form=quietschen klang=szene_quietschen` (wirklich passiert) und `+band schrei um=83 lang=13 …` (kam vom Band), je mit `# ` und einem Wort fürs Schildchen, darunter, was beim Antippen dasteht. `wer=burgwart` und eine Zeile `! ` lassen jemanden rufen.
- Klappbuch mit Gesicht, Kostüm und Beinen: `$ handgriff: "klappbuch"`. Je Figur `+figur sacht kleid=eule beine=luke wer=milo` mit `# ` und dem Namen, darunter genau drei Zeilen (wer das sonst ist, als was, tut was) und `! `, was `wer` sagt, wenn alles stimmt. Das Gesicht ist das der Person mit dieser Kennung, sonst `kopf=…`. `+irrt kopf=kubin kleid=petersen wer=…`: ein Satz für genau diese Verwechslung. `+anfang`. Kostüme und Beine stehen in `lib/handgriffe/bild/klappkostueme.dart`.
- Jemanden auf der Waage entlasten: `$ handgriff: "entlasten"`, `$ name: "Dale"`, wenn nötig `$ figur: "frau"`. Je Verdacht `+last stiefel was=stiefel wer=dale` mit `# ` und einem Wort für das Gewicht, dem Satz darunter und `! `, was `wer` sagt, wenn er sich erledigt hat. Dazu `+dagegen stiefel was=preisetikett` mit derselben Kennung, `# ` und Text. `+dagegen gesicht nett=ja was=…` beweist nichts, `! ` sagt es. `+rest`: je eine Zeile, die übrig bleibt. `+wackelt wer=…`, `+anfang`.
- Ein Haus auf einer Tastatur: `$ handgriff: "tastenplan"`, `$ hoert: "zimmer,eingang"`, `$ eile: 9`, wenn nötig `$ berg: "schwarz"` und `$ spiegel: true`. Je Zimmer `+raum winter seite=berg b=9 bild=palme` mit `# ` und dem Namen und einem Text, von links nach rechts. `+besuch winter`: dorthin geht der Hut, mit Text. `+anfang`, `+dann`, `+rand`.
- Aus vier Sachen ein Radio bauen: `$ handgriff: "radiobau"`, `$ plaetze: "antenne,lautsprecher,strom,detektor"`, `$ plus: "rechts"`, `$ saat: 5`, `$ zittern: 2`. Je Ding `+teil platz=antenne was=eierschneider wer=student` mit `# ` und dem Namen, einem Text, wenn es sitzt, und `! `, wenn es falsch liegt (ohne `platz` nur `! `). `+strom wer=…`: wenn der letzte Draht hält. `+fleck richtig=ja klang=quelle_grammophon` und bis zu vier falsche `+fleck klang=… hoehe=0.8 wer=…`. `+wackelt wer=…`: wer sich zu früh freut.
- Mit dem Kopfhörer am Mischpult: `$ handgriff: "kopfhoerer"`, `$ bilder: "telefon,foyer,…"`, `+ganz`. Je Regler `+regler nr=12 ort=kabine leise=ja wackelt=ja wer=hedda` mit `# ` und dem Schild, einem Text, was man hört, und `! ` mit dem, was `wer` sagt, wenn das Schild klebt. `+leer ort=gans` mit `# `: ein Ort ohne Mikrofon. Alle Orte stehen in `docs/HANDGRIFFE.md`.
- Ein Bund voller Schlüssel: `$ handgriff: "schluesselbund"`, `+ganz`. Je Schloss `+schloss ort=tor stoff=rost stiel=voll bart=1011 gang=schwer` mit `# ` und dem Schild, `? ` und einem Text beim Antippen und einem Text, wenn es offen ist. Je Schlüssel `+schluessel griff=ring stoff=rost stiel=voll bart=1011 lang=26 blank=ja` und ein Text, wenn man ihn in die Hand nimmt. Zu jedem Schloss passt genau einer. Alle Wörter stehen in `docs/HANDGRIFFE.md`.
- Sicherungen im Haus: `$ handgriff: "hausstrom"`, `$ haus: "kuehlschrank,fahrstuhl,laterne"` (wo was steht), `$ zuletzt: "fahrstuhl"` mit `+frage` (diese bleibt am Ende draußen), dazu `+falsch`, `+ganz`. Je Sicherung `+leitung geraet=laterne` mit `# ` und dem Schild, `? ` und dem Rätsel auf dem Zettel und einem Text, was man sieht, wenn sie draußen ist. Alle Geräte stehen in `docs/HANDGRIFFE.md`.
- Reden ohne Ton: `$ handgriff: "zeichensprache"`, `$ wer: "rui"`, `$ ort: "freibad"` (oder `studio`, `zimmer`, `palazzo`: Damast und Goldrahmen), `$ satz: "vogel,springt,still"` (was man am Ende selbst sagt), dazu `+anfang`, `+danach`, `+falsch` (jede Zeile eine Antwort auf Unsinn), `+ganz`. Je Wort `+zeichen art=vogel` mit `# ` und dem Wort und einem Text, wenn man es nachgemacht hat; mit `! ` davor, was dasteht, wenn man es im Satz sagt. Alle Zeichen stehen in `docs/HANDGRIFFE.md`.
- Wer war wo? Leute mit einer Laterne in ein aufgeschnittenes Haus stellen: `$ handgriff: "querschnitt"`, `$ form: "haus"` (oder `zug`, `lager`, `keller`, `schacht`, `studio`, `verein`, `palazzo`), `$ dunkel: true` (ohne Licht, nur nach Gehör), dazu `+anfang`, `+falsch`, `+ganz`. Je Zimmer `+platz raum=kueche wer=butler geste=ruehren` mit `# ` (was das für ein Zimmer ist) und einem Text, was die Person erzählt (mit `dunkel`: was man hört, dazu `klang=szene_ruehren`); mit `? ` davor, was sie im falschen Zimmer sagt, mit `! ` davor, was im richtigen dasteht. `von=murat`, wenn jemand anders es erzählt, `von=niemand`, wenn es nur dasteht. Ohne `wer` bleibt das Zimmer leer. `+schilder` mit einer Zeile je Figur, wenn der Name nicht reicht. Alle Zimmer stehen in `docs/HANDGRIFFE.md`.
- Halbe Sätze zu Ende schreiben: `$ handgriff: "nachtragen"`, `$ strich: true` (unter jedem Satz ein Strich, der erst wegradiert wird), `$ form: "karten"` (jeder auf seinem Zettel, sonst ein Notizblock), `$ raster: "liniert"`, dazu `+anfang`, `+sauber` (nach dem ersten Radieren), `+falsch`, `+ganz`. Je Satz `+satz bild=urkunde wer=gus` mit `# ` (der halbe Satz) und einem Text, wie er weitergeht; mit `? ` davor ein falsches Ende, das schon dasteht, mit `! ` davor, was danach gesagt wird. `+uebrig bild=postkarte` mit einem Text passt zu keinem.
- Jedem das Seine in die Hand geben: `$ handgriff: "verteilen"`, `$ ort: "gewoelbe"` (auch `tapete`, `holz`, `nacht`, `zelt`, `halle`, `garten`, `schiff`), dazu `+anfang`, `+falsch`, je Person `+person leyla` mit `# ` (Name) und dem, was sie sagt, wenn sie ihres bekommt, mit `? ` davor, was sie von sich erzählt, mit `! ` davor, was sie zu etwas Falschem sagt. Je Ding `+ding bild=rucksack wem=tugba drin=klebeband,zettel` mit `# ` (wie es von außen aussieht) und einem Satz, was man darin sieht; `haube=ja` stellt es unter eine silberne Haube. Bekommt eine Person nichts, fragt `+frage`, wer noch mit leeren Händen dasteht. `+person niemand stuhl=ja` ist ein leerer Platz, `hat=none` nimmt jemandem den Hut ab. Ein `+ding` ohne `wem` bleibt übrig und wird am Ende umgedreht, was hinten steht, sagt `+rest`.
- Mitschreiben, solange etwas zu hören ist, und die Zettel vergleichen: `$ handgriff: "mitschrift"`, `$ ort: "feldbett"` (sonst eine Wand mit `$ motiv: "kamelbild"`), `$ wer: "harriet"` (spricht), `$ klang: "szene_grammophon"`, `$ pausenklang: "szene_kurbel"`, `$ folge: [9.4, -3.6, 5.4]` (Sekunden, still ist unter null), `$ zeichen: [0.6, 13.6]`, dazu `+anfang`, `+dann`, `+frage`, `+falsch`, `+heute` (Aufschrift des eigenen Zettels), je anderem Zettel `+blatt folge=18.4 klang=szene_haengt kreis=0.769` mit `# ` und Name, und je gesuchter Stelle `+ziel blatt=-1 von=9.4 bis=13` mit einem Satz. Ohne `von` und `bis` ist der ganze Zettel gemeint.
- Die Leiste eines Bildschirmfotos nachbauen und sagen, wessen Handy so aussieht: `$ handgriff: "zwilling"`, `$ wer: "fatma"` (spricht), `$ uhr: "23:14"`, `$ dunkel: true`, `$ tasten: true`, dazu `+anfang`, `+hell`, `+farbe grad=152 stark=36` (Farbton und Stärke, darunter ein Satz), `+frage`, `+regler was=schrift von=4 ziel=66` (auch `akku`, `punkt`, `uhr`; höchstens drei) und je Person `+handy wer=ahmet was=akku ab=86 bis=100` mit `# ` (Name) und zwei Zeilen: woran man es erkennt, und was dasteht, wenn man es fälschlich wählt. Wer in diesem Kapitel nicht vorkommt, bekommt `coat=… hair=…` dazu. Das gesuchte ist `+handy wer=can richtig=ja`.
- Auf einem Dienstplan den einen Tag finden, der übrig bleibt: `$ handgriff: "wochenplan"`, `$ von: "12-7"`, `$ bis: "1-10"` (Monat und Tag, beginnt an einem Montag, sonst `$ wochentag: 3`), `$ frei: ["12-25"]`, `$ sterne: ["12-22:12-31"]` (ausradiert), `$ kritzel: {"12-9":"schneemann"}`, dazu `+anfang`, `+stern`, `+dienst wer=Immel von=12-7 bis=1-2`, `+mitte bild=…` mit `# ` und je Fundstück `+fund bild=… tag=12-20 seite=nach` (lag darunter) oder `seite=vor` (lag darüber) mit `# ` und zwei Zeilen: was man davon weiß, und was beim falschen Tag dasteht.
- Getipptes auf einer Schreibmaschine nachtippen und vergleichen: `$ handgriff: "schreibprobe"`, `$ maschine: {"e": "fehlt"}` (die Macken), `$ proben: 1` (Gegenprobe), `$ lack: "C98A94"`, dazu `+anfang` und je Zettel `+zettel` mit `# ` und dem Text, darunter, was man nach dem Vergleich denkt. Von einer anderen Maschine: `+zettel macken=a:hoch,r:schief` oder `macken=keine`, als Aufkleber `form=etikett`.
- Eine Hausordnung beim Wort nehmen: `$ handgriff: "hausordnung"`, `$ wer: "oschmann"` (hat den Stempel), `$ zimmer: {"himmel": "sonne", "zug": true, "uhr": "10:20", "tag": 1}`, dazu `+anfang` und je Regel `+regel nr=17 ding=lampe wenn=tag` mit `# ` und dem Text, `? ` und der Frage zu jeder Bedingung, darunter, was beim Stempeln gesagt wird. Ohne `ding` sagt der Text, warum damit nichts anzufangen ist, mit `nebenbei=ja` gilt sie, zählt aber nicht. `+sehen art=uhr` ist, was man beim Ansehen denkt, `+falschding` und `+falschzeichen` (beliebig oft), was jemand sagt, wenn es nicht passt. Alle Wörter dafür stehen in `docs/HANDGRIFFE.md`.
- Ein bewegtes Handyfoto vor und zurück spulen und einkreisen, was seltsam ist: `$ handgriff: "handyfoto"`, `$ vorn: ["schneider", "ahmet"]`, `$ hinten: "fatma"`, `$ mantel: "#A23560"`, `$ uhrzeit: "23:51"`, dazu `+anfang` und je Ding `+ding art=glitzer von=50 bis=62 seltsam=ja` mit dem, was man dazu denkt. Ohne `seltsam` steht es nur im Weg. Welche `art` es gibt, steht in `docs/HANDGRIFFE.md`.
- Bügel an einer Kleiderstange durchgehen und die Notizen an den Schildchen einer Quittung zuordnen, bis eines übrig bleibt: `$ handgriff: "kleiderstange"`, `$ wer: "thea"`, vor 1900 `$ stil: "palazzo"` (goldene Stange, schwarze Umhänge, Liste mit Siegel), dazu `+kopf`, je Zeile `+zeile` (oder `+zeile zahl=2`) und je Bügel `+schild was=feder zu=3` mit `# Name` und der Notiz. `zu` zählt die Zeilen ab eins, genau ein Schild hat keine. `boden=ja` heißt: Es liegt auf dem Boden. Dazu `+anfang` und `+ganz`.
- Tücher über eine Hand ziehen, bis eines sich anfühlt wie damals im Dunkeln: `$ handgriff: "tuchprobe"`, `$ wer: "karl"`, vor 1900 `$ stil: "palazzo"` (Marmortisch, Ärmel mit Goldborte und Spitze), dazu je Zettel `+satz gefuehl=waerme soll=warm` und je Tuch `+tuch art=boa` mit `# Name` und dem, was die Person sagt, wenn es das falsche war. Dazu `+anfang` und `+ganz`. Tücher und Gefühle: `docs/HANDGRIFFE.md`.
- Mit Kastanienfiguren ausprobieren, von wem ein paar Sätze reden: `$ handgriff: "kastanien"`, dazu `+figur art=dackel` mit `# Name` und darunter beliebig viele `+tut probe=kopf` mit dem, was man bei ihr liest, danach `+satz probe=kopf soll=ein` mit dem Zettel. Steht nur eine Figur da, kommt jeder Satz auf einen von zwei Haufen (`+links`, `+rechts`), und unter `+satz` steht als zweite Zeile, was man nach dem Ausprobieren liest. Dazu `+anfang` und `+ganz`. Figuren und Proben: `docs/HANDGRIFFE.md`.
- Selbst schneiden, reißen und falten, bis die Kante aussieht wie eine alte: `$ handgriff: "kantenprobe"`, `$ werkzeuge: ["schere", "hand", "lineal"]`, dazu `+kante art=lineal` mit `# Schildchen`, der Zeile, die auf dem alten Papier steht, und danach dem Satz, den man liest, wenn die Probe passt. Mit `+nochmal` macht man es danach noch ein paar Mal genauso, jede Zeile darunter ist ein Zettel; `+nochwie` bittet darum. Dazu `+anfang` und `+ganz`. Werkzeuge: `docs/HANDGRIFFE.md`.
- Geräusche nachmachen und auf einem alten Messstreifen suchen: `$ handgriff: "laermstreifen"`, `$ uhr: 22`, `$ von: -10`, `$ bis: 16`, dazu `+laut bild=glocke geste=schuetteln form=glocke klang=glocke minute=0` mit `# Schildchen`, einer Zeile für den Zettel und danach dem Satz, den man liest, wenn es verglichen ist; mit `fehlt=1` steht es nicht auf dem Streifen, mit `ende=3` dauert es länger. `+echo laut=3 minute=-5` (Nummer ab eins) wiederholt eine Form zur falschen Zeit, `+geraeusch form=niesen minute=-2` ist nur Beiwerk, `+taub von=4.6 bis=14.2` ist die Zeit ohne Ton. Dazu `+anfang`, `+frage` und `+ganz`. Gesten und Formen: `docs/HANDGRIFFE.md`.
- Einen Koffer packen, bis alles hineinpasst: `$ handgriff: "packen"`, `$ breite: 7`, `$ hoehe: 6`, dazu `+ding was=hemd farbe=ece8de dreh=1 zahl=3` mit dem Satz, den man beim Hineinlegen liest; mit `nein=1` kommt es nicht mit, und der Satz sagt, warum. Dazu `+anfang`, `+voll`, `+ganz` und `+zettel` (Name am Deckel). Formen und Dinge: `docs/HANDGRIFFE.md`.
- Auf einem vergilbten Gruppenbild nachsehen, wer was trägt: `$ handgriff: "stofflupe"`, dazu je Person `+person wer=merle stueck=strickjacke stoff=zopf farbe=2f5d43 gesucht=1` (von hinten nach vorn, darunter, was man beim Einkreisen liest), je Stoffprobe `+probe stoff=cord farbe=c9b48e` mit `# Name`, `+zettel` für die Schrift unter dem Bild und `+anfang`. Alle Felder: `docs/HANDGRIFFE.md`.
- Auf einer Leiter mit Laterne ein Buch suchen: `$ handgriff: "buecherwand"`, dazu zwei bis sieben `+fach` mit `# Schild`, darin je Buch ein `++band` mit `# Titel` und darunter, was man beim Herausziehen denkt. Das gesuchte ist `++band gesucht=0`. Texte in `+anfang`, `+klemmt` und `+ganz`.
- Auf einer Rechenmaschine mit Kurbel nachrechnen: `$ handgriff: "kurbelrechner"`, für Geld `$ komma: 2` und `$ geld: "€"`, dazu ein bis sechs `+zettel stueck=11 preis=1202 bezahlt=13220` mit `# Fracht` und darunter `Kisten`. Auf genau einem ist zu wenig bezahlt. Oder ein einziger mit `voll=600`, dazu `$ heute: 300`. Texte in `+anfang`, `+stimmt`, `+fehlt` und `+ganz`.
- Halbe Sätze Schnitt an Schnitt legen: `$ handgriff: "haelften"`, freiwillig `$ schrift: "maschine"`, dazu drei bis sechs `+paar` mit `# linke Hälfte` und darunter der rechten, `+anfang`, `+falsch` und `+ganz`.
- Einen in Wellen zerschnittenen Bogen zusammenlegen: `$ handgriff: "kerbzettel"`, `$ spalten: 4`, freiwillig `$ lose:`, `$ rest: true`, `$ wappen: true`, je Stück `+stueck jahr=1891` mit `# was darauf steht`, einem Satz beim Anlegen und `! ` einem Satz zum Jahr. Mit `$ jahre: "1891,1909,1927,0"` liest man danach an der Farbe des Papiers das Jahr ab (`0`: erst jetzt), dazu `+anfang`, `+faecher`, `+ganz`, `+zuerst` und `+zuletzt`.
- Einen Umriss ausschneiden, möglichst in einem Zug: `$ handgriff: "scherenschnitt"`, `$ motiv: "hedda"`, freiwillig `+reihe` mit den Namen auf einem alten Foto von links (`Gerda, Ilse, ich, Traudl, ?, Rosi`), dazu `+anfang`, `+loch`, `+schere`, `+abgesetzt`, `+glatt` und `+kerben`.
- Die Zeichen einer Legende auf einer alten Karte wiederfinden: `$ handgriff: "landkarte"`, `$ ort: "33,49,Unterschartental"`, `$ wald: "12,32,12;9,46,9"`, `+anfang`, je Zeichen `+zeichen bahn art=zug wo=65,18;56,21;35,48` (genau eines ohne `wo`), darunter die Zeile der Legende und mit `++da`, was man denkt, wenn es seinen Platz hat, dann `+nirgends`, `+rest`, `+fetzen` und `+wort`.
- Mit der Stoppuhr messen, wer wem hinterhergeht: `$ handgriff: "stoppuhr"`, `$ wem: "radio"`, `+anfang`, je Uhr `+werk kuckuck nach=5` (`kirche`, `telefon`, `kuckuck`, `mond`, `standuhr`, `radio`, `wecker`; das erste mit `nach=0`), darunter, was man denkt, und mit `++nein`, was man bei der Frage hört, dann `+gleich`, `+frage`, `+selbst` und `+ja`.
- Einen Tisch decken, für wie viele sagt niemand: `$ handgriff: "tischdecken"`, `$ gaeste:` acht in der Reihenfolge der Stühle, `+anfang`, je Fenster `+fenster dritter leute=brenner,milo` oder `+fenster keller ding=kessel`, darunter, was man dort sieht, dann `+zuwenig`, `+mitte`, `+hocker`, `+stimmt`, `+loeffel`, `+servietten` und `+gedeckt`.
- Eine Pappfigur durch das aufgeschnittene Theater stellen: `$ handgriff: "zweimonde"`, `+anfang`, je Beobachtung `+sichtung walter um=21.00 ort=foyer bauch=links`, darunter die Aussage und in `++gut`, was man denkt, wenn die Figur dort steht, dann `+falsch`, `+seite`, `+zugleich`, `+doppelt`, `+welche`, `+nein` und `+zwei`. Die letzten beiden Beobachtungen sind zur selben Zeit.
- Krapfen essen, nur nicht den mit dem Senf: `$ handgriff: "krapfen"`, `$ wer: "milo"`, `$ senf: "ohne"`, `+anfang` mit den Hinweisen, dann der Reihe nach `+krapfen zucker` und andere (`glasur`, `streusel`, `ohne`, `kirsche`, `schoko`, `kokos`), darunter, was man denkt, wenn er aufgegessen ist (der mit dem Senf bleibt leer), dann `+pech`, `+neu` und `+uebrig`.
- Zu viel für eine Steckdosenleiste: `$ handgriff: "steckdosen"`, `$ grenze: 3500`, `+anfang`, ein `+geraet teekocher watt=1800 fest=ja` und drei oder vier weitere (`kaffee`, `handy`, `verstaerker`, `kette`), darunter, was beim ersten Einstecken geschieht, dann `+hell`, `+zuviel`, `+wieder` und `+knall`. Genau zwei dürfen zusammen zu viel sein.
- Durch eine geschlossene Tür: `$ handgriff: "milchglas"`, `$ bleibt: "rieke"`, `+anfang`, drei bis sieben `+schatten <person>` (darunter, was gerufen wird und was drinnen ankommt; mit `++wieder` schaut er noch einmal herein), `+falsch`, `+allein`, `+damals`, `+heute`, zwei oder drei `+wort` mit `# ` dem Satz (eines `gut=ja`, unter den anderen steht, warum er nichts nützt) und `+stimmt`.
- Die richtige Frage aus drei Papierstreifen: `$ handgriff: "fragestreifen"`, `$ wer: "zofe"`, wenn gewünscht `$ ort: "leiter"` (Bibliothek statt Treppe), `+anfang`, dreimal `+streifen <id>` mit je `++wort <id>` (eines `richtig=ja`) und dem Stück der Frage darunter, dann `+sagt wort=papier wer=katze` mit der Antwort (die erste, die passt, gilt; jede Frage braucht eine) und `+stimmt`.
- Augen zu, wie war es vorher: `$ handgriff: "augen"`, `$ ort: "arbeitszimmer"`, `+anfang`, und je Ding `+ding oeffner wann=damals` (fehlt jetzt), `wann=jetzt` (ist neu) oder ohne `wann` (war immer da), darunter, was gesagt wird. Statt des Zimmers auch `$ ort: "tablett"` oder `"silbertablett"` (Silber auf rotem Samt) mit `$ felder: 12` und je Ding `+ding ring was=inselkringel platz=3 dreh=20 wann=damals` (Plätze zählen ab eins).
- Tanzen lernen: `$ handgriff: "tanz"`, `$ wer: "tazio"`, `$ schuhe: "stiefel"`, je Figur `+figur bogen bahn=bogen schritte=r,l,r,l,r,-` mit `# ` Name, darunter, was vor dem Vortanzen gesagt wird, `! ` wenn sie sitzt, `? ` wenn man sie noch einmal tanzt. Schritte: `r`, `l`, `h` (hüpfen), `-` (Pause), `v` (verbeugen), immer drei je Takt. Dazu `+anfang`. Felder: `docs/HANDGRIFFE.md`.
- Zwei Schriften vergleichen: `$ handgriff: "doppellupe"`, `$ wer: "fatma"` (wer die Funde kommentiert), `+blatt links papier=schild fehler=e:haengt` und `+blatt rechts papier=bogen fehler=e:haengt,N:ecke` mit `# ` was es ist und darunter jeder Zeile des Blatts, je Fund `+paar zeichen=N gleich=nein` mit dem, was gesagt wird, dazu auf Wunsch `+stelle blatt=links` (`# ` Frage, die Zeile, `> ` Antwort), `+anfang`, `+gewoehnlich`, `+falsch`. Jedes Zeichen muss auch auf den englischen Blättern stehen, das prüft `bauen.py`.
- Tonband schneiden und kleben: `$ handgriff: "klebelade"`, `$ wer: "hedda"` (wer dabei zusieht), je Stück in der richtigen Reihenfolge `+stueck gabeln zeichen=gabel klang=tisch_besteck`, darunter erst, was auf der Karte steht, dann, was man hört, mit `! `, was gesagt wird, wenn es noch nicht dran war. `verkehrt=ja`: hängt falsch herum, `zart=ja`: nur langsam ziehen. Dazu `+anfang`, `+strich`, `+verkehrt`, `+zart`, `+daneben`, `+reiben`. Felder: `docs/HANDGRIFFE.md`.
- An der Uhr drehen und Lücken füllen: `$ handgriff: "zeitraffer"`, `$ von: "16.00"` (wann der Film beginnt), je Schritt in der richtigen Reihenfolge `+schritt feder um=16.45`, darunter erst, was geschieht, dann, was man danach sieht, mit `! `, was gesagt wird, wenn die Hand noch nicht dran war. Schritte: `feder`, `schere`, `suche`, `ordnung`, `tee`, `donner`, `besuch`. Dazu `+anfang` und `+streifen` (die Wörter auf dem ausgeschnittenen Stück). Felder: `docs/HANDGRIFFE.md`.
- Am Telefon eine Meldung kürzen: `$ handgriff: "kuerzen"`, `$ wer: "chef"` (wer am anderen Ende ist), dazu `$ aussehen: {…}`, wenn diese Person nirgends sonst vorkommt, je Satz in der richtigen Reihenfolge `+satz dolch`, darunter erst der lange Satz, dann der kurze, der nach dem Streichen übrig bleibt, dann, was gesagt wird, wenn er durch ist, mit `! `, was gesagt wird, wenn er noch nicht dran ist. Dazu `+anfang`, `+zulang`, mehrmals `+fehlt`, und mit `+weg` und `+wieder` bricht in der Mitte einmal die Leitung ab. Ohne Telefon: `$ ort: "halle"` (jemand lauscht hinter der Tür, mit `$ stumm: true`), `"amt"` (ein Formular am Pult) oder `"besuch"` (ein Tisch, zwei Finger als Schere), dazu `+streich` (was gestrichen gehört) und mit `$ beliebig: true` jede Reihenfolge. Felder: `docs/HANDGRIFFE.md`.
- Drahtknäuel im Lampenlicht drehen: `$ handgriff: "drahtschatten"`, `$ wer: "pip"` (wer die Bilder kommentiert), `$ amt: "nadia"` (wer die Reihenfolge prüft), je Bild in der richtigen Reihenfolge `+figur hammer`, darunter die Zeile fürs Blatt und in der nächsten Zeile, was gesagt wird, wenn man es erkennt, mit `! `, was gesagt wird, wenn die Zeile zu weit oben steht. Heißt das Motiv anders als die Kennung, `motiv=hammer`. Dazu `+kopf`, `+anfang`, `+ordnung` und `+stimmt`. Mit `$ ordnen: false` ist nach dem letzten Bild Schluss. Felder und Motive: `docs/HANDGRIFFE.md`.
- Wer kann nicht stillstehen: `$ handgriff: "statuen"`, je Gestalt von links nach rechts `+statue tazio art=wippt` mit `# ` Name, darunter, was auf der Karte steht, `> ` was sie sagt, wenn man sie erkennt, `! ` was sie sagt, wenn man sie für jemand anderen hält. Wer wirklich stillsteht, hat `art=still` und nur `# ` und `! `. Dazu `+anfang`. Arten: `docs/HANDGRIFFE.md`.
- Mit dem Sprachrohr über den Kanal rufen: `$ handgriff: "zuruf"`, `$ drueben: "grimani"`, je Sache `+ruf was` mit `# ` was drüben ankommen soll, `> ` der Antwort, wenn es ankommt, und je Wort `++wort graf richtig=ja`, darunter das Wort in GROSSBUCHSTABEN, bei den falschen mit `! `, was sie stattdessen verstehen. Nur das richtige kommt ohne E und I aus, auf Deutsch und auf Englisch. Dazu `+anfang` und `+verweht`. Felder: `docs/HANDGRIFFE.md`.
- Korken in eine Weste stecken und eine Puppe schwimmen lassen: `$ handgriff: "schwimmprobe"`, `$ wer: "nico"`, je Puppe `+puppe patata art=kartoffel korken=3 lasten=saebel,stiefel` mit `# ` dem Namen, darunter, was man über sie weiß, mit `! `, was gesagt wird, wenn sie schwimmt. Dazu `+anfang` und `+schief`, `+tief`, `+sinkt`. Welche Lasten mit wie vielen Korken gehen: `docs/HANDGRIFFE.md`.
- Kerzenlicht über drehbare Spiegel lenken: `$ handgriff: "spiegellicht"`, `$ karte: ["###F###", …]` (Kerze `>`, Spiegel `0` bis `3`, festgeschraubt `a` bis `d`, Säule `#`, Wandspiegel in Großbuchstaben), je Wandspiegel `+glas f was=neunter ziel=ja` oder `+glas a wer=tazio sagt=tazio` mit `# ` dem Namen auf dem Schild, darunter, was man sieht oder was die Person sagt. Dazu `+anfang` und, wenn das Ziel am Ende fort sein soll, `$ verschwindet: true`. Felder: `docs/HANDGRIFFE.md`.
- Zettel mit Magneten an eine Tafel hängen: `$ handgriff: "magnettafel"`, `$ wer: "tugba"` (wem die Tafel gehört), `$ tanzt: "baran"` (wer am Ende gegen die Wand tanzt), je Zettel in der Reihenfolge der Zeiten `+zettel torte um=00.00 bild=torte spur=hut`, darunter, was draufsteht, und in der nächsten Zeile, was gesagt wird, wenn er hängt, mit `! `, was gesagt wird, wenn er am falschen Platz hängt. Nur Zettel mit `spur` (`sahne`, `leuchter`, `russ`, `akku`, `hut`) liegen unten. Dazu `+anfang`, `+tanz` und `+haengt`. Felder: `docs/HANDGRIFFE.md`.
- Ein Protokoll auf der Schreibmaschine tippen: `$ handgriff: "protokoll"`, `$ wer: "swantje"`, je Satz in der richtigen Reihenfolge `+satz kiste`, darunter der Satz mit Punkt am Ende und in der nächsten Zeile, was gesagt wird, wenn er dasteht, mit `! `, was gesagt wird, wenn er noch nicht dran ist. Dazu `+kopf`, `+anfang`, `+rand`, `+klemmt`, `+trocken` und `+zart`. Der letzte Satz ist am besten der kürzeste, sein Punkt braucht Kraft. Felder: `docs/HANDGRIFFE.md`.
- Jemandem diktieren, der langsam schreibt und schlecht hört: `$ handgriff: "diktat"`, `$ wer: "moser"`, dazu wenn nötig `$ ort: "pforte"` für ein Pförtnerhaus, je Satz in der richtigen Reihenfolge `+satz taler` mit `# ` und dem Stichwort, darunter der Satz und in der nächsten Zeile, was er sagt, wenn alles stimmt, mit `! `, was er fragt, wenn der Satz noch nicht dran ist, und mit `? `, was bei ihm ankommt: derselbe Satz, in jeder Sprache ist genau ein Wort anders (`bauen.py` prüft es). Dazu `+kopf`, `+anfang`, `+schnell`, `+halb`, `+offen` und beliebig viele `+daneben`. Felder: `docs/HANDGRIFFE.md`.
- Einen Abend mit den Händen eines Butlers nachgehen: `$ handgriff: "dienst"`, je Zeile seines Dienstplans in der richtigen Reihenfolge `+zeile tee um=10.00` (auch `loeffel`, `schluessel`, `donner`, `lampen`, `silber`, `kissen`, `klopfen`) mit `# ` und dem, was auf dem Blatt steht, darunter, was dasteht, wenn es getan ist, mit `! `, wenn sie noch nicht dran war, und mit `? `, wenn man nach dem greift, was liegen bleiben soll. Dazu `+kopf` (der Wochentag), `+anfang` und `+klirrt`. Felder: `docs/HANDGRIFFE.md`.
- Zuflüstern im Theater: `$ handgriff: "souffleur"`, `$ wer: "sacht"`, je Karte in der richtigen Reihenfolge `+karte krone geste=krone pause=ja` (auch `fenster`, `drohen`, `werben`, `ablegen`, `platz`, `horchen`, `schwoeren`) mit `# ` und dem Satz, darunter, was auf der Bühne geschieht, mit `! `, was dasteht, wenn man genau diese Karte an der falschen Stelle flüstert. Dazu `+anfang`, `+psst` (wer in die Pause flüstert) und `+daneben`, gern mehrere. Felder: `docs/HANDGRIFFE.md`.
- Zerknüllte Briefe: `$ handgriff: "knuell"` und `$ unterschrift: "Fatma"`, in alten Fällen `$ stil: "palazzo"`, je Satz des Briefs in der richtigen Reihenfolge `+blatt gruss papier=karo` (auch `linie`, `serviette`, `skizze`, `tuete`, `quittung`) mit `# ` und dem Satz, der stimmt, darunter, was jemand dazu sagt, mit `! `, was jemand sagt, wenn er zu früh kommt. Darunter ein oder zwei `++statt` mit `# ` und einem Satz, der es nicht ist, und dem, was jemand dazu sagt. Dazu `+fremd drache papier=tuete`, `+anfang`, `+reisst` und `+gegen`. Felder: `docs/HANDGRIFFE.md`.
- Blitzfotos: `$ handgriff: "blitz"`, je Person in der Reihenfolge des Abends `+gang azad uhr=23/52 art=klemmt traegt=tasche gang=gummi` (dazu `zurueck=ja`, wenn sie herauskommt; `art=sucht` gehört auf kein Bild) mit `# Name`, darunter, was auf dem Bild zu sehen ist, und mit `! `, was vorher gerufen wird. Dazu `+anfang`, `+suppe`, `+daneben` und `+nochmal`. Felder: `docs/HANDGRIFFE.md`.
- Menschenkette: `$ handgriff: "kette"`, `$ bild: "kabel"` oder `"schacht"`, je Person in der richtigen Reihenfolge `+steht enzo` (dazu `gruppe=ja` für Leute auf Klappstühlen, im Schacht `figur=turm`) mit `# Name`, darunter, wo sie stehen will, mit `! `, was geschieht, wenn sie als Erste falsch steht, und mit `? `, was dasteht, wenn sie hält. Dazu `+anfang` und `+daneben`. Felder: `docs/HANDGRIFFE.md`.
- Kasse: `$ handgriff: "kasse"`, je Häufchen `+haufen hilde worin=teller soll=1/0/2/1/3/4/6/5 ist=1/0/2/1/3/4/5/5 fremd=knopf schein=20` (acht Zahlen von 2 € bis 1 Cent, ohne `ist` stimmt alles) mit `# Name`, darunter, was man beim Ausleeren liest, mit `! `, was gesagt wird, wenn es gezählt ist; `+fremdes hilde` für das, was kein Geld ist. Dann `+gang` und je Person `+gaenger hilde gang=schlappen klang=muenze wo=links sohle=pantoffel hat=ja` mit `# Klick!`, darunter, was unter dem Schuh zu sehen ist (bei den anderen `klebt=feder` statt `hat=ja`), `+klebt`, `+anfang`, `+daneben`.
- Pantomime: `$ handgriff: "pantomime"`, `$ wer: "poldi"`, je Ratespiel `+runde glocke gesten=ohr,schuetteln klang=szene_ruehren:0.8` (die Kennung ist die der richtigen Karte), darunter, worum es geht, mit `! `, was danach geschieht. Karten: `+karte salz was=salzstreuer passt=schuetteln` mit `# Salzstreuer`, darunter, wie die Person schaut, wenn man sie hochhält. Dazu `+anfang` und `+daneben`. Gesten stehen in `docs/HANDGRIFFE.md`. Vor dem Radio: `$ salon: "5A2438"` (Farbe der Tapete) macht aus dem Studio einen Salon.
- Papierstreifen: `$ handgriff: "streifen"`, `$ bild: "maschine"` (oder `hand`, `zettel`, `asche`, `kopie`, `loesch`, `urkunde`, `rolle`, `ablauf`), `+zeilen` mit einer Zeile je Streifen in der richtigen Reihenfolge, `+anfang`, dazu wenn gewünscht `$ spiegel: true` (Spiegelschrift, antippen dreht um), `$ heikel: true` mit `+bricht`, und `+daneben`.
- Waage: `$ handgriff: "waage"`, `$ mit: "oskar"` und `$ mit_wiegt: 48` (wer nicht heruntergeht), je Rolle `+rolle drei buch=21 wiegt=63 farbe=a8483e`, darunter, was dasteht, wenn sie gewogen ist. Genau eine wiegt etwas anderes, als im Buch steht. Dazu `+anfang`, `+allein`, `+ruf` und `+daneben`, gern mehrmals.
- Kochen: `$ handgriff: "kochen"`, `$ gefaess: "topf"` (`topf`, `eimer`, `schuessel`), `$ ort: "kueche"` (`kueche`, `zelt`, `grabung`), `$ feuer: true`, wenn es anbrennen kann. Das Rezept Zeile für Zeile: `+zutat kurkuma tat=streuen runden=3` mit `# Kurkuma`, darunter, was dann dasteht, mit `! `, was man danach denkt, und mit `> `, was jemand sagt, wenn sie zu früh kommt. `mit=ja` heißt: zusammen mit der vorigen. Dazu `+anfang`, `+rat` (Tipps der Reihe nach) und `+ruf eile` (`eile`, `erst`, `brennt`, `weint`, `nachsehen`, `spaeter`). Welche `tat` es gibt: `docs/HANDGRIFFE.md`.
- Maschine: `$ handgriff: "maschine"`, `$ bild: "notstrom"` (`notstrom`, `seilbahn`, `aufzug`), `$ wer: "kubin"`, wenn jemand im Fahrstuhl steckt. Je Schritt `+schritt auf teil=bremse art=ziehen langsam=ja`, darunter die Zeile der Anleitung, mit `! `, was dann geschieht, und mit `> `, was jemand sagt, wenn man das Teil zu früh anfasst. Dazu `+anfang`, `+rat` (Tipps der Reihe nach) und `+ruf lahm` (`eile`, `laeuten`, `lahm`, `ungeduld`, `zukurz`, `zuweit`, `spaeter`). Welche `art` es gibt: `docs/HANDGRIFFE.md`.
- Handwerk: `$ handgriff: "handwerk"`, sonst wie die Maschine. Der beste Ersatz für eine Liste, die man nur sortiert (`art=reihe`): Kennung und Titel bleiben, die Zeilen der Liste werden zu den Schritten und behalten ihre Stimme. `$ bild: "uhrwerk"` (`uhrwerk`, `kaminfeuer`, `bandgeraet`, `bogentuer`, `ritterhelm`, `handtuchschwan`, `bechertablett`, `kistenstapel`, `sturmlaken`, `erstehilfe`, `neonschild`, `maskentisch`, `kerzenprobe`, `zuckerrose`, `marmortisch`, `nikolausmuetze`), je Schritt zum Beispiel `+schritt naegel teil=nagel1,nagel2 art=tragen` (`tragen`, `wischen`, `druecken`, `klopfen` und alles, was die Maschine kann). `+ruf taste6` sagt etwas, wenn man ein Teil anfasst, das in keinem Schritt vorkommt, `+ruf los`, wenn man beim Drücken zu früh loslässt. Gesichter im Bild: `$ gaeste: ["countess", "waiter"]`. Steht im Bild etwas auf Papier: `+zettel`, darunter die Zeilen mit `- `. Die Teile je Bild stehen in `docs/HANDGRIFFE.md`.
- Chemische Probe: `$ handgriff: "chemie"`. Je Schritt `+schritt tropfen` (`tee`, `flamme`, `tropfen`, `zaehlen`, `papier`), Texte wie bei der Maschine. Dazu `+anfang`, `+rat` und `+ruf warm` (`warm`, `einer`, `nass`, `brodelt`, `zuviel`, `eile`, `spaeter`). `$ bis: 20` sagt, bis wohin gezählt wird.
- Mischpult: `$ handgriff: "regler"`, `$ schilder: ["3", "5", "12"]` (der letzte ist der, um den es geht), dazu `+hoert`, `+pfeift` und `+nochmal` mit je einem Satz.
- Telefonvermittlung: `$ handgriff: "vermittlung"`, je Anrufer `+leitung crane nach=foyer` mit `# Schild`, darunter, was man hört, und mit `! `, was geschieht, wenn es stimmt (ohne `nach=` will er nur, dass jemand zuhört). Unten `+anschluss foyer` mit `# Schild` (oder ohne) und darunter, was dort ein falscher Anrufer auslöst. `+kurbel`, wenn man danach selbst anruft.
- Gießen: `$ handgriff: "giessen"`, dazu je Fund `+fund hut was=fingerhut x=66 y=62 gross=0.8 farbe=C0282D klumpen=ja` mit `# Name` und einem Satz. `x` und `y` zählen von 0 bis 100 auf der Erde. `klumpen=ja` liegt unter einem Erdklumpen, `schief=ja` steckt von Anfang an schief in der Erde (Schilder), alles andere kommt heraus, wenn die Erde satt ist. `noetig=nein` darf man übersehen. `+ende` steht am Schluss.
- Schleifen: `$ handgriff: "schleifen"`, dazu `+wechsel` mit dem, was jemand sagt, wenn die erste Klinge stumpf ist.
- Etwas, das an einem Ding sitzt (Wachs auf einem Deckel, ein Zettel im Stiefel): `+ding dose was=blechdose …` und `+fund tropfen was=wachs auf=dose x=2 y=-1`; `x` und `y` zählen dann in den Einheiten des Dings, von seiner Mitte aus.
- Im Nebel mit der Hand an einer warmen Leitung entlang: `$ handgriff: "leitung"`, dazu `+anfang`, viermal `+abdruck` mit dem Satz dazu (der Reihe nach), je falschem Rohr `+rohr kuehlraum` (`wasser`, `kuehlraum`, `kontor`, `probiersaal`) mit dem, woran man es merkt, `+heiss` und `+da`.
- Ein Schwein oder einen Pfau statt der Schildkröte lockt man mit `$ handgriff: "locken"`, `$ tier: "schwein"` (oder `"pfau"`), `$ name: "Trüffel"`, `$ blaetter: 10` und `$ feld: [...]` (Zeichen: `docs/HANDGRIFFE.md`).
- Ruhig bleiben gibt es auch vor einem Pudding: `$ handgriff: "stille"`, `$ bild: "pudding"`. Und an einer Tür, hinter der zwei stehen, die sich nicht trauen: `$ bild: "trennwand"`, `$ leute: ["eugenie", "philippa"]`. Oder vor einem Kessel, dem alle helfen wollen: `$ bild: "kessel"`, dazu bis zu acht `$ leute:`. Oder als Statue auf dem Ball: `$ bild: "sonne"`, sechs Momente.
- Eine Sitzordnung als Liste (`art=gitter`) wird als `tischordnung` viel schöner: Die Hinweise werden zu `+regel`-Sätzen, Plätze mit Namen zu `+marke`. Marken lieber oben und an den Seiten, unten stehen die Gäste. Höchstens sechs kurze Regeln, sonst wird der Tisch auf dem Handy klein.
- Schlussfrage von Funk, Wand, Geräuschen und Schritten: `+frage` mit einer Zeile, dann 2 bis 4 Mal `+antwort` (die eine mit `richtig=ja`), bei den falschen `! `, warum nicht.

## Was wohin gehört
- `? ` (Hilfe) und `! ` (Schluss) eines Rätsels dürfen vor oder nach den Teilen stehen, sie landen immer beim Rätsel. Nur `+person`, `+schnipsel`, `+antwort` und die Dinge bei `geraeusche` nehmen das erste `! ` für sich (warum es falsch ist).
- `+ende` hinter einer Runde im Verhör leitet die nächste Runde ein; `+falsch` darf mehrmals stehen, die Sätze gehen reihum.
- Das Bauwerkzeug meldet jede Zeile, die nirgends im Kapitel ankommt („Kommt im Spiel nicht vor“).

## Tote, frühere Kapitel, Sprache
- `tot=edmund` im Kopf: Die Figur liegt auf der Karte und spricht nicht mehr.
- Fragt ein Kapitel nach `g_…` oder `nimmt`-Fakten, spielt der Prüfer es zweimal durch, einmal mit allem und einmal ganz ohne. Es muss beide Male zu Ende gehen.
- `python3 tool/ermittlung/stil.py tool/ermittlung/<akte>/<nr>.txt` prüft die Vorleseregeln: kurze Sätze, keine Ziffern, kein Alkohol und kein Rauch, keine Gedankenstriche.
- Fakten mit `bleibt` sind im ganzen Spiel einmalig: am besten mit dem Kürzel der Akte beginnen (`rm_`, `si_`, `ne_` …).
