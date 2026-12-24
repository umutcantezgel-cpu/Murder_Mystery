import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Heiligabend im Haus der Detektei: eine Melodie, die mit jeder Runde einen Platz
// mehr braucht, und das Verhör eines Mannes, der offiziell nicht im Fahrstuhl steckt.

const _a = 'C4:1 F4:1 A4:1.5 G4:.5 | F4:1 D4:1 F4:2 | D5:1.5 C5:.5 Bb4:1 G4:1 | C5:3 r:1 | A4:1 C5:1 F5:1.5 E5:.5 | D5:1 B4:1 A4:1 G4:1 | Bb4:1 D5:1 E4:1 G4:1 | F4:2 r:2 |';
const _b = 'D4:1 F4:1 C#5:1.5 A4:.5 | Bb4:1 G4:1 D5:2 | E5:1.5 D5:.5 C5:1 Bb4:1 | A4:3 r:1 | D5:1 F5:1 E5:1 D5:1 | C5:1 A4:1 F4:2 | G4:1 B4:1 D5:1 F5:1 | E5:2 C5:1 r:1 |';
const _akkA = 'A3+C4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4 A3+D4+F4/B3+D4+F4 Bb3+D4+G4/Bb3+C4+E4 A3+C4+F4';
const _akkB = 'A3+D4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4 Bb3+D4+F4 A3+C4+F4 B3+D4+F4 Bb3+C4+E4';

/// „Einer mehr“ in F-Dur: Erst sitzt nur die Klarinette da. Mit jeder Runde
/// kommt jemand dazu, und jede Runde hört zwei Schläge zu früh auf, weil noch
/// ein Platz frei ist. In der letzten setzt sich die Celesta hin.
Partitur einerMehr() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 60, swing: 0.58, raum: Raum.saal, samen: 821, glanz: 1.2);
  const bassA = 'F2:1 r:1 C2:1 r:1 | D2:1 r:1 A2:1 r:1 | Bb2:1 r:1 G2:1 r:1 | C2:1 r:1 E2:1 r:1 | F2:1 r:1 A2:1 r:1 | D2:1 r:1 G2:1 r:1 | G2:1 r:1 C2:1 r:1 | F2:1 C2:1 F2:1 r:1 |';
  const bassB = 'D2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | C2:1 r:1 G2:1 r:1 | F2:1 r:1 C2:1 r:1 | Bb2:1 r:1 F2:1 r:1 | F2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | C2:1 r:1 E2:1 r:1 |';
  const mitte = 'A3:2 C4:2 | A3:2 D4:2 | Bb3:2 D4:2 | E4:2 C4:2 | C4:2 A3:2 | F4:2 D4:2 | D4:2 C4:2 | A3:2 r:2 |';
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.34, lage: 0.14, locker: 0.016)
    ..spiele(_a, v: 0.52)
    ..spiele(_a, takt: 9, v: 0.56)
    ..spiele(_b, takt: 17, v: 0.56)
    ..spiele(mitte, takt: 25, v: 0.42)
    ..spiele(mitte, takt: 41, um: 12, v: 0.42)
    ..spiele(_a, takt: 49, v: 0.6);
  // Das Klavier hört erst nur zu und legt ein paar Töne hin, wie Besteck.
  p.stimme('klavier', klang: pedalklavier, pegel: -23.5, hall: 0.3, lage: -0.24, locker: 0.014)
    ..spiele('r:4 | r:2 A3+D4:2 | r:4 | r:2 Bb3+E4:2 | r:4 | r:2 B3+F4:2 | r:4 | r:2 A3+C4:2 |', v: 0.34)
    ..begleite(_akkA, const ['1:.8@.36 3:.8@.34'], takt: 9, v: 0.36)
    ..begleite(_akkB, const ['1:.8@.38 3:.8@.34'], takt: 17, v: 0.38)
    ..begleite(_akkA, const ['1:.8@.38 2.5:.4@.3 3:.8@.36'], takt: 25, v: 0.38)
    ..begleite(_akkB, const ['1:.8@.38 2.5:.4@.3 3:.8@.36'], takt: 33, v: 0.38)
    ..begleite(_akkA, const ['1:.8@.4 2.5:.4@.32 3:.8@.38'], takt: 41, v: 0.4)
    ..begleite(_akkA, const ['1:.8@.42 2.5:.4@.34 3:.8@.4'], takt: 49, v: 0.42)
    ..spiele('r:4 | r:2 A3+D4:2 | r:2 Bb3+D4+G4:2 | r:2 Bb3+C4+E4:2 |', takt: 57, v: 0.34);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.18, lage: 0.02, locker: 0.01)
    ..spiele(bassA, takt: 9, v: 0.5)
    ..spiele(bassB, takt: 17, v: 0.52)
    ..spiele(bassA, takt: 25, v: 0.54)
    ..spiele(bassB, takt: 33, v: 0.54)
    ..spiele(bassA, takt: 41, v: 0.56)
    ..spiele(bassA, takt: 49, v: 0.58)
    ..spiele('F2:1 r:3 | D2:1 r:3 | G2:1 r:3 | C2:1 r:3 |', takt: 57, v: 0.44);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.36, lage: -0.12, locker: 0.02)
    ..spiele('F3:2 A3:2 | G3:2 Bb3:2 | Bb3:2 G3:2 | F3:3 r:1 | F3:2 Bb3:2 | A3:2 C4:2 | B3:2 F3:2 | G3:2 E3:1 r:1 |', takt: 17, v: 0.42)
    ..spiele('C3:2 F3:2 | F3:2 A3:2 | G3:2 Bb3:2 | G3:2 E3:2 | F3:2 A3:2 | A3:2 B3:2 | G3:2 E3:2 | F3:2 r:2 |', takt: 41, v: 0.44)
    ..spiele(_a, takt: 49, um: -12, v: 0.5);
  p.stimme('akkordeon', klang: akkordeon, pegel: -22.5, hall: 0.3, lage: 0.34, locker: 0.014)
    ..spiele(_a, takt: 25, v: 0.5)
    ..begleite(_akkB, const ['0:3.7@.32'], takt: 33, v: 0.32)
    ..begleite(_akkA, const ['0:1.8@.34 2:1.8@.32'], takt: 41, v: 0.34)
    ..begleite(_akkA, const ['0:1.8@.36 2:1.8@.34'], takt: 49, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.4, lage: 0.3, locker: 0.018)
    ..spiele(_b, takt: 33, v: 0.54)
    ..spiele(_a, takt: 41, um: 12, v: 0.5)
    ..spiele('A5:2 C6:2 | A5:2 D6:2 | Bb5:2 D6:2 | C6:3 r:1 | C6:2 A5:2 | F5:2 D5:2 | D5:2 C5:2 | A5:2 r:2 |', takt: 49, v: 0.4);
  // Ein Teller war immer für sie gedeckt.
  p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.52, lage: -0.4, locker: 0.014)
    ..spiele('r:4 | r:4 | r:4 | r:3 E5:.5 G5:.5 | r:4 | r:4 | r:4 | r:2 A5:.5 C6:.5 F6:1 |', takt: 49, v: 0.44)
    ..spiele('C5:1 F5:1 A5:1.5 G5:.5 | F5:1 D5:1 F5:2 | r:2 Bb5:1 G5:1 | C6:2 r:2 |', takt: 57, v: 0.4);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4)
    ..begleite(_akkB, const ['0:3.9@.3'], takt: 33, v: 0.3)
    ..begleite(_akkA, const ['0:3.9@.34'], takt: 49, v: 0.34)
    ..begleite('A3+C4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+C4+E4', const ['0:3.9@.26'], takt: 57, v: 0.26);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.14, lage: 0.1, locker: 0.006)
    ..muster('..4...5...4...5.', takt: 25, anzahl: 16)
    ..muster('..5...6...5..46.', takt: 41, anzahl: 16);
  return p;
}

/// „Außer Betrieb“ in c-Moll: Das Fagott sagt immer denselben Ton und meint
/// damit Nein. Der Bass fährt hinauf und bleibt jedes Mal einen Halbton unter
/// der nächsten Etage stehen. Das „ping“ kommt, aber es stimmt nicht.
Partitur verhoerFahrstuhl() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 822, glanz: 0.9);
  const rauf = 'C2:.8 r:.2 D2:.8 r:.2 Eb2:.8 r:.2 F2:.8 r:.2 | G2:.8 r:.2 Ab2:.8 r:.2 A2:.8 r:.2 Bb2:.8 r:.2 | B2:.8 r:1.2 B2:.8 r:1.2 | B2:.8 r:2.2 G1:.8 r:.2 |';
  const bassA = '$rauf Ab2:.8 r:.2 G2:.8 r:.2 F2:.8 r:.2 Eb2:.8 r:.2 | D2:.8 r:.2 Eb2:.8 r:.2 F2:.8 r:.2 F#2:.8 r:.2 | G2:.8 r:1.2 B1:.8 r:1.2 | C2:.8 r:.2 G1:.8 r:.2 C2:.8 r:1.2 |';
  const bassB = 'Eb2:.8 r:1.2 G2:.8 r:1.2 | D2:.8 r:1.2 F2:.8 r:1.2 | C2:.8 r:1.2 Eb2:.8 r:1.2 | Bb1:.8 r:1.2 D2:.8 r:1.2 | Ab1:.8 r:1.2 C2:.8 r:1.2 | G1:.8 r:1.2 B1:.8 r:1.2 | D2:.8 r:1.2 F2:.8 r:1.2 | G2:.8 r:.2 D2:.8 r:.2 G1:.8 r:1.2 |';
  const nein = 'G2:.5 r:.5 G2:.5 r:.5 G2:1 F#2:1 | G2:3 r:1 | D3:.5 r:.5 D3:.5 r:.5 D3:1 C#3:1 | D3:2 B2:1 r:1 | C3:.5 r:.5 C3:.5 r:.5 C3:1 B2:1 | C3:1.5 Ab2:.5 F2:1 r:1 | D3:1 F3:1 Ab2:1 B2:1 | C3:2 r:2 |';
  const frage = 'Bb4:1 G4:.5 Bb4:.5 Eb5:2 | D5:1 Bb4:.5 D5:.5 F5:2 | Eb5:1 C5:.5 Eb5:.5 G5:1 Eb5:1 | D5:3 r:1 | C5:1 Ab4:.5 C5:.5 Eb5:2 | D5:1 B4:.5 D5:.5 G5:2 | F5:1 D5:1 B4:1 Ab4:1 | G4:3 r:1 |';
  const akkA = 'Eb3+G3+C4 Eb3+G3+C4 F3+G3+B3 F3+G3+B3 Eb3+Ab3+C4 F3+Ab3+C4 F3+Ab3+B3 Eb3+G3+C4';
  const akkB = 'Eb3+G3+Bb3 F3+Ab3+D4 Eb3+G3+C4 F3+Bb3+D4 Eb3+Ab3+C4 F3+G3+B3 F3+Ab3+B3 F3+G3+B3';
  p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.18, lage: -0.04, locker: 0.006)
    ..spiele(rauf, v: 0.52)
    ..spiele(bassA, takt: 5, v: 0.56)
    ..spiele(bassA, takt: 13, v: 0.58)
    ..spiele(bassB, takt: 21, v: 0.54)
    ..spiele(bassA, takt: 29, v: 0.6)
    ..spiele(rauf, takt: 37, v: 0.52);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.22, lage: -0.16, locker: 0.01)
    ..spiele(nein, takt: 5, v: 0.58)
    ..spiele(nein, takt: 13, v: 0.6)
    ..spiele('r:4 | r:2 Bb2:.5 r:1.5 | r:4 | r:2 D3:.5 r:.5 Bb2:1 | r:4 | r:2 B2:.5 r:1.5 | r:4 | r:2 G2:.5 r:.5 G2:1 |', takt: 21, v: 0.54)
    ..spiele(nein, takt: 29, v: 0.62);
  // Wer fragt, bleibt höflich.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.3, lage: 0.22, locker: 0.012)
    ..spiele('r:4 | r:2 Eb4:.5 G4:.5 C5:1 | r:4 | r:2 D4:.5 F4:.5 B4:1 | r:4 | r:2 C4:.5 F4:.5 Ab4:1 | r:4 | r:2 G4:.5 Eb4:.5 C4:1 |', takt: 13, v: 0.46)
    ..spiele(frage, takt: 21, v: 0.54)
    ..spiele('r:4 | r:2 Eb4:.5 G4:.5 C5:1 | r:4 | r:2 D4:.5 F4:.5 B4:1 | r:4 | r:2 C4:.5 F4:.5 Ab4:1 | r:4 | r:2 G4:.5 Eb4:.5 C4:1 |', takt: 29, v: 0.5);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.2, lage: -0.3, locker: 0.008)
    ..begleite(akkA, const ['1:.25@.36 3:.25@.34'], takt: 5, v: 0.36)
    ..begleite(akkA, const ['1:.25@.38 2.5:.2@.3 3:.25@.36'], takt: 13, v: 0.38)
    ..begleite(akkB, const ['1:.4@.36 2:.4@.3 3:.4@.34'], takt: 21, v: 0.36)
    ..begleite(akkA, const ['1:.25@.4 2.5:.2@.32 3:.25@.38'], takt: 29, v: 0.4);
  // Ping. Einen Halbton zu früh.
  p.stimme('ping', klang: celesta, pegel: -25, hall: 0.6, lage: 0.4, locker: 0.004)
    ..spiele('r:4 | r:4 | r:4 | r:1 B5:3 |', v: 0.46)
    ..spiele('r:4 | r:4 | r:4 | r:1 B5:3 | r:4 | r:4 | r:4 | r:4 |', takt: 5, v: 0.4)
    ..spiele('r:4 | r:4 | r:4 | r:1 B5:3 | r:4 | r:4 | r:4 | r:4 |', takt: 13, v: 0.42)
    ..spiele('r:4 | r:4 | r:4 | r:3 F6:1 | r:4 | r:4 | r:4 | r:3 D6:1 |', takt: 21, v: 0.32)
    ..spiele('r:4 | r:4 | r:4 | r:1 B5:3 | r:4 | r:4 | r:4 | r:4 |', takt: 29, v: 0.42)
    ..spiele('r:4 | r:4 | r:4 | r:1 B5:3 |', takt: 37, v: 0.46);
  p.stimme('knopf', klang: randschlag, pegel: -32, hall: 0.3, lage: 0.3, locker: 0.004)
    ..muster('4.......4.......', anzahl: 20)
    ..muster('4...3...4...3...', takt: 21, anzahl: 16)
    ..muster('4.......4.......', takt: 37, anzahl: 4);

  // --- Der Druck: Vierundvierzig Sterne, und der letzte ist krumm ---
  p.stimme('hut', klang: hihat, pegel: -29.5, hall: 0.1, lage: 0.24, locker: 0.002, stamm: 'spannung').muster('5.3.5.3.5.3.5.33', anzahl: 40, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....8.7.....', anzahl: 40, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -25.5, hall: 0.2, stamm: 'spannung')
    ..spiele('C2:4 | C2:4 | B1:4 | B1:2 G1:2 |', v: 0.46)
    ..spiele('C2:4 | C2:4 | B1:4 | G1:4 | Ab1:4 | F2:4 | G1:4 | C2:4 |', takt: 5, v: 0.48)
    ..spiele('C2:4 | C2:4 | B1:4 | G1:4 | Ab1:4 | F2:4 | G1:4 | C2:4 |', takt: 13, v: 0.5)
    ..spiele('Eb2:4 | D2:4 | C2:4 | Bb1:4 | Ab1:4 | G1:4 | D2:4 | G1:4 |', takt: 21, v: 0.5)
    ..spiele('C2:4 | C2:4 | B1:4 | G1:4 | Ab1:4 | F2:4 | G1:4 | C2:4 |', takt: 29, v: 0.52)
    ..spiele('C2:4 | C2:4 | B1:4 | B1:2 G1:2 |', takt: 37, v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite('Eb4+G4+C5 Eb4+G4+C5 F4+G4+B4 F4+Ab4+B4', const ['0:3.9@.38'], v: 0.38)
    ..begleite(akkA, const ['0:3.9@.4'], takt: 5, um: 12, v: 0.4)
    ..begleite(akkA, const ['0:3.9@.44'], takt: 13, um: 12, v: 0.44)
    ..begleite(akkB, const ['0:3.9@.44'], takt: 21, um: 12, v: 0.44)
    ..begleite(akkA, const ['0:3.9@.46'], takt: 29, um: 12, v: 0.46)
    ..begleite('Eb4+G4+C5 Eb4+G4+C5 F4+G4+B4 F4+Ab4+B4', const ['0:3.9@.4'], takt: 37, v: 0.4);
  return p;
}
