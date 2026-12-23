// Das Zeichen von Mordakte als SVG, die eine Quelle für alle App-Symbole, Startbilder und Store-Grafiken:
// eine Figur mit Hut, zur Hälfte Schattenriss auf Rot, zur Hälfte ein Gesicht auf Papier. Die Farben stehen in
// `satz.mjs`, die Figur malt `tool/bild/zeichen_test.dart`.
// Grundfläche 1024 × 1024. Der Schnitt läuft schräg durch die Mitte wie die Balken im Spiel.
import { bild, farben as akten, papier } from './satz.mjs';

const { signal, nacht } = akten.haelfte;
export const farben = { nacht, signal, papier, papierSchatten: '#D6C9B0', schwarz: '#000000' };

const figur = await bild('tool/store/bild/figur.webp');

// Der Schnitt trifft die Mittellinie bei x = 512; je Einheit nach unten geht er um diesen Teil nach links.
const neigung = 0.2;
const schnitt = (y) => 512 - (y - 512) * neigung;
/// Links oder rechts vom Schnitt, weit über den Rand hinaus, damit auch vergrößerte Ebenen voll sind.
const seite = (rand) => `${rand},-1000 ${schnitt(-1000)},-1000 ${schnitt(2024)},2024 ${rand},2024`;

const defs = `
  <clipPath id="links"><polygon points="${seite(-1000)}"/></clipPath>
  <clipPath id="rechts"><polygon points="${seite(2024)}"/></clipPath>
  <radialGradient id="blatt" gradientUnits="userSpaceOnUse" cx="800" cy="330" r="760">
    <stop offset="0" stop-color="#FBF7EE"/><stop offset="0.45" stop-color="${papier}"/><stop offset="1" stop-color="${farben.papierSchatten}"/>
  </radialGradient>
  <filter id="schwarz" color-interpolation-filters="sRGB"><feColorMatrix values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 1 0"/></filter>
  <filter id="weiss" color-interpolation-filters="sRGB"><feColorMatrix values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0 0 0 1 0"/></filter>
  <filter id="licht" color-interpolation-filters="sRGB" x="-10%" y="-10%" width="120%" height="120%">
    <feColorMatrix type="saturate" values="1.12" result="satt"/>
    <feComponentTransfer in="satt" result="hell"><feFuncR type="linear" slope="1.2" intercept="-0.02"/><feFuncG type="linear" slope="1.2" intercept="-0.02"/><feFuncB type="linear" slope="1.2" intercept="-0.02"/></feComponentTransfer>
    <feDropShadow in="hell" dx="0" dy="6" stdDeviation="14" flood-color="#3A2A18" flood-opacity="0.45"/>
  </filter>`;

const svg = (inhalt, mehr = '') => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><defs>${defs}${mehr}</defs>${inhalt}</svg>`;
/// Der Hut reicht fast von Rand zu Rand, das Kinn sitzt über der Unterkante.
const leute = (dazu) => `<image href="${figur}" x="-389" y="-46" width="1802" height="1802" ${dazu}/>`;

const grund = `<rect x="-1000" y="-1000" width="3024" height="3024" fill="${signal}" clip-path="url(#links)"/><rect x="-1000" y="-1000" width="3024" height="3024" fill="url(#blatt)" clip-path="url(#rechts)"/>`;
const halbe = `<g clip-path="url(#links)">${leute('filter="url(#schwarz)"')}</g><g clip-path="url(#rechts)">${leute('filter="url(#licht)"')}</g>`;
/// Einfarbig im Wechsel: links steht die Figur im Leeren, rechts ist sie aus der Fläche geschnitten.
const wechsel = (flaeche) => `<g clip-path="url(#links)">${leute('filter="url(#weiss)"')}</g><g clip-path="url(#rechts)"><g mask="url(#ausgeschnitten)">${flaeche}</g></g>`;
const maske = `<mask id="ausgeschnitten" maskUnits="userSpaceOnUse" x="-1000" y="-1000" width="3024" height="3024"><rect x="-1000" y="-1000" width="3024" height="3024" fill="#FFFFFF"/>${leute('filter="url(#schwarz)"')}</mask>`;

// Android legt eine Maske über die Ebenen, sichtbar bleiben 72 von 108 dp.
const inEbene = (inhalt) => `<g transform="translate(512 512) scale(${72 / 108}) translate(-512 -512)">${inhalt}</g>`;

/// Volles Quadrat (iOS, Play, altes Android-Icon, Web, Rechner).
export const voll = () => svg(grund + halbe);
export const ebeneHinten = () => svg(inEbene(grund));
export const ebeneVorn = () => svg(inEbene(halbe));
export const ebeneMonochrom = () => svg(inEbene(wechsel('<rect x="-1000" y="-1000" width="3024" height="3024" fill="#FFFFFF"/>')), maske);
/// iOS: dunkel (der Schattenriss braucht sein Rot, das Papier wird zur Nacht) und getönt (Graustufen auf Schwarz).
export const iosDunkel = () => svg(`<rect width="1024" height="1024" fill="${nacht}"/><rect width="1024" height="1024" fill="${signal}" clip-path="url(#links)"/>${halbe}`);
export const iosGetoent = () => svg(`<rect width="1024" height="1024" fill="#000000"/>${wechsel('<rect width="1024" height="1024" fill="#F2F2F2"/>')}`, maske);
/// Das Zeichen als Scheibe, ohne Quadrat: für Startbild und Webseite.
export const motiv = () => svg(`<g clip-path="url(#scheibe)">${grund}${halbe}</g>`, `<clipPath id="scheibe"><circle cx="512" cy="512" r="500"/></clipPath>`);
