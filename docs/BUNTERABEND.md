# Der bunte Abend

Ein Programm aus allen Partyspielen, mit einem Punktestand für alles (`/gemeinsam?ziel=bunterabend`, dann `/bunterabend`, Plakat auf der Startseite). Zwei bis acht Leute, jeder am eigenen Gerät, oder drei bis acht an einem einzigen (`/bunterabend/reihum`). Philomena Samt sagt jede Nummer an.

## Das Programm

`Nummernart` in `lib/bunterabend/nummer.dart` sind alle Nummern, `Abendlaenge` das Muster eines Abends (`k` kurz, `g` groß). Nichts kommt zweimal, bevor nicht alles einmal dran war. Es fängt mit „Wer von uns?“ an und hört mit einer großen Nummer auf, die doppelt zählt.

| Nummer | Was geschieht | Punkte |
| --- | --- | --- |
| groß: Das Verhör, Zwei Geschichten, Die Skizze | eine Runde „Das falsche Alibi“, erst ab drei Leuten | 5, 3, 2, sonst 1 |
| groß: Der Augenzeuge | zwei Leute sehen nacheinander einen Zug | 5, 3, 2, sonst 1 |
| groß: Um die Wette | eine Schublade aus dem Rätselkabinett, wer hinten liegt, sucht aus | 5, 3, 2, sonst 1 |
| groß: Das Haus Unruh | ein verschlossener Schrank, ab vier Leuten zwei gleiche für zwei Mannschaften | 5 für alle, die ihn aufbekommen, sonst 2 ab der Hälfte der Fächer, sonst 1 |
| groß: Das Gerücht | ein Satz geht als Zeichnung herum, höchstens vier Stationen | 5, 3, 2, sonst 1; an einem Gerät und zu zweit bekommen alle gleich viel, je mehr heil ankommt |
| groß: Gesucht! | jede Person rät einmal, alle anderen beschreiben mit heimlicher Vorschrift; an einem Gerät ist es das Handy an der Stirn | 5, 3, 2, sonst 1 |
| groß: Hotel Sonderbar | ein Zimmer, reihum eine Frage an Herrn Leise, wer es weiß, klingelt; an einem Gerät klingelt, wer es gerade hat | 5, 3, 2, sonst 1 |
| Wer von uns? | alle zeigen auf eine Person | 2, wenn die meisten es auch finden, 1 für die Person |
| Das volle Glas | schätzen, was im Glas war | 3, 2, 1, genau getroffen einen mehr |
| Punkt zwölf | tippen, wenn der unsichtbare Zeiger oben steht | 3, 2, 1 |
| Auf frischer Tat | den Einbrecher am Fenster antippen | 3, 2, 1 |
| Der Butler war’s! | acht winzige Aufgaben, für alle dieselben; zuerst zählt, wie viele gelingen, dann die Zeit | 3, 2, 1, ohne Patzer einen mehr |
| Gerecht geteilt | eine schiefe Torte mit einem Schnitt halbieren; danach liegen alle Schnitte auf derselben Torte | 3, 2, 1, genau die Hälfte einen mehr |
| Was fehlt? | dreimal ein Tisch voller Requisiten, Vorhang, und eine ist weg; es zählt die Zeit, ein falscher Griff kostet drei Sekunden | 3, 2, 1 |
| Das Monokel | ein Kreis in einem Zug auf den Schminkspiegel, danach trägt jede Person ihr eigenes Glas | 3, 2, 1 |
| Der Applaus | Philomena klatscht dreimal einen Takt vor, alle klatschen ihn nach; es zählt, wie weit jeder Abstand im Schnitt danebenlag | 3, 2, 1 |

Sinkt die Zahl der Leute unter drei, springt für eine Alibi-Nummer etwas anderes ein (`umgestellt`).

## Ein Spiel im Spiel

`tisch.dart` (`Buntertisch`) trägt das laufende große Spiel in sich und gibt dessen Züge unverändert weiter: `n <Lauf> …`. Die Seite der Nummer ist dieselbe wie sonst (`AlibirundeTisch`, `ZeugenrundeTisch`, `WettrundeTisch`, `GeruechtrundeTisch`, `FahndungsrundeTisch`). Sie bekommt nur einen `Nebentisch` (`lib/alibi/gemeinsam/am_tisch.dart`) mit einer Zugfolge, die über den bunten Abend läuft. Merken, Plätze und Ausgang gehören dem Abend.

Ein weiteres großes Spiel braucht: Regeln als `Tischregeln`, eine Seite mit dem Mixin `AmTisch` und einem `neben`, einen Wert in `Nummernart`, seinen ersten Zug in `_vorhangAuf` und seine Punkte in `_werteGross`.

Eine weitere kurze Nummer braucht: einen Wert in `Nummernart`, eine Seite in `nummern/`, die genau eine Zahl abgibt, und einen Fall in `abstand` oder `_werteKlein`. Alles Zufällige kommt aus `saat`, damit überall dasselbe zu sehen ist. „Der Butler war’s!“ nimmt sich dafür die ganze Bühne (`nummern/butler.dart`, `_dient` in `seite.dart`) und packt Patzer und Zehntelsekunden in seine eine Zahl (`Klingelsturm`). Muss die Auflösung mehr wissen als eine Zahl, steckt alles in dieser einen: „Gerecht geteilt“ packt Anteil und Schnitt zusammen (`torte.dart`), „Das Monokel“ die Rundung und acht Abstände für die Form (`monokel.dart`). Bilder dieser Nummern: `tool/bild/kleine_nummern_test.dart`, Rechnung und Bedienung: `test/bunterabend/kleine_nummern_test.dart`.

## Alle an einem Gerät

Dieselbe Seite und dieselben Regeln wie sonst, nur ohne Netz. `Reihumrunde` (`lib/ermittlung/gemeinsam/reihum.dart`) ist eine Runde, in der alle am Tisch sitzen und `meineId` wechselt, sobald das Gerät weitergegeben wird. `Reihumfolge` macht aus einem Tipper aller einen Zug von jedem, wenn eine Seite allen gehört („Weiter“).

- `dran(tisch, jetzt)` in `lib/bunterabend/reihum.dart` sagt, wer das Gerät als Nächstes braucht und ob die anderen wegschauen müssen. Daraus entsteht die Seite „Alwine ist dran“ mit dem Knopf „Ich bin Alwine“. Erst danach wechselt `meineId`.
- `fuerAlle(tisch, was)` sagt, welche Züge für den ganzen Tisch gelten, `vorseite(tisch)`, wann vor einer großen Nummer die Regeln oder die Beratung stehen.
- `Nummernart.reihum` lässt weg, was alle zugleich brauchen: „Um die Wette“ und „Das Haus Unruh“. Der Augenzeuge wird gemeinsam nachgebaut, alle bekommen gleich viele Punkte, je genauer desto mehr.
- Ein unterbrochener Abend liegt unter dem festen Lauf `reihum` und geht auf der Namensseite weiter.
- Seiten, die `runde.einGeraet` kennen, reden mit Namen statt mit „du“ und zeigen nie etwas Geheimes, bevor jemand den Knopf mit seinem Namen gedrückt hat.

Eine neue Nummer braucht dafür einen Fall in `dran`. Der Test spielt danach von selbst mit (`test/bunterabend/reihum_hilfe.dart`).

## Hinter dem Vorhang

Eine Staffel aus zwölf Abenden im Theater Nadelöhr (`Abendlaenge.staffel`, im Zug `los` steht am Ende der Abend, `-1` ist das freie Programm). Zwischen den Nummern läuft ein kleiner Fall:

1. `vorspiel`: Philomena sagt, was fehlt. Fünf Leute aus dem Haus stehen zur Wahl, jede Person hat Größe, Schreibhand und Schuhe.
2. Nach jeder Nummer darf eine Person hinter den Vorhang (`kulisse`): wer gewonnen hat, bei mehreren die, die am seltensten dort war. Sie sieht sich einen von sieben Orten an und zeigt den Fund allen (1 Punkt) oder behält ihn.
3. Nach der letzten Nummer legen sich alle fest (`verdacht`, 5 Punkte), dann `gestaendnis` mit einem Zettel, der die lange Geschichte weitererzählt.

Sechs Nummern bringen sechs von sieben Funden. Darum muss jede unschuldige Person durch mindestens zwei Funde ausscheiden und die schuldige durch keinen. `bauen.py` rechnet das nach und bricht sonst ab.

Texte in `tool/bunterabend/leute.txt` (Ensemble) und `staffel.txt` (Abende, Aufbau steht oben in der Datei), Ergebnis `content/bunterabend/staffel.json`. Code in `lib/bunterabend/vorhang/`: `theaterhaus.dart` das Haus im Schnitt, `orte_bild.dart` die zehn Räume, `notizbuch.dart` Verdächtige und Funde, `teile.dart` Zettel und Wahl der Abende. Wie weit jemand ist, steht in `stand.dart` (`folgen`).

Gesprochen werden Vorspiel und Geständnis, sobald sie im Band `bunterabend` liegen. Die Rolle ist die Kennung aus `leute.txt`.

## Die Generalprobe

`/generalprobe` (zweiter Knopf am Plakat, Abendkasse, Kalender): die acht kurzen Nummern, die ohne andere Leute auskommen, für eine Person. Philomena sagt sie an wie immer, im Saal sitzen nur Mäuse. Code in `lib/generalprobe/`.

- `probe.dart`: `Probenplan.fuerTag` lost aus dem Datum sechs Nummern aus, überall dieselben, am Wochenende schwerer. `Probe.bewerte` macht aus einer Antwort null bis hundert, daraus werden null bis zehn klatschende Mäuse. Eine neue kurze Nummer, die allein geht, gehört in `probenNummern` und braucht hier einen Maßstab.
- Beide Seiten zeigen dasselbe Spielfeld: `spielfrage`, `spielfeld`, `abgabewort` und `loesung` in `lib/bunterabend/nummern/loesung.dart`.
- `maeuse.dart` malt die Mäuse, `saal.dart` die Reihe nach jeder Nummer, den ganzen Saal am Schluss und den angeknabberten Ausschnitt aus dem Käseblatt.
- Zwölf Stammgäste kommen nach und nach, sobald insgesamt genug Mäuse geklatscht haben (`tool/generalprobe/stammgaeste.txt`, wer woran zu erkennen ist: `Mausding`).
- Die Kritik setzt sich aus Überschrift, Anfang, Lob für die beste, Tadel für die schwächste Nummer und Schluss zusammen (`tool/generalprobe/kaeseblatt.txt`). Danach `python3 tool/generalprobe/bauen.py`.
- Im Spielstand (`Bunterabendstand`): ganze Proben, Mäuse, bester Beifall je Nummer, und was am jeweiligen Tag beim ersten Mal herauskam. Übungen zählen nur für den besten Beifall.
- Ansehen: `flutter test --no-pub tool/bild/generalprobe_test.dart` (`GERAET=klein|pc SPRACHE=en`), `test/generalprobe` spielt das Programm eines Tages ganz durch.

## Inhalt schreiben

| Datei in `tool/bunterabend/` | Inhalt |
| --- | --- |
| `fragen.txt` | Fragen für „Wer von uns?“, nie über Aussehen oder Geld, niemand soll sich danach schlecht fühlen |
| `ansagen.txt` | was Philomena vor jeder Nummer sagt, zur Eröffnung und vor der letzten |
| `tafel.txt` | was sie zum Punktestand sagt (`fuehrt`, `knapp`, `wechsel`, `schluss`) |
| `leute.txt`, `staffel.txt` | „Hinter dem Vorhang“ |
| `tool/generalprobe/` | Käseblatt und Stammmäuse |

```bash
python3 tool/bunterabend/bauen.py              # prüft die Texte und schreibt content/bunterabend/vorrat.json
flutter test --no-pub test/bunterabend         # Regeln, ausgeloste Abende, ein ganzer Abend an drei Geräten
```

Neue Fragen ans Ende: Der Spielstand merkt sich ihre Nummer.

## Ansehen

`tool/bild/bunterabend_reihum_test.dart` spielt einen Abend an einem Gerät und nimmt jede Seite auf (`LEUTE=6 FOLGE=3 GERAET=pc`).

```bash
flutter test --no-pub tool/bild/bunterabend_test.dart                        # ein ganzer Abend: build/bild/bunt_*.png
LEUTE=8 KLEIN=1 SPRACHE=en SAAT=9 flutter test --no-pub tool/bild/bunterabend_test.dart
GERAET=pc LAENGE=0 flutter test --no-pub tool/bild/bunterabend_test.dart
FOLGE=3 LAENGE=3 NUR=vorhang flutter test --no-pub tool/bild/bunterabend_test.dart   # der dritte Abend der Staffel
flutter test --no-pub tool/bild/bunterabend_plakat_test.dart                 # Plakat und Hintergrund
```
