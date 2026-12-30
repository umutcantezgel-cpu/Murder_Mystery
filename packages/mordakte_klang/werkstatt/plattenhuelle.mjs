// Zeichnet die Hüllen der vier Soundtrack-Teile im Stil des Spiels (Nachtkino).
// Aufruf (Repo-Wurzel): node packages/mordakte_klang/werkstatt/plattenhuelle.mjs <ordner> [kante]
// Ergebnis: titelbild_1.jpg bis titelbild_4.jpg. Teil 1 ist eine Platte, die fünf nach zwölf zeigt, Teil 2 eine
// zerrissene, die ein roter Faden zusammenhält, Teil 3 eine mit zwölf Karten statt der Stunden, Teil 4 eine, die
// als Mond über den Dächern steht.
import fs from 'node:fs/promises';
import path from 'node:path';
import { createRequire } from 'node:module';

const { chromium } = createRequire(import.meta.url)('playwright');
const [ordner, kante = '3000'] = process.argv.slice(2);
const schrift = `data:font/ttf;base64,${(await fs.readFile('assets/fonts/Plakat.ttf')).toString('base64')}`;
const TAU = Math.PI * 2;
const auf = (r, w, x = 500, y = 590) => [x + r * Math.sin(w), y - r * Math.cos(w)];

/// Farben der zehn Akten aus `AkteStil` (lib/stil/thema.dart).
const akten = ['#F0702A', '#1FA9A1', '#D8264C', '#4E7BF0', '#EE3A93', '#8CCBEA', '#8FCB4E', '#F5A63C', '#A6DEC2', '#F7CE68'];
/// Zwölf Monate, vom Jänner an.
const monate = ['#8FB8D9', '#E2C35A', '#8FC3C9', '#6FA3B8', '#8FBF5A', '#D8B25E', '#3FA7D6', '#F0B27A', '#5FA08C', '#C98A5B', '#E0A24A', '#D8264C'];

const platte = (farbe, r = 330) => `
  <circle r="${r}" fill="#0B0A0C"/>
  ${Array.from({ length: 26 }, (_, i) => `<circle r="${r * (0.42 + i * 0.0215)}" fill="none" stroke="#fff" stroke-opacity="${i % 6 === 0 ? 0.16 : 0.055}" stroke-width="1.1"/>`).join('')}
  <g opacity=".5">${[0.55, 0.55 + Math.PI].map((w) => { const [a, b] = [auf(r * 0.985, w - 0.24, 0, 0), auf(r * 0.985, w + 0.24, 0, 0)]; return `<path d="M0 0L${a}A${r} ${r} 0 0 1 ${b}Z" fill="url(#glanz)"/>`; }).join('')}</g>
  <circle r="${r * 0.36}" fill="${farbe}"/><circle r="${r * 0.33}" fill="none" stroke="#000" stroke-opacity=".28" stroke-width="2"/>
  <circle r="${r * 0.035}" fill="#0B0A0C"/>`;

const teile = {
  1: {
    grund: ['#5A2A17', '#120807'], unter: 'Musik zum Spiel',
    bild: () => `
      <g mask="url(#auf)">${akten.map((f, i) => `<polygon points="${-104 + i * 110},1000 ${56 + i * 110},330 ${157 + i * 110},330 ${-3 + i * 110},1000" fill="${f}" opacity=".9"/>`).join('')}</g>
      <g transform="translate(500 625)"><circle r="352" cx="10" cy="16" fill="#000" opacity=".55"/>${platte('#F5A63C', 345)}
        ${Array.from({ length: 12 }, (_, i) => { const w = (i / 12) * TAU, lang = i % 3 === 0 ? 0.13 : 0.075; return `<line x1="${auf(345 * 0.95, w, 0, 0)[0]}" y1="${auf(345 * 0.95, w, 0, 0)[1]}" x2="${auf(345 * (0.95 - lang), w, 0, 0)[0]}" y2="${auf(345 * (0.95 - lang), w, 0, 0)[1]}" stroke="#FFF3DC" stroke-width="${i % 3 === 0 ? 13 : 7}"/>`; }).join('')}
        <polygon points="-15,26 15,26 7,-185 -7,-185" fill="#FFF3DC" transform="rotate(2.5)"/><polygon points="-12,34 12,34 5,-292 -5,-292" fill="#E0142F" transform="rotate(30)"/><circle r="19" fill="#FFF3DC"/><circle r="7" fill="#0B0A0C"/></g>`,
  },
  2: {
    grund: ['#1A3278', '#080A14'], unter: 'Die andere Hälfte',
    bild: () => {
      const riss = [[14, -372], [-26, -300], [22, -232], [-18, -160], [30, -96], [-22, -28], [20, 44], [-28, 118], [24, 188], [-20, 262], [16, 330], [-8, 372]];
      const naht = riss.slice(0, -1).map(([x, y], i) => [(x + riss[i + 1][0]) / 2, (y + riss[i + 1][1]) / 2]).filter((_, i) => i > 0 && i < 10);
      const seite = (s) => `M${riss.map((p) => p.join(' ')).join('L')}L${s * 420} 372L${s * 420} -372Z`;
      let faden = '';
      naht.forEach(([x, y], i) => { faden += `<line x1="${x - 78}" y1="${y - 14 + (i % 2) * 26}" x2="${x + 82}" y2="${y + 16 - (i % 2) * 26}" stroke="#E0142F" stroke-width="8" stroke-linecap="round"/><circle cx="${x - 78}" cy="${y - 14 + (i % 2) * 26}" r="7" fill="#0B0A0C"/><circle cx="${x + 82}" cy="${y + 16 - (i % 2) * 26}" r="7" fill="#0B0A0C"/>`; });
      return `<clipPath id="l"><path d="${seite(-1)}"/></clipPath><clipPath id="r"><path d="${seite(1)}"/></clipPath>
      <g transform="translate(500 620)">
        <g transform="translate(-30 6) rotate(-3)"><g clip-path="url(#l)"><circle r="350" cx="8" cy="14" fill="#000" opacity=".5"/>${platte('#F4EAD5', 345)}</g></g>
        <g transform="translate(34 -8) rotate(3.5)"><g clip-path="url(#r)"><circle r="350" cx="8" cy="14" fill="#000" opacity=".5"/>${platte('#E0142F', 345)}</g></g>
        ${faden}</g>`;
    },
  },
  3: {
    grund: ['#12474B', '#051012'], unter: 'Zwölf Karten',
    bild: () => `<g transform="translate(500 642) scale(.95)">
      ${monate.map((f, i) => { const w = ((i + 1) / 12) * 360; return `<g transform="rotate(${w}) translate(0 -268) rotate(${(i % 2 ? 1 : -1) * 5})">
        <rect x="-73" y="-92" width="146" height="104" fill="#000" opacity=".4" transform="translate(5 8)"/><rect x="-73" y="-92" width="146" height="104" fill="#F4EAD5"/><rect x="-66" y="-85" width="132" height="90" fill="${f}"/>
        <path d="M-66 5L-66 -22L-30 -48L4 -20L30 -40L66 -12L66 5Z" fill="#000" opacity=".28"/><circle cx="${36 - (i % 3) * 14}" cy="${-62 + (i % 2) * 6}" r="11" fill="#FFF3DC" opacity=".9"/></g>`; }).join('')}
      <circle r="248" cx="6" cy="12" fill="#000" opacity=".5"/>${platte('#F5A63C', 245)}</g>`,
  },
  4: {
    grund: ['#3A2F7A', '#07060F'], unter: 'Lange Nächte',
    bild: () => {
      // Häuser: links, Breite, Höhe, Dach (0 flach, 1 spitz, 2 Kuppel, 3 Turm). Jedes Haus gehört zu einer Akte und hat ein helles Fenster.
      const reihe = (haeuser, farbe) => haeuser.map(([x, b, h, d]) => {
        const y = 1000 - h, dach = [`M${x} ${y}h${b}`, `M${x - 8} ${y}L${x + b / 2} ${y - b * 0.62}L${x + b + 8} ${y}`, `M${x} ${y}A${b / 2} ${b / 2} 0 0 1 ${x + b} ${y}`, `M${x} ${y}L${x + b / 2} ${y - b * 1.7}L${x + b} ${y}`][d];
        return `<path d="${dach}V1000H${x}Z" fill="${farbe}"/>`; }).join('');
      const vorn = [[-10, 128, 205, 1], [118, 74, 290, 3], [192, 116, 168, 0], [308, 96, 232, 1], [404, 122, 150, 0], [526, 82, 214, 2], [608, 112, 176, 1], [720, 70, 262, 3], [790, 118, 190, 0], [908, 110, 226, 1]];
      return `<g>${Array.from({ length: 46 }, (_, i) => `<circle cx="${(i * 373) % 1000}" cy="${290 + ((i * 197) % 420)}" r="${1.4 + (i % 4) * 0.7}" fill="#FFF3DC" opacity="${0.35 + (i % 3) * 0.2}"/>`).join('')}
        <circle cx="500" cy="655" r="420" fill="#FFF3DC" opacity=".05"/><circle cx="500" cy="655" r="380" fill="#FFF3DC" opacity=".07"/>
        <g transform="translate(500 655)">${platte('#FFF3DC', 345)}<circle r="26" cx="-46" cy="-52" fill="#000" opacity=".07"/><circle r="15" cx="58" cy="-24" fill="#000" opacity=".07"/><circle r="20" cx="22" cy="66" fill="#000" opacity=".07"/><circle r="9" cx="-68" cy="30" fill="#000" opacity=".07"/></g>
        ${reihe([[40, 110, 262, 0], [250, 90, 300, 1], [462, 96, 196, 1], [664, 90, 282, 0], [860, 100, 318, 2]], '#1C1740')}${reihe(vorn, '#0B0918')}
        ${vorn.map(([x, b, h, d], i) => { const m = x + b / 2, y = 1000 - h + (d === 0 ? 34 : 22); return `<path d="M${m - 15} ${y + 46}V${y + 14}A15 15 0 0 1 ${m + 15} ${y + 14}V${y + 46}Z" fill="${akten[i]}"/><path d="M${m} ${y}V${y + 46}M${m - 15} ${y + 24}H${m + 15}" stroke="#0B0918" stroke-width="3"/>`; }).join('')}</g>`;
    },
  },
};

const b = await chromium.launch();
const p = await (await b.newContext({ viewport: { width: 1000, height: 1000 }, deviceScaleFactor: +kante / 1000 })).newPage();
await fs.mkdir(ordner, { recursive: true });
for (const [nr, t] of Object.entries(teile)) {
  await p.setContent(`<style>@font-face{font-family:Plakat;font-weight:100 900;src:url(${schrift})}body{margin:0}</style>
  <svg xmlns="http://www.w3.org/2000/svg" width="1000" height="1000" font-family="Plakat" font-weight="800">
    <defs><radialGradient id="g" cx=".5" cy=".62" r=".78"><stop stop-color="${t.grund[0]}"/><stop offset="1" stop-color="${t.grund[1]}"/></radialGradient>
      <linearGradient id="blende" x1="0" y1="0" x2="0" y2="1"><stop offset=".33" stop-color="#000"/><stop offset=".62" stop-color="#bbb"/><stop offset="1" stop-color="#777"/></linearGradient><mask id="auf"><rect width="1000" height="1000" fill="url(#blende)"/></mask>
      <radialGradient id="glanz" gradientUnits="userSpaceOnUse" cx="0" cy="0" r="345"><stop offset=".38" stop-color="#fff" stop-opacity="0"/><stop offset=".7" stop-color="#fff" stop-opacity=".34"/><stop offset="1" stop-color="#fff" stop-opacity=".05"/></radialGradient></defs>
    <rect width="1000" height="1000" fill="url(#g)"/>${t.bild()}
    <polygon points="66,196 96,196 128,58 98,58" fill="#E0142F"/><text x="140" y="194" font-size="196" fill="#fff" textLength="790" lengthAdjust="spacingAndGlyphs">MORDAKTE</text>
    <text x="142" y="262" font-size="62" fill="#F5A63C" letter-spacing="1.5">${t.unter.toUpperCase()}</text></svg>`);
  await p.evaluate(() => document.fonts.ready);
  await p.screenshot({ path: path.join(ordner, `titelbild_${nr}.jpg`), type: 'jpeg', quality: 92 });
}
await b.close();
