import 'dart:math' as math;

import '../../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../nacht.dart';

enum Diebesphase { planen, knobeln, stand, ende }

/// Wie weit jemand mit einer Nacht ist.
class Versuch {
  /// Wen die Person zu Unrecht in Verdacht hatte, der Reihe nach.
  final List<int> falsch = [];
  final List<int> tipps = [];

  /// Als Wievielte die Person die Nacht gelöst hat, ab null; `null`, solange sie es nicht hat.
  int? platz;
}

/// „Reihum der Dieb“: Alle planen zugleich eine Nacht, dann knobeln sie nacheinander daran, und wer sie geplant hat,
/// sieht zu.
///
/// Alles ändert sich nur durch Züge, darum steht nach denselben Zügen auf jedem Gerät dasselbe: `sitz <Kennung>…`,
/// `plan <Code>`, `los`, `falsch <Nacht> <Puppe>`, `tipp <Nacht> <Puppe>`, `richtig <Nacht>`, `zeit <Nacht>` und
/// `weiter <Nacht>`.
class Diebesrunde {
  Diebesrunde({required this.lies});

  /// Liest eine Nacht aus ihrem Code; `null`, wenn sie sich nicht eindeutig lösen lässt.
  final Nacht? Function(String code) lies;

  /// Wer am Tisch sitzt, in fester Reihenfolge.
  List<String> sitze = const [];
  Diebesphase phase = Diebesphase.planen;

  final Map<String, Nacht> _plaene = {};
  bool abgegeben(String wer) => _plaene.containsKey(wer);
  Nacht? planVon(String wer) => _plaene[wer];

  /// Die Nächte in der Reihenfolge, in der sie auf den Tisch kommen.
  List<({String von, Nacht nacht})> naechte = const [];
  int nr = 0;
  ({String von, Nacht nacht}) get jetzt => naechte[nr];

  /// Je Nacht, wer wie weit ist.
  final List<Map<String, Versuch>> _versuche = [];
  Versuch versuch(int nacht, String wer) => (nacht < _versuche.length ? _versuche[nacht][wer] : null) ?? Versuch();

  /// Wer an der Nacht auf dem Tisch knobelt.
  List<String> get knobler => [for (final s in sitze) if (s != jetzt.von) s];
  List<String> get offen => [for (final s in knobler) if (versuch(nr, s).platz == null) s];

  /// Wer die aktuelle Nacht zuerst gelöst hat.
  String? get erster => _versuche[nr].entries.where((e) => e.value.platz == 0).firstOrNull?.key;

  Set<String> _bereit = {};
  bool bereit(String wer) => _bereit.contains(wer);

  // --- Punkte --------------------------------------------------------------------

  /// Drei Punkte fürs Lösen, je Irrtum und Tipp einer weniger, einer mehr für die Schnellsten. Wer geplant hat, bekommt
  /// einen für jeden falschen Verdacht und zwei für alle, die es nicht herausbekommen.
  int punkte(int nacht, String wer) {
    if (nacht >= naechte.length || nacht > nr || (nacht == nr && phase == Diebesphase.knobeln)) return 0;
    final alle = _versuche[nacht];
    if (naechte[nacht].von == wer) return alle.values.fold(0, (n, v) => n + v.falsch.length + (v.platz == null ? 2 : 0));
    final v = alle[wer];
    if (v?.platz == null) return 0;
    return math.max(1, 3 - v!.falsch.length - v.tipps.length) + (v.platz == 0 && alle.length > 1 ? 1 : 0);
  }

  /// Wie viele Nächte die Person als Erste gelöst hat.
  int zuerst(String wer) => _versuche.where((v) => v[wer]?.platz == 0).length;

  int gesamt(String wer) => [for (var i = 0; i < naechte.length; i++) punkte(i, wer)].fold(0, (a, b) => a + b);

  /// Alle, die je mitgespielt haben, die Besten zuerst.
  List<String> get rangliste {
    final alle = <String>{...sitze, for (final x in naechte) x.von, for (final v in _versuche) ...v.keys}.toList();
    return alle..sort((a, b) => gesamt(b) != gesamt(a) ? gesamt(b) - gesamt(a) : alle.indexOf(a) - alle.indexOf(b));
  }

  // --- Züge ----------------------------------------------------------------------

  bool _knobelt(String wer, Object? nacht) => phase == Diebesphase.knobeln && nacht == nr && knobler.contains(wer) && versuch(nr, wer).platz == null;

  /// Darf [z] jetzt geschehen?
  bool darf(Zug z) => switch (z.was) {
        ['sitz', ...final wer] => wer.isNotEmpty && wer.every((x) => x is String),
        ['plan', final String code] => phase == Diebesphase.planen && sitze.contains(z.von) && !abgegeben(z.von) && code.length < 400 && lies(code) != null,
        ['los'] => phase == Diebesphase.planen && abgegeben(z.von) && _plaene.length > 1,
        ['falsch', final n, final int p] => _knobelt(z.von, n) && p >= 0 && p < jetzt.nacht.puppen && p != jetzt.nacht.dieb && !versuch(nr, z.von).falsch.contains(p),
        ['tipp', final n, final int p] => _knobelt(z.von, n) && p >= 0 && p < jetzt.nacht.puppen && p != jetzt.nacht.dieb && !versuch(nr, z.von).tipps.contains(p),
        ['richtig', final n] => _knobelt(z.von, n),
        ['zeit', final n] => phase == Diebesphase.knobeln && n == nr && erster != null,
        ['weiter', final n] => phase == Diebesphase.stand && n == nr && sitze.contains(z.von) && !bereit(z.von),
        _ => false,
      };

  /// Führt [z] aus. `false`, wenn der Zug nicht passt; dann ist nichts geschehen, und zwar auf keinem Gerät.
  bool wende(Zug z) {
    if (!darf(z)) return false;
    Versuch ich() => _versuche[nr].putIfAbsent(z.von, Versuch.new);
    switch (z.was) {
      case ['sitz', ...final wer]:
        sitze = [...wer.cast<String>()];
      case ['plan', final String code]:
        _plaene[z.von] = lies(code)!;
      case ['los']:
        _austeilen();
      case ['falsch', _, final int p]:
        ich().falsch.add(p);
      case ['tipp', _, final int p]:
        ich().tipps.add(p);
      case ['richtig', _]:
        ich().platz = _versuche[nr].values.where((v) => v.platz != null).length;
      case ['zeit', _]:
        phase = Diebesphase.stand;
      case ['weiter', _]:
        _bereit.add(z.von);
    }
    _schau();
    return true;
  }

  void _austeilen() {
    // Wer zuerst fertig war, dessen Nacht kommt zuerst.
    naechte = [for (final e in _plaene.entries) (von: e.key, nacht: e.value)];
    nr = 0;
    _tisch();
  }

  void _tisch() {
    phase = Diebesphase.knobeln;
    _bereit = {};
    _versuche.add({for (final s in knobler) s: Versuch()});
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (phase == Diebesphase.planen && _plaene.length > 1 && sitze.every(abgegeben)) _austeilen();
    if (phase == Diebesphase.knobeln) {
      // Wer erst jetzt dazukommt, darf mitknobeln.
      for (final s in knobler) {
        _versuche[nr].putIfAbsent(s, Versuch.new);
      }
      if (offen.isEmpty) phase = Diebesphase.stand;
    }
    if (phase == Diebesphase.stand && sitze.every(bereit)) {
      if (nr + 1 < naechte.length) {
        nr++;
        _tisch();
      } else {
        phase = Diebesphase.ende;
      }
    }
  }
}
