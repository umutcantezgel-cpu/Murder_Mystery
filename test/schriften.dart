import 'dart:convert';

import 'package:flutter/services.dart';

/// Lädt alle Schriften des Spiels, wie sie in `pubspec.yaml` stehen, für Tests, die Breiten messen
/// oder Bilder machen. In `tester.runAsync` oder `setUpAll` aufrufen.
Future<void> ladeSchriften() async {
  final familien = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in familien.cast<Map<String, dynamic>>()) {
    final lader = FontLoader(f['family'] as String);
    for (final s in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
      lader.addFont(rootBundle.load(s['asset'] as String));
    }
    await lader.load();
  }
}
