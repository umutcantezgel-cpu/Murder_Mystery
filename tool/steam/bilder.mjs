// Setzt alle Bilder der Steam-Seite zusammen: Capsules, Bibliothek und Seitenhintergrund.
// Vorher: flutter test tool/steam/figuren.dart
// Aufruf: node tool/steam/bilder.mjs [name …]   Ergebnis: steam/bilder/
// Steam-Regel: Auf Capsules steht nur der Name des Spiels, auf dem Hero-Bild gar kein Text.
//
// Das Motiv: je Akte ein schräger Filmstreifen mit ihrer Farbe, ihrem Raum und einem Gesicht.
// In der Mitte liegt Brandts halber Schattenriss, ein roter Faden läuft durch alle Fälle.
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const ziel = path.join(repo, 'steam/bilder');
const daten = async (datei, art) => `data:${art};base64,${(await fs.readFile(path.join(repo, datei))).toString('base64')}`;
const schrift = await daten('assets/fonts/Plakat.ttf', 'font/ttf');

/// Farben aus `AkteStil` (lib/stil/thema.dart): Grund, Nacht, Licht.
const akten = {
  schlosskeller: ['#5A2A17', '#180B07', '#F0702A'],
  gewoelbe: ['#12474B', '#061416', '#1FA9A1'],
  ravensmoor: ['#5C142B', '#17060D', '#D8264C'],
  nachtexpress: ['#1A3278', '#080E1F', '#4E7BF0'],
  blue_palm: ['#651A8C', '#150624', '#EE3A93'],
  sendeschluss: ['#35566B', '#0A1117', '#8CCBEA'],
  abendfrieden: ['#1D5A36', '#07150C', '#8FCB4E'],
  siegel: ['#7A4719', '#1A0F06', '#F5A63C'],
};
const figur = {};
const raum = {};
for (const id of [...Object.keys(akten), 'haelfte']) {
  figur[id] = await daten(`build/steam/${id}.png`, 'image/png');
  raum[id] = await daten(`assets/kulissen/${id}_1.webp`, 'image/webp');
}

/// MORDAKTE wie im Spiel: weiße Plakatschrift, davor der rote Schrägstrich.
const schriftzug = (px) => `<div class="zug" style="font-size:${px}px"><i></i>MORDAKTE</div>`;

/// Der rote Faden durch [nadeln] (von links nach rechts) und aus dem Bild hinaus.
function fadenBild(w, h, nadeln) {
  if (!nadeln.length) return '';
  const punkte = [[-60, nadeln[0][1] - h * 0.03], ...nadeln, [w + 60, nadeln.at(-1)[1] - h * 0.05]];
  let d = `M${punkte[0]}`;
  for (let i = 1; i < punkte.length; i++) {
    const [[x1, y1], [x2, y2]] = [punkte[i - 1], punkte[i]];
    d += ` Q${(x1 + x2) / 2} ${(y1 + y2) / 2 + Math.hypot(x2 - x1, y2 - y1) * 0.09} ${x2} ${y2}`;
  }
  const dick = Math.max(1.8, h * 0.0062);
  return `<svg class="ebene" width="${w}" height="${h}"><path d="${d}" fill="none" stroke="#000" stroke-opacity=".5" stroke-width="${dick}" transform="translate(${dick * 0.5} ${dick * 1.6})"/>
    <path d="${d}" fill="none" stroke="#E0142F" stroke-width="${dick}" stroke-linecap="round"/>
    ${nadeln.map(([a, b]) => `<circle cx="${a + dick * 0.4}" cy="${b + dick * 1.2}" r="${dick * 2.1}" fill="#000" fill-opacity=".5"/><circle cx="${a}" cy="${b}" r="${dick * 2}" fill="#E0142F"/><circle cx="${a - dick * 0.6}" cy="${b - dick * 0.6}" r="${dick * 0.6}" fill="#fff" fill-opacity=".85"/>`).join('')}</svg>`;
}

/// Schräge Streifen über die ganze Fläche: je Akte in [reihe] ein gleich breiter, dazu `haelfte`
/// mit dem Schattenriss, so breit, dass Blatt und Umriss hineinpassen. [kopf] ist die Höhe der
/// Büsten, [oben] ihr Abstand vom Rand, [blatt] die Höhe des Blatts, [neigung] der Versatz der
/// Kanten von oben nach unten.
function streifen({ w, h, reihe, neigung = h * 0.16, kopf, oben = 0, blatt = 0, blattOben = 0, faden = true, dazu = '' }) {
  const spalt = Math.max(3, h * 0.009);
  const bb = (blatt * 1500) / 1600;
  const auge = oben + kopf * 0.4;
  // Die Streifen sind auf Höhe der Augen gleichmäßig verteilt.
  const schub = neigung * (1 - auge / h);
  const breite = (w - bb * 0.8) / reihe.filter((id) => id !== 'haelfte').length;
  let x = 0;
  const teile = [];
  const nadeln = [];
  let oberhalb = '';
  reihe.forEach((id, nr) => {
    const b = id === 'haelfte' ? bb * 0.8 : breite;
    const l = nr === 0 ? -2 * neigung : x - schub + spalt / 2;
    const r = nr === reihe.length - 1 ? w + neigung : x + b - schub - spalt / 2;
    const form = `polygon(${l + neigung}px 0, ${r + neigung}px 0, ${r}px ${h}px, ${l}px ${h}px)`;
    const mx = x + b / 2;
    if (id === 'haelfte') {
      teile.push(`<div class="streifen" style="clip-path:${form};background:#0C0C0F"><img class="raum" src="${raum.haelfte}" style="opacity:.6"></div>`);
      oberhalb = `<img class="blatt" src="${figur.haelfte}" style="left:${x - bb * 0.045}px;top:${blattOben}px;width:${bb}px">`;
      nadeln.push([x - bb * 0.045 + bb * 0.408, blattOben + blatt * 0.5]);
    } else {
      const [grund, nacht, licht] = akten[id];
      nadeln.push([mx, oben + kopf * 0.76 + Math.sin(mx * 0.021) * h * 0.022]);
      teile.push(`<div class="streifen" style="clip-path:${form};background:${nacht}">
        <img class="raum" src="${raum[id]}">
        <div class="ebene" style="background:linear-gradient(180deg,${grund}D9,${grund}66 45%,${nacht})"></div>
        <div class="ebene" style="background:radial-gradient(ellipse ${kopf * 0.62}px ${kopf * 0.6}px at ${mx}px ${auge}px,${licht}CC,${licht}00)"></div>
        <img class="kopf" src="${figur[id]}" style="left:${mx - kopf / 2}px;top:${oben}px;width:${kopf}px;filter:drop-shadow(0 0 ${kopf * 0.03}px ${nacht})"></div>`);
    }
    x += b;
  });
  return `<div class="wand" style="width:${w}px;height:${h}px">${teile.join('')}${oberhalb}${faden ? fadenBild(w, h, nadeln) : ''}${dazu}</div>`;
}

/// Hochformat wie ein Filmplakat: hinten groß der Schattenriss, davor die Leute im Licht ihrer
/// Akte. [leute] sind [akte, x der Mitte, oben, Höhe], die hinteren zuerst.
function plakat({ w, h, blatt, blattOben, leute, dazu = '' }) {
  const bb = (blatt * 1500) / 1600;
  const links = w * 0.5 - bb * 0.44;
  return `<div class="wand" style="width:${w}px;height:${h}px">
    <img class="raum" src="${raum.haelfte}" style="opacity:.75;height:72%">
    ${leute.map(([id, x, y, g]) => `<div class="ebene" style="background:radial-gradient(ellipse ${g * 0.75}px ${g * 0.8}px at ${x}px ${y + g * 0.45}px,${akten[id][2]}88,${akten[id][2]}00)"></div>`).join('')}
    <img class="blatt" src="${figur.haelfte}" style="left:${links}px;top:${blattOben}px;width:${bb}px">
    ${fadenBild(w, h, [[links + bb * 0.408, blattOben + blatt * 0.5]])}
    ${leute.map(([id, x, y, g, dunkel]) => `<img class="kopf" src="${figur[id]}" style="left:${x - g / 2}px;top:${y}px;width:${g}px;filter:${dunkel ? 'brightness(.72) ' : ''}drop-shadow(0 0 ${g * 0.05}px rgba(0,0,0,.85))">`).join('')}
    ${dazu}</div>`;
}

const css = `@font-face{font-family:Plakat;src:url(${schrift});font-weight:100 900}
  html,body{margin:0;overflow:hidden;background:transparent}
  .wand{position:relative;overflow:hidden;background:#08080A}
  .ebene,.streifen,.titel{position:absolute;inset:0}
  .raum{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:.55}
  .kopf,.blatt{position:absolute;display:block}
  .kopf{-webkit-mask-image:linear-gradient(#000 74%,transparent 99%)}
  .blatt{filter:drop-shadow(0 8px 16px rgba(0,0,0,.6))}
  .titel{display:flex;align-items:center;justify-content:center}
  .zug{display:flex;align-items:center;font-family:Plakat;font-weight:800;line-height:1;letter-spacing:.012em;color:#fff;white-space:nowrap;text-shadow:0 .03em .12em rgba(0,0,0,.75)}
  .zug i{display:block;width:.17em;height:.74em;margin-right:.17em;background:#E0142F;transform:skewX(-14deg);box-shadow:0 .03em .12em rgba(0,0,0,.5)}`;

const browser = await starteBrowser();
const nur = process.argv.slice(2);
async function foto(name, w, h, html, { durchsichtig = false, dichte = 1, jpg = false } = {}) {
  if (nur.length && !nur.some((n) => name.includes(n))) return;
  const seite = await browser.newPage({ viewport: { width: Math.round(w / dichte), height: Math.round(h / dichte) }, deviceScaleFactor: dichte });
  await seite.setContent(`<style>${css}</style>${html}`);
  await seite.evaluate(async () => {
    await document.fonts.ready;
    await Promise.all([...document.images].map((i) => i.decode()));
  });
  await fs.mkdir(ziel, { recursive: true });
  await seite.screenshot({ path: path.join(ziel, `${name}.${jpg ? 'jpg' : 'png'}`), omitBackground: durchsichtig, ...(jpg ? { type: 'jpeg', quality: 92 } : {}) });
  await seite.close();
  console.log(name, `${w} × ${h}`);
}
/// Schwarzer Boden, auf dem der Name steht.
const boden = (von, bis, staerke = 0.96) => `<div class="ebene" style="background:linear-gradient(180deg,rgba(8,8,10,0) ${von}%,rgba(8,8,10,${staerke}) ${bis}%)"></div>`;
const mitName = (html, px, oben) => `<div style="position:relative">${html}<div class="titel" style="top:${oben}px;bottom:auto;height:${px}px">${schriftzug(px)}</div></div>`;

const alle = ['schlosskeller', 'ravensmoor', 'nachtexpress', 'haelfte', 'blue_palm', 'abendfrieden', 'siegel'];
const breit = ['gewoelbe', 'schlosskeller', 'ravensmoor', 'nachtexpress', 'haelfte', 'blue_palm', 'abendfrieden', 'sendeschluss', 'siegel'];
// Kopf der Shopseite und der Bibliothek, 920 × 430
{
  const bild = streifen({ w: 920, h: 430, reihe: alle, kopf: 272, oben: 24, blatt: 318, blattOben: 6, dazu: boden(50, 80) });
  for (const name of ['header_920x430', 'library_header_920x430']) await foto(name, 920, 430, mitName(bild, 132, 288));
}
// Kleine Capsule 462 × 174: wenige Streifen und ein großer Name, sonst liest es in Listen niemand.
await foto('small_capsule_462x174', 462, 174, mitName(streifen({ w: 462, h: 174, reihe: ['ravensmoor', 'nachtexpress', 'blue_palm', 'siegel'], kopf: 158, oben: -14, faden: false, dazu: boden(24, 62) }), 92, 80));
// Haupt-Capsule 1232 × 706
await foto('main_capsule_1232x706', 1232, 706, mitName(streifen({ w: 1232, h: 706, reihe: alle, kopf: 392, oben: 76, blatt: 500, blattOben: 18, dazu: boden(52, 80) }), 188, 492));
// Hochformat 748 × 896 und Bibliothek 600 × 900
for (const [name, w, h, px] of [['vertical_capsule_748x896', 748, 896, 146], ['library_capsule_600x900', 600, 900, 117]]) {
  const g = w * 0.46;
  const unten = h * 0.45;
  const leute = [['gewoelbe', w * 0.1, unten - g * 0.12, g * 0.92, true], ['siegel', w * 0.9, unten - g * 0.12, g * 0.92, true], ['ravensmoor', w * 0.3, unten, g], ['blue_palm', w * 0.71, unten, g], ['nachtexpress', w * 0.5, unten + g * 0.14, g * 1.05]];
  await foto(name, w, h, mitName(plakat({ w, h, blatt: h * 0.62, blattOben: h * 0.015, leute, dazu: boden(66, 84) }), px, h * 0.815));
}
// Hero der Bibliothek 3840 × 1240 (ohne Text; Wichtiges in der Mitte)
await foto('library_hero_3840x1240', 3840, 1240, streifen({ w: 1920, h: 620, reihe: breit, kopf: 500, oben: 96, blatt: 590, blattOben: 16, dazu: boden(74, 108, 0.8) }), { dichte: 2 });
// Schriftzug für die Bibliothek, durchsichtig, 1280 × 720
await foto('library_logo_1280x720', 1280, 720, `<div style="position:relative;width:1280px;height:720px"><div class="titel">${schriftzug(270)}</div></div>`, { durchsichtig: true });
// Hintergrund der Shopseite 1438 × 810: ruhig, damit der Text darauf lesbar bleibt
await foto('seitenhintergrund_1438x810', 1438, 810, streifen({ w: 1438, h: 810, reihe: breit, kopf: 400, oben: 60, blatt: 460, blattOben: 20, faden: false, dazu: `<div class="ebene" style="background:rgba(8,8,10,.74)"></div>${boden(20, 78)}` }), { jpg: true });
// Ankündigungen und Events: Titelbild 800 × 450 (Steam setzt den Namen selbst daneben) und Kopf 1920 × 622
await foto('ereignis_titelbild_800x450', 800, 450, streifen({ w: 800, h: 450, reihe: ['ravensmoor', 'nachtexpress', 'haelfte', 'blue_palm', 'siegel'], kopf: 350, oben: 84, blatt: 420, blattOben: 14, dazu: boden(74, 110, 0.8) }));
await foto('ereignis_kopf_1920x622', 1920, 622, mitName(streifen({ w: 1920, h: 622, reihe: breit, kopf: 420, oben: 24, blatt: 470, blattOben: 8, dazu: boden(50, 82) }), 170, 430));
await browser.close();
