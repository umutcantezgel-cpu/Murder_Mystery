import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kerbzettel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kerbzettel.dart';
import 'package:mordakte/handgriffe/kerbzettel_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    KerbSpiel neu([Map<String, Object?> dazu = const {}]) => KerbSpiel({...kerbzettelSzene, ...dazu});

    void dreheAuf(KerbSpiel s, int i) {
      while (s.stuecke[i].dreh != 0) {
        expect(s.drehe(i), Kerbding.gedreht);
      }
    }

    test('nur richtig herum und am richtigen Platz bleibt ein Stück liegen', () {
      final s = neu();
      expect(s.lose, [2, 3]);
      expect(s.stuecke[2].dreh, isNot(0));
      expect(s.lege(2, s.stuecke[2].platz), Kerbding.passtnicht);
      dreheAuf(s, 2);
      expect(s.lege(2, s.stuecke[3].platz), Kerbding.passtnicht);
      expect(s.lege(2, const Offset(1, 3)), isNull, reason: 'Auf dem Tuch darf es liegen.');
      expect(s.lege(2, s.stuecke[2].platz + const Offset(0.3, -0.2)), Kerbding.gelegt);
      expect(s.drehe(2), isNull);
      dreheAuf(s, 3);
      expect(s.lege(3, s.stuecke[3].platz), Kerbding.beisammen);
      expect(s.phase, Kerbphase.farbe);
      expect(s.fehler, 2);
    });

    test('das Loch verschwindet nur über dem richtigen Jahr', () {
      final s = neu({'lose': 1, 'gerade': true});
      expect(s.lege(3, s.stuecke[3].platz), Kerbding.beisammen);
      expect(s.ton(1891), 1);
      expect(s.ton(0), 0);
      expect(s.halte(0, 0), Kerbding.dunkel);
      expect(s.halte(3, 0), Kerbding.hell);
      expect(s.halte(1, 0), Kerbding.jahr);
      expect(s.halte(1, 0), isNull);
      expect(s.halte(3, 1), Kerbding.jahr);
      expect(s.halte(3, 2), Kerbding.jahr);
      expect(s.halte(0, 3), Kerbding.allejahre);
      expect(s.stationen, [1891, 1927, 0]);
      final gehoert = <Kerbding>[];
      for (var i = 0; i < 400; i++) {
        s.schritt(0.05, gehoert.add);
      }
      expect(gehoert, [Kerbding.licht, Kerbding.licht, Kerbding.licht, Kerbding.fertig]);
      expect(s.ergebnis.guete, 3);
    });

    test('ohne Fächer ist man fertig, wenn alles liegt, und nur mit Tipps kommt man durch', () {
      final ohne = {...kerbzettelSzene}..remove('jahre');
      for (final szene in [ohne, kerbzettelSzene]) {
        final s = KerbSpiel(szene);
        for (var i = 0; i < 40 && !s.geschafft; i++) {
          s.tipp();
        }
        expect(s.geschafft, isTrue);
        expect(s.mitJahren, szene == kerbzettelSzene);
      }
    });

    test('Nachbarn haben denselben Rand, und nichts liegt außerhalb', () {
      const g = Size(57, 123.5);
      final s = KerbSpiel(const {
        'spalten': 3,
        'stuecke': [
          {'text': 'a'},
          {'text': 'b'},
          {'text': 'c'},
          {'text': 'd'},
          {'text': 'e'},
          {'text': 'f'},
        ],
      }), p = Kerbplan(const Rect.fromLTWH(0, 12, 57, 100), g, s);
      // Von jedem Punkt des Bogens liegt genau ein Stück darunter.
      final pfade = [for (var i = 0; i < 6; i++) p.stueck(i).shift(p.feld(i).topLeft)];
      for (var x = 0.05; x < 2.95; x += 0.071) {
        for (var y = 0.05; y < 1.95; y += 0.057) {
          expect(pfade.where((q) => q.contains(p.zu(Offset(x, y)))).length, 1, reason: '$x $y');
        }
      }
      for (final i in s.lose) {
        final q = s.stuecke[i].dreh.isOdd, r = Rect.fromCenter(center: p.lose[i], width: (q ? p.hoehe : p.breit) * p.klein, height: (q ? p.breit : p.hoehe) * p.klein);
        expect(p.ablage.inflate(0.1).contains(r.topLeft) && p.ablage.inflate(0.1).contains(r.bottomRight), isTrue, reason: '$i $r ${p.ablage}');
      }
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, kerbzettelSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Kerbzettel)) as dynamic, s = z.spiel as KerbSpiel, p = z.plan as Kerbplan, u = z.einheit as double;
      expect(find.text('Merle hält den Atem an.'), findsOneWidget);
      Future<void> zieh(Offset von, Offset nach) async {
        final g = await t.startGesture(von * u);
        for (var j = 1; j <= 5; j++) {
          await g.moveTo(Offset.lerp(von, nach, j / 5)! * u);
          await warte(t, 3);
        }
        await warte(t, 10);
        await g.up();
        await warte(t, 3);
      }

      for (final i in s.lose.toList()) {
        while (s.stuecke[i].dreh != 0) {
          await t.tapAt(p.lose[i] * u);
          await warte(t, 3);
        }
        await zieh(p.lose[i], p.zu(s.stuecke[i].platz));
        expect(s.stuecke[i].liegt, isTrue);
        await warte(t, 10);
      }
      expect(find.text('Der Zacken greift.'), findsOneWidget);
      for (var i = 0; i < 300 && find.text('Merle klappt einen Fächer auf.').evaluate().isEmpty; i++) {
        await warte(t, 1);
      }
      // Ein Blatt ziehen, und danach nur noch tippen: erst das Blatt, dann das Stück.
      final finger = p.zu(s.stuecke[0].platz) + Offset(0, 10 * p.k);
      await zieh(p.loch(1), finger);
      await warte(t, 24);
      expect(s.stuecke[0].datiert, isTrue);
      for (var i = 1; i < 4; i++) {
        await t.tapAt(p.loch(s.jahre.indexOf(s.stuecke[i].jahr!)) * u);
        await warte(t, 4);
        await t.tapAt(p.zu(s.stuecke[i].platz) * u);
        await warte(t, 26);
        expect(s.stuecke[i].datiert, isTrue, reason: '$i');
      }
      expect(s.geschafft, isTrue);
      for (var i = 0; i < 600 && !s.fertig; i++) {
        await warte(t, 1);
        if (s.stufe == 0) expect(find.text('Der Anfang kam zuletzt.'), findsNothing);
      }
      await warte(t, 4);
      expect(find.text('Der Anfang kam zuletzt.'), findsOneWidget);
      await t.tap(find.byKey(const Key('kerbzettel-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }
}
