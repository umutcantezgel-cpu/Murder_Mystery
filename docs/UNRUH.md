# Das Haus Unruh

Ein Spiel für zwei bis vier Leute, die einander nicht auf den Bildschirm schauen: Eine Person steht vor einem verschlossenen Schrank, die andere hat das Handbuch (`/unruh`, Plakat auf der Startseite). Anselm Unruh baut die Schränke, seine Zwillingsschwester Wilhelmine schreibt hinter der Wand das Handbuch dazu, und seit vierzig Jahren reden die beiden nicht.

## Drei Arten zu spielen

| Art | Wo | Wer hat was |
| --- | --- | --- |
| verbunden, zwei bis vier Leute | `/gemeinsam?ziel=unruh`, dann `/unruh/runde` | eine Person den Schrank, die anderen je ein paar Seiten des Handbuchs |
| Handbuch auf einem zweiten Gerät | `/unruh` und `/unruh/handbuch` | die Nummer der Auflage sagt dem zweiten Gerät, welche Regeln gelten, ein Netz braucht es nicht |
| allein | `/unruh` | beide Zimmer, dazwischen läuft man hin und her, dafür gibt es das 1,6-Fache an Zeit |

Hebel und Rohrpost brauchen zwei Leute zugleich und kommen nur verbunden vor (`Werk.zuZweit`).

## Wie es gebaut ist

- `werk.dart`: die zwölf Werke, `Fach` (ein Werk am Schrank), `Aussen` (Nummer, Kerzen, Tier). In `werke/` hat jedes Werk eine Datei, darin seine Seite im Handbuch (`Schnurbuch`) und sein Fach (`Schnurfach`).
- `handbuch.dart`: `Handbuch(auflage)` lost alle Regeln aus der Nummer. Dieselbe Nummer ergibt auf jedem Gerät dasselbe Buch, auch im Browser. Darum nur `Rng` benutzen, nie `Random(seed)` oder `hashCode`.
- `haus.dart`: `Bauplan` sagt, welche Werke in einem Schrank sitzen: 24 im Haus (`h1` bis `h24`), frische in vier Stufen (`f1` bis `f4`), einer je Tag (`t2026-12-24`).
- `schrank.dart`: ein Schrank mit Uhr, Fehlern und Zwischenfällen. `naechster` kennt den nächsten richtigen Handgriff, davon leben die Tests.
- `tisch.dart`: `Haustisch`, die Regeln am Tisch als Züge (siehe `Tischregeln`), auch für eine Person allein. Wer etwas an Regeln oder Schränken ändert, zählt `Haustisch.fassung` hoch.
- `hausspiel.dart`: die Seite, solange die Uhr läuft. `am_schrank/` zeichnet die Werke, `im_buch/` die Seiten des Handbuchs, `bild/` die Kleinteile aus Holz und Messing.
- `uhr.dart`: Die Uhr am Schrank gilt. Alle drei Sekunden stellt sie die der anderen nach, damit beide Hebel zugleich fallen können.

Ein neues Werk braucht: einen Wert in `Werk`, eine Datei in `werke/`, einen Teil in `Handbuch`, ein Bild in `am_schrank/werkbild.dart`, eine Seite in `im_buch/buchbild.dart`, seine vier Zeilen in `tool/unruh/seiten.txt` und einen Platz in `Bauplan.haus`.

## Inhalt schreiben

| Datei in `tool/unruh/` | Inhalt |
| --- | --- |
| `briefe.txt` | je Schrank der Name und beide Briefhälften. Erst zusammen ergeben sie etwas |
| `seiten.txt` | Überschriften und Erklärungen am Schrank und im Handbuch |
| `regeln.txt`, `worte.txt` | die Sätze der Regeln und alle Wörter für Farben, Tiere, Monde |
| `papagei.txt` | 28 Wörter je Sprache, die sich leicht verhören lassen |
| `stimmen.txt` | Auftrag, Lob, Trost, der Kuckuck und die Frage nach der letzten Pflaume |

```bash
python3 tool/unruh/bauen.py                     # prüft die Texte und schreibt content/unruh/vorrat.json
flutter test --no-pub test/unruh                # Regeln, alle Schränke, jedes Werk mit echten Tippern, eine Runde zu dritt
```

## Ansehen

```bash
flutter test --no-pub tool/bild/unruh_test.dart                              # alle Werke, alle Seiten: build/bild/unruh_*.png
NUR=buch GERAET=pc SPRACHE=en flutter test --no-pub tool/bild/unruh_test.dart
AM=buch LEUTE=4 KLEIN=1 flutter test --no-pub tool/bild/unruh_runde_test.dart # verbunden, Ben hat das Handbuch
flutter test --no-pub tool/bild/unruh_plakat_test.dart                       # Plakat und Hintergrund
```
