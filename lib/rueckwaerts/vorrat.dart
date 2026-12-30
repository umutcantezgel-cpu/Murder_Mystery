import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../butler/pinsel.dart' show Gast;
import '../puppenhaus/tage.dart' show Nachtkalender;
import 'aufgabe.dart';
import 'aufgaben/telefon.dart' show Gespraech, Wandding;
import 'leute.dart';

typedef _J = Map<String, Object?>;

/// Ein Zimmer auf dem Weg durchs Haus.
typedef Station = ({Art art, int stufe, String ort, String text});

/// Was heute Nacht zurückgebracht wird. [nr] haben nur die zwölf Nächte der Geschichte.
typedef Auftrag = ({
  String kennung,
  int? nr,
  String titel,
  String ding,
  String haus,
  String wirt,
  Gast gesicht,
  List<String> vor,
  List<Station> stationen,
  String da,
  List<String> morgen,
  List<String> warum,
  String foto,
  String mann,
});

typedef Weckruf = ({String frage, List<({String text, String dann})> antworten});

/// Womit eine Nacht beginnt: Aus diesen drei Angaben bauen alle Geräte dasselbe Haus.
typedef Nachtplan = ({String kennung, int saat, List<int> stationen});

/// Alle Texte von „Einbruch rückwärts“ in einer Sprache, geschrieben in `tool/rueckwaerts/`.
class Nachtvorrat {
  Nachtvorrat(this._j, this.sprache);

  static Future<Nachtvorrat> laden(String sprache, [AssetBundle? bundle]) async => Nachtvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/rueckwaerts/vorrat.json')) as _J, sprache);

  /// Passen Aufgaben und Regeln zweier Geräte nicht zusammen, fällt es hieran auf.
  static const fassung = 'r1';
  static const naechte = 12;

  final _J _j;
  final String sprache;

  String _t(Object? paar) => (paar! as List)[sprache == 'de' ? 0 : 1] as String;
  List<String> _alle(Object? paare) => [for (final p in paare! as List) _t(p)];
  late final List<_J> _naechte = (_j['naechte']! as List).cast();
  late final _J _rahmen = _j['rahmen']! as _J;
  late final _J _worte = _j['rufe']! as _J;
  late final _J _saetze = _j['oma']! as _J;

  static int code(Art art, int stufe) => art.index * 10 + stufe;
  static (Art, int)? _auf(int code) => code < 0 || code ~/ 10 >= Art.values.length || code % 10 > 3 ? null : (Art.values[code ~/ 10], code % 10);
  static bool gueltig(List<Object?> codes) => codes.isNotEmpty && codes.length <= 8 && codes.every((c) => c is int && _auf(c) != null);

  // --- Pläne ------------------------------------------------------------------------

  String titel(int nr) => _t(_naechte[nr]['titel']);
  /// Mit großem Anfang, denn es steht allein in seiner Zeile.
  String ding(int nr) => switch (_t(_naechte[nr]['ding'])) { final d => '${d[0].toUpperCase()}${d.substring(1)}' };
  int stationen(int nr) => (_naechte[nr]['stationen']! as List).length;

  Nachtplan nacht(int nr, int saat) => (kennung: 'n$nr', saat: saat, stationen: [for (final s in (_naechte[nr]['stationen']! as List).cast<_J>()) code(Art.values.byName(s['art']! as String), s['stufe']! as int)]);

  /// Für alle derselbe: montags leicht, am Sonntag schwer.
  Nachtplan tag(DateTime tag) {
    final wann = Nachtkalender.schreibe(tag);
    return _gewuerfelt('t$wann', Rng.hashString('rueckwaerts-$wann'), (tag.weekday - 1) ~/ 2);
  }

  Nachtplan frei(int saat, int stufe) => _gewuerfelt('f$stufe', saat, stufe);
  static Nachtplan uebung(Art art, int stufe, int saat) => (kennung: 'p', saat: saat, stationen: [code(art, stufe)]);

  Nachtplan _gewuerfelt(String kennung, int saat, int stufe) {
    final z = RngRandom(Rng(saat + 101)), anruf = _naechte[_haus(saat)]['gespraech'] != null;
    final arten = [for (final a in Art.values) if (a != Art.telefon || anruf) a]..shuffle(z);
    return (kennung: kennung, saat: saat, stationen: [for (final (i, a) in arten.take(4).indexed) code(a, (stufe + const [0, 0, 0, 1][i]).clamp(0, 3))]);
  }

  static int _haus(int saat) => RngRandom(Rng(saat + 7)).nextInt(naechte);

  static int? nrAus(String kennung) => kennung.startsWith('n') ? switch (int.tryParse(kennung.substring(1))) { final n? when n >= 0 && n < naechte => n, _ => null } : null;
  static DateTime? tagAus(String kennung) => kennung.startsWith('t') ? DateTime.tryParse(kennung.substring(1)) : null;
  static bool istUebung(String kennung) => kennung == 'p';

  /// Eine einzelne Aufgabe mitten in einem langen Kapitel, siehe `lib/vierhaendig/`.
  static bool istHaende(String kennung) => kennung == 'h';
  static Nachtplan haende(Art art, int stufe, int saat) => (kennung: 'h', saat: saat, stationen: [code(art, stufe)]);

  // --- Texte ------------------------------------------------------------------------

  Auftrag auftrag(Nachtplan plan) {
    final nr = nrAus(plan.kennung), z = RngRandom(Rng(plan.saat + 303)), haus = nr ?? _haus(plan.saat), n = _naechte[haus];
    String eins(String was) => _t((_rahmen[was]! as List)[z.nextInt((_rahmen[was]! as List).length)]);
    final eigene = nr == null ? const <_J>[] : (n['stationen']! as List).cast<_J>();
    final stationen = <Station>[
      for (final (i, c) in plan.stationen.indexed)
        if (_auf(c) case (final art, final stufe))
          if (i < eigene.length && eigene[i]['art'] == art.name)
            (art: art, stufe: stufe, ort: _t(eigene[i]['ort']), text: _t(eigene[i]['text']))
          else
            () {
              final orte = ((_j['orte']! as _J)[art.name]! as List).cast<_J>(), o = orte[z.nextInt(orte.length)];
              return (art: art, stufe: stufe, ort: _t(o['ort']), text: _t(o['text']));
            }(),
    ];
    if (nr != null) {
      return (
        kennung: plan.kennung,
        nr: nr,
        titel: _t(n['titel']),
        ding: _t(n['ding']),
        haus: _t(n['haus']),
        wirt: _t(n['wirt']),
        gesicht: wirte[n['gesicht']! as int],
        vor: _alle(n['vor']),
        stationen: stationen,
        da: _t(n['da']),
        morgen: _alle(n['morgen']),
        warum: _alle(n['warum']),
        foto: _t(n['foto']),
        mann: _t((_rahmen['mann']! as List)[nr]),
      );
    }
    if (istUebung(plan.kennung)) {
      final keller = _t((_rahmen['wo_uebung']! as List).first).split('. '), art = stationen.first.art;
      return (
        kennung: plan.kennung,
        nr: null,
        titel: name(art),
        ding: '',
        haus: keller.first,
        wirt: '',
        gesicht: wirte[haus],
        vor: [eins('probe_vor')],
        stationen: [(art: art, stufe: stationen.first.stufe, ort: keller.first, text: keller.last)],
        da: '',
        morgen: const [],
        warum: const [],
        foto: '',
        mann: '',
      );
    }
    final a = ((_j['auftraege']! as List).cast<_J>())[z.nextInt((_j['auftraege']! as List).length)];
    return (
      kennung: plan.kennung,
      nr: null,
      titel: _gross(_t(a['ding'])),
      ding: _t(a['ding']),
      haus: _t(n['haus']),
      wirt: _t(n['wirt']),
      gesicht: wirte[n['gesicht']! as int],
      vor: [eins(plan.kennung.startsWith('f') ? 'frei_vor' : 'tag_vor'), _t(a['text'])],
      stationen: stationen,
      da: eins('tag_da'),
      morgen: [eins('tag_morgen')],
      warum: const [],
      foto: '',
      mann: '',
    );
  }

  static String _gross(String s) => s[0].toUpperCase() + s.substring(1);

  Gespraech gespraech(String kennung, int saat) {
    final id = istUebung(kennung) ? null : _naechte[nrAus(kennung) ?? _haus(saat)]['gespraech'] as String?, alle = _j['gespraeche']! as _J;
    final g = alle[id ?? alle.keys.elementAt(RngRandom(Rng(saat + 11)).nextInt(alle.length))]! as _J;
    return (
      dinge: [for (final d in (g['dinge']! as List).cast<_J>()) (was: Wandding.values.byName(d['was']! as String), text: _t(d['text']))],
      fragen: [for (final f in (g['fragen']! as List).cast<_J>()) (frage: _t(f['frage']), ding: f['ding']! as int, antworten: _alle(f['antworten']))],
    );
  }

  String name(Art art) => _t(((_j['arten']! as _J)[art.name]! as _J)['name']);
  /// Mit [akte] ohne Dinge, die es in alten Fällen noch nicht gab.
  String anleitung(Art art, int rolle, {bool akte = false}) {
    final a = (_j['arten']! as _J)[art.name]! as _J, was = rolle == 0 ? 'null' : 'eins';
    return _t((akte ? a['akte_$was'] : null) ?? a[was]);
  }

  /// Was ein Zuruf heißt. Vom Bord im Foto kommt er zusammengesetzt: `f_3` ist ein Platz.
  String ruf(String kennung) => switch (_worte[kennung]) {
    final List w => _t(w),
    _ when kennung.startsWith('f_') => '${_t((_j['platz']! as _J)[kennung.substring(2)])}?',
    _ => kennung,
  };

  /// Ein Satz von Oma. Werte wie `#platz_3` stehen selbst im Vorrat.
  String satz(String was, [Map<String, String> mit = const {}, math.Random? z]) {
    final alle = _saetze[was] as List?;
    if (alle == null) return '';
    var s = _t(alle[(z ?? _z).nextInt(alle.length)]);
    for (final e in mit.entries) {
      s = s.replaceAll('{${e.key}}', _wert(e.value));
    }
    return s.isEmpty ? s : _gross(s);
  }

  static final _z = math.Random();

  String _wert(String w) {
    if (!w.startsWith('#')) return w;
    final [was, name] = w.substring(1).split('_');
    return switch ((_j[was] as _J?)?[name]) { final List p => _t(p), _ => w };
  }

  late final List<Weckruf> wach = [
    for (final w in (_j['wach']! as List).cast<_J>()) (frage: _t(w['frage']), antworten: [for (final a in (w['antworten']! as List).cast<_J>()) (text: _t(a['text']), dann: _t(a['dann']))]),
  ];
  late final List<String> ruhe = _alle(_rahmen['ruhe']);
}
