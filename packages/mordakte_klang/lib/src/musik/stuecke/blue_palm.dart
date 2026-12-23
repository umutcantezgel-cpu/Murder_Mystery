import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Blue Palm Motel: „Zimmer 7“ in fis-Moll. Neonpuls, Flächen, E-Piano und
/// eine tiefe Gitarre mit Tremolo.
Partitur bluePalm() {
  final p = Partitur(tempo: 86, zaehler: 4, takte: 32, swing: 0.53, raum: Raum.saal, samen: 61);

  final bass = p.stimme('bass', klang: synthbass, pegel: -23, hall: 0.03, locker: 0.002, streuung: 0.04);
  String puls(String g, String o) => '$g:.5@.75 $g:.5@.45 $g:.5@.5 $o:.5@.6 $g:.5@.65 $g:.5@.45 $o:.5@.55 $g:.5@.5 |';
  final aTeil = [puls('F#1', 'F#2'), puls('F#1', 'E2'), puls('D2', 'D3'), puls('D2', 'A2'), puls('B1', 'B2'), puls('B1', 'F#2'), puls('C#2', 'C#3'), puls('C#2', 'B2')].join(' ');
  bass.spiele(aTeil, laenge: 0.82);
  bass.spiele(aTeil, takt: 9, laenge: 0.82);
  bass.spiele([puls('D2', 'D3'), puls('E2', 'E3'), puls('C#2', 'C#3'), puls('F#1', 'F#2'), puls('B1', 'B2'), puls('G#1', 'G#2'), puls('C#2', 'C#3'), puls('C#2', 'B2')].join(' '), takt: 17, laenge: 0.82);
  bass.spiele('F#1:3.5 F#1:.5 | E1:3.5 E1:.5 | D2:3.5 D2:.5 | D2:3 C#2:1 | B1:3.5 B1:.5 | B1:3 A1:1 | C#2:3.5 C#2:.5 | C#2:2 B1:1 G#1:1 |', takt: 25, v: 0.6, laenge: 0.9);

  const akkA = 'A3+C#4+G#4 A3+C#4+E4+G#4 A3+C#4+F#4 A3+C#4+E4+F#4 F#3+D4+F#4+C#5 A3+B3+D4+F#4 G#3+B3+C#4+F#4 G#3+B3+D4+F4';
  const akkB = 'A3+C#4+F#4 G#3+B3+E4 G#3+B3+E4 A3+C#4+E4+G#4 A3+B3+D4+F#4 G#3+B3+D4+F#4 F3+B3+C#4+E4 F3+B3+D4+G#4';
  final fla = p.stimme('flaeche', klang: flaeche, pegel: -28, hall: 0.35, nach: (b) => b.chor());
  fla.begleite(akkA, ['0:4'], v: 0.45);
  fla.begleite(akkA, ['0:4'], takt: 9, v: 0.5);
  fla.begleite(akkB, ['0:4'], takt: 17, v: 0.6);
  fla.begleite(akkA, ['0:4'], takt: 25, v: 0.4);

  final ep = p.stimme('epiano', klang: epiano, pegel: -26.5, hall: 0.2, lage: -0.25, locker: 0.01, nach: (b) => b
    ..tremolo(4.8, 0.35)
    ..echo(60 / 86 * 0.75, mix: 0.22, zahl: 3));
  ep.begleite(akkA, ['.5:.4@.45 1.5:1.6@.5', '1.5:.4@.4 2.5:1.2@.48'], um: 0);
  ep.begleite(akkA, ['.5:.4@.45 1.5:1.6@.5', '1.5:.4@.4 2.5:1.2@.48'], takt: 9);
  ep.begleite(akkB, ['.5:.4@.5 1.5:.9@.52 3:.8@.45'], takt: 17);
  ep.spiele('r:4 | r:2 G#5:.5 E5:.5 C#5:1 | r:4 | r:2 A5:.5 F#5:.5 C#5:1 | r:4 | r:2 F#5:.5 D5:.5 A4:1 | r:4 | r:1 F4:.5 B4:.5 D5:.5 E5:.5 G#5:1 |', takt: 25, v: 0.5);

  final git = p.stimme('gitarre', klang: twanggitarre, pegel: -22.5, hall: 0.34, lage: 0.18, locker: 0.014, nach: (b) => b
    ..tremolo(5.7, 0.5, stereo: false)
    ..echo(60 / 86 * 0.5, mix: 0.16, zahl: 3, dumpf: 1900));
  git.spiele(
      'r:1 F#3:1 A3:1 F4:1@.75 | C#4:3 r:1 | r:.5 A3:.5 C#4:.5 D4:.5 F#4:1 E4:1 | C#4:3 r:1 | '
      'r:1 B3:.5 D4:.5 F#4:1 A4:1@.75 | G#4:1 F#4:.5 D4:.5 B3:2 | r:1 F#4:.5 G#4:.5 B4:1 G#4:1 | F4:1 D4:1 B3:2 |',
      v: 0.62);
  git.spiele('r:4 | r:2 E3:.5 G#3:.5 C#4:1 | r:4 | r:2 F#3:.5 A3:.5 C#4:1 | r:4 | r:2 D3:.5 F#3:.5 A3:1 | r:4 | C#3:2 B2:2 |', takt: 9, v: 0.5);
  git.spiele(
      'F#4:1.5@.75 E4:.5 C#4:1 A3:1 | B3:1.5 G#3:.5 E4:2 | G#4:1.5 E4:.5 C#4:1 B3:1 | A3:3 r:1 | '
      'r:.5 B3:.5 D4:.5 F#4:.5 A4:1 F#4:1 | B4:1.5@.8 A4:.5 G#4:1 D4:1 | E4:2 C#4:2 | G#4:1 F4:1 D4:1 B3:1 |',
      takt: 17,
      v: 0.64);
  git.spiele('r:1 F#3:1 A3:1 F4:1@.7 | C#4:4 | r:4 | r:4 | r:1 B2:1 D3:1 A#3:1@.65 | F#3:4 | r:4 | r:4 |', takt: 25, v: 0.55);

  final kick = p.stimme('kick', klang: grossetrommel, pegel: -27, hall: 0.04, locker: 0.001);
  kick.muster('7.....4.6.......', anzahl: 24);
  kick.muster('6...............', takt: 25, anzahl: 8);
  final sn = p.stimme('rand', klang: randschlag, pegel: -33, hall: 0.35, lage: 0.12, locker: 0.002);
  sn.muster('....6.......6...', anzahl: 16);
  sn.muster('............5...', takt: 25, anzahl: 7);
  final nt = p.stimme('trommel', klang: neontrommel, pegel: -31, hall: 0.25, locker: 0.002);
  nt.muster('........7.......', takt: 17, anzahl: 8);
  final hh = p.stimme('hihat', klang: hihat, pegel: -40, hall: 0.05, lage: -0.3, locker: 0.002);
  hh.muster('4253425342534254', anzahl: 24);

  final arp = p.stimme('arpeggio', klang: glas, stamm: 'spannung', pegel: -26, hall: 0.2, lage: 0.2, locker: 0.001, nach: (b) => b.echo(60 / 86 * 0.75, mix: 0.3, zahl: 5));
  const a1 = 'F#4+A4+C#5+G#5 F#4+A4+C#5+E5 F#4+A4+D5+C#5 F#4+A4+C#5+D5 F#4+B4+D5+A5 F#4+A4+B4+D5 F#4+G#4+B4+C#5 F4+G#4+B4+D5';
  const a2 = 'F#4+A4+C#5+D5 E4+G#4+B4+E5 E4+G#4+B4+C#5 F#4+A4+C#5+E5 F#4+A4+B4+D5 F#4+G#4+B4+D5 F4+B4+C#5+E5 F4+G#4+B4+D5';
  arp.zerlege(a1, '0123210301232103', v: 0.36);
  arp.zerlege(a1, '0123210301232103', takt: 9, v: 0.42);
  arp.zerlege(a2, '0312031203120312', takt: 17, v: 0.5);
  arp.zerlege(a1, '0312031203120312', takt: 25, v: 0.46);
  final sb = p.stimme('unterbass', klang: synthbass, stamm: 'spannung', pegel: -25, hall: 0.03, locker: 0.001);
  for (final (t, k) in [(1, 'F#1 F#1 D1 D1 B0 B0 C#1 C#1'), (9, 'F#1 F#1 D1 D1 B0 B0 C#1 C#1'), (17, 'D1 E1 C#1 F#1 B0 G#0 C#1 C#1'), (25, 'F#1 E1 D1 D1 B0 B0 C#1 C#1')]) {
    sb.zerlege(k, '0.000.000.000.00', takt: t, v: 0.5, um: 12, halten: 0.7);
  }
  final zit = p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -27, hall: 0.35);
  zit.begleite('C#5+G#5 C#5+G#5 C#5+F#5 C#5+F#5 F#5+A5 D5+A5 C#5+F#5 D5+F5', ['0:4'], takt: 9, v: 0.42);
  zit.begleite('C#5+F#5 B4+E5 B4+E5 C#5+G#5 D5+A5 D5+B5 E5+B5 D5+F5+B5', ['0:4'], takt: 17, v: 0.55);
  zit.begleite('C#5+G#5 C#5+G#5 C#5+F#5 C#5+F#5 F#5+A5 D5+A5 C#5+F#5 D5+F5', ['0:4'], takt: 25, v: 0.5);
  final her = p.stimme('puls', klang: grossetrommel, stamm: 'spannung', pegel: -27, hall: 0.05, locker: 0.001);
  her.muster('7..5..5.7..5..5.', anzahl: 32);
  final tam = p.stimme('tamtam', klang: tamtam, stamm: 'spannung', pegel: -37, hall: 0.3);
  tam.muster('8...', takt: 17);
  final wir = p.stimme('wirbel', klang: beckenwirbel, stamm: 'spannung', pegel: -37, hall: 0.2);
  wir.spiele('A4:4@.8 |', takt: 16);
  wir.spiele('A4:4@.7 |', takt: 32);
  return p;
}
