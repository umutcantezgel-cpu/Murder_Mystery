import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/skizzenkarte.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/stand.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/zeichen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final roh = jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>;
  final v = Alibivorrat(roh, 'de');

  Alibispiel spiel(int n, {int saat = 1, int runden = 3, Set<Rundenart> arten = const {Rundenart.verhoer, Rundenart.skizze, Rundenart.geschichten}, Iterable<String> gehabt = const []}) =>
      Alibispiel(leute: [for (var i = 0; i < n; i++) Teilnehmer('g$i', 'P$i')], runden: runden, arten: arten, vorrat: v, saat: saat, gehabt: gehabt);

  /// Bis zur Abstimmung, dann stimmt jeder nach [wahl].
  void bisAuftritt(Alibispiel s, int Function(int wer) wahl) {
    s.beginne();
    while (s.phase == Alibiphase.karten) {
      s.gemerkt();
    }
    while (s.phase == Alibiphase.fragen) {
      s.naechsteFrage();
    }
    while (s.phase == Alibiphase.zeichnen) {
      s.zeichne(const [Offset.zero, Offset(0.5, 0.5)]);
    }
    s.stimmtAb();
    while (s.phase == Alibiphase.stimmen) {
      s.stimme(wahl(s.dran));
    }
  }

  test('Jedes Spiel geht zu Ende, und in jeder Runde schwindelt genau eine Person', () {
    for (var saat = 0; saat < 400; saat++) {
      final zufall = Random(saat), n = 3 + zufall.nextInt(6), runden = const [3, 6, 9][zufall.nextInt(3)];
      final arten = {for (final a in Rundenart.values) if (zufall.nextBool()) a};
      final s = spiel(n, saat: saat, runden: runden, arten: arten.isEmpty ? {Rundenart.verhoer} : arten);
      final dran = <String>{};
      while (s.phase != Alibiphase.ende) {
        final r = s.r;
        expect(r.reihe.toSet(), hasLength(n));
        expect(r.auswahl.toSet(), hasLength(8));
        expect(r.auswahl, contains(r.richtig));
        switch (r.art) {
          case Rundenart.verhoer:
            expect([for (var i = 0; i < n; i++) if (s.ortVon(i) == null) i], [r.falsch]);
          case Rundenart.geschichten:
            expect({for (var i = 0; i < n; i++) if (i != r.falsch) s.ortVon(i)!.id}, hasLength(1));
            expect(s.ortVon(r.falsch)!.id, isNot(s.ortVon((r.falsch + 1) % n)!.id));
            // Der eigene Ort steht nicht zur Wahl: Er wäre sicher falsch und verriete etwas.
            expect(r.auswahl, isNot(contains(r.anderer)));
            expect([for (var i = 0; i < n; i++) s.ahnungslos(i)], everyElement(isFalse));
          case Rundenart.skizze:
            expect([for (var i = 0; i < n; i++) if (s.ahnungslos(i)) i], [r.falsch]);
        }
        if (r.ort case final o?) expect(dran.add(v.orte[o].id), isTrue, reason: 'Ein Ort kommt an einem Abend nur einmal');
        // Alle werden gleich oft gefragt.
        if (r.fragen.isNotEmpty) {
          for (var i = 0; i < n; i++) {
            expect(r.fragen.where((f) => f.wen == i), hasLength(2));
          }
        }
        bisAuftritt(s, (wer) => (wer + 1 + zufall.nextInt(n - 1)) % n);
        expect(s.protokoll, isNot(contains('{')));
        s.nachDemAuftritt();
        if (s.phase == Alibiphase.raten) {
          s.rate(r.auswahl[zufall.nextInt(8)]);
          s.nachDemRaten();
        }
        expect(s.schlusssatz, isNotEmpty);
        expect(s.schlusssatz, isNot(contains('{')));
        s.weiter();
      }
      for (final t in s.leute) {
        expect(t.dazu, hasLength(runden));
        expect(t.punkte, inInclusiveRange(0, runden * Alibispiel.fuersEntkommen));
      }
      expect(s.leute.fold(0, (a, t) => a + t.falsch), runden);
      final rang = s.rangfolge, titel = s.titel;
      for (var i = 1; i < n; i++) {
        expect(rang[i - 1].punkte, greaterThanOrEqualTo(rang[i].punkte));
      }
      expect(titel.values.toSet(), hasLength(titel.length));
      expect(v.titel.keys, containsAll(titel.values));
    }
  });

  test('Punkte: enttarnt, enttarnt und doch gewusst, entkommen, Gleichstand', () {
    var s = spiel(5), f = s.r.falsch, danach = (f + 1) % 5;
    bisAuftritt(s, (wer) => wer == f ? danach : f);
    expect(s.r.beschuldigt, f);
    s.nachDemAuftritt();
    s.rate(s.r.auswahl.firstWhere((i) => i != s.r.richtig));
    s.nachDemRaten();
    expect([for (final (i, t) in s.leute.indexed) t.dazu.single == (i == f ? 0 : 2)], everyElement(isTrue));

    s = spiel(5);
    bisAuftritt(s, (wer) => wer == f ? danach : f);
    s.nachDemAuftritt();
    s.rate(s.r.richtig);
    s.nachDemRaten();
    expect(s.leute[f].dazu.single, 2);
    expect(s.titel[s.leute[f]], 'ohr');

    // Nur eine Person liegt richtig, alle anderen halten sich an jemand Unschuldigen.
    s = spiel(5);
    final schlau = (f + 2) % 5;
    bisAuftritt(s, (wer) => wer == schlau ? f : (wer == danach ? (f + 3) % 5 : danach));
    expect(s.r.beschuldigt, danach);
    s.nachDemAuftritt();
    expect(s.phase, Alibiphase.stand);
    expect(s.leute[f].dazu.single, 3);
    expect(s.leute[schlau].dazu.single, 1);
    expect(s.leute[danach].opfer, 1);

    // Zwei gleich oft Verdächtigte: Niemand ist überführt.
    s = spiel(4, arten: {Rundenart.verhoer});
    f = s.r.falsch;
    final a = (f + 1) % 4;
    bisAuftritt(s, (wer) => wer == f || wer == (f + 2) % 4 ? a : f);
    expect(s.r.beschuldigt, isNull);
    s.nachDemAuftritt();
    expect(s.leute[f].dazu.single, 3);
  });

  test('Über viele Abende kommt jeder Ort und jedes Motiv dran, bevor etwas zweimal kommt', () {
    var gehabt = <String>{};
    final motive = <String>[];
    for (var abend = 0; motive.length < 144; abend++) {
      final s = spiel(4, saat: abend, runden: 6, arten: {Rundenart.skizze}, gehabt: gehabt);
      while (s.phase != Alibiphase.ende) {
        motive.add('${s.r.motiv}');
        bisAuftritt(s, (wer) => (wer + 1) % 4);
        s.nachDemAuftritt();
        if (s.phase == Alibiphase.raten) {
          s.rate(s.r.richtig);
          s.nachDemRaten();
        }
        s.weiter();
      }
      gehabt = s.gehabt;
    }
    expect(motive.toSet(), hasLength(144));
  });

  test('Vorrat: in beiden Sprachen vollständig, jedes Zeichen gibt es', () {
    for (final sprache in ['de', 'en']) {
      final w = Alibivorrat(roh, sprache);
      expect(w.leute.length, greaterThanOrEqualTo(Alibispiel.hoechstens));
      expect(w.orte.length.isEven, isTrue);
      for (final o in w.orte) {
        expect(ortszeichen, contains(o.zeichen));
        expect(o.rollen, hasLength(8));
        expect(o.rollen.toSet(), hasLength(8), reason: o.id);
      }
      for (final m in w.motive) {
        expect(m.motive.toSet().length, greaterThanOrEqualTo(8), reason: m.thema);
      }
      // Genug Fragen, dass sich zu acht in einer Runde nichts wiederholt.
      expect(w.fragen[Kartenart.frage]!.length, greaterThanOrEqualTo(16));
      expect(w.fragen[Kartenart.mach]!.length, greaterThanOrEqualTo(4));
      for (final art in ['gleichstand', 'enttarnt', 'unschuldig', 'entkommen', 'geraten', 'verraten']) {
        expect(w.protokoll(art), isNotEmpty);
      }
    }
  });

  test('Glätten lässt weg, was auf der Linie liegt, und behält die Ecken', () {
    expect(glaette([for (var i = 0; i <= 50; i++) Offset(i / 50, i / 100)]), const [Offset.zero, Offset(1, 0.5)]);
    const ecke = [Offset.zero, Offset(0.5, 0), Offset(0.5, 0.5)];
    expect(glaette(ecke), ecke);
    final kreis = [for (var i = 0; i <= 200; i++) Offset(0.5 + 0.3 * cos(i * pi / 100), 0.5 + 0.3 * sin(i * pi / 100))], glatt = glaette(kreis);
    expect(glatt.length, inInclusiveRange(12, 60));
    expect(Skizze.laenge(glatt), closeTo(Skizze.laenge(kreis), 0.02));
  });

  test('Nachzeichnen: erst nichts, dann Strich für Strich, am Schluss alles', () {
    const striche = <Strich>[(wer: 0, punkte: [Offset.zero, Offset(1, 0)]), (wer: 1, punkte: [Offset(0, 1), Offset(0.5, 1), Offset(1, 1)])];
    expect(Skizzenkarte.bisher(striche, 0), isEmpty);
    expect(Skizzenkarte.bisher(striche, 0.25).single.punkte, const [Offset.zero, Offset(0.5, 0)]);
    expect(Skizzenkarte.bisher(striche, 0.625).last, isA<Strich>().having((s) => s.wer, 'wer', 1).having((s) => s.punkte.last, 'bis', const Offset(0.25, 1)));
    expect(Skizzenkarte.bisher(striche, 1), same(striche));
  });

  test('Skizzenbuch: hebt die letzten Bilder auf, so wie sie waren', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    for (var i = 0; i < Skizzenbuch.seiten + 3; i++) {
      await Skizzenbuch.klebeEin(Skizzenblattstand(motiv: 'Motiv $i', leute: const [('a', 'Mia'), ('b', 'Ömer')], falsch: 1, striche: const [(wer: 1, punkte: [Offset(0.125, 1.119), Offset(1, 0)])]));
    }
    final buch = await Skizzenbuch.lies();
    expect(buch, hasLength(Skizzenbuch.seiten));
    expect(buch.first.motiv, 'Motiv ${Skizzenbuch.seiten + 2}');
    expect(buch.first.leute, const [('a', 'Mia'), ('b', 'Ömer')]);
    expect(buch.first.falsch, 1);
    expect(buch.first.striche.single.wer, 1);
    expect(buch.first.striche.single.punkte, const [Offset(0.125, 1.119), Offset(1, 0)]);
  });
}
