import '../../namen.dart' show butlerGaenge;
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// „Der Butler war’s!“ hat zwei Stücke. Im Dienst wird gezupft, gegrüßt und gelaufen, und jedes
// Mal, wenn das Brett „Schneller!“ zeigt, legt das ganze Haus zu. Danach spielt jemand
// dieselben Töne noch einmal langsam und poliert dabei das Silber.

/// „Sehr wohl!“: eine Gavotte aus gezupften Saiten in C-Dur, die mit jedem [gang] (1 bis 4)
/// schneller und einen Ton höher wird. Im ersten sind es nur Zupfer und eine Klingel, im
/// zweiten läuft die Klarinette mit, im dritten das Xylophon, und im vierten ist es ein Galopp.
///
/// Im Mittelteil geht das Fagott auf Zehenspitzen durch a-Moll: Es trägt das Motiv des Hauses
/// (Grundton, kleine Terz, große Septime, Quinte) auf einem Tablett herein.
Partitur butlerDienst(int gang) {
  final g = gang - 1, um = const [0, 2, 3, 5][g];
  final p = Partitur(tempo: butlerGaenge[g].toDouble(), zaehler: 4, takte: 24, raum: Raum.zimmer, samen: 1391 + g, glanz: 0.8);
  // Zweimal dieselbe Verbeugung, beim zweiten Mal tiefer.
  const lied = 'G5:.5 E5:.5 C5:.5 E5:.5 G5:1 C6:1 | B5:.5 G5:.5 E5:.5 G5:.5 B5:1 r:1 | A5:.5 F5:.5 D5:.5 F5:.5 A5:1 D6:1 | C6:.5 B5:.5 A5:.5 G5:.5 F5:.5 r:.5 D5:.5 r:.5 | '
      'E5:.5 G5:.5 C6:.5 G5:.5 E6:1 C6:1 | C#6:.5 A5:.5 G5:.5 E5:.5 C#5:1 r:1 | ';
  const lied1 = '$lied D5:.5 F#5:.5 A5:.5 C6:.5 B5:.5 G5:.5 F5:.5 D5:.5 | C5:1 G5:.5 B4:.5 C5:1 r:1 |';
  const lied2 = '$lied D5:.5 F#5:.5 C6:.5 A5:.5 F5:.5 G5:.5 B5:.5 D6:.5 | C6:1 G5:.5 B5:.5 C6:1 r:1 |';
  const bassA = 'C2:1 r:1 G2:1 r:1 | E2:1 r:1 B2:1 r:1 | D2:1 r:1 A2:1 r:1 | G1:1 r:1 D2:1 G2:.5 F2:.5 | E2:1 r:1 C2:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 G1:1 r:1 | C2:1 G1:1 C2:1 r:1 |';
  const akkA = 'E4+G4+C5 E4+G4+B4 F4+A4+D5 F4+G4+B4 E4+G4+C5 E4+G4+C#5 F#4+A4+C5/F4+G4+B4 E4+G4+C5';
  const akkB = 'E4+A4+C5 E4+A4+C5 F4+A4+D5 E4+G#4+D5 F4+A4+C5 E4+G4+C5 F#4+A4+C5 F4+G4+B4';
  const nach = '1:.3@.5 3:.3@.5';

  p.stimme('zupfer', klang: pizzicato, pegel: -18.5, hall: 0.16, lage: -0.16, locker: 0.005)
    ..spiele(lied1, v: 0.62, um: um)
    ..spiele(lied2, takt: 9, v: 0.66, um: um)
    // Zwischen den Schritten des Fagotts: Hat jemand geklingelt?
    ..spiele('r:4 | r:2 C6:.5 B5:.5 A5:.5 E5:.5 | r:4 | r:2 B5:.5 G#5:.5 E5:.5 D5:.5 | r:3 A5:.5 C6:.5 | r:3 G5:.5 C6:.5 | r:4 | G5:.5 F5:.5 D5:.5 B4:.5 G4:1 r:1 |', takt: 17, v: 0.56, um: um);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.06, locker: 0.004)
    ..spiele(bassA, v: 0.6, um: um)
    ..spiele(bassA, takt: 9, v: 0.62, um: um)
    ..spiele('A1:1 r:1 E2:1 r:1 | A1:1 r:1 C2:1 r:1 | D2:1 r:1 A2:1 r:1 | E2:1 r:1 G#2:1 r:1 | F2:1 r:1 C2:1 r:1 | E2:1 r:1 C2:1 r:1 | D2:1 r:1 F#2:1 r:1 | G2:1 D2:1 G1:1 r:1 |', takt: 17, v: 0.58, um: um);
  p.stimme('nachschlag', klang: g < 2 ? harfe : schlaggitarre, pegel: g < 2 ? -26 : -26.5, hall: 0.14, lage: 0.28, locker: 0.005)
    ..begleite(akkA, const [nach], v: 0.42, um: um)
    ..begleite(akkA, const [nach], takt: 9, v: 0.44, um: um)
    ..begleite(akkB, const [nach], takt: 17, v: 0.4, um: um);
  // Die Klingel aus dem Salon: am Ende jedes Satzes und zweimal, bevor alles von vorn beginnt.
  p.stimme('klingel', klang: celesta, pegel: -23, hall: 0.3, lage: 0.4, locker: 0.004)
    ..spiele('r:4 | r:3 E6:.5 G6:.5 | r:4 | r:4 | r:4 | r:3 G6:.5 E6:.5 | r:4 | r:3 C7:1 |', v: 0.5, um: um)
    ..spiele('r:4 | r:3 E6:.5 G6:.5 | r:4 | r:4 | r:4 | r:3 G6:.5 E6:.5 | r:4 | r:3 C7:1 |', takt: 9, v: 0.54, um: um)
    ..spiele('r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:2 G6:.5 G6:.5 r:1 |', takt: 17, v: 0.6, um: um);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.2, lage: 0.1, locker: 0.008).spiele(
      'A3:.8 r:.2 C4:.5 r:.5 G#4:.8 r:.2 E4:.8 r:.2 | r:4 | D4:.8 r:.2 F4:.5 r:.5 C#5:.8 r:.2 A4:.8 r:.2 | r:4 | '
      'F4:.8 r:.2 A4:.5 r:.5 C5:.8 r:1.2 | E4:.8 r:.2 G4:.5 r:.5 C5:.8 r:1.2 | D4:.5 F#4:.5 A4:.5 C5:.5 F#4:.8 r:.2 D4:.8 r:.2 | G3:.8 r:3.2 |',
      takt: 17,
      v: 0.56,
      um: um);
  p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.12, lage: -0.4, locker: 0)
    ..muster('6.4.', anzahl: 24)
    ..muster('.5.5', anzahl: 24, ton: 'E4');

  if (gang >= 2) {
    // Einer läuft hinterher und trägt, was der andere vergessen hat.
    p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.22, lage: -0.34, locker: 0.008)
      ..spiele('E4:.8 r:.2 G4:.8 r:.2 E4:2 | r:4 | F4:.8 r:.2 A4:.8 r:.2 F4:2 | r:4 | G4:.8 r:.2 E4:.8 r:.2 G4:2 | r:2 E4:.5 G4:.5 A4:1 | F#4:2 F4:1 D4:1 | E4:1 D4:.5 F4:.5 E4:1 r:1 |', takt: 9, v: 0.46, um: um)
      ..spiele('r:4 | E5:1 r:3 | r:4 | D5:1 r:3 | F4:1 A4:1 C5:2 | E4:1 G4:1 C5:2 | A4:2 C5:2 | B4:2 r:2 |', takt: 17, v: 0.42, um: um);
    p.stimme('besen', klang: besenTipp, pegel: -29, hall: 0.06, lage: 0.05, locker: 0.003).muster(gang == 2 ? '..5...5.' : '3.6.3.65', anzahl: 24);
  }
  if (gang >= 3) {
    p.stimme('xylophon', klang: xylophon, pegel: -24.5, hall: 0.14, lage: 0.34, locker: 0.004)
      ..spiele('$lied D5:.5 F#5:.5 C6:.5 A5:.5 F5:.5 G5:.5 B5:.5 D6:.5 | C6:1 G5:.5 B5:.5 C6:1 r:1 |', takt: 9, v: 0.52, um: um)
      ..spiele('r:4 | A5:.5 C6:.5 E6:.5 C6:.5 r:2 | r:4 | G#5:.5 B5:.5 D6:.5 B5:.5 r:2 | r:4 | r:4 | A5:.5 C6:.5 F#6:.5 D6:.5 A5:.5 C6:.5 D6:1 | r:4 |', takt: 17, v: 0.48, um: um);
    p.stimme('pauke', klang: grossetrommel, pegel: -28, hall: 0.05, locker: 0.002).muster('6.5.', anzahl: 24);
  }
  if (gang == 4) {
    // Galopp: Der ganze Flur läuft.
    p.stimme('trommel', klang: kleinetrommel, pegel: -28, hall: 0.08, lage: 0.1, locker: 0.002).muster('2.542.54 2.542.54 2.542.54 2.545656', anzahl: 24, takteJeMuster: 4);
    p.stimme('streicher', klang: staccato, pegel: -25.5, hall: 0.16, lage: -0.3, locker: 0.004)
      ..begleite(akkA, const ['0.5:.3@.42 1:.3@.56 2.5:.3@.42 3:.3@.56'], v: 0.46, um: um)
      ..begleite(akkA, const ['0.5:.3@.42 1:.3@.56 2.5:.3@.42 3:.3@.56'], takt: 9, v: 0.48, um: um)
      ..begleite(akkB, const ['0.5:.3@.42 1:.3@.56 2.5:.3@.42 3:.3@.56'], takt: 17, v: 0.46, um: um);
    p.stimme('becken', klang: becken, pegel: -31, hall: 0.2, lage: 0.2, locker: 0)..muster('4...', takt: 9)..muster('4...', takt: 17);
  }
  return p;
}

/// „Nach dem letzten Gast“: ein Walzer in F-Dur für ein Klavier, auf dem noch Gläser stehen. Er
/// kennt das Lied aus dem Dienst, hat es aber nicht mehr eilig. In der Mitte denkt er in
/// d-Moll kurz an jemanden, der vierzig Jahre lang keinen Fleck gemacht hat.
Partitur butlerFeierabend() {
  final p = Partitur(tempo: 88, zaehler: 3, takte: 40, raum: Raum.zimmer, samen: 1397, glanz: 0.7);
  const lied = 'C5:1 A4:1 F4:1 | A4:1 C5:1 F5:1 | E5:2 C5:1 | A4:2 r:1 | D5:1 Bb4:1 G4:1 | Bb4:1 D5:1 G5:1 | F5:1 E5:1 D5:1 | C5:2 r:1 | '
      'C5:1 A4:1 F4:1 | A4:1 C5:1 A5:1 | G5:2 F#5:1 | D5:2 r:1 | Bb4:1 D5:1 G5:1 | E5:1 C5:1 Bb4:1 | A4:2 G4:1 | F4:2 r:1 |';
  const akk = 'A3+C4+F4 A3+C4+F4 A3+C4+E4 A3+C4+F4 Bb3+D4+G4 Bb3+D4+G4 Bb3+C4+E4 Bb3+C4+E4 A3+C4+F4 A3+C4+F4 A3+C4+F#4 A3+C4+F#4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4 A3+C4+F4';
  const bass = 'F2:1 r:2 | C2:1 r:2 | F2:1 r:2 | C2:1 r:2 | G2:1 r:2 | D2:1 r:2 | C2:1 r:2 | G1:1 r:2 | F2:1 r:2 | C2:1 r:2 | D2:1 r:2 | A1:1 r:2 | G1:1 r:2 | C2:1 r:2 | F2:1 r:2 | F1:1 r:2 |';
  p.stimme('klavier', klang: filzklavier, pegel: -20, hall: 0.24, lage: -0.08, locker: 0.014)
    ..spiele(lied, v: 0.5)
    ..spiele('D4:1 F4:1 C#5:1 | A4:2 r:1 | G4:1 Bb4:1 F#5:1 | D5:2 r:1 | E5:1 C#5:1 A4:1 | Bb4:2 G4:1 | F4:1 A4:1 D5:1 | F5:2 r:1 | '
        'D5:1 F5:1 Bb5:1 | A5:1 G5:1 E5:1 | C5:1 E5:1 G5:1 | F#5:2 D5:1 | Bb4:1 D5:1 F5:1 | E5:1 D5:1 C5:1 | F5:3 | r:3 |', takt: 17, v: 0.5)
    ..spiele('C5:1 A4:1 F4:1 | A4:1 C5:1 F5:1 | E5:2 C5:1 | A4:2 r:1 | Bb4:1 D5:1 G5:1 | E5:1 C5:1 Bb4:1 | A4:2 G4:1 | F4:2 r:1 |', takt: 33, v: 0.42);
  p.stimme('links', klang: filzklavier, pegel: -26, hall: 0.22, lage: -0.2, locker: 0.014)
    ..begleite(akk, const ['1:.8@.4 2:.8@.34'], v: 0.36)
    ..begleite('F3+A3+D4 F3+A3+D4 G3+Bb3+D4 G3+Bb3+D4 G3+A3+C#4 G3+A3+E4 F3+A3+D4 F3+A3+D4 F3+Bb3+D4 G3+Bb3+E4 G3+C4+E4 A3+C4+F#4 G3+Bb3+D4 G3+Bb3+E4 A3+C4+F4 A3+C4+F4', const ['1:.8@.4 2:.8@.34'], takt: 17, v: 0.36)
    ..begleite('A3+C4+F4 A3+C4+F4 A3+C4+E4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C4+F4 A3+C4+F4', const ['1:.8@.36 2:.8@.3'], takt: 33, v: 0.34);
  p.stimme('bass', klang: pizzicato, pegel: -24, hall: 0.16, locker: 0.012)
    ..spiele(bass, v: 0.46)
    ..spiele('D2:1 r:2 | A1:1 r:2 | G1:1 r:2 | D2:1 r:2 | A1:1 r:2 | A1:1 r:2 | D2:1 r:2 | C2:1 r:2 | Bb1:1 r:2 | C2:1 r:2 | A1:1 r:2 | D2:1 r:2 | G1:1 r:2 | C2:1 r:2 | F2:1 r:2 | C2:1 r:2 |', takt: 17, v: 0.46)
    ..spiele('F2:1 r:2 | C2:1 r:2 | F2:1 r:2 | C2:1 r:2 | G1:1 r:2 | C2:1 r:2 | F2:1 r:2 | F1:1 r:2 |', takt: 33, v: 0.42);
  // Beim Polieren stößt ein Glas ans andere.
  p.stimme('glaeser', klang: celesta, pegel: -25.5, hall: 0.4, lage: 0.35, locker: 0.012)
    ..spiele('r:3 | r:3 | r:3 | r:1 C6:1 F6:1 | r:3 | r:3 | r:3 | r:1 E6:1 G6:1 | r:3 | r:3 | r:3 | r:1 A6:1 F#6:1 | r:3 | r:3 | r:3 | r:1 C6:1 A5:1 |', v: 0.42)
    ..spiele('r:3 | r:1 D6:1 F6:1 | r:3 | r:1 G6:1 F#6:1 | r:3 | r:3 | r:3 | r:1 A6:1 D6:1 |', takt: 17, v: 0.4)
    ..spiele('r:3 | r:3 | r:3 | r:1 F6:1 C6:1 | r:3 | r:3 | r:3 | r:2 F6:1 |', takt: 33, v: 0.38);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.34, lage: 0.18, locker: 0.02)
    ..spiele('r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | F4:3 | F4:2 E4:1 | Eb4:3 | D4:3 | D4:3 | E4:3 | F4:2 E4:1 | F4:2 r:1 |', v: 0.36)
    ..spiele('F4:3 | E4:3 | D4:2 Eb4:1 | D4:2 r:1 | r:3 | r:3 | r:3 | r:3 | Bb4:3 | C5:3 | Bb4:3 | A4:2 C5:1 | Bb4:3 | Bb4:3 | A4:3 | r:3 |', takt: 17, v: 0.38);
  p.stimme('standuhr', klang: uhrtick, pegel: -35, hall: 0.2, lage: -0.42, locker: 0)..muster('6..', anzahl: 40, takteJeMuster: 2, ton: 'A4')..muster('..5...', anzahl: 40, takteJeMuster: 2, ton: 'E4');
  return p;
}
