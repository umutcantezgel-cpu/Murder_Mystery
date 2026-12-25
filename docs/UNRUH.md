# Das Haus Unruh

Ein Spiel für zwei bis acht Leute, die einander nicht auf den Bildschirm schauen: Eine Person steht vor einem verschlossenen Schrank, die andere hat das Handbuch (`/unruh`, Plakat auf der Startseite). Anselm Unruh baut die Schränke, seine Zwillingsschwester Wilhelmine schreibt hinter der Wand das Handbuch dazu, und seit vierzig Jahren reden die beiden nicht.

## So kann man spielen

| Art | Wo | Wer hat was |
| --- | --- | --- |
| verbunden, zwei bis vier Leute | `/gemeinsam?ziel=unruh`, dann `/unruh/runde` | eine Person den Schrank, die anderen je ein paar Seiten des Handbuchs |
| zwei Mannschaften, vier bis acht Leute | ebenda | Anselms und Wilhelmines Leute stehen vor zwei gleichen Schränken. Wer zuerst offen hat, gewinnt |
| als Nummer im bunten Abend | `/bunterabend` | ein frischer Schrank, ab vier Leuten um die Wette |
| Handbuch auf einem zweiten Gerät | `/unruh` und `/unruh/handbuch` | die Nummer der Auflage sagt dem zweiten Gerät, welche Regeln gelten, ein Netz braucht es nicht |
| Handbuch auf Papier | Knopf „Handbuch ausdrucken“ | ein Heft als PDF: Umschlag mit der Auflage und ein Blatt je Werk. Zu den Schränken im Haus stehen nur die Werke darin, die dort vorkommen |
| allein | `/unruh` | beide Zimmer, dazwischen läuft man hin und her, dafür gibt es das 1,6-Fache an Zeit |

Hebel und Rohrpost brauchen zwei Leute zugleich und kommen nur verbunden vor (`Werk.zuZweit`).

### Um die Wette

- Beide Uhren laufen gemeinsam los, sobald alle bereit sind. Klemmt ein Schrank, spielt die andere Mannschaft weiter.
- Jedes offene Fach macht drüben Ärger: der Reihe nach Kuckuck, Licht aus, Wind im Handbuch (`_gegnerWeiter` in `hausspiel.dart`).
- Wer aussucht, tauscht zwei Köpfe durch Antippen oder mischt neu. An den Schrank geht, wer dort bisher am seltensten stand.
- Auch die langsamere Mannschaft kommt im Haus weiter und liest den Brief, bekommt aber nur einen Stern.
- Geht jemand, sodass eine Person allein bleibt, hilft sie der anderen Mannschaft. Wer neu kommt, geht zur kleineren.

## Wie es gebaut ist

- `werk.dart`: die zwölf Werke, `Fach` (ein Werk am Schrank), `Aussen` (Nummer, Kerzen, Tier). In `werke/` hat jedes Werk eine Datei, darin seine Seite im Handbuch (`Schnurbuch`) und sein Fach (`Schnurfach`).
- `handbuch.dart`: `Handbuch(auflage)` lost alle Regeln aus der Nummer. Dieselbe Nummer ergibt auf jedem Gerät dasselbe Buch, auch im Browser. Darum nur `Rng` benutzen, nie `Random(seed)` oder `hashCode`.
- `haus.dart`: `Bauplan` sagt, welche Werke in einem Schrank sitzen: 24 im Haus (`h1` bis `h24`), frische in vier Stufen (`f1` bis `f4`), einer je Tag (`t2026-12-24`).
- `schrank.dart`: ein Schrank mit Uhr, Fehlern und Zwischenfällen. `naechster` kennt den nächsten richtigen Handgriff, davon leben die Tests.
- `tisch.dart`: `Haustisch`, die Regeln an einem Schrank als Züge (siehe `Tischregeln`), auch für eine Person allein. Wer etwas an Regeln oder Schränken ändert, zählt `Haustisch.fassung` hoch.
- `hausabend.dart`: `Hausabend`, ein oder zwei Haustische mit verbundenen Geräten. Ihre Züge gehen als `h Lauf Mannschaft …` durch dieselbe Liste. Dazu `runde.dart` (aussuchen, Mannschaften, Ergebnis), `schranktisch.dart` (eine Mannschaft an ihrem Schrank) und `mannschaft.dart` (Karten und Stand).
- `druck.dart`: das Handbuch als PDF. Eine Seite, die zu hoch wird, schrumpft, und `test/unruh/druck_test.dart` misst alle nach.
- `hausspiel.dart`: die Seite, solange die Uhr läuft. `am_schrank/` zeichnet die Werke, `im_buch/` die Seiten des Handbuchs, `bild/` die Kleinteile aus Holz und Messing.
- `hausstimmen.dart`: Papagei, Anselm und Wilhelmine aus dem Band `unruh`. Fehlt eine Aufnahme, krächzt der Papagei nur, und am Brief gibt es keinen Knopf zum Vorlesen. Uhrwerk und Musik stellt `_werke` in `hausspiel.dart`.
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
flutter test --no-pub test/unruh                # Regeln, alle Schränke, jedes Werk mit echten Tippern, zu dritt und zu fünft um die Wette
```

## Ansehen

```bash
flutter test --no-pub tool/bild/unruh_test.dart                              # alle Werke, alle Seiten: build/bild/unruh_*.png
NUR=buch GERAET=pc SPRACHE=en flutter test --no-pub tool/bild/unruh_test.dart
AM=buch LEUTE=4 KLEIN=1 flutter test --no-pub tool/bild/unruh_runde_test.dart # verbunden, Ben hat das Handbuch
LEUTE=6 VORN=1 flutter test --no-pub tool/bild/unruh_runde_test.dart         # zwei Mannschaften, die andere ist schneller
AUFLAGE=4711 SPRACHE=en flutter test --no-pub tool/bild/unruh_druck_test.dart # das gedruckte Handbuch: build/bild/unruh_handbuch_*.pdf
flutter test --no-pub tool/bild/unruh_plakat_test.dart                       # Plakat und Hintergrund
```
