import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Juni auf der Burg. Die Weise ist das Steigerlied, „Glück auf, der Steiger
// kommt“, ein Volkslied aus dem Erzgebirge (gedruckt um 1700, die Melodie bei
// Erk und Böhme nach 1740). Nachts geht sie in Moll und auf Zehenspitzen, am
// Samstag um zwölf in Dur und mit Tuba. Sätze und alles andere sind für dieses
// Spiel geschrieben.

/// Die Weise, wie man sie singt. In Moll ist sie dieselbe, nur ohne Tageslicht.
const _steiger = 'D4:2 C#4:1 E4:1 | D4:3 r:1 | F#4:2 E4:1 G4:1 | F#4:2 r:1 D4:.5 E4:.5 | F#4:1 F#4:1 F#4:1 E4:.5 F#4:.5 | G4:1 E4:.75 E4:.25 E4:1 E4:.5 F#4:.5 | '
    'G4:1 B4:1 B4:1 A4:.5 G4:.5 | A4:1 F#4:.75 F#4:.25 F#4:1 E4:1 | D4:2 E4:2 | F#4:1 B4:1 A4:1 G4:1 | F#4:2 E4:2 | D4:3 r:1 |';

/// „Geleucht“, d-Moll: Ein Brett mit acht Haken. In jeder Runde brennen ein paar
/// Lampen mehr. Sieben sind bald da. Auf die achte wartet das Stück bis zuletzt,
/// und erst dann wird es hell.
Partitur geleucht() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 43, raum: Raum.gewoelbe, samen: 1814, glanz: 0.5);
  const moll = 'A3+D4+F4/A3+C#4+E4 A3+D4+F4 A3+D4+F4/A3+C#4+G4 A3+D4+F4 A3+D4+F4 A3+C#4+G4 Bb3+D4+G4 A3+C#4+E4';
  const dur = 'A3+D4+F#4/A3+C#4+E4 A3+D4+F#4 A3+D4+F#4/A3+C#4+G4 A3+D4+F#4 A3+D4+F#4 A3+C#4+G4 B3+D4+G4 A3+D4+F#4';
  const mitte = 'Bb3+D4+F4 A3+C4+F4 G3+Bb3+D4 A3+C4+E4 Bb3+D4+F4 G3+C4+E4 A3+C4+F4 A3+C#4+E4';
  const weise = 'D3:2 C#3:1 E3:1 | D3:3 r:1 | F3:2 E3:1 G3:1 | F3:3 r:1 | F3:1 F3:1 F3:1 E3:.5 F3:.5 | G3:1 E3:1 E3:1 E3:.5 F3:.5 | G3:1 Bb3:1 Bb3:1 A3:.5 G3:.5 | A3:3 r:1 |';
  const hell = 'D4:2 C#4:1 E4:1 | D4:3 r:1 | F#4:2 E4:1 G4:1 | F#4:3 r:1 | F#4:1 F#4:1 F#4:1 E4:.5 F#4:.5 | G4:1 E4:1 E4:1 E4:.5 F#4:.5 | G4:1 B4:1 A4:1 E4:1 | F#4:3 r:1 |';
  const bass = 'D2:2 A1:2 | D2:4 | D2:2 A1:2 | D2:4 | D2:4 | A1:4 | G1:4 | A1:4 |';
  // Die Lampen: je Takt höchstens eine, und jede bekommt ihren festen Platz auf dem Brett.
  const haken = ['A5', 'D5', 'E5', 'F5', 'A5', 'G5', 'Bb5', 'D6'];
  void brett(int takt, int brennen, {bool tag = false}) {
    for (var k = 0; k < brennen; k++) {
      final ton = tag ? const ['A5', 'D5', 'E5', 'F#5', 'A5', 'G5', 'B5', 'D6'][k] : haken[k];
      p.stimme('lampe_$takt$k', klang: k.isEven ? glas : celesta, pegel: k == 7 ? -23 : -27, hall: 0.5, lage: -0.7 + 0.2 * k, locker: 0.02).spiele('r:2 $ton:2 |', takt: takt + k, v: 0.42);
    }
  }

  brett(1, 2);
  brett(9, 4);
  brett(17, 6);
  brett(25, 7);
  brett(33, 8, tag: true);
  p.stimme('klavier', klang: filzklavier, pegel: -21.5, hall: 0.34, lage: 0.1, locker: 0.014)
    ..begleite(moll, const ['0:1.8@.34 2:1.8@.28'], takt: 1, v: 0.32)
    ..begleite(moll, const ['0:1.8@.32 2:1.8@.26'], takt: 9, v: 0.32)
    ..zerlege('Bb2+F3+Bb3+D4 F2+C3+A3+C4 G2+D3+Bb3+D4 A2+E3+A3+C4 Bb2+F3+Bb3+D4 C3+G3+C4+E4 F2+C3+A3+C4 A2+E3+A3+C#4', '01232321', takt: 17, v: 0.32)
    ..begleite(dur, const ['0:1.8@.36 2:1.8@.3'], takt: 33, v: 0.36)
    ..spiele('D3+A3+F#4:4 | D3:4 | r:4 |', takt: 41, v: 0.3);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.24, lage: -0.05, locker: 0.01)
    ..spiele(bass, takt: 1, v: 0.44)
    ..spiele(bass, takt: 9, v: 0.48)
    ..spiele('Bb1:4 | F2:4 | G1:4 | A1:4 | Bb1:4 | C2:4 | F2:4 | A1:4 |', takt: 17, v: 0.46)
    ..spiele(bass, takt: 25, v: 0.52)
    ..spiele('D2:2 A1:2 | D2:4 | D2:2 A1:2 | D2:4 | D2:4 | A1:4 | G1:2 A1:2 | D2:4 |', takt: 33, v: 0.5);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.36, lage: -0.3, locker: 0.02)
    ..spiele(weise, takt: 9, v: 0.5)
    ..spiele(weise, takt: 25, v: 0.56)
    ..spiele('A3:2 A3:2 | F#3:3 r:1 | A3:2 A3:2 | A3:3 r:1 | D3:4 | E3:4 | G3:2 C#3:2 | D3:3 r:1 |', takt: 33, v: 0.42);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -22, hall: 0.44, lage: 0.35, locker: 0.016)
    ..spiele('D5:2 F5:1 E5:1 | C5:3 r:1 | Bb4:2 D5:1 C5:1 | A4:3 r:1 | D5:1 F5:1 G5:1 F5:1 | E5:2 C5:2 | A4:2 C5:1 D5:1 | C#5:3 r:1 |', takt: 17, v: 0.46)
    ..spiele(hell, takt: 33, v: 0.52, um: 12);
  p.stimme('geige', linie: LinienArt.geige, pegel: -24, hall: 0.44, lage: 0.2, locker: 0.018)
    .spiele('F4:2 E4:2 | D4:3 r:1 | A4:2 G4:2 | A4:3 r:1 | D5:2 A4:2 | C#5:3 r:1 | D5:2 Bb4:2 | E4:3 r:1 |', takt: 25, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -25.5, hall: 0.44, lage: 0)
    ..begleite(mitte, const ['0:3.9@.32'], takt: 17, v: 0.34)
    ..begleite(moll, const ['0:1.9@.34 2:1.9@.32'], takt: 25, v: 0.36)
    ..begleite(dur, const ['0:1.9@.38 2:1.9@.36'], takt: 33, v: 0.4)
    ..spiele('D3+A3+D4+F#4:4 | D3+A3+D4:4 | r:4 |', takt: 41, v: 0.3);
  // Dreimal, irgendwo im Fels. Nach der letzten Runde kommt Antwort.
  p.stimme('fels', klang: trommelDum, pegel: -27, hall: 0.6, lage: -0.6, locker: 0.012, kette: [() => Filter.tief(520)])
    ..spiele('r:1 D2:.75 D2:.75 D2:.75 r:.75 |', takt: 8, v: 0.5)
    ..spiele('r:1 D2:.75 D2:.75 D2:.75 r:.75 |', takt: 24, v: 0.5)
    ..spiele('r:1 D2:.75 D2:.75 D2:.75 r:.75 |', takt: 41, v: 0.46);
  p.stimme('antwort', klang: trommelDum, pegel: -29, hall: 0.7, lage: 0.7, locker: 0.012, kette: [() => Filter.tief(420)])
    .spiele('r:1 D2:.75 D2:.75 D2:.75 r:.75 |', takt: 42, v: 0.44);
  return p;
}

/// „Dreimal heißt: Ich bin da“: Links klopft jemand mit einem Fagott, rechts eine
/// mit einer Flöte. Dazwischen sind zwei Meter Fels und dreißig Jahre. Erst redet
/// nur einer, dann reden beide auf einmal, und dann keiner.
Partitur dreimal() {
  final p = Partitur(tempo: 88, zaehler: 4, takte: 46, raum: Raum.gewoelbe, samen: 1932, glanz: 0.4);
  const schlag = 'D2:1 D2:1 D2:1 r:1 |';
  final links = p.stimme('links', klang: trommelTek, pegel: -25, hall: 0.4, lage: -0.75, locker: 0.012, kette: [() => Filter.tief(1100)]);
  final rechts = p.stimme('rechts', klang: trommelTek, pegel: -26.5, hall: 0.55, lage: 0.75, locker: 0.012, kette: [() => Filter.tief(850)]);
  for (final t in const [1, 3, 5, 7, 9, 11, 13, 15, 19, 21, 23, 25, 27, 35, 37, 39, 41, 43]) {
    links.spiele(schlag, takt: t, v: 0.5);
  }
  for (final t in const [10, 12, 14, 16, 19, 21, 23, 25, 27, 36, 38, 40, 42, 44]) {
    rechts.spiele(schlag, takt: t, v: 0.46);
  }
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.36, lage: -0.4, locker: 0.016)
    ..spiele('D3:1 F3:1 A3:1 r:1 | r:4 | C3:1 F3:1 A3:1 r:1 | r:4 | Bb2:1 D3:1 G3:1 r:1 | r:4 | A2:1 C#3:1 E3:1 r:1 | r:4 |', takt: 1, v: 0.48)
    ..spiele('D3:1 F3:1 A3:1 r:1 | r:4 | C3:1 F3:1 A3:1 r:1 | r:4 | Bb2:1 D3:1 G3:1 r:1 | r:4 | A2:1 C#3:1 E3:1 r:1 | r:4 |', takt: 9, v: 0.52)
    // Auf einmal.
    ..spiele('D3:1 F3:1 A3:1 G3:1 | F3:2 E3:1 D3:1 | C3:1 E3:1 G3:1 F3:1 | A3:3 r:1 | Bb2:1 D3:1 F3:1 G3:1 | F3:2 D3:2 | G3:1 F3:1 E3:1 D3:1 | C#3:3 r:1 | A2:1 C#3:1 E3:1 G3:1 | F3:1 E3:1 D3:2 |', takt: 19, v: 0.54)
    ..spiele('D3:1 F#3:1 A3:1 r:1 | r:4 | D3:1 G3:1 B3:1 r:1 | r:4 | C#3:1 E3:1 A3:1 r:1 | r:4 | D3:1 F#3:1 A3:1 r:1 | r:4 |', takt: 35, v: 0.54);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.44, lage: 0.45, locker: 0.016)
    ..spiele('r:4 | A4:1 D5:1 F5:1 r:1 | r:4 | A4:1 C5:1 F5:1 r:1 | r:4 | G4:1 Bb4:1 D5:1 r:1 | r:4 | E4:1 A4:1 C#5:1 r:1 |', takt: 9, v: 0.48)
    ..spiele('A4:1 D5:1 F5:1 E5:1 | D5:1 C5:1 A4:2 | G4:1 C5:1 E5:1 D5:1 | C5:3 r:1 | F4:1 Bb4:1 D5:1 E5:1 | D5:1 A4:1 F4:2 | Bb4:1 A4:1 G4:1 F4:1 | E4:3 r:1 | E4:1 A4:1 C#5:1 E5:1 | D5:3 r:1 |', takt: 19, v: 0.52)
    ..spiele('r:4 | A4:1 D5:1 F#5:1 r:1 | r:4 | B4:1 D5:1 G5:1 r:1 | r:4 | A4:1 C#5:1 E5:1 r:1 | r:4 | F#4:1 A4:1 D5:1 r:1 |', takt: 35, v: 0.52);
  // Der Bach geht immer weiter. Er hat dafür keine Pausen.
  p.stimme('bach', klang: harfe, pegel: -26, hall: 0.4, lage: 0.05, locker: 0.012)
    ..zerlege('D3+A3+D4 C3+A3+C4 Bb2+G3+D4 A2+E3+C#4', '0121', takt: 9, v: 0.26)
    ..zerlege('D3+A3+D4 C3+A3+C4 Bb2+G3+D4 A2+E3+C#4', '0121', takt: 13, v: 0.28)
    ..zerlege('D3+A3+F4 D3+A3+F4 C3+G3+E4 F2+C3+A3 Bb2+F3+D4 D3+A3+F4 G2+D3+Bb3 A2+E3+C#4 A2+E3+G3 D3+A3+D4', '01210121', takt: 19, v: 0.3)
    ..zerlege('D3+A3+F#4 D3+A3+F#4 G2+D3+B3 G2+D3+B3 A2+E3+C#4 A2+E3+C#4 D3+A3+F#4 D3+A3+F#4', '01210121', takt: 35, v: 0.34);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.46, lage: 0)
    ..begleite('A3+D4+F4 A3+D4+F4 G3+C4+E4 A3+C4+F4 Bb3+D4+F4 A3+D4+F4 G3+Bb3+D4 A3+C#4+E4 A3+C#4+E4 A3+D4+F4', const ['0:3.9@.32'], takt: 19, v: 0.34)
    ..begleite('A3+D4+F#4 A3+D4+F#4 B3+D4+G4 B3+D4+G4 A3+C#4+E4 A3+C#4+E4 A3+D4+F#4 A3+D4+F#4', const ['0:3.9@.38'], takt: 35, v: 0.4)
    ..spiele('D3+A3+D4+F#4:4 | r:4 |', takt: 43, v: 0.3);
  p.stimme('bass', klang: pizzicato, pegel: -22.5, hall: 0.24, lage: -0.05, locker: 0.01)
    ..spiele('D2:4 | D2:4 | C2:4 | F1:4 | Bb1:4 | D2:4 | G1:4 | A1:4 | A1:4 | D2:4 |', takt: 19, v: 0.46)
    // Lange hört man nur das Wasser.
    ..spiele('D2:4 | r:4 | G1:4 | r:4 | A1:4 | r:4 | D2:4 | r:4 |', takt: 35, v: 0.5);
  p.stimme('wasser', klang: harfe, pegel: -29, hall: 0.6, lage: 0.2, locker: 0.05)
    .spiele('r:1 A4:1 r:2 | r:3 D5:1 | r:4 | r:2 F#4:2 | r:4 |', takt: 30, v: 0.3);
  return p;
}

/// „Glück auf“, D-Dur: Stiefel übt das Steigerlied allein auf der Tuba. Dann
/// setzen sich die anderen dazu. Zum Schluss steht der ganze Hof, und ganz unten
/// sagt einer noch „Hm“.
Partitur glueckAuf() {
  final p = Partitur(tempo: 102, zaehler: 4, takte: 53, raum: Raum.saal, samen: 1740, glanz: 0.8);
  const akk = 'A3+D4+F#4/A3+C#4+G4 A3+D4+F#4 A3+D4+F#4/A3+C#4+G4 A3+D4+F#4 A3+D4+F#4 A3+C#4+G4 B3+E4+G4/A3+C#4+G4 A3+D4+F#4/A#3+C#4+F#4 B3+D4+F#4/A3+C#4+E4 A3+D4+F#4/B3+D4+G4 A3+D4+F#4/A3+C#4+G4 A3+D4+F#4';
  const bass = 'D2:2 A1:2 | D2:3 r:1 | D2:2 A1:2 | D2:2 A1:1 D2:1 | D2:1 A1:1 D2:1 A1:1 | A1:1 E2:1 A1:1 C#2:1 | E2:1 B1:1 A1:1 C#2:1 | D2:1 A1:1 F#2:1 F#2:1 | B1:2 A1:2 | D2:2 G1:2 | A1:2 A1:2 | D2:3 r:1 |';
  const zweite = 'A3:2 A3:1 C#4:1 | A3:3 r:1 | D4:2 C#4:1 E4:1 | D4:2 r:1 A3:.5 C#4:.5 | D4:1 D4:1 D4:1 C#4:.5 D4:.5 | E4:1 C#4:.75 C#4:.25 C#4:1 C#4:.5 D4:.5 | '
      'E4:1 G4:1 G4:1 F#4:.5 E4:.5 | F#4:1 D4:.75 D4:.25 D4:1 C#4:1 | B3:2 C#4:2 | D4:1 G4:1 F#4:1 E4:1 | D4:2 C#4:2 | A3:3 r:1 |';
  const oben = 'F#5:2 E5:2 | A5:3 r:1 | A5:2 G5:2 | A5:3 r:1 | A5:2 F#5:2 | E5:2 G5:2 | B5:2 A5:1 G5:1 | F#5:2 A#5:2 | B5:2 A5:2 | F#5:1 G5:1 A5:1 B5:1 | A5:2 G5:2 | F#5:3 r:1 |';
  // Zwei Takte Luft holen, dann er allein. Er spielt es, wie er redet: gemütlich.
  p.stimme('tuba', klang: blech, pegel: -20, hall: 0.26, lage: -0.3, locker: 0.016)
    ..spiele('D2:1 r:1 A1:1 r:1 | D2:1 r:3 |', takt: 1, v: 0.4)
    ..spiele(_steiger, takt: 3, v: 0.54, um: -24)
    ..spiele(bass, takt: 15, v: 0.56)
    ..spiele('G1:2 D2:2 | D2:2 A1:2 | E2:2 B1:2 | A1:2 E2:2 | G1:2 D2:2 | F#1:2 B1:2 | E2:2 A1:2 | D2:1 C#2:1 B1:1 A1:1 |', takt: 27, v: 0.42)
    ..spiele(bass, takt: 35, v: 0.64)
    ..spiele('D2:1 A1:1 D2:1 A1:1 | D2:1 F#2:1 A2:2 | D2:3 r:1 | r:4 | r:2 A1:.75 D2:1.25 | r:4 | r:4 |', takt: 47, v: 0.5);
  p.stimme('horn', klang: blech, pegel: -20.5, hall: 0.34, lage: -0.1, locker: 0.012)
    ..spiele(_steiger, takt: 15, v: 0.54)
    ..spiele(_steiger, takt: 35, v: 0.64)
    ..spiele('A3:1 r:1 A3:1 r:1 | F#4:1 A4:1 D5:2 | F#4:3 r:1 |', takt: 47, v: 0.5);
  p.stimme('tenorhorn', klang: blech, pegel: -23, hall: 0.34, lage: 0.35, locker: 0.014)
    ..spiele(zweite, takt: 15, v: 0.48)
    ..spiele(zweite, takt: 35, v: 0.56)
    ..spiele('F#3:1 r:1 F#3:1 r:1 | D4:1 F#4:1 A4:2 | D4:3 r:1 |', takt: 47, v: 0.44);
  // Unten im Dorf sitzen fünf vor fünf Radios.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.3, lage: 0.15, locker: 0.012)
    ..spiele('B4:2 D5:1 G5:1 | F#5:2 D5:2 | G5:1 F#5:1 E5:1 B4:1 | C#5:3 r:1 | D5:2 G5:1 B5:1 | A5:1 F#5:1 D5:2 | E5:1 G5:1 F#5:1 E5:1 | D5:3 r:1 |', takt: 27, v: 0.54)
    ..spiele(zweite, takt: 35, v: 0.44, um: 12);
  p.stimme('akkordeon', klang: akkordeon, pegel: -25.5, hall: 0.28, lage: 0.45, locker: 0.01)
    ..begleite('B3+D4+G4 A3+D4+F#4 B3+E4+G4 A3+C#4+E4 B3+D4+G4 A3+D4+F#4/B3+D4+F#4 B3+E4+G4/A3+C#4+G4 A3+D4+F#4', const ['0:.9@.34 1:.45 2:.9@.32 3:.45'], takt: 27, v: 0.36)
    ..begleite(akk, const ['1:.45 3:.45'], takt: 35, v: 0.4);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -23, hall: 0.36, lage: 0.4, locker: 0.014)
    .spiele(oben, takt: 35, v: 0.5);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.4, lage: 0)
    ..begleite(akk, const ['0:1.9@.34 2:1.9@.32'], takt: 15, v: 0.32)
    ..begleite(akk, const ['0:1.9@.42 2:1.9@.4'], takt: 35, v: 0.42)
    ..spiele('D3+A3+D4+F#4:4 | D3+A3+D4+F#4:4 | D3+A3+F#4:3 r:1 |', takt: 47, v: 0.4);
  p.stimme('glocken', klang: glockeRohr, pegel: -28, hall: 0.5, lage: -0.5, locker: 0.01)
    ..spiele('D5:4 | r:4 | r:4 | A4:4 | r:4 | r:4 | r:4 | D5:4 | r:4 | r:4 | A4:4 | D5:4 |', takt: 35, v: 0.42)
    ..spiele('r:4 | r:4 | D5:4 |', takt: 47, v: 0.36);
  p.stimme('trommel', klang: grossetrommel, pegel: -26, hall: 0.24, lage: 0, locker: 0.005)
    ..muster('5...4...', takt: 15, anzahl: 12)
    ..muster('6...5...', takt: 35, anzahl: 13);
  p.stimme('besen', klang: besenTipp, pegel: -29.5, hall: 0.16, lage: 0.25, locker: 0.005)
    ..muster('..4..34.', takt: 15, anzahl: 12)
    ..muster('..3...3.', takt: 27, anzahl: 8)
    ..muster('..5.345.', takt: 35, anzahl: 13);
  return p;
}
