import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'bande.dart';
import 'jagd.dart';
import 'netz.dart';

typedef _J = Map<String, Object?>;

/// Eine Stadt im Reiseführer. [fakten] sind Paare: was im Buch steht, und was jemand auf der Flucht darüber sagt.
typedef Stadt = ({
  String id,
  String name,
  double x,
  double y,
  String danke,
  List<String> bild,
  List<({Ortsart art, String name})> orte,
  ({String was, String name, String text}) beute,
  List<({String buch, String satz})> fakten,
});

typedef Elster = ({int nr, String name, String vorname, bool weiblich, List<int> zeichen, String karte, String gestaendnis});
typedef Begegnung = ({String wo, String titel, String text, List<({String name, String wirkung, String text})> wahl});

/// Alle Texte der Elstern in einer Sprache, aus `content/elstern/vorrat.json` (geschrieben in `tool/elstern/`).
class Elsternvorrat {
  Elsternvorrat(this._j, this.sprache, [this._karte = const {'land': <Object?>[]}]);

  static Future<Elsternvorrat> laden(String sprache, [AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    final (texte, karte) = await (b.loadString('content/elstern/vorrat.json'), b.loadString('content/elstern/karte.json')).wait;
    return Elsternvorrat(jsonDecode(texte) as _J, sprache, jsonDecode(karte) as _J);
  }

  final _J _j, _karte;

  /// Die Küsten Europas, je Land oder Insel eine Reihe x, y, x, y.
  late final List<List<double>> land = [for (final l in _karte['land']! as List) [for (final z in l as List) (z as num).toDouble()]];
  final String sprache;

  String _t(Object? paar) => (paar! as List)[sprache == 'de' ? 0 : 1] as String;
  static List<_J> _l(Object? x) => (x! as List).cast<_J>();

  late final Map<String, Stadt> staedte = {
    for (final MapEntry(key: id, value: s) in (_j['staedte']! as _J).cast<String, _J>().entries)
      id: (
        id: id,
        name: _t(s['name']),
        x: (s['x']! as num).toDouble(),
        y: (s['y']! as num).toDouble(),
        danke: s['danke']! as String,
        bild: (s['bild']! as List).cast(),
        orte: [for (final o in _l(s['orte'])) (art: Ortsart.values.byName(o['art']! as String), name: _t(o['name']))],
        beute: switch (s['beute']! as _J) { final b => (was: b['was']! as String, name: _t(b['name']), text: _t(b['text'])) },
        fakten: [for (final f in _l(s['fakten'])) (buch: _t(f['buch']), satz: _t(f['satz']))],
      ),
  };

  late final Netz netz = Netz(
    {for (final s in staedte.values) s.id: (x: s.x, y: s.y)},
    {for (final s in staedte.values) s.id: [for (final o in s.orte) o.art]},
    [for (final e in (_j['strecken']! as List).cast<List<Object?>>()) (e[0]! as String, e[1]! as String, e.length > 2)],
  );

  late final List<Elster> bande = [
    for (final (i, e) in _l(_j['bande']).indexed)
      (
        nr: i,
        name: _t(e['name']),
        vorname: _t(e['name']).split(' ').first,
        weiblich: e['w']! as bool,
        zeichen: [for (final z in Zeichen.values) z.werte.indexOf((e['zeichen']! as List)[z.index] as String)],
        karte: _t(e['karte']),
        gestaendnis: _t(e['gestaendnis']),
      ),
  ];
  late final List<List<int>> zeichen = [for (final e in bande) e.zeichen];

  Map<String, Object?> get _reden => _j['reden']! as _J;

  /// Alle Sätze eines Abschnitts aus `reden.txt`.
  List<String> reden(String abschnitt) => [for (final p in _reden[abschnitt]! as List) _t(p)];
  String rede(String abschnitt, int n, [Map<String, String> luecken = const {}]) {
    final alle = reden(abschnitt);
    return alle[n % alle.length].replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => luecken[m[1]] ?? m[0]!);
  }

  /// Wer an so einem Ort steht: Beruf und womit das Gespräch anfängt.
  ({String beruf, String gruss}) zeuge(Ortsart art, int n, {required bool weiblich}) {
    final alle = _l(_reden['leute ${art.name}']), z = alle[n % alle.length];
    return (beruf: _t(z[weiblich ? 'w' : 'm']), gruss: _t(z['gruss']));
  }

  late final Map<Sache, ({String name, String text})> sachen = {
    for (final s in _l(_reden['sachen'])) Sache.values.byName(s['id']! as String): (name: _t(s['name']), text: _t(s['text'])),
  };

  /// Zu welchen Aufgaben aus dem Rätselkabinett es ein Fundstück gibt.
  late final List<String> fundarten = [for (final k in _reden.keys) if (k.startsWith('fund ')) k.substring(5)];

  late final List<Begegnung> abteil = [
    for (final b in _l(_j['abteil']))
      (wo: b['wo']! as String, titel: _t(b['titel']), text: _t(b['text']), wahl: [for (final w in _l(b['wahl'])) (name: _t(w['name']), wirkung: w['wirkung']! as String, text: _t(w['text']))]),
  ];

  late final List<({String titel, List<String> absaetze})> geschichte = [
    for (final s in _l(_j['geschichte'])) (titel: _t(s['titel']), absaetze: [for (final a in s['absaetze']! as List) _t(a)]),
  ];
}
