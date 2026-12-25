import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../kapitel.dart' show Json;

/// Ein Zug in einem Spiel, das alle in derselben Reihenfolge erleben: wer und was.
typedef Zug = ({String von, List<Object?> was});

/// Was ein Tisch von seiner Zugfolge braucht: lesen, was geschah, und eigene Züge anmelden.
abstract interface class Tischfolge implements Listenable {
  List<Zug> get zuege;
  int get laenge;

  /// Zählt hoch, wenn eine andere Liste diese ersetzt hat; dann ist von vorn nachzuspielen.
  int get fassung;
  bool Function() get leitet;

  /// Siehe [Zugfolge.bestehe].
  void bestehe(List<Object?> was);
}

/// Die Züge einer Runde, auf jedem Gerät dieselben und in derselben Reihenfolge.
///
/// Ein Gerät führt die Liste ([leitet]). Wer etwas tun will, schickt ihm den Zug samt der Stelle, an der er
/// stehen soll. War jemand schneller, gilt er nicht mehr; so liegt nie zweimal etwas auf demselben Platz.
/// Was unterwegs verloren geht, holt der Puls nach.
class Zugfolge extends ChangeNotifier implements Tischfolge {
  Zugfolge({required this.ich, required this.sende, required this.leitet, required this.darf, List<Zug> bisher = const [], this.nachfrage = const Duration(seconds: 2)}) : _zuege = [...bisher];

  final String ich;
  final void Function(Json m) sende;

  /// Führt dieses Gerät gerade die Liste?
  @override
  final bool Function() leitet;

  /// Passt der Zug hinter alle, die schon in der Liste stehen? Das letzte Wort hat das führende Gerät.
  final bool Function(Zug z) darf;
  final Duration nachfrage;

  final List<Zug> _zuege;
  @override
  List<Zug> get zuege => List.unmodifiable(_zuege);
  @override
  int get laenge => _zuege.length;

  @override
  int fassung = 0;

  ({int stelle, List<Object?> was, int mal})? _wunsch;
  Timer? _uhr;

  /// Ein eigener Zug ist unterwegs, und noch ist nicht klar, ob er gilt.
  bool get wartet => _wunsch != null;

  /// Meldet einen eigenen Zug an. `false`, wenn noch einer unterwegs ist oder er nicht passt.
  bool ziehe(List<Object?> was) {
    if (wartet) return false;
    if (leitet()) {
      final z = (von: ich, was: was);
      if (!darf(z)) return false;
      _haenge(z);
      return true;
    }
    _wunsch = (stelle: laenge, was: was, mal: 1);
    _frage();
    notifyListeners();
    return true;
  }

  final List<List<Object?>> _vorhaben = [];

  /// Meldet einen Zug an, der auch dann gelten soll, wenn gerade jemand schneller war: Er kommt so oft wieder,
  /// bis er in der Liste steht oder nicht mehr passt. Dafür muss [darf] jeden Zug nur einmal erlauben.
  @override
  void bestehe(List<Object?> was) {
    _vorhaben.add(was);
    _weiter();
  }

  void _weiter() {
    while (_vorhaben.isNotEmpty && !wartet) {
      final was = _vorhaben.first;
      if (!darf((von: ich, was: was))) {
        _vorhaben.remove(was);
      } else if (!ziehe(was)) {
        return;
      }
    }
  }

  void _frage() {
    final w = _wunsch!;
    sende({'will': [w.stelle, ...w.was]});
    _uhr?.cancel();
    _uhr = Timer(nachfrage, () {
      if (_wunsch == null) return;
      // Wer die Liste geführt hat, ist vielleicht gerade gegangen.
      if (leitet()) {
        _wunsch = null;
        final z = (von: ich, was: w.was);
        if (w.stelle == laenge && darf(z)) return _haenge(z);
      } else if (w.mal < 4) {
        _wunsch = (stelle: w.stelle, was: w.was, mal: w.mal + 1);
        return _frage();
      }
      _wunsch = null;
      notifyListeners();
      _weiter();
    });
  }

  void _haenge(Zug z) {
    sende({'zug': [laenge, z.von, ...z.was]});
    _zuege.add(z);
    _neu();
  }

  void _neu() {
    if (_wunsch case final w? when laenge > w.stelle) {
      _wunsch = null;
      _uhr?.cancel();
    }
    notifyListeners();
    _weiter();
  }

  static List<Object?> _flach(Zug z) => [z.von, ...z.was];
  static Zug? _zug(Object? j) => switch (j) { [final String von, ...final was] => (von: von, was: was.cast<Object?>()), _ => null };

  Json get _alles => {'folge': [for (final z in _zuege) _flach(z)]};

  /// Eine Nachricht von [von], siehe [sende].
  void empfange(String von, Json m) {
    if (m['will'] case [final int stelle, ...final was] when leitet()) {
      final z = (von: von, was: was.cast<Object?>());
      if (stelle == laenge && darf(z)) {
        _haenge(z);
      } else if (stelle < laenge) {
        // Ihm fehlt etwas, oder jemand war schneller.
        sende(_alles);
      }
    }
    if (m['zug'] case [final int stelle, ...final rest]) {
      final z = _zug(rest);
      if (z != null && stelle == laenge) {
        _zuege.add(z);
        _neu();
      } else if (stelle > laenge) {
        sende({'frag': 1});
      } else if (z != null && jsonEncode(_flach(z)) != jsonEncode(_flach(_zuege[stelle]))) {
        // Hier steht dort etwas anderes: Wer führt, soll entscheiden.
        sende({'hier': stand});
      }
    }
    if (m['folge'] case final List<Object?> liste) _uebernimm(von, [for (final j in liste) ?_zug(j)]);
    if (m['frag'] != null && laenge > 0) sende(_alles);
    if (m['hier'] case [final int n, final int h]) {
      if (n < laenge || (n == laenge && h != abdruck && leitet())) sende(_alles);
      if (n > laenge) sende({'frag': 1});
    }
  }

  void _uebernimm(String von, List<Zug> neu) {
    var gleich = 0;
    while (gleich < laenge && gleich < neu.length && jsonEncode(_flach(_zuege[gleich])) == jsonEncode(_flach(neu[gleich]))) {
      gleich++;
    }
    if (gleich == neu.length) return;
    if (gleich < laenge) {
      // Zwei haben kurz zugleich geführt. Die längere Liste gilt, bei gleicher Länge die des Geräts, das jetzt führt.
      if (neu.length < laenge || (neu.length == laenge && leitet())) return;
      _zuege.clear();
      gleich = 0;
      fassung++;
    }
    _zuege.addAll(neu.skip(gleich));
    _neu();
  }

  /// Für den Puls: wie lang die Liste ist und was darin steht.
  List<int> get stand => [laenge, abdruck];

  int get abdruck {
    var h = 7;
    for (final z in _zuege) {
      for (final c in jsonEncode(_flach(z)).codeUnits) {
        h = (h * 131 + c) % 67108859;
      }
    }
    return h;
  }

  /// Zum Speichern und wieder zurück.
  List<Object?> alsJson() => [for (final z in _zuege) _flach(z)];
  static List<Zug> ausJson(Object? j) => [for (final z in j is List ? j : const <Object?>[]) ?_zug(z)];

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }
}
