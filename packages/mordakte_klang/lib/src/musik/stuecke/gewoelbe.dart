import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Spuk im Gewölbe: „Passacaglia auf Schartenfels“ in g-Moll. Ein sinkender
/// Bass (G Fis F E Es D) trägt vier Veränderungen: Cembalo, Flöte, Cello, Chor.
Partitur gewoelbe() {
  final p = Partitur(tempo: 84, zaehler: 4, takte: 32, raum: Raum.gewoelbe, samen: 31, glanz: 1.5);
  const grund = 'G2:4 | F#2:4 | F2:4 | E2:4 | Eb2:4 | D2:4 | C2:4 | D2:4 |';

  final bas = p.stimme('gambe', klang: bassStreicher, pegel: -26, hall: 0.22, lage: 0.1);
  for (final (t, v) in [(1, 0.45), (9, 0.5), (17, 0.55), (25, 0.6)]) {
    bas.spiele(grund, takt: t, v: v, laenge: 0.96);
  }
  final zup = p.stimme('zupfbass', klang: kontrabass, pegel: -28, hall: 0.1);
  zup.spiele('G2:3 D2:1 | F#2:3 D2:1 | F2:3 D2:1 | E2:3 C2:1 | Eb2:3 Bb1:1 | D2:3 A1:1 | C2:3 G1:1 | D2:2 A1:1 D2:1 |', takt: 9, v: 0.55);
  zup.spiele('G2:2 G1:1 G2:1 | F#2:2 D2:1 F#2:1 | F2:2 D2:1 F2:1 | E2:2 C2:1 E2:1 | Eb2:2 Bb1:1 Eb2:1 | D2:2 A1:1 D2:1 | C2:2 G1:1 C2:1 | D2:1 C2:1 A1:1 F#1:1 |', takt: 17, v: 0.6);

  const akk = 'G3+Bb3+D4+G4 A3+C4+D4+F#4 G3+Bb3+D4+F4 G3+Bb3+C4+E4 G3+Bb3+D4+Eb4 F#3+C4+D4+A4 G3+C4+Eb4+G4 F#3+A3+C4+D4';
  final cem = p.stimme('cembalo', klang: cembalo, pegel: -24.5, hall: 0.2, lage: -0.2, locker: 0.005);
  cem.zerlege(akk, '02132312', v: 0.55, halten: 1.6);
  cem.zerlege(akk, '0.2.3.21', takt: 9, v: 0.45, halten: 1.8);
  cem.zerlege(akk, '0213231202132123', takt: 17, v: 0.5, halten: 1.7);
  cem.zerlege(akk, '0...2...', takt: 25, v: 0.5, halten: 3.6);
  // Das Motiv in hoher Lage, erst als Verzierung, am Ende als Echo.
  cem.spiele('r:4 | r:4 | r:4 | r:4 | r:2 G4:.5 Bb4:.5 Eb5:1 | A4:1 G4:.5 A4:.5 F#4:2 | r:1 G4:.5 Eb4:.5 C5:1 G4:1 | r:2 A4:.5 F#4:.5 D4:1 |', v: 0.62);
  cem.spiele('r:2 G5:.5 Bb5:.5 F#6:1 | D6:2 r:2 | r:2 F5:.5 D5:.5 Bb4:1 | r:2 C5:.5 E5:.5 G5:1 | r:2 Eb5:.5 G5:.5 D6:1 | C6:1 A5:1 F#5:2 | r:1 G5:.5 Eb5:.5 C5:1 G4:1 | r:1 A4:.5 C5:.5 Eb5:.5 F#5:.5 A5:1 |', takt: 25, v: 0.6);

  final flo = p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.45, lage: 0.25, locker: 0.015);
  flo.spiele('G4:1 Bb4:1 F#5:2@.75 | D5:2.7 r:.3 C5:.5 D5:.5 | F5:1.5 Eb5:.5 D5:1 Bb4:1 | C5:1.5 Bb4:.5 G4:1.7 r:.3 | G4:1 Bb4:1 Eb5:1 G5:1@.75 | A5:1 G5:1 F#5:1 D5:.8 r:.2 | Eb5:1.5 D5:.5 C5:1 G4:1 | A4:1 F#4:1 D4:1.7 r:.3 |', takt: 9, v: 0.6);

  final cel = p.stimme('cello', linie: LinienArt.cello, pegel: -23, hall: 0.32, lage: 0.15, locker: 0.02);
  cel.spiele('D4:3 Eb4:.5 D4:.5 | C4:2 A3:1 C4:1 | Bb3:2.7 r:.3 D4:1 | G4:2 E4:1 C4:1 | Bb4:2@.8 G4:1 Eb4:1 | A4:1.5 G4:.5 F#4:1.7 r:.3 | G4:1 Eb4:1 C4:1 G3:1 | A3:2 F#3:1.7 r:.3 |', takt: 17, v: 0.62);

  final cho = p.stimme('chor', klang: chorUh, pegel: -25.5, hall: 0.55);
  cho.begleite('G3+D4+Bb4 A3+D4+F#4 G3+D4+F4 G3+C4+E4 G3+Bb3+Eb4 A3+D4+F#4 G3+C4+Eb4 A3+C4+F#4', ['0:3.9'], takt: 25, v: 0.6);
  final glo = p.stimme('glocke', klang: glockeRohr, pegel: -31, hall: 0.5, lage: 0.35);
  glo.spiele('G4:4 | r:4 | r:4 | r:4 | Eb4:4 | r:4 | r:4 | D4:4 |', takt: 25, v: 0.6);
  glo.spiele('G4:4 |', takt: 1, v: 0.4);

  final sta = p.stimme('staccato', klang: staccato, stamm: 'spannung', pegel: -24, hall: 0.22, lage: -0.1, locker: 0.005);
  const sA = 'G3+D4 A3+D4 G3+D4 G3+C4 G3+Eb4 A3+D4 G3+Eb4 A3+F#4';
  sta.zerlege(sA, '0.00.0.00.00.010', v: 0.42);
  sta.zerlege(sA, '0.00.0.00.00.010', takt: 9, v: 0.46);
  sta.zerlege(sA, '0010001000100101', takt: 17, v: 0.5);
  sta.zerlege(sA, '0010001000100101', takt: 25, v: 0.58, um: 12);
  final ah = p.stimme('chor', klang: chorAh, stamm: 'spannung', pegel: -28, hall: 0.55);
  ah.begleite('r r r r G3+D4 A3+D4 G3+C4 F#3+C4 r r r r G3+Eb4 A3+D4 G3+Eb4 A3+F#4', ['0:3.9'], v: 0.5);
  ah.begleite('D4+G4 D4+F#4 D4+F4 C4+E4 Bb3+Eb4 A3+D4 C4+Eb4 C4+F#4 D4+Bb4 D4+A4 D4+F4 C4+G4 Eb4+Bb4 D4+A4 Eb4+C5 F#4+D5', ['0:3.9'], takt: 17, v: 0.62);
  final pau = p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -26, hall: 0.3, lage: 0.2);
  for (final t in [1, 9, 17, 25]) {
    pau.muster('7.....4.6.......', takt: t, anzahl: 6, ton: 'G2');
    pau.muster('7.....4.6...5.5.', takt: t + 6, anzahl: 2, ton: 'D2');
  }
  final tie = p.stimme('klavier', klang: pedalklavier, stamm: 'spannung', pegel: -27, hall: 0.3, lage: -0.2);
  for (final t in [1, 17]) {
    tie.spiele('G1+G2:4 | r:4 | F1+F2:4 | r:4 | Eb1+Eb2:4 | r:4 | C2+C3:4 | D2+D3:2 F#2+F#3:2 |', takt: t, v: 0.6);
  }
  final tam = p.stimme('tamtam', klang: tamtam, stamm: 'spannung', pegel: -36, hall: 0.3);
  tam.muster('8...', takt: 17);
  tam.muster('8...', takt: 1);
  final wir = p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -38, hall: 0.2);
  wir.spiele('A4:4@.8 |', takt: 16);
  wir.spiele('A4:4@.8 |', takt: 32);
  return p;
}
