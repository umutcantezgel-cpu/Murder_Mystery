# Kurbel und Klavier (`/stummfilm`)

Wien, Oktober bis Dezember 1928, Mondschein-Lichtspiele. Man sitzt am Klavier unter der Leinwand und begleitet den Fortsetzungsfilm
„Die Nachtigall oder Die gestohlenen Stimmen“. Der Vorführer dreht die Kurbel so schnell, wie gespielt wird: Wer schleppt, lässt die
Leute schleichen, wer hetzt, bringt sie zum Rennen, und wer aufhört, riskiert, dass der Film durchbrennt.

Zwölf Abende, 53 Filmszenen, 25 Notenblätter. Vor jeder Szene steht ein Zwischentitel, dann sucht man eines von drei Blättern aus.
Nach dem Film liegt am Leuchttisch ein Streifen, in dem Bilder fehlen: Schnitt finden, das richtige Stück aus der Keksdose einsetzen,
und auf dem Rand steht ein eingeritzter Buchstabe. Zwölf Buchstaben ergeben, wer den Film wirklich gemacht hat.

## Wo was liegt

| Datei | Inhalt |
|---|---|
| `content/stummfilm/01.txt` bis `12.txt` | ein Abend: Gespräche, Filmszenen, Schneiderätsel |
| `content/stummfilm/dreh01.txt` bis `dreh12.txt` | Vilmas Film: ein Drehtag |
| `content/stummfilm/noten.txt` | die Notenblätter |
| `content/stummfilm/saal.txt` | Namen und wiederkehrende Wörter |
| `lib/stummfilm/spielwerk.dart` | die Kurbel: Takt, Treffer, Tempo, Publikum, Brand (ohne Bild und Ton) |
| `lib/stummfilm/walze.dart` | die Notenrolle, auf der die Noten ankommen |
| `lib/stummfilm/film.dart`, `filmbild.dart` | Szenen lesen und zeichnen |
| `lib/stummfilm/puppen.dart`, `schatten.dart`, `dinge.dart`, `kulissen.dart` | Scherenschnitte: Figuren, Haltungen, Dinge, Orte |
| `lib/stummfilm/gesichter.dart`, `orte.dart`, `gespraech.dart` | das Kino und seine Leute zwischen den Filmen |
| `lib/stummfilm/leuchttisch_seite.dart` | das Schneiderätsel |

Der **Restefilm** (`lib/stummfilm/reste.dart`, `content/stummfilm/reste.txt`) klebt jeden Tag drei Szenen aus den gespielten Abenden zusammen, mit
neuen Tafeln und anderen Blättern. Neue Tafeln sind eine Zeile in `reste.txt`.

Texte stehen immer als `Deutsch // English`. Leerzeilen und Zeilen mit `//` am Anfang zählen nicht (in `noten.txt`: `#`).

## Ein Abend

```
titel Ein Loch im Film // A Hole in the Film
folge Die stumme Primadonna // The Silent Prima Donna
plakat 3 20                 Bild fürs kleine Plakat: Szene, Schlag
zeichen V                   Buchstabe auf dem Streifen
leuchttisch 1 35 1 16 6 3   Szene, erster Schlag, Schläge je Bild, Bilder, Schnitt vor Bild, wie viele fehlen
falsch 1 46                 falsches Stück in der Dose: Szene, erster Schlag (mit `verkehrt`: rückwärts)
ende …                      nur wenn die letzte Tafel anders heißen soll als „Ende der Folge“

== davor                    Gespräch vor dem Film, ebenso `danach` und `schluss` (nach dem Leuchttisch)
ort kassa                   strasse, kassa, saal, kabine, dahinter, leuchttisch
kment: Deutsch // English
```

Im Kino siezt man sich, auch Sie am Klavier. Höchstens 25 Wörter je Satz, keine Gedankenstriche, kein Alkohol.

## Eine Filmszene

Alle Zeiten sind Schläge der Musik, keine Sekunden. `10-20` heißt von bis, `10` heißt ab da.

```
== szene <kulisse> <farbe>
```

- Kulissen: `dach bruecke gasse hafen turm salon oper gericht atelier museum bahnhof zug prater wald burg keller kanal himmel`
- Farben: `nacht gold rot gruen rosa sepia lila`; mit `licht 40 rot` wechselt sie mittendrin

| Zeile | Bedeutung |
|---|---|
| `karte …` | Zwischentitel davor |
| `laenge 64` | Schläge |
| `will liebe 3 fest 2` | welche Stimmung passt, 1 bis 3 (Stimmungen: `saal.txt`) |
| `pult nachtigall cancan trauermarsch` | die drei Blätter zur Wahl; mindestens eines muss gut passen |
| `tempo 1.1`, `tempo 40 1.3` | Wunschtempo von Anfang an oder ab einem Schlag |
| `figur uhu 1.06 <` | Figur, Platz in Bildbreiten, Blick nach links; dazu `y 0.2`, `g 1.2` (Größe), `vorn` |
| `figur wache=gaenserich 0.4` | dieselbe Puppe unter anderem Namen |
| `ding falle=trichter 0.86 y -0.4` | ein Ding |
| `6-20 uhu schleicht x 0.4` | Haltung und Weg; auch `y`, `g`, `dreh`, `<`, `>` |
| `8-20 spatz haelt laterne` | trägt ein Ding |
| `12 uhu da`, `40 uhu weg` | taucht auf, ist weg |
| `! 34 rasten` | Geräusch hinter der Leinwand, genau auf den Schlag |
| `pause 30-34` | Stille: Hier darf niemand spielen |
| `wirbel 40-44` | Taste halten, bis der Wirbel um ist |
| `kamera 10-20 0.3` | Schwenk |
| `nah 34-42 pfau 2.3` | Nahaufnahme |
| `schnee`, `regen 10-30`, auch `funken federn voegel konfetti rauch` | was durchs Bild fliegt |
| `blende pfau` | worauf sich am Ende die Blende schließt |
| `schnitt 36` | hier springt der Film, weil Bilder fehlen |

- Haltungen: `steht geht laeuft schleicht tanzt klettert winkt lacht weint zittert horcht zeigt greift erschrickt droht verbeugt kniet sitzt liegt traegt springt faellt haengt fliegt lauscht denkt dirigiert fuehlt`
- Die Zeilen einer Figur müssen der Reihe nach stehen. Was zuletzt galt, gilt weiter.

## Ein Notenblatt

```
blatt tell
titel Wilhelm Tell, Finale // William Tell, Finale
von Gioachino Rossini, 1829
passt verfolgung ritt triumph
tempo 138
takt 2
l galopp | C | C | G7 | C          linke Hand: Muster, dann ein Akkord je Takt
r g4/8 g4/16 g4 g4/8 g4/16 g4 | …  rechte Hand: Note/Länge, die Länge gilt weiter
```

Muster: `walzer galopp stride marsch schleich glocken halten orgel wiege wiege6 wiegenlied gymno harfe staccato ritt stampf tango tremolo`.
Nur gemeinfreie Melodien oder eigene.

## Selbst geklebt

Aus gespielten Szenen wird am Klebetisch (`klebetisch_seite.dart`) ein eigener Film: zwei bis sechs Stücke, zu jedem eine eigene Tafel, das
gemeinte Notenblatt, eine Farbe und ein Tempo. Der ganze Film (`Eigenfilm` in `eigenfilm.dart`) steckt als Code in einem Link
(`/stummfilm?film=<Code>&von=<Name>`), es braucht keinen Server. Wer ihn öffnet, bekommt eine Ansage, spielt ihn und rät, welches Blatt
gemeint war (`geschickt.dart`). Im Regal liegen bis zu zwölf Filme (`Kinostand.eigene`).

Damit verschickte Filme weiter laufen: Szenen nicht umsortieren, Abende nur hinten anfügen, Namen von Notenblättern (`blatt …`) nicht
ändern, `Eigenfilm.farben` nur hinten ergänzen.

## Zu zweit

Schalter „Zu zweit“ auf der Eingangsseite (`Kinostand.zuZweit`). Eine Person dreht die Kurbel (`Kurbel` in `spielwerk.dart`, das Rad in
`kurbelrad.dart`), die andere spielt. Der Film läuft dann so schnell, wie gekurbelt wird, und verpasste Noten sind vorbei. Kurbel und Klavier
zählen in der Note gleich viel.

- Drehen: ein Finger oder die Maus im Kreis, oder die Pfeile ↑ → ↓ ← der Reihe nach. Am Controller kurbelt das Steuerkreuz, X und A spielen.
  Der Lichtpunkt läuft im gewünschten Tempo voraus.
- Ab der zweiten Szene klemmt der Film etwa alle zwanzig Sekunden, nie bei einem Geräusch, einer Pause oder einem Wirbel (`_verhaken`). Eine gute
  halbe Umdrehung zurück löst ihn. Wer spielt, hält den Saal solange mit zwei Tasten im Wechsel bei Laune, sonst brennt der Film durch.
- Der geduldige Saal und das Walzenklavier gehen auch zu zweit: Dann kurbelt man zu fertiger Musik.

## Vilmas Film (die Drehtage)

Nach dem zwölften Abend: Frühling 1929, zwölf Vormittage, `content/stummfilm/dreh01.txt` bis `dreh12.txt`. Vilma Sárkány steht hinter der
Leinwand und bewegt ihre Figuren nach Gehör. Jede Szene hat eine Seite im Drehbuch und drei Blätter, und **jedes Blatt ergibt eine andere
Klappe**. Danach sagt Vilma etwas dazu, und man nimmt die Klappe oder dreht noch eine. Falsch ist keine, eine ist die aus dem Drehbuch.

Der Film heißt „Der Schatten, der kündigte“: Der Schatten von Kommerzialrat Frack kündigt, sucht Arbeit, verschwindet im Nebel, wird von der
Laternenputzerin Lerche gerettet, gewinnt vor Gericht und bekommt am Ende ein eigenes Licht und damit eine Farbe.

Die Geschichte im Kino: Auf jeder entwickelten Rolle ist ein Bild zu viel, darauf ein ausgeschnittener Vogel, jedes Mal ein wenig besser.
Direktor Melzer kommt nachts und lernt heimlich schneiden („Schneiden Sie ihr einen Vogel“, zwölfter Abend). Am elften Drehtag fragt das Spiel
„Wer war es?“. Vorher nirgends verraten, auch nicht in Werbetexten. Die gefundenen Vögel sind ein Daumenkino.

Der zwölfte Tag ist die Premiere: aus jedem Drehtag läuft die Szene von seinem `plakat`, in der Klappe, die man genommen hat, und die letzte
Szene entsteht vor vollem Saal (`Kinoprogramm.premiere`).

```
zuviel 1 tuerkisch 10 4 8 6 0.8 0.36 0.5   Szene, Blatt, erster Schlag, Schläge je Bild, Bilder, welches; Platz und Größe des Vogels darauf
== wer melzer                               „Wer war es?“: je Zeile eine Person und was gegen sie spricht
== szene gasse gold
auftrag …                                   die Seite im Drehbuch
figur, ding, wetter …                       gilt für alle drei Klappen
klappe hummel                               ab hier nur mit diesem Notenblatt, bis zur nächsten `klappe`
kurz …                                      wie die Klappe heißt
sagt …                                      Vilma dazu
gut                                         so stand es im Drehbuch (genau eine)
```

Dazu bei Figuren: `schatten` (halb durchsichtig), `bunt`, `ohne` (wirft keinen Schatten), `flach 1` (liegt am Boden). `wurf` in der Szene: alle
werfen Schatten. Ein Schatten braucht einen hellen Grund, vor Regalen und Bänken sieht man ihn schlecht.

## Prüfen und ansehen

```
flutter test --no-pub test/stummfilm                            ein Roboter spielt jeden Abend, Sprachregeln, Schneiderätsel sichtbar genug
FOLGE=3 SZENE=2 BILDER=12 flutter test --no-pub tool/bild/stummfilm_szene_test.dart    Bilder einer Szene nach build/stummfilm/
DREH=1 FOLGE=3 BILDER=10 flutter test --no-pub tool/bild/stummfilm_szene_test.dart     alle neun Klappen eines Drehtags
ZWEI=1 SZENE=2 SEK=9 flutter test --no-pub tool/bild/stummfilm_seite_test.dart  die Spielseite mit der Kurbel, auch geklemmt
NUR=rede ABEND=4 GERAET=pc flutter test --no-pub tool/bild/stummfilm_seiten_test.dart  Seiten (uebersicht, rede, tisch, ende, kleben, geschickt, plan, dreh; pc, hoch, quer)
flutter test --no-pub tool/bild/stummfilm_schnitt_test.dart     sucht gute Stellen für das Schneiderätsel
```

Die Gespräche sind eingesprochen (Band `stummfilm`, `packages/mordakte_klang/werkstatt/stimme.py stummfilm`, mit `NUR=dreh` nur Vilmas Film). Ein geänderter Satz bleibt
stumm, bis er neu aufgenommen ist.
