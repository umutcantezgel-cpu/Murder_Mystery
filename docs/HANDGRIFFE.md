# Handgriffe

Szenen, in denen man selbst Hand anlegt. Es gibt eine Tür für alle:

```dart
import 'package:mordakte/handgriffe/handgriff_szene.dart';

HandgriffSzene(szene: szene, daten: daten, onFertig: (e) => …, onZurueck: () => …)
```

`daten` sind die `PartyDaten` der Akte, nur `tathergang` braucht sie.
`szene` ist die JSON-Beschreibung, das Feld `handgriff` nennt die Art. `onFertig`
bekommt ein `HandgriffErgebnis`: `geschafft`, `guete` (3 ohne Hilfe, 2 mit etwas
Hilfe, 1 mit viel Hilfe) und `gefunden` (Kennungen). Wer abbricht, löst nur
`onZurueck` aus. Zeitdruck gibt es nicht. Finger, Maus, Tasten und Controller
gehen überall: Pfeile lenken den Zeiger, Enter oder A drückt (halten zieht),
Ziffern, Bild auf und ab oder LB und RB wählen ein Werkzeug, T oder Y gibt einen
Tipp, F oder X drückt den goldenen Knopf, Escape oder B geht zurück.

Wer nach fünf Tipps noch nicht weiter ist, darf die Aufgabe abgeben (`lib/handgriffe/beistand.dart`). Das geht überall, wo
`HandgriffSzene` ein `onAbgeben` bekommt: in den Kapiteln, in der Altstadt und bei der Post, nicht im Rätselkabinett. Dafür
muss jede Szene ihren `HandgriffRahmen` mit `onTipp` benutzen. Beim Schleichen fragt es nach dem dritten misslungenen Versuch.
Nachspielen: `ABGEBEN=1` vor `tool/ermittlung/durchspielen.py`.

`auftrag` und `frage` haben auf dem Handy zwei Zeilen, also höchstens etwa 60 Zeichen.

Plätze `x` und `y` sind Hundertstel der freien Fläche, `gross` ist ein Faktor
(1 ist die übliche Größe), `dreh` sind Grad, Farben sechsstellig ohne `#`.
Übersetzt werden: `titel`, `auftrag`, `frage`, `ende`, `name`, `text`, `kopf`, `gruss`, `worte`,
`aussagen`, `notizen` und die Texte in `einwaende`.

Beispiele zum Abschreiben: `test/handgriffe/szenen.dart`. Ansehen:
`flutter test tool/bild/handgriff_bogen_test.dart` (Bilder in `build/bild/`,
`GERAET=pc` für quer).

Eine neue Art braucht außerdem eine Schublade im Rätselkabinett, siehe `docs/KABINETT.md`.

## `nahaufnahme`: eine Stelle absuchen

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende` | Überschrift, ein Satz, Text auf der letzten Karte (darf fehlen) |
| `grund` | `schreibtisch`, `dielen`, `parkett`, `teppich`, `laeufer`, `erde`, `gras`, `stein`, `pflaster`, `fliesen`, `sand`, `schnee`, `asphalt`, `samt`, `leinen`, `metall`, `papier`, `kork`, `wasser`, `schokolade` (fest und glatt wie ein Spiegel), `marmor`; als Ort: `fenster`, `eisfenster`, `fensterplatz` (Fenster mit Teppich davor), `klavier`, `schreibmaschine`, `schrank`, `regal`, `wand`, `uhrkasten`, `muenztelefon`, `sessel`, `steintuer`, `tor`, `kessel`, `hutschachtel`, `nische`, `liegestuhl`, `untermregal`, `puppenbuehne`, `jacke` (Innenseite, die Innentasche in der Mitte), `kittel` (auf dem Tisch ausgebreitet, Ärmel links und rechts), `helm` (von unten hineingeschaut), `tischchen`, `spieltisch`, `loeffelschrank` (Tuch mit Holzrand und Mulden) |
| `grundfarbe` | andere Farbe für den Grund (bei Fenster, Schrank und Regal: das Holz) |
| `rahmen` | `schublade`, `koffer`, `kiste`, `grube`, `kamin`, `ofen`, `handschuhfach`, `eimer` (oval mit Henkeln, von oben), `dose` (ohne Henkel), `tasche` (Stofftasche mit Riemen und Schnalle, in der `grundfarbe`) |
| `licht` | `dunkel`: man sieht nur im Kegel der Lampe |
| `belag` | `staub`, `sand`, `asche`, `schnee`, `erde`, `gras` (Moos auf Stein): muss weggepinselt werden |
| `funde` | was man findet, siehe unten |
| `dinge` | was sonst da liegt: `was`, `x`, `y`, `gross`, `dreh`, `farbe`; `text` ist eine Bemerkung beim Antippen; `lose: true` lässt sich wegschieben; `ueber: <Kennung>` legt es auf einen Fund, `id` macht es zum Träger für `auf` |
| `streu`, `menge` | Kleinkram, der sich von selbst verteilt, nie auf einen Fund |
| `genug` | so viele Funde reichen (sonst alle nötigen) |

Ein Fund: `id`, `was`, `x`, `y`, `gross`, `dreh`, `farbe`, `name`, `text`,
`noetig` (sonst ja), `auf` (Kennung eines Dings, an dem der Fund sitzt: `x`, `y` zählen dann in dessen
Einheiten von der Mitte aus, etwa ein Tropfen auf einem Deckel) und `sicht`: `offen` (sonst), `lupe` (winzig), `lampe` (nur im
Streiflicht), `uv` (nur unter UV-Licht), `pinsel` (unter dem Belag). Die Werkzeuge
in der Leiste ergeben sich daraus.

Gibt es einen `belag`, liegt nur darunter, was `sicht` `pinsel` hat oder `unter: true` (im Skript `unter=ja`, für
Winziges an einem Ding, das selbst erst freigepinselt wird). Alles andere liegt oben auf dem Staub, denn der ist alt
und die Spur von heute Nacht.

Mit `lampe` wird ein Abdruck zur Vertiefung im Streiflicht. Was wirklich daliegt (Schlüssel, Zettel) oder eigene
Farbe hat (Eis, Fleck, Pulver, in den Fundstücken `eben: true`), sieht im Licht aus wie es selbst. Ziehen oder langes
Drücken an einem Fund gilt wie Antippen.

Im `regal`, im `schrank` und auf der Bank am Fenster stehen die Dinge von selbst
richtig: Jedes rutscht auf das nächste Brett unter seinem Punkt, auch nach dem
Wegschieben. Im `schrank` hängen `mantel` und `pelzmantel` an der Stange und gleiten
beim Schieben zur Seite; Flaches (Fleck, Pulver, Spur) liegt auf dem Brett. Was am
Fensterglas klebt (`sprung`, `eisriegel`), bleibt, wo es ist. Eine Szene ansehen:
`SZENEN='content/handgriffe/nachtexpress.json|Im Klavier' flutter test tool/bild/nahaufnahme_bogen_test.dart`
(`HOCH=1` für das Handy).

`was` ist eins von: `blatt`, `ahornblatt`, `laub`, `zweig`, `bluete`, `feder`, `kiesel`, `erdklumpen`, `samen`, `muschel`, `skarabaeus`, `tonscherbe`, `papyrus`, `pinsel`, `spachtel`, `tasse`, `tasse_leer`, `teller`, `loeffel`, `brieföffner`, `schere`, `garnrolle`, `kerze`, `wachs`, `glassplitter`, `scherbe`, `schraube`, `zahnrad`, `draht`, `gluehbirne`, `filmrolle`, `tonband`, `mikrofon`, `lampe`, `seil`, `tuch`, `kissen`, `schachtel`, `knopf`, `haar`, `faden`, `stofffetzen`, `schluessel`, `schluesselbund`, `muenze`, `ring`, `ohrring`, `perle`, `kette`, `uhr`, `armbanduhr`, `brille`, `handschuh`, `taschentuch`, `streichholz`, `streichholzschachtel`, `lippenstift`, `spiegel`, `kamm`, `flaeschchen`, `pille`, `nadel`, `krawattennadel`, `geldschein`, `zettel`, `halbblatt`, `brief`, `umschlag`, `telegramm`, `zeitung`, `papiere`, `foto`, `karte`, `fahrkarte`, `buch`, `notizbuch`, `fuellfeder`, `bleistift`, `tintenfass`, `stempel`, `siegel`, `schattenriss`, `schuhabdruck`, `absatzabdruck`, `pfotenabdruck`, `hufspur`, `fingerabdruck`, `handabdruck`, `fleck`, `tassenrand`, `kratzer`, `staubrand`, `schleifspur`, `reifenspur`, `durchdruck`, `pulver`, `maske`, `buendel`, `tonkassette`, `stimmgabel`, `spinnwebe`, `schatulle`, `brot`, `eis`, `kohle`, `brandrest`, `leuchter`, `torte`, `sicherung`, `sicherung_durch`, `heissluftpistole`, `kuvert`, `siegelring`, `schnupftuch`, `zimtstange`, `scheit`, `splitter`, `topfdeckel`, `halbe_pfanne`, `sonnenanhaenger`, `stecker`, `farbband`, `pelz`, `sack`, `muellsack`, `buegel`, `karton`, `filmdose`, `filmkamera`, `brautstrauss`, `stiftstummel`, `perueckennadel`, `klebeband`, `fliege`, `pailletten`, `theaterdolch`, `peruecke`, `holzkopf`, `anhaenger`, `kruemel`, `plan`, `eisflaeche`, `socken`, `drahtbaum`, `preisschild`, `einmachglas`, `gartenzwerg`, `wurzel`, `spaten`, `fingerhut`, `angelfliege`, `glocke`, `pflanzschild`, `tomate`, `blumentopf`, `rose`, `giesskanne`, `pokal`, `siegellack`, `siegelmasse`, `farbstrich`, `mondsiegel`, `teedose`, `kamelbild`, `ladenschild`, `stulle`, `schachfigur`, `stroh`, `glasstein`, `quaste`, `radiergummi`, `silberhammer`, `blechdose`, `kartenrolle`, `hutschleife`, `tonkrug`, `dattel`, `eisbecher`, `teeblaetter`, `seidenpapier`, `handy`, `eulenhandy`, `beschlag`, `schokolade`, `knieabdruck`, `cordabdruck`, `muenzschatulle`, `messingdaumen`, `schal`, `saege`, `notentuch`, `aushang`, `scherenstufe`, `zinnsoldat`, `stiefel`, `pendel`, `motte`, `inschrift`, `stollen`, `basilikum`, `bohne`, `donnerblech`, `eisriegel`, `erbsensieb`, `erdbeere`, `herzbube`, `kieskiste`, `kokosnuss`, `lineal`, `loewenzahn`, `mantel`, `moehre`, `pelzmantel`, `salat`, `schildkroete`, `silberkasten`, `sprung`, `staerkebeutel`, `staubstreifen`, `teetasse`, `tuerchen`, `waesche`, `wasserschuessel`, `windmaschine`, `zellophan`, `zwiebel`, `wollmaus`, `koffergriff`, `reissverschluss`, `schlossblech`, `steckdose`, `jukebox`, `weste`, `schuerze`, `panzerhandschuh`, `harke`, `lautsprecher`, `staubklinge`, `staubkreis`, `staubhammer`, `zahlenschloss`, `hammerdruck`, `rotpinsel`, `briefblock`, `handyfoto`, `mehrfachsteckdose`, `klebebandlampe`, `namensliste`, `puderdose`, `quittung`, `reisepass`, `rezeptheft`, `rosenkarte`, `scheckheft`, `skizzenbuch`, `sofortbild`, `textheft`, `zollstock`, `stollenabsatz`, `stollenluecke`, `stiefelspur`, `cowboyabsatz`, `posthornabsatz`, `pantoffelspur`, `wachslache`, `absatzdruck`, `sohlenkarte_kreuz`, `sohlenkarte_glatt`, `sohlenkarte_stollen`, `sohlenkarte_luecke`, `glattstelle`, `hakenbrett`, `strohhut`, `bueste`, `bronzenase`, `holzgesicht`, `schreibmaschine`, `flamingo`, `koffer`, `serviettenschwan`, `scheinwerfer`, `oeffner`, `akkordeon`, `schirmmuetze`, `krone`, `grubenlampe`, `grubenhelm`, `thermometer`, `batterie`, `trichter`, `kurbel`, `spieluhr`, `bratgabel`, `schraubenschluessel`, `rohrpostbuechse`, `papierlaterne`, `kuchenstueck`, `schwimmweste`, `decke`, `filzeule`, `igelbild`, `sternpapier`, `lochrand`, `schwimmfuss`, `graukasten`, `rahmen`, `gemaelde`, `fensterblick`, `kurvenblatt`, `eimer`, `eisenplatte`, `lasthaken`, `karabiner`, `gewicht`, `teppich`, `nagel`, `papierkranich`, `broetchentuete`, `kopierer`, `telefon`, `klinke`, `postkarte`, `papierschnipsel`, `schraubenzieher`, `strichbild`, `silberring`, `absperrrad`, `goldloeffel`, `ruehrloeffel`, `hasenikolaus`, `osterei`, `politurdose`, `streichprobe`, `bart`, `melone`, `silberpapier`, `visitenkarte`, `gurke`, `haselnuss`, `kakaobohnen`, `linealstueck`, `marzipanigel`, `wollwade`, `eselsmaske`, `dogenmaske`, `korkweste`, `holzente`, `sonnenmaske`, `maskeninnen`, `sonneninnen`, `weissmaske`, `kinnschrift`, `puppenvorhang`, `mantelhaken`, `goldspur`, `tintentupfer`, `gipskopf`, `rotbuch`, `tanzschuh`, `riesenschuh`, `puppenkoenigin`, `puppenkoenig`, `silberloewe`, `eisenriegel`, `schlick`, `wollbueschel`, `korkstueck`, `goldguertel`, `komoedie`, `krapfen`, `herzogbild`, `langrechnung`, `marzipanturm`, `nikolaus`, `ofenrohr`, `eisklappe`, `pappmedaille`, `praline`, `schachteldeckel`, `schokoplatte`, `schwein`, `spruchrollen`, `stahlecke`, `zuckerprinzessin`, `bauplan`, `bauplan_zu`, `golddeckel`, `lochscheibe`, `kartoffel`, `muenzrollen`, `luftschlangen`, `zacken`, `kreide`, `strohhalm`, `lochreihe`, `konfetti`, `pommes`, `pflaster`, `strichcode`, `drahtangel`, `plakette`, `ausbeutetaler`, `geleucht`, `umschrift`, `pappwolke`, `zuckerdose`, `kartoffelschuessel`, `muenzturm`, `muenzreihe`, `notenzettel`, `schuhumriss`, `menuett`, `naehheft`, `garnstift`, `buchstabenkeks`, `loewenkeks`, `baiser`, `inselkringel`, `kaesestange`, `orange`, `steinstufen`, `spiegeltuer`, `stundenkerze`, `loewensockel`, `umhangstange`, `sprachrohr`, `saftglaeser`, `livree`, `stundenstumpf`, `tatzenpuder`, `tauende`, `halbmonde`, `brusttasche`, `brettflecken`, `goldschuhe`, `standfuss`, `holznachbar`, `gipsnachbar`, `pfauenfeder`, `pfauenrad`, `hofbrunnen`, `samttruhe`, `speiseschrank`, `austernboot`, `umhang`, `stulpenhandschuh`, `ruderfigur`, `besenfigur`, `honigmilch`, `guckloch`, `einzelnote`, `kampferglas`, `loewenschliesse`, `rosinenteller`, `hufeisen`, `pferdesalbe`, `brunnenfaecher`, `duftvorhang`, `goldspiegel`, `stoffkorb`, `samtquaste`, `urkunde`, `schreibschubladen`, `titelknuell`, `pfauenweste`, `hundebild`., `adventskranz`, `angelruten`, `apfel`, `apothekertasche`, `autoschluessel`, `backkalender`, `brotscheiben`, `butterstueck`, `drahtbuegel`, `eierschneider`, `filztasche`, `fischtuete`, `fruehstuecksei`, `geburtstagskarte`, `hagebutte`, `hasenform`, `herzform`, `herzpraline`, `honigglas`, `kaffeetasse`, `karteikarte`, `katzengold`, `kochloeffel`, `kristall`, `kuchengitter`, `laechelknopf`, `ledermappe`, `leerehand`, `lupe`, `massband`, `metronom`, `oelflasche`, `oeltuch`, `olive`, `pantoffelkarte`, `perlenbeutel`, `preisetikett`, `rennzeitung`, `rettungsring`, `riesenbecher`, `rotfolie`, `rucksack`, `salzstreuer`, `samtbeutel`, `schirmgestell`, `silbertablett`, `veilchenbecher`, `vorhanghand`, `wildlederschuh`, `zitrone`, `zitronenbatterie`

## `abdruck`: Fingerabdruck sichern und zuordnen

Ziehen stäubt ein, Antippen zieht einen klaren Abdruck ab. Danach liegt er neben
den Karten der Kartei, beide Lupen zeigen dieselbe Stelle, und man legt sich fest.
Jede Person hat ihr eigenes Rillenmuster, es folgt aus ihrer Kennung und ist im
ganzen Spiel gleich. Dieselbe Kennung in zwei Szenen ist also derselbe Finger.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `frage`, `ende` | wie oben; `frage` steht beim Vergleich |
| `ding` | `trinkglas`, `flasche` (Arznei), `tuerklinke`, `telefon`, `fenster`, `kassette`; auch jeder Gegenstand aus der Liste oben geht |
| `farbe`, `grund`, `grundfarbe` | Farbe des Gegenstands, Untergrund |
| `pulver` | `schwarz` oder `weiss`, sonst passend zum Gegenstand |
| `abdruecke` | `id`, `x`, `y` in Hundertsteln des Gegenstands, `dreh`, `gross`, `person` (Kennung), `name` (steht auf der Folie, etwa „Daumen, linke Seite“), `text` (nach dem Treffer), `anteil` 0.4 bis 1 (wie viel zu sehen ist, sonst 0.75), `verwischt: true` (unbrauchbar), `noetig` |
| `kartei` | `id`, `name`, `text` (etwa der Beruf). 3 bis 6 Karten sind gut |

Steht `person` nicht in der Kartei, ist „Keine passt“ richtig. `gefunden` meldet die
`id` jedes zugeordneten Abdrucks. Falsche Karten kosten Güte, sonst nichts.

## `brief`: Zerrissenes zusammenlegen

Schnipsel ziehen, Antippen dreht, Passendes rastet ein. Liegt das Blatt ganz,
kann man darin noch Stellen suchen lassen.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende` | wie oben; `ende` erscheint nach „Weiter“ |
| `id` | Kennung, die das zusammengelegte Blatt meldet |
| `text` | der ganze Text, `\n` für neue Zeilen; `kopf` und `gruss` stehen rechts |
| `schrift` | `hand` (sonst), `maschine`, `telegramm`, `druck` |
| `format` | `hoch` (sonst), `quer`, `quadrat`, `streifen` |
| `teile` | 2 bis 24, sonst 9. Auf dem Handy sind 6 bis 12 angenehm |
| `rand` | `gerissen` (sonst) oder `geschnitten` |
| `drehen` | `false`: alle Stücke liegen schon richtig herum |
| `fremd` | 0 bis 6 Schnipsel aus einem anderen Schriftstück |
| `haelfte` | `links`, `rechts`, `oben`, `unten`: nur diese Hälfte ist da, sauber abgeschnitten |
| `papier`, `tinte`, `fremdpapier` | Farben |
| `zier` | Dinge auf dem Blatt: `was`, `x`, `y` in Hundertsteln des Blatts, `gross`, `dreh`, `farbe` |
| `stellen` | verräterische Stellen: `id`, `worte` (genau so im `text`), `name`, `text`, `noetig` |
| `frage` | Auftrag beim Lesen, sonst „Welche Stelle verrät etwas? Tippe sie an.“ |

`worte` muss auch in der Übersetzung wörtlich im übersetzten `text` stehen. Eine
Stelle, die nicht im Text oder auf der fehlenden Hälfte steht, fällt weg.

## `tathergang`: nachstellen, wer wann wo war

Der echte Raum der Akte ist die Bühne. Für jede Uhrzeit zieht man die Figuren an
ihre Plätze (oder tippt erst die Figur, dann den Platz an). „Abspielen“ lässt sie
gehen und hält an, sobald etwas nicht stimmen kann. Eine neue Uhrzeit beginnt
dort, wo die letzte aufhörte. Den Bildausschnitt wählt das Spiel nach den Plätzen:
Passen sie nicht groß genug ins Bild, bleibt die Kamera nah dran und wandert mit dem
Zeiger, dem Finger oder den Pfeiltasten. Was dann außerhalb liegt, steht mit Namen und
Pfeil am Rand. Beim Abspielen geht die Kamera mit denen mit, die sich gerade regen.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben; `gefunden` meldet die `id` |
| `figuren` | Kennungen aus dem Kanon, 2 bis 6 |
| `plaetze` | `id`, `name` (kurz, ein bis zwei Wörter) und `ort` (Kennung eines Orts der Akte) oder `x`, `y` in Kacheln. 3 bis 7, möglichst in ein oder zwei benachbarten Räumen, mindestens drei Kacheln auseinander |
| `tuer` | Ort, durch den Figuren kommen und gehen, wenn sie nicht im Bild sind |
| `licht` | `tag`: Es geschah bei Tageslicht, ohne Regen. Sonst ist Abend |
| `aussagen` | Sätze der Zeugen, jederzeit nachzulesen. Aus ihnen muss die Lösung folgen |
| `momente` | 2 bis 5 Augenblicke, siehe unten |

Ein Augenblick: `zeit` (etwa `20:40`), `text` (ein kurzer Satz), `loesung` je Figur:
ein Platz, eine Liste erlaubter Plätze oder `-` für „nicht hier“. Wer dort fehlt,
darf überall stehen. `einwaende` je Figur: der Satz, der beim Widerspruch erscheint
(sonst „20:40: Tilly war woanders.“), er soll begründen und nicht die Lösung
nennen. `haltung` je Figur: `liegt` oder `geduckt`.

## `fernrohr`: schwenken, scharf stellen, finden

Man schiebt ein Fernrohr über das Freibad mit dem Sprungturm und stellt scharf
(Regler, Mausrad, Plus und Minus). Was in der Mitte steht und scharf ist, ist nach
einem Augenblick gefunden und bekommt eine Karte. Der Tipp nennt die Richtung.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `hilfen` | wie oben |
| `ziele` | `id`, `ort`, `name`, `text`. `ort` ist ein Platz aus `lib/handgriffe/bild/zehner.dart`: `zehner`, `mast`, `dach`, `wetterhahn`, `pappel`. Auf jedem sitzt dann ein Turmfalke |

Im Drehbuch: `+ziel vier ort=zehner gibt=f_x`, `# Name`, Text.

## `stille`: nichts tun

Oben auf dem Zehner überlegt ein junger Falke. Mit jeder ruhigen Weile geht er einen
Schritt nach vorn, nach der letzten springt er. Wer irgendetwas drückt, auch den
Knopf, der dazu einlädt, erschreckt ihn: ein Schritt zurück, und die Weile beginnt neu.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag` | wie oben |
| `momente` | 3 bis 7 Versuchungen: `text` sagt, was geschieht, `knopf`, was man jetzt gern täte |
| `weile` | Sekunden je Moment, sonst 5.5 |
| `schreck` | Satz, wenn er zurückgeht |
| `bild` | `bank`: statt des Falken ein Mann auf einer Bank unter dem Ahorn, nachts vor einem erleuchteten Fenster, hinter dem versteigert wird. Er rückt mit jeder Weile näher, am Ende dreht er sich um und redet. Beim dritten Moment kommt ein Igel aus dem Laub, beim fünften steht eine Papprolle zwischen den beiden; die Texte sollten dazu passen |
| `bild` | `sessel`: Statt des Falken sitzt Hedda am Fenster (`lib/handgriffe/bild/sessel.dart`). Sie dreht sich mit jeder ruhigen Weile weiter herein und hält einem am Ende einen Streifen hin. `reling`: Arne steht an Deck der „Esperanza“ und liest (`lib/handgriffe/bild/reling.dart`), am Ende antwortet er mit der Lampe |
| `bild` | `pudding`: Statt des Falken wackelt ein Pudding in einer Schüssel aus Kristall (`lib/handgriffe/bild/pudding.dart`), dahinter steht der Schatten der Köchin. Je länger man ihn in Ruhe lässt, desto stiller wird er, und zuletzt rollt die Kirsche von selbst auf den Löffel. `trennwand`: Ein aufgeschnittenes Haus, links und rechts von einer Tür steht je eine Person (`lib/handgriffe/bild/trennwand.dart`). Solange man still ist, gehen beide Schritt für Schritt auf die Tür zu, zuletzt geht sie auf. Bei jedem Mucks weichen sie zurück. Dazu `"leute": ["eugenie", "philippa"]`, die linke zuerst. Probebild: `SZENE=<kapitel>.json\|<rätsel> AKTE=<akte> flutter test --no-pub tool/bild/stille_bogen_test.dart` |
| `bild` | `kessel`: Statt des Falken glüht ein Kessel, der gerade erst brennt (`lib/handgriffe/bild/kesselstille.dart`). Bis zu acht `leute` stehen darum herum und möchten helfen. Die Schaufel steckt in der Kohle. Lässt man sie dort, klopft es am Ende in allen Rohren. Der Achte der Reihe jubelt nicht, er hört zu |
| `bild` | `sonne`: Man sitzt selbst als Statue im Ballsaal und sieht durch die Augenlöcher der eigenen Maske (`lib/handgriffe/bild/sonnentanz.dart`). Eine goldene Sonne kommt durch die Spiegeltür, dreht sich linksherum durch den Saal, kommt näher, verbeugt sich, winkt und geht wieder. Gemacht für sechs Momente |

Im Drehbuch: `+moment wespe klang=szene_wespe` (der Klang ist freiwillig), `# Wegwedeln`, darunter, was geschieht.

## `blinken`: einem Schiff etwas zublinken

Achtundzwanzig Kinder stehen nachts am Kai, jedes mit einer Lampe. Solange man irgendwo
hält (Finger, Maus, Leertaste, A), sind alle an: kurz für einen Punkt, ab knapp einer
halben Sekunde ein Strich. Ein falsches Licht beginnt den Buchstaben neu. Dann blinkt das
Schiff, die Zeichen schreiben sich von selbst auf, und man sucht den Buchstaben unter zwölf
ähnlichen. Wer Bewegung abgeschaltet hat, einen Vorleser nutzt oder sich dreimal vertut,
bekommt zwei Knöpfe für kurz und lang.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `hilfen` | wie oben |
| `schritte` | je Schritt `sende` oder `lies`: ein Wort aus Großbuchstaben, höchstens sechs; `text`: was danach geschieht |

Im Drehbuch: `+sende` oder `+lies`, `# POST`, Text.

## `knoten`: zwei Taue verbinden

Ein Schotstek. Erst zieht man das dünne Ende die Punkte entlang, dann tippt man jede der
sieben Kreuzungen an, bis sie richtig liegt (drüber oder drunter), dann zieht man fest, und
zwar immer, wenn die Welle das lange Tau durchhängen lässt. Das Spiegelbild des Knotens
hält auch. Der Merkspruch steht darunter und reicht als Anleitung.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `hilfen` | wie oben |
| `spruch` | drei Zeilen: von unten durch die Bucht, hinten um beide Teile, unter sich selbst |
| `fehler` | `id` (`teich`, `baeume`, `selbst`) und `text`: was man hört, wenn dieser Teil nicht stimmt |
| `zuege` | wie oft man festzieht, sonst 3 |

Im Drehbuch: `+spruch` mit drei Zeilen `- `, dazu `+fehler teich`, `+fehler baeume`, `+fehler selbst`.

## `rohrpost`: Weichen stellen, bevor es losgeht

Vom Hebel führt ein Messingrohr zur ersten Weiche, jede Weiche lässt nach links oder
rechts durch. Vor der ersten Büchse stellt man alle, danach keine mehr: Jede Büchse
stößt die Weichen, durch die sie fährt, hinter sich um. Kommt eine falsch an, kommt
alles zurück, und die Weichen stehen wieder, wie man sie gestellt hat.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `hilfen` | wie oben |
| `weichen` | `id`, `x`, `y` (0 bis 100, `y` nach unten), `links` und `rechts` (Weiche oder Station), `steht` (`links` oder `rechts`), `klemmt`; `links_ueber`/`rechts_ueber` sind Ecken `[[x, y], …]`, an denen das Rohr abbiegt |
| `stationen` | `id`, `x`, `y`, `name`; `still`: ohne Schild, bis dort etwas landet |
| `buechsen` | der Reihe nach `nach`, `name`, `text`; `offen`: Das Ziel steht als „?“ da |

Rohre sollten sich nicht kreuzen, und es darf nur eine Stellung geben, bei der alles
ankommt. Das prüfen `bauen.py` und `test/handgriffe/rohrpost_test.dart`.

## `daneben`: an etwas vorbeisehen

Die sieben b vom Lehrerpult aus. Wo man hinsieht, liegt ein grauer Fleck, ringsum ist ein
schmaler Ring scharf, alles andere nur Farbe. Wer ein Kind erkennen will, sieht knapp
daneben und tippt es dann an (Maus: zeigen und klicken, Tasten: Pfeile und Eingabe).

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `hilfen` | wie oben |
| `kinder` | `id`, `name`, `text`, `antwort`, der Reihe nach. `id` ist ein Platz aus `lib/handgriffe/bild/klasse.dart`: `nuri`, `carla`, `bo`, `jette`, `milo`, `fritzi`, `kasimir`, `mailin`, `oskar`. `text` nennt Farbe und Zeichen, die Farbe allein tragen mehrere |

Im Drehbuch: `+kind carla gibt=f_x`, `# Carla`, woran man sie erkennt, was sie sagt.

## `dietrich`: ein Schloss knacken

Man sieht ins aufgeschnittene Schloss. Immer nur ein Stift klemmt; den hebt man
langsam, bis es klickt, und lässt los. Lockere Stifte federn zurück. Zu weit
gedrückt, fällt der zuletzt gesetzte wieder.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben; aus der `id` folgt, welcher Stift wann klemmt |
| `stifte` | 3 bis 7, sonst 4 |
| `schwer` | `leicht`, `mittel` (sonst) oder `schwer`: wie genau man treffen muss |
| `schloss` | `messing` (sonst), `eisen`, `silber`; oder eine eigene `farbe` |
| `grund`, `grundfarbe` | die Tür, sonst `dielen` |

## `tresor`: ein Drehrad öffnen

Nach Gehör: langsam drehen, abwechselnd rechts und links herum, bis der
Papierstreifen laut ausschlägt, dann „Hier“. Zwei dumpfe Stellen täuschen. Oder
mit `gehoer: false`: Man kennt die Folge aus dem Fall und stellt sie ein, geprüft
wird erst nach der letzten Zahl.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `folge` | die Zahlen (0 bis 99) oder Buchstaben, 2 bis 5 |
| `buchstaben` | `true`: A bis Z auf dem Rad, etwa für ein Lösungswort. In der Übersetzung bleibt die Folge gleich, das Wort muss dort also auch aufgehen |
| `marken` | Zahl der Striche, sonst 100 |
| `gehoer` | `false`: kein Lauschen, die Folge steckt im Fall |
| `notizen` | Sätze zum Nachlesen, etwa Hinweise auf die Folge |
| `inhalt` | was drin liegt: `was`, `x`, `y`, `gross`, `dreh`, `farbe` wie bei `nahaufnahme` |
| `farbe`, `innenfarbe` | Tür und Samt im Innern |

# Denkaufgaben mit den Händen

Fünf Arten, die es auch als Rätsel in den langen Kapiteln gibt. `raetselSzene(art, daten)`
aus `raetsel_szene.dart` macht aus einem Kapitelrätsel (`reihe`, `zuordnen`, `gitter`,
`auswahl`, `schloss`, `scheibe`) die passende Szene, an den Kapiteln ändert sich nichts.
Gemischt wird nach der `id`, also immer gleich und nie in die Lösung.

Alle kennen `titel`, `auftrag` (darf fehlen), `text` (Liste, die Aufgabe auf dem
Blatt) und `hilfen` (Liste, der Tipp zeigt sie der Reihe nach). Sind die Hilfen
aufgebraucht, legt der Tipp selbst Hand an. `reihe`, `faeden`, `stempel` und `zahlenschloss`
kennen dazu `hinweise`: Sätze unter der Aufgabe, die man durchstreichen kann. Falsch geprüft und jeder Tipp zählen als
Patzer: ohne Patzer Güte 3, bis zwei Güte 2, sonst 1. `HandgriffSzene` nimmt hier
einen Zwischenstand (`stand`) und meldet jeden neuen an `onStand`; er lässt sich
als JSON speichern. Kommt später ein anderer `stand`, weil jemand mitspielt, stellt
sich die offene Aufgabe darauf ein, sobald hier niemand zieht. Ansehen: `flutter test tool/bild/wand_bogen_test.dart`, mit
`DATEI=<kapitel.json>` alle Rätsel eines Kapitels.

| `handgriff` | Was man tut | Felder |
| --- | --- | --- |
| `reihe` | Zettel an der Wand in die richtige Reihenfolge ziehen, ein roter Faden läuft durch alle | `teile`, schon richtig geordnet. 3 bis 8, bis etwa 85 Zeichen |
| `faeden` | Wollfäden von Karte zu Karte spannen, umhängen, abziehen | `links`, `rechts` (gleiche Stelle gehört zusammen, gleiche Texte rechts sind austauschbar), 3 bis 8 |
| `stempel` | den Stempel auf die richtigen Antworten drücken | `optionen`, 3 bis 6. `loesung`: ihre Stellen, von 0 gezählt |
| `zahlenschloss` | Rädchen drehen, dann den Bügel drücken | `loesung`, 2 bis 6 Zeichen. `zeichen`: was auf jedem Rädchen steht, sonst die Ziffern. `grund`, `grundfarbe`: die Kiste, sonst `dielen` |
| `scheibe` | zwei Pappscheiben drehen, bis der Satz lesbar wird | `klartext` in Großbuchstaben ohne Umlaute, bis etwa 50 Zeichen. `schluessel`: um wie viele Buchstaben, 1 bis 25. `grund`, `grundfarbe` |

## `befragen`: „Selbst fragen“ im Krimiabend

Ein kurzes Gespräch unter vier Augen, zwei oder drei Schritte lang. Die Person steht
groß im Bild und lebt, ihr Gesicht gehört zum Rätsel. Die Szene steht wie die Suchen in
`content/handgriffe/<akte>.json`, der Schlüssel ist die Wahl, bei der man zu der Person geht.

| Feld | Bedeutung |
| --- | --- |
| `person` | Kennung aus dem Kanon, dieselbe wie im Ziel der Wahl |
| `titel`, `auftrag` | wie oben; `auftrag` steht am Würfel, wo es einen gibt |
| `schritte` | 2 oder 3, siehe unten |
| `fund`, `fundfarbe` | was sie herzeigt oder wovon sie erzählt (ein Wort aus der Liste oben): steht nachher groß neben ihr auf dem Ergebnisblatt. Nichts zeigen, was der Fundtext nicht nennt |
| `satz` | womit sie am Ende zu erzählen anfängt. Die Aussage selbst steht erst auf der Karte danach |
| `schlussmiene` | ihr Gesicht bei diesem Satz, sonst `freundlich` |

| `art` | Was man tut | Felder |
| --- | --- | --- |
| `ton` | den richtigen Ton treffen | `text`, `miene`, drei `antworten`: `text`, `gut` (2 trifft, 1 geht so, 0 verstimmt), `antwort` (was sie dann sagt), `miene` |
| `gesicht` | zuhören und merken, bei welchem Satz das Gesicht nicht passt | drei oder vier `saetze`: `text`, `miene`; genau einer mit `verrat`, der Miene, die kurz durchrutscht. `antwort`: was sie sagt, wenn man sie ertappt |
| `schweigen` | den Knopf halten und nichts sagen, während sie es einem schwer macht | `text`, `miene`, `sekunden` (4 bis 9), `zeilen` (was sie dazwischenwirft), `antwort` (wenn man doch redet), `satz` (wenn man durchhält) |

Mienen: `ruhig`, `freundlich`, `traurig`, `misstrauisch`, `erschrocken`, `aergerlich`.

In den langen Kapiteln ist es ein Rätsel wie jedes andere: `@raetsel … art=handgriff`,
`$ handgriff: "befragen"`, `$ person: "<Kennung>"`, dann ein bis drei Schritte und `+ende`
(womit sie zu erzählen anfängt).

```
+ton miene=misstrauisch
Was sie sagt.
++antwort gut=2 miene=freundlich
# Was du sagst
Was sie darauf sagt.
+gesicht
++satz miene=ruhig
Ein Satz.
++satz miene=ruhig verrat=erschrocken
Der Satz, bei dem das Gesicht nicht passt.
! Was sie sagt, wenn du es merkst.
+schweigen miene=traurig sekunden=7
Womit sie stockt.
- Was dazwischenkommt, damit du redest.
! Wenn du doch etwas sagst.
> Wenn du es aushältst.
```
Ein Gespräch verrät nie mehr als die Karte danach und nie etwas, das vom Täter abhängt:
Es klingt in jedem Pfad gleich.

Im Abend kommt das Gespräch, sobald die Figur bei der Person steht, vor deren Aussage.
Wer jeden Ton trifft, spart 3 Nachtminuten (`ZugParameter.gespraechGewinn`). Wer stolpert
oder überspringt, verliert nichts, und die Aussage ist immer dieselbe. Steht die Person in einer
Entscheidung mit Suchen zur Wahl, wird dort gewürfelt; dann ersetzt das Gespräch den Wurf wie bei
„Selbst nachsehen“. Online-Abende laufen ohne.

`test/party_widgets/selbst_suchen_test.dart` prüft, dass jede Person ein Gespräch hat. Ansehen:
`AKTE=<akte> flutter test tool/bild/befragen_bogen_test.dart` (`NUR`, `GERAET=hoch|quer|pc`), auf der
Karte `AKTE=<akte> WAHL=<wahl> flutter test tool/bild/karte_bogen_test.dart`.

# Szenen zum Hören

Alle drei gehen auch ohne Ton: Was man hört, ist zugleich zu sehen. Die Stimmen
kommen aus dem Band des Kapitels (`kapitel`, etwa `sendeschluss_03`), `wer` ist
die Kennung der Person dort. Ohne Aufnahme laufen die Sätze im Lesetempo mit.
Beispiele: `test/handgriffe/hoer_szenen.dart`, Bilder: `tool/bild/hoer_bogen_test.dart`.

## `tonband`: den Schnitt finden und das fehlende Stück einsetzen

Im Hintergrund der Aufnahme tickt eine Uhr. Wo jemand Band herausgeschnitten
hat, stolpert sie. Ist die Stelle gefunden, liegen Schnipsel aus dem Papierkorb
bereit. Nur im richtigen tickt die Uhr sauber weiter.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen` | wie oben |
| `kapitel` | Band mit den Stimmen |
| `saetze` | der Reihe nach: `wer`, `name`, `text`; `schnitt: true`, wenn dahinter etwas fehlt; `knackt: true` für ein harmloses Knacken, das täuscht; `pause` in Sekunden danach |
| `schnipsel` | `wer`, `name`, `text`; `nach` ist die Nummer des Satzes, hinter den er gehört (ab 0). Ohne `nach` ist er falsch, `warum` sagt dann den Grund. Ohne Schnipsel genügt es, die Schnitte zu finden |
| `farbe`, `grund`, `grundfarbe` | Gerät und Tisch |

## `klavier`: eine Melodie nachspielen

Es spielt vor, man spielt nach, und jede Runde wird es ein Stück länger. Eine
stumme Taste kann etwas verbergen.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen` | wie oben |
| `melodie` | Töne von A3 bis C7 als `D5`, `C#6`, `Bb5`; mit `:2` doppelt so lang |
| `tempo` | Schläge je Minute, sonst 96 |
| `teile` | Töne je Runde, etwa `[3, 5, 8]`; sonst von selbst |
| `schwer` | `leicht` (sonst): alle Tasten leuchten beim Vorspielen; `mittel`: nur die erste neue; `schwer`: keine |
| `stumm` | Tasten ohne Ton |
| `versteck` | was unter der stummen Taste liegt: `id`, `was`, `name`, `text`, `farbe` |
| `instrument` | `klavier` (sonst) oder `spieluhr` |

## `stimmprobe`: eine verstellte Stimme erkennen

Ein mitgeschnittener Anruf, die Stimme zu tief oder zu hoch, dazu Rauschen und
Brummen. Drei Regler holen sie zurück. Danach vergleicht man sie mit denen, die
in Frage kommen: Bei derselben Person laufen die Linien über die Naht weiter.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `frage`, `ende`, `id`, `notizen` | wie oben; `frage` steht beim Vergleichen, sonst „Wer ist das am Telefon?“ |
| `kapitel` | Band mit den Stimmen |
| `anruf` | `wer` (die echte Person, sie spricht), `name` (was auf dem Zettel steht, etwa „Unbekannt“), `text` |
| `tempo` | so schnell lief das Band: 0.6 bis 0.8 zu tief, 1.25 bis 1.5 zu hoch, sonst 0.72 |
| `stoerung` | welche Regler es außer dem Tempo gibt: `["rauschen", "brummen"]`, sonst beide |
| `personen` | 2 bis 5: `id` (Person des Kapitels), `name`, `text` (ein Satz von ihr), `warum` (warum sie es nicht ist) |
| `keine` | `true`: „Keine davon“ steht zur Wahl. Kommt von selbst, wenn die Stimme nicht in der Reihe ist |
| `loesung` | sonst `anruf.wer`; `-` heißt, keine davon stimmt |

## `tischordnung`: wer sitzt neben wem

Eine Tafel von oben, die Gäste stehen darunter. Man zieht jeden auf einen Stuhl oder tippt
erst den Gast an, dann den Stuhl. Auf dem Blatt daneben bekommt jeder erfüllte Wunsch
sofort einen Haken. Stimmt alles, gehen die Kerzen an.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `grund` | wie oben |
| `oben`, `unten`, `links`, `rechts` | Stühle je Seite, links und rechts höchstens einer. Gezählt wird im Uhrzeigersinn, oben links ist 0 |
| `gaeste` | `id`, dazu `name`, wenn es keine Person des Kapitels ist (`du` ist die Detektivin oder der Detektiv) |
| `marken` | Schilder am Tisch: `id`, `name`, `bei` (Stühle, zu denen sie gehören) |
| `regeln` | `text` und `art` mit `wer`: `neben`, `nicht` (nicht nebeneinander), `gegenueber`, `zwischen` (der erste zwischen den beiden anderen), `bei` und `nichtbei` (Gast, Marke) |
| `loesung` | Stuhl je Gast. Im Drehbuch rechnet `bauen.py` sie aus und meldet, wenn es mehr als eine gibt |

Im Drehbuch: `+gast petersen`, `+gast teller` mit `# Der freie Teller`, `+marke tuer bei=5,6`
mit `# Tür`, `+regel neben=petersen,marlies` und darunter der Wunsch in einem Satz.

Mit `$ bild: "beet"` ist es ein Beet statt einer Tafel. Die Gäste sind dann Pflanzen und heißen
wie ihr Bild (`tomate`, `basilikum`, `zwiebel`, `bohne`, `moehre`, `salat`, `erdbeere`,
`loewenzahn`), der Name steht darunter mit `# `.

## `wenden`: Karten in die Hand nehmen und umdrehen

Karten liegen auf dem Tisch, zu lesen ist nur die Vorderseite. Antippen nimmt eine in die
Hand, Ziehen dreht sie. Dass es eine Rückseite gibt, sagt das Spiel nicht: Wer zögert, sieht
nach einer Weile die Kante zucken. Fertig ist man, wenn jede Rückseite gelesen ist.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `grund` | wie oben |
| `karten` | `vorn` und `hinten` (Zeilen mit Umbruch), `name` (wem sie gehört), `dazu` (Bemerkung, solange man die Vorderseite sieht), `farbe` |
| `karten.hand` | so viele letzte Zeilen der Rückseite sind mit der Hand geschrieben, `-1`: die ganze Karte, dann auch liniert |
| `karten.tinte`, `karten.gesicht` | Farbe der Handschrift; unten auf der Rückseite lacht ein gemaltes Gesicht |

Im Drehbuch: `+karte farbe=b9d6ea hand=1` mit `# Name`, den Zeilen der Vorderseite,
`! ` für jede Zeile der Rückseite und `> ` für die Bemerkung.

## `leitung`: im Nebel am warmen Rohr entlang

Eine Wand voller Rohre, und davor so viel Nebel, dass man nur die eigene Hand sieht. Man zieht sie am Rohr weiter oder tippt
dorthin, wo sie hin soll; sie bleibt immer auf dem Rohr. Vom großen Rad geht eine warme Leitung bis zum Hahn im Gießsaal.
Unterwegs zweigt ab, was zu heiß ist (dann zuckt die Hand zurück), was kalt ist, und eins, das genauso warm ist, aber voll
Staub. An fünf Biegungen findet man Abdrücke aus Ruß. Am Schluss geht der Nebel weg, und man sieht den ganzen Weg. Regeln und
Rohrnetz: `leitung_spiel.dart`, Bild: `bild/leitung.dart`, Probebild: `tool/bild/leitung_bogen_test.dart`.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben. Sind die Hilfen aus, führt der Tipp bis zur nächsten Biegung |
| `anfang`, `heiss`, `da` | am Anfang, beim heißen Rohr, am Ziel |
| `abdruecke` | vier Sätze, der Reihe nach zu den Abdrücken unterwegs |
| `rohre` | je falschem Rohr `id` (`wasser`, `kuehlraum`, `kontor`, `probiersaal`) und `text`: woran man es merkt |


## `locken`: ein Tier mit etwas Leckerem ans Ziel bringen

Eine Schildkröte im Gras, von oben. Man legt Löwenzahn aus, sie geht zum nächsten Blatt, das
sie sieht. Sie sieht nur geradeaus, bis etwas im Weg steht. Eine Erdbeere geht vor, dann trägt
man sie zurück. Ein Blatt außer Sicht nimmt man mit einem Antippen wieder auf.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `name` | wie das Tier heißt |
| `tier` | `schwein`: Trüffel im Kesselhaus statt der Schildkröte im Gras (`bild/ferkel.dart`). Man legt schiefe Pralinen, `s` sind Kohlen, `n` ist Glut, `b` sind Bretter, `e` ist eine Schüssel Kartoffeln, `Z` ein Kissen. `pfau`: ein Pfau im nächtlichen Hof (`bild/pfauenhof.dart`), er folgt Krapfenstücken, `s` sind Kübel mit Orangenbäumchen, `n` Dornen, `b` Bänke, `w` Wasser, `e` ist eine Taube, vor der er ein Rad schlägt, `Z` ein Spiegel |
| `blaetter` | so viele Blätter hat man, mindestens zwei mehr als der kürzeste Weg |
| `feld` | Zeilen, höchstens 9 breit und 12 hoch: `A` Start, `Z` Ziel, `.` Gras, `n` Brennnesseln, `s` Stein, `b` Beet, `w` Wasser, `e` Erdbeeren |

`test/handgriffe/locken_test.dart` rechnet nach, ob jedes Feld aufgeht. Schwer wird es, wenn der
kurze Weg an Erdbeeren vorbeiführt.

## `lampen`: einen Stollen hell machen

Ein Stollen von oben, alles dunkel. Man tippt auf den Gang und hängt Grubenlampen auf. Jede
scheint geradeaus in vier Richtungen bis zum Fels. Kein Winkel darf dunkel bleiben, und keine
Lampe darf eine andere anscheinen. Kreidestriche am Fels sagen, wie viele direkt daneben hängen,
ein Kreis heißt keine. Noch einmal tippen macht ein Kreuz: hier hängt keine. Ist alles hell,
gehen kleine Stiefel vom Eingang zum Ausgang.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `feld` | Zeilen, höchstens 9 breit und 12 hoch: `.` Gang, `#` Fels, `0` bis `4` Fels mit Strichen, `A` Eingang, `Z` Ausgang (dort hängt nichts) |

`test/handgriffe/lampen_test.dart` prüft, dass jeder Stollen genau eine Lösung hat. Sechs mal sieben
Felder dauern zwei bis drei Minuten, acht mal zehn etwa sechs.

## `klopfen`: durch den Fels reden

Von drüben klopft es. Jeder Buchstabe sind zwei Gruppen: erst die Reihe auf der Schiefertafel, dann
die Spalte. Man liest das Wort, wählt eine Antwort und klopft sie selbst: tippen, kurz warten, wieder
tippen. Alles Hörbare steht auch als Strich da. Wer Bewegung abgeschaltet hat, schließt eine Gruppe
mit dem Knopf statt mit einer Pause.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `schritte` | der Reihe nach: `{hoer, text}` klopft von drüben (der Text kommt, wenn man es gelesen hat), `{worte: [{wort, text, gut}]}` klopft man selbst. Bei einem Wort gibt es keine Wahl |

Im Drehbuch: `+klopft` mit `# WER` und dem Gedanken dazu, `+klopfe` und darunter `++wort gut=ja` mit
`# ICH` und dem, was dann geschieht. Die Wörter haben nur Großbuchstaben, höchstens neun, ohne Umlaute
und ohne J, auch im Englischen.

## `sterne`: Bilder am Himmel wiederfinden

Man liegt auf dem Rücken und sieht nach oben. Auf dem Blatt steht ein Sternbild, wie es im Buch
steht, am Himmel ist es gedreht und steckt zwischen anderen Sternen. Man zieht von Stern zu Stern.
Richtige Linien bleiben, falsche verblassen. Danach kann man vom Großen Wagen aus den Polarstern
finden (fünfmal verlängern) und daraus eine Richtung lesen: ringsum steht das Schiff mit Bug und
Heck, und weil man auf dem Rücken liegt, ist Backbord rechts.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `nord` | wo Norden vom Bug aus liegt, in Grad im Uhrzeigersinn, in Schritten von 45 |
| `schritte` | der Reihe nach `{bild, name, text}`, `{pol: true, name, text}` oder `{richtung, name, text, warum}` |

Bilder: `wagen`, `kassiopeia`, `schwan`, `leier`, `kepheus`, `kleiner_wagen`. Richtungen: `nord`, `ost`,
`sued`, `west`. Die Orte der Sterne sind echt, der Himmel ist der einer Nacht Mitte August.

## `magnet`: im Wasser angeln

Ein Magnet hängt an der Leine und folgt dem Finger. Seine Lampe zeigt nur, was nah ist, der Rest
blinkt höchstens. Was er fasst, bleibt hängen, solange man langsam zieht: Je schwerer, desto
langsamer, und die Leine wird rot, bevor etwas abfällt.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `funde` | `id`, `was` (wie bei der Nahaufnahme), `x` und `tief` in Prozent (96 ist der Grund, weniger hängt im Wasser), `schwer` 1 bis 3, `gross`, `farbe`, `text` und `muss` für alles, was nach oben gehört |

## `blicke`: wohin alle schauen

Ein Gemälde hängt an der Wand: neun Leute an einer Hochzeitstafel, und fast alle lachen. Die Lupe
zeigt ein Auge aus der Nähe. Man dreht einen roten Faden, bis er durch die Pupille geht, dann bleibt
er und läuft durch das ganze Bild. Hängen alle Fäden, tippt man dorthin, wo sie sich treffen: neben
dem Rahmen, wo nichts hängt. Die Lupe vergrößert dabei die Stelle, auf die man zeigt.

Mit `rand: true` ist es die zweite Hälfte der Geschichte: Das Bild hängt ohne Rahmen da, der
abgeschnittene Streifen liegt aufgerollt davor. Man zieht ihn auf und schiebt ihn an den Rand.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `tafel`, `tafel_rest` | der Titel auf der Messingplatte, bis zum Schnitt und danach |
| `blicke` | wem man folgt: `id` (`vater`, `edda`, `vetter`, `oma`, `renate`, `gisbert`, `schorsch`, `kind`, `tante`), `name` und `text` (was man dazu denkt) |
| `rand`, `ausgerollt` | die zweite Aufgabe, und der Gedanke, wenn der Streifen offen liegt |

Im Drehbuch: `+blick edda` mit `# Edda` und dem Gedanken darunter, `+tafel` mit den beiden Hälften
des Titels, `$ rand: true` und `+ausgerollt`. Gemalt ist das Bild in `lib/handgriffe/bild/hochzeitsbild.dart`.

## `blindekuh`: nach Gehör jemanden fangen

Man hat die Augen verbunden und geht mit ausgestreckten Händen durch den Raum. Wer mitspielt,
macht alle paar Sekunden sein Geräusch: als Wort in einem Ring an der Stelle, mit Klang von
links oder rechts. Zweimal weicht jeder aus, dann hat man ihn am Ärmel, horcht, fühlt die Hand
und den Ärmel und sagt den Namen. Alles geht auch ohne Ton.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `hilfen` | wie oben |
| `gaeste` | wer mitspielt: `id` (Person des Kapitels), `text` (das Geräusch als Wort, höchstens drei), `klang`, `zeilen` (drei Sätze: Horchen, Hand, Ärmel), `pech` (falsch geraten), `antwort` (richtig geraten) |
| `auch` | Personen, die beim Raten zur Wahl stehen, aber gar nicht mitspielen |
| `genug` | so viele reichen, sonst alle |

Klänge, die mit `szene_` anfangen, laufen über `Klang.instanz.einmal`, alle anderen über `spiele`.

## `schraffur`: durchgedrückte Schrift freireiben

Ein leeres Blatt von einem Block. Wer den Bleistift flach darüberzieht, schwärzt es, und nur die
Rillen vom Blatt darüber bleiben weiß. Ist genug zu lesen, tippt man die Zeile an, die etwas verrät.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `hilfen` | wie oben |
| `text`, `kopf`, `gruss`, `format`, `stellen`, `frage` | wie bei `brief`. Kurze Zeilen, höchstens sechs, sonst reibt man zu lange |
| `stift` | womit man reibt, sonst `bleistift`. In alten Zeiten `garnstift`, denn Stifte mit Radiergummi gab es noch nicht |

## `gluehbirnen`: am Schminkspiegel das Licht ausmachen

Ein Schminkspiegel mit vierundzwanzig Birnen, darin sitzt jemand, dem es zu hell ist. Man dreht die
sechs Birnen einer Seite heraus, links herum im Kreis oder durch mehrmaliges Antippen. Mit jeder wird
das Gesicht im Spiegel ein Stück dunkler, und die Schultern sinken.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `person` | wer davor sitzt, wie bei `befragen` |
| `seite` | `oben`, `links`, `rechts` oder `unten` |
| `dunkel` | Seiten, an denen schon keine Birne mehr brennt |
| `miene`, `nachher` | das Gesicht am Anfang und nach der vierten Birne |

## `aufschneiden`: mit der Kranichschere an der Kante entlang

Ein Brief, ein versiegelter Umschlag oder ein Buch in Folie. Die Schere liegt daneben. Man nimmt sie,
setzt sie am Anfang der Linie an und führt sie langsam daran entlang. Ist man zu schnell oder rutscht
ab, bleibt sie stehen und wartet, kaputt geht nichts. Am Ende geht das Ding auf.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `was` | `lavendel` (Brief, gerade Kante), `kranich` (Umschlag, im Bogen unter dem Siegel durch), `folie` (Buch, hinauf und hinüber) |
| `text` | was vorn in Handschrift auf dem Brief steht |
| `grund`, `grundfarbe` | worauf es liegt |

## `wunderkerzen`: das Licht geht von Hand zu Hand

Eine verschneite Terrasse in der Nacht. Paare stehen im Dunkeln und halten zusammen eine Wunderkerze.
Man reißt das letzte Streichholz an (schnell über die Schachtel ziehen) und steckt die erste an. Danach
zieht man immer eine brennende zu einer dunklen daneben hinüber, die kommt einem ein Stück entgegen.
In einer Böe fängt nichts Feuer, man wartet sie ab. Antippen geht auch: Dann reicht der Nachbar weiter.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `paare` | je Paar `a` und `b` (Personen) und `text`, was geschieht, wenn ihre angeht; sechs bis zehn sehen gut aus |

## `takt`: klopfen, bis alle zusammen zählen

Kurz vor Mitternacht ruft jeder eine andere Zahl. Eine große Uhr schlägt jede Sekunde, ein Ring läuft auf
die Glocke zu. Wer genau dann auf den Tisch klopft, den hören die anderen: Nach je zwei richtigen Schlägen
zählt die nächste Gruppe mit, und der Zeiger rückt vor. Danebengeklopft fällt einer wieder heraus.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `von` | bei welcher Zahl es losgeht; sie sinkt mit jedem richtigen Schlag um eins |
| `zaehler` | je Gruppe `bild` (`tuer`, `fenster` oder `lautsprecher`), `zahl` (was sie am Anfang ruft), `text` (wenn sie mitzählt) und `raus` (wenn sie herausfällt) |

## `waehlscheibe`: eine Nummer erraten und wählen

Ein altes Telefon und ein Zettel, auf dem die Nummer umschrieben ist („Zwei Türme, vier Ecken, ein Herr, null
Geduld“). Finger ins Loch, drehen bis zum Anschlag, loslassen; die Scheibe schnurrt zurück. Antippen und die
Zifferntasten gehen auch. Ein Druck auf die Gabel oder die Rücktaste fängt von vorn an. Wer sich verwählt, hat
jemand anderen am Apparat.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `nummer` | die Ziffern als Text, drei bis sechs |
| `zettel` | Zeilen auf dem Zettel; aus ihnen muss die Nummer in beiden Sprachen hervorgehen |
| `falsch` | wer abhebt, wenn die Nummer nicht stimmt, der Reihe nach |
| `farbe` | `grau`, `schwarz`, `gruen`, `rot`, `elfenbein` |
| `herz` | in das wievielte Kästchen jemand ein Herz gemalt hat (0: keines) |

## `einschenken`: Kaffee und Tee

Eine Kanne und eine bis sieben Tassen, im Schnitt gezeichnet, damit man sieht, wie es steigt. Kanne festhalten und
nach unten ziehen: Sie neigt sich, und es läuft. Je leerer sie wird, desto weiter muss man sie neigen. Jede Tasse hat
einen hellen Strich, bis dorthin soll sie voll sein. Ist sie zu voll, tippt man sie an und trinkt einen Schluck ab.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `tassen` | `id`, `name` (Schild davor, darf fehlen), `ziel` (0.2 bis 0.95, eins ist der Rand), `text`, wenn sie stimmt |
| `was` | `kaffee` (sonst), `tee` oder `kakao` |
| `kalt` | `true`: dunkler Tee, und es dampft nicht |
| `gefaess` | `glas` für geschwungene Teegläser, `glaeschen` für eine Probe, sonst Becher |
| `kanne`, `farbe` | `glas` oder Blech in `creme`, `blau`, `gruen`, `messing`, `silber` |
| `tassen_farbe` | dieselben Farben für die Becher |
| `ort` | `diner` (Kacheln), `stube` (Holzwand), sonst eine Kantine |
| `uhr` | eine Küchenuhr an der Wand, `"20:10"` |
| `verschuettet` | was jemand sagt, wenn etwas danebengeht |

## `zwinkern`: im Fernsehstudio die Leiche spielen

Man sitzt im Ohrensessel und sieht durch die eigenen Lider auf Kamera und Lampen. Die Augen werden trocken, die Lider
schwer, und wer zu lange wartet, blinzelt von selbst. Tippen heißt blinzeln. Drei Lämpchen zählen an, dann brennt das
rote Licht: Von da an blinzelt eine Leiche nicht mehr. Also im letzten Augenblick davor. Der Bogen um das Rotlicht
zeigt, wie lange es noch dauert, die Filmbilder unten, was schon im Kasten ist.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `leute` | zwei Kennungen, die neben der Kamera stehen und zusehen |
| `einstellungen` | `sek` (bis 6.5), `stoert` (`staub`, `fliege` oder nichts), `text` zu Beginn, `gut` danach |
| `schnitt` | was jemand sagt, wenn die Leiche geblinzelt hat, der Reihe nach |

## `bilderschrift`: mit der Laterne vor der Grabwand

Eine Wand voller Bilderschrift im Dunkeln. Der Finger führt eine Sturmlaterne, ihr Licht streift über die Wand, und je
nachdem, wo sie hängt, liegt eine andere Kante im Schatten. Antippen heißt: Das ist es. Manche Zeichen liegen unter
Staub, den wischt man weg. Ein Fund bekommt einen Kringel aus Kreide.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `wand` | die Zeichen der Reihe nach, mit Komma und ohne Leerzeichen, `*` dahinter: unter Staub; 48 passen auf Handy und PC |
| `gesucht` | welches Zeichen man sucht |
| `zeichen` | `id` und `text`: was einem einfällt, wenn man ein falsches antippt |
| `funde` | was man beim ersten, zweiten, dritten Fund denkt |

Welche Zeichen es gibt, steht in `Bilderschrift.arten` (`lib/handgriffe/bild/bilderschrift.dart`).

## `zwerge`: zwölf Gartenzwerge und ihre Schilder

Ein Regal im Geräteschuppen, darin eingezogene Gartenzwerge. Unten liegen ihre Schilder, eines ist zu lesen. Man tippt
den Zwerg an, zu dem es passt, oder zieht es hin. Antippen des Schilds legt es nach hinten. Was sie angestellt haben,
sieht man ihnen an, manchmal nur an der Nummer auf ihrem Fuß.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `zwerge` | `id` (was er tut), `nr` (auf dem Fuß), `text` (sein Schild), `gut` (wenn es wieder hängt) |
| `falsch` | was man denkt, wenn es nicht passt, der Reihe nach |

Welche Zwerge es gibt, steht in `Zwergenbild.arten` (`lib/handgriffe/bild/zwerge.dart`).

## `trocknen`: ein nasser Hut vor dem Ofen

Ein Glockenhut hängt an einem Haken vor dem offenen Ofen, draußen zieht die Nacht vorbei. Man zieht daran, und er dreht
sich. Die Seite am Feuer trocknet, die dunklen sind noch nass. Bleibt eine trockene Seite zu lange vorn, riecht es, und
wer kreiselt, macht nur Wind. In Kurven dreht er sich von allein weiter. Kleiner wird er in jedem Fall: Unten auf dem
Bord stehen eine Dame aus Holz, eine Puppe, eine Katze und ein Ei, und er sitzt immer dort, wo er gerade noch passt.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `brenzlig` | was jemand sagt, wenn es angebrannt riecht, der Reihe nach |
| `kleiner` | wenn er der Dame, der Puppe, der Katze nicht mehr passt |

## `tragen`: zu zweit eine Torte tragen

Man hat das eine Ende des Bretts in den Händen, am anderen geht jemand rückwärts und sagt an, was kommt. Dazwischen
steht eine Torte mit drei Stockwerken. In Kurven rutscht sie nach außen, auf Stufen hin und her, in der Tür ist wenig
Platz. Man kippt das Brett und hält dagegen. Kommt sie an den Rand, bleiben alle stehen, und das Stück beginnt von vorn,
jedes Mal ein wenig langsamer.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `mit` | wer das andere Ende hält |
| `was`, `anfang` | `eis`: statt der Torte ein Block Eis auf Stroh, und statt der Burg der Flur einer Fabrik. Dazu ein eigener erster Satz |
| `weg` | je Stück `art` (`gerade`, `links`, `rechts`, `stufe`, `tuer`, `beine`), `sek` und `text` |
| `rutscht` | was jemand sagt, wenn sie an den Rand gerutscht ist, der Reihe nach |

## `kurve`: ein Temperaturschreiber (oder ein Lärmmesser)

Ein Kästchen mit einer Papierrolle, auf der eine Nadel Tag und Nacht aufzeichnet, wie warm es ist. Man zieht das Papier
nach oben (oder dreht am Rad), dann läuft die Zeit zurück. Auf Zetteln steht, was an diesem Tag geschah, einer nach dem
anderen. Man sucht die Stelle, an der die Kurve so aussieht, und tippt darauf: Dort steckt dann ein Fähnchen.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `von`, `bis` | Anfang und Ende des Streifens in Stunden seit der ersten Mitternacht (31 ist sieben Uhr früh am zweiten Tag) |
| `ruhig` | von wann an die Linie wie am Lineal läuft (sonst 22.5) |
| `merkmale` | `id`, `art` (`dellen`, `tal`, `krakel`, `stufe`, `absturz`), `um`, `lang`, `tief` (bis etwa 0.5), `n` für die Zahl der Dellen, `name` für das Fähnchen, `text` für den Zettel, `gut` für den Fund. Ohne `text` wird die Stelle nicht gesucht, `gut` steht dann da, wenn jemand darauf tippt |
| `falsch` | was man denkt, wenn an der Stelle nichts ist, der Reihe nach |
| `laerm`, `uhr` | mit `laerm: true` ist es der Streifen eines Lärmmessers auf einem Brett unter der Lampe. `von`, `bis`, `um`, `lang` und `ruhig` zählen dann in Minuten ab der vollen Stunde `uhr`, und alle fünf Minuten steht die Uhrzeit da. Dazu passen `art` `laut` mit `form` (dieselben Formen wie bei `laermstreifen`, `lang` meist um eine Minute, `tief` um 0.45) und `glatt` (hier war es still, jede Stelle darin ist richtig) |

## `sicherungen`: ein alter Sicherungskasten

Drehschalter mit Schildern, eine Anzeige mit Nadel und eine Sicherung aus Porzellan. Niemand sagt, was wie viel Strom
braucht: Man schaltet ein und sieht auf die Nadel. Steht sie zu lange im orangen Feld, knallt es, alles wird dunkel, und
man dreht mit dem Finger eine neue Sicherung hinein. Geschafft ist es, wenn die verlangte Zahl von Dingen läuft und hält.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `grenze` | so viel hält die Sicherung aus |
| `anzahl` | so viele Dinge sollen am Ende laufen; es muss genau eine Lösung geben |
| `verbraucher` | bis sechs: `id` (zugleich das Bild auf dem Schild: `kette`, `kessel`, `kuehlschrank`, `treppe`, `strahler`, `verstaerker`), `name`, `braucht`, `text` beim ersten Einschalten |
| `knall` | was geschieht, wenn sie durchbrennt, der Reihe nach |

## `tasten`: im Dunkeln eine Uhr fühlen

Eine Uhr ohne Glas, aber mit erhabenen Punkten: zwei bei der Zwölf, je einer bei drei, sechs und neun. Man sieht nichts.
Was der Daumen berührt, leuchtet auf und verblasst wieder; jeder Punkt und jeder Zeiger klingt anders. Wer über die offenen
Zeiger wischt, statt zu tasten, bringt sie zum Zittern und hat alles vergessen. Danach stellt man die Uhr im Kopf: außen den
langen Zeiger, innen den kurzen, oder mit „Früher“ und „Später“. Stimmt sie, geht das Licht an. Liegt die Uhr schief in der
Hand, muss man erst die zwei Punkte finden.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `uhren` | der Reihe nach: `um` („9:30“), `dreh` (wie schief sie liegt, in Grad), `vor` (was man vorher denkt), `text` (was man denkt, wenn es stimmt). Die Zeiger sollten nicht übereinander liegen |
| `raster` | in welchen Schritten man stellt, in Minuten (sonst 15) |
| `merken` | wie viele Sekunden die Erinnerung hält (sonst 9) |
| `hastig` | was geschieht, wenn man wischt |

## `waage`: wer wiegt zu viel?

Eine große Waage mit zwei Laufgewichten, oben die Zehner, unten die Einer. Man zieht eine Rolle auf das Brett (schwere kommen
schwerer hinterher), schiebt die Gewichte, bis der Balken gerade steht, und das Gewicht steht mit Bleistift auf dem Anhänger.
Nur ist noch jemand auf der Waage, der nicht heruntergeht, also muss man rechnen. Genau eine Rolle wiegt nicht, was im Buch
steht. Ist sie gewogen und liegt noch auf, sagt man: „Die hier lügt.“

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `rollen` | drei bis sechs: `buch` und `wiegt` in Kilo (ohne `wiegt` stimmt das Buch), `farbe`, `text`, wenn sie gewogen ist. Mit dem Mitfahrer zusammen höchstens 129 |
| `mit`, `mit_wiegt` | wer mitfährt und was er wiegt |
| `anfang`, `allein`, `ruf` | was zuerst dasteht, was man denkt, wenn nur der Mitfahrer gewogen ist, und was er sagt, wenn man ihn antippt |
| `falsch` | was jemand sagt, wenn die Rolle ehrlich ist, der Reihe nach |

## `bilderreihe`: was wächst da?

Bilder ohne Datum. Antippen holt eins nah heran, und darunter steht, was man sieht. Ziehen bringt es an einen anderen Platz, die
übrigen rücken. Auf „So war es“ sagt jemand, was nicht stimmt, danach, wie viele schon richtig hängen. Zum Schluss laufen sie
wie ein Daumenkino durch: Die Hecke wächst, der Eimer läuft voll. Laternen gehen stattdessen eine nach der anderen an.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `bild` | `fotos` (Schaukasten im Freibad), `blaetter` (gezeichnet, mit Eimer), `laternen` (im Wintergarten), `daumen` (Konrads Werkzeugwand), `kinder` (Wachsmalkreide), `tafel` (Fotos aus einem Drucker, der nur Schwarz kann) oder `hof` (Zettel mit dem, was durchs Fernrohr zu sehen war) |
| `bilder` | vier bis acht, in der richtigen Reihenfolge: `id` ist das Motiv, `text` steht darunter, wenn man es ansieht |
| `anfang`, `falsch` | was zuerst dasteht, und was jemand sagt, wenn es nicht stimmt, der Reihe nach |

Motive für `fotos`: `loch`, `turm`, `kasse`, `bagger`, `band`, `jubel`. Für `laternen`: `zahn`, `schuhe`, `dreirad`, `luecke`,
`buch`, `radio`, `mathe`, `muetze`. Für `blaetter`: `zollstock`, `faecher`, `telefon`, `fliege`, `buch`, `wischer`, dazu `wer`
(eine Person), `wasser` (0 ist leer, 1 steht am Rand, darüber läuft es) und auf Wunsch `hand`, `rand`, `fleck`. Für `daumen`:
`tank`, `mast`, `tonne`, `wecker`, `teeglas`. Für `kinder`: `gabel`, `haken`, `faden`, `buch`, `schrauben`, `decke`, `karren`. Für `tafel`:
`glas`, `kerzen`, `ritter`, `russ`, `umschlag`, `samt` (der Teller mit dem Gebäck wird leerer). Für `hof`: `kombi`, `spuren`, `gold`, `stuehle`, `schranke`, `probe`
(die Spuren im Schnee werden mehr). Neue Motive malt man in `lib/handgriffe/bild/reihe_*.dart`.

## `hoerfolge`: was war zuerst zu hören?

Dasselbe mit Geräuschen. Auf den Karten ist nur ein Ohr. Antippen spielt das Geräusch, und danach sieht man, was es war. Ziehen
ordnet, „Abspielen“ lässt alles am Stück laufen, und beim ersten falschen Geräusch stolpert das Band. Mit `vorspiel` läuft zuerst
alles einmal richtig durch, zum Merken. Ohne Ton geht es auch: Zeichnung, Umriss und Satz sagen dasselbe.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `bild` | `dunkel` (Linien aus Licht im Keller), `spur` (Schnipsel auf einem Rekorder), `tischtuch` (Filzstift auf Papierservietten), `notiz` (Bleistift im Dienstbuch, nachts im Speisewagen) oder `nebel` (Buntstift auf Pralinenpapier, ringsum alles weiß) |
| `bilder` | vier bis acht, in der richtigen Reihenfolge: `id` ist das Motiv, `text` steht darunter, wenn man es gehört hat |
| `bilder.klang` | auf Wunsch andere Geräusche als die zum Motiv, mit Sekunden bis zum Einsatz: `szene_quietschen,klopfen1:0.8` |
| `bilder.ruf`, `bilder.wer` | was dabei jemand ruft, und wer. Das spricht die Person selbst |
| `vorspiel` | `true`: erst zuhören, dann liegt alles durcheinander |
| `anfang`, `falsch` | was zuerst dasteht, und was jemand sagt, wenn das Band stolpert, der Reihe nach |

Motive: `knall`, `stecker`, `tuer`, `klimpern`, `ruf`, `halt`, `dosen`, `ketten`, `fuesse`, `leuchter`, `schluessel`, `schlurf`,
`kratzen`, `blatt`, `nagel`, `kichern`, `ritsch`, `glocke`, `hund`, `kuckuck`, `kauz`, `niesen`, `streichholz`,
`ski`, `tablett`, `maschine`, `klopft`, `ruck`, `laterne`, `spieluhr`, `muenzen`, `ruder`, `tau` (reißt), `anstoss` (ein Boot), `ente`. Neue zeichnet man
als Striche in `lib/handgriffe/bild/reihe_toene.dart`, wie sie klingen, steht in `Reihenbild`.

## `pantomime`: jemand zeigt es, statt es zu sagen

Jemand darf nicht reden und macht vor, was fehlt, eine Geste nach der anderen. Man hält Karten hoch, antippen oder ziehen. Bei
einer falschen wackelt eine flache Hand (ein Teil stimmt) oder ein Finger (gar nichts), und danach kommt die Geste noch einmal,
zu der die Karte nicht passt. Die Schilder am Tisch zeigen jede Geste einzeln.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `wer` | wer es vormacht |
| `runden` | was der Reihe nach zu raten ist: `id` ist die richtige Karte, `gesten` zwei bis drei, `text`, worum es geht, `gut`, was danach geschieht, `klang` dazu mit Lautstärke (`szene_ruehren:0.8`) |
| `karten` | vier bis zehn: `id`, `was` (ein Gegenstand der Nahaufnahme), `name`, `falsch`, wie er schaut, wenn man sie hochhält, `passt`, welche Gesten dazu passen (sonst gilt `pantomimenKartei`) |
| `anfang`, `falsch` | was zuerst dasteht, und Sätze für falsche Karten ohne eigenen |
| `salon` | Farbe der Tapete (`5A2438`): Dann ist es kein Studio mit Leuchtschild, sondern ein Salon mit Wandleuchtern und Tischtuch |

Zu allen Gesten einer Runde darf nur eine Karte passen, das prüft `test/handgriffe/pantomime_test.dart`. Gesten: `ohr`,
`schuetteln`, `karpfen`, `trinken`, `ruehren`, `heiss`, `gross`, `laut`, `reiten`, `kurbeln`, `schneiden`, `schreiben`,
`schlafen`, `klopfen`, `drehen`, `schnuppern`, `piksen`, `pusten`, `frieren`, `blick`, `kaemmen`, `lesen`, `telefon`, `giessen`,
`schminken`, `wickeln`, `angeln`, `graben`, `schwitzen`, `essen`, `loeffeln`, `zaehlen`, `uhr`, `singen`, `dunkel`, `verliebt`,
`anstecken`, `naehen`, `denken`, `ziehen`, `malen`, `saegen`, `knipsen`, `tippen`, `anreissen`, `klavier`,
`daumen`, `mischen`, `heben`. Eine neue kommt in `Geste`
(`pantomime_spiel.dart`) und als Bewegung in `lib/handgriffe/bild/mime.dart`: wo die Hände sind, wie die Finger stehen und wie
das Gesicht schaut, zu jedem Zeitpunkt. `Mime` bewegt jede Person des Spiels so.

## `faust`: mit verbundenen Augen

Jemand sitzt mit einem Geschirrtuch um die Augen da und hält die Hand hin. Man zieht ein Ding vom Tuch zu ihm hinüber; sobald er
zugreift, hat man selbst das andere Ende und zieht. Zu schlaff fühlt er nichts, zu fest reißt es ihm aus der Hand. Jedes Ding kommt
einmal dran, und jedes Mal sagt er etwas dazu. Danach kommt sein Merksatz (`danach`), und man gibt ihm das eine noch einmal. Beim
richtigen zieht er zurück: Der gelbe Knoten muss zwischen den Strichen bleiben. Kurz vor jedem Ruck lehnt er sich zurück.
Loslassen und umreißen kosten nur Zeit, ab dem dritten Mal wird es leichter. Regeln: `faust_spiel.dart`, Bilder: `bild/faustbank.dart`.

| Feld | Bedeutung |
|---|---|
| `wer` | wer dort sitzt |
| `dinge` | drei bis sechs: `id`, `form`, `farbe` (sechs Stellen, freiwillig), `name`, `text` (beim ersten Mal), `falsch` (wenn er es noch einmal bekommt), `miene` (`froh`, `staunt`, `boese`, `traurig`, `schief`) |
| `form` | `kordel`, `leder`, `gurt`, `band`, `wimpel`, `seil`, `schal`, `gummi`, `samt`, `kette`, `boa` |
| `loesung` | die `id` des Gesuchten |
| `sekunden`, `staerke`, `samen` | wie lange das Tauziehen dauert (9), wie wild es ist (1) und in welcher Folge er zieht |
| `anfang`, `danach`, `kampf`, `reisst`, `entgleitet`, `kippt`, `haelt` | was dabei gesagt wird, alles freiwillig |
| `miene` | sein Gesicht am Schluss (`traurig`) |

## `kasse`: zählen, bis es stimmt

Kasse machen an einem Zählbrett mit acht Rinnen. Ein Häufchen antippen kippt es auf das Tuch, ein Wisch mit dem Finger schickt
jede Münze in ihre Rinne, und was kein Geld ist, auf die Untertasse. Darunter liegt der Zettel: So viele müssten es sein. Passt
alles, drückt man „Alles stimmt“, sonst tippt man die falsche Rinne an. Gibt es `gaenger`, ist die fehlende Münze mit jemandem
davongegangen: Man lässt alle ein paar Schritte gehen und hört (und liest), woher das Klicken kommt. Zum Schluss zieht man sie
aus einem Kaugummi unter der Sohle.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `haufen` | zwei bis vier: `id`, `name`, `worin` (`korb`, `kasse`, `teller`, `umschlag`, `glas`, `schwein`, `dose`, `hut`), `soll` und `ist`, je acht Zahlen bis acht (2 €, 1 €, 50, 20, 10, 5, 2, 1 Cent; ohne `ist` stimmt alles), `fremd` (Gegenstände der Nahaufnahme) mit `fund`, was man dazu liest, `schein` in Euro, `text` beim Ausleeren, `gut`, wenn es gezählt ist |
| `gaenger` | zwei bis vier, oder keine: `wer`, `gang` (`leder`, `gummi`, `holz`, …, wie `gang_…` in `assets/klang`), `klang` dazu, `wo` er herkommt (`links`, `rechts`, `beide`, `guertel`, `hand`), `wort` zum Lesen, `sohle` (`leder`, `stiefel`, `holz`, `pantoffel`), `klebt`, was darunter klebt, `text` dazu; bei genau einem `hat: true` |
| `gang`, `klebt` | was man liest, wenn es zu den Schuhen geht, und wenn die Münze zu sehen ist |
| `anfang`, `falsch` | was zuerst dasteht, und was jemand sagt, wenn doch nicht alles stimmt |

In jedem Häufchen passt höchstens eine Rinne nicht. Der zweite Tipp schreibt an jede Rinne, wie viele es sind.

## `blitz`: wer geht da durch die Tür?

Ein Gewölbe, erst hell, dann stockdunkel. Einer nach dem anderen geht durch die Eisentür oder kommt heraus, und zu sehen ist nur, was
der Blitz zeigt. Antippen löst aus, danach lädt der Blitz zwei Sekunden. Ein Bild gilt, wenn die Tür offen ist und der Blitz bis zu
dem reicht, der darin steht. Wer zu früh geblendet wird, bleibt stehen und reibt sich die Augen. Fehlt am Ende jemand, gehen nur die
noch einmal, etwas langsamer. Zum Schluss gibt es ein Bild von allen, und alle haben die Augen zu. Regeln: `blitz_spiel.dart`,
Bilder: `bild/blitz.dart`.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `gaenge` | in der Reihenfolge des Abends: `wer`, `name`, `uhr` (Stunde und Minute), `art` (`gerade`, `klemmt`: die Tasche hängt fest, `zoegert`: kehrt noch einmal um, `schleicht`, `sucht`: kommt nur vorbei und gehört auf kein Bild), `zurueck: true`, wenn er herauskommt, `traegt` (`tasche`, `handy`, `licht`, `laterne`), `gang` (Schuhe, wie `gang_…` in `assets/klang`), `ruf`, was vorher gerufen wird, `text`, was auf dem Bild zu sehen ist |
| `suppe`, `falsch`, `nochmal` | ein Bild vom Suppentopf, eins ohne jemanden, und was vor der nächsten Runde gerufen wird |
| `anfang` | was zuerst dasteht |

Der erste Tipp zeigt ab da einen Ring, der sich schließt, wenn die Tür aufgeht. Der zweite drückt bei der nächsten Tür selbst ab.

## `comic`: eine Geschichte Bild für Bild

Eine leere Comicseite und ein Stapel loser Bilder, alle nur mit Bleistift. Antippen zeigt ein Bild groß mit seinem Satz, noch einmal
antippen oder auf die Seite ziehen klebt es ein. War es das nächste, spielt man es gleich nach: Man fährt mit dem Finger die Zeilen
entlang, zieht den Brief aus dem Umschlag, schneidet, tippt, reibt oder hält eine Tür auf. Dabei bekommt das Bild Farbe. War es das
falsche, sagt jemand, was davor noch fehlt. Regeln: `comic_spiel.dart`, Seite und Bilder: `bild/comic.dart`.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `ort` | worauf die Seite liegt: `schnee` (Biertisch im Winter) oder `nacht` (Schreibtisch unter einer Lampe) |
| `bilder` | in der richtigen Reihenfolge, vier bis acht: `id`, `was`: das Motiv, `text`: der Satz zum Bild, `gut`: was dasteht, wenn es fertig ist, `frueh`: was dasteht, wenn es noch nicht dran war (beim ersten nicht nötig) |
| `anfang`, `quietscht` | was zuerst dasteht, und was, wenn man die Tür zu schnell zieht |

Motive, und was man darin tut:

| Motiv | Zu sehen | Griff |
| --- | --- | --- |
| `schaukasten` | eine Hand im Handschuh vor einem Schaukasten im Sommer | drei Zeilen entlangfahren |
| `brief` | ein Umschlag, darin ein Blatt mit schwarzer Tinte | aufziehen |
| `einstecken` | ein ganzer Zettel mit einem Komma in der Mitte | in den Umschlag schieben |
| `schere` | eine lange alte Schere, und niemand, der sie hält | quer durchschneiden |
| `einwurf` | ein schwarzer Umschlag, eine Lampe, ein Briefkasten | erst gegen das Licht halten, dann einwerfen |
| `wiegen` | eine flache Hand mit einem Umschlag | halten |
| `komma` | ein halber Zettel | drei Zeilen lesen, bis nichts mehr kommt |
| `taschentuch` | ein staubiger Mantel von hinten | reiben |
| `zehen` | feine Schuhe zwischen Mikrofonen | sechsmal tippen |
| `kuchen` | eine Schreibmaschine und ein Stück Torte | zehnmal tippen |
| `tuer` | eine Tür und vier Finger im Handschuh | langsam zuziehen, sonst quietscht sie |
| `liste` | eine Schreibmaschine und ein Zettel mit sieben Punkten | dreimal den Wagen zurückschieben |
| `seilbahn` | eine Kabine im Schnee, Karl kommt | die Tür aufhalten |

Ein neues Motiv braucht eine Zeile in `Comicmotiv` mit seinem Griff (`Fuehren`, `Antippen`, `Reiben`, `Halten`), eine Funktion in
`Comicmaler`, die es für jedes `t` von null bis eins zeichnet (ein Bild ist 40 mal 30 Einheiten groß), und eine Zeile in `_toene`.
Der erste Tipp legt das richtige Bild bereit, der zweite klebt es ein, und beim dritten spielt es sich selbst.

## `augen`: Augen zu, wie war es vorher

Man sieht einen Raum, wie er jetzt ist. Hält man gedrückt, gehen die Lider zu, und man sieht ihn, wie er vorher war: warm und verschwommen,
scharf nur dort, wohin man gerade denkt. Kurz angetippt heißt: Hier ist etwas anders. Der Knopf mit dem Auge hält die Augen auch ohne
Finger zu. Regeln: `augen_spiel.dart`, Bilder: `bild/augen.dart`.

| Feld | Bedeutung |
| --- | --- |
| `ort` | `arbeitszimmer` (Kamin, Sims und Schreibtisch, alles an festen Orten) oder `tablett` (lauter Fundstücke in Feldern), `silbertablett` (dasselbe in Silber mit Spitzendecke, für alte Zeiten) |
| `dinge` | je `id`, `text`: was gesagt wird, `wann`: `damals` (fehlt jetzt), `jetzt` (ist neu), ohne: war immer da |
| im Arbeitszimmer | `hirsch`, `soldaten`, `soldat`, `oeffner`, `kerzen`, `feuer`, `lampe`, `tinte`, `kassette`, `brief`, `buch`, `siegellack`, `fenster` (nur quer) |
| auf dem Tablett | dazu `was`: ein Fundstück, `platz`: das wievielte Feld, `dreh`: in Grad; `felder`: wie viele es gibt (9 bis 20) |
| `wer`, `anfang`, `ende` | wer spricht, was zuerst dasteht, was zuletzt auf einer Karte steht |

Ein neuer Ort ist eine Klasse wie `Arbeitszimmer`: Sie weiß, wo jedes Ding steht (`stellen`), und malt sich zweimal (`male`, `damals`).
Der erste Tipp zeigt eine Stelle, der zweite tippt sie an.

## `fragestreifen`: die richtige Frage

Jemand antwortet genau auf das, was man fragt, und auf kein Wort mehr. Drei Papierstreifen laufen durch ein Notizblatt, in jedem Fenster steht
ein Stück der Frage. Man zieht sie, bis die Frage stimmt, und stellt sie mit dem Fragezeichen. Falsche Fragen bekommen auch eine Antwort. Mit
jedem Stück, das stimmt, rückt die Person eine Stufe näher. Regeln: `fragestreifen_spiel.dart`, Bilder: `bild/fragestreifen.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer auf der Treppe sitzt und antwortet |
| `ort` | `leiter`: eine Bücherleiter in einer Bibliothek, dazu Kniehose, Schnallenschuhe und ein Stab. Statt der Katze hört eine Kerze zu, sie streckt sich beim Wort `kerze`. Ohne: die Treppe |
| `streifen` | drei, je `id` und `worte`: `id`, `text`, eines davon `richtig` (höchstens 25 Zeichen, sonst wird die Schrift klein) |
| `sagt` | die Antworten: `wenn` nennt je Streifen das Wort, `text` den Satz. Es gilt die erste, die passt; was in `wenn` fehlt, ist egal |
| `anfang`, `stimmt` | was zuerst dasteht und was man hört, wenn die Frage stimmt |

`bauen.py` rechnet jede Frage durch: Jede braucht eine Antwort, und jede Antwort muss vorkommen können. Steht das Wort `katze` in einem
Fenster, macht die Katze auf der Treppe die Augen auf. Der erste Tipp zeigt einen Streifen, der zweite zieht ihn richtig.

## `milchglas`: durch eine geschlossene Tür

Man sitzt drinnen und sieht auf die Scheibe der Haustür. Draußen rufen alle durcheinander, und drinnen kommt etwas anderes an. Man schickt
die Schatten einen nach dem anderen beiseite, bis nur noch der eine dasteht. Dann wischt man die beschlagene Scheibe frei und sieht, wer
früher dort stand, und flüstert dem Schatten den Satz ins Ohr, der dazu passt. Regeln: `milchglas_spiel.dart`, Bilder: `bild/milchglas.dart`.

| Feld | Bedeutung |
| --- | --- |
| `schatten` | drei bis sieben, je `id` (Person des Kapitels), `text` (was gerufen wird und was ankommt); mit `wieder` schaut er am Ende noch einmal herein und sagt das |
| `bleibt` | wer stehen bleibt |
| `worte` | zwei oder drei Zettel: `text`, einer davon `gut`, die anderen mit `sagt` (warum der Satz nichts nützt) |
| `anfang`, `falsch`, `allein`, `damals`, `heute`, `stimmt` | was dasteht: am Anfang, wenn man den Falschen wegschickt, vor dem Wischen, beim Blick zurück, danach und zuletzt |

Der Blick zurück zeigt immer das Kind mit den zwei Zöpfen. Es entsteht aus sechzehn kleinen Bildern, eines je Bild des Spiels, damit nichts
stockt. Der erste Tipp zeigt einen Schatten, der zweite schickt ihn weg; beim Wischen wischt er eine Bahn, am Ende nimmt er einen Zettel weg.

## `steckdosen`: zu viel für eine Leiste

Hinter der Theke hängen Stecker an Kabeln, die wirklich baumeln (`Kabel`, dreizehn kurze Stücke). Man zieht sie in eine alte Leiste oder tippt
sie an; auf ein Gerät tippen geht auch. Jedes Gerät läuft an, die Leiste wird warm, und auf einem Zettel steht die Rechnung. Gesucht sind genau
die zwei, die zusammen zu viel waren: Dann knallt es, und es bleibt dunkel. Mit allen dreien knallt es auch, aber dann kommt eine neue
Sicherung hinein, und man fängt von vorn an. Regeln: `steckdosen_spiel.dart`, Bilder: `bild/steckdosen.dart`.

| Feld | Bedeutung |
| --- | --- |
| `grenze` | so viel Watt hält die Leiste aus |
| `geraete` | fünf, je `id` (zugleich das Bild: `teekocher`, `kaffee`, `handy`, `verstaerker`, `kette`), `watt`, `text` beim ersten Einstecken; eines davon `fest`, das läuft schon |
| `anfang`, `hell`, `zuviel`, `wieder`, `knall` | was dasteht: am Anfang, wenn zwei sich vertragen, wenn es zu dritt dunkel wird, wenn es wieder hell wird, wenn es die richtigen zwei waren |
| `summe` | `false`: Der Zettel rechnet nicht mit |

`bauen.py` prüft, dass genau ein Paar zu viel ist und keiner allein. Der erste Tipp zeigt einen Stecker, der zweite steckt ihn um.

## `faehrte`: was der Schnee aufgeschrieben hat

Ein Burghof bei Nacht, von oben, weiß von Reif oder Schnee. Man führt eine Laterne, und nur in ihrem Schein werden Abdrücke sichtbar, einer nach dem
anderen, jeder mit seinem Knirschen (fehlt links ein Stollen, klingt links weicher). Ein Abdruck, den man antippt, erscheint unter der Lupe. Danach
kommt, was die Szene davon verlangt, immer in dieser Reihenfolge: eine dunkle Gegend absuchen (`suche`), nummerierte Schilder an die Spuren stecken,
die älteste zuerst (`folge`; wo sich zwei treffen, liegt der jüngere Abdruck oben), und auf die Tür zeigen, hinter der jemand ist (`wo`). Zum
Schluss geht, wer es war, den Weg noch einmal. Regeln: `faehrte_spiel.dart`, Bilder: `bild/faehrte.dart`.

Alle Maße gelten im Hof, 80 breit und 52 hoch, der Schnee reicht von 5 bis 75 und von 13,5 bis 45. Türen: `torhaus` (17.5, 12.6), `tor` (50.5, 12.6),
`turm` (74.4, 18), `keller` (17.5, 45.4), der Brunnen steht bei (37.5, 28.5). Am hochkant gehaltenen Handy liegt der Hof eine Vierteldrehung gedreht.

| Feld | Bedeutung |
| --- | --- |
| `boden` | `schnee` oder `reif` |
| `hof` | `fabrik`: ein Fabrikhof mit Schneemann (30, 25.5), Christbaum (45, 20.6) und Schlitten statt der Burg. Türen dort: `lager` (11, 12.6), `probier` (61, 12.6), `fabriktor` (5.4, 29), `pfoertner` (11, 45.6), `kontor` (24, 45.6), `salon` (39, 45.6), `muster` (53, 45.6), `mal` (67, 45.6) |
| `start` | bei welcher Tür die Laterne anfängt |
| `spuren` | in der Reihenfolge, in der sie entstanden sind: `id`, `art` (`stiefel`, `schuh`, `absatz` für einen Damenschuh, `filz` ohne Absatz, `pfote`, `huf`), `wer` (Gesicht im Nachspiel; ohne steht dort ein Fragezeichen), `punkte` (`x,y;x,y*8;…`, `*8`: dort trat jemand acht Schritte auf der Stelle), `luecke` (1: links hinten fehlt ein Stollen), `schritt`, `gross`, `muss` (0: Zugabe), `verweht` (`0.4,0.55`: dort hat der Wind die Spur weggefegt), `text`, `halt`, `lupe` |
| `suche`, `suchen`, `leer` | `x,y,r` der Gegend, was man dort sucht, und was man denkt, wenn da nichts ist |
| `folge`, `gereiht`, `falsch` | die Spuren vom ältesten zum jüngsten, und was dazu gesagt wird |
| `wo`, `frage`, `da`, `nein` | die Tür, die Frage dazu, richtig, falsch |
| `frei` | 1: Man darf von Anfang an auf eine Tür zeigen, ohne alles gelesen zu haben (frische Aufgaben) |
| `dinge` | was im Schnee liegt: `was`, `x`, `y`, `gross`, `dreh`, `farbe` |

## `laufweg`: wer ging hier wie lang?

Ein Boden von oben, jedes Feld ist ein Schritt. Jemand hat gehört, wie einer durch eine Tür kam, stehen blieb und wieder ging. Man hält den eigenen Schuh in der Hand,
fängt an einer Fußmatte an und klopft Feld für Feld zum Kreidekreis und durch eine Tür hinaus. Jeder Boden klingt anders, auf Linoleum und Matten hört man nichts. Der
eigene Weg entsteht als zweiter Streifen unter dem gehörten. Ein Schritt zurück nimmt ihn wieder weg. Regeln: `laufweg_spiel.dart`, Bild: `bild/laufweg.dart`.

| Feld | Bedeutung |
| --- | --- |
| `boden` | Zeilen aus `p` Parkett, `t` Teppich, `s` Fliesen, `d` lose Diele, `w` Pfütze, `g` Gitter, `k` Steinstufe, die kippt, `u` Steinstufe unter Wasser, `.` Linoleum; Ziffern sind Türen (nur in der ersten oder letzten Zeile); im Weg stehen `S` Sessel mit Decke, `F` Farn, `K` Kiste, `T` Tisch, `L` Stehlampe, `C` Kamera, `P` jemand, der zuschaut |
| `ziel` | wo jemand stehen blieb: Spalte und Zeile, von null an |
| `gehoert` | ein Zeichen je Schritt, `|` ist die Pause. Das Feld am Ziel zählt vor und nach der Pause, stille Schritte ganz am Anfang und Ende fallen weg |
| `tueren` | `nr` und `name` |
| `auch` | Türen, die man ausschließen muss: Erst wenn man auch von dort gegangen ist, ist es bewiesen. `fehlt` sagt, was dann noch offen ist |
| `wege` | was man zu einem Weg denkt: `von`, `nach`, `text`, dazu `klang`, wenn es nur für genau diesen gilt |
| `person`, `anfang` | wer bei `P` sitzt und was dasteht, bis man etwas tut |
| `stil` | `palazzo`: rote Mauern, Schnallenschuh, und ein Ohr statt des Telefonhörers |

## `querschnitt`: wer war wo?

Ein Haus ohne Vorderwand, bei Nacht. In der Ablage warten kleine Figuren auf Holzfüßen. Wer eine nimmt, hört, was sie von sich erzählt, und trägt mit ihr eine Laterne durch
die dunklen Zimmer: Wo ihr Licht hinfällt, sieht man, was das für ein Zimmer ist. Steht sie richtig, geht dort das Licht an, und sie macht, was sie in jener Nacht gemacht hat.
Steht sie falsch, schüttelt sie den Kopf und geht wieder heim. Ein leeres Zimmer antippen leuchtet kurz hinein. Mit `dunkel` gibt es keine Laterne: Dann hört man beim
Antippen, was in dem Zimmer vor sich geht, und stellt danach jemanden hinein. Statt zu ziehen kann man auch erst die Figur und dann das Zimmer antippen.
Regeln: `querschnitt_spiel.dart`, Bild: `bild/querschnitt.dart`, alle Zimmer: `bild/raeume.dart`.

| Feld | Bedeutung |
| --- | --- |
| `form` | `haus` (Dach und Schornsteine), `zug` (Wagen im Schnee), `lager` (Zelte), `keller` (Zinnen), `schacht` (Mietshaus mit Fahrstuhlschacht und Hörrohr), `studio`, `verein`, `palazzo` (rosa Haus am Kanal, Ziegeldach und Trichterschornsteine) |
| `plaetze` | drei bis acht: `raum` (siehe unten), `text` (was das für ein Zimmer ist), `wer` (ohne bleibt es leer), `sagt`, `von` (wer das sagt, wenn es nicht die Figur selbst ist; `niemand` steht nur da), `nein` (im falschen Zimmer), `da` (wenn sie richtig steht), `geste` (sonst die des Zimmers), `klang` und `hoert` für `dunkel`, `look` |
| `schilder` | Namen für die Figuren, der Reihe nach. Sonst steht da der Name ohne Titel |
| `dunkel` | ohne Laterne, nur nach Gehör |
| `saat` | wie die Figuren in der Ablage stehen |
| `anfang`, `falsch`, `ganz` | was zuerst dasteht, im falschen Zimmer (wenn sie selbst nichts sagt) und zum Schluss |

Zimmer: `bett`, `tuer`, `pult`, `fenster`, `kueche`, `speisekammer`, `karten`, `haeuschen`, `gepaeck`, `uebergang`, `schreibabteil`, `etagenbett`, `abteil`, `sofa`, `zeichenzelt`, `teezelt`, `generatorzelt`, `funkzelt`, `salonzelt`, `amtszelt`, `vorratszelt`, `pressezelt`, `bogentuer`, `eiskuebel`, `buffet`, `kaminbank`, `regie`, `kamera`, `maske`, `kieskiste`, `punkt`, `keksdose`, `klavier`, `praxis`, `radiozimmer`, `heizkeller`, `strickstuhl`, `suppentopf`, `haengematte`, `kasse`, `schreibtisch`, `schreibzimmer`, `musikzimmer`, `speisesaal`, `innenhof`, `maskenwerkstatt`, `wasserhalle`, `bootshaus`, `steg`. Ein neues ist eine Zeile in `raumbilder` mit einem Maler für hinten und einem für vorn. Zwei Zimmer hintereinander in der Liste
(das erste und zweite, das dritte und vierte) liegen immer nebeneinander.

## `planrolle`: Pläne, die sich zurollen

Auf einem Zeichenbrett zieht man zusammengerollte Pläne auf (ziehen oder antippen). Lässt man los, bleiben sie einen Atemzug liegen und rollen sich dann wieder zu. Ein Gewicht allein rutscht langsam mit, zwei halten.
Wer weiß, was er sieht, steckt den Plan in die Röhre mit dem passenden Schildchen: Röhre antippen oder die Rolle hintragen. Stecken alle, kommt heraus, was falsch steckt, und der Rest bekommt einen Deckel.
Eine Röhre kann übrig bleiben. Steht bei ihr `klappert`, steckt schon etwas darin: Am Ende kommt sie nach vorn und klappert von selbst.
Regeln: `planrolle_spiel.dart`, Tisch: `bild/planrolle.dart`, Zeichnungen: `bild/planbilder.dart`. Von Hand gezeichnet sind `maenner`, `waechter`, `zwiebeln`, `zelte`, `kamelpfad`, weiß auf blau die Grundrisse `theater`, `kino`, `kirche`, `zirkus`, `schule`,
`schwimmbad`, `bahnhof`, `irrgarten`, `buecherei`, `gasthaus`, `kegelbahn`, `leuchtturm`, `hafen`, `tennis`. Eine neue Zeichnung ist eine Funktion auf einem Blatt von 100 mal 70.

| Feld | Bedeutung |
| --- | --- |
| `plaene` | zwei bis sieben: `id`, `bild`, `name` (das Schildchen seiner Röhre), `text` (was dasteht, wenn er offen ist), `wer` (wer das sagt), `schrift` (steht klein auf dem Plan) |
| `rohre` | Röhren ohne Plan: `id`, `name`, `klappert` (was man sagt, wenn man sie antippt) |
| `gewichte` | zwei Dinge aus `fundstuecke`, sonst Tintenfass und Kiesel |
| `feder` | wie eilig es das Papier hat (1) |
| `anfang` | was zu Beginn dasteht |

## `zauberwand`: Bilderschrift, die mitspielt

Eine Wand voller gemeißelter Zeichen und daneben ein Heft mit leeren Zeilen. Zieht man ein Zeichen auf ein anderes, das etwas damit zu tun hat, werden beide lebendig und bekommen ihre Farbe zurück: Das Messer teilt die Zwiebel, die Zwiebel bringt das Auge zum Weinen, die Hände kneten. Manches muss man danach noch antippen, manches öfter. Passt es, schreibt sich die Zeile ins Heft. Die Richtung ist gleich (Messer auf Zwiebel oder Zwiebel auf Messer), und wer sich irrt, bekommt nur eine trockene Bemerkung. Regeln: `zauberwand_spiel.dart`, Bild: `bild/zauberwand.dart` (die Zeichen aus `bilderschrift.dart` und dazu, was aus ihnen wird).

| Feld | Bedeutung |
| --- | --- |
| `zeichen` | vier bis zwanzig: `id`, `bild` (aus `Zauberbild.glyphen`), `reihe`, dazu `text` für eins, das zu nichts gut ist |
| `zeilen` | eine bis sechs: `bilder` (die kleinen Zeichen davor, mit Kommas), `text`, was es wirklich heißt, und `zeigt`, wie viele der kleinen Zeichen man vorher schon sieht (ohne: alle) |
| `regeln` | `was` auf `auf` ziehen, ohne `was` genügt Antippen. `wird`: was aus dem Ziel wird. `rest`: was von dem Gezogenen bleibt (`weg`: nichts, leer: alles). `mal`: wie oft, bis `zeile` im Heft steht. `malt`: diese Zeichen bekommen dann auch Farbe. `texte`: was einem beim ersten, zweiten, dritten Mal durch den Kopf geht |
| `stumm` | reihum, wenn zwei nichts miteinander zu tun haben |

Lebendige Bilder (`wird`): `zwiebel_klein`, `auge_weint`, `haende_mehl`, `haende_wasser`, `haende_beides`, `teig`, `ofen_brot`, `ofen_aus`, `ofen_sand`, `bluete`, `bein_tritt`, `korb_voll`, `korb_tanzt`, `schilf_hoch`, `topf_voll`, `sonne_weg`, `brot_krume`, `mund_kaut`, `tuer_auf`.

## `schlupfloch`: das Loch in der Vorschrift

Ein strenger Wachdienst, ein Buch voller Vorschriften und lauter Sachen, die nicht hereindürfen. Nimmt man ein Stück, schlägt der Wachdienst die Seite auf, die es verbietet, und unterstreicht den Satz mit Bleistift. Irgendwo steht aber ein Satz, der es doch durchlässt: Man blättert (Reiter antippen, wischen, oder mit dem Stück in der Hand kurz auf einem Reiter warten) und wirft es darauf. Die Wörter weichen ihm aus. Stimmt es, fällt es durch das Papier, lässt ein Loch in seiner eigenen Form zurück und landet im Koffer, und auf dem Anhänger steht, was es jetzt ist. Stimmt es nicht, prallt es ab. Regeln: `schlupfloch_spiel.dart`, Bild: `bild/schlupfloch.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer`, `band` | wer hinter dem Pult steht (ohne Person im Kapitel ein `aussehen`), und was auf dem Buch steht |
| `sachen` | zwei bis sechs: `id`, `bild` (Fundstück), `farbe`, `name`, `sagt` (der Einwand), `vorher` und `nachher` (auf dem Anhänger, höchstens zwei kurze Zeilen), `gut` (die Antwort, wenn es durch ist) |
| `seiten` | drei bis sieben Kapitel: `titel` (kurz, er steht auf dem Reiter) und `saetze`, zwei bis drei je Seite |
| `saetze` | `text`, dazu `gegen` (verbietet dieses Ding) oder `fuer` (lässt es durch). Die dünne Stelle steht zwischen zwei senkrechten Strichen: `Angehörige des Heeres` in `\|Angehörige des Heeres\| dürfen jederzeit herein.` Jedes Ding braucht genau einen Satz von beiden |
| `verboten`, `nein` | was die Person sagt, wenn man auf den verbietenden Satz wirft, und reihum bei allen anderen |

## `sprechstunde`: Karteikarten ohne Namen

Lauter Leute, denen angeblich nichts fehlt, und eine Kartei, auf der die Namen fehlen. Einer sitzt im Sessel, die anderen warten in der Reihe. Goldene Ringe zeigen, wo man etwas hören oder sehen kann: Man tippt sie an oder zieht Hörrohr und Lupe selbst dorthin. Das Hörrohr macht hörbar und sichtbar, was in Herz, Lunge und Bauch los ist, die Lupe zeigt Stirn, Augen, Ohr und Hand ganz groß. Unter jedem Kopf bleibt als kleines Bild stehen, was man dort schon gefunden hat. Dann blättert man in der Kartei und gibt die richtige Karte ab: mit dem Knopf, oder man zieht sie auf den Patienten. Untersuchen kostet nichts, nur falsche Karten zählen.

| Feld | Bedeutung |
| --- | --- |
| `patienten` | drei bis sechs: `wer` (eine Person des Kapitels), `name` (auf dem Messingschild), `sagt` (zur Begrüßung), `befunde`. Ohne Person im Kapitel ein `aussehen` |
| `tut` | womit er sich verrät: `schlaefe` (greift sich an den Kopf, sobald es still wird), `husten`, `bauch`, `gaehnt`, `zappelt`, `neigt` (hält den Kopf schräg), `lacht` |
| `befunde` | ein bis drei an verschiedenen Stellen: `wo`, `ist`, `text` |
| `wo` und `ist` | `herz` (`ok`, `leise`, `stolpert`, `galoppiert`, `walzer`, `huepft`), `lunge` (`ok`, `pfeift`, `regen`, `frosch`), `bauch` (`ok`, `knurrt`, `rennen`, `wecker`, `falter`), `stirn` (`ok`, `gewitter`), `augen` (`ok`, `muede`, `traenen`, `weit`), `ohr` (`rund`, `klein`, `spitz`, `kerbe`, `lang`, `perle`), `hand` (`ok`, `butter`, `tinte`, `erde`, `mehl`, `faden`), siehe `bild/befundbild.dart` |
| `kartei` | für jeden genau eine Karte: `text`, `wem` |

## `herauslocken`: alle auf die Straße holen

Eine kleine Straße voller geschlossener Türen. Hinter jedem Vorhang sieht man den Schatten von jemandem, der viel zu beschäftigt ist. Mit leeren Händen horcht man an der Tür. Dann nimmt man unten eine Karte, geht damit vor eine Tür und tut es wirklich: rufen und Drehorgel (gedrückt halten), klingeln, bellen und miauen (so oft antippen wie nötig), Duft (hin und her wedeln). Passt es, geht die Tür auf und jemand kommt heraus. Jeder Versuch kostet zwei bis drei Minuten auf der Turmuhr, Horchen kostet nichts. Ist die Zeit um, schlägt es, und man darf trotzdem weitermachen.

| Feld | Bedeutung |
| --- | --- |
| `mittel` | drei bis sechs Karten: `id`, `art` (`rufen`, `spielen`, `klingel`, `bellen`, `miau`, `duft`), `text` (steht auf der Karte und bei `rufen` in der Sprechblase), `wer` (wer ruft), `was` (bei `duft` ein Fundstück) |
| `tueren` | drei bis sechs, höchstens so viele wie Karten: `name` (am Schild), `tut` (Schatten am Fenster), `lockt` (welche Karte hilft), `lausch` (was man hört), `kommt`, `nein` (was die Person sagt) |
| `wer` oder `aussehen` | wer dort wohnt: eine Person des Kapitels oder ein eigenes Aussehen, für zwei Leute eine Liste. Ohne `wer` liest die Erzählstimme `kommt` und `nein` |
| `tut` | `backt`, `misst`, `schraubt`, `blaettert`, `schlaeft`, `schach`, `strickt`, `giesst`, `telefoniert`, `tanzt`, `geigt`, `isst` (`bild/fensterbild.dart`) |
| `von`, `bis` | die Uhr, zum Beispiel `17:40` und `18:00` |
| `wetter` | `schnee`: Es schneit |

## `dirigieren`: ein Chor, der nichts sagen darf

Fünf Herren haben versprochen, kein Wort zu sagen, und antworten mit Liedern. Oben hängt die Frage auf einem Papierstreifen, darunter stehen sie an der Reling. Man legt ein Notenblatt aufs Pult und führt den Taktstock von Punkt zu Punkt (Zweier-, Dreier-, Vierertakt). Sie summen vierstimmig und so schnell, wie man dirigiert, und im Nebel über dem See erscheint als Schattenbild, wovon das Lied erzählt. Nach der halben Strophe eines falschen Lieds winken sie ab. Kommt jemand mit einer Laterne vorbei, muss der Taktstock ruhen.

| Feld | Bedeutung |
| --- | --- |
| `fragen` | zwei bis sechs: `lied`, `text` (die Frage), `gut` (was man sieht, wenn das Lied passt) |
| `lieder` | alle Blätter in der Mappe, höchstens sechs: `lied`, `titel`. Es dürfen mehr sein als Fragen |
| `wer` oder `aussehen` | wer in der Mitte steht und spricht: eine Person des Kapitels oder ein eigenes Aussehen |
| `falsch`, `ertappt`, `schnell` | was diese Person zum falschen Lied sagt, wenn die Laterne sie erwischt und wenn es zu schnell geht |
| `stumm` | `true`: Die Titel fehlen, bis man ein Lied gehört hat |
| `licht` | ab welcher Frage eine Laterne kommt (von 0 an gezählt, sonst 1) |

Lieder (`lib/handgriffe/chorlieder.dart`, Bilder in `bild/nebelbild.dart`): `sternlein`, `koenigskinder`, `uebernsee`, `laterne`, `gedanken`, `haenschen`, `jakob`, `fuchs`, `kuckuck`, `mond`, `tannenbaum`, `summ`, `abend`. Die Töne sind gesummte Einzeltöne (`taste_summen_…`).

## `nachstellen`: falsche Geständnisse nachspielen

Oben ein aufgeschnittener Schlafwagen: drei schlafen, daneben sitzt ein Kissen mit Hut unter dem Gepäcknetz. Unten führt vor, wer gesteht. Man hält gedrückt (je länger, desto kräftiger), lässt los und sieht zu, wer aufwacht und was herunterfällt. Bei `uhr` und `kisten` hält man, bis die Szene zu Ende ist. Wer widerlegt ist, bekommt den Grund mit Rotstift quer darüber. Die Reihenfolge ist frei.

| Feld | Bedeutung |
| --- | --- |
| `gestaendnisse` | zwei bis sechs: `art`, `name` (auf dem Zettel), `sagt` (beim Aussuchen), `leise` und `laut` (nach einem sachten, einem kräftigen Versuch), `grund` (Rotstift), `ende` (was die Person dazu sagt) |
| `wer` oder `aussehen` | wer gesteht: eine Person des Kapitels oder ein eigenes Aussehen |
| `art` | nie: `gong`, `schnarchen`, `schreien`, `niesen`, `pusten`. So geht es wirklich: `ball` (nicht zu fest), `angel`, `teppich`. Zur falschen Zeit: `uhr` (`um`, dazu `mit` oder `mit_aussehen`), `kisten` (`um`, `zahl`) |
| `ding` | was im Netz liegt, ein Schlüssel aus den Fundstücken (sonst ein Koffer) |

## `zustellen`: ein Morgen als Briefträger

Man steht vor einer Tür, in der Tasche liegt ein Brief, und unten stehen Stempel mit Bildern statt Wörtern. Man zieht an der Klingel und sieht zu, was geschieht: Der Brief kommt dreimal wieder heraus, jemand dreht die leeren Taschen um, hinter der Tür ist nur noch ein Nagel in der Wand. Dann zieht (oder tippt) man den Stempel auf den Brief, der genau das sagt. Der richtige bekommt sein Wort auf den Griff, der falsche verblasst wieder. Am Ende kann ein fremder Brief kommen (`frage`): Vor welcher Tür hat der gelegen?

| Feld | Bedeutung |
| --- | --- |
| `tueren` | zwei bis sieben: `was`, `name` (Anschrift), `klingelt` (beim Klingeln), `danach` (nach dem richtigen Stempel) |
| `stempel` | zu jeder Tür einer, gern ein paar mehr: `was`, `wort` (was er heißt), `falsch` (wenn er nicht passt) |
| `was` | `umzug`, `zurueck`, `trauer`, `porto`, `hund`, `reise`, `verwischt`, `schlaf`. Bild, Farbe und Auftritt gehören dazu (`Vorfall`) |
| `frage` | `was`, `zahl` (so viele halbe Umschläge), `text`, `nein` |
| `wer` | wer das alles erzählt |

## `kerzen`: die Zeit läuft rückwärts

Auf dem Tisch brennen zwei bis fünf Kerzen mit Kerben, ganz links steht eine neue zum Vergleichen. Dreht man die Zeiger der Taschenuhr zurück (am Zifferblatt, oder den linken Knopf halten, antippen sind fünf Minuten), wachsen die Kerzen wieder. Ist eine so lang wie eine neue, wurde sie in diesem Augenblick angezündet: antippen löscht sie, und die Uhrzeit hängt daran. Zu früh oder zu spät brennt sie weiter. Weil die Leuchter verschieden hoch sind, muss man die Abschnitte zählen. Mit `strom` geht unterwegs das Licht an, denn da war noch kein Stromausfall. Sind alle ganz, läuft der Abend in fünf Sekunden noch einmal richtig herum.

| Feld | Bedeutung |
| --- | --- |
| `jetzt` | wie spät es ist, zum Beispiel `1:30` |
| `kerbe`, `kerben` | wie viele Minuten eine Kerbe brennt (sonst 60) und wie viele Abschnitte eine neue Kerze hat (sonst 6) |
| `strom`, `gewitter` | wann der Strom ausfiel, und ob es dabei blitzt |
| `kerzen` | `um` (wann angezündet), `name` (Schild), `zeit` (in Worten), `danach` (was man dabei merkt), `halter`: `leuchter`, `tasse`, `griff`, `laterne`, `teller` |

## `stricken`: ein Schal als Tagebuch

Links liegt ein Schal, unten die ältesten Maschen, oben an der Nadel die letzten. Rechts liegen Karten mit Stunden, die oberste ist dran (antippen legt sie unter den Stapel). Zu jeder Stunde strickt man das Stück nach, das dabei entstanden sein muss. Hält man ein Knäuel fest, klappern die Nadeln von selbst. Die Hand führt den Faden: nah an den Nadeln wird es locker, weit weg fest. Kurz loslassen und wieder zugreifen lässt eine Masche fallen, ganz loslassen beendet das Stück. Dann fliegt es an seinen Platz im Schal oder wird aufgeribbelt. Ein Stück im Schal nennt beim Antippen, wie es aussieht.

| Feld | Bedeutung |
| --- | --- |
| `garne` | `id`, `farbe` (sechs Ziffern), je eins ein Knäuel |
| `stuecke` | zwei bis sechs, das älteste zuerst: `garn`, `art`, `stunde` (steht auf der Karte), `name` (wie es aussieht), `danach` (was man dann sieht) |
| `art` | `locker`, `fest` (ab zwei Reihen), `gefallen` (eine Masche verloren), `gleich` (elf Reihen ohne Wackeln), `halb` (nicht einmal eine Reihe, nur ganz am Ende) |

## `doppelsinn`: Alle hören es, nur einer versteht es

Zwei Leute hören dieselbe Durchsage. Auf dem gelben Zettel steht, was beim ersten ankommen soll, ohne dass der zweite es merkt. Unten (quer daneben) liegen Zettel mit Sätzen. Einen davon zieht man ans Mikrofon oder tippt ihn an. Dann heben beide den Kopf, und über jedem geht eine Gedankenblase auf: Man sieht, woran er dabei denkt. Ein Satz, der die Sache verrät, lässt den zweiten mitschreiben. Bei einem sinnlosen denken beide an dasselbe Falsche.

| Feld | Bedeutung |
| --- | --- |
| `freund`, `fremd` | wer verstehen soll und wer nicht (Personen des Kapitels), sonst `freund_aussehen`, `fremd_aussehen`; dazu `…_name` und `…_ort`: `boot`, `amt`, `kammer`, `stube` |
| `botschaften` | `id`, `text`, in der Reihenfolge, in der sie drankommen |
| `saetze` | höchstens neun: `text`, `folge` (was dabei herauskommt), `freund`, `fremd` (woran die beiden denken: ein Fundstück oder `flut`, `boot`, `rueckwaerts`, `herz`, `sechs`, `wolke`), `fuer` (die Botschaft) oder `art`: `klar` (verrät alles), `wirr` (versteht niemand) |
| `stimme` | wer die Sätze spricht |
| `anfang` | was zuerst dasteht |

## `zuzweit`: Lauter Leute, die sich nicht trauen

Ein Fest mit vier bis zwölf Gästen. Wen man antippt, von dem erfährt man etwas, und danach macht er seine Marotte immer wieder vor. Zieht man jemanden zu jemand anderem, stehen die beiden erst verlegen da. Gehören sie zusammen, lachen sie, bleiben im warmen Licht beieinander, und an der Lichterkette gehen Birnen an. Sonst sehen sie aneinander vorbei, und jeder geht zurück an seinen Platz.

| Feld | Bedeutung |
| --- | --- |
| `gaeste` | vier bis zwölf, gerade Zahl, in der Reihenfolge, in der sie stehen: `id` (Person des Kapitels, sonst mit `aussehen`), `name`, `text`, `geste` (siehe `pantomime`), `falsch` (freiwillig, was bei den Falschen geschieht) |
| `paare` | `a`, `b`, `text` (was geschieht, wenn sie sich finden) |
| `ort` | `terrasse` (Winternacht, Stadt im Tal), `saal`, `garten` |
| `daneben` | Sätze für alle, die nicht zusammenpassen, der Reihe nach |
| `anfang` | was zuerst dasteht |

## `ausprobieren`: Wozu war das gut?

Oben eine kleine Notlage, unten alte Dinge ohne Namen. Man zieht eins davon ins Bild. Passt es, benutzt man es auch: die Tasse zum Mund heben, den Docht schnippen, den Pilz in den Socken schieben, die Zange zudrücken, den Fuß herausziehen, ins Rohr horchen, kratzen, knacken. Passt es nicht, gibt es zwei Sekunden Unfug mit eigenem Satz, danach liegt es wieder da. Wer etwas richtig benutzt hat, sieht seinen Namen auf einem Zettel. Antippen sagt, wie ein Ding aussieht.

| Feld | Bedeutung |
| --- | --- |
| `faelle` | zwei bis acht, der Reihe nach: `id`, `text` (was los ist), `gut` (wofür es ist), `falsch` (Sätze je Ding). Erlaubt: `tee`, `kerze`, `socke`, `handschuh`, `stiefel`, `ohr`, `ruecken`, `nuss` |
| `dinge` | mindestens so viele, höchstens acht: `id`, `name`, `text`, `falsch`. Dazu gehören in derselben Reihenfolge `tasse`, `dochtschere`, `pilz`, `weiter`, `knecht`, `rohr`, `kratzer`, `knacker` |
| `anfang` | was zuerst dasteht |

## `treppenhaus`: Ohr an die Tür

Vier bis sechs Wohnungstüren, unten auf der Stufe liegen Sachen, die jemand vermisst. Wer oben an einer Tür gedrückt hält, hört, was drinnen los ist, und hinter dem Milchglas wippt ein Schatten im Takt. Weiter unten geht die Klappe vom Briefschlitz auf. Angetippt gehen beide ein Weilchen von selbst. Zieht man etwas an eine Tür, wird geklopft: Eine Hand nimmt es und hängt es an die Tür, oder es fliegt wieder hinaus. Jede falsche Antwort verrät dabei etwas. Regeln: `treppenhaus_spiel.dart`, Bild: `bild/treppenhaus.dart`.

| Feld | Bedeutung |
| --- | --- |
| `tueren` | vier bis sechs: `name` (Schild), `farbe`, `kopf` (`dutt`, `locken`, `muetze`, `hut`, `zopf`, `kind`, `glatze`), `deko` (Fundstück neben der Tür), `klang` (Geräusche mit Komma, Zahlen sind Klaviertöne, `_` ist eine Pause), `hoert`, `drin` (Fundstück hinter dem Schlitz), `sieht`, `gut`, `falsch` |
| `dinge` | zwei bis sechs, an jede Tür höchstens eins: `wem`, `text`, dazu `bild` (Fundstück) oder `papier` (`lineal`, `noten`, `rezept`, `glatt`) mit `tinte` und `zeile`, dem halben Satz darauf |
| `anfang` | was zuerst dasteht |

## `regiebuch`: Zeichen im Souffleurbuch

Oben ein kleines Theater mit Pappfiguren, darunter die Buchseite, davor fünf Dinge. Eine Zeile wird gespielt, dann steht am Rand ein Zeichen, und die Figur schaut herunter. Was es bedeutet, findet man heraus, indem man es tut: den Blasebalg halten, bis er voll ist, und loslassen (`luft`), die Sanduhr umdrehen und die Hände still halten (`warten`), den Trichter ans Ohr ziehen (`fluestern`), das Seil herunterziehen (`vorhang`), das Kissen schütteln (`schnee`). Falsch ist nicht schlimm, nur komisch. Jedes Zeichen kommt später wieder, dann muss man es noch wissen. Wer eins vergisst, sieht es danach an seinem Ding stehen. Regeln: `regiebuch_spiel.dart`, Bild: `bild/regiebuch.dart`.

| Feld | Bedeutung |
| --- | --- |
| `zeichen` | `id`, `tat` (jede nur einmal), `form` (sonst die `id`: `bogen`, `punkte`, `kringel`, `dach`, `sterne`, `welle`, `kreuz`, `pfeil`), `text`, was man darüber weiß, `gut`, was es heißt |
| `zeilen` | `text`, `zeichen`, `rolle` (`dame`, `graf`, `holle`, `komiker`), `bild` (`saal`, `schloss`, `wald`, `winter`), `wort`, das vorgesagt wird |
| `falsch` | je `tat` ein Satz, wenn sie nicht passt |
| `stimme`, `tempo` | wer die Zeilen spricht, und wie lange ein Buchstabe dauert |
| `merken` | gelernte Zeichen stehen gleich an ihrem Ding |

## `tischrunde`: halbe Sätze im Kreis

Rund um einen langen Tisch liegt auf jedem Platz ein Blatt mit zwei Zeilen: Oben hört der Satz vom Nachbarn auf, unten fängt der nächste an. Man legt ein Blatt aus der Hand neben das letzte und liest mit dem Finger hinüber, von links unten nach rechts oben. Dabei leuchten die Wörter auf und werden vorgelesen, auch wenn es Unsinn ist. Passt es, rückt alles um einen Stuhl weiter, und ein Faden wächst um den Tisch. Tauschen kostet nichts, nur falsch gelesen zählt. Antippen liest von selbst vor. Regeln: `tischrunde_spiel.dart`, Bild: `bild/tischrunde.dart`.

| Feld | Bedeutung |
| --- | --- |
| `blaetter` | vier bis neun, schon in der richtigen Reihenfolge: `id`, `oben`, `unten`, `gut`, wenn es liegt. Fehlt `oben` oder `unten`, ist der Rand umgeknickt. `zu`: liegt mit der Schrift nach unten. Haben das letzte `unten` und das erste `oben` einen Text, liest man am Ende auch noch von dort nach dort |
| `liegt` | so viele liegen von Anfang an (sonst eins) |
| `stapel` | Reihenfolge in der Hand, Kennungen mit Komma |
| `anfang`, `falsch` | was zuerst dasteht, und was kommt, wenn der Satz nicht stimmt |

## `anschrauben`: Schilder für ein Schaltpult

Ein altes Telefonpult, an dem die Namensschilder fehlen. Man tippt eine Leitung an und sieht ihren Stecker aus der Nähe: Was klebt daran, wer hat ihn so benutzt? Noch einmal getippt oder zur Buchse gezogen, steckt er, und man hört hinein. Dann nimmt man ein Schild vom Tablett, hält es an die Leitung und dreht seine beiden Schrauben fest, mit Gedrückthalten oder mit dem Finger im Kreis. Erst wenn beide sitzen, zeigt sich, ob es stimmt: Das Lämpchen bleibt an, oder das Schild fällt wieder ab. Lockere Schilder kann man abnehmen und tauschen. Eine Leitung ohne Schild blinkt am Ende. Regeln: `anschrauben_spiel.dart`, Bild: `bild/anschrauben.dart`.

| Feld | Bedeutung |
| --- | --- |
| `orte` | drei bis sechs Leitungen: `id`, `spur` (was am Stecker zu sehen ist: `lineal`, `vogel`, `lavendel`, `watte`, `handschuh`, `kruemel`, `tinte`, `schleife`, `pflaster`, `wolle`, `farbe`, `katze`, `knoten`, `mehl`, `noten`, sonst nagelneu mit frischem Holzstaub), `text` dazu, `hoert` und `klang` (Geräusche mit Komma) beim Einstecken |
| `schilder` | zwei bis sechs: `id`, `name`, `ort` (Kennung der Leitung, ohne gehört es nirgends hin), `text`, wenn man es nimmt, `gut`, wenn es fest ist |
| `anfang`, `falsch` | was zuerst dasteht, und was kommt, wenn ein Schild wieder abfällt |

## `papagei`: Stimmen aus einem Vogel

Ein Papagei macht mehrere Leute durcheinander nach. Man zieht ihm ein Stück Zucker aus der Schale zum Schnabel, dann redet er: Jedes Wort ist eine Feder, jede Stimme hat ihre eigene Farbe, ihr eigenes Muster und ihre eigene Tonlage. Man fängt die Wörter in der richtigen Reihenfolge, in der Luft oder auf der Theke, sie hängen dann an der Schnur ihrer Stimme. Ist der Satz fertig, nimmt man seine Federn und steckt sie zu dem Ding, das dem Menschen gehört. Was der Vogel von sich aus sagt, kommt auf grauen Federn. Nichts läuft davon, liegen gebliebene Federn warten. Regeln: `papagei_spiel.dart`, Bild: `bild/papagei.dart`.

| Feld | Bedeutung |
| --- | --- |
| `stimmen` | zwei bis sechs: `id`, `satz` (mit Anführungszeichen, höchstens fünf Wörter), `ding` (ein Fundstück), `name` (Schild am Ding), `text` beim Antippen, `gut`, wenn beides beisammen ist, `farbe` (sonst von selbst) |
| `runden` | wer zusammen redet: `stimmen` (eine bis drei Kennungen, bei dreien nur kurze Sätze) und `eigen`, Wörter mit Leerzeichen dazwischen. Zusammen höchstens fünfzehn Wörter |
| `anfang`, `falsch` | was zuerst dasteht, und was kommt, wenn die Stimme nicht zum Ding gehört |

## `fleckenprobe`: denselben Fleck noch einmal machen

Oben liegt, worauf der Fleck ist, darunter eine frische Serviette. Man nimmt etwas aus dem Regal und kleckert selbst: Tippen tropft, Wischen reibt ein, Festhalten drückt auf. Liegt genug darauf und ist einen Augenblick Ruhe, fährt die Lupe vom Fund zur eigenen Probe. Stimmt nur das Zeug oder nur die Art, sagt das Spiel, was von beidem falsch ist, und es gibt eine frische Serviette. Ein Fleck kann auch aus zweien bestehen. Regeln: `fleckenprobe_spiel.dart`, Bild: `bild/fleckenprobe.dart`.

| Feld | Bedeutung |
| --- | --- |
| `zeug` | zwei bis sechs: `id`, `name`, `bild` (`kerze`, `dose`, `glas`, `flasche`, `tube`, `tasse`, `stift`, `riegel`), `farbe` (`#B23A2E`), `sorte` (`wachs`, `creme`, `saft`, `klebrig`, so sieht der Fleck aus), `text` beim ersten Nehmen |
| `flecken` | einer bis vier: `id`, `name`, `grund` (`leinen`, `leder`, `holz`, `papier`, `wolle`, `kariert`, `handschuh`), `teile` (`kerze:getropft`, auch `gerieben` und `gedrueckt`), `text`, wenn er geklärt ist |
| `anfang` | was zuerst dasteht |

## `gegenton`

Zwei Tonspuren desselben Abends stehen einander an einer Linie gegenüber: oben, was man gehört hat, unten, was vom Band kam. Die untere lässt sich verschieben (ziehen oder mit den Pfeilen) und lauter oder leiser stellen. Liegt sie richtig, löscht sich aus, was in beiden steckt, und auf der dritten Linie bleibt stehen, was wirklich passiert ist. Das tippt man an. Der runde Knopf spielt ab, was gerade noch übrig ist.

| Feld | Bedeutung |
| --- | --- |
| `laute` | Liste: `id`, `kurz` (Schildchen, höchstens 13 Zeichen), `text` (beim Antippen), `form`, `um` und `lang` (Hundertstel des Streifens), `stark` (0 bis 1), `klang`, `band: true`, wenn es vom Gerät kam, `ruf` und `wer`, wenn jemand ruft |
| `versatz` | wie weit die untere Spur am Anfang daneben liegt, in Hundertsteln |
| `laut`, `lautstart` | wie laut sie sein muss und wie laut sie am Anfang ist (0.3 bis 1.8). Beide gleich: Der Regler wird nicht gebraucht |
| `magnet` | ab wann sie einrastet (1.4), nie unter 1, sonst springen die Pfeile darüber |
| `oben`, `unten` | andere Beschriftungen, zum Beispiel `WAS IM RADIO LIEF` |
| `anfang` | was zuerst dasteht |

Formen stehen in `tonhuellen` in `gegenton_spiel.dart`: `wind`, `knall`, `klimpern`, `ruf`, `bellen`, `dumpf`, `rasseln`, `quietschen`, `schrei`, `glocke`, `klatschen`. Schön ist ein echtes Geräusch, das genau unter einem vom Band liegt: Man sieht es erst, wenn das andere weg ist.

## `klappbuch`: Gesicht, Kostüm und Beine

Ein Buch mit Spirale, jede Seite ist in drei Streifen geschnitten: oben ein ausgeschnittenes Foto, in der Mitte ein Kostüm, unten die Beine und was jemand tut, beides mit Filzstift gemalt.
Man zieht jeden Streifen für sich zur Seite (oder tippt: rechts vor, links am Rand zurück) und klammert fest, was zusammengehört. Stimmen alle drei, springt die Figur ausgeschnitten auf das Regal, sonst sagt die Klammer, ob schon zwei passen.
Am Ende geht ein Vorhang auf, und alle verbeugen sich. Regeln: `klappbuch_spiel.dart`, Buch: `bild/klappbuch.dart`, Kostüme und Beine: `bild/klappkostueme.dart` (dreizehn und dreizehn, an Hals und Hüfte gleich breit, also passt jedes an jedes).
Die Gesichter sind die Bildnisse der Personen aus dem Kapitel.

| Feld | Bedeutung |
| --- | --- |
| `figuren` | zwei bis acht: `id`, `kopf` (wessen Gesicht, sonst `id`) oder `look`, `kleid`, `beine`, die Zeilen `name` und `dazu`, `als` und `alsdazu`, `tut` und `tutdazu`, `text` (wenn alles beisammen ist), `wer` (wer das sagt) |
| `irrt` | ein Satz für genau eine falsche Mischung: `kopf`, `kleid`, `beine` (Kennungen von Figuren, was fehlt, ist egal), `text`, `wer` |
| `anfang` | was zu Beginn dasteht |

## `entlasten`: jemanden wörtlich entlasten

Auf einer Serviette ist mit dem Kugelschreiber eine Waage gemalt. Links liegt auf eisernen Gewichten, was gegen jemanden spricht, rechts hängt dieser Jemand in der Luft und hält sich fest.
Darunter (quer: daneben) liegt, was dagegen spricht. Zieht man es auf den richtigen Verdacht, wird aus dem Gewicht Papier, ein Ballon trägt es fort, und die rechte Schale sinkt ein Stück. Was nur nett ist, wiegt nichts.
Liegt links nichts mehr, steht der Name da, und man streicht ihn mit dem Stift durch. Darunter schreibt sich, was übrig bleibt. Wer lieber tippt, tippt erst das eine und dann das andere an.
Regeln und Schwingen der Waage: `entlasten_spiel.dart`, Bilder: `bild/entlasten.dart` (auch die Figuren), die Sachen: `bild/fundstuecke_verdacht.dart`.

| Feld | Bedeutung |
| --- | --- |
| `name`, `figur` | wer in der Luft hängt, und wie er aussieht: `mann`, `frau`, `katze`, `hund`, `papagei` |
| `lasten` | ein bis sechs: `id`, `was` (ein Fundstück), `name` (ein Wort, steht auf dem Gewicht), `text` (der Verdacht), `leicht` (was dasteht, wenn er weg ist), `wer` (wer das sagt) |
| `gegen` | höchstens acht: `was`, `name`, `text`, `gegen` (Kennung des Verdachts), ohne `gegen` ist es nur nett, dann steht `falsch` da |
| `rest` | die Zeilen, die am Ende übrig bleiben (`text`) |
| `wackelt` | was jemand sagt, wenn man danebenliegt oder ihn anstupst (`text`, `wer`) |
| `anfang` | was zu Beginn dasteht |

## `tastenplan`: ein Haus liegt auf einer Tastatur

Auf dem Klavierdeckel liegt ein Grundriss mit Berg und Tal, darunter genauso breit zwei Oktaven. Die Farbe der Taste sagt, auf welcher Seite des Hauses man ist, ihr Platz, wie weit links.
Erst spielt jemand einen Ton, die Taste leuchtet auf, und man tippt das Zimmer an, das er meint. Danach geht ein Hut durch das Haus, und man schlägt selbst die Taste an, bevor das echte Klavier denselben Ton spielt.
Jedes Zimmer hat mehrere Tasten, jede davon gilt. Wer zu spät ist, bekommt das Zimmer am Ende noch einmal, höchstens dreimal. Falsche Zimmer und Tasten strichelt der Bleistift, damit man sieht, was man gemeint hätte.
Regeln: `tastenplan_spiel.dart`, Bilder: `bild/tastenplan.dart` (auch die Möbel von oben).

| Feld | Bedeutung |
| --- | --- |
| `raeume` | je Seite ein bis fünf, von links nach rechts: `id`, `name` (kurz, steht auf dem Plan), `seite` (`berg` oder `tal`), `b` (Breite, zählt nur im Vergleich), `bild` (`bett`, `schreibtisch`, `klavier`, `palme`, `kessel`, `tassen`, `pforte`, `bank`, `buecher`, `wanne`, `tisch`, `sessel`, `herd`, `treppe`, `kiste`), `text` (wenn man es zu seinem Ton gefunden hat) |
| `hoert` | die Zimmer, deren Ton man hört, mit Komma ohne Leerzeichen. Fehlt es, beginnt gleich der zweite Teil |
| `runde` | wohin der Hut geht: `raum`, `text` (wenn der Ton kommt) |
| `berg`, `spiegel` | `schwarz`: die schwarzen Tasten sind die Bergseite. `true`: links auf den Tasten ist rechts im Haus. Beides steht von selbst am Rand des Plans |
| `rand` | noch eine Zeile am Rand |
| `eile` | so viele Sekunden wartet das Klavier. Ohne wartet es, bis man die Taste hat. Wer mit den Pfeiltasten spielt, hat mehr Zeit |
| `figur` | `katze`: statt des Hutes geht eine Katze |
| `anfang`, `dann` | was zu Beginn der beiden Teile dasteht |

## `radiobau`: aus vier Sachen wird ein Radio

Auf der Decke liegt ein Brett mit vier Plätzen (Antenne, Detektor, Strom, Lautsprecher), daneben liegen vier bis acht Dinge, die kein Radio sind. Drei Schritte:
Erst zieht man jedes Ding dorthin, wo es etwas taugt. Dann verbindet man die Schrauben mit blankem Draht, so wie es auf dem Plan steht. Der Draht folgt dem Finger um die Teile herum,
zwei Drähte dürfen sich nie berühren, und an der Batterie zählen Plus und Minus. Wer lieber tippt, tippt zwei Schrauben an, und der Draht sucht sich seinen Weg. Ein Tipp auf einen Draht nimmt ihn ab.
Zuletzt schiebt man die Nadel über den Kristall, bis das Rauschen zur Stimme wird, und hält sie dort ruhig. Die Linie über dem Kristall zeigt dasselbe wie der Ton: kraus ist Rauschen, golden ist richtig.
Regeln und Wegsuche: `radiobau_spiel.dart`, Bilder: `bild/radiobau.dart`, die Sachen: `bild/fundstuecke_basteln.dart`.

| Feld | Bedeutung |
| --- | --- |
| `teile` | vier bis acht: `was` (ein Fundstück), `platz` (`antenne`, `detektor`, `strom`, `lautsprecher`; ohne taugt es zu nichts), `name`, `text` (wenn es sitzt), `falsch` (wenn es falsch liegt), `wer` (wer beides sagt) |
| `plaetze` | die vier Plätze: oben links, oben rechts, unten links, unten rechts, mit Komma ohne Leerzeichen. Liegen Nachbarn auf dem Plan über Kreuz, muss ein Draht außen herum. Lösbar ist jede Anordnung |
| `plus` | an welcher Seite der Batterie das Plus ist, `links` oder `rechts` |
| `flecken` | bis zu fünf Stellen auf dem Kristall, genau eine mit `richtig`: `klang` (eine Schleife `quelle_…`), `hoehe`, `text`, `wer` |
| `saat` | wo die Stellen liegen |
| `zittern`, `wackelt` | wie oft die Nadel vor Freude wegrutscht, und wer dabei was sagt (`text`, `wer`) |
| `anfang`, `strom`, `stromwer` | was zuerst dasteht, und was jemand sagt, wenn der letzte Draht sitzt |

## `kopfhoerer`: wo hängt das Mikrofon?

Ein Mischpult mit bis zu sechs Reglern, deren Schilder abgefallen sind, und bis zu acht lebendige Bilder von Orten. Man zieht den Stecker des Kopfhörers in eine Buchse (oder
tippt sie an) und hört hinein: Schleife und einzelne Geräusche des Ortes, im selben Takt zuckt die Nadel, und im selben Takt rührt sich das richtige Bild. Wer ohne Ton spielt,
vergleicht Nadel und Bild. Nach knapp drei Sekunden steht auch da, was man hört. Dann zieht man das Kreppband des Ortes an den Regler oder tippt das Bild an.
Knistert es, dreht man den Stecker in der Buchse, bis es klar wird. Ist fast nichts zu hören, dreht man am runden Knopf lauter (zu laut geht auch).
Regeln und Takte: `kopfhoerer_spiel.dart`, Pult: `bild/kopfhoerer.dart`, Orte: `bild/kopfhoerer_orte.dart`.

| Feld | Bedeutung |
| --- | --- |
| `regler` | zwei bis sechs, von links nach rechts: `nr` (die Zahl auf dem Blech), `ort`, `name` (auf dem Schild), `text` (was man hört), `dazu` und `wer` (was jemand sagt, wenn das Schild klebt), `wackelt` (Wackelkontakt), `leise` (erst aufdrehen) |
| `ort` | `foyer`, `studio`, `bergstation`, `telefon`, `kabine`, `kueche`, `uhren`, `gans`, `regen`, `schmiede`, `naehstube`, `schlafzimmer`; jeder nur einmal |
| `leer` | Orte ohne Mikrofon: `ort`, `name` |
| `bilder` | die Reihenfolge der Bilder, Orte mit Komma ohne Leerzeichen |
| `anfang`, `ganz` | was zuerst und was zum Schluss dasteht |

## `schluesselbund`: welcher Schlüssel passt?

Ein großer Ring mit bis zu neun Schlüsseln und bis zu vier Schlösser. Auf dem Blech jedes Schlosses sind Rillen: Dort sitzt innen ein Ring, und genau dort braucht der Bart eine
Lücke. Bart und Blech haben dasselbe Maß, man hält den Schlüssel also einfach davor. Steht im Loch ein Stift, muss er hohl sein, für einen Schlitz flach (dann zählen die
eingeschlagenen Punkte). Man zieht ihn hinein (oder tippt erst den Schlüssel an, dann das Schloss) und dreht ihn mit dem Finger rechts herum. Der falsche stößt an, leuchtet dort,
wo es klemmt, und springt zurück an den Ring. Manche Schlösser drehen sich schwer, manche fast von selbst.
Regeln: `schluesselbund_spiel.dart`, Bild: `bild/schluesselbund.dart`.

| Feld | Bedeutung |
| --- | --- |
| `schloesser` | ein bis vier: `ort` (`tor`, `tuer`, `vitrine`, `kasten`, `truhe`, `schrank`, `tagebuch`, `garten`), `name` (auf dem Schild), `stoff`, `stiel`, `bart`, `gang` (`schwer`, `glatt`, `leise`), `text` (beim Antippen), `auf` (wenn es offen ist) |
| `schluessel` | bis neun, von links nach rechts: `griff` (`ring`, `herz`, `klee`, `oval`, `raute`, `brezel`, `krone`, `scheibe`), `stoff`, `stiel`, `bart`, `lang` (10 bis 26), `blank` (der Bart glänzt), `text` (in der Hand) |
| `stoff` | `rost`, `eisen`, `messing`, `kupfer`, `silber`, `grau` |
| `stiel` | `voll`, `hohl` oder `flach` |
| `bart` | bis vier Stellen von innen nach außen, `1` ist Metall, `0` eine Lücke oder im Schloss ein Ring. Zu jedem Schloss muss genau ein Schlüssel passen |
| `anfang`, `ganz` | was zuerst und was zum Schluss dasteht |

## `hausstrom`: welche Sicherung gehört wozu?

Ein aufgeschnittenes Haus, in dem alles läuft, und darunter ein Kasten mit Sicherungen aus Porzellan. Neben jeder klebt ein Zettel mit einem Rätsel. Die Schilder hängen noch in
den Zimmern: Man rät, zieht ein Schild an seine Sicherung (oder tippt erst das Zimmer an, dann die Zeile) und dreht die Sicherung mit dem Finger links herum heraus. Halb lose
flackert es, draußen wird es im Haus irgendwo dunkel und still. War es das richtige Zimmer, bleibt das Schild, sonst fliegt es zurück. Die Sicherung geht nach einem Moment von
selbst wieder hinein. Zum Schluss bleibt auf Wunsch eine draußen. Ohne Schild nachsehen geht auch, kostet aber nach dem ersten Mal einen Stern.
Regeln: `hausstrom_spiel.dart`, Bild: `bild/hausstrom.dart`, die Geräte: `bild/stromgeraete.dart`.

| Feld | Bedeutung |
| --- | --- |
| `leitungen` | zwei bis sechs, von oben nach unten: `geraet` (siehe unten), `name` (auf dem Schild), `zettel` (das Rätsel), `aus` (was man sieht, wenn die Sicherung draußen ist) |
| `haus` | in welchem Zimmer was steht, von links oben nach rechts unten, mit Kommas. Bei fünf Geräten liegen oben zwei Zimmer. Ohne das Feld wird gemischt |
| `zuletzt`, `frage` | das Gerät, das am Ende ohne Strom bleiben soll, und der Satz dazu |
| `anfang`, `falsch`, `ganz` | was zuerst dasteht, wenn am Ende die falsche herauskommt, und zum Schluss |

Geräte: `kuehlschrank`, `fahrstuhl`, `laterne`, `heizkessel`, `klingel`, `radio`, `waschmaschine`, `ventilator`, `aquarium`, `eisenbahn`, `fernseher`, `baum`. Ein neues ist ein Wort in
`Stromgeraet` (mit dem Dauerton, den man hört) und ein Zimmer in `stromzimmer`: `fest` ist, was sich nie bewegt, `lebt`, was leuchtet und läuft, und was es tut, wenn es aus ist.

## `zeichensprache`: reden ohne Ton

Jemand zeigt ein Wort mit den Händen, immer wieder. In einer Scheibe sieht man sich selbst, daneben hängen Karten mit Handformen. Man zieht eine Hand aus ihrer Karte auf
das Spiegelbild, dorthin, wo sie hingehört, und macht die Bewegung nach: zweimal antippen (der Schnabel geht zu), davonhüpfen, stillhalten, wackeln, wegziehen, hochziehen
oder im Kreis führen. Manche Wörter brauchen beide Hände. Drei Stempel auf dem Block zeigen, was schon stimmt: Finger, Stelle, Bewegung. Hat man alle Wörter gelernt, steht
ein ganzer Satz auf dem Block, und den sagt man aus dem Gedächtnis. Ob links oder rechts, ist gleich. Wer die Figur antippt, sieht das Wort noch einmal.
`ort: palazzo` ist ein Spiegel im Goldrahmen vor Damast, mit Dreispitz statt Schirmmütze. Regeln: `zeichensprache_spiel.dart`, Bild: `bild/zeichensprache.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer es vormacht |
| `zeichen` | ein bis sieben Wörter in der Reihenfolge, in der man sie lernt: `id` (siehe unten), `name` (steht dann auf dem Block), `text` (wenn man es nachgemacht hat), `da` (wenn man es am Ende selbst sagt) |
| `satz` | was man am Ende sagt, mit Kommas: `"vogel,springt,still"`. Ein Wort darf öfter vorkommen. Ohne das Feld: alle der Reihe nach |
| `ort` | `freibad` (Wiese, die Scheibe gehört zum Kiosk), `studio` oder `zimmer` |
| `formen` | welche Handformen auf den Karten sind, mit Kommas. Sonst alle, die man braucht, und so viele dazu, dass es sechs sind |
| `anfang`, `danach`, `falsch`, `ganz` | was zuerst dasteht, wenn alle gelernt sind, eine Liste von Antworten auf Zeichen, die es nicht gibt, und zum Schluss |

Zeichen: `vogel`, `springt`, `still`, `beifall`, `danke`, `telefon`, `idee`, `gut`, `weiter`, `lauter`, `warte`, `ich`, `spaet`, `schlafen`, `schnitt`, `klopfen`, `kalt`. Ein neues ist eine
Zeile in `zeichenschatz`: Handform, Stelle, Bewegung. Keine zwei dürfen in allen dreien gleich sein. Es sind Zeichen aus der Geschichte, kein Wörterbuch einer echten Gebärdensprache.

## `nachtragen`: wie geht der Satz weiter?

Auf dem Papier stehen halbe Sätze, die jemand für ganze gehalten hat. Darunter ist ein dicker Strich oder ein Ende, das sich jemand nur dazugedacht hat. Man reibt es mit
dem Radiergummi weg, dann erscheinen drei Pünktchen. Auf den Funden daneben steht, wie es wirklich weitergeht: antippen liest vor, auf den Satz ziehen schreibt es mit dem
Bleistift hin. Passt es nicht, kringelt sich eine Welle darunter, und man radiert es wieder weg. Regeln: `nachtragen_spiel.dart`, Bild: `bild/nachtragen.dart`.

| Feld | Bedeutung |
| --- | --- |
| `saetze` | drei bis sechs: `halb`, `rest` (steht auf dem Fund und wird abgeschrieben), `bild` (Fundstück), `farbe`, `alt` (ein falsches Ende, das schon dasteht), `dazu` (was gesagt wird, wenn der Satz ganz ist), `wer` (wessen Satz es ist: mit Gesicht und Stimme), `look` |
| `strich` | unter jedem halben Satz ohne `alt` steht ein dicker Strich, der erst weg muss |
| `uebrig` | Funde, die zu keinem Satz gehören: `bild`, `text`. Zusammen höchstens acht Funde |
| `form` | `heft` (ein Notizblock) oder `karten` (jeder Satz auf seinem eigenen Zettel) |
| `raster` | `liniert` statt kariert; dazu `papier`, `tisch` und `schrift` als Farbe |
| `anfang`, `sauber`, `falsch`, `ganz` | was zuerst dasteht, nach dem ersten Radieren, beim falschen Ende und zum Schluss |

Anführungszeichen und Pünktchen gehören in den Text (`„Ich gehe …“`), auf dem Papier steht der Satz ohne sie.

## `verteilen`: wem gehört das?

Oben stehen die Leute hinter einem Brett mit ihren Namen, unten liegen die Sachen. Wer eine antippt, sieht hinein (oder hebt die silberne Haube), wer jemanden antippt,
hört, was er von sich erzählt. Dann zieht man jedes Ding zu dem Menschen, dem es gehört. Alle sehen hin, wenn etwas vom Tisch genommen wird, und wer gemeint sein
könnte, streckt die Hand aus. Beim ersten Hineinsehen macht die richtige Person einen Augenblick lang große Augen. Liegt für jemanden nichts da, muss man am Ende auf
ihn zeigen. Regeln: `verteilen_spiel.dart`, Bild: `bild/verteilen.dart`.

| Feld | Bedeutung |
| --- | --- |
| `leute` | zwei bis acht: `wer`, `name`, `dank` (wenn die Sache da ist), `vor` (was jemand von sich erzählt), `nein` (wenn es die falsche ist), dazu `look`, wenn die Figur im Kapitel nicht vorkommt oder hier anders aussieht: `{"hat": "none"}` nimmt ihr nur den Hut ab |
| `stuhl` | an diesem Platz sitzt niemand, da steht nur ein Stuhl |
| `dinge` | zwei bis acht: `bild` (Fundstück), `wem`, `name` (von außen), `text` (was man darin sieht), `drin` (bis zu drei Fundstücke, die dann herausschauen), `farbe`, `haube`. Bei `oelflasche` und `oeltuch` ist `drin` ein Duft: Er steigt auf und verfliegt |
| `ort` | `gewoelbe`, `tapete`, `holz`, `nacht`, `zelt`, `halle`, `garten` (Schrebergarten am Morgen) oder `schiff` (unter Deck); dazu `wand` und `tisch` als Farbe, `tuch`: ein Tischtuch statt Holz, `preis`: an allem hängt ein gemaltes Preisschild |
| `anfang`, `falsch` | was zuerst dasteht, und was bei der falschen Person dasteht, wenn sie selbst nichts sagt |
| `frage` | wenn alles verteilt ist und jemand leer ausgeht. Was diese Person dann sagt, steht in ihrem `dank` |

Höchstens eine Person darf leer ausgehen. Eine kann auch mehrere Dinge bekommen. Ein Ding ohne `wem` gehört niemandem: Es bleibt bis zuletzt liegen, dann dreht man es um, und es steht da, was in `rest` steht. Beides zugleich geht nicht.

## `mitschrift`: was ist da drüben los?

Man hält den Stift gedrückt, solange etwas zu hören ist, und lässt los, wenn es still wird. Der Strich läuft von selbst über den Zettel und zittert so laut, wie es
klingt. Danach kommen Zettel von anderen Tagen dazu, und man kreist ein, was dort anders ist, oder tippt den Zettel an, der genauso klingt. Wer nichts hört, sieht es:
an den Schatten auf der Zeltwand oder daran, wie das Bild an der Wand wackelt. Nach jedem missglückten Versuch wird es etwas leichter, und mit einem Tipp schreibt der
Stift allein. Regeln: `mitschrift_spiel.dart`, Bild: `bild/mitschrift.dart`.

| Feld | Bedeutung |
| --- | --- |
| `ort` | `feldbett`: man liegt unter einem Feldbett und sieht auf ein Zelt mit Grammophon; sonst eine Wand mit einem Bild |
| `motiv` | was auf dem Bild an der Wand ist, ein Fundstück |
| `klang`, `pausenklang` | was man hört und was in der Stille zu hören ist: eine Aufnahme (`szene_…`) oder ein Dauerton (`quelle_…`) |
| `folge` | Sekunden, abwechselnd laut (über null) und still (unter null), zusammen höchstens zwanzig |
| `zeichen` | wann jemand anders einen kleinen Mond danebenmalt, in Sekunden |
| `name` | was auf dem eigenen Zettel steht, sonst „Deiner“ |
| `blaetter` | eins bis vier: `name`, `folge`, dazu `klang` (wird beim Zeigen kurz vorgespielt) und `kreis` (alle so viele Sekunden dasselbe Stück, immer mit Mond) |
| `ziele` | eins bis drei: `blatt` (−1 ist der eigene Zettel, 0 der erste andere), `von` und `bis` in Sekunden (ohne: der ganze Zettel), `text` |
| `wer` | wer die Zettel kennt und dazu etwas sagt |
| `anfang`, `dann`, `frage`, `falsch` | am Anfang, wenn die anderen Zettel kommen, beim Suchen, und wenn die Stelle überall gleich ist |

## `zwilling`: wessen Handy sieht so aus?

Oben ist die Leiste eines Bildschirmfotos, darunter der eigene Nachbau. Die Farbe steckt in einer runden Scheibe (außen kräftig, zur Mitte hin schwarz), der Rest in
Schiebern. Solange die Farbe nicht stimmt, sieht man zwischen beiden eine Naht, und beim Suchen klingt es umso höher, je näher man ist. Was passt, rastet ein. Unterwegs
kommen die Schieber an den Einstellungen anderer Leute vorbei, dann klebt deren Leiste unter ihrem Gesicht. Zum Schluss tippt man an, wessen Handy so aussieht. Ohne
`leute` ist man fertig, sobald alles passt. Regeln: `zwilling_spiel.dart`, Bild: `bild/zwilling.dart`.

| Feld | Bedeutung |
| --- | --- |
| `farbe` | `grad` (Farbton, 0 ist rot, 120 grün) und `stark` (0 bis 100, je kleiner, desto dunkler), dazu `von`: mit welchem Farbton es losgeht, sonst mit Schwarz |
| `regler` | eins bis drei: `was` (`schrift`, `akku`, `punkt`, `uhr`), `von` und `ziel` von 0 bis 100; bei `schrift` ist 0 riesig, bei `uhr` sind zehn Schritte zwölf Minuten |
| `uhr` | was oben auf der Uhr steht, sonst `23:14` |
| `dunkel` | der Bildschirm ist noch so dunkel, dass jede Farbe schwarz aussieht, erst die Sonne hochdrehen |
| `tasten` | ganz links auf dem Schieber für die Schrift (unter 15) stehen Klötzchen wie auf einem Handy mit Tasten |
| `genau` | Spielraum, 1 ist üblich, 0.7 streng |
| `leute` | `wer`, `name`, `look`, dazu `was`, `ab`, `bis` (daran erkennt man das Handy), `text` und `falsch`; genau eine Person mit `richtig` |
| `wer` | wer das alles sagt |
| `anfang`, `helltext`, `farbtext`, `frage` | was am Anfang dasteht, wenn es hell wird, wenn die Farbe sitzt und wenn alles passt |

## `wochenplan`: welcher Tag bleibt übrig?

Was darunter lag, war vorher da, was darüber lag, kam später. Man zieht die Fundstücke aus einem Haufen auf ihren Tag im Dienstplan, damit scheidet alles davor und
danach aus. Dann reibt man mit dem flachen Bleistift über die Tage dazwischen (streichen oder antippen), bis die ausradierten Sterne wieder da sind. Jeder Stern bringt
einen Ton eines Kinderlieds mit. Der Tag ohne Stern ist es. Regeln: `wochenplan_spiel.dart`, Bild: `bild/wochenplan.dart`.

| Feld | Bedeutung |
| --- | --- |
| `von`, `bis`, `wochentag` | erster und letzter Tag als `12-7` (Monat und Tag), dazu der Wochentag des ersten (eins ist Montag, so auch ohne Angabe); höchstens sechs Wochen |
| `dienst` | `wer`, `von`, `bis`: wer an welchen Tagen da war; sonntags nie |
| `frei` | Tage ohne Dienst, auch als Spanne `12-25:12-26` |
| `sterne`, `kritzel` | ausradierte Sterne (auch als Spanne) und Bildchen ohne Bedeutung: `schneemann`, `dackel`, `herz`, `mond`, `fisch`, `krone` |
| `funde` | eins bis drei: `name`, `bild`, `tag`, `seite` (`nach`: lag darunter, `vor`: lag darüber), `text` (was man davon weiß), `falsch` (beim falschen Tag) |
| `mitte` | `bild` und `name` von dem, um das es geht |
| `wer` | nur Tage, an denen diese Person Dienst hatte |
| `stapel` | woraus der Haufen ist: `schnee`, `laub`, `sand`, `papier` |
| `anfang`, `stern` | was am Anfang und beim ersten Stern dasteht |

Es muss genau ein Tag übrig bleiben, der Tag eines Fundes selbst zählt noch mit.

## `schreibprobe`: auf welcher Maschine wurde das getippt?

Jede alte Schreibmaschine hat ihre Macken: ein Buchstabe fehlt, einer hüpft, einer steht schief. Man nimmt einen Zettel, tippt ihn ab (irgendwo auf die Tasten tippen,
darüberstreichen, gedrückt halten oder die richtige Tastatur) und zieht ihn auf das Blatt. Was nicht Strich für Strich passt, wird eingekreist. Gesucht ist, was nicht
von hier stammt, oder umgekehrt. Regeln: `schreibprobe_spiel.dart`, Bild: `bild/schreibprobe.dart`, die Maschine selbst kommt aus `bild/protokoll.dart`.

| Feld | Bedeutung |
| --- | --- |
| `maschine` | welches Zeichen wie aussieht: `{"e": "fehlt", "a": "hoch"}`, dazu `tief`, `schief`, `blass`, `voll` (zugeschmiert) und `doppelt` |
| `zettel` | zwei bis sechs: `text` (höchstens drei Zeilen zu 18 Zeichen), `macken` (die der anderen Maschine; fehlt es, stammt der Zettel von hier), `gut` (was man nach dem Vergleich denkt), `form`: `etikett` für einen Aufkleber |
| `gesucht` | `fremd` (so, wenn nichts dasteht) oder `hier` |
| `proben` | so viele andere muss man zur Gegenprobe auch verglichen haben |
| `lack`, `anfang` | Farbe der Maschine und was dasteht, bis man etwas tut |

## `hausordnung`: die Regeln beim Wort nehmen

Ein Zimmer, ein Wachdienst mit Stempel und eine Hausordnung, in der alles steht. Man zieht eine Regel auf das Ding, für das sie gelten soll (oder tippt erst die Regel
an und dann das Ding). Der Wachdienst fragt nach: „Ist denn Tag?“, und man zeigt im Zimmer auf den Beweis: die Sonne im Fenster, den flatternden Papierstreifen, die Uhr.
Stimmt es, gibt es einen Stempel, und die Genehmigung hängt am Ding. Wer nichts zu beweisen hat, kann sich im Zimmer umsehen. Regeln: `hausordnung_spiel.dart`,
Bild: `bild/hausordnung.dart`.

| Feld | Bedeutung |
| --- | --- |
| `zimmer` | wie es gerade aussieht: `himmel` (`sonne`, `mond`, `regen`), `zug` (der Papierstreifen flattert), `uhr` (`12:20`), `tag` (Montag ist 1), `grad` (unter zehn ist kalt), `durst` (die Pflanze lässt die Blätter hängen), `tropft` (die Decke). Was fehlt, kommt nicht vor |
| `regeln` | `nr`, `text`, `ding` (`lampe`, `vorhang`, `radio`, `ofen`, `fenster`, `tisch`), `wenn` und `ausser` (Bedingungen mit Kommas: `tag`, `nacht`, `regen`, `zug`, `mittag`, `sonntag`, `kaelte`, `durst`, `tropft`), `fragen` (zu jeder Bedingung eine), `gut` (beim Stempeln). Ohne `ding` ist sie zu nichts nütze, dann sagt `nein`, warum. `nebenbei`: gilt zwar, zählt aber nicht |
| `sehen` | je Ding, was man denkt, wenn man es nur ansieht, auch `person` |
| `falschding`, `falschzeichen`, `stimmtnicht` | was der Wachdienst sagt, wenn das Ding, der Beweis oder die Bedingung nicht stimmt |
| `wer`, `anfang` | wer den Stempel hat und was dasteht, bis man etwas tut |
| `wirkt` | zum Schluss geschieht auch, was genehmigt ist, und an allem, was man braucht, hängt ein Anhänger. Im Kapitel bleibt das weg, wenn man es danach im Haus selbst tut |

## `handyfoto`: was ist auf dem Bild seltsam?

Ein bewegtes Foto auf einem Handy, zwei Sekunden lang. Vorn streiten zwei, hinten kommt jemand aus dem Durchgang. Den Streifen unter dem Bild zieht man hin und her,
Antippen, zwei Finger, Mausrad oder die Lupen holen heran, und mit dem Finger malt man einen Kreis um alles, was seltsam ist. Manches sieht man nur für einen Augenblick,
und beim Hin und Her ist dazu etwas zu hören. Ein Kreis, in den zu viel passt, zählt nicht. Regeln: `handyfoto_spiel.dart`, Bild: `bild/handyfoto.dart`.

| Feld | Bedeutung |
| --- | --- |
| `dinge` | `art`, `text` (was man dazu denkt), `seltsam` (das soll man finden), `von` und `bis` (wann es zu sehen ist, in Hundertsteln der zwei Sekunden) |
| `art` | seltsam sein können `tasche` (schwer), `glitzer` (nur im Blitz, bestimmt, wann es blitzt), `uhr` (läuft rückwärts), `gemaelde` (zwinkert), `fenster` (jemand schaut herein), `vorhang` (hat Schuhe), `teller` (eine Hand nimmt einen Keks). Immer gewöhnlich sind `finger`, `umschlag`, `gesicht`, `daumen` |
| `vorn`, `hinten` | wer streitet (zwei Kennungen) und wer hinten kommt |
| `mantel`, `uhrzeit` | Farbe des Mantels hinten (`#A23560`) und Zeit des Bildes (`23:51`), die Wanduhr zeigt sie auch |
| `anfang` | steht da, bis man etwas tut |

## `kleiderstange`: welches Kostüm fehlt auf der Quittung?

An einer Stange auf Rollen hängen leere Bügel. Man schiebt sie mit dem Finger auseinander, sie klappern und schaukeln, und um den Bügel, den man ansieht, wird Platz.
An jedem hängt noch ein Rest vom Kostüm und ein Schildchen mit einer Notiz, nur nicht, was hier hing. Das Schildchen zieht man auf seine Zeile der Quittung. Sind
alle Plätze belegt, dreht sich das letzte um: Auf der Rückseite steht der Name. `stil: palazzo` ist die goldene Stange von 1764. Regeln: `kleiderstange_spiel.dart`, Stange und Reste: `bild/kleiderstange.dart`.

| Feld | Bedeutung |
| --- | --- |
| `kopf` | Überschrift der Quittung, daneben lacht ein Pilz |
| `zeilen` | zwei bis sechs: `text` (höchstens zwanzig Zeichen), `zahl` (Plätze, sonst einer) |
| `schilder` | `was` (der Rest: `augenklappe`, `feder`, `goldkugel`, `russ`, `briefmarke`, `nase`, `laken`, `stachel`, `schuppe` oder ein Fundstück), `name` (Rückseite), `text` (die Notiz, höchstens achtzig Zeichen), `zu` (Zeile ab null, fehlt bei genau einem), `boden` (liegt unten, der Bügel ist fort) |
| `wer` | liest die Notizen vor |
| `anfang`, `ganz` | am Anfang und am Schluss |

## `tuchprobe`: was strich über die Hand?

Eine Hand liegt flach auf dem Tisch, ihr Besitzer hat die Augen zu. Man nimmt ein Tuch aus dem Fach und zieht es langsam darüber: Jeder Faden folgt der vorderen
Kante, schwere Tücher kommen träge nach, die Hand beult den Stoff aus. Der Reihe nach spürt die Hand Wärme, Gewicht, Fäden und das Ende; auf den Zetteln
erscheinen dazu Haken und Kreuze. Zu schnell gezogen spürt sie nur den Wind. Geschafft ist es, wenn zu einem Tuch alle Zettel passen. Wie sich ein Tuch
anfühlt, steht fest in `Tuchart`. `stil: palazzo` ist ein Marmortisch von 1764. Regeln: `tuchprobe_spiel.dart`, Hand und Stoffe: `bild/tuchprobe.dart`.

| Feld | Bedeutung |
| --- | --- |
| `tuecher` | zwei bis sechs: `art` (`boa`, `seide`, `tischdecke`, `stola`, `strickschal`, `spitze`, `samt`, `netz`), `name` (Schildchen, höchstens zwölf Zeichen), `text` (was man hört, wenn es das falsche war) |
| `saetze` | zwei bis vier Zettel: `gefuehl`, `soll`, `text`, jedes Gefühl nur einmal |
| `gefuehl` und `soll` | `waerme`: `warm`, `kuehl`. `gewicht`: `leicht`, `schwer`. `faden`: `federn`, `glatt`, `grob`, `gedreht`, `rippen`, `loecher`, `flor`. `ende`: `flaum`, `saum`, `quaste`, `knoten`, `bommel`, `bogen` |
| `wer` | wem die Hand gehört; spricht `anfang`, `ganz` und die Sätze zu den Tüchern |
| `anfang`, `ganz` | am Anfang (noch einmal zu lesen beim Antippen eines Zettels) und am Schluss |

## `kastanien`: von wem ist hier die Rede?

Auf einer Bank im nächtlichen Garten stehen Figuren aus Kastanien, Eicheln und Nussschalen. Man fasst sie an: Auf den Kopf drücken, hochheben und fallen lassen,
mit der Laterne ins Gesicht leuchten (das Auge erscheint groß, das Lid kommt von oben oder von unten), an der Haustür läuten und sehen, wie lange jemand für zwölf
Meter braucht. Mit mehreren Figuren sucht man die, zu der alle Sätze auf den Zetteln passen; Haken und Kreuze kommen von selbst. Mit einer einzigen Figur
probiert man jeden Satz an ihr aus und legt ihn danach auf einen von zwei Haufen. Wer was tut, steht fest in `Kastanienart`. Regeln: `kastanien_spiel.dart`,
Figuren und Garten: `bild/kastanien.dart`.

| Feld | Bedeutung |
| --- | --- |
| `figuren` | eine bis sechs: `art` (`mann`, `dackel`, `schildkroete`, `zwerg`, `kuerbis`, `igel`, `ente`, `schnecke`), `name` (Schildchen, höchstens elf Zeichen), dazu je Probe ein eigener Satz, was man bei ihr liest. Fehlt er, kommt der übliche |
| `saetze` | `probe`, `soll`, `text`, bei einer einzigen Figur auch `danach` (was man nach dem Ausprobieren liest). Bis zu acht bei einer Figur, bis zu vier bei mehreren, jede Probe nur einmal |
| ` probe` und `soll` | `kopf`: `ein`, `bleibt`. `kippen`: `selbst`, `hilfe` (muss umgedreht werden), `liegt`. `licht`: `oben`, `unten`, `nie`. `rufen`: `blitz` (zwei Sekunden), `flink` (elf Sekunden), `halbe` (Stunde), `nacht`, `nie`. `streichen`, `bahn`, `hut`: `ja`, `nein` (nur für `mann` gezeichnet) |
| `links`, `rechts` | die Schilder an den beiden Haufen |
| `anfang`, `ganz` | am Anfang und am Schluss |

## `kantenprobe`: womit wurde das Papier abgetrennt?

Unter einer Leselupe liegt ein altes Stück Papier, daneben Schmierpapier und ein Kasten mit Werkzeugen. Man nimmt eines, zieht es auf der gestrichelten Linie
entlang (oder gleich aus dem Kasten aufs Papier) und hat danach selbst so eine Kante: mit der Schere hopst sie zwischen zwei Schnitten, am Lineal ist sie gerade
und hat einen Bleistiftpunkt, mit der Hand wird sie so krumm, wie man gefahren ist. Die eigene Probe liegt dann im Fach des Werkzeugs. Tippt man sie an, legt sie
sich unter das alte Papier. Passt sie nicht, sagt das Spiel, woran man es sieht (`KantenSpiel.unterschied`). Zuletzt kann man dieselbe Arbeit noch ein paar Mal
machen, und auf jedem Zettel steht etwas anderes. Regeln und Kanten: `kantenprobe_spiel.dart`, Bild: `bild/kantenprobe.dart`.

| Feld | Bedeutung |
| --- | --- |
| `werkzeuge` | drei bis sechs aus `schere`, `messer`, `lineal`, `hand`, `falz` (falten, glattstreichen, abreißen), `wasser` (nasser Pinsel), `zacken` (Rand wie an einer Briefmarke), `kranich` (gerade, nur die Scharte hüpft, immer an derselben Stelle), `fisch` (krumm, mit Schuppen), `stick` (lauter kleine Bögen), `gebiss` (abgebissen) |
| `kanten` | eine bis fünf, der Reihe nach: `art` (ein Werkzeug aus dem Kasten, jedes nur einmal), `name` (Schildchen), `zeile` (was auf dem alten Papier noch zu lesen ist, höchstens 24 Zeichen), `text` (was man liest, wenn die Probe passt) |
| `nochmal`, `nochwie` | was auf den Zetteln steht, die man danach genauso macht, und die Bitte darum. Ohne `nochmal` ist nach der letzten Kante Schluss |
| `anfang`, `ganz` | am Anfang und am Schluss |

## `laermstreifen`: was das Messgerät gehört hat

Quer über den Tisch läuft der Papierstreifen eines Messgeräts, darauf hat eine Feder einen ganzen Abend lang mitgeschrieben. Davor liegen Dinge, die klingen:
Man schüttelt die Glocke, rührt im Topf, lässt den Bleistift fallen, hält den Finger darauf oder klopft. Ein zweites Gerät schreibt jedes Geräusch auf einen
durchsichtigen Zettel, der sich auf den Streifen legt. Den Streifen zieht man darunter durch, bis zu der Zeit, die auf dem Zettel steht; er rastet auf vollen
Minuten ein (Mausrad oder Bild auf und ab auch). Liegt Zacken auf Zacken, kommt der grüne Stempel, ist dort nur eine glatte Linie, der Rotstift. Dieselbe Form
kann anderswo noch einmal stehen, es zählt die Zeit. Zuletzt sucht man die Minute, ab der die Linie nicht mehr zittert. Regeln und Formen:
`laermstreifen_spiel.dart`, Bild: `bild/laermstreifen.dart`.

| Feld | Bedeutung |
| --- | --- |
| `uhr`, `von`, `bis` | die volle Stunde, von der aus alle Minuten zählen, und der Anfang und das Ende des Streifens (`-10` bis `16`) |
| `anfangs` | diese Minute liegt am Anfang in der Mitte |
| `laute` | zwei bis sechs: `name` (Schildchen), `zettel` (was es war und wann, höchstens zwei kurze Zeilen), `text` (was man liest, wenn es verglichen ist), `minute`, bei etwas Langem auch `ende`, `fehlt` (steht nicht auf dem Streifen), dazu `bild`, `geste`, `form`, `klang` |
| ` bild` | ein Fundstück, außerdem `kragen` (der eigene Hals). Bei `ruehren` wird aus `loeffel` ein Suppentopf und aus `teetasse` eine Tasse Tee |
| ` geste` | `schuetteln`, `ruehren`, `fallen`, `halten`, `klopfen` |
| ` form` | `glocke`, `ruehren`, `klack`, `schniefen`, `raeuspern`, `klimpern`, `muenze`, `scheppern`, `plumps`, `klopfen`, `kichern`, `quietschen`, `niesen`, `zacken`. Jede nur bei einem Geräusch |
| `echos` | `laut` (Nummer ab null) und `minute`: dieselbe Form noch einmal, zur falschen Zeit |
| `andere` | `form` und `minute`: was sonst noch zu hören war |
| `taub` | `[von, bis]`: Dazwischen hat das Gerät nichts gehört. Was fehlt, liegt darin. Ohne das Feld entfällt der letzte Schritt |
| `anfang`, `frage`, `ganz` | am Anfang, vor dem letzten Schritt und am Schluss |

## `packen`: der Koffer

Ein offener Koffer mit Kästchen im Futter, davor lauter Dinge, von denen jedes eine eigene Form hat. Ziehen legt etwas hinein und rückt es auf den nächsten
freien Platz, Antippen dreht es (Mausrad oder R auch), und Kleines springt beim Antippen von selbst in die engste Lücke. Manches soll gar nicht mit und kommt
wieder heraus, mit einer Bemerkung. Ist alles drin, klappt der Deckel herunter und will dreimal zugedrückt werden. Ein Tipp zeigt den Umriss, wo etwas
hingehört, der nächste legt es hin; was im Weg liegt, kommt dabei wieder heraus. Regeln und Formen: `packen_spiel.dart`, Koffer: `bild/packen.dart`, die
Dinge: `bild/packdinge.dart` (ein Kästchen ist dort zehn Einheiten breit).

| Feld | Bedeutung |
| --- | --- |
| `breite`, `hoehe` | Kästchen im Koffer, höchstens 9 mal 8. Übersichtlich bleibt es bis 7 mal 6 |
| `dinge` | `was`, dazu `farbe` (sechs Stellen), `dreh` (0 bis 3, wie es anfangs liegt), `zahl`, `text` (was man beim Hineinlegen liest, bei gleichen Dingen einmal) und `nein` (kommt nicht mit). Zusammen höchstens so viele Kästchen, wie der Koffer hat |
| ` was` | `hemd`, `pullover`, `hose`, `stiefel`, `stiefel2`, `schirm`, `hut`, `tuch`, `buch`, `pudding`, `rechnung`, `zahnbuerste`, `taschenlampe`, `floete`, `kamm`, `soldat`, `flasche`, `teekanne`, `kopfhoerer`, `ukulele`, `schal`, `leuchter`, `teddy`, `kaktus`, `banane`, `bumerang`; ein Kästchen klein: `socken`, `apfel`, `wecker`, `ente`, `ball` |
| ` wo` | `[x, y, dreh]`: wie es sicher passt. Nur nötig, wenn kaum etwas Kleines dabei ist, sonst findet der Tipp selbst einen Weg |
| `zettel` | Name auf dem Schild am Deckel |
| `anfang`, `voll`, `ganz` | am Anfang, wenn alles drin ist, und wenn der Deckel zu ist |

## `stofflupe`: wer trägt was?

Ein Gruppenbild, das vom Licht ganz golden geworden ist: Grün, Braun und Grau sehen darauf gleich aus. Durch die Lupe erkennt man, woraus etwas gemacht ist,
unter dem blauen Glas bekommt es seine echte Farbe zurück. Liegt das eine auf dem anderen, sieht man beides. Lupe und Glas lassen sich ziehen; tippt man
jemanden an, gleitet die Lupe hin, und tippt man das Glas an, schiebt es sich darunter und geht mit. Ein Tipp in die Lupe kreist jemanden mit dem Fettstift ein.
Hinten stehen die Ersten der Liste, vorn die Letzten. Regeln: `stofflupe_spiel.dart`, Bilder: `bild/stofflupe.dart`, Leute: `bild/fotoleute.dart`, Gewebe:
`bild/stoffe.dart`.

| Feld | Bedeutung |
| --- | --- |
| `leute` | vier bis vierundzwanzig, von hinten nach vorn: `wer` (Person der Akte) oder `name` und `look`, `stueck`, `stoff`, `farbe` (sechs Stellen), `text` (was man liest, wenn man sie einkreist), `gesucht` |
| ` stueck` | `pulli`, `strickjacke`, `blazer`, `jacke`, `weste`, `latzhose`, `schuerze`, `hemd`, `kleid`, `kapuze`; darunter `unter` (Farbe) und `unterstoff` |
| ` stoff` | `strick`, `zopf`, `cord`, `baumwolle`, `jeans`, `leder`, `filz`, `daune`, `karo`, `fischgrat`, `glatt` |
| ` kopf` | `muetze`, `hut`, `detektiv`, dazu `kopfstoff` und `kopffarbe`; ein Halstuch mit `tuch` (Farbe) und `muster` (`fuchs`) |
| ` blick` | wohin die Lupe geht, wenn es nicht der Leib ist: `kopf` oder `tuch` |
| ` tut` | `ruft`, `schreibt`, `schlaeft` (Augen zu), `grummelt` |
| ` beiwerk` | mit Komma: `kragen`, `anstecker`, `brosche`, `einspruch`, `einstecktuch`, `stift`, `saturn`, `taschen`, `kopfhoerer`, `kopflampe` |
| `proben` | Karte mit Stoffproben: `name`, `stoff`, `farbe`. Höchstens sechs |
| `zettel` | was von Hand unter dem Bild steht |
| `anfang`, `ganz` | Text am Anfang; `ganz` am Schluss, wenn die letzte Person keinen eigenen `text` hat |

## `buecherwand`: auf der Leiter

Eine Wand voller Bücher, davor eine Leiter auf Rollen, an der eine Laterne hängt. Ziehen schiebt die Leiter und lässt einen steigen, Antippen fährt von
selbst hin und zieht das Buch heraus. Zu sehen und zu greifen ist nur, was nah an der Laterne ist. Die Rücken tragen Titel, und bei jedem Buch denkt man sich
etwas. Vor dem gesuchten fehlt auf dem Brett der Staub, und es klemmt: dreimal ziehen. Regeln: `buecherwand_spiel.dart`, Bilder: `bild/buecherwand.dart`.

| Feld | Bedeutung |
| --- | --- |
| `faecher` | zwei bis sieben Regale: `name` (Messingschild, höchstens 15 Zeichen, darf leer sein) und `baende` mit `titel`, `text` (was man denkt), `gesucht` (0, 1, 2 …: in dieser Reihenfolge), `bild` (was am Schluss auf der Seite zu sehen ist, ein Motiv aus `scherenschnitt`, `holz` für ein Buch, das nur ein Türgriff ist, sonst ein Baum) |
| `reihen` | 3 bis 6 Bretter, sonst 5. Je Regal passen höchstens zwei Bücher mit Titel auf ein Brett |
| `fragen` | bei mehreren gesuchten: was oben als Auftrag steht, eins je Buch |
| `streifen` | `true`: Zum Schluss segelt ein Papierstreifen aus dem Buch |
| `saat`, `start` | wie die Bücher stehen, und wo die Leiter anfangs steht (0 bis 100) |
| `anfang`, `klemmt`, `gefunden`, `ganz` | Texte am Anfang, beim Ziehen am richtigen Buch, wenn noch eins fehlt, und am Schluss |

## `kurbelrechner`: die Rechenmaschine

Eine Maschine ohne Strom. Oben stellt man mit fünf Schiebern eine Zahl ein, jede Umdrehung der Kurbel zählt sie unten dazu, rückwärts zieht sie ab, und
steht der Schlitten eine Stelle weiter, zählt eine Umdrehung zehn. Davor liegen Rechnungen. Auf genau einer steht weniger als bezahlt, als es kosten müsste:
Ist die richtige Summe im Fenster, zieht man das Bezahlte ab, und übrig bleibt, was fehlt. Wer gut schätzt, muss nicht jede nachrechnen. Weniger als nichts
geht nicht, dann sperrt die Kurbel. Mit `voll` statt `bezahlt` steht daneben eine Flasche, die mit jeder Umdrehung leerer wird. Regeln:
`kurbelrechner_spiel.dart`, Bilder: `bild/kurbelrechner.dart`.

| Feld | Bedeutung |
| --- | --- |
| `zettel` | eins bis sechs: `titel`, `ware` (etwa „Kisten“), `stueck`, `preis`, `bezahlt`. Statt `bezahlt` auch `voll`: So viel war es am Anfang, und `stueck` mal `preis` geht davon weg |
| `komma`, `geld` | Stellen hinter dem Komma (Preise dann in Cent) und das Zeichen dazu |
| `heute` | mit `voll`: wo der Kreidestrich auf der Flasche ist |
| `farbe`, `marke` | Lack und Name der Maschine |
| `anfang`, `stimmt`, `fehlt`, `ganz` | am Anfang, wenn eine Rechnung aufgeht, wenn sie es nicht tut (oder die Flasche voll ist), und am Schluss |

## `haelften`: Schnitt an Schnitt

Links liegen halbe Sätze auf einem Leuchttisch, rechts oder darunter lose die anderen Hälften. Man legt jede an eine linke und liest gleich, was jetzt
dasteht, auch wenn es Unsinn ist. Jeder Schnitt ist ein wenig anders schräg: Passen zwei nicht, bleibt ein Keil offen. Liegt alles beieinander, zieht
man an der Kette, und unter dem Glas geht das Licht an. Wo es durch den Schnitt fällt, muss die Hälfte zurück, wo nicht, wächst er golden zu, und im
Papier schließt sich ein Wasserzeichen. Regeln: `haelften_spiel.dart`, Bilder: `bild/haelften.dart`.

| Feld | Bedeutung |
| --- | --- |
| `paare` | drei bis sechs, je `links` und `rechts`; Anführungszeichen und Pünktchen am Rand stehen nicht auf dem Papier |
| `schrift` | `hand` (sonst), `maschine` oder `druck` |
| `saat` | in welcher Reihenfolge die losen Hälften daliegen |
| `anfang`, `falsch`, `ganz` | am Anfang, wenn nach dem Licht etwas zurückmuss, und wenn alles stimmt |

## `kerbzettel`: in Wellen zerschnitten

Ein alter Bogen, in Wellen zerschnitten, liegt auf einem weißen Tuch. Jeder Schnitt hat an einer Stelle einen Zacken, den es nur dort gibt. Man zieht
die losen Stücke an ihren Platz und dreht sie durch Antippen. Mit `jahre` kommt danach ein Fächer aus gefärbtem Papier, jedes Blatt hat ein Loch: Papier
wird gelb, sobald Licht daran kommt, und über Papier von genau derselben Farbe sieht man das Loch nicht mehr. So bekommt jedes Stück sein Jahr. Am
Ende geht das Licht aus, die Jahre laufen, und jedes Stück leuchtet auf, wenn es gefunden wird. Regeln: `kerbzettel_spiel.dart`, Bilder:
`bild/kerbzettel.dart`.

| Feld | Bedeutung |
| --- | --- |
| `stuecke` | zwei bis neun, von links oben: `text` steht darauf, `sagt` denkt man beim Anlegen, `jahr`: seit wann es am Licht ist (`0`: erst jetzt), `dazu` denkt man, wenn man das Jahr kennt |
| `spalten`, `lose` | wie viele Stücke nebeneinander gehören, und wie viele (die letzten) noch lose sind, sonst alle |
| `rest`, `wappen`, `gerade` | rechts und unten geht der Bogen noch weiter; auf dem ersten Stück ein Wappen; nichts ist verdreht |
| `jahre` | freiwillig, die Blätter des Fächers vom ältesten zum neuesten, mit Kommas: `1891,1909,1927,0` |
| `anfang`, `faecher`, `ganz`, `zuerst`, `zuletzt` | am Anfang, wenn der Fächer kommt, ohne Fächer am Ende, und wenn das erste und das letzte Jahr erreicht ist |

## `scherenschnitt`: in einem Zug

Ein Bogen schwarzes Papier, darauf mit weißem Stift ein Umriss, und eine Schere. Man fasst sie an und fährt einmal herum. Die Klingen folgen dem
Finger, aber nie weiter als drei Einheiten neben der Linie: Was man schneidet, bleibt so, jedes Zittern und jedes Absetzen. Am Ende fällt das
Stück heraus und steht an einem Stab vor der Lampe, und sein Schatten füllt die Wand. Kerben sind dort eingekreist. Mit `reihe` kommt vorher ein
altes Foto: eine Reihe Schreibmaschinen, und an einem Platz ist nur ein Loch. Man zählt von links ab, wer da sitzt. Es liegt auch von hinten da, mit den
Namen in blauer Tinte. Regeln: `scherenschnitt_spiel.dart`, Motive: `scherenmotive.dart`, Bilder: `bild/scherenschnitt.dart`.

| Feld | Bedeutung |
| --- | --- |
| `motiv` | `hedda`, `katze`, `ente`, `teekanne`, `glocke`, `fisch`, `tanne`, `schluessel` |
| `reihe` | freiwillig: die Namen auf dem Foto von links, mit Kommas, und genau ein `?` dort, wo jemand fehlt (das Loch hat die Form des Motivs) |
| `luecken` | freiwillig: So viele Stücke der Linie sind verwischt |
| `anfang`, `loch`, `schere` | am Anfang, wenn man beim Loch angekommen ist, und wenn man die Schere bekommt |
| `abgesetzt`, `glatt`, `kerben` | beim ersten Absetzen, und am Ende ohne oder mit Kerben |

## `landkarte`: wo die Karte aufhört

Eine verblasste Karte im Rahmen, darunter (quer: daneben) die Schilder der Legende. Man zieht jedes Zeichen dorthin, wo man es wiederfindet
(oder tippt erst das Schild an, dann die Karte). Auf Linien fährt oder geht dann etwas, solange man den Finger weiterzieht, dazu spielt eine
Spieluhr, und wo es war, hat die Karte wieder Farbe. An Orten geht ein Licht an, auf dem See schwimmt eine Ente. Ein Zeichen kommt auf der Karte
nicht vor: Es gehört an die obere Kante, wo die Karte abgeschnitten ist. Danach klemmt unter dem Rahmen ein Stück Papier, das man herunterzieht.
Regeln: `landkarte_spiel.dart`, Bilder: `bild/landkarte.dart`. Die Karte ist 64 breit und 58 hoch, die Berge reichen bis etwa 18.

| Feld | Bedeutung |
| --- | --- |
| `zeichen` | drei bis acht: `id`, `art` (Linien: `zug`, `wanderer`, `boot`, `seilbahn`; Orte: `huette`, `ente`, `kirche`, `hirsch`), `wo` (`x,y;x,y;…`: bei Linien der Weg vom Anfang bis zum Ende, sonst jeder Ort; fehlt bei genau einem), `text` (was in der Legende steht; auf dem Schild steht davon, was hinter dem Doppelpunkt und vor dem Komma kommt), `da` (wenn es seinen Platz hat) |
| `ort` | `x,y,Name` eines Punktes auf der Karte |
| `wald` | `x,y,r;…`, wo die Bäume dicht stehen |
| `samen` | freiwillig: eine andere Landschaft |
| `anfang`, `falsch`, `nirgends`, `rest`, `fetzen`, `fertig` | am Anfang, an der falschen Stelle, das übrige Zeichen irgendwo auf der Karte, wenn nur noch dieses fehlt, wenn etwas unter dem Rahmen klemmt, am Ende |
| `wort` | was auf dem Stück Papier steht |

## `stoppuhr`: wer geht wem hinterher?

Eine Wand voller Uhren, ein Fenster zur Kirche, ein Tisch mit Radio und Telefon, und vorn eine große Stoppuhr. Eine Viertelstunde nach der
anderen vergeht im Flug, und jedes Mal schlägt alles, was hier steht, jedes zu seiner Zeit. Was man im richtigen Augenblick antippt, startet die
Uhr, was man danach antippt, hält sie an (mehrere nacheinander gehen auch). An jedem Gemessenen hängt dann ein Schild mit den Sekunden. Es zählt
auch über Umwege: Wer von A weiß und von A nach B misst, weiß auch von B. Sind alle gemessen, zeigt man auf das, wonach sich die Uhren richten.
Regeln: `stoppuhr_spiel.dart`, Bilder: `bild/stoppuhr.dart`.

| Feld | Bedeutung |
| --- | --- |
| `werke` | was schlägt: `id`, `art` (`kirche`, `telefon`, `kuckuck`, `mond`, `standuhr`, `radio`, `wecker`; ohne Angabe wie `id`), `nach` (Sekunden zu spät, höchstens acht), `text` (wenn man es gemessen hat), `nein` (wenn man bei der Frage darauf zeigt). Das erste geht richtig. Jede Art nur einmal |
| `wem` | wonach sich die anderen richten |
| `wand`, `von` | freiwillig: mit wem die kleinen Uhren schlagen (ohne Angabe mit `wem`), und von wem am Ende ein Faden zur Antwort führt (frische Aufgaben: „Was schlägt genau drei Sekunden nach dem Kuckuck?“) |
| `anfang`, `gleich`, `frage` | am Anfang, wenn alle gemessen sind, und die Frage |
| `ja`, `nein`, `selbst` | richtig, falsch, und wenn man auf eine der Uhren zeigt, die ebenso spät geht |

## `tischdecken`: für wie viele?

Eine lange Tafel von oben, acht Stühle, ein Tellerstapel, eine Glocke, und an der Wand ein Bild vom Haus. Wer in die Fenster sieht, sieht, wer
da wohnt (und was dort steht, aber nicht mitisst). Teller zieht man vom Stapel oder tippt den Platz an; ein Teller, der schon steht, kommt
durch Antippen wieder weg. Neben den Stühlen gibt es zwei Plätze mehr: die Mitte und den Klavierhocker. Wer glaubt, dass es stimmt, läutet.
Dann nehmen alle Platz, und man fährt mit der Hand um den Tisch, einmal für die Löffel, einmal für die Servietten. Jeder Teller gibt dabei einen
Ton von „Stille Nacht“. Regeln: `tischdecken_spiel.dart`, Bilder: `bild/tischdecken.dart`.

| Feld | Bedeutung |
| --- | --- |
| `gaeste` | acht, in der Reihenfolge der Stühle; `ich` bekommt einen Hut statt eines Gesichts |
| `fenster` | je `id` (`dritter`, `zweiter`, `links`, `rechts`, `unten`, `keller`), `leute`, `ding` (`klavier`, `kessel`) und `text` |
| `anfang`, `zuwenig`, `mitte`, `hocker`, `stimmt` | am Anfang, wenn jemand fehlt, wenn nur die Mitte leer ist, wenn einer am Hocker steht, wenn es stimmt |
| `loeffel`, `servietten`, `gedeckt` | was als Nächstes dran ist, und wenn alles liegt |

## `zweimonde`: eine Figur, zwei Orte

Ein Theater aus Pappe steht offen wie ein Puppenhaus, davor eine Mondfigur im Frack. Wer sie wann gesehen hat, steht unten, und man stellt sie
der Reihe nach dorthin (ziehen oder ins Zimmer tippen) und dreht sie um (antippen), bis der Bauch so zeigt, wie es jemand gesehen hat. An der
Wand hängt dann ein Zettel, und eine Spur führt vom letzten Ort zum nächsten. Bei der letzten Beobachtung müsste sie zur selben Zeit an zwei
Orten sein: Sie rutscht zurück und wackelt. Wer noch einmal zieht, zieht eine zweite von ihr ab. Zum Schluss tippt man den Ort an, an dem auch
früher schon der andere war, und aus einer Spur werden zwei. Regeln: `zweimonde_spiel.dart`, Bilder: `bild/zweimonde.dart`.

| Feld | Bedeutung |
| --- | --- |
| `sichtungen` | mindestens vier nach der Zeit, je `id` (wer es war), `um` (`21.15`), `ort` (`fundus`, `foyer`, `garderobe`, `saal`, `buehne`, `heizung`, `unten`, `strasse`), `bauch` (`links`, `rechts`), `text` und `gut`, wenn sie dort richtig steht |
| `anfang`, `falsch`, `seite` | am Anfang, am falschen Ort, falsch herum |
| `zugleich`, `doppelt`, `welche`, `nein`, `zwei` | sie kann nicht an zwei Orten sein, es sind zwei, die letzte Frage, die falsche Antwort, wenn sich die Wege trennen |

`bauen.py` prüft, dass die letzten beiden zur selben Zeit und verschieden herum sind und dass genau eine frühere auch schon der andere war.

## `krapfen`: in einem ist Senf

Eine Reihe Krapfen liegt auf einem Blech, dahinter steht jemand und weiß, in welchem der Senf ist. Man legt einen nach dem anderen vor sich auf
die Serviette (antippen oder ziehen) und isst ihn in drei Bissen; beim ersten sieht man die Füllung. Wer in den falschen beißt, dem laufen die
Augen, und es kommt ein neues Blech in derselben Reihenfolge. Zwei Wege führen hin: die Hinweise, und das Gesicht dahinter, denn sobald man den
falschen in der Hand hat, sieht es zur Decke. Geschafft ist es, wenn nur noch der eine daliegt. Ein Tipp auf die Person wiederholt die Hinweise.
Regeln: `krapfen_spiel.dart`, Bilder: `bild/krapfen.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer dahinter steht; `aussehen` geht vor, wenn er heute etwas anderes trägt |
| `krapfen` | drei bis sieben, je `id` (zugleich das Bild: `zucker`, `glasur`, `streusel`, `ohne`, `kirsche`, `schoko`, `kokos`) und `text`, wenn er aufgegessen ist |
| `senf` | in welchem er ist; nur dieser hat keinen `text` |
| `anfang`, `pech`, `neu`, `uebrig` | die Hinweise, der Biss in den Senf, das neue Blech, wenn nur noch einer daliegt |

## `tanz`: tanzen lernen

Auf dem Parkett ist mit Kreide gezeichnet, wohin die Füße gehören. Erst tanzt jemand vor, dann setzt man selbst Fuß um Fuß auf den goldenen
Schuh, wenn der Ring ihn erreicht. Die Spieluhr spielt nur so weit, wie man tanzt: Wer trödelt, auf den wartet sie, wer zu früh tritt,
stolpert. Sitzt weniger als die Hälfte der Schritte im Takt, tanzt man die Figur noch einmal, langsamer, danach geht es immer weiter. Mit
Tasten: links und rechts für die Füße, hoch für den Hüpfer, Leertaste für den nächsten Schritt. Der erste Tipp macht die Musik langsamer,
beim zweiten wird man geführt. Regeln: `tanz_spiel.dart`, Bilder: `bild/tanzboden.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer vortanzt und spricht |
| `schuhe` | was man selbst trägt: `stiefel` (der linke ist nass), `gold`, `hausschuh`, `seide` |
| `takt` | Sekunden je Schlag, sonst 0,62 |
| `figuren` | je `id`, `titel`, `bahn` (`gerade`, `bogen`, `kreis`, `acht`), `schritte` (`r`, `l`, `h` für beide Füße, `-` Pause, `v` verbeugen; drei je Takt), `text` (vor dem Vortanzen), `gut`, `nochmal` |
| `anfang`, `ende` | was zuerst gesagt wird, was zuletzt auf einer Karte steht |

## `statuen`: wer kann nicht stillstehen?

Bis zu acht Gestalten in gleicher Maske und gleichem Umhang stehen im dunklen Ballsaal, und die Spieluhr spielt. Man führt eine Laterne. Wen ihr
Licht trifft, der steht still wie Stein. Wer im Dämmerlicht daneben steht, verrät sich: Der Fuß wippt, der Kopf nickt, die Schultern hüpfen.
Man tippt die Gestalt an und dann eine Karte (oder zieht die Karte hin). Stimmt es, nimmt sie die Maske ab, sonst hebt jemand anders sie kurz und
sagt etwas dazu, danach weiß man auch das. Mit Tasten führen die Pfeile die Laterne, die Leertaste wählt, dann nehmen die Pfeile eine Karte.
Der erste Tipp rückt die Laterne neben jemanden, der es gleich nicht mehr aushält, beim zweiten leuchten er und seine Karte. Regeln:
`statuen_spiel.dart`, Bilder: `bild/statuensaal.dart`.

| Feld | Bedeutung |
| --- | --- |
| `statuen` | fünf bis acht, von links nach rechts (am Handy hinten, dann vorn): `id`, `name`, `art`, `merkmal` (steht auf der Karte), `gut` (was sie sagen, wenn man sie erkennt), `irrtum` (wenn man sie für jemand anderen hält). Das Gesicht unter der Maske ist das der Person mit dieser Kennung, sonst gelten `haut` und `haar` |
| `art` | `still` (steht wirklich still und hat keine Karte), `wippt`, `niest`, `kichert`, `knistert`, `kratzt`, `nickt`, `schwankt`, `schielt` |
| `tempo` | größer heißt: Sie halten länger durch, sonst 1 |
| `saat` | mischt die Karten und wer wann dran ist |
| `wer`, `anfang`, `ende` | wer zuerst spricht und was, was zuletzt auf einer Karte steht |

## `zuruf`: mit dem Sprachrohr über den Kanal rufen

Drüben stehen drei Leute mit einer Laterne, dazwischen liegt Wasser, und es weht. Man nimmt ein Wort, hält es und holt damit Luft. Beim
Loslassen fliegen die Buchstaben hinüber. Jedes E und jedes I fällt unterwegs ins Wasser, nur A, O und U tragen. Wer in eine Bö ruft, dem weht
alles davon. Drüben rufen sie zurück, was sie verstanden haben. Der Wimpel am Pfahl zeigt den Wind. Mit Tasten: links und rechts nehmen ein
Wort, die Leertaste ist die Lunge. Der erste Tipp legt den Wind für eine Weile, beim zweiten bleibt nur das richtige Wort übrig. Regeln:
`zuruf_spiel.dart`, Bilder: `bild/kanalufer.dart`.

| Feld | Bedeutung |
| --- | --- |
| `drueben` | wer zurückruft |
| `rufe` | je `id`, `frage` (was drüben ankommen soll), `antwort` (wenn es ankommt) und `worte`: zwei bis vier, je `id`, `text` in Großbuchstaben, `echo` (was sie stattdessen verstehen), eines mit `richtig` und ohne E und I |
| `wind` | welcher Teil der Zeit dem Wind gehört, sonst 0,55 |
| `anfang`, `verweht`, `ende` | was zuerst dasteht, was sie rufen, wenn der Wind lauter war, was zuletzt auf einer Karte steht |

## `schwimmprobe`: Korken in eine Weste stecken

Eine Puppe hängt am Seil über einem Zuber und trägt eine Weste mit sechs Taschen. Man steckt Korken hinein und kurbelt sie hinunter. Im Wasser
rechnet das Spiel wirklich: Jeder Korken hebt dort, wo er steckt, jeder Säbel zieht dort, wo er hängt. Gut ist, wer aufrecht schwimmt und die Nase
über dem Wasser hat. Die anderen liegen schief, schauen nur bis zum Hut heraus oder sitzen auf dem Grund. Man zieht Korken aus dem Korb,
von Tasche zu Tasche oder tippt eine Tasche an. Der Tipp lässt eine Tasche leuchten, an der sich etwas ändern muss. Regeln:
`schwimmprobe_spiel.dart`, Bilder: `bild/schwimmzuber.dart`.

| Feld | Bedeutung |
| --- | --- |
| `puppen` | je `art` (`kartoffel`, `ruebe`, `sack`, `holz`), `name`, `text` (wenn sie dran ist), `gut` (wenn sie schwimmt), `korken` (wie viele im Korb liegen, sonst 4), `lasten` (`saebel`, `laterne`, `stiefel`, `eimer`, `fernrohr`, `orden`) |
| `wer` | wer daneben steht und redet |
| `anfang`, `ende` | was zuerst dasteht, was zuletzt auf einer Karte steht |
| `schief`, `tief`, `sinkt` | was gesagt wird, wenn sie auf der Seite liegt, die Nase unter Wasser oder ganz unten ist |

Im Fuß steckt Sand: Wer die Korken oben hat, steht ruhig, und auf die schwere Seite gehört einer mehr. Das geht auf (Klammer: Korken im Korb):
nichts (4), `saebel` (3), `laterne` (3), `fernrohr` (3), `stiefel` (4), `saebel,stiefel` (3), `laterne,stiefel` (3), `eimer,fernrohr` (3),
`saebel,orden` (3), `stiefel,fernrohr` (3), `fernrohr,orden` (3). Knapp: `eimer` (3), `laterne,orden` (3), `saebel,laterne` (4),
`saebel,fernrohr` (4), `laterne,eimer` (4). Nur ein oder zwei Wege: `stiefel,eimer`, `laterne,fernrohr`, `saebel,laterne,eimer` (alle 4). Nicht:
`saebel,eimer`, `eimer,fernrohr,orden`, `stiefel,eimer,orden`, `stiefel,eimer,fernrohr`.

## `spiegellicht`: eine Kerze und ein Saal voller Spiegel

Alle Lichter sind aus, eine einzige Kerze steht vor ihrem Hohlspiegel. Ihr Licht läuft durch den Saal, und jeder Spiegel, den es trifft, schickt es
weiter. Man tippt einen Spiegel an oder zieht ihn herum (am PC auch mit dem Rad), er dreht sich um ein Achtel. Wer ihn genau an der Kante trifft,
kommt an ihm vorbei. In den Wandspiegeln wird sichtbar, wer davorsteht: Das Bild kommt groß nach vorn, das Schild sagt, wer es ist. Geschafft ist es,
wenn das Licht auf dem Ziel liegen bleibt. Der erste Tipp lässt einen Spiegel leuchten, der noch falsch steht, der zweite dreht ihn. Auf hohen
Schirmen liegt der Saal gekippt, aus Reihen werden Spalten. Regeln: `spiegellicht_spiel.dart`, Bilder: `bild/spiegelsaal.dart`.

| Feld | Bedeutung |
| --- | --- |
| `karte` | eine Zeile je Reihe, ringsum Wand: `>` `<` `^` `v` die Kerze und wohin sie leuchtet, `0` bis `3` ein Spiegel (liegend, `/`, stehend, `\`), `a` bis `d` dasselbe festgeschraubt, `#` Wand oder Säule, `.` Boden, Großbuchstaben die Wandspiegel |
| `spiegel` | je Wandspiegel `id` (der Buchstabe), `wer` (eine Person) oder `was` (ein Ding, oder `neunter` für die Gestalt in weißer Maske und altem Umhang), `name`, `text`, `sagt` (wer den Text spricht), einer mit `ziel` |
| `wer`, `anfang`, `ende` | wer zuerst spricht, was zuerst dasteht, was zuletzt auf einer Karte steht |
| `verschwindet` | die Gestalt im Ziel ist nach einem Nicken fort, der Spiegel leer |

Zwölf mal sieben Kacheln füllen einen breiten Schirm gut. In der untersten Reihe hängt besser nichts, dort steht am PC die Meldung. `SpiegellichtSpiel.baue`
baut Säle, die aufgehen, und `loese` sagt, wie man zu einem Wandspiegel kommt.

## `doppellupe`: zwei Schriften vergleichen

Zwei Blätter liegen unter einem großen Glas mit einer Naht in der Mitte: links davon sieht man das eine, rechts davon das andere. Man schiebt
sie, oder tippt unten auf den kleinen Blättern einen Buchstaben an, bis links und rechts derselbe in der Mitte liegt. Dann fügen sich zwei
Hälften zu einem, die Naht fährt einmal darüber, und man sagt, ob beide gleich sind. Nur Buchstaben mit einem Fehler zählen. Zum Schluss
darf noch eine Zeile zu finden sein, die etwas verrät. Regeln: `doppellupe_spiel.dart`, Bilder: `bild/doppellupe.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer die Funde kommentiert, ohne: der Erzähler |
| `blaetter` | zwei: `name`, `text` (Zeilen mit Umbruch, höchstens neun zu 28 Zeichen), `papier` (`bogen`, `schild` auf schwarzem Umschlag, `karte`, `laus`, `buch`, `foto`), `schrift`: `hand` statt Maschine, `fehler`: mit Komma, etwa `e:haengt,N:ecke,.:loch3` |
| Fehler | `hoch`, `haengt`, `schief`, `ecke` (links oben abgebrochen), `loch` (Punkt durch das Papier), von Hand `haken` und `strich` (statt eines Punktes). Eine Zahl dahinter: nur jedes sovielte Mal |
| `paare` | je `zeichen`, `gleich` (sonst `false`: nur eins von beiden hat den Fehler), `gut`: was gesagt wird |
| `stelle` | `blatt` (`links`, `rechts`), `frage`, `zeile` (genau wie auf dem Blatt), `gut`; darf fehlen |
| `gewoehnlich`, `falsch` | was gesagt wird, wenn ein Buchstabe nichts verrät und wenn die Antwort nicht stimmt, der Reihe nach |
| `anfang`, `ende`, `holz` | was zuerst dasteht, was zuletzt auf einer Karte steht, Farbe des Tischs |

## `klebelade`: Tonband schneiden und kleben

Bis zu acht Karten hängen an der Schallwand, an jeder ein Röllchen Band. Man nimmt das Stück, das als Nächstes kommt, zieht es durch die
Klebelade, bis der gelbe Strich im schrägen Schlitz liegt, fährt mit der Klinge durch und reibt den Klebestreifen glatt. Dann läuft es auf die
Spule, man hört kurz hinein, und der Zeiger tanzt. Regeln: `klebelade_spiel.dart`, Bilder: `bild/klebelade.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer dabei zusieht und etwas dazu sagt |
| `stuecke` | in der richtigen Reihenfolge, vier bis acht: `id`, `text`: was auf der Karte steht, `gut`: was man hört, `frueh`: wenn es noch nicht dran war, `zeichen`: was mit gelbem Stift darauf gemalt ist (`gabel`, `duene`, `note`, `fernseher`, `blume`, `mond`, `gespenst`, `palme`), `klang`: Name aus `assets/klang` ohne Zahl, `verkehrt`: die glänzende Seite liegt oben, erst antippen, `zart`: nur langsam ziehen |
| `anfang`, `strich`, `reiben` | was zuerst dasteht, und was beim ersten Band in der Lade und beim ersten Kleben gesagt wird |
| `verkehrt`, `zart`, `daneben`, `ende` | was zu diesen Bändern gesagt wird, was, wenn der Strich noch nicht im Schlitz liegt, und was zuletzt auf einer Karte steht |

Die Klinge schneidet erst, wenn der Strich stimmt, kaputtgehen kann nichts. Antippen genügt auch: die Klinge schneidet, der Streifen wird fester.
Der erste Tipp zeigt die richtige Karte, danach erledigt jeder einen Handgriff.

## `zeitraffer`: ein Tag am Schreibtisch, und es fehlen Stücke

Ein Schreibtisch, dahinter ein Sekretär und ein Fenster, und das Ganze läuft wie ein alter Film, solange man an der Uhr dreht, vorwärts wie
rückwärts. An den Lücken bleibt die Uhr stehen, und man sieht nur kurz, was danach anders ist. Daneben liegen Karten mit Händen: eine alte mit
Ring, ein Schatten mit Schere, weiße Handschuhe. Wer die richtige nimmt, dreht weiter und sieht, was sie getan hat. Regeln:
`zeitraffer_spiel.dart`, Bilder: `bild/zeitraffer.dart`.

| Feld | Bedeutung |
| --- | --- |
| `von` | wann der Film beginnt, wie `16.00` |
| `schritte` | in der richtigen Reihenfolge, drei bis sieben: `was`: siehe unten, `um`: wann es fertig ist, `text`: was geschieht, `nachher`: was man hinter der Lücke sieht, `frueh`: wenn die Hand noch nicht dran war |
| `streifen` | die Wörter, die bei `schere` herausgeschnitten und bei `ordnung` gelesen werden |
| `anfang`, `ende` | was zuerst dasteht, und was zuletzt auf einer Karte steht |

| `was` | Was man sieht |
| --- | --- |
| `feder` | Ein Brief wird geschrieben und in den Sekretär gelegt |
| `schere` | Ein Schatten schneidet die Mitte heraus und legt sie obenauf |
| `suche` | Drei Schubladen gehen auf, alles gerät durcheinander |
| `ordnung` | Weiße Handschuhe räumen auf und halten den Streifen ins Licht |
| `tee` | Eine Tasse kommt, und der Brief wird noch einmal geschrieben |
| `donner` | Blitz, und das Gaslicht geht aus |
| `besuch` | Ein schwarzer Ärmel mit einer Taschenuhr, danach ist der Brief fort |

Jeder Schritt baut auf den vorigen auf (`Filmbild.von`), darum gehören sie in diese Reihenfolge. Auslassen darf man welche. Antippen der Uhr
lässt den Film von allein laufen, das Mausrad dreht auch. Der erste Tipp zeigt die richtige Hand, der zweite nimmt sie.

## `kuerzen`: eine Meldung, die niemand so lang hören will

Ein geteiltes Bild wie im alten Film: drüben sitzt jemand im Wohnzimmer mit dem Hörer am Ohr, hier liegen Zettel aus dem Notizbuch auf dem
Tisch. Man nimmt den Satz, der als Nächstes dran ist, und streicht mit dem Bleistift alle Wörter durch, die keiner braucht. Streicht man eins
zu viel, wird nachgefragt, und der Strich ist wieder weg. Bleibt nur noch der kurze Satz übrig, rückt er zusammen und geht durch die Leitung.
In der Mitte bricht sie einmal ab, dann klopft man auf die Gabel. Regeln: `kuerzen_spiel.dart`, Bilder: `bild/kuerzen.dart`.

Es geht auch ohne Telefon: Hinter einer offenen Tür zählt jemand Handschuhe und lauscht, am Pult prüft jemand mit zwei Brillen ein Formular,
und am Tisch gegenüber sind zwei Finger eine Schere. Bilder dazu: `bild/kuerzen_orte.dart`.

| Feld | Bedeutung |
| --- | --- |
| `ort` | `telefon` (sonst), `halle`, `amt`, `besuch`, `wache` (Telefon in einer verschneiten Wache um neunzehnhundert, die Zettel sind Pralinenpapiere) |
| `beliebig` | `true`: Die Zettel gehen in jeder Reihenfolge |
| `stumm` | `true`: Wer dort zuhört, sagt nichts. `gut`, `frueh`, `zulang` und `fehlt` werden dann erzählt |
| `wer`, `aussehen` | wer am anderen Ende ist. `aussehen` wie `look` in den Akten, nur wenn die Person sonst nirgends vorkommt |
| `saetze` | in der richtigen Reihenfolge, drei bis sechs: `id`, `lang`, `kurz`: Was übrig bleibt, Wort für Wort in derselben Reihenfolge, nur Satzzeichen dürfen anders sein, `gut`: was gesagt wird, wenn er durch ist, `frueh`: wenn er noch nicht dran ist |
| `fehlt` | Liste: was gesagt wird, wenn ein wichtiges Wort gestrichen ist |
| `streich` | was oben steht, während man streicht, sonst „Streich alles durch, was keiner braucht.“ |
| `anfang`, `zulang`, `weg`, `wieder`, `ende` | was zuerst dasteht, was beim ersten Zettel gesagt wird, was dasteht, wenn die Leitung abbricht, was gesagt wird, wenn sie wieder da ist, und was zuletzt auf einer Karte steht. Ohne `weg` bricht nichts ab |

Ob der kurze Satz im langen steckt, prüft `bauen.py` in beiden Sprachen. Tippen auf ein Wort streicht es auch. Der erste Tipp zeigt den richtigen
Zettel, der zweite nimmt ihn, und beim Streichen nimmt jeder drei Wörter weg.

## `drahtschatten`: Draht drehen, bis sein Schatten ein Bild wird

Auf dem Tisch stehen Knäuel aus Draht. Man hält eins vor die Lampe und zieht mit dem Finger, dann dreht es sich, und an der Wand dreht sich sein
Schatten mit. Aus genau einer Richtung wird daraus ein Bild, von hinten dasselbe im Spiegel. Je näher man ist, desto heller brennt die Lampe,
und das letzte Stück dreht sich der Draht von selbst. Zu jedem Bild gehört eine Zeile. Sind alle erkannt, klappt das Blatt auf, man zieht die
Zeilen in die richtige Reihenfolge und stempelt. Regeln: `drahtschatten_spiel.dart`, Bilder: `bild/drahtschatten.dart`, die Motive selbst:
`drahtmotive.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer`, `amt` | wer die Bilder kommentiert und wer am Ende die Reihenfolge prüft |
| `figuren` | in der richtigen Reihenfolge, drei bis sechs: `id`, `motiv`, `text`: die Zeile dazu, `gut`: was gesagt wird, wenn man es erkennt, `frueh`: wenn die Zeile beim Stempeln zu weit oben steht |
| `ordnen` | `false`: Nach dem letzten Bild ist Schluss, ohne Blatt |
| `kopf`, `anfang`, `ordnung`, `stimmt`, `ende` | was oben auf dem Blatt steht, was zuerst dasteht, was gesagt wird, wenn das Ordnen beginnt und wenn der Stempel sitzt, und was zuletzt auf einer Karte steht |

Motive: `hammer`, `grammophon`, `professor`, `kurbel`, `siegel`, `platte`, `haus`, `fisch`, `schluessel`, `kanne`, `schere`, `hut`, `katze`,
`schiff`, `brille`, `vogel`, `herz`, `schirm`. Ein neues ist eine Zeile in `Drahtmotive.alle`: ein paar Züge aus `eckig`, `weich`, `bogen` und
`kreis`, alles in einem Kreis mit dem Radius zehn. Das Knäuel entsteht daraus von selbst. Der erste Tipp dreht den halben Weg, der zweite ganz,
und beim Ordnen rückt jeder eine Zeile an ihren Platz.

## `magnettafel`: Zettel zurück an ihre Tafel hängen

An der Tafel stehen Zeiten, und an jede gehört ein Zettel mit einem Magneten. Ein paar sind heruntergefallen. Wo sie hingen, sieht man an dem,
was dort zurückblieb: ein Klecks Sahne, rußige Finger, eine Zeichnung mit Kreide. Man zieht jeden vom Boden an seinen Platz, das letzte Stück
zieht der Magnet. Ein falscher rutscht wieder ab, und jemand sagt, woran man seinen Platz erkennt. Hängen alle, tanzt jemand gegen die Wand,
und neun Sekunden lang schiebt man hoch, was ins Rutschen kommt. Was trotzdem fällt, hängt man danach in Ruhe wieder auf. Regeln:
`magnettafel_spiel.dart`, Bilder: `bild/magnettafel.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer`, `tanzt` | wem die Tafel gehört und wer am Ende dagegentanzt |
| `zettel` | in der Reihenfolge der Zeiten, fünf bis neun: `id`, `um`: was links davon an der Tafel steht, `text`, `bild`: ein Fundstück, `spur`: `sahne`, `leuchter`, `russ`, `akku` oder `hut`, `falsch`: was gesagt wird, wenn er am falschen Platz hängt, `gut`: wenn er richtig hängt. Ohne `spur` hängt er von Anfang an |
| `anfang`, `tanz`, `haengt`, `ende` | was zuerst dasteht, was gerufen wird, wenn der Tanz losgeht, was gesagt wird, wenn am Ende alles hängt, und was zuletzt auf einer Karte steht |

Eine neue Spur zeichnet man in `Tafelmaler._spur`, etwa zehn Einheiten breit und acht hoch. Mit Tasten nimmt man einen Zettel, geht zum Platz
und lässt ihn los. Beim Tanzen hält jede Taste den Zettel, der am weitesten unten ist. Der erste Tipp zeigt Zettel und Platz, der zweite hängt
ihn auf, und beim Tanzen hält er alles fest.

## `protokoll`: ein Protokoll auf der Schreibmaschine

Vor einem steht eine Schreibmaschine mit einem Blatt, und die Sätze liegen auf Zetteln durcheinander. Man nimmt den, der als Nächstes dran
ist. Er steckt dann am Halter, und zwei Hände tippen ihn: links tippen, rechts tippen, immer im Wechsel, mit zwei Daumen so schnell man
will. Zweimal dieselbe Seite zu schnell, oder beide zugleich, und die Typenhebel verhaken sich. Die streicht man wieder herunter. Kurz vor
dem Rand klingelt es, dann schiebt man den Wagen zurück. Irgendwann wird das Farbband blass, bis man an der Spule dreht. Der allerletzte
Punkt braucht Kraft: gedrückt halten, ausholen, loslassen. Regeln: `protokoll_spiel.dart`, Bilder: `bild/protokoll.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wem die Maschine gehört. Diese Person spricht, und es sind ihre Hände |
| `kopf` | was schon oben auf dem Blatt steht |
| `saetze` | in der richtigen Reihenfolge, drei bis acht: `id`, `text`: der Satz, am Ende mit Punkt, kein Wort länger als 30 Zeichen, `gut`: was gesagt wird, wenn er dasteht, `frueh`: wenn er noch nicht dran ist. Der letzte ist am besten der kürzeste |
| `anfang`, `rand`, `klemmt`, `trocken`, `zart`, `ende` | was zuerst dasteht, was gesagt wird, wenn man über den Rand tippt, wenn Hebel sich verhaken, wenn das Band blass ist und wenn der letzte Punkt zu zart war, und was zuletzt auf einer Karte steht |

Das Blatt hat 34 Zeichen je Zeile, umbrochen wird von selbst. Ein Anschlag schreibt drei Zeichen. Das Band reicht für etwa zweihundert, es
wird also bei sieben Sätzen einmal müde. Am PC darf man auf der richtigen Tastatur tippen: Jeder Buchstabe ist ein Anschlag, die
Eingabetaste schiebt den Wagen. Mit Pfeilen oder einer einzigen Taste geht es auch. Der erste Tipp lässt den richtigen Zettel leuchten, der
zweite tippt ihn, und mitten im Satz tippt ein Tipp ihn zu Ende.

## `diktat`: jemandem etwas diktieren, der langsam schreibt

Oben sitzt jemand am Tisch und schreibt, darunter oder daneben liegt sein Blatt groß da, mit seiner Hand und dem Bleistift. Unten liegen
Zettel mit Stichworten durcheinander. Man nimmt den, der als Nächstes dran ist, und spricht den Satz Stück für Stück vor: tippen, warten,
bis der Stift steht, wieder tippen. Ein Stück im Voraus behält er, bei zweien winkt er ab. Schweigt man zu lange, setzt er mitten im Satz
einen Punkt, der immer dicker wird. Und manches Wort kommt falsch bei ihm an: Das tippt man auf dem Blatt an, gleich oder später. Erst
wenn alles stimmt, kommt der letzte Punkt. Regeln: `diktat_spiel.dart`, Bilder: `bild/diktat.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer schreibt. So sieht er aus, und mit dieser Stimme spricht er. Eine Mütze liegt auf dem Tisch |
| `saetze` | in der richtigen Reihenfolge, drei bis acht: `id`, `kurz`: das Stichwort auf dem Zettel, `text`: der Satz, `hoert`: was davon ankommt, derselbe Satz, in dem genau ein Wort anders ist, `gut`: was er sagt, wenn der Satz richtig dasteht, `frueh`: was er sagt, wenn der Satz noch nicht dran ist |
| `kopf` | was oben auf dem Blatt steht |
| `anfang`, `schnell`, `halb`, `offen`, `ende` | was zuerst dasteht, was er sagt, wenn man zu schnell spricht, wenn man mitten im Satz schweigt und wenn am Schluss noch etwas falsch ist, und was zuletzt auf einer Karte steht |
| `ort` | wo er sitzt: ohne Angabe in einem Gewölbe, `pforte` ist ein Pförtnerhaus im Winter mit Kurbeltelefon und Schlüsselbrett |
| `falsch` | was er sagt, wenn man auf ein richtiges Wort zeigt, der Reihe nach |

In Stücke geteilt wird von selbst: zwei bis vier Wörter, nach einem Komma ist immer Schluss. Der erste Tipp lässt den richtigen Zettel oder
das falsche Wort leuchten, der zweite nimmt ihn oder verbessert es. Während des Diktierens spricht ein Tipp den Satz zu Ende.

## `dienst`: einen Abend mit fremden Händen nachgehen

Eine Taschenuhr zeigt, wie spät es ist, und auf einem Blatt stehen acht Zeilen durcheinander. Man nimmt die Zeile, die zu dieser Stunde
gehört, und dann geht das Zimmer dazu auf: Man sieht nur die eigenen Hände in weißen Handschuhen und tut, was in der Zeile steht. Danach
steht sie mit Tinte und Uhrzeit oben auf dem Blatt, und die Uhr rückt weiter. Die Handschuhe behalten, was sie berührt haben. Regeln:
`dienst_spiel.dart`, Bilder: `bild/dienst.dart`.

| Feld | Bedeutung |
| --- | --- |
| `kopf` | was über dem Blatt steht, etwa der Wochentag. Die Uhrzeit kommt von selbst dazu |
| `zeilen` | in der richtigen Reihenfolge, drei bis acht: `id`, `was`: das Zimmer, `um`: die Uhrzeit wie `11.05`, `text`: was auf dem Blatt steht, `gut`: was dasteht, wenn es getan ist, `frueh`: wenn die Zeile noch nicht dran war, `nie`: wenn man nach dem greift, was liegen bleiben soll |
| `anfang`, `klirrt`, `ende` | was zuerst dasteht, was, wenn jemand mit dem Schlüsselring zu schnell geht, und was zum Schluss auf einer Karte steht |

| Zimmer | Was man tut | Was liegen bleibt |
| --- | --- | --- |
| `tee` | die Kanne zur Tasse tragen, eingießen, ein Stück Zucker | das Milchkännchen |
| `loeffel` | zwölf Löffel nebeneinander auslegen | die Dose mit dem Lappen |
| `schluessel` | mit dem Ring durch die Halle, langsam, sonst klirrt er | |
| `donner` | stillhalten, bis es dunkel ist | |
| `lampen` | eine Kerze zu vier von fünf Lampen führen | die Lampe in der Mitte |
| `silber` | ein Messer blank reiben und zu den anderen legen | |
| `kissen` | ein Kissen aufschütteln, vor das Feuer tragen, davor knien | |
| `klopfen` | zweimal anklopfen, in neuen Handschuhen | |

Ein neues Zimmer braucht eine Zeile in `Dienstmotiv` mit seinen Griffen (`Traegt`, `Reibt`, `Klopft`, `Wartet`, `Weckt`) und zwei
Funktionen in `Dienstmaler`: was stillsteht (`zimmer`) und was sich rührt (`dinge`). Ein Zimmer ist 60 mal 46 Einheiten groß, alles
Wichtige gehört zwischen 6 und 54, weil hohe Bildschirme die Ränder abschneiden. Der erste Tipp lässt die richtige Zeile leuchten, der
zweite nimmt sie, und im Zimmer tun es die Hände von selbst.

## `souffleur`: flüstern und schweigen

Jemand steht auf der Bühne, spielt eine Stelle vor und bleibt dann hängen. Man sitzt darunter im Kasten, und die Karten mit den Sätzen
liegen durcheinander. Man sieht hin, was gespielt wird, nimmt die Karte dazu und hält den Finger ans Ohr, bis der ganze Satz angekommen
ist. Das Ohr geht dabei auf und ab, und was danebengeht, fällt auf die Bretter. Nach ein paar Wörtern merkt man oben, ob der Satz
hierhergehört. An einer Stelle hängt niemand: Da ist eine Pause, und wer flüstert, bekommt einen Finger auf den Lippen zu sehen.
Regeln: `souffleur_spiel.dart`, Bilder: `bild/souffleur.dart`.

| Feld | Bedeutung |
| --- | --- |
| `wer` | wer spielt. Die Sätze spricht diese Stimme |
| `karten` | in der richtigen Reihenfolge, drei bis acht: `id`, `text`: der Satz, `geste`: was dazu gespielt wird, `tut`: was dabei dasteht, `falsch`: was dasteht, wenn man diese Karte an der falschen Stelle flüstert, `pause`: danach schweigen alle |
| `falsch` | Sätze für alle Karten ohne eigenes `falsch`, der Reihe nach |
| `anfang`, `psst`, `ende` | was zuerst dasteht, was, wenn man in die Pause flüstert, und was zum Schluss auf einer Karte steht |

Gesten: `fenster` (zwei Flügel aufdrücken und horchen), `drohen` (Faust oben, Finger auf alle), `werben` (Arme weit auf, niemand
kommt), `ablegen` (etwas Unsichtbares weglegen, dann leere Hände), `krone` (die Papierkrone abnehmen, sie bleibt danach unten), `platz`
(zur Seite rücken und auf die Mauer klopfen), `horchen`, `schwoeren`. Eine neue braucht eine Zeile in `Buehnengeste` und einen Fall in
`_geste`. Der erste Tipp lässt die richtige Karte leuchten, der zweite flüstert sie.

## `dunkelgang`: jemandes Weg nachgehen

Aus den Augen von jemand anderem geht man zehn Schritte durch einen Keller, links, rechts, immer auf den Fuß tippen, der dran ist.
Bei sechs schiebt man eine Klappe auf, und das Licht geht aus. Danach kommt eins nach dem anderen: Jemand rennt in einen hinein, man
dreht sich, bis man Kerzen sieht, geht darauf zu, wird am Gurt festgehalten, reißt sich mit drei Rucken los und greift nach einem
Halt. Wonach man auch greift, es ist nicht da, bis auf den Leuchter. Dann zieht man einen Schlüsselbund vom Haken, läuft, steckt ihn
in ein Brot und hält eine Hand, bis es wieder hell ist. Falsch machen lässt sich nichts, und genau darum geht es. Regeln:
`dunkelgang_spiel.dart`, Bilder: `bild/dunkelgang.dart`.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `wer`, `packt`, `haelt` | Personen des Kapitels: durch wessen Augen man sieht, wer den Gurt festhält, wessen Hand am Ende da liegt |
| `gaeste` | bis zu sechs Personen, die am Anfang links und rechts stehen, von vorn nach hinten |
| `stationen` | je eine mit `id` und `text`: `aufbruch`, `klappe`, `stoss`, `licht`, `gurt`, `greifen`, `schluessel`, `brot` |
| `anfang`, `acht` | was zuerst dasteht, und was beim achten Schritt |
| `satz` | ein Satz, der beim Losreißen immer größer im Raum steht |
| `fort` | was dasteht, wenn die Hand zum ersten Mal ins Leere greift |

Ein Tipp führt das Stück, in dem man gerade ist, von allein zu Ende. Wer nur lange zögert, wird beim Stolpern und beim Greifen
ebenfalls weitergetragen.

## `knuell`: zerknüllte Briefe

Drei bis sechs Papierknäuel, darin die Anläufe zu einem Brief. Antippen holt eins in die Mitte. Dann zieht man es von der Mitte nach
außen auseinander (zu schnell, und es reißt), und streicht die Falten zum Rand hin glatt. Zur Mitte hin schiebt man sie nur
zusammen. Auf jedem Blatt steht ein Satz, der stimmt, und einer oder zwei, die etwas weglassen oder es auf andere schieben. Der
richtige löst sich und kommt in den Brief. Zum Schluss bringt man die Sätze in die richtige Reihenfolge und lässt vorlesen: Es
stockt am ersten, der zu früh kommt, und was davor liegt, bleibt. `"stil": "palazzo"` legt Gänsekiel und Streusand auf den Tisch
statt Rotstift und Radiergummi (dann nur Papier `skizze` oder `serviette`). Regeln: `knuell_spiel.dart`, Bilder: `bild/knuell.dart`.

Das Papier ist ein Netz aus Dreiecken mit dem fertigen Blatt als Bild darauf. Schrift und Falten verziehen sich deshalb von selbst
mit. Ein neues Papier braucht nur eine Zeile in `Knuellpapier` und einen Fall in `Knuellmaler._grund`.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `blaetter` | in der Reihenfolge des Briefs: `id`, `papier` (`karo`, `linie`, `serviette`, `skizze`, `tuete`, `quittung`), `text`: der Satz, der stimmt, `gut`: was jemand dazu sagt, `frueh`: was jemand sagt, wenn er im Brief zu früh kommt (beim ersten nicht nötig), `falsch`: Liste mit `text` und `sagt` |
| `fremde` | Blätter ohne Satz, mit einem Drachen darauf: `id`, `papier`, `text`: was jemand dazu sagt |
| `unterschrift` | wer am Ende unterschreibt |
| `anfang`, `reisst`, `gegen` | was zuerst dasteht, was beim ersten Riss gesagt wird, und was, wenn man die Falten zusammenschiebt |

Jeder Tipp tut den nächsten Schritt gleich mit: aufziehen, glatt streichen, einen falschen Satz durchstreichen, einen Satz an
seinen Platz legen.

## `kette`: jeder an seinen Platz

Vier bis acht Leute an einem Kabel, oder hintereinander im Dunkeln. Antippen: Jemand sagt, wo er stehen will. Ziehen: Er geht
dorthin, und die anderen rücken nach. „Anpacken“ geht von vorn nach hinten durch, bis zum Ersten, der falsch steht. Wer davor
steht, hält ab da fest und bleibt. Am Anfang steht niemand richtig. Regeln: `kette_spiel.dart`, Bilder: `bild/kette.dart`.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `bild` | `kabel` (Vorraum bei Schnee, vorn die Rolle, hinten die Studiotür) oder `schacht` (Schachfiguren in einem Modell, vorn ist ein Platz frei, und am Ende fasst dort jemand hin) |
| `leute` | in der richtigen Reihenfolge: `id` (wer es ist), `name`, `wunsch` (was er beim Antippen sagt), `falsch` (was geschieht, wenn er der Erste am falschen Platz ist; der Vorderste ist das nie), `text`, wenn er hält; `gruppe: true` für ein paar Leute auf Klappstühlen; im Schacht `figur`: `turm`, `bauer`, `springer`, `laeufer`, `dame`, `koenig`, mit `-dunkel` in dunklem Holz |
| `anfang`, `falsch` | was zuerst dasteht, und was jemand sagt, wenn einer kein eigenes `falsch` hat |

Die Wünsche zusammen dürfen nur eine Reihenfolge zulassen. Im Rätselkabinett zählt das `kettenReihen` in `lib/kabinett/logik.dart` nach.

## `streifen`: Papier zusammenfügen

Ein Text in Streifen. Zwei, die aufeinanderfolgen, haben dieselbe Risskante: Schiebt man sie aneinander, rasten sie ein und
bleiben zusammen, und man bewegt sie ab da gemeinsam. Antippen liest einen Streifen vor. Zum Schluss wird alles am Stück gelesen.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `zeilen` | drei bis neun, in der richtigen Reihenfolge |
| `bild` | `hand`, `maschine` (das kleine e hängt), `zettel`, `asche`, `kopie`, `loesch` (durchgepaust, gegen eine helle Scheibe), `urkunde`, `rolle` (Nadeldrucker mit Lochrand, die Uhrzeit davor ist verlaufen) oder `ablauf` (Sendeablauf, zerknüllt und glatt gestrichen, mit roten Haken) |
| `spiegel` | `true`: Alles liegt in Spiegelschrift da, antippen dreht um |
| `heikel` | `true`: Wer zu schnell zieht, bricht etwas ab. Dazu `bricht`, was jemand dann sagt |
| `anfang`, `falsch` | was zuerst dasteht, und was jemand sagt, wenn dreimal nichts gepasst hat |

## `taschenuhr`: eine Uhr aufmachen

Eine silberne Taschenuhr von hinten und ein Taschentuch daneben. Krone herausziehen, Deckel an der Kerbe aufhebeln, die
Feder am Sperrrad Klick für Klick entspannen, drei Schrauben lösen, das Werk auf das Taschentuch legen. Niemand sagt die
Reihenfolge, man fasst an und merkt es. Wer an der Feder zu schnell dreht, verliert ein Stück. Antippen geht überall auch.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `anfang` | was geschieht, sobald man sie anfasst |
| `schritte` | zu `krone`, `deckel`, `feder`, `schrauben`, `werk`: `text` (der Zettel, kommt als Tipp) und `gut` |
| `zufrueh` | was jemand sagt, wenn `deckel`, `schrauben` oder `werk` noch nicht dran sind, und bei `eile` |

## `kochen`: ein Rezept, das niemand richtig verrät

Topf, Eimer oder Schüssel auf dem Feuer, daneben die Zutaten durcheinander. Man nimmt, was als Nächstes hineingehört, und
macht es von Hand. Gerührt wird im Kreis, bis die Schlieren verschwunden sind, zu schnell spritzt es, zu lange still brennt
es an. Beim Zwiebelschneiden kommen die Tränen, dann sieht man eine Weile nichts. Antippen geht überall auch.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `gefaess`, `ort` | `topf`, `eimer`, `schuessel` und `kueche`, `zelt`, `grabung` |
| `feuer` | `true`: Wer sechs Sekunden nicht rührt, dem setzt es an |
| `schritte` | das Rezept in der richtigen Reihenfolge, `mit: true` heißt gleichzeitig mit dem vorigen |
| `anfang`, `tipps`, `rufe` | was zuerst dasteht, die Tipps der Reihe nach, und was jemand bei `eile`, `erst`, `brennt`, `weint`, `nachsehen`, `spaeter` sagt |

Ein Schritt hat `id` (davon hängt das Bild ab: `zwiebeln`, `kurkuma`, `linsen`, `wasser`, `zitrone`, `koriander`, `harz`,
`pulver`, `oel`, `mehl`, `milch`, `kakao`, `zucker`, `vanille`, `butter`, `salz`, `tuch`, `platte`, `deckel`), `name`, `text`, `gut`, `frueh` und eine `tat`:

| `tat` | Was man tut |
| --- | --- |
| `schneiden` | auf dem Brett klein schneiden, `anzahl` Zwiebeln zu je vier Schnitten |
| `hinein` | hineinfallen lassen |
| `streuen`, `giessen`, `pressen` | über dem Topf schütteln, kippen, ausdrücken |
| `ruehren`, `kneten` | ein eigener Schritt ohne Zutat, `runden` weit; jede andere Zutat kann danach auch `runden` haben und mit `tempo` langsamer gerührt werden wollen (Runden je Sekunde) |
| `formen` | `anzahl` Fladen auf die Platte legen |
| `deckel` | zudecken und `sek` Sekunden nicht nachsehen |

Neue Zutat: Bild in `Kochbild.ding`, Farbe in `Kochstoff.alle` (`lib/handgriffe/bild/kochstelle.dart`).

## `maschine`: etwas Altes in Gang setzen

Eine Maschine von vorn, jedes Teil lässt sich so bewegen, wie es aussieht. Die Reihenfolge verrät ein Schild oder ein
Zuruf, meistens nicht ganz. Was noch nicht dran ist, klemmt, und jemand sagt etwas dazu. Antippen geht überall auch.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `bild` | `notstrom` (nur mit Taschenlampe: `hahn`, `klappe`, `kurbel`, `hebel`), `seilbahn` (`riegel`, `glocke`, `bremse`), `aufzug` (`kurbel`, `welle`, `bremse`, `tuer`), dazu alle unter `handwerk` |
| `wer` | wer im `aufzug` steckt |
| `schritte` | der Reihe nach: `id`, `teil` (sonst gilt `id`), `art`, `text`, `gut`, `frueh` |
| `anfang`, `tipps`, `rufe` | was zuerst dasteht, die Tipps der Reihe nach, und was jemand bei `eile`, `laeuten`, `lahm`, `ungeduld`, `zukurz`, `zuweit`, `spaeter` sagt |

| `art` | Was man tut |
| --- | --- |
| `ziehen` | bis `nach` (1 oder 0) schieben; mit `langsam: true` rutscht es zurück, wenn man reißt |
| `drehen`, `kurbeln` | `mal` Umdrehungen; mit `kraeftig: true` zählt nur, was Schwung hat, und Loslassen fängt von vorn an |
| `laeuten` | `mal` am Seil ziehen, mit Pause dazwischen |
| `warten` | `sek` Sekunden nichts anfassen; heißt der Schritt `antwort`, läutet es dabei dreimal zurück |
| `halten` | es fährt und zählt, solange die Bremse offen ist; bei `bei` muss sie zu sein, ein paar Zähler auf oder ab |

Neue Maschine: eine Klasse wie `Notstrom` in `lib/handgriffe/bild/`, mit `teile` für hoch und quer, und eine Zeile in
`Maschinenbild.von`.

## `handwerk`: etwas mit den Händen machen

Derselbe Handgriff wie `maschine`, mit denselben Feldern, nur steht in der Hilfe etwas anderes. Beide verstehen alle
`art`en; ein `bild` gehört zu keinem von beiden fest (`abfahrt` läuft als `maschine`). Dies ist der erste Griff, wenn eine
Liste „Bring die Schritte in die richtige Reihenfolge“ zu etwas werden soll, das man tut: Es fehlt dann nur ein Bild.

| `art` | Was man tut |
| --- | --- |
| `tragen` | das Stück nehmen und an seinen Platz bringen; mit `langsam: true` fällt es zurück, wenn man rennt |
| `wischen` | über alle Stellen fahren, bis nichts mehr da ist (die letzten paar Krümel zählen nicht) |
| `druecken` | `sek` Sekunden drücken und nicht loslassen, sonst von vorn (Ruf `los`); dreimal antippen genügt auch |
| `klopfen` | `mal` antippen |

`teil` darf eine Liste sein (`nagel1,nagel2`, ohne Leerzeichen): Dann gehören alle zum selben Schritt, egal in welcher
Reihenfolge. Teile des Bildes, die in keinem Schritt vorkommen, darf man auch anfassen. Sie sagen den Ruf mit ihrem Namen,
sonst „Das gehört nicht dazu“.

| `bild` | Teile |
| --- | --- |
| `uhrwerk` | `platte` (wischen), `federhaus`, `rad1` bis `rad3`, `unruh`, `blatt`, `schraube1`, `schraube2` (drehen), `kurz`, `lang`; `uebrig` |
| `kaminfeuer` | `klappe`, `scheit1` bis `scheit3`, `spaene`, `schachtel`, `streichholz`, `foen`, `abzug` (druecken); `nass1`, `nass2` |
| `abfahrt` | `gast1` bis `gast8` (klopfen, Gesichter aus `gaeste`), `gurt`, `bremse`, `laterne`, `pfeife`, `boden` |
| `bandgeraet` | `spule`, `anfang`, `schlitz` (beide ziehen), `wickel` (drehen), `taste1` bis `taste6` (klopfen; mit `taste3` läuft es) |
| `bogentuer` | `schramme`, `staub` (wischen), `oel`, `ranke`, `nagel1`, `nagel2`, `loch1`, `loch2` (druecken) |
| `ritterhelm` | `schulter` (klopfen), `riemen`, `schnalle`, `helm`, `heben` (alle ziehen) |
| `handtuchschwan` | `tuch` (wischen), `oben`, `unten`, `hals`, `kopf` (alle ziehen), `schwan` (tragen; beim `warten` danach kommen drei andere dazu) |
| `bechertablett` | `zettel` (tragen), `links`, `rechts` (klopfen), `heben` (ziehen), `tablett` (tragen); `wackler`, `stein` |
| `kistenstapel` | `glocken`, `porzellan`, `kaese`, `buecher`, `naehmaschine`, `amboss`; `koffer` |
| `sturmlaken` | `du`, `laken`, `alle`, `riegel` (alle ziehen), `arm` (druecken); `deck` |
| `erstehilfe` | `schulter`, `helfer` (klopfen), `brust` (druecken), `seite` (ziehen), `decke`, `erbsen`, `wickel` (tragen), Gesichter aus `wer` und `gaeste`; `lampe`, `pfleger`, `muetze` |
| `neonschild` | `aus`, `an` (ziehen), `wasser` (wischen), `draht`, `theodora` (tragen), `schraube` (drehen), `deckel` (ziehen); `klemme1`, `eidechse` |
| `kerzenprobe` | zwei gleiche Stundenkerzen auf einem Tischchen: `stumpf` (die umgefallene aufheben), `neue` (aus dem Kasten holen; beide tragen), `russ` (wischen), `faden` (ziehen: vom Rand der alten hinüber zur neuen), `zaehlen` (ziehen: abwärts bis zum Faden, ein Zähler läuft bis zwanzig mit), `kante` (druecken: hier fehlt ein Stück); `garn`, `eule` |
| `maskentisch` | der Werktisch einer Maskenmacherin: `papier1` bis `papier3`, `leim` (den Pinsel eintauchen), `band` (alle tragen), `glatt`, `weiss` (wischen), `auge1`, `auge2`, `heben` (ziehen); `brot`, `sonne` |
| `zuckerrose` | ein Maltisch von oben: `rosa`, `gruen` (tragen: den Pinsel eintauchen), `kern`, `blatt1` bis `blatt5` (das dritte läuft andersherum), `stiel`, `laub` (alle ziehen), `dorn` (klopfen, dreimal), `tau` (druecken); `wasser` |
| `marmortisch` | ein Marmortisch von oben: `topf` (ziehen: ausgießen), `breit` (wischen: ausstreichen), `links`, `rechts`, `oben`, `unten` (ziehen: in die Mitte schaben), dasselbe noch einmal mit `breit2`, `links2` bis `unten2`, `probe` (tragen: einen Klecks auf das Papier; danach mit `warten`, bis er glänzt); `gurke`. Bei jedem Handgriff klingt ein Takt Walzer |
| `nikolausmuetze` | ein Nikolaus mit Hasenohren und ein Bogen rotes Papier: `falz`, `schere` (ziehen), `stern` (tragen), `fest` (druecken), `muetze` (tragen: aufsetzen), `ohr` (klopfen: das eine, das herausschaut); `schwanz` |
| `rasierspiegel` | ein beschlagener Spiegel und ein falscher Bart: `glas` (wischen), `pinsel` (tragen: Leim auf die Lippe), `bart` (tragen; danach hängt er schief), `fest` (druecken), `braue1`, `braue2`, `hut` (tragen), `zwirbel` (ziehen: eine Bartspitze nach oben); `laterne`, `seife`. Je fertiger der Bart, desto tiefer duckt sich der Nachtwächter im Spiegel |
| `waechteruhr` | eine Wächteruhr, eine Laterne und ein Papier voller Löcher: `schluessel` (tragen), `schloss` (drehen, `mal=1`), `deckel` (ziehen), `scheibe` (tragen: vor die Laterne), `dreh` (drehen, `mal=0.5`: bis der Nebel oben steht), `einzeln`, `haufen` (klopfen, `mal=1`), `luecke` (druecken); `maerz` hängt nur daneben. Die Löcher der Nacht stehen in `bild/waechteruhr.dart` |
| `schokoboden` | ein Fußboden unter fester Schokolade, von oben: `waerme` (druecken: den Spachtel über die Laterne), `kante1`, `kante2`, `quer1`, `quer2` (ziehen: schneiden), `tafel1` bis `tafel3` (tragen: abheben), `krumen` (wischen), `faden` (klopfen, `mal=1`: der Abdruck, der am besten zu lesen ist). Darunter liegen Stiefelspuren hinein und hinaus |
| `grosserhahn` | der große Hahn am Schokoladenkessel: `rad` (drehen, `mal=0.5`), `laterne` (tragen), `waerme` (druecken), `knopf` (tragen: auf das Tuch), `reiben` (wischen), `wenden` (klopfen, `mal=1`); `glocke` klingelt immer |
| `feuerklappe` | die Feuerung vom Dampfkessel, für zwei: `klappe` (ziehen, zum Schließen noch einmal mit `nach=0`), `kohle1` bis `kohle4` (tragen: eine Schaufel du), `er1` bis `er4` (`warten`: eine Schaufel er), `zug` (drehen). Der Zeiger steigt mit jeder Schaufel |
| `kesselbauch` | derselbe Dampfkessel, aber kalt und voller Kohle: `klappe` (ziehen, zum Schließen noch einmal mit `nach=0`), `fuhre1` bis `fuhre4` (tragen: Finchens Schleife, Rosalies Rose, Eugenies zwölf Stück, Florentins Karte, der Reihe nach), `ruettel` (drehen), `asche` (ziehen), `spaene`, `scheit1`, `scheit2` (tragen), `zug` (drehen, `mal=0.5`), `streichholz`, `kohle` (tragen: eine einzige Schaufel), `glut` (`warten`: das Feuer wächst und der Zeiger steigt) |
| `eisrohr` | ein gefrorenes Rohr im Flur: `horch1`, `horch2` (klopfen: es klingt), `horch3` (klopfen: es klingt nicht), `reif` (wischen), `hand` (druecken), `valentin`, `finchen`, `rosalie`, `florentin`, `eugenie`, `philippa`, `balduin`, `kaspar` (klopfen, `mal=1`: die Hand kommt dazu), `alle` (`warten`: es taut), `antwort` (`warten`: es klopft von weit her). An der Wand kleben die Hände der Kinder aus Kapitel 7 |
| `schuhreihe` | acht Paar Schuhe im Flur, von oben: `valentin`, `rosalie`, `kaspar`, `eugenie`, `finchen`, `florentin`, `balduin`, `philippa` (klopfen, `mal=1`: umdrehen und die Sohlen ansehen) |
| `rohrkiste` | eine Kiste voller Ofenrohre: `dick` (klopfen, `mal=1`: das eine, das nicht klingt), `lappen` (ziehen), `buendel` (tragen: auf den Sack), `schnur`, `zipfel1`, `zipfel2` (ziehen), `russ` (wischen: ein blaues Buch); `rohr1` bis `rohr8` klingen beim Anfassen, jedes anders (am Handy sind es sieben) |
| `zweiplaene` | zwei Baupläne vor einem Fenster: `vorhang`, `falte1`, `falte2` (ziehen), `neu`, `alt` (tragen: an die Scheibe), `sonne` (`warten`, etwa `sek=6`: die Sonne geht auf und zeigt, was zusammengehört), `stall` (klopfen, `mal=1`). `sonne` und `stall` müssen auch so heißen. `+zettel` mit vier Zeilen: was auf dem alten Plan steht und drei von dem neuen |
| `zettelriss` | ein Brief, den man in der Mitte durchreißt: `falz` (ziehen, später noch einmal mit `nach=0`), `daumen` (ziehen), `riss` (ziehen, `langsam=ja`), `wenden` (klopfen, `mal=1`), `feder` (tragen: ins Tintenglas), `zeile1`, `zeile2` (ziehen: schreiben). `+zettel` mit sechs Zeilen: zwei oben, zwei unten, zwei auf der Rückseite |
| `knopfnaht` | eine Weste, der ein Knopf fehlt: `faden` (tragen: ins Nadelöhr), `knopf` (tragen), `stich` (klopfen, `mal=4`), `wickeln` (drehen), `fest` (ziehen), `ab` (klopfen, `mal=1`: abbeißen), `zu` (ziehen: zuknöpfen) |

Neues Bild: wie bei `maschine`. In `Maschinenteil` stehen `weg` (wohin), `naehe` (wie genau man trifft) und `flecken` (was
wegmuss). Dazu gibt es `da` (gibt es das Teil schon oder noch), `statt` (Wer den Pinsel nimmt, meint die Platte), `klang`,
`antwort` (wie es klingt, wenn es zu früh ist), `rohrton` (ein Ton für Teile, die nicht dazugehören) und `dauer` (was weiterläuft). Jede Stufe eines Bildes ansehen: `SZENE='content/ermittlung/…/04.json|r_x' flutter test tool/bild/handwerk_stufen_test.dart`. `test/handgriffe/handwerk_test.dart` spielt
jedes Handwerk aus den Kapiteln von selbst durch, mit der Hand und nur mit Antippen, am Handy und am PC.

## `chemie`: eine Probe im Reagenzglas

Auf dem Tisch stehen ein Gläschen, ein Reagenzglas, eine Kerze, eine braune Flasche und Papierstreifen. Jedes Ding
nimmt man in die Hand und hält es dorthin, wo es gebraucht wird. Antippen genügt auch, dann findet die Hand den Weg allein.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `schritte` | der Reihe nach: `id`, `text` (kommt auch als Tipp), `gut`, `frueh` |
| `bis` | bis wohin gezählt wird, sonst 20 |
| `anfang`, `tipps`, `rufe` | wie bei `maschine`; Rufe: `warm`, `einer`, `nass`, `brodelt`, `zuviel`, `eile`, `spaeter` |

| Schritt | Was man tut |
| --- | --- |
| `tee` | das Gläschen über das Glas halten, bis alles drin ist |
| `flamme` | das Glas über die Flamme halten, bis es dampft, und zurückstellen; zu nah kocht es über |
| `tropfen` | genau einen Tropfen fallen lassen; beim zweiten geht es von vorn los |
| `zaehlen` | tippen oder die Hand liegen lassen; wer hetzt, bleibt stehen |
| `papier` | eintauchen, warten, herausziehen |

## `regler`: ein schwerer Regler am Mischpult

Schwarzes Blech, weiße Griffe, ein beleuchtetes Zeigerinstrument und eine Uhr. Man schiebt den Regler ganz rechts
hoch. Er geht schwer und kommt nur langsam nach. Am anderen Ende atmet jemand, mal lauter, mal leiser, und die Nadel
atmet mit. Steht sie im Grünen, wenn der Sekundenzeiger oben ankommt, ist es geschafft; sonst läuft er noch einmal an.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `schilder` | Beschriftung der Regler, kurz (Zahlen); der letzte ist der richtige |
| `hoert` | was man hört, sobald er offen ist |
| `pfeift` | was bei zu viel geschieht |
| `nochmal` | was jemand sagt, wenn der Zeiger oben ist und die Nadel nicht im Grünen steht |

## `vermittlung`: eine alte Telefonvermittlung

Ein Klappenschrank aus Nussbaum und Messing. Oben blinken Lämpchen: Antippen heißt hineinhorchen, dann hört man,
wer dran ist und wohin er will. Die Schnur zieht man nach unten in den richtigen Anschluss (oder tippt erst oben,
dann unten). Zwei blinken gleichzeitig; ist einer versorgt, kommt der nächste. Mit `kurbel` ruft man zum Schluss
selbst an und dreht die Kurbel dreimal herum.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `leitungen` | je `id`, `name` (Schild), `ruf` (was man hört), `nach` (Anschluss; ohne: wartet, sobald jemand zugehört hat), `gut` |
| `anschluesse` | je `id`, `name` (leer: kein Schild), `falsch` (was dort ein falscher Anrufer auslöst) |
| `kurbel` | was jemand sagt, bevor man kurbelt; ohne gibt es keine Kurbel |

## `giessen`: eine vertrocknete Pflanze retten

Ein Tontopf mit harter, rissiger Erde, darin eine Tomate, die alles hängen lässt. Gedrückt halten gießt
dorthin, wo der Zeiger ist. Trockene Erde nimmt zuerst kaum Wasser an: Es steht, läuft in die Senken und
sinkt langsam ein. Je feuchter sie ist, desto schneller trinkt sie. Wer zu lange auf eine Stelle gießt,
gießt über den Rand, und wer nur noch Schlamm gießt, hört, dass es woanders trocken ist. Klumpen zerfallen
im Wasser, unter dem Strahl schneller. Ist alles satt, richtet sich die Pflanze auf und blüht, und was in
der Erde steckt, liegt frei. Dann tippt man es an. Scheitern kann man nicht. Ein Tipp gießt ein paar
Sekunden von allein an der trockensten Stelle.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id` | wie oben |
| `funde` | je `id`, `was`, `titel`, `text`, `gross`, `farbe` wie bei der Nahaufnahme; `x`, `y` von 0 bis 100 auf der Erde |
| `funde[].klumpen` | liegt unter einem Klumpen und kommt heraus, sobald er zerfällt |
| `funde[].schief` | ein Schild, das von Anfang an schief in der Erde steckt und gerade steht, sobald man es gelesen hat |
| `funde[].noetig` | `false`: darf man übersehen |

## `schleifen`: eine Schere stumpf machen

Ein Schleifstein mit Pedal. Man tritt ein paarmal, bis der Stein läuft, drückt die Schere von oben darauf
und zieht sie vom Gelenk bis zur Spitze darüber. Wo sie noch scharf ist, blitzt sie. Nach der ersten Klinge
wird sie umgedreht. Der Stein wird mit der Zeit langsamer, dann tritt man noch einmal.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `wechsel` | was jemand sagt, wenn die erste Klinge stumpf ist |

## `gebote`: wer bietet wirklich

Man steht neben dem Hammer und sieht in den Saal. Alle tun etwas: fächeln, winken, niesen, Karten
heben. Ein Gebot ist es nur, wenn jemand dabei den Hammer ansieht. Man tippt auf diese Person, der
Preis auf der Tafel steigt. Rechts steht das Bild von hinten, zwei weiße Handschuhe halten es fest,
und auch ein Finger kann bieten. Zeitdruck gibt es keinen: Nach „Zum Dritten“ fängt der Ruf von vorn
an. Wer Bewegung abgeschaltet hat, sieht alle Gesten auf einmal.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `hilfen` | wie oben |
| `start` | womit es losgeht |
| `leute` | wer im Saal sitzt, von hinten links nach vorn rechts, am besten acht |
| `gebote` | der Reihe nach: `wer` (oder `bild`), `geste`, `preis`, `text` (was der Auktionator danach sagt), `nebenbei` (`wer`, `geste`) und `schauen` (sehen nur zu) |
| `proteste` | `wer`, `text`: was jemand sagt, den man zu Unrecht antippt, auch für `bild` |

Gesten: `karte`, `nase`, `winken`, `faecher`, `buch`, `strecken`, `niesen`, dazu `finger` nur am Bild.

## `funk`: am Funkgerät suchen und mitschreiben

Im Rauschen liegen Stimmen und Morsezeichen. Je näher man einem Sender kommt, desto
weiter schließt sich das grüne Auge. Eine Stimme muss man bis zu Ende halten, Morsezeichen
schreibt man mit der Tafel Buchstabe für Buchstabe auf. Am Ende steht eine Frage.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen`, `kapitel`, `grund`, `farbe` | wie oben |
| `von`, `bis`, `mass` | Beschriftung der Skala, sonst 3 bis 8 MHz |
| `sender` | 2 bis 5: `bei` (Platz auf der Skala, 0 bis 100, mindestens 8 auseinander), `name`, `wer` und `text` für eine Stimme oder `morse` für Morsezeichen (höchstens zwölf Buchstaben, dazu auf Wunsch `text`: was es bedeutet) |
| `sender.wandert` | so weit läuft der Sender hin und her (1 bis 4), man muss mitdrehen |
| `sender.pflicht` | `false`: lenkt nur ab |
| `frage`, `antworten` | 2 bis 4 Antworten: `text`, `richtig` bei der einen, bei den anderen `warum` (warum sie nicht stimmt). Ohne Antworten ist die Szene fertig, wenn alles im Buch steht |

## `wand`: mit dem Glas an der Wand lauschen

Nebenan reden zwei und gehen dabei umher. Man führt das Glas über die Tapete und versteht
nur die Wörter, bei denen man nah genug war. Fehlt etwas Wichtiges, fangen sie noch einmal
davon an.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen`, `kapitel` | wie oben |
| `farbe`, `holz` | Tapete und Täfelung, sechs Ziffern |
| `gespraech` | 3 bis 8 Sätze: `wer`, `name` (was auf dem Block steht, etwa „Frau“), `text`, `wichtig` (muss verstanden sein, 2 bis 4 davon) |
| `gespraech.wo`, `gespraech.bis` | Platz an der Wand am Anfang und am Ende des Satzes, `[quer, hoch]` je 0 bis 1. Ohne Angabe gehen die Leute von selbst ein wenig umher |
| `gespraech.laut` | unter 0.75 wird geflüstert, man muss näher heran (nicht unter 0.5) |
| `gespraech.stoerung` | Geräusch darüber, etwa `fern_bahn1` oder `scheppern` |
| `frage`, `antworten` | wie bei `funk` |

## `geraeusche`: ein Band als Hörspiel entlarven

Auf dem Band donnert es und eine Kutsche fährt vor. Auf dem Tisch liegen ein Blech und zwei
Kokosnüsse. Man probiert die Sachen aus und legt sie zu den Stellen. Was niemand nachmachen
kann, ist echt.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen`, `grund`, `farbe` | wie oben |
| `band` | 3 bis 6 Stellen: `klang`, `text` (was man zu hören glaubt, höchstens fünf Wörter), `echt` (kein Ding gehört hierher) |
| `dinge` | 3 bis 8: `id`, `was` (Bild, ein Fundstück), `name`, `klang`, auf Wunsch `warum` (Satz, wenn es falsch liegt) |
| `tonhoehe` | an Stelle und Ding: höher oder tiefer als sonst (0.6 bis 1.6), macht aus einem Klang zwei |
| `frage`, `antworten` | wie bei `funk` |

`klang` ist ein Name aus `lib/klang/huellen.dart`, bei Geräuschen mit mehreren Fassungen samt
Nummer (`donner2`). Ein Ding passt, wenn `klang` und `tonhoehe` dieselben sind wie auf dem Band.
Eigene Bilder für den Tisch: `kokosnuss` (`szene_hufe`), `donnerblech` (`donner1` bis `donner3`),
`erbsensieb` (`szene_regen`), `windmaschine` (`szene_wind`), `zellophan` (`szene_ofen`),
`handschuh` (`szene_fluegel`), `staerkebeutel` (`szene_schneeschritte`), `tuerchen` (`tuer1`),
`kieskiste` (`schritt_kies1`), `lineal` (`knall`), `wasserschuessel` (`szene_tropfen`).

## `schritte`: nachts hören, wo jemand geht

Man liegt wach. Draußen knarrt eine Diele, dann Stein, dann laufen Ringe über eine Stange. Auf dem
Grundriss tippt man die Räume an, durch die jemand ging. Jeder Boden klingt anders, jede Tür auch,
und was links liegt, hört man links. Wer den eigenen Weg antippt, hört, wie er klänge.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen`, `grund`, `farbe` | wie oben |
| `raeume` | 4 bis 9: `id`, `name` (kurz), `boden` (`holz`, `stein`, `teppich`, `kies`, `gras`, `schnee`, `sand`), Lage in Metern `x`, `y`, `b`, `h`. Räume mit gemeinsamer Wand müssen genau aneinanderstoßen |
| `tueren` | `von`, `nach`, `art`: `tuer`, `glas`, `gitter`, `vorhang`, `treppe` (mit `stufen`), `schwelle` (die Diele, die immer knarrt), `offen` (nichts zu hören). Sie sitzen von selbst in der Mitte der gemeinsamen Wand, sonst `bei: [x, y]`; bei einer Treppe ist `dort` das andere Ende |
| `hoerer` | Raum, in dem man liegt |
| `weg` | 4 bis 8 Räume in der richtigen Reihenfolge, der erste ist vorgegeben |
| `gang` | `takt` (Sekunden je Schritt, sonst 0.56), `schrittweite` (Meter, sonst 0.75), `stock`, `hinkt`: verrät, wer es ist |
| `unterwegs` | was in einem Raum geschah: `bei` (Stelle im Weg, ab 0), `klang` (Geräusch), `text` (höchstens drei Wörter, für die Mitschrift) |
| `frage`, `antworten` | wie bei `funk`, auf Wunsch |

Stockwerke liegen nebeneinander auf demselben Blatt, eine Treppe verbindet sie. Es darf nur ein Weg
so klingen wie der richtige: `SchritteSpiel(szene).gleiche()` nennt alle, die man verwechseln könnte
(Beispiel in `test/handgriffe/hoer_test.dart`). Die Mitschrift zeigt Böden, Türen und den Gang als
Bild und Text; ohne Ton steht sie von Anfang an da.

Auch die anderen drei gehen ohne Ton: Auge und Papierstreifen, das Wort über dem Glas und die beiden
Wellen auf dem Schirm zeigen, was zu hören ist.

## „Selbst nachsehen“: Suchen im Krimiabend

Statt zu würfeln, kann der Tisch eine Suche selbst machen. Die Szenen dafür stehen
je Akte in `content/handgriffe/<akte>.json`, die Akte steht in `index.json`. Fehlt
eine Akte oder eine Stelle, bleibt es dort beim Würfeln.

```json
{"stellen": {"e2_1_ascheneimer": [ {"handgriff": "nahaufnahme", …}, … ]}}
```

Der Schlüssel ist die Kennung der Wahl (für Personen gibt es `befragen`, siehe unten). Mehrere
Szenen laufen nacheinander, zwei reichen. Ohne Tipp gilt es als Erfolg, mit Tipp
als Teilerfolg; wer gründlich sucht, hat einen Tipp frei. Pech gibt es von Hand nicht.

Was gefunden wird, hängt vom Täter ab. Darum kennen `funde`, `dinge` und ganze
Szenen zwei Felder mehr:

| Feld | Bedeutung |
| --- | --- |
| `fakt` | nur da, wenn dieser Fakt an diesem Abend stimmt |
| `ohne` | nur da, wenn dieser Fakt (oder keiner aus der Liste) stimmt |

Beide dürfen nur Fakten nennen, die genau diese Wahl aufdeckt: Die Szene zeigt nie
mehr als die Fundkarte danach. In jedem Pfad braucht jede Szene mindestens einen
Fund. `test/party_widgets/selbst_suchen_test.dart` prüft das alles. Ansehen:
`AKTE=<akte> flutter test tool/bild/handarbeit_bogen_test.dart` (mit `NUR=e2_1` nur
einen Teil, `GERAET=pc` für quer), je Szene einmal mit und einmal ohne das, was
obenauf liegt.

# Szenen zum Hören

Alle drei gehen auch ohne Ton: Was man hört, ist zugleich zu sehen. Die Stimmen
kommen aus dem Band des Kapitels (`kapitel`, etwa `sendeschluss_03`), `wer` ist
die Kennung der Person dort. Ohne Aufnahme laufen die Sätze im Lesetempo mit.
Beispiele: `test/handgriffe/hoer_szenen.dart`, Bilder: `tool/bild/hoer_bogen_test.dart`.

## `tonband`: den Schnitt finden und das fehlende Stück einsetzen

Im Hintergrund der Aufnahme tickt eine Uhr. Wo jemand Band herausgeschnitten
hat, stolpert sie. Ist die Stelle gefunden, liegen Schnipsel aus dem Papierkorb
bereit. Nur im richtigen tickt die Uhr sauber weiter.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen` | wie oben |
| `kapitel` | Band mit den Stimmen |
| `saetze` | der Reihe nach: `wer`, `name`, `text`; `schnitt: true`, wenn dahinter etwas fehlt; `knackt: true` für ein harmloses Knacken, das täuscht; `pause` in Sekunden danach |
| `schnipsel` | `wer`, `name`, `text`; `nach` ist die Nummer des Satzes, hinter den er gehört (ab 0). Ohne `nach` ist er falsch, `warum` sagt dann den Grund. Ohne Schnipsel genügt es, die Schnitte zu finden |
| `farbe`, `grund`, `grundfarbe` | Gerät und Tisch |

## `klavier`: eine Melodie nachspielen

Es spielt vor, man spielt nach, und jede Runde wird es ein Stück länger. Eine
stumme Taste kann etwas verbergen.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `ende`, `id`, `notizen` | wie oben |
| `melodie` | Töne von A3 bis C7 als `D5`, `C#6`, `Bb5`; mit `:2` doppelt so lang |
| `tempo` | Schläge je Minute, sonst 96 |
| `teile` | Töne je Runde, etwa `[3, 5, 8]`; sonst von selbst |
| `schwer` | `leicht` (sonst): alle Tasten leuchten beim Vorspielen; `mittel`: nur die erste neue; `schwer`: keine |
| `stumm` | Tasten ohne Ton |
| `versteck` | was unter der stummen Taste liegt: `id`, `was`, `name`, `text`, `farbe` |
| `instrument` | `klavier` (sonst) oder `spieluhr` |

## `stimmprobe`: eine verstellte Stimme erkennen

Ein mitgeschnittener Anruf, die Stimme zu tief oder zu hoch, dazu Rauschen und
Brummen. Drei Regler holen sie zurück. Danach vergleicht man sie mit denen, die
in Frage kommen: Bei derselben Person laufen die Linien über die Naht weiter.

| Feld | Bedeutung |
| --- | --- |
| `titel`, `auftrag`, `frage`, `ende`, `id`, `notizen` | wie oben; `frage` steht beim Vergleichen, sonst „Wer ist das am Telefon?“ |
| `kapitel` | Band mit den Stimmen |
| `anruf` | `wer` (die echte Person, sie spricht), `name` (was auf dem Zettel steht, etwa „Unbekannt“), `text` |
| `tempo` | so schnell lief das Band: 0.6 bis 0.8 zu tief, 1.25 bis 1.5 zu hoch, sonst 0.72 |
| `stoerung` | welche Regler es außer dem Tempo gibt: `["rauschen", "brummen"]`, sonst beide |
| `personen` | 2 bis 5: `id` (Person des Kapitels), `name`, `text` (ein Satz von ihr), `warum` (warum sie es nicht ist) |
| `keine` | `true`: „Keine davon“ steht zur Wahl. Kommt von selbst, wenn die Stimme nicht in der Reihe ist |
| `loesung` | sonst `anruf.wer`; `-` heißt, keine davon stimmt |
