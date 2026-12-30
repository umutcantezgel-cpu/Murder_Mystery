// Vierter Film für die Shopseite: 65 Sekunden aus den Anfängen der Kapitel. Schnitt auf „Frag mich nicht“, erste Strophe.
// Die zweite Strophe bleibt draußen: Sie verrät, was die Geschichte erst spät erzählt.
// Vorher: source tool/flutter_env.sh, dazu ffmpeg im Pfad.
// Aufruf: node tool/steam/trailer/kapitelanfaenge.mjs [szene …]   Ohne Namen: alle neu. `schnitt` als Name: nur schneiden.
// Ergebnis: build/trailer/mordakte_kapitelanfaenge.mp4, mit SPRACHE=en davor build/trailer/en/mordakte_kapitelanfaenge_en.mp4.
import fs from 'node:fs/promises';
import path from 'node:path';
import { anhang, nimmAuf, schneide, sprache, zeitplan, ziel } from './schnitt.mjs';

/// Wie in kapitelanfaenge.dart: ein Takt bei 96 Schlägen je Minute, und wie viele Takte jede Szene dauert.
const takt = 2.5, schlag = takt / 4;
const takte = {
  k01_schnee: 2, k02_scheibe: 2, k03_schild: 1, k04_radio: 1, k05_kaffee: 1, k06_leute: 1, k07_schneiden: 1, k08_schlange: 1, k09_atem: 1, k10_tal: 1, k11_krapfen: 1,
  k12_klopfen: 1, k13_lochen: 1, k14_sitzen: 1, k15_fahren: 1, k16_eis: 1, k17_nichts: 1, k18_fallen: 1, k19_zaehlen: 1, k20_oben: 1, k21_schluss: 4,
};
const namen = Object.keys(takte);
const nur = process.argv.slice(2);

await fs.mkdir(ziel, { recursive: true });
await nimmAuf(nur.length ? namen.filter((n) => nur.some((x) => n.includes(x))) : [...namen]);
const { beginn, gesamt } = zeitplan(namen, Object.fromEntries(namen.map((n) => [n, takte[n] * takt])));

const lied = `nacht/musik_frag_mich_nicht_${sprache}`;
const reihe = (name, arten, ab, zahl, abstand, laut) => Array.from({ length: zahl }, (_, n) => [arten ? `${name}${(n % arten) + 1}` : name, ab + n * abstand, laut]);
const spuren = [
  // Vorspiel, Ruth, Viv, dann zählt ein Kind: „Eins. Zwei. Drei!“ Bevor die zweite Strophe einsetzt, ist Schluss, und nach einem
  // Atemzug kommen die letzten vier Takte. Ganz am Ende fragt das Kind: „Und weiter?“
  [lied, 0, 1, 0, 22 * takt - 0.95, 0, 0.05],
  [lied, 22 * takt, 1.5, 42 * takt, gesamt - 22 * takt, 0.04, 0.5],
  ...reihe('schritt_schnee', 5, 0.3, 11, 0.42, 0.3),
  ['hand_streichen1', beginn.scheibe + 0.2, 0.3], ['hand_streichen2', beginn.scheibe + 1.4, 0.3], ['hand_streichen1', beginn.scheibe + 2.6, 0.3],
  ...reihe('hand_nagel', 2, beginn.schild, 3, schlag, 0.55),
  ...reihe('ding_schnitt', 0, beginn.schneiden, 3, schlag, 0.55),
  ...reihe('schritt_schnee', 5, beginn.schlange + 0.1, 5, 0.46, 0.35),
  ['hand_teig1', beginn.krapfen, 0.5], ['hand_teig2', beginn.krapfen + schlag, 0.5], ['hand_teig3', beginn.krapfen + 3 * schlag, 0.5],
  ...reihe('ding_poch', 3, beginn.klopfen, 3, schlag, 0.7),
  ['hand_platsch1', beginn.klopfen + 3 * schlag, 0.6],
  ['eigen_zange1', beginn.lochen + schlag, 0.4], ['pass_knips1', beginn.lochen + 2 * schlag, 0.8],
  ...reihe('strab_stoss', 2, beginn.fahren + 0.1, 4, schlag, 0.3),
  ...reihe('hand_platsch', 2, beginn.eis + 0.56, 3, schlag, 0.45),
  ['sache_vogel1', beginn.nichts + 0.6, 0.3],
  ['turmglocke', beginn.oben + schlag, 0.35],
  ...reihe('gang_stiefel', 4, beginn.zaehlen + 0.1, 4, schlag, 0.35),
];

await schneide({ namen, beginn, gesamt, spuren, film: path.join(ziel, `mordakte_kapitelanfaenge${anhang}.mp4`) });
