// Zeichnet alle App-Icons, Startbilder und das Store-Icon aus `zeichen.mjs` neu.
// Aufruf: node tool/store/icons.mjs [--nur banner]   (nur Dateien, in deren Pfad das Wort vorkommt)
// Ergebnis: android/app/src/main/res, ios/Runner/Assets.xcassets, web/, store/metadata/…/images.
// Voraussetzung: Playwright wie in tool/e2e/README.md.
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import * as satz from './satz.mjs';
import * as zeichen from './zeichen.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const res = path.join(repo, 'android/app/src/main/res');
const assets = path.join(repo, 'ios/Runner/Assets.xcassets');
const schriften = await satz.schriften();

const nur = process.argv.includes('--nur') ? process.argv[process.argv.indexOf('--nur') + 1].toLowerCase() : '';
const browser = await starteBrowser();
const seite = await browser.newPage();
const alsBild = (svg) => `data:image/svg+xml;base64,${Buffer.from(svg).toString('base64')}`;

async function foto(html, breite, hoehe, datei, { durchsichtig = false } = {}) {
  if (!path.relative(repo, datei).toLowerCase().includes(nur)) return;
  await seite.setViewportSize({ width: breite, height: hoehe });
  await seite.setContent(`<style>
    ${schriften}
    html, body { margin: 0; width: ${breite}px; height: ${hoehe}px; overflow: hidden; }
    img { display: block; }
    </style>${html}`);
  await seite.evaluate(async () => {
    await document.fonts.ready;
    await Promise.all([...document.images].map((i) => i.decode()));
  });
  await fs.mkdir(path.dirname(datei), { recursive: true });
  await seite.screenshot({ path: datei, omitBackground: durchsichtig });
  console.log(path.relative(repo, datei));
}
const quadrat = (svg, px, datei, wahl) => foto(`<img src="${alsBild(svg)}" width="${px}" height="${px}">`, px, px, datei, wahl);

/// Der Schriftzug wie auf den Filmplakaten der Startseite.
const schriftzug = (px) => `<div style="font: 850 ${px}px Plakat; line-height: 1; color: ${satz.papier}">MORDAKTE</div>`;

// Android: altes Icon (48 dp) und die drei Ebenen des anpassbaren Icons (108 dp).
const dichten = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };
const ecke = (svg, px) => `<img src="${alsBild(svg)}" width="${px}" height="${px}" style="border-radius: 22%">`;
for (const [name, faktor] of Object.entries(dichten)) {
  const alt = 48 * faktor;
  const ebene = 108 * faktor;
  await foto(ecke(zeichen.voll(), alt), alt, alt, path.join(res, `mipmap-${name}/ic_launcher.png`), { durchsichtig: true });
  await quadrat(zeichen.ebeneHinten(), ebene, path.join(res, `mipmap-${name}/ic_launcher_background.png`));
  await quadrat(zeichen.ebeneVorn(), ebene, path.join(res, `mipmap-${name}/ic_launcher_foreground.png`), { durchsichtig: true });
  await quadrat(zeichen.ebeneMonochrom(), ebene, path.join(res, `mipmap-${name}/ic_launcher_monochrome.png`), { durchsichtig: true });
}
// Startbild: ab Android 12 das Motiv im Kreis (288 dp, davon 192 sichtbar), davor Motiv mit Schriftzug.
await foto(`<img src="${alsBild(zeichen.motiv())}" width="${192 * 3}" height="${192 * 3}" style="margin: ${48 * 3}px">`, 288 * 3, 288 * 3, path.join(res, 'drawable-xxhdpi/start_motiv.png'), { durchsichtig: true });
const start = (faktor) => `<div style="width: ${240 * faktor}px; height: ${250 * faktor}px; display: flex; flex-direction: column; align-items: center">
  <img src="${alsBild(zeichen.motiv())}" width="${180 * faktor}" height="${180 * faktor}" style="margin-bottom: ${18 * faktor}px">${schriftzug(46 * faktor)}</div>`;
await foto(start(3), 240 * 3, 250 * 3, path.join(res, 'drawable-xxhdpi/start_bild.png'), { durchsichtig: true });
await foto(`<div style="display: flex; justify-content: center; align-items: center; height: 100%">${schriftzug(44 * 3)}</div>`, 200 * 3, 80 * 3, path.join(res, 'drawable-xxhdpi/start_schriftzug.png'), { durchsichtig: true });

// Android-Fernseher: die Kachel auf dem Startbildschirm (160 × 90 dp) und dasselbe Bild groß für den Play Store. Der Name
// muss darauf stehen, der Rand bleibt frei, einen Rahmen zeichnet der Fernseher selbst.
const kachel = (h) => `<div style="position: relative; width: ${(h * 16) / 9}px; height: ${h}px; overflow: hidden; background: radial-gradient(circle at 27% 46%, #4a1a24 0%, #1d0d14 46%, #0c070a 100%)">
  <img src="${alsBild(zeichen.motiv())}" style="position: absolute; left: ${h * 0.08}px; top: ${h * 0.15}px; width: ${h * 0.7}px; height: ${h * 0.7}px">
  <div style="position: absolute; left: ${h * 0.84}px; top: ${h * 0.392}px">${schriftzug(h * 0.216)}</div></div>`;
for (const [name, faktor] of Object.entries(dichten)) {
  await foto(kachel(90 * faktor), 160 * faktor, 90 * faktor, path.join(res, `mipmap-${name}/banner.png`));
}
for (const sprache of ['de-DE', 'en-US']) {
  await foto(kachel(720), 1280, 720, path.join(repo, 'store/metadata/android', sprache, 'images/tvBanner.png'));
}

// iOS: ein Bild je Erscheinung (hell, dunkel, getönt), Xcode rechnet die Größen.
const icon = path.join(assets, 'AppIcon.appiconset');
await quadrat(zeichen.voll(), 1024, path.join(icon, 'AppIcon.png'));
await quadrat(zeichen.iosDunkel(), 1024, path.join(icon, 'AppIcon-dunkel.png'), { durchsichtig: true });
await quadrat(zeichen.iosGetoent(), 1024, path.join(icon, 'AppIcon-getoent.png'));
for (const [endung, faktor] of [['', 1], ['@2x', 2], ['@3x', 3]]) {
  await foto(start(faktor), 240 * faktor, 250 * faktor, path.join(assets, `LaunchImage.imageset/LaunchImage${endung}.png`), { durchsichtig: true });
}

// Google Play: Icon 512 × 512. Die Funktionsgrafik setzt tool/store/bilder.mjs.
for (const sprache of ['de-DE', 'en-US']) {
  await quadrat(zeichen.voll(), 512, path.join(repo, 'store/metadata/android', sprache, 'images/icon.png'));
}

// Web: dieselben Icons; das maskierbare lässt Rand für den Zuschnitt.
const web = path.join(repo, 'web');
for (const px of [192, 512]) {
  await quadrat(zeichen.voll(), px, path.join(web, `icons/Icon-${px}.png`));
  await foto(`<div style="position: relative">${[zeichen.ebeneHinten(), zeichen.ebeneVorn()]
    .map((svg) => `<img src="${alsBild(svg)}" width="${px * 1.25}" height="${px * 1.25}" style="position: absolute; left: ${-px * 0.125}px; top: ${-px * 0.125}px">`)
    .join('')}</div>`, px, px, path.join(web, `icons/Icon-maskable-${px}.png`));
}
await foto(ecke(zeichen.voll(), 32), 32, 32, path.join(web, 'favicon.png'), { durchsichtig: true });
await browser.close();
