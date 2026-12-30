# Mordakte

Eine lange Krimigeschichte in 96 Kapiteln, eine zweite in neun und ein Krimiabend für 1 bis 20 Leute, im gemalten,
isometrischen Look (Flutter und Flame). **Ein Spiel, zehn Akten.** Die Geschichte „Die andere Hälfte“ spielst du allein oder zu viert:
durch die Schauplätze gehen, suchen, knobeln, Lügen finden. „Wie schmeckt sie?“ steht für sich und spielt im Dezember
1908 in einer Schokoladenfabrik. Am Krimiabend gilt für alle Akten dasselbe Regelwerk: Eine
Person ermittelt, alle anderen spielen Gäste mit Geheimnissen, solo mit Bots, reihum an einem Gerät oder online, jeder
am eigenen Handy. Jeder Fall ist lösbar. Der Würfel ändert nie einen Fakt oder die Punkte.

Die ganze Spielanleitung: **[docs/ANLEITUNG.md](docs/ANLEITUNG.md)**.

## So spielst du

### 1. Herunterladen

Alle Dateien liegen in den [Releases](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases). Die Links zeigen
immer auf das neueste freigegebene Release.

| Gerät | Datei |
| --- | --- |
| Android | [`mordakte.apk`](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/mordakte.apk) |
| iPhone, iPad | [`mordakte-ios-unsigned.ipa`](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/mordakte-ios-unsigned.ipa) (unsigniert) |
| Web | [`mordakte-web.zip`](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/mordakte-web.zip) |
| Prüfsummen | [`SHA256SUMS.txt`](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/SHA256SUMS.txt) |

- **Android:** Datei öffnen, Installation aus dieser Quelle erlauben. Die APK ist mit einem **öffentlichen
  Test-Schlüssel** signiert. Er bleibt über alle Updates gleich. Wer noch die ältere, debug-signierte APK hat,
  deinstalliert sie **einmal** (lokale Karten gehen dabei verloren).
- **iOS:** Die IPA ist unsigniert. Mit AltStore oder Sideloadly und einer kostenlosen Apple-ID signieren und
  installieren. Du musst sie **alle 7 Tage neu signieren**.
- **Web:** Der Build lässt sich von Vercel oder Netlify aus `main` bauen (`build.sh`). GitHub Pages braucht einen
  einmaligen Schalter des Besitzers (siehe unten). Eine feste Web-Adresse steht hier nicht.
  Lokal: `bash build.sh`, dann `python3 -m http.server 8081 --directory build/web`.

**Erzählerakte am Release (Schlosskeller).** Am Release hängt die Erzählerakte als PDF, in zwei Fassungen, beide für
einen Abend am Bildschirm. Beide sind nur für die Person, die erzählt, nennen nie den Täter und gelten für jede
Personenzahl (alle Figuren in der Reihenfolge der Besetzung, ohne Marken für einen bestimmten Abend; bei acht Personen
spielen die Figuren 1 bis 8). Zum Druckspiel (Kammerspiel) gehört keine: Dort kennt der Erzähler die Lösung nicht.

| Fassung | Datei |
| --- | --- |
| Abend ohne „Dein Moment“ (je Figur das Ziel aus ihrer Rolle) | [`erzaehlerakte.pdf`](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/erzaehlerakte.pdf) |
| Abend mit „Dein Moment“ (je Figur die zwei Ziele aus „Dein Moment“) | [`erzaehlerakte-dein-moment.pdf`](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases/latest/download/erzaehlerakte-dein-moment.pdf) |

Fehlt eine der beiden Dateien im neuesten Release (dann war der Job `erzaehlerakte` rot, siehe „Builds“), liegt sie
im vorigen Release auf der [Release-Seite](https://github.com/umutcantezgel-cpu/Murder_Mystery/releases).

**Druckspiel zum Ausdrucken (Schlosskeller).** Das Druckspiel heißt **Kammerspiel**: ein Krimi auf Papier für 6 bis
20 Personen (Rollen, Detektiv und Erzähler) mit festem Fall, am Tisch ohne App. Die PDFs erstellt die App:
Startseite → **PDFs zum Ausdrucken** (oben, am Handy das Druckersymbol; derselbe Knopf steht auf der Akte-Seite; im Abend-Assistenten führt **Zum Drucken** mit dem Knopf **Zur Druckmappe**
ebenfalls dorthin, ohne einen Abend einzurichten). In der
Druckmappe unter **Personen am Tisch** die Zahl und unter **Wer ermittelt?** Detektiv oder Detektivin wählen, unten
**Druckmappe vorbereiten** tippen. Dann gibt es **Alles in einer Datei**, je Teil einen Knopf und unter **Rollenhefte
einzeln senden** je Rolle **Senden an …**; eine Erzählerakte gibt es dort nicht. Eine Datei entsteht beim ersten Tipp;
danach je Gerät (in jeder Akte gleich):

- **Android-App:** zweiter Tipp. **Herunterladen** öffnet den Speichern-Dialog des Systems: Ort wählen (meist
  „Downloads“), speichern. **Teilen** öffnet wie bisher das Teilen-Menü des Telefons.
- **iPhone- und iPad-App:** Das Teilen-Menü öffnet sich gleich, darin **In Dateien sichern** oder **Drucken**.
- **Browser** (auch Safari am iPhone): zweiter Tipp. **Herunterladen** legt die Datei in den Download-Ordner; kann
  der Browser teilen, steht daneben **Teilen**.

Steckbriefe und Charakterübersicht liegen auf der Akte-Seite unter **Steckbriefe & Übersicht**, bei jeder
Akte.

**Fall des Tages** auf der Startseite ist ein kurzer Fall für zwei Minuten: drei Aussagen, eine davon kann nicht
stimmen. Jeder Tag hat seinen Fall, sechs verpasste Tage lassen sich nachholen. Die Fälle stehen in
`content/tagesfall/faelle.json`, neue kommen hinten dran (Code: `lib/tagesfall/`).

Der Zettel **Ideen für euren Abend** auf der Akte-Seite nennt passendes Essen, Deko, Kleidung, Licht und Klang, eine
schnelle Fassung und einen Zeitplan zum Abhaken, auch als PDF. Die Texte stehen je Akte in
`content/party/zusatz/<akte>/gastgeber.json`.

**Einladung schreiben** daneben öffnet eine Einladungskarte im Stil der Akte: Zeit, Ort und Kleidung eintragen und als
Bild oder als Nachricht verschicken.

### 2. Starten

Die App startet in der **Detektei**. Dort blätterst du durch Filmplakate: die lange Geschichte, die Nachteinsätze, die
Beschattungen und die zehn Akten für einen Abend. Dazu kommen **Beitreten**, die **Sammlung** und dein **Profil**. Der
Assistent für einen neuen Abend hat vier Schritte: Akte, Spielweise, Einstellungen, Start.

### 3. Die drei Spielweisen

Du wählst sie vor jedem Abend.

| Spielweise | So läuft es |
| --- | --- |
| **Solo mit Bots** | Du gehst selbst durchs Haus, begrüßt die Gäste, hörst zu, wo Leute zusammenstehen, und klagst am Ende an. Bots spielen die Gäste. Ihre Dossiers bleiben zu. |
| **Ein Gerät reihum** | Ein Gerät geht am Tisch von Hand zu Hand. Rollen und Wahlen sind verdeckt. |
| **Jeder am eigenen Gerät** | Der Gastgeber öffnet einen Raum mit **6-stelligem Code und QR-Code**. Die Gäste treten mit **Beitreten** bei. Bots füllen freie Rollen, überzählige Geräte werden Assistenten. Das Gastgeber-Gerät muss im Vordergrund bleiben. |

Jeder Abend: Rollen lesen, **3 Runden** (Gespräche, drei Ermittlungsentscheidungen mit sichtbarem Weg auf der
Karte, Würfel mit angezeigten Chancen, Funde, geheime Gruppenwahl, Resümee), Anklage, Finale, Auflösung.
Das Ende ist **Meister, Teilerfolg, Justizirrtum oder Eskalation**. Dazu gibt es Karten und Erfahrung.
Optional kannst du **erkunden** (Abstecher): Das kostet Nachtminuten und kann Karten bringen.
Wer gern knobelt, wählt beim Einrichten **Wir kombinieren selbst**: Dann nennt das Resümee keine Verdächtigen, und der
Tisch füllt den **Ermittlungsbogen** von Hand aus.

**Neu im Schlosskeller** (beides im Assistenten an, je Abend abschaltbar):

- **Einstimmung:** Vor dem Auftakt liest der Erzähler eine Vorgeschichte (etwa fünf Minuten) und stellt jede Figur
  am Tisch vor. Der Erzähler hat dazu eine **Erzählerakte** mit Hintergründen und Beziehungsnetz aller Figuren,
  ohne den Täter. Sie liegt nur am Erzähler-Platz (Pult, Erzähler-Handy, Erzähler-Sitz), nie solo, und lässt sich
  ohne Fall-Code drucken: in der offenen Akte mit **Als PDF** und als Datei am Release.
- **„Dein Moment“** ersetzt die Gruppenwahl: Jede Rolle zieht je Runde geheim einen Zug (Zeigen, Decken, Helfen,
  Auspacken, Ablenken, Lauschen). Die Züge geben den Optionen Tischwerte, die den Würfel verschieben, bringen
  Gerüchte, Randnotizen und Nachtminuten, füllen die Leisten Zusammenhalt und Spuk mit Ereignissen und bestimmen
  über den Tischbonus das Ende mit. Jede Figur hat zwei geheime Ziele (Sterne). Täter und Wahrheit legt weiter der
  Fall-Code fest. Das Druckspiel (Kammerspiel) läuft ohne „Dein Moment“ und ohne App am Tisch.

Mehr dazu in [docs/ANLEITUNG.md](docs/ANLEITUNG.md), Abschnitte 4 bis 7.

**Alle Geräte aktualisieren.** Mit „Dein Moment“ gilt das Online-Protokoll 5. Geräte mit älterer App kommen nicht
mehr in einen Raum. Abende, die ein Gerät von vorher abgelegt hat, setzt es ohne „Dein Moment“ fort.

### 4. Musik und Stimmen

Jede Akte hat eigene Musik und Atmosphäre, ein Erzähler liest vor, und allein gespielt antworten die Verdächtigen mit
eigener Stimme. Für das Druckspiel gibt es das **Klangpult** in der Druckmappe: Musik zum Schritt, Geräusche auf
Knopfdruck, der Tat-Moment als Hörspiel. Alles ist für das Spiel erzeugt, der Nachweis steht in
[packages/mordakte_klang/HERKUNFT.md](packages/mordakte_klang/HERKUNFT.md).

### 5. Karten

Jede Figur jeder Akte und fünf Detektivklassen haben **Sammelkarten**. Sie bleiben dauerhaft auf dem Gerät.
Dein **Deck** hat bis zu 3 Karten. Auf dem Tisch liegen höchstens 3 Karten, je Art eine, mit zusammen höchstens
4 Ladungen. Karten sind Komfort (Werkzeug +1, Marke, Zeit, Gründlich, Nochmal, Umweg, Abstecher, Erinnerung,
Aussehen). Sie ändern nie Fakten, Punkte oder Ende. Du bekommst sie am Abendende (eigene Rolle oder Klasse,
Täterkarte bei richtiger Anklage, legendäre Karte beim Meister-Ende, solo und reihum eine Karte einer Figur vom
Tisch) und bei Funden beim Erkunden.

### 5. Vier Wahrheiten

Neun der zehn Akten haben je vier mögliche Täter. Jede richtige Anklage öffnet das **Nachspiel** dieses Täters
(`content/party/zusatz/<akte>/nachspiel.json`): ein Blatt, das erzählt, wie es weiterging. Die Seite der Akte zeigt
je Täter einen Umschlag, und ein neuer Abend mit Zufalls-Code bringt meistens jemanden, den das Gerät noch nicht hatte.

## Die zehn Akten

| Akte | Ton | Rollen | Besonderes |
| --- | --- | --- | --- |
| **Spuk im Schlosskeller** · Das Buffet hinter dicken Mauern | Spuk | 4 bis 20 | Erzähler-Platz, kurzer und langer Abend, Einstimmung mit Erzählerakte, „Dein Moment“, Druckspiel „Kammerspiel“ (6 bis 20 Personen) |
| **Spuk im Gewölbe** · Ein Geburtstag auf Burg Schartenfels | Spuk | 4 bis 20 | feste Lösung, Einstimmung, Steckbriefe, Detektivklassen |
| **Ravensmoor** · Ein Gewitter. Ein Herrenhaus. Ein Toter, der zu viele Geheimnisse kannte. | Noir | 4 bis 8 | Einstimmung, Steckbriefe, Detektivklassen |
| **Nachtexpress 1931** · Ein Toter im Schlafwagen. Ein Zug, den niemand verlassen kann. | Noir | 4 bis 8 | Einstimmung, Steckbriefe, Detektivklassen |
| **Blue Palm Motel** · Neonlicht, Hurrikan-Warnung und ein Toter in Zimmer 7 | Noir | 4 bis 8 | Einstimmung, Steckbriefe, Detektivklassen |
| **Sendeschluss 1961** · Das ganze Land sah den Toten. Keiner merkte, dass er echt war. | Noir | 4 bis 8 | Einstimmung, Steckbriefe, Diashow, Detektivklassen |
| **Mord im Abendfrieden** · Zehn Minuten lang durfte niemand einen Laut machen. Einer hielt sich zu gut daran. | Humor | 4 bis 8 | Einstimmung, Steckbriefe, Diashow, Detektivklassen |
| **Das rote Siegel** · Seit dreitausend Jahren war niemand in dieser Kammer. Jetzt sitzt dort der Professor. | Abenteuer | 4 bis 8 | Einstimmung, Steckbriefe, Diashow, Detektivklassen |
| **Zartbitter 1908** · Mitten im frischen Schokoladenboden sitzt der Fabrikant. Rundherum ist keine einzige Fußspur. | Humor | 4 bis 8 | Einstimmung, Steckbriefe, Diashow, Detektivklassen |
| **Letzter Tanz 1764** · Oben in der Bibliothek sitzt der Gastgeber und ist tot. Unten im Ballsaal tanzt er noch. | Humor | 4 bis 8 | Einstimmung, Steckbriefe, Diashow, Detektivklassen |

Einstimmung, Steckbriefe, Detektivklassen und eine Druckmappe gibt es in jeder Akte,
Erzählerakte und „Dein Moment“ nur im Schlosskeller (Fähigkeiten `einstimmung`, `erzaehlerakte`, `einfluss` in
`content/party/akten.json`). Texte und Runden von Gewölbe, Ravensmoor, Nachtexpress und Blue Palm
sind sonst bitgleich wie vorher; das prüft `einfluss_gating_test` gegen einen Schnappschuss von vor dem Finale. Die Reihenfolge steht in
`content/party/akten.json`. Die Druckmappe (Fähigkeit `druckspiel`) enthält im Schlosskeller das Kammerspiel, in den
anderen Akten den Abend der App auf Papier mit wählbarem Fall (`lib/detektei/druckspiel_mappe.dart`, Satz unter
`packages/mordakte_core/lib/src/party/druck/`, Probe: `test/party/druck_alle_akten_test.dart`). Das Kammerspiel beschreibt
[docs/partykrimi/ANLEITUNG.md](docs/partykrimi/ANLEITUNG.md). Ihr Inhalt liegt mit eigenem Schema unter
`content/kammerspiel/schlosskeller/` (`SCHEMA.md`); nur der Druck liest ihn. Per Befehl im Ordner
`packages/mordakte_core`: `dart run bin/party_druck.dart --personen 10` (6 bis 20, `--probe` für 6, 10 und 20
Personen); die Mappen der anderen Akten mit `--druckspiel-alt --fall <id> --n <Rollen>`, im Schlosskeller bleibt das
alte Druckspiel damit bis zur Abnahme erreichbar.

## Entwickeln

Flutter 3.47.6 (Dart 3.13). Die gepinnte Werkzeugkette lädt `tool/flutter_env.sh` nach `.werkzeug/`.

```bash
source tool/flutter_env.sh            # Flutter 3.47.6 auf den PATH (lädt es beim ersten Mal)
flutter pub get && flutter run        # Gerät, Emulator oder Chrome
bash tool/pruefen.sh schnell          # Pakete, Analyse, Pakettests
bash tool/pruefen.sh ci               # wie im CI: alles, 4-Client-Matrizen, Web-Build, Browser-Proben
bash tool/pruefen.sh alles            # alles mit den langsamen Online-Matrizen
bash tool/pruefen.sh e2e              # alles plus alle 84 Browser-Durchläufe (tool/e2e)
```

```
lib/                      App: detektei/ (Start, Akten, Sammlung), abend/ (Assistent, Abend, Online), karten/,
                          party/ (Abendbildschirme), stil/ (Design), game/ (Flame-Karte), meta/ (Speicher)
packages/mordakte_core/   Reines Dart: party/ (Kanon, Simulator, Beweise, Texte, Druck), runden/ (RundenPartie,
                          Raum, Würfel), karten/ (Katalog, Tischvorrat, Belohnung, Abstecher)
packages/mordakte_netz/   Online-Abende: Phoenix-Relais, Ende-zu-Ende-Umschläge, Gastgeber, Gast
packages/krimidinner_kanon/  Kanonleser und Konverter für „Spuk im Gewölbe“
server/                   optionaler Dart-Server (siehe server/README.md)
content/party/<akte>/     Bündel je Akte; Index content/party/akten.json; Erkundungsorte in zusatz/<akte>/
content/kammerspiel/<akte>/  Druckspiel „Kammerspiel“ (eigenes Schema in SCHEMA.md, nur für den Druck)
content/karten/           Sammelkarten je Akte (plus Detektivklassen in mordakte.json)
content/scenarios/        klassische Szenarien (Quelle der Konverter, unverändert)
krimidinner/              Kanon „Spuk im Gewölbe“ (unverändert)
```

### Eine neue Akte anlegen

1. **Bündel** unter `content/party/<id>/` im Party-Kanonformat (`fall`, `figuren`, `raeume`, `setting`,
   `besetzung`, `entscheidungen`, `gruppenwahl`, `bonus`, `gegenstaende`, `texte/` …). Die Schemas stehen in
   `content/party/schema-akte/` (Hinweise dort in der README).
2. **Konverter**, wenn die Akte aus einer Quelle entsteht. Beide haben ein Overlay `content/party/<id>/_autor/`
   und prüfen mit `--pruefen`, ob das Bündel noch dem Konverter entspricht (Drift):
   - Krimidinner (im Ordner `packages/krimidinner_kanon`): `dart run bin/akte_export.dart --akte <id>`
   - klassisches Szenario (im Ordner `packages/mordakte_core`): `dart run bin/akte_klassik_<id>.dart`
3. **Karten** in `content/karten/<id>.json` und **Erkundungsorte** in `content/party/zusatz/<id>/abstecher.json`;
   dort liegt auch `nachspiel.json` mit einem Blatt je Täter-Pfad (`test/abend/nachspiel_test.dart` prüft es).
4. **Prüfen** (im Ordner `packages/mordakte_core`):
   `dart run bin/akte_pruefen.dart --fall <id>` (Schema, Verweise, Simulator, Beweise, Karte, Texte, Besetzung,
   vollständiger Abend) und `dart run bin/karten_pruefen.dart`.
5. **Eintragen** in `content/party/akten.json` und unter `flutter: assets:` in `pubspec.yaml`
   (`content/party/<id>/`, `…/texte/`, `content/party/zusatz/<id>/`). `tool/pruefen.sh` prüft jede Akte der Liste.
   Ein eigener Farbstil steht in `lib/stil/thema.dart` (`AkteStil`), sonst gilt Kerzenmessing.

### Der Kanon bleibt unverändert (A-002)

`krimidinner/`, `content/party/schlosskeller/` und `content/scenarios/` werden nicht angefasst. Der Test
`packages/mordakte_core/test/kanon_unveraendert_test.dart` vergleicht jede Datei mit den SHA-256-Summen in
`tool/kanon_pruefsummen.txt` und meldet auch neue Dateien in diesen Ordnern. Neue Akten brauchen eigene Ordner.

### Die klassische Echtzeit-Engine

Die frühere Echtzeit-Fassung (Joystick, Schatten, Beweiswand, vierstellige Räume) gehört nicht mehr zum Spiel.
Code und Tests bleiben als **Entwicklercode** (`packages/mordakte_core/lib/src/engine`, `runtime`, `lib/game`,
`lib/ui`). Einstiege in der Web-Fassung: `?screen=hub|cases|collection|online`, `?autoplay=<szenario>&speed=8`,
`?fake=night`. Prüfen: `cd packages/mordakte_core && dart run bin/validate.dart` und
`dart run bin/simulate.dart alle 4 2`.

Weitere Einstiege (Web): `?screen=detektei|neu|akte|sammlung|deck|profile|beitreten` (mit `&akte=<id>` oder
`&raum=<CODE>`) und `?party=<akte>` für den Partymodus mit Skript (`lib/party/skript.dart`).

## Builds und Signatur

`.github/workflows/release.yml` läuft bei jedem Push auf `main` und den Arbeitsbranch (nicht bei reinen
Änderungen unter `planung/`), von Hand und wöchentlich. Läufe desselben Branches werden hintereinander abgearbeitet.

- **`gate`**: `bash tool/pruefen.sh ci`, dann geht der Web-Build an die folgenden Jobs.
- **`e2e_voll`**: alle 84 Browser-Läufe als Matrix über vier Pfade. Nur von Hand (`voll_e2e`) und montags.
- **`android`**: `mordakte.apk`. **`ios`** (macOS, darf fehlschlagen): `mordakte-ios-unsigned.ipa`.
- **`web`**: `mordakte-web.zip` und eine Kopie mit Basis `/Murder_Mystery/` für GitHub Pages. **`pages`** veröffentlicht
  sie und schlägt ohne aktiviertes Pages fehl, ohne den Lauf zu stören.
- **`erzaehlerakte`** (nicht beim wöchentlichen Lauf): zeichnet die Porträts (`flutter test
  tool/bild/druck_portraets_test.dart`, mindestens 22) und setzt die Erzählerakte des Schlosskellers zweimal mit
  `party_druck.dart --erzaehlerakte --ohne-besetzung`, einmal mit `--dein-moment`: `erzaehlerakte.pdf` und
  `erzaehlerakte-dein-moment.pdf`. Der Job schlägt fehl, wenn Porträts fehlen, eine Datei weniger als 24 Seiten hat
  oder beide Dateien gleich sind. Kein Fall-Code, kein Pfad. Ein roter Job hält das Release nicht auf: Es erscheint
  ohne die PDFs, und der Lauf bleibt rot. Auf `main` wird es trotzdem „latest“, und die Links oben führen dann ins
  Leere, bis die PDFs wieder dranhängen. Nachholen mit „Re-run failed jobs“: Das baut die Akten neu und erzeugt ein
  neues Release mit neuem Tag (`mordakte-<Lauf>.<Versuch>`).
- **`release`**: je Lauf ein Release mit Tag `mordakte-<Lauf>.<Versuch>` und den festen Dateinamen
  `mordakte.apk`, `mordakte-ios-unsigned.ipa`, `mordakte-web.zip`, `erzaehlerakte.pdf`,
  `erzaehlerakte-dein-moment.pdf`, `SHA256SUMS.txt`. IPA, Web-ZIP und die beiden PDFs dürfen fehlen; dann nennen die
  Notizen das, und das Release entsteht trotzdem. Tags werden nie verschoben.
  **latest** bekommt das Release nur, solange sein Stand die Spitze von `main` oder des Arbeitsbranches ist.

**Android-Signatur.** Sind alle vier Secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_PASSWORD` und `ANDROID_KEY_ALIAS` gesetzt, gilt der Release-Schlüssel. Fehlen alle vier, gilt der
**öffentliche Test-Schlüssel** `tool/ci/signing/mordakte-test.p12` (Passwort öffentlich, nur für Sideload-Tests,
nie für einen Store). Ist nur ein Teil gesetzt, bricht der Build ab. Ein Wechsel zwischen den Schlüsseln
verlangt eine Deinstallation. Details: `tool/ci/signing/README.md`. Die IPA ist immer unsigniert.

**Öffentliche Variablen** (optional, keine Secrets): `MORDAKTE_SERVER`, `MORDAKTE_RELAY_URL`, `MORDAKTE_RELAY_KEY`.
Gesetzte Werte gehen über `tool/ci/dart_defines.sh` als `--dart-define` in APK, IPA und `build.sh`.
`tool/ci/check_server_url.py` weist falsche Formate und geheime Schlüssel ab.

### PC und Steam

`.github/workflows/desktop.yml` baut die App für Windows, Linux (auch Steam Deck) und macOS und lädt sie auf Wunsch zu
Steam hoch. Konto, Fristen, Bilder, Texte und Upload stehen in **[steam/README.md](steam/README.md)**.

Am Rechner startet das Spiel im Vollbild (F11 schaltet um). Ab 1100 Pixeln Breite wird aus jeder Seite eine
Doppelseite. Gespielt wird mit Maus, Tastatur oder Controller:

| Taste | Controller | Wirkung |
| --- | --- | --- |
| Pfeile | Kreuz, linker Stick | Knopf wählen |
| W A S D | linker Stick | auf der Karte laufen |
| Eingabe, E | A | drücken, ansprechen, durchsuchen |
| Esc | B | zurück |
| L, N | X, Y | Liste und Notizbuch auf der Karte |
| Bild auf und ab | rechter Stick, LB, RB | lesen |

Controller gehen auch an Android-Geräten, iPhone und iPad. Auf Fernsehern mit Android TV läuft dieselbe App, dort reichen
Kreuz, OK und Zurück der Fernbedienung: **[docs/FERNSEHER.md](docs/FERNSEHER.md)**.

## Online-Relais

Online-Abende laufen **ohne eigenen Server** über ein **Supabase-Realtime-Projekt** (Free-Plan, Grenzen gelten).
Standardadresse und öffentlicher Schlüssel stehen in `packages/mordakte_netz/lib/src/relay_standard.dart`; beides
sind öffentliche Werte. Ein anderes Relais stellst du mit `--dart-define=MORDAKTE_RELAY_URL=…` und
`MORDAKTE_RELAY_KEY=…` ein.

- Das **Gastgeber-Gerät ist die Autorität**. Das Relais leitet nur Pakete weiter. Es gibt keine Host-Migration.
- Private Ansichten und Befehle sind **Ende-zu-Ende verschlüsselt** (X25519, HKDF, ChaCha20-Poly1305). Der
  Raumcode (6 Zeichen) ist an den Gastgeberschlüssel gebunden.
- Der **Dart-Server** in `server/` bleibt als Option (`MORDAKTE_SERVER`). Die Online-Abende der App nutzen ihn nicht.
  Nur der klassische Entwickler-Bildschirm `?screen=online` liest die Adresse.

## Einmalig vom Besitzer

- **GitHub Pages** (wenn gewünscht): Settings → Pages → Source: **GitHub Actions**.
- **Android-Release-Schlüssel** (optional): die vier Secrets oben setzen. Ohne sie gilt der Test-Schlüssel.
- **Apple-Signatur** (optional, für eine reguläre iOS-Installation): im Workflow ist dafür noch nichts eingerichtet.
- **Supabase** (kostenloses Projekt) aktiv halten: Es pausiert nach 7 Tagen ohne Nutzung. Dann im
  Supabase-Dashboard wieder aktivieren.
- **Claude Code:** Für unbeaufsichtigte Läufe im Menü den Berechtigungsmodus „Auto“ wählen.

Stand und Plan der Zusammenführung: `planung/einspiel/STATUS.md` und `planung/einspiel/PLAN.md`.
