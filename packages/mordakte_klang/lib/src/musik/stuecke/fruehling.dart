import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Das zweite Buch fängt im Januar an, tanzt im Februar und taut im März. Die
// Weise in „Zwei Stühle“ ist „Alle Vögel sind schon da“, ein Volkslied aus dem
// 18. Jahrhundert; alles andere ist für dieses Spiel geschrieben.

/// „Zwei Stühle“, a-Moll nach C-Dur: Um acht klopft jemand ein Vogellied an die
/// Heizung, und niemand antwortet. Ein Klavier hört es in Moll. Dann probiert
/// ein Akkordeon die ersten vier Töne, traut sich nicht, und das Rohr sagt den
/// nächsten vor. Danach spielen sie es zusammen, viel zu schnell für November.
Partitur zweiStuehle() {
  final p = Partitur(tempo: 86, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 1951, glanz: 0.6);
  const zeile = 'C4:1.5 E4:.5 G4:1 C5:1 | A4:1 C5:.5 A4:.5 G4:2 |';
  p.stimme('rohr', klang: heizrohr, pegel: -23.5, hall: 0.5, lage: 0.42, locker: 0.016)
    ..spiele(zeile, takt: 1, v: 0.6)
    ..spiele(zeile, takt: 5, v: 0.54)
    // Er sagt ihm den Ton vor, an dem er hängen bleibt.
    ..spiele('r:3 C4:1 | r:4 | r:3 C5:1 | r:4 | r:3 A4:1 | r:2 G4:2 | r:4 | r:3 G4:1 |', takt: 25, v: 0.55)
    ..spiele(zeile, takt: 33, v: 0.66)
    ..spiele('r:1.5 G4:.5 E4:1 C4:1 | r:2 C4:2 |', takt: 35, v: 0.6)
    ..spiele(zeile, takt: 37, v: 0.7)
    ..spiele('r:1.5 G4:.5 E4:1 C4:1 | r:2 C4:2 |', takt: 39, v: 0.6)
    ..spiele('r:4 | r:3 C5:1 | r:4 | r:4 |', takt: 41, v: 0.5);
  p.stimme('klavier', klang: filzklavier, pegel: -21.5, hall: 0.3, lage: -0.12, locker: 0.014)
    ..spiele('A4:1.5 C5:.5 E5:1 A5:1 | F5:1 A5:.5 F5:.5 E5:2 | D5:1.5 E5:.5 C5:1 A4:1 | B4:2 G#4:2 | A4:1.5 C5:.5 G#5:1 E5:1 | F5:1 D5:1 B4:2 | C5:1.5 B4:.5 A4:1 G#4:1 | A4:4 |', takt: 9, v: 0.5)
    ..zerlege('A2+E3+C4 D3+A3+F4 D3+A3+C4 E2+B2+G#3 A2+E3+C4 D3+A3+F4 E2+C3+A3 A2+E3+C4', '0.1.2.1.', takt: 9, v: 0.34)
    ..zerlege('A2+E3+C4 F2+C3+A3 D3+A3+F4 E2+B2+G#3 A2+E3+C4 D3+A3+F4 E2+B2+G#3 A2+E3+C4', '0121.121', takt: 17, v: 0.33)
    ..zerlege('F2+C3+A3 C3+G3+E4 F2+C3+A3 C3+G3+E4 D3+A3+F4 G2+D3+B3 C3+G3+E4 G2+D3+B3', '0.1.2.1.', takt: 25, v: 0.36)
    ..begleite('C4+E4+G4 F3+A3+C4/C4+E4+G4 F3+A3+C4/C4+E4+G4 G3+B3+F4/C4+E4+G4 C4+E4+G4 F3+A3+C4/C4+E4+G4 F3+A3+C4/C4+E4+G4 G3+B3+F4/C4+E4+G4', const ['0.5:.4 1.5:.4 2.5:.4 3.5:.4'], takt: 33, v: 0.4)
    ..spiele('F4:1.5 G4:.5 E4:1 C4:1 | D4:2 C4:2 | r:4 | r:4 |', takt: 41, v: 0.42)
    ..spiele('r:4 | r:1 G4:1 E4:1 C4:1 | r:4 | r:4 |', takt: 45, v: 0.32);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.34, lage: -0.36, locker: 0.02)
    ..spiele('A2:4 | r:4 | r:4 | r:4 | F2:4 | E2:3 r:1 |', takt: 3, v: 0.4)
    ..spiele('A3:1.5 C4:.5 E4:1 A4:1 | F4:1 A4:.5 F4:.5 E4:2 | D4:1.5 E4:.5 C4:1 A3:1 | B3:2 G#3:2 | A3:1.5 C4:.5 G#4:1 E4:1 | F4:1 D4:1 B3:2 | C4:1.5 B3:.5 A3:1 G#3:1 | A3:4 |', takt: 17, v: 0.52)
    ..spiele('C3:4 | F2:2 C3:2 | F2:2 C3:2 | G2:2 C3:2 | E3:4 | F3:2 E3:2 | D3:2 C3:2 | G2:2 C3:2 |', takt: 33, v: 0.42);
  // Dreißig Jahre in drei Wolldecken, und dann Note für Note.
  p.stimme('akkordeon', klang: akkordeon, pegel: -22, hall: 0.3, lage: -0.3, locker: 0.014)
    ..begleite('r A3+C4+F4 r G#3+B3+E4 r A3+D4+F4 r A3+C4+E4', const ['0:3.4@.3'], takt: 17, v: 0.34)
    ..spiele('C4:1.5 E4:.5 G4:1 r:1 | r:4 | C4:1.5 E4:.5 G4:1 r:1 | C5:2 r:2 | A4:1 C5:.5 A4:.5 r:2 | G4:2 r:2 | C4:.5 E4:.5 G4:.5 C5:.5 A4:.5 C5:.5 A4:1 | G4:3 r:1 |', takt: 25, v: 0.46)
    ..spiele('C5:1.5 E5:.5 G5:1 C6:1 | A5:1 C6:.5 A5:.5 G5:2 | F5:1.5 G5:.5 E5:1 C5:1 | D5:2 C5:2 |', takt: 33, v: 0.56)
    ..spiele('C5+E5:1.5 E5+G5:.5 G5:1 G5+C6:1 | F5+A5:1 A5+C6:.5 F5+A5:.5 E5+G5:2 | D5+F5:1.5 E5+G5:.5 C5+E5:1 C5:1 | B4+D5:2 C5:2 |', takt: 37, v: 0.6)
    ..spiele('r:4 | r:4 | F5:1.5 G5:.5 E5:1 C5:1 | D5:2 C5:2 |', takt: 41, v: 0.42);
  p.stimme('bass', klang: pizzicato, pegel: -22.5, hall: 0.18, lage: -0.05, locker: 0.008)
    ..spiele('C2:1 G2:1 C2:1 G2:1 | F2:1 C2:1 C3:1 G2:1 | F2:1 A2:1 C3:1 G2:1 | G2:1 B2:1 C3:1 G2:1 |', takt: 33, v: 0.52)
    ..spiele('C2:1 G2:1 E2:1 G2:1 | F2:1 A2:1 C3:1 G2:1 | F2:1 A2:1 C3:1 A2:1 | G2:1 G2:1 C2:2 |', takt: 37, v: 0.56)
    ..spiele('F2:2 C3:2 | G2:2 C2:2 | F2:2 C3:2 | G2:2 C2:2 |', takt: 41, v: 0.42);
  // Oben im vierten Stock geht eine Tür auf.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.4, lage: 0.4, locker: 0.018)
    ..spiele('r:4 | r:4 | r:2 E5:1 G5:1 | F5:2 E5:2 |', takt: 33, v: 0.44)
    ..spiele('G5:2 E5:2 | C5:1 F5:1 E5:2 | A5:2 G5:1 E5:1 | F5:2 E5:2 |', takt: 37, v: 0.5);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.4, lage: 0.05)
    ..begleite('A3+C4+E4 A3+C4+E4 r r F3+A3+C4 F3+A3+E4', const ['0:3.9@.32'], takt: 3, v: 0.34)
    ..begleite('F3+A3+C4 G3+C4+E4 F3+A3+C4 G3+C4+E4 F3+A3+D4 G3+B3+D4 G3+C4+E4 G3+B3+F4', const ['0:3.9@.36'], takt: 25, v: 0.36)
    ..begleite('G3+C4+E4 A3+C4+F4 A3+C4+F4 G3+B3+F4 G3+C4+E4 A3+C4+F4 A3+C4+F4 G3+B3+F4', const ['0:3.9@.38'], takt: 33, v: 0.38)
    ..begleite('G3+C4+E4 G3+C4+E4', const ['0:3.9@.3'], takt: 45, v: 0.3);
  // Die Küchenuhr. Beim ersten Mal hört man nur sie.
  p.stimme('uhr', klang: uhrtick, pegel: -34, hall: 0.3, lage: 0.55, locker: 0)
    ..muster('5...4...', anzahl: 8)
    ..muster('5...4...', takt: 45, anzahl: 4);
  return p;
}

/// „Bis Mitternacht“, ein Walzer in d-Moll und F-Dur für alle, die heute
/// jemand anders sind. In der Mitte tanzen zwei Monde: Der eine geht hinauf,
/// der andere hinunter, dieselben Schritte, gespiegelt. Sie treffen sich nie.
Partitur bisMitternacht() {
  final p = Partitur(tempo: 172, zaehler: 3, takte: 96, raum: Raum.saal, samen: 1953, glanz: 1.2);
  const eins = 'D5:1.5 F5:.5 C#5:1 | A4:2 r:1 | D5:.5 E5:.5 F5:.5 G5:.5 A5:1 | F5:2 r:1 | G5:1.5 Bb5:.5 F#5:1 | D5:2 r:1 | E5:.5 F5:.5 E5:.5 D5:.5 C#5:1 | D5:2 r:1 | '
      'D5:1.5 F5:.5 C#5:1 | A4:2 A4:1 | Bb4:1 D5:1 G5:1 | F5:2 E5:1 | D5:1 G5:1 Bb5:1 | A5:1.5 G#5:.5 A5:1 | E5:1 F5:1 C#5:1 | D5:2 r:1 |';
  const zwei = 'C5:2 A4:1 | F5:2 C5:1 | D5:1 E5:1 F5:1 | C5:3 | Bb4:2 G4:1 | E5:2 Bb4:1 | C5:1 D5:1 E5:1 | F5:3 | '
      'A5:2 F5:1 | C5:2 A5:1 | G5:1 F5:1 D5:1 | Bb4:3 | D5:1 E5:1 F5:1 | A5:1 G5:1 E5:1 | F5:2 E5:1 | F5:2 r:1 |';
  const akkEins = 'A3+D4+F4 A3+C#4+G4 A3+D4+F4 A3+D4+F4 Bb3+D4+G4 A3+C4+F#4 A3+C#4+G4 A3+D4+F4 A3+D4+F4 A3+C#4+G4 Bb3+D4+G4 A3+C#4+G4 Bb3+D4+G4 A3+D4+F4 A3+C#4+G4 A3+D4+F4';
  const akkZwei = 'A3+C4+F4 A3+C4+F4 Bb3+D4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 Bb3+C4+E4 A3+C4+F4 A3+C4+F4 A3+C4+F4 Bb3+D4+G4 Bb3+D4+F4 Bb3+D4+F4 Bb3+C4+E4 Bb3+C4+E4 A3+C4+F4';
  const akkMond = 'Bb3+D4+G4 Bb3+D4+G4 A3+C4+F#4 Bb3+D4+G4 Bb3+D4+F4 Bb3+D4+F4 A3+C4+F4 Bb3+D4+F4 Bb3+D4+G4 C4+Eb4+G4 Bb3+D4+G4 A3+C4+F#4 Bb3+D4+G4 A3+C4+F#4 Bb3+D4+G4 A3+C#4+G4';
  const bassEins = 'D2 A2 D3 F2 G2 D2 E2 D2 D2 C#2 G2 A2 G2 A2 A2 D2', bassZwei = 'F2 C2 Bb1 F2 G2 C2 C2 F2 F2 A2 Bb2 Bb1 Bb1 C2 C2 F2', bassMond = 'G2 D2 D2 G2 Bb2 Bb1 F2 Bb1 G2 C2 G2 D2 G2 D2 G2 A2';
  String tief(String toene) => '${[for (final t in toene.split(' ')) '$t:1 r:2'].join(' | ')} |';
  final bass = p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.18, lage: -0.05, locker: 0.006);
  final nach = p.stimme('nachschlag', klang: harmonium, pegel: -26, hall: 0.24, lage: -0.35, locker: 0.006);
  final geigen = p.stimme('geigen', klang: staccato, pegel: -25.5, hall: 0.32, lage: 0.3, locker: 0.008);
  for (final (ab, b, a, v) in const [(9, bassEins, akkEins, 0.5), (25, bassZwei, akkZwei, 0.54), (41, bassMond, akkMond, 0.4), (57, bassEins, akkEins, 0.56), (73, bassZwei, akkZwei, 0.6)]) {
    bass.spiele(tief(b), takt: ab, v: v + 0.06);
    nach.begleite(a, const ['1:.42 2:.36'], takt: ab, v: v - 0.06);
    if (ab != 41) geigen.begleite(a, const ['1:.3 2:.3'], takt: ab, v: v - 0.1);
  }
  // Der Saal, bevor es losgeht: Jemand stimmt, jemand kichert.
  bass.spiele('D2:1 r:2 | A2:1 r:2 | D2:1 r:2 | A2:1 r:2 | D2:1 r:2 | A2:1 r:2 | D2:1 r:2 | A1:1 r:2 |', takt: 1, v: 0.46);
  nach.begleite('r r r r A3+D4+F4 A3+D4+F4 A3+C#4+G4 A3+C#4+G4', const ['1:.42 2:.36'], takt: 1, v: 0.4);
  bass.spiele('D2:1 r:2 | A1:1 r:2 | D2:1 r:2 | A1:1 r:2 | D2:3 | r:3 | r:3 | r:3 |', takt: 89, v: 0.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.26, lage: -0.3, locker: 0.012)
    ..spiele(eins, takt: 9, v: 0.58)
    ..spiele('D5:1 Eb5:1 G5:1 | Bb5:3 | A5:1 G5:1 F#5:1 | G5:3 | D5:1 F5:1 Bb5:1 | D6:3 | C6:1 A5:1 F5:1 | Bb5:3 | D5:1 Eb5:1 G5:1 | C6:3 | Bb5:1 A5:1 G5:1 | F#5:3 | G5:1 Bb5:1 D6:1 | C6:1 A5:1 F#5:1 | G5:3 | A5:2 r:1 |', takt: 41, v: 0.5)
    ..spiele(eins, takt: 57, v: 0.6);
  // Der abnehmende Mond, sein Spiegelbild.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.36, lage: 0.42, locker: 0.014)
    ..spiele('D5:1 C5:1 Bb4:1 | G4:3 | A4:1 Bb4:1 C5:1 | Bb4:3 | D5:1 Bb4:1 F4:1 | D4:3 | Eb4:1 F4:1 A4:1 | Bb4:3 | D5:1 C5:1 G4:1 | Eb4:3 | G4:1 A4:1 Bb4:1 | C5:3 | Bb4:1 G4:1 D4:1 | Eb4:1 F#4:1 A4:1 | Bb4:3 | C#5:2 r:1 |', takt: 41, v: 0.52)
    ..spiele(zwei, takt: 73, v: 0.5);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -22.5, hall: 0.32, lage: 0.2, locker: 0.012, kette: [() => Filter.hoch(260), () => Filter.hochRegal(5200, -5)])
    ..spiele(zwei, takt: 25, v: 0.56)
    ..spiele(zwei, takt: 73, v: 0.6);
  p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.42, lage: 0.5, locker: 0.008)
    ..zerlege('G4+Bb4+D5 G4+Bb4+D5 F#4+A4+C5 G4+Bb4+D5 F4+Bb4+D5 F4+Bb4+D5 F4+A4+C5 F4+Bb4+D5 G4+Bb4+D5 G4+C5+Eb5 G4+Bb4+D5 F#4+A4+C5 G4+Bb4+D5 F#4+A4+C5 G4+Bb4+D5 G4+A4+C#5', '012345', takt: 41, v: 0.36)
    ..spiele(eins, takt: 57, v: 0.42, um: 12)
    ..spiele('D6:1.5 F6:.5 C#6:1 | A5:2 r:1 | D6:1.5 F6:.5 C#6:1 | A5:2 r:1 | D6:3 | r:3 | r:3 | r:3 |', takt: 89, v: 0.34);
  // Mitternacht ist noch weit. Man hört sie trotzdem schon.
  p.stimme('glocke', klang: glockeRohr, pegel: -29, hall: 0.5, lage: -0.5, locker: 0)
    .spiele('r:3 | r:3 | r:3 | r:3 | D4:3 | r:3 | D4:3 | r:3 |', takt: 89, v: 0.4);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.3, lage: -0.2, locker: 0.016)
    ..spiele('F3:3 | C4:3 | Bb3:3 | A3:3 | G3:3 | Bb3:3 | G3:3 | A3:3 | F3:3 | A3:3 | D4:3 | Bb3:3 | Bb3:3 | C4:3 | G3:3 | F3:2 r:1 |', takt: 25, v: 0.44)
    ..spiele('D4:3 | C#4:3 | D4:3 | A3:3 | Bb3:3 | C4:3 | A3:3 | D4:3 | D4:3 | C#4:3 | Bb3:3 | A3:3 | G3:3 | F3:3 | A3:3 | D3:2 r:1 |', takt: 57, v: 0.46);
  p.stimme('trommel', klang: grossetrommel, pegel: -29, hall: 0.2, lage: -0.05, locker: 0.004)
    ..muster('6..', takt: 25, anzahl: 16)
    ..muster('6..', takt: 57, anzahl: 32);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.14, lage: 0.2, locker: 0.004)
    ..muster('.54', takt: 9, anzahl: 32)
    ..muster('.65', takt: 57, anzahl: 32);
  return p;
}

/// „Tauwetter“, e-Moll nach G-Dur: Fünf Dachrinnen tropfen, jede in ihrem
/// eigenen Takt. Eine Zustellerin geht von Tür zu Tür und klingelt nicht. Wenn
/// am Ende doch jemand Guten Morgen sagt, tropfen alle fünf auf einmal richtig.
Partitur tauwetter() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 48, raum: Raum.saal, samen: 1957, glanz: 0.9);
  const moll = ['E4+G4+B4', 'C4+E4+G4', 'G4+B4+D5', 'F#4+A4+D5', 'E4+G4+B4', 'A4+C5+E5', 'C4+E4+G4', 'F#4+A4+B4'];
  const dur = ['G4+B4+D5', 'F#4+A4+D5', 'E4+G4+B4', 'C4+E4+G4', 'G4+B4+D5', 'A4+C5+E5', 'F#4+A4+D5', 'G4+B4+D5'];
  List<String> gang(int takt) => takt < 24 || takt >= 44 ? moll : dur;
  // Fünf Rinnen mit fünf Takten. Ihre Töne holen sie aus dem Akkord, der gerade gilt.
  for (final (nr, (art, schritt, ton, oktave, lage)) in const [
    (celesta, 1.5, 2, 1, -0.7),
    (pizzicato, 2.5, 0, 1, 0.65),
    (celesta, 3.5, 1, 2, 0.3),
    (heizrohr, 2.25, 1, 1, -0.4),
    (celesta, 1.75, 0, 2, 0.75),
  ].indexed) {
    final s = p.stimme('rinne$nr', klang: art, pegel: -28 - nr * 0.6, hall: 0.46, lage: lage, locker: 0.004);
    void tropft(double t, double v) {
      final takt = t ~/ 4, akk = gang(takt)[takt % 8].split('+');
      s.noten.add(Note(t, 0.5, note(akk[ton]) + 12 * oktave, v));
    }

    for (var t = 0.5 * nr; t < 31 * 4; t += schritt) {
      if (t >= 8.0 * nr) tropft(t, 0.34 + 0.1 * ((t * 7 + nr) % 3) / 2);
    }
    // Die letzten vier Takte gehören ihnen allein, dann beginnt der Winter von vorn.
    for (var t = 44 * 4 + 0.75 * nr; t < 48 * 4; t += schritt) {
      tropft(t, 0.3);
    }
    // Es ist Frühling: Alle tropfen im selben Takt, der Reihe nach.
    for (var t = 32 * 4 + 0.5 * nr; t < 44 * 4; t += nr == 4 ? 2 : 4) {
      tropft(t, 0.42);
    }
  }
  // Ihre Schritte: zwei zur Tür, stehen bleiben, weiter.
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.18, lage: -0.08, locker: 0.008)
    ..spiele('E2:1 B2:1 r:2 | C2:1 G2:1 r:2 | G2:1 D2:1 r:2 | D2:1 A2:1 r:2 | E2:1 B2:1 r:2 | A2:1 E2:1 r:2 | C2:1 G2:1 r:2 | B1:1 F#2:1 r:2 |', takt: 9, v: 0.52)
    ..spiele('E2:1 B2:1 r:2 | C2:1 G2:1 r:2 | G2:1 D2:1 r:2 | D2:1 A2:1 r:2 | E2:1 B2:1 r:2 | A2:1 E2:1 r:2 | C2:1 G2:1 r:2 | D2:1 F#2:1 A2:2 |', takt: 17, v: 0.52)
    ..spiele('G2:1 D2:1 B2:1 D2:1 | F#2:1 D2:1 A2:1 D2:1 | E2:1 B2:1 G2:1 B2:1 | C2:1 G2:1 E2:1 G2:1 | G2:1 D2:1 B2:1 D2:1 | A2:1 E2:1 C3:1 E2:1 | D2:1 A2:1 F#2:1 A2:1 | G2:1 D2:1 G2:2 |', takt: 25, v: 0.5)
    ..spiele('G2:1 D2:1 B2:1 D2:1 | F#2:1 D2:1 A2:1 D2:1 | E2:1 B2:1 G2:1 B2:1 | C2:1 G2:1 E2:1 G2:1 | G2:1 D2:1 B2:1 D2:1 | A2:1 E2:1 C3:1 E2:1 | D2:1 A2:1 F#2:1 A2:1 | G2:1 D2:1 G2:2 |', takt: 33, v: 0.56)
    ..spiele('G2:2 D2:2 | F#2:2 D2:2 | E2:2 r:2 | C2:2 r:2 |', takt: 41, v: 0.44);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.4, lage: 0.26, locker: 0.018)
    ..spiele('E5:1.5 G5:.5 D#5:1 B4:1 | C5:1 E5:1 G4:2 | B4:1 D5:1 G5:1.5 F#5:.5 | F#5:2 D5:2 | E5:1.5 G5:.5 B5:1 G5:1 | A5:1 E5:1 C5:2 | C5:1 E5:1 G5:1 E5:1 | D#5:3 r:1 |', takt: 9, v: 0.5)
    ..spiele('G5:4 | F#5:3 r:1 | G5:2 B4:2 | E5:3 r:1 | D5:2 B5:2 | C6:2 A5:2 | A5:2 F#5:2 | G5:4 |', takt: 33, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.34, lage: -0.36, locker: 0.02)
    ..spiele('E3:1.5 G3:.5 D#3:1 B2:1 | C3:1 E3:1 G2:2 | B2:1 D3:1 G3:1.5 F#3:.5 | F#3:2 D3:2 | E3:1.5 G3:.5 B3:1 G3:1 | A3:1 E3:1 C3:2 | C3:1 E3:1 G3:1 E3:1 | D3:2 F#3:2 |', takt: 17, v: 0.52)
    ..spiele('G2:4 | A2:4 | B2:4 | C3:4 | D3:4 | E3:4 | F#3:4 | G3:4 |', takt: 25, v: 0.4)
    ..spiele('B3:4 | A3:4 | G3:4 | E3:4 | D3:4 | C3:4 | F#3:4 | G3:4 |', takt: 33, v: 0.44);
  // „Guten Morgen“, drei Töne hinauf und einer, der wartet.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.28, lage: -0.2, locker: 0.014)
    ..spiele('B4:1 D5:1 G5:2 | A5:1.5 G5:.5 F#5:2 | G5:1 E5:1 B4:2 | C5:1 E5:1 G5:2 | B5:1.5 A5:.5 G5:1 D5:1 | E5:1 C5:1 A4:2 | D5:1 E5:1 F#5:1 A5:1 | G5:4 |', takt: 25, v: 0.52)
    ..spiele('B4:1 D5:1 G5:2 | A5:1.5 G5:.5 F#5:2 | G5:1 E5:1 B4:2 | C5:1 E5:1 G5:2 | B5:1.5 A5:.5 G5:1 D5:1 | E5:1 C5:1 A4:2 | D5:1 E5:1 F#5:1 A5:1 | G5:4 |', takt: 33, v: 0.58)
    ..spiele('B4:1 D5:1 G5:2 | r:4 | r:4 | r:4 |', takt: 41, v: 0.4);
  p.stimme('akkordeon', klang: akkordeon, pegel: -25, hall: 0.28, lage: 0.4, locker: 0.012)
    .begleite('G3+B3+D4 F#3+A3+D4 G3+B3+E4 G3+C4+E4 G3+B3+D4 A3+C4+E4 A3+C4+F#4 G3+B3+D4', const ['1:.6 3:.6'], takt: 33, v: 0.44);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.42, lage: 0)
    ..begleite('G3+B3+E4 G3+C4+E4 G3+B3+D4 F#3+A3+D4 G3+B3+E4 A3+C4+E4 G3+C4+E4 F#3+B3+D#4', const ['0:3.9@.34'], takt: 9, v: 0.36)
    ..begleite('G3+B3+E4 G3+C4+E4 G3+B3+D4 F#3+A3+D4 G3+B3+E4 A3+C4+E4 G3+C4+E4 F#3+A3+D4', const ['0:3.9@.36'], takt: 17, v: 0.36)
    ..begleite('G3+B3+D4 F#3+A3+D4 G3+B3+E4 G3+C4+E4 G3+B3+D4 A3+C4+E4 A3+C4+F#4 G3+B3+D4', const ['0:3.9@.38'], takt: 25, v: 0.38)
    ..begleite('G3+B3+D4 F#3+A3+D4 G3+B3+E4 G3+C4+E4 G3+B3+D4 A3+C4+E4 A3+C4+F#4 G3+B3+D4', const ['0:3.9@.42'], takt: 33, v: 0.4)
    ..begleite('G3+B3+D4 F#3+A3+D4 G3+B3+E4 G3+C4+E4', const ['0:3.9@.3'], takt: 41, v: 0.3);
  p.stimme('besen', klang: besenTipp, pegel: -32, hall: 0.12, lage: 0.15, locker: 0.004)
    ..muster('..5...5.', takt: 25, anzahl: 8)
    ..muster('..6...65', takt: 33, anzahl: 8);
  return p;
}
