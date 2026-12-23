// Das Zeichen von Mordakte (Lupe über dem Fingerabdruck) als SVG, die eine Quelle für alle
// App-Icons, Startbilder und Store-Grafiken. Farben aus `lib/stil/tokens.dart` (MRoh).
// Grundfläche 1024 × 1024. Das Motiv liegt im sicheren Kreis des Android-Icons (Radius 313).

export const farben = {
  grund: '#0D0C11',
  nachtOben: '#1D1727',
  blatt: '#F2EBDD',
  blattSchatten: '#D9CDB5',
  stempelRot: '#A3242F',
  messingHell: '#F3D58C',
  messingMitte: '#C99A3E',
  messingDunkel: '#7A5414',
  leder: '#2B1A17',
  lederHell: '#5A382C',
};

// Lage der Linse; der Griff zeigt nach rechts unten.
const mitte = { x: 452, y: 446 };
const linse = 176;
const fassung = 40;

/// Rillen des Abdrucks: Bögen um einen leicht versetzten Kern, je Rille zwei bis drei Lücken.
/// Die Lücken stehen fest in der Liste, damit das Zeichen bei jedem Lauf gleich aussieht.
function rillen() {
  const luecken = [
    [[250, 300]],
    [[70, 110], [215, 235]],
    [[340, 362], [150, 172]],
    [[95, 112], [262, 284]],
    [[20, 40], [190, 208], [300, 312]],
    [[118, 134], [232, 252]],
  ];
  const teile = [];
  luecken.forEach((liste, i) => {
    const rx = 13 + i * 21;
    const ry = 18 + i * 25.5;
    const cy = mitte.y + 8 - i * 1.5;
    const punkt = (grad) => {
      const w = (grad * Math.PI) / 180;
      return `${(mitte.x + rx * Math.cos(w)).toFixed(1)} ${(cy + ry * Math.sin(w)).toFixed(1)}`;
    };
    const sortiert = liste.map(([a, b]) => [a % 360, b > 360 ? b - 360 : b]).sort((a, b) => a[0] - b[0]);
    sortiert.forEach(([, ende], j) => {
      const naechste = sortiert[(j + 1) % sortiert.length][0];
      const bis = naechste <= ende ? naechste + 360 : naechste;
      teile.push(`M ${punkt(ende)} A ${rx} ${ry} 0 ${bis - ende > 180 ? 1 : 0} 1 ${punkt(bis)}`);
    });
  });
  return teile.join(' ');
}

const abdruck = (farbe) => `<path d="${rillen()}" fill="none" stroke="${farbe}" stroke-width="11.5" stroke-linecap="round"/>`;

/// Lupe in Farbe: Messingfassung, Papier in der Linse, roter Abdruck, Ledergriff.
function lupeFarbig() {
  const { x, y } = mitte;
  return `
  <g transform="rotate(45 ${x} ${y})">
    <rect x="${x + linse + 18}" y="${y - 25}" width="62" height="50" rx="7" fill="url(#zwinge)"/>
    <rect x="${x + linse + 68}" y="${y - 31}" width="158" height="62" rx="31" fill="url(#griff)"/>
    <rect x="${x + linse + 86}" y="${y - 19}" width="118" height="9" rx="4.5" fill="#FFFFFF" opacity="0.16"/>
  </g>
  <circle cx="${x}" cy="${y}" r="${linse + fassung / 2}" fill="url(#fassung)"/>
  <circle cx="${x}" cy="${y}" r="${linse + fassung / 2 - 3}" fill="none" stroke="${farben.messingHell}" stroke-width="3" opacity="0.8"/>
  <circle cx="${x}" cy="${y}" r="${linse - 9}" fill="${farben.messingDunkel}"/>
  <circle cx="${x}" cy="${y}" r="${linse - 15}" fill="url(#papier)"/>
  ${abdruck(farben.stempelRot)}
  <path d="M ${x - 132} ${y - 34} A 137 137 0 0 1 ${x - 34} ${y - 132}" fill="none" stroke="#FFFFFF" stroke-width="17" stroke-linecap="round" opacity="0.75"/>`;
}

/// Dieselbe Form in einer Farbe, die Linse bleibt offen (Android „monochrom“, iOS „getönt“).
export function lupeEinfarbig(farbe = '#FFFFFF') {
  const { x, y } = mitte;
  return `
  <g transform="rotate(45 ${x} ${y})">
    <rect x="${x + linse + 12}" y="${y - 31}" width="214" height="62" rx="31" fill="${farbe}"/>
  </g>
  <circle cx="${x}" cy="${y}" r="${linse}" fill="none" stroke="${farbe}" stroke-width="30"/>
  ${abdruck(farbe)}`;
}

const verlaeufe = `
  <linearGradient id="fassung" x1="0.1" y1="0" x2="0.9" y2="1">
    <stop offset="0" stop-color="${farben.messingHell}"/><stop offset="0.45" stop-color="${farben.messingMitte}"/><stop offset="1" stop-color="${farben.messingDunkel}"/>
  </linearGradient>
  <linearGradient id="zwinge" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="${farben.messingHell}"/><stop offset="0.5" stop-color="${farben.messingMitte}"/><stop offset="1" stop-color="${farben.messingDunkel}"/>
  </linearGradient>
  <linearGradient id="griff" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#84523E"/><stop offset="0.55" stop-color="${farben.lederHell}"/><stop offset="1" stop-color="${farben.leder}"/>
  </linearGradient>
  <radialGradient id="papier" cx="0.4" cy="0.35" r="0.75">
    <stop offset="0" stop-color="#FBF7EE"/><stop offset="0.7" stop-color="${farben.blatt}"/><stop offset="1" stop-color="${farben.blattSchatten}"/>
  </radialGradient>
  <radialGradient id="nacht" cx="0.46" cy="0.4" r="0.8">
    <stop offset="0" stop-color="#3B2C45"/><stop offset="0.45" stop-color="${farben.nachtOben}"/><stop offset="1" stop-color="${farben.grund}"/>
  </radialGradient>
  <linearGradient id="kegel" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#F6C77E" stop-opacity="0.34"/><stop offset="1" stop-color="#F6C77E" stop-opacity="0.03"/>
  </linearGradient>
  <filter id="weich" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="16"/></filter>
  <filter id="schatten" x="-30%" y="-30%" width="160%" height="160%"><feDropShadow dx="0" dy="14" stdDeviation="16" flood-color="#000000" flood-opacity="0.55"/></filter>`;

const svg = (inhalt) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><defs>${verlaeufe}</defs>${inhalt}</svg>`;

const hintergrund = `
  <rect width="1024" height="1024" fill="url(#nacht)"/>
  <path d="M 404 -40 L 560 -40 L 900 1064 L 64 1064 Z" fill="url(#kegel)" filter="url(#weich)"/>`;

const vergroessert = (inhalt, faktor) => `<g transform="translate(512 512) scale(${faktor}) translate(-512 -512)">${inhalt}</g>`;

/// Volles Quadrat (iOS, Play, altes Android-Icon, Web).
export const voll = () => svg(`${hintergrund}${vergroessert(`<g filter="url(#schatten)">${lupeFarbig()}</g>`, 1.42)}`);
/// Ebenen des Android-Icons: Das System schneidet selbst zu, sichtbar bleiben 72 von 108 dp.
export const ebeneHinten = () => svg(hintergrund);
export const ebeneVorn = () => svg(`<g filter="url(#schatten)">${lupeFarbig()}</g>`);
export const ebeneMonochrom = () => svg(lupeEinfarbig());
/// iOS 18: dunkel (nur das Motiv, der Grund kommt vom System) und getönt (Graustufen auf Schwarz).
export const iosDunkel = () => svg(vergroessert(lupeFarbig(), 1.42));
export const iosGetoent = () => svg(`<rect width="1024" height="1024" fill="#000000"/>${vergroessert(lupeEinfarbig('#F2F2F2'), 1.42)}`);
/// Motiv ohne Grund für Startbild und Store-Grafiken.
export const motiv = () => svg(vergroessert(`<g filter="url(#schatten)">${lupeFarbig()}</g>`, 1.42));
