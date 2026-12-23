import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import '../szenen.dart' show gansinstrument;

// Unterschartental, 1204 Meter: ein Ländler für einen Bahnhof, an dem am Tag
// ein Zug hält, und zwei Verhöre, von denen eines einen Schnabel hat.

/// Bahnhof „Zwanzig Uhr vier“ in F-Dur: ein Ländler, zu dem niemand tanzt. Die
/// Zither spielt ihn für sich, die Klarinette wartet mit. In der Mitte kommt der
/// Gong aus dem Lautsprecher, C, A, F und E, und alle hören auf zu spielen.
Partitur bahnhof() {
  final p = Partitur(tempo: 98, zaehler: 3, takte: 56, raum: Raum.saal, samen: 681, glanz: 1.4);
  const lied = 'A4:1.5 Bb4:.5 C5:1 | F5:2 E5:1 | D5:1.5 C5:.5 A4:1 | C5:3 | Bb4:1.5 C5:.5 D5:1 | G4:2 Bb4:1 | A4:1 F4:1 G4:1 | C5:2 r:1 |';
  const heim = 'A4:1.5 Bb4:.5 C5:1 | F5:2 E5:1 | D5:1.5 C5:.5 A4:1 | C5:3 | Bb4:1.5 C5:.5 D5:1 | E5:2 G5:1 | F5:1 C5:1 A4:1 | F4:2 r:1 |';
  const mitte = 'D5:1 F5:1 A5:1 | G5:2 F5:1 | E5:1 G5:1 Bb5:1 | A5:3 | D5:1.5 E5:.5 F5:1 | Bb4:2 D5:1 | C5:1 A4:1 B4:1 | C5:3 |';
  const akkA = 'F3+A3+C4 F3+A3+C4 F3+A3+D4 E3+A3+C4 G3+Bb3+D4 G3+Bb3+E4 F3+A3+D4 E3+G3+C4';
  const akkH = 'F3+A3+C4 F3+A3+C4 F3+A3+D4 E3+A3+C4 G3+Bb3+D4 G3+Bb3+E4 F3+A3+C4 F3+A3+C4';
  const akkM = 'F3+A3+D4 G3+Bb3+D4 G3+Bb3+E4 F3+A3+C4 F3+A3+D4 F3+Bb3+D4 F3+A3+C4/F3+G3+B3 E3+G3+C4';
  final zi = p.stimme('zither', klang: zither, pegel: -22.5, hall: 0.32, lage: -0.15, locker: 0.014)
    ..spiele(lied, v: 0.5)
    ..begleite(akkA, const ['1:.8@.34 2:.8@.3'], v: 0.3)
    ..begleite(akkH, const ['1:.8@.34 2:.8@.3'], takt: 9, v: 0.32)
    ..begleite(akkM, const ['1:.8@.36 2:.8@.32'], takt: 17, v: 0.34)
    // Ganz hinten im Saal zupft noch jemand.
    ..spiele('F4:1 A4:1 C5:1 | r:3 | D4:1 F4:1 A4:1 | r:3 | G4:1 Bb4:1 D5:1 | r:3 | E4:1 G4:1 C5:1 | r:3 |', takt: 29, v: 0.34)
    ..begleite(akkM, const ['1:.8@.36 2:.8@.32'], takt: 37, v: 0.34)
    ..spiele(heim, takt: 45, v: 0.5)
    ..begleite(akkH, const ['1:.8@.34 2:.8@.3'], takt: 45, v: 0.3);
  // Vier Takte, die man noch einmal hört, während sie ausgehen.
  zi.spiele('A4:1.5 Bb4:.5 C5:1 | F4:3 | C4:1 F4:1 A4:1 | F4:2 r:1 |', takt: 53, v: 0.34);
  const bassA = 'F2:.8 r:2.2 | C2:.8 r:2.2 | D2:.8 r:2.2 | A1:.8 r:2.2 | G1:.8 r:2.2 | C2:.8 r:2.2 | D2:.8 r:2.2 | C2:.8 r:2.2 |';
  const bassH = 'F2:.8 r:2.2 | C2:.8 r:2.2 | D2:.8 r:2.2 | A1:.8 r:2.2 | G1:.8 r:2.2 | C2:.8 r:2.2 | F1:.8 r:2.2 | F2:.8 r:2.2 |';
  const bassM = 'D2:.8 r:2.2 | G1:.8 r:2.2 | C2:.8 r:2.2 | F2:.8 r:2.2 | D2:.8 r:2.2 | Bb1:.8 r:2.2 | F2:1 r:1 G1:1 | C2:.8 r:2.2 |';
  p.stimme('bass', klang: pizzicato, pegel: -23.5, hall: 0.2, lage: 0.05, locker: 0.01)
    ..spiele(bassA, v: 0.5)
    ..spiele(bassH, takt: 9, v: 0.54)
    ..spiele(bassM, takt: 17, v: 0.56)
    ..spiele(bassM, takt: 37, v: 0.58)
    ..spiele(bassH, takt: 45, v: 0.56);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.4, lage: 0.18, locker: 0.02)
    ..spiele(heim, takt: 9, v: 0.5)
    ..spiele('A4:3 | Bb4:3 | C5:3 | C5:2 A4:1 | A4:3 | F4:3 | A4:2 G4:1 | G4:3 |', takt: 37, v: 0.36)
    ..spiele('F4:3 | A4:2 G4:1 | F4:3 | E4:3 | D4:3 | G4:2 Bb4:1 | A4:2 F4:1 | C4:2 r:1 |', takt: 45, v: 0.38);
  p.stimme('akkordeon', klang: akkordeon, pegel: -26, hall: 0.36, lage: -0.32, locker: 0.018)
    ..spiele(mitte, takt: 17, v: 0.46)
    ..begleite(akkH, const ['0:2.8@.3'], takt: 45, v: 0.3);
  p.stimme('geige', linie: LinienArt.geige, pegel: -24, hall: 0.46, lage: 0.3, locker: 0.02).spiele(mitte, takt: 37, v: 0.5);
  // „Achtung am Gleis eins.“
  p.stimme('gong', klang: spieluhr, pegel: -25, hall: 0.62, lage: 0.1, locker: 0.003, kette: [() => Filter.hoch(420), () => Filter.tief(3600), () => Filter.glocke(1250, 5, q: 1.6)])
    ..spiele('C6:1 A5:1 F5:1 | E5:3 | r:3 | r:3 |', takt: 25, v: 0.5)
    ..spiele('r:3 | r:1 C6:1 A5:1 | F5:1 E5:2 | r:3 |', takt: 33, v: 0.3);
  p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.5, lage: 0.42, locker: 0.02)
    ..spiele('r:3 | r:2 C6:1 | r:3 | A5:1 E6:1 r:1 | r:3 | r:2 D6:1 | r:3 | G5:1 C6:1 r:1 |', takt: 9, v: 0.3)
    ..spiele('r:3 | A5:1 C6:1 r:1 | r:3 | A5:1 E5:1 r:1 | r:3 | Bb5:1 D6:1 r:1 | r:3 | C6:3 |', takt: 29, v: 0.32)
    ..spiele('r:3 | r:2 C6:1 | r:3 | A5:1 E6:1 r:1 | r:3 | r:2 Bb5:1 | r:3 | F5:.5 A5:.5 C6:2 |', takt: 45, v: 0.32);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.4)
    ..spiele('F3+C4:5.8 r:.2 | F3+D4:5.8 r:.2 | G3+D4:5.8 r:.2 | E3+C4:5.8 r:.2 |', takt: 29, v: 0.36)
    ..begleite(akkM, const ['0:2.9@.34'], takt: 37, v: 0.34);
  // Die Bahnhofsuhr nimmt es genau, aber nicht mit dem Dreivierteltakt.
  p.stimme('uhr', klang: uhrtick, pegel: -35, hall: 0.4, lage: 0.5, locker: 0)
    ..muster('5.4.5.', takt: 25, anzahl: 12)
    ..muster('4...3.', takt: 53, anzahl: 4);
  return p;
}

/// Verhör „Nicht fragen“ in d-Moll: Enzo hat vierzig Jahre lang nicht gefragt,
/// was in den Kisten ist. Die Mandoline sagt es fast. Unter Druck klackert
/// Knoten für Knoten das Seil über die Rolle, bis hundertzwölf, dann hält es an.
Partitur verhoerEnzo() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 28, raum: Raum.saal, samen: 682, glanz: 1.1);
  const a1 = 'A4:1 D5:.5 E5:.5 F5:2 | E5:.5 F5:.5 E5:.5 D5:.5 C5:2 | D5:1 C5:.5 Bb4:.5 A4:1 G4:1 | A4:3 r:1 |';
  const a2 = 'A4:1 D5:.5 E5:.5 F5:2 | G5:.5 A5:.5 G5:.5 F5:.5 E5:2 | F5:1 E5:.5 D5:.5 C#5:1 E5:1 | D5:3 r:1 |';
  const b = 'Bb4:1 D5:1 F5:1.5 E5:.5 | D5:1 C5:1 A4:2 | G4:1 Bb4:1 D5:1.5 C#5:.5 | E5:2 r:2 |';
  p.stimme('gitarre', klang: schlaggitarre, pegel: -25, hall: 0.2, lage: -0.3, locker: 0.012)
      .begleite('D3+A3+F4 A3+C4+E4 G3+Bb3+D4 A3+C#4+E4 D3+A3+F4 G3+Bb3+E4 A3+D4+F4/A3+C#4+G4 D3+A3+F4', const ['1:.6@.4 2:.6@.34 3:.6@.38'], v: 0.4);
  p.stimme('gitarre2', klang: zither, pegel: -25.5, hall: 0.3, lage: -0.25, locker: 0.012)
    ..zerlege('Bb2+F3+Bb3+D4 F2+C3+A3+C4 G2+D3+Bb3+D4 A2+E3+C#4+E4', '01232123', takt: 9, v: 0.42, halten: 1.6)
    ..begleite('D3+A3+F4 A3+C4+E4 G3+Bb3+D4 A3+C#4+E4 D3+A3+F4 G3+Bb3+E4 A3+D4+F4/A3+C#4+G4 D3+A3+F4', const ['1:.7@.34 2:.7@.3 3:.7@.34'], takt: 13, v: 0.36)
    ..zerlege('Bb2+F3+Bb3+D4 F2+C3+A3+C4 G2+D3+Bb3+D4 A2+E3+C#4+E4', '01232123', takt: 21, v: 0.42, halten: 1.6);
  p.stimme('bass', klang: pizzicato, pegel: -23, hall: 0.2, locker: 0.01)
    ..spiele('D2:1 r:3 | A1:1 r:3 | G1:1 r:3 | A1:1 r:1 E2:1 r:1 | D2:1 r:3 | C2:1 r:3 | A1:1 r:1 A1:1 r:1 | D2:1 r:1 A1:1 r:1 |', v: 0.54)
    ..spiele('Bb1:2 F2:2 | F1:2 C2:2 | G1:2 D2:2 | A1:2 E2:2 |', takt: 9, v: 0.56)
    ..spiele('D2:1 r:3 | A1:1 r:3 | G1:1 r:3 | A1:1 r:1 E2:1 r:1 | D2:1 r:3 | C2:1 r:3 | A1:1 r:1 A1:1 r:1 | D2:1 r:1 A1:1 r:1 |', takt: 13, v: 0.56)
    ..spiele('Bb1:2 F2:2 | F1:2 C2:2 | G1:2 D2:2 | A1:2 E2:2 | D2:4 | Bb1:4 | G1:2 A1:2 | D2:3 r:1 |', takt: 21, v: 0.54);
  p.stimme('mandoline', klang: mandoline, pegel: -22.5, hall: 0.36, lage: 0.1, locker: 0.016)
    ..spiele('$a1 $a2', v: 0.5)
    ..spiele(b, takt: 9, v: 0.54)
    ..spiele('$a1 $a2', takt: 13, um: 12, v: 0.4)
    ..spiele(b, takt: 21, v: 0.56)
    ..spiele('A4:1 D5:.5 E5:.5 F5:2 | E5:.5 F5:.5 E5:.5 D5:.5 Bb4:2 | Bb4:1 A4:.5 G4:.5 A4:1 C#5:1 | D5:3 r:1 |', takt: 25, v: 0.44);
  p.stimme('cello', linie: LinienArt.cello, pegel: -24, hall: 0.4, lage: -0.12, locker: 0.022)
    ..spiele('D3:2 F3:2 | F3:2 C3:2 | Bb2:2 D3:2 | C#3:3 r:1 |', takt: 9, v: 0.44)
    ..spiele('$a1 $a2', takt: 13, um: -12, v: 0.52)
    ..spiele('D3:2 F3:2 | F3:2 C3:2 | Bb2:2 D3:2 | C#3:3 r:1 | D3:4 | D3:4 | D3:2 C#3:2 | D3:3 r:1 |', takt: 21, v: 0.46);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -26, hall: 0.46, lage: 0.35, locker: 0.02)
      .spiele('F4:4 | E4:4 | D4:4 | E4:3 r:1 | F4:4 | G4:4 | A4:2 G4:2 | F4:3 r:1 |', takt: 13, v: 0.34);

  // --- Der Druck ---
  // Achtundzwanzig Takte zu vier Schlägen: Das sind hundertzwölf.
  final seil = p.stimme('knoten', klang: randschlag, pegel: -28, hall: 0.26, lage: 0.2, locker: 0.002, stamm: 'spannung');
  seil.muster('6...6...6...7...', anzahl: 27);
  seil.muster('6...7...8...9...', takt: 28);
  p.stimme('rad', klang: gleisstoss, pegel: -29, hall: 0.14, lage: -0.15, locker: 0.004, stamm: 'spannung').muster('5.......4.......', anzahl: 28, dauer: 0.5);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.8.7.', anzahl: 28, dauer: 0.6);
  // Das Summen: Es setzt sich zusammen, und dann ist es zufrieden.
  p.stimme('summen', klang: bassStreicher, pegel: -25.5, hall: 0.2, stamm: 'spannung')
      .spiele('D2:4 | D2:4 | D2:4 | C#2:4 | D2:4 | D2:4 | D2:2 C#2:2 | D2:4 | Bb1:4 | C2:4 | D2:4 | C#2:4 | D2:4 | D2:4 | D2:4 | C#2:4 | D2:4 | D2:4 | D2:2 C#2:2 | D2:4 | Bb1:4 | C2:4 | D2:4 | C#2:4 | D2:4 | D2:4 | D2:2 C#2:2 | D2:3 r:1 |', v: 0.46);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.38, lage: 0.2, stamm: 'spannung')
    ..spiele('A4+D5:4 | A4+C5:4 | G4+Bb4:4 | G4+C#5:4 | A4+D5:4 | Bb4+E5:4 | A4+D5:2 G4+C#5:2 | A4+D5:4 |', v: 0.36)
    ..spiele('Bb4+D5:4 | A4+C5:4 | Bb4+D5:4 | G4+C#5:4 |', takt: 9, v: 0.42)
    ..spiele('A4+F5:4 | C5+E5:4 | Bb4+D5:4 | C#5+E5:4 | D5+F5:4 | E5+G5:4 | D5+F5:2 C#5+E5:2 | A4+D5:4 |', takt: 13, v: 0.46)
    ..spiele('D5+F5:4 | C5+F5:4 | D5+G5:4 | C#5+G5:4 | A4+D5:4 | Bb4+D5:4 | G4+Bb4:2 G4+C#5:2 | F4+D5:3 r:1 |', takt: 21, v: 0.48);
  return p;
}

/// Verhör „Es ist ein Kontrabass“ in g-Moll: Ein Fagott streitet alles ab, ein
/// Kontrabass gibt ihm recht, und unter Druck meldet sich der Kontrabass mit
/// einem Ton, den man auf einem Kontrabass nicht spielen kann.
Partitur verhoerZirngibl() {
  final p = Partitur(tempo: 106, zaehler: 4, takte: 40, swing: 0.58, raum: Raum.zimmer, samen: 683, glanz: 0.9);
  const bassA = 'G1:.7 r:.3 D2:.7 r:.3 G2:.7 r:.3 D2:.7 r:.3 | C2:.7 r:.3 G2:.7 r:.3 Eb2:.7 r:.3 C2:.7 r:.3 | D2:.7 r:.3 A2:.7 r:.3 F#2:.7 r:.3 D2:.7 r:.3 | G1:.7 r:.3 D2:.7 r:.3 Bb1:.7 r:.3 A1:.7 r:.3 |';
  const bassB = 'Bb1:.7 r:.3 F2:.7 r:.3 Bb2:.7 r:.3 F2:.7 r:.3 | Eb2:.7 r:.3 Bb2:.7 r:.3 G2:.7 r:.3 Eb2:.7 r:.3 | A1:.7 r:.3 Eb2:.7 r:.3 C2:.7 r:.3 A1:.7 r:.3 | D2:.7 r:.3 A2:.7 r:.3 D2:.7 r:1.3 |';
  p.stimme('bass', klang: kontrabass, pegel: -21, hall: 0.14, lage: -0.05, locker: 0.006)
    ..spiele('$bassA $bassA', v: 0.6)
    ..spiele('$bassA $bassA', takt: 9, v: 0.6)
    ..spiele('$bassB $bassB', takt: 17, v: 0.62)
    // Er spielt ihn nicht. Darauf legt er großen Wert. Hier tut er es doch.
    ..spiele('G2:.5 Bb2:.5 D3:1 r:1 C#3:.5 D3:.5 | Eb3:.5 D3:.5 C3:1 r:2 | A2:.5 C3:.5 F#3:1 r:1 Eb3:.5 D3:.5 | Bb2:.5 A2:.5 G2:1 r:2 | G2:.5 Bb2:.5 D3:1 r:1 F3:.5 D3:.5 | Eb3:.5 C3:.5 G2:1 r:2 | D2:1 F#2:1 A2:1 C3:1 | G2:1 D2:1 G1:1 r:1 |', takt: 25, v: 0.66)
    ..spiele('$bassA ${bassA.substring(0, bassA.lastIndexOf('G1'))}G1:1 r:3 |', takt: 33, v: 0.58);
  const nein = 'r:.5 G3:.5 Bb3:.5 D4:.5 r:.5 D4:.5 C#4:.5 D4:.5 | Eb4:1 C4:.5 G3:.5 r:2 | r:.5 A3:.5 C4:.5 Eb4:.5 r:.5 Eb4:.5 D4:.5 C4:.5 | Bb3:1 A3:.5 G3:.5 r:2 |';
  const doch = 'r:.5 G3:.5 Bb3:.5 D4:.5 r:.5 G4:.5 F4:.5 D4:.5 | Eb4:1 C4:.5 G3:.5 r:2 | F#3:.5 A3:.5 C4:.5 A3:.5 Eb4:1 D4:1 | G3:1 r:3 |';
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -22, hall: 0.24, lage: 0.15, locker: 0.012)
    ..spiele('$nein $doch', v: 0.56)
    ..spiele('D4:1.5 Bb3:.5 F3:1 D4:1 | Eb4:1.5 Bb3:.5 G3:2 | C4:1.5 A3:.5 Eb3:1 C4:1 | D4:1 A3:1 F#3:1 r:1 | F4:1.5 D4:.5 Bb3:1 F4:1 | G4:1.5 Eb4:.5 Bb3:2 | A3:.5 C4:.5 Eb4:1 C4:.5 A3:.5 G3:1 | F#3:1 A3:1 D4:1 r:1 |', takt: 17, v: 0.58)
    ..spiele('r:4 | r:2 G3:.5 C4:.5 Eb4:1 | r:4 | r:2 D4:.5 Bb3:.5 G3:1 | r:4 | r:2 Eb4:.5 C4:.5 G3:1 | r:4 | r:2 D4:.5 r:.5 G3:1 |', takt: 25, v: 0.5)
    ..spiele('$nein ${doch.replaceAll('G3:1 r:3 |', 'G3:.5 r:.5 G2:1 r:2 |')}', takt: 33, v: 0.54);
  // Die Klarinette sieht den Zettel am Kasten und wundert sich.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24.5, hall: 0.32, lage: -0.3, locker: 0.014)
    ..spiele('r:4 | r:2 G4:.5 Eb5:.5 r:1 | r:4 | r:2 G4:.5 D5:.5 r:1 | r:4 | r:2 G4:.5 Eb5:.5 r:1 | r:4 | r:1 D5:.5 r:.5 G5:.5 r:1.5 |', takt: 9, v: 0.44)
    ..spiele('Bb4:2 D5:2 | Eb5:3 r:1 | C5:2 Eb5:2 | D5:3 r:1 | D5:2 F5:2 | G5:3 r:1 | Eb5:2 C5:2 | A4:2 r:2 |', takt: 17, v: 0.34)
    ..spiele('r:4 | r:2 G4:.5 Eb5:.5 r:1 | r:4 | r:2 G4:.5 D5:.5 r:1 | r:4 | r:2 G4:.5 Eb5:.5 r:1 | r:4 | r:1 D5:.5 r:.5 G5:.5 r:1.5 |', takt: 33, v: 0.42);
  p.stimme('fagott2', linie: LinienArt.fagott, pegel: -24.5, hall: 0.24, lage: 0.25, locker: 0.012).spiele('$nein $doch', takt: 9, um: 0, v: 0.5);
  p.stimme('zither', klang: zither, pegel: -27, hall: 0.24, lage: 0.35, locker: 0.008)
    ..begleite('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', const ['1:.35@.4 3:.35@.36'], takt: 9, v: 0.38)
    ..begleite('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', const ['1:.35@.4 3:.35@.36'], takt: 13, v: 0.38)
    ..begleite('F3+Bb3+D4 G3+Bb3+Eb4 A3+C4+Eb4 F#3+C4+D4', const ['1:.35@.42 3:.35@.38'], takt: 17, v: 0.4)
    ..begleite('F3+Bb3+D4 G3+Bb3+Eb4 A3+C4+Eb4 F#3+C4+D4', const ['1:.35@.42 3:.35@.38'], takt: 21, v: 0.4)
    ..begleite('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', const ['1:.35@.38 3:.35@.34'], takt: 33, v: 0.36)
    ..begleite('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', const ['1:.35@.38 3:.35@.34'], takt: 37, v: 0.36);
  p.stimme('besen', klang: besenTipp, pegel: -32, hall: 0.12, lage: 0.3, locker: 0.005)
    ..muster('..5...5.', takt: 5, anzahl: 20)
    ..muster('..5...5.', takt: 33, anzahl: 7);

  // --- Der Druck ---
  // Erst raschelt es nur. Dann hört man sie aus dem Kasten, dann ohne Kasten.
  final gans = p.stimme('gans', klang: gansinstrument, pegel: -25.5, hall: 0.18, lage: 0.05, locker: 0.02, stamm: 'spannung');
  for (final (takt, v) in const [(4, 0.3), (8, 0.36), (12, 0.4), (16, 0.44), (20, 0.6), (24, 0.7), (28, 0.6), (32, 0.75), (36, 0.4), (40, 0.8)]) {
    gans.spiele(takt % 8 == 0 ? 'r:2 G4:.4 r:.1 A4:.5 r:1 |' : 'r:2.5 G4:.5 r:1 |', takt: takt, v: v);
  }
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.8.7.', anzahl: 40, dauer: 0.5);
  p.stimme('uhr', klang: uhrtick, pegel: -32, hall: 0.2, lage: 0.4, locker: 0, stamm: 'spannung').muster('5.5.5.5.', anzahl: 40);
  p.stimme('streicher', klang: staccato, pegel: -25, hall: 0.2, lage: -0.2, locker: 0.004, stamm: 'spannung')
    ..zerlege('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', '01210121', v: 0.42, halten: 0.4)
    ..zerlege('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', '01210121', takt: 9, v: 0.44, halten: 0.4)
    ..zerlege('F3+Bb3+D4 G3+Bb3+Eb4 A3+C4+Eb4 F#3+C4+D4 F3+Bb3+D4 G3+Bb3+Eb4 A3+C4+Eb4 F#3+C4+D4', '0121012101210121', takt: 17, v: 0.46, halten: 0.5)
    ..zerlege('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', '01210121', takt: 25, v: 0.48, halten: 0.4)
    ..zerlege('G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4', '01210121', takt: 33, v: 0.48, halten: 0.4);
  p.stimme('zitter', klang: zitterstreicher, pegel: -27, hall: 0.34, lage: 0.25, stamm: 'spannung')
    ..spiele('Bb4+D5:4 | C5+Eb5:4 | C5+Eb5:4 | C#5+D5:4 | D5+F5:4 | Eb5+G5:4 | Eb5+A5:4 | D5+F#5:4 |', takt: 17, v: 0.4)
    ..spiele('D5+G5:4 | Eb5+G5:4 | D5+F#5:4 | D5+G5:4 | D5+Bb5:4 | Eb5+C6:4 | D5+F#5:4 | D5+G5:4 |', takt: 33, v: 0.42);
  return p;
}
