import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Die Uhr am Schrank. Sie läuft auf dem Gerät davor; wer das Handbuch hat, schätzt mit und wird immer wieder gestellt.
class Schrankuhr {
  /// Ganze Sekunden, wie sie auf der Uhr stehen.
  final rest = ValueNotifier<int>(0);

  /// Mit jedem Fehler schneller.
  double tempo = 1;

  /// Einmal, wenn sie abgelaufen ist.
  VoidCallback? beiNull;

  final _seit = Stopwatch();
  Timer? _takt;
  double _ms = 0;

  bool get laeuft => _takt != null;

  /// Ein Handy, das kurz weggelegt wird, soll nicht die halbe Zeit verlieren.
  double get _vergangen => math.min(_seit.elapsedMilliseconds, 1000) * tempo;
  int get genau => math.max(0, _ms - (laeuft ? _vergangen : 0)).round();

  void starte(int sekunden) {
    tempo = 1;
    _setze(sekunden * 1000.0);
    _takt?.cancel();
    _takt = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  /// Nach einer Unterbrechung dort weiter, wo sie stand.
  void weiter() {
    if (laeuft || _ms <= 0) return;
    _setze(_ms);
    _takt = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  void _tick() {
    _setze(_ms - _vergangen);
    if (_ms > 0) return;
    halt();
    beiNull?.call();
  }

  void _setze(double ms) {
    _seit
      ..reset()
      ..start();
    _ms = math.max(0, ms);
    rest.value = (_ms / 1000).ceil();
  }

  void stelle(int ms) => _setze(ms.toDouble());

  void halt() {
    _ms = genau.toDouble();
    _takt?.cancel();
    _takt = null;
  }

  void dispose() {
    _takt?.cancel();
    rest.dispose();
  }

  static String zeige(int sekunden) => '${sekunden ~/ 60}:${(sekunden % 60).toString().padLeft(2, '0')}';
}
