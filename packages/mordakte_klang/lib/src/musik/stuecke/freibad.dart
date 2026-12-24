import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Juli im Freibad. Durch alle vier Stücke geht dieselbe Leiter: acht Sprossen
// hinauf, oben bleibt man stehen. Im Sommerstück springt danach jemand, beim
// jungen Falken geht es Sprosse für Sprosse zurück, und am Abend führt sie nicht
// hinunter, sondern weiter. Alles ist für dieses Spiel geschrieben.

const _sommer = 'C5:1 A4:.5 C5:.5 D5:1 C5:1 | A4:1.5 F4:.5 G4:2 | A4:1 G4:.5 A4:.5 Bb4:1 D5:1 | C5:3 r:1 | C5:1 A4:.5 C5:.5 F5:1 E5:1 | D5:1.5 Bb4:.5 D5:2 | C5:1 A4:1 G4:1 E4:1 | F4:3 r:1 |';
const _wiese = 'D5:2 F5:1 D5:1 | C5:2 A4:2 | Bb4:1 D5:1 G5:1 F5:1 | E5:3 r:1 | D5:2 F5:1 A5:1 | G5:1 E5:1 C#5:2 | D5:1 Bb4:1 G4:1 Bb4:1 | C5:2 E5:1 r:1 |';

/// „Fünfundsiebzig Sommer“, F-Dur: So klingt ein Lautsprecher am Kiosk, wenn man
/// ihn lässt. Am Ende jeder Strophe klettert jemand die Leiter hoch, überlegt
/// einen Schlag lang und springt.
Partitur freibad() {
  final p = Partitur(tempo: 118, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1951, glanz: 0.9);
  const akk = 'A3+C4+F4 A3+C4+F4/Bb3+C4+E4 A3+D4+F4/Bb3+D4+G4 A3+C4+F4/Bb3+C4+E4 A3+C4+F4 Bb3+D4+G4 A3+C4+F4/Bb3+C4+E4 A3+C4+F4';
  const mitte = 'Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 Bb3+D4+F4 A3+C#4+G4 Bb3+D4+G4 Bb3+C4+E4';
  const bass = 'F2:1.5 C2:.5 F2:1 A2:1 | F2:1.5 A2:.5 C3:1 C2:1 | D2:1.5 A2:.5 G2:1 D2:1 | F2:1.5 A2:.5 C2:2 | F2:1.5 C2:.5 F2:1 A2:1 | G2:1.5 D2:.5 G2:1 Bb2:1 | F2:1.5 A2:.5 C3:1 C2:1 | F2:2 r:2 |';
  const bassMitte = 'Bb1:1.5 F2:.5 Bb2:1 F2:1 | F2:1.5 C2:.5 A2:1 F2:1 | G2:1.5 D2:.5 Bb2:1 G2:1 | C2:1.5 G2:.5 C3:1 G2:1 | Bb1:1.5 F2:.5 Bb2:1 D3:1 | A1:1.5 E2:.5 A2:1 C#3:1 | G2:1.5 D2:.5 G2:1 Bb2:1 | C3:1 Bb2:1 G2:1 C2:1 |';
  const leiter = 'F4:.5 G4:.5 A4:.5 Bb4:.5 C5:.5 D5:.5 E5:.5 F5:.5 |';
  final sprossen = p.stimme('sprossen', klang: pizzicato, pegel: -23, hall: 0.24, lage: -0.45, locker: 0.006);
  final platsch = p.stimme('platsch', klang: harfe, pegel: -24, hall: 0.4, lage: -0.1, locker: 0.004);
  final gischt = p.stimme('gischt', klang: beckenwirbel, pegel: -31, hall: 0.4, lage: -0.1);
  // Hinauf, einen Schlag lang nichts, dann hinunter, und es spritzt.
  void springt(int takt) {
    sprossen.spiele(leiter, takt: takt, v: 0.5);
    platsch.spiele('r:1 F5:.125 E5:.125 D5:.125 C5:.125 Bb4:.125 A4:.125 G4:.125 F4:.125 C4:2 |', takt: takt + 1, v: 0.5);
    gischt.spiele('r:2 A4:1.5 r:.5 |', takt: takt + 1, v: 0.5);
  }

  springt(1);
  springt(11);
  springt(29);
  springt(39);
  p.stimme('vibraphon', klang: vibraphon, pegel: -19.5, hall: 0.3, lage: 0.2, locker: 0.01)
    ..spiele(_sommer, takt: 3, v: 0.56)
    ..spiele(_sommer, takt: 21, v: 0.5, um: -12)
    ..spiele(_sommer, takt: 31, v: 0.6)
    ..spiele('A5:1 F5:1 C5:1 A4:1 | F4+A4+C5+D5:4 | r:4 |', takt: 46, v: 0.46);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.26, lage: -0.3, locker: 0.014)
    ..spiele(_wiese, takt: 13, v: 0.52)
    ..spiele('r:2 A4:1 G4:1 | F4:3 r:1 | r:2 G4:1 Bb4:1 | A4:1 F4:1 E4:1 r:1 | r:2 C5:1 A4:1 | Bb4:3 r:1 | r:1 C5:1 Bb4:1 G4:1 | A4:3 r:1 |', takt: 21, v: 0.44)
    ..spiele('F4:2 F4:2 | C4:2 E4:2 | F4:2 G4:2 | F4:2 E4:2 | A4:2 C5:2 | Bb4:3 r:1 | A4:2 E4:2 | A4:3 r:1 |', takt: 31, v: 0.42)
    ..spiele('D5:2 F5:1 D5:1 | C5:2 A4:2 | Bb4:1 D5:1 G5:1 F5:1 | E5:3 r:1 | D5:1 Bb4:1 G4:1 Bb4:1 | C5:3 r:1 |', takt: 41, v: 0.5);
  // Eine Mandoline, die nur auf zwei und vier etwas weiß.
  p.stimme('mandoline', klang: mandoline, pegel: -24.5, hall: 0.16, lage: 0.55, locker: 0.008)
    ..begleite(akk, const ['1:.4@.4 2.5:.3@.3 3:.4@.42'], takt: 3, v: 0.4)
    ..begleite(mitte, const ['0:.9@.36 1:.4 1.5:.4 2:.4 3:.4'], takt: 13, v: 0.36)
    ..begleite(akk, const ['1:.4@.4 2.5:.3@.3 3:.4@.42'], takt: 21, v: 0.38)
    ..begleite(akk, const ['0:.4 1:.4@.44 1.5:.3 2.5:.3@.34 3:.4@.44'], takt: 31, v: 0.36)
    ..begleite('Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 Bb3+D4+G4 A3+C4+F4', const ['0:.4 1:.4@.44 1.5:.3 2.5:.3@.34 3:.4@.44'], takt: 41, v: 0.36);
  p.stimme('akkordeon', klang: akkordeon, pegel: -26, hall: 0.26, lage: -0.6, locker: 0.012)
    ..begleite(mitte, const ['0:3.8@.4'], takt: 13, v: 0.4)
    ..begleite(akk, const ['0:1.9@.42 2:1.9@.4'], takt: 31, v: 0.42)
    ..begleite('Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 Bb3+D4+G4 A3+C4+F4', const ['0:3.8@.4'], takt: 41, v: 0.4);
  p.stimme('bass', klang: kontrabass, pegel: -20.5, hall: 0.12, lage: 0, locker: 0.008)
    ..spiele(bass, takt: 3, v: 0.6)
    ..spiele(bassMitte, takt: 13, v: 0.6)
    ..spiele(bass, takt: 21, v: 0.58)
    ..spiele(bass, takt: 31, v: 0.64)
    ..spiele('Bb1:1.5 F2:.5 Bb2:1 F2:1 | F2:1.5 C2:.5 A2:1 F2:1 | G2:1.5 D2:.5 Bb2:1 G2:1 | C2:1.5 G2:.5 C3:1 G2:1 | G2:2 C2:2 | F2:4 | F2:1 r:3 | r:4 |', takt: 41, v: 0.6);
  p.stimme('besen', klang: besenTipp, pegel: -27.5, hall: 0.12, lage: 0.3, locker: 0.006)
    ..muster('3.62.364', takt: 3, anzahl: 8)
    ..muster('3.62.364', takt: 13, anzahl: 16)
    ..muster('4.73.475', takt: 31, anzahl: 8)
    ..muster('3.62.364', takt: 41, anzahl: 5);
  p.stimme('rand', klang: randschlag, pegel: -29, hall: 0.14, lage: -0.2, locker: 0.004)
    ..muster('..5...5.', takt: 13, anzahl: 8)
    ..muster('..6...65', takt: 31, anzahl: 8);
  return p;
}

/// „Nummer vier“, d-Moll auf Zehenspitzen: Drei steigen die Leiter hinauf und
/// fliegen, jeder mit seinem Instrument. Der Vierte ist eine Spieluhr. Er geht
/// eine Sprosse vor und eine zurück, und wenn er endlich oben steht, hält das
/// ganze Orchester die Luft an. Er überlegt noch.
Partitur nummerVier() {
  final p = Partitur(tempo: 84, zaehler: 4, takte: 42, raum: Raum.zimmer, samen: 1904, glanz: 0.5);
  const gang = 'D3:.5 r:.5 A3:.5 r:.5 F3:.5 r:.5 A3:.5 r:.5 |';
  final zehen = p.stimme('zehen', klang: pizzicato, pegel: -21.5, hall: 0.24, lage: -0.2, locker: 0.012);
  const wege = [gang, 'C3:.5 r:.5 G3:.5 r:.5 E3:.5 r:.5 G3:.5 r:.5 |', 'Bb2:.5 r:.5 F3:.5 r:.5 D3:.5 r:.5 F3:.5 r:.5 |', 'A2:.5 r:.5 E3:.5 r:.5 C#3:.5 r:.5 E3:.5 r:.5 |'];
  for (var t = 1; t <= 36; t++) {
    // Oben auf der Kante hört auch das Tapsen auf.
    if (t == 33 || t == 34) continue;
    zehen.spiele(wege[(t - 1) % 4], takt: t, v: t <= 4 ? 0.34 : 0.42);
  }
  // Einer, der hinaufgeht und fliegt.
  const flug = 'D4:.5 E4:.5 F4:.5 G4:.5 A4:.5 Bb4:.5 C5:.5 D5:.5 | r:1 F5:.5 A5:.5 G5:1.5 E5:.5 | F5:1 D5:.5 F5:.5 Bb5:2 | A5:3 r:1 |';
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.4, lage: -0.5, locker: 0.012).spiele(flug, takt: 5, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.36, lage: 0.5, locker: 0.012).spiele(flug, takt: 9, v: 0.48);
  p.stimme('vibraphon', klang: vibraphon, pegel: -21.5, hall: 0.4, lage: 0.1, locker: 0.01).spiele(flug, takt: 13, v: 0.46);
  p.stimme('vierter', klang: spieluhr, pegel: -22, hall: 0.36, lage: 0.25, locker: 0.02)
    ..spiele('D4:1 E4:1 r:2 | r:1 E4:.5 D4:.5 r:2 | D4:.5 E4:.5 F4:1 r:2 | F4:.5 E4:.5 D4:1 r:2 |', takt: 17, v: 0.46)
    ..spiele('D4:.5 E4:.5 F4:.5 G4:.5 A4:1 r:1 | r:2 A4:.5 G4:.5 F4:1 | r:4 | D4:.5 E4:.5 F4:.5 G4:.5 A4:.5 Bb4:1.5 |', takt: 21, v: 0.48)
    ..spiele('Bb4:.5 A4:.5 G4:.5 F4:.5 E4:1 r:1 | r:4 | r:2 D4:1 E4:1 | F4:1 G4:1 r:2 |', takt: 25, v: 0.44)
    ..spiele('D4:.5 E4:.5 F4:.5 G4:.5 A4:.5 Bb4:.5 C5:1 | r:4 | C5:.5 Bb4:.5 C5:1 r:2 | C#5:4 |', takt: 29, v: 0.5)
    // Oben. Er sieht hinunter.
    ..spiele('r:4 | r:2 C#5:.5 C5:.5 Bb4:1 | A4:1 G4:1 F4:1 E4:1 | D4:3 r:1 |', takt: 33, v: 0.42)
    ..spiele('r:4 | r:4 | D4:1 E4:1 r:2 | r:4 |', takt: 37, v: 0.36);
  p.stimme('celesta', klang: celesta, pegel: -27, hall: 0.5, lage: 0.6, locker: 0.02)
    ..spiele('r:3 A5:1 | r:4 | r:3 F5:1 | r:3 E5:1 |', takt: 17, v: 0.36)
    ..spiele('r:3 A5:1 | r:4 | r:3 D5:1 | r:4 |', takt: 25, v: 0.36);
  // Die anderen drei rufen von weit weg: Hier!
  p.stimme('rufe', linie: LinienArt.altflote, pegel: -27, hall: 0.6, lage: -0.7, locker: 0.02)
    ..spiele('r:2 A5:.5 F5:1.5 | r:4 | r:4 | r:2 A5:.5 F5:1.5 |', takt: 22, v: 0.4)
    ..spiele('r:1 A5:.5 F5:1.5 r:1 | r:4 |', takt: 30, v: 0.42)
    ..spiele('r:1 A5:.5 F5:2.5 |', takt: 38, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.44, lage: 0)
    ..begleite('A3+D4+F4 G3+C4+E4 F3+Bb3+D4 A3+C#4+E4', const ['0:3.9@.3'], takt: 13, v: 0.32)
    ..begleite('A3+D4+F4 r F3+Bb3+D4 A3+C#4+E4 A3+D4+F4 G3+C4+E4 F3+Bb3+D4 G3+Bb3+E4', const ['0:3.9@.32'], takt: 17, v: 0.34)
    ..begleite('A3+D4+F4 G3+C4+E4 F3+Bb3+D4 A3+C#4+E4 A3+D4+F4 G3+C4+E4 G3+Bb3+E4 A3+C#4+G4', const ['0:3.9@.34'], takt: 25, v: 0.36)
    ..begleite('r r F3+Bb3+D4 A3+D4+F4', const ['0:3.9@.3'], takt: 33, v: 0.3)
    ..spiele('D3+A3+D4:4 | r:4 | A3+D4+F4:4 | D3+A3+E4:4 |', takt: 37, v: 0.28);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.2, lage: 0, locker: 0.01)
    ..spiele('D2:4 | C2:4 | Bb1:4 | A1:4 | D2:4 | C2:4 | Bb1:4 | A1:4 |', takt: 9, v: 0.42)
    ..spiele('D2:4 | C2:4 | Bb1:4 | A1:4 | D2:4 | C2:4 | Bb1:4 | C2:4 |', takt: 17, v: 0.44)
    ..spiele('D2:4 | C2:4 | Bb1:4 | A1:4 | D2:4 | C2:4 | G1:4 | A1:4 |', takt: 25, v: 0.46)
    ..spiele('Bb1:4 | D2:4 | D2:4 |', takt: 35, v: 0.4);
  return p;
}

/// „Waldmeister und Zitrone“, ein Walzer in zwei Hälften. Die obere steht in Moll
/// und hört mitten im Atemzug auf, denn da hat jemand geschnitten. Die untere war
/// dreiunddreißig Jahre lang im Kassenhaus eingesperrt. Sie steht in Dur, und mit
/// ihr klingen zwei Münzen.
Partitur waldmeister() {
  final p = Partitur(tempo: 104, zaehler: 3, takte: 58, raum: Raum.zimmer, samen: 1993, glanz: 0.7);
  const oben = 'B4:2 E5:1 | D5:1 B4:1 G4:1 | A4:2 C5:1 | B4:2 r:1 | B4:2 E5:1 | F#5:1 E5:1 C5:1 | B4:1 A4:1 F#4:1 | G4:2 r:1 | E5:2 G5:1 | F#5:1 D5:1 B4:1 | C5:2 E5:1 | B4:2 r:1 | A4:1 B4:1 C5:1 | B4:2 G4:1 | F#4:1 A4:1 C5:1 | B4:3 |';
  const unten = 'B4:2 D5:1 | E5:1 D5:1 B4:1 | C5:2 E5:1 | D5:2 r:1 | B4:2 D5:1 | G5:1 F#5:1 E5:1 | D5:1 B4:1 A4:1 | G4:2 r:1 | E5:2 G5:1 | F#5:1 D5:1 B4:1 | C5:1 E5:1 A5:1 | G5:2 r:1 | A5:1 G5:1 E5:1 | D5:2 B4:1 | C5:1 A4:1 F#4:1 | G4:3 |';
  const akkOben = 'G3+B3+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 G3+B3+E4 A3+C4+E4 A3+B3+D#4 G3+B3+E4 G3+B3+E4 F#3+B3+D4 A3+C4+E4 G3+B3+E4 A3+C4+E4 G3+B3+E4 A3+C4+D#4 A3+B3+D#4';
  const akkUnten = 'G3+B3+D4 G3+B3+E4 G3+C4+E4 F#3+A3+D4 G3+B3+D4 G3+B3+E4 F#3+A3+C4 G3+B3+D4 G3+B3+E4 F#3+B3+D4 A3+C4+E4 G3+B3+D4 G3+C4+E4 G3+B3+D4 F#3+A3+C4 G3+B3+D4';
  const bassOben = 'E2:3 | G2:3 | A2:3 | E2:3 | E2:3 | A2:3 | B1:3 | E2:3 | E2:3 | B1:3 | A1:3 | E2:3 | A1:3 | B1:3 | B1:3 | B1:3 |';
  const bassUnten = 'G2:3 | E2:3 | C2:3 | D2:3 | G2:3 | E2:3 | D2:3 | G2:3 | E2:3 | B1:3 | A1:3 | E2:3 | C2:3 | D2:3 | D2:3 | G1:3 |';
  p.stimme('akkordeon', klang: akkordeon, pegel: -20, hall: 0.3, lage: -0.25, locker: 0.014)
    ..spiele(oben, takt: 3, v: 0.5)
    ..spiele('B4:1 C5:1 B4:1 | G4:2 r:1 | E4:2 G4:1 | A4:2 r:1 | B4:2 G4:1 | B4:2 C5:1 | A4:2 F#4:1 | G4:2 r:1 | G4:2 B4:1 | A4:2 F#4:1 | E4:1 G4:1 C5:1 | B4:2 r:1 | C5:2 C5:1 | B4:2 G4:1 | A4:1 F#4:1 D4:1 | D4:3 |', takt: 39, v: 0.4);
  p.stimme('harfe', klang: harfe, pegel: -23.5, hall: 0.36, lage: 0.3, locker: 0.012)
    ..begleite('G3+B3+E4 G3+B3+E4', const ['1:.8 2:.8'], takt: 1, v: 0.34)
    ..begleite(akkOben, const ['1:.8 2:.8'], takt: 3, v: 0.34)
    ..zerlege('G2+D3+G3+B3+D4 E2+B2+G3+B3+E4 C3+G3+C4+E4+G4 D3+A3+D4+F#4+A4 G2+D3+G3+B3+D4 E2+B2+G3+B3+E4 D3+A3+C4+D4+F#4 G2+D3+G3+B3+D4 E3+B3+E4+G4+B4 B2+F#3+B3+D4+F#4 A2+E3+A3+C4+E4 E3+B3+E4+G4+B4 C3+G3+C4+E4+G4 D3+G3+B3+D4+G4 D3+A3+C4+D4+F#4 G2+D3+G3+B3+D4', '012343', takt: 23, v: 0.34)
    ..begleite(akkUnten, const ['1:.8 2:.8'], takt: 39, v: 0.36)
    ..spiele('G3+D4+B4:3 | r:3 | r:3 | r:3 |', takt: 55, v: 0.34);
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.2, lage: 0, locker: 0.01)
    ..spiele('E2:3 | E2:3 |', takt: 1, v: 0.42)
    ..spiele(bassOben, takt: 3, v: 0.46)
    ..spiele(bassUnten, takt: 23, v: 0.46)
    ..spiele(bassUnten, takt: 39, v: 0.54)
    ..spiele('G1:3 | r:3 | r:3 | r:3 |', takt: 55, v: 0.4);
  // Ein sauberer Schnitt. Danach ist es sehr lange still.
  p.stimme('schere', klang: schere, pegel: -26, hall: 0.2, lage: 0.1).spiele('r:2 A4:1 |', takt: 18, v: 0.7);
  // Zwei Zehner fallen in eine Hand, und das Mädchen am Zaun hat gar nicht geweint.
  p.stimme('muenzen', klang: celesta, pegel: -24, hall: 0.44, lage: 0.35, locker: 0.012)
    ..spiele('D6:3 | r:3 | B5:3 |', takt: 20, v: 0.5)
    ..spiele('r:3 | D6:3 | B5:3 | r:3 |', takt: 55, v: 0.42);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.38, lage: 0.2, locker: 0.014)
    ..spiele(unten, takt: 23, v: 0.52)
    ..spiele(unten, takt: 39, v: 0.56, um: 12);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.4, lage: -0.4, locker: 0.016).spiele(unten, takt: 39, v: 0.5);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23, hall: 0.4, lage: -0.1, locker: 0.018)
    ..spiele('G3:3 | G3:3 | A3:3 | G3:3 | B3:3 | A3:3 | F#3:3 | E3:3 |', takt: 11, v: 0.4)
    ..spiele('D3:3 | E3:3 | E3:3 | F#3:3 | G3:3 | G3:3 | F#3:3 | G3:3 | B3:3 | A3:3 | A3:3 | G3:3 | E3:3 | G3:3 | F#3:3 | G3:3 |', takt: 39, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26.5, hall: 0.44, lage: 0)
    ..begleite(akkUnten, const ['0:2.9@.3'], takt: 23, v: 0.32)
    ..begleite(akkUnten, const ['0:2.9@.4'], takt: 39, v: 0.4)
    ..spiele('G3+B3+D4:3 | G3+B3+D4:3 | r:3 | r:3 |', takt: 55, v: 0.3);
  return p;
}

/// „Von hier“, F-Dur, Abend: die Laternen in den Kastanien, nasse Haare, und oben
/// landet etwas Kleines. Die Leiter geht jetzt langsam. Oben bleibt sie stehen und
/// geht nicht zurück.
Partitur vonHier() {
  final p = Partitur(tempo: 76, zaehler: 4, takte: 42, raum: Raum.saal, samen: 1212, glanz: 0.6);
  const lauf = 'F2+C3+A3+C4+F4 D3+A3+C4+F4+A4 Bb2+F3+Bb3+D4+F4 C3+G3+Bb3+C4+E4 F2+C3+A3+C4+F4 G2+D3+Bb3+D4+G4 C3+G3+Bb3+D4+E4 F2+C3+A3+C4+F4';
  const mitte = 'Bb2+F3+Bb3+D4+F4 F2+C3+A3+C4+F4 G2+D3+Bb3+D4+G4 C3+G3+Bb3+C4+E4 Bb2+F3+Bb3+D4+F4 A2+E3+A3+C#4+G4 G2+D3+Bb3+D4+G4 C3+G3+Bb3+C4+E4';
  const akk = 'A3+C4+F4 A3+D4+F4 Bb3+D4+F4 Bb3+C4+E4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4';
  const akkMitte = 'Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 Bb3+D4+F4 A3+C#4+G4 Bb3+D4+G4 Bb3+C4+E4';
  p.stimme('gitarre', klang: zwirn, pegel: -21, hall: 0.3, lage: -0.3, locker: 0.012)
    ..zerlege('F2+C3+A3+C4+F4 F2+C3+A3+C4+F4', '01234321', takt: 1, v: 0.38)
    ..zerlege(lauf, '01234321', takt: 3, v: 0.4)
    ..zerlege(mitte, '01234321', takt: 13, v: 0.4)
    ..zerlege(lauf, '01234321', takt: 23, v: 0.42)
    ..zerlege('F2+C3+A3+C4+F4 Bb2+F3+Bb3+D4+F4', '01234321', takt: 11, v: 0.36)
    ..zerlege('F2+C3+A3+C4+F4 C3+G3+Bb3+C4+E4', '01234321', takt: 21, v: 0.38)
    ..zerlege('Bb2+F3+Bb3+D4+F4 C3+G3+Bb3+C4+E4 F2+C3+A3+C4+F4', '01234321', takt: 31, v: 0.38)
    ..spiele('F2+C3+A3:4 | r:4 |', takt: 36, v: 0.3);
  p.stimme('vibraphon', klang: vibraphon, pegel: -21, hall: 0.4, lage: 0.3, locker: 0.014)
    ..spiele(_sommer, takt: 3, v: 0.46)
    ..spiele('r:2 F4+A4:2 | r:2 D4+F4:2 |', takt: 11, v: 0.36)
    ..spiele(_sommer, takt: 23, v: 0.42, um: -12);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.4, lage: -0.15, locker: 0.02)
    ..spiele(_wiese, takt: 13, v: 0.5, um: -12)
    ..spiele('A3:2 C4:2 | A3:4 | D4:2 Bb3:2 | C4:3 r:1 | A3:2 C4:2 | Bb3:2 G3:2 | Bb3:2 C4:2 | A3:3 r:1 | F3:2 D3:2 | E3:2 G3:2 | F3:4 |', takt: 23, v: 0.44);
  // Der Kleine. Am Abend fliegt er schon, als hätte er nie etwas anderes getan.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -22, hall: 0.5, lage: 0.45, locker: 0.016)
    ..spiele('F4:.5 G4:.5 A4:.5 Bb4:.5 C5:.5 D5:.5 E5:.5 F5:.5 | r:1 A5:.5 C6:.5 Bb5:1 G5:1 |', takt: 21, v: 0.46)
    ..spiele('A5:3 F5:1 | A5:2 F5:2 | r:2 D5:1 F5:1 | G5:2 E5:2 | r:2 A5:1 C6:1 | Bb5:3 r:1 | G5:1 E5:1 D5:1 E5:1 | F5:3 r:1 |', takt: 23, v: 0.44);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -25.5, hall: 0.46, lage: 0)
    ..begleite(akk, const ['0:3.9@.3'], takt: 3, v: 0.32)
    ..begleite('A3+C4+F4 Bb3+D4+F4', const ['0:3.9@.3'], takt: 11, v: 0.32)
    ..begleite(akkMitte, const ['0:3.9@.36'], takt: 13, v: 0.38)
    ..begleite('A3+C4+F4 Bb3+C4+E4', const ['0:3.9@.36'], takt: 21, v: 0.36)
    ..begleite(akk, const ['0:3.9@.42'], takt: 23, v: 0.42)
    ..begleite('Bb3+D4+F4 Bb3+C4+E4 A3+C4+F4 A3+C4+F4', const ['0:3.9@.34'], takt: 31, v: 0.34)
    ..spiele('A3+C4+F4:4 | A3+C4+G4:4 | r:4 |', takt: 38, v: 0.26);
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.18, lage: 0.05, locker: 0.01)
      .spiele('F2:4 | D2:4 | Bb1:4 | C2:4 | F2:4 | G2:4 | C2:4 | F2:4 | F2:4 | Bb1:4 | Bb1:4 | F2:4 | G2:4 | C2:4 | Bb1:4 | A1:4 | G1:4 | C2:4 | F2:4 | C2:4 | F2:4 | D2:4 | Bb1:4 | C2:4 | F2:4 | G2:4 | C2:4 | F2:4 | Bb1:4 | C2:4 | F2:4 |', takt: 3, v: 0.5);
  // Zuletzt noch einmal die Leiter, eine Sprosse je Schlag. Bis an die Kante.
  p.stimme('sprossen', klang: celesta, pegel: -25, hall: 0.5, lage: 0.1, locker: 0.02)
    ..spiele('F4:.5 G4:.5 A4:.5 Bb4:.5 C5:.5 D5:.5 E5:.5 F5:.5 |', takt: 11, v: 0.34)
    ..spiele('F4:1 G4:1 A4:1 Bb4:1 | C5:1 D5:1 E5:2 | r:4 | F5:4 |', takt: 34, v: 0.38);
  p.stimme('besen', klang: besenKreis, pegel: -31, hall: 0.2, lage: 0.2).spiele('A4:4 | A4:4 | A4:4 | A4:4 | A4:4 | A4:4 | A4:4 | A4:4 |', takt: 23, v: 0.4);
  return p;
}

/// Was aus Bibis Verstärker kommt, sobald er wieder darf: das Sommerstück als
/// Marsch für drei Bläser und ein Akkordeon, zu schnell und viel zu gut gelaunt.
Partitur kioskband() {
  final p = Partitur(tempo: 138, zaehler: 4, takte: 32, raum: Raum.zimmer, samen: 1975, glanz: 1.5);
  const akk = 'A3+C4+F4 A3+C4+F4/Bb3+C4+E4 A3+D4+F4/Bb3+D4+G4 A3+C4+F4/Bb3+C4+E4 A3+C4+F4 Bb3+D4+G4 A3+C4+F4/Bb3+C4+E4 A3+C4+F4';
  const mitte = 'Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 Bb3+D4+F4 A3+C#4+G4 Bb3+D4+G4 Bb3+C4+E4';
  const bass = 'F2:1 r:1 C2:1 r:1 | F2:1 r:1 C2:1 r:1 | D2:1 r:1 G2:1 r:1 | F2:1 r:1 C2:1 r:1 | F2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | F2:1 r:1 C2:1 r:1 | F2:1 C2:1 F2:1 r:1 |';
  const bassMitte = 'Bb1:1 r:1 F2:1 r:1 | F2:1 r:1 C2:1 r:1 | G2:1 r:1 D2:1 r:1 | C2:1 r:1 G2:1 r:1 | Bb1:1 r:1 F2:1 r:1 | A1:1 r:1 E2:1 r:1 | G2:1 r:1 D2:1 r:1 | C2:1 D2:1 E2:1 r:1 |';
  p.stimme('trompete', klang: blech, pegel: -18, hall: 0.08, locker: 0.012)
    ..spiele(_sommer, takt: 1, v: 0.62)
    ..spiele(_wiese, takt: 9, v: 0.64)
    ..spiele(_sommer, takt: 17, v: 0.66)
    ..spiele(_sommer, takt: 25, v: 0.7);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.08, locker: 0.012)
    ..spiele('A4:2 F4:2 | F4:2 E4:2 | F4:2 G4:2 | A4:1 F4:.5 A4:.5 Bb4:1 G4:1 | A4:2 C5:2 | Bb4:2 G4:2 | A4:2 E4:2 | F4:1 A4:.5 C5:.5 F5:1 r:1 |', takt: 17, v: 0.5, um: 12)
    ..spiele('A4:2 F4:2 | F4:2 E4:2 | F4:2 G4:2 | A4:1 F4:.5 A4:.5 Bb4:1 G4:1 | A4:2 C5:2 | Bb4:2 G4:2 | A4:2 E4:2 | F4:1 A4:.5 C5:.5 F5:1 r:1 |', takt: 25, v: 0.54, um: 12);
  p.stimme('akkordeon', klang: akkordeon, pegel: -21, hall: 0.08, locker: 0.01)
    ..begleite(akk, const ['1:.45 3:.45'], takt: 1, v: 0.5)
    ..begleite(mitte, const ['1:.45 1.5:.3 3:.45'], takt: 9, v: 0.5)
    ..begleite(akk, const ['1:.45 3:.45'], takt: 17, v: 0.5)
    ..begleite(akk, const ['1:.45 1.5:.3 3:.45 3.5:.3'], takt: 25, v: 0.54);
  p.stimme('tuba', klang: blech, pegel: -19.5, hall: 0.05, locker: 0.01)
    ..spiele(bass, takt: 1, v: 0.6)
    ..spiele(bassMitte, takt: 9, v: 0.6)
    ..spiele(bass, takt: 17, v: 0.6)
    ..spiele(bass, takt: 25, v: 0.64);
  p.stimme('trommel', klang: randschlag, pegel: -25, hall: 0.06, locker: 0.004)
    ..muster('..6...6.', takt: 1, anzahl: 24)
    ..muster('..6.4.66', takt: 25, anzahl: 8);
  p.stimme('becken', klang: hihat, pegel: -29, hall: 0.06, locker: 0.004).muster('.4.4.4.4', takt: 9, anzahl: 24);
  return p;
}
