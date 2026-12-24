import 'dart:convert' show LineSplitter;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../ohrenzeuge/band.dart' show Satz;

/// Wer im Studio steht: ein Mensch mit Namen, nicht seine Rolle.
class Stimme {
  const Stimme(this.id, this.name, this.wer);
  final String id;
  final Satz name, wer;
}

/// Wen jemand im Stück spielt.
class Rolle {
  const Rolle(this.id, this.stimme, this.name);
  final String id, stimme;
  final Satz name;
}

/// Eine Zeile im Manuskript.
sealed class Zeile {
  const Zeile();
}

/// Jemand sagt etwas.
class Rede extends Zeile {
  const Rede(this.rolle, this.text);
  final String rolle;
  final Satz text;
}

/// Musik ([name] `nebelauf` …) oder ein Klang aus dem Studio (`handtasche`).
class Einspiel extends Zeile {
  const Einspiel(this.name, {required this.musik});
  final String name;
  final bool musik;
}

enum Einsatzart {
  /// So oft antippen, wie es dasteht.
  mal,

  /// Läuft ab hier weiter, bis `aus` kommt.
  an,
  aus,

  /// So lange drücken.
  halten,

  /// Nichts anfassen.
  still,

  /// Irgendein Ding, die Schauspieler machen etwas daraus.
  frei,
}

/// Was rot im Manuskript steht.
class Einsatzzeile extends Zeile {
  const Einsatzzeile(this.art, this.text, {this.ding = '', this.mal = 1, this.dauer = Duration.zero, this.antworten = const {}, this.vonAlleine = false});
  final Einsatzart art;
  final Satz text;
  final String ding;
  final int mal;
  final Duration dauer;

  /// Bei `frei`: was wer zu welchem Ding sagt.
  final Map<String, Rede> antworten;

  /// Diesen Einsatz macht jemand anderer.
  final bool vonAlleine;
}

class Folge {
  const Folge({required this.nr, required this.datum, required this.titel, required this.unter, required this.tisch, required this.rollen, required this.teile, required this.schluesse, required this.frage, required this.verdacht, required this.richtig});
  final int nr;
  final Satz datum, titel, unter, frage;

  /// Was auf dem Tisch liegt, von links nach rechts.
  final List<String> tisch;
  final Map<String, Rolle> rollen;

  /// `vor`, `sendung`, `frage`, `falsch`, `abspann`, `nach`.
  final Map<String, List<Zeile>> teile;
  final Map<String, List<Zeile>> schluesse;
  final List<(String, Satz)> verdacht;
  final String richtig;

  /// Eine aus „Nebel in drei Minuten“ (`kurzkrimi.dart`), keine der zehn großen.
  bool get kurz => nr > Programm.anzahl;

  String get id => kurz ? 'kurz.$nr' : 'sendung.${nr.toString().padLeft(2, '0')}';

  /// Das Band mit den Stimmen dieser Folge.
  String get band => kurz ? 'sendung_kurz' : 'sendung_${nr.toString().padLeft(2, '0')}';

  List<Zeile> teil(String name) => teile[name] ?? const [];

  /// Alles, was jemand sagen kann, für die Aufnahme und die Prüfung.
  Iterable<Rede> get reden sync* {
    for (final z in [...teile.values, ...schluesse.values].expand((t) => t)) {
      if (z is Rede) yield z;
      if (z is Einsatzzeile) yield* z.antworten.values;
    }
  }

  /// Wer eine Rolle spricht; die Leute im Studio sprechen sich selbst.
  String stimme(String rolle) => rollen[rolle]?.stimme ?? rolle;
}

/// Ein Satz aus dem Stegreif.
typedef Stegreif = ({String ding, Rede rede});

class Ensemble {
  const Ensemble(this.stimmen, this.falsch, this.fehlt, this.zuviel, this.abbruch);
  final Map<String, Stimme> stimmen;
  final List<Stegreif> falsch, fehlt, zuviel, abbruch;

  Iterable<Rede> get reden => [...falsch, ...fehlt, ...zuviel, ...abbruch].map((s) => s.rede);
}

/// Ein Ding vom Tisch: was es ist, und was man hört.
typedef Dingname = ({Satz ist, Satz klingt});

/// Ein Hörerbrief und die Gelegenheit dazu (`folge:3`, `statt:kokos`, `perfekt` …).
typedef Brief = ({String wann, Satz text, Satz von});

/// Alle Folgen und wer darin spricht, aus `content/auf_sendung/` (Aufbau: siehe dort `LIESMICH.md`).
class Programm {
  const Programm(this.ensemble, this.dinge, this.post, this.folgen);
  final Ensemble ensemble;
  final Map<String, Dingname> dinge;
  final List<Brief> post;
  final List<Folge> folgen;

  static const anzahl = 10;
  static Future<Programm>? _alles;

  static Future<Programm> laden([AssetBundle? bundle]) => _alles ??= () async {
        final b = bundle ?? rootBundle;
        Future<String> hol(String n) => b.loadString('content/auf_sendung/$n.txt');
        final texte = await Future.wait([hol('besetzung'), hol('dinge'), hol('post'), for (var i = 1; i <= anzahl; i++) hol(i.toString().padLeft(2, '0'))]);
        return Programm(liesEnsemble(texte[0]), liesDinge(texte[1]), liesPost(texte[2]), [for (final t in texte.skip(3)) liesFolge(t)]);
      }();

  static Iterable<String> zeilen(String text) => const LineSplitter().convert(text).where((z) => z.trim().isNotEmpty && !z.startsWith('//'));

  static Rede rede(String z) {
    final i = z.indexOf(':');
    if (i < 0) throw FormatException('Wer sagt das?', z);
    return Rede(z.substring(0, i).trim(), Satz.lies(z.substring(i + 1)));
  }

  static Map<String, Dingname> liesDinge(String text) => {
        for (final z in zeilen(text))
          if (z.split(' | ') case [final id, final a, final b, final c, final d]) id: (ist: Satz(a, b), klingt: Satz(c, d)),
      };

  static List<Brief> liesPost(String text) => [
        for (final z in zeilen(text))
          if (z.split(' | ') case [final wann, final a, final b, final c, final d]) (wann: wann.split(' ')[1], text: Satz(a, b), von: Satz(c, d)),
      ];

  static Ensemble liesEnsemble(String text) {
    final stimmen = <String, Stimme>{};
    final becken = <String, List<Stegreif>>{for (final n in ['falsch', 'fehlt', 'zuviel', 'abbruch']) n: []};
    for (final z in zeilen(text)) {
      final w = z.split(' ');
      if (w.first == 'stimme') {
        final t = z.split(' | ');
        stimmen[w[1]] = Stimme(w[1], Satz(t[1], t[2]), Satz(t[3], t[4]));
      } else {
        becken[w.first]!.add((ding: w[1], rede: rede(w.skip(2).join(' '))));
      }
    }
    return Ensemble(stimmen, becken['falsch']!, becken['fehlt']!, becken['zuviel']!, becken['abbruch']!);
  }

  static Folge liesFolge(String text) {
    var nr = 0;
    Satz datum = Satz.leer, titel = Satz.leer, unter = Satz.leer, frage = Satz.leer;
    var tisch = const <String>[], richtig = '';
    final rollen = <String, Rolle>{}, teile = <String, List<Zeile>>{}, schluesse = <String, List<Zeile>>{}, verdacht = <(String, Satz)>[];
    List<Zeile>? teil;
    for (final z in zeilen(text)) {
      final w = z.trim().split(' '), rest = z.trim().substring(w.first.length).trim();
      if (z.startsWith('  ')) {
        // Eine Antwort zum freien Einsatz darüber.
        (teil!.last as Einsatzzeile).antworten[w.first] = rede(rest);
        continue;
      }
      switch (w.first) {
        case 'folge':
          final t = z.split(' | ');
          nr = int.parse(w[1]);
          datum = Satz(t[1], t[2]);
        case 'titel':
          titel = Satz.lies(rest);
        case 'unter':
          unter = Satz.lies(rest);
        case 'tisch':
          tisch = w.skip(1).toList();
        case 'rolle':
          final t = z.split(' | ');
          rollen[w[1]] = Rolle(w[1], w[2], Satz(t[1], t[2]));
        case '>':
          teil = w[1] == 'schluss' ? schluesse[w[2]] = [] : teile[w[1]] = [];
        case 'frage':
          frage = Satz.lies(rest);
        case 'wer':
          verdacht.add((w[1], Satz.lies(rest.substring(w[1].length + 3))));
        case 'richtig':
          richtig = w[1];
        case 'musik' || 'klang':
          teil!.add(Einspiel(w[1], musik: w.first == 'musik'));
        case '!' || '~':
          teil!.add(einsatz(rest, vonAlleine: w.first == '~'));
        default:
          teil!.add(rede(z));
      }
    }
    return Folge(nr: nr, datum: datum, titel: titel, unter: unter, tisch: tisch, rollen: rollen, teile: teile, schluesse: schluesse, frage: frage, verdacht: verdacht, richtig: richtig);
  }

  /// `kokos 6 | …`, `erbsen an | …`, `telefon 2s | …`, `still 4s | …`, `frei | …`
  static Einsatzzeile einsatz(String s, {bool vonAlleine = false}) {
    final i = s.indexOf(' | '), w = s.substring(0, i).split(' '), text = Satz.lies(s.substring(i + 3));
    final wie = w.length > 1 ? w[1] : '1';
    if (w.first == 'frei') return Einsatzzeile(Einsatzart.frei, text, antworten: {});
    if (wie == 'an' || wie == 'aus') return Einsatzzeile(wie == 'an' ? Einsatzart.an : Einsatzart.aus, text, ding: w.first, vonAlleine: vonAlleine);
    if (wie.endsWith('s')) {
      final d = Duration(seconds: int.parse(wie.substring(0, wie.length - 1)));
      return w.first == 'still' ? Einsatzzeile(Einsatzart.still, text, dauer: d) : Einsatzzeile(Einsatzart.halten, text, ding: w.first, dauer: d, vonAlleine: vonAlleine);
    }
    return Einsatzzeile(Einsatzart.mal, text, ding: w.first, mal: int.parse(wie), vonAlleine: vonAlleine);
  }
}
