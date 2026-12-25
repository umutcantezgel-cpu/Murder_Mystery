import 'dart:async';

import 'package:flutter/foundation.dart';

import '../geraet/stimmlager.dart';
import '../klang/kapitelstimme.dart';
import 'besuch.dart';

/// Wer im Büro redet. Die Hausleute liegen im Band `buero`, wer klopft, in `buero_besuch`
/// (`werkstatt/stimme.py buero`), Handys laden beide nach. Was man selbst sagt, liest man selbst.
class Buerostimmen extends ChangeNotifier {
  Buerostimmen() {
    Stimmlager.instanz.addListener(_hole);
    _namen.forEach(Stimmlager.instanz.holen);
    unawaited(_hole());
  }

  static const _namen = ['buero', 'buero_besuch'];

  final _baender = <String, Kapitelstimme>{};
  bool _holt = false, _weg = false;

  Future<void> _hole() async {
    if (_holt || _weg) return;
    _holt = true;
    for (final name in _namen.where((n) => !_baender.containsKey(n)).toList()) {
      final neu = await Kapitelstimme.laden(name);
      if (_weg || !neu.gibtEs) {
        neu.dispose();
        continue;
      }
      _baender[name] = neu..addListener(notifyListeners);
    }
    _holt = false;
  }

  Kapitelstimme? _band(Satz s) => _baender.values.where((b) => b.hat(s.wer, s.text)).firstOrNull;

  bool hat(Satz s) => _band(s) != null;
  bool klingt(Satz s) => _band(s)?.klingt(s.wer, s.text) ?? false;

  /// Spricht [s]. Was vorher klang, hört auf, auch wenn es zu diesem Satz keine Aufnahme gibt.
  void sprich(Satz s) {
    final band = s.wer == 'du' ? null : _band(s);
    if (band == null) return still();
    for (final b in _baender.values) {
      if (b != band) b.stopp();
    }
    unawaited(band.sprich(s.wer, s.text));
  }

  void still() {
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
