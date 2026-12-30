# Die Elstern (`/elstern`)

Zugdetektiv im Dienst von Adele Weichsel. Eine sehr höfliche Bande stiehlt quer durch Europa seltsame Dinge und fährt mit
dem Zug davon. Man fragt sich durch die Städte, liest im Reiseführer nach, nimmt den nächsten Zug und erkennt am Gleis die
richtige Person, bevor die Frist abläuft.

- **Die Fälle**: zehn Kapitel zu je drei Jagden. Zwei gefasste Elstern öffnen das nächste Kapitel, dazu gibt es jedes Mal
  eine Seite im **Kursbuch**. Nach dem zehnten kommt der Schluss (`halt.dart`).
- **Jagd des Tages** (`?tag=heute` oder `?tag=2026-12-30`): für alle dieselbe, je Wochentag eine andere Stufe.
- **Freie Jagd** auf acht Stufen (`Stufe.alle`), zum Weitergeben als `?los=<saat>-<stufe>`.
- **Fundbüro** (42 Stücke, eines je Stadt), **Kartei** (23 Leute, wer gefasst ist, gesteht) und die **Karte von Europa**.

## Die Regeln im Kern

Zeit vergeht nur, wenn man etwas tut: hineingehen 60 Minuten mit der ersten Frage, jede weitere Frage 30, Gepäckträger 30,
anklopfen 10, falsch zugreifen 60. Züge fahren nach einem festen Kursbuch, das `Netz.plan` aus der Entfernung rechnet.

`Fall.lose` lost Weg, Person, Mitreisende und Schwindler aus und behält nur, was sich gewinnen lässt.
`test/elstern/jagd_test.dart` spielt jede Stufe mit vierzig Losen durch: Jede Jagd geht gut aus, wenn man aufpasst, und im
Zug passt immer genau eine Person.

| Was | Wie |
|---|---|
| Wohin? | ein Satz über die nächste Stadt, der Reiseführer hat dazu die passende Zeile |
| Wer? | eines von sechs Merkmalen zu je vier Werten, der Steckbrief streicht, wer nicht passt |
| Verkleidet | auf höheren Stufen stimmt im Zug ein sichtbares Merkmal nicht mehr, Marotte und Proviant bleiben |
| Schwindler | trägt eine Feder am Kragen. Wer sie antippt, streicht die Aussage und bekommt eine wahre |
| Fundstück | eine Aufgabe aus dem Rätselkabinett, bringt eine Sache für die Manteltasche und zwei Hinweise |
| Verpasst | am letzten Wagen hängt ein Schild mit dem Ziel, die Jagd geht weiter |

## Was wo steht

| Datei | Inhalt |
|---|---|
| `netz.dart` | Uhrzeit, Öffnungszeiten, Strecken, Kursbuch, Himmelsrichtung |
| `bande.dart` | die sechs Merkmale und der Steckbrief |
| `jagd.dart` | Stufen, Auslosung, alles, was in einer Jagd passiert |
| `vorrat.dart` | liest `content/elstern/vorrat.json` und `karte.json` |
| `stand.dart` | Aufträge und was der Spielstand sich merkt |
| `elstern_seite.dart` | Dienstzimmer und der Weg von Seite zu Seite |
| `stadtseite.dart`, `fuehrer.dart`, `tafel.dart`, `abteil.dart`, `steckbrief.dart`, `zugriff.dart`, `halt.dart` | je eine Seite |
| `stadtbild.dart` | malt die 42 Städte bei jedem Tageslicht, Wahrzeichen in `_Bau` |
| `karte.dart`, `beute.dart`, `zeichenbild.dart`, `halle.dart`, `teile.dart` | Karte, Fundstücke, Merkmale, Bahnsteig, Uhr und Klappen |

## Weiterschreiben

Texte stehen in `tool/elstern/*.txt`, die Schreibweise oben in jeder Datei. Danach `python3 tool/elstern/bauen.py`, das auch
nachrechnet: keine Ziffern, keine Gedankenstriche, höchstens 25 Wörter je Satz, je zwei Leute unterscheiden sich in
mindestens vier Merkmalen.

- **Neue Stadt**: Eintrag in `staedte_2.txt` (hinten anfügen), Strecken in `strecken.txt`. Was am Himmel steht, kommt aus den
  Wörtern, die `stadtbild.dart` kennt. Was im Reiseführer steht, muss stimmen.
- **Neue Leute und Begegnungen** immer hinten anfügen, der Spielstand merkt sich Nummern.
- Die Küsten macht `tool/elstern/karte.py` aus Natural Earth (gemeinfrei).

Ansehen: `flutter test --no-pub tool/bild/elstern_test.dart` (Schalter oben in der Datei), alle Städte auf einem Bogen mit
`SZENE=staedte STUNDE=22`.
