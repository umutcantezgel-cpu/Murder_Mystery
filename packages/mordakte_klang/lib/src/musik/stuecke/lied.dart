import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import '../../zufall.dart';

// „Frag mich nicht“, F-Dur: das Lied, das durch alle Akten geht. Ruby Kovač
// schreibt es 1947 im Nachtzug, Viv LaRue singt es 1979 elf Wochen lang nach,
// und erst im Blue Palm hört jemand die zweite Strophe. Die Stimmen legt
// werkstatt/lied.py darüber (Text und Töne: werkstatt/frag_mich_nicht.py).

/// Takte: 1 Klavier, 5 Strophe eins (Ruth, 1948), 13 Strophe eins (Viv, mit
/// Kapelle), 21 „Eins. Zwei.“, 23 Strophe zwei (Frank), 27 Strophe zwei (alle),
/// 31 Trompete, 35 Strophe zwei (alle), 39 noch einmal das Ende, 43 Klavier.
Partitur liedKapelle() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 46, raum: Raum.saal, swing: 0.6, ring: false, nachklang: 3.5, samen: 701, glanz: 2);
  // Das Küchenklavier: verstimmt und sehr freundlich.
  Probe kueche(double f, double d, double v, KlangZufall z) {
    final a = barklavier(f * 0.9975, d, v, z), b = barklavier(f * 1.0035, d, v * 0.8, z);
    for (final (x, y) in [(a.l, b.l), if (!a.istMono) (a.r, b.r)]) {
      for (var i = 0; i < x.length && i < y.length; i++) {
        x[i] = 0.62 * x[i] + 0.44 * y[i];
      }
    }
    return a;
  }

  // Strophe eins: Bass auf eins und drei, Akkord auf zwei und vier.
  const bassEins = 'F2:1 r:1 C2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | C2:1 r:1 G2:1 r:1 | F2:1 r:1 A2:1 r:1 | Bb2:1 r:1 F2:1 r:1 | G2:1 r:1 C2:1 r:1 | F2:1 r:1 C2:1 r:1 |';
  const handEins = 'r:1 A3+C4+F4:.6 r:1.4 A3+C4+F4:.6 r:.4 | r:1 A3+C4+F4:.6 r:1.4 A3+C4+D4:.6 r:.4 | r:1 Bb3+D4+G4:.6 r:1.4 Bb3+D4+F4:.6 r:.4 | r:1 Bb3+C4+E4:.6 r:1.4 Bb3+C4+E4:.6 r:.4 | '
      'r:1 A3+C4+F4:.6 r:1.4 A3+C4+F4:.6 r:.4 | r:1 Bb3+D4+G4:.6 r:1.4 Bb3+D4+F4:.6 r:.4 | r:1 Bb3+D4+F4:.6 r:1.4 Bb3+C4+E4:.6 r:.4 | r:1 A3+C4+F4:.6 r:1.4 A3+C4+D4:.6 r:.4 |';
  p.stimme('klavier', klang: kueche, pegel: -22, hall: 0.2, lage: -0.12, locker: 0.012)
    // Vorspiel: die letzte Zeile, als hätte sie schon einmal angefangen.
    ..spiele('F4+A4:1 C5:1 F5:1 G5:1 | G5:1 F5:.5 D5:.5 C5:1 A4:1 | Bb4:1 A4:.5 G4:.5 D5:1 E4:1 | F4+C5:2 r:1 C4+E4:.5 r:.5 |', v: 0.52)
    ..spiele('F2:1 A3+C4:1 C2:1 A3+C4:1 | D2:1 A3+C4:1 Bb2:1 Bb3+D4:1 | G2:1 Bb3+D4:1 C2:1 Bb3+C4:1 | F2:1 A3+C4:1 C2:1 Bb3+C4:1 |', v: 0.42)
    ..spiele(bassEins, takt: 5, v: 0.44)
    ..spiele(handEins, takt: 5, v: 0.36)
    // Zwischen den Zeilen antwortet die rechte Hand.
    ..spiele('r:4 | r:4 | r:4 | r:3 C5:.5 D5:.5 | F5:.5 r:3.5 | r:4 | r:4 | r:1.5 F5:.5 A5:.5 C6:.5 A5:1 |', takt: 5, v: 0.3)
    ..spiele(handEins, takt: 13, v: 0.38)
    ..spiele('F2+F3:1 r:1 C2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | C2:1 r:1 G2:1 r:1 | F2:1 r:1 A2:1 r:1 | Bb2:1 r:1 F2:1 r:1 | G2:1 r:1 C2:1 r:1 | F2:1 r:1 C2:1 r:1 |', takt: 13, v: 0.34)
    ..spiele('r:4 | r:3 F5:.5 A5:.5 | C6:.5 r:3.5 | r:3.5 C5:.5 | r:4 | r:4 | r:4 | r:1.5 C5:.5 F5:.5 A5:.5 C6:1 |', takt: 13, v: 0.32)
    // Alles hält an. Jemand zählt.
    ..spiele('C2+C3+Bb3+E4:.5@.62 r:3.5 | r:4 |', takt: 21, v: 0.6)
    // Strophe zwei: Es rollt nicht mehr, es liegt.
    ..spiele('D2+D3:2@.4 A3+C4+F4:2 | Bb1+Bb2:2@.4 A3+D4+F4:2 | G2:2@.4 C2+Bb3+E4:2 | F2+C3:1@.4 A3+C4:1 F4:1 A4:1 |', takt: 23, v: 0.36)
    ..spiele('D2:1 A3+C4+F4:1 A2:1 A3+C4+F4:1 | Bb1:1 A3+D4+F4:1 F2:1 A3+D4+F4:1 | G2:1 Bb3+D4+F4:1 C2:1 Bb3+D4+E4:1 | D2:1 A3+C4+F4:1 C2:1 A3+D4+F4:1 |', takt: 27, v: 0.42)
    ..spiele(handEins, takt: 31, v: 0.36)
    ..spiele('D2:1 A3+C4+F4:1 A2:1 A3+C4+F4:1 | Bb1:1 A3+D4+F4:1 F2:1 A3+D4+F4:1 | G2:1 Bb3+D4+F4:1 C2:1 Bb3+D4+E4:1 | D2:1 A3+C4+F4:1 Bb1:1 Bb3+D4+F4:1 |', takt: 35, v: 0.46)
    ..spiele('G2:1 Bb3+D4+F4:1 C2:1 Bb3+D4+E4:1 | Db2+Ab3+C4+F4:4@.5 | Bb1+Bb3+Db4+G4:4@.44 | F2+C3+A3+C4+F4:4@.5 |', takt: 39, v: 0.46)
    // Nachspiel: Sie ist mit dem Abwasch fertig.
    ..spiele('A4:1 C5:1 F5:1 G5:1 | G5:1 F5:.5 D5:.5 C5:2 | Bb4:1.2 A4:.8 G4:1 E4:1 | F4:3 r:1 |', takt: 43, v: 0.36)
    ..spiele('F2+C3:4 | Bb2+F3:4 | G2+D3:2 C2+Bb3:2 | F2+C3+A3:3 r:1 |', takt: 43, v: 0.3);
  p.stimme('bass', klang: kontrabass, pegel: -21.5, hall: 0.12, lage: 0.05, locker: 0.008)
    ..spiele('F2:1 A2:1 C3:1 C#3:1 | D3:1 C3:1 A2:1 F2:1 | G2:1 A2:1 Bb2:1 B2:1 | C3:1 G2:1 E2:1 C2:1 | F2:1 G2:1 A2:1 F2:1 | Bb2:1 A2:1 G2:1 F2:1 | G2:1 D2:1 C2:1 E2:1 | F2:1 C3:1 A2:1 F2:1 |', takt: 13, v: 0.6)
    ..spiele('C2:.5 r:3.5 |', takt: 21, v: 0.66)
    ..spiele('D2:3 A1:1 | Bb1:3 F2:1 | G2:2 C2:2 | F2:3 C2:1 |', takt: 23, v: 0.46)
    ..spiele('D2:1 F2:1 A2:1 C3:1 | Bb2:1 A2:1 F2:1 D2:1 | G2:1 A2:1 C3:1 C2:1 | D2:1 A2:1 C3:1 C2:1 |', takt: 27, v: 0.58)
    ..spiele('F2:1 G2:1 A2:1 F2:1 | Bb2:1 A2:1 G2:1 F2:1 | G2:1 D2:1 C2:1 E2:1 | F2:1 C2:1 E2:1 C2:1 |', takt: 31, v: 0.62)
    ..spiele('D2:1 F2:1 A2:1 C3:1 | Bb2:1 A2:1 F2:1 D2:1 | G2:1 A2:1 C3:1 C2:1 | D2:1 A2:1 Bb2:1 B2:1 | C3:1 A2:1 C2:1 E2:1 | Db2:4 | Bb1:4 | F2:3 r:1 |', takt: 35, v: 0.62);
  p.stimme('besen', klang: besenKreis, pegel: -30, hall: 0.14, lage: 0.2, locker: 0.006)
    ..muster('6.5.6.5.', takt: 13, anzahl: 8, dauer: 0.8)
    ..muster('4...4...', takt: 23, anzahl: 4, dauer: 1.6)
    ..muster('6.5.6.5.', takt: 27, anzahl: 13, dauer: 0.8);
  p.stimme('tipp', klang: besenTipp, pegel: -29, hall: 0.14, lage: 0.2, locker: 0.006)
    ..muster('..6...6.', takt: 13, anzahl: 7)
    ..muster('..6...67', takt: 20)
    ..muster('..6...6.', takt: 27, anzahl: 7)
    ..muster('..6..678', takt: 34)
    ..muster('..7...7.', takt: 35, anzahl: 5);
  p.stimme('becken', klang: ride, pegel: -33, hall: 0.2, lage: 0.35, locker: 0.006)
    ..muster('6..56..5', takt: 31, anzahl: 4, dauer: 0.6)
    ..muster('6..56..5', takt: 35, anzahl: 5, dauer: 0.6)
    ..muster('7.......', takt: 40, dauer: 3);
  // Viv bekommt Streicher. Sie hat neunzehnhundertneunundsiebzig welche gehabt.
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.36, lage: 0.12)
    ..begleite('F3+C4+A4 F3+C4+A4 G3+D4+Bb4 G3+C4+Bb4 F3+C4+A4 F3+D4+Bb4 F3+D4+Bb4/E3+C4+Bb4 F3+C4+A4', const ['0:3.9@.36'], takt: 13, v: 0.36)
    ..begleite('F3+A3+C4 F3+A3+D4 F3+Bb3+D4/E3+Bb3+D4 F3+A3+C4', const ['0:3.9@.34'], takt: 27, v: 0.38)
    ..begleite('F3+A3+C4+F4 F3+A3+D4+F4 F3+Bb3+D4+F4/E3+Bb3+D4+G4 F3+A3+C4+F4 F3+Bb3+D4+F4/E3+Bb3+D4+G4 F3+Ab3+C4+F4 F3+Bb3+Db4+G4 F3+A3+C4+F4', const ['0:3.9@.4'], takt: 35, v: 0.46);
  p.stimme('geige', linie: LinienArt.geige, pegel: -26, hall: 0.4, lage: -0.3, locker: 0.02)
    ..spiele('r:4 | A5:3 F5:1 | D5:4 | r:2 E5:1 G5:1 | C6:4 | r:2 D6:1 Bb5:1 | A5:2 G5:2 | F5:3 r:1 |', takt: 13, v: 0.36)
    ..spiele('A5:4 | F5:4 | D5:2 E5:2 | F5:2 A5:1 C6:1 | D6:2 C6:1 Bb5:1 | Ab5:4 | G5:4 | A5:3 r:1 |', takt: 35, v: 0.42);
  // Jemand hat eine Trompete gefunden.
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -23.5, hall: 0.3, lage: 0.3, locker: 0.014)
    ..spiele('r:3.5 C5:.5 | A4:1 C5:1 F5:1 G5:1 | G5:1 F5:.5 D5:.5 C5:1 D5:.5 Db5:.5 | C5:.5 Bb4:.5 A4:.5 G4:1 E4:1 F4:.5 | F4:1.5 r:2.5 |', takt: 30, v: 0.56)
    ..spiele('r:4 | r:2 F4:1 A4:1 | r:4 | r:2 C5:.5 D5:.5 F5:1 | r:4 | r:2 C5:1 Ab4:1 | G4:2 Db5:2 | C5:3 r:1 |', takt: 35, v: 0.4);
  return p;
}
