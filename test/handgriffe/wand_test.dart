import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

Finder _zettel(int i) => find.byKey(ValueKey('zettel-$i'));
const _pruefen = Key('handgriff-pruefen'), _tipp = Key('handgriff-tipp');

Future<void> _pruefe(WidgetTester t) async {
  await t.tap(find.byKey(_pruefen));
  await warte(t, 30);
}

/// Oben nach unten, bei gleicher Höhe links nach rechts.
List<int> _ordnung(WidgetTester t, int n) {
  final l = [for (var i = 0; i < n; i++) i];
  return l..sort((a, b) => t.getCenter(_zettel(a)).dy.compareTo(t.getCenter(_zettel(b)).dy));
}

void main() {
  setUpAll(echteSchriften);

  group('Reihe', () {
    testWidgets('hängt nie schon richtig und lässt sich ziehen, bis sie stimmt', (t) async {
      final fertig = <HandgriffErgebnis>[], staende = <Object>[];
      await zeigeHandgriff(t, reiheSzene, onFertig: fertig.add, onStand: staende.add);
      await warte(t);
      expect(_ordnung(t, 5), isNot([0, 1, 2, 3, 4]));
      for (var i = 0; i < 5; i++) {
        final dort = _ordnung(t, 5)[i], ziel = t.getCenter(_zettel(dort));
        if (dort == i) continue;
        await t.dragFrom(t.getCenter(_zettel(i)), Offset(0, ziel.dy - t.getCenter(_zettel(i)).dy - 12), kind: PointerDeviceKind.touch);
        await warte(t, 12);
      }
      expect(_ordnung(t, 5), [0, 1, 2, 3, 4]);
      expect(staende.last, [0, 1, 2, 3, 4]);
      await _pruefe(t);
      expect(fertig.single.guete, 3);
    });

    testWidgets('geht mit Tasten: nehmen, wandern, anstecken', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, reiheSzene, onFertig: fertig.add);
      Future<void> taste(LogicalKeyboardKey k) async {
        await t.sendKeyEvent(k);
        await warte(t, 6);
      }

      await taste(LogicalKeyboardKey.enter);
      for (var ziel = 0; ziel < 5; ziel++) {
        for (var i = 0; i < 5; i++) {
          await taste(LogicalKeyboardKey.arrowUp);
        }
        for (var i = _ordnung(t, 5).indexOf(ziel); i > 0; i--) {
          await taste(LogicalKeyboardKey.arrowDown);
        }
        final hoch = _ordnung(t, 5).indexOf(ziel) - ziel;
        await taste(LogicalKeyboardKey.enter);
        for (var i = 0; i < hoch; i++) {
          await taste(LogicalKeyboardKey.arrowUp);
        }
        await taste(LogicalKeyboardKey.enter);
      }
      await taste(LogicalKeyboardKey.keyF);
      await warte(t, 30);
      expect(fertig.single.guete, 3);
    });

    testWidgets('Tipps hängen einen Zettel nach dem anderen richtig', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, reiheSzene, onFertig: fertig.add);
      await _pruefe(t);
      expect(fertig, isEmpty);
      for (var i = 0; i < 6; i++) {
        await t.tap(find.byKey(_tipp));
        await warte(t, 12);
      }
      expect(_ordnung(t, 5), [0, 1, 2, 3, 4]);
      await _pruefe(t);
      expect(fertig.single.guete, 1);
    });

    testWidgets('macht nach einer Pause da weiter, wo man war', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, reiheSzene, onFertig: fertig.add, stand: [0, 1, 2, 3, 4]);
      await _pruefe(t);
      expect(fertig.single.guete, 3);
    });
  });

  group('Fäden', () {
    testWidgets('ziehen, umhängen und lösen', (t) async {
      final fertig = <HandgriffErgebnis>[], staende = <Object>[];
      await zeigeHandgriff(t, faedenSzene, onFertig: fertig.add, onStand: staende.add);
      await warte(t);
      Future<void> zieh(int von, Offset nach) async {
        await t.dragFrom(t.getCenter(_zettel(von)), nach - t.getCenter(_zettel(von)));
        await warte(t, 5);
      }

      await zieh(0, t.getCenter(_zettel(5)));
      expect(staende.last, [1, -1, -1, -1]);
      // Das Ende vom rechten Zettel zum nächsten tragen.
      await zieh(5, t.getCenter(_zettel(4)));
      expect(staende.last, [0, -1, -1, -1]);
      await zieh(0, const Offset(195, 700));
      expect(staende.last, [-1, -1, -1, -1]);
      expect(find.byKey(_pruefen), findsNothing);
      // Von rechts nach links geht es auch.
      await zieh(4, t.getCenter(_zettel(0)));
      for (var i = 1; i < 4; i++) {
        await zieh(i, t.getCenter(_zettel(4 + i)));
      }
      await _pruefe(t);
      expect(fertig.single.guete, 3);
    });

    testWidgets('wer mitspielt, spannt an derselben Wand', (t) async {
      final staende = <Object>[];
      Future<void> von(Object? stand) => zeigeHandgriff(t, faedenSzene, stand: stand, onStand: staende.add);
      await von(null);
      await warte(t);
      await von([1, -1, -1, -1]);
      await t.tap(_zettel(2));
      await t.tap(_zettel(6));
      await warte(t, 3);
      expect(staende.last, [1, -1, 2, -1]);
      // Beim Ziehen wartet der fremde Stand. Danach gilt, was hier gesetzt wurde.
      final zug = await t.startGesture(t.getCenter(_zettel(3)));
      await zug.moveBy(const Offset(40, 0));
      await zug.moveTo(t.getCenter(_zettel(7)));
      await von([0, -1, 2, -1]);
      await warte(t, 2);
      await zug.up();
      await warte(t, 3);
      expect(staende.last, [1, -1, 2, 3]);
      // Wer nichts geändert hat, übernimmt ihn gleich.
      await von([0, 1, 2, 3]);
      await _pruefe(t);
      expect(find.byKey(_pruefen), findsNothing);
      final anzahl = staende.length;
      await von([0, 1, 2, -1]);
      await warte(t);
      expect(staende, hasLength(anzahl));
    });

    testWidgets('antippen statt ziehen, falsch prüfen kostet Güte', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, faedenSzene, onFertig: fertig.add);
      await warte(t);
      Future<void> verbinde(int l, int r) async {
        await t.tap(_zettel(l));
        await t.tap(_zettel(4 + r));
        await warte(t, 3);
      }

      for (final (l, r) in [(0, 1), (1, 0), (2, 2), (3, 3)]) {
        await verbinde(l, r);
      }
      await _pruefe(t);
      expect(fertig, isEmpty);
      await verbinde(0, 0);
      await verbinde(1, 1);
      await _pruefe(t);
      expect(fertig.single.guete, 2);
    });

    testWidgets('Tipps spannen einen Faden nach dem anderen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, faedenSzene, onFertig: fertig.add);
      for (var i = 0; i < 4; i++) {
        await t.tap(find.byKey(_tipp));
        await warte(t, 5);
      }
      await _pruefe(t);
      expect(fertig.single.guete, 1);
    });
  });

  group('Stempel', () {
    testWidgets('antippen stempelt, noch einmal nimmt es weg', (t) async {
      final fertig = <HandgriffErgebnis>[], staende = <Object>[];
      await zeigeHandgriff(t, stempelSzene, onFertig: fertig.add, onStand: staende.add);
      await warte(t);
      await t.tap(_zettel(0));
      await t.tap(_zettel(4));
      await warte(t);
      await _pruefe(t);
      expect(fertig, isEmpty);
      // Mehr als zwei Abdrücke gibt es nicht.
      await t.tap(_zettel(2));
      await warte(t);
      expect(staende.last, [0, 4]);
      await t.tap(_zettel(4));
      await t.tap(_zettel(2));
      await warte(t);
      await _pruefe(t);
      expect(fertig.single.guete, 2);
    });

    testWidgets('den Stempel selbst auf den Zettel ziehen', (t) async {
      final staende = <Object>[];
      await zeigeHandgriff(t, stempelSzene, onStand: staende.add);
      await warte(t);
      final unten = t.getBottomLeft(_zettel(4)).dy + 14 + 60, ziel = t.getCenter(_zettel(2));
      await t.dragFrom(Offset(195, unten), ziel + const Offset(0, 22) - Offset(195, unten));
      await warte(t);
      expect(staende.last, [2]);
    });

    testWidgets('Tipps lassen falsche Zettel fallen, die richtigen bleiben', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, stempelSzene, onFertig: fertig.add);
      await warte(t);
      for (var i = 0; i < 5; i++) {
        await t.tap(find.byKey(_tipp));
        await warte(t, 12);
      }
      for (final i in [1, 3, 4]) {
        expect(t.getTopLeft(_zettel(i)).dy, greaterThan(844));
      }
      await t.tap(_zettel(0));
      await t.tap(_zettel(2));
      await warte(t);
      await _pruefe(t);
      expect(fertig.single.guete, 1);
    });
  });

  testWidgets('Reihe und Stempel übernehmen, was jemand anderes gesetzt hat', (t) async {
    await zeigeHandgriff(t, reiheSzene);
    await zeigeHandgriff(t, reiheSzene, stand: [4, 3, 2, 1, 0]);
    await warte(t);
    expect(_ordnung(t, 5), [4, 3, 2, 1, 0]);
    // Ein Stand, der nicht passt, ändert nichts.
    await zeigeHandgriff(t, reiheSzene, stand: [0, 0, 1]);
    await warte(t);
    expect(_ordnung(t, 5), [4, 3, 2, 1, 0]);

    final staende = <Object>[];
    await zeigeHandgriff(t, stempelSzene, onStand: staende.add);
    await zeigeHandgriff(t, stempelSzene, stand: [3], onStand: staende.add);
    await warte(t);
    await t.tap(_zettel(0));
    await warte(t);
    expect(staende.last, [3, 0]);
  });

  testWidgets('Vorleseprogramm: jeder Zettel und der Tipp lassen sich einzeln bedienen', (t) async {
    final lesen = t.ensureSemantics(), staende = <Object>[];
    await zeigeHandgriff(t, stempelSzene, onStand: staende.add);
    await warte(t);
    final zettel = find.bySemanticsLabel('Der Mantel war heute im Regen.');
    expect(t.getSemantics(zettel), isSemantics(isButton: true, hasTapAction: true));
    t.semantics.tap(find.semantics.byLabel('Der Mantel war heute im Regen.'));
    await warte(t);
    expect(staende.last, [0]);
    expect(find.bySemanticsLabel('Der Mantel war heute im Regen., gestempelt'), findsOneWidget);
    t.semantics.tap(find.semantics.byLabel('Tipp'));
    await warte(t);
    expect(t.getSemantics(find.bySemanticsLabel('Ein falscher Zettel ist abgefallen.')), isSemantics(isLiveRegion: true));
    lesen.dispose();
  });

  for (final s in [reiheSzene, faedenSzene, stempelSzene]) {
    testWidgets('${s['handgriff']}: doppelte Schrift, wenig Bewegung und breiter Schirm', (t) async {
      for (final g in const [Size(360, 640), Size(1280, 720), Size(2560, 1080)]) {
        final fertig = <HandgriffErgebnis>[];
        await zeigeHandgriff(t, s, groesse: g, schrift: 2, ruhig: true, onFertig: fertig.add, schluessel: ValueKey(g));
        for (var i = 0; i < 6; i++) {
          await t.tap(find.byKey(_tipp));
          await warte(t, 2);
        }
        if (s == stempelSzene) {
          for (final i in [0, 2]) {
            await t.ensureVisible(_zettel(i));
            await warte(t, 2);
            await t.tap(_zettel(i));
            await warte(t, 2);
          }
        }
        await _pruefe(t);
        expect(fertig.single.geschafft, isTrue, reason: '$g');
      }
    });
  }
}
