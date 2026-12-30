import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../elstern/vorrat.dart';
import 'flucht.dart';

typedef _J = Map<String, Object?>;

typedef Eisenbahner = ({Figur art, String name, String vorname, String beruf, String kann, String text, LookDef look});

/// Ein Winterabend im eingeschneiten Bahnhof: wer gegenübersitzt, welche Seite man spielt und wie gut die andere denkt.
typedef Abend = ({int nr, bool elster, int schlau, Fluchtplan plan, String titel, String wer, String vor, String gut, String schlecht});

/// Alle Texte von „Vogelfrei“ in einer Sprache (geschrieben in `tool/vogelfrei/`), dazu Städte und Strecken der Elstern.
class Fluchtvorrat {
  Fluchtvorrat(this._j, this.europa);

  static Future<Fluchtvorrat> laden(String sprache, [AssetBundle? bundle]) async {
    final (texte, europa) = await ((bundle ?? rootBundle).loadString('content/vogelfrei/vorrat.json'), Elsternvorrat.laden(sprache, bundle)).wait;
    return Fluchtvorrat(jsonDecode(texte) as _J, europa);
  }

  final _J _j;
  final Elsternvorrat europa;

  /// Ändert sich die Karte, passen zwei Geräte nicht mehr zusammen.
  late final String fassung = 'v1-${europa.staedte.length}-${europa.netz.strecken.length}';

  String _t(Object? paar) => (paar! as List)[europa.sprache == 'de' ? 0 : 1] as String;

  String stadt(String id) => europa.staedte[id]!.name;

  late final List<Eisenbahner> figuren = [
    for (final (i, f) in (_j['figuren']! as List).cast<_J>().indexed)
      (art: Figur.values[i], name: _t(f['name']), vorname: _t(f['name']).split(' ').first, beruf: _t(f['beruf']), kann: _t(f['kann']), text: _t(f['text']), look: LookDef.fromJson(f['look']! as _J)),
  ];

  late final List<Abend> abende = [
    for (final (i, a) in (_j['abende']! as List).cast<_J>().indexed)
      (nr: i, elster: a['seite'] == 'elster', schlau: a['schlau']! as int, plan: Fluchtplan.aus(a['plan'])!, titel: _t(a['titel']), wer: _t(a['wer']), vor: _t(a['vor']), gut: _t(a['gut']), schlecht: _t(a['schlecht'])),
  ];

  late final ({String titel, List<String> text}) morgen = switch (_j['morgen']! as _J) { final m => (titel: _t(m['titel']), text: [for (final t in m['text']! as List) _t(t)]) };

  /// Ein Satz zu [anlass], immer derselbe zur selben Zahl. Mit fortlaufenden Zahlen kommt jeder Satz einmal, bevor sich einer wiederholt.
  String satz(String anlass, int n, {String stadt = '', String wann = '', String wohin = ''}) {
    final alle = (_j['saetze']! as _J)[anlass]! as List;
    return _t(alle[n % alle.length]).replaceAll('{stadt}', stadt).replaceAll('{wann}', wann).replaceAll('{wohin}', wohin);
  }
}
