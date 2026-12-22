import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Das rote Siegel: „Tal des Mondes“ in b-Moll. Oud und Rahmentrommel am
/// Lagerfeuer, das Motiv (B Des A F) über der harmonischen Leiter mit ihrer
/// weiten Stufe Ges–A. In der Mitte ziehen Hörner und Streicher das
/// Abenteuer auf, dann bleibt wieder nur die Nacht.
Partitur siegel() {
  final p = Partitur(tempo: 100, zaehler: 4, takte: 32, raum: Raum.saal, samen: 127, glanz: 1);

  const b = 'F3+Bb3+Db4', f7 = 'F3+A3+Eb4', ges = 'Gb3+Bb3+Db4', es = 'Gb3+Bb3+Eb4', des = 'F3+Ab3+Db4', as = 'Eb3+Ab3+C4', f = 'F3+A3+C4';

  final bass = p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.08, locker: 0.006);
  bass.spiele('Bb1:3 r:1 | r:4 | F2:3 r:1 | r:4 | Bb1:3 r:1 | Gb2:3 r:1 | Eb2:3 r:1 | F2:2 C2:1 A1:1 |', v: 0.58);
  bass.spiele(
      'Bb1:1.5 F2:.5 Bb2:1 F2:1 | Bb1:1.5 F2:.5 Bb2:1 F2:1 | F2:1.5 C2:.5 F2:1 A2:1 | F2:1.5 C2:.5 F2:1 A1:1 | '
      'Bb1:1.5 F2:.5 Bb2:1 F2:1 | Gb2:1.5 Db2:.5 Gb2:1 Db2:1 | Eb2:1.5 Bb1:.5 Eb2:1 Gb2:1 | F2:1.5 C2:.5 F2:1 A1:1 |',
      takt: 9,
      v: 0.66);
  bass.spiele(
      'Bb1:1 Bb1:.5 Bb1:.5 Bb1:1 F2:1 | Gb2:1 Gb2:.5 Gb2:.5 Gb2:1 Db2:1 | Db2:1 Db2:.5 Db2:.5 Db2:1 Ab2:1 | Ab2:1 Ab2:.5 Ab2:.5 Ab2:1 C2:1 | '
      'Bb1:1 Bb1:.5 Bb1:.5 Bb1:1 F2:1 | Gb2:1 Gb2:.5 Gb2:.5 Gb2:1 Db2:1 | Eb2:1 Eb2:.5 Eb2:.5 Eb2:1 Gb2:1 | F2:1 F2:.5 F2:.5 F2:.5 C2:.5 A1:1 |',
      takt: 17,
      v: 0.78);
  bass.spiele(
      'Bb1:1.5 F2:.5 Bb2:1 F2:1 | Bb1:1.5 F2:.5 Bb2:1 F2:1 | F2:1.5 C2:.5 F2:1 A2:1 | F2:1.5 C2:.5 F2:1 A1:1 | Gb2:2.5 r:1.5 | Eb2:2.5 r:1.5 | F2:2.5 r:1.5 | F2:1.5 r:2.5 |',
      takt: 25,
      v: 0.62);

  // Oud: erst allein mit ihrem Bordun, dann Begleitung, am Ende im Gespräch.
  final oudL = p.stimme('oud', klang: oud, pegel: -20.5, hall: 0.2, lage: -0.22, locker: 0.01);
  oudL.spiele(
      'Bb3:1.5 Db4:.5 A4:1.5@.86 F4:.5 | Gb4:.5 F4:.5 Eb4:.5 F4:.5 Db4:1.5 r:.5 | A3:1 C4:.5 Eb4:.5 Gb4:1.5@.82 F4:.5 | Eb4:.5 Db4:.25 C4:.25 Db4:.5 C4:.5 A3:1.5 r:.5 | '
      'Bb3:1.5 Db4:.5 A4:1.5@.86 F4:.5 | Bb4:.75 A4:.25 Bb4:.5 Gb4:.5 Db4:1.5 r:.5 | Eb4:.5 F4:.5 Gb4:.5 Bb4:.5 A4:.5 Gb4:.5 F4:.5 Eb4:.5 | F4:.5 Eb4:.5 Db4:.5 C4:.5 A3:.5 C4:.5 F3:1 |',
      v: 0.7);
  oudL.zerlege('$b $b $f7 $f7 $b $ges $es $f7', '0.12.121', takt: 9, v: 0.5);
  oudL.spiele(
      'Bb3:.25 r:.25 Bb3:.25 Bb3:.25 Db4:.5 Bb3:.5 F4:.5 Db4:.5 Bb3:.5 F3:.5 | Bb3:.25 r:.25 Bb3:.25 Bb3:.25 Db4:.5 Bb3:.5 Gb4:.5 Db4:.5 Bb3:.5 Gb3:.5 | '
      'Ab3:.25 r:.25 Ab3:.25 Ab3:.25 Db4:.5 Ab3:.5 F4:.5 Db4:.5 Ab3:.5 F3:.5 | Ab3:.25 r:.25 Ab3:.25 Ab3:.25 C4:.5 Ab3:.5 Eb4:.5 C4:.5 Ab3:.5 Eb3:.5 | '
      'Bb3:.25 r:.25 Bb3:.25 Bb3:.25 Db4:.5 Bb3:.5 F4:.5 Db4:.5 Bb3:.5 F3:.5 | Bb3:.25 r:.25 Bb3:.25 Bb3:.25 Db4:.5 Bb3:.5 Gb4:.5 Db4:.5 Bb3:.5 Gb3:.5 | '
      'Bb3:.25 r:.25 Bb3:.25 Bb3:.25 Eb4:.5 Bb3:.5 Gb4:.5 Eb4:.5 Bb3:.5 Gb3:.5 | A3:.25 r:.25 A3:.25 A3:.25 C4:.5 A3:.5 F4:.5 Eb4:.5 C4:.5 A3:.5 |',
      takt: 17,
      v: 0.52);
  oudL.spiele(
      'Bb3:1.5 Db4:.5 A4:1.5@.86 F4:.5 | r:2 Db4:.25 C4:.25 Bb3:.5 F3:1 | A3:1 C4:.5 Eb4:.5 Gb4:1.5@.82 F4:.5 | r:2 Eb4:.25 Db4:.25 C4:.5 A3:1 | '
      'Bb4:.75 A4:.25 Bb4:.5 Gb4:.5 Db4:2 | Bb4:.5 Gb4:.5 F4:.5 Eb4:.5 Gb4:2 | F4:.75 Gb4:.25 F4:.5 Eb4:.5 C4:1 A3:1 | F3:.5@.5 A3:.5@.55 C4:.5@.6 Eb4:.5@.7 Gb4:.5@.75 F4:.5@.66 Eb4:.5@.58 C4:.5@.5 |',
      takt: 25,
      v: 0.68);
  final bordun = p.stimme('bordun', klang: oud, pegel: -26, hall: 0.2, lage: -0.1, locker: 0.008);
  bordun.spiele('Bb2:2 r:1 F2:1 | Bb2:2 r:1 F2:1 | F2:2 r:1 C3:1 | F2:2 r:1 C3:1 | Bb2:2 r:1 F2:1 | Gb2:2 r:1 Db3:1 | Eb2:2 r:1 Bb2:1 | F2:2 C3:1 F2:1 |', v: 0.55);
  bordun.spiele('Bb2:2 r:1 F2:1 | Bb2:2 r:1 F2:1 | F2:2 r:1 C3:1 | F2:2 r:1 C3:1 | Gb2:2 r:1 Db3:1 | Eb2:2 r:1 Bb2:1 | F2:2 r:1 C3:1 | F2:4 |', takt: 25, v: 0.5);

  // Rohrflöte aus dem Zelt der Arbeiter.
  final fl = p.stimme('floete', linie: LinienArt.altflote, pegel: -22, hall: 0.4, lage: 0.22, locker: 0.014);
  fl.spiele(
      'Bb4:1 Db5:1 A5:1.8@.8 r:.2 | F5:3 r:1 | Gb5:.5 F5:.5 Eb5:.5 Db5:.5 C5:1 A4:1 | C5:2.6 r:1.4 | Bb4:1 Db5:1 A5:1.8@.84 r:.2 | Bb5:2 F5:1 Db5:1 | Gb5:1 F5:.5 Eb5:.5 Gb5:1 Bb5:1 | A5:1.5 Gb5:.5 F5:1.4 r:.6 |',
      takt: 9,
      v: 0.6);
  fl.spiele('r:4 | F5:.5 Gb5:.25 F5:.25 Eb5:.5 F5:.7 r:1.8 | r:4 | C5:.5 Db5:.25 C5:.25 A4:.5 C5:.7 r:1.8 | r:2 Db5:.5 F5:.5 Bb5:1 | Gb5:2.6 r:1.4 | r:2 A4:.5 C5:.5 Eb5:.9 r:.1 | F5:2.4@.4 r:1.6 |', takt: 25, v: 0.54);

  // Aufbruch: Hörner über Streichern.
  final horn = p.stimme('hoerner', klang: blech, pegel: -23.5, hall: 0.4, lage: 0.12, locker: 0.01, kette: [() => Filter.tief(2300), () => Filter.glocke(480, 2.5, q: 0.9)]);
  horn.spiele(
      'F3:1 Bb3:2 C4:.5 Db4:.5 | Bb3:2 Gb3:1 Bb3:1 | Ab3:1 Db4:2 Eb4:.5 F4:.5 | Eb4:2.8 r:1.2 | F3:1 Bb3:2 Db4:1 | Gb4:2@.8 F4:1 Db4:1 | Eb4:1.5 Db4:.5 Bb3:1 Gb3:1 | A3:1 C4:1 F4:1.6 r:.4 |',
      takt: 17,
      v: 0.66);
  final str = p.stimme('streicher', klang: streicher, pegel: -26, hall: 0.34, lage: -0.05);
  str.spiele(
      'Bb3+F4+Db5:4 | Bb3+Gb4+Db5:4 | Ab3+F4+Db5:4 | Ab3+Eb4+C5:4 | Bb3+F4+Db5:4 | Bb3+Db4+Bb4:4 | Bb3+Gb4+Eb5:4 | A3+F4+C5:2.6 r:1.4 |',
      takt: 17,
      v: 0.56);
  final weit = p.stimme('geige', linie: LinienArt.geige, pegel: -25.5, hall: 0.42, lage: -0.3, locker: 0.014);
  weit.spiele('F5:4 | Gb5:3 F5:1 | F5:3 Eb5:1 | C5:2 Eb5:2 | F5:2 Bb5:2 | Db6:3 Bb5:1 | Gb5:2 Bb5:2 | A5:2.6 r:1.4 |', takt: 17, v: 0.52);
  p.stimme('nacht', klang: gedaempfteStreicher, pegel: -31, hall: 0.4).spiele('Bb2+F3:8 | F2+C3:8 | Bb2+F3:4 | Gb2+Db3:4 | Eb3+Bb3:4 | F2+C3:4 |', v: 0.4);

  // Rahmentrommel im Maqsum: Dum Tek, Tek Dum, Tek.
  final dum = p.stimme('dum', klang: trommelDum, pegel: -26, hall: 0.16, lage: 0.05, locker: 0.005);
  final tek = p.stimme('tek', klang: trommelTek, pegel: -31, hall: 0.2, lage: 0.2, locker: 0.005);
  final sch = p.stimme('schellen', klang: schellen, pegel: -37, hall: 0.16, lage: 0.38, locker: 0.006);
  dum.muster('5.......5....... 5...............', takt: 5, anzahl: 4, takteJeMuster: 2);
  tek.muster('......3.....3... ..3...3.....3.23', takt: 5, anzahl: 4, takteJeMuster: 2);
  for (final (takt, zahl, staerker) in const [(9, 8, false), (17, 8, true), (25, 4, false)]) {
    dum.muster(staerker ? '8.....4.8...4...' : '7.......7.......', takt: takt, anzahl: zahl);
    tek.muster(staerker ? '..6..36.3.3.6.35' : '..5...5.....5.24', takt: takt, anzahl: zahl);
    sch.muster(staerker ? '4.6.4.6.4.6.4.65' : '..4...4...4...4.', takt: takt, anzahl: zahl);
  }
  dum.muster('5...............', takt: 29, anzahl: 4);
  tek.muster('......3.....3...', takt: 29, anzahl: 3);

  // --- Spannung: Sand unter den Füßen, eine Tür aus Stein ------------------------------
  final sand = p.stimme('zittern', klang: zitterstreicher, stamm: 'spannung', pegel: -26.5, hall: 0.3, lage: -0.35);
  const reiben = 'F5:2 Gb5:2 | F5:4 | Eb5:2 Gb5:2 | F5:4 | F5:2 Gb5:2 | Db5:4 | Eb5:2 Gb5:2 | A4:2 C5:2 |';
  sand.spiele(reiben, v: 0.4);
  sand.spiele(reiben, takt: 9, v: 0.46, um: -12);
  sand.spiele('Db5:2 F5:2 | Gb5:4 | F5:2 Ab5:2 | Eb5:4 | F5:2 Db5:2 | Gb5:4 | Gb5:2 Bb5:2 | A5:4 |', takt: 17, v: 0.6);
  sand.spiele(reiben, takt: 25, v: 0.5);

  final piz = p.stimme('pizzicato', klang: pizzicato, stamm: 'spannung', pegel: -25, hall: 0.22, lage: 0.3, locker: 0.005);
  piz.zerlege('$b $b $f7 $f7 $b $ges $es $f7', '0...1...0..12...', v: 0.44, um: -12);
  piz.zerlege('$b $b $f7 $f7 $b $ges $es $f7', '0.010.200.010.12', takt: 9, v: 0.44, um: -12);
  piz.zerlege('$b $ges $des $as $b $ges $es $f', '0012001200120123', takt: 17, v: 0.5, um: -12);
  piz.zerlege('$b $b $f7 $f7 $ges $es $f7 $f7', '0.010.200.010.12', takt: 25, v: 0.46, um: -12);

  final cel = p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -25, hall: 0.3, lage: 0.08, locker: 0.016);
  cel.spiele('Bb2:2 Db3:2 | F3:4 | A2:2 C3:2 | Eb3:3.6 r:.4 | Bb2:2 Db3:2 | Gb3:4 | Eb3:2 Gb3:2 | F3:3.6 r:.4 |', takt: 9, v: 0.5);
  cel.spiele('Bb2:4 | Db3:4 | Db3:2 F3:2 | C3:4 | Bb2:2 Db3:2 | Gb3:4 | Eb3:2 Db3:2 | C3:3.6 r:.4 |', takt: 17, v: 0.62);
  cel.spiele('Bb2:2 Db3:2 | F3:4 | A2:2 C3:2 | Eb3:3.6 r:.4 | Db3:4 | Bb2:4 | C3:4 | A2:3.6@.35 r:.4 |', takt: 25, v: 0.5);

  final pau = p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -27.5, hall: 0.28, lage: 0.15);
  pau.muster('5............... ............3.4.', anzahl: 8, ton: 'Bb1', takteJeMuster: 2);
  pau.muster('7...........4.5.', takt: 17, anzahl: 6, ton: 'Bb1');
  pau.muster('7...5...6.6.7777', takt: 24, ton: 'F2');
  pau.muster('6............... ............3.4.', takt: 25, anzahl: 8, ton: 'F2', takteJeMuster: 2);
  final wir = p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -37, hall: 0.2);
  wir.spiele('A4:4@.6 |', takt: 16);
  wir.spiele('A4:4@.7 |', takt: 24);
  p.stimme('tamtam', klang: tamtam, stamm: 'spannung', pegel: -36, hall: 0.4).spiele('A2:4@.6 |', takt: 25);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -31, hall: 0.05).muster('6...6...', takt: 29, anzahl: 4);
  return p;
}
