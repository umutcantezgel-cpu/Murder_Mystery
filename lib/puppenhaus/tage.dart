import 'package:flutter/foundation.dart' show visibleForTesting;

/// Die Nacht des Tages: für alle dieselbe, von Montag (leicht) bis Sonntag (schwer).
///
/// 364 Nächte liegen in `content/puppenhaus/tage.json`, genau 52 Wochen. Danach geht es von vorn los, und die
/// Wochentage passen noch immer.
abstract final class Nachtkalender {
  /// Vorher gab es noch keine Nacht des Tages; so weit blättert der Kalender zurück.
  static final erster = DateTime(2026, 12);

  @visibleForTesting
  static DateTime Function() uhr = DateTime.now;

  static DateTime get heute {
    final j = uhr();
    return DateTime(j.year, j.month, j.day);
  }

  /// Tage zählen in Weltzeit, damit die Umstellung der Uhr keinen verschluckt.
  static int _zahl(DateTime tag) => DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026, 1, 5)).inDays;

  /// Die Stelle in der Liste; null ist ein Montag.
  static int stelle(DateTime tag, int laenge) => _zahl(tag) % laenge;

  static String schreibe(DateTime tag) => '${tag.year}-${'${tag.month}'.padLeft(2, '0')}-${'${tag.day}'.padLeft(2, '0')}';

  /// Der Tag aus einer Adresse; `null`, wenn es ihn nicht gibt, er noch kommt oder zu lange her ist.
  static DateTime? lies(String text) {
    if (text == 'heute') return heute;
    final t = RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(text) ? DateTime.tryParse(text) : null;
    return t == null || schreibe(t) != text || !offen(t) ? null : DateTime(t.year, t.month, t.day);
  }

  static bool offen(DateTime tag) => !tag.isAfter(heute) && !tag.isBefore(erster);

  /// Unter diesem Namen liegen die Sterne im Spielstand.
  static String kennung(DateTime tag) => 'tag.${schreibe(tag)}';

  /// Wie viele Tage bis heute ohne Lücke gelöst sind. Der heutige darf noch fehlen.
  static int serie(Map<String, int> sterne) {
    final h = heute;
    var n = 0;
    for (var i = sterne.containsKey(kennung(h)) ? 0 : 1; sterne.containsKey(kennung(DateTime(h.year, h.month, h.day - i))); i++) {
      n++;
    }
    return n;
  }
}
