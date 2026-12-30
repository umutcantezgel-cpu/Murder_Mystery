import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Musik der großen Geschichte „Die andere Hälfte“. Das Motiv des Spiels (D F
// Cis A) ist hier zerschnitten: Die ersten zwei Töne liegen links, die letzten
// zwei rechts, und fast immer fehlt eine Seite. Erst das Geständnis setzt das
// Blatt wieder zusammen.

/// Titelmusik „Die andere Hälfte“: Ein Klavier fängt an und bricht ab, von der
/// anderen Seite des Raums kommt der Rest zu spät. In der Mitte spielt das
/// Orchester beide Hälften zugleich, dann fällt es wieder auseinander.
Partitur geschichte() {
  final p = Partitur(tempo: 76, zaehler: 4, takte: 40, raum: Raum.saal, samen: 401, glanz: 1);

  final links = p.stimme('klavier', klang: pedalklavier, pegel: -23, hall: 0.3, lage: -0.55, locker: 0.012);
  links.spiele(
      'D4:.5 F4:3.5 | r:4 | D4:.5 F4:3.5 | r:4 | D4:.5 F4:.5 A4:3@.6 | r:4 | E4:.5 G4:3.5 | r:4 | ',
      v: 0.6);
  final rechts = p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.55, lage: 0.6, locker: 0.012);
  rechts.spiele('r:4 | r:4 | r:4 | r:1 C#5:.5 A4:2.5 | r:4 | r:1 D5:.5 A4:2.5 | r:4 | r:1 C#5:.5 A4:1 E5:1.5@.4 | ', v: 0.5);

  final flaeche = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.45, lage: 0.05);
  flaeche.spiele('r:4 | D3+A3+F4:4 | D3+A3+F4:4 | C#3+A3+F4:4 | C3+A3+F4:4 | B2+A3+F4:4 | Bb2+G3+E4:4 | A2+G3+C#4:4 | ', v: 0.45);
  const gang = 'D3+A3+F4:4 | C#3+A3+F4:4 | C3+A3+F4:4 | B2+G#3+F4:4 | Bb2+F3+D4:4 | G2+Bb3+E4:4 | A2+G3+D4:2 A2+G3+C#4:2 | ';
  flaeche.spiele('$gang D3+A3+F4:4 |', takt: 9, v: 0.5);

  final zupf = p.stimme('zupf', klang: pizzicato, pegel: -26, hall: 0.22, lage: -0.2, locker: 0.006);
  const akk = 'D3+A3+D4+F4 C#3+A3+D4+F4 C3+A3+D4+F4 B2+G#3+D4+F4 Bb2+F3+Bb3+D4 G2+D3+Bb3+E4 A2+E3+G3+C#4 D3+A3+D4+F4';
  zupf.zerlege(akk, '0.2.1.3.', takt: 9, v: 0.42);
  zupf.zerlege('F2+C3+A3+C4 E2+C3+G3+C4 D2+A2+F3+C4 A2+E3+G3+C#4 Bb2+F3+Bb3+D4 G2+D3+Bb3+D4 E2+Bb2+G3+D4 A2+E3+G3+C#4', '01213121', takt: 17, v: 0.46);
  zupf.zerlege(akk, '01232123', takt: 25, v: 0.5);

  // Das Cello singt, was auf dem Blatt stehen müsste.
  final cello = p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.4, lage: 0.08, locker: 0.02);
  cello.spiele(
      'D3:.5 F3:.5 A3:2 G3:1 | F3:1.5 E3:.5 F3:2 | A3:.5 C4:.5 F4:2 E4:1 | D4:2.5 r:1.5 | '
      'D4:.5 F4:.5 D4:1 C4:.5 Bb3:1.5 | A3:1 G3:1 Bb3:1.5 E3:.5 | G3:1.5 F3:.5 E3:1 C#3:1 | D3:3 r:1 |',
      takt: 9,
      v: 0.6);
  cello.spiele('r:4 | r:4 | r:4 | r:2 E3:1 G3:1 | F3:4 | Bb3:4 | D4:4 | C#4:3 r:1 |', takt: 17, v: 0.5);

  final bass = p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.06, locker: 0.01);
  bass.spiele('D2:3 A1:1 | C#2:3 A1:1 | C2:3 F1:1 | B1:3 G#1:1 | Bb1:3 F2:1 | G1:3 D2:1 | A1:2 A1:1 C#2:1 | D2:3 r:1 |', takt: 9, v: 0.62);
  bass.spiele(
      'F1:1.5 F2:.5 C2:2 | E2:1.5 E2:.5 C2:2 | D2:1.5 D2:.5 A1:2 | A1:1.5 A1:.5 E2:1 C#2:1 | '
      'Bb1:1.5 Bb1:.5 F2:2 | G1:1.5 G1:.5 D2:2 | E2:1.5 E2:.5 Bb1:2 | A1:1 A1:1 E2:1 C#2:1 |',
      takt: 17,
      v: 0.7);
  bass.spiele('D2:2 A1:1 D2:1 | C#2:2 A1:1 C#2:1 | C2:2 A1:1 C2:1 | B1:2 G#1:1 B1:1 | Bb1:2 F2:1 Bb1:1 | G1:2 D2:1 G1:1 | A1:2 E2:1 A1:1 | D2:4 |', takt: 25, v: 0.78);

  // Mitte: Die Klarinette fragt links, die Flöte antwortet rechts.
  final klar = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.35, lage: -0.45, locker: 0.02);
  klar.spiele('F4:.5 A4:.5 C5:2 r:1 | r:4 | F4:.5 A4:.5 D5:2 r:1 | r:4 | D4:.5 F4:.5 Bb4:2 r:1 | r:4 | E4:.5 G4:.5 Bb4:1.5 A4:.5 G4:1 | A4:3 r:1 |', takt: 17, v: 0.58);
  final floete = p.stimme('floete', linie: LinienArt.altflote, pegel: -23.5, hall: 0.45, lage: 0.5, locker: 0.02);
  floete.spiele('r:4 | r:.5 E5:.5 D5:.5 C5:1 G4:1.5 | r:4 | r:.5 E5:.5 C#5:.5 A4:1 G4:1.5 | r:4 | r:.5 D5:.5 C5:.5 Bb4:1 G4:1.5 | r:4 | r:1 E5:1 G5:1 C#5:1 |', takt: 17, v: 0.58);

  // Beide Hälften zugleich, zum ersten Mal ganz.
  final geigen = p.stimme('geigen', klang: streicher, pegel: -22, hall: 0.4, lage: -0.15);
  geigen.spiele(
      'D5+D4:.5 F5+F4:.5 C#6+C#5:3@.8 | A5+A4:4 | D5+D4:.5 F5+F4:.5 A5+A4:3 | G#5+G#4:2 F5+F4:2 | '
      'D5+D4:.5 F5+F4:.5 D6+D5:3@.85 | Bb5+Bb4:1.5 A5+A4:.5 G5+G4:2 | E5+E4:1 G5+G4:1 F5+F4:1 E5+E4:1 | D5+D4:4 |',
      takt: 25,
      v: 0.7,
      laenge: 1.04);
  final hoerner = p.stimme('hoerner', klang: blech, pegel: -27, hall: 0.4, lage: 0.35, kette: [() => Filter.tief(2300)]);
  hoerner.spiele('D3+A3:4 | C#3+A3:4 | C3+A3:4 | B2+F3:4 | Bb2+F3:4 | G2+D3+Bb3:4 | A2+E3:2 A2+C#4:2 | D3+A3:4 |', takt: 25, v: 0.5);
  final pauke_ = p.stimme('pauke', klang: pauke, pegel: -28, hall: 0.3, lage: 0.15);
  pauke_.spiele('D2:4 | r:4 | r:4 | r:3 D2:.5@.4 D2:.5@.5 | D2:4 | r:4 | A1:2 A1:1 A1:1 | D2:4 |', takt: 25, v: 0.7);
  final wirbel = p.stimme('becken', klang: beckenwirbel, pegel: -34, hall: 0.4, lage: 0.2);
  wirbel.spiele('r:1 A4:3 |', takt: 24, v: 0.7);
  wirbel.spiele('r:2 A4:2 |', takt: 28, v: 0.5);

  // Es fällt wieder auseinander.
  links.spiele('D4:.5 F4:3.5 | r:4 | D4:.5 F4:.5 A4:3 | r:4 | E4:.5 G4:3.5@.5 | r:4 | D4:.5@.45 F4:3.5@.45 | r:4 |', takt: 33, v: 0.55);
  rechts.spiele('r:4 | r:1 C#5:.5 A4:2.5 | r:4 | r:1 B4:.5 G#4:2.5 | r:4 | r:1 C#5:.5 A4:2.5 | r:4 | r:4 |', takt: 33, v: 0.45);
  flaeche.spiele('D3+A3+F4:4 | C#3+A3+F4:4 | C3+A3+F4:4 | B2+G#3+F4:4 | Bb2+G3+E4:4 | A2+G3+C#4:4 | D3+A3+F4:4 | A2+E3+A3:4@.35 |', takt: 33, v: 0.42);
  bass.spiele('D2:4 | C#2:4 | C2:4 | B1:4 | Bb1:4 | A1:4 | D2:4 | r:4 |', takt: 33, v: 0.5);

  final uhr = p.stimme('uhr', klang: uhrtick, pegel: -36, hall: 0.25, lage: 0.25, locker: 0);
  uhr.muster('5.3.4.3.', anzahl: 8);
  uhr.muster('5.3.4.3.', takt: 33, anzahl: 8);
  return p;
}

/// Verhör „Setzen Sie sich“: Kontrabass und Uhr laufen im Kreis, das E-Piano
/// lässt Fragen stehen. Die zweite Spur ist der Druck: Herzschlag, zitternde
/// Streicher, ein Klavier, das nicht mehr aufhört. Die App blendet sie ein, je
/// näher eine Lüge am Platzen ist.
Partitur verhoer() {
  final p = Partitur(tempo: 88, zaehler: 4, takte: 32, swing: 0.56, raum: Raum.zimmer, samen: 411);

  final bass = p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.05, locker: 0.008);
  const kreis = 'D2:1 r:.5 D2:.5@.5 F2:1 E2:1 | D2:1 r:.5 D2:.5@.5 Ab2:1 G2:1 | ';
  const kreis2 = 'G1:1 r:.5 G1:.5@.5 Bb1:1 A1:1 | D2:1 r:.5 D2:.5@.5 C#2:1 A1:1 | ';
  bass.spiele('$kreis$kreis$kreis2 Bb1:1 r:.5 Bb1:.5@.5 E2:1 Eb2:1 | A1:1.5 A1:.5@.5 C#2:1 E2:1 |', v: 0.68);
  bass.spiele('$kreis$kreis$kreis2 Bb1:1 r:.5 Bb1:.5@.5 E2:1 Eb2:1 | D2:2 r:1 A1:1 |', takt: 9, v: 0.68);
  bass.spiele(
      'Eb2:1 r:.5 Eb2:.5@.5 Gb2:1 F2:1 | Eb2:1 r:.5 Eb2:.5@.5 A2:1 Ab2:1 | D2:1 r:.5 D2:.5@.5 F2:1 E2:1 | D2:1 r:.5 D2:.5@.5 Ab2:1 G2:1 | '
      'Bb1:1 r:.5 Bb1:.5@.5 D2:1 Db2:1 | C2:1 r:.5 C2:.5@.5 E2:1 Eb2:1 | Bb1:1 r:.5 Bb1:.5@.5 E2:1 Eb2:1 | A1:1 A1:1 C#2:1 E2:1 |',
      takt: 17,
      v: 0.7);
  bass.spiele('$kreis$kreis$kreis2 Bb1:1 r:.5 Bb1:.5@.5 E2:1 Eb2:1 | A1:2 r:2 |', takt: 25, v: 0.66);

  final uhr = p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.12, lage: 0.35, locker: 0);
  uhr.muster('6.4.5.4.', anzahl: 32);
  final tipp = p.stimme('besen', klang: besenTipp, pegel: -34, hall: 0.12, lage: -0.15);
  tipp.muster('...4..3....4.2..', anzahl: 32, takteJeMuster: 2);

  final ep = p.stimme('epiano', klang: epiano, pegel: -25, hall: 0.3, lage: -0.3, locker: 0.012, nach: (b) => b.tremolo(3.8, 0.35));
  ep.spiele(
      'r:4 | r:1.5 F3+B3+E4:2.5 | r:4 | r:1.5 F3+Ab3+D4:2.5@.42 | r:.5 Bb3+D4+F4:3.5 | r:4 | r:1.5 Ab3+D4+E4:2.5 | r:1 G3+C#4+F4:3@.42 | '
      'r:4 | r:1.5 F3+B3+E4:2.5 | r:2.5 E4:.5 F4:1 | r:1.5 F3+Ab3+D4:2.5@.42 | r:.5 Bb3+D4+F4:3.5 | r:4 | r:1.5 Ab3+D4+E4:2.5 | F3+A3+C#4+E4:4@.4 |',
      v: 0.5);
  ep.spiele('r:4 | r:1.5 F3+B3+E4:2.5 | r:4 | r:1.5 F3+Ab3+D4:2.5@.42 | r:.5 Bb3+D4+F4:3.5 | r:4 | r:1.5 Ab3+D4+E4:2.5 | r:4 |', takt: 25, v: 0.48);

  // Die Fragen: gestopfte Trompete, immer nur die halbe Phrase.
  final tr = p.stimme('trompete', linie: LinienArt.trompete, pegel: -25, hall: 0.4, lage: 0.2, locker: 0.02, kette: [() => Filter.hoch(300), () => Filter.hochRegal(5000, -6)]);
  tr.spiele('r:4 | r:4 | r:1 D4:.5 F4:2.5 | r:4 | r:4 | r:1 D4:.5 F4:.5 Ab4:2 | r:4 | r:4 |', takt: 9, v: 0.5);
  final vib = p.stimme('vibraphon', klang: vibraphon, pegel: -26, hall: 0.4, lage: 0.3, locker: 0.012, nach: (b) => b.tremolo(5, 0.4));
  vib.spiele(
      'r:1 Bb4:.5 Gb4:.5 Eb5:2 | r:2 D5:.5 Eb5:.5 Bb4:1 | r:1 A4:.5 F4:.5 C#5:2 | r:2 C#5:.5 D5:.5 Ab4:1 | '
      'r:1 Ab4:.5 F4:.5 D5:2 | r:1 Bb4:.5 G4:.5 E5:2 | r:1 D5:.5 E5:.5 Ab5:2 | G5:.5 E5:.5 C#5:.5 Bb4:.5 A4:2 |',
      takt: 17,
      v: 0.5);

  // --- Der Druck ---
  final herz = p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.08, locker: 0, stamm: 'spannung');
  herz.muster('8.8.', anzahl: 32, dauer: 0.8);
  final zitter = p.stimme('zitter', klang: zitterstreicher, pegel: -24, hall: 0.35, lage: -0.2, stamm: 'spannung');
  zitter.spiele('D4+F4:4 | D4+Ab4:4 | D4+F4:4 | D4+Ab4:4 | D4+Bb4:4 | D4+F4:4 | E4+Ab4:4 | E4+G4+C#5:4 | ', v: 0.5);
  zitter.spiele('F4+A4:4 | F4+B4:4 | F4+A4:4 | F4+B4:4 | F4+Bb4:4 | F4+A4:4 | E4+Ab4+D5:4 | F4+A4+C#5:4 | ', takt: 9, v: 0.58);
  zitter.spiele('Gb4+Bb4:4 | Gb4+C5:4 | F4+A4:4 | F4+B4:4 | F4+Ab4+D5:4 | G4+Bb4+E5:4 | Ab4+D5+F5:4 | G4+C#5+E5:4 | ', takt: 17, v: 0.68);
  zitter.spiele('D4+F4+C#5:4 | D4+Ab4+C5:4 | D4+F4+B4:4 | D4+Ab4+Bb4:4 | D4+G4+Bb4:4 | D4+F4+A4:4 | E4+Ab4+D5:4 | E4+G4+C#5:3 r:1 |', takt: 25, v: 0.62);
  final kl = p.stimme('klavier', klang: barklavier, pegel: -23.5, hall: 0.2, lage: 0.1, locker: 0.004, stamm: 'spannung');
  kl.muster('5.35.35.', anzahl: 8, takt: 9, ton: 'D3', dauer: 0.4);
  kl.zerlege('D3+Eb3+A3 D3+Eb3+Ab3 D3+E3+A3 D3+E3+Ab3 D3+F3+Ab3 C3+E3+Bb3 D3+E3+Ab3 C#3+E3+Bb3', '01020102', takt: 17, v: 0.5);
  kl.zerlege('D3+F3+C#4 D3+F3+C4 D3+F3+B3 D3+F3+Bb3 D3+G3+Bb3 D3+F3+A3 D3+E3+Ab3 C#3+E3+A3', '01210121', takt: 25, v: 0.54);
  final kurz = p.stimme('stoesse', klang: staccato, pegel: -25, hall: 0.2, lage: -0.1, stamm: 'spannung');
  kurz.muster('..5..5....5.5...', takt: 17, anzahl: 8, ton: 'D3', dauer: 0.25);
  kurz.muster('..6..6..6.6..6..', takt: 25, anzahl: 7, ton: 'D3', dauer: 0.25);
  final pauke_ = p.stimme('pauke', klang: pauke, pegel: -28, hall: 0.25, stamm: 'spannung');
  pauke_.spiele('D2:4 | r:4 | r:4 | r:4 | D2:4 | r:4 | r:4 | A1:2 A1:2 |', takt: 17, v: 0.7);
  pauke_.spiele('D2:2 D2:2 | r:4 | D2:2 D2:2 | r:4 | D2:2 D2:2 | r:4 | A1:2 A1:2 | A1:3 r:1 |', takt: 25, v: 0.7);
  return p;
}

/// Das Kontor „Wir schneiden nur“: ein kalter, höflicher Walzer für Cembalo und
/// Spieluhr. Statt Trommeln arbeitet eine Schere, und an den Enden der Phrasen
/// fehlt jedes Mal ein Stück: Es ist abgeschnitten.
Partitur kontor() {
  final p = Partitur(tempo: 126, zaehler: 3, takte: 64, raum: Raum.saal, samen: 421);

  // Ein Takt Stille nach jedem Schnitt: Takte 8, 16, 24 …
  const akkA = 'D3+A3+F4 D3+A3+F4 C#3+A3+E4 C#3+G3+E4 C3+A3+F4 B2+G#3+F4 Bb2+G3+E4 r';
  const akkB = 'G2+Bb3+D4 G2+Bb3+D4 D3+A3+F4 D3+A3+F4 E3+G#3+D4 E3+G#3+B3 A2+G3+C#4 r';
  const akkC = 'Bb2+F3+D4 Bb2+F3+D4 F2+C4+A3 F2+C4+A3 Eb3+G3+Bb3 E3+Bb3+C#4 A2+E3+C#4 r';
  final cemb = p.stimme('cembalo', klang: cembalo, pegel: -25, hall: 0.22, lage: -0.3, locker: 0.004);
  cemb.zerlege(akkA, '012', v: 0.5);
  cemb.zerlege(akkA, '012', takt: 9, v: 0.52);
  cemb.zerlege(akkB, '012', takt: 17, v: 0.52);
  cemb.zerlege(akkA, '012121', takt: 25, v: 0.5);
  cemb.zerlege(akkC, '012121', takt: 33, v: 0.52);
  cemb.zerlege(akkB, '012121', takt: 41, v: 0.54);
  cemb.zerlege(akkA, '012', takt: 49, v: 0.5);
  cemb.zerlege('D3+A3+F4 C#3+A3+E4 C3+A3+F4 B2+G#3+F4 Bb2+G3+E4 A2+G3+C#4 D3+A3+F4 r', '012', takt: 57, v: 0.46);

  final bass = p.stimme('bass', klang: pizzicato, pegel: -25, hall: 0.2, lage: 0.05, locker: 0.004);
  bass.spiele('D2:3 | A1:3 | C#2:3 | A1:3 | C2:3 | B1:3 | Bb1:2 A1:1 | r:3 |', takt: 9, v: 0.6);
  bass.spiele('G1:3 | D2:3 | D2:3 | A1:3 | E2:3 | B1:3 | A1:2 C#2:1 | r:3 |', takt: 17, v: 0.6);
  bass.spiele('D2:3 | A1:3 | C#2:3 | A1:3 | C2:3 | B1:3 | Bb1:2 A1:1 | r:3 |', takt: 25, v: 0.6);
  bass.spiele('Bb1:3 | F2:3 | F1:3 | C2:3 | Eb2:3 | E2:3 | A1:2 C#2:1 | r:3 |', takt: 33, v: 0.64);
  bass.spiele('G1:3 | D2:3 | D2:3 | A1:3 | E2:3 | B1:3 | A1:2 C#2:1 | r:3 |', takt: 41, v: 0.66);
  bass.spiele('D2:3 | A1:3 | C#2:3 | A1:3 | C2:3 | B1:3 | Bb1:2 A1:1 | r:3 |', takt: 49, v: 0.56);

  final uhr = p.stimme('spieluhr', klang: spieluhr, pegel: -24, hall: 0.4, lage: 0.3, locker: 0.006);
  const lied = 'D5:1 F5:2 | C#6:2 A5:1 | r:1 C#5:1 E5:1 | A5:3 | D5:1 F5:1 A5:1 | G#5:2 F5:1 | E5:1 G5:1 C#5:.5 r:.5 | r:3 | ';
  uhr.spiele(lied, takt: 9, v: 0.55);
  uhr.spiele('Bb5:1 A5:1 G5:1 | D5:3 | F5:1 E5:1 D5:1 | A5:3 | G#5:1 B5:1 D6:1 | F6:2 E6:1 | C#6:1 Bb5:1 G5:.5 r:.5 | r:3 |', takt: 17, v: 0.55);
  uhr.spiele(lied, takt: 49, v: 0.5);
  uhr.spiele('D5:1 F5:2 | r:3 | D5:1 F5:2 | r:3 | D5:1 F5:2 | r:3 | D5:1@.4 F5:1.5@.4 r:.5 | r:3 |', takt: 57, v: 0.45);

  final fl = p.stimme('floete', linie: LinienArt.altflote, pegel: -23.5, hall: 0.45, lage: 0.1, locker: 0.012);
  fl.spiele('D5:3 | C#5:1.5 D5:.5 E5:1 | A4:3 | r:1 G4:1 A4:1 | C5:2 A4:1 | B4:2 G#4:1 | G4:1 E4:1 C#4:.5 r:.5 | r:3 |', takt: 25, v: 0.5);
  final th = p.stimme('theremin', linie: LinienArt.theremin, pegel: -24.5, hall: 0.5, lage: -0.1, locker: 0.015);
  th.spiele('F5:2 D5:1 | Bb4:3 | A5:2 F5:1 | C5:3 | G5:2 Eb5:1 | E5:1 G5:1 Bb5:1 | A5:2 C#5:.5 r:.5 | r:3 |', takt: 33, v: 0.5);
  th.spiele('Bb5:2 G5:1 | D5:3 | A5:2 F5:1 | D5:3 | G#5:1 B5:1 D6:1 | F5:2 E5:1 | C#5:2 A4:.5 r:.5 | r:3 |', takt: 41, v: 0.54);

  final glas_ = p.stimme('glas', klang: glas, pegel: -30, hall: 0.5, lage: 0.4);
  glas_.zerlege('F5+A5+D6 F5+A5+D6 E5+A5+C#6 E5+G5+C#6 F5+A5+C6 F5+G#5+B5 E5+G5+Bb5 r', '.1.2.1', takt: 41, v: 0.4);
  final st = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4);
  st.spiele('D4+F4:3 | D4+F4:3 | C4+F4:3 | C4+F4:3 | Bb3+Eb4:3 | Bb3+E4:3 | A3+C#4:2.5 r:.5 | r:3 |', takt: 33, v: 0.5);
  st.spiele('Bb3+D4:3 | Bb3+D4:3 | A3+D4+F4:3 | A3+D4+F4:3 | G#3+D4+F4:3 | G#3+D4+E4:3 | G3+C#4+E4:2.5 r:.5 | r:3 |', takt: 41, v: 0.55);

  // Die Schere: klein und genau auf zwei und drei, am Ende der große Schnitt.
  final sch = p.stimme('schere', klang: schere, pegel: -31, hall: 0.12, lage: -0.15, locker: 0.002);
  for (var t = 1; t <= 57; t += 8) {
    sch.muster(t < 9 ? '.4.' : '.53', takt: t, anzahl: 6, ton: 'C5', dauer: 0.2);
  }
  final schnitt = p.stimme('schnitt', klang: schere, pegel: -29, hall: 0.35, lage: 0.2, locker: 0);
  for (var t = 7; t <= 64; t += 8) {
    schnitt.spiele('r:2.3 E4:.7 |', takt: t, v: 0.9);
  }
  final papier = p.stimme('besen', klang: besenKreis, pegel: -37, hall: 0.12, lage: 0.2);
  papier.muster('5..', takt: 25, anzahl: 6, dauer: 1.4);
  papier.muster('5..', takt: 33, anzahl: 6, dauer: 1.4);
  papier.muster('5..', takt: 41, anzahl: 6, dauer: 1.4);
  return p;
}

/// „Nachtradio“: das Bett unter der Sendung. Warme Flächen, E-Piano und eine
/// müde Drum-Machine, wie man um halb zwei Uhr nachts klingt, wenn man seit
/// vierzig Jahren sendet. Freundlich, und genau das ist das Unheimliche.
Partitur nachtradio() {
  final p = Partitur(tempo: 72, zaehler: 4, takte: 32, swing: 0.58, raum: Raum.saal, samen: 431, glanz: 0.5);

  const akk = 'Bb2+F3+A3+D4 A2+G3+C4+E4 D3+F3+A3+C4 D3+F3+B3+E4 G2+F3+Bb3+D4 C3+E3+Bb3+D4 F3+A3+C4+E4 A2+G3+C#4+F4';
  final fl = p.stimme('flaeche', klang: flaeche, pegel: -26, hall: 0.4, lage: 0, nach: (b) => b.chor(mix: 0.4));
  for (var t = 1; t <= 25; t += 8) {
    // Ohne Grundton, damit sich Fläche und E-Piano nicht reiben.
    fl.begleite('F4+A4+D5 G4+C5+E5 F4+A4+C5 B4+D5 F4+Bb4+D5 G4+Bb4+D5 A4+C5+E5 G4+C#5+F5', const ['0:4'], takt: t, v: 0.45);
  }
  final ep = p.stimme('epiano', klang: epiano, pegel: -24.5, hall: 0.28, lage: -0.25, locker: 0.014, nach: (b) => b.tremolo(4.1, 0.4));
  ep.begleite(akk, const ['0:1.8@.5 2.5:1.3@.38', '.5:1.4@.42 3:.9@.36'], v: 0.45);
  ep.begleite(akk, const ['0:1.8@.5 2.5:1.3@.38', '.5:1.4@.42 3:.9@.36'], takt: 9, v: 0.45);
  ep.begleite(akk, const ['0:2.5@.44', '1:2.4@.4'], takt: 17, v: 0.45);
  ep.begleite(akk, const ['0:1.8@.5 2.5:1.3@.38', '.5:1.4@.42 3:.9@.36'], takt: 25, v: 0.45);

  final bass = p.stimme('bass', klang: synthbass, pegel: -24, hall: 0.04, locker: 0.006);
  const gang = 'Bb1:2.5 Bb1:.5@.5 F2:1 | A1:2.5 A1:.5@.5 E2:1 | D2:2.5 D2:.5@.5 A1:1 | D2:3 F2:1 | G1:2.5 G1:.5@.5 D2:1 | C2:2.5 C2:.5@.5 G1:1 | F1:2.5 F1:.5@.5 C2:1 | A1:3 C#2:1 | ';
  bass.spiele(gang, v: 0.62);
  bass.spiele(gang, takt: 9, v: 0.64);
  bass.spiele('Bb1:4 | A1:4 | D2:4 | D2:4 | G1:4 | C2:4 | F1:4 | A1:4 |', takt: 17, v: 0.55);
  bass.spiele(gang, takt: 25, v: 0.62);

  final gr = p.stimme('trommel', klang: grossetrommel, pegel: -28, hall: 0.05);
  gr.muster('7....4..6.......', anzahl: 16, takteJeMuster: 1);
  gr.muster('7....4..6.......', takt: 25, anzahl: 8);
  final sn = p.stimme('neontrommel', klang: neontrommel, pegel: -31, hall: 0.2, lage: 0.05);
  sn.muster('....5.......5...', takt: 1, anzahl: 16);
  sn.muster('....5.......5...', takt: 25, anzahl: 8);
  final hh = p.stimme('hihat', klang: hihat, pegel: -37, hall: 0.08, lage: 0.3);
  hh.muster('5.3.4.3.5.3.4.32', anzahl: 32);

  final sax = p.stimme('trompete', linie: LinienArt.trompete, pegel: -23.5, hall: 0.5, lage: 0.15, locker: 0.025, kette: [() => Filter.hoch(220), () => Filter.hochRegal(5200, -6)]);
  sax.spiele(
      'r:1 F4:.5 A4:.5 D5:2 | C5:1.5 A4:.5 G4:2 | r:1 F4:.5 A4:.5 C5:1.5 B4:.5 | A4:3 r:1 | r:1 G4:.5 Bb4:.5 D5:1 F5:1 | E5:1.5 D5:.5 Bb4:2 | A4:1 C5:1 E4:2 | r:4 |',
      takt: 9,
      v: 0.52);
  final glocke = p.stimme('glas', klang: glas, pegel: -27, hall: 0.55, lage: 0.35, locker: 0.01, nach: (b) => b.echo(0.625, mix: 0.4));
  glocke.spiele('r:2 D5:.5 F5:.5 A5:1 | r:4 | r:2 C5:.5 F5:.5 E5:1 | r:4 | r:2 D5:.5 F5:.5 Bb5:1 | r:4 | r:2 E5:.5 G5:.5 C6:1 | r:3 C#5:1 |', takt: 17, v: 0.48);
  glocke.spiele('r:4 | r:2.5 E5:.5 C5:1 | r:4 | r:2.5 B5:.5 A5:1 | r:4 | r:2.5 D5:.5 E5:1 | r:4 | r:4 |', takt: 25, v: 0.42);
  return p;
}

/// Rätsel „Kopf über Papier“: Zupfstreicher und Celesta reichen sich kleine
/// Figuren zu. Neugierig, nie drängend, damit man dabei denken kann.
Partitur raetsel() {
  final p = Partitur(tempo: 100, zaehler: 4, takte: 40, swing: 0.55, raum: Raum.zimmer, samen: 441, glanz: 1);

  final zupf = p.stimme('zupf', klang: pizzicato, pegel: -24, hall: 0.2, lage: -0.3, locker: 0.006);
  const a = 'D3:.5 r:.5 A3:.5 D4:.5 r:.5 F3:.5 B3:.5 r:.5 | D3:.5 r:.5 A3:.5 C4:.5 r:.5 F3:.5 A3:.5 r:.5 | '
      'G2:.5 r:.5 D3:.5 B3:.5 r:.5 F3:.5 B3:.5 r:.5 | A2:.5 r:.5 E3:.5 C4:.5 r:.5 G3:.5 C#4:.5 r:.5 | ';
  const b = 'F2:.5 r:.5 C3:.5 A3:.5 r:.5 E3:.5 A3:.5 r:.5 | E2:.5 r:.5 B2:.5 G3:.5 r:.5 D3:.5 G3:.5 r:.5 | '
      'Bb2:.5 r:.5 F3:.5 D4:.5 r:.5 A3:.5 D4:.5 r:.5 | A2:.5 r:.5 E3:.5 G3:.5 r:.5 C#4:.5 E4:.5 r:.5 | ';
  zupf.spiele('$a$a', v: 0.52);
  zupf.spiele('$a$a', takt: 9, v: 0.54);
  zupf.spiele('$b$b', takt: 17, v: 0.54);
  zupf.spiele('$a$a', takt: 25, v: 0.52);
  zupf.spiele('$a D3:.5 r:.5 A3:.5 D4:.5 r:2 | r:4 | G2:.5 r:.5 D3:.5 B3:.5 r:2 | A2:.5 r:3.5 |', takt: 33, v: 0.48);

  final cel = p.stimme('celesta', klang: celesta, pegel: -24.5, hall: 0.35, lage: 0.35, locker: 0.008);
  cel.spiele('r:4 | r:2 D5:.5 F5:.5 r:1 | r:4 | r:2 C#6:.5 A5:.5 r:1 | r:4 | r:2 D5:.5 F5:.5 r:1 | r:1 B5:.5 G5:.5 F5:1 r:1 | E5:.5 G5:.5 C#6:1 r:2 |', v: 0.5);
  cel.spiele(
      'A5:.5 r:.5 F5:.5 D5:.5 r:.5 B5:.5 A5:1 | r:4 | G5:.5 r:.5 F5:.5 D5:.5 r:.5 B4:.5 D5:1 | r:4 | A5:.5 r:.5 F5:.5 D5:.5 r:.5 C6:.5 B5:1 | r:4 | G5:.5 B5:.5 D6:.5 F6:.5 E6:1 r:1 | C#6:.5 A5:.5 G5:.5 E5:.5 r:2 |',
      takt: 25,
      v: 0.48);

  final klar = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.3, lage: 0.05, locker: 0.012);
  klar.spiele(
      'D4:.5 F4:.5 A4:1 B4:.5 A4:1.5 | r:1 F4:.5 G4:.5 A4:1 D4:1 | B4:1 A4:.5 G4:.5 F4:.5 D4:1.5 | E4:.5 G4:.5 C#5:1.5 A4:1.5 | '
      'D4:.5 F4:.5 A4:1 C5:.5 B4:1.5 | r:1 A4:.5 B4:.5 C5:1 A4:1 | D5:1 B4:.5 G4:.5 F4:.5 D4:1.5 | C#4:.5 E4:.5 G4:1 A4:2 |',
      takt: 9,
      v: 0.5,
      laenge: 0.9);
  klar.spiele('r:4 | r:4 | r:4 | r:4 | A4:1.5 C5:.5 E5:1 C5:1 | B4:1.5 G4:.5 E4:2 | D5:1.5 C5:.5 A4:1 F4:1 | G4:1 E4:1 C#4:1 r:1 |', takt: 17, v: 0.5);

  final vib = p.stimme('vibraphon', klang: vibraphon, pegel: -26, hall: 0.35, lage: -0.1, locker: 0.012, nach: (b) => b.tremolo(5.4, 0.3));
  vib.spiele('A4+E5:2 C5:.5 E5:1.5 | G4+D5:2 B4:.5 D5:1.5 | F4+D5:2 A4:.5 C5:1.5 | G4+C#5:2 E5:.5 G5:1.5 | A4+E5:4 | G4+D5:4 | F4+D5:4 | G4+C#5:4 |', takt: 17, v: 0.48);
  final bass = p.stimme('bass', klang: kontrabass, pegel: -26, hall: 0.05, locker: 0.008);
  bass.spiele('D2:3 A1:1 | D2:3 C2:1 | G1:3 B1:1 | A1:3 C#2:1 | D2:3 A1:1 | D2:3 C2:1 | G1:3 B1:1 | A1:2 E2:1 C#2:1 |', takt: 9, v: 0.55);
  bass.spiele('F1:3 C2:1 | E2:3 B1:1 | Bb1:3 F2:1 | A1:3 C#2:1 | F1:3 C2:1 | E2:3 B1:1 | Bb1:3 F2:1 | A1:2 E2:1 C#2:1 |', takt: 17, v: 0.58);
  bass.spiele('D2:3 A1:1 | D2:3 C2:1 | G1:3 B1:1 | A1:3 C#2:1 | D2:3 A1:1 | D2:3 C2:1 | G1:3 B1:1 | A1:2 E2:1 C#2:1 |', takt: 25, v: 0.55);
  final holz = p.stimme('holz', klang: randschlag, pegel: -36, hall: 0.18, lage: 0.4);
  holz.muster('...4..3....3..4.', takt: 9, anzahl: 24, takteJeMuster: 2);
  final tick = p.stimme('besen', klang: besenTipp, pegel: -36, hall: 0.1, lage: -0.2);
  tick.muster('..4...5.', takt: 5, anzahl: 32);
  return p;
}

/// Archiv „Fünf Dienstbücher“: Staub, eine Schreibtischlampe und die Schrift
/// von Leuten, die längst tot sind. Klavier und Akkordeon, sehr leise.
Partitur archiv() {
  final p = Partitur(tempo: 66, zaehler: 3, takte: 40, raum: Raum.saal, samen: 451, glanz: 1);
  final kl = p.stimme('klavier', klang: pedalklavier, pegel: -23.5, hall: 0.3, lage: -0.15, locker: 0.014);
  const li = 'D3+A3+F4 C3+A3+E4 Bb2+F3+D4 A2+E3+C4 G2+D3+Bb3 F2+C3+A3 E2+Bb2+G3 A2+E3+G3';
  const li2 = 'F2+C3+A3 C3+G3+E4 D3+A3+F4 A2+E3+C4 Bb2+F3+D4 G2+D3+Bb3 E2+Bb2+G3 A2+E3+C#4';
  kl.zerlege(li, '0.1.2.', v: 0.36, halten: 2);
  kl.zerlege(li, '012121', takt: 9, v: 0.38, halten: 1.6);
  kl.zerlege(li2, '012121', takt: 17, v: 0.4, halten: 1.6);
  kl.zerlege(li, '012121', takt: 25, v: 0.38, halten: 1.6);
  kl.zerlege(li, '0.1.2.', takt: 33, v: 0.34, halten: 2);
  final ob = p.stimme('oben', klang: pedalklavier, pegel: -23, hall: 0.35, lage: 0.15, locker: 0.014);
  ob.spiele('r:3 | r:3 | r:3 | r:3 | D5:.5 F5:2.5 | r:3 | C#5:.5 E5:2.5 | r:3 |', v: 0.42);
  ob.spiele('A4:1.5 D5:.5 F5:1 | E5:2 C5:1 | D5:1.5 C5:.5 A4:1 | C5:3 | Bb4:1.5 A4:.5 G4:1 | A4:2 F4:1 | G4:1.5 A4:.5 Bb4:1 | A4:3 |', takt: 9, v: 0.48);
  ob.spiele('A4:1 r:2 | r:3 | F5:1 r:2 | r:3 | D5:.5 F5:2.5 | r:3 | D5:.5 E5:2.5 | r:3 |', takt: 33, v: 0.4);

  final ak = p.stimme('akkordeon', klang: akkordeon, pegel: -25, hall: 0.4, lage: 0.25, locker: 0.02);
  ak.spiele('C5:2 A4:1 | G4:3 | F4:1 A4:1 D5:1 | C5:3 | D5:2 Bb4:1 | G4:2 Bb4:1 | D5:1 C#5:1 Bb4:1 | A4:3 |', takt: 17, v: 0.42);
  final ce = p.stimme('cello', linie: LinienArt.cello, pegel: -24, hall: 0.4, lage: 0.05, locker: 0.022);
  ce.spiele('F3:3 | E3:2 G3:1 | F3:3 | E3:3 | D3:2 F3:1 | D3:3 | E3:2 G3:1 | E3:2 r:1 |', takt: 17, v: 0.45);
  ce.spiele('A3:1.5 D4:.5 F4:1 | E4:2 C4:1 | D4:1.5 C4:.5 A3:1 | C4:3 | Bb3:1.5 A3:.5 G3:1 | A3:2 F3:1 | G3:1.5 A3:.5 C#4:1 | D4:2 r:1 |', takt: 25, v: 0.52);
  final cel = p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.5, lage: 0.4, locker: 0.012);
  cel.spiele('r:3 | r:1 E5:.5 G5:.5 C6:1 | r:3 | r:1 E5:.5 A5:.5 C6:1 | r:3 | r:1 C5:.5 F5:.5 A5:1 | r:3 | r:1 G5:.5 E5:.5 C#5:1 |', takt: 25, v: 0.4);
  final st = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -29, hall: 0.45, lage: -0.05);
  st.spiele('A3+D4:3 | A3+C4:3 | F3+Bb3:3 | E3+A3:3 | D3+G3:3 | C3+F3:3 | Bb2+E3:3 | A2+E3:3 |', takt: 9, v: 0.4);
  st.spiele('A3+C4:3 | G3+C4:3 | A3+D4:3 | A3+C4:3 | F3+Bb3:3 | G3+Bb3:3 | G3+Bb3:3 | G3+C#4:3 |', takt: 17, v: 0.42);
  st.spiele('A3+D4:3 | A3+C4:3 | F3+Bb3:3 | E3+A3:3 | D3+G3:3 | C3+F3:3 | Bb2+E3:3 | A2+E3:3 |', takt: 25, v: 0.42);
  return p;
}

/// Geständnis „Das ganze Blatt“: Jemand liest vor, was unten stand. Klavier
/// links, Geige rechts, zum ersten Mal ohne Lücke, und am Ende steht Dur.
Partitur gestaendnis() {
  final p = Partitur(tempo: 63, zaehler: 4, takte: 28, raum: Raum.saal, samen: 461, glanz: 1);
  final kl = p.stimme('klavier', klang: pedalklavier, pegel: -23, hall: 0.3, lage: -0.3, locker: 0.014);
  kl.spiele('D4:.5 F4:3.5 | r:4 | D4:.5 F4:3.5 | r:4 |', v: 0.48);
  kl.zerlege('D3+A3+D4+F4 C3+A3+D4+F4 Bb2+F3+Bb3+D4 A2+E3+A3+C#4 G2+D3+Bb3+D4 E2+Bb2+G3+D4 A2+E3+G3+D4 A2+E3+G3+C#4', '01232123', takt: 5, v: 0.4, halten: 1.8);
  kl.zerlege('Bb2+F3+A3+D4 C3+G3+Bb3+E4 A2+E3+A3+C4 D3+A3+C4+F4 G2+D3+Bb3+D4 C3+G3+Bb3+E4 F2+C3+A3+C4 A2+E3+G3+C#4', '01232123', takt: 13, v: 0.46, halten: 1.8);
  kl.zerlege('D3+A3+D4+F#4 G2+D3+B3+D4 D3+A3+D4+F#4 A2+E3+G3+C#4 B2+F#3+A3+D4 G2+D3+B3+E4 A2+E3+G3+C#4 D3+A3+D4+F#4', '01232123', takt: 21, v: 0.42, halten: 1.8);

  final ge = p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.45, lage: 0.35, locker: 0.02);
  ge.spiele('r:4 | r:1 C#5:.5@.4 A4:2.5@.4 | r:4 | r:1 B4:.5@.42 G#4:2.5@.42 |', v: 0.4);
  ge.spiele('F4:1 A4:1 D5:2 | C5:1.5 Bb4:.5 A4:2 | D5:1 Bb4:1 F5:2 | E5:3 r:1 | D5:1 Bb4:1 G4:1 Bb4:1 | D5:1.5 C5:.5 Bb4:2 | A4:2 D5:1 E5:1 | C#5:3 r:1 |', takt: 5, v: 0.52);
  ge.spiele('F5:2 E5:1 D5:1 | E5:1.5 D5:.5 C5:2 | C5:1 E5:1 A5:2 | F5:3 r:1 | Bb5:2 A5:1 G5:1 | E5:1 G5:1 C6:2 | A5:3 G5:1 | E5:2 C#5:1 r:1 |', takt: 13, v: 0.62);
  ge.spiele('F#5:2 A5:2 | B5:1.5 A5:.5 G5:2 | F#5:1 E5:1 D5:2 | E5:3 r:1 | D5:1 F#5:1 A5:2 | G5:1 F#5:1 E5:2 | D5:1 E5:1 C#5:2 | D5:3 r:1 |', takt: 21, v: 0.5);

  final ce = p.stimme('cello', linie: LinienArt.cello, pegel: -24, hall: 0.4, lage: -0.05, locker: 0.022);
  ce.spiele('D3:4 | E3:2 G3:2 | E3:4 | F3:2 A3:2 | D3:2 Bb2:2 | E3:4 | A3:2 F3:2 | E3:3 r:1 |', takt: 13, v: 0.5);
  ce.spiele('A3:4 | G3:2 B3:2 | A3:4 | G3:2 E3:2 | F#3:4 | G3:2 B3:2 | A3:2 G3:2 | F#3:3 r:1 |', takt: 21, v: 0.45);
  final st = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.45);
  st.spiele('D3+A3+F4:4@.3 | C#3+A3+F4:4@.3 | C3+A3+F4:4@.3 | B2+G#3+F4:4@.3 | ', v: 0.35);
  st.spiele('D3+F3+A3:4 | C3+F3+A3:4 | Bb2+F3+D4:4 | A2+E3+C#4:4 | G2+Bb3+D4:4 | E3+Bb3+D4:4 | A2+G3+D4:4 | A2+G3+C#4:4 |', takt: 5, v: 0.4);
  st.spiele('Bb2+A3+D4:4 | C3+Bb3+E4:4 | A2+A3+C4:4 | D3+A3+F4:4 | G2+Bb3+D4:4 | C3+Bb3+E4:4 | F3+A3+C4:4 | A2+G3+C#4:4 |', takt: 13, v: 0.48);
  st.spiele('D3+A3+F#4:4 | G2+B3+D4:4 | D3+A3+F#4:4 | A2+G3+C#4:4 | B2+A3+D4:4 | G2+B3+E4:4 | A2+G3+C#4:4 | D3+A3+F#4:4 |', takt: 21, v: 0.42);
  final cel = p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.55, lage: 0.5, locker: 0.012);
  cel.spiele('D5:.5 F#5:.5 C#6:.5 A5:2.5 | r:4 | r:4 | r:4 | D5:.5 F#5:.5 C#6:.5 A5:2.5 | r:4 | r:4 | D5:.5@.4 F#5:.5@.4 C#6:.5@.4 A5:2.5@.4 |', takt: 21, v: 0.45);
  return p;
}

// --- Einsätze der Geschichte -----------------------------------------------------

Partitur _einsatz(double tempo, int takte, double nachklang, int samen, {Raum Function() raum = Raum.saal}) =>
    Partitur(tempo: tempo, zaehler: 4, takte: takte, raum: raum, ring: false, nachklang: nachklang, samen: samen);

/// Erkennungsmelodie des „Nachtradios“: acht Töne, für jede Akte einer. Vor
/// jeder Folge fehlt genau der Ton ihrer Akte ([fehlt], ab 1), so wie die
/// Sendung jedes Mal eine Sache weglässt. Mit 0 ist sie vollständig; so
/// erklingt sie erst im Finale.
Partitur nachtradioRuf(int fehlt) {
  const toene = ['D5', 'F5', 'C#6', 'A5', 'Bb5', 'G5', 'E5', 'D5'];
  const dauer = [0.5, 0.5, 1.0, 1.0, 0.5, 0.5, 1.0, 3.0];
  final zeile = [for (final (i, t) in toene.indexed) '${i + 1 == fehlt ? 'r' : t}:${dauer[i]}'].join(' ');
  final p = _einsatz(92, 2, 2.6, 471);
  p.stimme('glas', klang: glas, pegel: -21, hall: 0.4, lage: 0.1, locker: 0.004, nach: (b) => b.echo(0.49, mix: 0.25)).spiele(zeile, v: 0.6);
  p.stimme('vibraphon', klang: vibraphon, pegel: -23, hall: 0.35, lage: -0.15, locker: 0.004, nach: (b) => b.tremolo(5.2, 0.35)).spiele(zeile, v: 0.55);
  p.stimme('flaeche', klang: flaeche, pegel: -27, hall: 0.4, nach: (b) => b.chor(mix: 0.4)).spiele('Bb3+D4+F4+A4:4 | A3+C#4+G4:2 F3+A3+D4:2 |', v: 0.5);
  p.stimme('bass', klang: synthbass, pegel: -25, hall: 0.05).spiele('Bb1:4 | A1:2 D2:2 |', v: 0.55);
  return p;
}

/// Ein Schattenriss: Die Schere schneidet, etwas aus schwarzem Papier bleibt liegen.
Partitur stichRiss() {
  final p = _einsatz(80, 1, 4, 472, raum: Raum.gewoelbe);
  p.stimme('schere', klang: schere, pegel: -22, hall: 0.25, lage: 0.1, locker: 0).spiele('E4:.75 A4:.25@.6 E4:3 |', v: 0.95);
  p.stimme('spieluhr', klang: spieluhr, pegel: -24, hall: 0.5, lage: 0.3, locker: 0.004).spiele('r:1.25 D5:.25 F5:2.5 |', v: 0.55);
  p.stimme('klavier', klang: pedalklavier, pegel: -23, hall: 0.3, lage: -0.1).spiele('r:1.25 D1+D2+Ab2:2.75 |', v: 0.7);
  p.stimme('zitter', klang: zitterstreicher, pegel: -28, hall: 0.4, lage: -0.2).spiele('r:1.25 D4+Ab4+Bb4:2.75 |', v: 0.45);
  p.stimme('papier', klang: besenKreis, pegel: -33, hall: 0.2, lage: 0.2).spiele('r:1 A4:3 |', v: 0.6);
  return p;
}

/// Die andere Hälfte ist gefunden: Links beginnt es, rechts geht es weiter,
/// und zum Schluss klingt beides zusammen in Dur.
Partitur stichHaelfte() {
  final p = _einsatz(84, 2, 3.6, 473);
  p.stimme('klavier', klang: pedalklavier, pegel: -21.5, hall: 0.3, lage: -0.5, locker: 0.004).spiele('D4:.5 F4:1.5 r:2 | D3+A3+D4:4 |', v: 0.6);
  p.stimme('celesta', klang: celesta, pegel: -22, hall: 0.45, lage: 0.5, locker: 0.004).spiele('r:2 C#5:.5 A4:1.5 | F#5:.5 A5:.5 C#6:3 |', v: 0.6);
  p.stimme('streicher', klang: streicher, pegel: -25, hall: 0.45).spiele('r:2 A3+E4+G4:2 | D3+A3+D4+F#4:4 |', v: 0.55);
  p.stimme('harfe', klang: harfe, pegel: -25, hall: 0.4, lage: 0.1).spiele('r:4 | D3:.25 A3:.25 D4:.25 F#4:.25 A4:.25 D5:2.75 |', v: 0.55);
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.08).spiele('D2:2 A1:2 | D2:4 |', v: 0.6);
  return p;
}

/// Erwischt: Im Verhör platzt eine Lüge.
Partitur stichTreffer() {
  final p = _einsatz(96, 1, 2.6, 474);
  p.stimme('klavier', klang: barklavier, pegel: -20, hall: 0.22).spiele('r:.5 D2+Ab2+D3:3.5 |', v: 0.9);
  p.stimme('becken', klang: beckenwirbel, pegel: -29, hall: 0.3, lage: 0.2).spiele('A4:.5 r:3.5 |', v: 0.8);
  p.stimme('blech', klang: blech, pegel: -22.5, hall: 0.3, lage: 0.15).spiele('r:.5 F4+Ab4+C#5:.5 r:3 |', v: 0.9);
  p.stimme('pauke', klang: pauke, pegel: -23, hall: 0.25).spiele('r:.5 D2:3.5 |', v: 0.9);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.4, lage: -0.2).spiele('r:.5 D4+F4+C#5:3.5 |', v: 0.6);
  return p;
}

/// Ein neues Kapitel schlägt auf: Bass, Besen und die erste Hälfte des Motivs.
Partitur stichKapitel() {
  final p = _einsatz(76, 2, 2.8, 475);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08).spiele('D2:1.5 D2:.5@.5 A1:1 C#2:1 | D2:4 |', v: 0.7);
  p.stimme('klavier', klang: pedalklavier, pegel: -22.5, hall: 0.3, lage: -0.3).spiele('r:1 D4:.5 F4:2.5 | r:1 D4+F4+B4:3@.45 |', v: 0.55);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.4, lage: 0.35, nach: (b) => b.tremolo(5, 0.35)).spiele('r:4 | r:1.5 E5:2.5 |', v: 0.42);
  p.stimme('besen', klang: besenKreis, pegel: -33, hall: 0.15).muster('5.6.', anzahl: 2, dauer: 1.5);
  p.stimme('schere', klang: schere, pegel: -33, hall: 0.3, lage: 0.2, locker: 0).spiele('r:4 | r:3 A4:1 |', v: 0.7);
  return p;
}

/// Eine Entscheidung steht an: Der Akkord bleibt in der Luft hängen, die Uhr geht weiter.
Partitur stichWahl() {
  final p = _einsatz(60, 1, 3.6, 476);
  p.stimme('klavier', klang: pedalklavier, pegel: -23, hall: 0.35, lage: -0.15).spiele('D2+A2+E3+Bb3:4 |', v: 0.5);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.45, lage: 0.3, nach: (b) => b.tremolo(4.2, 0.45)).spiele('r:.75 C#5:1.25 E5:2 |', v: 0.42);
  p.stimme('zitter', klang: zitterstreicher, pegel: -30, hall: 0.4, lage: -0.2).spiele('r:.5 G4+Bb4:3.5 |', v: 0.4);
  p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.25, lage: 0.2, locker: 0).muster('7.5.6.5.');
  return p;
}

/// Daneben: Der Beleg passt nicht. Ein Schritt nach unten, dann nichts.
Partitur stichDaneben() {
  final p = _einsatz(92, 1, 1.8, 477);
  p.stimme('klavier', klang: filzklavier, pegel: -21, hall: 0.2).spiele('D3+Ab3:.5 C#3+G3:1.5 r:2 |', v: 0.6);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.06).spiele('D2:.5 C#2:1.5 r:2 |', v: 0.7);
  p.stimme('rand', klang: randschlag, pegel: -33, hall: 0.3, lage: 0.2).spiele('r:.5 A4:1 r:2.5 |', v: 0.6);
  return p;
}

/// Das Verhör ist zu Ende, bevor es gewonnen ist: Der Stuhl steht wieder leer.
Partitur stichAbbruch() {
  final p = _einsatz(70, 1, 3.4, 478, raum: Raum.gewoelbe);
  p.stimme('klavier', klang: barklavier, pegel: -21, hall: 0.3).spiele('D3+A3+F4:.5 Db3+Ab3+E4:.5 C3+G3+Eb4:3 |', v: 0.6);
  p.stimme('bass', klang: bassStreicher, pegel: -24, hall: 0.25).spiele('D2:.5 Db2:.5 C2:3 |', v: 0.6);
  p.stimme('pauke', klang: pauke, pegel: -26, hall: 0.3).spiele('r:1 C2:3 |', v: 0.7);
  p.stimme('riegel', klang: gleisstoss, pegel: -32, hall: 0.5, lage: 0.2).spiele('r:2 A4:2 |', v: 0.6);
  return p;
}

/// Der Bericht stimmt, die Akte geht zu: das ganze Motiv, und es kommt zu Hause an.
Partitur stichBericht() {
  final p = _einsatz(88, 2, 3.8, 479);
  p.stimme('klavier', klang: pedalklavier, pegel: -21.5, hall: 0.3, lage: -0.1).spiele('D3+A3+D4:.5 F4:.5 C#5:1 A4:2 | D2+A2+F#3+C#4:4 |', v: 0.62);
  p.stimme('streicher', klang: streicher, pegel: -24, hall: 0.4, lage: -0.15).spiele('r:2 G3+Bb3+E4:2 | F#3+A3+D4+F#4:4 |', v: 0.6);
  p.stimme('celesta', klang: celesta, pegel: -24, hall: 0.45, lage: 0.3).spiele('r:4 | r:.5 F#5:.5 A5:.5 C#6:.5 D6:2 |', v: 0.5);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.08).spiele('D2:2 A1:2 | D2:4 |', v: 0.7);
  p.stimme('pauke', klang: pauke, pegel: -26, hall: 0.3).spiele('r:3 A2:.5 A2:.5 | D2:4 |', v: 0.7);
  return p;
}

/// Die Sterne am Ende eines Kapitels, einer nach dem anderen: Für jeden ein Ton
/// des Motivs. Erst mit dem dritten geht es auf. [zahl] ist 0 bis 3.
Partitur stichSterne(int zahl) {
  final p = _einsatz(120, 2, 3.4, 480 + zahl);
  // Die Sterne erscheinen nach rund 0,3, 0,6 und 0,95 Sekunden.
  const toene = ['F5', 'A5', 'C#6'];
  final einzeln = [for (var i = 0; i < 3; i++) i < zahl ? '${toene[i]}:${i == zahl - 1 ? 7.4 - 0.65 * i : 0.65}' : null].nonNulls;
  final folge = 'r:.6 ${einzeln.join(' ')}';
  if (zahl > 0) {
    p.stimme('celesta', klang: celesta, pegel: -21.5, hall: 0.45, lage: 0.2, locker: 0).spiele('$folge |', v: 0.62);
    p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.4, lage: -0.2, locker: 0, nach: (b) => b.tremolo(5.2, 0.3)).spiele('$folge |', v: 0.5);
  }
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.08).spiele('D2:4 | r:4 |', v: 0.6);
  p.stimme('klavier', klang: pedalklavier, pegel: -24.5, hall: 0.35, lage: -0.1).spiele(zahl == 3 ? 'r:2 D3+A3+E4+F#4:2 | r:4 |' : 'r:2 D3+A3+E4+F4:2 | r:4 |', v: 0.45);
  if (zahl == 3) p.stimme('harfe', klang: harfe, pegel: -25, hall: 0.45, lage: 0.1).spiele('r:2 D4:.2 F#4:.2 A4:.2 C#5:.2 D5:.2 F#5:.2 A5:.8 | r:4 |', v: 0.5);
  return p;
}

/// Zeit vergeht: Es wird Tag, oder es wird Nacht.
Partitur stichZeit() {
  final p = _einsatz(72, 2, 3.4, 485, raum: Raum.gewoelbe);
  p.stimme('uhr', klang: uhrtick, pegel: -29, hall: 0.35, lage: 0.15, locker: 0).muster('7.5.6.5.|4.3.2...', takteJeMuster: 1, anzahl: 1);
  p.stimme('glocke', klang: glockeRohr, pegel: -26, hall: 0.45, lage: 0.1).spiele('r:2 A3:2 | r:4 |', v: 0.55);
  p.stimme('klavier', klang: pedalklavier, pegel: -24, hall: 0.35, lage: -0.2).spiele('D3:1 F3:1 C#4:2 | D2+A2+E3+A3:4 |', v: 0.5);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.45).spiele('r:4 | A3+D4+E4:4 |', v: 0.45);
  return p;
}

/// Der gespielte Anfang der Geschichte: durch den Regen, von Laterne zu Laterne. Unten geht allein das Klavier und
/// spielt nur die linke Hälfte des Motivs (D F). Mit jeder Laterne kommt eine Schicht dazu: Bass, Streicher, Zupfen,
/// Cello, und erst mit der fünften die rechte Hälfte (Cis A). Zusammen klingen beide erst am Titelbild ([stichTitelbild]).
Partitur geschichteAuftakt() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 12, raum: Raum.saal, samen: 431, glanz: 1);

  final klavier = p.stimme('klavier', klang: pedalklavier, pegel: -22, hall: 0.42, lage: -0.35, locker: 0.014);
  klavier.spiele(
      'D4:.5 F4:3.5 | F4:.5 A4:3.5@.5 | D4:.5 F4:2.5 G4:1@.42 | A4:1.5 G4:.5@.45 F4:2 | '
      'D4:.5 F4:.5 Bb4:3 | A4:1.5 G4:.5@.45 D4:2 | D4:.5 E4:.5 G4:3 | F4:1 E4:3@.45 | '
      'D4:.5 F4:3.5 | D4:.5 F4:.5 A4:3 | Bb4:1.5 A4:.5@.45 G4:2 | F4:1 E4:1@.45 r:2 |',
      v: 0.58);
  // Ein paar tiefe Töne, damit es auch allein trägt.
  final tief = p.stimme('klavier_tief', klang: filzklavier, pegel: -27, hall: 0.4, lage: -0.45, locker: 0.012);
  tief.spiele('r:1 A3:3 | r:1 A3:3 | r:1 A3:3 | r:1 B3:3 | r:2 F3:2 | r:2 Bb3:2 | r:2 D4:2 | r:2 C#4:2 | r:1 A3:3 | r:2 D4:2 | r:2 D4:2 | r:2 C#4:2 |', v: 0.4);

  final bass = p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.08, locker: 0.01, stamm: 's1');
  bass.spiele(
      'D2:3 A1:1@.5 | C#2:3 A1:1@.5 | C2:3 F1:1@.5 | B1:3 G1:1@.5 | Bb1:3 F2:1@.5 | G1:3 D2:1@.5 | A1:3 E2:1@.5 | A1:2 C#2:2@.55 | '
      'D2:3 D2:1@.4 | Bb1:3 F1:1@.5 | E2:3 Bb1:1@.5 | A1:2 A1:1@.5 C#2:1@.55 |',
      v: 0.68);

  final flaeche = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -25.5, hall: 0.45, lage: 0.08, stamm: 's2');
  flaeche.spiele(
      'D3+A3+F4:4 | C#3+A3+F4:4 | C3+A3+F4:4 | B2+G3+F4:4 | Bb2+F3+D4:4 | G2+D3+Bb3:4 | A2+G3+D4:4 | A2+G3+C#4:4 | '
      'D3+A3+F4:4 | Bb2+A3+D4:4 | E3+Bb3+D4:4 | A2+G3+C#4:4 |',
      v: 0.5,
      laenge: 1.03);

  final zupf = p.stimme('zupf', klang: pizzicato, pegel: -25, hall: 0.24, lage: 0.28, locker: 0.006, stamm: 's3');
  zupf.zerlege(
      'D3+A3+D4+F4 C#3+A3+C#4+F4 C3+A3+D4+F4 B2+G3+D4+F4 Bb2+F3+Bb3+D4 G2+D3+Bb3+D4 A2+E3+G3+D4 A2+E3+G3+C#4 '
      'D3+A3+D4+F4 Bb2+F3+A3+D4 E3+G3+Bb3+D4 A2+E3+G3+C#4',
      '0.21.312',
      v: 0.46);
  final besen = p.stimme('besen', klang: besenKreis, pegel: -35, hall: 0.15, lage: 0.15, stamm: 's3');
  besen.muster('5.4.', dauer: 1.9, anzahl: 12);

  final cello = p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.4, lage: -0.08, locker: 0.02, stamm: 's4');
  cello.spiele(
      'r:2 A3:1 D4:1 | C#4:3 A3:1 | C4:3 A3:1 | B3:2.5 G3:.5 D4:1 | D4:2 C4:1 Bb3:1 | Bb3:3 G3:1 | A3:2 D4:2 | C#4:3 E3:1 | '
      'F3:1 A3:1 D4:2 | D4:3 C4:1 | Bb3:2 G3:1 E3:1 | C#4:2 E4:1 C#4:1 |',
      v: 0.6);

  // Die andere Hälfte: von rechts, einen Schlag zu spät.
  final celesta_ = p.stimme('celesta', klang: celesta, pegel: -24, hall: 0.55, lage: 0.6, locker: 0.012, stamm: 's5');
  celesta_.spiele(
      'r:4 | r:1 C#5:.5 A4:2.5 | r:4 | r:2 D5:.5 B4:1.5 | r:4 | r:2 D5:.5 Bb4:1.5 | r:4 | r:1.5 C#5:.5 A4:2 | '
      'r:4 | r:1 F5:.5 D5:2.5 | r:4 | r:1 C#5:.5 A4:1 E5:1.5@.4 |',
      v: 0.52);
  final geigen = p.stimme('geigen', klang: streicher, pegel: -27, hall: 0.5, lage: 0.2, stamm: 's5');
  geigen.spiele('F5:4 | F5:4 | A5:4 | G5:4 | F5:4 | D5:4 | D5:4 | E5:4 | F5:4 | F5:4 | G5:4 | E5:4 |', v: 0.42, laenge: 1.03);
  return p;
}

/// Das Titelbild geht auf: links D und F, rechts Cis und A, zum ersten Mal in einem Atemzug.
Partitur stichTitelbild() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 3, raum: Raum.saal, ring: false, nachklang: 4.2, samen: 432, glanz: 1);
  p.stimme('klavier', klang: pedalklavier, pegel: -20.5, hall: 0.35, lage: -0.4).spiele('D3+D4:.5 F3+F4:.5 r:3 | r:4 | D2+A2+D3:4 |', v: 0.74);
  p.stimme('celesta', klang: celesta, pegel: -22, hall: 0.5, lage: 0.5).spiele('r:1 C#5+C#6:3@.8 | A4+A5:4@.7 | r:1 E5:.5@.4 A5:2.5@.45 |', v: 0.7);
  p.stimme('geigen', klang: streicher, pegel: -20.5, hall: 0.42, lage: -0.12).spiele('D4+D5:.5 F4+F5:.5 C#5+C#6:3@.85 | A4+A5:4 | A4+E5+A5:4@.6 |', v: 0.74, laenge: 1.04);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -24, hall: 0.42, lage: 0.05).spiele('D3+A3+F4:4 | Bb2+F3+D4:4 | D3+A3+E4:4 |', v: 0.6, laenge: 1.04);
  p.stimme('hoerner', klang: blech, pegel: -26, hall: 0.4, lage: 0.3, kette: [() => Filter.tief(2300)]).spiele('D3+A3:4 | Bb2+F3:4 | D3+A3:4@.4 |', v: 0.56);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.1).spiele('D2:4 | Bb1:4 | D1+D2:4 |', v: 0.8);
  p.stimme('pauke', klang: pauke, pegel: -26, hall: 0.3, lage: 0.12).spiele('D2:4 | Bb1:3 A1:1@.4 | D2:4@.6 |', v: 0.75);
  p.stimme('wirbel', klang: beckenwirbel, pegel: -33, hall: 0.4, lage: 0.2).spiele('A4:1 r:3 | r:2 A4:2@.4 | r:4 |', v: 0.75);
  p.stimme('becken', klang: becken, pegel: -32, hall: 0.4, lage: 0.2).spiele('r:1 A4:3 | r:4 | A4:4@.5 |', v: 0.7);
  return p;
}
