# Nachteinsätze

Allein durch das dunkle Haus schleichen: Aufträge erledigen, Wachen ausweichen,
ungesehen wieder hinaus. Je Haus drei Nächte, die eine kleine Geschichte
erzählen. Adresse `/einsaetze`, Eingang auf der Startseite über das zweite Filmplakat.
Reihenfolge der Häuser und Zahl der Nächte je Haus: `content/einsaetze/index.json`.

| Datei | Aufgabe |
| --- | --- |
| `lib/einsatz/einsatz.dart` | liest `content/einsaetze/` |
| `lib/einsatz/karte.dart` | der Einsatz auf der Karte (eine `WeltSzene`) |
| `lib/game/nachtwache.dart` | Regeln: Sehen, Hören, Verdacht, Verfolgung, Entkommen |
| `lib/einsatz/einsatz_seite.dart` | Auftrag, Anzeigen, Einblendungen, Ergebnis |
| `lib/einsatz/uebersicht.dart` | Auswahl der Häuser |

## Regeln

- Geduckt hört einen niemand. Aufrecht ist man schneller, auf Holz und Kies aber laut.
- Im Dunkeln sehen Wachen nur halb so weit. Lampen lassen sich löschen; eine Wache
  macht sie wieder an, wenn sie vorbeikommt.
- Radio, Fernseher, Uhr, Klavier und geworfene Münzen locken Wachen fort.
- Wer erkannt wird, kann weglaufen und sich verstecken. Erst wer eingeholt wird, ist
  erwischt und steht wieder vor der Tür. Erledigtes bleibt erledigt, und hinein darf man,
  so oft man will: Mit jedem Mal sehen die Wachen kürzer und merken langsamer etwas.
- Drei Sterne: nie erkannt, unter der Zeit, alle drei Kleinigkeiten gefunden. Sterne
  sammeln sich über mehrere Versuche.
- Wurde man zuletzt erkannt, gilt in der nächsten Nacht der Merker `gewarnt`: Das Haus
  passt besser auf. Entscheidungen setzen eigene Merker, die spätere Nächte ändern.

Die Musik ist zweispurig: Je mehr Verdacht eine Wache schöpft, desto lauter die zweite
Spur (`KapitelMusik` in `einsatz_seite.dart`, Szene `schleichen`; welches Stück zu welchem
Haus gehört, steht in `lib/klang/geschichte.dart`).

Die Wachen reden: Sie brummen auf der Runde, horchen, rufen, geben auf, und wer schläft,
schnarcht. Man hört sie von der Seite, auf der sie gehen, und durch die Wand leiser; der Satz
steht auf einem Zettel über ihnen. Eine neue Wache braucht Sätze in
`assets/klang/wachrufe.json` (Haus, Kennung, dann je Anlass `runde`, `horcht`, `sucht`,
`nichts`, `halt`, `weg`, `hab`, für Schläfer `schlaf`, jeder Satz deutsch und englisch, keine
Ziffern). `wie` übernimmt Stimme und Sätze einer anderen Wache, wenn es dieselbe Person in
einer anderen Nacht ist. Stimme und Tonlage stehen in
`packages/mordakte_klang/werkstatt/besetzung.json` unter `wachen`; solange die Aufnahme
fehlt, steht der Satz nur da.

## Dateien

`index.json` nennt die Häuser in ihrer Reihenfolge, `<akte>.json` enthält das Haus und
seine Nächte, `en/<akte>.json` nur die Texte auf Englisch, im selben Aufbau.

Eine Nacht:

- `titel`, `untertitel`, `auftrag` (Absätze), `ende` (`gut` ungesehen, `gesehen` sonst)
- `start` (Kachel), `ausgang` (Tür oder Ort), `zeit` (Sekunden für den zweiten Stern),
  `muenzen`, `nachsicht` (größer: Wachen brauchen länger, bis sie einen erkennen)
- `wachen`: `start`, `weg` (Halte mit `ort`, `pause`, `umdrehen`), `kreis`, `schlaeft`,
  `blick`, `look` wie bei den Figuren der Akten
- `aufgaben`: `titel` (was zu tun ist), `name` (das Ding), `ort`, `nach` (erst danach),
  `art` (`ansehen`, `handgriff` mit `szenen`, siehe `HANDGRIFFE.md`), `was` (Bild des
  Fundes), `gibt` (Schlüssel), `text`, `wahl` (Entscheidung mit Merkern)
- `verschlossen` (Türen, mit `schluessel` oder `szene`), `verstecke`, `geraete` (Lärm
  zum Ablenken), `hell` (beleuchtete Räume), `aus` (Lampen, die anfangs aus sind),
  `funde` (genau drei)
- `wenn`: gilt nur mit diesem Merker, mit `!` davor nur ohne ihn

Orte sind eine Kachel `[x, y]` oder eine Kennung aus dem Raumplan der Akte.

## Worauf man achten muss

- Kleiderschränke sind immer Verstecke. In einem Versteck kann nichts liegen und keine
  Aufgabe warten.
- Jede Aufgabe, jeder Fund und der Ausgang müssen zu Fuß erreichbar sein.
- Kein Einsatz darf verraten, was in der Akte erst noch herauszufinden ist: Die Häuser
  sind dieselben, die Geschichten sind eigene.

## Prüfen und ansehen

    flutter test test/einsatz

Ein Prüfspieler (`test/einsatz/roboter.dart`) geht jede Nacht in jeder Lage der Merker
durch. Er darf nicht gesehen werden und muss alles finden. Schafft er es nicht, schafft
es auch sonst kaum jemand: Wege der Wachen ändern oder ein Versteck dazugeben. Ein Haus
allein: `--name ravensmoor`.

    EINSATZ=ravensmoor_1 GERAET=quer ORT=auto flutter test tool/bild/einsatz_bogen_test.dart
    GERAET=hoch flutter test tool/bild/einsatz_seiten_bogen_test.dart
