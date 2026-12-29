import 'dart:async';

import 'package:flutter/foundation.dart';

import '../geraet/stimmlager.dart';
import 'kapitelstimme.dart';
import 'klang.dart';

/// Stimmen für Gespräche, die man selbst weiterblättert: im Büro, in der Altstadt, vor und nach
/// einer Beschattung. Die Aufnahmen liegen in Bändern (`werkstatt/stimme.py`), Handys laden sie
/// nach. Was es nicht gibt, bleibt Text. Was man selbst sagt, liest man selbst. Ganze Seiten liest
/// [lies] am Stück vor (`vorleser.dart`).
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
  ({List<(String?, String)> zeilen, bool lesen, DateTime seit})? _wunsch;

  /// Was gerade am Stück vorgelesen wird.
  List<(String?, String)>? _lesung;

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
      if (_wunsch case final w? when w.zeilen.any((z) => neu.hat(z.$1, z.$2))) {
        _wunsch = null;
        if (DateTime.now().difference(w.seit) < const Duration(seconds: 2)) w.lesen ? unawaited(lies(w.zeilen)) : sprich(w.zeilen.single.$1, w.zeilen.single.$2);
      }
      notifyListeners();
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
      if (_baender.length < namen.length) _wunsch = (zeilen: [(wer, text)], lesen: false, seit: DateTime.now());
      return;
    }
    unawaited(band.sprich(wer, text));
  }

  /// Liest die Zeilen nacheinander vor. Was keine Aufnahme hat, wird übersprungen.
  Future<void> lies(List<(String?, String)> zeilen) async {
    still();
    if (!Klang.instanz.an.value) return;
    if (!zeilen.any((z) => hat(z.$1, z.$2))) {
      if (_baender.length < namen.length) _wunsch = (zeilen: zeilen, lesen: true, seit: DateTime.now());
      return;
    }
    _lesung = zeilen;
    for (final (wer, text) in zeilen) {
      final fertig = await _band(wer, text)?.sprich(wer, text) ?? true;
      if (_weg || _lesung != zeilen) return;
      if (!fertig || !Klang.instanz.an.value) break;
      await Future<void>.delayed(const Duration(milliseconds: 320));
      if (_weg || _lesung != zeilen) return;
    }
    _lesung = null;
    notifyListeners();
  }

  /// Wird gerade genau das vorgelesen?
  bool liest(List<(String?, String)> zeilen) => listEquals(_lesung, zeilen);

  void still() {
    _wunsch = null;
    final las = _lesung != null;
    _lesung = null;
    for (final b in _baender.values) {
      b.stopp();
    }
    if (las && !_weg) notifyListeners();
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
