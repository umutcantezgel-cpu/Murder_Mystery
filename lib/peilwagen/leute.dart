import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ohrenzeuge/poldi.dart' show Poldi;

/// Wie die Leute in der Landstraße aussehen.
const _looks = <String, LookDef>{
  'vrba': LookDef(coat: '#3d5a80', skin: '#e2b290', hair: '#6d4a34', hat: 'cap', build: 'broad', gender: 'w', clothing: 'Blaue Lederjacke, Schal', feature: 'Lachfalten, kräftiges Kinn'),
  'sperl': LookDef(coat: '#6c6a5c', skin: '#e6c2a6', hair: '#4a4038', hat: 'fedora', build: 'slim', gender: 'm', clothing: 'Grauer Regenmantel, Krawatte', feature: 'Runde Brille, glatt rasiert, Bleistift hinter dem Ohr'),
  'bertl': LookDef(coat: '#a8542f', skin: '#eec6a6', hair: '#b06a2c', build: 'child', gender: 'm', clothing: 'Roter Pullover', feature: 'Sommersprossen, Zahnlücke'),
  'mutter': LookDef(coat: '#7a8f6a', skin: '#ecc4a4', hair: '#a5622c', hat: 'kopftuch', build: 'normal', outfit: 'dress', gender: 'w', clothing: 'Schürze', feature: 'Müde Augen'),
  'kielmann': LookDef(coat: '#7b2f4f', skin: '#efcfb8', hair: '#e8e2da', hat: 'bun', build: 'slim', outfit: 'dress', gender: 'w', clothing: 'Weinrotes Samtkleid, Perlenkette', feature: 'Sehr gerade Haltung, Perlenohrringe'),
  'toth': LookDef(coat: '#e9e2d2', skin: '#e4b494', hair: '#3a2a20', hat: 'cap', build: 'broad', gender: 'm', clothing: 'Weiße Bäckerjacke', feature: 'Buschiger Schnurrbart, Mehl auf der Nase'),
  'marek': LookDef(coat: '#2f4a5f', skin: '#e8c4aa', hair: '#8d8580', build: 'slim', gender: 'w', clothing: 'Dunkelblaue Strickjacke, weiße Bluse', feature: 'Kurzes graues Haar, Kopfhörer um den Hals'),
  'emil': LookDef(coat: '#8a6a3c', skin: '#e2b090', hair: '#cfc8bf', build: 'broad', gender: 'm', clothing: 'Hausjacke, Hosenträger', feature: 'Halbglatze, weißer Schnurrbart'),
  'hanna': LookDef(coat: '#8c5a2e', skin: '#e0ac8a', hair: '#8c2f2a', build: 'normal', gender: 'w', clothing: 'Viel zu große Herrenjacke', feature: 'Rote Locken, große Ohrringe'),
  'novotny': LookDef(coat: '#3f4a3a', skin: '#e6bea0', hair: '#b9b2a8', build: 'tall', gender: 'm', clothing: 'Dunkelgrüne Weste, Hemdsärmel', feature: 'Dunkle Brille, glatt rasiert'),
  'jolan': LookDef(coat: '#31525a', skin: '#d8a27c', hair: '#2c211c', hat: 'beret', build: 'normal', gender: 'w', clothing: 'Dicker Seemannspullover', feature: 'Wettergegerbt, dunkler Zopf'),
  'zahl': LookDef(coat: '#23262c', skin: '#e8cdb8', hair: '#d8c078', hat: 'cloche', build: 'slim', outfit: 'dress', gender: 'w', clothing: 'Schwarzes Kostüm', feature: 'Dunkler Lippenstift'),
  'kral': LookDef(coat: '#4a5a86', skin: '#e4b492', hair: '#6a4526', hat: 'cap', build: 'slim', gender: 'm', clothing: 'Blaue Arbeitsjacke', feature: 'Jung, große Augen, Ölfleck auf der Wange'),
  'edith': LookDef(coat: '#c08a3e', skin: '#f0cbb0', hair: '#5a3624', build: 'slim', outfit: 'dress', gender: 'w', clothing: 'Senfgelbe Strickweste, Kragen', feature: 'Kurze Locken, Kopfhörer'),
  'agathe': LookDef(coat: '#dfe6ea', skin: '#e8bea0', hair: '#7a5436', hat: 'kopftuch', headColor: '#f4f6f7', build: 'normal', outfit: 'dress', gender: 'w', clothing: 'Weiße Schwesterntracht', feature: 'Lachfalten, müde Augen'),
  'chef': LookDef(coat: '#3a3230', skin: '#d8a684', hair: '#241c18', hat: 'fedora', build: 'broad', gender: 'm', clothing: 'Dunkler Mantel, hochgeschlagener Kragen', feature: 'Kantiges Kinn, Stoppelbart'),
  'zinner': LookDef(coat: '#2c3444', skin: '#e4b89c', hair: '#c9c4bc', build: 'broad', gender: 'm', clothing: 'Dreiteiler, Fliege, Tintenfleck', feature: 'Halbglatze, Zwicker, Backenbart'),
  'pokorny': LookDef(coat: '#7d4a78', skin: '#e8c0a2', hair: '#1f1a1c', build: 'small', gender: 'm', clothing: 'Lila Anzug, Einstecktuch', feature: 'Pomadisiertes Haar, dünner Schnurrbart'),
  'ferdl': LookDef(coat: '#4f7396', skin: '#e9c0a0', hair: '#8a5a2c', build: 'slim', gender: 'm', clothing: 'Blauer Pullunder, Hemdsärmel', feature: 'Sommersprossen, jung, glatt rasiert'),
  'poldi': Poldi.look,
  'mann1': LookDef(coat: '#5c6b4a', skin: '#e0b08c', hair: '#5a4a3a', build: 'broad', gender: 'm', clothing: 'Morgenmantel', feature: 'Zerzaustes Haar, Stoppelbart'),
  'mann2': LookDef(coat: '#6a4a3a', skin: '#dba888', hair: '#8a8278', hat: 'cap', build: 'normal', gender: 'm', clothing: 'Strickweste', feature: 'Schnurrbart, Brille'),
  'mann3': LookDef(coat: '#4a4f58', skin: '#e2b496', hair: '#3a322c', build: 'broad', gender: 'm', clothing: 'Hauswartskittel, Schlüsselbund', feature: 'Buschige Augenbrauen, Schnurrbart'),
  'mann4': LookDef(coat: '#8a8458', skin: '#ecc4a4', hair: '#c08a4a', build: 'slim', gender: 'm', clothing: 'Pullunder, zerknittertes Hemd', feature: 'Jung, runde Brille'),
  'frau1': LookDef(coat: '#a4566a', skin: '#e8bc9c', hair: '#4a342a', hat: 'kopftuch', build: 'broad', outfit: 'dress', gender: 'w', clothing: 'Geblümter Schlafrock', feature: 'Lockenwickler, Lachfalten'),
  'frau2': LookDef(coat: '#566a8c', skin: '#eccab0', hair: '#bdb4aa', hat: 'bun', build: 'small', outfit: 'dress', gender: 'w', clothing: 'Häkeltuch über den Schultern', feature: 'Runde Brille'),
  'frau3': LookDef(coat: '#6a8a5c', skin: '#e4b696', hair: '#7a4a2a', build: 'normal', outfit: 'dress', gender: 'w', clothing: 'Grüne Strickjacke', feature: 'Kurze Locken'),
  'frau4': LookDef(coat: '#3c3f66', skin: '#e6c0a4', hair: '#2a2430', hat: 'beret', build: 'slim', gender: 'w', clothing: 'Dunkelblauer Wintermantel', feature: 'Schal, helle Augen'),
};

LookDef aussehen(String wer) => _looks[wer] ?? _looks['mann2']!;
bool hatGesicht(String wer) => _looks.containsKey(wer);
