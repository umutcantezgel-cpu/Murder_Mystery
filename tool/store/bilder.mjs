// Store-Bilder: nimmt das Spiel aus dem aktuellen Web-Build auf und setzt daraus die Screenshots
// und die Funktionsgrafik für Google Play und den App Store, deutsch und englisch.
// Aufruf: node tool/store/bilder.mjs [--build <ordner>] [--ausgabe <ordner>] [--warten <ms>] [--parallel <n>] [--nur <motiv,…>] [--nur-setzen]
//   --nur         nimmt nur diese Motive neu auf (die übrigen Aufnahmen müssen vorliegen)
//   --nur-setzen  nimmt die vorhandenen Aufnahmen unter <ausgabe>/roh und setzt nur die Bilder neu
// Ergebnis (Vorgabe build/store-bilder):
//   play/<sprache>/…       Texte aus store/metadata/android und images/ im Aufbau von fastlane supply
//   appstore/<sprache>/…   Screenshots im Aufbau von fastlane deliver
//   uebersicht-<sprache>.jpg  alle Motive auf einen Blick
// Voraussetzung: flutter build web --release --no-web-resources-cdn, Playwright wie in tool/e2e/README.md.
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import { starteServer } from '../e2e/server.mjs';
import * as zeichen from './zeichen.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const args = process.argv.slice(2);
const opt = (name, std) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && i + 1 < args.length ? args[i + 1] : std;
};
const build = path.resolve(opt('build', path.join(repo, 'build/web')));
const ausgabe = path.resolve(opt('ausgabe', path.join(repo, 'build/store-bilder')));
const warte = Number(opt('warten', '11000'));
const roh = path.join(ausgabe, 'roh');
await fs.mkdir(roh, { recursive: true });

const akten = JSON.parse(await fs.readFile(path.join(repo, 'content/party/akten.json'), 'utf8')).akten.length;
const zahl = {
  de: ['', 'Eine Akte', 'Zwei Akten', 'Drei Akten', 'Vier Akten', 'Fünf Akten', 'Sechs Akten', 'Sieben Akten', 'Acht Akten'][akten] ?? `${akten} Akten`,
  en: ['', 'One case', 'Two cases', 'Three cases', 'Four cases', 'Five cases', 'Six cases', 'Seven cases', 'Eight cases'][akten] ?? `${akten} cases`,
};

// Kein Ende und keine Auflösung: Sie zeigen den Täter.
const abend = (akte, phase, extra = '') => `?party=${akte}&n=6&bis=${phase}${extra}#/party`;
// `laenger`: zusätzliche Wartezeit in ms, bis alle Mappen auf dem Schreibtisch liegen.
// `tippen`: Stelle je Gerät, die vor der Aufnahme angetippt wird. `blaettern`: so viele Punkte weit nach unten.
// Google Play nimmt je Gerät nur acht Bilder, der App Store zehn: Die letzten beiden gibt es nur dort.
const motive = [
  { id: 'ravensmoor', route: abend('ravensmoor', 'entscheidungen', '&gespraech=1&zoom=1.2'), licht: '#7A2230', de: ['Einer von euch|war es.', 'Der Krimi-Abend für 4 bis 20 Personen'], en: ['One of you|did it.', 'A murder mystery night for 4 to 20'] },
  { id: 'detektei', route: '', laenger: 14000, blaettern: { handy: 1200, tablet: 400 }, licht: '#8A5A1E', de: [`${zahl.de}.|Jede lösbar.`, 'Such dir einen Fall aus'], en: [`${zahl.en}.|All solvable.`, 'Pick a file from the desk'] },
  { id: 'gespraech', route: abend('ravensmoor', 'entscheidungen', '&gespraech=zofe,1'), licht: '#7A2230', de: ['Frag nach.|Oder bluff.', 'Zeugen merken sich, wie du fragst'], en: ['Ask nicely.|Or bluff.', 'Witnesses remember how you ask'] },
  { id: 'siegel', route: abend('siegel', 'entscheidungen', '&zoom=1.0'), licht: '#9A5A1C', de: ['Dreitausend Jahre|versiegelt.', 'Das rote Siegel'], en: ['Sealed for three|thousand years.', 'The Red Seal'] },
  { id: 'rollen', route: abend('schlosskeller', 'rollen'), licht: '#8A5A1E', de: ['Jede Rolle hat|ein Geheimnis.', 'Reihum am Handy, verdeckt gelesen'], en: ['Every role|hides a secret.', 'Pass the phone, read in private'] },
  { id: 'bluepalm', route: abend('blue_palm', 'entscheidungen', '&zoom=0.9'), licht: '#6A2A8C', de: ['Geh durch|den Tatort.', 'Räume durchsuchen, Spuren sichern'], en: ['Walk through|the scene.', 'Search rooms, secure the evidence'] },
  { id: 'spielweise', laenger: 8000, route: '?screen=neu&akte=schlosskeller', licht: '#8A5A1E', de: ['Allein, reihum|oder online.', 'Bots, ein Gerät oder jeder am eigenen'], en: ['Solo, shared|or online.', 'Bots, one device or one each'] },
  { id: 'anklage', route: abend('nachtexpress', 'anklage'), tippen: { handy: [314, 624], tablet: [290, 734] }, licht: '#24407A', de: ['Am Morgen|klagst du an.', 'Liegst du richtig?'], en: ['At dawn|you accuse.', 'Are you sure?'] },
  { id: 'abendfrieden', route: abend('abendfrieden', 'entscheidungen', '&zoom=1.0'), licht: '#2F6A3A', de: ['Zehn Minuten|Stille.', 'Mord im Abendfrieden'], en: ['Ten minutes|of silence.', 'Murder at Evenrest Gardens'] },
  { id: 'sendeschluss', route: abend('sendeschluss', 'entscheidungen', '&zoom=1.3'), licht: '#1F6470', de: ['Live auf Sendung.|Der Tote ist echt.', 'Sendeschluss 1961'], en: ['Live on air.|The body is real.', 'Sign-Off 1961'] },
];
const geraete = {
  handy: { width: 440, height: 956, faktor: 2.5 },
  tablet: { width: 834, height: 1112, faktor: 2.1 },
};
// `kopf` ist der Anteil der Höhe für die Überschrift; das Gerät füllt den Rest.
const formate = [
  { name: 'iphone', geraet: 'handy', breite: 1320, hoehe: 2868, kopf: 0.2, ziel: (s, i, m) => `appstore/${s}/iphone-69-${i}-${m}.jpg` },
  { name: 'ipad', geraet: 'tablet', breite: 2064, hoehe: 2752, kopf: 0.19, ziel: (s, i, m) => `appstore/${s}/ipad-13-${i}-${m}.jpg` },
  { name: 'play-handy', hoechstens: 8, geraet: 'handy', breite: 1080, hoehe: 1920, kopf: 0.2, ziel: (s, i, m) => `play/${s}/images/phoneScreenshots/${i}-${m}.jpg` },
  { name: 'play-7-zoll', hoechstens: 8, geraet: 'tablet', breite: 1200, hoehe: 1920, kopf: 0.19, ziel: (s, i, m) => `play/${s}/images/sevenInchScreenshots/${i}-${m}.jpg` },
  { name: 'play-10-zoll', hoechstens: 8, geraet: 'tablet', breite: 1600, hoehe: 2560, kopf: 0.19, ziel: (s, i, m) => `play/${s}/images/tenInchScreenshots/${i}-${m}.jpg` },
];
const sprachen = { 'de-DE': 'de', 'en-US': 'en' };

const browser = await starteBrowser();
const fehler = [];

async function aufnehmen() {
  const server = await starteServer(build);
  const base = `http://127.0.0.1:${server.address().port}/`;
  const nur = opt('nur', '').split(',').filter(Boolean);
  const offen = Object.entries(geraete).flatMap(([geraet, g]) => motive.filter((m) => !nur.length || nur.includes(m.id)).flatMap((m) => Object.values(sprachen).map((sprache) => ({ geraet, g, m, sprache }))));
  const arbeiter = async () => {
    for (let auftrag = offen.shift(); auftrag; auftrag = offen.shift()) {
      const { geraet, g, m, sprache } = auftrag;
      const context = await browser.newContext({ locale: sprache === 'de' ? 'de-DE' : 'en-GB', viewport: { width: g.width, height: g.height }, deviceScaleFactor: g.faktor });
      await context.addInitScript((sprache) => {
        localStorage.setItem('flutter.mordakte.name', JSON.stringify(sprache === 'de' ? 'Ermittlerin' : 'Inspector'));
        localStorage.setItem('flutter.mordakte.sprache', JSON.stringify(sprache));
      }, sprache);
      // Ohne Grafikkarte braucht ein einziges Bild der Szene bis zu einer Minute.
      context.setDefaultTimeout(180000);
      const seite = await context.newPage();
      seite.on('pageerror', (e) => fehler.push(`${m.id}@${geraet}-${sprache}: ${e.message}`));
      await seite.goto(base + m.route, { waitUntil: 'load' });
      await seite.locator('flt-glass-pane, flutter-view').first().waitFor({ state: 'attached' });
      await seite.waitForTimeout(warte + (m.laenger ?? 0));
      if (m.blaettern) {
        await seite.mouse.move(6, g.height / 2);
        // Der Weg des Rads schrumpft im Browser mit dem Quadrat der Pixeldichte.
        await seite.mouse.wheel(0, m.blaettern[geraet] * g.faktor ** 2);
        await seite.waitForTimeout(6000);
      }
      if (m.tippen) {
        await seite.mouse.click(...m.tippen[geraet]);
        await seite.waitForTimeout(5000);
      }
      // Auf langsamen Rechnern ist die Szene dann manchmal noch schwarz; ein leeres Bild ist als JPEG winzig.
      const mindestens = g.width * g.height * g.faktor ** 2 * 0.06;
      let bild = await seite.screenshot({ type: 'jpeg', quality: 95 });
      for (let versuch = 0; bild.length < mindestens && versuch < 10; versuch++) {
        await seite.waitForTimeout(3000);
        bild = await seite.screenshot({ type: 'jpeg', quality: 95 });
      }
      if (bild.length < mindestens) fehler.push(`${m.id}@${geraet}-${sprache}: Bild bleibt leer`);
      await fs.writeFile(path.join(roh, `${geraet}-${m.id}-${sprache}.jpg`), bild);
      console.log(`Aufnahme ${geraet} ${m.id} ${sprache}`);
      await context.close();
    }
  };
  await Promise.all(Array.from({ length: Number(opt('parallel', '3')) }, arbeiter));
  server.close();
}

const datei = async (p, typ) => `data:${typ};base64,${(await fs.readFile(p)).toString('base64')}`;
const alsBild = (svg) => `data:image/svg+xml;base64,${Buffer.from(svg).toString('base64')}`;

async function setzen() {
  const playfair = await datei(path.join(repo, 'assets/fonts/PlayfairDisplay-Variabel.ttf'), 'font/ttf');
  const maschine = await datei(path.join(repo, 'assets/fonts/SpecialElite-Regular.ttf'), 'font/ttf');
  const kopf = `<style>
    @font-face { font-family: Playfair; src: url(${playfair}); font-weight: 400 900; }
    @font-face { font-family: Maschine; src: url(${maschine}); }
    * { box-sizing: border-box; margin: 0; }
    html, body { overflow: hidden; background: ${zeichen.farben.grund}; }
    #blatt { position: relative; width: var(--b); height: var(--h); overflow: hidden;
      background: radial-gradient(ellipse 120% 75% at 50% 12%, color-mix(in srgb, var(--licht) 78%, ${zeichen.farben.nachtOben}), ${zeichen.farben.nachtOben} 68%, ${zeichen.farben.grund}); }
    #kegel { position: absolute; left: 50%; top: 0; width: 110%; height: 100%; transform: translateX(-50%);
      background: linear-gradient(180deg, rgba(246,199,126,.30), rgba(246,199,126,.02) 75%); clip-path: polygon(44% 0, 56% 0, 100% 100%, 0 100%); }
    #text { position: absolute; left: 0; right: 0; top: 0; height: calc(var(--h) * var(--kopf)); display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; }
    h1 { font: 800 calc(var(--e) * 8.6) Playfair; line-height: 1.12; padding-bottom: .08em; background: linear-gradient(180deg, ${zeichen.farben.messingHell}, #DDB25A); -webkit-background-clip: text; color: transparent; }
    p { font: calc(var(--e) * 3.7) Maschine; color: ${zeichen.farben.blatt}; margin-top: calc(var(--e) * 1.4); }
    #geraet { position: absolute; left: 50%; transform: translateX(-50%); top: calc(var(--h) * var(--kopf)); height: calc(var(--h) * (1 - var(--kopf)) - var(--e) * 5);
      border-radius: calc(var(--e) * 4.4); padding: calc(var(--e) * 1.1); background: linear-gradient(150deg, #3A3340, #0A090D 40%, #221E27);
      box-shadow: 0 0 0 calc(var(--e) * .22) ${zeichen.farben.messingDunkel}, 0 calc(var(--e) * 3) calc(var(--e) * 8) rgba(0,0,0,.65); }
    #geraet img { display: block; height: 100%; border-radius: calc(var(--e) * 3.4); }
  </style>`;
  const seite = await browser.newPage();
  await seite.setContent(`${kopf}<div id="blatt"><div id="kegel"></div><div id="text"><h1></h1><p></p></div><div id="geraet"><img></div></div>`);
  for (const f of formate) {
    await seite.setViewportSize({ width: f.breite, height: f.hoehe });
    for (const [i, m] of motive.slice(0, f.hoechstens).entries()) {
      for (const [ordner, sprache] of Object.entries(sprachen)) {
        const bild = await datei(path.join(roh, `${f.geraet}-${m.id}-${sprache}.jpg`), 'image/jpeg');
        const [titel, zeile] = m[sprache];
        await seite.evaluate(async ({ f, licht, titel, zeile, bild }) => {
          const s = document.documentElement.style;
          s.setProperty('--b', `${f.breite}px`);
          s.setProperty('--h', `${f.hoehe}px`);
          s.setProperty('--kopf', f.kopf);
          // Schrift und Rahmen wachsen mit der Kante, die enger ist.
          s.setProperty('--e', `${Math.min(f.breite, f.hoehe * 0.6) / 100}px`);
          s.setProperty('--licht', licht);
          document.querySelector('h1').innerHTML = titel.replace('|', '<br>');
          document.querySelector('p').textContent = zeile;
          const img = document.querySelector('img');
          if (img.src !== bild) { img.src = bild; await img.decode(); }
          await document.fonts.ready;
        }, { f: { breite: f.breite, hoehe: f.hoehe, kopf: f.kopf }, licht: m.licht, titel, zeile, bild });
        const ziel = path.join(ausgabe, f.ziel(ordner, String(i + 1).padStart(2, '0'), m.id));
        await fs.mkdir(path.dirname(ziel), { recursive: true });
        await seite.screenshot({ path: ziel, type: 'jpeg', quality: 88 });
      }
    }
    console.log(`Gesetzt ${f.name}`);
  }

  // Funktionsgrafik für Play (1024 × 500): links das Zeichen, rechts der Salon von Ravensmoor ohne den Auftrag am oberen Rand.
  const zeilen = { de: 'Der Krimi-Abend für 4 bis 20', en: 'A murder mystery night' };
  await seite.setViewportSize({ width: 1024, height: 500 });
  for (const [ordner, sprache] of Object.entries(sprachen)) {
    const szene = await datei(path.join(roh, `tablet-ravensmoor-${sprache}.jpg`), 'image/jpeg');
    await seite.setContent(`${kopf}<div style="position: relative; width: 1024px; height: 500px; overflow: hidden; background: ${zeichen.farben.grund}">
      <img src="${szene}" style="position: absolute; left: 535px; top: -276px; width: 920px; filter: brightness(1.25) saturate(1.1)">
      <div style="position: absolute; inset: 0; background: linear-gradient(180deg, ${zeichen.farben.grund} 8%, rgba(13,12,17,0) 34%), linear-gradient(90deg, ${zeichen.farben.grund} 52%, rgba(13,12,17,.5) 59%, rgba(13,12,17,0) 68%)"></div>
      <img src="${alsBild(zeichen.motiv())}" style="position: absolute; left: 26px; top: 18px; width: 290px">
      <div style="position: absolute; left: 62px; top: 300px"><h1 style="font: 800 78px Playfair; letter-spacing: 11px; line-height: 1.1; white-space: nowrap">MORDAKTE</h1>
      <p style="font: 27px Maschine; margin-top: 8px">${zeilen[sprache]}</p></div></div>`);
    await seite.evaluate(async () => { await document.fonts.ready; await Promise.all([...document.images].map((i) => i.decode())); });
    await seite.screenshot({ path: path.join(ausgabe, 'play', ordner, 'images/featureGraphic.png') });
    await fs.cp(path.join(repo, 'store/metadata/android', ordner), path.join(ausgabe, 'play', ordner), { recursive: true });
  }

  // Übersicht zum Durchsehen. Je Sprache eine neue Seite, damit der Speicher der großen Bilder vorher frei wird.
  await seite.close();
  for (const [ordner] of Object.entries(sprachen)) {
    const seite = await browser.newPage({ viewport: { width: 2000, height: 860 } });
    const reihe = async (f, hoehe) => (await Promise.all(motive.slice(0, f.hoechstens).map(async (m, i) => `<img src="${await datei(path.join(ausgabe, f.ziel(ordner, String(i + 1).padStart(2, '0'), m.id)), 'image/jpeg')}" style="height: ${hoehe}px">`))).join('');
    await seite.setContent(`<style>body { margin: 10px; background: #555; } div { display: flex; gap: 10px; margin-bottom: 10px; }</style><div>${await reihe(formate[2], 425)}</div><div>${await reihe(formate[3], 380)}</div>`);
    // Nacheinander und mit den kleineren Größen: Alle großen Bilder auf einmal sprengen kleine Rechner.
    // Reicht der Speicher trotzdem kurz nicht, klappt es beim zweiten Mal.
    await seite.evaluate(async () => {
      for (const i of document.images) await i.decode().catch(() => new Promise((r) => setTimeout(r, 1000)).then(() => i.decode()));
    });
    await seite.screenshot({ path: path.join(ausgabe, `uebersicht-${ordner}.jpg`), type: 'jpeg', quality: 88 });
    await seite.close();
  }
}

try {
  if (!args.includes('--nur-setzen')) await aufnehmen();
  if (!fehler.length) await setzen();
} finally {
  await browser.close();
}
if (fehler.length) {
  console.error(fehler.join('\n'));
  process.exit(1);
}
