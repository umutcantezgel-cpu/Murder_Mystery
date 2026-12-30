# Am Fernseher (Android TV, Google TV)

Dieselbe Android-App läuft auf dem Handy und auf dem Fernseher. `Fernseher.ist` (`lib/geraet/fernseher.dart`) steht vor dem
ersten Bild fest. Zum Ausprobieren ohne Fernseher: `--dart-define=MORDAKTE_FERNSEHER=true`.

## Was dort anders ist

| Was | Wo |
| --- | --- |
| Beginnt auf der Großen Bühne. „Ohne Handys spielen“ führt zur Startseite. | `lib/main.dart`, `lib/grosse_buehne/seite.dart` |
| Das Bild ist immer 720 Einheiten hoch, der Rand bleibt frei von Schrift und Knöpfen. | `lib/app/anzeige_skala.dart` |
| Es ist immer ein Knopf gewählt, auch auf einer neuen Seite. | `Tastatur._waehleVor` |
| Knöpfe über der Spielwelt stehen oben im Bild, der Joystick fehlt (`Eingabe.ohneFinger`). | `lib/einsatz/kopf.dart`, `lib/game/game_view.dart` |
| Partyspiele, bei denen man ein Handy herumreicht, führen auf die Große Bühne. | `Programm._imSaal`, `Angebot.zu` |
| Statt Teilen und Kopieren kommt ein Quadrat, das die Handykamera liest. | `amHandyAbholen` in `lib/party/kopieren.dart` |
| Bewegter Zierrat ist aus (`Schonung.an`), der Chip ist schwächer als im Handy. | `lib/main.dart` |
| Der Bildschirm bleibt an, solange sich in der Runde etwas tut. | `lib/grosse_buehne/wach.dart` |

## Fernbedienung

Sie hat nur Kreuz, OK und Zurück. `Steuerung.kt` meldet sie wie einen Controller, mit einer Eins als letzter Zahl, und
`Eingabe.fernbedienung` ist an.

- **OK gehalten** ist in einer Szene das X des Controllers und führt zu den Knöpfen (Notizbuch, Karte, Kamera).
- **Zurück** führt von diesen Knöpfen wieder in die Szene, sonst eine Seite zurück. Braucht eine Fläche alle Pfeile für
  sich (Aufgabe, Schachbrett, Peilrad), führt der erste Druck zu ihren Knöpfen und ein zweiter gleich danach hinaus.
- **Bunte Tasten** gibt es nur auf manchen Fernbedienungen. Sie gehen (Grün A, Rot B, Blau X, Gelb Y), aber nichts darf nur
  mit ihnen erreichbar sein. `MTaste` nennt sie darum nicht.

## Für neue Seiten

- Eine Fläche, die alle Pfeile selbst braucht, meldet in `initState` mit `MFokus.beiZurueck(fokus, …)`, wohin Zurück zuerst
  führt. `false` heißt: hier gibt es nichts, eine Seite zurück.
- Text für „Tippe“ oder „Drück E“ braucht für die Fernbedienung eine eigene Fassung (`Eingabe.fernbedienung.value`).
- Ansehen: `WEG=/hotel DRUCK=uoxz flutter test --no-pub tool/bild/fernseher_test.dart` fotografiert die Seite nach jedem
  Druck.
- Die Aktion „Abend auf Android“ bedient die App auf einem nachgebauten Fernseher (`tool/ci/android_fernseher.sh`), die Bilder
  liegen im Artefakt `android-fernseher`.

Was für den Play Store dazukommt, steht in [store/README.md](../store/README.md).
