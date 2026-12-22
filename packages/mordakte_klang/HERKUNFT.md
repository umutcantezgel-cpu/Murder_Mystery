# Herkunft und Rechte: Musik und Klang

Alles in `assets/klang` ist eigens für „Mordakte“ entstanden. Es gibt keine
fremden Aufnahmen, Samples, Loops, Soundfonts, MIDI-Dateien oder Presets und
damit keine fremden Lizenzen, Gebühren oder Pflichten zur Namensnennung. Die
Dateien dürfen mit dem Spiel verkauft, gestreamt und in Trailern benutzt werden.

| Was | Dateien | Quelle |
| --- | --- | --- |
| Geräusche | `*.ogg` | `packages/mordakte_klang/lib/src/musik/geraeusche.dart` |
| Atmosphären | `musik/atmo_*.ogg` | `…/musik/atmosphaeren.dart` |
| Musik | `musik/musik_*.ogg` | Partituren in `…/musik/stuecke/` |
| Einsätze | `musik/stich_*.ogg`, `musik/ende_*.ogg` | `…/musik/stuecke/stiche.dart` |

## Wie sie entstehen

- **Komposition:** Neue Stücke, als Partituren im Quelltext notiert. Kein Stück
  zitiert oder bearbeitet ein vorhandenes Werk. Gemeinsames Motiv: Grundton,
  kleine Terz, große Septime, Quinte.
- **Klang:** Instrumente, Räume und Geräusche werden aus Formeln berechnet
  (`instrumente.dart`, `pult.dart`, `geraeusche.dart`). Gleicher Quelltext,
  gleicher Klang; der Zufall hat feste Samen.
- **Werkzeuge:** Dart (BSD-3-Clause) rechnet, ffmpeg mit libvorbis packt.
  OGG Vorbis ist frei von Lizenzgebühren. Beide Werkzeuge stellen keine
  Ansprüche an die erzeugten Dateien. Die App spielt mit `flutter_soloud` ab
  (MIT; SoLoud selbst: zlib/libpng).
- **KI:** Partituren und Klangformeln wurden mit KI-Unterstützung (Claude)
  geschrieben. Stores, die danach fragen (Steam: Abschnitt „KI-Inhalte“ der
  Inhaltsumfrage), bekommen das so angegeben.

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
| `musik_anklage` | Anklage | d-Moll | Anklage |
| `musik_finale` | Finale | d-Moll | Finale |
| `musik_aufloesung` | Der Regen lässt nach | D-Dur | richtig angeklagt |
| `musik_aufloesung_dunkel` | Zu spät | d-Moll | falsch angeklagt oder Eskalation |

Jede Akte hat eine zweite, gleich lange Spur `…_spannung`. Sie läuft stumm mit
und wird von der Musikregie (`lib/klang/regie.dart`) umso lauter eingeblendet,
je später der Abend und je wichtiger die Entscheidung ist.
