import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Mord im Abendfrieden: „Ruheprobe“ in a-Moll. Ein Walzer für Klarinette,
/// Geige und Akkordeon auf dem Sommerfest der Kleingärtner, das Motiv (A C Gis
/// E) mit einem Augenzwinkern. In Takt 45 schweigen alle nach Vorschrift, nur
/// die Stricknadeln klappern weiter, bis die Glocke läutet.
Partitur abendfrieden() {
  final p = Partitur(tempo: 152, zaehler: 3, takte: 64, raum: Raum.saal, samen: 101, glanz: 1);

  const am = 'A3+C4+E4', e7 = 'G#3+B3+D4', dm = 'A3+D4+F4', h7 = 'A3+D#4+F#4', c = 'G3+C4+E4', g7 = 'G3+B3+F4', f = 'A3+C4+F4', f7 = 'A3+Eb4+F4';
  const strophe = '$am $am $e7 $e7 $e7 $e7 $am $am $dm $dm $am $am $h7 $h7 $e7 $e7';
  const mitte = '$c $c $g7 $g7 $c $c $f $f $dm $dm $e7 $e7';
  const schluss = '$am $am $e7 $e7 $e7 $e7 $am $am $dm $dm $am $am $f7 $f7 $e7 $e7';

  final bass = p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.07, locker: 0.005);
  const b1 = 'A2:1 r:2 | E2:1 r:2 | E2:1 r:2 | B2:1 r:2 | G#2:1 r:2 | E2:1 r:2 | A2:1 r:2 | A2:1 B2:1 C3:1 | '
      'D3:1 r:2 | A2:1 r:2 | A2:1 r:2 | E2:1 r:2 | B2:1 r:2 | F#2:1 r:2 | E2:1 r:2 |';
  bass.spiele('$b1 E2:1 F#2:1 G#2:1 |', v: 0.66);
  bass.spiele('$b1 E2:1 r:1 B2:1 |', takt: 17, v: 0.72);
  bass.spiele('C3:1 r:2 | G2:1 r:2 | G2:1 r:2 | D3:1 r:2 | C3:1 r:2 | E2:1 r:2 | F2:1 r:2 | C3:1 r:2 | D3:1 r:2 | A2:1 r:2 | E2:1 r:2 | G#2:1 r:2 |', takt: 33, v: 0.62);
  bass.spiele(
      'A2:1 r:2 | E2:1 r:2 | E2:1 r:2 | B2:1 r:2 | G#2:1 r:2 | E2:1 r:2 | A2:1 r:2 | A2:1 B2:1 C3:1 | D3:1 r:2 | A2:1 r:2 | A2:1 r:2 | E2:1 r:2 | '
      'F2:1 r:2 | C3:1 r:2 | E2:1 r:2 | E2:1 F#2:1 G#2:1 |',
      takt: 49,
      v: 0.78);

  final git = p.stimme('gitarre', klang: schlaggitarre, pegel: -26.5, hall: 0.1, lage: -0.35, locker: 0.004);
  git.begleite(strophe, ['1:.4@.5 2:.4@.44'], v: 0.5);
  git.begleite(strophe, ['1:.4@.56 2:.4@.5'], takt: 17);
  git.begleite(mitte, ['1:.6@.42 2:.6@.38'], takt: 33);
  git.begleite(schluss, ['1:.4@.62 2:.4@.56'], takt: 49);

  final kla = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.26, lage: 0.15, locker: 0.008);
  kla.spiele(
      'A4:.7 r:.3 C5:.7 r:.3 G#5:.9@.85 r:.1 | E5:1.4 r:1.6 | B4:.5 C5:.5 D5:.7 r:.3 F5:.9@.8 r:.1 | E5:1 B4:.5 r:1.5 | '
      'G#4:.7 r:.3 B4:.7 r:.3 F5:.9@.8 r:.1 | D5:1.4 r:.6 D5:.5 C5:.5 | C5:.7 r:.3 B4:.5 A4:.5 E4:.7 r:.3 | A4:.8 r:2.2 | '
      'D5:.7 r:.3 F5:.7 r:.3 C#6:.9@.85 r:.1 | A5:1.4 r:1.6 | C5:.5 D5:.5 E5:.7 r:.3 C5:.7 r:.3 | A4:1.2 r:1.8 | '
      'D#5:.7 r:.3 F#5:.7 r:.3 A5:.9 r:.1 | F#5:.7 r:.3 D#5:.7 r:.3 B4:.7 r:.3 | E5:.7 r:.3 D5:.7 r:.3 B4:.7 r:.3 | G#4:.6 r:2.4 |',
      v: 0.62);
  // Im zweiten Durchgang führt die Geige, die Klarinette kommentiert.
  kla.spiele(
      'r:3 | r:1 C5:.5 B4:.5 A4:.6 r:.4 | r:3 | r:1 D5:.5 C5:.5 B4:.6 r:.4 | r:3 | r:1 F5:.5 E5:.5 D5:.6 r:.4 | r:3 | r:1 E4:.5 A4:.5 C5:.6 r:.4 | '
      'r:3 | r:1 A4:.5 D5:.5 F5:.6 r:.4 | r:3 | r:1 C5:.5 B4:.5 A4:.6 r:.4 | r:3 | r:1 B4:.5 D#5:.5 F#5:.6 r:.4 | r:3 | r:1 B4:.4@.7 r:.1 B4:.4@.6 r:.1 E4:.6@.7 r:.4 |',
      takt: 17,
      v: 0.5);
  // Ein Hickser mitten in der Ruheprobe.
  kla.spiele('r:3 | r:1.5 C6:.2@.35 r:1.3 |', takt: 45);
  kla.spiele(
      'A4:.7 r:.3 C5:.7 r:.3 G#5:.9@.9 r:.1 | E5:1 F5:.5 E5:.5 D#5:.5 E5:.5 | B4:.5 C5:.5 D5:.7 r:.3 F5:.9@.85 r:.1 | E5:1 B4:.5 r:1.5 | '
      'G#4:.7 r:.3 B4:.7 r:.3 F5:.9@.85 r:.1 | D5:1 E5:.5 D5:.5 C5:.5 B4:.5 | C5:.7 r:.3 B4:.5 A4:.5 E4:.7 r:.3 | A4:.8 r:2.2 | '
      'D5:.7 r:.3 F5:.7 r:.3 C#6:.9@.9 r:.1 | A5:1 Bb5:.5 A5:.5 G#5:.5 A5:.5 | C5:.5 D5:.5 E5:.7 r:.3 C5:.7 r:.3 | A4:1.2 r:1.8 | '
      'A5:.7 r:.3 F5:.7 r:.3 Eb5:.9 r:.1 | C5:.7 r:.3 A4:.7 r:.3 F4:.7 r:.3 | E4:.7 r:.3 G#4:.7 r:.3 B4:.7 r:.3 | D5:.5@.7 r:.5 G#5:.5@.8 r:1.5 |',
      takt: 49,
      v: 0.68);

  final gei = p.stimme('geige', linie: LinienArt.geige, pegel: -24, hall: 0.32, lage: -0.2, locker: 0.012);
  gei.spiele(
      'A5:1 C6:1 G#6:.9@.75 r:.1 | E6:2.4 r:.6 | D6:.5 C6:.5 B5:1 F6:1 | E6:2.4 r:.6 | D6:.5 F6:.5 E6:.5 D6:.5 B5:.5 G#5:.5 | B5:2.4 r:.6 | C6:1 B5:1 A5:1 | E5:2.4 r:.6 | '
      'F5:1 A5:1 C#6:1@.75 | D6:2.4 r:.6 | C6:.5 D6:.5 C6:1 A5:1 | E5:2.4 r:.6 | F#5:1 A5:1 D#6:1 | F#6:1 D#6:1 A5:1 | G#5:1 B5:1 D6:1 | E6:1.6 r:1.4 |',
      takt: 17,
      v: 0.58);
  gei.spiele(
      'E5:2 G5:1 | C6:2.5 r:.5 | B5:2 A5:1 | F5:2.5 r:.5 | E5:2 G5:1 | E6:2.5 r:.5 | D6:1 C6:1 A5:1 | F5:2.6 r:.4 | D6:2 C6:1 | A5:2 F5:1 | E5:2 D5:1 | B4:1.6@.4 r:1.4 |',
      takt: 33,
      v: 0.55);
  gei.spiele(
      'E5:3 | C6:2.6 r:.4 | G#5:3 | B5:2.6 r:.4 | D5:3 | B5:2.6 r:.4 | E5:3 | C6:1 B5:1 A5:.8 r:.2 | F5:3 | D6:2.6 r:.4 | E5:3 | C6:2.6 r:.4 | F6:1 Eb6:1 C6:1 | A5:1 F5:1 Eb5:1 | D5:1 E5:1 G#5:1 | B5:1.4@.7 r:1.6 |',
      takt: 49,
      v: 0.5);

  final akk = p.stimme('akkordeon', klang: akkordeon, pegel: -28.5, hall: 0.2, lage: 0.35, locker: 0.012);
  akk.begleite(strophe, ['0:2.7'], takt: 17, v: 0.42);
  akk.begleite(mitte, ['0:2.8'], takt: 33, v: 0.36);
  akk.begleite(schluss, ['0:.8@.5 1:.5@.4 2:.5@.36'], takt: 49);

  final cel = p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.4, lage: 0.4, locker: 0.004);
  cel.zerlege('C5+E5+G5 C5+E5+G5 B4+D5+F5 B4+D5+F5 C5+E5+G5 C5+E5+G5 A4+C5+F5 A4+C5+F5 A4+D5+F5 A4+D5+F5 G#4+B4+D5 G#4+B4+D5', '.12345', takt: 33, v: 0.42);

  // Stricknadeln, Besen und ein leises Becken.
  final nadeln = p.stimme('nadeln', klang: randschlag, pegel: -36, hall: 0.1, lage: 0.5, locker: 0.006, kette: [() => Filter.hoch(1400)]);
  nadeln.muster('5.3.4. 5.324.', anzahl: 64, ton: 'A6', takteJeMuster: 2);
  for (final (takt, zahl) in const [(9, 36), (49, 16)]) {
    p.stimme('besen$takt', klang: besenTipp, pegel: -34, hall: 0.1, lage: -0.1, locker: 0.004).muster('..5.4. ..5.43', takt: takt, anzahl: zahl, takteJeMuster: 2);
    p.stimme('ride$takt', klang: ride, pegel: -37, hall: 0.12, lage: 0.3, locker: 0.004).muster('6.....', takt: takt, anzahl: zahl);
    p.stimme('kick$takt', klang: grossetrommel, pegel: -32, hall: 0.08).muster('6..', takt: takt, anzahl: zahl);
  }
  // Der Vorsitzende läutet, die Ruheprobe ist vorbei.
  final glocke = p.stimme('glocke', klang: spieluhr, pegel: -27, hall: 0.45, lage: 0.1);
  glocke.spiele('E6:1@.8 E6:1@.6 E6:1@.75 |', takt: 48);

  // --- Spannung: Bienen, Zupfer, tiefe Streicher, Herzschlag ---------------------------
  final bienen = p.stimme('bienen', klang: zitterstreicher, stamm: 'spannung', pegel: -28, hall: 0.28, lage: -0.45);
  const summen = 'E5:1 F5:1 E5:1 | D#5:1 E5:2 | F5:1 E5:1 F5:1 | E5:3 | D5:1 E5:1 F5:1 | E5:3 | E5:1 D#5:1 E5:1 | C5:3 | F5:1 E5:1 F5:1 | A5:3 | E5:1 D#5:1 E5:1 | C5:3 |';
  bienen.spiele('$summen D#5:1 E5:1 D#5:1 | F#5:3 | E5:1 F5:1 E5:1 | D5:3 |', v: 0.4);
  bienen.spiele('$summen D#5:1 E5:1 D#5:1 | F#5:3 | E5:1 F5:1 E5:1 | D5:3 |', takt: 17, v: 0.46);
  bienen.spiele('$summen Eb5:1 F5:1 Eb5:1 | C5:3 | D5:1 E5:1 F5:1 | E5:3 |', takt: 49, v: 0.6);

  final piz = p.stimme('pizzicato', klang: pizzicato, stamm: 'spannung', pegel: -25, hall: 0.22, lage: 0.25, locker: 0.004);
  piz.zerlege('$am $am $e7 $e7 $e7 $e7 $am $am $dm $dm $am $am $h7 $h7 $e7 $e7', '0.1.2.', v: 0.44);
  piz.zerlege('$am $am $e7 $e7 $e7 $e7 $am $am $dm $dm $am $am $h7 $h7 $e7 $e7', '012012', takt: 17, v: 0.48);
  piz.zerlege(mitte, '0.1.2.', takt: 33, v: 0.42);
  piz.zerlege(schluss, '012345', takt: 49, v: 0.58);

  final cello = p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -25.5, hall: 0.28, lage: 0.1, locker: 0.015);
  cello.spiele('A2:3 | C3:3 | B2:3 | G#2:3 | B2:3 | D3:3 | C3:3 | A2:2.6 r:.4 | D3:3 | F3:3 | E3:3 | C3:3 | B2:3 | A2:3 | G#2:3 | E2:2.6 r:.4 |', takt: 17, v: 0.5);
  cello.spiele('E3:3 | C3:3 | D3:3 | B2:3 | C3:3 | G2:3 | A2:3 | C3:3 | D3:3 | F3:3 | E3:3 | D3:2.6 r:.4 | A2:12@.3 |', takt: 33, v: 0.45);
  cello.spiele('A2:3 | C3:3 | B2:3 | G#2:3 | B2:3 | D3:3 | C3:3 | A2:2.6 r:.4 | D3:3 | F3:3 | E3:3 | C3:3 | Eb3:3 | F3:3 | E3:3 | D3:2.6 r:.4 |', takt: 49, v: 0.62);

  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -30, hall: 0.05).muster('6..', takt: 45, anzahl: 4);
  final pau = p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -28.5, hall: 0.25, lage: 0.2);
  pau.muster('6..... ....34', takt: 17, anzahl: 16, ton: 'A2', takteJeMuster: 2);
  pau.muster('6.....', takt: 49, anzahl: 12, ton: 'A2');
  pau.muster('6.....', takt: 61, anzahl: 2, ton: 'F2');
  pau.muster('6...4. 556677', takt: 63, anzahl: 2, ton: 'E2', takteJeMuster: 2);
  final wir = p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -37, hall: 0.2);
  wir.spiele('A4:3@.6 |', takt: 32);
  wir.spiele('A4:6@.75 |', takt: 63);
  return p;
}
