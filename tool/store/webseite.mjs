// Webseite zum Spiel (deutsch und englisch): web/spiel.html, web/game.html und die Bilder unter web/bilder/.
// Aufruf: node tool/store/webseite.mjs            setzt nur die Seiten neu
//         node tool/store/webseite.mjs --bilder [--build <ordner>] [--nur <bild,…>]  nimmt die Bilder aus dem Web-Build neu auf
//         node tool/store/webseite.mjs --pruefen   Fehler, wenn die Seiten nicht zum Quelltext passen
// Texte stehen in tool/store/webseite_texte.mjs, die Akten in content/party/akten.json,
// Adresse und E-Mail in store/recht/betreiber.json.
import fs from 'node:fs/promises';
import path from 'node:path';
import { akten, texte } from './webseite_texte.mjs';
import * as zeichen from './zeichen.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const args = process.argv.slice(2);
const opt = (name, std) => (args.includes(`--${name}`) ? args[args.indexOf(`--${name}`) + 1] : std);
const web = path.join(repo, 'web');
const betreiber = JSON.parse(await fs.readFile(path.join(repo, 'store/recht/betreiber.json'), 'utf8'));
const adresse = (betreiber.webadresse ?? '').trim().replace(/\/+$/, '');
const seiten = { de: 'spiel.html', en: 'game.html' };

// Szenen quer aus der Karte, Handybilder ganz. Kein Ende und keine Auflösung: Sie zeigen den Täter.
const abend = (akte, phase, extra = '') => `?party=${akte}&n=6&bis=${phase}${extra}#/party`;
const aufnahmen = [
  ...akten.map((a) => ({ id: `akte-${a.id}`, route: abend(a.id, 'entscheidungen', '&zoom=1.2'), breite: 834, hoehe: 1112, ausschnitt: [57, 170, 720, 480], ziel: 720 })),
  // Auf den Handybildern steht Text, darum gibt es sie je Sprache.
  ...Object.keys(seiten).flatMap((sprache) => [
    { id: `handy-rollen-${sprache}`, route: abend('schlosskeller', 'rollen') },
    { id: `handy-gespraech-${sprache}`, route: abend('ravensmoor', 'entscheidungen', '&gespraech=zofe,1') },
    { id: `handy-anklage-${sprache}`, route: abend('nachtexpress', 'anklage') },
  ].map((a) => ({ ...a, sprache, breite: 440, hoehe: 900, ausschnitt: [0, 0, 440, 900], ziel: 540 }))),
];

async function bilder() {
  const { starteBrowser } = await import('../e2e/browser.mjs');
  const { starteServer } = await import('../e2e/server.mjs');
  const server = await starteServer(path.resolve(opt('build', path.join(repo, 'build/web'))));
  const browser = await starteBrowser();
  const nur = opt('nur', '').split(',').filter(Boolean);
  const offen = aufnahmen.filter((a) => !nur.length || nur.includes(a.id));
  await fs.mkdir(path.join(web, 'bilder'), { recursive: true });
  const arbeiter = async () => {
    for (let a = offen.shift(); a; a = offen.shift()) {
      const context = await browser.newContext({ locale: 'de-DE', viewport: { width: a.breite, height: a.hoehe }, deviceScaleFactor: 2 });
      context.setDefaultTimeout(180000);
      await context.addInitScript((sprache) => localStorage.setItem('flutter.mordakte.sprache', JSON.stringify(sprache)), a.sprache ?? 'de');
      const seite = await context.newPage();
      await seite.goto(`http://127.0.0.1:${server.address().port}/${a.route}`, { waitUntil: 'load' });
      await seite.locator('flt-glass-pane, flutter-view').first().waitFor({ state: 'attached' });
      await seite.waitForTimeout(Number(opt('warten', '16000')));
      const roh = (await seite.screenshot({ type: 'png' })).toString('base64');
      await context.close();
      const leinwand = await browser.newPage();
      const webp = await leinwand.evaluate(async ({ roh, a }) => {
        const bild = new Image();
        bild.src = `data:image/png;base64,${roh}`;
        await bild.decode();
        const [x, y, b, h] = a.ausschnitt.map((w) => w * 2);
        const c = document.createElement('canvas');
        c.width = a.ziel;
        c.height = Math.round((a.ziel * h) / b);
        const stift = c.getContext('2d');
        stift.imageSmoothingQuality = 'high';
        stift.drawImage(bild, x, y, b, h, 0, 0, c.width, c.height);
        return c.toDataURL('image/webp', 0.82).split(',')[1];
      }, { roh, a });
      await leinwand.close();
      await fs.writeFile(path.join(web, 'bilder', `${a.id}.webp`), Buffer.from(webp, 'base64'));
      console.log(`Aufnahme ${a.id}`);
    }
  };
  await Promise.all(Array.from({ length: 3 }, arbeiter));
  await browser.close();
  server.close();
}

if (args.includes('--bilder')) await bilder();

function seite(sprache) {
  const t = texte[sprache];
  const andere = sprache === 'de' ? 'en' : 'de';
  const titel = (a) => (sprache === 'en' && a.titelEn) || a.titel;
  // Vorschaubilder in Messengern brauchen eine volle Adresse; ohne `webadresse` bleiben sie weg.
  // bilder/vorschau-*.jpg ist die Funktionsgrafik aus bilder.mjs (play/<sprache>/images/featureGraphic.png).
  const teilen = adresse
    ? `
<link rel="canonical" href="${adresse}/${seiten[sprache]}">
<link rel="alternate" hreflang="de" href="${adresse}/${seiten.de}">
<link rel="alternate" hreflang="en" href="${adresse}/${seiten.en}">
<meta property="og:url" content="${adresse}/${seiten[sprache]}">
<meta property="og:image" content="${adresse}/bilder/vorschau-${sprache}.jpg">
<meta property="og:image:width" content="1024">
<meta property="og:image:height" content="500">
<meta name="twitter:card" content="summary_large_image">`
    : '';
  const mappen = akten.map((a, i) => `
    <li class="mappe" style="--reiter: ${[4, 34, 62][i % 3]}%">
      <span class="reiter">${sprache === 'de' ? a.reiter : a.reiter.replace('Akte', 'Case')}</span>
      <div class="deckel">
        <img src="bilder/akte-${a.id}.webp" width="720" height="480" alt="${t.aktenBild(titel(a))}"${i > 2 ? ' loading="lazy"' : ''}>
        <h3>${titel(a)}</h3>
        <p>${a[sprache]}</p>
      </div>
    </li>`).join('');
  const ablauf = t.ablauf.map((s) => `
    <li>
      <img src="bilder/${s.bild}-${sprache}.webp" width="540" height="1105" alt="${s.alt}" loading="lazy">
      <div><p class="zeit">${s.zeit}</p><h3>${s.titel}</h3><p>${s.text}</p></div>
    </li>`).join('');
  return `<!DOCTYPE html>
<html lang="${sprache}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${t.titel}</title>
<!-- Erzeugt von tool/store/webseite.mjs, nicht von Hand ändern. -->
<meta name="description" content="${t.beschreibung}">
<meta name="theme-color" content="#0D0C11">
<meta property="og:type" content="website">
<meta property="og:title" content="${t.titel}">
<meta property="og:description" content="${t.beschreibung}">${teilen}
<link rel="icon" href="favicon.png">
<link rel="apple-touch-icon" href="icons/Icon-192.png">
<link rel="stylesheet" href="spiel.css">
</head>
<body>
<header class="held">
  <nav>
    <strong>MORDAKTE</strong>
    <a href="${seiten[andere]}" lang="${andere}" hreflang="${andere}">${t.andere}</a>
  </nav>
  <div class="held-text">
    <h1>${t.held[0]}<br>${t.held[1]}</h1>
    <p>${t.einstieg}</p>
    <a class="knopf" href="./">${t.spielen}</a>
    <p class="bald">${t.bald}</p>
  </div>
  <div class="held-bild">
    <video width="540" height="1170" poster="bilder/spiel-${sprache}.webp" autoplay muted loop playsinline aria-label="${t.heldBild}">
      <source src="bilder/spiel-${sprache}.mp4" type="video/mp4" media="(prefers-reduced-motion: no-preference)">
    </video>
    <button type="button" aria-label="${t.anhalten}" aria-pressed="false" onclick="const v = this.previousElementSibling, an = v.paused; an ? v.play() : v.pause(); this.ariaPressed = !an"></button>
  </div>
</header>
<main>
  <section class="akten">
    <h2>${t.aktenTitel}</h2>
    <p class="vorspann">${t.aktenText}</p>
    <ul class="mappen">${mappen}
    </ul>
  </section>
  <section class="ablauf">
    <h2>${t.ablaufTitel}</h2>
    <ol>${ablauf}
    </ol>
  </section>
  <section class="weisen">
    <h2>${t.weisenTitel}</h2>
    <dl>${t.weisen.map(([w, x]) => `
      <div><dt>${w}</dt><dd>${x}</dd></div>`).join('')}
    </dl>
  </section>
  <section class="hilfe" id="hilfe">
    <h2>${t.hilfeTitel}</h2>${t.hilfe.map(([f, a]) => `
    <details><summary>${f}</summary><p>${a}</p></details>`).join('')}
    <p>${t.kontakt((betreiber.email ?? '').trim())}</p>
  </section>
</main>
<footer>
  <p>${t.schluss}</p>
  <p>${[[seiten[andere], t.andere], ...t.fuss].map(([ziel, name]) => `<a href="${ziel}">${name}</a>`).join('')}</p>
</footer>
</body>
</html>
`;
}

/// Kopf der Spielseite selbst: Wer eine Einladung verschickt, zeigt damit dieses Bild und diese Worte.
async function spielseite() {
  const t = texte.de.einladung;
  const kopf = [
    `<meta name="description" content="${t.text}">`,
    '<meta property="og:type" content="website">',
    '<meta property="og:site_name" content="Mordakte">',
    `<meta property="og:title" content="${t.titel}">`,
    `<meta property="og:description" content="${t.text}">`,
    ...(adresse ? [`<meta property="og:image" content="${adresse}/bilder/vorschau-de.jpg">`, '<meta property="og:image:width" content="1024">', '<meta property="og:image:height" content="500">', '<meta name="twitter:card" content="summary_large_image">'] : []),
  ];
  const html = await fs.readFile(path.join(web, 'index.html'), 'utf8');
  return html.replace(/(<!-- teilen: .* -->\n)[^]*?(  <!-- \/teilen -->)/, (_, von, bis) => `${von}${kopf.map((z) => `  ${z}\n`).join('')}${bis}`);
}

const soll = [
  ...Object.keys(seiten).map((s) => [path.join(web, seiten[s]), seite(s)]),
  [path.join(web, 'index.html'), await spielseite()],
  [path.join(web, 'icons/lupe.svg'), zeichen.motiv()],
];
if (args.includes('--pruefen')) {
  const alt = [];
  for (const [datei, text] of soll) if ((await fs.readFile(datei, 'utf8').catch(() => '')) !== text) alt.push(datei);
  if (alt.length) {
    console.error(`Veraltet: ${alt.map((d) => path.relative(repo, d)).join(', ')} (node tool/store/webseite.mjs)`);
    process.exit(1);
  }
} else {
  for (const [datei, text] of soll) await fs.writeFile(datei, text);
}
