# Der Ohrenzeuge: Kisten und Bänder

Je Kiste eine Datei, gelesen von `lib/ohrenzeuge/kisten.dart`, in der Reihenfolge von `Kisten.namen`.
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

## Ein Band

`band Titel | Title`, dann `vor`, der Ablauf (mit zwei Leerzeichen eingerückt), die Fragen, `tipp` und `nach`.
Dazu, wo nötig: `laeuft 0.5` (das Band läuft falsch herum schnell), `pendel 0.9` (Wanduhr, stolpert an jedem Schnitt), `ohnespuren`.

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

## Fragen

`? Text | text`, darunter die Antworten: `=` richtig und `-` falsch (eine Person, ein Ding oder freier Text),
`# 3` eine Zahl, `> …` eine Reihenfolge (schon richtig geschrieben), `@ schnitt 1200` eine Stelle auf dem Band mit Spielraum in Millisekunden.

Unter jeder Frage steht `!` mit einer Prüfung, die der Test auf dem fertigen Band nachrechnet:
`zaehl <klang>`, `schritte <spur>`, `spur <n>`, `spuren`, `drin <marke>`, `allein <marke>`, `kommt`, `geht`, `geht <n>`, `hinter <tuer>`.
Eine Lösung, die nicht zum Klang passt, fällt so sofort auf.

    ZEIGE=1 flutter test test/ohrenzeuge/kisten_test.dart
    GERAET=pc,handy BAND=stiege.6 SPRACHE=en flutter test tool/bild/ohrenzeuge_bogen_test.dart

## Poldis Stimme

`vor`, `tipp`, `nach` und `schluss` spricht Poldi, ebenso die Sätze der losen Bänder in `lib/ohrenzeuge/wuerfel.dart`.
Nach jeder Textänderung neu aufnehmen, sonst schweigt die Zeile: `werkstatt/stimme.py ohrenzeuge <repo> <arbeit>`
(Englisch mit `--sprache=en`), dann `sprechen`, `pruefen`, `baender`. Alles landet in `assets/klang/stimme/ohrenzeuge/`.

## Was zusammengehört

Leopold „Poldi“ Navratil, Geräuschemacher aus Wien. Seine Frau Leni ging überall mit und lachte auf jedem Band einmal.
Sie starb im März 1959. Er schnitt ihr Lachen aus jedem Band heraus (das ist der Schnitt in den Kisten eins bis sechs) und
hob die sechs Schnipsel in einer Dose auf. Der Damenschuh, den er trägt, war ihrer. Ferdl, der Lehrbub aus der ersten Kiste
und später Tonmeister, klebte das Lachen zum Geburtstag 1960 wieder hinein. Darum steht auf keinem Band ein Zettel.
