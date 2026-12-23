import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Befragungen und Rätsel der langen Kapitel. In achtzig Stunden sitzt man oft
// jemandem gegenüber; darum hat jede Welt ihr eigenes Verhör. Alle stehen in d,
// damit die Einsätze (`stich_…`) dazu passen, und alle haben wie `verhoer` eine
// zweite Spur für den Druck.

/// Verhör in alten Häusern „Unter vier Augen“: Cembalo und Uhr, ein Cello, das
/// nur halbe Fragen stellt. Im Druck setzt eine Orgel ein, als käme sie durch
/// die Wand.
Partitur verhoerSchloss() {
  final p = Partitur(tempo: 104, zaehler: 3, takte: 40, raum: Raum.saal, samen: 601, glanz: 1);
  const akkA = 'D3+A3+D4+F4 C#3+A3+D4+F4 C3+A3+D4+F4 B2+G#3+D4+F4 Bb2+F3+Bb3+D4 G2+D3+Bb3+D4 A2+E3+G3+C#4 A2+E3+G3+C#4';
  const akkB = 'G2+D3+Bb3+G4 F#2+D3+C4+A4 F2+D3+Bb3+G4 E2+Bb2+G3+D4 Eb2+Bb2+G3+Eb4 D2+A2+F3+D4 E2+Bb2+G3+C#4 A2+E3+G3+C#4';
  p.stimme('cembalo', klang: cembalo, pegel: -25, hall: 0.2, lage: -0.25, locker: 0.006)
    ..zerlege(akkA, '0.2.1.', v: 0.46)
    ..zerlege(akkA, '0.2.1.', takt: 9, v: 0.48)
    ..zerlege(akkB, '0.2.3.', takt: 17, v: 0.5)
    ..zerlege(akkA, '012321', takt: 25, v: 0.48)
    ..zerlege(akkA, '0.2.1.', takt: 33, v: 0.44);
  const tiefA = 'D2:2 A1:1 | C#2:2 A1:1 | C2:2 A1:1 | B1:2 G#1:1 | Bb1:2 F1:1 | G1:2 D2:1 | A1:2 E2:1 | A1:3 |';
  p.stimme('bass', klang: pizzicato, pegel: -24.5, hall: 0.18, locker: 0.008)
    ..spiele(tiefA, takt: 9, v: 0.6)
    ..spiele('G1:2 D2:1 | F#1:2 D2:1 | F1:2 D2:1 | E1:2 Bb1:1 | Eb2:2 Bb1:1 | D2:2 A1:1 | E2:2 Bb1:1 | A1:3 |', takt: 17, v: 0.64)
    ..spiele(tiefA, takt: 25, v: 0.62)
    ..spiele(tiefA, takt: 33, v: 0.56);
  const frage = 'r:3 | r:1 D3:.5 F3:.5 C#4:1 | A3:3 | r:3 | r:1 F3:.5 Bb3:.5 D4:1 | G3:3 | E3:1 G3:1 Bb3:1 | A3:2 r:1 |';
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.34, lage: 0.12, locker: 0.02)
    ..spiele(frage, takt: 9, v: 0.56)
    ..spiele(frage, takt: 25, v: 0.54);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -25, hall: 0.42, lage: 0.25, locker: 0.018)
    ..spiele('Bb4:2 G4:1 | A4:2 F#4:1 | Bb4:1 D5:1 G5:1 | E5:2 D5:1 | Eb5:2 Bb4:1 | D5:1 A4:1 F4:1 | G4:1 Bb4:1 C#5:1 | E5:2 r:1 |', takt: 17, v: 0.5)
    ..spiele('r:3 | r:3 | A4:3 | G#4:2 r:1 | r:3 | r:3 | E4:1 G4:1 C#5:1 | A4:2 r:1 |', takt: 33, v: 0.42);
  p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.2, lage: 0.4, locker: 0).muster('5.3.3.', anzahl: 40);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7...', anzahl: 40, dauer: 0.8);
  p.stimme('orgel', klang: orgel, pegel: -28.5, hall: 0.4, lage: 0.1, stamm: 'spannung', kette: [() => Filter.tief(1900)])
    ..spiele('D3+A3:3 | C#3+A3:3 | C3+A3:3 | B2+G#3:3 | Bb2+F3:3 | G2+D3:3 | A2+E3:3 | A2+C#3:3 |', takt: 9, v: 0.42)
    ..spiele('G2+D3+Bb3:3 | F#2+D3+A3:3 | F2+D3+Bb3:3 | E2+Bb2+G3:3 | Eb2+Bb2+G3:3 | D2+A2+F3:3 | E2+Bb2+G3:3 | A2+E3+C#4:3 |', takt: 17, v: 0.5)
    ..spiele('D3+A3+F4:3 | C#3+A3+F4:3 | C3+A3+F4:3 | B2+G#3+F4:3 | Bb2+F3+D4:3 | G2+D3+Bb3:3 | A2+E3+C#4:3 | A2+E3+C#4:3 |', takt: 25, v: 0.54)
    ..spiele('D3+A3+F4:3 | C#3+A3+F4:3 | C3+A3+F4:3 | B2+G#3+F4:3 | Bb2+F3+D4:3 | G2+D3+Bb3:3 | A2+E3+C#4:3 | A2+E3+C#4:2 r:1 |', takt: 33, v: 0.5);
  const zA = 'D4+F4:3 | F4+A4:3 | D4+F4:3 | D4+G#4:3 | D4+Bb4:3 | D4+Bb4:3 | E4+G4:3 | E4+C#5:3 |';
  p.stimme('zitter', klang: zitterstreicher, pegel: -24.5, hall: 0.34, lage: -0.2, stamm: 'spannung')
    ..spiele(zA, v: 0.46)
    ..spiele(zA, takt: 9, v: 0.52)
    ..spiele('G4+Bb4:3 | F#4+A4:3 | G4+Bb4:3 | G4+D5:3 | G4+Eb5:3 | F4+D5:3 | G4+Bb4:3 | G4+C#5:3 |', takt: 17, v: 0.6)
    ..spiele(zA, takt: 25, v: 0.64)
    ..spiele(zA, takt: 33, v: 0.56);
  final st = p.stimme('stoesse', klang: staccato, pegel: -25, hall: 0.22, lage: 0.05, stamm: 'spannung');
  st
    ..zerlege(akkB, '.0.0.0', takt: 17, v: 0.46, halten: 0.5)
    ..zerlege(akkA, '000.00', takt: 25, v: 0.5, halten: 0.5)
    ..zerlege(akkA, '.0.0.0', takt: 33, v: 0.46, halten: 0.5);
  p.stimme('pauke', klang: pauke, pegel: -28, hall: 0.3, stamm: 'spannung')
    ..spiele('D2:3 | r:3 | r:3 | r:3 | r:3 | D2:3 | r:3 | A1:1 A1:1 A1:1 |', takt: 17, v: 0.64)
    ..spiele('D2:3 | r:3 | D2:3 | r:3 | D2:3 | r:3 | A1:1 A1:1 A1:1 | A1:3 |', takt: 25, v: 0.7);
  return p;
}

/// Verhör in Bars, Zügen und Studios „Fünf Fragen“: Fünfertakt, der Bass geht
/// auf und ab wie jemand, der nicht sitzen will. Eine gestopfte Trompete fragt.
Partitur verhoerNacht() {
  final p = Partitur(tempo: 128, zaehler: 5, takte: 32, swing: 0.6, raum: Raum.zimmer, samen: 611);
  const dm = 'D2:1.5 A2:.5 D3:1 A2:.5 G2:.5 F2:1', gm = 'G1:1.5 D2:.5 F2:1 D2:.5 C2:.5 Bb1:1', b = 'Bb1:1.5 F2:.5 Bb2:1 F2:.5 D2:.5 Bb1:1';
  const em = 'E2:1.5 Bb2:.5 D3:1 Bb2:.5 A2:.5 G2:1', a7 = 'A1:1.5 E2:.5 G2:1 E2:.5 D2:.5 C#2:1';
  const gangA = '$dm | $dm | $gm | $dm | $b | $em | $a7 | $dm |';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.05, locker: 0.007)
    ..spiele(gangA, v: 0.64)
    ..spiele(gangA, takt: 9, v: 0.66)
    ..spiele('$gm | $gm | $dm | $dm | $b | $b | $em | $a7 |', takt: 17, v: 0.68)
    ..spiele(gangA, takt: 25, v: 0.64);
  const akkA = 'F3+A3+D4 F3+A3+D4 F3+Bb3+D4 F3+A3+D4 F3+Bb3+D4 G3+Bb3+D4 G3+C#4+F4 F3+A3+D4';
  const schlag = ['0:1.2@.46 3:1.4@.4', '1.5:1.2@.42 3:.8@.36'];
  p.stimme('epiano', klang: epiano, pegel: -25.5, hall: 0.26, lage: -0.3, locker: 0.01, nach: (b) => b.tremolo(4, 0.35))
    ..begleite(akkA, schlag, v: 0.44)
    ..begleite(akkA, schlag, takt: 9, v: 0.44)
    ..begleite('F3+Bb3+D4 F3+Bb3+D4 F3+A3+D4 F3+A3+D4 F3+Bb3+D4 F3+Bb3+D4 G3+Bb3+D4 G3+C#4+E4', const ['0:2.4@.4 3:1.6@.36'], takt: 17, v: 0.42)
    ..begleite(akkA, schlag, takt: 25, v: 0.44);
  const lied = 'r:1 D4:.5 F4:.5 C#5:3 | A4:2 r:3 | r:1 G4:.5 Bb4:.5 F5:3 | D5:2 r:3 | r:1 D5:.5 F5:.5 A5:2 F5:1 | E5:2 D5:1 Bb4:2 | G4:1 C#5:1 F5:1 r:2 | D5:3 r:2 |';
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -24.5, hall: 0.36, lage: 0.18, locker: 0.018, kette: [() => Filter.hoch(300), () => Filter.hochRegal(5000, -6)])
    ..spiele(lied, takt: 9, v: 0.5)
    ..spiele('r:5 | r:5 | r:1 G4:.5 Bb4:.5 D5:3 | A4:2 r:3 | r:5 | r:5 | r:1 G4:1 C#5:1 r:2 | A4:3 r:2 |', takt: 25, v: 0.44);
  p.stimme('gitarre', klang: twanggitarre, pegel: -24, hall: 0.3, lage: 0.3, locker: 0.012).spiele(
      'G3:1.5 Bb3:.5 D4:1 r:2 | F4:1 D4:1 Bb3:1 r:2 | A3:1.5 D4:.5 F4:1 r:2 | A4:1 F4:1 D4:1 r:2 | Bb3:1.5 D4:.5 F4:1 r:2 | A4:1 F4:1 D4:1 r:2 | G4:1 E4:1 Bb3:1 r:2 | A3:1 C#4:1 G4:1 r:2 |',
      takt: 17,
      v: 0.54);
  p.stimme('ride', klang: ride, pegel: -36, hall: 0.1, lage: 0.35, locker: 0.004).muster('5.54.5.54.', takt: 9, anzahl: 24);
  p.stimme('besen', klang: besenTipp, pegel: -33, hall: 0.1, lage: -0.1, locker: 0.004).muster('....5...5.', anzahl: 32);
  p.stimme('fuss', klang: hihatFuss, pegel: -36, hall: 0.06, lage: 0.2, locker: 0.003).muster('..4...4...', anzahl: 32);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7...8.7.', anzahl: 32, dauer: 0.7);
  const zA = 'D4+F4:5 | D4+F4:5 | D4+Bb4:5 | D4+A4:5 | D4+F4:5 | D4+Bb4:5 | C#4+G4:5 | D4+A4:5 |';
  p.stimme('zitter', klang: zitterstreicher, pegel: -24.5, hall: 0.3, lage: -0.2, stamm: 'spannung')
    ..spiele(zA, v: 0.44)
    ..spiele(zA, takt: 9, v: 0.52)
    ..spiele('G4+Bb4:5 | G4+D5:5 | F4+A4:5 | F4+D5:5 | F4+Bb4:5 | F4+D5:5 | G4+Bb4:5 | G4+C#5:5 |', takt: 17, v: 0.6)
    ..spiele('F4+D5:5 | F4+D5:5 | G4+Bb4:5 | F4+D5:5 | F4+Bb4:5 | G4+Bb4:5 | G4+C#5:5 | F4+D5:4 r:1 |', takt: 25, v: 0.6);
  p.stimme('klavier', klang: barklavier, pegel: -24, hall: 0.16, lage: 0.1, locker: 0.004, stamm: 'spannung')
    ..zerlege('D3+A3+D4 D3+A3+D4 D3+G3+Bb3 D3+A3+D4 D3+F3+Bb3 E3+G3+Bb3 E3+G3+C#4 D3+A3+D4', '0010020010', takt: 9, v: 0.46, halten: 0.6)
    ..zerlege('D3+G3+Bb3 D3+G3+D4 D3+F3+A3 D3+F3+D4 D3+F3+Bb3 D3+F3+D4 E3+G3+Bb3 E3+G3+C#4', '0120120121', takt: 17, v: 0.5, halten: 0.6)
    ..zerlege('D3+A3+D4 D3+A3+D4 D3+G3+Bb3 D3+A3+D4 D3+F3+Bb3 E3+G3+Bb3 E3+G3+C#4 D3+A3+D4', '0120120121', takt: 25, v: 0.52, halten: 0.6);
  p.stimme('trommel', klang: grossetrommel, pegel: -27, hall: 0.06, stamm: 'spannung').muster('6..6..5.5.', takt: 17, anzahl: 15);
  p.stimme('blech', klang: blech, pegel: -29, hall: 0.35, lage: 0.3, stamm: 'spannung', kette: [() => Filter.tief(2000)])
    ..spiele('G2+D3:5 | G2+D3:5 | D3+A3:5 | D3+A3:5 | Bb2+F3:5 | Bb2+F3:5 | E3+Bb3:5 | A2+E3:5 |', takt: 17, v: 0.44)
    ..spiele('D3+A3:5 | D3+A3:5 | G2+D3:5 | D3+A3:5 | Bb2+F3:5 | E3+Bb3:5 | A2+G3:5 | D3+A3:4 r:1 |', takt: 25, v: 0.5);
  return p;
}

/// Verhör unter Freunden und Nachbarn „Und wo waren Sie?“: Klarinette fragt,
/// Flöte hat eine Ausrede. Erst im Druck merkt man, dass es ernst gemeint ist.
Partitur verhoerGarten() {
  final p = Partitur(tempo: 116, zaehler: 4, takte: 36, raum: Raum.zimmer, samen: 621, glanz: 0.5);
  const gangA = 'D3:1 r:1 A2:1 r:1 | C#3:1 r:1 A2:1 r:1 | C3:1 r:1 A2:1 r:1 | B2:1 r:1 G2:1 r:1 | Bb2:1 r:1 F2:1 r:1 | A2:1 r:1 C3:1 r:1 | G2:1 r:1 D3:1 r:1 | A2:1 r:1 E2:.5 G2:.5 C#3:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -23.5, hall: 0.14, locker: 0.006)
    ..spiele(gangA, v: 0.6)
    ..spiele(gangA, takt: 9, v: 0.62)
    ..spiele('F2:1 r:1 C3:1 r:1 | E2:1 r:1 C3:1 r:1 | F2:1 r:1 C3:1 r:1 | C#3:1 r:1 A2:1 r:1 | D3:1 r:1 A2:1 r:1 | G2:1 r:1 D3:1 r:1 | Bb2:1 r:1 F2:1 r:1 | A2:1 r:1 E2:.5 G2:.5 C#3:1 |', takt: 17, v: 0.62)
    ..spiele(gangA, takt: 25, v: 0.6)
    ..spiele('D3:1 r:1 A2:1 r:1 | C#3:1 r:1 A2:1 r:1 | D3:1 r:1 A2:1 r:1 | A2:1 r:3 |', takt: 33, v: 0.54);
  const akkA = 'F3+A3+D4 G3+A3+E4 F3+A3+D4 G3+B3+D4 F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 G3+A3+C#4';
  p.stimme('streicher', klang: staccato, pegel: -28, hall: 0.18, lage: -0.25, locker: 0.008)
    ..begleite(akkA, const ['1:.3 3:.3'], v: 0.42)
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.34 3:.3'], takt: 9, v: 0.42)
    ..begleite('F3+A3+C4 G3+Bb3+C4 F3+A3+C4 G3+A3+E4 F3+A3+D4 G3+Bb3+D4 F3+Bb3+D4 G3+A3+C#4', const ['1:.3 3:.3'], takt: 17, v: 0.42)
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.34 3:.3'], takt: 25, v: 0.42)
    ..begleite('F3+A3+D4 G3+A3+E4 F3+A3+D4 G3+A3+C#4', const ['1:.3 3:.3', '1:.3 3:.3', '1:.3 3:.3', '1:.3'], takt: 33, v: 0.36);
  const frage = 'D4:.5 F4:.5 C#5:1 A4:1 r:1 | r:4 | D4:.5 F4:.5 D5:1 A4:1 r:1 | r:4 | D5:1 Bb4:.5 D5:.5 F5:1 r:1 | r:4 | G4:.5 Bb4:.5 D5:1 Bb4:1 G4:1 | A4:1 C#5:.5 E5:.5 A4:1 r:1 |';
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.22, lage: -0.2, locker: 0.01)
    ..spiele(frage, takt: 9, v: 0.58)
    ..spiele(frage, takt: 25, v: 0.54);
  const ausrede = 'r:4 | r:2 E5:.5 C#5:.5 A4:1 | r:4 | r:2 D5:.5 B4:.5 G4:1 | r:4 | r:2 F5:.5 C5:.5 A4:1 | r:4 | r:4 |';
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.28, lage: 0.3, locker: 0.012)
    ..spiele(ausrede, takt: 9, v: 0.54)
    ..spiele(ausrede, takt: 25, v: 0.5);
  p.stimme('akkordeon', klang: akkordeon, pegel: -25.5, hall: 0.18, lage: 0.2, locker: 0.01).spiele(
      'A4:1 C5:.5 A4:.5 F4:1 r:1 | G4:1 Bb4:.5 G4:.5 E4:1 r:1 | A4:.5 C5:.5 F5:1 C5:1 r:1 | E5:1 C#5:1 A4:1 r:1 | D5:1 F5:.5 D5:.5 A4:1 r:1 | Bb4:1 D5:.5 Bb4:.5 G4:1 r:1 | D5:.5 F5:.5 Bb5:1 F5:1 r:1 | E5:1 C#5:1 A4:1 r:1 |',
      takt: 17,
      v: 0.5);
  p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.12, lage: 0.4, locker: 0).muster('5.4.5.4.', anzahl: 36);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....', anzahl: 36, dauer: 0.7);
  const zA = 'D4+F4:4 | E4+A4:4 | D4+F4:4 | D4+G4:4 | D4+F4:4 | C4+F4:4 | D4+G4:4 | C#4+E4:4 |';
  const zB = 'F4+A4:4 | E4+C#5:4 | F4+D5:4 | G4+D5:4 | F4+Bb4:4 | F4+C5:4 | G4+Bb4:4 | G4+C#5:4 |';
  p.stimme('zitter', klang: zitterstreicher, pegel: -24.5, hall: 0.3, lage: 0.15, stamm: 'spannung')
    ..spiele(zA, v: 0.44)
    ..spiele(zB, takt: 9, v: 0.5)
    ..spiele('F4+A4:4 | E4+Bb4:4 | F4+A4:4 | E4+C#5:4 | F4+D5:4 | G4+Bb4:4 | F4+Bb4:4 | E4+C#5:4 |', takt: 17, v: 0.56)
    ..spiele(zB, takt: 25, v: 0.62)
    ..spiele('F4+A4:4 | E4+C#5:4 | F4+D5:4 | E4+C#5:3 r:1 |', takt: 33, v: 0.54);
  const tiefA = 'D3+A3+D4 C#3+A3+E4 C3+A3+D4 B2+G3+D4 Bb2+F3+D4 A2+F3+C4 G2+D3+Bb3 A2+E3+C#4';
  p.stimme('klavier', klang: barklavier, pegel: -24, hall: 0.16, lage: -0.1, locker: 0.004, stamm: 'spannung')
    ..zerlege(tiefA, '0.00.00.', takt: 9, v: 0.44, halten: 0.6)
    ..zerlege('F2+C3+A3 E2+C3+G3 F2+C3+A3 C#3+A3+E4 D3+A3+D4 G2+D3+Bb3 Bb2+F3+D4 A2+E3+C#4', '01020102', takt: 17, v: 0.48, halten: 0.6)
    ..zerlege(tiefA, '01210121', takt: 25, v: 0.52, halten: 0.6)
    ..zerlege('D3+A3+D4 C#3+A3+E4 D3+A3+D4 A2+E3+C#4', '0.00.00.', takt: 33, v: 0.46, halten: 0.6);
  p.stimme('trommel', klang: grossetrommel, pegel: -28, hall: 0.08, stamm: 'spannung').muster('6...5.5.', takt: 17, anzahl: 19);
  p.stimme('pauke', klang: pauke, pegel: -29, hall: 0.25, stamm: 'spannung').spiele('D2:4 | r:4 | D2:4 | r:4 | r:4 | r:4 | r:2 D2:1 D2:1 | A1:4 |', takt: 25, v: 0.66);
  return p;
}

/// Verhör im Treppenhaus „Zwei Stufen Abstand“: Marcy Ellison steht vor einem,
/// und mit ihr die Melodie ihrer Sendung. Einer der acht Töne fehlt jedes Mal,
/// und alle zwölf Takte geht das Licht aus: Dann bleiben Bass und Schritte.
Partitur verhoerTreppe() {
  final p = Partitur(tempo: 84, zaehler: 4, takte: 32, swing: 0.58, raum: Raum.saal, samen: 641, glanz: 0.5);
  const gangA = 'D2:1.5 D2:.5@.45 A1:1 C2:1 | Bb1:1.5 Bb1:.5@.45 F2:1 D2:1 | G1:1.5 G1:.5@.45 D2:1 Bb1:1 | A1:2 E2:1 C#2:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.12, locker: 0.01)
    ..spiele('$gangA $gangA', v: 0.62)
    ..spiele('Bb1:1.5 F2:.5 D2:2 | A1:1.5 E2:.5 C#2:2 |', takt: 9, v: 0.66)
    // Das Licht ist aus.
    ..spiele('D2:1 r:3 | r:2 A1:1 r:1 |', takt: 11, v: 0.56)
    ..spiele('$gangA Bb1:1.5 F2:.5 D2:2 | G1:1.5 D2:.5 Bb1:2 | E2:1.5 Bb1:.5 G1:2 | A1:1.5 E2:.5 C#2:2 |', takt: 13, v: 0.66)
    ..spiele('F1:1.5 C2:.5 F2:2 | E2:1.5 Bb1:.5 G1:2 |', takt: 21, v: 0.66)
    ..spiele('D2:1 r:3 | r:2 A1:1 r:1 |', takt: 23, v: 0.56)
    ..spiele('$gangA Bb1:2 F2:1 D2:1 | G1:2 D2:1 E2:1 | A1:2 E2:1 C#2:1 | D2:3 r:1 |', takt: 25, v: 0.6);
  const akk = 'F3+A3+C4+E4 F3+A3+D4 F3+A3+Bb3+D4 G3+C#4+F4';
  const schlag = ['.5:1.3@.42 3:.9@.36', '1:1.2@.4 2.5:1.3@.44'];
  p.stimme('epiano', klang: epiano, pegel: -26, hall: 0.34, lage: -0.3, locker: 0.014, nach: (b) => b.tremolo(4.1, 0.35))
    ..begleite('$akk $akk F3+A3+D4 G3+C#4+E4', schlag, v: 0.44)
    ..begleite('$akk F3+A3+D4 F3+Bb3+D4 G3+Bb3+D4 G3+C#4+F4 A3+C4+E4 G3+Bb3+D4', schlag, takt: 13, v: 0.44)
    ..begleite('$akk F3+A3+D4 F3+Bb3+D4 G3+C#4+F4 F3+A3+C4+E4', const ['0:3.4@.4'], takt: 25, v: 0.44);
  // Die Melodie vom Nachtradio. Jedes Mal fehlt ein anderer Ton, am Ende ist sie ganz.
  p.stimme('vibraphon', klang: vibraphon, pegel: -23, hall: 0.55, lage: 0.2, locker: 0.012, nach: (b) => b.tremolo(5.2, 0.3))
    ..spiele('D5:.5 F5:.5 r:1 A5:1 Bb5:.5 G5:.5 | E5:1 D5:3 |', takt: 3, v: 0.54)
    ..spiele('D5:.5 F5:.5 C#6:1 A5:1 r:.5 G5:.5 | E5:1 D5:3 |', takt: 7, v: 0.54)
    ..spiele('D5:.5 F5:.5 C#6:1 A5:1 Bb5:.5 G5:.5 | r:1 D5:3 |', takt: 15, v: 0.56)
    ..spiele('A5:1.5 G5:.5 F5:1 D5:1 | Bb5:1.5 A5:.5 G5:1 D5:1 | C#6:1.5 Bb5:.5 G5:1 E5:1 | F5:1 C#5:1 A4:2 |', takt: 17, v: 0.5)
    ..spiele('D5:.5 F5:.5 C#6:1 A5:1 Bb5:.5 G5:.5 | E5:1 D5:3 |', takt: 29, v: 0.58);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -25, hall: 0.45, lage: -0.1, locker: 0.02)
    ..spiele('r:2 A3:.5 C4:.5 E4:1 | D4:3 r:1 |', takt: 1, v: 0.46)
    ..spiele('r:2 Bb3:.5 D4:.5 F4:1 | E4:2 C#4:1 r:1 |', takt: 9, v: 0.48)
    ..spiele('r:2 A3:.5 C4:.5 E4:1 | F4:3 r:1 |', takt: 13, v: 0.48)
    ..spiele('C4:1 F4:1 A4:1.5 r:.5 | G4:1.5 E4:.5 D4:1 r:1 |', takt: 21, v: 0.52)
    ..spiele('r:2 A3:.5 C4:.5 E4:1 | D4:3 r:1 | r:2 G3:.5 Bb3:.5 D4:1 | C#4:3 r:1 |', takt: 25, v: 0.46);
  final kreis = p.stimme('kreis', klang: besenKreis, pegel: -37, hall: 0.16, lage: 0.1);
  final tipp = p.stimme('besen', klang: besenTipp, pegel: -35, hall: 0.14, lage: -0.1, locker: 0.005);
  for (final (takt, anzahl) in const [(1, 10), (13, 10), (25, 8)]) {
    kreis.muster('5.4.', takt: takt, anzahl: anzahl, dauer: 1.6);
    tipp.muster('..5...4.', takt: takt, anzahl: anzahl);
  }
  // Das Licht: ein Schalter fällt, jemand steht still, jemand drückt ihn wieder.
  final schalter = p.stimme('schalter', klang: randschlag, pegel: -33, hall: 0.6, lage: -0.35, locker: 0);
  for (final takt in const [11, 23]) {
    schalter
      ..muster('8.......', takt: takt, anzahl: 1)
      ..muster('.......7', takt: takt + 1, anzahl: 1);
  }
  // Schritte im Dunkeln, zwei Stufen höher.
  final stufen = p.stimme('stufen', klang: pizzicato, pegel: -28, hall: 0.6, lage: 0.3, locker: 0.006);
  for (final takt in const [11, 23]) {
    stufen.spiele('r:1 D3:.5 r:1 E3:.5 r:1 | F3:.5 r:1 G3:.5 r:2 |', takt: takt, v: 0.5);
  }

  // --- Der Druck ---
  p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.2, lage: 0.35, locker: 0, stamm: 'spannung').muster('7...5...6...5...', anzahl: 32, takteJeMuster: 1);
  p.stimme('herz', klang: herzschlag, pegel: -25.5, hall: 0.1, locker: 0, stamm: 'spannung').muster('8.7.....', anzahl: 32, dauer: 0.7);
  const zA = 'D4+A4:4 | D4+Bb4:4 | D4+G4:4 | C#4+G4:4 |';
  p.stimme('zitter', klang: zitterstreicher, pegel: -24.5, hall: 0.36, lage: -0.2, stamm: 'spannung')
    ..spiele('$zA $zA F4+Bb4:4 | E4+C#5:4 |', v: 0.48)
    ..spiele('A4+D5:4 | A4+D5:2 A4+C#5:2 |', takt: 11, v: 0.34)
    ..spiele('$zA F4+Bb4:4 | G4+Bb4:4 | G4+D5:4 | G4+C#5:4 | F4+C5:4 | G4+Bb4:4 |', takt: 13, v: 0.58)
    ..spiele('A4+D5:4 | A4+D5:2 A4+C#5:2 |', takt: 23, v: 0.34)
    ..spiele('$zA F4+Bb4:4 | G4+D5:4 | G4+C#5:4 | F4+D5:3 r:1 |', takt: 25, v: 0.6);
  p.stimme('klavier', klang: barklavier, pegel: -25, hall: 0.24, lage: 0.05, locker: 0.004, stamm: 'spannung')
    ..zerlege('D3+A3+D4 D3+F3+Bb3 D3+G3+Bb3 E3+G3+C#4 D3+A3+D4 D3+F3+Bb3', '01201201', takt: 5, v: 0.46, halten: 0.5)
    ..zerlege('D3+A3+D4 D3+F3+Bb3 D3+G3+Bb3 E3+G3+C#4 D3+F3+Bb3 D3+G3+Bb3 E3+G3+Bb3 E3+G3+C#4 F3+A3+C4 E3+G3+Bb3', '01201212', takt: 13, v: 0.5, halten: 0.5)
    ..zerlege('D3+A3+D4 D3+F3+Bb3 D3+G3+Bb3 E3+G3+C#4 D3+F3+Bb3 D3+G3+Bb3 E3+G3+C#4 D3+A3+D4', '01201212', takt: 25, v: 0.52, halten: 0.5);
  p.stimme('chor', klang: chorUh, pegel: -29, hall: 0.55, lage: 0.15, stamm: 'spannung')
    ..spiele('D4+F4:4 | C#4+E4:4 |', takt: 11, v: 0.4)
    ..spiele('D4+F4:4 | D4+Bb4:4 | D4+G4:4 | E4+C#5:4 | F4+A4:4 | E4+G4:4 | D4+F4:4 | C#4+E4:4 |', takt: 17, v: 0.46)
    ..spiele('F4+Bb4:4 | G4+Bb4:4 | E4+C#5:4 | D4+A4:3 r:1 |', takt: 29, v: 0.48);
  return p;
}

/// Verhör an der Ausgrabung „Im Schatten des Zelts“: Oud und Rahmentrommel auf
/// einem Bordun, darüber eine Flöte mit der übermäßigen Sekunde.
Partitur verhoerSiegel() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 32, raum: Raum.zimmer, samen: 631, glanz: 0.5);
  const d1 = 'D2:.5 A2:.5 D3:.5 Eb3:.25 F#3:.25 Eb3:.5 C3:.5 D3:1', d2 = 'D2:.5 A2:.5 F#3:.5 Eb3:.25 D3:.25 C3:.5 Eb3:.5 D3:1';
  const g = 'G2:.5 D3:.5 G3:.5 A3:.25 Bb3:.25 A3:.5 G3:.5 D3:1', es = 'Eb2:.5 Bb2:.5 Eb3:.5 F3:.25 G3:.25 F3:.5 Eb3:.5 Bb2:1';
  const c = 'C2:.5 G2:.5 C3:.5 Eb3:.25 D3:.25 C3:.5 Bb2:.5 G2:1';
  const riff = '$d1 | $d2 | $g | $d2 | $es | $d1 | $c | $d2 |';
  p.stimme('oud', klang: oud, pegel: -23, hall: 0.2, lage: -0.2, locker: 0.008)
    ..spiele(riff, v: 0.54)
    ..spiele(riff, takt: 9, v: 0.54)
    ..spiele('$g | $g | $d1 | $d2 | $es | $es | $c | $d2 |', takt: 17, v: 0.54)
    ..spiele(riff, takt: 25, v: 0.52);
  p.stimme('bordun', klang: bassStreicher, pegel: -28.5, hall: 0.24)
    ..spiele('D2+A2:4 | D2+A2:4 | G2+D3:4 | D2+A2:4 | Eb2+Bb2:4 | D2+A2:4 | C2+G2:4 | D2+A2:4 |', takt: 9, v: 0.42)
    ..spiele('G2+D3:4 | G2+D3:4 | D2+A2:4 | D2+A2:4 | Eb2+Bb2:4 | Eb2+Bb2:4 | C2+G2:4 | D2+A2:4 |', takt: 17, v: 0.46)
    ..spiele('D2+A2:4 | D2+A2:4 | G2+D3:4 | D2+A2:4 | Eb2+Bb2:4 | D2+A2:4 | C2+G2:4 | D2+A2:4 |', takt: 25, v: 0.42);
  const lied = 'A4:1 Bb4:.5 A4:2.5 | F#4:2 r:2 | G4:1 Bb4:1 D5:2 | A4:1 F#4:1 D4:1 r:1 | G4:1.5 Bb4:.5 Eb5:2 | D5:1 A4:1 F#4:1 r:1 | C5:1 Eb5:1 G4:2 | F#4:1 A4:1 D4:1 r:1 |';
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.36, lage: 0.2, locker: 0.018)
    ..spiele(lied, takt: 9, v: 0.52)
    ..spiele('r:4 | r:4 | G4:1 Bb4:1 D5:2 | A4:2 r:2 | r:4 | r:4 | C5:1 Eb5:1 G4:2 | F#4:2 r:2 |', takt: 25, v: 0.44);
  p.stimme('geige', linie: LinienArt.geige, pegel: -25.5, hall: 0.34, lage: -0.3, locker: 0.02).spiele(
      'D5:2 Bb4:1 G4:1 | G4:1.5 Bb4:.5 D5:2 | F#5:2 D5:1 A4:1 | A4:1 D5:1 F#5:1 r:1 | G5:2 Eb5:1 Bb4:1 | Bb4:1.5 Eb5:.5 G5:2 | Eb5:1 D5:1 C5:1 G4:1 | A4:1 D5:2 r:1 |',
      takt: 17,
      v: 0.48);
  p.stimme('dum', klang: trommelDum, pegel: -29, hall: 0.18, lage: 0.05, locker: 0.005).muster('7.....5.', anzahl: 32);
  p.stimme('tek', klang: trommelTek, pegel: -35, hall: 0.16, lage: 0.15, locker: 0.005).muster('....4.....4...3.', anzahl: 32, takteJeMuster: 2);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....', anzahl: 32, dauer: 0.8);
  p.stimme('dum2', klang: trommelDum, pegel: -27, hall: 0.2, lage: -0.1, locker: 0.004, stamm: 'spannung').muster('6..6..6.', takt: 9, anzahl: 24);
  p.stimme('tek2', klang: trommelTek, pegel: -31, hall: 0.18, lage: 0.25, locker: 0.004, stamm: 'spannung').muster('4.35.4354.35.455', takt: 9, anzahl: 24);
  const zA = 'D4+A4:4 | D4+F#4:4 | D4+G4:4 | D4+F#4:4 | Eb4+G4:4 | D4+F#4:4 | C4+G4:4 | D4+F#4:4 |';
  p.stimme('zitter', klang: zitterstreicher, pegel: -24.5, hall: 0.32, lage: 0.1, stamm: 'spannung')
    ..spiele(zA, v: 0.44)
    ..spiele('F#4+D5:4 | F#4+D5:4 | G4+D5:4 | F#4+D5:4 | G4+Eb5:4 | F#4+D5:4 | G4+Eb5:4 | F#4+D5:4 |', takt: 9, v: 0.52)
    ..spiele('G4+D5:4 | G4+Bb4:4 | F#4+D5:4 | F#4+A4:4 | G4+Eb5:4 | G4+Bb4:4 | G4+C5:4 | F#4+D5:4 |', takt: 17, v: 0.6)
    ..spiele('F#4+D5:4 | F#4+D5:4 | G4+D5:4 | F#4+D5:4 | G4+Eb5:4 | F#4+D5:4 | G4+Eb5:4 | F#4+D5:3 r:1 |', takt: 25, v: 0.62);
  p.stimme('stoesse', klang: staccato, pegel: -25.5, hall: 0.2, lage: -0.1, stamm: 'spannung')
    ..zerlege('G2+D3 G2+D3 D2+A2 D2+A2 Eb2+Bb2 Eb2+Bb2 C2+G2 D2+A2', '0.00.00.', takt: 17, v: 0.5, halten: 0.5)
    ..zerlege('D2+A2 D2+A2 G2+D3 D2+A2 Eb2+Bb2 D2+A2 C2+G2 D2+A2', '00100101', takt: 25, v: 0.52, halten: 0.5);
  return p;
}

/// Rätsel „Zettel mit Löchern“: Harfe und Spieluhr im Dreiertakt, als drehte
/// jemand ein Blatt gegen das Licht.
Partitur raetselZwei() {
  final p = Partitur(tempo: 116, zaehler: 3, takte: 48, raum: Raum.zimmer, samen: 641, glanz: 1);
  const akkA = 'D3+A3+D4+F4 C3+G3+C4+E4 Bb2+F3+Bb3+D4 A2+E3+A3+C#4 G2+D3+Bb3+D4 F2+C3+A3+C4 E2+Bb2+G3+D4 A2+E3+G3+C#4';
  const akkB = 'F2+C3+A3+C4 C3+G3+Bb3+E4 D3+A3+D4+F4 A2+E3+G3+C#4 Bb2+F3+Bb3+D4 F2+C3+A3+C4 G2+D3+Bb3+D4 A2+E3+G3+C#4';
  p.stimme('harfe', klang: harfe, pegel: -24.5, hall: 0.2, lage: -0.2, locker: 0.01)
    ..zerlege(akkA, '0.1.2.', v: 0.44, halten: 1.6)
    ..zerlege(akkA, '0.1.2.', takt: 9, v: 0.44, halten: 1.6)
    ..zerlege(akkB, '0.2.3.', takt: 17, v: 0.46, halten: 1.6)
    ..zerlege(akkA, '012321', takt: 25, v: 0.42, halten: 1.6)
    ..zerlege(akkA, '0.1.2.', takt: 33, v: 0.44, halten: 1.6)
    ..zerlege(akkB, '0.2.3.', takt: 41, v: 0.42, halten: 1.6);
  const lied = 'A5:1 D5:1 F5:1 | E5:2 r:1 | F5:1 D5:1 Bb4:1 | C#5:2 r:1 | D5:1 Bb4:1 G4:1 | A4:1 C5:1 F5:1 | E5:1 G5:1 Bb5:1 | A5:2 r:1 |';
  p.stimme('spieluhr', klang: spieluhr, pegel: -26.5, hall: 0.34, lage: 0.25, locker: 0.01)
    ..spiele(lied, takt: 9, v: 0.46)
    ..spiele(lied, takt: 33, v: 0.44);
  const antwort = 'C5:2 A4:1 | Bb4:1 G4:1 E4:1 | F4:1 A4:1 D5:1 | C#5:2 r:1 | D5:2 F5:1 | C5:1 A4:1 F4:1 | G4:1 Bb4:1 D5:1 | C#5:1 E5:1 r:1 |';
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.34, lage: 0.1, locker: 0.015)
    ..spiele(antwort, takt: 17, v: 0.5)
    ..spiele(antwort, takt: 41, v: 0.44);
  p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.4, lage: 0.4, locker: 0.012).spiele('r:3 | r:1 G5:1 E5:1 | r:3 | r:1 E5:1 A5:1 | r:3 | r:1 C5:1 A5:1 | r:3 | r:1 C#5:1 G5:1 |', takt: 25, v: 0.44);
  p.stimme('bass', klang: pizzicato, pegel: -25.5, hall: 0.16, locker: 0.008)
    ..spiele('D2:3 | C2:3 | Bb1:3 | A1:3 | G1:3 | F2:3 | E2:3 | A1:3 |', takt: 9, v: 0.52)
    ..spiele('F2:3 | C2:3 | D2:3 | A1:3 | Bb1:3 | F2:3 | G1:3 | A1:3 |', takt: 17, v: 0.54)
    ..spiele('D2:3 | C2:3 | Bb1:3 | A1:3 | G1:3 | F2:3 | E2:3 | A1:3 |', takt: 33, v: 0.52);
  p.stimme('stift', klang: randschlag, pegel: -39, hall: 0.12, lage: -0.4, locker: 0.01, kette: [() => Filter.hoch(1200)]).muster('4.3.3.', takt: 9, anzahl: 40);
  return p;
}

/// Rätsel „Drei Bleistifte“: ein leiser, gehender Jazz für Vibraphon und Bass.
/// Zum Nachdenken mit dem Stift hinter dem Ohr.
Partitur raetselDrei() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 32, swing: 0.6, raum: Raum.zimmer, samen: 651);
  const gangA = 'D2:1.5 D2:.5@.4 r:1 A1:1 | G1:1.5 G1:.5@.4 r:1 B1:1 | D2:1.5 D2:.5@.4 r:1 F2:1 | G1:1.5 G1:.5@.4 r:1 D2:1 | Bb1:1.5 Bb1:.5@.4 r:1 F2:1 | A1:1.5 A1:.5@.4 r:1 E2:1 | D2:1.5 D2:.5@.4 r:1 A1:1 | A1:1.5 A1:.5@.4 r:1 C#2:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.05, locker: 0.008)
    ..spiele(gangA, v: 0.6)
    ..spiele(gangA, takt: 9, v: 0.6)
    ..spiele('G1:1.5 G1:.5@.4 r:1 D2:1 | C2:1.5 C2:.5@.4 r:1 G1:1 | F1:1.5 F1:.5@.4 r:1 C2:1 | Bb1:1.5 Bb1:.5@.4 r:1 F2:1 | E2:1.5 E2:.5@.4 r:1 Bb1:1 | A1:1.5 A1:.5@.4 r:1 E2:1 | D2:1.5 D2:.5@.4 r:1 A1:1 | A1:1.5 A1:.5@.4 r:1 C#2:1 |', takt: 17, v: 0.62)
    ..spiele(gangA, takt: 25, v: 0.58);
  const akkA = 'F3+A3+C4 F3+B3+D4 F3+A3+C4 F3+B3+D4 F3+A3+D4 G3+C#4+E4 F3+A3+C4 G3+C#4+E4';
  p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.26, lage: -0.2, locker: 0.012, nach: (b) => b.tremolo(4.6, 0.3))
    ..begleite(akkA, const ['.5:1.2@.42 2.5:1.2@.36', '1.5:2@.4'], v: 0.4)
    ..begleite(akkA, const ['.5:1.2@.4 2.5:1.2@.34', '1.5:2@.38'], takt: 9, v: 0.4)
    ..begleite('F3+Bb3+D4 E3+Bb3+D4 F3+A3+C4 D3+F3+A3 G3+Bb3+D4 G3+C#4+E4 F3+A3+D4 G3+C#4+E4', const ['.5:3@.38'], takt: 17, v: 0.4)
    ..begleite(akkA, const ['.5:1.2@.4 2.5:1.2@.34', '1.5:2@.38'], takt: 25, v: 0.4);
  const lied = 'r:1 A4:.5 C5:.5 D5:1 r:1 | r:1 B4:.5 D5:.5 F5:1 r:1 | r:1 C5:.5 A4:.5 F4:1 r:1 | r:1 D5:.5 B4:.5 G4:1 r:1 | r:1 D5:.5 F5:.5 A5:1 r:1 | r:1 G5:.5 E5:.5 C#5:1 r:1 | F5:1 D5:.5 C5:.5 A4:1 r:1 | G4:1 A4:.5 C#5:.5 E5:1 r:1 |';
  p.stimme('klavier', klang: barklavier, pegel: -24.5, hall: 0.18, lage: 0.2, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.48)
    ..spiele(lied, takt: 25, v: 0.44);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24.5, hall: 0.26, lage: 0.05, locker: 0.014).spiele(
      'D5:1.5 Bb4:.5 F4:1 r:1 | E4:.5 G4:.5 Bb4:1 D5:1 r:1 | C5:1.5 A4:.5 F4:1 r:1 | D5:1 F5:1 A5:1 r:1 | G5:1.5 E5:.5 D5:1 Bb4:1 | C#5:1 E5:1 G4:1 r:1 | A4:1 D5:1 F5:1.5 r:.5 | E5:1 C#5:1 A4:1 r:1 |',
      takt: 17,
      v: 0.5);
  p.stimme('besen', klang: besenKreis, pegel: -36, hall: 0.1, lage: 0.05).muster('5.4.', anzahl: 32, dauer: 1.6);
  p.stimme('tipp', klang: besenTipp, pegel: -35, hall: 0.1, lage: 0.15, locker: 0.005).muster('..4...4.', anzahl: 32);
  return p;
}
