import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Silvester auf der Tannenhöhe. Alles, was in dreißig Kapiteln halb geblieben
// ist, bekommt hier seine zweite Hälfte: Heddas Pausenzeichen, das Lied aus dem
// Nachtzug und zuletzt die Titelmusik.

/// Ein Griff aus drei Tönen, über einen Takt gewiegt.
String _wiege(String griffe) => '${[
      for (final g in griffe.split(' '))
        if (g.split('+') case [final a, final b, final c]) '$a:1 $b:.5 $c:1 $b:.5 $c:1',
    ].join(' | ')} |';

/// „Hundert Stühle“, G-Dur: Ein Klavier zählt Stühle. Dann kommen sie herauf,
/// immer zwei in einer Gondel, und jedes Paar hat zwei Takte Zeit, sich zu
/// begrüßen. Am Ende reden alle auf einmal, und keiner hat etwas gesagt.
Partitur hundertStuehle() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 52, raum: Raum.saal, samen: 1941, glanz: 0.8);
  const akk = 'G3+B3+D4 F#3+A3+D4 E3+G3+B3 C3+G3+E4 B2+G3+D4 A2+E3+C4 C3+G3+E4 D3+A3+C4';
  const tief = 'G2:1.5 G2:.5 D2:1 r:1 | F#2:1.5 F#2:.5 D2:1 r:1 | E2:1.5 E2:.5 B1:1 r:1 | C2:1.5 C2:.5 G2:1 r:1 | B1:1.5 B1:.5 G2:1 r:1 | A1:1.5 A1:.5 E2:1 r:1 | C2:1.5 C2:.5 G2:1 r:1 | D2:1.5 D2:.5 A2:1 r:1 |';
  final kl = p.stimme('klavier', klang: filzklavier, pegel: -22.5, hall: 0.24, lage: -0.1, locker: 0.008);
  for (var t = 1; t <= 41; t += 8) {
    kl.zerlege(akk, t < 33 ? '0.2.1.2.' : '01212012', takt: t, v: 0.36 + t / 500);
  }
  kl.zerlege('G3+B3+D4 F#3+A3+D4 E3+G3+B3 D3+A3+C4', '0.2.1.2.', takt: 49, v: 0.32);
  final bass = p.stimme('bass', klang: pizzicato, pegel: -23, hall: 0.16, lage: 0.04, locker: 0.008);
  for (var t = 5; t <= 37; t += 8) {
    bass.spiele(tief, takt: t - 4 < 5 ? 5 : t, v: 0.5 + t / 400);
  }
  bass.spiele('G2:2 D2:2 | F#2:2 D2:2 | E2:2 B1:2 | C2:2 G2:2 |', takt: 45, v: 0.46);

  // Die erste Fahrt: sehr gerade, sehr trocken, und eine, die Wert auf Kommas legt.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -22.5, hall: 0.3, lage: -0.5, locker: 0.014)
    ..spiele('D3:1 G3:1 B3:1.5 A3:.5 | F#3:2 r:2 | r:4 | r:4 |', takt: 5, v: 0.54)
    ..spiele('D3:1 G3:1 B3:1.5 A3:.5 | A3:1 F#3:1 D3:2 | E3:1 G3:1 B3:2 | C4:1 B3:1 A3:1 G3:1 |', takt: 37, v: 0.5);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -22.5, hall: 0.36, lage: 0.45, locker: 0.016)
    ..spiele('r:4 | r:4 | E5:1 B4:.5 G4:.5 B4:2 | C5:1.5 B4:.5 A4:1 r:1 |', takt: 5, v: 0.5)
    ..spiele('B4:1 D5:1 G5:2 | F#5:1.5 E5:.5 D5:2 | B4:1 E5:1 G5:1.5 F#5:.5 | E5:3 r:1 |', takt: 37, v: 0.5);
  // Die zweite: Er hält die Tür auf, sie stolpert hinein.
  p.stimme('gitarre', klang: twanggitarre, pegel: -23, hall: 0.3, lage: -0.38, locker: 0.012)
    ..spiele('B2:1 D3:1 G3:2 | A2:1 C3:1 E3:2 | r:4 | r:4 |', takt: 9, v: 0.56)
    ..spiele('B2:1.5 D3:.5 G3:2 | A2:1.5 C3:.5 E3:2 | C3:1.5 E3:.5 G3:2 | D3:1.5 A3:.5 C4:2 |', takt: 41, v: 0.5);
  p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.42, lage: 0.52, locker: 0.01)
    ..spiele('r:4 | r:4 | G5:.5 E5:.5 C5:.5 E5:.5 G5:.5 C6:1 r:.5 | A5:.5 F#5:.5 D5:.5 F#5:.5 A5:2 |', takt: 9, v: 0.44)
    ..spiele('D6:.5 B5:.5 G5:.5 B5:.5 D6:2 | C6:.5 A5:.5 E5:.5 A5:.5 C6:2 | G5:.5 E5:.5 C5:.5 E5:.5 G5:.5 C6:1.5 | A5:.5 F#5:.5 D5:.5 F#5:.5 A5:2 |', takt: 41, v: 0.44);
  // Die dritte bleibt in der Mitte stehen, und sie reden trotzdem.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.3, lage: 0.36, locker: 0.014)
    ..spiele('r:.5 D4:.5 G4:.5 B4:.5 D5:1.5 B4:.5 | A4:1 F#4:1 r:2 | r:4 | r:2 E4:.5 G4:.5 C5:1 |', takt: 13, v: 0.54)
    ..spiele('r:.5 D4:.5 G4:.5 B4:.5 D5:1.5 B4:.5 | A4:1 F#4:1 D4:2 | r:.5 E4:.5 G4:.5 B4:.5 E5:2 | D5:1 C5:1 G4:2 |', takt: 37, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.34, lage: -0.3, locker: 0.02)
    ..spiele('r:4 | r:2 D3:1 F#3:1 | E3:1.5 G3:.5 B3:2 | C4:1 B3:1 G3:2 |', takt: 13, v: 0.52)
    ..spiele('G2:4 | F#2:4 | E2:4 | C3:4 | B2:4 | A2:4 | C3:4 | D3:4 |', takt: 37, v: 0.42);
  // Die vierte: breit wie ein Schrank, und eine, die mitschreibt.
  p.stimme('harmonium', klang: harmonium, pegel: -26, hall: 0.3, lage: -0.45, locker: 0.014)
    ..spiele('B2+G3:4 | A2+E3+C4:4 | r:4 | r:4 |', takt: 17, v: 0.44)
    ..begleite('G3+B3+D4 F#3+A3+D4 E3+G3+B3 E3+G3+C4 D3+G3+B3 E3+A3+C4 E3+G3+C4 F#3+A3+C4', const ['0:3.8@.4'], takt: 37, v: 0.4);
  p.stimme('tasten', klang: schreibtaste, pegel: -31, hall: 0.2, lage: 0.55, locker: 0.006)
    ..muster('..6.66.6.66.6...', takt: 19, anzahl: 2)
    ..muster('6.66.6..6.66.66.', takt: 25, anzahl: 2)
    ..muster('..6.6...6.66....', takt: 41, anzahl: 4);
  // Die fünfte: ein Walzer, der sich in den Viervierteltakt verlaufen hat.
  p.stimme('akkordeon', klang: akkordeon, pegel: -24, hall: 0.26, lage: 0.4, locker: 0.012)
    ..spiele('D4+G4+B4:1.5 D4+G4+B4:1.5 E4+G4+C5:1 | D4+F#4+A4:3 r:1 | r:4 | r:4 |', takt: 21, v: 0.5)
    ..spiele('E4+G4+B4:1.5 E4+G4+B4:1.5 D4+G4+B4:1 | E4+G4+C5:3 r:1 | D4+G4+B4:3 r:1 | E4+A4+C5:3 r:1 |', takt: 39, v: 0.44);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -24.5, hall: 0.36, lage: -0.25, locker: 0.014, kette: [() => Filter.hoch(280), () => Filter.hochRegal(5000, -6)])
    ..spiele('r:4 | r:4 | r:1 E4:.5 G4:.5 B4:2 | r:1 E4:.5 G4:.5 C5:1.5 B4:.5 |', takt: 21, v: 0.5)
    ..spiele('G4:4 | A4:4 | B4:4 | C5:3 r:1 | B4:4 | A4:4 | G4:4 | A4:3 r:1 |', takt: 37, v: 0.4);
  // Die sechste zählt laut mit. Danach ist es im Foyer nicht mehr leer.
  p.stimme('spieluhr', klang: spieluhr, pegel: -26, hall: 0.4, lage: 0.2, locker: 0.006)
    .spiele('B4:.5 B4:.5 B4:.5 B4:.5 D5:1 r:1 | C5:.5 C5:.5 C5:.5 C5:.5 E5:1 r:1 | E5:.5 E5:.5 E5:.5 E5:.5 G5:1 r:1 | F#5:.5 F#5:.5 A5:.5 F#5:.5 D5:2 |', takt: 29, v: 0.46);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26.5, hall: 0.4, lage: 0.0)
    ..begleite('G3+D4+B4 F#3+D4+A4 G3+E4+B4 G3+E4+C5 G3+D4+B4 A3+E4+C5 G3+E4+C5 A3+D4+F#4', const ['0:3.9@.34'], takt: 29, v: 0.36)
    ..begleite('G3+D4+B4 F#3+D4+A4 G3+E4+B4 G3+E4+C5 G3+D4+B4 A3+E4+C5 G3+E4+C5 A3+D4+F#4', const ['0:3.9@.4'], takt: 37, v: 0.42);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.12, lage: 0.15, locker: 0.005)
    ..muster('..5...5.', takt: 13, anzahl: 16)
    ..muster('..6...65', takt: 29, anzahl: 16);
  p.stimme('kreis', klang: besenKreis, pegel: -33, hall: 0.12, lage: 0.2, locker: 0.006).muster('5...5...', takt: 21, anzahl: 24, dauer: 1.6);
  // Die Uhr im Foyer. Sie geht fünf Sekunden nach, und am Ende hört man es.
  p.stimme('uhr', klang: uhrtick, pegel: -34, hall: 0.4, lage: 0.5, locker: 0)
    ..muster('5...4...', anzahl: 12)
    ..muster('5...4...', takt: 45, anzahl: 8);
  return p;
}

/// „Fünf Leitungen“, d-Moll: Die Vermittlung hat fünf Buchsen, und an jeder
/// spricht jemand anders. Zwischen ihnen klingelt das Vibraphon. Am Ende leuchtet
/// die sechste, und da nimmt keiner ab.
Partitur fuenfLeitungen() {
  final p = Partitur(tempo: 108, zaehler: 4, takte: 48, swing: 0.57, raum: Raum.zimmer, samen: 1943, glanz: 0.6);
  const akk = 'F3+A3+D4 F3+A3+C4 F3+Bb3+D4 E3+G3+C#4 F3+A3+D4 G3+Bb3+D4 F3+Bb3+D4 E3+A3+C#4';
  const gang = 'D2:1.5 A2:.5 D3:1 C3:1 | A2:1.5 E2:.5 F2:1 A2:1 | Bb2:1.5 F2:.5 D2:1 F2:1 | A2:1.5 E2:.5 C#2:1 E2:1 | D2:1.5 A2:.5 D3:1 A2:1 | G2:1.5 D2:.5 Bb1:1 D2:1 | Bb1:1.5 F2:.5 Bb2:1 G2:1 | A2:1.5 E2:.5 A1:1 C#2:1 |';
  final bass = p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08, locker: 0.007);
  final ep = p.stimme('epiano', klang: epiano, pegel: -25, hall: 0.24, lage: -0.22, locker: 0.01, nach: (b) => b.tremolo(4.1, 0.35));
  for (var t = 1; t <= 33; t += 8) {
    bass.spiele(gang, takt: t, v: 0.56 + t / 500);
    ep.begleite(akk, const ['.5:1@.4 2.5:1@.36', '1:.8@.38 3:.8@.34'], takt: t, v: 0.4);
  }
  // Es klingelt: kurz, kurz, lang. Dann nimmt jemand ab.
  final ruf = p.stimme('ruf', klang: vibraphon, pegel: -26, hall: 0.3, lage: 0.3, locker: 0.002, nach: (b) => b.tremolo(6, 0.3));
  for (final (t, hoch) in const [(1, 'D5'), (9, 'F5'), (17, 'A4'), (25, 'E5'), (33, 'G5')]) {
    ruf.spiele('$hoch:.25 A5:.25 $hoch:.25 A5:.25 r:1 $hoch:.25 A5:.25 $hoch:.25 A5:.25 r:1 |', takt: t, v: 0.5);
  }
  // Leitung eins ist nett, zwei ist müde, drei hat ein Akkordeon in der Küche,
  // vier kennt die Hausordnung, und fünf flüstert.
  p.stimme('eins', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.26, lage: -0.42, locker: 0.014).spiele(
      'r:1 A4:.5 D5:.5 F5:1.5 E5:.5 | D5:1 Bb4:1 F4:2 | r:.5 E4:.5 G4:.5 A4:.5 C#5:2 | r:1 D5:.5 A4:.5 F4:2 | r:.5 G4:.5 Bb4:.5 D5:.5 G5:1.5 F5:.5 | D5:2 Bb4:2 | A4:3 r:1 |',
      takt: 2,
      v: 0.52);
  p.stimme('zwei', linie: LinienArt.trompete, pegel: -23.5, hall: 0.34, lage: 0.15, locker: 0.02, kette: [() => Filter.hoch(320), () => Filter.hochRegal(4800, -7)]).spiele(
      'r:2 C5:1.5 A4:.5 | Bb4:3 r:1 | r:1 G4:1 E4:2 | r:2 F4:1 A4:1 | Bb4:2 G4:2 | r:1 D4:1 F4:2 | E4:3 r:1 |',
      takt: 10,
      v: 0.5);
  p.stimme('drei', klang: akkordeon, pegel: -23.5, hall: 0.24, lage: -0.3, locker: 0.012).spiele(
      'F4+A4+C5:1 r:.5 F4+A4+C5:.5 F4+A4+D5:1 r:1 | F4+Bb4+D5:2 D4+F4+Bb4:1 r:1 | E4+G4+C#5:1 r:.5 E4+G4+C#5:.5 G4+A4+E5:1 r:1 | F4+A4+D5:3 r:1 | G4+Bb4+D5:1 r:.5 G4+Bb4+D5:.5 G4+Bb4+F5:1 r:1 | F4+Bb4+D5:2 G4+Bb4+D5:1 r:1 | E4+A4+C#5:3 r:1 |',
      takt: 18,
      v: 0.5);
  p.stimme('vier', linie: LinienArt.fagott, pegel: -22, hall: 0.24, lage: 0.4, locker: 0.012).spiele(
      'C3:.5 F3:.5 A3:.5 F3:.5 C4:1 A3:1 | Bb3:.5 F3:.5 D3:.5 F3:.5 Bb3:2 | A3:.5 E3:.5 C#3:.5 E3:.5 A3:1 G3:1 | F3:1 D3:1 r:2 | G3:.5 D3:.5 Bb2:.5 D3:.5 G3:1 F3:1 | D3:.5 F3:.5 Bb3:1 F3:2 | E3:1 A3:1 C#4:2 |',
      takt: 26,
      v: 0.54);
  p.stimme('fuenf', linie: LinienArt.altflote, pegel: -22.5, hall: 0.4, lage: -0.1, locker: 0.02).spiele(
      'r:1 C5:1 F5:2 | D5:4 | r:1 A4:1 E5:2 | D5:4 | r:1 D5:1 G5:2 | F5:2 D5:2 | C#5:3 r:1 |',
      takt: 34,
      v: 0.48);
  p.stimme('besen', klang: besenKreis, pegel: -31, hall: 0.1, lage: 0.2, locker: 0.005).muster('6.5.6.5.', anzahl: 40, dauer: 0.8);
  p.stimme('fuss', klang: hihatFuss, pegel: -35, hall: 0.08, lage: 0.3, locker: 0.003).muster('..5...5.', takt: 5, anzahl: 36);
  // Der Stöpsel, wenn umgesteckt wird.
  p.stimme('stoepsel', klang: randschlag, pegel: -30, hall: 0.2, lage: 0.5, locker: 0.004)
    ..muster('......57', takt: 8)
    ..muster('......57', takt: 16)
    ..muster('......57', takt: 24)
    ..muster('......57', takt: 32)
    ..muster('......57', takt: 40);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27.5, hall: 0.4)
    ..begleite('F3+A3+D4 F3+A3+C4 F3+Bb3+D4 E3+G3+C#4 F3+A3+D4 G3+Bb3+D4 F3+Bb3+D4 E3+A3+C#4', const ['0:3.9@.32'], takt: 25, v: 0.34)
    ..begleite('F3+A3+D4 F3+A3+C4 F3+Bb3+D4 E3+G3+C#4 F3+A3+D4 G3+Bb3+D4 F3+Bb3+D4 E3+A3+C#4', const ['0:3.9@.38'], takt: 33, v: 0.4)
    ..spiele('D3+A3+F4:4 | D3+A3+E4:4 | D3+Bb3+F4:4 | D3+Bb3+G4:4 | D3+A3+F4:4 | D3+A3+E4:4 | C#3+G3+E4:4 | C#3+A3+E4:3 r:1 |', takt: 41, v: 0.36);
  // Leitung sechs.
  p.stimme('sechs', klang: glas, pegel: -24, hall: 0.55, lage: 0.0, locker: 0.004)
    .spiele('D5:.25 A5:.25 D5:.25 A5:.25 r:3 | r:4 | D5:.25 A5:.25 D5:.25 A5:.25 r:3 | r:4 | D5:.25 A5:.25 D5:.25 A5:.25 r:3 | r:4 | r:4 | r:4 |', takt: 41, v: 0.46);
  p.stimme('tiefbass', klang: kontrabass, pegel: -24, hall: 0.12, locker: 0.01).spiele('D2:4 | r:4 | Bb1:4 | r:4 | D2:4 | r:4 | A1:4 | r:4 |', takt: 41, v: 0.5);
  p.stimme('zeiger', klang: uhrtick, pegel: -33, hall: 0.3, lage: 0.35, locker: 0).muster('5.4.5.4.', takt: 41, anzahl: 8);
  return p;
}

/// „Nachdenken“: Die Gondel steht genau in der Mitte. Eine Harfe pendelt von
/// links nach rechts, ein Cello überlegt, und der Wind hält einen Ton. Einmal
/// läuten heißt hinunter, zweimal heißt herauf.
Partitur nachdenken() {
  final p = Partitur(tempo: 63, zaehler: 3, takte: 48, raum: Raum.gewoelbe, samen: 1945, glanz: 1.2);
  const akk = ['G2 D3 B3', 'F#3 B3 D4', 'F#2 D3 A3', 'F#3 A3 D4', 'E2 B2 G3', 'D3 G3 B3', 'A2 E3 B3', 'D3 G3 A3'];
  final links = p.stimme('harfe_links', klang: harfe, pegel: -24, hall: 0.34, lage: -0.62, locker: 0.012), rechts = p.stimme('harfe_rechts', klang: harfe, pegel: -24, hall: 0.34, lage: 0.62, locker: 0.012);
  for (var t = 1; t <= 48; t++) {
    final [a, b, c] = akk[(t - 1) % 8].split(' ');
    (t.isOdd ? links : rechts).spiele('$a:1 $b:1 $c:1 |', takt: t, v: 0.4 - (t > 40 ? 0.012 * (t - 40) : 0), laenge: 2.2);
  }
  p.stimme('seil', klang: gedaempfteStreicher, pegel: -28, hall: 0.5, lage: 0.0)
    ..spiele('D4+A4:3 | D4+A4:3 | D4+A4:3 | D4+A4:3 | D4+G4:3 | D4+G4:3 | D4+A4:3 | D4+A4:3 |', takt: 9, v: 0.34)
    ..spiele('D4+B4:3 | D4+B4:3 | D4+A4:3 | D4+A4:3 | E4+B4:3 | E4+B4:3 | E4+A4:3 | D4+A4:3 |', takt: 17, v: 0.38)
    ..spiele('G3+D4+B4:3 | G3+D4+B4:3 | F#3+D4+A4:3 | F#3+D4+A4:3 | E3+B3+G4:3 | E3+B3+G4:3 | E3+B3+A4:3 | D3+A3+G4:3 |', takt: 25, v: 0.44)
    ..spiele('D4+B4:3 | D4+B4:3 | D4+A4:3 | D4+A4:3 | D4+G4:3 | D4+G4:3 | D4+A4:3 | D4+A4:3 |', takt: 33, v: 0.34);
  // Sie fängt immer wieder an, und immer ein Stück weiter oben.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.4, lage: -0.08, locker: 0.025)
    ..spiele('r:3 | r:1 D3:1 B3:1 | A3:3 | r:3 | r:1 E3:1 B3:1 | G3:3 | r:1 A3:.5 G3:.5 E3:1 | D3:3 |', takt: 9, v: 0.5)
    ..spiele('r:1 D3:1 B3:1 | D4:2 C#4:1 | A3:3 | r:1 F#3:1 A3:1 | B3:2 G3:1 | E3:3 | A3:1 B3:1 E4:1 | D4:3 |', takt: 17, v: 0.54)
    ..spiele('B3:1 D4:1 F#4:1 | G4:2 F#4:1 | D4:1 A3:2 | r:1 A3:1 D4:1 | E4:2 D4:1 | B3:2 G3:1 | A3:1 B3:1 D4:1 | E4:3 |', takt: 25, v: 0.58)
    ..spiele('D4:3 | B3:3 | A3:3 | r:3 | r:1 E3:1 B3:1 | G3:3 | A3:3 | r:3 |', takt: 33, v: 0.46);
  // Rosi hört am anderen Ende zu.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.5, lage: 0.4, locker: 0.025)
    ..spiele('r:3 | r:3 | r:3 | r:1 A4:1 D5:1 | r:3 | r:1 B4:1 G4:1 | r:3 | r:1 A4:2 |', takt: 17, v: 0.42)
    ..spiele('r:3 | r:3 | r:1 F#5:1 D5:1 | A4:3 | r:3 | r:1 G5:1 E5:1 | D5:3 | r:3 |', takt: 25, v: 0.46);
  p.stimme('glas', klang: glas, pegel: -28, hall: 0.6, lage: 0.2, locker: 0.01)
    ..spiele('r:3 | r:2 B5:1 | r:3 | r:2 A5:1 | r:3 | r:2 G5:1 | r:3 | r:2 A5:1 |', v: 0.34)
    ..spiele('r:3 | r:2 D6:1 | r:3 | r:2 A5:1 | r:3 | r:2 B5:1 | r:3 | r:3 |', takt: 33, v: 0.34);
  p.stimme('bass', klang: bassStreicher, pegel: -27, hall: 0.3, lage: 0.05).spiele('G2:6 | F#2:6 | E2:6 | A2:6 |'.replaceAll(':6 |', ':3 | r:3 |'), takt: 25, v: 0.42);
  // Einmal. Und nach einer langen Weile zweimal.
  p.stimme('glocke', klang: spieluhr, pegel: -27, hall: 0.55, lage: 0.1, locker: 0.004)
    ..spiele('D6:3 |', takt: 41, v: 0.5)
    ..spiele('D6:1 D6:2 |', takt: 46, v: 0.5);
  return p;
}

/// „Danach“, F-Dur. C, A, F, E: Weiter als bis dahin hat Hedda ihr Pausenzeichen
/// nie spielen lassen. Rosi hat die zwei Takte, die fehlen, fünfundsechzig Jahre
/// lang gepfiffen. Hier stehen sie zum ersten Mal hintereinander, und dann
/// schläft einer nach dem anderen ein.
Partitur danach() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 48, raum: Raum.saal, samen: 1947, glanz: 1);
  const weise = 'C5:1 A5:1 F5:1 E5:1 | F5:.5 G5:.5 A5:1 C6:2 | Bb5:.5 G5:.5 E5:1 F5:2 | r:4 |';
  const akk = 'A3+C4+E4 A3+C4+F4 Bb3+C4+E4 A3+C4+F4', akkB = 'A3+D4+F4 G3+C4+E4 G3+Bb3+D4 F3+A3+C4 Bb3+D4+F4 A3+C4+F4 G3+Bb3+D4 G3+Bb3+E4';
  const tief = 'F2:3 r:1 | D2:3 r:1 | G2:1 C2:3 | F2:3 r:1 |', tiefB = 'D2:3 r:1 | C2:3 r:1 | Bb1:3 r:1 | F2:3 r:1 | Bb1:3 r:1 | A1:3 r:1 | G1:3 r:1 | C2:3 r:1 |';
  final kl = p.stimme('klavier', klang: filzklavier, pegel: -22.5, hall: 0.36, lage: -0.16, locker: 0.016);
  for (final t in const [1, 5, 9, 21, 25, 37, 41]) {
    kl.spiele(_wiege(akk), takt: t, v: t > 30 ? 0.26 : 0.32);
  }
  kl
    ..spiele(_wiege(akkB), takt: 13, v: 0.32)
    ..spiele('Bb2+F3+D4:4@.3 | A2+F3+C4:4@.3 | G2+D3+Bb3:4@.3 | C3+G3+Bb3:4@.3 | D3+A3+F4:4@.3 | Bb2+F3+D4:4@.3 | G2+D3+Bb3:4@.28 | C3+Bb3+E4:4@.28 |', takt: 29, v: 0.3)
    ..spiele('A3+C4+E4:4@.26 | A3+C4+F4:4@.24 | Bb3+C4+E4:4@.22 | F3+A3+C4:4@.22 |', takt: 45, v: 0.24);
  final bass = p.stimme('bass', klang: pizzicato, pegel: -24.5, hall: 0.2, lage: 0.04, locker: 0.01);
  for (final t in const [5, 9, 21, 25]) {
    bass.spiele(tief, takt: t, v: 0.42);
  }
  bass
    ..spiele(tiefB, takt: 13, v: 0.42)
    ..spiele(tief, takt: 37, v: 0.34);
  // Zuerst mit einem Finger, als müsste sie die Töne erst suchen.
  p.stimme('finger', klang: filzklavier, pegel: -21.5, hall: 0.4, lage: 0.14, locker: 0.02)
    ..spiele(weise, takt: 5, v: 0.42)
    ..spiele('r:4 | r:4 | r:4 | r:2 C5:.5 F5:.5 A5:1 |', takt: 9, v: 0.34);
  // Hedda hört genau zu. Marlies fragt etwas dazwischen.
  p.stimme('hedda', linie: LinienArt.altflote, pegel: -21, hall: 0.42, lage: -0.36, locker: 0.02)
    ..spiele(weise, takt: 9, v: 0.48)
    ..spiele(weise, takt: 21, v: 0.5)
    ..spiele('C5:1 A5:1 F5:1 E5:1 | F5:.5 G5:.5 A5:1 C6:2 | Bb5:.5 G5:.5 E5:1 F5:2 | F5:4 |', takt: 25, v: 0.52);
  p.stimme('marlies', linie: LinienArt.klarinette, pegel: -22, hall: 0.38, lage: 0.36, locker: 0.018)
    ..spiele('r:4 | r:4 | r:4 | r:.5 F4:.5 A4:.5 C5:.5 F4:2 |', takt: 9, v: 0.44)
    ..spiele('A4:1 C5:1 A4:1 G4:1 | A4:.5 Bb4:.5 C5:1 F5:2 | D5:.5 Bb4:.5 G4:1 A4:2 | r:4 |', takt: 21, v: 0.46)
    ..spiele('A4:1 C5:1 A4:1 G4:1 | A4:.5 Bb4:.5 C5:1 F5:2 | D5:.5 Bb4:.5 G4:1 A4:2 | A4:4 |', takt: 25, v: 0.48);
  p.stimme('rosi', linie: LinienArt.geige, pegel: -23.5, hall: 0.46, lage: 0.05, locker: 0.022).spiele(
      'F4:2 C5:2 | D5:2 F5:2 | G5:2 Bb5:1 A5:1 | A5:4 |', takt: 25, v: 0.44);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.4, lage: -0.05, locker: 0.022)
    ..spiele('D3:1 F3:1 A3:2 | G3:1 E3:1 C3:2 | D3:1 G3:1 Bb3:2 | A3:3 r:1 | D4:1.5 C4:.5 Bb3:2 | C4:1.5 Bb3:.5 A3:2 | Bb3:1 A3:1 G3:1 D3:1 | E3:3 r:1 |', takt: 13, v: 0.5)
    ..spiele('F3:4 | D3:4 | G3:2 C3:2 | F3:4 | F3:4 | D3:4 | G3:2 C3:2 | F3:4 |', takt: 21, v: 0.4);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27.5, hall: 0.46)
    ..begleite('F3+C4+A4 F3+D4+A4 G3+D4+Bb4/G3+C4+Bb4 F3+C4+A4', const ['0:3.9@.32'], takt: 21, v: 0.34)
    ..begleite('F3+C4+A4 F3+D4+A4 G3+D4+Bb4/G3+C4+Bb4 F3+C4+A4', const ['0:3.9@.38'], takt: 25, v: 0.4)
    ..spiele('D3+Bb3+F4:4 | C3+A3+F4:4 | D3+Bb3+G4:4 | C3+Bb3+E4:4 | D3+A3+F4:4 | D3+Bb3+F4:4 | D3+Bb3+G4:4 | C3+G3+E4:4 |', takt: 29, v: 0.34);
  // Das Nachtradio läuft noch, irgendwo, sehr leise. Es sagt nichts mehr.
  p.stimme('radio', linie: LinienArt.trompete, pegel: -27, hall: 0.55, lage: 0.5, locker: 0.02, kette: [() => Filter.hoch(420), () => Filter.tief(2600)]).spiele(
      'r:1 D4:.5 F4:.5 Bb4:2 | A4:3 r:1 | r:1 G4:.5 Bb4:.5 D5:2 | C5:3 r:1 | r:1 A4:.5 D5:.5 F5:2 | D5:3 r:1 | r:1 Bb4:.5 A4:.5 G4:2 | E4:3 r:1 |',
      takt: 29,
      v: 0.42);
  // Und zuletzt die Spieldose, die niemand mehr aufzieht.
  p.stimme('dose', klang: celesta, pegel: -26, hall: 0.55, lage: 0.22, locker: 0.014)
    ..spiele('r:4 | r:4 | r:4 | r:2 A5:1 C6:1 |', v: 0.3)
    ..spiele(weise, takt: 37, v: 0.36)
    ..spiele('C5:1 A5:1 F5:1 E5:1 | F5:.5 G5:.5 A5:1 C6:2 | r:4 | r:4 |', takt: 41, v: 0.3);
  p.stimme('uhr', klang: randschlag, pegel: -37, hall: 0.4, lage: 0.5, locker: 0.002).muster('4...3...4...3...', anzahl: 48);
  return p;
}

/// „Ganz“: die Titelmusik der großen Geschichte, und niemand kommt mehr zu
/// spät. Links fängt an, rechts sagt, wie es weitergeht. Danach gehen alle noch
/// einmal vorbei: Rosis Weise, das Lied aus dem Nachtzug mit seiner zweiten
/// Strophe, die acht Töne des Nachtradios. Zum Schluss fragt links etwas Neues.
Partitur ganz() {
  final p = Partitur(tempo: 82, zaehler: 4, takte: 72, raum: Raum.saal, samen: 1949, glanz: 1.2);

  // A (1): Das Blatt, von beiden Seiten gelesen.
  p.stimme('links', klang: pedalklavier, pegel: -22, hall: 0.3, lage: -0.55, locker: 0.012)
    ..spiele('D4:.5 F#4:1.5 r:2 | D4:.5 F#4:1.5 r:2 | D4:.5 F#4:.5 A4:1 r:2 | E4:.5 G4:1.5 r:2 | D4:.5 F#4:1.5 r:2 | B3:.5 D4:1.5 r:2 | E4:.5 G4:1.5 r:2 | A3:.5 C#4:.5 E4:1 r:2 |', v: 0.54)
    ..spiele('D4:.5 F#4:.5 C#5:3 | A4:4 | D4:.5 F#4:.5 A4:3 | B4:2 A4:2 | D4:.5 F#4:.5 C#5:3 | D5:4 | E4:.5 G4:.5 B4:3 | A4:4 |', takt: 57, v: 0.46)
    // Und noch etwas. Das hat sie noch nie gefragt.
    ..spiele('r:4 | r:4 | r:4 | r:4 | D4:.5 F#4:3.5 | r:4 | A4:.5 B4:3.5 | r:4 |', takt: 65, v: 0.42);
  p.stimme('rechts', klang: celesta, pegel: -24, hall: 0.5, lage: 0.55, locker: 0.012)
    ..spiele('r:2 C#5:.5 A4:1.5 | r:2 D5:.5 A4:1.5 | r:2 C#5:.5 F#5:1.5 | r:2 B4:.5 E5:1.5 | r:2 C#5:.5 A4:1.5 | r:2 F#5:.5 D5:1.5 | r:2 B4:.5 G5:1.5 | r:2 G5:.5 E5:1.5 |', v: 0.48)
    ..spiele('D5:.5 F#5:.5 C#6:3 | A5:4 | D5:.5 F#5:.5 A5:3 | B5:2 A5:2 | D5:.5 F#5:.5 C#6:3 | D6:4 | E5:.5 G5:.5 B5:3 | A5:4 |', takt: 57, v: 0.42);
  final flaeche = p.stimme('flaeche', klang: gedaempfteStreicher, pegel: -27, hall: 0.45)
    ..spiele('D3+A3+F#4:4 | D3+A3+F#4:4 | B2+A3+D4:4 | A2+G3+C#4:4 | D3+A3+F#4:4 | G2+D3+B3:4 | E3+G3+B3:4 | A2+G3+C#4:4 |', v: 0.42);

  // B (9): Was auf dem Blatt steht. Diesmal singt das Cello es zu Ende.
  flaeche.spiele('D3+A3+F#4:4 | C#3+A3+E4:4 | B2+A3+D4:4 | F#3+A3+D4:4 | G2+D3+B3:4 | F#2+D3+A3:4 | E3+G3+B3:4 | A2+G3+C#4:4 |', takt: 9, v: 0.46);
  p.stimme('zupf', klang: pizzicato, pegel: -25, hall: 0.22, lage: -0.2, locker: 0.006)
    ..zerlege('D3+A3+D4+F#4 C#3+A3+C#4+E4 B2+F#3+B3+D4 F#2+D3+A3+D4 G2+D3+G3+B3 F#2+D3+F#3+A3 E2+B2+G3+B3 A2+E3+G3+C#4', '0.2.1.3.', takt: 9, v: 0.42)
    ..zerlege('F2+C3+A3+C4 D3+A3+C4+F4 G2+D3+Bb3+D4 F2+C3+A3+C4 F2+C3+A3+E4 D3+A3+C4+F4 G2+D3+Bb3+E4 F2+C3+A3+C4', '01213121', takt: 17, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.4, lage: -0.1, locker: 0.02)
    ..spiele('D3:.5 F#3:.5 A3:2 G3:1 | F#3:1.5 E3:.5 C#3:2 | D3:.5 F#3:.5 B3:2 A3:1 | A3:2.5 r:1.5 | B3:.5 D4:.5 G4:2 F#4:1 | D4:1 C#4:1 A3:2 | B3:1.5 A3:.5 G3:1 E3:1 | A3:3 r:1 |', takt: 9, v: 0.58)
    ..spiele('F3:4 | D3:4 | G3:2 C3:2 | F3:4 | A3:4 | D4:4 | Bb3:2 C4:2 | A3:4 |', takt: 17, v: 0.42)
    ..spiele('D3:4 | C#3:4 | B2:4 | A2:4 | G2:4 | F#2:4 | E2:4 | A2:4 | D3:4 | A2:4 | B2:4 | F#3:4 | G3:4 | D3:4 | E3:2 A3:2 | D3:4 |', takt: 33, v: 0.5)
    ..spiele('D3:4 | F#3:4 | B2:4 | G2:2 A2:2 | D3:4 | B2:4 | E3:4 | A2:4 |', takt: 57, v: 0.4);
  final floete = p.stimme('floete', linie: LinienArt.altflote, pegel: -22.5, hall: 0.44, lage: 0.45, locker: 0.02)
    ..spiele('r:4 | r:2 A4:.5 C#5:.5 E5:1 | D5:3 r:1 | r:1 F#5:.5 E5:.5 D5:1 A4:1 | B4:3 r:1 | r:1 A4:.5 D5:.5 F#5:2 | E5:2 D5:1 B4:1 | C#5:3 r:1 |', takt: 9, v: 0.48);

  // C (17): Rosis Weise in F, zweimal, und beim zweiten Mal zu dritt.
  floete.spiele('C5:1 A5:1 F5:1 E5:1 | F5:.5 G5:.5 A5:1 C6:2 | Bb5:.5 G5:.5 E5:1 F5:2 | r:2 C5:.5 D5:.5 E5:1 | C5:1 A5:1 F5:1 E5:1 | F5:.5 G5:.5 A5:1 C6:2 | Bb5:.5 G5:.5 E5:1 F5:2 | F5:3 r:1 |', takt: 17, v: 0.54);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23, hall: 0.36, lage: -0.4, locker: 0.018)
    ..spiele('r:4 | r:4 | r:4 | r:.5 F4:.5 A4:.5 C5:.5 F4:2 | A4:1 C5:1 A4:1 G4:1 | A4:.5 Bb4:.5 C5:1 F5:2 | D5:.5 Bb4:.5 G4:1 A4:2 | A4:3 r:1 |', takt: 17, v: 0.5)
    ..spiele('F#4:4 | E4:4 | D4:4 | D4:4 | B4:4 | A4:4 | G4:4 | E4:4 |', takt: 33, v: 0.42);
  p.stimme('klavier', klang: filzklavier, pegel: -23, hall: 0.3, lage: -0.05, locker: 0.012)
    .begleite('A3+C4+E4 A3+C4+F4 Bb3+D4+G4/Bb3+C4+E4 A3+C4+F4 A3+C4+E4 A3+C4+F4 Bb3+D4+G4/Bb3+C4+E4 A3+C4+F4', const ['0:1.8@.34 2:1.8@.3'], takt: 17, v: 0.34);

  // D (25): „Und nennt mich einer bei meinem Namen …“ Die Trompete weiß, wie es weitergeht.
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -21.5, hall: 0.34, lage: 0.12, locker: 0.014)
    ..spiele('r:3 A4:1 |', takt: 24, v: 0.56)
    ..spiele('C5:1 D5:1 F5:1.6 D5:.4 | D5:1 C5:1 A4:1 A4:.6 G4:.4 | A4:1 A4:.6 C5:.4 C5:1.6 C5:.4 | F5:4 | r:2 F5:1 E5:1 | D5:1.5 C5:.5 A4:2 | Bb4:1 C5:1 D5:1 E5:1 | E5:3 r:1 |', takt: 25, v: 0.6);
  p.stimme('gitarre', klang: twanggitarre, pegel: -25, hall: 0.26, lage: -0.45, locker: 0.012)
    .spiele('r:4 | r:4 | r:4 | A3:.5 C4:.5 F4:3 | r:4 | r:4 | r:4 | r:2 A3:1 E4:1 |', takt: 25, v: 0.5);
  flaeche
    ..begleite('F3+A3+C4 F3+A3+D4 F3+Bb3+D4/E3+Bb3+D4 F3+A3+C4 F3+Bb3+D4 F3+A3+D4 G3+Bb3+D4 G3+A3+C#4', const ['0:3.9@.42'], takt: 25, v: 0.44)
    ..spiele('D3+A3+F#4:4 | F#3+A3+D4:4 | B2+F#3+D4:4 | G2+D3+B3:2 A2+E3+C#4:2 | D3+A3+F#4:4 | B2+F#3+D4:4 | E3+G3+B3:4 | A2+G3+C#4:4 |', takt: 57, v: 0.38)
    ..spiele('G2+D3+B3:4 | A2+E3+C#4:4 | D3+A3+F#4:4 | D3+A3+E4:4 | D3+A3+F#4:4@.3 | D3+A3+F#4:4@.26 | G2+D3+B3:4@.26 | A2+E3+C#4:4@.24 |', takt: 65, v: 0.34);
  final bass = p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.08, locker: 0.009)
    ..spiele('D2:3 A1:1 | C#2:3 A1:1 | B1:3 F#1:1 | F#2:3 D2:1 | G1:3 D2:1 | F#1:3 A1:1 | E2:3 B1:1 | A1:2 C#2:2 |', takt: 9, v: 0.56)
    ..spiele('F2:3 C2:1 | D2:3 A1:1 | G2:2 C2:2 | F2:3 C2:1 | F2:3 C2:1 | D2:3 A1:1 | G2:2 C2:2 | F2:3 C2:1 |', takt: 17, v: 0.52)
    ..spiele('F2:1 A2:1 C3:1 A2:1 | D2:1 F2:1 A2:1 F2:1 | G2:1 Bb2:1 C2:1 E2:1 | F2:1 C2:1 A1:1 C2:1 | Bb1:1 D2:1 F2:1 D2:1 | D2:1 F2:1 A2:1 F2:1 | G2:1 D2:1 Bb1:1 G1:1 | A1:1 C#2:1 E2:1 A2:1 |', takt: 25, v: 0.6);
  p.stimme('besen', klang: besenKreis, pegel: -31, hall: 0.12, lage: 0.2, locker: 0.006)
    ..muster('5...5...', takt: 17, anzahl: 8, dauer: 1.6)
    ..muster('6.5.6.5.', takt: 25, anzahl: 8, dauer: 0.8);

  // E (33): Beide Hälften zugleich, und in Dur.
  p.stimme('wirbel', klang: beckenwirbel, pegel: -33, hall: 0.4, lage: 0.2)
    ..spiele('r:1 A4:3 |', takt: 32, v: 0.75)
    ..spiele('r:2 A4:2 |', takt: 40, v: 0.6)
    ..spiele('r:1 A4:3 |', takt: 48, v: 0.7);
  p.stimme('geigen', klang: streicher, pegel: -20.5, hall: 0.4, lage: -0.14)
    ..spiele(
        'D5+D4:.5 F#5+F#4:.5 C#6+C#5:3@.8 | A5+A4:3 E5+E4:1 | D5+D4:.5 F#5+F#4:.5 B5+B4:3 | A5+A4:2 F#5+F#4:2 | G5+G4:.5 B5+B4:.5 D6+D5:3@.84 | A5+A4:1.5 F#5+F#4:.5 D5+D4:2 | E5+E4:1 G5+G4:1 B5+B4:1 G5+G4:1 | A5+A4:3 r:1 |',
        takt: 33,
        v: 0.72,
        laenge: 1.04)
    ..spiele('A4+F#5:4 | A4+E5:4 | B4+D5:4 | A4+D5:4 | B4+G5:4 | A4+F#5:4 | B4+E5:2 C#5+G5:2 | D5+F#5:4 |', takt: 41, v: 0.6);
  p.stimme('hoerner', klang: blech, pegel: -25.5, hall: 0.4, lage: 0.3, kette: [() => Filter.tief(2400)])
    ..spiele('D3+A3+F#4:4 | C#3+A3+E4:4 | B2+F#3+D4:4 | F#3+A3+D4:4 | G2+D3+B3:4 | F#2+D3+A3:4 | E3+B3+G4:4 | A2+E3+C#4:4 |', takt: 33, v: 0.52)
    ..spiele('D3+A3:4 | A2+E3:4 | B2+F#3:4 | F#2+D3:4 | G2+D3:4 | D3+A3:4 | E3+B3:2 A2+E3:2 | D3+A3+F#4:4 |', takt: 41, v: 0.56)
    ..spiele('D3+A3+F#4:4 | D3+A3+F#4:3 r:1 |', takt: 49, v: 0.5);
  p.stimme('chor', klang: chorAh, pegel: -26, hall: 0.5)
    .spiele('F#4+A4:4 | E4+A4:4 | D4+F#4:4 | D4+A4:4 | D4+B4:4 | D4+A4:4 | E4+G4:4 | E4+A4:4 | F#4+A4:4 | E4+A4:4 | D4+F#4:4 | D4+A4:4 | D4+B4:4 | D4+A4:4 | E4+G4:2 E4+A4:2 | D4+F#4+A4:4 |', takt: 33, v: 0.5);
  bass
    ..spiele('D2:1.5 D2:.5 A1:2 | C#2:1.5 C#2:.5 A1:2 | B1:1.5 B1:.5 F#1:2 | F#1:1.5 F#1:.5 D2:2 | G1:1.5 G1:.5 D2:2 | F#1:1.5 F#1:.5 A1:2 | E2:1.5 E2:.5 B1:2 | A1:1 A1:1 C#2:1 E2:1 |', takt: 33, v: 0.72)
    ..spiele('D2:2 A1:2 | A1:2 C#2:2 | B1:2 F#1:2 | F#1:2 D2:2 | G1:2 D2:2 | D2:2 F#2:2 | E2:2 A1:2 | D2:4 | D2:4 | D2:3 r:1 |', takt: 41, v: 0.74)
    ..spiele('D2:4 | F#1:4 | B1:4 | G1:2 A1:2 | D2:4 | B1:4 | E2:4 | A1:4 | G1:4 | A1:4 | D2:4 | r:4 |', takt: 57, v: 0.44);
  p.stimme('pauke', klang: pauke, pegel: -26, hall: 0.3, lage: 0.12)
    .spiele('D2:4 | r:4 | r:4 | r:3 D2:.5@.4 D2:.5@.5 | G2:4 | r:4 | r:4 | A1:2 A1:1 A1:1 | D2:4 | A1:4 | r:4 | r:4 | G2:4 | D2:4 | r:2 A1:1 A1:1 | D2:.5 D2:.5 D2:3 |', takt: 33, v: 0.7);

  // F (41): Die acht Töne. Jede Akte hat einen, und dieses Mal fehlt keiner.
  const acht = ['D5:4', 'E5:4', 'F#5:4', 'A5:4', 'B5:4', 'A5:4', 'G5:2 E5:2', 'D5:4'];
  final wer = [
    p.stimme('acht_cembalo', klang: cembalo, pegel: -25, hall: 0.3, lage: -0.7, locker: 0.006),
    p.stimme('acht_orgel', klang: orgel, pegel: -27, hall: 0.4, lage: 0.7, locker: 0.006),
    p.stimme('acht_harfe', klang: harfe, pegel: -24, hall: 0.36, lage: -0.5, locker: 0.008),
    p.stimme('acht_oud', klang: oud, pegel: -24, hall: 0.3, lage: 0.5, locker: 0.008),
    p.stimme('acht_mandoline', klang: mandoline, pegel: -25, hall: 0.3, lage: -0.3, locker: 0.008),
    p.stimme('acht_akkordeon', klang: akkordeon, pegel: -26, hall: 0.3, lage: 0.3, locker: 0.008),
    p.stimme('acht_epiano', klang: epiano, pegel: -25, hall: 0.3, lage: -0.15, locker: 0.006),
    p.stimme('acht_vibraphon', klang: vibraphon, pegel: -25, hall: 0.4, lage: 0.15, locker: 0.006),
  ];
  for (final (i, st) in wer.indexed) {
    st.spiele('${acht[i]} |', takt: 41 + i, v: 0.6);
    // Danach spielt jeder die Töne der anderen mit, so gut er kann.
    st.spiele(i.isEven ? 'D5:.5 F#5:.5 C#6:1 A5:2 | B5:.5 G5:.5 E5:1 D5:2 |' : 'r:.5 A4:.5 E5:1 F#5:2 | G5:1 A4:1 F#5:2 |', takt: 49, v: 0.42 - 0.01 * i);
  }
  p.stimme('rohr', klang: glockeRohr, pegel: -28, hall: 0.5, lage: -0.3)
    .spiele('D4:4 | r:4 | D4:4 | r:4 | D4:4 | r:4 | A3:4 | r:4 | D4:4 | r:4 | D4:4 | r:4 | D4:4 | r:4 | A3:4 | D4:4 |', takt: 33, v: 0.56);

  // G (51): Es wird hell, und niemand muss etwas sagen.
  p.stimme('harfe', klang: harfe, pegel: -24, hall: 0.36, lage: 0.24, locker: 0.01)
    ..zerlege('D3+A3+D4+F#4 D3+A3+C#4+F#4 G2+D3+B3+D4 G2+D3+A3+D4 F#2+D3+A3+D4 A2+E3+G3+C#4', '01232101', takt: 51, v: 0.4)
    ..zerlege('G2+D3+B3+D4 A2+E3+G3+C#4 D3+A3+D4+F#4', '0123....', takt: 65, v: 0.36);
  flaeche.spiele('D3+A3+F#4:4 | D3+A3+F#4:4 | G2+D3+B3:4 | G2+D3+B3:4 | F#2+D3+A3:4 | A2+G3+C#4:4 |', takt: 51, v: 0.38);
  bass.spiele('D2:4 | D2:4 | G1:4 | G1:4 | F#1:4 | A1:4 |', takt: 51, v: 0.46);
  floete.spiele('r:4 | r:2 A4:1 C#5:1 | D5:3 B4:1 | A4:4 | r:2 D5:1 F#5:1 | E5:3 r:1 |', takt: 51, v: 0.44);
  // Eine Uhr, die richtig geht.
  p.stimme('uhr', klang: uhrtick, pegel: -36, hall: 0.25, lage: 0.25, locker: 0)
    ..muster('5.3.4.3.', anzahl: 8)
    ..muster('5.3.4.3.', takt: 65, anzahl: 8);
  return p;
}
