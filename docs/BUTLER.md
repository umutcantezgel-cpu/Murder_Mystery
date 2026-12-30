# Der Butler war’s!

Winzige Aufgaben im Sekundentakt (`/butler`, Plakat auf der Startseite, Gästetisch im Büro, Abendkasse). Eine Glocke klingelt, ein Wort steht da, und du tust es sofort. Fünf Sekunden später klingelt es im nächsten Zimmer.

- **Zwölf Abende** erzählen eine Geschichte: Du dienst bei Leuten, bei denen jedes Mal etwas verschwindet, und Detektiv Zeigefinger weiß immer schon, wer es war. Jeder Abend endet mit einem Hauptgang.
- **Dienst des Tages** (`?tag=heute`): zwölf Klingeln, für alle dieselben. **Überstunden** hören erst auf, wenn alle Handschuhe voller Flecken sind; jede fünfzehnte Klingel ist ein Hauptgang und wäscht einen Handschuh. Im **Übungsraum** übt man eine Aufgabe allein.
- **Reihum** für zwei bis acht Leute: Das Gerät wandert nach jeder Klingel, wer drei Flecken hat, ist raus.
- **Duell** (`?duell=1`): zwei Leute, ein Gerät, dieselbe Aufgabe zur selben Zeit. Hochkant liegt das Gerät zwischen beiden, und die obere Hälfte steht auf dem Kopf. Am Rechner spielt eine Person mit W, A, S, D und Leertaste, die andere mit Pfeilen und Eingabe.
- **Großer Empfang** (`/butler/runde`, Treffpunkt mit Ziel `butler`): zwei bis acht Leute, jeder am eigenen Gerät. Bei allen klingelt es im selben Augenblick, alle bekommen dieselbe Aufgabe. Geschafft gibt einen Punkt, am schnellsten geschafft noch einen, und wer am schnellsten war, spielt jemandem für die nächste Klingel einen **Streich**. Wer hinten liegt, sucht das Zimmer für den nächsten Gang aus. Geht auf der Großen Bühne.
- Vier Handschuhe sind vier Leben. Wer einen Abend zweimal nicht schafft, bekommt einen Handschuh geschenkt oder darf weiter. **Gemächlicher Dienst** macht alles ein Drittel langsamer, die Sterne gibt es trotzdem.
- Am Ende steht ein **Arbeitszeugnis**, in dem alles freundlich klingt, samt Übersetzung.

## Aufbau

| Datei | Aufgabe |
| --- | --- |
| `lib/butler/aufgabe.dart` | was eine Aufgabe ist: `Griff`, `Hand`, `Los`, die Grundlagen `Schieber` und `Wahl` |
| `lib/butler/aufgaben_a.dart` bis `aufgaben_e.dart` | die kleinen Aufgaben |
| `lib/butler/haupt.dart` | die vier Hauptgänge: Torte, Flur, Polonaise, Menü |
| `lib/butler/werk.dart` | das Verzeichnis mit allen Kennungen |
| `lib/butler/pinsel.dart` | der Malkasten: Farben, Handschuhe, Gäste, Zimmer, Geschirr |
| `lib/butler/dienst.dart` | was wann klingelt, Tempo, Flecken, Sterne, ohne Oberfläche |
| `lib/butler/ablaeufe.dart` | allein, reihum, Duell |
| `lib/butler/spielwerk.dart` | Uhr und Hände: Brett, Befehl, Spiel, Ergebnis |
| `lib/butler/buehne.dart` | zeigt ein Spielwerk auf dem ganzen Bildschirm, Finger, Maus, Tasten, Pause |
| `lib/butler/zeichen.dart` | Klingelbrett, Befehl, Kerze, die Handzeichen |
| `lib/butler/bilder.dart` | die stehenden Bilder der Geschichte |
| `lib/butler/zeugnis.dart` | das Arbeitszeugnis, auch zum Verschicken |
| `lib/butler/stand.dart` | Spielstand |
| `lib/butler/butler_seite.dart` | alle Seiten |
| `tool/butler/` | die Texte und `bauen.py` |

Die Bühne ist 400 mal 400 Einheiten groß und immer ganz zu sehen. Was darüber hinausgeht (`ganz`), füllt das Bild auf hohen und breiten Schirmen: Arme, Körper und Böden müssen bis zum Rand reichen.

## Großer Empfang

| Datei | Aufgabe |
| --- | --- |
| `lib/butler/gemeinsam/tisch.dart` | die Regeln: Gänge, Klingeln, Streiche, Punkte, wie lange jeder Schritt dauert |
| `lib/butler/gemeinsam/lauf.dart` | eine einzige Klingel als `Ablauf` für das Spielwerk |
| `lib/butler/gemeinsam/seite.dart` | alle Seiten am Handy, dazu die Uhr |
| `lib/butler/gemeinsam/gross.dart` | die Große Bühne: links das Haus zum Zuschauen (`Butlerblick`), rechts für alle eine Haube |
| `lib/butler/gemeinsam/hauben.dart` | Haube, Törtchen, Scherben, Zimmerkarten |
| `lib/butler/streich.dart` | die sieben Streiche: was sie mit dem Bild machen und wo der Finger dann ankommt |

- Jedes Gerät zählt mit. Ist die Zeit eines Schritts um (`frist`), meldet es zuerst das Gerät, das die Liste führt, zweieinhalb Sekunden später jedes andere. Wer nicht abgegeben hat, gilt als eingeschlafen, und niemand wartet mehr auf ihn, bis sich das Gerät wieder meldet.
- Ein Streich ändert nie die Aufgabe, nur wie man sie sieht. Verdreht oder verkleinert er das Bild, muss `heraus` den Finger zurückrechnen und `pfeil` die Tasten. „Eile“ gibt es vor dem Hauptgang nicht.
- Niemanden trifft es zweimal hintereinander, und wer hinten liegt, hat Ruhe, solange noch zwei zur Wahl stehen.
- Wer gemächlich dient, bekommt mehr Zeit. Verglichen wird umgerechnet, das ist also weder Vorteil noch Nachteil.
- Ein neuer Streich kommt **hinten** an `Streich` und braucht `emp_streich_name`, `emp_trifft_dich` und `emp_trifft`. Alte Fassungen der App spielen dann nicht mehr mit (`fassung`).

## Eine Aufgabe dazu

1. Klasse in eine der Aufgabendateien, abgeleitet von `Aufgabe`: `griff`, `tick`, `druck`, `zug`, `wisch`, `maleHinten` (steht still, wird als Bild gemerkt) und `male`. Fertig ist sie mit `gut()` oder `schlecht()`. Alles Zufällige kommt aus `los.z`, damit im Duell und beim Dienst des Tages alle dasselbe sehen.
2. Eintrag in `aufgaben` (`werk.dart`), **hinten anhängen**.
3. Text in `tool/butler/aufgaben.txt`, danach `python3 tool/butler/bauen.py`.
4. In `test/butler/koenner.dart` zeigen, wie ein Mensch sie löst, mit dem Finger und mit Tasten.

Jede Aufgabe geht mit einem Finger **und** nur mit Pfeilen und einem Knopf. Farben allein entscheiden nie etwas. Nichts mit Alkohol, Rauchen oder Blut.

## Im bunten Abend

`lib/bunterabend/nummern/butler.dart`: acht Klingeln aus derselben Saat für alle, das Tempo steigt nach jeder zweiten. Neue Aufgaben kommen dort von selbst vor.

## Die Geschichte

`tool/butler/abende.txt` (zwölf Abende, je fünf Texte), `schluss.txt` (das Ende), `zeugnis.txt` (Zeugnissprache), `worte.txt` (Zimmer, Namen, kurze Rufe). Keine Ziffern, keine Gedankenstriche, höchstens 25 Wörter je Satz, das Jahr wird nie genannt. Wie es ausgeht, gehört nicht in Bilder und Texte nach außen.

## Ansehen und prüfen

```
flutter test --no-pub test/butler                        # Könner löst jede Aufgabe auf jeder Stufe und spielt alle Abende durch
flutter test --no-pub tool/bild/butler_test.dart         # alle Aufgaben: NUR=tee,katze SCHWER=2 BREIT=1 HOCH=1
flutter test --no-pub tool/bild/butler_seite_test.dart   # alle Seiten: GERAET=pc KLEIN=1 QUER=1 SPRACHE=en SZENE=duell
flutter test --no-pub tool/bild/empfang_test.dart        # eine ganze Partie Großer Empfang: LEUTE=6 WAND=1 (Bühne) SCHELM=1 GERAET=pc
flutter test --no-pub tool/bild/butler_plakat_test.dart  # Plakat und Hintergrund
```
