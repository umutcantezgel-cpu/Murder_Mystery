# Spielwelt: was man selbst tun kann

Wie eine Szene (`lib/game/welt_szene.dart` und alles, was davon erbt) dem
Spieler etwas in die Hand gibt. Der Renderer zeichnet und bewegt, die Szene
weiß, was es bedeutet. Aufgaben in Nahaufnahme (Brief, Schloss, Tresor) stehen
in `HANDGRIFFE.md`.

## Möbel, Türen und Lampen (`SzenenDinge`)

Drei Dinge in `lib/game/szenen_erweiterung.dart`, alle mit der Kachel des
Möbels oder der Tür als Schlüssel:

| | |
|---|---|
| `dinge` | Kachel → `DingStand`. Was fehlt, ist wie immer: Möbel zu, Lampe an, Tür angelehnt. |
| `dingAktion(x, y)` | Name und Aktion („Öffnen“, „Ausschalten“), oder `null`: nicht zu benutzen. |
| `benutzeDing(x, y)` | Der Detektiv steht davor und benutzt es. Danach ändert die Szene ihren Stand. |

| `DingStand` | Möbel | Zimmertür |
|---|---|---|
| `offen` | Türen, Laden, Deckel stehen offen, man sieht den Inhalt | steht weit offen, auch wenn der Plan sie als verschlossen kennt |
| `aus` | Lampe, Kamin oder Gerät ist aus, das Zimmer wird dunkler | |
| `verschlossen` | zu; wer daran geht, rüttelt | abgeschlossen mit Schloss, kein Weg und kein Blick hindurch; wer daran geht, rüttelt |

- Der Stand der Szene beim Öffnen gilt sofort, danach dauert jeder Wechsel eine
  Dreiviertelsekunde. Er gehört in den Spielstand der Szene.
- Antippen führt hin und benutzt das Ding. Mit Tasten und Controller steht die
  Aktion am Knopf, sobald man davor steht. Personen und Orte gehen immer vor.
- Welche Möbel sich öffnen lassen, steht in `DingOeffnung` (rund 45 Arten);
  `DingOeffnung.kann(p)` sagt es. Bilder:
  `OFFEN=1 flutter test tool/bild/moebel_bogen_test.dart`.
- Kachel zu einer Kennung: Möbel über `kanon.graph.einrichtung[id]` (`x`, `y`),
  Türen über `kanon.graph.tueren[id].kacheln`.
- Im Abend öffnet sich von selbst, was durchsucht wird, und bleibt offen.
- Ein ganzes Zimmer vorher und nachher:
  `AKTE=<id> ORT=x,y flutter test tool/bild/dinge_bogen_test.dart`.

## Sitzen (`lib/game/scene/sitze.dart`)

Wer auf der Kachel eines Stuhls, Sessels, Sofas, Hockers oder einer Bank steht,
sitzt darauf. Mehr ist nicht zu tun: Der Renderer fragt `StaticScene.sitzplatz`
und malt die Figur mit `sitz:` (Höhe der Fläche). Der Körper schaut, wohin das
Möbel schaut, nur der Kopf dreht sich zu dem, der näher kommt. Steht die Lehne
zum Betrachter, liegt sie im Bild vor der Figur.

- Ein neues Sitzmöbel braucht seine Höhe in `Sitzplatz._arten` oder
  `_gestalten`, eines mit Lehne auch deren Lage in `_lehnen`.
- Klappstühle in einem Raum mit Rednerpult oder dem Hochzeitsbild schauen alle dorthin.
- Hocker haben keine Lehne und drehen sich zu dem, was daneben steht: Klavier, Theke, Pult.
- Auf einer Kachel Theatersitze sitzt man links (`versatz`), alle Reihen schauen zur Bühne.
- `test/game/sitzen_test.dart` prüft in jedem Kapitel, dass jeder Platz nur einmal besetzt ist und
  daneben eine Kachel frei bleibt.
- Bilder: `flutter test --no-pub tool/bild/sitzen_bogen_test.dart`, und wie die Leute in einem Kapitel sitzen:
  `ORT=museum_herbst KAPITEL=geschichte/22 EREIGNIS=<id> UM=38/5 flutter test --no-pub tool/bild/ort_bogen_test.dart`.

- Eine Akte des Krimiabends stellt mit `moebel` in `content/welt/<akte>/welt.json` etwas dazu, das nur zu sehen
  ist. Steht dort jemand (`ermittlungsOrt`), sitzt die Person: Frank hat so seinen Stuhl neben dem Wagen. Nur auf
  Kacheln, die sonst niemand betreten muss.

## Das Opfer (`lib/game/scene/ruhestatt.dart`)

Wer den Schlag nicht überlebt hat, steht nicht bei den anderen herum. `opfer` in
`content/welt/<akte>/welt.json` sagt, wo man es fand:

- `lage` ist `liegt` oder `sitzt`, dazu `x` und `y` in Kacheln. Wer sitzt, braucht dort ein Sitzmöbel.
- `hoehe` hebt eine liegende Person auf ein Sofa oder Bett (in Kachelhöhen).
- `decke` (Farbe) legt ein Tuch über die liegende Person oder eine Decke über die Knie, `muster`
  `gaensebluemchen` bestickt sie. `hut` (Farbe) legt einen Hut aufs Knie.
- `zuerst` nennt den Platz, an dem es saß, bevor man es umbettete. Ihn zeigen die Bilder der Einleitung.

Einleitung, Abend und Kapitel lesen dieselbe Angabe. Fehlt sie, lebt das Opfer. `test/game/fundort_test.dart`
prüft, dass jeder neue Fall mit einem toten Opfer sie hat.

## Belauschen und Folgen (`Schleichen`)

Jemand redet, und der Detektiv hört heimlich zu. Oder jemand geht fort, und er
folgt. Beides ist ein Gang (`lib/game/schleichen.dart`), den die Szene beginnt
und der sich meldet, wenn er vorbei ist. Der Renderer führt ihn und zeigt alles
Nötige: Blickfelder am Boden, wie weit die Stimmen tragen, Fußspuren, ein
Fragezeichen, bevor sich jemand umdreht, und ein Auge, das den Verdacht zeigt.

```dart
final gang = SchleichPlan.fromJson(json).baue(szene, onNah: …, onEnde: (e) {
  // gelungen, entdeckt oder verloren
  szene.schleiche(null);
});
szene.schleiche(gang);
// Untertitel über der GameView:
Positioned.fill(child: LauschTafel(gang, nameVon: …))
```

`onNah` kommt einmal, sobald man nah genug und dabei ungesehen ist, `onEnde`
genau einmal. Wer mitmacht, muss in der Szene stehen (`figurenAnsicht`); während
des Gangs gelten seine Plätze, danach wieder die der Szene. Beteiligte sind
solange nicht ansprechbar. Steht `eingabeGesperrt`, ruht der Gang.

So sehen und hören die Leute:

- Ein Blick reicht knapp fünf Kacheln, im Zimmer ohne Licht kaum drei. Wer die
  Lampe vorher ausmacht, hat es leichter.
- Wände und alles, hinter dem man sich ducken kann (Sofa, Sessel, Schreibtisch,
  Schrank, Statue), verdecken. Stühle, Tische und Lampen nicht.
- In ihrer Nähe geht der Detektiv von selbst geduckt und langsamer.
- Verdacht wächst, solange man gesehen wird, aus der Nähe schneller, und legt
  sich danach langsam. Ein kurzer Blick allein schadet nicht.
- Ein belauschtes Gespräch geht nur weiter, solange man nah genug ist. Es
  entgeht einem also nichts.

### `"art": "belauschen"`

| Feld | Bedeutung |
|---|---|
| `leute` | Kennungen aus dem Kanon, 1 bis 5. Statt der Kennung auch `{"wer": …, "ort": …}` |
| `ort` | wo sie zusammenstehen: Ort, Möbel oder Tür des Kanons, oder `[x, y]`. Sie bekommen freie Plätze darum herum |
| `saetze` | `[{"wer": …, "text": …}]`, der Reihe nach. `text` ist übersetzbar |
| `schwer` | `leicht`, `mittel` (sonst), `schwer` |
| `hoerweite` | in Kacheln, sonst 3,8 |

### `"art": "folgen"`

| Feld | Bedeutung |
|---|---|
| `wer`, `start` | wer geht, und von wo |
| `weg` | Stationen: ein Ort oder `{"ort": …, "pause": 2, "umdrehen": true}`. Dazwischen schaut sie sich auch von selbst um |
| `tempo` | Kacheln in der Sekunde, sonst 1,55 |
| `schwer` | wie oben |

Bilder: `flutter test tool/bild/schleich_bogen_test.dart` (nur die Szene) und
`lausch_bogen_test.dart` (mit Untertiteln, Handy und PC).
