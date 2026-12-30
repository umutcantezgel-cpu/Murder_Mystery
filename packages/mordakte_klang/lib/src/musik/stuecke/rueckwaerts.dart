import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Einbruch rückwärts: Oma Friedel in der Küche, und nachts im Haus läuft ihr Lied von hinten nach vorn.

/// „Zwölf Dinge im Keller“: ein Küchenlied in G-Dur. Das Radio auf dem Schrank spielt die Weise, die Stricknadeln klappern
/// daneben, und immer wenn das Fagott etwas gesteht, kichert eine Celesta. In der Mitte darf das Radio ein Stück allein
/// schwärmen.
Partitur spielFriedel() {
  final p = Partitur(tempo: 98, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1931, glanz: 0.65);
  const weise = 'B4:1 D5:1 G5:1 F#5:.5 E5:.5 | D5:1 G#4:1 B4:2 | C5:1 E5:1 A5:1 G5:.5 F#5:.5 | E5:1 A4:1 C5:2 | '
      'B4:1 D5:1 B5:1.5 A5:.5 | F#5:1 D#5:1 B4:2 | E5:1 G5:1 Eb5:1 G5:1 | ';
  const halb = '${weise}D5:1 F#4:1 A4:1 r:1 |', ganz = '${weise}D5:.5 C5:.5 A4:.5 F#4:.5 G4:1 r:1 |';
  const akkA = 'G3+B3+D4 G#3+B3+D4 A3+C4+E4 F#3+A3+C4 G3+B3+D4 F#3+A3+D#4 G3+C4+E4/G3+C4+Eb4 F#3+A3+C4', akkAus = 'G3+B3+D4 G#3+B3+D4 A3+C4+E4 F#3+A3+C4 G3+B3+D4 F#3+A3+D#4 G3+C4+E4/G3+C4+Eb4 F#3+A3+C4/G3+B3+D4';
  const akkB = 'G3+B3+E4 F#3+A3+D#4 G3+B3+E4 G3+A3+C#4 F#3+A3+D4 G3+B3+D4 G3+A3+C#4 F#3+A3+C4';
  const akkC = 'G3+C4+E4 G3+Bb3+C#4 G3+B3+D4 G#3+B3+D4 G3+A3+C#4 F#3+A3+C4 G3+B3+D4 F#3+A3+C4';
  const bassA = 'G2:1 r:1 D2:1 r:1 | E2:1 r:1 B1:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 A1:1 r:1 | G1:1 r:1 D2:1 r:1 | B1:1 r:1 F#2:1 r:1 | C2:1 r:1 G2:1 r:1 | D2:1 r:1 ';
  const bassB = 'E2:1 r:1 B1:1 r:1 | B1:1 r:1 F#2:1 r:1 | E2:1 r:1 G2:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 D2:.5 E2:.5 F#2:1 | ';
  const bassC = 'C2:1 r:1 G2:1 r:1 | C#2:1 r:1 G2:1 r:1 | B1:1 r:1 D2:1 r:1 | E2:1 r:1 B1:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | D2:1 r:1 D2:.5 E2:.5 F#2:1 | ';
  // Takte: 1 Nadeln, 5 Weise, 13 noch einmal, 21 das Geständnis, 29 das Radio schwärmt, 37 Weise, 45 aus.
  p.stimme('radio', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.16, lage: 0.38, locker: 0.016, kette: [() => Filter.hoch(340), () => Filter.tief(2800)])
    ..spiele('r:4 | r:4 | r:4 | r:2 D4:.5 E4:.5 F#4:.5 A4:.5 |', v: 0.36)
    ..spiele(halb, takt: 5, v: 0.46)
    ..spiele('G4:2 E5:2 | E5:1 G5:1 Bb4:2 | B4:1 D5:1 G5:2 | E5:1 D5:1 B4:2 | C#5:1 E5:1 A5:1 G5:1 | F#5:1 E5:1 C5:2 | B4:3 r:1 | r:2 D4:.5 E4:.5 F#4:.5 A4:.5 |', takt: 29, v: 0.5)
    ..spiele(ganz, takt: 37, v: 0.48)
    ..spiele('r:4 | r:2 D5:.5 B4:.5 G4:1 | r:4 | r:4 |', takt: 45, v: 0.32);
  p.stimme('klavier', klang: filzklavier, pegel: -21.5, hall: 0.2, lage: -0.14, locker: 0.012)
    ..spiele('r:4 | r:2 G4:1 B4:1 | r:4 | D4+F#4+C5:2 r:2 |', v: 0.36)
    ..spiele(ganz, takt: 13, v: 0.48)
    ..begleite(akkC, const ['1:.6@.38 3:.6@.32'], takt: 29, v: 0.32)
    ..spiele('G5:1 B4:1 D5:1 G5:1 | r:4 | r:2 F#4:1 A4:1 | G4+B4+D5:2 r:2 |', takt: 45, v: 0.36);
  p.stimme('links', klang: filzklavier, pegel: -26.5, hall: 0.18, lage: -0.24, locker: 0.012)
    ..begleite(akkA, const ['1:.5@.4 3:.5@.34'], takt: 5, v: 0.36)
    ..begleite(akkAus, const ['1:.5@.4 3:.5@.34'], takt: 13, v: 0.36)
    ..begleite(akkB, const ['1:.5@.38 3:.5@.3'], takt: 21, v: 0.32)
    ..begleite(akkAus, const ['1:.5@.4 3:.5@.34'], takt: 37, v: 0.38)
    ..begleite('G3+B3+D4 G3+B3+D4 F#3+A3+C4 G3+B3+D4', const ['1:.5@.34'], takt: 45, v: 0.3);
  p.stimme('zupfbass', klang: pizzicato, pegel: -23.5, hall: 0.1, lage: -0.04, locker: 0.008)
    ..spiele('G2:1 r:3 | r:4 | G2:1 r:3 | D2:1 r:3 |', v: 0.4)
    ..spiele('${bassA}D2:.5 E2:.5 F#2:1 | ${bassA}G2:1 r:1 |', takt: 5, v: 0.46)
    ..spiele('$bassB$bassC', takt: 21, v: 0.44)
    ..spiele('${bassA}G2:1 r:1 |', takt: 37, v: 0.46)
    ..spiele('G2:1 r:1 D2:1 r:1 | G1:1 r:3 | D2:1 r:3 | G1:1 r:3 |', takt: 45, v: 0.4);
  // Oma gesteht. Es tut ihr nur zur Hälfte leid.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -22.5, hall: 0.2, lage: -0.34, locker: 0.014)
    ..spiele('E3:1.5 F#3:.5 G3:1 B3:1 | A3:1 F#3:1 D#3:2 | E3:1.5 G3:.5 B3:1 E4:1 | C#4:2 A3:1 G3:1 | F#3:1.5 A3:.5 D4:1 F#4:1 | E4:1 D4:1 B3:1 G3:1 | C#4:1 A3:1 G3:1 E3:1 | D3:2 r:2 |', takt: 21, v: 0.48)
    ..spiele('r:4 | r:4 | r:4 | r:2 B2:1 G2:1 |', takt: 45, v: 0.36);
  p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.36, lage: 0.22, locker: 0.012)
    ..spiele('r:4 | r:4 | r:2 G5:.5 F#5:.5 E5:1 | r:4 |', v: 0.36)
    ..spiele('r:4 | r:2 F#5:.5 B5:.5 D#6:1 | r:4 | r:2 G5:.5 C#6:.5 E6:1 | r:4 | r:2 D6:.5 B5:.5 G5:1 | r:4 | r:2 F#5:.5 A5:.5 C6:1 |', takt: 21, v: 0.42)
    ..spiele('r:4 | r:2 G#5:.5 B5:.5 D6:1 | r:4 | r:2 C6:.5 A5:.5 F#5:1 | r:4 | r:2 B5:.5 A5:.5 F#5:1 | r:4 | r:4 |', takt: 37, v: 0.36)
    ..spiele('r:4 | r:4 | r:4 | r:2 G5:.5 B5:.5 D6:1 |', takt: 45, v: 0.34);
  p.stimme('akkordeon', klang: akkordeon, pegel: -28, hall: 0.24, lage: -0.45, locker: 0.014)
    ..begleite(akkAus, const ['0:1.9@.28 2:1.8@.28'], takt: 13, v: 0.28)
    ..begleite(akkC, const ['0:3.7@.32'], takt: 29, v: 0.3)
    ..begleite(akkAus, const ['0:1.9@.28 2:1.8@.28'], takt: 37, v: 0.3);
  // Zwei Nadeln, eine rechts, eine links. Bei schwierigen Stellen zählt sie.
  p.stimme('nadel', klang: randschlag, pegel: -35.5, hall: 0.08, lage: 0.16, locker: 0.012, kette: [() => Filter.hoch(2300)])
    ..muster('4.34..3.', anzahl: 20)
    ..muster('4...4...', takt: 21, anzahl: 8)
    ..muster('4.34..3.', takt: 29, anzahl: 18);
  p.stimme('nadel2', klang: uhrtick, pegel: -39, hall: 0.08, lage: -0.1, locker: 0.012, kette: [() => Filter.hoch(1800)])
    ..muster('.3..43.4', anzahl: 20)
    ..muster('.3..43.4', takt: 29, anzahl: 18);
  return p;
}

/// „Auf Socken“: nachts im fremden Haus, und Omas Küchenlied läuft rückwärts. Jeder Takt der Weise steht hier von hinten nach
/// vorn und in Moll. Darunter gehen Socken über die Dielen, in der Mitte rollt eine Murmel, und jemand schnarcht im Fagott.
/// Die zweite Spur ist der Lärm: Erst tickt es, dann zittern die Streicher, und zum Schluss läuft alles los.
Partitur spielRueckwaerts() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1933, glanz: 0.45);
  const weise = 'r:1 A4:1 F#4:1 D5:1 | G5:1 Eb5:1 G5:1 C5:1 | Bb4:2 D5:1 F5:1 | A5:.5 Bb5:1.5 D5:1 Bb4:1 | '
      'C5:2 A4:1 Eb5:1 | F5:.5 G5:.5 Ab5:1 Eb5:1 C5:1 | C5:2 F#4:1 D5:1 | Eb5:.5 F#5:.5 G5:1 D5:1 Bb4:1 |';
  const tief = 'r:1 A3:1 F#3:1 D4:1 | G4:1 Eb4:1 G4:1 C4:1 | Bb3:2 D4:1 F4:1 | A4:.5 Bb4:1.5 D4:1 Bb3:1 | '
      'C4:2 A3:1 Eb4:1 | F4:.5 G4:.5 Ab4:1 Eb4:1 C4:1 | C4:2 F#3:1 D4:1 | Eb4:.5 F#4:.5 G4:1 D4:1 Bb3:1 |';
  const akk = 'F#3+A3+D4 G3+C4+Eb4 F3+Bb3+D4 G3+Bb3+D4 F#3+A3+C4 Ab3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4';
  const akkM = 'G3+Bb3+Eb4 G3+Bb3+Eb4 G3+C4+Eb4 G3+C4+Eb4 Ab3+C4+Eb4 Ab3+C4+Eb4 F#3+A3+D4 F#3+A3+C4';
  const socken = 'D2:.5 r:1.5 A2:.5 r:1.5 | C2:.5 r:1.5 G2:.5 r:1.5 | Bb1:.5 r:1.5 F2:.5 r:1.5 | G1:.5 r:1.5 D2:.5 r:1.5 | D2:.5 r:1.5 A1:.5 r:1.5 | Ab1:.5 r:1.5 Eb2:.5 r:1.5 | D2:.5 r:1.5 F#2:.5 r:1.5 | G2:.5 r:1.5 r:2 | ';
  // Takte: 1 vor der Tür, 5 Weise, 13 noch einmal, 21 die Murmel, 29 Weise, 37 es schnarcht, 45 hinaus.
  p.stimme('gezupft', klang: pizzicato, pegel: -21, hall: 0.2, lage: -0.18, locker: 0.008)
    ..spiele('G4:.5 r:3.5 | r:2 D4:.5 r:1.5 | F#4:.5 r:3.5 | r:2 D4:.5 r:1.5 |', v: 0.36)
    ..spiele(weise, takt: 5, v: 0.5)
    ..begleite(akk, const ['1:.3@.36 3:.3@.36'], takt: 13, v: 0.32)
    ..spiele(weise, takt: 29, v: 0.5)
    ..spiele('G4:.5 r:3.5 | r:2 Bb4:.5 r:1.5 | F#4:.5 r:3.5 | G4:.5 r:3.5 |', takt: 45, v: 0.34);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.3, lage: 0.26, locker: 0.014)
    ..spiele(tief, takt: 13, v: 0.4)
    ..spiele('D5:3 r:1 | r:4 | D5:2 F5:1 r:1 | r:4 | r:4 | C5:2 Ab4:1 r:1 | r:4 | r:2 Bb4:1 r:1 |', takt: 29, v: 0.3)
    ..spiele(tief, takt: 37, v: 0.36);
  p.stimme('socken', klang: kontrabass, pegel: -23, hall: 0.12, lage: -0.05, locker: 0.01)
    ..spiele('G1:.5 r:3.5 | r:4 | D2:.5 r:3.5 | r:2 D2:.5 r:.5 D2:.5 r:.5 |', v: 0.4)
    ..spiele('$socken$socken', takt: 5, v: 0.44)
    ..spiele('Eb2:4 | r:4 | C2:4 | r:4 | Ab1:4 | r:4 | D2:2 A1:2 | D2:.5 r:.5 C2:.5 r:.5 A1:.5 r:.5 F#1:.5 r:.5 |', takt: 21, v: 0.38)
    ..spiele('$socken$socken', takt: 29, v: 0.44)
    ..spiele('G1:.5 r:1.5 D2:.5 r:1.5 | G1:.5 r:3.5 | D2:.5 r:3.5 | G1:3 r:1 |', takt: 45, v: 0.38);
  // Eine Murmel rollt, und alle halten die Luft an.
  p.stimme('murmel', klang: vibraphon, pegel: -25, hall: 0.4, lage: 0.4, locker: 0.006)
    ..spiele('Bb5:.5 G5:.5 Eb5:.5 Bb4:.5 r:2 | r:4 | Eb5:.5 C5:.5 G4:.5 Eb5:.5 r:2 | r:4 | Ab5:.5 Eb5:.5 C5:.5 Ab4:.5 Eb5:.5 C5:.5 Ab4:1 | r:4 | F#5:.5 D5:.5 A4:.5 F#4:.5 r:2 | r:2 A4:.5 C5:.5 Eb5:1 |', takt: 21, v: 0.42)
    ..spiele('r:4 | r:4 | r:2 Eb6:.5 D6:.5 r:1 | r:2 D6:1 r:1 |', takt: 45, v: 0.3);
  p.stimme('decke', klang: gedaempfteStreicher, pegel: -29, hall: 0.36, lage: 0.08)
    ..begleite(akkM, const ['0:3.8@.28'], takt: 21, v: 0.3)
    ..begleite(akk, const ['0:3.8@.22'], takt: 37, v: 0.26);
  // Der Hausherr. Zwei Takte ein, zwei Takte aus.
  p.stimme('schnarcht', linie: LinienArt.fagott, pegel: -25.5, hall: 0.24, lage: -0.44, locker: 0.02)
    .spiele('D2:2 r:2 | r:2 G2:1 r:1 | D2:2 r:2 | r:2 Bb2:1 r:1 | D2:2 r:2 | r:2 Ab2:1 r:1 | D2:2 r:2 | G1:2 r:2 |', takt: 37, v: 0.36);
  p.stimme('standuhr', klang: uhrtick, pegel: -36, hall: 0.22, lage: 0.55, locker: 0).muster('4.3.', anzahl: 48);

  // --- Der Lärm ---
  const lauf = 'D2:.5 D2:.5 A2:.5 D2:.5 F#2:.5 D2:.5 A2:.5 F#2:.5 | C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 Eb2:.5 | Bb1:.5 Bb1:.5 F2:.5 Bb1:.5 D2:.5 Bb1:.5 F2:.5 D2:.5 | G1:.5 G1:.5 D2:.5 G1:.5 Bb1:.5 G1:.5 D2:.5 Bb1:.5 | '
      'D2:.5 D2:.5 A2:.5 D2:.5 C2:.5 D2:.5 A2:.5 F#2:.5 | Ab1:.5 Ab1:.5 Eb2:.5 Ab1:.5 C2:.5 Ab1:.5 Eb2:.5 C2:.5 | D2:.5 D2:.5 A2:.5 D2:.5 F#2:.5 D2:.5 A2:.5 C3:.5 | G2:.5 G2:.5 D3:.5 G2:.5 Bb2:.5 G2:.5 D2:.5 G1:.5 | ';
  p.stimme('laufbass', klang: kontrabass, pegel: -23.5, hall: 0.06, locker: 0.004, stamm: 'spannung')
    ..spiele('G1:.5 G1:.5 r:3 | r:2 D2:.5 D2:.5 r:1 | D2:.5 D2:.5 r:3 | D2:.5 D2:.5 r:1 D2:.5 D2:.5 F#2:.5 A2:.5 |', v: 0.42)
    ..spiele('$lauf$lauf', takt: 5, v: 0.5)
    ..spiele('Eb2:.5 Eb2:.5 r:1 Eb2:.5 Eb2:.5 r:1 | Eb2:.5 Eb2:.5 r:1 Bb1:.5 Bb1:.5 r:1 | C2:.5 C2:.5 r:1 C2:.5 C2:.5 r:1 | C2:.5 C2:.5 r:1 G1:.5 G1:.5 r:1 | Ab1:.5 Ab1:.5 r:1 Ab1:.5 Ab1:.5 r:1 | Ab1:.5 Ab1:.5 r:1 Eb2:.5 Eb2:.5 r:1 | D2:.5 D2:.5 r:.5 D2:.5 D2:.5 D2:.5 r:.5 D2:.5 | D2:.5 D2:.5 F#2:.5 F#2:.5 A2:.5 A2:.5 C3:.5 C3:.5 |', takt: 21, v: 0.46)
    ..spiele('$lauf$lauf', takt: 29, v: 0.54)
    ..spiele('G1:.5 G1:.5 r:1 D2:.5 D2:.5 r:1 | G1:.5 G1:.5 r:3 | D2:.5 D2:.5 r:3 | G1:2 r:2 |', takt: 45, v: 0.44);
  p.stimme('ticken', klang: uhrtick, pegel: -32.5, hall: 0.12, lage: -0.4, locker: 0, stamm: 'spannung')
    ..muster('5.3.4.3.', takt: 3, anzahl: 18, ton: 'E5')
    ..muster('54345434', takt: 21, anzahl: 26, ton: 'E5');
  p.stimme('zitter', klang: zitterstreicher, pegel: -28, hall: 0.34, lage: 0.3, stamm: 'spannung')
    ..spiele('A4+C5:4 | G4+C5:4 | F4+Bb4:4 | G4+Bb4:4 | A4+C5:4 | Ab4+C5:4 | F#4+C5:4 | G4+Bb4:4 |', takt: 13, v: 0.32)
    ..spiele('G4+Eb5:8 | G4+C5:8 | Ab4+Eb5:8 | F#4+C5:4 | A4+Eb5:3 r:1 |', takt: 21, v: 0.4)
    ..spiele('A4+C5:4 | G4+C5:4 | F4+Bb4:4 | G4+Bb4:4 | A4+C5:4 | Ab4+C5:4 | F#4+C5:4 | G4+Bb4:4 | A4+D5:4 | G4+Eb5:4 | Bb4+D5:4 | Bb4+D5:4 | A4+C5:4 | Ab4+Eb5:4 | A4+D5:4 | G4+D5:3 r:1 |', takt: 29, v: 0.44);
  p.stimme('hastig', klang: staccato, pegel: -25.5, hall: 0.18, lage: -0.28, locker: 0.004, stamm: 'spannung')
    ..begleite(akk, const ['.5:.3@.4 1.5:.3@.36 2.5:.3@.4 3.5:.3@.36'], takt: 13, v: 0.36)
    ..begleite(akk, const ['.5:.3@.44 1:.3@.34 1.5:.3@.44 2.5:.3@.44 3:.3@.34 3.5:.3@.44'], takt: 29, v: 0.4)
    ..begleite(akk, const ['.5:.3@.48 1:.3@.4 1.5:.3@.48 2.5:.3@.48 3:.3@.4 3.5:.3@.48'], takt: 37, v: 0.42);
  // Vorwärts, wie sie es früher gemacht hat: Wenn es ganz laut wird, fällt der alte Takt ihr wieder ein.
  p.stimme('xylophon', klang: xylophon, pegel: -26, hall: 0.16, lage: 0.34, locker: 0.004, stamm: 'spannung')
    ..spiele('r:4 | r:4 | r:4 | D5:.5 G5:.5 Bb5:.5 G5:.5 r:2 | r:4 | r:4 | r:4 | Bb4:.5 D5:.5 G5:.5 F#5:.5 G5:1 r:1 |', takt: 29, v: 0.42)
    ..spiele('D5:.5 F#5:.5 A5:.5 F#5:.5 D5:1 r:1 | r:4 | Bb4:.5 D5:.5 F5:.5 D5:.5 Bb4:1 r:1 | r:4 | C5:.5 Eb5:.5 F#5:.5 Eb5:.5 C5:1 r:1 | r:4 | D5:.5 F#5:.5 A5:.5 C6:.5 A5:1 r:1 | G5:1 r:3 |', takt: 37, v: 0.46);
  p.stimme('besen', klang: besenTipp, pegel: -30, hall: 0.08, lage: 0.1, locker: 0.003, stamm: 'spannung')
    ..muster('..4...4.', takt: 5, anzahl: 16)
    ..muster('3.4.3.44', takt: 29, anzahl: 16);
  p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.05, locker: 0, stamm: 'spannung')
    ..muster('5...4...', takt: 21, anzahl: 8)
    ..muster('4.......', takt: 45, anzahl: 3);
  return p;
}
