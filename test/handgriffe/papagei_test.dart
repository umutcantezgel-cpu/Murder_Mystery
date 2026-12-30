import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/papagei.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/papagei.dart';
import 'package:mordakte/handgriffe/papagei_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

PapageiSpiel _neu([Map<String, Object?> dazu = const {}]) => PapageiSpiel({...papageiSzene, ...dazu});

/// Lässt die Uhr laufen und sammelt, was der Vogel dazu sagt.
List<Papasagt> _lauf(PapageiSpiel s, double sek) {
  final da = <Papasagt>[];
  for (var t = 0.0; t < sek; t += 0.05) {
    s.schritt(0.05, (w, {feder, stimme, ding}) => da.add(w));
  }
  return da;
}

void _still(Papasagt was, {Papafeder? feder, Papastimme? stimme, int? ding}) {}

Papafeder? _naechste(PapageiSpiel s, int v) {
  final st = s.stimmen[v];
  return st.ganz ? null : s.federn.where((f) => f.stimme == v && f.wort == st.worte[st.steckt] && (f.lage == Papalage.liegt || f.lage == Papalage.luft)).firstOrNull;
}

void _fang(PapageiSpiel s) {
  for (final v in [...s.jetzt]) {
    while (_naechste(s, v) != null) {
      s.nimm(_naechste(s, v)!, _still);
    }
  }
}

void main() {
  group('Regeln', () {
    test('ohne Zucker kein Wort, danach jede Stimme in ihrer Reihenfolge', () {
      final s = _neu();
      expect(_lauf(s, 5), isEmpty);
      expect((s.gibZucker(), s.gibZucker()), (true, false));
      expect(s.federn, hasLength(10));
      for (final v in const [0, 1]) {
        final eigene = [for (final f in s.federn) if (f.stimme == v) f];
        expect([for (final f in eigene) f.wort], s.stimmen[v].worte);
        expect([for (final f in eigene) f.folge], [for (var i = 0; i < eigene.length; i++) i]);
      }
      expect({for (final f in s.federn) f.platz}, hasLength(10), reason: 'jede hat ihren Platz');
      expect(_lauf(s, 9).where((w) => w == Papasagt.wort), hasLength(10));
      expect(s.federn.every((f) => f.lage == Papalage.liegt), isTrue, reason: 'nichts verschwindet, alles wartet');
    });

    test('die Anführungszeichen gehören zum Satz und nicht zu den Wörtern', () {
      final s = _neu();
      expect((s.stimmen.first.satz, s.stimmen.first.worte.first, s.stimmen.first.worte.last), ('„Erst essen, dann fragen.“', 'Erst', 'fragen.'));
    });

    test('zu früh ist ein Irrtum, sein eigenes Geplapper keiner', () {
      final s = _neu()..gibZucker();
      _lauf(s, 9);
      final spaet = s.federn.firstWhere((f) => f.stimme == 0 && f.folge == 2), selbst = s.federn.firstWhere((f) => f.stimme == null);
      expect((s.nimm(spaet, _still), s.irrtum, spaet.lage), (Papasagt.frueh, 1, Papalage.liegt));
      expect((s.nimm(selbst, _still), s.irrtum, selbst.lage), (Papasagt.eigen, 1, Papalage.weg));
    });

    test('zwei gleiche Wörter sind austauschbar', () {
      final s = _neu({'runden': [{'stimmen': ['hein']}, {'stimmen': ['tams', 'ohlsen']}]})..gibZucker();
      _lauf(s, 9);
      // „Ja, ja, und noch mal ja.“ hat kein doppeltes Wort, „ja,“ steht nur einmal da.
      final hinten = s.federn.firstWhere((f) => f.wort == 'ja.');
      expect(s.nimm(hinten, _still), Papasagt.frueh);
      final d = _neu({'stimmen': [{'id': 'a', 'satz': '„und nun und nun los“', 'ding': 'buch', 'name': 'A'}, {'id': 'b', 'satz': '„ja“', 'ding': 'uhr', 'name': 'B'}], 'runden': [{'stimmen': ['a', 'b']}]})..gibZucker();
      _lauf(d, 9);
      expect(d.nimm(d.federn.firstWhere((f) => f.stimme == 0 && f.folge == 2), _still), Papasagt.passt);
    });

    test('erst wenn alle Sätze hängen, kommen die Dinge, und das falsche nimmt er nicht', () {
      final s = _neu()..gibZucker();
      _lauf(s, 9);
      expect((s.greife(0), s.dran), (false, Papadran.worte));
      _fang(s);
      expect((s.dran, s.greife(2), s.greife(0)), (Papadran.dinge, false, true));
      expect((s.stecke(2, _still), s.hand, s.stimmen[0].erkannt), (false, 0, false));
      expect((s.stecke(0, _still), s.hand, s.erkannt), (true, null, 1));
      expect((s.stecke(0, _still), s.greife(1), s.stecke(1, _still)), (null, true, true));
      expect(s.dran, Papadran.pause);
      expect(_lauf(s, 2.2), [Papasagt.runde]);
      expect((s.runde, s.dran), (1, Papadran.zucker));
    });

    test('in der Luft gefangen zählt extra', () {
      final s = _neu()..gibZucker();
      _lauf(s, 1.3);
      final f = s.federn.firstWhere((f) => f.stimme != null && f.folge == 0 && f.lage == Papalage.luft);
      expect((s.nimm(f, _still), s.luft), (Papasagt.passt, 1));
    });

    test('Tipps bringen es zu Ende', () {
      final s = _neu();
      for (var i = 0; i < 20 && !s.geschafft; i++) {
        s.tipp(_still);
        _lauf(s, 6);
      }
      _lauf(s, 3);
      expect((s.fertig, s.irrtum, s.tipps, s.ergebnis.guete), (true, 0, 8, 0));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      for (final (n, m) in const [(2, 2), (3, 6)]) {
        final stimmen = [for (var i = 0; i < m; i++) {'id': 's$i', 'satz': '„Ganz bestimmt wieder pünktlich.“', 'ding': 'buch', 'name': 'Die Bibliothekarin'}];
        await zeigeHandgriff(t, {...papageiSzene, 'stimmen': stimmen, 'runden': [for (var i = 0; i < m; i += n) {'stimmen': [for (var k = 0; k < n; k++) 's${i + k}'], 'eigen': 'Zucker! Kuckuck! Lakritz!'}]}, groesse: g, schluessel: Key('$n'));
        final p = (t.state(find.byType(Papagei)) as dynamic).plan as Papageienplan, alles = Offset.zero & p.g, teile = [p.vogel, ...p.schnuere, p.theke];
        for (final (i, a) in teile.indexed) {
          expect(alles.contains(a.topLeft) && alles.contains(a.bottomRight), isTrue, reason: '$n $i');
          for (final b in teile.skip(i + 1)) {
            expect(a.deflate(0.05).overlaps(b.deflate(0.05)), isFalse, reason: '$n $i');
          }
        }
        for (final f in [...p.plaetze, ...p.dinge]) {
          expect(p.theke.contains(f.topLeft) && p.theke.contains(f.bottomRight), isTrue, reason: '$n');
          expect(f.shortestSide, greaterThan(4), reason: '$n: groß genug für einen Finger');
        }
        expect(p.k, greaterThan(9), reason: '$n: der Vogel ist noch zu sehen');
      }
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, papageiSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Papagei)) as dynamic, s = z.spiel as PapageiSpiel, p = z.plan as Papageienplan, u = z.einheit as double;
      while (!s.geschafft) {
        // Einmal ziehen, einmal nur antippen.
        if (s.runde == 0) {
          final f = await t.startGesture(p.schale * u);
          for (var i = 1; i <= 5; i++) {
            await f.moveTo(Offset.lerp(p.schale, p.schnabel, i / 5)! * u);
            await warte(t, 1);
          }
          await f.up();
        } else {
          await t.tapAt(p.schale * u);
        }
        await warte(t, 14);
        expect(s.dran, Papadran.worte);
        for (var i = 0; i < 900 && s.dran == Papadran.worte; i++) {
          final f = [for (final v in s.jetzt) ?_naechste(s, v)].where((f) => f.lage == Papalage.liegt || f.seit > 0.6).firstOrNull;
          if (f != null) await t.tapAt((z.wo(f) as Offset) * u);
          await warte(t, 1);
        }
        expect(s.dran, Papadran.dinge);
        await warte(t, 20);
        for (final v in [...s.jetzt]) {
          final a = p.schnuere[s.jetzt.indexOf(v)].center, b = p.dinge[s.dinge.indexOf(v)].center;
          if (v.isEven) {
            final f = await t.startGesture(a * u);
            for (var i = 1; i <= 5; i++) {
              await f.moveTo(Offset.lerp(a, b, i / 5)! * u);
              await warte(t, 1);
            }
            await f.up();
          } else {
            await t.tapAt(a * u);
            await warte(t, 3);
            await t.tapAt(b * u);
          }
          await warte(t, 3);
          expect(s.stimmen[v].erkannt, isTrue, reason: '$v');
        }
        await warte(t, 60);
      }
      expect((s.fertig, s.irrtum), (true, 0));
      await t.tap(find.byKey(const Key('papagei-fertig')));
      await warte(t, 4);
      expect(fertig.single.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, papageiSzene, groesse: const Size(1600, 900));
    final z = t.state(find.byType(Papagei)) as dynamic, s = z.spiel as PapageiSpiel, p = z.plan as Papageienplan;
    Future<void> hin(Offset Function() ziel) async {
      for (var i = 0; i < 900; i++) {
        final d = ziel() - (z.zeiger as Offset);
        if (d.distance < 1.6) break;
        final k = d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await warte(t, 1);
        await t.sendKeyUpEvent(k);
      }
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(s.dran, Papadran.zucker, reason: 'der erste Druck zeigt nur den Zeiger');
    while (!s.geschafft) {
      await hin(() => p.schale);
      await warte(t, 14);
      expect(s.dran, Papadran.worte);
      for (var i = 0; i < 300 && s.dran == Papadran.worte; i++) {
        final f = [for (final v in s.jetzt) ?_naechste(s, v)].where((f) => f.lage == Papalage.liegt).firstOrNull;
        if (f == null) {
          await warte(t, 5);
        } else {
          await hin(() => z.wo(f) as Offset);
        }
      }
      expect(s.dran, Papadran.dinge);
      await warte(t, 20);
      for (final v in [...s.jetzt]) {
        await hin(() => p.schnuere[s.jetzt.indexOf(v)].center);
        await hin(() => p.dinge[s.dinge.indexOf(v)].center);
        expect(s.stimmen[v].erkannt, isTrue);
      }
      await warte(t, 60);
    }
    expect((s.fertig, s.irrtum), (true, 0));
  });
}
