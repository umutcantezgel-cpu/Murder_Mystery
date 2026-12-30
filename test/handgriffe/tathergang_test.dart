import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/tathergang_spiel.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  test('Ein neuer Augenblick beginnt, wo der letzte aufhörte', () {
    final s = TathergangSpiel(hallenSzene)..setze('butler', 'garderobe');
    expect(s.figur, 'zofe', reason: 'die nächste Figur ist an der Reihe');
    s.geheZu(1);
    expect(s.moment.stellung, {'butler': 'garderobe'});
    s
      ..setze('butler', 'treppe')
      ..geheZu(0);
    expect(s.moment.stellung, {'butler': 'garderobe'});
  });

  test('Der erste Widerspruch zählt, Fehlendes kostet nichts', () {
    final s = TathergangSpiel(hallenSzene)..setze('butler', 'garderobe');
    expect(s.pruefe(0), (figur: 'witwe', art: Einwand.fehlt));
    s.merke(0, einwand: Einwand.fehlt);
    s
      ..setze('witwe', 'kamin')
      ..setze('zofe', 'uhr');
    expect(s.pruefe(0), (figur: 'zofe', art: Einwand.nichtHier));
    s
      ..merke(0, einwand: Einwand.nichtHier)
      ..setze('zofe', null);
    expect(s.pruefe(0), (figur: 'witwe', art: Einwand.woanders));
    s.setze('witwe', 'garderobe');
    expect(s.pruefe(0), isNull);
    expect(s.versuche, 1);
  });

  test('Mehrere richtige Plätze und Figuren, über die nichts bekannt ist', () {
    final s = TathergangSpiel({
      'figuren': ['a', 'b'],
      'plaetze': [
        {'id': 'x'},
        {'id': 'y'},
      ],
      'momente': [
        {
          'zeit': '9:00',
          'loesung': {
            'a': ['x', 'y'],
          },
        },
      ],
    })..setze('a', 'y');
    expect(s.pruefe(0), isNull);
    s.merke(0);
    expect(s.ergebnis.guete, 3);
  });

  test('Was schon stimmte, muss man nicht jedes Mal wieder von vorn ansehen', () {
    final s = TathergangSpiel(hallenSzene);
    while (s.tipp() != null) {}
    expect(s.anfang, 0);
    s.merke(2, einwand: Einwand.woanders);
    expect(s.anfang, 1, reason: 'einen Augenblick vorher, damit man sieht, woher jemand kommt');
    s
      ..geheZu(2)
      ..setze('zofe', 'uhr');
    expect((s.momente[1].stimmt, s.anfang), (true, 1));
    s
      ..geheZu(0)
      ..setze('zofe', 'uhr');
    expect(s.anfang, 0, reason: 'wer vorn etwas ändert, sieht wieder alles');
  });

  test('Tipps stellen nacheinander alles richtig', () {
    final s = TathergangSpiel(hallenSzene);
    var n = 0;
    while (s.tipp() != null) {
      n++;
    }
    expect([for (var i = 0; i < 3; i++) s.pruefe(i)], [null, null, null]);
    expect(n, lessThan(9));
    s.merke(2);
    expect(s.ergebnis.gefunden, {'halle_geklaert'});
    expect(s.ergebnis.guete, 1);
  });

  testWidgets('Aufstellen, Widerspruch, Tipp und ablaufen lassen', (t) async {
    HandgriffErgebnis? e;
    await zeigeHandgriff(t, hallenSzene, daten: klassenDaten('ravensmoor'), onFertig: (x) => e = x);
    // Der Raum lädt über mehrere Bilder.
    await warte(t, 20);
    // Pell in der Leiste greifen und irgendwo auf die Bühne ziehen: kein Platz, nichts passiert.
    await t.drag(find.byKey(const ValueKey('tatfigur-butler')), const Offset(0, -60));
    await warte(t, 2);
    await t.sendKeyEvent(LogicalKeyboardKey.keyF);
    await warte(t, 25);
    expect(find.textContaining('fehlt noch'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyT);
      await warte(t, 1);
    }
    await t.tap(find.byKey(const Key('tathergang-los')));
    await warte(t, 5);
    expect(find.byKey(const Key('tathergang-los')), findsNothing, reason: 'während es läuft, ruht der Knopf');
    for (var i = 0; i < 60 && find.text('So war es').evaluate().isEmpty; i++) {
      await warte(t, 10);
    }
    expect(find.text('So war es'), findsOneWidget);
    await warte(t, 5);
    await t.tap(find.text('Weiter'));
    await warte(t, 3);
    expect(e?.geschafft, isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Mit den Pfeiltasten von Platz zu Platz, E stellt hin, unten liegen die Figuren', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await zeigeHandgriff(t, hallenSzene, daten: klassenDaten('ravensmoor'), groesse: const Size(1280, 720));
    await warte(t, 20);
    // Der erste Druck zeigt nur, wo man ist, der zweite stellt hin.
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(find.textContaining('hinstellen'), findsOneWidget);
    double blass(String id) => t.widget<Opacity>(find.descendant(of: find.byKey(ValueKey('tatfigur-$id')), matching: find.byType(Opacity)).first).opacity;
    final erste = (hallenSzene['figuren']! as List).first as String;
    expect(blass(erste), 1);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(blass(erste), 0.5, reason: 'steht jetzt im Raum, die Nächste ist dran');
    // Hinunter bis zur Reihe der Figuren und dort zurück zur ersten.
    for (var i = 0; i < 8; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await warte(t, 1);
    }
    for (var i = 0; i < 6 && blass(erste) < 1; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await warte(t, 1);
    }
    expect(blass(erste), 1, reason: 'wieder gewählt');
    // Stehen alle, führt E durch die Uhrzeiten und spielt am Ende ab. Dort überspringt es die Wege.
    final figuren = hallenSzene['figuren']! as List, uhr = hallenSzene['momente']! as List;
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    for (var i = 0; i < 12 && find.textContaining('weiter').evaluate().isEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 1);
    }
    expect(find.textContaining('weiter'), findsOneWidget);
    expect([for (final f in figuren) blass(f as String)].where((b) => b < 1), hasLength(figuren.length - 1), reason: 'alle stehen, eine ist gewählt');
    for (var i = 0; i < uhr.length * 2 && find.byKey(const Key('tathergang-los')).evaluate().isNotEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 1);
    }
    expect(find.byKey(const Key('tathergang-los')), findsNothing, reason: 'es läuft ab');
    for (var i = 0; i < 40 && find.byKey(const Key('tathergang-los')).evaluate().isEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 4);
    }
    expect(find.byKey(const Key('tathergang-los')), findsOneWidget, reason: 'alle am selben Ort, das kann nicht stimmen');
    // Wegnehmen geht weiter mit Entf.
    await t.sendKeyEvent(LogicalKeyboardKey.delete);
    await warte(t, 2);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });
}
