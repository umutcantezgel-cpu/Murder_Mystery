import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Ein Dienstag im September. Alles kommt aus vier Tönen, und das sind die des
// Pausengongs: G, C, A, D. Zu Hause wäre C, aber jede Zeile hört auf D auf, knapp
// daneben. Schwache Sterne sieht man nur, wenn man danebenschaut. Erst wenn der
// Brief ganz ist, kommt der eine Ton, der fehlt. Alles ist für dieses Spiel
// geschrieben.

const _klasse =
    'G4:1 C5:1 A4:1 D5:1 | C5:.5 B4:.5 A4:.5 G4:.5 E4:2 | G4:1 C5:1 A4:1 D5:1 | E5:.5 D5:.5 C5:.5 E5:.5 D5:2 | F5:1 E5:.5 D5:.5 C5:1 A4:1 | G4:1 C5:.5 E5:.5 D5:2 | F4:.5 A4:.5 C5:.5 A4:.5 G4:1 E4:1 | F4:1 E4:.5 F4:.5 D4:2 |';
const _klasseHeim =
    'G4:1 C5:1 A4:1 D5:1 | C5:.5 B4:.5 A4:.5 G4:.5 E4:2 | G4:1 C5:1 A4:1 D5:1 | E5:.5 F5:.5 G5:.5 E5:.5 D5:2 | F5:1 G5:.5 F5:.5 E5:1 C5:1 | A5:1 G5:.5 E5:.5 D5:1 G4:1 | F4:.5 A4:.5 C5:.5 D5:.5 E5:1 C5:1 | F5:.5 E5:.5 D5:.5 B4:.5 C5:2 |';
const _akk = 'E3+G3+C4/F3+A3+D4 A3+C4+E4/G3+C4+E4 E3+G3+C4/F3+A3+D4 E3+G3+C4/G3+B3+D4 F3+A3+C4/A3+C4+E4 G3+C4+E4/G3+B3+D4 F3+A3+C4/E3+G3+C4 D3+F3+A3/F3+G3+B3';
const _akkHeim = 'E3+G3+C4/F3+A3+D4 A3+C4+E4/G3+C4+E4 E3+G3+C4/F3+A3+D4 E3+G3+C4/G3+B3+D4 F3+A3+C4/A3+C4+E4 F3+A3+C4/G3+B3+D4 F3+A3+C4/G3+C4+E4 F3+G3+B3/E3+G3+C4';
const _bass = 'C2:1 G2:1 F2:1 D2:1 | A2:1 E2:1 C2:1 G2:1 | C2:1 G2:1 F2:1 D2:1 | C2:1 E2:1 G2:1 G1:1 | F2:1 C2:1 A1:1 E2:1 | G2:1 E2:1 G2:1 G1:1 | F2:1 A1:1 C2:1 E2:1 | D2:1 F2:1 G2:1 G1:1 |';
const _bassHeim = 'C2:1 G2:1 F2:1 D2:1 | A2:1 E2:1 C2:1 G2:1 | C2:1 G2:1 F2:1 D2:1 | C2:1 E2:1 G2:1 G1:1 | F2:1 C2:1 A1:1 E2:1 | F2:1 D2:1 G2:1 B1:1 | F2:1 A1:1 C2:1 E2:1 | G2:1 G1:1 C2:2 |';

// Vorn fragt einer, und hinten sitzen achtundzwanzig.
const _frage = 'C3:1 E3:.5 G3:.5 A3:1 G3:1 | F3:.5 E3:.5 F3:.5 A3:.5 G3:2 |';
const _frageZwei = 'D3:1 F3:.5 A3:.5 C4:1 B3:1 | A3:.5 G3:.5 F3:.5 E3:.5 D3:2 |';
const _antwort = 'r:.5 G4:.5 C5:.5 C5:.5 A4:1 D5:1 | C5:.5 D5:.5 B4:.5 C5:.5 D5:2 |';
const _antwortHeim = 'r:.5 A4:.5 D5:.5 D5:.5 C5:1 F5:1 | E5:.5 F5:.5 D5:.5 B4:.5 C5:2 |';

/// „Klasse sieben b“, C-Dur, das fast eines ist: Vorn stellt ein Fagott eine
/// Frage. Danach kommen zwei Takte, in denen sehr laut keiner antwortet.
Partitur siebenB() {
  final p = Partitur(tempo: 106, zaehler: 4, takte: 56, raum: Raum.zimmer, samen: 728, glanz: 0.85);
  const hopst = ['.5:.3@.4 1.5:.3@.36 2.5:.3@.4 3.5:.3@.36'];
  p.stimme('bass', klang: pizzicato, pegel: -20, hall: 0.12, lage: 0, locker: 0.006)
    ..spiele('C2:1 r:1 F2:1 r:1 | A2:1 r:1 G2:1 r:1 | C2:1 r:1 F2:1 r:1 | G2:1 r:1 G1:1 r:1 |', takt: 1, v: 0.5)
    ..spiele(_bass, takt: 5, v: 0.58)
    ..spiele('C2:1 r:1 F2:1 G2:1 | D2:1 F2:1 G2:2 | r:4 | r:2 G1:1 r:1 | D2:1 r:1 A2:1 G2:1 | F2:1 E2:1 D2:2 | r:4 | r:2 G1:1 r:1 |', takt: 13, v: 0.52)
    ..spiele(_bass, takt: 21, v: 0.6)
    ..spiele('A1:2 E2:2 | F2:2 C2:2 | D2:2 A1:2 | E2:2 E1:2 | A1:2 E2:2 | F2:2 D2:2 | B1:2 E2:2 | G2:2 G1:2 |', takt: 29, v: 0.46)
    ..spiele('C2:1 r:1 F2:1 G2:1 | D2:1 F2:1 G2:2 | r:4 | r:2 G1:1 r:1 | D2:1 r:1 A2:1 G2:1 | F2:1 E2:1 D2:2 | r:4 | r:2 G1:1 r:1 |', takt: 37, v: 0.52)
    ..spiele(_bass, takt: 45, v: 0.62)
    ..spiele('C2:1 r:1 F2:1 r:1 | A2:1 r:1 G2:1 r:1 | C2:1 r:1 F2:1 r:1 | G2:1 r:3 |', takt: 53, v: 0.44);
  // Das Klavier im Musikraum. Es steht nie da, wo Frau Yildiz es sucht.
  p.stimme('klavier', klang: barklavier, pegel: -24, hall: 0.18, lage: 0.35, locker: 0.008)
    ..begleite(_akk, hopst, takt: 5)
    ..begleite(_akk, hopst, takt: 21)
    ..begleite('A3+C4+E4 A3+C4+F4 A3+D4+F4 G#3+B3+E4 A3+C4+E4 A3+C4+F4/A3+D4+F4 A3+D4+F4/G#3+D4+E4 G3+C4+D4/G3+B3+D4', const ['0:1.8@.3 2:1.8@.28'], takt: 29)
    ..begleite(_akk, hopst, takt: 45);
  p.stimme('gong', klang: glockeRohr, pegel: -26, hall: 0.4, lage: -0.3, locker: 0.004)
    ..spiele('G4:1 C5:1 A4:1 D5:1 | r:4 | r:4 | r:4 |', takt: 1, v: 0.4)
    ..spiele('r:4 | G4:1 C5:1 A4:1 D5:1 | r:4 | r:4 |', takt: 53, v: 0.34);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.22, lage: -0.25, locker: 0.012)
    ..spiele(_klasse, takt: 5, v: 0.56)
    ..spiele('E5:2 C5:1 A4:1 | C5:2 A4:2 | D5:1 E5:.5 F5:.5 E5:1 D5:1 | B4:3 r:1 | E5:2 C5:1 E5:1 | A5:1.5 F5:.5 D5:2 | F5:1 D5:1 B4:1 G#4:1 | C5:1 B4:1 D5:2 |', takt: 29, v: 0.5)
    ..spiele(_klasse, takt: 45, v: 0.58);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -19.5, hall: 0.2, lage: 0.1, locker: 0.012)
    ..spiele(_frage, takt: 13, v: 0.6)
    ..spiele(_frageZwei, takt: 17, v: 0.6)
    ..spiele(_frage, takt: 37, v: 0.6)
    ..spiele(_frageZwei, takt: 41, v: 0.62);
  // Niemand hat etwas gesagt. Es ist nur jemandem der Stift heruntergefallen.
  p.stimme('stift', klang: randschlag, pegel: -29, hall: 0.24, lage: 0.6, locker: 0.004)
    ..spiele('r:2.5 A4:.5 A4:.25 A4:.25 r:.5 | r:4 |', takt: 15, v: 0.5)
    ..spiele('r:4 | A4:.5 r:3.5 |', takt: 19, v: 0.44)
    ..spiele('r:1.5 A4:.5 r:2 | r:4 |', takt: 39, v: 0.5);
  p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.18, lage: -0.55, locker: 0.003)
    ..muster('4.3.4.3.', takt: 15, anzahl: 2)
    ..muster('4.3.4.3.', takt: 19, anzahl: 2)
    ..muster('4.3.4.3.', takt: 39, anzahl: 2)
    ..muster('4.3.4.3.', takt: 43, anzahl: 2);
  // Beim zweiten Mal hätte sich beinahe jemand verraten.
  p.stimme('kichern', klang: pizzicato, pegel: -25, hall: 0.2, lage: -0.5, locker: 0.01).spiele('r:.5 G4:.5 C5:.5 r:.5 r:2 | r:4 |', takt: 43, v: 0.44);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.26, lage: 0.25, locker: 0.014)
    ..spiele(_klasse, takt: 21, v: 0.54)
    ..spiele('r:4 | E5:1 A5:1 G5:1 E5:1 | r:4 | G5:.5 F5:.5 E5:.5 G5:.5 F5:2 | r:4 | E5:1 G5:.5 C6:.5 B5:2 | r:4 | A5:1 G5:.5 A5:.5 F5:2 |', takt: 45, v: 0.46);
  p.stimme('spielsachen', klang: celesta, pegel: -26.5, hall: 0.3, lage: 0.55, locker: 0.012)
    ..spiele('r:3 D5:.5 F5:.5 | r:2 C6:1 r:1 | r:3 F5:.5 A5:.5 | r:2 G5:.5 B5:.5 r:1 | r:3 E5:.5 C6:.5 | r:2 B5:1 r:1 | r:3 G5:.5 E5:.5 | r:2 F5:.5 B5:.5 r:1 |', takt: 21, v: 0.42)
    ..spiele('r:3 D5:.5 F5:.5 | r:2 C6:1 r:1 | r:3 F5:.5 A5:.5 | r:2 G5:.5 B5:.5 r:1 | r:3 E5:.5 C6:.5 | r:2 B5:1 r:1 | r:3 G5:.5 E5:.5 | r:2 F5:.5 B5:.5 r:1 |', takt: 45, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.3, lage: -0.35, locker: 0.018).spiele('A2:2 C3:2 | F3:2 E3:2 | D3:2 F3:2 | E3:3 r:1 | A2:2 C3:2 | F3:2 A3:2 | B3:2 G#3:2 | G3:4 |', takt: 29, v: 0.46);
  p.stimme('besen', klang: besenTipp, pegel: -28, hall: 0.12, lage: -0.15, locker: 0.004)
    ..muster('..4...4.', takt: 1, anzahl: 4)
    ..muster('5.4.5.43', takt: 5, anzahl: 8)
    ..muster('5.4.5.43', takt: 13, anzahl: 2)
    ..muster('5.4.5.43', takt: 17, anzahl: 2)
    ..muster('5.4.5.43', takt: 21, anzahl: 8)
    ..muster('5.4.5.43', takt: 37, anzahl: 2)
    ..muster('5.4.5.43', takt: 41, anzahl: 2)
    ..muster('5.4.6.44', takt: 45, anzahl: 8)
    ..muster('..4...4.', takt: 53, anzahl: 3);
  return p;
}

/// „Dreizehn Sprossen“: Über dem Schulhof steht seit achtunddreißig Jahren
/// derselbe Abend. Die Harfe steigt hinauf, und jede Zeile landet einen Schritt
/// neben dem Ton, auf den sie zielt.
Partitur dreizehnSprossen() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 38, raum: Raum.gewoelbe, samen: 1338, glanz: 0.4);
  const klang = 'C3+G3+D4 A2+G3+C4 F2+C3+E4 G2+D3+C4';
  // Dreizehn Töne bis zur Luke.
  p.stimme('leiter', klang: harfe, pegel: -24, hall: 0.42, lage: -0.2, locker: 0.012)
    ..spiele('C3:.5 D3:.5 E3:.5 G3:.5 A3:.5 C4:.5 D4:.5 E4:.5 | G4:.5 A4:.5 C5:.5 D5:.5 E5:2 |', takt: 1, v: 0.36)
    ..zerlege('C3+G3+C4+D4+G4 A2+E3+A3+C4+G4 F2+C3+F3+A3+E4 G2+D3+G3+B3+D4 C3+G3+C4+D4+G4 A2+E3+A3+C4+G4 D3+A3+C4+F4+A4 G2+D3+G3+B3+C4', '01234.3.', takt: 5, v: 0.3)
    ..zerlege('A2+E3+A3+B3+E4 F2+C3+F3+A3+E4 D3+A3+C4+F4+A4 E3+B3+D4+G4+B4 A2+E3+A3+B3+E4 F2+C3+F3+A3+E4 D3+A3+C4+E4+A4 G2+D3+G3+B3+D4', '0123.32.', takt: 15, v: 0.28)
    ..zerlege('C3+G3+C4+D4+G4 A2+E3+A3+C4+G4 F2+C3+F3+A3+E4 G2+D3+G3+B3+D4 C3+G3+C4+D4+G4 F2+C3+F3+A3+E4 D3+A3+C4+F4+A4 G2+D3+G3+B3+C4', '01234.3.', takt: 25, v: 0.32)
    ..spiele('E5:.5 D5:.5 C5:.5 A4:.5 G4:.5 E4:.5 D4:.5 C4:.5 | A3:.5 G3:.5 E3:.5 D3:.5 C3:2 |', takt: 35, v: 0.28);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.5, lage: 0)
    ..begleite('r r $klang $klang C3+G3+D4 A2+G3+C4 F2+C3+E4/D3+A3+C4 G2+D3+C4/G2+D3+B3', const ['0:3.95@.28'], takt: 1)
    ..begleite('A2+E3+C4 F2+C3+A3 D3+A3+F4 E3+B3+D4 A2+E3+C4 F2+C3+A3 D3+A3+E4 G2+D3+C4 G2+D3+B3 G2+D3+A3', const ['0:3.95@.3'], takt: 15)
    ..begleite('C3+G3+D4 A2+G3+C4 F2+C3+E4 G2+D3+B3 C3+G3+D4 F2+C3+A3 D3+A3+F4 G2+D3+B3 C3+G3+D4 C3+G3+D4 r r', const ['0:3.95@.3'], takt: 25);
  // Sterne, mit dem Pinsel gemalt, manche so groß wie Apfelsinen.
  p.stimme('sterne', klang: glas, pegel: -27, hall: 0.6, lage: 0.45, locker: 0.03)
    ..spiele('r:2 D6:2 | r:4 | r:3 B5:1 | r:4 | r:1 E6:3 | r:4 | r:2 A5:2 | r:4 | r:2 D6:2 | r:4 |', takt: 3, v: 0.32)
    ..spiele('r:3 B5:1 | r:4 | r:1 A5:3 | r:4 | r:2 E6:2 | r:4 | r:3 C6:1 | r:4 | r:2 D6:2 | r:4 |', takt: 15, v: 0.3)
    ..spiele('r:1 D6:1 G5:2 | r:4 | r:2 E6:2 | r:3 B5:1 | r:4 | r:2 A5:2 | r:4 | r:1 D6:3 | r:4 | r:2 D6:2 |', takt: 25, v: 0.32);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.46, lage: 0.2, locker: 0.02)
    ..spiele('G4:1.5 C5:.5 A4:1 D5:1 | D5:3 r:1 | C5:1.5 A4:.5 B4:2 | r:4 | G4:1.5 C5:.5 A4:1 E5:1 | D5:3 r:1 | F5:1 E5:1 C5:1 A4:1 | D5:3 r:1 |', takt: 5, v: 0.44)
    ..spiele('G4:1.5 C5:.5 A4:1 D5:1 | D5:3 r:1 | C5:1 E5:1 G5:1 E5:1 | D5:3 r:1 | G4:1.5 C5:.5 A4:1 D5:1 | E5:1 F5:1 E5:1 C5:1 | A4:1 C5:1 F5:1 E5:1 | D5:4 |', takt: 25, v: 0.46);
  // Einer sitzt noch auf dem Hocker, zwei Schritte links, wenn ihn keiner verrückt hat.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.42, lage: -0.4, locker: 0.02).spiele('E3:2 C3:1 E3:1 | A3:3 G3:1 | F3:1.5 E3:.5 D3:1 F3:1 | E3:3 r:1 | C4:2 B3:1 A3:1 | A3:2 F3:1 E3:1 | D3:1 F3:1 A3:1 C4:1 | B3:2 A3:2 | D3:4 | r:4 |', takt: 15, v: 0.46);
  p.stimme('spieluhr', klang: spieluhr, pegel: -28, hall: 0.5, lage: 0.5, locker: 0.02)
    ..spiele('r:4 | G5:1 C6:1 A5:1 D6:1 |', takt: 23, v: 0.3)
    ..spiele('r:4 | G5:1 C6:1 A5:1 D6:1 |', takt: 33, v: 0.26);
  p.stimme('blech', klang: beckenwirbel, pegel: -36, hall: 0.5, lage: 0.3)
    ..spiele('r:2 A4:2 |', takt: 14, v: 0.3)
    ..spiele('r:2 A4:2 |', takt: 24, v: 0.3);
  return p;
}

/// „Ein Igel“: Er kann seinen Namen nicht schreiben, also malt er. Außen sind es
/// lauter kurze, spitze Töne, und innen singt ein Fagott ein Schlaflied.
Partitur igel() {
  final p = Partitur(tempo: 92, zaehler: 3, takte: 48, raum: Raum.zimmer, samen: 707, glanz: 0.6);
  const moll = 'A3+C4+E4 A3+C4+F4 A3+D4+F4 G#3+B3+E4 A3+C4+E4 A3+D4+F4 G#3+D4+E4 A3+C4+E4';
  const dur = 'G3+C4+E4 A3+C4+F4 G3+B3+F4 G3+C4+E4 A3+C4+E4 A3+D4+F4 G3+B3+D4 G3+B3+D4';
  const lied = 'E3:2 A3:1 | C4:2 A3:1 | F3:1 A3:1 D4:1 | B3:2 r:1 | C4:2 E3:1 | F3:2 D3:1 | E3:1 G#3:1 B3:1 | A3:2 r:1 |';
  const liedDur = 'G3:2 E3:1 | F3:2 A3:1 | D4:1 B3:1 G3:1 | E3:2 r:1 | C4:2 A3:1 | F3:1 A3:1 C4:1 | B3:2 A3:1 | D3:2 r:1 |';
  // Sieben Stacheln und eine Nase.
  p.stimme('stacheln', klang: pizzicato, pegel: -22, hall: 0.2, lage: 0.35, locker: 0.012)
    ..spiele('E5:.5 A5:.5 C6:.5 B5:.5 G#5:.5 E5:.5 | F5:1 r:2 | E5:.5 A5:.5 C6:.5 B5:.5 G#5:.5 E5:.5 | A4:1 r:2 |', takt: 1, v: 0.42)
    ..begleite(moll, const ['1:.4@.4 2:.4@.36'], takt: 5, um: 12)
    ..begleite(dur, const ['1:.4@.4 2:.4@.36'], takt: 13, um: 12)
    ..spiele('E5:.5 A5:.5 C6:.5 B5:.5 G#5:.5 E5:.5 | F5:1 r:2 | D5:.5 F5:.5 A5:.5 G#5:.5 F5:.5 D5:.5 | E5:1 r:2 | E5:.5 A5:.5 C6:.5 B5:.5 A5:.5 E5:.5 | D5:.5 F5:.5 A5:.5 F5:.5 D5:1 | E5:.5 G#5:.5 B5:.5 D6:.5 B5:.5 G#5:.5 | A5:1 r:2 |', takt: 21, v: 0.42)
    ..begleite(dur, const ['1:.4@.36 2:.4@.32'], takt: 29, um: 12)
    ..begleite(moll, const ['1:.4@.36 2:.4@.32'], takt: 37, um: 12)
    ..spiele('E5:.5 A5:.5 C6:.5 B5:.5 G#5:.5 E5:.5 | F5:1 r:2 | E5:.5 A5:.5 C6:.5 B5:.5 G#5:.5 E5:.5 | A4:1 r:2 |', takt: 45, v: 0.36);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.16, lage: 0, locker: 0.01)
    ..spiele('A1:3 | D2:3 | F2:3 | E2:3 | A1:3 | D2:3 | E2:3 | A1:3 |', takt: 5, v: 0.46)
    ..spiele('C2:3 | F2:3 | G2:3 | C2:3 | A1:3 | D2:3 | G2:3 | G1:3 |', takt: 13, v: 0.46)
    ..spiele('A1:3 | D2:3 | F2:3 | E2:3 | A1:3 | D2:3 | E2:3 | A1:3 |', takt: 21, v: 0.44)
    ..spiele('C2:3 | F2:3 | G2:3 | C2:3 | A1:3 | D2:3 | G2:3 | G1:3 |', takt: 29, v: 0.48)
    ..spiele('A1:3 | D2:3 | F2:3 | E2:3 | A1:3 | D2:3 | E2:3 | A1:3 |', takt: 37, v: 0.46);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.26, lage: -0.2, locker: 0.016)
    ..spiele(lied, takt: 5, v: 0.52)
    ..spiele(liedDur, takt: 13, v: 0.54)
    ..spiele(lied, takt: 37, v: 0.48);
  // Mittwochs um vier: Einer zeigt mit dem Finger, einer liest.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.28, lage: 0.4, locker: 0.014)
    ..spiele('r:3 | r:1 F4:1 A4:1 | r:3 | r:1 G4:1 E4:1 | r:3 | r:1 D4:1 F4:1 | r:3 | r:1 A4:1 B4:1 |', takt: 13, v: 0.4)
    ..spiele(liedDur, takt: 29, v: 0.5, um: 12);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.32, lage: -0.4, locker: 0.018)
    ..spiele('A2:3 | D3:3 | F3:2 D3:1 | E3:3 | A3:2 G3:1 | F3:3 | E3:2 D3:1 | C3:3 |', takt: 21, v: 0.42)
    ..spiele('E3:3 | C3:2 F3:1 | D3:3 | G3:2 C3:1 | A3:3 | F3:2 A3:1 | G3:3 | F3:3 |', takt: 29, v: 0.44);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.38, lage: 0.1)
    ..begleite(dur, const ['0:2.9@.3'], takt: 13)
    ..begleite(dur, const ['0:2.9@.36'], takt: 29)
    ..begleite(moll, const ['0:2.9@.28'], takt: 37);
  p.stimme('pinsel', klang: besenKreis, pegel: -32, hall: 0.16, lage: 0.2, locker: 0.006).spiele('A4:1.4 r:1.6 | ' * 40, takt: 5, v: 0.36);
  return p;
}

/// „Achtundzwanzig Sätze“: Ein Blatt geht von Tisch zu Tisch, und jeder liest
/// eine Zeile. Erst ist es nur ein Klavier, dann werden es immer mehr. Am Ende
/// fragt vorn wieder das Fagott, und diesmal antwortet die ganze Klasse.
Partitur achtundzwanzigSaetze() {
  final p = Partitur(tempo: 80, zaehler: 4, takte: 48, raum: Raum.saal, samen: 2828, glanz: 0.65);
  const bricht = '01232123';
  p.stimme('klavier', klang: filzklavier, pegel: -21.5, hall: 0.26, lage: -0.1, locker: 0.012)
    ..zerlege('C3+G3+C4+E4 A2+E3+A3+C4 F2+C3+F3+A3 G2+D3+G3+B3', bricht, takt: 1, v: 0.32)
    ..zerlege('C3+G3+C4+E4 A2+E3+A3+C4 F2+C3+F3+A3 G2+D3+G3+B3 F2+C3+F3+A3 C3+G3+C4+E4 D3+A3+D4+F4 G2+D3+G3+B3', bricht, takt: 5, v: 0.34)
    ..zerlege('A2+E3+A3+C4 F2+C3+F3+A3 C3+G3+C4+E4 G2+D3+G3+B3 A2+E3+A3+C4 D3+A3+D4+F4 E3+B3+D4+G4 G2+D3+G3+C4', bricht, takt: 13, v: 0.36)
    ..zerlege('C3+G3+C4+E4 A2+E3+A3+C4 F2+C3+F3+A3 G2+D3+G3+B3 F2+C3+F3+A3 C3+G3+C4+E4 D3+A3+D4+F4 G2+D3+G3+B3', bricht, takt: 21, v: 0.4)
    ..spiele('C3+G3+C4:4 | D3+A3+C4:2 G2+D3+B3:2 |', takt: 29, v: 0.32)
    ..spiele('D3+A3+C4:4 | F2+C3+A3:2 G2+D3+B3:2 |', takt: 33, v: 0.32)
    ..begleite(_akkHeim, const ['0:1.9@.42 2:1.9@.38'], takt: 37)
    ..spiele('C3+G3+C4+E4:4 | r:4 | r:4 | r:4 |', takt: 45, v: 0.3);
  // Jeder eine Zeile. Keiner nimmt dem anderen etwas weg.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.3, lage: 0.4, locker: 0.014)
    ..spiele('G4:1 C5:1 A4:1 D5:1 | C5:3 r:1 |', takt: 5, v: 0.46)
    ..spiele('E5:1.5 D5:.5 C5:1 A4:1 | C5:1 A4:.5 F4:.5 G4:2 |', takt: 13, v: 0.48)
    ..spiele('G4:1 C5:1 A4:1 D5:1 | C5:.5 B4:.5 A4:.5 B4:.5 C5:2 |', takt: 21, v: 0.5)
    ..spiele(_antwort, takt: 31, v: 0.52)
    ..spiele(_klasseHeim, takt: 37, v: 0.52);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.34, lage: 0.15, locker: 0.014)
    ..spiele('A4:1 C5:.5 F5:.5 E5:1 C5:1 | D5:3 r:1 |', takt: 7, v: 0.46)
    ..spiele('G5:1 E5:1 C5:1 E5:1 | D5:3 r:1 |', takt: 15, v: 0.48)
    ..spiele('E5:.5 F5:.5 A5:1 G5:1 F5:1 | F5:.5 E5:.5 D5:3 |', takt: 23, v: 0.5)
    ..spiele(_antwort, takt: 31, v: 0.5, um: 12)
    ..spiele(_antwortHeim, takt: 35, v: 0.52)
    ..spiele(_klasseHeim, takt: 37, v: 0.54);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21, hall: 0.36, lage: -0.45, locker: 0.016)
    ..spiele('C5:1.5 A4:.5 F4:1 A4:1 | G4:3 r:1 |', takt: 9, v: 0.46)
    ..spiele('E5:1 A5:1 G5:1 E5:1 | F5:1.5 E5:.5 D5:2 |', takt: 17, v: 0.5)
    ..spiele('A5:1 G5:.5 F5:.5 E5:1 F5:1 | G5:2 E5:2 |', takt: 25, v: 0.52)
    ..spiele(_antwort, takt: 31, v: 0.48)
    ..spiele(_antwortHeim, takt: 35, v: 0.52)
    ..spiele('E5:2 F5:2 | E5:1 C5:1 G4:2 | E5:2 F5:2 | G5:2 B4:2 | A5:2 G5:2 | C6:1 B5:1 B4:2 | A4:2 G5:2 | D5:1 F5:1 E5:2 |', takt: 37, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.34, lage: -0.25, locker: 0.018)
    ..spiele('F3:1 A3:1 D4:1 A3:1 | B3:1 C4:1 D4:2 |', takt: 11, v: 0.48)
    ..spiele('E3:1 G3:1 B3:1 D4:1 | C4:1 A3:1 B3:2 |', takt: 19, v: 0.5)
    ..spiele('F3:1 A3:1 C4:1 F4:1 | D4:1 B3:1 G3:2 |', takt: 27, v: 0.52)
    ..spiele('C3:2 F3:1 D3:1 | A3:2 G3:2 | C3:2 F3:1 D3:1 | C3:1 E3:1 G3:2 | F3:2 A3:1 E3:1 | F3:1 D3:1 G3:2 | F3:1 A3:1 C4:1 G3:1 | F3:1 G3:1 C3:2 |', takt: 37, v: 0.5);
  // Der letzte Satz, mit so viel Druck geschrieben, dass man ihn von hinten lesen könnte.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.28, lage: 0.05, locker: 0.014)
    ..spiele(_frage, takt: 29, v: 0.56)
    ..spiele(_frageZwei, takt: 33, v: 0.56);
  p.stimme('kinder', klang: chorAh, pegel: -25, hall: 0.5, lage: 0, locker: 0.02)
    ..begleite('E4+G4+C5/F4+A4+D5 E4+G4+C5/G4+B4+D5', const ['0:1.9@.34 2:1.9@.34'], takt: 31)
    ..begleite('F4+A4+D5/F4+A4+C5 F4+G4+B4/E4+G4+C5', const ['0:1.9@.36 2:1.9@.36'], takt: 35)
    ..begleite(_akkHeim, const ['0:1.95@.4 2:1.95@.4'], takt: 37, um: 12)
    ..spiele('E4+G4+C5:4 |', takt: 45, v: 0.3);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -25.5, hall: 0.44, lage: 0)
    ..begleite('G3+C4+E4 A3+C4+E4 A3+C4+F4 G3+B3+D4 A3+C4+E4 A3+D4+F4 G3+B3+E4 G3+C4+D4/G3+B3+D4', const ['0:3.95@.3'], takt: 13)
    ..begleite('G3+C4+E4 A3+C4+E4 A3+C4+F4 G3+B3+D4 A3+C4+F4 G3+C4+E4 A3+D4+F4 G3+B3+D4', const ['0:3.95@.36'], takt: 21)
    ..begleite(_akkHeim, const ['0:1.95@.42 2:1.95@.42'], takt: 37)
    ..spiele('E3+G3+C4+E4:4 | E3+G3+C4:4 |', takt: 45, v: 0.3);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.18, lage: 0, locker: 0.01)
    ..spiele('A1:4 | F2:4 | C2:4 | G1:4 | A1:4 | D2:4 | E2:4 | G2:2 G1:2 |', takt: 13, v: 0.42)
    ..spiele('C2:4 | A1:4 | F2:4 | G1:4 | F2:4 | C2:4 | D2:4 | G2:2 G1:2 |', takt: 21, v: 0.46)
    ..spiele('C2:2 F2:2 | G2:2 G1:2 |', takt: 31, v: 0.46)
    ..spiele('D2:2 F2:2 | G2:2 C2:2 |', takt: 35, v: 0.46)
    ..spiele(_bassHeim, takt: 37, v: 0.52)
    ..spiele('C2:4 |', takt: 45, v: 0.4);
  p.stimme('gong', klang: glockeRohr, pegel: -25, hall: 0.44, lage: -0.3, locker: 0.004)
      // Und der eine Ton, der fehlte.
      .spiele('r:4 | G4:1 C5:1 A4:1 D5:1 | C5:4 | r:4 |', takt: 45, v: 0.36);
  return p;
}

/// „Da ist er“: September, eine offene Kuppel, siebenunddreißig Leute, die nichts
/// sagen. Die Melodie geht so langsam wie der Himmel, und immer knapp vorbei. Dann
/// hört alles auf. Und dann ist da ein Ring.
Partitur daIstEr() {
  final p = Partitur(tempo: 63, zaehler: 4, takte: 46, raum: Raum.gewoelbe, samen: 1577, glanz: 0.55);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -24, hall: 0.52, lage: 0)
    ..begleite('C3+G3+D4 C3+A3+D4 C3+G3+D4 C3+A3+D4', const ['0:3.95@.24'], takt: 1)
    ..begleite('C3+G3+D4 F3+A3+D4 A2+E3+C4 G2+D3+C4/G2+D3+B3 F2+C3+A3 C3+G3+E4 D3+A3+F4 G2+D3+C4', const ['0:3.95@.3'], takt: 5)
    ..begleite('A2+E3+C4 F2+C3+A3 D3+A3+F4 E3+B3+D4 F2+C3+A3 D3+A3+F4 G2+D3+C4 G2+D3+C4', const ['0:3.95@.34'], takt: 13)
    ..begleite('G2+D3+C4 r C3+G3+E4 F2+C3+A3 A2+E3+C4 G2+D3+B3 F2+C3+A3 C3+G3+E4 D3+A3+F4 G2+D3+B3', const ['0:3.95@.42'], takt: 21)
    ..begleite(_akkHeim, const ['0:1.95@.42 2:1.95@.42'], takt: 31)
    ..begleite('C3+G3+E4 C3+G3+D4 C3+G3+E4', const ['0:3.95@.3'], takt: 39);
  p.stimme('tiefe', klang: bassStreicher, pegel: -25, hall: 0.4, lage: 0)
    ..spiele('C2:4 | D2:4 | A1:4 | G1:4 | F2:4 | C2:4 | D2:4 | G1:4 | A1:4 | F2:4 | D2:4 | E2:4 | F2:4 | D2:4 | G1:4 | G1:4 |', takt: 5, v: 0.34)
    ..spiele('G1:4 | r:4 | C2:4 | F2:4 | A1:4 | G1:4 | F2:4 | C2:4 | D2:4 | G1:4 | C2:2 F2:2 | A1:2 C2:2 | C2:2 F2:2 | C2:2 G1:2 | F2:2 A1:2 | D2:2 G1:2 | F2:2 C2:2 | G1:2 C2:2 | C2:4 |', takt: 21, v: 0.42);
  // Grillen im September: nur noch zwei, und beide überlegen.
  p.stimme('sterne', klang: glas, pegel: -28.5, hall: 0.62, lage: 0.5, locker: 0.03)
    ..spiele('r:2 D6:2 | r:4 | r:1 E6:3 | r:4 | r:3 D6:1 | r:4 | r:2 G5:2 | r:4 | r:1 A5:3 | r:4 | r:3 E6:1 | r:4 |', takt: 1, v: 0.3)
    ..spiele('r:2 B5:2 | r:4 | r:1 A5:3 | r:4 | r:2 D6:2 | r:4 | r:4 | r:4 |', takt: 13, v: 0.3)
    ..spiele('r:2 D6:2 | r:4 | r:3 E6:1 | r:4 | r:4 |', takt: 40, v: 0.26);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.48, lage: 0.2, locker: 0.02)
    ..spiele('G4:2 C5:2 | A4:2 D5:2 | D5:3 r:1 | r:4 | F4:1 A4:1 C5:1 A4:1 | G4:2 E4:2 | F4:1 E4:1 F4:1 D4:1 | D4:3 r:1 |', takt: 5, v: 0.42)
    ..spiele('G4:1 C5:1 A4:1 D5:1 | C5:2 A4:2 | G4:1 C5:1 A4:1 D5:1 | E5:1 F5:1 D5:2 | F5:1.5 G5:.5 E5:1 C5:1 | A5:1.5 G5:.5 D5:1 G4:1 | F4:1 A4:1 E5:1 C5:1 | F5:.5 E5:.5 D5:.5 B4:.5 C5:2 | C5:4 |', takt: 31, v: 0.5);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.44, lage: -0.35, locker: 0.02)
    ..spiele('E3:2 A3:2 | C4:2 A3:1 F3:1 | A3:2 D4:2 | B3:3 r:1 | C4:1 A3:1 F3:1 A3:1 | F3:2 D3:1 F3:1 | E3:2 F3:2 | D3:4 |', takt: 13, v: 0.46)
    ..spiele('E3:2 G3:1 C4:1 | A3:3 F3:1 | C4:2 B3:1 A3:1 | B3:2 G3:2 | A3:2 F3:1 C4:1 | G3:3 E3:1 | F3:1 A3:1 D4:1 F4:1 | D4:2 B3:2 |', takt: 23, v: 0.5)
    ..spiele('C3:2 F3:1 D3:1 | A3:2 G3:2 | C3:2 F3:1 D3:1 | C3:1 E3:1 G3:2 | F3:2 A3:1 E3:1 | F3:1 D3:1 G3:2 | F3:1 A3:1 C4:1 G3:1 | G3:2 C3:2 | C3:4 |', takt: 31, v: 0.44);
  // Nichts. Und dann der Saturn, ganz am Rand. Er ist scharf.
  p.stimme('ring', klang: harfe, pegel: -21.5, hall: 0.5, lage: 0.1, locker: 0.006)
    ..spiele('C3:.25 G3:.25 C4:.25 E4:.25 G4:.25 C5:.25 E5:.25 G5:.25 C6:2 |', takt: 23, v: 0.44)
    ..zerlege('F2+C3+F3+A3+C4 A2+E3+A3+C4+E4 G2+D3+G3+B3+D4 F2+C3+F3+A3+C4 C3+G3+C4+E4+G4 D3+A3+D4+F4+A4 G2+D3+G3+B3+D4', '01234321', takt: 24, v: 0.32)
    ..zerlege('C3+G3+C4+E4+G4 A2+E3+A3+C4+E4 C3+G3+C4+E4+G4 G2+D3+G3+B3+D4 F2+C3+F3+A3+C4 G2+D3+F3+B3+D4 F2+C3+F3+A3+C4', '0123.321', takt: 31, v: 0.32)
    ..spiele('G2+D3+B3+F4:2 C3+G3+E4:2 |', takt: 38, v: 0.32)
    ..spiele('C3+G3+E4:4 | r:4 | r:4 |', takt: 39, v: 0.28);
  p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.56, lage: 0.45, locker: 0.012)
    ..spiele('r:2 C6:.5 E6:.5 G6:.5 E6:.5 | r:4 | r:3 E6:.5 C6:.5 | r:4 | r:2 A5:.5 C6:.5 F6:1 | r:4 | r:3 D6:.5 A5:.5 | r:4 |', takt: 23, v: 0.36)
    ..spiele('r:4 | r:4 | G5:1 C6:1 A5:1 D6:1 | r:4 | C6:4 |', takt: 42, v: 0.26);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.5, lage: -0.45, locker: 0.02)
    ..spiele('G5:3 E5:1 | F5:2 A5:2 | E5:3 C5:1 | D5:3 r:1 | C5:2 F5:2 | E5:2 G5:2 | A5:2 F5:2 | D5:4 |', takt: 23, v: 0.42)
    ..spiele('E5:2 F5:2 | E5:1 C5:1 G5:2 | E5:2 F5:2 | G5:2 B5:2 | A5:2 G5:2 | C6:1 B5:1 B4:2 | A4:2 G5:2 | D5:1 F5:1 E5:2 | E5:4 |', takt: 31, v: 0.42);
  p.stimme('kinder', klang: chorUh, pegel: -26, hall: 0.6, lage: 0, locker: 0.02)
    ..begleite('G4+C5+E5 F4+A4+C5 A4+C5+E5 G4+B4+D5 F4+A4+C5 G4+C5+E5 A4+D5+F5 G4+B4+D5', const ['0:3.9@.34'], takt: 23)
    ..begleite(_akkHeim, const ['0:1.95@.36 2:1.95@.36'], takt: 31, um: 12)
    ..spiele('E4+G4+C5:4 |', takt: 39, v: 0.3);
  return p;
}

/// „Eine Runde um das Forum“: Herr Prange marschiert durch sein eigenes Verhör,
/// kerzengerade und mit Punktierung. Auf jede Behauptung antwortet der Pausengong,
/// höflich und einen Ton daneben. In der Mitte sucht ein Fagott die Regel dazu.
Partitur verhoerPrange() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 721, glanz: 0.9);
  const akkA = 'E3+G3+C4 F3+A3+C4 F3+G3+B3 E3+G3+C4 E3+A3+C4 F#3+A3+C4 F3+G3+B3 E3+G3+C4';
  const akkB = 'E3+A3+C4 E3+G#3+D4 E3+A3+C4 F3+A3+D4 F3+G3+B3 E3+G3+C4 F3+A3+C4 E3+G#3+B3';
  const bassA = 'C2:.7 r:1.3 G2:.7 r:1.3 | F2:.7 r:1.3 C2:.7 r:1.3 | G2:.7 r:1.3 D2:.7 r:1.3 | C2:.7 r:1.3 G1:.7 r:1.3 | A1:.7 r:1.3 E2:.7 r:1.3 | D2:.7 r:1.3 A2:.7 r:1.3 | G2:.7 r:1.3 B1:.7 r:1.3 | C2:.7 r:1.3 G2:.7 r:1.3 |';
  const bassB = 'A1:.7 r:1.3 E2:.7 r:1.3 | E2:.7 r:1.3 B1:.7 r:1.3 | A1:.7 r:1.3 C2:.7 r:1.3 | D2:.7 r:1.3 A2:.7 r:1.3 | G2:.7 r:1.3 D2:.7 r:1.3 | C2:.7 r:1.3 E2:.7 r:1.3 | F2:.7 r:1.3 A2:.7 r:1.3 | E2:.7 r:.3 F2:.7 r:.3 G#2:.7 r:1.3 |';
  const marsch = 'C4:.75 C4:.25 E4:1 G4:1.5 r:.5 | A4:.75 A4:.25 F4:1 C5:1.5 r:.5 | B4:1 G4:1 F4:1 D4:1 | E4:1 G4:1 C4:1 r:1 | A4:.75 A4:.25 C5:1 E5:1.5 r:.5 | D5:.75 D5:.25 C5:1 A4:1.5 r:.5 | G4:1 A4:1 B4:1 D5:1 | C5:2 r:2 |';
  const gong = 'r:4 | r:4 | r:4 | r:3 G5:.5 C6:.5 | A5:.5 D6:1.5 r:2 | r:4 | r:4 | r:2 G5:.5 C6:.5 A5:.5 D6:.5 |';
  const regel = 'E3:1 A3:1 C4:1.5 r:.5 | B3:1 G#3:1 E3:1.5 r:.5 | A3:1 C4:1 E4:1.5 r:.5 | F4:1 D4:1 A3:1.5 r:.5 | G3:1 B3:1 D4:1.5 r:.5 | E4:1 C4:1 G3:1.5 r:.5 | A3:1 C4:1 F4:1 A3:1 | G#3:2 B3:1 r:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -21, hall: 0.16, lage: 0.02, locker: 0.006)
    ..spiele(bassA, v: 0.52)
    ..spiele(bassA, takt: 9, v: 0.54)
    ..spiele(bassB, takt: 17, v: 0.48)
    ..spiele(bassA, takt: 25, v: 0.58)
    ..spiele(bassA, takt: 33, v: 0.48);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -22, hall: 0.3, lage: -0.24, locker: 0.006)
    ..spiele(marsch, v: 0.42)
    ..spiele(marsch, takt: 9, v: 0.46)
    ..spiele(marsch, takt: 25, v: 0.5)
    // Beim letzten Mal bleibt er mitten in der Regel stehen.
    ..spiele('C4:.75 C4:.25 E4:1 G4:1.5 r:.5 | A4:.75 A4:.25 F4:1 r:2 | r:4 | r:4 | A4:.75 A4:.25 C5:1 r:2 | r:4 | r:4 | r:4 |', takt: 33, v: 0.36);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.26, lage: 0.3, locker: 0.012)
    ..spiele('G3:3.5 r:.5 | A3:3.5 r:.5 | D4:2 B3:2 | C4:3 r:1 | C4:3.5 r:.5 | F#4:3.5 r:.5 | F4:2 G4:2 | E4:3 r:1 |', takt: 9, v: 0.4)
    ..spiele('E4:.75 E4:.25 G4:1 E5:1.5 r:.5 | C5:.75 C5:.25 A4:1 A5:1.5 r:.5 | D5:1 B4:1 A4:1 F4:1 | G4:1 E4:1 E4:1 r:1 | C5:.75 C5:.25 E5:1 C5:1.5 r:.5 | A4:.75 A4:.25 F#5:1 D5:1.5 r:.5 | B4:1 C5:1 D5:1 F5:1 | E5:2 r:2 |', takt: 25, v: 0.44);
  p.stimme('gong', klang: celesta, pegel: -24, hall: 0.5, lage: 0.4, locker: 0.008)
    ..spiele(gong, v: 0.4)
    ..spiele(gong, takt: 9, v: 0.42)
    ..spiele(gong, takt: 25, v: 0.46)
    ..spiele('r:4 | r:2 G5:.5 C6:.5 A5:.5 D6:.5 | r:4 | r:4 | r:2 G5:.5 C6:.5 A5:.5 D6:.5 | r:4 | r:2 G5:1 C6:1 | A5:1 D6:2 r:1 |', takt: 33, v: 0.4);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.26, lage: -0.08, locker: 0.014).spiele(regel, takt: 17, v: 0.52);
  // Er rührt seinen Tee dabei. Auf eins, zwei, drei und vier.
  p.stimme('loeffel', klang: celesta, pegel: -31, hall: 0.3, lage: 0.14, locker: 0.004).spiele('E7:1 E7:1 E7:1 E7:1 | ' * 8, takt: 17, v: 0.3);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.2, lage: -0.3, locker: 0.008)
    ..begleite(akkA, const ['1:.3@.36 3:.3@.34'], v: 0.36)
    ..begleite(akkA, const ['1:.3@.38 3:.3@.36'], takt: 9, v: 0.38)
    ..begleite(akkB, const ['1:.3@.32 2.5:.3@.28 3:.3@.32'], takt: 17, v: 0.34)
    ..begleite(akkA, const ['1:.3@.4 2.5:.3@.32 3:.3@.38'], takt: 25, v: 0.4)
    ..begleite(akkA, const ['1:.3@.32 3:.3@.3'], takt: 33, v: 0.32);
  p.stimme('trommel', klang: randschlag, pegel: -34, hall: 0.2, lage: 0.1, locker: 0.003)
    ..muster('5...4.445...4.4.', takt: 9, anzahl: 8)
    ..muster('5...4.445...4444', takt: 25, anzahl: 8);

  // --- Der Druck: Der Tee wird kalt ---
  p.stimme('hut', klang: hihat, pegel: -30, hall: 0.1, lage: 0.24, locker: 0.003, stamm: 'spannung').muster('5.335.335.335.33', anzahl: 40, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....8.7.....', anzahl: 40, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.2, stamm: 'spannung')
    ..spiele('C2:4 | F2:4 | G1:4 | C2:4 | A1:4 | D2:4 | G1:4 | C2:4 |', v: 0.46)
    ..spiele('C2:4 | F2:4 | G1:4 | C2:4 | A1:4 | D2:4 | G1:4 | C2:4 |', takt: 9, v: 0.48)
    ..spiele('A1:4 | E2:4 | A1:4 | D2:4 | G1:4 | C2:4 | F2:4 | E2:4 |', takt: 17, v: 0.5)
    ..spiele('C2:4 | F2:4 | G1:4 | C2:4 | A1:4 | D2:4 | G1:4 | C2:4 |', takt: 25, v: 0.52)
    ..spiele('C2:4 | F2:4 | G1:4 | C2:4 | A1:4 | D2:4 | G1:4 | C2:4 |', takt: 33, v: 0.46);
  p.stimme('zitter', klang: zitterstreicher, pegel: -27, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite(akkA, const ['0:3.9@.34'], um: 12, v: 0.34)
    ..begleite(akkA, const ['0:3.9@.38'], takt: 9, um: 12, v: 0.38)
    ..begleite(akkB, const ['0:3.9@.44'], takt: 17, um: 12, v: 0.44)
    ..begleite(akkA, const ['0:3.9@.44'], takt: 25, um: 12, v: 0.44)
    ..begleite(akkA, const ['0:3.9@.34'], takt: 33, um: 12, v: 0.34);
  return p;
}

/// „Passt nicht. Falsches Gewinde“: Der Igel im Verhör. Er fängt sein Lied an und
/// hört nach zwei Takten auf, und dann hämmert er, obwohl kein Nagel da ist. Erst in
/// der Mitte singt er es zu Ende.
Partitur verhoerIgel() {
  final p = Partitur(tempo: 96, zaehler: 3, takte: 40, raum: Raum.zimmer, samen: 733, glanz: 0.6);
  const moll = 'A3+C4+E4 A3+C4+F4 A3+D4+F4 G#3+B3+E4 A3+C4+E4 A3+D4+F4 G#3+D4+E4 A3+C4+E4';
  const dur = 'G3+C4+E4 A3+C4+F4 G3+B3+F4 G3+C4+E4 A3+C4+E4 A3+D4+F4 G3+B3+D4 G#3+B3+E4';
  const bassMoll = 'A1:.8 r:2.2 | D2:.8 r:2.2 | F2:.8 r:2.2 | E2:.8 r:2.2 | A1:.8 r:2.2 | D2:.8 r:2.2 | E2:.8 r:2.2 | A1:.8 r:2.2 |';
  const abgebrochen = 'E3:2 A3:1 | C4:1.5 r:1.5 | r:3 | r:3 | E3:2 A3:1 | F3:1.5 r:1.5 | r:3 | r:3 |';
  const lied = 'E3:2 A3:1 | C4:2 A3:1 | F3:1 A3:1 D4:1 | B3:2 r:1 | C4:2 E3:1 | F3:2 D3:1 | E3:1 G#3:1 B3:1 | A3:2 r:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -21, hall: 0.16, locker: 0.01)
    ..spiele(bassMoll, v: 0.5)
    ..spiele(bassMoll, takt: 9, v: 0.52)
    ..spiele(bassMoll, takt: 17, v: 0.46)
    ..spiele('C2:.8 r:2.2 | F2:.8 r:2.2 | G2:.8 r:2.2 | C2:.8 r:2.2 | A1:.8 r:2.2 | D2:.8 r:2.2 | G2:.8 r:2.2 | E2:.8 r:2.2 |', takt: 25, v: 0.5)
    ..spiele(bassMoll, takt: 33, v: 0.5);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.24, lage: -0.2, locker: 0.016)
    ..spiele(abgebrochen, v: 0.5)
    ..spiele(abgebrochen, takt: 9, v: 0.52)
    ..spiele(lied, takt: 17, v: 0.54)
    ..spiele(abgebrochen, takt: 33, v: 0.48);
  p.stimme('stacheln', klang: vibraphon, pegel: -23, hall: 0.2, lage: 0.35, locker: 0.01)
    ..begleite(moll, const ['1:.3@.36 2:.3@.32'], um: 12)
    ..begleite(moll, const ['1:.3@.38 2:.3@.34'], takt: 9, um: 12)
    ..begleite(dur, const ['1:.3@.4 2:.3@.36'], takt: 25, um: 12)
    ..begleite(moll, const ['1:.3@.34 2:.3@.3'], takt: 33, um: 12);
  p.stimme('igel', klang: pizzicato, pegel: -23, hall: 0.24, lage: 0.42, locker: 0.012)
    ..spiele('r:3 | r:3 | r:3 | E5:.5 G#5:.5 B5:.5 D6:.5 B5:.5 G#5:.5 | A5:.5 r:2.5 | r:3 | r:3 | r:3 |', takt: 9, v: 0.42)
    ..spiele('r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | E5:.5 G#5:.5 B5:.5 D6:.5 B5:.5 G#5:.5 | A5:.5 r:2.5 |', takt: 33, v: 0.38);
  // Es ist kein Nagel da.
  p.stimme('hammer', klang: randschlag, pegel: -29, hall: 0.3, lage: 0.1, locker: 0.008)
    ..muster('......6..6..', takt: 3)
    ..muster('6..6..6.....', takt: 7)
    ..muster('......6..6..', takt: 11)
    ..muster('6..6..6.....', takt: 15)
    ..muster('......6..6..', takt: 35)
    ..muster('6..6..6.....', takt: 39);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.28, lage: 0.3, locker: 0.014)
    .spiele('G4:2 E4:1 | F4:2 A4:1 | D5:1 B4:1 G4:1 | E4:2 r:1 | C5:2 A4:1 | F4:1 A4:1 C5:1 | B4:2 A4:1 | G#4:2 r:1 |', takt: 25, v: 0.46);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.38, lage: 0.1)
    ..begleite(moll, const ['0:2.9@.32'], takt: 17)
    ..begleite(dur, const ['0:2.9@.34'], takt: 25);

  // --- Der Druck: Einunddreißig Jahre lang die Brille vergessen ---
  p.stimme('hut', klang: hihat, pegel: -30, hall: 0.1, lage: 0.24, locker: 0.003, stamm: 'spannung').muster('5.3.4.3.4.33', anzahl: 40, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.........', anzahl: 40, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.2, stamm: 'spannung')
    ..spiele('A1:3 | D2:3 | F2:3 | E2:3 | A1:3 | D2:3 | E2:3 | A1:3 |', v: 0.46)
    ..spiele('A1:3 | D2:3 | F2:3 | E2:3 | A1:3 | D2:3 | E2:3 | A1:3 |', takt: 9, v: 0.48)
    ..spiele('A1:3 | D2:3 | F2:3 | E2:3 | A1:3 | D2:3 | E2:3 | A1:3 |', takt: 17, v: 0.5)
    ..spiele('C2:3 | F2:3 | G1:3 | C2:3 | A1:3 | D2:3 | G1:3 | E2:3 |', takt: 25, v: 0.52)
    ..spiele('A1:3 | D2:3 | F2:3 | E2:3 | A1:3 | D2:3 | E2:3 | A1:3 |', takt: 33, v: 0.46);
  p.stimme('zitter', klang: zitterstreicher, pegel: -27, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite(moll, const ['0:2.9@.34'], um: 12, v: 0.34)
    ..begleite(moll, const ['0:2.9@.38'], takt: 9, um: 12, v: 0.38)
    ..begleite(moll, const ['0:2.9@.42'], takt: 17, um: 12, v: 0.42)
    ..begleite(dur, const ['0:2.9@.44'], takt: 25, um: 12, v: 0.44)
    ..begleite(moll, const ['0:2.9@.34'], takt: 33, um: 12, v: 0.34);
  return p;
}
