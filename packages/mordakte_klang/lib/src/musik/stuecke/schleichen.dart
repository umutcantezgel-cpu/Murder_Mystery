import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Musik zum Schleichen, je Stück zwei Spuren: die erste geht auf Zehenspitzen
// und lässt viel Platz für Schritte und Türen, die zweite (`spannung`) rennt.
// Sie kann in jedem Takt gebraucht werden, darum ist sie von Anfang an dicht.
// Alle Stücke stehen in D, damit Einsätze passen.

/// Auf Zehenspitzen: gezupfter Bass, Pizzicato neben dem Schlag und eine
/// Klarinette, die um die Ecke schaut.
Partitur schleichen() {
  final p = Partitur(tempo: 100, zaehler: 4, takte: 32, swing: 0.57, raum: Raum.zimmer, samen: 701);

  final bass = p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.05, locker: 0.006);
  String geh(String a, String b, String c, [String d = 'r']) => '$a:.5 r:1 $b:.5@.45 $c:.5 r:1 $d:.5@.4 | ';
  final a = '${geh('D2', 'D2', 'A1')}${geh('D2', 'F2', 'E2', 'C#2')}${geh('D2', 'D2', 'A1')}${geh('Bb1', 'Bb1', 'A1', 'C#2')}';
  bass.spiele('$a${geh('G1', 'G1', 'D2')}${geh('G1', 'Bb1', 'A1', 'Ab1')}${geh('E2', 'E2', 'Bb1')} A1:.5 r:3.5 |', v: 0.66);
  bass.spiele('$a${geh('G1', 'G1', 'D2')}${geh('Bb1', 'Bb1', 'E2', 'Eb2')}${geh('D2', 'D2', 'A1')} D2:.5 r:2.5 A1:.5@.5 C#2:.5@.5 |', takt: 9, v: 0.66);
  bass.spiele('${geh('Bb1', 'Bb1', 'F2')}${geh('Bb1', 'D2', 'Db2', 'C2')}${geh('Eb2', 'Eb2', 'Bb1')}${geh('Eb2', 'G2', 'Gb2', 'F2')}${geh('E2', 'E2', 'Bb1')}${geh('E2', 'Ab2', 'G2', 'Bb1')} A1:.5 r:1 A1:.5@.5 Eb2:.5 r:1.5 | A1:.5 r:3.5 |', takt: 17, v: 0.68);
  bass.spiele('$a${geh('G1', 'G1', 'D2')}${geh('G1', 'Bb1', 'A1', 'Ab1')} D2:.5 r:1.5 A1:.5 r:1.5 | D2:.5 r:3.5 |', takt: 25, v: 0.64);

  final pizz = p.stimme('pizz', klang: pizzicato, pegel: -25, hall: 0.22, lage: -0.25, locker: 0.006);
  String tupf(String x, [String? y]) => 'r:1 $x:.5@.5 r:1.5 ${y ?? x}:.5@.38 r:.5 | ';
  final pa = '${tupf('F3+A3')}${tupf('F3+B3', 'G3+C#4')}${tupf('F3+A3')}${tupf('D3+F3', 'E3+G3')}${tupf('Bb3+D4')}${tupf('Bb3+D4', 'G3+C#4')}${tupf('G3+D4')}';
  pizz.spiele('$pa r:1 G3+C#4:.5@.5 r:2.5 |', v: 0.5);
  pizz.spiele('$pa r:1 F3+A3:.5@.4 r:2.5 |', takt: 9, v: 0.5);
  pizz.spiele('${tupf('D4+F4')}${tupf('D4+F4', 'Db4+F4')}${tupf('Bb3+G4')}${tupf('Bb3+Eb4', 'A3+Eb4')}${tupf('G3+D4')}${tupf('Ab3+D4', 'Bb3+D4')} r:.5 C#4:.25 E4:.25 G4:.5 r:.5 C#4:.25 E4:.25 G4:.5 r:1 | r:4 |', takt: 17, v: 0.5);
  pizz.spiele('${tupf('F3+A3')}${tupf('F3+B3', 'G3+C#4')}${tupf('F3+A3')}${tupf('D3+F3', 'E3+G3')}${tupf('Bb3+D4')}${tupf('Bb3+D4', 'G3+C#4')} r:4 | r:1 F3+A3:.5@.4 r:2.5 |', takt: 25, v: 0.46);

  final kl = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.32, lage: 0.22, locker: 0.012);
  kl.spiele('r:4 | r:2 D4:.25 F4:.25 C#5:1 r:.5 | A4:.5 r:3.5 | r:4 | r:2.5 G4:.25 Bb4:.25 F#5:.75 r:.25 | D5:.5 C#5:.5 r:3 | r:1 E4:.5 G4:.5 Bb4:.5 r:1.5 | A4:1.5 r:2.5 |', takt: 1, v: 0.5);
  kl.spiele('r:4 | r:2 D4:.25 F4:.25 C#5:1 r:.5 | A4:.5 r:.5 F4:.5 r:2.5 | r:4 | r:2.5 G4:.25 Bb4:.25 F#5:.75 r:.25 | E5:.5 D5:.5 Bb4:.5 r:2.5 | F4:.5 E4:.5 D4:1.5 r:1.5 | r:4 |', takt: 9, v: 0.52);
  kl.spiele('F4:.5 Bb4:.5 D5:1.5 r:1.5 | r:2 Db5:.5 C5:.5 Bb4:1 | G4:.5 Bb4:.5 Eb5:1.5 r:1.5 | r:2 Gb5:.5 F5:.5 Eb5:1 | D5:.5 E5:.5 Bb4:1 r:2 | r:1 D5:.5 E5:.5 Ab5:1 r:1 | G5:.5 r:.5 E5:.5 r:.5 C#5:.5 r:.5 Bb4:.5 r:.5 | A4:1.5 r:2.5 |', takt: 17, v: 0.54);
  kl.spiele('r:4 | r:2 D4:.25 F4:.25 C#5:1 r:.5 | A4:.5 r:3.5 | r:4 | r:2.5 G4:.25 Bb4:.25 F#5:.75 r:.25 | D5:.5 C#5:.5 r:3 | D4:1.5 r:2.5 | r:4 |', takt: 25, v: 0.48);

  final cel = p.stimme('celesta', klang: celesta, pegel: -29, hall: 0.4, lage: 0.4, locker: 0.004);
  cel.spiele('r:3 A5:.5 C#6:.5 | r:4 | r:4 | r:3.5 E6:.5 | r:4 | r:4 | r:2 D6:.5 Bb5:.5 r:1 | r:4 |', takt: 5, v: 0.4);
  cel.spiele('r:4 | r:3 F5:.5 D6:.5 | r:4 | r:3 Bb5:.5 G5:.5 | r:4 | r:4 | r:4 | r:2 C#6:.5 E6:.5 G6:1 |', takt: 17, v: 0.42);
  cel.spiele('r:4 | r:3.5 A5:.5 |', takt: 31, v: 0.36);

  p.stimme('besen', klang: besenTipp, pegel: -35, hall: 0.1, lage: -0.1).muster('..3...4...3..24.', anzahl: 32);
  p.stimme('rand', klang: randschlag, pegel: -36, hall: 0.3, lage: 0.3).muster('............5...', anzahl: 32, takteJeMuster: 2);

  // --- Entdeckt? ---
  final lauf = p.stimme('lauf', klang: staccato, pegel: -22.5, hall: 0.16, lage: -0.2, locker: 0.004, stamm: 'spannung');
  String renn(String t, String h) => List.filled(2, '$t:.5@.8 $t:.25@.4 $t:.25@.5 $h:.5@.7 $t:.5@.45').join(' ');
  String zeile(List<(String, String)> x) => '${x.map((e) => renn(e.$1, e.$2)).join(' | ')} |';
  const an = [('D3', 'F3'), ('D3', 'Ab3'), ('D3', 'F3'), ('Bb2', 'E3'), ('G2', 'Bb2'), ('G2', 'C#3'), ('E3', 'Bb3'), ('A2', 'C#3')];
  const mi = [('Bb2', 'D3'), ('Bb2', 'Db3'), ('Eb3', 'G3'), ('Eb3', 'Gb3'), ('E3', 'Ab3'), ('E3', 'Bb3'), ('A2', 'Eb3'), ('A2', 'C#3')];
  lauf.spiele('${zeile(an)} ${zeile(an)} ${zeile(mi)} ${zeile(an)}', v: 0.62);
  final zitter = p.stimme('zitter', klang: zitterstreicher, pegel: -25, hall: 0.35, lage: 0.15, stamm: 'spannung');
  const za = 'D4+F4+A4:4 | D4+F4+B4:4 | D4+F4+C5:4 | D4+E4+Bb4:4 | D4+G4+Bb4:4 | C#4+G4+Bb4:4 | D4+G4+Bb4:4 | C#4+E4+A4:4 |';
  zitter.spiele('$za $za D4+F4+Bb4:4 | Db4+F4+Bb4:4 | Eb4+G4+Bb4:4 | Eb4+Gb4+A4:4 | D4+E4+Ab4:4 | D4+E4+Bb4:4 | C#4+Eb4+A4:4 | C#4+G4+Bb4:4 | $za', v: 0.55);
  final hieb = p.stimme('hieb', klang: blech, pegel: -26, hall: 0.25, lage: 0.2, stamm: 'spannung');
  const hieb1 = 'r:4 | r:2.5 F4+Ab4+C#5:.5 r:1 | r:4 | r:1.5 E4+Bb4:.5 r:2 | r:4 | r:2.5 G4+Bb4+C#5:.5 r:1 | r:4 | A3+C#4+G4:.5 r:3.5 |';
  hieb.spiele('$hieb1 $hieb1 $hieb1 $hieb1', v: 0.75);
  p.stimme('trommel', klang: trommelDum, pegel: -25, hall: 0.14, stamm: 'spannung', locker: 0).muster('8..5..7.8..5.7.5', anzahl: 32);
  p.stimme('hihat', klang: hihat, pegel: -33, hall: 0.06, lage: 0.25, stamm: 'spannung', locker: 0).muster('4.6.4.6.4.6.4.65', anzahl: 32);
  p.stimme('pauke', klang: pauke, pegel: -28, hall: 0.25, stamm: 'spannung').muster('8.......', anzahl: 32, takteJeMuster: 2, ton: 'D2');
  return p;
}

/// Durch das alte Haus: ein Walzer, der sich nicht traut. Cembalo und Spieluhr
/// setzen Fuß vor Fuß, ein Cello hält den Atem an.
Partitur schleichenHaus() {
  final p = Partitur(tempo: 108, zaehler: 3, takte: 48, raum: Raum.saal, samen: 702);

  final cem = p.stimme('cembalo', klang: cembalo, pegel: -25.5, hall: 0.3, lage: -0.2, locker: 0.004);
  const a = 'D3:.5 r:.5 A3:.5@.4 r:.5 F4:.5@.5 r:.5 | r:3 | C#3:.5 r:.5 A3:.5@.4 r:.5 E4:.5@.5 r:.5 | r:3 | C3:.5 r:.5 A3:.5@.4 r:.5 F#4:.5@.5 r:.5 | r:3 | Bb2:.5 r:.5 G3:.5@.4 r:.5 D4:.5@.5 r:.5 | A2:.5 r:.5 G3:.5@.4 r:.5 C#4:.5@.5 r:.5 | ';
  const b = 'G2:.5 r:.5 D3:.5@.4 r:.5 Bb3:.5@.5 r:.5 | r:3 | F2:.5 r:.5 D3:.5@.4 r:.5 Ab3:.5@.5 r:.5 | r:3 | E2:.5 r:.5 D3:.5@.4 r:.5 Bb3:.5@.5 r:.5 | r:3 | A2:.5 r:.5 E3:.5@.4 r:.5 C#4:.5@.5 r:.5 | r:3 | ';
  cem.spiele('$a$a$b$b$a D3:.5 r:.5 A3:.5@.4 r:1.5 | r:3 | C#3:.5 r:.5 A3:.5@.4 r:1.5 | r:3 | D3:.5 r:.5 A3:.5@.4 r:.5 F4:.5@.4 r:.5 | r:3 | r:3 | r:3 |', v: 0.55);

  final uhr = p.stimme('spieluhr', klang: spieluhr, pegel: -27, hall: 0.42, lage: 0.3, locker: 0.004);
  uhr.spiele('r:3 | D5:.5 F5:.5 C#6:1 A5:1 | r:3 | r:1 E5:.5 G5:.5 C#6:1 | r:3 | A5:.5 F#5:.5 D5:1 r:1 | r:3 | r:3 |', takt: 1, v: 0.45);
  uhr.spiele('r:3 | D5:.5 F5:.5 C#6:1 A5:1 | r:3 | r:1 E5:.5 G5:.5 Bb5:1 | r:3 | C6:.5 A5:.5 F#5:1 r:1 | G5:.5 F5:.5 D5:1 r:1 | E5:1 C#5:1 r:1 |', takt: 9, v: 0.47);
  uhr.spiele('r:3 | G5:.5 Bb5:.5 F#6:1 D6:1 | r:3 | F5:.5 Ab5:.5 D6:1 B5:1 | r:3 | E5:.5 G5:.5 D6:1 Bb5:1 | r:3 | A5:.5 G5:.5 E5:1 C#5:1 |', takt: 25, v: 0.46);
  uhr.spiele('r:3 | D5:.5 F5:.5 C#6:1 A5:1 | r:3 | r:3 | r:3 | A5:.5 F#5:.5 D5:1 r:1 | r:3 | r:3 |', takt: 33, v: 0.42);
  uhr.spiele('r:3 | r:3 | D5:.5 r:2.5 |', takt: 46, v: 0.36);

  final cello = p.stimme('cello', linie: LinienArt.cello, pegel: -25, hall: 0.35, lage: 0.05, locker: 0.02);
  cello.spiele('Bb3:2 A3:1 | G3:3 | Ab3:2 G3:1 | F3:3 | G3:2 F3:1 | E3:2 Bb3:1 | A3:3 | r:3 |', takt: 17, v: 0.45);
  cello.spiele('D4:2 C#4:1 | Bb3:3 | B3:2 Ab3:1 | F3:3 | Bb3:2 A3:1 | G3:2 E3:1 | A3:3 | C#4:2 r:1 |', takt: 25, v: 0.5);

  final bass = p.stimme('bass', klang: pizzicato, pegel: -25, hall: 0.2, lage: -0.05);
  bass.spiele('D2:1@.6 r:2 | r:2 A1:1@.4 | C#2:1@.6 r:2 | r:3 | C2:1@.6 r:2 | r:2 D2:1@.4 | Bb1:1@.6 r:2 | A1:1@.6 r:2 | ' * 2, v: 0.6);
  bass.spiele('G1:1@.6 r:2 | r:3 | F1:1@.6 r:2 | r:3 | E1:1@.6 r:2 | r:3 | A1:1@.6 r:2 | r:3 | ' * 2, takt: 17, v: 0.6);
  bass.spiele('D2:1@.6 r:2 | r:2 A1:1@.4 | C#2:1@.6 r:2 | r:3 | C2:1@.6 r:2 | r:2 D2:1@.4 | Bb1:1@.6 r:2 | A1:1@.6 r:2 | D2:1 r:2 | r:3 | C#2:1 r:2 | r:3 | D2:1 r:2 | r:3 | r:3 | r:3 |', takt: 33, v: 0.6);
  p.stimme('uhrwerk', klang: uhrtick, pegel: -34, hall: 0.3, lage: 0.35, locker: 0).muster('5.4.4.', anzahl: 48);

  // --- Entdeckt? ---
  final jagd = p.stimme('jagd', klang: cembalo, pegel: -23.5, hall: 0.2, lage: -0.15, locker: 0.003, stamm: 'spannung');
  const ja = 'D3+A3+D4+F4 D3+A3+D4+F4 C#3+A3+C#4+E4 C#3+A3+C#4+G4 C3+A3+D4+F#4 C3+A3+D4+F#4 Bb2+G3+D4+G4 A2+G3+C#4+E4';
  const jb = 'G2+D3+Bb3+D4 G2+D3+Bb3+F#4 F2+D3+Ab3+D4 F2+D3+Ab3+B3 E2+D3+G3+Bb3 E2+D3+G3+Bb3 A2+E3+G3+C#4 A2+E3+Bb3+C#4';
  jagd.zerlege('$ja $ja $jb $jb $ja $ja', '012321', v: 0.6);
  final stoss = p.stimme('stoss', klang: staccato, pegel: -23, hall: 0.18, lage: 0.15, locker: 0.004, stamm: 'spannung');
  for (final (takt, toene) in const [
    (1, ['D3', 'D3', 'C#3', 'C#3', 'C3', 'C3', 'Bb2', 'A2']),
    (9, ['D3', 'D3', 'C#3', 'C#3', 'C3', 'C3', 'Bb2', 'A2']),
    (17, ['G2', 'G2', 'F2', 'F2', 'E2', 'E2', 'A2', 'A2']),
    (25, ['G2', 'G2', 'F2', 'F2', 'E2', 'E2', 'A2', 'A2']),
    (33, ['D3', 'D3', 'C#3', 'C#3', 'C3', 'C3', 'Bb2', 'A2']),
    (41, ['D3', 'D3', 'C#3', 'C#3', 'C3', 'C3', 'Bb2', 'A2']),
  ]) {
    stoss.spiele(toene.map((t) => '$t:.5@.85 $t:.5@.4 $t:.5@.5 $t:.5@.65 $t:.5@.4 $t:.5@.55 |').join(' '), takt: takt, v: 0.65);
  }
  final zitter = p.stimme('zitter', klang: zitterstreicher, pegel: -25.5, hall: 0.4, lage: 0.2, stamm: 'spannung');
  const zc = 'D4+F4:3 | F4+Ab4:3 | E4+G4:3 | G4+Bb4:3 | F#4+A4:3 | A4+C5:3 | G4+Bb4+D5:3 | G4+A4+C#5:3 | ', zd = 'Bb4+D5:3 | Bb4+D5+F#5:3 | Ab4+D5:3 | Ab4+B4+D5:3 | G4+Bb4+D5:3 | G4+Bb4+E5:3 | G4+A4+C#5:3 | G4+Bb4+C#5:3 | ';
  zitter.spiele('$zc$zc$zd$zd$zc$zc', v: 0.55);
  final herz = p.stimme('pauke', klang: pauke, pegel: -26, hall: 0.25, stamm: 'spannung', locker: 0);
  herz.muster('8..6.5', anzahl: 48, ton: 'D2');
  p.stimme('orgel', klang: orgel, pegel: -29, hall: 0.35, stamm: 'spannung').spiele('D2+D3:6 | C#2+C#3:6 | C2+C3:6 | Bb1+Bb2:3 A1+A2:3 | ' * 2, v: 0.5);
  p.stimme('orgel2', klang: orgel, pegel: -29, hall: 0.35, stamm: 'spannung').spiele('G1+G2:6 | F1+F2:6 | E1+E2:6 | A1+A2:6 | ' * 2, takt: 17, v: 0.5);
  p.stimme('orgel3', klang: orgel, pegel: -29, hall: 0.35, stamm: 'spannung').spiele('D2+D3:6 | C#2+C#3:6 | C2+C3:6 | Bb1+Bb2:3 A1+A2:3 | ' * 2, takt: 33, v: 0.5);
  return p;
}

/// Warmer Stein: Rahmentrommel mit den Fingerspitzen, eine Oud, die flüstert,
/// darüber eine Altflöte. Zwei Halbtöne neben dem Grundton reichen für Gefahr.
Partitur schleichenSand() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 32, raum: Raum.saal, samen: 703);

  final trommel = p.stimme('dum', klang: trommelDum, pegel: -27, hall: 0.15, locker: 0.004);
  trommel.muster('6......3..4.....', anzahl: 32);
  p.stimme('tek', klang: trommelTek, pegel: -32, hall: 0.2, lage: 0.2, locker: 0.004).muster('...2..3.....3.2.', anzahl: 32);
  p.stimme('schellen', klang: schellen, pegel: -38, hall: 0.3, lage: 0.35).muster('..............3.', anzahl: 32, takteJeMuster: 2);

  final oud_ = p.stimme('oud', klang: oud, pegel: -23, hall: 0.22, lage: -0.22, locker: 0.006);
  const a = 'D3:.5 r:.5 A2:.5@.4 D3:.5@.5 r:2 | r:1.5 Eb3:.25@.5 F#3:.25@.5 G3:.5 r:1.5 | D3:.5 r:.5 A2:.5@.4 D3:.5@.5 r:2 | r:1 C3:.25@.5 Bb2:.25@.4 A2:.5 r:2 | ';
  const b = 'G2:.5 r:.5 D3:.5@.4 G3:.5@.5 r:2 | r:1.5 A3:.25@.5 Bb3:.25@.5 A3:.5 r:1.5 | Eb3:.5 r:.5 Bb2:.5@.4 Eb3:.5@.5 r:2 | r:1 G3:.25@.5 F#3:.25@.5 Eb3:.5 D3:.5@.6 r:1.5 | ';
  oud_.spiele('$a$a$b$a$b$b$a D3:.5 r:.5 A2:.5@.4 D3:.5@.5 r:2 | r:4 | D3:.5 r:3.5 | r:4 |', v: 0.58);

  final fl = p.stimme('floete', linie: LinienArt.altflote, pegel: -25, hall: 0.42, lage: 0.2, locker: 0.015);
  fl.spiele('A4:1.5 Bb4:.5 A4:1 r:1 | r:4 | F#4:.5 G4:.5 A4:1.5 r:1.5 | r:4 | Bb4:.75 A4:.25 G4:1 F#4:1 r:1 | r:2 Eb4:.5 F#4:.5 D4:1 | r:4 | r:4 |', takt: 5, v: 0.46);
  fl.spiele('D5:1.5 C5:.5 Bb4:1 r:1 | r:2 A4:.5 Bb4:.5 C5:1 | Bb4:1 A4:.5 G4:.5 F#4:1 r:1 | r:4 | Eb5:1 D5:.5 C5:.5 Bb4:1 r:1 | A4:.5 Bb4:.5 A4:.5 G4:.5 F#4:1 r:1 | G4:1 F#4:.5 Eb4:.5 D4:2 | r:4 |', takt: 17, v: 0.5);
  p.stimme('grund', klang: bassStreicher, pegel: -29, hall: 0.25).spiele('D2:8 | D2:8 | D2:8 | D2:8 | G1:8 | Eb2:8 | D2:8 | D2:8 | '
      'G1:8 | Eb2:8 | G1:8 | Eb2:8 | D2:8 | D2:8 | D2:8 | D2:8 |', v: 0.4);
  final harfe_ = p.stimme('harfe', klang: harfe, pegel: -29, hall: 0.4, lage: 0.35);
  harfe_.spiele('r:3 D5:.25 Eb5:.25 F#5:.5 | r:4 | r:4 | r:3 A5:.25 G5:.25 F#5:.5 | r:4 | r:4 | r:2 D5:.5 A5:1.5 | r:4 |', takt: 9, v: 0.4);
  harfe_.spiele('r:4 | r:2 D5:.25 Eb5:.25 F#5:.5 A5:1 | r:4 | r:4 |', takt: 29, v: 0.36);

  // --- Entdeckt? ---
  p.stimme('dum2', klang: trommelDum, pegel: -22.5, hall: 0.12, stamm: 'spannung', locker: 0).muster('8..8..8.8.8...7.', anzahl: 32);
  p.stimme('tek2', klang: trommelTek, pegel: -26, hall: 0.14, lage: 0.25, stamm: 'spannung', locker: 0).muster('.45.45.4.4.545.6', anzahl: 32);
  p.stimme('schellen2', klang: schellen, pegel: -33, hall: 0.2, lage: -0.3, stamm: 'spannung', locker: 0).muster('5.3.5.3.5.3.5.3.', anzahl: 32);
  final lauf = p.stimme('lauf', klang: staccato, pegel: -23.5, hall: 0.18, lage: -0.15, locker: 0.004, stamm: 'spannung');
  String renn(String t, String x, String y) => '$t:.5@.85 $t:.25@.4 $t:.25@.5 $x:.5@.7 $t:.5@.5 $t:.25@.4 $t:.25@.5 $y:.5@.75 $x:.5@.6 $t:.5@.45 | ';
  final d = renn('D3', 'Eb3', 'F#3'), g = renn('G2', 'Bb2', 'D3'), e = renn('Eb3', 'G3', 'F#3');
  lauf.spiele('$d$d$d$d$d$d$d$d$g$g$e$e$d$d$d$d$g$g$e$e$g$g$e$e$d$d$d$d$d$d$d$d', v: 0.62);
  final zitter = p.stimme('zitter', klang: zitterstreicher, pegel: -25.5, hall: 0.4, lage: 0.15, stamm: 'spannung');
  const zd = 'D4+F#4+A4:4 | Eb4+G4+Bb4:4 | D4+F#4+C5:4 | Eb4+G4+A4:4 | ', zg = 'D4+G4+Bb4:4 | D4+A4+C5:4 | Eb4+G4+Bb4:4 | Eb4+F#4+C5:4 | ';
  zitter.spiele('$zd$zd$zg$zd$zg$zg$zd$zd', v: 0.52);
  final ruf = p.stimme('ruf', klang: blech, pegel: -26.5, hall: 0.3, lage: 0.2, stamm: 'spannung');
  ruf.spiele('r:4 | r:2.5 F#4+Bb4:.5 r:1 | r:4 | r:1.5 Eb4+A4:.5 G4+C5:.5 r:1.5 | ' * 8, v: 0.75);
  return p;
}

/// Unter Leuchtröhren: ein Synthesizer tippt leise mit, während irgendwo ein
/// Kühlschrank summt. Wer entdeckt wird, bekommt den ganzen Bass.
Partitur schleichenNeon() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 32, raum: Raum.saal, samen: 704);

  final tupf = p.stimme('tupf', klang: glas, pegel: -26, hall: 0.3, lage: -0.3, locker: 0, nach: (b) => b.tremolo(6.9, 0.15));
  const ta = 'D4+F4+A4+C#5 D4+F4+A4+C#5 Bb3+D4+F4+A4 Bb3+D4+F4+A4 G3+Bb3+D4+F#4 G3+Bb3+D4+F#4 A3+C#4+G4+Bb4 A3+C#4+E4+G4';
  tupf.zerlege('$ta $ta $ta $ta', '0..2.1...3..2...', v: 0.42, halten: 0.6);
  final flaeche_ = p.stimme('flaeche', klang: flaeche, pegel: -29, hall: 0.35, lage: 0.15);
  flaeche_.spiele('D3+A3+E4:8 | Bb2+F3+D4:8 | G2+D3+Bb3:8 | A2+E3+C#4:8 | ' * 4, v: 0.4);
  final bass = p.stimme('bass', klang: synthbass, pegel: -26, hall: 0.05, locker: 0);
  bass.spiele('D2:.5 r:3 A1:.5@.4 | r:4 | Bb1:.5 r:3 F1:.5@.4 | r:4 | G1:.5 r:3 D2:.5@.4 | r:4 | A1:.5 r:3 C#2:.5@.4 | r:4 | ' * 4, v: 0.55);
  final ep = p.stimme('epiano', klang: epiano, pegel: -25, hall: 0.35, lage: 0.25, locker: 0.01, nach: (b) => b.tremolo(4.1, 0.4));
  ep.spiele('r:4 | r:2 D5:.5 F5:.5 C#6:1 | r:4 | A5:.5 F5:.5 D5:1 r:2 | r:4 | r:2 G5:.5 F#5:.5 D5:1 | r:4 | E5:.5 C#5:.5 A4:1 r:2 |', takt: 5, v: 0.46);
  ep.spiele('D5:1.5 E5:.5 F5:2 | r:4 | F5:1.5 E5:.5 D5:2 | r:4 | Bb4:1 D5:.5 F#5:.5 A5:2 | r:4 | G5:.5 E5:.5 C#5:.5 Bb4:.5 A4:2 | r:4 |', takt: 17, v: 0.48);
  ep.spiele('r:4 | r:2 D5:.5 F5:.5 C#6:1 | r:4 | A5:.5 F5:.5 D5:1 r:2 |', takt: 27, v: 0.42);
  p.stimme('klick', klang: randschlag, pegel: -36, hall: 0.35, lage: 0.1, locker: 0).muster('....4.......4..2', anzahl: 32);

  // --- Entdeckt? ---
  final puls = p.stimme('puls', klang: synthbass, pegel: -21.5, hall: 0.05, locker: 0, stamm: 'spannung');
  String sechzehn(String t, String o) => '$t:.25@.9 $t:.25@.5 $o:.25@.6 $t:.25@.5 ' * 4;
  String zwei(String t, String o) => '${sechzehn(t, o)}| ${sechzehn(t, o)}| ';
  puls.spiele('${zwei('D2', 'D3')}${zwei('Bb1', 'Bb2')}${zwei('G1', 'G2')}${zwei('A1', 'A2')}' * 4, v: 0.6);
  p.stimme('bum', klang: grossetrommel, pegel: -23, hall: 0.05, locker: 0, stamm: 'spannung').muster('9...9...9...9...', anzahl: 32);
  p.stimme('klatsch', klang: neontrommel, pegel: -25.5, hall: 0.2, locker: 0, stamm: 'spannung').muster('....8.......8..3', anzahl: 32);
  p.stimme('hihat', klang: hihat, pegel: -31, hall: 0.05, lage: 0.25, locker: 0, stamm: 'spannung').muster('3464346434643466', anzahl: 32);
  final sirene = p.stimme('sirene', klang: zitterstreicher, pegel: -26.5, hall: 0.35, lage: -0.15, stamm: 'spannung');
  sirene.spiele('D4+F4+C#5:4 | D4+F4+A4:4 | D4+F4+Bb4:4 | D4+F4+A4:4 | D4+G4+Bb4:4 | D4+G4+F#5:4 | C#4+G4+Bb4:4 | C#4+G4+A4:4 | ' * 4, v: 0.55);
  return p;
}

// --- Kurze Einsätze beim Schleichen ---

Partitur _ruck(double tempo, int takte, double nachklang, int samen) =>
    Partitur(tempo: tempo, zaehler: 4, takte: takte, raum: Raum.saal, ring: false, nachklang: nachklang, samen: samen);

/// „Halt!“ Jemand hat einen erkannt: Die Streicher fahren hoch, und die Jagd beginnt.
Partitur stichEntdeckt() {
  final p = _ruck(150, 1, 1.7, 490);
  p.stimme('streicher', klang: staccato, pegel: -20, hall: 0.25, lage: -0.15).spiele('D4+G#4+C#5:.25 r:.25 D4+G#4+C#5:.25 r:3.25 |', v: 0.9);
  p.stimme('zitter', klang: zitterstreicher, pegel: -24, hall: 0.35, lage: 0.15).spiele('r:.5 G#4+C#5+D5:3.5 |', v: 0.75);
  p.stimme('blech', klang: blech, pegel: -23.5, hall: 0.3, lage: 0.2).spiele('r:.5 Ab3+D4:1 r:2.5 |', v: 0.85);
  p.stimme('pauke', klang: pauke, pegel: -22, hall: 0.2).spiele('D2:.25 r:.25 D2:1.5 r:2 |', v: 0.9);
  p.stimme('klavier', klang: barklavier, pegel: -22, hall: 0.2).spiele('D2+Ab2:.5 D1+D2:3.5 |', v: 0.85);
  return p;
}

/// Entwischt: Die Schritte laufen aus, die Schultern sinken. Gelöst ist noch nichts.
Partitur stichEntkommen() {
  final p = _ruck(84, 1, 2.4, 491);
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.2, lage: -0.1).spiele('A3:.25 F3:.25 E3:.25 D3:.25 A2:.5 D2:2.5 |', v: 0.6);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.45, lage: 0.25, nach: (b) => b.tremolo(4.4, 0.4)).spiele('r:1.5 F4+A4+E5:2.5 |', v: 0.42);
  p.stimme('besen', klang: besenKreis, pegel: -33, hall: 0.15).muster('5...3...', dauer: 1.5);
  return p;
}

/// Gefasst: Eine Hand liegt auf der Schulter.
Partitur stichGefasst() {
  final p = _ruck(72, 1, 2.8, 492);
  p.stimme('klavier', klang: barklavier, pegel: -20.5, hall: 0.3).spiele('D3+Ab3+B3:.5 D3+G3+Bb3:.5 C#2+G2+C#3+E3:3 |', v: 0.8);
  p.stimme('blech', klang: blech, pegel: -24, hall: 0.35, lage: 0.15).spiele('r:1 C#4+G4:3 |', v: 0.6);
  p.stimme('bass', klang: bassStreicher, pegel: -23.5, hall: 0.25).spiele('D2:.5 D2:.5 C#2:3 |', v: 0.7);
  p.stimme('pauke', klang: pauke, pegel: -23, hall: 0.3).spiele('D2:.5 D2:.5 C#2:3 |', v: 0.8);
  return p;
}

/// „Ein halbes Rezept“: nachts in der Schokoladenfabrik. Das Klavier fängt jeden Satz an und weiß nicht weiter, die Celesta
/// hat die andere Hälfte auf ihrem Zettel. Weit hinten geht der Nachtwächter vorbei und singt, und so lange bewegt sich niemand.
Partitur schleichenSchoko() {
  final p = Partitur(tempo: 98, zaehler: 4, takte: 40, swing: 0.56, raum: Raum.gewoelbe, samen: 705);
  const aa = 'D4+F4+A4 C#4+F4+A4 C4+F4+A4 B3+D4+G4 Bb3+D4+A4 Bb3+D4+G4 A3+D4+E4 A3+C#4+G4';
  const fern = 'D4+F4+Bb4 D4+G4+Bb4 C4+Eb4+G4 C4+F4+A4 D4+G4+Bb4 C4+Eb4+G4 C4+F4+A4 A3+C#4+G4';
  const heim = 'Bb3+D4+F4 Bb3+C4+E4 A3+C4+F4 A3+C#4+G4 A3+D4+F4 Bb3+D4+G4 A3+C#4+G4 A3+D4+F4';

  // Zwei Socken: ein Schritt, noch einer, stehen bleiben, horchen.
  const zehen = 'D2:.5 r:1 F2:.5@.5 A2:.5 r:1.5 | C#2:.5 r:1 F2:.5@.5 A2:.5 r:1.5 | C2:.5 r:1 F2:.5@.5 A2:.5 r:1.5 | B1:.5 r:1 D2:.5@.5 G2:.5 r:1.5 | Bb1:.5 r:1 D2:.5@.5 F2:.5 r:1.5 | G1:.5 r:1 Bb1:.5@.5 E2:.5 r:1.5 | A1:.5 r:1 D2:.5@.5 E2:.5 r:1.5 | A1:.5 r:3.5 |';
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.08, locker: 0.006)
    ..spiele(zehen, v: 0.62)
    ..spiele(zehen, takt: 9, v: 0.64)
    ..spiele('Bb1:3.6@.4 r:.4 | r:4 | C2:3.6@.4 r:.4 | r:4 | G1:3.6@.4 r:.4 | r:4 | F1:3.6@.4 r:.4 | r:4 |', takt: 17, v: 0.4)
    ..spiele(zehen, takt: 25, v: 0.64)
    ..spiele('Bb1:.5 r:1 D2:.5@.5 F2:.5 r:1.5 | C2:.5 r:1 E2:.5@.5 G2:.5 r:1.5 | F2:.5 r:1 A2:.5@.5 C2:.5 r:1.5 | A1:.5 r:1 C#2:.5@.5 E2:.5 r:1.5 | D2:.5 r:1 F2:.5@.5 A2:.5 r:1.5 | G1:.5 r:1 Bb1:.5@.5 E2:.5 r:1.5 | A1:.5 r:1.5 A1:.5@.5 r:1.5 | D2:.5 r:3.5 |', takt: 33, v: 0.62);
  p.stimme('zupfer', klang: pizzicato, pegel: -26, hall: 0.24, lage: -0.3, locker: 0.006)
    ..begleite(aa, const ['1:.4@.4 3:.4@.34', '1:.4@.4 3.5:.3@.3'], um: -12, v: 0.44)
    ..begleite(aa, const ['1:.4@.4 3:.4@.34', '1:.4@.4 2.5:.3@.3 3:.4@.34'], takt: 9, um: -12, v: 0.46)
    ..begleite(aa, const ['1:.4@.4 3:.4@.34', '1:.4@.4 3.5:.3@.3'], takt: 25, um: -12, v: 0.46)
    ..begleite(heim, const ['1:.4@.4 3:.4@.34'], takt: 33, um: -12, v: 0.44);

  // Die erste Hälfte.
  const halb = 'r:1 A4:.4 r:.1 D5:.4 r:.1 F5:.8 r:.2 E5:.4 r:.1 D5:.4 r:.1 | C#5:.9 r:3.1 | r:1 A4:.4 r:.1 C5:.4 r:.1 F5:.8 r:.2 G5:.4 r:.1 A5:.4 r:.1 | G5:.9 r:3.1 | r:1 D5:.4 r:.1 F5:.4 r:.1 A5:.8 r:.2 G5:.4 r:.1 F5:.4 r:.1 | E5:.9 r:3.1 | r:1 E5:.4 r:.1 G5:.4 r:.1 A5:.8 r:.2 G5:.4 r:.1 E5:.4 r:.1 | C#5:.4 r:.1 E5:.4 r:3.1 |';
  p.stimme('klavier', klang: filzklavier, pegel: -20.5, hall: 0.26, lage: -0.12, locker: 0.012)
    ..spiele(halb, v: 0.5)
    ..spiele(halb, takt: 9, v: 0.54)
    ..spiele('r:1 D5:.4 r:.1 F5:.4 r:.1 Bb5:.8 r:.2 A5:.4 r:.1 G5:.4 r:.1 | E5:.9 r:3.1 | r:1 C5:.4 r:.1 F5:.4 r:.1 A5:.8 r:.2 G5:.4 r:.1 F5:.4 r:.1 | C#5:.9 r:3.1 | D5:.9 r:.1 F5:.9 r:.1 A5:1.8 r:.2 | Bb5:.9 r:.1 G5:.9 r:.1 D5:1.8 r:.2 | C#5:.9 r:.1 E5:.9 r:.1 G5:.9 r:1.1 | F5:.5 r:3.5 |', takt: 33, v: 0.5);
  // Die zweite. Beim ersten Mal fehlt ihr der Schluss.
  const rest = 'r:4 | r:2 A5:.5 F5:.5 E5:.9 r:.1 | r:4 | r:2 D6:.5 B5:.5 G5:.9 r:.1 | r:4 | r:2 Bb5:.5 G5:.5 D5:.9 r:.1 | r:4 | ';
  p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.42, lage: 0.35, locker: 0.006)
    ..spiele('$rest r:4 |', v: 0.42)
    ..spiele('$rest r:2 E6:.5 C#6:.5 A5:.9 r:.1 |', takt: 9, v: 0.46)
    ..spiele('r:4 | r:3 D6:.4 r:.6 | r:4 | r:3 C6:.4 r:.6 | r:4 | r:3 Eb6:.4 r:.6 | r:4 | r:3 A5:.5 C#6:.5 |', takt: 17, v: 0.3)
    ..spiele('$rest r:2 E6:.5 C#6:.5 A5:.9 r:.1 |', takt: 25, v: 0.46)
    ..spiele('r:4 | r:2 G5:.5 C6:.5 E6:.9 r:.1 | r:4 | r:2 E6:.5 G5:.5 A5:.9 r:.1 | F5:.9 r:.1 A5:.9 r:.1 D6:1.8 r:.2 | D6:.9 r:.1 Bb5:.9 r:.1 G5:1.8 r:.2 | E5:.9 r:.1 G5:.9 r:.1 C#6:.9 r:1.1 | A5+D6:.9 r:3.1 |', takt: 33, v: 0.44);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -25, hall: 0.32, lage: 0.2, locker: 0.012).spiele('r:2 A4:.4 r:.1 G4:.4 r:.1 F4:.8 r:.2 | r:4 | r:2 A4:.4 r:.1 G4:.4 r:.1 F4:.8 r:.2 | r:4 | r:2 F4:.4 r:.1 A4:.4 r:.1 D5:.8 r:.2 | r:4 | r:2 D5:.4 r:.1 C5:.4 r:.1 A4:.8 r:.2 | r:4 |', takt: 25, v: 0.4);

  // Er singt immer auf der Runde. Man hört ihn durch drei Türen.
  p.stimme('summen', linie: LinienArt.summen, pegel: -25.5, hall: 0.75, lage: 0.45, locker: 0.02).spiele('D4:1 F4:1 Bb4:1.8 r:.2 | G4:1 F4:1 D4:1.7 r:.3 | Eb4:1 G4:1 C5:1.8 r:.2 | A4:1 G4:1 F4:1.7 r:.3 | Bb4:1 A4:.5 G4:.5 D4:1.8 r:.2 | Eb4:1 D4:1 C4:1.7 r:.3 | F4:1 G4:1 A4:1 C5:.9 r:.1 | A4:2 r:2 |', takt: 17, v: 0.5);
  p.stimme('atem', klang: gedaempfteStreicher, pegel: -30, hall: 0.5, lage: 0.05, locker: 0.02).begleite(fern, const ['0:3.8'], takt: 17, um: -12, v: 0.34);
  p.stimme('filz', klang: besenTipp, pegel: -35, hall: 0.1, lage: -0.1, locker: 0.012)
    ..muster('5..34...', anzahl: 16)
    ..muster('5..34...', takt: 25, anzahl: 15);
  // Der Kessel ist noch warm und tropft.
  p.stimme('tropfen', klang: xylophon, pegel: -35, hall: 0.4, lage: 0.55, locker: 0.02)
    ..spiele('r:14.5 D6:.25 r:1.25 | r:15 A5:.25 r:.75 |', v: 0.4)
    ..spiele('r:14.5 D6:.25 r:1.25 | r:15 A5:.25 r:.75 |', takt: 25, v: 0.4);

  // --- Entdeckt? Dann zählt nur noch, wer die leiseren Socken hat. ---
  const toene = [
    [('D3', 'F3'), ('C#3', 'F3'), ('C3', 'F3'), ('B2', 'D3'), ('Bb2', 'D3'), ('G2', 'Bb2'), ('A2', 'D3'), ('A2', 'C#3')],
    [('Bb2', 'D3'), ('G2', 'Bb2'), ('C3', 'Eb3'), ('F2', 'A2'), ('G2', 'Bb2'), ('C3', 'Eb3'), ('F2', 'A2'), ('A2', 'C#3')],
    [('Bb2', 'D3'), ('C3', 'E3'), ('F2', 'A2'), ('A2', 'C#3'), ('D3', 'F3'), ('G2', 'Bb2'), ('A2', 'C#3'), ('D3', 'F3')],
  ];
  const folge = [0, 0, 1, 0, 2];
  String renn((String, String) x) => '${x.$1}:.5@.8 ${x.$1}:.25@.42 ${x.$1}:.25@.5 ${x.$2}:.5@.7 ${x.$1}:.5@.45 ${x.$1}:.5@.75 ${x.$1}:.25@.42 ${x.$1}:.25@.5 ${x.$2}:.25@.7 ${x.$2}:.25@.5 ${x.$1}:.5@.45 |';
  final lauf = p.stimme('lauf', klang: staccato, pegel: -22.5, hall: 0.16, lage: -0.2, locker: 0.004, stamm: 'spannung');
  final loeffel = p.stimme('loeffel', klang: xylophon, pegel: -27.5, hall: 0.2, lage: 0.3, locker: 0.004, stamm: 'spannung');
  final zitter = p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.35, lage: 0.12, stamm: 'spannung');
  final tuba = p.stimme('fagott', linie: LinienArt.fagott, pegel: -23.5, hall: 0.16, lage: 0.05, locker: 0.006, stamm: 'spannung');
  final kessel = p.stimme('kessel', klang: heizrohr, pegel: -30, hall: 0.3, lage: 0.4, stamm: 'spannung', locker: 0);
  for (final (k, teil) in folge.indexed) {
    final takt = 1 + 8 * k, akk = const [aa, fern, heim][teil];
    lauf.spiele(toene[teil].map(renn).join(' '), takt: takt, v: 0.62);
    loeffel.zerlege(akk, '0.12.1200.12.210', takt: takt, um: 12, v: 0.46);
    zitter.begleite(akk, const ['0:3.9'], takt: takt, v: 0.5);
    kessel.spiele(toene[teil].map((x) => 'r:1 ${x.$1}:.5@.6 r:1.5 ${x.$1}:.5@.7 r:.25 ${x.$1}:.25@.4 |').join(' '), takt: takt, v: 0.6);
    tuba.spiele(toene[teil].map((x) => '${x.$1}:.4@.8 r:.6 ${x.$2}:.4@.6 r:.6 ${x.$1}:.4@.8 r:.6 ${x.$2}:.4@.6 r:.1 ${x.$2}:.4@.5 r:.1 |').join(' '), takt: takt, um: -12, v: 0.6);
  }
  p.stimme('trommel', klang: trommelDum, pegel: -25, hall: 0.14, stamm: 'spannung', locker: 0).muster('8..5..7.8..5.7.5', anzahl: 40);
  p.stimme('besen', klang: hihat, pegel: -34, hall: 0.06, lage: 0.25, stamm: 'spannung', locker: 0).muster('4.6.4.6.4.6.4.65', anzahl: 40);
  return p;
}

/// Draußen, ungesehen: Das Motiv auf Zehenspitzen, und am Ende ein Zwinkern in Dur.
Partitur stichHinaus() {
  final p = _ruck(112, 2, 2.6, 493);
  p.stimme('pizz', klang: pizzicato, pegel: -20.5, hall: 0.22, lage: -0.15).spiele('D3:.5 F3:.5 C#4:.5 A3:.5 D3:.5 E3:.5 F#3:.5 A3:.5 | D3+A3+F#4:.5 r:3.5 |', v: 0.7);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08).spiele('D2:1 A1:1 D2:1 C#2:1 | D2:4 |', v: 0.7);
  p.stimme('vibraphon', klang: vibraphon, pegel: -24, hall: 0.4, lage: 0.3).spiele('r:4 | r:.5 F#5+C#6:.5 E5+A5:3 |', v: 0.5);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.12, lage: 0.15).muster('5.7.5.75', anzahl: 1);
  p.stimme('schere', klang: schere, pegel: -33, hall: 0.3, lage: 0.2, locker: 0).spiele('r:4 | r:2 A4:2 |', v: 0.7);
  return p;
}
