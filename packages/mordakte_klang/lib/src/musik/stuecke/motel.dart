import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Blue Palm Motel, die Nacht im Hurrikan: drei Verhöre. Eine hat ein eigenes
// Lied und sagt es nicht, einer lächelt in alle Richtungen, und einer wollte
// die ganze Nacht nur gefragt werden.

/// Verhör „Bis zwei“ in d-Moll, Dreivierteltakt: Auf eins ein Ton, auf zwei ein
/// Akkord, auf drei nichts. Nie. Das Cello spielt Ruths Lied und lässt an
/// derselben Stelle dieselbe Lücke. Erst der Druck zählt weiter.
Partitur verhoerFrank() {
  final p = Partitur(tempo: 63, zaehler: 3, takte: 36, raum: Raum.zimmer, samen: 711, glanz: 1.6);
  const bassA = 'D2:1 r:2 | D2:1 r:2 | Bb1:1 r:2 | A1:1 r:2 | G1:1 r:2 | C2:1 r:2 | F1:1 r:2 | A1:1 r:2 |';
  const akkA = 'r:1 F3+A3+D4:1 r:1 | r:1 F3+A3+C4:1 r:1 | r:1 F3+A3+D4:1 r:1 | r:1 E3+G3+D4:1 r:1 | r:1 F3+Bb3+D4:1 r:1 | r:1 E3+Bb3+D4:1 r:1 | r:1 E3+A3+C4:1 r:1 | r:1 E3+G3+C#4:1 r:1 |';
  const bassB = 'F1:1 r:2 | D2:1 r:2 | G1:1 r:2 | C2:1 r:2 | F1:1 r:2 | Bb1:1 r:2 | G1:1 r:2 | A1:1 r:2 |';
  const akkB = 'r:1 F3+A3+C4:1 r:1 | r:1 F3+A3+C4:1 r:1 | r:1 F3+Bb3+D4:1 r:1 | r:1 E3+Bb3+D4:1 r:1 | r:1 F3+A3+C4:1 r:1 | r:1 F3+Bb3+D4:1 r:1 | r:1 F3+Bb3+D4:1 r:1 | r:1 E3+G3+C#4:1 r:1 |';
  p.stimme('klavier', klang: filzklavier, pegel: -21, hall: 0.24, lage: -0.08, locker: 0.012)
    ..spiele(bassA, v: 0.5)
    ..spiele(akkA, v: 0.36)
    ..spiele(bassA, takt: 9, v: 0.52)
    ..spiele(akkA, takt: 9, v: 0.38)
    ..spiele(bassB, takt: 17, v: 0.5)
    ..spiele(akkB, takt: 17, v: 0.36)
    ..spiele(bassA, takt: 25, v: 0.56)
    ..spiele(akkA, takt: 25, v: 0.42)
    // Er hört auf zu reden. Die eine Hand bleibt liegen.
    ..spiele('D2:1 r:2 | D2:1 r:2 | D2:1 r:2 | r:3 |', takt: 33, v: 0.44);
  // „Frag mich nicht, woher ich komme …“, und vor der Drei ist Schluss.
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.34, lage: 0.12, locker: 0.02)
    ..spiele('F3:1 A3:1 r:1 | C4:1 D4:1 r:1 | D4:1 C4:1 r:1 | A3:1 F3:1 r:1 | G3:1 Bb3:1 r:1 | D4:1 E4:1 r:1 | E4:1 D4:1 r:1 | Bb3:1.6 r:1.4 |', takt: 17, v: 0.54)
    ..spiele('D4:1.8 r:1.2 | C4:1.8 r:1.2 | Bb3:1.8 r:1.2 | A3:1 C#4:1 r:1 | D4:1 F4:1 r:1 | E4:1 G4:1 r:1 | F4:1 A4:1 r:1 | G4:1 E4:1 r:1 |', takt: 25, v: 0.6)
    ..spiele('F4:1 D4:1 r:1 | r:3 | r:3 | r:3 |', takt: 33, v: 0.4);
  p.stimme('horn', linie: LinienArt.klarinette, pegel: -25, hall: 0.36, lage: -0.3, locker: 0.02)
      .spiele('r:3 | A3:1 F3:1 r:1 | r:3 | G3:1 E3:1 r:1 | r:3 | Bb3:1 G3:1 r:1 | r:3 | C#4:1 A3:1 r:1 |', takt: 9, v: 0.42);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4)
    ..spiele('A3+D4:1.9 r:1.1 | A3+C4:1.9 r:1.1 | F3+D4:1.9 r:1.1 | G3+C#4:1.9 r:1.1 | G3+Bb3:1.9 r:1.1 | G3+Bb3:1.9 r:1.1 | A3+C4:1.9 r:1.1 | G3+C#4:1.9 r:1.1 |', takt: 9, v: 0.3)
    ..spiele('A3+F4:1.9 r:1.1 | A3+E4:1.9 r:1.1 | Bb3+D4:1.9 r:1.1 | A3+C#4:1.9 r:1.1 | Bb3+D4+G4:1.9 r:1.1 | Bb3+E4:1.9 r:1.1 | C4+F4+A4:1.9 r:1.1 | C#4+E4+G4:1.9 r:1.1 |', takt: 25, v: 0.42);
  // Der Ring klopft gegen die Tasse. Er merkt es und hält still.
  p.stimme('ring', klang: glas, pegel: -33, hall: 0.2, lage: 0.4, locker: 0.02)
    ..spiele('r:3 | r:3 | r:1.5 A5:.25 A5:.25 A5:.25 r:.75 | r:3 | r:3 | r:3 | r:3 | r:3 |', takt: 1, v: 0.3)
    ..spiele('r:3 | r:1.5 A5:.25 A5:.25 r:1 |', takt: 33, v: 0.24);

  // --- Der Druck ---
  // Jetzt zählt jemand weiter. Erst nur die Uhr am Armaturenbrett, dann alle.
  p.stimme('drei', klang: uhrtick, pegel: -26, hall: 0.12, lage: 0.35, locker: 0, stamm: 'spannung').muster('..7', anzahl: 36);
  p.stimme('herz', klang: herzschlag, pegel: -25, hall: 0.08, locker: 0, stamm: 'spannung')
    ..muster('86.', anzahl: 16, dauer: 0.5)
    ..muster('868', takt: 17, anzahl: 20, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.12, stamm: 'spannung', kette: [() => Filter.tief(420)])
    ..spiele('D2:3 | D2:3 | Bb1:3 | A1:3 | G1:3 | C2:3 | F1:3 | A1:3 |', takt: 9, v: 0.44)
    ..spiele('F1:3 | D2:3 | G1:3 | C2:3 | F1:3 | Bb1:3 | G1:3 | A1:3 |', takt: 17, v: 0.48)
    ..spiele('D2:3 | D2:3 | Bb1:3 | A1:3 | G1:3 | C2:3 | F1:3 | A1:3 | D2:3 | D2:3 | D2:3 | A1:2 r:1 |', takt: 25, v: 0.56);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.36, lage: -0.2, stamm: 'spannung')
    ..spiele('r:2 F4+A4:1 | r:2 F4+C5:1 | r:2 Bb4+D5:1 | r:2 Bb4+E5:1 | r:2 A4+C5:1 | r:2 Bb4+D5:1 | r:2 Bb4+D5:1 | r:2 A4+C#5:1 |', takt: 17, v: 0.4)
    ..spiele('A4+D5:3 | A4+C5:3 | F4+D5:3 | G4+C#5:3 | Bb4+D5:3 | Bb4+E5:3 | C5+F5:3 | C#5+G5:3 | D5+F5:2 r:1 |', takt: 25, v: 0.5);
  // Und auf der Drei ein einziger Schlag, sehr leise. Es ist zu spät.
  p.stimme('schlag', klang: pauke, pegel: -28, hall: 0.3, locker: 0, stamm: 'spannung')
      .spiele('r:2 D2:1 | r:2 D2:1 | r:2 D2:1 | r:2 A1:1 | r:2 D2:1 | r:2 C2:1 | r:2 F2:1 | r:2 A1:1 |', takt: 25, v: 0.5);
  return p;
}

/// Verhör „Lied Nummer elf“ in C-Dur: Vivs eigene Melodie, die sie niemandem
/// gezeigt hat. Der höchste Ton fehlt, da klopft nur Holz. In der Mitte singt
/// eine Trompete, was sie denkt, und beim letzten Mal ist der Ton da.
Partitur verhoerViv() {
  final p = Partitur(tempo: 88, zaehler: 4, takte: 36, swing: 0.58, raum: Raum.saal, samen: 712, glanz: 1.4);
  // Neun Töne, der vierte ist stumm.
  const stumm = 'C5:1 E5:1 G5:1 r:1 | r:1 G5:1 E5:1 D5:1 | C5:2 r:2 | r:4 |';
  const antwort = 'B4:1 D5:1 F5:1 r:1 | r:1 F5:1 D5:1 C5:1 | B4:2 G4:1 A4:1 | B4:1 r:3 |';
  const ganz = 'C5:1 E5:1 G5:1 A5:1 | A5:1 G5:1 E5:1 D5:1 | C5:2 r:1 E5:1 | D5:1 C5:.5 A4:.5 B4:1 G4:1 |';
  const schluss = 'C5:1 E5:1 G5:1 A5:1 | C6:1.5 B5:.5 A5:1 G5:1 | A5:1 G5:1 E5:1 D5:1 | C5:3 r:1 |';
  const akkA = 'E3+G3+B3 A2+E3+G3+C4 D3+F3+A3+C4 G2+F3+B3+D4 D3+F3+A3+C4 G2+F3+B3+D4 E3+G3+B3+D4 A2+G3+C#4+E4';
  const akkM = 'F3+A3+C4+E4 F3+Ab3+C4+D4 E3+G3+B3+D4 A2+G3+C#4+E4 D3+F3+A3+C4 G2+F3+A3+C4 E3+G3+B3+D4 G2+F3+B3+D4';
  p.stimme('klavier', klang: barklavier, pegel: -21, hall: 0.24, lage: -0.15, locker: 0.014)
    ..spiele('$stumm $antwort', v: 0.5)
    ..begleite(akkA, const ['0:1.8@.4 2:1.6@.34'], v: 0.34)
    ..spiele('$stumm $antwort', takt: 9, v: 0.54)
    ..begleite(akkA, const ['0:1@.4 1.5:.5@.3 2.5:1.2@.36'], takt: 9, v: 0.36)
    ..begleite(akkM, const ['0:1.4@.38 1.5:.5@.3 3:.9@.3'], takt: 17, v: 0.36)
    ..spiele('$ganz $schluss', takt: 25, v: 0.6)
    ..begleite('C3+G3+B3+E4 A2+E3+G3+C4 F3+A3+C4+E4 G2+F3+B3+D4 C3+G3+B3+E4 F3+A3+C4+E4 D3+F3+A3+C4/G2+F3+B3+D4 C3+G3+A3+E4', const ['0:1.4@.4 1.5:.5@.3 2.5:1.4@.36'], takt: 25, v: 0.4)
    // Sie nimmt die Hände vom Deckel, und dann legt sie sie wieder hin.
    ..spiele('C5:1 E5:1 G5:2 | r:4 | C3+G3+D4:3@.3 r:1 | r:4 |', takt: 33, v: 0.36);
  // Der Dominostein.
  p.stimme('stein', klang: randschlag, pegel: -29, hall: 0.12, lage: -0.1, locker: 0.012, kette: [() => Filter.tief(1300)])
    ..muster('......6.........................', takteJeMuster: 4, anzahl: 4)
    ..muster('......6.........................', takt: 9, takteJeMuster: 4, anzahl: 4)
    ..muster('......5.', takt: 34);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.12, locker: 0.01)
    ..spiele('C2:3 G2:1 | A1:3 E2:1 | D2:3 A1:1 | G1:3 D2:1 | D2:3 A1:1 | G1:3 B1:1 | E2:3 B1:1 | A1:3 C#2:1 |', takt: 9, v: 0.52)
    ..spiele('F2:2 C2:2 | F2:2 Ab1:2 | E2:2 B1:2 | A1:2 E2:2 | D2:2 A1:2 | G1:2 D2:2 | E2:2 B1:2 | G1:2 B1:2 |', takt: 17, v: 0.52)
    ..spiele('C2:2 G2:1 B2:1 | A2:2 E2:2 | F2:2 C2:2 | G2:2 G1:1 B1:1 | C2:2 E2:2 | F2:2 A1:2 | D2:2 G1:2 | C2:3 r:1 |', takt: 25, v: 0.58);
  p.stimme('besen', klang: besenKreis, pegel: -31, hall: 0.12, lage: 0.2, locker: 0.006)
    ..muster('5...4...', takt: 9, anzahl: 8, dauer: 1.6)
    ..muster('5.4.5.4.', takt: 17, anzahl: 16, dauer: 0.8);
  p.stimme('tipp', klang: besenTipp, pegel: -31, hall: 0.12, lage: 0.2, locker: 0.006).muster('..5...5.', takt: 17, anzahl: 16);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -23.5, hall: 0.36, lage: 0.22, locker: 0.018, kette: [() => Filter.tief(2900)])
      .spiele('A4:1.5 G4:.5 A4:1 C5:1 | D5:2 C5:1 Ab4:1 | B4:2 D5:1 B4:1 | A4:1 C#5:1 E5:2 | F5:1.5 E5:.5 D5:1 C5:1 | A4:2 C5:1 D5:1 | E5:3 D5:1 | B4:3 r:1 |', takt: 17, v: 0.5);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26.5, hall: 0.38, lage: 0.1)
    ..begleite(akkM, const ['0:3.9@.32'], takt: 17, v: 0.32)
    ..begleite('G3+B3+E4 G3+C4+E4 A3+C4+E4 F3+B3+D4 G3+B3+E4 A3+C4+E4 F3+A3+C4/F3+B3+D4 G3+A3+E4', const ['0:3.9@.4'], takt: 25, v: 0.4);
  p.stimme('geige', linie: LinienArt.geige, pegel: -26, hall: 0.42, lage: -0.3, locker: 0.02)
      .spiele('r:4 | r:2 C6:2 | A5:3 G5:1 | F5:2 D5:2 | E5:4 | A5:2 C6:2 | F5:2 F5:2 | E5:3 r:1 |', takt: 25, v: 0.38);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.....', anzahl: 36, dauer: 0.55);
  p.stimme('nagel', klang: uhrtick, pegel: -31, hall: 0.14, lage: 0.4, locker: 0, stamm: 'spannung').muster('5.6.5.6.', anzahl: 34);
  p.stimme('netz', klang: bassStreicher, pegel: -27, hall: 0.12, stamm: 'spannung', kette: [() => Filter.tief(420)])
    ..spiele('C2:4 | A1:4 | D2:4 | G1:4 | D2:4 | G1:4 | E2:4 | A1:4 |', takt: 1, v: 0.4)
    ..spiele('C2:4 | A1:4 | D2:4 | G1:4 | D2:4 | G1:4 | E2:4 | A1:4 |', takt: 9, v: 0.44)
    ..spiele('F1:4 | F1:4 | E1:4 | A1:4 | D2:4 | G1:4 | E1:4 | G1:4 |', takt: 17, v: 0.46)
    ..spiele('C2:4 | A1:4 | F1:4 | G1:4 | C2:4 | F1:4 | G1:4 | C2:4 | A1:4 | A1:4 | G1:4 | G1:3 r:1 |', takt: 25, v: 0.44);
  p.stimme('zitter', klang: zitterstreicher, pegel: -26, hall: 0.36, lage: 0.2, stamm: 'spannung')
    ..spiele('r:3 A4+C5:1 | A4+C5:4 | r:4 | r:2 F4+B4:2 | r:3 A4+D5:1 | A4+D5:4 | G4+B4:4 | G4+C#5:4 |', takt: 9, v: 0.36)
    ..spiele('A4+E5:4 | Ab4+D5:4 | G4+D5:4 | G4+C#5:4 | A4+C5:4 | A4+D5:4 | G4+E5:4 | F4+B4:4 |', takt: 17, v: 0.42)
    ..spiele('G4+B4:4 | G4+C5:4 | A4+E5:4 | F4+D5:4 | G4+E5:4 | A4+C5:4 | F4+B4:4 | G4+C5:3 r:1 |', takt: 25, v: 0.36);
  return p;
}

/// Verhör „Einmal zur Sicherheit“ in G-Dur: Fahrstuhlmusik, die lächelt, bis ihr
/// die Backen wehtun. Jede Zeile sagt sie zweimal, beim zweiten Mal einen halben
/// Ton zu hoch. In der Mitte hört sie auf: Da ist es kurz nur ein müder Mann mit
/// einer Spieluhr. Dann lächelt sie weiter.
Partitur verhoerDale() {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 48, raum: Raum.zimmer, samen: 713, glanz: 0.8);
  const satz = 'D5:.5 B4:.5 r:.5 D5:.5 G5:1 F#5:.5 E5:.5 | D5:1.5 B4:.5 A4:1 r:1 | C5:.5 A4:.5 r:.5 C5:.5 E5:1 D5:.5 C5:.5 | B4:1.5 G4:.5 F#4:1 r:1 |';
  const akkA = 'G3+B3+D4+F#4 E3+G3+B3+D4 A3+C4+E4+G4 D3+C4+E4+F#4';
  const akkM = 'E3+G3+B3 C3+G3+B3+E4 A2+E3+G3+C4 D3+F#3+A3+C4 E3+G3+B3 C3+G3+B3+E4 A2+E3+G3+C4 D3+G3+A3+C4/D3+F#3+A3+C4';
  final vib = p.stimme('vibraphon', klang: vibraphon, pegel: -21.5, hall: 0.24, lage: 0.18, locker: 0.004);
  final git = p.stimme('gitarre', klang: schlaggitarre, pegel: -25, hall: 0.16, lage: -0.25, locker: 0.006);
  final bass = p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.1, locker: 0.004);
  final floete = p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.3, lage: -0.1, locker: 0.008);
  const bassA = 'G2:1.5 D2:.5 D2:1.5 G2:.5 | E2:1.5 B1:.5 B1:1.5 E2:.5 | A2:1.5 E2:.5 E2:1.5 A2:.5 | D2:1.5 A2:.5 A1:1.5 D2:.5 |';
  for (final (takt, um) in const [(1, 0), (5, 1), (9, 0), (13, 1), (33, 0), (37, 1), (41, 0)]) {
    vib.spiele(satz, takt: takt, um: um, v: takt < 9 ? 0.52 : 0.58);
    git.begleite(akkA, const ['0:.3@.44 1.5:.3@.36 2:.3@.3 3.5:.3@.4', '1:.3@.4 2.5:.3@.4'], takt: takt, um: um, v: 0.42);
    bass.spiele(bassA, takt: takt, um: um, v: 0.54);
  }
  for (final (takt, um) in const [(9, 0), (13, 1), (33, 0), (37, 1)]) {
    floete.spiele('B4:2 D5:1 B4:1 | G4:3 r:1 | A4:2 C5:1 A4:1 | F#4:3 r:1 |', takt: takt, um: um, v: 0.44);
  }
  const besen = '5.35.35.';
  p.stimme('besen', klang: besenTipp, pegel: -30, hall: 0.1, lage: 0.3, locker: 0.004)
    ..muster(besen, anzahl: 16)
    ..muster(besen, takt: 33, anzahl: 12);
  p.stimme('rand', klang: randschlag, pegel: -31, hall: 0.12, lage: 0.1, locker: 0.004)
    ..muster('6..6..6...6..6..', takteJeMuster: 2, anzahl: 8)
    ..muster('6..6..6...6..6..', takt: 33, takteJeMuster: 2, anzahl: 6);
  // Darunter ist ein ganz anderes Gesicht. Es ist müde und viel netter.
  p.stimme('epiano', klang: epiano, pegel: -22, hall: 0.3, lage: -0.12, locker: 0.016)
    ..begleite('$akkM $akkM', const ['0:3.7@.42'], takt: 17, v: 0.4)
    ..spiele('B4:2 G4:2 | E4:3 r:1 | C5:2 B4:1 A4:1 | F#4:3 r:1 | B4:2 G4:2 | E5:3 D5:1 | C5:2 B4:1 A4:1 | A4:2 F#4:1 r:1 |', takt: 17, v: 0.46);
  bass.spiele('E2:4 | C2:4 | A1:4 | D2:4 | E2:4 | C2:4 | A1:4 | D2:4 | E2:4 | C2:4 | A1:4 | D2:4 | E2:4 | C2:4 | A1:4 | D2:3 r:1 |', takt: 17, v: 0.42);
  // Der Geburtstag, für den er noch keinen Satz hat.
  p.stimme('spieluhr', klang: spieluhr, pegel: -25, hall: 0.4, lage: 0.35, locker: 0.006)
      .spiele('B5:1 B5:1 C6:1 B5:1 | G5:2 E5:2 | A5:1 A5:1 B5:1 A5:1 | F#5:3 r:1 | B5:1 B5:1 C6:1 E6:1 | D6:2 C6:2 | A5:1 B5:1 C6:1 A5:1 | G5:2 F#5:1 r:1 |', takt: 25, v: 0.4);
  p.stimme('cello', linie: LinienArt.cello, pegel: -24.5, hall: 0.36, lage: 0.05, locker: 0.02)
      .spiele('E3:4 | G3:3 E3:1 | C4:4 | A3:3 r:1 | B3:4 | G3:2 A3:2 | C4:3 A3:1 | A3:3 r:1 |', takt: 25, v: 0.42);
  // Und wieder lächeln. Am Ende reicht es ihm nicht mehr für den letzten Takt.
  vib.spiele('D5:.5 B4:.5 r:.5 D5:.5 G5:1 F#5:.5 E5:.5 | D5:1.5 B4:.5 A4:1 r:1 | C5:.5 A4:.5 r:.5 C5:.5 E5:1 r:1 | r:4 |', takt: 45, um: 1, v: 0.5);
  git.begleite('G3+B3+D4+F#4 E3+G3+B3+D4 A3+C4+E4+G4', const ['0:.3@.4 1.5:.3@.34 2:.3@.3 3.5:.3@.36'], takt: 45, um: 1, v: 0.36);
  bass.spiele('G2:1.5 D2:.5 D2:1.5 G2:.5 | E2:1.5 B1:.5 B1:1.5 E2:.5 | A2:1.5 E2:.5 r:2 | r:4 |', takt: 45, um: 1, v: 0.46);

  // --- Der Druck ---
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung')
    ..muster('8...7...', anzahl: 16, dauer: 0.5)
    ..muster('8...7...', takt: 17, anzahl: 16, dauer: 0.5)
    ..muster('8.7.8.7.', takt: 33, anzahl: 15, dauer: 0.4);
  // Ein Rechner mit Papierrolle, der dieselbe Zahl immer wieder ausrechnet.
  p.stimme('rechner', klang: schreibtaste, pegel: -29, hall: 0.12, lage: 0.45, locker: 0.004, stamm: 'spannung')
    ..muster('5.55.5..5.5.7...', anzahl: 16)
    ..muster('......5.....7...', takt: 17, anzahl: 16)
    ..muster('5.5555.55.5.75.7', takt: 33, anzahl: 15);
  p.stimme('netz', klang: bassStreicher, pegel: -26.5, hall: 0.12, stamm: 'spannung', kette: [() => Filter.tief(420)])
    ..spiele('G1:4 | E2:4 | A1:4 | D2:4 | Ab1:4 | F2:4 | Bb1:4 | Eb2:4 | G1:4 | E2:4 | A1:4 | D2:4 | Ab1:4 | F2:4 | Bb1:4 | Eb2:4 |', v: 0.44)
    ..spiele('E2:4 | C2:4 | A1:4 | D2:4 | E2:4 | C2:4 | A1:4 | D2:4 | E2:4 | C2:4 | A1:4 | D2:4 | E2:4 | C2:4 | A1:4 | D2:4 |', takt: 17, v: 0.42)
    ..spiele('G1:4 | E2:4 | A1:4 | D2:4 | Ab1:4 | F2:4 | Bb1:4 | Eb2:4 | G1:4 | E2:4 | A1:4 | D2:4 | Ab1:4 | F2:4 | Bb1:4 | Bb1:3 r:1 |', takt: 33, v: 0.5);
  // Das Telefon, das nicht klingelt.
  p.stimme('zitter', klang: zitterstreicher, pegel: -27, hall: 0.32, lage: -0.3, stamm: 'spannung')
    ..spiele('r:4 | r:4 | r:4 | F#4+C5:4 | r:4 | r:4 | r:4 | G4+Db5:4 |', takt: 9, v: 0.36)
    ..spiele('F#4+B4:4 | G4+B4:4 | E4+A4:4 | F#4+C5:4 | G4+Db5:4 | Ab4+C5:4 | F4+Bb4:4 | G4+Db5:4 | F#4+D5:4 | G4+B4:4 | G4+C5:4 | F#4+C5:4 | G4+Db5:4 | Ab4+C5:4 | Ab4+Db5:4 | Ab4+Db5:3 r:1 |', takt: 33, v: 0.42);
  return p;
}
