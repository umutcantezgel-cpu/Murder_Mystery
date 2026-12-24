import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../meta/meta_store.dart';

/// Bewertung im Store. Auf dem iPhone öffnet sich nach einem gelösten Kapitel hin und wieder das Fenster von Apple;
/// ob und wie oft es wirklich erscheint, entscheidet das System (höchstens dreimal im Jahr). Auf Android steht dafür
/// ein Weg zum Play Store im Profil. Die App fragt vorher nichts und erfährt auch nicht, was jemand dort schreibt.
abstract final class Bewertung {
  static const kanal = MethodChannel('mordakte/geraet');

  /// Erst wer so viele Kapitel gelöst hat, kennt das Spiel gut genug.
  static const abKapiteln = 3;
  static const abstand = Duration(days: 120);

  /// Nur kurz nach einem gelösten Kapitel, nicht irgendwann beim Blättern.
  static const frisch = Duration(minutes: 5);

  static bool get _iphone => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Den Weg in den Store gibt es nur dort, wo die App auch von dort kommt.
  static bool get wegInDenStore => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @visibleForTesting
  static bool faellig(MetaStore m, DateTime jetzt) {
    final zuletzt = m.ermittlungZuletzt, gefragt = m.bewertungGefragt;
    return m.kapitelGeloest >= abKapiteln &&
        zuletzt != null &&
        jetzt.difference(zuletzt).abs() < frisch &&
        (gefragt == null || jetzt.difference(gefragt) > abstand);
  }

  /// Auf der Übersicht der Geschichte, wenn man aus einem Kapitel kommt.
  static void vielleicht(MetaStore m) {
    final jetzt = DateTime.now();
    if (!_iphone || !faellig(m, jetzt)) return;
    m.merkeBewertung(jetzt);
    // Erst die Seite, dann das Fenster.
    Timer(const Duration(milliseconds: 1600), () => _rufe('bewertung'));
  }

  static void oeffneStore() => _rufe('store');

  static void _rufe(String was) => unawaited(kanal.invokeMethod<void>(was).catchError((Object e) => debugPrint('GERAET $was fehler $e')));
}
