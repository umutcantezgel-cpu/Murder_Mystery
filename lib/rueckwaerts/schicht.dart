import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import 'aufgabe.dart';
import 'gespann.dart';
import 'nacht.dart';
import 'vorrat.dart';
import 'werkstatt.dart';
import 'wiege.dart';

/// Was gerade vom anderen Ende der Leitung kam.
typedef Funkspruch = ({int nr, int platz, String text, bool ruf});

/// Eine Aufgabe, so wie sie dieses Gerät erlebt: der eigene Posten, die Leitung zum anderen und, wenn man allein ist,
/// Oma Dietrich am anderen Ende. Der Stand selbst liegt im [Nachttisch].
class Schicht extends ChangeNotifier {
  Schicht({required this.vorrat, required this.tisch, required this.platz, required this.looks, required this.auftrag, required this.zieh, required this.winke, required this.klang, this.akte = false}) : station = tisch().station, spiel = tisch().spiel {
    _baue();
  }

  final Nachtvorrat vorrat;
  final Nachttisch Function() tisch;

  /// Mitten in einem langen Kapitel: Am anderen Ende ist dann jemand aus dem Kapitel und nicht Oma Dietrich.
  final bool akte;

  /// Der eigene Platz in [Nachttisch.leute].
  final int platz;
  final List<LookDef> looks;
  final Auftrag auftrag;

  /// Wer zieht, und was. Nur allein ist das nicht immer man selbst.
  final void Function(int platz, List<Object?> was) zieh;
  final void Function(List<Object?> was) winke;
  final void Function(String name, double laut) klang;

  final int station, spiel;
  late Aufgabe _aufgabe;
  late Posten posten;
  Gespann? _gespann;
  late final int rolle = tisch().rolle(platz, station);
  bool get zimmerdienst => rolle < 2;

  Funkspruch? spruch;

  /// Nur für Tests: Dort hört ein Rechner zu und kann nichts lesen.
  void Function(String ruf)? onGerufen;
  double _spruchSeit = 0;
  int _nr = 0;
  final _eigene = <int, int>{};

  /// Sekunden, seit das Zimmer geschafft ist.
  double? danach;

  /// Wer am anderen Ende gerade Pause macht.
  final Set<int> pausen = {};
  double _seitUhr = 0, _t = 0;

  void _baue([double t = 0]) {
    final n = tisch();
    _aufgabe = n.aufgabe!;
    _eigene.clear();
    final paar = zimmerdienst ? [n.wer(0, station), n.wer(1, station)] : const [0, 1];
    final look = [for (final p in paar) looks[p]];
    if (n.allein) {
      final g = _gespann = Gespann(
        aufgabe: _aufgabe,
        rolle: rolle,
        look: look,
        wirt: auftrag.gesicht,
        akte: akte,
        onTu: (r, was) => _tu(paar[r], r, was),
        onSag: (satz, mit) => akte ? null : _spricht(paar[1 - rolle], vorrat.satz(satz, mit), ruf: false),
        onRuf: (ruf) {
          onGerufen?.call(ruf);
          _spricht(paar[1 - rolle], worte(ruf), ruf: true);
        },
        onKlang: klang,
      );
      posten = g.posten;
    } else {
      final funk = Funk(
        tu: (was) => _tu(platz, rolle, was),
        winke: (was) => winke(['w', spiel, station, ...was]),
        rufe: (ruf) => winke(['z', spiel, station, ruf]),
        klang: klang,
        sag: (_, _) {},
        look: look,
        wirt: auftrag.gesicht,
        akte: akte,
      );
      posten = zimmerdienst ? bauePosten(_aufgabe, rolle, funk) : WiegePosten(_aufgabe, rolle, funk, () => zieh(platz, ['summ', station, tisch().gesummt(platz) + 1]));
    }
    posten.t = t;
  }

  void _tu(int wer, int r, List<Object?> was) {
    final n = _eigene[r] = math.max(_eigene[r] ?? 0, tisch().zuletzt(r)) + 1;
    zieh(wer, ['tu', station, n, ...was]);
  }

  /// Was auf dem Knopf steht. Gesagt wird, was in [worte] steht.
  String knopfworte(String ruf) => switch (posten.rufknopf(ruf)) { final k when k != ruf => vorrat.ruf(k), _ => worte(ruf) };

  String worte(String ruf) => posten.rufworte(ruf) ?? vorrat.ruf(ruf);

  /// Neue Züge sind da. Fing die Liste von vorn an, gehört der Posten zu einer Aufgabe, die es nicht mehr gibt.
  void pruefe() {
    final n = tisch();
    if (danach == null && (n.station != station || n.spiel != spiel || n.phase == Nachtphase.morgen)) {
      danach = 0;
    } else if (danach == null && n.aufgabe != null && !identical(n.aufgabe, _aufgabe)) {
      _baue(posten.t);
    }
    notifyListeners();
  }

  bool get geschafft => danach != null;

  void rufe(String ruf) {
    if (geschafft) return;
    klang('ruf', 0.5);
    posten.funk.rufe(ruf);
  }

  void _spricht(int wer, String text, {required bool ruf}) {
    if (text.isEmpty) return;
    // Ein ganzer Satz soll nicht im selben Augenblick von einem einzelnen Wort verdrängt werden.
    if (ruf && spruch?.ruf == false && _spruchSeit < 1.1) return;
    if (spruch?.text != text || _spruchSeit > 0.8) klang('funk', 0.25);
    spruch = (nr: ++_nr, platz: wer, text: text, ruf: ruf);
    _spruchSeit = 0;
    notifyListeners();
  }

  /// Oma sagt etwas, das nicht zur Aufgabe gehört.
  void omaSagt(String was) => _spricht(tisch().leute.indexWhere((l) => l.$1 == Nachttisch.oma), vorrat.satz(was), ruf: false);

  void wink(int von, List<Object?> was) {
    switch (was) {
      case ['w', final int s, final int st, ...final rest] when s == spiel && st == station && !geschafft:
        if (zimmerdienst && tisch().rolle(von, station) == 1 - rolle) posten.wink(rest);
      case ['z', final int s, final int st, final String ruf] when s == spiel && st == station && !geschafft:
        if (tisch().rolle(von, station) > 1) return;
        if (zimmerdienst) posten.gerufen(ruf);
        onGerufen?.call(ruf);
        _spricht(von, worte(ruf), ruf: true);
      case ['uhr', final int s, final int st, final num t] when s == spiel && st == station:
        // Wer kurz weg war, holt die Zeit wieder ein.
        if (t > posten.t + 0.4) posten.t = t.toDouble();
        if (pausen.remove(von)) notifyListeners();
      case ['pause', final int an]:
        if (an == 1 ? pausen.add(von) : pausen.remove(von)) notifyListeners();
    }
  }

  void vergeht(double dt) {
    if (_weggeraeumt) return;
    _t += dt;
    _spruchSeit += dt;
    if (spruch case final s? when _spruchSeit > (s.ruf ? 2.4 : 2.6 + s.text.length * 0.05)) {
      spruch = null;
      notifyListeners();
    }
    if (danach case final d?) danach = d + dt;
    if (_gespann case final g?) {
      g.vergeht(dt);
    } else {
      posten.vergeht(dt);
      _seitUhr += dt;
      if (_seitUhr > 2 && zimmerdienst && !geschafft) {
        _seitUhr = 0;
        winke(['uhr', spiel, station, (posten.t * 10).round() / 10]);
      }
    }
  }

  /// Wie lange dieses Zimmer schon dauert, Pausen nicht gerechnet.
  double get dauer => _t;

  /// Die Uhr der Bühne kann noch einmal ticken, nachdem das Zimmer schon weggeräumt ist.
  bool _weggeraeumt = false;
  @override
  void dispose() {
    _weggeraeumt = true;
    super.dispose();
  }

  @override
  void notifyListeners() => _weggeraeumt ? null : super.notifyListeners();

  void pausiere(bool an) => tisch().allein ? null : winke(['pause', an ? 1 : 0]);
}
