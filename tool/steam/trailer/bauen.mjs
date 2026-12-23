// Nimmt alle Szenen auf und schneidet daraus den Steam-Trailer: 1920 × 1080, 30 Bilder, H.264 und AAC.
// Vorher: source tool/flutter_env.sh, dazu ffmpeg im Pfad.
// Aufruf: node tool/steam/trailer/bauen.mjs [szene …]   Ohne Namen: alle neu. `schnitt` als Name: nur schneiden.
// Ergebnis: build/trailer/mordakte_trailer.mp4
// Englisch: SPRACHE=en davor, Ergebnis build/trailer/en/mordakte_trailer_en.mp4.
import { execFile } from 'node:child_process';
import fs from 'node:fs/promises';
import path from 'node:path';
import { promisify } from 'node:util';

const lauf = promisify(execFile);
const repo = path.resolve(import.meta.dirname, '../../..');
const sprache = process.env.SPRACHE ?? 'de';
const anhang = sprache === 'de' ? '' : `_${sprache}`;
const ziel = path.join(repo, 'build/trailer', sprache === 'de' ? '' : sprache);
const klang = path.join(repo, 'assets/klang');
const blende = 0.3;

const quelle = await fs.readFile(path.join(import.meta.dirname, 'szenen.dart'), 'utf8');
const laengen = Object.fromEntries([...quelle.matchAll(/Szene\('(\d\d_\w+)', akte: '\w+', dauer: ([\d.]+)/g)].map((m) => [m[1], Number(m[2])]));
const namen = Object.keys(laengen).sort();
const nur = process.argv.slice(2);
const offen = nur.length ? namen.filter((n) => nur.some((x) => n.includes(x))) : [...namen];

await fs.mkdir(ziel, { recursive: true });
// Drei Läufe nebeneinander, versetzt gestartet: Zwei zugleich bauen sonst dieselben Bibliotheken.
const warte = (s) => new Promise((r) => setTimeout(r, s * 1000));
await Promise.all([0, 1, 2].map(async (k) => {
  const teil = offen.filter((_, i) => i % 3 === k);
  if (!teil.length) return;
  await warte(k * 12);
  await lauf('flutter', ['test', '--no-pub', 'tool/steam/trailer/aufnahme.dart'], { cwd: repo, env: { ...process.env, SPRACHE: sprache, SZENE: teil.join(','), ZIEL: ziel }, maxBuffer: 1 << 26 });
  console.log(teil.join(' '));
}));

// Beginn jeder Szene im fertigen Film.
const beginn = {};
let gesamt = 0;
for (const n of namen) {
  beginn[n.slice(3)] = gesamt;
  gesamt += laengen[n];
}

/// [Datei, Beginn, Lautstärke, ab hier in der Datei, Länge, Einblenden, Ausblenden]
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

const ein = [];
const filter = [];
namen.forEach((n) => ein.push('-i', path.join(ziel, `${n}.mp4`)));
let vorige = '0:v';
namen.slice(1).forEach((n, i) => {
  filter.push(`[${vorige}][${i + 1}:v]xfade=transition=fade:duration=${blende}:offset=${(beginn[n.slice(3)] - blende / 2).toFixed(3)}[v${i + 1}]`);
  vorige = `v${i + 1}`;
});
filter.push(`[${vorige}]fade=t=in:d=0.5,fade=t=out:st=${gesamt - 0.7}:d=0.7,format=yuv420p[bild]`);
spuren.forEach(([datei, ab, laut, ausschnitt = 0, laenge, auf = 0, aus = 0], i) => {
  ein.push('-i', path.join(klang, `${datei}.ogg`));
  const kette = [laenge ? `atrim=${ausschnitt}:${ausschnitt + laenge},asetpts=PTS-STARTPTS` : 'anull', 'aresample=48000', 'aformat=channel_layouts=stereo', `volume=${laut}`];
  if (auf) kette.push(`afade=t=in:d=${auf}`);
  if (aus) kette.push(`afade=t=out:st=${laenge - aus}:d=${aus}`);
  kette.push(`adelay=${Math.round(Math.max(0, ab) * 1000)}:all=1`);
  filter.push(`[${namen.length + i}:a]${kette.join(',')}[a${i}]`);
});
const mischung = spuren.map((_, i) => `[a${i}]`);
const dazu = (datei, kette, name) => {
  filter.push(`[${ein.filter((e) => e === '-i').length}:a]aresample=48000,aformat=channel_layouts=stereo,${kette}[${name}]`);
  ein.push('-i', datei);
  mischung.push(`[${name}]`);
};
if (stimme) dazu(stimme, 'anull', 'stimme');
if (musik) dazu(musik, 'anull', 'musik');
if (stimme && musik) {
  // Spricht der Erzähler, weicht die Musik ein Stück zurück.
  filter.push('[stimme]asplit[stimme_a][stimme_b]', '[musik][stimme_b]sidechaincompress=threshold=0.03:ratio=4:attack=30:release=400[musik_a]');
  mischung.splice(-2, 2, '[stimme_a]', '[musik_a]');
}
filter.push(`${mischung.join('')}amix=inputs=${mischung.length}:normalize=0,${musik ? 'alimiter=limit=0.84:level=0' : 'loudnorm=I=-15:TP=-1.5:LRA=11'},aresample=48000,atrim=0:${gesamt},afade=t=out:st=${gesamt - 1}:d=1[ton]`);

const film = path.join(ziel, `mordakte_trailer${anhang}.mp4`);
await lauf('ffmpeg', [
  ...['-y', '-loglevel', 'error', ...ein, '-filter_complex', filter.join(';'), '-map', '[bild]', '-map', '[ton]', '-t', String(gesamt)],
  ...['-c:v', 'libx264', '-preset', 'medium', '-profile:v', 'high', '-b:v', '10M', '-maxrate', '16M', '-bufsize', '20M', '-r', '30'],
  ...['-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', film],
], { maxBuffer: 1 << 26 });
console.log(`${film}: ${gesamt} s`);
