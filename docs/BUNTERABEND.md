# Der bunte Abend

Ein Programm aus allen Partyspielen, mit einem Punktestand für alles (`/gemeinsam?ziel=bunterabend`, dann `/bunterabend`, Plakat auf der Startseite). Zwei bis acht Leute, jeder am eigenen Gerät. Philomena Samt sagt jede Nummer an.

## Das Programm

`Nummernart` in `lib/bunterabend/nummer.dart` sind alle Nummern, `Abendlaenge` das Muster eines Abends (`k` kurz, `g` groß). Nichts kommt zweimal, bevor nicht alles einmal dran war. Es fängt mit „Wer von uns?“ an und hört mit einer großen Nummer auf, die doppelt zählt.

| Nummer | Was geschieht | Punkte |
| --- | --- | --- |
| groß: Das Verhör, Zwei Geschichten, Die Skizze | eine Runde „Das falsche Alibi“, erst ab drei Leuten | 5, 3, 2, sonst 1 |
| groß: Der Augenzeuge | zwei Leute sehen nacheinander einen Zug | 5, 3, 2, sonst 1 |
| groß: Um die Wette | eine Schublade aus dem Rätselkabinett, wer hinten liegt, sucht aus | 5, 3, 2, sonst 1 |
| groß: Das Haus Unruh | ein verschlossener Schrank, ab vier Leuten zwei gleiche für zwei Mannschaften | 5 für alle, die ihn aufbekommen, sonst 2 ab der Hälfte der Fächer, sonst 1 |
| Wer von uns? | alle zeigen auf eine Person | 2, wenn die meisten es auch finden, 1 für die Person |
| Das volle Glas | schätzen, was im Glas war | 3, 2, 1, genau getroffen einen mehr |
| Punkt zwölf | tippen, wenn der unsichtbare Zeiger oben steht | 3, 2, 1 |
| Auf frischer Tat | den Einbrecher am Fenster antippen | 3, 2, 1 |

Sinkt die Zahl der Leute unter drei, springt für eine Alibi-Nummer etwas anderes ein (`umgestellt`).

## Ein Spiel im Spiel

`tisch.dart` (`Buntertisch`) trägt das laufende große Spiel in sich und gibt dessen Züge unverändert weiter: `n <Lauf> …`. Die Seite der Nummer ist dieselbe wie sonst (`AlibirundeTisch`, `ZeugenrundeTisch`, `WettrundeTisch`). Sie bekommt nur einen `Nebentisch` (`lib/alibi/gemeinsam/am_tisch.dart`) mit einer Zugfolge, die über den bunten Abend läuft. Merken, Plätze und Ausgang gehören dem Abend.

Ein weiteres großes Spiel braucht: Regeln als `Tischregeln`, eine Seite mit dem Mixin `AmTisch` und einem `neben`, einen Wert in `Nummernart`, seinen ersten Zug in `_vorhangAuf` und seine Punkte in `_werteGross`.

Eine weitere kurze Nummer braucht: einen Wert in `Nummernart`, eine Seite in `nummern/`, die genau eine Zahl abgibt, und einen Fall in `abstand` oder `_werteKlein`. Alles Zufällige kommt aus `saat`, damit überall dasselbe zu sehen ist.

## Inhalt schreiben

| Datei in `tool/bunterabend/` | Inhalt |
| --- | --- |
| `fragen.txt` | Fragen für „Wer von uns?“, nie über Aussehen oder Geld, niemand soll sich danach schlecht fühlen |
| `ansagen.txt` | was Philomena vor jeder Nummer sagt, zur Eröffnung und vor der letzten |
| `tafel.txt` | was sie zum Punktestand sagt (`fuehrt`, `knapp`, `wechsel`, `schluss`) |

```bash
python3 tool/bunterabend/bauen.py              # prüft die Texte und schreibt content/bunterabend/vorrat.json
flutter test --no-pub test/bunterabend         # Regeln, ausgeloste Abende, ein ganzer Abend an drei Geräten
```

Neue Fragen ans Ende: Der Spielstand merkt sich ihre Nummer.

## Ansehen

```bash
flutter test --no-pub tool/bild/bunterabend_test.dart                        # ein ganzer Abend: build/bild/bunt_*.png
LEUTE=8 KLEIN=1 SPRACHE=en SAAT=9 flutter test --no-pub tool/bild/bunterabend_test.dart
GERAET=pc LAENGE=0 flutter test --no-pub tool/bild/bunterabend_test.dart
flutter test --no-pub tool/bild/bunterabend_plakat_test.dart                 # Plakat und Hintergrund
```
