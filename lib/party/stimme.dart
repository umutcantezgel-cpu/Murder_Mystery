import 'dart:async';

import 'package:flutter/foundation.dart';

import '../klang/aufnahmen.dart';
import '../klang/klang.dart';
import 'stimme_stub.dart' if (dart.library.js_interop) 'stimme_web.dart';

export 'stimme_stub.dart' if (dart.library.js_interop) 'stimme_web.dart';

/// Erzählerstimme (Master 7.12): liest Bausteine vor, aus einer Aufnahme oder
/// mit einer lokalen deutschen Stimme des Geräts. Sonst bleibt es beim
/// Bildschirmtext.
abstract class Stimme {
  /// Gibt es auf diesem Gerät eine lokale deutsche Stimme?
  bool get verfuegbar;

  /// Kann sie Texte der [akte] vorlesen?
  bool verfuegbarFuer(String akte) => verfuegbar;

  /// Kann sie gerade diesen Baustein vorlesen?
  bool kann(String akte, String kennung, String text) => verfuegbar;

  /// Liest [text] vor. `true`, wenn der Vortrag zu Ende ging.
  Future<bool> sprich(String text);

  /// Liest den Baustein [kennung] der [akte] mit dem Wortlaut [text] vor.
  Future<bool> sprichBaustein(String akte, String kennung, String text) => sprich(text);

  /// Spricht die Aussage [kennung] einer Figur, sobald der Erzähler fertig ist.
  Future<bool> sprichAussage(String akte, String kennung, String text) => sprichBaustein(akte, kennung, text);

  /// Bricht das laufende Vorlesen ab.
  void stopp();

  /// Nur für Tests: eine eigene Stimme statt der des Geräts (etwa, um zu
  /// prüfen, dass Bild und Text der Diashow mit der Stimme weiterschalten).
  static Stimme Function()? testStimme;

  /// Die Erzählerstimme: Aufnahmen, dahinter die Stimme des Geräts (Browser
  /// oder Stub ohne Stimme).
  static Stimme erzeugen() => testStimme?.call() ?? Erzaehlerstimme(erzeugeStimme());
}

/// Spielt die Aufnahme eines Bausteins; ohne passende Aufnahme liest die Stimme
/// des Geräts. Es spricht immer nur eine: Stehen mehrere Felder auf einem
/// Bildschirm (Auflösung), kommen sie nacheinander an die Reihe. Musik und
/// Atmosphäre treten so lange zurück.
class Erzaehlerstimme extends Stimme {
  Erzaehlerstimme(this._geraet);

  final Stimme _geraet;

  /// Wer gerade spricht, und wann er fertig ist.
  static Erzaehlerstimme? _amWort;

  /// Dasselbe für die Anzeige. Folgt einen Moment später, denn verstummen kann
  /// eine Stimme auch mitten im Abbau ihres Bildschirms.
  static final ValueNotifier<Erzaehlerstimme?> amWort = ValueNotifier(null);

  static void _wort(Erzaehlerstimme? wer) {
    _amWort = wer;
    scheduleMicrotask(() => amWort.value = _amWort);
  }

  static Completer<void>? _fertig;

  /// Zählt die Aufträge dieses Feldes; ein neuer oder [stopp] macht alte ungültig.
  int _auftrag = 0;

  @override
  bool get verfuegbar => _geraet.verfuegbar;

  @override
  bool verfuegbarFuer(String akte) => verfuegbar || Klang.instanz.bereit && Aufnahmen.instanz.gibtEs(akte);

  @override
  bool kann(String akte, String kennung, String text) => verfuegbar || Aufnahmen.instanz.datei(akte, kennung, text) != null;

  @override
  Future<bool> sprich(String text) => _nacheinander(() => _geraet.sprich(text));

  @override
  Future<bool> sprichBaustein(String akte, String kennung, String text) {
    final datei = Aufnahmen.instanz.datei(akte, kennung, text);
    if (datei == null) return sprich(text);
    return _nacheinander(() => Klang.instanz.sprichAufnahme(datei));
  }

  @override
  Future<bool> sprichAussage(String akte, String kennung, String text) async {
    final datei = Aufnahmen.instanz.datei(akte, kennung, text);
    return datei != null && await _nacheinander(() => Klang.instanz.sprichAufnahme(datei), pause: const Duration(milliseconds: 350));
  }

  /// Wartet, bis niemand mehr spricht. Mit [pause] lässt sie danach noch so
  /// lange dem Erzähler den Vortritt, der mehrere Bausteine am Stück liest.
  Future<bool> _nacheinander(Future<bool> Function() vortrag, {Duration? pause}) async {
    final auftrag = ++_auftrag;
    while (_fertig != null) {
      await _fertig!.future;
      if (pause != null) await Future<void>.delayed(pause);
      if (auftrag != _auftrag) return false;
    }
    final fertig = _fertig = Completer<void>();
    _wort(this);
    Klang.instanz.stimmeSpricht(true);
    try {
      return await vortrag() && auftrag == _auftrag;
    } finally {
      if (identical(_fertig, fertig)) {
        _fertig = null;
        _wort(null);
        Klang.instanz.stimmeSpricht(false);
      }
      if (!fertig.isCompleted) fertig.complete();
    }
  }

  @override
  void stopp() {
    _auftrag++;
    if (_amWort != this) return;
    _wort(null);
    Klang.instanz.aufnahmeStopp();
    _geraet.stopp();
  }
}
