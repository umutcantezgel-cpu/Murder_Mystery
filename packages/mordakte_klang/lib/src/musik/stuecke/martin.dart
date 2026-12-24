import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Der elfte November im Haus am Hang. Alles dreht sich um ein tiefes A, das seit
// dreizehn Jahren klirrt, und um ein Laternenlied, das immer vor seinem letzten
// Ton abbricht: „und meine Laterne mit …“. Der Ton, der fehlt, ist das D, und er
// kommt erst, wenn die Karte wieder ganz ist. „Ich geh mit meiner Laterne“ ist eine
// Volksweise aus dem 19. Jahrhundert, alles andere ist für dieses Spiel geschrieben.

/// Das Lied bis „mit“. Gezählt wird in Achteln, der Auftakt steht im Takt davor.
const _bisMit = 'r:5 A3:1 | D4:2 D4:1 F#4:1 D4:1 F#4:1 | A4:3 F#4:2 D4:1 | E4:1 E4:1 E4:1 E4:1 F#4:1 E4:1 |';
const _liedAkk = 'D3+F#3+A3 D3+F#3+A3/B2+F#3+A3 E3+G3+C#4';
const _liedBass = 'D2:2 r:1 A2:2 r:1 | D2:2 r:1 B1:2 r:1 | E2:2 r:1 A1:2 r:1 |';

// Was alle wissen und keiner sagt.
const _alle =
    'B3:2 C#4:1 D4:2 E4:1 | F#4:2 G4:1 F#4:3 | E4:2 F#4:1 G4:2 E4:1 | C#4:3 A3:3 | B3:2 C#4:1 D4:2 F#4:1 | G4:2 A4:1 B4:3 | A4:2 F#4:1 E4:2 D4:1 | C#4:5 r:1 |';
const _alleAkk = 'G3+B3+D4 F#3+A3+D4 E3+G3+B3 E3+A3+C#4 G3+B3+D4 E3+G3+B3 F#3+A3+D4 E3+A3+C#4';
const _alleBass = 'G2:2 r:1 D2:2 r:1 | D2:2 r:1 F#2:2 r:1 | E2:2 r:1 B1:2 r:1 | A1:2 r:1 E2:2 r:1 | G2:2 r:1 D2:2 r:1 | E2:2 r:1 G2:2 r:1 | F#2:2 r:1 D2:2 r:1 | A1:2 r:1 A1:2 r:1 |';
const _wiegt = ['1:.8@.34 2:.8@.28 4:.8@.32 5:.8@.26'];

/// Das tiefe A. Solange die Büchse in der Wand steckt, scheppert Messing mit.
void _tiefesA(Partitur p, List<int> takte, {bool klirrt = true}) {
  final a = p.stimme('tiefesa', klang: pedalklavier, pegel: -23, hall: 0.4, lage: -0.3, locker: 0.004);
  final m = klirrt ? p.stimme('messing', klang: schellen, pegel: -35, hall: 0.3, lage: -0.22, locker: 0.004) : null;
  for (final t in takte) {
    a.spiele('A2:6 |', takt: t, v: 0.5);
    m?.spiele('A5:.5 A5:.5 A5:.5 r:4.5 |', takt: t, v: 0.4);
  }
}

/// „Und meine Laterne mit“, D-Dur ohne D. Zwölf Stimmen, elf davon ungefähr richtig,
/// und jedes Mal, wenn es heimgehen könnte, sehen alle woandershin.
Partitur mitMir() {
  final p = Partitur(tempo: 170, zaehler: 6, takte: 44, raum: Raum.zimmer, samen: 1111, glanz: 0.6);
  _tiefesA(p, const [1, 6, 10, 22, 26, 39, 43]);
  p.stimme('bass', klang: pizzicato, pegel: -21, hall: 0.14, lage: 0.05, locker: 0.008)
    ..spiele(_liedBass, takt: 7, v: 0.46)
    ..spiele(_alleBass, takt: 11, v: 0.5)
    ..spiele(_liedBass, takt: 19, v: 0.52)
    ..spiele(_liedBass, takt: 23, v: 0.56)
    ..spiele(_alleBass, takt: 28, v: 0.48)
    ..spiele(_liedBass, takt: 36, v: 0.4);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.26, lage: -0.25, locker: 0.014)
    ..spiele(_bisMit, takt: 2, v: 0.5)
    ..spiele('r:6 | F#4:3 A4:2 G4:1 | F#4:3 D4:3 | C#4:3 B3:2 C#4:1 |', takt: 22, v: 0.42)
    ..spiele(_alle, takt: 28, v: 0.46, um: 12);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.3, lage: 0.3, locker: 0.016)
    ..spiele(_bisMit, takt: 6, v: 0.5, um: 12)
    ..spiele(_bisMit, takt: 22, v: 0.54, um: 12)
    // Zum Schluss sucht einer nur noch den Anfang vom Ende.
    ..spiele('E5:1 E5:1 E5:1 E5:1 F#5:1 E5:1 | r:6 | E5:1 F#5:1 E5:4 |', takt: 40, v: 0.36);
  p.stimme('harmonium', klang: harmonium, pegel: -25, hall: 0.28, lage: -0.1, locker: 0.01)
    ..begleite(_liedAkk, const ['0:2.9@.3 3:2.9@.26'], takt: 7)
    ..begleite(_liedAkk, const ['0:2.9@.36 3:2.9@.3'], takt: 19)
    ..spiele(_bisMit, takt: 18, v: 0.44)
    ..begleite(_liedAkk, const ['0:2.9@.38 3:2.9@.34'], takt: 23);
  p.stimme('klavier', klang: filzklavier, pegel: -25.5, hall: 0.22, lage: 0.2, locker: 0.01)
    ..begleite(_alleAkk, _wiegt, takt: 11)
    ..begleite(_liedAkk, _wiegt, takt: 23)
    ..begleite(_alleAkk, _wiegt, takt: 28);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20.5, hall: 0.22, lage: 0.12, locker: 0.014).spiele(_alle, takt: 11, v: 0.52, um: -12);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21.5, hall: 0.34, lage: -0.35, locker: 0.02)
    ..spiele('r:6 | D3:6 | A2:3 B2:3 | C#3:6 |', takt: 22, v: 0.44)
    ..spiele(_bisMit, takt: 35, v: 0.48, um: -12);
  p.stimme('laternen', klang: celesta, pegel: -28, hall: 0.4, lage: 0.45, locker: 0.02)
    ..spiele('r:4 D6:1 B5:1 | r:6 | r:4 G5:1 B5:1 | r:3 E6:3 | r:4 D6:1 F#6:1 | r:6 | r:4 A5:1 D6:1 | r:3 C#6:3 |', takt: 11, v: 0.36)
    ..spiele('r:4 D6:1 B5:1 | r:6 | r:4 G5:1 B5:1 | r:3 E6:3 | r:4 D6:1 F#6:1 | r:6 | r:4 A5:1 D6:1 | r:3 C#6:3 |', takt: 28, v: 0.36);
  // In der Stille danach geht nur die Standuhr, und die geht nach.
  final uhr = p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.2, lage: -0.5, locker: 0.003);
  for (final t in const [1, 6, 10, 22, 26, 27, 39, 41, 43, 44]) {
    uhr.muster('..4..3', takt: t, anzahl: 1);
  }
  return p;
}

/// „Fuhre fünfzehn“, h-Moll in Fünfern. Drei Takte sind fünfzehn Schläge: vierzehn
/// Töne kommen an, der fünfzehnte nie. Drei Rohre machen Klack, das vierte nicht.
Partitur fuhreFuenfzehn() {
  final p = Partitur(tempo: 128, zaehler: 5, takte: 45, raum: Raum.gewoelbe, samen: 1515, glanz: 0.45);
  const fahrt = 'B2:1 D3:1 F#3:1 B3:1 A3:1 | G3:1 F#3:1 D3:1 E3:1 F#3:1 | G3:1 E3:1 C#3:1 F#2:1 r:1 |';
  const eins = 'F#4:3 E4:1 D4:1 | B3:3 C#4:2 | D4:2 E4:1 C#4:2 |', zwei = 'F#4:3 G4:1 A4:1 | B4:3 A4:1 F#4:1 | G4:2 E4:1 F#4:2 |', drei = 'A4:3 B4:1 A4:1 | G4:2 F#4:1 E4:2 | D4:2 E4:1 F#4:2 |';
  const akkEins = 'B3+D4+F#4 G3+B3+D4 F#3+A#3+C#4', akkZwei = 'B3+D4+F#4 G3+B3+D4 E3+G3+B3', akkDrei = 'D3+F#3+A3 E3+G3+B3 G3+B3+D4';
  int ab(int fuhre) => 1 + 3 * (fuhre - 1);
  final pizz = p.stimme('fahrt', klang: pizzicato, pegel: -20.5, hall: 0.24, lage: -0.15, locker: 0.006);
  for (var f = 1; f <= 15; f++) {
    if (f != 7) pizz.spiele(fahrt, takt: ab(f), v: f < 3 || f > 12 ? 0.42 : 0.52);
  }
  final atem = p.stimme('atem', klang: orgel, pegel: -27, hall: 0.5, lage: 0.05, locker: 0.02);
  for (final (f, a) in const [(2, akkEins), (3, akkEins), (4, akkZwei), (5, akkDrei), (6, akkEins), (7, akkEins), (8, akkZwei), (9, akkDrei), (10, akkEins), (11, akkZwei), (12, akkDrei), (13, akkEins)]) {
    atem.begleite(a, const ['0:4.6@.3'], takt: ab(f));
  }
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.4, lage: 0.28, locker: 0.018)
    ..spiele(eins, takt: ab(3), v: 0.46)
    ..spiele(zwei, takt: ab(4), v: 0.5)
    ..spiele(eins, takt: ab(10), v: 0.52, um: 12)
    ..spiele(zwei, takt: ab(11), v: 0.54, um: 12)
    ..spiele('B4:5 | r:5 | r:5 |', takt: ab(13), v: 0.34);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -21, hall: 0.34, lage: -0.3, locker: 0.014)
    ..spiele(drei, takt: ab(5), v: 0.48)
    ..spiele(eins, takt: ab(6), v: 0.46)
    ..spiele(drei, takt: ab(12), v: 0.5);
  p.stimme('cello', linie: LinienArt.cello, pegel: -21, hall: 0.4, lage: 0.1, locker: 0.02)
    ..spiele(zwei, takt: ab(8), v: 0.5, um: -12)
    ..spiele(drei, takt: ab(9), v: 0.5, um: -12)
    ..spiele('B2:5 | G2:5 | F#2:4 r:1 | B2:5 | G2:5 | E2:4 r:1 | D3:5 | E2:5 | G2:4 r:1 |', takt: ab(10), v: 0.44);
  // Jemand klopft ans Rohr. Es klopft zurück, nur viel später.
  p.stimme('rohr', klang: heizrohr, pegel: -27, hall: 0.6, lage: 0.4, locker: 0.006)
    ..spiele('B3:1 r:1 B3:1 r:2 | r:5 | r:3 F#3:1 r:1 |', takt: ab(7), v: 0.42)
    ..spiele('r:5 | B3:1 r:4 | r:5 |', takt: ab(14), v: 0.32);
  final klack = p.stimme('klack', klang: randschlag, pegel: -24, hall: 0.34, lage: 0.5, locker: 0.002);
  final messing = p.stimme('messing', klang: heizrohr, pegel: -31, hall: 0.4, lage: 0.5, locker: 0.002);
  for (final f in const [2, 3, 5, 6, 7, 9, 10, 11, 13]) {
    klack.spiele('r:4 A4:1 |', takt: ab(f) + 2, v: 0.5);
    messing.spiele('r:4 F#5:1 |', takt: ab(f) + 2, v: 0.4);
  }
  p.stimme('besen', klang: besenTipp, pegel: -29, hall: 0.14, lage: 0.2, locker: 0.004)
    ..muster('5.3.4.5.3.', takt: ab(5), anzahl: 6)
    ..muster('5.3.4.5.3.', takt: ab(8), anzahl: 6)
    ..muster('5.345.4.53', takt: ab(10), anzahl: 9);
  return p;
}

/// „Vierzehn Fuhren“, D-Dur. Immer dieselben zwei Takte, vierzehnmal, und jede
/// Fuhre bringt etwas Warmes mit. Dann hört alles auf, und einer singt ein A.
Partitur vierzehnFuhren() {
  final p = Partitur(tempo: 86, zaehler: 4, takte: 42, raum: Raum.zimmer, samen: 1414, glanz: 0.55);
  const fuhre = 'F#4:1 E4:.5 F#4:.5 A4:2 | G4:.5 F#4:.5 E4:1 D4:2 |', akk = 'D3+F#3+A3/A2+E3+C#4 B2+F#3+D4/G2+D3+B3';
  const gegen = 'A4:2 C#5:2 | D5:1.5 C#5:.5 B4:2 | A4:1 D5:1 E5:2 | F#5:1.5 E5:.5 D5:2 |';
  int ab(int f) => 1 + 2 * (f - 1);
  final klavier = p.stimme('klavier', klang: filzklavier, pegel: -21.5, hall: 0.24, lage: 0.05, locker: 0.012);
  for (var f = 1; f <= 14; f++) {
    klavier.spiele(fuhre, takt: ab(f), v: 0.38 + 0.012 * f);
    if (f > 1) klavier.begleite(akk, const ['0:1.9@.26 2:1.9@.24'], takt: ab(f));
  }
  final uhr = p.stimme('uhr', klang: uhrtick, pegel: -32, hall: 0.18, lage: -0.55, locker: 0.003);
  uhr.muster('4...3...', takt: 1, anzahl: 12);
  final cello = p.stimme('cello', linie: LinienArt.cello, pegel: -22, hall: 0.32, lage: -0.35, locker: 0.02);
  for (var f = 3; f <= 14; f++) {
    cello.spiele('D3:2 C#3:2 | B2:2 G2:2 |', takt: ab(f), v: 0.4 + 0.008 * f);
  }
  final bass = p.stimme('bass', klang: pizzicato, pegel: -21.5, hall: 0.14, lage: 0.05, locker: 0.007);
  for (var f = 4; f <= 14; f++) {
    bass.spiele('D2:1.5 D2:.5 A1:1 r:1 | B1:1.5 B1:.5 G1:1 r:1 |', takt: ab(f), v: 0.44 + 0.008 * f);
  }
  final klarinette = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -22, hall: 0.26, lage: -0.22, locker: 0.014);
  for (final f in const [5, 9, 13]) {
    klarinette.spiele(gegen, takt: ab(f), v: 0.44 + 0.006 * f, um: -12);
  }
  // Handtücher werden gefaltet, gestapelt und hineingestopft.
  p.stimme('tuecher', klang: besenKreis, pegel: -29, hall: 0.12, lage: 0.2, locker: 0.01).muster('5...4...5...4.4.', takt: ab(6), anzahl: 18, dauer: 0.7);
  final streicher = p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.4, lage: 0);
  for (var f = 7; f <= 14; f++) {
    streicher.begleite(akk, ['0:1.95@${(0.2 + 0.02 * f).toStringAsFixed(2)} 2:1.95@${(0.2 + 0.02 * f).toStringAsFixed(2)}'], takt: ab(f), um: 12);
  }
  final floete = p.stimme('floete', linie: LinienArt.altflote, pegel: -21.5, hall: 0.3, lage: 0.3, locker: 0.014);
  floete
    ..spiele('r:2 A5:1 E5:1 | F#5:1 D5:1 B4:2 |', takt: ab(8), v: 0.42)
    ..spiele(gegen, takt: ab(11), v: 0.5)
    ..spiele('A5:2 C#6:2 | D6:1.5 C#6:.5 B5:2 | A5:1 B5:1 C#6:2 | D6:2 E6:2 |', takt: ab(13), v: 0.56);
  final balg = p.stimme('akkordeon', klang: akkordeon, pegel: -26, hall: 0.24, lage: -0.1, locker: 0.01);
  for (var f = 9; f <= 14; f++) {
    balg.begleite(akk, const ['0.5:.4@.3 1.5:.4@.28 2.5:.4@.3 3.5:.4@.28'], takt: ab(f));
  }
  final zupft = p.stimme('harfe', klang: harfe, pegel: -25, hall: 0.34, lage: 0.4, locker: 0.01);
  for (var f = 10; f <= 14; f++) {
    zupft.zerlege('D3+A3+D4+F#4+A4 B2+F#3+B3+D4+F#4', '01234321', takt: ab(f), v: 0.34);
  }
  // Das elfte war von Herrn Wenk. Er hat sich draufgesetzt.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -21.5, hall: 0.2, lage: 0.1, locker: 0.014)
    ..spiele('D2:1 r:1 A2:.5 r:1.5 | B2:1 r:1 G2:.5 r:1.5 |', takt: ab(11), v: 0.52)
    ..spiele('D3:1 A2:1 C#3:1 E3:1 | D3:1 F#3:1 G3:1 B3:1 |', takt: ab(14), v: 0.5);
  p.stimme('wirbel', klang: beckenwirbel, pegel: -33, hall: 0.4, lage: 0.2).spiele('r:4 | A4:4 |', takt: ab(14), v: 0.4);
  // Zwei Uhr elf.
  p.stimme('ersterton', linie: LinienArt.geige, pegel: -19, hall: 0.46, lage: 0.05, locker: 0.004).spiele('r:2 A4:2 | A4:4 | A4:2 r:2 |', takt: 29, v: 0.4);
  p.stimme('glas', klang: glas, pegel: -27, hall: 0.6, lage: 0.3, locker: 0.01).spiele('r:2 A5:2 | r:4 | r:2 A4:2 | D6:4 |', takt: 29, v: 0.32);
  // Danach ist es ein anderes Haus.
  klavier
    ..begleite('D3+F#3+A3/A2+E3+C#4 B2+F#3+D4/G2+D3+B3 D3+F#3+A3/A2+E3+C#4 G2+D3+B3 E3+G3+B3/A2+G3+C#4 F#3+A3+D4/B2+F#3+D4 G2+D3+B3/A2+E3+C#4 D3+F#3+A3 D3+F#3+A3 r', const ['0:1.9@.28 2:1.9@.24'], takt: 32)
    ..spiele('F#4:1 E4:.5 F#4:.5 A4:2 | G4:.5 F#4:.5 E4:1 D4:2 | F#4:1 E4:.5 F#4:.5 A4:2 | B4:3 A4:1 | G4:1 B4:1 A4:1 G4:1 | F#4:1 A4:1 D5:2 | B4:1 G4:1 E4:1 C#4:1 | D4:4 | r:4 | r:4 |', takt: 32, v: 0.4);
  cello.spiele('D3:2 C#3:2 | B2:2 G2:2 | D3:2 C#3:2 | G2:4 | E3:2 A2:2 | D3:2 B2:2 | G2:2 A2:2 | D3:4 | D3:4 |', takt: 32, v: 0.42);
  streicher.begleite('D4+F#4+A4 B3+D4+F#4 D4+F#4+A4 B3+D4+G4 B3+E4+G4 A3+D4+F#4 B3+D4+G4 A3+D4+F#4 A3+D4+F#4', const ['0:3.9@.3'], takt: 32);
  return p;
}

/// „Welche Zeile“: Das Cello stellt eine Frage, und dann sagt es nichts mehr. Das
/// Schwerste daran sind die Takte, in denen keiner spielt. Hedda antwortet mit den
/// vier Tönen, die sie schon immer hatte: C, A, F, E.
Partitur welcheZeile() {
  final p = Partitur(tempo: 62, zaehler: 4, takte: 26, raum: Raum.gewoelbe, samen: 101, glanz: 0.35);
  p.stimme('cello', linie: LinienArt.cello, pegel: -20, hall: 0.4, lage: -0.2, locker: 0.02)
    ..spiele('D3:.5 D3:.5 F3:1 E3:.5 D3:.5 F3:.5 E3:.5 | A3:3 r:1 |', takt: 2, v: 0.46)
    ..spiele('D3:.5 D3:.5 G3:1 F3:.5 E3:.5 G3:.5 F3:.5 | A#3:2 A3:1 r:1 |', takt: 8, v: 0.46)
    ..spiele('F3:2 E3:2 | D3:2 C3:2 | A#2:3 C3:1 | F2:4 |', takt: 18, v: 0.42)
    ..spiele('F2:4 | C3:2 F2:2 |', takt: 23, v: 0.38);
  p.stimme('klavier', klang: pedalklavier, pegel: -22, hall: 0.4, lage: 0.1, locker: 0.02)
    ..begleite('D3+A3 r D3+A3+F4 A2+E3+C4 r D3+A3+F4 G2+D3+A#3 r A2+E3+C#4 r D3+A3+F4 A#2+F3+D4', const ['0:3.9@.26'], takt: 3)
    ..spiele('r:4 | r:2 A4:1 C5:1 | D5:4 | r:3 F4:1 |', takt: 4, v: 0.3)
    ..spiele('r:4 | r:2 A4:1 C#5:1 | E5:4 | r:2 D5:2 |', takt: 10, v: 0.3)
    ..begleite('G2+D3+A#3 A2+E3+G3+C#4 r F2+C3+A3 D3+A3+F4/A#2+F3+D4 G2+D3+A#3/C3+G3+E4 F2+C3+A3 F2+C3+A3 r', const ['0:1.95@.28 2:1.95@.24'], takt: 15);
  // Wer liest, atmet am Ende der Zeile.
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.55, lage: 0)
    ..begleite('D3+A3+F4 r r D3+A3+D4 D3+G3+D4 r', const ['0:3.9@.24'], takt: 5)
    ..begleite('F3+A3+C4 F3+A3+D4/F3+A#3+D4 D3+G3+A#3/E3+G3+C4 F3+A3+C4 F3+A3+C4', const ['0:3.9@.3'], takt: 18);
  p.stimme('hedda', klang: celesta, pegel: -25, hall: 0.6, lage: 0.35, locker: 0.02)
    ..spiele('C5:1 A4:1 F4:1 r:1 |', takt: 14, v: 0.34)
    ..spiele('C5:1 A4:1 F4:1 E4:1 | r:4 | r:4 | C6:1 A5:1 F5:1 E5:1 | r:4 | r:4 | C5:1 A4:1 F4:1 E4:1 | r:4 |', takt: 18, v: 0.38);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -23, hall: 0.5, lage: 0.25, locker: 0.02).spiele('A4:2 G4:1 A4:1 | F4:2 G4:1 A4:1 | A#4:2 G4:2 | A4:4 |', takt: 18, v: 0.36);
  // Der Mast vor dem Fenster blinkt, und sie zählt mit.
  p.stimme('mast', klang: glas, pegel: -34, hall: 0.6, lage: -0.5, locker: 0.004)
      .spiele('A5:4 | r:4 | A5:4 | r:4 | A5:4 | r:4 | A5:4 | r:4 | A5:4 | r:4 | A5:4 | r:4 | A5:4 | r:4 | A5:4 | r:4 |', takt: 1, v: 0.26);
  return p;
}

/// „Angekommen“: Oben „Ich komme wieder nicht“, unten der Rest. Zum ersten Mal hat das
/// Laternenlied seinen letzten Ton. Das tiefe A ist sauber, und in der Mitte läuft das
/// dünne Ende aus dem Knoten vom Frühjahr mit.
Partitur angekommen() {
  final p = Partitur(tempo: 164, zaehler: 6, takte: 50, raum: Raum.saal, samen: 211, glanz: 0.75);
  const ganz = 'r:5 A3:1 | D4:2 D4:1 F#4:1 D4:1 F#4:1 | A4:3 F#4:2 D4:1 | E4:1 E4:1 E4:1 E4:1 F#4:1 E4:1 | D4:5 r:1 |';
  const akk = 'D3+F#3+A3 D3+F#3+A3/B2+F#3+A3 E3+G3+C#4 D3+F#3+A3', bass = 'D2:2 r:1 A2:2 r:1 | D2:2 r:1 B1:2 r:1 | E2:2 r:1 A1:2 r:1 | D2:2 r:1 D2:2 r:1 |';
  // Die obere Hälfte, mit einem schiefen Schnitt.
  p.stimme('oben', klang: zither, pegel: -20.5, hall: 0.36, lage: 0.28, locker: 0.014)
    ..spiele('A4:3 F#4:2 E4:1 | D4:4 r:2 |', takt: 1, v: 0.46)
    ..spiele('A4:3 F#4:2 E4:1 | D4:3 E4:3 |', takt: 5, v: 0.48)
    // Außen herum und unter sich selber durch.
    ..spiele('A4:1 B4:1 D5:1 E5:2 D5:1 | B4:3 A4:3 | G4:2 A4:1 B4:2 E4:1 | F#4:5 r:1 |', takt: 27, v: 0.46);
  // Die untere. Sie traut sich.
  p.stimme('cello', linie: LinienArt.cello, pegel: -20.5, hall: 0.36, lage: -0.3, locker: 0.02)
    ..spiele('F#3:2 G3:1 A3:3 | B3:2 A3:1 G3:2 F#3:1 | E3:3 A3:2 G3:1 | F#3:5 r:1 |', takt: 7, v: 0.48)
    ..spiele('D3:6 | B2:6 | C#3:3 A2:3 | D3:6 |', takt: 16, v: 0.4)
    ..spiele('G3:6 | F#3:6 | E3:6 | A2:6 | G3:6 | E3:6 | F#3:3 D3:3 | A2:6 |', takt: 19, v: 0.42)
    ..spiele('F#3:2 G3:1 A3:3 | B3:2 A3:1 G3:2 F#3:1 | E3:3 A3:2 G3:1 | F#3:5 r:1 |', takt: 32, v: 0.52)
    ..spiele('D3:6 | B2:6 | C#3:3 A2:3 | D3:6 |', takt: 36, v: 0.5)
    ..spiele('D3:6 | A2:6 | D3:6 | D3:6 | D3:6 |', takt: 41, v: 0.4);
  p.stimme('harfe', klang: harfe, pegel: -24, hall: 0.36, lage: 0.42, locker: 0.01)
    ..zerlege('D3+A3+D4+F#4 B2+F#3+B3+D4 D3+A3+D4+F#4 G2+D3+G3+B3 D3+A3+D4+F#4 B2+F#3+B3+D4 D3+A3+D4+F#4 G2+D3+G3+B3 A2+E3+A3+C#4 D3+A3+D4+F#4', '012321', takt: 1, v: 0.3)
    ..zerlege('D3+A3+D4+F#4 D3+A3+D4+F#4 A2+E3+G3+C#4 D3+A3+D4+F#4', '012321', takt: 32, v: 0.36)
    ..zerlege('D3+A3+D4+F#4 A2+E3+G3+C#4 D3+A3+D4+F#4 D3+A3+D4+F#4', '012321', takt: 41, v: 0.32);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20.5, hall: 0.26, lage: -0.22, locker: 0.014)
    ..spiele(ganz, takt: 11, v: 0.5)
    ..spiele(_alle, takt: 19, v: 0.5, um: 12)
    ..spiele('r:6 | F#4:3 A4:2 G4:1 | F#4:3 D4:3 | C#4:3 B3:2 C#4:1 | D4:6 |', takt: 31, v: 0.44)
    ..spiele(ganz, takt: 35, v: 0.52);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.3, lage: 0.25, locker: 0.014)
    ..spiele(ganz, takt: 15, v: 0.5, um: 12)
    ..spiele(ganz, takt: 31, v: 0.56, um: 12)
    ..spiele(ganz, takt: 35, v: 0.56, um: 12);
  // „Mit mir.“ Noch einmal. Und noch einmal, weil es so schön war.
  p.stimme('spieluhr', klang: spieluhr, pegel: -25, hall: 0.46, lage: 0.4, locker: 0.016)
    ..spiele('E5:1 E5:1 E5:1 E5:1 F#5:1 E5:1 | D5:5 r:1 | r:3 F#5:1 E5:2 | D5:6 | r:4 E5:2 | D5:6 |', takt: 41, v: 0.4)
    ..spiele(ganz, takt: 35, v: 0.34, um: 12);
  p.stimme('klavier', klang: filzklavier, pegel: -24, hall: 0.24, lage: 0.1, locker: 0.01)
    ..begleite(akk, _wiegt, takt: 12)
    ..begleite(akk, _wiegt, takt: 16)
    ..begleite(_alleAkk, _wiegt, takt: 19)
    ..begleite(akk, _wiegt, takt: 32)
    ..begleite(akk, _wiegt, takt: 36);
  p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.16, lage: 0, locker: 0.007)
    ..spiele(bass, takt: 12, v: 0.5)
    ..spiele(bass, takt: 16, v: 0.52)
    ..spiele(_alleBass, takt: 19, v: 0.52)
    ..spiele(bass, takt: 32, v: 0.56)
    ..spiele(bass, takt: 36, v: 0.56);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.46, lage: 0)
    ..begleite(_alleAkk, const ['0:5.9@.32'], takt: 19, um: 12)
    ..begleite('D4+F#4+A4 B3+D4+F#4 C#4+E4+G4 D4+F#4+A4', const ['0:5.9@.4'], takt: 32)
    ..begleite('D4+F#4+A4 B3+D4+F#4 C#4+E4+G4 D4+F#4+A4', const ['0:5.9@.42'], takt: 36)
    ..begleite('A3+D4+F#4 A3+C#4+E4 A3+D4+F#4 A3+D4+F#4 A3+D4+F#4 A3+D4+F#4', const ['0:5.9@.26'], takt: 41);
  p.stimme('akkordeon', klang: akkordeon, pegel: -25.5, hall: 0.26, lage: -0.12, locker: 0.01)
    ..begleite(akk, const ['0:2.8@.34 3:2.8@.3'], takt: 32)
    ..begleite(akk, const ['0:2.8@.36 3:2.8@.32'], takt: 36);
  p.stimme('besen', klang: besenTipp, pegel: -29, hall: 0.12, lage: 0.2, locker: 0.004)
    ..muster('5.34.3', takt: 12, anzahl: 16)
    ..muster('5.34.3', takt: 32, anzahl: 8);
  _tiefesA(p, const [11, 31, 40, 48], klirrt: false);
  p.stimme('heim', klang: pedalklavier, pegel: -24, hall: 0.4, lage: -0.1, locker: 0.02).spiele('D2:6 | r:6 |', takt: 47, v: 0.4);
  return p;
}

/// „Bei mir ist alles vollständig“, das Verhör an der Pforte. Fünf Schläge, fünf
/// Buchstaben. Er drückt beim Schreiben so auf, dass man es auf der nächsten Seite noch hört.
Partitur verhoerPforte() {
  final p = Partitur(tempo: 108, zaehler: 5, takte: 32, raum: Raum.zimmer, samen: 235, glanz: 0.7);
  const akkA = 'D3+F3+A3 D3+G3+A#3 E3+G3+C#4 D3+F3+A3 A#2+F3+D4 G2+D3+A#3 A2+G3+C#4 D3+F3+A3';
  const akkB = 'F3+A3+C4 C3+G3+E4 D3+A3+F4 A2+E3+C#4 A#2+F3+D4 F3+A3+C4 E3+G3+A#3 A2+E3+C#4';
  const bassA = 'D2:1 r:2 A1:1 r:1 | G1:1 r:2 D2:1 r:1 | A1:1 r:2 E2:1 r:1 | D2:1 r:2 A1:1 r:1 | A#1:1 r:2 F2:1 r:1 | G1:1 r:2 D2:1 r:1 | A1:1 r:2 C#2:1 r:1 | D2:1 r:2 D2:1 r:1 |';
  const bassB = 'F2:1 r:2 C2:1 r:1 | C2:1 r:2 E2:1 r:1 | D2:1 r:2 A1:1 r:1 | A1:1 r:2 C#2:1 r:1 | A#1:1 r:2 F2:1 r:1 | F2:1 r:2 A1:1 r:1 | E2:1 r:2 G1:1 r:1 | A1:1 r:2 A1:1 r:1 |';
  // Fünf Buchstaben, waagerecht.
  const wort = 'D3:1 F3:1 A3:1 G#3:1 A3:1 | A#3:1 A3:1 G3:1 D3:2 | C#3:1 E3:1 G3:1 A#3:1 G3:1 | F3:2 D3:2 r:1 | D3:1 F3:1 A#3:1 A3:1 A#3:1 | D4:1 A#3:1 G3:1 D3:2 | C#3:1 E3:1 A3:1 G3:1 E3:1 | D3:3 r:2 |';
  const leer = 'A4:2 G4:1 F4:2 | E4:3 G4:2 | F4:2 E4:1 D4:2 | C#4:3 r:2 | D4:2 F4:1 A#4:2 | A4:3 F4:2 | G4:2 E4:1 A#4:2 | A4:3 r:2 |';
  p.stimme('bass', klang: pizzicato, pegel: -21, hall: 0.16, lage: 0, locker: 0.006)
    ..spiele(bassA, v: 0.5)
    ..spiele(bassA, takt: 9, v: 0.52)
    ..spiele(bassB, takt: 17, v: 0.5)
    ..spiele(bassA, takt: 25, v: 0.52);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.24, lage: -0.15, locker: 0.012)
    ..spiele(wort, v: 0.5)
    ..spiele(wort, takt: 9, v: 0.52)
    ..spiele(wort, takt: 25, v: 0.52);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -23, hall: 0.28, lage: 0.3, locker: 0.014)
    ..spiele(leer, takt: 17, v: 0.46)
    ..spiele('r:5 | r:2 D5:1 A#4:2 | r:5 | r:2 A4:1 F4:2 | r:5 | r:2 D5:1 G4:2 | r:5 | r:2 F4:1 D4:2 |', takt: 9, v: 0.4)
    ..spiele('r:5 | r:2 D5:1 A#4:2 | r:5 | r:2 A4:1 F4:2 | r:5 | r:2 D5:1 G4:2 | r:5 | r:5 |', takt: 25, v: 0.4);
  p.stimme('klavier', klang: filzklavier, pegel: -25, hall: 0.2, lage: 0.15, locker: 0.008)
    ..begleite(akkA, const ['1:.4@.32 2:.4@.28 4:.4@.3'], v: 0.32)
    ..begleite(akkA, const ['1:.4@.34 2:.4@.3 4:.4@.32'], takt: 9, v: 0.34)
    ..begleite(akkB, const ['0:2.8@.32 3:1.8@.28'], takt: 17, v: 0.32)
    ..begleite(akkA, const ['1:.4@.34 2:.4@.3 4:.4@.32'], takt: 25, v: 0.34);
  // Der Stift hängt an einer Schnur. Die Uhr geht elf Minuten nach.
  p.stimme('stift', klang: randschlag, pegel: -32, hall: 0.2, lage: 0.4, locker: 0.004)
    ..muster('..4.....3.', takt: 1, anzahl: 16)
    ..muster('..4.....3.', takt: 25, anzahl: 8);
  p.stimme('uhr', klang: uhrtick, pegel: -31, hall: 0.18, lage: -0.5, locker: 0.003).muster('.4.3.4.3.4', takt: 1, anzahl: 32);
  // Zwei Uhr elf steht noch auf der Seite dahinter.
  p.stimme('abdruck', klang: celesta, pegel: -28, hall: 0.5, lage: 0.4, locker: 0.02)
    ..spiele('r:4 A5:1 | r:5 | r:4 A5:1 | r:5 | r:4 A5:1 | r:5 | r:4 A5:1 | r:5 |', takt: 17, v: 0.34)
    ..spiele('r:5 | r:5 | A5:5 |', takt: 30, v: 0.3);

  // --- Der Druck: Unter der Jacke steckt ein Blatt ---
  p.stimme('hut', klang: hihat, pegel: -30, hall: 0.1, lage: 0.24, locker: 0.003, stamm: 'spannung').muster('5.33.53.33', anzahl: 32, dauer: 0.1);
  p.stimme('herz', klang: herzschlag, pegel: -26, hall: 0.08, locker: 0, stamm: 'spannung').muster('8.7...8.7.', anzahl: 32, dauer: 0.5);
  p.stimme('tief', klang: bassStreicher, pegel: -26, hall: 0.2, stamm: 'spannung')
    ..spiele('D2:5 | G1:5 | A1:5 | D2:5 | A#1:5 | G1:5 | A1:5 | D2:5 |', v: 0.46)
    ..spiele('D2:5 | G1:5 | A1:5 | D2:5 | A#1:5 | G1:5 | A1:5 | D2:5 |', takt: 9, v: 0.48)
    ..spiele('F2:5 | C2:5 | D2:5 | A1:5 | A#1:5 | F2:5 | E2:5 | A1:5 |', takt: 17, v: 0.5)
    ..spiele('D2:5 | G1:5 | A1:5 | D2:5 | A#1:5 | G1:5 | A1:5 | D2:5 |', takt: 25, v: 0.5);
  p.stimme('zitter', klang: zitterstreicher, pegel: -27, hall: 0.36, lage: 0.16, stamm: 'spannung')
    ..begleite(akkA, const ['0:4.9@.34'], um: 12, v: 0.34)
    ..begleite(akkA, const ['0:4.9@.38'], takt: 9, um: 12, v: 0.38)
    ..begleite(akkB, const ['0:4.9@.44'], takt: 17, um: 12, v: 0.44)
    ..begleite(akkA, const ['0:4.9@.38'], takt: 25, um: 12, v: 0.38);
  return p;
}
