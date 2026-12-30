import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import 'maskenball.dart';

// Musik für die lange Geschichte zu „Letzter Tanz 1764“ („Nur für einen Abend“). Alles in der Welt der großen Spieluhr: g-Moll und G-Dur.

/// Zwei Bassnoten je Takt zu sechs Achteln: `'G2 D3 | F2 -'`, ein Strich ist eine Pause.
String _wiegt(String s) => [for (final t in s.split('|')) '${t.trim().split(' ').map((n) => n == '-' ? 'r:3' : '$n:2 r:1').join(' ')} |'].join(' ');

/// Zwei Bassnoten je Takt zu vier Vierteln, kurz gezupft.
String _geht(String s) => [for (final t in s.split('|')) '${t.trim().split(' ').map((n) => n == '-' ? 'r:2' : '$n:.9 r:1.1').join(' ')} |'].join(' ');

/// Letzter Tanz 1764 „Exzellenz von Vertretung“ auf G: Jemand kommt als jemand anders zu Besuch und verbeugt sich immer einen Schlag zu spät.
Partitur ballVertretung() {
  final p = Partitur(tempo: 114, zaehler: 3, takte: 48, raum: Raum.saal, samen: 1801, glanz: 1.4);
  const akk = 'G3+B3+D4 F#3+A3+D4 G3+B3+D4 G3+C4+E4 A3+C4+E4 F#3+A3+D4 G3+B3+D4 G3+B3+D4 G3+B3+E4 F#3+B3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+C#4+E4 F#3+A3+D4 G3+B3+D4';
  const akkMitte = 'G3+B3+E4 F#3+B3+D#4 G3+B3+E4 G3+C4+E4 A3+C4+E4 F#3+B3+D#4 G3+B3+E4 F#3+B3+D#4 G3+C4+E4 F#3+A3+D4 G3+B3+D4 G3+B3+E4 A3+C4+E4 G3+C#4+E4 F#3+A3+D4 F#3+C4+D4';
  const lied = 'D5:.5 B4:.5 G4:.5 r:.5 D5:1 | A4:.5 F#4:.5 D4:.5 r:.5 D5:1 | B4:.5 D5:.5 G5:1.4 r:.6 | E5:1 C5:.5 D5:.5 E5:1 | A4:.5 C5:.5 E5:.5 r:.5 A5:1 | F#5:.5 E5:.5 D5:.5 r:.5 A4:1 | B4:.5 C5:.5 B4:.5 A4:.5 G4:1 | G4:1.4 r:1.6 | '
      'E5:.5 G5:.5 B5:.5 r:.5 G5:1 | F#5:.5 D5:.5 B4:.5 r:.5 D5:1 | E5:.5 F#5:.5 G5:1 E5:1 | D5:1.4 r:.6 B4:1 | C5:.5 D5:.5 E5:.5 r:.5 C5:1 | C#5:.5 E5:.5 G5:.5 r:.5 E5:1 | F#5:.5 A5:.5 F#5:.5 E5:.5 D5:1 | G5:1.4 r:1.6 |';
  const bass = 'G2:.9 r:1.1 D3:.9 r:.1 | D3:.9 r:1.1 A2:.9 r:.1 | G2:.9 r:1.1 B2:.9 r:.1 | C3:.9 r:1.1 G2:.9 r:.1 | A2:.9 r:1.1 E3:.9 r:.1 | D3:.9 r:1.1 F#2:.9 r:.1 | G2:.9 r:.1 D3:.9 r:.1 B2:.9 r:.1 | G2:.9 r:2.1 | '
      'E3:.9 r:1.1 B2:.9 r:.1 | B2:.9 r:1.1 F#3:.9 r:.1 | C3:.9 r:1.1 E3:.9 r:.1 | G2:.9 r:1.1 D3:.9 r:.1 | A2:.9 r:1.1 C3:.9 r:.1 | A2:.9 r:1.1 C#3:.9 r:.1 | D3:.9 r:1.1 D2:.9 r:.1 | G2:.9 r:2.1 |';
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -22, hall: 0.18, lage: -0.25, locker: 0.01)
    ..spiele(bass, v: 0.5)
    ..spiele('E3:.9 B2:.9 r:1.2 | B2:.9 F#2:.9 r:1.2 | E3:.9 G2:.9 r:1.2 | C3:.9 G2:.9 r:1.2 | A2:.9 E3:.9 r:1.2 | B2:.9 F#3:.9 r:1.2 | E3:.9 B2:.9 r:1.2 | B2:.9 r:1.1 B2:.9 r:.1 | '
        'C3:.9 G3:.9 r:1.2 | D3:.9 A2:.9 r:1.2 | G2:.9 D3:.9 r:1.2 | E3:.9 B2:.9 r:1.2 | A2:.9 C3:.9 r:1.2 | A2:.9 C#3:.9 r:1.2 | D3:.9 F#3:.9 r:1.2 | D3:.9 D2:.9 r:1.2 |', takt: 17, v: 0.44)
    ..spiele(bass, takt: 33, v: 0.54);
  p.stimme('mandoline', klang: mandoline, pegel: -21, hall: 0.22, lage: 0.22, locker: 0.008)
    ..spiele(lied, v: 0.54)
    ..begleite(akkMitte, const ['1:.4@.34 2:.4@.3'], takt: 17, um: 12, v: 0.34)
    ..spiele(lied, takt: 33, v: 0.58);
  p.stimme('cembalo', klang: cembalo, pegel: -28, hall: 0.2, lage: -0.35, locker: 0.006)
    ..begleite(akk, const ['1:.5@.34 2:.5@.3'], takt: 9, v: 0.36, um: 0)
    ..zerlege(akkMitte, '0.1.2.', takt: 17, v: 0.34)
    ..begleite(akk, const ['0:.6@.42 1:.5@.34 2:.5@.3'], takt: 33, v: 0.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.28, lage: 0.05, locker: 0.012)
    .spiele('E4:1.5 G4:.5 B4:.8 r:.2 | D#5:1.5 B4:.5 F#4:.8 r:.2 | G4:1.5 B4:.5 E5:.8 r:.2 | C5:1 E5:.5 D5:.5 C5:1 | A4:1.5 C5:.5 E5:1 | D#5:1 F#5:.5 E5:.5 D#5:1 | E5:1.5 B4:.5 G4:1 | F#4:2.2 r:.8 | '
        'G4:1.5 C5:.5 E5:1 | F#4:1.5 A4:.5 D5:1 | B4:1 D5:.5 C5:.5 B4:1 | G4:2 E4:.8 r:.2 | A4:1.5 C5:.5 E5:1 | E5:1 C#5:.5 B4:.5 A4:1 | A4:1 D5:.5 E5:.5 F#5:1 | D5:1 C5:.5 B4:.5 A4:1 |', takt: 17, v: 0.48);
  // Beim dritten Mal verbeugt sich noch jemand, und zwar richtig.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -22.5, hall: 0.34, lage: 0.35, locker: 0.012)
    .spiele('r:2 B4:.8 r:.2 | r:2 F#4:.8 r:.2 | r:1 B4:.5 D5:.5 G5:.8 r:.2 | G5:2 E5:.8 r:.2 | r:2 C5:.8 r:.2 | r:2 F#5:.8 r:.2 | D5:1 B4:.9 r:1.1 | r:1 B4:.5 D5:.5 G5:.6 r:.4 | '
        'r:2 E5:.8 r:.2 | r:2 F#5:.8 r:.2 | C5:2 G4:.8 r:.2 | B4:1.4 r:.6 D5:.8 r:.2 | r:2 E5:.8 r:.2 | r:2 G5:.8 r:.2 | A5:1.8 r:.2 F#5:.8 r:.2 | B5:1.4 r:1.6 |', takt: 33, v: 0.44);
  p.stimme('harfe', klang: harfe, pegel: -28, hall: 0.3, lage: 0.4, locker: 0.008).zerlege(akk, '012...', takt: 33, um: 12, v: 0.34);
  // Eusebios Topfdeckel, sehr feierlich.
  p.stimme('deckel', klang: glas, pegel: -33, hall: 0.3, lage: -0.4, locker: 0.01)
    ..spiele('r:2 G5:.5@.5 r:.5 | r:21 | r:2 G5:.5@.5 r:.5 |', takt: 8)
    ..spiele('r:2 G5:.5@.5 r:.5 | r:21 | r:2 G5:.5@.6 r:.5 |', takt: 40);
  return p;
}

/// Letzter Tanz 1764 „Vier Dutzend Kerzen“ auf G: eine Furlana, wie man sie in den Gassen dieser Stadt getanzt hat, sechs Achtel, Punkt, Hüpfer.
Partitur ballFurlana() {
  final p = Partitur(tempo: 330, zaehler: 6, takte: 72, raum: Raum.saal, samen: 1802, glanz: 1.5);
  const akk = 'G3+Bb3+D4 F3+A3+C4 G3+Bb3+Eb4 F#3+A3+D4 G3+Bb3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4 F3+Bb3+D4 F3+A3+C4 G3+C4+Eb4 G3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4 F#3+A3+D4 G3+Bb3+D4';
  const lied = 'G4:1.5 A4:.5 Bb4:1 D5:2 r:1 | C5:1.5 Bb4:.5 A4:1 F4:2 r:1 | Bb4:1.5 C5:.5 D5:1 Eb5:2 G5:1 | F#5:1.5 E5:.5 D5:1 A4:2 r:1 | G5:1.5 F5:.5 D5:1 Bb4:2 D5:1 | Eb5:1.5 D5:.5 C5:1 G4:2 C5:1 | A4:1.5 Bb4:.5 C5:1 F#4:1 A4:1 D5:1 | G4:4 r:2 | '
      'D5:1.5 Eb5:.5 F5:1 Bb5:2 r:1 | A5:1.5 G5:.5 F5:1 C5:2 r:1 | Eb5:1.5 F5:.5 G5:1 C5:2 Eb5:1 | D5:1.5 C5:.5 Bb4:1 G4:2 r:1 | G4:1.5 Bb4:.5 Eb5:1 G5:1 F5:1 Eb5:1 | C5:1.5 D5:.5 Eb5:1 G5:1 Eb5:1 C5:1 | D5:1.5 C5:.5 A4:1 F#4:1 G4:1 A4:1 | G4:4 r:2 |';
  const bass = 'G2 D3 | F2 C3 | Eb3 Bb2 | D3 A2 | G2 D3 | C3 G2 | D3 D2 | G2 - | Bb2 F3 | F2 C3 | C3 G2 | G2 D3 | Eb3 Bb2 | C3 G2 | D3 D2 | G2 -';
  const akkHell = 'G3+B3+D4 G3+B3+D4 F#3+A3+D4 G3+B3+D4 G3+C4+E4 G3+B3+D4 F#3+A3+D4 G3+B3+D4 F#3+A3+D4 G3+B3+E4 A3+C4+E4 F#3+B3+D4 G3+C4+E4 G3+B3+D4 F#3+C4+D4 G3+B3+D4';
  const hell = 'B4:1.5 C5:.5 D5:1 G5:2 D5:1 | B4:1.5 C5:.5 D5:1 B4:2 r:1 | A4:1.5 B4:.5 D5:1 A5:2 F#5:1 | G5:1.5 D5:.5 B4:1 G4:2 r:1 | C5:1.5 D5:.5 E5:1 G5:2 E5:1 | D5:1.5 C5:.5 B4:1 D5:2 r:1 | A4:1.5 D5:.5 F#5:1 A5:1 F#5:1 D5:1 | G5:4 r:2 | '
      'F#5:1.5 E5:.5 D5:1 A5:2 F#5:1 | G5:1.5 F#5:.5 E5:1 B4:2 r:1 | E5:1.5 D5:.5 C5:1 A4:2 C5:1 | B4:1.5 D5:.5 F#5:1 D5:2 r:1 | E5:1.5 F#5:.5 G5:1 C5:1 D5:1 E5:1 | D5:1.5 B4:.5 G4:1 D5:2 B4:1 | C5:1.5 B4:.5 A4:1 F#4:1 A4:1 D5:1 | G4:4 r:2 |';
  // Acht Takte lang stimmen nur die Füße.
  p.stimme('fuesse', klang: trommelDum, pegel: -27, hall: 0.2, lage: -0.1, locker: 0.004)
    ..muster('6..4..', takt: 1, anzahl: 40)
    ..muster('5.....', takt: 41, anzahl: 16)
    ..muster('7..5.4', takt: 57, anzahl: 16);
  p.stimme('schellen', klang: schellen, pegel: -33, hall: 0.2, lage: 0.4, locker: 0.005)
    ..muster('5..3.3', takt: 5, anzahl: 36)
    ..muster('4..3.3 4..333', takt: 41, takteJeMuster: 2, anzahl: 8)
    ..muster('6..4.4', takt: 57, anzahl: 16);
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.1, locker: 0.005)
    ..spiele(_wiegt('G2 D3 | G2 D3 | G2 D3 | D3 D2'), takt: 5, v: 0.5)
    ..spiele(_wiegt(bass), takt: 9, v: 0.54)
    ..spiele(_wiegt(bass), takt: 25, v: 0.56)
    ..spiele(_wiegt('G2 D3 | G2 D3 | D3 A2 | G2 D3 | C3 G2 | G2 D3 | D3 A2 | G2 - | D3 A2 | E3 B2 | A2 E3 | B2 F#3 | C3 G2 | G2 D3 | D3 D2 | G2 -'), takt: 41, v: 0.44)
    ..spiele(_wiegt(bass), takt: 57, v: 0.62);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.26, lage: -0.18, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.52)
    ..spiele(lied, takt: 57, um: 12, v: 0.56);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.32, lage: 0.2, locker: 0.01)
    ..spiele(lied, takt: 25, v: 0.5)
    ..spiele(hell, takt: 41, v: 0.48);
  p.stimme('zweite', linie: LinienArt.klarinette, pegel: -24, hall: 0.26, lage: 0.02, locker: 0.012)
    .spiele('Bb4:3 G4:2.6 r:.4 | A4:3 C5:2.6 r:.4 | G4:3 Bb4:2.6 r:.4 | A4:3 F#4:2.6 r:.4 | Bb4:3 G4:2.6 r:.4 | G4:3 Eb4:2.6 r:.4 | C5:3 A4:2.6 r:.4 | Bb4:4 r:2 | '
        'F4:3 Bb4:2.6 r:.4 | A4:3 F4:2.6 r:.4 | G4:3 Eb4:2.6 r:.4 | Bb4:3 D5:2.6 r:.4 | Bb4:3 G4:2.6 r:.4 | Eb4:3 G4:2.6 r:.4 | A4:3 D4:2.6 r:.4 | Bb4:4 r:2 |', takt: 25, v: 0.42);
  p.stimme('mandoline', klang: mandoline, pegel: -25, hall: 0.2, lage: 0.32, locker: 0.007)
    ..begleite('G3+Bb3+D4 G3+Bb3+D4 G3+Bb3+D4 F#3+A3+D4', const ['0:.9@.4 2:.5@.3 3:.9@.36 5:.5@.3'], takt: 5, um: 12, v: 0.4)
    ..begleite(akk, const ['0:.9@.4 2:.5@.3 3:.9@.36 5:.5@.3'], takt: 9, um: 12, v: 0.4)
    ..begleite(akk, const ['0:.9@.4 2:.5@.3 3:.9@.36 5:.5@.3'], takt: 25, um: 12, v: 0.4)
    ..zerlege(akkHell, '012120', takt: 41, um: 12, v: 0.4)
    ..begleite(akk, const ['0:.9@.44 1:.5@.28 2:.5@.32 3:.9@.4 4:.5@.28 5:.5@.32'], takt: 57, um: 12, v: 0.44);
  p.stimme('cembalo', klang: cembalo, pegel: -27.5, hall: 0.18, lage: -0.4, locker: 0.005)
    ..begleite(akk, const ['0:1.4@.4 3:1.4@.34'], takt: 25, v: 0.42)
    ..begleite(akk, const ['0:1.4@.46 3:1.4@.4'], takt: 57, v: 0.48);
  // Der Dudelsack im hellen Teil ist ein Fagott, das zwei Töne aushält.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -25.5, hall: 0.2, lage: -0.25, locker: 0.01)
    .spiele('G2:11.6 r:.4 | D3:5.6 r:.4 | G2:5.6 r:.4 | C3:5.6 r:.4 | G2:5.6 r:.4 | D3:5.6 r:.4 | G2:5.6 r:.4 | D3:5.6 r:.4 | E3:5.6 r:.4 | A2:5.6 r:.4 | B2:5.6 r:.4 | C3:5.6 r:.4 | G2:5.6 r:.4 | D3:5.6 r:.4 | G2:4 r:2 |', takt: 41, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.34, lage: 0.08, locker: 0.016)
    .begleite(akk, const ['0:2.8@.4 3:2.6@.36'], takt: 57, v: 0.42);
  return p;
}

/// Letzter Tanz 1764 „Zwanzig Striche“ auf G: Vier Töne steigen immer dieselbe Treppe hinunter, und die Spieluhr macht in jedem Takt einen Strich.
/// Es sind genau zwanzig. Danach hört sie auf zu zählen.
Partitur ballStriche() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 28, raum: Raum.saal, samen: 1803, glanz: 2.2);
  const akk = 'G3+Bb3+D4 F3+A3+D4 G3+Bb3+D4 F#3+A3+D4';
  const bass = 'G2:2.8 D3:.9 r:.3 | F2:2.8 C3:.9 r:.3 | Eb2:2.8 Bb2:.9 r:.3 | D2:1.9 D3:1.6 r:.5 |';
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.18, locker: 0.012).spiele('$bass $bass $bass $bass $bass $bass $bass', v: 0.46);
  p.stimme('harfe', klang: harfe, pegel: -25.5, hall: 0.36, lage: -0.3, locker: 0.014)
    ..zerlege('$akk $akk', '0.1.2.1.', v: 0.34)
    ..zerlege('$akk $akk $akk', '0.1.2.1.', takt: 9, v: 0.36)
    ..zerlege(akk, '01212121', takt: 21, v: 0.38)
    ..begleite('G3+Bb3+D4 F3+A3+D4 G3+Bb3+D4', const ['0:3.4@.34'], takt: 25, v: 0.32);
  p.stimme('striche', klang: spieluhr, pegel: -27, hall: 0.46, lage: 0.28, locker: 0.006).spiele('D6:1 r:3 | ' * 20, takt: 5, v: 0.4);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.36, lage: -0.05, locker: 0.02)
    ..spiele('D4:2.8 Bb3:.9 r:.3 | A3:3.6 r:.4 | Bb3:2.8 G3:.9 r:.3 | A3:2.8 r:1.2 |', takt: 5, v: 0.44)
    ..spiele('G3:1.9 Bb3:1.8 r:.3 | A3:1.9 D4:1.8 r:.3 | Bb3:1.9 G3:1.8 r:.3 | A3:1.9 F#3:1.4 r:.7 |', takt: 13, v: 0.42)
    ..spiele('G3:3.6 r:.4 | F3:3.6 r:.4 | G3:3.6 r:.4 | D3:2.8 r:1.2 |', takt: 17, v: 0.36)
    ..spiele('D4:2 G3:1.8 r:.2 | D4:2 A3:1.8 r:.2 | G3:2 Bb3:1.8 r:.2 | A3:2 F#3:1.4 r:.6 |', takt: 21, v: 0.46);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -22.5, hall: 0.42, lage: 0.18, locker: 0.018)
    ..spiele('Bb4:1.5 A4:.5 G4:1.8 r:.2 | A4:1.5 F4:.5 D4:1.8 r:.2 | G4:1.5 Bb4:.5 D5:1.8 r:.2 | D5:1 A4:1 F#4:1.4 r:.6 |', takt: 9, v: 0.42)
    ..spiele('D5:2 Bb4:1 G4:.8 r:.2 | F5:2 D5:1 A4:.8 r:.2 | G5:2 D5:1 Bb4:.8 r:.2 | F#5:2 D5:1.4 r:.6 |', takt: 13, v: 0.44)
    ..spiele('Bb5:2 A5:1 G5:.8 r:.2 | F5:2 D5:1.8 r:.2 | G5:1 D5:1 Bb4:1.8 r:.2 | A4:2 F#4:1.4 r:.6 |', takt: 21, v: 0.44);
  // Die vier Töne, die durch jeden Fall gehen: g, b, fis, d.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23, hall: 0.36, lage: 0.1, locker: 0.018)
    .spiele('G4:1.9 Bb4:1.8 r:.3 | A4:2.8 F4:.9 r:.3 | D5:1.9 Bb4:1.8 r:.3 | F#4:1.9 D4:1.4 r:.7 |', takt: 17, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.42, lage: 0.05, locker: 0.03)
    ..begleite('$akk $akk $akk', const ['0:3.8@.36'], takt: 13, v: 0.36)
    ..begleite('G3+Bb3+D4 F3+A3+D4 G3+Bb3+D4 F#3+A3+D4', const ['0:3.8@.3'], takt: 25, v: 0.3);
  return p;
}

/// Setzt nach dem Takt `bis` jeder Stelle [still] leere Takte ein: `(1, 4, 1)` spielt die Takte 1 bis 4, dann steht einen Takt lang alles.
String _steht(String takte, List<(int, int, int)> stellen, {String leer = 'r:3'}) {
  final t = [for (final x in takte.split('|')) if (x.trim().isNotEmpty) x.trim()];
  return [
    for (final (von, bis, still) in stellen) ...[for (final x in t.sublist(von - 1, bis)) '$x |', for (var i = 0; i < still; i++) '$leer |'],
  ].join(' ');
}

/// Letzter Tanz 1764 „Wer sich rührt, ist raus“ auf G: das Menuett der Spieluhr, wie man es für das Statuenspiel braucht. Es bricht ab, wann es will,
/// und dann hört man nur noch ihr Werk ticken und jemanden, der auf einem Bein steht.
Partitur ballStatuen() {
  const moll = [(1, 4, 1), (5, 8, 2), (9, 11, 1), (12, 16, 2)], dur = [(1, 6, 1), (7, 8, 3), (9, 16, 1)], ende = [(1, 3, 1), (4, 16, 2)];
  final p = Partitur(tempo: 132, zaehler: 3, takte: 62, raum: Raum.saal, samen: 1804, glanz: 1.3);
  // Akkorde stehen im Dreivierteltakt auf den Schlägen zwei und drei.
  String zupft(String akk) => [for (final a in akk.split(' ')) 'r:1 ${a.split('/').first}:.5 r:.5 ${a.split('/').first}:.5 r:.5'].join(' | ');
  p.stimme('spieluhr', klang: spieluhr, pegel: -21.5, hall: 0.3, lage: 0.2, locker: 0.004)
    ..spiele(_steht(maskeMenuett, moll), um: 12, v: 0.52)
    ..spiele(_steht(maskeMenuett, ende), takt: 44, um: 12, v: 0.54);
  p.stimme('bass', klang: pizzicato, pegel: -23.5, hall: 0.16, lage: -0.1, locker: 0.005)
    ..spiele(_steht(maskeBass, moll), v: 0.52)
    ..spiele(_steht(sonnenBass, dur), takt: 23, v: 0.44)
    ..spiele(_steht(maskeBass, ende), takt: 44, v: 0.56);
  p.stimme('cembalo', klang: cembalo, pegel: -27.5, hall: 0.18, lage: -0.35, locker: 0.005)
    ..spiele(_steht(zupft(maskeHarmonie), moll), v: 0.4)
    ..spiele(_steht(zupft(maskeHarmonie), ende), takt: 44, v: 0.46);
  p.stimme('mandoline', klang: mandoline, pegel: -22, hall: 0.2, lage: 0.3, locker: 0.007).spiele(_steht(sonnenTrio, dur), takt: 23, v: 0.52);
  p.stimme('harfe', klang: harfe, pegel: -27, hall: 0.24, lage: -0.3, locker: 0.006).spiele(_steht(zupft(sonnenHarmonie), dur), takt: 23, v: 0.36);
  p.stimme('zweite', linie: LinienArt.klarinette, pegel: -24, hall: 0.22, lage: -0.05, locker: 0.012).spiele(_steht(maskeZweite, ende), takt: 44, v: 0.44);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -23.5, hall: 0.26, lage: 0.12, locker: 0.012).spiele(_steht(maskeMenuett, ende), takt: 44, v: 0.42);
  // Das Werk tickt immer weiter. Man hört es erst, wenn alles andere still ist.
  p.stimme('werk', klang: uhrtick, pegel: -33, hall: 0.16, lage: 0.4, locker: 0).muster('5.3.4.', anzahl: 62);
  // Jemand steht auf einem Bein, und zwar nicht mehr lange.
  p.stimme('wackelt', linie: LinienArt.fagott, pegel: -23, hall: 0.2, lage: 0.35, locker: 0.02)
    ..spiele('r:1 D3:.4 Eb3:.3 D3:.3 r:1 | r:1 Eb3:.3 C#3:.3 D3:.3 r:1.1 |', takt: 10, v: 0.4)
    ..spiele('r:1 D3:.5 E3:.3 D3:.2 r:1 | r:.5 E3:.3 C#3:.3 E3:.3 D3:.4 r:1.2 | r:3 |', takt: 32, v: 0.42)
    ..spiele('r:1.5 D3:.3 Eb3:.3 C#3:.3 r:.6 | G2:1 r:2 |', takt: 61, v: 0.44);
  return p;
}

/// Verhör „Gips und Gold“ auf C: Fiammetta redet, solange der Pinsel läuft. In den Pausen meldet sich ein Esel.
Partitur verhoerFiammetta() {
  final p = Partitur(tempo: 108, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 1805, glanz: 1.3);
  const akk = 'G3+C4+Eb4 G3+C4+Eb4 F3+Ab3+C4 G3+B3+D4 G3+C4+Eb4 Ab3+C4+Eb4 F3+Ab3+D4 G3+B3+D4';
  const mitte = 'G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 Ab3+C4+Eb4 G3+Bb3+Eb4 F3+Ab3+D4 G3+B3+D4';
  const still = 'G3+C4+Eb4 Ab3+C4+Eb4 F3+Ab3+C4 G3+B3+D4 G3+C4+Eb4 Ab3+C4+Eb4 F3+Ab3+D4 G3+B3+D4';
  const redet = 'C5:.5 D5:.5 Eb5:.5 D5:.5 C5:1 G4:.6 r:.4 | C5:.5 D5:.5 Eb5:.5 F5:.5 G5:1.6 r:.4 | Ab5:.5 G5:.5 F5:.5 Eb5:.5 C5:1 Ab4:.6 r:.4 | B4:.5 C5:.5 D5:.5 F5:.5 D5:1.6 r:.4 | '
      'Eb5:.5 D5:.5 C5:.5 G4:.5 Eb4:1 G4:.6 r:.4 | Ab4:.5 Bb4:.5 C5:.5 Eb5:.5 Ab5:1.6 r:.4 | F5:.5 Eb5:.5 D5:.5 C5:.5 Ab4:1 F4:.6 r:.4 | G4:1 B4:1 D5:.6 r:1.4 |';
  const bass = 'C3 G2 | C3 Eb3 | F2 C3 | G2 D3 | C3 G2 | Ab2 Eb3 | D3 F2 | G2 -';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.1, locker: 0.006)
    ..spiele(_geht(bass), v: 0.5)
    ..spiele(_geht(bass), takt: 9, v: 0.52)
    ..spiele(_geht('Eb3 Bb2 | Bb2 F2 | C3 G2 | G2 D3 | Ab2 Eb3 | Eb3 Bb2 | D3 F2 | G2 G2'), takt: 17, v: 0.5)
    ..spiele(_geht('C3 - | Ab2 - | F2 - | G2 - | C3 - | Ab2 - | D3 - | G2 -'), takt: 25, v: 0.4)
    ..spiele(_geht(bass), takt: 33, v: 0.56);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.18, lage: 0.05, locker: 0.012)
    ..spiele(redet, v: 0.5)
    ..spiele(redet, takt: 33, v: 0.54);
  p.stimme('zupfer', klang: pizzicato, pegel: -25, hall: 0.16, lage: 0.28, locker: 0.005)
    ..begleite(akk, const ['1:.4@.4 3:.4@.4'], v: 0.42)
    ..begleite(akk, const ['1:.4@.4 1.5:.3@.28 3:.4@.4'], takt: 9, v: 0.44)
    ..begleite(mitte, const ['1:.4@.36 3:.4@.36'], takt: 17, v: 0.4)
    ..begleite(akk, const ['1:.4@.4 1.5:.3@.3 3:.4@.4 3.5:.3@.3'], takt: 33, v: 0.46);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.2, lage: -0.2, locker: 0.012).spiele(redet, takt: 9, v: 0.46);
  p.stimme('mandoline', klang: mandoline, pegel: -21.5, hall: 0.2, lage: -0.25, locker: 0.008)
    .spiele('G4:1 Bb4:1 Eb5:1.6 r:.4 | D5:1 F5:1 Bb4:1.6 r:.4 | C5:1 Eb5:1 G5:1.6 r:.4 | F5:.5 Eb5:.5 D5:.5 Bb4:.5 G4:1.6 r:.4 | Ab4:1 C5:1 Eb5:1 Ab5:.6 r:.4 | G5:1 Eb5:1 Bb4:1.6 r:.4 | F5:1 D5:1 Ab4:1 F4:.6 r:.4 | G4:1 B4:1 D5:1.6 r:.4 |', takt: 17, v: 0.52);
  // Ih. Ah.
  p.stimme('esel', linie: LinienArt.fagott, pegel: -21.5, hall: 0.2, lage: 0.3, locker: 0.01)
    ..spiele('r:2.7 D4:.3 G2:.8 r:.2 | r:12 | r:2.2 F4:.3 G2:1.1 r:.4 |', takt: 4, v: 0.46)
    ..spiele('r:2.2 D4:.3 G2:.6 D4:.3 G2:.6 |', takt: 16, v: 0.46)
    ..spiele('r:2.2 F4:.3 G2:1.1 r:.4 |', takt: 40, v: 0.5);
  // Der Pinsel und ein Blatt Gold.
  p.stimme('pinsel', klang: besenKreis, pegel: -30, hall: 0.1, lage: 0.35, locker: 0.01, kette: [() => Filter.hoch(1800)]).muster('5...4...', anzahl: 40);
  p.stimme('gold', klang: glas, pegel: -31, hall: 0.36, lage: 0.45, locker: 0.02)
    ..spiele('r:3 C6:.5 Eb6:.5 | r:12 | r:3 Eb6:.5 C6:.5 | r:12 |', takt: 25, v: 0.36)
    ..spiele('r:3 G5:.5 Bb5:.5 | r:12 | r:3 C6:.5 Eb6:.5 | r:12 |', takt: 17, v: 0.3);

  // --- Spannung: Sie hat etwas in der Truhe ---
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -24, hall: 0.26, lage: 0.12, locker: 0.014)
    ..spiele('C3:3.6 r:.4 | Eb3:3.6 r:.4 | F3:3.6 r:.4 | D3:3.6 r:.4 | C3:3.6 r:.4 | C3:3.6 r:.4 | Ab2:3.6 r:.4 | G2:2.8 r:1.2 |', takt: 9, v: 0.42)
    ..spiele('C4:2 Eb4:1.6 r:.4 | C4:2 Ab3:1.6 r:.4 | F3:2 Ab3:1.6 r:.4 | B3:2 G3:1.6 r:.4 | C4:2 Eb4:1.6 r:.4 | Eb4:2 C4:1.6 r:.4 | Ab3:2 F3:1.6 r:.4 | G3:3 r:1 |', takt: 25, v: 0.48)
    ..spiele('C3:3.6 r:.4 | Eb3:3.6 r:.4 | F3:3.6 r:.4 | D3:3.6 r:.4 | C3:3.6 r:.4 | C3:3.6 r:.4 | Ab2:3.6 r:.4 | G2:2.8 r:1.2 |', takt: 33, v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -28, hall: 0.28, lage: -0.35)
    ..spiele('G4:4 | G4:4 | Ab4:4 | G4:4 | G4:4 | Ab4:4 | Ab4:4 | G4:3 r:1 |', v: 0.34)
    ..spiele('Bb4:4 | Bb4:4 | C5:4 | Bb4:4 | C5:4 | Bb4:4 | Ab4:4 | B4:3 r:1 |', takt: 17, v: 0.38)
    ..spiele('G4:4 | Ab4:4 | C5:4 | B4:4 | G4:4 | Ab4:4 | Ab4:4 | G4:3 r:1 |', takt: 25, v: 0.44)
    ..spiele('C5:4 | C5:4 | C5:4 | D5:4 | C5:4 | C5:4 | D5:4 | D5:3 r:1 |', takt: 33, v: 0.42);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -26, hall: 0.08, locker: 0)
    ..muster('8.......', takt: 9, anzahl: 16, dauer: 0.5)
    ..muster('8.7.....', takt: 25, anzahl: 16, dauer: 0.45);
  p.stimme('zeiger', klang: uhrtick, stamm: 'spannung', pegel: -33, hall: 0.12, lage: -0.4, locker: 0).muster('5.3.4.3.', anzahl: 40);
  p.stimme('truhe', klang: harfe, stamm: 'spannung', pegel: -27, hall: 0.3, lage: -0.15, locker: 0.01).zerlege(still, '0.1.2.1.', takt: 25, v: 0.36);
  return p;
}

/// Verhör „Eins, zwei, und“ auf G: Der Tanzmeister zählt alles mit, auch die Fragen. Was er nicht zählen kann, singt die Flöte.
Partitur verhoerTazio() {
  final p = Partitur(tempo: 126, zaehler: 3, takte: 56, raum: Raum.saal, samen: 1806, glanz: 1.1);
  const akk = 'G3+Bb3+D4 F#3+A3+D4 G3+Bb3+D4 G3+C4+Eb4 A3+C4+Eb4 G3+Bb3+D4 F#3+C4+D4 G3+Bb3+D4';
  const weit = 'F3+Bb3+D4 F3+A3+C4 G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 F3+Bb3+D4 G3+C#4+E4 F#3+A3+D4';
  const schritte = 'D5:.4 r:.6 D5:.4 r:.6 Eb5:.5 D5:.5 | C5:.4 r:.6 A4:.4 r:.6 D5:.6 r:.4 | Bb4:.4 r:.6 Bb4:.4 r:.6 C5:.5 Bb4:.5 | G4:.4 r:.6 C5:.4 r:.6 Eb5:.6 r:.4 | '
      'G5:.5 F5:.5 Eb5:.5 D5:.5 C5:.5 A4:.5 | Bb4:.4 r:.6 D5:.4 r:.6 G4:.6 r:.4 | A4:.5 Bb4:.5 C5:.5 A4:.5 F#4:.5 D4:.5 | G4:1 r:2 |';
  const singt = 'F5:2 D5:.9 r:.1 | C5:2 F5:.9 r:.1 | G5:2 Eb5:.9 r:.1 | D5:2.6 r:.4 | Eb5:2 G5:.9 r:.1 | F5:2 D5:.9 r:.1 | E5:2 C#5:.9 r:.1 | D5:2.6 r:.4 |';
  const bass = 'G2:.8 r:2.2 | D3:.8 r:2.2 | G2:.8 r:2.2 | C3:.8 r:2.2 | A2:.8 r:2.2 | G2:.8 r:2.2 | D3:.8 r:.2 A2:.8 r:.2 F#2:.8 r:.2 | G2:.8 r:2.2 |';
  const bassWeit = 'Bb2:1.8 F2:.8 r:.4 | F2:1.8 C3:.8 r:.4 | Eb3:1.8 Bb2:.8 r:.4 | Bb2:1.8 F2:.8 r:.4 | C3:1.8 G2:.8 r:.4 | Bb2:1.8 D3:.8 r:.4 | A2:1.8 E3:.8 r:.4 | D3:1.8 D2:.8 r:.4 |';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.12, locker: 0.005)
    ..spiele(bass, v: 0.5)
    ..spiele(bass, takt: 9, v: 0.52)
    ..spiele(bassWeit, takt: 17, v: 0.46)
    ..spiele(bass, takt: 25, v: 0.54)
    ..spiele(bassWeit, takt: 33, v: 0.48)
    ..spiele(bass, takt: 41, v: 0.54)
    ..spiele(bass, takt: 49, v: 0.58);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.2, lage: -0.15, locker: 0.008)
    ..spiele(schritte, takt: 9, v: 0.5)
    ..spiele(schritte, takt: 25, v: 0.52)
    ..spiele(schritte, takt: 49, um: 12, v: 0.46);
  p.stimme('zupfer', klang: pizzicato, pegel: -23, hall: 0.18, lage: 0.2, locker: 0.005)
    ..spiele(schritte, v: 0.46)
    ..begleite(akk, const ['1:.4@.4 2:.4@.36'], takt: 9, v: 0.42)
    ..begleite(akk, const ['1:.4@.4 2:.4@.36'], takt: 25, v: 0.42)
    ..spiele(schritte, takt: 41, v: 0.5)
    ..begleite(akk, const ['1:.4@.4 2:.4@.36'], takt: 49, v: 0.46);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.34, lage: 0.1, locker: 0.014)
    ..spiele(singt, takt: 17, v: 0.48)
    ..spiele(singt, takt: 33, v: 0.5);
  p.stimme('harfe', klang: harfe, pegel: -26.5, hall: 0.28, lage: -0.35, locker: 0.008)
    ..zerlege(weit, '012121', takt: 17, v: 0.38)
    ..zerlege(weit, '012121', takt: 33, v: 0.4);
  // Der Stock auf dem Parkett. Beim vorletzten Mal zählt er sich selbst aus dem Takt.
  p.stimme('stock', klang: trommelTek, pegel: -26.5, hall: 0.26, lage: 0.3, locker: 0.002)
    ..muster('7.5.56', anzahl: 16)
    ..muster('7.5.56', takt: 25, anzahl: 6)
    ..muster('7..5.6', takt: 31, anzahl: 1)
    ..muster('7.....', takt: 41, anzahl: 7)
    ..muster('7.5.56', takt: 49, anzahl: 8);
  p.stimme('cembalo', klang: cembalo, pegel: -28, hall: 0.2, lage: -0.4, locker: 0.005).begleite(akk, const ['0:.6@.42 1:.4@.32 2:.4@.32'], takt: 49, v: 0.42);

  // --- Spannung: Jemand hat getanzt, und er weiß, wer nicht ---
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -24, hall: 0.28, lage: 0.1, locker: 0.014)
    ..spiele('G3:2.8 r:.2 | F#3:2.8 r:.2 | G3:2.8 r:.2 | Eb3:2.8 r:.2 | C3:2.8 r:.2 | D3:2.8 r:.2 | D3:2.8 r:.2 | G2:2 r:1 |', takt: 9, v: 0.42)
    ..spiele('Bb3:2.8 r:.2 | A3:2.8 r:.2 | G3:2.8 r:.2 | F3:2.8 r:.2 | Eb3:2.8 r:.2 | D3:2.8 r:.2 | C#3:2.8 r:.2 | D3:2 r:1 |', takt: 17, v: 0.4)
    ..spiele('G3:2.8 r:.2 | F#3:2.8 r:.2 | G3:2.8 r:.2 | Eb3:2.8 r:.2 | C3:2.8 r:.2 | D3:2.8 r:.2 | D3:2.8 r:.2 | G2:2 r:1 |', takt: 25, v: 0.46)
    ..spiele('Bb3:2.8 r:.2 | A3:2.8 r:.2 | G3:2.8 r:.2 | F3:2.8 r:.2 | Eb3:2.8 r:.2 | D3:2.8 r:.2 | C#3:2.8 r:.2 | D3:2 r:1 |', takt: 33, v: 0.44)
    // Die vier Töne: g, b, fis, d.
    ..spiele('G3:2.8 r:.2 | D3:2.8 r:.2 | G3:1.4 Bb3:1.4 r:.2 | C4:2.8 r:.2 | A3:2.8 r:.2 | Bb3:2.8 r:.2 | F#3:1.4 D3:1.4 r:.2 | G2:2 r:1 |', takt: 41, v: 0.5)
    ..spiele('G3:2.8 r:.2 | F#3:2.8 r:.2 | G3:2.8 r:.2 | Eb3:2.8 r:.2 | C3:2.8 r:.2 | D3:2.8 r:.2 | D3:2.8 r:.2 | G2:2 r:1 |', takt: 49, v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -28, hall: 0.3, lage: -0.35)
    ..spiele('D5:3 | D5:3 | D5:3 | Eb5:3 | Eb5:3 | D5:3 | C5:3 | Bb4:2 r:1 |', v: 0.32)
    ..spiele('F5:3 | F5:3 | Eb5:3 | D5:3 | Eb5:3 | F5:3 | E5:3 | D5:2 r:1 |', takt: 17, v: 0.36)
    ..spiele('F5:3 | F5:3 | Eb5:3 | D5:3 | Eb5:3 | F5:3 | E5:3 | D5:2 r:1 |', takt: 33, v: 0.4)
    ..spiele('G5:3 | F#5:3 | G5:3 | G5:3 | Eb5:3 | D5:3 | C5:3 | D5:2 r:1 |', takt: 41, v: 0.46)
    ..spiele('D5:3 | D5:3 | D5:3 | Eb5:3 | Eb5:3 | D5:3 | C5:3 | Bb4:2 r:1 |', takt: 49, v: 0.44);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -26, hall: 0.08, locker: 0)
    ..muster('8.....', takt: 9, anzahl: 24, dauer: 0.45)
    ..muster('8.7...', takt: 33, anzahl: 24, dauer: 0.42);
  p.stimme('zeiger', klang: uhrtick, stamm: 'spannung', pegel: -33, hall: 0.12, lage: 0.4, locker: 0).muster('5.4.4.', anzahl: 56);
  return p;
}
