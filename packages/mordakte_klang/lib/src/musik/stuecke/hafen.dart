import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Der dritte April am Hafen. Alle Melodien sind für dieses Spiel geschrieben.

/// „Frühstück auf dem Wasser“, D-Dur, sechs Achtel: Eine Barkasse schaukelt mit
/// einem gedeckten Tisch davon. Dann geht das Wasser weg, Ton für Ton, bis sie
/// auf Grund sitzt. Mit der Flut kommt die Melodie zurück, rückwärts, denn so
/// fährt sie heim. Erst am Ponton dreht sie sich wieder um.
Partitur fruehstueck() {
  final p = Partitur(tempo: 178, zaehler: 6, takte: 56, raum: Raum.saal, samen: 1961, glanz: 0.8);
  const weise = 'F#4:3 A4:2 D5:1 | C#5:2 B4:1 A4:3 | B4:2 C#5:1 D5:2 E5:1 | F#5:5 r:1 | G5:2 F#5:1 E5:2 D5:1 | C#5:2 D5:1 E5:2 A4:1 | B4:2 C#5:1 D5:2 C#5:1 | D5:5 r:1 |';
  const terz = 'D4:3 F#4:2 A4:1 | A4:2 G4:1 E4:3 | G4:2 A4:1 B4:2 C#5:1 | D5:5 r:1 | E5:2 D5:1 B4:2 B4:1 | A4:2 B4:1 C#5:2 G4:1 | G4:2 A4:1 E4:2 G4:1 | F#4:5 r:1 |';
  const akk = 'A3+D4+F#4 A3+C#4+G4 B3+D4+G4 A3+D4+F#4 B3+E4+G4 A3+C#4+G4 B3+D4+G4/A3+C#4+G4 A3+D4+F#4';
  const bass = 'D2:3 A2:3 | A1:3 E2:3 | G2:3 D2:3 | D2:3 A2:3 | E2:3 B2:3 | A2:3 E2:3 | G2:3 A2:3 | D2:3 A2:3 |';
  // Dieselbe Fahrt, Heck voraus. Was vorn eine Pause war, ist jetzt eine hinten.
  String rueckwaerts(String s) => [for (final t in s.split('|').where((t) => t.trim().isNotEmpty).toList().reversed) t.trim().split(RegExp(r'\s+')).reversed.join(' ')].join(' | ');
  final akkZurueck = [for (final a in akk.split(' ').reversed) a.split('/').reversed.join('/')].join(' ');
  const wiegt = ['1:.7 2:.6 4:.7 5:.6'];
  p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.18, lage: -0.05, locker: 0.008)
    ..spiele('D2:3 A2:3 | D2:3 A2:3 | D2:3 A2:3 | A1:3 A1:3 |', takt: 1, v: 0.5)
    ..spiele(bass, takt: 5, v: 0.56)
    ..spiele(bass, takt: 13, v: 0.58)
    ..spiele('B1:3 F#2:3 | A1:3 E2:3 | G1:3 D2:3 | F#1:3 C#2:3 | E1:6 | E1:6 | D1:6 | r:6 |', takt: 21, v: 0.5)
    ..spiele('A1:6 | A1:6 | A1:3 A1:3 | A1:3 A1:3 |', takt: 33, v: 0.5)
    ..spiele(rueckwaerts(bass), takt: 37, v: 0.6)
    ..spiele(bass, takt: 45, v: 0.62)
    ..spiele('D2:3 A2:3 | D2:3 A2:3 | D2:3 A2:3 | D2:6 |', takt: 53, v: 0.44);
  p.stimme('akkordeon', klang: akkordeon, pegel: -25, hall: 0.26, lage: -0.38, locker: 0.01)
    ..begleite('A3+D4+F#4 A3+D4+F#4 A3+D4+F#4 A3+C#4+G4', wiegt, takt: 1, v: 0.36)
    ..begleite(akk, wiegt, takt: 5, v: 0.4)
    ..begleite(akk, wiegt, takt: 13, v: 0.42)
    ..begleite(akkZurueck, wiegt, takt: 37, v: 0.46)
    ..begleite(akk, wiegt, takt: 45, v: 0.5)
    ..begleite('A3+D4+F#4 A3+D4+F#4 A3+D4+F#4', wiegt, takt: 53, v: 0.32);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.26, lage: -0.15, locker: 0.012)
    ..spiele(weise, takt: 5, v: 0.56)
    ..spiele(terz, takt: 13, v: 0.46)
    ..spiele(rueckwaerts(weise), takt: 37, v: 0.6)
    ..spiele(terz, takt: 45, v: 0.52);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.34, lage: 0.35, locker: 0.014)
    ..spiele(weise, takt: 13, v: 0.52)
    ..spiele(rueckwaerts(terz), takt: 37, v: 0.42, um: 12)
    ..spiele(weise, takt: 45, v: 0.58)
    ..spiele('r:6 | A5:3 F#5:3 | D5:6 | r:6 |', takt: 53, v: 0.36);
  // „Das war hier früher tiefer.“
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.26, lage: 0.12, locker: 0.016)
    ..spiele('B2:3 D3:2 F#3:1 | E3:2 D3:1 C#3:3 | B2:2 C#3:1 D3:2 B2:1 | A#2:5 r:1 | G2:3 B2:2 E3:1 | D3:2 C#3:1 B2:3 | A2:2 F#2:1 E2:2 D2:1 | D2:6 |', takt: 21, v: 0.54)
    ..spiele('r:6 | D2:2 r:4 | r:6 | D2:2 r:4 |', takt: 29, v: 0.36);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.4, lage: 0)
    ..begleite('B3+D4+F#4 A3+C#4+F#4 G3+B3+D4 F#3+A#3+C#4 G3+B3+E4 G3+B3+E4 F#3+A3+D4 F#3+A3+D4', const ['0:5.8@.34'], takt: 21, v: 0.34)
    ..begleite('A3+C#4+E4 A3+D4+F#4 A3+C#4+G4 C#4+E4+A4', const ['0:5.9@.4'], takt: 33, v: 0.4)
    ..begleite(akkZurueck, const ['0:2.9@.36 3:2.9@.34'], takt: 37, v: 0.36)
    ..begleite(akk, const ['0:2.9@.4 3:2.9@.38'], takt: 45, v: 0.4);
  // Das Wasser: Es läuft ab, es steht, es kommt wieder.
  p.stimme('harfe', klang: harfe, pegel: -24, hall: 0.36, lage: 0.3, locker: 0.01)
    ..zerlege('D4+F#4+A4 A3+C#4+E4 B3+D4+G4 A3+D4+F#4 B3+E4+G4 A3+C#4+G4 A3+C#4+G4 A3+D4+F#4', '012345', takt: 13, v: 0.34)
    ..zerlege('F#4+D4+B3 E4+C#4+A3 D4+B3+G3 C#4+A#3+F#3 B3+G3+E3 B3+G3+E3', '0.1.2.', takt: 21, v: 0.32)
    ..spiele('r:3 D4:1 r:2 | r:6 | r:1 A3:1 r:4 | r:6 |', takt: 29, v: 0.28)
    ..zerlege('A3+C#4+E4 A3+D4+F#4 A3+C#4+G4 C#4+E4+A4', '012345', takt: 33, v: 0.42)
    ..zerlege(akkZurueck.replaceAll(RegExp(r'/\S+'), ''), '012345', takt: 37, v: 0.38)
    ..zerlege(akk.replaceAll(RegExp(r'/\S+'), ''), '012345', takt: 45, v: 0.4)
    ..spiele('D4:1 F#4:1 A4:1 D5:3 | r:6 | D4:1 A4:1 D5:4 | r:6 |', takt: 53, v: 0.3);
  // Weit draußen grüßt jemand. Niemand antwortet.
  p.stimme('horn', klang: blech, pegel: -30, hall: 0.6, lage: 0.6, locker: 0.01, kette: [() => Filter.tief(700)])
    ..spiele('D2:5 r:1 |', takt: 3, v: 0.4)
    ..spiele('D2:5 r:1 |', takt: 31, v: 0.4)
    ..spiele('D2:2 r:1 D2:3 | r:6 |', takt: 43, v: 0.46);
  p.stimme('besen', klang: besenTipp, pegel: -31.5, hall: 0.12, lage: 0.2, locker: 0.004)
    ..muster('..4..5', takt: 5, anzahl: 16)
    ..muster('..5..6', takt: 37, anzahl: 16);
  return p;
}

/// „Atempause“, F-Dur. Schön, dass Sie da … sind: Vor dem letzten Ton holt jede
/// Zeile Luft, und mit ihr alle anderen. Zweiundvierzig Jahre lang antwortet
/// niemand. Dann doch, ganz unten, mit zwei Tönen.
Partitur atempause() {
  final p = Partitur(tempo: 80, zaehler: 4, takte: 44, raum: Raum.saal, samen: 1962, glanz: 0.6);
  // Schön, dass Sie da … sind. Kommen Sie gut hin … ein. Und kommen Sie gut nach … Hause.
  const gruss = 'C5:1 A4:.5 Bb4:.5 C5:1 r:1 | F5:3 r:1 | D5:.5 D5:.5 C5:.5 Bb4:.5 A4:1 r:1 | G4:3 r:1 | A4:.5 Bb4:.5 C5:.5 D5:.5 E5:1 r:1 | F5:2 C5:1 r:1 | Bb4:1 A4:.5 G4:.5 E4:1 r:1 | F4:3 r:1 |';
  const akk = 'A3+C4+F4 A3+C4+F4 Bb3+D4+F4 Bb3+C4+E4 A3+C4+E4 A3+D4+F4 Bb3+D4+G4 A3+C4+F4';
  // Drei Schläge, dann hält jeder die Luft an.
  const luft = ['0:2.7@.34', '0:3.6@.36'];
  const bassGruss = 'F2:2 C3:1 r:1 | F2:3 r:1 | Bb2:2 F2:1 r:1 | C2:3 r:1 | A2:2 E2:1 r:1 | D2:3 r:1 | G2:2 C2:1 r:1 | F2:3 r:1 |';
  // Vom Band: ein kleiner Lautsprecher über dem Kai.
  p.stimme('band', klang: celesta, pegel: -23, hall: 0.3, lage: 0, locker: 0.02, kette: [() => Filter.hoch(420), () => Filter.tief(2600)])
    .spiele(gruss, takt: 3, v: 0.5);
  p.stimme('klavier', klang: filzklavier, pegel: -21.5, hall: 0.3, lage: 0.12, locker: 0.014)
    ..spiele('F3:4 | F3:4 |', takt: 1, v: 0.34)
    ..begleite(akk, luft, takt: 3, v: 0.3)
    ..begleite(akk, luft, takt: 11, v: 0.34)
    ..zerlege('D3+A3+D4+F4 Bb2+F3+Bb3+D4 G2+D3+Bb3+D4 A2+E3+A3+C#4 D3+A3+D4+F4 Bb2+F3+Bb3+D4 C3+G3+Bb3+E4 C3+G3+Bb3+E4', '01232123', takt: 19, v: 0.34)
    ..spiele(gruss, takt: 27, v: 0.42)
    ..begleite(akk, luft, takt: 27, v: 0.32)
    ..zerlege('F3+A3+C4+F4 F3+A3+C4+F4 F3+Bb3+D4+F4 E3+Bb3+C4+E4 E3+A3+C4+E4 D3+A3+D4+F4 D3+Bb3+D4+G4 F3+A3+C4+F4', '012321..', takt: 35, v: 0.38)
    ..spiele('C5:1 A4:.5 Bb4:.5 C5:1 r:1 | r:4 |', takt: 43, v: 0.3);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.36, lage: -0.32, locker: 0.02)
    ..spiele(gruss, takt: 11, v: 0.52, um: -12)
    ..spiele('D3:2 F3:1 A3:1 | Bb3:3 A3:1 | G3:2 Bb3:1 D4:1 | C#4:3 r:1 | D4:2 A3:1 F3:1 | Bb3:2 F3:1 D3:1 | E3:2 G3:1 Bb3:1 | C4:3 r:1 |', takt: 19, v: 0.54)
    ..spiele('F3:3 r:1 | A3:3 r:1 | Bb3:3 r:1 | G3:3 r:1 | A3:3 r:1 | A3:3 r:1 | G3:3 r:1 | A3:3 r:1 |', takt: 35, v: 0.46);
  // Von links. So hat sie seit der Tannenhöhe keiner mehr beleuchtet.
  p.stimme('lampe', klang: glas, pegel: -28, hall: 0.5, lage: -0.65, locker: 0.02)
    .spiele('A5:4 | D5:4 | G5:4 | E5:4 | A5:4 | F5:4 | G5:4 | E5:3 r:1 |', takt: 19, v: 0.4);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21.5, hall: 0.38, lage: 0.3, locker: 0.016)
    .spiele(gruss, takt: 35, v: 0.56);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23.5, hall: 0.3, lage: -0.2, locker: 0.014)
    .spiele('F4:3 r:1 | C5:3 r:1 | F4:3 r:1 | E4:3 r:1 | C4:1.5 D4:.5 E4:1 r:1 | A4:3 r:1 | D4:1.5 E4:.5 G4:1 r:1 | C4:3 r:1 |', takt: 35, v: 0.42);
  // Moin.
  p.stimme('schiff', klang: blech, pegel: -25, hall: 0.55, lage: 0.5, locker: 0.012, kette: [() => Filter.tief(900)])
    ..spiele('r:4 | r:2 F2:.75 C3:1.25 | r:4 | r:2 C2:.75 G2:1.25 | r:4 | r:2 F2:.75 C3:1.25 | r:4 | r:2 F2:.75 C3:1.25 |', takt: 27, v: 0.42)
    ..spiele('r:4 | r:2 F2:.75 C3:1.25 | r:4 | r:2 C2:.75 G2:1.25 | r:4 | r:2 F2:.75 A2:1.25 | r:4 | F2:.75 C3:2.25 r:1 |', takt: 35, v: 0.5);
  p.stimme('bass', klang: pizzicato, pegel: -22.5, hall: 0.18, lage: -0.05, locker: 0.01)
    ..spiele(bassGruss, takt: 11, v: 0.46)
    ..spiele('D2:4 | Bb1:4 | G1:4 | A1:4 | D2:4 | Bb1:4 | C2:4 | C2:3 r:1 |', takt: 19, v: 0.42)
    ..spiele(bassGruss, takt: 27, v: 0.48)
    ..spiele(bassGruss, takt: 35, v: 0.54);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -25.5, hall: 0.42, lage: 0)
    ..begleite(akk, luft, takt: 11, v: 0.34)
    ..begleite('A3+D4+F4 Bb3+D4+F4 Bb3+D4+G4 A3+C#4+E4 A3+D4+F4 Bb3+D4+F4 Bb3+C4+G4 Bb3+C4+E4', const ['0:3.9@.32'], takt: 19, v: 0.34)
    ..begleite(akk, luft, takt: 27, v: 0.34)
    ..begleite(akk, luft, takt: 35, v: 0.4);
  return p;
}

/// „Zwei Enden“, D-Dur ohne Terz, bis zum Schluss: Das dicke hält still. Das
/// dünne geht einmal außen herum und dann unter sich selber durch. Das ist der
/// ganze Trick.
Partitur zweiEnden() {
  final p = Partitur(tempo: 74, zaehler: 4, takte: 32, raum: Raum.zimmer, samen: 2014, glanz: 0.4);
  p.stimme('dick', linie: LinienArt.cello, pegel: -21, hall: 0.34, lage: -0.3, locker: 0.02)
    ..spiele('D3:4 | D3:4 | D3:4 | D3:3 r:1 | D3:4 | D3:4 | D3:4 | D3:3 r:1 |', takt: 1, v: 0.42)
    ..spiele('D3:4 | D3:4 | D3:4 | D3:3 r:1 | D3:4 | D3:4 | D3:4 | D3:3 r:1 |', takt: 9, v: 0.46)
    // Einmal gibt auch das dicke ein wenig nach.
    ..spiele('D3:4 | C#3:4 | B2:4 | A2:3 r:1 | G2:4 | A2:4 | D3:4 | D3:3 r:1 |', takt: 17, v: 0.5)
    ..spiele('D3:4 | D3:4 | G3:2 A3:2 | D3:4 | D3:4 | D3:4 | D3:4 | D3:4 |', takt: 25, v: 0.44);
  p.stimme('duenn', klang: zither, pegel: -20.5, hall: 0.32, lage: 0.28, locker: 0.014)
    // Außen herum …
    ..spiele('r:2 A4:.5 B4:.5 D5:1 | E5:1.5 D5:.5 B4:1 A4:1 | G4:1.5 A4:.5 B4:1 E4:1 | A4:3 r:1 |', takt: 1, v: 0.46)
    // … und unter sich selber durch.
    ..spiele('r:2 A4:.5 B4:.5 D5:1 | E5:1.5 D5:.5 A4:1 E4:1 | D4:.5 B3:.5 A3:1 B3:.5 D4:.5 E4:1 | A4:3 r:1 |', takt: 5, v: 0.48)
    ..spiele('A4:.5 D5:.5 E5:.5 G5:.5 A5:1 G5:.5 E5:.5 | D5:1 B4:.5 A4:.5 G4:1 E4:1 | D4:.5 E4:.5 A3:1 B3:.5 D4:.5 E4:.5 G4:.5 | A4:3 r:1 |', takt: 9, v: 0.5)
    ..spiele('A4:.5 D5:.5 E5:.5 G5:.5 A5:1 B5:.5 A5:.5 | G5:.5 E5:.5 D5:.5 B4:.5 A4:1 G4:1 | E4:.5 D4:.5 B3:.5 A3:.5 G3:1 A3:1 | D4:3 r:1 |', takt: 13, v: 0.5)
    ..spiele('F#5:1.5 E5:.5 D5:1 A4:1 | E5:1.5 D5:.5 C#5:1 A4:1 | D5:1.5 C#5:.5 B4:1 F#4:1 | A4:3 r:1 | B4:.5 D5:.5 G5:1 F#5:.5 E5:.5 D5:1 | C#5:1 E5:1 A4:1 G4:1 | F#4:1 A4:1 D5:1 E5:1 | F#5:3 r:1 |', takt: 17, v: 0.54)
    ..spiele('r:2 A4:.5 B4:.5 D5:1 | E5:1.5 D5:.5 B4:1 A4:1 | G4:.5 E4:.5 D4:1 C#4:1 E4:1 | D4:4 | r:4 | r:2 A4:.5 B4:.5 D5:1 | r:4 | D4:4 |', takt: 25, v: 0.42);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.34, lage: 0.05, locker: 0.016)
    ..begleite('r r r D3+A3 r r r D3+A3 D3+A3+E4 G3+D4 D3+A3+E4 D3+A3 D3+A3+E4 G3+D4 A3+E4 D3+A3', const ['0:3.8@.3'], takt: 1, v: 0.3)
    ..zerlege('D3+A3+D4+F#4 C#3+A3+C#4+E4 B2+F#3+B3+D4 A2+E3+A3+C#4 G2+D3+G3+B3 A2+E3+G3+C#4 D3+A3+D4+F#4 D3+A3+D4+F#4', '0.1.2.3.', takt: 17, v: 0.36)
    ..begleite('D3+A3+F#4 G3+B3+D4 r D3+A3+F#4 D3+A3 r D3+A3 r', const ['0:3.8@.28'], takt: 25, v: 0.28);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.42, lage: 0)
    ..begleite('A3+D4+E4 A3+D4+E4 A3+D4+E4 A3+D4 A3+D4+E4 A3+D4+E4 A3+D4+E4 A3+D4', const ['0:3.9@.3'], takt: 9, v: 0.3)
    ..begleite('A3+D4+F#4 A3+C#4+E4 B3+D4+F#4 A3+C#4+E4 B3+D4+G4 A3+C#4+E4 A3+D4+F#4 A3+D4+F#4', const ['0:3.9@.38'], takt: 17, v: 0.38)
    ..begleite('A3+D4+F#4 B3+D4+G4 A3+C#4+G4 A3+D4+F#4', const ['0:3.9@.3'], takt: 25, v: 0.3);
  return p;
}
