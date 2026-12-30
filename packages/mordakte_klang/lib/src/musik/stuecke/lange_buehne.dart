import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Drei Stücke mehr für die langen Kapitel in „Sendeschluss“.

/// Sendeschluss „Ein Viereck aus Klebeband“ in e-Moll: Kühler Jazz für Leute, die auf leeren Stühlen sitzen, damit die Kamera
/// etwas zu sehen hat. Das Viereck am Boden hat vier Ecken, der Takt hat fünf.
Partitur klebebandViereck() {
  final p = Partitur(tempo: 168, zaehler: 5, takte: 48, raum: Raum.saal, samen: 1151, glanz: 1);
  const akk = 'G3+B3+E4 G3+B3+E4 G3+C4+E4 G3+B3+E4 G3+C4+E4 F#3+B3+D4 F#3+A3+C4 A3+B3+D#4';
  const teil = 'B3+D4+G4 A3+D4+F#4 G3+C4+E4 B3+D4+G4 A3+C4+E4 G3+B3+E4 F#3+A3+C4 A3+B3+D#4';
  const e = 'E2:1.4 r:.6 B2:.9 r:.1 E3:.9 r:.1 B2:.9 r:.1', a = 'A2:1.4 r:.6 E3:.9 r:.1 A2:.9 r:.1 E3:.9 r:.1', c = 'C3:1.4 r:.6 G2:.9 r:.1 C3:.9 r:.1 G2:.9 r:.1';
  const h = 'B2:1.4 r:.6 F#2:.9 r:.1 B2:.9 r:.1 F#2:.9 r:.1', fis = 'F#2:1.4 r:.6 C3:.9 r:.1 F#3:.9 r:.1 C3:.9 r:.1', g = 'G2:1.4 r:.6 D3:.9 r:.1 G2:.9 r:.1 B2:.9 r:.1', d = 'D3:1.4 r:.6 A2:.9 r:.1 D3:.9 r:.1 A2:.9 r:.1';
  const bass = '$e | $e | $a | $e | $c | $h | $fis | $h |', bassTeil = '$g | $d | $c | $g | $a | $e | $fis | $h |';
  const lied = 'r:.5 B4:.5 E5:.5 G5:.5 F#5:1 E5:.5 B4:1 r:.5 | D5:.5 E5:1 D5:.5 B4:1 r:2 | r:.5 A4:.5 C5:.5 E5:.5 G5:1 E5:.5 C5:1 r:.5 | B4:.5 C5:.5 B4:.5 G4:.5 E4:2 r:1 | '
      'r:.5 G4:.5 C5:.5 E5:.5 B5:1 G5:.5 E5:1 r:.5 | A5:.5 F#5:1 D5:.5 B4:2 r:1 | r:.5 C5:.5 E5:.5 F#5:.5 A5:1 G5:.5 F#5:.5 E5:.5 r:.5 | D#5:1.5 F#5:.5 B4:2 r:1 |';
  const weit = 'D5:1.5 B4:.5 G4:1 D5:1 G5:1 | F#5:2 D5:1 A4:1.6 r:.4 | E5:1.5 C5:.5 G4:1 E5:1 G5:1 | D5:2.6 r:2.4 | C5:1.5 E5:.5 A5:1 G5:1 E5:1 | B4:1.5 E5:.5 G5:1 F#5:1 E5:1 | A5:1.5 F#5:.5 E5:1 C5:1 A4:1 | F#5:1.5 D#5:.5 B4:2 r:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.1, locker: 0.008)
    ..spiele('$e | $e | $e | $e | $e | $e | $e | $e |', v: 0.48)
    ..spiele(bass, takt: 9, v: 0.52)
    ..spiele(bass, takt: 17, v: 0.52)
    ..spiele(bassTeil, takt: 25, v: 0.5)
    ..spiele(bass, takt: 33, v: 0.54)
    ..spiele('$e | $e | $e | $e | $e | $e | $e | $e |', takt: 41, v: 0.46);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.16, lage: -0.25, locker: 0.01)
    ..begleite('G3+B3+E4 G3+B3+E4 F#3+B3+D4 G3+B3+E4', const ['1.5:.4@.36 3:.8@.38'], takt: 5, v: 0.38)
    ..begleite(akk, const ['1.5:.4@.38 3:.8@.4', '1.5:.4@.36 3:.4@.36 4:.4@.34'], takt: 9, v: 0.4)
    ..begleite(akk, const ['1.5:.4@.4 3:.8@.42', '1.5:.4@.38 3:.4@.38 4:.4@.36'], takt: 17, v: 0.42)
    ..begleite(teil, const ['0:1.8@.36 3:1.6@.36'], takt: 25, v: 0.38)
    ..begleite(akk, const ['1.5:.4@.4 3:.8@.42', '1.5:.4@.38 3:.4@.38 4:.4@.36'], takt: 33, v: 0.42)
    ..begleite('G3+B3+E4 G3+B3+E4 F#3+B3+D4 G3+B3+E4', const ['1.5:.4@.34 3:.8@.36'], takt: 41, v: 0.36);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.26, lage: 0.08, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.52)
    ..spiele('r:3 G4:1 E4:1 | r:5 | r:3 E4:1 C4:1 | r:5 | r:3 G4:1 E4:1 | r:5 | r:3 A4:1 C5:1 | B4:2.6 r:2.4 |', takt: 17, v: 0.36)
    ..spiele(lied, takt: 33, v: 0.54);
  p.stimme('vibraphon', klang: vibraphon, pegel: -22.5, hall: 0.32, lage: 0.25, locker: 0.01)
    ..spiele(lied, takt: 17, v: 0.46)
    ..spiele(weit, takt: 25, v: 0.44)
    ..spiele('r:3 E5:1 B5:1 | r:5 | r:3 D5:1 A5:1 | r:5 |', takt: 41, v: 0.36);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.34, lage: -0.1, locker: 0.016)
    .spiele('G3:4.6 r:.4 | F#3:4.6 r:.4 | E3:4.6 r:.4 | D3:4.6 r:.4 | E3:4.6 r:.4 | G3:4.6 r:.4 | A3:4.6 r:.4 | F#3:4 r:1 |', takt: 25, v: 0.42);
  p.stimme('ride', klang: ride, pegel: -34, hall: 0.2, lage: 0.2, locker: 0.006)
    .muster('5..45.5.4.', anzahl: 40);
  p.stimme('fuss', klang: hihatFuss, pegel: -34, hall: 0.1, lage: 0.2, locker: 0.004)
    .muster('......5...', takt: 5, anzahl: 40);
  // Vier Ecken, mit dem Daumen festgedrückt.
  p.stimme('tipp', klang: besenTipp, pegel: -29, hall: 0.14, lage: -0.15, locker: 0.004)
    ..muster('5..5..5.5.', takt: 1, anzahl: 8)
    ..muster('...4....4.', takt: 9, anzahl: 32)
    ..muster('5..5..5.5.', takt: 41, anzahl: 8);
  return p;
}

/// Sendeschluss „Leere Bügel“ in f-Moll: Auf Zehenspitzen durch die Garderobe. Auf der Stange klappern sieben Bügel aneinander,
/// jedes Mal genau sieben.
Partitur leereBuegel() {
  final p = Partitur(tempo: 120, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1152, glanz: 1);
  const akk = 'Ab3+C4+F4 Ab3+C4+F4 G3+Bb3+E4 Ab3+C4+F4 Bb3+Db4+F4 Ab3+C4+F4 G3+B3+F4 G3+Bb3+E4';
  const trio = 'Ab3+C4+Eb4 Ab3+C4+Eb4 G3+Db4+Eb4 G3+Db4+Eb4 Ab3+Db4+F4 Ab3+B3+F4 Ab3+C4+Eb4 G3+Bb3+E4';
  const bass = 'F2:.4 r:1.6 C3:.4 r:1.6 | F2:.4 r:1.6 Ab2:.4 r:1.6 | C3:.4 r:1.6 G2:.4 r:1.6 | F2:.4 r:1.6 C3:.4 r:1.6 | Bb2:.4 r:1.6 F2:.4 r:1.6 | F2:.4 r:1.6 C3:.4 r:1.6 | G2:.4 r:1.6 D3:.4 r:1.6 | C3:.4 r:.6 Bb2:.4 r:.6 G2:.4 r:.6 E2:.4 r:.6 |';
  const lied = 'F4:.4 r:.6 Ab4:.4 r:.6 C5:.4 r:.1 B4:.4 r:.1 C5:.7 r:.3 | Db5:.4 r:.1 C5:.4 r:.1 Ab4:.4 r:.6 F4:.7 r:1.3 | E4:.4 r:.6 G4:.4 r:.6 Bb4:.4 r:.1 A4:.4 r:.1 Bb4:.7 r:.3 | C5:.4 r:.1 Bb4:.4 r:.1 Ab4:.4 r:.6 F4:.7 r:1.3 | '
      'Bb4:.4 r:.6 Db5:.4 r:.6 F5:.4 r:.1 E5:.4 r:.1 F5:.7 r:.3 | Ab5:.4 r:.1 G5:.4 r:.1 F5:.4 r:.6 C5:.7 r:1.3 | D5:.4 r:.1 F5:.4 r:.1 D5:.4 r:.1 B4:.4 r:.1 G4:1 B4:.7 r:.3 | C5:1.2 r:.8 E4:.4 r:1.6 |';
  const weit = 'C5:1.5 Db5:.5 Eb5:1 Ab5:1 | G5:1.5 F5:.5 Eb5:1.5 r:.5 | Bb4:1.5 C5:.5 Db5:1 G5:1 | F5:1.5 Eb5:.5 Db5:1.5 r:.5 | Db5:1 F5:1 Ab5:1.5 F5:.5 | D5:1 F5:1 Ab5:1.5 r:.5 | Eb5:1 C5:1 Ab4:1 F5:1 | E5:1.5 G5:.5 C5:1.5 r:.5 |';
  const buegel = 'r:4 | r:4 | r:4 | r:.5 Ab5:.5 C6:.5 Ab5:.5 F6:.5 C6:.5 Ab5:.5 C6:.5 |';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.08, locker: 0.004)
    ..spiele('F2:.4 r:1.6 C3:.4 r:1.6 | F2:.4 r:1.6 C3:.4 r:1.6 | F2:.4 r:1.6 C3:.4 r:1.6 | F2:.4 r:3.6 |', v: 0.46)
    ..spiele(bass, takt: 5, v: 0.5)
    ..spiele(bass, takt: 13, v: 0.52)
    ..spiele('Ab2:.9 r:1.1 Eb3:.9 r:1.1 | Ab2:.9 r:1.1 C3:.9 r:1.1 | Eb3:.9 r:1.1 Bb2:.9 r:1.1 | Eb3:.9 r:1.1 G2:.9 r:1.1 | Db3:.9 r:1.1 Ab2:.9 r:1.1 | D3:.9 r:1.1 Ab2:.9 r:1.1 | Eb3:.9 r:1.1 Ab2:.9 r:1.1 | C3:.9 r:1.1 G2:.9 r:1.1 |', takt: 21, v: 0.5)
    ..spiele(bass, takt: 29, v: 0.52)
    ..spiele('F2:.4 r:3.6 | r:4 | F2:.4 r:3.6 | r:4 |', takt: 37, v: 0.42)
    ..spiele(bass, takt: 41, v: 0.54);
  p.stimme('zupfer', klang: pizzicato, pegel: -25.5, hall: 0.18, lage: -0.3, locker: 0.005)
    ..begleite(akk, const ['1:.3@.4 3:.3@.42'], takt: 5, v: 0.42)
    ..begleite(akk, const ['1:.3@.42 2.5:.3@.32 3:.3@.44'], takt: 13, v: 0.44)
    ..begleite(trio, const ['1:.3@.38 3:.3@.4'], takt: 21, v: 0.4)
    ..begleite(akk, const ['1:.3@.4 3:.3@.42'], takt: 29, v: 0.42)
    ..begleite(akk, const ['1:.3@.44 2.5:.3@.34 3:.3@.46'], takt: 41, v: 0.46);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -21.5, hall: 0.2, lage: 0.1, locker: 0.008, kette: [() => Filter.hoch(420), () => Filter.hochRegal(4200, -7)])
    ..spiele(lied, takt: 5, v: 0.5)
    ..spiele(weit, takt: 21, v: 0.48)
    ..spiele(lied, takt: 41, v: 0.54);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.22, lage: -0.08, locker: 0.008)
    ..spiele(lied, takt: 13, um: -12, v: 0.54)
    ..spiele(lied, takt: 29, v: 0.46);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.16, lage: -0.2, locker: 0.01)
    ..spiele('r:3 C3:.4 r:.6 | r:3 F3:.4 r:.6 | r:3 E3:.4 r:.6 | r:3 F3:.4 r:.6 | r:3 Db3:.4 r:.6 | r:3 C3:.4 r:.6 | r:3 B2:.4 r:.6 | r:2 C3:.4 r:.6 G2:.4 r:.6 |', takt: 29, v: 0.48)
    // Stehen bleiben. War da was?
    ..spiele('r:1 F3:.4 r:.1 Ab3:.4 r:.1 G3:.7 r:1.3 | r:4 | r:1 F3:.4 r:.1 Ab3:.4 r:.1 B3:.7 r:1.3 | C4:.7 r:3.3 |', takt: 37, v: 0.46);
  p.stimme('buegel', klang: glas, pegel: -27, hall: 0.24, lage: 0.35, locker: 0.012)
    ..spiele(buegel, v: 0.4)
    ..spiele(buegel, takt: 13, v: 0.34)
    ..spiele(buegel, takt: 37, v: 0.42);
  p.stimme('tisch', klang: besenTipp, pegel: -31, hall: 0.12, lage: 0.2, locker: 0.004)
    ..muster('..4...4.', takt: 5, anzahl: 32)
    ..muster('..4...4.', takt: 41, anzahl: 8);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.34, lage: 0, locker: 0.02).begleite(trio, const ['0:3.8'], takt: 21, v: 0.36);
  return p;
}

/// Sendeschluss „Suppe um eins“ in As-Dur: Nach der Sendung sitzt man in der Kantine, und auf einmal ist niemand mehr eine
/// Rolle. Eine Ballade für zwei Tassen.
Partitur suppeUmEins() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 24, raum: Raum.zimmer, samen: 1153, glanz: 1.5);
  const akk = 'G3+C4+Eb4 Ab3+C4+Eb4 Ab3+Db4+F4 G3+Db4+F4 G3+Bb3+Eb4 A3+C4+Eb4 Ab3+Db4+F4 G3+Bb3+Db4';
  const teil = 'Ab3+Db4+F4 Ab3+Db4+E4 Ab3+C4+Eb4 A3+C4+Eb4 Bb3+Db4+F4 G3+Db4+Eb4 Ab3+C4+Eb4 G3+Bb3+Db4';
  const bass = 'Ab2:2.8 r:.2 Eb2:.8 r:.2 | F2:2.8 r:.2 C3:.8 r:.2 | Bb2:2.8 r:.2 F2:.8 r:.2 | Eb2:2.8 r:.2 Bb2:.8 r:.2 | C3:2.8 r:.2 G2:.8 r:.2 | F2:2.8 r:.2 C3:.8 r:.2 | Bb2:2.8 r:.2 F2:.8 r:.2 | Eb2:2.8 r:.2 G2:.8 r:.2 |';
  const lied = 'Eb5:1.5 C5:.5 G4:1 Ab4:1 | C5:2.6 r:.4 Ab4:1 | Db5:1.5 F5:.5 Ab5:1 F5:1 | Eb5:1 Db5:1 Bb4:1.6 r:.4 | G4:1 Bb4:1 Eb5:1.5 D5:.5 | C5:1.5 A4:.5 Eb5:1 C5:1 | Db5:1 C5:1 Bb4:1 F4:1 | G4:2.6 r:1.4 |';
  const weit = 'F5:2 Db5:1 Ab4:1 | E5:1.5 Db5:.5 Ab4:1.6 r:.4 | Eb5:1.5 C5:.5 Ab4:1 C5:1 | A4:1 C5:1 Eb5:1.6 r:.4 | Db5:1 F5:1 Ab5:1.5 F5:.5 | G5:1 Eb5:1 Db5:1 Bb4:1 | C5:2.6 r:1.4 | Bb4:1 G4:1 Eb4:1.6 r:.4 |';
  p.stimme('klavier', klang: filzklavier, pegel: -22, hall: 0.2, lage: -0.12, locker: 0.02)
    ..spiele(lied, v: 0.46)
    ..begleite(teil, const ['0:1.8@.34 2.5:1.2@.28'], takt: 9, v: 0.34)
    ..begleite(akk, const ['0:1.8@.34 2.5:1.2@.28'], takt: 17, v: 0.36);
  p.stimme('epiano', klang: epiano, pegel: -25.5, hall: 0.26, lage: 0.22, locker: 0.016)
    ..begleite(akk, const ['0:3.4@.32'], v: 0.32)
    ..zerlege(teil, '0.1.2.1.', takt: 9, um: 12, v: 0.26)
    ..zerlege(akk, '0.1.2.1.', takt: 17, um: 12, v: 0.28);
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.014)
    ..spiele(bass, v: 0.42)
    ..spiele('Db3:2.8 r:.2 Ab2:.8 r:.2 | Db3:2.8 r:.2 Ab2:.8 r:.2 | C3:2.8 r:.2 Ab2:.8 r:.2 | F2:2.8 r:.2 C3:.8 r:.2 | Bb2:2.8 r:.2 F2:.8 r:.2 | Eb2:2.8 r:.2 Bb2:.8 r:.2 | Ab2:2.8 r:.2 Eb2:.8 r:.2 | Eb2:2.8 r:.2 G2:.8 r:.2 |', takt: 9, v: 0.46)
    ..spiele(bass, takt: 17, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.3, lage: 0.08, locker: 0.02).spiele(weit, takt: 9, um: -12, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.28, lage: 0.1, locker: 0.018)
    ..spiele('r:4 | r:2 F4:1 Eb4:1 | r:4 | r:2 G4:1 F4:1 | r:4 | r:2 A4:1 G4:1 | r:4 | r:2 Bb4:1 Db5:.7 r:.3 |', v: 0.32)
    ..spiele(lied, takt: 17, v: 0.5);
  p.stimme('besen', klang: besenKreis, pegel: -35, hall: 0.12, lage: 0.2).muster('5...4...', anzahl: 24, dauer: 1.8);
  // Der Löffel in der Tasse.
  p.stimme('loeffel', klang: glas, pegel: -32, hall: 0.24, lage: 0.4, locker: 0.03)
    ..spiele('r:4 | r:4 | r:4 | r:2.5 Bb5:.5 Db6:.5 r:.5 | r:4 | r:4 | r:4 | r:2.5 Eb6:.5 Bb5:.5 r:.5 |', v: 0.32)
    ..spiele('r:4 | r:4 | r:4 | r:2.5 Bb5:.5 Db6:.5 r:.5 | r:4 | r:4 | r:4 | r:2.5 Eb6:.5 Bb5:.5 r:.5 |', takt: 17, v: 0.34);
  return p;
}
