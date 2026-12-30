import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Jeder Spielteil außerhalb der Akten hat seine eigene Musik. Alle stecken irgendwo
// dasselbe Motiv ein (Grundton, kleine Terz, große Septime, Quinte), nur trägt es
// jedes Mal ein anderes Kostüm.

/// Das Puppenhaus: „Wer steht im Salon?“, ein Walzer in e-Moll für eine Spieluhr, die
/// jemand vor dem Schlafengehen noch einmal aufzieht. In der Mitte geht im ganzen
/// Haus das Licht an und alles steht kurz in Dur.
Partitur spielPuppenhaus() {
  final p = Partitur(tempo: 112, zaehler: 3, takte: 48, raum: Raum.zimmer, samen: 1301, glanz: 1);
  const liedA =
      'E5:1 G5:1 D#6:1 | B5:2 r:1 | E5:1 G5:1 C#6:1 | A#5:2 r:1 | B5:.5 C6:.5 B5:1 G5:1 | F#5:1 A#5:1 C#6:1 | D#6:1 B5:1 A5:1 | F#5:2 r:1 | '
      'E5:1 G5:1 D#6:1 | D6:2 B5:1 | C6:1 A5:1 E5:1 | F#5:1 A5:1 C6:1 | B5:1.5 A5:.5 G5:1 | E5:1 G5:1 C6:1 | A5:1 F#5:1 D#5:1 | E5:2 r:1 |';
  const bassA =
      'E2:1 r:2 | D2:1 r:2 | C#2:1 r:2 | C2:1 r:2 | B1:1 r:2 | F#2:1 r:2 | B1:1 r:2 | B1:1 r:1 D#2:1 | '
      'E2:1 r:2 | G#1:1 r:2 | A1:1 r:2 | D2:1 r:2 | G1:1 r:2 | C2:1 r:2 | F#1:1 r:1 B1:1 | E2:1 r:2 |';
  const akkA =
      'G3+B3+E4 G3+B3+E4 G3+B3+E4 G3+Bb3+E4 G3+B3+E4 F#3+A#3+E4 F#3+A3+D#4 F#3+A3+D#4 '
      'G3+B3+E4 G#3+B3+D4 A3+C4+E4 F#3+C4+D4 G3+B3+D4 G3+C4+E4 F#3+A3+D#4 G3+B3+E4';
  final uhr = p.stimme('spieluhr', klang: spieluhr, pegel: -21, hall: 0.34, lage: 0.12, locker: 0.006)
    ..spiele(liedA, v: 0.52)
    ..spiele(liedA, takt: 33, v: 0.56);
  // Beim zweiten Mal läuft sie langsam aus und wird rasch wieder aufgezogen.
  uhr.spiele('B4:1 E5:1 G5:1 |', takt: 32, v: 0.36);
  p.stimme('bass', klang: pizzicato, pegel: -23, hall: 0.2, locker: 0.01)
    ..spiele(bassA, v: 0.5)
    ..spiele('C2:1 r:2 | G1:1 r:2 | A1:1 r:2 | E2:1 r:2 | F#1:1 r:2 | B1:1 r:2 | E2:1 r:2 | E1:1 r:2 | A1:1 r:2 | D2:1 r:2 | G1:1 r:2 | C2:1 r:2 | F#1:1 r:2 | B1:1 r:2 | C2:1 r:2 | B1:1 r:2 |', takt: 17, v: 0.54)
    ..spiele(bassA, takt: 33, v: 0.52);
  p.stimme('finger', klang: harfe, pegel: -27, hall: 0.3, lage: -0.3, locker: 0.012)
    ..begleite(akkA, const ['1:.6@.4 2:.6@.34'], v: 0.36)
    ..begleite(akkA, const ['1:.6@.42 2:.6@.36'], takt: 33, v: 0.36);
  // Alle Lampen im Haus.
  p.stimme('celesta', klang: celesta, pegel: -22, hall: 0.36, lage: 0.25, locker: 0.01).spiele(
      'E6:1 D6:1 C6:1 | B5:2 G5:1 | C6:1 B5:1 A5:1 | G5:2 E5:1 | A5:.5 B5:.5 C6:1 E6:1 | D#6:2 B5:1 | G5:1 B5:1 E6:1 | G#5:2 r:1 | '
      'A5:1 C6:1 E6:1 | F#6:1.5 E6:.5 D6:1 | B5:1 D6:1 G6:1 | E6:2 C6:1 | A5:1 C6:1 E6:1 | D#6:1 C6:1 A5:1 | G5:1 Bb5:1 E6:1 | D#6:2 r:1 |',
      takt: 17,
      v: 0.5);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.26, lage: -0.15, locker: 0.012).begleite(
      'G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 A3+C4+E4 A3+B3+D#4 G3+B3+E4 G#3+B3+D4 A3+C4+E4 A3+C4+F#4 G3+B3+D4 G3+C4+E4 A3+C4+E4 A3+B3+D#4 G3+Bb3+E4 A3+B3+D#4', const ['0:2.6@.36 1:.8@.3 2:.8@.28'],
      takt: 17, v: 0.36);
  // Auf Strümpfen durch den Flur.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24.5, hall: 0.36, lage: -0.2, locker: 0.02).spiele(
      'r:3 | r:1 E4:1 D4:1 | C#4:2 r:1 | r:1 E4:1 D4:1 | B3:2 r:1 | r:1 C#4:1 E4:1 | D#4:2 r:1 | r:3 | '
      'r:3 | r:1 G#4:1 B4:1 | A4:2 r:1 | r:1 F#4:1 A4:1 | G4:2 r:1 | r:1 G4:1 E4:1 | F#4:1 D#4:1 B3:1 | E4:2 r:1 |',
      takt: 33,
      v: 0.44);
  p.stimme('pendel', klang: uhrtick, pegel: -33, hall: 0.18, lage: -0.42, locker: 0)
    ..muster('6..', anzahl: 48, takteJeMuster: 2, ton: 'A4')
    ..muster('..5...', anzahl: 48, takteJeMuster: 2, ton: 'E4');
  p.stimme('standuhr', klang: glockeRohr, pegel: -31, hall: 0.5, lage: 0.45, locker: 0).spiele('E5:3 | r:3 | r:3 | r:3 |', takt: 17, v: 0.34);
  return p;
}

/// Das Rätselkabinett: „Lauter kleine Schubladen“, fünf Schläge je Takt, weil im
/// Schrank immer eine Lade zu viel ist. Der Bass zählt, Vibraphon und Celesta ziehen
/// auf und schieben wieder zu.
Partitur spielKabinett() {
  final p = Partitur(tempo: 118, zaehler: 5, takte: 32, raum: Raum.zimmer, samen: 1302, glanz: 0.8);
  const bassA =
      'A1:1.5 E2:.5 A2:1 G2:1 E2:1 | A1:1.5 E2:.5 A2:1 C3:1 B2:1 | D2:1.5 A2:.5 D3:1 C3:1 A2:1 | A1:1.5 E2:.5 A2:1 G2:1 E2:1 | '
      'F1:1.5 C2:.5 F2:1 A2:1 C3:1 | F#1:1.5 C2:.5 F#2:1 A2:1 C3:1 | E2:1.5 B1:.5 E2:1 G#2:1 B2:1 | E2:1 D2:1 B1:1 G#1:1 E1:1 |';
  const liedA =
      'r:1 A4:.5 C5:.5 G#5:1.5 E5:.5 r:1 | r:5 | r:1 D5:.5 F5:.5 A5:1 G#5:.5 A5:.5 F5:1 | E5:3 r:2 | '
      'r:1 C5:.5 F5:.5 A5:1.5 G5:.5 F5:1 | D#5:.5 F#5:.5 A5:1 C6:1.5 r:1.5 | B5:1 G#5:.5 E5:.5 D5:1 B4:1 G#4:1 | E5:2 r:3 |';
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.16, locker: 0.008)
    ..spiele(bassA, v: 0.56)
    ..spiele(bassA, takt: 9, v: 0.56)
    ..spiele('F1:1.5 C2:.5 F2:1 C2:1 A1:1 | G1:1.5 D2:.5 G2:1 D2:1 B1:1 | E2:1.5 B1:.5 E2:1 B1:1 G1:1 | A1:1.5 E2:.5 A2:1 E2:1 C2:1 | D2:1.5 A1:.5 D2:1 F2:1 A2:1 | B1:1.5 F#2:.5 B2:1 A2:1 D#2:1 | E2:2.5 r:2.5 | E1:1 E2:1 r:3 |', takt: 17, v: 0.52)
    ..spiele(bassA, takt: 25, v: 0.58);
  p.stimme('vibraphon', klang: vibraphon, pegel: -22, hall: 0.3, lage: -0.2, locker: 0.01, nach: (b) => b.tremolo(5, 0.25))
    ..spiele(liedA, v: 0.54)
    ..spiele(liedA, takt: 9, v: 0.5)
    ..spiele(liedA, takt: 25, v: 0.56);
  // Die Lade daneben antwortet. Beim zweiten Mal fällt sie dem Vibraphon ins Wort.
  p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.34, lage: 0.35, locker: 0.008)
    ..spiele('r:5 | r:1 E6:.5 G#6:.5 C6:.5 B5:.5 A5:1 r:1 | r:5 | r:2 E6:.5 D6:.5 C6:.5 B5:.5 A5:1 | r:5 | r:5 | r:5 | r:2 E6:.5 D6:.5 B5:.5 G#5:.5 E5:1 |', v: 0.4)
    ..spiele('r:3 E6:.5 G#6:.5 r:1 | r:1 E6:.5 G#6:.5 C6:.5 B5:.5 A5:1 r:1 | r:3.5 F6:.5 E6:.5 D6:.5 | r:2 E6:.5 D6:.5 C6:.5 B5:.5 A5:1 | r:3.5 A5:.5 C6:.5 F6:.5 | r:3.5 A5:.5 C6:.5 F#6:.5 | r:3 G#6:1 E6:1 | r:2 E6:.5 D6:.5 B5:.5 G#5:.5 E5:1 |', takt: 9, v: 0.42)
    ..spiele('r:5 | r:1 E6:.5 G#6:.5 C6:.5 B5:.5 A5:1 r:1 | r:5 | r:2 E6:.5 D6:.5 C6:.5 B5:.5 A5:1 | r:5 | r:5 | r:5 | r:1 B5:.5 D6:.5 G#6:3 |', takt: 25, v: 0.42);
  // Ganz unten liegt ein Brief.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.32, lage: 0.05, locker: 0.02).spiele(
      'A4:2 C5:1 F5:2 | D5:1.5 C5:.5 B4:1 G4:2 | B4:1 E5:1 G5:1 F#5:1 E5:1 | C5:3 r:2 | D5:1 F5:1 A5:1 G5:1 F5:1 | D#5:1.5 F#5:.5 A5:1 B5:2 | G#5:2 E5:1 B4:2 | r:5 |', takt: 17, v: 0.52);
  p.stimme('harfe', klang: harfe, pegel: -26.5, hall: 0.36, lage: -0.35, locker: 0.01)
    ..zerlege('F3+A3+C4+F4 G3+B3+D4+G4 E3+G3+B3+E4 A3+C4+E4+A4 D3+F3+A3+D4 D#3+F#3+A3+B3 E3+G#3+B3+E4', '0123454321', takt: 17, v: 0.36, halten: 1.6)
    ..spiele('r:1 E4:.5 G#4:.5 B4:.5 D5:.5 E5:.5 G#5:.5 B5:1 |', takt: 24, v: 0.34);
  p.stimme('akkorde', klang: filzklavier, pegel: -27, hall: 0.24, lage: -0.1, locker: 0.012).begleite(
      'G3+C4+E4 G3+C4+E4 F3+A3+C4 G3+C4+E4 A3+C4+E4 A3+C4+D#4 G#3+B3+D4 G#3+B3+D4 G3+C4+E4 G3+C4+E4 F3+A3+C4 G3+C4+E4 A3+C4+E4 A3+C4+D#4 G#3+B3+D4 G#3+B3+D4', const ['1.5:.4@.4 3:.8@.36'], v: 0.34);
  p.stimme('holz', klang: randschlag, pegel: -31, hall: 0.2, lage: 0.3, locker: 0.004)
    ..muster('6..4..5.4.', anzahl: 16)
    ..muster('5.....4...', takt: 17, anzahl: 6)
    ..muster('6..4..5.4.', takt: 25, anzahl: 7);
  p.stimme('besen', klang: besenTipp, pegel: -34, hall: 0.12, lage: -0.25, locker: 0.004).muster('..5..5..5.', takt: 9, anzahl: 24);
  return p;
}

/// Der Laternenbote: „Redaktionsschluss um sechs“, ein schneller Swing in F-Dur. Die
/// Schreibmaschine spielt das Schlagzeug, und am Zeilenende klingelt sie. Dann blättert
/// jemand auf Seite drei, zu den Polizeinachrichten, und es wird für sechzehn Takte Moll.
Partitur spielZeitung() {
  final p = Partitur(tempo: 144, zaehler: 4, takte: 48, swing: 0.62, raum: Raum.zimmer, samen: 1303, glanz: 0.4);
  const bassA = 'F2:1 A2:1 C3:1 A2:1 | D2:1 F#2:1 A2:1 F#2:1 | G2:1 Bb2:1 D3:1 Bb2:1 | C2:1 E2:1 G2:1 E2:1 | F2:1 A2:1 C3:1 A2:1 | Bb1:1 D2:1 F2:1 Ab2:1 | C2:1 A1:1 C2:1 E2:1 | F2:1 C2:1 F2:1 r:1 |';
  const bassB = 'A1:1 C#2:1 E2:1 G2:1 | A2:1 G2:1 E2:1 C#2:1 | D2:1 F#2:1 A2:1 C3:1 | D3:1 C3:1 A2:1 F#2:1 | G2:1 B2:1 D3:1 F3:1 | G2:1 F2:1 D2:1 B1:1 | C2:1 E2:1 G2:1 Bb2:1 | C3:1 Bb2:1 G2:1 E2:1 |';
  const akkA = 'A3+C4+D4 F#3+A3+C4 F3+Bb3+D4 E3+Bb3+D4 A3+C4+D4 Ab3+D4+F4 A3+C4+F4/Bb3+C4+E4 A3+C4+F4';
  const akkB = 'G3+C#4+E4 G3+C#4+E4 F#3+C4+E4 F#3+C4+E4 F3+B3+E4 F3+B3+D4 E3+Bb3+D4 E3+Bb3+D4';
  const liedA =
      'C5:.5 D5:.5 F5:.5 A5:1 F5:.5 D5:1 | C5:.5 A4:.5 F#4:.5 A4:1.5 r:1 | D5:.5 Bb4:.5 G4:.5 Bb4:1 D5:.5 F5:1 | E5:.5 D5:.5 Bb4:.5 G4:1.5 r:1 | '
      'C5:.5 D5:.5 F5:.5 A5:1 C6:.5 A5:1 | Ab5:.5 F5:.5 D5:.5 Bb4:1.5 r:1 | A4:.5 C5:.5 F5:.5 E5:.5 D5:.5 Bb4:.5 G4:.5 E4:.5 | F4:1.5 r:2.5 |';
  const liedB =
      'E5:1.5 C#5:.5 A4:1 r:1 | G5:.5 F5:.5 E5:.5 C#5:.5 A4:1 r:1 | F#5:1.5 D5:.5 A4:1 r:1 | A5:.5 G5:.5 F#5:.5 D5:.5 A4:1 r:1 | '
      'B5:1 G5:.5 F5:1.5 D5:1 | B4:.5 D5:.5 F5:.5 G5:1.5 r:1 | Bb5:.5 G5:.5 E5:.5 C5:.5 Bb4:1 r:1 | C5:.5 D5:.5 E5:.5 G5:.5 Bb5:1 r:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08, locker: 0.006)
    ..spiele(bassA, v: 0.64)
    ..spiele(bassA, takt: 9, v: 0.66)
    ..spiele('F2:1 r:1 C2:1 r:1 | Db2:1 r:1 C2:1 r:1 | F2:1 r:1 C2:1 r:1 | Db2:1 r:1 C2:1 r:1 | Bb1:1 r:1 F2:1 r:1 | Db2:1 r:1 Bb1:1 r:1 | G1:1 r:1 Db2:1 r:1 | C2:1 r:1 C2:1 r:1 |', takt: 17, v: 0.56)
    ..spiele('F2:1 r:1 C2:1 r:1 | Db2:1 r:1 C2:1 r:1 | F2:1 r:1 C2:1 r:1 | Db2:1 r:1 C2:1 r:1 | Bb1:1 r:1 F2:1 r:1 | Db2:1 r:1 Bb1:1 r:1 | C2:1 E2:1 G2:1 Bb2:1 | C3:1 G2:1 E2:1 C2:1 |', takt: 25, v: 0.58)
    ..spiele(bassB, takt: 33, v: 0.68)
    ..spiele(bassA, takt: 41, v: 0.7);
  p.stimme('klavier', klang: barklavier, pegel: -25, hall: 0.18, lage: -0.25, locker: 0.008)
    ..begleite(akkA, const ['1:.35@.5 3:.35@.46'], v: 0.46)
    ..begleite(akkA, const ['1:.35@.5 2.5:.3@.4 3.5:.3@.44', '1:.35@.5 3:.35@.46'], takt: 9, v: 0.46)
    ..begleite(akkB, const ['.5:.8@.5 2.5:.8@.46'], takt: 33, v: 0.48)
    ..begleite(akkA, const ['1:.35@.54 3:.35@.5'], takt: 41, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.26, lage: 0.15, locker: 0.012)
    ..spiele(liedA, takt: 9, v: 0.62)
    ..spiele(liedB, takt: 33, v: 0.64)
    ..spiele(liedA, takt: 41, v: 0.66);
  // Seite drei: Diebstahl, Einbruch, eine entlaufene Gans.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.3, lage: -0.1, locker: 0.014).spiele(
      'F3:.5 Ab3:.5 E4:1.5 C4:.5 r:1 | r:4 | F3:.5 Ab3:.5 Db4:1.5 C4:.5 r:1 | r:4 | Bb3:.5 Db4:.5 F4:1 E4:.5 Db4:.5 Bb3:1 | Ab3:1 G3:.5 F3:.5 Db3:1 r:1 | G3:.5 Bb3:.5 Db4:.5 E4:1 Db4:.5 Bb3:1 | C4:2 r:2 | '
      'F3:.5 Ab3:.5 E4:1.5 C4:.5 r:1 | r:4 | F3:.5 Ab3:.5 Db4:1.5 C4:.5 r:1 | r:4 | Bb3:.5 Db4:.5 F4:1 Ab4:.5 F4:.5 Db4:1 | Bb3:1 Ab3:.5 G3:.5 F3:1 r:1 | E3:1 G3:1 Bb3:1 Db4:1 | C4:2 r:2 |',
      takt: 17,
      v: 0.6);
  p.stimme('zupfer', klang: pizzicato, pegel: -26, hall: 0.24, lage: 0.35, locker: 0.01).begleite(
      'Ab3+C4 Ab3+Db4 Ab3+C4 Ab3+Db4 Db4+F4 Db4+F4 Db4+E4 E3+Bb3 Ab3+C4 Ab3+Db4 Ab3+C4 Ab3+Db4 Db4+F4 Db4+F4 E4+Bb4 E4+Bb4', const ['1:.4@.44 3:.4@.4'], takt: 17, v: 0.4);
  p.stimme('gans', linie: LinienArt.trompete, pegel: -25.5, hall: 0.3, lage: 0.45, locker: 0.012).spiele('r:4 | r:2 C5:.25 r:.25 C5:.25 r:.25 Ab4:.5 r:.5 | r:4 | r:2 C5:.25 r:.25 Db5:.25 r:.25 C5:.5 r:.5 |', takt: 17, v: 0.5);
  // Elf Finger, und einer sucht noch das Q.
  p.stimme('maschine', klang: schreibtaste, pegel: -27.5, hall: 0.12, lage: 0.4, locker: 0.004)
    ..muster('6.565.56 6565.5.. 6.565.56 65656...', anzahl: 16, takteJeMuster: 4)
    ..muster('5...4... 5.44.... 5...4... 5.444...', takt: 17, anzahl: 16, takteJeMuster: 4)
    ..muster('6.565.56 6565.5.. 6.565.56 65656...', takt: 33, anzahl: 16, takteJeMuster: 4);
  p.stimme('zeilenende', klang: zeilenende, pegel: -31, hall: 0.2, lage: 0.42, locker: 0)
    ..spiele('r:4 | r:4 | r:4 | r:2.5 A4:1.5 | r:4 | r:4 | r:4 | r:2.5 A4:1.5 | r:4 | r:4 | r:4 | r:2.5 A4:1.5 | r:4 | r:4 | r:4 | r:2.5 A4:1.5 |', v: 0.6)
    ..spiele('r:4 | r:4 | r:4 | r:2.5 A4:1.5 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:2.5 A4:1.5 | r:4 | r:4 | r:4 | r:2.5 A4:1.5 |', takt: 33, v: 0.6);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.1, lage: -0.15, locker: 0.004)
    ..muster('..6...6.', takt: 9, anzahl: 8)
    ..muster('..6...6.', takt: 33, anzahl: 16);
  p.stimme('hihat', klang: hihatFuss, pegel: -36, hall: 0.08, lage: -0.3, locker: 0.003).muster('.5.5', anzahl: 48);
  return p;
}

/// Das falsche Alibi: „Ganz woanders gewesen“. Ein Bass auf Zehenspitzen, und alle am
/// Tisch schnippen mit. Die Trompete erzählt, wo sie war, die Klarinette erzählt
/// dasselbe und irrt sich jedes Mal in genau einem Ton.
Partitur spielAlibi() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 32, swing: 0.64, raum: Raum.zimmer, samen: 1304);
  const gang = 'C2:1.5 C2:.5@.4 G2:1 C2:1 | Bb1:1.5 Bb1:.5@.4 F2:1 Bb1:1 | A1:1.5 A1:.5@.4 E2:1 A1:1 | Ab1:1 G1:1 B1:1 D2:1 | ';
  p.stimme('bass', klang: kontrabass, pegel: -20.5, hall: 0.1, locker: 0.008)
    ..spiele('$gang$gang', v: 0.66)
    ..spiele('$gang$gang', takt: 9, v: 0.68)
    ..spiele('F1:1 Ab1:1 C2:1 Eb2:1 | F2:1 Eb2:1 C2:1 Ab1:1 | C2:1 Eb2:1 G2:1 Bb2:1 | C3:1 Bb2:1 G2:1 Eb2:1 | D2:1 F2:1 Ab2:1 C3:1 | G1:1 B1:1 D2:1 F2:1 | Eb2:1 D2:1 C2:1 Bb1:1 | Ab1:1 G1:1 r:2 |', takt: 17, v: 0.68)
    ..spiele('$gang C2:1.5 C2:.5@.4 G2:1 C2:1 | Bb1:1.5 Bb1:.5@.4 F2:1 Bb1:1 | Ab1:1 G1:1 B1:1 D2:1 | C2:1 r:1 G1:1 B1:1 |', takt: 25, v: 0.68);
  p.stimme('schnipsen', klang: schnipsen, pegel: -29, hall: 0.18, lage: -0.35, locker: 0.012).muster('.6.6', anzahl: 32);
  p.stimme('nachbarn', klang: schnipsen, pegel: -33, hall: 0.24, lage: 0.4, locker: 0.026).muster('.5.5', takt: 5, anzahl: 28);
  p.stimme('vibraphon', klang: vibraphon, pegel: -23, hall: 0.32, lage: 0.25, locker: 0.01, nach: (b) => b.tremolo(5.4, 0.35))
    ..spiele('r:1 C5:.5 Eb5:.5 B5:1 G5:1 | r:4 | r:1 C5:.5 Eb5:.5 A5:1 Gb5:1 | F5:.5 Eb5:.5 D5:.5 B4:.5 G4:1 r:1 | r:1 C5:.5 Eb5:.5 B5:1 G5:1 | r:4 | r:1 C5:.5 Eb5:.5 A5:1 Gb5:1 | F5:.5 Eb5:.5 D5:.5 C5:.5 B4:1 r:1 |', v: 0.5)
    ..begleite('Eb4+G4+B4 D4+F4+A4 C4+Eb4+Gb4 C4+F4+B4 Eb4+G4+B4 D4+F4+A4 C4+Eb4+Gb4 B3+F4+Ab4', const ['1.5:1@.36', '.5:.8@.34 2.5:.8@.32'], takt: 9, v: 0.34)
    ..spiele('r:1 C5:.5 Eb5:.5 B5:1 G5:1 | r:4 | r:1 C5:.5 Eb5:.5 A5:1 Gb5:1 | r:4 | r:1 C5:.5 Eb5:.5 B5:1 G5:1 | r:4 | F5:.5 Eb5:.5 D5:.5 B4:.5 G4:1 Ab4:.5 B4:.5 | C5:1 r:3 |', takt: 25, v: 0.52);
  // Er sagt es. Sie sagt es auch, fast genauso.
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -21.5, hall: 0.3, lage: -0.3, locker: 0.016)
    ..spiele('G4:.5 C5:.5 Eb5:1 D5:.5 C5:.5 r:1 | r:4 | Eb5:.5 D5:.5 C5:.5 A4:.5 Gb4:1 r:1 | r:4 | G4:.5 C5:.5 Eb5:.5 G5:1 F5:.5 Eb5:1 | r:4 | C5:.5 Eb5:.5 Gb5:.5 A5:1 Gb5:.5 r:1 | r:4 |', takt: 9, v: 0.6)
    ..spiele('Ab4:1 C5:1 F5:1.5 Eb5:.5 | C5:1.5 Ab4:.5 F4:1 r:1 | G4:1 Bb4:1 Eb5:1.5 D5:.5 | C5:1.5 Bb4:.5 G4:1 r:1 | F5:.5 Eb5:.5 D5:.5 C5:.5 Ab4:1 F4:1 | D5:.5 B4:.5 G4:.5 F4:.5 D4:1 r:1 | r:4 | r:4 |', takt: 17, v: 0.6);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.3, lage: 0.35, locker: 0.02)
    ..spiele('r:4 | G4:.5 C5:.5 E5:1 D5:.5 C5:.5 r:1 | r:4 | Eb5:.5 D5:.5 C5:.5 A4:.5 G4:1 r:1 | r:4 | G4:.5 C5:.5 Eb5:.5 Gb5:1 F5:.5 Eb5:1 | r:4 | C5:.5 Eb5:.5 Gb5:.5 Ab5:1 Gb5:.5 r:1 |', takt: 9, v: 0.56)
    ..spiele('r:4 | r:2 F4:.5 Ab4:.5 B4:1 | r:4 | r:2 G4:.5 Bb4:.5 Db5:1 | r:4 | r:4 | G5:.5 F5:.5 Eb5:.5 D5:.5 C5:.5 Bb4:.5 Ab4:.5 G4:.5 | F#4:.5 G4:.5 r:3 |', takt: 17, v: 0.54);
  p.stimme('epiano', klang: epiano, pegel: -27, hall: 0.24, lage: 0.05, locker: 0.012, nach: (b) => b.tremolo(4.6, 0.25))
    ..begleite('Ab3+C4+Eb4+G4 Ab3+C4+Eb4+G4 G3+Bb3+Eb4 G3+Bb3+Eb4 Ab3+C4+F4 F3+B3+D4 G3+C4+Eb4 r', const ['0:1.4@.4 1.5:2@.34'], takt: 17, v: 0.36)
    ..begleite('G3+B3+Eb4 G3+A3+D4 Gb3+A3+Eb4 F3+Ab3+B3+Eb4 G3+B3+Eb4 G3+A3+D4 F3+Ab3+B3+Eb4 G3+B3+Eb4', const ['1.5:1@.34'], takt: 25, v: 0.34);
  p.stimme('besen', klang: besenKreis, pegel: -35, hall: 0.1, locker: 0.004).muster('5.5.', takt: 9, anzahl: 24, dauer: 0.9);
  // Jemand räuspert sich mit dem Kontrabassbogen: Pause, bitte einmal genau überlegen.
  p.stimme('rand', klang: randschlag, pegel: -33, hall: 0.16, lage: 0.1, locker: 0.004).muster('...5..5.', takt: 17, anzahl: 6);
  return p;
}

/// Der Augenzeuge: „Drei Sekunden Fenster“. Ein Zug in d-Moll, der nicht hält. Jemand
/// auf dem Bahnsteig pfeift, das Akkordeon sitzt drinnen im Speisewagen, und beide
/// hören einander nur, solange die Wagen vorbeifahren.
Partitur spielAugenzeuge() {
  final p = Partitur(tempo: 138, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1305, glanz: 0.5);
  const bassA = 'D2:1 A2:1 D2:1 A2:1 | D2:1 A2:1 F2:1 A2:1 | G1:1 D2:1 G1:1 D2:1 | G1:1 D2:1 Bb1:1 D2:1 | A1:1 E2:1 A1:1 E2:1 | A1:1 E2:1 C#2:1 E2:1 | D2:1 A2:1 F2:1 A2:1 | A1:1 G2:1 E2:1 C#2:1 |';
  const bassB = 'F2:1 C2:1 F2:1 C2:1 | C2:1 G2:1 E2:1 C2:1 | F2:1 C2:1 A1:1 C2:1 | D2:1 A2:1 F#2:1 D2:1 | G1:1 D2:1 Bb1:1 G1:1 | A1:1 F2:1 D2:1 A1:1 | A1:1 E2:1 C#2:1 A1:1 | D2:1 A1:1 D2:1 r:1 |';
  const akkA = 'A3+D4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+D4+G4 G3+C#4+E4 G3+C#4+E4 A3+D4+F4 G3+C#4+E4';
  const akkB = 'A3+C4+F4 Bb3+C4+E4 A3+C4+F4 A3+C4+F#4 Bb3+D4+G4 A3+D4+F4 G3+C#4+E4 A3+D4+F4';
  const pfiff =
      'D5:.5 F5:.5 C#6:1.5 A5:.5 F5:1 | D5:.5 F5:.5 A5:2 r:1 | Bb5:1 A5:.5 G5:.5 D5:1 G5:1 | Bb5:.5 A5:.5 G5:1 r:2 | '
      'C#5:.5 E5:.5 G5:1 Bb5:1 A5:1 | G5:.5 F5:.5 E5:1 C#5:1 E5:1 | D5:.5 F5:.5 A5:1 D6:1.5 r:.5 | A5:1 G5:.5 E5:.5 C#5:1 r:1 |';
  const wagen =
      'A4:1.5 C5:.5 F5:1 A5:1 | G5:1.5 E5:.5 C5:1 r:1 | F5:.5 E5:.5 F5:.5 A5:.5 C6:1 A5:1 | F#5:2 D5:1 r:1 | '
      'G5:1 Bb5:1 D6:1 Bb5:1 | A5:1 F5:1 D5:1 F5:1 | E5:.5 F5:.5 G5:.5 Bb5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 | D5:2 r:2 |';
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.1, locker: 0.006)
    ..spiele(bassA, v: 0.6)
    ..spiele(bassA, takt: 9, v: 0.62)
    ..spiele(bassB, takt: 17, v: 0.64)
    ..spiele(bassB, takt: 25, v: 0.64)
    // Der letzte Wagen ist durch: Nur die Schienen summen noch.
    ..spiele('D2:4 | r:4 | G1:4 | r:4 | A1:4 | r:4 | D2:2 A1:2 | A1:1 G2:1 E2:1 C#2:1 |', takt: 33, v: 0.44)
    ..spiele(bassA, takt: 41, v: 0.64);
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -22.5, hall: 0.4, lage: -0.3, locker: 0.018)
    ..spiele(pfiff, takt: 9, v: 0.5)
    ..spiele('r:4 | r:4 | D5:.5 F5:.5 C#6:1.5 r:1.5 | r:4 | r:4 | r:4 | A5:.5 D6:.5 F6:1.5 r:1.5 | r:4 |', takt: 33, v: 0.4)
    ..spiele(pfiff, takt: 41, v: 0.52);
  p.stimme('akkordeon', klang: akkordeon, pegel: -23, hall: 0.24, lage: 0.25, locker: 0.012)
    ..spiele(wagen, takt: 17, v: 0.56)
    ..spiele(wagen, takt: 25, v: 0.58, laenge: 0.92)
    ..spiele('A4:4 | F4:4 | G4:4 | D4:4 | E4:4 | C#4:4 | D4:4 | C#4:3 r:1 |', takt: 33, v: 0.32);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -26, hall: 0.12, lage: -0.2, locker: 0.006)
    ..begleite(akkA, const ['1:.4@.5 3:.4@.5'], v: 0.46)
    ..begleite(akkA, const ['1:.4@.5 3:.4@.5'], takt: 9, v: 0.46)
    ..begleite(akkB, const ['1:.4@.5 2.5:.3@.4 3:.4@.5'], takt: 17, v: 0.48)
    ..begleite(akkB, const ['1:.4@.52 2.5:.3@.42 3:.4@.52'], takt: 25, v: 0.48)
    ..begleite(akkA, const ['1:.4@.52 3:.4@.52'], takt: 41, v: 0.48);
  p.stimme('mandoline', klang: mandoline, pegel: -26, hall: 0.26, lage: 0.42, locker: 0.01).spiele(
      'r:2 C6:.5 A5:.5 F5:1 | r:4 | r:4 | r:2 A5:.5 F#5:.5 D5:1 | r:4 | r:2 F5:.5 A5:.5 D6:1 | r:4 | r:2 D5:.5 F5:.5 A5:1 |', takt: 25, v: 0.44);
  // Schwelle, Schwelle, Stoß.
  p.stimme('raeder', klang: besenTipp, pegel: -30, hall: 0.1, lage: 0.1, locker: 0.003)
    ..muster('7.36.537', anzahl: 32)
    ..muster('5.24.325', takt: 33)
    ..muster('3.12.213', takt: 34)
    ..muster('3.24.325', takt: 40)
    ..muster('7.36.537', takt: 41, anzahl: 8);
  p.stimme('schienen', klang: gleisstoss, pegel: -30, hall: 0.12, lage: -0.1, locker: 0.004)
    ..muster('6.......', anzahl: 32, takteJeMuster: 2)
    ..muster('3.......', takt: 33, anzahl: 6, takteJeMuster: 2)
    ..muster('6.......', takt: 41, anzahl: 8, takteJeMuster: 2);
  p.stimme('summen', klang: gedaempfteStreicher, pegel: -31, hall: 0.4, lage: -0.35).spiele('D3+A3+F4:8 | D3+Bb3+G4:8 | E3+A3+G4:8 | D3+A3+F4:7 r:1 |', takt: 33, v: 0.3);
  p.stimme('lok', klang: dampfpfeife, pegel: -34, hall: 0.6, lage: 0.5, locker: 0).spiele('r:4 | r:4 | r:4 | r:1.5 D5:.5 r:.25 D5:1.25 r:.5 |', takt: 5, v: 0.3);
  return p;
}

/// Um die Wette: „Wer fertig ist, wird ungezogen“, ein Galopp für ein Xylophon, das
/// sich selbst überholt, zwei Fagotte und eine Trommel, die an jeder Ecke stolpert.
Partitur spielWette() {
  final p = Partitur(tempo: 172, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1306, glanz: 0.4);
  const liedA =
      'E5:.5 F5:.5 G5:.5 E5:.5 C5:.5 E5:.5 G5:.5 C6:.5 | B5:.5 A5:.5 G5:.5 F5:.5 E5:1 r:1 | D5:.5 E5:.5 F5:.5 D5:.5 B4:.5 D5:.5 F5:.5 A5:.5 | G5:.5 F5:.5 E5:.5 D5:.5 C5:1 r:1 | '
      'E5:.5 F5:.5 G5:.5 E5:.5 C5:.5 E5:.5 G5:.5 C6:.5 | D6:.5 C6:.5 A5:.5 F#5:.5 D5:1 r:1 | G5:.5 A5:.5 B5:.5 G5:.5 D5:.5 F5:.5 A5:.5 B5:.5 | C6:1 G5:.5 E5:.5 C5:1 r:1 |';
  const liedB =
      'A5:.5 G#5:.5 A5:.5 C6:.5 E6:1 r:1 | D6:.5 C6:.5 B5:.5 A5:.5 G#5:1 r:1 | A5:.5 G#5:.5 A5:.5 C6:.5 F6:1 r:1 | E6:.5 D6:.5 C6:.5 B5:.5 A5:1 r:1 | '
      'D6:.5 C#6:.5 D6:.5 F6:.5 A5:.5 D6:.5 F5:.5 A5:.5 | C6:.5 B5:.5 C6:.5 E6:.5 G5:.5 C6:.5 E5:.5 G5:.5 | F#5:.5 A5:.5 C6:.5 D6:.5 C6:.5 A5:.5 F#5:.5 D5:.5 | G5:1 G5:.5 G5:.5 G5:1 r:1 |';
  const bassA = 'C2:1 r:1 G1:1 r:1 | C2:1 r:1 E2:1 r:1 | G1:1 r:1 D2:1 r:1 | C2:1 r:1 G1:1 r:1 | C2:1 r:1 G1:1 r:1 | D2:1 r:1 F#2:1 r:1 | G1:1 r:1 G1:1 r:1 | C2:1 G1:1 C2:1 r:1 |';
  const bassB = 'A1:1 r:1 E2:1 r:1 | E2:1 r:1 B1:1 r:1 | F1:1 r:1 C2:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 A1:1 r:1 | C2:1 r:1 G1:1 r:1 | D2:1 r:1 F#2:1 r:1 | G1:1 G1:.5 G1:.5 G1:1 r:1 |';
  const akkA = 'G3+C4+E4 G3+C4+E4 F3+B3+D4 G3+C4+E4 G3+C4+E4 F#3+C4+D4 F3+B3+D4 G3+C4+E4';
  const akkB = 'A3+C4+E4 G#3+B3+E4 A3+C4+F4 A3+C4+E4 A3+D4+F4 G3+C4+E4 F#3+C4+D4 G3+B3+D4';
  p.stimme('xylophon', klang: xylophon, pegel: -21, hall: 0.18, lage: 0.18, locker: 0.004)
    ..spiele(liedA, v: 0.62)
    ..spiele(liedB, takt: 9, v: 0.64)
    ..spiele(liedA, takt: 17, v: 0.66)
    // Dieselbe Strecke in Moll und einen Ton höher: Hier liegt jemand hinten.
    ..spiele(
        'r:2 D5:.5 F5:.5 C#6:1 | A5:.5 F5:.5 D5:1 r:2 | r:2 D5:.5 F5:.5 B5:1 | G#5:.5 F5:.5 D5:1 r:2 | r:2 D5:.5 G5:.5 Bb5:1 | A5:.5 G5:.5 E5:.5 C#5:.5 A4:1 r:1 | D5:.5 E5:.5 F5:.5 G5:.5 A5:.5 B5:.5 C#6:.5 D6:.5 | D#6:.5 D6:.5 C6:.5 B5:.5 A5:.5 G5:.5 F5:.5 D5:.5 |',
        takt: 25,
        v: 0.6)
    ..spiele(liedB, takt: 33, v: 0.68)
    ..spiele(liedA, takt: 41, v: 0.7);
  p.stimme('bass', linie: LinienArt.fagott, pegel: -22, hall: 0.12, lage: -0.12, locker: 0.006)
    ..spiele(bassA, um: 12, v: 0.6, laenge: 0.6)
    ..spiele(bassB, takt: 9, um: 12, v: 0.6, laenge: 0.6)
    ..spiele(bassA, takt: 17, um: 12, v: 0.62, laenge: 0.6)
    ..spiele('D2:1 r:1 A1:1 r:1 | D2:1 r:1 F2:1 r:1 | B1:1 r:1 F2:1 r:1 | E2:1 r:1 G#1:1 r:1 | G1:1 r:1 D2:1 r:1 | A1:1 r:1 C#2:1 r:1 | D2:1 r:1 A1:1 r:1 | G1:1 A1:1 B1:1 r:1 |', takt: 25, um: 12, v: 0.58, laenge: 0.6)
    ..spiele(bassB, takt: 33, um: 12, v: 0.64, laenge: 0.6)
    ..spiele(bassA, takt: 41, um: 12, v: 0.66, laenge: 0.6);
  p.stimme('kontrabass', klang: pizzicato, pegel: -23.5, hall: 0.1, locker: 0.006)
    ..spiele(bassA, v: 0.56)
    ..spiele(bassB, takt: 9, v: 0.56)
    ..spiele(bassA, takt: 17, v: 0.58)
    ..spiele(bassB, takt: 33, v: 0.6)
    ..spiele(bassA, takt: 41, v: 0.62);
  p.stimme('klavier', klang: barklavier, pegel: -25.5, hall: 0.14, lage: -0.28, locker: 0.006)
    ..begleite(akkA, const ['1:.3@.5 3:.3@.5'], v: 0.46)
    ..begleite(akkB, const ['1:.3@.5 3:.3@.5'], takt: 9, v: 0.46)
    ..begleite(akkA, const ['1:.3@.52 3:.3@.52'], takt: 17, v: 0.48)
    ..begleite('A3+D4+F4 A3+D4+F4 G#3+B3+D4 G#3+B3+D4 Bb3+D4+G4 G3+C#4+E4 A3+D4+F4 F3+B3+D4', const ['1:.3@.4 3:.3@.4'], takt: 25, v: 0.38)
    ..begleite(akkB, const ['1:.3@.54 3:.3@.54'], takt: 33, v: 0.5)
    ..begleite(akkA, const ['1:.3@.56 3:.3@.56'], takt: 41, v: 0.52);
  // Wer führt, dreht sich um und winkt.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.22, lage: 0.35, locker: 0.01)
    ..spiele('G5:4 | r:4 | F5:4 | E5:2 r:2 | G5:4 | F#5:3 r:1 | F5:2 D5:2 | E5:1 r:3 |', takt: 17, v: 0.46)
    ..spiele('r:4 | r:2 A5:.25 B5:.25 A5:.5 r:1 | r:4 | r:2 G#5:.25 A5:.25 G#5:.5 r:1 | r:4 | r:4 | r:4 | r:4 |', takt: 25, v: 0.5)
    ..spiele('E6:2 C6:1 G5:1 | E6:1 D6:1 C6:1 r:1 | D6:2 B5:1 G5:1 | C6:2 r:2 | E6:2 C6:1 G5:1 | F#6:1 E6:1 D6:1 r:1 | F6:1 D6:1 B5:1 G5:1 | C6:1 r:3 |', takt: 41, v: 0.5);
  p.stimme('trommel', klang: kleinetrommel, pegel: -27.5, hall: 0.12, lage: 0.05, locker: 0.004)
    ..muster('..5...5...5...55 ..5...5...5.5555', anzahl: 24, takteJeMuster: 2)
    ..muster('..4...4...4...4.', takt: 25, anzahl: 7)
    ..muster('4444555566667788', takt: 32)
    ..muster('..6...6...6...66 ..6...6...6.6666', takt: 33, anzahl: 16, takteJeMuster: 2);
  p.stimme('pauke', klang: grossetrommel, pegel: -27, hall: 0.08, locker: 0.003)
    ..muster('6.6.', anzahl: 24)
    ..muster('6.6.', takt: 33, anzahl: 16);
  p.stimme('becken', klang: becken, pegel: -34, hall: 0.2, lage: 0.4, locker: 0).muster('6.......', takt: 33, anzahl: 16, takteJeMuster: 8);
  p.stimme('stolpern', klang: randschlag, pegel: -30, hall: 0.14, lage: -0.45, locker: 0.004)
    ..spiele('r:4 | r:3 A4:.25 A4:.25 A4:.5 | r:4 | r:3 A4:.25 A4:.25 A4:.5 |', takt: 1, v: 0.6)
    ..spiele('r:4 | r:3 A4:.25 A4:.25 A4:.5 | r:4 | r:3 A4:.25 A4:.25 A4:.5 |', takt: 25, v: 0.6);
  return p;
}

const _buntA =
    'D5:.5 r:.5 F5:.5 D5:.5 Bb4:.5 D5:1 F5:.5 | A5:1.5 F5:.5 D5:1 r:1 | Eb5:.5 r:.5 G5:.5 Eb5:.5 C5:.5 Eb5:1 G5:.5 | F5:1.5 Eb5:.5 C5:1 r:1 | '
    'D5:.5 r:.5 F5:.5 D5:.5 Bb4:.5 D5:1 F5:.5 | Bb5:1.5 Ab5:.5 F5:1 D5:1 | Eb5:.5 G5:.5 F5:.5 Eb5:.5 D5:.5 C5:.5 A4:.5 C5:.5 | Bb4:1 F5:.5 F5:.5 Bb5:1 r:1 |';

/// Der bunte Abend: „Dieser Vorhang klemmt nur manchmal“. Sechs Leute im Graben, die
/// sich für zwölf halten: Foxtrott in B-Dur mit Trompete, Klarinette, Xylophon und
/// einer Trommel, die jeden Witz kommentiert.
Partitur spielBunt() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 40, swing: 0.6, raum: Raum.saal, samen: 1307, glanz: 0.4);
  const bassA = 'Bb1:1 F2:1 D2:1 F2:1 | D2:1 F2:1 Bb1:1 D2:1 | C2:1 G2:1 Eb2:1 G2:1 | F1:1 C2:1 A1:1 C2:1 | Bb1:1 F2:1 D2:1 F2:1 | Bb1:1 D2:1 Ab2:1 D2:1 | Eb2:1 C2:1 F2:1 F1:1 | Bb1:1 F1:1 Bb1:1 r:1 |';
  const bassB = 'Eb2:1 Bb2:1 G2:1 Bb2:1 | E2:1 G2:1 Bb2:1 Db3:1 | F2:1 Bb2:1 D3:1 Bb2:1 | G2:1 B2:1 D3:1 F2:1 | C2:1 E2:1 G2:1 Bb2:1 | C3:1 Bb2:1 G2:1 E2:1 | F2:1 A2:1 C3:1 Eb3:1 | F2:1 r:1 F1:1 r:1 |';
  const akkA = 'D3+F3+Bb3 D3+F3+Bb3 Eb3+G3+C4 Eb3+F3+A3+C4 D3+F3+Bb3 D3+F3+Ab3+Bb3 Eb3+G3+C4/Eb3+A3+C4 D3+F3+Bb3';
  const akkB = 'Eb3+G3+Bb3 E3+G3+Bb3+Db4 F3+Bb3+D4 F3+G3+B3+D4 E3+G3+Bb3+C4 E3+G3+Bb3+C4 Eb3+F3+A3+C4 Eb3+F3+A3+C4';
  // Vier Takte, bis alle sitzen.
  final tr = p.stimme('trompete', linie: LinienArt.trompete, pegel: -21, hall: 0.3, lage: -0.25, locker: 0.01)
    ..spiele('F4:.5 F4:.5 F4:.5 Bb4:1 D5:.5 F5:1 | r:4 | G4:.5 G4:.5 G4:.5 C5:1 Eb5:.5 G5:1 | F5:.5 Eb5:.5 C5:.5 A4:.5 F4:1 r:1 |', v: 0.7);
  tr
    ..spiele(_buntA, takt: 5, v: 0.66)
    ..spiele(_buntA, takt: 29, v: 0.72);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.28, lage: 0.3, locker: 0.012)
    ..spiele('r:4 | F5:.5 G5:.5 A5:.5 Bb5:.5 C6:.5 D6:.5 F6:1 | r:4 | r:2 r:.5 A5:.5 C6:.5 F6:.5 |', v: 0.56)
    ..spiele('r:4 | r:2 D6:.5 C6:.5 A5:1 | r:4 | r:2 C6:.5 A5:.5 F5:1 | r:4 | r:2 r:.5 D6:.5 F6:1 | r:4 | r:4 |', takt: 5, v: 0.5)
    ..spiele(
        'G5:.5 Bb5:.5 Eb6:1.5 D6:.5 Bb5:1 | Db6:.5 Bb5:.5 G5:1.5 E5:.5 r:1 | D6:.5 Bb5:.5 F5:1 Bb5:.5 D6:1.5 | B5:.5 D6:.5 F6:1.5 D6:.5 r:1 | E6:.5 D6:.5 C6:.5 Bb5:.5 G5:1 E5:1 | G5:.5 Bb5:.5 C6:.5 E6:1.5 r:1 | Eb6:.5 C6:.5 A5:.5 F5:.5 Eb5:.5 F5:.5 A5:.5 C6:.5 | F6:1 r:3 |',
        takt: 13,
        v: 0.6)
    ..spiele('D6:4 | r:1 F6:1 D6:1 r:1 | Eb6:4 | C6:3 r:1 | D6:4 | F6:3 r:1 | G6:1 Eb6:1 C6:1 A5:1 | Bb5:1 r:3 |', takt: 29, v: 0.48);
  // Das Xylophon erzählt den Witz, die Trommel lacht.
  p.stimme('xylophon', klang: xylophon, pegel: -23.5, hall: 0.24, lage: 0.4, locker: 0.006)
    ..spiele('Bb5:.5 r:.5 D6:.5 Bb5:.5 F5:.5 Bb5:1 D6:.5 | r:4 | C6:.5 r:.5 Eb6:.5 C6:.5 G5:.5 C6:1 Eb6:.5 | r:4 | Bb4:.5 Db5:.5 A5:1.5 F5:.5 r:1 | r:4 | Eb6:.5 D6:.5 C6:.5 Bb5:.5 A5:.5 G5:.5 F5:.5 Eb5:.5 | D5:1 r:3 |', takt: 21, v: 0.6)
    ..spiele('r:4 | r:2 F6:.5 D6:.5 Bb5:1 | r:4 | r:2 Eb6:.5 C6:.5 A5:1 | r:4 | r:2 Ab6:.5 F6:.5 D6:1 | r:4 | r:1 Bb5:.5 D6:.5 F6:1 r:1 |', takt: 29, v: 0.56)
    ..spiele('Bb5:.5 D6:.5 F6:.5 D6:.5 Bb5:.5 F5:.5 D5:.5 F5:.5 | G5:.5 Bb5:.5 E6:.5 Bb5:.5 G5:.5 E5:.5 G5:.5 Bb5:.5 | A5:.5 C6:.5 F6:.5 C6:.5 A5:.5 F5:.5 A5:.5 C6:.5 | Eb6:1 C6:1 A5:1 r:1 |', takt: 37, v: 0.56);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08, locker: 0.006)
    ..spiele('Bb1:1 F2:1 Bb1:1 F2:1 | Bb1:1 D2:1 F2:1 Bb2:1 | C2:1 G2:1 C2:1 G2:1 | F2:1 C2:1 A1:1 F1:1 |', v: 0.66)
    ..spiele(bassA, takt: 5, v: 0.66)
    ..spiele(bassB, takt: 13, v: 0.68)
    ..spiele(bassA, takt: 21, v: 0.64)
    ..spiele(bassA, takt: 29, v: 0.7)
    ..spiele('Bb1:1 F2:1 D2:1 F2:1 | E2:1 G2:1 Bb2:1 G2:1 | F2:1 A2:1 C3:1 A2:1 | F2:1 Eb2:1 C2:1 A1:1 |', takt: 37, v: 0.66);
  p.stimme('klavier', klang: barklavier, pegel: -25, hall: 0.18, lage: -0.35, locker: 0.008)
    ..begleite('D3+F3+Bb3 D3+F3+Bb3 Eb3+G3+C4 Eb3+F3+A3+C4', const ['1:.35@.5 3:.35@.5'], v: 0.48)
    ..begleite(akkA, const ['1:.35@.5 3:.35@.5'], takt: 5, v: 0.46)
    ..begleite(akkB, const ['.5:.4@.5 1:.35@.4 2.5:.4@.5 3:.35@.4'], takt: 13, v: 0.48)
    ..begleite(akkA, const ['1:.35@.42 3:.35@.42'], takt: 21, v: 0.4)
    ..begleite(akkA, const ['1:.35@.54 3:.35@.54'], takt: 29, v: 0.5)
    ..begleite('D3+F3+Bb3 E3+G3+Bb3+Db4 F3+A3+C4 Eb3+F3+A3+C4', const ['1:.35@.5 3:.35@.5'], takt: 37, v: 0.48);
  p.stimme('blech', klang: blech, pegel: -25.5, hall: 0.28, lage: 0.1, locker: 0.006)
    ..spiele('Bb3+D4+F4:.5 r:3.5 | r:3 Bb3+D4+F4:.5 r:.5 | C4+Eb4+G4:.5 r:3.5 | r:2 F3+A3+Eb4:.5 r:1.5 |', v: 0.6)
    ..spiele('r:1.5 G3+Bb3+Eb4:.5 r:1 G3+Bb3+Eb4:.5 r:.5 | r:1.5 G3+Bb3+E4:.5 r:2 | r:1.5 F3+Bb3+D4:.5 r:1 F3+Bb3+D4:.5 r:.5 | r:1.5 F3+B3+G4:.5 r:2 | r:1.5 G3+Bb3+E4:.5 r:1 G3+Bb3+E4:.5 r:.5 | r:4 | F3+A3+Eb4:2 r:2 | A3+Eb4+F4:1 r:3 |', takt: 13, v: 0.56)
    ..spiele('r:3 D4+F4+Bb4:.5 r:.5 | r:4 | r:3 Eb4+G4+C5:.5 r:.5 | r:3 C4+F4+A4:.5 r:.5 | r:3 D4+F4+Bb4:.5 r:.5 | r:3 D4+Ab4+Bb4:.5 r:.5 | r:4 | r:1 D4+F4+Bb4:.5 D4+F4+Bb4:.5 D4+F4+Bb4:.5 r:1.5 |', takt: 29, v: 0.6);
  p.stimme('trommel', klang: kleinetrommel, pegel: -28, hall: 0.14, lage: 0.08, locker: 0.005)
    ..muster('..5...55', anzahl: 20)
    // Ba-dumm, und die Pause danach gehört dem Publikum.
    ..spiele('r:4 | r:1 A4:.5@.5 A4:.5@.6 A4:1@.8 r:1 | r:4 | r:1 A4:.5@.5 A4:.5@.6 A4:1@.8 r:1 | r:4 | r:1 A4:.5@.5 A4:.5@.6 A4:1@.9 r:1 | r:4 | r:1 A4:.5@.7 A4:.5@.7 A4:1@.8 r:1 |', takt: 21)
    ..muster('..6...66', takt: 29, anzahl: 11)
    ..muster('5566778.', takt: 40);
  p.stimme('fuss', klang: grossetrommel, pegel: -28, hall: 0.06, locker: 0.003)
    ..muster('6.6.', anzahl: 20)
    ..spiele('r:4 | r:3 A4:1@.7 | r:4 | r:3 A4:1@.7 | r:4 | r:3 A4:1@.8 | r:4 | r:3 A4:1@.7 |', takt: 21)
    ..muster('6.6.', takt: 29, anzahl: 12);
  p.stimme('becken', klang: becken, pegel: -33, hall: 0.24, lage: 0.35, locker: 0)
    ..spiele('A4:4@.6 | r:4 | r:4 | r:4 | A4:4@.5 |', takt: 1)
    ..spiele('r:3 A4:1@.5 | r:4 | r:3 A4:1@.5 | r:4 | r:3 A4:1@.7 |', takt: 22)
    ..spiele('A4:4@.7 |', takt: 29);
  p.stimme('hihat', klang: hihatFuss, pegel: -36, hall: 0.08, lage: -0.3, locker: 0.003).muster('.5.5', anzahl: 40);
  return p;
}

/// Unter jeder Ansage des bunten Abends: „Bis der Hut sitzt“. Zwei Akkorde, die sich
/// drehen, solange jemand vor dem Vorhang steht und redet. Wer im Graben sitzt, kennt
/// die Ansage schon und gähnt mit der Klarinette.
Partitur spielBuntAnsage() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 16, swing: 0.62, raum: Raum.saal, samen: 1308, glanz: 0.3);
  const runde = 'Bb1:1 r:1 D2:1 r:1 | Db2:1 r:1 Bb1:1 r:1 | C2:1 r:1 Eb2:1 r:1 | F2:1 r:1 F1:1 A1:1 | ';
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.1, locker: 0.008).spiele('$runde$runde$runde Bb1:1 r:1 D2:1 r:1 | Db2:1 r:1 Bb1:1 r:1 | C2:1 r:1 F1:1 r:1 | F2:1 r:1 F1:1 A1:1 |', v: 0.6);
  p.stimme('klavier', klang: barklavier, pegel: -23, hall: 0.24, lage: -0.2, locker: 0.012)
    ..begleite('D3+F3+Bb3 E3+G3+Bb3 Eb3+G3+C4 Eb3+A3+C4 D3+F3+Bb3 E3+G3+Bb3 Eb3+G3+C4 Eb3+A3+C4 D3+F3+Bb3 E3+G3+Bb3 Eb3+G3+C4 Eb3+A3+C4 D3+F3+Bb3 E3+G3+Bb3 Eb3+G3+C4 Eb3+A3+C4', const ['1:.4@.44 3:.4@.4'], v: 0.42)
    ..spiele('r:4 | r:4 | r:4 | r:2 C5:.5 D5:.5 Eb5:.5 E5:.5 | F5:1 r:3 | r:4 | r:4 | r:2 A4:.5 C5:.5 Eb5:1 | D5:1 r:3 | r:2 Db5:.5 Bb4:.5 A5:1 | r:4 | r:2 F5:.5 Eb5:.5 C5:1 | Bb4:1 r:3 | r:4 | r:4 | r:2 C5:.5 D5:.5 Eb5:.5 E5:.5 |', v: 0.42);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -26, hall: 0.36, lage: 0.35, locker: 0.02)
      .spiele('r:4 | r:4 | F4:3 Eb4:1 | C4:2 r:2 | r:4 | r:4 | G4:3 F4:1 | Eb4:2 r:2 |', takt: 5, v: 0.36);
  p.stimme('besen', klang: besenKreis, pegel: -34, hall: 0.14, locker: 0.005).muster('5.5.', anzahl: 16, dauer: 0.95);
  p.stimme('hihat', klang: hihatFuss, pegel: -37, hall: 0.1, lage: -0.3, locker: 0.004).muster('.5.5', anzahl: 16);
  p.stimme('triangel', klang: celesta, pegel: -32, hall: 0.4, lage: 0.42, locker: 0.004).spiele('r:4 | r:4 | r:4 | r:3 F6:1 | r:4 | r:4 | r:4 | r:3 F6:1 |', takt: 5, v: 0.34);
  return p;
}

const _poldisWalzer = 'B4:1.5 C5:.5 D5:1 | G5:2 D5:1 | E5:1.5 D5:.5 B4:1 | D5:2 r:1 | C5:1.5 D5:.5 E5:1 | A4:2 C5:1 | E5:1 D5:1 F#4:1 | G4:2 r:1 |';

/// Auf Sendung: „Studio B, bitte Ruhe“. Poldis Walzer, wie ihn 1958 das kleine
/// Rundfunkorchester spielt, mit Streichern, Vibraphon und einem Harmonikaspieler, der
/// den Mantel anbehalten hat. Dieselbe Melodie kennt man aus seinem Verhör.
Partitur spielSendung() {
  final p = Partitur(tempo: 138, zaehler: 3, takte: 64, raum: Raum.saal, samen: 1309, glanz: 0.8);
  const bassA = 'G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | B1:1 r:2 | A1:1 r:2 | D2:1 r:2 | D2:1 r:2 | G2:1 r:2 |';
  const akkA = 'G3+B3+D4 G3+B3+D4 G3+B3+E4 G3+B3+D4 A3+C4+E4 F#3+C4+D4 F#3+C4+D4 G3+B3+D4';
  const bassB = 'E2:1 r:2 | B1:1 r:2 | C2:1 r:2 | G1:1 r:2 | A1:1 r:2 | E2:1 r:2 | F#1:1 r:2 | B1:1 r:2 |';
  const akkB = 'G3+B3+E4 F#3+A3+D#4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 F#3+A3+E4 F#3+A3+D#4';
  const liedB = 'G4:1.5 A4:.5 B4:1 | D#5:2 B4:1 | E5:1.5 D5:.5 C5:1 | B4:2 G4:1 | A4:1.5 B4:.5 C5:1 | B4:2 E4:1 | A4:1 G4:1 F#4:1 | B4:2 r:1 |';
  const bassC = 'C2:1 r:2 | G2:1 r:2 | D2:1 r:2 | G1:1 r:2 | C2:1 r:2 | C#2:1 r:2 | D2:1 r:2 | D2:1 r:1 F#2:1 |';
  const akkC = 'G3+C4+E4 G3+C4+E4 F#3+C4+D4 G3+B3+D4 G3+C4+E4 G3+Bb3+E4 G3+B3+D4 F#3+C4+D4';
  p.stimme('bass', klang: pizzicato, pegel: -22.5, hall: 0.18, locker: 0.008)
    ..spiele('G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 | D2:1 r:2 | D2:1 r:2 |', v: 0.5)
    ..spiele(bassA, takt: 9, v: 0.56)
    ..spiele(bassA, takt: 17, v: 0.56)
    ..spiele(bassB, takt: 25, v: 0.54)
    ..spiele(bassA, takt: 33, v: 0.58)
    ..spiele(bassC, takt: 41, v: 0.56)
    ..spiele(bassC, takt: 49, v: 0.58)
    ..spiele(bassA, takt: 57, v: 0.6);
  p.stimme('nachschlag', klang: akkordeon, pegel: -28, hall: 0.24, lage: -0.35, locker: 0.01)
    ..begleite('G3+B3+D4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4 F#3+C4+D4 F#3+C4+D4', const ['1:.6@.4 2:.5@.34'], v: 0.36)
    ..begleite(akkA, const ['1:.6@.42 2:.5@.36'], takt: 9, v: 0.38)
    ..begleite(akkA, const ['1:.6@.42 2:.5@.36'], takt: 17, v: 0.38)
    ..begleite(akkB, const ['1:.6@.42 2:.5@.36'], takt: 25, v: 0.38)
    ..begleite(akkA, const ['1:.6@.44 2:.5@.38'], takt: 33, v: 0.4)
    ..begleite(akkC, const ['1:.6@.42 2:.5@.36'], takt: 41, v: 0.38)
    ..begleite(akkC, const ['1:.6@.44 2:.5@.38'], takt: 49, v: 0.4)
    ..begleite(akkA, const ['1:.6@.46 2:.5@.4'], takt: 57, v: 0.42);
  // Das Vorspiel: „Achtung, wir sind gleich drauf.“
  p.stimme('vibraphon', klang: vibraphon, pegel: -23.5, hall: 0.34, lage: 0.3, locker: 0.01, nach: (b) => b.tremolo(5.6, 0.35))
    ..spiele('D5:1 G5:1 B5:1 | A5:3 | D5:1 G5:1 C6:1 | A5:3 | D5:1 G5:1 D6:1 | C6:1 B5:1 A5:1 | F#5:1 A5:1 C6:1 | D6:3 |', v: 0.48)
    ..spiele('r:3 | r:1 B5:1 D6:1 | r:3 | r:1 B5:1 G5:1 | r:3 | r:1 A5:1 E6:1 | r:3 | r:1 B5:1 D6:1 |', takt: 17, v: 0.4)
    ..spiele('r:3 | r:1 F#5:1 B5:1 | r:3 | r:1 D5:1 G5:1 | r:3 | r:1 G5:1 B5:1 | r:3 | F#5:1 A5:1 D#6:1 |', takt: 25, v: 0.4)
    ..spiele('G5:1 E5:1 C5:1 | E5:3 | F#5:1 D5:1 C5:1 | D5:3 | G5:1 E5:1 C5:1 | Bb4:3 | B4:1 D5:1 G5:1 | F#5:3 |', takt: 49, v: 0.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.3, lage: 0.1, locker: 0.016)
    ..spiele(_poldisWalzer, takt: 9, v: 0.56)
    ..spiele(liedB, takt: 25, v: 0.56)
    ..spiele('r:3 | r:3 | r:1 B5:1 G5:1 | F#5:2 r:1 | r:3 | r:1 E5:1 F#5:1 | G5:1 F#5:1 A5:1 | B5:2 r:1 |', takt: 33, v: 0.46);
  p.stimme('geigen', klang: streicher, pegel: -23, hall: 0.34, lage: -0.15, locker: 0.014)
    ..spiele(_poldisWalzer, takt: 17, v: 0.5)
    ..spiele(_poldisWalzer, takt: 33, v: 0.52)
    ..spiele('E5:2 G5:1 | C6:2 G5:1 | A5:1.5 G5:.5 F#5:1 | G5:2 D5:1 | E5:2 G5:1 | C#6:2 Bb5:1 | A5:1 B5:1 G5:1 | A5:2 D5:1 |', takt: 41, v: 0.5)
    ..spiele('E5:2 G5:1 | C6:2 E6:1 | D6:1.5 C6:.5 A5:1 | B5:2 D5:1 | E5:2 G5:1 | C#6:2 E6:1 | D6:1 B5:1 G5:1 | F#5:2 r:1 |', takt: 49, v: 0.54)
    ..spiele(_poldisWalzer.replaceFirst('G4:2 r:1 |', 'G5:2 r:1 |'), takt: 57, v: 0.56);
  p.stimme('bratschen', klang: gedaempfteStreicher, pegel: -28, hall: 0.36, lage: 0.2)
    ..begleite(akkC, const ['0:2.9@.36'], takt: 41, v: 0.36)
    ..begleite(akkC, const ['0:2.9@.38'], takt: 49, v: 0.38);
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -25, hall: 0.4, lage: 0.4, locker: 0.02).spiele(_poldisWalzer, takt: 57, um: 12, v: 0.42);
  p.stimme('besen', klang: besenTipp, pegel: -34, hall: 0.12, lage: 0.05, locker: 0.005).muster('.55', takt: 9, anzahl: 56);
  p.stimme('harfe', klang: harfe, pegel: -28, hall: 0.4, lage: -0.4, locker: 0.004)
    ..spiele('D4:.5 F#4:.5 A4:.5 C5:.5 D5:.5 F#5:.5 |', takt: 8, v: 0.4)
    ..spiele('D4:.5 G4:.5 B4:.5 D5:.5 G5:.5 B5:.5 |', takt: 40, v: 0.42)
    ..spiele('D4:.5 F#4:.5 A4:.5 C5:.5 D5:.5 F#5:.5 |', takt: 56, v: 0.42);
  return p;
}

/// Der Ohrenzeuge: „Zwei verschiedene Schuhe“. Derselbe Walzer nachts in der Werkstatt,
/// allein am Klavier, und zwei Schuhe gehen dazu auf und ab. An einer Stelle in jeder
/// Strophe fehlt etwas. Man hört nicht, was, nur dass dort einmal ein Takt länger war.
Partitur spielOhr() {
  final p = Partitur(tempo: 88, zaehler: 3, takte: 40, raum: Raum.zimmer, samen: 1310, glanz: 1.6);
  const linksA = 'G2:1 G3+B3+D4:1@.3 G3+B3+D4:1@.26 | D2:1 G3+B3+D4:1@.3 G3+B3+D4:1@.26 | G2:1 G3+B3+E4:1@.3 G3+B3+E4:1@.26 | B1:2 r:1 | '
      'A1:1 A3+C4+E4:1@.3 A3+C4+E4:1@.26 | D2:1 F#3+C4+D4:1@.3 F#3+C4+D4:1@.26 | D2:1 F#3+C4:1@.3 F#3+C4:1@.26 | G1:2 r:1 |';
  const rechtsA = 'B4:1.5 C5:.5 D5:1 | G5:2 D5:1 | E5:1.5 D5:.5 B4:1 | r:3 | C5:1.5 D5:.5 E5:1 | A4:2 C5:1 | E5:1 D5:1 F#4:1 | G4:2 r:1 |';
  const linksB = 'E2:1 G3+B3+E4:1@.3 G3+B3+E4:1@.26 | B1:1 F#3+B3+D#4:1@.3 F#3+B3+D#4:1@.26 | C2:1 G3+C4+E4:1@.3 G3+C4+E4:1@.26 | G1:2 r:1 | '
      'A1:1 A3+C4+E4:1@.3 A3+C4+E4:1@.26 | E2:1 G3+B3+E4:1@.3 G3+B3+E4:1@.26 | F#1:1 F#3+A3+E4:1@.3 F#3+A3+E4:1@.26 | B1:2 r:1 |';
  const rechtsB = 'G4:1.5 A4:.5 B4:1 | D#5:2 B4:1 | E5:1.5 D5:.5 C5:1 | r:3 | A4:1.5 B4:.5 C5:1 | B4:2 E4:1 | A4:1 G4:1 F#4:1 | B4:2 r:1 |';
  p.stimme('klavier', klang: filzklavier, pegel: -20.5, hall: 0.26, lage: -0.05, locker: 0.018)
    ..spiele(linksA, v: 0.44)
    ..spiele(rechtsA, v: 0.52)
    ..spiele(linksA, takt: 9, v: 0.44)
    ..spiele(rechtsA, takt: 9, v: 0.54)
    ..spiele(linksB, takt: 17, v: 0.42)
    ..spiele(rechtsB, takt: 17, v: 0.5)
    ..spiele(linksA, takt: 25, v: 0.44)
    ..spiele(rechtsA, takt: 25, v: 0.5)
    // Er bleibt stehen und horcht.
    ..spiele('G4:3 | r:3 | B4:3 | r:3 | D5:3 | r:3 | F#4:2 A4:1 | r:3 |', takt: 33, v: 0.32);
  // Links ein Halbschuh, rechts ein Tanzschuh. Er übt, wie jemand anderes geht.
  p.stimme('halbschuh', klang: randschlag, pegel: -28, hall: 0.16, lage: -0.4, locker: 0.016, kette: [() => Filter.tief(760)])
    ..muster('6..5..', takt: 9, anzahl: 24, takteJeMuster: 2)
    ..muster('5.....', takt: 33, anzahl: 6, takteJeMuster: 2);
  p.stimme('tanzschuh', klang: randschlag, pegel: -30, hall: 0.16, lage: 0.4, locker: 0.016, kette: [() => Filter.hoch(700)])
    ..muster('.6..5.', takt: 9, anzahl: 24, takteJeMuster: 2)
    ..muster('..4...', takt: 34, anzahl: 6, takteJeMuster: 2);
  p.stimme('zither', klang: zither, pegel: -26, hall: 0.34, lage: 0.3, locker: 0.014)
    ..spiele('r:3 | r:1 B5:1 G5:1 | r:3 | r:3 | r:3 | r:1 E5:1 C5:1 | r:3 | r:1 D5:1 G5:1 |', takt: 9, v: 0.4)
    ..spiele('r:3 | r:1 F#5:1 D#5:1 | r:3 | r:3 | r:3 | r:1 G5:1 E5:1 | r:3 | r:1 D#5:1 F#5:1 |', takt: 17, v: 0.4)
    ..spiele('r:3 | r:1 B5:1 G5:1 | r:3 | r:3 | r:3 | r:1 E5:1 C5:1 | r:3 | r:1 D5:1 G5:1 |', takt: 25, v: 0.4);
  // Was im Raum bleibt, wenn keiner spielt.
  p.stimme('raum', klang: gedaempfteStreicher, pegel: -34, hall: 0.4, lage: 0.15).spiele('G3+D4:6 | G3+B3:6 | F#3+C4:6 | F#3+D4:6 |', takt: 33, v: 0.28);
  // Das Band läuft mit, immer.
  p.stimme('spule', klang: besenKreis, pegel: -37, hall: 0.06, lage: 0.2, locker: 0.003).muster('5..4..', anzahl: 40, takteJeMuster: 2, dauer: 1.5);
  p.stimme('schnitt', klang: schere, pegel: -34, hall: 0.12, lage: 0.1, locker: 0)
    ..spiele('r:3 | r:3 | r:2.5 A4:.5 | r:3 |', takt: 1, v: 0.4)
    ..spiele('r:3 | r:3 | r:2.5 A4:.5 | r:3 |', takt: 9, v: 0.4)
    ..spiele('r:3 | r:3 | r:2.5 A4:.5 | r:3 |', takt: 17, v: 0.4)
    ..spiele('r:3 | r:3 | r:2.5 A4:.5 | r:3 |', takt: 25, v: 0.4);
  return p;
}

/// Der Peilwagen: „Links ist es leiser“. Zither und Bass in a-Moll, ein leerer Prater im
/// Rückspiegel, und irgendwo dazwischen ein Ton, der kommt und geht, je nachdem, wohin
/// man die Antenne dreht.
Partitur spielPeilwagen() {
  final p = Partitur(tempo: 80, zaehler: 4, takte: 32, swing: 0.56, raum: Raum.zimmer, samen: 1311, glanz: 1.2);
  const bassA = 'A1:1.5 E2:.5 A2:1 E2:1 | A1:1.5 E2:.5 C3:1 A2:1 | D2:1.5 A2:.5 D3:1 A2:1 | A1:1.5 E2:.5 A2:1 E2:1 | F1:1.5 C2:.5 F2:1 C2:1 | D2:1.5 A2:.5 F2:1 D2:1 | E2:1.5 B1:.5 E2:1 G#2:1 | A1:2 E2:1 G#1:1 |';
  const liedA =
      'A4:.5 C5:.5 G#5:1.5 E5:.5 C5:1 | E5:1.5 D5:.5 C5:1 r:1 | F5:1 E5:.5 D5:.5 A4:1 D5:1 | C5:2 r:2 | '
      'A4:.5 C5:.5 F5:1.5 E5:.5 C5:1 | D5:1 F5:1 A5:1 F5:1 | E5:.5 D5:.5 B4:.5 G#4:.5 E4:1 B4:1 | A4:2 r:2 |';
  p.stimme('zither', klang: zither, pegel: -20.5, hall: 0.3, lage: 0.08, locker: 0.014)
    ..spiele(liedA, v: 0.52)
    ..spiele(liedA, takt: 9, v: 0.54)
    ..spiele(
        'C5:1 E5:.5 G5:.5 B5:1.5 A5:.5 | G5:1 E5:1 D5:.5 C5:1.5 | F5:1 A5:.5 C6:.5 E6:1.5 D6:.5 | C6:1 A5:1 G5:1 r:1 | D5:.5 F5:.5 A5:1 G#5:.5 A5:.5 F5:1 | E5:.5 A5:.5 C6:1 B5:.5 C6:.5 A5:1 | B4:.5 D#5:.5 F#5:.5 A5:.5 G5:.5 F#5:.5 D#5:1 | E5:2 r:2 |',
        takt: 17,
        v: 0.52)
    ..spiele(liedA, takt: 25, v: 0.5);
  p.stimme('begleitung', klang: zither, pegel: -26, hall: 0.24, lage: -0.25, locker: 0.012)
    ..begleite('A3+C4+E4 A3+C4+E4 F3+A3+D4 A3+C4+E4 A3+C4+F4 F3+A3+D4 G#3+B3+E4 A3+C4+E4', const ['1:.4@.36 2:.4@.3 3:.4@.36'], takt: 9, v: 0.34)
    ..begleite('G3+C4+E4 G3+C4+E4 A3+C4+F4 A3+C4+E4 F3+A3+D4 A3+C4+E4 F#3+A3+D#4 G#3+B3+E4', const ['1:.4@.38 2:.4@.3 3:.4@.38'], takt: 17, v: 0.36)
    ..begleite('A3+C4+E4 A3+C4+E4 F3+A3+D4 A3+C4+E4 A3+C4+F4 F3+A3+D4 G#3+B3+E4 A3+C4+E4', const ['1:.4@.34 3:.4@.34'], takt: 25, v: 0.32);
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.1, locker: 0.01)
    ..spiele('A1:3 r:1 | A1:3 r:1 | D2:3 r:1 | A1:3 r:1 | F1:3 r:1 | D2:3 r:1 | E2:3 r:1 | A1:3 r:1 |', v: 0.5)
    ..spiele(bassA, takt: 9, v: 0.56)
    ..spiele('C2:1.5 G2:.5 C3:1 G2:1 | C2:1.5 G2:.5 E2:1 C2:1 | F1:1.5 C2:.5 F2:1 A2:1 | A1:1.5 E2:.5 A2:1 G2:1 | D2:1.5 A2:.5 F2:1 D2:1 | A1:1.5 E2:.5 C2:1 A1:1 | B1:1.5 F#2:.5 B2:1 A2:1 | E2:2 E1:2 |', takt: 17, v: 0.56)
    ..spiele(bassA, takt: 25, v: 0.54);
  // Er sitzt allein in der Küche und weiß nicht, dass ihn jemand hört.
  p.stimme('sender', linie: LinienArt.klarinette, pegel: -26, hall: 0.4, lage: 0.42, locker: 0.02, kette: [() => Filter.hoch(420), () => Filter.tief(2300, q: 0.8)]).spiele(
      'r:4 | r:2 E5:.5 C5:.5 A4:1 | r:4 | r:2 A4:.5 B4:.5 C5:1 | r:4 | r:4 | r:2 G#4:.5 B4:.5 D5:1 | C5:2 r:2 |', takt: 25, v: 0.46);
  // Der Ton im Kopfhörer wird leiser, je näher der Rahmen der richtigen Richtung kommt.
  p.stimme('peilton', klang: testton, pegel: -34, hall: 0.24, lage: -0.45, locker: 0, streuung: 0)
    ..spiele('E5:.5@.5 r:.5 E5:.5@.42 r:.5 E5:.5@.32 r:.5 E5:.5@.22 r:.5 | r:4 | E5:.5@.22 r:.5 E5:.5@.32 r:.5 E5:.5@.42 r:.5 E5:.5@.5 r:.5 | r:4 |', takt: 5)
    ..spiele('r:4 | r:4 | r:4 | E5:.5@.4 r:.5 E5:.5@.32 r:.5 E5:.5@.24 r:.5 E5:.5@.16 r:.5 |', takt: 13)
    ..spiele('r:4 | r:4 | r:4 | E5:.5@.4 r:.5 E5:.5@.32 r:.5 E5:.5@.24 r:.5 E5:.5@.16 r:.5 |', takt: 21);
  // Der Motor läuft im Stand.
  p.stimme('stand', klang: gedaempfteStreicher, pegel: -33, hall: 0.3, lage: -0.1, kette: [() => Filter.tief(620)]).spiele('A2+E3:8 | D3+A3:4 | A2+E3:4 | F2+C3:4 | D3+A3:4 | E3+B3:4 | A2+E3:4 |', v: 0.3);
  p.stimme('blinker', klang: uhrtick, pegel: -34, hall: 0.1, lage: 0.3, locker: 0.002).muster('5.4.5.4.', takt: 9, anzahl: 24);
  p.stimme('besen', klang: besenKreis, pegel: -35, hall: 0.1, locker: 0.005).muster('5.5.', takt: 9, anzahl: 24, dauer: 1.1);
  return p;
}

/// Die Fuchsjagd: „Zwei Wagen, ein Fuchs“. Quinten wie von einem Jagdhorn, das im
/// Kofferraum mitfährt, darunter ein Bass, der nicht mehr an der Ampel hält. Die
/// zweite Spur kommt dazu, je näher die Wagen sind.
Partitur spielJagd() {
  final p = Partitur(tempo: 150, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1312, glanz: 0.3);
  const laufA = 'D2:.5 D2:.5 A2:.5 D2:.5 F2:.5 D2:.5 A2:.5 G2:.5 | D2:.5 D2:.5 A2:.5 D2:.5 C3:.5 A2:.5 F2:.5 E2:.5 | ';
  const laufG = 'G1:.5 G1:.5 D2:.5 G1:.5 Bb1:.5 G1:.5 D2:.5 F2:.5 | G1:.5 G1:.5 D2:.5 G1:.5 F2:.5 D2:.5 Bb1:.5 G1:.5 | ';
  const laufV = 'A1:.5 A1:.5 E2:.5 A1:.5 C#2:.5 A1:.5 E2:.5 G2:.5 | A1:.5 A1:.5 E2:.5 G2:.5 A2:.5 G2:.5 E2:.5 C#2:.5 | ';
  const strecke = '$laufA$laufA$laufG$laufV';
  p.stimme('bass', klang: kontrabass, pegel: -21.5, hall: 0.06, locker: 0.004)
    ..spiele(strecke, v: 0.62)
    ..spiele(strecke, takt: 9, v: 0.64)
    ..spiele('Bb1:.5 Bb1:.5 F2:.5 Bb1:.5 D2:.5 Bb1:.5 F2:.5 A2:.5 | Bb1:.5 Bb1:.5 F2:.5 Bb1:.5 Ab2:.5 F2:.5 D2:.5 Bb1:.5 | F1:.5 F1:.5 C2:.5 F1:.5 A1:.5 F1:.5 C2:.5 E2:.5 | F1:.5 F1:.5 C2:.5 F1:.5 Eb2:.5 C2:.5 A1:.5 F1:.5 | $laufG$laufV', takt: 17, v: 0.64)
    ..spiele(strecke, takt: 25, v: 0.64)
    // Motor aus. Alle horchen.
    ..spiele('D2:4 | r:4 | Bb1:4 | r:4 | G1:4 | r:4 | A1:2 A1:1 A1:1 | A1:.5 A1:.5 C#2:.5 C#2:.5 E2:.5 E2:.5 G2:.5 G2:.5 |', takt: 33, v: 0.5)
    ..spiele(strecke, takt: 41, v: 0.68);
  p.stimme('horn', klang: blech, pegel: -23.5, hall: 0.42, lage: -0.3, locker: 0.01)
    ..spiele('D4:.5 r:.5 A4:1.5 A4:.5 D5:1 | r:4 | D4:.5 r:.5 A4:1.5 F4:.5 D4:1 | r:4 | G4:.5 r:.5 D5:1.5 D5:.5 G5:1 | r:4 | E4:.5 r:.5 A4:1.5 C#5:.5 E5:1 | r:4 |', takt: 9, v: 0.56)
    ..spiele('D4:1 A4:3 | r:4 | r:4 | r:2 D4:.5 F4:.5 C#5:1 | A4:4 | r:4 | r:4 | r:4 |', takt: 33, v: 0.36)
    ..spiele('D4:.5 r:.5 A4:1.5 A4:.5 D5:1 | r:4 | D4:.5 r:.5 A4:1.5 F4:.5 D4:1 | r:4 | G4:.5 r:.5 D5:1.5 D5:.5 G5:1 | r:4 | A4:1 C#5:1 E5:1 G5:1 | A5:2 r:2 |', takt: 41, v: 0.62);
  // Der Fuchs: läuft vorneweg, schaut sich um, läuft weiter.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.24, lage: 0.25, locker: 0.01)
    ..spiele('r:4 | r:2 D5:.5 F5:.5 C#6:1 | A5:.5 G5:.5 F5:.5 E5:.5 D5:1 r:1 | r:4 | r:4 | r:2 G5:.5 Bb5:.5 F#6:1 | E6:.5 C#6:.5 A5:.5 G5:.5 E5:1 r:1 | r:4 |', takt: 9, v: 0.58)
    ..spiele(
        'D5:.5 F5:.5 Bb5:.5 F5:.5 D6:1 Bb5:1 | Ab5:.5 F5:.5 D5:.5 F5:.5 Bb4:1 r:1 | C5:.5 F5:.5 A5:.5 F5:.5 C6:1 A5:1 | G5:.5 Eb5:.5 C5:.5 Eb5:.5 A4:1 r:1 | Bb4:.5 D5:.5 G5:.5 D5:.5 Bb5:1 G5:1 | F5:.5 D5:.5 Bb4:.5 D5:.5 G4:1 r:1 | C#5:.5 E5:.5 G5:.5 E5:.5 Bb5:1 A5:1 | G5:.5 F5:.5 E5:.5 D5:.5 C#5:1 r:1 |',
        takt: 17,
        v: 0.6)
    ..spiele('r:4 | r:2 A4:.5 C#5:.5 D5:1 | r:4 | r:4 | r:2 D5:.5 F5:.5 C#6:1 | r:4 | r:4 | r:4 |', takt: 33, v: 0.42)
    ..spiele('D6:.5 A5:.5 F5:.5 D5:.5 F5:1 A5:1 | C6:.5 A5:.5 F5:.5 C5:.5 D5:1 r:1 | D6:.5 A5:.5 F5:.5 D5:.5 F5:1 D6:1 | F6:.5 E6:.5 C6:.5 A5:.5 D5:1 r:1 | Bb5:.5 G5:.5 D5:.5 Bb4:.5 D5:1 G5:1 | Bb5:1 A5:.5 G5:.5 F5:1 D5:1 | C#6:.5 A5:.5 G5:.5 E5:.5 C#5:1 E5:1 | A5:1 r:3 |', takt: 41, v: 0.6);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -25.5, hall: 0.1, lage: -0.2, locker: 0.004)
    ..begleite('A3+D4+F4 A3+D4+F4 A3+D4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+D4+G4 G3+C#4+E4 G3+C#4+E4', const ['1:.3@.5 3:.3@.5'], v: 0.46)
    ..begleite('A3+D4+F4 A3+D4+F4 A3+D4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+D4+G4 G3+C#4+E4 G3+C#4+E4', const ['1:.3@.5 3:.3@.5'], takt: 9, v: 0.46)
    ..begleite('Bb3+D4+F4 Ab3+D4+F4 A3+C4+F4 A3+Eb4+F4 Bb3+D4+G4 Bb3+D4+G4 G3+C#4+E4 G3+C#4+E4', const ['1:.3@.5 2.5:.3@.4 3:.3@.5'], takt: 17, v: 0.48)
    ..begleite('A3+D4+F4 A3+D4+F4 A3+D4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+D4+G4 G3+C#4+E4 G3+C#4+E4', const ['1:.3@.5 3:.3@.5'], takt: 25, v: 0.46)
    ..begleite('A3+D4+F4 A3+D4+F4 A3+D4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+D4+G4 G3+C#4+E4 G3+C#4+E4', const ['1:.3@.52 3:.3@.52'], takt: 41, v: 0.48);
  p.stimme('mandoline', klang: mandoline, pegel: -25.5, hall: 0.24, lage: 0.4, locker: 0.008).spiele(
      'D5:.5 F5:.5 C#6:1 A5:1 r:1 | r:4 | D5:.5 F5:.5 B5:1 A5:1 r:1 | r:4 | D5:.5 G5:.5 Bb5:1 G5:1 r:1 | r:4 | E5:.5 G5:.5 C#6:1 Bb5:1 r:1 | A5:.5 G5:.5 E5:.5 C#5:.5 A4:1 r:1 |', takt: 25, v: 0.5);
  p.stimme('besen', klang: besenTipp, pegel: -28.5, hall: 0.08, lage: 0.06, locker: 0.003)
    ..muster('5.365.36', anzahl: 32)
    ..muster('3...2...', takt: 33, anzahl: 7)
    ..muster('5.365.36', takt: 41, anzahl: 8);
  p.stimme('horchen', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: 0.1).spiele('D3+A3+F4:8 | Bb2+F3+D4:8 | G2+D3+Bb3:8 | A2+E3+C#4:7 r:1 |', takt: 33, v: 0.36);

  // --- Näher ---
  p.stimme('trommel', klang: kleinetrommel, pegel: -25.5, hall: 0.1, lage: 0.12, locker: 0.003, stamm: 'spannung')
    ..muster('3.445.44 3.445566', anzahl: 32, takteJeMuster: 2)
    ..muster('2.332.33', takt: 33, anzahl: 6)
    ..muster('34444555 56667788', takt: 39, anzahl: 2, takteJeMuster: 2)
    ..muster('4.556.55 4.556677', takt: 41, anzahl: 8, takteJeMuster: 2);
  p.stimme('kolben', klang: grossetrommel, pegel: -25, hall: 0.05, locker: 0.002, stamm: 'spannung')
    ..muster('7.7.', anzahl: 32)
    ..muster('7...', takt: 33, anzahl: 8)
    ..muster('7.7.', takt: 41, anzahl: 8);
  p.stimme('zitter', klang: zitterstreicher, pegel: -25.5, hall: 0.3, lage: -0.2, stamm: 'spannung')
    ..spiele('A4+D5:8 | A4+F5:8 | Bb4+D5:8 | G4+C#5:8 |', takt: 1, v: 0.4)
    ..spiele('A4+D5:8 | A4+F5:8 | Bb4+G5:8 | A4+E5:8 |', takt: 9, v: 0.44)
    ..spiele('Bb4+F5:8 | A4+F5:8 | Bb4+G5:8 | A4+G5:8 |', takt: 17, v: 0.48)
    ..spiele('A4+D5:8 | A4+F5:8 | Bb4+G5:8 | A4+E5:8 |', takt: 25, v: 0.44)
    ..spiele('D4+F4:8 | D4+F4:8 | D4+G4:8 | E4+C#5:8 |', takt: 33, v: 0.36)
    ..spiele('A4+D5:8 | A4+F5:8 | Bb4+G5:8 | A4+G5:7 r:1 |', takt: 41, v: 0.52);
  p.stimme('scharf', klang: staccato, pegel: -25, hall: 0.18, lage: 0.3, locker: 0.004, stamm: 'spannung')
    ..spiele('D4:.5 D4:.5 r:1 D4:.5 D4:.5 Eb4:1 | r:4 | D4:.5 D4:.5 r:1 D4:.5 D4:.5 C#4:1 | r:4 | G4:.5 G4:.5 r:1 G4:.5 G4:.5 Ab4:1 | r:4 | A4:.5 A4:.5 r:1 A4:.5 A4:.5 Bb4:1 | r:4 |', takt: 9, v: 0.5)
    ..spiele('D4:.5 D4:.5 r:1 D4:.5 D4:.5 Eb4:1 | r:4 | D4:.5 D4:.5 r:1 D4:.5 D4:.5 C#4:1 | r:4 | G4:.5 G4:.5 r:1 G4:.5 G4:.5 Ab4:1 | r:4 | A4:.5 A4:.5 r:1 A4:.5 A4:.5 Bb4:1 | r:4 |', takt: 25, v: 0.5)
    ..spiele('D4:.5 D4:.5 D4:.5 D4:.5 Eb4:1 D4:1 | r:4 | D4:.5 D4:.5 D4:.5 D4:.5 C#4:1 D4:1 | r:4 | G4:.5 G4:.5 G4:.5 G4:.5 Ab4:1 G4:1 | r:4 | A4:.5 A4:.5 A4:.5 A4:.5 Bb4:1 A4:1 | A4:1 r:3 |', takt: 41, v: 0.56);
  return p;
}

/// Zerlegt jeden Akkord aus [akkorde] in acht Achtel, wie ein Rädchen, das sich dreht: [zaehne]
/// nennt die Töne von unten, [hoch] die Oktaven darüber.
String _raedchen(String akkorde, List<int> zaehne, {int hoch = 0}) => [
      for (final a in akkorde.split(' '))
        [for (final z in zaehne) '${a.split('+')[z].replaceAllMapped(RegExp(r'\d$'), (m) => '${int.parse(m[0]!) + hoch}')}:.5'].join(' '),
    ].map((t) => '$t |').join(' ');

/// Das Haus Unruh: „Die Uhr geht vor“. Ein Uhrwerk in c-Moll, dessen Bass in Halbtönen die
/// Treppe hinuntergeht. Das Fagott steht vor dem Schrank und fragt, die Klarinette sitzt im
/// Nebenzimmer und schlägt nach. Erst am Schluss reden beide zugleich. Die zweite Spur dreht
/// die Rädchen schneller, je weniger Zeit bleibt.
Partitur spielUnruh() {
  final p = Partitur(tempo: 120, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 1314, glanz: 0.9);
  const akkA = 'G3+C4+Eb4 G3+B3+D4 G3+C4+Eb4 G3+C4+Eb4 Ab3+C4+Eb4 G3+C4+Eb4 F#3+C4+D4 F3+B3+D4';
  const akkB = 'G3+Bb3+Eb4 Ab3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 Ab3+C4+Eb4 G3+Bb3+Eb4 A3+C4+Eb4 Ab3+B3+D4';
  const bassA =
      'C2:1 G2:1 C2:1 G2:1 | B1:1 G2:1 B1:1 G2:1 | Bb1:1 G2:1 Bb1:1 G2:1 | A1:1 Eb2:1 A1:1 Eb2:1 | Ab1:1 Eb2:1 Ab1:1 Eb2:1 | G1:1 Eb2:1 G1:1 Eb2:1 | F#1:1 D2:1 A1:1 D2:1 | G1:1 D2:1 F2:1 D2:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.14, locker: 0.004)
    ..spiele(bassA, v: 0.56)
    ..spiele(bassA, takt: 9, v: 0.58)
    ..spiele('Eb2:1 Bb1:1 Eb2:1 Bb1:1 | D2:1 Bb1:1 F2:1 Bb1:1 | C2:1 G2:1 C2:1 G2:1 | G1:1 D2:1 G1:1 D2:1 | Ab1:1 Eb2:1 Ab1:1 Eb2:1 | G1:1 Eb2:1 Bb1:1 Eb2:1 | A1:1 Eb2:1 F2:1 C2:1 | G1:1 D2:1 B1:1 D2:1 |', takt: 17, v: 0.58)
    ..spiele(bassA, takt: 33, v: 0.62);
  // Der Bass bleibt stehen, wenn alle horchen.
  p.stimme('kontrabass', klang: kontrabass, pegel: -22, hall: 0.2, locker: 0).spiele('C2:4 | r:4 | Ab1:4 | r:4 | F#1:4 | r:4 | G1:4 | G1:1 A1:1 B1:1 D2:1 |', takt: 25, v: 0.5);
  p.stimme('raedchen', klang: celesta, pegel: -27, hall: 0.3, lage: 0.35, locker: 0.004)
    ..spiele(_raedchen(akkA, const [0, 1, 2, 1, 0, 1, 2, 1], hoch: 2), v: 0.4)
    ..spiele(_raedchen(akkA, const [0, 1, 2, 1, 0, 2, 1, 2], hoch: 2), takt: 9, v: 0.36)
    ..spiele(_raedchen(akkB, const [0, 2, 1, 2, 0, 2, 1, 2], hoch: 1), takt: 17, v: 0.34)
    ..spiele(_raedchen(akkA, const [0, 1, 2, 1, 0, 1, 2, 1], hoch: 2), takt: 33, v: 0.4);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -26.5, hall: 0.14, lage: -0.25, locker: 0.006)
    ..begleite(akkA, const ['1:.35@.44 3:.35@.44'], v: 0.42)
    ..begleite(akkA, const ['1:.35@.44 3:.35@.44'], takt: 9, v: 0.42)
    ..begleite(akkB, const ['1:.6@.42 3:.6@.42'], takt: 17, v: 0.42)
    ..begleite(akkA, const ['1:.35@.46 3:.35@.46'], takt: 33, v: 0.44);
  // Vor dem Schrank: Was siehst du? Im Nebenzimmer: Moment, Seite vier.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.22, lage: -0.3, locker: 0.014)
    ..spiele('C3:1 Eb3:1 B3:1.5 G3:.5 | D3:1 F3:.5 D3:.5 B2:1 r:1 | r:4 | r:4 | Ab2:1 C3:1 Eb3:1 Ab3:1 | G3:1.5 Eb3:.5 C3:1 r:1 | r:4 | r:4 |', takt: 9, v: 0.56)
    ..spiele('r:4 | C3:.5 Eb3:.5 B2:1 r:2 | r:4 | C3:.5 Eb3:.5 Ab2:1 r:2 | r:4 | r:4 | r:4 | r:4 |', takt: 25, v: 0.46)
    ..spiele('r:2 G3:1 Eb3:1 | G3:1 B2:1 D3:1 r:1 | r:2 Eb3:1 C3:1 | Eb3:1 C3:.5 A2:.5 C3:1 r:1 | C3:1 Ab2:1 C3:1 Eb3:1 | Eb3:1.5 C3:.5 G2:1 r:1 | A2:1 D3:1 C3:1 A2:1 | G2:1 B2:1 D3:1 r:1 |', takt: 33, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.26, lage: 0.3, locker: 0.014)
    ..spiele('r:4 | r:4 | G4:1 C5:1 Eb5:1.5 C5:.5 | G4:1 A4:.5 C5:.5 Eb5:1 r:1 | r:4 | r:4 | D5:1 C5:.5 A4:.5 F#4:1 A4:1 | B4:1.5 D5:.5 G4:1 r:1 |', takt: 9, v: 0.54)
    ..spiele('r:4 | r:2.5 G4:.5 B4:1 | r:4 | r:2.5 Eb4:.5 G4:1 | r:4 | C5:.5 A4:.5 F#4:1 r:2 | r:4 | r:4 |', takt: 25, v: 0.44)
    ..spiele('C5:1 Eb5:1 B5:1.5 G5:.5 | D5:1 F5:.5 D5:.5 B4:1 r:1 | C5:1 Eb5:1 G5:1.5 Eb5:.5 | C5:1 Eb5:.5 C5:.5 A4:1 r:1 | Ab4:1 C5:1 Eb5:1 Ab5:1 | G5:1.5 Eb5:.5 C5:1 r:1 | D5:1 C5:.5 A4:.5 F#4:1 A4:1 | B4:1 D5:1 F5:1 r:1 |', takt: 33, v: 0.58);
  // Die gute Stube: Hier war es einmal gemütlich.
  p.stimme('vibraphon', klang: vibraphon, pegel: -22, hall: 0.34, lage: 0.1, locker: 0.012, nach: (b) => b.tremolo(4.6, 0.28)).spiele(
      'Eb5:1.5 F5:.5 G5:1 Bb5:1 | Ab5:1 F5:1 D5:2 | Eb5:1.5 D5:.5 C5:1 G5:1 | F5:.5 Eb5:.5 D5:1 Bb4:2 | C5:1.5 Eb5:.5 Ab5:1 G5:1 | G5:1 Eb5:1 Bb4:2 | A4:1 C5:1 Eb5:1 F5:1 | D5:1 Ab5:1 G5:1 r:1 |',
      takt: 17,
      v: 0.5);
  p.stimme('horchen', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: -0.1).spiele('C3+G3+Eb4:8 | Ab2+Eb3+C4:8 | F#2+C3+A3:8 | G2+D3+B3:7.5 r:.5 |', takt: 25, v: 0.36);
  p.stimme('spieluhr', klang: spieluhr, pegel: -24.5, hall: 0.36, lage: 0.2, locker: 0.006)
      .spiele('G5:1 C6:1 Eb6:1 B5:1 | r:4 | Ab5:1 C6:1 Eb6:1 D6:1 | r:4 | A5:1 C6:1 Eb6:1 F#5:1 | r:4 | G5:1 B5:1 D6:1 F6:1 | r:4 |', takt: 25, v: 0.44);
  // Der Kuckuck hat das letzte Wort, wie immer zu früh.
  p.stimme('kuckuck', linie: LinienArt.altflote, pegel: -23, hall: 0.3, lage: 0.45).spiele('F5:.5 D5:.5 r:1 F5:.5 D5:.5 r:1 |', takt: 32, v: 0.5);
  p.stimme('pendel', klang: uhrtick, pegel: -30, hall: 0.16, lage: -0.4, locker: 0)
    ..muster('6.6.', anzahl: 40, ton: 'A4')
    ..muster('.5.5', anzahl: 40, ton: 'E4');
  p.stimme('standuhr', klang: glockeRohr, pegel: -29, hall: 0.5, lage: -0.45, locker: 0)
    ..spiele('C5:4 |', v: 0.4)
    ..spiele('Eb5:4 |', takt: 17, v: 0.36)
    ..spiele('C5:4 |', takt: 33, v: 0.42);

  // --- Weniger Zeit ---
  const hetze = [0, 0, 1, 0, 0, 0, 2, 1];
  p.stimme('scharf', klang: staccato, pegel: -24.5, hall: 0.16, lage: 0.25, locker: 0.003, stamm: 'spannung')
    ..spiele(_raedchen(akkA, hetze), v: 0.46)
    ..spiele(_raedchen(akkA, hetze), takt: 9, v: 0.5)
    ..spiele(_raedchen(akkB, hetze), takt: 17, v: 0.48)
    ..spiele(_raedchen('F3+B3+D4 F3+B3+D4', hetze), takt: 31, v: 0.5)
    ..spiele(_raedchen(akkA, const [0, 2, 1, 2, 0, 2, 1, 2]), takt: 33, v: 0.56);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.3, lage: -0.25, stamm: 'spannung')
    ..spiele('G4+C5:4 | G4+B4:4 | G4+C5:4 | G4+C5:4 | Ab4+C5:4 | G4+C5:4 | F#4+C5:4 | F4+B4:4 |', v: 0.4)
    ..spiele('G4+Eb5:4 | G4+D5:4 | G4+Eb5:4 | A4+Eb5:4 | Ab4+Eb5:4 | G4+Eb5:4 | F#4+D5:4 | F4+D5:4 |', takt: 9, v: 0.42)
    ..spiele('G4+Bb4:4 | F4+Bb4:4 | G4+C5:4 | G4+Bb4:4 | Ab4+C5:4 | G4+Bb4:4 | A4+C5:4 | Ab4+B4:4 |', takt: 17, v: 0.42)
    ..spiele('C4+Eb4:8 | C4+Eb4:8 | C4+F#4:8 | B3+F4:8 |', takt: 25, v: 0.42)
    ..spiele('G4+Eb5:4 | G4+D5:4 | G4+Eb5:4 | A4+Eb5:4 | Ab4+Eb5:4 | G4+Eb5:4 | F#4+D5:4 | F4+D5:3.5 r:.5 |', takt: 33, v: 0.48);
  p.stimme('herz', klang: grossetrommel, pegel: -25, hall: 0.08, locker: 0.002, stamm: 'spannung')
    ..muster('7..5....', anzahl: 32)
    ..muster('7..57..5', takt: 33, anzahl: 8);
  p.stimme('ticken', klang: uhrtick, pegel: -27.5, hall: 0.12, lage: 0.3, locker: 0, stamm: 'spannung')
    ..muster('64546454', anzahl: 24, ton: 'E5')
    ..muster('64546454', takt: 25, anzahl: 8, ton: 'E5')
    ..muster('6565656565656565', takt: 33, anzahl: 8, ton: 'E5');
  p.stimme('wirbel', klang: kleinetrommel, pegel: -28, hall: 0.12, lage: 0.1, locker: 0.003, stamm: 'spannung')
    ..muster('....2...', anzahl: 24)
    ..muster('22223333 44556677', takt: 31, anzahl: 1, takteJeMuster: 2)
    ..muster('3.4.3.45', takt: 33, anzahl: 8);
  return p;
}

/// Bevor es losgeht: „Einer fehlt noch“. Eine kleine Bossa in g-Moll für den Tisch, an
/// dem noch Stühle frei sind. Sie hat keine Eile und fängt immer wieder von vorn an.
Partitur spielRunde() {
  final p = Partitur(tempo: 116, zaehler: 4, takte: 32, raum: Raum.zimmer, samen: 1313, glanz: 0.5);
  const bassA = 'G1:1.5 D2:.5 D2:1.5 G1:.5 | G1:1.5 D2:.5 D2:1.5 F1:.5 | Eb2:1.5 Bb1:.5 Bb1:1.5 Eb2:.5 | D2:1.5 A1:.5 A1:1.5 D2:.5 | G1:1.5 D2:.5 D2:1.5 G1:.5 | C2:1.5 G1:.5 G1:1.5 C2:.5 | A1:1.5 Eb2:.5 D2:1.5 F#1:.5 | G1:1.5 D2:.5 D2:1.5 D2:.5 |';
  const akkA = 'G3+Bb3+D4 F3+Bb3+D4 G3+Bb3+D4 F#3+C4+Eb4 F3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4/F#3+C4+Eb4 F3+Bb3+D4';
  const bassB = 'C2:1.5 G2:.5 G2:1.5 C2:.5 | F1:1.5 C2:.5 C2:1.5 F1:.5 | Bb1:1.5 F2:.5 F2:1.5 Bb1:.5 | Eb2:1.5 Bb1:.5 Bb1:1.5 Eb2:.5 | A1:1.5 Eb2:.5 Eb2:1.5 A1:.5 | D2:1.5 A1:.5 A1:1.5 D2:.5 | G1:1.5 D2:.5 B1:1.5 G1:.5 | D2:1.5 A1:.5 F#1:1.5 D2:.5 |';
  const akkB = 'G3+Bb3+Eb4 Eb3+A3+C4 F3+A3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 F3+B3+D4 F#3+C4+Eb4';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.08, locker: 0.006)
    ..spiele(bassA, v: 0.56)
    ..spiele(bassA, takt: 9, v: 0.56)
    ..spiele(bassB, takt: 17, v: 0.58)
    ..spiele(bassA, takt: 25, v: 0.58);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -23.5, hall: 0.18, lage: -0.25, locker: 0.008)
    ..begleite(akkA, const ['0:.9@.42 1.5:.4@.36 2.5:.9@.42', '.5:.4@.36 1.5:.4@.4 3:.8@.42'], v: 0.4)
    ..begleite(akkA, const ['0:.9@.42 1.5:.4@.36 2.5:.9@.42', '.5:.4@.36 1.5:.4@.4 3:.8@.42'], takt: 9, v: 0.4)
    ..begleite(akkB, const ['0:.9@.42 1.5:.4@.36 2.5:.9@.42', '.5:.4@.36 1.5:.4@.4 3:.8@.42'], takt: 17, v: 0.4)
    ..begleite(akkA, const ['0:.9@.42 1.5:.4@.36 2.5:.9@.42', '.5:.4@.36 1.5:.4@.4 3:.8@.42'], takt: 25, v: 0.4);
  p.stimme('altflote', linie: LinienArt.altflote, pegel: -21.5, hall: 0.34, lage: 0.15, locker: 0.018)
    ..spiele('r:.5 D5:.5 G4:.5 Bb4:1 F#5:1.5 | D5:3 r:1 | r:.5 D5:.5 Bb4:.5 G4:1 F4:1.5 | Eb4:1 F#4:1 A4:1 C5:1 | Bb4:1.5 A4:.5 G4:1.5 r:.5 | r:.5 Eb5:.5 C5:.5 G4:1 Bb4:1.5 | A4:1 C5:.5 Eb5:1 D5:.5 F#4:1 | G4:3 r:1 |', takt: 9, v: 0.5)
    ..spiele('r:.5 D5:.5 G4:.5 Bb4:1 F#5:1.5 | D5:3 r:1 | r:.5 D5:.5 Bb4:.5 G4:1 F4:1.5 | Eb4:1 F#4:1 A4:1 C5:1 | Bb4:1.5 A4:.5 G4:1.5 r:.5 | r:.5 Eb5:.5 C5:.5 G4:1 Bb4:1.5 | A4:1 C5:.5 Eb5:1 D5:.5 F#4:1 | G4:3 r:1 |', takt: 25, v: 0.5);
  p.stimme('vibraphon', klang: vibraphon, pegel: -24, hall: 0.34, lage: 0.35, locker: 0.01, nach: (b) => b.tremolo(4.8, 0.3))
    ..spiele('r:4 | r:2 F5:.5 D5:.5 Bb4:1 | r:4 | r:2 Eb5:.5 C5:.5 A4:1 | r:4 | r:2 Eb5:.5 G5:.5 Bb5:1 | r:4 | r:2 D5:.5 F5:.5 A5:1 |', v: 0.42)
    ..spiele('Eb5:1.5 G5:.5 Bb5:1 G5:1 | A5:1.5 F5:.5 Eb5:1 C5:1 | D5:1.5 F5:.5 A5:1 F5:1 | G5:1.5 Eb5:.5 D5:1 Bb4:1 | C5:1.5 Eb5:.5 G5:1 Eb5:1 | F#5:1.5 Eb5:.5 C5:1 A4:1 | B4:1.5 D5:.5 F5:1 Ab5:1 | F#5:1 Eb5:1 C5:1 A4:1 |', takt: 17, v: 0.46);
  p.stimme('holz', klang: randschlag, pegel: -31.5, hall: 0.16, lage: 0.3, locker: 0.004).muster('5..5..5. ..5..5..', anzahl: 32, takteJeMuster: 2);
  p.stimme('rassel', klang: besenTipp, pegel: -35, hall: 0.1, lage: -0.4, locker: 0.004).muster('43543454', anzahl: 32);
  return p;
}

/// Vor Gericht: „Die andere Hälfte des Satzes“, ein Einzug in f-Moll. Das Cembalo trägt die Robe
/// und punktiert jeden Schritt, das Cello sitzt auf der Anklagebank. Dann sagt das Fagott halbe
/// Sätze, und die Klarinette findet jedes Mal die andere Hälfte. Die zweite Spur zählt, wie viele
/// Stühle noch leer sind.
Partitur spielGericht() {
  final p = Partitur(tempo: 78, zaehler: 4, takte: 40, raum: Raum.saal, samen: 1317, glanz: 0.9);
  const akkA = 'Ab3+C4+F4 G3+Bb3+C4 Ab3+C4+F4 Ab3+Bb3+F4 Ab3+C4+F4 Ab3+C4+F4 Bb3+Db4+F4 G3+Bb3+E4';
  const akkB = 'Ab3+C4+Eb4 G3+Bb3+Eb4 Ab3+C4+F4 Ab3+Db4+F4 Bb3+Db4+F4 Ab3+C4+F4 G3+B3+F4 G3+Bb3+E4';
  const akkC = 'Ab3+C4+F4 G3+Bb3+E4 Ab3+C4+G4 Ab3+B3+F4 Ab3+C4+F4 Bb3+Db4+F4 Ab3+B3+F4 G3+Bb3+E4';
  const bassA =
      'F2:1 r:1 C2:1 r:1 | E2:1 r:1 C2:1 r:1 | Eb2:1 r:1 C2:1 r:1 | D2:1 r:1 Bb1:1 r:1 | Db2:1 r:1 Ab1:1 r:1 | C2:1 r:1 F1:1 r:1 | G1:1 r:1 Db2:1 r:1 | C2:1 G1:1 C2:1 r:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.22, locker: 0.006)
    ..spiele(bassA, v: 0.56)
    ..spiele('Ab1:1 r:1 Eb2:1 r:1 | G1:1 r:1 Eb2:1 r:1 | F1:1 r:1 C2:1 r:1 | Db2:1 r:1 Ab1:1 r:1 | Bb1:1 r:1 F2:1 r:1 | Ab1:1 r:1 C2:1 r:1 | G1:1 r:1 D2:1 r:1 | C2:1 r:1 G1:1 r:1 |', takt: 9, v: 0.52)
    ..spiele('F1:1 r:3 | E2:1 r:1 C2:1 r:1 | Eb2:1 r:3 | D2:1 r:1 Ab1:1 r:1 | Db2:1 r:3 | Bb1:1 r:1 F2:1 r:1 | G1:1 r:3 | C2:1 r:1 G1:1 r:1 |', takt: 17, v: 0.52)
    ..spiele(bassA, takt: 33, v: 0.6);
  // Alle stehen auf.
  const robe =
      'F4:1.5 F4:.5 Ab4:1.5 Ab4:.5 | E5:1.5 E5:.5 C5:1 r:1 | F5:1.5 Eb5:.5 C5:1.5 Ab4:.5 | Bb4:1.5 Ab4:.5 F4:1 r:1 | Db5:1.5 C5:.5 Bb4:1 Ab4:1 | C5:1.5 Ab4:.5 F4:1 r:1 | G4:1 Bb4:1 Db5:1 F5:1 | E5:2 r:2 |';
  p.stimme('cembalo', klang: cembalo, pegel: -23, hall: 0.28, lage: -0.18, locker: 0.006)
    ..spiele(robe, v: 0.56)
    ..spiele(robe, takt: 33, v: 0.62);
  p.stimme('cembalo links', klang: cembalo, pegel: -28.5, hall: 0.28, lage: -0.24, locker: 0.012)
    ..begleite(akkA, const ['0:1.3@.44 1.5:.4@.3 2:1.3@.4 3.5:.4@.3'], v: 0.42)
    ..begleite(akkA, const ['0:1.3@.46 1.5:.4@.32 2:1.3@.42 3.5:.4@.32'], takt: 33, v: 0.46);
  // Wer auf der Bank sitzt, für die es keine Lehne gibt.
  p.stimme('klavier', klang: filzklavier, pegel: -25.5, hall: 0.3, lage: 0.15, locker: 0.012).begleite(akkB, const ['1:.9@.36 2:.9@.32 3:.9@.3'], takt: 9, v: 0.38);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.34, lage: 0.12, locker: 0.014)
    ..spiele('C4:1.5 Db4:.5 Eb4:2 | Eb4:1 Db4:.5 Bb3:.5 G3:2 | Ab3:1 C4:1 F4:1.5 Eb4:.5 | Db4:3 r:1 | Db4:1 Eb4:.5 F4:.5 Gb4:1 F4:1 | Eb4:.5 C4:.5 Ab3:1 C4:2 | B3:1 D4:1 F4:1.5 D4:.5 | E4:2.5 r:1.5 |', takt: 9, v: 0.56)
    ..spiele('F3:2 Ab3:2 | G3:3 r:1 | C4:2 Ab3:2 | F3:3 r:1 | F3:2 Ab3:2 | Ab3:3 r:1 | Bb3:2 Db4:2 | C4:2.5 r:1.5 |', takt: 33, v: 0.46);
  // Die Anklage macht nach vier Tönen Schluss.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.26, lage: -0.32, locker: 0.012)
      .spiele('F2:.5 Ab2:.5 E3:1 r:2 | r:4 | Ab2:.5 C3:.5 G3:1 r:2 | r:4 | Db3:.5 F3:.5 C4:1 r:2 | r:4 | B2:.5 D3:.5 Ab3:1 r:2 | r:4 |', takt: 17, v: 0.58);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.32, lage: 0.3, locker: 0.014)
    ..spiele('r:4 | r:1 C5:1.5 Bb4:.5 G4:1 | r:4 | r:1 F5:1.5 D5:.5 B4:1 | r:4 | r:1 Bb4:.5 Db5:.5 F5:1.5 Db5:.5 | r:4 | r:1 E5:1 C5:1 r:1 |', takt: 17, v: 0.52)
    ..spiele('r:3 C5:1 | Bb4:1 G4:1 r:2 | r:3 F5:1 | D5:1 Bb4:1 r:2 | r:3 F5:1 | Eb5:1 C5:1 r:2 | r:4 | r:1 G4:1 C5:1 r:1 |', takt: 33, v: 0.42);
  p.stimme('harfe', klang: harfe, pegel: -27, hall: 0.36, lage: 0.35, locker: 0.012).begleite(akkC, const ['2:.5@.3 2.5:.5@.28 3:1@.3'], takt: 17, v: 0.36);
  // Die Tür zum Beratungszimmer ist zu.
  p.stimme('horchen', klang: gedaempfteStreicher, pegel: -26.5, hall: 0.44, lage: -0.05).spiele('F3+C4+Ab4:8 | Db3+Ab3+F4:8 | Bb2+F3+Db4:8 | C3+G3+E4:7.5 r:.5 |', takt: 25, v: 0.4);
  p.stimme('spieluhr', klang: celesta, pegel: -25.5, hall: 0.42, lage: 0.22, locker: 0.008).spiele('r:2 F5:1 Ab5:1 | E6:2 C6:1 r:1 | r:4 | r:2 Ab5:1 F5:1 | r:2 Db5:1 F5:1 | C6:2 Bb5:1 r:1 | r:4 | r:1 G5:1 Bb5:1 E6:1 |', takt: 25, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: 0.05)
    ..spiele('Ab3+C4+Eb4:4 | G3+Bb3+Eb4:4 | Ab3+C4+F4:4 | Ab3+Db4+F4:4 | Bb3+Db4+F4:4 | Ab3+C4+F4:4 | G3+B3+F4:4 | G3+C4+E4:3.5 r:.5 |', takt: 9, v: 0.34)
    ..spiele('Ab3+C4+F4:4 | G3+Bb3+C4:4 | Ab3+C4+F4:4 | Ab3+Bb3+F4:4 | Ab3+C4+F4:4 | Ab3+C4+F4:4 | Bb3+Db4+F4:4 | G3+Bb3+E4:3.5 r:.5 |', takt: 33, v: 0.4);
  // Die Saaluhr, und dreimal der Hammer.
  p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.24, lage: -0.42, locker: 0)
    ..muster('5...4...', anzahl: 40, ton: 'A4')
    ..muster('6.4.6.4.', takt: 25, anzahl: 8, ton: 'E5');
  p.stimme('hammer', klang: randschlag, pegel: -25, hall: 0.4, lage: 0.05, locker: 0)
    ..muster('....7.6.', takt: 8)
    ..muster('......7.', takt: 24)
    ..muster('....7676', takt: 40);
  p.stimme('pauke', klang: pauke, pegel: -26, hall: 0.36, locker: 0)
    ..muster('6.......', anzahl: 1, ton: 'F2')
    ..muster('5...5...', takt: 32, ton: 'C2')
    ..muster('7...4...', takt: 33, anzahl: 6, ton: 'F2')
    ..muster('6...6.66', takt: 40, ton: 'C2');

  // --- Es wird eng auf der Bank ---
  p.stimme('zitter', klang: zitterstreicher, pegel: -25.5, hall: 0.34, lage: -0.2, stamm: 'spannung')
    ..spiele('C4+F4:4 | C4+E4:4 | C4+F4:4 | Bb3+F4:4 | C4+F4:4 | C4+F4:4 | Db4+F4:4 | Bb3+E4:4 |', v: 0.36)
    ..spiele('C4+Eb4:4 | Bb3+Eb4:4 | C4+F4:4 | Db4+F4:4 | Db4+F4:4 | C4+F4:4 | B3+F4:4 | Bb3+E4:4 |', takt: 9, v: 0.4)
    ..spiele('C4+Ab4:4 | Bb3+G4:4 | C4+G4:4 | B3+Ab4:4 | C4+Ab4:4 | Db4+Bb4:4 | D4+B4:4 | E4+Bb4:4 |', takt: 17, v: 0.42)
    ..spiele('C4+Ab4:8 | Db4+Ab4:8 | Db4+Bb4:8 | C4+G4:8 |', takt: 25, v: 0.44)
    ..spiele('C5+F5:4 | Bb4+E5:4 | C5+F5:4 | Bb4+F5:4 | C5+F5:4 | C5+F5:4 | Db5+F5:4 | Bb4+E5:3.5 r:.5 |', takt: 33, v: 0.42);
  p.stimme('schritte', klang: staccato, pegel: -25.5, hall: 0.24, lage: 0.22, locker: 0.004, stamm: 'spannung')
    ..begleite(akkA, const ['.5:.3@.4 1.5:.3@.36 2.5:.3@.4 3.5:.3@.38'], v: 0.44)
    ..begleite(akkB, const ['.5:.3@.4 1.5:.3@.36 2.5:.3@.4 3.5:.3@.38'], takt: 9, v: 0.42)
    ..begleite(akkC, const ['0:.3@.44 .5:.3@.34 1:.3@.38 1.5:.3@.34 2:.3@.42 2.5:.3@.34 3:.3@.38 3.5:.3@.34'], takt: 17, v: 0.44)
    ..begleite(akkA, const ['0:.3@.48 .5:.3@.36 1:.3@.4 1.5:.3@.36 2:.3@.46 2.5:.3@.36 3:.3@.4 3.5:.3@.4'], takt: 33, v: 0.48);
  p.stimme('herz', klang: herzschlag, pegel: -23, hall: 0.12, locker: 0.002, stamm: 'spannung')
    ..muster('5...5...', anzahl: 24)
    ..muster('7.5.....', takt: 25, anzahl: 8)
    ..muster('7...6...', takt: 33, anzahl: 8);
  p.stimme('kontrabass', klang: kontrabass, pegel: -23.5, hall: 0.24, locker: 0, stamm: 'spannung')
    ..spiele('F1:8 | Db2:8 | Bb1:8 | C2:7.5 r:.5 |', takt: 25, v: 0.46)
    ..spiele('F1:4 | E1:4 | Eb2:4 | D2:4 | Db2:4 | C2:4 | G1:4 | C2:3.5 r:.5 |', takt: 33, v: 0.42);
  return p;
}

/// Hinter der Bühne, während vorn die Vorstellung läuft: „Auf losen Brettern“. Erst schleicht ein Fagott
/// zwischen den Kulissen herum. Dann spielt jemand den Walzer, zu dem hier einmal zwei Leute getanzt
/// haben, bevor die Bühne fertig war. Der eine von ihnen klatscht einen halben Takt zu früh.
Partitur spielBuntHinten() {
  final p = Partitur(tempo: 120, zaehler: 3, takte: 64, raum: Raum.saal, samen: 1318, glanz: 0.7);
  String eins(String s) => '${[for (final t in s.split(' ')) '$t:1 r:2'].join(' | ')} |';
  const akkA = 'G3+Bb3+D4 G3+Bb3+D4 F#3+A3+D4 F#3+C4+D4 G3+C4+Eb4 A3+C4+Eb4 F#3+A3+D4 F#3+C4+D4 G3+Bb3+D4 G3+B3+F4 G3+C4+Eb4 G3+C4+Eb4 G3+Db4+Eb4 F#3+C4+D4 G3+Bb3+D4 F#3+C4+D4';
  const akkB = 'F3+Bb3+D4 F3+Bb3+D4 G3+Bb3+Eb4 A3+Eb4+F4 A3+D4+F4 G3+B3+F4 G3+Bb3+Eb4 A3+Eb4+F4 F3+Bb3+D4 Ab3+Bb3+D4 G3+Bb3+Eb4 Gb3+Bb3+Eb4 F3+Bb3+D4 F3+B3+D4 G3+Bb3+Eb4 F3+Bb3+D4';
  const bassA = 'G2 D2 F#2 D2 C2 Eb2 D2 A1 G2 F2 Eb2 C2 Eb2 D2 G2 D2', bassB = 'Bb1 D2 C2 F2 D2 G2 C2 F2 Bb1 Ab1 G1 Gb1 F1 G1 C2 Bb1';
  p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.2, locker: 0.008)
    ..spiele(eins(bassA), v: 0.46)
    ..spiele(eins(bassB), takt: 17, v: 0.44)
    ..spiele(eins(bassA), takt: 33, v: 0.48)
    ..spiele(eins(bassB), takt: 49, v: 0.5);
  // Auf Zehenspitzen: Grundton, Terz, große Septime, Quinte.
  const schleicht = 'r:1 G2:1 Bb2:1 | F#3:2 D3:1 | r:1 F#2:1 A2:1 | C3:2 A2:1 | r:1 C3:1 Eb3:1 | A3:2 G3:1 | F#3:1 r:1 A2:1 | D3:1 r:2 | '
      'r:1 G2:1 Bb2:1 | F3:2 D3:1 | r:1 Eb3:1 D3:1 | C3:1 G2:1 Eb2:1 | Bb2:1 r:1 Db3:1 | C3:1 A2:1 F#2:1 | G2:1 r:1 D3:1 | G2:1 r:2 |';
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.24, lage: -0.3, locker: 0.014)
    ..spiele(schleicht, v: 0.5)
    ..spiele(schleicht, takt: 33, v: 0.52);
  // Oben auf dem Schnürboden antwortet etwas Kleines. Es hat keine Schuhe an.
  p.stimme('xylophon', klang: xylophon, pegel: -28, hall: 0.36, lage: 0.42, locker: 0.01)
    ..spiele('r:3 | r:3 | r:3 | r:1 F#5:.5 A5:.5 C6:1 | r:3 | r:3 | r:3 | r:1 D5:.5 F#5:.5 A5:1 | r:3 | r:3 | r:3 | r:1 G5:.5 Eb5:.5 C5:1 | r:3 | r:3 | r:1 Bb5:1 G5:1 | r:3 |', v: 0.42)
    ..spiele('r:3 | r:1 D6:1 r:1 | r:3 | r:1 F#5:.5 A5:.5 C6:1 | r:3 | r:1 Eb6:1 r:1 | r:3 | r:1 D5:.5 F#5:.5 A5:1 | r:3 | r:1 B5:1 r:1 | r:3 | r:1 G5:.5 Eb5:.5 C5:1 | r:3 | r:3 | r:1 Bb5:1 G5:1 | r:3 |', takt: 33, v: 0.44);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.26, lage: 0.12, locker: 0.012)
    ..begleite(akkA, const ['2:.4@.3'], v: 0.4)
    ..begleite(akkB, const ['1:.8@.34 2:.8@.28'], takt: 17, v: 0.44)
    ..begleite(akkA, const ['1:.4@.24 2:.4@.32'], takt: 33, v: 0.42)
    ..begleite(akkB, const ['1:.8@.38 2:.8@.32'], takt: 49, v: 0.48);
  // Der Walzer.
  const tanz = 'D5:2 F5:1 | Bb5:2 A5:1 | G5:2 Eb5:1 | C5:2.5 r:.5 | D5:2 F5:1 | B5:2 A5:1 | G5:1 F5:1 Eb5:1 | D5:1 C5:1.5 r:.5 | '
      'D5:2 F5:1 | D6:2 Bb5:1 | Bb5:2 G5:1 | Gb5:2.5 r:.5 | F5:2 D5:1 | Eb5:1 D5:1 B4:1 | C5:1 Eb5:1 A4:1 | Bb4:2 r:1 |';
  p.stimme('celesta', klang: celesta, pegel: -22.5, hall: 0.4, lage: 0.25, locker: 0.012).spiele(tanz, takt: 17, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.36, lage: -0.12, locker: 0.014)
      .spiele('D4:2 F4:1 | Bb4:2 A4:1 | G4:2 Eb4:1 | C4:2.5 r:.5 | D4:2 F4:1 | B4:2 A4:1 | G4:1 F4:1 Eb4:1 | D4:1 C4:1.5 r:.5 | D4:2 F4:1 | D5:2 Bb4:1 | Bb4:2 G4:1 | Gb4:2.5 r:.5 | F4:2 D4:1 | Eb4:1 D4:1 B3:1 | C4:1 Eb4:1 A3:1 | Bb3:2 r:1 |', takt: 49, v: 0.5);
  // Und beim zweiten Mal tanzt noch jemand mit.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.34, lage: 0.32, locker: 0.014)
      .spiele('F5:3 | D5:2 F5:1 | Eb5:3 | A5:1 G5:1 Eb5:1 | F5:3 | D5:2 F5:1 | Eb5:1 D5:1 C5:1 | F5:1 Eb5:1.5 r:.5 | F5:3 | Ab5:2 F5:1 | Eb5:3 | Eb5:1 Db5:1 Bb4:1 | D5:3 | B4:1 D5:1 F5:1 | Eb5:1 C5:1 Eb5:1 | D5:2 r:1 |', takt: 49, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.42, lage: 0.02)
    ..spiele('F3+Bb3+D4:6 | G3+Bb3+Eb4:3 | A3+C4+F4:3 | A3+D4+F4:3 | G3+B3+F4:3 | G3+Bb3+Eb4:3 | A3+C4+F4:3 | F3+Bb3+D4:3 | Ab3+Bb3+D4:3 | G3+Bb3+Eb4:3 | Gb3+Bb3+Eb4:3 | F3+Bb3+D4:3 | F3+B3+D4:3 | G3+Bb3+Eb4:3 | F3+Bb3+D4:2.5 r:.5 |', takt: 17, v: 0.32)
    ..spiele('F3+Bb3+D4:6 | G3+Bb3+Eb4:3 | A3+C4+F4:3 | A3+D4+F4:3 | G3+B3+F4:3 | G3+Bb3+Eb4:3 | A3+C4+F4:3 | F3+Bb3+D4:3 | Ab3+Bb3+D4:3 | G3+Bb3+Eb4:3 | Gb3+Bb3+Eb4:3 | F3+Bb3+D4:3 | F3+B3+D4:3 | G3+Bb3+Eb4:3 | F3+Bb3+D4:2.5 r:.5 |', takt: 49, v: 0.38);
  p.stimme('besen', klang: besenTipp, pegel: -35, hall: 0.12, lage: -0.1, locker: 0.006)
    ..muster('4.3.3.', takt: 17, anzahl: 16)
    ..muster('4.3.3.', takt: 49, anzahl: 16);
  p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.24, lage: -0.45, locker: 0)
    ..muster('5.....', anzahl: 16, ton: 'E5')
    ..muster('5.....', takt: 33, anzahl: 16, ton: 'E5');
  // Reihe neun.
  p.stimme('hand', klang: schnipsen, pegel: -27, hall: 0.55, lage: 0.6, locker: 0)
    ..muster('...6..', takt: 31)
    ..muster('...6..', takt: 63);
  return p;
}

/// „Hier wird aufgemacht“, dein Büro. Die vier Töne der Detektei (Grundton, Terz, Septime, Quinte)
/// stehen hier zum ersten Mal in Dur. Ein Bass, ein Klavier und jemand, der dabei pfeift: So klingt
/// ein leeres Zimmer, in dem man gern sitzt. Die zweite Spur sind die Leute. Je voller das Büro
/// steht, desto mehr von ihnen spielen mit.
Partitur spielBuero() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 48, swing: 0.62, raum: Raum.saal, samen: 1319, glanz: 0.8);
  const akkA = 'E3+A3+C4 F3+A3+C4 F3+Bb3+D4 E3+Bb3+D4 G3+C4+E4 F#3+C4+Eb4 F3+Bb3+D4 F3+Bb3+C4/E3+Bb3+C4 E3+A3+C4 Eb3+A3+C4 F3+A3+D4 F3+G3+Db4 G3+C4+E4 F3+B3+D4 F3+Bb3+D4/E3+Bb3+D4 D3+A3+C4';
  const akkB = 'F3+A3+D4 G3+Bb3+E4 G3+C4+E4 F3+A3+C4 F3+Bb3+D4 E3+Bb3+D4 E3+A3+C4 Eb3+A3+C4 F3+A3+D4 F3+Ab3+D4 F3+A3+C4 F#3+C4+Eb4 F3+B3+D4 F3+A3+B3 F3+Bb3+D4 E3+Bb3+Db4';
  const akkC = 'E3+A3+C4 F3+A3+C4 F3+Bb3+D4 E3+Bb3+D4 F3+A3+C#4 F3+A3+C4/F3+B3+D4 F3+Bb3+D4 F3+Bb3+C4/E3+Bb3+C4 E3+A3+C4 Eb3+A3+C4 F3+A3+D4 F3+G3+Db4 G3+C4+E4 F3+B3+D4 F3+Bb3+D4/E3+Bb3+D4 D3+A3+C4';

  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.06, locker: 0.012)
    ..spiele('F2:2 C2:1.5 E2:.5 | D2:2 A1:2 | G1:2 D2:1.5 F2:.5 | C2:2 E2:1 G2:1 | A1:2 E2:2 | D2:2 F#2:1 A2:1 | G2:2 D2:1 Bb1:1 | C2:2 G1:1 E2:1 | '
        'F2:2 C2:1.5 F2:.5 | Eb2:2 C2:1 A1:1 | Bb1:2 F2:2 | Bb1:2 Db2:1 G1:1 | A1:2 C2:2 | Ab1:2 B1:1 D2:1 | G1:2 C2:2 | F2:1 C2:1 F1:1 r:1 |', v: 0.62)
    // Zwei Schritte werden vier: Jemand geht auf und ab und denkt.
    ..spiele('Bb1:1 D2:1 F2:1 A2:1 | Bb2:1 G2:1 E2:1 C2:1 | A1:1 C2:1 E2:1 G2:1 | D2:1 F2:1 A2:1 F2:1 | G1:1 Bb1:1 D2:1 F2:1 | C2:1 E2:1 G2:1 Bb2:1 | F2:1 E2:1 D2:1 C2:1 | Eb2:1 C2:1 A1:1 F1:1 | '
        'Bb1:1 D2:1 F2:1 D2:1 | B1:1 D2:1 F2:1 Ab2:1 | C2:1 F2:1 A2:1 F2:1 | D2:1 F#2:1 A2:1 C2:1 | G1:1 B1:1 D2:1 F2:1 | G2:1 F2:1 D2:1 B1:1 | G1:1 Bb1:1 D2:1 F2:1 | C2:1 Bb1:1 G1:1 E2:1 |', takt: 17, v: 0.58)
    ..spiele('F2:2 C2:1.5 E2:.5 | D2:2 A1:2 | G1:2 D2:1.5 F2:.5 | C2:2 E2:1 G2:1 | D2:2 A1:2 | D2:2 G1:2 | G2:2 D2:1 Bb1:1 | C2:2 G1:1 E2:1 | '
        'F2:2 C2:1.5 F2:.5 | Eb2:2 C2:1 A1:1 | Bb1:2 F2:2 | Bb1:2 Db2:1 G1:1 | A1:2 C2:2 | Ab1:2 B1:1 D2:1 | G1:2 C2:2 | F2:1 C2:1 F1:1 r:1 |', takt: 33, v: 0.62);
  p.stimme('klavier links', klang: filzklavier, pegel: -27.5, hall: 0.22, lage: -0.14, locker: 0.014)
    ..begleite(akkA, const ['0:1.4@.42 2.5:1.1@.32', '1:1.2@.36 2.5:1.2@.34'], v: 0.42)
    ..begleite(akkB, const ['.5:1@.36 2:1.6@.4', '0:1.2@.4 1.5:2@.34'], takt: 17, v: 0.42)
    ..begleite(akkC, const ['0:1.4@.44 2.5:1.1@.34', '1:1.2@.38 2.5:1.2@.36'], takt: 33, v: 0.44);
  // Dieselben vier Töne, eine Terz heller.
  const weise = 'F4:.5 A4:.5 E5:2 r:1 | C5:1 A4:.5 F4:1.5 r:1 | G4:.5 Bb4:.5 F5:2 r:1 | E5:1 D5:.5 Bb4:1.5 r:1 | ';
  const schluss = 'F4:.5 A4:.5 E5:2 r:1 | Eb5:1 C5:.5 A4:1.5 r:1 | Bb4:.5 D5:.5 A5:2 F5:1 | G5:1 F5:.5 Db5:1.5 r:1 | C5:1 F5:.5 A4:.5 C5:2 | B4:1 D5:.5 F5:.5 Ab4:2 | Bb4:1 A4:.5 G4:.5 E4:1 G4:1 | F4:2 r:2 |';
  p.stimme('klavier', klang: barklavier, pegel: -22, hall: 0.24, lage: 0.06, locker: 0.012)
    ..spiele('$weise A4:.5 C5:.5 G5:1.5 E5:.5 C5:1 | Eb5:1 C5:.5 F#4:1.5 r:1 | r:.5 G4:.5 Bb4:.5 D5:.5 F5:1 D5:1 | C5:1.5 Bb4:.5 G4:1 r:1 | $schluss', v: 0.54)
    ..spiele('r:4 | r:4 | r:4 | r:2.5 A4:.5@.4 C5:.5@.4 F5:.5@.42 | r:4 | r:4 | r:2 C5:.5@.4 E5:.5@.4 A5:1@.42 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:3 E4:.5@.4 G4:.5@.44 |', takt: 17, v: 0.44)
    // Und einmal, kurz, in Moll: So hat sie auf der Treppe geklungen, bevor jemand aufgemacht hat.
    ..spiele('$weise r:1 D4:.5 F4:.5 C#5:2 | C5:.5 B4:.5 A4:2 r:1 | r:.5 G4:.5 Bb4:.5 D5:.5 F5:1 D5:1 | C5:1.5 Bb4:.5 G4:1 r:1 | $schluss', takt: 33, v: 0.58);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.32, lage: -0.1, locker: 0.014)
      .spiele('D4:1.5 F4:.5 A4:2 | G4:1.5 E4:.5 C4:2 | C4:1.5 E4:.5 G4:2 | F4:1.5 D4:.5 A3:2 | Bb3:1.5 D4:.5 F4:1 A4:1 | G4:1 Bb4:1 E4:2 | A4:3 G4:.5 F4:.5 | Eb4:3 r:1 | '
          'D4:1.5 F4:.5 D5:2 | D5:1 B4:1 Ab4:1 F4:1 | C5:2 A4:2 | C5:1 A4:1 F#4:2 | B4:1.5 G4:.5 F4:2 | D4:1 F4:1 A4:1 B4:1 | Bb4:3 A4:.5 G4:.5 | E4:2 Db4:1 r:1 |', takt: 17, v: 0.5);
  // Jemand pfeift bei der Arbeit. Es ist vermutlich Kubin.
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -29, hall: 0.4, lage: 0.3, locker: 0.02)
      .spiele('F5:.5 A5:.5 E6:2 r:1 | Eb6:1 C6:.5 A5:1.5 r:1 | Bb5:.5 D6:.5 A6:2 F6:1 | G6:1 F6:.5 Db6:1.5 r:1 | C6:1 F6:.5 A5:.5 C6:2 | B5:1 D6:.5 F6:.5 Ab5:2 | Bb5:1 A5:.5 G5:.5 E5:1 G5:1 | F5:2 r:2 |', takt: 41, v: 0.42);
  // Die Heizung hat auch einen Einsatz. Sie hat ein sehr gutes Gefühl für Pausen.
  p.stimme('heizung', klang: heizrohr, pegel: -31, hall: 0.35, lage: -0.45, locker: 0.004)
    ..spiele('r:1.5 C5:.5 C5:.5 F5:1.5 |', takt: 16, v: 0.4)
    ..spiele('r:1.5 C5:.5 C5:.5 F5:1.5 |', takt: 48, v: 0.44);
  p.stimme('uhr', klang: uhrtick, pegel: -36, hall: 0.2, lage: 0.45, locker: 0).muster('5...4...', anzahl: 48, ton: 'E5');

  // --- Die Leute ---
  p.stimme('gitarre', klang: schlaggitarre, pegel: -29, hall: 0.14, lage: 0.28, locker: 0.006, stamm: 'spannung')
    ..begleite(akkA, const ['0:.5@.36 1:.5@.5 2:.5@.38 3:.5@.52'], v: 0.44)
    ..begleite(akkB, const ['0:.5@.4 1:.5@.54 2:.5@.42 3:.5@.56'], takt: 17, v: 0.46)
    ..begleite(akkC, const ['0:.5@.4 1:.5@.54 2:.5@.42 3:.5@.56'], takt: 33, v: 0.48);
  p.stimme('besen', klang: besenKreis, pegel: -35, hall: 0.12, locker: 0.004, stamm: 'spannung').muster('5.6.', anzahl: 48, dauer: 1.4);
  p.stimme('tipp', klang: besenTipp, pegel: -35.5, hall: 0.14, lage: 0.08, stamm: 'spannung').muster('..5...52..5..452', anzahl: 48, takteJeMuster: 2);
  p.stimme('fuss', klang: hihatFuss, pegel: -39, hall: 0.1, lage: -0.3, stamm: 'spannung').muster('.5.5', anzahl: 48);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.32, lage: -0.3, locker: 0.014, stamm: 'spannung')
    ..spiele('r:2 C4:1 E4:1 | D4:2.5 r:1.5 | r:2 D4:1 F4:1 | E4:2.5 r:1.5 | r:2 E4:1 G4:1 | F#4:2 Eb4:1 r:1 | D4:3 r:1 | E4:2 G4:1 Bb4:1 | '
        'A4:2 r:2 | r:2 A4:1 C5:1 | D5:3 r:1 | Db5:2 Bb4:1 r:1 | A4:2 C5:1 r:1 | B4:2 Ab4:1 r:1 | Bb4:1 D5:1 C5:1 Bb4:1 | A4:1.5 C5:.5 F5:1 r:1 |', v: 0.48)
    ..spiele('r:3 F5:.5 D5:.5 | E5:2 r:2 | r:3 E5:.5 C5:.5 | D5:2 r:2 | r:2 D5:.5 F5:.5 A5:1 | A5:1 G5:.5 E5:1.5 r:1 | r:2 E5:.5 D5:.5 C5:1 | r:1 C5:.5 Eb5:.5 A5:1 G5:1 | '
        'F5:3 r:1 | r:2 F5:1 D5:1 | F5:2 C5:2 | Eb5:3 r:1 | r:1 D5:.5 F5:.5 A5:1 G5:1 | F5:2 D5:1 r:1 | r:1 D5:1 F5:1 A5:1 | G5:1.5 E5:.5 Db5:1 r:1 |', takt: 17, v: 0.46)
    ..spiele('r:2 C5:1 A4:1 | A4:2.5 r:1.5 | r:2 D5:1 Bb4:1 | Bb4:2.5 r:1.5 | r:3 A4:1 | A4:1 F4:1 G4:1 r:1 | Bb4:2 A4:1 Bb4:1 | A4:1.5 G4:.5 E4:1 Bb4:1 | '
        'A4:3 r:1 | r:2 A4:1 C5:1 | D5:2 F5:1 D5:1 | Db5:2 Bb4:1 r:1 | A4:2 C5:1 r:1 | D5:2 B4:1 r:1 | D5:1 C5:.5 Bb4:.5 C5:1 E5:1 | F5:2 C5:1 r:1 |', takt: 33, v: 0.52);
  p.stimme('vibraphon', klang: vibraphon, pegel: -27, hall: 0.36, lage: 0.4, nach: (b) => b.tremolo(5.2, 0.35), locker: 0.012, stamm: 'spannung')
    ..spiele('r:4 | r:3 E5:.5 G5:.5 | r:4 | r:3 D5:.5 G5:.5 | r:4 | r:3 A5:.5 F#5:.5 | r:4 | r:4 | r:4 | r:4 | r:4 | r:3 G5:.5 Bb5:.5 | r:4 | r:4 | r:4 | r:2 D5:.5 A5:.5 C6:1 |', v: 0.42)
    ..spiele('r:4 | r:2 Bb5:.5 G5:.5 E5:1 | r:4 | r:2 A5:.5 F5:.5 C5:1 | r:4 | r:3 D6:1 | C6:2 r:2 | r:4 | r:4 | r:1 B5:.5 D6:.5 F6:1 r:1 | r:4 | r:1 F#5:.5 A5:.5 C6:1 r:1 | r:4 | r:3 B5:.5 D6:.5 | r:4 | r:3 Bb5:.5 Db6:.5 |', takt: 17, v: 0.4)
    ..spiele('C6:2 r:2 | r:3 E5:.5 G5:.5 | r:4 | r:3 D5:.5 G5:.5 | E5:2 r:2 | r:3 F5:.5 B5:.5 | r:4 | r:4 | r:3 C5:1 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:2 D5:.5 A5:.5 C6:1 |', takt: 33, v: 0.42);
  // Beim letzten Mal klatschen zwei, die eigentlich nur kurz hereinschauen wollten.
  p.stimme('schnipsen', klang: schnipsen, pegel: -33, hall: 0.3, lage: 0.55, locker: 0.008, stamm: 'spannung').muster('.5.5', takt: 41, anzahl: 7);
  return p;
}

/// Im Foyer, bevor es losgeht: „Kassandra behält recht“. Hinter der Saaltür stimmt das Orchester. An der Kasse
/// weiß eine Celesta jedes Mal schon vorher, wie die Klarinette gleich weitermacht. Die glaubt ihr nicht und
/// spielt es dann doch.
Partitur spielKasse() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 40, swing: 0.62, raum: Raum.saal, samen: 1321, glanz: 0.7);
  const akkA = 'F#3+A3+C#4 F#3+A3+D#4 G3+B3+D4 G3+C#4+E4 F#3+A3+D4/F#3+C4+D4 G3+B3+D4/G3+Bb3+E4 F#3+A3+D4 G3+B3+D4/G3+C#4+E4';
  const akkEnde = 'F#3+A3+C#4 F#3+A3+D#4 G3+B3+D4 G3+C#4+E4 F#3+A3+D4/F#3+C4+D4 G3+B3+D4/G3+Bb3+E4 F#3+A3+D4/G3+C#4+E4 F#3+A3+B3';
  const akkB = 'F#3+B3+D4 E3+A#3+C#4 F#3+A3+D4 G#3+D4+F#4 G3+C4+E4 F#3+C4+E4 F#3+B3+D4/G3+Bb3+E4 G3+D4+E4/G3+C#4+E4';
  const bassA = 'D2:2 A1:2 | B1:2 F#2:1 D#2:1 | E2:2 B1:2 | A1:2 E2:1 C#2:1 | D2:2 C2:2 | B1:2 Bb1:2 | A1:2 B1:2 | E2:1 B1:1 A1:1 C#2:1 | ';
  const bassEnde = 'D2:2 A1:2 | B1:2 F#2:1 D#2:1 | E2:2 B1:2 | A1:2 E2:1 C#2:1 | D2:2 C2:2 | B1:2 Bb1:2 | A1:2 A1:1 C#2:1 | D2:1 A1:1 D2:1 r:1 | ';

  // Hinter der Saaltür: ein A, dann stimmen alle, wie sie wollen.
  p.stimme('saal', klang: streicher, pegel: -33, hall: 0.8, lage: 0.35, kette: [() => Filter.tief(1100)])
    ..spiele('A3:4@.4 | A3+E4:4@.5 | D3+A3+E4:4@.55 | G3+D4+A4:3@.5 r:1 |', v: 0.5)
    ..spiele('A3:4@.4 | D3+A3:4@.45 | A3+E4:4@.5 | G3+D4+A4:3@.45 r:1 |', takt: 37, v: 0.5);
  p.stimme('oboe im saal', linie: LinienArt.klarinette, pegel: -33, hall: 0.8, lage: 0.45, kette: [() => Filter.tief(1500)])
    ..spiele('A4:4 | A4:3 r:1 | r:1 E5:.5 D5:.5 C#5:.5 B4:.5 A4:1 | r:4 |', v: 0.5)
    ..spiele('r:4 | A4:4 | A4:2 D5:.25 E5:.25 F#5:.25 G5:.25 A5:1 | r:4 |', takt: 37, v: 0.5);
  // Drinnen übt einer noch schnell seine vier Töne.
  p.stimme('trompete im saal', linie: LinienArt.trompete, pegel: -35, hall: 0.85, lage: 0.5, kette: [() => Filter.tief(1300)])
    ..spiele('r:2 D4:.5 F4:.5 C5:1 | A4:2 r:2 |', takt: 3, v: 0.5)
    ..spiele('r:3 D4:.5 F4:.5 | C5:1.5 r:2.5 | r:2 D4:.5 F4:.5 C5:1 | A4:1.5 r:2.5 |', takt: 21, v: 0.5);

  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08, locker: 0.01)
    ..spiele('r:4 | r:4 | r:4 | r:2 A1:1 C#2:1 | $bassA$bassEnde', v: 0.6)
    ..spiele('G1:1 B1:1 D2:1 G2:1 | F#2:1 C#2:1 A#1:1 F#1:1 | B1:1 D2:1 F#2:1 A2:1 | E2:1 G#2:1 F#2:1 E2:1 | A1:1 C2:1 E2:1 G2:1 | D2:1 E2:1 F#2:1 D2:1 | G2:1 D2:1 Bb1:1 G1:1 | A1:2 E2:1 C#2:1 |', takt: 21, v: 0.58)
    ..spiele(bassEnde, takt: 29, v: 0.62)
    ..spiele('B1:2 E2:2 | A1:2 r:2 | r:4 | r:2 A1:1 C#2:1 |', takt: 37, v: 0.5);
  p.stimme('klavier', klang: barklavier, pegel: -26.5, hall: 0.2, lage: -0.2, locker: 0.012)
    ..begleite(akkA, const ['1:.6@.42 2.5:.5@.36 3:.6@.4', '.5:.5@.36 1:.8@.42 3:.6@.38'], takt: 5, v: 0.42)
    ..begleite(akkEnde, const ['1:.6@.42 2.5:.5@.36 3:.6@.4', '.5:.5@.36 1:.8@.42 3:.6@.38'], takt: 13, v: 0.42)
    ..begleite(akkB, const ['0:1.4@.42 2:1.6@.4', '0:1.4@.42 1.5:2@.38'], takt: 21, v: 0.42)
    ..begleite(akkEnde, const ['1:.6@.46 2.5:.5@.38 3:.6@.44', '.5:.5@.38 1:.8@.46 3:.6@.42'], takt: 29, v: 0.46);
  p.stimme('zupfer', klang: pizzicato, pegel: -28, hall: 0.3, lage: 0.25, locker: 0.008)
    ..begleite(akkA, const ['1:.4@.5 3:.4@.5'], takt: 5, v: 0.5)
    ..begleite(akkEnde, const ['1:.4@.5 3:.4@.5'], takt: 13, v: 0.5)
    ..begleite(akkEnde, const ['1:.4@.56 2.5:.4@.4 3:.4@.56'], takt: 29, v: 0.54);

  const weise = 'F#4:1 A4:.5 C#5:1.5 B4:1 | A4:1 F#4:.5 D#4:1.5 r:1 | G4:1 B4:.5 D5:1.5 C#5:1 | B4:1 G4:.5 E4:1.5 r:1 | F#4:.5 A4:.5 D5:1 C5:1 A4:1 | B4:1.5 D5:.5 Bb4:1 G4:1 | ';
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.3, lage: -0.12, locker: 0.012)
    ..spiele('$weise A4:1.5 F#4:.5 B4:1 A4:1 | G4:1 E4:1 C#4:1 r:1 | $weise A4:1 D5:1 F#5:1 E5:1 | D5:2 r:2 |', takt: 5, v: 0.55)
    ..spiele('r:4 | r:4 | r:4 | r:4 | E5:1.5 G5:.5 C5:1 B4:1 | A4:1.5 F#4:.5 C5:1 D5:1 | B4:1 D5:1 Bb4:1 E5:1 | D5:2 C#5:1 r:1 |', takt: 21, v: 0.55)
    ..spiele('$weise A4:1 D5:1 F#5:1 E5:1 | D5:2 r:2 |', takt: 29, v: 0.6);
  // Sie weiß es immer schon einen Takt vorher.
  p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.42, lage: 0.4, locker: 0.006)
    ..spiele('r:4 | r:4 | r:4 | r:2 F#5:1 A5:.5 C#6:.5 | r:4 | r:2 r:.5 G5:.5 B5:.5 D6:.5 | r:4 | r:2 r:.5 F#5:.5 A5:.5 D6:.5 | r:2 B5:.5 D6:.5 Bb5:1 | r:2 r:.5 A5:.5 F#5:1 | r:3 G5:.5 E5:.5 | r:2 r:.5 F#5:.5 A5:.5 C#6:.5 | '
        'r:4 | r:2 r:.5 G5:.5 B5:.5 D6:.5 | r:4 | r:2 r:.5 F#5:.5 A5:.5 D6:.5 | r:2 B5:.5 D6:.5 Bb5:1 | r:1 A5:.5 D6:.5 F#6:1 E6:1 | r:2 r:.5 D6:.5 r:1 | r:1 B5:.5 D6:.5 F#6:1.5 r:.5 |', v: 0.5)
    ..spiele('r:4 | r:3 F#6:.5 A6:.5 | r:4 | r:2 E6:.5 G6:.5 C6:1 | r:4 | r:3 B5:.5 D6:.5 | r:4 | r:2 r:.5 F#5:.5 A5:.5 C#6:.5 |', takt: 21, v: 0.46)
    ..spiele('r:4 | r:2 r:.5 G5:.5 B5:.5 D6:.5 | r:4 | r:2 r:.5 F#5:.5 A5:.5 D6:.5 | r:2 B5:.5 D6:.5 Bb5:1 | r:1 A5:.5 D6:.5 F#6:1 E6:1 | r:4 | r:1 D6:.5 F#6:.5 B6:2 |', takt: 29, v: 0.52);
  // Die Garderobe hat eine eigene Meinung.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -22, hall: 0.26, lage: 0.15, locker: 0.014)
    ..spiele('B3:1.5 D4:.5 F#4:1 E4:1 | C#4:1.5 A#3:.5 F#3:2 | D4:1.5 F#4:.5 A4:1 G4:1 | F#4:1.5 D4:.5 G#3:2 | r:4 | r:2 C4:1 A3:1 | G3:2 Bb3:1 C#4:1 | D4:1 E4:1 A3:1 r:1 |', takt: 21, v: 0.52)
    ..spiele('D3:1 F#3:.5 A3:1.5 r:1 | r:2 B3:1 A3:1 | G3:1 B3:.5 E3:1.5 r:1 | r:2 G3:1 E3:1 | D3:1 F#3:1 C3:1 D3:1 | G3:1.5 B3:.5 Bb3:1 C#4:1 | D4:1 A3:1 G3:1 C#3:1 | D3:2 r:2 |', takt: 29, v: 0.46);
  p.stimme('geige', linie: LinienArt.geige, pegel: -26, hall: 0.4, lage: -0.4, locker: 0.014)
      .spiele('r:4 | r:1 A5:.5 F#5:.5 D#5:2 | r:4 | r:1 B5:.5 G5:.5 E5:2 | F#5:1 A5:1 D6:1 C6:1 | B5:1.5 D6:.5 Bb5:2 | A5:1 D6:1 F#6:1 E6:1 | D6:3 r:1 |', takt: 29, v: 0.48);

  p.stimme('besen', klang: besenKreis, pegel: -34, hall: 0.12, locker: 0.004).muster('5.6.', takt: 5, anzahl: 32, dauer: 1.1);
  p.stimme('tipp', klang: besenTipp, pegel: -34, hall: 0.14, lage: 0.1).muster('..5...52..5..452', takt: 5, anzahl: 32, takteJeMuster: 2);
  // Dreimal klingeln, dann bitte die Plätze einnehmen.
  p.stimme('hausgong', klang: vibraphon, pegel: -27, hall: 0.6, lage: -0.45, nach: (b) => b.tremolo(5.4, 0.3)).spiele('A4:1.5 F#4:1.5 D4:1 | r:4 | A4:1.5 F#4:1.5 D4:1 | r:4 |', takt: 37, v: 0.5);
  return p;
}

/// Das Gerücht: „Ich sag es nur dir“, c-Moll auf Zehenspitzen. Die Klarinette flüstert vier Takte
/// weiter, und jeder, der sie hört, versteht einen Ton falsch. Am Ende steht es in der Zeitung,
/// in C-Dur, mit gestopfter Trompete, und die Klarinette erkennt es nicht wieder.
Partitur spielGeruecht() {
  final p = Partitur(tempo: 118, zaehler: 4, takte: 40, swing: 0.6, raum: Raum.zimmer, samen: 1323, glanz: 0.6);
  // Bass: schleicht, bleibt stehen, horcht.
  const schritt = 'C2:.5 r:1 G1:.5 C2:.5 r:1.5 | B1:.5 r:1 G1:.5 D2:.5 r:1.5 | Bb1:.5 r:1 F1:.5 Bb1:.5 r:1.5 | Eb2:.5 r:.5 Bb1:.5 r:.5 G1:.5 r:.5 B1:.5 r:.5 | ';
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.1, locker: 0.006)
    ..spiele('$schritt $schritt $schritt $schritt', v: 0.55)
    // Es spricht sich herum: Aus dem Schleichen wird Gehen.
    ..spiele('C2:1 Eb2:1 G2:1 Eb2:1 | B1:1 D2:1 F2:1 D2:1 | E2:1 C2:1 Bb1:1 D2:1 | Eb2:1 G2:1 F2:1 G1:1 |', takt: 17, v: 0.56)
    ..spiele('A1:1 C2:1 E2:1 A2:1 | D2:1 F2:1 A2:1 F2:1 | G1:1 B1:1 D2:1 F2:1 | E2:1 C#2:1 A1:1 G1:1 |', takt: 21, v: 0.58)
    ..spiele('F2:1 C2:1 F1:1 A1:1 | F#1:1 A1:1 C2:1 Eb2:1 | G1:1 G2:1 F2:1 D2:1 | G1:1 A1:1 B1:1 D2:1 |', takt: 25, v: 0.6)
    ..spiele('C2:1 E2:1 G2:1 E2:1 | D2:1 G2:1 B1:1 G1:1 | F2:1 A2:1 D2:1 G1:1 | C2:1 G1:1 C2:1 r:1 |', takt: 29, v: 0.66)
    ..spiele('r:4 | r:4 | C2:.5 r:3.5 | r:4 | C2:.5 r:1 G1:.5 C2:.5 r:1.5 | C2:.5 r:1 G1:.5 C2:.5 r:1.5 | Ab1:.5 r:1 Eb2:.5 Ab1:.5 r:1.5 | G1:.5 r:.5 D2:.5 r:.5 G1:.5 r:.5 B1:.5 r:.5 |', takt: 33, v: 0.52);
  p.stimme('zupfer', klang: pizzicato, pegel: -28.5, hall: 0.2, lage: -0.3, locker: 0.006)
    ..begleite('Eb4+G4 D4+F4 D4+F4 Eb4+G4 Eb4+G4 D4+F4 D4+F4 Eb4+G4 Eb4+A4 D4+F4 D4+G4 Eb4+G4 Eb4+G4 D4+F4 D4+G#4 Eb4+G4', const ['1:.4@.46 3:.4@.4', '1:.4@.46 2.5:.3@.34 3:.4@.4'], v: 0.45)
    ..begleite('Eb4+G4 D4+F4 E4+Bb4 Eb4+G4 C4+E4 F4+A4 F4+B4 E4+G4 A4+C5 A4+C5 F4+B4 F4+B4 E4+G4 F4+B4 F4+A4/F4+B4 E4+C5', const ['1:.4@.5 3:.4@.5', '.5:.3@.36 1:.4@.5 3:.4@.5'], takt: 17, v: 0.5)
    ..begleite('r r r r Eb4+G4 Eb4+G4 Eb4+Ab4 D4+F4', const ['1:.4@.42 3:.4@.36'], takt: 33, v: 0.42);

  // So war es wirklich.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.24, lage: -0.35, locker: 0.01)
    ..spiele('G4:.5 r:.5 Ab4:.5 G4:.5 C5:1 r:1 | Eb5:.5 D5:.5 C5:.5 B4:.5 G4:1 r:1 | F4:.5 r:.5 G4:.5 F4:.5 Bb4:1 r:1 | D5:.5 C5:.5 Bb4:.5 Ab4:.5 G4:1 r:1 |', v: 0.42)
    // Hinten im Raum hört sie zu und wird unruhig.
    ..spiele('r:3 Eb5:1 | r:3 B4:1 | r:3 Bb4:.5 C5:.5 | r:2 D5:1 B4:1 | C5:1 r:2 E5:1 | F5:1 r:2 A5:1 | G5:1 r:1 D5:.5 F5:.5 B4:1 | r:1 E5:1 C#5:1 A4:1 | C5:2 r:2 | Eb5:2 C5:2 | B4:1 D5:1 F5:1 G5:1 | F5:1 D5:1 B4:1 G4:1 |', takt: 17, v: 0.4)
    // Was? So hat sie das nie gesagt.
    ..spiele('r:2 G4:.5 Ab4:.5 B4:1 | r:1 G4:.5 Ab4:.5 Eb5:2 | r:4 | r:1 F#5:.5 G5:.5 r:2 | r:4 | r:1.5 G4:.5 Ab4:.5 G4:.5 C5:1 | r:2 Eb5:.5 D5:.5 C5:1 | B4:1 r:3 |', takt: 33, v: 0.44);
  // Der Erste hat fast alles richtig verstanden.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -22, hall: 0.22, lage: 0.35, locker: 0.012)
    ..spiele('G3:.5 r:.5 Ab3:.5 G3:.5 C4:1 r:1 | Eb4:.5 D4:.5 C4:.5 B3:.5 F3:1 r:1 | F3:.5 r:.5 G3:.5 F3:.5 Bb3:1 r:1 | D4:.5 C4:.5 Bb3:.5 A3:.5 G3:1 r:1 |', takt: 5, v: 0.46)
    ..spiele('r:1 G3:.5 A3:.5 C4:1 r:1 | r:1 F3:.5 A3:.5 D4:1 r:1 | r:1 B3:.5 D4:.5 F4:1 r:1 | E4:.5 C#4:.5 A3:1 G3:1 r:1 |', takt: 21, v: 0.46)
    ..spiele('r:2 C4:.5 A3:.5 F#3:1 |', takt: 26, v: 0.46)
    ..spiele('r:3 G3:.5 C3:.5 |', takt: 32, v: 0.5);
  // Der Zweite hört am liebsten, was er schon immer wusste.
  p.stimme('altflote', linie: LinienArt.altflote, pegel: -22, hall: 0.3, lage: -0.1, locker: 0.014)
    ..spiele('G4:.5 r:.5 A4:.5 G4:.5 C5:1 r:1 | F5:.5 D5:.5 C5:.5 B4:.5 F4:1 r:1 | F4:.5 r:.5 G4:.5 F4:.5 B4:1 r:1 | D5:.5 C5:.5 Bb4:.5 A4:.5 G4:1 r:1 |', takt: 9, v: 0.46)
    ..spiele('r:1 C5:.5 E5:.5 G5:1 r:1 | r:1 A4:.5 C5:.5 F5:1 r:1 | r:1 G5:.5 F5:.5 D5:1 r:1 | r:1 G5:.5 E5:.5 C#5:1 r:1 |', takt: 21, v: 0.42);
  // Der Dritte schmückt aus.
  p.stimme('xylophon', klang: xylophon, pegel: -25, hall: 0.24, lage: 0.2, locker: 0.004)
    ..spiele('G5:.5 G5:.5 A5:.5 G5:.5 D6:.5 D6:.5 r:1 | F6:.5 Eb6:.5 D6:.5 B5:.5 F5:.5 F5:.5 r:1 | F5:.5 F5:.5 G#5:.5 F5:.5 B5:.5 B5:.5 r:1 | D6:.5 C6:.5 B5:.5 A5:.5 G5:.5 G5:.5 r:1 |', takt: 13, v: 0.46)
    ..spiele('C6:.5 A5:.5 F5:.5 A5:.5 C6:1 r:1 | C6:.5 A5:.5 F#5:.5 A5:.5 Eb6:1 r:1 | D6:.5 B5:.5 G5:.5 B5:.5 F6:1 r:1 | G6:.25 F6:.25 D6:.5 B5:.5 G5:.5 F5:.5 D5:.5 B4:1 |', takt: 25, v: 0.5)
    ..spiele('C6:.5 r:3.5 | r:4 | r:4 | r:2 E6:.5 G6:.5 C7:.5 r:.5 |', takt: 29, v: 0.5);
  // Der Vierte hat es von jemandem, der dabei war.
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.28, lage: 0.1, locker: 0.012)
    ..spiele('G3:.5 r:.5 A3:.5 G3:.5 D4:1.5 Eb4:.5 | F4:.5 Eb4:.5 D4:.5 B3:.5 F3:1 r:1 | E3:.5 r:.5 G3:.5 E3:.5 Bb3:1.5 r:.5 | D4:.5 C4:.5 Bb3:.5 A3:.5 G3:1 B3:1 |', takt: 17, v: 0.5)
    ..spiele('A3:1 r:1 C4:1 A3:1 | A3:1 r:1 F#3:1 Eb3:1 | D3:1 r:1 G3:2 | G3:3 r:1 |', takt: 25, v: 0.5);
  // Und so steht es morgen auf der Titelseite.
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -22, hall: 0.28, lage: 0, locker: 0.01, kette: [() => Filter.hoch(420), () => Filter.glocke(1700, 4, q: 0.9), () => Filter.hochRegal(4200, -7)])
      .spiele('G4:.5 G4:.5 A4:.5 B4:.5 E5:1 C5:1 | G5:.5 F5:.5 E5:.5 D5:.5 B4:1 G4:.5 B4:.5 | A4:.5 A4:.5 C5:.5 F5:.5 D5:.5 F5:.5 A5:1 | G5:.5 E5:.5 D5:.5 C5:1 r:1.5 |', takt: 29, v: 0.62);

  // Psst.
  p.stimme('psst', klang: besenKreis, pegel: -36, hall: 0.18, lage: 0.4, locker: 0.006)
    ..muster('..4.....', anzahl: 16, dauer: 0.7)
    ..muster('..5...4.', takt: 17, anzahl: 12, dauer: 0.5)
    ..muster('..4.....', takt: 37, anzahl: 4, dauer: 0.7);
  p.stimme('tipp', klang: besenTipp, pegel: -36, hall: 0.12, lage: -0.15, locker: 0.004)
    ..muster('...4...3', takt: 5, anzahl: 12)
    ..muster('4.545.54', takt: 17, anzahl: 12)
    ..muster('5.656.65', takt: 29, anzahl: 3);
  p.stimme('schnipsen', klang: schnipsen, pegel: -31, hall: 0.3, lage: -0.5, locker: 0.006)
    ..muster('.4.4', anzahl: 12)
    ..muster('.5.5', takt: 13, anzahl: 19)
    ..muster('.4.4', takt: 37, anzahl: 4);
  // Die Schreibmaschine schreibt mit, sobald es sich lohnt.
  p.stimme('tasten', klang: schreibtaste, pegel: -34, hall: 0.12, lage: 0.5, locker: 0.012)
    ..muster('5.45.545', takt: 25, anzahl: 6)
    ..muster('5545....', takt: 31);
  p.stimme('zeile', klang: zeilenende, pegel: -32, hall: 0.2, lage: 0.5, locker: 0).spiele('r:3 C5:1 |', takt: 32, v: 0.5);
  return p;
}

/// Kurbel und Klavier: „Einlass ab halb acht“, für Klavier, Geige und Cello, so wie es 1928 in jedem kleinen
/// Kino saß. Erst läuft der Projektor an, dann schleicht jemand übers Dach, dann singt die Nachtigall. Im
/// vorletzten Takt fehlen drei Bilder.
Partitur spielKino() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 44, raum: Raum.saal, samen: 1928, glanz: 0.72);
  const akkA = 'E3+G3+B3 E3+G3+C4 E3+A3+C4 D#3+A3+B3 E3+G3+B3 E3+G3+C4 E3+A3+C4/D#3+A3+B3 E3+G3+B3';
  const bassA = 'E2:1 r:1 B1:1 r:1 | C2:1 r:1 G1:1 r:1 | A1:1 r:1 E2:1 r:1 | B1:1 r:1 F#1:1 r:1 | E2:1 r:1 B1:1 r:1 | C2:1 r:1 G1:1 r:1 | A1:1 r:1 B1:1 r:1 | E2:1 B1:1 E1:1 r:1 | ';
  const akkB = 'E3+G3+B3 E3+G3+C4 D3+G3+B3 D3+F#3+A3 E3+G3+B3 E3+G3+C4 E3+A3+C4/D#3+A3+B3 E3+G3+B3';
  const bassB = 'E2:1 r:1 B1:1 r:1 | C2:1 r:1 G1:1 r:1 | G1:1 r:1 D2:1 r:1 | D2:1 r:1 A1:1 r:1 | E2:1 r:1 B1:1 r:1 | C2:1 r:1 G1:1 r:1 | A1:1 r:1 B1:1 r:1 | E2:1 r:1 D2:1 r:1 | ';
  const akkC = 'D3+G3+B3 D3+F#3+A3 E3+G3+B3 D3+F#3+B3 E3+G3+C4 D3+G3+B3 E3+A3+C4/D3+F#3+C4 D3+G3+B3';
  const bassC = 'G2:1 r:1 D2:1 r:1 | D2:1 r:1 A1:1 r:1 | E2:1 r:1 B1:1 r:1 | B1:1 r:1 F#2:1 r:1 | C2:1 r:1 G1:1 r:1 | G1:1 r:1 B1:1 r:1 | A1:1 r:1 D2:1 r:1 | G1:1 B1:1 D2:1 r:1 | ';
  // Übers Dach, auf Zehenspitzen.
  const schleicher = 'E4:.5 r:.5 G4:.5 r:.5 D#5:1 B4:1 | C5:.5 B4:.5 A4:.5 B4:.5 G4:1 r:1 | A4:.5 r:.5 C5:.5 r:.5 F#5:1 E5:1 | D#5:.5 E5:.5 D#5:.5 C5:.5 B4:1 r:1 | '
      'E4:.5 r:.5 G4:.5 r:.5 D#5:1 B4:1 | C5:.5 E5:.5 D5:.5 C5:.5 B4:1 G4:1 | F#4:.5 A4:.5 C5:.5 E5:.5 D#5:1 B4:1 | E5:1 r:3 | ';
  const lied = 'B4:1.5 E5:.5 G5:1 F#5:.5 E5:.5 | D5:1.5 E5:.5 C5:2 | B4:1.5 D5:.5 G5:1 A5:.5 B5:.5 | A5:3 G5:.5 F#5:.5 | G5:1.5 F#5:.5 E5:1 B4:1 | C5:1.5 D5:.5 E5:1 G5:1 | F#5:.5 E5:.5 D5:.5 C5:.5 B4:1 D#5:1 | E5:3.5 r:.5 | ';
  const liedC = 'B5:1 B5:.5 A5:.5 G5:1 D5:1 | A5:1 A5:.5 G5:.5 F#5:2 | G5:1 G5:.5 F#5:.5 E5:1 B4:1 | D5:3 B4:.5 D5:.5 | E5:1 G5:.5 E5:.5 C5:1 E5:1 | D5:1 G5:.5 D5:.5 B4:1 D5:1 | C5:.5 D5:.5 E5:.5 F#5:.5 A5:1 F#5:1 | G5:3.5 r:.5 | ';

  p.stimme('klavier links', klang: barklavier, pegel: -23, hall: 0.2, lage: -0.12, locker: 0.008)
    ..spiele('r:4 | r:4 | B1:.5 B2:.5 B1:.5 B2:.5 B1:.5 B2:.5 B1:.5 B2:.5 | B1:1 r:3 |', v: 0.44)
    ..spiele(bassA, takt: 5, v: 0.5)
    ..spiele(bassB, takt: 13, v: 0.5)
    ..spiele(bassC, takt: 21, v: 0.54)
    ..spiele(bassB, takt: 29, v: 0.56)
    ..spiele(bassA.replaceFirst('E2:1 B1:1 E1:1 r:1 | ', 'E2:1 r:3 | '), takt: 37, v: 0.46);
  p.stimme('klavier nachschlag', klang: barklavier, pegel: -27, hall: 0.2, lage: -0.05, locker: 0.008)
    ..begleite(akkA, const ['1:.5@.4 3:.5@.38'], takt: 5, v: 0.4)
    ..begleite(akkB, const ['1:.5@.42 3:.5@.4'], takt: 13, v: 0.42)
    ..begleite(akkC, const ['1:.5@.46 2.5:.4@.34 3:.5@.44'], takt: 21, v: 0.44)
    ..begleite(akkB, const ['1:.5@.46 3:.5@.44 3.5:.4@.34'], takt: 29, v: 0.46)
    ..begleite('E3+G3+B3 E3+G3+C4 E3+A3+C4 D#3+A3+B3 E3+G3+B3 r r r', const ['1:.5@.36 3:.5@.34'], takt: 37, v: 0.36);
  p.stimme('klavier rechts', klang: barklavier, pegel: -21, hall: 0.22, lage: 0.12, locker: 0.01)
    ..spiele('r:4 | r:4 | F#4+A4:.25 B4:.25 F#4+A4:.25 B4:.25 F#4+A4:.25 B4:.25 F#4+A4:.25 B4:.25 A4+C5:.25 D#5:.25 A4+C5:.25 D#5:.25 A4+C5:.25 D#5:.25 A4+C5:.25 D#5:.25 | B4+D#5+A5:1 r:3 |', v: 0.42)
    ..spiele(schleicher, takt: 5, v: 0.52)
    // Während die Geige singt, läuft unten jemand davon.
    ..spiele('r:4 | r:2 G4:.5 A4:.5 G4:.5 E4:.5 | r:4 | F#4:.5 A4:.5 D5:.5 F#5:.5 r:2 | r:4 | r:2 E5:.5 D5:.5 C5:.5 G4:.5 | r:4 | E4:.25 F#4:.25 G4:.25 A4:.25 B4:.25 C5:.25 D5:.25 D#5:.25 E5:1 r:1 |', takt: 13, v: 0.4)
    ..spiele('D5+G5:.5 r:.5 B4:.5 r:.5 D5:.5 B4:.5 G4:1 | D5+F#5:.5 r:.5 A4:.5 r:.5 D5:.5 A4:.5 F#4:1 | E5+G5:.5 r:.5 B4:.5 r:.5 E5:.5 B4:.5 G4:1 | D5+F#5:.5 r:.5 B4:.5 r:.5 D5:.5 C#5:.5 B4:1 | '
        'E5+G5:.5 r:.5 C5:.5 r:.5 E5:.5 C5:.5 G4:1 | D5+G5:.5 r:.5 B4:.5 r:.5 D5:.5 B4:.5 G4:1 | C5:.5 E5:.5 A5:.5 E5:.5 C5:.5 D5:.5 F#5:.5 A5:.5 | G5:.5 D5:.5 B4:.5 D5:.5 G4:1 r:1 |', takt: 21, v: 0.42)
    ..spiele('E5:.25 G5:.25 B5:.25 G5:.25 E5:.25 G5:.25 B5:.25 G5:.25 E5:1 r:1 | E5:.25 G5:.25 C6:.25 G5:.25 E5:.25 G5:.25 C6:.25 G5:.25 E5:1 r:1 | D5:.25 G5:.25 B5:.25 G5:.25 D5:.25 G5:.25 B5:.25 G5:.25 D5:1 r:1 | D5:.25 F#5:.25 A5:.25 F#5:.25 D5:.25 F#5:.25 A5:.25 F#5:.25 D5:1 r:1 | '
        'E5:.25 G5:.25 B5:.25 G5:.25 E5:.25 G5:.25 B5:.25 G5:.25 E5:1 r:1 | E5:.25 G5:.25 C6:.25 G5:.25 E5:.25 G5:.25 C6:.25 G5:.25 E5:1 r:1 | A5:.5 C6:.5 E6:1 D#6:1 B5:1 | E6:1 r:3 |', takt: 29, v: 0.38)
    // Und wieder schleicht wer. Dann fehlen drei Bilder.
    ..spiele(schleicher.substring(0, schleicher.indexOf('F#4:.5 A4:.5 C5:.5')), takt: 37, v: 0.42)
    ..spiele('F#4:.5 A4:.5 r:3 | r:2 E5:1 r:1 |', takt: 43, v: 0.44);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.36, lage: 0.35, locker: 0.014)
    ..spiele('r:4 | r:4 | B4:4 | A5:1 r:3 |', v: 0.42)
    ..spiele(lied, takt: 13, v: 0.54)
    ..spiele(liedC, takt: 21, v: 0.58)
    ..spiele(lied, takt: 29, um: 0, v: 0.6);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23, hall: 0.34, lage: -0.4, locker: 0.014)
    ..spiele('r:4 | r:4 | r:4 | r:4 | r:4 | r:3 E3:.5 G3:.5 | A3:3 r:1 | r:3 B2:1 | r:4 | r:3 G3:1 | A3:2 B3:2 | E3:3 r:1 |', takt: 1, v: 0.42)
    ..spiele('G3:3 B3:1 | C4:3 G3:1 | B3:2 G3:2 | F#3:2 A3:2 | B3:3 G3:1 | C4:2 E3:2 | A3:2 F#3:2 | G3:2 D3:2 |', takt: 21, v: 0.46)
    ..spiele('E3:2 G3:1 B3:1 | C4:2 B3:1 A3:1 | G3:2 B3:1 D4:1 | F#3:3 A3:1 | B3:2 G3:1 E3:1 | G3:2 C4:1 E4:1 | A3:2 B3:2 | E3:3.5 r:.5 |', takt: 29, v: 0.5);
  // Der Projektor. Er wird nie müde, aber er war schon einmal jünger.
  p.stimme('kurbel', klang: besenTipp, pegel: -36, hall: 0.08, lage: 0.6, locker: 0.004)
    ..muster('3...3...3..3..3.', anzahl: 1)
    ..muster('3.3.3.3.33333333', takt: 2, anzahl: 1)
    ..muster('4333433343334333', takt: 3, anzahl: 40)
    ..muster('4333............', takt: 43);
  p.stimme('klappe', klang: randschlag, pegel: -33, hall: 0.2, lage: 0.6).muster('....5...........', takt: 43);
  p.stimme('triangel', klang: celesta, pegel: -32, hall: 0.5, lage: 0.5).spiele('B6:1 r:3 |', takt: 21, v: 0.4);
  return p;
}

/// Hotel Sonderbar: „Zimmer frei“. Nachts um drei an der Rezeption, g-Moll, im Halbschlaf. Der Bass geht
/// auf Socken, das Vibraphon zählt die Schlüssel, und die Heizung hat zu allem eine Meinung. Zwischendurch
/// passiert zwei Takte lang gar nichts, denn um drei passiert meistens gar nichts.
Partitur spielHotel() {
  final p = Partitur(tempo: 69, zaehler: 4, takte: 36, swing: 0.62, raum: Raum.saal, samen: 303, glanz: 0.5);
  const akkA = 'G3+Bb3+D4+E4 G3+C#4+E4 A3+C4+Eb4/F#3+C4+E4 G3+Bb3+D4 G3+Bb3+D4+E4 G3+Bb3+Eb4/A3+Eb4+G4 Bb3+D4+F4/G3+Bb3+D4 A3+C4+Eb4/F#3+C4+Eb4';
  const akkEnde = 'G3+Bb3+D4+E4 G3+C#4+E4 A3+C4+Eb4/F#3+C4+E4 G3+Bb3+D4 G3+C4+Eb4 A3+C4+Eb4/F#3+C4+Eb4 G3+Bb3+D4+E4 r';
  const akkB = 'G3+Bb3+D4 F3+A3+C4 Eb3+G3+Bb3/A3+Eb4+G4 A3+D4+F4 G3+Bb3+D4 G3+C#4+E4 G3+C4+D4 F#3+C4+Eb4';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.12, locker: 0.014)
    ..spiele('G1:2 r:1 D2:1 | A1:2 r:2 | C2:2 D2:1.5 r:.5 | G1:2 r:2 | G1:2 r:1 Bb1:1 | C2:2 F1:2 | Bb1:2 Eb2:2 | A1:2 D2:1 r:1 |', takt: 3, v: 0.5)
    ..spiele('G1:2 r:1 D2:1 | A1:2 r:2 | C2:2 D2:1.5 r:.5 | G1:2 F1:2 | Eb2:2 C2:2 | A1:2 D2:2 | G1:3 r:1 | r:4 |', takt: 11, v: 0.52)
    ..spiele('Eb2:2 Bb1:2 | D2:2 A1:2 | C2:2 F1:2 | Bb1:2 F2:1 r:1 | Eb2:2 Bb1:2 | A1:2 E2:2 | D2:2 A1:2 | D2:3 r:1 |', takt: 19, v: 0.54)
    ..spiele('G1:2 r:1 D2:1 | A1:2 r:2 | C2:2 D2:1.5 r:.5 | G1:2 r:2 | Eb2:2 C2:2 | A1:2 D2:2 | G1:3 r:1 | r:4 |', takt: 27, v: 0.5);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.4, lage: 0.25, locker: 0.014, nach: (b) => b.tremolo(4.2, 0.4))
    ..spiele('D5:1.5 Bb4:.5 F#5:2 | r:4 |', v: 0.4)
    ..begleite(akkA, const ['1:2.6@.34', '.5:1.2@.32 2.5:1.4@.3'], takt: 3, v: 0.36)
    ..begleite(akkEnde, const ['1:2.6@.34', '.5:1.2@.32 2.5:1.4@.3'], takt: 11, v: 0.36)
    ..begleite(akkEnde, const ['1:2.6@.32', '.5:1.2@.3 2.5:1.4@.28'], takt: 27, v: 0.34);
  // Einer schläft im Sessel in der Halle und singt dabei.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.34, lage: -0.25, locker: 0.02)
    ..spiele('r:1 G3:.5 Bb3:.5 F#4:1.5 D4:.5 | E4:2 r:2 | Eb4:.5 D4:.5 C4:1 A3:1 F#3:1 | G3:2 r:2 | r:1 G3:.5 Bb3:.5 F#4:1 G4:1 | Bb4:1.5 G4:.5 Eb4:1 C4:1 | D4:1.5 F4:.5 Bb3:2 | r:4 |', takt: 3, v: 0.44)
    ..spiele('r:1 G3:.5 Bb3:.5 F#4:1.5 D4:.5 | E4:1 G4:1 F4:1 C#4:1 | Eb4:.5 D4:.5 C4:1 A3:1 F#3:1 | G3:1 Bb3:1 D4:2 | Eb4:1.5 G4:.5 C4:2 | Eb4:1 C4:.5 A3:.5 F#3:2 | G3:3 r:1 | r:4 |', takt: 11, v: 0.46);
  // Oben im Haus träumt jemand vom Walzer.
  p.stimme('flöte', linie: LinienArt.altflote, pegel: -23.5, hall: 0.5, lage: 0.35, locker: 0.02)
    ..spiele('Bb4:1.5 D5:.5 G5:2 | F5:1.5 D5:.5 A4:2 | G4:1 Bb4:.5 Eb5:.5 G5:1 F5:1 | D5:3 r:1 | Bb4:1.5 D5:.5 G5:1.5 A5:.5 | Bb5:1 G5:1 E5:1 C#5:1 | D5:2 C5:1 G4:1 | A4:2.5 r:1.5 |', takt: 19, v: 0.42)
    ..spiele('r:4 | r:3 F5:.5 E5:.5 | Eb5:1 r:3 | r:2 D5:.5 Bb4:.5 r:1 | r:4 | r:2 Eb5:1 C5:.5 A4:.5 | r:4 | r:4 |', takt: 27, v: 0.34);
  p.stimme('harmonium', klang: harmonium, pegel: -32, hall: 0.4, lage: -0.3)
      .begleite(akkB, const ['0:3.8@.36'], takt: 19, v: 0.36);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23, hall: 0.3, lage: -0.15, locker: 0.02)
      .spiele('r:1 G3:.5 Bb3:.5 F#4:1.5 D4:.5 | E4:2 r:2 | Eb4:.5 D4:.5 C4:1 A3:1 F#3:1 | G3:2 r:2 | Eb3:1.5 G3:.5 C3:2 | Eb3:1 C3:.5 A2:.5 D3:2 | G2:3 r:1 | r:4 |', takt: 27, v: 0.44);
  // Die Celesta ist die Glocke auf dem Tresen: Jemand traut sich nicht, richtig zu drücken.
  p.stimme('glocke', klang: celesta, pegel: -29, hall: 0.55, lage: 0.5)
    ..spiele('r:4 | r:2 D6:1 r:1 |', v: 0.36)
    ..spiele('r:2.5 D6:.5 r:1 |', takt: 10, v: 0.34)
    ..spiele('r:1 D6:.5 D6:.5 r:2 |', takt: 18, v: 0.38)
    ..spiele('r:1 D6:1 r:2 |', takt: 34, v: 0.32);
  p.stimme('heizung', klang: heizrohr, pegel: -30, hall: 0.4, lage: -0.6, locker: 0.03)
    ..spiele('r:2 G3:.5 G3:.5 r:1 |', takt: 6, v: 0.4)
    ..spiele('r:3 G3:.5 D3:.5 |', takt: 18, v: 0.42)
    ..spiele('r:2 G3:.34 G3:.33 G3:.33 r:1 |', takt: 30, v: 0.36)
    ..spiele('r:2.5 D3:1 r:.5 |', takt: 36, v: 0.42);
  p.stimme('besen', klang: besenKreis, pegel: -37, hall: 0.16, locker: 0.01).muster('4...4...', takt: 3, anzahl: 32, dauer: 1.8);
  p.stimme('uhr', klang: uhrtick, pegel: -40, hall: 0.2, lage: 0.6, locker: 0).muster('4.3.', anzahl: 36);
  return p;
}

/// Gesucht!: „Ich hab nur kurz geschaut“. Ein Fagott schleicht in d-Moll durch die Speisekammer. Jedes Mal, wenn
/// jemand kommt, bleibt alles stehen, und es pfeift ganz unschuldig in Dur. Einmal hilft das nicht, dann wird acht
/// Takte lang gerannt. Die zweite Spur ist die Uhr am Handgelenk: Sie bleibt nicht stehen, wenn die anderen erstarren.
Partitur spielGesucht() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 40, swing: 0.6, raum: Raum.zimmer, samen: 1329, glanz: 0.6);
  // Acht Takte schleichen, zweimal erstarren.
  const gang = 'D2:.5 r:1 A1:.5 D2:.5 r:1.5 | C2:.5 r:1 A1:.5 C2:.5 r:1.5 | B1:.5 r:1 F2:.5 B1:.5 r:1.5 | A1:.5 r:3.5 | '
      'G1:.5 r:1 D2:.5 G1:.5 r:1.5 | D2:.5 r:1 A1:.5 F2:.5 r:1.5 | E2:.5 r:.5 Bb1:.5 r:.5 A1:.5 r:.5 C#2:.5 r:.5 | D2:.5 r:3.5 | ';
  const zupf = 'r:1 F4+B4:.4 r:1.6 F4+B4:.4 r:.6 | r:1 F4+A4:.4 r:1.6 F4+A4:.4 r:.6 | r:1 D4+F4:.4 r:1.6 D4+F4:.4 r:.6 | C#4+G4:.4 r:3.6 | '
      'r:1 G4+Bb4:.4 r:1.6 G4+Bb4:.4 r:.6 | r:1 F4+A4:.4 r:1.6 F4+A4:.4 r:.6 | r:1 D4+G4:.4 r:1.6 C#4+G4:.4 r:.6 | F4+A4:.4 r:3.6 | ';
  const weise = 'D3:.5 r:.5 F3:.5 r:.5 A3:1 G#3:.5 A3:.5 | B3:1 A3:.5 F3:.5 D3:1 r:1 | D3:.5 r:.5 F3:.5 r:.5 B3:1 A3:.5 B3:.5 | C#4:.5 r:3.5 | '
      'G3:.5 r:.5 Bb3:.5 r:.5 E4:1 D4:.5 C#4:.5 | D4:1 A3:.5 F3:.5 A3:1 r:1 | G3:.5 Bb3:.5 D4:.5 E4:.5 C#4:1 A3:1 | D3:.5 r:3.5 | ';
  const flucht = 'F2:1 A2:1 C3:1 A2:1 | Eb2:1 F2:1 A2:1 C3:1 | Bb1:1 D2:1 F2:1 D2:1 | B1:1 D2:1 F2:1 Ab2:1 | C2:1 F2:1 A2:1 F2:1 | D2:1 F#2:1 A2:1 C3:1 | G1:1 B1:1 D2:1 F2:1 | A1:1 C#2:1 E2:1 G2:1 | ';

  p.stimme('bass', klang: kontrabass, pegel: -21.5, hall: 0.08, locker: 0.006)
    ..spiele('r:4 | D2:.5 r:1 A1:.5 D2:.5 r:1.5 | r:4 | D2:.5 r:1 A1:.5 C2:.5 r:.5 C#2:.5 r:.5 |', v: 0.5)
    ..spiele(gang, takt: 5, v: 0.6)
    ..spiele(gang, takt: 13, v: 0.62)
    ..spiele(flucht, takt: 21, v: 0.66)
    ..spiele(gang, takt: 29, v: 0.54)
    ..spiele('Bb1:.5 r:1 F2:.5 Bb1:.5 r:1.5 | A1:.5 r:1 E2:.5 A1:.5 r:1.5 | D2:.5 r:3.5 | r:4 |', takt: 37, v: 0.46);
  p.stimme('zupfer', klang: pizzicato, pegel: -26.5, hall: 0.2, lage: -0.25, locker: 0.006)
    ..spiele(zupf, takt: 5, v: 0.46)
    ..spiele(zupf, takt: 13, v: 0.5)
    ..spiele(zupf, takt: 29, v: 0.42)
    ..spiele('r:1 D4+F4:.4 r:1.6 D4+F4:.4 r:.6 | r:1 C#4+G4:.4 r:1.6 C#4+G4:.4 r:.6 | r:4 | r:4 |', takt: 37, v: 0.38);
  // Der, der hier gar nicht sein dürfte.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.2, lage: 0.1, locker: 0.01)
    ..spiele(weise, takt: 5, v: 0.56)
    ..spiele('r:3 A2:.5 D3:.5 | r:4 | r:3 F3:.5 B2:.5 | A2:.5 r:3.5 | r:3 D3:.5 G2:.5 | r:4 | E3:1 r:1 A2:1 r:1 | D3:.5 r:3.5 |', takt: 13, v: 0.48)
    ..spiele('r:4 | r:4 | F3:.5 D3:.5 Bb2:1 r:2 | D3:.5 F3:.5 Ab3:1 r:2 | r:4 | r:4 | r:4 | r:2 E3:.5 C#3:.5 A2:1 |', takt: 21, v: 0.5)
    ..spiele(weise, takt: 29, v: 0.5)
    ..spiele('r:2 D3:.5 F3:.5 Bb3:1 | r:2 C#3:.5 E3:.5 G3:1 | D3:.5 r:3.5 | r:4 |', takt: 37, v: 0.42);
  // Beim zweiten Mal sind sie zu zweit. Die Klarinette kennt den Weg.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.26, lage: -0.3, locker: 0.012)
    ..spiele(weise, takt: 13, um: 12, v: 0.54)
    ..spiele('r:3 F5:.5 G5:.5 | A5:1 r:3 | r:3 D5:.5 F5:.5 | Ab5:1 r:3 | r:3 C5:.5 F5:.5 | A5:.5 F#5:.5 r:3 | r:2 B4:.5 D5:.5 F5:1 | E5:.5 C#5:.5 A4:1 r:2 |', takt: 21, v: 0.5);
  // Ist da jemand? Nein, nein. Hier pfeift nur einer.
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -25.5, hall: 0.36, lage: 0.35, locker: 0.014)
    ..spiele('r:1 E6:.5 D6:.5 C#6:.5 E6:.5 A5:1 |', takt: 8, v: 0.5)
    ..spiele('r:1 F#5:.5 A5:.5 D6:.5 A5:.5 B5:1 |', takt: 12, v: 0.5)
    ..spiele('r:1 A5:.5 B5:.5 A5:.5 F#5:.5 D5:1 |', takt: 20, v: 0.5)
    ..spiele('r:1 E6:.5 D6:.5 C#6:.5 E6:.5 A5:1 |', takt: 32, v: 0.46)
    ..spiele('r:1 F#5:.5 A5:.5 D6:.5 F#6:.5 E6:.5 C#6:.5 |', takt: 36, v: 0.46);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -23.5, hall: 0.28, lage: -0.05, locker: 0.012, kette: [() => Filter.hoch(420), () => Filter.glocke(1700, 4, q: 0.9), () => Filter.hochRegal(4200, -7)])
    ..spiele('r:3 F4:.5 A4:.5 | r:4 | r:4 | r:1 E5:.5 C#5:.5 A4:1 r:1 |', takt: 13, v: 0.5)
    ..spiele('r:4 | r:3 D5:.5 F5:.5 |', takt: 17, v: 0.5)
    // Halt! Stehen bleiben!
    ..spiele('r:4 | r:2 C5:.5 C5:.5 A4:1 | r:4 | r:2 D5:.5 D5:.5 B4:1 | r:4 | r:2 D5:.5 D5:.5 C5:1 | r:4 | r:2 E5:.5 E5:.5 G5:1 |', takt: 21, v: 0.6);
  p.stimme('xylophon', klang: xylophon, pegel: -24, hall: 0.2, lage: 0.25, locker: 0.004)
      .spiele('C6:.5 A5:.5 F5:.5 A5:.5 C6:.5 D6:.5 C6:1 | A5:.5 C6:.5 Eb6:.5 C6:.5 A5:1 r:1 | Bb5:.5 D6:.5 F6:.5 D6:.5 Bb5:.5 C6:.5 D6:1 | B5:.5 D6:.5 F6:.5 D6:.5 Ab5:1 r:1 | '
        'A5:.5 C6:.5 F6:.5 C6:.5 A5:.5 F5:.5 A5:1 | F#5:.5 A5:.5 C6:.5 A5:.5 Eb6:1 D6:1 | B5:.5 D6:.5 F6:.5 E6:.5 D6:.5 B5:.5 G5:1 | A5:.5 G5:.5 E5:.5 C#5:.5 A4:1 r:1 |', takt: 21, v: 0.52);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -27, hall: 0.1, lage: -0.35, locker: 0.004)
      .begleite('A3+C4+F4 A3+C4+Eb4 Bb3+D4+F4 Ab3+B3+D4 A3+C4+F4 A3+C4+F#4 B3+D4+F4 G3+C#4+E4', const ['1:.3@.5 3:.3@.52', '1:.3@.5 2.5:.3@.4 3:.3@.5'], takt: 21, v: 0.48);
  // Eine Idee. Und zum Schluss: das Licht im Kühlschrank.
  p.stimme('celesta', klang: celesta, pegel: -27, hall: 0.4, lage: 0.4, locker: 0.004)
    ..spiele('r:3 D6:.5 A6:.5 |', takt: 6, v: 0.44)
    ..spiele('r:3 D6:.5 A6:.5 |', takt: 30, v: 0.44)
    ..spiele('r:4 | r:1 A5:.5 D6:.5 F#6:.5 A6:1.5 |', takt: 39, v: 0.46);
  // Zwei Schuhe, einer davon knarrt.
  p.stimme('links', klang: randschlag, pegel: -31, hall: 0.2, lage: -0.3, locker: 0.006, kette: [() => Filter.tief(1200)])
    ..muster('4.......', anzahl: 4)
    ..muster('5...4...', takt: 5, anzahl: 3)
    ..muster('5...4...', takt: 9, anzahl: 3)
    ..muster('5...4...', takt: 13, anzahl: 3)
    ..muster('5...4...', takt: 17, anzahl: 3)
    ..muster('5.5.5.5.', takt: 21, anzahl: 8)
    ..muster('5...4...', takt: 29, anzahl: 3)
    ..muster('5...4...', takt: 33, anzahl: 3)
    ..muster('4.......', takt: 37, anzahl: 2);
  p.stimme('rechts', klang: randschlag, pegel: -32, hall: 0.2, lage: 0.3, locker: 0.006, kette: [() => Filter.hoch(700)])
    ..muster('...3....', anzahl: 4)
    ..muster('...4....', takt: 5, anzahl: 3)
    ..muster('...4....', takt: 9, anzahl: 3)
    ..muster('...4....', takt: 13, anzahl: 3)
    ..muster('...4....', takt: 17, anzahl: 3)
    ..muster('.4.4.4.4', takt: 21, anzahl: 8)
    ..muster('...4....', takt: 29, anzahl: 3)
    ..muster('...4....', takt: 33, anzahl: 3)
    ..muster('...3....', takt: 37, anzahl: 2);
  p.stimme('schnipsen', klang: schnipsen, pegel: -31, hall: 0.24, lage: -0.45, locker: 0.006)
    ..muster('.4.4', takt: 13, anzahl: 3)
    ..muster('.4.4', takt: 17, anzahl: 3)
    ..muster('.5.5', takt: 21, anzahl: 8)
    ..muster('.4.4', takt: 29, anzahl: 3);
  p.stimme('besen', klang: besenTipp, pegel: -32, hall: 0.1, lage: 0.08, locker: 0.004)
    ..muster('4.535.54', takt: 21, anzahl: 7)
    ..muster('45556667', takt: 28);

  // --- Die Uhr läuft ---
  const motorA = 'D3:.5 D3:.5 A3:.5 D3:.5 F3:.5 D3:.5 A3:.5 B3:.5 | D3:.5 D3:.5 A3:.5 D3:.5 F3:.5 D3:.5 A3:.5 F3:.5 | B2:.5 B2:.5 F3:.5 B2:.5 D3:.5 B2:.5 F3:.5 A3:.5 | A2:.5 A2:.5 E3:.5 A2:.5 G3:.5 A2:.5 E3:.5 C#3:.5 | '
      'G2:.5 G2:.5 D3:.5 G2:.5 Bb2:.5 G2:.5 D3:.5 E3:.5 | D3:.5 D3:.5 A3:.5 D3:.5 F3:.5 D3:.5 A3:.5 F3:.5 | E3:.5 E3:.5 Bb3:.5 D3:.5 C#3:.5 A2:.5 E3:.5 G3:.5 | D3:.5 D3:.5 A3:.5 D3:.5 F#3:.5 D3:.5 A3:.5 F#3:.5 | ';
  const motorAus = 'D3:.5 D3:.5 A3:.5 D3:.5 D3:.5 D3:.5 A3:.5 D3:.5 | ';
  p.stimme('motor', klang: staccato, pegel: -25.5, hall: 0.14, lage: 0.15, locker: 0.003, stamm: 'spannung')
    ..spiele('$motorAus$motorAus$motorAus$motorAus', v: 0.44)
    ..spiele(motorA, takt: 5, v: 0.48)
    ..spiele(motorA, takt: 13, v: 0.5)
    ..spiele('F3:.5 F3:.5 C4:.5 F3:.5 A3:.5 F3:.5 C4:.5 D4:.5 | F3:.5 F3:.5 C4:.5 F3:.5 Eb4:.5 C4:.5 A3:.5 F3:.5 | Bb2:.5 Bb2:.5 F3:.5 Bb2:.5 D3:.5 Bb2:.5 F3:.5 G3:.5 | B2:.5 B2:.5 F3:.5 B2:.5 D3:.5 B2:.5 F3:.5 Ab3:.5 | '
        'C3:.5 C3:.5 A3:.5 C3:.5 F3:.5 C3:.5 A3:.5 C4:.5 | D3:.5 D3:.5 A3:.5 D3:.5 F#3:.5 D3:.5 A3:.5 C4:.5 | G2:.5 G2:.5 D3:.5 G2:.5 B2:.5 G2:.5 D3:.5 F3:.5 | A2:.5 A2:.5 E3:.5 A2:.5 C#3:.5 A2:.5 E3:.5 G3:.5 |', takt: 21, v: 0.54)
    ..spiele(motorA, takt: 29, v: 0.5)
    ..spiele('Bb2:.5 Bb2:.5 F3:.5 Bb2:.5 D3:.5 Bb2:.5 F3:.5 Bb2:.5 | A2:.5 A2:.5 E3:.5 A2:.5 C#3:.5 A2:.5 E3:.5 G3:.5 | $motorAus D3:.5 D3:.5 A3:.5 D3:.5 F#3:.5 D3:.5 A3:.5 D3:.5 |', takt: 37, v: 0.48);
  p.stimme('fuss', klang: grossetrommel, pegel: -26, hall: 0.05, locker: 0.002, stamm: 'spannung').muster('6.6.', anzahl: 40);
  p.stimme('uhr', klang: uhrtick, pegel: -30, hall: 0.12, lage: 0.4, locker: 0, stamm: 'spannung').muster('5454', anzahl: 40, ton: 'E5');
  p.stimme('becken', klang: hihatFuss, pegel: -33, hall: 0.08, lage: -0.25, locker: 0.003, stamm: 'spannung').muster('.5.5', anzahl: 40);
  p.stimme('wisch', klang: besenTipp, pegel: -32, hall: 0.1, lage: 0.1, locker: 0.004, stamm: 'spannung')
    ..muster('..34..34', anzahl: 20)
    ..muster('.434.445', takt: 21, anzahl: 8)
    ..muster('..34..34', takt: 29, anzahl: 12);
  return p;
}

/// Blinde Passagiere, am Tag: „Ohne Karte nach Süden“. Ein Salonorchester an Deck, im Schaukeltakt. In der Mitte
/// schleicht das Fagott am Zahlmeister vorbei, und das Meer tut, als hätte es nichts gesehen.
Partitur spielPassagiere() {
  final p = Partitur(tempo: 162, zaehler: 6, takte: 48, raum: Raum.saal, samen: 1401, glanz: 0.6);
  // Akkorde in der Lage der Harfe, je Takt einer.
  const teilA = 'F3+A3+C4+D4 D3+A3+C4+F4 G3+Bb3+D4+F4 E3+Bb3+C4+G4 F3+A3+C4+F4 E3+G3+C#4+A4 F3+B3+D4+G4 E3+Bb3+C4+G4 ';
  const teilZ = 'F3+A3+C4+D4 D3+A3+C4+F4 G3+Bb3+D4+F4 E3+Bb3+C4+G4 F3+Bb3+D4+F4 F#3+A3+C4+F#4 E3+Bb3+D4+G4 F3+A3+C4+F4 ';
  const meer = 'F3+Bb3+D4 F3+A3+D4 E3+G3+C4 F#3+A3+C4 F3+Bb3+D4 F3+G3+Db4 F3+A3+C4 E3+G3+Bb3 ';
  const liedA = 'C5:2 A4:1 C5:2 D5:1 | C5:2 A4:1 F4:3 | G4:2 A4:1 Bb4:2 D5:1 | C5:3 r:2 C5:1 | C5:2 A4:1 C5:2 F5:1 | E5:2 C#5:1 A4:2 E5:1 | F5:2 D5:1 B4:2 D5:1 | C5:3 r:3 | ';
  const liedZ = 'C5:2 A4:1 C5:2 D5:1 | C5:2 A4:1 F4:3 | G4:2 A4:1 Bb4:2 D5:1 | C5:3 r:2 D5:1 | D5:2 F5:1 Bb5:2 A5:1 | A5:2 F#5:1 D5:2 C5:1 | Bb4:2 D5:1 E5:2 D5:1 | F5:4 r:2 | ';

  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.12, locker: 0.008)
    ..spiele('F1:4 r:2 | F1:2 r:1 C2:2 r:1 | F1:4 r:2 | C2:2 r:1 C2:1 D2:1 E2:1 |', v: 0.48)
    ..spiele('F2:2 r:1 C2:2 r:1 | D2:2 r:1 A1:2 r:1 | G1:2 r:1 D2:2 r:1 | C2:2 r:1 G1:2 r:1 | F1:2 r:1 A1:2 r:1 | A1:2 r:1 E2:2 r:1 | G1:2 r:1 D2:2 r:1 | C2:2 r:1 E2:2 r:1 |', takt: 5, v: 0.54)
    ..spiele('F2:2 r:1 C2:2 r:1 | D2:2 r:1 A1:2 r:1 | G1:2 r:1 D2:2 r:1 | C2:2 r:1 E2:2 r:1 | Bb1:2 r:1 F2:2 r:1 | D2:2 r:1 A1:2 r:1 | G1:2 r:1 C2:2 r:1 | F1:2 r:1 C2:1 r:2 |', takt: 13, v: 0.56)
    ..spiele('Bb1:5 F2:1 | Bb1:5 r:1 | A1:5 E2:1 | D2:5 r:1 | G1:5 D2:1 | Bb1:5 r:1 | C2:5 F2:1 | C2:3 r:3 |', takt: 21, v: 0.5)
    ..spiele('D2:1 r:5 | r:6 | D2:1 r:5 | r:6 | G1:1 r:5 | A1:1 r:5 | Bb1:1 r:5 | C2:1 r:2 C2:1 D2:1 E2:1 |', takt: 29, v: 0.5)
    ..spiele('F2:2 r:1 C2:2 r:1 | D2:2 r:1 A1:2 r:1 | G1:2 r:1 D2:2 r:1 | C2:2 r:1 E2:2 r:1 | Bb1:2 r:1 F2:2 r:1 | D2:2 r:1 A1:2 r:1 | G1:2 r:1 C2:2 r:1 | F1:2 r:1 C2:1 r:2 |', takt: 37, v: 0.58)
    ..spiele('F1:4 r:2 | Bb1:4 r:2 | F1:4 r:2 | C2:5 r:1 |', takt: 45, v: 0.46);
  p.stimme('harfe', klang: harfe, pegel: -23.5, hall: 0.34, lage: -0.4, locker: 0.008)
    ..zerlege('F3+A3+C4+D4 F3+A3+C4+D4 F3+A3+C4+D4 E3+Bb3+C4+G4', '012321', v: 0.42, halten: 2.4)
    ..zerlege(teilA, '012321', takt: 5, v: 0.4, halten: 2)
    ..zerlege(teilZ, '012321', takt: 13, v: 0.42, halten: 2)
    ..zerlege(meer, '012345', takt: 21, v: 0.42, halten: 1.5)
    ..zerlege(teilZ, '012321', takt: 37, v: 0.42, halten: 2)
    ..zerlege('F3+A3+C4+D4 F3+G3+Db4+F4 F3+A3+C4+D4 E3+Bb3+C4+G4', '012321', takt: 45, v: 0.36, halten: 2.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.26, lage: 0.12, locker: 0.012)
    ..spiele(liedA, takt: 5, v: 0.52)
    // Beim zweiten Mal hat die Flöte das Lied, und die Klarinette redet ihr hinein.
    ..spiele('r:6 | r:3 A4:1 C5:1 D5:1 | E5:3 r:3 | r:3 E4:1 G4:1 Bb4:1 | F4:3 D4:3 | F#4:3 A4:3 | G4:2 F4:1 E4:2 G4:1 | A4:4 r:2 |', takt: 13, v: 0.44)
    ..spiele('r:6 | r:2 D4:1 F4:1 A4:1 D5:1 | r:6 | r:2 D4:1 F#4:1 A4:1 C5:1 | r:6 | r:2 Db4:1 F4:1 G4:1 Bb4:1 | A4:3 F4:3 | E4:3 r:3 |', takt: 21, v: 0.42)
    ..spiele('r:6 | r:3 A4:1 C5:1 D5:1 | E5:3 r:3 | r:3 E4:1 G4:1 Bb4:1 | F4:3 D4:3 | F#4:3 A4:3 | G4:2 F4:1 E4:2 G4:1 | A4:4 r:2 |', takt: 37, v: 0.46);
  p.stimme('flöte', linie: LinienArt.altflote, pegel: -21.5, hall: 0.4, lage: 0.3, locker: 0.012)
    ..spiele('r:6 | r:3 A5:1 C6:1 D6:1 | C6:4 r:2 | r:6 |', v: 0.4)
    ..spiele(liedZ, takt: 13, v: 0.5)
    ..spiele('D5:3 F5:3 | A5:5 F5:1 | E5:3 G5:3 | F#5:5 D5:1 | Bb4:3 D5:3 | F5:3 Db5:3 | C5:3 A4:3 | G4:3 r:3 |', takt: 21, um: 0, v: 0.5)
    // „Haben Sie jemanden vorbeigehen sehen?“ „Ich? Nein, nein.“
    ..spiele('r:6 | r:3 A5:1 G#5:1 A5:1 | r:6 | r:3 A5:1 F5:1 D5:1 | r:6 | r:3 G5:1 E5:1 C#5:1 | r:6 | r:3 E5:1 G5:1 Bb5:1 |', takt: 29, v: 0.46)
    ..spiele('A5:4 r:2 | r:3 F5:1 A5:1 D6:1 | Bb5:4 r:2 | r:3 G5:1 Bb5:1 C6:1 | D6:3 Bb5:3 | C6:3 A5:3 | G5:3 Bb5:3 | A5:4 r:2 |', takt: 37, v: 0.42)
    ..spiele('r:6 | r:3 F5:1 G5:1 Bb5:1 | A5:4 r:2 | r:6 |', takt: 45, v: 0.38);
  p.stimme('geigen', klang: streicher, pegel: -26, hall: 0.4, lage: -0.15, locker: 0.02)
    ..begleite('F4+A4+D5 F4+A4+C5 E4+G4+C5 F#4+A4+C5 F4+Bb4+D5 F4+G4+Db5 F4+A4+C5 E4+G4+Bb4', const ['0:5.7@.4'], takt: 21, v: 0.4)
    ..begleite('F4+A4+D5 F4+A4+C5 F4+Bb4+D5 G4+Bb4+C5 F4+Bb4+D5 F#4+A4+C5 E4+Bb4+D5 F4+A4+C5', const ['0:5.6@.34'], takt: 37, v: 0.34);
  p.stimme('zupfer', klang: pizzicato, pegel: -26.5, hall: 0.22, lage: -0.3, locker: 0.006)
    ..begleite(teilA, const ['2:.8@.36 5:.8@.4'], takt: 5, v: 0.38)
    ..begleite(teilZ, const ['2:.8@.36 5:.8@.4'], takt: 13, v: 0.38)
    ..spiele('r:3 F4+A4:1 r:2 | r:6 | r:3 F4+B4:1 r:2 | r:6 | r:3 E4+Bb4:1 r:2 | r:6 | r:3 Ab4+D5:1 r:2 | r:6 |', takt: 29, v: 0.44);
  // Jemand mit hochgeschlagenem Kragen.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.24, lage: 0.05, locker: 0.01)
    ..spiele('D3:1 r:1 F3:1 r:1 A3:1 r:1 | G#3:2 A3:1 r:3 | D3:1 r:1 F3:1 r:1 B3:1 r:1 | A3:2 F3:1 r:3 | Bb3:1 r:1 G3:1 r:1 E3:1 r:1 | C#3:2 E3:1 r:3 | D3:1 r:1 F3:1 r:1 Ab3:1 r:1 | G3:2 r:1 C3:1 r:2 |', takt: 29, v: 0.54)
    ..spiele('r:6 | r:3 F3:1 G3:1 A3:1 | Bb3:3 G3:3 | C3:4 r:2 | Bb2:3 D3:3 | D3:3 C3:3 | Bb2:3 C3:3 | F2:4 r:2 |', takt: 37, v: 0.4);
  p.stimme('akkordeon', klang: akkordeon, pegel: -22.5, hall: 0.24, lage: -0.2, locker: 0.012).spiele(liedZ, takt: 37, v: 0.5);
  // Die Sonne auf dem Wasser.
  p.stimme('celesta', klang: celesta, pegel: -29, hall: 0.5, lage: 0.5, locker: 0.01)
    ..spiele('r:2 C6:1 r:2 A6:1 | r:6 | r:1 D6:1 r:3 C6:1 | r:6 |', v: 0.36)
    ..spiele('r:3 C6:1 E6:1 G6:1 | r:6 | r:6 | r:6 | r:3 E6:1 G6:1 C7:1 |', takt: 8, v: 0.36)
    ..spiele('r:3 D6:1 F6:1 A6:1 | r:6 | r:3 E6:1 G6:1 C7:1 | r:6 | r:3 D6:1 F6:1 Bb6:1 | r:6 | r:3 C6:1 F6:1 A6:1 | r:6 |', takt: 21, v: 0.36)
    ..spiele('r:2 C6:1 r:2 A6:1 | r:6 | r:1 D6:1 r:3 C6:1 | r:6 |', takt: 45, v: 0.34);
  p.stimme('besen', klang: besenKreis, pegel: -35, hall: 0.2, lage: 0.1, locker: 0.01).muster('4..3..', anzahl: 48, dauer: 2.6);
  p.stimme('triangel', klang: schellen, pegel: -38, hall: 0.3, lage: 0.4, locker: 0.004)
    ..muster('..3..4', takt: 13, anzahl: 8)
    ..muster('..3..4', takt: 37, anzahl: 8);
  return p;
}

/// Blinde Passagiere, am Abend: „Kapitänsdinner“. Klavier, Geige und Cello spielen, während gegessen und geschwindelt
/// wird. Zwischendurch bleibt das Klavier allein: Da überlegt jemand. Die zweite Spur kommt dazu, wenn die Kapitänin
/// kaum noch Geduld hat.
Partitur spielPassagiereAbend() {
  final p = Partitur(tempo: 144, zaehler: 6, takte: 46, raum: Raum.saal, samen: 1402, glanz: 0.5);
  const frageA = 'D3+A3+F4 E3+Bb3+D4 G3+C#4+E4 F3+A3+D4 F3+Bb3+D4 F3+A3+C4 G#3+B3+D4 G3+C#4+E4 ';
  const frageZ = 'D3+A3+F4 E3+Bb3+D4 G3+C#4+E4 F3+A3+D4 G3+Bb3+D4 F3+A3+C4 G3+Bb3+C#4 F3+A3+D4 ';
  const warm = 'F3+A3+D4 F3+A3+C4 G3+Bb3+F4 E3+Bb3+C4 F3+Bb3+D4 F#3+A3+C4 E3+Bb3+D4 F3+A3+C4 ';
  const liedA = 'A4:2 F4:1 A4:2 Bb4:1 | A4:2 G4:1 E4:3 | C#5:2 D5:1 E5:2 G4:1 | F4:3 r:2 A4:1 | Bb4:2 D5:1 F5:2 E5:1 | C5:2 A4:1 F4:2 A4:1 | G#4:2 B4:1 D5:2 F5:1 | E5:3 C#5:2 r:1 | ';
  const liedZ = 'A4:2 F4:1 A4:2 Bb4:1 | A4:2 G4:1 E4:3 | C#5:2 D5:1 E5:2 G4:1 | F4:3 r:2 A4:1 | Bb4:2 D5:1 G5:2 F5:1 | E5:2 C5:1 A4:2 C5:1 | Bb4:2 G4:1 E4:2 G4:1 | D4:4 r:2 | ';
  const tag = 'C5:2 A4:1 C5:2 D5:1 | C5:2 A4:1 F4:3 | G4:2 A4:1 Bb4:2 D5:1 | C5:3 r:2 D5:1 | D5:2 F5:1 Bb5:2 A5:1 | A5:2 F#5:1 D5:2 C5:1 | Bb4:2 D5:1 E5:2 D5:1 | F5:4 r:2 | ';
  const gangA = 'D2:3 A1:3 | G1:3 D2:3 | A1:3 E2:3 | D2:3 r:3 | Bb1:3 F2:3 | A1:3 F2:3 | E2:3 G#1:3 | A1:3 r:3 | ';
  const gangZ = 'D2:3 A1:3 | G1:3 D2:3 | A1:3 E2:3 | D2:3 r:3 | G1:3 D2:3 | A1:3 F2:3 | E2:3 A1:3 | D2:4 r:2 | ';
  const gangW = 'F2:3 C2:3 | D2:3 A1:3 | G1:3 D2:3 | C2:3 E2:3 | Bb1:3 F2:3 | D2:3 A1:3 | G1:3 C2:3 | F1:3 A1:3 | ';
  // Takte: 1 Auftakt, 3 Frage, 11 noch einmal, 19 warm, 27 allein, 33 Cello, 41 Ausklang.
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12, locker: 0.01)
    ..spiele(gangA, takt: 3, v: 0.46)
    ..spiele(gangZ, takt: 11, v: 0.48)
    ..spiele(gangW, takt: 19, v: 0.5)
    ..spiele(gangZ, takt: 33, v: 0.48)
    ..spiele('G1:3 r:3 | A1:3 r:3 | D2:5 r:1 | r:6 | r:6 | r:6 |', takt: 41, v: 0.42);
  p.stimme('klavier', klang: barklavier, pegel: -21.5, hall: 0.24, lage: -0.3, locker: 0.01)
    ..spiele('r:2 A4:1 r:2 F5:1 | r:2 E5:1 r:3 |', v: 0.36)
    ..begleite(frageA, const ['1:.9@.34 2:1@.38 4:.9@.32 5:1@.36'], takt: 3, v: 0.36)
    ..begleite(frageZ, const ['1:.9@.34 2:1@.38 4:.9@.32 5:1@.36'], takt: 11, v: 0.36)
    ..begleite(warm, const ['1:.9@.36 2:1@.4 4:.9@.34 5:1@.38'], takt: 19, v: 0.38)
    // Jetzt denkt jemand nach.
    ..spiele('D5:2 A4:1 r:3 | C#5:2 G4:1 r:3 | C5:2 F#4:1 r:3 | Bb4:2 G4:1 D5:3 | A4:1 C#5:1 E5:1 G5:3 | F5:2 E5:1 r:3 |', takt: 27, v: 0.42)
    ..spiele('D2+D3:5 r:1 | A2+E3:5 r:1 | D3+F#3:5 r:1 | G2+D3:5 r:1 | A2+G3:5 r:1 | A2+G3:3 r:3 |', takt: 27, v: 0.34)
    ..begleite(frageZ, const ['1:.9@.34 2:1@.38 4:.9@.32 5:1@.36'], takt: 33, v: 0.36)
    ..spiele('D5:2 Bb4:1 G4:3 | C#5:2 E5:1 G5:3 | F5:2 D5:1 A4:3 | r:2 A4:1 r:2 F5:1 | r:2 E5:1 r:3 | r:6 |', takt: 41, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.34, lage: 0.25, locker: 0.014)
    ..spiele(liedA, takt: 3, v: 0.46)
    ..spiele(liedZ, takt: 11, v: 0.5)
    // Das Lied vom Vormittag. An Deck klang es frecher.
    ..spiele(tag, takt: 19, v: 0.5)
    ..spiele('r:3 F5:3 | D5:4 r:2 | r:3 E5:3 | A5:4 r:2 | G5:3 Bb5:3 | A5:3 F5:3 | E5:3 C#5:3 | D5:4 r:2 |', takt: 33, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.3, lage: -0.1, locker: 0.014)
    ..spiele('r:6 | r:6 | r:3 E3:1 G3:1 A3:1 | D3:4 r:2 | G3:3 Bb3:3 | A3:3 C4:3 | Bb3:3 G3:3 | F3:4 r:2 |', takt: 11, v: 0.42)
    ..spiele('A3:5 r:1 | F3:5 r:1 | Bb3:3 G3:3 | E3:5 r:1 | D3:3 F3:3 | F#3:3 A3:3 | G3:3 Bb3:3 | A3:5 r:1 |', takt: 19, v: 0.4)
    ..spiele(liedZ, takt: 33, um: -12, v: 0.52);
  p.stimme('dämpfer', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: 0.1, locker: 0.02)
    ..begleite(warm, const ['0:5.7@.34'], takt: 19, v: 0.34)
    ..begleite(frageZ, const ['0:5.6@.3'], takt: 33, v: 0.3);
  // Zwei Gläser, die sich bei jeder Welle grüßen.
  p.stimme('gläser', klang: celesta, pegel: -31, hall: 0.5, lage: 0.55, locker: 0.012)
    ..spiele('r:4 D6:1 r:1 |', takt: 6, v: 0.34)
    ..spiele('r:3 D6:1 A6:1 r:1 |', takt: 18, v: 0.36)
    ..spiele('r:3 C6:1 F6:1 A6:1 |', takt: 26, v: 0.36)
    ..spiele('r:4 F#6:1 r:1 | r:6 | r:6 | r:4 A6:1 r:1 |', takt: 29, v: 0.32)
    ..spiele('r:3 D6:1 A6:1 r:1 |', takt: 40, v: 0.34);
  p.stimme('besen', klang: besenKreis, pegel: -37, hall: 0.16, lage: 0.08, locker: 0.01)
    ..muster('4..3..', takt: 3, anzahl: 24, dauer: 2.6)
    ..muster('4..3..', takt: 33, anzahl: 8, dauer: 2.6);

  // --- Die Kapitänin legt die Gabel hin ---
  const zupfA = 'D3:1 r:1 A3:1 D3:1 r:1 A3:1 | Bb2:1 r:1 G3:1 Bb2:1 r:1 G3:1 | A2:1 r:1 G3:1 A2:1 r:1 E3:1 | D3:1 r:1 A3:1 D3:1 r:1 F3:1 | ';
  p.stimme('zupfer', klang: pizzicato, pegel: -25.5, hall: 0.16, lage: -0.2, locker: 0.004, stamm: 'spannung')
    ..spiele('D3:1 r:1 A3:1 D3:1 r:1 A3:1 | D3:1 r:1 A3:1 D3:1 r:1 A3:1 |', v: 0.42)
    ..spiele('$zupfA Bb2:1 r:1 F3:1 Bb2:1 r:1 D3:1 | A2:1 r:1 F3:1 A2:1 r:1 C3:1 | G#2:1 r:1 E3:1 B2:1 r:1 D3:1 | A2:1 r:1 G3:1 A2:1 r:1 E3:1 |', takt: 3, v: 0.46)
    ..spiele('$zupfA G2:1 r:1 D3:1 G2:1 r:1 Bb2:1 | A2:1 r:1 F3:1 A2:1 r:1 C3:1 | A2:1 r:1 G3:1 A2:1 r:1 C#3:1 | D3:1 r:1 A3:1 D3:1 r:1 F3:1 |', takt: 11, v: 0.46)
    ..spiele('F3:1 r:1 A3:1 F3:1 r:1 C3:1 | D3:1 r:1 A3:1 D3:1 r:1 F3:1 | G2:1 r:1 Bb2:1 D3:1 r:1 F3:1 | C3:1 r:1 G3:1 C3:1 r:1 E3:1 | Bb2:1 r:1 F3:1 Bb2:1 r:1 D3:1 | D3:1 r:1 A3:1 D3:1 r:1 F#3:1 | G2:1 r:1 D3:1 C3:1 r:1 E3:1 | F3:1 r:1 A3:1 F3:1 r:1 C3:1 |', takt: 19, v: 0.44)
    ..spiele('D3:1 r:1 A3:1 D3:1 r:1 A3:1 | A2:1 r:1 G3:1 A2:1 r:1 E3:1 | D3:1 r:1 A3:1 D3:1 r:1 F#3:1 | G2:1 r:1 D3:1 G2:1 r:1 Bb2:1 | A2:1 r:1 G3:1 A2:1 r:1 E3:1 | A2:1 r:1 G3:1 A2:1 r:1 C#3:1 |', takt: 27, v: 0.42)
    ..spiele('$zupfA G2:1 r:1 D3:1 G2:1 r:1 Bb2:1 | A2:1 r:1 F3:1 A2:1 r:1 C3:1 | A2:1 r:1 G3:1 A2:1 r:1 C#3:1 | D3:1 r:1 A3:1 D3:1 r:1 F3:1 |', takt: 33, v: 0.46)
    ..spiele('G2:1 r:1 D3:1 G2:1 r:1 Bb2:1 | A2:1 r:1 G3:1 A2:1 r:1 C#3:1 | D3:1 r:1 A3:1 D3:1 r:1 A3:1 | D3:1 r:1 A3:1 D3:1 r:1 A3:1 | A2:1 r:1 G3:1 A2:1 r:1 E3:1 | A2:1 r:1 G3:1 A2:1 r:1 C#3:1 |', takt: 41, v: 0.42);
  p.stimme('zittern', klang: zitterstreicher, pegel: -31, hall: 0.34, lage: 0.2, locker: 0.02, stamm: 'spannung').begleite('$frageA$frageZ$warm D4+A4 C#4+G4 C4+F#4 Bb3+D4 A3+G4 G3+C#4 $frageZ', const ['0:5.8@.32'], takt: 3, v: 0.32);
  p.stimme('finger', klang: randschlag, pegel: -33, hall: 0.16, lage: 0.35, locker: 0.004, stamm: 'spannung', kette: [() => Filter.tief(2400)]).muster('4.34.3', anzahl: 46);
  return p;
}

/// Maulwurf im Haus: „Alles sauber“. Ein Büro nach Mitternacht, c-Moll, und jeder bemüht sich, unauffällig zu sein.
/// Das Fagott gräbt einen Halbton nach unten und tut dann, als wäre nichts gewesen. In der Mitte wird eine Laterne
/// angezündet, danach ist sechs Takte lang Platz für Anschuldigungen. Die zweite Spur gräbt unter dem Parkett: Mit
/// jedem Hügel kommt sie ein Stück näher.
Partitur spielMaulwurf() {
  final p = Partitur(tempo: 84, zaehler: 4, takte: 42, swing: 0.6, raum: Raum.saal, samen: 331, glanz: 0.6);
  const akkA = 'Eb3+A3+C4 Eb3+G3+A3 C3+Gb3+Ab3 F3+B3+D4 Eb3+A3+C4 F3+Ab3+D4 F#3+C4/F3+B3+D4 Eb3+G3+A3';
  const akkB = 'Eb3+G3+C4 Eb3+G3+Bb3 Ab3+C4+Eb4/Ab3+C4+D4 G3+Bb3+Eb4 Ab3+C4+Eb4 G3+Bb3+E4 Ab3+C4+Eb4 F3+B3+D4';
  const bassA = 'C2:2 r:1 G1:1 | C2:1 B1:1 Bb1:1 A1:1 | Ab1:2 r:1 Eb2:1 | G1:2 r:2 | C2:2 r:1 Eb2:1 | F2:1 C2:1 D2:1 Ab1:1 | D2:2 G1:2 | C2:2 r:2 |';
  const graebt = 'r:1 C3:.5 Db3:.5 C3:1 r:1 | r:.5 C3:.5 Eb3:.5 Gb3:.5 G3:1.5 r:.5 | Ab3:1 G3:.5 Gb3:.5 Eb3:1 C3:1 | D3:1.5 B2:.5 G2:2 | r:1 C3:.5 Db3:.5 C3:1 r:1 | F3:.5 G3:.5 Ab3:1 C4:1 Ab3:1 | Gb3:1 F3:.5 D3:.5 B2:1 G2:1 | C3:2 r:2 |';
  // Takte: 1 Auftakt, 3 das Graben, 11 noch einmal mit Ausrede, 19 die Laterne, 27 Schweigen, 33 zurück, 41 aus.
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.12, locker: 0.012)
    ..spiele('C2:3 r:1 | G1:2 r:1 B1:1 |', v: 0.46)
    ..spiele(bassA, takt: 3, v: 0.5)
    ..spiele(bassA, takt: 11, v: 0.52)
    ..spiele('Eb2:2 Bb1:2 | C2:2 G1:2 | F1:2 Bb1:2 | Eb2:2 r:1 G1:1 | Ab1:2 Eb2:2 | G1:2 C2:2 | F1:2 C2:2 | G1:1 A1:1 B1:1 D2:1 |', takt: 19, v: 0.52)
    ..spiele('G1:3 r:1 | r:4 | Ab1:3 r:1 | r:4 | G1:3 r:1 | G1:1 A1:1 B1:1 r:1 |', takt: 27, v: 0.42)
    ..spiele(bassA, takt: 33, v: 0.5)
    ..spiele('C2:3 r:1 | r:4 |', takt: 41, v: 0.42);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.26, lage: -0.2, locker: 0.014)
    ..spiele(graebt, takt: 3, v: 0.48)
    ..spiele(graebt, takt: 11, v: 0.5)
    ..spiele('r:4 | r:4 | r:4 | r:2 C3:.5 Db3:.5 r:1 | r:4 | r:4 |', takt: 27, v: 0.34)
    ..spiele(graebt, takt: 33, v: 0.42)
    ..spiele('r:1 C3:.5 Db3:.5 C3:2 | r:4 |', takt: 41, v: 0.34);
  // „Wer, ich?“
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.32, lage: 0.35, locker: 0.016)
    ..spiele('r:3 G4:.5 Ab4:.5 | G4:1 r:3 | r:4 | r:1 D5:.5 B4:.5 G4:1 r:1 | r:3 G4:.5 Ab4:.5 | C5:1.5 Ab4:.5 F4:2 | r:2 F4:1 D4:1 | Eb4:2 r:2 |', takt: 11, v: 0.42)
    ..spiele('r:3 G4:.5 Ab4:.5 | G4:2 r:2 | r:4 | r:4 | r:2 D5:.5 B4:1 r:.5 | r:4 |', takt: 27, v: 0.32);
  p.stimme('vibraphon', klang: vibraphon, pegel: -26, hall: 0.4, lage: 0.2, locker: 0.014, nach: (b) => b.tremolo(3.8, 0.35))
    ..spiele('r:2 Eb4+A4:2 | r:4 |', v: 0.32)
    ..begleite(akkA, const ['.5:.8@.32 2.5:1.3@.3', '.5:1.2@.32 2.5:1.3@.3'], takt: 3, v: 0.34)
    ..begleite(akkA, const ['.5:.8@.32 2.5:1.3@.3', '.5:1.2@.32 2.5:1.3@.3'], takt: 11, v: 0.34)
    ..begleite(akkB, const ['0:1.9@.3 2:1.8@.28', '0:1.9@.3 2:1.8@.28'], takt: 19, v: 0.32)
    ..spiele('r:2 D5:.5 Eb5:1.5 | r:4 | r:2 C5:.5 Eb5:1.5 | r:3 F#5:1 | r:2 D5:.5 F5:1.5 | r:4 |', takt: 27, v: 0.32)
    ..begleite(akkA, const ['.5:.8@.3 2.5:1.3@.28', '.5:1.2@.3 2.5:1.3@.28'], takt: 33, v: 0.32)
    ..spiele('r:2 Eb4+A4:2 | r:2 D5:.5 r:1.5 |', takt: 41, v: 0.28);
  // Eine Laterne geht an. Für acht Takte glauben alle einander.
  p.stimme('flöte', linie: LinienArt.altflote, pegel: -22.5, hall: 0.44, lage: 0.1, locker: 0.018)
      .spiele('Bb4:1.5 C5:.5 Eb5:2 | D5:1 C5:1 G4:2 | Ab4:1 C5:.5 Eb5:.5 D5:1 F5:1 | Eb5:3 r:1 | C5:1.5 D5:.5 Eb5:1 Ab5:1 | G5:1 E5:1 C5:2 | Ab4:1 C5:1 Eb5:1 D5:1 | D5:1 B4:1 G4:2 |', takt: 19, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.32, lage: -0.4, locker: 0.016)
    ..spiele('G3:2 Bb3:2 | Eb3:2 G3:2 | Ab3:2 Bb3:2 | G3:3 r:1 | Eb3:2 C3:2 | E3:2 G3:2 | F3:2 Ab3:2 | G3:3 r:1 |', takt: 19, v: 0.4)
    ..spiele('r:4 | r:4 | Ab3:3 r:1 | D3:3 r:1 | r:4 | Ab3:2 C4:2 | F#3:2 F3:2 | Eb3:3 r:1 |', takt: 33, v: 0.4);
  p.stimme('laterne', klang: celesta, pegel: -29, hall: 0.55, lage: 0.5, locker: 0.012)
    ..spiele('r:3 Bb5:.5 D6:.5 | G6:1 r:3 | r:4 | r:2 G5:.5 Bb5:.5 Eb6:1 | r:4 | r:2 C6:.5 E6:.5 r:1 | r:4 | r:4 |', takt: 19, v: 0.34)
    ..spiele('r:2 C6:1 r:1 |', takt: 42, v: 0.26);
  p.stimme('besen', klang: besenKreis, pegel: -37, hall: 0.14, lage: 0.05, locker: 0.01)
    ..muster('4...4...', takt: 3, anzahl: 24, dauer: 1.7)
    ..muster('4...4...', takt: 33, anzahl: 8, dauer: 1.7);
  // Die Uhr in der Zentrale. Notburga Zapf strickt im selben Takt.
  p.stimme('uhr', klang: uhrtick, pegel: -39, hall: 0.18, lage: -0.55, locker: 0).muster('4.3.', anzahl: 42);
  p.stimme('nadeln', klang: besenTipp, pegel: -38, hall: 0.1, lage: -0.6, locker: 0.02)
    ..muster('..3...3...3.33..', anzahl: 2)
    ..muster('..3...3...3.33..', takt: 27, anzahl: 6);

  // --- Unter dem Parkett ---
  const cm = 'C3:.5 r:.5 Eb3:.5 C3:.5 r:.5 Eb3:.5 F#3:.5 G3:.5 | ', ab = 'Ab2:.5 r:.5 Eb3:.5 Ab2:.5 r:.5 Eb3:.5 F#3:.5 Eb3:.5 | ', g = 'G2:.5 r:.5 D3:.5 G2:.5 r:.5 F3:.5 D3:.5 B2:.5 | ', fm = 'F2:.5 r:.5 C3:.5 F2:.5 r:.5 D3:.5 C3:.5 Ab2:.5 | ';
  const dg = 'D3:.5 r:.5 F#3:.5 C3:.5 B2:.5 r:.5 F3:.5 D3:.5 | ', es = 'Eb3:.5 r:.5 G3:.5 Eb3:.5 r:.5 G3:.5 Bb3:.5 G3:.5 | ', fb = 'F2:.5 r:.5 C3:.5 Ab2:.5 Bb2:.5 r:.5 D3:.5 F3:.5 | ', c7 = 'C3:.5 r:.5 E3:.5 C3:.5 r:.5 Bb2:.5 C3:.5 E3:.5 | ';
  const a = '$cm$cm$ab$g$cm$fm$dg$cm';
  p.stimme('graben', klang: pizzicato, pegel: -25.5, hall: 0.14, lage: 0.15, locker: 0.004, stamm: 'spannung')
    ..spiele('$cm$g', v: 0.4)
    ..spiele('$a$a$es$cm$fb$es$ab$c7$fm$g$g$g$ab$ab$g$g$a$cm$g', takt: 3, v: 0.44);
  p.stimme('erde', klang: trommelDum, pegel: -29, hall: 0.2, lage: -0.1, locker: 0.006, stamm: 'spannung').muster('5.....4.5...3.4.', anzahl: 42);
  p.stimme('schaufel', klang: randschlag, pegel: -34, hall: 0.2, lage: -0.35, locker: 0.006, stamm: 'spannung', kette: [() => Filter.tief(2200)]).muster('...4..3....4..34', anzahl: 42);
  p.stimme('zittern', klang: zitterstreicher, pegel: -31.5, hall: 0.34, lage: 0.25, locker: 0.02, stamm: 'spannung')
      .begleite('C4+Eb4 B3+D4 $akkA $akkA $akkB B3+F4 B3+F4 C4+F#4 C4+F#4 B3+F4 B3+D4 $akkA C4+Eb4 B3+D4', const ['0:1.95@.3 2:1.95@.3', '0:1.95@.3 2:1.95@.3'], v: 0.3);
  return p;
}

/// Die Stammrunde: „Donnerstags um acht“. Ein Hinterzimmer mit Kachelofen, ein Ländler in F-Dur, und er kommt aus Willibald
/// Zwirns Bakelitradio: eine Klarinette im Lautsprecher, dazu eine Zither und die Wanduhr. In der Mitte zählt nur die Uhr, wie
/// an den Donnerstagen, an denen niemand kam. Die zweite Spur holt die Kapelle aus dem Radio ins Zimmer: Je mehr die Runde
/// geschafft hat, desto näher sitzen Geige, Akkordeon und Bass.
Partitur spielStammrunde() {
  final p = Partitur(tempo: 114, zaehler: 3, takte: 64, raum: Raum.zimmer, samen: 353, glanz: 0.6);
  const akkA = 'A3+C4+F4 A3+C4+F#4 Bb3+D4+G4 Bb3+D4+G4 G3+Bb3+E4 G3+Bb3+E4 A3+C4+F4 G3+Bb3+E4', akkAus = 'A3+C4+F4 A3+C4+F#4 Bb3+D4+G4 Bb3+D4+G4 G3+Bb3+E4 G3+Bb3+E4 A3+C4+F4 A3+C4+F4';
  const akkB = 'F3+Bb3+D4 G3+Bb3+E4 A3+C4+E4 F#3+A3+C4 G3+Bb3+D4 G3+Bb3+E4 A3+C4+F4 G3+Bb3+E4', akkC = 'A3+D4+F4 A3+D4+F4 Bb3+D4+F4 A3+C4+F4 G3+Bb3+D4 G3+C#4+E4 A3+D4+F4 G3+Bb3+E4';
  const kopf = 'A4:1.5 C5:.5 F5:1 | C5:2 A4:1 | Bb4:1.5 D5:.5 G5:1 | F5:1 D5:2 | ', weise = '${kopf}E5:1.5 D5:.5 C5:1 | Bb4:1 G4:1 E4:1 | F4:1 A4:1 C5:1 | C5:2 r:1 |', weiseAus = '${kopf}E5:1.5 F5:.5 G5:1 | Bb4:1 D5:1 E5:1 | F5:3 | F5:1 r:2 |';
  const mitte = 'D5:2 F5:1 | E5:2 G5:1 | C5:2 E5:1 | D5:1 C5:1 A4:1 | Bb4:1.5 A4:.5 G4:1 | Bb4:1 C5:1 E5:1 | F5:2 C5:1 | D5:1 C5:1 Bb4:1 |';
  const allein = 'A4:3 | F4:2 A4:1 | D5:3 | C5:3 | Bb4:2 D5:1 | C#5:3 | D5:2 A4:1 | Bb4:1 G4:1 E4:1 |';
  // Takte: 1 Auftakt, 5 Weise, 13 noch einmal, 21 Mitte, 29 Weise, 37 die leeren Donnerstage, 45 Mitte, 53 Weise, 61 aus.
  p.stimme('radio', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.16, lage: 0.34, locker: 0.016, kette: [() => Filter.hoch(330), () => Filter.tief(2700)])
    ..spiele(weise, takt: 5, v: 0.46)
    ..spiele(weiseAus, takt: 13, v: 0.48)
    ..spiele(mitte, takt: 21, v: 0.48)
    ..spiele(weiseAus, takt: 29, v: 0.48)
    ..spiele(allein, takt: 37, v: 0.34)
    ..spiele(mitte, takt: 45, v: 0.48)
    ..spiele(weiseAus, takt: 53, v: 0.5)
    ..spiele('r:3 | A4:1.5 C5:.5 F5:1 | r:3 | r:3 |', takt: 61, v: 0.32);
  p.stimme('zither', klang: zither, pegel: -23.5, hall: 0.2, lage: -0.28, locker: 0.012)
    ..spiele('F3:1 C4:1 F4:1 | A4:2 r:1 | C4:1 E4:1 Bb4:1 | G4:2 r:1 |', v: 0.4)
    ..begleite(akkA, const ['1:.7@.4 2:.6@.34'], takt: 5, v: 0.36)
    ..begleite(akkAus, const ['1:.7@.4 2:.6@.34'], takt: 13, v: 0.36)
    ..begleite(akkB, const ['1:.7@.4 2:.6@.34'], takt: 21, v: 0.36)
    ..begleite(akkAus, const ['1:.7@.4 2:.6@.34'], takt: 29, v: 0.36)
    ..spiele('D3:1 A3:1 F4:1 | r:3 | Bb2:1 F3:1 D4:1 | r:3 | G2:1 D3:1 Bb3:1 | A2:1 E3:1 C#4:1 | D3:1 A3:1 F4:1 | C3:1 G3:1 E4:1 |', takt: 37, v: 0.34)
    ..begleite(akkB, const ['1:.7@.4 2:.6@.34'], takt: 45, v: 0.36)
    ..begleite(akkAus, const ['1:.7@.4 2:.6@.34'], takt: 53, v: 0.36)
    ..spiele('F3:1 A3:1 C4:1 | F4:2 r:1 | C4:1 F4:1 A4:1 | C5:1 r:2 |', takt: 61, v: 0.34);
  const eins = 'F2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 | C2:1 r:2 | G1:1 r:2 | F1:1 r:2 | ', einsB = 'Bb1:1 r:2 | C2:1 r:2 | A1:1 r:2 | D2:1 r:2 | G1:1 r:2 | C2:1 r:2 | F2:1 r:2 | C2:1 r:2 |';
  p.stimme('zupfbass', klang: pizzicato, pegel: -23.5, hall: 0.1, lage: -0.08, locker: 0.008)
    ..spiele('${eins}C2:1 r:2 | ${eins}F2:1 r:2 |', takt: 5, v: 0.46)
    ..spiele('$einsB ${eins}F2:1 r:2 |', takt: 21, v: 0.46)
    ..spiele('$einsB ${eins}F2:1 r:2 |', takt: 45, v: 0.46);
  // Die Wanduhr, die gern vorgeht.
  p.stimme('uhr', klang: uhrtick, pegel: -37, hall: 0.2, lage: 0.6, locker: 0)
    ..muster('4..', anzahl: 36)
    ..muster('5.3.4.', takt: 37, anzahl: 8)
    ..muster('4..', takt: 45, anzahl: 20);

  // --- Die Kapelle kommt ins Zimmer ---
  const geht = 'F2:1 A2:1 C3:1 | D2:1 F#2:1 A2:1 | G2:1 Bb2:1 D3:1 | G2:1 F2:1 D2:1 | C2:1 E2:1 G2:1 | C2:1 Bb1:1 G1:1 | ', gehtB = 'Bb1:1 D2:1 F2:1 | C2:1 E2:1 G2:1 | A1:1 C2:1 E2:1 | D2:1 C2:1 A1:1 | G1:1 Bb1:1 D2:1 | C2:1 Bb1:1 G1:1 | F1:1 A1:1 C2:1 | C2:1 E2:1 G2:1 |';
  const zweit = 'F4:1.5 A4:.5 C5:1 | A4:2 F#4:1 | G4:1.5 Bb4:.5 D5:1 | D5:1 Bb4:2 | ', zweitAus = '${zweit}C5:1.5 D5:.5 E5:1 | G4:1 Bb4:1 C5:1 | A4:3 | A4:1 r:2 |';
  p.stimme('kontrabass', klang: kontrabass, pegel: -24.5, hall: 0.1, locker: 0.01, stamm: 'spannung')
    ..spiele('${geht}F1:1 A1:1 C2:1 | C2:1 E2:1 G2:1 | ${geht}F2:1 C2:1 A1:1 | F1:1 r:2 |', takt: 5, v: 0.44)
    ..spiele('$gehtB ${geht}F2:1 C2:1 A1:1 | F1:1 r:2 |', takt: 21, v: 0.44)
    ..spiele('D2:3 | C2:3 | Bb1:3 | A1:3 | G1:3 | A1:3 | D2:3 | C2:3 |', takt: 37, v: 0.36)
    ..spiele('$gehtB ${geht}F2:1 C2:1 A1:1 | F1:1 r:2 |', takt: 45, v: 0.46)
    ..spiele('F2:3 | r:3 | F1:3 | r:3 |', takt: 61, v: 0.36);
  p.stimme('akkordeon', klang: akkordeon, pegel: -25.5, hall: 0.24, lage: -0.45, locker: 0.014, stamm: 'spannung')
    ..begleite('A3+C4+F4 A3+C4+F4 G3+Bb3+E4 G3+Bb3+E4', const ['0:2.8@.28'], v: 0.3)
    ..begleite(akkA, const ['0:.9@.36 1:.5@.3 2:.5@.3'], takt: 5, v: 0.34)
    ..begleite(akkAus, const ['0:.9@.36 1:.5@.3 2:.5@.3'], takt: 13, v: 0.34)
    ..begleite(akkB, const ['0:2.8@.32'], takt: 21, v: 0.32)
    ..begleite(akkAus, const ['0:.9@.36 1:.5@.3 2:.5@.3'], takt: 29, v: 0.34)
    ..begleite(akkC, const ['0:2.9@.26'], takt: 37, v: 0.28)
    ..begleite(akkB, const ['0:2.8@.34'], takt: 45, v: 0.34)
    ..begleite(akkAus, const ['0:.9@.4 1:.5@.32 2:.5@.32'], takt: 53, v: 0.36)
    ..begleite('A3+C4+F4 A3+C4+F4', const ['0:2.8@.26'], takt: 61, v: 0.28);
  p.stimme('geige', linie: LinienArt.geige, pegel: -24.5, hall: 0.3, lage: -0.1, locker: 0.02, stamm: 'spannung')
    ..spiele(zweitAus, takt: 13, v: 0.42)
    ..spiele('Bb4:2 D5:1 | C5:2 E5:1 | A4:2 C5:1 | A4:1 A4:1 F#4:1 | G4:3 | E4:1 G4:1 C5:1 | A4:3 | Bb4:1 A4:1 G4:1 |', takt: 21, v: 0.4)
    ..spiele(zweitAus, takt: 29, v: 0.42)
    ..spiele('F4:3 | D4:3 | F4:3 | F4:3 | G4:3 | E4:3 | F4:3 | E4:3 |', takt: 37, v: 0.3)
    ..spiele('Bb4:2 D5:1 | C5:2 E5:1 | A4:2 C5:1 | A4:1 A4:1 F#4:1 | G4:3 | E4:1 G4:1 C5:1 | A4:3 | Bb4:1 A4:1 G4:1 |', takt: 45, v: 0.42)
    ..spiele(zweitAus, takt: 53, v: 0.46);
  p.stimme('besen', klang: besenKreis, pegel: -36, hall: 0.12, lage: 0.12, locker: 0.01, stamm: 'spannung')
    ..muster('4..', takt: 5, anzahl: 32, dauer: 1.8)
    ..muster('4..', takt: 45, anzahl: 16, dauer: 1.8);
  // Wer nicht mitspielt, klopft auf den Tisch.
  p.stimme('tisch', klang: randschlag, pegel: -33.5, hall: 0.12, lage: 0.25, locker: 0.016, stamm: 'spannung', kette: [() => Filter.tief(1900)])
    ..muster('.43', takt: 13, anzahl: 7)
    ..muster('.43', takt: 29, anzahl: 7)
    ..muster('.43', takt: 45, anzahl: 15);
  return p;
}

/// Die Elstern: „Bitte zurücktreten“. Eine Gavotte in g-Moll, die es eilig hat und trotzdem den Hut zieht: Das Cembalo läuft
/// durch die Wagen, die Klarinette grüßt aus dem Nachbarabteil, das Fagott verlangt die Fahrkarten. In der Mitte fällt eine
/// Feder. Die zweite Spur legt Schienen darunter, wenn jemand auf dem Bahnsteig entwischen will.
Partitur spielElstern() {
  final p = Partitur(tempo: 138, zaehler: 4, takte: 56, raum: Raum.zimmer, samen: 359, glanz: 0.45);
  const akkA = 'G3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4 G3+Bb3+Eb4 A3+C4+Eb4 G3+Bb3+D4';
  const akkB = 'F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 F3+A3+D4 G3+Bb3+Eb4 F3+Bb3+D4 A3+C4+Eb4 F#3+A3+C4';
  const akkC = 'G3+Bb3+Eb4 G3+Bb3+Eb4 G3+C4+Eb4 G3+C4+Eb4 Ab3+C4+Eb4 Ab3+C4+Eb4 F#3+A3+C4 F#3+A3+C4';
  const weise = 'G4:.5 Bb4:.5 D5:1 F#5:.5 G5:.5 D5:1 | Bb4:.5 A4:.5 G4:1 r:1 D5:1 | Eb5:.5 D5:.5 C5:1 G4:.5 C5:.5 Eb5:1 | D5:.5 C5:.5 A4:1 F#4:1 r:1 | '
      'G4:.5 Bb4:.5 D5:1 F#5:.5 G5:.5 Bb5:1 | G5:.5 Eb5:.5 Bb4:1 G4:1 Bb4:1 | A4:.5 C5:.5 Eb5:1 D5:.5 C5:.5 A4:1 | G4:1 D4:1 G4:1 r:1 |';
  const gruss = 'r:2 D5:1 Bb4:1 | G5:2 D5:1 r:1 | G5:2 Eb5:1 C5:1 | F#5:2 A5:1 r:1 | r:2 D5:1 G5:1 | Bb5:2 G5:1 Eb5:1 | C5:1 Eb5:1 F#5:1 A5:1 | G5:2 r:2 |';
  const schaffner = 'D4:1.5 C4:.5 Bb3:1 F3:1 | A3:1.5 Bb3:.5 C4:1 r:1 | Bb3:1.5 A3:.5 G3:1 D3:1 | F3:1.5 G3:.5 A3:1 r:1 | '
      'G3:1.5 A3:.5 Bb3:1 Eb4:1 | D4:1.5 C4:.5 Bb3:1 r:1 | C4:1 Eb4:1 D4:1 C4:1 | F#3:1 A3:1 D4:1 r:1 |';
  const bassA = 'G2:1 D3:1 G2:1 D3:1 | G2:1 D3:1 Bb2:1 G2:1 | C2:1 G2:1 C3:1 G2:1 | D2:1 A2:1 D3:1 C3:1 | G2:1 D3:1 G2:1 Bb2:1 | Eb2:1 Bb2:1 Eb3:1 Bb2:1 | C2:1 A2:1 D2:1 F#2:1 | G2:1 D2:1 G1:1 r:1 | ';
  const bassB = 'Bb1:1 F2:1 Bb2:1 F2:1 | A1:1 F2:1 A2:1 F2:1 | G1:1 D2:1 G2:1 D2:1 | D2:1 A2:1 D3:1 A2:1 | Eb2:1 Bb2:1 Eb3:1 Bb2:1 | Bb1:1 F2:1 Bb2:1 F2:1 | C2:1 G2:1 A2:1 C3:1 | D2:1 A2:1 F#2:1 D2:1 | ';
  // Takte: 1 Vorspiel, 5 Weise, 13 mit Gruß, 21 der Schaffner, 29 Weise, 37 die Feder, 45 Weise, 53 Ausfahrt.
  p.stimme('cembalo', klang: cembalo, pegel: -22.5, hall: 0.18, lage: -0.16, locker: 0.006)
    ..spiele('G3:.5 Bb3:.5 D4:.5 F#4:.5 G4:1 r:1 | r:4 | G3:.5 Bb3:.5 D4:.5 F#4:.5 G4:.5 Bb4:.5 D5:1 | F#5:1 D5:1 A4:1 r:1 |', v: 0.42)
    ..spiele(weise, takt: 5, v: 0.52)
    ..spiele(weise, takt: 13, v: 0.5)
    ..begleite(akkB, const ['1:.4@.4 3:.4@.4'], takt: 21, v: 0.36)
    ..spiele(weise, takt: 29, v: 0.54)
    ..spiele(weise, takt: 45, v: 0.56)
    ..spiele('G4:.5 Bb4:.5 D5:1 F#5:.5 G5:.5 D5:1 | Bb4:.5 A4:.5 G4:1 r:2 | G4:.5 D4:.5 Bb3:1 r:2 | G3:1 r:3 |', takt: 53, v: 0.4);
  p.stimme('gezupft', klang: pizzicato, pegel: -23, hall: 0.14, lage: 0.12, locker: 0.006)
    ..spiele('G2:1 r:3 | G2:1 D3:1 r:2 | G2:1 r:3 | D2:1 A2:1 D3:1 r:1 |', v: 0.42)
    ..spiele('$bassA$bassA$bassB$bassA', takt: 5, v: 0.5)
    ..spiele('Eb2:1 r:1 Bb2:1 r:1 | Eb3:1 r:3 | C2:1 r:1 G2:1 r:1 | C3:1 r:3 | Ab1:1 r:1 Eb2:1 r:1 | Ab2:1 r:3 | D2:1 r:1 A2:1 r:1 | D3:1 C3:1 A2:1 F#2:1 |', takt: 37, v: 0.42)
    ..spiele(bassA, takt: 45, v: 0.52)
    ..spiele('G2:1 D3:1 G2:1 D3:1 | G2:1 D2:1 r:2 | G2:1 r:3 | G1:1 r:3 |', takt: 53, v: 0.42);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.26, lage: 0.34, locker: 0.014)
    ..spiele(gruss, takt: 13, v: 0.44)
    ..spiele('r:3 F5:.5 D5:.5 | C5:1 r:3 | r:3 D5:.5 Bb4:.5 | A4:1 r:3 | r:3 G5:.5 Eb5:.5 | D5:1 r:3 | r:4 | r:2 D5:.5 F#5:.5 A5:1 |', takt: 21, v: 0.4)
    ..spiele(gruss, takt: 45, v: 0.48);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23, hall: 0.2, lage: -0.36, locker: 0.012)
    ..spiele(schaffner, takt: 21, v: 0.5)
    ..spiele('r:4 | r:2 D3:.5 G3:.5 Bb3:1 | r:4 | G2:2 r:2 |', takt: 53, v: 0.38);
  // Eine schwarze Feder mit weißer Spitze, und sie lässt sich Zeit.
  p.stimme('feder', klang: celesta, pegel: -24.5, hall: 0.4, lage: 0.2, locker: 0.01)
    ..spiele('r:4 | r:2 D6:.5 Bb5:.5 G5:1 | r:4 | r:4 |', v: 0.36)
    ..spiele('Bb5:1 G5:1 Eb5:2 | r:2 D5:1 Eb5:1 | G5:1 Eb5:1 C5:2 | r:2 Bb4:1 C5:1 | Eb5:1 C5:1 Ab4:2 | r:2 G4:1 Ab4:1 | F#4:1 A4:1 C5:1 Eb5:1 | D5:3 r:1 |', takt: 37, v: 0.46)
    ..spiele('r:4 | r:4 | r:2 G5:.5 Bb5:.5 F#6:1 | G6:1 r:3 |', takt: 53, v: 0.36);
  p.stimme('begleitung', klang: gedaempfteStreicher, pegel: -29, hall: 0.34, lage: 0.05)
    .begleite(akkC, const ['0:3.8@.3'], takt: 37, v: 0.32);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.08, lage: 0.1, locker: 0.004)
    ..muster('..4...4.', takt: 5, anzahl: 32)
    ..muster('..4...4.', takt: 45, anzahl: 9);

  // --- Am Gleis ---
  const lauf = 'G2:.5 G2:.5 D3:.5 G2:.5 Bb2:.5 G2:.5 D3:.5 F#2:.5 | G2:.5 G2:.5 D3:.5 G2:.5 Bb2:.5 Bb2:.5 G2:.5 D2:.5 | C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 Eb2:.5 | D2:.5 D2:.5 A2:.5 D2:.5 F#2:.5 D2:.5 A2:.5 F#2:.5 | '
      'G2:.5 G2:.5 D3:.5 G2:.5 Bb2:.5 G2:.5 D3:.5 Bb2:.5 | Eb2:.5 Eb2:.5 Bb2:.5 Eb2:.5 G2:.5 Eb2:.5 Bb2:.5 G2:.5 | C2:.5 C2:.5 A2:.5 C2:.5 D2:.5 D2:.5 A2:.5 F#2:.5 | G2:.5 G2:.5 D3:.5 G2:.5 G1:1 r:1 | ';
  const laufB = 'Bb1:.5 Bb1:.5 F2:.5 Bb1:.5 D2:.5 Bb1:.5 F2:.5 D2:.5 | A1:.5 A1:.5 F2:.5 A1:.5 C2:.5 A1:.5 F2:.5 C2:.5 | G1:.5 G1:.5 D2:.5 G1:.5 Bb1:.5 G1:.5 D2:.5 Bb1:.5 | D2:.5 D2:.5 A2:.5 D2:.5 F2:.5 D2:.5 A2:.5 F2:.5 | '
      'Eb2:.5 Eb2:.5 Bb2:.5 Eb2:.5 G2:.5 Eb2:.5 Bb2:.5 G2:.5 | Bb1:.5 Bb1:.5 F2:.5 Bb1:.5 D2:.5 Bb1:.5 F2:.5 D2:.5 | C2:.5 C2:.5 G2:.5 C2:.5 A2:.5 C2:.5 G2:.5 C2:.5 | D2:.5 D2:.5 A2:.5 D2:.5 F#2:.5 D2:.5 A2:.5 F#2:.5 | ';
  p.stimme('laufbass', klang: kontrabass, pegel: -23, hall: 0.06, locker: 0.004, stamm: 'spannung')
    ..spiele('G2:4 | r:4 | G2:4 | D2:2 D2:.5 D2:.5 F#2:.5 A2:.5 |', v: 0.42)
    ..spiele('$lauf$lauf$laufB$lauf', takt: 5, v: 0.54)
    ..spiele('Eb2:4 | r:4 | C2:4 | r:4 | Ab1:4 | r:4 | D2:2 D2:1 D2:1 | D2:.5 D2:.5 F#2:.5 F#2:.5 A2:.5 A2:.5 C3:.5 C3:.5 |', takt: 37, v: 0.46)
    ..spiele(lauf, takt: 45, v: 0.58)
    ..spiele('G2:.5 G2:.5 D3:.5 G2:.5 Bb2:.5 G2:.5 D3:.5 F#2:.5 | G2:2 r:2 | r:4 | G1:3 r:1 |', takt: 53, v: 0.46);
  p.stimme('schiene', klang: gleisstoss, pegel: -28, hall: 0.12, lage: 0.05, locker: 0.004, stamm: 'spannung')
    ..muster('6.5.....', takt: 5, anzahl: 32)
    ..muster('5.4..... ........', takt: 37, anzahl: 4, takteJeMuster: 2)
    ..muster('6.5.....', takt: 45, anzahl: 9);
  p.stimme('wirbel', klang: kleinetrommel, pegel: -28.5, hall: 0.1, lage: 0.14, locker: 0.003, stamm: 'spannung')
    ..muster('3.443.44 3.443456', takt: 5, anzahl: 16, takteJeMuster: 2)
    ..muster('2.332.33', takt: 37, anzahl: 6)
    ..muster('33444555 56667778', takt: 43, anzahl: 1, takteJeMuster: 2)
    ..muster('4.554.55 4.554567', takt: 45, anzahl: 4, takteJeMuster: 2);
  p.stimme('eilig', klang: staccato, pegel: -26, hall: 0.2, lage: -0.26, locker: 0.004, stamm: 'spannung')
    ..begleite(akkA, const ['0:.3@.5 .5:.3@.34 1.5:.3@.46 2.5:.3@.4 3.5:.3@.34'], takt: 13, v: 0.4)
    ..begleite(akkB, const ['0:.3@.46 1.5:.3@.4 2.5:.3@.36'], takt: 21, v: 0.38)
    ..begleite(akkA, const ['0:.3@.5 .5:.3@.34 1.5:.3@.46 2.5:.3@.4 3.5:.3@.34'], takt: 29, v: 0.42)
    ..begleite(akkA, const ['0:.3@.54 .5:.3@.4 1:.3@.36 1.5:.3@.48 2.5:.3@.44 3:.3@.36 3.5:.3@.4'], takt: 45, v: 0.46);
  p.stimme('zitter', klang: zitterstreicher, pegel: -28.5, hall: 0.34, lage: 0.3, stamm: 'spannung')
    ..spiele('G4+D5:8 | G4+D5:4 | F#4+C5:3 r:1 |', v: 0.3)
    ..spiele('G4+Eb5:8 | G4+C5:8 | Ab4+Eb5:8 | F#4+C5:7 r:1 |', takt: 37, v: 0.42)
    ..spiele('G4+D5:8 | G4+Eb5:4 | F#4+D5:4 | G4+D5:8 | A4+C5:4 | G4+D5:4 |', takt: 45, v: 0.4);
  return p;
}

/// Im Abteil: „Schlafwagen dritter Klasse“. Dieselbe Weise wie in der Stadt, nur dass jetzt niemand rennt. Das Klavier sitzt am
/// Fenster, draußen ziehen Lichter vorbei (Vibraphon), und alle paar Takte kommt ein Schienenstoß.
Partitur spielElsternAbteil() {
  final p = Partitur(tempo: 84, zaehler: 4, takte: 34, raum: Raum.zimmer, samen: 367, glanz: 0.3);
  const akkA = 'G3+Bb3+D4 G3+Bb3+D4 G3+Bb3+D4 F3+Bb3+D4 Eb3+G3+C4 Eb3+G3+C4 F#3+A3+C4 F#3+A3+C4 G3+Bb3+D4 G3+Bb3+D4 G3+Bb3+Eb4 G3+Bb3+Eb4 G3+A3+Eb4 F#3+A3+C4 G3+Bb3+D4 G3+Bb3+D4';
  const akkB = 'F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 F3+A3+D4 G3+Bb3+Eb4 F3+Bb3+D4 Eb3+G3+C4 F#3+A3+C4';
  const eins = 'G4:1.5 Bb4:.5 D5:2 | F#5:1 G5:1 D5:2 | Bb4:1.5 A4:.5 G4:2 | r:2 D5:2 | Eb5:1.5 D5:.5 C5:2 | G4:1 C5:1 Eb5:2 | D5:1.5 C5:.5 A4:2 | F#4:3 r:1 |';
  const zwei = 'G4:1.5 Bb4:.5 D5:2 | F#5:1 G5:1 Bb5:2 | G5:1.5 Eb5:.5 Bb4:2 | G4:2 Bb4:2 | A4:1 C5:1 Eb5:2 | D5:1 C5:1 A4:2 | G4:4 | r:4 |';
  // Takte: 1 bis 2 anrollen, 3 Weise, 19 draußen, 27 Weise bis zum Schluss.
  p.stimme('klavier', klang: filzklavier, pegel: -21, hall: 0.24, lage: -0.12, locker: 0.016)
    ..spiele('$eins $zwei', takt: 3, v: 0.44)
    ..spiele(zwei, takt: 27, v: 0.4);
  p.stimme('hand', klang: filzklavier, pegel: -25.5, hall: 0.2, lage: -0.3, locker: 0.014)
    ..begleite('G3+Bb3+D4 G3+Bb3+D4', const ['0:1.8@.3 2.5:1.2@.24'], v: 0.32)
    ..begleite(akkA, const ['0:1.8@.32 2.5:1.2@.24'], takt: 3, v: 0.34)
    ..begleite(akkB, const ['0:1.4@.3 1.5:1@.24 2.5:1.3@.24'], takt: 19, v: 0.32)
    ..begleite('G3+Bb3+D4 G3+Bb3+D4 G3+Bb3+Eb4 G3+Bb3+Eb4 G3+A3+Eb4 F#3+A3+C4 G3+Bb3+D4 G3+Bb3+D4', const ['0:1.8@.3 2.5:1.2@.22'], takt: 27, v: 0.32);
  p.stimme('bass', klang: pizzicato, pegel: -24, hall: 0.16, lage: 0.1, locker: 0.012)
    ..spiele('G2:4 | D2:4 |', v: 0.36)
    ..spiele('G2:2 D2:2 | G2:4 | G2:2 D2:2 | F2:4 | Eb2:2 G2:2 | C2:4 | D2:2 A2:2 | D2:4 | G2:2 D2:2 | G2:4 | Eb2:2 Bb2:2 | Eb2:4 | C2:4 | D2:4 | G2:2 D2:2 | G1:4 |', takt: 3, v: 0.4)
    ..spiele('Bb1:2 F2:2 | A1:2 F2:2 | G1:2 D2:2 | D2:4 | Eb2:2 Bb2:2 | Bb1:2 F2:2 | C2:4 | D2:4 |', takt: 19, v: 0.4)
    ..spiele('G2:2 D2:2 | G2:4 | Eb2:2 Bb2:2 | Eb2:4 | C2:4 | D2:4 | G2:2 D2:2 | G1:4 |', takt: 27, v: 0.36);
  p.stimme('lichter', klang: vibraphon, pegel: -25, hall: 0.4, lage: 0.4, locker: 0.02)
    ..spiele('r:4 | r:4 | r:4 | F5:.5 D5:.5 r:3 | r:4 | r:4 | r:4 | r:2 A5:.5 F#5:.5 D5:1 | r:4 | r:4 | r:4 | r:2 G5:.5 Bb5:.5 Eb6:1 | r:4 | r:4 | r:2 D5:.5 G5:.5 Bb5:1 | F#6:1 G6:3 |', takt: 3, v: 0.3)
    ..spiele('F5:3 D5:1 | C5:3 A4:1 | Bb4:2 D5:2 | A4:4 | G4:1 Bb4:1 Eb5:2 | D5:2 Bb4:2 | C5:1 Eb5:1 G5:2 | F#5:4 |', takt: 19, v: 0.42)
    ..spiele('r:4 | r:4 | r:4 | r:2 G5:.5 Bb5:.5 Eb6:1 | r:4 | r:4 | r:2 D5:.5 G5:.5 Bb5:1 | F#6:1 G6:3 |', takt: 27, v: 0.28);
  p.stimme('decke', klang: gedaempfteStreicher, pegel: -30, hall: 0.4, lage: 0.05)
    ..begleite(akkB, const ['0:3.9@.3'], takt: 19, v: 0.32)
    ..begleite('G3+Bb3+D4 G3+Bb3+D4 G3+Bb3+Eb4 G3+Bb3+Eb4 G3+A3+Eb4 F#3+A3+C4 G3+Bb3+D4 G3+Bb3+D4', const ['0:3.9@.24'], takt: 27, v: 0.28);
  p.stimme('gleis', klang: gleisstoss, pegel: -34, hall: 0.2, lage: 0.05, locker: 0.006).muster('5.4..... ........', anzahl: 17, takteJeMuster: 2);
  return p;
}

/// Vogelfrei, am Brett: „Nachtflug“. Eine Altflöte fliegt über ein schlafendes Europa, darunter gehen gezupfte Schritte.
/// Rückt das Netz näher, laufen Bass und Streicher los, und ein Telegraf morst dazu, immer dasselbe Wort: VOGELFREI.
Partitur spielVogelfrei() {
  final p = Partitur(tempo: 100, zaehler: 4, takte: 46, raum: Raum.saal, samen: 941, glanz: 0.42);
  const akkA = 'C4+Eb4+G4 C4+Eb4+G4 C4+F4+Ab4 C4+Eb4+G4 C4+Eb4+Ab4 Db4+F4+Ab4 B3+D4+G4 C4+Eb4+G4';
  const akkB = 'Bb3+Eb4+G4 Bb3+D4+F4 C4+Eb4+G4 C4+Eb4+Ab4 C4+F4+Ab4 Db4+F4+Ab4 B3+D4+F4 B3+D4+G4';
  const weise = 'C5:1.5 Eb5:.5 G5:2 | B5:1 C6:1 G5:2 | Ab5:1.5 G5:.5 F5:1 C5:1 | Eb5:3 r:1 | Eb5:1.5 C5:.5 Ab4:2 | F5:1.5 Db5:.5 Ab4:2 | G4:1 B4:1 D5:1 F5:1 | Eb5:3 r:1 |';
  const ferne = 'G5:1 Bb5:1 Eb6:2 | D6:1 Bb5:1 F5:2 | Eb5:1 G5:1 C6:2 | C6:1.5 Ab5:.5 Eb5:2 | F5:1 Ab5:1 C6:2 | Db6:1.5 Ab5:.5 F5:2 | D6:1 B5:1 G5:1 F5:1 | D5:2 G4:2 |';
  const bassA = 'C3:2 G2:2 | C3:2 Eb3:2 | F2:2 C3:2 | C3:2 G2:2 | Ab2:2 Eb2:2 | Db3:2 Ab2:2 | G2:2 D2:2 | C2:3 r:1 |';
  const bassB = 'Eb2:2 Bb2:2 | D3:2 Bb2:2 | C3:2 G2:2 | Ab2:2 Eb3:2 | F2:2 C3:2 | Db3:2 Ab2:2 | G2:2 D3:2 | G2:2 F2:1 D2:1 |';
  // Takte: 1 über den Dächern, 5 Weise, 13 mit Federn, 21 die Ferne, 29 Weise, 37 Stille über dem Schnee, 43 weiter.
  p.stimme('flug', linie: LinienArt.altflote, pegel: -21.5, hall: 0.4, lage: -0.14, locker: 0.014)
    ..spiele('r:4 | r:4 | r:2 G4:1 B4:1 | r:4 |', v: 0.32)
    ..spiele(weise, takt: 5, v: 0.46)
    ..spiele(weise, takt: 13, v: 0.48)
    ..spiele('r:4 | r:2 F5:1 D5:1 | C5:4 | r:4 | r:4 | r:2 Ab4:1 Db5:1 | B4:4 | r:4 |', takt: 21, v: 0.34)
    ..spiele(weise, takt: 29, v: 0.5)
    ..spiele('C5:1.5 Eb5:.5 G5:2 | B5:1 C6:3 | r:4 | r:4 |', takt: 43, v: 0.32);
  p.stimme('feder', klang: celesta, pegel: -25, hall: 0.44, lage: 0.34, locker: 0.014)
    ..spiele('r:4 | r:2 C6:.5 G5:.5 Eb5:1 | r:4 | r:4 |', v: 0.34)
    ..spiele('r:2 C6:.5 G5:.5 Eb5:1 | r:4 | r:2 C6:.5 Ab5:.5 F5:1 | r:1 G5:.5 C6:.5 Eb6:2 | r:4 | r:2 Ab5:.5 F5:.5 Db5:1 | r:4 | r:1 G5:.5 Eb5:.5 C5:2 |', takt: 13, v: 0.34)
    ..spiele(ferne, takt: 21, v: 0.42)
    ..spiele('Eb6:2 C6:2 | G5:4 | Ab5:2 F5:2 | C5:4 | Db6:2 Ab5:2 | B5:3 r:1 |', takt: 37, v: 0.32);
  p.stimme('harfe', klang: harfe, pegel: -25.5, hall: 0.34, lage: -0.36, locker: 0.012)
    ..begleite('C4+Eb4+G4 C4+Eb4+G4 C4+F4+Ab4 B3+D4+G4', const ['0:2@.32'], v: 0.32)
    ..begleite(akkA, const ['.5:1@.3 2.5:1@.26'], takt: 13, v: 0.32)
    ..begleite(akkB, const ['0:1.6@.36 2:1.4@.28'], takt: 21, v: 0.34)
    ..begleite(akkA, const ['.5:1@.3 2.5:1@.26'], takt: 29, v: 0.32);
  p.stimme('schritte', klang: pizzicato, pegel: -23.5, hall: 0.2, lage: 0.12, locker: 0.008)
    ..spiele('C3:1 r:3 | G2:1 r:3 | F2:1 r:3 | G2:1 r:3 |', v: 0.4)
    ..spiele('$bassA $bassA $bassB $bassA', takt: 5, v: 0.44)
    ..spiele('Ab2:1 r:3 | r:4 | F2:1 r:3 | r:4 | Db3:1 r:3 | G2:1 r:3 |', takt: 37, v: 0.38)
    ..spiele('C3:2 G2:2 | C3:2 G2:2 | C3:1 r:3 | G2:1 r:3 |', takt: 43, v: 0.4);
  p.stimme('nacht', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.42, lage: 0.05)
    ..begleite('$akkA $akkA', const ['0:3.9@.3'], takt: 5, v: 0.32)
    ..begleite(akkB, const ['0:3.9@.34'], takt: 21, v: 0.36)
    ..begleite(akkA, const ['0:3.9@.32'], takt: 29, v: 0.34)
    ..begleite('C4+Eb4+Ab4 C4+Eb4+G4 C4+F4+Ab4 C4+Eb4+G4 Db4+F4+Ab4 B3+D4+G4 C4+Eb4+G4 C4+Eb4+G4', const ['0:3.9@.24'], takt: 37, v: 0.26);
  p.stimme('schnee', klang: besenKreis, pegel: -34, hall: 0.2, lage: 0.2).muster('3...2...', takt: 5, anzahl: 32);

  // --- Das Netz ---
  const lauf = 'C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 C2:.5 | C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 C2:.5 | F2:.5 F2:.5 C3:.5 F2:.5 Ab2:.5 F2:.5 C3:.5 F2:.5 | C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 C2:.5 | Ab1:.5 Ab1:.5 Eb2:.5 Ab1:.5 C2:.5 Ab1:.5 Eb2:.5 Ab1:.5 | Db2:.5 Db2:.5 Ab2:.5 Db2:.5 F2:.5 Db2:.5 Ab2:.5 Db2:.5 | G1:.5 G1:.5 D2:.5 G1:.5 B1:.5 G1:.5 D2:.5 G1:.5 | C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 C2:.5 | ';
  const laufB = 'Eb2:.5 Eb2:.5 Bb2:.5 Eb2:.5 G2:.5 Eb2:.5 Bb2:.5 Eb2:.5 | D2:.5 D2:.5 Bb2:.5 D2:.5 F2:.5 D2:.5 Bb2:.5 D2:.5 | C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 C2:.5 | Ab1:.5 Ab1:.5 Eb2:.5 Ab1:.5 C2:.5 Ab1:.5 Eb2:.5 Ab1:.5 | F2:.5 F2:.5 C3:.5 F2:.5 Ab2:.5 F2:.5 C3:.5 F2:.5 | Db2:.5 Db2:.5 Ab2:.5 Db2:.5 F2:.5 Db2:.5 Ab2:.5 Db2:.5 | G1:.5 G1:.5 D2:.5 G1:.5 B1:.5 G1:.5 D2:.5 G1:.5 | G1:.5 G1:.5 D2:.5 G1:.5 F2:.5 G1:.5 D2:.5 G1:.5 | ';
  p.stimme('laufbass', klang: kontrabass, pegel: -23, hall: 0.06, locker: 0.004, stamm: 'spannung')
    ..spiele('C2:4 | r:4 | F2:4 | G1:2 G1:.5 G1:.5 B1:.5 D2:.5 |', v: 0.42)
    ..spiele('$lauf $lauf $laufB $lauf', takt: 5, v: 0.52)
    ..spiele('Ab1:4 | r:4 | F2:4 | r:4 | Db2:2 Db2:1 Db2:1 | G1:.5 G1:.5 B1:.5 B1:.5 D2:.5 D2:.5 F2:.5 F2:.5 |', takt: 37, v: 0.44)
    ..spiele('C2:.5 C2:.5 G2:.5 C2:.5 Eb2:.5 C2:.5 G2:.5 C2:.5 | C2:2 r:2 | r:4 | G1:3 r:1 |', takt: 43, v: 0.42);
  p.stimme('telegraf', klang: schreibtaste, pegel: -30, hall: 0.24, lage: 0.42, locker: 0.002, stamm: 'spannung')
    ..muster(_vogelfreiMorse, takt: 5, anzahl: 1, takteJeMuster: 6)
    ..muster(_vogelfreiMorse, takt: 13, anzahl: 1, takteJeMuster: 6)
    ..muster(_vogelfreiMorse, takt: 21, anzahl: 1, takteJeMuster: 6)
    ..muster(_vogelfreiMorse, takt: 29, anzahl: 1, takteJeMuster: 6)
    ..muster(_vogelfreiMorse, takt: 37, anzahl: 1, takteJeMuster: 6);
  p.stimme('eilig', klang: staccato, pegel: -26, hall: 0.2, lage: -0.24, locker: 0.004, stamm: 'spannung')
    ..begleite(akkA, const ['0:.3@.46 1.5:.3@.4 2.5:.3@.36'], takt: 5, v: 0.36)
    ..begleite(akkA, const ['0:.3@.5 .5:.3@.34 1.5:.3@.46 2.5:.3@.4 3.5:.3@.34'], takt: 13, v: 0.4)
    ..begleite(akkB, const ['0:.3@.46 1.5:.3@.4 2.5:.3@.36'], takt: 21, v: 0.38)
    ..begleite(akkA, const ['0:.3@.54 .5:.3@.4 1:.3@.36 1.5:.3@.48 2.5:.3@.44 3:.3@.36 3.5:.3@.4'], takt: 29, v: 0.44)
    ..begleite('C4+Eb4+G4 C4+Eb4+G4', const ['0:.3@.4 1.5:.3@.34 2.5:.3@.3'], takt: 43, v: 0.34);
  p.stimme('zitter', klang: zitterstreicher, pegel: -28.5, hall: 0.36, lage: 0.28, stamm: 'spannung')
    ..spiele('C5+G5:8 | B4+G5:8 |', v: 0.3)
    ..spiele('C5+Eb5:4 | C5+G5:4 | C5+Ab5:4 | C5+Eb5:4 | C5+Eb5:4 | Db5+F5:4 | B4+D5:4 | C5+Eb5:4 |', takt: 29, v: 0.38)
    ..spiele('C5+Ab5:4 | C5+G5:4 | C5+Ab5:4 | C5+Eb5:4 | Db5+F5:4 | B4+F5:4 |', takt: 37, v: 0.42);
  p.stimme('wirbel', klang: kleinetrommel, pegel: -29.5, hall: 0.12, lage: 0.12, locker: 0.003, stamm: 'spannung')
    ..muster('3...3.34', takt: 13, anzahl: 16)
    ..muster('3.443.44 3.443456', takt: 29, anzahl: 4, takteJeMuster: 2)
    ..muster('2.......', takt: 37, anzahl: 4)
    ..muster('33444555 56667778', takt: 41, anzahl: 1, takteJeMuster: 2);
  return p;
}

/// VOGELFREI im Morsealphabet, in Sechzehnteln über sechs Takte.
const _vogelfreiMorse = '5.5.5.6.....6... 6...6.....6...6. ..5...5...5.6... 5.5...5.5.6...5. ..5.6...5...5... 5.5.............';

/// Vogelfrei, im eingeschneiten Wartesaal: „Kakao für alle“. Ein Ländler, der nirgends hinmuss. Die Zither sitzt beim Ofen,
/// das Akkordeon hat kalte Finger gehabt, und jemand rührt in einer Tasse.
Partitur spielWartesaal() {
  final p = Partitur(tempo: 96, zaehler: 3, takte: 56, raum: Raum.zimmer, samen: 953, glanz: 0.36);
  const akkA = 'A3+C4+F4 A3+C4+F4 Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4 Bb3+C4+E4 A3+C4+F4 A3+C4+F4 Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4 A3+C4+F4';
  const akkB = 'A3+D4+F4 A3+D4+F4 Bb3+D4+G4 Bb3+D4+G4 G3+C#4+E4 G3+C#4+E4 A3+D4+F4 A3+D4+F4 Bb3+D4+F4 Bb3+D4+F4 A3+C4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4 Bb3+C4+E4';
  const weise = 'C5:2 A4:1 | C5:1 D5:1 F5:1 | D5:2 Bb4:1 | C5:3 | Bb4:2 G4:1 | Bb4:1 A4:1 G4:1 | A4:2 F4:1 | G4:2 C5:1 | C5:2 A4:1 | C5:1 F5:1 A5:1 | G5:2 F5:1 | C5:3 | D5:1 Bb4:1 G4:1 | E4:1 G4:1 C5:1 | F4:3 | r:3 |';
  const draussen = 'D5:1 F5:1 C#6:1 | A5:3 | Bb5:2 A5:1 | G5:3 | E5:1 G5:1 Bb5:1 | A5:2 C#5:1 | D5:3 | r:3 | D5:1 F5:1 Bb5:1 | A5:1 G5:1 F5:1 | C5:2 F5:1 | A5:3 | G5:1 F5:1 D5:1 | C5:1 D5:1 E5:1 | F5:3 | G4:2 C5:1 |';
  const bassA = 'F2:1 r:2 | C2:1 r:2 | Bb2:1 r:2 | F2:1 r:2 | G2:1 r:2 | C2:1 r:2 | F2:1 r:2 | C2:1 r:2 | F2:1 r:2 | A2:1 r:2 | Bb2:1 r:2 | F2:1 r:2 | G2:1 r:2 | C2:1 r:2 | F2:1 r:2 | F2:1 r:2 |';
  const bassB = 'D2:1 r:2 | A2:1 r:2 | G2:1 r:2 | D2:1 r:2 | A2:1 r:2 | E2:1 r:2 | D2:1 r:2 | D2:1 r:2 | Bb2:1 r:2 | F2:1 r:2 | A2:1 r:2 | F2:1 r:2 | G2:1 r:2 | C2:1 r:2 | F2:1 r:2 | C2:1 r:2 |';
  // Takte: 1 der Ofen, 5 Weise, 21 draußen schneit es, 37 noch einmal für alle, 53 zudecken.
  p.stimme('zither', klang: zither, pegel: -21.5, hall: 0.24, lage: -0.22, locker: 0.016)
    ..spiele('r:3 | r:1 A4:1 C5:1 | r:3 | r:1 G4:1 C5:1 |', v: 0.36)
    ..spiele(weise, takt: 5, v: 0.48)
    ..begleite(akkB, const ['0:.9@.3 1:.9@.24 2:.9@.24'], takt: 21, v: 0.3)
    ..spiele(weise, takt: 37, v: 0.46)
    ..spiele('C5:2 A4:1 | F4:3 | r:1 A4:1 C5:1 | F5:3 |', takt: 53, v: 0.32);
  p.stimme('akkordeon', klang: akkordeon, pegel: -28, hall: 0.26, lage: 0.26, locker: 0.014)
    ..begleite(akkA, const ['1:.7@.34 2:.7@.3'], takt: 5, v: 0.34)
    ..begleite(akkB, const ['0:2.8@.26'], takt: 21, v: 0.28)
    ..begleite(akkA, const ['1:.7@.36 2:.7@.32'], takt: 37, v: 0.36)
    ..begleite('A3+C4+F4 A3+C4+F4 Bb3+D4+F4 A3+C4+F4', const ['0:2.8@.24'], takt: 53, v: 0.26);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.28, lage: 0.12, locker: 0.014)
    ..spiele(draussen, takt: 21, v: 0.42)
    ..spiele('r:3 | r:3 | F4:2 G4:1 | A4:3 | r:3 | r:3 | C5:2 A4:1 | Bb4:3 | r:3 | r:3 | D5:2 Bb4:1 | A4:3 | Bb4:2 D5:1 | C5:2 Bb4:1 | A4:3 | r:3 |', takt: 37, v: 0.36);
  p.stimme('bass', klang: pizzicato, pegel: -24, hall: 0.16, lage: 0.06, locker: 0.01)
    ..spiele('F2:1 r:2 | r:3 | C2:1 r:2 | r:3 |', v: 0.36)
    ..spiele('$bassA $bassB $bassA', takt: 5, v: 0.42)
    ..spiele('F2:1 r:2 | C2:1 r:2 | Bb1:1 r:2 | F2:1 r:2 |', takt: 53, v: 0.34);
  p.stimme('schnee', klang: celesta, pegel: -28.5, hall: 0.42, lage: 0.4, locker: 0.016)
    ..spiele('r:3 | r:1 A5:1 F5:1 | r:3 | D6:1 Bb5:1 G5:1 | r:3 | r:3 | r:1 D6:.5 A5:.5 F5:1 | r:3 | r:3 | r:3 | r:1 F6:1 C6:1 | r:3 | r:3 | r:3 | r:1 C6:.5 A5:.5 F5:1 | r:3 |', takt: 21, v: 0.36)
    ..spiele('r:3 | r:3 | r:3 | r:1 A5:.5 F5:.5 C5:1 | r:3 | r:3 | r:3 | r:1 E5:.5 G5:.5 C6:1 | r:3 | r:3 | r:3 | r:1 A5:.5 F5:.5 C5:1 | r:3 | r:3 | r:1 F5:.5 A5:.5 C6:1 | F6:1 r:2 |', takt: 37, v: 0.32);
  // Der Ofen und der Löffel in der Tasse.
  p.stimme('ofen', klang: heizrohr, pegel: -33, hall: 0.2, lage: -0.44, locker: 0.02).muster('4..... ...... ...3.. ......', takt: 1, anzahl: 14, takteJeMuster: 4);
  p.stimme('loeffel', klang: glas, pegel: -34, hall: 0.24, lage: 0.5, locker: 0.02)
    ..spiele('r:3 | r:3 | r:1 C7:.5 A6:.5 C7:1 | r:3 |', v: 0.3)
    ..spiele('r:2 C7:.5 A6:.5 | C7:1 r:2 | r:3 | r:3 |', takt: 17, v: 0.28)
    ..spiele('r:3 | r:1 C7:.5 A6:.5 F6:1 | r:3 | r:3 |', takt: 53, v: 0.28);
  return p;
}

/// „Fünf vor acht“: der Abreißkalender, morgens im Büro. Die Wanduhr geht, das Heizungsrohr wird warm, und am Ende schlägt es draußen acht.
Partitur spielKalender() {
  final p = Partitur(tempo: 98, zaehler: 4, takte: 38, swing: 0.57, raum: Raum.zimmer, samen: 811, glanz: 0.5);
  const akkA = 'A3+C4+D4 A3+C4+F4 Bb3+D4+F4 Bb3+C4+E4 A3+C4+F4 A3+C4+F#4 Bb3+D4+F4/Bb3+Db4+G4 A3+C4+F4/G3+Bb3+E4';
  const akkEnde = 'A3+C4+D4 A3+C4+F4 Bb3+D4+F4 Bb3+C4+E4 A3+C4+F4 A3+C4+F#4 Bb3+D4+F4/G3+Bb3+E4 A3+C4+F4';
  const akkB = 'A3+D4+F4 Bb3+D4+G4 Bb3+E4+G4 A3+C4+F4 Bb3+D4+F4 G3+C#4+E4 A3+D4+F4/B3+D4+F4 Bb3+C4+E4';
  const eins = 'C5:.5 D5:.5 F5:1 A5:1.5 G5:.5 | F5:1 D5:1 A4:2 | Bb4:.5 C5:.5 D5:1 F5:1.5 E5:.5 | D5:1 C5:1 G4:2 | C5:.5 D5:.5 F5:1 A5:1.5 C6:.5 | C6:1 A5:1 F#5:2 | ';
  const weiter = 'G5:1 Bb5:1 Ab5:1 G5:1 | F5:2 r:1 C5:1 |', schluss = 'G5:1 A5:.5 Bb5:.5 E5:1 G5:1 | F5:3 r:1 |';
  const weiseB = 'D5:1 F5:1 C#6:1 A5:1 | Bb5:2 A5:1 G5:1 | E5:1 G5:1 D6:1 Bb5:1 | A5:2 G5:1 F5:1 | D5:1 F5:1 A5:1 F5:1 | G5:2 E5:1 C#5:1 | D5:1 E5:1 F5:1 B4:1 | C5:3 r:1 |';
  const bassA = 'F2:2 C2:2 | D2:2 A2:2 | G2:2 D2:2 | C2:2 G2:1 E2:1 | F2:2 C2:2 | D2:2 F#2:2 | G2:2 Bb2:1 Bb2:1 | ';
  // Takte: 1 Wanduhr, 3 Weise, 11 mit Celesta, 19 der Blick aus dem Fenster, 27 noch einmal, 35 schlägt es acht.
  p.stimme('klavier', klang: filzklavier, pegel: -21.5, hall: 0.2, lage: -0.1, locker: 0.012)
    ..spiele('$eins$weiter', takt: 3, v: 0.46)
    ..spiele('r:4 | r:2 A5:.5 G5:.5 F5:1 | r:4 | r:2 E5:.5 F5:.5 G5:1 | r:4 | r:2 F#5:.5 A5:.5 C6:1 | r:4 | r:1 A5:.5 G5:.5 F5:1 r:1 |', takt: 11, v: 0.3)
    ..spiele('$eins$schluss', takt: 27, v: 0.46)
    ..spiele('r:4 | r:2 C5:.5 D5:.5 F5:1 | r:4 | r:4 |', takt: 35, v: 0.3);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.26, lage: 0.18, locker: 0.012)
    ..spiele('$eins$schluss', takt: 11, v: 0.44)
    ..spiele('r:4 | r:4 | r:2 G4:1 Bb4:1 | C5:3 r:1 | r:4 | r:2 A4:1 G4:1 | F4:2 D4:2 | E4:3 r:1 |', takt: 19, v: 0.36)
    ..spiele('A4:4 | A4:2 F4:2 | D4:2 F4:2 | E4:4 | A4:4 | A4:2 C5:2 | Bb4:2 Bb4:2 | A4:3 r:1 |', takt: 27, v: 0.34);
  p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.36, lage: 0.4, locker: 0.012)
    ..spiele(weiseB, takt: 19, v: 0.44)
    ..spiele('C6:.5 r:3.5 | r:2 D6:.5 C6:.5 A5:1 | F6:.5 r:3.5 | r:2 E6:.5 D6:.5 C6:1 | A5:.5 r:3.5 | r:2 C6:.5 D6:.5 F#6:1 | r:4 | F6:1 r:3 |', takt: 27, v: 0.28);
  p.stimme('zupfer', klang: pizzicato, pegel: -27, hall: 0.24, lage: -0.32, locker: 0.01)
    ..begleite('A3+C4+F4 A3+C4+F4', const ['1:.5@.34 3:.5@.3'], v: 0.36)
    ..begleite(akkA, const ['1:.5@.4 2.5:.4@.28 3:.5@.36'], takt: 3, v: 0.4)
    ..begleite(akkEnde, const ['1:.5@.4 2.5:.4@.28 3:.5@.36', '.5:.4@.28 1:.5@.4 3:.5@.36'], takt: 11, v: 0.42)
    ..begleite(akkEnde, const ['1:.5@.42 2.5:.4@.3 3:.5@.38'], takt: 27, v: 0.42);
  p.stimme('decke', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.4, lage: 0.05)
    ..begleite(akkB, const ['0:3.9@.34'], takt: 19, v: 0.36)
    ..begleite('A3+C4+F4 A3+C4+F4 A3+C4+F4 A3+C4+F4', const ['0:3.9@.24'], takt: 35, v: 0.28);
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.08, lage: 0.04, locker: 0.01)
    ..spiele('F2:3 r:1 | F2:2 C2:2 |', v: 0.42)
    ..spiele('${bassA}F2:2 C2:2 |', takt: 3, v: 0.5)
    ..spiele('${bassA.replaceAll('G2:2 Bb2:1 Bb2:1', 'G2:2 C2:2')}F2:3 C2:1 |', takt: 11, v: 0.52)
    ..spiele('D2:4 | G2:4 | C2:4 | F2:4 | Bb1:4 | A1:4 | D2:2 G2:2 | C2:3 r:1 |', takt: 19, v: 0.44)
    ..spiele('${bassA.replaceAll('G2:2 Bb2:1 Bb2:1', 'G2:2 C2:2')}F2:3 r:1 |', takt: 27, v: 0.52)
    ..spiele('F2:4 | r:4 | F2:4 | F2:2 C2:2 |', takt: 35, v: 0.36);
  // Die Wanduhr über dem Schreibtisch, zwei Schläge auf jeden Schlag des Stücks.
  p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.12, lage: 0.5, locker: 0.002).muster('5.4.5.4.', anzahl: 38);
  p.stimme('besen', klang: besenTipp, pegel: -32, hall: 0.12, lage: 0.12, locker: 0.006)
    ..muster('..5...54', takt: 11, anzahl: 8)
    ..muster('..5...54', takt: 27, anzahl: 8);
  // Die Heizung meldet sich auch zum Dienst.
  p.stimme('rohr', klang: heizrohr, pegel: -33, hall: 0.5, lage: -0.55, locker: 0.02).spiele('r:2 F3:.5 F3:.5 r:1 | r:4 |', v: 0.4);
  // Draußen schlägt es acht, zwei Schläge je Takt.
  p.stimme('turm', klang: glockeRohr, pegel: -29.5, hall: 0.85, lage: -0.4, locker: 0.004, kette: [() => Filter.tief(1900)]).spiele('F4:2 F4:2 | F4:2 F4:2 | F4:2 F4:2 | F4:2 F4:2 |', takt: 35, v: 0.42);
  return p;
}
