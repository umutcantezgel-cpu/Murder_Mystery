import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Das Museum am Markt, nachts: vierzig Uhren, elfhundertsechs Dinge und ein
// Nachtwächter, der sie alle grüßt. Die Musik geht im Sekundentakt.

/// Unterwegs im Museum „Guten Abend, Stopfpilz“ in F-Dur: Die Klarinette grüßt,
/// kurz, kurz, lang, und jedes Mal grüßt ein anderes Ding zurück. Takt für Takt
/// tickt es, eine Uhr geht nach. Am Ende grüßen alle zusammen den, der sonst
/// nie gegrüßt wird.
Partitur museum() {
  final p = Partitur(tempo: 60, zaehler: 4, takte: 32, swing: 0.6, raum: Raum.saal, samen: 651, glanz: 1.5);
  const gang = 'F2:1 r:1 C3:.5 r:1.5 | D2:1 r:1 A2:.5 r:1.5 | G2:1 r:1 D3:.5 r:1.5 | C2:1 r:1 G2:.5 r:1.5 | A2:1 r:1 E3:.5 r:1.5 | D2:1 r:1 F#2:.5 A2:.5 r:1 | G2:1 r:1 Bb2:.5 r:1.5 | C2:1 r:1 E2:.5 G2:.5 r:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -23, hall: 0.24, locker: 0.01)
    ..spiele(gang, v: 0.56)
    ..spiele(gang, takt: 9, v: 0.6)
    ..spiele('Bb2:1 r:1 F2:.5 r:1.5 | Bb2:1 r:1 Db3:.5 r:1.5 | A2:1 r:1 E3:.5 r:1.5 | Ab2:1 r:1 D3:.5 r:1.5 | G2:1 r:1 D3:.5 r:1.5 | C3:1 r:1 G2:.5 r:1.5 | F2:1 r:3 | r:4 |', takt: 17, v: 0.6)
    ..spiele(gang, takt: 25, v: 0.56);
  const akk = 'A3+C4+E4 A3+C4+F4 Bb3+D4+F4 Bb3+E4+G4 G3+C4+E4 F#3+C4+Eb4 F3+Bb3+D4 E3+Bb3+D4/E3+Bb3+C4';
  p.stimme('klavier', klang: filzklavier, pegel: -26.5, hall: 0.34, lage: -0.2, locker: 0.016)
    ..begleite(akk, const ['1:.6@.36 2.67:1@.3'], v: 0.36)
    ..begleite(akk, const ['1:.6@.38 2.67:1@.34', '.67:.4@.3 1.67:1.6@.36'], takt: 9, v: 0.4)
    ..begleite('A3+D4+F4 G3+Db4+F4 G3+C4+E4 F3+B3+D4 F3+Bb3+D4 E3+Bb3+D4', const ['0:3.2@.38'], takt: 17, v: 0.38)
    ..begleite(akk, const ['1:.6@.36 2.67:1@.3'], takt: 25, v: 0.36);
  // Der Gruß.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.4, lage: 0.05, locker: 0.02)
    ..spiele('r:1 C4:.25 C4:.25 F4:1 C4:.5 r:1 | r:4 | r:1 D4:.25 D4:.25 Bb4:1 F4:.5 r:1 | r:4 | r:1 E4:.25 E4:.25 G4:1 E4:.5 r:1 | r:4 | r:1 F4:.25 F4:.25 D5:1 Bb4:.5 r:1 | r:4 |', v: 0.5)
    ..spiele(
        'C4:.5 F4:.5 A4:1 G4:1 F4:1 | A4:1.5 F4:.5 D4:1 r:1 | Bb3:.5 D4:.5 F4:1 A4:1 G4:1 | E4:2 C4:1 r:1 | '
        'C4:.5 E4:.5 G4:1 B4:1 A4:1 | C5:1 A4:.5 F#4:.5 Eb4:1 r:1 | D4:.5 F4:.5 Bb4:1 A4:.5 G4:.5 F4:1 | E4:1.5 D4:.5 C4:1 r:1 |',
        takt: 9,
        v: 0.54)
    ..spiele('r:1 C4:.25 C4:.25 F4:1 C4:.5 r:1 | r:4 | r:1 D4:.25 D4:.25 Bb4:1 F4:.5 r:1 | r:4 | r:1 E4:.25 E4:.25 G4:1 E4:.5 r:1 | r:4 | r:2 D4:.5 F4:.5 Bb4:1 | A4:1 G4:1 E4:1 r:1 |', takt: 25, v: 0.46);
  // Wer antwortet: ein Glöckchen, ein Glas, eine Harfe, etwas Altes aus Holz.
  final cel = p.stimme('celesta', klang: celesta, pegel: -26.5, hall: 0.5, lage: 0.4, locker: 0.012)
    ..spiele('r:.5 F5:.25 F5:.25 A5:1 F5:.5 r:1.5 |', takt: 2, v: 0.44)
    ..spiele('r:.5 F5:.25 F5:.25 A5:1 F5:.5 r:1.5 |', takt: 26, v: 0.42)
    // Das Pausenzeichen der Tannenhöhe. Hier grüßt es auch.
    ..spiele('C5:1 A5:1 F5:1 E5:1 | F5:1 Db5:1 Bb4:2 | C5:1 G5:1 E5:1 B4:1 | D5:1 B4:1 Ab4:2 | Bb4:1 F5:1 D5:1 A4:1 | C5:1 Bb4:1 G4:2 | A4:4 |', takt: 17, v: 0.46);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25.5, hall: 0.46, lage: -0.4, locker: 0.012, nach: (b) => b.tremolo(4.6, 0.3))
    ..spiele('r:.5 G5:.25 G5:.25 Bb5:1 E5:.5 r:1.5 |', takt: 4, v: 0.44)
    ..spiele('r:4 | r:2 D5:.5 F5:.5 A5:1 | r:4 | r:2 G4:.5 Bb4:.5 E5:1 | r:4 | r:2 F#4:.5 A4:.5 Eb5:1 | r:4 | r:2 E5:.5 G5:.5 Bb5:1 |', takt: 9, v: 0.36)
    ..spiele('r:.5 G5:.25 G5:.25 Bb5:1 E5:.5 r:1.5 |', takt: 28, v: 0.42);
  p.stimme('harfe', klang: harfe, pegel: -26, hall: 0.42, lage: 0.25, locker: 0.012)
    ..spiele('r:.5 F#4:.25 F#4:.25 C5:1 A4:.5 r:1.5 |', takt: 6, v: 0.46)
    ..spiele('r:.5 F#4:.25 F#4:.25 C5:1 A4:.5 r:1.5 |', takt: 30, v: 0.44)
    ..zerlege('Bb2+F3+A3+D4 Bb2+F3+G3+Db4 A2+E3+G3+C4 Ab2+D3+F3+B3 G2+D3+F3+Bb3 C3+E3+G3+Bb3', '0123.21.', takt: 17, v: 0.34, halten: 2.4);
  p.stimme('cello', linie: LinienArt.cello, pegel: -25, hall: 0.4, lage: -0.15, locker: 0.026)
    ..spiele('r:.5 G3:.25 G3:.25 Bb3:1 C4:.5 r:1.5 |', takt: 8, v: 0.48)
    ..spiele('D3:2 F3:1 A3:1 | G3:3 r:1 | E3:2 G3:1 C4:1 | B3:3 r:1 | Bb3:2 A3:1 F3:1 | G3:2 E3:1 C3:1 | F3:3 r:1 |', takt: 17, v: 0.5);
  // Alle auf einmal, und in der Mitte einer, der nicht weiß, wohin mit der Mütze.
  cel.spiele('r:2.5 F5:.25 F5:.25 A5:1 |', takt: 32, v: 0.4);
  p.stimme('alle', klang: gedaempfteStreicher, pegel: -29, hall: 0.42).begleite('F3+Bb3+D4 E3+Bb3+C4', const ['0:3.8'], takt: 31, v: 0.4);
  // Sekunde für Sekunde. Bei Takt 23 schweigt alles außer den Uhren, fünf Schläge lang.
  p.stimme('uhr', klang: uhrtick, pegel: -31.5, hall: 0.3, lage: 0.3, locker: 0).muster('7.5.6.5.', anzahl: 32);
  p.stimme('uhr2', klang: uhrtick, pegel: -36.5, hall: 0.5, lage: -0.5, locker: 0.004).muster('.4...3..', anzahl: 32);
  p.stimme('glocke', klang: glockeRohr, pegel: -33, hall: 0.6, lage: -0.3)
    ..spiele('F4:4 |', takt: 1, v: 0.34)
    ..spiele('r:1 C4:3 |', takt: 24, v: 0.42);
  return p;
}

/// Verhör im Museum „Mit Zitrone. Allein.“ in g-Moll: ein schüchterner Walzer.
/// Die Klarinette fängt Sätze an und führt sie nicht zu Ende. Unter Druck gehen
/// immer mehr Uhren mit, und keine geht richtig.
Partitur verhoerMuseum() {
  final p = Partitur(tempo: 104, zaehler: 3, takte: 48, raum: Raum.saal, samen: 652, glanz: 1);
  const a = 'G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 | C2:1 r:2 | G2:1 r:2 | A2:1 r:2 | D2:1 F#2:1 A2:1 |';
  const b = 'Bb2:1 r:2 | F2:1 r:2 | Bb2:1 r:2 | D3:1 r:2 | Eb2:1 r:2 | C2:1 r:2 | A2:1 r:2 | D2:1 r:2 |';
  p.stimme('bass', klang: pizzicato, pegel: -22.5, hall: 0.2, locker: 0.008)
    ..spiele(a, v: 0.58)
    ..spiele(a, takt: 9, v: 0.6)
    ..spiele(b, takt: 17, v: 0.6)
    ..spiele(b, takt: 25, v: 0.62)
    ..spiele(a, takt: 33, v: 0.58)
    ..spiele('C2:1 r:2 | G2:1 r:2 | Eb2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | r:3 |', takt: 41, v: 0.56);
  const akkA = 'Bb3+D4 A3+D4+F#4 Bb3+D4+G4 A3+C4+F#4 G3+C4+Eb4 Bb3+D4 G3+C#4+Eb4 A3+C4+F#4';
  const akkB = 'Bb3+D4+F4 A3+Eb4+F4 Bb3+D4+F4 A3+C4+F#4 G3+Bb3+Eb4 G3+C4+Eb4 G3+C#4+Eb4 A3+C4+F#4';
  const walzer = ['1:.35@.4 2:.35@.32'];
  p.stimme('klavier', klang: filzklavier, pegel: -26, hall: 0.26, lage: -0.25, locker: 0.012)
    ..begleite(akkA, walzer)
    ..begleite(akkA, walzer, takt: 9)
    ..begleite(akkB, walzer, takt: 17)
    ..begleite(akkB, const ['0:2.6@.36'], takt: 25)
    ..begleite(akkA, walzer, takt: 33)
    ..begleite('G3+C4+Eb4 Bb3+D4 G3+C#4+Eb4 A3+C4+F#4 Bb3+D4 A3+C4+F#4 Bb3+D4', walzer, takt: 41);
  // Er setzt an, er bricht ab. Erst im dritten Teil kommt ein ganzer Satz heraus.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.36, lage: 0.12, locker: 0.02)
    ..spiele('D4:1 G4:1 A4:1 | Bb4:1 r:2 | r:3 | r:3 | C4:1 Eb4:1 G4:1 | F#4:1 r:2 | r:3 | r:3 |', v: 0.5)
    ..spiele('D4:1 G4:1 A4:1 | Bb4:1 A4:1 r:1 | r:3 | r:3 | Eb4:1 G4:1 C5:1 | Bb4:1 r:2 | r:3 | r:2 D4:1 |', takt: 9, v: 0.52)
    ..spiele(
        'F4:1.5 G4:.5 F4:1 | Eb4:2 C4:1 | D4:1 F4:1 Bb4:1 | A4:2 F#4:1 | G4:1.5 Bb4:.5 Eb5:1 | D5:1 C5:1 G4:1 | A4:1 G4:1 Eb4:1 | D4:2 r:1 | '
        'F4:1.5 G4:.5 F4:1 | A4:2 C5:1 | D5:1 Bb4:1 F4:1 | F#4:2 A4:1 | Bb4:1.5 G4:.5 Eb4:1 | C5:1 Bb4:1 G4:1 | Eb4:1 C#4:1 G4:1 | F#4:2 r:1 |',
        takt: 17,
        v: 0.54)
    ..spiele('D4:1 G4:1 A4:1 | Bb4:1 r:2 | r:3 | r:3 | C4:1 Eb4:1 G4:1 | F#4:1 r:2 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | D4:1 G4:1 Bb4:1 | A4:1.5 F#4:.5 D4:1 | G4:2 r:1 |', takt: 33, v: 0.46);
  // Zwei Tassen: Erst klingt eine, dann klingen beide.
  p.stimme('tassen', klang: glas, pegel: -30, hall: 0.4, lage: 0.4, locker: 0.02)
    ..spiele('r:3 | r:3 | r:1 G5:2 | r:3 | r:3 | r:3 | r:1 Eb5:2 | r:3 |', v: 0.4)
    ..spiele('r:3 | r:3 | r:1 G5:1 D6:1 | r:3 | r:3 | r:3 | r:1 Eb5:1 Bb5:1 | r:3 |', takt: 9, v: 0.42)
    ..spiele('r:3 | r:3 | r:1 G5:1 D6:1 | r:3 | r:3 | r:3 | r:1 G5:1 C#6:1 | r:3 |', takt: 33, v: 0.4)
    ..spiele('G5+D6:3 |', takt: 47, v: 0.36);
  p.stimme('celesta', klang: celesta, pegel: -28, hall: 0.44, lage: 0.3, locker: 0.012)
    ..spiele('r:3 | r:3 | D5:.5 Bb5:.5 A5:.5 G5:.5 F5:1 | r:3 | r:3 | r:3 | C#5:.5 G5:.5 F5:.5 Eb5:.5 D5:1 | r:3 |', takt: 17, v: 0.38)
    ..spiele('r:3 | r:3 | D5:.5 Bb5:.5 A5:.5 G5:.5 F5:1 | r:3 | r:3 | r:3 | C#5:.5 G5:.5 F5:.5 Eb5:.5 D5:1 | r:3 |', takt: 25, v: 0.38);
  p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.26, lage: 0.35, locker: 0).muster('6.4.4.', anzahl: 48);

  // --- Der Druck ---
  // Drei Uhren gegen den Takt: zwei, vier und fünf Schläge, wo drei hingehören.
  p.stimme('uhr2', klang: uhrtick, pegel: -31, hall: 0.26, lage: -0.4, locker: 0, stamm: 'spannung').muster('7..5..', anzahl: 48);
  p.stimme('uhr3', klang: uhrtick, pegel: -33, hall: 0.4, lage: 0.1, locker: 0, stamm: 'spannung').muster('5..4..3..4..', takt: 9, anzahl: 40);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.1, locker: 0, stamm: 'spannung').muster('8.7...', anzahl: 48, dauer: 0.6);
  p.stimme('streicher', klang: staccato, pegel: -26, hall: 0.24, lage: -0.2, locker: 0.006, stamm: 'spannung')
    ..zerlege('G3+Bb3+D4 F#3+A3+D4 G3+Bb3+D4 F#3+A3+C4 G3+C4+Eb4 G3+Bb3+D4 G3+C#4+Eb4 F#3+A3+C4', '012012', takt: 9, v: 0.44, halten: 0.3)
    ..zerlege('F3+Bb3+D4 F3+A3+Eb4 F3+Bb3+D4 F#3+A3+D4 G3+Bb3+Eb4 G3+C4+Eb4 G3+C#4+Eb4 F#3+A3+C4', '012012', takt: 17, v: 0.48, halten: 0.3)
    ..zerlege('F3+Bb3+D4 F3+A3+Eb4 F3+Bb3+D4 F#3+A3+D4 G3+Bb3+Eb4 G3+C4+Eb4 G3+C#4+Eb4 F#3+A3+C4', '012012', takt: 25, v: 0.52, halten: 0.3)
    ..zerlege('G3+Bb3+D4 F#3+A3+D4 G3+Bb3+D4 F#3+A3+C4 G3+C4+Eb4 G3+Bb3+D4 G3+C#4+Eb4 F#3+A3+C4', '012012', takt: 33, v: 0.48, halten: 0.3);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26.5, hall: 0.4, lage: 0.2, stamm: 'spannung')
    ..spiele('Bb4+D5:3 | A4+D5:3 | Bb4+D5:3 | A4+C5:3 | C5+Eb5:3 | Bb4+D5:3 | C#5+Eb5:3 | C5+F#5:3 |', v: 0.4)
    ..spiele('D5+F5:3 | Eb5+F5:3 | D5+F5:3 | D5+F#5:3 | Eb5+G5:3 | Eb5+G5:3 | C#5+G5:3 | C5+F#5:3 |', takt: 17, v: 0.46)
    ..spiele('D5+F5:3 | Eb5+F5:3 | D5+F5:3 | D5+F#5:3 | Eb5+G5:3 | Eb5+G5:3 | C#5+G5:3 | C5+F#5:3 |', takt: 25, v: 0.52)
    ..spiele('C5+Eb5:3 | Bb4+D5:3 | C#5+Eb5:3 | C5+F#5:3 | Bb4+D5:3 | A4+C5:3 | Bb4+D5:3 | r:3 |', takt: 41, v: 0.46);
  return p;
}
