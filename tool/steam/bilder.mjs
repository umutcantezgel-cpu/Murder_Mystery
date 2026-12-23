// Setzt alle Bilder der Steam-Seite zusammen: Capsules, Bibliothek und Seitenhintergrund.
// Vorher: flutter test tool/steam/tatortfotos.dart
// Aufruf: node tool/steam/bilder.mjs [name …]   Ergebnis: steam/bilder/
// Steam-Regel: Auf Capsules steht nur der Name des Spiels, auf dem Hero-Bild gar kein Text.
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import * as zeichen from '../store/zeichen.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const ziel = path.join(repo, 'steam/bilder');
const b64 = async (datei) => (await fs.readFile(path.join(repo, datei))).toString('base64');
const schrift = await b64('assets/fonts/PlayfairDisplay-Variabel.ttf');
const lupe = `data:image/svg+xml;base64,${Buffer.from(zeichen.motiv()).toString('base64')}`;
const { farben } = zeichen;

const fotos = {};
for (const datei of await fs.readdir(path.join(repo, 'build/steam'))) {
  if (datei.endsWith('.png')) fotos[datei.slice(0, -4)] = `data:image/png;base64,${await b64(`build/steam/${datei}`)}`;
}
/// Personen in der Reihenfolge, in der sie auf die Wand kommen: Farben und Akten gemischt.
const leute = [
  'ravensmoor_witwe', 'ravensmoor_butler', 'ravensmoor_aerztin', 'ravensmoor_neffe', 'blue_palm_viv', 'nachtexpress_conductor',
  'blue_palm_toby', 'nachtexpress_countess', 'ravensmoor_gaertner', 'blue_palm_marcy', 'nachtexpress_student', 'ravensmoor_zofe',
  'blue_palm_gus', 'nachtexpress_singer', 'ravensmoor_anwalt', 'blue_palm_dottie', 'nachtexpress_watchmaker', 'blue_palm_dale', 'nachtexpress_secretary', 'ravensmoor_koechin',
];
const orte = ['ravensmoor', 'nachtexpress', 'gewoelbe', 'blue_palm', 'schlosskeller'];

/// Der Schriftzug wie auf der Detektei: Playfair, gesperrt, Messing.
const schriftzug = (px) => `<div class="zug" style="font-size:${px}px;letter-spacing:${px * 0.13}px;margin-right:${-px * 0.13}px">MORDAKTE</div>`;

/// Pinnwand unter einer Lampe. [haengt] sind Abzüge [name, x, y, breite, grad] in Pixeln (Mitte),
/// [faeden] verbinden sie nach Nummer; eine Nummer -1 meint die Lupe.
function wand({ w, h, haengt, faeden = [], lupenOrt, licht, dunkel = '' }) {
  const ort = (i) => (i < 0 ? [lupenOrt.x, lupenOrt.y] : [haengt[i][1], haengt[i][2] - (haengt[i][5] ?? haengt[i][3]) * 0.46]);
  const abzug = ([name, x, y, b, grad]) => {
    const szene = orte.includes(name);
    const hoehe = szene ? b * 0.78 : b * 1.06;
    return `<div class="abzug${szene ? ' szene' : ''}" style="left:${x - b / 2}px;top:${y - hoehe / 2}px;width:${b}px;height:${hoehe}px;transform:rotate(${grad}deg);--p:${b * 0.045}px">
      <img src="${fotos[name]}"></div>`;
  };
  const nadel = ([, x, y, b, , hoehe]) => `<i class="nadel" style="left:${x}px;top:${y - (hoehe ?? b) * 0.46}px;width:${Math.max(8, b * 0.075)}px"></i>`;
  const linien = faeden.map(([a, b]) => {
    const [x1, y1] = ort(a);
    const [x2, y2] = ort(b);
    const haengen = Math.hypot(x2 - x1, y2 - y1) * 0.05;
    return `M${x1} ${y1} Q${(x1 + x2) / 2} ${(y1 + y2) / 2 + haengen} ${x2} ${y2}`;
  }).join(' ');
  const dick = Math.max(1.6, h * 0.0042);
  return `<div class="wand" style="width:${w}px;height:${h}px">
    <svg class="kork" width="${w}" height="${h}"><filter id="k" x="0" y="0" width="100%" height="100%">
      <feTurbulence type="fractalNoise" baseFrequency="0.55" numOctaves="3" seed="7"/><feColorMatrix values="0 0 0 0 0.09  0 0 0 0 0.05  0 0 0 0 0.03  1.5 1.1 0 0 -1.12"/></filter>
      <rect width="100%" height="100%" filter="url(#k)"/></svg>
    ${haengt.map(abzug).join('')}
    <svg class="faden" width="${w}" height="${h}"><path d="${linien}" fill="none" stroke="#000" stroke-opacity=".45" stroke-width="${dick}" transform="translate(${dick * 0.8} ${dick * 1.8})"/>
      <path d="${linien}" fill="none" stroke="#B3202E" stroke-width="${dick}" stroke-linecap="round"/></svg>
    ${haengt.map(nadel).join('')}
    <div class="ebene" style="background:radial-gradient(ellipse ${licht.rx}px ${licht.ry}px at ${licht.x}px ${licht.y}px, rgba(255,214,150,0) 0%, rgba(30,20,28,.36) 48%, rgba(13,12,17,.93) 100%)"></div>
    <div class="ebene" style="mix-blend-mode:soft-light;background:radial-gradient(ellipse ${licht.rx * 0.7}px ${licht.ry * 0.7}px at ${licht.x}px ${licht.y}px, rgba(255,205,125,.95), rgba(255,205,125,0) 75%)"></div>
    ${dunkel}
    ${lupenOrt ? `<img class="lupe" src="${lupe}" style="left:${lupenOrt.x - lupenOrt.g * 0.417}px;top:${lupenOrt.y - lupenOrt.g * 0.408}px;width:${lupenOrt.g}px">` : ''}
  </div>`;
}

const css = `@font-face{font-family:Playfair;src:url(data:font/ttf;base64,${schrift});font-weight:400 900}
  html,body{margin:0;overflow:hidden;background:transparent}
  .wand{position:relative;overflow:hidden;background:linear-gradient(160deg,#8a5f3c,#6d4629 55%,#5a3820)}
  .kork,.faden,.ebene,.titel{position:absolute;inset:0}
  .abzug{position:absolute;box-sizing:border-box;overflow:visible;filter:drop-shadow(0 6px 8px rgba(0,0,0,.55))}
  .abzug img{display:block;width:100%;height:100%;object-fit:contain}
  .abzug.szene{background:#efe7d6;padding:var(--p) var(--p) calc(var(--p)*2.2);box-shadow:inset 0 0 calc(var(--p)*2) rgba(120,90,50,.35)}
  .abzug.szene img{object-fit:cover}
  .nadel{position:absolute;aspect-ratio:1;border-radius:50%;transform:translate(-50%,-50%);background:radial-gradient(circle at 34% 30%,#ff9a92,#c22433 45%,#6d0f19);box-shadow:2px 5px 5px rgba(0,0,0,.55)}
  .lupe{position:absolute;filter:drop-shadow(0 14px 18px rgba(0,0,0,.6))}
  .titel{display:flex;flex-direction:column;align-items:center;justify-content:center}
  .zug{font-family:Playfair;font-weight:800;line-height:1.1;white-space:nowrap;background:linear-gradient(180deg,#FBE7B4,${farben.messingHell} 35%,${farben.messingMitte} 78%,#A87A28);-webkit-background-clip:text;color:transparent;filter:drop-shadow(0 .05em .03em rgba(0,0,0,.85)) drop-shadow(0 0 .35em rgba(0,0,0,.75))}`;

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

/// Reihen von Abzügen über eine Fläche, leicht verrückt, damit nichts nach Raster aussieht.
function reihen(w, h, { spalten, zeilen, b, namen, vonX = 0, vonY = 0 }) {
  const liste = [];
  let nr = 0;
  for (let z = 0; z < zeilen; z++) {
    for (let s = 0; s < spalten; s++) {
      const zufall = (k) => ((Math.sin((nr + 1) * 12.9898 * k) * 43758.5453) % 1 + 1) % 1 - 0.5;
      const x = vonX + ((s + 0.5 + (z % 2 ? 0.28 : -0.1)) * w) / spalten + zufall(1) * b * 0.16;
      const y = vonY + ((z + 0.5) * h) / zeilen + zufall(2) * b * 0.14;
      const name = namen[nr % namen.length];
      const breite = orte.includes(name) ? b * 1.32 : b;
      liste.push([name, x, y, breite, zufall(3) * 13, orte.includes(name) ? breite * 0.78 : undefined]);
      nr++;
    }
  }
  return liste;
}
const gemischt = leute.flatMap((l, i) => (i % 4 === 2 ? [l, orte[((i - 2) / 4) % 5]] : [l]));
const boden = (von, bis, staerke = 0.95) => `<div class="ebene" style="background:linear-gradient(180deg,rgba(13,12,17,0) ${von}%,rgba(13,12,17,${staerke}) ${bis}%)"></div>`;

// Header (Kopf der Shopseite) 920 × 430
{
  const w = 920, h = 430;
  const haengt = reihen(w, h, { spalten: 6, zeilen: 2, b: 168, namen: gemischt, vonY: -34 });
  const html = wand({ w, h, haengt, faeden: [[0, -1], [-1, 3], [3, 5], [-1, 8], [8, 10]], lupenOrt: { x: 452, y: 150, g: 330 }, licht: { x: 455, y: 150, rx: 560, ry: 340 }, dunkel: boden(42, 82) });
  await foto('header_920x430', w, h, `${html}<div class="titel" style="top:248px">${schriftzug(112)}</div>`);
}
// Kleine Capsule 462 × 174: nur Lupe und Name, sonst liest es in Listen niemand.
{
  const w = 462, h = 174;
  const haengt = reihen(w, h, { spalten: 5, zeilen: 1, b: 128, namen: ['ravensmoor_butler', 'ravensmoor_witwe', 'ravensmoor_neffe', 'blue_palm_viv', 'nachtexpress_conductor'], vonY: -30 });
  const html = wand({ w, h, haengt, faeden: [], licht: { x: 230, y: 40, rx: 330, ry: 150 }, dunkel: boden(28, 72, 0.97) });
  await foto('small_capsule_462x174', w, h, `${html}<div class="titel" style="top:76px">${schriftzug(65)}</div>`);
}
// Haupt-Capsule 1232 × 706
{
  const w = 1232, h = 706;
  const haengt = reihen(w, h, { spalten: 6, zeilen: 3, b: 218, namen: gemischt, vonY: -56 });
  const html = wand({ w, h, haengt, faeden: [[1, -1], [-1, 4], [4, 11], [-1, 6], [-1, 9]], lupenOrt: { x: 606, y: 262, g: 560 }, licht: { x: 606, y: 262, rx: 760, ry: 560 }, dunkel: boden(48, 84) });
  await foto('main_capsule_1232x706', w, h, `${html}<div class="titel" style="top:470px">${schriftzug(150)}</div>`);
}
// Hochformat 748 × 896 und Bibliothek 600 × 900
for (const [name, w, h, px] of [['vertical_capsule_748x896', 748, 896, 91], ['library_capsule_600x900', 600, 900, 73]]) {
  const haengt = reihen(w, h, { spalten: 4, zeilen: 4, b: w * 0.285, namen: gemischt, vonY: -h * 0.04, vonX: -w * 0.02 });
  const html = wand({ w, h, haengt, faeden: [[0, -1], [-1, 3], [3, 7], [-1, 9], [-1, 11]], lupenOrt: { x: w * 0.485, y: h * 0.41, g: w * 0.86 }, licht: { x: w * 0.48, y: h * 0.4, rx: w * 0.86, ry: h * 0.6 }, dunkel: boden(56, 86) });
  await foto(name, w, h, `${html}<div class="titel" style="top:${h * 0.72}px">${schriftzug(px)}</div>`);
}
// Hero der Bibliothek 3840 × 1240 (ohne Text; Wichtiges in der Mitte)
{
  const w = 1920, h = 620;
  const haengt = reihen(w, h, { spalten: 10, zeilen: 3, b: 200, namen: gemischt, vonY: -10 });
  const html = wand({ w, h, haengt, faeden: [[2, -1], [-1, 7], [7, 18], [2, 11], [-1, 13], [-1, 26], [18, 26]], lupenOrt: { x: 940, y: 296, g: 520 }, licht: { x: 940, y: 296, rx: 1060, ry: 520 }, dunkel: '' });
  await foto('library_hero_3840x1240', 2 * w, 2 * h, html, { dichte: 2 });
}
await foto('library_header_920x430', 920, 430, (() => {
  const haengt = reihen(920, 430, { spalten: 6, zeilen: 2, b: 168, namen: gemischt, vonY: -34 });
  return `${wand({ w: 920, h: 430, haengt, faeden: [[0, -1], [-1, 3], [3, 5], [-1, 8], [8, 10]], lupenOrt: { x: 452, y: 150, g: 330 }, licht: { x: 455, y: 150, rx: 560, ry: 340 }, dunkel: boden(42, 82) })}<div class="titel" style="top:248px">${schriftzug(112)}</div>`;
})());
// Schriftzug für die Bibliothek, durchsichtig, 1280 × 720
await foto('library_logo_1280x720', 1280, 720, `<div style="position:relative;width:1280px;height:720px"><img class="lupe" src="${lupe}" style="width:560px;left:368px;top:-38px"><div class="titel" style="top:430px">${schriftzug(164)}</div></div>`, { durchsichtig: true });
// Hintergrund der Shopseite 1438 × 810: ruhig, damit der Text darauf lesbar bleibt
{
  const w = 1438, h = 810;
  const haengt = reihen(w, h, { spalten: 7, zeilen: 4, b: 205, namen: gemischt });
  await foto('seitenhintergrund_1438x810', w, h, wand({ w, h, haengt, faeden: [], licht: { x: 719, y: -80, rx: 1000, ry: 900 }, dunkel: `<div class="ebene" style="background:rgba(20,17,26,.72)"></div>` }), { jpg: true });
}
// Ankündigungen und Events: Titelbild 800 × 450 (Steam setzt den Namen selbst daneben) und Kopf 1920 × 622
{
  const w = 800, h = 450;
  const haengt = reihen(w, h, { spalten: 5, zeilen: 2, b: 178, namen: gemischt, vonY: 6 });
  await foto('ereignis_titelbild_800x450', w, h, wand({ w, h, haengt, faeden: [[0, -1], [-1, 3], [-1, 6], [6, 8]], lupenOrt: { x: 400, y: 214, g: 400 }, licht: { x: 400, y: 214, rx: 560, ry: 370 } }));
}
{
  const w = 1920, h = 622;
  const haengt = reihen(w, h, { spalten: 10, zeilen: 3, b: 200, namen: gemischt, vonY: -10 });
  const html = wand({ w, h, haengt, faeden: [[2, -1], [-1, 7], [7, 18], [-1, 13], [-1, 26]], lupenOrt: { x: 940, y: 210, g: 430 }, licht: { x: 940, y: 220, rx: 1060, ry: 480 }, dunkel: boden(48, 88) });
  await foto('ereignis_kopf_1920x622', w, h, `${html}<div class="titel" style="top:388px">${schriftzug(140)}</div>`);
}
await browser.close();
