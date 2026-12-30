# Store-Paket für Google Play und App Store

| Ort | Inhalt |
|---|---|
| `metadata/android/<sprache>/` | Play: Titel (≤ 30), Kurzbeschreibung (≤ 80), Beschreibung (≤ 4.000), Neuerungen (≤ 500), Icon |
| `metadata/ios/<sprache>/` | App Store: Name (≤ 30), Untertitel (≤ 30), Werbetext (≤ 170), Beschreibung (≤ 4.000), Schlüsselwörter (≤ 100) |
| `metadata/ios/*.txt`, `review_information/` | Kategorien und Hinweise für die Prüfung bei Apple |
| `recht/` | Datenschutz und Impressum (deutsch, englisch) und `betreiber.json` mit den Angaben dazu |
| `datenangaben.md` | Antworten für „Datensicherheit“ (Play) und „App-Datenschutz“ (Apple) |
| `altersfreigabe.md` | Antworten für die Fragebögen zur Altersfreigabe |
| `testgruppe.md` | 14-tägiger Test für Google: Einladung, Aufgaben, Fragen, Antrag auf Veröffentlichung |
| `fastlane/` | Hochladen: Entwurf im internen Test (Play), TestFlight, Texte und Bilder |
| `schluessel_erzeugen.sh` | Erzeugt den Upload-Schlüssel für Play und legt ihn als Secrets ab |

Der Ablauf **Store-Pakete** (`.github/workflows/stores.yml`) baut das Play-Paket (AAB), das iOS-Archiv und alle
Store-Bilder. Er läuft bei Änderungen an `android/`, `ios/` und `store/` und jederzeit von Hand (Actions →
Store-Pakete → Run workflow). Die Ergebnisse liegen am Lauf unter „Artifacts“.

Die Abläufe **Abend auf Android** und **Abend auf iPhone und iPad** spielen die App im Emulator und im Simulator einmal
durch, vom Namen bis zur Druckmappe, und legen von jedem Schritt ein Bild unter „Artifacts“ ab. Dazwischen öffnet
der Spieler einmal jede Seite aus `tool/ermittlung/wege.dart` (nur das: `--dart-define=KAPITEL=rundgang`). Das zeigt, ob sie auf
einem Gerät hochkommt und durchhält, ersetzt aber keine Probe auf echten Handys. Der Spieler dazu steht in
`tool/geraet/abend_spielen.dart`.

## Bis zum Launch: was nur der Besitzer tun kann

1. **Angaben eintragen.** `store/recht/betreiber.json` ausfüllen (Name, Anschrift, E-Mail, Anbieter der Webseite),
   dann `python3 tool/store/rechtstexte.py` ausführen und alles einchecken. Damit stehen die Angaben auf den
   Seiten `datenschutz.html`, `privacy.html`, `impressum.html`, `legal.html` und in der App (Profil →
   Datenschutz und Impressum). Ohne sie lädt der Ablauf nichts hoch.
2. **Web-Adresse.** Beide Stores verlangen eine öffentliche Adresse für den Datenschutz. Die Seiten gehören zum
   Web-Build: `spiel.html` und `game.html` stellen das Spiel vor und enthalten die Hilfe, dazu kommen
   `datenschutz.html` und `impressum.html`. Sie liegen dort, wo die Live-Seite liegt. Vercel baut nur nach einer Freigabe neu (siehe `CLAUDE.md`).
   Eingetragen ist deshalb `https://murder-mystery-b.vercel.app` als `webadresse` in
   `store/recht/betreiber.json`. **Vor der ersten Veröffentlichung endgültig festlegen:** Die Adresse steckt in der App,
   denn QR-Code und Einladung führen Gäste auf diese Seite. Ändert sie sich später, laufen Einladungen aus alten
   App-Fassungen ins Leere. Der Name lässt sich bei Vercel unter Settings, Domains ändern, eine eigene Domain geht auch.
   Danach `webadresse` und den Anbieter als `webseite_hoster` eintragen (ohne Schrägstrich am Ende) und
   `python3 tool/store/rechtstexte.py` und `node tool/store/webseite.mjs` ausführen.
3. **Google Play.**
   - Entwicklerkonto anlegen (einmalig 25 US-Dollar) und die Identität bestätigen.
   - App anlegen: Name „Mordakte“, Standardsprache Deutsch, Spiel, kostenlos.
   - `bash store/schluessel_erzeugen.sh` auf dem eigenen Rechner ausführen. Danach baut der Ablauf `mordakte.aab`.
   - Das erste AAB von Hand in den internen Test laden, Google nimmt das erste Paket nicht über die Schnittstelle an.
   - Fragebögen ausfüllen: `datenangaben.md`, `altersfreigabe.md`.
   - Private Konten, die nach dem 13. November 2023 entstanden sind, brauchen vor der Freigabe einen geschlossenen
     Test mit mindestens 12 Personen über 14 Tage am Stück. Damit früh anfangen, das ist der längste Schritt.
     Einladung und Ablauf stehen in `testgruppe.md`.
   - Für spätere Uploads aus dem Ablauf: Dienstkonto mit Zugriff auf die Play Console, sein JSON als Secret
     `PLAY_SERVICE_ACCOUNT_JSON`.
   - **Android-Fernseher (kann später kommen).** Dieselbe App läuft auf Fernsehern mit Android TV und Google TV. In der Play
     Console unter „Erweiterte Einstellungen“, „Formfaktoren“ den Fernseher hinzufügen und der Prüfung zustimmen. Google
     sieht sich diese Fassung getrennt an, das Handy wartet nicht darauf. In den Store-Eintrag kommen dazu das TV-Banner
     (`images/tvBanner.png`) und mindestens ein Bild vom Fernseher (`images/tvScreenshots`, beides im Artefakt oder unter
     `build/store-bilder/play`). Danach darf in den Texten „im Browser“ bei der Großen Bühne weg.
4. **App Store.**
   - Apple Developer Program (99 US-Dollar im Jahr).
   - App in App Store Connect anlegen: Bundle-ID `de.codayweb.mordakte`, Name „Mordakte: Krimi-Abend“, Sprache Deutsch.
   - API-Schlüssel mit der Rolle **Admin** erzeugen (Users and Access → Integrations) und vier Secrets anlegen:
     `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` (der ganze Inhalt der `.p8`-Datei). Zertifikate
     und Profile legt Apple beim Export selbst an.
   - Fragebögen ausfüllen: `datenangaben.md`, `altersfreigabe.md`, Exportangabe zur Verschlüsselung, Händlerstatus
     nach dem Digital Services Act.
5. **Hochladen.** Actions → Store-Pakete → Run workflow, Haken bei **hochladen**. Play bekommt einen Entwurf im
   internen Test, Apple einen TestFlight-Build. Nichts davon ist öffentlich.
6. **Texte und Bilder.** Das Artefakt `store-bilder` in die Einträge laden, von Hand oder im Ordner `store/` mit
   `bundle exec fastlane android eintrag` und `bundle exec fastlane ios eintrag` (Bilder vorher nach
   `build/store-bilder/` entpacken).
7. **Server für Online-Abende.** Das Supabase-Projekt muss laufen. Im Gratis-Tarif pausiert es nach etwa sieben Tagen
   mit wenig Betrieb, dann findet kein Gerät mehr in einen Raum. Für den Launch braucht es einen bezahlten Tarif.

## Auf dem ersten echten Handy ausprobieren
Aufs Android-Handy kommt das Spiel schon vor dem Play Store: Das Artefakt `android-testfassung` der Aktion
„Store-Pakete“ enthält `mordakte-test.apk`. Datei auf dem Handy öffnen, dem Browser oder Dateimanager einmal das
Installieren erlauben, fertig. Eine neuere Testfassung ersetzt die alte, der Spielstand bleibt. Vor dem Installieren
aus dem Play Store muss sie herunter, denn der Store unterschreibt mit einem anderen Schlüssel.

Das sieht oder hört man im Emulator und im Simulator nicht:
- **iPhone auf stumm:** Lesen Erzähler und Figuren am Tisch vor, hört man sie trotzdem. Allein bleibt das Spiel stumm.
- **Eigene Musik läuft:** Ist der Ton im Profil aus, spielt sie beim Öffnen der App weiter.
- **Bildschirm bleibt an,** solange ein Abend offen ist, und geht in der Detektei wieder normal aus.
- **Anruf oder andere App mitten im Vorlesen:** Danach geht der Abend an derselben Stelle weiter, der Ton auch.
- **Druckfassung teilen (iPhone):** Oben im Teilen-Fenster steht der Name der Datei, nicht nur „PDF“ und die Größe.
- **Spielstand übertragen** (Profil): vom Handy auf ein zweites Gerät oder den PC und zurück.
- **Neues Handy (Android):** Mit eingeschalteter Google-Sicherung und Displaysperre ist der Spielstand nach dem
  Neuinstallieren wieder da. Die Sicherung läuft meist nachts, zum Ausprobieren `adb shell bmgr backupnow de.codayweb.mordakte`.
- **Stimmen eines Kapitels:** Beim ersten Öffnen laden sie, danach klingen sie auch im Flugmodus.
- **QR-Code:** Ein zweites Handy scannt ihn mit der normalen Kamera und landet im Raum. Ist die App dort installiert, führt
  „In der App öffnen“ mit demselben Raumcode hinein.
- **App-Symbol lange drücken:** Mitspielen, Neuer Abend und, wenn einer bereitliegt, Abend fortsetzen.
- **App im Hintergrund vergessen:** Räumt das Handy sie weg, öffnet sie danach wieder dieselbe Seite.
- **Zurück-Geste (Android):** Von überall geht es Schritt für Schritt zurück, erst auf der Startseite schließt sie das Spiel.
  Auf einer Karte schließt sie zuerst das offene Fenster, dann fragt ein Hinweis nach.
- **Sprache in den Einstellungen des Handys:** Android ab 13 unter „Apps“, Mordakte, „Sprache“; iPhone unter „Apps“,
  Mordakte, „Bevorzugte Sprache“ (steht dort nur, wenn das iPhone mehr als eine Sprache kennt). Das Spiel wechselt mit, und
  auf Android steht dort umgekehrt auch, was man im Profil gewählt hat.
- **Handy kippen:** Räume und Figuren wandern leicht gegeneinander, ohne zu ruckeln.
- **Zu mehreren vor Gericht** (Startseite, „Gemeinsam ermitteln“): Die Verhandlung ist auf allen Handys gleich weit, auch wenn
  eines kurz gesperrt war oder das WLAN gewechselt hat. Wer eine Karte antippt, hält sie bei den anderen hoch.
- **Wärme und Akku** nach einer Stunde auf der Karte, flüssiges Laufen auf einem älteren Gerät.

## Stimmen, die Handys nachladen
Ab 200 MB fragen beide Läden bei mobilen Daten nach, ab 500 MB nimmt Google Play das Basismodul nicht mehr an
([Google](https://support.google.com/googleplay/android-developer/answer/9859372), nachgelesen am 25.12.2026). Die Stimmen
der langen Geschichte, von vier Akten (Nachtexpress, Sendeschluss, Abendfrieden, Siegel), der Tagesfälle und alle
englischen bleiben deshalb aus der Handy-App heraus: Beim Öffnen holt sie die App aus dem Netz
(`lib/geraet/stimmlager.dart`), von der eigenen Ablage oder, solange keine eingetragen ist, von der Web-Fassung.
- **Neues Kapitel:** seine Ordner in `pubspec.yaml` mit `platforms: [web, windows, linux, macos]` eintragen, dann
  `python3 tool/stimmen/liste.py`. Nach jeder neuen Aufnahme wieder, ein Test erinnert daran.
- **Reihenfolge beim Veröffentlichen:** zuerst die Ablage (oder die Web-Fassung) mit denselben Stimmen, dann die App. Fehlt
  eine Aufnahme im Netz oder ist sie dort eine andere, liest die Stimme des Geräts.
- **Verkehr:** Wer alles auf Deutsch spielt, lädt rund 450 MB. Der Gratis-Tarif von Vercel enthält 100 GB im Monat, danach
  [kann die ganze Seite pausieren](https://vercel.com/docs/limits/fair-use-guidelines), und Medien für andere Anwendungen
  auszuliefern ist dort ausdrücklich nicht vorgesehen. Das wären gut zweihundert Leute. **Vor dem Launch gehört deshalb
  eine eigene Ablage her.**

### Eigene Ablage einrichten (einmal, etwa eine halbe Stunde)
Gut passt [Cloudflare R2](https://developers.cloudflare.com/r2/pricing/): Ausliefern kostet dort nichts, bis 10 GB liegen
umsonst, gebraucht werden 0,7 GB. Es geht auch jeder andere Speicher mit öffentlicher Adresse.
1. Bei Cloudflare ein Konto und unter „R2“ einen Bucket anlegen, dort unter „Settings“ eine eigene Domain verbinden
   (die Adresse auf `r2.dev` ist nur zum Ausprobieren gedacht und wird gedrosselt).
2. `python3 tool/stimmen/ablage.py` stellt alles nach `build/stimmen/`. Den Inhalt hochladen, zum Beispiel mit
   `rclone copy build/stimmen <ziel>:<bucket> --ignore-existing`. Nie etwas löschen: Jede Datei trägt ihre Prüfsumme im
   Namen, und eine ältere App sucht weiter ihre eigenen Aufnahmen.
3. In `store/recht/betreiber.json` die Adresse als `stimmenadresse` und den Anbieter als `stimmen_hoster` eintragen, dann
   `python3 tool/store/rechtstexte.py`. Damit zieht auch der Datenschutztext nach.
Mit eigener Ablage bekommen Handys auch die englischen Kapitelstimmen (107 MB, `ablage.json`), die der Web-Fassung fehlen.
Bei neuen Aufnahmen Schritt 2 vor dem Veröffentlichen der App wiederholen.

## Einladungen direkt in der App öffnen
Der QR-Code führt in den Browser, dort steht „In der App öffnen“ (`mordakte://app/beitreten?raum=…`). Damit das Handy ohne
Umweg die App nimmt, muss die Web-Adresse die App kennen. Das geht erst mit den Signaturen beider Läden:
- Android: `/.well-known/assetlinks.json` mit dem SHA-256 aus der Play Console (App-Signatur) und im Manifest ein
  `intent-filter` mit `android:autoVerify="true"` für die Web-Adresse
- iPhone: `/.well-known/apple-app-site-association` mit der Team-ID und die Berechtigung „Associated Domains“
Die App versteht die Web-Adresse schon (`AppAdresse` in `lib/geraet/schnellstart.dart`).

## Selbst bauen
- App-Symbole, Startbilder und Web-Icons: `node tool/store/icons.mjs`, für den Rechner danach `node tool/steam/icons.mjs`
  (Zeichnung in `tool/store/zeichen.mjs`, die Figur malt `flutter test tool/bild/zeichen_test.dart`)
- Screenshots und Funktionsgrafik: `node tool/store/bilder.mjs`. Die Szenen kommen aus `tool/bild/store_bild_test.dart`, einen
  Web-Build braucht es nicht. `--nur verhoer,karte` zeichnet einzelne Motive neu, `--nur-setzen` nur die Überschriften.
- Vorschauvideo (28 Sekunden, deutsch und englisch, hochkant für den App Store, quer für Play und die Webseite):
  `node tool/store/film.mjs`. Die Szenen stehen in `tool/bild/store_film_test.dart`, Reihenfolge, Titel und Musik oben in
  `film.mjs`; `--webseite` erneuert auch die stummen Schleifen der Webseite. Hochkant-Filme in App Store Connect von
  Hand bei den Screenshots (iPhone 6,9 Zoll) hochladen, fastlane kann das nicht. Play verlangt ein YouTube-Video:
  Quer-Film hochladen, öffentlich oder nicht gelistet, ohne Werbung und ohne Altersbeschränkung, dann den Link als
  einzige Zeile in `metadata/android/<sprache>/video.txt` ablegen.
- Webseite zum Spiel: Texte in `tool/store/webseite_texte.mjs`, dann `node tool/store/webseite.mjs`; mit `--bilder` setzt es
  auch die Handybilder neu, aus den Szenen von `bilder.mjs`
- Play-Paket: `bash tool/ci/build_aab.sh`, iOS-Archiv (nur auf dem Mac): `bash tool/ci/build_ios_store.sh`

`test/store/store_texte_test.dart` prüft Längen, Tonregeln, die Zahl der Akten in den Beschreibungen, dass kein Täter
genannt wird und dass die Rechtstexte zum Quelltext passen.

### Absturzberichte lesen

Play Console und App Store Connect zeigen bei einem Absturz aus dem Dart-Teil nur Adressen. Die Tabellen dazu liegen neben jedem Paket im Artefakt (`symbole/`) und werden dort nach 30 Tagen gelöscht. Beim Veröffentlichen einer Version deshalb den Ordner herunterladen und aufheben. Lesen geht so:

```bash
flutter symbolize -i bericht.txt -d symbole/app.android-arm64.symbols
```

## Sprachen
Das Spiel gibt es auf Deutsch und Englisch, beide Läden bekommen beides. Bilder und Filme nehmen das Spiel in der
jeweiligen Sprache auf. Die englischen Titel der Akten stehen in `content/sprachen/en/gemeinsam.json`, der Test in
`test/store` vergleicht damit. Kommt eine Sprache dazu, an diesen Stellen ergänzen:
- `ios/Runner/Info.plist`: Kürzel unter `CFBundleLocalizations`, sonst nennt der App Store die Sprache nicht
- `metadata/android/<sprache>/` und `metadata/ios/<sprache>/`
- `tool/store/webseite_texte.mjs`, `bilder.mjs`, `film.mjs`, danach neu aufnehmen

## Angabe zu KI
Steam verlangt sie (`steam/inhaltsumfrage.md`). Bei Google Play gilt die Regel zu KI-Inhalten für Apps, die während der
Nutzung Inhalte erzeugen, das tut Mordakte nicht. Ein Pflichtfeld für vorab erzeugte Inhalte war im Dezember 2026 weder
bei Google noch bei Apple zu finden. Dieselbe Aussage wie bei Steam steht darum auf der Webseite unter „Hilfe“ und in den
Prüfhinweisen für Apple. Fragt ein Formular danach, denselben Text nehmen. Ändert sich eine Stelle, alle drei anpassen.

## Am Fernseher
Die App merkt selbst, dass sie auf einem Fernseher läuft (`lib/geraet/fernseher.dart`). Dann beginnt sie auf der Großen
Bühne, von dort geht es mit „Ohne Handys spielen“ zu allen anderen Spielen.
- **Fernbedienung:** Kreuz, OK und Zurück reichen. OK gedrückt halten führt in einer Szene zu Notizbuch und Karte (am
  Controller X). Zurück führt aus einer Aufgabe zuerst zu ihren Knöpfen. Namen schreibt man auf der Schreibmaschine des Spiels.
- **Controller:** geht am Fernseher, am Android-Gerät und am iPhone oder iPad genauso wie am PC.
- **Ausprobieren:** `mordakte-test.apk` läuft auch auf dem Fernseher, etwa über einen USB-Stick und eine Dateimanager-App.
  Am Rechner zeigt `--dart-define=MORDAKTE_FERNSEHER=true` dieselbe Ansicht. Bilder jeder Seite macht
  `WEG=/hotel flutter test --no-pub tool/bild/fernseher_test.dart`.
- **Probelauf:** Die Aktion „Abend auf Android“ bedient die App auf einem nachgebauten Fernseher nur mit der Fernbedienung.
- Bilder für den Store: `bash tool/store/fernseher.sh`, danach setzt `node tool/store/bilder.mjs --nur-setzen` sie dazu.
- Am Fernseher verschickt man nichts. Statt des Teilen-Fensters kommt ein Quadrat, das die Handykamera liest.

## Anforderungen der Stores (Stand Dezember 2026)
- Play, Fernseher: Banner mit dem Namen, alles mit dem Kreuz erreichbar, Zurück führt hinaus, kein Browserfenster, 64 Bit und
  16-KB-Seiten seit August 2026 (https://developer.android.com/docs/quality-guidelines/tv-app-quality).
- Play: Zielversion Android 16 (API 36) seit dem 31. August 2026, 16-KB-Seiten. Der Ablauf prüft beides.
- Apple: Build mit dem iOS-26-SDK oder neuer; ab April 2027 mit dem iOS-27-SDK. Der Ablauf nimmt das neueste stabile Xcode
  auf dem Runner und prüft das SDK.
- Apple: Screenshots für iPhone 6,9 Zoll und iPad 13 Zoll genügen, kleinere Größen leitet der Store ab.
