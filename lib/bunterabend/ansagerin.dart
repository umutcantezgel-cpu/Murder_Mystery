import 'dart:async';

import 'package:flutter/foundation.dart';

import '../geraet/stimmlager.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';

/// Philomena Samt sagt an. Ihre Aufnahmen liegen im Band `bunterabend` (`werkstatt/stimme.py
/// bunterabend`), Handys laden es nach. Sätze, in denen ein Name aus der Runde steht, gibt es nur
/// auf der Karte: Da bleibt sie stumm.
class Ansagerin extends ChangeNotifier {
  Ansagerin() {
    Stimmlager.instanz
      ..addListener(_holen)
      ..holen('bunterabend');
    unawaited(_holen());
  }

  Kapitelstimme? _band;
  bool _holt = false, _weg = false, _redet = false;
  Timer? _gleich;

  /// Was sie sagen wollte, als das Band noch unterwegs war, und wann.
  (List<String>, DateTime)? _wunsch;

  bool get redet => _redet;

  Future<void> _holen() async {
    if (_holt || _weg || _band != null) return;
    _holt = true;
    final neu = await Kapitelstimme.laden('bunterabend');
    _holt = false;
    if (_weg || !neu.gibtEs) return neu.dispose();
    _band = neu;
    if (_wunsch case (final was, final wann) when DateTime.now().difference(wann) < const Duration(seconds: 5)) unawaited(_rede(was));
  }

  bool hat(String satz) => _band?.hat('philomena', satz) ?? false;

  /// Sagt [saetze] der Reihe nach, sobald [warte] um ist, etwa nach dem Tusch.
  void sag(List<String> saetze, {Duration warte = Duration.zero}) {
    still();
    late final Timer meiner;
    _gleich = meiner = Timer(warte, () async {
      // Im Browser startet die Tonausgabe erst mit dem ersten Tipp.
      if (Klang.instanz.an.value) await Klang.instanz.wirdBereit();
      if (identical(_gleich, meiner)) unawaited(_rede(saetze));
    });
  }

  Future<void> _rede(List<String> saetze) async {
    still();
    if (_weg || !Klang.instanz.an.value) return;
    if (_band == null) _wunsch = (saetze, DateTime.now());
    if (!saetze.every(hat)) return;
    _setze(true);
    // Unterbrochen hat sie nur [still], und das hat schon gemeldet.
    if (await _band!.sprichAlle([for (final s in saetze) ('philomena', s)])) _setze(false);
  }

  void _setze(bool redet) {
    if (_redet == redet) return;
    _redet = redet;
    if (!_weg) notifyListeners();
  }

  void still() {
    _gleich?.cancel();
    _gleich = null;
    _wunsch = null;
    if (!_redet) return;
    _band?.stopp();
    _setze(false);
  }

  @override
  void dispose() {
    _weg = true;
    still();
    Stimmlager.instanz.removeListener(_holen);
    _band?.dispose();
    super.dispose();
  }
}
