# Freie Altstadt

Allein spielbar, Seite `/altstadt`, Eingang über den Aufträgen auf `/beschattungen`. Dieselbe Stadt wie in den [Beschattungen](BESCHATTUNGEN.md), aber ohne Auftrag: herumlaufen, Leute kennenlernen, ihnen Gefallen tun, Verlorenes zurückbringen, Bilder fürs Stadtalbum machen. Es gibt keine Zeitnot und nichts, woran man scheitert.

## Regeln

- Ein Tag hat drei Zeiten: Tag, Dämmerung, Abend. Die Zeit vergeht nur, wenn man sich auf eine Bank setzt oder in die Detektei geht. Der Kalender (`kalender.py`) hat 14 Tage mit Wochentag und Wetter und beginnt dann von vorn.
- Jede Person hat für Wochentag, Zeit und Wetter einen eigenen Weg. Wer keinen hat, ist zu Hause.
- Eine Person erzählt je Zeit eine neue Geschichte, danach sagt sie Kleinigkeiten. An einem Tag nimmt man höchstens drei neue Gefallen an (`Stadtleben.bittenAmTag`). So reicht die Stadt über viele Abende.
- Was man in den Beschattungen entschieden hat, wirkt hier weiter: Manche Leute kennt man erst nach ihrem Auftrag, manche reden anders.
- Sobald 20 Gefallen getan sind und der letzte Auftrag gelöst ist, beginnt das Lichterfest (`fest.py`), der Schluss mit allen auf dem Markt.

## Dateien

| Datei | Inhalt |
| --- | --- |
| `lib/altstadt/leben.dart` | Spielregeln ohne Bild: wer wo ist, was jemand sagt, Schritte, Tasche, Album |
| `lib/altstadt/karte.dart` | die Straße: Wege, Tiere, Suchplätze, Wegzeichen |
| `lib/altstadt/seite.dart` | Oberfläche: Gespräch, Büro, Handgriffe |
| `lib/altstadt/notizbuch.dart` | Gefallen, Leute, Fotos, Tasche, Garderobe |
| `lib/altstadt/faelle.dart` | kleine Fälle: `Fallwerk` setzt sie zusammen, `Fallbuch` führt durch den laufenden |
| `lib/altstadt/fallblatt.dart` | der laufende Fall im Notizbuch: Hinweise, Verdächtige, Bilanz |
| `lib/altstadt/schach.dart`, `schachspiel.dart` | Schach mit fünf Leuten und Bertas Rätselheft; Regeln und Gegner in `lib/schach` |
| `lib/altstadt/boule.dart`, `boulespiel.dart` | Boule im Stadtpark mit fünf Leuten; Kugeln, Partie und Bild des Platzes in `lib/boule` |
| `lib/altstadt/kanal.dart` | Magnetangeln: was unten liegt, was gefunden ist, Laterne und Vereinspost |
| `lib/game/scene/kulisse_kanal.dart` | der Kanal vor dem Kai: Wasser, Mauer, Geländer, Brücke |
| `lib/altstadt/stand.dart` | der Spielstand, gespeichert unter `altstadt` im `MetaStore` |
| `lib/game/scene/kleintiere.dart` | Tiere und kleine Dinge, mit Code gezeichnet |

## Schreiben

Quelle ist Python in `tool/altstadt/`, jeder Text als „Deutsch // English“:

- `leute_1.py` bis `leute_3.py`: Leute mit Wegen und Gesprächen
- `gefallen_1.py`, `gefallen_2.py`, `fest.py`: Gefallen
- `welt.py`: Tiere, Motive, Fundsachen, Dinge zum Ansehen
- `faelle.py`: Vorfälle, Steckbriefe und Aussagen der kleinen Fälle
- `schach.py`: was die fünf Schachspieler sagen und erzählen (`content/altstadt/schach.json`)
- `boule.py`: was die fünf Mitspieler beim Werfen sagen und nach der Partie erzählen (`content/altstadt/boule.json`)
- `kanal.py`: Fundstücke, Schrott, Laterne und Briefe vom Angelverein (`content/altstadt/kanal.json`)

```
python3 tool/altstadt/bauen.py
flutter test --no-pub test/altstadt
GERAET=hoch SZENEN="0/0/brunnen/strasse 2/1/20.5,20.5/rede:mila" flutter test --no-pub tool/bild/altstadt_bogen_test.dart
```

`bauen.py` prüft Orte, Leute, Sachen, Bedingungen und Texte. In den Tests spielt ein Bummler alles durch: Jeder Gefallen muss mit jeder Antwort aufgehen, jeder Platz muss zu Fuß erreichbar sein, jede Geschichte muss einmal erzählt werden.

Eine Gesprächszeile ist Text der Person. Mit `# ` davor ist es eine Beschreibung, mit `> ` spricht der Detektiv, mit `name: ` jemand anderes. Als Paar `(Zeile, Bedingung)` gilt sie nur manchmal.

Bedingungen (`wenn`), alle müssen gelten: `zeit:tag`, `zeit:daemmerung`, `zeit:abend`, `wetter:rain` (`fog`, `snow`, `clear`), `tag:mi`, `auftrag:<id>`, `gefallen:<id>`, `offen:<id>`, `gefallen>=20`, `kennt:<wer>`, `sache:<id>` oder ein Merker. `!` verneint, `|` heißt oder.

Schritte eines Gefallens:

| Schritt | Was zu tun ist |
| --- | --- |
| `sprich` | mit jemandem reden, auf Wunsch mit Antworten |
| `suche` | an mehreren Plätzen nachsehen, einer ist der richtige |
| `foto` | ein Bild mit bestimmten Leuten, Tieren oder Augenblicken |
| `begleite` | jemanden zu einem Ort bringen |
| `fange` | etwas verfolgen, das von Stelle zu Stelle flieht |
| `bringe` | etwas an einen Ort bringen |
| `griff` | ein Handgriff ([HANDGRIFFE.md](HANDGRIFFE.md)) |
| `warte` | auf eine Zeit, ein Wetter oder einen Wochentag warten |

`gibt` und `nimmt` legen eine Sache in die Tasche und holen sie heraus. `buehne` stellt für einen Schritt Leute auf die Straße (`hier` für Bekannte, `auftritt` für Fremde). Steht davor ein `warte`, gelten dessen Bedingungen auch für den Auftritt: Wer zu lange bleibt, findet am nächsten passenden Tag alles wieder vor.

Kinder haben im Aussehen `build='child'`: kurze Beine, rundes Gesicht, weder Bart noch Schminke.

Was leicht schiefgeht:

- Koordinaten dürfen nicht in einem Möbel liegen. `test/altstadt/karte_test.dart` nennt jede falsche Stelle.
- Tiere mit `benimmt='schwimmt'` brauchen Wasser, alle anderen Pflaster oder Wiese.
- Niemand ist nur böse, kein offenes Feuer in der Hand, kein Alkohol, nichts, was nach Blut aussieht oder wie eine Spur wirkt.

## Kleine Fälle

Nach zwei Gefallen wartet in der Detektei ab und zu jemand mit einem kleinen Fall: ein verschwundener Kuchen, ein Gedicht ohne Absender, ein Hut auf dem Denkmal. Man hört sich an, was war, fragt Zeugen, sucht am Ort nach einer Spur, lässt sich Alibis geben und streicht im Notizbuch, wer nicht passt. Am Ende sagt man es einer Person ins Gesicht und entscheidet, wie es ausgeht. Danach ist Ruhe, bis sich das Licht ändert. Die Fälle gehen nie aus: `Fallwerk` setzt sie aus 30 Vorfällen, 28 Leuten und fünf Arten von Hinweisen immer neu zusammen.

| Hinweis | Was er sagt | Quellen |
| --- | --- | --- |
| `zug` | so sah die Person aus, oder damit hat sie zu tun | Zeuge, Spur am Ort, Schattenriss |
| `kein` | das hatte sie nicht | Zeuge |
| `ort` | dort war sie | Zeuge, passt zu Alibis |
| `entlastet` | diese Leute waren es nicht | Zeuge |
| `gelogen` | jemand war nicht dort, wo er gewesen sein will | Zeuge, passt zu Alibis |

- Fünf Stufen (`Fallwerk.stufeNach`): mehr Verdächtige, Spuren ab der zweiten, Alibis ab der dritten, falsche Alibis ab der vierten. In der fünften irrt sich eine Aussage, und das steht auch da.
- Jeder Fall hat genau eine Lösung, und höchstens ein Hinweis bestätigt nur, was man schon weiß. Verdächtig sind Leute, die einander ähnlich sehen. Wer zuletzt dran war, und Vorfälle, die es gerade erst gab, kommen erst später wieder.
- Der Ausgang hängt nicht vom Zufall ab, sondern von `KleinerFall`: Er steht fest, sobald jemand ihn erzählt, und wird mit dem Stand gespeichert.
- Drei Sterne, minus einen für jede falsche Anschuldigung und jede Hilfe von Marlies, mindestens einer. Der Ruf (`ruf` in `faelle.py`) steigt mit der Zahl der Fälle, zu manchen Stufen gibt es ein Kleid.

Ein neuer Vorfall kommt in `VORFAELLE`. Täter und Zeugen werden ausgelost, darum muss jeder Grund zu allen passen, die nicht in `nicht` stehen: zu Alten und Kindern, ohne „er“ und „sie“. Platzhalter: `{taeter}`, `{klient}`, `{zeit}`, `{wo}`, `{namen}`, gebeugt `{taeter_n}` und `{klient_n}` („Herrn Wieland“).

Wer in den `STECKBRIEFE` steht, muss auch so aussehen: `test/altstadt/faelle_test.dart` vergleicht jeden Zug mit der gezeichneten Figur, baut 2000 Fälle und lässt eine Spürnase vierzig hintereinander lösen (`ZEIG=1` zeigt die Verteilung). Bilder: `SZENEN="6/0/tuer_nord_2/klient 6/0/tuer_nord_2/fall:9 6/0/tuer_nord_2/schatten:hut 6/0/kai_ost/spur:tasse:kind"`.

## Schach

Fünf Leute spielen mit, von Timo (Stufe 1) bis Martha (Stufe 5): `Schachgegner` in `lib/altstadt/schach.dart` hält ihre `Spielweise`. Nach jeder zu Ende gespielten Partie erzählt der Gegner eine seiner Geschichten, gleich wie sie ausging. Eine Partie bleibt stehen, wenn man aufsteht. Beim ersten Anfassen einer Figur erklärt Timo, wie sie zieht.

Am Kiosk liegt Bertas Rätselheft mit 220 Aufgaben (Matt in einem bis drei Zügen). `dart run tool/schach/raetsel.dart` sucht neue und schreibt `content/schach/aufgaben.json`. Ein Test rechnet nach, dass jede genau einen richtigen ersten Zug hat.

## Boule

Neben der Bank am Denkmal liegt ein Kiesplatz, an der Kiste mit den Kugeln wählt man, wer mitspielt: Mila (Stufe 1), Albert, Gustl, Rosa, Emil (Stufe 5). Gespielt wird bis sieben, jeder hat drei Kugeln. Eine angefangene Partie bleibt stehen.

- `lib/boule/regeln.dart` rechnet die Kugeln: Wurf, Aufprall, Ausrollen, Stöße. Der Platz fällt ein wenig nach einer Seite ab, nach Regen und im Schnee rollt es kürzer (`Platz.bei`).
- `lib/boule/partie.dart` zählt und lässt die Gegner denken. `Boulegegner.haende` sagt, wie ruhig jemand wirft und wie gern geschossen wird.
- Gezielt wird mit Maus, Pfeilen oder Finger. Halten holt aus, der Ring wird im Takt klein und groß, Loslassen wirft. Gezählt wird Bild für Bild: Es gilt der Ring, den man sieht, auch wenn der Rechner einmal hängt.
- Drei Würfe: Rollen, Legen, Schießen.

**Emils Karten** sind zwölf Kunststücke für eine Person (`kunst` in `boule.py`, Regeln in `lib/boule/kunst.dart`). Jede Karte legt Kugeln und Sau aus und nennt ein Ziel: `punkte`, `nah`, `sauNah`, `weg`, `heran`, `still`, `bande`. Vorn steht die Aufgabe, hinten nach dem Gelingen ein Stück der Geschichte, und nach der zwölften liegt ein Brief in der Kiste.

- Jede Karte braucht eine `loesung`. `test/boule/kunst_test.dart` wirft sie nach.
- Nach vier Fehlversuchen zeigt Emil mit einem Kreidestern, wohin er zielen würde.
- **Kugelsätze** (`sets`): Wer jemanden zum ersten Mal schlägt, darf auch dessen Kugeln nehmen. Der siebte Satz liegt bei Emils Brief. Gezeichnet sind sie in `lib/boule/platz_bild.dart` (`Kugelart`).
- Bilder: `SZENEN="0/0/tuer_nord_2/karte:mauer 0/0/tuer_nord_2/karte:mauer:hinten 0/0/tuer_nord_2/karte:krone:brief"`.

`test/altstadt/boule_test.dart` spielt eine ganze Partie nur mit der Taste E, eine Runde mit der Maus und zielt mit dem Finger auf drei Handygrößen. Bilder: `SZENEN="0/0/43.5,28.6/strasse 0/0/tuer_nord_2/boule 0/0/tuer_nord_2/boule:gustl"`, das Spielfeld allein mit `flutter test --no-pub tool/bild/boule_bogen_test.dart`.

## Magnetangeln

Am Geländer hängen drei Leinen (`KANAL['stellen']`). Ein Wurf bringt fünf Dinge: zwei Fundstücke aus den Sammlungen und drei Stück Schrott. Danach ruht die Stelle, bis sich das Licht ändert.

- Fünf Sammlungen zu zehn Fundstücken. Mit `wem=` und `dank=` gehört eines jemandem: Es liegt dann in der Tasche und wird im Gespräch über „Etwas zeigen“ zurückgegeben. `falsch=` ist, was andere dazu sagen.
- `was` ist eine Zeichnung aus `lib/handgriffe/bild/fundstuecke.dart`, `schwer` (1 bis 3) bestimmt, wie langsam man ziehen muss.
- Sobald Wanda ihre Platte hat, baut sie aus dem Schrott die 23. Laterne (`LATERNE`, fünf Stufen, Zeichnung `schrottreiher`).
- Der Angelverein schreibt zu bestimmten Fundzahlen (`VEREIN`). Wenn alles oben ist, hängt an der dritten Leine der eiserne Kasten (`KASSETTE`).

`test/altstadt/kanal_test.dart` angelt vom ersten Fund bis zum Kasten. Bilder: `SZENEN="0/0/17,32.4/angel:1 0/0/17,32.4/wurf:1 0/0/17,32.4/fang:1 0/2/21,31.6/kanal:55 0/0/17,32.6/sammlung:50"`.
