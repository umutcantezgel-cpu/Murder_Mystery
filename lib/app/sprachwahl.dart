import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:shared_preferences/shared_preferences.dart';

import '../geraet/stimmlager.dart';
import '../klang/aufnahmen.dart';
import '../l10n/sprache.dart';

/// Merkt sich die gewählte Sprache und kennt, was es in ihr schon gibt.
abstract final class Sprachwahl {
  static const _schluessel = 'mordakte.sprache';

  /// Kürzel und Name, jeder in seiner eigenen Sprache: So findet zurück, wer sich verklickt hat.
  static const sprachen = [('de', 'Deutsch'), ('en', 'English')];

  static bool _bekannt(String? kuerzel) => sprachen.any((s) => s.$1 == kuerzel);

  /// Vor `runApp`: die gewählte Sprache der letzten Sitzung; ohne Wahl die des Geräts
  /// ([fuerGeraet]). `--dart-define=SPRACHE=…` geht vor.
  static Future<void> starten() async {
    sprache.addListener(_stimmeFolgt);
    _stimmeFolgt();
    if (const bool.hasEnvironment('SPRACHE')) return;
    String? gemerkt;
    try {
      gemerkt = (await SharedPreferences.getInstance()).getString(_schluessel);
    } catch (_) {
      // Ohne Speicher entscheidet das Gerät.
    }
    sprache.value = _bekannt(gemerkt) ? gemerkt! : fuerGeraet(WidgetsBinding.instance.platformDispatcher.locales);
  }

  /// Aufnahmen gibt es je Sprache. Fehlen sie, bleibt der Erzähler still, statt deutsch zu sprechen.
  static void _stimmeFolgt() {
    Aufnahmen.instanz.sprache = sprache.value;
    Stimmlager.instanz.sprache = sprache.value;
  }

  /// Die erste Sprache aus der Rangliste des Geräts, die das Spiel spricht, sonst Englisch.
  static String fuerGeraet(List<Locale> liste) =>
      liste.map((l) => l.languageCode).firstWhere(_bekannt, orElse: () => 'en');

  /// Die eigene Sprache, solange dieses Gerät als Gast die des Gastgebers spricht.
  static String? _eigene;

  /// Am Online-Abend kommen Rollen, Fragen und Funde fertig vom Gastgeber. Der Gast liest darum auch
  /// die Oberfläche und die Akte in dessen Sprache. Das wird nicht gespeichert; [zurueck] stellt am
  /// Ende die eigene wieder her.
  static void alsGast(String kuerzel) {
    if (kuerzel == sprache.value || !_bekannt(kuerzel)) return;
    _eigene ??= sprache.value;
    sprache.value = kuerzel;
  }

  static void zurueck() {
    final eigene = _eigene;
    _eigene = null;
    if (eigene != null) sprache.value = eigene;
  }

  static Future<void> setze(String kuerzel) async {
    _eigene = null;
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
