import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Mai auf Parzelle dreizehn. Die Weise in „Unterwegs“ ist der Galopp aus
// „Orpheus in der Unterwelt“ von Jacques Offenbach (1858), so langsam, wie ihn
// jemand mit Panzer läuft; alles andere ist für dieses Spiel geschrieben.

/// „Siebenundzwanzig Haltestellen“, G-Dur: Konrad fährt die Linie vier und
/// pfeift dazu. Dann fährt sie ohne ihn. In der Mitte sagt ein Klavier alle
/// Haltestellen auf, eine Note für jede, und nach der letzten regnet es ein
/// bisschen.
Partitur haltestellen() {
  final p = Partitur(tempo: 98, zaehler: 4, takte: 48, raum: Raum.saal, samen: 1927, glanz: 0.7);
  const weiseA = 'G4:1 B4:.5 D5:.5 E5:1 D5:1 | C5:.5 B4:.5 A4:1 D5:2 | G4:1 B4:.5 D5:.5 G5:1 E5:1 | D5:.5 C5:.5 B4:.5 A4:.5 B4:2 |';
  const weiseB = 'E5:1 G5:.5 F#5:.5 E5:1 B4:1 | C5:1 E5:.5 D5:.5 C5:1 A4:1 | B4:.5 C5:.5 D5:1 F#4:1 A4:1 | G4:3 r:1 |';
  const akkA = 'G3+B3+D4 A3+C4+F#4 G3+B3+D4/G3+C4+E4 A3+C4+F#4/G3+B3+D4', akkB = 'G3+B3+E4 A3+C4+E4 A3+C4+F#4 G3+B3+D4';
  const bassA = 'G2:1 D2:1 G2:1 B2:1 | A2:1 D2:1 F#2:1 D2:1 | G2:1 B2:1 C3:1 G2:1 | D2:1 F#2:1 G2:2 |', bassB = 'E2:1 B2:1 E2:1 G2:1 | A2:1 E2:1 A2:1 C3:1 | D2:1 A2:1 D3:1 F#2:1 | G2:1 D2:1 G2:2 |';
  // Der Wagen: Schienenstöße, und an jeder achten Fuge eine Haltestelle.
  p.stimme('gleis', klang: gleisstoss, pegel: -29, hall: 0.18, lage: 0.05, locker: 0.004)
    ..muster('5...4...', anzahl: 16)
    ..muster('4.......', takt: 17, anzahl: 4)
    ..muster('5...4...', takt: 33, anzahl: 12)
    ..muster('3...2...', takt: 45, anzahl: 2);
  p.stimme('glocke', klang: celesta, pegel: -29, hall: 0.4, lage: 0.55, locker: 0.004)
    ..spiele('r:4 | r:4 | r:4 | r:2 G6:.5 G6:.5 r:1 | r:4 | r:4 | r:4 | r:2 G6:.5 G6:.5 r:1 |', takt: 1, v: 0.5)
    ..spiele('r:3 G6:.5 G6:.5 |', takt: 16, v: 0.5)
    ..spiele('G6:.5 G6:.5 r:3 |', takt: 33, v: 0.54)
    ..spiele('r:3 G6:.5 G6:.5 |', takt: 40, v: 0.5)
    ..spiele('r:2 G6:.5 G6:.5 r:1 |', takt: 48, v: 0.34);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.16, lage: -0.05, locker: 0.007)
    ..spiele(bassA, takt: 1, v: 0.5)
    ..spiele(bassB, takt: 5, v: 0.5)
    ..spiele(bassA, takt: 9, v: 0.56)
    ..spiele(bassB, takt: 13, v: 0.56)
    ..spiele(bassA, takt: 33, v: 0.58)
    ..spiele(bassB, takt: 37, v: 0.58)
    ..spiele(bassB, takt: 41, v: 0.5)
    ..spiele('G2:2 D2:2 | G2:4 | r:4 | r:4 |', takt: 45, v: 0.4);
  p.stimme('akkordeon', klang: akkordeon, pegel: -25.5, hall: 0.26, lage: -0.4, locker: 0.01)
    ..begleite('$akkA $akkB', const ['1:.45 3:.45'], takt: 1, v: 0.38)
    ..begleite('$akkA $akkB', const ['1:.45 3:.45'], takt: 9, v: 0.42)
    ..begleite('$akkA $akkB $akkB', const ['1:.45 3:.45'], takt: 33, v: 0.46);
  // Er pfeift, wenn er froh ist.
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -22, hall: 0.3, lage: 0.22, locker: 0.014)
    ..spiele(weiseA, takt: 9, v: 0.6, um: 12)
    ..spiele(weiseB, takt: 13, v: 0.6, um: 12)
    ..spiele(weiseA, takt: 33, v: 0.64, um: 12)
    ..spiele(weiseB, takt: 37, v: 0.64, um: 12)
    // Man hört ihn noch, wenn der Wagen schon um die Kurve ist.
    ..spiele('G4:1 B4:.5 D5:.5 E5:1 D5:1 | C5:.5 B4:.5 A4:1 D5:2 | r:4 | r:4 |', takt: 45, v: 0.34, um: 12);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23, hall: 0.26, lage: -0.25, locker: 0.012)
    ..spiele('B3:1 D4:.5 G4:.5 G4:1 B4:1 | A4:.5 G4:.5 F#4:1 F#4:2 | B3:1 D4:.5 G4:.5 E5:1 C5:1 | F#4:.5 A4:.5 G4:.5 F#4:.5 G4:2 |', takt: 33, v: 0.46)
    ..spiele('G4:1 B4:.5 A4:.5 G4:1 G4:1 | A4:1 C5:.5 B4:.5 A4:1 E4:1 | G4:.5 A4:.5 F#4:1 D4:1 C4:1 | B3:3 r:1 |', takt: 37, v: 0.46)
    ..spiele(weiseB, takt: 41, v: 0.44);
  // Ohne ihn: dieselbe Weise, doppelt so langsam und in Moll.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.36, lage: -0.3, locker: 0.02)
    ..spiele('E3:2 G3:1 B3:1 | C4:2 B3:2 | A3:1 G3:1 F#3:2 | B3:4 | E3:2 G3:1 B3:1 | E4:2 C4:2 | B3:1 A3:1 G3:1 F#3:1 | E3:4 |', takt: 17, v: 0.54)
    ..spiele('G3:4 | F#3:4 | E3:4 | D3:4 | C3:4 | B2:4 | C3:2 D3:2 | r:4 |', takt: 25, v: 0.34)
    ..spiele('B3:4 | A3:4 | B3:2 C4:2 | A3:2 G3:2 | G3:4 | E3:4 | F#3:4 | G3:4 |', takt: 33, v: 0.4);
  // Siebenundzwanzig. Bei der letzten war er eingeschlafen.
  p.stimme('klavier', klang: filzklavier, pegel: -21, hall: 0.34, lage: 0.1, locker: 0.014)
    ..begleite('r r r F#3+B3+D#4 r r A3+B3+D#4 G3+B3+E4', const ['0:3.6@.3'], takt: 17, v: 0.32)
    ..spiele('D5:1 B4:1 G4:1 B4:1 | A4:1 F#4:1 D4:1 F#4:1 | G4:1 E4:1 B4:1 G4:1 | F#4:1 D4:1 B4:1 F#4:1 | E4:1 G4:1 C5:1 E5:1 | D5:1 B4:1 G4:1 D4:1 | E4:1 F#4:1 G4:2 | r:4 |', takt: 25, v: 0.44);
  p.stimme('regen', klang: celesta, pegel: -32, hall: 0.5, lage: -0.5, locker: 0.02)
    ..spiele('r:1 D6:.5 r:1 B5:.5 r:1 | A5:.5 r:1.5 E6:.5 r:.5 D6:.5 r:.5 |', takt: 31, v: 0.3)
    ..spiele('r:.5 G5:.5 r:1 D6:.5 r:1.5 |', takt: 47, v: 0.26);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.42, lage: 0)
    ..begleite('G3+B3+E4 G3+C4+E4 A3+C4+E4 F#3+B3+D#4 G3+B3+E4 G3+C4+E4 F#3+A3+B3 G3+B3+E4', const ['0:3.9@.34'], takt: 17, v: 0.36)
    ..begleite('G3+B3+D4 F#3+A3+D4 G3+B3+E4 F#3+B3+D4 G3+C4+E4 G3+B3+D4 G3+C4+E4/A3+C4+F#4 G3+B3+D4', const ['0:1.9@.3 2:1.9@.28'], takt: 25, v: 0.3)
    ..begleite('$akkA $akkB $akkB', const ['0:1.9@.36 2:1.9@.34'], takt: 33, v: 0.36);
  p.stimme('besen', klang: besenTipp, pegel: -32, hall: 0.12, lage: 0.2, locker: 0.004)
    ..muster('..5...5.', takt: 9, anzahl: 8)
    ..muster('..6...65', takt: 33, anzahl: 12);
  return p;
}

/// Der Bass unter dem Galopp: Grundton und Quinte im Wechsel, je Achtel [d] Schläge.
String _bass(double d) => [for (final t in 'F1 C2 F1 C2 C2 G1 C2 E2 F1 C2 F1 A1 F1 C2 F1 C2 C2 G1 C2 G1 C2 G1 C2 E2 D2 A1 Bb1 D2 C2 G1 C2 C2'.split(' ')) '$t:$d'].join(' ');

/// „Unterwegs“, F-Dur: der Galopp, den jeder kennt, in dem Tempo, in dem Albert
/// ihn kennt. Einmal hat er es eilig, zwei Takte lang. Danach muss er erst
/// etwas essen.
Partitur unterwegs() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 36, raum: Raum.zimmer, samen: 1912, glanz: 0.5);
  /// Der Galopp in Achteln, jede [d] Schläge lang.
  String galopp(double d, {bool moll = false}) {
    final toene = moll
        ? const ['F2:4', 'G2 Bb2 Ab2 G2', 'C3:2 C3:2', 'C3 Db3 Ab2 Bb2', 'G2:2 G2:2', 'G2 Bb2 Ab2 G2', 'F2 F3 Eb3 Db3', 'C3 Bb2 Ab2 G2']
        : const ['F2:4', 'G2 Bb2 A2 G2', 'C3:2 C3:2', 'C3 D3 A2 Bb2', 'G2:2 G2:2', 'G2 Bb2 A2 G2', 'F2 F3 E3 D3', 'C3 Bb2 A2 G2'];
    return [
      for (final t in toene)
        for (final w in t.split(' '))
          if (w.split(':') case [final n, final l]) '$n:${double.parse(l) * d}' else '$w:$d',
    ].join(' ');
  }

  const dur = ['A3+C4+F4', 'Bb3+C4+E4', 'A3+C4+F4', 'A3+C4+F4', 'Bb3+C4+E4', 'Bb3+C4+E4', 'A3+D4+F4', 'Bb3+C4+E4'];
  const moll = ['Ab3+C4+F4', 'Bb3+C4+E4', 'Ab3+C4+F4', 'Ab3+Db4+F4', 'Bb3+C4+E4', 'Bb3+C4+E4', 'Ab3+Db4+F4', 'Bb3+C4+E4'];
  final bass = p.stimme('bass', klang: pizzicato, pegel: -21, hall: 0.18, lage: -0.1, locker: 0.012);
  final schritt = p.stimme('klavier', klang: filzklavier, pegel: -23, hall: 0.26, lage: 0.2, locker: 0.012);
  const tief = 'F1:1 r:1 C2:1 r:1 | C2:1 r:1 E2:1 r:1 | F1:1 r:1 A1:1 r:1 | F1:1 r:1 C2:1 r:1 | C2:1 r:1 G1:1 r:1 | C2:1 r:1 E2:1 r:1 | D2:1 r:1 Bb1:1 r:1 | C2:1 r:1 C2:1 r:1 |';
  bass
    ..spiele('F1:1 r:1 C2:1 r:1 | F1:1 r:1 C2:1 r:1 |', takt: 1, v: 0.5)
    ..spiele(tief, takt: 3, v: 0.56)
    ..spiele('F1:1 r:3 | r:4 | F1:1 r:3 | C2:1 r:3 |', takt: 11, v: 0.44)
    ..spiele(tief, takt: 15, v: 0.5)
    ..spiele(_bass(0.5), takt: 23, v: 0.58)
    ..spiele(_bass(0.25), takt: 27, v: 0.7)
    ..spiele(tief, takt: 29, v: 0.5);
  // Vier Beine, schön der Reihe nach.
  schritt
    ..zerlege('A3+C4+F4 A3+C4+F4', '.0.1.0.2', takt: 1, v: 0.32)
    ..zerlege(dur.join(' '), '.0.1.0.2', takt: 3, v: 0.32)
    ..zerlege(moll.join(' '), '.0.1.0.2', takt: 15, v: 0.3)
    ..begleite([for (var i = 0; i < 8; i += 2) '${dur[i]}/${dur[i + 1]}'].join(' '), const ['.5:.2 1.5:.2 2.5:.2 3.5:.2'], takt: 23, v: 0.42)
    ..begleite([for (var i = 0; i < 8; i += 4) dur.sublist(i, i + 4).join('/')].join(' '), const ['.25:.1 .75:.1 1.25:.1 1.75:.1 2.25:.1 2.75:.1 3.25:.1 3.75:.1'], takt: 27, v: 0.54)
    ..zerlege(dur.join(' '), '.0.1.0.2', takt: 29, v: 0.32);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -19.5, hall: 0.24, lage: -0.2, locker: 0.016)
    ..spiele(galopp(1), takt: 3, v: 0.58)
    ..spiele('F2:4 |', takt: 11, v: 0.5)
    ..spiele('r:4 | A2:.5 r:.5 A2:.5 r:.5 r:2 |', takt: 12, v: 0.4)
    ..spiele(galopp(0.5), takt: 23, v: 0.6)
    ..spiele(galopp(1), takt: 29, v: 0.54);
  // Ein Erdbeerfeld. Da kann man nicht einfach vorbei.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.28, lage: 0.3, locker: 0.014)
    ..spiele('r:2 C5:.5 D5:.5 E5:.5 F5:.5 | G5:1.5 F5:.5 D5:1 r:1 | r:2 Bb4:.5 C5:.5 D5:.5 E5:.5 | F5:1.5 E5:.5 C5:1 r:1 |', takt: 11, v: 0.46)
    ..spiele('Ab4:4 | G4:3 r:1 | Ab4:2 C5:2 | F4:3 r:1 | E4:2 G4:2 | Bb4:3 r:1 | Ab4:2 F4:2 | E4:2 G4:2 |', takt: 15, v: 0.4)
    ..spiele('A4:4 | Bb4:3 r:1 | A4:2 C5:2 | A4:3 r:1 | G4:2 E4:2 | Bb4:3 r:1 | A4:2 F4:2 | E4:2 G4:2 |', takt: 29, v: 0.38);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.34, lage: -0.36, locker: 0.02)
    ..spiele(galopp(1, moll: true), takt: 15, v: 0.54)
    ..spiele('F3:4 | E3:4 | F3:4 | F3:4 | E3:4 | G3:4 | F3:2 D3:2 | C3:4 |', takt: 29, v: 0.36);
  // Zwei Takte lang ist er der Schnellste im ganzen Verein.
  p.stimme('eilig', klang: staccato, pegel: -20.5, hall: 0.2, lage: 0.1, locker: 0.004)
    ..spiele(galopp(0.5), takt: 23, v: 0.5, um: 24)
    ..spiele(galopp(0.25), takt: 27, v: 0.7, um: 24);
  p.stimme('holz', klang: randschlag, pegel: -27, hall: 0.16, lage: 0.35, locker: 0.003)
    ..muster('6.4.6.4.', takt: 23, anzahl: 4)
    ..muster('7575757575757575', takt: 27, anzahl: 2);
  p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.36, lage: 0.5, locker: 0.006)
    ..spiele('r:3 F5:.5 A5:.5 | r:4 | r:3 E5:.5 G5:.5 | r:4 |', takt: 11, v: 0.36)
    ..spiele(galopp(0.25), takt: 27, v: 0.5, um: 36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26.5, hall: 0.38, lage: 0)
    ..begleite(moll.join(' '), const ['0:3.9@.34'], takt: 15, v: 0.34)
    ..begleite(dur.join(' '), const ['0:3.9@.36'], takt: 29, v: 0.36);
  return p;
}
