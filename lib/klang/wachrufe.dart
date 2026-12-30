import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/sprache.dart';
import 'aufnahmen.dart';
import 'eigene_stimme.dart';
import 'kapitelstimme.dart';
import 'klang.dart';
import 'quellen.dart';

/// Was eine Wache gerade tut, soweit man es ihr anhört. Dieselben Namen wie
/// `WachTun` in lib/game/nachtwache.dart.
enum Wachlage { schlaeft, runde, horcht, sucht, jagt }

/// Eine Wache in diesem Augenblick. [frei]: Zwischen ihr und dem Detektiv
/// steht keine Wand.
typedef Wachstand = ({String id, double x, double y, Wachlage lage, bool frei});

/// Was zu den Nachteinsätzen klingt, außer Schritten und Dingen.
abstract final class Einsatzton {
  /// Jemand hat etwas gehört.
  static void aufhorchen() => Klang.instanz.spiele('aufhorchen', laut: 0.75, streuung: 0);

  /// Man ist erkannt, die Jagd beginnt.
  static void entdeckt() => Klang.instanz.stich('stich_entdeckt', laut: 0.9, weichen: 0.6);

  /// Aus den Augen verloren.
  static void entkommen() => Klang.instanz.stich('stich_entkommen', laut: 0.8, weichen: 0.35);

  static void gefasst() => Klang.instanz.stich('stich_gefasst');

  /// Ungesehen wieder draußen.
  static void hinaus() => Klang.instanz.stich('stich_hinaus');
}

/// Die Wachen der Nachteinsätze haben Stimmen: Sie brummen auf ihrer Runde vor
/// sich hin, horchen, rufen, suchen, geben auf. Man hört sie durch die Wand,
/// von der Seite, auf der sie gehen, und weiß so, wo sie sind und was sie
/// vorhaben. Wer schläft, schnarcht, und wenn das aufhört, wird es ernst.
///
/// Die Sätze stehen in `assets/klang/wachrufe.json` (Haus → Wache → Anlass),
/// die Aufnahmen je Haus in einem Band (`stimme.py wachen`). Ohne Aufnahme oder
/// Ton bleibt der Satz als Text ([textVon]).
class Wachrufe extends ChangeNotifier {
  Wachrufe(this.haus, {math.Random? zufall}) : _zufall = zufall ?? math.Random();

  final String haus;
  final math.Random _zufall;

  /// So weit (Kacheln) trägt Gebrumm und ein Ruf.
  static const brummweite = 9.0, rufweite = 15.0;

  Map<String, Map<String, List<String>>> _saetze = const {};
  Map<String, String> _wie = const {};
  Kapitelstimme? _band;
  bool _weg = false;

  Future<void> laden() async {
    try {
      final alle = jsonDecode(utf8.decode(Uint8List.sublistView(await rootBundle.load('assets/klang/wachrufe.json')))) as Map<String, dynamic>;
      if (_weg) return;
      nimm((alle[haus] as Map?)?.cast<String, dynamic>() ?? const {}, Aufnahmen.instanz.sprache);
      final band = await Kapitelstimme.laden('wachen_$haus');
      _weg ? band.dispose() : _band = band;
    } catch (e) {
      debugPrint('Wachen von $haus bleiben stumm: $e');
    }
  }

  @visibleForTesting
  void nimm(Map<String, dynamic> wachen, String sprache) {
    Map<String, List<String>> arten(String id) => {
      for (final MapEntry(:key, :value) in (wachen[id] as Map).entries)
        if (value is List) key as String: [for (final s in value) (s as Map)[sprache] as String],
    };
    _wie = {
      for (final MapEntry(key: id, :value) in wachen.entries)
        if ((value as Map)['wie'] case final String w) id: w,
    };
    _saetze = {for (final id in wachen.keys) id: {if (_wie[id] case final w?) ...arten(w), ...arten(id)}};
  }

  // --- Wer gerade spricht ----------------------------------------------------------

  String? _wer, _text;
  int _rang = -1;
  double _nochText = 0;

  /// Was [id] gerade sagt, für die Blase über dem Kopf.
  String? textVon(String id) => _wer == id ? _text : null;

  /// Wer gerade etwas sagt.
  String? get spricht => _wer;

  static const _raenge = {'schlaf': 0, 'runde': 0, 'nichts': 1, 'weg': 1, 'horcht': 2, 'sucht': 2, 'halt': 3, 'hab': 4};

  final Map<String, _Wache> _wachen = {};
  List<Wachstand> _stand = const [];
  double _ichX = 0, _ichY = 0, _ruhe = 5;
  bool _aus = false;

  /// Ein Zeitschritt von [dt] Sekunden mit allen Wachen; der Detektiv steht bei
  /// ([x], [y]).
  void schritt(double dt, double x, double y, List<Wachstand> wachen) {
    if (_weg || _aus) return;
    _stand = wachen;
    _ichX = x;
    _ichY = y;
    _ruhe -= dt;
    if (_wer != null && (_nochText -= dt) <= 0) _fertig();
    if (_puh > 0 && _wer == null && (_puh -= dt) <= 0) _atmeAuf();
    for (final w in wachen) {
      final m = _wachen.putIfAbsent(w.id, () => _Wache(w.lage, 2 + 9 * _zufall.nextDouble()));
      m.bis -= dt;
      if (m.lage != w.lage) {
        _wechsel(w, m, m.lage);
        m.lage = w.lage;
      }
      if (m.vor case (final art, final wann)?) {
        final rest = wann - dt;
        m.vor = rest > 0 ? (art, rest) : null;
        if (rest <= 0) _sage(w, art);
      } else if (m.bis <= 0 && (w.lage == Wachlage.runde || w.lage == Wachlage.schlaeft)) {
        // Vor sich hin: nur, wenn jemand nah genug ist, der es hört, und nie zwei auf einmal.
        m.bis = 13 + 15 * _zufall.nextDouble();
        if (_ruhe <= 0 && _weit(w) < brummweite * (w.frei ? 1 : 0.7)) {
          _sage(w, w.lage == Wachlage.schlaeft ? 'schlaf' : 'runde');
        } else {
          m.bis = 2 + 3 * _zufall.nextDouble();
        }
      }
    }
    if (_wer case final id?) {
      final w = wachen.where((w) => w.id == id).firstOrNull;
      if (w != null) Klang.instanz.rufStellen(_laut(w), _lage(w));
    }
  }

  void _wechsel(Wachstand w, _Wache m, Wachlage vorher) {
    m.vor = switch ((vorher, w.lage)) {
      (_, Wachlage.jagt) => ('halt', 0.0),
      (Wachlage.jagt, _) => ('weg', 0.7),
      (_, Wachlage.horcht) => ('horcht', 0.3),
      (Wachlage.horcht, Wachlage.sucht) when _zufall.nextDouble() < 0.75 => ('sucht', 0.5),
      // Wer nach einer Jagd aufgibt, hat sein letztes Wort schon gesagt.
      (Wachlage.sucht, _) when !m.gejagt => ('nichts', 0.2),
      _ => null,
    };
    if (w.lage == Wachlage.jagt) m.gejagt = true;
    if (vorher == Wachlage.jagt) _puh = 1.6;
    if (w.lage == Wachlage.runde || w.lage == Wachlage.schlaeft) m.gejagt = false;
    m.bis = 9 + 9 * _zufall.nextDouble();
  }

  /// So lange noch, bis man selbst aufatmet; 0 heißt, es gibt nichts aufzuatmen.
  double _puh = 0;

  /// Sie sind weg: Die eigene Figur sagt leise, was sie davon hält ([Eigenrufe]).
  void _atmeAuf() {
    _puh = 0;
    if (_stand.any((w) => w.lage == Wachlage.jagt)) return;
    final text = Eigenrufe.zieh(oberflaeche.rufe_puh);
    if (_band?.daten('ich', text) case final daten?) unawaited(Klang.instanz.ruf('rufe/${text.hashCode}', daten, laut: 0.5));
  }

  /// Gefasst: Wer am nächsten steht, hat das letzte Wort.
  void gefasst() {
    if (_weg || _stand.isEmpty) return;
    final w = _stand.reduce((a, b) => _weit(a) <= _weit(b) ? a : b);
    _wachen[w.id]?.vor = null;
    _sage(w, 'hab');
    _aus = true;
  }

  /// Von vorn, etwa nach dem Rauswurf.
  void neu() {
    still();
    _wachen.clear();
    _stand = const [];
    _ruhe = 5;
    _puh = 0;
    _aus = false;
  }

  /// Hört auf zu reden.
  void still() {
    Klang.instanz.rufStopp();
    if (_wer == null) return;
    _wer = _text = null;
    _rang = -1;
    if (!_weg) notifyListeners();
  }

  void _sage(Wachstand w, String art) {
    final saetze = _saetze[w.id]?[art], rang = _raenge[art]!;
    if (saetze == null || saetze.isEmpty || _wer != null && rang <= _rang) return;
    // Der Reihe nach, von einem zufälligen Anfang an: So kommt jeder Satz dran.
    final m = _wachen[w.id]!;
    final n = m.naechster[art] = ((m.naechster[art] ?? _zufall.nextInt(saetze.length)) + 1) % saetze.length;
    final text = saetze[n], wer = _wie[w.id] ?? w.id;
    final vorher = _rang;
    _rang = rang;
    if (_laut(w) <= 0.02) {
      _rang = vorher;
      return;
    }
    _wer = w.id;
    _text = text;
    _ruhe = rang == 0 ? 9 : 6;
    _nochText = (_band?.dauer(wer, text) ?? Kapitelstimme.lesezeit(text)).inMilliseconds / 1000 + 0.5;
    if (_band?.daten(wer, text) case final daten?) {
      unawaited(Klang.instanz.ruf('wachen_$haus/$wer/$art$n', daten, laut: _laut(w), lage: _lage(w)));
    } else {
      Klang.instanz.rufStopp();
    }
    notifyListeners();
  }

  void _fertig() {
    _wer = _text = null;
    _rang = -1;
    if (!_weg) notifyListeners();
  }

  double _weit(Wachstand w) => math.sqrt(math.pow(w.x - _ichX, 2) + math.pow(w.y - _ichY, 2));

  double _laut(Wachstand w) {
    final ruft = _rang >= 2, x = 1 - _weit(w) / (ruft ? rufweite : brummweite);
    return x <= 0 ? 0 : math.min(1, (ruft ? 1.15 : 0.85) * math.pow(x, 0.8)) * (w.frei ? 1 : 0.5);
  }

  /// Rechts auf dem Schirm liegt, was nach x wächst und nach y fällt.
  double _lage(Wachstand w) => (((w.x - _ichX) - (w.y - _ichY)) / 9).clamp(-0.8, 0.8);

  // --- Schlaf ----------------------------------------------------------------------

  /// Frauen und Leichtgewichte pusten, die anderen sägen.
  static const _leicht = {'w_putz', 'w_student', 'w_technik', 'w_koechin', 'w_jung', 'w_kellner'};

  /// Wer schläft, ist zu hören, solange er schläft ([Klangquellen.lebendes]).
  Iterable<(String, double, double)> schlaefer() => [
    for (final w in _stand)
      if (w.lage == Wachlage.schlaeft && _wer != w.id) (_leicht.contains(w.id) ? 'quelle_schlafatem' : 'quelle_schnarchen', w.x, w.y),
  ];

  @override
  void dispose() {
    still();
    _weg = true;
    _band?.dispose();
    super.dispose();
  }
}

class _Wache {
  _Wache(this.lage, this.bis);
  Wachlage lage;

  /// Sekunden, bis sie wieder etwas vor sich hin sagt.
  double bis;

  /// Was sie gleich sagt, und in wie vielen Sekunden.
  (String, double)? vor;
  bool gejagt = false;
  final Map<String, int> naechster = {};
}
