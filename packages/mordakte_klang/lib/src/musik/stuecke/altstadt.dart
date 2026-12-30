import 'dart:math' as math;
import 'dart:typed_data';

import '../../zufall.dart';
import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Die freie Altstadt: ein Spaziergang ohne Fall, ein Abend mit zweiundzwanzig
// Laternen, ein Regentag und das Lichterfest. Dazu die Musik, mit der man
// jemandem folgt, ohne gesehen zu werden.

/// Das Lied vom Lichterfest, so wie man es im Café auf dem Klavier nachspielt
/// und wie Gustl es beim Fegen pfeift. Der Auftakt steht im letzten Takt davor.
const _lied = 'G5:2 E5:1 D5:1 | C5:1 D5:2 G4:1 | C5:1 D5:1 E5:1 D5:1 | C5:1 C5:1 D5:1 E5:1 | G5:2 E5:1 D5:1 | C5:1 D5:2 G4:1 | A4:1 C5:1 B4:1 D5:1 |';
const _auftakt = 'C5:1 C5:1 D5:1 E5:1 |', _schluss = 'C5:3 r:1 |';

/// „Linie drei“ in G-Dur: Man geht los, ohne zu wissen, wohin. Die Klarinette
/// hat die Hände in den Taschen, das Akkordeon fährt ein Stück mit der Bahn,
/// die es nicht gibt, und einmal dreht sich die Geige um, weil sie etwas gehört hat.
Partitur altstadt() {
  final p = Partitur(tempo: 108, zaehler: 4, takte: 60, swing: 0.61, raum: Raum.saal, samen: 811, glanz: 1.1);
  const a = 'D4:.5 G4:.5 B4:1 r:.5 B4:.5 A4:.5 G4:.5 | E4:.5 G4:.5 C5:1 r:.5 C5:.5 B4:.5 A4:.5 | F#4:.5 A4:.5 D5:1 C5:.5 A4:.5 F#4:1 | B4:1.5 G4:.5 D4:1 r:1 | '
      'D4:.5 G4:.5 B4:1 r:.5 B4:.5 D5:.5 B4:.5 | C5:1 E5:1 D5:.5 C5:.5 A4:1 | B4:.5 D5:.5 G4:1 A4:.5 B4:.5 F#4:1 | G4:2 r:2 |';
  const b = 'E5:1 G4:1 D#5:1 B4:1 | A4:.5 B4:.5 C5:1 B4:2 | D5:1 F#4:1 C5:1 A4:1 | B4:3 r:1 | E5:1 G4:1 D#5:1 B4:1 | C5:.5 B4:.5 A4:1 E5:2 | D5:.5 C5:.5 A4:.5 F#4:.5 E4:1 F#4:1 | G4:2 r:2 |';
  const c = 'E5:3 D5:.5 C5:.5 | G4:3 r:1 | A4:1 C5:1 F5:1.5 E5:.5 | D5:3 r:1 | E5:3 D5:.5 C5:.5 | A4:2 C5:2 | B4:1 D5:1 F5:1 B4:1 | C5:3 r:1 |';
  const akkA = 'G3+B3+E4 G3+C4+E4 F#3+A3+C4 G3+B3+D4 G3+B3+E4 A3+C4+E4 G3+B3+D4/F#3+A3+C4 G3+B3+D4';
  const akkB = 'G3+B3+E4 A3+C4+E4/G3+B3+E4 F#3+A3+D4 G3+B3+D4/F#3+A3+D#4 G3+B3+E4 A3+C4+E4 F#3+A3+C4 G3+B3+D4';
  const akkC = 'E3+G3+C4 E3+G3+B3 F3+A3+C4 F3+G3+B3 E3+G3+C4 E3+A3+C4 F3+G3+B3 E3+G3+C4';
  const akkC2 = 'E3+G3+C4 E3+G3+B3 F3+A3+C4 F3+G3+B3 E3+G3+C4 E3+A3+C4 F3+G3+B3 E3+G3+C4/F#3+A3+C4';
  const schlag = ['1:.35@.44 2.5:.3@.3 3:.4@.42', '1:.35@.42 3:.4@.44'];
  p.stimme('gitarre', klang: schlaggitarre, pegel: -24.5, hall: 0.18, lage: -0.34, locker: 0.01)
    ..begleite(akkA, schlag, v: 0.4)
    ..begleite(akkA, schlag, takt: 9, v: 0.42)
    ..begleite(akkB, schlag, takt: 17, v: 0.42)
    ..begleite(akkA, schlag, takt: 25, v: 0.44)
    ..begleite(akkC, const ['1:.4@.34 2:.4@.3 3:.4@.34'], takt: 33, v: 0.36)
    ..begleite(akkC2, const ['1:.4@.36 2:.4@.32 3:.4@.36'], takt: 41, v: 0.38)
    ..begleite(akkA, schlag, takt: 49, v: 0.44)
    ..begleite('G3+B3+E4 G3+C4+E4 F#3+A3+C4 G3+B3+D4', schlag, takt: 57, v: 0.36);
  const bassA = 'G2:1 r:1 D2:1 r:1 | C2:1 r:1 G2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 B1:1 | G2:1 r:1 D2:1 r:1 | A2:1 r:1 E2:1 r:1 | D2:1 r:1 D2:1 F#2:1 | G2:1 D2:1 G1:1 r:1 |';
  const bassB = 'E2:1 r:1 B2:1 r:1 | A2:1 r:1 E2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 B1:1 r:1 | E2:1 r:1 B2:1 r:1 | A2:1 G2:1 F#2:1 E2:1 | D2:1 r:1 F#2:1 r:1 | G2:1 D2:1 G1:1 r:1 |';
  const bassC = 'C2:1 E2:1 G2:1 E2:1 | E2:1 G2:1 B2:1 G2:1 | F2:1 A2:1 C3:1 A2:1 | G2:1 D2:1 G2:1 F2:1 | C2:1 E2:1 G2:1 E2:1 | A2:1 E2:1 C2:1 E2:1 | G2:1 D2:1 G2:1 B2:1 | C3:1 G2:1 C2:1 r:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.16, lage: 0.04, locker: 0.008)
    ..spiele(bassA, v: 0.56)
    ..spiele(bassA, takt: 9, v: 0.58)
    ..spiele(bassB, takt: 17, v: 0.58)
    ..spiele(bassA, takt: 25, v: 0.6)
    ..spiele(bassC, takt: 33, v: 0.54)
    ..spiele('${bassC.substring(0, bassC.lastIndexOf('C3'))}C3:1 G2:1 D2:1 F#2:1 |', takt: 41, v: 0.56)
    ..spiele(bassA, takt: 49, v: 0.6)
    ..spiele('G2:1 r:3 | C2:1 r:3 | D2:1 r:1 F#2:1 r:1 | G2:1 D2:1 G1:1 r:1 |', takt: 57, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.3, lage: 0.14, locker: 0.012)
    ..spiele(a, v: 0.56)
    ..spiele('B3:2 D4:2 | C4:2 E4:2 | D4:2 C4:2 | B3:3 r:1 | B3:2 D4:2 | E4:2 C4:2 | D4:2 C4:2 | B3:2 r:2 |', takt: 9, v: 0.4)
    ..spiele(b, takt: 17, v: 0.56)
    ..spiele(a, takt: 25, v: 0.6)
    ..spiele('G4:4 | E4:3 r:1 | F4:2 A4:2 | B4:3 r:1 | G4:4 | E4:2 A4:2 | G4:2 D4:2 | E4:2 F#4:1 A4:1 |', takt: 41, v: 0.42)
    ..spiele(a, takt: 49, v: 0.6)
    ..spiele('D4:.5 G4:.5 B4:1 r:2 | E4:.5 G4:.5 C5:1 r:2 | F#4:.5 A4:.5 D5:1 C5:.5 A4:.5 F#4:1 | G4:3 r:1 |', takt: 57, v: 0.42);
  // Die Geige läuft beim zweiten Mal voraus und dreht sich in e-Moll um.
  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.4, lage: 0.32, locker: 0.016)
    ..spiele(a, takt: 9, v: 0.54)
    ..spiele('r:2 F#4:1 D#4:1 | E4:4 | r:2 A4:1 F#4:1 | G4:3 r:1 | r:2 F#4:1 D#4:1 | E4:2 C5:2 | A4:2 C4:2 | B3:2 r:2 |', takt: 17, v: 0.4)
    ..spiele(c, takt: 41, v: 0.56)
    ..spiele('G4:2 r:.5 D5:.5 B4:1 | G4:2 r:.5 E5:.5 C5:1 | A4:2 F#4:1 A4:1 | D5:3 r:1 | G4:2 r:.5 D5:.5 B4:1 | E5:2 C5:2 | D5:2 C5:2 | B4:2 r:2 |', takt: 49, v: 0.4);
  p.stimme('akkordeon', klang: akkordeon, pegel: -23.5, hall: 0.3, lage: -0.16, locker: 0.012)
    ..spiele(c, takt: 33, v: 0.52)
    ..begleite(akkA, const ['1:.4@.36 3:.4@.38'], takt: 49, v: 0.36);
  // Derselbe Balg, eine Straße weiter.
  p.stimme('balg', klang: akkordeon, pegel: -29.5, hall: 0.5, lage: -0.3, locker: 0.02)
    ..begleite(akkA, const ['0:3.6@.28'], takt: 9, v: 0.28)
    ..begleite(akkC2, const ['0:3.7@.3'], takt: 41, v: 0.3);
  // Ein Fahrrad, ein Schaufenster, eine Münze im Brunnen.
  p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.46, lage: 0.42, locker: 0.012)
    ..spiele('r:4 | r:4 | r:4 | r:2 D6:.5 B5:.5 G5:1 | r:4 | r:4 | r:4 | r:2 B5:.5 D6:.5 G6:1 |', v: 0.36)
    ..spiele('r:4 | r:4 | r:4 | r:2 D6:.5 B5:.5 G5:1 | r:4 | r:4 | r:4 | r:2 G5:.5 B5:.5 D6:1 |', takt: 25, v: 0.38)
    ..spiele('r:3 G5:1 | r:1 B5:1 G5:1 r:1 | r:3 A5:1 | r:1 D6:1 B5:1 r:1 | r:3 G5:1 | r:1 C6:1 A5:1 r:1 | r:4 | r:1 E6:1 C6:1 r:1 |', takt: 33, v: 0.34)
    ..spiele('r:2 D6:.5 B5:.5 G5:1 | r:2 E6:.5 C6:.5 G5:1 | r:4 | r:1 G5:.5 B5:.5 D6:.5 G6:1.5 |', takt: 57, v: 0.36);
  p.stimme('besen', klang: besenTipp, pegel: -30, hall: 0.14, lage: 0.1, locker: 0.006)
    ..muster('..5...6...5..46.', anzahl: 32)
    ..muster('4...5...4...5...', takt: 33, anzahl: 16)
    ..muster('..5...6...5..46.', takt: 49, anzahl: 8)
    ..muster('..4...5...4...4.', takt: 57, anzahl: 4);
  p.stimme('kreis', klang: besenKreis, pegel: -33, hall: 0.12, lage: -0.1, locker: 0.006).muster('5.......5.......', takt: 9, anzahl: 48, dauer: 1.8);
  // Absätze auf Kopfsteinpflaster, genau im Tempo. Meistens die eigenen.
  p.stimme('schritte', klang: randschlag, pegel: -35, hall: 0.4, lage: 0.22, locker: 0.004)
    ..muster('4...3...4...3...', anzahl: 8)
    ..muster('4...3...4...3...', takt: 57, anzahl: 4);
  return p;
}

/// „Zweiundzwanzig Laternen“ in d-Moll: Wanda geht mit der Leiter durch die
/// Gassen, und die Celesta zündet sie an, eine nach der anderen. Es sind genau
/// zweiundzwanzig. Die am Park geht als Letzte an, damit es jeder merkt.
Partitur altstadtAbend() {
  final p = Partitur(tempo: 86, zaehler: 3, takte: 64, raum: Raum.saal, samen: 812, glanz: 1.5);
  const a = 'A3:2 D4:1 | F4:2 D4:1 | E4:2 C#4:1 | A3:3 | Bb3:2 D4:1 | C4:2 A3:1 | G3:2 Bb3:1 | A3:3 | A3:2 D4:1 | G4:2 F4:1 | E4:2 C4:1 | F4:3 | D4:2 F4:1 | Bb3:2 D4:1 | C#4:2 E4:1 | D4:3 |';
  const b = 'C5:2 A4:1 | E5:2 C5:1 | D5:1 F5:1 D5:1 | C5:3 | Bb4:2 D5:1 | G4:1 Bb4:1 C5:1 | A4:3 | A4:1 C#5:1 E5:1 | F5:2 D5:1 | E5:2 C5:1 | D5:1 Bb4:1 F4:1 | A4:3 | G4:1 Bb4:1 D5:1 | C#5:2 A4:1 | D5:3 | D5:2 r:1 |';
  const akkA = 'D3+A3+F4 G2+D3+Bb3 A2+E3+C#4 D3+A3+F4 Bb2+F3+D4 F2+C3+A3 G2+D3+Bb3 A2+E3+C#4 D3+A3+F4 G2+D3+Bb3 C3+G3+E4 F2+C3+A3 Bb2+F3+D4 G2+D3+Bb3 A2+E3+C#4 D3+A3+F4';
  const akkB = 'F2+C3+A3 A2+E3+C4 Bb2+F3+D4 F2+C3+A3 G2+D3+Bb3 C3+G3+E4 F2+C3+A3 A2+E3+C#4 D3+A3+F4 A2+E3+C4 Bb2+F3+D4 F2+C3+A3 G2+D3+Bb3 A2+E3+C#4 D3+A3+F4 D3+A3+F4';
  const vor = 'D3+A3+F4 D3+A3+F4 Bb2+F3+D4 Bb2+F3+D4 G2+D3+Bb3 G2+D3+Bb3 A2+E3+C#4 A2+E3+C#4';
  p.stimme('harfe', klang: harfe, pegel: -23.5, hall: 0.36, lage: -0.3, locker: 0.012)
    ..zerlege(vor, '012', v: 0.4, halten: 2)
    ..zerlege(akkA, '012121', takt: 9, v: 0.42, halten: 2)
    ..zerlege(akkB, '012121', takt: 25, v: 0.44, halten: 2)
    ..zerlege(akkA, '012121', takt: 41, v: 0.44, halten: 2)
    ..zerlege('D3+A3+F4 Bb2+F3+D4 G2+D3+Bb3 A2+E3+C#4 D3+A3+F4 Bb2+F3+D4 A2+E3+C#4 D3+A3+D4', '012', takt: 57, v: 0.36, halten: 2.4);
  // Zweiundzwanzig: sieben in der Färbergasse, der Rest, wo man gerade ist.
  p.stimme('laternen', klang: celesta, pegel: -25.5, hall: 0.6, lage: 0.28, locker: 0.02)
    ..spiele('D5:3 | F5:3 | A5:2 D6:1 | F5:3 | D5:2 G5:1 | Bb5:3 | A5:1 C#6:1 E6:1 | r:3 |', v: 0.42)
    ..spiele('r:3 | r:3 | r:3 | A5:1 C6:1 F6:1 | r:3 | r:3 | A5:3 | r:3 | r:3 | r:3 | r:3 | F5:1 A5:1 C6:1 | r:3 | r:3 | r:3 | A5:2 r:1 |', takt: 25, v: 0.36)
    // Die letzte.
    ..spiele('r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | D6:2 r:1 |', takt: 57, v: 0.5);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.4, lage: -0.1, locker: 0.02)
    ..spiele(a, takt: 9, v: 0.56)
    ..spiele('F3:3 | A3:3 | Bb3:3 | A3:3 | G3:3 | C4:3 | F3:3 | E3:2 G3:1 | D3:3 | A3:3 | Bb3:3 | F3:3 | G3:3 | A3:3 | D3:3 | D3:2 r:1 |', takt: 25, v: 0.38)
    ..spiele('F3:3 | Bb3:3 | G3:3 | F3:3 | D3:3 | A3:3 | Bb3:3 | G3:3 | F3:3 | Bb3:3 | G3:3 | A3:3 | F3:3 | D3:3 | E3:2 G3:1 | F3:3 |', takt: 41, v: 0.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.42, lage: 0.18, locker: 0.018)
    ..spiele(b, takt: 25, v: 0.52)
    ..spiele('D5:2 r:1 | r:3 | A4:2 r:1 | r:3 | F4:2 A4:1 | G4:2 F4:1 | E4:2 C#4:1 | D4:3 |', takt: 57, v: 0.34);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.48, lage: 0.3, locker: 0.02).spiele(a, takt: 41, um: 12, v: 0.52);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.4)
    ..begleite(akkA, const ['0:2.95@.3'], takt: 9, v: 0.3)
    ..begleite(akkB, const ['0:2.95@.34'], takt: 25, v: 0.34)
    ..begleite(akkA, const ['0:2.95@.38'], takt: 41, v: 0.38);
  p.stimme('bass', klang: pizzicato, pegel: -25, hall: 0.24, locker: 0.012)
    ..spiele('F2:1 r:2 | A2:1 r:2 | Bb2:1 r:2 | F2:1 r:2 | G2:1 r:2 | C2:1 r:2 | F2:1 r:2 | A2:1 r:2 | D2:1 r:2 | A2:1 r:2 | Bb2:1 r:2 | F2:1 r:2 | G2:1 r:2 | A2:1 r:2 | D2:1 r:2 | D2:1 r:2 |', takt: 25, v: 0.46)
    ..spiele('D2:1 r:2 | G2:1 r:2 | A2:1 r:2 | D2:1 r:2 | Bb2:1 r:2 | F2:1 r:2 | G2:1 r:2 | A2:1 r:2 | D2:1 r:2 | G2:1 r:2 | C2:1 r:2 | F2:1 r:2 | Bb2:1 r:2 | G2:1 r:2 | A2:1 r:2 | D2:1 r:2 |', takt: 41, v: 0.5);
  p.stimme('besen', klang: besenKreis, pegel: -33, hall: 0.2, lage: 0.1, locker: 0.01).muster('5.....', takt: 25, anzahl: 32, dauer: 2.4);
  return p;
}

/// „Ein Schirm zu viel“ in F-Dur: Es regnet, als hätte der Regen einen Vertrag,
/// und jemand in Gelb geht zufrieden durch die Pfützen.
Partitur altstadtRegen() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 48, swing: 0.62, raum: Raum.zimmer, samen: 813, glanz: 1.2);
  const a = 'C5:.5 r:.5 A4:.5 r:.5 F4:.5 r:.5 A4:.5 C5:.5 | D5:1.5 C5:.5 Bb4:1 r:1 | Bb4:.5 r:.5 G4:.5 r:.5 E4:.5 r:.5 G4:.5 Bb4:.5 | C5:1.5 Bb4:.5 A4:1 r:1 | '
      'C5:.5 r:.5 A4:.5 r:.5 F4:.5 r:.5 A4:.5 C5:.5 | D5:1 F5:1 D5:.5 C5:.5 Bb4:1 | A4:.5 C5:.5 G4:1 Bb4:.5 A4:.5 G4:1 | F4:2 r:2 |';
  const b = 'D5:2 A4:1 F4:1 | E4:1 G4:1 C#5:2 | D5:1.5 E5:.5 F5:1 D5:1 | E5:1 C#5:1 A4:2 | Bb4:1 D5:1 G5:1.5 F5:.5 | E5:1 C5:1 G4:2 | A4:.5 C5:.5 F5:1 E5:.5 D5:.5 B4:1 | C5:3 r:1 |';
  const akkA = 'F3+A3+D4 F3+Bb3+D4 E3+Bb3+C4 F3+A3+C4 F3+A3+D4 G3+Bb3+D4 F3+A3+C4/E3+Bb3+C4 F3+A3+C4';
  const akkB = 'F3+A3+D4 E3+G3+C#4 F3+A3+D4 E3+G3+C#4 G3+Bb3+D4 E3+Bb3+C4 F3+A3+C4/F3+G3+B3 E3+Bb3+C4';
  const tropfen = '3.1.2.0.3.2.1.2.';
  p.stimme('klavier', klang: filzklavier, pegel: -23, hall: 0.24, lage: -0.22, locker: 0.012)
    ..begleite('F3+A3+D4 F3+Bb3+D4 E3+Bb3+C4 F3+A3+C4', const ['1:.5@.34 3:.5@.34'], v: 0.34)
    ..begleite(akkA, const ['1:.5@.38 3:.5@.38', '1:.5@.36 2.5:.4@.28 3:.6@.38'], takt: 5, v: 0.36)
    ..begleite(akkA, const ['1:.5@.4 3:.5@.4', '1:.5@.38 2.5:.4@.3 3:.6@.4'], takt: 13, v: 0.38)
    ..begleite(akkB, const ['0:1.8@.36 2:1.8@.34'], takt: 21, v: 0.36)
    ..begleite(akkA, const ['1:.5@.4 3:.5@.4', '1:.5@.38 2.5:.4@.3 3:.6@.4'], takt: 29, v: 0.38)
    ..begleite(akkA, const ['0:1.8@.32 2:1.8@.3'], takt: 37, v: 0.32)
    ..begleite('F3+A3+D4 F3+Bb3+D4 E3+Bb3+C4 F3+A3+C4', const ['1:.5@.34 3:.5@.34'], takt: 45, v: 0.32);
  // Es tropft von der Markise, immer auf denselben Hut.
  p.stimme('tropfen', klang: pizzicato, pegel: -25, hall: 0.3, lage: 0.34, locker: 0.01)
    ..zerlege('F4+A4+C5+F5 F4+Bb4+D5+F5 E4+G4+C5+E5 F4+A4+C5+F5', tropfen, v: 0.32, halten: 0.6)
    ..zerlege('D4+F4+A4+D5 E4+G4+C#5+E5 D4+F4+A4+D5 E4+G4+C#5+E5 D4+G4+Bb4+D5 E4+G4+C5+E5 F4+A4+C5+F5 E4+G4+Bb4+C5', tropfen, takt: 21, v: 0.32, halten: 0.6)
    ..zerlege('F4+A4+C5+F5 F4+Bb4+D5+F5 E4+G4+C5+E5 F4+A4+C5+F5 F4+A4+C5+F5 D4+G4+Bb4+D5 E4+G4+C5+E5 F4+A4+C5+F5', tropfen, takt: 37, v: 0.34, halten: 0.6)
    ..zerlege('F4+A4+C5+F5 F4+Bb4+D5+F5 E4+G4+C5+E5 F4+A4+C5+F5', '3...2...1...2...', takt: 45, v: 0.3, halten: 0.6);
  const bassA = 'F2:1 r:1 C2:1 r:1 | Bb1:1 r:1 F2:1 r:1 | C2:1 r:1 G2:1 r:1 | F2:1 r:1 C2:1 r:1 | F2:1 r:1 D2:1 r:1 | G2:1 r:1 Bb1:1 r:1 | C2:1 r:1 C2:1 E2:1 | F2:1 C2:1 F1:1 r:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -21.5, hall: 0.14, lage: 0.05, locker: 0.008)
    ..spiele('F2:1 r:3 | Bb1:1 r:3 | C2:1 r:3 | F2:1 r:1 C2:1 r:1 |', v: 0.5)
    ..spiele(bassA, takt: 5, v: 0.54)
    ..spiele(bassA, takt: 13, v: 0.56)
    ..spiele('D2:2 A1:2 | A1:2 E2:2 | D2:2 F2:2 | A1:2 C#2:2 | G1:2 D2:2 | C2:2 E2:2 | F2:2 G1:2 | C2:2 E2:1 C2:1 |', takt: 21, v: 0.54)
    ..spiele(bassA, takt: 29, v: 0.56)
    ..spiele(bassA, takt: 37, v: 0.48)
    ..spiele('F2:1 r:3 | Bb1:1 r:3 | C2:1 r:3 | F2:1 r:1 C2:1 r:1 |', takt: 45, v: 0.46);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.28, lage: 0.08, locker: 0.012)
    ..spiele(a, takt: 5, v: 0.54)
    ..spiele(a, takt: 29, v: 0.58);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23.5, hall: 0.26, lage: -0.12, locker: 0.014)
    ..spiele('r:3 F3:.5 E3:.5 | D3:2 r:2 | r:3 E3:.5 D3:.5 | C3:2 r:2 | r:3 F3:.5 E3:.5 | D3:2 G3:2 | C3:1 r:1 C3:1 E3:1 | F3:2 r:2 |', takt: 13, v: 0.5)
    ..spiele('r:3 F3:.5 E3:.5 | D3:2 r:2 | r:3 E3:.5 D3:.5 | C3:2 r:2 | r:3 F3:.5 E3:.5 | D3:2 G3:2 | C3:1 r:1 C3:1 E3:1 | F3:2 r:2 |', takt: 29, v: 0.46);
  p.stimme('vibraphon', klang: vibraphon, pegel: -23.5, hall: 0.36, lage: 0.26, locker: 0.012)
    ..spiele(a, takt: 13, v: 0.5)
    ..spiele('r:2 A5:1 r:1 | r:2 F5:1 D5:1 | r:4 | r:2 C5:.5 F5:.5 A5:1 |', takt: 45, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.4, lage: 0.2, locker: 0.018)
    ..spiele(b, takt: 21, v: 0.52)
    ..spiele('A4:4 | D5:3 r:1 | G4:4 | A4:3 r:1 | A4:4 | Bb4:2 D5:2 | C5:2 G4:2 | A4:2 r:2 |', takt: 37, v: 0.4);
  p.stimme('besen', klang: besenKreis, pegel: -31, hall: 0.12, lage: 0.1, locker: 0.008).muster('5...6...5...6...', anzahl: 48, dauer: 0.9);
  return p;
}

/// Hände, die mitklatschen: ein Dutzend Leute, keiner ganz genau.
Probe _klatschen(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(0.22);
  for (var k = 0; k < 9; k++) {
    final ab = ((0.004 + 0.022 * z.naechste()) * musikRate).round(), lage = z.rauschen().clamp(-1.0, 1.0), f = Filter.band(950 + 1100 * z.naechste(), q: 1.4), tau = 0.007 + 0.006 * z.naechste();
    for (var i = 0; ab + i < p.l.length; i++) {
      final x = f.schritt(z.rauschen()) * v * 0.3 * math.exp(-i / (tau * musikRate));
      p.l[ab + i] += x * (0.5 - 0.4 * lage);
      p.r[ab + i] += x * (0.5 + 0.4 * lage);
    }
  }
  kanten(p, ein: 0.0005, aus: 0.03);
  return p;
}

/// Das Krokodil kann Triangel.
Probe _triangel(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List(((dauer + 0.5) * musikRate).round());
  for (final (f, a, t) in const [(1480.0, 0.25, 0.8), (3120.0, 0.5, 1.6), (4710.0, 0.42, 1.3), (6890.0, 0.3, 0.9), (9230.0, 0.16, 0.5)]) {
    mode(p, f * (1 + 0.002 * z.rauschen()), a * v * 0.4, math.min(t, dauer * 1.6), phase: 6 * z.naechste());
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0008, aus: 0.05);
  return q;
}

/// Ein Stiefel auf Pflaster, mit ganzer Sohle.
Probe _fuss(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.24 * musikRate).round()), f = Filter.band(420, q: 0.7);
  for (final (h, a, t) in const [(74.0, 0.8, 0.09), (131.0, 0.4, 0.06), (212.0, 0.2, 0.04)]) {
    mode(p, h, a * v, t);
  }
  for (var i = 0; i < p.length; i++) {
    p[i] += f.schritt(z.rauschen()) * 0.5 * v * math.exp(-i / (0.012 * musikRate));
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0008, aus: 0.04);
  return q;
}

/// „Wer fängt an?“ in C-Dur: das Lied vom Lichterfest. Erst eine Geige allein
/// (beim zweiten Mal mit dem Fuß), dann einer nach dem anderen, bis der ganze
/// Markt klatscht und ein Krokodil die Triangel schlägt.
Partitur lichterfest() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 76, swing: 0.53, raum: Raum.saal, samen: 814, glanz: 1.0);
  const b = 'E5:1.5 E5:.5 E5:1 C5:1 | D5:1 C5:1 A4:2 | A4:1.5 B4:.5 C5:1 A4:1 | B4:1 G#4:1 E4:2 | A4:1 C5:1 E5:1.5 D5:.5 | C5:1 D5:1 E5:2 | F5:1 E5:1 D5:1 B4:1 |';
  const trioA = 'A4:1 C5:1 F5:2 | E5:1 D5:1 C5:2 | D5:1 Bb4:1 G4:1 Bb4:1 | A4:3 r:1 | A4:1 C5:1 F5:2 | G5:1 F5:1 D5:2 | C5:1 E5:1 D5:1 G4:1 |';
  const akkL = 'E3+G3+C4 F3+G3+B3 E3+G3+C4/F3+G3+B3 E3+G3+C4 E3+G3+C4 F3+G3+B3 F3+A3+C4/F3+G3+B3 E3+G3+C4';
  const akkB = 'E3+A3+C4 F3+A3+C4 E3+A3+C4 E3+G#3+B3 E3+A3+C4 F3+A3+C4/E3+G3+C4 F3+A3+D4/F3+G3+B3 F3+G3+B3';
  const akkT = 'F3+A3+C4 F3+A3+C4 G3+Bb3+D4 F3+A3+C4 F3+A3+C4 F3+Bb3+D4 E3+Bb3+C4 F3+A3+C4';
  const akkT2 = 'F3+A3+C4 F3+A3+C4 G3+Bb3+D4 F3+A3+C4 F3+A3+C4 F3+Bb3+D4 E3+Bb3+C4 F3+A3+C4/F3+G3+B3';
  const nach = ['1:.4@.46 3:.4@.46'];
  // Ilja fängt an.
  p.stimme('geige', linie: LinienArt.geige, pegel: -21, hall: 0.34, lage: 0.16, locker: 0.012)
    ..spiele('$_lied $_auftakt', v: 0.56)
    ..spiele('$_lied C5:2 r:2 |', takt: 9, v: 0.62)
    ..spiele('C5:2 A4:2 | A4:2 F4:2 | E4:2 A4:2 | G#4:4 | C5:2 A4:2 | A4:2 G4:2 | A4:2 F4:2 | G4:1 C5:1 D5:1 E5:1 |', takt: 17, v: 0.44)
    ..spiele('$_lied $_schluss', takt: 25, v: 0.64)
    ..spiele('C5:2 A4:2 | A4:2 F4:2 | E4:2 A4:2 | G#4:4 | C5:2 A4:2 | A4:2 G4:2 | A4:2 F4:2 | G4:1 C5:1 D5:1 E5:1 |', takt: 49, um: 12, v: 0.42)
    ..spiele('$_lied $_auftakt', takt: 57, v: 0.66)
    // Beim letzten Mal läuft er oben darüber weg.
    ..spiele('E5:.5 G5:.5 C6:.5 G5:.5 E5:.5 G5:.5 C6:.5 G5:.5 | D5:.5 G5:.5 B5:.5 G5:.5 D5:.5 G5:.5 B5:.5 G5:.5 | E5:.5 G5:.5 C6:.5 G5:.5 F5:.5 G5:.5 B5:.5 G5:.5 | C6:1 G5:1 E5:1 G5:1 | '
        'E5:.5 G5:.5 C6:.5 G5:.5 E5:.5 G5:.5 C6:.5 G5:.5 | D5:.5 G5:.5 B5:.5 G5:.5 D5:.5 G5:.5 B5:.5 G5:.5 | A5:1 C6:1 B5:1 D6:1 | C6:3 r:1 |', takt: 65, v: 0.54)
    ..spiele('G5:2 E5:1 D5:1 | C5:1 D5:2 G4:1 | C5:3 r:1 | r:1 C5:1 D5:1 E5:1 |', takt: 73, v: 0.46);
  // Dann das Akkordeon.
  p.stimme('akkordeon', klang: akkordeon, pegel: -22.5, hall: 0.26, lage: -0.24, locker: 0.012)
    ..begleite(akkL, nach, takt: 9, v: 0.42)
    ..begleite(akkB, nach, takt: 17, v: 0.42)
    ..begleite(akkL, nach, takt: 25, v: 0.46)
    ..spiele('$trioA F4:3 r:1 |', takt: 33, v: 0.52)
    ..begleite(akkT2, nach, takt: 41, v: 0.4)
    ..begleite(akkB, nach, takt: 49, v: 0.44)
    ..begleite(akkL, nach, takt: 57, v: 0.48)
    ..begleite(akkL, nach, takt: 65, v: 0.5)
    ..begleite('E3+G3+C4 F3+G3+B3 E3+G3+C4 E3+G3+C4', const ['1:.4@.36'], takt: 73, v: 0.34);
  // Berta hat einen Kontrabass, das wusste keiner.
  const bassL = 'C2:1 r:1 G2:1 r:1 | G1:1 r:1 D2:1 r:1 | C2:1 r:1 G1:1 r:1 | C2:1 r:1 G2:1 r:1 | C2:1 r:1 G2:1 r:1 | G1:1 r:1 D2:1 r:1 | F2:1 r:1 G2:1 r:1 | C2:1 G1:1 C2:1 r:1 |';
  const bassB = 'A1:1 r:1 E2:1 r:1 | F2:1 r:1 C2:1 r:1 | A1:1 r:1 E2:1 r:1 | E2:1 r:1 B1:1 r:1 | A1:1 r:1 E2:1 r:1 | F2:1 r:1 C2:1 r:1 | D2:1 r:1 G1:1 r:1 | G1:1 A1:1 B1:1 r:1 |';
  const bassT = 'F2:1 r:1 C2:1 r:1 | F2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | F2:1 r:1 C2:1 r:1 | F2:1 r:1 A2:1 r:1 | Bb1:1 r:1 F2:1 r:1 | C2:1 r:1 E2:1 r:1 | F2:1 C2:1 F1:1 r:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.14, lage: 0.04, locker: 0.008)
    ..spiele(bassL, takt: 9, v: 0.58)
    ..spiele(bassB, takt: 17, v: 0.6)
    ..spiele(bassL, takt: 25, v: 0.62)
    ..spiele(bassT, takt: 33, v: 0.56)
    ..spiele('${bassT.substring(0, bassT.lastIndexOf('F2:1 C2'))}F2:1 r:1 G1:1 B1:1 |', takt: 41, v: 0.58)
    ..spiele(bassB, takt: 49, v: 0.62)
    ..spiele(bassL, takt: 57, v: 0.64)
    ..spiele(bassL, takt: 65, v: 0.66)
    ..spiele('C2:1 r:3 | G1:1 r:3 | C2:1 r:3 | r:4 |', takt: 73, v: 0.5);
  // Aus einem offenen Fenster kommt eine Trompete herunter.
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -22.5, hall: 0.36, lage: -0.1, locker: 0.012)
    ..spiele('$b G4:3 r:1 |', takt: 17, v: 0.56)
    ..spiele('$trioA A4:2 B4:2 |', takt: 41, v: 0.5)
    ..spiele('$b G4:3 r:1 |', takt: 49, v: 0.6)
    ..spiele('$_lied $_schluss', takt: 65, v: 0.62);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23, hall: 0.28, lage: 0.3, locker: 0.012)
    ..spiele('E4:2 G4:2 | F4:2 D4:2 | E4:2 F4:2 | E4:3 r:1 | E4:2 G4:2 | F4:2 D4:2 | F4:2 G4:2 | E4:3 r:1 |', takt: 25, v: 0.46)
    ..spiele('r:3 C5:.5 A4:.5 | F4:2 r:2 | r:3 D5:.5 Bb4:.5 | F4:1 A4:1 C5:1 r:1 | r:3 C5:.5 A4:.5 | F4:2 Bb4:2 | G4:2 E4:2 | F4:3 r:1 |', takt: 33, v: 0.44)
    ..spiele('r:3 C5:.5 A4:.5 | F4:2 r:2 | r:3 D5:.5 Bb4:.5 | F4:1 A4:1 C5:1 r:1 | r:3 C5:.5 A4:.5 | F4:2 Bb4:2 | G4:2 E4:2 | F4:1 G4:1 A4:1 B4:1 |', takt: 41, um: 12, v: 0.42)
    ..spiele('E5:2 G5:2 | F5:2 D5:2 | E5:2 F5:2 | E5:3 r:1 | E5:2 G5:2 | F5:2 D5:2 | F5:2 G5:2 | E5:3 r:1 |', takt: 57, v: 0.44)
    ..spiele('E4:2 G4:2 | F4:2 D4:2 | E4:2 F4:2 | E4:3 r:1 | E4:2 G4:2 | F4:2 D4:2 | F4:2 G4:2 | E4:3 r:1 |', takt: 65, v: 0.48);
  // Kinder mit einem Glockenspiel, ab hier weiß jeder, wie es geht.
  p.stimme('glocken', klang: spieluhr, pegel: -26, hall: 0.36, lage: 0.4, locker: 0.014)
    ..spiele('$_lied $_schluss', takt: 65, um: 12, v: 0.44)
    ..spiele('r:4 | r:4 | r:1 E6:.5 G6:.5 C7:1 r:1 | r:4 |', takt: 73, v: 0.4);
  p.stimme('fuss', klang: _fuss, pegel: -24.5, hall: 0.14, lage: 0.12, locker: 0.006)
    ..muster('7.......7.......', takt: 9, anzahl: 24, dauer: 0.2)
    ..muster('5.......5.......', takt: 33, anzahl: 16, dauer: 0.2)
    ..muster('8.......8.......', takt: 49, anzahl: 24, dauer: 0.2)
    ..muster('7.......7.......', takt: 73, anzahl: 3, dauer: 0.2);
  p.stimme('klatschen', klang: _klatschen, pegel: -26, hall: 0.3, locker: 0.012)
    ..muster('....6.......7...', takt: 25, anzahl: 8, dauer: 0.2)
    ..muster('....6.......7...', takt: 49, anzahl: 8, dauer: 0.2)
    ..muster('....8.......8...', takt: 57, anzahl: 16, dauer: 0.2);
  p.stimme('triangel', klang: _triangel, pegel: -31, hall: 0.3, lage: -0.42, locker: 0.02)
    ..muster('5...............', takt: 41, anzahl: 8, dauer: 0.7)
    ..muster('6.4.6.4.6.4.6.4.', takt: 57, anzahl: 7, dauer: 0.12)
    ..muster('7.......6.......', takt: 65, anzahl: 8, dauer: 0.7);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -25, hall: 0.18, lage: -0.38, locker: 0.01)
    ..begleite(akkT, nach, takt: 33, v: 0.4)
    ..begleite(akkT2, nach, takt: 41, v: 0.42)
    ..begleite(akkB, nach, takt: 49, v: 0.42)
    ..begleite(akkL, const ['1:.3@.44 1.5:.2@.3 3:.3@.46 3.5:.2@.3'], takt: 57, v: 0.44)
    ..begleite(akkL, const ['1:.3@.46 1.5:.2@.32 3:.3@.48 3.5:.2@.32'], takt: 65, v: 0.46);
  return p;
}

/// „Dreißig Schritte Abstand“ in c-Moll: Man folgt jemandem durch die Stadt.
/// Der Bass geht, wie der andere geht. In der Mitte bleibt man stehen und sieht
/// sehr interessiert in ein Schaufenster. Wird es eng, dreht sich vorne jemand um.
Partitur beschattung() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 48, swing: 0.62, raum: Raum.zimmer, samen: 815, glanz: 0.8);
  const a = 'r:.5 C4:.5 Eb4:.5 G4:.5 B4:1 G4:1 | Ab4:1.5 G4:.5 Eb4:1 r:1 | r:.5 C4:.5 Eb4:.5 F4:.5 Ab4:1 F4:1 | G4:3 r:1 | r:.5 C4:.5 Eb4:.5 G4:.5 B4:1 D5:1 | C5:1.5 Ab4:.5 F4:1 r:1 | D4:.5 F4:.5 Ab4:1 G4:.5 F4:.5 D4:1 | C4:2 r:2 |';
  const b = 'G4:2 Bb4:1 Eb5:1 | D5:3 Bb4:1 | C5:2 Ab4:1 C5:1 | B4:3 r:1 | Eb5:2 D5:1 C5:1 | Ab4:2 C5:2 | D5:1 C5:.5 A4:.5 F#4:1 A4:1 | G4:2 B4:1 D5:1 |';
  const akkA = 'Eb3+G3+B3 Eb3+Ab3+C4 F3+Ab3+C4 F3+G3+B3 Eb3+G3+B3 F3+Ab3+C4 F3+Ab3+D4/F3+G3+B3 Eb3+G3+C4';
  const akkB = 'Eb3+G3+Bb3 D3+F3+Bb3 Eb3+Ab3+C4 D3+G3+B3 Eb3+G3+C4 Eb3+Ab3+C4 F#3+A3+C4 F3+G3+B3';
  const bassA = 'C2:.8 r:.2 Eb2:.8 r:.2 G2:.8 r:.2 B1:.8 r:.2 | Ab1:.8 r:.2 C2:.8 r:.2 Eb2:.8 r:.2 G2:.8 r:.2 | F2:.8 r:.2 Eb2:.8 r:.2 C2:.8 r:.2 Ab1:.8 r:.2 | G1:.8 r:.2 B1:.8 r:.2 D2:.8 r:.2 F2:.8 r:.2 | '
      'C2:.8 r:.2 Eb2:.8 r:.2 G2:.8 r:.2 Bb2:.8 r:.2 | Ab2:.8 r:.2 F2:.8 r:.2 C2:.8 r:.2 Eb2:.8 r:.2 | D2:.8 r:.2 Ab2:.8 r:.2 G2:.8 r:.2 G1:.8 r:.2 | C2:.8 r:.2 G1:.8 r:.2 C2:.8 r:1.2 |';
  const bassB = 'Eb2:.8 r:.2 G2:.8 r:.2 Bb2:.8 r:.2 G2:.8 r:.2 | Bb1:.8 r:.2 D2:.8 r:.2 F2:.8 r:.2 Ab2:.8 r:.2 | Ab1:.8 r:.2 C2:.8 r:.2 Eb2:.8 r:.2 C2:.8 r:.2 | G1:.8 r:.2 B1:.8 r:.2 D2:.8 r:.2 F2:.8 r:.2 | '
      'C2:.8 r:.2 G2:.8 r:.2 Eb2:.8 r:.2 C2:.8 r:.2 | Ab1:.8 r:.2 Eb2:.8 r:.2 C2:.8 r:.2 Ab1:.8 r:.2 | D2:.8 r:.2 F#2:.8 r:.2 A2:.8 r:.2 C3:.8 r:.2 | B2:.8 r:.2 G2:.8 r:.2 F2:.8 r:.2 D2:.8 r:.2 |';
  p.stimme('bass', klang: kontrabass, pegel: -21, hall: 0.14, lage: -0.04, locker: 0.005)
    ..spiele('C2:.8 r:.2 G1:.8 r:.2 C2:.8 r:.2 D2:.8 r:.2 | Eb2:.8 r:.2 D2:.8 r:.2 C2:.8 r:.2 B1:.8 r:.2 | C2:.8 r:.2 G1:.8 r:.2 C2:.8 r:.2 D2:.8 r:.2 | Eb2:.8 r:.2 D2:.8 r:.2 G1:.8 r:1.2 |', v: 0.56)
    ..spiele(bassA, takt: 5, v: 0.6)
    ..spiele(bassA, takt: 13, v: 0.6)
    ..spiele(bassB, takt: 21, v: 0.62)
    ..spiele(bassA, takt: 29, v: 0.62)
    // Stehen bleiben. Schaufenster.
    ..spiele('C2:1 r:3 | r:4 | F2:1 r:3 | r:4 | Ab1:1 r:3 | r:4 | G1:1 r:3 | r:2 G1:.8 r:.2 B1:.8 r:.2 |', takt: 37, v: 0.5)
    ..spiele('C2:.8 r:.2 G1:.8 r:.2 C2:.8 r:.2 D2:.8 r:.2 | Eb2:.8 r:.2 D2:.8 r:.2 C2:.8 r:.2 B1:.8 r:.2 | C2:.8 r:.2 G1:.8 r:.2 C2:.8 r:.2 D2:.8 r:.2 | Eb2:.8 r:.2 D2:.8 r:.2 B1:.8 r:.2 G1:.8 r:.2 |', takt: 45, v: 0.56);
  // Zwei Paar Schuhe. Das zweite ist leiser und kommt einen Hauch später.
  p.stimme('vorne', klang: randschlag, pegel: -29, hall: 0.3, lage: 0.3, locker: 0.003)
    ..muster('6...5...6...5...', anzahl: 36)
    ..muster('6...5...6...5...', takt: 45, anzahl: 4);
  p.stimme('hinten', klang: besenTipp, pegel: -31, hall: 0.16, lage: -0.28, locker: 0.006)
    ..muster('..4...4...4...4.', anzahl: 36)
    ..muster('..4...4...4...4.', takt: 45, anzahl: 4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.26, lage: 0.12, locker: 0.012)
    ..spiele(a, takt: 5, um: -12, v: 0.56)
    ..spiele(a, takt: 29, v: 0.56);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23.5, hall: 0.24, lage: -0.2, locker: 0.012)
    ..spiele(a, takt: 13, um: -12, v: 0.54)
    ..spiele('C3:4 | Ab2:4 | F3:4 | G2:3 r:1 | C3:4 | F3:4 | D3:2 G2:2 | C3:2 r:2 |', takt: 29, v: 0.4);
  p.stimme('vibraphon', klang: vibraphon, pegel: -24.5, hall: 0.34, lage: 0.34, locker: 0.012)
    ..begleite(akkA, const ['1.5:.4@.36 3.5:.4@.34', '1:.4@.36 2.5:.6@.34'], takt: 13, v: 0.36)
    ..begleite(akkB, const ['1.5:.4@.36 3.5:.4@.34'], takt: 21, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.36, lage: 0.22, locker: 0.016).spiele(b, takt: 21, v: 0.52);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.22, lage: -0.32, locker: 0.008)
    ..begleite(akkA, const ['1.5:.3@.38 3.5:.3@.36'], takt: 5, v: 0.38)
    ..begleite(akkA, const ['1.5:.3@.4 3.5:.3@.38'], takt: 29, v: 0.4);
  // Im Schaufenster dreht sich ein Karussell für Hüte.
  p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.44, lage: 0.1, locker: 0.01)
      .spiele('C5:1 Eb5:1 B5:1 G5:1 | C6:2 r:2 | F5:1 Ab5:1 C6:1 Ab5:1 | F5:2 r:2 | Ab5:1 C6:1 Eb6:1 C6:1 | G5:2 r:2 | G5:1 B5:1 D6:1 F6:1 | B5:1 G5:1 r:2 |', takt: 37, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.36)
    ..begleite(akkB, const ['0:3.8@.34'], takt: 21, v: 0.34)
    ..begleite('Eb3+G3+C4 Eb3+G3+C4 F3+Ab3+C4 F3+Ab3+C4 Eb3+Ab3+C4 Eb3+Ab3+C4 F3+G3+B3 F3+G3+B3', const ['0:3.8@.28'], takt: 37, v: 0.28);

  // --- Der Druck: Er hat sich umgedreht ---
  p.stimme('hut', klang: hihat, pegel: -29, hall: 0.1, lage: 0.24, locker: 0.002, stamm: 'spannung').muster('5.3.6.3.5.3.6.33', anzahl: 48, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -25.5, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....8.7.....', anzahl: 48, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -25, hall: 0.2, stamm: 'spannung')
    ..spiele('C2:4 | C2:4 | C2:4 | C2:2 B1:2 |', v: 0.46)
    ..spiele('C2:4 | Ab1:4 | F2:4 | G1:4 | C2:4 | F2:4 | D2:2 G1:2 | C2:4 |', takt: 5, v: 0.48)
    ..spiele('C2:4 | Ab1:4 | F2:4 | G1:4 | C2:4 | F2:4 | D2:2 G1:2 | C2:4 |', takt: 13, v: 0.5)
    ..spiele('Eb2:4 | Bb1:4 | Ab1:4 | G1:4 | C2:4 | Ab1:4 | D2:4 | G1:4 |', takt: 21, v: 0.5)
    ..spiele('C2:4 | Ab1:4 | F2:4 | G1:4 | C2:4 | F2:4 | D2:2 G1:2 | C2:4 |', takt: 29, v: 0.52)
    ..spiele('C2:4 | C2:4 | F2:4 | F2:4 | Ab1:4 | Ab1:4 | G1:4 | G1:4 |', takt: 37, v: 0.5)
    ..spiele('C2:4 | C2:4 | C2:4 | C2:2 B1:2 |', takt: 45, v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, pegel: -25.5, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite(akkA, const ['0:3.9@.4'], takt: 5, um: 12, v: 0.4)
    ..begleite(akkA, const ['0:3.9@.44'], takt: 13, um: 12, v: 0.44)
    ..begleite(akkB, const ['0:3.9@.46'], takt: 21, um: 12, v: 0.46)
    ..begleite(akkA, const ['0:3.9@.48'], takt: 29, um: 12, v: 0.48)
    ..begleite('Eb4+G4+C5 Eb4+G4+B4 F4+Ab4+C5 F4+Ab4+B4 Eb4+Ab4+C5 Eb4+Ab4+D5 F4+G4+B4 F4+Ab4+B4', const ['0:3.9@.42'], takt: 37, v: 0.42)
    ..begleite('Eb4+G4+C5 Eb4+G4+B4 Eb4+G4+C5 F4+G4+B4', const ['0:3.9@.4'], takt: 45, v: 0.4)
    ..begleite('Eb4+G4+C5 Eb4+G4+B4 Eb4+G4+C5 F4+G4+B4', const ['0:3.9@.36'], v: 0.36);
  p.stimme('stich', klang: blech, pegel: -26.5, hall: 0.34, lage: -0.16, locker: 0.006, stamm: 'spannung')
    ..spiele('r:4 | r:3 C4+Eb4+B4:.5 r:.5 | r:4 | r:2 D4+F4+B4:.5 r:1.5 | r:4 | r:3 C4+F4+Ab4:.5 r:.5 | r:4 | r:2 C4+Eb4+B4:.5 r:1.5 |', takt: 13, v: 0.56)
    ..spiele('r:4 | r:3 C4+Eb4+B4:.5 r:.5 | r:4 | r:2 D4+F4+B4:.5 r:1.5 | r:4 | r:3 C4+F4+Ab4:.5 r:.5 | r:4 | r:2 C4+Eb4+B4:.5 r:1.5 |', takt: 29, v: 0.6);
  return p;
}

/// Ilja spielt auf der Straße, allein, in h-Moll. Es ist alt, und er kann es
/// im Schlaf, aber er spielt es nie so. Der Klang steht auf dem Pflaster.
Partitur iljasGeige() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 16, raum: Raum.saal, samen: 816, glanz: 0.6);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20, hall: 0.3, locker: 0.03)
    ..spiele('F#4:1 B4:1 D5:1.5 C#5:.5 | A#4:2 F#4:1 r:1 | G4:1 B4:.5 E5:.5 D5:1.5 C#5:.5 | B4:3 r:1 | F#5:1.5 E5:.5 D5:1 C#5:1 | D5:.5 C#5:.5 B4:1 G4:2 | E4:.5 G4:.5 C#5:1 B4:.5 A#4:.5 F#4:1 | B4:3 r:1 |', v: 0.6)
    ..spiele('D5:.5 E5:.5 F#5:1 A5:1.5 G5:.5 | F#5:2 D5:1 r:1 | E5:.5 F#5:.5 G5:1 B5:1.5 A5:.5 | F#5:3 r:1 | G5:1 F#5:.5 E5:.5 D5:1 C#5:1 | B4:1 E5:1 D5:.5 C#5:.5 B4:1 | A#4:1 C#5:1 E5:1 G4:.5 F#4:.5 | B4:3 r:1 |', takt: 9, v: 0.64);
  // Eine leere Saite, die er mitnimmt.
  p.stimme('unten', linie: LinienArt.geige, pegel: -27, hall: 0.3, lage: 0.04, locker: 0.03)
      .spiele('r:4 | r:2 A#3:2 | r:4 | r:1 F#4:2 r:1 | r:4 | r:4 | r:4 | r:1 F#4:2 r:1 | r:4 | r:1 A4:2 r:1 | r:4 | r:1 D5:2 r:1 | r:4 | r:4 | r:4 | r:1 F#4:2 r:1 |', v: 0.4);
  return p;
}

/// Boule im Stadtpark: „Lauf, Gerda!“ in G-Dur. Jemand pfeift, als hätte er den ganzen Nachmittag Zeit, der Bass geht in großen
/// Schritten über den Kies, und das Xylophon zählt nach, wer näher liegt. Gerda ist das Schweinchen. Die zweite Spur kommt, wenn
/// es knapp wird: Dann steht der ganze Park um zwölf Uhr mittags da, mit Westerngitarre und Hufgeklapper, wegen einer Kugel.
Partitur boule() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 48, swing: 0.6, raum: Raum.zimmer, samen: 816, glanz: 1.1);
  const akkA = 'G3+B3+D4 G#3+B3+E4 G3+C4+E4 A3+C4+F#4 G3+B3+D4 F3+B3+D4 G3+C4+E4/G3+C4+Eb4 G3+B3+D4/A3+C4+F#4', akkAus = 'G3+B3+D4 G#3+B3+E4 G3+C4+E4 A3+C4+F#4 G3+B3+D4 F3+B3+D4 G3+C4+E4/G3+C4+Eb4 G3+B3+D4';
  const akkB = 'G3+B3+E4 F#3+A3+D#4 G3+B3+E4 G3+C#4+E4 G3+C4+E4 G3+B3+D4 G3+C#4+E4 A3+C4+F#4';
  const kopf = 'D5:1 B4:.5 D5:.5 G5:1 r:1 | E5:1 D5:.5 E5:.5 G#5:1 r:1 | A5:1.5 G5:.5 E5:1 C5:1 | F#5:1.5 E5:.5 D5:2 | D5:1 B4:.5 D5:.5 G5:1 B5:1 | A5:1 G5:.5 F5:.5 D5:2 | E5:1 G5:1 Eb5:1 G5:1 | ';
  const weise = '${kopf}D5:1 B4:1 A4:1 r:1 |', weiseAus = '${kopf}D5:.5 B4:.5 A4:.5 B4:.5 G4:1 r:1 |';
  const mitte = 'B4:1 E5:1 G5:1.5 F#5:.5 | F#5:1 D#5:1 B4:2 | E5:1 G5:1 B5:1.5 A5:.5 | A5:1 G5:1 E5:1 C#5:1 | C5:1 E5:1 G5:1.5 E5:.5 | D5:1 B4:1 G4:2 | E5:1 C#5:1 G5:1.5 E5:.5 | F#5:1 A5:1 D5:1 r:1 |';
  // Takte: 1 Auftakt, 5 Weise, 13 noch einmal, 21 Mitte, 29 Weise mit Vibraphon, 37 alle, 45 aus.
  p.stimme('gitarre', klang: schlaggitarre, pegel: -24.5, hall: 0.14, lage: -0.32, locker: 0.01)
    ..begleite('G3+B3+D4 G3+B3+D4 A3+C4+F#4 A3+C4+F#4', const ['1:.4@.4 3:.4@.44'], v: 0.36)
    ..begleite(akkA, const ['1:.4@.42 3:.4@.46', '1:.4@.42 2.5:.3@.3 3:.4@.46'], takt: 5, v: 0.38)
    ..begleite(akkAus, const ['1:.4@.42 3:.4@.46', '1:.4@.42 2.5:.3@.3 3:.4@.46'], takt: 13, v: 0.38)
    ..begleite(akkB, const ['0:.9@.36 1:.4@.36 2:.9@.36 3:.4@.4'], takt: 21, v: 0.36)
    ..begleite(akkA, const ['1:.4@.42 3:.4@.46'], takt: 29, v: 0.36)
    ..begleite(akkAus, const ['1:.4@.44 3:.4@.48', '1:.4@.44 2.5:.3@.32 3:.4@.48'], takt: 37, v: 0.4)
    ..begleite('G3+B3+D4 A3+C4+F#4 G3+B3+D4 A3+C4+F#4', const ['1:.4@.36 3:.4@.38'], takt: 45, v: 0.34);
  const geht = 'G2:1 r:1 D2:1 r:1 | E2:1 r:1 B1:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 A1:1 r:1 | G2:1 r:1 D2:1 r:1 | G2:1 r:1 F2:1 r:1 | C2:1 r:1 Eb2:1 r:1 | ';
  const gehtB = 'E2:1 r:1 B1:1 r:1 | B1:1 r:1 F#2:1 r:1 | E2:1 r:1 G2:1 r:1 | A1:1 r:1 E2:1 r:1 | C2:1 r:1 G2:1 r:1 | G2:1 r:1 D2:1 r:1 | A1:1 r:1 C#2:1 r:1 | D2:1 r:1 A1:1 D2:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -21.5, hall: 0.1, lage: 0.04, locker: 0.008)
    ..spiele('G2:1 r:3 | G2:1 r:1 D2:1 r:1 | D2:1 r:3 | D2:1 r:1 A1:1 D2:1 |', v: 0.5)
    ..spiele('${geht}D2:1 r:1 D2:1 F#2:1 |', takt: 5, v: 0.54)
    ..spiele('${geht}G2:1 D2:1 G1:1 r:1 |', takt: 13, v: 0.54)
    ..spiele(gehtB, takt: 21, v: 0.52)
    ..spiele('${geht}D2:1 r:1 D2:1 F#2:1 |', takt: 29, v: 0.52)
    ..spiele('${geht}G2:1 D2:1 G1:1 r:1 |', takt: 37, v: 0.56)
    ..spiele('G2:1 r:3 | D2:1 r:3 | G2:1 r:1 D2:1 r:1 | D2:1 r:1 A1:1 D2:1 |', takt: 45, v: 0.48);
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -22.5, hall: 0.26, lage: 0.14, locker: 0.014)
    ..spiele(weise, takt: 5, v: 0.5)
    ..spiele(weiseAus, takt: 13, v: 0.52)
    ..spiele(weiseAus, takt: 37, v: 0.54)
    ..spiele('r:4 | r:4 | D5:1 B4:.5 D5:.5 G5:1 r:1 | r:4 |', takt: 45, v: 0.36);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.24, lage: -0.12, locker: 0.014)
    ..spiele('r:4 | r:3 B3:.5 D4:.5 | E4:2 r:2 | r:3 A3:.5 C4:.5 | D4:2 r:2 | r:3 D4:.5 F4:.5 | E4:2 Eb4:2 | D4:2 r:2 |', takt: 13, v: 0.4)
    ..spiele(mitte, takt: 21, v: 0.52)
    ..spiele('B3:3 r:1 | G#3:3 r:1 | C4:2 E4:2 | A3:3 r:1 | B3:3 r:1 | B3:2 F4:2 | E4:2 Eb4:2 | D4:2 r:2 |', takt: 37, v: 0.4);
  p.stimme('vibraphon', klang: vibraphon, pegel: -24, hall: 0.34, lage: 0.3, locker: 0.012).spiele(weise, takt: 29, v: 0.46);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23.5, hall: 0.2, lage: -0.2, locker: 0.014)
      .spiele('r:3 G3:.5 F#3:.5 | E3:2 r:2 | r:3 A3:.5 G3:.5 | F#3:2 r:2 | r:3 G3:.5 A3:.5 | B3:2 G3:2 | C4:1 G3:1 C4:1 Eb3:1 | D3:2 r:2 |', takt: 29, v: 0.46);
  // Das Xylophon misst nach: noch einen Daumen, noch einen halben.
  p.stimme('messen', klang: xylophon, pegel: -28.5, hall: 0.16, lage: 0.42, locker: 0.008)
    ..spiele('r:4 | r:3 D6:.5 B5:.5 | r:4 | r:3 A5:.5 F#5:.5 |', v: 0.4)
    ..spiele('r:3 B5:.5 D6:.5 | r:3 B5:.5 E6:.5 | r:4 | r:3 A5:.5 F#5:.5 | r:4 | r:3 B5:.5 G5:.5 | r:4 | r:2 r:.5 D6:.5 G6:1 |', takt: 13, v: 0.4)
    ..spiele('r:3 B5:.5 D6:.5 | r:3 B5:.5 E6:.5 | r:4 | r:3 A5:.5 F#5:.5 | r:4 | r:3 B5:.5 G5:.5 | r:4 | r:2 r:.5 D6:.5 G6:1 |', takt: 37, v: 0.44)
    ..spiele('r:3 D6:.5 B5:.5 | r:3 A5:.5 F#5:.5 | r:4 | r:3 A5:.5 F#5:.5 |', takt: 45, v: 0.36);
  p.stimme('besen', klang: besenKreis, pegel: -32, hall: 0.1, lage: 0.08, locker: 0.008).muster('5...6...5...6...', takt: 3, anzahl: 46, dauer: 0.9);

  // --- Zwölf Uhr mittags, im Stadtpark ---
  const reitet = 'G2:1.5 D3:.5 G3:2 | E3:1.5 D3:.5 B2:2 | A2:1.5 E3:.5 A3:2 | D3:1.5 C3:.5 A2:2 | G2:1.5 D3:.5 G3:2 | F3:1.5 D3:.5 B2:2 | C3:1 E3:1 Eb3:1 C3:1 | ';
  p.stimme('gitarre2', klang: twanggitarre, pegel: -23.5, hall: 0.4, lage: 0.22, locker: 0.012, stamm: 'spannung')
    ..spiele('G2:4 | r:2 D3:1 B2:1 | D3:4 | r:2 C3:1 A2:1 |', v: 0.5)
    ..spiele('${reitet}D3:2 D3:1 F#3:1 |', takt: 5, v: 0.52)
    ..spiele('${reitet}D3:1 B2:1 G2:2 |', takt: 13, v: 0.52)
    ..spiele('E3:3 G3:1 | F#3:3 D#3:1 | E3:3 B3:1 | A3:2 G3:1 E3:1 | C3:3 E3:1 | G3:2 D3:1 B2:1 | C#3:3 E3:1 | D3:2 C3:1 A2:1 |', takt: 21, v: 0.54)
    ..spiele('${reitet}D3:2 D3:1 F#3:1 |', takt: 29, v: 0.52)
    ..spiele('${reitet}D3:1 B2:1 G2:2 |', takt: 37, v: 0.54)
    ..spiele('G2:4 | D3:4 | G2:2 D3:1 B2:1 | D3:2 C3:1 A2:1 |', takt: 45, v: 0.48);
  p.stimme('hufe', klang: randschlag, pegel: -32, hall: 0.16, lage: -0.38, locker: 0.012, stamm: 'spannung', kette: [() => Filter.tief(2400)])
    ..muster('5..35..35..35..3', takt: 3, anzahl: 18)
    ..muster('5...5...5...5..3', takt: 21, anzahl: 8)
    ..muster('5..35..35..35..3', takt: 29, anzahl: 20);
  p.stimme('zittern', klang: zitterstreicher, pegel: -29.5, hall: 0.36, lage: -0.1, stamm: 'spannung')
    ..begleite(akkA, const ['0:3.9@.24', '0:3.9@.24', '0:3.9@.24', '0:3.9@.24', '0:3.9@.26', '0:3.9@.26', '0:1.9@.28 2:1.9@.28', '0:1.9@.28 2:1.9@.28'], takt: 5, v: 0.26)
    ..begleite(akkB, const ['0:3.9@.3'], takt: 21, v: 0.3)
    ..begleite(akkAus, const ['0:3.9@.26', '0:3.9@.26', '0:3.9@.26', '0:3.9@.26', '0:3.9@.28', '0:3.9@.28', '0:1.9@.3 2:1.9@.3', '0:3.9@.28'], takt: 37, v: 0.28);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -25, hall: 0.5, lage: -0.24, locker: 0.02, stamm: 'spannung')
    ..spiele('r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:2 D4:1 D4:1 |', takt: 13, v: 0.4)
    ..spiele('G4:3 B4:1 | A4:3 F#4:1 | G4:2 B4:1 E5:1 | E5:3 C#5:1 | E5:2 C5:1 G4:1 | B4:3 G4:1 | A4:2 C#5:1 E5:1 | D5:3 r:1 |', takt: 21, v: 0.42)
    ..spiele('r:4 | r:4 | r:4 | r:4 | B4:3 D5:1 | F4:3 G4:1 | G4:2 Eb4:2 | D4:3 r:1 |', takt: 37, v: 0.38);
  p.stimme('pauke', klang: pauke, pegel: -26.5, hall: 0.3, lage: 0.05, locker: 0.01, stamm: 'spannung')
    ..spiele('G2:4 | r:4 | D2:4 | r:3 D2:.5 D2:.5 |', v: 0.4)
    ..spiele('E2:4 | B1:4 | E2:4 | A1:4 | C2:4 | G2:4 | A1:4 | D2:2 D2:1 D2:.5 D2:.5 |', takt: 21, v: 0.42)
    ..spiele('G2:4 | D2:4 | G2:4 | D2:2 D2:1 D2:1 |', takt: 45, v: 0.36);
  return p;
}
