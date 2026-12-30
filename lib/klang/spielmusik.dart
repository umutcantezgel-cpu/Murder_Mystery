import 'package:flutter/widgets.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show musikZweispurig;

import '../ermittlung/gemeinsam/runde.dart';
import 'klang.dart';
import 'regie.dart';

/// Was in den Spielteilen außerhalb der Akten läuft, je Adresse der Seite. Ohne Eintrag bleibt
/// es bei der Titelmusik. Wo lange geknobelt wird, setzt die Musik zwischendurch aus und kommt
/// mit einem anderen Stück wieder; wo am Tisch geredet wird, ist sie leiser.
const Map<String, Klangbild> spielKlang = {
  '/puppenhaus': _puppenhaus,
  '/puppenhaus/runde': _puppenhaus,
  '/kabinett': Klangbild(musik: 'spiel_kabinett', pegel: 0.75, atmosphaere: 'atmo_buero', pausen: true, wechsel: ['raetsel', 'raetsel_3']),
  '/zeitung': Klangbild(musik: 'spiel_zeitung', pegel: 0.65, atmosphaere: 'atmo_morgen', pausen: true, wechsel: ['raetsel_2']),
  '/alibi': _alibi,
  '/alibi/runde': _alibi,
  '/augenzeuge': _augenzeuge,
  '/augenzeuge/runde': _augenzeuge,
  '/geruecht': _geruecht,
  '/geruecht/runde': _geruecht,
  '/maulwurf': _maulwurf,
  '/maulwurf/runde': _maulwurf,
  '/gesucht': _gesucht,
  '/gesucht/runde': _gesucht,
  gesuchtAnDerStirn: Klangbild(musik: 'spiel_gesucht', zweispurig: true, pegel: 0.26, spannung: 0.4, atmosphaere: null),
  // Die Kormoran: am Tag an Deck, abends im Speisesaal. Da wird gelesen und nachgedacht, darum leise.
  '/passagiere': Klangbild(musik: 'spiel_passagiere', pegel: 0.6, atmosphaere: 'atmo_dampfer', pausen: true, wechsel: ['raetsel_2']),
  passagiereAmTisch: Klangbild(musik: 'spiel_passagiere_abend', zweispurig: true, pegel: 0.45, atmosphaere: 'atmo_dampfersaal', pausen: true),
  passagiereImSturm: Klangbild(musik: 'spiel_passagiere_abend', zweispurig: true, pegel: 0.45, atmosphaere: 'atmo_dampfersturm', pausen: true),
  passagiereImNebel: Klangbild(musik: 'spiel_passagiere_abend', zweispurig: true, pegel: 0.4, atmosphaere: 'atmo_dampfernebel', pausen: true),
  // Quer durch Europa: das Dienstzimmer am Bahnhof, die Straßen, der Speisewagen und der Bahnsteig, wenn es ernst wird.
  '/elstern': Klangbild(musik: 'spiel_elstern', zweispurig: true, pegel: 0.55, atmosphaere: 'atmo_bahnhof', pausen: true, wechsel: ['raetsel_2']),
  elsternInDerStadt: Klangbild(musik: 'spiel_elstern', zweispurig: true, pegel: 0.45, atmosphaere: 'atmo_altstadt', pausen: true, wechsel: ['raetsel_3', 'spiel_zeitung']),
  elsternImZug: Klangbild(musik: 'spiel_elstern_abteil', pegel: 0.45, atmosphaere: 'atmo_zug', pausen: true),
  elsternAufDemSchiff: Klangbild(musik: 'spiel_elstern_abteil', pegel: 0.45, atmosphaere: 'atmo_dampfer', pausen: true),
  elsternAmGleis: Klangbild(musik: 'spiel_elstern', zweispurig: true, pegel: 0.55, spannung: 0.7, atmosphaere: 'atmo_bahnsteig'),
  // Eine Nacht über ganz Europa. Am Brett tippt der Telegraf mit, sobald das Netz enger wird; eingeschneit ist alles gut.
  '/vogelfrei': Klangbild(musik: 'spiel_vogelfrei', zweispurig: true, pegel: 0.55, atmosphaere: 'atmo_bahnhof', pausen: true, wechsel: ['raetsel_2']),
  '/vogelfrei/runde': Klangbild(musik: 'spiel_vogelfrei', zweispurig: true, pegel: 0.5, atmosphaere: 'atmo_salon', pausen: true),
  vogelAmBrett: Klangbild(musik: 'spiel_vogelfrei', zweispurig: true, pegel: 0.45, atmosphaere: 'atmo_salon', pausen: true),
  vogelImWartesaal: Klangbild(musik: 'spiel_wartesaal', pegel: 0.5, atmosphaere: 'atmo_schneezug', pausen: true),
  // „Einbruch rückwärts“: Oma strickt am Funkgerät. Im Haus läuft ihr Küchenlied von hinten nach vorn, und je lauter man ist,
  // desto mehr spielen mit. Sitzt jemand aufrecht im Bett, ist alles still.
  '/rueckwaerts': _omakueche,
  '/rueckwaerts/runde': _omakueche,
  rueckwaertsInDerKueche: _omakueche,
  rueckwaertsImHaus: Klangbild(musik: 'spiel_rueckwaerts', zweispurig: true, pegel: 0.42, atmosphaere: 'atmo_schlafhaus'),
  rueckwaertsWach: Klangbild(musik: null, atmosphaere: null, blende: _hurtig),
  // „Der Butler war’s!“: Im Dienst läuft das ganze Haus, mit jedem „Schneller!“ ein wenig mehr. Danach poliert jemand das Silber.
  // „Der Fehdehandschuh“: Bis es eine eigene Fechtmusik gibt, leiht sich der Saal das Klingelbrett.
  '/handschuh': Klangbild(musik: 'spiel_butler', pegel: 0.5, atmosphaere: 'atmo_salon', pausen: true, wechsel: ['raetsel_2']),
  '/butler/runde': Klangbild(musik: 'spiel_butler', pegel: 0.55, atmosphaere: 'atmo_salon', wechsel: ['raetsel_2']),
  '/butler': Klangbild(musik: 'spiel_butler', pegel: 0.55, atmosphaere: 'atmo_salon', pausen: true, wechsel: ['raetsel_2']),
  'butler:dienst1': Klangbild(musik: 'spiel_butler_1', pegel: 0.6, atmosphaere: null, blende: _hurtig),
  'butler:dienst2': Klangbild(musik: 'spiel_butler_2', pegel: 0.6, atmosphaere: null, blende: _hurtig),
  'butler:dienst3': Klangbild(musik: 'spiel_butler_3', pegel: 0.6, atmosphaere: null, blende: _hurtig),
  'butler:dienst4': Klangbild(musik: 'spiel_butler_4', pegel: 0.6, atmosphaere: null, blende: _hurtig),
  butlerStille: Klangbild(musik: null, atmosphaere: 'atmo_salon', blende: _hurtig),
  // Nachts um drei an der Rezeption: ruhige Stücke mit langen Pausen.
  '/hotel': _hotel,
  '/hotel/runde': _hotel,
  '/kabinett/runde': _wette,
  '/bunterabend': Klangbild(musik: 'spiel_bunt', pegel: 0.7, atmosphaere: null),
  '/buehne': Klangbild(musik: 'spiel_bunt', pegel: 0.55, atmosphaere: null),
  '/generalprobe': Klangbild(musik: 'spiel_bunt', pegel: 0.6, atmosphaere: null),
  bunteAnsage: Klangbild(musik: 'spiel_bunt_ansage', pegel: 0.7, atmosphaere: null),
  bunteKulisse: Klangbild(musik: 'spiel_bunt_hinten', pegel: 0.6, atmosphaere: null),
  '/auf-sendung': _sendung,
  '/auf-sendung/runde': _sendung,
  '/ohrenzeuge': Klangbild(musik: 'spiel_ohr', pegel: 0.8, atmosphaere: null),
  '/peilwagen': Klangbild(musik: 'spiel_peilwagen', pegel: 0.8, atmosphaere: null),
  '/peilwagen/jagd': _jagd,
  '/peilwagen/jagd/runde': _jagd,
  '/unruh': _unruh,
  '/unruh/handbuch': _unruh,
  '/unruh/runde': _unruh,
  unruhAmSchrank: Klangbild(musik: 'spiel_unruh', zweispurig: true, pegel: 0.32, atmosphaere: null),
  '/gemeinsam': Klangbild(musik: 'spiel_runde', pegel: 0.6, atmosphaere: 'atmo_buero'),
  // Das Hinterzimmer: Ofen, Uhr und Leute, die reden.
  // Erst spielt nur das Radio neben dem Kachelofen, später sitzt die Kapelle mit im Zimmer ([Musikregie.spieldruck]).
  '/stammrunde': Klangbild(musik: 'spiel_stammrunde', zweispurig: true, pegel: 0.5, atmosphaere: 'atmo_salon', pausen: true),
  // Morgens an der Bürowand; ein eigenes Stück kommt noch.
  '/heute': Klangbild(musik: 'spiel_kalender', pegel: 0.42, pausen: true, wechsel: ['spiel_buero'], atmosphaere: 'atmo_buero'),
  // Der Weg durch den Regen vor dem ersten Kapitel.
  auftaktImRegen: Klangbild(musik: 'geschichte_auftakt', pegel: 0.7, atmosphaere: 'atmo_altstadt_regen'),
  '/kasse': Klangbild(musik: 'spiel_kasse', pegel: 0.6, atmosphaere: null),
  // Einlass und Gespräche; sobald der Film läuft, spielt nur noch, wer am Klavier sitzt.
  '/stummfilm': Klangbild(musik: 'spiel_kino', pegel: 0.5, atmosphaere: null),
};

/// Kein Ort, sondern ein Augenblick im bunten Abend: Jemand steht vor dem Vorhang und redet.
const bunteAnsage = 'bunterabend:ansage';

/// Hinter dem Vorhang, wo jemand allein durch das Theater schleicht und am Ende alle reden.
const bunteKulisse = 'bunterabend:kulisse';

/// Der Auftakt der großen Geschichte: allein im Regen, mit einem Karton im Arm.
const auftaktImRegen = 'geschichte:auftakt';

/// Die Ankunft in einem Fall: sein eigenes Stück, dessen zweite Spur mit [weit] (0 bis 1) dazukommt.
Klangbild ankunftKlang(String reihe, String atmosphaere, double weit) => Klangbild(musik: reihe, zweispurig: musikZweispurig.contains(reihe), pegel: 0.6, spannung: 0.5 * weit, atmosphaere: atmosphaere, ortGilt: true);

/// Im Haus Unruh, solange die Uhr läuft: ganz leise, denn alle müssen reden. Wie weit die Zeit
/// drängt, sagt [Musikregie.spieldruck].
const unruhAmSchrank = 'unruh:schrank';

/// „Gesucht!“, solange jemand das Handy an der Stirn hat: leise, denn alle rufen durcheinander. Die Uhr in der zweiten
/// Spur wird zum Schluss hin lauter ([Musikregie.spieldruck]).
const gesuchtAnDerStirn = 'gesucht:stirn';

/// „Blinde Passagiere“, abends am Kapitänstisch, je nach Wetter. Die zweite Spur kommt dazu, wenn die Kapitänin kaum
/// noch Geduld hat ([Musikregie.spieldruck]).
const passagiereAmTisch = 'passagiere:tisch', passagiereImSturm = 'passagiere:sturm', passagiereImNebel = 'passagiere:nebel';

/// „Einbruch rückwärts“: Omas Küche, das schlafende Haus, dessen zweite Spur mit dem Lärm wächst ([Musikregie.spieldruck]),
/// und der Augenblick, in dem es nicht mehr schläft.
const rueckwaertsInDerKueche = 'rueckwaerts:kueche', rueckwaertsImHaus = 'rueckwaerts:haus', rueckwaertsWach = 'rueckwaerts:wach';

/// „Die Elstern“: unterwegs in einer Stadt, im Zug, auf dem Schiff und am Gleis, wo es auf Minuten ankommt.
const elsternInDerStadt = 'elstern:stadt', elsternImZug = 'elstern:zug', elsternAufDemSchiff = 'elstern:schiff', elsternAmGleis = 'elstern:gleis';

/// „Der Butler war’s!“: sobald es klingelt.
const butlerImDienst = ['butler:dienst1', 'butler:dienst2', 'butler:dienst3', 'butler:dienst4'], butlerStille = 'butler:stille';
const _hurtig = Duration(milliseconds: 420);

/// Holt die Musik zu [ort] schon, damit sie gleich ohne Lücke übernimmt.
void legeVor(String ort) {
  if (spielKlang[ort]?.musik case final stueck?) Klang.instanz.musikVorlegen(stueck);
}

/// „Vogelfrei“: am Brett (die zweite Spur wächst mit jeder Nacht) und im eingeschneiten Wartesaal.
const vogelAmBrett = 'vogelfrei:brett', vogelImWartesaal = 'vogelfrei:wartesaal';

const _omakueche = Klangbild(musik: 'spiel_friedel', pegel: 0.55, atmosphaere: 'atmo_omakueche', pausen: true, wechsel: ['raetsel_2']);
const _puppenhaus = Klangbild(musik: 'spiel_puppenhaus', pegel: 0.75, atmosphaere: 'atmo_salon', pausen: true, wechsel: ['raetsel_2', 'raetsel_3']);
const _alibi = Klangbild(musik: 'spiel_alibi', pegel: 0.6, atmosphaere: null);
const _augenzeuge = Klangbild(musik: 'spiel_augenzeuge', pegel: 0.65, atmosphaere: null);
const _hotel = Klangbild(musik: 'spiel_hotel', pegel: 0.55, atmosphaere: 'atmo_salon', pausen: true, wechsel: ['raetsel_2']);
const _gesucht = Klangbild(musik: 'spiel_gesucht', zweispurig: true, pegel: 0.6, atmosphaere: null);
const _geruecht = Klangbild(musik: 'spiel_geruecht', pegel: 0.55, atmosphaere: null);
/// Hier wird geflüstert und gestritten: leise, mit Pausen. Mit jedem Hügel gräbt die zweite Spur näher
/// ([Musikregie.spieldruck]).
const _maulwurf = Klangbild(musik: 'spiel_maulwurf', zweispurig: true, pegel: 0.45, atmosphaere: 'atmo_buero', pausen: true);
const _wette = Klangbild(musik: 'spiel_wette', pegel: 0.65, atmosphaere: null);
const _sendung = Klangbild(musik: 'spiel_sendung', pegel: 0.75, atmosphaere: null);
const _unruh = Klangbild(musik: 'spiel_unruh', zweispurig: true, pegel: 0.7, atmosphaere: null);
const _jagd = Klangbild(musik: 'spiel_jagd', zweispurig: true, pegel: 0.75, atmosphaere: null);

/// Lässt die Musik zu [ort] (Schlüssel aus [spielKlang]) laufen, solange [child] zu sehen ist.
///
/// Sitzen mehrere mit eigenen Geräten zusammen, spielt nur das der Person, die eingeladen hat:
/// Fünf Handys mit derselben Musik an einem Tisch laufen nie im Takt. Wer weit weg sitzt,
/// schaltet sie mit [Musikregie.gastHoert] bei sich ein.
class SpielMusik extends StatefulWidget {
  const SpielMusik({super.key, required this.ort, required this.child});

  /// Dasselbe, aber ohne Umweg, wenn zu [ort] nichts Eigenes läuft.
  static Widget um(String ort, Widget child) => spielKlang.containsKey(ort) ? SpielMusik(ort: ort, child: child) : child;

  final String ort;
  final Widget child;

  @override
  State<SpielMusik> createState() => _SpielMusikState();
}

class _SpielMusikState extends State<SpielMusik> {
  static bool _zuGast(String ort) => switch (Ermittlungsrunde.laufend.value) {
    final r? => !r.fuehrtKlang && (ort.endsWith('/runde') || ort == '/gemeinsam' || ort.contains('bunterabend') || ort.startsWith('rueckwaerts:') || ort == unruhAmSchrank || ort.startsWith('butler:') && r.kapitel?.id == RundenKapitel.butler),
    null => false,
  };

  void _folge() {
    final r = Musikregie.instanz;
    r.spielteil(this, _zuGast(widget.ort) && !r.gastHoert.value ? klangStill : spielKlang[widget.ort]);
  }

  @override
  void initState() {
    super.initState();
    _folge();
    // `/auf-sendung/runde` liegt in `lib/auf_sendung`.
    Klang.instanz.halteBereit(widget.ort.split(RegExp('[/:]')).firstWhere((t) => t.isNotEmpty).replaceAll('-', '_'));
    Ermittlungsrunde.laufend.addListener(_folge);
    Musikregie.instanz.gastHoert.addListener(_folge);
  }

  @override
  void didUpdateWidget(SpielMusik alt) {
    super.didUpdateWidget(alt);
    if (alt.ort != widget.ort) _folge();
  }

  @override
  void dispose() {
    Ermittlungsrunde.laufend.removeListener(_folge);
    Musikregie.instanz.gastHoert.removeListener(_folge);
    Musikregie.instanz.spielteil(this, null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
