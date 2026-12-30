import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/vogelfrei/ahnung.dart';
import 'package:mordakte/vogelfrei/flucht.dart';
import 'package:mordakte/vogelfrei/stand.dart';

import 'vogel_hilfe.dart';

void main() {
  test('Das Programm spielt jede Stufe und jede Aufstellung zu Ende, ohne sich zu verzetteln', () {
    var siege = 0, alle = 0, diebstahl = 0;
    for (final (nr, figuren) in const [[0, 1, 2], [3, 4, 5], [0, 2, 3, 4], [1, 2, 3, 4, 5], [2, 4]].indexed) {
      for (var s = 0; s < 8; s++) {
        final ahnungen = <Ahnung>[], t = spieleAus(
          nr * 100 + s,
          Fluchtplan.fuer(figuren, vorteil: s % 3 - 1),
          elster: s % 4,
          polizei: (s + nr) % 4,
          danach: (t) {
            if (ahnungen.isEmpty) ahnungen.add(Ahnung(t));
            if (!t.laeuft || t.phase != Fluchtphase.polizei) return;
            // Solange kein Kniff im Spiel war, streicht das Notizbuch die richtige Stadt nie durch.
            ahnungen.first.lies();
            if (t.springt || t.weg.any((x) => x.kniff != null && x.kniff != Kniff.untertauchen)) return;
            expect(ahnungen.first.jetzt[t.ort] ?? 0, greaterThan(0), reason: 'Brett ${nr * 100 + s}, Nacht ${t.nacht}: ${t.ort} fehlt im Notizbuch, Weg ${[for (final x in t.weg) (x.ort, x.ueber)]}, gesehen ${[for (final m in t.tage) m.gesehen?.name]}');
          },
        );
        expect(t.nacht, lessThanOrEqualTo(t.plan.naechte));
        expect(t.elsterSiegt, t.beute >= t.plan.beute);
        expect((t.sterneFuer(elster: true) > 0, t.sterneFuer(elster: false) > 0), (t.elsterSiegt, !t.elsterSiegt));
        expect(t.weg.length, t.nacht);
        alle++;
        if (t.elsterSiegt) siege++;
        diebstahl += t.weg.where((x) => x.beute != null).length;
      }
    }
    // Beide Seiten müssen gewinnen können, und in der Zeitung soll etwas stehen.
    expect(siege / alle, inInclusiveRange(0.25, 0.8));
    expect(diebstahl / alle, greaterThan(2));
  });

  test('Aus der Zugliste entsteht auf jedem Gerät dieselbe Partie', () {
    final zuege = <List<Object?>>[], von = <String>[];
    Flucht neu() => Flucht(netz, 'x');
    final t = neu();
    void zieh(String wer, List<Object?> was) {
      expect(t.wende((von: wer, was: was)), isTrue, reason: '$wer $was');
      von.add(wer);
      zuege.add(was);
    }

    zieh('a', const ['sitz', ['a', 'A'], ['b', 'B'], ['c', 'C']]);
    zieh('a', ['los', 5, Fluchtplan.fuer(const [0, 1, 4]).alsListe(), 0, 1, 'x']);
    expect(t.elster, 1);
    expect(t.figurenVon(1), isEmpty);
    expect({...t.figurenVon(0), ...t.figurenVon(2)}, {0, 1, 2});
    zieh('b', ['flieg', t.schritt, t.anfaenge.first, '', 1, '', '']);
    // Fremde Figuren bleiben stehen, und die Elster zieht nicht am Tag.
    final fremd = t.figurenVon(2).first;
    expect(t.darf((von: 'a', was: ['fahr', t.schritt, fremd, t.steht[fremd], ''])), isFalse);
    expect(t.darf((von: 'b', was: ['fahr', t.schritt, fremd, t.steht[fremd], ''])), isFalse);
    for (final (i, wer) in const [(0, 'a'), (2, 'c')]) {
      for (final f in t.figurenVon(i)) {
        zieh(wer, ['fahr', t.schritt, f, t.steht[f], '']);
      }
      expect(t.fehlen, contains(i));
      zieh(wer, ['fertig', t.schritt]);
    }
    expect((t.nacht, t.phase), (2, Fluchtphase.elster));
    // Ein Zug, der schon überholt ist, zählt nicht mehr.
    expect(t.darf((von: 'c', was: ['fertig', t.schritt - 1])), isFalse);

    final u = neu();
    for (final (i, z) in zuege.indexed) {
      expect(u.wende((von: von[i], was: z)), isTrue);
    }
    expect((u.nacht, u.ort, u.steht.join(','), u.beute, u.offeneZiele.join(',')), (t.nacht, t.ort, t.steht.join(','), t.beute, t.offeneZiele.join(',')));
  });

  test('Pläne, Partien und der Stand überstehen das Speichern', () {
    for (final v in const [-1, 0, 1]) {
      final p = Fluchtplan.fuer(const [1, 3, 5], vorteil: v);
      expect(Fluchtplan.aus(p.alsListe())!.alsListe(), p.alsListe());
    }
    Map<String, Object?> j = {};
    Vogelstand stand() => Vogelstand(j, (neu) => j = neu);
    final v = fluchtvorrat();
    stand().merkeLauf(Partie.fuerAbend(v.abende[2]), const [['flieg', 0, 'rom', '', 1, '', '']]);
    final (p, zuege) = stand().offen!;
    expect((p.abend, p.elster, zuege.single[2]), (2, v.abende[2].elster, 'rom'));
    stand().merke(p, 2);
    expect((stand().offen, stand().abend, stand().sterneFuer(2)), (null, 3, 2));
    stand().merke(p, 1);
    expect(stand().sterneFuer(2), 2);
    final tag = Partie.fuerTag(DateTime(2026, 12, 30));
    stand().merke(tag, 0);
    expect((stand().tag('2026-12-30'), stand().tage), (0, 1));
    expect(Partie.fuerTag(DateTime(2026, 12, 30)).saat, tag.saat);
    expect(Partie.fuerTag(DateTime(2026, 12, 31)).elster, isNot(tag.elster));
  });

  test('Alle Texte sind in beiden Sprachen da und nennen nie die eine Stelle, die alles verrät', () {
    for (final s in const ['de', 'en']) {
      final v = fluchtvorrat(s);
      expect(v.abende, hasLength(Vogelstand.abendzahl));
      expect(v.figuren, hasLength(Figur.values.length));
      for (final a in v.abende) {
        expect([a.titel, a.wer, a.vor, a.gut, a.schlecht].every((x) => x.trim().isNotEmpty), isTrue);
        // Wer mitspielt, weiß bis zum Schluss nicht, wer Frau Federlein ist.
        expect('${a.vor} ${a.gut} ${a.schlecht}', isNot(anyOf(contains('Henriette'), contains('Henrietta'))));
      }
      for (final anlass in const ['umhoeren nie', 'umhoeren gestern', 'umhoeren frueher', 'telegramm nie', 'telegramm da', 'telegramm frueher', 'dackel wohin', 'dackel verlegen', 'fernrohr ja', 'fernrohr nein', 'blatt nord', 'blatt sued', 'fast', 'zeitung ruhig', 'zeitung dieb', 'zeitung sprung']) {
        expect({for (var n = 0; n < 3; n++) v.satz(anlass, n, stadt: 'Rom', wann: 'gestern', wohin: 'Norden')}, hasLength(3), reason: anlass);
        for (var n = 0; n < 40; n++) {
          expect(v.satz(anlass, n, stadt: 'Rom', wann: 'gestern', wohin: 'Norden'), isNot(contains('{')));
        }
      }
    }
  });
}
