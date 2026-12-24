import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show PropDef, propCatalog;

import '../l10n/sprache.dart';
import '../party/daten.dart';

/// Wo ein Möbel stehen darf.
enum Standort { drinnen, draussen, ueberall }

/// Fächer der Schublade beim Einrichten; [haus] ist, was schon immer hier stand.
enum Moebelgruppe { andenken, sitzen, tische, schraenke, licht, gruen, boden, klang, kurios, hof, haus }

/// Ein Möbel aus dem Katalog (`content/buero/moebel.json`) oder eines, das schon zur Detektei gehört.
class Moebel {
  const Moebel({
    required this.id,
    required this.gruppe,
    required this.art,
    required this.name,
    required this.text,
    this.gestalt,
    this.preis = 0,
    this.anzahl = 1,
    this.farben = const [null],
    this.wo = Standort.drinnen,
    this.nach,
    this.tut,
    this.klang,
    this.fest = false,
    this.heim,
  });

  final String id, art, name, text;
  final Moebelgruppe gruppe;
  final String? gestalt;
  final int preis, anzahl;

  /// Zur Auswahl (`#rrggbb`); `null` ist die Farbe, die es von sich aus hat.
  final List<String?> farben;
  final Standort wo;

  /// Andenken: erst da, wenn dieses Kapitel gelöst ist.
  final String? nach;

  /// Wohin es führt (siehe `taten.dart`) und wie es klingt.
  final String? tut, klang;

  /// Eingebaut, lässt sich nicht verrücken.
  final bool fest;

  /// Wo es stand, als du eingezogen bist.
  final (int, int)? heim;

  bool get teppich => art == 'rug';
  bool get versperrt => propCatalog[art]?.blocks ?? true;
  bool get leuchtet => propCatalog[art]?.light ?? false;

  PropDef alsProp(int x, int y, [int farbe = 0]) => PropDef(type: art, x: x, y: y, gestalt: gestalt, color: farben[farbe % farben.length]);
}

/// Alles, was in deinem Büro stehen kann.
class Moebelkatalog {
  Moebelkatalog(Iterable<Moebel> alle) : alle = {for (final m in alle) m.id: m};
  final Map<String, Moebel> alle;

  Moebel? operator [](String id) => alle[id];

  /// Liest den Katalog und nimmt dazu, was auf der Karte der Detektei schon steht.
  static Future<Moebelkatalog> laden(PartyDaten detektei) async => lies(jsonDecode(await rootBundle.loadString('content/buero/moebel.json')) as Map<String, Object?>, detektei);

  static Moebelkatalog lies(Map<String, Object?> j, PartyDaten detektei) {
    String wort(Object? paar) => (paar as List)[sprache.value == 'de' ? 0 : 1] as String;
    final haus = (j['haus'] as Map).cast<String, Map<String, Object?>>();
    final da = {for (final p in detektei.szenario.map.props) (p.x, p.y): p};
    return Moebelkatalog([
      for (final e in detektei.kanon.graph.einrichtung.values)
        if ((haus[e.id], da[(e.x, e.y)]) case (final h?, final p?))
          Moebel(
            id: e.id,
            gruppe: Moebelgruppe.haus,
            art: p.type,
            gestalt: p.gestalt,
            farben: [p.color, for (final f in h['farben'] as List? ?? const []) '#$f'],
            name: e.name,
            text: wort(h['text']),
            wo: Standort.ueberall,
            tut: h['tut'] as String?,
            klang: h['klang'] as String?,
            fest: h['fest'] == true,
            heim: (e.x, e.y),
          ),
      for (final m in (j['laden'] as List).cast<Map<String, Object?>>())
        Moebel(
          id: m['id'] as String,
          gruppe: Moebelgruppe.values.byName(m['gruppe'] as String),
          art: m['art'] as String,
          gestalt: m['gestalt'] as String?,
          preis: m['preis'] as int,
          anzahl: m['anzahl'] as int? ?? 1,
          farben: switch (m['farben']) { final List f => [for (final x in f) '#$x'], _ => const [null] },
          name: wort(m['name']),
          text: wort(m['text']),
          wo: switch (m['wo']) { 'hof' => Standort.draussen, 'beide' => Standort.ueberall, _ => Standort.drinnen },
          nach: m['nach'] as String?,
          tut: m['tut'] as String?,
          klang: m['klang'] as String?,
        ),
    ]);
  }
}
