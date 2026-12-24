import 'handgriff.dart';

/// Ein Wort, das man zurückklopfen kann.
class KlopfWort {
  KlopfWort(Map<String, Object?> d) : wort = d.text('wort').toUpperCase(), text = d.text('text'), gut = d['gut'] == true;

  final String wort;

  /// Was danach geschieht, oder warum das nicht das richtige Wort war.
  final String text;
  final bool gut;
}

/// Ein Schritt: Entweder klopft es von drüben ([hoer]), oder man klopft selbst ([worte]).
class KlopfSchritt {
  KlopfSchritt(Map<String, Object?> d)
      : hoer = d.text('hoer').toUpperCase(),
        text = d.text('text'),
        worte = [for (final w in d.liste('worte')) KlopfWort(w)];

  final String hoer, text;
  final List<KlopfWort> worte;
}

enum KlopfPhase { hoeren, lesen, waehlen, klopfen, fertig }

/// Reden durch eine Wand. Jeder Buchstabe sind zwei Gruppen von Schlägen: erst
/// die Reihe auf der Tafel, dann die Spalte. J gibt es nicht, dafür nimmt man I.
class KlopfenSpiel {
  KlopfenSpiel(Map<String, Object?> szene) : schritte = [for (final s in szene.liste('schritte')) KlopfSchritt(s)] {
    _beginne();
  }

  static const tafel = ['ABCDE', 'FGHIK', 'LMNOP', 'QRSTU', 'VWXYZ'];

  /// Reihe und Spalte eines Buchstabens, von eins an gezählt.
  static (int, int)? zeichen(String b) {
    final s = b == 'J' ? 'I' : b;
    for (final (r, z) in tafel.indexed) {
      final c = z.indexOf(s);
      if (c >= 0) return (r + 1, c + 1);
    }
    return null;
  }

  final List<KlopfSchritt> schritte;
  int schritt = 0;
  KlopfPhase phase = KlopfPhase.fertig;

  /// Schon gelesene oder geklopfte Buchstaben des laufenden Wortes.
  int weit = 0;

  /// Welches Wort man klopft, und welche schon nicht passten.
  int? wahl;
  final Set<int> verworfen = {};

  /// Schläge der ersten Gruppe, wenn sie zu ist, und der laufenden.
  int reihe = 0, schlaege = 0;

  KlopfSchritt? get jetzt => schritt < schritte.length ? schritte[schritt] : null;
  String get wort => jetzt == null ? '' : (jetzt!.worte.isEmpty ? jetzt!.hoer : (wahl == null ? '' : jetzt!.worte[wahl!].wort));
  String get buchstabe => weit < wort.length ? wort[weit] : '';

  void _beginne() {
    weit = reihe = schlaege = 0;
    wahl = null;
    verworfen.clear();
    final s = jetzt;
    if (s == null) {
      phase = KlopfPhase.fertig;
    } else if (s.worte.isEmpty) {
      phase = KlopfPhase.hoeren;
    } else if (s.worte.length == 1) {
      wahl = 0;
      phase = KlopfPhase.klopfen;
    } else {
      phase = KlopfPhase.waehlen;
    }
  }

  void gehoert() => phase = KlopfPhase.lesen;

  /// Schreibt [b] hin, wenn es der Buchstabe ist.
  bool lies(String b) {
    if (phase != KlopfPhase.lesen || zeichen(buchstabe) != zeichen(b)) return false;
    weit++;
    return true;
  }

  bool waehle(int i) {
    if (!jetzt!.worte[i].gut) {
      verworfen.add(i);
      return false;
    }
    wahl = i;
    phase = KlopfPhase.klopfen;
    return true;
  }

  void klopf() => schlaege = schlaege < 9 ? schlaege + 1 : 9;

  /// Die Gruppe ist zu Ende. `null`: jetzt kommt die Spalte, sonst: stimmte der Buchstabe?
  bool? gruppe() {
    if (schlaege == 0) return null;
    if (reihe == 0) {
      reihe = schlaege;
      schlaege = 0;
      return null;
    }
    final gut = zeichen(buchstabe) == (reihe, schlaege);
    reihe = schlaege = 0;
    if (gut) weit++;
    return gut;
  }

  /// Ist das Wort fertig?
  bool get ganz => wort.isNotEmpty && weit >= wort.length;

  void weiter() {
    schritt++;
    _beginne();
  }

  /// Man fängt einen Schritt nach einer Pause immer von vorn an.
  List<int> get stand => [schritt];
  void uebernimm(Object? v) {
    if (v is! List || v.length != 1 || v.first is! num) return;
    final s = (v.first as num).toInt();
    if (s < 0 || s > schritte.length || s == schritt) return;
    schritt = s;
    _beginne();
  }
}
