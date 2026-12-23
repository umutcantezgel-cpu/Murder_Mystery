import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Fernsehstudio Tannenhöhe, die Nacht vor Sendeschluss: zwei Verhöre. Eine hat
// alles gehört und sagt es nicht, einer hat alles gezählt und nichts gesagt.

/// Verhör „Vier Töne“ in F-Dur, das nach d-Moll klingt: Hedda summt C, A, F und
/// E, ohne es zu merken. Solange sie summt, ist alles gut. Durch die Wände hört
/// man, was sie hört: ein Haus voller Leute, jeder mit seinem Satz. Dann fehlt
/// dem Pausenzeichen der letzte Ton, dann zwei, dann drei.
Partitur verhoerHedda() {
  final p = Partitur(tempo: 66, zaehler: 4, takte: 28, raum: Raum.saal, samen: 691, glanz: 1.1);
  const akkA = 'F3+A3+C4+E4 D3+A3+C4+F4 Bb2+F3+A3+D4 A2+E3+G3+D4/A2+E3+G3+C#4';
  const akkB = 'D3+A3+C4+F4 G2+D3+F3+Bb3 C3+G3+Bb3+E4 F3+A3+C4+E4 Bb2+F3+A3+D4 E3+G3+Bb3+D4 A2+E3+G3+C#4 A2+E3+G3+C#4';
  const akkC = 'Bb2+F3+A3+D4 A2+E3+A3+C4 G2+D3+F3+Bb3 F2+C3+A3+C4 Bb2+F3+A3+D4 G2+D3+Bb3+E4 A2+E3+G3+D4 A2+E3+G3+C#4';
  p.stimme('vibraphon', klang: vibraphon, pegel: -22.5, hall: 0.4, lage: 0.05, locker: 0.012)
    ..spiele('C5:1 A4:1 F4:1 E4:1 | r:4 | C5:1 A4:1 F4:1 E4:1 | r:4 | C5:1 A4:1 F4:1 E4:1 | r:2 D4:1 E4:1 | F4:1 E4:.5 D4:.5 C#4:2 | r:4 |', v: 0.5)
    // Sie hört zu. Ganz ohne Summen kommt sie auch da nicht aus.
    ..spiele('r:4 | r:4 | r:2 C5:.5 A4:.5 F4:.5 E4:.5 | r:4 | r:4 | r:4 | r:2 C5:.5 A4:.5 F4:.5 E4:.5 | r:4 |', takt: 9, v: 0.34)
    // Der letzte Ton fehlt. Dann zwei. Dann drei.
    ..spiele('C5:1 A4:1 F4:2 | r:4 | C5:1 A4:3 | r:4 | C5:4 | r:4 | r:4 | r:4 |', takt: 17, v: 0.46)
    ..spiele('C5:1 A4:1 F4:1 E4:1 | r:4 | C5:1 A4:1 F4:1 E4:1 | r:4 |', takt: 25, v: 0.44);
  p.stimme('epiano', klang: epiano, pegel: -25, hall: 0.3, lage: -0.22, locker: 0.014)
    ..begleite('$akkA $akkA', const ['1:2.8@.4'], v: 0.36)
    ..begleite(akkB, const ['0:1.8@.34 2.5:1.3@.28'], takt: 9, v: 0.34)
    ..begleite(akkC, const ['0:3.8@.4'], takt: 17, v: 0.38)
    ..begleite(akkA, const ['1:2.8@.36'], takt: 25, v: 0.34);
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.18, locker: 0.01)
    ..spiele('F2:3 r:1 | D2:3 r:1 | Bb1:3 r:1 | A1:2 E2:1 r:1 | F2:3 r:1 | D2:3 r:1 | Bb1:3 r:1 | A1:2 A1:1 r:1 |', v: 0.5)
    ..spiele('D2:2 A2:2 | G1:2 D2:2 | C2:2 G2:2 | F2:2 C2:2 | Bb1:2 F2:2 | E2:2 Bb1:2 | A1:2 E2:2 | A1:2 r:2 |', takt: 9, v: 0.52)
    ..spiele('Bb1:4 | A1:4 | G1:4 | F1:4 | Bb1:4 | G1:4 | A1:4 | A1:4 |', takt: 17, v: 0.5)
    ..spiele('F2:3 r:1 | D2:3 r:1 | Bb1:3 r:1 | A1:2 r:2 |', takt: 25, v: 0.46);
  // Durch die Wände, jeder in seinem Zimmer: Thea zählt, Bruno sagt drei Wörter,
  // Vera schreibt einen Brief, Enzo pfeift, Voss rechnet, Marlies übt.
  List<Filter Function()> wand(double f) => [() => Filter.hoch(190), () => Filter.tief(f, q: 0.6), () => Filter.glocke(620, 3, q: 1.2)];
  p.stimme('fundus', linie: LinienArt.klarinette, pegel: -25.5, hall: 0.5, lage: -0.6, locker: 0.02, kette: wand(1500))
      .spiele('F4:.5 G4:.5 F4:.5 G4:.5 A4:.5 r:1.5 | r:4 | r:4 | r:4 | F4:.5 G4:.5 F4:.5 G4:.5 A4:.5 Bb4:.5 r:1 | r:4 | r:4 | r:4 |', takt: 9, v: 0.5);
  p.stimme('studio', linie: LinienArt.fagott, pegel: -25.5, hall: 0.5, lage: 0.55, locker: 0.02, kette: wand(1300))
      .spiele('r:4 | D3:1 r:.5 F3:.5 D3:1 r:1 | r:4 | r:4 | r:4 | Bb2:.5 r:.5 D3:1 r:2 | r:4 | r:4 |', takt: 9, v: 0.5);
  p.stimme('kulisse', linie: LinienArt.geige, pegel: -26, hall: 0.55, lage: 0.35, locker: 0.02, kette: wand(1900))
      .spiele('r:4 | r:4 | r:1 E5:1.5 D5:.5 C5:1 | C5:2 A4:1 r:1 | r:4 | r:4 | r:1 E5:1.5 D5:.5 C#5:1 | A4:3 r:1 |', takt: 9, v: 0.44);
  p.stimme('hof', klang: mandoline, pegel: -27, hall: 0.5, lage: -0.35, locker: 0.02, kette: wand(1700))
      .spiele('r:4 | r:4 | r:4 | r:2 A4:.5 C5:.5 F5:1 | r:4 | r:2.5 G4:.5 Bb4:.5 D5:.5 | r:4 | r:4 |', takt: 9, v: 0.42);
  // „Keiner hat je mit mir gegessen.“
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.38, lage: -0.1, locker: 0.022)
    ..spiele('D4:2 F4:1.5 E4:.5 | C4:3 A3:1 | Bb3:2 D4:1.5 C4:.5 | A3:3 r:1 | D4:1.5 E4:.5 F4:1 A4:1 | G4:2 E4:1 D4:1 | D4:2 E4:1 D4:1 | C#4:3 r:1 |', takt: 17, v: 0.52)
    ..spiele('C4:4 | A3:4 | F3:2 D3:2 | E3:3 r:1 |', takt: 25, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4)
    ..begleite(akkC, const ['0:3.9@.34'], takt: 17, v: 0.34)
    ..begleite(akkA, const ['0:3.9@.28'], takt: 25, v: 0.3);
  // Der kleine Kasten aus Holz auf dem Mischpult.
  p.stimme('kasten', klang: spieluhr, pegel: -29, hall: 0.5, lage: 0.4, locker: 0.004)
    ..spiele('r:4 | C6:.5 A5:.5 F5:.5 E5:.5 r:2 | r:4 | r:4 |', takt: 5, v: 0.34)
    ..spiele('r:4 | C6:.5 A5:.5 F5:.5 E5:.5 r:2 | r:4 | C6:.5 A5:.5 F5:.5 E5:1 r:1.5 |', takt: 25, v: 0.38);

  // --- Der Druck ---
  // Ein Mikrofon ist offen, dann noch eines, dann alle.
  p.stimme('netz', klang: bassStreicher, pegel: -27, hall: 0.12, stamm: 'spannung', kette: [() => Filter.tief(420)])
      .spiele('F2:4 | D2:4 | Bb1:4 | A1:4 | F2:4 | D2:4 | Bb1:4 | A1:4 | D2:4 | G1:4 | C2:4 | F2:4 | Bb1:4 | E2:4 | A1:4 | A1:4 | Bb1:4 | A1:4 | G1:4 | F1:4 | Bb1:4 | G1:4 | A1:4 | A1:4 | F2:4 | D2:4 | Bb1:4 | A1:3 r:1 |', v: 0.44);
  p.stimme('testton', klang: testton, pegel: -35, hall: 0.2, lage: 0.5, locker: 0, stamm: 'spannung')
    ..spiele('r:4 | r:3 A5:1 | r:4 | r:3 A5:1 |', takt: 5, v: 0.3)
    ..spiele('A5:1 r:3 | r:4 | A5:1 r:3 | r:4 | A5:1 r:1 A5:1 r:1 | r:4 | A5:.5 r:.5 A5:.5 r:.5 A5:.5 r:.5 A5:.5 r:.5 | A5:4 |', takt: 17, v: 0.34);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....8.7.....', anzahl: 28, dauer: 0.6);
  p.stimme('spule', klang: besenKreis, pegel: -33, hall: 0.1, lage: -0.4, locker: 0.004, stamm: 'spannung').muster('5...4...5...4...', anzahl: 28, dauer: 0.9);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.4, lage: 0.2, stamm: 'spannung')
    ..spiele('A4+C5:4 | A4+D5:4 | F4+D5:4 | G4+C#5:4 |', takt: 5, v: 0.34)
    ..spiele('F4+A4:4 | F4+Bb4:4 | G4+Bb4:4 | A4+C5:4 | F4+D5:4 | G4+D5:4 | G4+C#5:4 | A4+C#5:4 |', takt: 9, v: 0.4)
    ..spiele('D5+F5:4 | C5+E5:4 | Bb4+D5:4 | A4+C5:4 | D5+F5:4 | Bb4+E5:4 | A4+D5:4 | A4+C#5:4 |', takt: 17, v: 0.48)
    ..spiele('A4+C5:4 | A4+D5:4 | F4+Bb4:4 | E4+A4:3 r:1 |', takt: 25, v: 0.36);
  return p;
}

/// Verhör „Elf Sekunden“ in c-Moll: Vier Takte dauern hier genau elf Sekunden,
/// denn so viel kostet bei Voss alles. Zwei Wörter, „und bitte“, sind Auftakt und
/// Schlag. In der Mitte steht, was niemand wissen soll: drei Folgen, die er
/// selbst geschrieben hat. Die Celesta spielt es, viel zu klein.
Partitur verhoerVoss() {
  final p = Partitur(tempo: 960 / 11, zaehler: 4, takte: 40, raum: Raum.zimmer, samen: 692, glanz: 1.0);
  // „Und bitte.“
  const satz = 'r:3.5 G3:.5 | C4:.5 r:.5 Eb4:.5 D4:.5 C4:.5 r:1 G3:.5 | Ab3:.5 r:.5 C4:.5 B3:.5 Ab3:.5 r:1 G3:.5 | G3:.5 r:3.5 |';
  const antwort = 'r:3.5 G3:.5 | C4:.5 r:.5 Eb4:.5 F4:.5 G4:.5 r:1 F4:.5 | Eb4:.5 r:.5 D4:.5 C4:.5 B3:.5 r:.5 D4:.5 B3:.5 | C4:.5 r:3.5 |';
  const zeile = 'G4:1.5 Ab4:.5 G4:1 Eb4:1 | F4:1.5 G4:.5 F4:1 D4:1 | Eb4:1.5 F4:.5 Eb4:1 C4:1 | D4:3 r:1 |';
  const zeile2 = 'G4:1.5 Ab4:.5 Bb4:1 G4:1 | Ab4:1.5 G4:.5 F4:1 C5:1 | Bb4:1 Ab4:1 G4:1 F4:1 | G4:3 r:1 |';
  const akkA = 'C3+Eb3+G3 C3+Eb3+G3 F2+C3+Ab3 G2+D3+B3';
  const akkM = 'C3+Eb3+G3 Bb2+D3+F3 Ab2+C3+Eb3 G2+B2+D3 Eb3+G3+Bb3 F2+C3+Ab3 Bb2+D3+Ab3 Eb3+G3+Bb3/G2+D3+B3';
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -22, hall: 0.2, lage: 0.1, locker: 0.004)
    ..spiele('$satz $antwort', v: 0.6)
    ..spiele('$satz $antwort', takt: 9, v: 0.62)
    ..spiele('$satz $antwort', takt: 33, v: 0.56);
  p.stimme('pizz', klang: pizzicato, pegel: -23, hall: 0.18, lage: -0.2, locker: 0.004)
    ..begleite('$akkA $akkA', const ['0:.4@.5 1:.4@.36 2:.4@.44 3:.4@.36'], v: 0.44)
    ..begleite('$akkA $akkA', const ['0:.4@.5 1:.4@.36 2:.4@.44 3:.4@.36'], takt: 9, v: 0.46)
    ..begleite(akkM, const ['0:.8@.4 2:.8@.34'], takt: 17, v: 0.36)
    ..begleite('$akkA $akkA', const ['0:.4@.5 1:.4@.36 2:.4@.44 3:.4@.36'], takt: 33, v: 0.42);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.14, locker: 0.004)
    ..spiele('C2:.5 r:1.5 G1:.5 r:1.5 | C2:.5 r:1.5 G1:.5 r:1.5 | F1:.5 r:1.5 F2:.5 r:1.5 | G1:.5 r:1.5 G1:.5 r:1 G1:.5 | C2:.5 r:1.5 G1:.5 r:1.5 | C2:.5 r:1.5 Eb2:.5 r:1.5 | F2:.5 r:1.5 G2:.5 r:1.5 | C2:.5 r:3.5 |', v: 0.58)
    ..spiele('C2:.5 r:1.5 G1:.5 r:1.5 | C2:.5 r:1.5 G1:.5 r:1.5 | F1:.5 r:1.5 F2:.5 r:1.5 | G1:.5 r:1.5 G1:.5 r:1 G1:.5 | C2:.5 r:1.5 G1:.5 r:1.5 | C2:.5 r:1.5 Eb2:.5 r:1.5 | F2:.5 r:1.5 G2:.5 r:1.5 | C2:.5 r:3.5 |', takt: 9, v: 0.6)
    ..spiele('C2:2 G1:2 | Bb1:2 F2:2 | Ab1:2 Eb2:2 | G1:2 D2:2 | Eb2:2 Bb1:2 | F2:2 C2:2 | Bb1:2 F1:2 | Eb2:2 G1:2 |', takt: 17, v: 0.5)
    ..spiele('C2:4 | Bb1:4 | Ab1:4 | G1:4 | Ab1:4 | F1:4 | G1:4 | G1:3 r:1 |', takt: 25, v: 0.48)
    ..spiele('C2:.5 r:1.5 G1:.5 r:1.5 | C2:.5 r:1.5 G1:.5 r:1.5 | F1:.5 r:1.5 F2:.5 r:1.5 | G1:.5 r:1.5 G1:.5 r:1 G1:.5 | C2:.5 r:1.5 G1:.5 r:1.5 | C2:.5 r:1.5 Eb2:.5 r:1.5 | F2:.5 r:1.5 G2:.5 r:1.5 | C2:.5 r:3.5 |', takt: 33, v: 0.54);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24, hall: 0.26, lage: -0.3, locker: 0.006)
    ..spiele('r:4 | r:2 G4:.5 r:.5 Eb4:.5 r:.5 | r:2 F4:.5 r:.5 C4:.5 r:.5 | D4:.5 r:.5 F4:.5 r:.5 D4:.5 r:1.5 | r:4 | r:2 G4:.5 r:.5 Bb4:.5 r:.5 | r:2 F4:.5 r:.5 D4:.5 r:.5 | Eb4:.5 r:3.5 |', takt: 9, v: 0.46)
    ..spiele('r:4 | r:2 G4:.5 r:.5 Eb4:.5 r:.5 | r:2 F4:.5 r:.5 C4:.5 r:.5 | D4:.5 r:.5 F4:.5 r:.5 D4:.5 r:1.5 | r:4 | r:2 G4:.5 r:.5 Bb4:.5 r:.5 | r:2 F4:.5 r:.5 D4:.5 r:.5 | Eb4:.5 r:3.5 |', takt: 33, v: 0.42);
  // Folge drei, vier und fünf. Zuerst spielt es das Cello, für sich.
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.3, lage: -0.05, locker: 0.016)
    ..spiele('$zeile $zeile2', takt: 17, um: -12, v: 0.54)
    ..spiele('C3:4 | D3:4 | C3:4 | B2:4 | C3:4 | Ab2:4 | D3:2 F3:2 | D3:3 r:1 |', takt: 25, v: 0.36);
  // Dann steht es da, in seiner Handschrift, viel zu klein.
  p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.46, lage: 0.25, locker: 0.01)
    ..spiele('$zeile ${zeile2.replaceAll('G4:3 r:1 |', 'G4:2 B4:1 r:1 |')}', takt: 25, um: 24, v: 0.32)
    ..spiele('r:4 | r:4 | r:4 | r:2 G5:.5 Ab5:.5 G5:1 |', takt: 37, v: 0.26);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.36)
    ..begleite(akkM, const ['0:3.9@.34'], takt: 17, v: 0.32)
    ..spiele('G3+C4+Eb4:4 | F3+Bb3+D4:4 | Eb3+Ab3+C4:4 | D3+G3+B3:4 | Eb3+Ab3+C4:4 | F3+Ab3+C4:4 | F3+G3+D4:4 | F3+G3+B3:3 r:1 |', takt: 25, v: 0.36);

  // --- Der Druck ---
  // Die Stoppuhr zählt laut bis sechzig. Bei vierzig verschluckt er sich.
  final uhr = p.stimme('stoppuhr', klang: uhrtick, pegel: -30, hall: 0.16, lage: 0.4, locker: 0, stamm: 'spannung');
  final husten = p.stimme('husten', klang: randschlag, pegel: -27, hall: 0.2, lage: 0.4, locker: 0, stamm: 'spannung');
  for (var takt = 1; takt <= 40; takt++) {
    // Schlag vierzig der ersten, zweiten und dritten Minute: Takt 10, 25 und 40.
    final hustet = (takt * 4) % 60 == 40;
    uhr.muster(hustet ? '735363536353....' : '7353635363536353', takt: takt);
    if (hustet) husten.muster('............9.75', takt: takt);
  }
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.8.7.', anzahl: 40, dauer: 0.5);
  p.stimme('staccato', klang: staccato, pegel: -24.5, hall: 0.18, lage: -0.25, locker: 0.003, stamm: 'spannung')
    ..zerlege('$akkA $akkA', '01210121', um: 12, v: 0.4, halten: 0.4)
    ..zerlege('$akkA $akkA', '0121012101210121', takt: 9, um: 12, v: 0.42, halten: 0.4)
    ..zerlege(akkM.substring(0, akkM.indexOf('/')), '01210121', takt: 17, um: 12, v: 0.4, halten: 0.5)
    ..zerlege('C3+Eb3+G3 Bb2+D3+F3 Ab2+C3+Eb3 G2+B2+D3 Ab2+C3+Eb3 F2+C3+Ab3 G2+D3+F3 G2+D3+B3', '01210121', takt: 25, um: 12, v: 0.4, halten: 0.5)
    ..zerlege('$akkA $akkA', '0121012101210121', takt: 33, um: 12, v: 0.46, halten: 0.4);
  p.stimme('blech', klang: blech, pegel: -26, hall: 0.3, lage: 0.2, locker: 0.004, stamm: 'spannung')
    ..spiele('r:3.5 G3:.5 | C4+G3:2 r:2 | r:4 | r:4 | r:3.5 G3:.5 | C4+G3:2 r:2 | r:4 | r:4 |', takt: 9, v: 0.4)
    ..spiele('r:3.5 G3:.5 | C4+G3:2 r:2 | r:3.5 G3:.5 | B3+G3:2 r:2 | r:3.5 G3:.5 | C4+G3:2 r:2 | r:3.5 G3:.5 | C4+G3:2 r:2 |', takt: 33, v: 0.46);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26.5, hall: 0.34, lage: 0.25, stamm: 'spannung')
    ..spiele('G4+C5:4 | F4+Bb4:4 | Eb4+Ab4:4 | D4+G4:4 | G4+Bb4:4 | Ab4+C5:4 | Ab4+D5:4 | G4+Eb5:2 G4+B4:2 |', takt: 17, v: 0.4)
    ..spiele('G4+Eb5:4 | F4+D5:4 | Eb4+C5:4 | D4+B4:4 | Eb4+C5:4 | F4+C5:4 | F4+D5:4 | F4+B4:3 r:1 |', takt: 25, v: 0.44)
    ..spiele('G4+Eb5:4 | G4+Eb5:4 | Ab4+F5:4 | G4+D5:4 | G4+Eb5:4 | C5+Eb5:4 | Ab4+D5:4 | G4+C5:3 r:1 |', takt: 33, v: 0.42);
  return p;
}
