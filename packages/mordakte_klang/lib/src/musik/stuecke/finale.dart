import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Anklage: Uhr und Herzschlag, darüber steigt eine Mittelstimme in
/// Halbtönen. d-Moll, kommt nie zur Ruhe.
Partitur anklage() {
  final p = Partitur(tempo: 72, zaehler: 4, takte: 16, raum: Raum.saal, samen: 71, glanz: 5);
  final uhr = p.stimme('uhr', klang: uhrtick, pegel: -34, hall: 0.25, lage: 0.35, locker: 0, streuung: 0.03);
  uhr.muster('7.5.6.5.', anzahl: 16, ton: 'A4');
  uhr.muster('.4.4.4.4', anzahl: 16, ton: 'E4');
  final her = p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.1);
  her.muster('7.6.', anzahl: 12);
  her.muster('8787', takt: 13, anzahl: 4);
  final bas = p.stimme('schatten', klang: bassStreicher, pegel: -27, hall: 0.2);
  bas.spiele('D2:8 | D2:8 | D2:8 | A1:8 | D2:8 | D2:4 | Eb2:4 | E2:4 | D2:4 | C#2:4 | A1:4 |', v: 0.5);
  final zit = p.stimme('zitter', klang: zitterstreicher, pegel: -24.5, hall: 0.3, lage: -0.1);
  zit.begleite('D4+A4 D4+Bb4 D4+B4 D4+C5 D4+C#5 E4+C#5 F4+D5 E4+G4+C#5', ['0:4'], v: 0.42);
  zit.begleite('D4+F4+A4 D4+F4+Bb4 D4+G#4+B4 Eb4+G4+C5 E4+G4+C#5 F4+A4+D5 G4+Bb4+C#5+E5 G4+A4+C#5+G5', ['0:4'], takt: 9, v: 0.55);
  final kl = p.stimme('klavier', klang: pedalklavier, pegel: -23.5, hall: 0.3, lage: 0.1, locker: 0.014);
  kl.spiele('D2+D3:2@.62 r:1 F4:1 | C#5:2.5@.6 r:.5 Bb4:1 | r:4 | r:2 A4:.5@.35 D5:.5@.35 C5:1@.4 | D2+D3:2@.62 r:1 F3:1 | C#4:2@.6 A3:2 | r:4 | A2:1 C#3:1 E3:1 G3:1 |', v: 0.5);
  kl.spiele('D2+D3:2@.68 r:1 F4:1 | C#5:2.5@.64 r:.5 Bb4:1 | r:2 G#4:1 B4:1 | r:2 G4:1 C5:1 | A2:1 E3:1 G3:1 C#4:1 | D3:1 F3:1 A3:1 D4:1 | C#3:1 E3:1 G3:1 Bb3:1 | A2+A3:1 C#3+C#4:1 E3+E4:1 G3+G4:1 |', takt: 9, v: 0.56);
  final sta = p.stimme('puls', klang: staccato, pegel: -27, hall: 0.2, lage: 0.12, locker: 0.004);
  sta.zerlege('D3+A3 D3+Bb3 D3+B3 D3+C4 C#3+A3 D3+A3 C#3+Bb3 C#3+A3', '0010001000100101', takt: 9, v: 0.48);
  final wir = p.stimme('wirbel', klang: beckenwirbel, pegel: -38, hall: 0.2);
  wir.spiele('A4:8@.8 |', takt: 15);
  return p;
}

/// Finale: Das Netz zieht sich zu. Streicher treiben, Chor und Pauke tragen
/// das Motiv groß aus.
Partitur finale() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 24, raum: Raum.gewoelbe, samen: 73, glanz: 6);
  const akk = 'D3+A3+D4 D3+Bb3+D4 G3+Bb3+D4 A3+C#4+E4 D3+A3+F4 F3+Bb3+D4 E3+Bb3+D4 C#3+A3+E4';
  final sta = p.stimme('streicher', klang: staccato, pegel: -23, hall: 0.16, lage: -0.15, locker: 0.005);
  sta.zerlege(akk, '0120120121012012', v: 0.42);
  sta.zerlege(akk, '0120120121012012', takt: 9, v: 0.5);
  sta.zerlege(akk, '0120120121012012', takt: 17, v: 0.58);
  final bas = p.stimme('bass', klang: bassStreicher, pegel: -24.5, hall: 0.18, lage: 0.1);
  const bn = 'D2:4 | Bb1:4 | G1:4 | A1:4 | D2:4 | Bb1:4 | E2:4 | A1:4 |';
  for (final t in [1, 9, 17]) {
    bas.spiele(bn, takt: t, v: 0.55, laenge: 0.95);
  }
  final cel = p.stimme('cello', linie: LinienArt.cello, pegel: -23, hall: 0.28, lage: 0.2, locker: 0.015);
  cel.spiele('D3:1 F3:1 C#4:2@.75 | A3:1.5 Bb3:.5 D4:2 | Bb3:1 A3:.5 G3:.5 D3:2 | E3:1 A3:1 C#4:1.7 r:.3 | D3:1 F3:1 C#4:2@.8 | D4:1.5 C4:.5 Bb3:2 | G3:1 Bb3:1 D4:1 E4:1 | C#4:3 r:1 |', v: 0.62);
  final chor = p.stimme('chor', klang: chorAh, pegel: -24.5, hall: 0.45);
  chor.begleite('D4+A4 D4+Bb4 D4+G4 C#4+A4 F4+A4 F4+Bb4 E4+Bb4 E4+A4', ['0:4'], takt: 9, v: 0.6);
  chor.spiele('D4+D5:1 F4+F5:1 C#5:2@.8 | A4:1.5 Bb4:.5 D5:2 | Bb4:1 A4:1 G4:2 | A4:2 C#5:2 | D5:1 F5:1@.8 C#5:2 | D5:2 Bb4:2 | E4+G4:2 Bb4+D5:2 | A4+C#5:4 |', takt: 17, v: 0.66);
  final hoch = p.stimme('geigen', klang: streicher, pegel: -24.5, hall: 0.28, lage: -0.2);
  hoch.spiele('D5:1 F5:1 C#6:2@.75 | A5:1.5 Bb5:.5 D6:2 | Bb5:1 A5:1 G5:2 | E5:2 A5:2 | D5:1 F5:1 C#6:2@.8 | D6:2 Bb5:2 | G5:1 Bb5:1 D6:1 E6:1 | C#6:4 |', takt: 9, v: 0.55);
  hoch.begleite('F4+A4 D4+F4 G4+D5 E4+A4 F4+A4 F4+Bb4 G4+Bb4 G4+A4', ['0:4'], takt: 17, v: 0.6);
  final pau = p.stimme('pauke', klang: pauke, pegel: -25, hall: 0.25, lage: 0.15);
  for (final (t, ton) in [(1, 'D2'), (4, 'A2'), (5, 'D2'), (8, 'A2')]) {
    for (final o in [0, 8, 16]) {
      pau.muster(o == 16 ? '7..5..7.6..5.5.5' : '6.....4.5.......', takt: t + o, anzahl: t == 1 || t == 5 ? 3 : 1, ton: ton);
    }
  }
  final kl = p.stimme('klavier', klang: barklavier, pegel: -26, hall: 0.2, lage: -0.1);
  kl.spiele('D2+D3:4@.7 | Bb1+Bb2:4 | G1+G2:4 | A1+A2:4 | D2+D3:4 | Bb1+Bb2:4 | E2+E3:4 | A1+A2:4 |', takt: 17, v: 0.68);
  final tam = p.stimme('tamtam', klang: tamtam, pegel: -35, hall: 0.3);
  tam.muster('8...', takt: 1);
  tam.muster('9...', takt: 17);
  final wir = p.stimme('wirbel', klang: beckenwirbel, pegel: -36, hall: 0.2);
  wir.spiele('A4:4@.8 |', takt: 16);
  wir.spiele('A4:4@.7 |', takt: 24);
  return p;
}

/// Auflösung, guter Ausgang: Der Regen lässt nach. Das Motiv steht in Dur.
Partitur aufloesungHell() {
  final p = Partitur(tempo: 63, zaehler: 4, takte: 16, raum: Raum.saal, samen: 75, glanz: 3);
  final li = p.stimme('klavier', klang: pedalklavier, pegel: -25, hall: 0.24, lage: -0.12, locker: 0.014);
  const arp = ['D2 A2 D3 E3 F#3 A3 F#3 E3', 'B1 F#2 B2 D3 A3 D3 F#3 D3', 'G1 D2 B2 D3 F#3 D3 B2 D3', 'A1 E2 A2 D3 E3 C#3 A2 E2', 'F#1 D2 A2 D3 F#3 D3 A2 D3', 'G1 D2 Bb2 D3 E3 D3 Bb2 D2', 'A1 F#2 A2 D3 F#3 D3 A2 F#2', 'A1 E2 G2 C#3 E3 C#3 G2 E2', 'Bb1 F2 Bb2 D3 A3 D3 F3 D3', 'C2 G2 C3 E3 G3 E3 C3 G2', 'F#1 C#2 A2 C#3 E3 C#3 A2 C#3', 'B1 F#2 A2 D3 F#3 D3 A2 F#2', 'E2 B2 D3 G3 B3 G3 D3 B2', 'A1 E2 G2 C#3 F#3 C#3 G2 E2', 'D2 A2 D3 F#3 A3 F#3 E3 D3', 'D2 A2 C#3 F#3 A3 F#3 C#3 A2'];
  for (var i = 0; i < arp.length; i++) {
    final t = arp[i].split(' ');
    li.spiele('${[for (var k = 0; k < t.length; k++) '${t[k]}:.5@${(0.4 + (k == 0 ? 0.12 : 0) - 0.01 * (k % 2)).toStringAsFixed(2)}'].join(' ')} |', takt: i + 1, laenge: 1.6);
  }
  final re = p.stimme('melodie', klang: pedalklavier, pegel: -23, hall: 0.3, lage: 0.12, locker: 0.02);
  re.spiele(
      'r:1 D5:.5 F#5:.5 C#6:2@.62 | B5:1 A5:1 F#5:2 | r:1 B4:.5 D5:.5 F#5:1.5 E5:.5 | D5:2 C#5:2 | '
      'r:1 D5:.5 F#5:.5 A5:2@.62 | Bb5:1.5 A5:.5 G5:1 E5:1 | F#5:2 D5:1 A4:1 | B4:1 C#5:1 E5:2 | '
      'r:1 D5:.5 F5:.5 A5:2@.6 | G5:1.5 E5:.5 C5:2 | A4:1 C#5:1 E5:2 | D5:3 r:1 | '
      'r:1 G4:.5 B4:.5 D5:1 G5:1@.6 | F#5:1 E5:1 C#5:2 | D5:3 r:1 | r:4 |',
      v: 0.52);
  final cel = p.stimme('cello', linie: LinienArt.cello, pegel: -25, hall: 0.34, lage: 0.22, locker: 0.02);
  cel.spiele('F4:2 D4:2 | E4:3 C4:1 | C#4:2 A3:2 | F#3:1 A3:1 D4:2 | B3:3 D4:1 | C#4:2 E4:2 | F#4:3.5 r:.5 | A3:2 C#4:2 |', takt: 9, v: 0.52);
  final str = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.35);
  str.begleite('F#3+A3+E4 F#3+A3+D4 G3+B3+F#4 A3+D4+E4/A3+C#4+E4 A3+D4+F#4 G3+Bb3+E4 A3+D4+F#4 G3+C#4+E4 A3+D4+F4 G3+C4+E4 A3+C#4+E4 A3+D4+F#4 G3+B3+D4 G3+C#4+F#4 F#3+A3+D4 F#3+A3+C#4', ['0:4'], v: 0.45);
  final vib = p.stimme('vibraphon', klang: vibraphon, pegel: -29, hall: 0.4, lage: 0.35, nach: (b) => b.tremolo(5, 0.35));
  vib.spiele('r:3 F#5:.5 A5:.5 | E6:4 |', takt: 15, v: 0.4);
  vib.spiele('r:3 C#5:.5 E5:.5 | A5:4 |', takt: 7, v: 0.35);
  return p;
}

/// Auflösung, dunkler Ausgang: dieselbe Melodie, leer und müde.
Partitur aufloesungDunkel() {
  final p = Partitur(tempo: 54, zaehler: 4, takte: 16, swing: 0.6, raum: Raum.saal, samen: 77, glanz: 1);
  final bass = p.stimme('bass', klang: kontrabass, pegel: -25, hall: 0.08, locker: 0.014);
  bass.spiele('D2:3 A1:1 | B1:4 | G1:3 D2:1 | A1:4 | Bb1:3 F2:1 | E2:4 | A1:3 C#2:1 | D2:4 | D2:3 A1:1 | B1:4 | G1:3 D2:1 | A1:4 | Bb1:3 F2:1 | E2:2 A1:2 | D2:4 | r:4 |', v: 0.6);
  final kl = p.stimme('klavier', klang: pedalklavier, pegel: -25, hall: 0.3, lage: -0.15, locker: 0.02);
  kl.begleite('F3+A3+C#4+E4 F3+A3+B3+E4 F3+Bb3+D4+G4 G3+C#4+F4 F3+A3+C4+D4 G3+Bb3+D4+E4 G3+Bb3+C#4+E4 F3+A3+B3+E4', ['0:3.6@.4', '1:2.6@.36']);
  kl.begleite('F3+A3+C#4+E4 F3+A3+B3+E4 F3+Bb3+D4+G4 G3+C#4+F4 F3+A3+C4+D4 G3+Bb3+D4+E4/G3+Bb3+C#4+E4 F3+B3+E4+A4 r', ['0:3.6@.4', '1:2.6@.36'], takt: 9);
  final tr = p.stimme('trompete', linie: LinienArt.trompete, pegel: -23, hall: 0.55, lage: 0.12, locker: 0.02, kette: [() => Filter.hoch(190), () => Filter.hochRegal(6000, -5)]);
  tr.spiele('r:1 D4:.5 F4:.5 C#5:2 | A4:3 r:1 | r:4 | r:2 F4:.5 E4:.5 C#4:1 | r:1 D4:.5 F4:.5 A4:2 | G4:2.5 r:1.5 | r:1 Bb4:.5 A4:.5 E4:1 C#4:1 | D4:3 r:1 |', takt: 9, v: 0.52);
  final vib = p.stimme('vibraphon', klang: vibraphon, pegel: -26, hall: 0.4, lage: 0.3, nach: (b) => b.tremolo(4.8, 0.45));
  vib.spiele('r:1 D5:.5 F5:.5 C#6:2 | A5:3 r:1 | r:1 Bb4:.5 D5:.5 A5:1 G5:1 | F5:1.5 E5:.5 C#5:2 | r:1 D5:.5 F5:.5 A5:1 D6:1 | Bb5:2 G5:2 | A5:.5 G5:.5 E5:1 C#5:2 | D5:4 |', v: 0.45);
  vib.spiele('r:4 | r:3 E5:.5 A5:.5 | D6:2 r:2 | r:4 | r:4 | r:3 D5:.5 Bb4:.5 | r:4 | r:2 F5:.5 C#5:.5 A4:1 |', takt: 9, v: 0.36);
  final str = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -30, hall: 0.4);
  str.begleite('A3+E4 B3+E4 Bb3+D4 A3+C#4 A3+D4 Bb3+E4 Bb3+C#4 A3+E4 A3+E4 B3+E4 Bb3+D4 A3+C#4 A3+D4 Bb3+D4/Bb3+C#4 A3+E4 A3+D4', ['0:4'], v: 0.4);
  return p;
}
