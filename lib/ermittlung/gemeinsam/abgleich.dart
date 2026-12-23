import 'dart:convert';

import '../kapitel.dart';
import '../stand.dart';

/// Was aus der Runde ankam und für die Oberfläche neu ist.
typedef Nachricht = ({String von, List<Fakt> fakten, List<String> szenen});

/// Hält den [stand] mit denen der anderen gleich, ohne dass ein Gerät Regie führt.
///
/// Merkmale wachsen nur, also genügt Vereinigen. Was sich ändern kann (Verhör,
/// Rätsel, Lücken im Bericht, Türen), trägt eine Uhr: Die spätere Änderung gilt,
/// bei Gleichstand die mit der größeren Kennung. Damit kommen alle zum selben
/// Ergebnis, egal in welcher Reihenfolge die Nachrichten eintreffen. Ging etwas
/// verloren, zeigt es der Fingerabdruck im [puls], und die Geräte tauschen
/// einmal alles aus.
class Abgleich {
  Abgleich(this.stand, {required this.ich, required this.sende, this.beiNachricht, Json? gespeichert}) {
    for (final e in ((gespeichert?['uhren'] as Map?) ?? const {}).entries) {
      if (e.value case [final int zeit, final String wer]) {
        _uhren[e.key as String] = (zeit: zeit, wer: wer);
        if (zeit > _uhr) _uhr = zeit;
      }
    }
    _patzer.addAll(((gespeichert?['patzer'] as Map?) ?? const {}).cast<String, int>());
    _bekannt.addAll(stand.merkmale.where(teilbar));
    _bekannt.addAll(((gespeichert?['erlebt'] as List?) ?? const []).cast<String>());
    _werte.addAll({for (final e in stand.wechselndes.entries) e.key: jsonEncode(e.value)});
    for (final k in _werte.keys) {
      _uhren[k] ??= (zeit: 1, wer: ich);
    }
    stand
      ..addListener(_pruefe)
      ..beiSzene = _szenen.add;
  }

  final ErmittlungsStand stand;
  final String ich;
  final void Function(Json m) sende;
  final void Function(Nachricht n)? beiNachricht;

  /// Vereinigung aller Merkmale der Runde; der Stand kann bei Ereignissen nachhinken.
  final Set<String> _bekannt = {};
  final Map<String, ({int zeit, String wer})> _uhren = {};
  final Map<String, String> _werte = {};
  final List<String> _szenen = [];

  /// Fehlversuche je Person; für die Sterne zählen alle zusammen.
  final Map<String, int> _patzer = {};
  int _uhr = 1;
  bool _nimmtAn = false;

  int get _fremdePatzer => _patzer.entries.where((e) => e.key != ich).fold(0, (a, e) => a + e.value);

  /// Vorspann und Einzelheiten am eigenen Gerät gehen die anderen nichts an.
  static bool teilbar(String merkmal) => !merkmal.startsWith('m_vorspann') && merkmal != ErmittlungsStand.siegelMerkmal;

  // --- Eigenes hinaus ------------------------------------------------------------

  void _pruefe() {
    if (_nimmtAn) return;
    final m = [for (final x in stand.merkmale) if (teilbar(x) && _bekannt.add(x)) x];
    final jetzt = stand.wechselndes;
    final w = <String, Object?>{};
    for (final k in {...jetzt.keys, ..._werte.keys}) {
      final neu = jsonEncode(jetzt[k]);
      if (neu == (_werte[k] ?? 'null')) continue;
      _werte[k] = neu;
      _uhren[k] = (zeit: ++_uhr, wer: ich);
      w[k] = [_uhr, ich, jetzt[k]];
    }
    final patzer = stand.fehler - _fremdePatzer;
    final p = patzer != (_patzer[ich] ?? 0);
    if (p) _patzer[ich] = patzer;
    if (m.isEmpty && w.isEmpty && !p && _szenen.isEmpty) return;
    final s = _szenen.toList();
    _szenen.clear();
    sende({if (m.isNotEmpty) 'm': m, if (w.isNotEmpty) 'w': w, if (p) 'p': {ich: patzer}, if (s.isNotEmpty) 's': s});
  }

  /// Der ganze Stand, für neue Leute und nach Lücken.
  Json alles() {
    final jetzt = stand.wechselndes;
    return {
      'm': _bekannt.toList(),
      'w': {for (final e in _uhren.entries) e.key: [e.value.zeit, e.value.wer, jetzt[e.key]]},
      'p': _patzer,
    };
  }

  // --- Fremdes herein ------------------------------------------------------------

  void empfange(String von, Json m) {
    // Noch nicht gesendetes Eigenes zuerst, sonst gälte es danach als bekannt.
    _pruefe();
    _nimmtAn = true;
    final neu = [for (final x in ((m['m'] as List?) ?? const []).cast<String>()) if (teilbar(x) && _bekannt.add(x)) x];
    for (final e in ((m['w'] as Map?) ?? const {}).entries) {
      final [Object? zeit, Object? wer, Object? wert] = e.value as List;
      final k = e.key as String, z = zeit! as int, w = wer! as String;
      if (z > _uhr) _uhr = z;
      final alt = _uhren[k];
      if (alt != null && (alt.zeit > z || (alt.zeit == z && alt.wer.compareTo(w) >= 0))) continue;
      _uhren[k] = (zeit: z, wer: w);
      stand.setze(k, wert);
      _werte[k] = jsonEncode(stand.wechselndes[k]);
    }
    final eigene = stand.fehler - _fremdePatzer;
    for (final e in ((m['p'] as Map?) ?? const {}).entries) {
      final wer = e.key as String, zahl = e.value as int;
      if (wer != ich && zahl > (_patzer[wer] ?? 0)) _patzer[wer] = zahl;
    }
    stand.fehler = eigene + _fremdePatzer;
    final fakten = neu.isEmpty ? const <Fakt>[] : stand.uebernimm(neu);
    _nimmtAn = false;
    final szenen = ((m['s'] as List?) ?? const []).cast<String>();
    if (fakten.isNotEmpty || szenen.isNotEmpty) beiNachricht?.call((von: von, fakten: fakten, szenen: szenen));
  }

  // --- Lücken finden -------------------------------------------------------------

  static int _hash(String s) {
    var h = 7;
    for (final c in s.codeUnits) {
      h = (h * 131 + c) % 67108859;
    }
    return h;
  }

  /// Fingerabdruck des gemeinsamen Stands, auf allen Geräten gleich.
  int get abdruck {
    var h = 0;
    for (final m in _bekannt) {
      h = (h + _hash(m)) % 67108859;
    }
    for (final e in _uhren.entries) {
      h = (h + _hash('${e.key}|${e.value.zeit}|${e.value.wer}')) % 67108859;
    }
    for (final e in _patzer.entries) {
      if (e.value > 0) h = (h + _hash('${e.key}!${e.value}')) % 67108859;
    }
    return h;
  }

  final Map<String, int> _abweichung = {};

  /// Prüft den Fingerabdruck von [von]. Weicht er zweimal hintereinander ab, ist
  /// etwas verloren gegangen; dann ist der ganze Stand zu schicken (`true`).
  bool weichtAb(String von, int fremd) {
    if (fremd == abdruck) {
      _abweichung.remove(von);
      return false;
    }
    final n = _abweichung[von] = (_abweichung[von] ?? 0) + 1;
    if (n < 2) return false;
    _abweichung.remove(von);
    return true;
  }

  /// Zum Speichern neben [ErmittlungsStand.alsJson].
  Json alsJson() => {
        'uhren': {for (final e in _uhren.entries) e.key: [e.value.zeit, e.value.wer]},
        'patzer': _patzer,
        'erlebt': [for (final m in _bekannt) if (!stand.weiss(m)) m],
      };

  void schliessen() {
    stand
      ..removeListener(_pruefe)
      ..beiSzene = null;
  }
}
