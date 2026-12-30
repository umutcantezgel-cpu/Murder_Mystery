import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import 'aussage.dart';
import 'beruf.dart';
import 'reise.dart';
import 'tisch.dart';

/// Kapitänin Thora Mewes.
const kapitaenin = LookDef(coat: '#1F2E4A', skin: '#E8C2A4', hair: '#C9CBD0', gender: 'w', hat: 'cap', headColor: '#1F2E4A', clothing: 'Uniform', feature: 'nach hinten gebunden, ohne Brille, glatt rasiert');

/// Jemand aus der Kartei, mal mit und mal ohne Fahrkarte.
class Person {
  const Person({required this.nr, required this.name, required this.weiblich, required this.kann, required this.merkmale, required this.look, required this.wer, required this.grund, required this.karte, required this.stimme});
  final int nr;
  final String name, wer, grund, karte;

  /// Mit wessen Stimme sie im Band `passagiere` spricht.
  final String stimme;
  final bool weiblich;
  final Hilfe kann;
  final Set<Merkmal> merkmale;
  final LookDef look;

  String get vorname => name.split(' ').first;
}

typedef Regelwort = ({String name, String regel});
typedef Wahl = ({String text, String folge, int knoepfe, int geduld, Hilfe? sache});
typedef Begegnung = ({String titel, String text, List<Wahl> wahl});
typedef Logseite = ({String titel, List<String> absaetze});

/// Alle Texte. Kommt aus `content/passagiere/vorrat.json` (geschrieben in `tool/passagiere/`).
class Passagiervorrat {
  Passagiervorrat(Map<String, dynamic> j, String sprache) {
    final s = sprache == 'de' ? 'de' : 'en';
    String t(Object? o) => (o! as Map)[s] as String;
    List<String> alle(Object? o) => [for (final x in o! as List) t(x)];
    leute = [
      for (final (nr, p) in (j['leute'] as List).cast<Map<String, dynamic>>().indexed)
        Person(
          nr: nr,
          name: p['name'] as String,
          weiblich: p['w'] as bool,
          kann: Hilfe.values.byName(p['kann'] as String),
          merkmale: {for (final m in p['merkmale'] as List) Merkmal.values.byName(m as String)},
          look: LookDef.fromJson((p['look'] as Map).cast()),
          wer: t(p['wer']),
          grund: t(p['grund']),
          karte: t(p['karte']),
          stimme: p['stimme'] as String,
        ),
    ];
    _berufe = {
      for (final b in Beruf.values)
        b: switch ((j['berufe'] as Map)[b.name]) {
          final Map m => (
            w: ((m['name'] as Map)[s] as Map)['w'] as String,
            m: ((m['name'] as Map)[s] as Map)['m'] as String,
            regel: t(m['regel']),
            saetze: {for (final e in (m['saetze'] as Map).entries) e.key as String: alle(e.value)},
          ),
          _ => throw FormatException('Beruf ${b.name}'),
        },
    };
    gedichte = alle(j['gedichte']);
    Regelwort wort(Object? o) => (name: t((o! as Map)['name']), regel: t((o as Map)['regel']));
    tricks = {for (final x in Trick.values) x: wort((j['tricks'] as Map)[x.name])};
    trickViele = {for (final x in Trick.values) x: t(((j['tricks'] as Map)[x.name] as Map)['viele'])};
    wetter = {for (final x in Wetter.values) x: wort((j['wetter'] as Map)[x.name])};
    hilfen = {for (final x in Hilfe.values) x: wort((j['hilfen'] as Map)[x.name])};
    sachen = {for (final x in Hilfe.values) x: t(((j['hilfen'] as Map)[x.name] as Map)['sache'])};
    stationen = {for (final x in Stationsart.values) x: wort((j['stationen'] as Map)[x.name])};
    routen = {for (final x in Route.values) x: wort((j['routen'] as Map)[x.name])};
    haefen = {for (final x in Route.values) x: alle((j['haefen'] as Map)[x.name])};
    wind = [for (final x in j['wind'] as List) wort(x)];
    empoert = alle(j['empoert']);
    ertappt = alle(j['ertappt']);
    kapitaeninSagt = {for (final e in (j['kapitaenin'] as Map).entries) e.key as String: alle(e.value)};
    logbuch = [for (final x in (j['logbuch'] as List).cast<Map>()) (titel: t(x['titel']), absaetze: alle(x['absaetze']))];
    keinePost = alle(j['momme']).first;
    begegnungen = [
      for (final b in (j['begegnungen'] as List).cast<Map>())
        (
          titel: t(b['titel']),
          text: t(b['text']),
          wahl: [
            for (final w in (b['wahl'] as List).cast<Map>())
              (text: t(w['text']), folge: t(w['folge']), knoepfe: w['t'] as int? ?? 0, geduld: w['g'] as int? ?? 0, sache: w['i'] == null ? null : Hilfe.values.byName(w['i'] as String)),
          ],
        ),
    ];
  }

  late final List<Person> leute;
  late final Map<Beruf, ({String w, String m, String regel, Map<String, List<String>> saetze})> _berufe;
  late final Map<Trick, Regelwort> tricks;
  late final Map<Trick, String> trickViele;
  late final Map<Wetter, Regelwort> wetter;
  late final Map<Hilfe, Regelwort> hilfen;
  late final Map<Hilfe, String> sachen;
  late final Map<Stationsart, Regelwort> stationen;
  late final Map<Route, Regelwort> routen;
  late final Map<Route, List<String>> haefen;
  late final List<Regelwort> wind;
  late final List<String> gedichte, empoert, ertappt;
  late final Map<String, List<String>> kapitaeninSagt;
  late final List<Logseite> logbuch;
  late final List<Begegnung> begegnungen;
  late final String keinePost;

  static Future<Passagiervorrat> laden(String sprache) async => Passagiervorrat(jsonDecode(await rootBundle.loadString('content/passagiere/vorrat.json')) as Map<String, dynamic>, sprache);

  String beruf(Beruf b, {required bool weiblich}) => weiblich ? _berufe[b]!.w : _berufe[b]!.m;
  String regel(Beruf b) => _berufe[b]!.regel;

  /// Was jemand am Tisch sagt. Derselbe Platz sagt es immer mit denselben Worten.
  String satz(Aussage a, Beruf b, String Function(int platz) name) {
    final alle = _berufe[b]!.saetze;
    if (a.art == Satzart.stumm) return switch (b) { Beruf.dichter => gedichte[(a.wer * 7 + name(a.wer).length) % gedichte.length], _ => (alle['frage'] ?? const ['…']).first };
    final welche = switch (b) {
      // Bei nur einem ohne Karte gibt es keine Paare, dann schaut man nach links und rechts.
      Beruf.taenzer when a.art == Satzart.zahl => 'p${a.zahl}',
      Beruf.schneider => '${a.merkmal!.name}${a.zahl}',
      _ => '${a.zahl}',
    };
    final saetze = alle[welche] ?? (throw StateError('${b.name} hat keinen Satz für $welche')), namen = [for (final p in a.plaetze) name(p)];
    var text = saetze[a.wer % saetze.length];
    for (final (i, n) in namen.indexed) {
      text = text.replaceAll('{${'ABCDE'[math.min(i, 4)]}}', n);
    }
    return text.replaceAll('{alle}', aufgezaehlt(namen, _en));
  }

  bool get _en => _berufe[Beruf.dichter]!.m == 'Poet';

  static String aufgezaehlt(List<String> namen, bool en) => namen.length < 2 ? namen.join() : '${namen.take(namen.length - 1).join(', ')} ${en ? 'and' : 'und'} ${namen.last}';
}
