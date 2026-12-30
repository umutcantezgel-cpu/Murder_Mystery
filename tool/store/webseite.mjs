// Webseite zum Spiel (deutsch und englisch): web/spiel.html, web/game.html und die Bilder unter web/bilder/.
// Aufruf: node tool/store/webseite.mjs            setzt nur die Seiten neu
//         node tool/store/webseite.mjs --bilder    macht die Handy- und Vorschaubilder neu; vorher `node tool/store/bilder.mjs`
//         node tool/store/webseite.mjs --bilder=kasse,alibi   nur diese Handybilder; aufgenommen mit NUR=kasse,alibi GERAET=handy (store_bild_test.dart)
//         node tool/store/webseite.mjs --fernseher   macht die Bilder im Fernseher neu; aufgenommen mit `bash tool/store/fernseher.sh`
//         node tool/store/webseite.mjs --pruefen   Fehler, wenn die Seiten nicht zum Quelltext passen
// Räume, Leute und Schriften der Plakate kommen aus dem Web-Build der App (assets/assets/…), neben dem die Seiten liegen.
// Den Film (spiel-*.mp4) macht tool/store/film.mjs. Texte stehen in tool/store/webseite_texte.mjs,
// Adresse und E-Mail in store/recht/betreiber.json.
import fs from 'node:fs/promises';
import path from 'node:path';
import { akten, texte } from './webseite_texte.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const args = process.argv.slice(2);
const web = path.join(repo, 'web');
const betreiber = JSON.parse(await fs.readFile(path.join(repo, 'store/recht/betreiber.json'), 'utf8'));
const adresse = (betreiber.webadresse ?? '').trim().replace(/\/+$/, '');
const seiten = { de: 'spiel.html', en: 'game.html' };

// Handybilder der Seite: Szenen aus tool/bild/store_bild_test.dart. Kein Ende und keine Auflösung: Sie zeigen den Täter.
const blatt = { links: 60, oben: 26, breite: 1320, hoehe: { de: 1546, en: 1512 } }; // Der Bogen Papier auf der Aufnahme `blatt`.
const handys = ['verhoer', 'wand', 'geschichte', 'kartei', 'kasse', 'kalender', 'altstadt', 'buero', 'puppenhaus', 'stummfilm', 'auf_sendung', 'peilwagen', 'kabinett', 'elstern', 'passagiere', 'unruh', 'stammrunde', 'rueckwaerts', 'handschuh', 'butler', 'vogelfrei', 'bunterabend', 'gesucht', 'maulwurf', 'hotel', 'geruecht', 'alibi', 'augenzeuge', 'rollen', 'burg', 'anklage'];

// Umfang der langen Geschichte, abgerundet: Die Zahlen bleiben wahr, wenn Kapitel dazukommen.
const verzeichnis = JSON.parse(await fs.readFile(path.join(repo, 'content/ermittlung/index.json'), 'utf8'));
const umfang = {
  kapitel: Math.floor((verzeichnis.kapitel.length - 1) / 10) * 10,
  stunden: Math.floor(verzeichnis.kapitel.reduce((summe, k) => summe + verzeichnis.uebersicht[k].minuten, 0) / 600) * 10,
};
const fuelle = (text) => text.replace('{kapitel}', umfang.kapitel).replace('{stunden}', umfang.stunden);

async function bilder(nur) {
  const { starteBrowser } = await import('../e2e/browser.mjs');
  const { bild, breitbild } = await import('./satz.mjs');
  const browser = await starteBrowser();
  const leinwand = await browser.newPage();
  for (const sprache of Object.keys(seiten)) {
    for (const id of nur ?? handys) {
      const webp = await leinwand.evaluate(async (quelle) => {
        const bild = new Image();
        bild.src = quelle;
        await bild.decode();
        const c = document.createElement('canvas');
        c.width = 540;
        c.height = Math.round((540 * bild.naturalHeight) / bild.naturalWidth);
        const stift = c.getContext('2d');
        stift.imageSmoothingQuality = 'high';
        stift.drawImage(bild, 0, 0, c.width, c.height);
        return c.toDataURL('image/webp', 0.82).split(',')[1];
      }, await bild(`build/store-bilder/roh/handy-${id}-${sprache}.png`));
      await fs.writeFile(path.join(web, 'bilder', `handy-${id}-${sprache}.webp`), Buffer.from(webp, 'base64'));
    }
    if (nur) continue;
    const titelseite = await leinwand.evaluate(async ([quelle, b]) => {
      const bild = new Image();
      bild.src = quelle;
      await bild.decode();
      const c = document.createElement('canvas');
      c.width = 1080;
      c.height = Math.round((1080 * b.hoehe) / b.breite);
      const stift = c.getContext('2d');
      stift.imageSmoothingQuality = 'high';
      stift.drawImage(bild, b.links, b.oben, b.breite, b.hoehe, 0, 0, c.width, c.height);
      return c.toDataURL('image/webp', 0.8).split(',')[1];
    }, [await bild(`build/store-bilder/roh/handy-blatt-${sprache}.png`), { ...blatt, hoehe: blatt.hoehe[sprache] }]);
    await fs.writeFile(path.join(web, 'bilder', `blatt-${sprache}.webp`), Buffer.from(titelseite, 'base64'));
    await breitbild(browser, { breite: 1024, hoehe: 500, zeile: texte[sprache].vorschau, ziel: path.join(web, 'bilder', `vorschau-${sprache}.jpg`), typ: 'jpeg' });
  }
  await browser.close();
}

/// Was auf dem Fernseher steht und was derweil auf einem Handy: Aufnahmen der Bildwerkstatt (tool/store/fernseher.sh).
async function fernsehbilder() {
  const { starteBrowser } = await import('../e2e/browser.mjs');
  const { bild } = await import('./satz.mjs');
  const browser = await starteBrowser();
  const leinwand = await browser.newPage();
  for (const sprache of Object.keys(seiten)) {
    for (const [id] of texte[sprache].fernseher.kanaele) {
      for (const [art, breite] of [['tv', 1280], ['tvhand', 540]]) {
        const webp = await leinwand.evaluate(async ([quelle, breite]) => {
          const bild = new Image();
          bild.src = quelle;
          await bild.decode();
          const c = document.createElement('canvas');
          c.width = breite;
          c.height = Math.round((breite * bild.naturalHeight) / bild.naturalWidth);
          const stift = c.getContext('2d');
          stift.imageSmoothingQuality = 'high';
          stift.drawImage(bild, 0, 0, c.width, c.height);
          return c.toDataURL('image/webp', 0.8).split(',')[1];
        }, [await bild(`build/fernseher/${art}-${id}-${sprache}.png`), breite]);
        await fs.writeFile(path.join(web, 'bilder', `${art}-${id}-${sprache}.webp`), Buffer.from(webp, 'base64'));
      }
    }
  }
  await browser.close();
}

if (args.includes('--fernseher')) await fernsehbilder();
for (const a of args) if (a.startsWith('--bilder')) await bilder(a.split('=')[1]?.split(','));

const handy = (id, sprache, alt) => `<img class="handy" src="bilder/handy-${id}-${sprache}.webp" width="540" height="1173" alt="${alt}" loading="lazy">`;

function seite(sprache) {
  const t = texte[sprache];
  const andere = sprache === 'de' ? 'en' : 'de';
  // Vorschaubilder in Messengern brauchen eine volle Adresse; ohne `webadresse` bleiben sie weg.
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
  // | trennt die Zeilen auf dem Plakat.
  const plakate = akten.map((a, i) => {
    const titel = a.titel[sprache];
    return `
    <li>
      <a class="plakat ${a.id}" href="./#/akte/${a.id}" aria-label="${titel.replaceAll('-|', '').replaceAll('|', ' ')}">
        <img class="raum" src="assets/assets/kulissen/${a.id}_1.webp" width="1600" height="1000" alt=""${i > 3 ? ' loading="lazy"' : ''}>
        <img class="leute" src="assets/assets/plakate/${a.id}.webp" width="1200" height="800" alt=""${i > 3 ? ' loading="lazy"' : ''}>
        <span aria-hidden="true"${titel.split('|').length > 2 ? ' class="drei"' : ''}>${titel.replaceAll('-|', '<br>').replaceAll('|', '<br>')}</span>
      </a>
      <p>${a[sprache]}</p>
    </li>`;
  }).join('');
  const ablauf = t.ablauf.map((s) => `
    <li>
      ${handy(s.bild, sprache, s.alt)}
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
<meta name="theme-color" content="#17060D">
<meta property="og:type" content="website">
<meta property="og:title" content="${t.titel}">
<meta property="og:description" content="${t.beschreibung}">${teilen}
<link rel="icon" href="favicon.png">
<link rel="apple-touch-icon" href="icons/Icon-192.png">
<link rel="stylesheet" href="spiel.css">
</head>
<body>
<header class="held">
  <img class="raum" src="assets/assets/kulissen/ravensmoor_2.webp" width="1600" height="1000" alt="">
  <img class="leute" src="assets/assets/plakate/ravensmoor.webp" width="1200" height="800" alt="${t.heldBild}">
  <nav>
    <strong>MORDAKTE</strong>
    <a href="${seiten[andere]}" lang="${andere}" hreflang="${andere}">${t.andere}</a>
  </nav>
  <div class="held-text">
    <h1>${t.held[0]} <b>${t.held[1]}</b></h1>
    <p>${t.einstieg}</p>
    <a class="knopf" href="./">${t.spielen}</a>
    <p class="bald">${t.bald}</p>
  </div>
</header>
<main>
  <section class="akten">
    <h2>${t.aktenTitel}</h2>
    <p class="vorspann">${t.aktenText}</p>
    <ul>${plakate}
    </ul>
  </section>
  <section class="haelfte">
    <img class="raum" src="assets/assets/kulissen/haelfte_2.webp" width="1600" height="1000" alt="" loading="lazy">
    <div>
      <h2>${t.haelfteTitel}</h2>
      <p class="vorspann">${fuelle(t.haelfteText)}</p>
      <dl>${t.haelfte.map(([w, x]) => `
        <div><dt>${w}</dt><dd>${x}</dd></div>`).join('')}
      </dl>
      <a class="knopf" href="./#/geschichte">${t.haelfteKnopf}</a>
    </div>
    <div class="paar">
      ${handy('wand', sprache, t.haelfteBilder[0])}
      ${handy('verhoer', sprache, t.haelfteBilder[1])}
    </div>
    <div class="paar links">
      ${handy('geschichte', sprache, t.haelfteBilder[2])}
      ${handy('kartei', sprache, t.haelfteBilder[3])}
    </div>
    <div>
      <h2>${t.fadenTitel}</h2>
      <p class="vorspann">${t.fadenText}</p>
      <dl>${t.faden.map(([w, x]) => `
        <div><dt>${w}</dt><dd>${x}</dd></div>`).join('')}
      </dl>
    </div>
  </section>
  <section class="fernseher">
    <img class="raum" src="assets/assets/kulissen/grosse_buehne_1.webp" width="1600" height="900" alt="" loading="lazy">
    <div class="wohnzimmer">
      <div class="roehre">${t.fernseher.kanaele.map(([id, , schirm]) => `
        <img class="${id}" src="bilder/tv-${id}-${sprache}.webp" width="1280" height="720" alt="${schirm}" loading="lazy">`).join('')}
      </div>
      <div class="hand">${t.fernseher.kanaele.map(([id, , , hand]) => `
        <img class="${id}" src="bilder/tvhand-${id}-${sprache}.webp" width="540" height="1169" alt="${hand}" loading="lazy">`).join('')}
      </div>
      <fieldset>
        <legend>${t.fernseher.umschalten}</legend>${t.fernseher.kanaele.map(([id, name], i) => `
        <label><input type="radio" name="kanal" value="${id}"${i ? '' : ' checked'}><span>${name}</span></label>`).join('')}
      </fieldset>
    </div>
    <div class="ansage">
      <h2>${t.fernseher.titel}</h2>
      <p class="vorspann">${t.fernseher.text}</p>
      <dl>${t.fernseher.punkte.map(([w, x]) => `
        <div><dt>${w}</dt><dd>${x}</dd></div>`).join('')}
      </dl>
      <a class="knopf" href="./#/buehne">${t.fernseher.knopf}</a>
    </div>
  </section>
  <section class="zwischendurch">${t.zwischendurch.map((z) => `
    <div class="${z.id}">
      <img class="raum" src="assets/assets/kulissen/${z.kulisse ?? z.id}_1.webp" width="1600" height="1000" alt="" loading="lazy">
      ${handy(z.id, sprache, z.alt)}
      <div>
        <h2>${z.titel}</h2>
        <p>${z.text}</p>
        <a class="knopf" href="./#/${z.ziel ?? z.id}">${z.knopf}</a>
      </div>
    </div>`).join('')}
  </section>
  <section class="taeglich">
    <img class="blatt" src="bilder/blatt-${sprache}.webp" width="1080" height="${Math.round((1080 * blatt.hoehe[sprache]) / blatt.breite)}" alt="${t.taeglich.alt}" loading="lazy">
    <div>
      <h2>${t.taeglich.titel}</h2>
      <p class="vorspann">${t.taeglich.text}</p>
      <ul>${t.taeglich.scheine.map(([ziel, w, x]) => `
        <li><a href="./#/${ziel}"><b>${w}</b> ${x}</a></li>`).join('')}
      </ul>
      <a class="knopf" href="./#/zeitung">${t.taeglich.knopf}</a>
    </div>
  </section>
  <section class="ablauf">
    <h2>${t.ablaufTitel}</h2>
    <ol>${ablauf}
    </ol>
  </section>
  <section class="weisen">
    <div>
      <h2>${t.weisenTitel}</h2>
      <dl>${t.weisen.map(([w, x]) => `
        <div><dt>${w}</dt><dd>${x}</dd></div>`).join('')}
      </dl>
    </div>
    <div class="film">
      <video width="540" height="1066" poster="bilder/spiel-${sprache}.webp" autoplay muted loop playsinline preload="none" aria-label="${t.film}">
        <source src="bilder/spiel-${sprache}.mp4" type="video/mp4" media="(prefers-reduced-motion: no-preference)">
      </video>
      <button type="button" aria-label="${t.anhalten}" aria-pressed="false" onclick="const v = this.previousElementSibling, an = v.paused; an ? v.play() : v.pause(); this.ariaPressed = !an"></button>
    </div>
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
