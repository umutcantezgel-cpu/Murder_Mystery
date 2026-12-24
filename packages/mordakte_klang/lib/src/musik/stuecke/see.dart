import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Eine Augustnacht auf dem See. Alle vier Stücke haben dieselbe Melodie, und sie
// ist in der Mitte durchgeschnitten: Die erste Stimme lässt Lücken, in die genau
// die zweite passt. Am Abend spielt nur die erste. Im Dunkeln antwortet jemand,
// aber auf etwas anderes. Erst im Ruderboot singen beide, und am Morgen alle.
// Alles ist für dieses Spiel geschrieben.

// Die obere Hälfte.
const _oben = 'B4:2 E5:1 D5:3 | r:5 B4:1 | C5:2 B4:1 A4:3 | r:5 A4:1 | B4:2 E5:1 D5:2 G5:1 | F#5:2 E5:1 D5:2 B4:1 | C5:2 A4:1 B4:2 G4:1 | A4:5 r:1 |';
const _obenHeim = 'B4:2 E5:1 D5:3 | r:5 D5:1 | E5:2 D5:1 C5:3 | r:5 C5:1 | B4:2 D5:1 G5:2 B5:1 | A5:2 G5:1 E5:2 C5:1 | B4:2 D5:1 A4:2 B4:1 | G4:5 r:1 |';
// Die untere Hälfte.
const _unten = 'r:5 B4:1 | G4:2 C5:1 B4:3 | r:5 G4:1 | F#4:2 G4:1 F#4:2 r:1 | G4:2 C5:1 B4:2 B4:1 | A4:2 G4:1 F#4:2 G4:1 | A4:2 F#4:1 G4:2 E4:1 | F#4:5 r:1 |';
const _untenHeim = 'r:6 | G4:2 C5:1 B4:3 | r:6 | G4:2 A4:1 E4:2 E4:1 | G4:2 B4:1 B4:2 D5:1 | C5:2 B4:1 G4:2 E4:1 | G4:2 B4:1 F#4:2 F#4:1 | G4:5 r:1 |';

const _akk = 'G3+B3+D4 G3+B3+E4 A3+C4+E4 F#3+A3+D4 G3+B3+D4 F#3+A3+D4 A3+C4+E4/G3+B3+E4 F#3+C4+D4';
const _akkHeim = 'G3+B3+D4 G3+B3+E4 G3+C4+E4 A3+C4+E4 G3+B3+D4 G3+C4+E4 G3+B3+D4/F#3+C4+D4 G3+B3+D4';
const _bass = 'G2:3 D2:3 | E2:3 B1:3 | A1:3 E2:3 | D2:3 A1:3 | G2:3 D2:3 | D2:3 F#2:3 | A1:3 E2:3 | D2:3 D2:3 |';
const _bassHeim = 'G2:3 D2:3 | E2:3 B1:3 | C2:3 G2:3 | A1:3 E2:3 | D2:3 G2:3 | C2:3 A1:3 | D2:3 D2:3 | G1:3 D2:3 |';

/// „Windstille“, G-Dur, sechs Achtel: Lampions, Kakao, und unter allem läuft
/// Herr Müller. Die Melodie hört nach jedem Halbsatz auf und wartet, als käme
/// gleich noch eine zweite Stimme dazu.
Partitur windstille() {
  final p = Partitur(tempo: 152, zaehler: 6, takte: 56, raum: Raum.saal, samen: 1208, glanz: 0.6);
  const wiegt = ['1:.7@.4 2:.6@.34 4:.7@.38 5:.6@.32'];
  const mitte = 'G3+B3+E4 F#3+A3+D4 G3+B3+D4 F#3+A3+D#4 G3+B3+D4 A3+C4+E4 F#3+A3+D#4 G3+B3+E4 G3+B3+E4 A3+C4+E4 F#3+A3+D#4 G3+B3+E4 A3+C4+E4 G3+B3+D4 F#3+C4+D4 F#3+C4+D4';
  p.stimme('bass', klang: pizzicato, pegel: -21, hall: 0.16, lage: -0.05, locker: 0.006)
    ..spiele('G2:3 D2:3 | G2:3 D2:3 | G2:3 D2:3 | D2:3 D2:3 |', takt: 1, v: 0.46)
    ..spiele(_bass, takt: 5, v: 0.52)
    ..spiele(_bassHeim, takt: 13, v: 0.52)
    ..spiele('E2:3 B1:3 | D2:3 A1:3 | G2:3 D2:3 | B1:3 F#2:3 | G2:3 D2:3 | A1:3 E2:3 | B1:3 F#2:3 | E2:3 B1:3 | E2:3 B1:3 | A1:3 E2:3 | B1:3 F#2:3 | E2:3 B1:3 | A1:3 E2:3 | G2:3 D2:3 | D2:3 A1:3 | D2:3 D2:3 |', takt: 21, v: 0.48)
    ..spiele(_bass, takt: 37, v: 0.54)
    ..spiele(_bassHeim, takt: 45, v: 0.54)
    ..spiele('G2:3 D2:3 | G2:3 D2:3 | G2:3 D2:3 | G2:6 |', takt: 53, v: 0.4);
  // Ein Zweizylinder mit guten Manieren.
  p.stimme('maschine', klang: randschlag, pegel: -33, hall: 0.1, lage: -0.25, locker: 0.003).muster('5.3535', takt: 1, anzahl: 54);
  p.stimme('gitarre', klang: zwirn, pegel: -23.5, hall: 0.24, lage: 0.4, locker: 0.01)
    ..begleite('G3+B3+D4 G3+B3+E4 G3+B3+D4 F#3+C4+D4', wiegt, takt: 1)
    ..begleite(_akk, wiegt, takt: 5)
    ..begleite(_akkHeim, wiegt, takt: 13)
    ..begleite(_akk, wiegt, takt: 37)
    ..begleite(_akkHeim, wiegt, takt: 45)
    ..begleite('G3+B3+D4 G3+B3+E4 G3+B3+D4', wiegt, takt: 53);
  p.stimme('akkordeon', klang: akkordeon, pegel: -21, hall: 0.28, lage: -0.3, locker: 0.014)
    ..spiele(_oben, takt: 5, v: 0.5)
    ..spiele(_obenHeim, takt: 13, v: 0.52);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.36, lage: 0.2, locker: 0.014)
    ..spiele(_oben, takt: 37, v: 0.52)
    ..spiele(_obenHeim, takt: 45, v: 0.54);
  p.stimme('akkordeon_leise', klang: akkordeon, pegel: -27, hall: 0.3, lage: -0.4, locker: 0.012)
    ..begleite(_akk, const ['0:5.8@.34'], takt: 37)
    ..begleite(_akkHeim, const ['0:5.8@.34'], takt: 45);
  // Einer fragt, einer antwortet. Beide reden von etwas anderem.
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.32, lage: -0.45, locker: 0.018)
    ..spiele('E3:3 G3:2 B3:1 | A3:3 F#3:3 | G3:2 A3:1 B3:2 C4:1 | B3:5 r:1 |', takt: 21, v: 0.52)
    ..spiele('E3:3 G3:2 B3:1 | C4:3 A3:3 | B3:2 A3:1 G3:2 F#3:1 | E3:5 r:1 |', takt: 29, v: 0.54);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.3, lage: 0.5, locker: 0.012)
    ..spiele('D5:2 C5:1 B4:3 | A4:2 B4:1 G4:3 | F#4:2 G4:1 A4:2 F#4:1 | E4:5 r:1 |', takt: 25, v: 0.48)
    ..spiele('C5:2 B4:1 A4:3 | D5:2 C5:1 B4:3 | A4:2 G4:1 F#4:2 E4:1 | F#4:5 r:1 |', takt: 33, v: 0.48);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.42, lage: 0).begleite(mitte, const ['0:5.8@.34'], takt: 21);
  // Drei Töne. Frau Winter summt sie, und dann wartet sie.
  p.stimme('vibraphon', klang: vibraphon, pegel: -24, hall: 0.44, lage: 0.35, locker: 0.012)
    ..spiele('B4:2 E5:1 D5:3 | r:6 | B4:2 E5:1 D5:3 | r:6 |', takt: 1, v: 0.4)
    ..spiele('r:6 | G4:2 C5:1 B4:3 | r:6 | r:6 |', takt: 37, v: 0.34)
    ..spiele('B4:2 E5:1 D5:3 | r:6 | B4:2 E5:1 D5:3 | r:6 |', takt: 53, v: 0.34);
  p.stimme('lampions', klang: celesta, pegel: -28, hall: 0.5, lage: 0.6, locker: 0.02)
    ..spiele('r:4 G5:1 B5:1 | r:6 | r:4 E5:1 A5:1 | r:6 | r:5 D6:1 | r:6 | r:4 E5:1 B5:1 | r:6 |', takt: 13, v: 0.34)
    ..spiele('r:4 G5:1 B5:1 | r:6 | r:4 E5:1 A5:1 | r:6 | r:5 D6:1 | r:6 | r:4 E5:1 B5:1 | r:6 |', takt: 45, v: 0.36);
  return p;
}

/// „Sechzig“: Die Maschine ist aus, das Licht auch. Jeder Schlag ist eine
/// Sekunde. Bei neun fällt der erste Stern, hinter der Siebenunddreißig fehlt
/// ein Stück, und nach der Sechzig gehen die Lampions an, einer nach dem anderen.
/// Danach fährt das Schiff nicht mehr, und die Nacht hat plötzlich viel Platz.
Partitur sechzig() {
  final p = Partitur(tempo: 60, zaehler: 4, takte: 42, raum: Raum.gewoelbe, samen: 60, glanz: 0.35);
  final zahl = p.stimme('zahl', klang: celesta, pegel: -24, hall: 0.4, lage: 0.05, locker: 0.004);
  const takte = ['E5', 'B4', 'G5', 'B4', 'E5', 'C5', 'G5', 'C5', 'D5', 'B4', 'G5', 'B4', 'D5', 'A4', 'F#5', 'A4'];
  // Die Bandmaschine zählt. Eine Sekunde ist kürzer als die anderen.
  for (var takt = 1; takt <= 15; takt++) {
    final t = [for (var k = 0; k < 4; k++) takte[((takt - 1) % 4) * 4 + k]];
    zahl.spiele(takt == 10 ? '${t[0]}:.58 ${t[1]}:1 ${t[2]}:1 ${t[3]}:1.42 |' : '${t[0]}:1 ${t[1]}:1 ${t[2]}:1 ${t[3]}:1 |', takt: takt, v: 0.4);
  }
  final fallen = p.stimme('fallen', klang: harfe, pegel: -25.5, hall: 0.6, lage: 0.4, locker: 0.004);
  void stern(int takt, double schlag, {double v = 0.42, bool kurz = false}) {
    final r = schlag > 0 ? 'r:$schlag ' : '';
    final rest = 4 - schlag - (kurz ? 0.5 : 1);
    fallen.spiele('$r${kurz ? 'D6:.125 B5:.125 A5:.125 F#5:.125' : 'E6:.125 D6:.125 B5:.125 A5:.125 G5:.125 E5:.125 D5:.125 B4:.125'}${rest > 0 ? ' r:$rest' : ''} |', takt: takt, v: v);
  }

  stern(3, 0);
  stern(6, 1.5, kurz: true, v: 0.34);
  stern(9, 1);
  stern(13, 2, kurz: true);
  stern(14, 0.5, v: 0.36);
  stern(20, 2);
  stern(27, 1, kurz: true);
  stern(33, 2.5);
  stern(39, 1, v: 0.34);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -25.5, hall: 0.5, lage: 0)
    ..begleite('r r r E3+B3 E3+B3 E3+G3+C4 D3+G3+B3 D3+F#3+A3 E3+G3+B3 E3+G3+C4 D3+G3+B3 D3+F#3+A3 E3+A3+C4 F#3+A3+B3 F#3+A3+D#4', const ['0:3.95@.26'], takt: 1)
    ..begleite('G3+B3+E4 G3+B3+E4 G3+B3+E4 G3+C4+E4 A3+C4+E4 A3+D4+F#4 G3+B3+D4 F#3+B3+D4 E3+A3+C4 F#3+A3+D4 G3+B3+E4 G3+C4+E4 A3+C4+E4 F#3+A3+D#4 G3+B3+E4 G3+B3+D4 E3+A3+C4 F#3+A3+B3 G3+B3+E4 E3+G3+C4 E3+A3+C4 F#3+A3+B3', const ['0:3.95@.32'], takt: 16)
    ..begleite('E3+B3+E4 E3+B3+E4', const ['0:3.95@.24'], takt: 38);
  p.stimme('tiefe', klang: bassStreicher, pegel: -26, hall: 0.4, lage: 0)
    ..spiele('E2:4 | E2:4 | E2:4 | E2:4 | E2:4 | C2:4 | G2:4 | D2:4 | E2:4 | C2:4 | G2:4 | D2:4 | A1:4 | B1:4 | B1:4 |', takt: 1, v: 0.34)
    ..spiele('E2:4 | E2:4 | E2:4 | C2:4 | A1:4 | D2:4 | G2:4 | B1:4 | A1:4 | D2:4 | E2:4 | C2:4 | A1:4 | B1:4 | E2:4 | G2:4 | A1:4 | B1:4 | E2:4 | C2:4 | A1:4 | B1:4 | E2:4 | E2:4 |', takt: 16, v: 0.36);
  // Lampion um Lampion, wie Leute, die sich recken.
  p.stimme('vibraphon', klang: vibraphon, pegel: -23, hall: 0.5, lage: 0.25, locker: 0.02)
    ..spiele('E4:.75 G4:.5 B4:.75 E5:.5 G5:.5 B5:1 | r:4 |', takt: 16, v: 0.36)
    ..spiele('r:2 E5:1 B4:1 | r:4 | r:2 G4:1 A4:1 | r:4 | r:3 B4:1 | r:4 | r:2 C5:1 A4:1 | r:4 |', takt: 22, v: 0.3)
    ..spiele('B4:1.5 E5:.5 D5:2 | r:4 | B4:1.5 E5:.5 D5:2 | r:4 | r:4 |', takt: 38, v: 0.28);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.5, lage: 0.3, locker: 0.02)
    ..spiele('B4:1.5 E5:.5 D5:2 | r:4 | C5:1.5 B4:.5 A4:2 | r:4 | B4:1.5 E5:.5 D5:1 G5:1 | F#5:1.5 E5:.5 D5:1 B4:1 | C5:1 A4:1 B4:1 G4:1 | A4:3 r:1 |', takt: 18, v: 0.46)
    ..spiele('B4:1.5 E5:.5 D5:2 | r:4 | C5:1.5 B4:.5 A4:2 | r:4 | B4:1 D5:1 G5:2 | F#5:1.5 E5:.5 B4:2 | C5:1 A4:1 F#4:1 A4:1 | G4:3 r:1 |', takt: 28, v: 0.44);
  // Unten wird geantwortet. Es passt, aber es stimmt nicht.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.46, lage: -0.4, locker: 0.02)
    ..spiele('r:4 | E3:1.5 F#3:.5 G3:2 | r:4 | D3:1.5 E3:.5 F#3:2 | r:4 | B2:4 | r:4 | D3:1 E3:1 F#3:1 r:1 |', takt: 18, v: 0.42)
    ..spiele('r:4 | C3:1.5 D3:.5 E3:2 | r:4 | B2:1.5 C#3:.5 D#3:2 | r:4 | G3:1 F#3:1 E3:2 | r:4 | B2:3 r:1 | E3:4 |', takt: 28, v: 0.42);
  p.stimme('uhr', klang: uhrtick, pegel: -34, hall: 0.2, lage: -0.6, locker: 0.004).muster('4343', takt: 18, anzahl: 20);
  return p;
}

/// „Nur eine Decke“, dieselbe Melodie, langsam und zum ersten Mal ganz. Zwei
/// Riemen, sehr gleichmäßig. Vorn am Bug singen fünf Herren so leise, dass man es
/// auch für den See halten könnte.
Partitur nurEineDecke() {
  final p = Partitur(tempo: 124, zaehler: 6, takte: 54, raum: Raum.saal, samen: 28, glanz: 0.5);
  // Eintauchen, durchziehen, abtropfen.
  p.stimme('riemen', klang: besenKreis, pegel: -30, hall: 0.24, lage: 0.1, locker: 0.006).spiele('A4:2.4 r:3.6 | ' * 52, takt: 1, v: 0.4);
  p.stimme('tropfen', klang: celesta, pegel: -30, hall: 0.5, lage: 0.35, locker: 0.03)
    ..spiele('r:4 B5:1 r:1 | r:6 | r:4 A5:1 G5:1 | r:6 |', takt: 1, v: 0.34)
    ..spiele('r:5 D6:1 | r:6 | r:4 C6:1 A5:1 | r:6 | r:5 G5:1 | r:6 | r:4 B5:1 r:1 | r:6 | r:5 E6:1 | r:6 | r:4 C6:1 G5:1 | r:6 | r:5 B5:1 | r:6 | r:4 D6:1 r:1 | r:6 |', takt: 21, v: 0.34);
  p.stimme('harfe', klang: harfe, pegel: -23.5, hall: 0.36, lage: -0.3, locker: 0.012)
    ..zerlege('G2+D3+G3+B3+D4 E2+B2+E3+G3+B3 G2+D3+G3+B3+D4 D2+A2+D3+F#3+C4', '012343', takt: 1, v: 0.3)
    ..zerlege('G2+D3+G3+B3+D4 E2+B2+E3+G3+B3 A2+E3+A3+C4+E4 D2+A2+D3+F#3+A3 G2+D3+G3+B3+D4 D2+A2+D3+F#3+A3 A2+E3+A3+C4+E4 D2+A2+D3+F#3+C4', '012343', takt: 5, v: 0.34)
    ..zerlege('G2+D3+G3+B3+D4 E2+B2+E3+G3+B3 C3+G3+C4+E4+G4 A2+E3+A3+C4+E4 D3+G3+B3+D4+G4 C3+G3+C4+E4+G4 D2+A2+D3+F#3+C4 G2+D3+G3+B3+D4', '012343', takt: 13, v: 0.34)
    ..zerlege('G2+D3+G3+B3+D4 E2+B2+E3+G3+B3 A2+E3+A3+C4+E4 D2+A2+D3+F#3+A3 G2+D3+G3+B3+D4 D2+A2+D3+F#3+A3 A2+E3+A3+C4+E4 D2+A2+D3+F#3+C4', '012343', takt: 37, v: 0.36)
    ..zerlege('G2+D3+G3+B3+D4 E2+B2+E3+G3+B3 C3+G3+C4+E4+G4 A2+E3+A3+C4+E4 D3+G3+B3+D4+G4 C3+G3+C4+E4+G4 D2+A2+D3+F#3+C4 G2+D3+G3+B3+D4', '012343', takt: 45, v: 0.36)
    ..spiele('G2+D3+B3+G4:6 | r:6 |', takt: 53, v: 0.3);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.4, lage: 0.3, locker: 0.014)
    ..spiele(_oben, takt: 5, v: 0.5)
    ..spiele(_obenHeim, takt: 13, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.38, lage: -0.25, locker: 0.014)
    ..spiele(_unten, takt: 5, v: 0.48)
    ..spiele(_untenHeim, takt: 13, v: 0.5);
  // Fünf Herren in dunkelroten Jacken. Nein, leiser.
  p.stimme('herren', klang: chorUh, pegel: -23, hall: 0.55, lage: -0.55, locker: 0.02)
    ..begleite('E3+G3+C4 G2+D3+B3 A2+E3+C4 D3+F#3+A3 E3+G3+C4 G2+D3+B3 A2+C3+F#3 D3+F#3+A3 E3+G3+C4 G2+D3+B3 A2+E3+C4 E3+G#3+B3 A2+E3+C4 D3+F#3+C4 G2+D3+B3 D3+F#3+C4', const ['0:5.7@.5'], takt: 21)
    ..begleite(_akk, const ['0:5.7@.36'], takt: 37, um: -12)
    ..begleite(_akkHeim, const ['0:5.7@.34'], takt: 45, um: -12);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.4, lage: 0.1, locker: 0.018)
      .spiele('G3:3 C4:2 D4:1 | D4:2 C4:1 B3:3 | C4:3 E4:2 D4:1 | A3:5 r:1 | G3:3 C4:2 D4:1 | D4:2 E4:1 G4:3 | F#4:2 E4:1 C4:2 A3:1 | D4:5 r:1 | E4:3 C4:2 G3:1 | B3:2 D4:1 G4:3 | E4:2 D4:1 C4:2 A3:1 | B3:5 r:1 | C4:3 E4:2 C4:1 | A3:2 D4:1 F#4:3 | G4:3 D4:2 B3:1 | A3:5 r:1 |', takt: 21, v: 0.5);
  // Zwei Leute pfeifen, einer ein bisschen zu tief.
  p.stimme('alma', linie: LinienArt.pfeifen, pegel: -24, hall: 0.44, lage: 0.5, locker: 0.02)
    ..spiele(_oben, takt: 37, v: 0.44)
    ..spiele(_obenHeim, takt: 45, v: 0.44);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.42, lage: -0.35, locker: 0.016)
    ..spiele(_unten, takt: 37, v: 0.48)
    ..spiele(_untenHeim, takt: 45, v: 0.48);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.46, lage: 0)
    ..begleite(_akk, const ['0:5.8@.3'], takt: 5)
    ..begleite(_akkHeim, const ['0:5.8@.32'], takt: 13)
    ..begleite('G3+C4+E4 G3+B3+D4 A3+C4+E4 F#3+A3+D4 G3+C4+E4 G3+B3+D4 F#3+A3+C4 F#3+A3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G#3+B3+E4 A3+C4+E4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4', const ['0:5.8@.34'], takt: 21)
    ..begleite(_akk, const ['0:5.8@.4'], takt: 37)
    ..begleite(_akkHeim, const ['0:5.8@.4'], takt: 45);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.2, lage: 0, locker: 0.01)
    ..spiele('G1:6 | E2:6 | A1:6 | D2:6 | G1:6 | D2:6 | A1:6 | D2:6 | G1:6 | E2:6 | C2:6 | A1:6 | D2:6 | C2:6 | D2:6 | G1:6 |', takt: 5, v: 0.42)
    ..spiele('C2:6 | G1:6 | A1:6 | D2:6 | C2:6 | G1:6 | A1:6 | D2:6 | C2:6 | G1:6 | A1:6 | E2:6 | A1:6 | D2:6 | G1:6 | D2:6 |', takt: 21, v: 0.46)
    ..spiele('G1:6 | E2:6 | A1:6 | D2:6 | G1:6 | D2:6 | A1:6 | D2:6 | G1:6 | E2:6 | C2:6 | A1:6 | D2:6 | C2:6 | D2:6 | G1:6 |', takt: 37, v: 0.46);
  return p;
}

/// „Letzter Halt“: Herr Müller hustet zweimal, schüttelt sich und läuft. Danach
/// haben alle Hunger. Beide Stimmen, ein Tisch für einundzwanzig, und am Ende ein
/// leises „tock“ und die Glocke. Einmal.
Partitur letzterHalt() {
  final p = Partitur(tempo: 188, zaehler: 6, takte: 66, raum: Raum.zimmer, samen: 2010, glanz: 0.9);
  const wiegt = ['1:.6@.42 2:.5@.36 4:.6@.42 5:.5@.36'];
  const haken = 'C4+E4+G4 G3+C4+E4 A3+C4+F4 G3+B3+F4 C4+E4+G4 A3+C4+E4 A3+D4+F#4 G3+B3+D4';
  // Hust. Hust.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -19.5, hall: 0.16, lage: -0.2, locker: 0.01)
    ..spiele('G2:.6 D2:.8 r:4.6 | G2:.6 D2:.8 r:4.6 |', takt: 1, v: 0.7)
    ..spiele('C3:2 E3:1 G3:2 E3:1 | C3:3 r:3 | F3:2 E3:1 D3:2 C3:1 | B2:5 r:1 | C3:2 E3:1 G3:2 B3:1 | A3:3 E3:3 | F#3:2 E3:1 D3:2 F#3:1 | G3:5 r:1 |', takt: 21, v: 0.56)
    ..spiele('C3:2 E3:1 G3:2 E3:1 | C3:3 r:3 | F3:2 E3:1 D3:2 C3:1 | B2:5 r:1 | C3:2 E3:1 G3:2 B3:1 | A3:3 E3:3 | F#3:2 E3:1 D3:2 F#3:1 | G3:5 r:1 |', takt: 29, v: 0.56);
  p.stimme('schuetteln', klang: zitterstreicher, pegel: -25, hall: 0.2, lage: -0.2).spiele('D3+G3:6 | D3+F#3+C4:6 |', takt: 3, v: 0.5);
  p.stimme('bass', klang: pizzicato, pegel: -19.5, hall: 0.12, lage: 0, locker: 0.006)
    ..spiele(_bass, takt: 5, v: 0.62)
    ..spiele(_bassHeim, takt: 13, v: 0.62)
    ..spiele('C2:3 G2:3 | C2:3 E2:3 | F2:3 A1:3 | G1:3 D2:3 | C2:3 G2:3 | A1:3 E2:3 | D2:3 A1:3 | G1:3 D2:3 | C2:3 G2:3 | C2:3 E2:3 | F2:3 A1:3 | G1:3 D2:3 | C2:3 G2:3 | A1:3 E2:3 | D2:3 A1:3 | D2:3 D2:3 |', takt: 21, v: 0.6)
    ..spiele(_bass, takt: 37, v: 0.66)
    ..spiele(_bassHeim, takt: 45, v: 0.66)
    ..spiele(_bassHeim, takt: 53, v: 0.68)
    ..spiele('G1:1 r:5 |', takt: 61, v: 0.6);
  p.stimme('maschine', klang: randschlag, pegel: -29, hall: 0.1, lage: -0.25, locker: 0.003)
    ..muster('6.4646', takt: 5, anzahl: 32)
    ..muster('7.4757', takt: 37, anzahl: 24);
  p.stimme('mandoline', klang: mandoline, pegel: -23.5, hall: 0.16, lage: 0.5, locker: 0.008)
    ..begleite(_akk, wiegt, takt: 5)
    ..begleite(_akkHeim, wiegt, takt: 13)
    ..begleite(_akk, wiegt, takt: 37)
    ..begleite(_akkHeim, wiegt, takt: 45)
    ..begleite(_akkHeim, wiegt, takt: 53);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.22, lage: -0.2, locker: 0.01)
    ..spiele(_oben, takt: 5, v: 0.6)
    ..spiele(_obenHeim, takt: 13, v: 0.6)
    ..spiele(_unten, takt: 37, v: 0.54)
    ..spiele(_untenHeim, takt: 45, v: 0.54)
    ..spiele(_untenHeim, takt: 53, v: 0.58);
  p.stimme('akkordeon', klang: akkordeon, pegel: -22, hall: 0.22, lage: 0.25, locker: 0.012)
    ..spiele(_unten, takt: 5, v: 0.5)
    ..spiele(_untenHeim, takt: 13, v: 0.5)
    ..begleite('$haken C4+E4+G4 G3+C4+E4 A3+C4+F4 G3+B3+F4 C4+E4+G4 A3+C4+E4 A3+D4+F#4 F#3+C4+D4', const ['1:.8@.4 4:.8@.36'], takt: 21)
    ..begleite(_akk, const ['0:5.6@.4'], takt: 37)
    ..begleite(_akkHeim, const ['0:5.6@.42'], takt: 45)
    ..begleite(_akkHeim, const ['0:5.6@.46'], takt: 53);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.26, lage: 0.35, locker: 0.012)
    ..spiele('r:6 | r:3 E5:2 G5:1 | F5:3 A5:3 | G5:5 r:1 | r:6 | r:3 C5:2 E5:1 | D5:3 F#5:3 | G5:5 r:1 |', takt: 29, v: 0.48)
    ..spiele(_oben, takt: 37, v: 0.58, um: 12)
    ..spiele(_obenHeim, takt: 45, v: 0.6, um: 12)
    ..spiele(_obenHeim, takt: 53, v: 0.62, um: 12);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.26, lage: -0.45, locker: 0.014)
    ..spiele(_oben, takt: 37, v: 0.52)
    ..spiele(_obenHeim, takt: 45, v: 0.54)
    ..spiele(_obenHeim, takt: 53, v: 0.58);
  // Einundzwanzig Eier. Sie werden nicht alle gleichzeitig geklopft.
  p.stimme('loeffel', klang: celesta, pegel: -27, hall: 0.24, lage: 0.6, locker: 0.02)
    ..spiele('r:2 G5:1 r:2 G5:1 | r:6 | r:2 F5:1 r:3 | r:5 D6:1 | r:2 G5:1 r:2 E5:1 | r:6 | r:2 A5:1 r:3 | r:5 B5:1 |', takt: 21, v: 0.44)
    ..spiele('r:5 B5:1 | r:6 | r:5 C6:1 | r:2 E6:1 r:3 | r:5 B5:1 | r:6 | r:5 D6:1 | r:6 |', takt: 45, v: 0.4)
    ..spiele('r:5 B5:1 | r:6 | r:5 C6:1 | r:2 E6:1 r:3 | r:5 B5:1 | r:6 | r:5 D6:1 | r:6 |', takt: 53, v: 0.44);
  p.stimme('tock', klang: randschlag, pegel: -23, hall: 0.2, lage: 0).spiele('r:6 | A4:1 r:5 |', takt: 61, v: 0.7);
  p.stimme('glocke', klang: glockeRohr, pegel: -23, hall: 0.4, lage: 0.2).spiele('G5:6 |', takt: 63, v: 0.5);
  return p;
}
