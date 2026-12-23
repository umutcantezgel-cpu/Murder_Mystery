// Kurze Schleifen für die Beschreibung auf der Shopseite: GIF, 616 Pixel breit, ohne Text im Bild.
// Grenzen von Steam (Stand 22. Dezember 2026): je Bild 5 MB, alle zusammen 15 MB.
// Vorher: source tool/flutter_env.sh, dazu ffmpeg im Pfad.
// Aufruf: node tool/steam/trailer/schleifen.mjs   Ergebnis: steam/bilder/beschreibung/
// Englisch: SPRACHE=en davor, Ergebnis in steam/bilder/beschreibung/en/
import { execFile } from 'node:child_process';
import fs from 'node:fs/promises';
import path from 'node:path';
import { promisify } from 'node:util';

const lauf = promisify(execFile);
const repo = path.resolve(import.meta.dirname, '../../..');
const sprache = process.env.SPRACHE ?? 'de';
const ordner = sprache === 'de' ? '' : sprache;
const roh = path.join(repo, 'build/trailer', ordner, 'ohne_text');
const ziel = path.join(repo, 'steam/bilder/beschreibung', ordner);

/// Name: Ausschnitte [Szene, ab Sekunde, Länge], hintereinander.
const schleifen = {
  tatort: [['02_herrenhaus', 0.2, 2.2], ['03_toter', 0.1, 2.2]],
  gespraech: [['04_verhoer', 1.5, 4]],
  haende: [['05_spuren', 0.3, 4.2]],
  fallwand: [['06_fallwand', 0.3, 4]],
  akten: [['07_nachtexpress', 0.5, 1.4], ['08_blue_palm', 0.5, 1.4], ['09_sendeschluss', 0.5, 1.4]],
  anklage: [['11_anklage', 1.2, 3]],
};

// Ohne Namen entstehen alle; mit Namen nur diese, z. B. `node … schleifen.mjs gespraech`.
const nur = process.argv.slice(2).filter((a) => schleifen[a]);
const szenen = [...new Set(Object.entries(schleifen).filter(([n]) => !nur.length || nur.includes(n)).flatMap(([, t]) => t).map(([s]) => s))];
await fs.mkdir(roh, { recursive: true });
await fs.mkdir(ziel, { recursive: true });
if (!process.argv.includes('schnitt')) {
  await lauf('flutter', ['test', '--no-pub', 'tool/steam/trailer/aufnahme.dart'], { cwd: repo, env: { ...process.env, SPRACHE: sprache, SZENE: szenen.join(','), ZIEL: roh, OHNE_TEXT: '1' }, maxBuffer: 1 << 26 });
}

let summe = 0;
for (const [name, teile] of Object.entries(schleifen)) {
  const ein = teile.flatMap(([s, ab, laenge]) => ['-ss', String(ab), '-t', String(laenge), '-i', path.join(roh, `${s}.mp4`)]);
  const film = `${teile.map((_, i) => `[${i}:v]`).join('')}concat=n=${teile.length}:v=1,fps=10,scale=616:-2:flags=lanczos`;
  const datei = path.join(ziel, `${name}.gif`);
  await lauf('ffmpeg', ['-y', '-loglevel', 'error', ...ein, '-filter_complex', `${film},split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle`, datei]);
  const { size } = await fs.stat(datei);
  summe += size;
  console.log(`${name}.gif ${(size / 1e6).toFixed(1)} MB${size > 5e6 ? '  ZU GROSS' : ''}`);
}
console.log(`zusammen ${(summe / 1e6).toFixed(1)} MB${summe > 15e6 ? '  ZU GROSS' : ''}`);
