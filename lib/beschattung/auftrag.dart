import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../app/einmal.dart';
import '../game/beschattung_plan.dart';
import '../game/schleichen.dart' show AbschnittArt;
import '../l10n/sprache.dart';
import '../party/daten.dart';

typedef Felder = Map<String, Object?>;

List<T> _liste<T>(Object? o, T Function(Felder j) lies) => [for (final x in o as List? ?? const []) lies((x as Map).cast())];
List<String> _zeilen(Object? o) => o is List ? [for (final z in o) z as String] : [if (o != null) o as String];

/// Eine Zeile eines Gesprächs: Wer spricht (`ich` ist der Detektiv, `` erzählt
/// das Spiel), was, und unter welchem Merker (`!x` heißt nicht).
typedef Zeile = ({String wer, String text, String? wenn});

List<Zeile> _gespraech(Object? o) => [for (final z in (o as List? ?? const []).cast<List>()) (wer: z[0] as String, text: z[1] as String, wenn: z.length > 2 ? z[2] as String? : null)];

/// Jemand auf der Straße mit Namen.
class Strassenperson {
  Strassenperson(Felder j)
    : id = j['id'] as String,
      name = j['name'] as String,
      look = LookDef.fromJson((j['look'] as Map).cast()),
      start = j['start'],
      weg = _liste(j['weg'], StationsPlan.new),
      kreis = j['kreis'] == true,
      tempo = (j['tempo'] as num? ?? 1.35).toDouble(),
      traegt = j['traegt'] as String?,
      erst = j['erst'] as String?,
      folgtBis = j['folgtBis'] as String?;

  final String id, name;
  final LookDef look;
  final Object? start;
  final List<StationsPlan> weg;
  final bool kreis;
  final double tempo;
  final String? traegt, erst, folgtBis;
}

/// Ein Augenblick, der ein Foto wert ist. [wichtig]: Er gehört auf die Wand.
class Augenblick {
  Augenblick(this.id, Felder j)
    : name = j['name'] as String,
      text = j['text'] as String,
      wichtig = j['wichtig'] != false;
  final String id, name, text;
  final bool wichtig;
}

/// Ein Stück des Auftrags auf der Straße, zwischen zwei Einblendungen.
class Abschnitt {
  Abschnitt(Felder j)
    : einblendung = _zeilen(j['einblendung']),
      ziel = Strassenperson((j['ziel'] as Map).cast()),
      personen = _liste(j['personen'], Strassenperson.new),
      start = j['start'],
      hin = j['hin'],
      tipp = j['tipp'] as String?,
      art = AbschnittArt.values.byName(j['art'] as String? ?? 'folgen'),
      wetter = j['wetter'] as String?,
      zeit = j['zeit'] as String?,
      passanten = j['passanten'] as int?,
      verloren = _zeilen(j['verloren']),
      entdeckt = _zeilen(j['entdeckt']),
      nachsicht = (j['nachsicht'] as num? ?? 1.5).toDouble(),
      verlustweite = (j['verlustweite'] as num? ?? 11).toDouble();

  final List<String> einblendung;
  final Strassenperson ziel;
  final List<Strassenperson> personen;
  final Object? start;

  /// Beim Führen: wohin der Detektiv die Person bringen soll.
  final Object? hin;

  /// Was der Detektiv hier wissen sollte, steht am Anfang oben im Bild.
  final String? tipp;
  final AbschnittArt art;
  final String? wetter, zeit;
  final int? passanten;
  final double nachsicht, verlustweite;

  /// Wenn es hier schiefgeht; leer: was für den ganzen Auftrag gilt.
  final List<String> verloren, entdeckt;
}

/// Eine Frage an der Fotowand. [beweis]: Augenblicke, von denen einer auf dem
/// Bild sein muss, mit dem man die Antwort belegt (`wer:x`: Person x, gut zu
/// erkennen); leer: Es geht ohne Bild.
class Wandfrage {
  Wandfrage(Felder j)
    : frage = j['frage'] as String,
      antworten = [for (final a in (j['antworten'] as List).cast<Map>()) (text: a['text'] as String, darauf: a['darauf'] as String, richtig: a['richtig'] == true)],
      beweis = [for (final b in j['beweis'] as List? ?? const []) b as String],
      belegt = j['belegt'] as String? ?? '',
      offen = j['offen'] as String? ?? '';
  final String frage;
  final List<({String text, String darauf, bool richtig})> antworten;
  final List<String> beweis;

  /// Belegt ein Bild mit diesen Leuten und Augenblicken die Antwort?
  bool belegtVon(Map<String, int> leute, Map<String, int> augenblicke) =>
      beweis.any((b) => b.startsWith('wer:') ? (leute[b.substring(4)] ?? 0) >= 2 : augenblicke.containsKey(b));

  /// Was es zeigt, und was man stattdessen sagt, wenn das Bild fehlt.
  final String belegt, offen;
}

typedef Beschluss = ({String id, String text, List<Zeile> folge});

/// Ein Auftrag: Jemand kommt in die Detektei, der Detektiv folgt jemandem durch
/// die Altstadt, macht Bilder und sagt am Ende, was sie zeigen.
class Beschattungsauftrag {
  Beschattungsauftrag(Felder j, {this.gegenden = const {}})
    : id = j['id'] as String,
      nr = j['nr'] as int,
      titel = j['titel'] as String,
      untertitel = j['untertitel'] as String,
      wetter = j['wetter'] as String? ?? 'clear',
      zeit = j['zeit'] as String? ?? 'tag',
      leute = {for (final p in _liste(j['leute'], (j) => j)) p['id'] as String: (name: p['name'] as String, look: LookDef.fromJson((p['look'] as Map).cast()))},
      anfang = _gespraech(j['anfang']),
      woran = j['woran'] as String,
      abschnitte = _liste(j['abschnitte'], Abschnitt.new),
      augenblicke = {for (final MapEntry(:key, :value) in (j['augenblicke'] as Map).entries) key as String: Augenblick(key, (value as Map).cast())},
      wand = _liste(j['wand'], Wandfrage.new),
      wahlFrage = (j['wahl'] as Map?)?['frage'] as String?,
      wahl = [for (final o in ((j['wahl'] as Map?)?['optionen'] as List? ?? const []).cast<Map>()) (id: o['id'] as String, text: o['text'] as String, folge: _gespraech(o['folge']))],
      nachspiel = [for (final n in (j['nachspiel'] as List? ?? const []).cast<Map>()) (wenn: n['wenn'] as String?, zeilen: _gespraech(n['zeilen']))],
      verloren = _zeilen(j['verloren']),
      entdeckt = _zeilen(j['entdeckt']);

  final String id, titel, untertitel, woran;

  /// Namen der Straßen und Plätze, Kennung des Raums → Name.
  final Map<String, String> gegenden;
  final int nr;

  /// `clear`, `rain`, `fog`, `snow`; `tag`, `daemmerung`, `abend`.
  final String wetter, zeit;

  /// Wer in den Gesprächen vorkommt.
  final Map<String, ({String name, LookDef look})> leute;
  final List<Zeile> anfang;
  final List<Abschnitt> abschnitte;
  final Map<String, Augenblick> augenblicke;
  final List<Wandfrage> wand;
  final String? wahlFrage;
  final List<Beschluss> wahl;

  /// Letzte Szene, je nach Merker ([wenn], `!x` heißt nicht).
  final List<({String? wenn, List<Zeile> zeilen})> nachspiel;

  /// Was geschah, wenn die Person fort ist oder den Detektiv anspricht.
  final List<String> verloren, entdeckt;

  Iterable<Augenblick> get wichtige => augenblicke.values.where((a) => a.wichtig);
}

/// Wie ein Auftrag ausging. [sterne]: alle wichtigen Bilder, nie aufgefallen,
/// alle Fragen richtig beim ersten Mal.
class BeschattungsErgebnis {
  const BeschattungsErgebnis({required this.bilder, required this.unauffaellig, required this.richtig});
  final bool bilder, unauffaellig, richtig;
  int get sterne => (bilder ? 1 : 0) | (unauffaellig ? 2 : 0) | (richtig ? 4 : 0);
}

abstract final class Beschattungen {
  static const ordner = 'content/beschattung';
  static final _geladen = Einmal<List<Beschattungsauftrag>>();

  /// Nur die Kennungen, der Reihe nach (für die Startseite).
  static Future<List<String>> kennungen([AssetBundle? bundle]) async =>
      ((jsonDecode(await (bundle ?? rootBundle).loadString('$ordner/index.json')) as Map)['auftraege'] as List).cast<String>();

  /// Alle Aufträge in der Sprache der App.
  static Future<List<Beschattungsauftrag>> laden([AssetBundle? bundle]) {
    final pfad = sprache.value == 'de' ? '$ordner/auftraege.json' : '$ordner/${sprache.value}/auftraege.json';
    Future<List<Beschattungsauftrag>> lies() async => ausJson(jsonDecode(await (bundle ?? rootBundle).loadString(pfad)) as Felder);
    return bundle != null ? lies() : _geladen.hole(lies, pfad);
  }

  /// Lädt beim nächsten Mal neu: Was ein Test geladen hat, gehört zu dessen Uhr.
  @visibleForTesting
  static void vergiss() => _geladen.vergiss();

  static List<Beschattungsauftrag> ausJson(Felder j) {
    final gegenden = (j['gegenden'] as Map).cast<String, String>();
    return _liste(j['auftraege'], (a) => Beschattungsauftrag(a, gegenden: gegenden));
  }

  /// Die Altstadt bei diesem Wetter und zu dieser Zeit.
  static Future<PartyDaten> stadt({required String wetter, required String zeit, AssetBundle? bundle}) async {
    final b = bundle ?? rootBundle;
    Future<Felder> json(String pfad) async => jsonDecode(await b.loadString(pfad)) as Felder;
    const basis = '$ordner/altstadt';
    final [raeume, figuren, setting, welt, wahrnehmung] = await Future.wait([
      for (final d in const ['raeume', 'figuren', 'setting', 'welt']) json('$basis/$d.json'),
      json('content/party/ravensmoor/wahrnehmung.json'),
    ]);
    final vorlage = await json((setting['darstellung'] as Map)['vorlage'] as String);
    return ausDateien(raeume: raeume, figuren: figuren, setting: setting, welt: welt, wahrnehmung: wahrnehmung, vorlage: vorlage, wetter: wetter, zeit: zeit);
  }

  static PartyDaten ausDateien({
    required Felder raeume,
    required Felder figuren,
    required Felder setting,
    required Felder welt,
    required Felder wahrnehmung,
    required Felder vorlage,
    required String wetter,
    required String zeit,
  }) {
    final darstellung = {...(setting['darstellung'] as Map).cast<String, Object?>(), 'wetter': wetter};
    final da = <String, Felder>{
      for (final d in Kanon.grunddateien) d: const {},
      'fall.json': const {'titel': '', 'untertitel': '', 'pfade': <String>[], 'kernverdaechtige': <String>[], 'simulation': false, 'settingId': 'altstadt'},
      'besetzung.json': const {'reihenfolge': <String>[], 'minRollen': 0, 'maxRollen': 0},
      'entscheidungen.json': const {'fakten': <Object?>[], 'entscheidungen': <Object?>[], 'regeln': <Object?>[]},
      'zeitleiste.json': const {'eintraege': <Object?>[]},
      'gegenstaende.json': const {'gegenstaende': <Object?>[]},
      'beobachtungen.json': const {'beobachtungen': <Object?>[]},
      'texte/index.json': const {'dateien': <Object?>[]},
      'wahrnehmung.json': wahrnehmung,
      'raeume.json': raeume,
      'figuren.json': figuren,
      'setting.json': {...setting, 'darstellung': darstellung},
    };
    return PartyDaten.aus((d) => da[d] ?? (throw StateError('Datei fehlt: $d')), vorlage, fall: 'altstadt', welt: welt);
  }
}
