# Vier Hände

In jedem der 105 langen Kapitel steht ein Möbel, an dem einer allein nicht weiterkommt. Zu zweit macht man dort eine der
Aufgaben aus „Einbruch rückwärts“ (`docs/RUECKWAERTS.md`): Jeder sieht nur seine Hälfte und muss reden. Wer allein
ermittelt, bekommt jemanden aus dem Kapitel dazu. Dahinter liegt eine Seite aus dem Dienstbuch, an deren Rand sich Lenz
und Marlies jahrelang geschrieben haben.

## So läuft es ab

- Das Zeichen mit der Hand erscheint, sobald man im Kapitel sieben Dinge weiß (`ErmittlungsKarte.haendeAb`). Es ist nie
  das goldene Hauptzeichen, und ohne die Stelle ist jedes Kapitel genauso lösbar.
- In einer Runde ruft man, bei den anderen erscheint ein Zettel mit „Ich komme“. Wer zuerst kommt, packt mit an, alle
  anderen ermitteln weiter. Geht einer mitten darin, ist die Stelle wieder frei.
- Danach liegt die Seite offen. In den heutigen Fällen (`geschichte_…`) schreibt man selbst etwas darunter; zu zweit gilt
  der Satz, auf den sich beide einigen. Marlies antwortet darauf.
- Die Sterne am Kapitelende verzeihen dafür etwas mehr (`ErmittlungsStand.haendeMerkmal`).
- Alle gefundenen Seiten hängen unter `/geschichte/randnotizen`, Abzeichen für zehn und für alle.

## Wo was liegt

| Datei | Inhalt |
| --- | --- |
| `lib/vierhaendig/vorrat.dart` | Stelle eines Kapitels, Zeilen am Rand, Antworten |
| `lib/vierhaendig/tisch.dart` | Regeln als Züge: rufen, kommen, gehen, die Aufgabe selbst, die Antwort |
| `lib/vierhaendig/haende.dart` | hält Züge, eigenen Posten und den Helfer zusammen |
| `lib/vierhaendig/fenster.dart`, `randseite.dart`, `ton.dart` | was über der Karte liegt, die Seite, die Farben der Akte |
| `lib/vierhaendig/sammlung.dart`, `stand.dart` | Sammlung und Spielstand |
| `lib/ermittlung/gemeinsam/runde.dart` | `nebenbei`: zweite Zugliste neben dem Stand des Kapitels |
| `tool/vierhaendig/texte/*.txt` | alle Texte, danach `python3 tool/vierhaendig/bauen.py` |

## Eine Stelle schreiben

```
[siegel_04 | schrank_3 | klopfen 1 | idris]
name: Der Schrank im Archiv | The cabinet in the archive
anlass: Warum es zwei braucht. | Why it takes two.
L: Was Lenz mit Bleistift schreibt. | What Lenz writes in pencil.
M: Was Marlies himmelblau antwortet. | What Marlies answers in sky blue.
S: Was Marlies erst nach geschichte_07 schreibt (nur Sendeschluss). | …
?: Eure Antwort > was Marlies darauf schreibt | your answer > her reply
```

- Die Zahl hinter der Aufgabe ist die Stufe (null bis drei). Jede Aufgabe soll je Akte einmal vorkommen.
- Welche Möbel frei sind und wer im Kapitel ist, sagt `flutter test tool/vierhaendig/plaetze_test.dart`
  (Listen in `build/vierhaendig/`).
- `bauen.py` prüft Ziffern, Klammern, Gedankenstriche, Satzlänge, das Möbel und den Helfer. Ob man zu Fuß hinkommt, prüft
  `KAP=siegel_04 flutter test test/ermittlung/zu_fuss_test.dart`.
- Kommt ein Kapitel dazu, braucht es eine Stelle, und `Handstand.alle` wächst um eins.

## Was am Rand gilt

- Lenz fragt Marlies nie nach ihrem Geheimnis. Beide siezen sich immer. „Fräulein Engel“ heißt es bis Siegel, danach
  „Marlies“.
- Auf den Seiten von Sendeschluss steht nur Lenz. Was Marlies dazu sagt, taucht erst auf, wenn `geschichte_07` gelöst ist
  (`Handstelle.gestaendnis`).
- Blue Palm liest man nach dem Geständnis: Dort darf sie frei schreiben.

## Ansehen

`KAPITEL=ravensmoor_03 GERAET=pc flutter test --no-pub tool/bild/vierhaendig_test.dart` spielt die Stelle eines Kapitels
durch und legt Bilder nach `build/bild/vh_…`. `KAPITEL=sammlung` zeigt die Sammlung. Je Aufruf nur ein Eintrag.
