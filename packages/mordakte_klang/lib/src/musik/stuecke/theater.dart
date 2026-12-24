import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Ein Donnerstag in den Kammerspielen: ein Walzer, der nie selbst zu Ende geht,
// und das Verhör einer Frau, die anderer Leute Sätze fertig flüstert.

const _a = 'B4:1 D5:1 G5:1 | F#5:2 D5:1 | E5:1 C5:1 A4:1 | D5:2 r:1 | B4:1 D5:1 G5:1 | A5:2 F#5:1 | G5:1 E5:1 C#5:1 | D5:2 r:1 | '
    'C5:1 E5:1 A5:1 | G5:2 E5:1 | D5:1 B4:1 G4:1 | E5:2 r:1 | A4:1 C5:1 E5:1 | D5:1 F#4:1 A4:1 | r:3 | r:3 |';
const _b = 'G4:1 B4:1 E5:1 | D#5:2 B4:1 | E5:1 G5:1 F#5:1 | E5:2 r:1 | C5:1 E5:1 A5:1 | G5:2 E5:1 | F#5:1 D5:1 A4:1 | B4:2 r:1 | '
    'E5:1 C5:1 G4:1 | A4:2 C5:1 | B4:1 D5:1 G5:1 | F#5:2 E5:1 | D5:1 C5:1 A4:1 | F#4:1 A4:1 D5:1 | r:3 | r:3 |';
const _akkA = 'B3+D4+G4 A3+D4+F#4 A3+C4+E4 A3+C4+F#4 B3+D4+G4 A3+D4+F#4 A3+C#4+G4 A3+D4+F#4 A3+C4+E4 G3+C4+E4 B3+D4+G4 G3+C4+E4 A3+C4+E4 A3+C4+F#4 B3+D4+G4 B3+D4+G4';
const _akkB = 'G3+B3+E4 A3+B3+D#4 G3+B3+E4 G3+B3+E4 A3+C4+E4 G3+C4+E4 A3+D4+F#4 B3+D4+G4 G3+C4+E4 A3+C4+E4 B3+D4+G4 A3+D4+F#4 A3+C4+F#4 A3+C4+F#4 B3+D4+G4 A3+C4+F#4';

/// „Zwanzig Minuten Pause“, ein Walzer in G-Dur für ein Orchester, das in einen
/// Kasten passt. Die Melodie bricht jedes Mal vor dem letzten Ton ab. Dann
/// flüstert ihn jemand von unten, und alle tun so, als wäre nichts gewesen.
Partitur kammerspiele() {
  final p = Partitur(tempo: 138, zaehler: 3, takte: 96, raum: Raum.saal, samen: 831, glanz: 1.1);
  const bassA = 'G2:.8 r:2.2 | D2:.8 r:2.2 | A2:.8 r:2.2 | D2:.8 r:2.2 | G2:.8 r:2.2 | D2:.8 r:2.2 | A2:.8 r:2.2 | D2:.8 r:2.2 | '
      'A2:.8 r:2.2 | C2:.8 r:2.2 | G2:.8 r:2.2 | C2:.8 r:2.2 | A2:.8 r:2.2 | D2:.8 r:2.2 | G2:.8 r:2.2 | G2:.8 r:.2 D2:.8 r:1.2 |';
  const bassB = 'E2:.8 r:2.2 | B2:.8 r:2.2 | E2:.8 r:2.2 | G2:.8 r:2.2 | A2:.8 r:2.2 | C2:.8 r:2.2 | D2:.8 r:2.2 | G2:.8 r:2.2 | '
      'C2:.8 r:2.2 | A2:.8 r:2.2 | G2:.8 r:2.2 | D2:.8 r:2.2 | F#2:.8 r:2.2 | D2:.8 r:2.2 | G2:.8 r:2.2 | D2:.8 r:.2 F#2:.8 r:1.2 |';
  const gegen = 'D3:3 | F#3:3 | E3:2 C3:1 | A3:3 | D3:3 | A3:2 F#3:1 | G3:2 E3:1 | F#3:3 | E3:3 | G3:3 | B3:2 D3:1 | C3:3 | E3:3 | F#3:2 C3:1 | B2:3 | r:3 |';
  // Vierzehn Takte Pause, dann der eine Ton.
  const pause14 = 'r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 |';
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.32, lage: 0.16, locker: 0.014)
    ..spiele(_a, v: 0.52)
    ..spiele(_a, takt: 17, v: 0.56)
    ..spiele('B3:3 | A3:3 | B3:3 | B3:2 r:1 | C4:3 | C4:3 | D4:3 | D4:2 r:1 | C4:3 | C4:3 | D4:3 | D4:3 | C4:3 | A3:3 | B3:3 | r:3 |', takt: 33, v: 0.4)
    ..spiele(_b, takt: 65, v: 0.58)
    ..spiele(_a, takt: 81, v: 0.62);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.4, lage: -0.28, locker: 0.016)
    ..spiele(_b, takt: 33, v: 0.54)
    ..spiele(_a, takt: 49, v: 0.54)
    ..spiele('B5:3 | A5:3 | C6:3 | A5:2 r:1 | B5:3 | D6:3 | C#6:2 A5:1 | A5:2 r:1 | A5:3 | C6:3 | B5:3 | G5:2 r:1 | C6:3 | A5:2 F#5:1 | r:3 | r:3 |', takt: 81, v: 0.42);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.18, lage: 0.02, locker: 0.008)
    ..spiele(bassA, takt: 17, v: 0.54)
    ..spiele(bassB, takt: 33, v: 0.54)
    ..spiele(bassA, takt: 49, v: 0.56)
    ..spiele(bassB, takt: 65, v: 0.56)
    ..spiele(bassA, takt: 81, v: 0.6);
  p.stimme('klavier', klang: filzklavier, pegel: -23.5, hall: 0.26, lage: -0.16, locker: 0.01)
    ..begleite(_akkA, const ['0:2.6@.34'], v: 0.34)
    ..begleite(_akkA, const ['1:.6@.38 2:.6@.34'], takt: 17, v: 0.38)
    ..begleite(_akkB, const ['1:.6@.36 2:.6@.34'], takt: 33, v: 0.36)
    ..begleite(_akkA, const ['1:.6@.4 2:.6@.36'], takt: 49, v: 0.4)
    ..begleite(_akkB, const ['1:.6@.38 2:.6@.34'], takt: 65, v: 0.38)
    ..begleite(_akkA, const ['1:.6@.42 2:.6@.38'], takt: 81, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23, hall: 0.34, lage: -0.06, locker: 0.02)
    ..spiele(gegen, takt: 49, v: 0.44)
    ..spiele('E3:3 | D#3:3 | E3:3 | G3:2 r:1 | A3:3 | G3:3 | F#3:3 | G3:2 r:1 | E3:3 | C3:3 | D3:3 | F#3:3 | A3:3 | D3:3 | B2:3 | r:3 |', takt: 65, v: 0.44)
    ..spiele(gegen, takt: 81, v: 0.48);
  p.stimme('akkordeon', klang: akkordeon, pegel: -26, hall: 0.3, lage: 0.34, locker: 0.012)
    ..begleite(_akkA, const ['0:2.8@.28'], takt: 49, v: 0.28)
    ..begleite(_akkA, const ['0:2.8@.32'], takt: 81, v: 0.32);
  // Die Souffleuse. Man hört sie nur, weil gerade sonst niemand etwas sagt.
  final kasten = p.stimme('kasten', linie: LinienArt.altflote, pegel: -25, hall: 0.46, lage: 0.0, locker: 0.012);
  for (final (takt, ton) in const [(1, 'r:1 G4:2'), (17, 'r:1 G4:2'), (33, 'r:1 B4:1 G4:1'), (49, 'r:1 G4:2'), (65, 'r:1 B4:1 G4:1'), (81, 'r:1 G4:1 G5:1')]) {
    kasten.spiele('$pause14 $ton | r:3 |', takt: takt, v: 0.42);
  }
  p.stimme('celesta', klang: celesta, pegel: -27, hall: 0.5, lage: 0.42, locker: 0.012)
    ..spiele('r:3 | r:3 | r:3 | r:1 A5:1 F#5:1 | r:3 | r:3 | r:3 | r:1 F#5:1 A5:1 | r:3 | r:3 | r:3 | r:1 G5:1 C6:1 | r:3 | r:3 | r:3 | r:3 |', takt: 49, v: 0.38)
    ..spiele('r:3 | r:3 | r:3 | r:1 A5:1 F#5:1 | r:3 | r:3 | r:3 | r:1 F#5:1 A5:1 | r:3 | r:3 | r:3 | r:1 G5:1 C6:1 | r:3 | r:3 | r:3 | r:1 B5:1 D6:1 |', takt: 81, v: 0.4);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.14, lage: 0.1, locker: 0.006)
    ..muster('....5...4...', takt: 49, anzahl: 16)
    ..muster('....5...5.4.', takt: 81, anzahl: 16);
  return p;
}

/// „… hinterher“ in a-Moll: Die Klarinette hört immer einen Ton zu früh auf, und
/// aus dem Dunkeln sagt ihn jemand für sie. Beim letzten Mal sagt sie ihn selbst.
Partitur verhoerFluestern() {
  final p = Partitur(tempo: 88, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 832, glanz: 0.8);
  const satz = 'A3:.5 C4:.5 E4:1 D4:.5 C4:.5 r:1 | F4:.5 E4:.5 D4:1 F4:.5 A4:.5 r:1 | G#4:.5 B4:.5 D5:1 C5:.5 B4:.5 r:1 | C5:1 B4:.5 A4:.5 r:2 | '
      'A4:.5 C5:.5 F5:1 E5:.5 C5:.5 r:1 | D5:.5 C5:.5 A4:1 F4:.5 D4:.5 r:1 | E4:.5 G#4:.5 B4:1 D5:.5 B4:.5 r:1 | A4:1 r:3 |';
  const ganz = 'A3:.5 C4:.5 E4:1 D4:.5 C4:.5 A4:1 | F4:.5 E4:.5 D4:1 F4:.5 A4:.5 D5:1 | G#4:.5 B4:.5 D5:1 C5:.5 B4:.5 E5:1 | C5:1 B4:.5 A4:.5 A4:2 | '
      'A4:.5 C5:.5 F5:1 E5:.5 C5:.5 A4:1 | D5:.5 C5:.5 A4:1 F4:.5 D4:.5 A4:1 | E4:.5 G#4:.5 B4:1 D5:.5 B4:.5 G#4:1 | A4:3 r:1 |';
  const vor = 'r:3 A4:1 | r:3 D5:1 | r:3 E5:1 | r:2.5 E5:.5 A4:1 | r:3 A4:1 | r:3 A4:1 | r:3 G#4:1 | r:1 C5:.5 E5:.5 A5:2 |';
  const akk1 = 'A3+C4+E4 A3+D4+F4 G#3+B3+D4 A3+C4+E4 A3+C4+F4 A3+D4+F4 G#3+B3+D4 A3+C4+E4';
  const akk2 = 'G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 A3+C4+F4 A3+D4+F4 G#3+B3+E4 G#3+B3+D4';
  const bass1 = 'A2:.8 r:1.2 E2:.8 r:1.2 | D2:.8 r:1.2 A2:.8 r:1.2 | E2:.8 r:1.2 B2:.8 r:1.2 | A2:.8 r:1.2 E2:.8 r:1.2 | F2:.8 r:1.2 C2:.8 r:1.2 | D2:.8 r:1.2 F2:.8 r:1.2 | E2:.8 r:1.2 G#2:.8 r:1.2 | A2:.8 r:3.2 |';
  const bass2 = 'C2:.8 r:1.2 G2:.8 r:1.2 | G2:.8 r:1.2 D2:.8 r:1.2 | A2:.8 r:1.2 E2:.8 r:1.2 | E2:.8 r:1.2 B2:.8 r:1.2 | F2:.8 r:1.2 A2:.8 r:1.2 | D2:.8 r:1.2 F2:.8 r:1.2 | E2:.8 r:1.2 G#2:.8 r:1.2 | E2:.8 r:.2 F#2:.8 r:.2 G#2:.8 r:1.2 |';
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.26, lage: -0.14, locker: 0.014)
    ..spiele(satz, takt: 5, v: 0.52)
    ..spiele(satz, takt: 13, v: 0.54)
    ..spiele('r:2 E4:.5 G4:.5 C5:1 | r:4 | r:2 C4:.5 E4:.5 A4:1 | r:4 | r:2 C4:.5 F4:.5 A4:1 | r:4 | r:2 B3:.5 E4:.5 G#4:1 | r:4 |', takt: 21, v: 0.46)
    ..spiele(ganz, takt: 29, v: 0.56);
  p.stimme('fluestern', linie: LinienArt.altflote, pegel: -24.5, hall: 0.6, lage: 0.4, locker: 0.02)
    ..spiele('r:3 A4:1 | r:4 | r:3 E5:1 | r:4 |', v: 0.36)
    ..spiele(vor, takt: 5, v: 0.38)
    ..spiele(vor, takt: 13, v: 0.4)
    ..spiele('r:3 A4:1 | r:4 | r:3 E5:1 | r:4 |', takt: 37, v: 0.34);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.18, lage: 0.04, locker: 0.006)
    ..spiele('A2:.8 r:3.2 | A2:.8 r:1.2 E2:.8 r:1.2 | E2:.8 r:3.2 | A2:.8 r:1.2 E2:.8 r:1.2 |', v: 0.48)
    ..spiele(bass1, takt: 5, v: 0.52)
    ..spiele(bass1, takt: 13, v: 0.54)
    ..spiele(bass2, takt: 21, v: 0.52)
    ..spiele(bass1, takt: 29, v: 0.56)
    ..spiele('A2:.8 r:3.2 | A2:.8 r:1.2 E2:.8 r:1.2 | E2:.8 r:3.2 | A2:.8 r:1.2 E2:.8 r:1.2 |', takt: 37, v: 0.46);
  p.stimme('klavier', klang: filzklavier, pegel: -25.5, hall: 0.26, lage: 0.18, locker: 0.01)
    ..begleite(akk1, const ['1:.5@.34 3:.5@.3'], takt: 5, v: 0.34)
    ..begleite(akk1, const ['1:.5@.36 2:.4@.28 3:.5@.32'], takt: 13, v: 0.36)
    ..begleite(akk2, const ['0:1.8@.34 2:1.8@.3'], takt: 21, v: 0.34)
    ..begleite(akk1, const ['1:.5@.38 2:.4@.3 3:.5@.34'], takt: 29, v: 0.38);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.34, lage: -0.3, locker: 0.02)
    ..spiele('E3:2 G3:2 | D3:2 B2:2 | C3:2 E3:2 | B2:3 r:1 | A2:2 C3:2 | D3:2 F3:2 | E3:2 G#3:2 | B3:2 r:2 |', takt: 21, v: 0.5)
    ..spiele('E3:4 | F3:4 | D3:4 | C3:3 r:1 | C3:4 | A2:4 | B2:4 | A2:3 r:1 |', takt: 29, v: 0.4);
  // Eine Schere, die niemand haben will.
  p.stimme('schere', klang: randschlag, pegel: -33, hall: 0.3, lage: 0.5, locker: 0.004)
    ..muster('............4.3.', takt: 5, anzahl: 16)
    ..muster('............4.3.', takt: 37, anzahl: 4);

  // --- Der Druck: Alle beugen sich vor ---
  p.stimme('hut', klang: hihat, pegel: -30, hall: 0.1, lage: 0.24, locker: 0.002, stamm: 'spannung').muster('5...4.4.5...4.44', anzahl: 40, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....8.7.....', anzahl: 40, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -25.5, hall: 0.2, stamm: 'spannung')
    ..spiele('A1:4 | A1:4 | E2:4 | A1:4 |', v: 0.46)
    ..spiele('A1:4 | D2:4 | E2:4 | A1:4 | F2:4 | D2:4 | E2:4 | A1:4 |', takt: 5, v: 0.48)
    ..spiele('A1:4 | D2:4 | E2:4 | A1:4 | F2:4 | D2:4 | E2:4 | A1:4 |', takt: 13, v: 0.5)
    ..spiele('C2:4 | G1:4 | A1:4 | E2:4 | F2:4 | D2:4 | E2:4 | E2:4 |', takt: 21, v: 0.5)
    ..spiele('A1:4 | D2:4 | E2:4 | A1:4 | F2:4 | D2:4 | E2:4 | A1:4 |', takt: 29, v: 0.52)
    ..spiele('A1:4 | A1:4 | E2:4 | A1:4 |', takt: 37, v: 0.46);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26.5, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite('A3+C4+E4 A3+C4+E4 G#3+B3+D4 A3+C4+E4', const ['0:3.9@.36'], um: 12, v: 0.36)
    ..begleite(akk1, const ['0:3.9@.4'], takt: 5, um: 12, v: 0.4)
    ..begleite(akk1, const ['0:3.9@.42'], takt: 13, um: 12, v: 0.42)
    ..begleite(akk2, const ['0:3.9@.42'], takt: 21, um: 12, v: 0.42)
    ..begleite(akk1, const ['0:3.9@.46'], takt: 29, um: 12, v: 0.46)
    ..begleite('A3+C4+E4 A3+C4+E4 G#3+B3+D4 A3+C4+E4', const ['0:3.9@.38'], takt: 37, um: 12, v: 0.38);
  return p;
}
