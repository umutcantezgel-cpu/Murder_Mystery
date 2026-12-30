import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/verteilen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/verteilen.dart';
import 'package:mordakte/handgriffe/verteilen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    test('hineinsehen verrät, wem es gehört, wenn man auf die Leute achtet', () {
      final s = VerteilenSpiel(verteilenSzene);
      expect(s.oeffne(s.dinge.first), Verteilding.auf);
      expect([for (final p in s.leute) if (p.laune == Laune.ertappt) p.wer], ['enzo']);
      for (var i = 0; i < 30; i++) {
        s.schritt(0.05, (_) {});
      }
      expect(s.leute.every((p) => p.laune == Laune.wartet), isTrue, reason: 'Der Augenblick ist kurz.');
      expect(s.dinge.first.auf, greaterThan(0.95));
      s.oeffne(s.dinge.first);
      expect(s.leute.every((p) => p.laune == Laune.wartet), isTrue, reason: 'Beim zweiten Mal überrascht es niemanden.');
    });

    test('jedem das Seine, und wer leer ausgeht, wird gefunden', () {
      final s = VerteilenSpiel(verteilenSzene);
      final [tasche, mappe, eimer] = s.dinge;
      final [marlies, enzo, kubin, hedda] = s.leute;
      expect(s.leer, hedda);
      expect(s.gib(tasche, marlies), Verteilding.nein);
      expect((tasche.bei, s.fehler), (null, 1));
      expect(s.gib(tasche, enzo), Verteilding.passt);
      expect(s.gib(tasche, enzo), isNull, reason: 'Was weg ist, ist weg.');
      expect(s.zeige(hedda), Verteilding.redet, reason: 'Solange noch etwas daliegt, wird nur geredet.');
      s
        ..gib(mappe, marlies)
        ..gib(eimer, kubin);
      expect(s.phase, Verteilphase.fragt);
      final danach = <Verteilding>[];
      for (var i = 0; i < 80; i++) {
        s.schritt(0.05, danach.add);
      }
      expect(danach, [Verteilding.frage]);
      expect(s.zeige(marlies), Verteilding.hat);
      expect(s.zeige(hedda), Verteilding.geschafft);
      for (var i = 0; i < 40; i++) {
        s.schritt(0.05, danach.add);
      }
      expect((s.fertig, danach.last, s.ergebnis.guete), (true, Verteilding.fertig, 3));
    });

    test('was niemandem gehört, bleibt bis zuletzt liegen und wird umgedreht', () {
      Map<String, Object?> ohne() => {
        ...verteilenSzene,
        'leute': (verteilenSzene['leute']! as List).take(3).toList(),
        'dinge': [{'bild': 'zettel', 'name': 'Ein Zettel', 'text': 'Niemand.'}, ...(verteilenSzene['dinge']! as List)],
      };
      final s = VerteilenSpiel(ohne()), rest = s.dinge.first;
      expect((s.rest, s.leer), (rest, null));
      s.oeffne(rest);
      expect(s.leute.every((p) => p.laune == Laune.wartet), isTrue, reason: 'Hier macht niemand große Augen.');
      for (final p in s.leute) {
        expect(s.gib(rest, p), Verteilding.nein);
      }
      for (final d in s.dinge.skip(1)) {
        expect(s.phase, Verteilphase.gibt);
        s.gib(d, s.wem(d));
      }
      expect((s.phase, rest.umgedreht), (Verteilphase.bleibt, false));
      final danach = <Verteilding>[];
      for (var i = 0; i < 80; i++) {
        s.schritt(0.05, danach.add);
      }
      expect(danach, [Verteilding.frage]);
      expect(s.gib(rest, s.leute.first), isNull);
      expect(s.oeffne(rest), Verteilding.umgedreht);
      for (var i = 0; i < 40; i++) {
        s.schritt(0.05, danach.add);
      }
      expect((s.fertig, rest.dreht, danach.last), (true, 1, Verteilding.fertig));
      // Auch wer nur auf Tipp drückt, kommt ans Ende.
      final t = VerteilenSpiel(ohne());
      for (var i = 0; i < 60 && !t.geschafft; i++) {
        t.tipp();
      }
      expect((t.geschafft, t.fehler, t.rest!.umgedreht), (true, 0, true));
    });

    test('hat jeder etwas, ist man mit dem letzten Ding fertig', () {
      final s = VerteilenSpiel({...verteilenSzene, 'leute': (verteilenSzene['leute']! as List).take(3).toList()});
      for (final d in s.dinge) {
        s.gib(d, s.wem(d));
      }
      expect((s.leer, s.geschafft), (null, true));
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, verteilenSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Verteilen)) as dynamic, s = z.spiel as VerteilenSpiel, p = z.plan as Verteilplan, u = z.einheit as double;
      final schirm = (Offset.zero & groesse).inflate(0.5);
      for (final r in [...p.plaetze, ...p.dingplaetze]) {
        final q = Rect.fromLTRB(r.left * u, r.top * u, r.right * u, r.bottom * u);
        expect(schirm.contains(q.topLeft) && schirm.contains(q.bottomRight), isTrue, reason: 'Alles liegt auf dem Bildschirm: $q');
        expect(q.shortestSide, greaterThan(40), reason: 'Groß genug für einen Daumen.');
      }
      for (final a in p.plaetze) {
        expect(p.dingplaetze.any(a.overlaps), isFalse);
      }

      Future<void> gib(int ding, int person) async {
        final a = p.dingplaetze[ding].center, b = p.plaetze[person].center, f = await t.startGesture(a * u);
        for (var i = 1; i <= 6; i++) {
          await f.moveTo(Offset.lerp(a, b, i / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 3);
      }

      await t.tapAt(p.dingplaetze[0].center * u);
      await warte(t, 3);
      expect(find.text('Ein Kochlöffel und eine Serviette.'), findsOneWidget);
      await t.tapAt(p.plaetze[0].center * u);
      await warte(t, 3);
      expect(find.text('Ich lasse nie etwas liegen.'), findsOneWidget);
      await gib(1, 1);
      expect(s.fehler, 1);
      expect(find.text('Das kann man nicht essen.'), findsOneWidget);
      await gib(0, 1);
      expect(find.text('Mein Löffel!'), findsOneWidget);
      // Daneben losgelassen: Es bleibt einfach liegen.
      final f = await t.startGesture(p.dingplaetze[1].center * u);
      await f.moveBy(const Offset(12, 12));
      await warte(t, 1);
      await f.moveTo((p.dingplaetze[1].center + const Offset(3, 1)) * u);
      await f.up();
      await warte(t, 3);
      expect((s.fehler, s.dinge[1].bei), (1, null));
      await gib(1, 0);
      await gib(2, 2);
      expect(s.phase, Verteilphase.fragt);
      await warte(t, 90);
      expect(find.text('Wer steht noch mit leeren Händen da?'), findsOneWidget);
      await t.tapAt(p.plaetze[3].center * u);
      await warte(t, 45);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('verteilen-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, verteilenSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Verteilen)) as dynamic, s = z.spiel as VerteilenSpiel, p = z.plan as Verteilplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, d) in [(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, 0), (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, 1)]) {
        double fehlt() => d == 0 ? ziel.dx - (z.zeiger as Offset).dx : ziel.dy - (z.zeiger as Offset).dy;
        if (fehlt().abs() < 0.5) continue;
        final k = fehlt() < 0 ? minus : plus, war = fehlt().sign;
        await t.sendKeyDownEvent(k);
        for (var i = 0; i < 160 && fehlt().sign == war && fehlt().abs() > 0.4; i++) {
          await warte(t, 1);
        }
        await t.sendKeyUpEvent(k);
      }
    }

    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 3);
    expect(s.dinge.first.offen, isTrue, reason: 'Beim ersten Druck steht der Zeiger schon auf dem ersten Ding.');
    for (final d in s.dinge) {
      await hin(p.dingplaetze[d.nr].center);
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
      await hin(p.plaetze[s.wem(d).nr].center);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await warte(t, 3);
      expect(d.bei, s.wem(d));
    }
    await hin(p.plaetze[3].center);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(s.geschafft, isTrue);
  });

  testWidgets('nur mit Tipps geht es auch', (t) async {
    await zeigeHandgriff(t, verteilenSzene, onFertig: (_) {});
    final z = t.state(find.byType(Verteilen)) as dynamic, s = z.spiel as VerteilenSpiel;
    // Nach fünf Tipps fragt das Spiel, ob es übernehmen soll. Hier zählt, was der Tipp selbst kann.
    for (var i = 0; i < 14 && !s.geschafft; i++) {
      s.tipp();
      await warte(t, 5);
    }
    await warte(t, 40);
    expect((s.fertig, s.fehler), (true, 0));
  });
}
