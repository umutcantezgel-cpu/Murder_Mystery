import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Drei Stücke mehr für die langen Kapitel in Ravensmoor.

/// Ravensmoor „Ein Ei, vier Minuten“ in h-Moll: Eine Küchenpolka, die genau zwei Minuten dauert. Zweimal durch, und das Ei ist
/// fertig. Am Ende steht alles still, bis auf die Uhr.
Partitur vierMinutenEi() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1121, glanz: 1);
  const akk = 'B3+D4+F#4 B3+D4+F#4 Bb3+E4+F#4 B3+D4+F#4 B3+E4+G4 B3+D4+F#4 Bb3+C#4+F#4 B3+D4+F#4';
  const hell = 'A3+D4+F#4 G3+C#4+E4 A3+D4+F#4 A3+D4+F#4 B3+D4+G4 A3+D4+F#4 G3+C#4+E4 Bb3+C#4+F#4';
  const kalt = 'F#3+B3+D4 G3+B3+E4 F#3+Bb3+E4 F#3+B3+D4 G3+B3+D4 G3+B3+E4 G3+C#4+E4 F#3+Bb3+C#4';
  const bass = 'B2:.7 r:1.3 F#2:.7 r:1.3 | B2:.7 r:1.3 F#2:.7 r:1.3 | F#2:.7 r:1.3 C#3:.7 r:1.3 | B2:.7 r:1.3 F#2:.7 r:1.3 | E3:.7 r:1.3 B2:.7 r:1.3 | B2:.7 r:1.3 F#2:.7 r:1.3 | F#2:.7 r:1.3 C#3:.7 r:1.3 | B2:.7 r:1.3 B2:.7 r:1.3 |';
  const polka = 'F#4:.5 B4:.5 D5:.5 B4:.5 F#5:1 D5:.7 r:.3 | C#5:.5 D5:.5 B4:.5 F#4:.5 B4:.7 r:1.3 | E5:.5 C#5:.5 Bb4:.5 C#5:.5 E5:1 C#5:.7 r:.3 | D5:.5 F#5:.5 B5:1 F#5:.7 r:1.3 | '
      'G5:.5 F#5:.5 E5:.5 D5:.5 E5:1 G5:.7 r:.3 | F#5:.5 E5:.5 D5:.5 C#5:.5 D5:1 B4:.7 r:.3 | C#5:.5 E5:.5 Bb4:.5 C#5:.5 F#4:1 Bb4:.7 r:.3 | B4:1.2 r:.8 B4:.4 r:1.6 |';
  const garten = 'F#5:1 A5:.5 F#5:.5 D5:1 A4:.7 r:.3 | G5:1 E5:.5 C#5:.5 A4:1.7 r:.3 | F#5:.5 G5:.5 A5:1 D5:1 F#5:.7 r:.3 | A5:2.4 r:1.6 | '
      'B5:1 G5:.5 B5:.5 A5:1 G5:.7 r:.3 | F#5:1 A5:.5 F#5:.5 D5:1.5 r:.5 | E5:1 G5:.5 E5:.5 C#5:1 A4:.7 r:.3 | C#5:1 Bb4:1 F#4:1.5 r:.5 |';
  p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.12, lage: 0.35, locker: 0).muster('5.3.4.3.', anzahl: 48);
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.006)
    ..spiele(bass, takt: 5, v: 0.5)
    ..spiele(bass, takt: 13, v: 0.54)
    ..spiele('D3:.7 r:1.3 A2:.7 r:1.3 | A2:.7 r:1.3 E3:.7 r:1.3 | D3:.7 r:1.3 A2:.7 r:1.3 | D3:.7 r:1.3 A2:.7 r:1.3 | G2:.7 r:1.3 D3:.7 r:1.3 | D3:.7 r:1.3 A2:.7 r:1.3 | A2:.7 r:1.3 E3:.7 r:1.3 | F#2:.7 r:1.3 F#2:.7 r:1.3 |', takt: 21, v: 0.5)
    ..spiele('B2:.7 r:3.3 | E3:.7 r:3.3 | F#2:.7 r:3.3 | B2:.7 r:3.3 | G2:.7 r:3.3 | E2:.7 r:3.3 | A2:.7 r:3.3 | F#2:.7 r:3.3 |', takt: 29, v: 0.44)
    ..spiele(bass, takt: 37, v: 0.58);
  p.stimme('zupfer', klang: pizzicato, pegel: -25, hall: 0.18, lage: -0.3, locker: 0.006)
    ..begleite('B3+D4+F#4 B3+D4+F#4 Bb3+C#4+F#4 Bb3+C#4+F#4', const ['1:.4@.36 3:.4@.4'], v: 0.38)
    ..begleite(akk, const ['1:.4@.42 3:.4@.46'], takt: 5, v: 0.44)
    ..begleite(akk, const ['1:.4@.42 1.5:.3@.3 3:.4@.46 3.5:.3@.34'], takt: 13, v: 0.46)
    ..begleite(hell, const ['1:.4@.42 3:.4@.46'], takt: 21, v: 0.44)
    ..begleite(kalt, const ['2:.5@.34', '2:.5@.34 3:.5@.3'], takt: 29, v: 0.34)
    ..begleite(akk, const ['1:.4@.46 1.5:.3@.34 3:.4@.5 3.5:.3@.38'], takt: 37, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.2, lage: 0.1, locker: 0.006)
    ..spiele(polka, takt: 5, v: 0.5)
    ..spiele(garten, takt: 21, um: -12, v: 0.42)
    ..spiele(polka, takt: 37, v: 0.56);
  p.stimme('xylophon', klang: xylophon, pegel: -25, hall: 0.2, lage: 0.25, locker: 0.005)
    ..spiele(polka, takt: 13, v: 0.46)
    ..spiele(garten, takt: 21, v: 0.4)
    ..spiele('r:3 D6:.5 F#6:.5 | r:4 | r:3 C#6:.5 E6:.5 | r:4 | r:3 B5:.5 E6:.5 | r:4 | r:3 C#6:.5 F#6:.5 | r:2 B5:.5 D6:.5 F#6:.7 r:.3 |', takt: 37, v: 0.36);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21, hall: 0.18, lage: -0.12, locker: 0.008)
    ..spiele('r:2 F#3:.5 E3:.5 D3:.7 r:.3 | r:4 | r:2 C#3:.5 D3:.5 E3:.7 r:.3 | r:4 | r:2 G3:.5 F#3:.5 E3:.7 r:.3 | r:4 | r:2 Bb3:.5 G3:.5 F#3:.7 r:.3 | B2:.5 D3:.5 F#3:.5 D3:.5 B2:.7 r:1.3 |', takt: 13, v: 0.46)
    // Und auf einmal ist jemand in der Küche, der dort nicht sein dürfte.
    ..spiele('B2:1 D3:1 Bb2:1.6 r:.4 | B2:1 G2:1 E3:1.6 r:.4 | Bb2:1 C#3:1 E3:1.6 r:.4 | D3:1 C#3:1 B2:1.6 r:.4 | D3:1 B2:1 G3:1.6 r:.4 | G3:1 F#3:1 E3:1.6 r:.4 | E3:1 C#3:1 G3:1 E3:.7 r:.3 | F#3:2.4 r:1.6 |', takt: 29, v: 0.52)
    ..spiele('r:3 B2:.4 r:.6 | r:3 B2:.4 r:.6 | r:3 Bb2:.4 r:.6 | r:3 B2:.4 r:.6 | r:3 G3:.4 r:.6 | r:3 F#3:.4 r:.6 | r:3 E3:.4 r:.6 | D3:.4 r:.6 F#3:.4 r:.6 B2:.7 r:1.3 |', takt: 37, v: 0.46);
  p.stimme('klavier', klang: filzklavier, pegel: -25.5, hall: 0.2, lage: -0.05, locker: 0.01)
    ..begleite(kalt, const ['0:.5@.3 1:.5@.26'], takt: 29, v: 0.32)
    ..begleite(akk, const ['1:.4@.4 3:.4@.44'], takt: 37, v: 0.42);
  // Vier Takte lang tut nur die Uhr etwas. Dann ist es so weit.
  p.stimme('tasse', klang: glas, pegel: -27, hall: 0.3, lage: 0.3, locker: 0.004)
    ..spiele('r:3 F#6:.5 r:.5 | r:4 | r:3 E6:.5 r:.5 | r:4 |', v: 0.32)
    ..spiele('r:4 | r:4 | r:4 | F#6:.5 r:.5 B6:1 r:2 |', takt: 45, v: 0.5);
  return p;
}

/// Ravensmoor „Der Tellertrockner“ in D-Dur: Ein Walzer aus dem Varieté, wie man ihn beim Abtrocknen pfeift. Einer pfeift, und
/// alle anderen wünschen sich, er ließe es.
Partitur gassenhauer() {
  final p = Partitur(tempo: 138, zaehler: 3, takte: 64, raum: Raum.zimmer, samen: 1122, glanz: 1);
  const d = 'A3+D4+F#4', g = 'B3+D4+G4', e7 = 'G#3+D4+E4', a7 = 'G3+C#4+E4', c = 'C4+E4+G4', d7 = 'A3+C4+F#4', am = 'A3+C4+E4', em = 'B3+E4+G4';
  const akk = '$d $d $g $d $e7 $a7 $d $a7 $d $d $g $d $e7 $a7 $d $d';
  const trio = '$g $g $c $g $a7 $d7 $g $d7 $g $e7 $am $d7 $g $em $a7 $a7';
  const lied = 'A4:1 D5:1 F#5:1 | F#5:2 E5:1 | D5:1 B4:1 D5:1 | A4:2.6 r:.4 | B4:1 D5:1 E5:1 | G5:2 E5:1 | F#5:2 D5:1 | E5:2.6 r:.4 | '
      'A4:1 D5:1 F#5:1 | A5:2 F#5:1 | G5:1 F#5:1 D5:1 | A4:2.6 r:.4 | B4:1 E5:1 G#5:1 | G5:1 E5:1 C#5:1 | D5:2.6 r:.4 | r:3 |';
  const zweites = 'B4:1.5 C5:.5 D5:1 | G5:2 D5:1 | E5:1.5 D5:.5 C5:1 | B4:2.6 r:.4 | C#5:1 E5:1 G5:1 | F#5:1 D5:1 C5:1 | B4:2 G4:1 | A4:2.6 r:.4 | '
      'B4:1.5 C5:.5 D5:1 | G#4:1 B4:1 E5:1 | E5:2 C5:1 | A4:1 D5:1 F#5:1 | G5:2 D5:1 | E5:1 G5:1 B5:1 | A5:2 G5:1 | E5:1 C#5:1 A4:1 |';
  const bass = 'D3:.8 r:2.2 | A2:.8 r:2.2 | G2:.8 r:2.2 | D3:.8 r:2.2 | E3:.8 r:2.2 | A2:.8 r:2.2 | D3:.8 r:2.2 | A2:.8 r:2.2 | D3:.8 r:2.2 | A2:.8 r:2.2 | G2:.8 r:2.2 | D3:.8 r:2.2 | E3:.8 r:2.2 | A2:.8 r:2.2 | D3:.8 r:2.2 | D3:.8 r:.2 C#3:.8 r:.2 A2:.8 r:.2 |';
  p.stimme('klavier', klang: barklavier, pegel: -23.5, hall: 0.16, lage: -0.2, locker: 0.012)
    ..begleite(akk, const ['1:.5@.36 2:.5@.32'], v: 0.38)
    ..begleite(akk, const ['1:.5@.38 2:.5@.34'], takt: 17, v: 0.4)
    ..begleite(trio, const ['1:.5@.34 2:.5@.3'], takt: 33, v: 0.36)
    ..begleite(akk, const ['1:.5@.42 2:.5@.38'], takt: 49, v: 0.44);
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.008)
    ..spiele(bass, v: 0.46)
    ..spiele(bass, takt: 17, v: 0.5)
    ..spiele('G2:.8 r:2.2 | D3:.8 r:2.2 | C3:.8 r:2.2 | G2:.8 r:2.2 | A2:.8 r:2.2 | D3:.8 r:2.2 | G2:.8 r:2.2 | D3:.8 r:2.2 | G2:.8 r:2.2 | E3:.8 r:2.2 | A2:.8 r:2.2 | D3:.8 r:2.2 | G2:.8 r:2.2 | E3:.8 r:2.2 | A2:.8 r:2.2 | A2:.8 r:.2 B2:.8 r:.2 C#3:.8 r:.2 |', takt: 33, v: 0.46)
    ..spiele(bass, takt: 49, v: 0.54);
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -23, hall: 0.26, lage: 0.18, locker: 0.02)
    ..spiele(lied, um: 12, v: 0.44)
    ..spiele(lied, takt: 49, um: 12, v: 0.48);
  p.stimme('summen', linie: LinienArt.summen, pegel: -21.5, hall: 0.2, lage: -0.1, locker: 0.02)
    .spiele(zweites, takt: 33, um: -12, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.22, lage: 0.1, locker: 0.01)
    ..spiele(lied, takt: 17, v: 0.5)
    ..spiele('r:3 | B4:1 A4:1 G4:1 | r:3 | D5:1 B4:1 G4:.7 r:.3 | r:3 | A4:1 C5:1 D5:1 | r:3 | F#4:1 A4:1 C5:.7 r:.3 | r:3 | B4:1 G#4:1 E4:1 | r:3 | C5:1 A4:1 F#4:.7 r:.3 | r:3 | G4:1 B4:1 E5:1 | r:3 | r:3 |', takt: 33, v: 0.34);
  p.stimme('akkordeon', klang: akkordeon, pegel: -28, hall: 0.18, lage: 0.35, locker: 0.012)
    ..begleite(trio, const ['0:2.7'], takt: 33, v: 0.32)
    ..begleite(akk, const ['0:2.7'], takt: 49, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -24, hall: 0.3, lage: 0.28, locker: 0.014)
    .spiele('F#5:2.8 r:.2 | D5:2.8 r:.2 | G5:2.8 r:.2 | F#5:2.8 r:.2 | E5:2.8 r:.2 | C#5:2.8 r:.2 | D5:2.8 r:.2 | G5:2.8 r:.2 | F#5:2.8 r:.2 | D5:2.8 r:.2 | B4:2.8 r:.2 | D5:2.8 r:.2 | E5:2.8 r:.2 | E5:2.8 r:.2 | F#5:2.6 r:.4 | r:3 |', takt: 49, v: 0.36);
  // Teller auf Teller.
  p.stimme('teller', klang: glas, pegel: -32, hall: 0.2, lage: 0.42, locker: 0.02)
    ..spiele('r:3 | r:2 D6:1 | r:3 | r:3 | r:3 | r:2 E6:1 | r:3 | r:1 A5:1 r:1 | r:3 | r:2 D6:1 | r:3 | r:3 | r:3 | r:2 E6:1 | r:3 | D6:1 F#6:1 A6:1 |', v: 0.36)
    ..spiele('r:3 | r:2 D6:1 | r:3 | r:3 | r:3 | r:2 E6:1 | r:3 | r:1 A5:1 r:1 | r:3 | r:2 D6:1 | r:3 | r:3 | r:3 | r:2 E6:1 | r:3 | D6:1 F#6:1 A6:1 |', takt: 49, v: 0.4);
  return p;
}

/// Ravensmoor „Silas rudert“ in d-Moll: Sechs Schläge je Takt, so lang wie ein Zug am Ruder. Manchmal sagt die Musik nichts, und
/// man hört nur das Wasser. Wer einen Koffer im Kahn hat, muss nicht reden.
Partitur silasRudert() {
  final p = Partitur(tempo: 112, zaehler: 6, takte: 30, raum: Raum.saal, samen: 1123, glanz: 2);
  const akk = 'A3+D4+F4 A3+D4+F4 G3+Bb3+D4 A3+D4+F4 Bb3+D4+F4 A3+C4+F4 G3+Bb3+E4 A3+C#4+E4';
  const licht = 'Bb3+D4+F4 A3+C4+F4 G3+Bb3+D4 A3+D4+F4 Bb3+D4+F4 G3+C4+E4 G3+C#4+E4 A3+C#4+E4';
  const lied = 'A4:2 D5:1 F5:2 E5:1 | D5:3 A4:2.6 r:.4 | Bb4:2 D5:1 G5:2 F5:1 | F5:3 D5:2.6 r:.4 | D5:2 Bb4:1 F5:2 D5:1 | C5:3 A4:2.6 r:.4 | E5:2 D5:1 Bb4:2 G4:1 | A4:5 r:1 |';
  const ufer = 'F5:3 D5:2 Bb4:1 | C5:3 A4:2.6 r:.4 | Bb4:2 C5:1 D5:2 G5:1 | F5:5 r:1 | D5:2 F5:1 Bb5:2 A5:1 | G5:3 E5:2.6 r:.4 | C#5:2 E5:1 G5:2 E5:1 | A4:5 r:1 |';
  // Zug und Atemholen, vom ersten bis zum letzten Takt.
  p.stimme('ruder', klang: besenKreis, pegel: -27, hall: 0.24, lage: -0.3, locker: 0.012, kette: [() => Filter.tief(2600)]).muster('6..4..', anzahl: 30, dauer: 2.4);
  p.stimme('bass', klang: bassStreicher, pegel: -25.5, hall: 0.22)
    ..spiele('D3:2.8 r:3.2 | D3:2.8 r:3.2 |', takt: 1, v: 0.3)
    ..spiele('D3:5.8 r:.2 | D3:5.8 r:.2 | G2:5.8 r:.2 | D3:5.8 r:.2 | Bb2:5.8 r:.2 | F2:5.8 r:.2 | E2:5.8 r:.2 | A2:5.8 r:.2 |', takt: 3, v: 0.38)
    ..spiele('D3:2.8 r:3.2 | D3:2.8 r:3.2 |', takt: 11, v: 0.3)
    ..spiele('Bb2:5.8 r:.2 | F2:5.8 r:.2 | G2:5.8 r:.2 | D3:5.8 r:.2 | Bb2:5.8 r:.2 | C3:5.8 r:.2 | E2:5.8 r:.2 | A2:5.8 r:.2 |', takt: 13, v: 0.42)
    ..spiele('D3:5.8 r:.2 | D3:5.8 r:.2 | G2:5.8 r:.2 | D3:5.8 r:.2 | Bb2:5.8 r:.2 | F2:5.8 r:.2 | E2:5.8 r:.2 | A2:5.8 r:.2 |', takt: 21, v: 0.42);
  p.stimme('harfe', klang: harfe, pegel: -23.5, hall: 0.32, lage: 0.2, locker: 0.012)
    ..zerlege(akk, '012321', takt: 3, v: 0.36)
    ..zerlege(licht, '012321', takt: 13, v: 0.38)
    ..zerlege(akk, '012321', takt: 21, v: 0.38);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.38, lage: -0.1, locker: 0.02)
    ..spiele(lied, takt: 3, um: -12, v: 0.54)
    ..spiele('D4:5.6 r:.4 | C4:5.6 r:.4 | D4:3 G3:2.6 r:.4 | A3:5.6 r:.4 | Bb3:5.6 r:.4 | C4:5.6 r:.4 | Bb3:5.6 r:.4 | A3:5 r:1 |', takt: 13, v: 0.4)
    ..spiele(lied, takt: 21, um: -12, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.34, lage: 0.12, locker: 0.014)
    ..spiele(ufer, takt: 13, v: 0.48)
    ..spiele('r:6 | r:3 F5:1 E5:1 D5:1 | r:6 | r:3 A5:1 G5:1 F5:1 | r:6 | r:3 F5:1 C5:1 A4:1 | r:6 | C#5:2 E5:1 A5:2.4 r:.6 |', takt: 21, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.4, lage: 0, locker: 0.02)
    ..begleite(licht, const ['0:5.8'], takt: 13, v: 0.36)
    ..begleite(akk, const ['0:5.8'], takt: 21, v: 0.36);
  // Das Bootshaus am anderen Ufer: eine Lampe, die im Wasser steht.
  p.stimme('lampe', klang: celesta, pegel: -28, hall: 0.44, lage: 0.4, locker: 0.02)
    ..spiele('r:6 | r:4 A5:1 D6:1 |', takt: 1, v: 0.3)
    ..spiele('r:6 | r:4 D6:1 F6:1 |', takt: 11, v: 0.32)
    ..spiele('r:6 | r:4 D6:1 A6:1 |', takt: 29, v: 0.34);
  return p;
}
