# Das falsche Alibi

Ein schnelles Spiel für drei bis acht Leute, an einem Gerät (`/alibi`, Plakat auf der Startseite, Gästetisch im Büro) oder jeder am eigenen (`/gemeinsam?ziel=alibi`, dann `/alibi/runde`). Ein Durchgang mit drei Runden dauert zehn bis zwanzig Minuten.

## Die Runden

In jeder Runde schwindelt genau eine Person. Alle sehen heimlich ihre Karte (festhalten, solange man liest), danach wird gefragt oder gezeichnet, beraten und abgestimmt. Die Fäden laufen einzeln zu den Verdächtigten, dann fällt der Stempel.

- **Das Verhör**: Alle waren am selben Ort, eine Person hat eine leere Karte. Zweimal reihum eine Frage oder etwas zum Vormachen, dazwischen Karten für alle zugleich.
- **Zwei Geschichten**: Eine Person hat einen anderen, sehr ähnlichen Ort. Niemand weiß, wer es ist, auch sie selbst nicht.
- **Die Skizze**: Alle zeichnen reihum an einem Bild, immer nur einen Strich. Eine Person kennt nur das Thema. Die Feder wird leer (`Skizze.tinte`). Fertige Bilder kleben im Skizzenbuch, nur auf diesem Gerät.

Abgestimmt wird geheim reihum oder offen: Auf drei zeigen alle, danach trägt eine Person ein, wer auf wen gezeigt hat.

| Punkte | wofür |
| --- | --- |
| 2 | richtig verdächtigt, und die Mehrheit auch |
| 1 | richtig verdächtigt gegen die Mehrheit |
| 3 | unentdeckt geblieben, auch bei Gleichstand |
| 2 | enttarnt und trotzdem erraten, wo die anderen waren |

Was dran war, merkt sich der Spielstand (`MetaStore.alibi`): Ein Ort oder Motiv kommt erst wieder, wenn alle anderen dran waren. Ein Tag mit einem fertigen Spiel bringt drei Sterne fürs Büro.

## Jeder am eigenen Gerät

Die Runde trifft sich wie beim gemeinsamen Ermitteln (Rundencode, `lib/ermittlung/gemeinsam/`), hier aber zu acht: `RundenKapitel.plaetze`.

- **Dieselben Regeln.** `Alibispiel` weiß nichts vom Netz. `gemeinsam/tisch.dart` macht aus jedem Schritt einen Zug (`['stimme', schritt, wen]`), die `Zugfolge` bringt alle Geräte in dieselbe Reihenfolge. Jeder Zug nennt den Schritt, zu dem er gehört: Was zu spät kommt, gilt nicht mehr.
- **Wer geht, hält niemanden auf.** Sein Platz bleibt leer, seine Fragen und Striche fallen weg. Nach 25 Sekunden Warten erscheint „Nicht länger warten“. Wer dazukommt, sitzt ab der nächsten Runde mit am Tisch. Zu zweit ruht das Spiel.
- **Geheim ist, was auf dem Schirm steht, nicht, was im Netz steht.** Alle Geräte kennen die Karten (gleiche Saat). Für einen Spieleabend unter Freunden reicht das.
- **Zusehen beim Zeichnen.** `gemeinsam/zuschauen.dart` schickt den halben Strich etwa dreimal in der Sekunde als Wink. Gültig ist erst der abgegebene Strich.
- **Verschiedene Fassungen.** Hat ein Gerät andere Orte oder Motive als das der Gastgeberin, sagt es das und spielt nicht mit (`Alibitisch.fassung`). Die Sprache darf verschieden sein.
- Zurufe stehen in `Alibiruf`. Die Seiten beider Spielweisen teilen sich ihre Bausteine in `teile.dart`.

## Inhalt schreiben

| Datei in `tool/alibi/` | Inhalt |
| --- | --- |
| `orte.txt` | Orte mit je acht Aufgaben. Immer zwei hintereinander sind ein Paar für „Zwei Geschichten“. |
| `fragen.txt` | Karten für das Verhör. Jede muss an jedem Ort passen und auch, wenn man keine Ahnung hat. |
| `motive.txt` | zwölf Motive je Thema |
| `protokoll.txt`, `titel.txt` | was nach der Abstimmung im Protokoll steht, und die Ehrentitel |

```bash
python3 tool/alibi/bauen.py               # prüft die Texte und schreibt content/alibi/vorrat.json
flutter test --no-pub test/alibi          # Regeln mit vielen Zufallsspielen, ganze Abende an einem und an drei Geräten
```

Neue Orte ans Ende und immer zu zweit. Ein neues Zeichen kommt in `lib/alibi/zeichen.dart`. Die Gesichter sind die Stammgäste des Rätselkabinetts.

## Ansehen

```bash
flutter test --no-pub tool/bild/alibi_test.dart              # spielt einen ganzen Abend, Bilder nach build/bild/alibi_*.png
GERAET=pc LEUTE=8 SPRACHE=en NUR=skizze SAAT=3 flutter test --no-pub tool/bild/alibi_test.dart
LEUTE=8 KLEIN=1 flutter test --no-pub tool/bild/alibi_runde_test.dart   # jeder am eigenen Gerät: build/bild/alibirunde_*.png
flutter test --no-pub tool/bild/alibi_plakat_test.dart       # Plakat und Hintergrund
```
