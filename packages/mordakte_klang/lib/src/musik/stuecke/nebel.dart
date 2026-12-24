import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// „Kommissar Nebel“, Wien 1958: Zither, Klarinette, eine gedämpfte Trompete und ein Bass,
// der schleicht. Der Kommissar hat fünf Töne (G As B D Des), der letzte ist immer eine Frage.

const _frage = [LinienArt.trompete, LinienArt.klarinette];

/// Die Sendung beginnt: Jemand schleicht, jemand fragt, ein Becken wischt den Nebel weg.
Partitur nebelauf() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 6, swing: 0.6, raum: Raum.saal, ring: false, nachklang: 2.4, samen: 5801, glanz: 1.4);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.06, locker: 0.008).spiele('G1:1 r:1 Ab1:1 r:1 | Bb1:1 r:1 D2:1 Db2:1 | G1:1 r:1 Ab1:1 r:1 | Bb1:1 C2:1 D2:1 F#2:1 | G2:1 D2:1 Bb1:1 F#1:1 | G1:3 r:1 |', v: 0.8);
  p.stimme('zither', klang: zither, pegel: -23, hall: 0.24, lage: -0.3).spiele(
      'r:.5 G4:.5 r:.5 G4:.5 r:.5 Ab4:.5 r:1 | r:.5 Bb4:.5 r:.5 Bb4:.5 r:.5 A4:.5 r:1 | r:.5 G4:.5 Bb4:.5 D5:.5 r:.5 C5:.5 Ab4:.5 r:.5 | r:.5 Bb4:.5 D5:.5 G5:.5 F#5:1 D5:1 | G5:.5 D5:.5 Bb4:.5 G4:.5 A4:.5 C5:.5 F#4:1 | G4:.5 r:.5 D4+G4+Bb4+D5:2.5 r:.5 |',
      v: 0.62);
  p.stimme('trompete', linie: _frage[0], pegel: -21, hall: 0.34, lage: 0.18, locker: 0.012, kette: [() => Filter.hoch(280), () => Filter.glocke(1500, 5, q: 1.2)]).spiele(
      'r:4 | r:4 | G4:.5 Ab4:.5 Bb4:.5 D5:1 Db5:1.5 | r:4 | Bb4:.5 C5:.5 D5:.5 G5:1 F#5:1 r:.5 | G5:2.5@.5 r:1.5 |',
      v: 0.72);
  p.stimme('klarinette', linie: _frage[1], pegel: -23.5, hall: 0.28, lage: -0.12, locker: 0.012).spiele('r:4 | r:2.5 D4:.5 Eb4:.5 F#4:.5 | r:4 | G4:.5 Ab4:.5 Bb4:.5 D5:1 Db5:1.5 | r:4 | D5:2.5@.4 r:1.5 |', v: 0.66);
  p.stimme('tipp', klang: besenTipp, pegel: -32, hall: 0.12, lage: 0.1).muster('.4.5.4.6', anzahl: 5);
  p.stimme('besen', klang: besenKreis, pegel: -33, hall: 0.1).muster('5.6.', anzahl: 5, dauer: 1.8);
  p.stimme('becken', klang: beckenwirbel, pegel: -29, hall: 0.3, lage: 0.3).spiele('r:4 | r:2 A4:2 |', v: 0.6);
  return p;
}

/// Zwischen zwei Szenen: vier Schläge, und schon ist man woanders.
Partitur nebelbruecke() {
  final p = Partitur(tempo: 120, zaehler: 4, takte: 2, swing: 0.58, raum: Raum.saal, ring: false, nachklang: 1.5, samen: 5802, glanz: 1.4);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.06).spiele('G1:1 Ab1:1 Bb1:1 D2:1 | Db2:2 r:2 |', v: 0.8);
  p.stimme('zither', klang: zither, pegel: -23, hall: 0.24, lage: -0.3).spiele('G4:.5 r:.5 Ab4:.5 r:.5 Bb4:.5 r:.5 D5:.5 r:.5 | Db5:.5 Bb4:.5 G4+Bb4+E5:2 r:1 |', v: 0.66);
  p.stimme('klarinette', linie: _frage[1], pegel: -22.5, hall: 0.3, lage: 0.1).spiele('r:2 G4:.25 Ab4:.25 Bb4:.5 D5:1 | Db5:2.2 r:1.8 |', v: 0.7);
  p.stimme('tipp', klang: besenTipp, pegel: -32, hall: 0.12).muster('5.5.5.5.', anzahl: 1);
  return p;
}

/// Der Fall ist gelöst: dieselben fünf Töne, und der letzte ist zum ersten Mal eine Antwort.
Partitur nebelschluss() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 6, swing: 0.6, raum: Raum.saal, ring: false, nachklang: 2.8, samen: 5803, glanz: 1.4);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.06, locker: 0.008).spiele('C2:1 G1:1 C2:1 E2:1 | F2:1 C2:1 D2:1 F#2:1 | G2:1 D2:1 B1:1 G1:1 | C2:1 A1:1 D2:1 D1:1 | G1:1 D2:1 G2:1 D2:1 | G1:3 r:1 |', v: 0.78);
  p.stimme('klavier', klang: barklavier, pegel: -26, hall: 0.22, lage: -0.15).begleite('E3+G3+Bb3+D4 F3+A3+C4+E4/F#3+A3+C4+E4 F3+B3+D4+E4 E3+G3+C4+D4/F#3+C4+E4 B3+D4+G4+A4 G3+B3+D4+A4', ['1:.5@.5 2.5:.5@.42', '1:.5@.46 3:.6@.44']);
  p.stimme('zither', klang: zither, pegel: -23.5, hall: 0.26, lage: -0.3).spiele('r:1 G4:.5 E4:.5 r:2 | r:1 A4:.5 C5:.5 r:2 | r:1 B4:.5 D5:.5 F5:.5 E5:.5 r:1 | r:4 | G5:.5 D5:.5 B4:.5 G4:.5 A4:.5 B4:.5 D5:1 | G4+B4+D5+G5:3 r:1 |', v: 0.62);
  p.stimme('trompete', linie: _frage[0], pegel: -21, hall: 0.34, lage: 0.18, locker: 0.014, kette: [() => Filter.hoch(280), () => Filter.glocke(1500, 5, q: 1.2)]).spiele(
      'G4:.5 Ab4:.5 Bb4:.5 D5:1.5 Db5:1 | C5:1.5 A4:.5 r:2 | G4:.5 A4:.5 B4:.5 E5:1.5 D5:1 | C5:.5 A4:.5 F#4:1 r:2 | r:4 | G4:.5@.6 A4:.5@.6 B4:.5@.6 D5:2@.5 r:.5 |',
      v: 0.7);
  p.stimme('klarinette', linie: _frage[1], pegel: -24, hall: 0.28, lage: -0.1, locker: 0.014).spiele('r:4 | r:2 E4:.5 G4:.5 F#4:1 | r:4 | r:2 D5:.5 C5:.5 A4:1 | B4:2 r:2 | B4:3@.4 r:1 |', v: 0.6);
  p.stimme('besen', klang: besenKreis, pegel: -33, hall: 0.1).muster('5.6.', anzahl: 5, dauer: 1.8);
  p.stimme('tipp', klang: besenTipp, pegel: -33, hall: 0.12, lage: 0.1).muster('.4.5.4.5', anzahl: 5);
  return p;
}
