import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Dritte Stücke der Akten: Musik zum Suchen. Wer in der großen Geschichte eine
// Stunde durch dasselbe Haus geht, hört sie im Wechsel mit den beiden anderen
// Fassungen. Gleiche Tonart und dasselbe Motiv (Grundton, kleine Terz, große
// Septime, Quinte), aber eigene Melodien, leichtfüßiger und mit mehr Luft.

/// Schlosskeller „Auf Zehenspitzen“ in c-Moll: gezupfter Bass, trockene
/// Streicher, eine Klarinette, die um die Ecke lugt.
Partitur schlosskellerSpur() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 32, raum: Raum.saal, samen: 501, glanz: 1);
  const akkA = 'C3+Eb3+G3 B2+Eb3+G3 Bb2+Eb3+G3 A2+Eb3+G3 Ab2+C3+Eb3 Ab2+C3+F3 Ab2+D3+F3 G2+B2+F3';
  const akkB = 'G2+Bb2+Eb3 F2+Bb2+D3 G2+C3+Eb3 G2+B2+D3 Ab2+C3+Eb3 G2+Bb2+Eb3 A2+C3+F3 G2+B2+F3';
  final bass = p.stimme('bass', klang: pizzicato, pegel: -25, hall: 0.2, locker: 0.01);
  const gang = 'C3:1 r:1 G2:.5 r:1.5 | B2:1 r:1 G2:.5 r:1.5 | Bb2:1 r:1 G2:.5 r:1.5 | A2:1 r:1 Eb2:.5 r:1.5 | Ab2:1 r:1 Eb2:.5 r:1.5 | F2:1 r:1 C3:.5 r:1.5 | D3:1 r:1 Ab2:.5 r:1.5 | G2:1 r:1 G2:.5 A2:.5 B2:1 |';
  bass
    ..spiele(gang, v: 0.6)
    ..spiele(gang, takt: 9, v: 0.64)
    ..spiele('Eb3:1 r:1 Bb2:.5 r:1.5 | D3:1 r:1 Bb2:.5 r:1.5 | C3:1 r:1 G2:.5 r:1.5 | B2:1 r:1 G2:.5 r:1.5 | Ab2:1 r:1 Eb2:.5 r:1.5 | G2:1 r:1 Bb2:.5 r:1.5 | F2:1 r:1 C3:.5 r:1.5 | G2:1 r:1 D3:.5 B2:.5 G2:1 |', takt: 17, v: 0.62)
    ..spiele(gang, takt: 25, v: 0.6);
  final str = p.stimme('streicher', klang: staccato, pegel: -28, hall: 0.25, lage: -0.2, locker: 0.012);
  str
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.4 3:.3'], um: 12, v: 0.44)
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.4 3:.3'], takt: 9, um: 12, v: 0.48)
    ..begleite(akkB, const ['1:.3 3:.3'], takt: 17, um: 12, v: 0.42)
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.4 3:.3'], takt: 25, um: 12, v: 0.44);
  final kla = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.32, lage: 0.15, locker: 0.015);
  const lied = 'C4:.5 Eb4:.5 B4:1.5 r:.5 G4:1 | Eb4:.5 G4:.5 B4:1 r:2 | C4:.5 Eb4:.5 Bb4:1.5 r:.5 G4:1 | A4:1 G4:.5 Eb4:.5 C4:1 r:1 | '
      'Ab4:1.5 G4:.5 Eb4:1 C4:1 | F4:1 Ab4:1 C5:1.5 r:.5 | D5:.5 C5:.5 Ab4:1 F4:1 D4:1 | B3:1 D4:.5 F4:.5 G4:1 r:1 |';
  kla
    ..spiele(lied, takt: 9, v: 0.58)
    ..spiele(lied, takt: 25, v: 0.5);
  final cel = p.stimme('celesta', klang: celesta, pegel: -27, hall: 0.4, lage: 0.3, locker: 0.012);
  cel
    ..spiele('r:3 G5:.5 B5:.5 | r:4 | r:3 G5:.5 Bb5:.5 | r:4 | r:3 Eb5:.5 C6:.5 | r:4 | r:2 F5:.5 Ab5:.5 D6:1 | B5:1 r:3 |', v: 0.45)
    ..spiele(
        'Bb5:1 G5:1 Eb5:1 r:1 | D5:.5 F5:.5 Bb5:1 F5:1 r:1 | Eb5:1 G5:1 C6:1.5 r:.5 | B5:1 G5:1 D5:1 r:1 | '
        'C5:.5 Eb5:.5 Ab5:1 G5:1 Eb5:1 | Bb4:.5 Eb5:.5 G5:1 r:2 | A5:1 F5:1 C5:1 r:1 | B4:.5 D5:.5 F5:.5 G5:.5 B5:1 r:1 |',
        takt: 17,
        v: 0.52);
  p.stimme('tritt', klang: randschlag, pegel: -37, hall: 0.3, lage: -0.35, locker: 0.01, kette: [() => Filter.tief(2600)]).muster('5...3...4..3....', anzahl: 32, takteJeMuster: 2);
  return p;
}

/// Gewölbe „Wendeltreppe“ in g-Moll: Die Harfe geht im Kreis nach oben, die
/// Flöte ist immer eine halbe Drehung voraus.
Partitur gewoelbeSpur() {
  final p = Partitur(tempo: 108, zaehler: 3, takte: 40, raum: Raum.gewoelbe, samen: 511, glanz: 1.5);
  const akkA = 'G2+D3+Bb3+D4 F#2+D3+A3+D4 F2+D3+Bb3+D4 E2+C3+G3+C4 Eb2+Bb2+G3+Bb3 D2+Bb2+F3+Bb3 C2+G2+Eb3+G3 D2+A2+F#3+C4';
  const akkB = 'Bb2+F3+D4+F4 A2+F3+C4+F4 G2+D3+Bb3+D4 F#2+D3+A3+D4 Eb2+Bb2+G3+Eb4 D2+Bb2+F3+D4 C2+G2+Eb3+A3 D2+A2+F#3+C4';
  final har = p.stimme('harfe', klang: harfe, pegel: -24.5, hall: 0.22, lage: -0.2, locker: 0.012);
  for (final (takt, akk) in const [(1, akkA), (9, akkA), (17, akkB), (25, akkA), (33, akkA)]) {
    har.zerlege(akk, '012321', takt: takt, v: 0.44, halten: 1.8);
  }
  final fl = p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.34, lage: 0.2, locker: 0.02);
  const lied = 'G4:1 Bb4:1 F#5:1 | D5:2.5 r:.5 | G4:.5 Bb4:.5 D5:1 F5:1 | E5:2 C5:1 | Eb5:1.5 D5:.5 Bb4:1 | D5:1 Bb4:1 F4:1 | G4:1 C5:1 Eb5:1 | D5:2 r:1 |';
  fl
    ..spiele(lied, takt: 9, v: 0.55)
    ..spiele(lied, takt: 33, v: 0.5);
  final cem = p.stimme('cembalo', klang: cembalo, pegel: -27, hall: 0.22, lage: 0.3, locker: 0.01);
  cem
    ..spiele('D5:1 F5:1 Bb5:1 | A5:1.5 G5:.5 F5:1 | G5:1 D5:1 Bb4:1 | A4:1 D5:1 F#5:1 | G5:1 Eb5:1 Bb4:1 | F5:1 D5:1 Bb4:1 | Eb5:1 C5:1 A4:1 | F#4:1 A4:1 C5:1 |', takt: 17, v: 0.5)
    ..spiele('r:3 | r:1 A4:.5 D5:.5 F#5:1 | r:3 | r:1 G4:.5 C5:.5 E5:1 | r:3 | r:1 F4:.5 Bb4:.5 D5:1 | r:3 | r:1 A4:.5 C5:.5 F#5:1 |', takt: 25, v: 0.42);
  final cello = p.stimme('cello', linie: LinienArt.cello, pegel: -26, hall: 0.3, lage: 0.05, locker: 0.025);
  cello
    ..spiele('Bb3:3 | A3:3 | Bb3:3 | G3:3 | G3:3 | F3:3 | Eb3:3 | F#3:2 r:1 |', takt: 25, v: 0.52)
    ..spiele('D3:3 | D3:3 | D3:3 | C3:3 | Bb2:3 | Bb2:3 | C3:3 | D3:2 r:1 |', takt: 33, v: 0.46);
  p.stimme('stufen', klang: randschlag, pegel: -38, hall: 0.4, lage: -0.4, locker: 0.012, kette: [() => Filter.tief(2200)]).muster('4..3..4..2..', anzahl: 40, takteJeMuster: 2);
  return p;
}

/// Ravensmoor „Neun kalte Zimmer“ in h-Moll: ein Walzer, den niemand tanzt.
/// Tür auf, Kerze hoch, leer, weiter.
Partitur ravensmoorSpur() {
  final p = Partitur(tempo: 88, zaehler: 3, takte: 40, raum: Raum.saal, samen: 521, glanz: 2.5);
  const akkA = 'F#3+B3+D4 F#3+A#3+C#4 F#3+B3+D4 F#3+B3+D4 D3+G3+B3 E3+G3+B3 E3+G3+B3 E3+A#3+C#4';
  const akkB = 'D3+F#3+A3 E3+A3+C#4 D3+F#3+B3 C#3+F#3+A3 D3+G3+B3 D3+F#3+A3 E3+G3+B3 E3+F#3+A#3';
  const tiefA = 'B1:3 | A#1:3 | A1:3 | G#1:3 | G1:3 | E2:3 | C#2:3 | F#1:3 |';
  final li = p.stimme('klavier', klang: pedalklavier, pegel: -25.5, hall: 0.26, lage: -0.12, locker: 0.014);
  for (final (takt, tief, akk) in const [(1, tiefA, akkA), (9, tiefA, akkA), (17, 'D2:3 | C#2:3 | B1:3 | F#1:3 | G1:3 | F#1:3 | E2:3 | F#1:3 |', akkB), (25, tiefA, akkA), (33, tiefA, akkA)]) {
    li
      ..spiele(tief, takt: takt, v: 0.5)
      ..begleite(akk, const ['1:.9@.36 2:.9@.3'], takt: takt);
  }
  final re = p.stimme('melodie', klang: pedalklavier, pegel: -24, hall: 0.3, lage: 0.15, locker: 0.02);
  const lied = 'B4:1 D5:1 A#5:1 | F#5:3 | B4:1 D5:1 A5:1 | F#5:2 D5:1 | G5:1.5 F#5:.5 D5:1 | E5:2 B4:1 | G4:1 B4:1 E5:1 | C#5:2 r:1 |';
  re
    ..spiele(lied, takt: 9, v: 0.5)
    ..spiele(lied, takt: 25, v: 0.42);
  final cel = p.stimme('celesta', klang: celesta, pegel: -26.5, hall: 0.42, lage: 0.28, locker: 0.02);
  cel
    ..spiele('r:3 | r:1 A#5:1 F#5:1 | r:3 | r:1 B5:1 F#5:1 | r:3 | r:1 G5:1 E5:1 | r:3 | r:1 C#6:1 A#5:1 |', v: 0.4)
    ..spiele('F#5:1 A5:1 D6:1 | C#6:2 A5:1 | B5:1 F#5:1 D5:1 | C#5:2 r:1 | D5:1 G5:1 B5:1 | A5:1.5 F#5:.5 D5:1 | E5:1 G5:1 B5:1 | A#5:2 r:1 |', takt: 17, v: 0.48);
  p.stimme('geige', linie: LinienArt.geige, pegel: -26, hall: 0.4, lage: -0.25, locker: 0.025)
    ..spiele('r:3 | r:3 | F#5:3 | D5:2 r:1 | r:3 | r:3 | E5:3 | C#5:2 r:1 |', takt: 25, v: 0.42)
    ..spiele('F#5:3 | F#5:2 C#5:1 | D5:3 | D5:2 F#5:1 | B4:3 | G4:1 B4:1 E5:1 | G5:2 E5:1 | C#5:2 A#4:1 |', takt: 33, v: 0.52);
  p.stimme('uhr', klang: uhrtick, pegel: -39, hall: 0.3, lage: 0.45, locker: 0, streuung: 0.03).muster('5.3.3.', anzahl: 40);
  return p;
}

/// Nachtexpress „Von Wagen zu Wagen“ in e-Moll: ein schneller Swing, der sich
/// am Gang festhält, wenn der Zug in die Kurve geht.
Partitur nachtexpressSpur() {
  final p = Partitur(tempo: 132, zaehler: 4, takte: 40, swing: 0.62, raum: Raum.zimmer, samen: 531);
  const akkA = 'E3+G3+C#4 E3+G3+C#4 E3+A3+C4 F#3+A3+C4 F#3+A3+D#4 D#3+A3+B3 E3+G3+B3 D#3+A3+B3';
  const akkB = 'E3+G3+C4 D3+G3+B3 E3+A3+C4 D#3+A3+B3 E3+G3+C4 D3+G3+B3 E3+G3+C#4 D#3+F#3+A3';
  const gangA = 'E2:2 B1:2 | E2:2 G2:2 | A1:2 E2:2 | A1:2 C2:2 | B1:2 F#2:2 | B1:2 D#2:2 | E2:2 B1:2 | B1:1 C#2:1 D#2:1 B1:1 |';
  final git = p.stimme('gitarre', klang: schlaggitarre, pegel: -27, hall: 0.1, lage: -0.3, locker: 0.006);
  final bass = p.stimme('bass', klang: kontrabass, pegel: -24.5, hall: 0.06, locker: 0.008);
  for (final (takt, akk, gang) in const [
    (1, akkA, gangA),
    (9, akkA, gangA),
    (17, akkB, 'C2:2 G1:2 | G1:2 D2:2 | F#1:2 C2:2 | B1:2 F#1:2 | C2:2 E2:2 | G1:2 B1:2 | A1:2 E2:2 | B1:1 A1:1 F#1:1 D#2:1 |'),
    (25, akkA, gangA),
    (33, akkA, gangA),
  ]) {
    git.begleite(akk, const ['0:.4@.34 1:.25@.58 2:.4@.34 3:.25@.58'], takt: takt);
    bass.spiele(gang, takt: takt, v: 0.6);
  }
  final kla = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.2, lage: 0.15, locker: 0.012);
  const lied = 'r:1 E4:.5 G4:.5 D#5:1 B4:1 | r:1 B4:.5 C#5:.5 E5:1.5 r:.5 | C5:1 A4:.5 C5:.5 E5:1 C5:1 | A4:2 r:2 | '
      'r:1 B4:.5 D#5:.5 F#5:1 A5:1 | A5:.5 F#5:.5 D#5:1 B4:1 r:1 | G4:.5 B4:.5 E5:1 B4:.5 E5:.5 G5:1 | F#5:1 D#5:1 B4:1 r:1 |';
  kla
    ..spiele(lied, takt: 9, v: 0.6)
    ..spiele(lied, takt: 33, v: 0.55);
  p.stimme('akkordeon', klang: akkordeon, pegel: -26, hall: 0.18, lage: 0.35, locker: 0.012).spiele(
      'G5:1.5 E5:.5 C5:2 | D5:.5 G5:.5 B5:1 G5:1 D5:1 | C5:1 E5:1 A5:1.5 r:.5 | F#5:1 D#5:1 B4:1 r:1 | '
      'E5:.5 G5:.5 C6:1.5 B5:.5 G5:1 | B5:1 G5:1 D5:1 r:1 | C#5:1 E5:1 G5:1 A5:1 | F#5:1 A5:1 D#5:1 r:1 |',
      takt: 17,
      v: 0.5);
  p.stimme('vibraphon', klang: vibraphon, pegel: -26.5, hall: 0.25, lage: -0.15, locker: 0.012, nach: (b) => b.tremolo(5, 0.3)).spiele(
      'G4:1.5 B4:.5 C#5:2 | r:2 E5:.5 C#5:.5 B4:1 | C5:1.5 E5:.5 A5:2 | r:4 | D#5:1.5 F#5:.5 A5:2 | r:2 F#5:.5 D#5:.5 B4:1 | E5:1.5 G5:.5 B5:2 | A5:1 F#5:1 D#5:1 r:1 |',
      takt: 25,
      v: 0.52);
  p.stimme('besen', klang: besenTipp, pegel: -34, hall: 0.1, lage: 0.1, locker: 0.004).muster('..5.', anzahl: 40);
  p.stimme('kreis', klang: besenKreis, pegel: -36, hall: 0.1, lage: 0.05).muster('5.4.', anzahl: 40, dauer: 1.8);
  p.stimme('gleis', klang: gleisstoss, pegel: -33, hall: 0.12, locker: 0.003).muster('5....... ........', anzahl: 40, takteJeMuster: 4);
  return p;
}

/// Blue Palm „Eismaschine“ in fis-Moll: Ein Synthesizerbass tropft, das Neon
/// flackert dazwischen, die Gitarre lehnt am Automaten.
Partitur bluePalmSpur() {
  final p = Partitur(tempo: 100, zaehler: 4, takte: 32, raum: Raum.saal, samen: 541);
  final bass = p.stimme('bass', klang: synthbass, pegel: -24.5, hall: 0.04, locker: 0.003);
  void tropfen(int takt, List<(String, String, String)> toene, double v) {
    for (final (i, (a, b, c)) in toene.indexed) {
      bass.spiele('$a:.5 r:.5 $a:.5@${v - 0.12} $b:.5 r:.5 $c:.5 $a:.5@${v - 0.1} r:.5 |', takt: takt + i, v: v);
    }
  }

  const a = [('F#1', 'C#2', 'F#2'), ('F#1', 'C#2', 'E2'), ('D2', 'A1', 'D2'), ('D2', 'A1', 'F#2'), ('B1', 'F#1', 'B1'), ('B1', 'F#1', 'D2'), ('C#2', 'G#1', 'C#2'), ('C#2', 'G#1', 'B1')];
  tropfen(1, a, 0.58);
  tropfen(9, a, 0.62);
  tropfen(17, const [('A1', 'E2', 'A1'), ('E2', 'B1', 'G#2'), ('F#1', 'C#2', 'F#2'), ('C#2', 'G#1', 'E2'), ('D2', 'A1', 'F#2'), ('A1', 'E2', 'C#2'), ('B1', 'F#1', 'D2'), ('C#2', 'G#1', 'F2')], 0.6);
  tropfen(25, a, 0.58);
  const funkeln = 'F#4+A4+C#5+F5 F#4+A4+C#5+E5 F#4+A4+C#5+D5 F#4+A4+B4+D5 F#4+B4+D5+F#5 E4+B4+D5+F#5 F4+G#4+C#5+F5 F4+G#4+B4+C#5';
  p.stimme('glas', klang: glas, pegel: -28.5, hall: 0.4, lage: 0.3, locker: 0.004)
    ..zerlege(funkeln, '0.1.2.3.2.1.2.1.', v: 0.4)
    ..zerlege('E4+A4+C#5+E5 E4+G#4+B4+E5 F#4+A4+C#5+F#5 E4+G#4+C#5+E5 F#4+A4+D5+F#5 E4+A4+C#5+E5 F#4+B4+D5+F#5 F4+G#4+C#5+F5', '0.1.2.3.2.1.2.1.', takt: 17, v: 0.42)
    ..zerlege(funkeln, '0...2...3...1...', takt: 25, v: 0.4);
  p.stimme('flaeche', klang: flaeche, pegel: -28, hall: 0.4, nach: (b) => b.chor())
    ..begleite('F#3+A3+C#4 F#3+A3+C#4 F#3+A3+C#4 F#3+A3+D4 F#3+B3+D4 F#3+B3+D4 F3+G#3+C#4 F3+G#3+B3', const ['0:4'], takt: 9, v: 0.42)
    ..begleite('E3+A3+C#4 E3+G#3+B3 F#3+A3+C#4 E3+G#3+C#4 F#3+A3+D4 E3+A3+C#4 F#3+B3+D4 F3+G#3+C#4', const ['0:4'], takt: 17, v: 0.46)
    ..begleite('F#3+A3+C#4 F#3+A3+C#4 F#3+A3+C#4 F#3+A3+D4 F#3+B3+D4 F#3+B3+D4 F3+G#3+C#4 F3+G#3+B3', const ['0:4'], takt: 25, v: 0.38);
  final git = p.stimme('gitarre', klang: twanggitarre, pegel: -24.5, hall: 0.45, lage: -0.2, locker: 0.014, nach: (b) => b.tremolo(5.4, 0.35));
  const lied = 'r:1 F#3:.5 A3:.5 F4:2@.62 | C#4:3 r:1 | r:1 F#3:.5 A3:.5 D4:1 C#4:1 | A3:3 r:1 | r:1 B3:.5 D4:.5 F#4:1.5 E4:.5 | D4:2 B3:1 r:1 | C#4:1 B3:.5 G#3:.5 F3:2 | C#3:3 r:1 |';
  git
    ..spiele(lied, takt: 9, v: 0.56)
    ..spiele(lied, takt: 25, v: 0.5);
  p.stimme('epiano', klang: epiano, pegel: -26, hall: 0.3, lage: 0.1, locker: 0.014, nach: (b) => b.chor()).spiele(
      'C#5:1 E5:1 A5:2 | G#5:1.5 E5:.5 B4:2 | A4:1 C#5:1 F#5:2 | E5:2 C#5:1 r:1 | D5:1 F#5:1 A5:2 | E5:1.5 C#5:.5 A4:2 | B4:1 D5:1 F#5:1 D5:1 | C#5:1 G#4:1 F4:1 r:1 |',
      takt: 17,
      v: 0.5);
  p.stimme('hihat', klang: hihat, pegel: -37, hall: 0.08, lage: 0.2, locker: 0.003).muster('5.3.5.3.5.3.5.33', anzahl: 32);
  p.stimme('trommel', klang: neontrommel, pegel: -33, hall: 0.2, locker: 0.003).muster('..4...4.', takt: 9, anzahl: 16, takteJeMuster: 2);
  return p;
}

/// Sendeschluss „Hinter den Kulissen“ in f-Moll: Der Bass läuft durch die
/// Gänge, das Vibraphon hält die Türen auf, die Trompete flüstert.
Partitur sendeschlussSpur() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 36, swing: 0.64, raum: Raum.zimmer, samen: 551, glanz: 0.5);
  const gangA = 'F2:1 Ab2:1 C3:1 Ab2:1 | E2:1 G2:1 C3:1 G2:1 | Eb2:1 Ab2:1 C3:1 Ab2:1 | D2:1 F2:1 Bb2:1 F2:1 | Db2:1 F2:1 Ab2:1 F2:1 | C2:1 E2:1 G2:1 Bb2:1 | F2:1 Eb2:1 Db2:1 C2:1 | C2:1 G1:1 E2:1 C2:1 |';
  const gangB = 'Bb1:1 Db2:1 F2:1 Ab2:1 | Eb2:1 G2:1 Bb2:1 Db3:1 | Ab2:1 G2:1 F2:1 Eb2:1 | Db2:1 F2:1 Ab2:1 Db2:1 | G2:1 F2:1 Db2:1 Bb1:1 | C2:1 E2:1 G2:1 E2:1 | F2:1 Ab2:1 C3:1 Ab2:1 | E2:1 D2:1 C2:1 G1:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.07, locker: 0.009)
    ..spiele(gangA, v: 0.6)
    ..spiele(gangA, takt: 9, v: 0.64)
    ..spiele(gangB, takt: 17, v: 0.64)
    ..spiele(gangA, takt: 25, v: 0.62)
    ..spiele('F2:2 C2:2 | Db2:2 Ab1:2 | C2:2 G1:2 | C2:1 G1:1 E2:1 r:1 |', takt: 33, v: 0.55);
  const akkA = 'Ab3+C4+F4 G3+C4+E4 Ab3+C4+Eb4 Ab3+D4+F4 Ab3+B3+F4 Bb3+E4+G4 Ab3+C4+Eb4 Bb3+C4+E4';
  p.stimme('vibraphon', klang: vibraphon, pegel: -26, hall: 0.26, lage: 0.25, locker: 0.012, nach: (b) => b.tremolo(5.2, 0.3))
    ..begleite(akkA, const ['.5:1.4@.42 2.5:1@.36', '1:2.2@.4'], v: 0.4)
    ..begleite(akkA, const ['.5:1.4@.4 2.5:1@.34', '1:2.2@.38'], takt: 9, v: 0.4)
    ..begleite('Ab3+Db4+F4 G3+Db4+F4 G3+C4+Eb4 Ab3+Db4+F4 Bb3+Db4+F4 Bb3+E4+G4 Ab3+C4+F4 Bb3+C4+E4', const ['1:2.2@.36'], takt: 17, v: 0.38)
    ..begleite(akkA, const ['.5:1.4@.4 2.5:1@.34', '1:2.2@.38'], takt: 25, v: 0.4)
    ..begleite('Ab3+C4+F4 Ab3+B3+F4 Bb3+C4+E4 Bb3+C4+E4', const ['0:3.4@.4'], takt: 33, v: 0.4);
  const lied = 'r:1 F4:.5 Ab4:.5 E5:1.5 C5:.5 | r:4 | r:1 F4:.5 Ab4:.5 Eb5:1 C5:1 | D5:2 Bb4:1 r:1 | B4:1 Ab4:.5 F4:.5 B4:1 r:1 | C5:1.5 Bb4:.5 G4:1 E4:1 | F4:3 r:1 | r:4 |';
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -25, hall: 0.28, lage: -0.15, locker: 0.014, kette: [() => Filter.tief(3600)])
    ..spiele(lied, takt: 9, v: 0.52)
    ..spiele(lied, takt: 25, v: 0.48);
  p.stimme('klavier', klang: barklavier, pegel: -25.5, hall: 0.18, lage: -0.3, locker: 0.012).spiele(
      'F5:1 Db5:.5 F5:.5 Ab5:1 r:1 | G5:1 Eb5:1 Db5:1 r:1 | C5:.5 Eb5:.5 G5:1 Eb5:1 r:1 | F5:1.5 Eb5:.5 Db5:1 C5:1 | '
      'Db5:1 Bb4:1 F5:1 r:1 | E5:1 G5:.5 E5:.5 C5:1 r:1 | Ab4:.5 C5:.5 F5:1 Ab5:1 r:1 | G5:1 E5:1 C5:1 r:1 |',
      takt: 17,
      v: 0.52);
  p.stimme('besen', klang: besenTipp, pegel: -34, hall: 0.1, lage: 0.05, locker: 0.005).muster('.5.5', anzahl: 32);
  p.stimme('ride', klang: ride, pegel: -37, hall: 0.12, lage: 0.35, locker: 0.004).muster('5...5.4.5...5.4.', takt: 9, anzahl: 24, takteJeMuster: 2);
  return p;
}

/// Abendfrieden „Heckenhöhe“ in a-Moll: ein kleiner Marsch durch die Parzellen.
/// Alle grüßen, alle zählen mit.
Partitur abendfriedenSpur() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 36, raum: Raum.zimmer, samen: 561, glanz: 0.5);
  const gangA = 'A2:1 r:1 E2:1 r:1 | G#2:1 r:1 E2:1 r:1 | G2:1 r:1 E2:1 r:1 | F#2:1 r:1 D3:1 r:1 | F2:1 r:1 C3:1 r:1 | E2:1 r:1 C3:1 r:1 | D3:1 r:1 F2:1 r:1 | E2:1 r:1 E2:.5 F#2:.5 G#2:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -24.5, hall: 0.14, locker: 0.008)
    ..spiele(gangA, v: 0.62)
    ..spiele(gangA, takt: 9, v: 0.64)
    ..spiele('C3:1 r:1 G2:1 r:1 | B2:1 r:1 G2:1 r:1 | A2:1 r:1 E2:1 r:1 | G#2:1 r:1 E2:1 r:1 | F2:1 r:1 C3:1 r:1 | E2:1 r:1 C3:1 r:1 | F#2:1 r:1 D3:1 r:1 | E2:1 r:1 B2:.5 G#2:.5 E2:1 |', takt: 17, v: 0.64)
    ..spiele(gangA, takt: 25, v: 0.62)
    ..spiele('A2:1 r:1 E2:1 r:1 | F2:1 r:1 C3:1 r:1 | D3:1 r:1 F2:1 r:1 | E2:1 r:3 |', takt: 33, v: 0.55);
  const akkA = 'C4+E4+A4 B3+E4+G#4 C4+E4+A4 A3+D4+F#4 A3+C4+F4 G3+C4+E4 A3+D4+F4 G#3+D4+E4';
  p.stimme('akkordeon', klang: akkordeon, pegel: -28.5, hall: 0.14, lage: 0.3, locker: 0.008)
    ..begleite(akkA, const ['1:.35 3:.35'], v: 0.42)
    ..begleite(akkA, const ['1:.35 3:.35'], takt: 9, v: 0.42)
    ..begleite('G3+C4+E4 G3+B3+D4 A3+C4+E4 G#3+B3+E4 A3+C4+F4 G3+C4+E4 A3+D4+F#4 G#3+D4+E4', const ['1:.35 3:.35'], takt: 17, v: 0.44)
    ..begleite(akkA, const ['1:.35 3:.35'], takt: 25, v: 0.42)
    ..begleite('C4+E4+A4 A3+C4+F4 A3+D4+F4 G#3+D4+E4', const ['1:.35 3:.35', '1:.35 3:.35', '1:.35 3:.35', '1:.35'], takt: 33, v: 0.38);
  const lied = 'A4:.5 C5:.5 G#5:1 E5:1 r:1 | B4:.5 E5:.5 G#5:1 E5:1 r:1 | A4:.5 C5:.5 G5:1 E5:1 r:1 | F#5:1 D5:.5 F#5:.5 A5:1 r:1 | '
      'A5:.5 G5:.5 F5:1 C5:1 A4:1 | G5:.5 F5:.5 E5:1 C5:1 r:1 | D5:.5 F5:.5 A5:1 F5:1 D5:1 | E5:1 D5:.5 B4:.5 G#4:1 r:1 |';
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.22, lage: -0.1, locker: 0.01)
    ..spiele(lied, takt: 9, v: 0.58)
    ..spiele(lied, takt: 25, v: 0.54);
  p.stimme('geige', linie: LinienArt.geige, pegel: -24.5, hall: 0.24, lage: -0.3, locker: 0.012).spiele(
      'G5:1.5 E5:.5 C5:1 r:1 | D5:1 B4:.5 D5:.5 G5:1 r:1 | E5:1.5 C5:.5 A4:1 r:1 | B4:1 E5:1 G#5:1 r:1 | A5:1 F5:.5 A5:.5 C6:1 r:1 | G5:1 E5:1 C5:1 r:1 | F#5:.5 A5:.5 D5:1 F#5:1 r:1 | E5:1 G#5:.5 B5:.5 E5:1 r:1 |',
      takt: 17,
      v: 0.54);
  p.stimme('glocken', klang: spieluhr, pegel: -30, hall: 0.35, lage: 0.35, locker: 0.01).spiele('r:3 E5:.5 G#5:.5 | r:4 | r:3 E5:.5 G5:.5 | r:4 | r:3 C5:.5 A5:.5 | r:4 | r:3 F5:.5 A5:.5 | r:4 |', v: 0.42);
  p.stimme('nadeln', klang: randschlag, pegel: -38, hall: 0.1, lage: 0.5, locker: 0.006, kette: [() => Filter.hoch(1400)]).muster('5.35.3.5.35.3.33', anzahl: 36);
  return p;
}

/// Das rote Siegel „Quadrat C, Fund vier“ in b-Moll: Die Oud zählt Schritte,
/// die Rahmentrommel gräbt.
Partitur siegelSpur() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 32, raum: Raum.saal, samen: 571, glanz: 1);
  const b1 = 'Bb2:.5 F3:.5 Bb3:.5 C4:.25 Db4:.25 C4:.5 A3:.5 Bb3:1', b2 = 'Bb2:.5 F3:.5 Db4:.5 C4:.25 Bb3:.25 A3:.5 C4:.5 Bb3:1';
  const h = 'B2:.5 F#3:.5 B3:.5 C#4:.25 D#4:.25 C#4:.5 B3:.5 F#3:1', es = 'Eb3:.5 Bb3:.5 Eb4:.5 Db4:.25 C4:.25 Bb3:.5 Gb3:.5 Eb3:1';
  const f = 'F2:.5 C3:.5 F3:.5 A3:.25 Bb3:.25 C4:.5 A3:.5 F3:1';
  const riff = '$b1 | $b2 | $h | $b2 | $es | $b1 | $f | $b2 |';
  final ou = p.stimme('oud', klang: oud, pegel: -23, hall: 0.24, lage: -0.2, locker: 0.01);
  ou
    ..spiele(riff, v: 0.56)
    ..spiele(riff, takt: 9, v: 0.54)
    ..spiele('$es | $es | $b1 | $b2 | $h | $h | $f | $f |', takt: 17, v: 0.54)
    ..spiele(riff, takt: 25, v: 0.54);
  p.stimme('bordun', klang: bassStreicher, pegel: -28, hall: 0.25)
    ..spiele('Bb1+F2:4 | Bb1+F2:4 | B1+F#2:4 | Bb1+F2:4 | Eb2+Bb2:4 | Bb1+F2:4 | F2+C3:4 | Bb1+F2:4 |', takt: 9, v: 0.45)
    ..spiele('Eb2+Bb2:4 | Eb2+Bb2:4 | Bb1+F2:4 | Bb1+F2:4 | B1+F#2:4 | B1+F#2:4 | F2+C3:4 | F2+C3:4 |', takt: 17, v: 0.5)
    ..spiele('Bb1+F2:4 | Bb1+F2:4 | B1+F#2:4 | Bb1+F2:4 | Eb2+Bb2:4 | Bb1+F2:4 | F2+C3:4 | Bb1+F2:4 |', takt: 25, v: 0.42);
  const lied = 'Bb4:1 Db5:1 A5:2@.56 | F5:3 r:1 | F#5:1 D#5:.5 C#5:.5 B4:1 r:1 | Bb4:1 Db5:1 F5:1 r:1 | Gb5:1.5 F5:.5 Eb5:1 Bb4:1 | Db5:1 F5:1 Bb5:1.5 r:.5 | A5:1 F5:.5 Eb5:.5 C5:1 A4:1 | Bb4:3 r:1 |';
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.4, lage: 0.2, locker: 0.018)
    ..spiele(lied, takt: 9, v: 0.54)
    ..spiele(lied, takt: 25, v: 0.48);
  p.stimme('geige', linie: LinienArt.geige, pegel: -26, hall: 0.36, lage: -0.3, locker: 0.02).spiele(
      'Eb5:2 Gb5:1 Bb5:1 | Bb5:1.5 Gb5:.5 Eb5:2 | Db5:2 F5:1 Bb5:1 | F5:3 r:1 | D#5:2 F#5:1 B5:1 | B5:1.5 F#5:.5 D#5:2 | C5:1 Eb5:1 F5:1 A5:1 | A5:1 F5:1 C5:1 r:1 |',
      takt: 17,
      v: 0.5);
  p.stimme('dum', klang: trommelDum, pegel: -29, hall: 0.2, lage: 0.05, locker: 0.005).muster('7..5..6.', anzahl: 32);
  p.stimme('tek', klang: trommelTek, pegel: -34, hall: 0.18, lage: 0.15, locker: 0.005).muster('..4..5.4..4.35.4', anzahl: 32, takteJeMuster: 2);
  p.stimme('schellen', klang: schellen, pegel: -38, hall: 0.2, lage: 0.35, locker: 0.006).muster('..3...3.', takt: 9, anzahl: 24);
  return p;
}

/// Zartbitter „Krümel auf Marmor“ in h-Moll: auf Zehenspitzen durch die
/// Fabrik. Xylophon und Fagott naschen abwechselnd, die Klarinette passt auf.
Partitur zartbitterSpur() {
  final p = Partitur(tempo: 116, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 581, glanz: 0.6);
  const gang = 'B2:.5 r:.5 F#2:.5 r:.5 B2:.5 r:.5 D3:.5 r:.5 | A#2:.5 r:.5 F#2:.5 r:.5 A#2:.5 r:.5 C#3:.5 r:.5 | A2:.5 r:.5 D3:.5 r:.5 A2:.5 r:.5 F#2:.5 r:.5 | G#2:.5 r:.5 D3:.5 r:.5 G#2:.5 r:.5 B2:.5 r:.5 | '
      'G2:.5 r:.5 D3:.5 r:.5 G2:.5 r:.5 B2:.5 r:.5 | F#2:.5 r:.5 B2:.5 r:.5 D3:.5 r:.5 B2:.5 r:.5 | E2:.5 r:.5 B2:.5 r:.5 C#3:.5 r:.5 G2:.5 r:.5 | F#2:.5 r:.5 C#3:.5 r:.5 F#2:1 r:1 |';
  const gangB = 'D3:.5 r:.5 A2:.5 r:.5 D3:.5 r:.5 F#2:.5 r:.5 | C#3:.5 r:.5 A2:.5 r:.5 C#3:.5 r:.5 E2:.5 r:.5 | G2:.5 r:.5 D3:.5 r:.5 G2:.5 r:.5 B2:.5 r:.5 | G2:.5 r:.5 D3:.5 r:.5 Bb2:.5 r:.5 G2:.5 r:.5 | '
      'F#2:.5 r:.5 A2:.5 r:.5 D3:.5 r:.5 A2:.5 r:.5 | E2:.5 r:.5 B2:.5 r:.5 G#2:.5 r:.5 E2:.5 r:.5 | A2:.5 r:.5 E2:.5 r:.5 A2:.5 r:.5 C#3:.5 r:.5 | F#2:.5 r:.5 C#3:.5 r:.5 A#2:1 r:1 |';
  final bass = p.stimme('bass', klang: pizzicato, pegel: -24.5, hall: 0.14, locker: 0.006);
  for (final (t, g) in const [(1, gang), (9, gang), (17, gangB), (25, gang), (33, gang)]) {
    bass.spiele(g, takt: t, v: 0.58);
  }
  const akk = 'F#3+B3+D4 F#3+A#3+C#4 F#3+A3+D4 F3+B3+D4 G3+B3+D4 F#3+B3+D4 G3+B3+E4 F#3+A#3+C#4';
  const akkB = 'F#3+A3+D4 E3+A3+C#4 G3+B3+D4 G3+Bb3+D4 F#3+A3+D4 E3+G#3+D4 G3+A3+C#4 F#3+A#3+E4';
  final harfe_ = p.stimme('harfe', klang: harfe, pegel: -28, hall: 0.18, lage: -0.3, locker: 0.006);
  for (final (t, a) in const [(9, akk), (17, akkB), (25, akk), (33, akk)]) {
    harfe_.begleite(a, const ['1:.35 3:.35'], takt: t, v: 0.44);
  }
  // Ein Bissen links, ein Bissen rechts.
  const nascht = 'r:.5 B4:.25 D5:.25 F#5:.5 r:.5 D5:.5 r:1.5 | r:4 | r:.5 A4:.25 D5:.25 F#5:.5 r:.5 A5:.5 r:1.5 | r:4 | r:.5 B4:.25 D5:.25 G5:.5 r:.5 D5:.5 r:1.5 | r:4 | r:.5 G5:.25 E5:.25 C#5:.5 r:.5 B4:.5 r:1.5 | A#4:.25 C#5:.25 F#5:.5 r:3 |';
  const grunzt = 'r:4 | r:.5 F#3:.25 A#3:.25 C#4:.5 r:.5 F#3:.5 r:1.5 | r:4 | r:.5 F3:.25 G#3:.25 B3:.5 r:.5 D4:.5 r:1.5 | r:4 | r:.5 F#3:.25 B3:.25 D4:.5 r:.5 B3:.5 r:1.5 | r:4 | r:2 C#4:.5 A#3:.5 F#3:.5 r:.5 |';
  p.stimme('xylophon', klang: xylophon, pegel: -28, hall: 0.18, lage: 0.35, locker: 0.006)
    ..spiele(nascht, v: 0.5)
    ..spiele(nascht, takt: 9, v: 0.44)
    ..spiele(nascht, takt: 33, v: 0.5);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -24.5, hall: 0.18, lage: -0.25, locker: 0.008)
    ..spiele(grunzt, v: 0.56)
    ..spiele(grunzt, takt: 9, v: 0.5)
    ..spiele(grunzt, takt: 33, v: 0.54);
  // Der Walzer, in vier Viertel geschmuggelt.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.24, lage: 0.1, locker: 0.012)
    ..spiele('F#4:2 E4:.5 F#4:.5 A4:1 | A4:3 r:1 | G4:2 F#4:.5 G4:.5 B4:1 | Bb4:3 r:1 | A4:1 D5:1 F#5:1.5 r:.5 | E5:1 D5:1 B4:1.5 r:.5 | C#5:1 B4:1 A4:1 G4:1 | F#4:1.5 E4:.5 C#4:1 r:1 |', takt: 17, v: 0.56)
    ..spiele('B4:.5 C#5:.5 D5:1 A#5:.9@.7 r:.1 F#5:1 | F#5:.5 E5:.5 C#5:1 A#4:1 r:1 | A4:.5 D5:.5 F#5:1 D5:1 r:1 | D5:1 B4:.5 G#4:.5 F4:1 r:1 | B4:.5 D5:.5 G5:1 D5:1 B4:1 | F#5:.5 E5:.5 D5:1 B4:1 r:1 | '
        'E5:1 C#5:.5 E5:.5 G5:1 r:1 | F#5:1 E5:.5 C#5:.5 A#4:1 r:1 |', takt: 25, v: 0.56);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -30, hall: 0.26, lage: 0.05)
    ..begleite(akkB, const ['0:3.8'], takt: 17, v: 0.4)
    ..begleite(akk, const ['0:3.8'], takt: 25, v: 0.42);
  p.stimme('klick', klang: randschlag, pegel: -36, hall: 0.1, lage: 0.45, locker: 0.006, kette: [() => Filter.hoch(1600)]).muster('..4...4...4.3.4.', anzahl: 40, ton: 'A6');
  p.stimme('spachtel', klang: besenKreis, pegel: -35, hall: 0.12, lage: -0.4, locker: 0.01, kette: [() => Filter.hoch(1500)]).muster('4...3...', takt: 9, anzahl: 32);
  return p;
}

/// Letzter Tanz 1764 „Auf Strümpfen über Marmor“ in g-Moll: Die Schuhe trägt man in der Hand. Cembalo und Fagott spielen
/// Verstecken, die Mandoline verrät sie beide, und irgendwo schlägt ein Pfau ein Rad.
Partitur maskenballSpur() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 583, glanz: 0.6);
  const gang = 'G2:.5 r:.5 D3:.5 r:.5 G2:.5 r:.5 Bb2:.5 r:.5 | F#2:.5 r:.5 D3:.5 r:.5 F#2:.5 r:.5 A2:.5 r:.5 | F2:.5 r:.5 Bb2:.5 r:.5 F2:.5 r:.5 D2:.5 r:.5 | E2:.5 r:.5 Bb2:.5 r:.5 E2:.5 r:.5 G2:.5 r:.5 | '
      'Eb2:.5 r:.5 Bb2:.5 r:.5 Eb2:.5 r:.5 G2:.5 r:.5 | D2:.5 r:.5 G2:.5 r:.5 Bb2:.5 r:.5 G2:.5 r:.5 | C3:.5 r:.5 G2:.5 r:.5 A2:.5 r:.5 Eb2:.5 r:.5 | D2:.5 r:.5 A2:.5 r:.5 D2:1 r:1 |';
  const gangB = 'G2:.5 r:.5 D3:.5 r:.5 G2:.5 r:.5 B2:.5 r:.5 | F#2:.5 r:.5 D3:.5 r:.5 A2:.5 r:.5 F#2:.5 r:.5 | E2:.5 r:.5 B2:.5 r:.5 G2:.5 r:.5 E2:.5 r:.5 | C3:.5 r:.5 G2:.5 r:.5 Eb2:.5 r:.5 C2:.5 r:.5 | '
      'D2:.5 r:.5 G2:.5 r:.5 B2:.5 r:.5 D3:.5 r:.5 | E2:.5 r:.5 G2:.5 r:.5 A2:.5 r:.5 C#3:.5 r:.5 | D3:.5 r:.5 A2:.5 r:.5 F#2:.5 r:.5 A2:.5 r:.5 | D2:.5 r:.5 F#2:.5 r:.5 A2:1 r:1 |';
  final bass = p.stimme('bass', klang: pizzicato, pegel: -24.5, hall: 0.14, locker: 0.006);
  for (final (t, g) in const [(1, gang), (9, gang), (17, gangB), (25, gang), (33, gang)]) {
    bass.spiele(g, takt: t, v: 0.58);
  }
  const akk = 'G3+Bb3+D4 F#3+A3+D4 F3+Bb3+D4 E3+Bb3+D4 G3+Bb3+Eb4 G3+Bb3+D4 A3+C4+Eb4 F#3+A3+D4';
  const akkB = 'G3+B3+D4 F#3+A3+D4 G3+B3+E4 G3+C4+Eb4 G3+B3+D4 G3+C#4+E4 F#3+A3+D4 F#3+C4+D4';
  final harfe_ = p.stimme('harfe', klang: harfe, pegel: -28, hall: 0.18, lage: -0.3, locker: 0.006);
  for (final (t, a) in const [(9, akk), (17, akkB), (25, akk), (33, akk)]) {
    harfe_.begleite(a, const ['1:.35 3:.35'], takt: t, v: 0.44);
  }
  // Einer trippelt, einer wartet, bis er damit fertig ist.
  const trippelt = 'r:.5 G4:.25 Bb4:.25 D5:.5 r:.5 Bb4:.5 r:1.5 | r:4 | r:.5 F4:.25 Bb4:.25 D5:.5 r:.5 F5:.5 r:1.5 | r:4 | r:.5 G4:.25 Bb4:.25 Eb5:.5 r:.5 Bb4:.5 r:1.5 | r:4 | r:.5 Eb5:.25 C5:.25 A4:.5 r:.5 G4:.5 r:1.5 | F#4:.25 A4:.25 D5:.5 r:3 |';
  const wartet = 'r:4 | r:.5 D3:.25 F#3:.25 A3:.5 r:.5 D3:.5 r:1.5 | r:4 | r:.5 E3:.25 G3:.25 Bb3:.5 r:.5 D3:.5 r:1.5 | r:4 | r:.5 D3:.25 G3:.25 Bb3:.5 r:.5 G3:.5 r:1.5 | r:4 | r:2 A3:.5 F#3:.5 D3:.5 r:.5 |';
  p.stimme('cembalo', klang: cembalo, pegel: -27.5, hall: 0.18, lage: 0.35, locker: 0.006)
    ..spiele(trippelt, um: 12, v: 0.5)
    ..spiele(trippelt, takt: 9, um: 12, v: 0.44)
    ..spiele(trippelt, takt: 33, um: 12, v: 0.5);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -24.5, hall: 0.18, lage: -0.25, locker: 0.008)
    ..spiele(wartet, v: 0.56)
    ..spiele(wartet, takt: 9, v: 0.5)
    ..spiele(wartet, takt: 33, v: 0.54);
  // Das Sonnentrio, in vier Viertel geschmuggelt.
  p.stimme('mandoline', klang: mandoline, pegel: -23.5, hall: 0.2, lage: 0.12, locker: 0.01)
    .spiele('B4:1 D5:1 G5:1.5 r:.5 | F#5:1 E5:.5 D5:.5 A4:1 r:1 | G5:1 F#5:.5 E5:.5 B4:1 r:1 | Eb5:1 D5:.5 C5:.5 G4:1 r:1 | B4:1 D5:1 G5:1.5 r:.5 | E5:1 C#5:.5 E5:.5 A5:1 r:1 | F#5:1 E5:.5 D5:.5 C#5:.5 D5:.5 r:1 | C5:.5 A4:.5 F#4:1 D4:1 r:1 |', takt: 17, v: 0.54);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.24, lage: 0.1, locker: 0.012)
    .spiele('G4:.5 A4:.5 Bb4:1 F#4:.9@.7 r:.1 D5:1 | D5:.5 C5:.5 A4:1 F#4:1 r:1 | F4:.5 Bb4:.5 D5:1 Bb4:1 r:1 | Bb4:1 G4:.5 E4:.5 D4:1 r:1 | G4:.5 Bb4:.5 Eb5:1 Bb4:1 G4:1 | D5:.5 C5:.5 Bb4:1 G4:1 r:1 | C5:1 A4:.5 C5:.5 Eb5:1 r:1 | D5:1 C5:.5 A4:.5 F#4:1 r:1 |', takt: 25, v: 0.56);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -30, hall: 0.26, lage: 0.05)
    ..begleite(akkB, const ['0:3.8'], takt: 17, v: 0.4)
    ..begleite(akk, const ['0:3.8'], takt: 25, v: 0.42);
  p.stimme('klick', klang: randschlag, pegel: -36, hall: 0.1, lage: 0.45, locker: 0.006, kette: [() => Filter.hoch(1600)]).muster('..4...4...4.3.4.', anzahl: 40, ton: 'A6');
  p.stimme('schellen', klang: schellen, pegel: -38, hall: 0.14, lage: -0.4, locker: 0.006).muster('........3.......', takt: 9, anzahl: 32);
  return p;
}
