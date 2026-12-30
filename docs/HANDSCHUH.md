# Der Fehdehandschuh (`/handschuh`)

Ein Duell zu zweit, das als Nachricht hin und her fliegt. Fünf kurze Runden, fünf Finger. Es gibt keinen Server und keine
Anmeldung: Das ganze Duell steht in der Adresse `/#/handschuh?h=<code>`. Wer gerade niemanden zum Streiten hat, geht in den
Fechtclub Blauer Fleck (`?club=1`).

## So läuft ein Duell

1. Wer eine Runde eröffnet, sucht eine von zehn Waffen aus und spielt zuerst. Jede Waffe gibt es nur einmal im Duell.
2. Der Handschuh fliegt los (Teilen des Geräts, Zwischenablage oder QR-Code), dazu eine höfliche Beleidigung.
3. Wer ihn aufhebt, spielt dieselbe Aufgabe und sieht erst danach, was der andere geschafft hat. Dann eröffnet er die nächste Runde.
4. Der bessere Schlag färbt den Finger. Wer nicht mehr einzuholen ist, hat gewonnen.

- Eine Runde darf man zweimal anfangen (falls das Telefon klingelt), danach ist sie verloren (`Hausduell.anlaeufe`).
- In einer Gruppe darf jeder denselben Handschuh aufheben. `Duell.aufgehoben` gibt jedem ein eigenes Duell: Die letzten drei
  Stellen der Nummer sind null, solange der Handschuh am Boden liegt.
- Der eigene oder ein alter Link führt zum Duell, wie es hier liegt (`Handschuhstand.nimmAn`). Ein fertiges Duell, das hier niemand
  kennt, darf man sich nur ansehen.
- Der Code hat eine Prüfzahl. Fehlt unterwegs ein Stück, sagt die Seite das. Kommt er aus einer neueren Fassung mit einer
  unbekannten Waffe, auch.

## Dateien

| Datei | Was drinsteht |
| --- | --- |
| `lib/handschuh/waffe.dart` | Die zehn Waffen, was besser ist, Punkte und die gespielten Schläge des Clubs |
| `lib/handschuh/duell.dart` | Regeln und der Code im Link |
| `lib/handschuh/stand.dart` | Was im Spielstand liegt (`MetaStore.handschuh`) |
| `lib/handschuh/spiel.dart` | Eine Waffe spielen: die kurzen Nummern des bunten Abends, Klingelsturm und Überstunden des Butlers, ein Rätsel aus dem Kabinett |
| `lib/handschuh/handschuh_seite.dart` | Alle Seiten des Duells |
| `lib/handschuh/club.dart` | Alle Seiten des Fechtclubs |
| `lib/handschuh/teile.dart`, `bild.dart` | Klingen, Koffer, Wurf, Einschlag, Briefe und alles Gemalte |
| `tool/handschuh/*.txt` | Texte, danach `python3 tool/handschuh/bauen.py` |

## Neue Waffe

Hinten an `Waffe` anhängen, nie dazwischen: Die Stelle steht in jedem verschickten Handschuh. Dann `daneben`, `punkte`, `wort` und
`ausgedacht`, ein Bild in `maleWaffe`, ein Eintrag `[waffe …]` in `worte.txt` und im Prüfer von `bauen.py`. Der Test
„Der Fechtclub spielt so gut, wie er soll“ misst, ob `ausgedacht` und `punkte` zusammenpassen.

Bemerkungen in `spitzen.txt` ebenso nur hinten anhängen: Mit reist die Nummer, jeder liest sie in seiner Sprache.

## Der Club

Zwölf Mitglieder, eins nach dem anderen, danach in drei Stärken noch einmal. Jedes hat Waffen, die es kann, und eine, die es nicht
leiden mag. Nach dem ersten Sieg kommt der Brief, um den es ging, und was daran auffällt. Mit elf Funden darf man jemanden
beschuldigen. Wie die Geschichte ausgeht, steht nur in `tool/handschuh/club.txt` und `worte.txt`, nicht in Bildern oder Texten nach
außen.

## Ansehen und prüfen

- Alle Seiten: `flutter test --no-pub tool/bild/handschuh_test.dart` (GERAET=pc, SPRACHE=en, SZENE=duell,runden,club).
- Plakat, Hintergrund, alle Waffen: `tool/bild/handschuh_plakat_test.dart`.
- `test/handschuh/`: Regeln, Code, ein ganzes Duell zwischen zwei Geräten, der ganze Club.

Die Stammrunde bekommt nichts gemeldet: In ihrem Buch steht, wer an einem Abend zusammen am Tisch saß.
