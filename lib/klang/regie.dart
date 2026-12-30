import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase, RundgangTeil;
import 'package:mordakte_klang/mordakte_klang.dart' show musikSchichten;

import '../geraet/stimmlager.dart';
import '../party/sitzung.dart';
import 'klang.dart';

/// Was der Abend gerade hergibt, soweit es alle am Tisch wissen dürfen. Die
/// Musik verrät nie mehr als der Bildschirm: keine Rolle, keinen Verdacht, das
/// Ende erst mit der Auflösung.
@immutable
class AbendLage {
  const AbendLage({required this.akte, required this.phase, this.runde = 0, this.teil, this.ende, this.allein = false});

  final String akte;
  final PartyPhase phase;
  final int runde;

  /// Langer Abend: Vorspiel (18 Uhr) oder Morgen (7 Uhr) läuft gerade.
  final RundgangTeil? teil;

  /// Kennung des Endes (`ende_meister` …), erst ab der Auflösung.
  final String? ende;

  /// Solo: Niemand am Tisch redet dazwischen, die Musik darf lauter sein.
  final bool allein;

  @override
  bool operator ==(Object other) =>
      other is AbendLage && other.akte == akte && other.phase == phase && other.runde == runde && other.teil == teil && other.ende == ende && other.allein == allein;

  @override
  int get hashCode => Object.hash(akte, phase, runde, teil, ende, allein);
}

/// Was sich zwischen zwei Meldungen des Abends ändern kann und dabei klingt.
@immutable
class Augenblick {
  const Augenblick({required this.phase, required this.runde, this.teil, this.befragung = false, this.dia, this.figur, this.notizen = 0, this.angeklagt = false, this.fund});

  final PartyPhase phase;
  final int runde;
  final RundgangTeil? teil;

  /// Der Abend führt Befragungen (Modell befragung).
  final bool befragung;

  /// Bild der laufenden Diashow, sonst `null`.
  final int? dia;

  /// Figur, die sich gerade vorstellt.
  final String? figur;

  /// Zahl der Aussagen im Notizbuch.
  final int notizen;
  final bool angeklagt;
  final Object? fund;
}

/// Musik, Spannung und Atmosphäre zu einer Lage.
@immutable
class Klangbild {
  const Klangbild({required this.musik, this.zweispurig = false, this.pegel = 1, this.spannung = 0, required this.atmosphaere, this.pausen = false, this.wechsel = const [], this.reihum = false, this.ortGilt = false, this.blende = const Duration(milliseconds: 2500)});

  final String? musik;
  final bool zweispurig;
  final double pegel, spannung;
  final String? atmosphaere;

  /// Die Atmosphäre gilt auch dort, wo die Karte aus Kulisse und Wetter eine
  /// andere wählen würde: Auf dem Fest reden die Leute, auch wenn es regnet.
  final bool ortGilt;

  /// Wie lange das vorige Stück ausklingt und dieses herankommt.
  final Duration blende;

  /// Lange Abschnitte: Die Musik setzt zwischendurch aus.
  final bool pausen;

  /// Nach jeder Pause kommt das nächste Stück an die Reihe: [musik], dann diese
  /// (einspurig), dann wieder von vorn. So klingt eine Stunde nicht nach zwei
  /// Minuten.
  final List<String> wechsel;

  /// Auch bei jedem neuen Anfang kommt das nächste Stück dran, nicht erst nach
  /// einer Pause.
  final bool reihum;
}

/// Akten mit eigener Musik: Atmosphäre des Abends und Halbtöne von D bis zum
/// Grundton des Stücks (danach richten sich die Einsätze).
const Map<String, ({String atmosphaere, int halbtoene})> akteKlang = {
  'schlosskeller': (atmosphaere: 'atmo_keller', halbtoene: -2),
  'gewoelbe': (atmosphaere: 'atmo_wind', halbtoene: 0),
  'ravensmoor': (atmosphaere: 'atmo_salon', halbtoene: -3),
  'nachtexpress': (atmosphaere: 'atmo_zug', halbtoene: 2),
  'blue_palm': (atmosphaere: 'atmo_neon', halbtoene: 4),
  'sendeschluss': (atmosphaere: 'atmo_studio', halbtoene: 3),
  'abendfrieden': (atmosphaere: 'atmo_garten', halbtoene: -5),
  'siegel': (atmosphaere: 'atmo_wueste', halbtoene: -4),
  'zartbitter': (atmosphaere: 'atmo_schokolade', halbtoene: -3),
  'maskenball': (atmosphaere: 'atmo_palazzo', halbtoene: 5),
};

/// Wo die Kurzfälle des Tages spielen. Ein neuer Fall ohne Eintrag klingt nach
/// der Detektei.
const Map<String, String> kurzfallOrt = {
  'trockener-mantel': 'atmo_regen',
  'kuckuck': 'atmo_morgen',
  'alter-atlas': 'atmo_salon',
  'eis-im-glas': 'atmo_garten',
  'regenbogen': 'atmo_garten',
  'frischer-schnee': 'atmo_wind',
  'papagei': 'atmo_salon',
  'neumond': 'atmo_garten',
  'frisch-gestrichen': 'atmo_morgen',
  'schach': 'atmo_salon',
  'licht-aus': 'atmo_keller',
  'eisbaeren': 'atmo_salon',
  'stiller-hund': 'atmo_garten',
  'ebbe': 'atmo_wind',
  'weisse-schuhe': 'atmo_morgen',
  'vollbart': 'atmo_wind',
  'klavier': 'atmo_salon',
  'kirschen': 'atmo_morgen',
  'lange-schatten': 'atmo_morgen',
  'zeitung': 'atmo_wind',
  'pauke': 'atmo_studio',
  'brille': 'atmo_wind',
  'sonnenuhr': 'atmo_garten',
  'tiefe-spuren': 'atmo_morgen',
  'stilles-tal': 'atmo_wind',
  'polarstern': 'atmo_wind',
  'kerze': 'atmo_keller',
  'nichte': 'atmo_garten',
  'hering': 'atmo_garten',
  'strickleiter': 'atmo_wind',
  'busfahrt': 'atmo_morgen',
  'stern-im-mond': 'atmo_garten',
  'seidenrosen': 'atmo_salon',
  'scherben': 'atmo_garten',
  'goldfisch': 'atmo_salon',
  'auto-im-schnee': 'atmo_wind',
  'ausgleich': 'atmo_garten',
  'ritterkoch': 'atmo_keller',
  'windstille': 'atmo_garten',
  'hahn': 'atmo_morgen',
  'weltall': 'atmo_studio',
  'herz-im-baum': 'atmo_morgen',
  'suesser-tee': 'atmo_salon',
  'schluesselloch': 'atmo_salon',
  'donner-vor-blitz': 'atmo_regen',
  'handschuhe': 'atmo_wind',
  'katze': 'atmo_morgen',
  'sonnenuntergang': 'atmo_wind',
  'zusammen-gebunden': 'atmo_salon',
  'sechste-saite': 'atmo_garten',
  'gipfelfoto': 'atmo_wind',
  'hausnummern': 'atmo_garten',
  'strauss': 'atmo_morgen',
  'tafel-am-ofen': 'atmo_keller',
  'einrad': 'atmo_garten',
  'dreibein': 'atmo_morgen',
  'wollhandschuhe': 'atmo_salon',
  'am-nordpol': 'atmo_salon',
  'zauberer-im-radio': 'atmo_salon',
  'gegen-den-strom': 'atmo_garten',
  'der-letzte': 'atmo_morgen',
  'gipsbein': 'atmo_wind',
  'zweimal-vollmond': 'atmo_garten',
  'flaches-haus': 'atmo_garten',
  'dirigent': 'atmo_studio',
  'magnet': 'atmo_morgen',
  'biene-im-schnee': 'atmo_wind',
  'zwei-schnitte': 'atmo_salon',
  'unter-wasser': 'atmo_garten',
  'ostwind': 'atmo_wind',
  'runder-turm': 'atmo_wind',
  'schwimmender-nikolaus': 'atmo_keller',
  'rohes-ei': 'atmo_morgen',
  'verschwundene-stunde': 'atmo_garten',
  'wechselgeld': 'atmo_morgen',
};

/// Detektei, Akten, Sammlung, Profil: die Titelmusik im Büro bei Nacht.
const klangDetektei = Klangbild(musik: 'detektei', atmosphaere: 'atmo_buero');

/// Gastgeräte schweigen: In einem Raum spielt nur das Gerät des Gastgebers.
const klangGast = Klangbild(musik: null, atmosphaere: null);

/// Stille in einem Spielteil ([Musikregie.spielteil]). Anders als [klangGast] endet sie, sobald man ihn verlässt.
const klangStill = Klangbild(musik: null, pegel: 0, atmosphaere: null);

/// Wie es am Ort der Akte gerade klingt. Drei Nächte ändern sich unterwegs: Der
/// Nachtexpress bleibt im Schnee stecken, am Blue Palm kommt der Hurrikan an, und im Palazzo
/// Serafin steigt das Wasser auf die dritte Stufe.
String abendOrt(String? akte, PartyPhase phase, int runde) => switch (akte) {
  'nachtexpress' when !const {PartyPhase.titel, PartyPhase.einrichtung, PartyPhase.rollen, PartyPhase.intro}.contains(phase) => 'atmo_schneezug',
  'blue_palm' when runde >= 3 && !const {PartyPhase.aufloesung, PartyPhase.ende}.contains(phase) => 'atmo_hurrikan',
  'maskenball' when runde >= 3 && !const {PartyPhase.aufloesung, PartyPhase.ende}.contains(phase) => 'atmo_hochwasser',
  _ => akteKlang[akte]?.atmosphaere ?? 'atmo_buero',
};

/// Das Klangbild einer Lage. Je später der Abend, desto mehr Spannung.
Klangbild klangbildFuer(AbendLage l) {
  final eigen = akteKlang[l.akte];
  final r = l.runde.clamp(0, 3);
  final atmo = abendOrt(l.akte, l.phase, r);
  Klangbild akte(double pegel, double spannung, {bool pausen = false}) => Klangbild(
        // Eine Akte ohne eigene Musik ermittelt zur Titelmusik.
        musik: eigen == null ? 'detektei' : l.akte,
        zweispurig: eigen != null,
        pegel: pegel,
        spannung: spannung,
        atmosphaere: atmo,
        pausen: pausen,
      );
  // Am Tisch wird geredet: die ruhige Fassung des Stücks, leise, mit Pausen, danach das Nachtstück. Wer allein
  // ermittelt, bekommt auch die Musik zum Suchen.
  Klangbild ruhig(double pegel, {bool pausen = false}) =>
      eigen == null ? akte(pegel, 0, pausen: pausen) : Klangbild(musik: '${l.akte}_ruhig', pegel: pegel, atmosphaere: atmo, pausen: pausen, wechsel: pausen ? [if (!istHandy) '${l.akte}_nacht', if (l.allein) '${l.akte}_spur'] : const []);
  Klangbild fest(String musik, double pegel) => Klangbild(musik: musik, pegel: pegel, atmosphaere: atmo);
  final ende = _gutesEnde(l.ende) ? 'aufloesung' : 'aufloesung_dunkel';
  switch (l.teil) {
    case RundgangTeil.vorspiel:
      return ruhig(0.6);
    // Die Nacht ist vorbei: Vögel in der Hecke, die Musik klingt nur nach.
    case RundgangTeil.morgen:
      return Klangbild(musik: ende, pegel: 0.4, atmosphaere: 'atmo_morgen');
    case null:
  }
  return switch (l.phase) {
    PartyPhase.titel || PartyPhase.einrichtung => klangDetektei,
    PartyPhase.rollen => ruhig(0.6, pausen: true),
    PartyPhase.intro => akte(0.8, 0.15),
    PartyPhase.gespraeche => ruhig(l.allein ? 0.75 : 0.55, pausen: true),
    PartyPhase.entscheidungen => akte(0.85, 0.15 + 0.2 * r),
    PartyPhase.gruppenwahl => akte(0.8, 0.35 + 0.2 * r),
    PartyPhase.bonus || PartyPhase.resuemee => ruhig(0.65),
    PartyPhase.anklage => fest('anklage', 0.9),
    PartyPhase.finale => fest('finale', 0.8),
    PartyPhase.aufloesung || PartyPhase.ende => fest(ende, 0.75),
  };
}

/// Handys haben die Nachtstücke nicht dabei (`musikNurGross`).
bool get istHandy => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

bool _gutesEnde(String? ende) => ende == null || ende == 'ende_meister' || ende == 'ende_teilerfolg';

/// Zeitansage, wenn die Rundenuhr von [vorher] auf [sekunde] Restsekunden
/// läuft: bei fünf Minuten, bei einer und am Ende. Springt die Uhr, etwa bei
/// einer neuen Runde oder nach einem Ausflug in eine andere App, schweigt sie.
String? zeitansageFuer(int vorher, int sekunde) {
  if (vorher <= sekunde || vorher - sekunde > 5) return null;
  bool ueber(int marke) => vorher > marke && sekunde <= marke;
  return ueber(300) ? 'fuenf' : ueber(60) ? 'eine' : ueber(0) ? 'um' : null;
}

/// Der Einsatz beim Wechsel von [von] nach [nach], falls es einen gibt.
String? stichFuer(AbendLage? von, AbendLage nach) {
  // Im Vorspiel schlägt nur die Turmuhr; der Auftakt kommt mit der Einleitung danach.
  if (nach.teil == RundgangTeil.vorspiel) return null;
  if (von?.teil == RundgangTeil.vorspiel && nach.phase == PartyPhase.intro) return 'stich_auftakt';
  if (von == null || von.akte != nach.akte) return nach.phase == PartyPhase.intro ? 'stich_auftakt' : null;
  if (von.phase == nach.phase && von.runde == nach.runde) return null;
  return switch (nach.phase) {
    PartyPhase.intro => 'stich_auftakt',
    PartyPhase.gespraeche when nach.runde != von.runde => 'stich_runde',
    PartyPhase.finale => 'stich_enthuellung',
    PartyPhase.aufloesung when _enden.contains(nach.ende) => nach.ende,
    _ => null,
  };
}

const _enden = {'ende_meister', 'ende_teilerfolg', 'ende_justizirrtum', 'ende_eskalation'};

/// Führt Musik und Atmosphäre durch die App: ohne Abend die Detektei, im Abend
/// das Klangbild seiner Lage, auf Gastgeräten Stille.
class Musikregie {
  Musikregie._();
  static final Musikregie instanz = Musikregie._();

  Object? _besitzer;
  AbendLage? _lage;
  Klangbild _bild = klangDetektei;
  Timer? _pause;

  Klangbild get bild => _bild;

  /// Platte, die in der Detektei aufliegt (Profil, Plattenkiste); `null` heißt
  /// Titelmusik.
  final ValueNotifier<String?> platte = ValueNotifier(null);

  /// Ein Gastgerät spielt die Musik des Abends selbst, für Runden, die sich
  /// am Telefon oder per Video treffen. Gilt, bis die App endet.
  final ValueNotifier<bool> gastHoert = ValueNotifier(false);

  Klangbild get _zuhause {
    final p = platte.value;
    if (p == null) return _spielteile.lastOrNull?.bild ?? klangDetektei;
    return Klangbild(musik: p, zweispurig: akteKlang.containsKey(p), spannung: musikSchichten.containsKey(p) ? 1 : 0.5, atmosphaere: klangDetektei.atmosphaere);
  }

  /// Die offenen Spielteile außerhalb der Akten, der oberste zuletzt. Sie ersetzen die
  /// Titelmusik: Was sonst an die Detektei zurückfiele, fällt an den obersten zurück.
  final _spielteile = <({Object wer, Klangbild bild})>[];

  /// [wer] bringt sein Klangbild als neues Zuhause mit (`null`: geht wieder). Eine
  /// aufgelegte Platte bleibt liegen.
  void spielteil(Object wer, Klangbild? bild) {
    final i = _spielteile.indexWhere((s) => identical(s.wer, wer));
    if (bild == null) {
      if (i < 0) return;
      _spielteile.removeAt(i);
    } else if (i < 0) {
      _spielteile.add((wer: wer, bild: bild));
    } else {
      _spielteile[i] = (wer: wer, bild: bild);
    }
    if (_besitzer == null && !identical(_bild, klangGast) && _bild != _zuhause) _stelle(_zuhause);
  }

  /// Wie eng es im laufenden Spielteil wird, 0 bis 1: So laut ist seine zweite Spur, so viele seiner Schichten klingen.
  void spieldruck(double wert) {
    if (_besitzer != null || !_bild.zweispurig && !musikSchichten.containsKey(_bild.musik) || _bild.musik != _zuhause.musik) return;
    Klang.instanz.musikSpielen(_bild.musik, zweispurig: _bild.zweispurig, pegel: _bild.pegel, spannung: wert, blende: const Duration(milliseconds: 1600));
  }

  /// Wie schnell das Stück des laufenden Spielteils dreht, 1 ist seine eigene Geschwindigkeit.
  void spieltempo(double tempo) {
    if (_besitzer == null && _bild.musik != null && _bild.musik == _zuhause.musik) Klang.instanz.musikDrehen(tempo);
  }

  /// Legt in der Detektei eine Platte auf oder nimmt sie wieder herunter.
  /// Beginnt ein Abend, übernimmt seine Musik; danach läuft sie weiter.
  void auflegen(String? name) {
    platte.value = name;
    // Die Nadel setzt auf; ohne Platte kommt nur die Hülle zurück in die Kiste.
    Klang.instanz.spiele(name == null ? 'karte' : 'nadel', laut: name == null ? 0.6 : 0.8, streuung: 0.02);
    if (_besitzer == null) _stelle(_zuhause);
  }

  Timer? _blick;

  /// Jemand blättert in der Akte [akte]: Nach einem Augenblick wechselt die
  /// Titelmusik zu ihrer Musik, noch ohne Spannung. Eine aufgelegte Platte
  /// bleibt liegen, ein Gastgerät still. [verlassen] gibt die Musik zurück.
  void blick(Object besitzer, String akte) {
    final eigen = akteKlang[akte];
    if (_lage != null || identical(_bild, klangGast) || platte.value != null) return;
    _besitzer = besitzer;
    _blick?.cancel();
    // Wer nur durchblättert, wechselt nicht bei jeder Akte die Musik.
    _blick = Timer(const Duration(milliseconds: 500), () {
      if (!identical(_besitzer, besitzer) || _lage != null) return;
      _stelle(eigen == null ? klangDetektei : Klangbild(musik: akte, zweispurig: true, pegel: 0.75, atmosphaere: eigen.atmosphaere));
    });
  }

  /// Der „Fall des Tages“ [fall] liegt auf: Die Titelmusik läuft leiser
  /// weiter, dahinter klingt der Ort des Falls. [verlassen] gibt sie zurück.
  void kurzfall(Object besitzer, String fall) {
    if (_lage != null || identical(_bild, klangGast)) return;
    _blick?.cancel();
    _besitzer = besitzer;
    final z = _zuhause;
    _stelle(Klangbild(musik: z.musik, zweispurig: z.zweispurig, spannung: z.spannung, pegel: 0.6, atmosphaere: kurzfallOrt[fall] ?? z.atmosphaere));
  }

  /// Beim App-Start: Die Detektei beginnt (Klang wartet damit, bis er bereit ist).
  void beginnen() => _stelle(_zuhause);

  /// Ein Bildschirm übernimmt die Musik; [verlassen] gibt sie zurück.
  void lage(Object besitzer, AbendLage neu) {
    final vorher = identical(_besitzer, besitzer) ? _lage : null;
    _blick?.cancel();
    _besitzer = besitzer;
    if (neu == vorher) return;
    _lage = neu;
    final s = stichFuer(vorher, neu);
    _stelle(klangbildFuer(neu));
    // Zuerst brennt ein Streichholz, dann beginnt die Geschichte.
    if (s != null) Klang.instanz.stich(s, nach: s == 'stich_auftakt' ? const Duration(milliseconds: 900) : Duration.zero);
  }

  /// Ein Bildschirm stellt das Klangbild selbst (Klangpult), dazu auf Wunsch
  /// ein Einsatz; [verlassen] gibt die Musik zurück.
  void pult(Object besitzer, Klangbild b, {String? stich}) {
    _blick?.cancel();
    _besitzer = besitzer;
    _lage = null;
    if (b != _bild) _stelle(b);
    if (stich != null) Klang.instanz.stich(stich);
  }

  /// Geräusche zu dem, was sich im Abend von [von] nach [nach] getan hat.
  void augenblick(Augenblick? von, Augenblick nach) {
    final k = Klang.instanz;
    if (von == null) {
      // Ein neuer Abend: Im Büro klingelt das Telefon.
      if (nach.phase == PartyPhase.rollen) k.spiele('telefon', laut: 0.6, streuung: 0);
      return;
    }
    if (von.teil != nach.teil) _turmuhr(nach.teil);
    final neuePhase = von.phase != nach.phase || von.runde != nach.runde;
    if ((neuePhase || von.teil == RundgangTeil.vorspiel) && nach.phase == PartyPhase.intro && nach.teil == null) k.spiele('streichholz', laut: 0.8);
    if (neuePhase && nach.phase == PartyPhase.gespraeche && nach.befragung) k.spiele('klopfen', laut: 0.8, nach: const Duration(milliseconds: 2600));
    // Die Diashow läuft über einen alten Projektor.
    if (nach.dia != null && von.dia != nach.dia) k.spiele('dia', laut: 0.6);
    if (nach.figur != null && von.figur != nach.figur) k.spiele('karte', laut: 0.7);
    if (nach.notizen > von.notizen) k.spiele('feder', laut: 0.8);
    if (nach.angeklagt && !von.angeklagt) k.stich('stich_anklage');
    if (nach.fund != null && !identical(nach.fund, von.fund)) {
      // Der Fund wird fotografiert, dann leuchtet das Motiv auf.
      k.spiele('foto', laut: 0.7);
      k.stich('stich_fund', laut: 0.7, weichen: 0.55, nach: const Duration(milliseconds: 350));
    }
    if (nach.fund == null && von.fund != null) k.spiele('feder', laut: 0.7);
  }

  Timer? _turm;

  /// Die Turmuhr schlägt zum Vorspiel sechs, am Morgen sieben. Ist der
  /// Rundgang vorbei, verstummt sie.
  void _turmuhr(RundgangTeil? teil) {
    _turm?.cancel();
    if (teil == null) return;
    var offen = teil == RundgangTeil.vorspiel ? 6 : 7;
    _turm = Timer.periodic(const Duration(milliseconds: 2100), (t) {
      Klang.instanz.spiele('turmglocke', laut: 0.5, streuung: 0);
      if (--offen == 0) t.cancel();
    });
  }

  int _uhrSekunde = -1;
  final _wuerfel = Random();

  /// Der Erzähler sagt an, wie viel Zeit in der Runde bleibt: im Abend am
  /// Bildschirm mit der Erzählerstimme, am Klangpult nach dessen Schalter.
  bool zeitansage = false;

  /// Rundenuhr mit [restMs] Restzeit: Die letzten zehn Sekunden ticken, dann
  /// schnarrt der Wecker. Zeigen zwei Anzeigen dieselbe Uhr, klingt sie einmal.
  void uhr(int restMs) {
    final sekunde = (restMs / 1000).ceil();
    if (sekunde == _uhrSekunde) return;
    final vorher = _uhrSekunde;
    _uhrSekunde = sekunde;
    if (zeitansage) {
      final ansage = zeitansageFuer(vorher, sekunde);
      // Am Ende redet er erst nach dem Wecker.
      if (ansage != null) unawaited(Klang.instanz.ansage('$ansage${1 + _wuerfel.nextInt(2)}', nach: Duration(milliseconds: ansage == 'um' ? 2600 : 0)));
    }
    if (sekunde > 10) return;
    if (sekunde > 0) {
      Klang.instanz.spiele('ticken', laut: 0.9, streuung: 0);
    } else if (vorher > 0) {
      Klang.instanz.spiele('wecker', laut: 0.8, streuung: 0);
    }
  }

  /// Dieses Gerät ist Gast eines Online-Abends. Es schweigt, auch danach auf
  /// der Belohnungsseite, bis es selbst einen Abend führt oder neu startet:
  /// Sechs Telefone mit Titelmusik am selben Tisch wären ein Durcheinander.
  ///
  /// Sitzt der Gast nicht mit am Tisch, schaltet er [gastHoert] ein: Dann
  /// folgt die Musik der [lage], die der Raum allen zeigt.
  void gast(Object besitzer, [AbendLage? lage]) {
    if (gastHoert.value && lage != null) return this.lage(besitzer, lage);
    if (identical(_besitzer, besitzer) && identical(_bild, klangGast)) return;
    _blick?.cancel();
    _besitzer = besitzer;
    _lage = null;
    _stelle(klangGast);
  }

  /// Ein Kapitel der großen Geschichte stellt sein Klangbild (geschichte.dart).
  /// Ändert sich nur der Druck, läuft das Stück weiter und auch der Plan der
  /// Pausen bleibt, wie er ist. [verlassen] gibt die Musik zurück.
  void kapitel(Object besitzer, Klangbild b) {
    if (identical(_bild, klangGast)) return;
    _blick?.cancel();
    final weiter = identical(_besitzer, besitzer) && _pause != null && b.pausen && b.musik == _bild.musik && b.atmosphaere == _bild.atmosphaere && b.ortGilt == _bild.ortGilt;
    _besitzer = besitzer;
    _lage = null;
    if (!weiter) return _stelle(b);
    _bild = b;
    _spiele(b, b.pegel, const Duration(milliseconds: 2500));
  }

  /// [besitzer] gibt die Musik zurück: nach dem eigenen Abend an die Detektei.
  void verlassen(Object besitzer) {
    if (!identical(_besitzer, besitzer)) return;
    _blick?.cancel();
    _turm?.cancel();
    _besitzer = null;
    _lage = null;
    // Ein Gastgerät schweigt weiter.
    if (!identical(_bild, klangGast) && _bild != _zuhause) _stelle(_zuhause);
  }

  void _stelle(Klangbild b) {
    _bild = b;
    _pause?.cancel();
    _pause = null;
    _still = false;
    final k = Klang.instanz;
    // Titelmusik, Anklage, Finale und Auflösung stehen in D.
    k.tonart = akteKlang[b.musik?.replaceFirst(RegExp(r'_(ruhig|spur|nacht)$'), '')]?.halbtoene ?? 0;
    k.farbe = _lage?.akte;
    k.grundAtmosphaere(b.atmosphaere, gilt: b.ortGilt);
    if (b.reihum) _reihe[b.musik] = (_reihe[b.musik] ?? -1) + 1;
    final stueck = _stueck(b);
    k.musikSpielen(stueck, zweispurig: stueck == b.musik && b.zweispurig, pegel: b.pegel, spannung: b.spannung, blende: b.blende);
    if (b.pausen && k.bereit) _pausenplan(true);
  }

  /// In der Pause des Plans.
  bool _still = false;

  /// Das wievielte Stück einer Akte dran ist. Bleibt stehen, wenn ein Gespräch
  /// dazwischenkommt, sonst finge jede Suche wieder mit demselben an.
  final _reihe = <String?, int>{};

  String? _stueck(Klangbild b) => switch ((_reihe[b.musik] ?? 0) % (b.wechsel.length + 1)) {
    0 => b.musik,
    final n => b.wechsel[n - 1],
  };

  void _spiele(Klangbild b, double pegel, Duration blende) {
    final stueck = _stueck(b);
    Klang.instanz.musikSpielen(stueck, zweispurig: stueck == b.musik && b.zweispurig, pegel: _still ? 0 : pegel, spannung: b.spannung, blende: blende);
  }

  /// Zwei bis drei Minuten Musik, dann gut eine Minute nur Atmosphäre.
  void _pausenplan(bool spielt) {
    _pause = Timer(spielt ? const Duration(seconds: 165) : const Duration(seconds: 70), () {
      _still = spielt;
      if (!spielt && _bild.wechsel.isNotEmpty) _reihe[_bild.musik] = (_reihe[_bild.musik] ?? 0) + 1;
      _spiele(_bild, _bild.pegel, const Duration(seconds: 8));
      _pausenplan(!spielt);
    });
  }
}

/// Lässt die Musik der Akte [akte] laufen, solange [child] zu sehen ist:
/// Aktenseite, Steckbriefe, Einrichtung eines Abends.
class AktenMusik extends StatefulWidget {
  const AktenMusik({super.key, required this.akte, required this.child});

  /// `null`, solange noch keine Akte gewählt ist.
  final String? akte;
  final Widget child;

  @override
  State<AktenMusik> createState() => _AktenMusikState();
}

class _AktenMusikState extends State<AktenMusik> {
  @override
  void initState() {
    super.initState();
    _folge();
  }

  @override
  void didUpdateWidget(AktenMusik alt) {
    super.didUpdateWidget(alt);
    if (alt.akte != widget.akte) _folge();
  }

  void _folge() {
    final a = widget.akte;
    if (a == null) return;
    Musikregie.instanz.blick(this, a);
    // Auf Handys fehlen die englischen Stimmen anfangs: Bis der Abend beginnt, sind sie da.
    Stimmlager.instanz.vorbereiten(a);
  }

  @override
  void dispose() {
    Musikregie.instanz.verlassen(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Hängt die Musik an den laufenden Abend: folgt Abschnitt, Runde und Funden
/// der [sitzung] und gibt die Musik beim Verlassen an die Detektei zurück.
class AbendMusik extends StatefulWidget {
  const AbendMusik({super.key, required this.sitzung, required this.child});

  final PartySitzung sitzung;
  final Widget child;

  @override
  State<AbendMusik> createState() => _AbendMusikState();
}

class _AbendMusikState extends State<AbendMusik> {
  Augenblick? _vorher;

  @override
  void initState() {
    super.initState();
    const ['game', 'party', 'abend'].forEach(Klang.instanz.halteBereit);
    widget.sitzung.addListener(_folge);
    _folge();
  }

  @override
  void didUpdateWidget(AbendMusik alt) {
    super.didUpdateWidget(alt);
    if (identical(alt.sitzung, widget.sitzung)) return;
    alt.sitzung.removeListener(_folge);
    _vorher = null;
    widget.sitzung.addListener(_folge);
    _folge();
  }

  @override
  void dispose() {
    widget.sitzung.removeListener(_folge);
    Klang.instanz.trotzStumm(this, false);
    Musikregie.instanz.zeitansage = false;
    Musikregie.instanz.verlassen(this);
    super.dispose();
  }

  void _folge() {
    final s = widget.sitzung;
    // Am Tisch liest der Erzähler für alle, allein gilt der Stummschalter.
    Klang.instanz.trotzStumm(this, s.stimmeAn && !s.solo);
    Musikregie.instanz.zeitansage = s.stimmeAn;
    final offen = s.phase.index >= PartyPhase.aufloesung.index;
    Musikregie.instanz.lage(this, AbendLage(akte: s.daten.fall, phase: s.phase, runde: s.runde, teil: s.rundgang, ende: offen ? s.spiel.ende.id : null, allein: s.solo));
    final jetzt = Augenblick(
      phase: s.phase,
      runde: s.runde,
      teil: s.rundgang,
      befragung: s.befragungsmodell,
      dia: s.phase == PartyPhase.intro && s.einstimmung == null && s.rundgang == null && s.diashow != null ? s.dia : null,
      figur: s.einstimmung?.figur,
      notizen: s.befragungsNotizen.length,
      angeklagt: s.angeklagt != null,
      fund: s.letzterFund,
    );
    Musikregie.instanz.augenblick(_vorher, jetzt);
    _vorher = jetzt;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
