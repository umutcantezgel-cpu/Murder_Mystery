# Der Peilwagen

Wien, Oktober 1959 bis März 1960. In der Landstraße senden Leute, die nicht senden dürfen. Rosa Vrba fährt, Ingenieur Sperl
schreibt auf, und wer spielt, hat die Ohren: den Rahmen drehen, bis es still wird, einen Strich ziehen, woandershin fahren, noch
einen Strich ziehen, dort läuten, wo sie sich kreuzen. Und dann entscheiden, was man mit so jemandem macht.

- `stadt.txt` der Plan: Ecken, Gassen, Häuser, Wahrzeichen
- `besetzung.txt` wer spricht, mit welcher Stimme
- `01.txt` bis `16.txt` die Nächte, der Reihe nach
- `kurz.txt` kleine Sendungen für die losen Nächte. Ort, Uhrzeit und Nachbarn würfelt das Spiel (`lib/peilwagen/lose.dart`)
- `immer.txt` was im Wagen und an falschen Türen in jeder Nacht vorkommen kann

Überall steht rechts vom ersten ` | ` Englisch.

## Der rote Faden

Um drei Uhr früh ist auf der untersten Welle Geschirr zu hören. Das ist Poldi Navratil, der Geräuschemacher aus „Auf Sendung“
und „Der Ohrenzeuge“. Seine Frau Leni ist am 12. März 1959 gestorben. Seitdem stellt er jede Nacht zwei Häferl hin und lässt dann
vier Sekunden Pause, weil sie dort gelacht hat. Sperl hat das Geschirr schon in der ersten Nacht gehört und nie ins Buch
geschrieben. Und er hat auch keine einzige Anzeige abgeschickt: Der mittlere Bleistift ist ihm im Oktober abgebrochen.

## Eine Nacht

```
nacht bertl | Radio Dachboden | Radio Attic
datum Dienstag, 6. Oktober 1959 | Tuesday, 6 October 1959
unter Jemand liest der Stadt aus dem Lexikon vor. | …
uhr 20:10
minuten 45                      so lange wird gesendet
start posthof                   Ecke, an der der Wagen steht
sender bertl raben musik=peil_platte
  bertl: Hier ist Radio Dachboden. | This is Radio Attic.
  ~ stiege | Eine Tür im Stiegenhaus. | A door on the staircase.
  ~ stille 2.2

> vor
sperl: … | …
```

`sender <wer> <Haus>` steht still, `sender <wer> haus1@0 haus2@15` zieht um (ab Minute). Dahinter eingerückt, was gesendet wird: eine
Zeile Text, ein Geräusch (`~ name`), Stille (`~ stille 2.2`) oder `@hanna`: Hier redet der andere Sender. Nur mit `gleichlauf`.

Zusätze im Kopf, je in einer eigenen Zeile:

| Zeile | Wirkung |
| --- | --- |
| `gesperrt a-b c-d` | Diese Strecken sind zu |
| `schnee` | Alles dauert länger, und es sieht so aus |
| `suchen 1130` | Die Welle (in kHz) steht noch nicht fest, erst die Skala drehen |
| `rauschen 0.45` | Der Zeiger wird nie ganz ruhig |
| `uebersteuert 14` | Näher als so viele Einheiten des Plans schlägt der Zeiger nur noch an |
| `scheu 21` | Hört er den Wagen näher als so viele Einheiten, schaltet er ab |
| `erst kueche` | Vor dem Läuten muss dieser andere Sender drei Sekunden allein zu hören sein |
| `abende 3` | Je Abend ein Strich, dazwischen reden die beiden (`> abend 1` …) |
| `freund bertl raben viehmarkt` | Jemand sagt über Funk eine Richtung an, mit `falsch` eine falsche |
| `nurende` | Der Sender zieht um, und nur das letzte Haus zählt |
| `ohnewahl`, `ohnetuer` | Keine Entscheidung, keine Szene an der Tür |

Szenen: `vor`, `tuer`, `anzeige`, `warnung`, `genehmigt`, `nach`, `tipp`, in besonderen Nächten auch `kueche`, `alle`, `chor`,
`danach`, `anzeigen`.

`minuten` so wählen, dass zwei gute Striche und ein Läuten knapp hineinpassen. `flutter test test/peilwagen` rechnet für jede Nacht
nach, ob sie zu schaffen ist, und nennt die kürzeste Lösung.

## Was man hört

- Gespräche: `stimme.py peilwagen <repo> <arbeit>`, dann `sprechen`, `pruefen`, `baender` (Band `peilwagen`).
- Sendungen: Liste mit `stimme.py peilwagen <repo> <arbeit> peilfunk`, dann mischt `werkstatt/peil.py` Stimmen, Musik und Geräusche zu
  `assets/klang/stimme/peilwagen/funk_<sender>.ogg` und schreibt nach `assets/klang/stimme/peilwagen.json`, wann welche Zeile kommt.
- Ein neues Geräusch braucht einen Eintrag in `KLAENGE` (`peil.py`), neue Musik einen in `PEGEL`.
- Ohne Aufnahme läuft der Text in Lesezeit: Eine neue Nacht ist sofort spielbar.
