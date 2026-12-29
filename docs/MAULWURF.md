# Maulwurf im Haus

Das große Spiel für fünf bis zwölf Leute (`/maulwurf`, Plakat auf der Startseite, Gästetisch im Büro, Abendkasse). Mit einem Gerät, das herumgeht, oder jeder am eigenen (`/gemeinsam?ziel=maulwurf`). Eine Nacht dauert eine halbe bis eine ganze Stunde.

- **Fünf Aufträge.** Wer die Lampe hat, schlägt vor, wer geht, alle stimmen ab. Der dritte Vorschlag gilt ohne Abstimmung. Danach wandert die Lampe.
- **Im Einsatz** legt jeder heimlich eine Karte in den Umschlag. Ehrliche Leute können nicht danebengreifen, Maulwürfe dürfen es sich aussuchen. Ein Patzer genügt, damit der Auftrag schiefgeht, im vierten braucht es ab sieben Leuten zwei.
- **Der Fund.** Glückt ein Auftrag, bekommt eine Person etwas zu sehen und darf darüber erzählen, was sie will: einen Zettel (wie viele von dreien graben), ein Foto (halten zwei zur selben Seite?) oder eine Karteikarte (eine Person, die Wahrheit).
- **Drei Laternen:** Die Maulwürfe zeigen sich und haben noch eine Gelegenheit, die Quelle zu erraten. **Drei Hügel:** Der Tisch darf noch einmal auf alle Maulwürfe zeigen.
- Am Ende liegt der **Nachtbericht** da: wer was war, wer wirklich danebengegriffen hat, was auf den Funden stand. Er lässt sich verschicken.

## Wer mitspielt

| Rolle | weiß | ab Stufe |
| --- | --- | --- |
| Laterne | nichts | 1 |
| Quelle | wer gräbt, außer dem Schatten | 1 |
| Maulwurf | die anderen Maulwürfe, außer dem Einzelgänger | 1 |
| Zwillinge | voneinander, dass sie sauber sind | 2 |
| Tollpatsch | dass der erste eigene Einsatz schiefgeht | 2 |
| Schatten | wie ein Maulwurf, nur sieht ihn die Quelle nicht | 3 |
| Einzelgänger | nichts, und niemand weiß von ihm (ab drei Maulwürfen) | 3 |

Zwei Maulwürfe bei fünf und sechs Leuten, drei bis neun, vier bis elf, fünf bei zwölf.

## Aufbau

| Datei | Aufgabe |
| --- | --- |
| `lib/maulwurf/tisch.dart` | alle Regeln (`Maulwurftisch`), ohne Oberfläche; derselbe Tisch für ein Gerät und für viele |
| `lib/maulwurf/vorrat.dart` | Orte, Sätze der Nachtzentrale, Nachfragen, vier Gesichter zusätzlich zu den acht vom falschen Alibi |
| `lib/maulwurf/stand.dart` | Spielstand: gespielte Nächte, Stufe, welche Orte schon dran waren |
| `lib/maulwurf/maulwurf_seite.dart` | Startseite |
| `lib/maulwurf/seite.dart` | der Tisch, eine Seite je Phase |
| `lib/maulwurf/teile.dart` | Köpfe zum Antippen, Umschläge, Karten, Laternenreihe, Rollen |
| `lib/maulwurf/bericht.dart` | Enthüllung, Urkunden, was wirklich geschah, das Bild zum Verschicken |
| `lib/maulwurf/nachtbild.dart` | alles Gemalte: zehn Häuser bei Nacht, Laterne, Maulwurf, Hügel, das Büro |
| `tool/maulwurf/` | die Texte und `bauen.py` |

An einem Gerät trägt ein, wer die Lampe hat: Vorschlag, Daumen, Fund und Anklage geschehen offen auf dem Tisch. Nur für Rollen, Einsatz und Fund geht das Gerät von Hand zu Hand, im Kreis und mit einer Seite dazwischen, auf der nichts Geheimes steht. Wo auf der Karte links und rechts was liegt, ist jedes Mal ausgelost.

## Weiterschreiben

`tool/maulwurf/*.txt`, danach `python3 tool/maulwurf/bauen.py` (prüft und schreibt `content/maulwurf/vorrat.json`).

- `orte.txt`: `[kennung] haus zeichen`, dann Name, Auftrag, was bei Erfolg und was bei einem Patzer geschieht. Häuser und Zeichen stehen in `nachtbild.dart` (`Hausart`, `einsatzzeichen`).
- `zentrale.txt`: was Notburga Zapf am Telefon sagt, je Anlass. Diese Sätze werden eingesprochen (Band `maulwurf`, Stimme `zapf`). Ein geänderter Satz bleibt stumm, bis er neu aufgenommen ist.
- `nachfragen.txt`: eine Frage zum Vorlesen, wenn etwas schiefging. Sie zeigt auf niemanden.
- Keine Ziffern, keine Gedankenstriche, höchstens fünfundzwanzig Wörter je Satz, nichts mit Alkohol, Rauchen oder Blut.
- Ändern sich Orte, ändert sich auch die Fassung: Zwei Geräte mit verschiedenen Fassungen sagen Bescheid, statt verschiedene Orte zu zeigen.

## Ansehen und prüfen

```bash
flutter test --no-pub test/maulwurf                             # tausend ausgeloste Nächte, ein Gerät, eigene Geräte
flutter test --no-pub tool/bild/maulwurf_test.dart              # alle Seiten: build/bild/maulwurf_*.png
LEUTE=12 STUFE=2 KLEIN=1 SPRACHE=en flutter test --no-pub tool/bild/maulwurf_test.dart
NETZ=1 LEUTE=6 flutter test --no-pub tool/bild/maulwurf_test.dart
flutter test --no-pub tool/bild/maulwurf_plakat_test.dart       # Plakat und Hintergrund
```
