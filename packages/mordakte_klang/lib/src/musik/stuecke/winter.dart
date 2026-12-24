import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Der einundzwanzigste Dezember und der Tag danach. Milos Wort hat zwei Töne, A und
// Fis, so wie man jemanden ruft. Es sind die ersten beiden Töne von „Frühstück auf dem
// Wasser“, nur andersherum. Arne antwortet mit der Lampe, D und A, und zusammen ist das
// ein Akkord. Bis dahin fehlt überall die Antwort. Alles ist für dieses Spiel geschrieben;
// „Zwölf Karten“ spielt aus jedem Monat zwei, drei Takte und zum November eine Zeile aus
// „Ich geh mit meiner Laterne“ (Volksweise, 19. Jahrhundert).

/// „Ohne Absender“, d-Moll, sechs Achtel: Arnes Weise ohne Schiff. Nach jeder Zeile
/// ist Platz für eine Antwort. Es kommt keine, und das ist auch keine. In der Mitte
/// möchten sechs Leute etwas sagen und hören nach einem Takt wieder auf.
Partitur ohneAbsender() {
  final p = Partitur(tempo: 152, zaehler: 6, takte: 48, raum: Raum.saal, samen: 2112, glanz: 0.7);
  const frage = 'F4:3 A4:2 D5:1 | C5:2 Bb4:1 A4:3 | r:6 | r:6 | G4:3 Bb4:2 E5:1 | D5:2 C5:1 A4:3 | r:6 | r:6 |';
  const akk = 'A3+D4+F4 A3+C4+F4 G3+Bb3+D4 A3+D4+F4 G3+Bb3+D4 G3+C4+E4 A3+C4+F4 A3+C#4+G4';
  const bass = 'D2:3 A2:3 | F2:3 C2:3 | G2:3 D2:3 | D2:3 A1:3 | G2:3 D2:3 | C2:3 G2:3 | F2:3 C2:3 | A1:3 E2:3 |';
  const akkRunde = 'A3+C4+F4 Bb3+D4+F4 Bb3+D4+G4 G3+C4+E4 A3+D4+F4 Bb3+D4+G4 A3+C#4+G4 A3+D4+F4';
  const wiegt = ['1:.7@.3 2:.6@.24 4:.7@.28 5:.6@.22'];
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.18, lage: -0.05, locker: 0.008)
    ..spiele('D2:3 A2:3 | D2:3 A2:3 | D2:3 A2:3 | A1:3 E2:3 |', v: 0.42)
    ..spiele(bass, takt: 5, v: 0.5)
    ..spiele(bass, takt: 13, v: 0.52)
    ..spiele('F2:3 C2:3 | Bb1:3 F2:3 | G2:3 D2:3 | C2:3 G2:3 | D2:3 A2:3 | G2:3 Bb2:3 | A1:3 E2:3 | D2:3 A2:3 |', takt: 21, v: 0.54)
    ..spiele(bass, takt: 29, v: 0.48)
    ..spiele(bass, takt: 37, v: 0.42)
    ..spiele('D2:3 A2:3 | D2:3 A2:3 | D2:3 A2:3 | A1:6 |', takt: 45, v: 0.36);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.24, lage: 0.12, locker: 0.012)
    ..begleite('A3+D4+F4 A3+D4+E4 A3+D4+F4 A3+C#4+E4', wiegt)
    ..begleite(akk, wiegt, takt: 5)
    ..begleite(akk, wiegt, takt: 13)
    ..begleite(akkRunde, wiegt, takt: 21)
    ..begleite(akk, wiegt, takt: 29)
    ..begleite(akk, wiegt, takt: 37)
    ..begleite('A3+D4+F4 A3+D4+E4 A3+D4+F4', wiegt, takt: 45);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.28, lage: -0.25, locker: 0.014)
    ..spiele(frage, takt: 5, v: 0.52)
    ..spiele('A4:2 Bb4:1 C5:2 r:1 | r:6 | r:6 | r:6 |', takt: 21, v: 0.52)
    ..spiele('F5:2 G5:1 E5:3 | D5:5 r:1 |', takt: 27, v: 0.44);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.36, lage: -0.38, locker: 0.02)
    ..spiele(frage, takt: 13, v: 0.52, um: -12)
    ..spiele('r:6 | r:6 | Bb3:2 A3:1 G3:2 r:1 | r:6 |', takt: 21, v: 0.54)
    ..spiele('C#4:3 E4:3 | D4:5 r:1 |', takt: 27, v: 0.48);
  p.stimme('akkordeon', klang: akkordeon, pegel: -24.5, hall: 0.26, lage: 0.4, locker: 0.012)
    ..spiele('r:6 | D5:2 C5:1 A4:2 r:1 | r:6 | r:6 |', takt: 21, v: 0.42)
    ..begleite('r r r r r r A3+C#4+G4 A3+D4+F4', const ['0:5.6@.34'], takt: 21);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.24, lage: 0.18, locker: 0.014).spiele('A3:2 G3:1 E3:2 r:1 | r:6 | r:6 | A2:3 C#3:3 | D3:5 r:1 |', takt: 24, v: 0.52);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.36, lage: 0.3, locker: 0.016)
    ..spiele('F4:2 G4:1 A4:2 r:1 |', takt: 25, v: 0.52, um: 12)
    ..spiele(frage, takt: 29, v: 0.5)
    // Die Schrift wird immer kleiner.
    ..spiele('F4:3 A4:2 D5:1 | C5:6 | r:6 | r:6 | G4:3 Bb4:3 | A4:6 | r:6 | r:6 |', takt: 37, v: 0.34);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.38, lage: 0.5, locker: 0.016).spiele('Bb4:2 C5:1 D5:2 r:1 | E5:2 D5:1 C#5:3 | A4:5 r:1 |', takt: 26, v: 0.5);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.42, lage: 0)
    ..begleite(akk, const ['0:5.8@.3'], takt: 13)
    ..begleite(akkRunde, const ['0:5.8@.34'], takt: 21)
    ..begleite(akk, const ['0:5.8@.28'], takt: 29);
  // Eis an den Ketten. Es klingelt genau da, wo jemand antworten könnte.
  p.stimme('eis', klang: celesta, pegel: -28.5, hall: 0.5, lage: 0.55, locker: 0.03)
    ..spiele('r:3 A5:1 r:2 | r:4 D6:1 r:1 |', takt: 7, v: 0.34)
    ..spiele('r:2 C6:1 r:3 | r:5 E6:1 |', takt: 11, v: 0.34)
    ..spiele('r:3 A5:1 r:2 | r:4 D6:1 r:1 |', takt: 15, v: 0.34)
    ..spiele('r:1 C6:1 r:4 | r:6 |', takt: 19, v: 0.32)
    ..spiele('r:3 A5:1 r:2 | r:6 |', takt: 31, v: 0.32)
    ..spiele('r:6 | r:4 E6:1 r:1 |', takt: 35, v: 0.3)
    ..spiele('r:3 A5:1 r:2 | r:6 |', takt: 39, v: 0.28)
    ..spiele('r:6 | r:3 A5:1 r:2 | r:6 | r:6 |', takt: 45, v: 0.26);
  return p;
}

/// „Die längste Nacht“, g-Moll auf Zehenspitzen: Einer nach dem anderen kommt zum
/// Kasten, und jeder denkt, er wäre der Einzige. Alle singen dasselbe. Was sie liegen
/// lassen, bleibt liegen. Beim fünften fällt etwas um, und einen Takt lang rührt sich keiner.
Partitur laengsteNacht() {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 42, raum: Raum.saal, samen: 777, glanz: 0.8);
  const schleicht = 'G2:.5 r:.5 D2:.5 r:.5 Eb2:.5 r:.5 D2:.5 r:.5 | G2:.5 r:.5 Bb2:.5 r:.5 A2:.5 r:.5 F#2:.5 r:.5 | C2:.5 r:.5 Eb2:.5 r:.5 G2:.5 r:.5 Eb2:.5 r:.5 | D2:.5 r:.5 F#2:.5 r:.5 G2:.5 r:1.5 |';
  const weise = 'r:.5 D4:.5 Eb4:.5 D4:.5 G4:1 Bb4:1 | A4:.5 G4:.5 F#4:.5 A4:.5 D4:1.5 r:.5 | r:.5 C5:.5 Bb4:.5 A4:.5 G4:1 Eb4:1 | D4:.5 Eb4:.5 F#4:.5 A4:.5 G4:1 r:1 |';
  int ab(int wer) => 3 + (wer - 1) * 5 + (wer > 5 ? 1 : 0);
  final bass = p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.2, lage: -0.08, locker: 0.006);
  bass.spiele('G2:.5 r:1.5 D2:.5 r:1.5 | G2:.5 r:1.5 D2:.5 r:1.5 |', v: 0.4);
  for (var w = 1; w <= 7; w++) {
    bass
      ..spiele(schleicht, takt: ab(w), v: w == 6 ? 0.38 : 0.48)
      ..spiele(w == 5 ? 'r:4 |' : 'G2:.5 r:1.5 D2:.5 r:1.5 |', takt: ab(w) + 4, v: 0.36);
  }
  // Achtundzwanzig Decken heben und senken sich, nicht ganz im Takt.
  final decken = p.stimme('decken', klang: gedaempfteStreicher, pegel: -28, hall: 0.46, lage: 0, locker: 0.05);
  const nacht = 'G3+Bb3+D4 F#3+A3+D4 G3+C4+Eb4 F#3+C4+D4 G3+Bb3+D4';
  for (var w = 1; w <= 7; w++) {
    decken.begleite(nacht, const ['0:3.4@.3'], takt: ab(w));
  }
  // Die Gabel, der Haken, das Siegel.
  p.stimme('gabel', klang: mandoline, pegel: -22, hall: 0.26, lage: -0.45, locker: 0.01).spiele(weise, takt: ab(1), v: 0.5, laenge: 0.5);
  p.stimme('haken', klang: oud, pegel: -20.5, hall: 0.28, lage: 0.4, locker: 0.014)
    ..spiele(weise, takt: ab(2), v: 0.52, um: -12)
    ..spiele('r:3 D4:.25 Eb4:.25 F#4:.25 G4:.25 |', takt: ab(2) + 4, v: 0.4);
  p.stimme('siegel', klang: harmonium, pegel: -23, hall: 0.22, lage: -0.2, locker: 0.008).spiele(weise, takt: ab(3), v: 0.46, laenge: 0.7);
  p.stimme('stempel', klang: randschlag, pegel: -25, hall: 0.22, lage: -0.15, locker: 0.003).spiele('r:4 | r:3 A4:1 | r:4 | r:2 A4:.5 A4:.5 r:1 |', takt: ab(3), v: 0.6);
  // Das dicke Buch seufzt, halb abgezogen.
  p.stimme('buch', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.3, lage: 0.25, locker: 0.016).spiele(
      'r:.5 D4:.5 Eb4:.5 D4:.5 G4:1 Bb4:1 | A4:3 r:1 | r:.5 C5:.5 Bb4:.5 A4:.5 G4:1 Eb4:1 | D4:1 C4:1 Bb3:2 |', takt: ab(4), v: 0.5);
  // Vier Schrauben.
  p.stimme('siebzehner', linie: LinienArt.fagott, pegel: -20, hall: 0.22, lage: -0.3, locker: 0.012).spiele(
      'D3:.5 Eb3:.5 D3:.5 Eb3:.5 G3:1 Bb3:1 | A3:.5 G3:.5 F#3:.5 G3:.5 D3:2 | C3:.5 D3:.5 C3:.5 D3:.5 Eb3:1 G3:1 | F#3:.5 A3:.5 C4:.5 Eb4:.5 r:2 |', takt: ab(5), v: 0.54);
  p.stimme('schraube', klang: heizrohr, pegel: -26, hall: 0.4, lage: -0.35, locker: 0.004).spiele('r:3 G5:1 | r:3 A5:1 | r:3 C6:1 | r:1 Eb6:1 r:2 |', takt: ab(5), v: 0.46);
  p.stimme('rums', klang: grossetrommel, pegel: -20, hall: 0.4, lage: -0.2, locker: 0).spiele('r:2 A4:2 |', takt: ab(5) + 3, v: 0.7);
  // Der in Pantoffeln deckt zu, was da liegt.
  p.stimme('pantoffeln', linie: LinienArt.cello, pegel: -20.5, hall: 0.36, lage: 0.15, locker: 0.022).spiele(
      'D3:1 G3:1 Bb3:2 | A3:1 G3:1 D3:2 | C4:1 Bb3:1 G3:1 Eb3:1 | D3:1 F#3:1 G3:2 | r:4 |', takt: ab(6), v: 0.52);
  p.stimme('sohlen', klang: besenKreis, pegel: -29, hall: 0.16, lage: 0.15, locker: 0.01).muster('4...3...', takt: ab(6), anzahl: 4, dauer: 0.9);
  // Zuletzt einer mit einem Karren. Er pfeift nicht, er denkt es nur: Arnes Weise, in Moll.
  p.stimme('karren', klang: akkordeon, pegel: -22, hall: 0.3, lage: 0.35, locker: 0.014).spiele('G3:1.5 Bb3:1 D4:.5 r:1 | C4:1 Bb3:.5 A3:1.5 r:1 | G3:1.5 C4:1 Eb4:.5 r:1 | D4:1 C4:.5 Bb3:1.5 r:1 | A3+D4:3 r:1 |', takt: ab(7), v: 0.44);
  p.stimme('raeder', klang: randschlag, pegel: -31, hall: 0.2, lage: 0.35, locker: 0.02).muster('3.42.3.4.32.4.3.', takt: ab(7), anzahl: 5);
  // Was liegen bleibt: eine Schuppe, ein Faden, ein Streifen Papier, vier Schrauben.
  final spuren = p.stimme('spuren', klang: celesta, pegel: -28, hall: 0.46, lage: 0.5, locker: 0.012);
  for (var w = 1; w <= 7; w++) {
    final n = w - 1;
    if (w == 5) continue;
    spuren.spiele(
        '${n > 0 ? 'D6:.5' : 'r:.5'} ${n > 1 ? 'A5:.5' : 'r:.5'} ${n > 2 ? 'Bb5:.5' : 'r:.5'} ${n > 3 ? 'F#5:.5' : 'r:.5'} ${n > 4 ? 'G5:.25 G5:.25 G5:.25 G5:.25' : 'r:1'} ${n > 5 ? 'D5:1' : 'r:1'} |', takt: ab(w) + 4, v: 0.34);
  }
  p.stimme('schnee', klang: glas, pegel: -30, hall: 0.6, lage: -0.5, locker: 0.03).spiele('r:2 D6:2 | r:4 |', v: 0.3);
  p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.2, lage: -0.55, locker: 0.003).muster('4...3...', anzahl: 42);
  return p;
}

/// Verhör in der Werkstatt, c-Moll: Eine lange Frage, und die Antwort hat zwei Töne.
/// „Moin.“ Je dichter es wird, desto öfter sagt er es.
Partitur verhoerMoin() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 32, raum: Raum.zimmer, samen: 17, glanz: 0.6);
  const akkA = 'G3+C4+Eb4 G3+C4+Eb4 Ab3+C4+F4 G3+B3+D4 Ab3+C4+Eb4 G3+C4+Eb4 F3+Ab3+D4 G3+B3+F4';
  const akkB = 'Bb3+D4+F4 G3+Bb3+Eb4 Ab3+C4+Eb4 F3+Bb3+D4 G3+Bb3+Eb4 Ab3+C4+F4 F3+Ab3+D4 G3+B3+D4';
  const bassA = 'C2:1 r:1 G2:1 r:1 | C2:1 r:1 Eb2:1 r:1 | F2:1 r:1 C2:1 r:1 | G2:1 r:1 G1:1 r:1 | Ab1:1 r:1 Eb2:1 r:1 | C2:1 r:1 G1:1 r:1 | D2:1 r:1 F2:1 r:1 | G1:1 r:1 B1:1 r:1 |';
  const bassB = 'Bb1:1 r:1 F2:1 r:1 | Eb2:1 r:1 Bb1:1 r:1 | Ab1:1 r:1 Eb2:1 r:1 | Bb1:1 r:1 D2:1 r:1 | Eb2:1 r:1 G2:1 r:1 | F2:1 r:1 Ab2:1 r:1 | D2:1 r:1 F2:1 r:1 | G2:1 r:1 G1:1 r:1 |';
  const frage = 'C4:1 D4:.5 Eb4:.5 G4:1 F4:.5 Eb4:.5 | D4:1 Eb4:1 C4:1 r:1 | F4:1 G4:.5 Ab4:.5 C5:1 Ab4:1 | G4:2 r:2 | Ab4:1 Bb4:.5 C5:.5 Eb5:1 C5:1 | G4:1 F4:.5 Eb4:.5 G4:1 r:1 | F4:1 Eb4:.5 D4:.5 Ab4:1 F4:1 | G4:2 r:2 |';
  // Moin.
  const moin = 'r:4 | r:3 G3:.4 C3:.6 | r:4 | r:2.5 G3:.4 C3:1.1 | r:4 | r:3 G3:.4 C3:.6 | r:4 | r:2.5 B2:.4 G2:1.1 |';
  p.stimme('bass', klang: kontrabass, pegel: -20.5, hall: 0.14, lage: 0, locker: 0.006)
    ..spiele(bassA, v: 0.5)
    ..spiele(bassA, takt: 9, v: 0.52)
    ..spiele(bassB, takt: 17, v: 0.52)
    ..spiele(bassA, takt: 25, v: 0.54);
  p.stimme('frage', linie: LinienArt.cello, pegel: -20.5, hall: 0.3, lage: -0.3, locker: 0.018)
    ..spiele(frage, v: 0.5, um: -12)
    ..spiele(frage, takt: 25, v: 0.52, um: -12);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.28, lage: 0.25, locker: 0.014)
    ..spiele(frage, takt: 9, v: 0.48)
    ..spiele('D4:2 F4:1 Bb4:1 | G4:3 r:1 | C5:1.5 Bb4:.5 Ab4:1 Eb4:1 | F4:3 r:1 | G4:2 Bb4:1 Eb5:1 | C5:2 Ab4:1 F4:1 | Ab4:1 F4:1 D4:2 | G4:3 r:1 |', takt: 17, v: 0.46);
  p.stimme('moin', linie: LinienArt.fagott, pegel: -19.5, hall: 0.2, lage: 0.35, locker: 0.008)
    ..spiele(moin, v: 0.56)
    ..spiele(moin, takt: 9, v: 0.58)
    ..spiele(moin, takt: 25, v: 0.58);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.2, lage: 0.1, locker: 0.01)
    ..begleite(akkA, const ['1:.5@.32 3:.5@.28'])
    ..begleite(akkA, const ['1:.5@.34 3:.5@.3'], takt: 9)
    ..begleite(akkB, const ['0:1.9@.32 2:1.9@.28'], takt: 17)
    ..begleite(akkA, const ['1:.5@.34 3:.5@.3'], takt: 25);
  // Ein trockener Pinsel und ein Topf, der zu ist.
  p.stimme('pinsel', klang: besenKreis, pegel: -30, hall: 0.14, lage: 0.4, locker: 0.01).muster('4...3...', anzahl: 32, dauer: 0.7);
  p.stimme('topf', klang: heizrohr, pegel: -31, hall: 0.3, lage: 0.45, locker: 0.004)
    ..spiele('r:4 | r:4 | r:4 | r:3 C5:1 | r:4 | r:4 | r:4 | r:3 G4:1 |', v: 0.36)
    ..spiele('r:4 | r:4 | r:4 | r:3 Bb4:1 | r:4 | r:4 | r:4 | r:3 G4:1 |', takt: 17, v: 0.36);

  // --- Der Druck: Der Siebzehner liegt unterm Kissen ---
  p.stimme('hut', klang: hihat, pegel: -30, hall: 0.1, lage: 0.24, locker: 0.003, stamm: 'spannung').muster('5.3.5.34', anzahl: 32, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....8.7.....', anzahl: 32, dauer: 0.5);
  p.stimme('nochmal', linie: LinienArt.fagott, pegel: -24, hall: 0.3, lage: 0.5, locker: 0.01, stamm: 'spannung').spiele([for (var i = 0; i < 4; i++) 'r:1 G3:.4 C3:.6 r:2 | r:1 G3:.4 C3:.6 r:2 | r:1 F3:.4 C3:.6 r:2 | r:.5 G3:.4 D3:.6 r:.5 G3:.4 D3:.6 r:1 |'].join(' '), v: 0.46);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.2, stamm: 'spannung').spiele([for (final t in const ['C2', 'C2', 'F2', 'G1', 'Ab1', 'C2', 'D2', 'G1', 'C2', 'C2', 'F2', 'G1', 'Ab1', 'C2', 'D2', 'G1', 'Bb1', 'Eb2', 'Ab1', 'Bb1', 'Eb2', 'F2', 'D2', 'G1', 'C2', 'C2', 'F2', 'G1', 'Ab1', 'C2', 'D2', 'G1']) '$t:4 |'].join(' '), v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, pegel: -27.5, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite(akkA, const ['0:3.9@.34'], um: 12)
    ..begleite(akkA, const ['0:3.9@.38'], takt: 9, um: 12)
    ..begleite(akkB, const ['0:3.9@.44'], takt: 17, um: 12)
    ..begleite(akkA, const ['0:3.9@.38'], takt: 25, um: 12);
  return p;
}

/// Verhör an der Pfanne, F-Dur: „Fragen Sie nicht. Es ist Hering.“ Ein Akkordeon wendet
/// neun Fische auf einmal, und jedes Mal, wenn es ernst wird, ist es Suppe.
Partitur verhoerHering() {
  final p = Partitur(tempo: 118, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 99, glanz: 0.7);
  const akkA = 'A3+C4+F4 A3+C4+F4 Bb3+D4+G4 G3+Bb3+E4 A3+D4+F4 Bb3+D4+G4 G3+Bb3+E4 A3+C4+F4';
  const akkB = 'A3+D4+F4 A3+C#4+G4 A3+D4+F4 A3+C4+F#4 Bb3+D4+G4 A3+D4+F4 A3+C#4+E4 G3+Bb3+E4';
  const bassA = 'F2:1 r:1 C2:1 r:1 | F2:1 r:1 A2:1 r:1 | G2:1 r:1 D2:1 r:1 | C2:1 r:1 G2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 Bb2:1 r:1 | C3:1 r:1 C2:1 r:1 | F2:1 C2:1 F2:1 r:1 |';
  const bassB = 'D2:1 r:1 A2:1 r:1 | A1:1 r:1 E2:1 r:1 | D2:1 r:1 F2:1 r:1 | D2:1 r:1 A2:1 r:1 | G2:1 r:1 Bb2:1 r:1 | D2:1 r:1 F2:1 r:1 | A1:1 r:1 C#2:1 r:1 | C2:1 r:1 E2:1 r:1 |';
  // Fra-gen Sie nicht. Es ist He-ring.
  const hering = 'F4:.5 F4:.5 G4:.5 A4:1.5 r:1 | A4:.5 Bb4:.5 C5:1.5 A4:.5 r:1 | Bb4:.5 Bb4:.5 A4:.5 G4:1.5 r:1 | G4:.5 A4:.5 Bb4:1.5 G4:.5 r:1 | A4:.5 A4:.5 Bb4:.5 C5:.5 D5:1 C5:1 | Bb4:.5 C5:.5 D5:.5 Bb4:.5 G4:2 | E4:.5 F4:.5 G4:.5 Bb4:.5 A4:1 G4:1 | F4:1 A4:.5 F4:.5 F4:1 r:1 |';
  // Sie sieht in den Topf. Sie sieht sehr lange hinein.
  const suppe = 'D4:1.5 E4:.5 F4:2 | E4:1 C#4:1 A3:2 | F4:1.5 G4:.5 A4:2 | F#4:1 D4:1 r:2 | Bb4:1.5 A4:.5 G4:2 | F4:1 D4:1 A3:2 | C#4:1 E4:1 G4:2 | r:4 |';
  const hopp = ['1:.4@.38 3:.4@.34'];
  p.stimme('bass', klang: kontrabass, pegel: -20, hall: 0.12, lage: -0.05, locker: 0.006)
    ..spiele(bassA, v: 0.54)
    ..spiele(bassA, takt: 9, v: 0.56)
    ..spiele(bassB, takt: 17, v: 0.52)
    ..spiele(bassA, takt: 25, v: 0.56)
    ..spiele(bassA, takt: 33, v: 0.58);
  p.stimme('akkordeon', klang: akkordeon, pegel: -21, hall: 0.2, lage: -0.25, locker: 0.01)
    ..spiele(hering, v: 0.5, laenge: 0.85)
    ..begleite(akkB, const ['0:3.6@.3'], takt: 17)
    ..spiele(hering, takt: 25, v: 0.52, laenge: 0.85)
    ..begleite(akkA, hopp, takt: 33);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.24, lage: 0.3, locker: 0.012)
    ..spiele(hering, takt: 9, v: 0.5)
    ..spiele(hering, takt: 33, v: 0.52);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.22, lage: 0.12, locker: 0.014)
    ..spiele(suppe, takt: 17, v: 0.52, um: -12)
    ..spiele('r:3 F3:.5 C3:.5 | r:4 | r:3 G3:.5 D3:.5 | r:4 | r:4 | r:3 Bb3:.5 G3:.5 | r:4 | r:3 C3:.5 F2:.5 |', takt: 25, v: 0.46);
  p.stimme('mandoline', klang: mandoline, pegel: -26, hall: 0.18, lage: 0.42, locker: 0.008)
    ..begleite(akkA, hopp)
    ..begleite(akkA, hopp, takt: 9)
    ..begleite(akkA, hopp, takt: 25)
    ..begleite(akkA, const ['.5:.3@.3 1:.4@.36 2.5:.3@.3 3:.4@.34'], takt: 33);
  // Es zischt. Wenn es nicht mehr zischt, ist sie dran.
  final pfanne = p.stimme('pfanne', klang: besenKreis, pegel: -26, hall: 0.12, lage: -0.4, locker: 0.02);
  for (final t in const [1, 9, 25, 33]) {
    pfanne.muster('5.4.5.46', takt: t, anzahl: 8, dauer: 0.6);
  }
  p.stimme('teller', klang: randschlag, pegel: -28, hall: 0.18, lage: 0.2, locker: 0.004)
    ..muster('..5...5.', anzahl: 16)
    ..muster('..5...5.', takt: 25, anzahl: 16);

  // --- Der Druck: Am mittleren Zinken klebt etwas Gelbes ---
  p.stimme('hut', klang: hihat, pegel: -30, hall: 0.1, lage: 0.24, locker: 0.003, stamm: 'spannung').muster('53335333', anzahl: 40, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7...8.7...8.7.', anzahl: 40, dauer: 0.4);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.2, stamm: 'spannung').spiele(
      [for (final t in const ['F2', 'F2', 'G2', 'C2', 'D2', 'G2', 'C2', 'F2', 'F2', 'F2', 'G2', 'C2', 'D2', 'G2', 'C2', 'F2', 'D2', 'A1', 'D2', 'D2', 'G2', 'D2', 'A1', 'C2', 'F2', 'F2', 'G2', 'C2', 'D2', 'G2', 'C2', 'F2', 'F2', 'F2', 'G2', 'C2', 'D2', 'G2', 'C2', 'F2']) '$t:4 |'].join(' '),
      v: 0.48);
  p.stimme('zitter', klang: zitterstreicher, pegel: -27.5, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite(akkA, const ['0:3.9@.34'], um: 12)
    ..begleite(akkA, const ['0:3.9@.38'], takt: 9, um: 12)
    ..begleite(akkB, const ['0:3.9@.46'], takt: 17, um: 12)
    ..begleite(akkA, const ['0:3.9@.38'], takt: 25, um: 12)
    ..begleite(akkA, const ['0:3.9@.42'], takt: 33, um: 12);
  return p;
}

/// Ein Wort in Lichtzeichen, drei Takte lang: P, O, S, T. Ein Punkt ist ein Sechzehntel,
/// ein Strich sind drei. [toene] nennt für jeden Buchstaben Ton oder Akkord.
String _post(List<String> toene) {
  final [p, o, s, t] = toene;
  return '$p:.25 r:.25 $p:.75 r:.25 $p:.75 r:.25 $p:.25 r:.75 $o:.75 r:.25 $o:.75 r:.25 $o:.75 r:.75 $s:.25 r:.25 $s:.25 r:.25 $s:.25 r:.75 $t:.75 r:2.25 |';
}

/// „Achtundzwanzig Lampen“, D-Dur: Alle zugleich. Nicht nachdenken. Atmen. Das ganze
/// Stück ist ein Wort, zwölfmal, und jedes Mal halten mehr Leute eine Lampe. Dann ist
/// es dunkel, und von drüben kommt ein K.
Partitur achtundzwanzigLampen() {
  final p = Partitur(tempo: 84, zaehler: 4, takte: 39, raum: Raum.saal, samen: 28, glanz: 0.9);
  int ab(int mal) => 1 + (mal - 1) * 3;
  // Je Zeichen vier Akkorde, einer für jeden Buchstaben.
  const folge = [
    ['D4+F#4', 'D4+F#4', 'D4+G4', 'C#4+E4'],
    ['D4+F#4', 'D4+F#4', 'B3+G4', 'C#4+E4'],
    ['F#4+A4', 'D4+B4', 'D4+G4', 'E4+A4'],
    ['F#4+A4', 'D4+B4', 'E4+G4', 'E4+A4'],
  ];
  const tief = [
    ['D2', 'B1', 'G1', 'A1'],
    ['D2', 'B1', 'E2', 'A1'],
    ['D2', 'G2', 'G1', 'A1'],
    ['F#2', 'G2', 'E2', 'A1'],
  ];
  final eine = p.stimme('eine', klang: glas, pegel: -22.5, hall: 0.4, lage: -0.3, locker: 0.004);
  for (var m = 1; m <= 11; m++) {
    eine.spiele(_post(m < 4 ? const ['D5', 'D5', 'D5', 'D5'] : const ['A5', 'B5', 'G5', 'A5']), takt: ab(m), v: 0.44);
  }
  final reihe = p.stimme('reihe', klang: vibraphon, pegel: -22, hall: 0.3, lage: 0.25, locker: 0.01);
  for (var m = 3; m <= 11; m++) {
    reihe.spiele(_post(folge[(m - 3) % 4]), takt: ab(m), v: 0.4 + 0.012 * m);
  }
  final schule = p.stimme('schule', klang: staccato, pegel: -24, hall: 0.3, lage: -0.15, locker: 0.012);
  for (var m = 6; m <= 11; m++) {
    schule.spiele(_post(folge[(m - 3) % 4]), takt: ab(m), v: 0.4 + 0.015 * m, um: 12);
  }
  final bass = p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.18, lage: 0, locker: 0.006);
  for (var m = 4; m <= 11; m++) {
    bass.spiele(_post(tief[(m - 4) % 4]), takt: ab(m), v: 0.5);
  }
  final pauken = p.stimme('pauke', klang: pauke, pegel: -24, hall: 0.4, lage: 0.05, locker: 0.004);
  for (var m = 8; m <= 11; m++) {
    pauken.spiele(_post(const ['D2', 'D2', 'A1', 'A1']), takt: ab(m), v: 0.38 + 0.03 * (m - 8));
  }
  // Darüber atmet jemand aus.
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.36, lage: -0.35, locker: 0.02)
    ..spiele('D3:4 | F#3:3 E3:1 | D3:4 | B2:4 | D3:3 C#3:1 | A2:4 |', takt: ab(4), v: 0.48)
    ..spiele('A3:4 | B3:3 A3:1 | G3:2 E3:2 | F#3:4 | G3:3 F#3:1 | E3:4 | D3:4 | F#3:3 E3:1 | D3:2 A2:2 |', takt: ab(6), v: 0.52)
    ..spiele('A3:4 | B3:3 D4:1 | G3:2 A3:2 | D4:4 | B3:3 A3:1 | G3:2 E3:2 | F#3:4 | B3:3 C#4:1 | E3:2 A3:1 r:1 |', takt: ab(9), v: 0.58);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.38, lage: 0.35, locker: 0.016)
    ..spiele('A4:4 | B4:3 A4:1 | G4:2 E4:2 | F#4:4 | G4:3 F#4:1 | E4:4 |', takt: ab(7), v: 0.46)
    ..spiele('F#5:4 | D5:3 E5:1 | G5:2 E5:2 | A5:4 | B5:3 A5:1 | G5:2 E5:2 | F#5:4 | D5:3 E5:1 | C#5:3 r:1 |', takt: ab(9), v: 0.54);
  p.stimme('horn', klang: blech, pegel: -26, hall: 0.4, lage: 0.15, locker: 0.012).begleite('F#3+A3+D4 D3+G3+B3 E3+G3+C#4 F#3+A3+D4 D3+G3+B3 E3+G3+C#4 F#3+A3+D4 D3+G3+B3', const ['0:3.9@.4'], takt: ab(9));
  p.stimme('chor', klang: chorUh, pegel: -26, hall: 0.5, lage: 0).begleite('A3+D4+F#4 B3+D4+F#4 B3+D4+G4 A3+D4+F#4 G3+B3+D4 A3+C#4+E4 A3+D4+F#4 B3+D4+G4 A3+C#4+E4', const ['0:3.8@.4'], takt: ab(9));
  // Achtundzwanzig Lampen gehen aus. Es ist sehr dunkel und sehr still.
  // Dann: lang, kurz, lang. Kommen.
  p.stimme('drueben', klang: glas, pegel: -23, hall: 0.7, lage: 0.7, locker: 0.004).spiele('r:4 | r:1 A5:.75 r:.25 A5:.25 r:.25 A5:.75 r:.75 | r:4 | r:4 | r:4 |', takt: 35, v: 0.42);
  p.stimme('strom', klang: bassStreicher, pegel: -27, hall: 0.5, lage: 0)
    ..spiele('D2:12 |', v: 0.32)
    ..spiele('D2:12 |', takt: 4, v: 0.34)
    ..spiele('D2:4 | D2:4 | D2:4 | D2:4 |', takt: 36, v: 0.3);
  return p;
}

/// „Längsseits“, d-Moll ohne Himmel: eine Wand aus Eisen, dreimal so hoch wie ein Haus.
/// Unten hält jemand zwölftausend Tonnen auf Abstand, und zwei Hände suchen im Dunkeln
/// das dünne Ende.
Partitur laengsseits() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 32, raum: Raum.gewoelbe, samen: 12000, glanz: 0.3);
  // Die Wand. Sie bewegt sich, aber so langsam, dass man sie für Nacht hält.
  p.stimme('wand', klang: blech, pegel: -24, hall: 0.5, lage: 0, locker: 0.02, kette: [() => Filter.tief(620)])
    ..spiele('D2+A2:8 | Eb2+Bb2:8 | D2+A2:8 | C2+G2:8 |', v: 0.42)
    ..spiele('D2+A2+F3:8 | Eb2+Bb2+G3:8 | F2+C3+A3:8 | E2+B2+G#3:8 |', takt: 9, v: 0.48)
    ..spiele('D2+A2+F3:8 | Bb1+F2+D3:8 | G1+D2+Bb2:8 | A1+E2+C#3:8 |', takt: 17, v: 0.46)
    ..spiele('D2+A2:8 | C2+G2:8 | Bb1+F2:8 | A1+E2:8 |', takt: 25, v: 0.4);
  p.stimme('tief', klang: bassStreicher, pegel: -24, hall: 0.36, lage: 0).spiele([for (final t in const ['D2', 'Eb2', 'D2', 'C2', 'D2', 'Eb2', 'F2', 'E2', 'D2', 'Bb1', 'G1', 'A1', 'D2', 'C2', 'Bb1', 'A1']) '$t:8 |'].join(' '), v: 0.42);
  // Die Maschine drüben und die „Frieda“ hier. Beide kommen zusammen, wenn man wartet.
  p.stimme('maschine', klang: grossetrommel, pegel: -27, hall: 0.3, lage: 0.2, locker: 0.004).muster('6...4...', anzahl: 32);
  p.stimme('frieda', klang: randschlag, pegel: -33, hall: 0.1, lage: -0.35, locker: 0.004).muster('4.3.4.3.4.3.', anzahl: 32);
  p.stimme('zitter', klang: zitterstreicher, pegel: -29, hall: 0.5, lage: 0.1)
    ..begleite('D4+F4+A4 D4+F4+A4 Eb4+G4+Bb4 Eb4+G4+Bb4 F4+A4+C5 F4+A4+C5 E4+G#4+B4 E4+G#4+B4', const ['0:3.9@.3'], takt: 9)
    ..begleite('D4+F4+A4 D4+F4+A4 D4+F4+Bb4 D4+F4+Bb4 D4+G4+Bb4 D4+G4+Bb4 C#4+E4+A4 C#4+E4+A4', const ['0:3.9@.32'], takt: 17);
  // Zwei Enden, einen halben Ton zu kalt.
  p.stimme('duenn', klang: zither, pegel: -20.5, hall: 0.36, lage: -0.25, locker: 0.02)
    ..spiele('r:2 A4:.5 Bb4:.5 D5:1 | E5:1.5 D5:.5 Bb4:1 A4:1 | r:4 | r:4 |', takt: 3, v: 0.44)
    ..spiele('r:2 A4:.5 Bb4:.5 D5:1 | E5:1.5 D5:.5 A4:1 F4:1 | r:2 Bb4:.5 C5:.5 Eb5:1 | D5:1.5 Bb4:.5 G4:1 r:1 | r:2 C5:.5 D5:.5 F5:1 | E5:1.5 C5:.5 A4:1 r:1 | B4:.5 D5:.5 E5:1 G#4:1 B4:1 | E4:3 r:1 |', takt: 9, v: 0.48)
    ..spiele('A4:.5 D5:.5 F5:1 E5:.5 D5:.5 A4:1 | F4:1 A4:1 D5:2 | Bb4:.5 D5:.5 F5:1 D5:1 Bb4:1 | A4:1 F4:1 D4:2 | G4:.5 Bb4:.5 D5:1 Bb4:.5 A4:.5 G4:1 | D4:3 r:1 | E4:.5 A4:.5 C#5:1 E5:2 | A4:3 r:1 |', takt: 17, v: 0.5)
    ..spiele('r:4 | r:2 A4:.5 Bb4:.5 D5:1 | r:4 | E5:2 D5:2 | r:4 | r:4 | r:4 | r:4 |', takt: 25, v: 0.36);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.4, lage: -0.4, locker: 0.02)
    ..spiele('F3:4 | E3:2 D3:2 | F3:4 | A3:3 G3:1 | Bb3:4 | A3:2 G3:2 | G3:2 E3:2 | A3:3 r:1 |', takt: 17, v: 0.52)
    ..spiele('D3:6 E3:2 | E3:6 F3:2 | F3:6 D3:2 | E3:4 C#3:4 |', takt: 25, v: 0.44);
  // Oben an der Reling lehnt einer. Er sieht nicht herunter.
  p.stimme('oben', klang: glas, pegel: -28, hall: 0.7, lage: 0.5, locker: 0.02)
    ..spiele('r:4 | A5:4 | r:4 | r:4 | r:4 | F5:4 | r:4 | r:4 |', v: 0.32)
    ..spiele('r:4 | A5:4 | r:4 | r:4 | r:4 | A5:4 | r:4 | A5:2 r:2 |', takt: 25, v: 0.3);
  return p;
}

/// „Ein Wort“, D-Dur: zwei Töne, A und Fis, immer dieselben. Nur was darunter liegt,
/// ändert sich, denn man kann sehr lange daran lesen. Dann kommt von unten ein D und
/// ein A, und das Untere steht oben.
Partitur einWort() {
  final p = Partitur(tempo: 72, zaehler: 4, takte: 40, raum: Raum.saal, samen: 2, glanz: 0.6);
  const wort = 'A4:1 F#4:3 |';
  // Zwei Töne, acht Bedeutungen: ruhig, traurig, weit, warm, fremd, und dann zu Hause.
  const akk = 'D3+A3+D4 B2+F#3+D4 G2+D3+B3 F#2+D3+A3 E2+B2+G3 F#2+C#3+A3 G2+D3+B3 A2+E3+C#4';
  const antwort = 'D3:1 A3:3 |';
  p.stimme('milo', klang: filzklavier, pegel: -19.5, hall: 0.34, lage: 0.15, locker: 0.012)
    ..spiele('$wort r:4 | $wort r:4 | $wort r:4 | $wort r:4 |', v: 0.46)
    ..spiele([for (var i = 0; i < 8; i++) wort].join(' '), takt: 9, v: 0.44)
    ..spiele([for (var i = 0; i < 4; i++) wort].join(' '), takt: 33, v: 0.4)
    ..spiele('r:4 | $wort r:4 | r:4 |', takt: 37, v: 0.32);
  p.stimme('klavier', klang: filzklavier, pegel: -24.5, hall: 0.34, lage: -0.1, locker: 0.016)
    ..begleite('D3+A3+D4 D3+A3+D4 B2+F#3+D4 B2+F#3+D4 G2+D3+B3 G2+D3+B3 A2+E3+C#4 A2+E3+C#4', const ['0:3.9@.3'])
    ..zerlege('D3+A3+D4+F#4 B2+F#3+B3+D4 G2+D3+G3+B3 F#2+D3+A3+D4 E2+B2+G3+B3 F#2+C#3+A3+C#4 G2+D3+G3+B3 A2+E3+A3+C#4', '0.1.2.3.', takt: 9, v: 0.34)
    ..zerlege('D3+A3+D4+F#4 D3+A3+D4+F#4 G2+D3+G3+B3 G2+D3+B3+D4 B2+F#3+B3+D4 E3+G3+B3+E4 A2+E3+G3+C#4 A2+E3+A3+C#4', '01232123', takt: 17, v: 0.36)
    ..zerlege('D3+A3+D4+F#4 C#3+A3+C#4+E4 B2+F#3+B3+D4 A2+E3+A3+C#4 G2+D3+G3+B3 F#2+D3+A3+D4 E3+G3+B3+E4 A2+E3+G3+C#4', '01232123', takt: 25, v: 0.4)
    ..begleite(akk, const ['0:3.9@.28'], takt: 33);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.44, lage: 0)
    ..begleite(akk, const ['0:3.9@.32'], takt: 9)
    ..begleite('A3+D4+F#4 A3+D4+F#4 B3+D4+G4 B3+D4+G4 B3+D4+F#4 B3+E4+G4 A3+C#4+G4 A3+C#4+E4', const ['0:3.9@.38'], takt: 17)
    ..begleite('A3+D4+F#4 A3+C#4+E4 B3+D4+F#4 A3+C#4+E4 B3+D4+G4 A3+D4+F#4 B3+E4+G4 A3+C#4+G4', const ['0:3.9@.44'], takt: 25)
    ..begleite('A3+D4+F#4 B3+D4+F#4 B3+D4+G4 A3+D4+F#4', const ['0:3.9@.3'], takt: 33);
  // Kurz, lang. „D“, sagt er. „A.“
  p.stimme('arne', linie: LinienArt.cello, pegel: -19.5, hall: 0.36, lage: -0.35, locker: 0.02)
    ..spiele('$antwort r:4 | $antwort r:4 | D3:1 A3:1 B3:1 A3:1 | G3:2 E3:2 | A2:1 E3:1 G3:2 | F#3:1 E3:1 C#3:2 |', takt: 17, v: 0.54)
    // Seine Weise fängt mit dem Wort an, nur andersherum. Das hat bis heute keiner gemerkt.
    ..spiele('F#3:1.5 A3:1 D4:1.5 | C#4:1 B3:.5 A3:2.5 | B3:1 C#4:.5 D4:1 E4:1.5 | F#4:3 E4:1 | G4:1 F#4:.5 E4:1 D4:1.5 | C#4:1 D4:.5 E4:1 A3:1.5 | B3:1 C#4:.5 D4:1 C#4:1.5 | A3:4 |', takt: 25, v: 0.58)
    ..spiele('$antwort r:4 | $antwort r:4 | r:4 | r:4 | $antwort D3:4 |', takt: 33, v: 0.44);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.4, lage: 0.35, locker: 0.016)
    ..spiele('D4:2 E4:1 F#4:1 | A4:3 F#4:1 | G4:2 F#4:1 E4:1 | D4:4 | B4:1.5 A4:.5 G4:2 | F#4:1 D4:1 E4:2 | C#4:4 | r:4 |', takt: 19 - 2, v: 0.4)
    ..spiele('A4:4 | E4:2 A4:2 | D5:2 B4:2 | A4:3 r:1 | B4:2 D5:2 | A4:2 F#4:2 | G4:2 B4:2 | E4:3 r:1 |', takt: 25, v: 0.48);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.4, lage: 0.45, locker: 0.016).spiele('r:4 | r:4 | A5:1 F#5:3 | r:4 | r:4 | A5:1 F#5:3 | r:4 | A5:1 G5:3 | A5:1 F#5:3 | r:4 |', takt: 24, v: 0.38);
  p.stimme('harfe', klang: harfe, pegel: -25, hall: 0.4, lage: -0.45, locker: 0.012).zerlege('D3+F#3+A3+D4 A2+C#3+E3+A3 B2+D3+F#3+B3 A2+C#3+E3+A3 G2+B2+D3+G3 F#2+A2+D3+F#3 E3+G3+B3+E4 A2+C#3+G3+A3', '0123....', takt: 25, v: 0.36, um: 12);
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.2, lage: 0, locker: 0.01)
    ..spiele('D2:4 | D2:4 | G1:4 | G1:4 | B1:4 | E2:4 | A1:4 | A1:4 |', takt: 17, v: 0.42)
    ..spiele('D2:4 | C#2:4 | B1:4 | A1:4 | G1:4 | F#1:4 | E2:4 | A1:4 |', takt: 25, v: 0.48)
    ..spiele('D2:4 | B1:4 | G1:4 | F#1:4 | E1:4 | F#1:4 | G1:4 | A1:4 |', takt: 33, v: 0.36);
  // Die Lampe an der Reling.
  p.stimme('lampe', klang: glas, pegel: -28, hall: 0.6, lage: 0.5, locker: 0.01)
    ..spiele('D6:1.5 r:.25 D6:.5 r:.25 D6:.5 r:1 | A5:.5 r:.25 A5:1.5 r:1.75 |', takt: 15, v: 0.36)
    ..spiele('D6:1.5 r:.25 D6:.5 r:.25 D6:.5 r:1 | A5:.5 r:.25 A5:1.5 r:1.75 |', takt: 35, v: 0.28);
  return p;
}

/// „Zwölf Karten“, der Abspann des Jahres im Dreivierteltakt: Jeder Monat bekommt vier
/// Takte und sein eigenes Instrument, und jeder gibt dem nächsten den Ton. Der Dezember
/// hat nur ein Wort. Danach spielen alle, die geschrieben haben, zusammen.
Partitur zwoelfKarten() {
  final p = Partitur(tempo: 138, zaehler: 3, takte: 80, raum: Raum.saal, samen: 1212, glanz: 0.8);
  int ab(int monat) => 5 + (monat - 1) * 4;
  const akk = [
    'G3+C4+E4 G3+C4+E4 A3+C4+F4 A3+C#4+G4', // Januar, Brückenstraße
    'A3+D4+F4 A3+C#4+G4 A3+D4+F4 A3+C4+D4', // Februar, Theater
    'G3+B3+D4 F#3+A3+D4 G3+B3+E4 G3+A3+C#4', // März, Tauwetter
    'A3+D4+F#4 A3+C#4+G4 B3+D4+G4 Bb3+C4+E4', // April, Hafen
    'A3+C4+F4 Bb3+D4+G4 Bb3+C4+E4 A3+C#4+G4', // Mai, eine Schildkröte
    'A3+D4+F4 A3+D4+F4 A3+C4+F4 Bb3+C4+E4', // Juni, unter der Burg
    'A3+C4+F4 Bb3+C4+E4 A3+C4+F4 A3+C4+D4', // Juli, Sprungturm
    'G3+B3+D4 G3+B3+E4 A3+C4+E4 G3+B3+F4', // August, See
    'G3+C4+E4 A3+D4+F4 A3+C4+E4 F#3+C4+D4', // September, Gong
    'G3+B3+D4 G3+B3+D4 A3+C4+E4 A3+C#4+G4', // Oktober, der Rand
    'A3+D4+F#4 B3+D4+F#4 G3+C#4+E4 A3+D4+F#4', // November, Laternen
    'A3+D4+F#4 B3+D4+F#4 B3+D4+G4 A3+C#4+G4', // Dezember
  ];
  const bass = [
    'C2 G2 F2 A1', 'D2 A2 D2 D2', 'G2 F#2 E2 A1', 'D2 A2 G2 C2', 'F2 G2 C2 A1', 'D2 D2 F2 C2', //
    'F2 C2 F2 D2', 'G2 E2 A2 G2', 'C2 F2 A2 D2', 'G2 B2 A2 A1', 'D2 B1 A1 D2', 'D2 B1 G1 A1',
  ];
  const wippt = ['1:.8@.34 2:.8@.28'];
  String tief(String s) => '${[for (final t in s.split(' ')) '$t:1 r:2'].join(' | ')} |';
  final kb = p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.18, lage: -0.05, locker: 0.007);
  final kl = p.stimme('klavier', klang: filzklavier, pegel: -24.5, hall: 0.22, lage: 0.1, locker: 0.01);
  kb.spiele(tief('C2 G2 C2 G2'), v: 0.42);
  kl.begleite('G3+C4+E4 G3+B3+D4 G3+C4+E4 G3+B3+F4', wippt);
  for (var m = 1; m <= 12; m++) {
    kb.spiele(tief(bass[m - 1]), takt: ab(m), v: 0.48);
    if (m < 12) kl.begleite(akk[m - 1], wippt, takt: ab(m));
  }
  p.stimme('januar', klang: heizrohr, pegel: -22, hall: 0.4, lage: 0.4, locker: 0.012).spiele('C4:1.5 E4:.5 G4:1 | C5:2 r:1 | A4:.5 C5:.5 A4:1 F4:1 | G4:2 r:1 |', takt: ab(1), v: 0.54);
  p.stimme('februar', linie: LinienArt.geige, pegel: -20.5, hall: 0.34, lage: 0.35, locker: 0.012).spiele('D5:1.5 F5:.5 C#5:1 | A4:2 r:1 | D5:.5 E5:.5 F5:.5 G5:.5 A5:1 | F5:2 r:1 |', takt: ab(2), v: 0.52);
  p.stimme('maerz', klang: celesta, pegel: -22.5, hall: 0.4, lage: -0.45, locker: 0.006).spiele('B5:.75 G5:.75 D5:.75 B5:.75 | A5:.75 F#5:.75 D5:.75 A5:.75 | G5:.75 E5:.75 B4:.75 G5:.75 | E5:1.5 C#5:1.5 |', takt: ab(3), v: 0.46);
  p.stimme('april', klang: akkordeon, pegel: -21.5, hall: 0.26, lage: -0.3, locker: 0.012).spiele('F#4:1.5 A4:1 D5:.5 | C#5:1 B4:.5 A4:1.5 | B4:1 C#5:.5 D5:1.5 | E5:2 r:1 |', takt: ab(4), v: 0.46);
  p.stimme('mai', linie: LinienArt.fagott, pegel: -19.5, hall: 0.22, lage: 0.15, locker: 0.014).spiele('F2:3 | G2:1 Bb2:1 A2:.5 G2:.5 | C3:1.5 C3:1.5 | C3:1 A2:1 E2:1 |', takt: ab(5), v: 0.54);
  p.stimme('juni', klang: chorUh, pegel: -20.5, hall: 0.4, lage: 0, locker: 0.02).spiele('D3:1.5 C#3:.5 E3:1 | D3:3 | F3:1.5 E3:.5 G3:1 | F3:3 |', takt: ab(6), v: 0.56);
  p.stimme('juli', klang: pizzicato, pegel: -20, hall: 0.26, lage: -0.4, locker: 0.006).spiele('F4:.5 G4:.5 A4:.5 Bb4:.5 C5:.5 D5:.5 | E5:.5 F5:.5 r:2 |', takt: ab(7), v: 0.54);
  p.stimme('platsch', klang: harfe, pegel: -21.5, hall: 0.4, lage: -0.2, locker: 0.004).spiele('F5:.125 E5:.125 D5:.125 C5:.125 Bb4:.125 A4:.125 G4:.125 F4:.125 C4:2 | D4:3 |', takt: ab(7) + 2, v: 0.5);
  // Zwei Hälften, und diesmal wartet keine auf die andere.
  p.stimme('august', linie: LinienArt.altflote, pegel: -20.5, hall: 0.36, lage: 0.35, locker: 0.014).spiele('B4:1 E5:.5 D5:1.5 | r:2.5 B4:.5 | C5:1 B4:.5 A4:1.5 | r:3 |', takt: ab(8), v: 0.52);
  p.stimme('august2', linie: LinienArt.klarinette, pegel: -21, hall: 0.3, lage: -0.3, locker: 0.014).spiele('r:2.5 B4:.5 | G4:1 C5:.5 B4:1.5 | r:2.5 A4:.5 | G4:1 A4:.5 B4:1.5 |', takt: ab(8), v: 0.5);
  p.stimme('september', klang: vibraphon, pegel: -21, hall: 0.36, lage: 0.2, locker: 0.006).spiele('G4:1.5 C5:1.5 | A4:1.5 D5:1.5 | C5:.5 B4:.5 A4:.5 G4:.5 E4:1 | D4:3 |', takt: ab(9), v: 0.52);
  p.stimme('oktober', linie: LinienArt.trompete, pegel: -22, hall: 0.3, lage: 0.3, locker: 0.01).spiele('D5:1 B4:.5 C5:.5 D5:1 | G5:2 D5:1 | E5:1 C5:.5 D5:.5 E5:1 | A5:2 r:1 |', takt: ab(10), v: 0.46);
  p.stimme('november', klang: harmonium, pegel: -21, hall: 0.26, lage: -0.15, locker: 0.012).spiele('D4:1 D4:.5 F#4:.5 D4:.5 F#4:.5 | A4:1.5 F#4:1 D4:.5 | E4:.5 E4:.5 E4:.5 E4:.5 F#4:.5 E4:.5 | D4:3 |', takt: ab(11), v: 0.52);
  // Der Dezember. Es ist nur ein Wort.
  p.stimme('dezember', klang: filzklavier, pegel: -18.5, hall: 0.36, lage: 0.05, locker: 0.012)
    ..spiele('A4:1 F#4:2 | r:3 | A4:1 F#4:2 | r:3 |', takt: ab(12), v: 0.5)
    ..spiele('A4:1 F#4:2 | r:3 | r:3 | r:3 |', takt: 77, v: 0.38);
  final antwort = p.stimme('antwort', linie: LinienArt.cello, pegel: -20, hall: 0.36, lage: -0.35, locker: 0.018)..spiele('r:3 | D3:1 A3:2 | r:3 | D3:1 A3:2 |', takt: ab(12), v: 0.54);
  // Alle zusammen: Arnes Weise, und jeder hängt seine Zeile hinein.
  const weise = 'F#4:1.5 A4:1 D5:.5 | C#5:1 B4:.5 A4:1.5 | B4:1 C#5:.5 D5:1 E5:.5 | F#5:2.5 r:.5 | G5:1 F#5:.5 E5:1 D5:.5 | C#5:1 D5:.5 E5:1 A4:.5 | B4:1 C#5:.5 D5:1 C#5:.5 | D5:2.5 r:.5 |';
  const terz = 'D4:1.5 F#4:1 A4:.5 | A4:1 G4:.5 E4:1.5 | G4:1 A4:.5 B4:1 C#5:.5 | D5:2.5 r:.5 | E5:1 D5:.5 B4:1 B4:.5 | A4:1 B4:.5 C#5:1 G4:.5 | G4:1 A4:.5 E4:1 G4:.5 | F#4:2.5 r:.5 |';
  const tutti = 'A3+D4+F#4 A3+C#4+G4 B3+D4+G4 A3+D4+F#4 B3+E4+G4 A3+C#4+G4 B3+D4+G4/A3+C#4+G4 A3+D4+F#4';
  for (final (t, v) in const [(53, 0.5), (61, 0.58)]) {
    kb.spiele('${tief('D2 A1 G2 D2 E2 A2')} G2:1.5 A2:1.5 | D2:1 A1:1 D2:1 |', takt: t, v: v);
    kl.begleite(tutti, wippt, takt: t);
  }
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.28, lage: -0.2, locker: 0.012)
    ..spiele(weise, takt: 53, v: 0.52)
    ..spiele(terz, takt: 61, v: 0.5);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20.5, hall: 0.36, lage: 0.35, locker: 0.014)
    ..spiele(terz, takt: 53, v: 0.44)
    ..spiele(weise, takt: 61, v: 0.56)
    ..spiele('A4:3 | B4:3 | G4:3 | A4:3 | F#4:3 | D4:3 | E4:3 | D4:3 |', takt: 69, v: 0.42);
  p.stimme('balg', klang: akkordeon, pegel: -25, hall: 0.24, lage: -0.4, locker: 0.012)
    ..begleite(tutti, const ['0:1.4@.4 1.5:1.4@.36'], takt: 53)
    ..begleite(tutti, const ['0:1.4@.46 1.5:1.4@.42'], takt: 61);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -25.5, hall: 0.4, lage: 0)
    ..begleite(tutti, const ['0:2.9@.4'], takt: 61)
    ..begleite('A3+D4+F#4 B3+D4+F#4 B3+D4+G4 A3+D4+F#4 B3+D4+F#4 B3+D4+G4 A3+C#4+G4 A3+D4+F#4', const ['0:2.9@.34'], takt: 69);
  // Die sieben b und zwölf Laternen.
  p.stimme('glanz', klang: celesta, pegel: -26, hall: 0.42, lage: 0.5, locker: 0.014).spiele('r:2 A5:1 | r:2 E6:1 | r:2 D6:1 | F#6:1 D6:1 A5:1 | r:2 B5:1 | r:2 E6:1 | r:2 D6:1 | D6:1 A5:1 F#5:1 |', takt: 61, v: 0.4);
  antwort
    ..spiele('F#3:3 | E3:3 | G3:3 | A3:3 | B3:3 | A3:3 | G3:1.5 A3:1.5 | D3:3 |', takt: 61, v: 0.46)
    ..spiele('D3:3 | B2:3 | G2:3 | D3:3 | B2:3 | G2:3 | A2:3 | D3:3 | r:3 | D3:1 A3:2 | r:3 | r:3 |', takt: 69, v: 0.44);
  kb.spiele(tief('D2 B1 G1 D2 B1 G1 A1 D2'), takt: 69, v: 0.4);
  kl.begleite('A3+D4+F#4 B3+D4+F#4 B3+D4+G4 A3+D4+F#4 B3+D4+F#4 B3+D4+G4 A3+C#4+G4 A3+D4+F#4', wippt, takt: 69);
  // „Man sagt Guten Morgen. Und am nächsten Tag wieder.“
  kl.begleite('r r D3+A3+D4 r', const ['0:2.9@.26'], takt: 77);
  p.stimme('besen', klang: besenTipp, pegel: -31, hall: 0.12, lage: 0.2, locker: 0.004)
    ..muster('.45', takt: 5, anzahl: 44)
    ..muster('.56', takt: 53, anzahl: 16);
  return p;
}
