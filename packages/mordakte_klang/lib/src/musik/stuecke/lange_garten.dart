import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Drei Stücke mehr für die langen Kapitel in „Abendfrieden“.

/// Abendfrieden „Keine Glocke“ in F-Dur: Ein Walzer mit einem Loch. An jeder Stelle, an der eine Glocke läuten müsste, ist es
/// einen Takt lang still. Beim achten Mal läutet sie dann doch, aber ganz leise.
Partitur keineGlocke() {
  final p = Partitur(tempo: 132, zaehler: 3, takte: 64, raum: Raum.saal, samen: 1161, glanz: 1.5);
  // Sieben Klänge, der achte Takt gehört niemandem.
  const akk = 'A3+C4+F4 A3+D4+F4 Bb3+D4+G4 G3+C4+E4 A3+C4+F4 A3+D4+F4 G3+Bb3+E4';
  const moll = 'A3+D4+F4 Bb3+D4+G4 G3+C#4+E4 A3+D4+F4 Bb3+D4+F4 A3+C4+F4 G3+Bb3+E4';
  const bass = 'F2:.8 r:2.2 | D3:.8 r:2.2 | G2:.8 r:2.2 | C3:.8 r:2.2 | F2:.8 r:2.2 | D3:.8 r:2.2 | C3:.8 r:2.2 | r:3 |';
  const bassMoll = 'D3:.8 r:2.2 | G2:.8 r:2.2 | A2:.8 r:2.2 | D3:.8 r:2.2 | Bb2:.8 r:2.2 | F2:.8 r:2.2 | C3:.8 r:2.2 | r:3 |';
  const lied = 'C5:1 A4:1 C5:1 | F5:2 D5:1 | D5:1 Bb4:1 D5:1 | G5:2 E5:1 | F5:1 E5:1 F5:1 | A5:2 F5:1 | G5:1 E5:1 C5:.8 r:.2 | r:3 |';
  const zweites = 'A4:1 D5:1 F5:1 | D5:2 Bb4:1 | C#5:1 E5:1 G5:1 | F5:2.6 r:.4 | D5:1 F5:1 Bb5:1 | A5:2 F5:1 | E5:1 G5:1 Bb5:.8 r:.2 | r:3 |';
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.006)
    ..spiele(bass, v: 0.44)
    ..spiele(bass, takt: 9, v: 0.46)
    ..spiele(bassMoll, takt: 17, v: 0.46)
    ..spiele(bass, takt: 25, v: 0.48)
    ..spiele(bassMoll, takt: 33, v: 0.48)
    ..spiele(bassMoll, takt: 41, v: 0.46)
    ..spiele(bass, takt: 49, v: 0.5)
    ..spiele(bass, takt: 57, v: 0.48);
  final zither_ = p.stimme('zither', klang: zither, pegel: -24.5, hall: 0.22, lage: -0.28, locker: 0.012);
  for (final (t, a, v) in const [(1, akk, .36), (9, akk, .38), (17, moll, .38), (25, akk, .4), (33, moll, .4), (41, moll, .36), (49, akk, .42), (57, akk, .38)]) {
    zither_.begleite(a, const ['1:.6@.38 2:.6@.34'], takt: t, v: v);
  }
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.26, lage: 0.1, locker: 0.012)
    ..spiele(lied, v: 0.48)
    ..spiele(zweites, takt: 17, v: 0.48)
    ..spiele('F4:2.8 r:.2 | F4:2.8 r:.2 | D4:2.8 r:.2 | E4:2.8 r:.2 | F4:2.8 r:.2 | F4:2.8 r:.2 | E4:2.4 r:.6 | r:3 |', takt: 25, v: 0.36)
    ..spiele(zweites, takt: 33, um: -12, v: 0.5)
    ..spiele(lied, takt: 49, v: 0.52);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.32, lage: 0.22, locker: 0.014)
    ..spiele(lied, takt: 9, v: 0.44)
    ..spiele(lied, takt: 25, um: 12, v: 0.34)
    ..spiele(zweites, takt: 41, v: 0.42)
    ..spiele('A5:2.8 r:.2 | F5:2.8 r:.2 | G5:2.8 r:.2 | E5:2.8 r:.2 | C5:2.8 r:.2 | D5:2.8 r:.2 | E5:2.4 r:.6 | r:3 |', takt: 49, v: 0.34);
  p.stimme('spieluhr', klang: celesta, pegel: -25.5, hall: 0.38, lage: 0.34, locker: 0.008)
    ..spiele(lied, takt: 25, um: 12, v: 0.36)
    ..spiele(lied, takt: 57, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.34, lage: -0.12, locker: 0.018)
    ..spiele('D4:2.8 r:.2 | D4:2.8 r:.2 | C#4:2.8 r:.2 | D4:2.8 r:.2 | F4:2.8 r:.2 | C4:2.8 r:.2 | Bb3:2.4 r:.6 | r:3 |', takt: 41, um: -12, v: 0.42)
    ..spiele('C4:2.8 r:.2 | D4:2.8 r:.2 | Bb3:2.8 r:.2 | C4:2.8 r:.2 | A3:2.8 r:.2 | D4:2.8 r:.2 | C4:2.4 r:.6 | r:3 |', takt: 49, v: 0.4);
  p.stimme('glocke', klang: glockeRohr, pegel: -27, hall: 0.5, lage: 0.15, locker: 0).spiele('F4+C5:2.6 r:.4 |', takt: 64, v: 0.4);
  return p;
}

/// Abendfrieden „Himmelblau“ in D-Dur: Bahnen ziehen, wo früher Wasser war. Langsam, mit den Armen voran, und oben ist es genauso
/// blau wie unten.
Partitur himmelblau() {
  final p = Partitur(tempo: 84, zaehler: 4, takte: 32, raum: Raum.saal, samen: 1162, glanz: 2);
  const akk = 'A3+D4+F#4 B3+D4+F#4 B3+D4+G4 G3+C#4+E4 A3+D4+F#4 A3+C#4+F#4 B3+D4+G4 G3+C#4+E4';
  const teil = 'B3+E4+G4 G3+C#4+E4 A3+D4+F#4 B3+D4+F#4 B3+D4+G4 Bb3+D4+G4 A3+D4+F#4 G3+C#4+E4';
  const lied = 'F#5:1.5 E5:.5 D5:1 A4:1 | B4:1.5 D5:.5 F#5:1.6 r:.4 | G5:1.5 F#5:.5 D5:1 B4:1 | C#5:1 E5:1 A4:1.6 r:.4 | F#5:1.5 E5:.5 D5:1 A5:1 | F#5:1.5 C#5:.5 A4:1.6 r:.4 | B4:1 D5:1 G5:1 F#5:1 | E5:2.6 r:1.4 |';
  const weit = 'G5:2 E5:1 B4:1 | C#5:1 E5:1 G5:1.6 r:.4 | F#5:2 D5:1 A4:1 | B4:2.6 r:1.4 | D5:1 G5:1 B5:1.5 A5:.5 | G5:1 D5:1 Bb4:1.6 r:.4 | A4:1 D5:1 F#5:1 D5:1 | E5:2.6 r:1.4 |';
  const bass = 'D3:1.8 r:.2 A2:1.6 r:.4 | B2:1.8 r:.2 F#2:1.6 r:.4 | G2:1.8 r:.2 D3:1.6 r:.4 | A2:1.8 r:.2 E3:1.6 r:.4 | D3:1.8 r:.2 A2:1.6 r:.4 | F#2:1.8 r:.2 C#3:1.6 r:.4 | G2:1.8 r:.2 D3:1.6 r:.4 | A2:1.8 r:.2 A2:1.6 r:.4 |';
  // Ein Zug, ein Gleiten.
  p.stimme('wellen', klang: harfe, pegel: -23.5, hall: 0.34, lage: -0.22, locker: 0.01)
    ..zerlege(akk, '01234321', v: 0.34)
    ..zerlege(akk, '01234321', takt: 9, v: 0.36)
    ..zerlege(teil, '0.123.1.', takt: 17, v: 0.36)
    ..zerlege(akk, '01234321', takt: 25, v: 0.38);
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.12, locker: 0.01)
    ..spiele(bass, takt: 9, v: 0.42)
    ..spiele('E3:1.8 r:.2 B2:1.6 r:.4 | A2:1.8 r:.2 E3:1.6 r:.4 | D3:1.8 r:.2 A2:1.6 r:.4 | B2:1.8 r:.2 F#2:1.6 r:.4 | G2:1.8 r:.2 D3:1.6 r:.4 | G2:1.8 r:.2 D3:1.6 r:.4 | A2:1.8 r:.2 D3:1.6 r:.4 | A2:1.8 r:.2 A2:1.6 r:.4 |', takt: 17, v: 0.44)
    ..spiele(bass, takt: 25, v: 0.46);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.36, lage: 0.1, locker: 0.014)
    ..spiele(lied, v: 0.44)
    ..spiele(weit, takt: 17, v: 0.46)
    ..spiele(lied, takt: 25, v: 0.44);
  p.stimme('epiano', klang: epiano, pegel: -23.5, hall: 0.28, lage: 0.18, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.42)
    ..begleite(teil, const ['0:1.8@.3 2.5:1.2@.26'], takt: 17, v: 0.3)
    ..spiele('r:2 F#5:.5 A5:.5 D6:1 | r:4 | r:2 G5:.5 B5:.5 D6:1 | r:4 | r:2 F#5:.5 A5:.5 D6:1 | r:4 | r:2 B5:.5 G5:.5 D5:1 | r:4 |', takt: 25, v: 0.32);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.36, lage: -0.08, locker: 0.018)
    ..spiele('G3:3.6 r:.4 | E3:3.6 r:.4 | F#3:3.6 r:.4 | D3:3.6 r:.4 | G3:3.6 r:.4 | Bb3:3.6 r:.4 | A3:3.6 r:.4 | G3:2.6 r:1.4 |', takt: 17, v: 0.42)
    ..spiele(lied, takt: 25, um: -24, v: 0.44);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.4, lage: 0, locker: 0.02)
    ..begleite(teil, const ['0:3.9'], takt: 17, v: 0.36)
    ..begleite(akk, const ['0:3.9'], takt: 25, v: 0.36);
  p.stimme('sonne', klang: vibraphon, pegel: -28, hall: 0.44, lage: 0.36, locker: 0.02)
    .spiele('r:3 A5:1 | r:4 | r:3 D6:1 | r:2 E6:1 C#6:1 | r:4 | r:3 A5:1 | r:3 B5:1 | r:1 A5:.5 C#6:.5 E6:1.6 r:.4 |', takt: 9, v: 0.3);
  return p;
}

/// Abendfrieden „Sonntag am Lehmofen“ in C-Dur: Der ganze Garten sitzt an einem Tisch. Eine Polka, die nach Brot riecht und an
/// der hinteren Ecke ein bisschen wackelt.
Partitur lehmofen() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1163, glanz: 1);
  const c = 'G3+C4+E4', g7 = 'G3+B3+F4', f = 'A3+C4+F4', c7 = 'G3+Bb3+E4', b = 'Bb3+D4+F4';
  const akk = '$c $c $g7 $g7 $f $c $g7 $c', trio = '$f $f $c7 $f $b $f $c7 $f';
  const lied = 'E5:.5 G5:.5 E5:.5 C5:.5 G4:1 C5:.7 r:.3 | D5:.5 E5:.5 D5:.5 C5:.5 E5:.7 r:1.3 | D5:.5 F5:.5 D5:.5 B4:.5 G4:1 B4:.7 r:.3 | C5:.5 D5:.5 C5:.5 B4:.5 D5:.7 r:1.3 | '
      'A4:.5 C5:.5 F5:.5 A5:.5 G5:1 F5:.7 r:.3 | E5:.5 G5:.5 C6:1 G5:.7 r:1.3 | F5:.5 D5:.5 B4:.5 G4:.5 A4:.5 B4:.5 D5:1 | C5:1.2 r:.8 C5:.4 r:1.6 |';
  const weit = 'A4:1.5 Bb4:.5 C5:1 F5:1 | A5:1.5 G5:.5 F5:1.5 r:.5 | G5:1.5 E5:.5 C5:1 Bb4:1 | A4:2.6 r:1.4 | D5:1.5 F5:.5 Bb5:1 A5:1 | A5:1 F5:1 C5:1.5 r:.5 | E5:1 G5:1 Bb4:1 E5:1 | F5:1.2 r:.8 F5:.4 r:1.6 |';
  const bass = 'C3:.7 r:1.3 G2:.7 r:1.3 | C3:.7 r:1.3 G2:.7 r:1.3 | G2:.7 r:1.3 D3:.7 r:1.3 | G2:.7 r:1.3 D3:.7 r:1.3 | F2:.7 r:1.3 C3:.7 r:1.3 | C3:.7 r:1.3 G2:.7 r:1.3 | G2:.7 r:1.3 B2:.7 r:1.3 | C3:.7 r:1.3 C3:.7 r:1.3 |';
  const bassTrio = 'F2:.7 r:1.3 C3:.7 r:1.3 | F2:.7 r:1.3 A2:.7 r:1.3 | C3:.7 r:1.3 G2:.7 r:1.3 | F2:.7 r:1.3 C3:.7 r:1.3 | Bb2:.7 r:1.3 F2:.7 r:1.3 | F2:.7 r:1.3 C3:.7 r:1.3 | C3:.7 r:1.3 G2:.7 r:1.3 | F2:.7 r:1.3 F2:.7 r:1.3 |';
  final tuba = p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.12, lage: -0.1, locker: 0.012);
  final zupf = p.stimme('gitarre', klang: schlaggitarre, pegel: -25.5, hall: 0.12, lage: -0.3, locker: 0.01);
  for (final (t, a, b_, v) in const [(1, akk, bass, .42), (9, akk, bass, .44), (17, trio, bassTrio, .42), (25, trio, bassTrio, .44), (33, akk, bass, .44), (41, akk, bass, .48)]) {
    tuba.spiele(b_, takt: t, v: v + .06);
    zupf.begleite(a, const ['1:.4@.42 3:.4@.44'], takt: t, v: v);
  }
  p.stimme('akkordeon', klang: akkordeon, pegel: -21.5, hall: 0.16, lage: 0.14, locker: 0.014)
    ..spiele(lied, v: 0.48)
    ..begleite(trio, const ['0:1.8 2:1.6'], takt: 17, v: 0.34)
    ..spiele(weit, takt: 25, v: 0.44)
    ..spiele(lied, takt: 41, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.2, lage: -0.06, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.52)
    ..spiele(weit, takt: 17, v: 0.5)
    ..spiele('r:4 | r:2 E5:.5 G5:.5 C5:.7 r:.3 | r:4 | r:2 D5:.5 F5:.5 B4:.7 r:.3 | r:4 | r:2 E5:.5 C5:.5 G4:.7 r:.3 | r:4 | r:2 E5:.5 G5:.5 C6:.7 r:.3 |', takt: 41, v: 0.4);
  p.stimme('mandoline', klang: mandoline, pegel: -24, hall: 0.2, lage: 0.32, locker: 0.012)
    ..spiele('r:3 F5:.5 A5:.5 | C6:.7 r:3.3 | r:3 E5:.5 G5:.5 | C5:.7 r:3.3 | r:3 F5:.5 D5:.5 | C5:.7 r:3.3 | r:3 G5:.5 E5:.5 | F5:.7 r:3.3 |', takt: 25, v: 0.38)
    ..spiele(lied, takt: 33, v: 0.46);
  // Holz auf Holz. Irgendwo ist ein Bein zu kurz.
  p.stimme('tisch', klang: randschlag, pegel: -32, hall: 0.12, lage: 0.22, locker: 0.01)
    ..muster('..5...5.', takt: 9, anzahl: 8)
    ..muster('..5...54', takt: 25, anzahl: 24);
  p.stimme('besen', klang: besenTipp, pegel: -32, hall: 0.1, lage: -0.2, locker: 0.006).muster('..4...4.', takt: 1, anzahl: 48);
  return p;
}
