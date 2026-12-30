import 'dart:convert';

import '../scenario/gestalt.dart';
import '../scenario/scenario_def.dart';
import 'kanon/kanon.dart';
import 'karte.dart';

/// Baut aus dem Party-Kanon ein Szenario im Format des Mordakte-Renderers
/// (`ScenarioDef`-JSON). Grundlage ist ein vorhandenes Szenario als Vorlage,
/// damit alle Pflichtfelder gefüllt sind; Karte, Thema und Figuren kommen aus
/// dem Kanon. Spiellogik der Vorlage wird nicht benutzt: Hotspots sind die
/// Ziele der neun Entscheidungen ([PartyKarte]), Gegenstände sind leer.
///
/// [welt] ist die optionale Darstellungsschicht `content/welt/<akte>/welt.json`
/// (nur Bild, keine Spiellogik): `aussen` nennt Räume unter freiem Himmel
/// (Fassaden, Wetter), `wetter` ersetzt das Wetter der Akte, `kulisse` wählt
/// die Umgebung jenseits der Karte (`ThemeDef.backdrops`), `moebel` stellt
/// etwas dazu, das nur zu sehen ist, etwa den Stuhl, auf dem jemand sitzt. Böden
/// kommen aus `raeume.json` (`boden`).
Map<String, dynamic> partySzenarioJson(Kanon kanon, Map<String, dynamic> vorlage, {String id = 'party_schlosskeller', Map<String, Object?>? welt}) {
  final aussen = {...((welt?['aussen'] as List?) ?? const []).cast<String>()};
  final j = jsonDecode(jsonEncode(vorlage)) as Map<String, dynamic>;
  final g = kanon.graph;
  final karte = g.karte;
  final setting = kanon.json['setting.json']!;
  final fall = kanon.fall;
  final spawnOrt = g.orte[(kanon.figurenJson['detektiv'] as Map)['ermittlungsOrt'] as String]!;

  j['id'] = id;
  j['title'] = {'de': fall['titel']};
  j['tagline'] = {'de': fall['untertitel']};
  j['synopsis'] = {'de': setting['schauplatz']};
  // Darstellung je Akte (`setting.darstellung`); fehlend: Schlosskeller-Gewölbe.
  final darstellung = ((setting['darstellung'] as Map?) ?? const {}).cast<String, Object?>();
  j['theme'] = {
    'palette': (darstellung['palette'] as Map?)?.cast<String, Object?>() ?? {
      'background': '#070608',
      'floor': '#4f4842',
      'floorAlt': '#454039',
      'wall': '#2b2521',
      'wallTop': '#4a4038',
      'trim': '#7d6242',
      'accent': '#ff9329',
      'light': '#ffc27a',
      'danger': '#b3263a',
      'text': '#f1ede4',
      'fog': '#15120f',
    },
    'weather': welt?['wetter'] ?? darstellung['wetter'] ?? 'none',
    'lightning': darstellung['blitze'] ?? false,
    'backdrop': welt?['kulisse'] ?? 'none',
    if (welt?['kutschen'] == true) 'kutschen': true,
    'dayAmbient': darstellung['tagLicht'] ?? 0.62,
    'nightAmbient': darstellung['nachtLicht'] ?? 0.06,
  };
  j['map'] = {
    'rows': karte.rows,
    'rooms': [
      for (final r in g.raeume.values)
        {
          'id': r.id,
          'name': {'de': r.anzeigename},
          'x': r.x,
          'y': r.y,
          'w': r.b,
          'h': r.l,
          'floor': r.boden.isEmpty ? 'stone' : r.boden,
          if (aussen.contains(r.id)) 'outdoor': true,
        },
    ],
    'props': [...partyProps(kanon), ...?(welt?['moebel'] as List?)],
    if (g.bauten.isNotEmpty) 'bauten': [for (final b in g.bauten) b.toJson()],
    'spawn': [
      [spawnOrt.x.floor(), spawnOrt.y.floor()],
    ],
    'councilRoom': darstellung['ratsraum'] ?? 'thekensaal',
  };
  j['hotspots'] = PartyKarte(kanon).hotspotJson();
  j['items'] = <Object>[];
  final vorlageVerdaechtige = [for (final s in (vorlage['suspects'] as List)) s as Map<String, dynamic>];
  final figuren = _kartenFiguren(kanon);
  final plaetze = _vorlagenPlaetze(figuren, vorlage);
  final suspects = <Map<String, dynamic>>[];
  for (var i = 0; i < figuren.length; i++) {
    final f = figuren[i];
    final ort = g.orte[f['ermittlungsOrt'] as String]!;
    final ausVorlage = plaetze[i] == null ? null : vorlageVerdaechtige[plaetze[i]!];
    suspects.add({
      'id': ausVorlage?['id'] ?? f['id'],
      'name': {'de': f['name']},
      'role': {'de': f['roleTitle']},
      'bio': {'de': f['motiveAndConflict'] ?? ''},
      'look': renderLook(f),
      'x': ort.x.floor(),
      'y': ort.y.floor(),
      'traits': ausVorlage?['traits'] ?? <String, String>{},
      'candidate': f['isPotentialKiller'] == true,
      'motives': ausVorlage?['motives'] ?? <String>[],
      'weapons': ausVorlage?['weapons'] ?? <String>[],
      'witness': true,
      'lines': <String, Object>{},
    });
  }
  j['suspects'] = suspects;
  return j;
}

/// Möbel des Partymodus für den Renderer (F4-ORCH-06): dieselben Kacheln und
/// dieselbe Begehbarkeit wie das Kanon-Raster, aber eigene Darstellungen ohne
/// Flaschen; dazu der Ascheneimer und der umgestoßene Kerzenständer vor der
/// Vorratstür als begehbares Dekor (Kanon: gegenstaende.json).
///
/// Was in seinem Namen mehr sagt als seine Art (Telefonzelle, Jukebox,
/// Schrankkoffer), bekommt eine `gestalt` ([gestaltNach]).
List<Map<String, Object?>> partyProps(Kanon kanon) {
  final g = kanon.graph;
  // Auf einer Kachel kann etwas Flaches unter etwas Stehendem liegen (die Löcher unter dem Briefkasten).
  bool istFlach(String typ) => typ == 'rug' || typ == 'puddle';
  final unten = {for (final e in g.einrichtung.values) if (istFlach(e.typ)) (e.x, e.y): e};
  final anStelle = {...unten, for (final e in g.einrichtung.values) if (!istFlach(e.typ)) (e.x, e.y): e};
  // Aneinandergestellte Tische sind eine gedeckte Tafel; Tische, deren Name
  // schon sagt, was darauf liegt, bleiben für sich.
  String? gestalt(String typ, int x, int y) {
    final e = (istFlach(typ) ? unten : anStelle)[(x, y)];
    return e == null ? null : gestaltNach(typ: typ, id: e.id, name: e.urname);
  }

  final tische = {
    for (final p in g.karte.props)
      if (p.type == 'table' && gestalt('table', p.x, p.y) == null) (p.x, p.y),
  };
  bool inReihe(PropDef p) =>
      tische.contains((p.x, p.y)) && [(1, 0), (-1, 0), (0, 1), (0, -1)].any((r) => tische.contains((p.x + r.$1, p.y + r.$2)));
  String typ(PropDef p) {
    final e = anStelle[(p.x, p.y)];
    final id = e?.id ?? '';
    if (id.startsWith('linkes_buffet') || id.startsWith('rechtes_buffet')) return 'party_buffet';
    if (p.type == 'table' && (id.contains('tafel') || inReihe(p))) return 'party_tafel';
    return switch (id) {
      'teekocher' => 'party_teekocher',
      'kaffeemaschine' => 'party_kaffee',
      'anrichte' || 'anrichte_ost' => 'party_anrichte',
      'kamin' => 'party_kamin',
      'wendeltreppe' => 'party_wendeltreppe',
      'ruestung' => 'party_ruestung',
      'jackenstaender' => 'party_jackenstaender',
      _ when id.startsWith('theke_') => 'party_theke',
      _ => p.type,
    };
  }

  Map<String, Object?> ding(PropDef p) {
    final art = typ(p);
    return {'type': art, 'x': p.x, 'y': p.y, 'gestalt': ?gestalt(art, p.x, p.y)};
  }

  // Flaches Dekor, das der Raumplan begehbar lässt: Läufer und Pfützen. Viele
  // Pfützen nebeneinander sind das Schwimmbecken.
  final flach = [
    for (final e in g.einrichtung.values)
      if (!e.blockiert && istFlach(e.typ)) e,
  ];
  final nass = {for (final e in flach) if (e.typ == 'puddle' && gestalt(e.typ, e.x, e.y) == null) (e.x, e.y)};
  bool imBecken(int x, int y) => nass.contains((x, y)) && [(1, 0), (-1, 0), (0, 1), (0, -1)].where((r) => nass.contains((x + r.$1, y + r.$2))).length >= 2;

  // Den umgestoßenen Kerzenständer gibt es nur im Schlosskeller.
  final ks = kanon.gegenstaende.where((x) => x['id'] == 'kerzenstaender').firstOrNull;
  final ksOrt = ks == null ? null : (ks['lage'] as Map?)?['ort'] as String?;
  final liegt = ksOrt == null ? null : g.orte[ksOrt];
  final eimer = g.einrichtung['ascheneimer'];
  return [
    for (final p in g.karte.props) ding(p),
    for (final e in flach) {'type': e.typ == 'puddle' && imBecken(e.x, e.y) ? 'becken' : e.typ, 'x': e.x, 'y': e.y, if (e.typ == 'puddle') 'gestalt': ?gestalt(e.typ, e.x, e.y)},
    if (eimer != null) {'type': 'party_ascheneimer', 'x': eimer.x, 'y': eimer.y},
    if (liegt != null) {'type': 'party_kerzenstaender', 'x': liegt.x.floor(), 'y': liegt.y.floor()},
  ];
}

List<Map<String, Object?>> _kartenFiguren(Kanon kanon) => [
      (kanon.figurenJson['opfer'] as Map).cast<String, Object?>(),
      ...kanon.figuren,
    ];

/// Welchen Verdächtigen der Vorlage jede Figur vertritt (`null`: keinen).
/// Alle Kennungen der Vorlage bleiben vergeben, damit deren Querverweise
/// gültig sind. Heißt eine Figur wie jemand aus der Vorlage, behält sie ihren
/// Platz; sonst trügen zwei Figuren dieselbe Kennung und stünden auf der Karte
/// an derselben Stelle. Die übrigen Plätze gehen der Reihe nach an die ersten
/// Figuren.
List<int?> _vorlagenPlaetze(List<Map<String, Object?>> figuren, Map<String, dynamic> vorlage) {
  final v = [for (final s in (vorlage['suspects'] as List)) (s as Map)['id'] as String];
  final eigen = [for (final f in figuren) v.indexOf(f['id'] as String)];
  final frei = [for (var i = 0; i < v.length; i++) if (!eigen.contains(i)) i].iterator;
  return [for (final e in eigen) e >= 0 ? e : frei.moveNext() ? frei.current : null];
}

/// Renderer-Kennung je Kanon-Person (Opfer und Rollen), eindeutig; einige
/// tragen Kennungen der Vorlage (siehe [_vorlagenPlaetze]).
Map<String, String> partyNpcKennungen(Kanon kanon, Map<String, dynamic> vorlage) {
  final v = [for (final s in (vorlage['suspects'] as List)) (s as Map)['id'] as String];
  final figuren = _kartenFiguren(kanon);
  final plaetze = _vorlagenPlaetze(figuren, vorlage);
  return {for (final (i, f) in figuren.indexed) f['id'] as String: plaetze[i] == null ? f['id'] as String : v[plaetze[i]!]};
}

/// Renderer-Aussehen einer Figur aus den Kanon-Feldern (`look`), mit
/// Farbcode als Mantelfarbe.
Map<String, String> renderLook(Map<String, Object?> f) {
  final look = (f['look'] as Map?)?.cast<String, Object?>() ?? const {};
  final optik = (f['visualSpecs'] as Map?)?.cast<String, Object?>() ?? const {};
  final kleidung = optik['outfit'] ?? optik['baseOutfit'];
  final merkmale = [optik['distinguishingFeature'], optik['silhouette'], ...?(optik['accessories'] as List?)].whereType<String>().join('. ');
  return {
    'coat': f['colorCode'] as String,
    'skin': look['haut'] as String? ?? '#d9b08c',
    'hair': look['haar'] as String? ?? '#3b2a20',
    'hat': switch (look['kopf'] as String?) {
      null || 'detektivhut' => 'fedora',
      final k => k,
    },
    'build': look['statur'] as String? ?? 'normal',
    'outfit': look['schnitt'] as String? ?? 'suit',
    if (look['kopftuchFarbe'] != null) 'headColor': look['kopftuchFarbe'] as String,
    if (f['geschlecht'] is String) 'gender': f['geschlecht'] as String,
    if (kleidung is String) 'clothing': kleidung,
    if (merkmale.isNotEmpty) 'feature': merkmale,
  };
}
