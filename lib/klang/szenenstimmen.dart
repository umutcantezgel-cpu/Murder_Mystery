import 'dart:async';

import 'package:flutter/foundation.dart';

import '../geraet/stimmlager.dart';
import 'kapitelstimme.dart';

/// Stimmen für Gespräche, die man selbst weiterblättert: im Büro, in der Altstadt, vor und nach
/// einer Beschattung. Die Aufnahmen liegen in Bändern (`werkstatt/stimme.py`), Handys laden sie
/// nach. Was es nicht gibt, bleibt Text. Was man selbst sagt, liest man selbst.
class Szenenstimmen extends ChangeNotifier {
  Szenenstimmen(this.namen) {
    Stimmlager.instanz.addListener(_hole);
    namen.forEach(Stimmlager.instanz.holen);
    unawaited(_hole());
  }

  /// Die Bänder, in denen gesucht wird.
  final List<String> namen;

  final _baender = <String, Kapitelstimme>{};
  bool _holt = false, _weg = false;

  /// Was dran wäre, solange das Band noch unterwegs ist.
  ({String? wer, String text, DateTime seit})? _wunsch;

  Future<void> _hole() async {
    if (_holt || _weg) return;
    _holt = true;
    for (final name in namen.where((n) => !_baender.containsKey(n)).toList()) {
      final neu = await Kapitelstimme.laden(name);
      if (_weg || !neu.gibtEs) {
        neu.dispose();
        continue;
      }
      _baender[name] = neu..addListener(notifyListeners);
      // Die erste Zeile steht oft schon da, bevor das Band geladen ist.
      if (_wunsch case final w? when neu.hat(w.wer, w.text)) {
        _wunsch = null;
        if (DateTime.now().difference(w.seit) < const Duration(seconds: 2)) sprich(w.wer, w.text);
      }
    }
    _holt = false;
  }

  Kapitelstimme? _band(String? wer, String text) => _baender.values.where((b) => b.hat(wer, text)).firstOrNull;

  bool hat(String? wer, String text) => _band(wer, text) != null;
  bool klingt(String? wer, String text) => _band(wer, text)?.klingt(wer, text) ?? false;

  /// Bewegt sich bei dieser Zeile der Mund? Mit Aufnahme, solange sie läuft, sonst, solange der Text dasteht.
  bool redet(String? wer, String text) => switch (_band(wer, text)) { null => true, final b => b.klingt(wer, text) };

  /// Die Aufnahme für Stimmen aus dem Raum (`Klang.ruf`).
  Uint8List? daten(String? wer, String text) => _band(wer, text)?.daten(wer, text);

  /// Spricht die Zeile. Was vorher klang, hört auf, auch wenn es zu dieser keine Aufnahme gibt.
  void sprich(String? wer, String text) {
    still();
    if (wer == 'ich' || wer == 'du') return;
    final band = _band(wer, text);
    if (band == null) {
      if (_baender.length < namen.length) _wunsch = (wer: wer, text: text, seit: DateTime.now());
      return;
    }
    unawaited(band.sprich(wer, text));
  }

  void still() {
    _wunsch = null;
    for (final b in _baender.values) {
      b.stopp();
    }
  }

  @override
  void dispose() {
    _weg = true;
    Stimmlager.instanz.removeListener(_hole);
    for (final b in _baender.values) {
      b
        ..removeListener(notifyListeners)
        ..dispose();
    }
    super.dispose();
  }
}
