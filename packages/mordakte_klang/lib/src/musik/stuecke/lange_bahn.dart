import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Drei Stücke mehr für die langen Kapitel im Nachtexpress.

/// Nachtexpress „Bis an die Fenster“ in a-Moll: Der Zug steht, der Schnee reicht bis an die Scheiben, und im Speisewagen spielt
/// trotzdem jemand Akkordeon. Ein Walzer, in dem kein Rad rollt.
Partitur bisAnDieFenster() {
  final p = Partitur(tempo: 144, zaehler: 3, takte: 64, raum: Raum.zimmer, samen: 1131, glanz: 1.5);
  const am = 'A3+C4+E4', dm = 'A3+D4+F4', e7 = 'G#3+D4+E4', f = 'A3+C4+F4', c = 'G3+C4+E4', g7 = 'G3+B3+F4', a7 = 'G3+C#4+E4', h = 'A3+D4+F4';
  const akk = '$am $am $dm $dm $e7 $e7 $am $am $am $am $dm $dm $h $e7 $am $e7';
  const dur = '$c $c $g7 $g7 $dm $g7 $c $c $a7 $a7 $dm $dm $f $am $e7 $e7';
  const lied = 'E5:1.5 D#5:.5 E5:1 | C5:2 A4:1 | F5:1.5 E5:.5 D5:1 | A4:2.6 r:.4 | G#4:1 B4:1 D5:1 | F5:2 E5:1 | C5:1 D5:1 C5:1 | A4:2.6 r:.4 | '
      'E5:1.5 D#5:.5 E5:1 | A5:2 E5:1 | F5:1 G5:1 A5:1 | F5:2 D5:1 | B4:1 D5:1 F5:1 | E5:1 D5:1 B4:1 | A4:2.6 r:.4 | r:3 |';
  const zweites = 'G4:1 C5:1 E5:1 | G5:2 E5:1 | F5:1 D5:1 B4:1 | G4:2.6 r:.4 | A4:1 D5:1 F5:1 | A5:1 G5:1 F5:1 | E5:2 D5:1 | C5:2.6 r:.4 | '
      'E5:1 G5:1 C#6:1 | Bb5:1 A5:1 G5:1 | F5:2 E5:1 | D5:2.6 r:.4 | A5:1 F5:1 C5:1 | E5:1 C5:1 A4:1 | B4:1 E5:1 G#5:1 | E5:2.6 r:.4 |';
  const bass = 'A2:.8 r:2.2 | E3:.8 r:2.2 | D3:.8 r:2.2 | A2:.8 r:2.2 | E3:.8 r:2.2 | B2:.8 r:2.2 | A2:.8 r:2.2 | E2:.8 r:2.2 | A2:.8 r:2.2 | C3:.8 r:2.2 | D3:.8 r:2.2 | F2:.8 r:2.2 | B2:.8 r:2.2 | E3:.8 r:2.2 | A2:.8 r:2.2 | E2:.8 r:2.2 |';
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.008)
    ..spiele(bass, v: 0.46)
    ..spiele(bass, takt: 17, v: 0.5)
    ..spiele('C3:.8 r:2.2 | G2:.8 r:2.2 | G2:.8 r:2.2 | D3:.8 r:2.2 | D3:.8 r:2.2 | G2:.8 r:2.2 | C3:.8 r:2.2 | G2:.8 r:2.2 | A2:.8 r:2.2 | E3:.8 r:2.2 | D3:.8 r:2.2 | A2:.8 r:2.2 | F2:.8 r:2.2 | A2:.8 r:2.2 | E3:.8 r:2.2 | E2:.8 r:2.2 |', takt: 33, v: 0.5)
    ..spiele(bass, takt: 49, v: 0.52);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -25.5, hall: 0.14, lage: -0.32, locker: 0.012)
    ..begleite(akk, const ['1:.5@.36 2:.5@.32'], v: 0.38)
    ..begleite(akk, const ['1:.5@.38 2:.5@.34'], takt: 17, v: 0.4)
    ..begleite(dur, const ['1:.5@.38 2:.5@.34'], takt: 33, v: 0.4)
    ..begleite(akk, const ['1:.5@.4 2:.5@.36'], takt: 49, v: 0.42);
  p.stimme('akkordeon', klang: akkordeon, pegel: -21.5, hall: 0.2, lage: 0.1, locker: 0.014)
    ..spiele(lied, v: 0.48)
    ..spiele(zweites, takt: 33, v: 0.5)
    ..spiele(lied, takt: 49, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.24, lage: -0.08, locker: 0.012)
    ..spiele(lied, takt: 17, um: -12, v: 0.52)
    ..spiele('r:3 | E4:1 G4:1 C5:1 | r:3 | B4:1 G4:1 F4:.7 r:.3 | r:3 | B4:1 D5:1 G4:1 | r:3 | E4:1 G4:1 E4:.7 r:.3 | r:3 | C#5:1 E5:1 A4:1 | r:3 | F4:1 A4:1 D5:1 | C5:2.6 r:.4 | A4:2.6 r:.4 | G#4:2.6 r:.4 | B4:2.6 r:.4 |', takt: 33, v: 0.36)
    ..spiele('r:3 | r:1 A4:1 C5:1 | r:3 | r:1 F4:1 D4:1 | r:3 | r:1 B4:1 G#4:1 | r:3 | r:1 E4:1 A4:1 | r:3 | r:1 C5:1 E5:1 | r:3 | r:1 A4:1 F4:1 | D4:2.6 r:.4 | E4:2.6 r:.4 | C4:2.6 r:.4 | r:3 |', takt: 49, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23.5, hall: 0.32, lage: 0.26, locker: 0.014)
    .spiele('A4:2.8 r:.2 | C5:2.8 r:.2 | D5:2.8 r:.2 | F5:2.8 r:.2 | E5:2.8 r:.2 | D5:2.8 r:.2 | C5:2.8 r:.2 | E5:2.8 r:.2 | A5:2.8 r:.2 | C6:2.8 r:.2 | A5:2.8 r:.2 | F5:2.8 r:.2 | D5:2.8 r:.2 | B4:2.8 r:.2 | A4:2.6 r:.4 | r:3 |', takt: 49, v: 0.36);
  // Schneeflocken. Sie haben kein Taktgefühl.
  p.stimme('flocken', klang: celesta, pegel: -28.5, hall: 0.42, lage: 0.4, locker: 0.03)
    ..spiele('r:2 A6:.5 r:.5 | r:3 | r:1 F6:.5 r:1.5 | r:3 | r:2 B5:.5 E6:.5 | r:3 | r:3 | r:1.5 C6:.5 E6:.5 r:.5 | r:3 | r:2 E6:.5 r:.5 | r:3 | r:1 D6:.5 r:1.5 | r:3 | r:2 B5:.5 r:.5 | r:3 | E6:.5 C6:.5 A5:.5 r:1.5 |', takt: 17, v: 0.3)
    ..spiele('r:2 A6:.5 r:.5 | r:3 | r:1 F6:.5 r:1.5 | r:3 | r:2 B5:.5 E6:.5 | r:3 | r:3 | r:1.5 C6:.5 E6:.5 r:.5 | r:3 | r:2 E6:.5 r:.5 | r:3 | r:1 D6:.5 r:1.5 | r:3 | r:2 B5:.5 r:.5 | r:3 | E6:.5 C6:.5 A5:.5 r:1.5 |', takt: 49, v: 0.32);
  return p;
}

/// Nachtexpress „Veilchen“ in e-Moll: Ein Tango für einen Geruch, den man kennt, ohne zu wissen, woher. Er kommt immer einen
/// halben Schlag zu früh und ist schon wieder fort, wenn man sich umdreht.
Partitur veilchen() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 1132, glanz: 1);
  const akk = 'G3+B3+E4 G3+B3+E4 A3+C4+E4 F#3+B3+D#4 G3+B3+E4 G3+C4+E4 F#3+A3+C4 F#3+B3+D#4';
  const weich = 'B3+D4+G4 A3+D4+F#4 A3+C4+E4 G3+B3+E4 G3+C4+E4 G3+B3+D4 F#3+A3+C4 F#3+B3+D#4';
  const bass = 'E3:.9 r:.6 E3:.4 r:.1 B2:.9 r:.1 E3:.9 r:.1 | E3:.9 r:.6 E3:.4 r:.1 B2:.9 r:.1 G2:.9 r:.1 | A2:.9 r:.6 A2:.4 r:.1 E3:.9 r:.1 A2:.9 r:.1 | B2:.9 r:.6 B2:.4 r:.1 F#2:.9 r:.1 B2:.9 r:.1 | '
      'E3:.9 r:.6 E3:.4 r:.1 B2:.9 r:.1 E3:.9 r:.1 | C3:.9 r:.6 C3:.4 r:.1 G2:.9 r:.1 C3:.9 r:.1 | F#2:.9 r:.6 F#2:.4 r:.1 C3:.9 r:.1 F#2:.9 r:.1 | B2:.9 r:.6 B2:.4 r:.1 B2:.9 r:.1 D#3:.9 r:.1 |';
  const lied = 'r:.5 B4:.5 E5:.5 G5:.5 D#5:2 | r:.5 B4:.5 E5:.5 F#5:.5 G5:1.6 r:.4 | r:.5 A4:.5 C5:.5 E5:.5 A5:1 G5:.5 F#5:.5 | F#5:2.6 r:1.4 | '
      'r:.5 B4:.5 E5:.5 G5:.5 D#5:2 | r:.5 C5:.5 E5:.5 G5:.5 C6:1.6 r:.4 | A5:1 F#5:.5 E5:.5 C5:1 A4:1 | B4:2.6 r:1.4 |';
  const zug = 'D5:1.5 B4:.5 G4:1.6 r:.4 | F#4:.5 A4:.5 D5:.5 F#5:.5 A5:1.6 r:.4 | G5:1.5 E5:.5 C5:1 A4:1 | B4:2.6 r:1.4 | '
      'E5:1.5 C5:.5 G4:1.6 r:.4 | B4:.5 D5:.5 G5:.5 B5:.5 D5:1.6 r:.4 | C5:1 E5:.5 F#5:.5 A5:1 C5:1 | D#5:2.6 r:1.4 |';
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.1, locker: 0.006)
    ..spiele(bass, v: 0.48)
    ..spiele(bass, takt: 9, v: 0.52)
    ..spiele('G2:.9 r:.6 G2:.4 r:.1 D3:.9 r:.1 G2:.9 r:.1 | D3:.9 r:.6 D3:.4 r:.1 A2:.9 r:.1 D3:.9 r:.1 | A2:.9 r:.6 A2:.4 r:.1 E3:.9 r:.1 A2:.9 r:.1 | E3:.9 r:.6 E3:.4 r:.1 B2:.9 r:.1 E3:.9 r:.1 | '
        'C3:.9 r:.6 C3:.4 r:.1 G2:.9 r:.1 C3:.9 r:.1 | G2:.9 r:.6 G2:.4 r:.1 D3:.9 r:.1 G2:.9 r:.1 | F#2:.9 r:.6 F#2:.4 r:.1 C3:.9 r:.1 F#2:.9 r:.1 | B2:.9 r:.6 B2:.4 r:.1 B2:.9 r:.1 D#3:.9 r:.1 |', takt: 17, v: 0.5)
    ..spiele(bass, takt: 25, v: 0.54)
    ..spiele('E3:.9 r:3.1 | E3:.9 r:3.1 | A2:.9 r:3.1 | B2:.9 r:3.1 | E3:.9 r:3.1 | C3:.9 r:3.1 | F#2:.9 r:3.1 | B2:.9 r:3.1 |', takt: 33, v: 0.42);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.18, lage: -0.25, locker: 0.008)
    ..begleite(akk, const ['0:.4@.42 1.5:.3@.34 2:.4@.4 3:.4@.38'], v: 0.42)
    ..begleite(akk, const ['0:.4@.44 1.5:.3@.36 2:.4@.42 3:.4@.4'], takt: 9, v: 0.44)
    ..begleite(weich, const ['0:.4@.42 1.5:.3@.34 2:.4@.4 3:.4@.38'], takt: 17, v: 0.42)
    ..begleite(akk, const ['0:.4@.46 1.5:.3@.38 2:.4@.44 3:.4@.42'], takt: 25, v: 0.46);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20.5, hall: 0.28, lage: 0.14, locker: 0.012)
    ..spiele(lied, v: 0.52)
    ..spiele(zug, takt: 17, v: 0.46)
    ..spiele(lied, takt: 25, v: 0.56);
  p.stimme('akkordeon', klang: akkordeon, pegel: -23, hall: 0.2, lage: -0.1, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.46)
    ..begleite(weich, const ['0:1.8 2:1.6'], takt: 17, v: 0.34)
    ..spiele('r:3 G5:.5 E5:.5 | r:3 B4:.5 E5:.5 | r:4 | D#5:.5 F#5:.5 B5:.7 r:2.3 | r:3 G5:.5 E5:.5 | r:3 E5:.5 C5:.5 | r:4 | D#5:.5 F#5:.5 A5:.7 r:2.3 |', takt: 25, v: 0.36);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.32, lage: -0.15, locker: 0.016)
    .spiele('G3:3.6 r:.4 | B3:3.6 r:.4 | A3:3.6 r:.4 | F#3:3.6 r:.4 | G3:3.6 r:.4 | E3:3.6 r:.4 | C4:3.6 r:.4 | B3:2.6 r:1.4 |', takt: 25, v: 0.44);
  // Und dann ist nur noch der Duft da.
  p.stimme('duft', klang: celesta, pegel: -25, hall: 0.46, lage: 0.35, locker: 0.02)
    .spiele('r:.5 B5:.5 E6:.5 G6:.5 D#6:1.6 r:.4 | r:4 | r:.5 A5:.5 C6:.5 E6:.5 A6:1.6 r:.4 | r:4 | r:.5 B5:.5 E6:.5 G6:.5 D#6:1.6 r:.4 | r:4 | r:.5 F#5:.5 A5:.5 C6:.5 E6:1.6 r:.4 | r:4 |', takt: 33, v: 0.38);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -23, hall: 0.44, lage: -0.2, locker: 0.02)
    .spiele('r:4 | B4:1.5 G4:.5 E4:1.6 r:.4 | r:4 | D#5:1.5 B4:.5 F#4:1.6 r:.4 | r:4 | G4:1.5 E4:.5 C4:1.6 r:.4 | r:4 | F#4:1.5 A4:.5 B4:1.6 r:.4 |', takt: 33, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.4, lage: 0, locker: 0.02).begleite(akk, const ['0:3.9'], takt: 33, v: 0.36);
  return p;
}

/// Nachtexpress „Er rollt“ in E-Dur: Ein Ruck, ein Klirren, und dann fährt er doch. Swing auf Schienen, mit einem Schaffner in
/// der Klarinette und einer Dampfpfeife, die sich sehr wichtig nimmt.
Partitur erRollt() {
  final p = Partitur(tempo: 152, zaehler: 4, takte: 56, raum: Raum.zimmer, swing: 0.6, samen: 1133, glanz: 1);
  const e6 = 'G#3+C#4+E4', cis = 'G#3+B3+E4', fis = 'A3+C#4+E4', h7 = 'A3+D#4+F#4', a6 = 'A3+C#4+F#4', am6 = 'A3+C4+F#4', gis = 'G#3+D4+F4';
  const akk = '$e6 $cis $fis $h7 $e6 $cis $fis $h7 $e6 $gis $a6 $am6 $e6 $h7 $e6 $h7';
  const mitte = '$a6 $a6 $e6 $e6 $a6 $am6 $h7 $h7';
  const lauf = 'E2:.9 r:.1 G#2:.9 r:.1 B2:.9 r:.1 C#3:.9 r:.1 | C#3:.9 r:.1 B2:.9 r:.1 G#2:.9 r:.1 E2:.9 r:.1 | F#2:.9 r:.1 A2:.9 r:.1 C#3:.9 r:.1 A2:.9 r:.1 | B2:.9 r:.1 A2:.9 r:.1 F#2:.9 r:.1 D#2:.9 r:.1 | ';
  const lauf2 = 'E2:.9 r:.1 G#2:.9 r:.1 B2:.9 r:.1 D3:.9 r:.1 | G#2:.9 r:.1 B2:.9 r:.1 D3:.9 r:.1 G#2:.9 r:.1 | A2:.9 r:.1 C#3:.9 r:.1 E3:.9 r:.1 C#3:.9 r:.1 | A2:.9 r:.1 C3:.9 r:.1 F#3:.9 r:.1 C3:.9 r:.1 | '
      'B2:.9 r:.1 G#2:.9 r:.1 E2:.9 r:.1 G#2:.9 r:.1 | B2:.9 r:.1 F#2:.9 r:.1 A2:.9 r:.1 D#3:.9 r:.1 | E3:.9 r:.1 B2:.9 r:.1 G#2:.9 r:.1 E2:.9 r:.1 | B2:.9 r:.1 A2:.9 r:.1 F#2:.9 r:.1 D#2:.9 r:.1 |';
  const lied = 'B4:1 C#5:.5 E5:.5 G#5:1.5 E5:.5 | r:.5 C#5:.5 E5:.5 G#5:.5 B5:1 G#5:.7 r:.3 | A5:1.5 F#5:.5 C#5:1 E5:1 | D#5:.5 F#5:.5 A5:.5 F#5:.5 B4:1.6 r:.4 | '
      'B4:1 C#5:.5 E5:.5 G#5:1.5 E5:.5 | r:.5 C#5:.5 E5:.5 G#5:.5 B5:1 C#6:.7 r:.3 | A5:1 F#5:.5 E5:.5 C#5:.5 A4:.5 F#4:1 | B4:.5 D#5:.5 F#5:1.6 r:1.4 | '
      'G#5:1.5 E5:.5 B4:1 E5:1 | F5:1.5 D5:.5 B4:1.6 r:.4 | E5:.5 F#5:.5 A5:1 C#6:1.5 A5:.5 | C6:1.5 A5:.5 F#5:1.6 r:.4 | B5:1 G#5:.5 E5:.5 C#5:1 B4:1 | D#5:.5 F#5:.5 A5:.5 F#5:.5 C#5:1 D#5:1 | E5:1.6 r:2.4 | r:4 |';
  p.stimme('gleis', klang: gleisstoss, pegel: -28, hall: 0.14, locker: 0.004)
    ..muster('6.4.....', anzahl: 8)
    ..muster('5.4.5.4.', takt: 9, anzahl: 48);
  p.stimme('pfeife', klang: dampfpfeife, pegel: -28, hall: 0.4, lage: 0.35)
    ..spiele('r:4 | r:2 G#4+B4+E5:1.8 r:.2 |', takt: 7, v: 0.44)
    ..spiele('r:3 G#4+B4+E5:.6 r:.4 |', takt: 40, v: 0.36);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.1, locker: 0.006)
    ..spiele('E2:.9 r:3.1 | E2:.9 r:3.1 | E2:.9 r:1.1 B2:.9 r:1.1 | E2:.9 r:1.1 B2:.9 r:1.1 | E2:.9 r:1.1 B2:.9 r:1.1 | E2:.9 r:1.1 C#3:.9 r:1.1 | F#2:.9 r:1.1 A2:.9 r:1.1 | B2:.9 r:.1 A2:.9 r:.1 F#2:.9 r:.1 D#2:.9 r:.1 |', v: 0.48)
    ..spiele('$lauf$lauf$lauf2', takt: 9, v: 0.54)
    ..spiele('A2:.9 r:.1 C#3:.9 r:.1 E3:.9 r:.1 F#3:.9 r:.1 | E3:.9 r:.1 C#3:.9 r:.1 A2:.9 r:.1 F#2:.9 r:.1 | E2:.9 r:.1 G#2:.9 r:.1 B2:.9 r:.1 C#3:.9 r:.1 | B2:.9 r:.1 G#2:.9 r:.1 E2:.9 r:.1 G#2:.9 r:.1 | '
        'A2:.9 r:.1 C#3:.9 r:.1 E3:.9 r:.1 C#3:.9 r:.1 | A2:.9 r:.1 C3:.9 r:.1 F#3:.9 r:.1 C3:.9 r:.1 | B2:.9 r:.1 D#3:.9 r:.1 F#3:.9 r:.1 D#3:.9 r:.1 | B2:.9 r:1.1 B2:.9 r:1.1 |', takt: 25, v: 0.52)
    ..spiele('$lauf$lauf$lauf2', takt: 33, v: 0.56)
    ..spiele('E2:.9 r:1.1 B2:.9 r:1.1 | E2:.9 r:1.1 C#3:.9 r:1.1 | E2:.9 r:1.1 B2:.9 r:1.1 | E2:.9 r:1.1 C#3:.9 r:1.1 | E2:.9 r:1.1 B2:.9 r:1.1 | E2:.9 r:1.1 C#3:.9 r:1.1 | F#2:.9 r:1.1 A2:.9 r:1.1 | B2:.9 r:1.1 E2:.9 r:1.1 |', takt: 49, v: 0.48);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -25, hall: 0.12, lage: -0.3, locker: 0.008)
    ..begleite(akk, const ['0:.3@.3 1:.3@.42 2:.3@.3 3:.3@.44'], takt: 9, v: 0.4)
    ..begleite(mitte, const ['0:.3@.3 1:.3@.42 2:.3@.3 3:.3@.44'], takt: 25, v: 0.4)
    ..begleite(akk, const ['0:.3@.32 1:.3@.44 2:.3@.32 3:.3@.46'], takt: 33, v: 0.42)
    ..begleite('$e6 $e6 $e6 $e6 $e6 $cis $fis $h7', const ['1:.3@.38 3:.3@.4'], takt: 49, v: 0.38);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.2, lage: 0.1, locker: 0.01)
    ..spiele(lied, takt: 9, v: 0.54)
    ..spiele('r:3 E5:.5 G#5:.5 | B5:.7 r:3.3 | r:3 E5:.5 C#5:.5 | B4:.7 r:3.3 | r:3 C#5:.5 E5:.5 | A5:.7 r:3.3 | r:2 F#5:.5 D#5:.5 B4:1 | r:4 | r:3 E5:.5 G#5:.5 | r:4 | r:3 A5:.5 C#6:.5 | r:4 | r:4 | r:4 | r:2 G#5:.5 B5:.5 E6:.7 r:.3 | r:4 |', takt: 33, v: 0.4);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -22, hall: 0.24, lage: -0.08, locker: 0.012, kette: [() => Filter.hoch(220), () => Filter.hochRegal(5200, -5)])
    ..spiele('r:1 C#5:.5 E5:.5 F#5:1.6 r:.4 | r:.5 E5:.5 F#5:.5 E5:.5 C#5:1.6 r:.4 | r:1 B4:.5 C#5:.5 E5:1.6 r:.4 | r:.5 G#5:.5 E5:.5 C#5:.5 B4:1.6 r:.4 | '
        'r:1 C#5:.5 E5:.5 A5:1.6 r:.4 | r:.5 F#5:.5 A5:.5 F#5:.5 C5:1.6 r:.4 | B4:.5 D#5:.5 F#5:.5 A5:.5 F#5:1.6 r:.4 | r:4 |', takt: 25, v: 0.5)
    ..spiele(lied, takt: 33, um: -12, v: 0.52);
  p.stimme('vibraphon', klang: vibraphon, pegel: -27, hall: 0.3, lage: 0.3, locker: 0.01)
    ..begleite(mitte, const ['0:1.6@.36 2.5:1.2@.32'], takt: 25, um: 12, v: 0.36)
    ..begleite('$e6 $cis $e6 $cis $e6 $cis $fis $h7', const ['0:3.4@.34'], takt: 49, um: 12, v: 0.34);
  p.stimme('becken', klang: ride, pegel: -35, hall: 0.18, lage: 0.22, locker: 0.006)
    .muster('5..45..4', takt: 9, anzahl: 40);
  p.stimme('fuss', klang: hihatFuss, pegel: -34, hall: 0.1, lage: 0.2, locker: 0.004).muster('..5...5.', takt: 9, anzahl: 40);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.12, lage: 0.1, locker: 0.004)
    ..muster('..4...4.', takt: 5, anzahl: 4)
    ..muster('..5...53', takt: 25, anzahl: 24)
    ..muster('..4...4.', takt: 49, anzahl: 8);
  return p;
}
