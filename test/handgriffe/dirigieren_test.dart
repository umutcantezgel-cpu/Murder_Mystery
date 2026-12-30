import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/chorlieder.dart';
import 'package:mordakte/handgriffe/dirigieren.dart';
import 'package:mordakte/handgriffe/dirigieren_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

DirigierSpiel _neu() => DirigierSpiel(dirigierenSzene);

void _warte(DirigierSpiel s, double sekunden, [Chormelder? melde]) {
  for (var t = 0.0; t < sekunden; t += 0.02) {
    s.schritt(0.02, melde ?? (_) {});
  }
}

/// Dirigiert das Blatt zu Ende, alle [takt] Sekunden ein Schlag, und wartet, wenn eine Laterne kommt.
List<Chorsagt> _dirigiere(DirigierSpiel s, {double takt = 0.5}) {
  final hoert = <Chorsagt>[];
  for (var i = 0; i < 20000 && s.lage == Chorlage.dirigieren; i++) {
    if (!s.leuchtet && s.seitSchlag >= takt) s.schlage(hoert.add);
    s.schritt(0.02, hoert.add);
  }
  return hoert;
}

void main() {
  group('Lieder', () {
    test('Jedes Lied hat höchstens zwölf Takte, und jeder Ton liegt in einer Menschenstimme', () {
      for (final MapEntry(:key, value: l) in chorlieder.entries) {
        expect(l.takt, inInclusiveRange(2, 4), reason: key);
        expect(l.schlaege, inInclusiveRange(8, 32), reason: key);
        for (final (dauer, a, b, t1, t2) in l.satz) {
          expect(dauer, greaterThan(0), reason: key);
          for (final m in [a, b, t1, t2]) {
            expect(m == 0 || (m >= 36 && m <= 67), isTrue, reason: '$key $m');
          }
        }
      }
    });

    test('Die Schläge zusammen geben genau alle Töne, keiner fehlt und keiner klingt doppelt', () {
      for (final MapEntry(:key, value: l) in chorlieder.entries) {
        final gesungen = [for (var n = 0; n < l.schlaege; n++) ...l.imSchlag(n)];
        expect(gesungen.length, l.satz.where((n) => n.$2 > 0).length, reason: key);
        expect(gesungen.where((x) => x.$1 < -0.001 || x.$1 > 0.999), isEmpty, reason: key);
      }
    });
  });

  group('Regeln', () {
    test('Das richtige Lied, ruhig dirigiert: sie nicken, und die nächste Frage kommt', () {
      final s = _neu();
      expect(s.waehle(s.richtiges, (_) {}), isTrue);
      expect(_dirigiere(s), contains(Chorsagt.richtig));
      expect((s.lage, s.erledigt), (Chorlage.nickt, 1));
      _warte(s, 3);
      expect((s.lage, s.nr, s.blatt), (Chorlage.waehlen, 1, null));
    });

    test('Ein falsches Lied brechen sie nach der halben Strophe ab', () {
      final s = _neu()..waehle(3, (_) {});
      final hoert = _dirigiere(s);
      expect(hoert.last, Chorsagt.falsch);
      expect(hoert.where((x) => x == Chorsagt.schlag).length, lessThan(chorlieder['mond']!.schlaege));
      expect((s.fehler, s.erledigt), (1, 0));
      _warte(s, 3);
      expect((s.lage, s.nr), (Chorlage.waehlen, 0));
    });

    test('Mitten im Lied darf man es sich anders überlegen', () {
      final s = _neu()..waehle(3, (_) {});
      s
        ..schlage((_) {})
        ..waehle(1, (_) {});
      expect((s.blatt, s.schlag, s.fehler), (1, 0, 0));
    });

    test('Das Tempo folgt der Hand', () {
      final langsam = _neu()..waehle(1, (_) {}), schnell = _neu()..waehle(1, (_) {});
      _dirigiere(langsam, takt: 0.8);
      _dirigiere(schnell, takt: 0.3);
      expect(langsam.tempo, greaterThan(0.7));
      expect(schnell.tempo, lessThan(0.4));
    });

    test('Wer rast, dem kommt keiner nach, und es zählt nicht', () {
      final s = _neu()..waehle(1, (_) {}), hoert = <Chorsagt>[];
      expect(s.schlage(hoert.add), isTrue);
      _warte(s, 0.06);
      expect(s.schlage(hoert.add), isFalse);
      expect(hoert, [Chorsagt.schlag, Chorsagt.schnell]);
      expect(s.schlag, 1);
    });

    DirigierSpiel mitLicht() {
      final s = _neu()..waehle(1, (_) {});
      _dirigiere(s);
      _warte(s, 3);
      s.waehle(s.richtiges, (_) {});
      while (s.licht < 0) {
        if (s.seitSchlag > 0.5) s.schlage((_) {});
        s.schritt(0.02, (_) {});
      }
      return s;
    }

    test('Kommt die Laterne, wartet man, und dann geht es weiter', () {
      final s = mitLicht(), n = s.schlag, hoert = <Chorsagt>[];
      _warte(s, 5, hoert.add);
      expect(hoert, [Chorsagt.weiter]);
      expect((s.schlag, s.erwischt, s.licht), (n, 0, -1));
    });

    test('Wer weiterwinkt, wird einmal erwischt und verliert drei Schläge', () {
      final s = mitLicht(), n = s.schlag, hoert = <Chorsagt>[];
      _warte(s, 1.5);
      for (var i = 0; i < 4; i++) {
        s.schlage(hoert.add);
      }
      expect(hoert, [Chorsagt.ertappt]);
      expect((s.schlag, s.erwischt), (n - 3, 1));
    });

    test('Der erste Tipp lässt das Blatt leuchten, der zweite dirigiert', () {
      final s = _neu()..tipp((_) {});
      expect(s.glimmt, 1);
      s.tipp((_) {});
      _warte(s, 20);
      expect(s.erledigt, 1);
    });
  });

  group('Mit dem Finger', () {
    for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1536, 864))]) {
      testWidgets(name, (t) async {
        HandgriffErgebnis? raus;
        await zeigeHandgriff(t, dirigierenSzene, groesse: groesse, onFertig: (e) => raus = e);
        final z = t.state(find.byType(Dirigieren)) as dynamic, s = z.spiel as DirigierSpiel, u = z.einheit as double;
        for (var i = 0; i < 400 && !s.fertig; i++) {
          if (s.lage == Chorlage.waehlen) {
            await t.tapAt((z.plan.blaetter[s.richtiges] as Rect).center * u);
            await warte(t, 3);
          }
          if (s.lage != Chorlage.dirigieren || s.schlag >= s.ziel || s.licht >= 0) {
            await warte(t, 3);
            continue;
          }
          final f = await t.startGesture((z.ziel as Offset) * u);
          while (s.lage == Chorlage.dirigieren && s.schlag < s.ziel && s.licht < 0) {
            await warte(t, 3);
            await f.moveTo((z.ziel as Offset) * u);
          }
          await f.up();
        }
        await warte(t, 15);
        expect((s.fertig, s.fehler, s.erwischt), (true, 0, 0));
        await t.tap(find.byKey(const Key('dirigieren-fertig')));
        await warte(t, 2);
        expect((raus?.geschafft, raus?.guete), (true, 3));
      });
    }

    testWidgets('Tippen reicht, man muss nicht ziehen', (t) async {
      await zeigeHandgriff(t, dirigierenSzene, groesse: const Size(390, 844));
      final z = t.state(find.byType(Dirigieren)) as dynamic, s = z.spiel as DirigierSpiel, u = z.einheit as double;
      await t.tapAt((z.plan.blaetter[1] as Rect).center * u);
      await warte(t, 3);
      for (var i = 0; i < 4; i++) {
        await t.tapAt((z.ziel as Offset) * u);
        await warte(t, 5);
      }
      expect((s.blatt, s.schlag), (1, 4));
    });
  });

  testWidgets('Nur mit Tasten: Blatt aufs Pult, dann im Takt drücken', (t) async {
    await zeigeHandgriff(t, dirigierenSzene, groesse: const Size(1536, 864));
    final s = (t.state(find.byType(Dirigieren)) as dynamic).spiel as DirigierSpiel;
    for (var i = 0; i < 400 && s.erledigt < 1; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 5);
    }
    expect(s.erledigt, 1);
  });

  testWidgets('Nur mit Tipps kommt man auch durch', (t) async {
    await zeigeHandgriff(t, dirigierenSzene, groesse: const Size(390, 844));
    final s = (t.state(find.byType(Dirigieren)) as dynamic).spiel as DirigierSpiel;
    for (var i = 0; i < 300 && !s.fertig; i++) {
      await t.tap(find.text('Tipp'), warnIfMissed: false);
      await warte(t, 5);
    }
    expect(s.fertig, isTrue);
  });
}
