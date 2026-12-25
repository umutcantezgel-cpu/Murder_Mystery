import 'dart:async';

import 'package:flutter/foundation.dart';

import '../geraet/stimmlager.dart';
import '../klang/aufnahmen.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';

/// Der Papagei, Anselm und Wilhelmine. Ihre Aufnahmen liegen im Band `unruh`, Handys laden es nach.
/// Fehlt eine, steht der Text einfach da.
class Hausstimmen extends ChangeNotifier {
  Hausstimmen._() {
    Stimmlager.instanz.addListener(() => unawaited(_holen()));
  }
  static final instanz = Hausstimmen._();

  static const papagei = 'papagei', anselm = 'anselm', wilhelmine = 'wilhelmine';

  Kapitelstimme? _band;
  String? _sprache;
  bool _holt = false;
  int _auftrag = 0;
  Timer? _gleich;

  /// Was gerade vorgelesen wird.
  String? _liest;
  bool liest(String text) => _liest == text;

  /// Holt das Band, sobald jemand im Haus ist, und ein neues nach einem Wechsel der Sprache.
  void bereite() {
    if (_sprache != Aufnahmen.instanz.sprache) {
      _sprache = Aufnahmen.instanz.sprache;
      _band?.dispose();
      _band = null;
    }
    if (_band != null) return;
    Stimmlager.instanz.holen('unruh');
    unawaited(_holen());
  }

  Future<void> _holen() async {
    final fuer = _sprache;
    if (_holt || _band != null || fuer == null) return;
    _holt = true;
    final neu = await Kapitelstimme.laden('unruh');
    _holt = false;
    if (fuer != _sprache || !neu.gibtEs) {
      neu.dispose();
      return fuer == _sprache ? null : bereite();
    }
    _band = neu;
    notifyListeners();
  }

  bool hat(String wer, String text) => _band?.hat(wer, text) ?? false;

  /// Sagt [zeilen] nacheinander, wenn [warte] um ist. Was vorher klang, hört auf.
  void sag(List<(String wer, String text)> zeilen, {Duration warte = Duration.zero}) {
    still();
    _gleich = Timer(warte, () => unawaited(_rede(zeilen)));
  }

  Future<void> _rede(List<(String wer, String text)> zeilen) async {
    final meiner = _auftrag;
    for (final (wer, text) in zeilen) {
      if (meiner != _auftrag || !Klang.instanz.an.value || !hat(wer, text)) break;
      _setze(text);
      await _band!.sprich(wer, text);
      if (meiner == _auftrag) await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    if (meiner == _auftrag) _setze(null);
  }

  void still() {
    _auftrag++;
    _gleich?.cancel();
    _band?.stopp();
    _setze(null);
  }

  void _setze(String? text) {
    if (_liest == text) return;
    _liest = text;
    // Auch wer gerade abgebaut wird, ruft [still]: gemeldet wird erst danach.
    scheduleMicrotask(notifyListeners);
  }
}
