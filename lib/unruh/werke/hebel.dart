import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Zwei Hebel in zwei Zimmern, und beide müssen zugleich fallen. Welchen von dreien man am Schrank nimmt, sagen drei Lampen.
class Hebelbuch {
  Hebelbuch(Rng r) {
    final wohin = [for (var i = 0; i < 8; i++) i % hebel];
    r.shuffle(wohin);
    fuer = wohin;
  }

  static const hebel = 3;

  /// Zu jedem Lampenbild (drei Bits, links zuerst) der richtige Hebel.
  late final List<int> fuer;
}

class Hebelfach extends Fach {
  Hebelfach(this._buch, Rng r) : super(Werk.hebel) {
    lampen = r.nextInt(8);
  }

  /// So weit dürfen die beiden Handgriffe auseinanderliegen. Die Leitung zwischen den Geräten braucht auch ein wenig.
  static const spielraum = 900;

  final Hebelbuch _buch;
  late final int lampen;
  int? _schrank, _buchseite;

  /// Wer hat gerade gezogen und wartet auf die andere Seite?
  bool gezogen(Seite s) => (s == Seite.schrank ? _schrank : _buchseite) != null;

  /// Zuletzt haben beide gezogen, aber nicht zugleich; so viele Tausendstel lagen dazwischen.
  int? daneben;

  int get richtiger => _buch.fuer[lampen];
  bool leuchtet(int i) => lampen & (4 >> i) != 0;

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank ? was.length == 2 && was.first >= 0 && was.first < Hebelbuch.hebel && _schrank == null : was.length == 1 && _buchseite == null;

  /// Am Schrank: der Hebel und die eigene Uhr in Tausendsteln, am Handbuch nur die Uhr.
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if (seite == Seite.schrank) {
      if (was.first != richtiger) return Antwort.falsch;
      _schrank = was[1];
    } else {
      _buchseite = was.first;
    }
    final (a, b) = (_schrank, _buchseite);
    if (a == null || b == null) {
      daneben = null;
      return Antwort.weiter;
    }
    if ((a - b).abs() <= spielraum) return offen();
    // Zu früh oder zu spät ist kein Fehler, nur noch einmal.
    daneben = (a - b).abs();
    _schrank = _buchseite = null;
    return Antwort.weiter;
  }

  @override
  (Seite, List<int>) loesung(int rest) => _schrank == null ? (Seite.schrank, [richtiger, _buchseite ?? 0]) : (Seite.buch, [_schrank!]);
}
