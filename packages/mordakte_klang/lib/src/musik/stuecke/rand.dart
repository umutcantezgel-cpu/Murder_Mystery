import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';

// Das Bild ohne Rand, ein Samstag im Oktober. Von drei Metern zwanzig sind zwei
// Meter achtzig übrig, das sind sieben Achtel. Darum hat der Hochzeitswalzer hier
// sieben Takte, wo er acht haben müsste: Rechts fehlt der letzte. Erst wenn der
// Rand wieder dran ist, kommt der achte Takt, und in dem läuft der Hund. Dazu
// Tante Eddas Lied vom Reh am Bach und ein Satz, der dreiundvierzig Jahre lang
// bei „dass“ aufhört. Alles ist für dieses Spiel geschrieben.

const _walzer = 'D5:1 B4:.5 C5:.5 D5:1 | G5:2 D5:1 | E5:1 C5:.5 D5:.5 E5:1 | A5:2 E5:1 | D5:1 C5:.5 B4:.5 A4:1 | B4:1 G4:.5 A4:.5 B4:1 | A4:1 D5:1 F#4:1 |';
const _walzerZwei = 'D5:1 B4:.5 C5:.5 D5:1 | B5:2 G5:1 | E5:1 C5:.5 D5:.5 E5:1 | C6:2 A5:1 | B5:1 A5:.5 G5:.5 F#5:1 | G5:1 E5:.5 D5:.5 C5:1 | B4:1 A4:1 F#4:1 |';
const _walzerAkk = 'G3+B3+D4 G3+B3+D4 G3+C4+E4 A3+C4+E4 F#3+C4+D4 G3+B3+E4 F#3+C4+D4';
const _walzerZweiAkk = 'G3+B3+D4 G3+B3+D4 G3+C4+E4 A3+C4+E4 F#3+C4+D4 G3+C4+E4 F#3+C4+D4';
const _walzerBass = 'G2:1 r:2 | B2:1 r:2 | C3:1 r:2 | A2:1 r:2 | D2:1 r:2 | E2:1 r:2 | D2:1 r:2 |';
const _walzerZweiBass = 'G2:1 r:2 | G2:1 r:2 | C3:1 r:2 | A2:1 r:2 | D2:1 r:2 | C2:1 r:2 | D2:1 r:2 |';

/// Eine Gegenstimme, die immer eine Terz oder Sexte tiefer mitlacht.
const _unter = 'B4:1 G4:.5 A4:.5 B4:1 | B4:2 B4:1 | C5:1 A4:.5 B4:.5 C5:1 | C5:2 C5:1 | F#4:1 A4:.5 G4:.5 F#4:1 | G4:1 E4:.5 F#4:.5 G4:1 | F#4:1 A4:1 C4:1 |';
const _unterZwei = 'B4:1 G4:.5 A4:.5 B4:1 | D5:2 B4:1 | C5:1 A4:.5 B4:.5 C5:1 | E5:2 C5:1 | D5:1 C5:.5 B4:.5 A4:1 | C5:1 G4:.5 F#4:.5 E4:1 | D4:1 C4:1 C4:1 |';

// „Das Reh am Bach“, alle vier Strophen. Es stirbt nicht.
const _reh =
    'G4:1.5 A4:.5 G4:1 | E4:2 C4:1 | D4:1.5 E4:.5 F4:1 | E4:3 | G4:1.5 A4:.5 B4:1 | C5:2 A4:1 | G4:1 F4:1 D4:1 | C4:2 r:1 | D4:1 F4:1 A4:1 | G4:2 E4:1 | D4:1 F4:1 A4:1 | G4:3 | C5:1.5 B4:.5 A4:1 | G4:2 E4:1 | F4:1 E4:1 D4:1 | C4:2 r:1 |';
const _rehTerz =
    'E4:1.5 F4:.5 E4:1 | C4:2 G3:1 | B3:1.5 C4:.5 D4:1 | C4:3 | E4:1.5 F4:.5 G4:1 | A4:2 F4:1 | E4:1 D4:1 B3:1 | C4:2 r:1 | F3:1 A3:1 F4:1 | E4:2 C4:1 | F3:1 A3:1 F4:1 | D4:3 | A4:1.5 G4:.5 F4:1 | E4:2 C4:1 | D4:1 C4:1 B3:1 | C4:2 r:1 |';
const _rehAkk =
    'G3+C4+E4 G3+C4+E4 G3+B3+F4 G3+C4+E4 G3+B3+F4 A3+C4+F4 G3+B3+F4 G3+C4+E4 A3+D4+F4 G3+C4+E4 A3+D4+F4 G3+B3+F4 A3+C4+F4 G3+C4+E4 G3+B3+F4 G3+C4+E4';
const _rehBass =
    'C3:1 r:2 | G2:1 r:2 | G2:1 r:2 | C3:1 r:2 | G2:1 r:2 | F2:1 r:2 | G2:1 r:2 | C2:1 r:2 | D2:1 r:2 | E2:1 r:2 | F2:1 r:2 | G2:1 r:2 | F2:1 r:2 | C2:1 r:2 | G2:1 r:2 | C2:1 r:2 |';

/// „Ich wünsche euch, dass immer einer fragt, wo der andere ist.“ Die erste Silbe
/// ist der Auftakt und steht im Takt davor.
const _wunsch = ['G4:2 A4:1', 'B4:2 A4:1', 'C5:2 B4:1', 'D5:2 B4:1', 'E5:1 D5:1 C5:1', 'B4:1 A4:1 F#4:1', 'G4:3', 'r:3'];
const _wunschAkk = 'G2+D3+B3 G2+D3+B3 A2+E3+C4 B2+D3+G3 C3+E3+G3 D3+F#3+C4 G2+D3+B3 G2+D3+B3';

/// So weit kommt der Satz: [takte] Takte, dann ist Stille.
String _wunschBis(int takte) => '${[for (var i = 0; i < 8; i++) i < takte ? _wunsch[i] : 'r:3'].join(' | ')} |';

/// „Alle lachen über“, G-Dur: Der Walzer von damals. Alle sieben Takte fängt
/// jemand von vorn an, denn weiter geht das Bild nicht. Auf die Zwei tropft es.
Partitur alleLachen() {
  final p = Partitur(tempo: 146, zaehler: 3, takte: 78, raum: Raum.saal, samen: 2208, glanz: 0.8);
  const hopp = ['1:.42@.4 2:.42@.34'];
  p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.14, lage: 0, locker: 0.008)
    ..spiele('G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 |', takt: 1, v: 0.5)
    ..spiele('$_walzerBass $_walzerZweiBass', takt: 5, v: 0.58)
    ..spiele('$_walzerBass $_walzerZweiBass', takt: 19, v: 0.62)
    ..spiele('r:3 | G2:3 | D2:2 r:1 | r:3 | r:3 | A2:3 | E2:2 r:1 | r:3 | r:3 | B2:3 | D2:2 r:1 | r:3 |', takt: 33, v: 0.46)
    ..spiele(_rehBass, takt: 45, v: 0.52)
    ..spiele('$_walzerBass $_walzerZweiBass', takt: 61, v: 0.64)
    ..spiele('G2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 |', takt: 75, v: 0.44);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -25.5, hall: 0.16, lage: -0.35, locker: 0.008)
    ..begleite('G3+B3+D4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4', hopp, takt: 1)
    ..begleite('$_walzerAkk $_walzerZweiAkk', hopp, takt: 5)
    ..begleite('$_walzerAkk $_walzerZweiAkk', hopp, takt: 19)
    ..begleite(_rehAkk, hopp, takt: 45)
    ..begleite('$_walzerAkk $_walzerZweiAkk', hopp, takt: 61)
    ..begleite('G3+B3+D4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4', const ['1:.42@.28 2:.42@.24'], takt: 75);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.24, lage: 0.2, locker: 0.012)
    ..spiele(_walzer, takt: 5, v: 0.52)
    ..spiele(_walzerZwei, takt: 12, v: 0.56)
    ..spiele(_unter, takt: 19, v: 0.42)
    ..spiele(_unterZwei, takt: 26, v: 0.44)
    ..spiele(_walzer, takt: 61, v: 0.56)
    ..spiele(_walzerZwei, takt: 68, v: 0.6);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20.5, hall: 0.3, lage: -0.2, locker: 0.014)
    ..spiele(_walzer, takt: 19, v: 0.52)
    ..spiele(_walzerZwei, takt: 26, v: 0.56)
    ..spiele(_unter, takt: 61, v: 0.46)
    ..spiele(_unterZwei, takt: 68, v: 0.5);
  // „Ich wünsche euch, dass …“ Dreimal steht einer auf, und dreimal hört er auf.
  p.stimme('cello', linie: LinienArt.cello, pegel: -19.5, hall: 0.32, lage: 0.5, locker: 0.018)
      .spiele('r:2 D3:1 | G3:2 A3:1 | B3:1 A3:1 r:1 | r:3 | r:2 E3:1 | A3:2 B3:1 | C4:1 B3:1 r:1 | r:3 | r:2 F#3:1 | B3:2 C4:1 | D4:1 C4:1 r:1 | r:3 |', takt: 33, v: 0.54);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.4, lage: -0.1)
    ..begleite('r G3+B3+D4 D3+A3+C4 r r A3+C4+E4 G3+B3+E4 r r B3+D4+F#4 A3+C4+D4 r', const ['0:2.6@.34'], takt: 33)
    ..begleite(_rehAkk, const ['0:2.9@.26'], takt: 45);
  // Tante Edda singt. Sie singt es ganz.
  p.stimme('edda', klang: akkordeon, pegel: -22.5, hall: 0.26, lage: 0.3, locker: 0.02)
    ..spiele(_reh, takt: 45, v: 0.5, um: 12)
    ..begleite('G4+B4+D5 F#4+C5+D5', const ['0:2.8@.24'], takt: 75);
  // Der Eimer hat Talent.
  p.stimme('eimer', klang: celesta, pegel: -26, hall: 0.5, lage: 0.65, locker: 0.004)
    ..spiele('r:1 D6:1 r:1 | r:3 | r:1 B5:1 r:1 | r:3 |', takt: 1, v: 0.5)
    ..spiele('r:3 | r:3 | r:3 | r:1 G5:1 r:1 | r:3 | r:3 | r:3 | r:1 A5:1 r:1 | r:3 | r:3 | r:3 | r:1 D6:1 r:1 |', takt: 33, v: 0.52)
    ..spiele('r:1 D6:1 r:1 | r:3 | r:1 B5:1 r:1 | r:1 G5:1 r:1 |', takt: 75, v: 0.46);
  p.stimme('floete', linie: LinienArt.altflote, pegel: -22, hall: 0.3, lage: -0.5, locker: 0.014)
    ..spiele(_rehTerz, takt: 45, v: 0.38, um: 12)
    ..spiele('r:3 | r:1 D5:.5 B4:.5 G4:1 | r:3 | r:1 E5:.5 C5:.5 A4:1 | r:3 | r:1 B4:.5 G4:.5 E4:1 | r:3 |', takt: 19, v: 0.42)
    ..spiele('r:3 | r:1 D5:.5 G5:.5 B5:1 | r:3 | r:1 E5:.5 A5:.5 C6:1 | r:3 | r:1 C5:.5 E5:.5 G5:1 | r:3 |', takt: 68, v: 0.44);
  p.stimme('besen', klang: besenTipp, pegel: -28, hall: 0.12, lage: -0.15, locker: 0.004)
    ..muster('5.3.3.', takt: 5, anzahl: 14)
    ..muster('5.4.4.', takt: 19, anzahl: 14)
    ..muster('4.3.3.', takt: 45, anzahl: 16)
    ..muster('6.4.44', takt: 61, anzahl: 14);
  return p;
}

/// „Neununddreißig“, e-Moll: Vierzig Uhren ticken zehn Takte lang, und einmal
/// fehlt ein Schlag. Vier Leute sagen aus, einer nach dem anderen: Da war niemand.
/// Und jedes Mal sagt der Bass dazu denselben halben Satz.
Partitur neununddreissig() {
  final p = Partitur(tempo: 96, zaehler: 4, takte: 40, raum: Raum.saal, samen: 3940, glanz: 0.6);
  const akk = 'E3+G3+B3 E3+G3+B3 E3+G3+B3 E3+G3+C4 A3+C4+E4 F#3+A3+D#4 r r r r';
  final uhr = p.stimme('uhren', klang: uhrtick, pegel: -28, hall: 0.3, lage: -0.3, locker: 0);
  final uhr2 = p.stimme('uhren2', klang: uhrtick, pegel: -34, hall: 0.45, lage: 0.5, locker: 0.003);
  final bass = p.stimme('bass', klang: pizzicato, pegel: -20.5, hall: 0.18, lage: 0, locker: 0.008);
  final traeger = p.stimme('traeger', klang: bassStreicher, pegel: -20, hall: 0.3, lage: 0.35, locker: 0.012);
  final vibra = p.stimme('vibraphon', klang: vibraphon, pegel: -26.5, hall: 0.4, lage: 0.3, locker: 0.012, nach: (b) => b.tremolo(4.2, 0.25));
  for (var k = 0; k < 4; k++) {
    final t = 10 * k + 1;
    uhr
      ..muster('7565', takt: t, anzahl: 5)
      ..muster('7.65', takt: t + 5)
      ..muster('7565', takt: t + 6, anzahl: 4);
    uhr2
      ..muster('.4.3.4.3', takt: t, anzahl: 5)
      ..muster('...3.4.3', takt: t + 5)
      ..muster('.4.3.4.3', takt: t + 6, anzahl: 4);
    bass.spiele('E2:1 r:1 B2:.5 r:1.5 | E2:1 r:1 G2:.5 F#2:.5 r:1 | E2:1 r:1 B2:.5 r:1.5 | C3:1 r:1 G2:.5 r:1.5 | A2:1 r:1 E2:.5 r:1.5 | B2:1 r:1 F#2:.5 B1:.5 r:1 | r:4 | r:4 | r:4 | r:4 |', takt: t, v: 0.52 + 0.03 * k);
    vibra.begleite(akk, const ['1:.7@.34 2.5:1.2@.3'], takt: t);
    // Nur der Träger.
    traeger.spiele('r:1 G2:.5 F#2:.5 E2:1 B1:1 | r:4 |', takt: t + 8, v: 0.5 + 0.03 * k);
  }
  // Cosima Rehbein stand bei ihren Äpfeln.
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.3, lage: -0.25, locker: 0.014)
    ..spiele('E4:.5 G4:.5 B4:1 A4:.5 G4:.5 F#4:1 | G4:1 E4:1 C4:2 | C4:.5 E4:.5 A4:1 G4:.5 F#4:.5 E4:1 | D#4:1 F#4:1 B4:2 | r:1 E4:.5 r:.5 E4:.5 r:1.5 |', takt: 3, v: 0.52)
    ..spiele('G4:4 | E4:4 | E4:4 | D#4:3 r:1 |', takt: 33, v: 0.32);
  // Herr Nachtweih war in der Stube, den zweiten Schlüssel holen.
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -19.5, hall: 0.28, lage: 0.15, locker: 0.014)
    ..spiele('E3:1.5 F#3:.5 G3:1 B3:1 | C4:1 B3:.5 G3:.5 E3:2 | A3:1.5 G3:.5 F#3:1 E3:1 | D#3:1 F#3:1 B3:2 | r:1 E3:.5 r:.5 E3:.5 r:1.5 |', takt: 13, v: 0.54)
    ..spiele('E3:2 G3:2 | C3:2 E3:2 | A3:2 C4:2 | B3:3 r:1 |', takt: 33, v: 0.36);
  // Frau Zobel hat telefoniert.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -20.5, hall: 0.3, lage: 0.45, locker: 0.01)
      .spiele('B4:.25 B4:.25 B4:.5 E5:.5 B4:.5 G4:.5 A4:.5 B4:1 | C5:.25 C5:.25 C5:.5 E5:.5 C5:.5 G4:.5 E4:.5 G4:1 | A4:.5 C5:.5 E5:1 D5:.5 C5:.5 A4:1 | B4:.5 A4:.5 F#4:.5 D#4:.5 B4:2 | r:1 E5:.5 r:.5 E5:.5 r:1.5 |', takt: 23, v: 0.5);
  // Tante Edda fehlt ein Gurkenbrot.
  p.stimme('geige', linie: LinienArt.geige, pegel: -20.5, hall: 0.36, lage: -0.45, locker: 0.016)
      .spiele('E5:2 D5:1 B4:1 | C5:1.5 B4:.5 G4:1 E4:1 | A4:1 C5:1 E5:1 F#5:1 | D#5:2 B4:2 | r:1 E5:.5 r:.5 E5:.5 r:1.5 |', takt: 33, v: 0.52);
  p.stimme('eimer', klang: celesta, pegel: -28, hall: 0.55, lage: 0.7, locker: 0.004)
    ..spiele('r:4 | r:1 B5:1 r:2 |', takt: 7, v: 0.42)
    ..spiele('r:4 | r:1 G5:1 r:2 |', takt: 17, v: 0.42)
    ..spiele('r:4 | r:1 B5:1 r:2 |', takt: 27, v: 0.42)
    ..spiele('r:4 | r:1 E6:1 r:2 |', takt: 37, v: 0.42);
  // Eine weiße Hand am Rand. Man merkt sie erst beim dritten Blatt.
  p.stimme('cello', linie: LinienArt.cello, pegel: -24, hall: 0.42, lage: 0.75, locker: 0.02)
    ..spiele('r:2 D3:2 | G3:3 r:1 |', takt: 19, v: 0.36)
    ..spiele('r:2 D3:2 | G3:2 A3:2 |', takt: 29, v: 0.4)
    ..spiele('r:3 D3:1 | G3:2 A3:2 |', takt: 39, v: 0.44);
  return p;
}

/// „Zum Zweiten“: Der Hammer ist oben und kommt nicht herunter. Zum Ersten, zum
/// Zweiten, zum … Danach geht es in Vierteln weiter, dann in Achteln. Der
/// Dreiklang, auf den alles wartet, kommt in diesem Stück nicht vor.
Partitur zumZweiten() {
  final p = Partitur(tempo: 116, zaehler: 4, takte: 48, raum: Raum.saal, samen: 1250, glanz: 0.75);
  const hacke = ['.5:.28@.44 1.5:.28@.36 2.5:.28@.44 3.5:.28@.36'];
  const ruf = 'r:1.5 A3:.5 D4:1 A3:1 | r:1.5 A3:.5 F#4:1 D4:1 | r:1.5 A3:.5 r:2 | r:4 |';
  const rufHoch = 'r:1.5 D4:.5 F#4:1 D4:1 | r:1.5 D4:.5 A4:1 F#4:1 | r:1.5 D4:.5 r:2 | r:4 |';
  const basslauf = 'D2:1 r:1 A2:1 r:1 | D2:1 r:1 F#2:1 A2:1 | D2:1 r:3 | r:4 |';
  const dsept = 'D3+F#3+C4 D3+F#3+C4 D3+F#3+C4 r';
  final bass = p.stimme('bass', klang: pizzicato, pegel: -20, hall: 0.14, lage: 0, locker: 0.006)
    ..spiele('D2:1 r:1 A2:1 r:1 | D2:1 r:1 A2:1 r:1 | D2:1 r:1 A2:1 r:1 | D2:1 r:3 |', takt: 1, v: 0.54);
  final staccati = p.stimme('streicher', klang: staccato, pegel: -23, hall: 0.24, lage: -0.2, locker: 0.006)..begleite('r D3+F#3+C4 D3+F#3+C4 r', hacke, takt: 1);
  final klar = p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.24, lage: 0.25, locker: 0.01);
  final fagott = p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.22, lage: -0.1, locker: 0.01);
  final trompete = p.stimme('trompete', linie: LinienArt.trompete, pegel: -22.5, hall: 0.34, lage: 0.1, locker: 0.01);
  // Jedes Gebot einen halben Ton höher.
  for (var k = 0; k < 4; k++) {
    bass
      ..spiele(basslauf, takt: 5 + 4 * k, v: 0.56, um: k)
      ..spiele(basslauf, takt: 29 + 4 * k, v: 0.64, um: k);
    staccati
      ..begleite(dsept, hacke, takt: 5 + 4 * k, um: k)
      ..begleite(dsept, const ['.5:.28@.5 1.5:.28@.42 2.5:.28@.5 3.5:.28@.42'], takt: 29 + 4 * k, um: k);
    fagott
      ..spiele(ruf, takt: 5 + 4 * k, v: 0.56, um: k)
      ..spiele(ruf, takt: 29 + 4 * k, v: 0.6, um: k);
    klar.spiele(rufHoch, takt: 29 + 4 * k, v: 0.54, um: k);
    if (k > 1) trompete.spiele(rufHoch, takt: 29 + 4 * k, v: 0.4, um: k);
  }
  // Wer hat geboten? Die Dame mit dem Fächer? Der Herr mit der Nase?
  p.stimme('nasen', klang: pizzicato, pegel: -22.5, hall: 0.22, lage: 0.55, locker: 0.012)
    ..spiele('r:1 C5:.5 r:1 F#5:.5 r:1 |', takt: 8, v: 0.5)
    ..spiele('r:.5 G5:.25 G5:.25 r:1.5 Db5:.5 r:1 |', takt: 12, v: 0.5)
    ..spiele('D5:.5 r:1 G#5:.5 r:.5 D5:.25 G#5:.25 r:1 |', takt: 16, v: 0.5)
    ..spiele('r:.5 A5:.5 r:.5 Eb5:.5 A5:.5 r:.5 C6:.5 r:.5 |', takt: 20, v: 0.52)
    ..spiele('r:1 C5:.5 r:.5 F#5:.5 C5:.5 r:1 |', takt: 32, v: 0.5)
    ..spiele('r:.5 G5:.5 r:.5 Db5:.5 G5:.5 r:1.5 |', takt: 36, v: 0.52)
    ..spiele('D5:.5 r:.5 G#5:.5 D5:.5 r:.5 G#5:.5 B5:.5 r:.5 |', takt: 40, v: 0.52);
  p.stimme('gebot', klang: celesta, pegel: -25.5, hall: 0.4, lage: -0.6, locker: 0.006)
    ..spiele('r:3 F#5:1 |', takt: 8, v: 0.5)
    ..spiele('r:3 G5:1 |', takt: 12, v: 0.52)
    ..spiele('r:3 G#5:1 |', takt: 16, v: 0.54)
    ..spiele('r:3 A5:1 |', takt: 20, v: 0.56);
  // Dreiundvierzig Jahre, und jetzt sehen alle hin.
  bass.spiele('Bb2:2 F2:2 | Bb2:2 D2:2 | Eb2:2 Bb2:2 | Eb2:2 G2:2 | C2:2 G2:2 | C2:2 Eb2:2 | D2:2 A2:2 | D2:3 r:1 |', takt: 21, v: 0.52);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20, hall: 0.34, lage: -0.35, locker: 0.014)
    ..spiele('D5:1.5 C5:.5 Bb4:1 F4:1 | D5:1 F5:1 D5:2 | Eb5:1.5 D5:.5 C5:1 G4:1 | Eb5:1 G5:1 Eb5:2 | C5:1 Eb5:1 G5:1 F5:1 | Eb5:1 D5:1 C5:2 | D5:1 F#5:1 A5:1 C6:1 | A5:2 r:2 |', takt: 21, v: 0.54)
    ..spiele('r:4 | r:4 | r:4 | C6:4 |', takt: 45, v: 0.3);
  p.stimme('saal', klang: gedaempfteStreicher, pegel: -25, hall: 0.36, lage: 0.1).begleite('Bb3+D4+F4 Bb3+D4+F4 G3+Bb3+Eb4 G3+Bb3+Eb4 G3+C4+Eb4 G3+C4+Eb4 F#3+C4+D4 F#3+C4+D4', const ['0:3.9@.36'], takt: 21);
  p.stimme('zittern', klang: zitterstreicher, pegel: -27, hall: 0.4, lage: 0.2)
    ..begleite('F#3+C4+D4', const ['0:3.9@.3'], takt: 28)
    ..begleite('F#3+C4+D4 F#3+C4+D4 F#3+C4+Eb4 F#3+C4+D4', const ['0:3.98@.36'], takt: 45);
  // Zum Zweiten und ein Viertel. Zum Zweiten und drei Achtel.
  p.stimme('besen', klang: besenTipp, pegel: -25, hall: 0.14, lage: -0.15, locker: 0.003)
    ..muster('6...4...6...4...', takt: 1, anzahl: 3)
    ..muster('6...4...6...4...', takt: 5, anzahl: 3)
    ..muster('6...4...6...4...', takt: 9, anzahl: 3)
    ..muster('6...4...6...4...', takt: 13, anzahl: 3)
    ..muster('6...4...6...4...', takt: 17, anzahl: 3)
    ..muster('6...4...6...4...', takt: 29, anzahl: 3)
    ..muster('6.4.5.4.6.4.5.4.', takt: 33, anzahl: 3)
    ..muster('6.445.446.445.44', takt: 37, anzahl: 3)
    ..muster('6444544464445444', takt: 41, anzahl: 4);
  p.stimme('hammer', klang: randschlag, pegel: -23, hall: 0.4, lage: 0.05, locker: 0)
    ..spiele('r:3 A4:1 | r:4 |', takt: 3, v: 0.4)
    ..spiele('r:4 | r:4 | r:3 A4:.5 r:.5 | r:4 |', takt: 45, v: 0.4);
  p.stimme('herz', klang: herzschlag, pegel: -24, hall: 0.2, lage: 0).spiele('D2:2 D2:2 | D2:2 D2:2 | D2:4 | r:4 |', takt: 45, v: 0.5);
  return p;
}

/// „Das freie Ende“: eine Bank für zwei, unter einem Ahorn, bei Laternenlicht.
/// Ein Cello fängt den Satz an und kommt jedes Mal ein Stück weiter. Bis zum
/// Schluss kommt es hier nicht.
Partitur freiesEnde() {
  final p = Partitur(tempo: 76, zaehler: 3, takte: 44, raum: Raum.gewoelbe, samen: 4343, glanz: 0.35);
  p.stimme('klavier', klang: filzklavier, pegel: -23, hall: 0.36, lage: -0.2, locker: 0.02)
    ..begleite('G2+D3+B3 r C3+G3+E4 r', const ['0:2.9@.3'], takt: 1)
    ..begleite('G2+D3+B3 G2+D3+C4 r r E2+B2+G3 r C3+G3+E4 r', const ['0:2.9@.32'], takt: 5)
    ..begleite('G2+D3+B3 G2+D3+C4 A2+E3+C4 B2+F#3+D4 r r C3+G3+E4 D3+A3+C4', const ['0:2.9@.34'], takt: 13)
    ..begleite('E3+G3+B3 B2+F#3+D4 C3+G3+E4 G2+D3+B3 A2+E3+C4 E3+G3+B3 C3+E3+A3 D3+F#3+C4', const ['0:.9@.32 1:1.9@.24'], takt: 21)
    ..begleite(_wunschAkk.split(' ').take(6).join(' '), const ['0:2.9@.38'], takt: 29)
    ..begleite('r r G2+D3+B3 r C3+G3+E4 r G2+D3+A3 r r r', const ['0:2.9@.28'], takt: 35);
  // Blätter. Sie lassen sich Zeit.
  p.stimme('blaetter', klang: harfe, pegel: -25.5, hall: 0.5, lage: 0.4, locker: 0.03)
    ..spiele('r:3 | D5:.5 B4:.5 A4:.5 G4:.5 E4:1 | r:3 | r:1 E5:.5 D5:.5 B4:1 |', takt: 1, v: 0.34)
    ..spiele('r:3 | r:3 | r:1 G5:.5 E5:.5 D5:.5 B4:.5 | A4:3 | r:3 | B5:.5 G5:.5 E5:.5 D5:.5 B4:1 | r:3 | r:1 D5:.5 C5:.5 A4:1 |', takt: 5, v: 0.34)
    ..spiele('r:3 | r:3 | r:3 | r:3 | F#5:.5 D5:.5 B4:.5 A4:.5 F#4:1 | r:1 G5:.5 E5:.5 B4:1 | r:3 | r:3 |', takt: 13, v: 0.34)
    ..spiele('r:3 | r:3 | D6:.5 B5:.5 A5:.5 G5:.5 E5:.5 D5:.5 | r:3 | r:1 B5:.5 G5:.5 E5:1 | r:3 | r:3 | D5:.5 B4:.5 G4:.5 E4:.5 D4:1 | r:3 | G4:3 |', takt: 35, v: 0.3);
  p.stimme('cello', linie: LinienArt.cello, pegel: -18.5, hall: 0.38, lage: 0.25, locker: 0.024)
    ..spiele('r:2 D3:1 |', takt: 4, v: 0.42)
    ..spiele(_wunschBis(2), takt: 5, v: 0.5, um: -12)
    ..spiele('r:2 D3:1 |', takt: 12, v: 0.42)
    ..spiele(_wunschBis(4), takt: 13, v: 0.52, um: -12)
    ..spiele('r:2 D3:1 |', takt: 28, v: 0.44)
    ..spiele(_wunschBis(6), takt: 29, v: 0.56, um: -12);
  // Daneben sitzt jemand und fragt nicht.
  p.stimme('floete', linie: LinienArt.altflote, pegel: -21, hall: 0.44, lage: -0.35, locker: 0.02)
    ..spiele('B4:2 G4:1 | F#4:2 D4:1 | E4:1 G4:1 C5:1 | B4:3 | C5:2 A4:1 | G4:2 E4:1 | A4:1 G4:1 E4:1 | F#4:2 r:1 |', takt: 21, v: 0.4)
    ..spiele('r:3 | r:3 | B4:2 A4:1 | G4:3 | r:3 | r:3 | A4:2 G4:1 | A4:3 |', takt: 35, v: 0.34);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.5, lage: 0.05)
    ..begleite('G3+B3+E4 F#3+B3+D4 G3+C4+E4 G3+B3+D4 A3+C4+E4 G3+B3+E4 A3+C4+E4 A3+C4+D4', const ['0:2.95@.26'], takt: 21)
    ..begleite('G3+B3+D4 G3+B3+D4 A3+C4+E4 G3+B3+D4 G3+C4+E4 F#3+C4+D4', const ['0:2.95@.32'], takt: 29);
  return p;
}

/// „Guten Abend, alle zehn“: Jetzt hat der Walzer acht Takte. Im achten läuft
/// jedes Mal der Hund durchs Bild, mit der ganzen Kette Würste. Bei der dritten
/// Strophe summen alle mit, und der Satz geht zu Ende. Punkt.
Partitur alleZehn() {
  final p = Partitur(tempo: 152, zaehler: 3, takte: 94, raum: Raum.saal, samen: 5722, glanz: 0.95);
  const hopp = ['1:.42@.42 2:.42@.36'];
  const heimAkk = 'G3+B3+D4';
  const ganz = '$_walzerAkk $heimAkk $_walzerZweiAkk $heimAkk';
  const ganzBass = '$_walzerBass G2:1 r:2 | $_walzerZweiBass G2:1 r:2 |';
  // Zweimal links herum um den Flieder.
  const hund = 'E5:.5 F#5:.5 G5:.5 F#5:.5 E5:.5 D#5:.5 | E5:.5 B4:.5 G4:.5 B4:.5 E5:1 | A4:.5 B4:.5 C5:.5 B4:.5 A4:.5 G4:.5 | A4:.5 E4:.5 C4:.5 E4:.5 A4:1 | '
      'D5:.5 E5:.5 F#5:.5 E5:.5 D5:.5 C5:.5 | B4:.5 D5:.5 G5:.5 D5:.5 B4:1 | A4:.5 B4:.5 C5:.5 A4:.5 F#4:.5 A4:.5 | B4:.5 A4:.5 F#4:.5 D#4:.5 B3:1 |';
  const hundZwei = 'E5:.5 F#5:.5 G5:.5 F#5:.5 E5:.5 D#5:.5 | E5:.5 G5:.5 B5:.5 G5:.5 E5:1 | A5:.5 G5:.5 E5:.5 C5:.5 A4:.5 C5:.5 | E5:.5 C5:.5 A4:.5 C5:.5 E5:1 | '
      'F#5:.5 E5:.5 D5:.5 C5:.5 A4:.5 C5:.5 | B4:.5 D5:.5 G5:.5 A5:.5 B5:1 | C6:.5 B5:.5 A5:.5 G5:.5 F#5:.5 E5:.5 | D5:.5 C5:.5 A4:.5 F#4:.5 D4:1 |';
  const hundAkk = 'G3+B3+E4 G3+B3+E4 A3+C4+E4 A3+C4+E4 F#3+C4+D4 G3+B3+D4 F#3+A3+C4 F#3+A3+D#4';
  const hundAkkZwei = 'G3+B3+E4 G3+B3+E4 A3+C4+E4 A3+C4+E4 F#3+C4+D4 G3+B3+D4 A3+C4+D4 F#3+C4+D4';
  const schwanz = 'G5:.5 D5:.5 B4:.5 D5:.5 G4:1 |', schwanzZwei = 'G4:.5 B4:.5 D5:.5 G5:.5 B5:1 |';
  p.stimme('bass', klang: pizzicato, pegel: -20, hall: 0.14, lage: 0, locker: 0.008)
    ..spiele('D2:1 D2:1 D2:1 | D2:1 r:2 |', takt: 1, v: 0.5)
    ..spiele(ganzBass, takt: 3, v: 0.6)
    ..spiele('E2:1 r:2 | E2:1 r:2 | A2:1 r:2 | A2:1 r:2 | D2:1 r:2 | G2:1 r:2 | F#2:1 r:2 | B1:1 r:2 |', takt: 19, v: 0.6)
    ..spiele('E2:1 r:2 | E2:1 r:2 | A2:1 r:2 | A2:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 | G2:1 r:2 |', takt: 27, v: 0.62)
    ..spiele(_rehBass, takt: 35, v: 0.5)
    ..spiele('G2:3 | G2:3 | A2:3 | B2:3 | C3:3 | D2:3 | G2:3 | D2:3 |', takt: 51, v: 0.46)
    ..spiele('G2:1 r:2 | G2:1 r:2 | A2:1 r:2 | B2:1 r:2 | C3:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 |', takt: 59, v: 0.6)
    ..spiele(ganzBass, takt: 67, v: 0.66)
    ..spiele('C3:1 r:2 | D2:1 r:2 | G2:1 r:2 | D2:1 r:2 | G2:3 | r:3 | G2:.5 r:2.5 |', takt: 83, v: 0.64);
  p.stimme('gitarre', klang: schlaggitarre, pegel: -25, hall: 0.16, lage: -0.35, locker: 0.008)
    ..begleite(ganz, hopp, takt: 3)
    ..begleite('$hundAkk $hundAkkZwei', hopp, takt: 19)
    ..begleite(_rehAkk, const ['1:.42@.34 2:.42@.28'], takt: 35)
    ..begleite('G3+B3+D4 G3+B3+D4 A3+C4+E4 G3+B3+D4 G3+C4+E4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4', hopp, takt: 59)
    ..begleite(ganz, hopp, takt: 67)
    ..begleite('G3+C4+E4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4', hopp, takt: 83);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.24, lage: 0.2, locker: 0.012)
    ..spiele('r:3 | r:1 D5:.5 E5:.5 F#5:1 |', takt: 1, v: 0.46)
    ..spiele('$_walzer G4:2 r:1 | $_walzerZwei G4:2 r:1 |', takt: 3, v: 0.56)
    ..spiele('r:2 D4:1 |', takt: 50, v: 0.4)
    ..spiele('r:2 D5:1 |', takt: 58, v: 0.46)
    ..spiele(_wunschBis(8), takt: 59, v: 0.52, um: 12)
    ..spiele('$_walzer G4:2 r:1 | $_walzerZwei G5:2 r:1 |', takt: 67, v: 0.6)
    ..spiele('E5:1 D5:1 C5:1 | B4:1 A4:1 F#4:1 | G4:1 r:1 D5:1 | F#5:1 r:1 D5:1 | G5:3 |', takt: 83, v: 0.56);
  p.stimme('geige', linie: LinienArt.geige, pegel: -20.5, hall: 0.3, lage: -0.25, locker: 0.014)
    ..spiele('$_unter B4:2 r:1 | $_unterZwei B4:2 r:1 |', takt: 3, v: 0.46)
    ..spiele(_wunschBis(8), takt: 59, v: 0.5)
    ..spiele('$_unter B4:2 r:1 | $_unterZwei D5:2 r:1 |', takt: 67, v: 0.52)
    ..spiele('G5:1 G5:1 E5:1 | D5:1 C5:1 A4:1 | B4:1 r:1 B4:1 | A4:1 r:1 C5:1 | B4:3 |', takt: 83, v: 0.5);
  // Der Hund. Er ist nie auf eine Leinwand gegangen, er ist hindurchgelaufen.
  p.stimme('hund', klang: pizzicato, pegel: -20.5, hall: 0.2, lage: 0.55, locker: 0.008)
    ..spiele(schwanz, takt: 10, v: 0.6)
    ..spiele(schwanzZwei, takt: 18, v: 0.6)
    ..spiele(hund, takt: 19, v: 0.58)
    ..spiele(hundZwei, takt: 27, v: 0.62)
    ..spiele('r:3 | r:1 D5:.5 F#5:.5 A5:1 |', takt: 49, v: 0.4)
    ..spiele(schwanz, takt: 74, v: 0.62)
    ..spiele(schwanzZwei, takt: 82, v: 0.62);
  p.stimme('fagott', linie: LinienArt.fagott, pegel: -20, hall: 0.22, lage: 0.4, locker: 0.01)
    ..spiele(schwanz, takt: 10, v: 0.5, um: -24)
    ..spiele('E3:1 r:1 B2:1 | E3:1 G3:1 E3:1 | A3:1 r:1 E3:1 | A3:1 C4:1 A3:1 | D3:1 r:1 A2:1 | G3:1 B3:1 G3:1 | F#3:1 A3:1 C4:1 | B3:1 F#3:1 B2:1 |', takt: 19, v: 0.5)
    ..spiele('E3:1 r:1 B2:1 | E3:1 G3:1 E3:1 | A3:1 r:1 E3:1 | A3:1 C4:1 A3:1 | D3:1 r:1 A2:1 | G3:1 B3:1 D4:1 | C4:1 A3:1 F#3:1 | G3:1 D3:1 G2:1 |', takt: 27, v: 0.54)
    ..spiele(schwanz, takt: 74, v: 0.52, um: -24);
  // Eine Kette Würste. Die letzte hängt noch im Gras.
  p.stimme('wuerste', klang: celesta, pegel: -26, hall: 0.34, lage: 0.7, locker: 0.02)
    ..spiele('r:3 | r:1.5 E5:.5 G5:.5 B5:.5 | r:3 | r:1.5 A5:.5 C6:.5 E6:.5 | r:3 | r:1.5 G5:.5 B5:.5 D6:.5 | r:3 | r:1.5 F#5:.5 D#5:.5 B4:.5 |', takt: 19, v: 0.46)
    ..spiele('r:3 | r:1.5 E5:.5 G5:.5 B5:.5 | r:3 | r:1.5 A5:.5 C6:.5 E6:.5 | r:3 | r:1.5 G5:.5 B5:.5 D6:.5 | r:3 | r:3 |', takt: 27, v: 0.46);
  // Der Saal summt mit, ab der dritten Strophe.
  p.stimme('saal', klang: chorUh, pegel: -21, hall: 0.4, lage: 0, locker: 0.02)
    ..spiele(_reh, takt: 35, v: 0.48)
    ..spiele(_rehTerz, takt: 35, v: 0.34);
  p.stimme('edda', klang: akkordeon, pegel: -23.5, hall: 0.26, lage: 0.35, locker: 0.018)
    ..spiele(_reh, takt: 35, v: 0.44, um: 12)
    ..begleite('G3+B3+D4 G3+B3+D4 A3+C4+E4 G3+B3+D4 G3+C4+E4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4', const ['0:2.9@.3'], takt: 59)
    ..begleite(ganz, const ['0:2.6@.28'], takt: 67)
    ..begleite('G3+C4+E4 F#3+C4+D4 G3+B3+D4 F#3+C4+D4 G3+B3+D4+G4', const ['0:2.8@.32'], takt: 83);
  // Der Satz, zum ersten Mal ganz.
  p.stimme('cello', linie: LinienArt.cello, pegel: -18.5, hall: 0.32, lage: 0.1, locker: 0.018)
    ..spiele('r:2 D3:1 |', takt: 50, v: 0.46)
    ..spiele(_wunschBis(8), takt: 51, v: 0.58, um: -12)
    ..spiele('r:2 D3:1 |', takt: 58, v: 0.46)
    ..spiele(_wunschBis(8), takt: 59, v: 0.58, um: -12);
  p.stimme('streicher', klang: gedaempfteStreicher, pegel: -26, hall: 0.4, lage: -0.05)
    ..begleite(_rehAkk, const ['0:2.9@.24'], takt: 35)
    ..begleite(_wunschAkk, const ['0:2.95@.36'], takt: 51, um: 12)
    ..begleite(_wunschAkk, const ['0:2.95@.4'], takt: 59, um: 12)
    ..begleite(ganz, const ['0:2.8@.3'], takt: 67);
  p.stimme('besen', klang: besenTipp, pegel: -27.5, hall: 0.12, lage: -0.15, locker: 0.004)
    ..muster('5.4.4.', takt: 3, anzahl: 16)
    ..muster('6.4.44', takt: 19, anzahl: 16)
    ..muster('4.3.3.', takt: 35, anzahl: 16)
    ..muster('5.4.4.', takt: 59, anzahl: 8)
    ..muster('6.4.44', takt: 67, anzahl: 20);
  // Zum Dritten.
  p.stimme('hammer', klang: randschlag, pegel: -20, hall: 0.4, lage: 0.05, locker: 0).spiele('A4:.5 r:2.5 |', takt: 66, v: 0.6);
  // Punkt.
  p.stimme('punkt', klang: barklavier, pegel: -21, hall: 0.24, lage: 0.1, locker: 0).spiele('G2+G3+B3+D4+G4:.4 r:2.6 |', takt: 89, v: 0.6);
  p.stimme('eimer', klang: celesta, pegel: -27, hall: 0.5, lage: 0.65, locker: 0).spiele('r:1 G6:1 r:1 |', takt: 91, v: 0.44);
  return p;
}
