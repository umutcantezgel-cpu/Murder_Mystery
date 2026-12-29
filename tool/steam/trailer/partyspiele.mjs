// Dritter Film für die Shopseite: 53 Sekunden Partyspiele. Schnitt auf den Marsch des bunten Abends.
// Vorher: source tool/flutter_env.sh, dazu ffmpeg im Pfad.
// Aufruf: node tool/steam/trailer/partyspiele.mjs [szene …]   Ohne Namen: alle neu. `schnitt` als Name: nur schneiden.
// Ergebnis: build/trailer/mordakte_partyspiele.mp4, mit SPRACHE=en davor build/trailer/en/mordakte_partyspiele_en.mp4.
import fs from 'node:fs/promises';
import path from 'node:path';
import { anhang, nimmAuf, schneide, zeitplan, ziel } from './schnitt.mjs';

/// Wie in partyspiele.dart: ein Takt bei 126 Schlägen je Minute, und wie viele Takte jede Szene dauert.
const takt = 240 / 126, schlag = takt / 4;
const takte = {
  p01_kasse: 4, p02_zeichnen: 2, p03_zeitung: 2, p04_skizze: 2, p05_zug: 1, p06_bauen: 2,
  p07_schrank: 2, p08_handbuch: 1, p09_jagd: 2, p10_hotel: 2, p11_vorhang: 3, p12_schluss: 4,
};
const namen = Object.keys(takte);
const nur = process.argv.slice(2);

await fs.mkdir(ziel, { recursive: true });
await nimmAuf(nur.length ? namen.filter((n) => nur.some((x) => n.includes(x))) : [...namen]);
const { beginn, gesamt } = zeitplan(namen, Object.fromEntries(namen.map((n) => [n, takte[n] * takt])));

const reihe = (name, arten, ab, zahl, abstand, laut) => Array.from({ length: zahl }, (_, n) => [`${name}${(n % arten) + 1}`, ab + n * abstand, laut]);
const spuren = [
  ['stimme/schauplatz/musik_spiel_bunt', 0, 0.95, 0, gesamt, 0, 0.9],
  // Kassandra zählt mit, legt die Karten hin, und eine reißt ab.
  ['knopf1', 0.55, 0.6], ['knopf2', 1.45, 0.6], ['knopf3', 2.35, 0.6],
  ...reihe('karte', 3, 2.75, 3, 0.09, 0.7),
  ['karte_ab1', 3.05 * takt + 0.85, 1],
  ...reihe('buntstift', 6, beginn.zeichnen + 0.05, 9, 0.38, 0.9),
  ['druckmaschine', beginn.zeitung + 0.3, 0.6],
  ...reihe('stift', 4, beginn.skizze + 0.1, 8, schlag, 0.6),
  ...reihe('rad', 5, beginn.zug + 0.1, 5, 0.34, 0.5),
  ...reihe('figur', 3, beginn.bauen + 0.35, 8, schlag, 0.5),
  ...reihe('schublade', 3, beginn.schrank + 0.45, 4, takt / 2, 0.7),
  ['blatt1', beginn.handbuch, 0.8],
  ['bunt_eile1', beginn.jagd + 0.1, 0.4],
  ['stempel1', beginn.hotel + 0.4, 0.8], ['stempel2', beginn.hotel + 0.4 + takt, 0.8],
  ['vorhang1', beginn.vorhang + 1.25 * takt, 0.9],
  ['bunt_applaus1', beginn.schluss - 0.4, 0.5],
  ['bunt_tusch1', beginn.schluss + 2 * schlag, 0.8],
];

await schneide({ namen, beginn, gesamt, spuren, film: path.join(ziel, `mordakte_partyspiele${anhang}.mp4`) });
