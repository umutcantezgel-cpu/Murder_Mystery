// Gemeinsamer Satz für Store-Bilder, Funktionsgrafik, Icons und Film: Schriften, Farben und die
// Bausteine des Filmplakats (Versalien, schräger Balken in der Signalfarbe, Raum der Akte dahinter).
import fs from 'node:fs/promises';
import path from 'node:path';

const repo = path.resolve(import.meta.dirname, '../..');

/// Farben der Akten aus `lib/stil/thema.dart` (AkteStil): Nacht, Hintergrund, Akzent, Signal und die Schrift darauf.
export const farben = {
  haelfte: { nacht: '#0C0C0F', grund: '#2B2C31', akzent: '#E6D6BC', signal: '#C8142D', auf: '#FFFFFF' },
  schlosskeller: { nacht: '#180B07', grund: '#3A1D12', akzent: '#FFA04A', signal: '#D94A12', auf: '#FFFFFF' },
  gewoelbe: { nacht: '#061416', grund: '#0E2C30', akzent: '#74DAD5', signal: '#0D857F', auf: '#FFFFFF' },
  ravensmoor: { nacht: '#17060D', grund: '#3A0E1C', akzent: '#F3B66E', signal: '#C01A3C', auf: '#FFFFFF' },
  nachtexpress: { nacht: '#080E1F', grund: '#0F1E46', akzent: '#FFC765', signal: '#DD3A2B', auf: '#FFFFFF' },
  blue_palm: { nacht: '#150624', grund: '#3F1157', akzent: '#4FE3DB', signal: '#E3247F', auf: '#FFFFFF' },
  sendeschluss: { nacht: '#0A1117', grund: '#21333F', akzent: '#A5D3E9', signal: '#F3BE1A', auf: '#1B1204' },
  abendfrieden: { nacht: '#07150C', grund: '#123A22', akzent: '#BCDD79', signal: '#F59B23', auf: '#1B1204' },
  altstadt: { nacht: '#0B1A22', grund: '#1C4356', akzent: '#F2C14E', signal: '#C64A2B', auf: '#FFFFFF' },
  buero: { nacht: '#0C130F', grund: '#2C5A4B', akzent: '#F0B45A', signal: '#D24A2C', auf: '#FFFFFF' },
  puppenhaus: { nacht: '#140A12', grund: '#43213A', akzent: '#F5B95C', signal: '#D8472F', auf: '#FFFFFF' },
  gesucht: { nacht: '#190D05', grund: '#8E4C17', akzent: '#FFCF66', signal: '#1C7A68', auf: '#FFFFFF' },
  stammrunde: { nacht: '#07191C', grund: '#1F5A5E', akzent: '#F4C35A', signal: '#C43C28', auf: '#FFFFFF' },
  siegel: { nacht: '#1A0F06', grund: '#4A2B12', akzent: '#F2C47E', signal: '#127E77', auf: '#FFFFFF' },
  zartbitter: { nacht: '#150A06', grund: '#3B2016', akzent: '#A6DEC2', signal: '#BF3565', auf: '#FFFFFF' },
  maskenball: { nacht: '#0B0A22', grund: '#332C7C', akzent: '#F7CE68', signal: '#C23B5E', auf: '#FFFFFF' },
};
export const papier = '#F5EFE3';

const typen = { '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.svg': 'image/svg+xml', '.ttf': 'font/ttf' };
/// Eine Datei des Repos (oder ein ganzer Pfad) als data-URL.
export const bild = async (datei) => `data:${typen[path.extname(datei)]};base64,${(await fs.readFile(path.resolve(repo, datei))).toString('base64')}`;

export async function schriften() {
  const schnitt = async (name, datei, gewicht = 400) => `@font-face { font-family: ${name}; src: url(${await bild(`assets/fonts/${datei}`)}); font-weight: ${gewicht}; }\n`;
  return (await schnitt('Plakat', 'Plakat.ttf', '100 900')) + (await schnitt('AlegreyaSans', 'AlegreyaSans-Medium.ttf', 500)) + (await schnitt('AlegreyaSans', 'AlegreyaSans-Bold.ttf', 700));
}

const worte = {
  de: ['', 'Eine', 'Zwei', 'Drei', 'Vier', 'Fünf', 'Sechs', 'Sieben', 'Acht', 'Neun', 'Zehn', 'Elf', 'Zwölf'],
  en: ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve'],
};
export const zahlwort = (zahl, sprache) => worte[sprache][zahl] ?? String(zahl);

/// Hochkant: Überschrift oben links, darunter das Gerät, das unten aus dem Bild läuft. Maße in --e (1 % der engen Kante).
export const plakat = `
  * { box-sizing: border-box; margin: 0; }
  html, body { overflow: hidden; background: #000; }
  #blatt { position: relative; width: var(--b); height: var(--h); overflow: hidden; background: var(--nacht); }
  #raum { position: absolute; left: 50%; top: 0; height: 62%; min-width: 100%; transform: translateX(-50%); object-fit: cover; filter: saturate(1.15) brightness(1.15); }
  #licht { position: absolute; inset: 0; background:
    linear-gradient(180deg, color-mix(in srgb, var(--nacht) 72%, transparent) 0%, color-mix(in srgb, var(--grund) 45%, transparent) 26%, color-mix(in srgb, var(--nacht) 80%, transparent) 46%, var(--nacht) 62%); }
  #text { position: absolute; left: 0; right: 0; top: 0; height: calc(var(--h) * var(--kopf)); padding: calc(var(--e) * 1.5) calc(var(--e) * 6) 0; display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; }
  h1 { font: 850 var(--titel) Plakat; line-height: 1; text-transform: uppercase; letter-spacing: .005em; color: ${papier}; display: flex; flex-direction: column; align-items: center; white-space: nowrap; }
  h1 span { text-shadow: 0 .04em .28em var(--nacht); }
  h1 b { font-weight: inherit; margin-top: .1em; padding: .07em .3em .05em; background: var(--signal); color: var(--auf); clip-path: polygon(.18em 0, 100% 0, calc(100% - .18em) 100%, 0 100%); }
  p { font: 500 calc(var(--e) * 3.9) AlegreyaSans; color: ${papier}; margin-top: calc(var(--e) * 1.7); text-shadow: 0 0 .5em var(--nacht), 0 0 .2em var(--nacht); }
  #geraet { position: absolute; left: 50%; transform: translateX(-50%); top: calc(var(--h) * var(--kopf) + var(--e) * 1.2); width: var(--g);
    border-radius: calc(var(--e) * 6.4); padding: calc(var(--e) * 1.15); background: #08080A;
    box-shadow: 0 0 0 calc(var(--e) * .2) color-mix(in srgb, var(--akzent) 55%, #1a1a1e), 0 calc(var(--e) * 2) calc(var(--e) * 9) calc(var(--e) * 1) rgba(0,0,0,.75); }
  #geraet img { display: block; width: 100%; border-radius: calc(var(--e) * 5.3); }`;

/// Läuft in der Seite: setzt Texte, Farben und Bilder und macht den Titel so groß, wie er passt.
export async function stelleAuf({ breite, hoehe, kopf, farben, titel: [titel, zeile], raum, schirm }) {
  const s = document.documentElement.style;
  // Schrift und Rahmen wachsen mit der Kante, die enger ist.
  const e = Math.min(breite, hoehe * 0.6) / 100;
  for (const [name, wert] of Object.entries({ b: `${breite}px`, h: `${hoehe}px`, kopf, e: `${e}px`, nacht: farben.nacht, grund: farben.grund, akzent: farben.akzent, signal: farben.signal, auf: farben.auf })) s.setProperty(`--${name}`, wert);
  const [oben, unten] = titel.split('|');
  document.querySelector('h1 span').textContent = oben;
  document.querySelector('h1 b').textContent = unten;
  document.querySelector('p').textContent = zeile;
  for (const [wahl, quelle] of [['#raum', raum], ['#geraet img', schirm]]) {
    const img = document.querySelector(wahl);
    if (img.src !== quelle) {
      img.src = quelle;
      await img.decode();
    }
  }
  await document.fonts.ready;
  const h1 = document.querySelector('h1');
  const probe = e * 10;
  s.setProperty('--titel', `${probe}px`);
  const platz = hoehe * kopf - e * 11;
  s.setProperty('--titel', `${probe * Math.min((breite - e * 14) / h1.offsetWidth, platz / h1.offsetHeight)}px`);
  // Das Gerät so breit wie möglich, aber höchstens sein unterer Rand läuft aus dem Bild.
  const img = document.querySelector('#geraet img');
  const frei = hoehe * (1 - kopf) - e * 1.2;
  s.setProperty('--g', `${Math.min(breite - e * 9, ((frei + e * 3) * img.naturalWidth) / img.naturalHeight)}px`);
}

/// Querformat mit Schriftzug links und Leuten rechts (Funktionsgrafik, Vorschaubild).
export async function breitbild(browser, { breite, hoehe, zeile, ziel, akte = 'ravensmoor', leute = ['ravensmoor'], typ = 'png' }) {
  const f = farben[akte];
  const seite = await browser.newPage({ viewport: { width: breite, height: hoehe } });
  const p = hoehe / 100;
  const figuren = (await Promise.all(leute.map(async (l, i) => `<img src="${await bild(`assets/plakate/${l}.webp`)}" style="position: absolute; height: ${(i ? 74 : 98) * p}px; bottom: 0; right: ${(i ? 62 : -14) * p}px; ${i ? 'filter: brightness(.55) saturate(.8);' : ''}">`))).reverse().join('');
  await seite.setContent(`<style>${await schriften()} body { margin: 0; }</style>
    <div style="position: relative; width: ${breite}px; height: ${hoehe}px; overflow: hidden; background: ${f.nacht}">
      <img src="${await bild(`assets/kulissen/${akte}_2.webp`)}" style="position: absolute; right: 0; top: -14%; width: 100%; filter: brightness(1.25) saturate(1.15)">
      <div style="position: absolute; inset: 0; background: linear-gradient(90deg, ${f.nacht} 18%, color-mix(in srgb, ${f.nacht} 78%, transparent) 46%, transparent 74%), linear-gradient(0deg, ${f.nacht} 0%, transparent 34%)"></div>
      ${figuren}
      <div style="position: absolute; inset: 0; background: linear-gradient(0deg, ${f.nacht} 0%, transparent 22%), linear-gradient(90deg, ${f.nacht} 26%, transparent 52%)"></div>
      <div style="position: absolute; left: ${9 * p}px; top: 50%; transform: translateY(-52%)">
        <div style="width: ${13 * p}px; height: ${1.9 * p}px; background: ${f.signal}; clip-path: polygon(14% 0, 100% 0, 86% 100%, 0 100%); margin-bottom: ${3.4 * p}px"></div>
        <div style="font: 850 ${24 * p}px Plakat; line-height: .95; color: ${papier}; letter-spacing: .01em">MORDAKTE</div>
        ${zeile ? `<div style="font: 700 ${6.6 * p}px AlegreyaSans; color: ${papier}; margin-top: ${3.2 * p}px">${zeile}</div>` : ''}
      </div>
    </div>`);
  await seite.evaluate(async () => {
    await document.fonts.ready;
    await Promise.all([...document.images].map((i) => i.decode()));
  });
  await fs.mkdir(path.dirname(ziel), { recursive: true });
  await seite.screenshot({ path: ziel, ...(typ === 'jpeg' ? { type: 'jpeg', quality: 88 } : {}) });
  await seite.close();
}
