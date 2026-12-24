import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../abend/abend_speicher.dart';
import '../meta/meta_store.dart';
import '../meta/progression.dart';

/// Kurzfassung eines Spielstands zum Vergleichen.
typedef SpielstandInfo = ({String? name, int rang, int abende, Loadout ausruestung});

/// Der ganze Spielstand als ein Text, um ihn auf ein anderes Gerät zu bringen
/// (umzug_seite.dart).
///
/// Dazu gehört alles, was unter `mordakte.` im Speicher liegt: Profil, Karten,
/// Akten, Gästelisten, die lange Geschichte und ein laufender Abend. Auf dem
/// Gerät bleibt, was nur dort gilt ([_nurHier]). Neue Spielstände brauchen hier
/// also keinen Eintrag; wer seinen Stand im Arbeitsspeicher hält, liest ihn neu,
/// wenn sich [gewechselt] meldet.
abstract final class Spielstand {
  static const _praefix = 'mordakte.';
  static const _vorher = 'mordakte.umzug.vorher';

  /// Sitze an Online-Abenden, Ton, Anzeige, Sprache: Einstellungen des Geräts.
  static const _nurHier = ['mordakte.netz.', 'mordakte.ton', 'mordakte.rechner.', 'mordakte.anzeige.', 'mordakte.sprache', 'mordakte.server', 'mordakte.umzug.', 'mordakte.beschattungsbild.', 'mordakte.altstadtbild.', 'mordakte.alibibild.'];

  /// Zählt jeden Wechsel des Spielstands.
  static final ValueNotifier<int> gewechselt = ValueNotifier(0);

  static Set<String> _schluessel(SharedPreferences p) => {
        for (final k in p.getKeys())
          if (k.startsWith(_praefix) && !_nurHier.any(k.startsWith)) k,
      };

  static Future<String> packen() async => _packe(await SharedPreferences.getInstance());

  static String _packe(SharedPreferences p) => jsonEncode({
        'mordakte': 1,
        // Der Typ steht dabei: Im Browser wäre 1.0 sonst eine ganze Zahl.
        'werte': {
          for (final k in _schluessel(p))
            k: switch (p.get(k)) {
              final bool w => ['b', w],
              final int w => ['i', w],
              final double w => ['d', w],
              final String w => ['s', w],
              final List<Object?> w => ['l', w],
              _ => null,
            },
        },
      });

  /// Wirft [FormatException], wenn [text] kein Spielstand ist oder aus einer
  /// neueren Fassung der App stammt.
  static Map<String, (String, Object)> _lies(String text) {
    if (jsonDecode(text) case {'mordakte': 1, 'werte': final Map<String, dynamic> werte}) {
      return {
        for (final MapEntry(key: k, value: w) in werte.entries)
          if (k.startsWith(_praefix) && !_nurHier.any(k.startsWith))
            if (w case [final String typ, final Object wert]) k: (typ, wert),
      };
    }
    throw const FormatException('kein Spielstand');
  }

  /// Name, Rang, Zahl der Abende und Aussehen in [text].
  static SpielstandInfo info(String text) {
    final werte = _lies(text);
    Map<String, dynamic> karte(String k) => switch (werte['$_praefix$k']) {
          (_, final String roh) when roh.isNotEmpty => jsonDecode(roh) as Map<String, dynamic>,
          _ => const {},
        };
    final name = werte['${_praefix}name']?.$2 as String?;
    return (
      name: name == null || name.isEmpty ? null : name,
      rang: rankForXp((karte('progress')['xp'] as num? ?? 0).toInt()),
      abende: karte('akten').values.fold(0, (a, s) => a + ((s as Map)['gespielt'] as num? ?? 0).toInt()),
      ausruestung: Loadout.fromJson(karte('loadout')),
    );
  }

  /// Hat jemand auf diesem Gerät schon gespielt?
  static bool belegt(SpielstandInfo i) => i.abende > 0 || i.rang > 0;

  /// Ersetzt den Spielstand dieses Geräts durch [text]. Der bisherige bleibt für
  /// [zurueckholen] liegen.
  static Future<void> einsetzen(String text, MetaStore meta) async {
    final neu = _lies(text);
    final p = await SharedPreferences.getInstance();
    await p.setString(_vorher, _packe(p));
    for (final k in _schluessel(p).difference(neu.keys.toSet())) {
      await p.remove(k);
    }
    for (final MapEntry(key: k, value: (typ, wert)) in neu.entries) {
      await switch (typ) {
        'b' => p.setBool(k, wert as bool),
        'i' => p.setInt(k, (wert as num).toInt()),
        'd' => p.setDouble(k, (wert as num).toDouble()),
        'l' => p.setStringList(k, (wert as List).cast<String>()),
        _ => p.setString(k, wert as String),
      };
    }
    meta.neuLesen();
    await AbendSpeicher.lesen();
    gewechselt.value++;
  }

  /// Der Spielstand, den [einsetzen] zuletzt ersetzt hat.
  static Future<String?> vorheriger() async => (await SharedPreferences.getInstance()).getString(_vorher);

  /// Tauscht den jetzigen mit dem [vorheriger]en Spielstand.
  static Future<void> zurueckholen(MetaStore meta) async {
    final text = await vorheriger();
    if (text != null) await einsetzen(text, meta);
  }
}
