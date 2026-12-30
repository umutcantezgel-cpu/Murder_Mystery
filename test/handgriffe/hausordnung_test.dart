import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/hausordnung.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/hausordnung.dart';
import 'package:mordakte/handgriffe/hausordnung_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  Paragraf nr(HausordnungSpiel s, int n) => s.regeln.firstWhere((r) => r.nr == n);

  group('Regeln', () {
    test('im Zimmer steht, was gilt', () {
      final z = HausordnungSpiel(hausordnungSzene).zimmer;
      expect([for (final x in Zimmer.zeichen.keys) if (z.gilt(x)) x], ['tag', 'regen', 'zug', 'mittag', 'kaelte', 'durst', 'tropft']);
      expect(z.da, ['fenster', 'streifen', 'uhr', 'kalender', 'thermometer', 'pflanze', 'decke']);
      expect(Zimmer(const {'himmel': 'mond'}).da, ['fenster']);
      expect(Zimmer(const {'uhr': '13:00'}).gilt('mittag'), isFalse);
    });

    test('erst das Ding, dann jeder Beweis der Reihe nach', () {
      final s = HausordnungSpiel(hausordnungSzene);
      expect(s.gesucht.map((r) => r.nr), [11, 17, 23]);
      expect(s.zeige('uhr'), Ordnungsklang.schaut);
      expect(s.lege(nr(s, 17), null), isNull);
      expect(s.lege(nr(s, 17), 'lampe'), Ordnungsklang.falschding);
      expect(s.lege(nr(s, 17), 'vorhang'), Ordnungsklang.frage);
      expect(s.fragetext, 'Zieht es denn?');
      expect(s.zeige('uhr'), Ordnungsklang.falschzeichen);
      expect(s.offen, isNotNull, reason: 'Wer danebenzeigt, darf noch einmal.');
      expect(s.zeige('streifen'), Ordnungsklang.weiter);
      expect(s.fragetext, 'Und ist auch wirklich nicht Sonntag?');
      expect(s.zeige('kalender'), Ordnungsklang.genehmigt);
      expect(s.erlaubtFuer('vorhang')!.nr, 17);
      expect(s.fehler, 2);
      expect(s.lege(nr(s, 17), 'vorhang'), Ordnungsklang.schon);
    });

    test('was nicht stimmt, wird abgelehnt, und Suppe hilft nie', () {
      final s = HausordnungSpiel(hausordnungSzene);
      expect(s.lege(nr(s, 4), 'lampe'), Ordnungsklang.frage);
      expect(s.zeige('fenster'), Ordnungsklang.stimmtnicht);
      expect(nr(s, 4).abgelehnt, isTrue);
      expect(s.offen, isNull);
      expect(s.lege(nr(s, 41), 'ofen'), Ordnungsklang.nein);
      expect(s.lege(nr(s, 41), 'ofen'), Ordnungsklang.nein);
      expect(s.fehler, 2, reason: 'Zweimal dasselbe zählt nur einmal.');
      // Was gilt, aber keiner braucht, wird gestempelt und zählt nicht.
      s.lege(nr(s, 30), 'ofen');
      expect(s.zeige('thermometer'), Ordnungsklang.genehmigt);
      expect(s.erlaubt, 0);
    });

    test('die Zahl steht groß auf der Karte und nicht noch einmal im Text', () {
      final s = HausordnungSpiel(hausordnungSzene);
      expect(nr(s, 41).satz, 'Suppe ist kein Geschenk.');
      expect(Paragraf(const {'nr': 9, 'text': 'Nine: soup is not a gift.'}).satz, 'Soup is not a gift.');
      expect(Paragraf(const {'nr': 9, 'text': 'Ohne Zahl davor.'}).satz, 'Ohne Zahl davor.');
    });

    test('nur mit Tipps geht es auch, sogar mitten in einem falschen Streit', () {
      final s = HausordnungSpiel(hausordnungSzene)..lege(nr(HausordnungSpiel(hausordnungSzene), 41), null);
      s.lege(nr(s, 4), 'lampe');
      expect(s.tipp().$1, Ordnungsklang.stimmtnicht);
      expect(s.offen, isNull);
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      for (var i = 0; i < 200; i++) {
        s.schritt(0.05);
      }
      expect(s.fertig, isTrue);
      expect(s.wirkung, 1);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, hausordnungSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Hausordnung)) as dynamic, s = z.spiel as HausordnungSpiel, p = z.plan as Ordnungsplan, u = z.einheit as double;
      Offset karte(int i) => p.karte(i, z.rollen as double).center;
      expect(p.tafel.overlaps(p.raum), isFalse);
      for (final e in p.zonen.entries) {
        for (final r in e.value) {
          expect(Rect.fromLTWH(-0.1, -0.1, p.w + 0.2, 50.2).contains(r.topLeft) && r.right <= p.w + 0.1 && r.bottom <= 50.1, isTrue, reason: '${e.key} steht im Zimmer.');
        }
        // Worauf man zeigen soll, das trifft man auch.
        if ({...s.zimmer.da, ...s.dinge}.contains(e.key)) expect(p.treffer(p.ort(e.value.first.center)), e.key, reason: name);
      }
      // Die Tafel rollt, wenn man sie längs schiebt, und dabei fällt keine Karte heraus.
      if (p.weit > 0) {
        final um = p.hoch ? const Offset(-20, 1) : const Offset(1, -14);
        await t.timedDragFrom(karte(0) * u, um * u, const Duration(milliseconds: 300));
        await warte(t, 30);
        expect(z.rollen as double, greaterThan(8));
        expect(s.offen, isNull);
      }
      for (final r in [...s.gesucht]) {
        final i = s.regeln.indexOf(r);
        // Bis die Karte ganz zu sehen ist.
        for (var n = 0; n < 12; n++) {
          final k = p.karte(i, z.rollen as double);
          if (p.hoch ? k.left > 0 && k.right < p.g.width : k.top > p.tafel.top && k.bottom < p.tafel.bottom) break;
          final vor = p.hoch ? k.left > 0 : k.top > p.tafel.top, mitte = p.tafel.center.dx.clamp(20.0, p.g.width - 4);
          await t.timedDragFrom(Offset(mitte, p.tafel.center.dy) * u, (p.hoch ? Offset(vor ? -14 : 14, 0) : Offset(0, vor ? -12 : 12)) * u, const Duration(milliseconds: 400));
          await warte(t, 24);
        }
        final f = await t.startGesture(karte(i) * u);
        await f.moveBy((p.hoch ? const Offset(0, -5) : const Offset(-5, 0)) * u);
        await warte(t, 1);
        await f.moveTo(p.ort(p.zonen[r.ding]!.first.center) * u);
        await warte(t, 2);
        await f.up();
        await warte(t, 2);
        expect(s.offen, r, reason: '${r.nr}');
        while (s.offen == r) {
          await t.tapAt(p.ort(p.zonen[Zimmer.zeichen[s.frage]!]!.first.center) * u);
          await warte(t, 3);
        }
        expect(r.erlaubt, isTrue);
        await warte(t, 30);
      }
      expect(s.fehler, 0);
      await warte(t, 60);
      await t.tap(find.byKey(const Key('hausordnung-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('antippen geht auch: erst die Karte, dann das Ding', (t) async {
    await zeigeHandgriff(t, hausordnungSzene, onFertig: (_) {});
    final z = t.state(find.byType(Hausordnung)) as dynamic, s = z.spiel as HausordnungSpiel, p = z.plan as Ordnungsplan, u = z.einheit as double;
    await t.tapAt(p.karte(0, 0).center * u);
    await warte(t, 10);
    await t.tapAt(p.mitte('lampe') * u);
    await warte(t, 4);
    expect(s.offen?.nr, 4);
    // Wer dem Wachdienst auf den Ärmel tippt, bekommt die Frage noch einmal.
    await t.tapAt(p.mitte('person') * u);
    await warte(t, 2);
    expect(find.text('Ist denn Nacht?'), findsOneWidget);
    expect(s.fehler, 0);
  });

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, hausordnungSzene, onFertig: (_) {});
    final z = t.state(find.byType(Hausordnung)) as dynamic, s = z.spiel as HausordnungSpiel, p = z.plan as Ordnungsplan;
    Future<void> hin(Offset ziel) async {
      for (final (l, r, wert) in [(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx), (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy)]) {
        final k = wert(ziel) > wert(z.zeiger as Offset) ? r : l;
        await t.sendKeyDownEvent(k);
        for (var i = 0; i < 90 && (wert(ziel) - wert(z.zeiger as Offset)) * (k == r ? 1 : -1) > 0; i++) {
          await t.pump(const Duration(milliseconds: 20));
        }
        await t.sendKeyUpEvent(k);
      }
      await t.pump();
    }

    for (var i = 0; i < 3; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await warte(t, 12);
    }
    expect(z.rollen as double, greaterThan(20));
    z.zeigeKarte(1);
    await hin(p.karte(1, z.rollen as double).center);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 10);
    await hin(p.mitte('lampe'));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 3);
    expect(s.offen?.nr, 11);
    await hin(p.mitte('fenster'));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 3);
    expect(s.erlaubt, 1);
  });
}
