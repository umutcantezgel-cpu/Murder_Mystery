import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../l10n/sprache.dart';

/// Lädt alle Szenarien aus `content/scenarios/*.json` (Assets), samt ihren Übersetzungen.
class ScenarioRepository {
  ScenarioRepository._(this.scenarios);

  final Map<String, ScenarioDef> scenarios;

  static Future<ScenarioRepository> load({bool includeSample = false}) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths = manifest
        .listAssets()
        .where((p) => p.startsWith('content/scenarios/') && p.endsWith('.json'))
        .toList()
      ..sort();
    final defs = await Future.wait(paths.map((path) async {
      final raw = await rootBundle.loadString(path);
      return ScenarioDef.fromJson(await mitUebersetzungen(jsonDecode(raw) as Map<String, Object?>, rootBundle));
    }));
    final result = {for (final def in defs) def.id: def};
    if (includeSample || result.isEmpty) {
      final sample = ScenarioDef.fromJson(jsonDecode(sampleScenarioJson) as Map<String, dynamic>);
      result[sample.id] = sample;
    }
    return ScenarioRepository._(result);
  }
}
