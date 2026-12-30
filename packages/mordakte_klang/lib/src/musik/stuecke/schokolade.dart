import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import 'zartbitter.dart' show zartWalzer, zartHarmonie, zartMollHarmonie;

// Die lange Ermittlung in der Schokoladenfabrik: sechs Gespräche, Balduins Runde und das Ende.

/// Verhör „Mund auf, bitte!“ in D-Dur: ein kleiner runder Mann auf Zehenspitzen, der alles wunderbar findet. In der Mitte
/// wird ihm viermal etwas Buntes vorgesetzt, und viermal antwortet das Fagott mit demselben Ton: „Interessant!“
Partitur verhoerFerdinand() {
  final p = Partitur(tempo: 132, zaehler: 4, takte: 48, raum: Raum.saal, samen: 901, glanz: 1);
  const akk = 'F#3+A3+D4 F#3+A3+D4 G3+B3+D4 G3+A3+C#4 F#3+A3+D4 F#3+B3+D4 G3+B3+E4 G3+A3+C#4/F#3+A3+D4';
  final akkZappel = akk.replaceFirst(RegExp(r'\S+$'), 'E3+A3+E4');
  const bunt = 'E3+G3+C4 E3+A3+C4 G3+Bb3+Eb4 F3+A3+Eb4 F#3+B3+D#4 F#3+A3+D#4 F3+Bb3+D4 G3+A3+C#4';
  const pfiff = 'G3+B3+D4 G3+Bb3+D4 F#3+A3+D4 F#3+A3+D#4 G3+B3+E4 G3+A3+C#4 F#3+A3+D4 G3+A3+C#4';
  const geheim = 'F#3+B3+D4 E3+A#3+C#4 G3+B3+D4 F#3+B3+D4 G3+B3+E4 E3+A#3+C#4 F#3+B3+D4 G3+A3+C#4';
  const zehen = 'A4:.5 D5:.5 F#5:.5 A5:.5 G5:.5 F#5:.5 E5:.5 D5:.5 | F#5:.4 r:.6 A5:.4 r:.6 D5:.7 r:1.3 | B4:.5 D5:.5 G5:.5 B5:.5 A5:.5 G5:.5 F#5:.5 E5:.5 | C#5:.4 r:.6 E5:.4 r:.6 A5:.7 r:1.3 | '
      'A4:.5 D5:.5 F#5:.5 A5:.5 G5:.5 F#5:.5 E5:.5 D5:.5 | D5:.4 r:.6 F#5:.4 r:.6 B5:.7 r:1.3 | G5:.5 F#5:.5 E5:.5 G5:.5 F#5:.5 E5:.5 D5:.5 C#5:.5 | E5:.4 r:.6 C#5:.4 r:.6 D5:.7 r:1.3 |';
  const bass = 'D3:.7 r:1.3 A2:.7 r:1.3 | D3:.7 r:1.3 F#2:.7 r:1.3 | G2:.7 r:1.3 D3:.7 r:1.3 | A2:.7 r:1.3 E2:.7 r:1.3 | D3:.7 r:1.3 A2:.7 r:1.3 | B2:.7 r:1.3 F#2:.7 r:1.3 | E2:.7 r:1.3 B2:.7 r:1.3 | A2:.7 r:1.3 D3:.7 r:1.3 |';

  p.stimme('kontrabass', klang: kontrabass, pegel: -23, hall: 0.1, locker: 0.005)
    ..spiele(bass, v: 0.5)
    ..spiele(bass, takt: 9, v: 0.58)
    ..spiele('C3:.7 r:1.3 G2:.7 r:1.3 | A2:.7 r:3.3 | Eb3:.7 r:1.3 Bb2:.7 r:1.3 | F2:.7 r:3.3 | B2:.7 r:1.3 F#2:.7 r:1.3 | D#3:.7 r:3.3 | Bb2:.7 r:1.3 F2:.7 r:1.3 | A2:.7 r:3.3 |', takt: 17, v: 0.6)
    ..spiele('G2:.7 r:1.3 D3:.7 r:1.3 | G2:.7 r:1.3 Bb2:.7 r:1.3 | A2:.7 r:1.3 D3:.7 r:1.3 | B2:.7 r:1.3 F#2:.7 r:1.3 | E2:.7 r:1.3 B2:.7 r:1.3 | A2:.7 r:1.3 E2:.7 r:1.3 | D3:.7 r:1.3 A2:.7 r:1.3 | A2:.7 r:1.3 E2:.7 r:1.3 |', takt: 25, v: 0.58)
    ..spiele('B2:3.4 r:.6 | F#2:3.4 r:.6 | G2:3.4 r:.6 | F#2:3.4 r:.6 | E2:3.4 r:.6 | F#2:3.4 r:.6 | B2:3.4 r:.6 | A2:3 r:1 |', takt: 33, v: 0.42)
    ..spiele(bass, takt: 41, v: 0.62);
  p.stimme('zupfer', klang: pizzicato, pegel: -25, hall: 0.18, lage: -0.3, locker: 0.004)
    ..begleite(akk, const ['1:.4@.4 3:.4@.44'], v: 0.42)
    ..begleite(akk, const ['1:.4@.44 2.5:.3@.34 3:.4@.46'], takt: 9, v: 0.48)
    ..begleite(bunt, const ['1:.4@.46 3:.4@.46', '0:.4@.4'], takt: 17, v: 0.48)
    ..begleite(pfiff, const ['1:.4@.44 3:.4@.46'], takt: 25, v: 0.48)
    ..zerlege(geheim, '0.1.2.1.', takt: 33, v: 0.34)
    ..begleite(akk, const ['1:.4@.46 2.5:.3@.36 3:.4@.48'], takt: 41, v: 0.52);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.26, lage: 0.15, locker: 0.006)
    ..spiele(zehen, v: 0.46)
    ..spiele(zehen, takt: 41, v: 0.56);
  p.stimme('spieluhr', klang: celesta, pegel: -26, hall: 0.34, lage: 0.35, locker: 0.004)
    ..spiele(zehen, takt: 9, um: 12, v: 0.4)
    ..spiele('r:2 D6:.5 A5:.5 F#5:1 | r:4 | r:2 G5:.5 B5:.5 D6:1 | r:4 | r:2 F#6:.5 D6:.5 B5:1 | r:4 | r:2 E6:.5 C#6:.5 A5:1 | r:4 |', takt: 25, v: 0.38)
    ..spiele(zehen, takt: 41, um: 12, v: 0.34);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.22, lage: -0.15, locker: 0.008)
    ..spiele('F#4:3 r:1 | A4:3 r:1 | G4:3 r:1 | E4:3 r:1 | F#4:3 r:1 | D4:3 r:1 | E4:3 r:1 | C#4:1.6 r:.4 D4:1.4 r:.6 |', takt: 9, v: 0.42)
    // Himbeere, Gurke, Senf, Salz.
    ..spiele('E5:.5 G5:.5 A5:.5 G5:.5 C6:1.6 r:.4 | r:4 | G5:.5 Bb5:.5 C6:.5 Bb5:.5 Eb6:1.6 r:.4 | r:4 | D#5:.5 F#5:.5 G#5:.5 F#5:.5 B5:1.6 r:.4 | r:4 | D5:.5 F5:.5 G5:.5 F5:.5 Bb5:1.6 r:.4 | r:4 |', takt: 17, v: 0.58)
    ..spiele('F#4:2 A4:1.6 r:.4 | D5:3 r:1 | G4:2 B4:1.6 r:.4 | E4:3 r:1 | F#4:2 D4:1.6 r:.4 | F#4:3 r:1 | E4:2 G4:1.6 r:.4 | C#4:1.6 r:.4 D4:1.4 r:.6 |', takt: 41, v: 0.42);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.16, lage: 0.05, locker: 0.006)
    ..spiele('r:4 | r:1 A3:.4 r:.6 A3:.4 r:.6 A3:.8 r:.2 | r:4 | r:1 A3:.4 r:.6 A3:.4 r:.6 A3:.8 r:.2 | r:4 | r:1 A3:.4 r:.6 A3:.4 r:.6 A3:.8 r:.2 | r:4 | r:1 A3:.4 r:.6 A3:.4 r:.6 A3:.8 r:.2 |', takt: 17, v: 0.62)
    ..spiele('r:3 D3:.5 F#3:.5 | A3:.8 r:3.2 | r:3 G3:.5 B3:.5 | A3:.8 r:3.2 | r:3 D3:.5 F#3:.5 | B3:.8 r:3.2 | r:4 | A2:.8 r:1.2 D3:.8 r:1.2 |', takt: 41, v: 0.44);
  // Er pfeift, wenn er sich freut.
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -23.5, hall: 0.3, lage: 0.2, locker: 0.01).spiele(
      'B5:1 D6:.5 B5:.5 G5:1 r:1 | Bb5:1 D6:.5 Bb5:.5 G5:1 r:1 | A5:1 D6:.5 A5:.5 F#5:1 r:1 | F#5:1 B5:.5 A5:.5 D#5:1 r:1 | '
      'E5:1 G5:.5 B5:.5 E6:1 r:1 | C#6:1 A5:.5 G5:.5 E5:1 r:1 | F#5:1 A5:.5 D6:.5 F#6:1 r:1 | E6:.4 r:.6 C#6:.4 r:.6 A5:.8 r:1.2 |',
      takt: 25,
      v: 0.5);
  // Darunter trägt er etwas mit sich herum, seit neun Jahren.
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.34, lage: -0.05, locker: 0.018)
      .spiele('B3:2 D4:2 | A#3:2 F#3:1.6 r:.4 | G3:2 B3:2 | F#3:3.4 r:.6 | E3:2 G3:2 | F#3:2 C#4:1.6 r:.4 | B3:3.4 r:.6 | A3:2.6 r:1.4 |', takt: 33, v: 0.54);
  p.stimme('glas', klang: spieluhr, pegel: -29, hall: 0.45, lage: 0.4, locker: 0.006)
      .spiele('r:2 F#5:1 D5:1 | r:4 | r:2 G5:1 D5:1 | r:4 | r:2 E5:1 B4:1 | r:4 | r:2 D5:1 F#5:1 | r:1 E5:1 C#5:1 r:1 |', takt: 33, v: 0.36);
  p.stimme('besen', klang: besenTipp, pegel: -32, hall: 0.1, lage: 0.3, locker: 0.004)
    ..muster('..4...4.', takt: 9, anzahl: 24)
    ..muster('..4...4.', takt: 41, anzahl: 8);

  // --- Spannung: Er kann kaum noch stillstehen ---
  p.stimme('zappeln', klang: xylophon, stamm: 'spannung', pegel: -28.5, hall: 0.2, lage: 0.42, locker: 0.004)
    ..zerlege(akkZappel, '01210121', um: 12, v: 0.34)
    ..zerlege(akkZappel, '01210121', takt: 9, um: 12, v: 0.4)
    ..zerlege(bunt, '01210121', takt: 17, um: 12, v: 0.42)
    ..zerlege(pfiff, '01210121', takt: 25, um: 12, v: 0.42)
    ..zerlege(geheim, '0...1...', takt: 33, um: 12, v: 0.34)
    ..zerlege(akkZappel, '01210121', takt: 41, um: 12, v: 0.46);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -26, hall: 0.08, locker: 0)
    ..muster('8.7.8.7.', anzahl: 32, dauer: 0.4)
    ..muster('8...7...', takt: 33, anzahl: 8, dauer: 0.5)
    ..muster('8.7.8.7.', takt: 41, anzahl: 8, dauer: 0.4);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -28, hall: 0.3, lage: -0.4)
    ..spiele('r:4 | A5:3.8 r:.2 | r:4 | A5:3.8 r:.2 | r:4 | A5:3.8 r:.2 | r:4 | A5:3.8 r:.2 |', takt: 17, v: 0.4)
    ..spiele('F#5:4 | E5:4 | D5:4 | F#5:4 | E5:4 | E5:4 | D5:4 | C#5:3.6 r:.4 |', takt: 33, v: 0.42)
    ..spiele('A5:4 | A5:4 | B5:4 | A5:4 | A5:4 | B5:4 | B5:4 | A5:3.6 r:.4 |', takt: 41, v: 0.42);
  return p;
}

/// Verhör „Eine Hand auf der Klinke“ in F-Dur: Sie wird rot, halbtonweise, und hört jedes Mal vor dem letzten Ton auf. In der
/// Mitte fließt ein Fluss namens Quitte durchs Zimmer. Den letzten Ton findet dann die Celesta.
Partitur verhoerRosalie() {
  final p = Partitur(tempo: 92, zaehler: 3, takte: 40, raum: Raum.zimmer, samen: 907, glanz: 0.6);
  const rot = 'F3+A3+C4 F#3+A3+C4+Eb4 G3+Bb3+D4 G#3+B3+D4+F4 A3+C4+E4 F#3+A3+C4+D4 F3+G3+Bb3+D4 E3+G3+Bb3+C4';
  const fluss = 'F3+Bb3+D4 F3+Bb3+D4 F3+A3+C4 F3+A3+C4 G3+Bb3+D4 E3+Bb3+C4 E3+A3+C4 F#3+A3+D4';
  const ernst = 'F3+A3+D4 G3+A3+C#4 F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 E3+Bb3+C4 F3+A3+C4 E3+G3+Bb3+C4';
  const frage = 'C5:1.5 A4:.5 F4:.9 r:.1 | C5:1.5 Eb5:.5 C5:.9 r:.1 | D5:1.5 Bb4:.5 G4:.9 r:.1 | D5:1.5 F5:.5 D5:.9 r:.1 | E5:1.5 C5:.5 A4:.9 r:.1 | F#5:1 D5:1 C5:.9 r:.1 | Bb4:1 D5:1 G5:.9 r:.1 | E5:1.2 r:1.8 |';
  const rotBass = 'F2:2.6 r:.4 | F#2:2.6 r:.4 | G2:2.6 r:.4 | G#2:2.6 r:.4 | A2:2.6 r:.4 | D3:2.6 r:.4 | G2:2.6 r:.4 | C3:1.4 r:1.6 |';

  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.3, lage: -0.12, locker: 0.014)
    ..spiele(frage, v: 0.46)
    ..spiele(frage, takt: 25, v: 0.44);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23.5, hall: 0.34, lage: 0.2, locker: 0.014)
    ..spiele(frage, takt: 9, v: 0.44)
    ..spiele(frage, takt: 25, um: 12, v: 0.36);
  p.stimme('harfe', klang: harfe, pegel: -23.5, hall: 0.26, lage: 0.28, locker: 0.008)
    ..begleite(rot, const ['1:.9@.4 2:.9@.36', '1:.9@.4 2:.9@.36', '1:.9@.4 2:.9@.36', '1:.9@.42 2:.9@.38', '1:.9@.42 2:.9@.38', '1:.9@.42 2:.9@.38', '1:.9@.4 2:.9@.36', '0:1.2@.4'], v: 0.42)
    ..zerlege(rot, '0.1.2.', takt: 9, v: 0.42)
    ..zerlege(fluss, '012321', takt: 17, v: 0.36)
    ..begleite(rot, const ['1:.9@.44 2:.9@.4', '1:.9@.44 2:.9@.4', '1:.9@.44 2:.9@.4', '1:.9@.46 2:.9@.42', '1:.9@.46 2:.9@.42', '1:.9@.46 2:.9@.42', '1:.9@.44 2:.9@.4', '0:1.2@.44'], takt: 25, v: 0.46)
    ..begleite(ernst, const ['0:2.8@.36'], takt: 33, v: 0.38);
  // Der Fluss.
  p.stimme('quitte', klang: celesta, pegel: -26.5, hall: 0.42, lage: 0.05, locker: 0.006)
    ..zerlege(fluss, '02123121', takt: 17, um: 24, v: 0.3)
    ..spiele('F5:1 A5:1 C6:.9 r:.1 |', takt: 33, v: 0.4)
    ..spiele('r:3 | r:1 F5:1 D5:.9 r:.1 | r:3 | r:1 D5:1 Bb4:.9 r:.1 | r:3 | r:1 F5:1 A5:.9 r:.1 | r:3 |', takt: 34, v: 0.34);
  p.stimme('cello', linie: LinienArt.cello, pegel: -22.5, hall: 0.34, lage: -0.25, locker: 0.018)
    ..spiele(rotBass, takt: 9, um: 12, v: 0.32)
    ..spiele('D4:2 C4:.9 r:.1 | Bb3:2.8 r:.2 | A3:2 C4:.9 r:.1 | F3:2.8 r:.2 | G3:2 Bb3:.9 r:.1 | Bb3:2 C4:.9 r:.1 | C4:2 E4:.9 r:.1 | D4:2.2 r:.8 |', takt: 17, v: 0.52);
  // Und einmal im Ernst: die vier Töne aller Akten.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22.5, hall: 0.3, lage: -0.18, locker: 0.012)
      .spiele('D5:1 F5:1 C#5:.9@.8 r:.1 | A4:2.4 r:.6 | D5:1 Bb4:1 F4:.9 r:.1 | C5:2.4 r:.6 | Bb4:1 D5:1 G5:.9 r:.1 | E5:2.4 r:.6 | F5:1 C5:1 A4:.9 r:.1 | G4:1 r:2 |', takt: 33, v: 0.46);
  p.stimme('bass', klang: kontrabass, pegel: -25, hall: 0.1, locker: 0.006)
    ..spiele(rotBass, v: 0.36)
    ..spiele(rotBass, takt: 9, v: 0.4)
    ..spiele('Bb2:2.6 r:.4 | F2:2.6 r:.4 | A2:2.6 r:.4 | F2:2.6 r:.4 | G2:2.6 r:.4 | C3:2.6 r:.4 | A2:2.6 r:.4 | D3:2.6 r:.4 |', takt: 17, v: 0.4)
    ..spiele(rotBass, takt: 25, v: 0.44)
    ..spiele('D3:2.6 r:.4 | A2:2.6 r:.4 | Bb2:2.6 r:.4 | F2:2.6 r:.4 | G2:2.6 r:.4 | C3:2.6 r:.4 | F2:2.6 r:.4 | C3:1.4 r:1.6 |', takt: 33, v: 0.4);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.36, lage: 0.1, locker: 0.02)
    ..begleite(fluss, const ['0:2.9'], takt: 17, v: 0.34)
    ..begleite(rot.replaceFirst(RegExp(r'\S+$'), 'E3+G3+Bb3+C4'), const ['0:2.9', '0:2.9', '0:2.9', '0:2.9', '0:2.9', '0:2.9', '0:2.9', '0:1.2'], takt: 25, v: 0.4);
  // Ein Pinsel im Wasserglas.
  p.stimme('pinsel', klang: glas, pegel: -34, hall: 0.3, lage: 0.42, locker: 0.02).spiele('r:2 C6:.5 A5:.5 | r:21 | r:2 C6:.5 G5:.5 | r:21 | r:2 A5:.5 C6:.5 |', takt: 8, v: 0.4);

  // --- Spannung: Das Rot steigt ---
  p.stimme('wangen', klang: zitterstreicher, stamm: 'spannung', pegel: -26.5, hall: 0.3, lage: 0.35)
    ..spiele('F5:3 | F#5:3 | G5:3 | G#5:3 | A5:3 | F#5:3 | G5:3 | E5:1.2 r:1.8 |', takt: 9, v: 0.38)
    ..spiele('F5:3 | F5:3 | F5:3 | F5:3 | G5:3 | G5:3 | A5:3 | A5:2.6 r:.4 |', takt: 17, v: 0.34)
    ..spiele('F5:3 | F#5:3 | G5:3 | G#5:3 | A5:3 | F#5:3 | G5:3 | E5:1.2 r:1.8 |', takt: 25, v: 0.44)
    ..spiele('F5:3 | E5:3 | D5:3 | F5:3 | D5:3 | E5:3 | F5:3 | E5:1.2 r:1.8 |', takt: 33, v: 0.4);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -25.5, hall: 0.08, locker: 0)
    ..muster('8.7...', anzahl: 16, dauer: 0.45)
    ..muster('8.78.7', takt: 17, anzahl: 24, dauer: 0.4);
  p.stimme('zupfer', klang: pizzicato, stamm: 'spannung', pegel: -26, hall: 0.18, lage: -0.35, locker: 0.004)
    ..zerlege(rot, '012101', v: 0.34)
    ..zerlege(rot, '012321', takt: 9, v: 0.38)
    ..zerlege(fluss, '210120', takt: 17, v: 0.36)
    ..zerlege(rot, '012321', takt: 25, v: 0.44)
    ..zerlege(ernst, '0.1.2.', takt: 33, v: 0.4);
  // Die Klinke, noch einmal, und wieder nicht.
  p.stimme('klinke', klang: randschlag, stamm: 'spannung', pegel: -31, hall: 0.2, lage: 0.1, locker: 0).spiele('r:1.5 A4:.5@.7 A4:1@.4 | r:21 | r:1.5 A4:.5@.7 A4:1@.4 | r:21 | r:21 | r:1.5 A4:.5@.8 A4:1@.5 |', takt: 8);
  return p;
}

/// Verhör „Nur Anschlusszüge“ in C-Dur: ein Akkordeon auf Weltreise. Es erzählt sehr schnell, verpasst am Ende jeder Strophe
/// den Zug und läuft dann im Kreis, einmal durch alle zwölf Tonarten, bis es wieder im eigenen Hof steht.
Partitur verhoerFlorentin() {
  final p = Partitur(tempo: 168, zaehler: 4, takte: 64, raum: Raum.zimmer, samen: 911, glanz: 0.9);
  const akk = 'E3+G3+C4 E3+G3+C4 F3+G3+B3 F3+G3+B3 F3+A3+D4 F3+G3+B3 E3+G3+C4 F3+G3+B3';
  const ankunft = 'E3+G3+C4 E3+G3+C4 F3+G3+B3 F3+G3+B3 F3+A3+D4 F3+G3+B3 E3+G3+C4 E3+G3+C4';
  const kreis = 'G#3+B3+D4 G3+A3+C#4 F#3+A3+C4 F3+G3+B3 E3+G3+Bb3 Eb3+F3+A3 D3+F3+Ab3 Db3+Eb3+G3 C3+Eb3+Gb3 B2+Db3+F3 E3+F#3+A#3 D#3+F#3+A3 G#3+B3+D4 G3+A3+C#4 F#3+A3+C4 F3+G3+B3';
  const paris = 'F3+A3+C4 F3+A3+D4 G3+Bb3+D4 G3+Bb3+E4 E3+A3+C4 F3+A3+D4 F3+G3+B3 F3+G3+D4';
  const erzaehlt = 'G4:.5 C5:.5 E5:1 D5:.5 C5:.5 G4:.8 r:.2 | E5:.5 G5:.5 E5:1 C5:.8 r:1.2 | F5:.5 E5:.5 D5:1 B4:.5 D5:.5 F5:.8 r:.2 | E5:.5 D5:.5 B4:1 G4:.8 r:1.2 | '
      'A4:.5 D5:.5 F5:1 E5:.5 D5:.5 A4:.8 r:.2 | B4:.5 D5:.5 G5:1 F5:1 D5:.8 r:.2 | E5:1 C5:.5 D5:.5 E5:1 G5:.8 r:.2 | ';
  const verpasst = 'r:1 D5:.4 r:.6 B4:.4 r:1.6 |', geschafft = 'C5:1 E5:.5 G5:.5 C6:.9 r:1.1 |';
  const bass = 'C3:.8 r:1.2 G2:.8 r:1.2 | C3:.8 r:1.2 E2:.8 r:1.2 | G2:.8 r:1.2 D3:.8 r:1.2 | G2:.8 r:1.2 B2:.8 r:1.2 | D3:.8 r:1.2 A2:.8 r:1.2 | G2:.8 r:1.2 D3:.8 r:1.2 | C3:.8 r:1.2 G2:.8 r:1.2 | G2:.8 r:3.2 |';

  p.stimme('akkordeon', klang: akkordeon, pegel: -21, hall: 0.14, lage: -0.1, locker: 0.006)
    ..spiele('$erzaehlt$verpasst', v: 0.52)
    ..spiele('$erzaehlt$geschafft', takt: 9, v: 0.56)
    ..spiele('$erzaehlt$verpasst', takt: 41, v: 0.56)
    ..spiele('$erzaehlt$geschafft', takt: 49, v: 0.6)
    // Diesmal ist er wirklich fort. Auf dem Bahnsteig bleibt ein Mann mit einem Koffer.
    ..spiele('G4:.5 C5:.5 E5:2.6 r:.4 | r:4 | F5:.5 E5:.5 D5:2.6 r:.4 | r:4 | E5:1 D5:1 B4:1.8 r:.2 | r:4 | r:4 | r:4 |', takt: 57, v: 0.44);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -24.5, hall: 0.12, lage: 0.3, locker: 0.005)
    ..begleite(akk, const ['1:.3@.44 3:.3@.44', '1:.3@.44 2.5:.25@.3 3:.3@.46'], v: 0.42)
    ..begleite(ankunft, const ['1:.3@.44 3:.3@.44', '1:.3@.44 2.5:.25@.3 3:.3@.46'], takt: 9, v: 0.44)
    ..begleite(akk, const ['1:.3@.46 3:.3@.46', '1:.3@.46 2.5:.25@.34 3:.3@.48'], takt: 41, v: 0.46)
    ..begleite(ankunft, const ['1:.3@.46 3:.3@.46', '1:.3@.46 2.5:.25@.34 3:.3@.48'], takt: 49, v: 0.46);
  p.stimme('bass', klang: kontrabass, pegel: -22.5, hall: 0.08, locker: 0.004)
    ..spiele(bass, v: 0.52)
    ..spiele(bass.replaceAll('G2:.8 r:3.2 |', 'C3:.8 r:1.2 C2:.8 r:1.2 |'), takt: 9, v: 0.54)
    ..spiele('E2:.8 r:1.2 B2:.8 r:1.2 | A2:.8 r:1.2 E2:.8 r:1.2 | D2:.8 r:1.2 A2:.8 r:1.2 | G2:.8 r:1.2 D2:.8 r:1.2 | C2:.8 r:1.2 G2:.8 r:1.2 | F2:.8 r:1.2 C2:.8 r:1.2 | Bb1:.8 r:1.2 F2:.8 r:1.2 | Eb2:.8 r:1.2 Bb1:.8 r:1.2 | '
        'Ab1:.8 r:1.2 Eb2:.8 r:1.2 | Db2:.8 r:1.2 Ab1:.8 r:1.2 | F#2:.8 r:1.2 C#2:.8 r:1.2 | B1:.8 r:1.2 F#2:.8 r:1.2 | E2:.8 r:1.2 B1:.8 r:1.2 | A1:.8 r:1.2 E2:.8 r:1.2 | D2:.8 r:1.2 A1:.8 r:1.2 | G2:.8 r:1.2 D2:.8 r:1.2 |', takt: 17, v: 0.52)
    ..spiele('F2:3 r:1 | D3:3 r:1 | G2:3 r:1 | C3:3 r:1 | A2:3 r:1 | D3:3 r:1 | G2:3 r:1 | G2:2 r:2 |', takt: 33, v: 0.44)
    ..spiele(bass, takt: 41, v: 0.56)
    ..spiele(bass.replaceAll('G2:.8 r:3.2 |', 'C3:.8 r:1.2 C2:.8 r:1.2 |'), takt: 49, v: 0.58)
    ..spiele('C3:3 r:1 | r:4 | G2:3 r:1 | r:4 | G2:2 r:2 |', takt: 57, v: 0.42);
  // Fünfhundert Schritte im Schnee, immer an denselben Büschen vorbei.
  p.stimme('kreis', klang: pizzicato, pegel: -24, hall: 0.18, lage: 0.2, locker: 0.004).zerlege(kreis, '02120212', takt: 17, um: 12, v: 0.44);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.2, lage: -0.2, locker: 0.008).spiele(
      'G#4:.5 B4:.5 D5:1 B4:.8 r:1.2 | G4:.5 A4:.5 C#5:1 A4:.8 r:1.2 | F#4:.5 A4:.5 C5:1 A4:.8 r:1.2 | F4:.5 G4:.5 B4:1 G4:.8 r:1.2 | E4:.5 G4:.5 Bb4:1 G4:.8 r:1.2 | Eb4:.5 F4:.5 A4:1 F4:.8 r:1.2 | D4:.5 F4:.5 Ab4:1 F4:.8 r:1.2 | Db4:.5 Eb4:.5 G4:1 Eb4:.8 r:1.2 | '
      'C5:.5 Eb5:.5 Gb5:1 Eb5:.8 r:1.2 | B4:.5 Db5:.5 F5:1 Db5:.8 r:1.2 | A#4:.5 C#5:.5 E5:1 C#5:.8 r:1.2 | A4:.5 B4:.5 D#5:1 B4:.8 r:1.2 | G#4:.5 B4:.5 D5:1 B4:.8 r:1.2 | G4:.5 A4:.5 C#5:1 E5:.8 r:1.2 | F#4:.5 A4:.5 C5:1 D5:.8 r:1.2 | F5:1 D5:1 B4:1 G4:.8 r:.2 |',
      takt: 17,
      v: 0.52);
  // Paris, wie es sein könnte.
  p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.36, lage: -0.25, locker: 0.014)
    ..spiele('C5:2 A4:1.8 r:.2 | D5:3 C5:.8 r:.2 | Bb4:2 D5:1.8 r:.2 | G4:3.4 r:.6 | C5:2 E5:1.8 r:.2 | D5:2 A4:1.8 r:.2 | B4:2 D5:1.8 r:.2 | F5:3 r:1 |', takt: 33, v: 0.5)
    ..spiele('C5:3.6 r:.4 | G4:3.6 r:.4 | B4:3.6 r:.4 | D5:3.6 r:.4 | A4:3.6 r:.4 | B4:3.6 r:.4 | C5:3.6 r:.4 | E5:2 r:2 |', takt: 49, v: 0.34);
  p.stimme('epiano', klang: harfe, pegel: -25, hall: 0.34, lage: 0.25, locker: 0.008).zerlege(paris, '0.1.2.1.', takt: 33, v: 0.4);
  // Die Eisenbahn unter allem.
  const raeder = '5.3.53..';
  p.stimme('raeder', klang: besenTipp, pegel: -30, hall: 0.08, lage: 0.1, locker: 0.003)
    ..muster(raeder, anzahl: 32)
    ..muster('4.......', takt: 33, anzahl: 8)
    ..muster(raeder, takt: 41, anzahl: 16)
    ..muster('4.2.42..', takt: 57, anzahl: 2)
    ..muster('3.1.31..', takt: 59, anzahl: 2);
  p.stimme('stoss', klang: gleisstoss, pegel: -31, hall: 0.14, lage: -0.3, locker: 0.004)
    ..muster('5...............', takteJeMuster: 2, anzahl: 16)
    ..muster('5...............', takt: 41, takteJeMuster: 2, anzahl: 8);
  p.stimme('pfiff', klang: dampfpfeife, pegel: -29, hall: 0.4, lage: 0.4).spiele('G5:.5@.5 r:.25 G5:1.4@.6 r:1.85 | r:128 | r:28 | G5:.5@.4 r:.25 G5:2@.45 r:1.25 |', takt: 8);

  // --- Spannung: Der Zug wartet nicht ---
  p.stimme('kolben', klang: staccato, stamm: 'spannung', pegel: -25, hall: 0.12, lage: -0.3, locker: 0.004)
    ..zerlege(akk, '0.010.01', um: -12, v: 0.4)
    ..zerlege(ankunft, '0.010.01', takt: 9, um: -12, v: 0.42)
    ..zerlege(kreis, '01010101', takt: 17, v: 0.4)
    ..begleite(paris, const ['0:.4@.4 2:.4@.34'], takt: 33, v: 0.38)
    ..zerlege(akk, '01010101', takt: 41, um: -12, v: 0.44)
    ..zerlege(ankunft, '01010101', takt: 49, um: -12, v: 0.46);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -26, hall: 0.08, locker: 0).muster('8...7...', anzahl: 64, dauer: 0.4);
  p.stimme('uhr', klang: uhrtick, stamm: 'spannung', pegel: -31, hall: 0.14, lage: 0.42, locker: 0, streuung: 0.02)
    ..muster('5.4.5.4.', anzahl: 32)
    ..muster('5...4...', takt: 33, anzahl: 8)
    ..muster('5.4.5.4.', takt: 41, anzahl: 16)
    ..muster('5...4...', takt: 57, anzahl: 7);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -28.5, hall: 0.3, lage: 0.3)
    ..spiele('D5:4 | C#5:4 | C5:4 | B4:4 | Bb4:4 | A4:4 | Ab4:4 | G4:4 | Gb4:4 | F4:4 | E4:4 | D#4:4 | D5:4 | C#5:4 | C5:4 | B4:3.6 r:.4 |', takt: 17, v: 0.4)
    ..spiele('E5:4 | E5:4 | D5:4 | D5:4 | F5:4 | F5:4 | E5:4 | E5:3 r:1 |', takt: 49, v: 0.4);
  return p;
}

/// Verhör „Eins, zwei, drei“ in D-Dur: Der größte Mann im Haus brummt seinen Walzer und schabt dazu Marmor, auf dem gar nichts
/// liegt. An einer Stelle ist der Marmor hohl. Dahinter wird es für sechzehn Takte Sommer: Mandoline, Markttag, Gurken.
Partitur verhoerValentin() {
  final p = Partitur(tempo: 126, zaehler: 3, takte: 56, raum: Raum.saal, samen: 919, glanz: 0.7);
  const schwindel = 'F3+B3+D4 F3+B3+D4 E3+A#3+C#4 E3+A#3+C#4 G3+B3+E4 G3+B3+E4 F#3+A#3+C#4 F#3+A#3+E4 F#3+B3+D4 F#3+B3+D4 G3+B3+E4 G3+B3+E4 F#3+B3+D4 F#3+B3+D4 G3+A3+C#4 G3+A3+C#4';
  const markt = 'G3+B3+D4 F#3+A3+D4 G3+B3+D4 G3+C4+E4 E3+A3+C4 F#3+C4+D4 G3+B3+D4 G3+B3+D4 G3+B3+D4 G#3+B3+E4 E3+A3+C4 Eb3+G3+C4 D3+G3+B3 F#3+A3+C4 G3+B3+D4 G3+A3+C#4';
  const schluss = 'F#3+A3+D4 F#3+A3+C4 G3+B3+D4 G3+Bb3+D4 F#3+A3+D4 G3+A3+C#4 F#3+A3+D4 G3+A3+C#4';
  final kurz = zartWalzer.split('|').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
  final ende = '${kurz.sublist(8).join(' | ')} |';
  const bass = 'D2:.9 r:2.1 | A2:.9 r:2.1 | A2:.9 r:2.1 | E2:.9 r:2.1 | A2:.9 r:2.1 | E2:.9 r:2.1 | D2:.9 r:2.1 | r:3 | D2:.9 r:2.1 | D3:.9 r:2.1 | G2:.9 r:2.1 | G2:.9 r:2.1 | A2:.9 r:2.1 | A2:.9 r:2.1 | D2:.9 r:2.1 | r:3 |';

  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.18, lage: -0.1, locker: 0.014)
    ..spiele(zartWalzer, um: -24, v: 0.56)
    // Drei Tage krank: Der Takt schwankt, und er findet die Eins nicht.
    ..spiele('B2:2 D3:.9 r:.1 | F3:2 D3:.9 r:.1 | C#3:2 E3:.9 r:.1 | A#2:2.4 r:.6 | E3:2 G3:.9 r:.1 | B2:2 E3:.9 r:.1 | C#3:2 A#2:.9 r:.1 | F#2:2.4 r:.6 | '
        'B2:2 D3:.9 r:.1 | F#3:2 D3:.9 r:.1 | E3:2 G3:.9 r:.1 | B3:2.4 r:.6 | D3:2 F#3:.9 r:.1 | B2:2.4 r:.6 | A2:2 C#3:.9 r:.1 | E3:1.6 r:1.4 |', takt: 17, v: 0.46)
    ..spiele(ende, takt: 49, um: -24, v: 0.58);
  p.stimme('summen', linie: LinienArt.summen, pegel: -23, hall: 0.24, lage: 0.12, locker: 0.02).spiele(ende, takt: 49, um: -12, v: 0.5);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.1, locker: 0.006)
    ..spiele(bass, v: 0.44)
    ..spiele('B1:1.9 F#2:.9 r:.2 | r:1 F2:1.9 r:.1 | A#1:1.9 E2:.9 r:.2 | r:1 F#2:1.9 r:.1 | E2:1.9 B1:.9 r:.2 | r:1 G2:1.9 r:.1 | F#2:1.9 C#2:.9 r:.2 | r:1 F#2:1.9 r:.1 | '
        'B1:1.9 F#2:.9 r:.2 | r:1 D2:1.9 r:.1 | E2:1.9 B1:.9 r:.2 | r:1 G2:1.9 r:.1 | F#2:1.9 B1:.9 r:.2 | r:1 D2:1.9 r:.1 | A1:1.9 E2:.9 r:.2 | A2:1 r:2 |', takt: 17, v: 0.4)
    ..spiele('G2:.7 D3:.7@.4 r:1.6 | D2:.7 A2:.7@.4 r:1.6 | G2:.7 D3:.7@.4 r:1.6 | C3:.7 G2:.7@.4 r:1.6 | A2:.7 E2:.7@.4 r:1.6 | D3:.7 A2:.7@.4 r:1.6 | G2:.7 D3:.7@.4 r:1.6 | G2:.7 r:2.3 | '
        'G2:.7 D3:.7@.4 r:1.6 | E2:.7 B2:.7@.4 r:1.6 | A2:.7 E2:.7@.4 r:1.6 | C3:.7 G2:.7@.4 r:1.6 | D3:.7 B2:.7@.4 r:1.6 | D2:.7 A2:.7@.4 r:1.6 | G2:.7 D3:.7@.4 r:1.6 | A2:.7 r:2.3 |', takt: 33, v: 0.54)
    ..spiele('D2:.9 r:2.1 | D3:.9 r:2.1 | G2:.9 r:2.1 | G2:.9 r:2.1 | A2:.9 r:2.1 | A2:.9 r:2.1 | D2:.9 r:2.1 | A2:.9 r:2.1 |', takt: 49, v: 0.5);
  p.stimme('zupfer', klang: pizzicato, pegel: -25.5, hall: 0.2, lage: 0.28, locker: 0.006)
    ..begleite(zartHarmonie, const ['1:.5@.4 2:.5@.36', '1:.5@.4 2:.5@.36', '1:.5@.4 2:.5@.36', '1:.5@.4 2:.5@.36', '1:.5@.4 2:.5@.36', '1:.5@.4 2:.5@.36', '1:.5@.4 2:.5@.36', '1:.5@.3'], v: 0.4)
    ..begleite(markt, const ['1:.4@.44 2:.4@.4'], takt: 33, v: 0.44)
    ..begleite(schluss, const ['1:.5@.44 2:.5@.4'], takt: 49, v: 0.44);
  p.stimme('kreisel', klang: harmonium, pegel: -28.5, hall: 0.3, lage: -0.2, locker: 0.02).begleite(schwindel, const ['0:1.9@.4', '1:1.9@.4'], takt: 17, v: 0.38);
  // Eine Gurke, frisch vom Markt.
  p.stimme('mandoline', klang: mandoline, pegel: -22.5, hall: 0.2, lage: -0.25, locker: 0.006).spiele(
      'D5:.5 G5:.5 B5:1 A5:.5 G5:.5 | F#5:.5 A5:.5 D5:1.6 r:.4 | B4:.5 D5:.5 G5:1 F#5:.5 G5:.5 | E5:2.4 r:.6 | C5:.5 E5:.5 A5:1 G5:.5 E5:.5 | F#5:.5 D5:.5 C5:1.6 r:.4 | B4:.5 D5:.5 G5:1 D5:1 | B4:2.2 r:.8 | '
          'D5:.5 G5:.5 B5:1 A5:.5 G5:.5 | G#5:.5 B5:.5 E5:1.6 r:.4 | C5:.5 E5:.5 A5:1 B5:.5 C6:.5 | G5:2 Eb5:.8 r:.2 | D5:.5 G5:.5 B5:1 G5:1 | A5:.5 F#5:.5 C5:1.6 r:.4 | B4:.5 D5:.5 G5:1.6 r:.4 | r:3 |',
      takt: 33,
      v: 0.54);
  p.stimme('pfeifen', linie: LinienArt.pfeifen, pegel: -25.5, hall: 0.34, lage: 0.25, locker: 0.012)
      .spiele('G5:3 | A5:3 | B5:3 | G5:2.4 r:.6 | A5:3 | F#5:3 | G5:2.8 r:.2 | G5:2 r:1 | B5:3 | B5:3 | A5:3 | C6:2.6 r:.4 | B5:3 | A5:3 | G5:2.4 r:.6 | r:3 |', takt: 33, v: 0.4);
  // Knack.
  p.stimme('gurke', klang: schnipsen, pegel: -29, hall: 0.16, lage: 0.1, locker: 0).spiele('r:2 A4:.5@.7 r:.5 | r:21 | r:2 A4:.5@.8 r:.5 |', takt: 40);
  p.stimme('spachtel', klang: besenKreis, pegel: -29.5, hall: 0.12, lage: 0.35, locker: 0.01, kette: [() => Filter.hoch(1500)])
    ..muster('5..4..', takteJeMuster: 2, anzahl: 7)
    ..muster('5..4..', takt: 49, takteJeMuster: 2, anzahl: 4);
  // Die hohle Stelle im Marmor.
  p.stimme('hohl', klang: trommelDum, pegel: -27, hall: 0.24, lage: 0.35, locker: 0).spiele('A3:.5@.6 r:.5 A3:.5@.45 r:1.5 | r:21 | A3:.5@.6 r:.5 A3:.5@.45 r:1.5 |', takt: 8);

  // --- Spannung: Er schluckt ---
  p.stimme('schaben', klang: besenTipp, stamm: 'spannung', pegel: -30, hall: 0.1, lage: 0.4, locker: 0.003)
    ..muster('5.3.4.', anzahl: 16)
    ..muster('4..3..', takt: 17, anzahl: 16)
    ..muster('5.3.4.', takt: 33, anzahl: 24);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -25.5, hall: 0.08, locker: 0)
    ..muster('8.7...', anzahl: 16, dauer: 0.45)
    ..muster('8.7.8.', takt: 17, anzahl: 16, dauer: 0.4)
    ..muster('8.7...', takt: 33, anzahl: 24, dauer: 0.45);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -27.5, hall: 0.3, lage: -0.35)
    ..spiele('A4:3 | A4:3 | A4:3 | A4:3 | C#5:3 | C#5:3 | A4:3 | A4:2 r:1 | F#4:3 | A4:3 | G4:3 | G4:3 | A4:3 | C#5:3 | D5:3 | C#5:2 r:1 |', v: 0.36)
    ..spiele('D5:3 | D5:3 | C#5:3 | C#5:3 | E5:3 | E5:3 | C#5:3 | E5:3 | D5:3 | D5:3 | E5:3 | E5:3 | F#5:3 | F#5:3 | E5:3 | C#5:2 r:1 |', takt: 17, v: 0.46)
    ..spiele('A4:3 | C5:3 | B4:3 | Bb4:3 | A4:3 | C#5:3 | D5:3 | C#5:2.6 r:.4 |', takt: 49, v: 0.46);
  p.stimme('cello', linie: LinienArt.cello, stamm: 'spannung', pegel: -25.5, hall: 0.28, lage: 0.15, locker: 0.014)
      .spiele('G3:3 | A3:3 | B3:3 | C4:3 | A3:3 | F#3:3 | G3:3 | D3:2.6 r:.4 | G3:3 | G#3:3 | A3:3 | G3:3 | B3:3 | A3:3 | G3:3 | A3:2.6 r:.4 |', takt: 33, v: 0.42);
  return p;
}

/// Verhör „Vierzigmal kauen“ in g-Moll: Zwei Klaviere in zwei Zimmern sagen dasselbe, das zweite immer zwei Schläge später und
/// etwas leiser. Dann kommt der Bart ab, und einmal spielen sie zusammen.
Partitur verhoerPhilippa() {
  final p = Partitur(tempo: 100, zaehler: 4, takte: 40, raum: Raum.saal, samen: 929, glanz: 0.6);
  const kalt = 'G3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4 F#3+A3+C4 G3+Bb3+D4 F3+A3+C4 G3+C4+Eb4 F#3+A3+D4';
  const weich_ = 'G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 Ab3+C4+Eb4 G3+Bb3+Eb4 F3+Ab3+C4 F#3+A3+C4';
  const zusammen = 'G3+B3+D4 G3+B3+E4 E3+A3+C4 F#3+A3+C4 G3+B3+D4 G3+C4+E4 F#3+A3+C4 G3+B3+D4';
  const satz = ['D5:.5 G5:.5 Bb5:.9 r:.1', 'G5:.5 Eb5:.5 Bb4:.9 r:.1', 'C5:.5 Eb5:.5 G5:.9 r:.1', 'F#5:.5 C5:.5 A4:.9 r:.1', 'Bb4:.5 D5:.5 G5:.9 r:.1', 'A5:.5 F5:.5 C5:.9 r:.1', 'G5:.5 Eb5:.5 C5:.9 r:.1', 'D5:.5 A4:.5 F#4:.9 r:.1'];
  final vor = '${satz.map((t) => '$t r:2').join(' | ')} |', nach = '${satz.map((t) => 'r:2 $t').join(' | ')} |';
  const bass = 'G2:3 r:1 | Eb2:3 r:1 | C2:3 r:1 | D2:3 r:1 | G2:3 r:1 | F2:3 r:1 | C2:3 r:1 | D2:3 r:1 |';

  p.stimme('links', klang: cembalo, pegel: -22.5, hall: 0.2, lage: -0.55, locker: 0.004)
    ..spiele(vor, v: 0.5)
    ..spiele(vor, takt: 9, v: 0.54)
    ..spiele(vor, takt: 33, v: 0.46);
  p.stimme('rechts', klang: filzklavier, pegel: -24.5, hall: 0.4, lage: 0.55, locker: 0.006)
    ..spiele(nach, v: 0.42)
    ..spiele(nach, takt: 9, v: 0.44)
    ..spiele(nach, takt: 33, v: 0.38);
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.12, locker: 0.006)
    ..spiele(bass, v: 0.42)
    ..spiele(bass, takt: 9, v: 0.48)
    ..spiele('Eb2:3.4 r:.6 | Bb2:3.4 r:.6 | C3:3.4 r:.6 | G2:3.4 r:.6 | Ab2:3.4 r:.6 | G2:3.4 r:.6 | F2:3.4 r:.6 | D2:3 r:1 |', takt: 17, v: 0.4)
    ..spiele('G2:1.5 D2:.4 r:.1 G2:1 r:1 | E2:1.5 B1:.4 r:.1 E2:1 r:1 | A2:1.5 E2:.4 r:.1 A2:1 r:1 | D2:1.5 A2:.4 r:.1 D2:1 r:1 | G2:1.5 D2:.4 r:.1 G2:1 r:1 | C3:1.5 G2:.4 r:.1 C3:1 r:1 | D2:1.5 A2:.4 r:.1 D2:1 r:1 | G2:3 r:1 |', takt: 25, v: 0.5)
    ..spiele(bass, takt: 33, v: 0.42);
  // Kerzengerade, mit dem Bleistift hinter dem Ohr.
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.36, lage: 0.05, locker: 0.02)
    ..begleite(kalt, const ['0:3.8'], takt: 9, v: 0.32)
    ..begleite(weich_, const ['0:3.8'], takt: 17, v: 0.4)
    ..begleite(zusammen, const ['0:3.8'], takt: 25, v: 0.38);
  // Darunter ist niemand streng.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21.5, hall: 0.32, lage: -0.08, locker: 0.014)
      .spiele('Bb4:2 G4:1 Eb4:.9 r:.1 | F4:2 D4:1.6 r:.4 | Eb4:1 G4:1 C5:1.8 r:.2 | Bb4:3.2 r:.8 | C5:2 Ab4:1 Eb4:.9 r:.1 | G4:2 Bb4:1.6 r:.4 | Ab4:1 G4:.9 r:.1 F4:1.8 r:.2 | D4:2.6 r:1.4 |', takt: 17, v: 0.52);
  // Kein Echo mehr: beide auf einmal, eine Terz auseinander.
  p.stimme('zuzweit1', klang: cembalo, pegel: -24, hall: 0.22, lage: -0.3, locker: 0.004)
      .spiele('B4:.5 D5:.5 G5:1 D5:.5 B4:.5 G4:.9 r:.1 | B4:.5 E5:.5 G5:1 E5:.5 B4:.5 G4:.9 r:.1 | C5:.5 E5:.5 A5:1 E5:.5 C5:.5 A4:.9 r:.1 | A4:.5 D5:.5 F#5:1 D5:.5 C5:.5 A4:.9 r:.1 | '
          'B4:.5 D5:.5 G5:1 D5:.5 B4:.5 G4:.9 r:.1 | C5:.5 E5:.5 G5:1 E5:.5 C5:.5 G4:.9 r:.1 | F#4:.5 A4:.5 C5:1 A4:.5 F#4:.5 D4:.9 r:.1 | G4:2.4 r:1.6 |', takt: 25, v: 0.48);
  p.stimme('zuzweit2', klang: filzklavier, pegel: -23, hall: 0.28, lage: 0.3, locker: 0.005)
      .spiele('D5:.5 G5:.5 B5:1 G5:.5 D5:.5 B4:.9 r:.1 | E5:.5 G5:.5 B5:1 G5:.5 E5:.5 B4:.9 r:.1 | E5:.5 A5:.5 C6:1 A5:.5 E5:.5 C5:.9 r:.1 | D5:.5 F#5:.5 A5:1 F#5:.5 D5:.5 C5:.9 r:.1 | '
          'D5:.5 G5:.5 B5:1 G5:.5 D5:.5 B4:.9 r:.1 | E5:.5 G5:.5 C6:1 G5:.5 E5:.5 C5:.9 r:.1 | A4:.5 C5:.5 F#5:1 C5:.5 A4:.5 F#4:.9 r:.1 | B4:2.4 r:1.6 |', takt: 25, v: 0.5);
  p.stimme('geige', linie: LinienArt.geige, pegel: -25, hall: 0.36, lage: 0.15, locker: 0.014)
      .spiele('G5:3.6 r:.4 | G5:3.6 r:.4 | A5:3.6 r:.4 | F#5:3.6 r:.4 | G5:3.6 r:.4 | G5:3.6 r:.4 | F#5:3.6 r:.4 | G5:2.6 r:1.4 |', takt: 25, v: 0.38);

  // --- Spannung: Sie zählt mit, bis vierzig ---
  p.stimme('kauen', klang: randschlag, stamm: 'spannung', pegel: -30, hall: 0.12, lage: -0.45, locker: 0, streuung: 0.02)
    ..muster('5.4.4.4.', anzahl: 10)
    ..muster('5...4...', takt: 17, anzahl: 6)
    ..muster('5.4.4.4.', takt: 25, anzahl: 8)
    ..muster('5.4.4.4.', takt: 33, anzahl: 8);
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -25.5, hall: 0.08, locker: 0).muster('8..7....', anzahl: 40, dauer: 0.45);
  p.stimme('achtel', klang: staccato, stamm: 'spannung', pegel: -26, hall: 0.16, lage: 0.25, locker: 0.004)
    ..zerlege(kalt, '02120212', um: -12, v: 0.36)
    ..zerlege(kalt, '02120212', takt: 9, um: -12, v: 0.42)
    ..zerlege(weich_, '0...2...', takt: 17, um: -12, v: 0.34)
    ..zerlege(zusammen, '02120212', takt: 25, um: -12, v: 0.4)
    ..zerlege(kalt, '02120212', takt: 33, um: -12, v: 0.42);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -28, hall: 0.3, lage: -0.2)
    ..spiele('D5:4 | Eb5:4 | Eb5:4 | C5:4 | D5:4 | C5:4 | Eb5:4 | D5:3 r:1 |', takt: 9, v: 0.4)
    ..spiele('G4:4 | Bb4:4 | G4:4 | D5:4 | C5:4 | Bb4:4 | C5:4 | C5:3 r:1 |', takt: 17, v: 0.36)
    ..spiele('D5:4 | Eb5:4 | Eb5:4 | C5:4 | D5:4 | C5:4 | Eb5:4 | D5:3 r:1 |', takt: 33, v: 0.42);
  return p;
}

/// Verhör „Muss heizen“ in d-Moll: ein Kessel, ein Fagott, das in kurzen Sätzen redet, und ein Bindfaden. In der Mitte steht
/// alles still, sechzehn Schläge lang. Dann fällt die Nadel achtzehn Striche auf einmal, und erst danach wird es warm.
Partitur verhoerKaspar() {
  final p = Partitur(tempo: 72, zaehler: 4, takte: 32, raum: Raum.gewoelbe, samen: 937, glanz: 0.2);
  const akk = 'F3+A3+D4 F3+A3+D4 G3+Bb3+D4 G3+A3+C#4 F3+A3+D4 F3+Bb3+D4 G3+Bb3+E4 G3+A3+C#4';
  const warm = 'F3+A3+C4 E3+A3+C4 F3+A3+D4 F3+A3+C4 F3+Bb3+D4 F3+A3+C4 G3+Bb3+D4 E3+G3+C4';

  // Der Kessel atmet, schaufelt und brummt.
  p.stimme('kessel', klang: grossetrommel, pegel: -25, hall: 0.24, locker: 0.004)
    ..muster('7.....5.', anzahl: 13)
    ..muster('6.....4.', takt: 20, anzahl: 13);
  p.stimme('rohr', klang: heizrohr, pegel: -29, hall: 0.4, lage: 0.35, locker: 0.006)
    ..spiele('r:4 | r:3 D4:1@.5 | r:8 | r:4 | r:3 D4:1@.5 | r:4 | r:3 A3:1@.45 | r:4 | r:3 D4:1@.5 |')
    ..spiele('r:3 A3:1@.4 | r:8 | r:3 C4:1@.4 | r:12 | r:3 C4:1@.45 |', takt: 22);
  p.stimme('bass', klang: kontrabass, pegel: -22, hall: 0.14, locker: 0.008)
    ..spiele('D2:3.6 r:.4 | D2:3.6 r:.4 | G2:3.6 r:.4 | A2:3.6 r:.4 | D2:3.6 r:.4 | Bb1:3.6 r:.4 | G1:3.6 r:.4 | A1:3.6 r:.4 | D2:3.6 r:.4 | D2:3.6 r:.4 | G2:3.6 r:.4 | A2:3.6 r:.4 | D2:3 r:1 |', v: 0.44)
    ..spiele('F2:3.6 r:.4 | A1:3.6 r:.4 | D2:3.6 r:.4 | F2:3.6 r:.4 | Bb1:3.6 r:.4 | F2:3.6 r:.4 | G2:3.6 r:.4 | C2:3.6 r:.4 | F2:3.6 r:.4 | A1:3.6 r:.4 | D2:3.6 r:.4 | A1:3 r:1 |', takt: 21, v: 0.42);
  // Mehr sagt er nicht.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -19.5, hall: 0.24, lage: -0.12, locker: 0.012)
    ..spiele('r:2 D3:.5 F3:.5 A3:.7 r:.3 | r:4 | r:2 G3:.5 Bb3:.5 D4:.7 r:.3 | r:1 C#4:1 A3:1.6 r:.4 | r:2 D3:.5 F3:.5 A3:.7 r:.3 | r:4 | r:1 Bb3:.5 G3:.5 E3:1.6 r:.4 | A2:1 r:3 | '
        'r:2 D3:.5 F3:.5 A3:.7 r:.3 | r:4 | r:2 G3:.5 Bb3:.5 D4:.7 r:.3 | r:1 C#4:1 A3:.7 r:1.3 | D3:1 r:3 |', v: 0.54)
    ..spiele('r:1 C4:1 A3:1 F3:.9 r:.1 | E3:1 A3:1 C4:1.6 r:.4 | r:1 D4:1 C4:1 A3:.9 r:.1 | F3:3 r:1 | r:1 D4:1 Bb3:1 F3:.9 r:.1 | A3:1 C4:1 F3:1.6 r:.4 | r:1 D4:1 Bb3:.9 r:.1 G3:.9 r:.1 | E3:2 r:2 | r:1 C4:1 A3:1 F3:.9 r:.1 | E3:2 r:2 | D3:1 r:3 |', takt: 21, v: 0.48);
  // Ein Knopf an einem Faden.
  p.stimme('faden', klang: zwirn, pegel: -24.5, hall: 0.36, lage: 0.3, locker: 0.008)
    ..spiele('r:4 | r:1 A4:1 F4:1 r:1 | r:4 | r:4 | r:4 | r:1 D5:1 Bb4:1 r:1 | r:4 | r:2 E4:1 r:1 | r:4 | r:1 A4:1 F4:1 r:1 |', v: 0.42)
    // Im Stillstand hört man nur ihn und die Uhr.
    ..spiele('D5:1 r:3 | r:4 | r:2 A4:1 r:1 | r:4 | D5:1 r:3 |', takt: 14, v: 0.46);
  p.stimme('uhr', klang: uhrtick, pegel: -34, hall: 0.16, lage: 0.45, locker: 0, streuung: 0.02).muster('5.4.5.4.', takt: 14, anzahl: 5);
  // Achtzehn Striche auf einmal.
  p.stimme('nadel', klang: pizzicato, pegel: -22, hall: 0.24, lage: 0.2, locker: 0.004)
      .spiele('D6:.25 C6:.25 Bb5:.25 A5:.25 G5:.25 F5:.25 E5:.25 D5:.25 C5:.25 Bb4:.25 A4:.25 G4:.25 F4:.25 E4:.25 D4:.25 C4:.25 | Bb3:.25 A3:.25 F3:1 r:2.5 |', takt: 19, v: 0.5);
  // Seit zwanzig Jahren rutscht er ein Stück.
  p.stimme('warm', klang: gedaempfteStreicher, pegel: -26.5, hall: 0.4, lage: 0.05, locker: 0.025).begleite('$warm F3+A3+C4 E3+A3+C4 F3+A3+D4', const ['0:3.9'], takt: 21, v: 0.42);
  p.stimme('cello', linie: LinienArt.cello, pegel: -23.5, hall: 0.38, lage: -0.3, locker: 0.02)
      .spiele('F4:3 E4:.9 r:.1 | C4:3.6 r:.4 | D4:3 F4:.9 r:.1 | C4:3.6 r:.4 | D4:3 Bb3:.9 r:.1 | A3:3.6 r:.4 | Bb3:3 D4:.9 r:.1 | C4:3.4 r:.6 | F4:3 E4:.9 r:.1 | C4:3.6 r:.4 | A3:3 r:1 |', takt: 21, v: 0.4);

  // --- Spannung: Der Druck ---
  p.stimme('herz', klang: herzschlag, stamm: 'spannung', pegel: -24.5, hall: 0.1, locker: 0)
    ..muster('8.7.....', anzahl: 13, dauer: 0.5)
    ..muster('8.7.....', takt: 14, anzahl: 5, dauer: 0.5)
    ..muster('8.7.....', takt: 21, anzahl: 12, dauer: 0.5);
  p.stimme('dampf', klang: beckenwirbel, stamm: 'spannung', pegel: -36, hall: 0.3, lage: -0.3).spiele('A4:4@.5 | r:12 | A4:4@.55 | r:12 | A4:4@.6 |', takt: 4);
  p.stimme('zitter', klang: zitterstreicher, stamm: 'spannung', pegel: -26.5, hall: 0.34, lage: -0.35)
    ..spiele('A4:4 | A4:4 | Bb4:4 | A4:4 | A4:4 | Bb4:4 | Bb4:4 | A4:4 | D5:4 | D5:4 | D5:4 | C#5:4 | D5:4 | D5:4 | D5:4 | D5:4 | D5:4 | D5:3 r:1 |', v: 0.38)
    ..spiele('A4:4 | A4:4 | A4:4 | A4:4 | Bb4:4 | A4:4 | G4:4 | G4:4 | A4:4 | A4:4 | A4:4 | A4:3 r:1 |', takt: 21, v: 0.32);
  p.stimme('kohle', klang: staccato, stamm: 'spannung', pegel: -27, hall: 0.18, lage: 0.15, locker: 0.006)
    ..zerlege('$akk ${akk.split(' ').take(4).join(' ')}', '0.0.0.0.', um: -12, v: 0.38)
    ..zerlege(warm, '0...0...', takt: 21, um: -12, v: 0.3);
  return p;
}

/// „Filzschuhe“: Balduin Nachtigall geht um zwei Uhr seine Runde und singt, damit ihn die Dunkelheit kommen hört. Hinter ihm
/// trippelt etwas auf vier kleinen Füßen und bleibt stehen, wenn er stehen bleibt. In der Mitte werden aus seinen Ängsten Sterne.
Partitur zartRunde() {
  final p = Partitur(tempo: 92, zaehler: 4, takte: 48, raum: Raum.gewoelbe, samen: 941, glanz: 0.6);
  const akk = 'F3+Bb3+D4 G3+Bb3+D4 G3+C4+Eb4 F3+A3+C4 G3+Bb3+D4 G3+C4+Eb4 Eb3+F3+A3+C4 F3+Bb3+D4';
  const dunkel = 'G3+Bb3+D4 G3+C4+Eb4 F#3+A3+C4 G3+Bb3+D4 G3+Bb3+Eb4 G3+C4+Eb4 F#3+A3+D4 F3+A3+C4';
  const sterne = 'G3+Bb3+Eb4 F3+Bb3+D4 G3+C4+Eb4 G3+Bb3+D4 Ab3+C4+Eb4 G3+Bb3+Eb4 G3+C4+Eb4 F3+A3+C4';
  const lied = 'D4:1 F4:1 Bb4:1.8 r:.2 | G4:1 F4:1 D4:1.7 r:.3 | Eb4:1 G4:1 C5:1.8 r:.2 | A4:1 G4:1 F4:1.7 r:.3 | Bb4:1 A4:.5 G4:.5 D4:1.8 r:.2 | Eb4:1 D4:1 C4:1.7 r:.3 | F4:1 G4:1 A4:1 C5:.9 r:.1 | Bb4:2.6 r:1.4 |';
  const schritt = 'Bb2:.6 r:1.4 F2:.6 r:1.4 | G2:.6 r:1.4 D2:.6 r:1.4 | C3:.6 r:1.4 G2:.6 r:1.4 | F2:.6 r:1.4 C3:.6 r:1.4 | G2:.6 r:1.4 D2:.6 r:1.4 | C3:.6 r:1.4 Eb2:.6 r:1.4 | F2:.6 r:1.4 A2:.6 r:1.4 | Bb2:.6 r:3.4 |';

  p.stimme('summen', linie: LinienArt.summen, pegel: -20.5, hall: 0.3, lage: -0.1, locker: 0.02)
    ..spiele(lied, takt: 5, v: 0.56)
    ..spiele(lied, takt: 37, v: 0.58);
  p.stimme('schritte', klang: kontrabass, pegel: -22.5, hall: 0.16, locker: 0.012)
    ..spiele('Bb2:.6 r:1.4 F2:.6 r:1.4 | Bb2:.6 r:1.4 F2:.6 r:1.4 | Bb2:.6 r:1.4 F2:.6 r:1.4 | Bb2:.6 r:1.4 F2:.6 r:1.4 |', v: 0.44)
    ..spiele(schritt, takt: 5, v: 0.5)
    ..spiele('G2:.6 r:1.4 D2:.6 r:1.4 | C3:.6 r:1.4 G2:.6 r:1.4 | D3:.6 r:1.4 A2:.6 r:1.4 | G2:.6 r:3.4 | Eb2:.6 r:1.4 Bb2:.6 r:1.4 | C3:.6 r:1.4 G2:.6 r:1.4 | D3:.6 r:1.4 A2:.6 r:1.4 | F2:.6 r:3.4 |', takt: 13, v: 0.5)
    ..spiele('Eb2:3.6 r:.4 | Bb2:3.6 r:.4 | C3:3.6 r:.4 | G2:3.6 r:.4 | Ab2:3.6 r:.4 | G2:3.6 r:.4 | C3:3.6 r:.4 | F2:3.6 r:.4 |', takt: 21, v: 0.36)
    ..spiele(schritt, takt: 29, v: 0.48)
    ..spiele(schritt, takt: 37, v: 0.52)
    ..spiele('Bb2:.6 r:1.4 F2:.6 r:1.4 | Bb2:.6 r:3.4 | r:4 | r:4 |', takt: 45, v: 0.42);
  // Vier kleine Löffel auf Stein, immer einen halben Schlag zu spät.
  p.stimme('trippeln', klang: xylophon, pegel: -32.5, hall: 0.34, lage: 0.5, locker: 0.012)
    ..spiele('r:16 | r:.5 F5:.25 F5:.25 D5:.25 D5:.25 r:2.5 | r:4 | r:.5 G5:.25 G5:.25 Eb5:.25 Eb5:.25 r:2.5 | r:4 | r:.5 G5:.25 G5:.25 D5:.25 D5:.25 r:2.5 | r:4 | r:.5 F5:.25 F5:.25 C5:.25 C5:.25 r:2.5 | r:2 F5:.25 F5:.25 D5:.25 D5:.25 r:1 |', v: 0.36)
    ..spiele('r:.5 F5:.25 F5:.25 D5:.25 D5:.25 r:.5 F5:.25 F5:.25 D5:.25 D5:.25 r:1 | r:4 | r:.5 G5:.25 G5:.25 Eb5:.25 Eb5:.25 r:.5 G5:.25 G5:.25 Eb5:.25 Eb5:.25 r:1 | r:4 | r:.5 G5:.25 G5:.25 D5:.25 D5:.25 r:2.5 | r:4 | r:.5 F5:.25 F5:.25 C5:.25 C5:.25 r:2.5 | r:2 F5:.25 F5:.25 D5:.25 D5:.25 r:1 |',
        takt: 29, v: 0.4)
    ..spiele('r:4 | r:2 F5:.25 F5:.25 D5:.25 D5:.25 r:1 | r:4 | r:1 F5:.25 F5:.25 r:2.5 |', takt: 45, v: 0.32);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23, hall: 0.24, lage: 0.15, locker: 0.012)
    ..spiele('r:2 F3:.5 G3:.5 A3:.7 r:.3 | Bb3:1 r:3 | r:4 | r:2 F3:.5 G3:.5 A3:.7 r:.3 |', v: 0.42)
    // Um die Ecke. Da hängt nur ein Mantel.
    ..spiele('G3:1 Bb3:1 F#3:.9@.7 r:1.1 | D4:2.4 r:1.6 | A3:1 C4:1 Eb4:.9 r:1.1 | D4:1.6 r:2.4 | G3:1 Bb3:1 Eb4:.9 r:1.1 | C4:2.4 r:1.6 | A3:1 D4:1 F#3:.9 r:1.1 | F3:1 r:3 |', takt: 13, v: 0.5)
    ..spiele(lied, takt: 29, um: -12, v: 0.46);
  p.stimme('zupfer', klang: pizzicato, pegel: -26, hall: 0.24, lage: -0.35, locker: 0.006)
    ..begleite(akk, const ['1:.4@.36 3:.4@.36'], takt: 5, v: 0.4)
    ..begleite(dunkel, const ['1:.4@.4 3:.4@.4', '1:.4@.4 2.5:.3@.3 3:.4@.4'], takt: 13, v: 0.42)
    ..begleite(akk, const ['1:.4@.4 3:.4@.4'], takt: 29, v: 0.42)
    ..begleite(akk, const ['1:.4@.4 3:.4@.4'], takt: 37, v: 0.44);
  // Jede Angst hat ein Loch in den Papierstreifen gemacht. Vor der Laterne sind es Sterne.
  p.stimme('sterne', klang: celesta, pegel: -24.5, hall: 0.5, lage: 0.2, locker: 0.01)
    ..zerlege(sterne, '0.1.2.4.', takt: 21, um: 12, v: 0.4)
    ..spiele('r:3 Bb6:1 | r:3 F6:1 | r:3 G6:1 | r:3 D6:1 | r:3 Eb6:1 | r:3 Bb5:1 | r:3 C6:1 | r:3 F6:1 |', takt: 21, v: 0.3);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27.5, hall: 0.44, lage: 0.05, locker: 0.025)
    ..begleite(sterne, const ['0:3.9'], takt: 21, v: 0.4)
    ..begleite(akk.replaceFirst('Eb4 Eb3', 'G4 Eb3'), const ['0:3.8'], takt: 37, v: 0.34);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -23.5, hall: 0.4, lage: -0.2, locker: 0.014)
    ..spiele('G4:3 Bb4:.9 r:.1 | F4:3.4 r:.6 | Eb4:2 G4:1.8 r:.2 | D4:3.4 r:.6 | C5:3 Bb4:.9 r:.1 | G4:3.4 r:.6 | C5:2 G4:1.8 r:.2 | A4:3.2 r:.8 |', takt: 21, v: 0.44)
    ..spiele('Bb4:3.6 r:.4 | D5:3.4 r:.6 | C5:3.6 r:.4 | C5:3.4 r:.6 | D5:3.6 r:.4 | C5:3.4 r:.6 | A4:3.6 r:.4 | D5:2.6 r:1.4 |', takt: 37, v: 0.32);
  // Filz auf Stein.
  p.stimme('filz', klang: besenTipp, pegel: -32, hall: 0.12, lage: -0.05, locker: 0.012)
    ..muster('5...4...', anzahl: 20)
    ..muster('5...4...', takt: 29, anzahl: 17);
  p.stimme('schluessel', klang: schellen, pegel: -37, hall: 0.2, lage: -0.25, locker: 0.02).muster('4...............', takteJeMuster: 2, anzahl: 10);
  // Zweimal klopfen heißt: Alles gut.
  p.stimme('klopfen', klang: trommelDum, pegel: -28, hall: 0.3, lage: 0.35, locker: 0).spiele('r:1 D3:.5@.6 r:.5 D3:.5@.6 r:1.5 | r:124 | r:1 D3:.5@.5 r:.5 D3:.5@.5 r:1.5 |', takt: 12);
  return p;
}

/// „Für eine Stunde“: ein langsamer Walzer aus zwei Hälften. Das Klavier fängt jeden Satz an, die Celesta bringt ihn zu Ende.
/// Man kann ihn in der Mitte durchbrechen und hat danach zwei ganze Stücke.
Partitur zartStunde() {
  final p = Partitur(tempo: 88, zaehler: 3, takte: 56, raum: Raum.saal, samen: 947, glanz: 0.6);
  const akk = 'F#3+A3+D4 E3+A3+C#4 F#3+B3+D4 F#3+A3+C#4 G3+B3+D4 F#3+A3+D4 G3+B3+E4 G3+A3+C#4 F#3+A3+D4 F#3+A3+C4 G3+B3+D4 G3+Bb3+D4 F#3+A3+D4 G3+A3+C#4 F#3+A3+D4 F#3+A3+D4';
  const bass = 'D2:2.6 r:.4 | C#2:2.6 r:.4 | B1:2.6 r:.4 | F#2:2.6 r:.4 | G2:2.6 r:.4 | F#2:2.6 r:.4 | E2:2.6 r:.4 | A2:2.6 r:.4 | D2:2.6 r:.4 | D3:2.6 r:.4 | G2:2.6 r:.4 | G2:2.6 r:.4 | A2:2.6 r:.4 | A1:2.6 r:.4 | D2:2.6 r:.4 | D2:1.6 r:1.4 |';
  const eins = 'F#4:2 A4:.9 r:.1 | E5:2 C#5:.9 r:.1 | D5:2 B4:.9 r:.1 | A4:2.6 r:.4 |', zwei = 'B4:2 D5:.9 r:.1 | A5:2 F#5:.9 r:.1 | G5:2 E5:.9 r:.1 | C#5:2.6 r:.4 |';
  const drei = 'D5:2 A4:.9 r:.1 | F#5:2 C5:.9 r:.1 | B4:2 G4:.9 r:.1 | Bb4:2.6 r:.4 |', vier = 'A4:1 D5:1 F#5:.9 r:.1 | E5:1 C#5:1 A4:.9 r:.1 | D5:2.6 r:.4 | r:3 |';
  const pause = 'r:12 |';
  // Unter dem Motiv macht die Begleitung den Reibetönen Platz.
  final moll = zartMollHarmonie.split(' ');
  moll[0] = 'F#3+D4+F#4';
  moll[6] = 'F#3+B3+F#4';
  final ernst = moll.join(' ');

  p.stimme('klavier', klang: filzklavier, pegel: -20.5, hall: 0.3, lage: -0.3, locker: 0.014)
    ..spiele('$eins $pause $drei $pause', v: 0.46)
    ..begleite(akk, const ['0:2.8@.26'], v: 0.28, um: -12)
    ..spiele('$eins $zwei $drei $vier', takt: 41, v: 0.5)
    ..begleite(akk, const ['0:2.8@.3'], takt: 41, um: -12, v: 0.3);
  p.stimme('celesta', klang: celesta, pegel: -22, hall: 0.42, lage: 0.3, locker: 0.012)
    ..spiele('$pause $zwei $pause $vier', v: 0.44)
    ..spiele('$eins $zwei $drei $vier', takt: 41, um: 12, v: 0.34);
  p.stimme('harfe', klang: harfe, pegel: -26, hall: 0.34, lage: 0.15, locker: 0.01)
    ..begleite(akk, const ['1:.9@.34 2:.9@.3'], v: 0.36)
    ..begleite(ernst, const ['1:.9@.38 2:.9@.34'], takt: 17, v: 0.4)
    ..zerlege(akk, '012321', takt: 41, v: 0.36);
  p.stimme('bass', klang: bassStreicher, pegel: -26, hall: 0.24, locker: 0.02)
    ..spiele(bass, v: 0.3)
    ..spiele('B1:2.8 r:.2 | B1:2.8 r:.2 | F#2:2.8 r:.2 | F#2:2.8 r:.2 | C#2:2.8 r:.2 | E2:2.8 r:.2 | D2:2.8 r:.2 | B1:2.8 r:.2 | E2:2.8 r:.2 | E2:2.8 r:.2 | D2:2.8 r:.2 | B1:2.8 r:.2 | C#2:2.8 r:.2 | G#1:2.8 r:.2 | F#2:2.8 r:.2 | A1:2.8 r:.2 |', takt: 17, v: 0.38)
    ..spiele(bass, takt: 41, v: 0.4);
  // Das Motiv aller Akten, ein letztes Mal, und diesmal hört es niemand allein.
  p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.38, lage: -0.15, locker: 0.02).spiele(
      'B3:1 D4:1 A#3:.9@.8 r:.1 | F#3:2.6 r:.4 | C#4:1 E4:1 A#3:.9 r:.1 | F#3:2.6 r:.4 | A#3:1 C#4:1 E4:.9 r:.1 | E4:2 C#4:.9 r:.1 | D4:1 C#4:1 B3:.9 r:.1 | F#3:2.6 r:.4 | '
          'G3:1 B3:1 E4:.9 r:.1 | G4:2.6 r:.4 | F#4:1 D4:1 B3:.9 r:.1 | F#3:2.6 r:.4 | B3:1 C#4:1 F4:.9 r:.1 | B3:2.6 r:.4 | A#3:1 C#4:1 F#4:.9 r:.1 | E4:1 C#4:1 A3:.8 r:.2 |',
      takt: 17,
      v: 0.5);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.42, lage: 0.05, locker: 0.025)
    ..begleite(ernst, const ['0:2.9'], takt: 17, v: 0.4)
    ..begleite('G3+B3+D4 G3+B3+D4 F#3+A3+D4 F#3+B3+D4 G3+B3+E4 G3+Bb3+E4 G3+A3+C#4 G3+A3+C#4', const ['0:2.9'], takt: 33, v: 0.42)
    ..begleite(akk, const ['0:2.9'], takt: 41, v: 0.44);
  p.stimme('geige', linie: LinienArt.geige, pegel: -23.5, hall: 0.4, lage: 0.2, locker: 0.016)
    ..spiele('B4:2 D5:.9 r:.1 | G5:2.6 r:.4 | F#5:2 D5:.9 r:.1 | B4:2.6 r:.4 | E5:2 G5:.9 r:.1 | Bb5:2 G5:.9 r:.1 | A5:2.8 r:.2 | E5:2 C#5:.9 r:.1 |', takt: 33, v: 0.48)
    ..spiele('$eins $zwei $drei $vier', takt: 41, um: 12, v: 0.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -24.5, hall: 0.34, lage: -0.25, locker: 0.014)
    ..spiele('G4:2.8 r:.2 | B4:2.8 r:.2 | A4:2.8 r:.2 | F#4:2.8 r:.2 | G4:2.8 r:.2 | G4:2.8 r:.2 | A4:2.8 r:.2 | A4:2.6 r:.4 |', takt: 33, v: 0.38)
    ..spiele('D4:2.8 r:.2 | C#4:2.8 r:.2 | F#4:2.8 r:.2 | F#4:2.8 r:.2 | G4:2.8 r:.2 | F#4:2.8 r:.2 | E4:2.8 r:.2 | E4:2.6 r:.4 | F#4:2.8 r:.2 | F#4:2.8 r:.2 | G4:2.8 r:.2 | G4:2.8 r:.2 | F#4:2.8 r:.2 | G4:2.8 r:.2 | F#4:2.6 r:.4 | r:3 |', takt: 41, v: 0.36);
  // Schnee, und die Uhr im Flur.
  p.stimme('uhr', klang: uhrtick, pegel: -38, hall: 0.3, lage: 0.4, locker: 0, streuung: 0.02).muster('4..3..', takt: 1, anzahl: 16);
  return p;
}

/// „Klonk“: Zuerst sagt nur einer etwas, tief unten im Haus. Dann antwortet ein Rohr, dann noch eins, und als sie sich einig
/// sind, kommen acht dazu, einer nach dem anderen. In der Mitte sind nur noch zwei auf der Bank. Den letzten Ton hat wieder er.
Partitur zartKlonk() {
  final p = Partitur(tempo: 104, zaehler: 3, takte: 64, raum: Raum.saal, samen: 953, glanz: 0.8);
  const a = 'F#3+A3+D4 F#3+B3+D4 G3+B3+D4 G3+A3+C#4 F#3+A3+D4 G3+B3+E4 G3+A3+C#4 F#3+A3+D4';
  const b = 'G3+B3+D4 F#3+A3+D4 G3+B3+E4 F#3+B3+D4 G3+B3+D4 F#3+A3+D4 G#3+B3+E4 G3+A3+C#4';
  const bassA = 'D3:1 r:2 | B2:1 r:2 | G2:1 r:2 | A2:1 r:2 | F#2:1 r:2 | E2:1 r:2 | A2:1 r:2 | D3:1 r:2 |';
  const bassB = 'G2:1 r:2 | F#2:1 r:2 | E2:1 r:2 | B2:1 r:2 | G2:1 r:2 | F#2:1 r:2 | E2:1 r:2 | A2:1 r:2 |';
  // Die Rohre reden in Dreiern, und jedes hat seinen eigenen Ton.
  const rohrA = 'D3:1 A3:1 D4:1 | B3:1 r:1 D4:1 | D3:1 G3:1 B3:1 | A3:1 r:1 C#4:1 | D3:1 A3:1 F#3:1 | E3:1 r:1 B3:1 | A3:1 C#4:1 A3:1 | D4:1 r:2 |';
  const rohrB = 'G3:1 r:1 D4:1 | F#3:1 r:1 A3:1 | E3:1 r:1 B3:1 | F#3:1 r:1 B3:1 | G3:1 r:1 D4:1 | F#3:1 r:1 A3:1 | E3:1 r:1 B3:1 | A3:1 r:2 |';
  const lied = 'A4:1 D5:1 F#5:1 | F#5:2 D5:.9 r:.1 | B4:1 D5:1 G5:1 | E5:2.6 r:.4 | F#5:1 A5:1 F#5:1 | G5:2 E5:.9 r:.1 | C#5:1 E5:1 A4:1 | D5:2.6 r:.4 |';
  const bank = 'B4:2 D5:.9 r:.1 | A4:2.6 r:.4 | G4:1 B4:1 E5:1 | D5:2.6 r:.4 | G5:2 B5:.9 r:.1 | A5:2 F#5:.9 r:.1 | E5:1 G#4:1 B4:1 | A4:2.6 r:.4 |';
  const neben = 'D4:2.8 r:.2 | F#4:2.8 r:.2 | G4:2.8 r:.2 | A4:2.6 r:.4 | A4:2.8 r:.2 | B4:2.8 r:.2 | G4:2.8 r:.2 | F#4:2.6 r:.4 |';

  final rohr = p.stimme('rohr', klang: heizrohr, pegel: -19.5, hall: 0.42, lage: -0.25, locker: 0.012);
  rohr
    ..spiele('D3:1 r:2 | r:3 | r:3 | r:1 D3:1 r:1 | r:3 | D3:1 r:2 | D3:1 r:1 A3:1 | D3:1 r:2 |', v: 0.62)
    ..spiele(rohrA, takt: 9, v: 0.5)
    ..spiele(rohrA, takt: 17, v: 0.46)
    ..spiele(rohrB, takt: 25, v: 0.42)
    ..spiele(rohrA, takt: 33, v: 0.48)
    ..spiele('G3:1 r:2 | r:3 | E3:1 r:2 | r:3 | G3:1 r:2 | r:3 | E3:1 r:2 | A3:1 r:2 |', takt: 41, v: 0.34)
    ..spiele(rohrA, takt: 49, v: 0.52)
    ..spiele('D3:1 A3:1 D4:1 | B3:1 r:2 | G3:1 r:2 | r:3 | A3:1 r:2 | r:3 | r:3 | D3:1 r:2 |', takt: 57, v: 0.5);
  // Hinter der Wand antwortet es.
  p.stimme('wand', klang: heizrohr, pegel: -25, hall: 0.6, lage: 0.55, locker: 0.016)
    ..spiele('r:3 | r:3 | r:3 | r:3 | r:1 A3:1 r:1 | r:3 | r:3 | r:1 A3:1 D4:1 |', v: 0.5)
    ..spiele('r:3 | r:1 F#4:1 r:1 | r:3 | r:1 E4:1 r:1 | r:3 | r:1 G4:1 r:1 | r:3 | r:1 F#4:1 A4:1 |', takt: 9, v: 0.44)
    ..spiele('r:3 | r:1 F#4:1 r:1 | r:3 | r:1 E4:1 r:1 | r:3 | r:1 G4:1 r:1 | r:3 | r:1 F#4:1 A4:1 |', takt: 33, v: 0.42)
    ..spiele('r:3 | r:1 F#4:1 r:1 | r:3 | r:1 E4:1 r:1 | r:3 | r:1 G4:1 r:1 | r:3 | r:1 F#4:1 A4:1 |', takt: 49, v: 0.42)
    ..spiele('r:3 | r:1 F#4:1 r:1 | r:3 | r:1 E4:1 r:1 | r:3 | r:1 A3:1 r:1 | r:3 | r:3 |', takt: 57, v: 0.38);
  // Der Kessel selbst: warm und rund, unter allem.
  p.stimme('kessel', klang: trommelDum, pegel: -29, hall: 0.3, lage: 0, locker: 0.006)
    ..muster('5.....', takt: 9, anzahl: 32)
    ..muster('5.....', takt: 49, anzahl: 10);
  // Kaspar zuerst: Er hat ihn ja auch gefragt.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.24, lage: 0.05, locker: 0.012)
    ..spiele(lied, takt: 9, um: -12, v: 0.52)
    ..spiele('G3:2.6 r:.4 | r:3 | E3:2.6 r:.4 | r:3 | G3:2.6 r:.4 | r:3 | B3:1 G#3:1 E3:.9 r:.1 | A3:1 C#4:1 A3:.8 r:.2 |', takt: 25, v: 0.4)
    ..spiele(bank, takt: 41, um: -12, v: 0.48)
    ..spiele('A3:1 D4:1 F#4:1 | F#4:2 D4:.9 r:.1 | B3:1 D4:1 G4:1 | E4:2.6 r:.4 | r:3 | r:3 | r:3 | r:3 |', takt: 57, v: 0.42);
  // Eugenie, abgezählt.
  p.stimme('zupfer', klang: pizzicato, pegel: -26, hall: 0.2, lage: -0.4, locker: 0.004)
    ..begleite(a, const ['1:.4@.4 2:.4@.36'], takt: 9, v: 0.36)
    ..begleite(a, const ['1:.4@.44 2:.4@.4'], takt: 17, v: 0.42)
    ..begleite(b, const ['1:.4@.4 2:.4@.36'], takt: 25, v: 0.4)
    ..begleite(a, const ['1:.4@.46 2:.4@.42'], takt: 33, v: 0.46)
    ..begleite(a, const ['1:.4@.48 2:.4@.44'], takt: 49, v: 0.48);
  // Valentin im Dreivierteltakt.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.26, lage: -0.15, locker: 0.01)
    ..spiele(lied, takt: 17, v: 0.52)
    ..spiele(neben, takt: 33, v: 0.42)
    ..spiele(lied, takt: 49, v: 0.5);
  // Finchen: Jedes davon ist ein Ausrufezeichen.
  p.stimme('finchen', klang: xylophon, pegel: -29, hall: 0.3, lage: 0.5, locker: 0.006)
    ..spiele('r:3 | r:2 F#5:.5 A5:.5 | D6:.5 r:2.5 | r:2 E5:.5 A5:.5 | C#6:.5 r:2.5 | r:2 G5:.5 B5:.5 | E6:.5 r:2.5 | r:1 D6:.5 r:.5 D6:.5 r:.5 |', takt: 17, v: 0.4)
    ..spiele('r:3 | r:2 F#5:.5 A5:.5 | D6:.5 r:2.5 | r:2 E5:.5 A5:.5 | C#6:.5 r:2.5 | r:2 G5:.5 B5:.5 | E6:.5 r:2.5 | r:1 D6:.5 r:.5 D6:.5 r:.5 |', takt: 49, v: 0.4);
  // Florentin war wirklich in Paris.
  p.stimme('akkordeon', klang: akkordeon, pegel: -28, hall: 0.24, lage: 0.35, locker: 0.012)
    ..begleite(b, const ['0:2.8@.36'], takt: 25, v: 0.38)
    ..begleite(a, const ['0:.9@.44 1:.8@.36 2:.8@.34'], takt: 33, v: 0.4)
    ..begleite(a, const ['0:.9@.48 1:.8@.4 2:.8@.38'], takt: 49, v: 0.44);
  // Philippa, ohne Handschuhe.
  p.stimme('geige', linie: LinienArt.geige, pegel: -22.5, hall: 0.34, lage: 0.2, locker: 0.014)
    ..spiele(bank, takt: 25, v: 0.5)
    ..spiele(lied, takt: 33, um: 12, v: 0.4)
    ..spiele(lied, takt: 49, um: 12, v: 0.42);
  // Rosalie und Balduin: Sie malt, er summt, damit ihn einer kommen hört.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.36, lage: 0.3, locker: 0.012)
    ..spiele('G4:2.8 r:.2 | F#4:2.8 r:.2 | E4:2.8 r:.2 | F#4:2.8 r:.2 | D5:2.8 r:.2 | D5:2.8 r:.2 | B4:2.8 r:.2 | C#5:2.6 r:.4 |', takt: 25, v: 0.38)
    ..spiele(neben, takt: 49, um: 12, v: 0.36);
  p.stimme('summen', linie: LinienArt.summen, pegel: -23, hall: 0.32, lage: -0.3, locker: 0.02)
    ..spiele(lied, takt: 33, um: -12, v: 0.5)
    ..spiele(lied, takt: 49, um: -12, v: 0.5);
  // Zwei auf der Bank.
  p.stimme('celesta', klang: celesta, pegel: -25, hall: 0.46, lage: 0.35, locker: 0.012)
    ..spiele('r:2 G5:1 | F#5:2 D5:1 | r:2 E5:1 | B5:2 F#5:1 | r:2 D6:1 | A5:2 F#5:1 | r:2 E5:1 | C#5:2 A5:1 |', takt: 41, v: 0.4)
    ..spiele('r:3 | r:3 | r:3 | r:3 | F#5:1 A5:1 F#5:1 | G5:2 E5:1 | C#5:1 E5:1 A4:1 | r:3 |', takt: 57, v: 0.34);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4, lage: 0, locker: 0.025)
    ..begleite(b, const ['0:2.9'], takt: 41, v: 0.4)
    ..begleite(a, const ['0:2.9'], takt: 49, v: 0.4);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12, locker: 0.006)
    ..spiele(bassA, takt: 17, v: 0.46)
    ..spiele(bassB, takt: 25, v: 0.46)
    ..spiele(bassA, takt: 33, v: 0.52)
    ..spiele(bassB.replaceAll(':1 r:2', ':2.6 r:.4'), takt: 41, v: 0.32)
    ..spiele(bassA, takt: 49, v: 0.56);
  return p;
}
