import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Für die langen Kapitel im Schlosskeller und im Gewölbe: je Haus drei Stücke mehr, damit neun Kapitel nicht aus denselben
// acht Minuten bestehen. Sie gehören zu Augenblicken, nicht zu Personen, und verraten darum nichts.

/// Schlosskeller „Neunzehn Löffel“ in Es-Dur: Um zwei Uhr nachts gibt es Linsensuppe, und für ein paar Minuten ist es wieder ein
/// Fest. In der Mitte wird es Moll: Einer lobt die Suppe, die er nicht probiert hat.
Partitur neunzehnLoeffel() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 40, raum: Raum.gewoelbe, samen: 1101, glanz: 1);
  const akk = 'G3+Bb3+Eb4 G3+C4+Eb4 Ab3+C4+Eb4 Ab3+Bb3+D4 G3+Bb3+Eb4 Ab3+C4+Eb4 Ab3+C4+F4/Ab3+Bb3+D4 G3+Bb3+Eb4';
  const moll = 'Eb3+G3+C4 Eb3+G3+C4 F3+G3+B3 F3+G3+B3 F3+Ab3+D4 Eb3+G3+C4 F#3+A3+C4 F3+G3+B3';
  const bass = 'Eb2:.7 r:1.3 Bb2:.7 r:1.3 | C3:.7 r:1.3 G2:.7 r:1.3 | F2:.7 r:1.3 C3:.7 r:1.3 | Bb2:.7 r:1.3 F2:.7 r:1.3 | Eb2:.7 r:1.3 Bb2:.7 r:1.3 | Ab2:.7 r:1.3 Eb2:.7 r:1.3 | F2:.7 r:1.3 Bb2:.7 r:1.3 | Eb2:.7 r:1.3 Bb2:.4 r:.6 Eb2:.4 r:.6 |';
  const lied = 'Bb4:1 G4:.5 Bb4:.5 Eb5:1.5 D5:.5 | C5:1 G4:.5 C5:.5 Eb5:1.7 r:.3 | F5:1 C5:.5 F5:.5 Ab5:1 G5:.5 F5:.5 | D5:1 F5:1 Bb4:1.7 r:.3 | '
      'Bb4:1 G4:.5 Bb4:.5 Eb5:1.5 F5:.5 | G5:1 Eb5:.5 C5:.5 Ab4:1.7 r:.3 | C5:.5 Eb5:.5 F5:1 D5:.5 F5:.5 Bb4:1 | Eb5:1.6 r:2.4 |';
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.006)
    ..spiele(bass, v: 0.5)
    ..spiele(bass, takt: 9, v: 0.56)
    ..spiele('C3:.7 r:3.3 | G2:.7 r:3.3 | B2:.7 r:3.3 | G2:.7 r:3.3 | F2:.7 r:3.3 | G2:.7 r:3.3 | D3:.7 r:3.3 | G2:.7 r:1.3 F2:.7 r:1.3 |', takt: 17, v: 0.46)
    ..spiele(bass, takt: 25, v: 0.56)
    ..spiele(bass, takt: 33, v: 0.62);
  p.stimme('zupfer', klang: pizzicato, pegel: -25.5, hall: 0.2, lage: -0.3, locker: 0.006)
    ..begleite(akk, const ['1:.4@.42 3:.4@.46'], v: 0.44)
    ..begleite(akk, const ['1:.4@.44 2.5:.3@.34 3:.4@.46'], takt: 9, v: 0.46)
    ..begleite(moll, const ['1:.5@.34 2:.5@.3', '1:.5@.34'], takt: 17, v: 0.34)
    ..begleite(akk, const ['1:.4@.44 3:.4@.46'], takt: 25, v: 0.46)
    ..begleite(akk, const ['1:.4@.46 2.5:.3@.38 3:.4@.5'], takt: 33, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.24, lage: 0.12, locker: 0.008)
    ..spiele(lied, v: 0.5)
    // Die Antworten zum Fagott.
    ..spiele('r:4 | r:2 G4:.5 C5:.5 Eb5:.7 r:.3 | r:4 | r:2 F5:.5 D5:.5 Bb4:.7 r:.3 | r:4 | r:2 C5:.5 Eb5:.5 Ab5:.7 r:.3 | r:4 | r:2 Bb4:.5 Eb5:.5 G5:.7 r:.3 |', takt: 9, v: 0.4)
    ..spiele(lied, takt: 33, v: 0.58);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.18, lage: -0.1, locker: 0.008)
    ..spiele(lied, takt: 9, um: -24, v: 0.54)
    ..spiele('r:3 Bb2:.4 r:.6 | r:3 C3:.4 r:.6 | r:3 F3:.4 r:.6 | r:2 D3:.4 r:.6 F3:.4 r:.6 | r:3 Bb2:.4 r:.6 | r:3 Ab2:.4 r:.6 | r:4 | r:2 G3:.4 r:.6 Eb3:.4 r:.6 |', takt: 33, v: 0.48);
  // Das Geschirr. Es sind neunzehn, wer will, zählt nach.
  p.stimme('loeffel', klang: glas, pegel: -31, hall: 0.26, lage: 0.38, locker: 0.012)
      .spiele('r:1.5 Eb6:.5 r:1 G6:.5 r:.5 | r:4 | r:1.5 F6:.5 r:.5 Ab6:.5 r:1 | r:3 Bb6:.5 F6:.5 | r:1.5 Eb6:.5 r:1 Bb6:.5 r:.5 | r:4 | r:.5 F6:.5 Ab6:.5 r:.5 Bb6:.5 F6:.5 r:1 | r:1 G6:.5 r:.5 Eb6:.5 G6:.5 Bb6:.5 Eb6:.5 |', takt: 1, v: 0.4);
  p.stimme('spieluhr', klang: celesta, pegel: -26, hall: 0.34, lage: 0.3, locker: 0.006)
    ..zerlege(akk.replaceFirst('Ab3+C4+F4/Ab3+Bb3+D4', 'Ab3+C4+F4'), '0.2.1.2.', takt: 9, um: 24, v: 0.26)
    ..spiele(lied, takt: 25, um: 12, v: 0.44)
    ..zerlege(akk.replaceFirst('Ab3+C4+F4/Ab3+Bb3+D4', 'Ab3+C4+F4'), '0.2.1.2.', takt: 33, um: 24, v: 0.28);
  // Und einer isst nicht.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.34, lage: -0.12, locker: 0.018)
    ..spiele('C4:1 Eb4:1 B4:2 | G4:3 r:1 | D4:1 F4:1 B4:1.5 Ab4:.5 | G4:3 r:1 | C4:1 Ab4:1 F4:1.5 Eb4:.5 | D4:1 Eb4:1 G4:1.7 r:.3 | F#4:1.5 A4:.5 C5:1 A4:1 | G4:2.6 r:1.4 |', takt: 17, v: 0.52)
    ..spiele('G3:3.6 r:.4 | G3:3.6 r:.4 | Ab3:3.6 r:.4 | F3:3.6 r:.4 | G3:3.6 r:.4 | C4:3.6 r:.4 | Ab3:2 Bb3:2 | G3:2.6 r:1.4 |', takt: 33, v: 0.4);
  p.stimme('akkordeon', klang: akkordeon, pegel: -27, hall: 0.2, lage: -0.35, locker: 0.01)
    ..begleite(akk, const ['0:1.8 2:1.6'], takt: 25, v: 0.36)
    ..begleite(akk, const ['0:1.8 2:1.6'], takt: 33, v: 0.4);
  p.stimme('besen', klang: besenTipp, pegel: -33, hall: 0.12, lage: 0.25, locker: 0.005)
    ..muster('..4...4.', takt: 9, anzahl: 8)
    ..muster('..4...4.', takt: 25, anzahl: 16);
  return p;
}

/// Schlosskeller „Das zwölfte Brot“ in c-Moll und As-Dur: Vier Uhr nachts, und jemand hält ein Brot so, wie er etwas anderes
/// halten würde. Ein Klavier unter einer Decke, ein Cello, ein Harmonium, das kaum atmet.
Partitur zwoelftesBrot() {
  final p = Partitur(tempo: 66, zaehler: 3, takte: 32, raum: Raum.gewoelbe, samen: 1102, glanz: 2);
  const eins = 'Eb3+G3+C4 Eb3+Ab3+C4 Eb3+G3+Bb3 D3+F3+Bb3 Eb3+G3+C4 F3+Ab3+C4 Eb3+Ab3+C4 D3+G3+B3';
  const zwei = 'Eb3+Ab3+C4 Eb3+G3+Bb3 F3+Ab3+C4 Eb3+G3+C4 Eb3+Ab3+C4 F3+Bb3+D4 Eb3+G3+Bb3 G3+Bb3+Eb4';
  const brot = 'G4:1.5 Ab4:.5 G4:1 | C5:2 Eb5:1 | D5:1 C5:1 Bb4:1 | F4:2.6 r:.4 | G4:1.5 Ab4:.5 G4:1 | F4:1 Ab4:1 C5:1 | Eb5:1 D5:1 C5:1 | B4:2.4 r:.6 |';
  const warm = 'C5:1.5 Bb4:.5 Ab4:1 | G4:2 Eb4:1 | F4:1 G4:1 Ab4:1 | G4:2.6 r:.4 | C5:1.5 Bb4:.5 Ab4:1 | Bb4:1 D5:1 F5:1 | Eb5:1.5 D5:.5 Bb4:1 | Eb5:2.4 r:.6 |';
  p.stimme('klavier', klang: pedalklavier, pegel: -22, hall: 0.26, lage: -0.1, locker: 0.014)
    ..spiele(brot, v: 0.44)
    ..spiele(warm, takt: 9, v: 0.42)
    ..spiele('r:3 | r:1 G5:.5 Eb5:.5 C5:1 | r:3 | r:1 F5:.5 D5:.5 Bb4:1 | r:3 | r:1 Ab5:.5 F5:.5 C5:1 | r:3 | r:1 D5:.5 B4:.5 G4:1 |', takt: 17, v: 0.3)
    ..spiele(warm, takt: 25, v: 0.44);
  p.stimme('linke', klang: filzklavier, pegel: -25, hall: 0.24, lage: -0.2, locker: 0.012)
    ..zerlege(eins, '012', v: 0.32)
    ..zerlege(zwei, '012', takt: 9, v: 0.34)
    ..zerlege(eins, '012121', takt: 17, v: 0.3)
    ..zerlege(zwei, '012121', takt: 25, v: 0.34);
  p.stimme('bass', klang: bassStreicher, pegel: -26.5, hall: 0.2)
    ..spiele('Ab2:2.8 r:.2 | Eb2:2.8 r:.2 | F2:2.8 r:.2 | C3:2.8 r:.2 | Ab2:2.8 r:.2 | Bb2:2.8 r:.2 | Eb2:2.8 r:.2 | Eb2:2.8 r:.2 |', takt: 9, v: 0.36)
    ..spiele('C3:2.8 r:.2 | Ab2:2.8 r:.2 | Eb2:2.8 r:.2 | Bb2:2.8 r:.2 | C3:2.8 r:.2 | F2:2.8 r:.2 | Ab2:2.8 r:.2 | G2:2.8 r:.2 |', takt: 17, v: 0.4)
    ..spiele('Ab2:2.8 r:.2 | Eb2:2.8 r:.2 | F2:2.8 r:.2 | C3:2.8 r:.2 | Ab2:2.8 r:.2 | Bb2:2.8 r:.2 | Eb2:2.8 r:.2 | Eb2:2.4 r:.6 |', takt: 25, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.4, lage: 0.12, locker: 0.02)
    ..spiele(brot, takt: 17, um: -12, v: 0.56)
    ..spiele('Ab3:2.8 r:.2 | G3:2.8 r:.2 | C4:2 Ab3:1 | G3:2.8 r:.2 | Ab3:2.8 r:.2 | F3:1 Bb3:1 D4:1 | G3:2 Bb3:1 | Eb3:2.4 r:.6 |', takt: 25, v: 0.44);
  p.stimme('harmonium', klang: harmonium, pegel: -29, hall: 0.3, lage: 0.25, locker: 0.02)
    ..begleite(zwei, const ['0:2.9'], takt: 9, v: 0.3)
    ..begleite(eins, const ['0:2.9'], takt: 17, v: 0.34)
    ..begleite(zwei, const ['0:2.9'], takt: 25, v: 0.36);
  // Einer nach dem anderen: Jemand spült Gläser, ganz leise.
  p.stimme('glaeser', klang: glas, pegel: -34, hall: 0.4, lage: 0.42, locker: 0.02)
      .spiele('r:2 G5:1 | r:3 | r:3 | r:1.5 Bb5:.5 r:1 | r:3 | r:2 C6:1 | r:3 | r:3 |', takt: 1, v: 0.34);
  return p;
}

/// Schlosskeller „Rosa wie Zuckerguss“ in C-Dur: Viertel nach sieben. Die vier Töne aller Akten stehen hier zum ersten Mal in
/// Dur, und eine Torte, die niemand angeschnitten hat, hat plötzlich Zeit.
Partitur zuckerguss() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 32, raum: Raum.saal, samen: 1103, glanz: 1);
  const akk = 'E3+G3+B3 E3+G3+C4 F3+A3+C4 F3+G3+B3 E3+A3+C4 F3+A3+D4 F3+A3+C4 F3+G3+D4';
  const tal = 'F3+A3+E4 E3+G3+D4 D3+F3+C4 E3+G3+B3 F3+A3+E4 F#3+A3+C4 E3+G3+C4 F3+G3+B3';
  const licht = 'C5:.5 E5:.5 B5:2 G5:1 | E5:1.5 D5:.5 C5:1.6 r:.4 | A5:1 G5:.5 E5:.5 F5:1.5 A5:.5 | G5:3 r:1 | C5:.5 E5:.5 B5:1.5 A5:.5 G5:1 | F5:1 A5:1 D5:1.6 r:.4 | E5:1 F5:.5 A5:.5 C6:1.5 B5:.5 | D5:2.6 r:1.4 |';
  p.stimme('harfe', klang: harfe, pegel: -23, hall: 0.28, lage: -0.25, locker: 0.008)
    ..zerlege(akk, '01234321', v: 0.34)
    ..zerlege(akk, '01234321', takt: 9, v: 0.38)
    ..zerlege(tal, '0.1.2.1.', takt: 17, v: 0.34)
    ..zerlege(akk, '01234321', takt: 25, v: 0.42);
  p.stimme('bass', klang: kontrabass, pegel: -25, hall: 0.12, locker: 0.008)
    ..spiele('C3:1.8 r:2.2 | A2:1.8 r:2.2 | F2:1.8 r:2.2 | G2:1.8 r:2.2 | A2:1.8 r:2.2 | D3:1.8 r:2.2 | F2:1.8 r:2.2 | G2:1.8 r:2.2 |', takt: 9, v: 0.42)
    ..spiele('F2:1.8 r:2.2 | C3:1.8 r:2.2 | D3:1.8 r:2.2 | E3:1.8 r:2.2 | F2:1.8 r:2.2 | D3:1.8 r:2.2 | G2:1.8 r:2.2 | G2:1.8 r:2.2 |', takt: 17, v: 0.42)
    ..spiele('C3:1.8 r:.2 G2:1.6 r:.4 | A2:1.8 r:.2 E2:1.6 r:.4 | F2:1.8 r:.2 C3:1.6 r:.4 | G2:1.8 r:.2 D3:1.6 r:.4 | A2:1.8 r:.2 E3:1.6 r:.4 | D3:1.8 r:.2 A2:1.6 r:.4 | F2:1.8 r:.2 C3:1.6 r:.4 | G2:1.8 r:2.2 |', takt: 25, v: 0.48);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.32, lage: 0.14, locker: 0.012)
    ..spiele(licht, takt: 1, v: 0.44)
    ..spiele('r:4 | r:2 G5:.5 A5:.5 C6:1 | r:4 | r:1 B4:.5 D5:.5 G5:1.6 r:.4 | r:4 | r:2 A5:.5 F5:.5 D5:1 | r:4 | r:1 D5:.5 G5:.5 B5:1.6 r:.4 |', takt: 9, v: 0.36)
    ..spiele(licht, takt: 25, v: 0.42);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.36, lage: 0.25, locker: 0.014)
    ..spiele(licht, takt: 9, v: 0.48)
    ..spiele('A4:2 C5:1 E5:1 | G5:1.5 F5:.5 E5:1.6 r:.4 | F5:1 E5:1 D5:1 C5:1 | B4:2.6 r:1.4 | A4:2 C5:1 E5:1 | A5:1.5 G5:.5 F#5:1.6 r:.4 | G5:2 E5:1 C5:1 | D5:2.6 r:1.4 |', takt: 17, v: 0.5)
    ..spiele(licht, takt: 25, um: 12, v: 0.36);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.34, lage: -0.12, locker: 0.018)
    ..spiele('C4:3.6 r:.4 | C4:2 A3:1.6 r:.4 | A3:3.6 r:.4 | B3:3.6 r:.4 | C4:3.6 r:.4 | A3:3.6 r:.4 | A3:2 C4:1.6 r:.4 | B3:2.6 r:1.4 |', takt: 17, v: 0.4)
    ..spiele('G3:3.6 r:.4 | E3:3.6 r:.4 | F3:2 A3:1.6 r:.4 | D3:2 G3:1.6 r:.4 | E3:3.6 r:.4 | F3:3.6 r:.4 | A3:2 F3:1.6 r:.4 | G3:2.6 r:1.4 |', takt: 25, v: 0.44);
  p.stimme('spieluhr', klang: celesta, pegel: -27, hall: 0.4, lage: 0.35, locker: 0.006)
    ..spiele('r:3 G6:.5 E6:.5 | r:4 | r:3 C6:.5 A5:.5 | r:4 | r:3 B5:.5 E6:.5 | r:4 | r:3 A5:.5 C6:.5 | r:2 B5:.5 D6:.5 G6:1 |', takt: 1, v: 0.32)
    ..spiele('C6:.5 E6:.5 B6:1 r:2 | r:4 | r:2 A5:.5 C6:.5 F6:1 | r:4 | C6:.5 E6:.5 B6:1 r:2 | r:4 | r:2 A5:.5 C6:.5 E6:1 | r:2 B5:.5 D6:.5 G6:1 |', takt: 25, v: 0.34);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.36, lage: 0, locker: 0.02)
    ..begleite(tal, const ['0:3.9'], takt: 17, v: 0.36)
    ..begleite(akk, const ['0:3.9'], takt: 25, v: 0.38);
  return p;
}

/// Gewölbe „Zwanzig Decken“ in g-Dorisch: Der Strom ist weg, das Tor ist zu, und alle sitzen um einen Kamin, der so tut, als hätte
/// er immer schon gebrannt. Eine Weise, die man auch erzählen könnte.
Partitur zwanzigDecken() {
  final p = Partitur(tempo: 78, zaehler: 4, takte: 32, raum: Raum.gewoelbe, samen: 1111, glanz: 1.5);
  const akk = 'G3+Bb3+D4 F3+A3+C4 G3+C4+E4 G3+Bb3+D4 G3+Bb3+D4 F3+Bb3+D4 E3+G3+C4 F#3+A3+D4';
  const fern = 'F3+Bb3+D4 F3+A3+C4 G3+Bb3+Eb4 F3+A3+D4 G3+Bb3+D4 G3+C4+E4 F#3+A3+C4 F#3+A3+D4';
  const weise = 'G4:1.5 A4:.5 Bb4:1 G4:1 | C5:1.5 Bb4:.5 A4:1.6 r:.4 | G4:1 C5:1 E5:1.5 D5:.5 | D5:3 r:1 | G5:1.5 F5:.5 D5:1 Bb4:1 | D5:1.5 C5:.5 Bb4:1.6 r:.4 | E4:1 G4:1 C5:1 Bb4:1 | A4:2.6 r:1.4 |';
  const mitte = 'Bb4:1 D5:1 F5:1.5 Eb5:.5 | C5:2.6 r:1.4 | Eb5:1 D5:1 Bb4:1 G4:1 | A4:2.6 r:1.4 | Bb4:1 D5:1 G5:1.5 F5:.5 | E5:2 C5:1.6 r:.4 | A4:1 C5:1 Eb5:1 C5:1 | D5:2.6 r:1.4 |';
  p.stimme('harfe', klang: harfe, pegel: -23.5, hall: 0.26, lage: -0.25, locker: 0.012)
    ..zerlege(akk, '0.1.2.1.', v: 0.36)
    ..zerlege(akk, '0.123.1.', takt: 9, v: 0.36)
    ..zerlege(fern, '01232.1.', takt: 17, v: 0.34)
    ..zerlege(akk, '0.123.1.', takt: 25, v: 0.38);
  p.stimme('bordun', klang: bassStreicher, pegel: -27, hall: 0.24)
    ..spiele('G2:7.8 r:.2 | C3:7.8 r:.2 | G2:7.8 r:.2 | C3:3.8 r:.2 D3:3.8 r:.2 |', v: 0.34)
    ..spiele('G2:7.8 r:.2 | C3:7.8 r:.2 | G2:7.8 r:.2 | C3:3.8 r:.2 D3:3.8 r:.2 |', takt: 9, v: 0.38)
    ..spiele('Bb2:3.8 r:.2 | F2:3.8 r:.2 | Eb2:3.8 r:.2 | D3:3.8 r:.2 | G2:3.8 r:.2 | C3:3.8 r:.2 | D3:7.8 r:.2 |', takt: 17, v: 0.38)
    ..spiele('G2:7.8 r:.2 | C3:7.8 r:.2 | G2:7.8 r:.2 | C3:3.8 r:.2 D3:3.8 r:.2 |', takt: 25, v: 0.4);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.34, lage: 0.15, locker: 0.016)
    ..spiele(weise, v: 0.46)
    ..spiele('r:8 | r:2 G5:1 E5:1 | D5:3 r:1 | r:8 | r:2 E5:1 G5:1 | F#5:2.6 r:1.4 |', takt: 9, v: 0.34)
    ..spiele(weise, takt: 25, v: 0.44);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.28, lage: -0.12, locker: 0.014)
    ..spiele(weise, takt: 9, um: -12, v: 0.5)
    ..spiele('Bb3:4 | A3:4 | C4:4 | Bb3:3 r:1 | D4:4 | Bb3:4 | C4:4 | A3:2.6 r:1.4 |', takt: 25, v: 0.36);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.36, lage: 0.05, locker: 0.02).spiele(mitte, takt: 17, um: -12, v: 0.54);
  p.stimme('akkordeon', klang: akkordeon, pegel: -28, hall: 0.22, lage: 0.35, locker: 0.02)
    ..begleite(fern, const ['0:3.8'], takt: 17, v: 0.34)
    ..begleite(akk, const ['0:3.8'], takt: 25, v: 0.34);
  // Das Feuer hat dazu auch etwas zu sagen.
  p.stimme('zither', klang: zither, pegel: -28, hall: 0.3, lage: -0.4, locker: 0.014)
    ..spiele('r:3 D5:.5 G5:.5 | r:4 | r:3 E5:.5 C5:.5 | r:4 | r:3 Bb4:.5 D5:.5 | r:4 | r:3 G4:.5 C5:.5 | r:2 F#4:.5 A4:.5 D5:1 |', takt: 9, v: 0.34)
    ..spiele('r:3 D5:.5 G5:.5 | r:4 | r:3 E5:.5 C5:.5 | r:4 | r:3 Bb4:.5 D5:.5 | r:4 | r:3 G4:.5 C5:.5 | r:2 F#4:.5 A4:.5 D5:1 |', takt: 25, v: 0.36);
  return p;
}

/// Dieselbe Zeile von hinten nach vorn: Töne und Takte in umgekehrter Folge.
String _spiegel(String zeile) => zeile.trim().split(RegExp(r'\s+')).reversed.join(' ');

/// Gewölbe „Spiegelverkehrt“ in g-Moll: Nach zehn Minuten Schlaf steht das wichtigste Wort verkehrt herum auf der Wange. Jede Zeile
/// kommt darum einmal vorwärts und einmal rückwärts, und in der Mitte spielen beide zugleich.
Partitur spiegelverkehrt() {
  final p = Partitur(tempo: 96, zaehler: 3, takte: 48, raum: Raum.gewoelbe, samen: 1112, glanz: 1.5);
  const akk = 'G3+Bb3+D4 G3+C4+Eb4 F#3+A3+D4 G3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4 F#3+A3+C4 F#3+A3+D4';
  const satz = 'G4:1 Bb4:1 F#5:1 | Eb5:1 C5:.5 D5:.5 Eb5:1 | D5:1 C5:.5 A4:.5 F#4:1 | G4:1 A4:1 Bb4:1 | Eb5:1 D5:.5 Bb4:.5 G4:1 | C5:1 D5:1 Eb5:1 | A4:1 C5:.5 Eb5:.5 D5:1 | D5:1 A4:1 F#4:1 |';
  final satzRueck = '${_spiegel(satz.replaceAll('|', ''))} ', akkRueck = _spiegel(akk);
  const bass = 'G2:1 r:2 | C3:1 r:2 | D3:1 r:2 | G2:1 r:2 | Eb3:1 r:2 | C3:1 r:2 | A2:1 r:2 | D3:1 r:2 |';
  final bassRueck = [for (final t in bass.split('|').reversed) if (t.trim().isNotEmpty) '$t|'].join(' ');
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.12, locker: 0.008)
    ..spiele(bass, v: 0.46)
    ..spiele(bassRueck, takt: 9, v: 0.46)
    ..spiele(bass, takt: 25, v: 0.5)
    ..spiele(bassRueck, takt: 33, v: 0.5)
    ..spiele('G2:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 |', takt: 41, v: 0.36);
  p.stimme('zupfer', klang: pizzicato, pegel: -26, hall: 0.22, lage: -0.32, locker: 0.006)
    ..begleite(akk, const ['1:.4@.4 2:.4@.36'], v: 0.4)
    ..begleite(akkRueck, const ['1:.4@.4 2:.4@.36'], takt: 9, v: 0.4)
    ..begleite(akk, const ['1:.4@.44 2:.4@.4'], takt: 25, v: 0.44)
    ..begleite(akkRueck, const ['1:.4@.44 2:.4@.4'], takt: 33, v: 0.44);
  p.stimme('spieluhr', klang: celesta, pegel: -23.5, hall: 0.34, lage: 0.28, locker: 0.006)
    ..spiele(satz, v: 0.44)
    ..spiele(satzRueck, takt: 33, um: 12, v: 0.34);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.28, lage: -0.1, locker: 0.01)
    ..spiele(satzRueck, takt: 9, v: 0.48)
    ..spiele(satz, takt: 25, v: 0.5);
  // Die Mitte, von der aus man in beide Richtungen sehen kann.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.38, lage: 0.1, locker: 0.018)
    ..spiele('G3:3 | A3:3 | Bb3:3 | C4:3 | D4:3 | C4:3 | Bb3:3 | A3:2.6 r:.4 |', takt: 17, v: 0.48)
    ..spiele(satz, takt: 33, um: -12, v: 0.48)
    ..spiele('G3:3 | A3:3 | Bb3:3 | D4:3 | D4:3 | Bb3:3 | A3:3 | G3:2.6 r:.4 |', takt: 41, v: 0.4);
  p.stimme('fenster', klang: harfe, pegel: -25, hall: 0.34, lage: -0.2, locker: 0.01)
    ..zerlege('G3+Bb3+D4 F#3+A3+D4 G3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 F#3+A3+D4', '012321', takt: 17, um: 12, v: 0.34)
    ..zerlege('G3+Bb3+D4 F#3+A3+D4 G3+Bb3+D4 G3+Bb3+D4 G3+Bb3+D4 G3+Bb3+D4 F#3+A3+D4 G3+Bb3+D4', '210123', takt: 41, um: 12, v: 0.3);
  p.stimme('uhr', klang: uhrtick, pegel: -35, hall: 0.2, lage: 0.4, locker: 0)
    ..muster('5.4.4.', takt: 17, anzahl: 8)
    ..muster('5.4.4.', takt: 41, anzahl: 8);
  return p;
}

/// Gewölbe „Sieben Spuren“ in g-Moll und G-Dur, sieben Schläge im Takt: Im Hof liegt Schnee, und eine der Spuren gehört einem
/// Fuchs. Der hat keine Eile und kommt in der Klarinette dreimal vorbei.
Partitur siebenSpuren() {
  final p = Partitur(tempo: 132, zaehler: 7, takte: 28, raum: Raum.saal, samen: 1113, glanz: 1.5);
  const akk = 'G3+Bb3+D4 F3+A3+D4 Eb3+G3+C4 F#3+A3+D4 G3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4 F#3+A3+D4';
  const hell = 'G3+B3+D4 G3+B3+E4 G3+C4+E4 F#3+A3+D4';
  // Vier Schritte und drei: So geht, wer im Schnee nicht einsinken will.
  const schritte = 'G2:.8 r:1.2 D3:.8 r:1.2 G2:.8 r:.2 Bb2:.8 r:1.2 | D2:.8 r:1.2 A2:.8 r:1.2 D3:.8 r:.2 A2:.8 r:1.2 | C3:.8 r:1.2 G2:.8 r:1.2 Eb3:.8 r:.2 C3:.8 r:1.2 | D3:.8 r:1.2 A2:.8 r:1.2 F#2:.8 r:.2 A2:.8 r:1.2 | '
      'G2:.8 r:1.2 D3:.8 r:1.2 G2:.8 r:.2 Bb2:.8 r:1.2 | Eb3:.8 r:1.2 Bb2:.8 r:1.2 G2:.8 r:.2 Bb2:.8 r:1.2 | C3:.8 r:1.2 G2:.8 r:1.2 Eb3:.8 r:.2 C3:.8 r:1.2 | D3:.8 r:1.2 A2:.8 r:1.2 F#2:.8 r:.2 D3:.8 r:1.2 |';
  const lied = 'D5:3 Bb4:1 G4:2.6 r:.4 | A4:3 F4:1 D4:2.6 r:.4 | G4:2 C5:2 Eb5:2 D5:1 | D5:4 A4:2.4 r:.6 | G5:3 F5:1 D5:2.6 r:.4 | Bb4:2 Eb5:2 G5:2 F5:1 | Eb5:2 D5:1 C5:1 G4:2.6 r:.4 | A4:4 D5:2.4 r:.6 |';
  const fuchs = 'r:2 G5:.5 A5:.5 Bb5:.5 A5:.5 G5:.8 r:.2 D5:.8 r:1.2 |';
  p.stimme('schritte', klang: pizzicato, pegel: -22.5, hall: 0.18, lage: -0.15, locker: 0.006)
    ..spiele(schritte, v: 0.44)
    ..spiele(schritte, takt: 9, v: 0.48)
    ..spiele('G2:.8 r:1.2 D3:.8 r:1.2 B2:.8 r:.2 D3:.8 r:1.2 | E3:.8 r:1.2 B2:.8 r:1.2 G2:.8 r:.2 B2:.8 r:1.2 | C3:.8 r:1.2 G2:.8 r:1.2 E3:.8 r:.2 C3:.8 r:1.2 | D3:.8 r:1.2 A2:.8 r:1.2 F#2:.8 r:.2 A2:.8 r:1.2 |', takt: 17, v: 0.46)
    ..spiele(schritte, takt: 21, v: 0.5);
  p.stimme('eis', klang: celesta, pegel: -25.5, hall: 0.38, lage: 0.32, locker: 0.008)
    ..zerlege(akk, '0.12.1.2.10.1.', um: 24, v: 0.28)
    ..zerlege(akk, '0.12.1.2.10.1.', takt: 9, um: 24, v: 0.26)
    ..zerlege(hell, '0123212.0121.1', takt: 17, um: 24, v: 0.3)
    ..zerlege(akk, '0.12.1.2.10.1.', takt: 21, um: 24, v: 0.28);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.34, lage: 0.1, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.46)
    ..spiele('B4:2 D5:2 G5:3 | E5:3 D5:1 B4:2.6 r:.4 | C5:2 E5:2 G5:2 E5:1 | F#5:4 D5:2.4 r:.6 |', takt: 17, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.36, lage: -0.2, locker: 0.016)
    ..spiele('D4:7 | D4:4 A3:3 | C4:7 | A3:6.4 r:.6 | Bb3:7 | Bb3:4 Eb4:3 | C4:7 | A3:6.4 r:.6 |', takt: 9, v: 0.36)
    ..spiele(lied, takt: 21, um: -12, v: 0.52);
  p.stimme('fuchs', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.3, lage: 0.4, locker: 0.006)
    ..spiele(fuchs, takt: 4, v: 0.44)
    ..spiele(fuchs, takt: 12, um: -5, v: 0.42)
    ..spiele(fuchs, takt: 24, v: 0.46);
  p.stimme('flocken', klang: schellen, pegel: -36, hall: 0.3, lage: -0.4, locker: 0.004)
    .muster('4...3...4.3...', takt: 17, anzahl: 12);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -29, hall: 0.4, lage: 0, locker: 0.02)
    ..begleite(hell, const ['0:6.8'], takt: 17, v: 0.34)
    ..begleite(akk, const ['0:6.8'], takt: 21, v: 0.36);
  return p;
}
