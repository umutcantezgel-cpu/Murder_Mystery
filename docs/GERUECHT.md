# Das Gerücht

Stille Post mit Buntstiften für zwei bis acht Leute (`/geruecht`, Plakat auf der Startseite, Gästetisch im Büro, große Nummer im bunten Abend). Auf einem Zettel steht ein Satz. Jemand zeichnet ihn, die nächste Person sieht nur die Zeichnung und stellt den Satz dazu ein, die übernächste zeichnet, was dabei herauskam. Am Ende wird Station für Station vorgelesen, und der Laternenbote druckt das Ergebnis samt Berichtigung.

- **Jeder am eigenen Gerät** (`/gemeinsam?ziel=geruecht`, dann `/geruecht/runde`): So viele Zettel gehen herum, wie Leute am Tisch sitzen, alle sind zugleich beschäftigt. Zu zweit zwei Stationen, bis fünf Leute vier, darüber sechs. Je Teil, das ein Bild heil übersteht, bekommt je einen Punkt, wer gezeichnet und wer geraten hat. Danach stimmen alle ab, welche Zeichnung auf die Titelseite kommt.
- **An einem Gerät** (ab drei Leuten): Ein einziger Zettel wandert durch alle Hände. Statt Punkten zählt, wie viel heil angekommen ist.

Niemand tippt etwas ein. Jeder Satz hat drei Teile (Wer? Macht was? Wo?), geraten wird auf drei Walzen mit je acht Möglichkeiten: das Richtige, drei Dinge, die gezeichnet ähnlich aussehen, und vier ganz andere.

## Aufbau

| Datei in `lib/geruecht/` | Aufgabe |
| --- | --- |
| `tisch.dart` | alle Regeln (`Geruechttisch`, `Tischregeln`), ohne Oberfläche |
| `vorrat.dart` | Sätze, Walzen, Zeilen für die Zeitung |
| `kritzelei.dart` | Zeichnung: speichern (höchstens 6000 Zeichen), malen, nach und nach zeigen, Zeichenblatt für Finger, Maus und Tasten |
| `teile.dart` | Stifte, Walzen, Zettel, Beispielbilder |
| `titelseite.dart` | Extrablatt zum Verschicken und die Mappe mit den letzten achtzehn |
| `seite.dart` | der Tisch, für eigene Geräte, für eines und als Nummer im bunten Abend |
| `geruecht_seite.dart` | Startseite des Spiels |

Zeichnungen machen die Zugliste lang. `Zugfolge` schickt sie darum in Stücken, wenn jemand etwas verpasst hat: Der Dienst dazwischen nimmt je Nachricht höchstens 256 KB.

## Inhalt schreiben

`tool/geruecht/saetze.txt` hat je 42 Teile für jede Walze, in Familien zu sechs, die gezeichnet leicht verwechselt werden. Ein `*` im Tun sagt, wo im Deutschen der Ort steht („singt * eine Arie“).

```bash
python3 tool/geruecht/bauen.py                 # prüft und schreibt content/geruecht/vorrat.json
flutter test --no-pub test/geruecht            # Regeln, ein Spiel an einem Gerät, eines an vier
```

Alle Familien müssen gleich groß sein. Geräte mit verschieden vielen Teilen spielen nicht zusammen (`fassung`).

## Ansehen

```bash
flutter test --no-pub tool/bild/geruecht_test.dart                          # an einem Gerät: build/bild/geruecht_*.png
NETZ=1 LEUTE=5 KLEIN=1 SPRACHE=en flutter test --no-pub tool/bild/geruecht_test.dart   # jeder am eigenen
GERAET=pc LEUTE=6 SAAT=7 flutter test --no-pub tool/bild/geruecht_test.dart
flutter test --no-pub tool/bild/geruecht_plakat_test.dart                   # Plakat und Hintergrund
```
