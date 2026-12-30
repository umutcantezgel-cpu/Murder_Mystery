# Große Bühne

Ein Fernseher, PC oder Tablet zeigt das Partyspiel, alle spielen am eigenen Handy. Die Bühne spielt nicht mit: Sie hat keinen Platz, keine Stimme und keine Punkte. Sie zeigt nur, was jeder sehen darf, und aus ihr kommen Kapelle und Ansagen.

## Wie man hinkommt

| Weg | Was passiert |
| --- | --- |
| `/buehne`, „Bühne aufbauen“ | Das Gerät eröffnet eine Runde und zeigt QR-Code, Code und die Plakate aller Spiele, die auf die Bühne passen. Wer dazukommt, muss nicht hereingelassen werden: Wer den Code sieht, steht im selben Zimmer. |
| `/buehne` mit Code (`?raum=ABCDEF`) | Das Gerät hängt sich als Bühne an eine Runde, die am Handy schon offen ist. Dort lässt sie jemand herein. |
| Android-Fernseher | Die App beginnt dort auf der Bühne, siehe [FERNSEHER.md](FERNSEHER.md). |
| Startseite, Abendkasse, Treffpunkt | führen nach `/buehne`. Am Handy steht dort zuerst die Adresse für den Fernseher (`buehnenAdresse`). |

Am Handy tippt jeder auf ein Plakat, die Gesichter erscheinen oben. „Vorhang auf!“ (`Ermittlungsrunde.schlageAuf`) beginnt das Spiel. Sind danach alle Handys wieder am Treffpunkt, geht auch die Bühne ins Foyer (`TischState._schauObAlleWeg`).

## Regeln

- `runde.buehne`: Dieses Gerät ist die Bühne. `runde.hatBuehne`: Irgendwo steht eine, also halten sich die Handys mit Klang und großen Bildern zurück. `runde.wirtIstBuehne`: Sie hat eingeladen, darum stellt die erste Person ein und beginnt.
- Klang nur dort, wo `runde.fuehrtKlang` gilt, nie nach `runde.gastgeber` fragen.
- `runde.anwesend` und `runde.mitspieler` enthalten die Bühne nie, `runde.plaetze(id)` rechnet ihren Stuhl dazu.
- Die Bühne macht keine Züge und schreibt nichts in den Spielstand.
- Niemand muss am Fernseher etwas drücken. Was sonst ein Knopf wäre, geht von selbst weiter (`Nachlauf`) oder wird am Handy getippt.
- Nichts Geheimes: Karten, Wörter, Sätze, Schränke, Rollen und Verstecke bleiben auf den Handys. `test/grosse_buehne/geheim_test.dart` spielt einen Abend und sucht danach, `geheim_partie_test.dart` je eine Partie „Vogelfrei“ und „Maulwurf im Haus“.
- Wer etwas überlegt, darf es zeigen: Winke (`wink`) malen es live auf die Bühne, etwa die gestrichelte Linie bei „Vogelfrei“ oder die Leute, an die beim „Maulwurf“ gerade gedacht wird. Die Bühne prüft, wer winkt. Von der Elster nimmt sie nichts an.

## Aufbau

| Datei | Was darin steht |
| --- | --- |
| `lib/grosse_buehne/leinwand.dart` | Saal mit Vorhang; darin immer eine Fläche von 900 Einheiten Höhe (`Leinwand`), Schriften (`Saalschrift`), Seite mit Titel (`Saalseite`), Vergrößerung (`Lupe`, `Passlupe`) |
| `reihe.dart` | die erste Reihe: wer da ist, dran ist, fertig ist |
| `tafel.dart`, `finale.dart`, `konfetti.dart` | Punktetafel, Siegertreppe |
| `aufstellung.dart` | QR-Karte, Code in der Ecke, Warteseite vor einem Spiel |
| `saalseiten.dart` | `AmTisch.saal…`: fertige Seiten für jedes Spiel am Tisch, und `handblick` für die schlanke Seite am Handy |
| `foyer.dart`, `seite.dart` | Plakatwand, Eingang |
| `lib/<spiel>/gross.dart` oder `lib/<spiel>/gemeinsam/gross.dart` | die Bühnenansicht eines Spiels |

## Noch ein Spiel auf die Bühne bringen

1. Im `State` des Tisches am Anfang von `build`: `if (runde.buehne) return MeinSaal(this);`
2. `MeinSaal` in `gross.dart` schreiben: für jede Phase eine Seite aus `a.saal(…)`. Immer Schlüssel vergeben, damit ein neuer Schritt neu auftaucht.
3. Am Handy mit `schautHoch` weglassen, was oben groß steht, und Wartezeiten mit `Nachlauf` überbrücken.
4. `Partyspiel.aufBuehne` ergänzen. Damit stehen Plakat, Wunsch und Knopf überall.
5. Ein Geheimnis dazu in `geheim_test.dart` eintragen.

## Zwei Spiele mit Geheimnis

- **Vogelfrei** (`lib/vogelfrei/gross.dart`): links die Europakarte (`Brett.still`, ohne Lupen), rechts Zeitung und Auskünfte, nachts das `Fahrtenbuch` mit allem, was die Polizei schon weiß. Eine neue Zeitung dreht sich groß ins Bild. Die Karte bleibt auch auf den Handys, weil man dort seine Stadt antippt.
- **Maulwurf im Haus** (`lib/maulwurf/gross.dart`): Haus und Auftrag, das `Nachtbuch` mit allen fünf Nächten, Daumen einer nach dem anderen (`Daumenschau`), Umschläge, am Ende im Wechsel Gesichter, alle Nächte und Urkunden. Die Handys gehen nach `Urteil` und `Ergebnis` von selbst weiter.

## Wo die Hände am Handy zu tun haben

Beim **Großen Empfang** (`lib/butler/gemeinsam/gross.dart`) spielt die Bühne dieselbe Aufgabe zum Zuschauen ab: `Spielwerk(zuschauer: true)` lässt die Uhr laufen, aber nichts gelingt und nichts geht daneben. Sind alle fertig, bleibt das Bild stehen, und rechts gehen die Hauben hoch, zuletzt die mit den meisten Punkten.

## Ansehen

```bash
flutter test --no-pub tool/bild/foyer_test.dart                                    # Eingang, Foyer: build/bild/foyer_*.png
SPIEL=maulwurf LEUTE=9 flutter test --no-pub tool/bild/saal_partie_test.dart           # eine ganze Partie, auch SPIEL=vogelfrei: build/bild/partie_*.png
NUMMERN=verhoer,wette flutter test --no-pub tool/bild/grossebuehne_test.dart        # ein Abend genau mit diesen Nummern: build/bild/saal_*.png
GROESSE=1024x768 LEUTE=8 SPRACHE=en flutter test --no-pub tool/bild/grossebuehne_test.dart
HANDY=1 flutter test --no-pub tool/bild/grossebuehne_test.dart                      # was dabei auf einem Handy steht
flutter test --no-pub tool/bild/grosse_buehne_plakat_test.dart                      # Plakat und Wohnzimmer
bash tool/store/fernseher.sh && node tool/store/webseite.mjs --fernseher             # Bilder für die Webseite zum Spiel
```
