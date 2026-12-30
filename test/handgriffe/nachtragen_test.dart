import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/nachtragen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/nachtragen.dart';
import 'package:mordakte/handgriffe/nachtragen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    void laufe(NachtragenSpiel s, List<Nachtrag> danach) {
      for (var i = 0; i < 90; i++) {
        s.schritt(0.05, (w, _) => danach.add(w));
      }
    }

    test('erst radieren, dann schreiben, und was stolpert, muss wieder weg', () {
      final s = NachtragenSpiel(nachtragenSzene), danach = <Nachtrag>[];
      final [nichts, name, wieder] = s.saetze;
      Beleg zu(int i) => s.belege.firstWhere((b) => b.zu == i);
      expect((nichts.steht, name.steht), (Steht.strich, Steht.falsches));
      expect(s.schreibe(zu(0), nichts), Nachtrag.erst);
      expect(s.reibe(nichts, 0.5), isNull);
      expect(s.reibe(nichts, 0.5), Nachtrag.sauber);
      expect(nichts.punkte, 0, reason: 'Die Pünktchen kommen erst noch.');
      expect(s.schreibe(zu(2), nichts), Nachtrag.schreibt);
      expect(s.schreibe(zu(2), wieder), isNull, reason: 'Jedes Ding steht nur an einem Satz.');
      expect(s.radierbar(nichts), isFalse, reason: 'Der Stift schreibt noch.');
      laufe(s, danach);
      expect(danach, [Nachtrag.stolpert]);
      expect((s.fehler, nichts.stolpert), (1, true));
      expect(s.reibe(nichts, 1), Nachtrag.sauber);
      expect(zu(2).an, isNull, reason: 'Der Fund liegt wieder da.');
      for (final (i, x) in s.saetze.indexed) {
        s
          ..reibe(x, 1)
          ..schreibe(zu(i), x);
      }
      laufe(s, danach);
      expect(danach.skip(1), [Nachtrag.stimmt, Nachtrag.stimmt, Nachtrag.stimmt, Nachtrag.alles]);
      expect((s.fertig, s.ergebnis.guete), (true, 3));
    });

    test('auf dem Papier stehen keine Anführungszeichen und keine Pünktchen', () {
      expect(Halbsatz.blank('„Ich gehe …“'), 'Ich gehe');
      expect(Halbsatz.blank('„… nur kurz weg.“'), 'nur kurz weg.');
      expect(Halbsatz.blank('“… just out for a bit.”'), 'just out for a bit.');
      expect(Halbsatz.blank('Er sah seinen Namen'), 'Er sah seinen Namen');
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, nachtragenSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Nachtragen)) as dynamic, s = z.spiel as NachtragenSpiel, p = z.plan as Nachtragplan, u = z.einheit as double;
      final schirm = (Offset.zero & groesse).inflate(0.5);
      for (final r in [...p.felder, ...p.plaetze]) {
        final q = Rect.fromLTRB(r.left * u, r.top * u, r.right * u, r.bottom * u);
        expect(schirm.contains(q.topLeft) && schirm.contains(q.bottomRight), isTrue, reason: 'Alles liegt auf dem Bildschirm: $q');
        expect(q.shortestSide, greaterThan(34), reason: 'Groß genug für einen Daumen.');
      }
      for (final a in p.felder) {
        expect(p.plaetze.any(a.overlaps), isFalse);
      }
      final zeile = p.zeile;
      expect(zeile * u, greaterThan(13), reason: 'Man kann es lesen.');

      Offset ort(int satz) => p.spur(satz).centerLeft + const Offset(6, 0);
      Offset fund(int satz) => p.plaetze[s.belege.firstWhere((b) => b.zu == satz).nr].center;
      Future<void> reibe(int satz) async {
        final f = await t.startGesture((p.spur(satz).centerLeft + const Offset(1, 0)) * u);
        for (var i = 0; i < 16 && s.radierbar(s.saetze[satz]); i++) {
          await f.moveTo((p.spur(satz).centerLeft + Offset(i.isEven ? 16 : 1, 0)) * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 3);
      }

      Future<void> ziehe(Offset a, Offset b) async {
        final f = await t.startGesture(a * u);
        for (var i = 1; i <= 6; i++) {
          await f.moveTo(Offset.lerp(a, b, i / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 3);
      }

      // Auf eine volle Zeile kann man nichts schreiben.
      await ziehe(fund(0), ort(0));
      expect(s.belege.every((b) => b.an == null), isTrue);
      await reibe(0);
      expect(s.saetze[0].steht, Steht.nichts);
      expect(find.text('Da kommt noch etwas.'), findsOneWidget);
      await warte(t, 30);
      // Das Falsche stolpert.
      await ziehe(fund(2), ort(0));
      await warte(t, 50);
      expect((s.fehler, s.saetze[0].stolpert), (1, true));
      expect(find.text('Das stolpert.'), findsOneWidget);
      await reibe(0);
      // Antippen und dann den Satz antippen geht auch.
      await t.tapAt(fund(0) * u);
      await warte(t, 3);
      expect(find.text('„… was du nicht schon hast.“'), findsOneWidget);
      await t.tapAt(ort(0) * u);
      await warte(t, 50);
      expect(s.saetze[0].fest, isTrue);
      expect(find.text('Das war nett gemeint.'), findsOneWidget);
      for (final i in [1, 2]) {
        await reibe(i);
        await ziehe(fund(i), ort(i));
      }
      await warte(t, 110);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('nachtragen-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, nachtragenSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Nachtragen)) as dynamic, s = z.spiel as NachtragenSpiel, p = z.plan as Nachtragplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, d) in [(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, 0), (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, 1)]) {
        double fehlt() => d == 0 ? ziel.dx - (z.zeiger as Offset).dx : ziel.dy - (z.zeiger as Offset).dy;
        if (fehlt().abs() < 0.8) continue;
        final k = fehlt() < 0 ? minus : plus, war = fehlt().sign;
        await t.sendKeyDownEvent(k);
        for (var i = 0; i < 160 && fehlt().sign == war && fehlt().abs() > 0.6; i++) {
          await warte(t, 1);
        }
        await t.sendKeyUpEvent(k);
      }
    }

    Future<void> druck() async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await warte(t, 1);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
    }

    await druck();
    expect(s.saetze[0].weg, greaterThan(0), reason: 'Beim ersten Druck steht der Zeiger schon auf der ersten Zeile.');
    for (final x in s.saetze) {
      final ort = p.spur(x.nr).centerLeft + const Offset(6, 0);
      await hin(ort);
      for (var i = 0; i < 4 && s.radierbar(x); i++) {
        await druck();
      }
      expect(x.steht, Steht.nichts);
      final b = s.belege.firstWhere((b) => b.zu == x.nr);
      await hin(p.plaetze[b.nr].center);
      await druck();
      await hin(ort);
      await druck();
      expect(b.an, x);
      await warte(t, 50);
      expect(x.fest, isTrue);
    }
    expect((s.geschafft, s.fehler), (true, 0));
  });

  testWidgets('nur mit Tipps geht es auch', (t) async {
    await zeigeHandgriff(t, nachtragenSzene, onFertig: (_) {});
    final z = t.state(find.byType(Nachtragen)) as dynamic, s = z.spiel as NachtragenSpiel;
    // Nach fünf Tipps fragt das Spiel, ob es übernehmen soll. Hier zählt, was der Tipp selbst kann.
    for (var i = 0; i < 12 && !s.geschafft; i++) {
      s.tipp();
      await warte(t, 45);
    }
    await warte(t, 60);
    expect((s.fertig, s.fehler), (true, 0));
  });
}
