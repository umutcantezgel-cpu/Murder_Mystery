import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../stil/schonung.dart';
import 'nachholbote.dart';

/// Begrenzt die Bilder je Sekunde im Browser auf [Schonung.hoechstrate].
///
/// Ein Monitor mit 144 oder 240 Hertz ließe das Spiel sonst zwei- bis viermal so oft zeichnen,
/// ohne dass es jemand sähe. Die Zeit der Animationen läuft unverändert weiter. Dateien, die das Netz
/// verschluckt, holt der [Nachholbote].
class Bildtakt extends WidgetsFlutterBinding {
  static Bildtakt? _da;

  /// Statt `WidgetsFlutterBinding.ensureInitialized()`, ganz am Anfang von `main`.
  static WidgetsBinding starten() {
    if (!Schonung.an) return WidgetsFlutterBinding.ensureInitialized();
    return _da ??= Bildtakt();
  }

  /// Etwas kürzer als ein Bild: Der Rest wartet ohnehin auf den Monitor.
  static const _abstand = Duration(microseconds: 1000000 ~/ Schonung.hoechstrate - 4500);

  final _seit = Stopwatch()..start();
  Timer? _spaeter;

  @override
  BinaryMessenger createBinaryMessenger() => Nachholbote(super.createBinaryMessenger());

  @override
  void scheduleFrame() {
    if (_spaeter != null || hasScheduledFrame) return;
    final rest = _abstand - _seit.elapsed;
    if (rest <= const Duration(milliseconds: 1)) return super.scheduleFrame();
    _spaeter = Timer(rest, () {
      _spaeter = null;
      super.scheduleFrame();
    });
  }

  @override
  void handleBeginFrame(Duration? rawTimeStamp) {
    _seit.reset();
    super.handleBeginFrame(rawTimeStamp);
  }
}
