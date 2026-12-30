part of 'geraeusche.dart';

/// Jeder Fall hat sein eigenes „geschafft“ und „daneben“: die Instrumente und die Tonart seiner Musik, kurz genug für
/// zwischendurch. Welches klingt, weiß `Klang.farbe` in der App. `geschichte` ist die große Geschichte der Detektei.
final Map<String, (Bus Function(int v), double)> _fallzeichen = {
  'erfolg_schlosskeller': (_schafftSchloss, -14.5),
  'pech_schlosskeller': (_pechSchloss, -15),
  'erfolg_gewoelbe': (_schafftBerg, -14.5),
  'pech_gewoelbe': (_pechBerg, -15),
  'erfolg_ravensmoor': (_schafftMoor, -14.5),
  'pech_ravensmoor': (_pechMoor, -15),
  'erfolg_nachtexpress': (_schafftZug, -14.5),
  'pech_nachtexpress': (_pechZug, -15),
  'erfolg_blue_palm': (_schafftPalme, -14.5),
  'pech_blue_palm': (_pechPalme, -15),
  'erfolg_sendeschluss': (_schafftSender, -14.5),
  'pech_sendeschluss': (_pechSender, -15),
  'erfolg_abendfrieden': (_schafftGarten, -14.5),
  'pech_abendfrieden': (_pechGarten, -15),
  'erfolg_siegel': (_schafftWueste, -14.5),
  'pech_siegel': (_pechWueste, -15),
  'erfolg_zartbitter': (_schafftSchoko, -14.5),
  'pech_zartbitter': (_pechSchoko, -15),
  'erfolg_maskenball': (_schafftMaske, -14.5),
  'pech_maskenball': (_pechMaske, -15),
  'erfolg_geschichte': (_schafftBuero, -14.5),
  'pech_geschichte': (_pechBuero, -15),
};

Partitur _zeichen(int samen, double tempo, {Raum Function() raum = Raum.saal, double nachklang = 1.5}) =>
    Partitur(tempo: tempo, zaehler: 4, takte: 1, raum: raum, ring: false, nachklang: nachklang, samen: samen);
Bus _gut(Partitur p) => _fertig(p.mischen(ziel: -18)['basis']!, 0.6, aus: 1);
Bus _daneben(Partitur p) => _fertig(p.mischen(ziel: -18)['basis']!, 0.52, aus: 0.9);

// Schlosskeller: Das Theremin schwingt sich hinauf, und die Orgel wird für einen Augenblick freundlich.
Bus _schafftSchloss(int v) {
  final p = _zeichen(4111 + v, 128);
  p.stimme('klavier', klang: pedalklavier, pegel: -21, hall: 0.3, lage: -0.2).spiele(v == 1 ? 'C4:.25 Eb4:.25 G4:.25 Bb4:.25 C5:3 |' : 'G3:.25 C4:.25 Eb4:.5 G4:3 |', v: 0.62);
  p.stimme('theremin', linie: LinienArt.theremin, pegel: -21, hall: 0.4, lage: 0.2).spiele(v == 1 ? 'r:.5 G4:.5 E5:2.5 r:.5 |' : 'r:.5 E4:.5 C5:2.5 r:.5 |', v: 0.55);
  p.stimme('orgel', klang: orgel, pegel: -29, hall: 0.4).spiele('r:1 C3+G3+E4:2.5 r:.5 |', v: 0.5);
  p.stimme('bass', klang: pizzicato, pegel: -24, hall: 0.2).spiele('r:1 C3:3 |', v: 0.6);
  return _gut(p);
}

Bus _pechSchloss(int v) {
  final p = _zeichen(4113, 104);
  p.stimme('theremin', linie: LinienArt.theremin, pegel: -20, hall: 0.35, lage: 0.15).spiele('G4:.5 Gb4:.5 F4:.5 B3:2 r:.5 |', v: 0.55);
  p.stimme('klavier', klang: pedalklavier, pegel: -23, hall: 0.25, lage: -0.15).spiele('r:1.5 C2+Gb2:2.5 |', v: 0.6);
  return _daneben(p);
}

// Gewölbe: eine Glocke im Fels, Frauenstimmen, die Flöte steigt darüber.
Bus _schafftBerg(int v) {
  final p = _zeichen(4121 + v, 116, raum: _fels, nachklang: 1.9);
  p.stimme('glocke', klang: glockeRohr, pegel: -24, hall: 0.4, lage: 0.2).spiele(v == 1 ? 'r:1 D5:3 |' : 'r:1 A4:3 |', v: 0.5);
  p.stimme('chor', klang: chorUh, pegel: -24, hall: 0.45).spiele('r:1 D4+F#4+A4:2.5 r:.5 |', v: 0.5);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20, hall: 0.35, lage: -0.15).spiele(v == 1 ? 'A4:.25 D5:.25 E5:.5 F#5:2.5 r:.5 |' : 'D5:.25 E5:.25 A4:.5 D5:2.5 r:.5 |', v: 0.55);
  p.stimme('bass', klang: kontrabass, pegel: -25, hall: 0.12).spiele('r:1 D2:3 |', v: 0.6);
  return _gut(p);
}

Bus _pechBerg(int v) {
  final p = _zeichen(4123, 100, raum: _fels, nachklang: 1.6);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20, hall: 0.3, lage: 0.1).spiele('F3:.5 E3:.5 Eb3:.5 Ab2:2 r:.5 |', v: 0.6);
  p.stimme('pauke', klang: pauke, pegel: -24, hall: 0.25, lage: -0.1).spiele('r:1.5 D2:2.5 |', v: 0.5);
  return _daneben(p);
}

// Ravensmoor: das Cello am Kamin und die Standuhr, die dazu zweimal schlägt.
Bus _schafftMoor(int v) {
  final p = _zeichen(4131 + v, 120);
  p.stimme('klavier', klang: pedalklavier, pegel: -21, hall: 0.3, lage: -0.2).spiele(v == 1 ? 'B3:.25 D#4:.25 F#4:.25 A#4:.25 C#5:3 |' : 'F#3:.25 B3:.25 D#4:.25 F#4:.25 B4:3 |', v: 0.6);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20, hall: 0.3, lage: 0.1).spiele(v == 1 ? 'r:.5 F#3:.5 D#4:2.5 r:.5 |' : 'r:.5 B3:.5 F#4:2.5 r:.5 |', v: 0.6);
  p.stimme('uhr', klang: glockeRohr, pegel: -29, hall: 0.4, lage: 0.35).spiele('r:1 F#4:1 F#4:2 |', v: 0.4);
  p.stimme('bass', klang: bassStreicher, pegel: -26, hall: 0.2).spiele('r:1 B1:2.5 r:.5 |', v: 0.5);
  return _gut(p);
}

Bus _pechMoor(int v) {
  final p = _zeichen(4133, 100);
  p.stimme('uhr', klang: uhrtick, pegel: -22, hall: 0.2, lage: 0.3).spiele('B4:.5 B4:.5 B4:3 |', v: 0.6);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20, hall: 0.28).spiele('D4:.5 C#4:.5 C4:.5 F3:2 r:.5 |', v: 0.55);
  p.stimme('bass', klang: bassStreicher, pegel: -24, hall: 0.2, lage: -0.15).spiele('r:1.5 B1:2 r:.5 |', v: 0.55);
  return _daneben(p);
}

// Nachtexpress: Klarinette und Schlaggitarre swingen, weit vorn grüßt die Lok.
Bus _schafftZug(int v) {
  final p = _zeichen(4141 + v, 138);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -19, hall: 0.25, lage: 0.12).spiele(v == 1 ? 'B4:.33 C#5:.34 E5:.33 G#5:2.5 r:.5 |' : 'E5:.33 C#5:.34 B4:.33 E5:2.5 r:.5 |', v: 0.6);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -23, hall: 0.15, lage: -0.3).spiele('r:1 G#3+C#4+F#4:1 r:.67 G#3+C#4+F#4:1.33 |', v: 0.55);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.1).spiele('r:.67 B1:.33 E2:3 |', v: 0.65);
  p.stimme('lok', klang: dampfpfeife, pegel: -33, hall: 0.5, lage: 0.4).spiele(v == 1 ? 'r:2 E5:1 r:1 |' : 'r:4 |', v: 0.4);
  return _gut(p);
}

Bus _pechZug(int v) {
  final p = _zeichen(4143, 112);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.25, lage: 0.12).spiele('G4:.5 F#4:.5 F4:.5 Bb3:2 r:.5 |', v: 0.58);
  p.stimme('gleis', klang: gleisstoss, pegel: -24, hall: 0.15, lage: -0.2).spiele('r:1.5 E2:.33 E2:2.17 |', v: 0.55);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12).spiele('E2:1.5 Bb1:2.5 |', v: 0.65);
  return _daneben(p);
}

// Blue Palm: Leuchtschrift an. Die Gitarre zieht den Ton hoch, das Glas funkelt.
Bus _schafftPalme(int v) {
  final p = _zeichen(4151 + v, 124);
  p.stimme('gitarre', klang: twanggitarre, pegel: -20, hall: 0.35, lage: -0.2).spiele(v == 1 ? 'C#4:.25 F#4:.25 G#4:.25 A#4:.25 C#5:3 |' : 'F#3:.25 A#3:.25 C#4:.5 G#4:3 |', v: 0.62);
  p.stimme('glas', klang: glas, pegel: -25, hall: 0.4, lage: 0.3).spiele('r:1 A#5:.25 C#6:.25 F#6:2.5 |', v: 0.5);
  p.stimme('bass', klang: synthbass, pegel: -22, hall: 0.05).spiele('r:1 F#1:1.5 r:1.5 |', v: 0.6);
  p.stimme('neon', klang: neontrommel, pegel: -29, hall: 0.4).spiele('r:1 F#2:3 |', v: 0.5);
  return _gut(p);
}

Bus _pechPalme(int v) {
  final p = _zeichen(4153, 108);
  p.stimme('gitarre', klang: twanggitarre, pegel: -20, hall: 0.35, lage: -0.15).spiele('A4:.5 G#4:.5 G4:.5 C4:2.5 |', v: 0.6);
  p.stimme('bass', klang: synthbass, pegel: -21, hall: 0.05).spiele('F#1:.5 r:1 C1:1.5 r:1 |', v: 0.6);
  return _daneben(p);
}

// Sendeschluss: der Tusch der Studiokapelle. Geht etwas schief, sackt die Trompete ab, und der Messton meldet sich.
Bus _schafftSender(int v) {
  final p = _zeichen(4161 + v, 144);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -20, hall: 0.25, lage: 0.12).spiele(v == 1 ? 'C5:.5 C5:.25 D5:.25 F5:2.5 r:.5 |' : 'A4:.5 C5:.5 G5:.5 F5:2 r:.5 |', v: 0.58);
  p.stimme('vibraphon', klang: vibraphon, pegel: -23, hall: 0.3, lage: -0.2).spiele('r:1 A4+C5+E5:3 |', v: 0.55);
  p.stimme('blech', klang: blech, pegel: -27, hall: 0.25).spiele('r:1 F3+A3+D4:1 r:2 |', v: 0.55);
  p.stimme('becken', klang: ride, pegel: -33, hall: 0.2, lage: 0.35).spiele('r:1 F5:3 |', v: 0.5);
  p.stimme('bass', klang: kontrabass, pegel: -24, hall: 0.1).spiele('r:1 F2:3 |', v: 0.62);
  return _gut(p);
}

Bus _pechSender(int v) {
  final p = _zeichen(4163, 108);
  p.stimme('trompete', linie: LinienArt.trompete, pegel: -20, hall: 0.22, lage: 0.1).spiele('F4:.5 E4:.5 Eb4:.5 D4:1.5 r:1 |', v: 0.52);
  p.stimme('ton', klang: testton, pegel: -35, hall: 0.1, lage: 0.3).spiele('r:2.75 B5:.75 r:.5 |', v: 0.4);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12).spiele('r:1.5 B1:2.5 |', v: 0.65);
  return _daneben(p);
}

// Abendfrieden: die Spieluhr aus der Laube, eine Geige sagt danke. Bei Pech verschluckt sie sich.
Bus _schafftGarten(int v) {
  final p = _zeichen(4171 + v, 126);
  p.stimme('spieluhr', klang: spieluhr, pegel: -22, hall: 0.35, lage: 0.25).spiele(v == 1 ? 'E5:.25 A5:.25 C#6:.25 E6:.25 A6:3 |' : 'A5:.25 B5:.25 C#6:.25 E6:.25 C#6:3 |', v: 0.55);
  p.stimme('geige', linie: LinienArt.geige, pegel: -22, hall: 0.3, lage: -0.2).spiele(v == 1 ? 'r:1 C#5:2.5 r:.5 |' : 'r:1 E5:2.5 r:.5 |', v: 0.5);
  p.stimme('pizz', klang: pizzicato, pegel: -23, hall: 0.25).spiele('A3:.5 E4:.5 A2+C#4:3 |', v: 0.55);
  return _gut(p);
}

Bus _pechGarten(int v) {
  final p = _zeichen(4173, 108);
  p.stimme('spieluhr', klang: spieluhr, pegel: -21, hall: 0.3, lage: 0.2).spiele('C6:.5 B5:.5 Bb5:.25 r:.5 Bb5:.25 E5:2 |', v: 0.55);
  p.stimme('pizz', klang: pizzicato, pegel: -22, hall: 0.22, lage: -0.15).spiele('A3:.5 G#3:.5 G3:1 Eb3:2 |', v: 0.6);
  return _daneben(p);
}

// Siegel: Die Oud läuft hinauf, zwei Schläge auf die Bechertrommel, eine Schelle.
Bus _schafftWueste(int v) {
  final p = _zeichen(4181 + v, 120);
  p.stimme('oud', klang: oud, pegel: -19, hall: 0.25, lage: -0.15).spiele(v == 1 ? 'F3:.25 Bb3:.25 B3:.25 D4:.25 F4:.5 Bb4:2.5 |' : 'Bb3:.25 D4:.25 Eb4:.25 D4:.25 F4:.5 D4:2.5 |', v: 0.66);
  p.stimme('bordun', klang: oud, pegel: -24, hall: 0.25, lage: 0.1).spiele('r:1.5 Bb2+F3:2.5 |', v: 0.55);
  p.stimme('dum', klang: trommelDum, pegel: -22, hall: 0.2).spiele('r:1 Bb1:.5 Bb1:2.5 |', v: 0.6);
  p.stimme('tek', klang: trommelTek, pegel: -26, hall: 0.2, lage: 0.2).spiele('r:1.25 Bb3:.25 r:2.5 |', v: 0.6);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -24, hall: 0.4, lage: 0.25).spiele('r:1.5 F5:2 r:.5 |', v: 0.45);
  return _gut(p);
}

Bus _pechWueste(int v) {
  final p = _zeichen(4183, 104);
  p.stimme('oud', klang: oud, pegel: -19, hall: 0.25, lage: -0.1).spiele('Db4:.5 C4:.5 B3:.5 E3:2.5 |', v: 0.62);
  p.stimme('dum', klang: trommelDum, pegel: -22, hall: 0.2).spiele('r:1.5 Bb1:2.5 |', v: 0.6);
  return _daneben(p);
}

// Zartbitter: Pizzicato wie Pralinen, die in ihre Mulden fallen, und die Klingel vom Versand.
Bus _schafftSchoko(int v) {
  final p = _zeichen(4191 + v, 132);
  p.stimme('pizz', klang: pizzicato, pegel: -20, hall: 0.25, lage: -0.2).spiele(v == 1 ? 'B3:.25 D#4:.25 F#4:.25 G#4:.25 B4:3 |' : 'F#4:.25 D#4:.25 G#4:.25 A#4:.25 B4:3 |', v: 0.62);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.28, lage: 0.15).spiele(v == 1 ? 'r:1 D#5:2.5 r:.5 |' : 'r:1 G#4:2.5 r:.5 |', v: 0.5);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -23, hall: 0.22).spiele('r:.5 F#2:.5 B2:2.5 r:.5 |', v: 0.55);
  p.stimme('klingel', klang: zeilenende, pegel: -31, hall: 0.3, lage: 0.35).spiele('r:1.5 B5:2.5 |', v: 0.45);
  return _gut(p);
}

Bus _pechSchoko(int v) {
  final p = _zeichen(4193, 108);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -19, hall: 0.22, lage: 0.1).spiele('D3:.5 C#3:.5 C3:.5 F2:2 r:.5 |', v: 0.6);
  p.stimme('pizz', klang: pizzicato, pegel: -23, hall: 0.22, lage: -0.2).spiele('r:1.5 B2+F3:2.5 |', v: 0.6);
  return _daneben(p);
}

// Letzter Tanz: Cembalo mit Vorhalt, die Geige verbeugt sich.
Bus _schafftMaske(int v) {
  final p = _zeichen(4201 + v, 126);
  p.stimme('cembalo', klang: cembalo, pegel: -21, hall: 0.3, lage: -0.2).spiele(v == 1 ? 'G4:.25 B4:.25 D5:.25 G5:.25 G3+D4+B4:3 |' : 'D5:.25 C5:.25 B4:.25 A4:.25 G3+D4+G4:3 |', v: 0.6);
  p.stimme('geige', linie: LinienArt.geige, pegel: -21, hall: 0.3, lage: 0.2).spiele(v == 1 ? 'r:1 A5:.5 G5:2 r:.5 |' : 'r:1 C5:.5 B4:2 r:.5 |', v: 0.52);
  p.stimme('pizz', klang: pizzicato, pegel: -23, hall: 0.25).spiele('G2:1 D3:.5 G2:2.5 |', v: 0.6);
  return _gut(p);
}

Bus _pechMaske(int v) {
  final p = _zeichen(4203, 104);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.25, lage: 0.12).spiele('Bb3:.5 A3:.5 Ab3:.5 C#3:2 r:.5 |', v: 0.55);
  p.stimme('cembalo', klang: cembalo, pegel: -23, hall: 0.28, lage: -0.2).spiele('r:1.5 G2+C#3:.25 Bb3:.25 E4:2 |', v: 0.55);
  return _daneben(p);
}

// Die Detektei: das Klavier aus dem Büro und eine Klarinette, die es ja gleich gesagt hat.
Bus _schafftBuero(int v) {
  final p = _zeichen(4211 + v, 128);
  p.stimme('klavier', klang: barklavier, pegel: -20, hall: 0.25, lage: -0.15).spiele(v == 1 ? 'A3:.25 D4:.25 F#4:.25 A4:.25 F#4+B4+E5:3 |' : 'D4:.25 E4:.25 A4:.5 F#4+C#5:3 |', v: 0.6);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.28, lage: 0.2).spiele(v == 1 ? 'r:1 A4:2.5 r:.5 |' : 'r:1 E5:.5 A4:2 r:.5 |', v: 0.48);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.1).spiele('r:.5 A1:.5 D2:3 |', v: 0.62);
  return _gut(p);
}

Bus _pechBuero(int v) {
  final p = _zeichen(4213, 108);
  p.stimme('klavier', klang: barklavier, pegel: -20, hall: 0.22, lage: -0.1).spiele('F4:.5 E4:.5 Eb4:.5 G#2+D3+C4:2.5 |', v: 0.55);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12).spiele('r:1.5 D2:.5 Ab1:2 |', v: 0.65);
  return _daneben(p);
}
