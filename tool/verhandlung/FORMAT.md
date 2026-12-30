# Vor Gericht: so schreibt man eine Verhandlung

Nach einer gelösten Akte tagt das Gericht. Zwölf Geschworene sitzen als Schattenrisse auf der Bank. Die
Anklage liest halbe Sätze vor, die andere Hälfte steckt in den Beweisen aus neun Kapiteln. Wer überzeugt
ist, bekommt ein Gesicht.

`tool/verhandlung/<akte>.txt` schreiben, dann `python3 tool/verhandlung/bauen.py`. Das Werkzeug prüft
Ton und Verweise, spielt alles in Gedanken durch und schreibt `content/verhandlung/<akte>.json` und
`content/verhandlung/index.json`. Danach
`flutter test --no-pub test/geschichte/verhandlung_test.dart`. Ansehen:
`NUR=gericht GERAET=handy flutter test --no-pub tool/bild/geschichte_bogen_test.dart`.

Deutsch und Englisch stehen untereinander, die englische Zeile beginnt mit `=`. `//` leitet eine Bemerkung
ein. Eine Zeile Text ist Erzählung, `koechin: …` spricht die Köchin, `ich: …` die Spielerin oder der Spieler.

## Kopf und Leute

    @verhandlung akte=ravensmoor nach=ravensmoor_09 zeugen=3 angeklagt=butler saal=fenster
    … rand=riss                              die halben Blätter sind abgerissen statt geschnitten (auch je `@halb`, oder `biss`)
    # Titel          * Untertitel          ~ wann es geschieht, ohne Jahreszahl
    @aus ravensmoor_09 butler neffe          Leute aus einem Kapitel, mit Name und Aussehen von dort
    @aus schlosskeller_09 richter=ebert      jemand aus dem Kapitel übernimmt hier eine Rolle
    @person richter coat=#7b1f24 … gender=m  neue Leute: # Name, * Rolle
    @stuhl baecker traut=ding coat=… gender=m  zwölf davon, je drei für ding, aussage, schrift, gedanke
    @mappe rm_ring rm_tuch …                 die Beweise, die man dabeihat (Fakten mit `bleibt`)

Fakten vom Rand eines Kapitels hat nur dabei, wer sie gefunden hat. Darum darf kein Satz nur mit ihnen zu
ergänzen sein. `bauen.py` rechnet beides vor: mit allen Funden und ohne die vom Rand.

## Ablauf

    @szene auftakt | regeln | zeugen | schluss | letztes
    @halb arbeitszimmer                      sechs halbe Sätze
    Was die Anklage davor sagt
    # Der halbe Satz, er endet mit einem Komma,
    ? Hilfe          ! Was die Anklage zu einem falschen Beweis sagt
    +antwort rm_ring stark                   passt ein Beweis genau, gewinnt er zwei Stühle
    ~ und die andere Hälfte, die den Satz zu Ende bringt.
    @zeuge koechin                           sechs Leute, drei darf man aufrufen
    @zeuge brot gewinnt=baecker bild=brot    wer nicht antworten kann: eigener `# Name`, keine Fragen, `bild` wie in fundbilder.dart
    +frage aber gewinnt=baecker              eine Frage je Zeuge; `verliert` kostet einen Stuhl
    @satz ding                               Schlusswort: drei von sechs, zwei davon `falsch`
    @urteil ab=12 | ab=8 | ab=0

## Regeln

- Ein Beweis überzeugt immer jemanden, der seiner Art traut. Nach einem Fehler oder mit Hilfe zählt auch
  ein starker nur einfach, nach zwei Fehlern geht das Gericht weiter.
- Beide Hälften sind wahr. Die Anklage lügt nicht, sie hört nur zu früh auf.
- Die beste Frage ist fast immer die, die niemand gestellt hat. Harte Fragen kosten einen Stuhl.
- Das Urteil passt immer zur Akte: Zwölf Stühle machen niemanden unschuldig, sie machen den Satz ganz.

## Zu zweit bis viert

Dieselbe Verhandlung geht auch gemeinsam (Gastgeber schlägt sie in der Runde auf). Dafür ist nichts extra zu schreiben:
- Die Mappe wird reihum ausgeteilt. Jeder sieht nur seine Karten, zusammen haben alle dieselben wie allein.
- Beweise legt vor, wer den richtigen hat. Zeugen, Fragen und das Schlusswort gehen der Reihe nach.
- Texte an die Spielfigur gelten dann für alle. „Du“ passt, „allein“ oder „nur du“ nicht.
- Jeder Zug steht in einer gemeinsamen Liste (`lib/ermittlung/gemeinsam/zugfolge.dart`), aus der jedes Gerät denselben Stand
  errechnet (`lib/geschichte/gericht_lage.dart`). Darum darf in `Prozess` kein Zufall stecken.

Ansehen: `GERICHT=ravensmoor GERAET=handy|klein|laptop|pc flutter test --no-pub tool/bild/gemeinsam_bogen_test.dart`.
