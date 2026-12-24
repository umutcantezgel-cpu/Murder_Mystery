import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/runde.dart';
import 'package:mordakte/auf_sendung/stueck.dart';

import 'spieler.dart';

/// Zu mehreren am Tisch: gerecht geteilt, und an eigenen Geräten kommt überall dasselbe Stück an.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Programm p;
  setUpAll(() async => p = await Programm.laden());

  List<({String id, String name})> leute(int n) => [for (var i = 0; i < n; i++) (id: 'p$i', name: 'P$i')];

  test('der Tisch wird ganz verteilt, und jeder hat etwas zu tun', () {
    for (final f in p.folgen) {
      for (var n = 1; n <= 4; n++) {
        final plan = Sitzplan.fuer(f, leute(n), ab: f.nr - 1), grund = 'Folge ${f.nr} zu $n';
        expect(plan.tisch.toSet(), f.tisch.toSet(), reason: grund);
        expect(plan.tisch, hasLength(f.tisch.length), reason: grund);
        final arbeit = [
          for (final s in plan.sitze) f.teil('sendung').whereType<Einsatzzeile>().where((z) => !z.vonAlleine && s.dinge.contains(z.ding)).length,
        ];
        expect(arbeit.reduce(math.min), greaterThanOrEqualTo(2), reason: '$grund: $arbeit');
        expect(Sitzplan.aus(jsonDecode(jsonEncode(plan.alsJson())) as List<Object?>).alsJson(), plan.alsJson(), reason: grund);
      }
    }
    // Nicht jede Woche hat derselbe die Kokosnüsse.
    expect({for (final f in p.folgen) if (f.tisch.contains('kokos')) Sitzplan.fuer(f, leute(3), ab: f.nr - 1).wem('kokos')}.length, greaterThan(1));
  });

  for (final (nr, fern) in const [(1, false), (5, true), (7, true)]) {
    testWidgets('Folge $nr an drei Geräten, ${fern ? 'jeder zu Hause' : 'im selben Zimmer'}', (t) async {
      int uhr() => t.binding.clock.now().millisecondsSinceEpoch;
      final f = p.folgen[nr - 1], plan = Sitzplan.fuer(f, leute(3), ab: nr);
      Json post(Json m) => (jsonDecode(jsonEncode(m)) as Map).cast();
      final zumStudio = <(String, Json)>[], neben = <Nebenstelle>[];
      final r = Regie(f, p.ensemble, Sprecher.stumm(), dinge: plan.tisch, uhr: uhr, zufall: math.Random(3));
      var verschickt = 0;
      final leitung = Studioleitung(r, fern: fern, sende: (m) {
        verschickt++;
        // Jede siebte Nachricht geht verloren; der nächste Stand holt es nach.
        if (m['s'] != null && verschickt % 7 == 0) return;
        for (final n in neben) {
          Timer(const Duration(milliseconds: 80), () => n.hoere(post(m)));
        }
      });
      for (final id in ['p1', 'p2']) {
        neben.add(Nebenstelle(f, p.ensemble, Sprecher.stumm(), plan: Sitzplan(plan.sitze, ich: id), fern: fern, sende: (m) => zumStudio.add((id, post(m))), uhr: uhr));
      }
      final haende = [Spieler(r, meine: plan.sitze[0].dinge), for (final n in neben) Spieler(n, meine: n.plan.meine)];
      unawaited(r.beginne());
      var gewaehlt = false;
      for (var i = 0; i < 60 * 1000 && r.akt != Akt.fertig; i++) {
        await t.pump(const Duration(milliseconds: 60));
        for (final (von, m) in [...zumStudio]) {
          leitung.hoere(von, m);
        }
        zumStudio.clear();
        if (r.bereit && r.akt == Akt.vor) r.aufSendung();
        if (r.akt == Akt.frage) {
          if (neben.every((n) => n.akt == Akt.frage) && !gewaehlt) {
            gewaehlt = true;
            neben[0].waehle(f.richtig);
            neben[1].waehle(f.verdacht.firstWhere((v) => v.$1 != f.richtig).$1);
          } else if (leitung.stimmen.length == 2 && neben.every((n) => n.stimmen.length == 2)) {
            r.waehle(f.richtig);
          }
        }
        for (final h in haende) {
          h.schritt();
        }
      }
      expect(r.akt, Akt.fertig);
      await t.pump(const Duration(seconds: 3));
      expect([for (final w in r.wertungen) if (w.guete < 2) (w.zeile.text.de, w.guete, w.statt)], isEmpty, reason: 'Achtzig Millisekunden Weg kosten niemanden den Einsatz.');
      for (final n in neben) {
        expect(n.akt, Akt.fertig);
        expect([for (final w in n.wertungen) (w.zeile, w.guete, w.daneben)], [for (final w in r.wertungen) (w.zeile, w.guete, w.daneben)]);
        expect((n.sterne, n.gold, n.gewaehlt), (3, true, f.richtig));
      }
      final alle = [for (var i = 0; i < 3; i++) plan.ergebnis(i, r.wertungen)];
      expect(alle.every((e) => e.von > 0 && e.gut == e.von && e.daneben == 0), isTrue, reason: '$alle');
      // Wie viel das kostet: Das Relais zählt jede Nachricht.
      expect(verschickt, lessThan(900));
      leitung.dispose();
      r.dispose();
      for (final n in neben) {
        n.dispose();
      }
    });
  }
}
