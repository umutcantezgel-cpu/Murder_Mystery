import 'dart:async';

import '../ermittlung/gemeinsam/runde.dart';
import '../geraet/wach_bleiben.dart';

/// Den großen Bildschirm rührt während des Spiels niemand an, gespielt wird auf den Handys. Darum hält ihn alles wach, was
/// in der Runde geschieht: Sonst schläft der Fernseher mitten in der Nummer ein.
abstract final class BuehneWach {
  static Ermittlungsrunde? _fuer;
  static Timer? _pause;

  static void starten() => Ermittlungsrunde.laufend.addListener(_wechsel);

  static void _wechsel() {
    final neu = switch (Ermittlungsrunde.laufend.value) { final r? when r.buehne => r, _ => null };
    if (identical(neu, _fuer)) return;
    if (_fuer case final alt?) {
      alt.removeListener(_regung);
      Wachhalter.instanz.aus();
    }
    _fuer = neu;
    if (neu == null) return;
    neu.addListener(_regung);
    Wachhalter.instanz.an();
  }

  /// Beim Zeichnen meldet sich die Runde viele Male in der Sekunde. Einmal in zwanzig Sekunden reicht.
  static void _regung() {
    if (_pause?.isActive ?? false) return;
    _pause = Timer(const Duration(seconds: 20), () {});
    Wachhalter.instanz.wecken();
  }
}
