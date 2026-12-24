// Zweiter Film für die Shopseite: 53 Sekunden Spielszenen, die der Trailer nicht zeigt. Schnitt auf den Schlafwagen-Swing.
// Vorher: source tool/flutter_env.sh, dazu ffmpeg im Pfad.
// Aufruf: node tool/steam/trailer/spielszenen.mjs [szene …]   Ohne Namen: alle neu. `schnitt` als Name: nur schneiden.
// Ergebnis: build/trailer/mordakte_spielszenen.mp4, mit SPRACHE=en davor build/trailer/en/mordakte_spielszenen_en.mp4.
import fs from 'node:fs/promises';
import path from 'node:path';
import { anhang, nimmAuf, schneide, zeitplan, ziel } from './schnitt.mjs';

/// Wie in spielszenen.dart: ein Takt bei 132 Schlägen je Minute, und wie viele Takte jede Szene dauert.
const takt = 240 / 132, schlag = takt / 4;
const takte = {
  s01_hafen: 3, s02_beschattung: 3, s03_tresor: 1, s04_funk: 1, s05_magnet: 1, s06_sterne: 1, s07_nacht: 2, s08_ohrenzeuge: 2, s09_puppenhaus: 2, s10_buero: 3,
  s11_monat: 1, s12_monat: 1, s13_monat: 1, s14_monat: 1, s15_monat: 1, s16_monat: 1, s17_schluss: 4,
};
const namen = Object.keys(takte);
const nur = process.argv.slice(2);

await fs.mkdir(ziel, { recursive: true });
await nimmAuf(nur.length ? namen.filter((n) => nur.some((x) => n.includes(x))) : [...namen]);
const { beginn, gesamt } = zeitplan(namen, Object.fromEntries(namen.map((n) => [n, takte[n] * takt])));

const swing = 'musik/musik_nachtexpress';
const schritte = (art, ab, zahl, laut, abstand = 0.36) => Array.from({ length: zahl }, (_, n) => [`schritt_${art}${(n % 5) + 1}`, ab + 0.15 + n * abstand, laut]);
const spuren = [
  // Beim Tonband tritt die Musik zurück: Dort soll man die Schritte hören.
  [swing, 0, 0.95, 0, beginn.ohrenzeuge + 0.1, 0, 0.1],
  [swing, beginn.ohrenzeuge, 0.22, beginn.ohrenzeuge, 2 * takt, 0.1, 0.1],
  [swing, beginn.puppenhaus, 0.95, beginn.puppenhaus, gesamt - beginn.puppenhaus, 0.05, 0.9],
  ['musik/atmo_wind', 0, 0.5, 0, 3 * takt, 0.3, 0.4],
  ['musik/fern_brandung1', 0.2, 0.5],
  ...schritte('schnee', 0, 14, 0.45),
  ...schritte('stein', beginn.beschattung, 13, 0.3),
  ...Array.from({ length: 7 }, (_, n) => [`rad${(n % 5) + 1}`, beginn.tresor + 0.1 + n * 0.22, 0.6]),
  ['musik/quelle_rauschen', beginn.funk, 0.5, 0, takt, 0.05, 0.1],
  ['tau1', beginn.magnet + 0.2, 0.5],
  ...Array.from({ length: 6 }, (_, n) => [`taste_spieluhr_${[57, 63, 69, 75, 81, 87][n]}`, beginn.sterne + 0.1 + n * 0.27, 0.35]),
  ...schritte('teppich', beginn.nacht, 7, 0.5, 0.5),
  ['tuer_glocke1', beginn.ohrenzeuge + 0.15, 0.7],
  ...Array.from({ length: 5 }, (_, n) => [`gang_absatz${(n % 4) + 1}`, beginn.ohrenzeuge + 0.45 + n * 0.3, 1]),
  ['licht', beginn.ohrenzeuge + takt, 0.9],
  ...Array.from({ length: 8 }, (_, n) => [`figur${(n % 3) + 1}`, beginn.puppenhaus + 0.36 + n * 0.42, 0.6]),
  ...schritte('holz', beginn.buero, 10, 0.3),
  // Jeder Monat ein neues Dia.
  ...[11, 12, 13, 14, 15, 16].map((n, i) => [`dia${(i % 3) + 1}`, beginn[`s${n}_monat`] - 0.08, 0.6]),
  ['stempel1', beginn.schluss + 2 * schlag, 0.9],
];

await schneide({ namen, beginn, gesamt, spuren, film: path.join(ziel, `mordakte_spielszenen${anhang}.mp4`) });
