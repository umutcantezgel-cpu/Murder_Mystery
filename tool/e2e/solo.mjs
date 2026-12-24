// Echter Solo-Abend von der Detektei bis zum Ende, ohne Entwicklerroute oder PartySkript.
// Je Runde drei bis fünf Befragungen der Bots (Modell befragung, A-051): Antwort erst nach
// der Frage. Nur Befragungskarten fotografieren, keine Dossiers oder Auflösung.
// Der Assistent schaltet im Schlosskeller Vorgeschichte und Vorstellung (A-063) und „Dein
// Moment“ (Finale §3) an: Die Einstimmung steht vor der Einleitung, die Bots ziehen ihren
// Moment, zu Beginn jeder Ermittlung stehen die Folgen, die Gruppenwahl entfällt.
// Aufruf: node tool/e2e/solo.mjs [--nur320]
import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import path from 'node:path';
import { befragungenFuehren, kennung } from './befragung.mjs';
import { starteBrowser } from './browser.mjs';
import { plakatInsBild } from './plakat.mjs';
import { starteServer } from './server.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const output = path.join(import.meta.dirname, 'fotos/solo');
await fs.mkdir(output, { recursive: true });
const readJson = async file => JSON.parse(await fs.readFile(path.join(repo, file), 'utf8'));
const arb = await readJson('lib/l10n/app_de.arb');
const root = 'content/party/schlosskeller';
const index = await readJson(`${root}/texte/index.json`);
const ui = new Map();
for (const entry of index.dateien.filter(entry => entry.bereich === 'ui')) {
  for (const item of (await readJson(`${root}/texte/${entry.datei}`)).eintraege) ui.set(item.id, item.text);
}
const text = key => {
  const value = ui.get(key) ?? arb[key.replace(/^ui\./, 'party_').replaceAll('.', '_')];
  assert.equal(typeof value, 'string', `Unbekannter öffentlicher Textschlüssel: ${key}`);
  return value;
};
const choices = (await readJson(`${root}/entscheidungen.json`)).entscheidungen;
const firstSuspect = (await readJson(`${root}/figuren.json`)).figuren[0].name;
const server = await starteServer(path.join(repo, 'build/web'));
const base = `http://127.0.0.1:${server.address().port}`;
const widths = process.argv.includes('--nur320') ? [320] : [320, 390];
const pictures = [];
const errors = [];
let browser;
let activePage;
let stage = 'Start';
try {
  browser = await starteBrowser();
  for (const width of widths) {
    stage = `${width} px · App-Start`;
    const page = activePage = await browser.newPage({ locale: 'de-DE', viewport: { width, height: 844 }, deviceScaleFactor: 1 });
    page.on('pageerror', () => errors.push('JavaScript'));
    page.on('console', message => { if (message.type() === 'error') errors.push('Konsole'); });
    await page.route('**/*', async route => {
      const u = new URL(route.request().url());
      if (!['127.0.0.1', 'localhost'].includes(u.hostname) && !['data:', 'blob:', 'about:'].includes(u.protocol)) {
        errors.push('Fremde Anfrage'); await route.abort();
      } else await route.continue();
    });
    // Ein Name vermeidet den Ersteinrichtungsdialog der Detektei, der sonst den Start verdeckt.
    await page.addInitScript(() => localStorage.setItem('flutter.mordakte.name', JSON.stringify('Testdetektiv')));
    await page.goto(base, { waitUntil: 'load' });
    const semantics = page.locator('flt-semantics-placeholder');
    await semantics.waitFor({ state: 'attached', timeout: 30000 });
    await semantics.evaluate(element => element.click());
    const button = key => page.getByRole('button', { name: text(key), exact: true });
    const tap = async target => {
      // Bei einem schweren Szenenwechsel kann die ausgehende Semantik länger
      // als die nominalen 350 ms bestehen. Nie einen von zwei Knöpfen raten.
      const deadline = Date.now() + 30000;
      while (await target.count() !== 1 && Date.now() < deadline) await page.waitForTimeout(100);
      assert.equal(await target.count(), 1, 'Tippfläche ist nicht eindeutig');
      await target.waitFor({ state: 'visible', timeout: 30000 });
      await target.scrollIntoViewIfNeeded();
      assert(await target.isEnabled(), 'Tippfläche ist noch gesperrt');
      // Flutter ordnet das Layout nach dem Laden noch um (die Detektei rückt beim Start um rund 77 px).
      // Erst tippen, wenn die Lage drei Messungen lang gleich bleibt; sonst trifft der Zeiger eine alte Stelle.
      let box = await target.boundingBox();
      let stabil = 0;
      const stabilEnde = Date.now() + 10000;
      while (stabil < 3 && Date.now() < stabilEnde) {
        await page.waitForTimeout(150);
        const neu = await target.boundingBox();
        stabil = neu && box && Math.abs(neu.x - box.x) < 1 && Math.abs(neu.y - box.y) < 1 ? stabil + 1 : 0;
        box = neu;
      }
      assert(box && box.width > 0 && box.height > 0, 'Sichtbare Tippfläche fehlt');
      const x = box.x + box.width / 2, y = box.y + box.height / 2;
      assert(x >= 0 && x < width && y >= 0 && y < 844, 'Tippfläche liegt außerhalb des Handys');
      // CanvasKit legt einen Scroll-Semantikknoten über die Knöpfe. Ein echter
      // Pointer geht durch den Flutter-Hittest, statt einen DOM-Klick auszulösen.
      await page.mouse.click(x, y);
      // Der echte AnimatedSwitcher bleibt aktiv; ausgehende Semantik ausblenden lassen.
      await page.waitForTimeout(420);
    };
    const click = async key => tap(button(key));
    const photo = async (name, label) => {
      const filename = `${name}-${width}.png`;
      await page.screenshot({ path: path.join(output, filename) });
      pictures.push({ filename, label: `${width} px · ${label}` });
    };
    const offer = async keys => {
      const deadline = Date.now() + 30000;
      while (Date.now() < deadline) {
        for (const key of keys) if (await button(key).isVisible()) return key;
        await page.waitForTimeout(100);
      }
      throw new Error('Kein erlaubter nächster Bedienknopf');
    };
    // Erzählszenen haben je Absatz ein „Weiter“. Blättert, bis der Knopf [key] da ist, und tippt ihn.
    // Am Ende der Auflösung führt der Weg über „Alle auf einen Blick“.
    const blaettern = async (key, tippen = true) => {
      const ende = Date.now() + 180000;
      while (await button(key).count() !== 1) {
        assert(Date.now() < ende, `„${text(key)}“ kommt nicht`);
        let getippt = false;
        for (const naechster of ['ui.allgemein.weiter', 'aufloesung_alle']) {
          const b = button(naechster);
          if (getippt || await b.count() !== 1 || !await b.isEnabled()) continue;
          // Läuft gerade der Seitenwechsel, verschwindet der alte Knopf mitten im Messen. Dann noch einmal hinsehen.
          await tap(b).catch(fehler => { if (!/Timeout|eindeutig/.test(fehler.message)) throw fehler; });
          getippt = true;
        }
        // Nach dem Tippen steht der alte Knopf noch einen Augenblick da; ein zweiter Tipp träfe schon den nächsten.
        await page.waitForTimeout(getippt ? 900 : 200);
      }
      if (tippen) await click(key);
    };
    // Die Detektei führt über das Plakat in den Assistenten: Akte (vorgewählt), Spielweise, Einstellungen, Start.
    stage = `${width} px · Plakat, Assistent: Akte und Spielweise`;
    const plakat = page.getByRole('button', { name: 'Spuk im Schlosskeller', exact: true });
    await plakatInsBild(page, plakat);
    await tap(plakat);
    await click('start_eigener_abend');
    await click('abend_weiter');
    await click('abend_spielweise_solo');
    await click('abend_weiter');
    stage = `${width} px · Solo einrichten`;
    for (let i = 0; i < 3; i++) await click('ui.einrichtung.weniger');
    assert.equal(await page.getByText(text('ui.solo.rollen_anzahl').replace('{anzahl}', '4'), { exact: true }).count(), 1);
    assert.equal(await button('ui.einrichtung.spiel_druck').count(), 0);
    await photo('einrichtung', 'Solo mit vier Bot-Rollen');
    await click('abend_weiter');
    await click('abend_start');
    stage = `${width} px · Bot-Karten bleiben zu`;
    await page.getByText(text('ui.solo.rollen_start'), { exact: true }).waitFor();
    assert.equal(await page.getByText(text('ui.rollen.verbirgt_titel'), { exact: true }).count(), 0);
    await click('ui.solo.rollen_weiter');
    // Einstimmung (A-063): erst die Vorgeschichte, dann die Vorstellung; der Detektiv überspringt beide.
    stage = `${width} px · Einstimmung`;
    await button('einstimmung_ueberspringen_vorgeschichte').waitFor({ timeout: 30000 });
    await photo('vorgeschichte', 'Vorgeschichte vor der Einleitung');
    await click('einstimmung_ueberspringen_vorgeschichte');
    await photo('vorstellung', 'Vorstellung der Gäste');
    await click('einstimmung_ueberspringen_vorstellung');
    assert.equal(await button('einstimmung_ueberspringen_vorstellung').count(), 0, 'Die Einstimmung endet nicht');
    await click('ui.intro.weiter');
    let questions = 0;
    let decisions = 0;
    let rolls = 0;
    for (let round = 1; round <= 3; round++) {
      // Erst erzählen die Gäste, die heute niemand spielt, ihre Aussagen als Szenen, dann beginnen die Befragungen.
      stage = `${width} px · Runde ${round} · Szenen vor den Befragungen`;
      for (let szene = 0; szene < 40 && await kennung(page, 'befragung-').count() === 0; szene++) {
        if (await button('ui.allgemein.weiter').count() === 1) await tap(button('ui.allgemein.weiter'));
        else await page.waitForTimeout(300);
      }
      stage = `${width} px · Runde ${round} · Befragungen`;
      await kennung(page, 'befragung-').first().waitFor({ state: 'attached', timeout: 30000 });
      assert.equal(await button('ui.runde.weiter').count(), 0, 'Weiter steht vor den Befragungen');
      if (round === 1) await photo('befragung', 'Befragungskarten vor der ersten Frage');
      const runde = await befragungenFuehren(page, {
        tippe: target => tap(target),
        fertig: async () => (await button('ui.runde.weiter').count()) > 0,
        nachFrage: async () => {
          if (round === 1 && questions === 0) await photo('antwort', 'Antwort des Bots erst nach der Frage');
          questions++;
          assert.equal(await page.getByText(text('ui.rollen.verbirgt_titel'), { exact: true }).count(), 0);
        },
      });
      assert(runde.fragen >= 3 && runde.fragen <= 5, `Runde ${round}: ${runde.fragen} Befragungen statt drei bis fünf`);
      await click('ui.runde.weiter');
      // „Dein Moment“: Die Bots haben gezogen; zu Beginn der Ermittlung stehen die Folgen.
      stage = `${width} px · Runde ${round} · Folgen`;
      await blaettern('einfluss_folgen_weiter', false);
      if (round === 1) await photo('folgen', 'Folgen des Moments vor der Ermittlung');
      await click('einfluss_folgen_weiter');
      if (round === 1) {
        stage = `${width} px · Auftaktwurf`;
        await click('ui.zug.werfen'); rolls++;
        await click('ui.zug.auftakt_weiter');
      }
      for (const decision of choices.filter(e => e.runde === round)) {
        stage = `${width} px · Runde ${round} · Kartenentscheidung ${++decisions}`;
        await page.getByText(decision.frage, { exact: true }).waitFor();
        await click('ui.karte.liste');
        // Hinter dem Namen steht manchmal noch das Abzeichen vom Tisch („Rückendeckung +1“).
        await tap(page.getByRole('button', { name: new RegExp(`^${decision.optionen[0].text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?:\\s|,|$)`) }));
        await click('ui.solo.karte_ja');
        if (decisions === 1) {
          await page.getByText(text('ui.zug.weg'), { exact: true }).waitFor();
          assert.equal(await button('ui.karte.liste').count(), 0);
          await photo('laufweg', 'Echte Kartenaktion auch im Solo-Abend');
        }
        for (let attempt = 0; attempt < 8; attempt++) {
          // Am Ziel führt man manche Gespräche selbst. Die Probe überspringt sie wie jemand in Eile.
          const next = await offer(['ui.zug.werfen', 'ui.zug.umweg_knopf', 'ui.karte.gelesen', 'befragen_ueberspringen']);
          if (next === 'ui.zug.werfen') rolls++;
          await click(next);
          if (next === 'ui.karte.gelesen') break;
          assert(attempt < 7, 'Zug erreicht keinen Fund');
        }
      }
      // Mit „Dein Moment“ entfällt die Gruppenwahl: von der Ermittlung direkt zum Flüstern.
      stage = `${width} px · Runde ${round} · Flüstern`;
      assert.equal(await button('ui.karte.zur_gruppenwahl').count(), 0, 'Gruppenwahl trotz Dein Moment');
      await click('ui.allgemein.weiter'); // Ermittlung → Flüstern
      assert.equal(await page.getByText(text('ui.solo.gruppenwahl'), { exact: true }).count(), 0, 'Gruppenwahl trotz Dein Moment');
      await blaettern(round < 3 ? 'ui.resuemee.naechste_runde' : 'ui.resuemee.zur_anklage'); // Flüstern → Resümee
    }
    stage = `${width} px · Anklage und Ende`;
    await blaettern('anklage_vortreten');
    // Die Kachel nennt Name, Figurentitel und Nummer in einem Knopf.
    await tap(page.getByRole('button', { name: new RegExp(`^${firstSuspect}(?:,|$)`) }));
    await click('ui.anklage.anklagen');
    await click('ui.anklage.ja');
    // Anklage → Finale → Auflösung → Ende. Im Abend führt das Ende über die Belohnung (Karten, Erfahrung, Rang), nicht ins Hauptmenü.
    stage = `${width} px · Finale, Auflösung und Belohnung`;
    await blaettern('abend_belohnung_ansehen');
    await button('abend_belohnung_detektei').waitFor();
    assert.equal(decisions, 9);
    assert(rolls >= 3, 'Würfel wurden umgangen');
    assert.equal(errors.length, 0, 'Konsole oder fremde Netzaufrufe');
    console.log(`SOLO OK · ${width} px · Einstimmung · ${questions} Befragungen · 9 echte Kartenentscheidungen · ${rolls} sichtbare Würfe · 3 Folgen von „Dein Moment“ · Ende erreicht`);
    await page.close();
  }
  const sheet = await browser.newPage({ viewport: { width: 1220, height: 960 }, locale: 'de-DE' });
  const images = await Promise.all(pictures.map(async ({ filename, label }) => {
    const data = (await fs.readFile(path.join(output, filename))).toString('base64');
    return `<figure><figcaption>${label}</figcaption><img src="data:image/png;base64,${data}"></figure>`;
  }));
  await sheet.setContent(`<html><body style="margin:0;background:#18151f;color:#f1ede4;font:16px sans-serif"><h2 style="margin:24px">Mordakte · Solo mit Bots</h2><main style="display:grid;grid-template-columns:repeat(3,390px);gap:18px;padding:0 12px 20px">${images.join('')}</main><style>figure{margin:0}figcaption{margin-bottom:12px}img{display:block;max-height:844px;max-width:390px}</style></body></html>`);
  await sheet.locator('img').evaluateAll(images => Promise.all(images.map(image => image.decode())));
  await sheet.screenshot({ path: path.join(output, 'kontaktbogen.png'), fullPage: true });
  await sheet.close();
  console.log(`SOLO GRÜN · ${widths.length}/${widths.length} vollständige Handy-Abende · kein PartySkript · 0 Konsolenfehler · 0 fremde Netzaufrufe`);
} catch (error) {
  await activePage?.screenshot({ path: path.join(output, 'fehler.png') }).catch(() => {});
  console.error(`SOLO ROT · ${stage} · ${String(error.message).slice(0, 1600)}`);
  process.exitCode = 1;
} finally {
  await browser?.close(); server.close();
}
