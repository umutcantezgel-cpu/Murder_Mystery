import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// „Fräulein Fips verreist“, Wien 1959: die fünf Töne des Kommissars (G As B D Des), aber sie macht
// eine Antwort daraus (G A H D E) und pfeift sie. Den Takt gibt ihre Reiseschreibmaschine.

/// Zuerst noch einmal der Kommissar, dann ist die Zeile zu Ende, und sie fährt los.
Partitur fipsauf() {
  final p = Partitur(tempo: 138, zaehler: 4, takte: 6, raum: Raum.saal, ring: false, nachklang: 2.2, samen: 5911, glanz: 1.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.26, lage: -0.2, locker: 0.01).spiele('G3:.5 Ab3:.5 Bb3:.5 D4:1 Db4:1.5 | r:4 | r:4 | B4:.5 G4:.5 D4:1 r:2 | r:4 | B4:2.6@.6 r:1.4 |', v: 0.74);
  p.stimme('tasten', klang: schreibtaste, pegel: -27, hall: 0.08, lage: 0.22).muster('5...4.5.5...4.6.|6.546.546.546...|6.4.5.4.6.4.5.4.|6.4.5.4.6.4.5.4.|6.4.5.4.6.4.5.4.|6...............', anzahl: 1);
  p.stimme('zeile', klang: zeilenende, pegel: -23, hall: 0.2, lage: 0.3).spiele('r:4 | r:3 A5:1 | r:4 | r:4 | r:4 | r:1 A5:1 r:2 |', v: 0.8);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.08, locker: 0.006).spiele('G2:1 r:3 | D2:1 r:1 D2:.5 E2:.5 F#2:1 | G2:1 D2:1 G2:1 B2:1 | E2:1 B2:1 C3:1 A2:1 | A2:1 E2:1 D2:1 F#2:1 | G2:1 D2:1 G2:1 r:1 |', v: 0.82);
  p.stimme('akkordeon', klang: akkordeon, pegel: -28, hall: 0.2, lage: -0.34).spiele(
      'r:4 | r:4 | r:.5 B3+D4+G4:.5 r:.5 B3+D4+G4:.5 r:.5 B3+D4+G4:.5 r:.5 B3+D4+A4:.5 | r:.5 B3+E4+G4:.5 r:.5 B3+E4+G4:.5 r:.5 C4+E4+G4:.5 r:.5 C4+E4+G4:.5 | r:.5 C4+E4+A4:.5 r:.5 C4+E4+A4:.5 r:.5 C4+D4+F#4:.5 r:.5 C4+D4+F#4:.5 | B3+D4+G4:.5 r:.5 B3+D4+G4:.5 r:.5 B3+D4+E4+G4:1.4 r:.6 |',
      v: 0.6);
  p.stimme('pfiff', linie: LinienArt.pfeifen, pegel: -21, hall: 0.36, lage: 0.08, locker: 0.012).spiele('r:4 | r:4 | G5:.5 A5:.5 B5:.5 D6:1 E6:1.5 | D6:.5 B5:.5 G5:.5 E5:1 G5:1 r:.5 | A5:.5 B5:.5 C6:.5 E6:1 D6:1 F#5:.5 | G5:.5 B5:.5 D6:.5 G6:1.9@.7 r:.6 |', v: 0.74);
  p.stimme('zither', klang: zither, pegel: -26, hall: 0.24, lage: 0.34).spiele('r:4 | r:4 | r:3 D5:.25 E5:.25 G5:.5 | r:2.5 E5:.25 G5:.25 C6:1 | r:3 F#5:.25 A5:.25 C6:.5 | r:2 G4+D5+B5:2 |', v: 0.6);
  p.stimme('rand', klang: besenTipp, pegel: -32, hall: 0.12, lage: -0.1).muster('................|................|..5...5...5...5.|..5...5...5...5.|..5...5...5.5.5.|5...............', anzahl: 1);
  p.stimme('becken', klang: beckenwirbel, pegel: -30, hall: 0.3).spiele('r:4 | r:2 A4:2 |', v: 0.55);
  return p;
}

/// Der Fall ist gelöst. Er brummt die Frage, sie pfeift die Antwort, zuletzt treffen sie sich auf demselben Ton.
Partitur fipsschluss() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 6, raum: Raum.saal, ring: false, nachklang: 2.8, samen: 5912, glanz: 1.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.28, lage: -0.24, locker: 0.012).spiele('G3:.5 Ab3:.5 Bb3:.5 D4:1 Db4:1 r:.5 | r:4 | G3:.5 A3:.5 B3:.5 D4:1 E4:1 r:.5 | r:2 E4:.5 D4:.5 C4:1 | B3:.5 C4:.5 D4:.5 F#4:1.5 D4:1 | G4:3@.6 r:1 |', v: 0.72);
  p.stimme('pfiff', linie: LinienArt.pfeifen, pegel: -21.5, hall: 0.36, lage: 0.12, locker: 0.014).spiele('r:4 | G5:.5 A5:.5 B5:.5 D6:1 E6:1 r:.5 | r:3 G5:.5 A5:.5 | B5:1 D6:1 C6:.5 B5:.5 A5:1 | G5:.5 A5:.5 B5:.5 D6:1.5 F#5:1 | G5:3@.6 r:1 |', v: 0.7);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.08, locker: 0.008).spiele('G2:1 r:1 D2:1 r:1 | G2:1 D2:1 E2:1 B2:1 | G2:1 D2:1 C3:1 E2:1 | E2:1 B2:1 A2:1 D2:1 | G2:1 E2:1 D2:1 F#2:1 | G2:1 D2:1 G1:1 r:1 |', v: 0.78);
  p.stimme('akkordeon', klang: akkordeon, pegel: -28.5, hall: 0.24, lage: -0.34).spiele(
      'r:4 | r:1 B3+D4+G4:.5 r:1.5 B3+E4+G4:.5 r:.5 | r:1 B3+D4+G4:.5 r:1.5 C4+E4+G4:.5 r:.5 | r:1 B3+E4+G4:.5 r:1.5 C4+E4+A4:.5 r:.5 | B3+E4+G4:2 C4+D4+F#4:2 | B3+D4+G4+A4:3 r:1 |',
      v: 0.56);
  p.stimme('zither', klang: zither, pegel: -25, hall: 0.26, lage: 0.34).spiele('r:4 | r:4 | r:2.5 G4:.25 B4:.25 E5:1 | r:4 | r:3 C5:.25 D5:.25 F#5:.5 | G4+B4+D5+G5:3 r:1 |', v: 0.6);
  p.stimme('tasten', klang: schreibtaste, pegel: -29, hall: 0.08, lage: 0.22).muster('................|5...4...5...4...|5...4...5...4...|5...4...5.4.5...|5...4...5.4.5.4.|................', anzahl: 1);
  p.stimme('zeile', klang: zeilenende, pegel: -24, hall: 0.24, lage: 0.3).spiele('r:4 | r:4 | r:4 | r:4 | r:4 | r:3 A5:1 |', v: 0.7);
  return p;
}
