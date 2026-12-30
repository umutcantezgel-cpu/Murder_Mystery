// Vorschauvideo aus dem Spiel: Hochformat für den App Store (886 × 1920) und Querformat für Google Play,
// YouTube und die Webseite (1920 × 1080), deutsch und englisch.
// Aufruf: node tool/store/film.mjs [--ausgabe <ordner>] [--nur <szene,…>] [--sprache de|en] [--nur-setzen] [--webseite]
//   --nur         nimmt nur diese Szenen neu auf (die übrigen müssen vorliegen)
//   --nur-setzen  nimmt die vorhandenen Aufnahmen unter build/store-film/roh und schneidet nur neu
//   --webseite    erneuert auch die stummen Schleifen web/bilder/spiel-<sprache>.mp4
// Die Szenen kommen Bild für Bild aus tool/bild/store_film_test.dart und laufen darum auch ohne Grafikkarte
// flüssig. Voraussetzung wie bei bilder.mjs, dazu ffmpeg.
import { execFileSync, spawn } from 'node:child_process';
import { existsSync } from 'node:fs';
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import * as satz from './satz.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const args = process.argv.slice(2);
const opt = (name, std) => (args.includes(`--${name}`) ? args[args.indexOf(`--${name}`) + 1] : std);
const ausgabe = path.resolve(opt('ausgabe', path.join(repo, 'build/store-film')));
const roh = path.join(repo, 'build/store-film/roh');
const blende = 0.3;

// Kein Ende und keine Auflösung: Sie zeigen den Täter. In den Titeln steht der Teil hinter | auf dem schrägen Balken.
// {Akten} kommt aus den Inhalten. dicht: Unter dem Titel läuft Schrift durch, dort deckt der Rand ganz.
const szenen = [
  { id: 'karte', akte: 'siegel', de: ['Geh durch|den Tatort', 'Jeden Raum durchsuchen'], en: ['Walk the|crime scene', 'Search every room'] },
  { id: 'verhoer', akte: 'ravensmoor', de: ['Ein Satz ist|gelogen', 'Hör zu, sieh ins Gesicht'], en: ['One line|is a lie', 'Listen and watch the face'] },
  { id: 'widerlegt', akte: 'schlosskeller', de: ['Zerleg|die Lüge', 'Mit dem richtigen Beweisstück'], en: ['Break|the lie', 'With the right evidence'] },
  { id: 'altstadt', akte: 'altstadt', raum: 'altstadt_1', de: ['Eine Stadt|voller Geheimnisse', 'Umsehen, nachgehen, beschatten'], en: ['A town|full of secrets', 'Look around, follow, shadow'] },
  { id: 'geschichte', akte: 'gewoelbe', dicht: true, de: ['Eine große|Geschichte', 'Kapitel für Kapitel'], en: ['One long|story', 'Chapter by chapter'] },
  { id: 'gesucht', akte: 'gesucht', raum: 'gesucht_1', de: ['Handy|an die Stirn', 'Die anderen beschreiben, du rätst'], en: ['Phone on|your forehead', 'They describe, you guess'] },
  { id: 'stammrunde', akte: 'stammrunde', raum: 'stammrunde_1', dicht: true, de: ['Partyspiele|für eure Runde', 'Zu zweit bis zu zwölft'], en: ['Party games|for your crowd', 'Two to twelve people'] },
  { id: 'rollen', akte: 'schlosskeller', dicht: true, de: ['Einer von|euch war es', 'Der Krimi-Abend für 4 bis 20 Personen'], en: ['One of you|did it', 'A murder mystery night for 4 to 20'] },
  { id: 'start', akte: 'blue_palm', de: ['{Akten} Akten.|Jede lösbar', 'Such dir einen Fall aus'], en: ['{Akten} cases.|All solvable', 'Pick your next case'] },
];
const schluss = { dauer: 3, akte: 'ravensmoor', de: 'Einer von euch war es.', en: 'One of you did it.' };

// Farben wie bei HD üblich (BT.709), sonst zeigen manche Geräte die Aufnahme zu blass.
const farbe = 'scale=in_color_matrix=bt601:out_color_matrix=bt709:out_range=tv,format=yuv420p,setparams=colorspace=bt709:color_primaries=bt709:color_trc=bt709';
const ffmpeg = (...a) => execFileSync('ffmpeg', ['-v', 'error', '-y', ...a], { stdio: ['ignore', 'inherit', 'inherit'] });
const sprachen = ['de', 'en'].filter((s) => opt('sprache', s) === s);
const aufnahme = (id, sprache) => path.join(roh, `${id}-${sprache}.mp4`);

async function aufnehmen() {
  const nur = opt('nur', szenen.map((s) => s.id).join(','));
  for (const sprache of sprachen) {
    await new Promise((fertig, fehler) => {
      const lauf = spawn('bash', ['-c', 'source tool/flutter_env.sh && flutter test --no-pub tool/bild/store_film_test.dart'], { cwd: repo, stdio: 'inherit', env: { ...process.env, SPRACHE: sprache, NUR: nur } });
      lauf.on('error', fehler).on('exit', (code) => (code ? fehler(new Error(`Aufnahme ${sprache}: Ende mit ${code}`)) : fertig()));
    });
  }
}

// Der App Store erlaubt nur die Aufnahme selbst mit Text darüber (Review Guideline 2.3.4), deshalb füllt das
// Spiel im Hochformat das ganze Bild; der Titel steht in dem Rand, den die Aufnahme oben frei lässt. Im
// Querformat und auf der Webseite ist dieser Rand abgeschnitten, und das Spiel steht in einem Handy.
const schnitt = { oben: 172, hoehe: 1748 };
const formate = {
  hoch: { breite: 886, hoehe: 1920 },
  quer: { breite: 1920, hoehe: 1080, geraet: { x: 1216, y: 60, b: 486, h: 960 }, rand: 11 },
};
const rund = 46;

const zahl = async (text, sprache) => text.replace('{Akten}', satz.zahlwort(JSON.parse(await fs.readFile(path.join(repo, 'content/party/akten.json'), 'utf8')).akten.length, sprache));

/// Titel und Hintergründe je Szene, Sprache und Format, dazu die Maske mit runden Ecken.
async function tafeln(browser) {
  const seite = await browser.newPage();
  const ordner = path.join(ausgabe, 'tafeln');
  await fs.mkdir(ordner, { recursive: true });
  const kopf = `<style>${await satz.schriften()}
    * { box-sizing: border-box; margin: 0; } body { overflow: hidden; background: transparent; }
    h1 { font: 850 100px Plakat; line-height: 1; text-transform: uppercase; color: ${satz.papier}; white-space: nowrap; }
    h1 b { font-weight: inherit; padding: .07em .3em .04em .26em; background: var(--signal); color: var(--auf); clip-path: polygon(.16em 0, 100% 0, calc(100% - .16em) 100%, 0 100%); }
    p { font: 700 40px AlegreyaSans; color: ${satz.papier}; }
  </style>`;
  const bild = async (name, durchsichtig) => {
    await seite.evaluate(async () => {
      await document.fonts.ready;
      await Promise.all([...document.images].map((i) => i.decode()));
      // Der Titel im Hochformat steht in einer Zeile und wird so groß, wie er passt.
      const zeile = document.querySelector('[data-breite]');
      if (zeile) zeile.style.fontSize = `${Math.min(108, (100 * zeile.dataset.breite) / zeile.offsetWidth)}px`;
      // Im Querformat stehen zwei Zeilen links neben dem Gerät, beide gleich groß und keine darunter.
      const zwei = [...document.querySelectorAll('[data-neben]')];
      const breit = Math.max(0, ...zwei.map((h) => h.offsetWidth));
      for (const h of zwei) h.style.fontSize = `${Math.min(168, (168 * h.dataset.neben) / breit)}px`;
    });
    await seite.screenshot({ path: path.join(ordner, `${name}.png`), omitBackground: durchsichtig });
  };
  for (const sprache of sprachen) {
    for (const s of szenen) {
      const f = satz.farben[s.akte];
      const [titel, zeile] = s[sprache];
      const [oben, unten] = (await zahl(titel, sprache)).split('|');
      const farben = `--signal: ${f.signal}; --auf: ${f.auf}`;
      await seite.setViewportSize({ width: 886, height: 1920 });
      await seite.setContent(`${kopf}<div style="${farben}; position: absolute; inset: 0 0 auto; height: 330px; background: linear-gradient(180deg, ${f.nacht}, ${s.dicht ? `${f.nacht} 76%` : `color-mix(in srgb, ${f.nacht} 82%, transparent) 55%`}, transparent)"></div>
        <div style="${farben}; position: absolute; top: 62px; left: 0; right: 0; display: flex; flex-direction: column; align-items: center; gap: 16px">
        <h1 data-breite="800" style="display: flex; align-items: center; gap: .22em">${oben} <b>${unten}</b></h1><p>${zeile}</p></div>`);
      await bild(`hoch-${sprache}-${s.id}`, true);

      const { geraet: g, rand } = formate.quer;
      await seite.setViewportSize({ width: 1920, height: 1080 });
      await seite.setContent(`${kopf}<div style="${farben}; position: absolute; inset: 0; background: ${f.nacht}">
        <img src="${await satz.bild(`assets/kulissen/${s.raum ?? `${s.akte}_3`}.webp`)}" style="position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; filter: brightness(1.1) saturate(1.15)">
        <div style="position: absolute; inset: 0; background: linear-gradient(90deg, ${f.nacht} 10%, color-mix(in srgb, ${f.nacht} 72%, transparent) 55%, color-mix(in srgb, ${f.nacht} 40%, transparent))"></div>
        <div style="position: absolute; left: ${g.x - rand}px; top: ${g.y - rand}px; width: ${g.b + 2 * rand}px; height: ${g.h + 2 * rand}px; border-radius: ${rund + rand}px; background: #08080A; box-shadow: 0 0 0 2px color-mix(in srgb, ${f.akzent} 55%, #1a1a1e), 0 30px 90px 10px rgba(0,0,0,.75)"></div>
        <div style="position: absolute; left: 130px; top: 0; bottom: 0; display: flex; flex-direction: column; justify-content: center; align-items: flex-start">
          <h1 data-neben="${g.x - rand - 130 - 40}" style="font-size: 168px">${oben}</h1><h1 data-neben="${g.x - rand - 130 - 40}" style="font-size: 168px; margin-top: 14px"><b style="display: block">${unten}</b></h1><p style="font-size: 52px; margin-top: 44px">${zeile}</p></div></div>`);
      await bild(`quer-${sprache}-${s.id}`, false);
    }
    // Das Schlussbild: Schriftzug über den Leuten vom Plakat.
    const f = satz.farben[schluss.akte];
    for (const [name, { breite, hoehe }] of Object.entries(formate)) {
      const hoch = name === 'hoch';
      await seite.setViewportSize({ width: breite, height: hoehe });
      await seite.setContent(`${kopf}<div style="--signal: ${f.signal}; --auf: ${f.auf}; position: absolute; inset: 0; background: ${f.nacht}">
        <img src="${await satz.bild(`assets/kulissen/${schluss.akte}_2.webp`)}" style="position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; filter: brightness(1.15) saturate(1.15)">
        <div style="position: absolute; inset: 0; background: linear-gradient(180deg, ${f.nacht} ${hoch ? '14%' : '0%'}, transparent 62%), ${hoch ? 'none' : `linear-gradient(90deg, ${f.nacht} 22%, transparent 66%)`}"></div>
        <img src="${await satz.bild(`assets/plakate/${schluss.akte}.webp`)}" style="position: absolute; bottom: 0; ${hoch ? 'left: 50%; transform: translateX(-50%); width: 1640px; max-width: none' : 'right: -170px; height: 1000px'}">
        <div style="position: absolute; inset: 0; background: linear-gradient(0deg, ${f.nacht}, transparent 24%)"></div>
        <div style="position: absolute; ${hoch ? 'left: 0; right: 0; top: 250px; align-items: center' : 'left: 130px; top: 0; bottom: 0; justify-content: center; align-items: flex-start'}; display: flex; flex-direction: column">
          <h1 style="font-size: ${hoch ? 210 : 250}px">Mordakte</h1><h1 style="font-size: ${hoch ? 74 : 86}px; margin-top: 26px"><b style="display: block">${schluss[sprache]}</b></h1></div></div>`);
      await bild(`${name}-${sprache}-schluss`, false);
    }
  }
  const { b, h } = formate.quer.geraet;
  await seite.setViewportSize({ width: b, height: h });
  await seite.setContent(`<style>* { margin: 0 } body { background: #000 } div { width: 100vw; height: 100vh; background: #fff; border-radius: ${rund}px }</style><div></div>`);
  await seite.screenshot({ path: path.join(ordner, 'maske.png') });
  await seite.close();
}

const laenge = (id, sprache) => Number(execFileSync('ffprobe', ['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', aufnahme(id, sprache)], { encoding: 'utf8' }));

/// Hängt die Bilder [v0], [v1], … weich aneinander; gibt den Namen des letzten und den Beginn jeder Szene zurück.
function reihe(filter, dauern) {
  let zeit = dauern[0];
  let letzte = 'v0';
  const beginn = [0];
  dauern.slice(1).forEach((dauer, i) => {
    beginn.push(zeit - blende);
    filter.push(`[${letzte}][v${i + 1}]xfade=transition=smoothleft:duration=${blende}:offset=${(zeit - blende).toFixed(3)}[x${i}]`);
    letzte = `x${i}`;
    zeit += dauer - blende;
  });
  return { letzte, beginn, zeit };
}

/// Ein Film: Szenen mit ihren Titeln, am Ende der Schriftzug. Werte nach den Vorgaben für App-Vorschauen
/// (H.264 High 4.0, 30 Bilder, AAC, 15 bis 30 Sekunden).
function setzen(name, sprache) {
  const hoch = name === 'hoch';
  const g = formate[name].geraet;
  const eingaben = [];
  const filter = [];
  let nr = 0;
  const rein = (...a) => (eingaben.push(...a), nr++);
  const tafel = (id, dauer) => rein('-loop', '1', '-framerate', '30', '-t', `${dauer}`, '-i', path.join(ausgabe, 'tafeln', `${name}-${sprache}-${id}.png`));
  const dauern = szenen.map((s) => laenge(s.id, sprache));
  szenen.forEach((s, i) => {
    const t = tafel(s.id, dauern[i]);
    const spiel = rein('-i', aufnahme(s.id, sprache));
    if (hoch) filter.push(`[${spiel}][${t}]overlay=shortest=1,format=yuv420p,settb=1/30,fps=30[v${i}]`);
    else {
      // Je Szene eine eigene Maske: Eine gemeinsame müsste ffmpeg für alle Szenen gleichzeitig im Speicher halten.
      const maske = rein('-loop', '1', '-framerate', '30', '-t', `${dauern[i]}`, '-i', path.join(ausgabe, 'tafeln', 'maske.png'));
      filter.push(
        `[${maske}]format=gray[m${i}]`,
        `[${spiel}]crop=886:${schnitt.hoehe}:0:${schnitt.oben},scale=${g.b}:${g.h}:flags=lanczos,format=yuv444p[s${i}]`,
        `[s${i}][m${i}]alphamerge[a${i}]`,
        `[${t}][a${i}]overlay=${g.x}:${g.y}:shortest=1,format=yuv420p,settb=1/30,fps=30[v${i}]`,
      );
    }
  });
  filter.push(`[${tafel('schluss', schluss.dauer)}]format=yuv420p,settb=1/30,fps=30[v${szenen.length}]`);
  const { letzte, beginn, zeit } = reihe(filter, [...dauern, schluss.dauer]);
  filter.push(`[${letzte}]${farbe}[bild]`);
  // Musik aus dem Spiel: Der dritte Schlag des Stücks fällt auf das Schlussbild, dazu Akkorde beim Widerspruch
  // und der gelogene Satz, gesprochen von der Person im Bild. Unter ihm wird die Musik leiser.
  const start = (id) => beginn[szenen.findIndex((s) => s.id === id)];
  const ende = beginn.at(-1);
  const musik = (datei) => path.join(repo, 'assets/klang/musik', `${datei}.ogg`);
  const stimme = path.join(roh, `verhoer-${sprache}.ogg`);
  const spuren = [
    [musik('musik_anklage'), 0, 26.66 - ende, existsSync(stimme) ? `volume='if(between(t,${(start('verhoer') + 0.4).toFixed(2)},${(start('verhoer') + 3.6).toFixed(2)}),0.4,1)':eval=frame` : 'anull'],
    [musik('stich_fund'), start('widerlegt') + 0.95, 0, 'anull'],
    [musik('stich_auftakt'), ende, 0, 'anull'],
    ...(existsSync(stimme) ? [[stimme, start('verhoer') + 0.55, 0, 'volume=5dB']] : []),
  ];
  spuren.forEach(([datei, bei, ab, dazu], i) => {
    filter.push(`[${rein('-i', datei)}]aresample=48000,aformat=channel_layouts=stereo,atrim=start=${Math.max(0, ab).toFixed(3)},asetpts=PTS-STARTPTS,${dazu},adelay=${Math.round(bei * 1000)}:all=1[t${i}]`);
  });
  filter.push(`${spuren.map((_, i) => `[t${i}]`).join('')}amix=inputs=${spuren.length}:normalize=0,volume=4dB,alimiter=limit=0.89:level=0,atrim=0:${zeit.toFixed(3)},afade=t=in:d=0.2,afade=t=out:st=${(zeit - 1.6).toFixed(3)}:d=1.6[ton]`);
  const ziel = path.join(ausgabe, `mordakte-${name}-${sprache}.mp4`);
  ffmpeg(...eingaben, '-filter_complex', filter.join(';'), '-map', '[bild]', '-map', '[ton]', '-t', zeit.toFixed(3), '-c:v', 'libx264', '-profile:v', 'high', '-level:v', '4.0', '-pix_fmt', 'yuv420p', '-preset', 'medium', '-crf', '17', '-maxrate', '12M', '-bufsize', '12M', '-c:a', 'aac', '-b:a', '256k', '-ac', '2', '-movflags', '+faststart', ziel);
  console.log(`Film ${path.basename(ziel)}: ${zeit.toFixed(1)} s`);
}

/// Stumme Schleife ohne Titel für das Handy auf der Webseite, dazu ihr erstes Bild als Standbild.
function schleife(sprache) {
  const ziel = path.join(repo, 'web/bilder');
  const zu = `crop=886:${schnitt.hoehe}:0:${schnitt.oben},scale=540:-2:flags=lanczos`;
  const filter = szenen.map((s, i) => `[${i}]${zu},format=yuv420p,settb=1/30,fps=30[v${i}]`);
  filter.push(`[${reihe(filter, szenen.map((s) => laenge(s.id, sprache))).letzte}]${farbe}[bild]`);
  ffmpeg(...szenen.flatMap((s) => ['-i', aufnahme(s.id, sprache)]), '-filter_complex', filter.join(';'), '-map', '[bild]', '-c:v', 'libx264', '-profile:v', 'high', '-pix_fmt', 'yuv420p', '-preset', 'slow', '-crf', '28', '-movflags', '+faststart', path.join(ziel, `spiel-${sprache}.mp4`));
  ffmpeg('-i', aufnahme(szenen[0].id, sprache), '-vf', zu, '-frames:v', '1', '-c:v', 'libwebp', '-quality', '80', path.join(ziel, `spiel-${sprache}.webp`));
}

await fs.mkdir(ausgabe, { recursive: true });
if (!args.includes('--nur-setzen')) await aufnehmen();
const browser = await starteBrowser();
await tafeln(browser).finally(() => browser.close());
for (const name of Object.keys(formate)) for (const sprache of sprachen) setzen(name, sprache);
if (args.includes('--webseite')) for (const sprache of sprachen) schleife(sprache);
