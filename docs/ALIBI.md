# Das falsche Alibi

Ein schnelles Spiel für drei bis acht Leute an einem Gerät (`/alibi`, Plakat auf der Startseite, Gästetisch im Büro). Ein Durchgang mit drei Runden dauert zehn bis zwanzig Minuten.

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

## Inhalt schreiben

| Datei in `tool/alibi/` | Inhalt |
| --- | --- |
| `orte.txt` | Orte mit je acht Aufgaben. Immer zwei hintereinander sind ein Paar für „Zwei Geschichten“. |
| `fragen.txt` | Karten für das Verhör. Jede muss an jedem Ort passen und auch, wenn man keine Ahnung hat. |
| `motive.txt` | zwölf Motive je Thema |
| `protokoll.txt`, `titel.txt` | was nach der Abstimmung im Protokoll steht, und die Ehrentitel |

```bash
python3 tool/alibi/bauen.py               # prüft die Texte und schreibt content/alibi/vorrat.json
flutter test --no-pub test/alibi          # Regeln mit vielen Zufallsspielen, zwei ganze Abende auf der Seite
```

Neue Orte ans Ende und immer zu zweit. Ein neues Zeichen kommt in `lib/alibi/zeichen.dart`. Die Gesichter sind die Stammgäste des Rätselkabinetts.

## Ansehen

```bash
flutter test --no-pub tool/bild/alibi_test.dart              # spielt einen ganzen Abend, Bilder nach build/bild/alibi_*.png
GERAET=pc LEUTE=8 SPRACHE=en NUR=skizze SAAT=3 flutter test --no-pub tool/bild/alibi_test.dart
flutter test --no-pub tool/bild/alibi_plakat_test.dart       # Plakat und Hintergrund
```
