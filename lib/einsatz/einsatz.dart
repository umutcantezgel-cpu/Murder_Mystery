import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../app/einmal.dart';
import '../l10n/sprache.dart';

/// Wie ein Auftrag an seiner Stelle erledigt wird.
enum AufgabenArt { nehmen, legen, ansehen, handgriff }

/// Ein Wächter, wie ihn der Einsatz beschreibt. Orte sind Kennungen aus
/// `raeume.json` (Ort, Möbel, Tür) oder `[x, y]`.
class WachPlan {
  WachPlan(Map<String, Object?> j)
    : id = j['id'] as String,
      name = j['name'] as String,
      look = LookDef.fromJson((j['look'] as Map).cast<String, dynamic>()),
      start = j['start'],
      blick = _blicke[j['blick']] ?? (j['blick'] as num?)?.toDouble() ?? 0.8,
      weg = [for (final h in j['weg'] as List? ?? const []) h is Map ? h.cast<String, Object?>() : {'ort': h}],
      tempo = (j['tempo'] as num? ?? 1.25).toDouble(),
      kreis = j['kreis'] != false,
      schlaeft = j['schlaeft'] == true,
      wenn = j['wenn'] as String?;

  /// Himmelsrichtungen auf der Karte: Osten zeigt im Bild nach rechts unten.
  static const _blicke = {'ost': 0.0, 'sued': 1.5708, 'west': 3.1416, 'nord': -1.5708};

  final String id, name;
  final LookDef look;
  final Object? start;
  final double blick, tempo;
  final List<Map<String, Object?>> weg;
  final bool kreis, schlaeft;
  final String? wenn;
}

/// Eine Tür oder ein Möbel, das verschlossen ist: Es öffnet ein Schlüssel
/// oder ein Handgriff ([szene], etwa ein Dietrich).
class Schloss {
  Schloss(this.id, Map<String, Object?> j)
    : schluessel = j['schluessel'] as String?,
      szene = (j['szene'] as Map?)?.cast<String, Object?>(),
      text = j['text'] as String?,
      wenn = j['wenn'] as String?;

  final String id;
  final String? schluessel, text, wenn;
  final Map<String, Object?>? szene;
}

/// Eine Entscheidung am Ziel. Was man wählt, merkt sich das Haus.
typedef EinsatzWahl = ({String frage, List<({String id, String text, String folge})> optionen});

class Aufgabe {
  Aufgabe(Map<String, Object?> j)
    : id = j['id'] as String,
      titel = j['titel'] as String,
      name = j['name'] as String,
      ort = j['ort'],
      art = AufgabenArt.values.byName(j['art'] as String? ?? 'nehmen'),
      szenen = [for (final z in j['szenen'] as List? ?? const []) (z as Map).cast<String, Object?>()],
      nach = [for (final n in j['nach'] as List? ?? const []) n as String],
      gibt = j['gibt'] as String?,
      gibtName = j['gibtName'] as String?,
      was = j['was'] as String?,
      farbe = j['farbe'] as String?,
      text = j['text'] as String,
      wenn = j['wenn'] as String?,
      wahl = switch (j['wahl']) {
        final Map w => (
          frage: w['frage'] as String,
          optionen: [for (final o in (w['optionen'] as List).cast<Map>()) (id: o['id'] as String, text: o['text'] as String, folge: o['folge'] as String)],
        ),
        _ => null,
      };

  /// [titel] sagt, was zu tun ist („Finde den Schlüssel“), [name], woran man
  /// dort steht („Edmunds Sekretär“), [text], was man danach weiß.
  final String id, titel, name, text;
  final Object? ort;
  final AufgabenArt art;

  /// Handgriffe, einer nach dem anderen.
  final List<Map<String, Object?>> szenen;
  final List<String> nach;

  /// Schlüssel, den man danach hat, und wie er heißt.
  final String? gibt, gibtName, wenn;

  /// Gezeichneter Gegenstand (`fundstuecke`) und seine Farbe.
  final String? was, farbe;
  final EinsatzWahl? wahl;
}

/// Eine Kleinigkeit in einem Möbel, die man nur findet, wenn man nachsieht.
class EinsatzFund {
  EinsatzFund(Map<String, Object?> j)
    : id = j['id'] as String,
      ort = j['ort'] as String,
      name = j['name'] as String,
      text = j['text'] as String,
      was = j['was'] as String,
      farbe = j['farbe'] as String?;
  final String id, ort, name, text, was;
  final String? farbe;
}

/// Ein Ding, das Lärm macht: [tun] steht auf dem Knopf, [weite] sagt, wie weit
/// man es hört, [verzug], wie viele Sekunden es noch wartet (eine Uhr, die man
/// stellt), [laeuft], ob es weiterlärmt, bis jemand es abstellt.
class Geraet {
  const Geraet({required this.tun, this.weite = 8, this.verzug = 0, this.laeuft = false, this.strom = false, this.klang = 'scheppern'});
  Geraet.aus(Map<String, Object?> j)
    : tun = j['tun'] as String,
      weite = (j['weite'] as num? ?? 8).toDouble(),
      verzug = (j['verzug'] as num? ?? 0).toDouble(),
      laeuft = j['laeuft'] == true,
      strom = j['strom'] == true,
      klang = j['klang'] as String? ?? 'scheppern';
  final String tun, klang;
  final double weite, verzug;
  final bool laeuft;

  /// Die Hauptsicherung: Alle Lampen gehen aus, bis jemand sie wieder einlegt.
  final bool strom;
}

/// Ein Nachteinsatz: allein in einem fremden Haus, etwas erledigen und
/// ungesehen wieder hinaus. Er spielt in einer anderen Nacht als die Akte und
/// verrät nichts aus ihr.
class Einsatz {
  Einsatz(this.akte, Map<String, Object?> j)
    : id = j['id'] as String,
      nr = j['nr'] as int,
      titel = j['titel'] as String,
      untertitel = j['untertitel'] as String,
      auftrag = _zeilen(j['auftrag']),
      start = j['start'],
      ausgang = j['ausgang'] ?? j['start'],
      zeit = j['zeit'] as int,
      nachsicht = (j['nachsicht'] as num? ?? 1).toDouble(),
      muenzen = j['muenzen'] as int? ?? 3,
      wachen = [for (final w in j['wachen'] as List) WachPlan((w as Map).cast())],
      schloesser = [for (final MapEntry(:key, :value) in (j['verschlossen'] as Map? ?? const {}).entries) Schloss(key as String, (value as Map).cast())],
      aus = {for (final a in j['aus'] as List? ?? const []) a as String},
      helleRaeume = {for (final a in j['hell'] as List? ?? const []) a as String},
      aufgaben = [for (final a in j['aufgaben'] as List) Aufgabe((a as Map).cast())],
      funde = [for (final f in j['funde'] as List? ?? const []) EinsatzFund((f as Map).cast())],
      verstecke = {for (final MapEntry(:key, :value) in (j['verstecke'] as Map? ?? const {}).entries) key as String: value as String},
      geraete = {for (final MapEntry(:key, :value) in (j['geraete'] as Map? ?? const {}).entries) key as String: Geraet.aus((value as Map).cast())},
      gut = _zeilen((j['ende'] as Map)['gut']),
      gesehen = _zeilen((j['ende'] as Map)['gesehen']);

  static List<String> _zeilen(Object? o) => o is List ? [for (final z in o) z as String] : [o as String];

  final String akte, id, titel, untertitel;
  final int nr;

  /// Der Auftrag, Absatz für Absatz, und wie es ausging, je nachdem, ob
  /// jemand den Eindringling erkannt hat.
  final List<String> auftrag, gut, gesehen;
  final Object? start, ausgang;

  /// Sekunden, unter denen es den Stern für die Zeit gibt.
  final int zeit;

  /// Größer heißt leichter ([Schleichen.nachsicht]).
  final double nachsicht;
  final int muenzen;
  final List<WachPlan> wachen;
  final List<Schloss> schloesser;

  /// Lampen, die schon aus sind.
  final Set<String> aus;

  /// Räume mit Deckenlicht, das sich nur an der Hauptsicherung löschen lässt.
  final Set<String> helleRaeume;
  final List<Aufgabe> aufgaben;
  final List<EinsatzFund> funde;

  /// Möbel, in denen oder hinter denen man verschwindet: Kennung → Name.
  /// Schränke zählen immer dazu.
  final Map<String, String> verstecke;
  final Map<String, Geraet> geraete;
}

/// Wie ein Einsatz ausging. [sterne]: ungesehen, unter der Zeit, alle Funde.
class EinsatzErgebnis {
  const EinsatzErgebnis({required this.sekunden, required this.alarme, required this.ungesehen, required this.schnell, required this.gruendlich});
  final int sekunden, alarme;
  final bool ungesehen, schnell, gruendlich;

  int get sterne => (ungesehen ? 1 : 0) + (schnell ? 1 : 0) + (gruendlich ? 1 : 0);
}

/// Alle Einsätze, nach Häusern.
/// Die drei Nächte eines Hauses mit ihrer Überschrift.
class EinsatzHaus {
  const EinsatzHaus({required this.akte, required this.titel, required this.text, required this.naechte});
  final String akte, titel, text;
  final List<Einsatz> naechte;
}

abstract final class Einsaetze {
  static const _ordner = 'content/einsaetze';
  static final _geladen = Einmal<List<EinsatzHaus>>();

  /// Alle Einsätze in der Sprache der App, in der Reihenfolge der Häuser.
  static Future<List<Einsatz>> laden([AssetBundle? bundle]) async => [for (final h in await haeuser(bundle)) ...h.naechte];

  /// Kennungen aller Nächte in Spielfolge, ohne die Häuser selbst zu laden: genug für die Startseite.
  static Future<List<String>> kennungen([AssetBundle? bundle]) async {
    final j = jsonDecode(await (bundle ?? rootBundle).loadString('$_ordner/index.json')) as Map;
    return [
      for (final a in j['akten'] as List)
        for (var n = 1; n <= (j['naechte'] as int); n++) '${a}_$n',
    ];
  }

  static Future<List<EinsatzHaus>> haeuser([AssetBundle? bundle]) {
    final b = bundle ?? rootBundle, ordner = sprache.value == 'de' ? _ordner : '$_ordner/${sprache.value}';
    Future<List<EinsatzHaus>> lies() async {
      final akten = (jsonDecode(await b.loadString('$_ordner/index.json')) as Map)['akten'] as List;
      final dateien = await Future.wait([for (final a in akten) b.loadString('$ordner/$a.json')]);
      return [
        for (final (i, d) in dateien.indexed)
          if (jsonDecode(d) case final Map<String, Object?> j)
            EinsatzHaus(
              akte: akten[i] as String,
              titel: (j['haus'] as Map)['titel'] as String,
              text: (j['haus'] as Map)['text'] as String,
              naechte: ausJson(akten[i] as String, j),
            ),
      ];
    }

    return bundle != null ? lies() : _geladen.hole(lies, ordner);
  }

  static List<Einsatz> ausJson(String akte, Map<String, Object?> j) => [for (final e in j['einsaetze'] as List) Einsatz(akte, (e as Map).cast())];
}
