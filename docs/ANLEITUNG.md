# Mordakte · Anleitung

Diese Anleitung gilt für das ganze Spiel. Sie ersetzt die früheren Anleitungen für Schlosskeller,
Gewölbe und die klassischen Fälle. Die Druckfassung des Schlosskellers, das Kammerspiel, hat eine eigene Seite:
[Druckspiel Schlosskeller](partykrimi/ANLEITUNG.md). Entwicklerthemen stehen in der
[README](../README.md).

**Inhalt**

1. [Was Mordakte ist](#1-was-mordakte-ist)
2. [Installieren](#2-installieren)
3. [Die Detektei](#3-die-detektei)
4. [Einen Abend vorbereiten](#4-einen-abend-vorbereiten)
5. [Die drei Spielweisen](#5-die-drei-spielweisen)
6. [Der Ablauf eines Abends](#6-der-ablauf-eines-abends)
7. [Enden und Belohnung](#7-enden-und-belohnung)
8. [Karten, Deck und Erkunden](#8-karten-deck-und-erkunden)
9. [Die zehn Akten](#9-die-zehn-akten)
10. [Wenn etwas hakt](#10-wenn-etwas-hakt)
11. [Musik, Klang und Stimmen](#11-musik-klang-und-stimmen)

---

## 1. Was Mordakte ist

Mordakte ist zweierlei: eine **lange Krimigeschichte** in mehr als 90 Kapiteln, allein oder zu viert, und ein
**Krimiabend** für die ganze Runde. Beides spielt in denselben Akten, am Abend sind es **zehn**.

- **Die andere Hälfte** heißt die Geschichte. Du gehst selbst durch die Schauplätze, sprichst mit den Leuten, suchst,
  knobelst und führst Verhöre (Abschnitt 3.1).
- **Wie schmeckt sie?** ist eine zweite, kürzere Geschichte in neun Kapiteln: „Zartbitter 1908“ zum Alleinspielen oder zu
  viert. Sie steht für sich und ist von Anfang an offen.
- **Nachteinsätze** und **Beschattungen** sind eigene kleine Aufträge für zwischendurch (Abschnitt 3.2).
- **Ein Abend** mit einer Akte dauert so lange wie ein Brettspiel. Davon handeln die Abschnitte 4 bis 10.

Für die Abende gilt:

Jede Akte ist ein eigener Fall mit eigenen Figuren. Alle Akten laufen nach **denselben Regeln**.

- Eine Person ermittelt als Detektiv. Alle anderen spielen Gäste mit Rollen und Geheimnissen.
- Ein Abend hat **drei Runden**. Danach folgen Anklage, Finale, Auflösung und Ende.
- Jeder Fall ist **immer lösbar**. Der Würfel ändert nie einen Fakt und nie die Punkte.
- Am Ende gibt es **Karten und Erfahrungspunkte**. Die Karten bleiben dauerhaft auf deinem Gerät.

---

## 2. Installieren

Alle Dateien stehen auf der Seite der
[Releases](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases). Diese Links zeigen immer auf das
neueste freigegebene Release:

| Gerät | Datei | Link |
| --- | --- | --- |
| Android | `mordakte.apk` | [Download](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/mordakte.apk) |
| iPhone und iPad | `mordakte-ios-unsigned.ipa` | [Download](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/mordakte-ios-unsigned.ipa) |
| Webserver | `mordakte-web.zip` | [Download](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/mordakte-web.zip) |
| Erzählerakte (ohne „Dein Moment“) | `erzaehlerakte.pdf` | [Download](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/erzaehlerakte.pdf) |
| Erzählerakte („Dein Moment“) | `erzaehlerakte-dein-moment.pdf` | [Download](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/erzaehlerakte-dein-moment.pdf) |
| Prüfsummen | `SHA256SUMS.txt` | [Download](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/SHA256SUMS.txt) |

**Android**

1. Lade `mordakte.apk` auf das Handy und öffne die Datei.
2. Erlaube die Installation aus dieser Quelle, wenn Android danach fragt.
3. Spätere Versionen installierst du einfach über die alte. Alle Test-APKs tragen dasselbe Zertifikat.
4. Hattest du vorher eine ältere APK mit Debug-Signatur? Dann deinstalliere sie **einmal**. Dabei gehen
   lokale Karten und Fortschritte verloren.

**Android-Fernseher (Android TV, Google TV)**

Auf dem Fernseher läuft dieselbe `mordakte.apk`. Bring sie mit einem USB-Stick und einer Dateimanager-App hinüber. Das Spiel
steht danach auf dem Startbildschirm und beginnt auf der **Großen Bühne**: Alle scannen das Quadrat und spielen am Handy.
**Ohne Handys spielen** führt zu allen anderen Spielen. Kreuz, OK und Zurück der Fernbedienung reichen dafür, ein Controller
geht auch. Halte in einem Raum **OK** gedrückt, dann kommst du zu Notizbuch und Karte, mit **Zurück** wieder in den Raum.

**iPhone und iPad**

Die IPA ist **unsigniert**. Du brauchst AltStore oder Sideloadly und eine kostenlose Apple-ID.

1. Öffne die IPA mit AltStore oder Sideloadly auf deinem Computer.
2. Signiere sie mit deiner Apple-ID und installiere sie auf dem Gerät.
3. Mit einer kostenlosen Apple-ID läuft die App nur sieben Tage. Danach musst du sie **neu signieren**.

**Web**

Die Web-Fassung läuft im Browser. Entpacke `mordakte-web.zip` auf einem statischen Webhost, im
Wurzelverzeichnis. Wo das Spiel im Web erreichbar ist, hängt davon ab, wo es veröffentlicht wurde. Frag
deinen Gastgeber nach der Adresse.

**Erzählerakte (PDF, Schlosskeller)**

Die beiden PDFs sind die Erzählerakte zum Ausdrucken (Abschnitt 5.4), für einen **Abend am Bildschirm**. Sie sind
**nur für die Person, die erzählt**, und nennen nie den Täter. Sie gelten für jede Personenzahl: Alle Figuren stehen
mit ihrer Nummer in der Reihenfolge der Besetzung, ohne Marken für einen bestimmten Abend. Bei acht Personen (ohne
den Detektiv) spielen die Figuren 1 bis 8; das steht auch auf dem Deckblatt. `erzaehlerakte.pdf` gilt für einen
Abend ohne „Dein Moment“ und nennt je Figur das Ziel aus ihrer Rolle, `erzaehlerakte-dein-moment.pdf` je Figur die
zwei Ziele aus „Dein Moment“. Zum Druckspiel gehört keine der beiden: Im Kammerspiel kennt der Erzähler die Lösung
nicht und rätselt mit. Fehlt eine der Dateien im neuesten Release, liegt sie im vorigen auf der Seite der Releases
(oben).

Das Druckspiel, das **Kammerspiel** für 6 bis 20 Personen, erstellt die App: Startseite → **PDFs zum Ausdrucken**
(Abschnitt 3; dort auch, wie du die Dateien in der Android-App, am iPhone und im Browser speicherst oder
teilst). Steckbriefe und Charakterübersicht liegen auf der Seite der Akte unter **Steckbriefe & Übersicht**. Es
gibt sie in jeder Akte.

**Fall des Tages** steht am Handy auf der Startseite, sonst im Laternenboten und an manchen Tagen auf einem Zettel am
Abreißkalender. Dahinter liegt ein kurzer Fall für
eine Person und zwei Minuten: Lies die drei Aussagen und beschuldige, wer lügt. Beim ersten Irrtum gibt es einen
Hinweis und einen zweiten Versuch. Mit **Fall weitergeben** schickst du den Fall ohne Lösung an andere. Unter **Die
letzten Tage** holst du bis zu sechs verpasste Fälle nach.

**Ideen für euren Abend** heißt ein Zettel auf der Seite jeder Akte. Dahinter stehen Vorschläge für Essen, Deko,
Kleidung, Licht und Klang, eine schnelle Fassung für alle mit wenig Zeit und ein Zeitplan ab zwei Wochen vorher. Was
erledigt ist, hakst du ab; die App merkt es sich je Akte auf diesem Gerät. Unten gibt es alles als PDF. Der Zettel
verrät nichts über den Fall.

Mit **Einladung schreiben** machst du eine Einladungskarte im Stil der Akte, vom Telegramm bis zur Fahrkarte. Trag
Zeit, Ort und Kleidung ein, dann verschickst du sie mit **Karte als Bild** oder **Als Nachricht teilen**. Am Rechner
heißt der zweite Knopf **Als Text kopieren**. Lässt du Zeit und Ort leer, bleiben auf der Karte Linien zum Ausfüllen
von Hand.

**Prüfen (optional):** Lade `SHA256SUMS.txt` in denselben Ordner und führe `sha256sum -c SHA256SUMS.txt` aus.

---

## 3. Die Detektei

Beim Start öffnet sich die **Detektei**. Beim allerersten Start fragt sie nach deinem Namen.

Die Startseite zeigt immer ein **Filmplakat**. Darunter liegt die Reihe aller Plakate, dort blätterst du weiter. Die
vier Schilder über der Reihe springen direkt zu ihrem Teil:

- **Die Geschichte**: **Die andere Hälfte** mit **Geschichte beginnen** oder **Weiterspielen**, dazu **Alle Kapitel**.
- **Krimiabende**: die zehn Akten für einen Abend. **Spielen** öffnet den Assistenten (Abschnitt 4), **Akte ansehen**
  die Seite der Akte. Beim ersten Mal heißt der Knopf am Schlosskeller **Sofort ermitteln** und führt ohne Einstellungen
  hinein, **Eigenen Abend planen** steht daneben.
- **Für zwischendurch**: **Nachteinsätze** und **Beschattungen** (Abschnitt 3.2), dazu **Die freie Altstadt**, **dein
  Büro**, die Zeitung **Der Laternenbote**, **Der Peilwagen**, **Kurbel und Klavier**, **Auf
  Sendung**, **Ohrenzeuge**, **Die Elstern**, **Blinde Passagiere**, das **Puppenhaus**, das **Rätselkabinett** und **Hotel
  Sonderbar** (Abschnitt 3.3).
- **Partyspiele**: **Die Stammrunde**, **Der Fehdehandschuh**, **Der Butler war’s!**, **Vogelfrei**, **Gesucht!**, **Maulwurf im Haus**, **Das Haus
  Unruh**, **Einbruch rückwärts**, **Der bunte Abend**, **Das Gerücht**, **Das falsche Alibi** und **Der Augenzeuge** (Abschnitt 3.3).

Zu viel Auswahl? **Was spielen wir?** führt an die **Abendkasse**. Kassandra Knips fragt, wie viele ihr seid, wie lange ihr
Zeit habt und worauf ihr Lust habt. Dann legt sie drei Eintrittskarten hin. Reißt eine an der Lochreihe ab, und das Spiel
geht los. Die Abschnitte sammeln sich in der **Keksdose**: Ein Tipp darauf führt noch einmal in dasselbe Spiel.

**Beitreten** bringt dich mit einem Raumcode in den Abend eines anderen Geräts (Abschnitt 5.3). Außerdem gibt es auf
der Startseite, am Rechner in der Leiste oben, am Handy unter den Plakaten:

- Das kleine **Kalenderblatt**: Es führt zum Abreißkalender (Abschnitt 3.3). Für heute abgerissen trägt es einen Haken.
- **Sammlung** und **Profil**.
- **PDFs zum Ausdrucken**, am Handy das Druckersymbol ganz oben. Der Knopf öffnet die **Druckmappe** des
  Schlosskellers mit dem Druckspiel, dem **Kammerspiel** für 6 bis 20 Personen. Derselbe Knopf steht unten auf der
  Seite jeder Akte. In der Druckmappe des Schlosskellers stellst du unter
  **Personen am Tisch** die Zahl ein (Rollen, Detektiv und Erzähler zusammen) und unter **Wer ermittelt?**
  **Detektiv** oder **Detektivin**. Einen Fall wählst du nicht, das Kammerspiel hat einen festen Fall. Dann tippst du
  unten auf **Druckmappe vorbereiten**. Die Tafel **Kammerspiel** bietet **Alles in einer Datei**, einen Knopf je
  Teil und unter **Rollenhefte einzeln senden** je Rolle **Senden an …**. Eine Erzählerakte gibt es dort nicht
  (Abschnitt 5.4). Dabei entsteht kein Abend.

  Die **anderen acht Akten** haben ihre Druckmappe auf der Seite der Akte. Dort gibt es kein Kammerspiel, sondern
  den Abend der App auf Papier, für 6 bis 10 Personen, im Gewölbe bis 22. Du stellst Personen und Ermittler ein,
  darunter stehen gleich die Dateien. Der **Fall-Code** bestimmt, wer es war. Die App merkt ihn sich je Akte, damit ein
  nachgedrucktes Heft zu den anderen passt. **Neuen Fall ziehen** mischt für den nächsten Abend neu, dann druckst du
  alle Teile noch einmal. Das Gewölbe hat eine feste Lösung und darum diesen Knopf nicht. Das **Spielleitungsheft**
  erklärt Vorbereitung und Ablauf und verrät die Lösung nicht.

  Jede Datei entsteht erst beim Tipp, das dauert einen Moment. Danach hängt es vom Gerät ab:
  - *Android-App:* Du tippst ein zweites Mal. **Herunterladen** öffnet den Speichern-Dialog des Systems: Ort wählen
    (meist „Downloads“), dann speichern; die App meldet „Gespeichert: …“. **Teilen** öffnet wie bisher das Teilen des
    Telefons, etwa zum Drucken oder um die Datei einer Person zu schicken.
  - *App auf iPhone und iPad:* Das Teilen-Menü öffnet sich gleich. Mit **In Dateien sichern** speicherst du die
    Datei, mit **Drucken** druckst du sie.
  - *Browser, auch Safari am iPhone:* Du tippst ein zweites Mal. **Herunterladen** legt die Datei in den
    Download-Ordner. Kann der Browser Dateien teilen, steht daneben **Teilen**.

  Der zweite Tipp gilt in der Android-App und im Browser für jede Datei, auch bei **Rollenhefte einzeln senden**.
  Details: [Druckspiel Schlosskeller](partykrimi/ANLEITUNG.md).
- **Sammlung**: Deine Karten. Dazu gehört das **Deck** (Abschnitt 8).
- **Profil**: Name, Rang, Erfahrung und deine Dienstakte. Dort stellst du auch die **Sprache** um (Deutsch oder
  English). Beim ersten Start nimmt das Spiel die Sprache des Geräts, bei anderen Sprachen Englisch.
- **Abzeichen**: rund 80 Dienstmarken aus Messing, für die lange Geschichte, Büro und Altstadt, Knobeleien, Ton und Film und
  die Spiele am Tisch. Bekommst du eine, erscheint oben kurz ein Schild. Alle stehen auf einer Seite, erreichbar über das
  Profil und die lange Geschichte. Darunter liest du, wie weit du bei den übrigen bist.

Hast du noch einen Platz in einem Online-Abend, erscheint oben ein Banner **„Zurück in Raum …“** oder
**„Zurück zum Abend …“**. Das ist der Weg zurück nach einem Abbruch (Abschnitt 10).

### 3.1 Die lange Geschichte

In der Detektei steht ein verschlossener Schrank mit der Hälfte einer Akte. Jemand hat sie zerrissen, und die andere
Hälfte steckt in acht Fällen. Ein Kapitel dauert meist 40 bis 60 Minuten. Du kannst jederzeit aufhören: Beim nächsten
Mal geht es an derselben Stelle weiter, nach einer längeren Pause mit einem kurzen Rückblick.

Beim allerersten Mal gehst du selbst hin: im Regen die Straße entlang (gedrückt halten, **D**, Pfeil nach rechts oder
**Losgehen**), öffnest vor dem Schaufenster den Brief und läutest an der Tür. **Überspringen** führt gleich ins Büro.

Auch jedes andere Kapitel beginnt damit, dass du selbst etwas tust: Du bittest das Moor höflich um deine Kutsche, wartest
drei Stunden auf den Nachtexpress, zählst sechzig kleine Hände an einer warmen Wand oder zündest im leeren Saal die Kerzen
an. Der Knopf unten sagt, was zu tun ist, am Rechner reicht dafür die Taste **E**. Wer nur zusehen will, kommt auch so an. Wenn Bewegung reduziert ist, liest
du stattdessen den Anfang.

- **Gehen:** Am Handy tippst du auf den Boden oder nimmst den Steuerkreis, am Rechner gehen auch Klick und
  Pfeiltasten. **Wohin?** öffnet den Grundriss, dort tippst du einen Raum an und dann auf **Hingehen**.
- **Am Rechner:** Reihen wie die Plakate der Detektei rollt das Mausrad, oder du ziehst sie mit gedrückter Taste. Im
  Browser stellt das Zeichen neben dem Lautsprecher auf Vollbild, im Programm geht das mit **F11**.
- **Reden und suchen:** Zeichen über Leuten und Dingen sagen, wo es etwas gibt. Manches machst du mit der Hand: Sand
  wegpinseln, Schlösser öffnen, Briefe zusammensetzen, Tonbänder abhören.
- **Notizbuch:** Alles, was du weißt, hängt an deiner **Fallwand**. Zieh einen Faden von Nadel zu Nadel, wenn zwei
  Dinge zusammen etwas Neues ergeben.
- **Zur Rede stellen:** Im Verhör stimmt immer ein Satz nicht. Tippe die Sätze an, hör zu und sieh ins Gesicht. Dann
  zieh den Beweis aus der Hand auf den falschen Satz. Danebenliegen kostet Geduld.
- **Hilfe** gibt es überall in kleinen Schritten.
- **Drei Sterne:** einer fürs Lösen, einer für wenige Fehler und Hilfen, einer für Gründlichkeit.
- Funde und Entscheidungen bleiben bei dir. In späteren Kapiteln kommen sie wieder vor.
- Zwischen den Kapiteln warten das **Nachtradio** und die **Zustellungen**: halbe Blätter aus dem Archiv, zu denen du
  den Rest und den Empfänger findest.

**Zu mehreren:** Unter **Gemeinsam ermitteln** eröffnet eine Person die Runde und gibt den Rundencode weiter. Bis zu
vier Leute spielen mit, jeder am eigenen Gerät. Was einer findet, wissen alle. Ihr könnt euch aufteilen, einander
etwas zurufen und bei Verhören dazukommen. Entscheidungen trefft ihr zusammen, und wenn ihr euch nicht einig seid,
entscheiden die Würfel.

### 3.2 Nachteinsätze und Beschattungen

**Nachteinsätze:** In jedem der zehn Häuser gibt es drei Nächte. Du schleichst hinein, erledigst deinen Auftrag und
kommst ungesehen wieder hinaus. Geduckt hört dich niemand, im Dunkeln sehen Wachen nur halb so weit, und ein Radio
oder eine geworfene Münze lockt sie fort. Erkannt? Lauf um die Ecke und versteck dich.

**Beschattungen:** Du folgst jemandem am Tag durch die Altstadt, vier bis acht Schritte zurück. An Bänken und
Litfaßsäulen tauchst du unter. Heb im richtigen Augenblick die Kamera, zwölf Bilder hast du. Am Ende hängst du sie an
die Fotowand und sagst, was wirklich dahintersteckt.

### 3.3 Für zwischendurch

**Die freie Altstadt:** Geh spazieren, red mit den Leuten und tu ihnen einen Gefallen.

**Dein Büro:** Gelöste Fälle bringen Sterne. Mit **Einrichten** stellst du dafür Möbel auf, vom Ohrensessel bis zum
Fernrohr. Ab und zu klopft jemand aus einem früheren Fall.

**Der Abreißkalender:** Ein Tipp auf das Kalenderblatt oben auf der Startseite führt an die Bürowand. Dort hängen jeden
Tag drei Zettel mit Aufgaben aus dem ganzen Spiel, jede in wenigen Minuten geschafft. Ist eine erledigt, darf das Blatt ab:
Zieh es nach unten. Auf der Rückseite wartet ein Fundstück aus dem Fundbüro, und du entscheidest, wem von drei Leuten es
gehört. Alle sammeln sich im **Fundbuch**. Verpasste Tage blättert der Kalender von selbst weiter, dabei geht nichts
verloren.

**Der Laternenbote:** Jeden Tag liegt eine neue Zeitung da, mit Kreuzworträtsel, Suchbild und Meldungen aus der
Altstadt. Im **Wochenkrimi** steht jeden Tag eine Spur mehr. Bis Samstag kannst du tippen, am Sonntag steht drin, wer
es war. In den zwei **Fortsetzungsromanen** wählst du, wessen
Leserbrief gedruckt wird: Danach richtet sich, wie es weitergeht.

**Auf Sendung:** Zwanzig Hörspiele, live im Funkhaus. Die Schauspieler lesen, und was im Manuskript rot steht, machst du
mit den Dingen auf dem Tisch: antippen, gedrückt halten oder laufen lassen. Am Computer gehen auch die Tasten 1 bis 0.
Geht etwas daneben, reagieren alle darauf. Zum Schluss fragt der Kommissar dich, wer es war. In der **Fingerübung** wird
es immer schneller. **Nebel in drei Minuten** bringt jeden Tag einen kurzen Fall, und unter **Dein eigener Fall** stellst
du selbst einen zusammen und schickst ihn Freunden. Bis zu vier Leute teilen sich einen Tisch, oder jeder spielt am
eigenen Gerät mit.

**Kurbel und Klavier:** Wien, 1928. Du sitzt im Kino am Klavier unter der Leinwand und begleitest einen Stummfilm. Vor jeder
Szene suchst du eines von drei Notenblättern aus, dann kommen die Noten auf der Rolle an. Der Film läuft so schnell, wie du
spielst. Hörst du auf, bleibt er stehen und kann durchbrennen. Nach der Vorstellung liegt am Leuchttisch ein Streifen, in
dem ein Stück fehlt: Finde die Stelle und setz das richtige Stück ein. Zwölf Abende gehören zusammen, dazu kommt jeden Tag
ein **Restefilm**.

**Der Peilwagen:** Wien, 1959. Irgendwo sendet jemand ohne Genehmigung, und du sitzt mit den Kopfhörern im Wagen. Drehe
den Rahmen, bis der Sender am leisesten ist: In dieser Richtung steht er. Ziehe dort einen Strich auf dem Stadtplan, fahre
an eine andere Ecke und peile noch einmal. Wo sich die Striche kreuzen, läutest du an und entscheidest, ob es eine Anzeige,
eine Verwarnung oder eine Genehmigung gibt. Sechzehn Nächte gehören zusammen, dazu kommen ein **Sender des Tages** und lose
Nächte, die du Freunden schicken kannst.

**Die Fuchsjagd** (im Peilwagen): Einer flieht mit dem Sender von Ecke zu Ecke und muss seine Nachricht loswerden, die
Wagen peilen ihn an. Danach fahren alle gleichzeitig, jeder höchstens zwei Ecken weit. Stellt ein Wagen sich dorthin, wo
der Fuchs hinwill, hat er ihn. Du kannst zehn Füchse jagen oder selbst der Fuchs sein: mit Flüstern, Vollgas und einem
Tonband, das die Wagen in die Irre führt. Zwei bis fünf Leute spielen es am eigenen Gerät.

**Ohrenzeuge:** Du hörst ein Tonband und siehst nur einen dunklen Raum. Jeder Schuh klingt anders: In **Poldis
Schuhregal** hörst du sie dir an, tippst einen an und dann auf die Spur, zu der er gehört. Dazu gibt es ein paar
Fragen. Mit Kopfhörern hörst du auch, ob jemand links oder rechts geht. Stimmt alles, geht das Licht an. Ist der Ton
aus, steht unter dem Raum, was gerade zu hören wäre.

**Die Elstern:** Eine sehr höfliche Bande stiehlt quer durch Europa die seltsamsten Dinge und fährt mit dem Zug davon. Du
fährst hinterher. Geh in der Stadt an drei Orte und frag die Leute dort, **wohin die Reise ging** und **wie die Person
aussah**. Für das Ziel schlägst du im **Reiseführer** nach, welche Nachbarstadt gemeint ist, das Aussehen sammelt der
**Steckbrief**. Auf der Tafel **Abfahrten** suchst du dir den Zug aus, unterwegs passiert meistens etwas. Hast du die Elster
eingeholt, gehst du **zum Zug** und suchst ihr Abteil. Klopf an, bevor du zugreifst: Hüte und Koffer kann man tauschen,
Angewohnheiten nicht. Jede Frage kostet Zeit, und wer eine Feder am Kragen trägt, gehört dazu und schwindelt. Tipp die Feder
an. Zehn Kapitel erzählen, wozu die Bande das alles braucht, dazu gibt es die **Jagd des Tages** und freie Jagden auf acht
Stufen, die du als Link weitergeben kannst.

**Blinde Passagiere:** Du bist Zahlmeister auf dem Dampfer Kormoran. Beim Abendessen sitzen Leute ohne Fahrkarte am Tisch,
und wer keine Karte hat, sagt etwas Falsches. Tippe die Gäste an und höre ihnen zu: Jeder Beruf weiß etwas anderes, der
Pianist über seine Nachbarn, die Wahrsagerin über alle. Schreib dir an die Plätze, was du glaubst, und sag **Die Fahrkarte,
bitte!**, wenn du sicher bist. Jeder Tisch ist neu ausgelost und geht ohne Raten auf. Wer erwischt wird, gesteht, warum, und
darf anheuern: Dann hilft dir das Talent dieser Person an den nächsten Abenden. Zwischen den Abenden legst du auf der
Seekarte den Kurs fest, kaufst am Kiosk ein, schälst Kartoffeln oder gehst an Land. Zu Unrecht gefragt kostet einen Anker
Geduld, sind alle weg, geht es ab in die Kombüse. Vier Routen zwischen drei und zwölf Abenden, zwölf Windstärken, dazu der
**Tisch des Tages** und einzelne Tische für zwischendurch.

**Das Puppenhaus:** Sechs Zimmer, vier Uhrzeiten, und eine Puppe lügt. Finde heraus, wer es war. Du kannst auch selbst
eine Nacht planen und sie Freunden schicken.

**Das Rätselkabinett:** In jeder Schublade liegt eine Art Aufgabe zum Anfassen. Die **Runde des Tages** hat jeden
Morgen fünf neue. Beim **Rätselturnier** spielen zwei bis sechs Leute an einem Gerät: Jede Runde öffnet ihr eine Schublade,
und alle lösen daraus eine eigene Aufgabe. **Um die Wette** geht es zu zweit bis zu acht, jeder am eigenen Handy: Alle
bekommen im selben Moment dieselbe Aufgabe. Hat jemand die Lösung, läuft für die anderen die Zeit, und wer fertig ist,
schickt ihnen eine Gans übers Bild, macht das Licht aus oder verschüttet Kaffee. Wer das nicht mag, stellt Streiche ab.

**Hotel Sonderbar:** Nachts um drei an der Rezeption. Herr Leise, der Nachtportier, kennt zu jedem Zimmer eine seltsame
Geschichte, und du fragst ihn aus. Er antwortet nur mit **Ja**, **Nein** oder **Spielt keine Rolle**. Wichtige Antworten
stehen danach im Gästebuch und bringen neue Fragen. Weißt du es, tippe auf **Ich weiß es!** Drei Sterne gibt es, wenn du
wenig fragst und keinen Wink brauchst. **In der Runde** spielt eine Person den Portier: Sie liest das Rätsel vor, sieht als
Einzige die Auflösung, und alle anderen fragen durcheinander. Das geht mit beliebig vielen Leuten, auch im Auto.

**Hotel Sonderbar mit eigenem Gerät** geht über **Jeder am eigenen Gerät** oder „Gemeinsam ermitteln“, für zwei bis zehn
Leute. Reihum stellt ihr Herrn Leise eine von drei Fragen, und alle hören die Antwort. Wer es zu wissen glaubt, klingelt und
wählt heimlich eine von vier Erklärungen: Je früher, desto mehr Punkte ist sie wert, aber danach fragst du in diesem Zimmer
nicht mehr mit. Bringt deine Frage etwas ans Licht, bekommst du auch dafür einen Punkt.

**Gesucht!** Halte dir das Handy an die Stirn. Alle anderen sehen, was darauf steht, und verraten es dir: mit Worten, mit
Händen und Füßen oder nur mit dem Gesicht, je nachdem, welche Schublade ihr zieht. Nicken heißt richtig, Kopf in den Nacken
heißt weiter. Ihr spielt mit bis zu vier Banden gegeneinander oder alle zusammen gegen eure Bestleistung. Wer einen
**Sonderauftrag** annimmt, darf zum Beispiel nur flüstern und bekommt für jeden Treffer zwei Punkte. Am Rechner setzt sich
eine Person mit dem Rücken zum Bildschirm, und die anderen drücken Pfeil nach rechts oder links. Ab zwei Leuten, nach oben
offen.

**Gesucht! mit eigenem Gerät** geht über **Jeder am eigenen Gerät** oder „Gemeinsam ermitteln“, für zwei bis zwölf Leute, im
selben Zimmer oder am Telefon. Eine Person rät und sucht die Schublade aus, alle anderen sehen das Wort auf ihrem eigenen
Schirm. Dazu bekommt jede eine heimliche **Vorschrift**: nur singen, nur Fragen stellen, reden wie in den Nachrichten. Ist das
Wort heraus, tippt jemand auf **Richtig**. Am Ende kommen die Vorschriften auf den Tisch, und wer geraten hat, gibt einen
Stern für die besten Hinweise. Jedes Wort bringt einen Punkt, der Stern zwei.

**Der Hut** steht in „Gesucht!“ gleich neben den Schubladen. Reihum schreibt jeder drei eigene Zettel: Leute, die alle
kennen, Orte, Dinge, Sätze aus dem letzten Urlaub. Fällt dir nichts ein, hilft die Zeile über dem Schreibfeld. Dann kommen
dieselben Zettel in jeder Runde wieder dran. In der ersten wird erzählt, in der zweiten sagt jeder nur ein einziges Wort, in
der dritten wird nur noch vorgemacht. Wer mag, hängt eine vierte Runde an, in der es nur Geräusche gibt. Ist der Hut leer,
bevor die Zeit um ist, nehmt ihr die übrigen Sekunden mit in die nächste Runde. Am Ende hängt neben dem Steckbrief, welcher
Zettel am schnellsten erraten war und welcher euch am längsten aufgehalten hat. Eure Zettel bleiben in einer Schublade auf
dem Gerät und lassen sich an einem anderen Abend wieder in den Hut werfen. Am schönsten zu viert oder mehr.

**Das Haus Unruh:** Anselm Unruh baut verschlossene Schränke, seine Schwester Wilhelmine schreibt nebenan das Handbuch
dazu, und miteinander reden sie seit vierzig Jahren nicht. Also müsst ihr es tun. Eine Person steht vor dem Schrank und
beschreibt, was sie sieht: Klingelzüge, Tasten, einen Papagei, eine Maus im Labyrinth. Die andere sucht im Handbuch die
Regel dazu. Keine sieht den Bildschirm der anderen, und oben läuft die Uhr. Ein Fehler macht sie schneller, zu viele
verklemmen den Schrank. So geht es los:

- **Zusammen, jeder am eigenen Gerät:** zwei bis acht Leute über einen Rundencode, im selben Zimmer oder am Telefon.
  Haben mehrere das Handbuch, hat jeder andere Seiten. Nur so gibt es die zwei Hebel und die Rohrpost. Zu viert dürft ihr,
  ab fünf müsst ihr in **zwei Mannschaften** antreten: Beide stehen vor dem gleichen Schrank, und jedes Fach, das die eine
  öffnet, macht der anderen Ärger. Wer aussucht, tippt zwei Köpfe an, um sie zu tauschen.
- **Handbuch auf einem zweiten Gerät:** ohne Verbindung und ohne Internet. Auf dem zweiten Gerät **Handbuch
  aufschlagen** und die Auflage eintippen, die der Schrank zeigt, oder den Code abfotografieren. Mit **Handbuch
  ausdrucken** gibt es dasselbe Handbuch als Heft auf Papier.
- **Allein:** Du läufst zwischen Schrank und Handbuch hin und her und merkst dir, was du gesehen hast. Dafür gibt es
  mehr Zeit.

In jedem der 24 Schränke liegt ein zerrissener Brief. Wer am Schrank stand, liest Anselms Hälfte, wer das Handbuch hatte,
Wilhelmines. Dazu gibt es frische Schränke in vier Stufen und einen **Schrank des Tages**, der für alle derselbe ist.

**Einbruch rückwärts:** Großmutter Dietrich war früher Einbrecherin. Jetzt wird sie achtzig und möchte alles
zurückbringen, ohne dass es jemand merkt. Ihr steigt also nachts ein und stellt etwas hin. In jedem Zimmer sieht jede Person
nur ihre eigene Hälfte, deshalb müsst ihr reden. Zwei bis vier Leute spielen jeder am eigenen Gerät, allein hilft dir Oma
am Funkgerät. Es gibt zwölf Nächte mit einer Geschichte, jeden Tag einen neuen Auftrag und für freie Abende das **freie
Haus** in vier Stufen. Verlieren könnt ihr nicht, nur aufwecken.

**Der bunte Abend:** Alle Partyspiele in einem Programm, für zwei bis acht Leute, jeder am eigenen Handy. Ihr trefft euch
über einen Rundencode oder QR-Code und wählt fünf, acht oder zwölf Nummern. Philomena Samt sagt jede an. Große Nummern
sind eine Runde aus **Das falsche Alibi**, **Der Augenzeuge**, **Das Gerücht**, **Gesucht!** oder **Um die Wette**, ein
Zimmer aus dem **Hotel Sonderbar** und ein Schrank aus dem **Haus Unruh**. Ab drei Leuten geht es auch an einem einzigen
Gerät: Es wandert reihum, und oben steht, wer dran ist. Dazwischen kommen kurze:

- **Wer von uns?** Eine Frage, alle tippen auf eine Person. Punkte bekommt, wer mit den meisten einer Meinung ist.
- **Das volle Glas.** Ein paar Sekunden hinsehen, dann schätzen, wie viele Knöpfe darin waren.
- **Punkt zwölf.** Der Zeiger läuft los, dann geht das Licht aus. Tippe, wenn er wieder oben steht.
- **Auf frischer Tat.** Neun dunkle Fenster. Tippe auf den Einbrecher, nicht auf die Großmutter.
- **Der Butler war’s!** Acht Klingeln hintereinander, für alle dieselben acht kleinen Aufgaben. Bei Gleichstand zählt die Zeit.
- **Gerecht geteilt.** Eine schiefe Torte und ein einziger Schnitt. Wessen Stücke am ehesten gleich groß sind, gewinnt.
- **Was fehlt?** Ein Tisch voller Sachen, der Vorhang geht zu, und danach ist etwas weg. Dreimal, mit immer mehr Sachen.
- **Das Monokel.** Ein Kreis in einem einzigen Zug. Je runder er wird, desto besser sitzt das Glas.
- **Der Applaus.** Philomena klatscht einen Takt vor, ihr klatscht ihn nach.

Die letzte Nummer zählt doppelt. Wer später kommt, macht bei der nächsten Nummer mit.

**Die Generalprobe:** Die kurzen Nummern gibt es auch für dich allein. Jeden Tag stehen sechs davon auf dem Zettel, für alle
dieselben. Im Saal sitzen nur Mäuse: Zu jeder Nummer sind es zehn, und je besser du warst, desto mehr davon klatschen. Am
Ende schreibt das Käseblatt eine Kritik. Zwölf Stammgäste kommen mit der Zeit dazu, von Tante Brösel bis zu jemandem mit
angeklebten Ohren. Daneben gibt es freie Proben und jede Nummer einzeln zum Üben. Zu finden am Plakat vom bunten Abend unter
**Allein proben**.

Mit **Hinter dem Vorhang** wird daraus eine Geschichte in zwölf Abenden: Im Theater Nadelöhr verschwindet jedes Mal etwas,
und eine Person aus dem Haus war es. Wer eine Nummer gewinnt, sieht sich hinter der Bühne um und zeigt den Fund allen oder
behält ihn für sich. Zum Schluss sagt jeder, wen er verdächtigt.

**Die Große Bühne:** Ein Fernseher, ein Laptop oder ein Tablet zeigt das Partyspiel, und alle spielen am eigenen Handy. Öffnet
dort das Spiel im Browser oder die App auf einem Android-Fernseher, tippt auf das Plakat **Große Bühne** und dann auf **Bühne aufbauen**. Alle scannen das Quadrat,
wünschen sich am Handy ein Spiel und ziehen den Vorhang auf. Elf Spiele passen auf die Bühne: Der bunte Abend, Gesucht!,
Der Butler war’s!, Hotel Sonderbar, Das falsche Alibi, Der Augenzeuge, Das Gerücht, Maulwurf im Haus, Vogelfrei, Um die Wette und Das Haus
Unruh. Oben steht nur, was alle sehen dürfen. Rollen, Wörter und Verstecke bleiben auf den Handys, und der Ton kommt vom
großen Bildschirm.

**Das Gerücht:** Stille Post mit Buntstiften, für zwei bis acht Leute. Du bekommst einen Satz und zeichnest ihn. Die nächste
Person sieht nur dein Bild und stellt auf drei Walzen ein, was es wohl zeigt. Die übernächste zeichnet, was dabei herauskam.
Am Ende lest ihr alles der Reihe nach vor, und **Der Laternenbote** druckt es als Extrablatt. Am eigenen Gerät sind alle
gleichzeitig dran. An einem Gerät wandert ein einziger Zettel durch alle Hände, dafür braucht es mindestens drei.

**Die Stammrunde:** Das Hinterzimmer, in dem alle Partyspiele zusammenlaufen. Sagt einmal, wer da ist, dann sitzen alle auch
in jedem Spiel schon am Tisch. Wer zuletzt hinten lag, sucht das nächste aus. Wer gewinnt, bekommt den **Wanderpokal**, und mit
jeder Übergabe hängt etwas Neues daran.

- Zum Pokal gehört eine Dankesrede: eine halbe Minute, drei vorgegebene Wörter. Danach klatschen alle auf den Bildschirm.
- Im **Protokollbuch** steht jeder Abend, geführt von Willibald Zwirn, Schriftführer.
- **Was wir vorhaben:** 24 Dinge, die ihr zusammen schaffen könnt. Jedes bringt etwas ins Zimmer.
- **Wer dazugehört:** Unter jedem Gesicht hängen Türschilder, zum Beispiel für die beste Spürnase. Sie wandern weiter.
- **Etwas anderes gespielt:** Auch Spiele aus dem eigenen Schrank kommen ins Buch.

**Der Fehdehandschuh:** Ein Duell zu zweit, das als Nachricht hin und her fliegt. Es hat fünf kurze Runden, eine für jeden Finger.

- Du suchst eine von zehn Waffen aus, spielst eine kurze Aufgabe und wirfst den Handschuh: als Link oder als QR-Code für jemanden,
  der danebensitzt. Eine Anmeldung braucht niemand, und jeder spielt, wann es passt.
- Wer den Link öffnet, spielt dieselbe Aufgabe. Erst danach steht da, wer besser war. Dann sucht diese Person die nächste Waffe aus.
- In einer Gruppe darf jeder denselben Handschuh aufheben. Du bekommst dann mit jedem ein eigenes Duell.
- Ist ein Link in der falschen App gelandet, kopier ihn und tippe im Spiel auf **Handschuh aufheben**.
- Allein geht es in den **Fechtclub Blauer Fleck**: Zwölf Leute sind von dir beleidigt, und du willst wissen, warum.

**Der Butler war’s!:** Eine Glocke klingelt, ein Wort erscheint, und du hast ungefähr fünf Sekunden: Tee einschenken, Haube auf
die Torte, bloß nicht lachen. Dann klingelt es im nächsten Zimmer, und es wird immer schneller.

- Du hast vier weiße Handschuhe. Geht etwas daneben, bekommt einer einen Fleck. Sind alle fleckig, ist Schluss.
- **Zwölf Abende** erzählen eine Geschichte, am Ende jedes Abends wartet eine größere Aufgabe. Dazu gibt es den **Dienst des
  Tages**, **Überstunden** ohne Ende und den **Übungsraum**.
- **Reihum** geht das Gerät nach jeder Klingel weiter, für zwei bis acht Leute. Beim **Duell** legt ihr es zwischen euch oder
  setzt euch zu zweit an eine Tastatur.
- **Großer Empfang** ist für zwei bis acht Leute am eigenen Handy: Es klingelt bei allen zugleich, und alle tun dasselbe.
  Geschafft gibt einen Punkt, am schnellsten geschafft noch einen. Wer am schnellsten war, spielt jemandem einen Streich: Dann
  steht das Haus kopf, das Licht geht aus, oder eine Katze sitzt im Weg. Wer hinten liegt, sucht das nächste Zimmer aus.
- Zu schnell? **Gemächlicher Dienst** auf der Startseite des Spiels macht alles langsamer. Beim Großen Empfang stellt ihn jeder
  für das eigene Handy ein, und verglichen wird trotzdem gerecht.

**Vogelfrei:** Eine Person ist die Elster und fährt heimlich durch Europa, alle anderen suchen sie auf derselben Karte. Für
zwei bis sechs Leute, an einem Gerät oder jeder am eigenen, und allein auf beiden Seiten.

- **Nachts** tippt die Elster auf eine Stadt an ihrer Strecke. Liegt dort etwas aus, nimmt sie es mit. Mit einer
  Nachtzugkarte kommt sie zwei Strecken weit.
- **Morgens** steht in der Zeitung, was fehlt. **Tagsüber** fährt jede Figur der Bahnpolizei eine Strecke weiter und hört, ob
  die Elster dort war und wie lange das her ist.
- Beide Seiten haben ein paar Kniffe: Verkleidung und Brieftaube, Dackel und Telegramm. Vor jeder Nacht steht fest, wie das
  Wetter wird.
- Das **Notizbuch** zeigt, in welchen Städten sie noch sein kann. Wer lieber selbst denkt, spielt ohne.
- Am Ende läuft ein Film: So war es wirklich.
- **Winterabende** erzählen in zwölf Partien eine Geschichte aus einem eingeschneiten Bahnhof, und jeden Tag gibt es ein neues
  **Brett des Tages**.

**Maulwurf im Haus:** Das große Spiel für fünf bis zwölf Leute, an einem Gerät oder jeder am eigenen. Alle erfahren
heimlich, wer sie sind: Die meisten halten zur Laterne, mindestens zwei graben für die Gegenseite. Fünf Aufträge stehen für
diese Nacht an. Wer die Lampe hat, schlägt vor, wer geht, und alle stimmen ab. Im Einsatz legt jeder heimlich eine Karte in
den Umschlag, **Sauber gearbeitet** oder **Danebengegriffen**. Wer zur Laterne hält, kann gar nicht danebengreifen.

- Glückt ein Auftrag, darf eine Person einen **Fund** ansehen und erzählt darüber, was sie will.
- Geht einer schief, gibt es eine Frage zum Vorlesen. Antworten müssen alle selbst.
- Nach drei geglückten Aufträgen dürfen die Maulwürfe noch raten, wer die **Quelle** war. Nach drei Hügeln darf der Tisch
  noch auf alle Maulwürfe zeigen. Erst danach steht fest, wem das Haus gehört.
- Drei Stufen: In der zweiten kommen **Zwillinge** und ein **Tollpatsch** dazu, in der dritten **Schatten** und
  **Einzelgänger**.

Am Ende verrät der **Nachtbericht**, wer wirklich danebengegriffen hat und was auf den Funden stand.

**Das falsche Alibi:** Ein schnelles Spiel für drei bis acht Leute, an einem Gerät oder jeder am eigenen. Alle waren am selben Ort, nur eine
Person weiß nicht, an welchem. Ihr fragt reihum, zeichnet zusammen an einem Bild und stimmt ab, wer schwindelt. Halte
deine geheime Karte gedrückt, solange du liest: Lässt du los, liegt sie wieder verdeckt. Mit **Jeder am eigenen Handy**
trefft ihr euch über einen Rundencode oder QR-Code: Dann gibt niemand ein Gerät herum, und beim Zeichnen seht ihr den
Strich der anderen entstehen. Wer später kommt, spielt ab der nächsten Runde mit.

**Der Augenzeuge:** Ein Zug fährt vorbei, in den hellen Fenstern sitzen Leute. Danach baust du ein Gesicht aus dem
Gedächtnis nach oder erkennst es unter ähnlichen wieder. Der **Bummelzug** hält an jedem Fenster, der **Nachtexpress**
fährt durch. Der **Zug des Tages** ist für alle derselbe. Zusammen spielt ihr zu zweit bis zu acht: Eine Person sieht
den Zug und beschreibt das Gesicht nach einer verrückten Regel, die anderen bauen gegen die Uhr. An einem Gerät baut ihr
gemeinsam ein Bild. Mit **Jeder am eigenen Handy** baut jede Person ihr eigenes, und danach hängen alle nebeneinander.

---

## 4. Einen Abend vorbereiten

Blättere auf der Startseite zur Akte und tippe auf **Spielen**. Der Assistent hat vier Schritte.

1. **Akte.** Die Akte vom Plakat ist schon gewählt. Du kannst hier noch wechseln.
2. **Spielweise.** Wähle zuerst, *wie* ihr spielt:
   **Solo mit Bots**, **Ein Gerät reihum** oder **Jeder am eigenen Gerät**.
3. **Einstellungen.** Die Abschnitte hängen von der Spielweise ab:
   - *Personen am Tisch*: nur bei „Ein Gerät reihum“. Du stellst die Zahl der Rollen mit dem Regler ein.
     Jede Rolle hat ein Feld für den Namen. Ohne Namen heißt jede Person wie ihre Figur.
   - *Name des Detektivs* und *Detektiv oder Detektivin*. Führt die Gästeliste der Akte (Akte → **Steckbriefe &
     Übersicht**) einen Detektiv, steht sein Name schon im Feld, reihum wie online.
   - *Rollen am Tisch* (Schlosskeller): Bei „Ein Gerät reihum“ trägst du auf Wunsch einen **Erzähler** ein. Er liest
     vor und führt weiter, ermittelt aber nicht. Bei „Jeder am eigenen Gerät“ wählst du **Dein Platz**:
     *Detektiv* (du ermittelst) oder *Erzähler* (du liest vor, ein Gast ermittelt). Die anderen Akten kennen
     keinen Erzähler-Platz; dort ermittelst du am Gastgeber-Gerät.
   - *Der Fall*: **Zufall** oder **Code eingeben**. Mit demselben fünfstelligen Fall-Code spielt ihr denselben
     Fall noch einmal.
   - *Wie spielt ihr?* (nur bei „Ein Gerät reihum“): **Am Bildschirm** oder **Zum Drucken**.
     **Zum Drucken** führt zur Druckmappe der Akte (Abschnitt 3). Das Druckspiel läuft ganz auf Papier, im
     Schlosskeller als Kammerspiel für 6 bis 20 Personen ([Druckspiel Schlosskeller](partykrimi/ANLEITUNG.md)); die App
     erstellt nur die PDFs und begleitet den Abend nicht. Wählst du **Zum Drucken**, verschwinden alle anderen
     Einstellungen: Personen und Detektiv stellst du in der Druckmappe ein. Dieselbe Druckmappe öffnet **PDFs zum
     Ausdrucken** auf der Seite der Akte.
   - *Länge des Abends* (Schlosskeller): **Kurzer Abend** oder **Langer Abend**. Der lange Abend ist ein
     Streifzug durch Schloss, Hof und Garten, mit Vorspiel am Anfang und Morgen am Ende.
   - *Einstimmung*: der Schalter **Vorgeschichte und Vorstellung**. Er ist anfangs an. Dann liest der Erzähler vor dem Auftakt eine kurze Vorgeschichte und stellt
     jede Figur vor (Abschnitt 6). Darunter steht, wie lange das dauert: etwa 7 Minuten bis 8 Rollen, 9 Minuten bis
     14 Rollen, 11 Minuten bei mehr.
   - *Dein Moment* (Schlosskeller): der Schalter **Heimliche Züge in jeder Runde**. Er ist anfangs an. Dann zieht
     jede Rolle in jeder Runde geheim einen Zug (Abschnitt 6). Ist er aus, spielt ihr die Gruppenwahl wie bisher.
   - *Rundendauer*: 20, 30, 45 oder 60 Minuten. Im Schlosskeller sind es beim kurzen Abend 10, 15 oder 20 Minuten,
     beim langen 20, 25, 30 oder 40. Das ist die Gesprächsuhr am Tisch. Bei „Solo mit Bots“ entfällt sie.
   - *Zeitschätzung* (Schlosskeller, nicht solo): Unter der Rundendauer steht **Ganzer Abend: ca. … Min.**,
     neben jeder Länge des Abends ebenso. Ist die Einstimmung an, rechnet die Schätzung sie mit. Beispiel: kurzer
     Abend mit 15 Minuten und 12 Rollen, ohne Einstimmung ca. 100 Minuten, mit Einstimmung ca. 110.
   - *Erzählerstimme*: Sie liest die festen Texte vor und ist anfangs aus, bei „Solo mit Bots“ anfangs an.
     Mit *Stimme probieren* hörst du sie kurz und stellst die Lautstärke ein, bevor es losgeht. In den Runden sagt
     sie an, wenn noch fünf Minuten bleiben, wenn die letzte läuft und wenn die Zeit um ist. Erzählt sie von
     Donner, Telefon oder einer zufallenden Tür, hört ihr das Geräusch an dieser Stelle.
     Solo sprechen auch die Verdächtigen ihre Aussagen, im Schlosskeller ihre Antworten auf deine Fragen, und in
     den Gesprächen auf der Karte wechseln sich Erzähler und Figur ab. Fehlt zu einem Text die Aufnahme, liest die deutsche Stimme des Geräts. Gibt es
     auch die nicht, bleibt der Text auf dem Bildschirm.
4. **Start.** Eine Zusammenfassung zeigt Akte, Spielweise, Personen und Rundendauer, im Schlosskeller auch Länge,
   Einstimmung und „Dein Moment“. Darunter siehst du dein **Deck** für diesen Abend. Mit **Deck ändern** passt du
   es an. Dann tippst du auf **Abend beginnen** (bei „Jeder am eigenen Gerät“ auf **Raum öffnen**).
   Bei **Zum Drucken** zeigt die Zusammenfassung nur Akte und Spielweise, und der Knopf **Zur Druckmappe** öffnet
   die Druckmappe der Akte; es beginnt kein Abend.

Bei einem Abend am eigenen Gerät legst du die Zahl der Rollen erst in der Lobby fest.

---

## 5. Die drei Spielweisen

### 5.1 Solo mit Bots

Du ermittelst allein. Bots spielen alle Gäste.

- Du spielst den ganzen Abend zu Fuß. Zuerst sagst du allen **Hallo**: Wer dich sieht, winkt dir zu und stellt
  sich vor. In jeder Runde gehst du dorthin, wo Leute zusammenstehen, und **hörst zu**. Ein goldenes Zeichen heißt:
  Hier geht es um die Nacht. Hast du alle goldenen gehört, beginnt die Ermittlung. Die kleinen Zeichen sind
  Geplauder, das kannst du auch lassen.
- Bei der **Anklage** treten die vier Verdächtigen vor, und du gehst zu der Person, die es war.
- Lieber lesen statt laufen? **Nacheinander anhören** (Taste L) zeigt dieselben Texte Seite für Seite. Mit
  Bildschirmleser ist das von Anfang an so.
- Die Dossiers der Bot-Rollen bleiben **verschlossen**. Du hörst in jeder Runde ihre öffentlichen Aussagen
  als Sprechblasen. Behauptungen können falsch sein. Die Sprechblasen bleiben im **Notizbuch**.
- Die Bots wählen in der Gruppenwahl verdeckt. Sie arbeiten mit einer Wahrscheinlichkeit von 70 Prozent mit
  dir zusammen. Nur die Täterrolle kann mit ihrer Wahl sabotieren. Stimmen und Qualität der Hinweise bleiben
  geheim.
- Mit **„Dein Moment“** (Schlosskeller) gibt es keine Gruppenwahl. Die Bots ziehen ihren Moment selbst, jede
  Figur auf ihre Art: Pawel hilft fast immer, Can lenkt gern ab. Zu den Folgen raunen bis zu drei von ihnen einen
  kurzen Satz.
- Die **Einstimmung** liest die App: Der Text steht auf dem Bildschirm, mit Erzählerstimme liest sie ihn vor. Auf
  der Karte jeder vorgestellten Figur steht **„Die App spielt …“**. Eine Erzählerakte gibt es solo nicht.
- Bots halten keine Karten. Dein Deck liegt als Hilfe auf dem Tisch.
- Das Gerät legt den Abend nach jedem Schritt ab. Lädst du die Seite neu oder schließt du die App, steht in der
  Detektei **Abend fortsetzen**.

### 5.2 Ein Gerät reihum

Ein Gerät geht am Tisch von Hand zu Hand. **Geheimes ist nur in der verdeckten Ansicht sichtbar.**
Diese Ansicht ist ein Schutz gegen Mitlesen, keine technische Sperre. Alle anderen schauen weg.

1. Jemand **außer der ermittelnden Person** richtet den Abend ein. Die ermittelnde Person schaut weg.
2. **Rollen lesen.** Das Gerät geht reihum.
   - Tippe auf die Zeile der Person, die gerade dran ist.
   - Die Person tippt auf **„Ich bin …, zeig her“** und liest ihr Dossier. Es hat die Teile
     *Wer ich bin*, *Was ich weiß*, *Was ich verberge*, *Mein Ziel heute Nacht*, *Meine Pflichtgespräche* und
     *Meine Rundenwahl*. Mit „Dein Moment“ stehen statt der Rundenwahl **Deine Ziele** (zwei Sterne) und eine
     kurze Erklärung zu „Dein Moment“.
   - Mit **„Fertig, Bildschirm zudecken“** wird der Bildschirm wieder verdeckt.
   - Mit Erzähler am Tisch (Schlosskeller) steht in der Liste auch die **Erzählerakte**. Das Gerät geht an den
     Erzähler, er tippt auf **„Ich bin …, zeig her“** und liest sie allein (Abschnitt 5.4).
   - Haben alle ihre Rolle gesehen, tippst du auf **„Alle kennen ihre Rolle“**.
   - Mit Erzähler am Tisch liegen die Erzähltexte im **Erzählerpult** zugedeckt. Das Gerät geht an den Erzähler.
     Er tippt auf **„Ich bin …, zeig her“**, liest vor und deckt mit **„Gelesen, zudecken“** wieder zu. Ab dem Finale
     lesen alle mit. Am offenen Pult liegt auch der Knopf **Erzählerakte**.
   - Bequemer ist **„Am eigenen Handy lesen“** am Pult (mit Internet): Das Gerät zeigt Code und QR-Code, der
     Erzähler tritt wie ein Gast bei (Detektei → **Beitreten**). Sein Handy zeigt die Texte und sein
     Erzählerpaket, und er tippt dort auf **Weiter**. Das Gerät am Tisch zeigt nur noch „… liest vor“, mit dem
     Namen, mit dem das Handy beitrat. Den Platz hält dieses eine Handy: Ein anderes kommt mit dem Code nicht
     mehr hinein. Ist sein Handy weg oder tippt ihr auf **„Wieder am Pult lesen“**, liegt der Text wieder im
     Pult; **„Am eigenen Handy lesen“** zeigt dann einen neuen Code.
3. **Gruppenwahl.** Jede Person wählt geheim zwischen zwei Handlungen. Die Liste zeigt nur, *wer* schon
   gewählt hat. Eine Stimmenzahl steht nie auf dem Bildschirm.
   **Mit „Dein Moment“** gibt es keine Gruppenwahl. Stattdessen zieht jede Person in den Gesprächen geheim ihren
   Zug. Die Liste **Dein Moment** zeigt je Person nur *offen* oder *fertig*. Tippe auf die Zeile der Person und gib
   ihr das Gerät. Sie tippt auf **„Ich bin …, zeig her“**, wählt ihren Zug und tippt auf **„Das ist mein Zug“**.
   Erst wenn alle gezogen haben, geht es weiter.
4. **Würfeln.** Das Gerät geht an den angezeigten **Würfelpaten**. Er wechselt nach jedem Wurf.
5. Alles andere sehen alle zusammen: Karte, Funde, Sprechblasen, Resümee, Finale.

Mit „Dein Moment“ sieht nur der Erzähler, wer was gezogen hat: am offenen Pult oder am Erzähler-Handy, als Tafel
**Züge dieser Runde**. Sie ist nie zum Vorlesen da. Geht das Gerät an eine Person, schließt sich das Pult.

Fällt jemand vor dem Start aus, stell die Personenzahl neu ein. Die fehlenden Rollen bleiben als Figuren im
Spiel. Nach dem Start lässt sich die Besetzung nicht mehr ändern. Auch dieser Abend liegt nach jedem Schritt auf
dem Gerät und lässt sich mit **Abend fortsetzen** wieder aufnehmen.

### 5.3 Jeder am eigenen Gerät

Jede Person spielt mit dem eigenen Handy. Ein Gerät, das **Gastgeber-Gerät**, führt den Abend. Es gibt drei
Arten von Plätzen:

- **Detektiv**: ermittelt, befragt, wählt die Spuren und klagt an. Nur dieses Gerät hat Detektivkarte und Klasse.
- **Erzähler** (nur Schlosskeller): liest die Texte vor und tippt auf **Weiter**. Er sieht sein Erzählerpaket mit
  Tischgesprächen, Befragungen samt Antwort und dem Wissen ungespielter Gäste, aber nie ein Dossier. Dazu hat er
  die **Erzählerakte** (Abschnitt 5.4) und mit „Dein Moment“ die Tafel **Züge dieser Runde**.
- **Rolle**: spielt eine Figur mit eigenem Dossier.

Der Gastgeber sitzt als Detektiv oder als Erzähler am Tisch. **„Wer macht was?“** (im Assistenten, in der Lobby
und in der Leiste des Abends) zeigt für jeden Platz die Aufgabe in jedem Abschnitt; in den Akten ohne
Erzähler-Platz fehlt der Erzähler dort.

**Was du dafür brauchst:** Internet auf allen Geräten, dieselbe App-Version und eine gemeinsame Akte.
Du brauchst **keinen eigenen Server**. Der Abend läuft über ein Relais (Abschnitt „Technik“ unten).

**Als Gastgeber**

1. Startseite → Plakat der Akte → **Spielen** → **Jeder am eigenen Gerät**.
2. Stelle Detektiv, Fall, Rundendauer und Erzählerstimme ein. Prüfe dein Deck.
3. Tippe auf **Raum öffnen**. Dein Gerät verbindet sich jetzt mit dem Relais.
4. In der **Lobby** siehst du:
   - den **Raumcode** mit sechs Zeichen (zum Beispiel `ABC-DEF`) und einen **QR-Code**,
   - **Code kopieren**, in der Web-Fassung auch **Link kopieren**,
   - die Liste **Am Tisch** mit dem Zustand jedes Gastes (*Bereit*, *Nicht bereit*, *Getrennt*). Tippe auf einen
     Platz, um ihm den **Detektiv-** oder **Erzähler-Platz** zu geben oder ihm eine **Figur** zuzuteilen (sonst
     lost der Start). Gäste können sich eine Figur wünschen; der Wunsch steht unter ihrem Namen. Ohne Detektiv
     startet kein Abend, und du brauchst selbst einen Platz. Gibst du einem Gast den Detektiv-Platz, liest du vor,
     solange der Erzähler-Platz frei ist. In Akten ohne Erzähler-Platz ermittelst immer du.
   - die **Rollen**: Mit **Weniger Rollen** und **Mehr Rollen** legst du die Zahl fest. Sie ist mindestens so
     groß wie die Zahl der Gäste und höchstens so groß wie die Zahl, die die Akte kennt. **Bots übernehmen
     die freien Rollen.** Die Zahl liegt im Raum; mit ihr startet der Abend, und alle sehen sie.
   - die **Gästeliste** dieses Geräts (Akte → **Steckbriefe & Übersicht**): Ihre Personenzahl ist die erste
     Rollenzahl. Tritt ein Gast mit einem Namen der Liste bei, bekommt er seine Figur; führt die Liste ihn als
     Detektiv und ist der Platz frei, bekommt er den Detektiv-Platz. Das geschieht je Gast einmal, danach gilt,
     was du änderst. **Figuren aus der Gästeliste** teilt erneut zu. Fällt eine Figur der Liste bei der
     eingestellten Rollenzahl weg, nennt ein Hinweis sie und ihren Gast.
5. Sind alle Gäste online und bereit, steht dort **„Alle sind bereit.“** Tippe auf **Abend starten**.
6. Als Detektiv führst du den Abend wie ein Solo-Abend. Als Erzähler zeigt dein Gerät das **Erzählerpult**:
   den Text zum Vorlesen, wen der Detektiv befragt, dein Erzählerpaket und in der Ermittlung eine
   **Zuschauerkarte**. Du tippst auf **Weiter**, sobald der Abschnitt fertig ist. Führt ein Gast als Erzähler
   weiter, steht das neben **Weiter**. In der Rollenphase und bei der Gruppenwahl zeigt dir das Gerät, wer
   schon gelesen oder gewählt hat. Mit „Dein Moment“ zeigt es in den Gesprächen, wer seinen Zug noch nicht
   gezogen hat. Weiter geht es erst, wenn alle gezogen haben. Wer leitet, kann vorher den **Letzten Aufruf**
   geben: Nach 60 Sekunden geht es weiter, und wer dann noch nicht gezogen hat, wartet diese Runde ab.
   Oben steht eine schmale Leiste mit dem Raumcode und der Zahl der Gäste.
   Das Menü dort zeigt den Tisch und bietet **Abend beenden** (für alle).
7. **Fällt der Gast-Detektiv aus**, steht unter der Leiste, dass er getrennt ist. Kommt er nicht zurück, tippe auf
   **Detektiv-Sitz weitergeben** und wähle, wer weiter ermittelt: du selbst (**Ich ermittle selbst**) oder ein
   verbundener Gast ohne Figur (bei mehr Gästen als Rollen). Wer eine Figur spielt, behält sie und übernimmt nie
   den Sitz. Die beiden tauschen die Plätze: Kommt der alte Detektiv zurück, liest er vor, wenn du selbst
   übernommen hast, sonst schaut er ohne Figur zu. Die Klasse bleibt beim Sitz. Wessen Platz wechselt, liest es
   als Meldung auf dem eigenen Gerät.
8. **Legt ein Gast sein Gerät weg**, wartet der Tisch nicht ewig. Fehlt eine Weile nur noch sein Wurf, seine Stimme
   oder seine Rollenkarte, erscheint bei dir ein Knopf: **Für … würfeln**, **Ohne … weiter** oder, wenn mehrere
   fehlen, **Nicht länger warten**. Die App würfelt oder stimmt dann für ihn wie für einen Bot. Danach spielt er
   ganz normal weiter mit.

**Als Gast**

1. Detektei → **Beitreten**.
2. Gib den **Raumcode** ein. Groß- und Kleinschreibung, Leerzeichen und Bindestrich sind egal. Spielt der Gastgeber
   in der Web-Fassung, kannst du auch den **QR-Code scannen**. Er öffnet die Web-Fassung mit eingetragenem Code.
   Spielt er in der Android- oder iOS-App, enthält der QR-Code nur den Code. Tippe ihn dann bei **Beitreten** ein.
3. Gib deinen Namen ein und tippe auf **Beitreten**.
4. Tippe auf **Bereit**. Mit **Doch nicht bereit** nimmst du es zurück.
5. Nach dem Start liest du **Deine Rolle** (das Dossier). Tippe danach auf **Gelesen**. Nur du siehst es.
   Hast du den Detektiv-Platz, siehst du statt eines Dossiers deine **Detektivkarte**. Du befragst, wählst die
   Spuren auf deiner Karte und klagst an, alles am eigenen Handy. Später öffnet **Detektivkarte** unten auf der
   Seite sie wieder. Hast du den Erzähler-Platz, liest du vor und tippst auf **Weiter**. Fällt dein Handy als
   Erzähler aus, liest nach zwei Minuten der Gastgeber.
6. Pro Runde siehst du **deine Gespräche** mit Thema, Ziel und Eröffnung. Dazu kommt **Deine Wahl in dieser
   Runde**: Tippe eine Karte an und dann auf **Wahl abgeben**. Niemand sieht, was du wählst.
   Mit „Dein Moment“ pulsiert stattdessen der Knopf **Dein Moment**. Wähle deinen Zug und tippe auf **„Das ist
   mein Zug“**. Bis zu den Folgen kannst du ihn ändern. Dort stehen auch deine zwei Sterne und was du aus der
   Runde davor erfahren hast.
7. Du verfolgst die Ermittlung auf deinem Gerät: Würfel, Würfelprotokoll, Funde, Resümee, Anklage, Auflösung.
   Wenn du Würfelpate bist, tippst du auf **Würfeln**.
8. Am Ende tippst du auf **Belohnung ansehen**.

**Überzählige Geräte.** Gibt es mehr Gäste als Rollen, werden die übrigen Geräte **Assistenz**. Sie haben keine
eigene Rolle und keine Stimme. Sie verfolgen den öffentlichen Verlauf mit.

**Technik, kurz**

- Das Relais ist ein **Supabase-Realtime-Projekt**. Es gilt der **kostenlose Plan** mit seinen Grenzen. Er ist
  für Abende im Freundeskreis gedacht, nicht für große Veranstaltungen.
- Das Relais leitet nur Pakete weiter. Das **Gastgeber-Gerät entscheidet**. Der Verlauf liegt auf dem Gastgeber-Gerät.
- Die privaten Ansichten und alle Befehle laufen **Ende-zu-Ende-verschlüsselt** (X25519 und ChaCha20-Poly1305).
  Das Relais sieht nur verschlüsselte Pakete. Offen sind nur Raumcode, Akte, freie Plätze und öffentliche Schlüssel.
- Der Raumcode ist an den Schlüssel des Gastgebers gebunden. So kann sich niemand im Relais als Gastgeber ausgeben.
- **Das Gastgeber-Gerät muss im Vordergrund bleiben.** Lass den Bildschirm an. Geht die App in den Hintergrund,
  sehen die Gäste **„Gastgeber getrennt, Abend pausiert“**. Der Abend geht weiter, sobald du zurück bist.
- **Alle Geräte brauchen dieselbe App-Version.** Seit „Dein Moment“ gilt eine neue Fassung des Online-Protokolls.
  Ältere Apps kommen nicht in den Raum („Diese App-Version passt nicht zum Raum“).

### 5.4 Einstimmung und Erzählerakte

Die Einstimmung gibt es in jeder Akte, die Erzählerakte nur im Schlosskeller.

**Wer die Einstimmung liest.** Vorgeschichte und Vorstellung liest, wer auch sonst vorliest.

- *Solo:* die App. Der Text steht auf dem Bildschirm; mit Erzählerstimme liest sie ihn vor.
- *Reihum mit Erzähler:* der Erzähler, aus dem Erzählerpult oder am eigenen Handy. Das Pult bleibt über die ganze
  Einstimmung offen. Das Gerät am Tisch zeigt allen die Karte der vorgestellten Figur.
- *Reihum ohne Erzähler:* jemand am Tisch liest den Text vom Bildschirm vor, oder die Erzählerstimme.
- *Jeder am eigenen Gerät:* der Erzähler-Sitz. Ist er frei oder getrennt, liest, wer sonst vorliest (Abschnitt
  5.3). Nur das Gerät, das vorliest, zeigt den Text. Alle anderen sehen das Kapitel und die Karte der Figur.
  Wer gerade vorgestellt wird, liest auf dem eigenen Gerät **„Du bist dran“**. **Weiter** und **… überspringen**
  tippt nur, wer leitet; auf dem Gastgeber-Gerät steht sonst, wer durch die Einstimmung führt.

**Die Erzählerakte** ist das Heft des Erzählers: Hintergründe aller Figuren und ihr Beziehungsnetz. Sie zeigt
alles außer dem Täter und ist in jedem Fall gleich.

- Reiter **Figuren**: erst die Figuren am Tisch, dann die ohne Spieler, dazu Herr Schneider und der Detektiv. Je
  Figur stehen Hintergrund, Bindungen, das Verhältnis zu Herrn Schneider, Motiv, Geheimnis, Nebendelikt,
  Loyalität, Ziele und Tipps für die Stimme. Mit „Dein Moment“ sind die Ziele die zwei Sterne, sonst das Ziel aus
  dem Dossier.
- Reiter **Netz**: ein Ring mit Herrn Schneider in der Mitte. Durchgezogene Linien kennt der ganze Tisch,
  gestrichelte nur du. Tippe auf eine Figur, dann treten ihre Bindungen hervor.

Wo sie liegt:

- *Reihum mit Erzähler:* in der Rollenphase als eigener Eintrag und am offenen Erzählerpult (Knopf
  **Erzählerakte**), beide verdeckt wie ein Dossier.
- *Erzähler-Handy* (reihum mit **„Am eigenen Handy lesen“**): Knopf **Erzählerakte** am Handy.
- *Jeder am eigenen Gerät:* Knopf **Erzählerakte** auf dem Erzähler-Sitz, beim Gast wie beim Gastgeber. Die Akte
  kommt aus dem eigenen Gerät und wird nie übertragen.
- **Nie** solo, nie für den Detektiv, eine Rolle oder die Assistenz. Ab dem Finale schließt sie sich.

**Als PDF.** In der offenen Erzählerakte steht unten neben **Schließen** der Knopf **Als PDF** (nur dort, nicht am
Eintrag, nicht am Pult). Er liefert `erzaehlerakte.pdf` in der Fassung, die du gerade siehst: mit „Dein Moment“ die
zwei Sterne je Figur, sonst die Ziele aus dem Dossier. Dazu kommt die Personenzahl des Abends; die Figuren am Tisch
stehen zuerst. Ein Fall-Code steht nicht darin. In der App auf dem iPhone öffnet sich gleich das Teilen-Menü. In der
Android-App und im Browser (auch Safari am iPhone) tippst du ein zweites Mal: **Herunterladen** oder **Teilen** (wie
in Abschnitt 3). Schließt sich die Akte
(Finale, Sitz gewechselt), entsteht keine Datei mehr. Die Datei bleibt auf dem Gerät, auf dem du tippst; am besten
tippt der Erzähler am eigenen Handy.

Gedruckt gibt es sie außerdem am Release für jede Personenzahl (Abschnitt 2). Die Druckmappe bietet sie nicht an:
Sie gehört zum Abend am Bildschirm. Im Druckspiel, dem Kammerspiel, kennt der Erzähler die Lösung nicht und soll
auch die Geheimnisse nicht vorab kennen. Mehr dazu in [Druckspiel Schlosskeller](partykrimi/ANLEITUNG.md).

---

## 6. Der Ablauf eines Abends

Die Abschnitte kommen in dieser Reihenfolge: **Rollen → Einstimmung → Vorspiel → Intro → drei Runden →
Anklage → Finale → Auflösung → Ende → Belohnung.** Die Einstimmung gibt es in jeder Akte,
mit dem Schalter „Vorgeschichte und Vorstellung“, das Vorspiel nur im langen Abend.

**Hinweise für Neulinge.** Beim ersten Abend liegt an den wichtigen Stellen ein kleiner Zettel. Er erklärt, was dort zum
ersten Mal vorkommt: Gespräche, Fragen, Entscheidung auf der Karte, Würfel, Gruppenwahl, Resümee und Anklage. Er
hält nichts auf. **Verstanden** räumt ihn weg, sonst verschwindet er mit dem Abschnitt. Nach dem ersten Abend
kommen keine Zettel mehr. Spielen neue Leute mit, schaltest du sie beim Einrichten unter **Zum ersten Mal
dabei?** wieder ein.

Wer am eigenen Handy mitspielt, bekommt eigene Zettel: zur Rolle, zu den Gesprächen, zur Spurensuche, zur Gruppenwahl
und zur Anklage. Wer ermittelt oder vorliest, findet dort andere als die übrigen Gäste. Vor der Anklage steht auf jedem
Handy noch einmal, was bisher gefunden wurde.

**Einstimmung.** Sie kommt nach dem Rollenlesen, vor allem anderen.

- **Vorgeschichte:** sieben kurze Teile, zusammen etwa fünf Minuten. Im Schlosskeller erzählen sie vom Schloss, von
  Herrn Schneider, wie die Clique entstand und wie es zu diesem Abend kam. Alles spielt *vor* dem Abend und verrät nichts über den
  Fall. Oben steht der Kapitelzähler, etwa „Vorgeschichte · 3 von 7“, mit einem Titel. Der Titel wird nicht
  vorgelesen.
- **Vorstellung:** Danach stellt der Erzähler jede Figur am Tisch vor, in der Reihenfolge der Rollen. Wer genannt
  wird, steht kurz auf; das sagt der Vorlesetext selbst. Die Karte auf dem Bildschirm zeigt Porträt, Name, Rolle,
  einen typischen Satz und **„gespielt von …“** (reihum nur mit eingetragenem Namen). Dann kommt ein Satz für alle
  Gäste ohne Spieler, zuletzt der Detektiv.
- **Vorgeschichte überspringen** und **Vorstellung überspringen** springen ans Ende des laufenden Teils. Danach
  geht es mit **Weiter** zum Intro, im langen Abend mit **Weiter zum Vorspiel**.

**Vorspiel** (nur langer Abend). Um 18 Uhr kommt die Clique an, mit einem Rundgang durch das Schloss.

**Intro.** Der Erzähler stellt Ort, Abend und Figuren vor. Im Schlosskeller enthält das Intro drei kurze
Rückblicke auf Rollen (Sibel, Olli und Hana). Frag die Personen vorher, ob das für sie in Ordnung ist.

### Eine Runde

Jede Runde hat fünf Schritte. Mit „Dein Moment“ läuft sie etwas anders (nächster Abschnitt).

1. **Rundenstart und Gespräche.** Der Erzähler spricht den Start. Die Gesprächsuhr am Tisch zeigt die gewählte
   Rundendauer. Sie ist nur eine Hilfe und schaltet nichts weiter. Jede Person führt ihre
   **Pflichtgespräche**. Wer mit wem spricht, steht im Dossier und auf dem Bildschirm.
   Die Gespräche führt ihr selbst, am Tisch oder in einem Sprach- oder Videochat eurer Wahl. Die App hat
   keinen eigenen Chat. Bei „Solo mit Bots“ hörst du die Gespräche als Sprechblasen.
2. **Ermittlung auf der Karte.** Der Detektiv trifft pro Runde **drei Entscheidungen**, insgesamt neun.
3. **Gruppenwahl.** Jede Rolle wählt geheim. Der Detektiv wählt nicht mit.
4. **Bonus-Hinweis.** Die Runde flüstert dem Detektiv etwas zu. Ob der Hinweis stimmt, sagt niemand.
5. **Zwischenresümee.** Es zeigt das Gruppenergebnis, den Stand der Verdächtigen und die Lage. Wer selbst kombiniert
   (siehe **Der Ermittlungsbogen**), bekommt nur das Gruppenergebnis.

### Eine Entscheidung treffen

- Wähle ein Ziel auf der Karte (Person, Gegenstand oder Ort) oder **Aus einer Liste wählen**.
- Steuern: Joystick, Pfeiltasten oder WASD. Handeln: Knopf unten rechts oder Leertaste.
- Dein Tipp ist erst ein Vorschlag. **Die Entscheidung gilt erst mit „Ja, so machen wir es“.** Danach gibt es
  keinen zweiten Versuch.
- Danach **läuft die Figur sichtbar zum Ziel** und führt die Handlung aus. **Szene abkürzen** verkürzt nur die
  Darstellung, nie die Regeln.
- **Befragungen sind würfelfrei, ihr fragt selbst.** Triff den richtigen Ton, achte aufs Gesicht, halte ein
  Schweigen aus. Sitzt jeder Ton, spart das **3 Nachtminuten**. Wer stolpert oder überspringt, verliert nichts: Die
  Aussage ist immer dieselbe.
- Beim Suchen würfelst du den **Würfel**. Vorher zeigt die App die
  **Chancen**: Lupe (Erfolg), Glühbirne (Teilerfolg), Gespenst (Pech). Bei „reihum“ geht das Gerät dafür an den
  Würfelpaten.
- **Gründlich suchen** gibt +2 auf den Wurf und kostet 2 Nachtminuten mehr. Eine **Marke** gibt
  +1. Insgesamt gilt höchstens +2; eine Werkzeugkarte verbraucht am Deckel keine Ladung.
- **Erfolg** gewinnt 7 Nachtminuten. **Pech** bringt eine Marke. Danach entscheidet der Tisch offen:
  **Nochmal** oder **Umweg**, je 3 Nachtminuten. Beides bleibt bei derselben Quelle. Der dritte Anlauf gelingt
  mindestens teilweise (**Pech-Garantie**).
- Jede Runde hat **45 Nachtminuten**. Das ist Spielzeit und unabhängig von der Gesprächsuhr.
- Danach erscheint der Fund unter **Was du findest**. Das **Notizbuch** hält alle Funde und das Würfelprotokoll.

Der Würfel steuert nur, *wie schnell* du an einen Fund kommst und wie viel Nachtzeit das kostet. Er ändert nie
einen Fakt, nie die Punkte und nie, ob der Fall lösbar ist.

### Der Ermittlungsbogen

Der **Ermittlungsbogen** liegt im Notizbuch, im Zwischenresümee und bei der Anklage bereit, wie sein Vorbild auf
Papier: oben die vier Verdächtigen, darunter je Art von Fund eine Zeile und die Regel, wer ausscheidet. Ein Tipp auf einen
Namen streicht die Person durch, ein zweiter nimmt sie wieder auf. Der Bogen sagt nie, ob ihr richtig liegt, und zählt
nicht für die Wertung.

Beim Einrichten wählt ihr unter **Wer zieht die Schlüsse?**:

- **Das Resümee hilft** (Vorgabe): Nach jeder Runde steht im Resümee, wer noch verdächtig ist. Die Kreuze auf dem
  Bogen setzt die App aus euren Funden.
- **Wir kombinieren selbst:** Das Resümee nennt niemanden, und der Bogen beginnt leer. Ihr kreuzt selbst an, was zu wem
  passt. Das ist die schwerere Spielweise für alle, die gern knobeln.

Im Online-Abend liegt der Bogen auf dem Gerät, das ermittelt. Beim Spiel auf Papier ist er immer dabei.

### Erkunden (Abstecher)

Zwischen den Entscheidungen kannst du **freiwillig erkunden**. Das ist ein kurzer Blick in eine Ecke der Akte.

- Es kostet Nachtminuten (7, bei Pech 3 mehr) und geht nur, wenn danach noch genug Zeit für die offenen
  Entscheidungen bleibt.
- Es bringt Stimmung und einen **Nebenfund**, aber **nie einen Hinweis zum Fall**. Es ist auf allen
  Täter-Pfaden gleich.
- Bei Erfolg oder Teilerfolg findest du die **Karte** dieses Ortes. Du bekommst sie in der Belohnung am Abendende
  (Abschnitt 7).
- Mit einer **Abstecher-Karte** kostet der Gang keine Nachtminuten.

### Eine Runde mit „Dein Moment“ (Schlosskeller)

Mit „Dein Moment“ gibt es **keine Gruppenwahl**. Stattdessen zieht jede besetzte Rolle in jeder Runde geheim
einen Zug, Mensch wie Bot. Detektiv, Erzähler und Assistenz ziehen nicht. Der Fall-Code legt Täter und Wahrheit
fest. Die Züge ändern Würfel, Zeit, Gerüchte und Stimmung, nie die Wahrheit. Jeder Fall bleibt lösbar.

Die Runde läuft so:

1. **Gespräche und Dein Moment.** Während der Gespräche zieht jede Rolle ihren Zug (Abschnitt 5). Im langen
   Abend muss der Moment vor der ersten Entscheidung der Runde stehen.
2. **Die Folgen.** Zu Beginn der Ermittlung liest der Erzähler vor, was der Moment bewirkt hat: wer ausgepackt
   und wer abgelenkt hat, welche Gerüchte umgehen, wie sich die Leisten bewegen und welche Ereignisse kommen.
   Solo raunen dazu bis zu drei Bots. **Zur Ermittlung** legt das Blatt weg.
3. **Ermittlung** mit drei Entscheidungen, jetzt mit Tischwerten (unten).
4. **Flüstern** statt Bonus-Hinweis (unten).
5. **Zwischenresümee** mit den Leisten, den Ereignissen der Runde und unter **Jetzt sichtbar** den Funden, die
   bis jetzt gewartet haben. Ein Gruppenergebnis gibt es nicht.

**Die sechs Züge.** Jede Kachel zeigt ihre Wirkung in drei Stichpunkten.

| Zug | Ziel | Wirkung | Wer es erfährt |
| --- | --- | --- | --- |
| **Zeigen** | eine andere Figur | +1 Tischstimme auf jede Option dieser Runde, bei der die Figur vorkommt; der Spuk wächst | alle hören ein Gerücht über die Figur, ohne Quelle |
| **Decken** | eine Figur oder du selbst | −1 Tischstimme auf jede Option, bei der die Figur vorkommt | die Figur liest nur „Jemand hält zu dir“; gelingt dort eine Suche, kannst du auffliegen |
| **Helfen** | – | +3 Nachtminuten, zusammen höchstens +9 je Runde; der Zusammenhalt wächst | niemand bis zur Auflösung |
| **Auspacken** | – | dein Geheimnis kommt zu den Funden; der Zusammenhalt wächst doppelt; nur einmal am Abend | alle, mit deinem Namen |
| **Ablenken** | – | −4 Nachtminuten, zusammen höchstens −8 je Runde; der Spuk wächst doppelt, der Zusammenhalt sinkt | alle, mit deinem Namen und einem Auftritt |
| **Lauschen** | eine andere Figur | du erfährst Zug und Ziel dieser Figur in dieser Runde | nur du |

- Wer bis zu den Folgen nicht zieht, **wartet ab**. Das hat keine Wirkung, und niemand sieht es.
- Die Kachel **Wie letzte Runde** wiederholt deinen letzten Zug. Nach dem Auspacken ist die Kachel ausgegraut.
- Was du privat erfahren hast (Lauschen, „Jemand hält zu dir“, ob dein Zug etwas bewegt hat), steht in der
  nächsten Runde oben in deinem Moment. Aus Runde 3 zeigt es erst das Protokoll der Nacht.
- In Runde 3 gibst du dazu einen **geheimen Tipp** ab: „Wer war's?“, eine der vier Verdächtigen oder **Keine
  Ahnung**. Er bleibt bis zur Auflösung verdeckt und ändert die Anklage nicht.
- Beim Auspacken legen die vier Verdächtigen ihr Nebendelikt offen. Es zählt für die Regeln wie ein Fund und steht
  mit ihrem Namen im Notizbuch. Die anderen Figuren verraten eine Beobachtung.
- **Deine Ziele:** Jede Figur hat zwei geheime Ziele, die **Sterne**. Sie stehen im Dossier und in deinem Moment,
  mit Stand *offen*, *erreicht* oder *verloren*. Gewertet wird nach der Anklage.

**Tischwerte.** Zu jeder Option gehören feste Figuren, in allen Fällen gleich. Aus Zeigen und Decken auf diese
Figuren entsteht ein **Tischwert** von −2 bis +2: Zeigen zählt +1, Decken −1. Je Stufe braucht es bei bis zu
5 Rollen eine Stimme, bis 10 Rollen zwei, bis 15 drei, bis 20 vier. Figuren ohne Spieler zählen nicht. Vor der
Wahl steht der Wert als Abzeichen an der Option: **Rückendeckung +1**, **Volle Rückendeckung +2**,
**Störung −1** oder **Starke Störung −2**. Du siehst es in der Liste (**Aus einer Liste wählen**), in der
Rückfrage und bei den Gästen, nicht an den Zielen auf der Karte.

**Würfel mit Tisch.** Beim Suchen kommt der Tischwert zum Wurf dazu. Die Chancen zeigen ihn als Zeile **Tisch**.
Zusammen gilt dann −2 bis +3 statt höchstens +2. Ohne Tischwert bleibt alles wie oben.

- **Erfolg:** Fund und 7 Nachtminuten wie immer, dazu ein **Zusatzfund**: eine **Randnotiz** im Notizbuch. Das
  ist eine kleine Beobachtung, die in jedem Fall gleich gilt. Sie zählt nicht für die Regeln und ändert nie, wer
  noch verdächtig ist. Hat jemand eine Figur dieser Option gedeckt, fliegt ein Decker auf: **Ertappt!** Sein Name
  ist dann öffentlich.
- **Teilerfolg:** nur der Fund.
- **Pech:** eine Marke wie immer, dazu **Die Spur verwischt**. Verloren ist sie nicht. Der Tisch ruft, je
  3 Nachtminuten:
  - **Nochmal:** dieselbe Stelle, derselbe Tischwert. Zusatzfund und Ertappt bleiben möglich.
  - **Umweg:** +1 auf den nächsten Anlauf, und eine Störung zählt dann nicht. Dafür gibt es keinen Zusatzfund und
    kein Ertappt, und die Fakten kommen erst im Zwischenresümee.
- Die Pech-Garantie bleibt. Kein Fund geht verloren, er kommt höchstens später.

**Befragung mit Tisch.** Befragungen bleiben würfelfrei. Mit Rückendeckung ist die Person **redselig**: Es gibt
eine Randnotiz dazu. Bei Störung −1 **zögert** sie (3 Nachtminuten mehr). Bei −2 **mauert** sie: 3 Nachtminuten
mehr, und die Fakten kommen erst im Zwischenresümee.

**Nachtminuten.** Jede Runde beginnt mit 45 Nachtminuten. Dazu kommen bis zu 5 übrige Minuten der Runde davor,
Helfen und Ereignisse; Ablenken und Ereignisse ziehen ab. Es bleiben immer mindestens 42 Minuten.

**Leisten und Ereignisse.** Zwei Leisten von 0 bis 6 zeigen die Stimmung am Tisch: **Zusammenhalt** und **Spuk**.
Sie wachsen bei den Folgen, je Runde um höchstens 2.

- *Zusammenhalt:* Helfen zählt 1, Auspacken 2, Ablenken −1. Er wächst um 1, wenn die Summe ein Fünftel der Rollen
  erreicht, um 2 ab zwei Fünfteln.
- *Spuk:* Zeigen zählt 1, Ablenken 2. Er wächst um 1 ab einem Viertel der Rollen, um 2 ab der Hälfte.
- Gerechnet wird mit mindestens 5 Rollen. Beispiel bei 10 Rollen: Zwei Helfer bringen Zusammenhalt +1, vier +2.

Erreicht eine Leiste eine Stufe, kommt ihr Ereignis, jedes höchstens einmal am Abend:

| Leiste | Stufe | Ereignis | Wirkung |
| --- | --- | --- | --- |
| Zusammenhalt | 2 | **Tee für alle** | +5 Nachtminuten in dieser Runde |
| Zusammenhalt | 4 | **Goldener Schein** | bei der nächsten Suche zählt keine Störung |
| Zusammenhalt | 6 | **Schneider erinnert sich** | eine Nachfrage mehr vor der Anklage |
| Spuk | 2 | **Flackerlicht** | −3 Nachtminuten in dieser Runde |
| Spuk | 4 | **Die Fledermaus** | in dieser Runde zählt jede Störung doppelt, höchstens −2 |
| Spuk | 6 | **Geplatzter Kragen** | −5 Nachtminuten, der Morgen wird chaotisch |

**Flüstern.** Wuchs der Zusammenhalt in dieser Runde um 2, flüstert die Runde dem Detektiv einen wahren Hinweis zu.
Bei +1 kommt ein neutraler Hinweis, sonst „Diesmal flüstert dir niemand etwas zu.“ Falsche Hinweise gibt es mit
„Dein Moment“ nicht. Täuschen können nur die Spieler selbst.

**Nachfragen.** Nach Runde 3, vor der Anklage, werden übrige Nachtminuten zu Nachfragen: je volle 25 Minuten eine,
höchstens zwei, dazu eine durch „Schneider erinnert sich“. Jede Nachfrage zeigt zu einer eurer Entscheidungen eine
Randnotiz, die noch fehlt, etwa nach einem Umweg.

### Anklage, Finale, Auflösung

- **Anklage.** Der Detektiv klagt eine der vier Verdächtigen an. Das ist endgültig. Vorher könnt ihr noch einmal im
  **Notizbuch** und auf dem **Ermittlungsbogen** nachschlagen.
- **Finale.** Eine Rückblende spielt die Nacht nach. Danach liest der Erzähler den Schluss. Mit „Dein Moment“
  liest er vorher einen Satz zum Tischbonus, wenn es einen gibt (Abschnitt 7).
- **Auflösung.** Alle stehen noch zusammen. Eine Person nach der anderen tritt vor, und du erfährst, was sie wirklich
  getan hat. Mit „Dein Moment“ kommt mehr dazu
  (Abschnitt 7).

---

## 7. Enden und Belohnung

Die Anklage und die **Punkte** (richtige Entscheidungen, von 9) bestimmen das Ende. Alle Akten nutzen
dieselbe Matrix. Nur die Namen der Enden sind je Akte eigen.

| Anklage | Punkte | Ende | Erfahrung |
| --- | --- | --- | --- |
| richtig | 7 bis 9 | **Meister** | 300 |
| richtig | 0 bis 6 | **Teilerfolg** | 200 |
| falsch | 4 bis 9 | **Justizirrtum** | 120 |
| falsch | 0 bis 3 | **Eskalation** | 80 |

### Ende mit „Dein Moment“ (Schlosskeller)

- **Endwert.** In der Tabelle oben zählt statt der Punkte der **Endwert**: Punkte plus **Tischbonus**, zwischen
  0 und 9. Der Tischbonus ist +1, wenn der Zusammenhalt am Ende mindestens 4 ist, und −1 bei einem Spuk von
  mindestens 4. Beides zusammen gibt 0. Richtig oder falsch entscheidet allein die Anklage. Die Auflösung zeigt die
  Punkte trotzdem ohne Bonus.
- **Geklärt-Regel.** Hat Auspacken schon vor einer Entscheidung alle Fakten gezeigt, die ihre richtige Option
  bringen würde, zählt die Entscheidung als richtig, auch wenn ihr die andere gewählt habt. Das hebt Punkte nur an.
- **Auflösung.** Zum Text je Rolle kommt eine Zeile, wie die Nacht für die Figur ausging, je nachdem ob sie
  mindestens einen Stern erreicht hat. Dann folgen:
  - das **Protokoll der Nacht**: alle Züge aller Runden als Zeichen, mit Ziel. Die Züge der App sind markiert.
    Es wird nicht vorgelesen.
  - die **Sterne der Nacht** je Figur und die **Geheimen Tipps**,
  - Punkte, Tischbonus und Endwert,
  - die **Auszeichnungen**, vom Erzähler vorgelesen:
    - **Stern des Abends:** die meisten Wertungspunkte. Je Stern 3, als Spürnase 2, je gelungene Suche dort, wo du
      mit Zeigen Rückendeckung gegeben hast, 1 (höchstens 2), fürs Auspacken 1. Bei Gleichstand gewinnt, wer
      seltener ertappt wurde, dann die frühere Rolle.
    - **Spürnase:** wer richtig getippt hat. Die Täterrolle zählt nicht, sie kennt ihre Tat.
    - **Schlossgeist:** wer den meisten Spuk gemacht hat (Zeigen 1, Ablenken 2).
    - **Treue Seele:** wer am häufigsten andere gedeckt hat.
  - zum Schluss der **Morgen**: warm bei Zusammenhalt ab 4 und Spuk unter 4, chaotisch bei Spuk ab 4 und
    Zusammenhalt unter 4 oder nach „Geplatzter Kragen“, sonst gemischt.
- **Erfahrung.** Gäste mit Figur am eigenen Gerät bekommen zum Ende dazu: 15 je erreichtem Stern, 25 für den Stern
  des Abends und 10 als Spürnase. Für den Detektiv und an einem Gerät zählt das Ende nach dem Endwert.

Nach dem Ende kommt die **Belohnung**. Tippe die Karten an, um sie umzudrehen. Du bekommst:

- immer eine Karte **deiner Rolle** oder, als Detektiv, **deiner Detektivklasse**,
- bei einer richtigen Anklage die **Täterkarte**,
- beim **Meister**-Ende eine **legendäre Karte** der Akte,
- die Karten der **Abstecher**, die du gefunden hast,
- solo und reihum außerdem eine Karte einer **Figur, die an deinem Tisch saß** (so ist jede Figur auch ohne
  eigene Geräte sammelbar),
- **Erfahrungspunkte** für den Rang.

Stimmte die Anklage, liegt darunter das **Nachspiel** dieses Täters: ein Brief, eine Zeitungsmeldung oder ein
Aushang, der erzählt, wie es weiterging. Nach einer falschen Anklage bleibt der Umschlag zu.

### Vier Wahrheiten

Sieben Akten haben je vier mögliche Täter, das Gewölbe hat einen. Auf der Seite jeder Akte liegt je Täter ein
**Umschlag**:

- **offen**, mit Foto und Name: Diesen Täter habt ihr schon richtig angeklagt. Ein Tipp legt das Nachspiel hin.
- **Entwischt**: Er war schon einmal dran, aber die Anklage traf jemand anderen.
- **Versiegelt**: Ihn hattet ihr noch nicht. Wer es ist, verrät die Akte nicht.

Mit dem Fall-Code **Zufall** bringt ein neuer Abend meistens jemanden, den dieses Gerät noch nicht hatte. Sicher ist
das nie, auch gelöste Täter kommen wieder vor. So lässt sich der letzte nicht abzählen. Ein eingegebener Fall-Code
gilt immer genau so. Online zählt für den Zufall das Gerät, das den Raum öffnet.

Hast du eine Karte schon, wird sie ein weiteres Exemplar. Jeder Abend wird nur **einmal** verbucht.
Jedes Gerät rechnet seine Belohnung selbst aus, in jeder Spielweise nach derselben Regel. Gäste bekommen die
Karten ihrer eigenen Rolle.

---

## 8. Karten, Deck und Erkunden

**Sammlung.** Es gibt Karten für **jede Figur jeder Akte** und für **fünf Detektivklassen**
(Forensikerin, Profiler, Ex-Polizist, Journalistin, Sanitäter). Sie bleiben **dauerhaft auf dem Gerät**.
Ungefundene Karten zeigt die Sammlung als Silhouette. Es gibt drei Seltenheiten: gewöhnlich, selten, legendär.
Ein Startset liegt schon beim ersten Öffnen bereit.

**Deck.** Dein Deck hat höchstens **drei Plätze**, je Kartenart eine Karte. Beim Start eines Abends bildet es den
**Tischvorrat**:

- höchstens **3 Karten**,
- höchstens **eine Karte je Art**,
- zusammen höchstens **4 Ladungen**.

Das gilt unabhängig von der Zahl der Spieler. Acht Spieler bringen nicht mehr Hilfe als einer. Bei „Jeder am
eigenen Gerät“ gilt das Deck des Gastgebers. Bots halten keine Karten.

**Wirkung.** Karten sind reiner Komfort. **Keine Karte ändert Option, Fakten, Punkte, Ende oder die Zahl der
Verdächtigen.** Es gibt diese Arten:

| Art | Wirkung |
| --- | --- |
| Werkzeug | +1 auf den nächsten Suchwurf (die Obergrenze +2 bleibt) |
| Marke | eine Marke dazu (+1 auf einen Wurf) |
| Zeit | Nachtminuten dazu, einmal je Runde und Karte |
| Gründlich | gründlich suchen ohne die 2 Nachtminuten |
| Nochmal / Umweg | nach Pech ohne Nachtminuten |
| Abstecher | ein Abstecher ohne Nachtminuten |
| Erinnerung | wiederholt öffentliche Sprechblasen |
| Aussehen | nur Kosmetik |

Du setzt eine Karte in deiner **Kartenhand** ein, im passenden Moment: beim Würfeln, nach Pech oder beim
Erkunden. Zeit-, Marken- und Erinnerungskarten spielst du zwischen den Zügen. Jede Karte hat eine oder zwei
**Ladungen**.

**Woher Karten kommen.** Von der Belohnung am Ende (Abschnitt 7) und von **Funden beim Erkunden**. Auf jeder
Kartenseite steht unter **So bekommst du sie**, wie du sie erspielst.

**Deck bauen.** Detektei → **Sammlung** → **Deck bearbeiten**, oder im Assistenten bei **Deck ändern**.
Tippe eine Karte an, um sie ins Deck zu legen. Eine Karte gleicher Art ersetzt die bisherige.

---

## 9. Die zehn Akten

| Akte | Ton | Rollen | Täter |
| --- | --- | --- | --- |
| **Spuk im Schlosskeller** · Das Buffet hinter dicken Mauern | Spuk | 4 bis 20 | vier Pfade (Ahmet, Fatma, Olli, Can); der Fall-Code bestimmt den Pfad |
| **Spuk im Gewölbe** · Ein Geburtstag auf Burg Schartenfels | Spuk | 4 bis 20 | feste Lösung (ein Pfad) |
| **Ravensmoor** · Ein Gewitter. Ein Herrenhaus. Ein Toter, der zu viele Geheimnisse kannte. | Noir | 4 bis 8 | vier Pfade |
| **Nachtexpress 1931** · Ein Toter im Schlafwagen. Ein Zug, den niemand verlassen kann. | Noir | 4 bis 8 | vier Pfade |
| **Blue Palm Motel** · Neonlicht, Hurrikan-Warnung und ein Toter in Zimmer 7 | Noir | 4 bis 8 | vier Pfade |
| **Sendeschluss 1961** · Das ganze Land sah den Toten. Keiner merkte, dass er echt war. | Noir | 4 bis 8 | vier Pfade |
| **Mord im Abendfrieden** · Zehn Minuten lang durfte niemand einen Laut machen. Einer hielt sich zu gut daran. | Humor | 4 bis 8 | vier Pfade |
| **Das rote Siegel** · Seit dreitausend Jahren war niemand in dieser Kammer. Jetzt sitzt dort der Professor. | Abenteuer | 4 bis 8 | vier Pfade |
| **Zartbitter 1908** · Mitten im frischen Schokoladenboden sitzt der Fabrikant. Rundherum ist keine einzige Fußspur. | Humor | 4 bis 8 | vier Pfade |
| **Letzter Tanz 1764** · Oben in der Bibliothek sitzt der Gastgeber und ist tot. Unten im Ballsaal tanzt er noch. | Humor | 4 bis 8 | vier Pfade |

- Im Schlosskeller ermittelt der **Detektiv** oder die **Detektivin**; den Namen trägst du in der Einrichtung ein.
  Im Gewölbe heißt die ermittelnde Person weiter **Geburtstagskind**. In den Noir-Akten ermittelt der
  **Inspektor** oder die **Inspektorin**, in Sendeschluss 1961, im Abendfrieden, im roten Siegel, in Zartbitter 1908 und im letzten Tanz der **Kommissar** oder die
  **Kommissarin**. So heißt auch der Platz in Lobby, Tisch und „Wer macht was?“.
- Bei der Rollenzahl zählen die Rollen ohne den Detektiv. Alle weiteren Figuren der Akte spielt das Spiel als Gäste ohne Spieler.
- Jede Akte hat **Erkundungsorte** (Schlosskeller 8, Gewölbe 7, die acht anderen je 6).
- Jede Akte lässt sich auch ganz auf Papier spielen (**PDFs zum Ausdrucken** auf der Seite der Akte, Abschnitt 3).
- Der Schlosskeller hat dafür ein eigenes **Druckspiel**, das **Kammerspiel** für 6 bis 20 Personen mit festem
  Fall: **PDFs zum Ausdrucken** ganz oben auf der Startseite oder auf der Seite der Akte öffnet die
  **Druckmappe** (Abschnitt 3, dort auch Herunterladen und Teilen je Gerät; siehe
  [Druckspiel Schlosskeller](partykrimi/ANLEITUNG.md)).

---

## 10. Wenn etwas hakt

**Das Relais ist nicht erreichbar.** Das meldet der Gastgeber in der Lobby, ein Gast beim Beitreten.

1. Prüfe die Internetverbindung auf deinem Gerät. Tippe auf **Nochmal versuchen**.
2. Bleibt es dabei, kann das kostenlose Supabase-Projekt **pausiert** sein. Es pausiert nach sieben Tagen ohne Nutzung.
   Der Besitzer des Projekts muss es im Supabase-Dashboard **wieder aktivieren**.

**„Es gibt keinen Raum mit diesem Code, oder der Gastgeber ist nicht online.“** Prüfe den Code. Der Gastgeber muss
die Lobby geöffnet haben und online sein.

**„Der Raum ist voll.“ / „Der Abend hat schon begonnen.“** Nach dem Start kommen nur Geräte wieder herein,
die schon im Abend waren.

**„Diese App-Version passt nicht zum Raum.“ / „Die Fassungen der Akten passen nicht zusammen.“**
Aktualisiere die App **auf beiden Geräten** auf dieselbe Version.

**Der Gastgeber ging in den Hintergrund (Gäste sehen „Abend pausiert“).** Bring die App des Gastgebers wieder in den Vordergrund.
Der Abend setzt sich fort. Lass den Bildschirm des Gastgebers während des Abends an.

**Ein Gast ist getrennt, oder eine App wurde geschlossen.**

- *Gast:* Öffne die App. Auf der Detektei steht **„Zurück in Raum …“**. Tippe darauf. Dein Platz und deine Rolle sind noch da.
  Mit **Vergessen** gibst du den Platz auf.
- *Gastgeber:* Auf der Detektei steht **„Zurück zum Abend …“**. Der Abend liegt auf deinem Gerät. Tippe darauf,
  dann geht es weiter. Mit **Verwerfen** löschst du ihn.
- Ist ein Gast länger als zwei Minuten weg, stimmt ein Bot für seine Rolle. Er kann trotzdem zurückkehren.
  Wartet der Tisch gerade auf ihn, kannst du schon nach wenigen Sekunden mit **Ohne … weiter** weitermachen.
- Ist der Gast auf dem Detektiv-Platz weg, vertritt ihn nach zwei Minuten der Gastgeber. Mit **Detektiv-Sitz
  weitergeben** geht es sofort weiter, mit dem Gastgeber oder einem Gast ohne Figur (Abschnitt 5.3).
- Mit **Abend verlassen** (Gast) gibst du deinen Platz und deine Rolle auf.

**„Keine Antwort vom Gastgeber. Versuche es noch einmal.“** Die Verbindung hakt kurz. Tippe noch einmal.

**Ein Abend am Tisch ist weg.** Solo- und Reihum-Abende liegen nach jedem Schritt auf dem Gerät. Nach dem Neuladen
geht es von selbst weiter. Nach dem Schließen steht in der Detektei **Abend fortsetzen**, ebenso im Menü, das ein langer
Druck auf das App-Symbol öffnet. Ist der Stand weg, bringt euch der Fall-Code zum selben Fall zurück. Ein Stand aus der App-Version vor „Dein Moment“ läuft ohne diese Züge weiter.

**Android will die APK nicht installieren.** Erlaube die Installation aus dieser Quelle. Ersetzt sie eine ältere,
debug-signierte APK, deinstalliere die alte einmal.

**Die iOS-App startet nach einer Woche nicht mehr.** Das ist die Grenze einer kostenlosen Apple-ID.
Signiere die IPA mit AltStore oder Sideloadly neu.

**Keine Stimme.** Ist im Profil unter „Ton“ der Regler **Erzähler** auf null, bleibt es still. Der Text steht
immer auch auf dem Bildschirm.
Mit **Noch einmal vorlesen** liest der Erzähler erneut.

---

## 11. Musik, Klang und Stimmen

Jede Akte hat eigene Musik, dazu Regen, Kaminfeuer oder Zuggeräusche. Alles liegt in der App, du brauchst dafür kein
Netz.

- **Am Tisch:** Es klingt nur das Gerät, das den Abend führt. Dreh es laut oder verbinde es mit einem Lautsprecher.
  Die Musik wird von Runde zu Runde gespannter und verrät nie, wer es war.
- **Aus der Ferne:** Trefft ihr euch per Telefon oder Video, tippst du als Gast unten auf **Musik hier abspielen**.
  Dann begleitet die Musik den Abend auch auf deinem Gerät.
- **Vorlesen:** Eine Erzählerstimme liest alle Erzähltexte. Allein gespielt antworten die Verdächtigen mit eigener
  Stimme, wenn du bei einer Aussage auf **Aussage anhören** tippst. Auf dem iPhone ist das Vorlesen am Tisch auch bei
  stumm geschaltetem Telefon zu hören.
- **Kostprobe:** Auf dem Deckblatt jeder Akte spielt **Kostprobe anhören** ein kurzes Hörspiel. Es verrät keine Spur.
- **Gäste einladen:** Auf dem Deckblatt jeder Akte liegt eine gesprochene Einladung. Hör sie an und verschick sie als
  Hörnachricht. Wann und wo ihr euch trefft, schreibst du dazu.
- **Auf der Karte:** Kamin, Standuhr, Fernseher und andere Dinge klingen umso lauter, je näher du ihnen kommst.
- **Finale im Schlosskeller:** Die Rückblende läuft mit Ton. Eine Uhr tickt immer lauter, bis es knallt.
- **Plattenkiste:** Jede gespielte Akte legt ihre Musik ins Profil. Tippe eine Platte an, dann läuft sie in der
  Detektei.
- **Lautstärke:** Im Profil unter **Ton** stellst du Musik, Erzähler, Geräusche und Atmosphäre einzeln ein. Der
  Schalter daneben macht alles still. Dann läuft auch deine eigene Musik aus einer anderen App weiter.
- **Geräusche als Text:** Hörst du schlecht oder spielst ohne Ton, schalte unter **Ton** die Zeile **Geräusche als
  Text zeigen** ein. Dann steht unten im Bild, wenn es klopft oder die Turmuhr schlägt.

### Klangpult für den Abend auf Papier

Das Kammerspiel läuft auf Papier, die App kann aber den Ton dazu liefern. Öffne die **Druckmappe** und tippe auf
**Klangpult öffnen**. Leg das Gerät laut gedreht auf den Tisch.

- Tippe den Schritt an, bei dem ihr gerade seid. Die Musik passt sich an. In den drei Runden liegt eine Uhr mit
  30 Minuten bereit. Der Erzähler sagt an, wie viel Zeit bleibt; mit **Restzeit ansagen** stellst du das ab.
- Mit **Vorlesen** übernimmt die App den Text aus dem Erzählerheft. Den Tat-Moment spielt sie als kleines Hörspiel.
- Zwölf **Geräusche** liegen als Knöpfe bereit, zum Beispiel Donner, Klopfen und Schritte im Stock darüber.
- Die Auflösung liest die App nicht vor. Sie bleibt beim Erzähler.
