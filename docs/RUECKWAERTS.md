# Einbruch rückwärts

Nachts etwas zurückbringen, das Oma Dietrich einmal genommen hat (`/rueckwaerts`, Plakat auf der Startseite, Gästetisch im Büro, Abendkasse, Treffpunkt). In jedem Zimmer wartet eine Aufgabe für zwei, und jede Seite sieht nur ihre Hälfte.

- **Zwölf Nächte** erzählen eine Geschichte bis zu Omas achtzigstem Geburtstag. Nach jeder Nacht steht am Morgen der Laternenbote, Oma erzählt, warum sie das Ding genommen hat, und ein altes Foto klebt im Album.
- **Zu zweit** am eigenen Gerät (`/rueckwaerts/runde` über den Treffpunkt). Zu dritt oder zu viert wechselt man sich ab: Wer gerade nicht im Zimmer ist, sitzt am Bett und summt den Lärm leiser.
- **Allein** sitzt Oma am Funkgerät und spielt immer die andere Hälfte, jede der zwanzig Rollen.
- **Omas Auftrag für heute** (`?tag=heute`): eine Kleinigkeit, vier Zimmer, für alle dieselben. **Einfach einsteigen** lost ein Haus aus, vier Stufen. **Omas Keller** übt jede Aufgabe einzeln.
- Lärm sammelt sich. Bei acht sitzt jemand aufrecht im Bett, und nur eine Antwort hilft, irgendeine. Das kostet einen Stern, ebenso Omas Hilfe. Verlieren kann man nicht.

## Aufbau

| Datei | Aufgabe |
| --- | --- |
| `lib/rueckwaerts/aufgabe.dart` | was eine Aufgabe ist: `Aufgabe` (der gemeinsame Stand), `Posten` (was eine Rolle sieht und tut), `Kopf` (Oma), `Funk` (alles nach draußen) |
| `lib/rueckwaerts/aufgaben/` | die zehn Aufgaben, je eine Datei mit Stand, beiden Posten und beiden Köpfen |
| `lib/rueckwaerts/werkstatt.dart` | baut zu einer `Art` Aufgabe, Posten und Kopf |
| `lib/rueckwaerts/gespann.dart` | beide Posten in einem Gerät, dazwischen eine träge Leitung |
| `lib/rueckwaerts/nacht.dart` | der Ablauf am Tisch, ohne Oberfläche: Türen, Lärm, Aufwachen, Sterne |
| `lib/rueckwaerts/schicht.dart` | eine Aufgabe, wie dieses Gerät sie erlebt, allein oder über das Netz |
| `lib/rueckwaerts/wiege.dart` | am Bett sitzen und summen |
| `lib/rueckwaerts/buehne.dart` | das Zimmer auf dem Bildschirm, Funkblase, Zurufe, Tasten, Pause |
| `lib/rueckwaerts/nachtspiel.dart` | eine ganze Nacht, für die Seite allein und für die Runde |
| `lib/rueckwaerts/rueckwaerts_seite.dart`, `runde_seite.dart`, `teile.dart` | Start, Nächte, Album, Keller; die Runde |
| `lib/rueckwaerts/hausbild.dart`, `wachbild.dart`, `altesfoto.dart`, `dinge.dart`, `leute.dart`, `farben.dart` | Küche und Haus, das Bett, die zwölf Fotos, die zwölf Dinge, die Leute, der Malkasten |
| `lib/rueckwaerts/stand.dart` | Spielstand |
| `tool/rueckwaerts/` | die Texte und `bauen.py` |

Das Feld einer Aufgabe ist 400 mal 400 Einheiten groß und immer ganz zu sehen, `ganz` reicht bis zum Rand des Bildschirms.

## Wer was entscheidet

Alles, was zählt, ist ein Zug (`tu`) und läuft durch `Aufgabe.darf` und `Aufgabe.tu`, auf jedem Gerät gleich. Was nur schön aussieht oder gleich wieder vorbei ist (wohin die Lampe zeigt, wie hoch jemand die Truhe hält), geht als Wink (`winke`) und darf verloren gehen. Die Uhr einer Aufgabe gleicht sich alle zwei Sekunden an.

Ändern sich Regeln oder ausgeloste Aufgaben, `Nachtvorrat.fassung` erhöhen: Sonst sehen zwei verschieden alte Apps Verschiedenes.

## Eine Aufgabe dazu

1. Datei in `lib/rueckwaerts/aufgaben/` mit `Aufgabe`, `Posten` für beide Rollen und `Kopf` für beide Rollen. Zufall nur aus `wuerfel()`.
2. Eintrag in `Art` (**hinten anhängen**, die Nummer steckt in den Plänen) und in `werkstatt.dart`, Zeichen in `zeichenFuer`.
3. Worte in `tool/rueckwaerts/worte.txt` und `oma.txt`, danach `python3 tool/rueckwaerts/bauen.py`.
4. `test/rueckwaerts/oma_test.dart` lässt zwei Omas sie auf jeder Stufe lösen.

Jede Aufgabe geht mit einem Finger **und** nur mit Pfeilen und einem Knopf, und sie muss ohne Ton und ohne Reden lösbar sein: Alles Nötige steht als Zuruf unter der Bühne. Farben allein entscheiden nie etwas.

## Die Geschichte

`naechte.txt` (zwölf Nächte), `gespraeche.txt` (Anrufe), `wach.txt` (Aufgewachte), `auftraege.txt` (kleine Aufträge), `tag.txt` (Orte für ausgeloste Häuser), `oma.txt` (Funksprüche). Keine Ziffern, keine Gedankenstriche, höchstens 25 Wörter je Satz, das Jahr wird nie genannt. Was es mit dem Mann auf den Fotos auf sich hat, gehört nicht in Bilder und Texte nach außen.

## Ansehen und prüfen

```
flutter test --no-pub test/rueckwaerts                        # Oma gegen Oma, alle Nächte, Runden zu zweit und zu dritt
flutter test --no-pub tool/bild/rueckwaerts_aufgaben_test.dart  # alle Aufgaben, beide Seiten
flutter test --no-pub tool/bild/rueckwaerts_seite_test.dart   # alle Seiten: SZENE=seiten,nacht,zimmer,wach,runde NACHT=3 GERAET=pc QUER=1 SPRACHE=en
flutter test --no-pub tool/bild/rueckwaerts_bilder_test.dart  # Fotos und Dinge
flutter test --no-pub tool/bild/rueckwaerts_plakat_test.dart  # Plakat und Hintergrund
```
