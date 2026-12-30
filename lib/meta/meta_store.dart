import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' show AbendErgebnis, KartenKatalog, TischVorrat, belohnungFuer;
import 'package:shared_preferences/shared_preferences.dart';

import '../alibi/stand.dart';
import '../augenzeuge/stand.dart';
import '../bunterabend/stand.dart';
import '../geruecht/stand.dart';
import '../gesucht/stand.dart';
import '../maulwurf/stand.dart';
import '../elstern/stand.dart';
import '../butler/stand.dart';
import '../handschuh/stand.dart';
import '../rueckwaerts/stand.dart' show Nachtstand;
import '../vierhaendig/stand.dart' show Handstand;
import '../vogelfrei/stand.dart';
import '../passagiere/stand.dart';
import '../hotel/stand.dart';
import '../kabinett/stand.dart';
import '../kalender/stand.dart';
import '../stammrunde/stand.dart';
import '../stummfilm/stand.dart';
import '../unruh/stand.dart';
import '../zeitung/stand.dart';
import 'gaesteliste.dart';
import 'progression.dart';

export 'gaesteliste.dart';

/// Das Gesicht des eigenen Detektivs, frei gewählt im Profil. Die Zahlen zeigen in [haeute] und [haare].
class Gesicht {
  const Gesicht({this.weich = false, this.haut = 2, this.haar = 2, this.frisur = 'seitenscheitel', this.bart = 0, this.brille = false, this.schal = true});

  /// Weiche Züge mit Wimpern und ohne Bart, sonst markante.
  final bool weich;
  final int haut;
  final int haar;

  /// Name einer Frisur des Zeichners ([frisuren]).
  final String frisur;

  /// 0 kein Bart, 1 Schnurrbart, 2 Vollbart.
  final int bart;
  final bool brille;
  final bool schal;

  static const haeute = ['#f0cdb4', '#e8c2a4', '#e0b89a', '#d8a882', '#b98563', '#8e5e40', '#6e4630'];
  static const haare = ['#151214', '#2a1d14', '#3b2a20', '#5a3b1e', '#8a5a2e', '#b8a27a', '#9a3f1e', '#8f8d8a', '#e4e0d8'];
  static const frisuren = ['kurz', 'seitenscheitel', 'zurueck', 'locken', 'lang', 'zopf', 'glatze'];

  Gesicht mit({bool? weich, int? haut, int? haar, String? frisur, int? bart, bool? brille, bool? schal}) => Gesicht(
    weich: weich ?? this.weich,
    haut: haut ?? this.haut,
    haar: haar ?? this.haar,
    frisur: frisur ?? this.frisur,
    bart: bart ?? this.bart,
    brille: brille ?? this.brille,
    schal: schal ?? this.schal,
  );

  /// Noch nie eines gewählt: das Gesicht, mit dem jeder Spielstand anfängt.
  bool get istVorgabe => toJson().toString() == const Gesicht().toJson().toString();

  /// Dieses Gesicht mit Mantelfarbe und Hut, so wie der Zeichner es braucht.
  LookDef look({required String mantel, required String hut}) => LookDef(
    coat: mantel,
    skin: haeute[haut],
    hair: haare[haar],
    hat: hut,
    gender: weich ? 'w' : 'm',
    // Der Zeichner liest die Merkmale aus Worten wie bei den Figuren der Akten; ohne sie leitet er sie aus den Farben
    // ab, und mit jedem Hut säße ein anderer Mensch darunter.
    clothing: ' ',
    feature: [
      switch (frisur) {
        'glatze' => 'Glatze',
        'zopf' => 'Zopf',
        'locken' => 'Locken',
        'lang' => 'lange Haare',
        'zurueck' => 'zurückgekämmt',
        'seitenscheitel' => 'gescheitelt',
        _ => 'kurzer Haarschnitt',
      },
      switch (weich ? 0 : bart) { 1 => 'Schnurrbart', 2 => 'Vollbart', _ => 'glatt rasiert' },
      brille ? 'Brille' : 'ohne Brille',
      if (schal) 'Schal',
    ].join(', '),
  );

  Map<String, dynamic> toJson() => {'weich': weich, 'haut': haut, 'haar': haar, 'frisur': frisur, 'bart': bart, 'brille': brille, 'schal': schal};

  factory Gesicht.fromJson(Map<String, dynamic> j) {
    const vorgabe = Gesicht();
    int zahl(String k, int sonst, int bis) => switch (j[k]) { final num n when n >= 0 && n < bis => n.toInt(), _ => sonst };
    bool ja(String k, bool sonst) => j[k] is bool ? j[k] as bool : sonst;
    return Gesicht(
      weich: ja('weich', vorgabe.weich),
      haut: zahl('haut', vorgabe.haut, haeute.length),
      haar: zahl('haar', vorgabe.haar, haare.length),
      frisur: frisuren.contains(j['frisur']) ? j['frisur'] as String : vorgabe.frisur,
      bart: zahl('bart', vorgabe.bart, 3),
      brille: ja('brille', vorgabe.brille),
      schal: ja('schal', vorgabe.schal),
    );
  }
}

/// Bevorzugte Ausrüstung (wird in der Lobby automatisch gesetzt) und das eigene Gesicht.
class Loadout {
  final String cls;
  final int coat;
  final String hat;
  final Gesicht gesicht;

  const Loadout({this.cls = 'forensic', this.coat = 0, this.hat = 'fedora', this.gesicht = const Gesicht()});

  Loadout mit({String? cls, int? coat, String? hat, Gesicht? gesicht}) =>
      Loadout(cls: cls ?? this.cls, coat: coat ?? this.coat, hat: hat ?? this.hat, gesicht: gesicht ?? this.gesicht);

  Map<String, dynamic> toJson() => {'cls': cls, 'coat': coat, 'hat': hat, 'gesicht': gesicht.toJson()};

  factory Loadout.fromJson(Map<String, dynamic> j) => Loadout(
    cls: j['cls'] as String? ?? 'forensic',
    coat: (j['coat'] as num? ?? 0).toInt(),
    hat: j['hat'] as String? ?? 'fedora',
    gesicht: j['gesicht'] is Map ? Gesicht.fromJson((j['gesicht'] as Map).cast<String, dynamic>()) : const Gesicht(),
  );
}

/// Etwas, das durch einen Rangaufstieg freigeschaltet wurde.
class Unlock {
  /// `class`, `hat`, `coat`
  final String kind;
  final String id;

  const Unlock(this.kind, this.id);
}

/// Ergebnis der Verbuchung eines Spiels (für den End-Bildschirm).
class GameResult {
  final int xpBefore;
  final int xpGained;
  final int dailyBonus;
  final int rankBefore;
  final int rankAfter;
  final bool newEnding;
  final int endingsInScenario;
  final int streak;
  final List<String> newAchievements;
  final List<Unlock> unlocks;

  const GameResult({
    required this.xpBefore,
    required this.xpGained,
    required this.dailyBonus,
    required this.rankBefore,
    required this.rankAfter,
    required this.newEnding,
    required this.endingsInScenario,
    required this.streak,
    required this.newAchievements,
    required this.unlocks,
  });

  int get xpAfter => xpBefore + xpGained + dailyBonus;
  bool get rankUp => rankAfter > rankBefore;
}

/// Besitz einer Sammelkarte: Anzahl der Exemplare und ob sie noch ungesehen ist.
class KartenBesitz {
  const KartenBesitz(this.n, {this.neu = false});

  final int n;

  /// Frisch erhalten und noch nicht in der Sammlung angesehen („NEU“).
  final bool neu;

  KartenBesitz copyWith({int? n, bool? neu}) => KartenBesitz(n ?? this.n, neu: neu ?? this.neu);
}

/// Wie ein Nachteinsatz bisher ausging. [sterne]: 1 ungesehen, 2 unter der Zeit, 4 alle
/// Kleinigkeiten, zusammengezählt über alle Versuche. [gesehen]: beim letzten Mal erkannt.
class EinsatzStand {
  const EinsatzStand({required this.sterne, required this.bestzeit, required this.gesehen});
  final int sterne, bestzeit;
  final bool gesehen;

  static const ungesehen = 1, schnell = 2, gruendlich = 4;
  bool hat(int stern) => sterne & stern != 0;
  int get anzahl => [ungesehen, schnell, gruendlich].where(hat).length;
}

/// Stand einer Akte bei den Abenden dieses Geräts.
class AkteStand {
  const AkteStand({this.gespielt = 0, this.enden = const [], this.bestPunkte = 0, this.gesehen = const [], this.wahrheiten = const []});

  final int gespielt;

  /// Erreichte Enden (Kennungen, jede einmal).
  final List<String> enden;
  final int bestPunkte;

  /// Täter-Pfade, die hier schon zu Ende gespielt wurden, ob gelöst oder nicht (jeder einmal, ältester zuerst).
  final List<String> gesehen;

  /// Davon die Pfade, bei denen die Anklage stimmte: die gelösten Wahrheiten der Akte. Zu jeder
  /// gehört ein Nachspiel (`lib/abend/nachspiel.dart`).
  final List<String> wahrheiten;

  AkteStand copyWith({int? gespielt, List<String>? enden, int? bestPunkte, List<String>? gesehen, List<String>? wahrheiten}) => AkteStand(
        gespielt: gespielt ?? this.gespielt,
        enden: enden ?? this.enden,
        bestPunkte: bestPunkte ?? this.bestPunkte,
        gesehen: gesehen ?? this.gesehen,
        wahrheiten: wahrheiten ?? this.wahrheiten,
      );
}

/// Was ein Abend dem Gerät bringt: Karten, Erfahrungspunkte, Rang.
class AbendBelohnung {
  const AbendBelohnung({
    required this.karten,
    required this.neu,
    required this.xp,
    this.xpVorher = 0,
    this.rangVorher = 0,
    this.rangNachher = 0,
    this.schonVerbucht = false,
    this.erfolge = const [],
    this.freigeschaltet = const [],
  });

  /// Leere Belohnung (z. B. für einen schon verbuchten Abend ohne Zwischenspeicher).
  const AbendBelohnung.leer({this.xpVorher = 0, this.rangVorher = 0, this.rangNachher = 0, this.schonVerbucht = true})
      : karten = const [],
        neu = const [],
        erfolge = const [],
        freigeschaltet = const [],
        xp = 0;

  /// Alle erhaltenen Karten in Reihenfolge (auch Doppelte).
  final List<String> karten;

  /// Davon erstmals im Besitz.
  final List<String> neu;
  final int xp;
  final int xpVorher;
  final int rangVorher;
  final int rangNachher;

  /// Der Abend war schon gebucht; es wurde nichts doppelt gutgeschrieben.
  final bool schonVerbucht;

  /// Erfolge, die dieser Abend gebracht hat (Kennungen aus [abendErfolge]).
  final List<String> erfolge;

  /// Was der neue Rang freischaltet: Klassen, Hüte, Mäntel.
  final List<Unlock> freigeschaltet;

  int get xpNachher => xpVorher + xp;
  bool get rangAufstieg => rangNachher > rangVorher;
}

/// Was die App während eines Spiels mitzählt (falls die Engine keine Statistik liefert).
class GameTally {
  int combos = 0;
  int revives = 0;
  bool ghostHelped = false;
}

/// Persistente Meta-Progression: Name, XP/Rang, Freischaltungen, Enden-Sammlung,
/// Fall des Tages + Serie, Erfolge, Statistik.
class MetaStore extends ChangeNotifier {
  MetaStore._(this._prefs);

  final SharedPreferences? _prefs;
  final Map<String, String> _memory = {};

  static Future<MetaStore> load() async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      prefs = null; // z. B. blockierter Speicher im Browser → nur im Speicher
    }
    final m = MetaStore._(prefs);
    m._read();
    return m;
  }

  /// Nur für Tests/Vorschau ohne Speicher.
  factory MetaStore.memory() => MetaStore._(null)
    .._read()
    .._hinweiseAn = false;

  String? _name;
  int _xp = 0;
  int _streak = 0;
  int _bestStreak = 0;
  String? _lastDay;
  String? _dailyDone;
  final Map<String, Set<String>> _endings = {};
  final Set<String> _storySolved = {};
  final Set<String> _solvedScenarios = {};
  final Set<String> _achievements = {};
  final Map<String, int> _stats = {};
  Loadout _loadout = const Loadout();
  bool _loadoutChosen = false;
  String? _serverUrl;

  // Sammelkarten (v2): Besitz, Deck, Stand je Akte, zuletzt gebuchte Abende.
  final Map<String, KartenBesitz> _besitz = {};
  final List<String> _deck = [];
  final Map<String, AkteStand> _akten = {};
  final List<String> _abende = [];
  final Map<String, AbendBelohnung> _belohnungen = {};
  bool _kartenAngelegt = false;

  // Gästelisten je Akte (M5): wer welche Figur spielt, Personenzahl.
  final Map<String, GaesteListe> _gaeste = {};

  // Hinweise für den ersten Abend (lib/party/ersthinweis.dart): an oder aus, und welche schon gelesen sind.
  bool _hinweiseAn = true;
  final Set<String> _hinweise = {};
  final Map<String, String> _druckCodes = {};

  // Zeitplan vor dem Abend je Akte (lib/detektei/gastgeber_seite.dart): erledigte Schritte.
  final Map<String, Set<String>> _vorbereitet = {};
  final Map<String, Map<String, String>> _einladungen = {};
  final Map<String, ({String fall, int ergebnis})> _tagesfaelle = {};
  final Map<String, ({int sterne, int minuten})> _ermittlungen = {};
  final Map<String, Set<String>> _wege = {};
  DateTime? _ermittlungZuletzt;
  final Set<String> _merker = {};
  final Set<String> _mitgenommen = {};

  // Große Geschichte (lib/geschichte/): gehörte Folgen, bemerkte Lücken, zugestellte Hälften.
  final Set<String> _geschichte = {};

  // Nachteinsätze (lib/einsatz): Sterne, Bestzeit und was sich die Häuser gemerkt haben.
  final Map<String, EinsatzStand> _einsaetze = {};
  final Set<String> _einsatzMerker = {};

  // Beschattungen (lib/beschattung): Sterne je Auftrag und welche Antworten man gab.
  final Map<String, int> _beschattungen = {};
  final Set<String> _beschattungMerker = {};

  // Freie Altstadt (lib/altstadt): der Stand als JSON.
  String? _altstadt;

  /// Wie viele gebuchte Abende sich das Gerät für die Doppelbuchungssperre merkt.
  static const abendeMerken = 50;

  // --- Lesen -----------------------------------------------------------------

  String? get name => _name;
  bool get hasName => (_name ?? '').trim().isNotEmpty;
  int get xp => _xp;
  int get rank => rankForXp(_xp);
  int get streak => _currentStreak(DateTime.now());
  int get bestStreak => _bestStreak;
  Loadout get loadout => _loadout;

  /// Hat der Spieler je selbst eine Ausrüstung gewählt? Sonst gilt die Zuteilung des Raums.
  bool get hasLoadout => _loadoutChosen;
  String? get serverUrl => _serverUrl;
  Set<String> get achievements => Set.unmodifiable(_achievements);
  Set<String> endingsFor(String scenarioId) => Set.unmodifiable(_endings[scenarioId] ?? const <String>{});
  int get totalEndings => _endings.values.fold(0, (a, s) => a + s.length);
  bool storySolved(String scenarioId) => _storySolved.contains(scenarioId);
  bool scenarioSolved(String scenarioId) => _solvedScenarios.contains(scenarioId);
  bool dailyDone(DateTime now) => _dailyDone == dayKey(now);
  int stat(String key) => _stats[key] ?? 0;

  /// Akten, die an diesem Gerät schon einmal zu Ende gespielt wurden.
  int get gespielteAkten => _akten.length;

  /// Verschiedene Enden über alle Akten.
  int get erreichteEnden => _akten.values.fold(0, (a, s) => a + s.enden.length);

  // --- Sammelkarten -----------------------------------------------------------

  /// Besitz je Karten-Kennung (Reihenfolge: zuerst erhaltene Karte zuerst).
  Map<String, KartenBesitz> get besitz => Map.unmodifiable(_besitz);
  bool besitztKarte(String id) => _besitz.containsKey(id);
  int kartenAnzahl(String id) => _besitz[id]?.n ?? 0;

  /// Karten, die noch nicht in der Sammlung angesehen wurden.
  Set<String> get neueKarten => {for (final e in _besitz.entries) if (e.value.neu) e.key};

  /// Zuletzt erstmals erhaltene Karte (für die Detektei) oder null.
  String? get neuesteKarte => _besitz.isEmpty ? null : _besitz.keys.last;

  /// Das Deck für Abende: höchstens drei Karten-Kennungen in Reihenfolge.
  List<String> get deck => List.unmodifiable(_deck);

  /// Stand je Akte-Kennung.
  Map<String, AkteStand> get akten => Map.unmodifiable(_akten);

  /// Die zuletzt gebuchten Abend-Kennungen (älteste zuerst).
  List<String> get gebuchteAbende => List.unmodifiable(_abende);

  /// Wurde das Kartenkonto schon angelegt (Startset vergeben)?
  bool get kartenBereit => _kartenAngelegt;

  /// Gästeliste der Akte [akte] (leer, wenn es keine gibt).
  GaesteListe gaesteliste(String akte) => _gaeste[akte] ?? const GaesteListe();

  /// Fall-Code der Druckmappe von [akte], solange kein neuer Fall gezogen wird.
  String? druckCode(String akte) => _druckCodes[akte];

  /// Erledigte Schritte im Zeitplan der Akte [akte].
  Set<String> vorbereitet(String akte) => Set.unmodifiable(_vorbereitet[akte] ?? const <String>{});

  /// Wie der Fall des Tages [tag] (`2027-01-31`) ausging: 2 sofort gelöst, 1 mit Hinweis, 0 entwischt.
  ({String fall, int ergebnis})? tagesfall(String tag) => _tagesfaelle[tag];

  /// Wie ein Nachteinsatz bisher ausging; `null`, solange er nicht gelungen ist.
  EinsatzStand? einsatz(String id) => _einsaetze[id];

  /// Zu Ende gebrachte Nachteinsätze, und die mit allen drei Sternen.
  int get einsaetzeFertig => _einsaetze.length;
  int get einsaetzeGlatt => _einsaetze.values.where((e) => e.anzahl == 3).length;
  int get beschattungen => _beschattungen.length;
  int get tagesfaelleGeloest => _tagesfaelle.values.where((t) => t.ergebnis > 0).length;

  /// Antworten, die sich ein Haus aus früheren Nachteinsätzen gemerkt hat.
  Set<String> get einsatzMerker => Set.unmodifiable(_einsatzMerker);

  /// Sterne eines Beschattungsauftrags (1 Bilder, 2 unauffällig, 4 richtig gedeutet), 0 ohne.
  int beschattung(String id) => _beschattungen[id] ?? 0;
  bool beschattungErledigt(String id) => _beschattungen.containsKey(id);
  Set<String> get beschattungMerker => Set.unmodifiable(_beschattungMerker);

  /// Das Bild, das man selbst fürs Album wählte (PNG, base64).
  String? beschattungsbildVon(String id) => switch (_get('beschattungsbild.$id')) {
    null || '' => null,
    final b => b,
  };

  /// Wie weit es in der freien Altstadt ist (`Stadtstand.toJson`), `null` vor dem ersten Besuch.
  Map<String, Object?>? get altstadt => switch (_altstadt) { null => null, final s => (jsonDecode(s) as Map).cast() };

  /// Eigenes Bild im Stadtalbum (JPEG, base64).
  String? altstadtbildVon(String motiv) => switch (_get('altstadtbild.$motiv')) {
    null || '' => null,
    final b => b,
  };

  /// Bestes Ergebnis eines abgeschlossenen Ermittlungskapitels (`ravensmoor_01`), `null` ohne Abschluss.
  ({int sterne, int minuten})? ermittlungFertig(String kapitel) => _ermittlungen[kapitel];

  Set<String> get geloesteKapitel => {..._ermittlungen.keys};

  /// Was in einem gelösten Kapitel mit wem gesprochen wurde (`Kartei.mitschrift`); `null` ohne Mitschrift.
  Set<String>? protokoll(String kapitel) => switch (_get('protokoll.$kapitel')) {
        null || '' => null,
        final p => p.split(' ').toSet(),
      };

  /// Der letzte Weg durch ein gelöstes Kapitel (`ErmittlungsStand.verlauf`).
  Map<String, Object?>? verlauf(String kapitel) {
    try {
      return switch (_get('verlauf.$kapitel')) { null || '' => null, final v => (jsonDecode(v) as Map).cast() };
    } catch (e) {
      debugPrint('Meta: Verlauf von $kapitel nicht lesbar ($e)');
      return null;
    }
  }

  /// Alle Abzweigungen, die man in einem Kapitel schon genommen hat (`e_brief=lesen`).
  Set<String> wege(String kapitel) => _wege[kapitel] ?? const {};

  /// An wie vielen Weggabelungen man schon mehr als einen Weg gegangen ist.
  int get doppelteWege {
    var n = 0;
    for (final w in _wege.values) {
      final je = <String, int>{};
      for (final x in w) {
        je.update(x.split('=').first, (z) => z + 1, ifAbsent: () => 1);
      }
      n += je.values.where((z) => z > 1).length;
    }
    return n;
  }

  int get kapitelGeloest => _ermittlungen.length;

  /// Der Film, der auf der Startseite zuletzt geöffnet wurde (`Filmtitel.id`): Dort geht sie beim nächsten Mal auf.
  String? get zuletztGespielt => _get('zuletzt_gespielt');
  void merkeGespielt(String film) => _put('zuletzt_gespielt', film);

  /// Was man an der Abendkasse zuletzt gesagt hat (`Wunsch.alsText`).
  String? get kasse => _get('kasse');
  void merkeKasse(String wunsch) => _put('kasse', wunsch);

  /// Die Abschnitte in Kassandras Keksdose (`Abriss.alsText`), der neueste zuerst.
  List<String> get abrisse => [for (final a in (_get('kasse_abrisse') ?? '').split('\n')) if (a.isNotEmpty) a];
  void merkeAbriss(String abriss, {required int hoechstens}) => _put('kasse_abrisse', [abriss, ...abrisse].take(hoechstens).join('\n'));

  /// Abzeichen, von denen man schon weiß (`Abzeichen.name`). `null`, solange noch nie nachgesehen wurde.
  Set<String>? get gemeldet => switch (_get('abzeichen_gemeldet')) { null => null, final a => {...a.split(' ')}..remove('') };

  /// Solange noch nie nachgesehen wurde, bleibt es dabei: Was es bis dahin gab, soll sich nicht einzeln melden.
  void merkeGemeldet(Iterable<String> neu) {
    if (gemeldet case final alt? when neu.any((a) => !alt.contains(a))) _put('abzeichen_gemeldet', {...alt, ...neu}.join(' '));
  }

  void merkeAlleGemeldet(Iterable<String> alle) => _put('abzeichen_gemeldet', alle.join(' '));

  /// Wann das Fenster für eine Bewertung im Store zuletzt an der Reihe war (`lib/geraet/bewertung.dart`).
  DateTime? get bewertungGefragt => switch (int.tryParse(_get('bewertung') ?? '')) { null => null, final z => DateTime.fromMillisecondsSinceEpoch(z) };
  void merkeBewertung(DateTime wann) => _put('bewertung', '${wann.millisecondsSinceEpoch}');

  /// Wann zuletzt ein Kapitel zu Ende ging.
  DateTime? get ermittlungZuletzt => _ermittlungZuletzt;

  /// Merker der Ermittlungen, die über alle Akten gelten (`g_…`).
  Set<String> get merker => Set.unmodifiable(_merker);

  /// Kennungen der Fakten, die aus abgeschlossenen Kapiteln mitkommen.
  Set<String> get mitgenommen => Set.unmodifiable(_mitgenommen);

  /// Zwischenstand eines angefangenen Kapitels.
  Map<String, Object?>? ermittlungsStand(String kapitel) {
    try {
      final raw = _get('ermittlung.$kapitel');
      return raw == null || raw.isEmpty ? null : (jsonDecode(raw) as Map).cast<String, Object?>();
    } catch (e) {
      debugPrint('Meta: Stand von $kapitel nicht lesbar ($e)');
      return null;
    }
  }

  /// Tage in Folge mit gelöstem Fall des Tages, bis [heute]. Ist der heutige noch offen, zählt sie bis gestern.
  int tagesserie(DateTime heute) {
    bool geloest(int vor) => (_tagesfaelle[_tagKennung(heute, vor)]?.ergebnis ?? 0) > 0;
    final ab = _tagesfaelle.containsKey(_tagKennung(heute, 0)) ? 0 : 1;
    var n = 0;
    while (geloest(ab + n)) {
      n++;
    }
    return n;
  }

  static String _tagKennung(DateTime heute, int vor) =>
      DateTime.utc(heute.year, heute.month, heute.day).subtract(Duration(days: vor)).toIso8601String().substring(0, 10);

  /// Was auf der Einladungskarte der Akte [akte] steht (`wann`, `wo`, `kleidung`, `dazu`).
  Map<String, String> einladung(String akte) => Map.unmodifiable(_einladungen[akte] ?? const <String, String>{});

  /// Zeigt der nächste Abend Hinweise für Neulinge? Am Anfang ja, nach dem ersten gebuchten Abend nicht mehr.
  bool get hinweiseAn => _hinweiseAn;

  /// Ist der Hinweis [id] noch ungelesen?
  bool hinweisOffen(String id) => _hinweiseAn && !_hinweise.contains(id);

  bool classUnlocked(String cls) => rank >= classUnlockRank(cls);
  bool hatUnlocked(String hat) => rank >= hatRank(hat);
  bool coatUnlocked(int coat) => rank >= coatRank(coat);

  int _currentStreak(DateTime now) {
    if (_lastDay == null) return 0;
    final today = dayKey(now);
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    return (_lastDay == today || _lastDay == yesterday) ? _streak : 0;
  }

  // --- Schreiben ---------------------------------------------------------------

  set name(String? v) {
    _name = v?.trim();
    _put('name', _name ?? '');
    notifyListeners();
  }

  set loadout(Loadout v) {
    _loadout = v;
    _loadoutChosen = true;
    _put('loadout', jsonEncode(v.toJson()));
    notifyListeners();
  }

  set serverUrl(String? v) {
    _serverUrl = (v == null || v.trim().isEmpty) ? null : v.trim();
    _put('server', _serverUrl ?? '');
    notifyListeners();
  }

  /// Nur Entwickler-Einstieg: XP direkt setzen.
  void debugSetXp(int xp) {
    _xp = xp;
    _write();
    notifyListeners();
  }


  /// Schaltet die Hinweise für Neulinge; beim Einschalten kommen alle wieder.
  void setzeHinweise(bool an) {
    if (an == _hinweiseAn) return;
    _hinweiseAn = an;
    _hinweise.clear();
    _schreibeHinweise();
    notifyListeners();
  }

  /// Merkt sich einen gelesenen Hinweis. Still, weil auch ein verschwindender Zettel das meldet.
  void hinweisGelesen(String id) {
    if (_hinweise.add(id)) _schreibeHinweise();
  }

  void _schreibeHinweise() => _put('hinweise', jsonEncode({'an': _hinweiseAn, 'gelesen': _hinweise.toList()}));

  /// Merkt sich den Fall-Code der Druckmappe. Still, weil nur sie ihn zeigt.
  void setzeDruckCode(String akte, String code) {
    if (_druckCodes[akte] == code) return;
    _druckCodes[akte] = code;
    _put('druckcodes', jsonEncode(_druckCodes));
  }

  /// Was in der großen Geschichte neben den Kapiteln geschafft ist: `folge_3` gehört,
  /// `luecke_3` bemerkt, `post_ulk` zugestellt.
  bool geschichteGetan(String was) => _geschichte.contains(was);
  Set<String> get geschichte => Set.unmodifiable(_geschichte);

  /// Längste fehlerfreie Serie in der Ablage der Asservatenkammer.
  int get ablageSerie => int.tryParse(_get('ablage') ?? '') ?? 0;
  void merkeAblage({required int serie}) {
    if (serie > ablageSerie) _put('ablage', '$serie');
  }

  /// Beste Runde Phantombilder: richtige Streifen von zwanzig.
  int get phantomBeste => int.tryParse(_get('phantom') ?? '') ?? 0;
  void merkePhantom(int streifen) {
    if (streifen > phantomBeste) _put('phantom', '$streifen');
  }

  /// Gelöste Nächte im Puppenhaus (`lib/puppenhaus/`): Kennung wie `villa.3` und die Sterne dafür.
  Map<String, int> get naechte => switch (_get('puppenhaus')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };
  void merkeNacht(String kennung, int sterne) {
    final da = naechte;
    if ((da[kennung] ?? 0) >= sterne) return;
    _put('puppenhaus', jsonEncode({...da, kennung: sterne}));
    notifyListeners();
  }

  /// Beschriftete Bänder im Ohrenzeugen (`lib/ohrenzeuge/`): Kennung wie `laden.3` und die Sterne dafür;
  /// 4 heißt drei Sterne nur nach Gehör (goldenes Ohr).
  Map<String, int> get baender => switch (_get('ohrenzeuge')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };
  void merkeBand(String kennung, int sterne, {bool gold = false}) {
    final da = baender, neu = gold ? 4 : sterne;
    if ((da[kennung] ?? 0) >= neu) return;
    _put('ohrenzeuge', jsonEncode({...da, kennung: neu}));
    notifyListeners();
  }

  /// Wie viele gewürfelte Bänder schon beschriftet sind.
  int get loseBaender => int.tryParse(_get('ohrenzeuge_lose') ?? '') ?? 0;
  void zaehleLosesBand() {
    _put('ohrenzeuge_lose', '${loseBaender + 1}');
    notifyListeners();
  }

  /// Nächte im Peilwagen (`lib/peilwagen/`): Kennung wie `nacht.03` oder `jagd.03` und die Sterne dafür (4 heißt goldener Kopfhörer).
  Map<String, int> get peilungen => switch (_get('peilwagen')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };

  /// Wie man dort zuletzt entschieden hat: `anzeige`, `warnung` oder `genehmigt`.
  Map<String, String> get peilurteile => switch (_get('peilwagen_urteile')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };
  void merkePeilung(String kennung, int sterne, String? urteil) {
    final da = peilungen;
    if ((da[kennung] ?? 0) < sterne) _put('peilwagen', jsonEncode({...da, kennung: sterne}));
    if (urteil != null) _put('peilwagen_urteile', jsonEncode({...peilurteile, kennung: urteil}));
    notifyListeners();
  }

  /// Wie oft man als Fuchs entwischt ist.
  int get fluchten => int.tryParse(_get('peilwagen_fluchten') ?? '') ?? 0;
  void zaehleFlucht() {
    _put('peilwagen_fluchten', '${fluchten + 1}');
    notifyListeners();
  }

  /// Eine angefangene Fuchsjagd: `fall`, `stufe` (nur auf der Flucht), dazu der Stand der Jagd.
  Map<String, Object?>? get offeneJagd => switch (_get('peilwagen_jagd')) { null || '' => null, final v => (jsonDecode(v) as Map).cast() };
  void merkeJagd(Map<String, Object?>? stand) {
    if (stand == null && offeneJagd == null) return;
    _put('peilwagen_jagd', stand == null ? '' : jsonEncode(stand));
    notifyListeners();
  }

  /// Lose Nächte im Peilwagen, die gefunden sind.
  int get losePeilungen => int.tryParse(_get('peilwagen_lose') ?? '') ?? 0;
  void zaehleLosePeilung() {
    _put('peilwagen_lose', '${losePeilungen + 1}');
    notifyListeners();
  }

  /// Gesendete Hörspiele (`lib/auf_sendung/`): Kennung wie `sendung.03` und die Sterne dafür; 4 heißt jeder Einsatz
  /// auf den Punkt (goldenes Mikrofon).
  Map<String, int> get sendungen => switch (_get('auf_sendung')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };
  void merkeSendung(String kennung, int sterne, {bool gold = false}) {
    final da = sendungen, neu = gold ? 4 : sterne;
    if ((da[kennung] ?? 0) >= neu) return;
    _put('auf_sendung', jsonEncode({...da, kennung: neu}));
    notifyListeners();
  }

  /// Fingerübung: die meisten Griffe, bevor die dritte Tasse fiel.
  int get uebungRekord => int.tryParse(_get('auf_sendung_uebung') ?? '') ?? 0;
  void merkeUebung(int punkte) {
    if (punkte <= uebungRekord) return;
    _put('auf_sendung_uebung', '$punkte');
    notifyListeners();
  }

  /// „Nebel in drei Minuten“: die Sterne für die Folge jedes Tages (`tag.2026-12-24`, 4 wie bei [sendungen]) und wie
  /// viele Fälle überhaupt gelöst sind. Wer denselben gleich noch einmal sendet, hat ihn deshalb nicht zweimal gelöst, und der
  /// eigene zählt nicht.
  Map<String, int> get kurzkrimis => switch (_get('auf_sendung_tage')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };
  int get kurzkrimisGeloest => int.tryParse(_get('auf_sendung_kurz') ?? '') ?? 0;
  void merkeKurzkrimi(int nr, String? tag, int sterne, {bool gold = false, required bool geloest}) {
    final da = kurzkrimis, neu = gold ? 4 : sterne;
    if (geloest && _get('auf_sendung_kurz_nr') != '$nr' && nr != eigenerKrimi) {
      _put('auf_sendung_kurz', '${kurzkrimisGeloest + 1}');
      _put('auf_sendung_kurz_nr', '$nr');
    }
    if (tag != null && (da[tag] ?? 0) < neu) _put('auf_sendung_tage', jsonEncode({...da, tag: neu}));
    notifyListeners();
  }

  /// Der Fall, an dem man selbst schreibt (`Kurzplan.nummer`), 0 ohne einen.
  int get eigenerKrimi => int.tryParse(_get('auf_sendung_eigen') ?? '') ?? 0;
  set eigenerKrimi(int nr) {
    if (nr == eigenerKrimi) return;
    _put('auf_sendung_eigen', '$nr');
    notifyListeners();
  }

  /// Geduldige Regie: Das Stück wartet auf jeden Einsatz.
  bool get sendungGeduldig => _get('auf_sendung_geduld') == '1';
  set sendungGeduldig(bool v) {
    _put('auf_sendung_geduld', v ? '1' : '0');
    notifyListeners();
  }

  /// „Dein Büro“ (`lib/buero/stand.dart`): was wo steht, Farben, Besuche.
  Map<String, Object?> get buero => switch (_get('buero')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };
  void sichereBuero(Map<String, Object?> stand) {
    _put('buero', jsonEncode(stand));
    notifyListeners();
  }

  /// Das Rätselkabinett: Stempel, frische Aufgaben, Runden des Tages.
  Kabinettstand get kabinett => Kabinettstand(switch (_get('kabinett')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('kabinett', jsonEncode(stand));
    notifyListeners();
  });

  /// Der Laternenbote: gelöste Rätsel je Tag und angefangene Gitter.
  Zeitungsstand get zeitung => Zeitungsstand(switch (_get('zeitung')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('zeitung', jsonEncode(stand));
    notifyListeners();
  });

  /// Das falsche Alibi: wer zuletzt am Tisch saß und welche Orte schon dran waren.
  Alibistand get alibi => Alibistand(switch (_get('alibi')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('alibi', jsonEncode(stand));
    notifyListeners();
  });

  /// Der Augenzeuge: Punkte je Zug und je Tag, dazu die Regeln, die am Tisch schon dran waren.
  Augenzeugenstand get augenzeuge => Augenzeugenstand(switch (_get('augenzeuge')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('augenzeuge', jsonEncode(stand));
    notifyListeners();
  });

  /// Der bunte Abend: wie viele, wie oft gewonnen, und welche Fragen schon dran waren.
  Bunterabendstand get bunterabend => Bunterabendstand(switch (_get('bunterabend')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('bunterabend', jsonEncode(stand));
    notifyListeners();
  });

  /// Das Gerücht: an welchen Tagen eins herumging.
  Geruechtstand get geruecht => Geruechtstand(switch (_get('geruecht')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('geruecht', jsonEncode(stand));
    notifyListeners();
  });

  /// Das Haus Unruh: Sterne je Schrank, und welche Hälfte der Briefe man kennt.
  Unruhstand get unruh => Unruhstand(switch (_get('unruh')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('unruh', jsonEncode(stand));
    notifyListeners();
  });

  /// „Hotel Sonderbar“: welche Schlüssel golden sind, und was in der Runde schon erzählt wurde.
  Hotelstand get hotel => Hotelstand(switch (_get('hotel')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('hotel', jsonEncode(stand));
    notifyListeners();
  });

  /// Kurbel und Klavier: Sterne je Abend und wo es weitergeht.
  Kinostand get kino => Kinostand(switch (_get('stummfilm')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('stummfilm', jsonEncode(stand));
    notifyListeners();
  });

  /// „Gesucht!“: Bestleistungen je Schublade und welche Begriffe hier schon jemand auf der Stirn hatte.
  Gesuchtstand get gesucht => Gesuchtstand(switch (_get('gesucht')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('gesucht', jsonEncode(stand));
    notifyListeners();
  });

  /// „Maulwurf im Haus“: wie viele Nächte, welche Orte zuletzt dran waren, die Schwierigkeit.
  Maulwurfstand get maulwurf => Maulwurfstand(switch (_get('maulwurf')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('maulwurf', jsonEncode(stand));
    notifyListeners();
  });

  /// „Blinde Passagiere“: die laufende Überfahrt, Kartei, Logbuch und Windstärken.
  Passagierstand get passagiere => Passagierstand(switch (_get('passagiere')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('passagiere', jsonEncode(stand));
    notifyListeners();
  });

  /// „Der Butler war’s!“: Abende, Dienst des Tages, Überstunden und was man schon kann.
  Butlerstand get butler => Butlerstand(switch (_get('butler')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('butler', jsonEncode(stand));
    notifyListeners();
  });

  /// „Einbruch rückwärts“: die zwölf Nächte, Aufträge des Tages, alte Fotos und eine angefangene Nacht mit Oma.
  Nachtstand get rueckwaerts => Nachtstand(switch (_get('rueckwaerts')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('rueckwaerts', jsonEncode(stand));
    notifyListeners();
  });

  /// „Der Fehdehandschuh“: laufende Duelle, alte Rechnungen und der Fechtclub.
  Handschuhstand get handschuh => Handschuhstand(switch (_get('handschuh')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('handschuh', jsonEncode(stand));
    notifyListeners();
  });

  /// Randnotizen aus den langen Kapiteln, die man nur zu zweit findet.
  Handstand get haende => Handstand(switch (_get('haende')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('haende', jsonEncode(stand));
    notifyListeners();
  });

  /// Der Abreißkalender: abgerissene Blätter und was aus den Fundstücken wurde.
  Kalenderstand get kalender => Kalenderstand(switch (_get('kalender')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('kalender', jsonEncode(stand));
    notifyListeners();
  });

  /// „Vogelfrei“: Winterabende, Brett des Tages und eine unterbrochene Partie.
  Vogelstand get vogelfrei => Vogelstand(switch (_get('vogelfrei')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('vogelfrei', jsonEncode(stand));
    notifyListeners();
  });

  /// „Die Elstern“: laufende Jagd, gefasste Leute, zurückgeholte Stücke und besuchte Städte.
  Elsternstand get elstern => Elsternstand(switch (_get('elstern')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() }, (stand) {
    _put('elstern', jsonEncode(stand));
    notifyListeners();
  });

  /// Die Stammrunde: wer dazugehört, was gespielt wurde und wer den Pokal hat. Das Buch wird lang, darum wird es nur neu
  /// gelesen, wenn etwas dazukam.
  Stammrundenstand get stammrunde {
    final roh = _get('stammrunde') ?? '';
    if (_stammrunde case (final alt, final stand)? when alt == roh) return stand;
    final stand = Stammrundenstand(roh.isEmpty ? const {} : (jsonDecode(roh) as Map).cast(), (neu) {
      _put('stammrunde', jsonEncode(neu));
      notifyListeners();
    });
    _stammrunde = (roh, stand);
    return stand;
  }

  (String, Stammrundenstand)? _stammrunde;

  /// Alle Sterne aus Kapiteln, Nachteinsätzen, Beschattungen, dem Puppenhaus, dem Ohrenzeugen, den Hörspielen, dem Rätselkabinett, der
  /// Zeitung, dem falschen Alibi, dem Augenzeugen, dem Gerücht, dem Haus Unruh, dem Hotel Sonderbar, „Gesucht!“, dem Kinoklavier, den blinden Passagieren, den Elstern, dem Maulwurf, Oma Dietrichs Nächten, der Stammrunde und dem Abreißkalender. Jeder richtig
  /// gelöste Fall des Tages, jeder überzeugte Stuhl vor Gericht und jeder Gefallen in der Altstadt zählt einen dazu.
  int get sterneGesamt {
    return [
      for (final e in _ermittlungen.values) e.sterne,
      for (final e in _einsaetze.values) e.anzahl,
      for (final b in _beschattungen.values) [1, 2, 4].where((s) => b & s != 0).length,
      ...naechte.values,
      for (final s in [...baender.values, ...sendungen.values, ...kurzkrimis.values]) s.clamp(0, 3),
      for (final t in _tagesfaelle.values) if (t.ergebnis > 0) 1,
      for (final akte in _kennungen('gericht.')) stuehle(akte) ?? 0,
      (altstadt?['erledigt'] as List? ?? const []).length,
      kabinett.sterne,
      zeitung.sterne,
      alibi.sterne,
      augenzeuge.sterne,
      geruecht.sterne,
      unruh.alleSterne,
      hotel.alleSterne,
      kino.alleSterne,
      gesucht.sterne,
      passagiere.sterne,
      elstern.sterne,
      vogelfrei.sterne,
      butler.sterne,
      rueckwaerts.sterne,
      handschuh.sterne,
      bunterabend.sterne,
      maulwurf.sterne,
      stammrunde.sterne,
      kalender.sterne,
    ].fold(0, (n, s) => n + s);
  }

  /// Verhandlungen (`lib/geschichte/verhandlung.dart`): die meisten überzeugten Stühle und, solange eine läuft, ihr Stand.
  Map<String, Object?> _gericht(String akte) => switch (_get('gericht.$akte')) { null || '' => const {}, final v => (jsonDecode(v) as Map).cast() };
  int? stuehle(String akte) => _gericht(akte)['beste'] as int?;
  bool get verhandelt => _kennungen('gericht.').any((akte) => stuehle(akte) != null);
  Map<String, Object?>? prozess(String akte) => (_gericht(akte)['stand'] as Map?)?.cast();
  void merkeProzess(String akte, Map<String, Object?>? stand, {int? stuehle}) {
    final beste = [?stuehle, ?this.stuehle(akte)].fold<int?>(null, (a, b) => a == null || b > a ? b : a);
    _put('gericht.$akte', jsonEncode({'beste': ?beste, 'stand': ?stand}));
    if (stuehle != null) notifyListeners();
  }

  void setzeGeschichte(String was) {
    if (!_geschichte.add(was)) return;
    _put('geschichte', jsonEncode(_geschichte.toList()));
    notifyListeners();
  }

  /// Hält fest, wie der Fall [fall] des Tages [tag] ausging. Der erste Versuch zählt.
  void setzeTagesfall(String tag, String fall, int ergebnis) {
    if (_tagesfaelle.containsKey(tag)) return;
    _tagesfaelle[tag] = (fall: fall, ergebnis: ergebnis);
    _put('tagesfaelle', jsonEncode({for (final e in _tagesfaelle.entries) e.key: [e.value.fall, e.value.ergebnis]}));
    notifyListeners();
  }

  /// Verbucht einen gelungenen Nachteinsatz: Sterne sammeln sich über alle Versuche, die beste Zeit
  /// zählt, und ob man zuletzt erkannt wurde, weiß das Haus in der nächsten Nacht.
  void bucheEinsatz(String id, {required int sterne, required int sekunden, required bool gesehen}) {
    final alt = _einsaetze[id];
    _einsaetze[id] = EinsatzStand(sterne: (alt?.sterne ?? 0) | sterne, bestzeit: math.min(alt?.bestzeit ?? sekunden, sekunden), gesehen: gesehen);
    _sichereEinsaetze();
    notifyListeners();
  }

  /// Merkt sich die Antwort [antwort]; die anderen aus [auswahl] gelten nicht mehr.
  void merkeEinsatz(String antwort, Iterable<String> auswahl) {
    _einsatzMerker
      ..removeAll(auswahl)
      ..add(antwort);
    _sichereEinsaetze();
    notifyListeners();
  }

  /// Verbucht einen erledigten Beschattungsauftrag; Sterne sammeln sich über alle Versuche.
  void bucheBeschattung(String id, {required int sterne}) {
    _beschattungen[id] = beschattung(id) | sterne;
    _sichereBeschattungen();
    notifyListeners();
  }

  /// Merkt sich [merker]; die anderen aus [auswahl] gelten nicht mehr.
  void merkeBeschattung(String merker, Iterable<String> auswahl) {
    _beschattungMerker
      ..removeAll(auswahl)
      ..add(merker);
    _sichereBeschattungen();
    notifyListeners();
  }

  void beschattungsbild(String id, String png) {
    _put('beschattungsbild.$id', png);
    notifyListeners();
  }

  void sichereAltstadt(Map<String, Object?> stand) {
    _altstadt = jsonEncode(stand);
    _put('altstadt', _altstadt!);
    notifyListeners();
  }

  void altstadtbild(String motiv, String jpeg) {
    _put('altstadtbild.$motiv', jpeg);
    notifyListeners();
  }

  void _sichereBeschattungen() => _put('beschattungen', jsonEncode({'sterne': _beschattungen, 'merker': [..._beschattungMerker]}));

  void _sichereEinsaetze() => _put('einsaetze', jsonEncode({
        'stand': {for (final MapEntry(:key, :value) in _einsaetze.entries) key: [value.sterne, value.bestzeit, value.gesehen ? 1 : 0]},
        'merker': [..._einsatzMerker],
      }));

  /// Merkt sich den Zwischenstand eines Kapitels, ohne zu melden; `null` vergisst ihn.
  void merkeErmittlung(String kapitel, Map<String, Object?>? stand) => _put('ermittlung.$kapitel', stand == null ? '' : jsonEncode(stand));

  /// Schließt ein Kapitel ab. Das beste Ergebnis bleibt, Merker und mitgenommene Fakten kommen dazu.
  /// [verworfen] sind Merker früherer Durchgänge, gegen die man sich nun entschieden hat, [verlauf] und
  /// [wege] der Weg dahin und alle Abzweigungen, die man je genommen hat (`e_brief=lesen`).
  void schliesseErmittlung(
    String kapitel, {
    required int sterne,
    required int minuten,
    Set<String> merker = const {},
    Set<String> verworfen = const {},
    Iterable<String> mitgenommen = const [],
    Set<String> protokoll = const {},
    Map<String, Object?>? verlauf,
    Set<String> wege = const {},
  }) {
    if (verlauf != null) _put('verlauf.$kapitel', jsonEncode(verlauf));
    if (!this.wege(kapitel).containsAll(wege)) {
      (_wege[kapitel] ??= {}).addAll(wege);
      _put('wege', jsonEncode({for (final e in _wege.entries) e.key: [...e.value]}));
    }
    if (protokoll.isNotEmpty) _put('protokoll.$kapitel', {...?this.protokoll(kapitel), ...protokoll}.join(' '));
    final alt = _ermittlungen[kapitel];
    if (alt == null || sterne >= alt.sterne) _ermittlungen[kapitel] = (sterne: sterne, minuten: minuten);
    _merker
      ..removeAll(verworfen)
      ..addAll(merker);
    _mitgenommen.addAll(mitgenommen);
    _ermittlungZuletzt = DateTime.now();
    merkeErmittlung(kapitel, null);
    _speichereErmittlungen();
  }

  /// Setzt Merker über alle Akten.
  void setzeMerker(Iterable<String> neue) {
    if (_merker.containsAll(neue)) return;
    _merker.addAll(neue);
    _speichereErmittlungen();
  }

  void _speichereErmittlungen() {
    _put('ermittlungen', jsonEncode({
      'fertig': {for (final e in _ermittlungen.entries) e.key: [e.value.sterne, e.value.minuten]},
      'merker': _merker.toList(),
      'mitgenommen': _mitgenommen.toList(),
      if (_ermittlungZuletzt case final z?) 'zuletzt': z.millisecondsSinceEpoch,
    }));
    notifyListeners();
  }

  /// Merkt sich die Felder der Einladungskarte, ohne zu melden: Nur ihre Seite zeigt sie.
  void setzeEinladung(String akte, Map<String, String> felder) {
    _einladungen[akte] = {...felder};
    _put('einladungen', jsonEncode(_einladungen));
  }

  /// Hakt einen Schritt im Zeitplan der Akte [akte] ab oder nimmt den Haken weg.
  void setzeVorbereitet(String akte, String schritt, bool fertig) {
    final da = _vorbereitet.putIfAbsent(akte, () => {});
    if (fertig ? !da.add(schritt) : !da.remove(schritt)) return;
    _put('vorbereitung', jsonEncode({for (final e in _vorbereitet.entries) if (e.value.isNotEmpty) e.key: [...e.value]}));
    notifyListeners();
  }

  /// Legt die Gästeliste der Akte [akte] ab; eine leere Liste löscht sie.
  void setzeGaesteliste(String akte, GaesteListe liste) {
    if (liste == gaesteliste(akte)) return;
    if (liste.leer) {
      _gaeste.remove(akte);
    } else {
      _gaeste[akte] = liste;
    }
    _put('gaeste', jsonEncode({for (final e in _gaeste.entries) e.key: e.value.toJson()}));
    notifyListeners();
  }

  // --- Sammelkarten schreiben ----------------------------------------------------

  /// Legt das Kartenkonto an, falls es fehlt: Das Startset (alle Karten mit der
  /// Quelle `start`) gehört einmalig dazu, und die ersten passenden davon liegen
  /// im Deck. Ein vorhandenes Konto bleibt unverändert; der Aufruf ist idempotent.
  void initKarten(KartenKatalog katalog) {
    if (_kartenAngelegt) return;
    final start = [for (final k in katalog.alle) if (k.hatQuelle('start')) k];
    for (final k in start) {
      _besitz[k.id] = const KartenBesitz(1);
    }
    _deck
      ..clear()
      ..addAll([for (final k in TischVorrat.aus([for (final k in start) k.id], katalog).karten) k.id]);
    _kartenAngelegt = true;
    _schreibeKarten();
    _schreibeAbende();
    notifyListeners();
  }

  /// Legt das Deck fest. Unbekannte (nicht besessene) und doppelte Karten fallen
  /// weg, mehr als drei werden abgeschnitten. Mit [katalog] gilt zusätzlich die
  /// Regel des Tischvorrats (je Art eine Karte, höchstens vier Ladungen).
  void setzeDeck(List<String> ids, {KartenKatalog? katalog}) {
    if (!_kartenAngelegt) return;
    var gewollt = <String>[];
    for (final id in ids) {
      if (_besitz.containsKey(id) && !gewollt.contains(id)) gewollt.add(id);
    }
    if (katalog != null) {
      gewollt = [for (final k in TischVorrat.aus(gewollt, katalog).karten) k.id];
    } else if (gewollt.length > TischVorrat.maxKarten) {
      gewollt = gewollt.sublist(0, TischVorrat.maxKarten);
    }
    _deck
      ..clear()
      ..addAll(gewollt);
    _schreibeKarten();
    notifyListeners();
  }

  /// Nimmt die „NEU“-Marke von Karten, die der Spieler angesehen hat.
  void markiereGesehen(Iterable<String> ids) {
    var geaendert = false;
    for (final id in ids) {
      final b = _besitz[id];
      if (b != null && b.neu) {
        _besitz[id] = b.copyWith(neu: false);
        geaendert = true;
      }
    }
    if (!geaendert) return;
    _schreibeKarten();
    notifyListeners();
  }

  /// Verbucht einen beendeten Abend genau einmal (Schlüssel: [abendId]): Karten
  /// nach [belohnungFuer], Erfahrungspunkte nach [AbendErgebnis.xp] (`xpFuer`
  /// mit der Erfahrung aus „Dein Moment“, Finale §3.10) zum bestehenden
  /// Fortschritt, Stand der Akte. Ein zweiter Aufruf mit derselben Kennung
  /// schreibt nichts gut und liefert die zuerst berechnete Belohnung (oder, nach
  /// einem Neustart, eine leere mit [AbendBelohnung.schonVerbucht]).
  ///
  /// Der Abend zählt auch für die Dienstakte und die [abendErfolge]; [umstand]
  /// sagt, wie gespielt wurde, [alleAkten] sind die Kennungen aller Akten.
  AbendBelohnung verbucheAbend({
    required String abendId,
    required AbendErgebnis ergebnis,
    required KartenKatalog katalog,
    int punkte = 0,
    AbendUmstand umstand = const AbendUmstand(),
    Set<String> alleAkten = const {},
  }) {
    if (_abende.contains(abendId)) {
      final alt = _belohnungen[abendId];
      if (alt != null) {
        return AbendBelohnung(
          karten: alt.karten,
          neu: alt.neu,
          xp: alt.xp,
          xpVorher: alt.xpVorher,
          rangVorher: alt.rangVorher,
          rangNachher: alt.rangNachher,
          erfolge: alt.erfolge,
          freigeschaltet: alt.freigeschaltet,
          schonVerbucht: true,
        );
      }
      return AbendBelohnung.leer(xpVorher: _xp, rangVorher: rank, rangNachher: rank);
    }
    initKarten(katalog);
    final rangVorher = rank;
    final xpVorher = _xp;
    final karten = belohnungFuer(ergebnis, katalog, {..._besitz.keys});
    final neu = <String>[];
    for (final id in karten) {
      final b = _besitz[id];
      if (b == null) {
        _besitz[id] = const KartenBesitz(1, neu: true);
        neu.add(id);
      } else {
        _besitz[id] = b.copyWith(n: b.n + 1);
      }
    }
    final xp = ergebnis.xp;
    _xp += xp;

    final alt = _akten[ergebnis.akte] ?? const AkteStand();
    _akten[ergebnis.akte] = AkteStand(
      gespielt: alt.gespielt + 1,
      enden: alt.enden.contains(ergebnis.ende) ? alt.enden : [...alt.enden, ergebnis.ende],
      bestPunkte: punkte > alt.bestPunkte ? punkte : alt.bestPunkte,
      gesehen: _mit(alt.gesehen, ergebnis.pfad),
      wahrheiten: ergebnis.anklageRichtig ? _mit(alt.wahrheiten, ergebnis.pfad) : alt.wahrheiten,
    );
    _abende.add(abendId);
    while (_abende.length > abendeMerken) {
      final weg = _abende.removeAt(0);
      _belohnungen.remove(weg);
    }
    final b = AbendBelohnung(
      karten: List.unmodifiable(karten),
      neu: List.unmodifiable(neu),
      xp: xp,
      xpVorher: xpVorher,
      rangVorher: rangVorher,
      rangNachher: rank,
      erfolge: List.unmodifiable(_zaehleAbend(ergebnis, umstand, alleAkten)),
      freigeschaltet: List.unmodifiable(_freischaltungen(rangVorher, rank)),
    );
    _belohnungen[abendId] = b;
    // Ein ganzer Abend ist geschafft: Ab jetzt nur noch auf Wunsch.
    _hinweiseAn = false;
    _schreibeHinweise();
    _write();
    _schreibeKarten();
    _schreibeAkten();
    _schreibeAbende();
    notifyListeners();
    return b;
  }

  static List<String> _mit(List<String> liste, String id) => liste.contains(id) ? liste : [...liste, id];

  /// Führt die Dienstakte fort und vergibt die Erfolge des Abends. Besitz und
  /// Stand der Akte sind schon gebucht.
  List<String> _zaehleAbend(AbendErgebnis e, AbendUmstand umstand, Set<String> alleAkten) {
    _inc('cases');
    if (e.anklageRichtig) {
      _inc('solved');
      _solvedScenarios.add(e.akte);
    }
    if (e.ende == 'ende_meister') _inc('perfect');
    if (umstand.online) _inc('online');
    final verdient = {
      'first_case': true,
      'perfect': e.ende == 'ende_meister',
      'geloest3': stat('solved') >= 3,
      'justizirrtum': e.ende == 'ende_justizirrtum',
      'abstecher': e.abstecherFunde.isNotEmpty,
      'solo': umstand.solo,
      'online': umstand.online,
      'lang': umstand.lang,
      'alle_enden': (_akten[e.akte]?.enden.length ?? 0) >= endenJeAkte,
      'karten25': _besitz.length >= 25,
      'abende10': stat('cases') >= 10,
      'all_scenarios': alleAkten.isNotEmpty && _solvedScenarios.containsAll(alleAkten),
    };
    return [for (final id in abendErfolge) if (verdient[id]! && _achievements.add(id)) id];
  }

  /// Klassen, Hüte und Mäntel, die zwischen den Rängen [vorher] und [nachher] frei werden.
  static List<Unlock> _freischaltungen(int vorher, int nachher) {
    bool frisch(int r) => r > vorher && r <= nachher;
    return [
      for (final c in detectiveClasses.values) if (frisch(c.unlockRank)) Unlock('class', c.id),
      for (final e in hatUnlockRank.entries) if (frisch(e.value)) Unlock('hat', e.key),
      for (var i = 0; i < coatUnlockRank.length; i++) if (frisch(coatUnlockRank[i])) Unlock('coat', '$i'),
    ];
  }

  /// Verbucht ein beendetes Spiel genau einmal.
  GameResult record({
    required EndingView ending,
    required String scenarioId,
    required String mode,
    required String playerId,
    required bool online,
    required Set<String> allScenarioIds,
    required GameTally tally,
    DateTime? now,
  }) {
    final date = now ?? DateTime.now();
    final today = dayKey(date);
    final xpBefore = _xp;
    final rankBefore = rank;

    final gained = ending.xp[playerId] ?? Tuning.xpVerdict[ending.verdict] ?? 0;
    var bonus = 0;
    if (mode == 'daily' && _dailyDone != today) {
      bonus = dailyBonusXp;
      _dailyDone = today;
    }

    // Serie: aufeinanderfolgende Tage mit mindestens einem abgeschlossenen Fall.
    if (_lastDay != today) {
      final yesterday = dayKey(date.subtract(const Duration(days: 1)));
      _streak = _lastDay == yesterday ? _streak + 1 : 1;
      _lastDay = today;
    }
    if (_streak > _bestStreak) _bestStreak = _streak;

    final set = _endings.putIfAbsent(scenarioId, () => <String>{});
    final newEnding = set.add(ending.endingId);

    final solved = const {'perfect', 'solid', 'partial'}.contains(ending.verdict);
    _inc('cases');
    if (solved) {
      _inc('solved');
      _solvedScenarios.add(scenarioId);
      if (mode == 'story') _storySolved.add(scenarioId);
    }
    if (ending.verdict == 'perfect') _inc('perfect');
    final myStats = ending.stats[playerId] ?? const <String, int>{};
    final revives = myStats['revives'] ?? tally.revives;
    final combos = myStats['combos'] ?? tally.combos;
    _inc('revives', revives);
    _inc('combos', combos);
    if (online) _inc('online');
    final myAwards = ending.awards[playerId] ?? const <String>[];
    final ghostHelped = tally.ghostHelped || myAwards.contains('geist') || (myStats['ghostHelp'] ?? 0) > 0;
    if (ghostHelped) _inc('ghost');

    _xp += gained + bonus;
    final rankAfter = rank;

    final newAch = <String>[];
    void grant(String id, bool cond) {
      if (cond && _achievements.add(id)) newAch.add(id);
    }

    grant('first_case', true);
    grant('perfect', ending.verdict == 'perfect');
    grant('all_survived', ending.team == 'all');
    grant('revive3', stat('revives') >= 3);
    grant('secret', ending.secret);
    grant('all_scenarios', allScenarioIds.isNotEmpty && _solvedScenarios.containsAll(allScenarioIds));
    grant('streak5', _streak >= 5);
    grant('ghost_helper', ghostHelped);
    grant('online', online);
    grant('combos10', stat('combos') >= 10);

    _write();
    notifyListeners();
    return GameResult(
      xpBefore: xpBefore,
      xpGained: gained,
      dailyBonus: bonus,
      rankBefore: rankBefore,
      rankAfter: rankAfter,
      newEnding: newEnding,
      endingsInScenario: set.length,
      streak: _streak,
      newAchievements: newAch,
      unlocks: _freischaltungen(rankBefore, rankAfter),
    );
  }

  void _inc(String key, [int by = 1]) => _stats[key] = (_stats[key] ?? 0) + by;

  // --- Persistenz --------------------------------------------------------------

  String? _get(String k) => _prefs != null ? _prefs.getString('mordakte.$k') : _memory[k];

  /// Alles, was unter [anfang] gespeichert ist, ohne diesen Anfang.
  Iterable<String> _kennungen(String anfang) {
    final ganz = _prefs == null ? anfang : 'mordakte.$anfang';
    return (_prefs?.getKeys() ?? _memory.keys).where((k) => k.startsWith(ganz)).map((k) => k.substring(ganz.length));
  }

  void _put(String k, String v) {
    if (_prefs != null) {
      _prefs.setString('mordakte.$k', v);
    } else {
      _memory[k] = v;
    }
  }

  /// Liest alles neu, nachdem ein anderer Spielstand in den Speicher kam
  /// (`lib/geraet/spielstand.dart`).
  void neuLesen() {
    _xp = _streak = _bestStreak = 0;
    _lastDay = _dailyDone = null;
    _loadout = const Loadout();
    _loadoutChosen = _kartenAngelegt = false;
    for (final Map<Object?, Object?> m in [_endings, _stats, _besitz, _akten, _belohnungen, _gaeste, _druckCodes, _vorbereitet, _einladungen, _tagesfaelle, _einsaetze, _beschattungen, _ermittlungen, _wege]) {
      m.clear();
    }
    _storySolved.clear();
    _solvedScenarios.clear();
    _achievements.clear();
    _deck.clear();
    _abende.clear();
    _hinweise.clear();
    _einsatzMerker.clear();
    _beschattungMerker.clear();
    _merker.clear();
    _mitgenommen.clear();
    _geschichte.clear();
    _ermittlungZuletzt = null;
    _altstadt = null;
    _hinweiseAn = true;
    _read();
    notifyListeners();
  }

  void _read() {
    _leseKarten();
    _leseGaeste();
    _leseHinweise();
    _leseDruckCodes();
    _leseVorbereitung();
    _leseEinladungen();
    _leseTagesfaelle();
    _leseEinsaetze();
    _leseBeschattungen();
    _leseGeschichte();
    _leseErmittlungen();
    try {
      final n = _get('name');
      _name = (n == null || n.isEmpty) ? null : n;
      final s = _get('server');
      _serverUrl = (s == null || s.isEmpty) ? null : s;
      final lo = _get('loadout');
      if (lo != null && lo.isNotEmpty) {
        _loadout = Loadout.fromJson(jsonDecode(lo) as Map<String, dynamic>);
        _loadoutChosen = true;
      }
      final raw = _get('progress');
      if (raw == null || raw.isEmpty) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _xp = (j['xp'] as num? ?? 0).toInt();
      _streak = (j['streak'] as num? ?? 0).toInt();
      _bestStreak = (j['best'] as num? ?? 0).toInt();
      _lastDay = j['last'] as String?;
      _dailyDone = j['daily'] as String?;
      for (final e in (j['endings'] as Map? ?? const {}).entries) {
        _endings[e.key as String] = {...(e.value as List).cast<String>()};
      }
      _storySolved.addAll((j['story'] as List? ?? const []).cast<String>());
      _solvedScenarios.addAll((j['solved'] as List? ?? const []).cast<String>());
      _achievements.addAll((j['ach'] as List? ?? const []).cast<String>());
      for (final e in (j['stats'] as Map? ?? const {}).entries) {
        _stats[e.key as String] = (e.value as num).toInt();
      }
    } catch (e) {
      debugPrint('Meta: Fortschritt nicht lesbar ($e)');
    }
  }

  void _schreibeKarten() => _put(
        'karten',
        jsonEncode({
          'v': 1,
          'besitz': {for (final e in _besitz.entries) e.key: {'n': e.value.n, 'neu': e.value.neu}},
          'deck': _deck,
        }),
      );

  void _schreibeAkten() => _put(
        'akten',
        jsonEncode({
          for (final e in _akten.entries)
            e.key: {
              'gespielt': e.value.gespielt,
              'enden': e.value.enden,
              'bestPunkte': e.value.bestPunkte,
              'gesehen': e.value.gesehen,
              'wahrheiten': e.value.wahrheiten,
            },
        }),
      );

  void _schreibeAbende() => _put('abende', jsonEncode(_abende));

  /// Liest Karten, Akten und Abende. Fehlt `mordakte.karten`, bleibt das Konto
  /// unangelegt, bis [initKarten] das Startset vergibt.
  void _leseKarten() {
    try {
      final raw = _get('karten');
      if (raw != null && raw.isNotEmpty) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        for (final e in (j['besitz'] as Map? ?? const {}).entries) {
          final v = e.value as Map;
          final n = (v['n'] as num? ?? 1).toInt();
          if (n > 0) _besitz[e.key as String] = KartenBesitz(n, neu: v['neu'] == true);
        }
        for (final id in (j['deck'] as List? ?? const []).cast<String>()) {
          if (_besitz.containsKey(id) && !_deck.contains(id) && _deck.length < TischVorrat.maxKarten) _deck.add(id);
        }
        _kartenAngelegt = true;
      }
    } catch (e) {
      debugPrint('Meta: Karten nicht lesbar ($e)');
    }
    try {
      final raw = _get('akten');
      if (raw != null && raw.isNotEmpty) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        for (final e in j.entries) {
          final v = e.value as Map;
          _akten[e.key] = AkteStand(
            gespielt: (v['gespielt'] as num? ?? 0).toInt(),
            enden: (v['enden'] as List? ?? const []).cast<String>(),
            bestPunkte: (v['bestPunkte'] as num? ?? 0).toInt(),
            gesehen: (v['gesehen'] as List? ?? const []).cast<String>(),
            wahrheiten: (v['wahrheiten'] as List? ?? const []).cast<String>(),
          );
        }
      }
    } catch (e) {
      debugPrint('Meta: Akten nicht lesbar ($e)');
    }
    try {
      final raw = _get('abende');
      if (raw != null && raw.isNotEmpty) {
        _abende.addAll((jsonDecode(raw) as List).cast<String>());
        while (_abende.length > abendeMerken) {
          _abende.removeAt(0);
        }
      }
    } catch (e) {
      debugPrint('Meta: Abende nicht lesbar ($e)');
    }
  }

  void _leseGaeste() {
    try {
      final raw = _get('gaeste');
      if (raw == null || raw.isEmpty) return;
      for (final e in (jsonDecode(raw) as Map).entries) {
        final liste = GaesteListe.ausJson(e.value);
        if (!liste.leer) _gaeste[e.key as String] = liste;
      }
    } catch (e) {
      debugPrint('Meta: Gästelisten nicht lesbar ($e)');
    }
  }

  void _leseHinweise() {
    try {
      final raw = _get('hinweise');
      if (raw == null || raw.isEmpty) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _hinweiseAn = j['an'] != false;
      _hinweise.addAll((j['gelesen'] as List? ?? const []).cast<String>());
    } catch (e) {
      debugPrint('Meta: Hinweise nicht lesbar ($e)');
    }
  }

  void _leseDruckCodes() {
    try {
      final raw = _get('druckcodes');
      if (raw == null || raw.isEmpty) return;
      _druckCodes.addAll((jsonDecode(raw) as Map).cast<String, String>());
    } catch (e) {
      debugPrint('Meta: Druckmappen nicht lesbar ($e)');
    }
  }

  void _leseErmittlungen() {
    try {
      final raw = _get('ermittlungen');
      if (raw == null || raw.isEmpty) return;
      final j = jsonDecode(raw) as Map;
      for (final e in (j['fertig'] as Map).entries) {
        final [sterne as int, minuten as int] = e.value as List;
        _ermittlungen[e.key as String] = (sterne: sterne, minuten: minuten);
      }
      _merker.addAll((j['merker'] as List).cast<String>());
      _mitgenommen.addAll((j['mitgenommen'] as List).cast<String>());
      if (j['zuletzt'] case final int z) _ermittlungZuletzt = DateTime.fromMillisecondsSinceEpoch(z);
    } catch (e) {
      debugPrint('Meta: Ermittlungen nicht lesbar ($e)');
    }
    try {
      final raw = _get('wege');
      if (raw == null || raw.isEmpty) return;
      for (final e in (jsonDecode(raw) as Map).entries) {
        _wege[e.key as String] = {...(e.value as List).cast<String>()};
      }
    } catch (e) {
      debugPrint('Meta: Wege nicht lesbar ($e)');
    }
  }

  void _leseTagesfaelle() {
    try {
      final raw = _get('tagesfaelle');
      if (raw == null || raw.isEmpty) return;
      for (final e in (jsonDecode(raw) as Map).entries) {
        final [fall as String, ergebnis as int] = e.value as List;
        _tagesfaelle[e.key as String] = (fall: fall, ergebnis: ergebnis);
      }
    } catch (e) {
      debugPrint('Meta: Tagesfälle nicht lesbar ($e)');
    }
  }

  void _leseBeschattungen() {
    try {
      final stadt = _get('altstadt');
      if (stadt != null && stadt.isNotEmpty && jsonDecode(stadt) is Map) _altstadt = stadt;
      final raw = _get('beschattungen');
      if (raw == null || raw.isEmpty) return;
      final j = jsonDecode(raw) as Map;
      _beschattungen.addAll((j['sterne'] as Map).cast<String, int>());
      _beschattungMerker.addAll((j['merker'] as List).cast<String>());
    } catch (e) {
      debugPrint('Meta: Beschattungen nicht lesbar ($e)');
    }
  }

  void _leseEinsaetze() {
    try {
      final raw = _get('einsaetze');
      if (raw == null || raw.isEmpty) return;
      final j = jsonDecode(raw) as Map;
      for (final e in (j['stand'] as Map).entries) {
        final [sterne as int, zeit as int, gesehen as int] = e.value as List;
        _einsaetze[e.key as String] = EinsatzStand(sterne: sterne, bestzeit: zeit, gesehen: gesehen == 1);
      }
      _einsatzMerker.addAll((j['merker'] as List).cast<String>());
    } catch (e) {
      debugPrint('Meta: Nachteinsätze nicht lesbar ($e)');
    }
  }

  void _leseGeschichte() {
    try {
      final raw = _get('geschichte');
      if (raw != null && raw.isNotEmpty) _geschichte.addAll((jsonDecode(raw) as List).cast<String>());
    } catch (e) {
      debugPrint('Meta: Geschichte nicht lesbar ($e)');
    }
  }

  void _leseEinladungen() {
    try {
      final raw = _get('einladungen');
      if (raw == null || raw.isEmpty) return;
      for (final e in (jsonDecode(raw) as Map).entries) {
        _einladungen[e.key as String] = (e.value as Map).cast<String, String>();
      }
    } catch (e) {
      debugPrint('Meta: Einladungen nicht lesbar ($e)');
    }
  }

  void _leseVorbereitung() {
    try {
      final raw = _get('vorbereitung');
      if (raw == null || raw.isEmpty) return;
      for (final e in (jsonDecode(raw) as Map).entries) {
        _vorbereitet[e.key as String] = {...(e.value as List).cast<String>()};
      }
    } catch (e) {
      debugPrint('Meta: Zeitplan nicht lesbar ($e)');
    }
  }

  void _write() {
    _put(
      'progress',
      jsonEncode({
        'xp': _xp,
        'streak': _streak,
        'best': _bestStreak,
        'last': _lastDay,
        'daily': _dailyDone,
        'endings': {for (final e in _endings.entries) e.key: e.value.toList()},
        'story': _storySolved.toList(),
        'solved': _solvedScenarios.toList(),
        'ach': _achievements.toList(),
        'stats': _stats,
      }),
    );
  }
}
