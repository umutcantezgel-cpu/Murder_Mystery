import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../klang/aufnahmen.dart';
import '../l10n/sprache.dart';

/// Merkt sich die gewählte Sprache und kennt, was es in ihr schon gibt.
abstract final class Sprachwahl {
  static const _schluessel = 'mordakte.sprache';

  /// Kürzel und Name, jeder in seiner eigenen Sprache: So findet zurück, wer sich verklickt hat.
  static const sprachen = [('de', 'Deutsch'), ('en', 'English')];

  /// Vor `runApp`: die Sprache der letzten Sitzung. `--dart-define=SPRACHE=…` geht vor.
  static Future<void> starten() async {
    sprache.addListener(_stimmeFolgt);
    _stimmeFolgt();
    if (const bool.hasEnvironment('SPRACHE')) return;
    try {
      final gemerkt = (await SharedPreferences.getInstance()).getString(_schluessel);
      if (sprachen.any((s) => s.$1 == gemerkt)) sprache.value = gemerkt!;
    } catch (_) {
      // Ohne Speicher bleibt es bei der Vorgabe.
    }
  }

  /// Aufnahmen gibt es je Sprache. Fehlen sie, bleibt der Erzähler still, statt deutsch zu sprechen.
  static void _stimmeFolgt() => Aufnahmen.instanz.sprache = sprache.value;

  static Future<void> setze(String kuerzel) async {
    sprache.value = kuerzel;
    try {
      await (await SharedPreferences.getInstance()).setString(_schluessel, kuerzel);
    } catch (_) {
      // Gilt dann bis zum Beenden.
    }
  }

  /// Akten, die es in [kuerzel] gibt; `null` heißt alle (Deutsch ist das Original).
  static Future<Set<String>?> akten(String kuerzel, [AssetBundle? bundle]) async {
    if (kuerzel == 'de') return null;
    final felder = jsonDecode(await (bundle ?? rootBundle).loadString('${SprachBuendel.ordner}/felder.json')) as Map<String, Object?>;
    final tafeln = (felder['tafeln'] as Map<String, Object?>?)?[kuerzel] as List<Object?>?;
    return {...?tafeln?.cast<String>()};
  }
}
