import 'dart:convert';

import 'package:flutter/services.dart';

import '../augenzeuge/vorrat.dart';
import 'werk.dart';
import 'werke/ahnen.dart';
import 'werke/schnuere.dart';

typedef _Json = Map<String, dynamic>;

/// Alle Worte zum Haus Unruh. Kommt aus `content/unruh/vorrat.json` (geschrieben in `tool/unruh/`).
class Unruhvorrat {
  Unruhvorrat(this._j, this.zeugen, this.sprache);

  static Future<Unruhvorrat> laden(String sprache, [AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    final (j, zeugen) = await (b.loadString('content/unruh/vorrat.json'), Zeugenvorrat.laden(sprache, b)).wait;
    return Unruhvorrat(jsonDecode(j) as _Json, zeugen, sprache);
  }

  final _Json _j;

  /// Die Worte für Gesichter teilt sich die Ahnengalerie mit dem Augenzeugen.
  final Zeugenvorrat zeugen;
  final String sprache;

  String get _s => sprache == 'de' ? 'de' : 'en';
  String _t(Object? text) => (text! as Map)[_s] as String;

  late final _worte = {for (final MapEntry(:key, :value) in (_j['worte']! as _Json).entries) key: [for (final w in value as List) _t(w)]};
  String wort(String liste, int i) => _worte[liste]![i];
  List<String> worte(String liste) => _worte[liste]!;

  /// „rot“ und „rote“.
  String farbe(int i) => wort('farbe', i).split(' / ').first;
  String farbige(int i) => wort('farbe', i).split(' / ').last;

  /// Was der Papagei kennt, in der Sprache des Schranks.
  List<String> papagei(String sprache) => ((_j['papagei']! as Map)[sprache == 'de' ? 'de' : 'en'] as List).cast();

  String _regel(String kopf, String name, [Map<String, String> mit = const {}]) =>
      mit.entries.fold(_t((_j['regeln']! as Map)[kopf][name]), (t, e) => t.replaceAll('{${e.key}}', e.value));

  String frage(Bedingung? b) => switch (b?.frage) {
    null => _regel('frage', 'sonst'),
    Frage.kerzen => _regel('frage', 'kerzen${b!.wert}'),
    Frage.farbe => _regel('frage', 'farbe', {'farbe': wort('knopffarbe', b!.wert)}),
    Frage.wort => _regel('frage', 'wort', {'wort': wort('knopfwort', b!.wert)}),
    Frage.wappen => _regel('frage', 'wappen', {'tier': wort('wappen', b!.wert)}),
    Frage.ungerade => _regel('frage', 'ungerade'),
    final f => _regel('frage', f.name, {'farbe': farbe(b!.wert), 'farbige': farbige(b.wert)}),
  };

  String zieh(Schnurregel r) => switch (r.zieh) {
    Zieh.stelle => _regel('zieh', 'stelle', {'zahl': wort('zahlwort', r.wert)}),
    Zieh.letzte => _regel('zieh', 'letzte'),
    Zieh.ersteFarbe when r.wenn?.frage == Frage.genauEine => _regel('zieh', 'einzige', {'farbige': farbige(r.wert)}),
    final z => _regel('zieh', z.name, {'farbige': farbige(r.wert)}),
  };

  String glocke({required bool halten}) => _regel('glocke', halten ? 'halten' : 'kurz');

  String name(Ahne a) => wort(a.gesicht.weiblich ? 'frauen' : 'maenner', a.name);

  /// Woran man die Person erkennt, je Merkmal: „Hut“ und „Strohhut“.
  List<(String, String)> merkmale(Ahne a) => [for (final m in a.merkmale) (zeugen.griff(m, weiblich: a.gesicht.weiblich), zeugen.teil(m, a.gesicht[m], weiblich: a.gesicht.weiblich))];

  String _seite(Werk w, String was) => _t((_j['seiten']! as Map)[w.name][was]);
  String buchtitel(Werk w) => _seite(w, 'buch');
  String buchtext(Werk w) => _seite(w, 'buchtext');
  String schranktitel(Werk w) => _seite(w, 'schrank');
  String schranktext(Werk w) => _seite(w, 'schranktext');

  int get schraenke => (_j['schraenke']! as List).length;
  String _brief(int i, String was) => _t((_j['schraenke']! as List)[i][was]);
  String schrankname(int i) => _brief(i, 'name');

  /// Liest, wer vor dem Schrank stand.
  String anselm(int i) => _brief(i, 'anselm');

  /// Liest, wer das Handbuch hatte.
  String wilhelmine(int i) => _brief(i, 'wilhelmine');

  List<String> stimmen(String kopf) => [for (final t in (_j['stimmen']! as Map)[kopf] as List) _t(t)];
  String stimme(String kopf, int saat) {
    final alle = stimmen(kopf);
    return alle[saat % alle.length];
  }
}
