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
