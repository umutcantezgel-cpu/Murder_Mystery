// Zeichnet die Programm-Icons für Windows, macOS und Linux aus tool/store/zeichen.mjs neu.
// Aufruf: node tool/steam/icons.mjs   (Voraussetzung: Playwright wie in tool/e2e/README.md)
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import * as zeichen from '../store/zeichen.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const browser = await starteBrowser();
const seite = await browser.newPage();
const alsBild = (svg) => `data:image/svg+xml;base64,${Buffer.from(svg).toString('base64')}`;

/// Ein Quadrat [px]. Auf kleinen Größen rückt das Gesicht näher, damit es lesbar bleibt.
/// [rand] ist der durchsichtige Rand (macOS: 100 von 1024), [ecke] der Eckradius je Kachel.
async function bild(px, { rand = 0, ecke = 0.2, nah = 1 } = {}) {
  const kachel = px * (1 - 2 * rand);
  await seite.setViewportSize({ width: px, height: px });
  await seite.setContent(`<style>html,body{margin:0;overflow:hidden}
    .k{position:absolute;left:${px * rand}px;top:${px * rand}px;width:${kachel}px;height:${kachel}px;border-radius:${kachel * ecke}px;overflow:hidden;
      ${rand ? `box-shadow:0 ${px * 0.012}px ${px * 0.022}px rgba(0,0,0,.35)` : ''}}
    img{display:block;width:100%;height:100%;transform:scale(${nah});transform-origin:52% 52%}</style>
    <div class="k"><img src="${alsBild(zeichen.voll())}"></div>`);
  await seite.waitForFunction(() => document.querySelector('img').complete);
  return seite.screenshot({ omitBackground: true });
}
const naehe = (px) => (px <= 24 ? 1.22 : px <= 48 ? 1.12 : 1);
const schreibe = async (datei, daten) => {
  await fs.writeFile(path.join(repo, datei), daten);
  console.log(datei, daten.length);
};

/// Rohe Bildpunkte (RGBA) eines PNG, vom Browser gelesen.
const punkte = async (png, px) =>
  Buffer.from(await seite.evaluate(async ([quelle, n]) => {
    const i = new Image();
    i.src = quelle;
    await i.decode();
    const c = new OffscreenCanvas(n, n).getContext('2d');
    c.drawImage(i, 0, 0);
    return Array.from(c.getImageData(0, 0, n, n).data);
  }, [`data:image/png;base64,${png.toString('base64')}`, px]));

/// Windows: eine .ico mit allen Größen. Unter 256 als Bitmap (BGRA, von unten nach oben,
/// danach die Maske), 256 als PNG, wie es der Explorer erwartet.
const groessen = [16, 20, 24, 32, 40, 48, 64, 128, 256];
const eintraege = [];
for (const px of groessen) {
  const png = await bild(px, { nah: naehe(px) });
  if (px === 256) {
    eintraege.push({ px, daten: png });
    continue;
  }
  const roh = await punkte(png, px);
  const kopf = Buffer.alloc(40);
  kopf.writeUInt32LE(40, 0);
  kopf.writeInt32LE(px, 4);
  kopf.writeInt32LE(px * 2, 8);
  kopf.writeUInt16LE(1, 12);
  kopf.writeUInt16LE(32, 14);
  const farbe = Buffer.alloc(px * px * 4);
  const zeile = Math.ceil(px / 32) * 4;
  const maske = Buffer.alloc(zeile * px);
  for (let y = 0; y < px; y++) {
    for (let x = 0; x < px; x++) {
      const von = ((px - 1 - y) * px + x) * 4;
      const nach = (y * px + x) * 4;
      farbe[nach] = roh[von + 2];
      farbe[nach + 1] = roh[von + 1];
      farbe[nach + 2] = roh[von];
      farbe[nach + 3] = roh[von + 3];
      if (roh[von + 3] < 128) maske[y * zeile + (x >> 3)] |= 0x80 >> (x & 7);
    }
  }
  kopf.writeUInt32LE(farbe.length + maske.length, 20);
  eintraege.push({ px, daten: Buffer.concat([kopf, farbe, maske]) });
}
const verzeichnis = Buffer.alloc(6 + 16 * eintraege.length);
verzeichnis.writeUInt16LE(1, 2);
verzeichnis.writeUInt16LE(eintraege.length, 4);
let ort = verzeichnis.length;
eintraege.forEach(({ px, daten }, i) => {
  const o = 6 + 16 * i;
  verzeichnis[o] = px % 256;
  verzeichnis[o + 1] = px % 256;
  verzeichnis.writeUInt16LE(1, o + 4);
  verzeichnis.writeUInt16LE(32, o + 6);
  verzeichnis.writeUInt32LE(daten.length, o + 8);
  verzeichnis.writeUInt32LE(ort, o + 12);
  ort += daten.length;
});
await schreibe('windows/runner/resources/app_icon.ico', Buffer.concat([verzeichnis, ...eintraege.map((e) => e.daten)]));

// macOS: abgerundete Kachel mit Rand nach Apples Raster (824 von 1024).
for (const px of [16, 32, 64, 128, 256, 512, 1024]) {
  await schreibe(`macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_${px}.png`, await bild(px, { rand: 100 / 1024, ecke: 0.2247, nah: naehe(px) }));
}

// Linux: das Fenster-Icon. Steam: Client-Icon (.ico oben) und Community-Icon (184 × 184, JPG).
await schreibe('linux/runner/mordakte.png', await bild(256));
await seite.setViewportSize({ width: 184, height: 184 });
await seite.setContent(`<style>html,body{margin:0}img{display:block}</style><img src="${alsBild(zeichen.voll())}" width="184" height="184">`);
await fs.mkdir(path.join(repo, 'steam/bilder'), { recursive: true });
await schreibe('steam/bilder/community_icon_184.jpg', await seite.screenshot({ type: 'jpeg', quality: 95 }));
await browser.close();
