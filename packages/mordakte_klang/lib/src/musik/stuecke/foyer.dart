import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Ein gehender Bass: vier Viertel, kurz abgesetzt.
String _geh(String toene) => '${toene.split(' ').map((t) => '$t:.9 r:.1').join(' ')} | ';

/// Das Foyer der Großen Bühne, „Bitte Platz nehmen“ in B-Dur: Die Leute suchen ihr Handy, die Kapelle ist schon warm. Swing, der
/// auch beim fünften Durchgang noch höflich ist.
Partitur foyer() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 48, raum: Raum.saal, swing: 0.6, samen: 1181, glanz: 1);
  const bb = 'Bb3+D4+G4', g7 = 'B3+D4+F4', cm = 'Bb3+Eb4+G4', f7 = 'A3+Eb4+G4', dm = 'A3+C4+F4', es = 'G3+C4+Eb4', edim = 'G3+Bb3+C#4', c7 = 'Bb3+C4+E4', bf = 'Bb3+D4+F4';
  const akk = '$bb $g7 $cm $f7 $dm $g7 $cm/A3+C4+Eb4 $bb', teil = '$es $edim $bf $g7 $cm $c7 $f7 $f7', wart = '$bb $g7 $cm $f7';
  final bass = [for (final t in const ['Bb2 D3 F3 D3', 'G2 B2 D3 F3', 'C3 Eb3 G3 Eb3', 'F3 Eb3 C3 A2', 'D3 F3 A3 F3', 'G2 B2 D3 G2', 'C3 Eb3 F3 A2', 'Bb2 F2 Bb2 F2']) _geh(t)].join();
  final bassTeil = [for (final t in const ['Eb3 G3 Bb3 G3', 'E3 G3 Bb3 G3', 'F3 D3 Bb2 D3', 'G2 B2 D3 F3', 'C3 Eb3 G3 Eb3', 'C3 E3 G3 E3', 'F2 A2 C3 Eb3', 'F3 Eb3 C3 A2']) _geh(t)].join();
  final bassWart = [for (final t in const ['Bb2 D3 F3 D3', 'G2 B2 D3 F3', 'C3 Eb3 G3 Eb3', 'F3 Eb3 C3 A2']) _geh(t)].join();
  const lied = 'r:.5 F4:.5 G4:.5 Bb4:.5 D5:1 C5:.5 Bb4:.5 | B4:1.5 G4:.5 D5:1.6 r:.4 | r:.5 G4:.5 Bb4:.5 C5:.5 Eb5:1 D5:.5 C5:.5 | A4:1.5 F4:.5 C5:1.6 r:.4 | '
      'D5:.5 F5:1 D5:.5 C5:1 A4:1 | B4:.5 D5:1 F5:.5 D5:1.6 r:.4 | Eb5:1 C5:.5 G4:.5 A4:1 C5:1 | Bb4:1.2 r:2.8 |';
  const weit = 'Eb5:1.5 C5:.5 G4:1 Bb4:1 | E5:1.5 C#5:.5 Bb4:1.6 r:.4 | F5:1.5 D5:.5 Bb4:1 D5:1 | F5:1 D5:1 B4:1.6 r:.4 | Eb5:1 G5:1 Bb5:1.5 G5:.5 | E5:1 G5:1 C5:1.6 r:.4 | A4:1 C5:1 Eb5:1 G5:1 | F5:2.4 r:1.6 |';
  const einwurf = 'r:4 | r:2.5 D5:.5 F5:.4 r:.6 | r:4 | r:2.5 C5:.5 Eb5:.4 r:.6 | r:4 | r:2.5 D5:.5 F5:.4 r:.6 | r:4 | r:1.5 F5:.5 D5:.5 Bb4:.4 r:1.1 |';
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.1, locker: 0.006)
    ..spiele(bassWart, v: 0.5)
    ..spiele(bass, takt: 5, v: 0.52)
    ..spiele(bass, takt: 13, v: 0.54)
    ..spiele(bassTeil, takt: 21, v: 0.54)
    ..spiele(bass, takt: 29, v: 0.58)
    ..spiele(bass, takt: 37, v: 0.52)
    ..spiele(bassWart, takt: 45, v: 0.5);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -26, hall: 0.12, lage: -0.3, locker: 0.008)
    ..begleite(akk, const ['0:.3@.3 1:.3@.4 2:.3@.3 3:.3@.42'], takt: 13, v: 0.38)
    ..begleite(teil, const ['0:.3@.3 1:.3@.4 2:.3@.3 3:.3@.42'], takt: 21, v: 0.38)
    ..begleite(akk, const ['0:.3@.32 1:.3@.42 2:.3@.32 3:.3@.44'], takt: 29, v: 0.42);
  p.stimme('klavier', klang: barklavier, pegel: -25.5, hall: 0.18, lage: -0.15, locker: 0.012)
    ..begleite(wart, const ['1.5:.4@.34 3:.4@.32', '.5:.4@.32 2.5:.4@.34'], v: 0.36)
    ..begleite(akk, const ['1.5:.4@.32 3:.4@.3', '.5:.4@.3 2.5:.4@.32'], takt: 5, v: 0.34)
    ..begleite(akk, const ['1.5:.4@.34 3:.4@.32', '.5:.4@.32 2.5:.4@.34'], takt: 37, v: 0.36)
    ..begleite(wart, const ['1.5:.4@.34 3:.4@.32', '.5:.4@.32 2.5:.4@.34'], takt: 45, v: 0.36);
  p.stimme('vibraphon', klang: vibraphon, pegel: -21.5, hall: 0.28, lage: 0.2, locker: 0.01)
    ..spiele(lied, takt: 5, v: 0.48)
    ..begleite(teil, const ['0:1.8@.3 2.5:1.2@.28'], takt: 21, um: 12, v: 0.32)
    ..spiele(lied, takt: 37, v: 0.44);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.22, lage: 0.06, locker: 0.012)
    ..spiele(lied, takt: 13, v: 0.52)
    ..spiele(lied, takt: 29, um: 12, v: 0.44)
    ..spiele(einwurf, takt: 37, v: 0.36);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -21.5, hall: 0.22, lage: -0.1, locker: 0.012, kette: [() => Filter.hoch(260), () => Filter.hochRegal(4800, -6)])
    ..spiele(einwurf, takt: 13, v: 0.4)
    ..spiele(weit, takt: 21, v: 0.52)
    ..spiele(lied, takt: 29, v: 0.52);
  p.stimme('ride', klang: ride, pegel: -35, hall: 0.18, lage: 0.22, locker: 0.006).muster('5..45..4', takt: 13, anzahl: 24);
  p.stimme('fuss', klang: hihatFuss, pegel: -34, hall: 0.1, lage: 0.2, locker: 0.004).muster('..5...5.', anzahl: 48);
  p.stimme('besen', klang: besenKreis, pegel: -34, hall: 0.12, lage: 0.05).muster('5...4...', anzahl: 48, dauer: 1.6);
  return p;
}
