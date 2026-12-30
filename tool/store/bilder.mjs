// Store-Bilder: lässt das Spiel seine Szenen in voller Auflösung malen und setzt daraus die Screenshots
// und die Funktionsgrafik für Google Play und den App Store, deutsch und englisch.
// Aufruf: node tool/store/bilder.mjs [--ausgabe <ordner>] [--nur <motiv,…>] [--nur-setzen]
//   --nur         malt nur diese Motive neu (die übrigen Aufnahmen müssen vorliegen)
//   --nur-setzen  nimmt die vorhandenen Aufnahmen unter build/store-bilder/roh und setzt nur die Bilder neu
// Ergebnis (Vorgabe build/store-bilder):
//   play/<sprache>/…       Texte aus store/metadata/android und images/ im Aufbau von fastlane supply
//   appstore/<sprache>/…   Screenshots im Aufbau von fastlane deliver
//   uebersicht-<sprache>.jpg  alle Motive auf einen Blick
// Die Szenen kommen aus tool/bild/store_bild_test.dart. Voraussetzung: Flutter (tool/flutter_env.sh) und
// Playwright wie in tool/e2e/README.md. Ein Web-Build ist nicht nötig.
import { spawn } from 'node:child_process';
import fs from 'node:fs/promises';
import path from 'node:path';
import { starteBrowser } from '../e2e/browser.mjs';
import * as satz from './satz.mjs';

const repo = path.resolve(import.meta.dirname, '../..');
const args = process.argv.slice(2);
const opt = (name, std) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && i + 1 < args.length ? args[i + 1] : std;
};
const ausgabe = path.resolve(opt('ausgabe', path.join(repo, 'build/store-bilder')));
const roh = path.join(repo, 'build/store-bilder/roh');

// Kein Ende und keine Auflösung: Sie zeigen den Täter.
// `akte` gibt Raum und Farben des Hintergrunds. In den Titeln steht der Teil hinter | auf dem schrägen Balken.
// {kapitel}, {stunden} und {akten} kommen aus den Inhalten, die ersten zwei abgerundet: So
// bleiben die Bilder wahr, wenn Kapitel dazukommen. `raum` nennt eine andere Kulisse als die der Akte.
// Google Play nimmt je Gerät nur acht Bilder, der App Store zehn: Die letzten beiden gibt es nur dort.
const motive = [
  { id: 'verhoer', akte: 'ravensmoor', de: ['Ein Satz ist|gelogen', 'Hör zu, sieh ins Gesicht, widersprich'], en: ['One line|is a lie', 'Listen, watch the face, object'] },
  { id: 'wand', akte: 'nachtexpress', de: ['Häng alles|an die Wand', 'Zieh Fäden zwischen allem, was zusammengehört'], en: ['Build your|case wall', 'Pull threads between clues that belong together'] },
  { id: 'karte', akte: 'siegel', de: ['Geh durch|den Tatort', '{akten} Schauplätze, jeder Raum zum Durchsuchen'], en: ['Walk the|crime scene', '{akten} locations, every room yours to search'] },
  { id: 'geschichte', akte: 'gewoelbe', de: ['Eine große|Geschichte', 'Mehr als {kapitel} Kapitel, über {stunden} Stunden'], en: ['One long|story', 'More than {kapitel} chapters, over {stunden} hours'] },
  { id: 'altstadt', akte: 'altstadt', raum: 'altstadt_1', de: ['Eine Stadt|voller Geheimnisse', 'Umsehen, nachgehen, beschatten, einsteigen'], en: ['A town|full of secrets', 'Look around, follow, shadow, sneak in'] },
  { id: 'buero', akte: 'buero', raum: 'buero_1', de: ['Dein eigenes|Büro', 'Richte dich ein und empfang Besuch aus deinen Fällen'], en: ['An office|of your own', 'Move in, furnish it and welcome guests from your cases'] },
  { id: 'rollen', akte: 'schlosskeller', de: ['Einer von|euch war es', 'Der Krimi-Abend für 4 bis 20 Personen'], en: ['One of you|did it', 'A murder mystery night for 4 to 20'] },
  { id: 'stammrunde', akte: 'stammrunde', raum: 'stammrunde_1', de: ['Partyspiele|für eure Runde', 'Zu zweit bis zu zwölft, mit Pokal und Dankesrede'], en: ['Party games|for your crowd', 'Two to twelve people, one cup and a speech'] },
  { id: 'zeitung', akte: 'altstadt', raum: 'altstadt_1', de: ['Jeden Tag|etwas Neues', 'Zeitung, Rätsel und ein Krimi in Fortsetzungen'], en: ['Something new|every day', 'A paper, puzzles and a mystery told in parts'] },
  { id: 'gemeinsam', akte: 'nachtexpress', de: ['Ermittelt|zusammen', 'Zu zweit bis zu viert, jeder am eigenen Gerät'], en: ['Solve it|together', 'Two to four players, each on their own device'] },
];
// `kopf` ist der Anteil der Höhe für die Überschrift; das Gerät füllt den Rest und läuft unten aus dem Bild.
const formate = [
  { name: 'iphone', geraet: 'handy', breite: 1320, hoehe: 2868, kopf: 0.2, ziel: (s, i, m) => `appstore/${s}/iphone-69-${i}-${m}.jpg` },
  { name: 'ipad', geraet: 'tablet', breite: 2064, hoehe: 2752, kopf: 0.19, ziel: (s, i, m) => `appstore/${s}/ipad-13-${i}-${m}.jpg` },
  { name: 'play-handy', hoechstens: 8, geraet: 'handy', breite: 1080, hoehe: 1920, kopf: 0.2, ziel: (s, i, m) => `play/${s}/images/phoneScreenshots/${i}-${m}.jpg` },
  { name: 'play-7-zoll', hoechstens: 8, geraet: 'tablet', breite: 1200, hoehe: 1920, kopf: 0.19, ziel: (s, i, m) => `play/${s}/images/sevenInchScreenshots/${i}-${m}.jpg` },
  { name: 'play-10-zoll', hoechstens: 8, geraet: 'tablet', breite: 1600, hoehe: 2560, kopf: 0.19, ziel: (s, i, m) => `play/${s}/images/tenInchScreenshots/${i}-${m}.jpg` },
];
const sprachen = { 'de-DE': 'de', 'en-US': 'en' };

/// Malt die Szenen, je Sprache in einem eigenen Lauf.
async function aufnehmen() {
  const nur = opt('nur', motive.map((m) => m.id).join(','));
  await fs.mkdir(roh, { recursive: true });
  // Nacheinander gestartet: Flutter bereitet die Tests unter einer gemeinsamen Sperre vor.
  for (const sprache of Object.values(sprachen)) {
    await new Promise((fertig, fehler) => {
      const lauf = spawn('bash', ['-c', 'source tool/flutter_env.sh && flutter test --no-pub tool/bild/store_bild_test.dart'], { cwd: repo, stdio: 'inherit', env: { ...process.env, SPRACHE: sprache, NUR: nur } });
      lauf.on('error', fehler).on('exit', (code) => (code ? fehler(new Error(`Aufnahme ${sprache}: Ende mit ${code}`)) : fertig()));
    });
  }
  for (const m of motive.filter((m) => nur.split(',').includes(m.id))) {
    for (const s of Object.values(sprachen)) {
      for (const g of ['handy', 'tablet']) {
        // Eine Szene, die nicht fertig geladen war, ist fast einfarbig und als PNG winzig.
        const { size } = await fs.stat(path.join(roh, `${g}-${m.id}-${s}.png`));
        if (size < 200000) throw new Error(`${g}-${m.id}-${s}: Bild bleibt leer`);
      }
    }
  }
}

async function setzen(browser) {
  const zahlen = JSON.parse(await fs.readFile(path.join(roh, 'zahlen.json'), 'utf8'));
  const fuelle = (text, sprache) => text
    .replace('{Akten}', satz.zahlwort(zahlen.akten, sprache))
    .replace('{akten}', satz.zahlwort(zahlen.akten, sprache))
    .replace('{kapitel}', Math.floor((zahlen.kapitel - 1) / 10) * 10)
    .replace('{stunden}', Math.floor(zahlen.stunden / 5) * 5);
  // Sonst bleiben Bilder liegen, deren Motiv es nicht mehr gibt.
  for (const laden of ['appstore', 'play']) await fs.rm(path.join(ausgabe, laden), { recursive: true, force: true });
  const seite = await browser.newPage();
  await seite.setContent(`<style>${await satz.schriften()}${satz.plakat}</style>
    <div id="blatt"><img id="raum"><div id="licht"></div><div id="text"><h1><span></span><b></b></h1><p></p></div><div id="geraet"><img></div></div>`);
  for (const f of formate) {
    await seite.setViewportSize({ width: f.breite, height: f.hoehe });
    for (const [i, m] of motive.slice(0, f.hoechstens).entries()) {
      for (const [ordner, sprache] of Object.entries(sprachen)) {
        await seite.evaluate(satz.stelleAuf, {
          breite: f.breite,
          hoehe: f.hoehe,
          kopf: f.kopf,
          farben: satz.farben[m.akte],
          titel: m[sprache].map((t) => fuelle(t, sprache)),
          raum: await satz.bild(`assets/kulissen/${m.raum ?? `${m.akte}_3`}.webp`),
          schirm: await satz.bild(path.join(roh, `${f.geraet}-${m.id}-${sprache}.png`)),
        });
        const ziel = path.join(ausgabe, f.ziel(ordner, String(i + 1).padStart(2, '0'), m.id));
        await fs.mkdir(path.dirname(ziel), { recursive: true });
        await seite.screenshot({ path: ziel, type: 'jpeg', quality: 88 });
      }
    }
    console.log(`Gesetzt ${f.name}`);
  }
  await seite.close();

  // Funktionsgrafik für Play (1024 × 500).
  for (const [ordner, sprache] of Object.entries(sprachen)) {
    const ziel = path.join(ausgabe, 'play', ordner, 'images/featureGraphic.png');
    await satz.breitbild(browser, { breite: 1024, hoehe: 500, zeile: { de: 'Der Krimi-Abend für 4 bis 20', en: 'A murder mystery night' }[sprache], ziel });
    await fs.cp(path.join(repo, 'store/metadata/android', ordner), path.join(ausgabe, 'play', ordner), { recursive: true, filter: (p) => !p.endsWith('featureGraphic.png') });
  }

  // Der Fernseher bekommt die Aufnahmen, wie sie sind (tool/store/fernseher.sh): Google verlangt dort unveränderte Bilder.
  const aufnahmen = path.join(repo, 'build/fernseher');
  for (const [ordner, kurz] of [['de-DE', 'de'], ['en-US', 'en']]) {
    const da = (await fs.readdir(aufnahmen).catch(() => [])).filter((d) => d.startsWith('tv-') && d.endsWith(`-${kurz}.png`)).sort();
    const seite = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
    for (const [i, d] of da.entries()) {
      await seite.setContent(`<style>body { margin: 0 }</style><img src="${await satz.bild(path.join(aufnahmen, d))}" style="display: block; width: 1920px; height: 1080px">`);
      await seite.evaluate(() => document.images[0].decode());
      const ziel = path.join(ausgabe, 'play', ordner, `images/tvScreenshots/${String(i + 1).padStart(2, '0')}-${d.slice(3, -7)}.png`);
      await fs.mkdir(path.dirname(ziel), { recursive: true });
      await seite.screenshot({ path: ziel });
    }
    await seite.close();
  }

  // Übersicht zum Durchsehen. Je Sprache eine neue Seite, damit der Speicher der großen Bilder vorher frei wird.
  for (const [ordner] of Object.entries(sprachen)) {
    const seite = await browser.newPage({ viewport: { width: 2000, height: 860 } });
    const reihe = async (f, hoehe) => (await Promise.all(motive.slice(0, f.hoechstens).map(async (m, i) => `<img src="${await satz.bild(path.join(ausgabe, f.ziel(ordner, String(i + 1).padStart(2, '0'), m.id)))}" style="height: ${hoehe}px">`))).join('');
    await seite.setContent(`<style>body { margin: 10px; background: #555; } div { display: flex; gap: 10px; margin-bottom: 10px; }</style><div>${await reihe(formate[2], 425)}</div><div>${await reihe(formate[3], 380)}</div>`);
    // Nacheinander und mit den kleineren Größen: Alle großen Bilder auf einmal sprengen kleine Rechner.
    // Reicht der Speicher trotzdem kurz nicht, klappt es beim zweiten Mal.
    await seite.evaluate(async () => {
      for (const i of document.images) await i.decode().catch(() => new Promise((r) => setTimeout(r, 1000)).then(() => i.decode()));
    });
    await seite.screenshot({ path: path.join(ausgabe, `uebersicht-${ordner}.jpg`), type: 'jpeg', quality: 88 });
    await seite.close();
  }
}

if (!args.includes('--nur-setzen')) await aufnehmen();
const browser = await starteBrowser();
try {
  await setzen(browser);
} finally {
  await browser.close();
}
