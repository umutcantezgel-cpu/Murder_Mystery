import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding, WidgetsBindingObserver;
import 'package:shared_preferences/shared_preferences.dart';

import '../geraet/stimmlager.dart';
import '../klang/aufnahmen.dart';
import '../l10n/sprache.dart';

/// Merkt sich die gewählte Sprache und kennt, was es in ihr schon gibt.
abstract final class Sprachwahl {
  static const _schluessel = 'mordakte.sprache';
  static const _schluesselSystem = 'mordakte.sprache.system';
  static const _kanal = MethodChannel('mordakte/geraet');

  /// Kürzel und Name, jeder in seiner eigenen Sprache: So findet zurück, wer sich verklickt hat.
  static const sprachen = [('de', 'Deutsch'), ('en', 'English')];

  static bool _bekannt(String? kuerzel) => sprachen.any((s) => s.$1 == kuerzel);

  /// Vor `runApp`: die gewählte Sprache der letzten Sitzung; ohne Wahl die des Geräts
  /// ([fuerGeraet]). `--dart-define=SPRACHE=…` geht vor.
  ///
  /// Auch das System lässt die Sprache einzelner Apps einstellen (Android ab 13 unter „App-Sprachen“,
  /// iPhone unter „Bevorzugte Sprache“). Es gilt, was zuletzt gewählt wurde, dort oder im Spiel:
  /// [_folgeSystem] vergleicht dafür mit dem Stand, den das Spiel zuletzt gesehen hat.
  static Future<void> starten() async {
    sprache.addListener(_stimmeFolgt);
    _stimmeFolgt();
    if (const bool.hasEnvironment('SPRACHE')) return;
    SharedPreferences? ablage;
    try {
      ablage = await SharedPreferences.getInstance();
    } catch (_) {
      // Ohne Speicher entscheidet das Gerät.
    }
    _ablage = ablage;
    _system = ablage?.getString(_schluesselSystem);
    await _folgeSystem();
    final gemerkt = ablage?.getString(_schluessel);
    if (_bekannt(gemerkt)) {
      sprache.value = gemerkt!;
      // Eine Wahl aus der Zeit, bevor das System davon wusste.
      if (_system == null) await _meldeSystem(gemerkt);
    } else {
      sprache.value = _vomGeraet;
    }
    WidgetsBinding.instance
      ..removeObserver(_beobachter)
      ..addObserver(_beobachter);
  }

  static SharedPreferences? _ablage;
  static final _beobachter = _Sprachbeobachter();

  static String get _vomGeraet => fuerGeraet(WidgetsBinding.instance.platformDispatcher.locales);

  /// Was das System zuletzt für diese App eingestellt hatte; `null`: nichts, dann gilt die Gerätesprache.
  static String? _system;

  /// Hat jemand die Sprache des Spiels in den Einstellungen des Systems geändert, gilt sie ab jetzt.
  /// „Systemstandard“ dort hebt auch die Wahl im Spiel auf.
  static Future<bool> _folgeSystem() async {
    final String? jetzt;
    try {
      jetzt = await _kanal.invokeMethod<String>('sprache');
    } catch (_) {
      return false; // Browser, Rechner und Tests kennen das nicht.
    }
    final neu = _bekannt(jetzt) ? jetzt : null;
    if (neu == _system) return false;
    await _merkeSystem(neu);
    await _merke(neu);
    return true;
  }

  /// Sagt dem System, was im Spiel gewählt wurde, damit in seinen Einstellungen dasselbe steht. Das
  /// iPhone nimmt das nicht entgegen; dort bleibt es bei dem, was das System zuletzt eingestellt hatte.
  static Future<void> _meldeSystem(String kuerzel) async {
    final bisher = _system;
    _system = kuerzel; // Android meldet den Wechsel sofort zurück, das ist dann keine neue Wahl.
    String? jetzt;
    try {
      jetzt = await _kanal.invokeMethod<String>('sprache_setzen', kuerzel);
    } catch (_) {
      jetzt = bisher;
    }
    await _merkeSystem(jetzt);
  }

  static Future<void> _merkeSystem(String? kuerzel) async {
    _system = kuerzel;
    await _lege(_schluesselSystem, kuerzel);
  }

  static Future<void> _merke(String? kuerzel) => _lege(_schluessel, kuerzel);

  static Future<void> _lege(String schluessel, String? wert) async {
    try {
      final ablage = _ablage ??= await SharedPreferences.getInstance();
      wert == null ? await ablage.remove(schluessel) : await ablage.setString(schluessel, wert);
    } catch (_) {
      // Gilt dann bis zum Beenden.
    }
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
    await _merke(kuerzel);
    await _meldeSystem(kuerzel);
  }

  /// Das System meldet eine andere Sprache, während das Spiel offen ist.
  static Future<void> systemGeaendert() async {
    if (!await _folgeSystem()) return;
    final neu = _system ?? _vomGeraet;
    // Am Online-Abend gilt die Sprache des Gastgebers, die neue kommt danach.
    _eigene == null ? sprache.value = neu : _eigene = neu;
  }

  /// Akten, die es in [kuerzel] gibt; `null` heißt alle (Deutsch ist das Original).
  static Future<Set<String>?> akten(String kuerzel, [AssetBundle? bundle]) async {
    if (kuerzel == 'de') return null;
    final felder = jsonDecode(await (bundle ?? rootBundle).loadString('${SprachBuendel.ordner}/felder.json')) as Map<String, Object?>;
    final tafeln = (felder['tafeln'] as Map<String, Object?>?)?[kuerzel] as List<Object?>?;
    return {...?tafeln?.cast<String>()};
  }
}

class _Sprachbeobachter with WidgetsBindingObserver {
  @override
  void didChangeLocales(List<Locale>? locales) => unawaited(Sprachwahl.systemGeaendert());
}
