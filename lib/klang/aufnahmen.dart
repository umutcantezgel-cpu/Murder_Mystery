import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:mordakte_klang/mordakte_klang.dart' show musikDatei;

import 'klang.dart' show Klang;

/// Ein Geräusch in einer vorgelesenen Szene: Bei [ms] der Aufnahme erklingt
/// [klang] ([mal]-mal), der Erzähler schweigt dafür [halt] Millisekunden.
typedef Einsatz = ({int ms, String klang, double laut, int halt, int mal});

/// Liest einen [Einsatz], wie ihn die Werkstatt schreibt: `[ms, klang, laut, halt, mal]`.
Einsatz einsatzAus(Object? roh) => switch (roh) {
  [int ms, String klang, num laut, int halt, int mal] => (ms: ms, klang: klang, laut: laut.toDouble(), halt: halt, mal: mal),
  _ => throw FormatException('Einsatz erwartet: $roh'),
};

/// Aufnahmen der Erzählerstimme: welche Bausteine welcher Akte eingesprochen
/// sind. Gebacken von `packages/mordakte_klang/werkstatt/stimme.py` nach
/// `assets/klang/stimme/<akte>/`, dazu ein Verzeichnis mit einer Prüfsumme je
/// Text.
///
/// Eine Aufnahme gilt nur für den Wortlaut, mit dem sie entstand. Ändert sich
/// ein Text, schweigt sie, bis die Werkstatt ihn neu eingesprochen hat.
class Aufnahmen {
  Aufnahmen._();

  static final Aufnahmen instanz = Aufnahmen._();

  static const _ordner = 'assets/klang/stimme';

  Map<String, Map<String, int>> _verzeichnis = const {};
  Map<String, List<Einsatz>> _einsaetze = const {};

  /// Sprache der Erzähltexte (`de`, `en`). Andere Sprachen liegen unter
  /// `assets/klang/stimme/<sprache>/<akte>/`.
  String sprache = 'de';

  /// Mit welcher Stimme spricht, wen man selbst spielt (`hell`, `dunkel`)? `null`: gar nicht, dann liest man es selbst.
  String? eigene;

  String _platz(String akte) => sprache == 'de' ? akte : '$sprache/$akte';

  /// Liegt die Aufnahme auf diesem Gerät? Ohne Auskunft stecken alle in der
  /// App. Wer Aufnahmen nachlädt, trägt sich hier und in [ort] ein; was noch
  /// fehlt, liest die Gerätestimme.
  bool Function(String pfad)? da;

  /// Datei einer nachgeladenen Aufnahme, `null`, wenn sie in der App steckt.
  String? Function(String pfad)? ort;

  /// Wartet auf eine Datei, die gerade geholt wird; `false`, wenn sie nicht kommt.
  Future<bool> Function(String pfad)? kommt;

  /// Holt Dateien, die bald gebraucht werden, schon einmal im Voraus.
  void Function(Iterable<String> pfade)? bald;

  String? _wennDa(String pfad) => da?.call(pfad) ?? true ? pfad : null;

  /// Liest das Verzeichnis. Fehlt es, gibt es keine Aufnahmen.
  Future<void> laden() async {
    try {
      final roh = jsonDecode(await rootBundle.loadString('$_ordner/index.json')) as Map<String, dynamic>;
      _verzeichnis = {for (final e in roh.entries) e.key: (e.value as Map).cast<String, int>()};
    } catch (e) {
      debugPrint('Keine Erzählerstimme: $e');
    }
    try {
      einsaetzeLesen(await rootBundle.loadString('$_ordner/einsaetze.json'));
    } catch (e) {
      debugPrint('Keine Geräusche zur Erzählerstimme: $e');
    }
  }

  /// Liest, wann in welcher Aufnahme ein Geräusch fällt (werkstatt/einsaetze.py).
  /// Gilt nur für den Wortlaut, an dem gemessen wurde.
  @visibleForTesting
  void einsaetzeLesen(String json) {
    _einsaetze = {
      for (final MapEntry(key: platz, value: texte) in (jsonDecode(json) as Map<String, dynamic>).entries)
        for (final MapEntry(key: kennung, value: Map szene) in (texte as Map<String, dynamic>).entries)
          if (_verzeichnis[platz]?[kennung] == szene['p'])
            '$_ordner/$platz/${_name(kennung)}.ogg': [...(szene['e'] as List).map(einsatzAus)],
    };
  }

  /// Die Geräusche zur Aufnahme [datei], nach ihrer Stelle geordnet.
  List<Einsatz> einsaetze(String datei) => _einsaetze[datei] ?? const [];

  @visibleForTesting
  set verzeichnis(Map<String, Map<String, int>> wert) => _verzeichnis = wert;

  /// Ist diese Akte eingesprochen?
  bool gibtEs(String akte) => _verzeichnis[_platz(akte)]?.isNotEmpty ?? false;

  String _pfad(String akte, String kennung) => '$_ordner/${_platz(akte)}/${_name(kennung)}.ogg';

  static String _name(String kennung) => kennung.replaceAll(RegExp('[.@]'), '-');

  /// Datei zum Baustein [kennung], wenn die Aufnahme zum [text] passt.
  String? datei(String akte, String kennung, String text) {
    _geraeuscheHolen(_platz(akte));
    return _verzeichnis[_platz(akte)]?[kennung] == pruefsumme(text) ? _wennDa(_pfad(akte, kennung)) : null;
  }

  final _geraeuscheGeholt = <String>{};

  /// Sobald der erste Satz einer Akte gefragt ist, holen Handys alle Geräusche, von denen darin erzählt wird.
  void _geraeuscheHolen(String platz) {
    if (bald == null || !_geraeuscheGeholt.add(platz)) return;
    final hier = '$_ordner/$platz/';
    bald!(_klaenge([for (final e in _einsaetze.entries) if (e.key.startsWith(hier) && !e.key.substring(hier.length).contains('/')) ...e.value]));
  }

  static Set<String> _klaenge(Iterable<Einsatz> folge) => {
    for (final e in folge)
      if (Klang.szenenDatei(e.klang) case final d?) 'assets/klang/${musikDatei(d)}',
  };

  /// Aufnahme des Bausteins [kennung], gleich zu welchem Wortlaut. Nur für
  /// Stellen, die keinen Text dazu zeigen (Kostprobe).
  String? vorhanden(String akte, String kennung) =>
      _verzeichnis[_platz(akte)]?.containsKey(kennung) ?? false ? _wennDa(_pfad(akte, kennung)) : null;

  /// Holt diese Bausteine vor allen anderen, falls sie noch nicht auf dem Gerät liegen.
  void zuerst(String akte, Iterable<String> kennungen) {
    final pfade = [for (final k in kennungen) if (_verzeichnis[_platz(akte)]?.containsKey(k) ?? false) _pfad(akte, k)];
    bald?.call([...pfade, ..._klaenge([for (final p in pfade) ...einsaetze(p)])]);
  }

  /// Sprachen der [ansage]n.
  static const ansageSprachen = {'de', 'en'};

  /// Kurzer Satz des Erzählers, der zu keiner Akte gehört: `tonprobe` und die
  /// Zeitansagen `fuenf1`, `eine1`, `um1` … (werkstatt/ansagen.py). `null`,
  /// wenn es ihn in der Sprache der App nicht gibt.
  String? ansage(String name) => ansageSprachen.contains(sprache) ? '$_ordner/${name}_$sprache.ogg' : null;

  /// Prüfsumme eines Textes. Bleibt unter 2^53 und rechnet damit auch im
  /// Browser genau; dieselbe Rechnung steht in der Werkstatt.
  static int pruefsumme(String text) {
    var h = 7;
    for (final c in text.codeUnits) {
      h = (h * 31 + c) % 4294967291;
    }
    return h;
  }
}
