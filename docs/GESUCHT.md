# Gesucht!

Handy an die Stirn, und alle anderen verraten, was darauf steht (`/gesucht`, Plakat auf der Startseite, Gästetisch im Büro, Abendkasse). Für zwei Leute und nach oben offen, an einem Gerät. Nicken heißt richtig, Kopf in den Nacken heißt weiter.

- **Eine bis vier Banden**, reihum. Spielt nur eine, spielen alle zusammen gegen die eigene Bestleistung.
- Vor jeder Runde sucht sich die Bande eine von drei **Schubladen** aus. In manchen wird beschrieben, in anderen nur vorgemacht, gequakt oder das Gesicht verzogen.
- Wo geredet wird, gibt es einen **Sonderauftrag** (flüstern, reimen, reihum ein Wort). Wer ihn annimmt, bekommt für jeden Treffer zwei Punkte.
- Nach der Runde lässt sich jeder Begriff noch umstellen. Am Ende hängt ein **Steckbrief** der Gewinner, der sich verschicken lässt.
- Am Rechner setzt sich jemand mit dem Rücken zum Bildschirm, die anderen drücken Pfeil nach rechts oder links (oder D und A). Wer keinen Sensor hat oder ihn nicht erlaubt, tippt.

## Aufbau

| Datei | Aufgabe |
| --- | --- |
| `lib/geraet/schwerkraft.dart` | der Lagesensor für Android, iPhone und Browser, für alles, was sich mit dem Gerät neigt |
| `lib/gesucht/stirn.dart` | erkennt das Nicken und wie herum die Schrift stehen muss |
| `lib/gesucht/spiel.dart` | alle Regeln (`Gesuchtspiel`), ohne Oberfläche |
| `lib/gesucht/stand.dart` | Spielstand: Bestleistungen je Schublade und Dauer, gesehene Begriffe, letzte Einstellungen |
| `lib/gesucht/runde.dart` | die Runde: anlegen, drei, zwei, eins, Begriffe, Uhr, Pause |
| `lib/gesucht/gesucht_seite.dart` | Startseite, Wahl der Schublade, Abrechnung, Ende |
| `lib/gesucht/steckbrief.dart` | der Steckbrief, auch zum Verschicken |
| `lib/gesucht/teile.dart` | Banden, Schubladen, Fotos, das riesige Wort |
| `tool/gesucht/` | die Texte und `bauen.py` |

Die App bleibt auf dem Handy hochkant. Quer vor der Stirn dreht darum nicht das System, sondern `RotatedBox` das Bild. Erst wenn das Handy fast eine Sekunde lang aufrecht steht, zählt die Runde herunter. Nach jedem Wink muss es wieder aufrecht stehen, sonst zählt der nächste nicht.

Im Browser kommt die Lage aus `deviceorientation`. Safari auf dem iPhone fragt einmal um Erlaubnis, und nur direkt nach einem Tipp: Das macht der Knopf „Ich bin bereit“. Meldet sich 1,2 Sekunden lang kein Sensor, wird getippt.

## Begriffe schreiben

`tool/gesucht/begriffe_*.txt`, danach `python3 tool/gesucht/bauen.py` (prüft und schreibt `content/gesucht/vorrat.json`).

```
=== kueche e | In der Hotelküche | In the Hotel Kitchen     (Kennung, Art, Name)
? Alles, was auf den Tisch kommt … | Everything that …      (Beschreibung)
Schneebesen | whisk                                         (genau 60 Begriffe)
```

- Arten: `e` beschreiben, `v` vormachen, `g` Geräusche, `m` nur das Gesicht.
- Höchstens 46 Zeichen, keine Ziffern, keine Gedankenstriche, nichts mit Alkohol, Rauchen oder Blut, nichts, was jemanden bloßstellt.
- Was in einer Sprache nicht geht, bekommt dort einen anderen Begriff, keine wörtliche Übersetzung.
- Neue Begriffe nur anhängen oder ersetzen, nicht umsortieren: Der Spielstand merkt sich Nummern.
- Eine neue Schublade braucht Farbe und Zeichen in `fachbild` (`teile.dart`).
- `auftraege.txt` sind die Sonderaufträge, `steckbrief.txt` die Zeilen „Zuletzt gesehen“ und „Belohnung“.

## Ansehen und prüfen

```bash
flutter test --no-pub test/gesucht                              # Regeln, Nicken, drei ganze Spiele
flutter test --no-pub tool/bild/gesucht_test.dart               # alle Seiten: build/bild/gesucht_*.png
GERAET=pc flutter test --no-pub tool/bild/gesucht_test.dart     # am Rechner, dazu KLEIN=1, SPRACHE=en, BANDEN=4, SAAT=5
flutter test --no-pub tool/bild/gesucht_plakat_test.dart        # Plakat und Hintergrund
```
