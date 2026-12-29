# Blinde Passagiere (`/passagiere`)

Du bist Zahlmeister auf dem Dampfer Kormoran. Am runden Tisch von Kapitänin Thora Mewes sitzen jeden Abend ein paar Leute
ohne Fahrkarte. Wer eine Karte hat, sagt die Wahrheit, wer keine hat, sagt etwas Falsches. Jeder Beruf weiß etwas anderes
über den Tisch. Man hört zu, vergleicht und fragt am Ende: „Die Fahrkarte, bitte!“

- **Überfahrt**: vier Routen (Donau 3, Mittelmeer 5, Atlantik 7, Welt 12 Abende). Am Tag steuert man auf der Seekarte eine
  Stelle an (Begegnung, Kiosk, Kombüse, Landgang, Kaffeetafel, Postboot) und sieht dort schon, wie das Wetter am Abend wird.
  Wer erwischt ist, gesteht und darf anheuern: Das Talent hilft an den nächsten Abenden.
- **Windstärke**: Wer ankommt, darf dieselbe Route mit einer mehr fahren, bis zwölf. Alle Regeln darunter gelten weiter.
- **Tisch des Tages** (`?tag=heute`) und **einzelne Tische** in vier Größen.
- **Passagierkartei**: 48 Leute mit Geständnis und Postkarte. **Logbuch**: zwölf Seiten, eine je geschaffter Überfahrt.

## Die Regeln im Kern

`tisch.dart` lost aus, wer keine Karte hat, wer welchen Beruf hat und was alle sagen. Danach geht es alle Möglichkeiten
durch (wer blind mitfährt und wer trotz Karte Falsches sagt) und nimmt den Tisch nur, wenn genau eine übrig bleibt. Raten
muss man also nie, außer im Dunkeln, wenn das Licht nicht für alle Gespräche reicht.
`test/passagiere/reise_test.dart` fährt alle Routen bei vielen Windstärken und prüft das nach.

| Trick | Was er tut |
|---|---|
| Schwindler | sagt etwas Falsches |
| Nachahmer | spielt einen Beruf, den es am Tisch schon gibt, und sagt etwas Falsches |
| Flüsterer | verwirrt die Person rechts daneben, die dann auch Falsches sagt |
| Treuherz, Zwillinge, Baron, Diva | siehe `Trick` in `tisch.dart` und die Regeltexte in `bord.txt` |

## Was wo steht

| Datei | Inhalt |
|---|---|
| `aussage.dart`, `beruf.dart` | Sätze, die sich nachrechnen lassen, und welcher Beruf welche sagt |
| `tisch.dart` | Auslosung mit Rechenprobe |
| `abend.dart` | ein Abend: zuhören, markieren, fragen, Helfer, Rat der Kapitänin |
| `reise.dart` | die Überfahrt: Seekarte, Wetter, Mannschaft, Seesack, Trinkgeld; geht als JSON in den Spielstand |
| `stand.dart` | was bleibt: Kartei, Windstärken, Logbuch, Berufe, Tagestische |
| `tafel.dart`, `abendseite.dart` | der Tisch von oben und alles rundherum |
| `fahrkarte.dart` | Fahrkarte, Geständnis, Auflösung |
| `schiff.dart`, `orte.dart`, `seekarte.dart` | die gemalten Bilder und die Karte |
| `station.dart`, `hafen.dart`, `passagiere_seite.dart` | Stellen, Routenwahl, Kartei, Logbuch und der Weg zwischen allem |
| `tool/passagiere/` | alle Texte und `bauen.py` |

## Schreiben

Texte in `tool/passagiere/leute.txt`, `berufe.txt`, `bord.txt` und `begegnungen.txt`, danach
`python3 tool/passagiere/bauen.py`. Es prüft Satzlänge, Ziffern und Gedankenstriche und schreibt
`content/passagiere/vorrat.json`. Neue Leute immer hinten anfügen, der Spielstand merkt sich Nummern.

- Wer ohne Karte fährt, hat einen harmlosen, komischen oder rührenden Grund. Niemand ist ein Verbrecher.
- Kapitänin Mewes siezt, ist trocken und warm.
- Ein neuer Beruf braucht einen Eintrag in `Beruf` (hinten anfügen), seine Sätze in `saetze(...)`, Regel und Wortlaut in
  `berufe.txt` und ein Zeichen in `zeichen.dart`.

## Ansehen

`flutter test --no-pub tool/bild/passagiere_test.dart` legt alle Seiten nach `build/bild/` (`GERAET=pc`, `KLEIN=1`,
`SPRACHE=en`, `NUR=gross,stationen`). Plakat und Hafen: `tool/bild/passagiere_plakat_test.dart`.
