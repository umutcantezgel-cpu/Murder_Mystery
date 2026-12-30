# Hotel Sonderbar (`/hotel`)

Nachts um drei an der Rezeption: Emmerich Leise, der Nachtportier, erzählt, was in einem Zimmer Seltsames geschah. Man
fragt ihn aus, er antwortet nur mit Ja, Nein oder „Spielt keine Rolle“, und irgendwann weiß man, was dahintersteckt.

- **Allein**: 48 Schlüssel am Brett, vier Stockwerke zu zwölf Zimmern, dazu ein Schlüssel ohne Zimmer. Zu jedem Zimmer
  gibt es drei Themen mit je vier Fragen. Manche Antwort schreibt etwas ins Gästebuch, und damit tauchen neue Fragen auf.
  Wer es weiß, wählt aus vier Erklärungen.
- **Tee**: Sind in einem Stockwerk neun Zimmer bekannt, erzählt Herr Leise von sich, je Stockwerk ein Kapitel. Nach
  allen vieren darf man nach dem 49. Schlüssel fragen.
- **In der Runde** (`/hotel?runde=1`): Eine Person hat das Gerät, liest vor, sieht die Auflösung und tippt Ja, Nein oder
  Egal mit. Alle anderen fragen frei. Geht mit beliebig vielen Leuten, auch im Auto. Was so erzählt wurde, hängt silbern
  am Brett und zählt für den Tee.

- **Jeder am eigenen Gerät** (`/hotel/runde`, Treffpunkt `/gemeinsam?ziel=hotel`): Zwei bis zehn Leute fragen denselben
  Portier aus und raten um die Wette. Reihum stellt jemand eine von drei Fragen, alle hören die Antwort. Wer es zu wissen
  glaubt, klingelt und wählt heimlich eine der vier Erklärungen.

## Mit eigenem Gerät: Punkte und Regeln

- Klingeln bringt sechs Punkte, nach drei Fragen fünf, nach fünf vier, nach sieben drei, danach zwei. Wer bis zum Schluss
  wartet, bekommt für die richtige Erklärung noch einen. Eine falsche kostet nichts, aber wer geklingelt hat, fragt nicht
  mehr mit.
- Bringt eine Frage einen neuen Fund ins Gästebuch, gibt es dafür einen Punkt. Unter den drei Fragen ist immer eine, die
  etwas bringt, solange es noch etwas zu finden gibt. Welche, steht nicht dabei.
- Eine Nacht hat ein, drei oder fünf Zimmer. Jedes Gerät schickt mit, welche Zimmer es schon kennt; die kommen erst dran,
  wenn alles andere erzählt ist. Was erzählt wurde, hängt danach silbern am eigenen Brett. Zimmer neunundvierzig bleibt zu.
- Herr Leise spricht nur aus dem Gerät, das eingeladen hat, sonst redet er in einem Zimmer aus jedem Handy.
- Dieselben Seiten laufen als große Nummer im bunten Abend, dort mit einem einzigen Zimmer und auch an einem Gerät.
- Die Regeln stehen in `lib/hotel/gemeinsam/tisch.dart`, die Seiten in `seite.dart` daneben, ausprobiert in
  `test/hotel/spaet_test.dart`, Bilder mit `tool/bild/spaet_test.dart` (`GERAET=klein,pc,quer`, `SPRACHE=en`, `SAAT=9`).

## Sterne

Drei, und mindestens einer bleibt. Einen kosten: jeder Wink, jede falsche Erklärung, und mehr Fragen als `frei` (Zahl der
Funde plus fünf). `test/hotel/vorrat_test.dart` rechnet nach, dass jedes Zimmer ohne Wink mit drei Sternen geht.

## Was wo steht

| Datei | Inhalt |
|---|---|
| `lib/hotel/vorrat.dart` | Zimmer, Themen, Fragen, Nachtkapitel; dazu Herr Leise und die Köchin als Figuren |
| `lib/hotel/stand.dart` | Spielstand: Sterne, in der Runde Erzähltes, Tees, angefangenes Gespräch |
| `lib/hotel/gespraech.dart` | ein Gespräch: gestellte Fragen, Funde, Winke, Sterne |
| `lib/hotel/empfang.dart` | die Rezeption als Bild: Portier, Lampe, Glocke, Katze, das Schild mit der Antwort |
| `lib/hotel/nachtpult.dart` | allein am Pult, Auflösung |
| `lib/hotel/portierpult.dart` | das Pult für die Runde |
| `lib/hotel/gemeinsam/` | mit einem Gerät für jeden: Regeln und Seiten |
| `lib/hotel/hotel_seite.dart` | Schlüsselbrett, Nachlesen, Teestunde, Wege zwischen allem |
| `lib/hotel/schluessel.dart`, `teile.dart` | Schlüssel, Zettel, Gästebuch, Karten |
| `tool/hotel/` | die Texte und `bauen.py` |

## Ein Zimmer schreiben

Die Texte stehen in `tool/hotel/stock_1.txt` bis `stock_4.txt`, deutsch und englisch in einer Zeile, getrennt durch ` | `.
Nur Rätsel und Auflösung haben zwei Zeilen, erst Deutsch, dann Englisch.
Danach `python3 tool/hotel/bauen.py`: Es prüft alles und schreibt `content/hotel/zimmer.json`.

```
=== Drei Kissen | Three Pillows
? Rätsel
? Riddle
! Auflösung
! Solution
* Fund fürs Gästebuch | Fact for the guest book          (drei Stück, sie zählen ab eins)
~ Wink | Hint                                            (zwei)
@ Thema | Topic                                          (drei, je vier Fragen)
j1 Frage? // Bemerkung | Question? // Remark             (Ja, und Fund 1 steht im Buch)
n Frage? | Question?                                     (Nein)
e Frage? | Question?                                     (Spielt keine Rolle)
j3>1 Frage? | Question?                                  (taucht erst mit Fund 1 auf)
+ Richtige Erklärung | Right explanation
- Falsche Erklärung // Was er dazu sagt | …              (drei)
```

- Höchstens 25 Wörter je Satz, keine Ziffern, keine Gedankenstriche, Herr Leise siezt.
- Die Lösung ist immer harmlos und ein wenig rührend oder komisch. Niemand kommt zu Schaden.
- Jede Frage muss mit Ja, Nein oder „Spielt keine Rolle“ ehrlich zu beantworten sein, und die Auflösung muss jede
  Antwort hergeben. In der Runde fragen die Leute ohnehin, was sie wollen: Je mehr die Auflösung sagt, desto leichter
  hat es der Portier.
- Ein weiteres Stockwerk braucht `Hotelstand.stockwerke`, zwölf Zimmer und ein Nachtkapitel in `nacht.txt`. Der letzte
  Schlüssel steht immer am Ende der letzten Datei.

## Stimme

Herr Leise spricht über `Ansagerin(band: 'hotel', stimme: 'leise')`. Was nicht aufgenommen ist, bleibt still. Nach einer
Änderung am Text muss die Zeile neu aufgenommen werden.

## Ansehen

`flutter test --no-pub tool/bild/hotel_test.dart` legt alle Seiten nach `build/bild/` (`GERAET=pc`, `KLEIN=1`,
`SPRACHE=en`, `ZIMMER=7`). Plakat und Fassade: `tool/bild/hotel_plakat_test.dart`.
