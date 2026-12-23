import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Nachtexpress 1931: „Schlafwagen-Swing“ in e-Moll. Schlaggitarren, Bass und
/// Besen fahren im Takt der Schienen, Klarinette und Akkordeon erzählen.
Partitur nachtexpress() {
  final p = Partitur(tempo: 132, zaehler: 4, takte: 40, swing: 0.6, raum: Raum.zimmer, samen: 51, glanz: 1);

  final bass = p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.06, locker: 0.006);
  const b1 = 'E2:2 B1:2 | E2:2 B1:1 G#1:1 | A1:2 E2:2 | A1:2 E2:1 A1:1 | ';
  bass.spiele('$b1 B1:2 F#2:2 | B1:2 D#2:1 F#2:1 | E2:2 B1:2 | B1:2 A1:1 F#1:1 |', v: 0.7);
  bass.spiele('E2:2 B1:2 | E2:2 D2:1 B1:1 | A1:2 E2:2 | A1:2 C2:1 E2:1 | F#2:2 C2:2 | B1:2 F#2:1 D#2:1 | E2:2 B1:2 | E2:2 D2:1 Db2:1 |', takt: 9, v: 0.72);
  bass.spiele('C2:2 G1:2 | C2:2 Bb1:1 G1:1 | E2:2 B1:2 | E2:2 F2:1 E2:1 | F#2:2 C#2:2 | F#2:2 E2:1 C#2:1 | B1:2 F#1:2 | B1:1 C#2:1 D#2:1 F#2:1 |', takt: 17, v: 0.72);
  bass.spiele('$b1 F#2:2 C2:2 | B1:2 F#2:1 D#2:1 | E2:2 B1:2 | C2:2 B1:2 |', takt: 25, v: 0.74);
  bass.spiele('E2:1.5 E2:.5 G2:1 D#2:1 | B1:1 r:1 D2:1 D#2:1 | F2:1.5 F2:.5 A2:1 E2:1 | C2:1 r:1 D2:1 D#2:1 | E2:1.5 E2:.5 G2:1 D#2:1 | A1:2 E2:2 | B1:2 F#2:2 | B1:1 A1:1 F#1:1 D#1:1 |', takt: 33, v: 0.76);

  final git = p.stimme('gitarre', klang: schlaggitarre, pegel: -26, hall: 0.1, lage: -0.35, locker: 0.006);
  const pompe = ['0:.45@.4 1:.28@.62 2:.45@.4 3:.28@.64'];
  const em = 'E3+B3+C#4+G4', am = 'A3+C4+E4+F#4', h7 = 'F#3+B3+D#4+A4', c7 = 'G3+C4+E4+Bb4', fs7 = 'F#3+A#3+C#4+E4', e7 = 'G#3+B3+D4+F4';
  git.begleite('$em $em $am $am $h7 $h7 $em $h7', pompe);
  git.begleite('$em $e7 $am $am $am $h7 $em $em', pompe, takt: 9);
  git.begleite('$c7 $c7 $em $em $fs7 $fs7 $h7 $h7', pompe, takt: 17);
  git.begleite('$em $e7 $am $am $am $h7 $em $c7/$h7', pompe, takt: 25);
  git.begleite('$em $em F3+A3+C4+E4 F3+A3+C4+E4 $em $am $h7 $h7', ['1:.28@.55 3:.28@.6'], takt: 33);

  final kla = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.3, lage: 0.15, locker: 0.01);
  kla.spiele(
      'E4:1 G4:1 D#5:1.5@.8 E5:.5 | B4:2.6 r:1.4 | C5:.5 B4:.5 A4:.5 G4:.5 F#4:1 A4:1 | E4:2.6 r:1.4 | '
      'D#4:.5 F#4:.5 A4:.5 B4:.5 C5:1 B4:1 | A4:.5 F#4:.5 D#4:2.4 r:.6 | E4:.5 F#4:.5 G4:.5 B4:.5 E5:1@.8 C#5:1 | B4:1.7 r:2.3 |',
      v: 0.62);
  kla.spiele(
      'E5:1 G5:1 D#5:1.5@.8 E5:.5 | F5:1 E5:.5 D5:.5 B4:.5 G#4:1.2 r:.3 | A4:.5 C5:.5 E5:.5 F#5:.5 A5:1@.85 F#5:1 | E5:2.3 r:.7 C5:.5 B4:.5 | '
      'A4:1 C5:1 E5:1 A5:1@.8 | F#5:.5 D#5:.5 C5:.5 B4:.5 A4:1 F#4:1 | E4:2.6 r:1.4 | r:4 |',
      takt: 9,
      v: 0.66);
  kla.spiele(
      'E5:1 G5:1 D#5:1.5@.8 E5:.5 | F5:.5 E5:.5 F5:.5 D5:.5 B4:.5 G#4:1.2 r:.3 | A4:.5 C5:.5 E5:.5 F#5:.5 A5:.5 B5:.5@.85 A5:.5 F#5:.5 | E5:1.6 r:.4 A5:1 E5:1 | '
      'C5:.5 E5:.5 A5:1 G5:.5 F#5:.5 E5:1 | D#5:.5 F#5:.5 B5:1@.85 A5:.5 F#5:.5 D#5:1 | E5:2.6 r:1.4 | r:4 |',
      takt: 25,
      v: 0.68);

  final akk = p.stimme('akkordeon', klang: akkordeon, pegel: -25, hall: 0.2, lage: 0.35, locker: 0.012);
  akk.begleite('r r r r r r r D#4+F#4+A4', ['2:1.6@.45']);
  akk.begleite('r r r r r r G4+B4+E5 G4+B4+C#5', ['1:.4@.5 2.5:1.2@.55'], takt: 9);
  akk.spiele(
      'r:.5 G4:.5 Bb4:.5 C5:.5 E5:1@.75 Bb4:1 | G4+Bb4+E5:1.8 r:2.2 | r:.5 G4:.5 B4:.5 C#5:.5 E5:1@.75 B4:1 | G4+B4+E5:1.8 r:2.2 | '
      'r:.5 A#4:.5 C#5:.5 E5:.5 F#5:1@.75 E5:1 | C#5:1 A#4:1 F#4:1.6 r:.4 | B4:.5 C5:.5 B4:.5 A4:.5 F#4:1 A4:1 | A4+D#5:2 B4+F#5:2 |',
      takt: 17,
      v: 0.6,
      laenge: 0.94);
  akk.begleite('G4+B4+E5 G#4+B4+F5 A4+C5+E5 A4+C5+F#5 A4+C5+E5 A4+B4+D#5 G4+B4+E5 G4+Bb4+E5/F#4+A4+D#5', ['1.5:.35@.4 3.5:.35@.4'], takt: 25);
  akk.begleite('G4+B4+D#5 r A4+C5+E5 r G4+B4+D#5 A4+C5+F#5 A4+B4+D#5 A4+C5+D#5', ['0:3.6@.5'], takt: 33);

  // Schienen: Besen in Achteln mit dem Akzent der Radsätze.
  final bes = p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.08, lage: 0.1, locker: 0.004);
  bes.muster('43634364', anzahl: 40);
  final hh = p.stimme('hihat', klang: hihatFuss, pegel: -36, hall: 0.06, lage: -0.2);
  hh.muster('.6.6', anzahl: 40);
  final gl = p.stimme('gleis', klang: gleisstoss, pegel: -31, hall: 0.12, locker: 0.003);
  gl.muster('5...4...', anzahl: 40, takteJeMuster: 2);

  final sta = p.stimme('streicher', klang: staccato, stamm: 'spannung', pegel: -23.5, hall: 0.25, lage: -0.1, locker: 0.005);
  const s1 = 'E3+B3+E4 E3+B3+E4 A3+C4+E4 A3+C4+E4 F#3+B3+D#4 F#3+B3+D#4 E3+B3+E4 F#3+B3+D#4';
  const s2 = 'G3+C4+E4 G3+Bb3+E4 G3+B3+E4 G3+B3+E4 F#3+A#3+E4 F#3+A#3+E4 F#3+A3+D#4 F#3+A3+D#4';
  sta.zerlege(s1, '01201201', v: 0.42);
  sta.zerlege(s1, '01201201', takt: 9, v: 0.46);
  sta.zerlege(s2, '01212012', takt: 17, v: 0.5);
  sta.zerlege(s1, '01201201', takt: 25, v: 0.52);
  sta.zerlege('E3+B3+E4 E3+B3+E4 F3+C4+F4 F3+C4+F4 E3+B3+E4 A3+C4+F#4 F#3+B3+D#4 F#3+B3+D#4', '01212012', takt: 33, v: 0.6);
  final pau = p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -26, hall: 0.25, lage: 0.2);
  pau.muster('6..3 5...', anzahl: 32, ton: 'E2');
  pau.muster('7.57', takt: 33, anzahl: 6, ton: 'E2');
  pau.muster('7788', takt: 39, anzahl: 2, ton: 'B1');
  final kl = p.stimme('klavier', klang: barklavier, stamm: 'spannung', pegel: -26, hall: 0.2, lage: -0.25);
  for (final t in [1, 9, 25]) {
    kl.spiele('E2+E3:2 r:2 | r:4 | r:1 G2+G3:1 D#3+D#4:1.5@.6 B2+B3:.5 | r:4 |', takt: t, v: 0.55);
  }
  kl.spiele('E2+E3:1 G2+G3:1 D#3+D#4:2 | B2+B3:3 r:1 | F2+F3:1 A2+A3:1 E3+E4:2 | C3+C4:3 r:1 | E2+E3:1 G2+G3:1 D#3+D#4:2 | A2+A3:4 | B2+B3:4 | B1+B2:2 A1+A2:1 F#1+F#2:1 |', takt: 33, v: 0.65);
  final zit = p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -27, hall: 0.3);
  zit.begleite('E4+G4 E4+Bb4 E4+B4 E4+B4 E4+A#4 F#4+C#5 F#4+C5 A4+D#5', ['0:4'], takt: 17, v: 0.5);
  zit.begleite('G4+B4 G4+B4 C5+E5 C5+F5 G4+B4 C5+F#5 A4+D#5 A4+D#5+F#5', ['0:4'], takt: 33, v: 0.62);
  final pf = p.stimme('pfeife', klang: dampfpfeife, stamm: 'spannung', pegel: -33, hall: 0.8, lage: -0.4, kette: [() => Filter.tief(2600)]);
  pf.spiele('E4:3 r:1 | E4:5@.8 r:3 |', takt: 31, v: 0.6);
  final wir = p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -36, hall: 0.2);
  wir.spiele('A4:8@.8 |', takt: 39);
  wir.spiele('A4:4@.6 |', takt: 16);
  return p;
}
