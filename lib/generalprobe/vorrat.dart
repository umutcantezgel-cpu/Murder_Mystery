import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import 'maeuse.dart' show Mausding;
import 'probe.dart';

typedef _J = Map<String, Object?>;

/// Eine Maus, die immer wiederkommt, sobald insgesamt [ab] Mäuse geklatscht haben.
typedef Stammgast = ({String id, int ab, Mausding hat, String name, String text});

/// Was im Käseblatt steht.
typedef Kritik = ({String titel, List<String> saetze});

/// Alle Texte der Generalprobe in einer Sprache, geschrieben in `tool/generalprobe/`.
class Probenvorrat {
  Probenvorrat(this._j, this.sprache);

  static Future<Probenvorrat> laden(String sprache, [AssetBundle? bundle]) async => Probenvorrat.ausText(await (bundle ?? rootBundle).loadString('content/generalprobe/vorrat.json'), sprache);
  Probenvorrat.ausText(String text, String sprache) : this(jsonDecode(text) as _J, sprache);

  final _J _j;
  final String sprache;

  String _t(Object? paar) => (paar! as List)[sprache == 'de' ? 0 : 1] as String;
  List<String> _zeilen(String was) => [for (final p in (_j['kritik']! as _J)[was]! as List) _t(p)];

  late final String blatt = _zeilen('blatt')[0], unter = _zeilen('blatt')[1], kritiker = _zeilen('blatt')[2];
  late final List<Stammgast> gaeste = [
    for (final g in (_j['gaeste']! as List).cast<_J>()) (id: g['id']! as String, ab: g['ab']! as int, hat: Mausding.values.byName(g['hat']! as String), name: _t(g['name']), text: _t(g['text'])),
  ];

  /// Überschrift nach der Zahl der Mäuse, dann ein Anfang, ein Lob für die beste Nummer, ein Tadel für die schwächste und
  /// ein Schluss. Dieselbe Probe bekommt immer dieselbe Kritik.
  Kritik kritik(Probe p) {
    final w = RngRandom(Rng(p.plan.saat ^ p.maeuse * 7919));
    String aus(String was) => switch (_zeilen(was)) { final z => z[w.nextInt(z.length)] };
    final nach = [...p.beifall.entries]..sort((a, b) => b.value - a.value), beste = nach.first, letzte = nach.last;
    return (
      titel: aus('titel ${Probe.guete(p.maeuse, p.plaetze)}'),
      saetze: [
        aus('anfang'),
        beste.value < 30 ? aus('ohne lob') : aus('lob ${beste.key.name}'),
        if (nach.length > 1) letzte.value >= 80 ? aus('ohne tadel') : aus('tadel ${letzte.key.name}'),
        aus('schluss'),
      ],
    );
  }

  /// Wer beim nächsten Mal dazukommen könnte.
  Stammgast? naechster(int maeuse) => gaeste.where((g) => g.ab > maeuse).firstOrNull;
  int bekannt(int maeuse) => gaeste.where((g) => g.ab <= maeuse).length;
}
