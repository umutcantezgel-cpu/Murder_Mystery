import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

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

  /// Sprache der Erzähltexte (`de`, `en`). Andere Sprachen liegen unter
  /// `assets/klang/stimme/<sprache>/<akte>/`.
  String sprache = 'de';

  String _platz(String akte) => sprache == 'de' ? akte : '$sprache/$akte';

  /// Liest das Verzeichnis. Fehlt es, gibt es keine Aufnahmen.
  Future<void> laden() async {
    try {
      final roh = jsonDecode(await rootBundle.loadString('$_ordner/index.json')) as Map<String, dynamic>;
      _verzeichnis = {for (final e in roh.entries) e.key: (e.value as Map).cast<String, int>()};
    } catch (e) {
      debugPrint('Keine Erzählerstimme: $e');
    }
  }

  @visibleForTesting
  set verzeichnis(Map<String, Map<String, int>> wert) => _verzeichnis = wert;

  /// Ist diese Akte eingesprochen?
  bool gibtEs(String akte) => _verzeichnis[_platz(akte)]?.isNotEmpty ?? false;

  String _pfad(String akte, String kennung) => '$_ordner/${_platz(akte)}/${kennung.replaceAll(RegExp('[.@]'), '-')}.ogg';

  /// Datei zum Baustein [kennung], wenn die Aufnahme zum [text] passt.
  String? datei(String akte, String kennung, String text) =>
      _verzeichnis[_platz(akte)]?[kennung] == pruefsumme(text) ? _pfad(akte, kennung) : null;

  /// Aufnahme des Bausteins [kennung], gleich zu welchem Wortlaut. Nur für
  /// Stellen, die keinen Text dazu zeigen (Kostprobe).
  String? vorhanden(String akte, String kennung) =>
      _verzeichnis[_platz(akte)]?.containsKey(kennung) ?? false ? _pfad(akte, kennung) : null;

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
