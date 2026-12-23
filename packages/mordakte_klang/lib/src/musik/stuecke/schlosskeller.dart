import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Spuk im Schlosskeller: „Geisterwalzer“ in c-Moll. Pizzicato und Celesta
/// schleichen, im Mittelteil singt ein Theremin.
Partitur schlosskeller() {
  final p = Partitur(tempo: 112, zaehler: 3, takte: 48, raum: Raum.gewoelbe, samen: 21, glanz: 2);

  final bass = p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.08, locker: 0.008);
  const bA = 'C2:1 r:2 | Eb2:1 r:2 | F2:1 r:2 | G1:1 r:1 B1:1 | ';
  bass.spiele('$bA C2:1 r:2 | Ab1:1 r:2 | D2:1 r:2 | G1:1 A1:1 B1:1 |', v: 0.7);
  bass.spiele('$bA Ab1:1 r:2 | Db2:1 r:2 | G1:1 r:1 B1:1 | C2:1 G1:1 C2:1 |', takt: 9, v: 0.72);
  bass.spiele('Eb2:1 r:2 | D2:1 r:2 | C2:1 r:2 | B1:1 r:2 | Ab1:1 r:2 | G1:1 r:2 | F#1:1 r:2 | G1:1 A1:1 B1:1 |', takt: 17, v: 0.72);
  bass.spiele('Eb2:1 r:2 | D2:1 r:2 | C2:1 r:2 | B1:1 r:2 | Ab1:1 r:2 | G1:1 r:2 | G1:1 r:1 B1:1 | C2:1 r:2 |', takt: 25, v: 0.74);
  bass.spiele('C2:1 r:2 | C2:1 r:2 | C2:1 r:2 | C2:1 r:2 | C2:1 r:2 | C2:1 r:2 | C2:1 r:2 | B1:1 r:2 |', takt: 33, v: 0.6);
  bass.spiele('C2:1 r:2 | C2:1 r:2 | C2:1 r:2 | Bb1:1 r:2 | Ab1:1 r:2 | Ab1:1 r:2 | G1:1 r:2 | G1:1 A1:1 B1:1 |', takt: 41, v: 0.66);

  final pizz = p.stimme('pizzicato', klang: pizzicato, pegel: -27, hall: 0.2, lage: -0.3, locker: 0.01);
  const humta = ['1:.4@.5 2:.4@.42'];
  const aA = 'Eb3+G3+C4 G3+C4+Eb4 Ab3+C4+D4 F3+B3+D4 ';
  pizz.begleite('$aA Eb3+G3+C4 Eb3+Ab3+C4 F3+Ab3+C4 F3+B3+D4', humta);
  pizz.begleite('$aA Eb3+Ab3+C4 F3+Ab3+Db4 F3+B3+D4 Eb3+G3+C4', humta, takt: 9);
  pizz.begleite('G3+Bb3+Eb4 F3+Ab3+Bb3+D4 Eb3+G3+C4 F3+G3+D4 Eb3+Ab3+C4 Eb3+Bb3+Eb4 C4+D4+A3 F3+B3+D4', humta, takt: 17);
  pizz.begleite('G3+Bb3+Eb4 F3+Ab3+Bb3+D4 Eb3+G3+C4 F3+G3+D4 F3+Ab3+D4 Eb3+G3+C4 F3+Ab3+B3+D4 Eb3+G3+C4', humta, takt: 25);
  pizz.begleite('Eb3+G3 Eb3+Ab3 Eb3+A3 Eb3+Bb3 Eb3+A3 Eb3+Ab3 F3+Ab3+D4 F3+G3+D4', ['2:.4@.36'], takt: 33);
  pizz.begleite('Eb3+G3 Eb3+Ab3 Eb3+A3 E3+G3+C4 F3+Ab3+C4 F3+B3+D4 F3+B3+D4 r', humta, takt: 41);

  final cel = p.stimme('celesta', klang: celesta, pegel: -23.5, hall: 0.32, lage: 0.25, locker: 0.008);
  const thema = 'C5:1 Eb5:1 B5:1@.75 | ';
  cel.spiele('$thema G5:2 r:.5 F#5:.5@.45 | F5:1 Ab5:.5 G5:.5 D5:1 | F5:1 D5:1 B4:1 | $thema C6:2 Ab5:1 | F5:1 D5:.5 F5:.5 Ab5:1 | G5:2 r:1 |', v: 0.62);
  cel.spiele('$thema G5:1 F#5:.5 G5:.5 Eb5:1 | F5:1 Ab5:.5 G5:.5 D5:1 | F5:1 D5:1 B4:1 | Ab5:1 G5:.5 Ab5:.5 C6:1 | F5:1 Ab5:1 Db6:1@.8 | B5:1 G5:.5 F5:.5 D5:1 | C5:2 r:1 |', takt: 9, v: 0.65);
  cel.spiele('r:3 | r:1 F5:.5 Ab5:.5 D6:1 | r:3 | r:1 G5:.5 B5:.5 F6:1@.5 | r:3 | r:1 G5:.5 Bb5:.5 Eb6:1 | r:3 | r:.5 G5:.5 B5:.5 D6:.5 F6:.5 G6:.5 |', takt: 17, v: 0.42);
  cel.spiele('G5:1.5 Bb5:.5 Eb6:1 | D6:1 Bb5:.5 Ab5:.5 F5:1 | Eb5:1 G5:1 C6:1 | B5:1 D6:.5 B5:.5 G5:1 | D6:1 C6:.5 D6:.5 F6:1 | Eb6:1 D6:.5 C6:.5 G5:1 | Ab5:1 B5:1 D6:1 | C6:2 r:1 |', takt: 25, v: 0.6);
  cel.spiele('r:1 C5:.5 G5:.5 Eb5:.5 G5:.5 | r:1 C5:.5 Ab5:.5 Eb5:.5 Ab5:.5 | r:1 C5:.5 A5:.5 Eb5:.5 A5:.5 | r:1 C5:.5 Bb5:.5 Eb5:.5 Bb5:.5 | r:1 C5:.5 A5:.5 Eb5:.5 A5:.5 | r:1 C5:.5 Ab5:.5 Eb5:.5 Ab5:.5 | r:1 D5:.5 Ab5:.5 F5:.5 Ab5:.5 | r:1 D5:.5 G5:.5 F5:.5 G5:.5 |', takt: 33, v: 0.34);
  cel.spiele('r:3 | r:1 Ab5:.5 C6:.5 Eb6:1 | r:3 | r:1 E5:.5 G5:.5 Bb5:1 | r:3 | r:1 F5:.5 Ab5:.5 B5:1 | r:3 | r:1 B5:.5 Ab5:.5 F5:.5 D5:.5 |', takt: 41, v: 0.42);

  final kla = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24.5, hall: 0.26, lage: -0.2, locker: 0.012, kette: [() => Filter.tief(5200)]);
  const wB = 'G4:1.5 Bb4:.5 Eb5:1 | D5:1 Bb4:.5 Ab4:.5 F4:.8 r:.2 | Eb4:1 G4:1 C5:1 | B4:1 D5:.5 B4:.5 G4:.8 r:.2 | ';
  kla.spiele('$wB C5:1.5 Eb5:.5 Ab5:1 | G5:1 Eb5:.5 D5:.5 Bb4:.8 r:.2 | A4:1 C5:1 F#5:1 | G5:2 r:1 |', takt: 17, v: 0.6);
  kla.spiele('Eb4:1.5 G4:.5 Bb4:1 | Ab4:1 F4:.5 D4:.5 Bb3:.8 r:.2 | C4:1 Eb4:1 G4:1 | F4:1 B3:1 D4:.8 r:.2 | F4:1.5 Ab4:.5 D5:1 | C5:1 G4:1 Eb4:.8 r:.2 | F4:1 D4:1 B3:1 | C4:2 r:1 |', takt: 25, v: 0.5);

  final th = p.stimme('theremin', linie: LinienArt.theremin, pegel: -23.5, hall: 0.5, lage: 0.05, locker: 0.02);
  th.spiele('G4:3 | Ab4:3 | A4:2 C5:1 | Bb4:2.6 r:.4 | A4:1 Eb5:2 | D5:1 C5:1.6 r:.4 | F5:1.5 D5:.5 Ab4:1 | B4:2.5 r:.5 |', takt: 33, v: 0.55);
  th.spiele('C5:1 Eb5:1 B5:1@.7 | C6:2 Ab5:1 | A5:1.5 G5:.5 Eb5:1 | E5:1.7 r:.3 G5:1 | F5:2.6 r:.4 | D5:1 F5:1 B5:1@.7 | G5:2.8 r:.2 | r:3 |', takt: 41, v: 0.6);

  final org = p.stimme('orgel', klang: orgel, pegel: -30, hall: 0.3, kette: [() => Filter.tief(1400)]);
  org.begleite('C3+Eb3+G3 C3+Eb3+Ab3 C3+Eb3+A3 C3+Eb3+Bb3 C3+Eb3+A3 C3+Eb3+Ab3 C3+F3+Ab3+D4 B2+F3+G3+D4', ['0:3'], takt: 33, v: 0.5);
  org.begleite('C3+Eb3+G3 C3+Eb3+Ab3 C3+Eb3+A3 Bb2+E3+G3+C4 Ab2+F3+C4 Ab2+F3+B3+D4 G2+F3+B3+D4 G2+F3+B3+D4', ['0:3'], takt: 41, v: 0.52);

  // Spannung: zitternde Streicher, Chor, Pauke und eine tiefe Klavieroktave.
  final zit = p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -25, hall: 0.28, lage: -0.15);
  const zA = 'Eb4+G4 C4+Eb4 C4+D4 B3+F4 C4+Eb4 C4+Eb4 D4+F4 B3+F4';
  zit.begleite(zA, ['0:3'], v: 0.45);
  zit.begleite('Eb4+G4 C4+Eb4 C4+D4 B3+F4 C4+Ab4 Db4+Ab4 B3+F4 C4+Eb4', ['0:3'], takt: 9, v: 0.5);
  zit.begleite('Bb3+Eb4 Ab3+D4 G3+Eb4 G3+D4 Ab3+Eb4 G3+Eb4 A3+F#4 B3+G4', ['0:3'], takt: 17, v: 0.5);
  zit.begleite('Bb3+Eb4 Ab3+D4 G3+Eb4 G3+D4 Ab3+D4 G3+Eb4 Ab3+B3+F4 C4+Eb4+G4', ['0:3'], takt: 25, v: 0.55);
  zit.begleite('G3+C4 Ab3+C4 A3+C4 Bb3+C4 A3+C4 Ab3+C4 Ab3+D4 G3+B3', ['0:3'], takt: 33, v: 0.5);
  zit.begleite('G4+C5 Ab4+C5 A4+C5 G4+E5 Ab4+F5 Ab4+B4+F5 G4+B4+F5 G4+B4+D5+F5', ['0:3'], takt: 41, v: 0.62);
  final cho = p.stimme('chor', klang: chorUh, stamm: 'spannung', pegel: -27, hall: 0.5);
  cho.begleite('Eb4+G4 C4+G4 C4+F4 B3+F4 C4+G4 C4+Ab4 D4+Ab4 D4+G4 Eb4+G4 C4+G4 C4+F4 B3+F4 C4+Ab4 Db4+Ab4 B3+F4 C4+G4', ['0:3'], v: 0.5);
  cho.begleite('Bb3+Eb4 Bb3+D4 C4+Eb4 B3+D4 C4+Eb4 Bb3+Eb4 A3+F#4 B3+G4 Bb3+Eb4 Bb3+D4 C4+Eb4 B3+D4 C4+F4 C4+Eb4 B3+F4 C4+G4', ['0:3'], takt: 17, v: 0.5);
  cho.begleite('C4+G4 C4+Ab4 C4+A4 C4+Bb4 C4+A4 C4+Ab4 D4+Ab4 D4+G4', ['0:2.9'], takt: 33, v: 0.6);
  cho.begleite('G4+Eb5 Ab4+Eb5 A4+Eb5 G4+E5 F4+C5 F4+D5 G4+D5 r', ['0:2.9'], takt: 41, v: 0.7);
  final pau = p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -27, hall: 0.3, lage: 0.2);
  pau.muster('6.. ... 5.. ..4', anzahl: 32, takteJeMuster: 4, ton: 'C2');
  pau.muster('7.5', takt: 33, anzahl: 12, ton: 'C2');
  pau.muster('7.7 6.7 888 9..', takt: 45, anzahl: 4, takteJeMuster: 4, ton: 'G2');
  final kl = p.stimme('klavier', klang: pedalklavier, stamm: 'spannung', pegel: -26, hall: 0.35, lage: -0.2);
  for (final t in [1, 9]) {
    kl.spiele('C2+C3:1@.7 Eb3:1@.4 B3:1@.48 | G3:3@.42 | r:3 | r:3 |', takt: t);
  }
  kl.spiele('C2+C3:3 | r:3 | r:3 | G1+G2:3 |', takt: 33, v: 0.65);
  kl.spiele('C2+C3:3 | r:3 | r:3 | Bb1+Bb2:3 | Ab1+Ab2:3 | r:3 | G1+G2:3 | G1+G2:3 |', takt: 41, v: 0.7);
  final tam = p.stimme('tamtam', klang: tamtam, stamm: 'spannung', pegel: -36, hall: 0.3);
  tam.muster('7..', takt: 1, anzahl: 1);
  tam.muster('8..', takt: 33, anzahl: 1);
  final wir = p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -38, hall: 0.2);
  wir.spiele('A4:6@.7 |', takt: 31);
  wir.spiele('A4:6@.8 |', takt: 47);
  return p;
}
