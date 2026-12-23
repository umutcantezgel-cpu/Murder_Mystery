# Freie Altstadt

Allein spielbar, Seite `/altstadt`, Eingang über den Aufträgen auf `/beschattungen`. Dieselbe Stadt wie in den [Beschattungen](BESCHATTUNGEN.md), aber ohne Auftrag: herumlaufen, Leute kennenlernen, ihnen Gefallen tun, Verlorenes zurückbringen, Bilder fürs Stadtalbum machen. Es gibt keine Zeitnot und nichts, woran man scheitert.

## Regeln

- Ein Tag hat drei Zeiten: Tag, Dämmerung, Abend. Die Zeit vergeht nur, wenn man sich auf eine Bank setzt oder in die Detektei geht. Der Kalender (`kalender.py`) hat 14 Tage mit Wochentag und Wetter und beginnt dann von vorn.
- Jede Person hat für Wochentag, Zeit und Wetter einen eigenen Weg. Wer keinen hat, ist zu Hause.
- Eine Person erzählt je Zeit eine neue Geschichte, danach sagt sie Kleinigkeiten. An einem Tag nimmt man höchstens drei neue Gefallen an (`Stadtleben.bittenAmTag`). So reicht die Stadt über viele Abende.
- Was man in den Beschattungen entschieden hat, wirkt hier weiter: Manche Leute kennt man erst nach ihrem Auftrag, manche reden anders.
- Sobald 20 Gefallen getan sind und der letzte Auftrag gelöst ist, beginnt das Lichterfest (`fest.py`), der Schluss mit allen auf dem Markt.

## Dateien

| Datei | Inhalt |
| --- | --- |
| `lib/altstadt/leben.dart` | Spielregeln ohne Bild: wer wo ist, was jemand sagt, Schritte, Tasche, Album |
| `lib/altstadt/karte.dart` | die Straße: Wege, Tiere, Suchplätze, Wegzeichen |
| `lib/altstadt/seite.dart` | Oberfläche: Gespräch, Büro, Handgriffe |
| `lib/altstadt/notizbuch.dart` | Gefallen, Leute, Fotos, Tasche, Garderobe |
| `lib/altstadt/stand.dart` | der Spielstand, gespeichert unter `altstadt` im `MetaStore` |
| `lib/game/scene/kleintiere.dart` | Tiere und kleine Dinge, mit Code gezeichnet |

## Schreiben

Quelle ist Python in `tool/altstadt/`, jeder Text als „Deutsch // English“:

- `leute_1.py` bis `leute_3.py`: Leute mit Wegen und Gesprächen
- `gefallen_1.py`, `gefallen_2.py`, `fest.py`: Gefallen
- `welt.py`: Tiere, Motive, Fundsachen, Dinge zum Ansehen

```
python3 tool/altstadt/bauen.py
flutter test --no-pub test/altstadt
GERAET=hoch SZENEN="0/0/brunnen/strasse 2/1/20.5,20.5/rede:mila" flutter test --no-pub tool/bild/altstadt_bogen_test.dart
```

`bauen.py` prüft Orte, Leute, Sachen, Bedingungen und Texte. In den Tests spielt ein Bummler alles durch: Jeder Gefallen muss mit jeder Antwort aufgehen, jeder Platz muss zu Fuß erreichbar sein, jede Geschichte muss einmal erzählt werden.

Eine Gesprächszeile ist Text der Person. Mit `# ` davor ist es eine Beschreibung, mit `> ` spricht der Detektiv, mit `name: ` jemand anderes. Als Paar `(Zeile, Bedingung)` gilt sie nur manchmal.

Bedingungen (`wenn`), alle müssen gelten: `zeit:tag`, `zeit:daemmerung`, `zeit:abend`, `wetter:rain` (`fog`, `snow`, `clear`), `tag:mi`, `auftrag:<id>`, `gefallen:<id>`, `offen:<id>`, `gefallen>=20`, `kennt:<wer>`, `sache:<id>` oder ein Merker. `!` verneint, `|` heißt oder.

Schritte eines Gefallens:

| Schritt | Was zu tun ist |
| --- | --- |
| `sprich` | mit jemandem reden, auf Wunsch mit Antworten |
| `suche` | an mehreren Plätzen nachsehen, einer ist der richtige |
| `foto` | ein Bild mit bestimmten Leuten, Tieren oder Augenblicken |
| `begleite` | jemanden zu einem Ort bringen |
| `fange` | etwas verfolgen, das von Stelle zu Stelle flieht |
| `bringe` | etwas an einen Ort bringen |
| `griff` | ein Handgriff ([HANDGRIFFE.md](HANDGRIFFE.md)) |
| `warte` | auf eine Zeit, ein Wetter oder einen Wochentag warten |

`gibt` und `nimmt` legen eine Sache in die Tasche und holen sie heraus. `buehne` stellt für einen Schritt Leute auf die Straße (`hier` für Bekannte, `auftritt` für Fremde). Steht davor ein `warte`, gelten dessen Bedingungen auch für den Auftritt: Wer zu lange bleibt, findet am nächsten passenden Tag alles wieder vor.

Kinder haben im Aussehen `build='child'`: kurze Beine, rundes Gesicht, weder Bart noch Schminke.

Was leicht schiefgeht:

- Koordinaten dürfen nicht in einem Möbel liegen. `test/altstadt/karte_test.dart` nennt jede falsche Stelle.
- Tiere mit `benimmt='schwimmt'` brauchen Wasser, alle anderen Pflaster oder Wiese.
- Niemand ist nur böse, kein offenes Feuer in der Hand, kein Alkohol, nichts, was nach Blut aussieht oder wie eine Spur wirkt.
