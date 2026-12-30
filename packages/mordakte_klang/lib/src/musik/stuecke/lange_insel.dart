import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Drei Stücke mehr für die langen Kapitel im Blue Palm.

/// Derselbe Ton in acht kurzen Schlägen: der Bass aus dem Kasten.
String _achtel(String ton) => '${List.filled(8, '$ton:.4 r:.1').join(' ')} | ';

/// Blue Palm „Vierzig Schwäne“ in fis-Moll: Das Thema aus Tschaikowskys Schwanensee von 1877 (gemeinfrei), gespielt von einem
/// Kasten mit Neonlicht darin. In der Mitte zählt jemand die Handtücher: Es sind genau vierzig Töne.
Partitur vierzigSchwaene() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 40, raum: Raum.saal, samen: 1141, glanz: 1.5);
  const akk = 'A3+C#4+F#4 A3+C#4+F#4 A3+C#4+F#4 B3+D4+F#4 A3+C#4+F#4 A3+C#4+F#4 G#3+C#4+F4 A3+C#4+F#4';
  const mitte = 'A3+D4+F#4 A3+D4+F#4 A3+C#4+E4 A3+C#4+E4 B3+D4+F#4 B3+D4+F#4 G#3+C#4+F4 G#3+C#4+F4';
  const thema = 'C#5:2 F#4:.5 G#4:.5 A4:.5 B4:.5 | C#5:1.5 A4:.5 C#5:1.5 A4:.5 | C#5:1.5 F#4:.5 A4:.5 F#4:.5 D4:.5 A4:.5 | F#4:2.6 r:.4 B4:.5 A4:.5 | '
      'C#5:2 F#4:.5 G#4:.5 A4:.5 B4:.5 | C#5:1.5 A4:.5 C#5:1.5 A4:.5 | C#5:1.5 B4:.5 A4:.5 G#4:.5 F#4:.5 F4:.5 | F#4:2.6 r:1.4 |';
  // Vierzig.
  const zaehlen = 'D5:.5 F#5:.5 A5:.5 F#5:.5 D5:.7 r:1.3 | F#5:.5 A5:.5 D6:.5 A5:.5 F#5:.7 r:1.3 | E5:.5 A5:.5 C#6:.5 A5:.5 E5:.7 r:1.3 | C#5:.5 E5:.5 A5:.5 E5:.5 C#5:.7 r:1.3 | '
      'D5:.5 F#5:.5 B5:.5 F#5:.5 D5:.7 r:1.3 | B4:.5 D5:.5 F#5:.5 D5:.5 B4:.7 r:1.3 | C#5:.5 F5:.5 G#5:.5 F5:.5 C#5:.7 r:1.3 | G#5:.5 F5:.5 C#5:.5 F5:.5 G#5:.7 r:1.3 |';
  final bass = [for (final t in ['F#2', 'F#2', 'D2', 'B2', 'F#2', 'F#2', 'C#2', 'F#2']) _achtel(t)].join();
  final bassMitte = [for (final t in ['D2', 'D2', 'A2', 'A2', 'B2', 'B2', 'C#2', 'C#2']) _achtel(t)].join();
  p.stimme('bass', klang: synthbass, pegel: -23, hall: 0.06, locker: 0.002)
    ..spiele(bass, v: 0.44)
    ..spiele(bass, takt: 9, v: 0.48)
    ..spiele(bass, takt: 17, v: 0.48)
    ..spiele(bassMitte, takt: 25, v: 0.44)
    ..spiele(bass, takt: 33, v: 0.52);
  p.stimme('flaeche', klang: flaeche, pegel: -26.5, hall: 0.4, lage: 0, locker: 0.01)
    ..begleite(akk, const ['0:3.9'], v: 0.4)
    ..begleite(akk, const ['0:3.9'], takt: 9, v: 0.38)
    ..begleite(akk, const ['0:3.9'], takt: 17, v: 0.4)
    ..begleite(mitte, const ['0:3.9'], takt: 25, v: 0.36)
    ..begleite(akk, const ['0:3.9'], takt: 33, v: 0.44);
  p.stimme('epiano', klang: epiano, pegel: -21.5, hall: 0.26, lage: 0.1, locker: 0.006)
    ..spiele(thema, takt: 9, v: 0.5)
    ..begleite(mitte, const ['2.5:.4@.34 3.5:.4@.3'], takt: 25, v: 0.34)
    ..spiele(thema, takt: 33, um: 12, v: 0.4);
  p.stimme('gitarre', klang: twanggitarre, pegel: -22, hall: 0.3, lage: -0.2, locker: 0.008)
    ..spiele(thema, takt: 17, um: -12, v: 0.54)
    ..spiele(thema, takt: 33, um: -12, v: 0.46);
  p.stimme('neon', klang: glas, pegel: -25, hall: 0.36, lage: 0.32, locker: 0.004)
    ..zerlege(akk, '0.1.2.1.', um: 24, v: 0.26)
    ..spiele(zaehlen, takt: 25, v: 0.42)
    ..zerlege(akk, '0.1.2.1.', takt: 33, um: 24, v: 0.28);
  p.stimme('trommel', klang: neontrommel, pegel: -26, hall: 0.2, locker: 0.002)
    ..muster('..6...6.', takt: 5, anzahl: 4)
    ..muster('..7...7.', takt: 9, anzahl: 16)
    ..muster('......5.', takt: 25, anzahl: 8)
    ..muster('..7...76', takt: 33, anzahl: 8);
  p.stimme('hihat', klang: hihat, pegel: -35, hall: 0.06, lage: 0.25, locker: 0.002)
    ..muster('4.6.4.6.', takt: 1, anzahl: 24)
    ..muster('4.6.4.65', takt: 33, anzahl: 8);
  return p;
}

/// Blue Palm „Frisch gewaschen“ in A-Lydisch: Im Auge des Sturms ist es still, das Dach tropft, und zum ersten Mal in dieser
/// Nacht stehen Sterne am Himmel. Alle flüstern, obwohl niemand schläft.
Partitur frischGewaschen() {
  final p = Partitur(tempo: 72, zaehler: 4, takte: 28, raum: Raum.saal, samen: 1142, glanz: 2.5);
  const akk = 'A3+C#4+E4 B3+D#4+F#4 A3+C#4+E4 G#3+B3+E4 F#3+C#4+E4 B3+D#4+F#4 A3+C#4+G#4 G#3+B3+E4';
  const lied = 'E5:2 D#5:1 C#5:1 | D#5:2.6 r:.4 F#5:1 | E5:1.5 C#5:.5 B4:1 A4:1 | B4:3 r:1 | C#5:1.5 E5:.5 G#5:2 | F#5:2 D#5:1.6 r:.4 | E5:1.5 G#4:.5 C#5:2 | B4:3 r:1 |';
  p.stimme('himmel', klang: flaeche, pegel: -25.5, hall: 0.5, lage: 0, locker: 0.02)
    ..begleite('A3+C#4+E4 B3+D#4+F#4 A3+C#4+E4 B3+D#4+F#4', const ['0:3.9'], v: 0.36)
    ..begleite(akk, const ['0:3.9'], takt: 5, v: 0.38)
    ..begleite(akk, const ['0:3.9'], takt: 13, v: 0.4)
    ..begleite(akk, const ['0:3.9'], takt: 21, v: 0.38);
  p.stimme('bass', klang: bassStreicher, pegel: -27, hall: 0.26)
    ..spiele('A2:3.8 r:.2 | A2:3.8 r:.2 | A2:3.8 r:.2 | E2:3.8 r:.2 | F#2:3.8 r:.2 | B2:3.8 r:.2 | A2:3.8 r:.2 | E2:3.8 r:.2 |', takt: 13, v: 0.38)
    ..spiele('A2:3.8 r:.2 | A2:3.8 r:.2 | A2:3.8 r:.2 | E2:3.8 r:.2 | F#2:3.8 r:.2 | B2:3.8 r:.2 | A2:3.8 r:.2 | E2:3.4 r:.6 |', takt: 21, v: 0.4);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.46, lage: 0.1, locker: 0.02).spiele(lied, takt: 5, v: 0.44);
  p.stimme('epiano', klang: epiano, pegel: -23.5, hall: 0.34, lage: -0.15, locker: 0.016)
    ..zerlege(akk, '0.1.2.1.', takt: 5, v: 0.32)
    ..spiele(lied, takt: 13, v: 0.42)
    ..zerlege(akk, '0.12..1.', takt: 21, v: 0.32);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.42, lage: -0.08, locker: 0.02)
    ..spiele('C#4:3.6 r:.4 | B3:3.6 r:.4 | A3:3.6 r:.4 | G#3:3.6 r:.4 | A3:3.6 r:.4 | B3:3.6 r:.4 | C#4:3.6 r:.4 | B3:3 r:1 |', takt: 13, v: 0.4)
    ..spiele(lied, takt: 21, um: -12, v: 0.46);
  // Die Sterne: Es sind mehr, als man zählen möchte.
  p.stimme('sterne', klang: vibraphon, pegel: -26, hall: 0.5, lage: 0.35, locker: 0.02)
    ..spiele('r:1 E6:1 r:2 | r:2.5 D#6:.5 F#6:1 | r:1 G#5:1 r:2 | r:2 B5:.5 D#6:.5 F#6:1 |', v: 0.32)
    ..spiele('r:3 E6:1 | r:4 | r:2 C#6:.5 E6:.5 r:1 | r:3 G#5:.5 B5:.5 | r:4 | r:2 F#6:1 r:1 | r:4 | r:2 G#5:.5 B5:.5 E6:1 |', takt: 5, v: 0.28)
    ..spiele('r:3 E6:1 | r:4 | r:2 C#6:.5 E6:.5 r:1 | r:3 G#5:.5 B5:.5 | r:4 | r:2 F#6:1 r:1 | r:4 | r:2 G#5:.5 B5:.5 E6:1 |', takt: 21, v: 0.3);
  // Und das Dach, von dem es tropft, nie zweimal im selben Abstand.
  p.stimme('tropfen', klang: glas, pegel: -30, hall: 0.44, lage: -0.4, locker: 0.05)
    ..spiele('r:.5 C#6:.5 r:3 | r:3 B5:1 | r:1.5 A5:.5 r:2 | r:4 |', v: 0.34)
    ..spiele('r:1.5 C#6:.5 r:2 | r:4 | r:3.5 E5:.5 | r:1 B5:.5 r:2.5 | r:4 | r:.5 F#5:.5 r:3 | r:2.5 G#5:.5 r:1 | r:4 |', takt: 13, v: 0.32);
  return p;
}

/// Blue Palm „Der Pelikan bleibt“ in G-Dur: Der Morgen danach. Ein Calypso mit nassen Füßen, und im Fagott watschelt jemand
/// durchs Bild, der hier länger wohnt als alle anderen.
Partitur pelikan() {
  final p = Partitur(tempo: 116, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1143, glanz: 1);
  const g = 'B3+D4+G4', c = 'C4+E4+G4', d7 = 'A3+C4+F#4', em = 'B3+E4+G4', am = 'A3+C4+E4', a7 = 'G3+C#4+E4';
  const akk = '$g $c $d7 $g $g $c $d7 $g';
  const teil = '$em $em $am $d7 $g $a7 $am $d7';
  const bass = 'G2:1.4 r:.1 D3:.4 r:.1 G2:.9 r:.1 B2:.9 r:.1 | C3:1.4 r:.1 G2:.4 r:.1 C3:.9 r:.1 E3:.9 r:.1 | D3:1.4 r:.1 A2:.4 r:.1 D3:.9 r:.1 F#3:.9 r:.1 | G2:1.4 r:.1 D3:.4 r:.1 G2:.9 r:.1 D3:.9 r:.1 | '
      'G2:1.4 r:.1 D3:.4 r:.1 G2:.9 r:.1 B2:.9 r:.1 | C3:1.4 r:.1 G2:.4 r:.1 C3:.9 r:.1 E3:.9 r:.1 | D3:1.4 r:.1 A2:.4 r:.1 D3:.9 r:.1 F#3:.9 r:.1 | G2:1.4 r:.1 D3:.4 r:.1 G2:.9 r:1.1 |';
  const bassTeil = 'E3:1.4 r:.1 B2:.4 r:.1 E3:.9 r:.1 B2:.9 r:.1 | E3:1.4 r:.1 B2:.4 r:.1 G2:.9 r:.1 B2:.9 r:.1 | A2:1.4 r:.1 E3:.4 r:.1 A2:.9 r:.1 C3:.9 r:.1 | D3:1.4 r:.1 A2:.4 r:.1 D3:.9 r:.1 A2:.9 r:.1 | '
      'G2:1.4 r:.1 D3:.4 r:.1 G2:.9 r:.1 B2:.9 r:.1 | A2:1.4 r:.1 E3:.4 r:.1 A2:.9 r:.1 C#3:.9 r:.1 | A2:1.4 r:.1 E3:.4 r:.1 A2:.9 r:.1 C3:.9 r:.1 | D3:1.4 r:.1 A2:.4 r:.1 D3:.9 r:1.1 |';
  const lied = 'r:.5 D5:.5 G5:.5 B5:.5 A5:1 G5:.7 r:.3 | E5:.5 G5:1 E5:.5 C5:1.5 r:.5 | r:.5 D5:.5 F#5:.5 A5:.5 C6:1 A5:.7 r:.3 | B5:.5 A5:1 G5:.5 D5:1.5 r:.5 | '
      'r:.5 D5:.5 G5:.5 B5:.5 D6:1 B5:.7 r:.3 | C6:.5 A5:1 G5:.5 E5:1.5 r:.5 | F#5:.5 A5:.5 C6:.5 A5:.5 F#5:.5 D5:.5 E5:.5 F#5:.5 | G5:1.2 r:.8 G5:.4 r:1.6 |';
  const weit = 'G5:1.5 E5:.5 B4:1.6 r:.4 | r:.5 E5:.5 G5:.5 B5:.5 A5:.5 G5:.5 E5:1 | C5:1.5 E5:.5 A5:1.6 r:.4 | F#5:.5 A5:1 F#5:.5 D5:1.5 r:.5 | '
      'B5:1.5 G5:.5 D5:1.6 r:.4 | r:.5 C#5:.5 E5:.5 G5:.5 A5:.5 G5:.5 E5:1 | C5:.5 E5:.5 A5:.5 E5:.5 C6:1 A5:1 | F#5:1.5 E5:.5 D5:1.5 r:.5 |';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.08, locker: 0.006)
    ..spiele(bass, v: 0.5)
    ..spiele(bass, takt: 9, v: 0.52)
    ..spiele(bassTeil, takt: 17, v: 0.52)
    ..spiele(bass, takt: 25, v: 0.54)
    ..spiele(bassTeil, takt: 33, v: 0.52)
    ..spiele(bass, takt: 41, v: 0.56);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -26, hall: 0.12, lage: -0.32, locker: 0.008)
    ..begleite(akk, const ['.5:.3@.4 1.5:.3@.36 2.5:.3@.42 3.5:.3@.36'], v: 0.4)
    ..begleite(akk, const ['.5:.3@.4 1.5:.3@.36 2.5:.3@.42 3.5:.3@.36'], takt: 9, v: 0.4)
    ..begleite(teil, const ['.5:.3@.4 1.5:.3@.36 2.5:.3@.42 3.5:.3@.36'], takt: 17, v: 0.4)
    ..begleite(akk, const ['.5:.3@.42 1.5:.3@.38 2.5:.3@.44 3.5:.3@.38'], takt: 25, v: 0.42)
    ..begleite(teil, const ['.5:.3@.4 1.5:.3@.36 2.5:.3@.42 3.5:.3@.36'], takt: 33, v: 0.4)
    ..begleite(akk, const ['.5:.3@.44 1.5:.3@.4 2.5:.3@.46 3.5:.3@.4'], takt: 41, v: 0.44);
  p.stimme('blech', klang: xylophon, pegel: -23, hall: 0.24, lage: 0.18, locker: 0.006)
    ..spiele(lied, takt: 9, v: 0.48)
    ..spiele(lied, takt: 25, v: 0.44)
    ..spiele(lied, takt: 41, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.22, lage: 0.05, locker: 0.012)
    ..spiele(weit, takt: 17, v: 0.5)
    ..spiele(lied, takt: 25, um: -12, v: 0.46)
    ..spiele('r:2 D5:1 B4:1 | r:2 C5:1 E5:1 | r:2 C5:1 A4:1 | r:2 B4:1 D5:1 | r:2 D5:1 G5:1 | r:2 E5:1 C5:1 | r:2 A4:1 C5:1 | B4:1 r:3 |', takt: 41, v: 0.36);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -23, hall: 0.24, lage: -0.12, locker: 0.012, kette: [() => Filter.hoch(220), () => Filter.hochRegal(5200, -5)]).spiele(weit, takt: 33, um: -12, v: 0.5);
  // Er.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.16, lage: -0.22, locker: 0.016)
    ..spiele('G2:.5 r:.5 D3:.5 r:.5 G2:.5 r:.5 B2:.5 r:.5 | C3:.5 r:.5 E3:.5 r:.5 G3:.7 r:1.3 | D3:.5 r:.5 A2:.5 r:.5 D3:.5 r:.5 F#3:.5 r:.5 | G3:.5 F#3:.5 E3:.5 D3:.5 G2:.7 r:1.3 | '
        'G2:.5 r:.5 D3:.5 r:.5 G2:.5 r:.5 B2:.5 r:.5 | C3:.5 r:.5 E3:.5 r:.5 G3:.7 r:1.3 | A3:.5 r:.5 F#3:.5 r:.5 D3:.5 r:.5 C3:.5 r:.5 | B2:.5 r:.5 D3:.5 r:.5 G2:.7 r:1.3 |', v: 0.5)
    ..spiele('r:4 | r:2 G3:.5 E3:.5 C3:.7 r:.3 | r:4 | r:2 B2:.5 D3:.5 G2:.7 r:.3 | r:4 | r:2 G3:.5 E3:.5 C3:.7 r:.3 | r:4 | r:2 D3:.5 B2:.5 G2:.7 r:.3 |', takt: 25, v: 0.48)
    ..spiele('r:4 | r:2 G3:.5 E3:.5 C3:.7 r:.3 | r:4 | r:2 B2:.5 D3:.5 G2:.7 r:.3 | r:4 | r:2 G3:.5 E3:.5 C3:.7 r:.3 | r:4 | r:2 D3:.5 B2:.5 G2:.7 r:.3 |', takt: 41, v: 0.5);
  p.stimme('trommel', klang: trommelDum, pegel: -27, hall: 0.12, locker: 0.004)
    .muster('6..5..5.', takt: 9, anzahl: 40);
  p.stimme('tek', klang: trommelTek, pegel: -31, hall: 0.14, lage: 0.3, locker: 0.005)
    ..muster('..4.4..4', takt: 9, anzahl: 16)
    ..muster('..4.4.44', takt: 25, anzahl: 24);
  p.stimme('hihat', klang: hihat, pegel: -37, hall: 0.06, lage: 0.22, locker: 0.004).muster('4.5.4.5.', takt: 9, anzahl: 40);
  return p;
}
