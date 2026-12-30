import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import 'maskenball.dart';
import 'zartbitter.dart';

// Vierte Stücke der Akten und zwei weitere für die Detektei. In den langen
// Kapiteln wechseln sie sich mit den anderen Fassungen ab. Sie lassen viel
// Platz: für die Stimmen, für den Ort und zum Nachdenken.
//
// In beiden Stücken der Detektei steckt das Pausenzeichen der Tannenhöhe
// (C A F E, siehe `pausenzeichen` in szenen.dart). Es ist da, lange bevor
// jemand in der Geschichte danach fragt.

/// Detektei „Licht im zweiten Stock“ in F-Dur: Feierabend, der keiner ist. Die
/// Klarinette beginnt ihr Lied mit vier Tönen, die auch die Celesta kennt.
Partitur detekteiAbend() {
  final p = Partitur(tempo: 70, zaehler: 4, takte: 32, swing: 0.6, raum: Raum.saal, samen: 601, glanz: 0.5);
  const gangA = 'F2:1.5 F2:.5@.45 C2:1 E2:1 | D2:2 A1:1 C2:1 | G1:1.5 G1:.5@.45 D2:1 F2:1 | C2:2 G1:1 B1:1 | A1:2 E2:1 C2:1 | D2:2 A1:1 F#1:1 | G1:2 C2:1 E2:1 | F2:1 D2:1 C2:1 E2:1 |';
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.06, locker: 0.012)
    ..spiele(gangA, v: 0.64)
    ..spiele(gangA, takt: 9, v: 0.68)
    ..spiele('Bb1:2 F2:1 D2:1 | Bb1:2 Db2:1 G1:1 | A1:2 E2:1 C2:1 | D2:2 A1:1 F2:1 | G1:2 D2:1 Bb1:1 | A1:2 C#2:1 E2:1 | D2:1 C2:1 A1:1 F1:1 | C2:2 G1:1 C2:1 |', takt: 17, v: 0.68)
    ..spiele(gangA, takt: 25, v: 0.62);
  const akkA = 'A3+C4+E4+G4 F3+A3+C4+E4 F3+A3+Bb3+D4 E3+A3+Bb3+D4 G3+C4+E4 F#3+A3+C4+Eb4 F3+Bb3+D4/E3+Bb3+D4 A3+C4+E4/E3+Bb3+Db4';
  const rh = ['0:2.6@.44 3.5:.4@.3', '1:.9@.36 2.5:1.4@.44'];
  p.stimme('epiano', klang: epiano, pegel: -27, hall: 0.24, lage: -0.25, locker: 0.012, nach: (b) => b.tremolo(4.2, 0.26))
    ..begleite(akkA, rh)
    ..begleite(akkA, rh, takt: 9)
    ..begleite('F3+A3+C4+D4 F3+G3+Bb3+Db4 E3+G3+B3+C4 E3+A3+C4+F4 F3+A3+Bb3+D4 G3+Bb3+C#4+E4 F3+A3+C4+E4 F3+Bb3+D4/E3+Bb3+D4', const ['0:3.2@.42', '.5:1@.36 2:1.6@.42'], takt: 17)
    ..begleite(akkA, const ['0:3.4@.4'], takt: 25);
  const lied = 'r:1 C5:.5 A5:.5 F5:1 E5:1 | D5:1.5 C5:.5 A4:1.5 r:.5 | r:1 Bb4:.5 D5:.5 F5:1 A5:1 | G5:1.5 E5:.5 D5:1.5 r:.5 | '
      'r:1 C5:.5 E5:.5 G5:1 E5:1 | F#5:1 Eb5:.5 C5:.5 A4:1.5 r:.5 | Bb4:.5 D5:.5 F5:1 E5:.5 D5:.5 Bb4:1 | A4:2.5 r:1.5 |';
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.34, lage: 0.15, locker: 0.02)
    ..spiele(lied, takt: 9, v: 0.58, um: -12)
    ..spiele('r:1 C4:.5 A4:.5 F4:1 E4:1 | D4:2.5 r:1.5 | r:4 | r:1 E4:.5 G4:.5 Bb4:1 A4:1 | G4:2.5 r:1.5 | r:1 C4:.5 Eb4:.5 A4:1 F#4:1 | G4:1.5 F4:.5 E4:1 D4:1 | F4:3 r:1 |', takt: 25, v: 0.5);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25.5, hall: 0.34, lage: 0.3, locker: 0.014, nach: (b) => b.tremolo(5, 0.32))
    ..spiele('r:4 | r:2 E5:.5 G5:.5 C6:1 | r:4 | r:4 | r:4 | r:2 Eb5:.5 F#5:.5 A5:1 | r:4 | r:1 C5:.5 E5:.5 G5:1.5 r:.5 |', v: 0.4)
    ..spiele(
        'F5:1 D5:.5 F5:.5 A5:2 | G5:1 F5:.5 Db5:.5 Bb4:2 | E5:1 C5:.5 E5:.5 G5:1.5 r:.5 | F5:1 E5:.5 C5:.5 A4:2 | '
        'D5:1 F5:1 A5:1 D6:1 | C#6:1.5 Bb5:.5 G5:1 E5:1 | F5:1.5 E5:.5 C5:1 A4:1 | D5:2 E5:1 r:1 |',
        takt: 17,
        v: 0.52);
  // Das Pausenzeichen, so leise, dass man es für einen Zufall hält.
  final cel = p.stimme('celesta', klang: celesta, pegel: -31, hall: 0.5, lage: -0.35, locker: 0.012);
  for (final takt in const [4, 12, 28]) {
    cel.spiele('C5:1 A5:1 F5:1 E5:1 |', takt: takt, v: 0.4);
  }
  p.stimme('klavier', klang: filzklavier, pegel: -27, hall: 0.3, lage: 0.05, locker: 0.018).spiele('r:4 | r:1 A4:.5 C5:.5 E5:2 | r:4 | r:4 | r:4 | r:4 | r:4 | r:2 G4:.5 A4:.5 C5:1 |', takt: 9, v: 0.42);
  p.stimme('kreis', klang: besenKreis, pegel: -37, hall: 0.12, lage: 0.1).muster('5.4.', anzahl: 32, dauer: 1.8);
  p.stimme('besen', klang: besenTipp, pegel: -36, hall: 0.12, lage: 0.1, locker: 0.005).muster('..4....3', takt: 9, anzahl: 24, takteJeMuster: 2);
  return p;
}

/// Detektei „Siebenunddreißig Stufen“ in d-Moll: Das Klavier steigt Treppen,
/// oben geht eine Tür auf, und für acht Takte scheint die Sonne herein.
Partitur detekteiSpur() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 32, swing: 0.54, raum: Raum.saal, samen: 602, glanz: 1);
  const gang = 'D2:1 r:1 A1:.5 r:1.5 | D2:1 r:1 F2:.5 r:1.5 | G1:1 r:1 D2:.5 r:1.5 | Bb1:1 r:1 D2:.5 r:1.5 | A1:1 r:1 E2:.5 r:1.5 | G1:1 r:1 C#2:.5 r:1.5 | D2:1 r:1 A1:.5 r:1.5 | A1:.5 B1:.5 C#2:.5 D2:.5 E2:1 r:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -24.5, hall: 0.18, locker: 0.01)
    ..spiele(gang, v: 0.62, um: 12)
    ..spiele(gang, takt: 9, v: 0.64, um: 12)
    ..spiele('F2:1 r:1 C3:.5 r:1.5 | C3:1 r:1 G2:.5 r:1.5 | F2:1 r:1 A2:.5 r:1.5 | Bb2:1 r:1 F2:.5 r:1.5 | G2:1 r:1 D3:.5 r:1.5 | C3:1 r:1 G2:.5 r:1.5 | F2:1 r:1 C3:.5 r:1.5 | A2:1 r:1 E3:.5 C#3:.5 A2:1 |', takt: 17, v: 0.64)
    ..spiele(gang, takt: 25, v: 0.62, um: 12);
  const akkA = 'D3+F3+B3 D3+F3+B3 D3+G3+Bb3 D3+G3+Bb3 C#3+G3+Bb3 C#3+E3+Bb3 D3+F3+A3 C#3+E3+G3';
  p.stimme('streicher', klang: staccato, pegel: -28.5, hall: 0.24, lage: -0.25, locker: 0.012)
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.38 3:.3'], um: 12, v: 0.42)
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.38 3:.3'], takt: 9, um: 12, v: 0.46)
    ..begleite('C4+F4+A4 C4+E4+Bb4 C4+F4+A4 D4+F4+Bb4 D4+G4+Bb4 C4+E4+Bb4 C4+F4+A4 C#4+E4+G4', const ['1:.3 3:.3'], takt: 17, v: 0.42)
    ..begleite(akkA, const ['1:.3 3:.3', '1:.3 2.5:.3@.38 3:.3'], takt: 25, um: 12, v: 0.42);
  const treppe = 'D4:.5 E4:.5 F4:.5 G4:.5 A4:1 r:1 | F4:.5 G4:.5 A4:.5 B4:.5 D5:1 r:1 | Bb4:.5 A4:.5 G4:.5 F4:.5 D4:1 r:1 | G4:1 Bb4:1 D5:1 r:1 | '
      'C#5:.5 Bb4:.5 G4:.5 E4:.5 C#5:1 r:1 | E5:1 C#5:.5 Bb4:.5 G4:1 r:1 | A4:.5 D5:.5 F5:1 E5:.5 D5:.5 A4:1 | C#5:1 r:3 |';
  p.stimme('klavier', klang: barklavier, pegel: -24, hall: 0.22, lage: 0.12, locker: 0.011)
    ..spiele(treppe, takt: 9, v: 0.54)
    ..spiele(treppe, takt: 25, v: 0.5);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.34, lage: 0.2, locker: 0.014).spiele(
      'C5:1 A5:1 F5:1 E5:1 | D5:.5 E5:.5 G5:1 Bb5:1 r:1 | A5:1 F5:1 C5:1 r:1 | D5:.5 F5:.5 Bb5:1 A5:1 F5:1 | '
      'G5:1 D5:1 Bb4:1 r:1 | E5:.5 G5:.5 C6:1 Bb5:1 G5:1 | A5:1 F5:1 C5:1 r:1 | C#5:.5 E5:.5 G5:.5 Bb5:.5 A5:1 r:1 |',
      takt: 17,
      v: 0.54);
  p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.4, lage: 0.35, locker: 0.012)
    ..spiele('r:4 | r:2 D5:.5 F5:.5 B5:1 | r:4 | r:2 D5:.5 G5:.5 Bb5:1 | r:4 | r:2 E5:.5 G5:.5 C#6:1 | r:4 | r:2 A5:.5 G5:.5 E5:1 |', v: 0.42)
    ..spiele('r:3 D5:.5 B5:.5 | r:4 | r:3 D5:.5 Bb5:.5 | r:4 | r:3 C#5:.5 Bb5:.5 | r:4 | r:4 | r:1 E5:.5 G5:.5 Bb5:.5 C#6:.5 r:1 |', takt: 25, v: 0.4);
  p.stimme('tritt', klang: randschlag, pegel: -37, hall: 0.3, lage: -0.35, locker: 0.01, kette: [() => Filter.tief(2400)]).muster('5.4.5.4.5.4.....', anzahl: 32, takteJeMuster: 2);
  return p;
}

/// Schlosskeller „Kerzenreste“ in c-Moll: Filzklavier und ein Cello, das erst
/// etwas sagt, wenn alle anderen gegangen sind.
Partitur schlosskellerNacht() {
  final p = Partitur(tempo: 58, zaehler: 4, takte: 24, raum: Raum.gewoelbe, samen: 611, glanz: 2);
  const akk = 'C2+G2+Eb3+G3 B1+G2+Eb3+G3 Bb1+G2+Eb3+G3 A1+G2+Eb3+G3 Ab1+Eb2+C3+Eb3 F2+C3+Ab3+C4 D2+Ab2+F3+Ab3 G1+D2+B2+F3';
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.3, lage: -0.1, locker: 0.02)
    ..zerlege(akk, '0.12321.', v: 0.38, halten: 2.6)
    ..zerlege(akk, '0.12321.', takt: 9, v: 0.42, halten: 2.6)
    ..zerlege('Eb2+Bb2+G3+Bb3 D2+Bb2+F3+Bb3 C2+G2+Eb3+G3 G1+D2+B2+G3 Ab1+Eb2+C3+Eb3 Eb2+Bb2+G3+Bb3 F2+C3+A3+C4 G1+D2+B2+F3', '0.12321.', takt: 17, v: 0.4, halten: 2.6);
  p.stimme('oben', klang: filzklavier, pegel: -25.5, hall: 0.4, lage: 0.12, locker: 0.022)
    ..spiele('r:4 | r:2 Eb5:1 B4:1 | r:4 | r:2 G5:1 Eb5:1 | r:4 | r:2 C5:1 Ab5:1 | r:4 | r:1 B4:1 D5:2 |', v: 0.4)
    ..spiele('Bb4:1 G4:1 Eb5:2 | D5:1.5 F5:.5 Bb4:2 | C5:1 Eb5:1 G5:2 | D5:3 r:1 | C5:1 Eb5:1 Ab5:1.5 G5:.5 | G5:1 Eb5:1 Bb4:2 | A4:1 C5:1 F5:2 | D5:2 B4:1 r:1 |', takt: 17, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -24.5, hall: 0.4, lage: 0.05, locker: 0.03)
      .spiele('C3:1 Eb3:1 B3:2 | G3:3 r:1 | C3:1 Eb3:1 Bb3:2 | A3:2 G3:1 r:1 | Ab3:1.5 G3:.5 Eb3:2 | F3:1 Ab3:1 C4:2 | D4:1 C4:1 Ab3:1 F3:1 | G3:3 r:1 |', takt: 9, v: 0.54);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -31, hall: 0.4).begleite('G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 G3+B3+D4 Ab3+C4+Eb4 G3+Bb3+Eb4 A3+C4+F4 G3+B3+F4', const ['0:4'], takt: 17, v: 0.4);
  return p;
}

/// Gewölbe „Schnee auf den Zinnen“ in g-Moll: Harfe, ganz oben eine Celesta
/// und ein Chor, den man eher ahnt als hört.
Partitur gewoelbeNacht() {
  final p = Partitur(tempo: 60, zaehler: 3, takte: 32, raum: Raum.gewoelbe, samen: 612, glanz: 2);
  const akkA = 'G2+D3+Bb3 G2+D3+A3 G2+Eb3+Bb3 F#2+D3+A3 F2+C3+A3 Eb2+Bb2+G3 C2+G2+Eb3 D2+A2+F#3';
  const akkB = 'Bb2+F3+D4 A2+F3+C4 Eb2+Bb2+G3 F2+C3+A3 G2+D3+Bb3 Eb2+Bb2+G3 C2+G2+Eb3 D2+A2+F#3';
  final har = p.stimme('harfe', klang: harfe, pegel: -24.5, hall: 0.32, lage: -0.2, locker: 0.018);
  for (final (takt, akk) in const [(1, akkA), (9, akkA), (17, akkB), (25, akkA)]) {
    har.zerlege(akk, '01234.', takt: takt, v: 0.4, halten: 2.4);
  }
  p.stimme('chor', klang: chorUh, pegel: -31, hall: 0.6)
    ..begleite('G3+Bb3+D4 A3+D4 Bb3+Eb4 A3+D4 A3+C4 G3+Bb3 G3+C4 F#3+A3', const ['0:3'], takt: 9, v: 0.36)
    ..begleite('F3+Bb3+D4 F3+A3+C4 G3+Bb3+Eb4 F3+A3+C4 G3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4 F#3+A3+D4', const ['0:3'], takt: 17, v: 0.4);
  p.stimme('celesta', klang: celesta, pegel: -27, hall: 0.5, lage: 0.3, locker: 0.02)
    ..spiele('r:3 | r:1 G5:1 Bb5:1 | F#6:2 r:1 | r:3 | r:1 A5:1 C6:1 | Bb5:2 r:1 | r:1 Eb5:1 G5:1 | F#5:2 r:1 |', takt: 1, v: 0.38)
    ..spiele('r:3 | r:1 D5:1 A5:1 | G5:2 r:1 | r:1 F#5:1 A5:1 | F5:2 r:1 | r:1 Bb5:1 G5:1 | Eb5:2 r:1 | r:3 |', takt: 25, v: 0.36);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.46, lage: 0.1, locker: 0.025)
    ..spiele('G4:1 Bb4:1 F#5:1 | D5:2 r:1 | G4:1 Bb4:1 G5:1 | F#5:2 D5:1 | C5:2 A4:1 | Bb4:1.5 A4:.5 G4:1 | Eb5:1 D5:1 C5:1 | D5:2 r:1 |', takt: 9, v: 0.5)
    ..spiele('D5:1 F5:1 Bb5:1 | A5:2 F5:1 | G5:1.5 F5:.5 Eb5:1 | C5:2 r:1 | D5:1 G5:1 Bb5:1 | G5:2 Eb5:1 | C5:1 Eb5:1 G5:1 | F#5:2 r:1 |', takt: 17, v: 0.48, um: -12);
  p.stimme('glocke', klang: glockeRohr, pegel: -34, hall: 0.6, lage: -0.45).spiele('G3:3 |', takt: 1, v: 0.4);
  return p;
}

/// Ravensmoor „Der Morgen nach dem Sturm“ in h-Moll: Hinter dem Klavier wird es
/// langsam hell. Am Ende steht die Terz einen Augenblick lang in Dur.
Partitur ravensmoorNacht() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 24, raum: Raum.saal, samen: 613, glanz: 2.5);
  const akkA = 'B1+F#2+D3+F#3 A#1+F#2+C#3+F#3 A1+F#2+D3+F#3 G#1+D2+B2+F#3 G1+D2+B2+D3 E2+B2+G3+B3 C#2+G2+E3+A#3 F#1+C#2+A#2+E3';
  p.stimme('klavier', klang: pedalklavier, pegel: -25, hall: 0.28, lage: -0.12, locker: 0.018)
    ..zerlege(akkA, '01232123', v: 0.36, halten: 2.2)
    ..zerlege(akkA, '01232123', takt: 9, v: 0.4, halten: 2.2)
    ..zerlege('D2+A2+F#3+A3 C#2+A2+E3+A3 B1+F#2+D3+F#3 F#1+C#2+A2+F#3 G1+D2+B2+D3 D2+A2+F#3+A3 E2+B2+G3+C#4 F#1+C#2+A#2+F#3', '01232123', takt: 17, v: 0.4, halten: 2.2);
  p.stimme('geige', linie: LinienArt.geige, pegel: -24.5, hall: 0.42, lage: 0.15, locker: 0.028)
    ..spiele('B4:1 D5:1 A#5:2 | F#5:3 r:1 | B4:1 D5:1 A5:2 | G#5:1.5 F#5:.5 D5:2 | G5:1 F#5:1 D5:1 B4:1 | E5:1.5 G5:.5 B5:2 | A#5:1 G5:1 E5:1 C#5:1 | F#5:3 r:1 |', takt: 9, v: 0.52)
    ..spiele('F#5:2 A5:2 | E5:3 r:1 | D5:1 F#5:1 B5:2 | A5:2 F#5:1 r:1 | G5:1.5 F#5:.5 D5:2 | F#5:1 A5:1 D6:2 | C#6:1.5 B5:.5 G5:1 E5:1 | F#5:4 |', takt: 17, v: 0.5, um: -12);
  p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.46, lage: 0.3, locker: 0.02)
    ..spiele('r:2 F#5:.5 B5:.5 D6:1 | r:4 | r:2 F#5:.5 A5:.5 D6:1 | r:4 | r:2 G5:.5 B5:.5 D6:1 | r:4 | r:2 E5:.5 G5:.5 A#5:1 | r:1 C#5:1 F#5:2 |', v: 0.36)
    ..spiele('r:4 | r:2 A5:.5 C#6:.5 E6:1 | r:4 | r:2 F#5:.5 A5:.5 C#6:1 | r:4 | r:2 A5:.5 D6:.5 F#6:1 | r:4 | r:1 F#5:.5 A#5:.5 C#6:2 |', takt: 17, v: 0.38);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -30, hall: 0.42)
    ..begleite('F#3+B3+D4 F#3+A#3+C#4 F#3+A3+D4 F#3+B3+D4 G3+B3+D4 G3+B3+E4 G3+A#3+E4 F#3+A#3+C#4', const ['0:4'], takt: 9, v: 0.34)
    ..begleite('F#3+A3+D4 E3+A3+C#4 F#3+B3+D4 F#3+A3+C#4 G3+B3+D4 F#3+A3+D4 G3+B3+C#4 F#3+A#3+C#4', const ['0:4'], takt: 17, v: 0.42);
  return p;
}

/// Nachtexpress „Alle schlafen“ in e-Moll: Schienenstöße im halben Takt, ein
/// Vibraphon zählt Laternen, die Trompete spielt mit Dämpfer ins Kissen.
Partitur nachtexpressNacht() {
  final p = Partitur(tempo: 68, zaehler: 4, takte: 24, swing: 0.6, raum: Raum.zimmer, samen: 614, glanz: 0.5);
  const gang = 'E2:3 B1:1 | E2:2 D2:2 | C2:3 G1:1 | B1:2 F#1:2 | A1:3 E2:1 | G1:2 B1:2 | F#1:3 C2:1 | B1:2 D#2:2 |';
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.08, locker: 0.012)
    ..spiele(gang, v: 0.56)
    ..spiele(gang, takt: 9, v: 0.6)
    ..spiele('G1:3 D2:1 | F#1:2 D2:2 | E2:3 B1:1 | C2:2 E2:2 | A1:3 C2:1 | E2:2 G1:2 | F#1:3 A1:1 | B1:2 F#1:1 D#2:1 |', takt: 17, v: 0.6);
  const akk = 'G3+B3+D#4+F#4 G3+B3+D4+F#4 G3+B3+E4 A3+D#4+F#4 G3+C4+E4 G3+B3+F#4 A3+C4+E4 A3+D#4+G4';
  p.stimme('epiano', klang: epiano, pegel: -27.5, hall: 0.26, lage: -0.25, locker: 0.012, nach: (b) => b.chor())
    ..begleite(akk, const ['0:3.6@.4', '.5:3@.36'])
    ..begleite(akk, const ['0:3.6@.4', '.5:3@.36'], takt: 9)
    ..begleite('G3+B3+D4+F#4 A3+C4+D4+F#4 G3+B3+D4+E4 G3+B3+C4+E4 G3+C4+E4 G3+B3+E4 A3+C4+E4 A3+D#4+F#4', const ['0:3.6@.4'], takt: 17);
  p.stimme('vibraphon', klang: vibraphon, pegel: -26, hall: 0.36, lage: 0.28, locker: 0.014, nach: (b) => b.tremolo(4.6, 0.34))
    ..spiele('r:1 B4:1 D#5:2 | r:4 | r:1 G5:1 E5:2 | r:4 | r:1 C5:1 E5:2 | r:4 | r:1 A5:1 E5:2 | r:1 D#5:1 F#5:1 B5:1 |', v: 0.4)
    ..spiele('B5:1.5 A5:.5 F#5:2 | D5:1 F#5:1 A5:1.5 r:.5 | G5:1.5 F#5:.5 E5:2 | B4:1 E5:1 G5:1.5 r:.5 | C6:1 B5:.5 A5:.5 E5:2 | G5:1.5 F#5:.5 E5:1 B4:1 | C5:1 E5:1 A5:2 | F#5:2 D#5:1 r:1 |', takt: 17, v: 0.46);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -25.5, hall: 0.36, lage: 0.05, locker: 0.02, kette: [() => Filter.tief(2900)])
      .spiele('r:1 E4:.5 G4:.5 D#5:2 | B4:3 r:1 | r:1 E4:.5 G4:.5 C5:1 B4:1 | F#4:2.5 r:1.5 | r:1 A4:.5 C5:.5 E5:1.5 D5:.5 | B4:2 G4:1 r:1 | A4:1 C5:1 F#4:1.5 r:.5 | B4:3 r:1 |', takt: 9, v: 0.48);
  p.stimme('gleis', klang: gleisstoss, pegel: -33.5, hall: 0.16, locker: 0.004).muster('5...', anzahl: 24);
  p.stimme('kreis', klang: besenKreis, pegel: -39, hall: 0.1, lage: 0.1).muster('4.3.', anzahl: 24, dauer: 1.8);
  return p;
}

/// Blue Palm „Vier Uhr zehn“ in fis-Moll: Das Meer ist schon da, nur das Licht
/// noch nicht. Flächen, ein E-Piano, eine Gitarre weit weg.
Partitur bluePalmNacht() {
  final p = Partitur(tempo: 64, zaehler: 4, takte: 24, raum: Raum.saal, samen: 615, glanz: 0.5);
  const flA = 'F#3+A3+C#4+E4 F#3+A3+C#4+F4 F#3+A3+D4 E3+A3+D4 F#3+B3+D4 E3+G#3+B3+D4 F3+G#3+C#4 F3+G#3+B3+C#4';
  p.stimme('flaeche', klang: flaeche, pegel: -27.5, hall: 0.44, nach: (b) => b.chor())
    ..begleite(flA, const ['0:4'], v: 0.42)
    ..begleite(flA, const ['0:4'], takt: 9, v: 0.44)
    ..begleite('E3+A3+C#4 E3+G#3+B3 F#3+A3+C#4 F#3+A3+D4 F#3+B3+D4 E3+A3+C#4 F#3+B3+D4 F3+G#3+C#4', const ['0:4'], takt: 17, v: 0.46);
  p.stimme('bass', klang: synthbass, pegel: -25, hall: 0.06, locker: 0.005)
    ..spiele('F#1:3 C#2:1 | F#1:4 | D2:3 A1:1 | D2:4 | B1:3 F#1:1 | E2:4 | C#2:3 G#1:1 | C#2:4 |', v: 0.48)
    ..spiele('F#1:3 C#2:1 | F#1:4 | D2:3 A1:1 | D2:4 | B1:3 F#1:1 | E2:4 | C#2:3 G#1:1 | C#2:4 |', takt: 9, v: 0.5)
    ..spiele('A1:3 E2:1 | E2:4 | F#1:3 C#2:1 | D2:4 | B1:3 D2:1 | A1:4 | B1:2 D2:2 | C#2:4 |', takt: 17, v: 0.5);
  p.stimme('epiano', klang: epiano, pegel: -25, hall: 0.36, lage: 0.1, locker: 0.016, nach: (b) => b.chor())
    ..spiele('r:1 C#5:1 E5:2 | r:2 F5:1 C#5:1 | r:1 D5:1 A5:2 | r:4 | r:1 B4:1 F#5:2 | r:2 G#5:1 D5:1 | r:1 C#5:1 F5:2 | r:4 |', v: 0.42)
    ..spiele('C#5:1 E5:1 A5:2 | B5:1.5 G#5:.5 E5:2 | A5:1 F#5:1 C#5:2 | D5:1 F#5:1 A5:2 | B5:1 A5:.5 F#5:.5 D5:2 | C#5:1 E5:1 A5:2 | F#5:1 D5:1 B4:2 | C#5:2 F5:1 r:1 |', takt: 17, v: 0.46);
  p.stimme('gitarre', klang: twanggitarre, pegel: -25.5, hall: 0.6, lage: -0.25, locker: 0.018, nach: (b) => b.tremolo(4.8, 0.4))
      .spiele('F#3:1 A3:1 F4:2 | C#4:3 r:1 | F#3:1 A3:1 D4:2 | E4:1 D4:1 A3:2 | B3:1 D4:1 F#4:2 | G#4:1.5 F#4:.5 E4:2 | C#4:1 B3:1 G#3:2 | F3:3 r:1 |', takt: 9, v: 0.48);
  p.stimme('glas', klang: glas, pegel: -31, hall: 0.5, lage: 0.35, locker: 0.008).zerlege('A4+C#5+E5+A5 G#4+B4+E5+G#5 F#4+A4+C#5+F#5 F#4+A4+D5+F#5 F#4+B4+D5+F#5 A4+C#5+E5+A5 F#4+B4+D5+F#5 F4+G#4+C#5+F5', '0..1..2..3..2..1', takt: 17, v: 0.34);
  return p;
}

/// Sendeschluss „Testbild“ in f-Moll: Das Studio ist leer, eine Lampe brennt
/// noch. Kontrabass mit Bogen, Klavier, und zweimal das Pausenzeichen, einen
/// Halbton zu tief, als liefe das Band zu langsam.
Partitur sendeschlussNacht() {
  final p = Partitur(tempo: 62, zaehler: 4, takte: 24, raum: Raum.saal, samen: 616, glanz: 1.5);
  const bogen = 'F2:4 | E2:4 | Eb2:4 | D2:4 | Db2:4 | C2:4 | Bb1:4 | C2:4 |';
  p.stimme('bogen', klang: bassStreicher, pegel: -26, hall: 0.34)
    ..spiele(bogen, v: 0.44)
    ..spiele(bogen, takt: 9, v: 0.48)
    ..spiele('Db2:4 | Ab1:4 | Bb1:4 | F2:4 | Db2:4 | C2:4 | Bb1:4 | C2:4 |', takt: 17, v: 0.46);
  const akk = 'Ab3+C4+F4 G3+C4+F4 Ab3+C4+Eb4 Ab3+B3+F4 Ab3+C4+F4 Bb3+C4+E4 Ab3+Db4+F4 G3+Bb3+E4';
  p.stimme('klavier', klang: barklavier, pegel: -25.5, hall: 0.3, lage: -0.15, locker: 0.02)
    ..begleite(akk, const ['.5:1@.36 2:1.6@.4', '1:2.4@.38'])
    ..begleite(akk, const ['.5:1@.36 2:1.6@.4', '1:2.4@.38'], takt: 9)
    ..spiele('F5:1.5 Eb5:.5 C5:1 Ab4:1 | C5:2 Eb5:1 r:1 | Db5:1.5 C5:.5 Bb4:1 F4:1 | Ab4:2.5 r:1.5 | F5:1 Ab5:1 G5:.5 F5:.5 Db5:1 | E5:1.5 G5:.5 Bb5:2 | Ab5:1 F5:1 Db5:1 Bb4:1 | C5:2 E4:1 r:1 |', takt: 17, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24.5, hall: 0.36, lage: 0.15, locker: 0.022)
      .spiele('r:1 F4:.5 Ab4:.5 E5:2 | C5:3 r:1 | r:1 F4:.5 Ab4:.5 Eb5:1.5 C5:.5 | D5:2 B4:1 r:1 | Ab4:1 C5:1 F5:1.5 r:.5 | E5:1.5 C5:.5 Bb4:1 G4:1 | F4:1 Bb4:1 Db5:1 F5:1 | E5:2.5 r:1.5 |', takt: 9, v: 0.5, um: -12);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -30.5, hall: 0.4).begleite('F3+Ab3+C4 Eb3+Ab3+C4 F3+Bb3+Db4 F3+Ab3+C4 F3+Ab3+Db4 E3+Bb3+C4 F3+Bb3+Db4 E3+G3+C4', const ['0:4'], takt: 17, v: 0.4);
  p.stimme('pause', klang: spieluhr, pegel: -31, hall: 0.6, lage: 0.35, locker: 0.02, nach: (b) => b.chor())
    ..spiele('B4:1 Ab5:1 E5:1 Eb5:1 |', takt: 8, v: 0.38)
    ..spiele('B4:1 Ab5:1 E5:1 Eb5:1 |', takt: 24, v: 0.34);
  p.stimme('uhr', klang: uhrtick, pegel: -40, hall: 0.35, lage: -0.4, locker: 0, streuung: 0.02).muster('4.3.', anzahl: 24);
  return p;
}

/// Abendfrieden „Nach zehn“ in a-Moll: Gartenruhe laut Paragraf sieben. Ein
/// Akkordeon atmet nur, eine Gitarre zählt Glühwürmchen.
Partitur abendfriedenNacht() {
  final p = Partitur(tempo: 72, zaehler: 3, takte: 32, raum: Raum.zimmer, samen: 617, glanz: 1);
  const akkA = 'A2+E3+C4 G#2+E3+B3 G2+E3+C4 F#2+D3+A3 F2+C3+A3 E2+B2+G3 D3+A3+F4 E2+B2+G#3';
  const akkB = 'C3+G3+E4 B2+G3+D4 A2+E3+C4 E2+B2+G3 F2+C3+A3 C3+G3+E4 D3+A3+F4 E2+B2+G#3';
  final git = p.stimme('gitarre', klang: schlaggitarre, pegel: -25, hall: 0.24, lage: -0.2, locker: 0.014);
  for (final (takt, akk) in const [(1, akkA), (9, akkA), (17, akkB), (25, akkA)]) {
    git.zerlege(akk, '012121', takt: takt, v: 0.4, halten: 2);
  }
  p.stimme('akkordeon', klang: akkordeon, pegel: -29, hall: 0.24, lage: 0.25, locker: 0.02)
    ..begleite('C4+E4+A4 B3+E4+G#4 C4+E4+G4 A3+D4+F#4 A3+C4+F4 G3+B3+E4 A3+D4+F4 G#3+D4+E4', const ['0:2.7@.3'], takt: 9)
    ..spiele('E5:1.5 D5:.5 C5:1 | D5:2 B4:1 | C5:1 E5:1 A5:1 | G5:2 r:1 | F5:1.5 E5:.5 C5:1 | E5:2 G5:1 | F5:1 D5:1 A4:1 | B4:2 r:1 |', takt: 17, v: 0.44);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24.5, hall: 0.3, lage: 0.05, locker: 0.02)
    ..spiele('A4:1 C5:1 G#5:1 | E5:2 r:1 | A4:1 C5:1 G5:1 | F#5:1.5 E5:.5 D5:1 | C5:1 F5:1 A5:1 | G5:2 E5:1 | F5:1 D5:1 A4:1 | G#4:2 r:1 |', takt: 9, v: 0.5, um: -12)
    ..spiele('A3:1 C4:1 G#4:1 | E4:2 r:1 | r:3 | F#4:1 D4:1 A3:1 | F4:2 C4:1 | E4:2 r:1 | D4:1 F4:1 A4:1 | G#4:2 r:1 |', takt: 25, v: 0.44);
  p.stimme('gluehwuermchen', klang: spieluhr, pegel: -31, hall: 0.4, lage: 0.4, locker: 0.02)
    ..spiele('r:3 | r:2 B5:.5 E6:.5 | r:3 | r:3 | r:1.5 A5:.5 C6:1 | r:3 | r:2 F5:.5 A5:.5 | r:3 |', v: 0.36)
    ..spiele('r:2 C6:.5 A5:.5 | r:3 | r:1 E6:.5 C6:.5 r:1 | r:3 | r:3 | r:2 B5:.5 G5:.5 | r:3 | r:1.5 E6:.5 B5:1 |', takt: 25, v: 0.34);
  return p;
}

/// Das rote Siegel „Unter dem Sand“ in b-Moll: ein Bordun, der Wind hat, eine
/// Oud, die nur Fragen stellt, und eine Rahmentrommel wie ein ruhiger Puls.
Partitur siegelNacht() {
  final p = Partitur(tempo: 60, zaehler: 4, takte: 24, raum: Raum.saal, samen: 618, glanz: 1);
  p.stimme('bordun', klang: bassStreicher, pegel: -27, hall: 0.36)
    ..spiele('Bb1+F2:4 | Bb1+F2:4 | Bb1+F2:4 | Bb1+F2:4 | Eb2+Bb2:4 | Eb2+Bb2:4 | F2+C3:4 | Bb1+F2:4 |', v: 0.4)
    ..spiele('Bb1+F2:4 | Bb1+F2:4 | Gb1+Db2:4 | Gb1+Db2:4 | Eb2+Bb2:4 | Eb2+Bb2:4 | F2+C3:4 | F2+C3:4 |', takt: 9, v: 0.44)
    ..spiele('Bb1+F2:4 | Bb1+F2:4 | B1+F#2:4 | B1+F#2:4 | Eb2+Bb2:4 | Db2+Ab2:4 | F2+C3:4 | Bb1+F2:4 |', takt: 17, v: 0.44);
  p.stimme('oud', klang: oud, pegel: -24, hall: 0.34, lage: -0.2, locker: 0.018)
    ..spiele('Bb2:.5 F3:.5 Bb3:1 r:2 | r:2 C4:.25 Db4:.25 C4:.5 A3:1 | Bb3:2 r:2 | r:2 F3:.5 A3:.5 C4:1 | Eb3:.5 Bb3:.5 Eb4:1 r:2 | r:2 Db4:.25 C4:.25 Bb3:.5 Gb3:1 | F3:1 A3:.5 C4:.5 Eb4:1 C4:1 | Bb3:2 r:2 |', v: 0.48)
    ..spiele('Bb2:.5 F3:.5 Db4:1 r:2 | r:4 | B2:.5 F#3:.5 D#4:1 r:2 | r:2 C#4:.25 D#4:.25 C#4:.5 B3:1 | Eb3:.5 Bb3:.5 Gb4:1 r:2 | Db3:.5 Ab3:.5 F4:1 r:2 | F3:.5 A3:.5 C4:.5 Eb4:.5 Gb4:1 A3:1 | Bb3:2 r:2 |', takt: 17, v: 0.46);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.46, lage: 0.15, locker: 0.024)
    ..spiele('Bb4:1 Db5:1 A5:2 | F5:3 r:1 | Bb4:1 Db5:1 Gb5:2 | F5:1.5 Eb5:.5 Db5:2 | Eb5:1 Gb5:1 Bb5:2 | A5:.5 Gb5:.5 F5:1 Eb5:2 | C5:1 Eb5:1 A5:1.5 Gb5:.5 | F5:3 r:1 |', takt: 9, v: 0.5, um: -12)
    ..spiele('r:4 | r:1 F4:.5 A4:.5 Bb4:2 | r:4 | r:1 F#4:.5 A#4:.5 B4:2 | r:4 | r:1 Ab4:.5 C5:.5 Db5:2 | r:4 | r:1 A4:.5 C5:.5 Bb4:2 |', takt: 17, v: 0.42);
  p.stimme('trommel', klang: trommelDum, pegel: -31, hall: 0.24, lage: 0.1, locker: 0.008).muster('5.......3.......', takt: 9, anzahl: 16, takteJeMuster: 2);
  p.stimme('finger', klang: trommelTek, pegel: -37, hall: 0.26, lage: 0.2, locker: 0.01).muster('...3..2....3.2.2', takt: 9, anzahl: 16, takteJeMuster: 2);
  return p;
}

/// Zartbitter „Vier Uhr früh, minus drei Grad“ in D-Dur: Im Hof schneit es,
/// drinnen läuft eine Spieluhr aus, und weit weg summt noch jemand.
Partitur zartbitterNacht() {
  final p = Partitur(tempo: 76, zaehler: 3, takte: 32, raum: Raum.saal, samen: 619, glanz: 1.5);
  const akkA = 'D3+A3+F#4 D3+A3+F#4 C#3+A3+E4 C#3+A3+E4 A2+E3+C#4 A2+E3+G3 D3+A3+F#4 B2+F#3+D4 D3+A3+F#4 C3+A3+F#4 B2+G3+D4 Bb2+G3+D4 A2+F#3+D4 A2+E3+C#4 D3+A3+F#4 A2+E3+G3';
  const akkB = 'B2+F#3+D4 B2+F#3+D4 F#2+C#3+A#3 F#2+C#3+A#3 G2+D3+B3 G2+D3+B3 D3+F#3+A3 A2+E3+C#4 G2+D3+B3 G2+D3+Bb3 D3+F#3+A3 B2+F#3+D4 E3+G3+B3 A2+E3+G3 D3+A3+F#4 A2+E3+G3';
  p.stimme('harfe', klang: harfe, pegel: -26, hall: 0.34, lage: -0.25, locker: 0.014)
    ..zerlege(akkA, '012', v: 0.42, halten: 2)
    ..zerlege(akkB, '012', takt: 17, v: 0.42, halten: 2);
  p.stimme('spieluhr', klang: spieluhr, pegel: -26, hall: 0.46, lage: 0.25, locker: 0.02)
    ..spiele(zartWalzer, um: 12, v: 0.42)
    ..spiele('r:3 | r:2 F#6:.5 D6:.5 | r:3 | r:2 E6:.5 C#6:.5 | r:3 | r:2 D6:.5 B5:.5 | A5:2 r:1 | r:3 | r:3 | r:2 D6:.5 Bb5:.5 | A5:2 r:1 | r:3 | r:1 G5:.5 B5:.5 E6:1 | C#6:2 r:1 | D6:2.6 r:.4 | r:3 |', takt: 17, v: 0.34);
  p.stimme('summen', linie: LinienArt.summen, pegel: -25.5, hall: 0.5, lage: -0.35, locker: 0.03, kette: [() => Filter.tief(1500)])
      .spiele('B3:2 A3:.5 B3:.5 | D4:2.6 r:.4 | C#4:2 B3:.5 C#4:.5 | A#3:2.6 r:.4 | B3:1 D4:1 F#4:1 | D4:2 B3:1 | A3:2.6 r:.4 | r:3 | B3:2 D4:1 | Bb3:2.6 r:.4 | A3:1 D4:1 F#4:1 | D4:1 C#4:1 B3:1 | B3:2 A3:1 | G3:1 E3:1 C#3:1 | D3:2.6 r:.4 | r:3 |', takt: 17, v: 0.5);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -31, hall: 0.4, lage: 0.05)
    ..begleite(akkA, const ['0:2.9'], v: 0.34)
    ..begleite(akkB, const ['0:2.9'], takt: 17, v: 0.4);
  return p;
}

/// Letzter Tanz 1764 „Vierte Stufe“ in g-Moll und G-Dur: Das Wasser steht auf der Treppe und wartet. Eine Mandoline spielt,
/// was der Spieluhr noch eingefallen wäre, wenn sie mehr als zwanzig Minuten hätte.
Partitur maskenballNacht() {
  final p = Partitur(tempo: 72, zaehler: 3, takte: 32, raum: Raum.saal, samen: 621, glanz: 1.5);
  const akkA = 'G2+D3+Bb3 F#2+D3+A3 C3+G3+Eb4 D3+A3+F#4 G2+D3+Bb3 F2+C3+A3 Bb2+F3+D4 Bb2+F3+D4 Bb2+F3+D4 C3+G3+Eb4 D3+C4+F#4 G2+D3+Bb3 Eb3+Bb3+G4 C3+A3+Eb4 D3+D4+F#4 G2+D3+Bb3';
  const akkB = 'G2+D3+B3 D3+A3+F#4 C3+G3+E4 G2+D3+B3 A2+E3+C4 E3+B3+G4 D3+A3+F#4 G2+D3+B3 E3+B3+G4 D3+A3+F#4 C3+G3+E4 G2+D3+B3 C3+G3+Eb4 G2+D3+Bb3 D3+C4+F#4 G2+D3+Bb3';
  p.stimme('harfe', klang: harfe, pegel: -26, hall: 0.36, lage: -0.25, locker: 0.014)
    ..zerlege(akkA, '012121', v: 0.4, halten: 2)
    ..zerlege(akkB, '012121', takt: 17, v: 0.4, halten: 2);
  p.stimme('mandoline', klang: mandoline, pegel: -25, hall: 0.4, lage: 0.22, locker: 0.02)
    ..spiele(maskeMenuett, v: 0.46)
    ..spiele('r:3 | r:2 D5:.5 F#5:.5 | E5:2 r:1 | r:3 | r:2 E5:.5 A5:.5 | G5:2 r:1 | r:3 | r:1 D5:.5 G5:.5 B5:1 | r:3 | r:2 F#5:.5 D5:.5 | E5:2 r:1 | r:3 | r:1 C5:.5 Eb5:.5 G5:1 | Bb4:2 r:1 | F#5:.5 Eb5:.5 C5:1 A4:1 | G4:2.6 r:.4 |', takt: 17, v: 0.4);
  p.stimme('cello', linie: LinienArt.cello, pegel: -25.5, hall: 0.46, lage: -0.3, locker: 0.03)
      .spiele('B3:1 D4:1 G4:1 | F#4:2 D4:1 | E4:2 C4:1 | D4:2.6 r:.4 | C4:1 E4:1 A4:1 | G4:2 E4:1 | F#4:2 A3:1 | B3:2.6 r:.4 | B4:2 G4:1 | A4:1 F#4:1 D4:1 | G4:2 E4:1 | D4:2.6 r:.4 | Eb4:2 C4:1 | D4:2 Bb3:1 | A3:2 F#3:1 | G3:2.6 r:.4 |', takt: 17, v: 0.5);
  p.stimme('spieluhr', klang: spieluhr, pegel: -31, hall: 0.5, lage: 0.4, locker: 0.02).spiele('r:3 | r:3 | r:3 | r:2 A6:.5 F#6:.5 | r:3 | r:3 | r:3 | r:2 F6:.5 D6:.5 | r:3 | r:3 | r:3 | r:2 D6:.5 Bb5:.5 | r:3 | r:3 | r:3 | r:2 G6:.5 D6:.5 |', v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -31, hall: 0.42, lage: 0.05)
    ..begleite(akkA.replaceFirst('D3+D4+F#4', 'D3+D4'), const ['0:2.9'], v: 0.34, um: 12)
    ..begleite(akkB, const ['0:2.9'], takt: 17, v: 0.4, um: 12);
  p.stimme('kirche', klang: glockeRohr, pegel: -33, hall: 0.6, lage: -0.6).spiele('D4:3@.5 | r:45 | D4:3@.5 |');
  return p;
}
