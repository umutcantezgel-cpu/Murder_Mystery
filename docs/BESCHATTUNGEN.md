# Beschattungen

Allein spielbar, Seite `/beschattungen`. Zehn Aufträge in einer Altstadt am Tag, in der Dämmerung und am Abend: Jemand kommt in die Detektei, der Detektiv folgt jemandem durch die Stadt, macht Bilder und sagt an der Fotowand, was sie zeigen. Danach entscheidet er, was er weitersagt.

## Ablauf eines Auftrags

1. **Gespräch** (`anfang`), danach „Woran du die Person erkennst“ (`woran`).
2. **Straße**, ein oder zwei Abschnitte. Regeln in `lib/game/beschattung.dart`, Karte in `lib/beschattung/karte.dart`, Oberfläche in `lib/beschattung/strasse.dart`.
3. **Fotowand** (`lib/beschattung/wand.dart`): zwei oder drei Fragen. Die Antwort wird mit einem eigenen Bild belegt.
4. **Entscheidung** (`wahl`) mit Folgen, die als Merker gespeichert werden, und ein **Nachspiel**.
5. **Album**: Ein Bild bleibt und wird zum Titelbild des Auftrags.

Drei Sterne: alle wichtigen Augenblicke fotografiert, nie aufgefallen und nie verloren, jede Frage beim ersten Mal richtig.

## Regeln auf der Straße

- Gesehen zu werden ist erlaubt. Verdächtig wird, wer zu nah ist, rennt oder immer wieder auftaucht. Stutzt die Person, bleibt ein Rest Verdacht hängen.
- An Bänken, Ständen, Litfaßsäulen und der Haltestelle taucht man unter. Einmal je Auftrag lassen sich Mantel und Hut tauschen.
- Ist die Spur kalt, darf man zweimal jemanden fragen.
- Durch den Sucher läuft die Zeit langsam. Wie gut ein Bild ist, hängt vom Abstand und von der Richtung ab, nicht vom Zielen.
- Alles hängt nur von der Zeit ab, nie vom Spieler. Darum geht es nach einem Fehler ab der letzten Station mit `merke` weiter.

`art` eines Abschnitts:

| Wert | Was zu tun ist |
| --- | --- |
| `folgen` | der Person folgen (Vorgabe) |
| `entdecken` | die Person mit `folgtBis` geht dem Detektiv nach; in drei Gegenden fotografieren, dann gilt ihr Ruf als gegeben |
| `fuehren` | sie folgt ebenfalls; der Detektiv bringt sie nach `hin`, ohne sich lange umzudrehen |

## Aufträge schreiben

Quelle ist Python: `tool/beschattung/auftraege/a*.py`, jeder Text als „Deutsch // English“. Danach:

```
python3 tool/beschattung/auftraege/bauen.py
ZEIG=1 AUFTRAG=<id> flutter test --no-pub test/beschattung/auftraege_test.dart
AUFTRAG=<id> flutter test --no-pub test/beschattung/seite_test.dart
```

`bauen.py` prüft Orte, Rufe, Augenblicke und Gedankenstriche und schreibt `content/beschattung/`. Der erste Test lässt einen Probespieler durch die Straße gehen: Er muss jeden Abschnitt schaffen, ohne aufzufallen, und alle wichtigen Augenblicke sehen. Mit `ZEIG=1` steht dabei, wann die Person wo ist. Der zweite spielt den ganzen Auftrag mit der echten Oberfläche.

Eine Station (`s(ort, pause, …)`):

- `ort` ist eine Kennung aus `content/beschattung/altstadt/raeume.json` oder `(x, y)`.
- `umdrehen` (2,7 Sekunden: eine zum Ankündigen, 1,7 zum Umsehen), `blick` (Himmelsrichtung, `kamera`, Ort oder Punkt).
- `tut`: `uhr`, `notiz`, `tasse`, `verschraenkt`, `umsehen`, `reden`, `zuhoeren`, `lachen`, `hurra`, `zeitung`, `geben`, `winken`, `foto`, `tanz`.
- `traegt`: `koffer`, `aktentasche`, `paket`, `umschlag`, `blumen`, `korb`, `buecher`, `geigenkasten`, `tuete`, `schirm`, `schirmzu`; `''` legt es weg.
- `moment` ist ein Augenblick aus `augenblicke`, `sagt` eine Sprechblase, `merke` ein Punkt zum Weitermachen.
- `ruft` und `wartet` stimmen mehrere Leute ab, `erst` lässt jemanden erst auf einen Ruf erscheinen.

Belege an der Wand (`beweis`) sind Augenblicke oder `wer:<id>` für ein gutes Bild einer Person. Eine Gesprächszeile kann als dritten Wert einen Merker haben (`'x'` oder `'!x'`), auch aus einem früheren Auftrag.

Was leicht schiefgeht:

- Der Detektiv darf nicht vor der Person starten, wenn sie auf ihn zugeht.
- Augenblicke brauchen mindestens fünf Sekunden und Platz davor. Steht eine Person zwischen Kamera und Ziel, liegt sie im Bild vorn: Größeres x + y ist näher an der Kamera.
- Zwei Leute, die etwas zugleich tun, warten aufeinander. Pausen laufen sonst auseinander.
- Niemand ist nur böse, kein offenes Feuer, kein Alkohol, nichts, was nach Blut aussieht.

## Die Stadt

`tool/beschattung/altstadt.py` baut `content/beschattung/altstadt/`. Häuser (`bauten`) zeichnet `lib/game/scene/haeuser.dart`, Straßenmöbel `stadtmoebel.dart`. Wetter `clear`, `rain`, `fog`, `snow`, Zeit `tag`, `daemmerung`, `abend`.

## Bilder

```
AUFTRAG=<id> GERAET=hoch|quer|pc ZEIT=20,60 [ABSCHNITT=1] [FOTO=1] flutter test --no-pub tool/bild/beschattung_bogen_test.dart
AUFTRAG=<id> GERAET=hoch|pc flutter test --no-pub tool/bild/beschattung_seiten_bogen_test.dart
```
