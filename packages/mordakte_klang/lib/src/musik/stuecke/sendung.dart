import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Sendeschluss, zweite Hälfte: vier Verhöre. Einer war es noch nie, einer hat
// etwas versprochen, eine schreit nicht, und eine sagt nur wahre Sätze.

/// Verhör „Es war immer er“ in c-Moll: Eine Fernsehorgel fängt an, den Mörder
/// anzukündigen, wie jeden Mittwoch, und bricht jedes Mal ab, weil da nur ein
/// großer müder Mann sitzt. Er bekommt ein Fagott und am Ende ein Lied in Dur,
/// das er vor sich hin brummen könnte, wenn er allein wäre.
Partitur verhoerKarl() {
  final p = Partitur(tempo: 60, zaehler: 4, takte: 32, raum: Raum.zimmer, samen: 721, glanz: 1.2);
  const akkA = 'G3+C4+Eb4 Ab3+C4+Eb4 F3+Ab3+C4 G3+B3+D4 G3+C4+Eb4 G3+Bb3+Eb4 F3+Ab3+C4 G3+C4+D4/G3+B3+D4';
  const akkB = 'G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 Ab3+C4+Eb4 F3+Ab3+C4 G3+C4+Eb4 F3+Ab3+D4 G3+B3+D4';
  const akkC = 'G3+Bb3+Eb4 F3+Bb3+D4 G3+Bb3+C4 Ab3+C4+Eb4 G3+Bb3+Eb4 F3+Ab3+C4 F3+Ab3+D4/F3+Bb3+D4 G3+Bb3+Eb4';
  const bassA = 'C2:2.6 r:1.4 | Ab1:2.6 r:1.4 | F1:2.6 r:1.4 | G1:2.6 r:1.4 | C2:2.6 r:1.4 | Eb2:2.6 r:1.4 | F1:2.6 r:1.4 | G1:2 G1:1 r:1 |';
  // Schwere Schritte in geliehenen Schuhen.
  p.stimme('bass', klang: pizzicato, pegel: -22, hall: 0.16, locker: 0.012)
    ..spiele('C2:1 r:1 G1:1 r:1 | Ab1:1 r:1 Eb2:1 r:1 | F1:1 r:1 C2:1 r:1 | G1:1 r:1 D2:1 r:1 | C2:1 r:1 G1:1 r:1 | Eb2:1 r:1 Bb1:1 r:1 | F1:1 r:1 C2:1 r:1 | G1:1 r:3 |', takt: 9, v: 0.52)
    ..spiele('Eb2:1 r:1 Bb1:1 r:1 | D2:1 r:1 Bb1:1 r:1 | C2:1 r:1 G1:1 r:1 | Ab1:1 r:1 Eb2:1 r:1 | F1:1 r:1 C2:1 r:1 | C2:1 r:1 G1:1 r:1 | F1:1 r:1 D2:1 r:1 | G1:1 r:3 |', takt: 17, v: 0.54)
    ..spiele('Eb2:1 r:1 Bb1:1 r:1 | D2:1 r:1 Bb1:1 r:1 | C2:1 r:1 G1:1 r:1 | Ab1:1 r:1 Eb2:1 r:1 | Bb1:1 r:1 Eb2:1 r:1 | Ab1:1 r:1 F1:1 r:1 | Bb1:1 r:1 Bb1:1 r:1 | Eb2:1 r:3 |', takt: 25, v: 0.5);
  p.stimme('klavier', klang: filzklavier, pegel: -23.5, hall: 0.28, lage: -0.15, locker: 0.014)
    ..spiele(bassA, v: 0.42)
    ..begleite(akkA, const ['1:2.4@.34'], v: 0.32)
    ..begleite(akkA, const ['1:.9@.34 3:.8@.28'], takt: 9, v: 0.34)
    ..begleite(akkB, const ['1:.9@.36 3:.8@.3'], takt: 17, v: 0.36)
    ..begleite(akkC, const ['0:1.8@.36 2:1.8@.3'], takt: 25, v: 0.36);
  // Der Mann, der in dreiundzwanzig Folgen der Mörder war.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.3, lage: 0.1, locker: 0.02)
    ..spiele('r:1 G2:1 C3:1 D3:1 | Eb3:2.5 r:1.5 | r:1 F3:1 Eb3:1 C3:1 | D3:2.5 r:1.5 | r:1 G2:1 C3:1 D3:1 | Eb3:1.5 F3:.5 G3:1.5 r:.5 | Ab3:1 G3:1 F3:1 Eb3:1 | D3:2.5 r:1.5 |', takt: 9, v: 0.5)
    ..spiele('G3:1.5 F3:.5 Eb3:2 | F3:1.5 D3:.5 Bb2:2 | Eb3:1.5 D3:.5 C3:2 | C3:1 Eb3:1 Ab3:1.5 r:.5 | Ab3:1 G3:1 F3:2 | Eb3:1 D3:1 C3:2 | D3:1 F3:1 Ab3:1 F3:1 | D3:2.5 r:1.5 |', takt: 17, v: 0.56)
    // Dieselben Töne wie am Anfang. Jetzt geht er durch die Vordertür.
    ..spiele('r:1 Bb2:1 Eb3:1 F3:1 | G3:1.5 F3:.5 D3:2 | r:1 Eb3:1 G3:1 Bb3:1 | C4:2 Ab3:1.5 r:.5 | Bb3:1.5 Ab3:.5 G3:2 | F3:1 G3:1 Ab3:1 F3:1 | D3:1.5 Eb3:.5 F3:2 | Eb3:3 r:1 |', takt: 25, v: 0.52);
  // Die Orgel aus dem Vorspann. „Tata …“ Dann schämt sie sich.
  p.stimme('orgel', klang: orgel, pegel: -28, hall: 0.4, lage: -0.4, locker: 0, kette: [() => Filter.hoch(280), () => Filter.tief(2600)])
    ..spiele('C4+Eb4+Gb4+A4:.5 C4+Eb4+Gb4+A4:.4 r:3.1 | r:4 | r:4 | r:4 | Db4+E4+G4+Bb4:.5 Db4+E4+G4+Bb4:.4 r:3.1 | r:4 | r:4 | r:4 |', v: 0.5)
    ..spiele('C4+Eb4+Gb4+A4:.4 r:3.6 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4 |', takt: 9, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: 0.15)
    ..begleite(akkB, const ['0:3.9@.32'], takt: 17, v: 0.32)
    ..begleite(akkC, const ['0:3.9@.36'], takt: 25, v: 0.36);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....', anzahl: 32, dauer: 0.6);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.12, stamm: 'spannung', kette: [() => Filter.tief(420)])
    ..spiele('C2:4 | Ab1:4 | F1:4 | G1:4 | C2:4 | Eb2:4 | F1:4 | G1:4 |', takt: 1, v: 0.42)
    ..spiele('C2:4 | Ab1:4 | F1:4 | G1:4 | C2:4 | Eb2:4 | F1:4 | G1:4 |', takt: 9, v: 0.46)
    ..spiele('Eb2:4 | D2:4 | C2:4 | Ab1:4 | F1:4 | C2:4 | D2:4 | G1:4 |', takt: 17, v: 0.52)
    ..spiele('Eb2:4 | D2:4 | C2:4 | Ab1:4 | Bb1:4 | F1:4 | Bb1:4 | Eb2:3 r:1 |', takt: 25, v: 0.44);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26.5, hall: 0.36, lage: -0.2, stamm: 'spannung')
    ..spiele('r:3 G4+C5:1 | r:3 Ab4+C5:1 | r:3 Ab4+C5:1 | G4+B4:4 | r:3 G4+C5:1 | r:3 G4+Bb4:1 | r:3 F4+Ab4:1 | G4+B4:4 |', takt: 9, v: 0.38)
    ..spiele('G4+Bb4:4 | F4+Bb4:4 | G4+C5:4 | Ab4+C5:4 | Ab4+C5:4 | G4+Eb5:4 | Ab4+D5:4 | G4+B4:3 r:1 |', takt: 17, v: 0.46);
  p.stimme('uhr', klang: uhrtick, pegel: -30, hall: 0.12, lage: 0.4, locker: 0, stamm: 'spannung').muster('6.5.6.5.', anzahl: 32);
  return p;
}

/// Verhör „Das alte Geräusch“ in G-Dur, ein Walzer aus Wien, den ein
/// Geräuschemacher spielt: Zither, Akkordeon und zwei Schuhe, ein roter und ein
/// schwarzer. In der Mitte geht eine graue Schachtel auf. Was darin liegt, ist
/// von 1941. Danach hört der linke Schuh auf.
Partitur verhoerPoldi() {
  final p = Partitur(tempo: 92, zaehler: 3, takte: 48, raum: Raum.zimmer, samen: 722, glanz: 1.3);
  const bassA = 'G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | B1:1 r:2 | A1:1 r:2 | D2:1 r:2 | D2:1 r:2 | G2:1 r:2 |';
  const akkA = 'r:1 G3+B3+D4:.7 r:.3 G3+B3+D4:.6 r:.4 | r:1 G3+B3+D4:.7 r:.3 G3+B3+D4:.6 r:.4 | r:1 G3+B3+E4:.7 r:.3 G3+B3+E4:.6 r:.4 | r:1 G3+B3+D4:.7 r:.3 G#3+B3+D4:.6 r:.4 | r:1 A3+C4+E4:.7 r:.3 A3+C4+E4:.6 r:.4 | r:1 F#3+C4+D4:.7 r:.3 F#3+C4+D4:.6 r:.4 | r:1 F#3+C4+E4:.7 r:.3 F#3+C4+D4:.6 r:.4 | r:1 G3+B3+D4:.7 r:1.3 |';
  const liedA = 'B4:1.5 C5:.5 D5:1 | G5:2 D5:1 | E5:1.5 D5:.5 B4:1 | D5:2 r:1 | C5:1.5 D5:.5 E5:1 | A4:2 C5:1 | E5:1 D5:1 F#4:1 | G4:2 r:1 |';
  const bassB = 'E2:1 r:2 | B1:1 r:2 | C2:1 r:2 | G1:1 r:2 | A1:1 r:2 | E2:1 r:2 | F#1:1 r:2 | B1:1 r:2 |';
  const akkB = 'r:1 G3+B3+E4:.7 r:.3 G3+B3+E4:.6 r:.4 | r:1 F#3+B3+D#4:.7 r:.3 F#3+B3+D#4:.6 r:.4 | r:1 G3+C4+E4:.7 r:.3 G3+C4+E4:.6 r:.4 | r:1 G3+B3+D4:.7 r:.3 G3+B3+D4:.6 r:.4 | r:1 A3+C4+E4:.7 r:.3 A3+C4+E4:.6 r:.4 | r:1 G3+B3+E4:.7 r:.3 G3+B3+E4:.6 r:.4 | r:1 A3+C4+E4:.7 r:.3 A3+C4+E4:.6 r:.4 | r:1 F#3+B3+D#4:.7 r:1.3 |';
  final z = p.stimme('zither', klang: zither, pegel: -20.5, hall: 0.24, lage: 0.12, locker: 0.014);
  final q = p.stimme('akkordeon', klang: akkordeon, pegel: -27, hall: 0.26, lage: -0.3, locker: 0.012);
  final b = p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.12, locker: 0.008);
  for (final (takt, v) in const [(1, 0.5), (9, 0.54), (41, 0.42)]) {
    z.spiele(liedA, takt: takt, v: v);
    b.spiele(bassA, takt: takt, v: v);
    if (takt > 1) q.spiele(akkA, takt: takt, v: v - 0.14);
  }
  z.spiele('G4:1.5 A4:.5 B4:1 | D#5:2 B4:1 | E5:1.5 D5:.5 C5:1 | B4:2 G4:1 | A4:1.5 B4:.5 C5:1 | B4:2 E4:1 | A4:1 G4:1 F#4:1 | B4:2 r:1 |', takt: 17, v: 0.52);
  b.spiele(bassB, takt: 17, v: 0.52);
  q.spiele(akkB, takt: 17, v: 0.4);
  // Die graue Schachtel. Der Walzer bleibt stehen, der Atem auch.
  z.spiele('B4:1 r:2 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | G4:1.5 A4:.5 B4:1 | D#5:2 r:1 | r:3 | r:3 | A4:1 G4:1 F#4:1 | D5:2 r:1 | C5:1 A4:1 F#4:1 | D4:2 r:1 |', takt: 25, v: 0.4);
  b.spiele('E1:3 | E1:3 | E1:3 | E1:3 | F1:3 | F1:3 | E1:3 | E1:2 r:1 | E2:1 r:2 | B1:1 r:2 | r:3 | r:3 | A1:1 r:2 | D2:1 r:2 | D2:1 r:2 | D2:1 r:2 |', takt: 25, v: 0.44);
  p.stimme('band', linie: LinienArt.theremin, pegel: -29, hall: 0.6, lage: 0.35, locker: 0, kette: [() => Filter.hoch(500), () => Filter.tief(2200, q: 0.7)])
      .spiele('r:3 | r:1 E4:1 B5:1 | B5:2.5 A5:.5 | F5:3 | r:3 | r:1 F4:1 C6:1 | C6:2.5 Bb5:.5 | E5:2 r:1 |', takt: 25, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4)
    ..spiele('E3+B3+G4:3 | E3+B3+G4:3 | E3+B3+F#4:3 | E3+B3+F#4:3 | F3+C4+A4:3 | F3+C4+A4:3 | E3+B3+G#4:3 | E3+B3+G#4:2 r:1 |', takt: 25, v: 0.36)
    ..spiele('G3+B3+E4:3 | F#3+B3+D#4:3 | G3+C4+E4:3 | G3+B3+D4:3 | A3+C4+E4:3 | F#3+C4+D4:3 | F#3+C4+D4:3 | F#3+C4:2 r:1 |', takt: 33, v: 0.32);
  // Ein roter Schuh und ein schwarzer. Nach der Schachtel nur noch einer.
  p.stimme('rechts', klang: randschlag, pegel: -29, hall: 0.12, lage: 0.35, locker: 0.01, kette: [() => Filter.tief(1500)])
    ..muster('..6...', anzahl: 24)
    ..muster('..5...', takt: 33, anzahl: 16);
  p.stimme('links', klang: randschlag, pegel: -29, hall: 0.12, lage: -0.35, locker: 0.01, kette: [() => Filter.tief(800)]).muster('....6.', anzahl: 24);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -25.5, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7...', anzahl: 48, dauer: 0.5);
  p.stimme('spule', klang: uhrtick, pegel: -30, hall: 0.12, lage: 0.4, locker: 0, stamm: 'spannung').muster('5.6.6.', anzahl: 46);
  p.stimme('tief', klang: bassStreicher, pegel: -26.5, hall: 0.12, stamm: 'spannung', kette: [() => Filter.tief(420)])
    ..spiele('G1:3 | D2:3 | E2:3 | B1:3 | A1:3 | D2:3 | D2:3 | G1:3 |', takt: 9, v: 0.44)
    ..spiele('E2:3 | B1:3 | C2:3 | G1:3 | A1:3 | E2:3 | F#1:3 | B1:3 |', takt: 17, v: 0.5)
    ..spiele('E1:3 | E1:3 | E1:3 | E1:3 | F1:3 | F1:3 | E1:3 | E1:3 | E2:3 | B1:3 | C2:3 | G1:3 | A1:3 | D2:3 | D2:3 | D2:2 r:1 |', takt: 25, v: 0.54);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.36, lage: 0.2, stamm: 'spannung')
    ..spiele('r:2 G4+B4:1 | r:2 F#4+A4:1 | r:2 G4+C5:1 | r:2 G4+B4:1 | A4+C5:3 | G4+B4:3 | A4+C5:3 | F#4+B4:3 |', takt: 17, v: 0.42)
    ..spiele('G4+B4:3 | G4+B4:3 | F#4+B4:3 | F#4+B4:3 | A4+C5:3 | A4+C5:3 | G#4+B4:3 | G#4+B4:2 r:1 |', takt: 25, v: 0.5);
  return p;
}

/// Verhör „Drei Wörter“, beinahe nichts: Im Dunkeln fällt ab und zu ein Ton, und
/// man wartet auf den nächsten. Drei Töne gehören zusammen, einer fehlt. Erst
/// ganz am Ende steht er da, und er ist der leiseste.
Partitur verhoerVera() {
  final p = Partitur(tempo: 52, zaehler: 4, takte: 32, raum: Raum.saal, samen: 723, glanz: 0.6);
  // „E-ve-lyn …“, und das vierte Mal fehlt.
  p.stimme('klavier', klang: pedalklavier, pegel: -23, hall: 0.42, lage: -0.05, locker: 0.02)
    ..spiele('F4:1.5 Ab4:.5 G4:2 | r:4 | r:4 | r:4 | F4:1.5 Ab4:.5 G4:2 | r:4 | r:2 C4:2 | r:4 |', v: 0.4)
    ..spiele('F4:1.5 Ab4:.5 C5:2 | r:4 | r:2 Bb4:1 Ab4:1 | G4:4 | r:4 | F4:1.5 Ab4:.5 G4:2 | r:4 | r:4 |', takt: 9, v: 0.42)
    ..spiele('Db5:1.5 C5:.5 Ab4:2 | r:4 | r:2 Bb4:1 Ab4:1 | F4:4 | r:4 | r:4 | F4:1.5 Ab4:.5 G4:2 | r:4 |', takt: 17, v: 0.44)
    ..spiele('r:4 | F4:1.5 Ab4:.5 G4:2 | r:4 | r:2 F4:2 | r:4 | r:4 | r:4 | r:4 |', takt: 25, v: 0.34);
  p.stimme('bass', klang: pedalklavier, pegel: -27, hall: 0.4, locker: 0.02)
      .spiele('r:4 | F2:4 | r:4 | r:4 | r:4 | Db2:4 | r:4 | r:4 | r:4 | Bb1:4 | r:4 | r:4 | C2:4 | r:4 | r:4 | r:4 | r:4 | Db2:4 | r:4 | r:4 | Bb1:4 | r:4 | r:4 | C2:4 | r:4 | r:4 | r:4 | F2:4 | r:4 | r:4 | r:4 | r:4 |', v: 0.36);
  // Ein Lichtstreifen aus dem Flur.
  p.stimme('streifen', klang: gedaempfteStreicher, pegel: -31, hall: 0.5, lage: 0.4)
    ..spiele('r:4 | r:4 | C5:8 | r:4 | r:4 | C5:8 |', takt: 9, v: 0.26)
    ..spiele('Ab4+Db5:8 | F4+C5:8 | F4+Bb4:8 | E4+C5:7 r:1 |', takt: 17, v: 0.3);

  // --- Der Druck ---
  // Kein Schlagzeug, keine Uhr. Nur ihr Herz und vierundzwanzig heiße Birnen.
  p.stimme('herz', klang: herzschlag, pegel: -27, hall: 0.06, locker: 0.01, stamm: 'spannung').muster('7.6.....', anzahl: 30, dauer: 0.6);
  p.stimme('birnen', klang: flaeche, pegel: -31, hall: 0.2, lage: 0.2, stamm: 'spannung', kette: [() => Filter.tief(700)])
      .spiele('r:16 | F3+C4:16 | Db3+C4:16 | Bb2+Db4:16 | C3+G3:14 r:18 |', v: 0.34);
  p.stimme('tief', klang: bassStreicher, pegel: -28.5, hall: 0.14, stamm: 'spannung', kette: [() => Filter.tief(380)])
      .spiele('F1:8 | Db2:8 | Bb1:8 | C2:7 r:1 |', takt: 17, v: 0.4);
  return p;
}

/// Verhör „Lauter wahre Sätze“ in a-Moll: dieselbe Frau wie vor dreißig Jahren
/// im Zug, dieselbe Frage im Cello, nur geht jetzt alles langsamer und sitzt
/// noch genauer. Jeden Satz schneidet eine Schere einen Schlag zu früh ab. Beim
/// letzten Mal lässt sie ihn zu Ende gehen.
Partitur verhoerFalk() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 724, glanz: 1);
  const bassA = 'A1:.5 r:1.5 E2:.5 r:1.5 | A1:.5 r:1.5 E2:.5 r:1.5 | F1:.5 r:1.5 C2:.5 r:1.5 | F1:.5 r:1.5 C2:.5 r:1.5 | D2:.5 r:1.5 A1:.5 r:1.5 | D2:.5 r:1.5 F1:.5 r:1.5 | E2:.5 r:1.5 B1:.5 r:1.5 | E2:.5 r:3.5 |';
  const bassB = 'C2:.5 r:1.5 G2:.5 r:1.5 | B1:.5 r:1.5 G2:.5 r:1.5 | A1:.5 r:1.5 E2:.5 r:1.5 | G1:.5 r:1.5 D2:.5 r:1.5 | F1:.5 r:1.5 C2:.5 r:1.5 | D2:.5 r:1.5 A1:.5 r:1.5 | B1:.5 r:1.5 F2:.5 r:1.5 | E2:.5 r:3.5 |';
  const akkA = 'E3+A3+C4 E3+A3+C4 F3+A3+C4+E4 F3+A3+C4+E4 F3+A3+D4 F3+A3+D4 E3+G#3+D4 E3+G#3+B3';
  const akkB = 'G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+D4 F3+A3+C4+E4 F3+A3+D4 F3+A3+B3+D4 E3+G#3+D4';
  p.stimme('bass', klang: pizzicato, pegel: -22.5, hall: 0.16, locker: 0.002)
    ..spiele(bassA, v: 0.5)
    ..spiele(bassA, takt: 9, v: 0.54)
    ..spiele(bassB, takt: 17, v: 0.56)
    ..spiele(bassA, takt: 25, v: 0.54)
    ..spiele('F1:.5 r:1.5 C2:.5 r:1.5 | D2:.5 r:1.5 A1:.5 r:1.5 | B1:.5 r:1.5 E2:.5 r:1.5 | A1:.5 r:3.5 | r:4 | r:4 | r:4 | r:4 |', takt: 33, v: 0.5);
  p.stimme('cembalo', klang: cembalo, pegel: -27, hall: 0.2, lage: 0.22, locker: 0.002)
    ..begleite(akkA, const ['1:.4@.4 3:.4@.36'], v: 0.38)
    ..begleite(akkA, const ['1:.4@.42 2.5:.3@.32 3:.4@.38'], takt: 9, v: 0.4)
    ..begleite(akkB, const ['0:.4@.4 1:.4@.36 2:.4@.4 3:.4@.36'], takt: 17, v: 0.42)
    ..begleite(akkA, const ['1:.4@.42 2.5:.3@.32 3:.4@.38'], takt: 25, v: 0.4);
  // Ihr Satz. Er stimmt, und er ist einen Schlag zu kurz.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.3, lage: -0.2, locker: 0.01)
    ..spiele('E3:.5 A3:.5 C4:1 B3:.8 r:1.2 | r:4 | F3:.5 A3:.5 E4:1 D4:.8 r:1.2 | r:4 | D3:.5 F3:.5 A3:.5 D4:.5 C4:.8 r:1.2 | r:4 | E3:.5 G#3:.5 D4:1 C4:.8 r:1.2 | r:4 |', takt: 9, v: 0.54)
    ..spiele('G3:1.5 C4:.5 E4:2 | D4:2 G3:.8 r:1.2 | E4:1.5 C4:.5 A3:2 | B3:1.8 r:2.2 | A3:1.5 C4:.5 F4:2 | E4:1 D4:1 A3:.8 r:1.2 | F4:2 D4:1 B3:1 | G#3:1.8 r:2.2 |', takt: 17, v: 0.58)
    ..spiele('E3:.5 A3:.5 C4:1 B3:.8 r:1.2 | r:4 | F3:.5 A3:.5 E4:1 D4:.8 r:1.2 | r:4 | D3:.5 F3:.5 A3:.5 D4:.5 C4:.8 r:1.2 | r:4 | r:4 | r:4 |', takt: 25, v: 0.54)
    ..spiele('A3:1 C4:1 F4:2 | E4:1 D4:1 A3:2 | G#3:1 B3:1 D4:1 C4:1 | A3:4 | r:4 | E3:.5 A3:.5 C4:1 B3:1 C4:1 | A3:4 | r:4 |', takt: 33, v: 0.5);
  // Genau auf dem Schlag, nie daneben. In den letzten acht Takten liegt sie auf dem Tisch.
  p.stimme('schere', klang: schere, pegel: -28, hall: 0.16, lage: 0.05, locker: 0)
    ..spiele('r:2.9 A4:.5 r:.6 | r:4 | r:2.9 A4:.5 r:.6 | r:4 | r:2.9 A4:.5 r:.6 | r:4 | r:2.9 A4:.5 r:.6 | r:4 |', takt: 9, v: 0.5)
    ..spiele('r:4 | r:2.9 A4:.5 r:.6 | r:4 | r:1.9 A4:.5 r:1.6 | r:4 | r:2.9 A4:.5 r:.6 | r:4 | r:1.9 A4:.5 r:1.6 |', takt: 17, v: 0.54)
    ..spiele('r:2.9 A4:.5 r:.6 | r:4 | r:2.9 A4:.5 r:.6 | r:4 | r:2.9 A4:.5 r:.6 | r:4 | r:4 | r:4 |', takt: 25, v: 0.5);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -25, hall: 0.32, lage: 0.35, locker: 0.012)
    ..spiele('r:4 | r:1 A4:.5 C5:.5 B4:1.5 r:.5 | r:4 | r:1 A4:.5 C5:.5 E5:1.5 r:.5 | r:4 | r:1 F4:.5 A4:.5 D5:1.5 r:.5 | r:4 | r:1 B4:.5 A4:.5 G#4:1.5 r:.5 |', takt: 9, v: 0.42)
    ..spiele('r:4 | r:1 A4:.5 C5:.5 B4:1.5 r:.5 | r:4 | r:1 A4:.5 C5:.5 E5:1.5 r:.5 | r:4 | r:1 F4:.5 A4:.5 D5:1.5 r:.5 | r:4 | r:4 |', takt: 25, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.36)
    ..begleite(akkB, const ['0:3.8@.34'], takt: 17, v: 0.34)
    ..spiele('F3+A3+C4:4 | F3+A3+D4:4 | E3+G#3+D4:4 | E3+A3+C4:4 | E3+A3+C4:4 | F3+A3+D4:2 E3+G#3+D4:2 | E3+A3+C4:4 | r:4 |', takt: 33, v: 0.36);
  // Draußen, in jeder Rinne ein anderer Takt.
  p.stimme('tropfen', klang: glas, pegel: -34, hall: 0.4, lage: -0.55, locker: 0.03)
      .muster('4......3......4....3......4.....', takteJeMuster: 4, anzahl: 10);

  // --- Der Druck ---
  p.stimme('uhr', klang: uhrtick, pegel: -27, hall: 0.12, lage: 0.4, locker: 0, stamm: 'spannung').muster('6.6.6.6.', anzahl: 36);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....', takt: 9, anzahl: 28, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.12, stamm: 'spannung', kette: [() => Filter.tief(420)])
    ..spiele('A1:8 | F1:8 | D2:8 | E2:8 |', takt: 9, v: 0.44)
    ..spiele('C2:4 | B1:4 | A1:4 | G1:4 | F1:4 | D2:4 | B1:4 | E2:4 |', takt: 17, v: 0.5)
    ..spiele('A1:8 | F1:8 | D2:8 | E2:7 r:1 |', takt: 25, v: 0.5);
  p.stimme('kurz', klang: staccato, pegel: -26, hall: 0.24, lage: -0.3, locker: 0.004, stamm: 'spannung')
    ..begleite('E4+C5 E4+C5 E4+C5 E4+C5 F4+D5 F4+D5 E4+D5 E4+B4', const ['0:.3@.44 1:.3@.36 2:.3@.4 3:.3@.36'], takt: 9, v: 0.42)
    ..begleite('E4+C5 D4+B4 E4+C5 D4+B4 E4+C5 F4+D5 F4+D5 E4+D5', const ['0:.3@.44 .5:.3@.34 1:.3@.38 2:.3@.44 2.5:.3@.34 3:.3@.38'], takt: 17, v: 0.46)
    ..begleite('E4+C5 E4+C5 E4+C5 E4+C5 F4+D5 F4+D5 E4+D5 E4+B4', const ['0:.3@.44 1:.3@.36 2:.3@.4 3:.3@.36'], takt: 25, v: 0.44);
  return p;
}
