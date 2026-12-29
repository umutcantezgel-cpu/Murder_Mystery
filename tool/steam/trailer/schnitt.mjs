// Aufnehmen und Schneiden für die Filme der Shopseite; benutzt von bauen.mjs (Trailer) und spielszenen.mjs.
import { execFile } from 'node:child_process';
import path from 'node:path';
import { promisify } from 'node:util';

export const lauf = promisify(execFile);
export const repo = path.resolve(import.meta.dirname, '../../..');
export const sprache = process.env.SPRACHE ?? 'de';
export const anhang = sprache === 'de' ? '' : `_${sprache}`;
export const ziel = path.join(repo, 'build/trailer', sprache === 'de' ? '' : sprache);
const klang = path.join(repo, 'assets/klang');
const blende = 0.3;

/// Nimmt die Szenen auf. Drei Läufe nebeneinander, versetzt gestartet: Zwei zugleich bauen sonst dieselben Bibliotheken.
export async function nimmAuf(offen) {
  const warte = (s) => new Promise((r) => setTimeout(r, s * 1000));
  // Drei Aufnahmen nebeneinander brauchen gut 6 GB Speicher. NEBENEINANDER=1, wenn daneben noch gebaut wird.
  const reihen = Number(process.env.NEBENEINANDER ?? 3);
  await Promise.all(Array.from({ length: reihen }, async (_, k) => {
    const teil = offen.filter((_, i) => i % reihen === k);
    if (!teil.length) return;
    await warte(k * 12);
    await lauf('flutter', ['test', '--no-pub', 'tool/steam/trailer/aufnahme.dart'], { cwd: repo, env: { ...process.env, SPRACHE: sprache, SZENE: teil.join(','), ZIEL: ziel }, maxBuffer: 1 << 26 });
    console.log(teil.join(' '));
  }));
}

/// Beginn jeder Szene im fertigen Film (ohne die Nummer davor) und die ganze Länge.
export function zeitplan(namen, laengen) {
  const beginn = {};
  let gesamt = 0;
  for (const n of namen) {
    beginn[n.slice(n.indexOf('_') + 1)] ??= gesamt;
    beginn[n] = gesamt;
    gesamt += laengen[n];
  }
  return { beginn, gesamt };
}

/// Schneidet die Szenen mit kurzer Blende aneinander und mischt den Ton.
/// [spuren]: [Datei, Beginn, Lautstärke, ab hier in der Datei, Länge, Einblenden, Ausblenden]
export async function schneide({ namen, beginn, gesamt, spuren, musik, stimme, film }) {
  const ein = [];
  const filter = [];
  namen.forEach((n) => ein.push('-i', path.join(ziel, `${n}.mp4`)));
  let vorige = '0:v';
  namen.slice(1).forEach((n, i) => {
    filter.push(`[${vorige}][${i + 1}:v]xfade=transition=fade:duration=${blende}:offset=${(beginn[n] - blende / 2).toFixed(3)}[v${i + 1}]`);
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

  await lauf('ffmpeg', [
    ...['-y', '-loglevel', 'error', ...ein, '-filter_complex', filter.join(';'), '-map', '[bild]', '-map', '[ton]', '-t', String(gesamt)],
    ...['-c:v', 'libx264', '-preset', 'medium', '-profile:v', 'high', '-b:v', '10M', '-maxrate', '16M', '-bufsize', '20M', '-r', '30'],
    ...['-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', film],
  ], { maxBuffer: 1 << 26 });
  console.log(`${film}: ${gesamt.toFixed(1)} s`);
}
