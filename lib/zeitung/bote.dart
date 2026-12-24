import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app/router.dart';
import '../geraet/schnellstart.dart';
import '../l10n/lookup.dart';
import '../puppenhaus/tage.dart';
import 'ausgabe.dart';
import 'stand.dart';

/// Bringt die Zeitung aufs Gerät: Die Schlagzeilen der nächsten Tage liegen bei Android und iPhone bereit, ohne dass die
/// App laufen muss. Daraus wird das Widget auf dem Startbildschirm (Android) und, nur wenn es jemand einschaltet, eine
/// Meldung am Tag. Alles entsteht auf dem Gerät, nichts geht ins Netz.
abstract final class Zeitungsbote {
  static const _kanal = Schnellstart.kanal;

  static bool get gibtEs => Schnellstart.gibtEs;
  static bool get hatWidget => gibtEs && defaultTargetPlatform == TargetPlatform.android;

  /// So viele Tage im Voraus. Wer die App danach nicht wieder öffnet, hört auch nichts mehr von ihr.
  static const tage = 14;

  static String? _zuletzt;

  @visibleForTesting
  static void vergessen() => _zuletzt = null;

  static Map<String, Object?> angaben(L l, Blattvorrat v, Zeitungsstand s, DateTime heute) {
    final stunde = s.klopftUm;
    return {
      'klopft': stunde != null,
      'kanal': l.zeitung_bote_kanal,
      'kopf': l.zeitung_titel,
      'leer': l.zeitung_bote_leer,
      'adresse': '${AppAdresse.anfang}${Routes.zeitung}',
      'ausgaben': [
        for (var i = 0; i < tage; i++)
          if (DateTime(heute.year, heute.month, heute.day + i) case final tag)
            {
              'tag': Nachtkalender.schreibe(tag),
              'datum': DateFormat.MMMMEEEEd(v.sprache).format(tag),
              'titel': Ausgabe.titelseite(tag, v).$1.titel,
              'dazu': s.gelesen(Nachtkalender.schreibe(tag))
                  ? l.zeitung_gelesen
                  : switch (tag.weekday) { DateTime.monday => l.zeitung_bote_krimi_neu, DateTime.sunday => l.zeitung_bote_krimi_ende, _ => l.zeitung_bote_dazu },
              // Was schon gelöst ist, muss nicht mehr anklopfen.
              if (stunde != null && !s.gelesen(Nachtkalender.schreibe(tag))) 'zeit': DateTime(tag.year, tag.month, tag.day, stunde).millisecondsSinceEpoch,
            },
      ],
    };
  }

  /// Legt die nächsten Ausgaben bereit. Unverändertes geht nicht noch einmal ans Gerät.
  static Future<void> bringe(L l, Zeitungsstand s, String sprache) async {
    if (!gibtEs) return;
    try {
      final text = jsonEncode(angaben(l, await Blattvorrat.laden(sprache), s, Nachtkalender.heute));
      if (text == _zuletzt) return;
      _zuletzt = text;
      await _kanal.invokeMethod<void>('zeitung', text);
    } catch (e) {
      debugPrint('GERAET zeitung fehler $e');
    }
  }

  static Future<bool> _frage(String was) async {
    try {
      return await _kanal.invokeMethod<bool>(was) ?? false;
    } catch (e) {
      debugPrint('GERAET $was fehler $e');
      return false;
    }
  }

  /// Fragt das System, ob die App Meldungen zeigen darf. Der Dialog erscheint höchstens einmal.
  static Future<bool> erlaubnis() => _frage('zeitung_erlaubnis');

  /// Bietet an, die Zeitung auf den Startbildschirm zu legen. `false`, wenn der Startbildschirm das nicht kann.
  static Future<bool> anheften() => _frage('zeitung_anheften');
}
