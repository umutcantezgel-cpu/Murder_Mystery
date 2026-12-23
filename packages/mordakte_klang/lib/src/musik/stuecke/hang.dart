import 'dart:math' as math;

import '../../zufall.dart';
import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Eine Nacht im Haus am Hang: zwei Stimmen, die sich fünfundsechzig Jahre lang
// höflich ausreden lassen, und das Verhör eines Klavierstimmers.

/// Ein Griff aus drei Tönen, über einen Takt gewiegt.
String _wiege(String griffe) => '${[
      for (final g in griffe.split(' '))
        if (g.split('+') case [final a, final b, final c]) '$a:1 $b:.5 $c:1 $b:.5 $c:1',
    ].join(' | ')} |';

/// „Ist schon Donnerstag?“ in F-Dur. Die Flöte sagt etwas, dann sagt die
/// Klarinette etwas, und keine fragt die andere. Erst in der letzten Runde
/// fangen beide zugleich an, und es passt, als hätten sie geübt.
Partitur donnerstag() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 44, raum: Raum.saal, samen: 841, glanz: 0.9);
  const akkA = 'A3+C4+E4 A3+D4+F4 Bb3+D4+A4 Bb3+C4+G4 A3+C4+E4 G3+C4+E4 G3+Bb3+D4 G3+Bb3+E4';
  const akkB = 'A3+D4+F4 Bb3+D4+F4 Bb3+D4+G4 G3+A3+C#4 A3+D4+F4 A3+C4+F4 Bb3+D4+F4 G3+Bb3+E4';
  const bassA = 'F2:3 r:1 | D2:3 r:1 | Bb1:3 r:1 | C2:3 r:1 | F2:3 r:1 | A2:3 r:1 | G2:3 r:1 | C2:2 E2:1 r:1 |';
  const bassB = 'D2:3 r:1 | Bb1:3 r:1 | G2:3 r:1 | A2:3 r:1 | D2:3 r:1 | C2:3 r:1 | Bb1:3 r:1 | C2:2 E2:1 r:1 |';
  // C, A, F, E. Was danach kommt, hat sie immer weggelassen.
  const hedda = 'C5:1 A5:1 F5:1 E5:1 | r:4 | D5:1 F5:1 A5:1.5 G5:.5 | r:4 | C5:1 A5:1 F5:1 E5:1 | r:4 | Bb5:1 A5:.5 G5:.5 D5:2 | r:4 |';
  const marlies = 'r:4 | D4:1 F4:1 A4:1.5 G4:.5 | r:4 | C5:1 Bb4:.5 G4:.5 E4:2 | r:4 | C4:1 E4:1 G4:2 | r:4 | E4:1 G4:1 C4:2 |';
  const heddaB = 'F5:1.5 E5:.5 D5:2 | r:4 | D5:1 Bb5:1 G5:2 | r:4 | A5:1.5 G5:.5 F5:2 | r:4 | D5:1 F5:1 Bb5:1.5 A5:.5 | r:4 |';
  const marliesB = 'r:4 | D4:1 F4:1 Bb4:2 | r:4 | A4:1 G4:.5 E4:.5 C#4:2 | r:4 | C5:1.5 Bb4:.5 A4:2 | r:4 | G4:1 E4:1 C4:2 |';
  const beideOben = 'C5:1 A5:1 F5:1 E5:1 | F5:1 D5:1 A5:2 | D5:1 F5:1 A5:1.5 G5:.5 | E5:1 G5:1 C6:2 | C5:1 A5:1 F5:1 E5:1 | G5:1 E5:1 C5:2 | Bb5:1 A5:.5 G5:.5 D5:1 E5:1 | F5:4 |';
  const beideUnten = 'A4:1 C5:1 A4:1 G4:1 | A4:1 F4:1 D5:2 | F4:1 A4:1 D5:1.5 Bb4:.5 | G4:1 Bb4:1 E5:2 | A4:1 C5:1 A4:1 G4:1 | E4:1 G4:1 E4:2 | D5:1 C5:.5 Bb4:.5 G4:1 Bb4:1 | A4:4 |';
  p.stimme('klavier', klang: filzklavier, pegel: -22.5, hall: 0.34, lage: -0.14, locker: 0.014)
    ..spiele(_wiege('A3+C4+E4 A3+D4+F4 Bb3+D4+A4 Bb3+C4+G4'), v: 0.3)
    ..spiele(_wiege(akkA), takt: 5, v: 0.32)
    ..spiele(_wiege(akkB), takt: 13, v: 0.32)
    ..spiele(_wiege(akkA), takt: 21, v: 0.34)
    ..spiele(_wiege(akkA), takt: 29, v: 0.36)
    ..spiele(_wiege('A3+C4+E4 A3+D4+F4 Bb3+D4+A4 Bb3+C4+G4'), takt: 37, v: 0.3)
    ..spiele(_wiege('A3+C4+E4 A3+D4+F4 Bb3+D4+A4'), takt: 41, v: 0.26)
    ..spiele('Bb3+C4+G4:4 |', takt: 44, v: 0.24);
  p.stimme('bass', klang: pizzicato, pegel: -23.5, hall: 0.22, lage: 0.02, locker: 0.01)
    ..spiele(bassA, takt: 5, v: 0.44)
    ..spiele(bassB, takt: 13, v: 0.44)
    ..spiele(bassA, takt: 21, v: 0.46)
    ..spiele(bassA, takt: 29, v: 0.5)
    ..spiele('F2:3 r:1 | D2:3 r:1 | Bb1:3 r:1 | C2:3 r:1 |', takt: 37, v: 0.4);
  p.stimme('hedda', linie: LinienArt.altflote, pegel: -20.5, hall: 0.42, lage: -0.34, locker: 0.02)
    ..spiele(hedda, takt: 5, v: 0.5)
    ..spiele(heddaB, takt: 13, v: 0.52)
    ..spiele(hedda, takt: 21, v: 0.52)
    ..spiele(beideOben, takt: 29, v: 0.58);
  p.stimme('marlies', linie: LinienArt.klarinette, pegel: -21, hall: 0.38, lage: 0.34, locker: 0.018)
    ..spiele(marlies, takt: 5, v: 0.5)
    ..spiele(marliesB, takt: 13, v: 0.52)
    ..spiele(marlies, takt: 21, v: 0.52)
    ..spiele(beideUnten, takt: 29, v: 0.56);
  // Einmal in jeder Runde sagt das Haus etwas dazu.
  p.stimme('celesta', klang: celesta, pegel: -27.5, hall: 0.55, lage: 0.12, locker: 0.012)
    ..spiele('r:4 | r:4 | r:4 | r:3 G5:1 |', v: 0.32)
    ..spiele('r:4 | r:2 A5:1 D6:1 | r:4 | r:2 G5:1 Bb5:1 | r:4 | r:2 E5:1 C6:1 | r:4 | r:3 C6:1 |', takt: 21, v: 0.36)
    ..spiele('C6:1 A6:1 F6:1 E6:1 | r:4 | r:4 | r:4 |', takt: 37, v: 0.34);
  p.stimme('cello', linie: LinienArt.cello, pegel: -25, hall: 0.4, lage: 0.0, locker: 0.02)
    ..spiele('D3:4 | F3:4 | G3:4 | E3:4 | F3:4 | A3:4 | Bb3:4 | G3:3 r:1 |', takt: 13, v: 0.4)
    ..spiele('F3:4 | A3:4 | Bb3:4 | G3:4 | A3:4 | C4:4 | Bb3:4 | A3:3 r:1 |', takt: 29, v: 0.44);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.45).begleite(akkA, const ['0:3.9@.32'], takt: 29, v: 0.32);
  // Die Wanduhr im Tagesraum. Sie geht, und niemand sieht hin.
  p.stimme('uhr', klang: randschlag, pegel: -36, hall: 0.4, lage: 0.5, locker: 0.002).muster('4...3...4...3...', anzahl: 44);
  return p;
}

/// Das eine C, das wie ein H klingt.
Probe _verstimmt(double f, double dauer, double v, KlangZufall z) => barklavier(f * math.pow(2, -0.78 / 12), dauer, v, z);

/// „Das Haus arbeitet“ in C-Dur: Jede Frage bekommt eine höfliche Antwort, und
/// jede Antwort endet auf demselben falschen Ton. Wer lange genug zuhört, merkt,
/// dass er ihn nur spielt, wenn er gerade nicht die Wahrheit sagt.
Partitur verhoerHabicht() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 40, swing: 0.6, raum: Raum.zimmer, samen: 842, glanz: 1.0);
  const akkA = 'E3+G3+A3 G3+A3+C#4 F3+A3+D4 F3+G3+B3 E3+G3+A3 A3+D4+F4 F3+A3+B3 E3+G3+A3';
  const akkB = 'E3+G3+A3 E3+G#3+B3 F3+A3+E4 F3+A3+D4 F3+G#3+D4 E3+G3+A3 F#3+A3+D4 F3+G3+B3';
  const bassA = 'C2:.8 r:1.2 G2:.8 r:1.2 | A2:.8 r:1.2 E2:.8 r:1.2 | D2:.8 r:1.2 A2:.8 r:1.2 | G2:.8 r:1.2 D2:.8 r:1.2 | C2:.8 r:1.2 E2:.8 r:1.2 | F2:.8 r:1.2 D2:.8 r:1.2 | G2:.8 r:1.2 B2:.8 r:1.2 | C2:.8 r:1.2 G2:.8 r:1.2 |';
  const bassB = 'A2:.8 r:1.2 E2:.8 r:1.2 | E2:.8 r:1.2 B2:.8 r:1.2 | F2:.8 r:1.2 A2:.8 r:1.2 | D2:.8 r:1.2 A2:.8 r:1.2 | F2:.8 r:1.2 G#2:.8 r:1.2 | A2:.8 r:1.2 C2:.8 r:1.2 | D2:.8 r:1.2 F#2:.8 r:1.2 | G2:.8 r:.2 F2:.8 r:.2 D2:.8 r:1.2 |';
  const frage = 'E4:.5 G4:.5 A4:1 G4:1 r:1 | E4:.5 A4:.5 C#5:1.5 A4:.5 r:1 | r:4 | r:4 | E4:.5 G4:.5 B4:1 A4:1 r:1 | F4:.5 A4:.5 D5:1.5 A4:.5 r:1 | r:4 | r:4 |';
  const antwort = 'r:4 | r:4 | A4:.5 F4:.5 D4:.5 F4:.5 A4:.5 B4:.5 r:1 | G4:.5 F4:.5 D4:.5 B3:.5 r:2 | r:4 | r:4 | B4:.5 A4:.5 G4:.5 F4:.5 D4:.5 B3:.5 r:1 | r:4 |';
  const falsch = 'r:4 | r:4 | r:3 C5:1 | r:2 C4:.5 r:.5 C4:1 | r:4 | r:4 | r:3 C4:1 | r:1 C4:.5 r:.5 C4:.5 r:1.5 |';
  p.stimme('bass', klang: pizzicato, pegel: -21, hall: 0.16, lage: 0.04, locker: 0.008)
    ..spiele(bassA, v: 0.5)
    ..spiele(bassA, takt: 9, v: 0.54)
    ..spiele(bassB, takt: 17, v: 0.52)
    ..spiele(bassA, takt: 25, v: 0.56)
    ..spiele(bassA, takt: 33, v: 0.52);
  p.stimme('frage', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.26, lage: 0.26, locker: 0.012)
    ..spiele(frage, v: 0.48)
    ..spiele(frage, takt: 9, v: 0.52)
    ..spiele('C5:1.5 B4:.5 A4:1 r:1 | B4:1 G#4:.5 B4:.5 E5:1 r:1 | C5:1 A4:.5 C5:.5 F5:1 E5:1 | D5:2 r:2 | B4:1 G#4:.5 B4:.5 D5:1 r:1 | C5:1 E5:1 A4:1 r:1 | F#4:.5 A4:.5 D5:1 C5:1 A4:1 | B4:2 r:2 |', takt: 17, v: 0.54)
    ..spiele(frage, takt: 25, v: 0.56);
  p.stimme('klavier', klang: barklavier, pegel: -20.5, hall: 0.24, lage: -0.24, locker: 0.012)
    ..spiele(antwort, v: 0.5)
    ..spiele(antwort, takt: 9, v: 0.54)
    ..spiele(antwort, takt: 25, v: 0.56)
    ..spiele('r:4 | r:4 | A4:.5 F4:.5 D4:.5 F4:.5 A4:.5 B4:.5 r:1 | G4:.5 F4:.5 D4:.5 B3:.5 r:2 | r:4 | r:4 | r:4 | r:4 |', takt: 33, v: 0.46);
  p.stimme('schief', klang: _verstimmt, pegel: -21, hall: 0.24, lage: -0.24, locker: 0.012)
    ..spiele(falsch, v: 0.5)
    ..spiele(falsch, takt: 9, v: 0.54)
    ..spiele('r:4 | r:3 C5:1 | r:4 | r:3 C4:1 | r:4 | r:3 C5:1 | r:4 | r:2 C4:.5 r:.5 C4:1 |', takt: 17, v: 0.5)
    ..spiele(falsch, takt: 25, v: 0.58)
    ..spiele(falsch, takt: 33, v: 0.5);
  p.stimme('begleitung', klang: filzklavier, pegel: -26, hall: 0.22, lage: -0.1, locker: 0.01)
    ..begleite(akkA, const ['1:.4@.34 3:.4@.32'], takt: 9, v: 0.34)
    ..begleite(akkB, const ['1:.4@.36 2.5:.3@.3 3:.4@.34'], takt: 17, v: 0.36)
    ..begleite(akkA, const ['1:.4@.38 2.5:.3@.3 3:.4@.36'], takt: 25, v: 0.38);
  // Drei Häuser weiter hört jemand mit.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23.5, hall: 0.3, lage: 0.0, locker: 0.014)
    ..spiele('A2:4 | G#2:4 | A2:4 | F3:4 | D3:4 | C3:4 | D3:4 | G2:3 r:1 |', takt: 17, v: 0.44)
    ..spiele('E3:3 r:1 | C#3:3 r:1 | D3:3 r:1 | B2:3 r:1 | E3:3 r:1 | F3:3 r:1 | D3:3 r:1 | E3:3 r:1 |', takt: 25, v: 0.42);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.12, lage: 0.14, locker: 0.006)
    ..muster('..4...5...4..35.', takt: 9, anzahl: 24)
    ..muster('..4...4...4...4.', takt: 33, anzahl: 8);

  // --- Der Druck: Irgendwo schmilzt Schnee auf einem Kragen ---
  p.stimme('hut', klang: hihat, pegel: -30, hall: 0.1, lage: 0.24, locker: 0.003, stamm: 'spannung').muster('5..35..35..35.33', anzahl: 40, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....8.7.....', anzahl: 40, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.2, stamm: 'spannung')
    ..spiele('C2:4 | A1:4 | D2:4 | G1:4 | C2:4 | F2:4 | G1:4 | C2:4 |', v: 0.46)
    ..spiele('C2:4 | A1:4 | D2:4 | G1:4 | C2:4 | F2:4 | G1:4 | C2:4 |', takt: 9, v: 0.48)
    ..spiele('A1:4 | E2:4 | F2:4 | D2:4 | F2:4 | A1:4 | D2:4 | G1:4 |', takt: 17, v: 0.5)
    ..spiele('C2:4 | A1:4 | D2:4 | G1:4 | C2:4 | F2:4 | G1:4 | C2:4 |', takt: 25, v: 0.52)
    ..spiele('C2:4 | A1:4 | D2:4 | G1:4 | C2:4 | F2:4 | G1:4 | C2:4 |', takt: 33, v: 0.46);
  p.stimme('zitter', klang: zitterstreicher, pegel: -27, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite(akkA, const ['0:3.9@.36'], um: 12, v: 0.36)
    ..begleite(akkA, const ['0:3.9@.4'], takt: 9, um: 12, v: 0.4)
    ..begleite(akkB, const ['0:3.9@.44'], takt: 17, um: 12, v: 0.44)
    ..begleite(akkA, const ['0:3.9@.44'], takt: 25, um: 12, v: 0.44)
    ..begleite(akkA, const ['0:3.9@.36'], takt: 33, um: 12, v: 0.36);
  return p;
}
