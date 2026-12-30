import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import 'lange_palazzo.dart' show geht, wiegt;
import 'maskenball.dart';

// Musik für „Nur für einen Abend“, Kapitel 4 und 5: Boote, Besen, das hohe C und die Spiegel.

/// Letzter Tanz 1764 „Bis zum Komma“ auf G: ein Gondellied. Die erste Zeile kommt dreimal, und jedes Mal bleibt sie beim Komma stehen und sieht das
/// Wasser an. Erst nachdem jemand dreimal auf die Kiste geklopft hat, traut sich die zweite Zeile dazu.
Partitur ballKork() {
  final p = Partitur(tempo: 176, zaehler: 6, takte: 56, raum: Raum.saal, samen: 1811, glanz: 1.5);
  const eins = 'B4:2 A4:1 G4:2 D4:1 | E4:2 G4:1 C5:2 B4:1 | B4:2 D5:1 G5:2 F#5:1 | E5:1 D5:1 B4:1 A4:2.4 r:.6 |';
  const zwei = 'B4:2 A4:1 G4:2 D5:1 | E5:2 D5:1 C5:2 E5:1 | D5:2 C5:1 A4:2 F#4:1 | G4:4.4 r:1.6 |';
  const akkEins = 'G3+B3+D4 G3+C4+E4 G3+B3+E4 F#3+A3+D4', akkZwei = 'G3+B3+D4 G3+C4+E4 F#3+C4+D4 G3+B3+D4', wartet = 'F#3+C4+D4 F#3+C4+D4';
  const mitte = 'G3+B3+E4 G3+B3+E4 A3+C4+E4 G3+B3+E4 G3+C4+E4 A3+C4+E4 F#3+B3+D#4 F#3+B3+D#4 G3+B3+E4 F#3+A3+D4 G3+C4+E4 F#3+B3+D#4 G3+C4+E4 A3+C4+E4 F#3+B3+D#4 F#3+C4+D4';
  const vater = 'E4:3 G4:2 F#4:1 | E4:4.5 r:1.5 | C4:3 E4:2 D4:1 | B3:4.5 r:1.5 | G4:3 E4:2 C4:1 | A4:3 E4:2 C4:1 | B3:3 D#4:2 F#4:1 | B3:4.5 r:1.5 | '
      'G4:3 B4:2 G4:1 | F#4:3 A4:2 F#4:1 | E4:3 G4:2 E4:1 | D#4:4.5 r:1.5 | E4:3 G4:2 C5:1 | C5:3 A4:2 E4:1 | D#4:3 F#4:2 B4:1 | A4:3 F#4:1.5 r:1.5 |';
  const bassEins = 'G2 D3 | C3 G2 | E3 B2 | D3 A2', bassWartet = 'D3 - | D2 -';
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.16, locker: 0.008)
    ..spiele(wiegt('G2 D3 | E3 B2 | C3 G2 | D3 A2'), v: 0.46)
    ..spiele(wiegt('$bassEins | $bassWartet | $bassEins | $bassWartet | $bassEins | $bassWartet'), takt: 5, v: 0.48)
    ..spiele(wiegt('E3 B2 | E3 G2 | A2 E3 | E3 B2 | C3 G2 | A2 E3 | B2 F#3 | B2 - | E3 B2 | D3 A2 | C3 G2 | B2 F#3 | C3 E3 | A2 E3 | B2 F#3 | D3 -'), takt: 23, v: 0.44)
    ..spiele(wiegt('$bassEins | G2 D3 | C3 E3 | D3 D2 | G2 D3 | $bassEins | G2 D3 | C3 E3 | D3 D2 | G2 -'), takt: 39, v: 0.52)
    ..spiele(wiegt('G2 D3 | G2 -'), takt: 55, v: 0.44);
  p.stimme('mandoline', klang: mandoline, pegel: -24.5, hall: 0.24, lage: 0.3, locker: 0.009)
    ..begleite('G3+B3+D4 G3+B3+E4 G3+C4+E4 F#3+A3+D4', const ['1:.6@.34 2:.6@.3 4:.6@.32 5:.6@.28'], um: 12, v: 0.34)
    ..begleite('$akkEins $wartet $akkEins $wartet', const ['1:.6@.34 2:.6@.3 4:.6@.32 5:.6@.28'], takt: 5, um: 12, v: 0.34)
    ..spiele(eins, takt: 17, v: 0.5)
    ..zerlege(mitte, '.12.12', takt: 23, um: 12, v: 0.32)
    ..begleite('$akkEins $akkZwei $akkEins $akkZwei', const ['1:.6@.36 2:.6@.32 4:.6@.34 5:.6@.3'], takt: 39, um: 12, v: 0.36);
  // Er singt nur, damit ihm keiner auf die Knie sieht.
  p.stimme('nico', linie: LinienArt.summen, pegel: -20.5, hall: 0.3, lage: -0.1, locker: 0.02)
    ..spiele(eins, takt: 5, um: -12, v: 0.5)
    ..spiele(eins, takt: 17, um: -12, v: 0.44)
    ..spiele(eins, takt: 39, um: -12, v: 0.5)
    ..spiele(zwei, takt: 43, um: -12, v: 0.56)
    ..spiele(zwei, takt: 51, um: -12, v: 0.5);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.34, lage: 0.18, locker: 0.014)
    ..spiele(eins, takt: 11, v: 0.46)
    ..spiele('G4:5.4 r:.6 | G4:5.4 r:.6 | A4:3 F#4:2.4 r:.6 | B4:4.4 r:1.6 |', takt: 43, v: 0.36)
    ..spiele(zwei, takt: 51, um: 12, v: 0.42);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.3, lage: -0.22, locker: 0.014)
    ..spiele(eins, takt: 47, v: 0.5)
    ..spiele(zwei, takt: 51, v: 0.52);
  // Die Väter und Großväter, alle Gondoliere.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.32, lage: -0.15, locker: 0.018)
    ..spiele(vater, takt: 23, um: -12, v: 0.46)
    ..spiele('G3:5.4 r:.6 | E3:5.4 r:.6 | F#3:3 A3:2.4 r:.6 | G3:4.4 r:1.6 |', takt: 43, v: 0.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.3, lage: 0.05, locker: 0.014)
    .spiele('r:3 B4:2 A4:1 | F#4:4.5 r:1.5 | r:3 C5:2 B4:1 | F#4:4.5 r:1.5 | E5:3 C5:2.4 r:.6 | E5:3 C5:2.4 r:.6 | D#5:3 B4:2.4 r:.6 | F#4:4.5 r:1.5 |', takt: 31, v: 0.36);
  p.stimme('harfe', klang: harfe, pegel: -27, hall: 0.4, lage: -0.35, locker: 0.014)
    ..zerlege(mitte, '0.1.2.', takt: 23, v: 0.32)
    ..zerlege('$akkEins $akkZwei $akkEins $akkZwei', '012321', takt: 39, v: 0.34)
    ..spiele('B4:1 D5:1 G5:4 | r:6 |', takt: 55, v: 0.36);
  // Beim Komma tropft es, und die Weste knistert.
  p.stimme('tropfen', klang: glas, pegel: -30, hall: 0.5, lage: 0.4, locker: 0.02)
    ..spiele('r:2 A5:.5 r:1.5 D6:.5 r:1.5 | r:1 F#5:.5 r:4.5 |', takt: 9, v: 0.4)
    ..spiele('r:1 D6:.5 r:2.5 A5:.5 r:1.5 | r:3 F#5:.5 r:2.5 |', takt: 15, v: 0.4)
    ..spiele('r:3 F#6:.5 r:2.5 | r:1 A5:.5 r:1.5 D6:.5 r:2.5 |', takt: 21, v: 0.4);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -25, hall: 0.24, lage: 0.25, locker: 0.014)
    ..spiele('r:3 D3:.6 r:.4 D3:.6 r:1.4 | r:6 |', takt: 9, v: 0.4)
    ..spiele('r:3 F#3:.6 r:.4 D3:.6 r:1.4 | r:3 A2:.6 r:2.4 |', takt: 15, v: 0.4)
    ..spiele('r:3 D3:.6 r:.4 F#3:.6 r:.4 A3:.6 r:.4 | D3:2 r:4 |', takt: 21, v: 0.42);
  // Dreimal, mit der flachen Hand.
  p.stimme('kiste', klang: trommelDum, pegel: -24, hall: 0.26, lage: 0.05, locker: 0.004).muster('8.8.8.', takt: 38);
  p.stimme('wasser', klang: besenKreis, pegel: -33, hall: 0.4, lage: 0, locker: 0.03, kette: [() => Filter.tief(1400)]).muster('4..3..', anzahl: 56, dauer: 2);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: 0.08, locker: 0.02)
    .begleite('G3+B3+D4 G3+C4+E4 F#3+C4+D4 G3+B3+D4 $akkEins $akkZwei', const ['0:5.6@.36'], takt: 43, v: 0.38);
  return p;
}

/// Letzter Tanz 1764 „Der Onkel, der das Salz zählte“ auf F: das kleinste Theater von Venedig. Drei Schläge, ein Vorhang, und dann zählt ein Fagott
/// Körner, bis ihm eine Flöte dazwischenkommt. Der letzten Seite fehlt der Schluss, also erfindet das Orchester einen.
Partitur ballOnkel() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 60, raum: Raum.saal, samen: 1812, glanz: 1.3);
  const zahl = ['D3:.5 r:3.5', 'D3:.5 r:.5 F3:.5 r:2.5', 'D3:.5 r:.5 F3:.5 r:.5 G3:.5 r:1.5', 'D3:.5 r:.5 F3:.5 r:.5 G3:.5 r:.5 A3:.5 r:.5'];
  final eins = '${zahl.join(' | ')} | D3:.5 F3:.5 G3:.5 A3:.5 Bb3:.5 r:1.5 | D3:.5 F3:.5 G3:.5 A3:.5 Bb3:.5 A3:.5 r:1 | D3:.5 F3:.5 G3:.5 A3:.5 Bb3:.5 A3:.5 G3:.5 r:.5 | E3:1 r:1 A2:.6 r:1.4 |';
  final vonVorn = '${zahl[0]} | ${zahl[1]} | ${zahl[2]} | ${zahl[0]} | ${zahl[1]} | ${zahl[2]} | D3:.5 F3:.5 G3:.5 A3:.5 Bb3:.5 A3:.5 G3:.5 D3:.5 | E3:1 r:1 A2:.6 r:1.4 |';
  const akkZahl = 'F3+A3+D4 F3+A3+D4 F3+A3+D4 F3+A3+D4 F3+Bb3+D4 G3+Bb3+D4 G3+Bb3+D4 E3+A3+C#4', akkVorn = 'F3+A3+D4 F3+A3+D4 F3+A3+D4 F3+A3+D4 F3+A3+D4 F3+A3+D4 G3+Bb3+D4 E3+A3+C#4';
  const nichte = 'A4:1 C5:.5 F5:1.5 E5:.5 D5:.5 | C5:1 E5:.5 G5:1.5 r:1 | F5:1 D5:.5 A5:1.5 G5:.5 F5:.5 | D5:2 F5:1 r:1 | C5:1 A4:.5 F5:1.5 E5:.5 D5:.5 | G5:1 D5:.5 Bb4:1.5 r:1 | '
      'E5:1 G5:.5 C5:1.5 D5:.5 E5:.5 | F5:2.6 r:1.4 |';
  const akkNichte = 'F3+A3+C4 E3+G3+C4 F3+A3+D4 F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 E3+G3+C4 F3+A3+C4', bassNichte = 'F2 C3 | C3 G2 | D3 A2 | Bb2 F2 | F2 C3 | G2 D3 | C3 G2 | F2 -';
  // Drei Schläge, dann geht der Vorhang auf.
  p.stimme('schlaege', klang: trommelDum, pegel: -22, hall: 0.24, locker: 0.002).muster('8...8...8.......', takteJeMuster: 2, anzahl: 2);
  p.stimme('harfe', klang: harfe, pegel: -25.5, hall: 0.28, lage: -0.35, locker: 0.006)
    ..spiele('C4:.5 F4:.5 A4:.5 C5:.5 F5:.5 A5:.5 C6:1 | r:4 |', takt: 3, v: 0.46)
    ..zerlege(akkNichte, '01210121', takt: 13, v: 0.34)
    ..zerlege('F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 F3+A3+D4 G3+Bb3+Eb4 F3+Bb3+D4 E3+Bb3+C4 F3+A3+C4', '0.1.2.1.', takt: 29, v: 0.34)
    ..begleite('F3+A3+C4', const ['0:3@.5'], takt: 59, v: 0.5);
  // Der Onkel. Er zählt, was man nicht zählen muss.
  p.stimme('onkel', linie: LinienArt.fagott, pegel: -20.5, hall: 0.16, lage: 0.2, locker: 0.006)
    ..spiele(eins, takt: 5, v: 0.52)
    ..spiele(vonVorn, takt: 21, v: 0.54)
    ..spiele('F3:1 A3:.6 r:.4 C4:1 A3:.6 r:.4 | G3:1 E3:.6 r:.4 C3:1.6 r:.4 | D3:1 F3:.6 r:.4 A3:1 F3:.6 r:.4 | Bb3:1 F3:.6 r:.4 D3:1.6 r:.4 | F3:1 A3:.6 r:.4 C4:1 A3:.6 r:.4 | '
        'G3:1 Bb3:.6 r:.4 D3:1.6 r:.4 | E3:1 G3:.6 r:.4 Bb3:1 G3:.6 r:.4 | A3:1.6 r:.4 F3:1 r:1 |', takt: 49, v: 0.5)
    // Und dann lacht er doch.
    ..spiele('C4:.3 r:.2 C4:.3 r:.2 A3:.3 r:.2 A3:.3 r:.2 F3:.3 r:.2 F3:.3 r:.2 C3:.3 r:.2 C3:.3 r:.2 | F3:.3 r:.2 A3:.3 r:.2 C4:.3 r:.2 A3:.3 r:.2 F3:.3 r:.2 C3:.3 r:.2 F2:.6 r:.4 | r:4 | r:4 |', takt: 57, v: 0.58);
  // Die Nichte.
  p.stimme('nichte', linie: LinienArt.altflote, pegel: -20.5, hall: 0.24, lage: -0.15, locker: 0.01)
    ..spiele(nichte, takt: 13, v: 0.5)
    ..spiele('r:2.5 A5:.25 Bb5:.25 A5:.25 Bb5:.25 A5:.5 | r:8 | r:2.5 D6:.25 C6:.25 D6:.25 C6:.25 D6:.5 | r:8 |', takt: 23, v: 0.46)
    ..spiele(nichte, takt: 41, um: 12, v: 0.44)
    ..spiele(nichte, takt: 49, v: 0.52)
    ..spiele('A5:1 r:1 F5:1 r:1 | C6:.5 A5:.5 F5:.5 A5:.5 F5:1 r:1 | F5:1 r:3 | r:4 |', takt: 57, v: 0.5);
  p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.12, locker: 0.005)
    ..spiele(geht('D3 - | D3 - | D3 - | D3 A2 | Bb2 - | G2 - | G2 D3 | A2 -'), takt: 5, v: 0.44)
    ..spiele(geht(bassNichte), takt: 13, v: 0.48)
    ..spiele(geht('D3 - | D3 - | D3 - | D3 - | D3 - | D3 A2 | G2 D3 | A2 -'), takt: 21, v: 0.44)
    ..spiele(geht('Bb2 F2 | F2 C3 | G2 D3 | D3 A2 | Eb3 Bb2 | Bb2 F2 | C3 G2 | F2 -'), takt: 29, v: 0.42)
    ..spiele(geht('$bassNichte | $bassNichte | F2 C3 | F2 C3 | F2 -'), takt: 41, v: 0.56);
  p.stimme('zupfer', klang: pizzicato, pegel: -24.5, hall: 0.16, lage: 0.32, locker: 0.005)
    ..begleite(akkZahl, const ['3.5:.3@.4'], takt: 5, v: 0.42)
    ..begleite(akkNichte, const ['1:.4@.36 3:.4@.36'], takt: 13, v: 0.38)
    ..begleite(akkVorn, const ['3.5:.3@.4'], takt: 21, v: 0.42)
    ..begleite('$akkNichte $akkNichte', const ['1:.4@.42 1.5:.3@.3 3:.4@.42 3.5:.3@.3'], takt: 41, v: 0.46);
  // Wenn keiner hinsieht, hat er auch ein Lied.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.28, lage: 0.05, locker: 0.016)
    .spiele('D4:2 F4:1 Bb4:1 | A4:3 r:1 | G4:2 Bb4:1 D5:1 | A4:3 r:1 | G4:2 Bb4:1 Eb5:1 | D5:2 Bb4:1.6 r:.4 | E4:1 G4:1 Bb4:1 C5:1 | A4:3 r:1 |', takt: 29, um: -12, v: 0.48);
  // Hier fehlt eine Seite.
  p.stimme('spieluhr', klang: spieluhr, pegel: -24, hall: 0.34, lage: 0.1, locker: 0.004).spiele('A5:1 C6:.5 F6:1.5 E6:.5 D6:.5 | C6:1 E6:.5 G6:1.5 r:1 | F6:1 r:3 | r:4 |', takt: 37, v: 0.46);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.2, lage: -0.25, locker: 0.01)
    ..spiele(nichte, takt: 41, v: 0.52)
    ..spiele('C5:1 A4:.5 A4:1.5 r:1 | G4:1 C5:.5 E5:1.5 r:1 | D5:1 A4:.5 F5:1.5 r:1 | Bb4:2 D5:1 r:1 | A4:1 F4:.5 A4:1.5 r:1 | D5:1 Bb4:.5 G4:1.5 r:1 | G4:1 E5:.5 E4:1.5 Bb4:1 | A4:2.6 r:1.4 |', takt: 49, v: 0.46);
  p.stimme('trommel', klang: kleinetrommel, pegel: -31, hall: 0.18, lage: 0.35, locker: 0.004)
    ..muster('6..45.4.', takt: 41, anzahl: 16)
    ..muster('7777777777777777', takt: 57, anzahl: 2);
  p.stimme('schellen', klang: schellen, pegel: -33, hall: 0.2, lage: -0.4, locker: 0.004).muster('5.3.4.3.', takt: 49, anzahl: 10);
  return p;
}

/// Letzter Tanz 1764 „Das hohe C“ auf C: Erst übt die Harfe, dann singt jemand, dann hält ein ganzer Palast die Luft an.
/// Der Ton danach steht zwölf Sekunden lang in allen Spiegeln, und niemand traut sich zu klatschen.
Partitur ballHohesC() {
  final p = Partitur(tempo: 60, zaehler: 4, takte: 32, raum: Raum.saal, samen: 1813, glanz: 2.4);
  const vor = 'G3+C4+E4 A3+C4+E4 A3+D4+F4 G3+B3+D4 G3+B3+E4 A3+C4+E4 A3+D4+F4 G3+B3+D4', arie = 'G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 A3+C4+F4 G3+C4+E4 F#3+C4+D4 G3+B3+D4';
  const steigt = 'A3+C4+E4 G3+B3+E4 A3+C4+F4 G3+B3+D4', steht = 'G3+C4+E4 A3+C4+F4 Ab3+C4+F4 G3+C4+E4', knicks = 'G3+C4+E4 G3+B3+E4 A3+C4+F4 G3+C4+E4 A3+D4+F4 G3+B3+D4 G3+C4+E4';
  p.stimme('harfe', klang: harfe, pegel: -24, hall: 0.42, lage: -0.3, locker: 0.012)
    ..zerlege(vor, '01234321', v: 0.36)
    ..zerlege(arie, '01232123', takt: 9, v: 0.34)
    ..zerlege(steigt, '0123454321234543', takt: 17, v: 0.34)
    ..spiele('r:3 G4:.25 C5:.25 E5:.25 G5:.25 |', takt: 21, v: 0.42)
    ..zerlege(steht, '0123454321012345', takt: 22, v: 0.4)
    ..zerlege(knicks, '01234321', takt: 26, v: 0.32);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.4, lage: 0.1, locker: 0.02)
    ..spiele('E3:2 G3:1 C4:1 | C4:1.5 A3:.5 E3:1.8 r:.2 | F3:2 A3:1 D4:1 | D4:1 B3:1 G3:1.6 r:.4 | G3:2 B3:1 E4:1 | E4:1 C4:1 A3:1.8 r:.2 | A3:2 F3:1 D3:1 | G3:3 r:1 |', v: 0.44)
    ..spiele('C3:3.8 r:.2 | B2:3.8 r:.2 | A2:3.8 r:.2 | E3:3.8 r:.2 | F2:3.8 r:.2 | C3:3.8 r:.2 | D3:3.8 r:.2 | G2:3 r:1 |', takt: 9, v: 0.36)
    ..spiele('A2:3.8 r:.2 | E3:3.8 r:.2 | F3:3.8 r:.2 | G3:4 |', takt: 17, v: 0.46)
    ..spiele('C3:7.8 r:.2 | C3:7.8 r:.2 |', takt: 22, v: 0.46)
    ..spiele('C3:3.8 r:.2 | E3:3.8 r:.2 | F3:3.8 r:.2 | C3:3.8 r:.2 | D3:3.8 r:.2 | G2:3.8 r:.2 | C3:3 r:1 |', takt: 26, v: 0.36);
  p.stimme('stimme', linie: LinienArt.summen, pegel: -20, hall: 0.48, lage: 0, locker: 0.018)
    ..spiele('G4:1.5 C5:.5 E5:1.8 r:.2 | D5:1.5 B4:.5 G4:1.8 r:.2 | C5:1.5 E5:.5 A5:1.8 r:.2 | G5:1.5 E5:.5 B4:1.8 r:.2 | A4:1 C5:1 F5:1.8 r:.2 | E5:1 C5:1 G4:1.8 r:.2 | F#4:1 A4:1 C5:1 D5:1 | B4:2.6 r:1.4 |', takt: 9, v: 0.46)
    ..spiele('A4:1 C5:1 E5:1.8 r:.2 | B4:1 E5:1 G5:1.8 r:.2 | C5:1 F5:1 A5:1.8 r:.2 | B5:3.8 r:.2 |', takt: 17, v: 0.54)
    ..spiele('C6:14 r:2 |', takt: 22, v: 0.5);
  // Der Ton kommt aus allen Spiegeln zurück.
  p.stimme('spiegel', klang: chorAh, pegel: -26, hall: 0.6, lage: 0.3, locker: 0.04)
    ..spiele('r:1 C6:11 r:4 |', takt: 22, v: 0.4)
    ..spiele('r:2 G5:4 r:1 A5:3 r:1 G5:3 r:2 |', takt: 22, v: 0.3);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26.5, hall: 0.46, lage: -0.05, locker: 0.03)
    ..begleite(arie, const ['0:3.8@.32'], takt: 9, v: 0.34)
    ..begleite(steigt, const ['0:3.9@.42'], takt: 17, v: 0.44)
    ..begleite(steht, const ['0:4@.44'], takt: 22, v: 0.44)
    ..begleite(knicks, const ['0:3.8@.28'], takt: 26, v: 0.3);
  // Der Knicks. Nach vorn.
  p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.4, lage: 0.25, locker: 0.012)
    .spiele('G5:1.5 C6:.5 E6:1.8 r:.2 | B5:1.5 G5:.5 E5:1.8 r:.2 | A5:1 C6:1 F6:1.8 r:.2 | E6:1 C6:1 G5:1.8 r:.2 | F5:1 A5:1 D6:1.8 r:.2 | D6:1 B5:1 G5:1.8 r:.2 | C6:3 r:1 |', takt: 26, v: 0.42);
  return p;
}

/// Von hinten nach vorn gelesen: die Takte und in jedem Takt die Töne.
String _krebs(String s) => [for (final t in s.split('|').where((t) => t.trim().isNotEmpty).toList().reversed) '${t.trim().split(' ').reversed.join(' ')} |'].join(' ');

/// Dasselbe, um [n] Schläge verspätet und einen Takt länger.
String _spaeter(String s, double n, int zaehler) => 'r:$n ${s.replaceAll('|', ' ')} r:${zaehler - n} |';

/// Letzter Tanz 1764 „Sieben Spiegel“ auf G: das Menuett der Spieluhr, wie es in einem Spiegel steht, also von hinten nach vorn.
/// Jeder Ton kommt aus dem nächsten Spiegel noch einmal, etwas leiser und von der anderen Seite.
Partitur ballSpiegel() {
  final p = Partitur(tempo: 84, zaehler: 3, takte: 58, raum: Raum.saal, samen: 1814, glanz: 2.4);
  final lied = _krebs(maskeMenuett), bass = _krebs(maskeBass);
  // Auch die beiden Verbeugungen stehen jetzt am Anfang des Takts statt am Ende.
  final akk = maskeVerbeugt.split(' ').reversed.map((a) => a.split('/').reversed.join('/')).join(' ');
  final wann = [for (final a in akk.split(' ')) a.contains('/') ? '0:.95@.3 1:.95@.3 2:.9@.3' : '0:2.9@.3'];
  p.stimme('erster', klang: celesta, pegel: -22, hall: 0.36, lage: -0.1, locker: 0.006)
    ..spiele(lied, takt: 5, um: 12, v: 0.46)
    ..spiele(lied, takt: 38, um: 12, v: 0.48);
  p.stimme('zweiter', klang: glas, pegel: -28, hall: 0.46, lage: 0.4, locker: 0.006)
    ..spiele(_spaeter(lied, .5, 3), takt: 5, um: 12, v: 0.4)
    ..spiele(_spaeter(lied, .5, 3), takt: 38, um: 12, v: 0.42);
  p.stimme('dritter', klang: spieluhr, pegel: -33, hall: 0.56, lage: -0.55, locker: 0.006)
    ..spiele(_spaeter(lied, .25, 3), takt: 5, um: 12, v: 0.36)
    ..spiele(_spaeter(lied, .25, 3), takt: 38, um: 12, v: 0.38);
  // Er tanzt den alten Tanz: ohne Schwung und ohne Freude, aber vollkommen.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.4, lage: 0.12, locker: 0.014).spiele(lied, takt: 22, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.36, lage: -0.2, locker: 0.018)
    ..spiele('G2:11.6 r:.4 |', v: 0.36)
    ..spiele(_krebs(maskeZweite), takt: 22, um: -12, v: 0.38)
    ..spiele('G2:11.6 r:.4 |', takt: 54, v: 0.34);
  p.stimme('bass', klang: pizzicato, pegel: -25.5, hall: 0.22, lage: 0.05, locker: 0.008)
    ..spiele(bass, takt: 5, v: 0.4)
    ..spiele(bass, takt: 22, v: 0.42)
    ..spiele(bass, takt: 38, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28.5, hall: 0.46, lage: 0.05, locker: 0.03)
    ..begleite(akk, wann, takt: 22, v: 0.32)
    ..begleite(akk, wann, takt: 38, v: 0.3);
  // Kerze um Kerze: sieben Mal derselbe Ton, jedes Mal weiter weg.
  for (final (i, lage) in const [-.6, .6, -.4, .4, -.2, .2, 0.0].indexed) {
    p.stimme('kerze$i', klang: glas, pegel: -24.0 - i * 2.2, hall: 0.3 + i * 0.07, lage: lage, locker: 0)
      ..spiele('${'r:1 ' * i}D6:1 ${'r:1 ' * (11 - i)}|', v: 0.46)
      ..spiele('${'r:1 ' * i}G5:1 ${'r:1 ' * (11 - i)}|', takt: 54, v: 0.46);
  }
  return p;
}

/// Verhör „Ich bin nicht da“ auf A: Unter dem Schreibtisch kratzt eine Feder. Sobald jemand fragt, hört sie auf und tut, als wäre sie Staub.
Partitur verhoerGinevra() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1815, glanz: 1.3);
  const akk = 'A3+C4+E4 A3+D4+F4 G#3+B3+E4 A3+C4+E4 A3+C4+F4 A3+D4+F4 B3+D4+F4 G#3+B3+E4', stueck = 'G3+C4+E4 G3+B3+D4 A3+C4+E4 A3+C4+F4 G3+C4+E4 G3+B3+D4 G#3+B3+E4 G#3+B3+E4';
  const huscht = 'E5:.25 F5:.25 E5:.5 r:1 C5:.25 D5:.25 C5:.5 r:1 | F5:.25 G5:.25 F5:.5 r:1 D5:.25 E5:.25 D5:.5 r:1 | B4:.5 D5:.5 E5:.5 G#5:.5 B5:1 r:1 | A5:.5 r:.5 E5:.5 r:.5 C5:.5 r:1.5 | '
      'A5:.25 G5:.25 F5:.5 r:1 C5:.25 D5:.25 C5:.5 r:1 | D5:.25 E5:.25 F5:.5 r:1 A5:.25 G5:.25 F5:.5 r:1 | D5:.5 F5:.5 B5:.5 A5:.5 F5:1 r:1 | E5:1.5 r:2.5 |';
  const schreibt = 'G4:1 C5:1 E5:1.6 r:.4 | D5:1 B4:1 G4:1.6 r:.4 | C5:1 E5:1 A5:1.6 r:.4 | A5:.5 G5:.5 F5:.5 D5:.5 C5:1.6 r:.4 | E5:1 G5:1 C5:1.6 r:.4 | B4:1 D5:1 G5:1.6 r:.4 | G#4:1 B4:1 E5:1 D5:.6 r:.4 | B4:2 r:2 |';
  const bass = 'A2 E3 | D3 A2 | E3 B2 | A2 - | F2 C3 | D3 A2 | B2 F3 | E3 E2', bassStueck = 'C3 G2 | G2 D3 | A2 E3 | F2 C3 | C3 E3 | G2 D3 | E3 B2 | E3 E2';
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.1, locker: 0.006)
    ..spiele(geht(bass), v: 0.46)
    ..spiele(geht(bass), takt: 9, v: 0.5)
    ..spiele(geht(bassStueck), takt: 17, v: 0.46)
    ..spiele(geht('A2 - | D3 - | E3 - | A2 - | F2 - | D3 - | B2 - | E3 -'), takt: 25, v: 0.38)
    ..spiele(geht(bass), takt: 33, v: 0.52)
    ..spiele(geht(bassStueck), takt: 41, v: 0.52);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.2, lage: -0.12, locker: 0.01)
    ..spiele(huscht, takt: 1, v: 0.48)
    ..spiele(huscht, takt: 9, v: 0.52)
    ..spiele('r:3 E5:.25 F5:.25 E5:.5 | r:8 | r:2 C5:.25 D5:.25 C5:.5 r:1 | r:3 A4:.25 Bb4:.25 A4:.5 | r:12 |', takt: 25, v: 0.38)
    ..spiele(huscht, takt: 33, v: 0.54);
  p.stimme('zupfer', klang: pizzicato, pegel: -24.5, hall: 0.16, lage: 0.3, locker: 0.005)
    ..begleite(akk, const ['1:.4@.38 3:.4@.38'], takt: 9, v: 0.4)
    ..begleite(akk, const ['1:.4@.4 1.5:.3@.28 3:.4@.4'], takt: 33, v: 0.42);
  // Was sie schreibt, wenn man sie lässt.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.24, lage: 0.08, locker: 0.012)
    ..spiele(schreibt, takt: 17, v: 0.48)
    ..spiele(schreibt, takt: 41, v: 0.46);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.24, lage: -0.25, locker: 0.012).spiele(schreibt, takt: 41, um: 12, v: 0.42);
  p.stimme('cembalo', klang: cembalo, pegel: -27.5, hall: 0.18, lage: -0.35, locker: 0.005)
    ..zerlege(stueck, '0.1.2.1.', takt: 17, v: 0.36)
    ..zerlege(stueck, '01212121', takt: 41, v: 0.4);
  // Die Feder. In den stillen Takten kratzt sie nicht.
  p.stimme('feder', klang: besenTipp, pegel: -30, hall: 0.08, lage: 0.4, locker: 0.012, kette: [() => Filter.hoch(2400)])
    ..muster('43.4.33.4.33.4..', takt: 1, anzahl: 8, dauer: 0.12)
    ..muster('43.4.33.4.33.4..', takt: 9, anzahl: 16, dauer: 0.12)
    ..muster('43.4.33.4.33.4..', takt: 33, anzahl: 16, dauer: 0.12);

  // --- Spannung: Sie saß die ganze Zeit darunter ---
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -24, hall: 0.26, lage: 0.1, locker: 0.014)
    ..spiele('A2:3.6 r:.4 | D3:3.6 r:.4 | E3:3.6 r:.4 | A2:3.6 r:.4 | F2:3.6 r:.4 | D3:3.6 r:.4 | F3:3.6 r:.4 | E3:2.8 r:1.2 |', takt: 9, v: 0.42)
    ..spiele('E4:2 C4:1.6 r:.4 | D4:2 B3:1.6 r:.4 | C4:2 A3:1.6 r:.4 | A3:2 F3:1.6 r:.4 | G3:2 E3:1.6 r:.4 | G3:2 B3:1.6 r:.4 | B3:2 G#3:1.6 r:.4 | E3:3 r:1 |', takt: 17, v: 0.42)
    // Die vier Töne: a, c, gis, e.
    ..spiele('A3:3.6 r:.4 | r:4 | C4:3.6 r:.4 | r:4 | G#3:3.6 r:.4 | r:4 | E3:3.6 r:.4 | r:4 |', takt: 25, v: 0.44)
    ..spiele('A2:3.6 r:.4 | D3:3.6 r:.4 | E3:3.6 r:.4 | A2:3.6 r:.4 | F2:3.6 r:.4 | D3:3.6 r:.4 | F3:3.6 r:.4 | E3:2.8 r:1.2 |', takt: 33, v: 0.48)
    ..spiele('E4:2 C4:1.6 r:.4 | D4:2 B3:1.6 r:.4 | C4:2 A3:1.6 r:.4 | A3:2 F3:1.6 r:.4 | G3:2 E3:1.6 r:.4 | G3:2 B3:1.6 r:.4 | B3:2 G#3:1.6 r:.4 | E3:3 r:1 |', takt: 41, v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -28, hall: 0.28, lage: -0.35)
    ..spiele('E5:4 | F5:4 | E5:4 | E5:4 | F5:4 | F5:4 | F5:4 | E5:3 r:1 |', v: 0.32)
    ..spiele('G5:4 | G5:4 | E5:4 | F5:4 | G5:4 | G5:4 | E5:4 | E5:3 r:1 |', takt: 17, v: 0.36)
    ..spiele('E5:4 | E5:4 | E5:4 | E5:4 | E5:4 | E5:4 | E5:4 | E5:3 r:1 |', takt: 25, v: 0.42)
    ..spiele('A5:4 | A5:4 | G#5:4 | A5:4 | A5:4 | A5:4 | B5:4 | B5:3 r:1 |', takt: 33, v: 0.4);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -26, hall: 0.08, locker: 0)
    ..muster('8.......', takt: 9, anzahl: 16, dauer: 0.45)
    ..muster('8.7.....', takt: 25, anzahl: 24, dauer: 0.42);
  p.stimme('zeiger', klang: uhrtick, stamm: 'spannung', pegel: -33, hall: 0.12, lage: -0.4, locker: 0).muster('5.3.4.3.', anzahl: 48);
  return p;
}

/// Verhör „Eine Stimme und ihr Vorhang“ auf F: Aurora singt jeden Satz, als säße Mailand im Zimmer. Den höchsten Ton singt jedes Mal jemand anders,
/// ein Stück weiter rechts und ein bisschen staubig.
Partitur verhoerAurora() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 1816, glanz: 1.6);
  const akk = 'Ab3+C4+F4 Bb3+Db4+F4 G3+C4+E4 Ab3+C4+F4 Ab3+Db4+F4 Bb3+Db4+F4 G3+Bb3+Db4 G3+C4+E4', mitte = 'Ab3+C4+Eb4 G3+Bb3+Eb4 Ab3+C4+F4 Ab3+Db4+F4 Ab3+C4+Eb4 Bb3+Db4+F4 G3+C4+E4 G3+C4+E4';
  const arie = 'C5:2.5 Db5:.5 C5:.8 r:.2 | F5:2.5 Eb5:.5 Db5:.8 r:.2 | E5:1.5 G5:.5 C5:1.6 r:.4 | Ab4:3 r:1 | F5:1.5 Ab5:.5 Db5:1.6 r:.4 | Db5:1 F5:1 Bb4:1.6 r:.4 | Bb4:1 Db5:1 G5:1 F5:.6 r:.4 | E5:2.6 r:1.4 |';
  const redet = 'C5:1 Eb5:1 Ab5:1.6 r:.4 | G5:1 Eb5:1 Bb4:1.6 r:.4 | Ab4:1 C5:1 F5:1.6 r:.4 | Db5:1 F5:1 Ab4:1.6 r:.4 | C5:1 Eb5:1 Ab4:1.6 r:.4 | Bb4:1 Db5:1 F5:1.6 r:.4 | E5:1 C5:1 G4:1.6 r:.4 | C5:2 r:2 |';
  String schreitet(String s) => [for (final t in s.split('|')) switch (t.trim().split(' ')) { [final a, final b] => '$a:1.4 r:.1 $b:.5 $a:.8 r:.2 $b:.8 r:.2 |', _ => '' }].join(' ');
  final bass = schreitet('F2 C3 | Bb2 F3 | C3 G2 | F2 C3 | Db3 Ab2 | Bb2 F2 | G2 Db3 | C3 G2'), bassMitte = schreitet('Ab2 Eb3 | Eb3 Bb2 | F2 C3 | Db3 Ab2 | Ab2 Eb3 | Bb2 F2 | C3 G2 | C3 G2');
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12, locker: 0.007)
    ..spiele(bass, v: 0.46)
    ..spiele(bass, takt: 9, v: 0.48)
    ..spiele(bassMitte, takt: 17, v: 0.46)
    ..spiele(geht('F2 - | Bb2 - | C3 - | F2 - | Db3 - | Bb2 - | G2 - | C3 -'), takt: 25, v: 0.38)
    ..spiele(bass, takt: 33, v: 0.52);
  p.stimme('harfe', klang: harfe, pegel: -25, hall: 0.3, lage: -0.3, locker: 0.01)
    ..zerlege(akk, '01212121', v: 0.36)
    ..zerlege(akk, '01212121', takt: 9, v: 0.36)
    ..zerlege(mitte, '01232123', takt: 17, v: 0.36)
    ..zerlege(akk, '0...1...', takt: 25, v: 0.3)
    ..zerlege(akk, '01232123', takt: 33, v: 0.4);
  p.stimme('aurora', linie: LinienArt.summen, pegel: -20, hall: 0.34, lage: -0.05, locker: 0.02)
    ..spiele(arie, takt: 9, v: 0.52)
    ..spiele(arie, takt: 33, v: 0.56);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.26, lage: -0.25, locker: 0.014)
    ..spiele(arie, v: 0.42)
    ..spiele(arie, takt: 33, um: 12, v: 0.38);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.24, lage: 0.12, locker: 0.014).spiele(redet, takt: 17, v: 0.48);
  // Hinter dem Vorhang.
  p.stimme('bettina', klang: chorAh, pegel: -27.5, hall: 0.44, lage: 0.45, locker: 0.02, kette: [() => Filter.tief(2600)])
    ..spiele('r:2 C6:1.6 r:.4 | r:12 | r:2 C6:1.6 r:.4 |', takt: 12, v: 0.4)
    ..spiele('r:2 C6:1.8 r:.2 | r:12 | r:2 C6:1.8 r:.2 |', takt: 24, v: 0.36)
    ..spiele('r:2 C6:1.6 r:.4 | r:12 | r:2 C6:1.6 r:.4 |', takt: 36, v: 0.44);
  // Und jemand schlägt eine Karte nach der anderen auf den Tisch.
  p.stimme('karten', klang: randschlag, pegel: -31, hall: 0.14, lage: 0.35, locker: 0.01).muster('5..3..4.', takt: 9, anzahl: 16);

  // --- Spannung: Die Tasse ist noch voll ---
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -24, hall: 0.28, lage: 0.12, locker: 0.014)
    ..spiele('F3:3.6 r:.4 | F3:3.6 r:.4 | E3:3.6 r:.4 | F3:3.6 r:.4 | Db3:3.6 r:.4 | Bb2:3.6 r:.4 | Db3:3.6 r:.4 | C3:2.8 r:1.2 |', takt: 9, v: 0.42)
    ..spiele('Ab3:3.6 r:.4 | G3:3.6 r:.4 | F3:3.6 r:.4 | F3:3.6 r:.4 | Eb3:3.6 r:.4 | Db3:3.6 r:.4 | C3:3.6 r:.4 | C3:2.8 r:1.2 |', takt: 17, v: 0.42)
    // Die vier Töne: f, as, e, c.
    ..spiele('F3:3.6 r:.4 | F3:3.6 r:.4 | E3:3.6 r:.4 | Ab3:3.6 r:.4 | Ab3:3.6 r:.4 | F3:3.6 r:.4 | G3:3.6 r:.4 | E3:2 C3:1 r:1 |', takt: 25, v: 0.48)
    ..spiele('F3:3.6 r:.4 | F3:3.6 r:.4 | E3:3.6 r:.4 | F3:3.6 r:.4 | Db3:3.6 r:.4 | Bb2:3.6 r:.4 | Db3:3.6 r:.4 | C3:2.8 r:1.2 |', takt: 33, v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -28, hall: 0.3, lage: -0.35)
    ..spiele('Ab4:4 | Bb4:4 | C5:4 | Ab4:4 | Ab4:4 | Bb4:4 | Bb4:4 | C5:3 r:1 |', v: 0.32)
    ..spiele('Eb5:4 | Eb5:4 | F5:4 | F5:4 | Eb5:4 | F5:4 | E5:4 | E5:3 r:1 |', takt: 17, v: 0.36)
    ..spiele('C5:4 | Db5:4 | C5:4 | C5:4 | Db5:4 | Db5:4 | Db5:4 | C5:3 r:1 |', takt: 25, v: 0.42)
    ..spiele('F5:4 | F5:4 | G5:4 | F5:4 | F5:4 | F5:4 | G5:4 | G5:3 r:1 |', takt: 33, v: 0.42);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -26, hall: 0.08, locker: 0)
    ..muster('8.......', takt: 9, anzahl: 16, dauer: 0.5)
    ..muster('8.7.....', takt: 25, anzahl: 16, dauer: 0.45);
  p.stimme('zeiger', klang: uhrtick, stamm: 'spannung', pegel: -33, hall: 0.12, lage: 0.4, locker: 0).muster('5.3.4.3.', anzahl: 40);
  return p;
}
