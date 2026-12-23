import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Titelmusik „Nach Mitternacht“: langsamer Barjazz in d-Moll. Das Motiv aus
/// vier Tönen (Grundton, kleine Terz, große Septime, Quinte: D F Cis A) kehrt
/// in jeder Akte wieder.
Partitur detektei() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 32, swing: 0.62, raum: Raum.saal, samen: 11);

  final bass = p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.05, locker: 0.012);
  const bassA = 'D2:1.5 D2:.5@.45 A1:1 C#2:1 | D2:2 B1:1 A1:1 | G1:1.5 G1:.5@.45 Bb1:1 D2:1 | A1:2 E2:1 C#2:1 | '
      'Bb1:2 F2:1 D2:1 | E2:2 D2:1 Bb1:1 | A1:2 G1:1 C#2:1 | ';
  bass.spiele('$bassA D2:1.5 A1:.5@.5 A1:1 C#2:1 |', v: 0.72);
  bass.spiele('$bassA D2:1 A1:1 F#2:1 A1:1 |', takt: 9, v: 0.74);
  bass.spiele(
      'G1:1 Bb1:1 D2:1 F2:1 | E2:1 C2:1 D2:1 E2:1 | F2:1 E2:1 C2:1 A1:1 | Bb1:1 C2:1 D2:1 F2:1 | '
      'E2:1 D2:1 Bb1:1 G1:1 | A1:1 C#2:1 E2:1 G2:1 | F2:1 E2:1 D2:1 C#2:1 | Bb1:2 A1:1 C#2:1 |',
      takt: 17,
      v: 0.72);
  bass.spiele(
      'D2:1.5 D2:.5@.45 A1:1 C#2:1 | D2:2 B1:1 A1:1 | G1:1.5 G1:.5@.45 Bb1:1 D2:1 | A1:2 E2:1 C#2:1 | '
      'Bb1:2 F2:1 D2:1 | E2:2 A1:1 C#2:1 | D2:3 A1:1 | A1:2 E1:1 A1:1 |',
      takt: 25,
      v: 0.72);

  final ep = p.stimme('epiano', klang: epiano, pegel: -27, hall: 0.22, lage: -0.25, nach: (b) => b.tremolo(4.4, 0.28), locker: 0.01);
  const rh = ['0:2.6@.5 3.5:.4@.32', '1:.9@.42 2.5:1.4@.5'];
  const akkA = 'F3+A3+C#4+E4 F3+A3+B3+E4 F3+Bb3+D4+G4 G3+C#4+F4 F3+A3+C4+D4 G3+Bb3+D4+E4 G3+Bb3+C#4+E4';
  ep.begleite('$akkA F3+A3+B3+E4/G3+C#4+F4', rh);
  ep.begleite('$akkA F3+A3+B3+E4/F#3+C4+Eb4+A4', rh, takt: 9);
  ep.begleite('F3+Bb3+D4+G4 E3+Bb3+D4+A4 E3+A3+C4+G4 F3+A3+C4+D4 G3+Bb3+D4+E4 G3+Bb3+C#4+E4 F3+A3+C#4+E4 Ab3+D4+E4/G3+C#4+F4', ['0:1.4@.46 1.5:1.8@.4', '.5:1@.4 2:1.6@.48'], takt: 17);
  ep.begleite('F3+A3+C#4+E4 F3+A3+B3+E4 F3+Bb3+D4+G4 G3+C#4+F4 F3+A3+C4+D4 G3+Bb3+D4+E4/G3+Bb3+C#4+E4 F3+B3+E4+A4 G3+C#4+F4', rh, takt: 25);

  final tr = p.stimme('trompete', linie: LinienArt.trompete, pegel: -22.5, hall: 0.42, lage: 0.12, locker: 0.02, kette: [() => Filter.hoch(190), () => Filter.hochRegal(6000, -4)]);
  tr.spiele(
      'r:1 D4:.5 F4:.5 C#5:2 | C#5:.5 B4:.5 A4:2.5 r:.5 | r:1 Bb4:.5 A4:.5 G4:1 F4:.5 D4:.5 | F4:1.5 E4:.5 C#4:1.5 r:.5 | '
      'r:1 D4:.5 F4:.5 A4:1 D5:1 | E5:.5 D5:1 Bb4:.5 G4:1.5 r:.5 | r:.5 Bb4:.5 A4:.5 G4:.5 F4:.5 E4:.5 C#4:1 | D4:2.5 r:1.5 |',
      v: 0.62);
  tr.spiele(
      'r:1 D4:.5 F4:.5 C#5:2@.75 | D5:.5 C#5:.5 B4:.5 A4:2 r:.5 | r:.5 D5:.5 Bb4:.5 A4:.5 G4:.5 F4:.5 D4:1 | F4:1 G4:.5 F4:.5 E4:1 C#4:.75 r:.25 | '
      'r:1 D4:.5 F4:.5 A4:1 F5:1@.8 | E5:1@.75 D5:.5 Bb4:.5 A4:.5 G4:.5 E4:.5 C#4:.5 | D4:3@.5 r:1 | r:4 |',
      takt: 25,
      v: 0.64);

  final vib = p.stimme('vibraphon', klang: vibraphon, pegel: -26, hall: 0.35, lage: 0.35, nach: (b) => b.tremolo(5.2, 0.4), locker: 0.012);
  // Antworten auf die Trompete, dann die zweite Strophe allein.
  vib.spiele('r:4 | r:2.5 E5:.5@.4 A5:1@.45 | r:4 | r:2.5 G4:.5@.4 C#5:.5 F5:.5 | r:4 | r:3 D5:.5@.4 Bb4:.5@.35 | r:4 | r:1 A4:.5 B4:.5 E5:2 |', v: 0.45);
  vib.spiele(
      'r:1 D5:.5 F5:.5 C#6:1.5 B5:.5 | A5:2 r:.5 E5:.5 F5:.5 A5:.5 | Bb5:1 A5:.5 G5:1 F5:.5 D5:1 | F5:1 E5:.5 C#5:1.5 r:1 | '
      'r:.5 D5:.5 F5:.5 A5:.5 D6:1 C6:.5 A5:.5 | G5:1.5 Bb5:.5 D6:1 Bb5:1 | A5:.5 G5:.5 E5:.5 C#5:.5 Bb4:1 C#5:1 | D5:2 r:2 |',
      takt: 9,
      v: 0.62);
  vib.spiele('r:4 | r:3 E5:.5 A5:.5 | r:4 | r:3 C#5:.5 F5:.5 | r:4 | r:4 | r:1 F5:.5 A5:.5 B5:.5 E5:1.5 | r:1 G4:.5 C#5:.5 F5:.5 A5:1.5 |', takt: 25, v: 0.42);

  final kl = p.stimme('klavier', klang: barklavier, pegel: -25, hall: 0.24, lage: -0.1, locker: 0.012);
  kl.spiele(
      'r:.5 D5:.5 Bb4:.5 A4:.5 D5:1 F5:1 | E5:1.5 D5:.5 A4:1 Bb4:1 | r:.5 C5:.5 A4:.5 G4:.5 C5:1 E5:1 | D5:1.5 C5:.5 F4:2 | '
      'r:.5 Bb4:.5 D5:.5 E5:.5 G5:1 E5:1 | F5:.5 E5:.5 C#5:.5 Bb4:.5 G4:1 A4:1 | A4:.5 C#5:.5 E5:1 F5:1.5 E5:.5 | D5:1 Ab4:1 G4:1 C#5:1 |',
      takt: 17,
      v: 0.58,
      laenge: 1.15);

  final besen = p.stimme('besen', klang: besenKreis, pegel: -33, hall: 0.12, locker: 0.004);
  besen.muster('5.6.', anzahl: 32, dauer: 1.9);
  final tipp = p.stimme('tipp', klang: besenTipp, pegel: -35, hall: 0.14, lage: 0.08);
  tipp.muster('...4...52..4..5.', anzahl: 32, takteJeMuster: 2);
  final hh = p.stimme('hihat', klang: hihatFuss, pegel: -38, hall: 0.1, lage: -0.3);
  hh.muster('.5.5', anzahl: 32);
  final ri = p.stimme('ride', klang: ride, pegel: -35, hall: 0.15, lage: 0.4);
  ri.muster('5.6.35.6', takt: 17, anzahl: 8);
  ri.muster('4...4...', takt: 25, anzahl: 7);
  return p;
}
