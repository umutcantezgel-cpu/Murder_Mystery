# Gesucht!

Handy an die Stirn, und alle anderen verraten, was darauf steht (`/gesucht`, Plakat auf der Startseite, Gästetisch im Büro, Abendkasse). Für zwei Leute und nach oben offen, an einem Gerät. Nicken heißt richtig, Kopf in den Nacken heißt weiter.

- **Eine bis vier Banden**, reihum. Spielt nur eine, spielen alle zusammen gegen die eigene Bestleistung.
- Vor jeder Runde sucht sich die Bande eine von drei **Schubladen** aus. In manchen wird beschrieben, in anderen nur vorgemacht, gequakt oder das Gesicht verzogen.
- Wo geredet wird, gibt es einen **Sonderauftrag** (flüstern, reimen, reihum ein Wort). Wer ihn annimmt, bekommt für jeden Treffer zwei Punkte.
- Nach der Runde lässt sich jeder Begriff noch umstellen. Am Ende hängt ein **Steckbrief** der Gewinner, der sich verschicken lässt.
- **Der Hut** (`/gesucht?hut=1`): Alle schreiben eigene Zettel, und dieselben Zettel kommen in jeder Runde wieder dran: erzählen, ein Wort, vormachen, als Zugabe nur Geräusche.
- **Jeder am eigenen Gerät** (`/gesucht/runde`, Treffpunkt `an-die-wand`): Eine Person rät, alle anderen sehen das Wort und haben jede eine andere heimliche Vorschrift. Siehe unten. Dieselben Seiten laufen als große Nummer im bunten Abend, dort auch mit einem Gerät an der Stirn.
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
| `lib/gesucht/hut.dart` | die Regeln vom Hut (`Hutspiel`), ohne Oberfläche: Zettel, Runden, Restzeit, Zettel des Abends |
| `lib/gesucht/hut_seite.dart` | Zettel schreiben, weitergeben, Runden, Ende, die Schublade mit den eigenen Zetteln |
| `lib/gesucht/hut_bild.dart` | der gemalte Zylinder, in den die Zettel fliegen |
| `lib/gesucht/gemeinsam/tisch.dart` | die Regeln mit einem Gerät für jeden (`Fahndungstisch`), ohne Oberfläche |
| `lib/gesucht/gemeinsam/buehne.dart` | solange die Uhr läuft: Wort, Vorschrift, Treffer |
| `lib/gesucht/gemeinsam/seite.dart` | Aufstellung, Wahl der Schublade, Stern, Ende |
| `tool/gesucht/` | die Texte und `bauen.py` |

Die App bleibt auf dem Handy hochkant. Quer vor der Stirn dreht darum nicht das System, sondern `RotatedBox` das Bild. Erst wenn das Handy fast eine Sekunde lang aufrecht steht, zählt die Runde herunter. Nach jedem Wink muss es wieder aufrecht stehen, sonst zählt der nächste nicht.

Im Browser kommt die Lage aus `deviceorientation`. Safari auf dem iPhone fragt einmal um Erlaubnis, und nur direkt nach einem Tipp: Das macht der Knopf „Ich bin bereit“. Meldet sich 1,2 Sekunden lang kein Sensor, wird getippt.

## Der Hut

- Mindestens acht Zettel, ab zwanzig wird es schön, höchstens achtzig. Jede Person schreibt drei, dann geht das Gerät weiter. Fremde Zettel (`hut-ziehen`, `hut-auffuellen`) kommen aus den Schubladen, in denen beschrieben wird.
- Wer in der Runde „ein Wort“ steht, sieht dieselben Zettel wie vorher. Überspringt eine Bande einen Zettel, wandert er zurück in den Hut.
- Wird der Hut mitten in der Zeit leer und sind noch mindestens acht Sekunden übrig, nimmt die Bande sie mit in die nächste Runde.
- Ein angefangener Hut überlebt, wenn die App geschlossen wird: fertige Runden, nicht die laufende.
- Eigene Zettel bleiben nur auf dem Gerät (`Gesuchtstand.eigene`, die letzten 300) und sind in „Gesucht!“ ab zwölf Stück auch eine eigene Schublade.
- `anstoesse.txt` sind die Zeilen über dem Schreibfeld.

## Jeder am eigenen Gerät

- Zwei bis zwölf Leute, jede Person rät in jedem Durchgang einmal. Wer später kommt, rät im laufenden Durchgang noch.
- Zur Wahl stehen drei Schubladen, höchstens eine davon ohne Reden: Dort gelten keine Vorschriften, und am Telefon geht sie nicht.
- „Richtig“ tippen nur die anderen, zuerst zählt der erste Tipp. Wer rät, kann weitergehen, sieht das Wort aber nie.
- Jedes Gerät hat seine eigene Uhr. Das Ende meldet, wer rät; bleibt das aus, springen die anderen nach 2,6 Sekunden ein.
- Ein Punkt je Wort, zwei für den Stern. Zu zweit gibt es keinen Stern.
- Die Vorschriften stehen in `tool/gesucht/vorschriften.txt` (mindestens 16, je höchstens ein kurzer Satz). Neue hinten anhängen.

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
GERAET=handy,klein,pc,quer flutter test --no-pub tool/bild/fahndung_test.dart   # jeder am eigenen Gerät, dazu LEUTE=6, SPRACHE=en
flutter test --no-pub tool/bild/hut_test.dart                   # der Hut: build/bild/hut_*.png
flutter test --no-pub tool/bild/gesucht_plakat_test.dart        # Plakat und Hintergrund
```
