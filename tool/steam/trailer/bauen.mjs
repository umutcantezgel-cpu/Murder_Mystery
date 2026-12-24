// Nimmt alle Szenen auf und schneidet daraus den Steam-Trailer: 1920 × 1080, 30 Bilder, H.264 und AAC.
// Vorher: source tool/flutter_env.sh, dazu ffmpeg im Pfad.
// Aufruf: node tool/steam/trailer/bauen.mjs [szene …]   Ohne Namen: alle neu. `schnitt` als Name: nur schneiden.
// Ergebnis: build/trailer/mordakte_trailer.mp4
// Englisch: SPRACHE=en davor, Ergebnis build/trailer/en/mordakte_trailer_en.mp4.
import fs from 'node:fs/promises';
import path from 'node:path';
import { anhang, nimmAuf, schneide, zeitplan, ziel } from './schnitt.mjs';

const quelle = await fs.readFile(path.join(import.meta.dirname, 'szenen.dart'), 'utf8');
const laengen = Object.fromEntries([...quelle.matchAll(/Szene\('(\d\d_\w+)', akte: '\w+', dauer: ([\d.]+)/g)].map((m) => [m[1], Number(m[2])]));
const namen = Object.keys(laengen).sort();
const nur = process.argv.slice(2);

await fs.mkdir(ziel, { recursive: true });
await nimmAuf(nur.length ? namen.filter((n) => nur.some((x) => n.includes(x))) : [...namen]);
const { beginn, gesamt } = zeitplan(namen, laengen);

const ende = beginn.schluss;
// Eigene Trailer-Musik und Erzählerstimme, je über die ganze Länge. Fehlen sie, trägt die Musik von Ravensmoor.
// Partitur: packages/mordakte_klang/lib/src/musik/stuecke/trailer.dart, Stimme: packages/mordakte_klang/werkstatt/film.py.
const eigen = path.join(import.meta.dirname, 'ton');
const gibtEs = async (datei) => (await fs.stat(datei).catch(() => null)) != null;
const [musik, stimme] = await Promise.all(['musik.ogg', `stimme${anhang}.ogg`].map(async (d) => ((await gibtEs(path.join(eigen, d))) ? path.join(eigen, d) : null)));
const ersatzmusik = [
  ['musik/musik_ravensmoor', 0, 0.95, 8, ende + 0.3, 0.6, 0.5],
  ['musik/musik_ravensmoor_spannung', beginn.spuren, 0.9, 8 + beginn.spuren, ende + 0.3 - beginn.spuren, 5, 0.5],
  ['musik/stich_enthuellung', ende, 1.1],
  ['musik/stich_fund', beginn.fallwand + 0.2, 0.45],
];
const spuren = [
  ...(musik ? [] : ersatzmusik),
  ['musik/atmo_regen', 0, 0.55, 0, beginn.nachtexpress, 0.5, 1],
  ['musik/atmo_zug', beginn.nachtexpress, 0.7, 0, 4.2, 0.2, 0.4],
  ['musik/atmo_neon', beginn.blue_palm, 0.7, 0, 4.2, 0.2, 0.4],
  ['musik/atmo_studio', beginn.sendeschluss, 0.7, 0, 4.2, 0.2, 0.4],
  ['donner1', 0, 0.6],
  ['donner2', ende - 0.1, 0.3],
  // Schritte, solange der Detektiv läuft: im Garten, in der Halle, im Studio.
  ...[1, 2, 3, 4, 5, 1, 2].map((i, n) => [`schritt_kies${i}`, 0.2 + n * 0.36, 0.3]),
  ...[1, 2, 3].map((i, n) => [`schritt_stein${i}`, beginn.herrenhaus + 0.2 + n * 0.36, 0.35]),
  ...[1, 2, 3, 4, 5, 1, 2, 3].map((i, n) => [`schritt_holz${i}`, beginn.sendeschluss + 0.2 + n * 0.36, 0.35]),
  // Satz anhören, Karte ziehen, auf den Satz schlagen, widerlegt.
  ['knopf1', beginn.verhoer + 0.7, 0.6],
  ['karte2', beginn.verhoer + 1.95, 0.6],
  ['karte1', beginn.verhoer + 3.3, 0.8],
  ['stempel2', beginn.verhoer + 4.3, 0.9],
  ...[0, 1, 2, 3].map((n) => [`pinsel${n + 1}`, beginn.spuren + 0.5 + n * 1.1, 0.5]),
  ['stempel1', beginn.fallwand + 1.4, 0.7],
  ['dia1', beginn.nachtexpress - 0.1, 0.7],
  ['dia2', beginn.blue_palm - 0.1, 0.7],
  ['dia3', beginn.sendeschluss - 0.1, 0.7],
  ['karte1', beginn.gemeinsam, 0.6],
  ['blatt2', beginn.anklage, 0.6],
  ...[0.4, 0.9, 1.4, 1.95].map((t, n) => [`karte${(n % 3) + 1}`, beginn.akten + t, 0.6]),
  ['stempel1', ende + 0.6, 0.9],
];

await schneide({ namen, beginn, gesamt, spuren, musik, stimme, film: path.join(ziel, `mordakte_trailer${anhang}.mp4`) });
