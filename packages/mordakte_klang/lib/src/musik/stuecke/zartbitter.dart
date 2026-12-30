import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Der Walzer, den der Schokoladenmeister beim Schaben summt, sechzehn Takte
/// in D-Dur. Im zwölften rutscht er nach g-Moll: Da wird er bitter.
const zartWalzer = 'F#4:2 E4:.5 F#4:.5 | A4:2.6 r:.4 | G4:2 F#4:.5 G4:.5 | B4:2.6 r:.4 | A4:1 C#5:1 E5:1 | G5:2 E5:1 | F#5:1 D5:1 A4:1 | F#4:2.4 r:.6 | '
    'F#4:2 E4:.5 F#4:.5 | A4:2 C5:1 | B4:2 D5:1 | Bb4:2.6 r:.4 | A4:1 D5:1 F#5:1 | E5:1 C#5:1 A4:1 | D5:2.6 r:.4 | r:3 |';
const zartHarmonie = 'F#3+A3+D4 F#3+A3+D4 G3+A3+C#4 G3+A3+C#4 G3+A3+E4 G3+C#4+E4 F#3+A3+D4 F#3+A3+D4 F#3+A3+D4 F#3+A3+C4 G3+B3+D4 G3+Bb3+D4 F#3+A3+D4 G3+A3+C#4 F#3+A3+D4 G3+A3+C#4';
/// Vor dem Mollteil biegt der letzte Takt nach Fis ab.
final zartHinaus = zartHarmonie.replaceFirst(RegExp(r'\S+$'), 'F#3+A#3+E4');
const zartBass = 'D3:1 r:2 | A2:1 r:2 | A2:1 r:2 | E2:1 r:2 | A2:1 r:2 | E2:1 r:2 | D3:1 r:2 | A2:1 r:2 | D3:1 r:2 | D2:1 r:2 | G2:1 r:2 | G2:1 r:2 | A2:1 r:2 | A2:1 r:2 | D3:1 r:2 |';

/// Dasselbe Haus nach Feierabend, in h-Moll: das Motiv aller Akten (H D Ais Fis).
const zartMoll = 'B4:1 D5:1 A#5:.9@.8 r:.1 | F#5:2.4 r:.6 | C#5:1 E5:1 G5:1 | F#5:2.4 r:.6 | A#4:1 C#5:1 G5:.9@.8 r:.1 | E5:2 C#5:1 | D5:1 C#5:1 B4:1 | F#4:2.4 r:.6 | '
    'G4:1 B4:1 E5:1 | G5:2.4 r:.6 | F#5:1 D5:1 B4:1 | F#4:2.4 r:.6 | C#5:1 F5:1 G#5:1 | B5:2 G#5:1 | A#5:1 F#5:1 C#5:1 | E5:1 C#5:1 A4:.8 r:.2 |';
const zartMollHarmonie = 'F#3+B3+D4 F#3+B3+D4 F#3+A#3+E4 F#3+A#3+E4 E3+A#3+C#4 E3+A#3+C#4 F#3+B3+D4 F#3+B3+D4 G3+B3+E4 G3+B3+E4 F#3+B3+D4 F#3+B3+D4 F3+B3+C#4 F3+B3+C#4 F#3+A#3+E4 G3+A3+C#4';
const zartMollBass = 'B2:1 r:2 | F#2:1 r:2 | F#2:1 r:2 | C#3:1 r:2 | F#2:1 r:2 | A#2:1 r:2 | B2:1 r:2 | B2:1 A2:1 G2:1 | E2:1 r:2 | B2:1 r:2 | B2:1 r:2 | F#2:1 r:2 | C#3:1 r:2 | G#2:1 r:2 | F#2:1 r:2 | A2:1 r:2 |';

/// Zartbitter 1908: „Vierhundert Nikoläuse“, D-Dur und h-Moll. Erst summt nur
/// jemand vor sich hin, dann kommt die Fabrik dazu: Spachtel auf Marmor, eine
/// Spieluhr, Streicher wie Sahne und in der Mitte das Laufband mit Fagott.
Partitur zartbitter() {
  final p = Partitur(tempo: 144, zaehler: 3, takte: 80, raum: Raum.saal, samen: 141, glanz: 1);

  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.08, locker: 0.005)
    ..spiele('$zartBass D3:1 C#3:1 A2:1 |', v: 0.5)
    ..spiele('$zartBass F#2:1 C#3:1 A#2:1 |', takt: 17, v: 0.68)
    ..spiele(zartMollBass, takt: 33, v: 0.68)
    ..spiele(
        'G2:1 D3:1 G2:1 | B2:1 r:2 | D3:1 A2:1 D3:1 | F#2:1 r:2 | A2:1 D3:1 A2:1 | C3:1 r:2 | G2:1 D3:1 B2:1 | G2:1 r:2 | '
        'C3:1 G2:1 C3:1 | E2:1 r:2 | G2:1 D3:1 G2:1 | B2:1 r:2 | E2:1 B2:1 E2:1 | A2:1 r:2 | A2:1 E2:1 A2:1 | A2:1 B2:1 C#3:1 |',
        takt: 49,
        v: 0.7)
    ..spiele('$zartBass D3:1 C#3:1 A2:1 |', takt: 65, v: 0.76);

  // Der Meister summt, ohne es zu merken.
  p.stimme('summen', linie: LinienArt.summen, pegel: -20.5, hall: 0.16, lage: -0.12, locker: 0.02)
    ..spiele(zartWalzer, um: -12, v: 0.6)
    ..spiele('r:3 | r:3 | r:3 | r:3 | A3:1 C#4:1 E4:1 | G4:2 E4:1 | F#4:1 D4:1 A3:1 | F#3:2.4 r:.6 |', takt: 65, v: 0.55);

  final schab = p.stimme('spachtel', klang: besenKreis, pegel: -31, hall: 0.12, lage: 0.35, locker: 0.012, kette: [() => Filter.hoch(1500)]);
  schab
    ..muster('5..4..', anzahl: 32, takteJeMuster: 2)
    ..muster('5..4..', takt: 65, anzahl: 16, takteJeMuster: 2);
  p.stimme('klick', klang: randschlag, pegel: -37, hall: 0.12, lage: 0.4, locker: 0.006, kette: [() => Filter.hoch(1800)]).muster('....4.', anzahl: 32, ton: 'A6');

  p.stimme('spieluhr', klang: spieluhr, pegel: -27, hall: 0.4, lage: 0.3, locker: 0.004)
    ..spiele('r:3 | D6:.5 F#6:.5 A6:1 r:1 | r:3 | C#6:.5 E6:.5 G6:1 r:1 | r:3 | r:1 E6:.5 C#6:.5 A5:1 | r:3 | A5:.5 D6:.5 F#6:1 r:1 | '
        'r:3 | F#5:.5 A5:.5 C6:1 r:1 | r:3 | D6:.5 Bb5:.5 G5:1 r:1 | r:3 | r:3 | A5:.5 D6:.5 F#6:.5 A6:1 r:.5 | r:3 |', v: 0.44)
    ..zerlege('D5+F#5+A5 D5+F#5+A5 C#5+E5+G5 C#5+E5+G5 C#5+E5+A5 C#5+E5+G5 D5+F#5+A5 D5+F#5+A5 D5+F#5+A5 C5+F#5+A5 B4+D5+G5 Bb4+D5+G5 A4+D5+F#5 A4+C#5+E5 D5+F#5+A5 C#5+E5+G5',
        '.12.21', takt: 65, v: 0.4);

  p.stimme('harfe', klang: harfe, pegel: -27, hall: 0.24, lage: -0.35, locker: 0.006)
    ..begleite(zartHarmonie, ['1:.9@.42 2:.9@.38'], takt: 1, v: 0.4)
    ..begleite(zartHinaus, ['1:.9@.5 2:.9@.44'], takt: 17)
    ..begleite(zartMollHarmonie, ['1:.9@.5 2:.9@.44'], takt: 33)
    ..begleite(zartHarmonie, ['1:.9@.54 2:.9@.48'], takt: 65);

  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.3, lage: -0.2, locker: 0.012)
    ..spiele(zartWalzer, takt: 17, v: 0.56)
    ..spiele('D5:3 | B4:2.6 r:.4 | E5:3 | C#5:2.6 r:.4 | E5:3 | A#4:2.6 r:.4 | B4:3 | D5:2.6 r:.4 | B4:3 | E5:2.6 r:.4 | D5:3 | B4:2.6 r:.4 | F5:3 | G#5:2.6 r:.4 | E5:3 | G5:2.6 r:.4 |',
        takt: 33, v: 0.42)
    ..spiele(zartWalzer.replaceAll('r:3 |', 'D5:1 E5:1 F#5:.8 r:.2 |'), takt: 65, um: 12, v: 0.52);

  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.26, lage: 0.15, locker: 0.01)
    ..spiele('r:3 | r:1 F#5:.5 D5:.5 A4:.7 r:.3 | r:3 | r:1 G5:.5 E5:.5 C#5:.7 r:.3 | r:3 | r:1 A4:.5 C#5:.5 E5:.7 r:.3 | r:3 | r:1 A4:.5 D5:.5 F#5:.7 r:.3 | '
        'r:3 | r:1 F#5:.5 A5:.5 C6:.7 r:.3 | r:3 | r:1 D5:.5 G5:.5 Bb5:.7 r:.3 | r:3 | r:3 | r:1 A5:.5 F#5:.5 D5:.7 r:.3 | r:1 C#5:.5 B4:.5 A#4:.7 r:.3 |', takt: 17, v: 0.46)
    ..spiele(zartMoll, takt: 33, v: 0.6)
    ..spiele('A4:3 | D5:2.6 r:.4 | E5:3 | C#5:2.6 r:.4 | C#5:3 | E5:2.6 r:.4 | D5:3 | A4:2.6 r:.4 | A4:3 | F#4:2.6 r:.4 | G4:3 | D5:2.6 r:.4 | D5:3 | C#5:2.6 r:.4 | F#4:2.6 r:.4 | r:3 |', takt: 65, v: 0.44);

  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.34, lage: 0.05, locker: 0.02)
    ..begleite(zartHinaus, ['0:2.9'], takt: 17, v: 0.4)
    ..begleite(zartMollHarmonie, ['0:2.9'], takt: 33, v: 0.46)
    ..begleite(zartHarmonie, ['0:2.9'], takt: 65, v: 0.52);

  // Das Laufband: Zupfer im Gleichschritt, ein Fagott grunzt dazwischen, und die Rechenmaschine zählt mit.
  const band = 'G3+B3+D4 G3+B3+D4 F#3+A3+C4 F#3+A3+C4 F#3+A3+C4 F#3+A3+C4 G3+B3+D4 G3+B3+D4 G3+C4+E4 G3+C4+E4 G3+B3+D4 G3+B3+D4 G#3+B3+E4 G3+A3+C#4 G3+A3+E4 G3+A3+C#4';
  p.stimme('band', klang: pizzicato, pegel: -25, hall: 0.18, lage: 0.2, locker: 0.004).zerlege(band, '021212', takt: 49, v: 0.5);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23, hall: 0.18, lage: -0.25, locker: 0.008).spiele(
      'G3:.4@.7 r:.1 B3:.4 r:.1 D4:.6 r:.4 r:1 | G3:.4 r:.1 B3:.4 r:.1 E4:.6 r:.4 D4:.6 r:.4 | C4:.4 r:.1 A3:.4 r:.1 F#3:.6 r:.4 r:1 | A3:.4 r:.1 C4:.4 r:.1 D4:.6 r:.4 F#3:.6 r:.4 | '
          'A3:.4 r:.1 C4:.4 r:.1 F#4:.6 r:.4 r:1 | E4:.4 r:.1 D4:.4 r:.1 C4:.6 r:.4 A3:.6 r:.4 | B3:.4 r:.1 D4:.4 r:.1 G3:.6 r:1.4 | r:1 G2:.5@.8 r:1.5 | '
          'C4:.4 r:.1 E4:.4 r:.1 G4:.6 r:.4 r:1 | E4:.4 r:.1 C4:.4 r:.1 G3:.6 r:.4 E3:.6 r:.4 | D4:.4 r:.1 B3:.4 r:.1 G3:.6 r:.4 r:1 | B3:.4 r:.1 D4:.4 r:.1 G4:.6 r:.4 D4:.6 r:.4 | '
          'E4:.4 r:.1 G#3:.4 r:.1 B3:.6 r:.4 r:1 | A3:.4 r:.1 C#4:.4 r:.1 E4:.6 r:.4 G3:.6 r:.4 | A3:1.6 r:1.4 | r:1 A2:.5@.8 r:1.5 |',
      takt: 49,
      v: 0.6);
  p.stimme('rechner', klang: xylophon, pegel: -29.5, hall: 0.2, lage: 0.42, locker: 0.004).spiele(
      'r:3 | r:2 G5:.25 B5:.25 D6:.5 | r:3 | r:2 F#5:.25 A5:.25 C6:.5 | r:3 | r:2 C6:.25 A5:.25 F#5:.5 | r:3 | r:1.5 D6:.25 B5:.25 G5:.5 r:.5 | '
          'r:3 | r:2 E5:.25 G5:.25 C6:.5 | r:3 | r:2 G5:.25 B5:.25 D6:.5 | r:3 | r:2 E5:.25 A5:.25 C#6:.5 | r:3 | r:1.5 A5:.25 B5:.25 C#6:.5 r:.5 |',
      takt: 49,
      v: 0.5);
  p.stimme('klingel', klang: zeilenende, pegel: -33, hall: 0.35, lage: 0.45, locker: 0).spiele('r:2.5 A5:.5@.6 | r:24 | r:2.5 A5:.5@.6 |', takt: 56);
  p.stimme('rolle', klang: randschlag, pegel: -35, hall: 0.1, lage: -0.4, locker: 0.004, kette: [() => Filter.hoch(900)]).muster('5.3.3. 5.3.43', takt: 49, anzahl: 16, ton: 'E6', takteJeMuster: 2);

  // Sahne obendrauf: Besen, ein leises Becken und am Ende die kleine Glocke am großen Kessel.
  for (final (takt, zahl) in const [(17, 32), (65, 16)]) {
    p.stimme('besen$takt', klang: besenTipp, pegel: -35, hall: 0.12, lage: -0.1, locker: 0.004).muster('..5.4.', takt: takt, anzahl: zahl);
    p.stimme('trommel$takt', klang: grossetrommel, pegel: -33, hall: 0.1).muster('6.....', takt: takt, anzahl: zahl);
  }
  p.stimme('kessel', klang: glockeRohr, pegel: -29, hall: 0.4, lage: 0.1).spiele('D5:3@.7 |', takt: 65);

  // --- Spannung: Der Druck steigt -------------------------------------------------------
  final zitter = p.stimme('zittern', klang: zitterstreicher, stamm: 'spannung', pegel: -28.5, hall: 0.28, lage: -0.45);
  const hoch = 'A5:3 | A5:3 | A5:3 | G5:3 | A5:3 | G5:3 | F#5:3 | F#5:3 | A5:3 | C6:3 | B5:3 | Bb5:3 | A5:3 | G5:3 | F#5:3 | E5:3 |';
  zitter
    ..spiele(hoch, takt: 17, v: 0.38)
    ..spiele('F#5:3 | F#5:3 | F#5:3 | E5:3 | E5:3 | G5:3 | F#5:3 | F#5:3 | G5:3 | G5:3 | F#5:3 | F#5:3 | F5:3 | F5:3 | E5:3 | G5:3 |', takt: 33, v: 0.48)
    ..spiele(hoch, takt: 65, v: 0.54);
  p.stimme('zupfer', klang: pizzicato, stamm: 'spannung', pegel: -25.5, hall: 0.2, lage: 0.3, locker: 0.004)
    ..zerlege(zartHarmonie, '0.1.2.', v: 0.42)
    ..zerlege(zartHinaus, '012012', takt: 17, v: 0.46)
    ..zerlege(zartMollHarmonie, '012120', takt: 33, v: 0.52)
    ..zerlege(zartHarmonie, '012345', takt: 65, v: 0.56);
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -25, hall: 0.28, lage: 0.1, locker: 0.015)
    ..spiele('D3:3 | F#3:3 | E3:3 | G3:3 | C#3:3 | E3:3 | F#3:3 | D3:2.6 r:.4 | D3:3 | C3:3 | B2:3 | Bb2:3 | A2:3 | C#3:3 | D3:3 | A#2:2.6 r:.4 |', takt: 17, v: 0.48)
    ..spiele('B2:3 | D3:3 | C#3:3 | A#2:3 | C#3:3 | E3:3 | D3:3 | B2:2.6 r:.4 | E3:3 | G3:3 | F#3:3 | D3:3 | B2:3 | F3:3 | E3:3 | C#3:2.6 r:.4 |', takt: 33, v: 0.54)
    ..spiele('B2:3 | D3:3 | C3:3 | A2:3 | F#2:3 | A2:3 | B2:3 | G2:2.6 r:.4 | E3:3 | C3:3 | D3:3 | B2:3 | G#2:3 | A2:3 | E3:3 | C#3:2.6 r:.4 |', takt: 49, v: 0.5)
    ..spiele('D3:3 | F#3:3 | E3:3 | G3:3 | C#3:3 | E3:3 | F#3:3 | D3:2.6 r:.4 | D3:3 | C3:3 | B2:3 | Bb2:3 | A2:3 | C#3:3 | D3:3 | A2:2.6 r:.4 |', takt: 65, v: 0.6);
  // Der Zeiger am Druckmesser tickt sich nach oben.
  p.stimme('zeiger', klang: uhrtick, stamm: 'spannung', pegel: -33, hall: 0.14, lage: 0.4, locker: 0, streuung: 0.02)
    ..muster('5...4.', takt: 33, anzahl: 16)
    ..muster('5.4.4.', takt: 49, anzahl: 16)
    ..muster('545454', takt: 65, anzahl: 16);
  p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -28.5, hall: 0.25, lage: 0.2)
    ..muster('6..... ....34', takt: 33, anzahl: 14, ton: 'F#2', takteJeMuster: 2)
    ..muster('6...4.', takt: 47, ton: 'F#2')
    ..muster('556677', takt: 48, ton: 'A2')
    ..muster('6.....', takt: 65, anzahl: 14, ton: 'D3')
    ..muster('6...4. 556677', takt: 79, anzahl: 2, ton: 'A2', takteJeMuster: 2);
  p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -37, hall: 0.2)
    ..spiele('A4:6@.6 |', takt: 31)
    ..spiele('A4:6@.7 |', takt: 63);
  return p;
}
