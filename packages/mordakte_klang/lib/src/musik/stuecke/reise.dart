import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Das Ende der Reise: drei Verhöre, die im Nachtexpress anfangen und in einer
// Passage in Paris aufhören, und die Straße, auf der alle stehen bleiben.

/// Paris „Dreißig Schritte Schnee“ in F-Dur: Rubys Lied, aber so, wie man es
/// vor sich hin summt, wenn man friert. Zweimal fehlt am Ende der letzte Ton,
/// dort klappt eine Schere zu. In der Mitte steht die zweite Strophe, und
/// danach ist auch die erste ganz.
Partitur paris() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 32, swing: 0.56, raum: Raum.saal, samen: 671, glanz: 1.4);
  const erste = 'F4:1 A4:1 C5:1 D5:2 C5:1 A4:1 F4:1 | G4:1 Bb4:1 D5:1 E5:2 D5:1 Bb4:1 G4:1 | A4:1 C5:1 F5:1 G5:2 F5:1 D5:1 C5:1 | Bb4:1 A4:1 G4:1 E4:1 |';
  const gang = 'F2:.6 r:1.4 C3:.6 r:1.4 | D2:.6 r:1.4 A2:.6 r:1.4 | G2:.6 r:1.4 D3:.6 r:1.4 | C2:.6 r:1.4 G2:.6 r:1.4 | A2:.6 r:1.4 E3:.6 r:1.4 | Bb2:.6 r:1.4 F2:.6 r:1.4 | G2:.6 r:1.4 C3:.6 r:1.4 |';
  p.stimme('bass', klang: pizzicato, pegel: -24, hall: 0.24, locker: 0.012)
    ..spiele('$gang r:4 |', v: 0.5)
    ..spiele('$gang r:4 |', takt: 9, v: 0.56)
    ..spiele('D2:2 A2:2 | Bb2:2 F2:2 | C3:2 F2:2 | C2:2 G2:2 | G2:2 D3:2 | A2:2 E2:2 | Bb2:2 Bb1:2 | F2:3 r:1 |', takt: 17, v: 0.58)
    ..spiele('$gang F2:3 r:1 |', takt: 25, v: 0.5);
  const akk = 'A3+C4+F4 A3+C4+F4 Bb3+D4+F4 Bb3+D4+E4 A3+C4+F4 Bb3+D4+F4 Bb3+D4+F4/Bb3+C4+E4';
  p.stimme('harmonium', klang: harmonium, pegel: -28, hall: 0.34, lage: -0.3, locker: 0.02)
    ..begleite(akk, const ['0:3.6@.4'], v: 0.4)
    ..begleite('F3+A3+C4+D4 F3+Bb3+D4 F3+A3+C4 E3+Bb3+C4 G3+Bb3+D4 G3+C#4+E4 F3+Bb3+D4/F3+Bb3+Db4 F3+A3+C4', const ['0:3.7@.44'], takt: 17, v: 0.44)
    ..begleite('$akk F3+A3+C4', const ['0:3.6@.36'], takt: 25, v: 0.36);
  // Die erste Strophe, ohne den letzten Ton.
  p.stimme('klavier', klang: filzklavier, pegel: -23.5, hall: 0.36, lage: -0.12, locker: 0.018)
    ..spiele('$erste r:4 |', v: 0.46)
    ..begleite(akk, const ['1:.7@.3 2.67:1@.26'], takt: 9, v: 0.3)
    ..spiele('$erste F4:3 r:1 |', takt: 25, v: 0.42);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.42, lage: 0.12, locker: 0.02)
    ..spiele('$erste r:4 |', takt: 9, um: 0, v: 0.5)
    ..spiele('A4:4 | F4:4 | C5:3 r:1 | E4:3 r:1 | D5:4 | C#5:3 r:1 | D5:2 Db5:2 | C5:3 r:1 |', takt: 17, v: 0.34);
  // Die zweite. Sie fängt genauso an.
  p.stimme('geige', linie: LinienArt.geige, pegel: -23.5, hall: 0.46, lage: 0.2, locker: 0.02)
      .spiele('F4:1 A4:1 C5:1 D5:2 C5:1 A4:1 F4:1 | A4:1 C5:1 F5:1 C6:3 r:2 | G4:1 Bb4:1 D5:1 E5:2 D5:1 Bb4:1 G4:1 | A4:1 C5:1 F5:1 C6:4 r:1 |', takt: 17, v: 0.52);
  p.stimme('cello', linie: LinienArt.cello, pegel: -25.5, hall: 0.4, lage: -0.2, locker: 0.024)
      .spiele('A3:3 F3:1 | D3:3 r:1 | A3:2 F3:2 | G3:3 r:1 | Bb3:3 G3:1 | E3:2 C#3:2 | D3:2 Db3:2 | C3:3 r:1 |', takt: 17, v: 0.46);
  p.stimme('harfe', klang: harfe, pegel: -27, hall: 0.44, lage: 0.35, locker: 0.012)
      .zerlege('D3+A3+C4+F4 Bb2+F3+A3+D4 C3+F3+A3+C4 C3+G3+Bb3+E4 G2+D3+Bb3+D4 A2+E3+G3+C#4 Bb2+F3+D4+F4 F2+C3+A3+C4', '01232321', takt: 17, v: 0.36, halten: 2.6);
  // Was vom Himmel kommt.
  p.stimme('celesta', klang: celesta, pegel: -28.5, hall: 0.55, lage: 0.42, locker: 0.02)
    ..spiele('r:2.5 C6:.5 r:1 | r:1.5 A5:.5 F6:.5 r:1.5 | r:3 D6:.5 r:.5 | r:1 E6:.5 r:.5 Bb5:.5 r:1.5 | r:2.5 C6:.5 A5:.5 r:.5 | r:1.5 D6:.5 r:2 | r:3 G5:.5 r:.5 | r:2 A5:.5 C6:.5 r:1 |', v: 0.32)
    // Das hohe C, und diesmal klemmt nichts dahinter.
    ..spiele('r:3 C6:3 r:2 |', takt: 19, v: 0.44)
    ..spiele('r:3 C6:4 r:1 |', takt: 23, v: 0.44)
    ..spiele('r:4 | r:4 | r:1.5 A5:.5 F6:.5 r:1.5 | r:4 | r:2.5 C6:.5 A5:.5 r:.5 | r:4 | r:4 | F5:.5 A5:.5 C6:.5 F6:2.5 |', takt: 25, v: 0.34);
  p.stimme('schere', klang: schere, pegel: -33, hall: 0.3, lage: 0.1, locker: 0)
    ..spiele('E4:.7 r:3.3 |', takt: 8, v: 0.8)
    ..spiele('E4:.7 r:3.3 |', takt: 16, v: 0.8);
  // Schritte: links, rechts, und der Schnee gibt nach.
  p.stimme('schnee', klang: besenTipp, pegel: -34.5, hall: 0.14, lage: -0.1, locker: 0.012)
    ..muster('5.4.5.4.', anzahl: 7)
    ..muster('5.4.5.4.', takt: 9, anzahl: 7)
    ..muster('4.3.4.3.', takt: 25, anzahl: 6);
  return p;
}

/// Verhör „Sechzehn Schritte“ in d-Moll: Ruby spielt ihr Lied im Keller, eine
/// Klarinette fragt nach. Der Druck ist der Gang im Dunkeln: sechzehn Schritte,
/// jeder etwas lauter, und dann hört man nur noch das Herz.
Partitur verhoerRuby() {
  final p = Partitur(tempo: 76, zaehler: 4, takte: 32, swing: 0.62, raum: Raum.zimmer, samen: 672, glanz: 0.8);
  const lied = 'F3:1 A3:1 C4:1 D4:2 C4:1 A3:1 F3:1 | G3:1 Bb3:1 D4:1 E4:2 D4:1 Bb3:1 G3:1 | A3:1 C4:1 F4:1 G4:2 F4:1 D4:1 C4:1 | Bb3:1 A3:1 G3:1 E3:1 | D3:3 r:1 |';
  final kl = p.stimme('klavier', klang: barklavier, pegel: -22.5, hall: 0.3, lage: -0.25, locker: 0.02, kette: [() => Filter.tief(2300)])
    ..spiele(lied, um: -12, v: 0.5)
    ..spiele(lied, takt: 9, v: 0.44)
    ..begleite('D3+F3+C4 D3+F3+A3 Bb2+F3+A3 A2+G3+C#4 G2+F3+Bb3 C3+E3+Bb3 F2+E3+A3 A2+E3+G3/A2+C#3+G3', const ['0:1.4@.44 2.67:1.1@.3'], takt: 17, v: 0.4)
    ..spiele('F2:1 A2:1 C3:1 D3:2 C3:1 A2:1 F2:1 | G2:1 Bb2:1 D3:1 E3:2 D3:1 Bb2:1 G2:1 | A2:1 C3:1 F3:1 G3:1 | r:4 | r:4 | r:4 |', takt: 25, v: 0.46);
  // Nur oben ging nichts mehr: Der Ton kommt, und er klemmt.
  kl.spiele('C6:.15 r:3.85 |', takt: 28, v: 0.3);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.16, lage: 0.05, locker: 0.01)
    ..spiele('D2:3 A1:1 | D2:3 r:1 | G1:3 D2:1 | C2:3 r:1 | F1:3 C2:1 | Bb1:3 r:1 | G1:2 A1:2 | D2:2 r:2 |', v: 0.54)
    ..spiele('D2:1.5 F2:.5 A2:1 F2:1 | D2:2 C2:2 | G1:1.5 Bb1:.5 D2:1 Bb1:1 | C2:2 E2:2 | F2:1.5 E2:.5 C2:1 A1:1 | Bb1:2 F2:2 | G1:2 A1:2 | D2:2 A1:2 |', takt: 9, v: 0.58)
    ..spiele('D2:1 r:.5 D2:.5 F2:1 A2:1 | C2:1 r:.5 C2:.5 D2:1 F2:1 | Bb1:1 r:.5 Bb1:.5 D2:1 F2:1 | A1:1 r:.5 A1:.5 C#2:1 E2:1 | G1:1 r:.5 G1:.5 Bb1:1 D2:1 | C2:1 r:.5 C2:.5 E2:1 G2:1 | F1:1 r:.5 F1:.5 A1:1 C2:1 | A1:2 A1:1 C#2:1 |', takt: 17, v: 0.58)
    ..spiele('D2:4 | C2:4 | Bb1:4 | A1:4 | F1:4 | r:4 | G1:2 A1:2 | D2:3 r:1 |', takt: 25, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.4, lage: 0.2, locker: 0.02)
    ..spiele('r:4 | r:2 A4:.5 C5:.5 F5:1 | r:4 | r:2 Bb4:.5 D5:.5 G5:1 | r:4 | r:2 F4:.5 A4:.5 D5:1 | r:4 | r:1 E4:1 F4:1 A4:1 |', takt: 9, v: 0.44)
    ..spiele('F5:1.5 E5:.5 D5:1 C5:1 | D5:3 r:1 | D5:1.5 C5:.5 A4:1 F4:1 | E4:2 G4:1 C#5:1 | D5:1.5 C5:.5 Bb4:1 F4:1 | G4:2 E4:1 C5:1 | A4:3 r:1 | G4:1 E4:1 C#5:1 r:1 |', takt: 17, v: 0.52);
  p.stimme('besen', klang: besenKreis, pegel: -34, hall: 0.12, lage: 0.3, locker: 0.006)
    ..muster('5.4.', takt: 9, anzahl: 16, dauer: 1.6)
    ..muster('4...', takt: 25, anzahl: 6, dauer: 1.6);
  p.stimme('ride', klang: ride, pegel: -34, hall: 0.16, lage: 0.35, locker: 0.006).muster('5..4.35..4.3', takt: 17, anzahl: 8, dauer: 0.5);

  // --- Der Druck ---
  const gang = '1...2...2...3...3...4...4...5...5...6...6...7...7...8...8...9...';
  final gehen = p.stimme('schritte', klang: trommelDum, pegel: -23, hall: 0.2, lage: -0.1, locker: 0.004, stamm: 'spannung');
  final knarz = p.stimme('dielen', klang: randschlag, pegel: -33, hall: 0.26, lage: 0.1, locker: 0.008, stamm: 'spannung');
  for (final t in const [1, 9, 17, 25]) {
    gehen.muster(gang, takt: t, anzahl: 4, takteJeMuster: 4, ton: 'D2', dauer: 0.6);
    knarz.muster('..2...3...3...4...4...5...5...6.'.padRight(32, '.'), takt: t, anzahl: 4, takteJeMuster: 4);
  }
  final herz = p.stimme('herz', klang: herzschlag, pegel: -24.5, hall: 0.08, locker: 0, stamm: 'spannung');
  for (final t in const [5, 13, 21, 29]) {
    herz.muster('9.7.8.7.', takt: t, anzahl: 4, dauer: 0.6);
  }
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.36, lage: 0.2, stamm: 'spannung')
    ..spiele('A3+D4:4 | A3+D4:4 | Bb3+D4:4 | Bb3+E4:4 | A3+F4:4 | Bb3+F4:4 | Bb3+E4:2 C#4+G4:2 | D4+F4:4 |', v: 0.4)
    ..spiele('D4+F4:4 | D4+A4:4 | D4+Bb4:4 | E4+Bb4:4 | F4+C5:4 | F4+D5:4 | E4+D5:2 E4+C#5:2 | F4+D5:4 |', takt: 9, v: 0.46)
    ..spiele('F4+D5:4 | F4+C5:4 | F4+D5:4 | G4+C#5:4 | F4+D5:4 | G4+E5:4 | A4+E5:4 | G4+C#5:4 |', takt: 17, v: 0.52)
    ..spiele('A4+D5:4 | G4+E5:4 | A4+F5:4 | G4+C#5+G5:4 | r:4 | r:4 | G4+Bb4:2 G4+C#5:2 | F4+D5:4 |', takt: 25, v: 0.5);
  p.stimme('unten', klang: bassStreicher, pegel: -26, hall: 0.24, stamm: 'spannung')
      .spiele('D2:4 | D2:4 | D2:4 | D2:4 | r:4 | r:4 | r:4 | r:4 | D2:4 | D2:4 | D2:4 | D2:4 | r:4 | r:4 | r:4 | r:4 | D2:4 | C2:4 | Bb1:4 | A1:4 | r:4 | r:4 | r:4 | r:4 | D2:4 | C2:4 | Bb1:4 | A1:4 |', v: 0.5);
  return p;
}

/// Verhör „Soll ich das abtippen?“ in a-Moll: Greta antwortet auf jede Frage,
/// in genau so vielen Tönen, wie man gefragt hat. Jedes Mal, wenn das Cello
/// nicht fragt, bleibt der Takt leer. Den Rhythmus schreibt die Maschine.
Partitur verhoerGreta() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 673, glanz: 1);
  const bassA = 'A1:.4 r:1.6 E2:.4 r:1.6 | A1:.4 r:1.6 E2:.4 r:1.6 | F1:.4 r:1.6 C2:.4 r:1.6 | F1:.4 r:1.6 C2:.4 r:1.6 | D2:.4 r:1.6 A1:.4 r:1.6 | D2:.4 r:1.6 F1:.4 r:1.6 | E2:.4 r:1.6 B1:.4 r:1.6 | E2:.4 r:3.6 |';
  const bassB = 'C2:.4 r:1.6 G2:.4 r:1.6 | B1:.4 r:1.6 G2:.4 r:1.6 | A1:.4 r:1.6 E2:.4 r:1.6 | G1:.4 r:1.6 D2:.4 r:1.6 | F1:.4 r:1.6 C2:.4 r:1.6 | D2:.4 r:1.6 A1:.4 r:1.6 | B1:.4 r:1.6 F2:.4 r:1.6 | E2:.4 r:3.6 |';
  p.stimme('bass', klang: pizzicato, pegel: -22.5, hall: 0.16, locker: 0.003)
    ..spiele(bassA, v: 0.56)
    ..spiele(bassA, takt: 9, v: 0.58)
    ..spiele(bassB, takt: 17, v: 0.6)
    ..spiele(bassA, takt: 25, v: 0.58)
    ..spiele(bassB, takt: 33, v: 0.6)
    ..spiele(bassA, takt: 41, v: 0.54);
  // Zehn Finger, sehr gleichmäßig. Eine halbe Zeile bleibt leer.
  final m = p.stimme('maschine', klang: schreibtaste, pegel: -29.5, hall: 0.14, lage: 0.25, locker: 0.0015);
  for (final t in const [1, 9, 17, 25, 33, 41]) {
    m.muster('6.5.6.556.5.6.55', takt: t, anzahl: 3);
    m.muster('6.5.6.55........', takt: t + 3);
    m.muster('6.5.6.556.5.6.55', takt: t + 4, anzahl: 3);
  }
  p.stimme('zeile', klang: zeilenende, pegel: -31, hall: 0.24, lage: 0.3, locker: 0)
    ..muster('..7.', takt: 4)
    ..muster('..7.', takt: 12)
    ..muster('..7.', takt: 20)
    ..muster('..7.', takt: 28)
    ..muster('..7.', takt: 36)
    ..muster('..7.', takt: 44);
  // Die Frage und die Antwort.
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.3, lage: -0.25, locker: 0.012)
    ..spiele('E3:.5 A3:.5 C4:1 r:2 | r:4 | F3:.5 A3:.5 E4:1 r:2 | r:4 | D3:.5 F3:.5 A3:.5 D4:.5 r:2 | r:4 | r:4 | r:4 |', v: 0.52)
    ..spiele('E3:.5 A3:.5 C4:1 r:2 | r:4 | F3:.5 A3:.5 E4:1 r:2 | r:4 | F3:.5 A3:.5 D4:.5 F4:.5 r:2 | r:4 | E3:.5 G#3:.5 D4:1 r:2 | r:4 |', takt: 9, v: 0.54)
    ..spiele('G3:1.5 C4:.5 E4:2 | D4:2 G3:2 | E4:1.5 C4:.5 A3:2 | B3:3 r:1 | A3:1.5 C4:.5 F4:2 | E4:1 D4:1 A3:2 | F4:2 D4:1 B3:1 | G#3:2 r:2 |', takt: 17, v: 0.56)
    ..spiele('E3:.5 A3:.5 C4:1 r:2 | r:4 | F3:.5 A3:.5 E4:1 r:2 | r:4 | D3:.5 F3:.5 A3:.5 D4:.5 r:2 | r:4 | r:4 | r:4 |', takt: 25, v: 0.52)
    ..spiele('G3:1.5 C4:.5 E4:2 | D4:2 G3:2 | E4:1.5 C4:.5 A3:2 | B3:3 r:1 | A3:1.5 C4:.5 F4:2 | E4:1 D4:1 A3:2 | F4:2 D4:1 B3:1 | G#3:2 r:2 |', takt: 33, v: 0.58)
    ..spiele('E3:.5 A3:.5 C4:1 r:2 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 |', takt: 41, v: 0.48);
  p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.36, lage: 0.2, locker: 0.002)
    ..spiele('r:2 C5:.5 B4:.5 A4:1 | r:4 | r:2 E5:.5 C5:.5 A4:1 | r:4 | r:2 D5:.5 C5:.5 A4:.5 F4:.5 | r:4 | r:4 | r:4 |', v: 0.46)
    ..spiele('r:2 C5:.5 B4:.5 A4:1 | r:4 | r:2 E5:.5 C5:.5 A4:1 | r:4 | r:2 F5:.5 D5:.5 C5:.5 A4:.5 | r:4 | r:2 D5:.5 B4:.5 G#4:1 | r:4 |', takt: 9, v: 0.48)
    ..zerlege('C5+E5+G5 B4+D5+G5 A4+C5+E5 G4+B4+D5 F4+A4+C5 F4+A4+D5 F4+B4+D5 E4+G#4+B4', '0.1.2.1.', takt: 17, v: 0.36, halten: 1.4)
    ..spiele('r:2 C5:.5 B4:.5 A4:1 | r:4 | r:2 E5:.5 C5:.5 A4:1 | r:4 | r:2 D5:.5 C5:.5 A4:.5 F4:.5 | r:4 | r:4 | r:4 |', takt: 25, v: 0.46)
    ..zerlege('C5+E5+G5 B4+D5+G5 A4+C5+E5 G4+B4+D5 F4+A4+C5 F4+A4+D5 F4+B4+D5 E4+G#4+B4', '0121.121', takt: 33, v: 0.38, halten: 1.4)
    // Am Ende fragt niemand mehr, und sie antwortet trotzdem.
    ..spiele('r:2 C5:.5 B4:.5 A4:1 | r:4 | r:2 E5:.5 C5:.5 A4:1 | r:4 | r:2 D5:.5 C5:.5 A4:.5 F4:.5 | r:4 | r:2 B4:.5 G#4:.5 E4:1 | r:4 |', takt: 41, v: 0.4);
  p.stimme('klavier', klang: filzklavier, pegel: -27, hall: 0.24, lage: -0.1, locker: 0.004)
    ..begleite('A3+C4+E4 A3+C4+E4 A3+C4+F4 A3+C4+E4 A3+D4+F4 A3+C4+F4 G#3+D4+E4 G#3+B3+E4', const ['1:.3@.36 3:.3@.32'], takt: 9, v: 0.34)
    ..begleite('G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+D4 A3+C4+F4 A3+D4+F4 A3+B3+F4 G#3+B3+E4', const ['1:.3@.4 3:.3@.36'], takt: 17, v: 0.36)
    ..begleite('A3+C4+E4 A3+C4+E4 A3+C4+F4 A3+C4+E4 A3+D4+F4 A3+C4+F4 G#3+D4+E4 G#3+B3+E4', const ['1:.3@.36 3:.3@.32'], takt: 25, v: 0.34)
    ..begleite('G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+D4 A3+C4+F4 A3+D4+F4 A3+B3+F4 G#3+B3+E4', const ['1:.3@.4 3:.3@.36'], takt: 33, v: 0.36);

  // --- Der Druck ---
  // Der Zug fährt, und das Papier geht aus.
  p.stimme('gleis', klang: gleisstoss, pegel: -24.5, hall: 0.12, locker: 0.002, stamm: 'spannung').muster('8...5...', anzahl: 48, dauer: 0.5);
  p.stimme('maschine2', klang: schreibtaste, pegel: -28.5, hall: 0.14, lage: -0.25, locker: 0.0015, stamm: 'spannung').muster('.4.4.4.4.4.4.5.6', anzahl: 48);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.', anzahl: 48, dauer: 0.6);
  p.stimme('streicher', klang: staccato, pegel: -25, hall: 0.2, lage: -0.2, locker: 0.004, stamm: 'spannung')
    ..zerlege('A3+C4+E4 A3+C4+E4 A3+C4+F4 A3+C4+F4 A3+D4+F4 A3+D4+F4 G#3+D4+E4 G#3+B3+E4', '01210121', takt: 9, v: 0.44, halten: 0.4)
    ..zerlege('G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+D4 A3+C4+F4 A3+D4+F4 A3+B3+F4 G#3+B3+E4', '0121012101210121', takt: 17, v: 0.46, halten: 0.5)
    ..zerlege('A3+C4+E4 A3+C4+E4 A3+C4+F4 A3+C4+F4 A3+D4+F4 A3+D4+F4 G#3+D4+E4 G#3+B3+E4', '01210121', takt: 25, v: 0.48, halten: 0.4)
    ..zerlege('G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+D4 A3+C4+F4 A3+D4+F4 A3+B3+F4 G#3+B3+E4', '0121012101210121', takt: 33, v: 0.52, halten: 0.5)
    ..zerlege('A3+C4+E4 A3+C4+E4 A3+C4+F4 A3+C4+F4 A3+D4+F4 A3+D4+F4 G#3+D4+E4 G#3+B3+E4', '01210121', takt: 41, v: 0.44, halten: 0.4);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.36, lage: 0.25, stamm: 'spannung')
    ..spiele('E4+A4:4 | E4+A4:4 | F4+A4:4 | E4+A4:4 | F4+A4:4 | D4+A4:4 | E4+G#4:4 | E4+B4:4 |', v: 0.38)
    ..spiele('G4+E5:4 | G4+D5:4 | A4+C5:4 | B4+D5:4 | A4+F5:4 | A4+D5:4 | B4+F5:4 | G#4+E5:4 |', takt: 17, v: 0.48)
    ..spiele('G4+E5:4 | G4+D5:4 | A4+C5:4 | B4+D5:4 | A4+F5:4 | A4+D5:4 | B4+F5:4 | G#4+E5:4 |', takt: 33, v: 0.54);
  return p;
}

/// Verhör „Drei Fragen“ in d-Moll: der Walzer des Kontors, müde geworden. Die
/// Spieluhr läuft langsamer, die Schere schneidet immer noch die Enden ab, und
/// drei Takte lang wartet jedes Mal jemand auf eine Frage. Unter Druck zählt
/// eine Uhr mit, die jeden Tag vier Minuten nachgeht.
Partitur verhoerWren() {
  final p = Partitur(tempo: 92, zaehler: 3, takte: 48, raum: Raum.saal, samen: 674, glanz: 1);
  const akkA = 'D3+A3+F4 D3+A3+F4 C#3+A3+E4 C#3+G3+E4 C3+A3+F4 B2+G#3+F4 Bb2+G3+E4 r';
  const akkB = 'G2+Bb3+D4 G2+Bb3+D4 D3+A3+F4 D3+A3+F4 E3+G#3+D4 E3+G#3+B3 A2+G3+C#4 r';
  p.stimme('klavier', klang: filzklavier, pegel: -24.5, hall: 0.3, lage: -0.25, locker: 0.012)
    ..zerlege(akkA, '012', v: 0.38, halten: 1.6)
    ..zerlege(akkA, '012', takt: 9, v: 0.4, halten: 1.6)
    ..zerlege(akkB, '012', takt: 17, v: 0.42, halten: 1.6)
    ..zerlege(akkA, '012', takt: 25, v: 0.4, halten: 1.6)
    ..zerlege(akkB, '012', takt: 33, v: 0.42, halten: 1.6)
    ..zerlege(akkA, '012', takt: 41, v: 0.36, halten: 1.6);
  final uhr = p.stimme('spieluhr', klang: spieluhr, pegel: -25.5, hall: 0.46, lage: 0.3, locker: 0.012);
  const lied = 'D5:1 F5:2 | C#6:2 A5:1 | r:1 C#5:1 E5:1 | A5:3 | D5:1 F5:1 A5:1 | G#5:2 F5:1 | E5:1 G5:1 C#5:.5 r:.5 | r:3 |';
  uhr
    ..spiele(lied, takt: 9, v: 0.44)
    ..spiele(lied, takt: 25, v: 0.4)
    // Beim letzten Mal läuft sie zu Ende. Niemand schneidet.
    ..spiele('D5:1 F5:2 | C#6:2 A5:1 | r:1 C#5:1 E5:1 | A5:3 | D5:1 F5:1 A5:1 | G#5:2 F5:1 | E5:1 G5:1 C#5:1 | D5:3 |', takt: 41, v: 0.38);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.46, lage: 0.12, locker: 0.02)
    ..spiele('r:3 | r:1 A4:1 D5:1 | C#5:3 | r:3 | r:1 F4:1 A4:1 | G#4:3 | r:3 | r:3 |', v: 0.44)
    ..spiele('Bb4:1 A4:1 G4:1 | D5:3 | F4:1 E4:1 D4:1 | A4:3 | G#4:1 B4:1 D5:1 | E5:2 B4:1 | C#5:1 Bb4:1 G4:.5 r:.5 | r:3 |', takt: 17, v: 0.5)
    ..spiele('Bb4:1 A4:1 G4:1 | D5:2 G5:1 | F5:1 E5:1 D5:1 | A4:3 | G#4:1 B4:1 D5:1 | F5:2 E5:1 | C#5:1 Bb4:1 G4:.5 r:.5 | r:3 |', takt: 33, v: 0.54);
  p.stimme('cello', linie: LinienArt.cello, pegel: -25.5, hall: 0.36, lage: -0.12, locker: 0.022)
    ..spiele('D3:3 | D3:3 | C#3:3 | C#3:3 | C3:3 | B2:3 | Bb2:2.5 r:.5 | r:3 |', takt: 9, v: 0.42)
    ..spiele('G2:3 | Bb2:2 G2:1 | D3:3 | A2:3 | E3:3 | B2:3 | A2:2.5 r:.5 | r:3 |', takt: 17, v: 0.48)
    ..spiele('D3:3 | D3:3 | C#3:3 | C#3:3 | C3:3 | B2:3 | Bb2:2.5 r:.5 | r:3 |', takt: 25, v: 0.44)
    ..spiele('G2:3 | Bb2:2 G2:1 | D3:3 | A2:3 | E3:3 | B2:3 | A2:2.5 r:.5 | r:3 |', takt: 33, v: 0.5)
    ..spiele('D3:3 | D3:3 | C#3:3 | C#3:3 | C3:3 | B2:3 | A2:3 | D3:3 |', takt: 41, v: 0.44);
  // Zwei Tassen Kamillentee.
  p.stimme('tassen', klang: glas, pegel: -31, hall: 0.42, lage: -0.4, locker: 0.02)
    ..spiele('r:3 | r:3 | r:3 | r:1 A5:1 D6:1 |', takt: 5, v: 0.34)
    ..spiele('r:3 | r:3 | r:3 | r:1 A5:1 D6:1 |', takt: 21, v: 0.34)
    ..spiele('r:3 | r:3 | r:3 | r:1 A5:1 D6:1 |', takt: 37, v: 0.34);
  final sch = p.stimme('schere', klang: schere, pegel: -32, hall: 0.16, lage: 0.1, locker: 0.002);
  for (final t in const [9, 17, 25, 33]) {
    sch.muster('.43', takt: t, anzahl: 6, ton: 'C5', dauer: 0.2);
  }
  final schnitt = p.stimme('schnitt', klang: schere, pegel: -29.5, hall: 0.34, lage: 0.2, locker: 0);
  for (final t in const [7, 15, 23, 31, 39]) {
    schnitt.spiele('r:2.3 E4:.7 |', takt: t, v: 0.85);
  }

  // --- Der Druck ---
  // Vier Schläge, wo drei hingehören: Die Uhr geht nach.
  p.stimme('uhr', klang: uhrtick, pegel: -28, hall: 0.24, lage: -0.3, locker: 0, stamm: 'spannung').muster('7.5.6.5.', anzahl: 48);
  p.stimme('uhr2', klang: uhrtick, pegel: -33, hall: 0.4, lage: 0.4, locker: 0, stamm: 'spannung').muster('5....4....4...', takt: 17, anzahl: 32);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7...', anzahl: 48, dauer: 0.6);
  p.stimme('streicher', klang: staccato, pegel: -25.5, hall: 0.24, lage: -0.2, locker: 0.005, stamm: 'spannung')
    ..zerlege('D3+A3+F4 D3+A3+F4 C#3+A3+E4 C#3+G3+E4 C3+A3+F4 B2+G#3+F4 Bb2+G3+E4 A2+G3+C#4', '012121', takt: 9, v: 0.42, halten: 0.35)
    ..zerlege('G3+Bb3+D4 G3+Bb3+D4 F3+A3+D4 F3+A3+D4 E3+G#3+D4 E3+G#3+B3 E3+G3+C#4 E3+G3+C#4', '012121', takt: 17, v: 0.46, halten: 0.35)
    ..zerlege('D3+A3+F4 D3+A3+F4 C#3+A3+E4 C#3+G3+E4 C3+A3+F4 B2+G#3+F4 Bb2+G3+E4 A2+G3+C#4', '012121', takt: 25, v: 0.48, halten: 0.35)
    ..zerlege('G3+Bb3+D4 G3+Bb3+D4 F3+A3+D4 F3+A3+D4 E3+G#3+D4 E3+G#3+B3 E3+G3+C#4 E3+G3+C#4', '012121', takt: 33, v: 0.52, halten: 0.35);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.4, lage: 0.2, stamm: 'spannung')
    ..spiele('A4+D5:3 | A4+D5:3 | A4+C#5:3 | G4+C#5:3 | A4+C5:3 | G#4+B4:3 | G4+Bb4:3 | G4+A4:3 |', v: 0.36)
    ..spiele('Bb4+D5:3 | Bb4+D5:3 | A4+D5:3 | A4+F5:3 | G#4+D5:3 | B4+D5:3 | C#5+G5:3 | C#5+E5:3 |', takt: 17, v: 0.44)
    ..spiele('D5+G5:3 | D5+Bb5:3 | D5+A5:3 | D5+F5:3 | D5+G#5:3 | D5+B5:3 | C#5+G5:3 | C#5+E5:3 |', takt: 33, v: 0.5)
    ..spiele('A4+D5:3 | A4+D5:3 | A4+C#5:3 | G4+C#5:3 | A4+C5:3 | G#4+B4:3 | G4+C#5:3 | F4+D5:3 |', takt: 41, v: 0.4);
  p.stimme('theremin', linie: LinienArt.theremin, pegel: -27, hall: 0.5, lage: 0.3, locker: 0.015, stamm: 'spannung')
      .spiele('D5:3 | Bb4:3 | A5:2 F5:1 | D5:3 | G#5:2 D5:1 | B4:3 | C#5:2 G5:.5 r:.5 | r:3 |', takt: 33, v: 0.4);
  return p;
}
