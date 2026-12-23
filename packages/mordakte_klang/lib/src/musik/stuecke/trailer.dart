import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

/// Filmmusik für den Trailer (59 s, 120 Schläge je Minute, zwei Schläge je
/// Sekunde). Das Motiv in d-Moll wandert durch die Akten: Uhr und Klavier im
/// Herrenhaus, treibende Streicher, Swing im Nachtzug, Neon, Studioband, dann
/// die Anklage und der Schlag zum Titel.
///
/// Szenen (Sekunde → Takt.Schlag): Gespräch 8 → 5.1, Würfel 14 → 8.1, Beweis
/// 19 → 10.3, Nachtzug 24 → 13.1, Motel 28 → 15.1, Studio 32 → 17.1, Rollen
/// 36 → 19.1, Anklage 40 → 21.1, Detektei 46 → 24.1, Titel 51 → 26.3.
Partitur trailer() {
  final p = Partitur(tempo: 120, zaehler: 4, takte: 30, raum: Raum.gewoelbe, ring: false, nachklang: 1.5, samen: 141, glanz: 2);

  // Herrenhaus: drei Schläge unter den drei Einblendungen.
  final kl = p.stimme('klavier', klang: pedalklavier, pegel: -20.5, hall: 0.35, lage: -0.08, locker: 0.004);
  kl.spiele('r:1 D1+D2+A2:3@.72 | r:2 Bb1+Bb2+F3:2@.76 | r:3 C#1+C#2+G2:5@.92 |', v: 0.7);
  kl.spiele('D1+D2:4@.7 | r:4 | r:4 | G1+G2:4@.74 | A1+A2:4@.78 | D2+D3:2@.8 Bb1+Bb2:2@.86 | E2+E3:4@.7 | A1+A2:3@.8 r:1 |', takt: 5);
  kl.spiele('G1+G2:4@.8 | A1+A2:4@.88 | D1+D2+A2:4@.95 |', takt: 19);
  kl.spiele('r:2 D1+D2+A2:6@1 | r:4 | r:2 D1+D2:2@.5 |', takt: 26);

  final cel = p.stimme('celesta', klang: celesta, pegel: -22.5, hall: 0.5, lage: 0.22, locker: 0.004);
  cel.spiele('r:2 D5:.5 F5:.5 C#6:1@.62 | A5:1.5 r:2.5 | D5:.5 F5:.5 C#6:1.5@.66 r:1.5 | r:1 G5:.5 C#6:.5 E6:2@.5 |', v: 0.52);
  cel.spiele('r:2.4 D5:.2 F5:.2 A5:.2 C#6:.5@.8 D6:.5@.7 | r:4 | r:2 A5:.5 C#6:.5 r:1 |', takt: 10, v: 0.6);
  cel.spiele('r:2 D5:1 F5:1 | C#6:3@.6 r:1 | r:4 |', takt: 21, v: 0.5);

  final uhr = p.stimme('uhr', klang: uhrtick, pegel: -33, hall: 0.3, lage: 0.35, locker: 0, streuung: 0.03);
  uhr.muster('7.5.', anzahl: 7);
  uhr.muster('7.5.', takt: 21, anzahl: 3);
  uhr.spiele('r:4 | r:1 A4:1@.7 E4:1@.55 r:1 |', takt: 29);

  final grund = p.stimme('schatten', klang: bassStreicher, pegel: -26, hall: 0.25);
  grund.spiele('D2:8 | C#2:8 |', v: 0.45);
  grund.spiele('D2:12@.5 |', takt: 21);
  grund.spiele('r:2 D2:14@.8 |', takt: 26);

  final zit = p.stimme('zitter', klang: zitterstreicher, pegel: -24.5, hall: 0.35, lage: -0.15);
  zit.spiele('r:3 G4+C#5:5@.5 |', takt: 3);
  zit.spiele('D4+A4:4@.42 | D4+Bb4:4@.5 | D4+B4:2@.56 E4+C5:1@.64 F4+C#5:1@.74 |', takt: 21);
  zit.spiele('r:2 F4+A4+C#5:6@.7 |', takt: 26);

  // Treibende Streicher vom Gespräch bis zum Beweis und vor der Anklage.
  final sta = p.stimme('puls', klang: staccato, pegel: -22.5, hall: 0.18, lage: -0.12, locker: 0.004);
  sta.zerlege('D3+A3+D4 D3+Bb3+D4 C#3+A3+E4', '0.1.2.1.0.1.2.1.', takt: 5, v: 0.42);
  sta.zerlege('G3+Bb3+D4 A3+C#4+E4', '0120120121012012', takt: 8, v: 0.5);
  sta.zerlege('D3+A3+F4', '01201201........', takt: 10, v: 0.54);
  sta.zerlege('F3+Bb3+D4', '........21012012', takt: 10, v: 0.54);
  sta.zerlege('E3+Bb3+D4', '0120120121012012', takt: 11, v: 0.5);
  sta.zerlege('A3+C#4+E4', '012012012.......', takt: 12, v: 0.56);
  sta.zerlege('G3+Bb3+D4 A3+C#4+G4', '0120120121012012', takt: 19, v: 0.6);
  final sta2 = p.stimme('puls hoch', klang: staccato, pegel: -27, hall: 0.2, lage: 0.2, locker: 0.004);
  sta2.zerlege('D5+F5 C#5+E5', '0.0.1.0.0.1.0.1.', takt: 8, v: 0.46);
  sta2.zerlege('Bb4+D5 C#5+G5', '0.0.1.0.0.1.0.1.', takt: 19, v: 0.55);
  final cello = p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.3, lage: 0.15, locker: 0.012);
  cello.spiele('D3:1 F3:1 C#4:2@.75 | A3:1.5 Bb3:.5 D4:2 | E3:1 A3:1 C#4:1.7 r:.3 | Bb3:1 D4:1 G4:2@.8 | E4:1.5 C#4:.5 A3:2 | D4:2 F4:2@.8 | E4:1.5 D4:.5 Bb3:2 | A3:1 C#4:1 E4:.6 r:1.4 |', takt: 5, v: 0.62);
  cello.spiele('D3:1 F3:1 G3:1 Bb3:1 | C#4:2@.8 E4:1.8@.9 r:.2 |', takt: 19, v: 0.7);
  final horn = p.stimme('hoerner', klang: blech, pegel: -23, hall: 0.4, lage: 0.05, locker: 0.006, kette: [() => Filter.tief(3000)]);
  horn.spiele('G2+D3+Bb3:1.2 r:2.8 | A2+E3+C#4:1.2 r:2.8 | D3+A3+F4:1.2 r:.8 F3+Bb3+D4:1.6 r:.4 |', takt: 8, v: 0.6);
  horn.spiele('G2+D3+Bb3:3.8 r:.2 | A2+E3+C#4:1.8 r:.2 A2+G3+C#4:1.8@.85 r:.2 |', takt: 19, v: 0.66);
  horn.spiele('r:2 D3+A3+D4:1.8@.9 r:.2 | D3+D4:1@.75 F3+F4:1@.8 C#4+C#5:2@.95 | A3+A4:5@.8 r:3 |', takt: 26);

  // Nachtzug: Swing mit Gitarre und Klarinette.
  final git = p.stimme('gitarre', klang: schlaggitarre, pegel: -24, hall: 0.12, lage: -0.35, locker: 0.004);
  git.begleite('A3+D4+F4+B4 G3+Bb3+C#4+E4', ['0:.4@.5 1:.3@.72 2:.4@.5 3:.3@.72'], takt: 13);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.24, lage: 0.12, locker: 0.006).spiele(
      'D5:2/3 F5:1/3 A5:2/3 C#6:1/3@.8 D6:1@.8 A5:2/3 F5:1/3 | Bb5:2/3 A5:1/3 G5:2/3 E5:1/3 C#5:2/3 E5:1/3 A5:.8@.8 r:.2 |',
      takt: 13,
      v: 0.66);
  final bass = p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.08, locker: 0.005);
  bass.spiele('D2:1 F2:1 A2:1 B2:1 | A2:1 G2:1 E2:1 C#2:1 |', takt: 13, v: 0.74);
  p.stimme('gleis', klang: gleisstoss, pegel: -29, hall: 0.2, lage: -0.2).muster('7.6.....7.6.....', takt: 13, anzahl: 2);
  p.stimme('besen', klang: besenTipp, pegel: -30, hall: 0.12, lage: 0.2, locker: 0.004).muster('5.75.35.75.3', takt: 13, anzahl: 2);

  // Motel: Synthesizer und kleine Trommel der Achtziger.
  p.stimme('flaeche', klang: flaeche, pegel: -24.5, hall: 0.3).spiele('D3+A3+C4+F4:4 | Bb2+F3+A3+D4:3.4 r:.6 |', takt: 15, v: 0.7);
  p.stimme('synthbass', klang: synthbass, pegel: -22, hall: 0.05, locker: 0).muster('8.6.8.6.8.6.8.6.', takt: 15, ton: 'D2', dauer: 0.42);
  p.stimme('synthbass2', klang: synthbass, pegel: -22, hall: 0.05, locker: 0).muster('8.6.8.6.8.6.8.6.', takt: 16, ton: 'Bb1', dauer: 0.42);
  p.stimme('neon', klang: neontrommel, pegel: -24, hall: 0.12).muster('....8.......8.77', takt: 15, anzahl: 2);
  p.stimme('kick', klang: grossetrommel, pegel: -23, hall: 0.05).muster('8.......8..6....', takt: 15, anzahl: 2);
  p.stimme('glas', klang: glas, pegel: -24.5, hall: 0.4, lage: 0.3).zerlege('D5+F5+A5+C#6 D5+F5+A5+D6', '0123212301232123', takt: 15, v: 0.5);

  // Fernsehstudio: die Band spielt den Vorspann.
  final band = p.stimme('band', klang: blech, pegel: -21.5, hall: 0.2, lage: 0.1, locker: 0.003);
  band.spiele('D4+F4+B4+E5:1/3@.9 r:2/3 r:2/3 D4+F4+B4+E5:1/3@.7 C#4+F4+A4+D5:1.2@.85 r:.8 | r:2/3 D4+F4+A4+C5:1/3@.8 D4+E4+G#4+C#5:1/2@.9 r:1/2 D4+F4+A4+D5:1.4@.95 r:.6 |', takt: 17);
  bass.spiele('D2:1 E2:1 F2:1 F#2:1 | G2:1 G#2:1 A2:1 C#2:1 |', takt: 17, v: 0.8);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.3, lage: -0.25, nach: (b) => b.tremolo(6, 0.35)).spiele('r:2 F5+C6:2 | r:2 F5+A5+E6:2 |', takt: 17, v: 0.6);
  p.stimme('ride', klang: ride, pegel: -29, hall: 0.12, lage: 0.35, locker: 0.003).muster('6..6.36..6.3', takt: 17, anzahl: 2);
  p.stimme('rand', klang: randschlag, pegel: -27, hall: 0.2, locker: 0.003).muster('...7..7..7..', takt: 17, anzahl: 2);

  // Pauken, Herz und Becken.
  final pau = p.stimme('pauke', klang: pauke, pegel: -22.5, hall: 0.3, lage: 0.1);
  pau.spiele('r:3 C#2:5@.8 | D2:4@.6 | D2:4@.6 | A1:2.5@.6 A1:.5@.5 A1:.5@.55 A1:.5@.6 | G2:2@.75 G2:.5@.5 G2:1.5@.6 | A2:2@.75 A2:.5@.5 A2:1.5@.6 | D2:2@.8 Bb1:2@.8 | E2:3@.6 E2:1@.5 | A1:4@.8 |', takt: 3);
  pau.spiele('G2:1.5@.8 G2:.5@.6 G2:1@.7 G2:1@.75 | A2:1@.8 A2:.5@.7 A2:.5@.75 A2:.5@.8 A2:.5@.85 A2:.25@.8 A2:.25@.85 A2:.25@.9 A2:.25@.95 | D2:4@1 |', takt: 19);
  pau.spiele('r:2 D2:2@1 | D2:1@.6 D2:1@.65 C#2:2@.85 | D2:8@.8 |', takt: 26);
  final her = p.stimme('herz', klang: herzschlag, pegel: -22.5, hall: 0.1);
  her.spiele('r:2 A4:2@.8 | A4:2@.8 A4:2@.85 | A4:1.5@.85 A4:1.5@.9 A4:1@.95 |', takt: 21);
  final wir = p.stimme('wirbel', klang: beckenwirbel, pegel: -30, hall: 0.25);
  wir.spiele('A4:4@.7 |', takt: 4);
  wir.spiele('r:2 A4:2@.7 |', takt: 12);
  wir.spiele('A4:4@.95 |', takt: 20);
  wir.spiele('A4:2@.95 r:2 |', takt: 26);
  p.stimme('tamtam', klang: tamtam, pegel: -27, hall: 0.35).spiele('A3:4@.7 | r:4 | r:4 | r:4 | r:4 | r:2 A3:2@1 |', takt: 21);

  // Detektei: Trompete über Besen und E-Piano, warm und müde.
  p.stimme('epiano', klang: epiano, pegel: -23.5, hall: 0.25, lage: -0.2, nach: (b) => b.tremolo(4.4, 0.3)).spiele('F3+A3+C4+E4:4 | F3+Bb3+D4+A4:4 | G3+C#4+F4+Bb4:1.8 r:2.2 |', takt: 24, v: 0.55);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -20, hall: 0.45, lage: 0.08, kette: [() => Filter.hoch(190), () => Filter.hochRegal(6000, -4)]).spiele(
      'D4:.5 F4:.5 C#5:3@.78 | A4:1.5 Bb4:.5 D5:1.5@.74 C5:.5 | A4:1 E4:.8 r:2.2 |',
      takt: 24,
      v: 0.64);
  bass.spiele('D2:1.5 A2:.5 D2:1 F2:1 | G2:1.5 D2:.5 G2:1 Bb1:1 | A1:1.8 r:2.2 |', takt: 24, v: 0.7);
  p.stimme('besenkreis', klang: besenKreis, pegel: -30, hall: 0.15).spiele('A4:2@.6 A4:2@.5 | A4:2@.6 A4:2@.5 | A4:1.6@.6 r:2.4 |', takt: 24);

  // Titel: das Motiv groß, dann ein letzter Ton der Trompete.
  final str = p.stimme('streicher', klang: streicher, pegel: -21.5, hall: 0.35, lage: -0.1);
  str.spiele('r:2 D3+A3+D4+F4:2@.9 | D4+D5:1@.75 F4+F5:1@.8 C#5+C#6:2@.95 | F4+A4+D5+A5:6@.8 r:2 |', takt: 26);
  p.stimme('chor', klang: chorAh, pegel: -24, hall: 0.5).spiele('r:2 D4+A4:2@.8 | D4+A4:2@.8 E4+A4:2@.9 | D4+F4+A4:6@.75 r:2 |', takt: 26);
  return p;
}
