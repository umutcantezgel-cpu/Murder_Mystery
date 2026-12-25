# Auf Sendung

Zwanzig Live-Hörspiele aus dem Wiener Funkhaus: „Kommissar Nebel“, Oktober 1958 bis April 1959, und „Fräulein Fips verreist“, Oktober 1959 bis April 1960. Wer spielt, steht am Tisch des Geräuschemachers. Gelesen von `lib/auf_sendung/stueck.dart`, geprüft von `test/auf_sendung/folgen_test.dart`.

- `besetzung.txt`: wer im Studio steht (`stimme Kennung Stimme Halbtöne[,Zusatz] | Name | Name | wer | who`) und die Sätze aus dem Stegreif: `falsch Ding Rolle:` (es klang anders als im Buch), `fehlt Ding|* Rolle:` (nichts kam), `zuviel *`, `abbruch Ding` (etwas hörte auf, das weiterlaufen sollte). Nur `nebel` und `fips` sprechen hier, sie sind in jeder Folge dabei. Für die Folgen ab 11 gelten eigene Sätze (`falsch2`, `fehlt2`, `zuviel2`, `abbruch2`, dazu `takt2`, wenn ein Rhythmus nicht stimmt): Dort klingt jedes Ding jede Woche nach etwas anderem, darum sagt nie jemand, was es ist.
- `dinge.txt`: was auf dem Tisch liegen kann und wonach es klingt. Klänge und Handhabung: `lib/auf_sendung/tisch.dart`.
- `post.txt`: Hörerbriefe nach der Sendung, je nachdem, was geschehen ist.
- `01.txt` bis `20.txt`: die Folgen. Wie viele es sind und wo die zweite Staffel beginnt, steht in `Programm.anzahl` und `Programm.staffel`.
- `uebung.txt`: die Fingerübung (`lib/auf_sendung/uebung.dart`). Drei Zettel je Ding, die Ferdl vorliest: Wer sie hört, muss auf ein einziges Ding kommen. Dazu, was die anderen bei runden Zahlen sagen. Eigenes Band `sendung_uebung`; nach jeder Änderung neu aufnehmen.

## Eine Folge

Kopf: `folge Nr | Datum | date`, `titel`, `unter`, `tisch` (höchstens zehn Dinge, von links nach rechts, damit die Tasten 1 bis 9 und 0 reichen), `rolle Kennung Sprecher [Halbtöne] | Name | name`. Ab Folge 11 dazu je Ding `heute Ding | ein Herz | a heart`: wonach es an diesem Abend klingt. Das steht vor der Sendung unter dem Ding, wenn man alles ausprobiert.

Teile: `> vor`, `> sendung`, `> frage`, je Verdacht `> schluss Kennung`, `> falsch` (folgt auf jeden falschen Schluss), `> abspann`, `> nach`.

| Zeile | was geschieht |
|---|---|
| `nebel: Text \| text` | eine Rolle oder jemand aus dem Studio spricht |
| `! kokos 6 \| … \| …` | roter Einsatz, sechsmal antippen |
| `! hupe 3 takt 3-8` | ein Rhythmus: Er wird vorgemacht, dann macht man ihn nach. Die Zahlen sind die Abstände in Zehntelsekunden. Es zählt nur das Verhältnis, nicht das Tempo; die Takte einer Folge müssen sich deutlich unterscheiden (der Test rechnet nach) |
| `! erbsen an`, `! erbsen aus` | läuft ab hier, bis es enden soll |
| `! telefon 2s` | zwei Sekunden drücken |
| `! still 4s` | nichts anfassen |
| `! frei` | irgendein Ding; darunter eingerückt `  ding rolle: Text \| text` für eigene Antworten, sonst antwortet der Stegreif |
| `~ dame 4` | diesen Einsatz macht Poldi selbst |
| `musik nebelauf`, `nebelbruecke`, `nebelschluss`, `fipsauf`, `fipsschluss` | Musik |
| `klang lachen` | Leni lacht, einmal in jeder Sendung |
| `klang handtasche` | ihre Handtasche geht zu |

In `> frage`: `frage …`, `wer Kennung | … | …`, `richtig Kennung`.

## Regeln

- Wer es war, muss allein aus dem folgen, was am Tisch zu hören war (oder nicht).
- Nach jeder Textänderung neu aufnehmen: `werkstatt/stimme.py sendung <repo> <arbeit>`, dann sprechen, prüfen, `baender`.

## Nebel in drei Minuten

Aus `kurz.txt` setzt `lib/auf_sendung/kurzkrimi.dart` jeden Tag einen neuen Fall zusammen, für alle denselben (montags leicht, am Wochenende schwer), und danach beliebig viele weitere. Nachts kommt jemand, nimmt etwas mit und geht; du machst die Geräusche. Dann kommen drei Verdächtige herein, jeder geht auf seine Art und erzählt etwas über sich. Genau einer passt auf alles.

- Merkmale: `gang` (`herr`, `dame`, `stock`), `mit` (was er bei sich hat), `fort` (womit er kommt), `rein` (wie er klopft: `zwei`, `vier`, `telefon`). In leichten Fällen zählen nur Gang und Mitgebrachtes, in mittleren dazu das Fahrzeug, in schweren alles, und die anderen weichen nur in einem ab. Nie reicht ein einziges Merkmal.
- `wer Kennung Schauspieler Halbtöne Gänge | Name | name`, darunter alles, was nur dieser Mensch sagt: `ist` (stellt sich vor), `mit Ding`, `fort Ding`, `rein Art` (die Aussagen), `nein` (zu Unrecht verhaftet), `ja` (gesteht). In der Aussage muss das Geräusch erkennbar sein, ohne dass jemand sein Wort dafür sagt.
- `tat Kennung Ding wie | Titel | title | was am Tisch zu tun ist | …`, darunter `titel`, `ort`, `fund`. `wetter Ding | an | on | aus | off`.
- `rot …`: was beim Merkmal im Manuskript steht. Alles Übrige sind Sätze, die in jeden Fall passen; der Kommissar fragt mit `fragmit`, `fragfort`, `fragrein` und erklärt am Ende mit `grund`, was es heißt.
- Eigenes Band `sendung_kurz`. Rote Zeilen werden nicht gesprochen. `ZEIGE=1 flutter test test/auf_sendung/kurzkrimi_test.dart` druckt Fälle, und der Test rechnet 1.400 durch: Jeder hat genau eine Lösung.

## Zu mehreren

`lib/auf_sendung/runde.dart` teilt den Tisch auf (`Sitzplan`), jede Folge ein wenig anders. An einem Gerät tragen die Dinge Farbe und Zeichen. An eigenen Geräten führt eines Regie (`Studioleitung`) und schickt nach jeder Änderung den ganzen Stand; die anderen (`Nebenstelle`) zeigen ihn und melden ihre Griffe. Geht eine Nachricht verloren, holt die nächste alles nach. Im selben Zimmer klingt nur das Studio, sonst jedes Gerät. Der Weg dahin ist die Runde aus `lib/ermittlung/gemeinsam`. Neue Folgen brauchen nichts weiter, aber genug Einsätze: Zu viert muss jeder mindestens zwei haben, `runde_test.dart` zählt nach.

## Was dahintersteckt

Poldis Hand war nie verbrannt. Dreißig Jahre stand er am Tisch, wenn das Licht rot war, und Leni saß neben der Tür. Jetzt sitzt er neben ihr. Jede Woche verschwindet die letzte Seite des Manuskripts: Leni nimmt sie mit, ohne sie zu lesen. „Solange ich es nicht weiß, geht es weiter.“ Sie stirbt im März 1959. In Folge zehn lacht niemand mehr, auch nicht, wenn etwas danebengeht. Ihr zweites Lachen aus Folge neun liegt auf Ferdls Band; wohin es kommt, erzählt der Ohrenzeuge.

Die zweite Staffel beginnt ein halbes Jahr später. Auf den Rückseiten der neun letzten Seiten hat Leni mit Bleistift notiert, was sie jede Woche gehört hat, und das war nie das Stück: „Das Pferd war heute ein Herz. Auf einem Schiff.“ Aus jeder Rückseite wird eine Reise. Poldi bringt die Blätter einzeln aus dem Archiv und bleibt jedes Mal ein Stück näher am Tisch (`studio_bild.dart`). In jeder Folge bleibt die Stelle frei, an der Leni früher gelacht hat. In Folge 19 klopft es dort, in Folge 20 gehört sie dem, der am Tisch steht. Danach lädt Ferdl ihn „am Samstag um sieben“ in Studio zwei ein: Das ist die letzte Kiste im Ohrenzeugen.

## Mitschnitt verschicken

Nach jeder Sendung lässt sich der Mitschnitt als Link verschicken (`/auf-sendung?band=…`, `lib/auf_sendung/bandpost.dart`). Darin steht nur, wer wann welchen Satz sagte und was am Tisch zu hören war. Die Sätze sind nach ihrer Reihenfolge in Folge und Besetzung nummeriert, und eine Prüfsumme über alle Texte steht davor: Wird an einer Folge oder an den Stegreifsätzen etwas geändert, laufen ältere Links dazu nicht mehr, und die Seite sagt das auch.

## Dein eigener Fall

Auf dem Schreibtisch (`lib/auf_sendung/schreib_seite.dart`) baut man aus denselben Bausteinen selbst einen Fall. Der ganze
Fall passt in eine Zahl (`kurzplan.dart`), die als Code verschickt wird: `/auf-sendung?fall=…&von=…`. Er zeigt auf Plätze in
`kurz.txt`. Darum neue Leute, Taten, Wetter und Merkmale immer nur hinten anfügen und nichts umstellen, sonst zeigen
verschickte Codes auf einen anderen Fall. Platz ist für 40 Taten, 4 Wetter, 20 Leute, je 2 Gangarten, 4 Dinge, 4 Anreisen
und 3 Arten, sich zu melden.
