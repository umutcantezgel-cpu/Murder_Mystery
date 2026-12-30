import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Drei Stücke mehr für die langen Kapitel in „Das Siegel“.

/// Das Siegel „Vanille“ auf D: Es riecht nach etwas, das in keiner Grabkammer etwas verloren hat. Eine Habanera für Oud und Flöte,
/// die sich zweimal umsieht, bevor sie weitergeht.
Partitur vanille() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 36, raum: Raum.gewoelbe, samen: 1171, glanz: 1.5);
  const akk = 'A3+D4+F#4 A3+D4+F#4 Bb3+D4+G4 A3+D4+F#4 Bb3+D4+G4 A3+D4+F#4 C4+Eb4+G4 A3+D4+F#4';
  const teil = 'Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 C4+Eb4+G4 Bb3+D4+F4 C4+Eb4+G4 A3+D4+F#4 A3+D4+F#4';
  const d = 'D3:1.4 r:.1 A2:.4 r:.1 D3:.9 r:.1 A2:.9 r:.1', g = 'G2:1.4 r:.1 D3:.4 r:.1 G2:.9 r:.1 D3:.9 r:.1', c = 'C3:1.4 r:.1 G2:.4 r:.1 C3:.9 r:.1 G2:.9 r:.1';
  const b = 'Bb2:1.4 r:.1 F2:.4 r:.1 Bb2:.9 r:.1 F2:.9 r:.1', f = 'F2:1.4 r:.1 C3:.4 r:.1 F2:.9 r:.1 C3:.9 r:.1';
  const bass = '$d | $d | $g | $d | $g | $d | $c | $d |', bassTeil = '$b | $f | $g | $c | $b | $c | $d | $d |';
  const lied = 'A4:1.5 Bb4:.5 A4:.5 G4:.5 F#4:1 | G4:.5 F#4:.5 Eb4:.5 F#4:.5 D4:1.6 r:.4 | D5:1.5 Eb5:.5 D5:.5 C5:.5 Bb4:1 | A4:2.6 r:1.4 | '
      'Bb4:1.5 C5:.5 D5:1 G5:1 | F#5:.5 G5:.5 Eb5:.5 C5:.5 D5:1.6 r:.4 | C5:.5 Bb4:.5 A4:.5 G4:.5 F#4:.5 G4:.5 Eb4:1 | D4:2.6 r:1.4 |';
  const weit = 'D5:1.5 F5:.5 Bb5:1 A5:1 | C5:1.5 F5:.5 A5:1.6 r:.4 | G5:1 Bb5:.5 A5:.5 G5:1 D5:1 | Eb5:2.6 r:1.4 | D5:1.5 F5:.5 Bb5:1 A5:1 | G5:1 Eb5:1 C5:1.6 r:.4 | A4:.5 Bb4:.5 C5:.5 D5:.5 Eb5:.5 D5:.5 C5:1 | F#4:1 A4:1 D5:1.6 r:.4 |';
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.12, locker: 0.006)
    ..spiele('$d | $d | $d | $d |', v: 0.46)
    ..spiele(bass, takt: 5, v: 0.48)
    ..spiele(bass, takt: 13, v: 0.5)
    ..spiele(bassTeil, takt: 21, v: 0.5)
    ..spiele(bass, takt: 29, v: 0.54);
  p.stimme('oud', klang: oud, pegel: -21.5, hall: 0.22, lage: -0.15, locker: 0.01)
    ..spiele(lied, takt: 5, v: 0.5)
    ..begleite(akk, const ['1.5:.4@.34 2.5:.4@.38 3.5:.4@.34'], takt: 13, v: 0.38)
    ..begleite(teil, const ['1.5:.4@.34 2.5:.4@.38 3.5:.4@.34'], takt: 21, v: 0.38)
    ..spiele(lied, takt: 29, v: 0.54);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.36, lage: 0.12, locker: 0.014)
    ..spiele(lied, takt: 13, v: 0.48)
    ..spiele(weit, takt: 21, v: 0.5)
    ..spiele('r:4 | r:2 A4:1 F#4:1 | r:4 | r:1 D5:.5 Eb5:.5 F#5:1.6 r:.4 | r:4 | r:2 A5:1 F#5:1 | r:4 | r:1 A4:.5 Bb4:.5 F#4:1.6 r:.4 |', takt: 29, v: 0.36);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23, hall: 0.36, lage: -0.05, locker: 0.018)
    ..spiele('F3:3.6 r:.4 | A3:3.6 r:.4 | G3:3.6 r:.4 | G3:3.6 r:.4 | F3:3.6 r:.4 | Eb3:3.6 r:.4 | F#3:3.6 r:.4 | A3:2.6 r:1.4 |', takt: 21, v: 0.42)
    ..spiele('D3:3.6 r:.4 | D3:3.6 r:.4 | Bb3:3.6 r:.4 | A3:3.6 r:.4 | G3:3.6 r:.4 | A3:3.6 r:.4 | G3:3.6 r:.4 | F#3:2.6 r:1.4 |', takt: 29, v: 0.42);
  p.stimme('trommel', klang: trommelDum, pegel: -26, hall: 0.18, locker: 0.004)
    .muster('7..5..5.', takt: 3, anzahl: 34);
  p.stimme('tek', klang: trommelTek, pegel: -30, hall: 0.2, lage: 0.28, locker: 0.005)
    .muster('..4.4..4', takt: 13, anzahl: 24);
  p.stimme('schellen', klang: schellen, pegel: -35, hall: 0.24, lage: -0.35, locker: 0.006).muster('....4...', takt: 21, anzahl: 16);
  // Ein Löffelchen.
  p.stimme('loeffel', klang: glas, pegel: -30, hall: 0.36, lage: 0.4, locker: 0.02)
    ..spiele('r:4 | r:3 D6:.5 F#6:.5 | r:4 | r:2.5 A5:.5 D6:.5 r:.5 |', v: 0.36)
    ..spiele('r:4 | r:4 | r:4 | r:2.5 F#5:.5 D6:.5 r:.5 | r:4 | r:4 | r:4 | r:2.5 A5:.5 D6:.5 r:.5 |', takt: 13, v: 0.34);
  return p;
}

/// Das Siegel „Einmal in der Minute“ auf D: Der Sand trägt jedes Geräusch fort. Das Stück dauert genau zwei Minuten, und einmal in
/// jeder Minute, auf die Sekunde, schlägt jemand gegen Metall. Dazwischen wird gewartet.
Partitur einmalJeMinute() {
  // Sechzig Schläge in der Minute, fünfzehn Takte sind eine.
  final p = Partitur(tempo: 60, zaehler: 4, takte: 30, raum: Raum.saal, samen: 1172, glanz: 3);
  const akk = 'A3+D4+F4 Bb3+D4+G4 A3+C4+F4 A3+D4+F4 G3+Bb3+Eb4 Bb3+D4+G4 A3+D4+E4';
  const lied = 'A4:3 G4:.5 F4:.5 | G4:2 D5:1.6 r:.4 | C5:2 A4:1 F4:1 | A4:3 r:1 | Bb4:2 G4:1 Eb4:1 | D4:1 G4:1 Bb4:1.6 r:.4 | A4:3 r:1 |';
  p.stimme('tamtam', klang: tamtam, pegel: -22, hall: 0.5, lage: 0.1, locker: 0)
    ..spiele('A4:4 |', takt: 1, v: 0.5)
    ..spiele('A4:4 |', takt: 16, v: 0.5);
  p.stimme('sand', klang: flaeche, pegel: -27, hall: 0.5, lage: 0, locker: 0.02)
    ..spiele('D3+A3:7.8 r:.2 | D3+A3:7.8 r:.2 | D3+G3:7.8 r:.2 | D3+A3:3.8 r:.2 |', takt: 2, v: 0.36)
    ..begleite(akk, const ['0:3.9'], takt: 9, v: 0.34)
    ..spiele('D3+A3:7.8 r:.2 | D3+A3:7.8 r:.2 | D3+G3:7.8 r:.2 | D3+A3:3.8 r:.2 |', takt: 17, v: 0.36)
    ..begleite(akk, const ['0:3.9'], takt: 24, v: 0.36);
  p.stimme('harfe', klang: harfe, pegel: -24.5, hall: 0.4, lage: -0.25, locker: 0.02)
    ..spiele('r:4 | r:1 D4:.5 A4:.5 D5:1 r:1 | r:4 | r:1 D4:.5 F4:.5 C5:1 r:1 | r:4 | r:1 D4:.5 G4:.5 Bb4:1 r:1 | r:4 |', takt: 2, v: 0.36)
    ..zerlege(akk, '0.1.2.1.', takt: 9, v: 0.32)
    ..spiele('r:4 | r:1 D4:.5 A4:.5 D5:1 r:1 | r:4 | r:1 D4:.5 F4:.5 C5:1 r:1 | r:4 | r:1 D4:.5 G4:.5 Bb4:1 r:1 | r:4 |', takt: 17, v: 0.36)
    ..zerlege(akk, '0.12..1.', takt: 24, v: 0.34);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.48, lage: 0.15, locker: 0.02)
    ..spiele(lied, takt: 9, v: 0.44)
    // Antwort, von weit weg.
    ..spiele('r:3 A5:1 | r:4 | r:3 F5:1 | E5:1.6 r:2.4 | r:3 G5:1 | F5:.5 D5:1.1 r:2.4 | r:4 |', takt: 17, v: 0.3);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.42, lage: -0.1, locker: 0.022).spiele(lied, takt: 24, um: -12, v: 0.48);
  p.stimme('bass', klang: bassStreicher, pegel: -27, hall: 0.3)
    ..spiele('D3:3.8 r:.2 | G2:3.8 r:.2 | F2:3.8 r:.2 | D3:3.8 r:.2 | Eb3:3.8 r:.2 | G2:3.8 r:.2 | A2:3.6 r:.4 |', takt: 9, v: 0.36)
    ..spiele('D3:3.8 r:.2 | G2:3.8 r:.2 | F2:3.8 r:.2 | D3:3.8 r:.2 | Eb3:3.8 r:.2 | G2:3.8 r:.2 | A2:3.6 r:.4 |', takt: 24, v: 0.38);
  p.stimme('sterne', klang: glas, pegel: -31, hall: 0.5, lage: 0.4, locker: 0.05)
    ..spiele('r:2.5 A5:.5 r:1 | r:4 | r:.5 D6:.5 r:3 | r:4 | r:3 F5:.5 r:.5 | r:4 | r:1.5 A5:.5 r:2 |', takt: 2, v: 0.34)
    ..spiele('r:2.5 A5:.5 r:1 | r:4 | r:.5 D6:.5 r:3 | r:4 | r:3 F5:.5 r:.5 | r:4 | r:1.5 A5:.5 r:2 |', takt: 17, v: 0.34);
  return p;
}

/// Das Siegel „Zwei Dörfer weiter“ auf A: Auf der Ladefläche eines Lastwagens mitten durch eine Hochzeit. Niemand kennt das Paar,
/// aber alle klatschen.
Partitur zweiDoerfer() {
  final p = Partitur(tempo: 132, zaehler: 4, takte: 48, raum: Raum.saal, samen: 1173, glanz: 1);
  const a = 'A3+C#4+E4', dm = 'A3+D4+F4', gm = 'Bb3+D4+G4', f = 'A3+C4+F4', c = 'G3+C4+E4', b = 'Bb3+D4+F4';
  const akk = '$a $a $dm $dm $gm $dm $a $a', teil = '$f $c $dm $a $b $f $gm $a';
  const lied = 'A4:.5 Bb4:.5 C#5:.5 D5:.5 E5:1 D5:.5 C#5:.5 | D5:.5 C#5:.5 Bb4:.5 C#5:.5 A4:1.6 r:.4 | D5:.5 E5:.5 F5:.5 E5:.5 D5:1 A5:1 | G5:.5 F5:.5 E5:.5 F5:.5 D5:1.6 r:.4 | '
      'Bb5:1 A5:.5 G5:.5 A5:.5 G5:.5 F5:1 | G5:.5 F5:.5 E5:.5 D5:.5 F5:1 E5:.5 D5:.5 | C#5:.5 D5:.5 E5:.5 D5:.5 C#5:.5 Bb4:.5 C#5:1 | A4:1.2 r:.8 A4:.4 r:1.6 |';
  const weit = 'F5:1.5 G5:.5 A5:1 C6:1 | G5:1.5 E5:.5 C5:1.6 r:.4 | D5:1 F5:1 A5:1.5 F5:.5 | E5:1.5 D5:.5 C#5:1.6 r:.4 | D5:1 F5:1 Bb5:1.5 A5:.5 | A5:1 F5:1 C5:1.6 r:.4 | Bb4:1 D5:1 G5:1 F5:1 | E5:1.2 r:.8 A4:.4 r:1.6 |';
  const bass = 'A2:.9 r:.6 A2:.4 r:.1 E3:.9 r:1.1 | A2:.9 r:.6 A2:.4 r:.1 E3:.9 r:1.1 | D3:.9 r:.6 D3:.4 r:.1 A2:.9 r:1.1 | D3:.9 r:.6 D3:.4 r:.1 A2:.9 r:1.1 | G2:.9 r:.6 G2:.4 r:.1 D3:.9 r:1.1 | D3:.9 r:.6 D3:.4 r:.1 A2:.9 r:1.1 | A2:.9 r:.6 A2:.4 r:.1 E3:.9 r:1.1 | A2:.9 r:.6 A2:.4 r:.1 A2:.9 r:1.1 |';
  const bassTeil = 'F2:.9 r:.6 F2:.4 r:.1 C3:.9 r:1.1 | C3:.9 r:.6 C3:.4 r:.1 G2:.9 r:1.1 | D3:.9 r:.6 D3:.4 r:.1 A2:.9 r:1.1 | A2:.9 r:.6 A2:.4 r:.1 E3:.9 r:1.1 | Bb2:.9 r:.6 Bb2:.4 r:.1 F2:.9 r:1.1 | F2:.9 r:.6 F2:.4 r:.1 C3:.9 r:1.1 | G2:.9 r:.6 G2:.4 r:.1 D3:.9 r:1.1 | A2:.9 r:.6 A2:.4 r:.1 A2:.9 r:1.1 |';
  final kb = p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08, locker: 0.006);
  final gitarre = p.stimme('oud', klang: oud, pegel: -24.5, hall: 0.14, lage: -0.25, locker: 0.008);
  for (final (t, k, l, v) in const [(1, akk, bass, .42), (9, akk, bass, .44), (17, teil, bassTeil, .42), (25, akk, bass, .46), (33, teil, bassTeil, .44), (41, akk, bass, .5)]) {
    kb.spiele(l, takt: t, v: v + .06);
    if (t > 1) gitarre.begleite(k, const ['1:.3@.38 1.5:.3@.32 3:.3@.42 3.5:.3@.32'], takt: t, v: v);
  }
  gitarre.spiele(lied, v: 0.5);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20.5, hall: 0.24, lage: 0.12, locker: 0.012)
    ..spiele(lied, takt: 9, v: 0.52)
    ..spiele(weit, takt: 33, v: 0.5)
    ..spiele(lied, takt: 41, v: 0.56);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.22, lage: -0.05, locker: 0.012)
    ..spiele(weit, takt: 17, v: 0.52)
    ..spiele(lied, takt: 25, v: 0.52)
    ..spiele('r:3 C5:.5 F5:.5 | r:3 E5:.5 G5:.5 | r:3 D5:.5 F5:.5 | r:3 A4:.5 C#5:.5 | r:3 F5:.5 D5:.5 | r:3 A5:.5 F5:.5 | r:3 D5:.5 Bb4:.5 | C#5:1.2 r:2.8 |', takt: 33, v: 0.4);
  p.stimme('akkordeon', klang: akkordeon, pegel: -26, hall: 0.18, lage: 0.32, locker: 0.012)
    ..begleite(teil, const ['0:1.8 2:1.6'], takt: 17, v: 0.34)
    ..begleite(akk, const ['0:.8@.36 1.5:.4@.34 2:1.6@.36'], takt: 25, v: 0.36)
    ..begleite(teil, const ['0:1.8 2:1.6'], takt: 33, v: 0.36)
    ..spiele(lied, takt: 41, um: -12, v: 0.42);
  p.stimme('dum', klang: trommelDum, pegel: -23.5, hall: 0.12, locker: 0.003).muster('8...7...', takt: 5, anzahl: 44);
  p.stimme('tek', klang: trommelTek, pegel: -27, hall: 0.14, lage: 0.26, locker: 0.004)
    ..muster('.6.6..6.', takt: 5, anzahl: 20)
    ..muster('.6.6..65', takt: 25, anzahl: 24);
  p.stimme('klatschen', klang: schnipsen, pegel: -31, hall: 0.2, lage: -0.35, locker: 0.012)
    ..muster('..5...5.', takt: 25, anzahl: 8)
    ..muster('..5...55', takt: 41, anzahl: 8);
  p.stimme('schellen', klang: schellen, pegel: -33, hall: 0.16, lage: 0.35, locker: 0.005).muster('4.5.4.5.', takt: 9, anzahl: 40);
  return p;
}
