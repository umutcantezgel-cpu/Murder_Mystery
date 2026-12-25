import 'package:flutter/foundation.dart' show visibleForTesting;

/// Lädt etwas einmal für die ganze Sitzung.
///
/// `_da ??= lade()` merkt sich auch einen Fehlschlag: War das Netz im falschen
/// Moment weg, blieb die Seite kaputt, bis jemand das Spiel neu startete. Hier
/// zählt nur, was geklappt hat, nach einem Fehler liest der nächste Aufruf neu.
class Einmal<T> {
  Einmal() {
    _alle.add(this);
  }

  static final List<Einmal<Object?>> _alle = [];

  final Map<String, Future<T>> _da = {};

  /// [schluessel] trennt, was es mehrfach gibt, etwa je Sprache.
  Future<T> hole(Future<T> Function() lade, [String schluessel = '']) {
    if (_da[schluessel] case final alt?) return alt;
    final neu = _da[schluessel] = lade();
    neu.then<void>((_) {}, onError: (Object _) {
      if (identical(_da[schluessel], neu)) _da.remove(schluessel);
    });
    return neu;
  }

  void vergiss() => _da.clear();

  /// Was ein Test geladen hat, gehört zu dessen Uhr. Der nächste wartet sonst ewig darauf.
  @visibleForTesting
  static void vergissAlles() {
    for (final e in _alle) {
      e.vergiss();
    }
  }
}
