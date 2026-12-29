# Der Laternenbote

Die Zeitung der Altstadt (`/zeitung`, Plakat auf der Startseite, Zeitungsstapel im Büro, englisch „The Lantern“). Jeden Tag erscheint eine neue Ausgabe, für alle dieselbe. Sie ist der Ort, von dem aus alles Tägliche zu erreichen ist.

## Wie es gebaut ist

- **Ausgabe** (`lib/zeitung/ausgabe.dart`): Aus dem Datum entsteht überall dieselbe Zeitung: Aufmacher, zweite Meldung, vier kurze, fünf Kleinanzeigen, Wetter, Ratgeber, ein Satz über die Detektei, zwei Rätsel. Nur der Satz über die Detektei hängt davon ab, wie weit jemand in der Geschichte ist. Listen laufen reihum: Erst wenn alles einmal dran war, wird neu gemischt.
- **Festtage** haben einen eigenen Aufmacher (Abschnitt `festtag`).
- **Kreuzworträtsel** (`kreuzwort.dart` baut, `kreuzwort_spiel.dart` spielt): Aus dreißig Versuchen gewinnt das dichteste Gitter. Die Wörter des Tages kommen aus einem Stück des Wörterkreises, das sich mit den Tagen davor nicht überschneidet. Was stimmt, wird von Bleistift zu Tinte. Aus den eingekreisten Buchstaben ergibt sich das Lösungswort. Montag bis Samstag 9 × 11 Kästchen, sonntags 11 × 12.
- **Original und Fälschung** (`faelschung.dart`, `faelschung_spiel.dart`): zwei Bilder aus den Fundstücken der Nahaufnahmen, sieben Motive, montags fünf, sonntags neun Unterschiede, sonst sieben.
- **Wochenkrimi** (`krimi.dart` liest, `krimi_seite.dart` spielt): Montag geschieht etwas, bis Samstag kommt jeden Tag eine Spur, Sonntag steht die Auflösung drin. Fünf Verdächtige mit Zeitungsfoto, zum Durchstreichen und Tippen. Der Tipp zählt ab dem Tag, an dem er fiel: bis Mittwoch drei Sterne, bis Freitag zwei, danach einen. In den Wochen um Heiligabend und Silvester läuft ein eigener Fall.
- **Sammelband** (`sammelband.dart`): die Hälfte aller Wochenkrimis, die zuletzt in der Zeitung standen, sofort und an einem Stück. Weitergeblättert wird von Hand, der Tipp zählt ab der Seite, bis zu der man gelesen hat. Was in den nächsten Monaten noch kommt, liegt nie darin. Ein angefangenes Heft bleibt liegen, auch wenn sein Fall wieder an die Reihe kommt. Wer einen Fall schon in seiner Woche gelöst hat, findet ihn gelöst vor. Die Festtagsfälle fehlen.
- **Fortsetzungsromane** (`roman.dart` rechnet, `roman_seite.dart` zeigt): „Zimmer dreizehn“ in neun und „Der Mann, der jeden Dienstag starb“ in zehn Teilen, ohne Warten. Vorn auf der Titelseite steht der erste, von dem noch kein Schluss gefunden ist, der andere darunter. Nach jedem Teil liegen drei Leserbriefe da, je Roman immer von denselben drei Leuten. Einer wird abgedruckt, und danach geht es weiter. In acht Teilen fehlt dazu ein Wort, das man aus drei Bleizeilen einsetzt und das später wieder vorkommt. Wessen Briefe am häufigsten gedruckt wurden, bekommt seinen Schluss; liegen alle drei gleichauf, gibt es einen vierten. Der erste Schluss bringt drei Sterne, jeder weitere zwei. Ein weiterer Roman braucht `romanN.txt` samt Eintrag in `bauen.py`, `Roman.zahl`, ein Foto in `romanfoto`, Papier und Schrift für seine drei Leser und ein Stimmenband `zeitung_romanN`.
- **Kleinanzeigen** lassen sich ausschneiden. In der Zeitung bleibt ein Loch, der Schnipsel klebt in der Mappe.
- **Gutscheine** führen zu Fall, Nacht und Runde des Tages und zurück zur Zeitung (`?aus=zeitung`).
- **Zeitungsbote** (`bote.dart`): Die App legt die Schlagzeilen der nächsten vierzehn Tage auf dem Gerät ab. Android zeigt sie als Widget auf dem Startbildschirm (`Zeitung.kt`), und wer auf der Zeitungsseite eine Uhrzeit wählt, bekommt sie dort und auf dem iPhone (`AppDelegate.swift`) einmal am Tag als Meldung. Ohne Wunsch bleibt es still, ist die Ausgabe schon gelöst, auch. Nach vierzehn Tagen ohne Besuch hört es von selbst auf.
- **Alte Ausgaben** liegen sechs Tage lang herum. Die Auflösung von gestern steht auf dem Kopf; antippen dreht sie um.
- **Spielstand** (`stand.dart`): eine Zeile `zeitung` im `MetaStore`. Jedes gelöste Rätsel bringt einen Stern fürs Büro, beide ohne Hilfe an einem Tag noch einen. Abzeichen `abonnent`, `schnipsel` und `kiebitz`.
- **Adressen**: `/zeitung?tag=2026-12-24`, `?raetsel=kreuzwort`, `?raetsel=bild`, `?raetsel=krimi`, `?raetsel=sammelband`, `?raetsel=roman`, `?raetsel=roman2`.

## Weiterschreiben

Alle Texte stehen in `tool/zeitung/`, Deutsch und Englisch nebeneinander: `blatt.txt` (Meldungen, Bedingungen im Kopf der Datei erklärt), `woerter_de.txt` und `woerter_en.txt` (Wort | Hinweis), `krimi.txt` (die Wochenkrimis, Aufbau im Kopf der Datei), `roman.txt` und `roman2.txt` (die Fortsetzungsromane, ebenso).

```bash
python3 tool/zeitung/bauen.py             # prüft die Texte und schreibt content/zeitung/*.json
flutter test --no-pub test/zeitung        # rechnet 396 Ausgaben je Sprache nach und spielt die Seite durch
```

- Neue Kleinanzeigen kommen ans Ende ihres Abschnitts: Die Schnipselmappe merkt sich ihre Nummer.
- Neue Wochenkrimis kommen ans Ende. `bauen.py` rechnet nach, dass am Samstagabend genau eine Person übrig ist und es die richtige war.
- Neue Wörter dürfen überall stehen, verändern aber alle kommenden Gitter. Besser gesammelt als einzeln.
- Niemand aus einem Fall wird genannt, solange die Akte nicht gelöst ist (`nach=`). Täter nie.

## Ansehen

```bash
NUR=titel,gelesen,fertig,mappe GERAET=pc SPRACHE=en TAG=2027-04-01 flutter test --no-pub tool/bild/zeitung_test.dart
```

Plakat und Hintergrund: `tool/bild/zeitung_plakat_test.dart`.
