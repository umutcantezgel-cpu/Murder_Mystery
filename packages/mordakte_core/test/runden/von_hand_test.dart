import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';
import 'package:test/test.dart';

import '../party/kanon_hilfe.dart';

final _erm = Ermittlung(kanon);
const _ort = AbstecherOrt(id: 'nische', ort: 'west_bank_sued', name: 'Nische', erfolg: 'E', teilerfolg: 'T', pech: 'P');

RundenPartie _partie() => RundenPartie(kanon, quelle: const FesterWuerfel.pech(), ermittlung: _erm, abstecher: const [_ort])
  ..einrichten(Einstellungen(rollen: 7, detektiv: 'm', code: FallCode.fuerPfad('ahmet', kanon.pfade)));

/// Bis zur ersten Suche, die Karte ist gelaufen, der Wurf steht an.
RundenPartie _vorDemWurf() {
  final p = _partie();
  for (var i = 0; i < 200; i++) {
    final z = p.zug;
    if (z == null) {
      if (p.naechsteEntscheidung case final e?) {
        p.waehle(e.optionen.first.id);
      } else {
        if (p.phase == PartyPhase.gruppenwahl) p.abstimmen(kooperativ: 6, taeterSabotiert: false);
        p.weiter();
      }
    } else if (z.phase == RundenZugPhase.aktion) {
      p.aktionFertig(z.aktion);
    } else if (z.phase == RundenZugPhase.wurf && !z.istAuftakt) {
      return p;
    } else if (z.phase == RundenZugPhase.wurf) {
      p.wuerfeln();
    } else {
      p.fundGelesen();
    }
  }
  fail('keine Suche erreicht');
}

void main() {
  test('Selbst gesucht ohne Hilfe zählt wie ein Erfolg, mit Hilfe wie ein Teilerfolg', () {
    for (final stufe in [Stufe.erfolg, Stufe.teilerfolg]) {
      final p = _vorDemWurf(), option = p.zug!.option!, vorher = p.restMinuten, marken = p.marken;
      final w = p.vonHand(stufe);
      expect(w.vonHand, isTrue);
      expect(w.stufe, stufe);
      expect(p.wuerfe.last, same(w));
      expect(p.zug!.phase, RundenZugPhase.fund);
      expect(p.zug!.funde.map((f) => f.text), _erm.aufdecken(option, 'ahmet').map((a) => a.text));
      expect(p.restMinuten - vorher, stufe == Stufe.erfolg ? const ZugParameter().erfolgGewinn : 0);
      expect(p.marken, marken, reason: 'Karten und Marken bleiben liegen');
      p.fundGelesen();
      expect(p.zug, isNull);
    }
  });

  test('Pech gibt es dabei nicht, und den Auftakt würfelt man', () {
    final p = _vorDemWurf();
    expect(() => p.vonHand(Stufe.pech), throwsArgumentError);
    expect(p.zug!.phase, RundenZugPhase.wurf, reason: 'Ein Fehlgriff ändert nichts');
    p.wuerfeln();
    expect(() => p.vonHand(Stufe.erfolg), throwsStateError);
  });

  test('Auch ein Abstecher geht von Hand und bringt seinen Nebenfund', () {
    final p = _vorDemWurf()..vonHand(Stufe.erfolg);
    p.fundGelesen();
    p.starteAbstecher('nische');
    p.aktionFertig(p.zug!.aktion);
    p.vonHand(Stufe.erfolg);
    expect(p.zug!.nebenfund, 'E');
    expect(p.abstecherErgebnis['nische'], Stufe.erfolg);
  });

  test('Das Protokoll nennt die Handarbeit', () {
    final p = _vorDemWurf();
    final w = p.vonHand(Stufe.teilerfolg);
    expect(w.zeile, '${w.id}#1:hand=T');
  });
}
