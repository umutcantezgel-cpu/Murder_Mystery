import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'runde.dart';

/// Was jemand in einer Runde geschafft hat. [guete] null heißt aufgegeben.
typedef Zug = ({int guete, int sekunden});

/// Wer mitspielt: ein Name und das Gesicht eines Stammgasts.
class Mitspieler {
  Mitspieler(this.gast, this.name);

  /// Kennung des Stammgasts, der auf der Schiene läuft.
  final String gast;
  final String name;

  /// Je Runde ein Zug.
  final List<Zug> zuege = [];

  /// Je Runde, wie viel dafür dazukam.
  final List<int> dazu = [];
  int get punkte => dazu.fold(0, (a, b) => a + b);
  int get sekunden => zuege.fold(0, (a, z) => a + z.sekunden);
}

enum TurnierPhase { aussuchen, spielen, stand, ende }

/// Zwei bis sechs Leute an einem Gerät. In jeder Runde sucht jemand eine Schublade aus, dann löst jeder
/// eine eigene Aufgabe daraus, gleich schwer, aber nicht dieselbe: Zusehen verrät also nichts.
class Turnier {
  Turnier({required this.leute, required this.runden, required this.stufe, required List<String> arten, required int saat})
    : _r = Rng(saat),
      _arten = [for (final a in arten) if (!_zuLang.contains(a)) a],
      assert(leute.length >= 2 && leute.length <= 6) {
    _neueRunde();
  }

  /// Hier dauert eine Aufgabe zu lange zum Zusehen, oder die Uhr sagt nichts aus.
  static const _zuLang = {'auswahl', 'tischordnung', 'stille'};
  static const wahl = 3;

  final List<Mitspieler> leute;
  final int runden, stufe;
  final Rng _r;
  final List<String> _arten;
  final Set<String> _dran = {};

  /// Ab null.
  int runde = 0;

  /// Wer als Nächstes spielt.
  int dran = 0;
  TurnierPhase phase = TurnierPhase.aussuchen;

  /// Drei Schubladen, aus denen [waehlt] eine aussucht.
  late List<String> auswahl;
  String? art;
  late Aufgabe aufgabe;

  Mitspieler get spieler => leute[dran];

  /// Wer hinten liegt, sucht aus. Bei Gleichstand, wer es länger nicht durfte.
  late int waehlt;
  final List<int> _zuletzt = [];

  void _neueRunde() {
    art = null;
    phase = TurnierPhase.aussuchen;
    final alle = [for (final a in _arten) if (!_dran.contains(a)) a];
    if (alle.length < wahl) {
      _dran.clear();
      alle
        ..clear()
        ..addAll(_arten);
    }
    _r.shuffle(alle);
    auswahl = alle.take(wahl).toList();
    final wenigste = leute.map((s) => s.punkte).reduce((a, b) => a < b ? a : b);
    final hinten = [for (var i = 0; i < leute.length; i++) if (leute[i].punkte == wenigste) i];
    hinten.sort((a, b) => _zuletzt.lastIndexOf(a).compareTo(_zuletzt.lastIndexOf(b)));
    waehlt = hinten.first;
    // Wer aussucht, beginnt. Danach geht es reihum.
    dran = waehlt;
  }

  void waehle(String welche) {
    assert(phase == TurnierPhase.aussuchen && auswahl.contains(welche));
    art = welche;
    _dran.add(welche);
    _zuletzt.add(waehlt);
    phase = TurnierPhase.spielen;
    _lege();
  }

  void _lege() => aufgabe = (art: art!, stufe: stufe, saat: _r.nextInt(1 << 30));

  /// Der letzte Zug, der gespielt wurde, für die Übergabe.
  (Mitspieler, Zug)? get davor {
    final i = (dran - 1 + leute.length) % leute.length;
    return leute[i].zuege.length > runde ? (leute[i], leute[i].zuege.last) : null;
  }

  void fertig(Zug zug) {
    assert(phase == TurnierPhase.spielen);
    spieler.zuege.add(zug);
    dran = (dran + 1) % leute.length;
    if (dran != waehlt) return _lege();
    final punkte = rechne([for (final s in leute) s.zuege[runde]]);
    for (final (i, s) in leute.indexed) {
      s.dazu.add(punkte[i]);
    }
    phase = TurnierPhase.stand;
  }

  /// So viele Punkte wie der Stempel wert ist, dazu zwei für die Schnellsten und ab drei Leuten einer für die Zweiten.
  static List<int> rechne(List<Zug> zuege) {
    final zeiten = {for (final z in zuege) if (z.guete > 0) z.sekunden}.toList()..sort();
    return [
      for (final z in zuege)
        if (z.guete == 0) 0 else z.guete + switch (zeiten.indexOf(z.sekunden)) { 0 => 2, 1 when zuege.length > 2 => 1, _ => 0 },
    ];
  }

  void weiter() {
    assert(phase == TurnierPhase.stand);
    if (++runde >= runden) {
      phase = TurnierPhase.ende;
    } else {
      _neueRunde();
    }
  }

  /// Von vorn nach hinten. Bei gleich vielen Punkten zählt die Zeit.
  List<Mitspieler> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte.compareTo(a.punkte) : a.sekunden.compareTo(b.sekunden));

  /// Weiter vorn auf der Schiene kann niemand landen.
  int get hoechstens => runden * 5;
}
