# Dein Büro

Die Detektei zum Herumlaufen, Einrichten und Besuchtwerden (`/buero`, Kachel auf der Startseite). Offen ab `geschichte_01`.

## Woraus es besteht

- **Karte**: die Räume aus `content/ermittlung/orte/detektei/`, aber mit den Möbeln, die gerade stehen (`lib/buero/karte.dart`, `ScenarioDef.eingerichtet`). Nach dem Einrichten baut die Seite eine neue Karte.
- **Möbel**: Was im Haus steht, führt zu einer Spielart (Anruf zum Fall des Tages, Briefkästen zur Post, Zeitungsstapel zum Laternenboten, Regale zu den Akten …, `taten.dart`). Dazu ein Laden mit rund hundertzwanzig Stücken für Sterne aus allen Spielarten. Wegräumen bringt die Sterne zurück.
- **Regeln** (`stand.dart`): Kein Möbel steht vor einer Tür, und zu jeder Tür und jedem brauchbaren Möbel bleibt ein Weg.
- **Leute**: Marlies ist immer da, dazu jeden halben Tag andere drei aus dem Haus. Nach Fällen klopft Besuch, der einmal kommt und danach im Gästebuch steht. Höchstens zwei Wünsche sind zugleich offen, jeder erfüllte bringt zwei Sterne.
- **Spielstand**: eine Zeile `buero` im `MetaStore`.

## Inhalt schreiben

Alles steht in Textdateien unter `tool/buero/`, der Aufbau jeweils oben in der Datei:

| Datei | Inhalt |
| --- | --- |
| `moebel.txt` | der Laden, eine Zeile je Möbel |
| `haus.txt` | was schon im Haus steht und wohin es führt |
| `besuche.txt` | wer im Haus wohnt, Besuche, Wünsche |
| `himmel.txt` | die Sternbilder im Fernrohr |

```bash
flutter test --no-pub tool/buero/gesichter_test.dart   # nur nach neuen @wer-Zeilen: holt die Gesichter
python3 tool/buero/bauen.py                            # prüft alles und schreibt content/buero/*.json
flutter test --no-pub test/buero                       # jeder Besuch erreichbar, jeder Wunsch erfüllbar
```

Neue Möbel brauchen eine Zeichnung: vorhandene Arten aus `propCatalog` oder eine Gestalt `buero_…` in `lib/game/scene/ding_buero.dart` (Höhe in `gestalt.dart`).

## Ansehen

```bash
GERAET=hoch,quer,pc NUR=karte,besuch,buch KAPITEL=99 BESUCH=kraut flutter test --no-pub tool/bild/buero_bogen_test.dart
```

`STAND='{…}'` nimmt einen Spielstand, `STUNDE=22` die Uhrzeit, `SPRACHE=en` Englisch. Plakat und Hintergrund: `tool/bild/buero_plakat_test.dart`.
