import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/klavier_spiel.dart';
import 'package:mordakte/handgriffe/stimmprobe_spiel.dart';
import 'package:mordakte/handgriffe/tonband_spiel.dart';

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
}
