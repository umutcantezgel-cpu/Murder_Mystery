import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Kurze Einsätze ohne Schleife, alle in D. Die App stimmt sie auf die Tonart
// der laufenden Musik um.

Partitur _stich(double tempo, int takte, double nachklang, int samen, {Raum Function() raum = Raum.saal}) =>
    Partitur(tempo: tempo, zaehler: 4, takte: takte, raum: raum, ring: false, nachklang: nachklang, samen: samen);

/// Der Abend beginnt: das Motiv, solo, über einem dunklen Akkord.
Partitur stichAuftakt() {
  final p = _stich(66, 2, 3.2, 81);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08).spiele('D2:4 | D1:4 |', v: 0.75);
  p.stimme('epiano', klang: epiano, pegel: -25, hall: 0.3, lage: -0.2, nach: (b) => b.tremolo(4.4, 0.3)).spiele('F3+A3+C#4+E4:4 | F3+A3+B3+E4:4 |', v: 0.5);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -21, hall: 0.5, lage: 0.1, kette: [() => Filter.hoch(190), () => Filter.hochRegal(6000, -4)]).spiele('r:.5 D4:.5 F4:.5 C#5:2.5@.75 | A4:2.6 r:1.4 |', v: 0.6);
  p.stimme('besen', klang: besenKreis, pegel: -33, hall: 0.15).muster('6.5.', dauer: 1.9);
  p.stimme('becken', klang: ride, pegel: -36, hall: 0.3, lage: 0.3).muster('5...|5...', takteJeMuster: 2, anzahl: 2);
  return p;
}

/// Eine neue Runde: Die Standuhr schlägt dreimal.
Partitur stichRunde() {
  final p = _stich(76, 1, 4.6, 82, raum: Raum.gewoelbe);
  p.stimme('glocke', klang: glockeRohr, pegel: -22, hall: 0.4, lage: 0.1).spiele('D4:1.3 D4:1.3 D4:1.4 |', v: 0.7);
  p.stimme('werk', klang: uhrtick, pegel: -30, hall: 0.3, lage: 0.2, locker: 0).muster('7.5.6.5.');
  p.stimme('schatten', klang: bassStreicher, pegel: -28, hall: 0.3).spiele('D2:4 |', v: 0.5);
  p.stimme('pizz', klang: pizzicato, pegel: -28, hall: 0.3).spiele('r:2.6 A3+D4:1.4 |', v: 0.5);
  return p;
}

/// Ein Fund: das Motiv als Lichtblitz.
Partitur stichFund() {
  final p = _stich(150, 1, 2.6, 83);
  p.stimme('celesta', klang: celesta, pegel: -21, hall: 0.4, lage: 0.2, locker: 0.002).spiele('D5:.5 F5:.5 C#6:.75@.8 A5:2.25 |', v: 0.6);
  p.stimme('vibraphon', klang: vibraphon, pegel: -24, hall: 0.4, lage: -0.2, nach: (b) => b.tremolo(5.5, 0.35)).spiele('r:1.75 A4+E5:2.25 |', v: 0.5);
  p.stimme('pizz', klang: pizzicato, pegel: -25, hall: 0.2).spiele('D3:1.75 A2:2.25 |', v: 0.6);
  return p;
}

/// Enthüllung: ein Schlag, unter dem der Boden nachgibt.
Partitur stichEnthuellung() {
  final p = _stich(80, 1, 4.2, 84, raum: Raum.gewoelbe);
  p.stimme('klavier', klang: pedalklavier, pegel: -20, hall: 0.3).spiele('D1+D2+A2:4 |', v: 0.9);
  p.stimme('pauke', klang: pauke, pegel: -22, hall: 0.3).spiele('D2:4 |', v: 0.9);
  p.stimme('tamtam', klang: tamtam, pegel: -28, hall: 0.3).spiele('A4:4 |', v: 0.8);
  p.stimme('zitter', klang: zitterstreicher, pegel: -23, hall: 0.4, lage: -0.1).spiele('D4+F4+Ab4+C#5:4 |', v: 0.6);
  p.stimme('blech', klang: streicher, pegel: -26, hall: 0.3, lage: 0.2).spiele('D3+Ab3:3 r:1 |', v: 0.8);
  return p;
}

/// Die Anklage steht im Raum: zwei harte Schläge.
Partitur stichAnklage() {
  final p = _stich(88, 1, 2.6, 85);
  p.stimme('klavier', klang: barklavier, pegel: -20, hall: 0.25).spiele('D2+D3:1 r:.5 C#2+C#3:2.5 |', v: 0.85);
  p.stimme('pauke', klang: pauke, pegel: -22, hall: 0.25).spiele('D2:1.5 A1:2.5 |', v: 0.85);
  p.stimme('hammer', klang: randschlag, pegel: -27, hall: 0.4).spiele('A4:1.5 A4:2.5 |', v: 0.9);
  p.stimme('zitter', klang: zitterstreicher, pegel: -25, hall: 0.35).spiele('r:1.5 E4+G4+Bb4+C#5:2.5 |', v: 0.6);
  return p;
}

/// Neue Karte: Harfe und Celesta, hell.
Partitur stichKarte() {
  final p = _stich(120, 1, 2.8, 86);
  p.stimme('harfe', klang: harfe, pegel: -22, hall: 0.35, lage: -0.15, locker: 0.002).spiele('D4:.25 E4:.25 F#4:.25 A4:.25 B4:.25 D5:.25 E5:.25 F#5:.25 A5:2 |', v: 0.6);
  p.stimme('celesta', klang: celesta, pegel: -22, hall: 0.4, lage: 0.2).spiele('r:2 F#5+A5+C#6:2 |', v: 0.6);
  p.stimme('bass', klang: kontrabass, pegel: -27, hall: 0.1).spiele('r:2 D2:2 |', v: 0.6);
  return p;
}

/// Ende „Meister“: Das Motiv geht in Dur auf.
Partitur endeMeister() {
  final p = _stich(84, 3, 4.5, 87, raum: Raum.gewoelbe);
  p.stimme('streicher', klang: streicher, pegel: -21, hall: 0.3, lage: -0.15).spiele('D4+A4:.5 F#4+D5:.5 C#5+F#5:1.5 A4+E5:1.5 | G4+B4+D5:2 A4+C#5+E5:2 | F#4+A4+D5+F#5:4 |', v: 0.72);
  p.stimme('melodie', klang: streicher, pegel: -22, hall: 0.35, lage: 0.2).spiele('D5:.5 F#5:.5 C#6:1.5 A5:1.5 | B5:1 D6:1 C#6:1 E6:1 | D6:4 |', v: 0.75);
  p.stimme('bass', klang: bassStreicher, pegel: -23, hall: 0.2).spiele('D2:2.5 F#2:1.5 | G2:2 A2:2 | D2:4 |', v: 0.7);
  p.stimme('pauke', klang: pauke, pegel: -23, hall: 0.3).spiele('D2:4 | r:2 A2:.5 A2:.5 A2:1 | D2:4 |', v: 0.85);
  p.stimme('glocke', klang: glockeRohr, pegel: -28, hall: 0.4, lage: 0.3).spiele('r:4 | r:4 | D5:4 |', v: 0.7);
  p.stimme('klavier', klang: barklavier, pegel: -24, hall: 0.25, lage: -0.1).spiele('D3+A3+D4:4 | G2+D3+B3:2 A2+E3+C#4:2 | D2+A2+F#3+A3+E4:4 |', v: 0.7);
  p.stimme('harfe', klang: harfe, pegel: -27, hall: 0.4, lage: 0.1).spiele('r:4 | r:2 A3:.25 C#4:.25 E4:.25 A4:.25 C#5:.25 E5:.25 A5:.25 C#6:.25 | D6:4 |', v: 0.55);
  final w = p.stimme('wirbel', klang: beckenwirbel, pegel: -33, hall: 0.25);
  w.spiele('r:4 | A4:4@.9 | r:4 |');
  return p;
}

/// Ende „Teilerfolg“: ein Lächeln mit Fragezeichen.
Partitur endeTeilerfolg() {
  final p = _stich(72, 2, 3.6, 88);
  p.stimme('klavier', klang: pedalklavier, pegel: -22, hall: 0.3, lage: -0.1).spiele('D3+A3+F4:2 G2+D3+Bb3+F4:2 | E2+B2+G3+D4:2 A2+E3+G3+D4:2 |', v: 0.55);
  p.stimme('vibraphon', klang: vibraphon, pegel: -21, hall: 0.4, lage: 0.2, nach: (b) => b.tremolo(5, 0.4)).spiele('D5:.5 F5:.5 C#6:1 Bb5:1 A5:1 | G5:1 F5:.5 E5:.5 D5:2 |', v: 0.6);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.4).spiele('A3+D4+F4:2 Bb3+D4+F4:2 | B3+D4+G4:2 A3+D4+G4:2 |', v: 0.5);
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.1).spiele('D2:2 G1:2 | E2:2 A1:2 |', v: 0.65);
  return p;
}

/// Ende „Justizirrtum“: Die Zelle fällt zu, die Trompete sinkt.
Partitur endeJustizirrtum() {
  final p = _stich(58, 2, 4, 89, raum: Raum.gewoelbe);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -21, hall: 0.5, lage: 0.1, kette: [() => Filter.hoch(190), () => Filter.hochRegal(6000, -5)]).spiele('D5:.5 C#5:.5 A4:1.5 F4:1.5 | E4:.75 Eb4:.75 D4:2.5 |', v: 0.6);
  p.stimme('streicher', klang: streicher, pegel: -23, hall: 0.35).spiele('D3+A3+F4:2 Bb2+F3+D4:2 | G2+Eb3+Bb3:1.5 D3+A3+F4:2.5 |', v: 0.5);
  p.stimme('klavier', klang: pedalklavier, pegel: -23, hall: 0.3).spiele('D2+D3:2 Bb1+Bb2:2 | Eb2+Eb3:1.5 D1+D2:2.5 |', v: 0.65);
  p.stimme('riegel', klang: gleisstoss, pegel: -27, hall: 0.6).spiele('r:4 | r:1.5 A4:2.5 |', v: 0.9);
  p.stimme('tamtam', klang: tamtam, pegel: -31, hall: 0.3).spiele('r:4 | r:1.5 A4:2.5 |', v: 0.7);
  return p;
}

/// Ende „Eskalation“: Alles bricht, dann nur noch der Herzschlag.
Partitur endeEskalation() {
  final p = _stich(100, 3, 3.6, 90, raum: Raum.gewoelbe);
  p.stimme('klavier', klang: barklavier, pegel: -20, hall: 0.3).spiele('D1+D2+Eb2:1 r:.5 C#2+D2+Ab2:2.5 | r:1 D1+D2+Eb2:3 | r:4 |', v: 0.95);
  p.stimme('streicher', klang: zitterstreicher, pegel: -21, hall: 0.35, lage: -0.1).spiele('D4+Eb4+Ab4+A4:4 | E4+F4+Bb4+B4+Eb5:3 r:1 | r:4 |', v: 0.8);
  p.stimme('chor', klang: chorAh, pegel: -24, hall: 0.5).spiele('D4+Ab4:4 | Eb4+A4+D5:3 r:1 | r:4 |', v: 0.8);
  p.stimme('pauke', klang: pauke, pegel: -21, hall: 0.3).spiele('D2:1 r:.5 Ab2:1 D2:.5 D2:.5 D2:.5 | D2:.5 D2:.5 D2:3 | r:4 |', v: 0.95);
  p.stimme('tamtam', klang: tamtam, pegel: -26, hall: 0.3).spiele('r:4 | r:1 A4:3 | r:4 |', v: 1);
  p.stimme('wirbel', klang: beckenwirbel, pegel: -29, hall: 0.3).spiele('A4:5@1 r:3 | r:4 |');
  p.stimme('herz', klang: herzschlag, pegel: -24, hall: 0.2).spiele('r:4 | r:3 A4:1 | r:1 A4:1.5@.55 A4:1.5@.35 |', v: 0.8);
  return p;
}
