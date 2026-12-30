import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import 'lange_palazzo.dart' show geht;
import 'maskenball.dart';

// Musik für „Nur für einen Abend“, Kapitel 6 bis 9: der Neunte, das Blaue Zimmer, dreißig Briefe und der letzte Tanz.

/// Acht leise Schritte je Takt, der neunte bleibt frei.
String _acht(String s) => [for (final t in s.split('|')) '${t.trim().split(' ').map((n) => n == '-' ? 'r:1' : '$n:.4 r:.6').join(' ')} r:1 |'].join(' ');

/// Letzter Tanz 1764 „Der Neunte“ auf G: In jedem Takt gehen acht Schritte. Den neunten macht jemand anders.
Partitur ballNeunter() {
  final p = Partitur(tempo: 158, zaehler: 9, takte: 34, raum: Raum.saal, samen: 1821, glanz: 1.6);
  const geher = 'G3 Bb3 D4 G4 D4 Bb3 A3 G3 | G3 Bb3 D4 F4 D4 Bb3 A3 Bb3 | C4 Eb4 G4 Eb4 C4 Bb3 A3 G3 | F#3 A3 D4 F#4 D4 A3 G3 F#3 | '
      'Eb3 G3 Bb3 Eb4 Bb3 G3 F3 Eb3 | C3 Eb3 G3 C4 G3 Eb3 D3 C3 | A3 C4 Eb4 G4 Eb4 C4 Bb3 A3 | D3 F#3 A3 C4 A3 F#3 E3 D3';
  // Einer bleibt stehen und horcht. Der andere merkt es einen Schritt zu spät.
  const horcht = 'G3 Bb3 D4 G4 - - - - | - - - - - - - - | C4 Eb4 G4 Eb4 C4 - - - | - - - - - - - - | Eb3 G3 - - - - - - | C3 Eb3 G3 C4 - - - - | A3 C4 Eb4 G4 Eb4 C4 Bb3 - | D3 - - - - - - -';
  const akk = 'G3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+A3+D4 G3+Bb3+Eb4 G3+C4+Eb4 A3+C4+Eb4 F#3+C4+D4';
  const lied = 'D5:3 Bb4:2 C5:1 D5:2 r:1 | F5:3 D5:2 Bb4:1 G4:2 r:1 | Eb5:3 C5:2 D5:1 Eb5:2 r:1 | D5:5 F#4:1 A4:2 r:1 | G5:3 Eb5:2 F5:1 G5:2 r:1 | Eb5:3 C5:2 Bb4:1 G4:2 r:1 | C5:3 A4:2 Bb4:1 C5:2 r:1 | D5:5 r:4 |';
  const neunter = 'r:8 G2:.6 r:.4 | r:8 G2:.6 r:.4 | r:8 C3:.6 r:.4 | r:8 D3:.6 r:.4 | r:8 Eb3:.6 r:.4 | r:8 C3:.6 r:.4 | r:8 A2:.6 r:.4 | r:8 D3:.6 r:.4 |';
  p.stimme('geher', klang: pizzicato, pegel: -21.5, hall: 0.24, lage: -0.2, locker: 0.006)
    ..spiele(_acht(geher), v: 0.46)
    ..spiele(_acht(geher), takt: 9, v: 0.48)
    ..spiele(_acht(horcht), takt: 17, v: 0.46)
    ..spiele(_acht(geher), takt: 25, v: 0.52);
  p.stimme('neunter', klang: bassStreicher, pegel: -24, hall: 0.4, lage: 0.5, locker: 0.004)
    ..spiele(neunter, v: 0.5)
    ..spiele(neunter, takt: 9, v: 0.5)
    ..spiele('r:5 G2:.6 r:3.4 | r:9 | r:6 C3:.6 r:2.4 | r:9 | r:3 Eb3:.6 r:5.4 | r:5 C3:.6 r:3.4 | r:7.4 A2:.6 r:1 | r:1.6 D3:.6 r:6.8 |', takt: 17, v: 0.56)
    ..spiele(neunter, takt: 25, v: 0.54);
  p.stimme('absatz', klang: trommelTek, pegel: -27, hall: 0.44, lage: 0.5, locker: 0.004)
    ..muster('........6', anzahl: 16)
    ..spiele('r:5 A4:.5@.7 r:3.5 | r:9 | r:6 A4:.5@.7 r:2.5 | r:9 | r:3 A4:.5@.7 r:5.5 | r:5 A4:.5@.7 r:3.5 | r:7.4 A4:.5@.7 r:1.1 | r:1.6 A4:.5@.7 r:6.9 |', takt: 17)
    ..muster('........7', takt: 25, anzahl: 8);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.3, lage: 0.05, locker: 0.014)
    ..spiele(lied, takt: 9, v: 0.46)
    ..spiele(lied, takt: 25, v: 0.5);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -23.5, hall: 0.34, lage: 0.2, locker: 0.014)
    .spiele('Bb4:8 r:1 | Bb4:8 r:1 | G4:8 r:1 | A4:5 D4:3 r:1 | Bb4:8 r:1 | G4:8 r:1 | Eb4:8 r:1 | F#4:5 r:4 |', takt: 25, v: 0.4);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: 0, locker: 0.03)
    ..begleite(akk, const ['0:8.4@.3'], takt: 9, v: 0.32)
    ..begleite('r r r r r r A3+C4+Eb4 F#3+C4+D4', const ['0:8.4@.3'], takt: 17, v: 0.3)
    ..begleite(akk, const ['0:8.4@.36'], takt: 25, v: 0.38);
  p.stimme('kerze', klang: glas, pegel: -31, hall: 0.5, lage: -0.45, locker: 0.02)
    ..spiele('r:9 | r:4 D6:.5 r:4.5 | r:9 | r:2 A5:.5 r:6.5 |', takt: 17, v: 0.4)
    ..spiele('r:4 G5:.5 r:4.5 | r:9 |', takt: 33, v: 0.4);
  return p;
}

/// Letzter Tanz 1764 „Das Blaue Zimmer“ auf C: Unter der Tapete liegt noch eine, und unter der lernt ein kleiner Junge tanzen.
Partitur ballBlau() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 36, raum: Raum.saal, samen: 1822, glanz: 2.2);
  const oben = 'G3+C4+Eb4 Ab3+C4+Eb4 G3+Bb3+Eb4 F3+Bb3+D4 Ab3+C4+F4 G3+C4+Eb4 F3+Ab3+D4 G3+B3+D4', unten = 'G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 Ab3+C4+Eb4 G3+Bb3+Eb4 F3+C4+F4 G3+B3+D4';
  const lied = 'G4:3 F4:.5 Eb4:.5 | C5:2.6 r:1.4 | Bb4:3 Ab4:.5 G4:.5 | F4:2.6 r:1.4 | Ab4:2 C5:1 F5:1 | Eb5:2.6 r:1.4 | D5:1.5 C5:.5 Ab4:1 F4:1 | G4:2.6 r:1.4 |';
  const junge = 'Eb4:1.5 F4:.5 G4:1 Bb4:1 | F4:2.6 r:1.4 | G4:1.5 Ab4:.5 G4:1 Eb4:1 | D4:2.6 r:1.4 | C4:1.5 Eb4:.5 Ab4:1 C5:1 | Bb4:2 G4:1.6 r:.4 | Ab4:1 G4:1 F4:1 C4:1 | D4:2 B3:1.6 r:.4 |';
  p.stimme('celesta', klang: celesta, pegel: -24, hall: 0.42, lage: 0.25, locker: 0.01)
    ..zerlege('G3+C4+Eb4 Ab3+C4+Eb4 G3+C4+Eb4 G3+B3+D4', '0.1.2.1.', um: 12, v: 0.34)
    ..zerlege(oben, '0.1.2.1.', takt: 5, um: 12, v: 0.32)
    ..zerlege(oben, '0.1.2.3.', takt: 21, um: 12, v: 0.34);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.38, lage: -0.1, locker: 0.018)
    ..spiele(lied, takt: 5, v: 0.44)
    ..spiele(lied, takt: 21, um: 12, v: 0.4);
  // Eins, zwei, linksherum. Jemand steht daneben und lächelt nicht.
  p.stimme('spieluhr', klang: spieluhr, pegel: -25, hall: 0.4, lage: 0.3, locker: 0.006)
    ..spiele(junge, takt: 13, um: 12, v: 0.42)
    ..spiele('Eb4:1.5 F4:.5 G4:1 Bb4:1 | F4:2.6 r:1.4 | G4:1.5 Ab4:.5 G4:1 Eb4:1 | D4:2.6 r:1.4 | C4:1.5 Eb4:.5 Ab4:1 C5:1 | r:4 | r:4 | r:4 |', takt: 29, um: 12, v: 0.38);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.36, lage: -0.2, locker: 0.02)
    ..spiele(junge, takt: 13, um: -12, v: 0.42)
    ..spiele('C3:3.8 r:.2 | Ab2:3.8 r:.2 | Eb3:3.8 r:.2 | Bb2:3.8 r:.2 | F3:3.8 r:.2 | C3:3.8 r:.2 | D3:3.8 r:.2 | G2:3 r:1 |', takt: 21, v: 0.4)
    // Die vier Töne: c, es, h, g.
    ..spiele('r:16 | r:4 | C3:1.9 Eb3:1.9 r:.2 | B2:1.9 G2:1.9 r:.2 | C3:2.6 r:1.4 |', takt: 29, v: 0.42);
  p.stimme('bass', klang: kontrabass, pegel: -25, hall: 0.18, locker: 0.01)
    ..spiele('C3:3 r:1 | Ab2:3 r:1 | Eb3:3 r:1 | Bb2:3 r:1 | F2:3 r:1 | C3:3 r:1 | D3:3 r:1 | G2:3 r:1 |', takt: 5, v: 0.38)
    ..spiele('Eb3:2 r:2 | Bb2:2 r:2 | C3:2 r:2 | G2:2 r:2 | Ab2:2 r:2 | Eb3:2 r:2 | F2:2 r:2 | G2:2 r:2 |', takt: 13, v: 0.38);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27.5, hall: 0.46, lage: 0.05, locker: 0.03)
    ..begleite(unten, const ['0:3.8@.28'], takt: 13, v: 0.3)
    ..begleite(oben, const ['0:3.8@.34'], takt: 21, v: 0.36)
    ..begleite('G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 Ab3+C4+Eb4 G3+C4+Eb4 G3+B3+D4 G3+C4+Eb4', const ['0:3.8@.24'], takt: 29, v: 0.28);
  p.stimme('glas', klang: glas, pegel: -30, hall: 0.52, lage: 0.45, locker: 0.02)
    ..spiele('r:3 C6:1 | r:4 | r:3 Bb5:1 | r:4 | r:3 C6:1 | r:4 | r:3 D6:1 | r:4 |', takt: 5, v: 0.34)
    ..spiele('r:3 G5:1 | r:8 | r:2 Eb6:1 r:1 |', takt: 33, v: 0.34);
  return p;
}

/// Letzter Tanz 1764 „Wie man ein Kind hält“ auf G: Der Harlekin aus „Exzellenz von Vertretung“ wiegt, was er da auf dem Arm hat.
/// Erst hält er es falsch herum. Beim zweiten Mal schläft es.
Partitur ballKind() {
  final p = Partitur(tempo: 90, zaehler: 3, takte: 56, raum: Raum.saal, samen: 1823, glanz: 1.9);
  const lied = 'D5:1 B4:1 G4:1 | A4:1 F#4:1 D4:.9 r:.1 | B4:1 D5:1 G5:.9 r:.1 | E5:2.4 r:.6 | A4:1 C5:1 E5:1 | D5:2 A4:.9 r:.1 | C5:1 A4:1 F#4:1 | G4:2.4 r:.6 | '
      'G4:1 B4:1 E5:1 | D5:2 B4:.9 r:.1 | C5:1 E5:1 G5:.9 r:.1 | D5:2.4 r:.6 | E5:1 C5:1 A4:1 | G4:1 C5:1 E5:1 | D5:1.5 C5:.5 A4:1 | G4:2.4 r:.6 |';
  const akk = 'G3+B3+D4 F#3+A3+D4 G3+B3+D4 G3+C4+E4 A3+C4+E4 F#3+A3+D4 F#3+C4+D4 G3+B3+D4 G3+B3+E4 F#3+B3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+C4+E4 F#3+C4+D4 G3+B3+D4';
  const bass = 'G2:2.6 r:.4 | D3:2.6 r:.4 | G2:2.6 r:.4 | C3:2.6 r:.4 | A2:2.6 r:.4 | D3:2.6 r:.4 | D3:2.6 r:.4 | G2:2.6 r:.4 | E3:2.6 r:.4 | B2:2.6 r:.4 | C3:2.6 r:.4 | G2:2.6 r:.4 | A2:2.6 r:.4 | C3:2.6 r:.4 | D3:2.6 r:.4 | G2:2.6 r:.4 |';
  p.stimme('harfe', klang: harfe, pegel: -25, hall: 0.34, lage: -0.3, locker: 0.012)
    ..zerlege('G3+B3+D4 G3+C4+E4 G3+B3+D4 F#3+A3+D4', '0.1.2.', v: 0.34)
    ..zerlege(akk, '0.1.2.', takt: 5, v: 0.32)
    ..zerlege(akk, '012121', takt: 21, v: 0.34)
    ..zerlege(akk, '0.1.2.', takt: 37, v: 0.3)
    ..spiele('G3:1 B3:1 D4:1 | G4:1 B4:1 D5:1 | G5:2.4 r:.6 | r:3 |', takt: 53, v: 0.28);
  // So hält man es nicht.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23.5, hall: 0.22, lage: 0.25, locker: 0.012)
    ..spiele('r:1 D3:.4 r:.6 B2:.4 r:.6 | r:3 | r:1 D3:.4 r:.6 F#3:.4 r:.6 | r:3 |', takt: 1, v: 0.38)
    ..spiele('r:6 | r:3 | r:1 C3:.4 r:.1 E3:.4 r:1.1 | r:9 | r:1 D3:.4 r:.1 B2:.4 r:1.1 |', takt: 5, v: 0.36);
  // Er summt. Mehr als summen kann er nicht, denn sonst wacht sie auf.
  p.stimme('beppe', linie: LinienArt.summen, pegel: -20.5, hall: 0.28, lage: -0.05, locker: 0.02)
    ..spiele(lied, takt: 5, um: -12, v: 0.46)
    ..spiele(lied, takt: 37, um: -12, v: 0.36);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.3, lage: 0.1, locker: 0.014).spiele(lied, takt: 21, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.34, lage: -0.2, locker: 0.018)
    ..spiele(bass, takt: 21, v: 0.38)
    ..spiele(bass, takt: 37, v: 0.32);
  p.stimme('bass', klang: kontrabass, pegel: -25, hall: 0.16, locker: 0.01).spiele(bass, takt: 5, v: 0.38);
  p.stimme('spieluhr', klang: spieluhr, pegel: -25, hall: 0.42, lage: 0.3, locker: 0.006).spiele(lied, takt: 37, um: 12, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.44, lage: 0.05, locker: 0.03)
    ..begleite(akk, const ['0:2.8@.28'], takt: 21, v: 0.3)
    ..begleite(akk, const ['0:2.8@.24'], takt: 37, v: 0.26);
  return p;
}

/// Letzter Tanz 1764 „Zur Blauen Auster“ auf G: der Gasthof um fünf Uhr früh. Die Wirtin hat schon Suppe auf dem Herd und keine Zeit für Grafen.
Partitur ballAuster() {
  final p = Partitur(tempo: 138, zaehler: 4, takte: 64, raum: Raum.zimmer, samen: 1824, glanz: 1.2);
  const lied = 'G4:.5 B4:.5 D5:1 B4:.5 D5:.5 G5:.6 r:.4 | E5:.5 C5:.5 G4:1 C5:.5 E5:.5 G5:.6 r:.4 | F#5:.5 D5:.5 A4:1 C5:.5 A4:.5 F#4:.6 r:.4 | G4:1 B4:.5 A4:.5 G4:1 r:1 | '
      'B4:.5 E5:.5 G5:1 F#5:.5 E5:.5 B4:.6 r:.4 | C5:.5 E5:.5 A5:1 G5:.5 E5:.5 C5:.6 r:.4 | A4:.5 D5:.5 F#5:1 E5:.5 D5:.5 C5:.6 r:.4 | B4:1 G4:1 G4:1 r:1 |';
  const akk = 'G3+B3+D4 G3+C4+E4 F#3+A3+D4 G3+B3+D4 G3+B3+E4 A3+C4+E4 F#3+A3+D4 G3+B3+D4', bass = 'G2 D3 | C3 G2 | D3 A2 | G2 D3 | E3 B2 | A2 E3 | D3 A2 | G2 G2';
  const breit = 'E5:1.5 G5:.5 E5:1 C5:1 | D5:1.5 B4:.5 G4:1 r:1 | F#4:1.5 A4:.5 D5:1 C5:1 | B4:2.6 r:1.4 | E5:1.5 G5:.5 E5:1 C5:1 | D5:1.5 G5:.5 B5:1 r:1 | A5:1 G5:1 E5:1 C#5:1 | D5:2.6 r:1.4 |';
  const akkBreit = 'G3+C4+E4 G3+B3+D4 F#3+C4+D4 G3+B3+D4 G3+C4+E4 G3+B3+D4 G3+A3+C#4+E4 F#3+A3+D4', bassBreit = 'C3 G2 | G2 D3 | D3 A2 | G2 D3 | C3 G2 | G2 B2 | A2 E3 | D3 D2';
  // Was sie sagt, gilt.
  const wirtin = 'G3:.5 r:.5 G3:.5 A3:.5 B3:.6 r:.4 D4:.6 r:.4 | C4:.5 r:.5 C4:.5 B3:.5 G3:.6 r:1.4 | D3:.5 r:.5 D3:.5 E3:.5 F#3:.6 r:.4 A3:.6 r:.4 | B3:.6 r:.4 A3:.6 r:.4 G3:.6 r:1.4 | '
      'E3:.5 r:.5 E3:.5 F#3:.5 G3:.6 r:.4 B3:.6 r:.4 | C4:.5 r:.5 C4:.5 B3:.5 A3:.6 r:1.4 | D4:.5 r:.5 C4:.5 A3:.5 F#3:.6 r:.4 D3:.6 r:.4 | G3:.6 r:.4 D3:.6 r:.4 G2:.6 r:1.4 |';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.08, locker: 0.006)
    ..spiele(geht('$bass | $bass | $bassBreit | $bass | $bass | $bassBreit | $bass'), v: 0.5)
    ..spiele(geht(bass), takt: 57, v: 0.54);
  p.stimme('mandoline', klang: mandoline, pegel: -20.5, hall: 0.14, lage: 0.2, locker: 0.008)
    ..spiele(lied, v: 0.52)
    ..begleite(akk, const ['0:.5@.4 1:.4@.34 1.5:.4@.28 2:.5@.38 3:.4@.34 3.5:.4@.28'], takt: 9, um: 12, v: 0.36)
    ..zerlege(akkBreit, '01212121', takt: 17, um: 12, v: 0.36)
    ..spiele(lied, takt: 25, v: 0.54)
    ..begleite(akk, const ['0:.5@.4 1:.4@.34 1.5:.4@.28 2:.5@.38 3:.4@.34 3.5:.4@.28'], takt: 33, um: 12, v: 0.36)
    ..zerlege(akkBreit, '01212121', takt: 41, um: 12, v: 0.38)
    ..spiele(lied, takt: 49, v: 0.54)
    ..spiele(lied, takt: 57, v: 0.56);
  p.stimme('perpetua', linie: LinienArt.fagott, pegel: -20.5, hall: 0.12, lage: -0.15, locker: 0.008)
    ..spiele(wirtin, takt: 9, v: 0.52)
    ..spiele(wirtin, takt: 33, v: 0.54)
    ..spiele(wirtin, takt: 57, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.18, lage: 0.05, locker: 0.012)
    ..spiele(breit, takt: 17, v: 0.48)
    ..spiele(breit, takt: 41, v: 0.46)
    ..spiele('B4:2.6 r:1.4 | E5:2.6 r:1.4 | D5:2.6 r:1.4 | B4:2.6 r:1.4 | G4:2.6 r:1.4 | E5:2.6 r:1.4 | A4:2.6 r:1.4 | B4:2 r:2 |', takt: 49, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.18, lage: -0.3, locker: 0.012)
    ..spiele(breit, takt: 41, um: 12, v: 0.4)
    ..spiele(lied, takt: 57, um: 12, v: 0.42);
  p.stimme('zupfer', klang: pizzicato, pegel: -25.5, hall: 0.12, lage: 0.35, locker: 0.005)
    ..begleite(akk, const ['1:.4@.36 3:.4@.36'], v: 0.4)
    ..begleite(akk, const ['1:.4@.36 3:.4@.36'], takt: 25, v: 0.4)
    ..begleite(akk, const ['1:.4@.36 3:.4@.36'], takt: 49, v: 0.4);
  // Löffel, Teller und ein Deckel, der nicht mehr passt.
  p.stimme('teller', klang: xylophon, pegel: -31, hall: 0.12, lage: 0.45, locker: 0.012)
    ..muster('..4...5...4.5...', ton: 'G6', takt: 9, anzahl: 8, dauer: 0.2)
    ..muster('..4...5...4.5...', ton: 'D6', takt: 33, anzahl: 8, dauer: 0.2)
    ..muster('..4...5...4.5...', ton: 'G6', takt: 57, anzahl: 8, dauer: 0.2);
  p.stimme('schellen', klang: schellen, pegel: -34, hall: 0.14, lage: -0.4, locker: 0.005).muster('5.3.4.3.', takt: 25, anzahl: 40);
  return p;
}

/// Letzter Tanz 1764 „Dreißig Briefe“ auf G: In jedem Takt steht derselbe Satz, „Ihrer Nichte geht es gut“, dreißig Jahre lang.
/// Nach jedem kommt ein Siegel darauf. Erst den dreißigsten macht jemand auf.
Partitur ballBriefe() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 33, raum: Raum.saal, samen: 1825, glanz: 2.1);
  const akk = ['G3+B3+D4', 'G3+B3+E4', 'G3+C4+E4', 'F#3+A3+D4', 'G3+B3+D4', 'F#3+B3+D4', 'G3+C4+E4', 'F#3+A3+D4', 'G3+B3+E4', 'G3+C4+E4', 'A3+C4+E4', 'F#3+B3+D#4', 'G3+B3+E4', 'G3+B3+D4', 'G3+C4+E4', 'F#3+A3+D4', //
    'G3+B3+D4', 'G3+B3+E4', 'A3+C4+E4', 'F#3+A3+D4', 'F#3+B3+D4', 'G3+B3+E4', 'G3+C4+E4', 'F#3+A3+D4', 'G3+B3+E4', 'A3+C4+E4', 'F#3+A3+D4', 'G3+B3+E4', 'G3+C4+E4', 'F#3+C4+D4'];
  const bass = ['G2', 'E3', 'C3', 'D3', 'B2', 'B2', 'C3', 'D3', 'E3', 'C3', 'A2', 'B2', 'E3', 'G2', 'C3', 'D3', 'G2', 'E3', 'A2', 'D3', 'B2', 'E3', 'C3', 'D3', 'E3', 'A2', 'D3', 'E3', 'C3', 'D3'];
  // Ih-rer Nich-te geht es gut.
  String brief(int i) {
    final [a, b, c] = akk[i].split('+');
    return '$c:.5 $c:.5 $b:.5 $b:.5 $c:.5 $b:.5 $a:.8 r:.2 |';
  }

  String briefe(int von, int bis) => [for (var i = von; i <= bis; i++) brief(i - 1)].join(' ');
  // Sie wird größer: Der Satz wandert von der Spieluhr bis zur Geige.
  p.stimme('spieluhr', klang: spieluhr, pegel: -23, hall: 0.36, lage: 0.2, locker: 0.006).spiele(briefe(1, 6), um: 24, v: 0.42);
  p.stimme('celesta', klang: celesta, pegel: -22.5, hall: 0.34, lage: 0.1, locker: 0.01).spiele(briefe(7, 12), takt: 7, um: 24, v: 0.42);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.34, lage: -0.05, locker: 0.014).spiele(briefe(13, 18), takt: 13, um: 12, v: 0.42);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.3, lage: 0.08, locker: 0.014).spiele(briefe(19, 24), takt: 19, um: 12, v: 0.44);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21, hall: 0.32, lage: -0.15, locker: 0.014)
    ..spiele(briefe(25, 29), takt: 25, um: 12, v: 0.48)
    ..spiele('D5:1 D5:1 C5:1 A4:1 | B4:3 G4:.8 r:.2 | G4:3 r:1 | r:4 |', takt: 30, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.34, lage: -0.2, locker: 0.02)
    ..spiele([for (final (i, b) in bass.indexed) i < 12 ? 'r:4 |' : '$b:3.8 r:.2 |'].join(' '), v: 0.38)
    ..spiele('G2:7.4 r:.6 | r:4 |', takt: 31, v: 0.38);
  p.stimme('harfe', klang: harfe, pegel: -26, hall: 0.36, lage: -0.35, locker: 0.012)
    ..spiele([for (final b in bass) '$b:2 r:2 |'].join(' '), v: 0.36)
    ..zerlege(akk.sublist(12, 29).join(' '), '..1.2.1.', takt: 13, v: 0.28)
    ..zerlege('F#3+C4+D4 G3+B3+D4', '01234543', takt: 30, v: 0.34)
    ..spiele('G3:.5 B3:.5 D4:.5 G4:.5 B4:.5 D5:.5 G5:1 | r:4 |', takt: 32, v: 0.32);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.44, lage: 0.05, locker: 0.03)
    ..begleite(akk.sublist(18).join(' '), const ['0:3.8@.28'], takt: 19, v: 0.32)
    ..begleite('G3+B3+D4', const ['0:7@.34'], takt: 31, v: 0.36);
  // Wachs, Siegel, fertig. Auf dem dreißigsten bricht es.
  p.stimme('siegel', klang: trommelDum, pegel: -27, hall: 0.2, lage: 0.3, locker: 0.006).muster('......6.', anzahl: 29);
  p.stimme('bricht', klang: schnipsen, pegel: -31, hall: 0.26, lage: 0.3, locker: 0.004).muster('7.......', takt: 30);
  return p;
}

/// Verhör „Wie aufmerksam“ auf D: eine sehr höfliche Gavotte. Er bedankt sich für nichts, und bei jeder Verbeugung wird es kälter.
Partitur verhoerFeranis() {
  final p = Partitur(tempo: 112, zaehler: 4, takte: 48, raum: Raum.saal, samen: 1826, glanz: 1.5);
  const akk = 'F3+A3+D4 G3+Bb3+D4 E3+A3+C#4 F3+A3+D4 F3+Bb3+D4 G3+Bb3+D4 G3+Bb3+E4 E3+A3+C#4', mitte = 'F3+A3+C4 E3+G3+C4 F3+A3+D4 F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 E3+A3+C#4 E3+A3+C#4';
  const gavotte = 'A4:.5 D5:.5 F5:1 E5:.5 D5:.5 A4:.6 r:.4 | Bb4:.5 D5:.5 G5:1 F5:.5 D5:.5 Bb4:.6 r:.4 | C#5:.5 E5:.5 A5:1 G5:.5 E5:.5 C#5:.6 r:.4 | D5:1 F5:.5 E5:.5 D5:1 r:1 | '
      'F5:.5 D5:.5 Bb4:1 D5:.5 F5:.5 Bb5:.6 r:.4 | G5:.5 D5:.5 Bb4:1 D5:.5 G5:.5 D5:.6 r:.4 | E5:.5 G5:.5 Bb5:1 G5:.5 E5:.5 Bb4:.6 r:.4 | A4:2 r:2 |';
  const plaudert = 'C5:1.5 D5:.5 C5:1 A4:.6 r:.4 | G4:1.5 C5:.5 E5:1.6 r:.4 | F5:1.5 E5:.5 D5:1 A4:.6 r:.4 | Bb4:2.6 r:1.4 | C5:1.5 F5:.5 A5:1.6 r:.4 | G5:1 F5:.5 D5:.5 Bb4:1.6 r:.4 | A4:1 C#5:1 E5:1.6 r:.4 | C#5:2 r:2 |';
  const bass = 'D3 A2 | G2 D3 | A2 E3 | D3 - | Bb2 F2 | G2 D3 | E3 Bb2 | A2 -', bassMitte = 'F2 C3 | C3 G2 | D3 A2 | Bb2 F2 | F2 C3 | G2 D3 | A2 E3 | A2 -';
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12, locker: 0.006)
    ..spiele(geht(bass), v: 0.46)
    ..spiele(geht(bass), takt: 9, v: 0.48)
    ..spiele(geht(bassMitte), takt: 17, v: 0.46)
    ..spiele(geht('D3 - | G2 - | A2 - | D3 - | Bb2 - | G2 - | E3 - | A2 -'), takt: 25, v: 0.38)
    ..spiele(geht(bass), takt: 33, v: 0.5)
    ..spiele(geht(bass), takt: 41, v: 0.52);
  p.stimme('cembalo', klang: cembalo, pegel: -21.5, hall: 0.2, lage: -0.2, locker: 0.006)
    ..spiele(gavotte, v: 0.5)
    ..begleite(akk, const ['0:.6@.38 2:.6@.34'], takt: 9, v: 0.38)
    ..zerlege(mitte, '0.1.2.1.', takt: 17, v: 0.36)
    ..begleite(akk, const ['0:3@.3'], takt: 25, v: 0.32)
    ..spiele(gavotte, takt: 33, v: 0.5)
    ..begleite(akk, const ['0:.6@.4 1:.5@.3 2:.6@.36 3:.5@.3'], takt: 41, v: 0.4);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.24, lage: 0.15, locker: 0.012)
    ..spiele(gavotte, takt: 9, v: 0.48)
    ..spiele(gavotte, takt: 41, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.26, lage: 0.05, locker: 0.014).spiele(plaudert, takt: 17, v: 0.46);
  p.stimme('zupfer', klang: pizzicato, pegel: -25.5, hall: 0.18, lage: 0.32, locker: 0.005)
    ..begleite(akk, const ['1:.4@.36 3:.4@.36'], takt: 9, v: 0.4)
    ..begleite(akk, const ['1:.4@.36 3:.4@.36'], takt: 33, v: 0.4);
  // Rosinen, sauber in einer Reihe.
  p.stimme('rosinen', klang: glas, pegel: -30, hall: 0.36, lage: 0.42, locker: 0.004)
    ..spiele('r:2 D6:.5 D6:.5 D6:.5 r:.5 | r:12 | r:2 A5:.5 A5:.5 A5:.5 r:.5 | r:12 |', takt: 25, v: 0.36)
    ..spiele('r:2.5 A5:.5 A5:.5 r:.5 |', takt: 16, v: 0.34);

  // --- Spannung: Er kennt die dritte Stufe ---
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -23.5, hall: 0.28, lage: -0.1, locker: 0.014)
    ..spiele('D3:3.6 r:.4 | D3:3.6 r:.4 | C#3:3.6 r:.4 | D3:3.6 r:.4 | Bb2:3.6 r:.4 | G2:3.6 r:.4 | Bb2:3.6 r:.4 | A2:2.8 r:1.2 |', takt: 9, v: 0.42)
    ..spiele('F3:3.6 r:.4 | E3:3.6 r:.4 | D3:3.6 r:.4 | D3:3.6 r:.4 | C3:3.6 r:.4 | Bb2:3.6 r:.4 | A2:3.6 r:.4 | A2:2.8 r:1.2 |', takt: 17, v: 0.42)
    // Die vier Töne: d, f, cis, a.
    ..spiele('D3:3.6 r:.4 | D3:3.6 r:.4 | E3:3.6 r:.4 | F3:3.6 r:.4 | F3:3.6 r:.4 | D3:3.6 r:.4 | E3:3.6 r:.4 | C#3:2 A2:1 r:1 |', takt: 25, v: 0.5)
    ..spiele('D3:3.6 r:.4 | D3:3.6 r:.4 | C#3:3.6 r:.4 | D3:3.6 r:.4 | Bb2:3.6 r:.4 | G2:3.6 r:.4 | Bb2:3.6 r:.4 | A2:2.8 r:1.2 |', takt: 33, v: 0.48)
    ..spiele('D4:2 F4:1.6 r:.4 | D4:2 Bb3:1.6 r:.4 | C#4:2 A3:1.6 r:.4 | D4:2 A3:1.6 r:.4 | Bb3:2 F3:1.6 r:.4 | Bb3:2 G3:1.6 r:.4 | E3:2 G3:1.6 r:.4 | A2:3 r:1 |', takt: 41, v: 0.52);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -27.5, hall: 0.3, lage: -0.35)
    ..spiele('D5:4 | D5:4 | E5:4 | F5:4 | D5:4 | D5:4 | E5:4 | E5:3 r:1 |', v: 0.32)
    ..spiele('F5:4 | G5:4 | F5:4 | F5:4 | F5:4 | G5:4 | E5:4 | E5:3 r:1 |', takt: 17, v: 0.36)
    ..spiele('A4:4 | Bb4:4 | A4:4 | A4:4 | Bb4:4 | Bb4:4 | Bb4:4 | A4:3 r:1 |', takt: 25, v: 0.44)
    ..spiele('A5:4 | G5:4 | A5:4 | A5:4 | F5:4 | G5:4 | G5:4 | A5:3 r:1 |', takt: 41, v: 0.44);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -25.5, hall: 0.08, locker: 0)
    ..muster('8.......', takt: 9, anzahl: 16, dauer: 0.5)
    ..muster('8.7.....', takt: 25, anzahl: 24, dauer: 0.45);
  p.stimme('zeiger', klang: uhrtick, stamm: 'spannung', pegel: -33, hall: 0.12, lage: 0.4, locker: 0).muster('5.3.4.3.', anzahl: 48);
  return p;
}

/// Das Menuett der Spieluhr, wie es klingt, wenn es hell wird: G-Dur.
final _hell = maskeMenuett.replaceAll('Bb', 'B').replaceAll('Eb', 'E').replaceAll('F5', 'F#5');
const _hellAkk = 'G3+B3+D4 F#3+A3+D4 G3+C4+E4 F#3+A3+D4 G3+B3+D4 F#3+C4+D4 G3+B3+D4 G3+B3+D4 F#3+B3+D4 G3+C4+E4 F#3+C4+D4 G3+B3+D4 G3+B3+E4 A3+C4+E4 G3+B3+D4/F#3+A3+D4/F#3+A3+D4 G3+B3+D4';
final _hellWann = [for (final a in _hellAkk.split(' ')) a.contains('/') ? '0:.95 1:1.9' : '0:2.8'];
const _hellBass = 'G2:1 r:1 G2:1 | F#2:1 r:1 D2:1 | C3:1 r:1 C3:1 | D3:1 D2:1 r:1 | G2:1 r:1 B2:1 | A2:1 r:1 F#2:1 | G2:1 r:1 D3:1 | G2:1 D3:1 r:1 | '
    'B2:1 r:1 D3:1 | C3:1 r:1 E3:1 | D3:1 r:1 D2:1 | G2:1 r:1 D3:1 | E3:1 r:1 E3:1 | C3:1 r:1 C3:1 | D3:2 D2:1 | G2:1 D2:1 r:1 |';

/// Letzter Tanz 1764 „Aschermittwoch“ auf G: Das Wasser geht zurück, die Kerzen sind aus, und das alte Menuett ist auf einmal in Dur.
Partitur ballAsche() {
  final p = Partitur(tempo: 78, zaehler: 3, takte: 48, raum: Raum.saal, samen: 1827, glanz: 2.2);
  p.stimme('harfe', klang: harfe, pegel: -24, hall: 0.4, lage: -0.3, locker: 0.014)
    ..zerlege('G3+B3+D4 G3+C4+E4 G3+B3+D4 F#3+A3+D4', '012345', v: 0.3)
    ..zerlege(_hellAkk.replaceFirst('G3+B3+D4/F#3+A3+D4/F#3+A3+D4', 'F#3+A3+D4'), '0.1.2.', takt: 5, v: 0.32)
    ..zerlege('G3+B3+E4 F#3+B3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 F#3+C4+D4 F#3+A3+D4', '012321', takt: 21, v: 0.32)
    ..zerlege(_hellAkk.replaceFirst('G3+B3+D4/F#3+A3+D4/F#3+A3+D4', 'F#3+A3+D4'), '012123', takt: 29, v: 0.34)
    ..spiele('G3:.5 B3:.5 D4:.5 G4:.5 B4:.5 D5:.5 | G5:2 r:1 | r:6 |', takt: 45, v: 0.3);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.36, lage: 0.08, locker: 0.018).spiele(_hell, takt: 5, v: 0.42);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.4, lage: 0.2, locker: 0.018)
    ..spiele('G5:2 E5:.9 r:.1 | D5:2 B4:.9 r:.1 | E5:1 G5:1 C6:.9 r:.1 | B5:2.4 r:.6 | C6:1 A5:1 E5:1 | G5:2 E5:.9 r:.1 | D5:1 F#5:1 C5:1 | D5:2.4 r:.6 |', takt: 21, v: 0.42)
    ..spiele(_hell, takt: 29, um: 12, v: 0.36);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.36, lage: -0.15, locker: 0.018).spiele(_hell, takt: 29, v: 0.44);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23, hall: 0.36, lage: -0.2, locker: 0.02)
    ..spiele('G2:2.8 r:.2 | D3:2.8 r:.2 | C3:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 | B2:2.8 r:.2 | C3:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 | E3:2.8 r:.2 | A2:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 |', takt: 5, v: 0.36)
    ..spiele('E3:2.8 r:.2 | B2:2.8 r:.2 | C3:2.8 r:.2 | G2:2.8 r:.2 | A2:2.8 r:.2 | E3:2.8 r:.2 | D3:2.8 r:.2 | D3:2.8 r:.2 |', takt: 21, v: 0.36)
    ..spiele('G2:2.8 r:.2 | D3:2.8 r:.2 | C3:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 | G2:2.8 r:.2 | B2:2.8 r:.2 | C3:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 | E3:2.8 r:.2 | A2:2.8 r:.2 | D3:2.8 r:.2 | G2:2.8 r:.2 |', takt: 29, v: 0.42)
    ..spiele('G2:5.6 r:.4 | r:6 |', takt: 45, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27.5, hall: 0.46, lage: 0.05, locker: 0.03)
    ..begleite('G3+B3+E4 F#3+B3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 F#3+C4+D4 F#3+A3+D4', const ['0:2.9@.28'], takt: 21, v: 0.32)
    ..begleite(_hellAkk, _hellWann, takt: 29, v: 0.34);
  // Eine Glocke, die nicht mehr läutet, weil Karneval ist.
  p.stimme('glocke', klang: glockeRohr, pegel: -31, hall: 0.6, lage: 0.45, locker: 0.02)
    ..spiele('G4:3 | r:9 |', takt: 1, v: 0.36)
    ..spiele('G4:3 | r:9 |', takt: 21, v: 0.32)
    ..spiele('G4:3 | r:9 |', takt: 45, v: 0.34);
  return p;
}

/// Letzter Tanz 1764 „Der letzte Tanz“ auf G: noch einmal alles. Erst die Spieluhr allein, dann die Sonne, dann das ganze Haus, in Dur und mit Hüpfer.
/// Zum Schluss stehen alle still, und der Pfau tanzt.
Partitur ballLetzter() {
  final p = Partitur(tempo: 141, zaehler: 3, takte: 86, raum: Raum.saal, samen: 1828, glanz: 1.6);
  final verbeugt = maskeVerbeugt;
  p.stimme('spieluhr', klang: spieluhr, pegel: -23, hall: 0.3, lage: 0.25, locker: 0.004)
    ..spiele(maskeMenuett, um: 12, v: 0.5)
    ..spiele(_hell, takt: 65, um: 12, v: 0.44)
    // Der Pfau zählt nicht mit. Er tanzt einfach weiter.
    ..spiele('r:1 D6:.5 E6:.5 D6:1 | B5:1 G5:1 r:1 | r:9 |', takt: 81, v: 0.44);
  p.stimme('bass', klang: pizzicato, pegel: -24, hall: 0.14, lage: -0.05, locker: 0.005)
    ..spiele(maskeBass, v: 0.44)
    ..spiele(sonnenBass, takt: 17, v: 0.46);
  p.stimme('kontrabass', klang: kontrabass, pegel: -23, hall: 0.12, locker: 0.005)
    ..spiele(_hellBass, takt: 33, v: 0.52)
    ..spiele(sonnenBass, takt: 49, um: 0, v: 0.5)
    ..spiele(_hellBass, takt: 65, v: 0.56)
    ..spiele('G2:1 r:14 |', takt: 81, v: 0.56);
  p.stimme('mandoline', klang: mandoline, pegel: -21.5, hall: 0.18, lage: 0.3, locker: 0.007)
    ..spiele(sonnenTrio, takt: 17, v: 0.5)
    ..begleite(_hellAkk, const ['1:.5@.36 2:.5@.32'], takt: 33, um: 12, v: 0.38)
    ..spiele(sonnenTrio, takt: 49, v: 0.52)
    ..begleite(_hellAkk, const ['0:.5@.42 1:.5@.36 1.5:.3@.26 2:.5@.34'], takt: 65, um: 12, v: 0.42);
  p.stimme('harfe', klang: harfe, pegel: -26, hall: 0.26, lage: -0.3, locker: 0.008)
    ..zerlege(sonnenHarmonie, '0.1.2.', takt: 17, v: 0.36)
    ..zerlege(sonnenHarmonie, '012321', takt: 49, v: 0.38);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20.5, hall: 0.24, lage: -0.2, locker: 0.012)
    ..spiele(_hell, takt: 33, v: 0.52)
    ..spiele(sonnenTrio, takt: 49, v: 0.46)
    ..spiele(_hell, takt: 65, um: 12, v: 0.52)
    ..spiele('G5:1 r:14 |', takt: 81, v: 0.54);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.28, lage: 0.15, locker: 0.012)
    ..spiele('D5:2.6 r:.4 | A4:2.6 r:.4 | G4:2.6 r:.4 | D5:2.6 r:.4 | E5:2.6 r:.4 | B4:2.6 r:.4 | A4:2.6 r:.4 | B4:2.6 r:.4 | G5:2.6 r:.4 | F#5:2.6 r:.4 | E5:2.6 r:.4 | G4:2.6 r:.4 | E5:2.6 r:.4 | D5:2.6 r:.4 | C5:2.6 r:.4 | B4:2.4 r:.6 |', takt: 17, v: 0.36)
    ..spiele(sonnenTrio, takt: 49, um: 12, v: 0.44)
    ..spiele(_hell, takt: 65, um: 12, v: 0.42);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.24, lage: 0.05, locker: 0.012)
    ..spiele('B3:2 D4:.9 r:.1 | D4:2.6 r:.4 | E4:2.6 r:.4 | F#4:2 r:1 | B3:2 D4:.9 r:.1 | F#4:2.6 r:.4 | G4:2.6 r:.4 | D4:2.4 r:.6 | F#4:2.6 r:.4 | E4:2.6 r:.4 | A4:2.6 r:.4 | G4:2.4 r:.6 | B4:2.6 r:.4 | C5:2.6 r:.4 | D4:2.6 r:.4 | D4:2.4 r:.6 |', takt: 33, v: 0.42)
    ..spiele('B3:2 D4:.9 r:.1 | D4:2.6 r:.4 | E4:2.6 r:.4 | F#4:2 r:1 | B3:2 D4:.9 r:.1 | F#4:2.6 r:.4 | G4:2.6 r:.4 | D4:2.4 r:.6 | F#4:2.6 r:.4 | E4:2.6 r:.4 | A4:2.6 r:.4 | G4:2.4 r:.6 | B4:2.6 r:.4 | C5:2.6 r:.4 | D4:2.6 r:.4 | D4:2.4 r:.6 |', takt: 65, v: 0.44);
  p.stimme('cembalo', klang: cembalo, pegel: -28, hall: 0.16, lage: -0.4, locker: 0.005)
    ..begleite(verbeugt, const ['1:.5@.32 2:.5@.3'], v: 0.36)
    ..begleite(_hellAkk, const ['0:.6@.4 1:.5@.34 2:.5@.32'], takt: 65, v: 0.42);
  p.stimme('streicher', klang: streicher, pegel: -27.5, hall: 0.36, lage: 0.05, locker: 0.02)
    ..begleite(sonnenHarmonie, const ['0:2.8@.36'], takt: 49, v: 0.38)
    ..begleite(_hellAkk, _hellWann, takt: 65, v: 0.44)
    ..begleite('G3+B3+D4', const ['0:1.4@.5'], takt: 81, v: 0.5);
  // Jetzt auch mit Hüpfer.
  p.stimme('fuesse', klang: trommelDum, pegel: -27, hall: 0.18, lage: -0.1, locker: 0.004)
    ..muster('6.....', takt: 33, anzahl: 16)
    ..muster('6..4..', takt: 49, anzahl: 16)
    ..muster('7..5.4', takt: 65, anzahl: 16);
  p.stimme('schellen', klang: schellen, pegel: -32, hall: 0.2, lage: 0.4, locker: 0.005)
    ..muster('4..3.3', takt: 49, anzahl: 16)
    ..muster('6..4.4', takt: 65, anzahl: 16);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23, hall: 0.2, lage: 0.3, locker: 0.012)
    ..spiele('G2:2.6 r:.4 | D3:2.6 r:.4 | C3:2.6 r:.4 | D3:2 r:1 | G2:2.6 r:.4 | A2:2.6 r:.4 | G2:2.6 r:.4 | G2:2.4 r:.6 | B2:2.6 r:.4 | C3:2.6 r:.4 | D3:2.6 r:.4 | G2:2.4 r:.6 | E3:2.6 r:.4 | C3:2.6 r:.4 | D3:2.6 r:.4 | G2:2.4 r:.6 |', takt: 65, v: 0.42)
    // Und so klingt das, wenn ihm etwas gefällt.
    ..spiele('r:9 | r:1 D4:.3 G4:.9 r:.8 | r:.5 G2:1 r:1.5 | r:3 |', takt: 81, v: 0.46);
  p.stimme('werk', klang: uhrtick, pegel: -34, hall: 0.16, lage: 0.4, locker: 0).muster('5.3.4.', takt: 81, anzahl: 5);
  return p;
}
