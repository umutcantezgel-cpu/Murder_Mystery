import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/kurzkrimi.dart';
import 'package:mordakte/auf_sendung/kurzplan.dart';
import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/auf_sendung/tisch.dart';

import 'spieler.dart';

/// Wen man verdächtigen muss, wenn man nur das Manuskript kennt: Was nachts zu hören war, gegen das, was jeder erzählt.
List<String> passend(Kurzbuch b, Folge f) {
  final alles = f.teil('sendung'), bruecke = alles.lastIndexWhere((z) => z is Einspiel && z.musik), nacht = alles.take(bruecke).whereType<Einsatzzeile>().toList();
  bool klang(String ding, [int? mal]) => nacht.any((z) => z.ding == ding && (mal == null || z.mal == mal));
  return [
    for (final (id, name) in f.verdacht)
      if (() {
        final v = b.leute.firstWhere((v) => v.id == id), gesagt = alles.whereType<Rede>().toSet();
        final kommt = alles.skip(bruecke).whereType<Einsatzzeile>().firstWhere((z) => z.text.de.startsWith(name.de));
        if (!klang(kommt.ding)) return false;
        for (final m in Merkmal.values.skip(1)) {
          for (final e in v.erzaehlt[m]!.entries.where((e) => gesagt.contains(e.value))) {
            if (!switch (e.key) { 'zwei' => klang('knoechel', 2), 'vier' => klang('knoechel', 4), final d => klang(d) }) return false;
          }
        }
        return true;
      }())
        id,
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Programm p;
  late Kurzbuch b;
  setUpAll(() async {
    p = await Programm.laden();
    b = await Kurzbuch.laden();
  });

  test('Vierhundert Tage und tausend lose Fälle: immer passt genau einer', () {
    final taeter = <String, int>{}, titel = <String>{};
    for (final nr in [for (var i = 0; i < 400; i++) Kurzbuch.desTages(DateTime(2026, 12, 1 + i)), for (var i = 0; i < 1000; i++) Kurzbuch.lose(i * 7919)]) {
      final f = b.folge(nr);
      expect(passend(b, f), [f.richtig], reason: '$nr');
      expect(f.tisch.length, inInclusiveRange(4, 8), reason: '$nr ${f.tisch}');
      expect(f.schluesse.keys.toSet(), {for (final (id, _) in f.verdacht) id});
      for (final l in [...f.teile.values, ...f.schluesse.values]) {
        for (final z in l.whereType<Einsatzzeile>()) {
          expect(z.ding.isEmpty || f.tisch.contains(z.ding), isTrue);
          expect(z.text.de + z.text.en, isNot(contains('{}')));
          if (z.art == Einsatzart.an) {
            expect(Dinge.art(z.ding), Dingart.lauf);
            expect(l.whereType<Einsatzzeile>().any((x) => x.ding == z.ding && x.art == Einsatzart.aus), isTrue, reason: '$nr ${z.ding} hört nie auf');
          }
        }
        for (final r in l.whereType<Rede>()) {
          expect(f.stimme(r.rolle), isIn(p.ensemble.stimmen.keys), reason: r.text.de);
        }
      }
      final sagt = [for (final r in f.teil('sendung').whereType<Rede>()) r.text.de];
      expect(sagt.toSet().length, sagt.length, reason: '$nr sagt etwas zweimal');
      taeter.update(f.richtig, (n) => n + 1, ifAbsent: () => 1);
      titel.add(f.titel.de);
    }
    expect(taeter, hasLength(b.leute.length));
    expect(taeter.values.reduce(math.min), greaterThan(70));
    expect(titel, hasLength(14));
    // Überall derselbe Fall: Die Nummer allein bestimmt ihn.
    expect(b.folge(1000355).richtig, Kurzbuch.lies(File('content/auf_sendung/kurz.txt').readAsStringSync()).folge(1000355).richtig);
  });

  test('Selbst geschrieben: Jeder Fall passt in seinen Code, und genau einer war es', () {
    final codes = <String>{};
    for (var i = 0; i < 1500; i++) {
      final plan = Kurzplan.wuerfle(b, i * 131), nr = plan.nummer, f = b.folge(nr);
      expect(nr, lessThan(9007199254740991), reason: 'Im Browser sind Zahlen nur bis dahin genau.');
      expect(Kurzbuch.istEigen(nr) && Kurzbuch.istKurz(nr) && Kurzbuch.tag(nr) == null, isTrue);
      expect(passend(b, f), [f.richtig], reason: plan.code);
      expect(f.richtig, b.leute[plan.leute[plan.taeter].wer].id);
      expect(f.titel, same(b.taten[plan.tat].titel));
      expect(f.tisch.length, inInclusiveRange(4, 8), reason: '${plan.code} ${f.tisch}');
      for (final text in [plan.code, plan.code.toLowerCase(), plan.code.replaceAll('0', 'O').replaceAll('1', 'l'), ' ${plan.code.substring(0, 4)}-${plan.code.substring(4)} ', 'Schau: https://spiel.example/#/auf-sendung?fall=${plan.code}&von=Anna']) {
        expect(Kurzplan.ausText(text, b)?.nummer, nr, reason: text);
      }
      codes.add(plan.code);
    }
    expect(codes, hasLength(1500));
    for (final falsch in ['', '1', 'ZZZZZZZZZZ', 'UUUU', 'hallo', '!!', 'https://example.org', '99999999999999999999']) {
      expect(Kurzplan.ausText(falsch, b), isNull, reason: falsch);
    }
    // Alle drei gleich: kein Fall.
    final gleich = Kurzplan(leute: [Planperson(0), Planperson(1), Planperson(4)]);
    for (final p in gleich.leute) {
      p.wie[Merkmal.gang] = 0;
    }
    final fehler = gleich.fehler(b);
    expect(fehler.isEmpty, gleich.anders(b, 1).isNotEmpty && gleich.anders(b, 2).isNotEmpty);
    expect(Kurzplan(leute: [Planperson(0), Planperson(1), Planperson(2)]).fehler(b).whereType<NurEineStimme>(), hasLength(1), reason: 'Pichler allein.');
  });

  for (final nr in [1000350, 1000353, 1000356, 2000002, 0]) {
    testWidgets(nr == 0 ? 'Ein selbst geschriebener läuft durch' : '$nr läuft durch, Stufe ${Kurzbuch.stufe(nr)}', (t) async {
      final f = b.folge(nr == 0 ? Kurzplan.wuerfle(b, 7).nummer : nr);
      final r = Regie(f, p.ensemble, Sprecher.stumm(), uhr: () => t.binding.clock.now().millisecondsSinceEpoch, zufall: math.Random(3)), hand = Spieler(r);
      if (Platform.environment['ZEIGE'] != null) {
        for (final e in [...f.teile.entries, ...f.schluesse.entries]) {
          printOnFailure('');
          // ignore: avoid_print
          print('> ${e.key}\n${[for (final z in e.value) switch (z) { Rede() => '${z.rolle}: ${z.text.text}', Einsatzzeile() => '   ! ${z.ding} ${z.mal} ${z.art.name} | ${z.text.text}', Einspiel() => '   ~ ${z.name}' }].join('\n')}');
        }
      }
      unawaited(r.beginne());
      var ms = 0;
      for (var i = 0; i < 20000 && r.akt != Akt.fertig; i++) {
        await t.pump(const Duration(milliseconds: 60));
        if (r.rot) ms += 60;
        if (r.bereit && r.akt == Akt.vor) r.aufSendung();
        if (r.akt == Akt.frage) r.waehle(f.richtig);
        hand.schritt();
      }
      expect(r.akt, Akt.fertig);
      expect((r.sterne, r.gold), (3, true), reason: '${[for (final w in r.wertungen) if (w.guete < 2) w.zeile.text.de]}');
      expect(ms / 60000, inInclusiveRange(1.5, 5), reason: 'Drei Minuten, ungefähr.');
      r.dispose();
    });
  }
}
