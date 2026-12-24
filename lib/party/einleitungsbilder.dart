import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'daten.dart';
import 'diashow_ansicht.dart';

/// Die Einleitung als Bilder aus der Spielwelt, für Akten ohne eigene Diashow
/// (`content/welt/<akte>/diashow.json`): Ihr Text ist dafür zu lang und steht fest.
/// Zu jedem Abschnitt gehört ein Bild; bei einem Rückblick stehen die Personen
/// dort, wo es geschah.
///
/// Die Regie steht hier und nicht bei den Inhalten der Akte: Sie trägt keinen
/// Text und gehört nicht in deren Prüfsumme. Kein Bild gibt einen Hinweis (R15):
/// Die Kamera schaut nie an einen Ort, an dem etwas zu finden ist ([diaSperren]),
/// außer an den des Rückblicks, und es stehen nur Personen da, die der Text nennt.
/// Wächter: `test/party_widgets/einleitungsbilder_test.dart`.

Dia _dia(String baustein, String ort, double zoom, DiaFahrt fahrt, [List<String> wer = const [], DiaStimmung stimmung = DiaStimmung.feier]) =>
    Dia(baustein: 'intro.$baustein', kamera: DiaKamera(ort: ort, zoom: zoom, fahrt: fahrt), figuren: wer, stimmung: stimmung);

/// Ein Rückblick auf den Abend: sepiagetönt, nah bei denen, die ihn erlebten. [dazu] steht nur im
/// Bild, wenn die Person des Rückblicks am Tisch sitzt: Sonst nennt der Text dort „einen Gast“.
List<Dia> _frueher(String lacher, String ort, List<String> wer, {List<String> dazu = const []}) => [
  for (final (fassung, leute) in dazu.isEmpty ? [('', wer)] : [('.besetzt', [...wer, ...dazu]), ('.npc', wer)])
    _dia('lacher.lacher_$lacher$fassung', ort, 1.8, DiaFahrt.heran, leute, DiaStimmung.rueckblick),
];

final Map<String, List<Dia>> _akten = {
  'gewoelbe': [
    _dia('start', 'vor_torhaus', 1.2, DiaFahrt.schwenk),
    ..._frueher('ruestung', 'an_kunibert', ['jonas', 'burgwart']),
    ..._frueher('verlaufen', 'an_der_dritten_zinne', ['merle'], dazu: ['jonas']),
    ..._frueher('kamin', 'am_kamin', ['adnan'], dazu: ['jonas']),
    ..._frueher('feuerloescher', 'am_kamin', ['diyar'], dazu: ['adnan']),
    _dia('auftrag', 'geburtstagsplatz', 1.65, DiaFahrt.heran, ['burgwart'], DiaStimmung.notlicht),
  ],
  'ravensmoor': [
    _dia('start', 'an_der_statue', 1.2, DiaFahrt.schwenk),
    _dia('auftrag', 'vor_dem_portal', 1.65, DiaFahrt.heran, ['butler'], DiaStimmung.notlicht),
  ],
  'nachtexpress': [
    _dia('start', 'am_gelaender', 1.2, DiaFahrt.schwenk),
    ..._frueher('klavier', 'neben_dem_klavier', ['singer']),
    ..._frueher('laterne', 'im_gepaeckwagen', ['conductor']),
    ..._frueher('reisebuch', 'beim_sitzplatz', ['student']),
    _dia('auftrag', 'am_speisetisch', 1.65, DiaFahrt.heran, ['conductor']),
  ],
  'blue_palm': [
    _dia('start', 'am_pool_west', 1.2, DiaFahrt.schwenk),
    ..._frueher('flamingo', 'im_foyer', ['gus']),
    ..._frueher('interview', 'am_lounge_tisch', ['marcy', 'viv']),
    ..._frueher('jukebox', 'an_der_jukebox', ['toby', 'sol']),
    _dia('auftrag', 'an_der_vermittlung', 1.65, DiaFahrt.heran, ['toby']),
  ],
};

final _shows = {for (final MapEntry(key: fall, value: dias) in _akten.entries) fall: Diashow.ausBildern(fall, dias)};

/// Die Bilder zur Einleitung der Akte [fall]; `null` bei Akten mit eigener Diashow.
Diashow? einleitungsbilder(String fall) => _shows[fall];

/// Das Bild zum Baustein [kennung], ohne Rand für eine ganze Seite; `null` ohne Regie.
Widget? einleitungsbild(PartyDaten daten, String kennung, {String? detektiv}) {
  final show = einleitungsbilder(daten.fall), nr = show?.nrFuer(kennung);
  if (show == null || nr == null) return null;
  return DiashowAnsicht(key: const ValueKey('einleitung-bild'), daten: daten, show: show, nr: nr, abzug: false, detektiv: detektiv);
}
