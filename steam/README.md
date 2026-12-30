# Mordakte auf Steam

Der Weg vom Konto bis zur Veröffentlichung. Alles, was ohne Konto geht, liegt fertig in diesem Ordner.

| Was | Wo |
|---|---|
| Bilder für Shop und Bibliothek | `steam/bilder/` (neu zeichnen: `tool/steam/bilder.mjs`) |
| Screenshots, 1920 × 1080 | `node tool/steam/screenshots.mjs` nach einem Web-Build |
| Vier Filme, 1920 × 1080: Trailer (59 s), Spielszenen (53 s), Partyspiele (51 s), Kapitelanfänge (65 s) | `node tool/steam/trailer/bauen.mjs`, `spielszenen.mjs`, `partyspiele.mjs`, `kapitelanfaenge.mjs`, Ergebnis in `build/trailer/` |
| Texte für die Shopseite, Deutsch und Englisch | `steam/texte/` |
| Antworten für Inhaltsumfrage, KI-Angabe und Alter | `steam/inhaltsumfrage.md` |
| Builds für Windows, Linux/Steam Deck und macOS | Lauf „PC-Builds (Steam)“ in GitHub Actions |

## Zeitplan

Steam gibt drei Fristen vor. Sie laufen teils nebeneinander, darum zuerst das Konto.

1. **Konto:** [partner.steamgames.com](https://partner.steamgames.com) → Verträge unterschreiben, Bank- und Steuerdaten
   angeben. Die Prüfung der Steuerdaten kann bis zu 30 Tage dauern.
2. **Gebühr:** 100 $ je Spiel. Danach vergehen mindestens **21 Tage**, bis das Spiel erscheinen darf.
3. **Shopseite:** Prüfung 1 bis 5 Tage, danach mindestens **2 Wochen** öffentlich als „Demnächst“.
4. **Build:** noch einmal 1 bis 5 Tage Prüfung vor der Veröffentlichung.

Ab der Zahlung dauert es also mindestens gut drei Wochen. Quelle: Steamworks, „Onboarding“ (Stand 22. Dezember 2026).

## Termine 2027, die passen

Stand 23. Dezember 2026, Quelle: Steamworks, „Upcoming Steam Events“. Vor der Anmeldung dort noch einmal nachsehen.

| Aktion | Zeit | Was dafür nötig ist |
|---|---|---|
| [Couch Co-Op Fest](https://partner.steamgames.com/doc/marketing/upcoming_events/themed_sales/couch_coop_2027) | 8. bis 15. Februar | In Steamworks „Co-Op → Local“ gesetzt und angemeldet. Auch Spiele, die erst „Demnächst“ sind, dürfen mitmachen. |
| [Next Fest](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest) | 14. bis 21. Juni | Nur für Spiele, die noch nicht erschienen sind, mit spielbarer Demo. Jedes Spiel darf ein einziges Mal. Die Ausgabe im Februar fällt aus. |

**Empfehlung:** auf das Couch Co-Op Fest zielen. „Ein Gerät reihum“ ist gemeinsames Spiel an einem Rechner. Steam verlangt, dass
die Leute dabei zusammenarbeiten, und sagt nichts über Spiele, bei denen man das Gerät weitergibt. Darum vorher über „Need
Help?“ in Steamworks fragen, ob Mordakte zählt. Wegen der Fristen oben müsste das Konto spätestens Anfang Januar stehen. Wer
„Co-Op → Local“ setzt, bekommt Remote Play Together automatisch dazu: danach von Hand ausschalten (Grund siehe „Funktionen“).

## Shopseite einrichten

- **Name:** Mordakte · **Entwickler und Publisher:** wie im Vertrag · **Preis:** kostenlos (keine Käufe, keine Werbung)
- **Texte:** `texte/kurzbeschreibung.de.txt`, `texte/beschreibung.de.txt`, dieselben für Englisch (`.en.txt`)
  In der Beschreibung stehen sechs Schleifen aus dem Spiel, je Sprache eigene. Erst die GIFs aus `bilder/beschreibung/` im Editor der Seite
  hochladen (Englisch aus `bilder/beschreibung/en/`), dann den Text einfügen. Neu aufnehmen:
  `node tool/steam/trailer/schleifen.mjs`, für Englisch mit `SPRACHE=en` davor.
- **Sprachen:** Deutsch und Englisch ankreuzen (Oberfläche und Untertitel). Keine Sprachausgabe ankreuzen: Der Erzähler spricht,
  die Figuren aber nicht überall. Steam meint damit vollständig vertonte Spiele.
- **Genres:** Adventure, Gelegenheitsspiel
- **Tags:** Detektivspiel, Mystery, Ermittlung, Krimi, Partyspiel, Koop, Online-Koop, Einzelspieler, Lokaler Mehrspieler,
  Social Deduction, Geschichte, Textlastig, Entscheidungen mit Konsequenzen, Point & Click, Isometrisch, Noir,
  Atmosphärisch, Rätsel, Gelegenheitsspiel, Würfel
- **Funktionen:** Einzelspieler, Online-Koop, Koop an einem Gerät („Local“), Steam Cloud. Remote Play Together danach
  ausschalten: Dort sähen alle die geheimen Rollen.
- **Controller:** volle Unterstützung (Xbox). Vor dem Ankreuzen einmal mit einem echten Controller durchspielen.

**Barrierefreiheit** ([Merkmale bei Steam](https://partner.steamgames.com/doc/accessibility_features), nach denen Leute im
Shop filtern können). Ankreuzen, was wirklich stimmt:

| Merkmal | Ankreuzen? | Warum |
|---|---|---|
| Save Anytime | ja | Jeder Schritt wird gespeichert, „Pause → Später weiterspielen“ geht überall. Online liegt der Stand beim Gastgeber. |
| Custom Volume Controls | ja | Musik, Erzähler, Geräusche und Atmosphäre einzeln, im Profil und in der Pause |
| Adjustable Text Size | ja | „Größe der Schrift und Karten“ von 85 bis 130 Prozent, dazu „Klare Schrift“ statt Schreibmaschine und Handschrift |
| Camera Comfort | ja | „Weniger Bewegung“ kürzt Blenden und Fahrten und schaltet das Flackern ab. Wackelnde Kamera gibt es nicht. |
| Keyboard Only, Mouse Only | ja | Beides trägt durch einen ganzen Abend |
| Touch Only | ja | Dieselbe Bedienung wie am Handy; einmal am Steam Deck nachsehen |
| Playable without Quick Time Events | ja | Im Krimi gibt es keine. „Auf Sendung“ und „Kurbel und Klavier“ gehen nach Takt, lassen sich aber geduldig stellen, das Klavier spielt auf Wunsch von selbst |
| Playable at Your Own Pace | ja | Die Rundenuhr erinnert nur und lässt sich anhalten |
| Narrated Game Menus, Playable without Vision | nein | Knöpfe sind für Bildschirmleser beschriftet, mit einem echten hat es am PC aber noch niemand geprüft |
| Color Alternatives, Contrast Controls, Captions, Subtitle Options | nein | Nicht einstellbar. Alles Gesprochene steht immer auch als Text da. |
| Adjustable Difficulty, Stereo Sound, Surround Sound, Chat | nein | Gibt es nicht |

| Bild in Steamworks | Datei in `bilder/` |
|---|---|
| Header Capsule | `header_920x430.png` |
| Small Capsule | `small_capsule_462x174.png` |
| Main Capsule | `main_capsule_1232x706.png` |
| Vertical Capsule | `vertical_capsule_748x896.png` |
| Page Background | `seitenhintergrund_1438x810.jpg` |
| Library Capsule | `library_capsule_600x900.png` |
| Library Header | `library_header_920x430.png` |
| Library Hero | `library_hero_3840x1240.png` |
| Library Logo | `library_logo_1280x720.png` |
| Community Icon | `community_icon_184.jpg` |
| Event: Cover Image / Header Image | `ereignis_titelbild_800x450.png` / `ereignis_kopf_1920x622.png` |

**Ankündigungen:** In `texte/ankuendigungen/` liegen zwei Beiträge auf Deutsch und Englisch, einer für den Tag, an dem die
Shopseite öffentlich wird, und einer für den Start. Der zweite nennt neun Akten. Beide sind Entwürfe: Erst lesen, dann
unter Community → Events & Announcements einsetzen.

**Trailer:** Ohne mindestens einen Trailer lässt Steam die Veröffentlichung nicht zu. Verlangt sind 1920 × 1080, 30 oder
60 Bilder je Sekunde, H.264 mit AAC und mindestens 5.000 Kbit/s. `bauen.mjs` spielt dreizehn Szenen im echten Spiel nach, Bild
für Bild, und schneidet sie auf unsere Musik. Szenen, Texte und Kamerafahrten stehen in `tool/steam/trailer/szenen.dart`;
`node tool/steam/trailer/bauen.mjs 11_anklage` nimmt nur eine Szene neu auf, `… schnitt` schneidet nur. Für Englisch steht `SPRACHE=en` davor. Der Täter darf nie zu
sehen sein. `spielszenen.mjs` und `partyspiele.mjs` arbeiten genauso, ihre Szenen stehen in den gleichnamigen `.dart`-Dateien.
Reihenfolge auf der Shopseite: Trailer, Spielszenen, Partyspiele. `NEBENEINANDER=1` davor nimmt eine Szene nach der anderen auf,
wenn nur wenig Speicher frei ist.

**Soundtrack (freiwillig):** Drei Teile mit 22, 20 und 27 Stücken liegen als MP3 und FLAC fertig bereit. Steam führt es als eigene
[Soundtrack-App](https://partner.steamgames.com/doc/store/application/soundtrackapp), angelegt über das Spiel in Steamworks.
MP3 ist Pflicht, FLAC eine freiwillige zweite Ablage, dazu das Titelbild. Zu entscheiden: kostenlos beilegen oder verkaufen.
Das Spiel selbst ist kostenlos und ohne Käufe, dazu passt ein kostenloses Album besser.

**Systemanforderungen**

| | Windows | Linux / SteamOS | macOS |
|---|---|---|---|
| System | Windows 10, 64 Bit | Ubuntu 22.04 oder SteamOS 3 | macOS 12 |
| Arbeitsspeicher | 4 GB | 4 GB | 4 GB |
| Grafik | DirectX 11 | OpenGL 3.3 | Metal |
| Speicherplatz | 2 GB | 2 GB | 2 GB |

## Wenn sich das Spiel ändert

- **Neue Kapitel oder Akten:** Die Zahl steht in `texte/` (Beschreibung, Kurzbeschreibung, Ankündigung zum Start) und im
  Trailer in der Szene `12_akten`. Danach `inhaltsumfrage.md` vergleichen.
- **Neues Aussehen:** Screenshots je Sprache aufnehmen: `flutter build web --release --no-web-resources-cdn`, dann
  `node tool/steam/screenshots.mjs`. Für Englisch beim Bauen `--dart-define=SPRACHE=en` dazu und
  `SPRACHE=en node tool/steam/screenshots.mjs`. Trailer und Schleifen brauchen keinen Build.

## Builds hochladen

Einmalig in Steamworks:

1. **Depots** anlegen: App-ID + 1 (Windows), + 2 (Linux), + 3 (macOS).
2. **Startoptionen:** `mordakte.exe` (Windows), `mordakte` (Linux), `Mordakte.app` (macOS).
3. **Zweig `intern`** mit Passwort anlegen. Dorthin lädt der Lauf hoch; öffentlich wird ein Build nur von Hand.
4. **Eigenes Steam-Konto nur für Builds** anlegen, Rechte „Edit App Metadata“ und „Publish App Changes To Steam“.

Einmalig in GitHub (Settings → Environments → `steam`):

| Art | Name | Inhalt |
|---|---|---|
| Variable | `STEAM_APP_ID` | die App-ID |
| Secret | `STEAM_BENUTZER` | Name des Build-Kontos |
| Secret | `STEAM_CONFIG_VDF` | `base64 -w0 config.vdf` nach einer Anmeldung mit SteamCMD und Steam Guard |

**Webfassung gehört dazu:** Der QR-Code der Lobby führt Gäste am Handy zur Webfassung (Adresse in
`store/recht/betreiber.json`), sie spielen ohne Installation mit. Web und Steam-Build müssen vom selben Stand sein, sonst
lehnt das Spiel den Beitritt ab.

Danach: Actions → „PC-Builds (Steam)“ → Run workflow → „Fertige Builds zu Steam hochladen“ ankreuzen.

**macOS** braucht für Steam eine Signatur und Notarisierung von Apple (Apple Developer Program, 99 $ im Jahr). Bis
dahin nur Windows und Linux veröffentlichen und das macOS-Depot weglassen.

## Steam Cloud

Application → Steam Cloud, 1 MB und 10 Dateien je Person, dann Auto-Cloud:

| Root | Unterordner | Muster | System |
|---|---|---|---|
| WinAppDataRoaming | `codayweb/Mordakte` | `shared_preferences.json` | alle (Cross-Platform) |

1 MB reicht weit (gemessen 2026-12-23): Ein ganzer Abend mit 20 Personen belegt 8 KB, ein kleiner Online-Abend 4 KB.

Root Override: Original `WinAppDataRoaming`, System Linux, neuer Root `LinuxXdgDataHome`, Pfad ersetzen durch
`de.codayweb.mordakte`. macOS bleibt draußen: Dort liegt der Spielstand in einem anderen Format.

Daneben legt das Spiel `shared_preferences.sicher.json` ab, die letzte lesbare Fassung. Bricht das Speichern durch
einen Absturz oder einen leeren Akku ab, holt es sie beim nächsten Start zurück (`lib/app/spielstand_sicherung.dart`).
Diese Datei gehört nicht in die Cloud.

## Steam Deck

- Das Spiel erkennt den Controller selbst und zeigt A, B, X und Y statt der Tasten. In Steam Input die Vorlage
  „Gamepad“ lassen, keine eigene Belegung nötig.
- Namen und Raumcode tippt man mit A in einem Textfeld auf der Schreibmaschine des Spiels (`lib/app/schreibmaschine.dart`).
  Sie braucht weder Steam noch dessen Bildschirmtastatur. X löscht, Y macht ein Leerzeichen, Start schickt ab.
- 1280 × 800 ist das Entwurfsmaß des breiten Layouts.
- Nach dem ersten Upload auf einem Deck prüfen und in Steamworks die Prüfung für „Deck Verified“ anfordern.

## Wenn jemand einen Fehler meldet

Das Spiel schreibt am PC mit, was schiefgeht: `protokoll.txt` vom laufenden Start, `protokoll-vorher.txt` vom Start davor.
Im Profil öffnet „Protokoll zeigen“ den Ordner. Die erste Zeile nennt Version, Nummer des Baus und Commit. Verschickt wird
nichts von selbst (`lib/app/protokoll.dart`).

## Vor der Veröffentlichung

- [ ] Build auf dem Zweig `intern` installiert und auf Windows einen Abend zu Ende gespielt
- [ ] Mit einem echten Controller gespielt, wenn möglich auch auf dem Steam Deck
- [ ] Online-Abend zwischen zwei Rechnern. Der kostenlose Supabase-Dienst pausiert nach etwa einer Woche ohne Nutzung;
      für den Start auf einen Bezahltarif wechseln
- [ ] Webfassung vom selben Stand veröffentlicht, QR-Code der Lobby mit einem Handy probiert
- [ ] `texte/` und `inhaltsumfrage.md` gelesen und bestätigt
- [ ] Soundtrack: kostenlos beilegen, verkaufen oder weglassen entschieden
- [ ] Bilder, Screenshots und Trailer hochgeladen, Shopseite seit zwei Wochen öffentlich
