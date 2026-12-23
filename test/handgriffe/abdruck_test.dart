import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/abdruck_spiel.dart';
import 'package:mordakte/handgriffe/bild/fingerbild.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

AbdruckSpiel spiel([Map<String, Object?> anders = const {}]) => AbdruckSpiel({...glasSzene, ...anders}, const Size(28, 38))..vermesse(const Rect.fromLTRB(2, 15, 55, 107));

void staeube(AbdruckSpiel s, Abdruck a) {
  s.beginneStrich(s.nachWelt(a.ort + const Offset(-4, -5)));
  for (final o in const [Offset(4, -3), Offset(-4, 0), Offset(4, 3), Offset(-4, 5)]) {
    s.bewege(s.nachWelt(a.ort + o), streicht: true);
  }
}

void laufe(AbdruckSpiel s) {
  for (var i = 0; i < 300 && s.schritt(0.02); i++) {}
}

void main() {
  test('Ein Abdruck wird erst unter dem Pinsel klar', () {
    final s = spiel(), a = s.abdruecke.first;
    expect(s.bei(s.nachWelt(a.ort)), isNull);
    staeube(s, a);
    expect(s.bei(s.nachWelt(a.ort)), a);
    expect(s.abdruecke.last.klar, isFalse);
  });

  test('Nur die richtige Karte passt, Irrtümer kosten Güte', () {
    final s = spiel(), a = s.abdruecke.first;
    staeube(s, a);
    s.ziehAb(a);
    laufe(s);
    expect(s.phase, Abdruckphase.vergleichen);
    expect(s.passt(), isFalse, reason: 'die Köchin war es nicht');
    expect(s.kartei.first.ausgeschlossen, isTrue);
    expect(s.keine(), isFalse);
    s.blaettere(2);
    expect(s.passt(), isTrue);
    laufe(s);
    expect(s.genug, isTrue, reason: 'der verwischte zählt nicht');
    expect(s.ergebnis.gefunden, {'daumen'});
    expect(s.ergebnis.guete, 2);
    expect(s.merkpunkte.length, greaterThanOrEqualTo(3));
  });

  test('Steht die Person nicht in der Kartei, ist „Keine passt“ richtig', () {
    final s = spiel({
      'abdruecke': [
        {'id': 'fremd', 'person': 'unbekannt', 'x': 50, 'y': 50},
      ],
    });
    s.ziehAb(s.abdruecke.first);
    laufe(s);
    expect(s.keine(), isTrue);
    expect(s.ergebnis.guete, 3);
  });

  test('Jede Person hat ihr eigenes, immer gleiches Muster', () {
    final a = Fingerbild(samenAus('gaertner')).linien(zeilen: 60), b = Fingerbild(samenAus('gaertner')).linien(zeilen: 60);
    expect(a, b);
    final alle = {
      for (final p in ['gaertner', 'koechin', 'neffe', 'aerztin', 'pfarrer', 'zofe', 'butler', 'graf']) Fingerbild(samenAus(p)).linien(zeilen: 60).take(40).join(' '),
    };
    expect(alle.length, 8);
  });

  testWidgets('Mit Finger und Tasten: stäuben, abziehen, blättern, festlegen', (t) async {
    HandgriffErgebnis? e;
    await zeigeHandgriff(t, glasSzene, onFertig: (r) => e = r);
    final m = t.getCenter(find.byKey(const Key('abdruck-flaeche'))) + const Offset(0, -4);
    final g = await t.startGesture(m + const Offset(-90, -70));
    for (final o in const [Offset(20, -50), Offset(-100, -30), Offset(20, -10), Offset(-100, 10), Offset(20, 30)]) {
      await g.moveTo(m + o);
    }
    await g.up();
    await t.pump();
    await t.tapAt(m + const Offset(-42, -17));
    await warte(t, 26);
    expect(find.text('1 von 5'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await t.pump();
    expect(find.text('3 von 5'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.keyF);
    await warte(t, 40);
    expect(find.text('Anton Raab'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t);
    expect(find.textContaining('Das zweite Glas gehört also dem Gärtner'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(e!.guete, 3);
    await t.pumpWidget(const SizedBox());
  });
}
