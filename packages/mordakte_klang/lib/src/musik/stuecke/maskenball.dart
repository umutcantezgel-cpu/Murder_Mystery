import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Das Menuett der großen Spieluhr, sechzehn Takte in g-Moll. In der Mitte schaut es kurz nach B-Dur hinüber.
const maskeMenuett = 'G4:1 Bb4:.5 A4:.5 G4:1 | F#4:1 A4:1 D5:.9 r:.1 | Eb5:1 D5:.5 C5:.5 Bb4:1 | A4:2 D4:.8 r:.2 | G4:1 Bb4:.5 C5:.5 D5:1 | F5:1 Eb5:.5 D5:.5 C5:1 | D5:.5 C5:.5 Bb4:1 A4:1 | Bb4:2.4 r:.6 | '
    'D5:1 F5:.5 Eb5:.5 D5:1 | C5:1 Eb5:1 G5:.9 r:.1 | F#5:1 Eb5:.5 D5:.5 C5:1 | Bb4:2 D5:.8 r:.2 | G5:1 F5:.5 Eb5:.5 D5:1 | Eb5:1 C5:.5 Bb4:.5 A4:1 | Bb4:1 A4:1 F#4:1 | G4:2.2 r:.8 |';

/// Die zweite Stimme dazu, für jemanden, der danebensteht und nicht tanzt.
const maskeZweite = 'Bb3:1 G4:.5 F#4:.5 D4:1 | D4:1 F#4:1 A4:.9 r:.1 | C5:1 Bb4:.5 A4:.5 G4:1 | F#4:2 r:1 | Bb3:1 G4:.5 A4:.5 Bb4:1 | C5:1.5 Bb4:.5 A4:1 | Bb4:.5 A4:.5 G4:1 Eb4:1 | D4:2.4 r:.6 | '
    'Bb4:1 D5:.5 C5:.5 Bb4:1 | G4:1 C5:1 Eb5:.9 r:.1 | A4:1 C5:.5 Bb4:.5 A4:1 | G4:2 Bb4:.8 r:.2 | Bb4:1 D5:.5 C5:.5 Bb4:1 | C5:1 A4:.5 G4:.5 F#4:1 | G4:1 F#4:1 C4:1 | Bb3:2.2 r:.8 |';
const maskeHarmonie = 'G3+Bb3+D4 F#3+A3+D4 G3+C4+Eb4 F#3+A3+D4 G3+Bb3+D4 F3+A3+Eb4 F3+Bb3+D4 F3+Bb3+D4 F3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4 G3+Bb3+Eb4 A3+C4+Eb4 F#3+A3+D4 G3+Bb3+D4';

/// Im siebten Takt steht vor der Ruhe eine kleine Verbeugung, im fünfzehnten ein Vorhalt, damit sich nichts reibt.
final maskeVerbeugt = (maskeHarmonie.split(' ')
      ..[6] = 'F3+Bb3+D4/G3+Bb3+Eb4/F3+A3+C4'
      ..[14] = 'G3+Bb3+D4/F#3+A3+D4/F#3+A3+D4')
    .join(' ');

/// Lange Akkorde, die im siebten Takt mitgehen und sich im fünfzehnten erst auf der Zwei auflösen.
final maskeGehalten = [for (var i = 0; i < 16; i++) i == 6 ? '0:.95 1:.95 2:.95' : i == 14 ? '0:.95 1:1.9' : '0:2.9'];
const maskeBass = 'G2:1 r:1 G2:1 | F#2:1 r:1 D2:1 | C3:1 r:1 C3:1 | D3:1 D2:1 r:1 | G2:1 r:1 Bb2:1 | A2:1 r:1 F2:1 | D3:1 Eb3:1 F3:1 | Bb2:1 F2:1 r:1 | '
    'Bb2:1 r:1 D3:1 | C3:1 r:1 Eb3:1 | D3:1 r:1 D2:1 | G2:1 r:1 F2:1 | Eb2:1 r:1 Eb3:1 | C3:1 r:1 C3:1 | D3:2 D2:1 | G2:1 D2:1 r:1 |';

/// Das Trio: G-Dur. Da kommt die Sonne herein.
const sonnenTrio = 'B4:1 D5:1 G5:.9 r:.1 | F#5:1.5 E5:.5 D5:1 | E5:1 C5:.5 D5:.5 E5:1 | D5:2.4 r:.6 | C5:1 E5:1 A5:.9 r:.1 | G5:1.5 F#5:.5 E5:1 | F#5:1 D5:.5 E5:.5 F#5:1 | G5:2.4 r:.6 | '
    'B5:1.5 A5:.5 G5:1 | A5:1 F#5:1 D5:.9 r:.1 | G5:1.5 F#5:.5 E5:1 | D5:2 B4:.8 r:.2 | C5:1 E5:.5 D5:.5 C5:1 | B4:1 D5:.5 C5:.5 B4:1 | A4:1 G4:.5 A4:.5 F#4:1 | G4:2.4 r:.6 |';
const sonnenHarmonie = 'G3+B3+D4 F#3+A3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 F#3+A3+D4 G3+B3+D4 G3+B3+E4 F#3+A3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+D4 F#3+C4+D4 G3+B3+D4';
const sonnenBass = 'G2:1 B2:1 D3:1 | D3:1 A2:1 F#2:1 | C3:1 E3:1 C3:1 | G2:1 D3:1 B2:1 | A2:1 C3:1 E3:1 | E3:1 B2:1 G2:1 | D3:1 F#3:1 A3:1 | G3:1 D3:1 G2:1 | '
    'E3:1 G3:1 B3:1 | F#3:1 D3:1 A2:1 | C3:1 E3:1 G3:1 | B2:1 D3:1 G3:1 | A2:1 C3:1 A2:1 | G2:1 B2:1 D3:1 | D3:1 C3:1 A2:1 | G2:1 D3:1 G2:1 |';

/// Das Hochwasser: einmal im Kreis durch alle Tonarten, wie es die Geiger dieser Stadt gern hatten.
const flutHarmonie = 'G3+Bb3+D4 G3+C4+Eb4 F3+A3+C4 F3+Bb3+D4 G3+Bb3+Eb4 A3+C4+Eb4 F#3+A3+D4 G3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F3+A3+C4 F3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4 G3+C#4+E4 F#3+A3+D4';
const flutLauf = 'Bb5:.5 A5:.5 G5:.5 D5:.5 Bb4:.5 G4:.5 | Eb5:.5 G5:.5 C6:.5 G5:.5 Eb5:.5 C5:.5 | A5:.5 G5:.5 F5:.5 C5:.5 A4:.5 F4:.5 | D5:.5 F5:.5 Bb5:.5 F5:.5 D5:.5 Bb4:.5 | '
    'G5:.5 F5:.5 Eb5:.5 Bb4:.5 G4:.5 Eb4:.5 | C5:.5 Eb5:.5 A5:.5 Eb5:.5 C5:.5 A4:.5 | F#5:.5 E5:.5 D5:.5 A4:.5 F#4:.5 D4:.5 | Bb4:.5 D5:.5 G5:1 r:1 |';

/// Letzter Tanz 1764: „Zwanzig Minuten Sonne“, g-Moll und G-Dur. Eine Spieluhr spielt allein in einem leeren Ballsaal. Dann
/// tanzt jemand dazu, dann kommt das Wasser, und am Ende tanzen alle, und niemand weiß, mit wem.
Partitur maskenball() {
  final p = Partitur(tempo: 126, zaehler: 3, takte: 80, raum: Raum.saal, samen: 1764, glanz: 1.2);

  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.005)
    ..spiele(maskeBass, takt: 17, v: 0.62)
    ..spiele('G2:1 G2:1 Bb2:1 | C3:1 C3:1 Eb3:1 | F2:1 F2:1 A2:1 | Bb2:1 Bb2:1 D3:1 | Eb3:1 Eb3:1 G2:1 | A2:1 A2:1 C3:1 | D3:1 D3:1 F#2:1 | G2:1 D3:1 G2:1 | '
        'G2:1 G2:1 Bb2:1 | C3:1 C3:1 Eb3:1 | F2:1 F2:1 A2:1 | Bb2:1 Bb2:1 D3:1 | Eb3:1 Eb3:1 G2:1 | C3:1 C3:1 Eb3:1 | C#3:1 C#3:1 A2:1 | D3:1 C3:1 A2:1 |', takt: 49, v: 0.72)
    ..spiele(maskeBass, takt: 65, v: 0.76);
  p.stimme('kiel', klang: pizzicato, pegel: -27, hall: 0.2, lage: -0.05, locker: 0.006).spiele(maskeBass, v: 0.4);

  // Die große Spieluhr im Ballsaal: erst allein, zum Schluss mittendrin.
  p.stimme('spieluhr', klang: spieluhr, pegel: -23, hall: 0.42, lage: 0.2, locker: 0.004)
    ..spiele(maskeMenuett, um: 12, v: 0.52)
    ..spiele('G5:.5 D5:.5 Bb4:.5 r:1.5 | r:3 | r:3 | F#5:.5 D5:.5 A4:.5 r:1.5 | r:3 | r:3 | r:3 | F5:.5 D5:.5 Bb4:.5 r:1.5 | r:3 | r:3 | r:3 | G5:.5 D5:.5 Bb4:.5 r:1.5 | r:3 | r:3 | r:3 | D5:.5 G5:.5 Bb5:.5 D6:.5 G6:.8 r:.2 |', takt: 17, v: 0.4)
    ..zerlege('G4+Bb4+D5 F#4+A4+D5 G4+C5+Eb5 F#4+A4+D5 G4+Bb4+D5 F4+A4+Eb5 F4+Bb4+D5 F4+Bb4+D5 F4+Bb4+D5 G4+C5+Eb5 F#4+C5+D5 G4+Bb4+D5 G4+Bb4+Eb5 A4+C5+Eb5 F#4+A4+D5 G4+Bb4+D5', '012345', takt: 65, v: 0.4);
  // Ihr Werk tickt, und die Walze schabt ein bisschen.
  p.stimme('werk', klang: uhrtick, pegel: -39, hall: 0.2, lage: 0.4, locker: 0).muster('5.3.4.', anzahl: 16);

  p.stimme('cembalo', klang: cembalo, pegel: -26.5, hall: 0.2, lage: -0.35, locker: 0.005)
    ..begleite(maskeVerbeugt, ['0:.9@.5 1:.9@.36 2:.9@.4'], takt: 17)
    ..zerlege(flutHarmonie, '021212', takt: 49, v: 0.5)
    ..begleite(maskeVerbeugt, ['0:.9@.6 1:.9@.44 2:.9@.48'], takt: 65);

  p.stimme('floete', linie: LinienArt.altflote, pegel: -22, hall: 0.3, lage: 0.18, locker: 0.01)
    ..spiele(maskeMenuett, takt: 17, v: 0.58)
    ..spiele('D5:3 | A4:3 | G4:3 | B4:2.6 r:.4 | E5:3 | B4:3 | A4:3 | B4:2.6 r:.4 | G4:3 | A4:3 | C5:3 | B4:2.6 r:.4 | E4:3 | G4:3 | C5:3 | B4:2.6 r:.4 |', takt: 33, v: 0.42)
    ..spiele(maskeZweite, takt: 65, v: 0.54);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.28, lage: -0.2, locker: 0.012)
    ..spiele(maskeZweite, takt: 17, v: 0.46)
    ..spiele(flutLauf, takt: 49, v: 0.62)
    ..spiele('D6:1 Bb5:.5 A5:.5 G5:1 | C6:1 G5:.5 F5:.5 Eb5:1 | C6:1 A5:.5 G5:.5 F5:1 | Bb5:1 F5:.5 Eb5:.5 D5:1 | Bb5:1 G5:.5 F5:.5 Eb5:1 | G5:1 Eb5:.5 D5:.5 C5:1 | Bb5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 G4:.5 | F#4:.5 A4:.5 D5:.5 F#5:.5 A5:.5 C6:.5 |', takt: 57, v: 0.66)
    ..spiele(maskeMenuett, takt: 65, um: 12, v: 0.6);

  // Das Trio gehört der Mandoline. Sie spielt, als säße sie in einer Gondel.
  p.stimme('mandoline', klang: mandoline, pegel: -22.5, hall: 0.24, lage: 0.3, locker: 0.008)
    ..spiele(sonnenTrio, takt: 33, v: 0.6)
    ..begleite('G4+Bb4+D5 G4+C5+Eb5 F4+A4+C5 F4+Bb4+D5 G4+Bb4+Eb5 A4+C5+Eb5 F#4+A4+D5 G4+Bb4+D5 G4+Bb4+D5 G4+C5+Eb5 F4+A4+C5 F4+Bb4+D5 G4+Bb4+Eb5 G4+C5+Eb5 G4+C#5+E5 F#4+A4+D5', ['0:.4@.5 1:.4@.34 1.5:.4@.3 2:.4@.4'], takt: 49);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -24.5, hall: 0.2, lage: -0.25, locker: 0.008).spiele(sonnenBass, takt: 33, v: 0.56);
  p.stimme('harfe', klang: harfe, pegel: -27.5, hall: 0.26, lage: -0.4, locker: 0.006)
    ..begleite(sonnenHarmonie, ['1:.9@.46 2:.9@.4'], takt: 33)
    ..begleite(maskeVerbeugt, maskeGehalten, v: 0.3);
  p.stimme('schellen', klang: schellen, pegel: -35, hall: 0.16, lage: 0.45, locker: 0.005)
    ..muster('5..3.4', takt: 33, anzahl: 16)
    ..muster('6..4.4', takt: 65, anzahl: 16);

  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.34, lage: 0.05, locker: 0.018)
    ..begleite(maskeVerbeugt, ['0:.95 1:.95 2:.95'], takt: 17, v: 0.36)
    ..begleite(sonnenHarmonie, ['0:2.9'], takt: 33, v: 0.36)
    ..begleite(maskeVerbeugt, maskeGehalten, takt: 65, v: 0.52);
  p.stimme('bogen', klang: staccato, pegel: -25.5, hall: 0.24, lage: 0.3, locker: 0.005)
    ..zerlege(flutHarmonie, '012012', takt: 49, v: 0.5, um: 12)
    ..begleite(maskeVerbeugt, ['0:.5@.5 1:.4@.36 2:.4@.4'], takt: 65);
  // Hinter den Masken summt jemand mit.
  p.stimme('masken', klang: chorUh, pegel: -31, hall: 0.4, lage: -0.1, locker: 0.02).begleite(maskeVerbeugt, maskeGehalten, takt: 65, v: 0.4);
  p.stimme('trommel', klang: grossetrommel, pegel: -33, hall: 0.12)
    ..muster('6.....', takt: 33, anzahl: 16)
    ..muster('7.....', takt: 65, anzahl: 16);
  p.stimme('kirche', klang: glockeRohr, pegel: -30, hall: 0.5, lage: -0.45).spiele('D4:3@.6 | r:96 | D4:3@.7 |', takt: 32);

  // --- Spannung: Das Wasser steigt ------------------------------------------------------
  p.stimme('zittern', klang: zitterstreicher, stamm: 'spannung', pegel: -28.5, hall: 0.28, lage: -0.45)
    ..spiele('D5:3 | D5:3 | Eb5:3 | D5:3 | D5:3 | Eb5:3 | D5:3 | D5:3 | F5:3 | Eb5:3 | C5:3 | D5:3 | Eb5:3 | Eb5:3 | D5:3 | D5:3 |', takt: 17, v: 0.38)
    ..spiele('B4:3 | A4:3 | G4:3 | B4:3 | C5:3 | B4:3 | A4:3 | B4:3 | G4:3 | A4:3 | C5:3 | B4:3 | C5:3 | B4:3 | C5:3 | D5:3 |', takt: 33, v: 0.36)
    ..spiele('G5:3 | G5:3 | F5:3 | F5:3 | G5:3 | Eb5:3 | F#5:3 | G5:3 | Bb5:3 | G5:3 | A5:3 | F5:3 | G5:3 | G5:3 | G5:3 | F#5:3 |', takt: 49, v: 0.5)
    ..spiele('G5:3 | F#5:3 | G5:3 | F#5:3 | G5:3 | F5:3 | F5:3 | F5:3 | F5:3 | G5:3 | F#5:3 | G5:3 | G5:3 | A5:3 | F#5:3 | G5:3 |', takt: 65, v: 0.54);
  p.stimme('zupfer', klang: pizzicato, stamm: 'spannung', pegel: -25.5, hall: 0.2, lage: 0.3, locker: 0.004)
    ..zerlege(maskeHarmonie, '0.1.2.', v: 0.42)
    ..zerlege(maskeHarmonie, '012012', takt: 17, v: 0.46)
    ..zerlege(sonnenHarmonie, '012120', takt: 33, v: 0.46)
    ..zerlege(flutHarmonie, '012345', takt: 49, v: 0.54)
    ..zerlege(maskeHarmonie, '012345', takt: 65, v: 0.56);
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -25, hall: 0.28, lage: 0.1, locker: 0.015)
    ..spiele('G3:3 | F#3:3 | Eb3:3 | D3:2.6 r:.4 | G3:3 | A3:3 | Bb3:1 G3:1 F3:1 | Bb2:2.6 r:.4 | D3:3 | Eb3:3 | D3:3 | Bb2:2.6 r:.4 | G3:3 | C3:3 | D3:3 | G2:2.6 r:.4 |', takt: 17, v: 0.48)
    ..spiele('B2:3 | D3:3 | C3:3 | B2:2.6 r:.4 | C3:3 | E3:3 | D3:3 | B2:2.6 r:.4 | E3:3 | F#3:3 | E3:3 | D3:2.6 r:.4 | C3:3 | B2:3 | A2:3 | G2:2.6 r:.4 |', takt: 33, v: 0.42)
    ..spiele('Bb3:3 | Eb3:3 | A3:3 | D3:3 | G3:3 | C4:3 | F#3:3 | G3:2.6 r:.4 | Bb3:3 | Eb3:3 | A3:3 | D3:3 | G3:3 | Eb3:3 | E3:3 | D3:2.6 r:.4 |', takt: 49, v: 0.58)
    ..spiele('G3:3 | F#3:3 | Eb3:3 | D3:2.6 r:.4 | G3:3 | A3:3 | Bb3:1 G3:1 F3:1 | Bb2:2.6 r:.4 | D3:3 | Eb3:3 | D3:3 | Bb2:2.6 r:.4 | G3:3 | C3:3 | D3:3 | G2:2.6 r:.4 |', takt: 65, v: 0.6);
  p.stimme('zeiger', klang: uhrtick, stamm: 'spannung', pegel: -33, hall: 0.14, lage: 0.4, locker: 0, streuung: 0.02)
    ..muster('5...4.', takt: 33, anzahl: 16)
    ..muster('5.4.4.', takt: 49, anzahl: 16)
    ..muster('545454', takt: 65, anzahl: 16);
  p.stimme('pauke', klang: pauke, stamm: 'spannung', pegel: -28.5, hall: 0.25, lage: 0.2)
    ..muster('6..... ....34', takt: 49, anzahl: 14, ton: 'G2', takteJeMuster: 2)
    ..muster('556677 7.....', takt: 63, anzahl: 2, ton: 'D2', takteJeMuster: 2)
    ..muster('6.....', takt: 65, anzahl: 14, ton: 'G2')
    ..muster('6...4. 6.....', takt: 79, anzahl: 2, ton: 'D2', takteJeMuster: 2);
  p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -37, hall: 0.2)
    ..spiele('A4:6@.6 |', takt: 47)
    ..spiele('A4:6@.7 |', takt: 63);
  return p;
}
