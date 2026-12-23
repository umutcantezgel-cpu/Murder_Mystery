// Vorschauvideo aus dem laufenden Spiel: Hochformat für den App Store (886 × 1920) und Querformat
// für Google Play, YouTube und die Webseite (1920 × 1080), deutsch und englisch.
// Aufruf: node tool/store/film.mjs [--build <ordner>] [--ausgabe <ordner>] [--klang <ordner>] [--nur <szene,…>] [--sprache de|en] [--probe] [--nur-setzen] [--webseite]
//   --probe       nur vier Bilder je Sekunde und ein Kontaktbogen je Szene, zum Einstellen der Zeiten
//   --nur-setzen  nimmt die vorhandenen Einzelbilder und setzt nur die Filme neu
//   --webseite    erneuert auch die stummen Schleifen web/bilder/spiel-<sprache>.mp4
// Die Uhr des Browsers steht: Jedes Bild wird einzeln weitergeschaltet und aufgenommen. So läuft der Film
// auch ohne Grafikkarte flüssig. Voraussetzung wie bei bilder.mjs, dazu ffmpeg.
import { execFileSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import { starteServer } from '../e2e/server.mjs';
import * as zeichen from './zeichen.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const args = process.argv.slice(2);
const opt = (name, std) => (args.includes(`--${name}`) ? args[args.indexOf(`--${name}`) + 1] : std);
const build = path.resolve(opt('build', path.join(repo, 'build/web')));
const ausgabe = path.resolve(opt('ausgabe', path.join(repo, 'build/store-film')));
const probe = args.includes('--probe');
const rate = probe ? 4 : 30;
const breite = 443;
const hoehe = 960;
const faktor = 2;
const blende = 0.35;

// Kein Ende und keine Auflösung: Sie zeigen den Täter.
const abend = (akte, phase, extra = '') => `?party=${akte}&n=6&salz=film&bis=${phase}${extra}#/party`;
// `vorlauf`: Sekunden Spielzeit vor dem ersten Bild, danach `vorher`. `tun`: Sekunde im Film und Klick, Mausrad
// oder Taste. `ort`: Text oben oder in der Mitte statt unten.
const szenen = [
  { id: 'ravensmoor', route: abend('ravensmoor', 'entscheidungen', '&gespraech=1&zoom=1.25'), vorlauf: 3, dauer: 4.4, licht: '#7A2230', tun: [[0.3, 'ab', 'ArrowRight'], [2.2, 'auf', 'ArrowRight'], [2.2, 'ab', 'ArrowDown'], [4.2, 'auf', 'ArrowDown']], de: ['Einer von euch|war es.', 'Der Krimi-Abend für 4 bis 20 Personen'], en: ['One of you|did it.', 'A murder mystery night for 4 to 20'] },
  { id: 'nachtexpress', route: abend('nachtexpress', 'entscheidungen', '&gespraech=1&zoom=1.25'), vorlauf: 2, dauer: 2.4, licht: '#24407A', tun: [[0, 'ab', 'ArrowLeft'], [0, 'ab', 'ArrowUp']], de: ['Acht Akten.|Jede lösbar.', 'Nachtexpress 1931'], en: ['Eight cases.|All solvable.', 'Night Express 1931'] },
  { id: 'blue_palm', route: abend('blue_palm', 'entscheidungen', '&gespraech=1&zoom=1.25'), vorlauf: 2, dauer: 2.4, licht: '#6A2A8C', tun: [[0, 'ab', 'ArrowDown'], [1, 'auf', 'ArrowDown'], [1, 'ab', 'ArrowRight']], de: ['Acht Akten.|Jede lösbar.', 'Blue Palm Motel'], en: ['Eight cases.|All solvable.', 'Blue Palm Motel'] },
  { id: 'sendeschluss', route: abend('sendeschluss', 'entscheidungen', '&gespraech=1&zoom=1.25'), vorlauf: 2, dauer: 2.4, licht: '#1F6470', tun: [[0, 'ab', 'ArrowRight'], [0, 'ab', 'ArrowUp'], [0.6, 'auf', 'ArrowUp'], [0.8, 'ab', 'ArrowDown']], de: ['Acht Akten.|Jede lösbar.', 'Sendeschluss 1961'], en: ['Eight cases.|All solvable.', 'Sign-Off 1961'] },
  { id: 'siegel', route: abend('siegel', 'entscheidungen', '&gespraech=1&zoom=1.25'), vorlauf: 2, dauer: 2.2, licht: '#9A5A1C', tun: [[0, 'ab', 'ArrowDown'], [1.2, 'auf', 'ArrowDown'], [1.2, 'ab', 'ArrowRight']], de: ['Acht Akten.|Jede lösbar.', 'Das rote Siegel'], en: ['Eight cases.|All solvable.', 'The Red Seal'] },
  { id: 'abendfrieden', route: abend('abendfrieden', 'entscheidungen', '&gespraech=1&zoom=1.25'), vorlauf: 2, dauer: 2.2, licht: '#2F6A3A', tun: [[0, 'ab', 'ArrowRight'], [1, 'auf', 'ArrowRight'], [1, 'ab', 'ArrowDown']], de: ['Acht Akten.|Jede lösbar.', 'Mord im Abendfrieden'], en: ['Eight cases.|All solvable.', 'Murder at Evenrest Gardens'] },
  { id: 'gespraech', route: abend('ravensmoor', 'entscheidungen', '&gespraech=zofe,1'), vorlauf: 5, dauer: 4.4, licht: '#7A2230', ort: 'mitte', tun: [[1.2, 'klick', 220, 800]], de: ['Frag nach.|Oder bluff.', 'Zeugen merken sich, wie du fragst'], en: ['Ask nicely.|Or bluff.', 'Witnesses remember how you ask'] },
  { id: 'wuerfel', route: abend('blue_palm', 'entscheidungen'), vorlauf: 7, dauer: 3.6, licht: '#6A2A8C', tun: [[0.7, 'klick', 221, 641]], de: ['Such weiter.|Riskier etwas.', 'Der Würfel entscheidet, was du findest'], en: ['Keep looking.|Take a risk.', 'The dice decide what you find'] },
  { id: 'anklage', route: abend('nachtexpress', 'anklage'), vorher: [['rad', 221, 600, 300]], vorlauf: 3, dauer: 3.8, licht: '#24407A', ort: 'oben', tun: [[1, 'klick', 320, 555]], de: ['Am Morgen|klagst du an.', 'Liegst du richtig?'], en: ['At dawn|you accuse.', 'Are you sure?'] },
];
const schluss = { dauer: 3.2, de: ['MORDAKTE', 'Acht Akten. Einer war es.'], en: ['MORDAKTE', 'Eight cases. One of you did it.'] };

// Farben wie bei HD üblich (BT.709), sonst zeigen manche Geräte die Aufnahme zu blass.
const farbe = 'scale=in_color_matrix=bt601:out_color_matrix=bt709:out_range=tv,format=yuv420p,setparams=colorspace=bt709:color_primaries=bt709:color_trc=bt709';
const ffmpeg = (...a) => execFileSync('ffmpeg', ['-v', 'error', '-y', ...a], { stdio: ['ignore', 'inherit', 'inherit'] });
const sprachen = ['de', 'en'].filter((s) => opt('sprache', s) === s);
const bilderVon = (id, sprache) => path.join(ausgabe, probe ? 'probe' : 'roh', `${id}-${sprache}`);

async function aufnehmen() {
  const server = await starteServer(build);
  const nur = opt('nur', '').split(',').filter(Boolean);
  const offen = szenen.filter((s) => !nur.length || nur.includes(s.id)).flatMap((s) => sprachen.map((sprache) => ({ ...s, sprache })));
  // Je Arbeiter ein eigener Browser: Ein Browser zeichnet alle seine Seiten nacheinander.
  const arbeiter = async () => {
    const browser = await starteBrowser();
    for (let s = offen.shift(); s; s = offen.shift()) {
      const ordner = bilderVon(s.id, s.sprache);
      await fs.rm(ordner, { recursive: true, force: true });
      await fs.mkdir(ordner, { recursive: true });
      const context = await browser.newContext({ locale: s.sprache === 'de' ? 'de-DE' : 'en-GB', viewport: { width: breite, height: hoehe }, deviceScaleFactor: faktor });
      context.setDefaultTimeout(180000);
      await context.addInitScript((sprache) => localStorage.setItem('flutter.mordakte.sprache', JSON.stringify(sprache)), s.sprache);
      const seite = await context.newPage();
      await seite.clock.install();
      await seite.goto(`http://127.0.0.1:${server.address().port}/${s.route}`, { waitUntil: 'load' });
      // Laden braucht echte Zeit; die Spieluhr läuft dabei nur in kleinen Schritten mit.
      await seite.clock.pauseAt(new Date(Date.now() + 5000));
      const flaeche = seite.locator('flt-glass-pane, flutter-view').first();
      for (let i = 0; i < 100 && !(await flaeche.count()); i++) {
        await seite.clock.runFor(16);
        await new Promise((r) => setTimeout(r, 150));
      }
      for (let i = 0; i < 30; i++) {
        await seite.clock.fastForward(34);
        await new Promise((r) => setTimeout(r, 150));
      }
      const weiter = async (sekunden) => {
        for (let i = 0; i < sekunden * 15; i++) await seite.clock.fastForward(67);
      };
      const tu = async ([art, a, b, c]) => {
        if (art === 'klick') await seite.mouse.click(a, b);
        if (art === 'rad') await seite.mouse.move(a, b).then(() => seite.mouse.wheel(0, c));
        if (art === 'ab') await seite.keyboard.down(a);
        if (art === 'auf') await seite.keyboard.up(a);
      };
      await weiter(s.vorlauf);
      for (const v of s.vorher ?? []) await tu(v).then(() => weiter(0.8));
      const tun = [...(s.tun ?? [])];
      const anzahl = Math.round(s.dauer * rate);
      for (let i = 0; i < anzahl; i++) {
        while (tun.length && tun[0][0] <= i / rate) {
          await tu(tun.shift().slice(1));
        }
        // Höchstens 34 ms je Schritt, damit Bewegungen auch in der Probe gleich ablaufen.
        for (let rest = Math.round(1000 / rate); rest > 0; rest -= 34) await seite.clock.fastForward(Math.min(rest, 34));
        await seite.screenshot({ path: path.join(ordner, `${String(i).padStart(4, '0')}.jpg`), type: 'jpeg', quality: 92 });
      }
      await context.close();
      console.log(`Aufnahme ${s.id} ${s.sprache}: ${anzahl} Bilder`);
      if (probe) ffmpeg('-pattern_type', 'glob', '-i', `${ordner}/*.jpg`, '-vf', 'scale=220:-1,tile=9x2', '-frames:v', '1', path.join(ausgabe, `probe-${s.id}-${s.sprache}.jpg`));
    }
    await browser.close();
  };
  await Promise.all(Array.from({ length: Number(opt('parallel', '3')) }, arbeiter));
  server.close();
}

// Der App Store erlaubt nur die Aufnahme selbst mit Text darüber (Review Guideline 2.3.4), deshalb füllt das
// Spiel im Hochformat das ganze Bild. Im Querformat steht es in einem Handy: `geraet` ist dessen Bildschirm.
const formate = {
  hoch: { breite: 886, hoehe: 1920, voll: true, geraet: { x: 0, y: 0, h: 1920 }, titel: 92, zeile: 36, kegel: '50%' },
  quer: { breite: 1920, hoehe: 1080, geraet: { x: 1230, y: 60, h: 960 }, rand: 10, text: 'left: 130px; width: 1020px; top: 0; bottom: 0; align-items: flex-start;', titel: 118, zeile: 46, kegel: `${((1230 + 221) / 1920) * 100}%` },
};
for (const f of Object.values(formate)) f.geraet.b = Math.round((f.geraet.h * breite) / hoehe / 2) * 2;

const datei = async (p, typ) => `data:${typ};base64,${(await fs.readFile(p)).toString('base64')}`;

/// Hintergründe mit Text und Gerät, je Szene, Sprache und Format, dazu die Maske mit runden Ecken.
async function tafeln(browser) {
  const f0 = zeichen.farben;
  const kopf = `<style>
    @font-face { font-family: Playfair; src: url(${await datei(path.join(repo, 'assets/fonts/PlayfairDisplay-Variabel.ttf'), 'font/ttf')}); font-weight: 400 900; }
    @font-face { font-family: Maschine; src: url(${await datei(path.join(repo, 'assets/fonts/SpecialElite-Regular.ttf'), 'font/ttf')}); }
    * { box-sizing: border-box; margin: 0; } body { overflow: hidden; background: ${f0.grund}; }
    #kegel { position: absolute; inset: 0; }
    #text { position: absolute; display: flex; flex-direction: column; justify-content: center; }
    h1 { font-family: Playfair; font-weight: 800; line-height: 1.12; padding-bottom: .1em; background: linear-gradient(180deg, ${f0.messingHell}, #DDB25A); -webkit-background-clip: text; color: transparent; }
    p { font-family: Maschine; color: ${f0.blatt}; margin-top: .35em; }
    #geraet { position: absolute; background: linear-gradient(150deg, #3A3340, #0A090D 40%, #221E27); box-shadow: 0 0 0 2px ${f0.messingDunkel}, 0 28px 80px rgba(0,0,0,.65); }
  </style>`;
  const motiv = `data:image/svg+xml;base64,${Buffer.from(zeichen.motiv()).toString('base64')}`;
  const seite = await browser.newPage();
  await fs.mkdir(path.join(ausgabe, 'tafeln'), { recursive: true });
  for (const [name, f] of Object.entries(formate)) {
    const g = f.geraet;
    await seite.setViewportSize({ width: f.breite, height: f.hoehe });
    const grund = (licht) => `<div id="kegel" style="background:
      conic-gradient(from 160deg at ${f.kegel} -9%, transparent 0 2deg, rgba(243,213,140,.2) 8deg 32deg, transparent 38deg),
      radial-gradient(ellipse 110% 85% at ${f.kegel} 12%, color-mix(in srgb, ${licht} 70%, ${f0.nachtOben}), ${f0.nachtOben} 66%, ${f0.grund})"></div>`;
    for (const sprache of sprachen) {
      for (const s of szenen) {
        const [titel, zeile] = s[sprache];
        const text = `<h1 style="font-size: ${f.titel}px">${titel.replace('|', '<br>')}</h1><p style="font-size: ${f.zeile}px">${zeile}</p>`;
        if (f.voll) {
          const dunkel = (von, bis) => `rgba(8,6,10,${von}) ${bis}`;
          const [lage, verlauf, abstand] = {
            oben: ['top: 0; height: 640px', `0deg, transparent, ${dunkel(0.96, '34%')}, ${dunkel(1, '55%')}`, 'top: 90px'],
            mitte: ['top: 800px; height: 450px', `180deg, transparent, ${dunkel(0.92, '30%')}, ${dunkel(0.92, '75%')}, transparent`, 'top: 872px'],
            unten: ['bottom: 0; height: 760px', `180deg, transparent, ${dunkel(0.86, '45%')}, ${dunkel(0.96, '100%')}`, 'bottom: 120px'],
          }[s.ort ?? 'unten'];
          await seite.setContent(`${kopf}<style>body { background: transparent }</style>
            <div style="position: absolute; left: 0; right: 0; ${lage}; background: linear-gradient(${verlauf})"></div>
            <div id="text" style="left: 0; right: 0; ${abstand}; align-items: center; text-align: center">${text}</div>`);
        } else {
          await seite.setContent(`${kopf}${grund(s.licht)}
          <div id="geraet" style="left: ${g.x - f.rand}px; top: ${g.y - f.rand}px; width: ${g.b + 2 * f.rand}px; height: ${g.h + 2 * f.rand}px; border-radius: ${g.b * 0.085 + f.rand}px"></div>
          <div id="text" style="${f.text}">${text}</div>`);
        }
        await seite.evaluate(() => document.fonts.ready);
        await seite.screenshot({ path: path.join(ausgabe, 'tafeln', `${name}-${sprache}-${s.id}.png`), omitBackground: true });
      }
      const [titel, zeile] = schluss[sprache];
      await seite.setContent(`${kopf}${grund('#7A2230').replaceAll(f.kegel, '50%')}
        <div id="text" style="inset: 0; align-items: center; text-align: center"><img src="${motiv}" style="width: ${name === 'hoch' ? 560 : 440}px"><h1 style="font-size: ${name === 'hoch' ? 108 : 130}px; letter-spacing: .12em; margin-right: -.12em">${titel}</h1><p style="font-size: ${f.zeile}px">${zeile}</p></div>`);
      await seite.evaluate(async () => { await document.fonts.ready; await document.images[0].decode(); });
      await seite.screenshot({ path: path.join(ausgabe, 'tafeln', `${name}-${sprache}-schluss.png`) });
    }
    await seite.setViewportSize({ width: g.b, height: g.h });
    await seite.setContent(`<style>* { margin: 0 } body { background: #000 } div { width: 100vw; height: 100vh; background: #fff; border-radius: ${g.b * 0.085}px }</style><div></div>`);
    await seite.screenshot({ path: path.join(ausgabe, 'tafeln', `${name}-maske.png`) });
  }
  await seite.close();
}

/// Ein Film: Szenen auf ihre Tafeln gelegt, weich überblendet, am Ende das Zeichen. Werte nach den
/// Vorgaben für App-Vorschauen (H.264 High 4.0, 30 Bilder, AAC, 15 bis 30 Sekunden).
function setzen(name, sprache) {
  const f = formate[name];
  const g = f.geraet;
  const eingaben = [];
  const filter = [];
  let nr = 0;
  const rein = (...a) => (eingaben.push(...a), nr++);
  const maske = f.voll ? -1 : rein('-loop', '1', '-framerate', '30', '-i', path.join(ausgabe, 'tafeln', `${name}-maske.png`));
  if (!f.voll) filter.push(`[${maske}]format=gray,split=${szenen.length}${szenen.map((_, i) => `[m${i}]`).join('')}`);
  szenen.forEach((s, i) => {
    const tafel = rein('-loop', '1', '-framerate', '30', '-t', `${s.dauer}`, '-i', path.join(ausgabe, 'tafeln', `${name}-${sprache}-${s.id}.png`));
    const spiel = rein('-framerate', '30', '-i', path.join(bilderVon(s.id, sprache), '%04d.jpg'));
    filter.push(`[${spiel}]scale=${g.b}:${g.h}:flags=lanczos,format=yuv444p[s${i}]`);
    if (f.voll) filter.push(`[s${i}][${tafel}]overlay=shortest=1,format=yuv420p,settb=1/30,fps=30[v${i}]`);
    else filter.push(`[s${i}][m${i}]alphamerge[a${i}]`, `[${tafel}][a${i}]overlay=${g.x}:${g.y}:shortest=1,format=yuv420p,settb=1/30,fps=30[v${i}]`);
  });
  const ende = rein('-loop', '1', '-framerate', '30', '-t', `${schluss.dauer}`, '-i', path.join(ausgabe, 'tafeln', `${name}-${sprache}-schluss.png`));
  filter.push(`[${ende}]format=yuv420p,settb=1/30,fps=30[v${szenen.length}]`);
  let laenge = szenen[0].dauer;
  let letzte = 'v0';
  [...szenen.slice(1), schluss].forEach((s, i) => {
    filter.push(`[${letzte}][v${i + 1}]xfade=transition=fade:duration=${blende}:offset=${(laenge - blende).toFixed(3)}[x${i}]`);
    letzte = `x${i}`;
    laenge += s.dauer - blende;
  });
  filter.push(`[${letzte}]${farbe}[bild]`);
  // Musik aus dem Spiel: Der dritte Schlag des Stücks fällt auf das Schlussbild, dazu Akkorde bei Wurf und Anklage.
  const start = (id) => szenen.slice(0, szenen.findIndex((s) => s.id === id)).reduce((t, s) => t + s.dauer - blende, 0);
  const ende0 = laenge - schluss.dauer;
  const spuren = [['musik_anklage', 0, 26.66 - ende0], ['stich_fund', start('wuerfel') + 1.1, 0], ['stich_anklage', start('anklage') + 1, 0], ['stich_auftakt', ende0, 0]];
  const klang = path.resolve(opt('klang', path.join(repo, 'assets/klang/musik')));
  if (existsSync(path.join(klang, 'musik_anklage.ogg'))) {
    spuren.forEach(([name, bei, ab], i) => {
      const spur = rein('-i', path.join(klang, `${name}.ogg`));
      filter.push(`[${spur}]aresample=48000,aformat=channel_layouts=stereo,atrim=start=${ab.toFixed(3)},asetpts=PTS-STARTPTS,adelay=${Math.round(bei * 1000)}:all=1[t${i}]`);
    });
    filter.push(`${spuren.map((_, i) => `[t${i}]`).join('')}amix=inputs=${spuren.length}:normalize=0,volume=4dB,alimiter=limit=0.89:level=0,atrim=0:${laenge.toFixed(3)},afade=t=in:d=0.2,afade=t=out:st=${(laenge - 1.6).toFixed(3)}:d=1.6[ton]`);
  } else {
    console.warn(`Keine Musik unter ${klang}, die Filme bleiben stumm.`);
    filter.push(`[${rein('-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo')}]atrim=0:${laenge.toFixed(3)}[ton]`);
  }
  const ziel = path.join(ausgabe, `mordakte-${name}-${sprache}.mp4`);
  ffmpeg(...eingaben, '-filter_complex', filter.join(';'), '-map', '[bild]', '-map', '[ton]', '-t', laenge.toFixed(3), '-c:v', 'libx264', '-profile:v', 'high', '-level:v', '4.0', '-pix_fmt', 'yuv420p', '-preset', 'medium', '-crf', '17', '-maxrate', '12M', '-bufsize', '12M', '-c:a', 'aac', '-b:a', '256k', '-ac', '2', '-movflags', '+faststart', ziel);
  console.log(`Film ${path.basename(ziel)}: ${laenge.toFixed(1)} s`);
}

/// Stumme Schleife ohne Text für das Handy auf der Webseite, dazu ihr erstes Bild als Standbild.
function schleife(sprache) {
  const ziel = path.join(repo, 'web/bilder');
  const filter = szenen.map((s, i) => `[${i}]scale=540:-2:flags=lanczos,format=yuv420p,settb=1/30,fps=30[v${i}]`);
  let laenge = 0;
  let letzte = 'v0';
  szenen.forEach((s, i) => {
    if (i) filter.push(`[${letzte}][v${i}]xfade=transition=fade:duration=${blende}:offset=${(laenge - blende).toFixed(3)}[x${i}]`);
    if (i) letzte = `x${i}`;
    laenge += s.dauer - (i ? blende : 0);
  });
  filter.push(`[${letzte}]${farbe}[bild]`);
  ffmpeg(...szenen.flatMap((s) => ['-framerate', '30', '-i', path.join(bilderVon(s.id, sprache), '%04d.jpg')]), '-filter_complex', filter.join(';'), '-map', '[bild]', '-c:v', 'libx264', '-profile:v', 'high', '-pix_fmt', 'yuv420p', '-preset', 'slow', '-crf', '27', '-movflags', '+faststart', path.join(ziel, `spiel-${sprache}.mp4`));
  ffmpeg('-i', path.join(bilderVon(szenen[0].id, sprache), '0000.jpg'), '-vf', 'scale=540:-2', '-c:v', 'libwebp', '-quality', '80', path.join(ziel, `spiel-${sprache}.webp`));
}

await fs.mkdir(ausgabe, { recursive: true });
if (!args.includes('--nur-setzen')) await aufnehmen();
if (!probe) {
  const browser = await starteBrowser();
  await tafeln(browser).finally(() => browser.close());
  for (const name of Object.keys(formate)) for (const sprache of sprachen) setzen(name, sprache);
  if (args.includes('--webseite')) for (const sprache of sprachen) schleife(sprache);
}
