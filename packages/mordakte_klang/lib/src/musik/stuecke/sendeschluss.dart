import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Sendeschluss 1961: „Bitte warten“ in f-Moll. Krimi-Swing eines
/// Studioorchesters: Der Bass läuft das Motiv (F As E C), Blech und Trompete
/// antworten. In der Mitte klingt das Pausenzeichen des Senders.
Partitur sendeschluss() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 40, swing: 0.62, raum: Raum.saal, samen: 91, glanz: 1);

  // Über dem Grundton in der Melodie steht die Sexte statt der großen Septime.
  const fm = 'Ab3+C4+E4+G4', fm6 = 'Ab3+C4+D4+G4', bbm = 'Ab3+Db4+F4+C5', db9 = 'F3+B3+Eb4+Ab4', c7 = 'E3+Bb3+Db4+G4';

  final bass = p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.06, locker: 0.005);
  const r1 = 'F2:1 Ab2:1 E2:1 C2:1', r2 = 'F2:1.5 C2:.5 D2:1 E2:1';
  const bb = 'Bb1:1 Db2:1 F2:1 Ab2:1', des = 'Db2:1 F2:1 Ab2:1 B1:1', ce = 'C2:1 E2:1 G2:1 Bb1:1';
  bass.spiele('$r1 | $r2 | $r1 | $r2 |', v: 0.7);
  bass.spiele('$r1 | $r2 | $bb | $r2 | $des | $ce | $r1 | C2:1 Db2:1 D2:1 E2:1 |', takt: 5, v: 0.72);
  bass.spiele('$r1 | $r2 | $bb | $r2 | $des | $ce | $r1 | $r2 |', takt: 13, v: 0.75);
  bass.spiele('Ab1:2 Eb2:2 | F2:2 C2:2 | Bb1:2 F2:2 | Eb2:2 Bb1:1 Db2:1 | Ab1:2 C2:2 | Db2:2 Ab1:2 | G1:2 Db2:2 | C2:1 E2:1 G2:1 Bb2:1 |', takt: 21, v: 0.58);
  bass.spiele('$r1 | $r2 | $bb | $r2 | $des | $ce | $r1 | Db2:1 Ab1:1 C2:1 G1:1 |', takt: 29, v: 0.8);
  bass.spiele('$r1 | $des | C2:1 G1:1 Bb1:1 Db2:1 | C2:1 Db2:1 D2:1 E2:1 |', takt: 37, v: 0.72);

  final vib = p.stimme('vibraphon', klang: vibraphon, pegel: -25.5, hall: 0.3, lage: -0.3, nach: (b) => b.tremolo(5.4, 0.35));
  const schlag = ['1.5:2.2@.5', '0:.5@.45 2.5:1.4@.52'];
  vib.begleite('$fm $fm $fm $fm $fm $fm $bbm $fm $db9 $c7 $fm6 $c7 $fm $fm $bbm $fm $db9 $c7 $fm6 $fm', schlag);
  vib.begleite('$fm $fm $bbm $fm $db9 $c7 $fm6 $db9/$c7 $fm $db9 $c7 $c7', schlag, takt: 29, v: 0.6);

  final tro = p.stimme('trompete', linie: LinienArt.trompete, pegel: -22.5, hall: 0.34, lage: 0.12, locker: 0.012, kette: [() => Filter.hoch(190), () => Filter.hochRegal(6000, -4)]);
  tro.spiele(
      'r:1 F4:.5 Ab4:.5 E5:2@.8 | C5:2.4 r:1.6 | r:1 Db5:.5 F5:.5 Eb5:1@.75 Db5:1 | C5:.5 Ab4:.5 G4:1.5 r:1.5 | '
      'r:.5 Eb5:.5 F5:.5 Eb5:.5 B4:1 Ab4:1 | Bb4:.5 G4:.5 E4:1 Db5:1@.7 C5:1 | F4:2.6 r:1.4 | r:4 |',
      takt: 5,
      v: 0.6);
  tro.spiele(
      'r:1 F4:.5 Ab4:.5 E5:1.5@.85 G5:.5 | E5:1 C5:1.4 r:1.6 | r:1 Db5:.5 F5:.5 Ab5:1@.85 F5:1 | E5:.5 C5:.5 Ab4:1.5 r:1.5 | '
      'r:.5 F5:.5 Ab5:.5 F5:.5 Eb5:1 B4:1 | Db5:.5 Bb4:.5 G4:1 E4:1 G4:1 | F4:3 r:1 | r:4 |',
      takt: 13,
      v: 0.66);
  tro.spiele(
      'r:.5 C5:.5 F5:.5 Ab5:.5 G5:1@.85 E5:1 | C5:2.5 r:1.5 | r:.5 F5:.5 Ab5:.5 C6:.5@.88 Bb5:1 F5:1 | G5:.5 E5:.5 C5:1.5 r:1.5 | '
      'r:.5 Ab5:.5 F5:.5 Eb5:.5 B4:1 Ab4:1 | E5:.5 Db5:.5 Bb4:1 G4:1 Bb4:1 | F4:2.5 r:1.5 | r:4 |',
      takt: 29,
      v: 0.7);

  final ble = p.stimme('blech', klang: blech, pegel: -25, hall: 0.22, lage: 0.25, locker: 0.006);
  const f69 = 'Ab3+D4+G4+C5';
  ble.spiele('r:2.5 $f69:.4@.65 r:.6 $f69:.4@.75 r:.1 | r:4 | r:2.5 $f69:.4@.65 r:.6 $f69:.4@.75 r:.1 | r:1.5 $f69:2@.4 r:.5 |', takt: 1, v: 0.6);
  ble.spiele(
      'r:4 | r:2.5 $f69:.4@.7 r:.6 $f69:.4@.8 r:.1 | r:4 | r:2.5 $f69:.4@.7 r:.6 $f69:.4@.8 r:.1 | $db9:3.4@.5 r:.6 | r:1 $c7:.4@.75 r:1.1 $c7:1@.7 r:.5 | r:4 | r:1.5 $f69:.4@.8 r:1.1 $f69:.9@.85 r:.1 |',
      takt: 13);
  ble.spiele(
      'r:2.5 $f69:.4@.7 r:1.1 | r:2.5 $f69:.4@.78 r:.6 $f69:.4@.85 r:.1 | $bbm:3@.5 r:1 | r:2.5 $f69:.4@.78 r:.6 $f69:.4@.85 r:.1 | $db9:3.4@.6 r:.6 | r:1 $c7:.4@.8 r:1.1 $c7:1@.75 r:.5 | r:4 | $db9:1.8@.75 r:.2 $c7:1.8@.8 r:.2 |',
      takt: 29);
  ble.spiele('r:4 | r:2.5 $db9:.4@.6 r:1.1 | r:4 | r:2.5 $c7:.4@.6 r:1.1 |', takt: 37);

  final org = p.stimme('orgel', klang: orgel, pegel: -28.5, hall: 0.25, lage: -0.15, nach: (b) => b
    ..chor(tiefe: 0.0016, hz: 5.8, mix: 0.4)
    ..tremolo(5.8, 0.28));
  org.begleite('C4+Eb4+Bb4 C4+Eb4+Ab4 Db4+F4+Ab4 Db4+G4+Bb4 C4+Eb4+Bb4 C4+F4+Ab4 Db4+F4+Bb4 Db4+E4+Bb4', ['0:3.8'], takt: 21, v: 0.45);
  org.begleite('C4+E4+G4 C4+D4+G4 Db4+F4+Ab4 C4+D4+G4 B3+Eb4+F4 Bb3+Db4+E4 Ab3+C4+G4', ['0:3.6'], takt: 29, v: 0.5);
  org.begleite('B3+F4+Ab4/Bb3+E4+G4', ['0:1.7 2:1.7'], takt: 36, v: 0.5);

  // Das Pausenzeichen: vier Töne, freundlich und viel zu ruhig.
  final cel = p.stimme('celesta', klang: celesta, pegel: -24, hall: 0.4, lage: 0.2, locker: 0.003);
  cel.spiele('Eb5:1 Ab5:1 C6:1 G5:1 | Ab5:3 r:1 | Db5:1 F5:1 Ab5:1 C6:1 | Bb5:3 r:1 | C6:1 G5:1 Ab5:1 Eb5:1 | F5:3 r:1 | Db5:1 F5:1 Bb5:1 G5:1 | E5:3 r:1 |', takt: 21, v: 0.6);
  cel.spiele('r:4 | r:4 | Db5:1 E5:1 Bb5:1 G5:1 | E5:3@.4 r:1 |', takt: 37, v: 0.45);

  for (final (takt, zahl) in const [(1, 20), (29, 12)]) {
    p.stimme('ride$takt', klang: ride, pegel: -33, hall: 0.12, lage: 0.35, locker: 0.004).muster('6.646.65', takt: takt, anzahl: zahl);
    p.stimme('besen$takt', klang: besenTipp, pegel: -32.5, hall: 0.1, lage: -0.05, locker: 0.004).muster('..4...43 ..4..3.5', takt: takt, anzahl: zahl, takteJeMuster: 2);
  }
  p.stimme('hihat', klang: hihatFuss, pegel: -36, hall: 0.06, lage: -0.2).muster('.6.6', anzahl: 40);
  p.stimme('kreis', klang: besenKreis, pegel: -34, hall: 0.12).muster('5.4.', takt: 21, anzahl: 8, dauer: 1.9);
  p.stimme('kick', klang: grossetrommel, pegel: -31, hall: 0.08).muster('5... ...3', anzahl: 40, takteJeMuster: 2);

  // --- Spannung: Fernschreiber, Testton, tiefes Blech, Streicher ---------------
  final fern = p.stimme('fernschreiber', klang: randschlag, stamm: 'spannung', pegel: -33.5, hall: 0.14, lage: -0.5, locker: 0.001, kette: [() => Filter.hoch(700)]);
  fern.muster('43324332 4.324.32 43324332 43.243.2', anzahl: 40, takteJeMuster: 2, ton: 'E5');
  final test = p.stimme('testton', klang: testton, stamm: 'spannung', pegel: -35, hall: 0.1, lage: 0.1);
  test.spiele('C6:32 |', takt: 21, v: 0.6);
  final piz = p.stimme('pizzicato', klang: pizzicato, stamm: 'spannung', pegel: -25, hall: 0.25, lage: 0.25, locker: 0.004);
  const pz = 'F3+Ab3+C4 F3+Ab3+C4 F3+Bb3+Db4 F3+Ab3+C4 F3+Ab3+B3 E3+G3+Bb3 F3+Ab3+C4 F3+Ab3+C4';
  piz.zerlege('F3+Ab3+C4 F3+Ab3+C4 F3+Ab3+C4 F3+Ab3+C4', '0.12.121', v: 0.45);
  piz.zerlege(pz, '0.12.121', takt: 5, v: 0.48);
  piz.zerlege(pz, '01210121', takt: 13, v: 0.52);
  piz.zerlege('Eb3+Ab3+C4 F3+Ab3+C4 F3+Bb3+Db4 Eb3+G3+Bb3 Eb3+Ab3+C4 F3+Ab3+Db4 F3+G3+Db4 E3+G3+Bb3', '0..1..2.', takt: 21, v: 0.42);
  piz.zerlege(pz, '01210121', takt: 29, v: 0.6);
  piz.zerlege('F3+Ab3+C4 F3+Ab3+B3 E3+G3+Bb3 E3+G3+Bb3', '01210121', takt: 37, v: 0.55);
  final pos = p.stimme('posaunen', klang: blech, stamm: 'spannung', pegel: -26, hall: 0.25, lage: -0.25, locker: 0.01);
  pos.spiele('C3+Ab3:3.5@.4 r:.5 | r:4 | Db3+Ab3:3.5@.45 r:.5 | r:4 | Db3+F3:3.5@.45 r:.5 | Bb2+E3:3.5@.5 r:.5 | C3+Ab3:3.5@.45 r:.5 | r:4 |', takt: 13);
  pos.spiele('C3+Ab3:3.5@.55 r:.5 | Ab2+E3:1@.6 r:3 | Bb2+F3:3.5@.55 r:.5 | Ab2+E3:1@.6 r:3 | Db3+F3:3.5@.6 r:.5 | Bb2+E3:3.5@.65 r:.5 | C3+Ab3:3.5@.55 r:.5 | Db3+F3:1.8@.7 r:.2 Bb2+E3:1.8@.75 r:.2 |', takt: 29);
  pos.spiele('C3+Ab3:3.5@.5 r:.5 | Db3+F3:3.5@.5 r:.5 | Bb2+E3:8@.55 |', takt: 37);
  final zit = p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -26.5, hall: 0.3, lage: 0.1);
  zit.begleite('C5+E5 C5+E5 C5+E5 C5+E5', ['0:4'], v: 0.4);
  zit.begleite('G4+C5 G4+C5 Bb4+F5 C5+E5 Ab4+B4 G4+Bb4 G4+C5 C5+E5', ['0:4'], takt: 13, v: 0.48);
  zit.begleite('C5+E5 C5+E5 F5+Ab5 C5+E5 Eb5+Ab5 E5+G5 C5+G5 Db5', ['0:4'], takt: 29, v: 0.6);
  final pau = p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -26.5, hall: 0.25, lage: 0.2);
  pau.muster('7..4 5...', takt: 1, anzahl: 20, ton: 'F2', takteJeMuster: 2);
  pau.muster('5... ....', takt: 21, anzahl: 6, ton: 'Ab2', takteJeMuster: 2);
  pau.muster('5.6. 6777', takt: 27, anzahl: 2, ton: 'C2', takteJeMuster: 2);
  pau.muster('7..5 6..6', takt: 29, anzahl: 8, ton: 'F2', takteJeMuster: 2);
  pau.muster('6..5 6777', takt: 39, anzahl: 2, ton: 'C2', takteJeMuster: 2);
  final kl = p.stimme('klavier', klang: barklavier, stamm: 'spannung', pegel: -26, hall: 0.18, lage: -0.3);
  kl.spiele('F2+F3:1 Ab2+Ab3:1 E2+E3:1 C2+C3:1 | r:4 | F2+F3:1 Ab2+Ab3:1 E2+E3:1 C2+C3:1 | r:4 |', v: 0.5);
  kl.spiele('F2+F3:1 Ab2+Ab3:1 E2+E3:1 C2+C3:1 | r:4 | Bb1+Bb2:1 Db2+Db3:1 F2+F3:1 Ab2+Ab3:1 | r:4 | Db2+Db3:2 B1+B2:2 | C2+C3:2 Bb1+Bb2:2 | F2+F3:1 Ab2+Ab3:1 E2+E3:1 C2+C3:1 | r:4 |', takt: 29, v: 0.66);
  final wir = p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -36, hall: 0.2);
  wir.spiele('A4:4@.6 |', takt: 20);
  wir.spiele('A4:4@.7 |', takt: 28);
  wir.spiele('A4:8@.8 |', takt: 39);
  return p;
}
