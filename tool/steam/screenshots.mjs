// Screenshots für die Steam-Seite: 1920 × 1080, nur echtes Spiel, keine Auflösung (Täter!).
// Vorher: flutter build web --release --no-web-resources-cdn
// Aufruf: node tool/steam/screenshots.mjs [name …]   Ergebnis: steam/bilder/screenshots/
// BAU=<Ordner> nimmt einen anderen Bau als build/web.
// Englisch: SPRACHE=en davor, der Bau ist derselbe. Ergebnis in steam/bilder/screenshots/en/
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

// Ein angefangenes Kapitel, damit Gespräch, Verhör und Rätsel gleich offenstehen: Kapitel 1 verrät noch nichts.
const ravensmoor1 = (stelle, merkmale = []) => ({
  'ermittlung.ravensmoor_01': {
    merkmale: ['m_vorspann', 'thema:butler_ankunft', 'thema:edmund_gefallen', 'thema:witwe_tisch', 'f_tagesplan', 'f_uhr_nach', 'f_vor_sechs', 'f_rennzeitung', 'f_auftrag', 'f_herzbube', 'f_rose', 'f_stiefel', 'f_senf', ...merkmale],
    fehler: 0,
    sekunden: 1400,
    stelle,
  },
});

// Eine Stammrunde, die sich seit Wochen trifft. Die letzten Spiele waren heute, darum sitzen alle noch am Tisch.
const stammrunde = async () => {
  const { leute } = JSON.parse(await fs.readFile(path.join(repo, 'content/alibi/vorrat.json'), 'utf8'));
  const da = leute.slice(0, 6).map((p) => ({ id: p.name[sprache].toLowerCase(), name: p.name[sprache], look: p.look }));
  const tag = (her) => new Date(Date.now() - her * 864e5).toLocaleDateString('sv');
  const spiele = ['alibi', 'geruecht', 'gesucht', 'maulwurf', 'augenzeuge', 'bunterabend', 'unruh', 'alibi', 'gesucht', 'geruecht', 'maulwurf', 'bunterabend', 'augenzeuge', 'gesucht'];
  const glanz = ['spuernase', 'unschuld', 'feder', 'buehne', 'auge', 'zunge', 'beliebt'];
  const runden = spiele.map((s, i) => {
    const l = da.map((_, j) => da[(i * 5 + j + (i % 3)) % da.length].id);
    return { t: tag(((spiele.length - 1 - i) >> 1) * 6), h: 20 + (i % 3), s, l, ...(s === 'unruh' ? { g: true } : { w: [l[0]], b: { [glanz[i % 7]]: [l[0]], [glanz[(i * 3) % 7]]: [l[1]] } }) };
  });
  return { name: sprache === 'de' ? 'Die Donnerstagsrunde' : 'The Thursday Lot', leute: da, runden, gefeiert: runden.length, heute: { tag: tag(0), leute: da.map((p) => p.id) } };
};

// Alle Kapitel gelöst und das Büro eingerichtet, wie man es nach einem Winter hat: Möbel, Kachel, Farbe.
const kapitel = JSON.parse(await fs.readFile(path.join(repo, 'content/ermittlung/index.json'), 'utf8')).kapitel;
const fertig = { ermittlungen: { fertig: Object.fromEntries(kapitel.map((k) => [k, [3, 60]])), merker: [], mitgenommen: [] } };
const buero = {
  ...fertig,
  buero: {
    lager: ['teppich_1', 'sofa_buero', 'dein_stuhl', 'dein_schreibtisch', 'sessel_buero', 'gummibaum'],
    steht: [
      ['laeufer', 5, 4, 2], ['laeufer', 6, 4, 2], ['laeufer', 5, 5, 2], ['laeufer', 6, 5, 2],
      ['klavier', 9, 1], ['christbaum', 10, 6], ['aquarium', 1, 5], ['kamin', 1, 3], ['sofa', 5, 4, 1], ['ohrensessel', 7, 5, 3],
      ['ruestung', 10, 3], ['stehlampe', 3, 6, 3], ['hundekorb', 8, 5], ['fernrohr', 10, 5], ['palme', 1, 6],
    ],
  },
};

// Das Rätselkabinett nach vielen Abenden: gut die Hälfte der Karten gestempelt, darum glänzen manche Knäufe.
const raetsel = JSON.parse(await fs.readFile(path.join(repo, 'content/ermittlung/raetsel.json'), 'utf8'));
const kabinett = {
  ...fertig,
  kabinett: { stempel: Object.fromEntries(Object.entries(raetsel).flatMap(([k, liste]) => liste.map((r) => `${k}.${r[0]}`)).filter((_, i) => i % 5 < 3).map((k, i) => [k, 1 + (i % 3)])), frisch: { lampen: [14, 11, 4], sterne: [5, 4, 2], tresor: [13, 9, 4], funk: [4, 3, 2] }, tage: {} },
};

// „Die Elstern“: Vier Kapitel sind geschafft, der nächste Auftrag beginnt in Istanbul.
const elstern = { gefasst: 14, entwischt: 3, km: 31480, gelesen: 99, kapitel: [3, 3, 2, 3, 2, 3, 3, 3, 1, 2, 3, 3], kartei: [16, 4, 0, 11, 1, 21, 14, 15, 8, 9, 5, 2], beute: ['paris', 'koeln', 'wien', 'london', 'amsterdam', 'muenchen', 'kopenhagen', 'hamburg', 'rom', 'bergen', 'prag', 'lissabon'] };
// Der Abreißkalender: Das Blatt von heute ist ab, das Fundstück auf der Rückseite gehört noch niemandem.
const heute = new Date().toLocaleDateString('sv');
const kalender = { blaetter: 9, zuletzt: heute, gesehen: heute, antworten: Object.fromEntries(Array.from({ length: 8 }, (_, i) => [i, 0])), richtig: [0, 1, 3, 4, 6, 7] };

/// [name, Adresse, Wartezeit, Tasten, Pausen und Klicks [x, y], gespeicherter Stand]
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
  ['17-kapitel', '#/ermittlung/ravensmoor/01', 24000, [], ravensmoor1([13.6, 11.4])],
  ['18-gespraech-kapitel', '#/ermittlung/ravensmoor/01', 26000, ['e', 4000, [400, 540], 9000], ravensmoor1([3.6, 11.6], ['gruss:neffe'])],
  // Verhör: ansprechen, zur Rede stellen, zwei Sätze Auftakt, dann liegen die Beweiskarten auf dem Tisch.
  ['19-verhoer', '#/ermittlung/ravensmoor/01', 26000, ['e', 4000, [482, 992], 7000, [1643, 1010], 5000, [1643, 1010], 9000], ravensmoor1([3.6, 11.6], ['gruss:neffe', 'f_julian_kassette', 'f_julian_stadt', 'f_wagen'])],
  ['20-geschichte', '#/geschichte?teil=schlosskeller', 9000, [], { ermittlungen: { fertig: { geschichte_01: [3, 52], schlosskeller_01: [3, 48], schlosskeller_02: [2, 55] }, merker: [], mitgenommen: [] } }],
  ['21-nachteinsatz', '#/einsatz/ravensmoor_1', 9000, [[337, 939], 20000]],
  // Die Fallwand mitten im Kapitel: viele Zettel, aber noch kein Schluss, wer es war.
  ['22-fallwand', '#/ermittlung/ravensmoor/01', 26000, ['n', 12000], ravensmoor1([13.6, 11.4], ['f_kopfweh', 'f_tilly_nachmittag', 'rm_loeschblatt', 'f_soldaten', 'f_sockel', 'f_rosenjahr', 'f_wagen', 'f_senftoepfe', 'f_noten', 'rm_schere', 'f_crane_mappe', 'f_buch', 'f_sitzordnung'])],
  ['23-buero', '#/buero', 26000, [[640, 330], 9000, [1010, 560], 12000, [952, 1000], 6000], buero],
  ['24-altstadt', '#/altstadt', 24000, [[200, 976], 9000, [560, 700], 14000], fertig],
  ['25-puppenhaus', '#/puppenhaus', 12000, [[184, sprache === 'de' ? 616 : 566], 9000], fertig],
  ['26-hafen', '#/ermittlung/geschichte/24', 24000, ['Enter', 9000, 'Enter', 2500, 'Enter', 2500, 'Enter', 2500, 'Enter', 2500, 'Enter', 7000], fertig],
  ['27-ohrenzeuge', '#/ohrenzeuge?los=1', 16000, ['Space', 5200], fertig],
  ['28-kabinett', '#/kabinett', 14000, [], kabinett],
  // Die geduldige Regie wartet auf den Regen, darum steht die rote Zeile sicher offen.
  ['29-auf-sendung', '#/auf-sendung?los=1', 42000, [[1260, 655], 28000], { ...fertig, auf_sendung_geduld: 1 }],
  ['30-laternenbote', '#/zeitung', 24000, [], fertig],
  ['31-peilwagen', '#/peilwagen?los=1', 20000, [[1740, 1018], 6000], fertig],
  ['32-augenzeuge', '#/augenzeuge', 14000, [[1240, 825], 6000, [355, 1003], 14000, [1570, 750], 2500], fertig],
  ['33-abendkasse', '#/kasse', 16000, [[1130, 262], 900, [1550, 480], 6000], { ...fertig, kasse: '5.stunde.lachen.0' }],
  // Ein Schrank aus der Mitte des Hauses, damit mehrere Fächer daran sind. Allein, sonst fragt das Spiel nach einem zweiten Gerät.
  ['34-haus-unruh', '#/unruh', 14000, [[336, 1005], 3000, [1236, 640], 4000, [336, 1005], 7000], { ...fertig, unruh: { sterne: Object.fromEntries(Array.from({ length: 20 }, (_, i) => [`h${i + 1}`, 3])) } }],
  ['35-bunter-abend', '#/bunterabend/reihum?leute=6', 14000, [[336, 1005], 5000, [336, 1005], 7000], fertig],
  ['36-geruecht', '#/geruecht?leute=6', 16000, [], fertig],
  ['37-hotel', '#/hotel', 14000, [], fertig],
  // Mitten in der Runde: Alle außer einer Person sehen das Wort.
  ['39-gesucht', '#/gesucht', 14000, [[336, 1004], 3500, [336, 1004], 9000], fertig],
  // Zu Tisch, dann fünf Leuten zuhören. Wer keine Karte hat, sieht man dabei nicht.
  ['40-passagiere', '#/passagiere?tag=heute', 16000, [[960, 839], 1800, [385, 140], 900, [715, 140], 900, [150, 350], 900, [150, 670], 900, [935, 340], 1500], fertig],
  // Fünf Leute sehen reihum ihre Karte an (gedrückt halten), dann schlägt Didi zwei von ihnen vor. Die Karten zeigt das Bild nicht.
  ['41-maulwurf', '#/maulwurf', 14000, [[337, 1005], 3500, ...Array(5).fill([[337, 1005], 1700, [1240, 560, { delay: 1100 }], 700, [337, 1005], 2000]).flat(), [1465, 914], 600, [780, 914], 1500], fertig],
  ['42-stammrunde', '#/stammrunde', 16000, [], { ...fertig, stammrunde: await stammrunde() }],
  ['43-karte-zartbitter', abend('zartbitter', 'entscheidungen'), 24000, karte],
  ['44-elstern', '#/elstern', 14000, ['e', 3500, 'e', 5000], { ...fertig, elstern }],
  ['45-abreisskalender', '#/heute', 14000, [], { ...fertig, kalender }],
  // Der allererste Weg: durch den Regen bis vor das Fenster mit der Parzelle.
  ['46-auftakt', '#/ermittlung/geschichte/01', 13000, ['e', 3200], {}],
  // Es klingelt, das Tablett kippt, und die Zeit läuft.
  ['47-butler', '#/butler', 14000, ['e', 3000, 'e', 2500, 'e', 4200], fertig],
  // Achtundzwanzig Kinder steigen ein, Walter trägt ihre Rucksäcke.
  ['48-ankunft', '#/ermittlung/geschichte/24', 11000, ['e', 1900, 'e', 1900, 'e', 1900, 'e', 1900, 'e', 2600, 'e', 2600, 'e', 2600, 'e', 2600, 'e', 3200], fertig],
  // Vorgespräch überspringen, das erste Blatt aufs Pult, dann spielt das Walzenklavier von selbst.
  ['38-stummfilm', '#/stummfilm?los=1', 14000, [[1748, 1018], 3500, '1', 24000], { ...fertig, stummfilm: { selbst: true, filme: 1 } }],
  ['47-karte-maskenball', abend('maskenball', 'entscheidungen'), 24000, karte],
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
const server = await starteServer(process.env.BAU ?? path.join(repo, 'build/web'));
const base = `http://127.0.0.1:${server.address().port}/`;
const browser = await starteBrowser();
const fehler = [];
async function reihe() {
  for (let a; (a = offen.shift()); ) {
    const [name, route, warte, schritte, stand = {}] = a;
    const context = await browser.newContext({ locale: sprache === 'de' ? 'de-DE' : sprache, viewport: { width: 1920, height: 1080 } });
    // Die Einstellungen liegen im Browser als JSON-Text, ganze Stände darin noch einmal als Text.
    const speicher = { name: 'Alex', ...Object.fromEntries(Object.entries(stand).map(([k, v]) => [k, JSON.stringify(v)])) };
    await context.addInitScript((alles) => {
      for (const [k, v] of Object.entries(alles)) localStorage.setItem(`flutter.mordakte.${k}`, JSON.stringify(v));
    }, speicher);
    const seite = await context.newPage();
    seite.on('pageerror', (e) => fehler.push(`${name}: ${e.message}`));
    await seite.goto(base + route, { waitUntil: 'load' });
    await seite.locator('flt-glass-pane, flutter-view').first().waitFor({ state: 'attached', timeout: 30000 });
    await seite.waitForTimeout(warte);
    for (const s of schritte) {
      if (typeof s === 'number') await seite.waitForTimeout(s);
      else if (Array.isArray(s)) await seite.mouse.click(...s);
      else {
        await seite.keyboard.press(s);
        await seite.waitForTimeout(300);
      }
    }
    // Eine Mausbewegung nimmt den Fokusrahmen weg.
    await seite.mouse.move(1500, 1040);
    await seite.mouse.move(1510, 1060);
    await seite.waitForTimeout(700);
    await seite.screenshot({ path: path.join(ziel, `${name}.png`), timeout: 180000 });
    console.log(name);
    await context.close();
  }
}
// Die Karten der Kapitel sind ohne Grafikkarte schwer: REIHEN=1 nimmt ein Bild nach dem anderen auf.
await Promise.all(Array.from({ length: Number(process.env.REIHEN ?? 3) }, reihe));
await browser.close();
server.close();
if (fehler.length) {
  console.error(fehler.join('\n'));
  process.exit(1);
}
