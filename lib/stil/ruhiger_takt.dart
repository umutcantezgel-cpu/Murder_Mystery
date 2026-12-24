import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'schonung.dart';

/// Der gemeinsame Takt für alles, was sich im Browser ohne Ende regt: zwanzig Schläge in der
/// Sekunde, für alle dieselben. Dort malt jedes Bild die ganze Seite neu ([Schonung]), und hätte
/// jede Animation ihren eigenen Takt, käme für jede ein eigenes Bild.
abstract final class Ruhetakt {
  static const _abstand = 50000;
  static final _seitStart = Stopwatch()..start();

  /// Mikrosekunden seit irgendwann. Tests stellen hier ihre eigene Uhr hin.
  static int Function() uhr = () => _seitStart.elapsedMicroseconds;

  /// So lange ist es bis zum nächsten Schlag. Aufgerundet: Der Browser zählt ganze
  /// Millisekunden, und ein Wecker kurz vor dem Schlag gäbe zwei Bilder statt eines.
  static Duration get bis => Duration(milliseconds: (_abstand - uhr() % _abstand) ~/ 1000 + 1);
}

/// Für Animationen, die ohne Ende laufen: Lampenschein, Filmflimmern, eine drehende Platte.
///
/// Mit `vsync: ruhig` statt `vsync: this` richten sie sich im Browser nach dem [Ruhetakt].
/// Woanders ist es ein gewöhnlicher `Ticker`.
mixin RuhigerTakt<T extends StatefulWidget> on State<T> {
  late final TickerProvider ruhig = _Ruhig(this);
  final Set<_RuhigerTicker> _tickers = {};
  ValueListenable<TickerModeData>? _sichtbar;

  void _lausche() {
    final neu = TickerMode.getValuesNotifier(context);
    if (identical(neu, _sichtbar)) return;
    _sichtbar?.removeListener(_stelleUm);
    _sichtbar = neu..addListener(_stelleUm);
  }

  void _stelleUm() {
    for (final t in _tickers) {
      t.muted = !_sichtbar!.value.enabled;
    }
  }

  @override
  void activate() {
    super.activate();
    if (_sichtbar == null) return;
    _lausche();
    _stelleUm();
  }

  @override
  void dispose() {
    _sichtbar?.removeListener(_stelleUm);
    super.dispose();
  }
}

class _Ruhig implements TickerProvider {
  _Ruhig(this._von);

  final RuhigerTakt _von;

  @override
  Ticker createTicker(TickerCallback onTick) {
    _von._lausche();
    final t = _RuhigerTicker(onTick, _von._tickers.remove)..muted = !_von._sichtbar!.value.enabled;
    _von._tickers.add(t);
    return t;
  }
}

class _RuhigerTicker extends Ticker {
  _RuhigerTicker(super.onTick, this._weg);

  final void Function(_RuhigerTicker) _weg;
  Timer? _warte;

  @override
  void scheduleTick({bool rescheduling = false}) {
    if (!Schonung.an || !rescheduling) return super.scheduleTick(rescheduling: rescheduling);
    _warte?.cancel();
    _warte = Timer(Ruhetakt.bis, () {
      if (shouldScheduleTick) super.scheduleTick();
    });
  }

  @override
  void unscheduleTick() {
    _warte?.cancel();
    _warte = null;
    super.unscheduleTick();
  }

  @override
  void dispose() {
    _warte?.cancel();
    _weg(this);
    super.dispose();
  }
}
