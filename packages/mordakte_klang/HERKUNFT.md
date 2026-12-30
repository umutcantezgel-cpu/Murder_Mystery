# Herkunft und Rechte: Musik und Klang

Alles in `assets/klang` ist eigens für „Mordakte“ entstanden. Musik,
Atmosphären und Geräusche kommen ohne fremde Aufnahmen, Samples, Loops,
Soundfonts, MIDI-Dateien oder Presets aus und damit ohne fremde Lizenzen,
Gebühren oder Pflichten zur Namensnennung. Die Erzählerstimme spricht ein freies
Sprachmodell, das genannt werden muss (siehe unten). Alle Dateien dürfen mit dem
Spiel verkauft, gestreamt und in Trailern benutzt werden.

| Was | Dateien | Quelle |
| --- | --- | --- |
| Geräusche | `*.ogg` | `packages/mordakte_klang/lib/src/musik/geraeusche.dart` |
| Atmosphären | `musik/atmo_*.ogg` | `…/musik/atmosphaeren.dart` |
| Stimmengewirr | `musik/atmo_fest.ogg`, `musik/atmo_tafel.ogg` | gemischt mit `werkstatt/gaeste.py` aus eigenen Kapitelstimmen (siehe Stimmen) und Geräuschen von oben |
| Klänge mit Ort auf der Karte | `musik/quelle_*.ogg` | `…/musik/quellen.dart` |
| Laute aus der Ferne | `musik/fern_*.ogg` | `…/musik/ferne.dart` |
| Geräusche in vorgelesenen Szenen | `musik/szene_*.ogg` | `…/musik/szenen.dart` |
| Musik | `musik/musik_*.ogg` | Partituren in `…/musik/stuecke/` |
| Einsätze | `musik/stich_*.ogg`, `musik/ende_*.ogg` | `…/musik/stuecke/stiche.dart`, für die große Geschichte `geschichte.dart` |
| Erzähler und Figuren | `stimme/<akte>/*.ogg` | Erzähltexte, Aussagen und Gespräche der Akten, gesprochen mit `werkstatt/stimme.py` |
| Fall des Tages | `stimme/tagesfall/*.ogg`, `stimme/en/tagesfall/*.ogg` | Kurzfälle aus `content/tagesfall/faelle.json`, gesprochen mit `werkstatt/stimme.py`; wer wen spricht, steht unter `tagesfall` in `werkstatt/besetzung.json` |
| Kapitel der langen Geschichte | `stimme/<akte>_<nr>/zeilen.band`, ebenso unter `stimme/en/` | Kapiteltexte aus `content/ermittlung`, gesprochen mit `werkstatt/stimme.py`, alle Zeilen eines Kapitels in einer Datei; Besetzung unter `kapitel` in `werkstatt/besetzung.json`, Geräusche in `werkstatt/kapitelklang.json` |
| Vorgelesene Zustellungen | `stimme/post_<akte>/zeilen.band`, ebenso unter `stimme/en/` | Texte aus `content/geschichte/zustellungen.json`, gesprochen mit `werkstatt/stimme.py post`; Besetzung unter `post` |
| Wachen der Nachteinsätze | `stimme/wachen_<haus>/zeilen.band`, ebenso unter `stimme/en/` | Sätze aus `assets/klang/wachrufe.json`, gesprochen mit `werkstatt/stimme.py wachen`; Besetzung unter `wachen` |
| Gesprochene Einladungen | `einladung/*.mp3` | Texte in `werkstatt/einladungen.json`, gemischt mit `werkstatt/einladung.py` aus Stimme, Geräuschen und Musik von oben |
| Tonprobe und Zeitansagen | `stimme/*_de.ogg`, `stimme/*_en.ogg` | Texte in `werkstatt/ansagen.json`, gesprochen vom Erzähler, zusammengestellt mit `werkstatt/ansagen.py` |

Wo in einer vorgelesenen Szene ein Geräusch fällt, steht in `werkstatt/einsaetze.json`; `werkstatt/einsaetze.py`
sucht das Wort in der Aufnahme und die Pause danach. Nach neuen Aufnahmen dieser Szenen das Skript noch einmal
laufen lassen, sonst bleiben die Geräusche dort aus.

## Wie sie entstehen

- **Komposition:** Neue Stücke, als Partituren im Quelltext notiert. Kein Stück
  zitiert oder bearbeitet ein vorhandenes Werk; die eine gemeinfreie Melodie in einem
  Geräusch steht unten beim Fernsehstudio. Gemeinsames Motiv: Grundton,
  kleine Terz, große Septime, Quinte.
- **Klang:** Instrumente, Räume und Geräusche werden aus Formeln berechnet
  (`instrumente.dart`, `pult.dart`, `geraeusche.dart`). Gleicher Quelltext,
  gleicher Klang; der Zufall hat feste Samen.
- **Werkzeuge:** Dart (BSD-3-Clause) rechnet, ffmpeg mit libvorbis packt.
  OGG Vorbis ist frei von Lizenzgebühren, MP3 seit dem Ablauf der Patente 2017 auch. Beide Werkzeuge stellen keine
  Ansprüche an die erzeugten Dateien. Die App spielt mit `flutter_soloud` ab
  (MIT; SoLoud selbst: zlib/libpng).
- **KI:** Partituren und Klangformeln wurden mit KI-Unterstützung (Claude)
  geschrieben. Stores, die danach fragen (Steam: Abschnitt „KI-Inhalte“ der
  Inhaltsumfrage), bekommen das so angegeben.

## Die Erzählerstimme

Gesprochen werden die festen Erzähltexte aus `content/party/<akte>/texte/erzaehler-*.json`,
die Hinweise (`bonus.json`), die Nachspiele, „Dein Moment“ (`einfluss.json`),
Vorspiel und Morgen des langen Abends und das Erzählerheft des Kammerspiels auf
Papier, auf Englisch deren Übersetzung aus `content/sprachen/en/`. In den
Tat-Moment des Kammerspiels sind Geräusche aus derselben Werkstatt gemischt.

| Baustein | Lizenz | Was daraus folgt |
| --- | --- | --- |
| Programm [Pocket TTS](https://github.com/kyutai-labs/pocket-tts) 4.0.1 von Kyutai | MIT | nur Werkzeug, liegt dem Spiel nicht bei |
| Sprachmodell [`kyutai/pocket-tts-without-voice-cloning`](https://huggingface.co/kyutai/pocket-tts-without-voice-cloning), Fassungen `german` und `english` | CC BY 4.0 | Kyutai wird in der Lizenzliste der App genannt (`lib/main.dart`) |
| Stimme „javert“ aus dem [Unmute Voice Donation Project](https://huggingface.co/kyutai/tts-voices) (`voice-donations/Butter.wav`) | CC0 | für Sprachmodelle gespendet, frei verwendbar |
| Stimme „marius“ aus demselben Projekt (`voice-donations/Selfie.wav`), die dunkle Stimme der eigenen Figur (`ich_dunkel`); die helle ist „fantine“ aus dem VCTK-Korpus, anderthalb Halbtöne höher | CC0, CC BY 4.0 | für Sprachmodelle gespendet, frei verwendbar |

Im Solo-Spiel sprechen die Figuren ihre Aussagen (`gespraeche-*.json`) selbst.
In den Gesprächen auf der Karte (`content/erzaehlung/<akte>/gespraeche.json`)
liest der Erzähler, und die Figur spricht, was in Anführungszeichen steht. Im
Schlosskeller rufen die Rollen der App ihre Sätze zu den Folgen selbst dazwischen.
Wer wen spricht, steht in `werkstatt/besetzung.json`:

| Stimmen | Herkunft | Lizenz | Was daraus folgt |
| --- | --- | --- | --- |
| anna, azelma, charles, eponine, eve, fantine, george, jane, mary, michael, paul, vera | [CSTR VCTK Corpus](https://datashare.ed.ac.uk/handle/10283/3443), Universität Edinburgh, für Sprachsynthese aufgenommen | CC BY 4.0 | wird in der Lizenzliste der App genannt |
| estelle | eigene Aufnahme von Kyutai (`unmute-prod-website/developpeuse-3.wav`) | CC0 | frei verwendbar |

Gewählt sind nur Stimmen, die für Sprachsynthese aufgenommen oder gespendet
wurden. Nicht verwendet: „cosette“ und „jean“ (Expresso und EARS, nur nicht
kommerziell), „daan“ (LibriVox), „giovanni“, „lola“, „rafael“ und „juergen“
(Herkunft unklar).

- Die Nutzungsregeln des Modells verbieten Täuschung und das Nachahmen echter
  Menschen. Die Stimme erzählt hier eine erfundene Geschichte und gibt sich als
  niemand aus.
- Andere deutsche Stimmen fielen weg: „juergen“ hat keine erkennbare Herkunft,
  Piper „thorsten“ baut auf einem Modell mit Forschungslizenz auf.
- Auf Englisch erzählt dieselbe Stimme. Die freien LibriVox-Stimmen des Modells
  („peter_yearsley“ und andere) sind zwar CC0, gehören aber namentlich bekannten
  Menschen, die ihre Stimme nicht für Sprachmodelle gespendet haben.
- Eine Spracherkennung (Whisper large-v3-turbo, MIT) schreibt jede Aufnahme
  zurück; was vom Text abweicht, wird neu gesprochen.
- Die Aufnahmen sind KI-erzeugt. Stores, die danach fragen, bekommen das so
  angegeben.
- Ändert sich ein Text, schweigt seine Aufnahme (Prüfsumme in
  `stimme/index.json`), und die Stimme des Geräts springt ein, wo es eine gibt.

## Neu backen

```sh
dart run packages/mordakte_klang/bin/backen.dart              # alles
dart run packages/mordakte_klang/bin/backen.dart geraeusche   # nur Geräusche
dart run packages/mordakte_klang/bin/backen.dart ravensmoor   # ein Stück
```

## Die Stücke

| Datei | Titel | Tonart | Wann |
| --- | --- | --- | --- |
| `musik_detektei` | Nach Mitternacht | d-Moll | Detektei, Akten, Sammlung, Profil |
| `musik_schlosskeller` | Geisterwalzer | c-Moll | Akte Schlosskeller |
| `musik_gewoelbe` | Passacaglia auf Schartenfels | g-Moll | Akte Gewölbe |
| `musik_ravensmoor` | Die Standuhr | h-Moll | Akte Ravensmoor |
| `musik_nachtexpress` | Schlafwagen-Swing | e-Moll | Akte Nachtexpress |
| `musik_blue_palm` | Zimmer 7 | fis-Moll | Akte Blue Palm |
| `musik_sendeschluss` | Bitte warten | f-Moll | Akte Sendeschluss 1961 |
| `musik_abendfrieden` | Ruheprobe | a-Moll | Akte Mord im Abendfrieden |
| `musik_siegel` | Tal des Mondes | b-Moll | Akte Das rote Siegel |
| `musik_zartbitter` | Vierhundert Nikoläuse | D-Dur und h-Moll | Akte Zartbitter 1908 |
| `musik_maskenball` | Zwanzig Minuten Sonne | g-Moll und G-Dur | Akte Letzter Tanz 1764 |
| `musik_anklage` | Anklage | d-Moll | Anklage |
| `musik_finale` | Finale | d-Moll | Finale |
| `musik_aufloesung` | Der Regen lässt nach | D-Dur | richtig angeklagt |
| `musik_aufloesung_dunkel` | Zu spät | d-Moll | falsch angeklagt oder Eskalation |

Jede Akte hat eine zweite, gleich lange Spur `…_spannung`. Sie läuft stumm mit
und wird von der Musikregie (`lib/klang/regie.dart`) umso lauter eingeblendet,
je später der Abend und je wichtiger die Entscheidung ist.

Zu jeder Akte gehört außerdem eine ruhige Fassung `musik_<akte>_ruhig` für die
Gesprächsrunden, in der Plattenkiste die B-Seite: Spieluhr im Dunkeln, Am
erloschenen Kamin, Das Haus schläft, „Barwagen, drei Uhr“, Stromausfall, Leeres
Studio, Letzte Lampions, Glut, Zwei Löffel Zucker, „Wer tanzt da?“. Sie nimmt Harmonien und Melodien aus dem Stück
der Akte (`stuecke/ruhig.dart`).

In den langen Kapiteln kommt ein drittes Stück dazu, `musik_<akte>_spur`, Musik
zum Suchen und Umsehen und in der Plattenkiste die Zugabe der B-Seite: Auf
Zehenspitzen, Wendeltreppe, Neun kalte Zimmer, Von Wagen zu Wagen, Eismaschine,
Hinter den Kulissen, Heckenhöhe, „Quadrat C, Fund vier“, Krümel auf Marmor, Auf Strümpfen über Marmor (`stuecke/spur.dart`).

Am PC und im Browser wechselt sich noch ein viertes Stück ab,
`musik_<akte>_nacht` im Ordner `nacht/`: Kerzenreste, Schnee auf den Zinnen, Der
Morgen nach dem Sturm, Alle schlafen, „Vier Uhr zehn“, Testbild, Nach zehn, Unter
dem Sand, „Vier Uhr früh, minus drei Grad“, Vierte Stufe. Zur Detektei gehören `detektei_abend` (Licht im zweiten Stock) und
`detektei_spur` (Siebenunddreißig Stufen); in beiden steckt das Pausenzeichen der
Tannenhöhe, C A F E (`stuecke/nacht.dart`).

Musik der großen Geschichte (`stuecke/geschichte.dart`): `geschichte` (Die
andere Hälfte), `verhoer` (Setzen Sie sich), `kontor` (Wir schneiden nur),
`nachtradio` (Nachtradio), `raetsel` (Kopf über Papier), `archiv` (Fünf
Dienstbücher), `gestaendnis` (Das ganze Blatt).

Verhöre und Rätsel der Kapitel (`stuecke/kapitel.dart`, alle d-Moll, die Verhöre
mit zweiter Spur): `verhoer_schloss` (Unter vier Augen), `verhoer_nacht` (Fünf
Fragen), `verhoer_garten` (Und wo waren Sie?), `verhoer_siegel` (Im Schatten des
Zelts), `verhoer_treppe` (Zwei Stufen Abstand, nur PC und Web), `raetsel_2`
(Zettel mit Löchern), `raetsel_3` (Drei Bleistifte).
Finale: `live` (Live auf der Tannenhöhe), `ohne_schnitt` (Ohne Schnitt).

Nachteinsätze (`stuecke/schleichen.dart`, alle in d, mit zweiter Spur für die
Verfolgung): `schleichen` (Auf Socken), nur für PC und Web `schleichen_haus` (Die
dritte Stufe knarrt), `schleichen_sand` (Barfuß im Sand), `schleichen_neon` (Hinterausgang),
`schleichen_schoko` (Ein halbes Rezept; weit hinten summt der Nachtwächter sein Lied aus `zart_runde`).

Museum am Markt, nur PC und Web (`stuecke/museum.dart`): `museum` (Guten Abend,
Stopfpilz, F-Dur), `verhoer_museum` (Mit Zitrone. Allein., g-Moll, mit zweiter Spur).
Rubys Lied „Frag mich nicht“ im Nachtexpress ist ebenfalls neu komponiert
(`rubylied.dart`); das Klavier spielt es als `quelle_klavier*` und `szene_klavier*`.
Das Ende des Nachtexpress, nur PC und Web (`stuecke/reise.dart`): `paris` (Dreißig
Schritte Schnee, F-Dur, nach Rubys Lied) und drei Verhöre mit zweiter Spur,
`verhoer_ruby` (Sechzehn Schritte, d-Moll), `verhoer_greta` (Soll ich das abtippen?,
a-Moll), `verhoer_wren` (Drei Fragen, d-Moll). Was Ruth und die anderen auf der
Straße singen (`szene_zweitestrophe`, `szene_strophefern`, `szene_strassenchor`), ist
eine gerechnete Singstimme ohne Worte, keine Aufnahme (`szenen_reise.dart`).
Dazu die Einsätze `stich_entdeckt`, `stich_entkommen`, `stich_gefasst`, `stich_hinaus`.
Was die Wachen sagen, steht in `assets/klang/wachrufe.json` und ist für das Spiel
geschrieben; gesprochen wird es wie die Kapitel, Besetzung unter `wachen` in
`werkstatt/besetzung.json`.

Die acht Folgen des Nachtradios (`assets/klang/stimme/nachtradio_<nr>/`) sind aus
dem Drehbuch `werkstatt/nachtradio.txt` gemischt (`werkstatt/sendung.py`):
Musik und Geräusche von hier, Stimmen wie unter „Stimmen“ beschrieben.

Die Fallwand spielt mit (`griffe.dart`, `lib/klang/wandton.dart`): der Faden als
gerechnete Saite (`taste_faden_*`, `quelle_faden`), dazu `nadelstich`, `zettel`,
`faden_ab` und `faden_reisst`. Die Töne der Karten ergeben das Motiv des Spiels.
Der Bergbahnhof (`szenen_bahnhof.dart`): Triebwagen, Seilbahn, Gong, Telefon, eine
Gans und drei Hühner, alles gerechnet, kein Tier und keine Maschine aufgenommen.
Dazu nur auf PC und Web (`stuecke/bahnhof.dart`): `bahnhof` (Zwanzig Uhr vier, F-Dur,
ein Ländler), `verhoer_enzo` (Nicht fragen, d-Moll) und `verhoer_zirngibl` (Es ist ein
Kontrabass, g-Moll), beide mit zweiter Spur; neu dafür Zither, Mandoline und Fagott.
Das Fernsehstudio (`szenen_studio.dart`): Lichthebel, Kieskiste mit Tellern darin,
Windmaschine, Tonband, Stoppuhr, Spikes und der Schrei „von 1941“. Auch der ist
gerechnet: keine Aufnahme aus einem Film und kein Mensch hat dafür geschrien. Es
gibt ihn genau einmal, weil der Fall darauf beruht. Dazu die Orte `atmo_probe` und
`atmo_sendepause` und nur auf PC und Web (`stuecke/studio.dart`) `verhoer_hedda` (Vier
Töne, F-Dur) und `verhoer_voss` (Elf Sekunden, c-Moll), beide mit zweiter Spur.
Die zweite Hälfte (`szenen_sendung.dart`): drei Druckmaschinen, vierundzwanzig
Glühbirnen, Spieluhr, Messton, Gong, Kaffeemaschine, Dachlawine und Lastwagen, alles
gerechnet. In `szene_geburtstag` singen sieben gerechnete Stimmen ohne Worte ein
Geburtstagslied. Die Melodie stammt von Patty und Mildred Hill („Good Morning to All“,
1893) und ist gemeinfrei: in den USA seit dem Urteil und Vergleich von 2015/2016, in
der EU seit dem 1. Januar 2017. Weitere fremde Melodien, alle gemeinfrei, stehen bei ihrem Stück (siehe unten). Dazu die
Orte `atmo_spiegel`, `atmo_dunkelmaske`, `atmo_lautlos`, `atmo_blech` und
`atmo_tauwetter`, und nur auf PC und Web (`stuecke/sendung.dart`) `verhoer_karl` (Es war
immer er, c-Moll), `verhoer_poldi` (Das alte Geräusch, G-Dur), `verhoer_vera` (Drei
Wörter, f-Moll) und `verhoer_falk` (Lauter wahre Sätze, a-Moll), alle mit zweiter Spur.
Das Motel im Hurrikan (`szenen_motel.dart`): Leuchtschild, Generator, Fax,
Registrierkasse, Standuhr, Pelikan, Möwe und drei Wagen, alles gerechnet, dazu die Orte
`atmo_auge`, `atmo_wagen` und `atmo_nachsturm`. Nur auf PC und Web (`stuecke/motel.dart`)
`verhoer_frank` (Bis zwei, d-Moll), `verhoer_viv` (Lied Nummer elf, C-Dur) und
`verhoer_dale` (Einmal zur Sicherheit, G-Dur), alle mit zweiter Spur.

Das Lied „Frag mich nicht“ gibt es auch mit Worten, Deutsch und Englisch. Text und
Melodie sind für das Spiel geschrieben, die Kapelle steht in `stuecke/lied.dart`.
Die fertige Aufnahme mit Kapelle und Chor liegt nur PC und Web bei
(`musik_frag_mich_nicht_de`, `musik_frag_mich_nicht_en`). Gesungen wird es von denselben
Stimmen wie oben: `werkstatt/lied.py` lässt sie die Zeilen sprechen und legt sie mit
`werkstatt/singen.py` auf die Melodie. Dafür dienen
WORLD (geänderte BSD-Lizenz) und pyworld (MIT) als Werkzeug; beide liegen dem Spiel
nicht bei und stellen keine Ansprüche an das Ergebnis.

Nicht in der App, sondern nur für den Trailer: `trailer` („Der Fall beginnt“,
d-Moll, 59 s, `backen.dart trailer --wav=<Ordner>`). Musik und Sprecher mischt
`werkstatt/film.py`; Stimme und Lizenz sind dieselben wie beim Erzähler.

Das Soundtrack-Album (22 Stücke zum Durchhören als MP3 und FLAC) baut
`werkstatt/album.py` aus denselben Dateien; es liegt nicht im Spiel.

## Die freie Altstadt

Musik (`stuecke/altstadt.dart`): `altstadt` (Linie drei, G-Dur, ein Spaziergang), `altstadt_abend`
(Zweiundzwanzig Laternen, d-Moll, langsamer Walzer; die Celesta spielt am Anfang und am Ende
Lichter an), `altstadt_regen` (Ein Schirm zu viel, F-Dur, nur PC und Web), `lichterfest` (Wer
fängt an?, C-Dur) und `beschattung` (Dreißig Schritte Abstand, c-Moll, zwei Spuren). Das Lied vom
Lichterfest ist eine eigene Melodie; dieselben Töne spielt man im Spiel auf dem Klavier im Café
nach, und Gustl pfeift sie beim Fegen (`quelle_fegen`). Iljas Stück in h-Moll (`quelle_geige`)
ist ebenfalls neu.

Atmosphären und Orte (`stadt.dart`): `atmo_altstadt`, `atmo_altstadt_abend`, `atmo_altstadt_regen`,
`atmo_altstadt_schnee`, `atmo_lichterfest`, `atmo_buchladen`; `quelle_marktbrunnen`, `quelle_marktstand`,
`quelle_teich`, `quelle_kanal`, `quelle_haltestelle`, `quelle_geige`, `quelle_fegen`,
`quelle_walzerschritte`, `quelle_kasper`, `quelle_kinder`. Die Stimmen darin sind Sägezahn und zwei
Formanten, niemand hat etwas gesagt. Der Kirchturm heißt `fern_turm`.

## Das Haus an Heiligabend und die Kammerspiele

Heiligabend (`stuecke/haus.dart`, `haus.dart`, `szenen_haus.dart`): `einer_mehr` (Einer mehr) und
`verhoer_fahrstuhl` (zwei Spuren), die Orte `atmo_haus`, `atmo_tafel` und `atmo_hanghaus`, dazu elf
Dinge in den Wohnungen, die man durch den Fahrstuhlschacht hört (`quelle_aquarium` bis
`quelle_viertakt`). In `quelle_hauskonzert` und `szene_allesingen` singt das Haus „Ihr Kinderlein,
kommet“: Die Melodie schrieb Johann Abraham Peter Schulz 1794, sie ist gemeinfrei. Satz und Klang
sind neu gerechnet, gesungen wird ohne Worte.

Die Kammerspiele (`stuecke/theater.dart`, `menge.dart`, `theater.dart`, `szenen_theater.dart`):
`kammerspiele` (Zwanzig Minuten Pause, G-Dur, Walzer) und `verhoer_fluestern` (… hinterher,
a-Moll, zwei Spuren), beide nur auf PC und Web; die Orte `atmo_saal`, `atmo_saalstill` und
`atmo_leerbuehne`; sechs Dinge hinter der Bühne (`quelle_foyer`, `quelle_huestuhr`,
`quelle_naehmaschine`, `quelle_rohrklopfen`, `quelle_lichtpult`, `quelle_hoererpendelt`). Die 111
Leute im Saal lachen, reden, klatschen und atmen gerechnet, jede und jeder mit eigener Tonhöhe und
eigenem Einsatz. Es gibt keine Aufnahme von einem Publikum.

Das Haus am Hang (`stuecke/hang.dart`, `szenen_hang.dart`): `donnerstag` (Ist schon Donnerstag?,
F-Dur) und `verhoer_habicht` (Das Haus arbeitet, C-Dur mit einem verstimmten C, zwei Spuren), beide
nur auf PC und Web; drei Dinge zum Horchen (`quelle_einzeltoene`, `quelle_marcyszimmer`,
`quelle_rohrwand`) und achtzehn Geräusche für erzählte Stellen, von `szene_einton` bis
`szene_zweicent`.

## Silvester auf der Tannenhöhe

Das Finale (`stuecke/gipfel.dart`, `gipfel.dart`, `szenen_gipfel.dart`): `hundert_stuehle` (Hundert
Stühle, G-Dur), `fuenf_leitungen` (Fünf Leitungen, d-Moll), `nachdenken` (Nachdenken, G-Dur, drei
Viertel), `danach` (Danach, F-Dur) und `ganz` (Ganz, D-Dur), alle nur auf PC und Web. `ganz` führt
zusammen, was es im Spiel schon gibt: das Motiv der Titelmusik, die acht Töne des Nachtradios, das
eigene Lied „Frag mich nicht“ und Rosis Weise, die mit Heddas Pausenzeichen C A F E anfängt. Alle
vier Melodien sind für dieses Spiel geschrieben.

Sieben Orte (`atmo_tannenhoehe`, `atmo_hundert`, `atmo_rotlicht`, `atmo_mast`, `atmo_neujahr`,
`atmo_hundertschlafen`, `atmo_neujahrsmorgen`), vier Dinge zum Horchen (`quelle_vermittlung`,
`quelle_notstrom`, `quelle_schlafradio`, `quelle_rositippt`) und siebzig Geräusche für erzählte
Stellen, von `szene_seileins` bis `szene_fensteran`. Glocken, Raketen, Klappstühle und schlafende
Leute sind gerechnet, einzeln und jedes Mal ein wenig anders.

Die Rufe und der Gesang der hundert Leute (`werkstatt/chor.py`) entstehen aus zwölf der oben
genannten Sprecherstimmen: Jede spricht die Worte mehrmals, das freie Verfahren WORLD legt sie auf die
eigene Melodie und macht aus jeder Aufnahme mehrere Rufer mit eigener Höhe, eigenem Einsatz und
eigenem Platz im Raum. Gesungen wird nur das eigene Lied „Frag mich nicht“.

## Brückenstraße und Hafen

`fruehling.dart`: vier Orte (`atmo_brueckenstrasse` bei Tauwetter, `atmo_taustube`, `atmo_hafen`,
`atmo_unterdeck`) und vier Dinge zum Horchen (`quelle_dachrinne`, `quelle_klapptafel`,
`quelle_bratpfanne`, `quelle_barkasse`). Alles gerechnet.

## Das zweite Buch

`stuecke/fruehling.dart`: `zwei_stuehle` (Zwei Stühle), `bis_mitternacht` (Bis Mitternacht) und `tauwetter`
(Guten Morgen, Frau Zumbusch), alle nur auf PC und Web. `zwei_stuehle` spielt das Volkslied „Alle Vögel
sind schon da“: Die Weise stammt aus dem 18. Jahrhundert, der Text von Hoffmann von Fallersleben
(gestorben 1874), beides ist gemeinfrei. Der Satz und alles andere ist für dieses Spiel geschrieben.

`szenen_fruehling.dart`: dreißig Geräusche für erzählte Stellen, von `szene_rohrvoegel` bis
`szene_tastenleer`. Dasselbe Volkslied klopft dort jemand auf ein Heizungsrohr, spielen zwei Akkordeons
zu zweit und bläst eine Trompete. Die Tasten `taste_rohr_57` bis `taste_rohr_87` sind das Rohr im
Rätsel. Alles gerechnet.

`stuecke/garten.dart`: `unterwegs` (Unterwegs) und `haltestellen` (Siebenundzwanzig Haltestellen), nur auf PC
und Web. `unterwegs` spielt den Galopp aus „Orpheus in der Unterwelt“ von Jacques Offenbach (1858, gestorben
1880, gemeinfrei) so langsam, wie eine Schildkröte läuft, und zwei Takte lang im richtigen Tempo. In
`haltestellen` pfeift jemand eine eigene Melodie (`LinienArt.pfeifen`, gerechnet, niemand hat gepfiffen).

`szenen_garten.dart`: zweiundzwanzig Geräusche von `szene_gartentor` bis `szene_tassefern`, darunter eine
Schildkröte, ein Karpfen und zwei Bienenvölker, die ein Kontrabass sind. Alles gerechnet.

`stuecke/hafen.dart`: `fruehstueck` (Frühstück auf dem Wasser), `atempause` (Luft holen) und `zwei_enden` (Zwei
Enden), nur auf PC und Web, alle drei für dieses Spiel geschrieben. `szenen_hafen.dart`: vierundzwanzig
Geräusche von `szene_lochzange` bis `szene_schnurrollt`, dazu die Orte `atmo_hafenebbe` und
`atmo_hafenabend`. Schiffshörner, Krähen und elf Nieser sind gerechnet.

`stuecke/burg.dart`: `geleucht` (Geleucht), `dreimal` (Dreimal heißt: Ich bin da) und `glueck_auf` (Glück auf),
nur auf PC und Web. `geleucht` und `glueck_auf` spielen das Steigerlied „Glück auf, der Steiger kommt“, ein
Volkslied aus dem Erzgebirge ohne bekannten Urheber (Bergliederbüchlein, um 1700; Erk und Böhme, Deutscher
Liederhort, Bd. 3, Nr. 1512 und 1513, 1740), gemeinfrei. Die Sätze sind für dieses Spiel geschrieben, `dreimal`
ist ganz eigen. `szenen_burg.dart`: einunddreißig Geräusche von `szene_felsdreimal` bis `szene_zettelwind`, dazu
die Orte `atmo_burgjuni`, `atmo_burgnacht`, `atmo_stollen`, die Quelle `quelle_bach` und die einzelnen Schläge
`felsklopf` und `felsdrueben`. Dohle, Mauersegler, Tuba und Gelächter sind gerechnet.

`stuecke/freibad.dart`: `freibad` (Fünfundsiebzig Sommer), `nummer_vier` (Nummer vier), `waldmeister` (Waldmeister
und Zitrone) und `von_hier` (Von hier), nur auf PC und Web, alle vier für dieses Spiel geschrieben. Dieselbe
Melodie spielt `kioskband` für den scheppernden Verstärker am Kiosk (`quelle_verstaerker`).
`szenen_freibad.dart`: zweiunddreißig Geräusche von `szene_dreikurz` bis `szene_ruischreibt`, dazu die Orte
`atmo_freibad`, `atmo_freibadstill` und `atmo_freibadabend` und die Quellen `quelle_pumpen`, `quelle_fritteuse`,
`quelle_haartrockner` und `quelle_wasserpilz`. Badegäste, Turmfalken, Wespe und Trillerpfeife sind gerechnet.

`stuecke/see.dart`: `windstille` (Windstille), `sechzig` (Sechzig), `nur_eine_decke` (Nur eine Decke) und `letzter_halt`
(Letzter Halt), nur auf PC und Web, alle vier für dieses Spiel geschrieben, aus einer einzigen Melodie in zwei Stimmen.
`musik/see.dart`: die Orte `atmo_see`, `atmo_seestill`, `atmo_seefrueh`, `atmo_pensionsgarten`, `atmo_schiffsbauch` und
`atmo_pension`, dazu `quelle_mueller` (Schiffsdiesel), `quelle_eierkocher`, `quelle_schwan` und `quelle_herren`.
`szenen_see.dart`: vierundvierzig Geräusche von `szene_maschineaus` bis `szene_liedgedanken`. Diesel, Schwan, Ente, Amsel
und der Männerchor sind gerechnet, niemand hat dafür gesungen.

Der Männerchor summt fünf Volkslieder ohne Worte. Alle sind überliefert und gemeinfrei, der Satz ist eigen:
„Weißt du, wie viel Sternlein stehen“ (Volksweise, 1818 schon gedruckt), „Es waren zwei Königskinder“ (Volksweise),
„Jetzt fahrn wir übern See“ (Volksweise, 19. Jahrhundert), „Ich geh mit meiner Laterne“ (Volksweise, 19. Jahrhundert)
und „Die Gedanken sind frei“ (Volksweise, um 1815).

Herr Perko flüstert: Seine Aufnahme wird mit WORLD ohne Tonhöhe neu zusammengesetzt (Zusatz `fluestert`). Rui
schreibt, statt zu reden; den Bleistift rechnet `bleistift` in `werkstatt/stimme.py`.

Marlies holt vor dem letzten Wort Luft. Der Satz ist am Stück gesprochen, die Pause setzt `stimme.py atem`
hinein, und auch der Atemzug darin ist gerechnet. Der Papagei ist die Stimme der Person, die er nachmacht,
höher gelegt und rau gemacht (Zusatz `papagei` in `werkstatt/stimme.py`).

`stuecke/schule.dart`: `sieben_b` (Klasse sieben b), `dreizehn_sprossen` (Dreizehn Sprossen), `igel` (Der Igel),
`achtundzwanzig_saetze` (Achtundzwanzig Sätze), `da_ist_er` (Da ist er), `verhoer_prange` (Eine Runde um das Forum) und
`verhoer_igel` (Falsches Gewinde), nur auf PC und Web, alle sieben für dieses Spiel geschrieben, aus den vier Tönen des Pausengongs (G, C, A, D). `musik/schule.dart`: die Orte `atmo_schule`,
`atmo_schulhof`, `atmo_klasse`, `atmo_turnhalle`, `atmo_sternwarte` und `atmo_sternnacht`, dazu `quelle_tischtennis`,
`quelle_kugelstoss`, `quelle_kopierer`, `quelle_gulasch` und `quelle_werkstatt`. `szenen_schule.dart`: neunundfünfzig
Geräusche von `szene_schulgong` bis `szene_karteischub`. Kinderlachen, Schluckauf, Stimmengewirr und der falsche Gesang
von Herrn Prange sind gerechnet, kein Kind wurde dafür aufgenommen.

`stuecke/rand.dart`: `alle_lachen` (Alle lachen über), `neununddreissig` (Neununddreißig), `zum_zweiten` (Zum Zweiten und neun
Zehntel), `freies_ende` (Das freie Ende) und `alle_zehn` (Guten Abend, alle zehn), nur auf PC und Web, alle fünf für dieses Spiel
geschrieben. Vom Bild sind sieben Achtel übrig, darum hat der Hochzeitswalzer sieben Takte statt acht; der achte kommt erst in
`alle_zehn`. Auch Tante Eddas Lied „Das Reh am Bach“ gibt es nur hier. `musik/herbst.dart`: die Orte `atmo_museumtag`,
`atmo_saalvier` und `atmo_herbsthof`, dazu `quelle_neuneimer` (neun Eimer tropfen Eddas Lied, der neunte daneben),
`quelle_fuellfeder` und `quelle_neununddreissig` (vierzig Uhren, eine steht). `szenen_herbst.dart`: fünfzig Geräusche von
`szene_dachpfanne` bis `szene_staubfinger`. Gelächter, Summen, der Hund und der Igel sind gerechnet, niemand wurde dafür aufgenommen.

## Was Handys nachladen

`assets/klang/stimme/schauplatz/` enthält die Orte, Dinge und Szenengeräusche, die nur in der langen
Geschichte, den Beschattungen und der freien Altstadt vorkommen (`wirdNachgeladen` in `namen.dart`).
PC und Web bringen sie mit, Handys holen sie beim Spielen. Entstanden sind sie wie alle anderen.

`stuecke/martin.dart`: `mit_mir` (Und meine Laterne mit), `fuhre_fuenfzehn` (Fuhre fünfzehn), `vierzehn_fuhren` (Vierzehn
Fuhren), `welche_zeile` (Welche Zeile), `angekommen` (Angekommen) und `verhoer_pforte` (Bei mir ist alles vollständig), nur auf PC
und Web. `mit_mir` und `angekommen` spielen die ersten beiden Zeilen von „Ich geh mit meiner Laterne“, einer Volksweise aus dem
19. Jahrhundert (gemeinfrei), in eigenem Satz; alles andere ist für dieses Spiel geschrieben. Das Lied bricht immer vor dem letzten
Ton ab und bekommt ihn erst in `angekommen`. `musik/martin.dart`: die Orte `atmo_martinshaus`, `atmo_rohrgang` und
`atmo_schneemorgen`, dazu `quelle_rohratem`, `quelle_lahmuhr` und `quelle_zimmerneun`. `szenen_martin.dart`: einundsechzig
Geräusche von `szene_busfort` bis `szene_sonjastopp`. In `szene_einunddreissig` summt der Tagesraum die Melodie von „Happy Birthday
to You“ (Mildred und Patty Hill, 1893; Patty Hill starb 1946, die Melodie ist in der EU seit 2017 und in den USA gemeinfrei), ohne
Worte und in eigenem Satz. Zwölf Stimmen, Schnarchen und Gelächter sind gerechnet, niemand wurde dafür aufgenommen.

`stuecke/winter.dart`: `ohne_absender` (Ohne Absender), `laengste_nacht` (Die längste Nacht), `verhoer_moin` (Moin),
`verhoer_hering` (Es ist Hering), `achtundzwanzig` (Achtundzwanzig Lampen), `laengsseits` (Längsseits), `ein_wort` (Ein Wort) und
`zwoelf_karten` (Zwölf Karten), nur auf PC und Web, alle acht für dieses Spiel geschrieben. Milos Wort hat zwei Töne, A und Fis: Es
sind die ersten beiden aus `fruehstueck`, andersherum. Arne antwortet mit D und A. `achtundzwanzig` ist das Wort POST in
Lichtzeichen, zwölfmal, und die Antwort ist ein K. `zwoelf_karten` spielt je vier Takte aus den Stücken der zwölf Monate, zum
November eine Zeile aus „Ich geh mit meiner Laterne“ (Volksweise, gemeinfrei). `musik/winter.dart`: die Orte `atmo_hafenwinter`,
`atmo_hafennacht`, `atmo_speichernacht` und `atmo_laengsseits`, dazu `quelle_eisketten`, `quelle_schlaflager` und
`quelle_frachter`. `szenen_winter.dart`: siebenundfünfzig Geräusche von `szene_stiegehinauf` bis `szene_einwortklapp`. In
`szene_kinderlieder` singt die Klasse durch eine Tür hindurch „O Tannenbaum“ (Volksweise), „Alle Jahre wieder“ (Friedrich Silcher,
1842) und „Kling, Glöckchen“ (Volksweise, 19. Jahrhundert), nur auf Selbstlauten; alle drei sind gemeinfrei. Kinder, Gelächter,
Schnarchen und der Hund sind gerechnet, niemand wurde dafür aufgenommen.

## Der Ohrenzeuge

`musik/ohr.dart`: vierzehn Gangarten (`gang_absatz` bis `gang_socke`), fünf Türen (`tuer_…`), zwölf Eigenheiten (`eigen_…`) und
elf Dinge (`ding_…`), alle gerechnet wie die übrigen Geräusche, je Klang in mehreren Fassungen. Niemand wurde dafür aufgenommen,
auch Räuspern, Kichern und Seufzen nicht. Die wenigen Tonfolgen am Klavier (`melodie` in `content/ohrenzeuge/`) sind für das Spiel
geschrieben. Poldi spricht mit derselben Stimme wie in „Sendeschluss 1961“ (`michael`, siehe „Die Erzählerstimme“), sein Band liegt
in `assets/klang/stimme/ohrenzeuge/`.

## Auf Sendung

`musik/tisch.dart`: was auf Poldis Tisch liegt, sechzehn kurze Klänge in ein bis vier Fassungen (`tisch_kokos` bis `tisch_tasche`),
`musik/tischquellen.dart`: acht Dinge, die laufen (`quelle_tisch_erbsen` bis `quelle_tisch_saege`), alle gerechnet wie die übrigen
Geräusche. Dazu kommen Schritte, Tür, Korken und Schlüssel aus dem Ohrenzeugen. Lenis Lachen ist `eigen_kicher` von dort.
Niemand wurde dafür aufgenommen, und kein Klang stammt aus einer Geräuschsammlung. `stuecke/nebel.dart`: Vorspann, Brücke und
Abspann der Hörspiele um Kommissar Nebel (`stich_nebelauf`, `stich_nebelbruecke`, `stich_nebelschluss`), für dieses Spiel
geschrieben; die fünf Töne des Kommissars (G As B D Des) sind eine eigene Erfindung. Die neun Leute im Studio sprechen mit Stimmen,
die auch sonst im Spiel zu hören sind (siehe „Die Erzählerstimme“); wer spricht, steht in `content/auf_sendung/besetzung.txt`.
Ihre Bänder liegen in `assets/klang/stimme/sendung_01/` bis `sendung_20/` und `sendung_stegreif/`.

## Der Peilwagen

`musik/szenen_peilwagen.dart`: vierzehn Klänge für die geheimen Sender (`peil_walzer` bis `peil_mehlsack`), alle gerechnet. Sie liegen
dem Spiel nicht einzeln bei: `werkstatt/peil.py` mischt sie mit den gesprochenen Zeilen und mit Klängen, die es schon gab, zu
neunundzwanzig Sendungen je Sprache (`assets/klang/stimme/peilwagen/funk_<sender>.ogg`, englisch unter `en/peilwagen/`). Zwei Melodien
sind fremd und gemeinfrei, beide in eigenem Satz: „Stille Nacht“ (Franz Xaver Gruber, 1818) summt das ganze Fernamt an Heiligabend,
„Guten Abend, gut Nacht“ (Johannes Brahms, 1868) bricht vor dem letzten Ton ab. Walzer, Harmonium, Reklame und die fünf Töne des
Zahlensenders sind für dieses Spiel geschrieben. Rinder, Papagei, Schiffshorn, Rettungswagen und Mehlsack sind gerechnet, niemand hat
sie aufgenommen. Die Leute sprechen mit Stimmen, die auch sonst im Spiel zu hören sind (siehe „Die Erzählerstimme“); wer welche hat,
steht in `content/peilwagen/besetzung.txt`.

„Die Fuchsjagd“ bringt zehn weitere Schleifen (`funk_fuchs_<wer>.ogg`), gemischt aus denselben Klängen. Neu ist nur Bertls Bruder
Franzi (VCTK, `charles`, zweieinhalb Halbtöne höher).

## Musik der Spielteile

`stuecke/spiele.dart`: siebzehn Stücke für alles, was man außerhalb der Akten spielt. Alle sind für dieses Spiel geschrieben und
stecken irgendwo dasselbe Motiv ein wie die Musik der Akten. Sie liegen in `assets/klang/stimme/schauplatz/`, Handys laden sie nach.

| Datei | Titel | Wo |
| --- | --- | --- |
| `musik_spiel_puppenhaus` | Wer steht im Salon? | Das Puppenhaus |
| `musik_spiel_kabinett` | Lauter kleine Schubladen | Das Rätselkabinett |
| `musik_spiel_zeitung` | Redaktionsschluss um sechs | Der Laternenbote |
| `musik_spiel_alibi` | Ganz woanders gewesen | Das falsche Alibi |
| `musik_spiel_augenzeuge` | Drei Sekunden Fenster | Der Augenzeuge |
| `musik_spiel_wette` | Wer fertig ist, wird ungezogen | Um die Wette |
| `musik_spiel_bunt` | Dieser Vorhang klemmt nur manchmal | Der bunte Abend |
| `musik_spiel_bunt_ansage` | Bis der Hut sitzt | Der bunte Abend, unter den Ansagen |
| `musik_spiel_bunt_hinten` | Auf losen Brettern | Der bunte Abend, hinter dem Vorhang |
| `musik_spiel_sendung` | Studio B, bitte Ruhe | Auf Sendung (Poldis Walzer aus „Sendeschluss 1961“, neu gesetzt) |
| `musik_spiel_ohr` | Zwei verschiedene Schuhe | Der Ohrenzeuge (derselbe Walzer am Klavier) |
| `musik_spiel_peilwagen` | Links ist es leiser | Der Peilwagen |
| `musik_spiel_jagd`, `…_spannung` | Zwei Wagen, ein Fuchs | Die Fuchsjagd, zwei Spuren |
| `musik_spiel_unruh`, `…_spannung` | Die Uhr geht vor | Das Haus Unruh, zwei Spuren |
| `musik_spiel_gericht`, `…_spannung` | Die andere Hälfte des Satzes | Vor Gericht, zwei Spuren |
| `musik_spiel_buero`, `…_spannung` | Hier wird aufgemacht | Dein Büro, zwei Spuren (das Motiv der Detektei in Dur) |
| `musik_spiel_geruecht` | Ich sag es nur dir | Das Gerücht: vier Takte wandern durch die Kapelle, und jeder versteht einen Ton falsch |
| `musik_spiel_kasse` | Kassandra behält recht | Die Abendkasse: Foyer vor der Vorstellung, hinter der Saaltür stimmt das Orchester |
| `musik_spiel_kino` | Einlass ab halb acht | Kurbel und Klavier: Klavier, Geige und Cello spielen, bis der Film anfängt (das Lied der Nachtigall als Mittelteil) |
| `musik_spiel_hotel` | Zimmer frei | Hotel Sonderbar, nachts um drei an der Rezeption |
| `musik_spiel_gesucht` | Ich hab nur kurz geschaut | „Gesucht!“, die zweite Spur ist die Uhr in der laufenden Runde |
| `musik_spiel_passagiere` | Ohne Karte nach Süden | „Blinde Passagiere“ am Tag: ein Salonorchester an Deck |
| `musik_spiel_passagiere_abend`, `…_spannung` | Kapitänsdinner | „Blinde Passagiere“ am Kapitänstisch, zwei Spuren (das Lied vom Vormittag als Mittelteil) |
| `musik_spiel_maulwurf`, `…_spannung` | Alles sauber | „Maulwurf im Haus“: ein Fagott gräbt und tut unschuldig, die zweite Spur kommt mit jedem Hügel näher |
| `musik_spiel_stammrunde`, `…_spannung` | Donnerstags um acht | „Die Stammrunde“: ein Ländler aus dem Bakelitradio, die zweite Spur holt Geige, Akkordeon und Bass ins Zimmer |
| `musik_spiel_elstern`, `…_spannung` | Bitte zurücktreten | „Die Elstern“: eine Gavotte, die auf die Bahnhofsuhr schaut, die zweite Spur „Am Gleis“ kommt, wenn der Zug gleich fährt |
| `musik_spiel_elstern_abteil` | Schlafwagen dritter Klasse | „Die Elstern“ unterwegs, im Zug und auf dem Schiff |
| `musik_spiel_vogelfrei`, `…_spannung` | Nachtflug | „Vogelfrei“: ein Nachtzug über ganz Europa. In der zweiten Spur, die mit dem Netz enger wird, tippt ein Telegraf das Wort VOGELFREI in Morsezeichen |
| `musik_spiel_wartesaal` | Kakao für alle | „Vogelfrei“, eingeschneit im Wartesaal: ein Ländler für Zither, Akkordeon und Klarinette, dazu Löffel und Ofen |
| `musik_spiel_butler_1` bis `…_4` | Sehr wohl! | „Der Butler war’s!“ im Dienst: eine Gavotte aus gezupften Saiten in vier Gängen, jeder schneller, höher und mit einer Stimme mehr. Dazwischen dreht das Spiel die Platte schneller |
| `musik_spiel_butler` | Nach dem letzten Gast | „Der Butler war’s!“ auf allen anderen Seiten: dieselbe Melodie als langsamer Walzer |
| `musik_spiel_friedel` | Zwölf Dinge im Keller | „Einbruch rückwärts“ in Omas Küche: eine Klarinette aus dem Radio, Stricknadeln als Schlagzeug, und ein Fagott, das etwas gesteht |
| `musik_spiel_rueckwaerts`, `…_spannung` | Auf Socken | „Einbruch rückwärts“ im fremden Haus: das Küchenlied Takt für Takt von hinten nach vorn und in Moll, die zweite Spur kommt mit dem Lärm |
| `musik_spiel_boule` | Lauf, Gerda! | Boule im Stadtpark: jemand pfeift, Kontrabass, Gitarre und ein Xylophon, das nachmisst. Die zweite Spur macht aus einem knappen Spielstand einen Western |
| `musik_spiel_kalender` | Fünf vor acht | „Der Abreißkalender“: ein Morgen im Büro, am Ende schlägt es draußen acht |
| `musik_geschichte_auftakt`, `…_s1` bis `…_s5` | Fünf Laternen | Der gespielte Anfang der Geschichte: erst das Klavier allein, mit jeder Laterne eine Schicht mehr; am Titelbild folgt `stich_titelbild` |
| `musik_spiel_runde` | Einer fehlt noch | Der Tisch, an dem man auf die anderen wartet |

Neu gerechnet dafür: kleine Trommel, Becken, Schnipsen und Xylophon (`instrumente.dart`). `musik/buehne.dart`: fünfundzwanzig Klänge für
den bunten Abend (`bunt_tusch1` bis `bunt_vorhang_auf`): Tusch, Trommelwirbel, Schlag auf Trommel und Becken, Beifall, Jubel und Zwischenrufe,
ein Klatschen in Handschuhen und eines ohne, ein Schnitt durch die Torte und ein kleiner Vorhang.
Auch das Publikum ist gerechnet, niemand wurde dafür aufgenommen.
Für die Generalprobe klatschen Mäuse: `probe_pfoten1` bis `probe_pfoten10` sind genau so viele Pfotenpaare, dazu das halbe und das ganze Parkett
(`probe_pfoten_saal`), alle auf den Sitzen (`probe_jubel`) und eine, der ihr Husten peinlich ist (`probe_husten`).

Philomena Samt, die durch den bunten Abend führt, spricht mit `fantine` (VCTK), anderthalb Halbtöne tiefer. Ihr Band liegt in
`assets/klang/stimme/bunterabend/`, gesprochen mit `werkstatt/stimme.py bunterabend`.

`musik/unruh.dart`: sechs Klänge für das Haus Unruh (`unruh_kuckuck` bis `unruh_drueben_jubel`), dazu die Schleifen
`quelle_unruh_werk` und `quelle_unruh_eile`, alle gerechnet. Anselm Unruh spricht mit `george`, Wilhelmine mit `mary`, der Papagei
mit `eve` (alle VCTK), gesprochen mit `werkstatt/stimme.py unruh`.

`musik/kino.dart`: Klänge für „Kurbel und Klavier“, alle gerechnet. Das Kinoklavier (`taste_kino_33` bis `taste_kino_93`) hat je
Taste zwei Chöre, die sich nicht ganz einig sind. Dazu der Film, der hängen bleibt (`kino_brennt`), geklebt wird (`kino_klebt`) und
anläuft (`kino_an`), ein kleiner Saal, der lacht, raunt, staunt und klatscht, und die Schleife `quelle_projektor`. Auch das Publikum
ist gerechnet, niemand wurde dafür aufgenommen. Alle 25 Notenblätter (`content/stummfilm/noten.txt`)
sind eigens dafür gesetzt: gemeinfreie Melodien (bei jeder steht, von wem sie ist) und eigene.

`musik/boule.dart`: 33 kurze Klänge für Boule im Stadtpark (`boule_…`), alle gerechnet: Stahlkugeln auf Kies und im Schnee, Kugel an Kugel,
das Schweinchen aus Buchsbaum, der Balken am Rand, das Ausrollen, das Maßband und die Holzkiste.

`musik/nachtwerk.dart`: 23 kurze Klänge für „Einbruch rückwärts“ (`nacht_…`), alle gerechnet: die Katze mit zwei wandernden Formanten, die
Badeente als Rohrblatt unter Druck, eine Murmel auf Dielen, drei Sprungfedern, Funkgerät, Seil, Fensterladen und eine gesummte Zeile aus
„Schlaf, Kindlein, schlaf“ (überliefert). `musik/haus.dart`: die Schleifen `atmo_omakueche` und `atmo_schlafhaus`.

`musik/butler.dart`: 64 kurze Klänge für „Der Butler war’s!“ (`butler_…`), alle gerechnet: acht Klingeln an Blattfedern, jede mit eigenem Ton,
der Gong, weiße Handschuhe, Tee, Porzellan, eine Etage Torte, der Läufer, die Kette am Leuchter, vier Hauben für das Menü. Für die Polonaise
liegen Begleitung (`butler_tanz_…`) und Melodie (`butler_lied_…`) in einzelnen Tönen da, das Spiel setzt sie im Takt der Pfeile zusammen.
Die Melodie ist eigens dafür geschrieben.

`musik/gesucht.dart`: drei Klänge für „Gesucht!“, alle gerechnet: ein Stempel mit zwei Glöckchen (`gesucht_richtig`), eine
weggewischte Karte (`gesucht_weiter`) und ein Wecker, dem am Ende die Feder herausspringt (`gesucht_aus`).

`musik/maulwurf.dart`: acht Klänge für „Maulwurf im Haus“, alle gerechnet: ein Umschlag, ein Bleistifthaken (`maul_sauber`), zwei Pfoten und
ein kleiner Nieser (`maul_patzer`), drei Laternen, das Parkett, durch das ein Hügel bricht, und das Haustelefon der Nachtzentrale.

`musik/schokolade.dart`: die Schokoladenfabrik aus „Zartbitter 1908“, alles gerechnet: `atmo_schokolade` und sieben Dinge auf der Karte,
`quelle_schokokessel`, `quelle_laufband`, `quelle_schokobrunnen`, `quelle_walzwerk`, `quelle_trueffel` (das Schwein hinter den Kohlen),
`quelle_torwerk` und `quelle_druckmesser`. Den Walzer des Schokoladenmeisters summt eine errechnete Stimme (`LinienArt.summen`).
`musik/schokohaus.dart`: dieselbe Fabrik zu fünf Tageszeiten, ebenfalls gerechnet: `atmo_schokotag`, `atmo_schokonacht`, `atmo_schokonebel`,
`atmo_schokofrueh` (auch die Kinder vor dem Tor sind gerechnet, niemand wurde aufgenommen) und `atmo_schokokalt`.

`musik/palazzo.dart`: Venedig bei Hochwasser aus „Letzter Tanz 1764“, alles gerechnet: `atmo_palazzo` (das Haus am Abend), `atmo_kanal` (Hof, Halle, Steg),
`atmo_hochwasser` (ab der dritten Runde), `atmo_kanaltag` (der Steg am Nachmittag), `atmo_palazzotag` (das Haus vor dem Ball), dazu `quelle_walze` (die Spieluhr nach ihren zwanzig Minuten), `quelle_pfau`, `quelle_gondel` und
`quelle_wassertor`. Aus der Ferne rufen `fern_pfau` und `fern_gondel` (`musik/ferne.dart`); auch der Gondoliere ist gerechnet.
Das Menuett der Spieluhr (`stuecke/maskenball.dart`) ist eine eigene Komposition, kein Stück aus dem 18. Jahrhundert.

`musik/stuecke/schokolade.dart`: eigene Kompositionen für die lange Ermittlung, mit zweiter Spur: `verhoer_ferdinand` („Mund auf, bitte!“, D-Dur),
`verhoer_rosalie` („Eine Hand auf der Klinke“, F-Dur), `verhoer_florentin` („Nur Anschlusszüge“, C-Dur), `verhoer_valentin` („Eins, zwei, drei“,
D-Dur), `verhoer_philippa` („Vierzigmal kauen“, g-Moll), `verhoer_kaspar` („Muss heizen“, d-Moll). Dazu `zart_runde` („Filzschuhe“, B-Dur) und
`zart_stunde` („Für eine Stunde“, D-Dur).
`szenen_fabrik.dart`: einunddreißig Geräusche dazu von `szene_ventilknall` bis `szene_sprachrohr`, alle gerechnet, auch das Lachen der Kinder
(`szene_kinderlachen`) und Valentins gesummter Walzer (`szene_spachtelwalzer`, eigene Weise).
`zart_klonk` („Klonk“, D-Dur, 104 Schläge, 111 Sekunden): eigene Komposition für das letzte Kapitel. Sie beginnt mit einem einzelnen Schlag an ein Heizungsrohr
und hört mit einem auf.
`szenen_kessel.dart`: einundzwanzig Geräusche für dieses Kapitel von `szene_kohlenklappe` bis `szene_neunatmen`, alle gerechnet, auch Kaspars Lachen
(`szene_rohrlacht`) und der Gesang der drei Könige im Flur (`szene_sternsinger`, eigene Weise).
`szenen_ankommen.dart`: sechzehn Geräusche für die gespielten Anfänge der Kapitel 13 bis 24 und von „Zartbitter 1908“, von
`szene_baumnadelt` bis `szene_schneehaufen`, alle gerechnet und im Takt der Bilder.

`szenen_haeuser.dart`: neunzehn Geräusche für die gespielten Anfänge von Ravensmoor und Nachtexpress ab Kapitel 2, von
`szene_hauswaechst` bis `szene_fremderbalkon`, alle gerechnet und im Takt der Bilder. Auch die beiden Brachvögel am Fenster sind
gerechnet, keine Aufnahme.
`szenen_zahnweh.dart` und `atmo_russfenster`: die Verhandlung „Mandelbruck gegen Kaspar Lohmann“, fünfzehn Geräusche von `szene_lappen` bis
`szene_fadenstraff` und der Saal mit dem Fensterputzer vor den Scheiben. Alles gerechnet.
`werkstatt/acht.py`: „Ich.“, „Danke!“ und „Das ist die Heizung.“ sagen acht Leute auf einmal. Es sind die Stimmen der Figuren (siehe Stimmen), gemischt mit eigenem Hall.

`handarbeit.dart`: 35 Geräusche für die Aufgaben in den langen Kapiteln, von `hand_knarz` bis `hand_sprechtaste`: Kastanien, Stricknadeln,
Kleiderbügel, Löwenzahn, Glühbirnen, Draht, Schraubsicherungen, große Pläne, Papageienflügel. Alles gerechnet.

`werkstatt/gemurmel.py`: `quelle_gemurmel_paar`, `_frauen` und `_maenner`, zwei Leute, die leise miteinander reden, ohne ein Wort. Es sind
Silben aus unseren eigenen Aufnahmen der Krimiabende (Stimmen jane, charles, vera, mary, george, paul, siehe Stimmen), neu zusammengelegt.

`fallzeichen.dart`: „Geschafft“ und „daneben“ für jeden der zehn Fälle und für die große Geschichte, 33 kurze Einsätze mit den
Instrumenten und in der Tonart der jeweiligen Musik. Eigene Noten, gerechnete Instrumente.

`szenen_vorher.dart`: 51 Geräusche für die gespielten Anfänge von Abendfrieden, Siegel und Zartbitter ab Kapitel 2, von
`szene_scheibeklopf` bis `szene_schornsteinleer`. Schläfer, Kamele, die Flüsterrunde am Schlüsselloch und das Lied beim Wischen sind
gerechnete Stimmen ohne Worte, die Zeile ist eigene.

`szenen_kanal.dart`: sechs Geräusche für die Reihenfolge im Dunkeln am Kanal („Letzter Tanz 1764“), von `szene_uhrdurchwand` bis
`szene_entevorfahrt`: die Spieluhr hinter der Wand, drei Münzen und ein Seufzer, einer rudert fort, das Tau reißt, ein Boot ohne Lenker,
eine Ente mit Vorfahrt. Alles gerechnet, die Melodie der Spieluhr ist eigene.

`szenen_maske.dart`: 20 Geräusche für die vorgelesene lange Geschichte „Nur für einen Abend“ („Letzter Tanz 1764“), von `szene_stabscheu` bis
`szene_nachlinks`: Stab, Topfdeckel, Riegel, die Spieluhr, die mitten im Bogen stehen bleibt (eigenes Menuett), die große Glocke um Mitternacht,
zwölf Kerzen im Luftzug. Das hohe C (`szene_hohesc`) ist eine gerechnete Stimme aus sechs Teiltönen, keine Aufnahme.

`szenen_funkhaus.dart`: 27 Geräusche für die gespielten Anfänge von Sendeschluss ab Kapitel 2, von `szene_ashcombe` bis
`szene_gefaengnisglocke`: der Lord im Fernseher, sechs Schritte auf Holz, ein Bügel zu wenig, Marlies im Lauf, zwölf Meter Maßband,
ein Haus voller Schläfer, Tauwetter. Alles gerechnet.

`szenen_kammern.dart`: 31 Geräusche für die gespielten Anfänge von Blue Palm, Schlosskeller und Gewölbe ab Kapitel 2, von
`szene_rauschzimmer` bis `szene_anrufbeantworter`: Fernseher im Sturm, Vivs abbrechendes Lied, die Jukebox gegen den Wind,
Tintentropfen, neunzehn Suppenlöffel, der Streuwagen durch die Lichtschächte, Gespräche, die verstummen, ein Fuchs. Alles gerechnet.

`szenen_erzaehlt.dart`: 21 Geräusche für die Erzählungen vor jedem Krimiabend, von `szene_gluckst` bis `szene_kaugummi`: Moor, Esel,
Kuh, Flöte, Pudding, Telefone, Regentonne, Stab, Tauben, Tabletts, Spieluhr, Tanzschritt, Stepptanz, Schlitten, Rüttelbett,
Gameshow, Rasenmäher, Knäckebrot und Kaugummi, alle gerechnet. Die Spieluhr spielt das eigene Menuett aus „Letzter Tanz 1764“.
Wo sie fallen, steht in `werkstatt/einsaetze.json`; nach einer Änderung dort oder an einer Aufnahme `einsaetze.py` laufen lassen.

`musik/stammrunde.dart`: drei Klänge für „Die Stammrunde“, alle gerechnet: der Wanderpokal, wenn er über den Tisch geht (`stamm_pokal`) und wenn er
hingestellt wird (`stamm_pokal_steht`), und ein einzelnes Klatschen von fünf Paar Händen (`stamm_klatscht`).

`musik/elstern.dart`: sechs Bahngeräusche für „Die Elstern“, alle gerechnet: eine Klappe und die ganze Abfahrtstafel (`els_klappe`, `els_tafel`),
die Dampfpfeife (`els_pfiff`), ein Zug, der anfährt, einer, der ohne dich fährt, und einer, der nach der Notbremse steht und Dampf ablässt
(`els_faehrt_an`, `els_faehrt_weg`, `els_bremst`).

`musik/kalender.dart`: zwei Klänge für den Abreißkalender, gerechnet: ein Blatt, das Loch für Loch abreißt (`kal_abriss`), und das schnelle
Nachblättern verpasster Tage (`kal_nach`).

`musik/auftakt.dart`: vier Klänge für den gespielten Anfang der großen Geschichte, alle gerechnet: nasse Schritte (`schritt_nass`), eine
Gaslaterne, die Feuer fängt (`laterne_an`), eine Klingel hinter der Wohnungstür (`klingel_alt`) und jemand, der durch den Flur näher kommt
(`schritte_innen`).

`musik/koffer.dart`: 31 Klänge für „Ein Koffer voll Wien“, die zweite Staffel des Ohrenzeugen, alle gerechnet: Böden (`boden_…`), Hufe und
Taststock, die Straßenbahn (`strab_…`), Waage, Teppichklopfer, Regenschirm, Schelle und ein Vogel im Käfig. Mit `um_` beginnt, was
rückwärts läuft: dieselben Klänge von hinten nach vorn.

`musik/passagiere.dart`: zehn Klänge für „Blinde Passagiere“ (`pass_ablegen` bis `pass_licht_an`), alle gerechnet: das Horn der Kormoran,
eine Fahrkartenzange, ein Fagott, das vor Schreck ausrutscht, Ankerkette, Steuerrad, Kartoffeln im Topf, ein Sturm im Speisesaal und das
Licht, das ausgeht. `musik/dampfer.dart`: die Schleifen `atmo_dampfer`, `atmo_dampfersaal`, `atmo_dampfersturm` und `atmo_dampfernebel`. Auch
die Leute an den Nachbartischen sind gerechnet, niemand wurde dafür aufgenommen.

`musik/ankunft.dart`: zehn Klänge für die gespielten Ankünfte zu Beginn der Fälle (`ankunft_…`), alle gerechnet: eine Kutsche, die das Moor
nicht hergeben will, eine Dampflok, die einfährt und hält, eine Materialseilbahn mit Eis am Seil und ihre Stütze, eine Leuchtschrift, der die
Buchstaben ausgehen, ein Fest unter der Erde und ein Zug über einer Unterführung. Auch die Gäste des Festes sind gerechnet.

`musik/szenen_anfang.dart`: 27 Klänge für die gespielten Anfänge der Kapitel 2 bis 12 der großen Geschichte (`szene_schwarzpapier` bis
`szene_aufblicken`), alle gerechnet: eine Büste, die es sich überlegt, ein Radio, das seinen Sender sucht, eine Güterwaage, ein Frachtschein,
die Bergstation, neunundneunzig Leute, die nicht husten. Die Töne sind das Motiv des Spiels (D F Cis A), selbst geschrieben. Die Stadt, die
vor Kapitel 12 „Zwölf! Elf! Zehn!“ ruft (`assets/klang/stimme/menge`, `werkstatt/menge.py`), besteht aus zwölf der Sprachstimmen, die auch
sonst im Spiel reden (Kyutai Pocket TTS, Stimmen aus dem VCTK-Korpus, CC BY 4.0).

`musik/vogelfrei.dart`: die Klänge für „Vogelfrei“ (`vogel_…`), alle gerechnet: eine Brieftaube, ein Dackel, ein Telegraf, eine Schranke, eine
Lokomotive, ein Fernrohr und jemand, der gerade noch entwischt.

## Die langen Kapitel der acht Fälle

Je Haus drei Stücke mehr, nur auf PC und Web (`stuecke/lange_burg.dart`, `lange_villa.dart`, `lange_bahn.dart`, `lange_insel.dart`,
`lange_buehne.dart`, `lange_garten.dart`, `lange_wueste.dart`): `neunzehn_loeffel`, `zwoelftes_brot`, `zuckerguss` (Schlosskeller),
`zwanzig_decken`, `spiegelverkehrt`, `sieben_spuren` (Gewölbe), `vier_minuten_ei`, `gassenhauer`, `silas_rudert` (Ravensmoor),
`bis_an_die_fenster`, `veilchen`, `er_rollt` (Nachtexpress), `vierzig_schwaene`, `frisch_gewaschen`, `pelikan` (Blue Palm),
`klebeband_viereck`, `leere_buegel`, `suppe_um_eins` (Sendeschluss), `keine_glocke`, `himmelblau`, `lehmofen` (Abendfrieden), `vanille`,
`einmal_je_minute`, `zwei_doerfer` (Das Siegel), dazu `lange_palazzo.dart`: `ball_vertretung`, `ball_furlana`, `ball_striche`, `ball_statuen`,
`verhoer_fiammetta`, `verhoer_tazio` und `lange_palazzo2.dart`: `ball_kork`, `ball_onkel`, `ball_hohes_c`, `ball_spiegel` (das eigene Menuett aus
`maskenball.dart`, von hinten nach vorn), `verhoer_ginevra`, `verhoer_aurora` und `lange_palazzo3.dart`: `ball_neunter`, `ball_blau`, `ball_kind`, `ball_auster`, `ball_briefe`,
`ball_asche`, `ball_letzter` (die beiden letzten mit dem eigenen Menuett, jetzt in Dur), `verhoer_feranis` (Letzter Tanz 1764; die Furlana ist eine eigene im Rhythmus des alten Tanzes). Alle sind für dieses Spiel geschrieben und gerechnet, bis auf ein Thema: `vierzig_schwaene`
spielt das Schwanenthema aus „Schwanensee“ von Pjotr Iljitsch Tschaikowsky (gestorben 1893, Uraufführung 1877), gemeinfrei, in eigenem Satz.
`vier_minuten_ei` dauert genau zwei Minuten, damit das Ei nach dem zweiten Mal fertig ist, und in `einmal_je_minute` schlägt das Tamtam genau
alle sechzig Sekunden: Wer dort das Tempo ändert, macht beides kaputt.

`stuecke/foyer.dart`: `foyer` („Bitte Platz nehmen“, B-Dur) läuft auf der Großen Bühne, solange die Leute ihre Handys suchen. Eigenes Stück.
