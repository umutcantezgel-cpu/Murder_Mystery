import 'dart:async';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/painting.dart' show Offset;
import 'package:flutter/scheduler.dart' show Ticker, TickerProvider;

import '../spiel.dart';

/// Ein Strich, der an einem anderen Gerät entsteht. Er kommt nur alle paar hundert Millisekunden an und zieht sich dazwischen
/// weich nach.
class Mitschau extends ValueNotifier<List<Offset>> {
  Mitschau(TickerProvider takt) : super(const []) {
    _takt = takt.createTicker(_zieh);
  }

  /// So oft schickt [Vorzeichner] den Stand.
  static const abstand = Duration(milliseconds: 350);

  late final Ticker _takt;
  List<Offset> _ziel = const [];
  double _von = 0, _bis = 0, _ziellaenge = 0;

  void empfange(List<Offset> punkte) {
    if (punkte.isEmpty) return leere();
    final l = Skizze.laenge(punkte);
    // Kürzer als zuvor: Da hat jemand noch einmal angesetzt.
    if (l < _ziellaenge) _bis = 0;
    _ziel = punkte;
    _ziellaenge = l;
    _von = _bis;
    if (_takt.isActive) _takt.stop();
    unawaited(_takt.start());
  }

  void leere() {
    if (_takt.isActive) _takt.stop();
    _ziel = const [];
    _von = _bis = _ziellaenge = 0;
    value = const [];
  }

  void _zieh(Duration seit) {
    // Ein wenig länger als der Abstand, damit der Stift nicht zwischendurch stehen bleibt.
    final t = (seit.inMilliseconds / (abstand.inMilliseconds * 1.15)).clamp(0.0, 1.0);
    _bis = _von + (_ziellaenge - _von) * t;
    value = Skizze.anfang(_ziel, _bis);
    if (t >= 1) _takt.stop();
  }

  @override
  void dispose() {
    _takt.dispose();
    super.dispose();
  }
}

/// Schickt den eigenen Strich, während er entsteht, aber nicht öfter als nötig.
class Vorzeichner {
  Vorzeichner(this.sende);
  final void Function(List<Offset> punkte) sende;
  List<Offset>? _neu;
  Timer? _uhr;

  void zieht(List<Offset> punkte) {
    _neu = punkte;
    _uhr ??= Timer(Mitschau.abstand, () {
      _uhr = null;
      if (_neu case final p?) sende(p);
      _neu = null;
    });
  }

  /// Der Strich ist fertig oder verworfen: Das zählt sofort.
  void fertig(List<Offset> punkte) {
    halt();
    sende(punkte);
  }

  void halt() {
    _uhr?.cancel();
    _uhr = null;
    _neu = null;
  }
}
