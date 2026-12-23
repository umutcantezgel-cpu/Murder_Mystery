import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Ravensmoor: „Die Standuhr“ in h-Moll. Die Uhr schlägt jede Sekunde, darüber
/// Filzklavier und Cello.
Partitur ravensmoor() {
  final p = Partitur(tempo: 60, zaehler: 4, takte: 24, raum: Raum.saal, samen: 41, glanz: 3);

  final uhr = p.stimme('uhr', klang: uhrtick, pegel: -38, hall: 0.3, lage: 0.45, locker: 0, streuung: 0.03);
  uhr.muster('6.5.', anzahl: 24, ton: 'A4');
  uhr.muster('.5.4', anzahl: 24, ton: 'E4');

  final li = p.stimme('klavier', klang: pedalklavier, pegel: -25, hall: 0.26, lage: -0.12, locker: 0.014);
  void figur(int takt, List<String> takte, double v) {
    for (var i = 0; i < takte.length; i++) {
      final t = takte[i].split(' ');
      li.spiele('${[for (var k = 0; k < t.length; k++) '${t[k]}:.5@${(v + (k == 0 ? 0.12 : k == 4 ? 0.04 : 0) - 0.01 * (k % 2)).toStringAsFixed(2)}'].join(' ')} |', takt: takt + i, laenge: 1.6);
    }
  }

  const hm = 'B1 F#2 B2 C#3 D3 F#3 D3 C#3', hmA = 'A1 F#2 B2 C#3 D3 F#3 D3 B2', gm = 'G1 D2 B2 D3 F#3 D3 B2 D2', fis = 'F#1 C#2 A#2 E3 G3 E3 A#2 C#2';
  figur(1, [hm, hmA, gm, fis, 'E2 B2 D3 G3 F#3 D3 B2 G2', 'D2 F#2 B2 D3 F#3 D3 B2 F#2', 'C#2 G2 B2 E3 G3 E3 B2 G2', 'F#1 C#2 A#2 C#3 E3 C#3 A#2 C#2'], 0.4);
  figur(9, [hm, hmA, gm, 'E2 B2 C#3 G3 E3 C#3 B2 G2', 'F#1 D2 F#2 B2 D3 B2 F#2 D2', 'F#1 C#2 B2 E3 F#1 C#2 A#2 E3', hm, 'B1 F#2 A#2 C#3 D3 F#3 D3 A#2'], 0.42);
  figur(17, [gm, 'A1 E2 C#3 E3 A3 E3 C#3 E2', 'F#1 D2 A2 D3 F#3 D3 A2 D2', hm, 'E2 B2 D3 G3 B3 G3 D3 B2', 'C#2 G2 B2 E3 G3 E3 B2 G2', 'F#1 C#2 B2 E3 F#3 E3 B2 C#2', fis], 0.46);

  final re = p.stimme('melodie', klang: pedalklavier, pegel: -23, hall: 0.3, lage: 0.12, locker: 0.02);
  re.spiele(
      'r:2 B4:.5 D5:.5 A#5:1@.62 | F#5:3 r:1 | r:1 B4:.5 D5:.5 F#5:1 E5:.5 D5:.5 | C#5:1.5 D5:.5 A#4:2 | '
      'r:1 G4:.5 B4:.5 F#5:1.5 E5:.5 | D5:2 B4:1 F#4:1 | G4:1 B4:1 E5:1 D5:1 | C#5:3 r:1 |',
      v: 0.52);
  re.spiele('r:2 F#5:.5 B5:.5 C#6:1 | r:4 | r:2.5 D6:.5 B5:1 | r:4 | r:3 F#5:1 | r:4 | r:2 B4:.5 D5:.5 A#5:1 | r:1 F#5:.5 A#5:.5 C#6:2 |', takt: 9, v: 0.4);
  re.spiele(
      'D5:1.5 B4:.5 F#5:2@.62 | E5:1.5 C#5:.5 A4:2 | F#5:1.5@.6 E5:.5 D5:1 A4:1 | B4:3 r:1 | '
      'r:1 G4:.5 B4:.5 E5:1 G5:1@.66 | G5:1 E5:1 B4:1 C#5:1 | B4:2 C#5:2 | A#4:1 G4:1 E4:1 C#4:1 |',
      takt: 17,
      v: 0.55);

  final cel = p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.34, lage: 0.2, locker: 0.025);
  cel.spiele('B3:1 D4:1 A#4:2@.7 | F#4:2.7 r:.3 E4:.5 F#4:.5 | G4:1.5 F#4:.5 D4:2 | E4:1.5 D4:.5 C#4:1.7 r:.3 | D4:1 F#4:1 B4:2@.75 | B4:2 A#4:1.8 r:.2 | B4:3@.5 r:1 | r:4 |', takt: 9, v: 0.58);

  final str = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.35);
  str.begleite('r r r r G3+B3+F#4 F#3+B3+D4 G3+B3+E4 F#3+A#3+C#4', ['0:4'], v: 0.42);
  str.begleite('F#3+B3+D4 F#3+B3+C#4 D3+G3+B3 E3+G3+C#4 D3+F#3+B3 E3+F#3+B3/E3+F#3+A#3 D3+F#3+B3 D3+F#3+A#3', ['0:4'], takt: 9, v: 0.42);
  str.begleite('B3+D4+G4 A3+C#4+E4 A3+D4+F#4 F#3+B3+D4 G3+B3+E4 G3+B3+E4 F#3+B3+E4 G3+A#3+E4', ['0:4'], takt: 17, v: 0.5);

  final zit = p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -25, hall: 0.3, lage: -0.15);
  zit.begleite('F#4+B4 F#4+B4 F#4+G4 G4+A#4 G4+B4 F#4+B4 G4+B4 F#4+A#4', ['0:4'], v: 0.4);
  zit.begleite('D4+F#4 D4+F#4 D4+B4 E4+G4 D4+F#4 E4+F#4 D4+F#4 D4+A#4', ['0:4'], takt: 9, v: 0.46);
  zit.begleite('G4+B4 A4+C#5 A4+D5 B4+D5 B4+E5 B4+G5 B4+E5 A#4+G5', ['0:4'], takt: 17, v: 0.58);
  final tie = p.stimme('schatten', klang: bassStreicher, stamm: 'spannung', pegel: -26, hall: 0.25);
  tie.spiele('B1:4 | A1:4 | G1:4 | F#1:4 | E2:4 | D2:4 | C#2:4 | F#1:4 |', v: 0.5);
  tie.spiele('B1:4 | A1:4 | G1:4 | E2:4 | F#1:4 | F#1:4 | B1:4 | A#1:4 |', takt: 9, v: 0.55);
  tie.spiele('G1:4 | A1:4 | F#1:4 | B1:4 | E2:4 | C#2:4 | F#1:4 | F#1:4 |', takt: 17, v: 0.6);
  final her = p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -28, hall: 0.12);
  her.muster('6...', anzahl: 8);
  her.muster('6.5.', takt: 9, anzahl: 8);
  her.muster('7.7.', takt: 17, anzahl: 8);
  final uh2 = p.stimme('uhr2', klang: uhrtick, stamm: 'spannung', pegel: -36, hall: 0.35, lage: -0.4, locker: 0, streuung: 0.02);
  uh2.muster('.4.4.4.4', anzahl: 24, ton: 'C5');
  final sta = p.stimme('puls', klang: staccato, stamm: 'spannung', pegel: -28, hall: 0.25, lage: 0.15);
  sta.zerlege('B2+F#3 B2+F#3 B2+D3 A#2+E3 B2+E3 B2+D3 B2+E3 A#2+E3', '0.0.1.0.0.0.1.10', takt: 9, v: 0.42);
  sta.zerlege('B2+D3 A2+C#3 A2+D3 B2+D3 B2+E3 B2+E3 B2+E3 A#2+E3', '0010001000100101', takt: 17, v: 0.5);
  final glo = p.stimme('glocke', klang: glockeRohr, stamm: 'spannung', pegel: -32, hall: 0.5, lage: 0.3);
  glo.spiele('B3:4 |', v: 0.6);
  glo.spiele('B3:4 |', takt: 9, v: 0.6);
  glo.spiele('G3:4 |', takt: 17, v: 0.7);
  return p;
}
