# Die Stammrunde

Das Hinterzimmer, in dem alle Partyspiele zusammenlaufen (`/stammrunde`, erstes Plakat in der Partyreihe, Gästetisch im Büro). Die Runde sagt einmal, wer da ist, sucht ein Spiel aus, und jedes Spiel trägt sich am Ende selbst ein. Wer gewinnt, nimmt den Wanderpokal mit.

- **Der Pokal** bleibt bei der Person, die ihn hat und wieder gewinnt. Sonst geht er an die Siegerin oder den Sieger; gewinnen mehrere, an die Person, die am längsten auf ihn wartet. Mit jeder Übergabe hängt ein Ding mehr daran. Gewinnen alle zusammen oder steht es gleich, bleibt er, wo er ist.
- **Dankesrede**: eine halbe Minute, drei Wörter müssen vorkommen. Danach zählt der Beifallmesser sechs Sekunden lang mit.
- **Das Protokollbuch** schreibt Willibald Zwirn, Schriftführer. Am Rand steht nach und nach seine eigene Geschichte.
- **Türschilder** hängen bei der Person, die etwas am häufigsten geschafft hat (ab zweimal), und wandern.
- **24 Vorhaben** bringen je ein Ding ins Zimmer und zwei Sterne. Das letzte, „Ein Stuhl mehr“, gilt, wenn alle anderen geschafft sind.
- **Fremde Spiele** kommen über „Etwas anderes gespielt“ ins Buch.

Alles liegt nur auf dem eigenen Gerät. Spielt jede Person an ihrem eigenen, führt jedes Gerät sein eigenes Buch.

## Aufbau

| Datei in `lib/stammrunde/` | Aufgabe |
| --- | --- |
| `stand.dart` | der Spielstand und alles, was daraus folgt (`Rundenlauf`): Pokal, Schilder, Vorhaben |
| `melden.dart` | womit sich Spiele eintragen (`meldeRunde`, `meldeHeutige`) und die Zeile an ihrem Ende (`Pokalzeile`, `Siegerfrage`) |
| `vorrat.dart` | die Texte und das Protokollbuch (`Protokollbuch`) |
| `zimmermaler.dart`, `zimmer.dart` | das Zimmer mit allem, was dazukommt, und wer darin sitzt |
| `pokal.dart` | die Kaffeekanne und ihre zwanzig Dinge |
| `wand.dart`, `buch.dart`, `feier.dart`, `abendbild.dart` | Mitglieder, Vorhaben, Vitrine; Buchseiten; Rede und Beifall; das Bild zum Verschicken |
| `seite.dart` | die Seite |

Ein Abend geht bis fünf Uhr früh (`spieltag`). Mitglieder werden am Namen erkannt. Gespeichert werden nur die Spiele selbst, höchstens 1200; Pokal, Schilder und Vorhaben rechnet `Rundenlauf` jedes Mal daraus aus. Eine neue Regel gilt darum auch rückwirkend.

## Ein neues Partyspiel eintragen

- Läuft es über `AmTisch`: im Augenblick des Endes `insBuch([(Kennung, Name)…], sieger: spitze(…), glanz: {…})`, die Besten zuerst, und auf der letzten Seite `pokalzeile`. Als Nummer im bunten Abend zählt es dann von selbst nicht mit.
- Läuft es nur an einem Gerät: `meldeRunde(meta, spiel: …, leute: …)` und `const Pokalzeile()`.
- Kennt es keine Namen: `meldeHeutige` (alle zusammen) oder `Siegerfrage` (Banden, Kennung in `nachgefragt`).
- In `tool/stammrunde/protokoll.txt` einen Abschnitt `[spiel.<kennung>]` schreiben und die Kennung in `bauen.py` ergänzen. Ohne ihn steht der Satz für fremde Spiele da.
- Der Name kommt aus `Partyspiel.titel`, sonst aus `_artname` in `seite.dart`.

## Texte schreiben

`tool/stammrunde/*.txt`, danach `python3 tool/stammrunde/bauen.py` (prüft Länge, Ziffern, Platzhalter und schreibt `content/stammrunde/vorrat.json`). Platzhalter stehen im Kopf von `protokoll.txt`. Von Personen steht nur der Name da, nie „er“ oder „sie“. Neue Dinge für den Pokal hinten anfügen und in `pokal.dart` zeichnen; neue Vorhaben brauchen ein Ding in `zimmermaler.dart`.

```bash
flutter test --no-pub test/stammrunde
flutter test --no-pub tool/bild/stammrunde_test.dart              # GERAET=pc, KLEIN=1, SPRACHE=en, SPIELE=60, LEUTE=9
flutter test --no-pub tool/bild/stammrunde_plakat_test.dart       # Plakat und Hintergrund
```
