# Vogelfrei

Eine Verfolgung auf der großen Europakarte (`/vogelfrei`, Plakat bei den Partyspielen, Gästetisch im Büro, Abendkasse). Eine Person ist die Elster und fährt unsichtbar mit dem Nachtzug, die anderen führen die Bahnpolizei. Zwei bis sechs Leute an einem Gerät, das herumgeht, oder jeder am eigenen (`/gemeinsam?ziel=vogelfrei`), und allein auf beiden Seiten. Eine Partie dauert zehn bis dreißig Minuten.

- **Nacht:** Die Elster sucht heimlich eine Stadt an ihrer Strecke aus und nimmt dort mit, was ausliegt. Mit einer Nachtzugkarte fährt sie zwei Strecken auf einmal.
- **Morgen:** Die Zeitung meldet, was gestohlen wurde und womit sie gefahren ist (Bahn, Schiff, Nachtzug oder gar nicht).
- **Tag:** Jede Figur der Bahnpolizei fährt eine Strecke. Wo sie ankommt, hört sie, ob die Elster dort war und vor wie vielen Nächten.
- **Schluss:** Wer in ihre Stadt fährt, hat sie erwischt. Ein paar Mal entwischt sie noch und lässt dabei ein Stück fallen. Hat sie alle Stücke beisammen, gewinnt sie, läuft ihr die Zeit davon, gewinnt die Polizei.
- **Danach** läuft der Film der ganzen Flucht über die Karte: wo sie wirklich war und wie knapp es wurde. Das Ergebnis lässt sich verschicken.

## Was es gibt

| Teil | |
| --- | --- |
| Winterabende | zwölf Abende mit einer Geschichte im eingeschneiten Bahnhof, abwechselnd als Elster und als Polizei, je bis zu drei Sterne |
| Brett des Tages | für alle dasselbe, jeden zweiten Tag die andere Seite, am Wochenende schwerer |
| Freies Brett | Seite, drei bis fünf Figuren und vier Stufen zum Aussuchen |
| Zusammen | Reihenfolge der Elster per Los oder nach Wunsch, Vorteil für eine Seite, Notizbuch erlaubt oder nicht |

**Kniffe der Elster:** Verkleidung, Untertauchen, Taube, falsche Feder, falsche Fahrkarte, Druckfehler in der Zeitung. **Die Bahnpolizei:** Lok, Schranke, Telegraf, Dackel, Fernrohr und Himmelsrichtung, jede Figur zweimal je Partie. **Wetter:** klar, Sturm (kein Schiff fährt), Schnee (Strecken fallen aus), Nebel (niemand hat gesehen, womit sie fuhr), Vollmond (die Richtung ist bekannt).

## Aufbau

| Datei | Aufgabe |
| --- | --- |
| `lib/vogelfrei/flucht.dart` | alle Regeln (`Flucht`), ohne Oberfläche; derselbe Tisch für ein Gerät und für viele |
| `lib/vogelfrei/ahnung.dart` | das Notizbuch: wo die Elster nach allem, was bekannt ist, sein kann |
| `lib/vogelfrei/gegner.dart` | der Rechner auf beiden Seiten, Stufe null bis drei; er weiß nur, was seine Seite weiß |
| `lib/vogelfrei/brett.dart`, `teile.dart` | die Karte bei Tag und Nacht, Figuren, Stücke, Marken |
| `lib/vogelfrei/spieltisch.dart` | die Bedienung am Brett, für allein und zusammen |
| `lib/vogelfrei/rueckblick.dart` | der Film am Ende und die Zahlen dazu |
| `lib/vogelfrei/einzeln.dart`, `runde_seite.dart` | allein, zusammen |
| `lib/vogelfrei/vogelfrei_seite.dart`, `winterbild.dart` | Startseite mit dem Wartesaal |
| `lib/vogelfrei/stand.dart` | was sich das Spiel merkt (`Vogelstand`) |

Karte, Städte und Strecken kommen aus „Die Elstern“ (`content/elstern/vorrat.json`): Wer dort eine Stadt anfügt, hat sie auch hier.

## Weiterschreiben

1. Texte stehen in `tool/vogelfrei/figuren.txt`, `saetze.txt` (Auskünfte, Schlagzeilen) und `abende.txt`. Danach `python3 tool/vogelfrei/bauen.py`; es meldet Ziffern, Gedankenstriche und zu lange Sätze.
2. Wer an Regeln oder Karten dreht, lässt `flutter test --no-pub tool/vogelfrei/waage_test.dart` laufen: Es spielt viele Partien Rechner gegen Rechner und zeigt, wie oft welche Seite gewinnt (`N`, `F`, `STUFEN`, `ABENDE=1`). Gleich starke Seiten sollen nahe an der Hälfte liegen.
3. Bilder von allen Seiten: `flutter test --no-pub tool/bild/vogelfrei_test.dart` (`SZENE=start,elster,polizei,gruppe,netz`, `GERAET=pc`, `KLEIN=1`, `SPRACHE=en`).
4. `test/vogelfrei/seite_test.dart` spielt ganze Partien über die Knöpfe, auch zu viert mit eigenen Handys. `flucht_test.dart` prüft, dass das Notizbuch die richtige Stadt nie durchstreicht.

Das Ende der Winterabende nicht in Bildern und Texten nach außen verraten.
