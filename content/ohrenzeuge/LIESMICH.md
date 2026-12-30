# Der Ohrenzeuge: Kisten und Bänder

Je Kiste eine Datei, gelesen von `lib/ohrenzeuge/kisten.dart`, in der Reihenfolge von `Kisten.namen`. Die erste Staffel ist „Poldis Kisten“
(laden bis poldi), die zweite „Ein Koffer voll Wien“ (`Kisten.koffer`: bahnhof, tram, regen, markt, institut, prater, zoll, elf).
Texte stehen immer zweisprachig: `Ladentür | Shop door`. Zeilen mit `//` sind Notizen.

## Kopf der Kiste

| Zeile | Bedeutung |
|---|---|
| `kiste laden \| Das Schuhhaus \| The Shoe Shop` | Kennung und Name |
| `unter`, `jahr`, `vor`, `schluss` | Zeile unter dem Namen, Jahr, was Poldi vor dem ersten Band und nach dem letzten Zettel sagt |
| `atmo atmo_buero 0.4` | Raumklang und Lautstärke |
| `tuer strasse -0.95,0.5 tuer_glocke \| … \| …` | Tür mit Platz und Klang. x von -1 (links) bis 1 (rechts), y von 0 (am Mikrofon) bis 1 (hinten). `-` heißt lautlos |
| `ding kasse 0.45,0.3 ding_lade bild=kasse \| … \| …` | Ding mit Klang; Bilder stehen in `dingBilder` (`kulisse.dart`) |
| `person wimmer \| Frau Wimmer \| Mrs Wimmer \| Beschreibung \| description` | jemand, den man am Gang erkennt |
| `gang absatz 400 #c2415a eigen=reif` | gehört zur Person darüber: Schuh (`gang_…`), Millisekunden je Schritt, Farbe. Dazu `zweiter=holz` oder `zweiter=stock`, `hinkt=0.3`, `laut=0.9`, `hoehe=1.1`, `figur=mann`, `frau`, `kind`, `hund` oder `gans` |
| `brief Lieber Herr Navratil, … \| Dear Mr Navratil, …` | Idas Brief vor der Kiste. Sie liest ihn selbst |
| `boden gleis kies -1,0.6 1,1 hall=240/0.4 \| Schotter \| Gravel` | ein Stück Boden: Klang jedes Schritts darauf (`-` für keinen), zwei Ecken, dazu ein Echo in Millisekunden und seine Lautstärke |
| `sache wecker sache_tick 0.5 0.8 bild=uhr \| Der Wecker \| The alarm clock` | etwas, das man herumtragen kann und das dabei klingt: alle wie viel Sekunden, wie laut |
| `tuer zehn … hoch=1.2` | eine Tür weiter oben im Haus |

## Ein Band

`band Titel | Title`, dann `vor`, der Ablauf (mit zwei Leerzeichen eingerückt), die Fragen, `tipp` und `nach`.
Dazu, wo nötig: `laeuft 0.5` (das Band läuft falsch herum schnell), `pendel 0.9` (Wanduhr, stolpert an jedem Schnitt), `ohnespuren`,
`verkehrt` (läuft rückwärts), `ohneringe` (keine Ringe auf dem Plan, nur das Ohr). Beginnt ein Absatz von `vor`, `tipp` oder `nach` mit `@ida `, sagt ihn Ida.

Alles geschieht nacheinander. Mit `+` am Anfang beginnt eine Zeile zugleich mit der vorigen, `+0.8` entsprechend später.

    wimmer da kasse                 steht schon da, ohne Klang
    ferdl kommt strasse leiter      durch die Tür bis zum Ding (oder mitte, zu einer Person oder auf 0.3,0.6)
    ferdl zu kasse                  geht dorthin
    ferdl geht lager                durch die Tür hinaus
    ferdl eigen                     das, was er tut, ohne es zu merken
    ferdl macht kasse               benutzt ein Ding oder einen Klang: macht <was> [laut] [hoehe] x5/0.6
    ferdl traegt wimmer             fremde Schuhe (oder barfuss, socke, gummi); das Tempo bleibt das eigene
    ferdl tempo 1.3                 geht schneller
    ferdl leise 0.4                 schleicht
    ding kasse 3 0.5                ein Ding dreimal, alle halbe Sekunde
    klang stimmen kasse 0.6         irgendein gebackener Klang an einem Ort
    melodie klavier 0.7 0.4 60 62 x .   Töne als MIDI-Nummer, x eine stumme Taste, . eine Pause
    still 0.6                       Pause in Sekunden
    schnitt                         hier wurde geschnitten
    marke zwoelf                    ein Name für diese Stelle
    fahrt / halt                    die Tramway fährt an, die Tramway hält
    klopf wand KOMM COME            Klopfalphabet: erst die Reihe, dann der Platz (ohne J)
    ida steigt rauf 17              Stufen auf der Stelle, jede etwas höher und weiter weg (oder runter)
    resi kreist 3 4.2               dreimal im Kreis, 4,2 Sekunden je Runde; quietscht einmal je Runde
    wecker da kasse                 eine Sache liegt schon dort
    fredi hat wecker                er bringt sie mit
    fredi nimmt wecker              hebt sie auf (auch: gibt wecker blaha, stellt wecker kasse)
    wecker aus                      sie klingt nicht mehr (und `an`)

## Fragen

`? Text | text`, darunter die Antworten: `=` richtig und `-` falsch (eine Person, ein Ding oder freier Text),
`# 3` eine Zahl, `> …` eine Reihenfolge (schon richtig geschrieben), `@ schnitt 1200` eine Stelle auf dem Band mit Spielraum in Millisekunden.

`* wecker ende` oder `* kasse 0.25` eine Stelle auf dem Plan (mit Spielraum), `~ KOMM | COME` ein geklopftes Wort.

Unter jeder Frage steht `!` mit einer Prüfung, die der Test auf dem fertigen Band nachrechnet:
`zaehl <klang>`, `schritte <spur>`, `spur <n>`, `spuren`, `drin <marke>`, `allein <marke>`, `kommt`, `geht`, `geht <n>`, `hinter <tuer>`,
`ueber <boden>` (wer darüber ging, der Reihe nach), `tritte <boden>`, `runden <wer>`, `stufen <wer>`, `halte`, `halt <wer>` (an welchem Halt jemand kam oder ging),
`hat <sache> <marke>`, `klopft`.
Eine Lösung, die nicht zum Klang passt, fällt so sofort auf.

    ZEIGE=1 flutter test test/ohrenzeuge/kisten_test.dart
    GERAET=pc,handy BAND=stiege.6 SPRACHE=en flutter test tool/bild/ohrenzeuge_bogen_test.dart

## Die Stimmen

`vor`, `tipp`, `nach` und `schluss` spricht Poldi, `brief` und alles mit `@ida ` spricht Ida, ebenso die Sätze der losen Bänder in `lib/ohrenzeuge/wuerfel.dart`.
Nach jeder Textänderung neu aufnehmen, sonst schweigt die Zeile: `werkstatt/stimme.py ohrenzeuge <repo> <arbeit>`
(Englisch mit `--sprache=en`), dann `sprechen`, `pruefen`, `baender`. Alles landet in `assets/klang/stimme/ohrenzeuge/`.

## Was zusammengehört

Leopold „Poldi“ Navratil, Geräuschemacher aus Wien. Seine Frau Leni ging überall mit und lachte auf jedem Band einmal.
Sie starb im März 1959. Er schnitt ihr Lachen aus jedem Band heraus (das ist der Schnitt in den Kisten eins bis sechs) und
hob die sechs Schnipsel in einer Dose auf. Der Damenschuh, den er trägt, war ihrer. Ferdl, der Lehrbub aus der ersten Kiste
und später Tonmeister, klebte das Lachen zum Geburtstag 1960 wieder hinein. Darum steht auf keinem Band ein Zettel.

„Ein Koffer voll Wien“ (April bis November 1961): Ida Kornfeld, blind, dreißig Jahre beim Fernamt, lebt seit langem in Montevideo. Sie hat Poldis
Regen im Radio gehört und bittet ihn um einen Heimweg aus Geräuschen, vom Westbahnhof bis zur Tür Nummer elf. Unterwegs reisen ein Wecker und ein
Amtsrat mit, der ihn sucht. Im Blindeninstitut stellt sich heraus, wer im Juni 1909 durch die Wand geklopft hat: Franzl Haslinger, heute Klavierstimmer.
Im Zollamt spult Oberoffizial Zawadil alle Bänder verkehrt herum. Am Ende ist Ida selbst da. Der Zoll verlangt zu jedem Band eine Inhaltserklärung,
darum die acht Zettel auf dem Koffer. Niemand sagt ihr, wie etwas aussieht; Poldi sagt, was es tut und wo es steht.
