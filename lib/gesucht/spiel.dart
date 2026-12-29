import 'dart:math' as math;

import 'vorrat.dart';

/// Ein Begriff, der auf der Stirn stand.
typedef Treffer = ({int nr, bool richtig});

/// Was eine Bande in einer Runde geschafft hat.
class Beute {
  const Beute({required this.bande, required this.fach, required this.treffer, this.auftrag});
  final int bande;
  final Fach fach;
  final List<Treffer> treffer;

  /// Mit angenommenem Sonderauftrag zählt jeder Treffer doppelt.
  final int? auftrag;

  int get richtige => treffer.where((t) => t.richtig).length;
  int get punkte => richtige * (auftrag == null ? 1 : 2);
}

/// Die Regeln eines Abends mit „Gesucht!“, ohne Oberfläche.
///
/// Reihum ist eine Bande dran: Sie sucht sich eins von drei Fächern aus, nimmt den Sonderauftrag an oder lehnt ihn ab, und
/// eine Person hält das Handy an die Stirn. Spielt nur eine Bande, spielen alle zusammen gegen die eigene Bestleistung.
class Gesuchtspiel {
  Gesuchtspiel({required this.vorrat, required this.banden, required this.durchgaenge, required this.faecher, required this.mitAuftraegen, required this.kennt, math.Random? zufall}) : _z = zufall ?? math.Random() {
    _teileAus();
  }

  static const zeiten = [45, 60, 90], runden = [1, 2, 3], hoechstens = 4, auswahl = 3;

  final Gesuchtvorrat vorrat;

  /// Nummern in [Bande.alle].
  final List<int> banden;
  final int durchgaenge;
  final List<Fach> faecher;
  final bool mitAuftraegen;

  /// Welche Begriffe eines Fachs hier schon einmal dran waren.
  final Set<int> Function(String fach) kennt;
  final math.Random _z;

  final List<Beute> beute = [];

  /// Drei Fächer zur Wahl und der Auftrag, den es dazu gibt.
  late List<Fach> angebot;
  int? auftrag;
  final List<Fach> _stapel = [];
  final List<int> _auftragsstapel = [];
  final Map<String, Set<int>> _heute = {};

  int get zug => beute.length;
  int get amZug => zug % banden.length;
  int get durchgang => zug ~/ banden.length;
  bool get vorbei => zug >= banden.length * durchgaenge;

  void _teileAus() {
    angebot = [];
    final n = math.min(auswahl, faecher.length);
    while (angebot.length < n) {
      if (_stapel.isEmpty) _stapel.addAll([...faecher]..shuffle(_z));
      final i = _stapel.indexWhere((f) => !angebot.contains(f));
      if (i < 0) {
        _stapel.clear();
        continue;
      }
      angebot.add(_stapel.removeAt(i));
    }
    if (!mitAuftraegen) return;
    if (_auftragsstapel.isEmpty) _auftragsstapel.addAll([for (var i = 0; i < vorrat.auftraege.length; i++) i]..shuffle(_z));
    auftrag = _auftragsstapel.removeLast();
  }

  /// Sonderaufträge gibt es nur, wo geredet wird.
  bool geht(Fach f) => auftrag != null && f.art == Fachart.erklaeren;

  /// Alle Begriffe eines Fachs in der Reihenfolge, in der sie drankommen: erst die, die hier noch niemand kennt.
  List<int> stapel(Fach f) {
    final heute = _heute[f.id] ?? const {}, bekannt = kennt(f.id);
    int rang(int i) => heute.contains(i) ? 2 : (bekannt.contains(i) ? 1 : 0);
    final alle = [for (var i = 0; i < f.begriffe.length; i++) i]..shuffle(_z);
    return [for (var r = 0; r < 3; r++) ...alle.where((i) => rang(i) == r)];
  }

  void trageEin(Beute b) {
    beute.add(b);
    (_heute[b.fach.id] ??= {}).addAll([for (final t in b.treffer) t.nr]);
    if (!vorbei) _teileAus();
  }

  int punkte(int bande) => beute.where((b) => b.bande == bande).fold(0, (n, b) => n + b.punkte);
  int richtige(int bande) => beute.where((b) => b.bande == bande).fold(0, (n, b) => n + b.richtige);

  /// Die Banden nach Punkten, die beste zuerst.
  List<int> get rang => [for (var i = 0; i < banden.length; i++) i]..sort((a, b) => punkte(b) != punkte(a) ? punkte(b) - punkte(a) : a - b);

  /// Bei Gleichstand mehrere.
  List<int> get sieger => [for (final i in rang) if (punkte(i) == punkte(rang.first)) i];

  /// Die beste Runde einer Bande.
  Beute besteVon(int bande) => beute.where((b) => b.bande == bande).reduce((a, b) => b.richtige > a.richtige ? b : a);
}
