import 'dart:async';

import 'package:flutter/foundation.dart';

import '../geraet/stimmlager.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';

typedef Zeile = ({String wer, String text});

/// Philomena Samt sagt an. Ihre Aufnahmen liegen im Band `bunterabend` (`werkstatt/stimme.py
/// bunterabend`), Handys laden es nach. Sätze, in denen ein Name aus der Runde steht, gibt es nur
/// auf der Karte: Da bleibt sie stumm. „Hinter dem Vorhang“ reden auch die anderen aus dem Theater,
/// jede Person als eigene Rolle mit ihrer Kennung aus der Staffel.
///
/// Mit [band] und [stimme] redet jemand anderes, etwa Herr Leise im „Hotel Sonderbar“.
class Ansagerin extends ChangeNotifier {
  Ansagerin({this.band = 'bunterabend', this.stimme = 'philomena'}) {
    Stimmlager.instanz
      ..addListener(_holen)
      ..holen(band);
    unawaited(_holen());
  }

  /// Der Ordner mit den Aufnahmen und die Rolle, die ohne Angabe spricht.
  final String band, stimme;

  Kapitelstimme? _band;
  bool _holt = false, _weg = false, _redet = false;
  Timer? _gleich;

  /// Was sie sagen wollte, als das Band noch unterwegs war, und wann.
  (List<Zeile>, DateTime)? _wunsch;

  bool get redet => _redet;

  /// Wer gerade dran ist, nach seiner Kennung.
  String? get wer => _wer;
  String? _wer;

  Future<void> _holen() async {
    if (_holt || _weg || _band != null) return;
    _holt = true;
    final neu = await Kapitelstimme.laden(band);
    _holt = false;
    if (_weg || !neu.gibtEs) return neu.dispose();
    _band = neu;
    if (_wunsch case (final was, final wann) when DateTime.now().difference(wann) < const Duration(seconds: 5)) unawaited(_rede(was));
  }

  bool hat(String satz, {String? wer}) => _band?.hat(wer ?? stimme, satz) ?? false;

  /// Sagt [saetze] der Reihe nach, sobald [warte] um ist, etwa nach dem Tusch.
  void sag(List<String> saetze, {Duration warte = Duration.zero}) => sprecht([for (final s in saetze) (wer: stimme, text: s)], warte: warte);

  void sprecht(List<Zeile> zeilen, {Duration warte = Duration.zero}) {
    still();
    if (zeilen.isEmpty) return;
    late final Timer meiner;
    _gleich = meiner = Timer(warte, () async {
      // Im Browser startet die Tonausgabe erst mit dem ersten Tipp.
      if (Klang.instanz.an.value) await Klang.instanz.wirdBereit();
      if (identical(_gleich, meiner)) unawaited(_rede(zeilen));
    });
  }

  Future<void> _rede(List<Zeile> zeilen) async {
    still();
    if (_weg || !Klang.instanz.an.value) return;
    if (_band == null) _wunsch = (zeilen, DateTime.now());
    if (!zeilen.every((z) => hat(z.text, wer: z.wer))) return;
    _wer = zeilen.first.wer;
    _setze(true);
    void dran(int i) {
      if (_wer == zeilen[i].wer) return;
      _wer = zeilen[i].wer;
      if (!_weg) notifyListeners();
    }

    // Unterbrochen hat sie nur [still], und das hat schon gemeldet.
    if (await _band!.sprichAlle([for (final z in zeilen) (z.wer, z.text)], vor: dran)) _setze(false);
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
