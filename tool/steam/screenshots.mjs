// Screenshots für die Steam-Seite: 1920 × 1080, nur echtes Spiel, keine Auflösung (Täter!).
// Vorher: flutter build web --release --no-web-resources-cdn
// Aufruf: node tool/steam/screenshots.mjs [name …]   Ergebnis: steam/bilder/screenshots/
// Englisch: beim Bauen `--dart-define=SPRACHE=en` dazu, hier SPRACHE=en davor. Ergebnis in steam/bilder/screenshots/en/
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import { starteServer } from '../e2e/server.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const sprache = process.env.SPRACHE ?? 'de';
const ziel = path.join(repo, 'steam/bilder/screenshots', sprache === 'de' ? '' : sprache);
const abend = (akte, phase, extra = '') => `?party=${akte}&n=6&bis=${phase}${extra}#/party`;
// Intro, Probewurf und Auftrag wegdrücken, bis die Karte frei liegt.
const karte = ['Enter', 'Enter', 2500, 'Enter', 'Enter', 2500, 'Enter', 'Enter', 3000];

/// [name, Adresse, Wartezeit, Tasten und Pausen]
const ansichten = [
  ['01-karte-ravensmoor', abend('ravensmoor', 'entscheidungen'), 22000, karte],
  ['02-gespraech', abend('ravensmoor', 'entscheidungen', '&gespraech=zofe,1'), 24000, []],
  ['03-anklage-nachtexpress', abend('nachtexpress', 'anklage'), 11000, []],
  ['04-karte-blue-palm', abend('blue_palm', 'entscheidungen'), 26000, karte],
  ['05-detektei', '', 20000, []],
  ['06-akte-sendeschluss', '?screen=akte&akte=sendeschluss', 9000, []],
  ['07-karte-nachtexpress', abend('nachtexpress', 'entscheidungen'), 22000, karte],
  ['08-streifzug-schlosskeller', '?party=schlosskeller&pfad=ahmet&n=6&bis=gespraeche&fassung=lang&salz=steam#/party', 14000, ['Enter', 800, 'Enter', 4000, 'l', 800, 'Enter', 26000]],
  ['09-wuerfel', abend('ravensmoor', 'entscheidungen'), 20000, ['Enter', 'Enter', 3500]],
  ['10-diashow', '?party=schlosskeller&pfad=ahmet&n=6&bis=intro#/party', 26000, []],
  ['11-karte-sendeschluss', abend('sendeschluss', 'entscheidungen'), 22000, karte],
  ['12-aktenwahl', '?screen=neu', 16000, ['ArrowRight', 'ArrowDown', 'ArrowDown', 'ArrowDown', 1500]],
  ['13-aussagen', abend('nachtexpress', 'gespraeche', '&solo=1'), 20000, []],
  ['14-karte-siegel', abend('siegel', 'entscheidungen'), 24000, karte],
  ['15-karte-abendfrieden', abend('abendfrieden', 'entscheidungen'), 24000, karte],
  // Die Pinnwand der Ermittlung nach der ersten Runde: Ihre Funde verraten noch niemanden.
  ['16-pinnwand', abend('siegel', 'resuemee'), 11000, ['PageDown', 800, 'PageDown', 1500]],
];

const nur = process.argv.slice(2);
// Eine Akte, die dieser Stand noch nicht enthält, überspringen.
const gebaut = await fs.readFile(path.join(repo, 'content/party/akten.json'), 'utf8');
const vorhanden = (route) => {
  const akte = /[?&](?:party|akte)=([a-z_]+)/.exec(route)?.[1];
  return !akte || gebaut.includes(`"${akte}"`);
};
const offen = ansichten.filter(([n, route]) => (!nur.length || nur.some((x) => n.includes(x))) && vorhanden(route));
await fs.mkdir(ziel, { recursive: true });
const server = await starteServer(path.join(repo, 'build/web'));
const base = `http://127.0.0.1:${server.address().port}/`;
const browser = await starteBrowser();
const fehler = [];
async function reihe() {
  for (let a; (a = offen.shift()); ) {
    const [name, route, warte, schritte] = a;
    const context = await browser.newContext({ locale: sprache === 'de' ? 'de-DE' : sprache, viewport: { width: 1920, height: 1080 } });
    await context.addInitScript((n) => localStorage.setItem('flutter.mordakte.name', JSON.stringify(n)), sprache === 'en' ? 'Detective' : 'Ermittlerin');
    const seite = await context.newPage();
    seite.on('pageerror', (e) => fehler.push(`${name}: ${e.message}`));
    await seite.goto(base + route, { waitUntil: 'load' });
    await seite.locator('flt-glass-pane, flutter-view').first().waitFor({ state: 'attached', timeout: 30000 });
    await seite.waitForTimeout(warte);
    for (const s of schritte) {
      if (typeof s === 'number') await seite.waitForTimeout(s);
      else {
        await seite.keyboard.press(s);
        await seite.waitForTimeout(300);
      }
    }
    // Eine Mausbewegung nimmt den Fokusrahmen weg.
    await seite.mouse.move(1500, 1040);
    await seite.mouse.move(1510, 1060);
    await seite.waitForTimeout(700);
    await seite.screenshot({ path: path.join(ziel, `${name}.png`) });
    console.log(name);
    await context.close();
  }
}
await Promise.all([reihe(), reihe(), reihe()]);
await browser.close();
server.close();
if (fehler.length) {
  console.error(fehler.join('\n'));
  process.exit(1);
}
