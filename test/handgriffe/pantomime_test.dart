import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/geraeuschecke.dart';
import 'package:mordakte/handgriffe/bild/mime.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/pantomime.dart';
import 'package:mordakte/handgriffe/pantomime_spiel.dart';
import 'package:mordakte/ohrenzeuge/poldi.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

Future<void> _halte(WidgetTester t, String id, {bool ziehen = false}) async {
  final z = t.state(find.byType(Pantomime)) as dynamic, s = z.spiel as PantomimenSpiel, p = z.plan as Eckenplan, u = z.einheit as double;
  while (z.lage as Mimenlage == Mimenlage.jubelt || z.lage as Mimenlage == Mimenlage.urteilt || z.lage as Mimenlage == Mimenlage.schaut) {
    await t.pump(const Duration(milliseconds: 50));
  }
  final von = p.platz(s.karten.indexWhere((k) => k.id == id)) * u;
  if (ziehen) {
    await t.dragFrom(von, p.halt * u - von);
  } else {
    await t.tapAt(von);
  }
  for (var i = 0; i < 30; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(echteSchriften);

  test('Zu allen Gesten eines Dings passt nur dieses eine', () {
    for (final MapEntry(key: was, value: gesten) in pantomimenKartei.entries) {
      expect(fundstuecke, contains(was));
      expect(gesten.toSet(), hasLength(gesten.length));
      final auch = [
        for (final e in pantomimenKartei.entries)
          if (e.key != was && gesten.every(e.value.contains)) e.key,
      ];
      expect(auch, isEmpty, reason: was);
    }
  });

  test('In jedem Kapitel ist die richtige Karte die einzige, auf die alles passt', () {
    var n = 0;
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, Object?>>()) {
        final szene = r['szene'];
        if (szene is! Map || szene['handgriff'] != 'pantomime') continue;
        n++;
        final s = PantomimenSpiel(szene.cast<String, Object?>());
        for (; !s.geschafft; s.weiter()) {
          expect(s.runde.gesten.length, greaterThan(1));
          expect([for (final k in s.offen) if (s.runde.gesten.every(k.passt.contains)) k.id], [s.runde.id], reason: f.path);
          s.zeige(s.gesucht);
        }
        for (final k in s.karten) {
          expect(fundstuecke, contains(k.was));
        }
      }
    }
    expect(n, greaterThan(0));
  });

  test('Tipps lenken erst den Blick, räumen dann auf und zeigen zuletzt die Karte', () {
    final s = PantomimenSpiel(pantomimeSzene);
    expect(s.tipp(), 'geste');
    expect(s.achte, isNotNull);
    expect(s.tipp(), 'weniger');
    expect(s.durchgestrichen, isNot(contains(s.runde.id)));
    var was = '';
    for (var i = 0; i < 6 && was != 'karte'; i++) {
      was = s.tipp();
    }
    expect(was, 'karte');
    expect(s.gezeigt, s.runde.id);
    expect(s.zeige(s.gesucht), isTrue);
    s.weiter();
    expect(s.gezeigt, isNull);
    expect(s.durchgestrichen, isEmpty);
  });

  test('Eine falsche Karte zeigt, welche Geste nicht passt', () {
    final s = PantomimenSpiel(pantomimeSzene), k = s.karten.firstWhere((k) => k.id == 'kerze');
    expect(s.zeige(k), isFalse);
    expect(s.patzer, 1);
    expect(k.passt, isNot(contains(s.runde.gesten[s.achte!])));
    s.zeige(k);
    expect(s.patzer, 1, reason: 'dieselbe Karte zählt nur einmal');
  });

  testWidgets('Jede Geste lässt sich zu jedem Zeitpunkt malen', (t) async {
    final m = Mime(Poldi.look, 200, 1);
    addTearDown(m.dispose);
    for (final g in Geste.values) {
      for (var i = 0; i <= 12; i++) {
        final h = geste(g, gestendauer(g) * i / 12, m);
        for (final o in [h.a, h.b]) {
          expect(o.isFinite, isTrue);
          expect(o.dx, inInclusiveRange(-10, 110), reason: '$g bei $i');
          expect(o.dy, inInclusiveRange(5, 112), reason: '$g bei $i');
        }
        expect(h.ha.f, hasLength(5));
        expect(h.hb.f, hasLength(5));
      }
    }
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('quer', Size(844, 390), 1.0), ('PC', Size(1280, 720), 1.0), ('große Schrift', Size(360, 740), 1.6)]) {
    testWidgets('Von der ersten Geste bis zum Schluss: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, pantomimeSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      await warte(t);
      final z = t.state(find.byType(Pantomime)) as dynamic, s = z.spiel as PantomimenSpiel, p = z.plan as Eckenplan;
      // Alle Karten liegen frei und sind mit dem Finger zu treffen.
      final ganz = Offset.zero & p.g;
      for (var i = 0; i < s.karten.length; i++) {
        final r = Rect.fromCenter(center: p.platz(i), width: Eckenplan.karte.width * p.mass, height: Eckenplan.karte.height * p.mass);
        expect(ganz.contains(r.topLeft) && ganz.contains(r.bottomRight), isTrue, reason: '$i: $r');
        expect(r.width * (z.einheit as double), greaterThan(38));
      }
      await _halte(t, 'kerze');
      expect(s.patzer, 1);
      await _halte(t, 'tasse', ziehen: true);
      expect(s.gebraucht, {'tasse'});
      await _halte(t, 'uhr');
      for (var i = 0; i < 30 && find.byKey(const Key('pantomime-fertig')).evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.tap(find.byKey(const Key('pantomime-fertig')));
      await warte(t);
      await t.tap(find.text('Weiter').last);
      await warte(t);
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Ein Täfelchen zeigt seine Geste noch einmal', (t) async {
    await zeigeHandgriff(t, pantomimeSzene, groesse: const Size(1280, 720));
    await warte(t);
    final z = t.state(find.byType(Pantomime)) as dynamic, s = z.spiel as PantomimenSpiel, p = z.plan as Eckenplan, u = z.einheit as double;
    final jetzt = z.haltungVon as int;
    final anders = (jetzt + 1) % s.runde.gesten.length;
    await t.tapAt(p.schild(anders, s.runde.gesten.length) * u);
    await t.pump(const Duration(milliseconds: 50));
    expect(z.haltungVon, anders);
    expect(z.lage, Mimenlage.zeigt);
  });
}
