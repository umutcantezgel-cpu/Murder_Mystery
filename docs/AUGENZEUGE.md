# Der Augenzeuge

Ein Zug fährt am Bahnübergang vorbei, in den hellen Fenstern sitzen Leute. Danach baut man ein Gesicht aus dem Gedächtnis nach, oder nach dem, was jemand anderes erzählt (`/augenzeuge`, Plakat auf der Startseite, Gutschein in der Zeitung).

## Vier Arten zu spielen

- **Der Zug des Tages** (`/augenzeuge?tag=heute`): für alle derselbe, einmal am Tag. Das Ergebnis lässt sich verschicken, ohne ein Gesicht zu verraten.
- **Allein**: Bummelzug, Eilzug, Nachtexpress (`Zugart`: wie viele Fenster, wie lange man hineinsieht, wie ähnlich sich die Leute bei der Gegenüberstellung sind). Eine Fahrt hat fünf Vorbeifahrten: nachbauen (`Frageart.bauen`) oder unter ähnlichen Leuten wiedererkennen.
- **Zusammen an einem Gerät** (`tischrunde.dart`): Eine Person sieht den Zug allein und beschreibt das Gesicht nach einer Vorgabe („wie ein Haus, das du verkaufen willst“). Die anderen bauen gegen die Uhr.
- **Jeder am eigenen Gerät** (`/gemeinsam?ziel=augenzeuge`, dann `/augenzeuge/runde`): zwei bis acht Leute. Alle bauen zugleich, danach hängen die Bilder nebeneinander. Punkte gibt es für jedes richtige Teil, für die Person am Fenster den Schnitt der anderen.

Ein Gesicht hat acht Griffe (`Griff`): Haare, Haarfarbe, Hut, Brille, Bart oder Schmuck, Kleidung, Farbe und etwas Auffälliges. Haut und Gesichtszüge stehen von Anfang an fest, danach wird nie gefragt. Was ein Hut verdeckt, zählt nicht (`Gesicht.trifft`).

## Zusammen über das Netz

`gemeinsam/tisch.dart` rechnet, `gemeinsam/seite.dart` zeigt. Alles, was jeder Tisch braucht (Plätze, Züge, Zurufe, „Nicht länger warten“, wer die Runde führt), steht in `lib/alibi/gemeinsam/am_tisch.dart` und gilt für „Das falsche Alibi“ genauso. Ein weiteres Spiel dieser Art braucht:

1. eine Klasse mit `Tischregeln`, die aus Zügen einen Stand rechnet,
2. eine Seite mit dem Mixin `AmTisch`,
3. einen Namen in `RundenKapitel` mit der Zahl der Plätze und seine Route in `Routes.rundeIn`.

## Inhalt schreiben

| Datei in `tool/augenzeuge/` | Inhalt |
| --- | --- |
| `teile.txt` | Namen der Teile, in derselben Reihenfolge wie in `gesicht.dart` |
| `vorgaben.txt` | wie die Person am Fenster beschreiben muss |
| `gesucht.txt` | weshalb jemand gesucht wird, immer etwas Harmloses |
| `urteil.txt` | was zu so vielen Treffern zu sagen ist |

```bash
python3 tool/augenzeuge/bauen.py               # prüft die Texte und schreibt content/augenzeuge/vorrat.json
flutter test --no-pub test/augenzeuge          # Fahrplan, Regeln, ein ganzes Spiel an drei Geräten
```

Neue Vorgaben ans Ende: Der Spielstand merkt sich ihre Nummer. Sie müssen zu jedem Gesicht passen und dürfen sich nicht über das Aussehen lustig machen, nur über die Art zu beschreiben.

## Ansehen

```bash
flutter test --no-pub tool/bild/augenzeuge_test.dart                      # allein und an einem Gerät: build/bild/zeuge_*.png
GERAET=pc ZUG=nacht SAAT=3 NUR=allein flutter test --no-pub tool/bild/augenzeuge_test.dart
LEUTE=8 KLEIN=1 SPRACHE=en flutter test --no-pub tool/bild/augenzeuge_runde_test.dart   # jeder am eigenen Gerät: build/bild/zeugenrunde_*.png
flutter test --no-pub tool/bild/augenzeuge_plakat_test.dart               # Plakat und Hintergrund
```
