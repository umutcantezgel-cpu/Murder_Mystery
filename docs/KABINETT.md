# Das Rätselkabinett

Ein Schrank voller Schubladen (`/kabinett`, Plakat auf der Startseite, Rätselschrank im Büro). In jeder Schublade liegt eine Art Aufgabe.

## Woraus es besteht

- **Karten aus der Geschichte**: Jedes Rätsel eines gelösten Kapitels lässt sich noch einmal spielen. Die Liste schreibt `tool/ermittlung/bauen.py` nach `content/ermittlung/raetsel.json`; Karten aus ungelösten Kapiteln werden nur gezählt, nicht genannt.
- **Frische Aufgaben** (`lib/kabinett/werkstatt.dart`, Denkaufgaben in `logik.dart`, alles unter freiem Himmel in `draussen.dart`): Aus Art, Stufe und Saat entsteht überall dieselbe Aufgabe. Denkaufgaben haben immer genau eine Lösung. Eine gelöste Stufe öffnet die nächste.
- **Runde des Tages** (`runde.dart`): fünf Aufgaben, aus jeder Gruppe eine, für alle dieselben, montags leicht und sonntags schwer.
- **Stempel**: ohne Hilfe, gelöst, mit Hilfe. Im Kapitel selbst zählen sie auch. Aus gestempelten Karten und frischen Aufgaben wird der Rang einer Schublade, zu sehen am Knauf. Sterne gehen in dieselbe Kasse wie alle anderen (`stand.dart`).
- **Spielstand**: eine Zeile `kabinett` im `MetaStore`.
- **Adressen**: `/kabinett?aufgabe=lampen-3-2n9c` eine geschickte Aufgabe, `?tag=heute` oder `?tag=2026-12-24` eine Runde, `?fach=lampen` eine Schublade, `?turnier=1` das Turnier.
- **Turnier** (`turnier.dart`, `turnier_seite.dart`): zwei bis sechs Leute an einem Gerät. Wer hinten liegt, zieht eine von drei Schubladen, alle lösen daraus eine eigene Aufgabe gleicher Stufe. Punkte: der Stempel (3, 2, 1), dazu 2 für die schnellste Lösung und ab drei Leuten 1 für die zweitschnellste. Ohne `auswahl`, `tischordnung` und `stille`, dort sieht oder hört man beim Zusehen zu viel. Stempel im eigenen Stand gibt es im Turnier nicht.
- **Um die Wette** (`gemeinsam/`, Route `/kabinett/runde`, treffen über `/gemeinsam?ziel=kabinett`): zwei bis acht Leute, jeder am eigenen Gerät, alle lösen zugleich dieselbe Aufgabe. Wer hinten liegt, sucht die Schublade aus, die anderen tippen an, was sie sich wünschen. Sobald jemand fertig ist, bleiben den anderen 60, 90 oder 120 Sekunden, je nach Stufe. Punkte wie im Turnier; jedes Gerät stoppt seine Zeit selbst. Wer fertig ist, darf den anderen zwei Streiche schicken (`streich.dart`): Sie liegen nur über dem Bild und fangen nie Eingaben ab. Hier fehlen zusätzlich alle Aufgaben zum Hinhören und Klopfen (`Wetttisch.ungeeignet`), weil alle zugleich spielen. Gelöste Stufen zählen im eigenen Stand.

## Inhalt schreiben

Alle Texte stehen in `tool/kabinett/vorrat.py`, Deutsch und Englisch nebeneinander:

| Abschnitt | Inhalt |
| --- | --- |
| `LEUTE` | die acht Stammgäste; niemand aus einer Akte, sonst verriete eine Aufgabe, wer unschuldig ist |
| `FAECHER` | eine Zeile je Schublade: Name, ein Satz, Fundstück obenauf |
| `AUFGABEN` | je Art Titel, Auftrag, Schlusssätze und die Bausteine der Aufgabe |

```bash
python3 tool/kabinett/bauen.py              # prüft die Texte und schreibt content/kabinett/vorrat.json
flutter test --no-pub test/kabinett         # baut jede Art auf jeder Stufe und rechnet nach
```

**Kommt eine neue Art von Aufgabe in ein Kapitel**, braucht sie eine Zeile in `FAECHER`, sonst schlägt `test/kabinett` an.

**Soll sie auch immer wieder frisch entstehen**: Texte in `AUFGABEN`, eine Methode in `werkstatt.dart`, ein Platz in `Tagesrunde.gruppen`. Eine neue Art in den Gruppen verschiebt die Runden der kommenden Tage; schon gelöste behalten ihre Stempel.

## Ansehen

```bash
NUR=lampen,reihe STUFE=5 SAAT=7 GERAET=pc flutter test --no-pub tool/bild/kabinett_bogen_test.dart   # frische Aufgaben
NUR=schrank,lade,stempel,tag,runde,turnier5 flutter test --no-pub tool/bild/kabinett_seite_test.dart          # die Seite selbst
LEUTE=8 KLEIN=1 SPRACHE=en flutter test --no-pub tool/bild/wettrunde_test.dart   # um die Wette, ein ganzes Spiel über mehrere Geräte
```

Plakat und Hintergrund: `tool/bild/kabinett_plakat_test.dart`.
