import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/funk_spiel.dart';
import 'package:mordakte/handgriffe/geraeusche_spiel.dart';
import 'package:mordakte/handgriffe/klavier_spiel.dart';
import 'package:mordakte/handgriffe/schritte_spiel.dart';
import 'package:mordakte/handgriffe/stimmprobe_spiel.dart';
import 'package:mordakte/handgriffe/tonband_spiel.dart';
import 'package:mordakte/handgriffe/wand_spiel.dart';
import 'package:mordakte/klang/huellen.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

import 'hoer_szenen.dart';

void main() {
  test('Tonband: Schnitt finden, falscher Schnipsel, richtiger Schnipsel', () {
    final s = TonbandSpiel(tonbandSzene, dauer: (_, _) => const Duration(seconds: 3));
    s.setze(1);
    expect(s.markiere(), isFalse);
    s.setze(s.schnittstelle(0));
    expect(s.markiere(), isTrue);
    expect(s.phase, BandPhase.einsetzen);
    s.lege(0);
    expect(s.klebe(), isFalse);
    expect(s.warum(0), isNotEmpty);
    s.lege(1);
    expect(s.klebe(), isTrue);
    expect(s.phase, BandPhase.ganz);
    s.hoerZuEnde();
    expect(s.ergebnis.geschafft, isTrue);
    expect(s.ergebnis.gefunden, {'band_ganz'});
  });

  test('Klavier: Runde für Runde, die stumme Taste gibt ihren Fund her', () {
    final s = KlavierSpiel(klavierSzene);
    while (s.phase != KlavierPhase.geschafft) {
      s
        ..vorspiel()
        ..nachspiel();
      while (s.dran != null) {
        final m = s.dran!, fund = s.stumm.contains(m) && !s.fund;
        expect(s.druecke(m), fund ? isNull : isTrue);
      }
    }
    expect(s.ergebnis.guete, 3);
    expect(s.ergebnis.gefunden, {'melodie', 'schluessel'});
  });

  test('Stimmprobe: erst klar, dann erkennen', () {
    final s = StimmprobeSpiel(stimmprobeSzene);
    expect(s.klar, isFalse);
    expect(s.regler.any(s.sitzt), isFalse);
    for (final r in s.regler) {
      s.stelle(r, s.ziel[r]!);
    }
    expect(s.tempo, closeTo(1, 0.001));
    expect(s.klar, isTrue);
    s
      ..beginneVergleich()
      ..waehle('thea');
    expect(s.lege(), isFalse);
    expect(s.warum('thea'), isNotEmpty);
    s
      ..waehle('thea')
      ..waehle('greta');
    expect(s.lege(), isTrue);
    expect(s.ergebnis.guete, 2);
    expect(s.ergebnis.gefunden, {'anruferin', 'greta'});
  });

  test('Stimmprobe: „Keine davon“ ist richtig, wenn die Stimme fehlt', () {
    final s = StimmprobeSpiel({...stimmprobeSzene, 'loesung': '-'})
      ..beginneVergleich()
      ..waehle('');
    expect(s.lege(), isTrue);
    expect(s.ergebnis.gefunden, {'anruferin'});
  });

  test('Funk: Stimmen zu Ende hören, Morsezeichen mitschreiben, die Lüge finden', () {
    final s = FunkSpiel(funkSzene);
    expect(s.auf, isNull);
    for (final x in s.sender.where((x) => x.pflicht)) {
      s.drehe(s.ort(x) - s.stellung);
      expect(s.auf, x);
      if (!x.tastet) {
        expect(s.hoere(x, 0.5), isFalse);
        expect(s.hoere(x, 1), isTrue);
        continue;
      }
      s.taste();
      expect(s.schreibe('X'), isFalse);
      while (s.dran != null) {
        expect(s.schreibe(s.dran!), isTrue);
      }
      expect(s.entziffert(x), 'LICHT AUS');
    }
    s
      ..schliesse()
      ..waehle(0);
    expect(s.lege(), isFalse);
    s.waehle(1);
    expect(s.lege(), isTrue);
    expect(s.ergebnis.gefunden, {'funkspruch'});
  });

  test('Wand: Wer dem Gespräch folgt, versteht alles; wer stehen bleibt, bekommt eine zweite Runde', () {
    WandSpiel neu() => WandSpiel(wandSzene, dauer: (_, _) => const Duration(seconds: 3));
    final gut = neu()..beginne();
    while (gut.phase == WandPhase.lauschen) {
      final (x, y) = gut.stimme;
      gut
        ..setze(x, y)
        ..schritt(0.05);
    }
    expect(gut.phase, WandPhase.frage);
    expect(gut.saetze.every(gut.sitzt), isTrue);

    final faul = neu()
      ..setze(0, 1)
      ..beginne();
    while (faul.phase == WandPhase.lauschen) {
      faul.schritt(0.05);
    }
    expect(faul.phase, WandPhase.bereit);
    expect(faul.runde, 2);
    expect(faul.mitschrieb(faul.saetze.first), contains('–'));
  });

  test('Geräusche: Was passt, steht fest, der Rest kommt zurück auf den Tisch', () {
    final s = GeraeuscheSpiel(geraeuscheSzene)
      ..lege(0, 'blech')
      ..lege(1, 'sieb')
      ..lege(2, 'handschuh')
      ..lege(3, 'beutel')
      ..lege(4, GeraeuscheSpiel.echt);
    expect(s.voll, isTrue);
    final falsch = s.vergleiche();
    expect(falsch, [2]);
    s.raeume(falsch);
    s.lege(2, 'nuss');
    expect(s.vergleiche(), isEmpty);
    s.waehle(1);
    expect(s.schliesse(), isTrue);
    expect(s.ergebnis.guete, 2);
    // Ohne Ton löst man es am Schirm: Jeder Klang hat seinen Umriss.
    for (final k in [for (final b in s.band) b.klang, for (final d in s.dinge) d.klang]) {
      expect(huellen, contains(k));
    }
  });

  test('Schritte: Die Spur bleibt stehen, soweit sie stimmt, und nur ein Weg klingt so', () {
    final s = SchritteSpiel(schritteSzene);
    expect(s.gleiche(), [s.weg]);
    expect(s.gehe('kueche'), isFalse, reason: 'vom Bad führt keine Tür in die Küche');
    for (final r in ['flur', 'salon', 'kueche', 'flur', 'hof']) {
      expect(s.gehe(r), isTrue);
    }
    expect(s.pruefe(), 2);
    expect(s.spur, ['bad', 'flur']);
    expect(s.zurueck(), isFalse, reason: 'was stimmt, bleibt stehen');
    for (final r in ['kueche', 'salon', 'hof', 'schuppen']) {
      s.gehe(r);
    }
    expect(s.pruefe(), isNull);
    s.waehle(0);
    expect(s.schliesse(), isTrue);
    expect(s.ergebnis.gefunden, {'nachtweg'});
    // Links klingt links, und nichts fällt gleichzeitig.
    final l = s.laute(s.weg);
    expect(l.firstWhere((e) => e.stueck == 2).lage, lessThan(-0.3));
    expect(l.map((e) => e.zeit), orderedEquals(l.map((e) => e.zeit).toList()..sort()));
    expect(geraeuschNamen.keys, containsAll({for (final e in l) e.klang}));
  });
}
