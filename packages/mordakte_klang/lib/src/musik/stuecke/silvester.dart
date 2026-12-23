import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Musik für das Finale der großen Geschichte: eine Silvesternacht im alten
// Fernsehhaus. Alle acht Welten kommen noch einmal vorbei, und zum ersten Mal
// fehlt nichts mehr.

/// „Live auf der Tannenhöhe“: Acht Gäste, acht Instrumente. Jedes spielt die
/// Erkennungsmelodie des Nachtradios auf seine Art und lässt den Ton seiner
/// eigenen Akte weg. In Takt 37 reicht jeder genau diesen Ton nach, einer nach
/// dem anderen, und dann spielt das Orchester sie zum ersten Mal ganz. In der
/// Spannungsspur läuft der Zeiger auf Mitternacht zu.
Partitur live() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 48, raum: Raum.saal, samen: 701, glanz: 1);
  const o = 'D3+A3+D4+F4 C#3+A3+E4+G4 C3+A3+C4+F4 B2+G#3+D4+F4', e = 'Bb2+F3+Bb3+D4 G2+D3+Bb3+D4 A2+E3+G3+C#4 A2+E3+G3+C#4';

  // Das Studio wartet: Bass, Uhr und eine Fläche, die nicht weiß, wohin.
  final bass = p.stimme('bass', klang: kontrabass, pegel: -23.5, hall: 0.06, locker: 0.008)..spiele('D2:3 A1:1 | C#2:3 A1:1 | C2:3 A1:1 | A1:2 C#2:2 |', v: 0.6);
  for (var t = 5; t < 37; t += 8) {
    bass.spiele('D2:2 A1:2 | C#2:2 A1:2 | C2:2 F1:2 | B1:2 G#1:2 | Bb1:2 F1:2 | G1:2 D2:2 | A1:2 E2:2 | A1:2 C#2:2 |', takt: t, v: 0.6 + t / 400);
  }
  bass
    ..spiele('D2:2 A1:2 | F1:2 G1:2 | A1:2 D2:2 | D2:4 |', takt: 37, v: 0.6)
    ..spiele('D2:1 D2:1 A1:1 A1:1 | F1:1 F1:1 G1:1 G1:1 | A1:1 A1:1 D2:1 D2:1 | D2:1 A1:1 D2:2 |', takt: 41, v: 0.8)
    ..spiele('D2:4 | Bb1:4 | G1:4 | A1:4 |', takt: 45, v: 0.52);
  p.stimme('flaeche', klang: gedaempfteStreicher, pegel: -28, hall: 0.42)
    ..spiele('D3+A3+F4:4 | C#3+A3+E4:4 | C3+A3+F4:4 | A2+G3+C#4:4 |', v: 0.42)
    ..spiele('D3+F3+A3:4 | Bb2+D3+F3:4 | G2+D3+Bb3:4 | A2+E3+C#4:4 |', takt: 45, v: 0.46);
  p.stimme('uhr', klang: uhrtick, pegel: -35, hall: 0.2, lage: 0.35, locker: 0)
    ..muster('5.3.4.3.', anzahl: 40)
    ..muster('5.3.4.3.', takt: 45, anzahl: 4);

  // 1. Schlosskeller: auf Zehenspitzen, ohne den ersten Ton.
  p.stimme('zupf', klang: pizzicato, pegel: -25.5, hall: 0.2, lage: -0.2, locker: 0.006).zerlege(o, '.1.2.1.3', takt: 5, v: 0.46);
  final celesta_ = p.stimme('celesta', klang: celesta, pegel: -23.5, hall: 0.4, lage: 0.3, locker: 0.008)
    ..spiele('r:.5 F5:.5 C#6:1 A5:2 | r:1 E5:.5 G5:.5 C#6:1 A5:1 | r:.5 F5:.5 C6:1 A5:2 | B5:1 G#5:1 F5:1 r:1 |', takt: 5, v: 0.52);
  // 2. Gewölbe: Cembalo und Altflöte, ohne F.
  p.stimme('cembalo', klang: cembalo, pegel: -28, hall: 0.24, lage: -0.3, locker: 0.005).zerlege(e, '01231321', takt: 9, v: 0.42);
  final floete = p.stimme('floete', linie: LinienArt.altflote, pegel: -23, hall: 0.4, lage: 0.2, locker: 0.014)
    ..spiele('D5:1.5 r:.5 D5:2 | Bb4:1 D5:1 G5:2 | C#5:1 E5:1 A5:2 | G5:1 E5:1 C#5:2 |', takt: 9, v: 0.54);
  // 3. Ravensmoor: Filzklavier und Cello, ohne Cis.
  p.stimme('filz', klang: filzklavier, pegel: -26, hall: 0.3, lage: -0.15, locker: 0.012).zerlege(o, '0.2.3.2.', takt: 13, v: 0.46);
  final cello = p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.36, lage: 0.1, locker: 0.018)
    ..spiele('D4:1 F4:1 r:1 A4:1 | G4:2 E4:2 | F4:1 A4:1 C5:2 | B4:2 G#4:1 r:1 |', takt: 13, v: 0.58);
  // 4. Das rote Siegel: Oud und Rahmentrommel, ohne A.
  final oud_ = p.stimme('oud', klang: oud, pegel: -22, hall: 0.2, lage: -0.2, locker: 0.008)
    ..spiele('D4:.5 F4:.5 Bb4:1 F4:.5 D4:.5 r:1 | G4:.5 Bb4:.5 D5:1 Bb4:.5 G4:1.5 | C#5:.5 D5:.5 E5:1 C#5:.5 Bb4:.5 r:1 | G4:.5 Bb4:.5 C#5:1 r:.5 E4:.5 G4:1 |', takt: 17, v: 0.62);
  p.stimme('dum', klang: trommelDum, pegel: -26, hall: 0.2, locker: 0.004).muster('7..5....', takt: 17, anzahl: 4);
  p.stimme('tek', klang: trommelTek, pegel: -30, hall: 0.2, lage: 0.15, locker: 0.004).muster('..4..54.', takt: 17, anzahl: 4);
  // 5. Nachtexpress: Schlaggitarre und Klarinette, ohne B.
  p.stimme('gitarre', klang: schlaggitarre, pegel: -26, hall: 0.1, lage: -0.3, locker: 0.006).begleite(o, const ['0:.4@.34 1:.25@.58 2:.4@.34 3:.25@.58'], takt: 21);
  final klar = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.25, lage: 0.2, locker: 0.012)
    ..spiele('r:1 G4:.5 E4:.5 D4:2 | r:1 G4:.5 E4:.5 C#5:2 | r:1 A4:.5 F4:.5 C5:2 | B4:.5 D5:.5 F5:1 D5:1 r:1 |', takt: 21, v: 0.58);
  // 6. Sendeschluss: Vibraphon und gestopfte Trompete, ohne G.
  p.stimme('vibraphon', klang: vibraphon, pegel: -25.5, hall: 0.32, lage: -0.25, locker: 0.01, nach: (b) => b.tremolo(4.8, 0.35)).begleite(e, const ['.5:1.3@.42 2.5:1.3@.38'], takt: 25);
  final trompete = p.stimme('trompete', linie: LinienArt.trompete, pegel: -23, hall: 0.36, lage: 0.15, locker: 0.014, kette: [() => Filter.hoch(300), () => Filter.hochRegal(5000, -5)])
    ..spiele('Bb4:1 r:1 F4:.5 D4:1.5 | Bb4:1 r:1 D5:.5 Bb4:1.5 | E4:.5 A4:.5 C#5:1 E5:2 | r:1 C#5:1 A4:2 |', takt: 25, v: 0.54);
  // 7. Blue Palm: Neonpuls und die Gitarre mit Tremolo, ohne E.
  p.stimme('synth', klang: synthbass, pegel: -27, hall: 0.05, locker: 0.002).zerlege('D2+D3 C#2+C#3 C2+C3 B1+B2', '00100010', takt: 29, v: 0.5, halten: 0.7);
  p.stimme('neon', klang: flaeche, pegel: -29, hall: 0.35, nach: (b) => b.chor(mix: 0.4)).spiele('D3+A3+F4:4 | C#3+A3+G4:4 | C3+A3+F4:4 | B2+G#3+F4:4 |', takt: 29, v: 0.44);
  final twang = p.stimme('twang', klang: twanggitarre, pegel: -22, hall: 0.34, lage: 0.25, locker: 0.01)
    ..spiele('F4:1 r:1 A4:.5 D4:1.5 | A3:1 C#4:1 r:1 G4:1 | F4:1 C4:1 A3:2 | B3:1 D4:1 F4:2 |', takt: 29, v: 0.6);
  // 8. Abendfrieden: Akkordeon und Geige, ohne den letzten Ton.
  p.stimme('balg', klang: akkordeon, pegel: -27.5, hall: 0.2, lage: -0.2, locker: 0.008).begleite(e, const ['0:.8@.46 1:.4@.38 2:.8@.42 3:.4@.38'], takt: 33);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23, hall: 0.36, lage: 0.2, locker: 0.018).spiele('Bb4:1 F4:1 r:1 Bb4:1 | G4:1 Bb4:1 r:1 G4:1 | A4:1 C#5:1 E5:1 G5:1 | E5:1 C#5:1 A4:2 |', takt: 33, v: 0.56);
  final balgsolo = p.stimme('solo', klang: akkordeon, pegel: -23, hall: 0.3, lage: 0.1, locker: 0.004);

  // Jetzt reicht jeder seinen Ton nach: D F Cis A B G E D.
  celesta_.spiele('D5+D6:2 r:2 | r:4 | r:4 | r:4 |', takt: 37, v: 0.66);
  floete.spiele('r:1 F5:1.5 r:1.5 | r:4 | r:4 | r:4 |', takt: 37, v: 0.62);
  cello.spiele('r:2 C#4:2 | r:4 | r:4 | r:4 |', takt: 37, v: 0.7);
  oud_.spiele('r:4 | A4:.5 A4:.5@.5 A4:1 r:2 | r:4 | r:4 |', takt: 37, v: 0.74);
  klar.spiele('r:4 | r:2 Bb4:1 r:1 | r:4 | r:4 |', takt: 37, v: 0.68);
  trompete.spiele('r:4 | r:3 G4:1 | r:4 | r:4 |', takt: 37, v: 0.64);
  twang.spiele('r:4 | r:4 | E4:2 r:2 | r:4 |', takt: 37, v: 0.74);
  balgsolo.spiele('r:4 | r:4 | r:2 D4+F4+D5:2 | D4+F4+D5:3@.5 r:1 |', takt: 37, v: 0.62);
  p.stimme('teppich', klang: streicher, pegel: -28, hall: 0.42)
      .spiele('D3+A3:2 A2+E3+G3:2 | F2+C3+A3:2 G2+D3+Bb3:2 | A2+E3+G3:2 D3+A3:2 | D3+A3:3 A2+E3+G3:1 |', takt: 37, v: 0.44);
  p.stimme('anlauf', klang: beckenwirbel, pegel: -32, hall: 0.4, lage: 0.2).spiele('r:1 A4:3 |', takt: 40, v: 0.75);

  // Und zum ersten Mal ist sie ganz, am Ende in Dur.
  p.stimme('geigen', klang: streicher, pegel: -20.5, hall: 0.4, lage: -0.12)
      .spiele('D5+D4:1 F5+F4:1 C#6+C#5:2 | A5+A4:2 Bb5+Bb4:1 G5+G4:1 | E5+E4:2 D5+D4:2 | D5+F#4+A4:4 |', takt: 41, v: 0.74, laenge: 1.03);
  p.stimme('blech', klang: blech, pegel: -25.5, hall: 0.36, lage: 0.25, kette: [() => Filter.tief(2600)])
      .spiele('D3+A3+F4:2 A2+E3+G3:2 | F2+C3+A3:2 G2+D3+Bb3:2 | A2+G3+C#4:2 D3+A3+F#4:2 | D3+A3+F#4:4 |', takt: 41, v: 0.6);
  p.stimme('chor', klang: chorAh, pegel: -28, hall: 0.5).spiele('A3+D4:2 A3+C#4:2 | A3+C4:2 Bb3+D4:2 | A3+C#4:2 A3+D4:2 | F#3+A3+D4:4 |', takt: 41, v: 0.5);
  p.stimme('glas', klang: glas, pegel: -27, hall: 0.45, lage: 0.35).spiele('D6:1 F6:1 C#7:2 | A6:2 Bb6:1 G6:1 | E6:2 D6:2 | F#6:1 A6:1 D7:2 |', takt: 41, v: 0.5);
  p.stimme('pauke', klang: pauke, pegel: -26, hall: 0.3, lage: 0.1).spiele('D2:2 A1:2 | D2:2 G2:2 | A1:2 D2:2 | D2:.5 D2:.5 D2:3 |', takt: 41, v: 0.74);
  p.stimme('rohr', klang: glockeRohr, pegel: -29, hall: 0.5, lage: -0.3).spiele('D4:2 r:2 | r:4 | r:2 D4:2 | r:4 |', takt: 41, v: 0.6);

  // --- Der Zeiger läuft auf Mitternacht zu ---
  p.stimme('herz', klang: herzschlag, pegel: -25.5, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7.', anzahl: 48, dauer: 0.7);
  p.stimme('zeiger', klang: uhrtick, pegel: -29, hall: 0.25, lage: -0.3, locker: 0, stamm: 'spannung')
    ..muster('6.4.6.4.', takt: 5, anzahl: 16)
    ..muster('64546454', takt: 21, anzahl: 16)
    ..muster('6.4.6.4.', takt: 45, anzahl: 4);
  const zO = 'D4+F4:4 | C#4+G4:4 | C4+F4:4 | D4+G#4:4 | ', zE = 'D4+F4:4 | D4+G4:4 | C#4+G4:4 | E4+C#5:4 | ';
  final zitter = p.stimme('zitter', klang: zitterstreicher, pegel: -25, hall: 0.36, lage: -0.15, stamm: 'spannung')..spiele('D4+F4:4 | C#4+G4:4 | C4+F4:4 | C#4+G4:4 |', v: 0.4);
  for (var t = 5; t < 37; t += 8) {
    zitter.spiele('$zO$zE', takt: t, v: 0.42 + t / 180);
  }
  zitter
    ..spiele('D4+F4:2 C#4+G4:2 | C4+A4:2 D4+Bb4:2 | C#4+G4:2 D4+F4:2 | D4+F4:3 C#4+G4:1 |', takt: 37, v: 0.6)
    ..spiele('F4+D5:2 G4+C#5:2 | F4+C5:2 G4+D5:2 | G4+C#5:2 F#4+D5:2 | F#4+D5:4 |', takt: 41, v: 0.66)
    ..spiele('D4+F4:4 | D4+F4:4 | D4+G4:4 | C#4+G4:4 |', takt: 45, v: 0.46);
  final st = p.stimme('stoesse', klang: staccato, pegel: -25.5, hall: 0.22, lage: 0.1, stamm: 'spannung');
  for (final (t, akk) in const [(21, o), (25, e), (29, o), (33, e)]) {
    st.zerlege(akk, t < 29 ? '0.00.00.' : '00100101', takt: t, v: 0.42 + t / 400, halten: 0.5);
  }
  p.stimme('trommel', klang: grossetrommel, pegel: -28, hall: 0.12, stamm: 'spannung')
    ..muster('6...5...', takt: 21, anzahl: 16)
    ..muster('7.5.6.5.', takt: 41, anzahl: 4);
  p.stimme('glocken', klang: glockeRohr, pegel: -30, hall: 0.5, lage: 0.3, stamm: 'spannung').spiele('D4:4 | r:4 | D4:4 | r:4 | D4:4 | r:4 | D4:2 D4:2 | A3:2 A3:2 |', takt: 29, v: 0.6);
  return p;
}

/// „Ohne Schnitt“: der Walzer des Kontors, aber keiner schneidet mehr. Wo sonst
/// ein Takt fehlte, geht die Melodie jetzt weiter. Aus Spieluhr und Theremin
/// werden Geige und Cello, und am Ende steht Dur. Für das Gespräch, in dem
/// jemand auf Sendung bleiben muss.
Partitur ohneSchnitt() {
  final p = Partitur(tempo: 122, zaehler: 3, takte: 56, raum: Raum.saal, samen: 711, glanz: 0.5);
  const akkA = 'D3+A3+F4 D3+A3+F4 C#3+A3+E4 C#3+G3+E4 C3+A3+F4 B2+G#3+F4 Bb2+G3+E4 A2+G3+C#4';
  const akkB = 'G2+Bb3+D4 G2+Bb3+D4 D3+A3+F4 D3+A3+F4 E3+G#3+D4 E3+G#3+B3 A2+G3+C#4 A2+G3+C#4';
  const akkC = 'Bb2+F3+D4 Bb2+F3+D4 F2+C4+A3 F2+C4+A3 Eb3+G3+Bb3 E3+Bb3+C#4 A2+E3+C#4 A2+E3+C#4';
  const dur = 'D3+A3+F#4 D3+A3+F#4 G2+B3+D4 A2+C#4+E4 E3+G3+B3 A2+G3+C#4 D3+A3+F#4 D3+A3+F#4';
  p.stimme('cembalo', klang: cembalo, pegel: -26.5, hall: 0.22, lage: -0.3, locker: 0.004)
    ..zerlege(akkA, '012', v: 0.5)
    ..zerlege(akkA, '012', takt: 9, v: 0.5)
    ..zerlege(akkB, '012', takt: 17, v: 0.5)
    ..zerlege(akkC, '012121', takt: 25, v: 0.48)
    ..zerlege(akkA, '012121', takt: 33, v: 0.52)
    ..zerlege(akkB, '012121', takt: 41, v: 0.52)
    ..zerlege(dur, '012', takt: 49, v: 0.48);
  const tiefA = 'D2:3 | A1:3 | C#2:3 | A1:3 | C2:3 | B1:3 | Bb1:3 | A1:2 C#2:1 |', tiefB = 'G1:3 | D2:3 | D2:3 | A1:3 | E2:3 | B1:3 | A1:3 | A1:2 C#2:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -24.5, hall: 0.2, lage: 0.05, locker: 0.004)
    ..spiele(tiefA, takt: 9, v: 0.6)
    ..spiele(tiefB, takt: 17, v: 0.62)
    ..spiele('Bb1:3 | F2:3 | F1:3 | C2:3 | Eb2:3 | E2:3 | A1:3 | A1:2 C#2:1 |', takt: 25, v: 0.64)
    ..spiele(tiefA, takt: 33, v: 0.7)
    ..spiele(tiefB, takt: 41, v: 0.72)
    ..spiele('D2:3 | A1:3 | G1:3 | A1:3 | E2:3 | A1:3 | D2:3 | A1:3 |', takt: 49, v: 0.58);
  const lied = 'D5:1 F5:2 | C#6:2 A5:1 | r:1 C#5:1 E5:1 | A5:3 | D5:1 F5:1 A5:1 | G#5:2 F5:1 | E5:1 G5:1 Bb5:1 | A5:2 E5:1 |';
  p.stimme('spieluhr', klang: spieluhr, pegel: -25, hall: 0.4, lage: 0.3, locker: 0.006)
    ..spiele(lied, takt: 9, v: 0.52)
    ..spiele('D6:3 | r:3 | r:3 | r:1 C#6:1 E6:1 | r:3 | r:3 | F#6:1 D6:1 A5:1 | D6:3 |', takt: 49, v: 0.42);
  final geige = p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.38, lage: -0.15, locker: 0.018)
    ..spiele('Bb5:1 A5:1 G5:1 | D5:3 | F5:1 E5:1 D5:1 | A5:3 | G#5:1 B5:1 D6:1 | F5:2 E5:1 | C#5:1 Bb4:1 G4:1 | E4:1 G4:1 C#5:1 |', takt: 17, v: 0.54);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.36, lage: 0.15, locker: 0.018)
    ..spiele('F4:2 D4:1 | Bb3:3 | A4:2 F4:1 | C4:3 | G4:2 Eb4:1 | E4:1 G4:1 Bb4:1 | A4:2 C#4:1 | E4:1 C#4:1 A3:1 |', takt: 25, v: 0.6)
    ..spiele('F3:3 | A3:3 | E3:3 | G3:2 A3:1 | F3:3 | D3:3 | E3:3 | C#3:3 |', takt: 33, v: 0.52)
    ..spiele('D3:3 | F#3:3 | G3:3 | A3:3 | B3:3 | G3:3 | F#3:3 | F#3:3 |', takt: 49, v: 0.48);
  p.stimme('geigen', klang: streicher, pegel: -21.5, hall: 0.4, lage: -0.1)
    ..spiele('D5+D4:1 F5+F4:2 | C#6+C#5:2 A5+A4:1 | A4+E4:1 C#5+C#4:1 E5+E4:1 | A5+A4:3 | D5+D4:1 F5+F4:1 A5+A4:1 | G#5+G#4:2 F5+F4:1 | E5+E4:1 G5+G4:1 Bb5+Bb4:1 | A5+A4:2 E5+E4:1 |', takt: 33, v: 0.66)
    ..spiele('Bb5+Bb4:1 A5+A4:1 G5+G4:1 | D5+D4:3 | F5+F4:1 E5+E4:1 D5+D4:1 | A5+A4:3 | G#5+G#4:1 B5+B4:1 D6+D5:1 | F5+F4:2 E5+E4:1 | C#6+C#5:1 Bb5+Bb4:1 G5+G4:1 | E5+E4:1 G5+G4:1 C#6+C#5:1 |', takt: 41, v: 0.72);
  geige.spiele('D5:1 F#5:2 | A5:3 | B5:1 A5:1 G5:1 | E5:3 | G5:1 F#5:1 E5:1 | B4:1 C#5:1 E5:1 | D5:3 | D5:3 |', takt: 49, v: 0.54);
  p.stimme('teppich', klang: gedaempfteStreicher, pegel: -28, hall: 0.4)
    ..spiele('D4+F4:3 | D4+F4:3 | C#4+E4:3 | C#4+E4:3 | C4+F4:3 | B3+F4:3 | Bb3+E4:3 | A3+C#4:3 |', v: 0.42)
    ..spiele('Bb3+D4:3 | Bb3+D4:3 | A3+C4+F4:3 | A3+C4+F4:3 | G3+Bb3+Eb4:3 | G3+Bb3+E4:3 | E3+A3+C#4:3 | E3+A3+C#4:3 |', takt: 25, v: 0.46)
    ..spiele('A3+D4+F#4:3 | A3+D4+F#4:3 | B3+D4+G4:3 | A3+C#4+E4:3 | G3+B3+E4:3 | G3+C#4+E4:3 | A3+D4+F#4:3 | A3+D4+F#4:3 |', takt: 49, v: 0.46);
  p.stimme('hoerner', klang: blech, pegel: -27.5, hall: 0.4, lage: 0.3, kette: [() => Filter.tief(2300)])
    ..spiele('D3+A3:3 | D3+A3:3 | C#3+A3:3 | C#3+G3:3 | C3+A3:3 | B2+G#3:3 | Bb2+G3:3 | A2+G3:3 |', takt: 33, v: 0.48)
    ..spiele('G2+D3+Bb3:3 | G2+D3+Bb3:3 | D3+A3:3 | D3+A3:3 | E3+B3:3 | E3+B3:3 | A2+G3:3 | A2+G3+C#4:3 |', takt: 41, v: 0.54);
  p.stimme('pauke', klang: pauke, pegel: -28, hall: 0.3).spiele('D2:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | A1:1@.5 A1:1@.6 A1:1@.7 | G2:3 | r:3 | D2:3 | r:3 | E2:3 | r:3 | A1:3 | A1:1 A1:1 A1:1 |', takt: 33, v: 0.68);
  p.stimme('besen', klang: besenKreis, pegel: -37, hall: 0.12, lage: 0.2).muster('5..', takt: 9, anzahl: 40, dauer: 1.4);

  // --- Das rote Licht bleibt an ---
  p.stimme('herz', klang: herzschlag, pegel: -25.5, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7...', anzahl: 56, dauer: 0.7);
  const zA = 'D4+F4:3 | D4+F4:3 | C#4+E4:3 | C#4+E4:3 | C4+F4:3 | B3+F4:3 | Bb3+E4:3 | A3+C#4:3 |', zB = 'D4+Bb4:3 | D4+Bb4:3 | D4+A4:3 | D4+A4:3 | D4+G#4:3 | D4+G#4:3 | C#4+G4:3 | C#4+G4:3 |';
  p.stimme('zitter', klang: zitterstreicher, pegel: -25, hall: 0.34, lage: 0.2, stamm: 'spannung')
    ..spiele(zA, v: 0.4)
    ..spiele(zA, takt: 9, v: 0.46)
    ..spiele(zB, takt: 17, v: 0.52)
    ..spiele('D4+F4:3 | D4+F4:3 | C4+A4:3 | C4+A4:3 | Eb4+G4:3 | E4+G4:3 | C#4+E4:3 | C#4+E4:3 |', takt: 25, v: 0.56)
    ..spiele(zA, takt: 33, v: 0.6)
    ..spiele(zB, takt: 41, v: 0.66)
    ..spiele('D4+F#4:3 | D4+F#4:3 | D4+G4:3 | C#4+E4:3 | B3+E4:3 | C#4+E4:3 | D4+F#4:3 | D4+F#4:3 |', takt: 49, v: 0.42);
  p.stimme('stoesse', klang: staccato, pegel: -26, hall: 0.2, lage: -0.2, stamm: 'spannung')
    ..zerlege(akkB, '.0.0.0', takt: 17, v: 0.44, halten: 0.5)
    ..zerlege(akkC, '.0.0.0', takt: 25, v: 0.46, halten: 0.5)
    ..zerlege(akkA, '000.00', takt: 33, v: 0.5, halten: 0.5)
    ..zerlege(akkB, '000000', takt: 41, v: 0.52, halten: 0.5);
  p.stimme('zeiger', klang: uhrtick, pegel: -30, hall: 0.2, lage: -0.35, locker: 0, stamm: 'spannung').muster('643', takt: 9, anzahl: 48);
  return p;
}
