import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import 'aussage.dart';
import 'beruf.dart';
import 'reise.dart';
import 'tisch.dart';
import 'vorrat.dart';

/// Was die Kapitänin rät: Aus diesen Sätzen zusammen folgt, was mit [platz] ist.
typedef Rat = ({List<int> aus, int platz, bool blind});

/// Ein Helfer am Tisch: jemand aus der Mannschaft oder eine Sache vom Kiosk.
typedef Helfer = ({Hilfe kann, int? person, bool bereit});

/// Wie eine Frage nach der Karte ausging.
enum Frage { mitKarte, geschuetzt, ohneKarte }

/// Ein Abend am Kapitänstisch: der ausgeloste [tisch] und was man schon darüber weiß.
class Abend extends ChangeNotifier {
  Abend({required this.vorrat, required this.tisch, required this.stand, required this.saat, required this.geduld, this.gespraeche, this.onStand});

  final Passagiervorrat vorrat;
  final Tisch tisch;
  final Tischstand stand;
  final int saat;

  /// Was die Kapitänin noch mitmacht.
  int geduld;

  /// So viele Gespräche gehen, bevor das Licht ausgeht.
  final int? gespraeche;

  /// Nach jedem Schritt, um ihn zu sichern.
  final VoidCallback? onStand;

  /// Der Platz, um den es gerade geht.
  int? gewaehlt;

  /// Es werden gerade Leute ausgesucht: für wen oder wofür, und welche schon.
  ({Hilfe? hilfe, int? person, int? platz, int wieviele})? sucht;
  final List<int> ausgesucht = [];

  /// Der letzte Rat, solange er noch etwas Neues sagt.
  Rat? rat;

  int get n => tisch.n;
  Person person(int platz) => vorrat.leute[tisch.leute[platz]];
  String name(int platz) => person(platz).vorname;
  String berufsname(int platz) => vorrat.beruf(tisch.berufe[platz], weiblich: person(platz).weiblich);

  bool gehoert(int platz) => stand.gehoert.contains(platz);
  bool heiser(int platz) => tisch.aussagen[platz] == null;
  bool get fertig => stand.ohneKarte.length == tisch.blinde.length;
  int get fehlen => tisch.blinde.length - stand.ohneKarte.length;
  bool get dunkel => gespraeche != null && stand.gehoert.length >= gespraeche!;

  /// Will erst zwei oder eine Person gezeigt bekommen und hat das noch nicht.
  bool willFragen(int platz) => gehoert(platz) && tisch.aussagen[platz] != null && tisch.berufe[platz].fragt > 0 && !stand.dazu.any((z) => z.satz.wer == platz && z.als == tisch.berufe[platz]);

  /// Alles, was jemand bisher gesagt hat.
  List<Zusatz> saetzeVon(int platz) => [
    if (gehoert(platz))
      if (tisch.aussagen[platz] case final a? when a.art != Satzart.stumm || tisch.berufe[platz].fragt == 0 || willFragen(platz)) (satz: a, als: tisch.berufe[platz]),
    for (final z in stand.dazu)
      if (z.satz.wer == platz) z,
  ];

  /// Alle Sätze, aus denen sich etwas schließen lässt, der Reihe nach um den Tisch.
  List<Zusatz> get alleSaetze => [for (var i = 0; i < n; i++) ...saetzeVon(i)];

  String text(Zusatz z) => vorrat.satz(z.satz, z.als, name);

  void _neu() {
    onStand?.call();
    notifyListeners();
  }

  /// Tippt einen Platz an. Gibt zurück, ob jemand zum ersten Mal etwas sagt.
  bool tippe(int platz) {
    if (sucht != null) {
      _sucheAus(platz);
      return false;
    }
    gewaehlt = platz;
    final neu = !gehoert(platz) && !dunkel;
    if (neu) stand.gehoert.add(platz);
    neu ? _neu() : notifyListeners();
    return neu;
  }

  void waehle(int? platz) {
    gewaehlt = platz;
    notifyListeners();
  }

  void schreibe(int platz, Zeichen? z) {
    z == null || stand.zeichen[platz] == z ? stand.zeichen.remove(platz) : stand.zeichen[platz] = z;
    _neu();
  }

  /// „Die Fahrkarte, bitte!“
  Frage frage(int platz) {
    rat = null;
    stand.zeichen.remove(platz);
    if (tisch.blinde.contains(platz)) {
      stand.ohneKarte.add(platz);
      _neu();
      return Frage.ohneKarte;
    }
    stand.mitKarte.add(platz);
    stand.falsch++;
    final geschuetzt = stand.schutz > 0;
    geschuetzt ? stand.schutz-- : geduld--;
    _neu();
    return geschuetzt ? Frage.geschuetzt : Frage.mitKarte;
  }

  // Leute aussuchen, für jemanden am Tisch oder einen Helfer.

  void sucheFuerPlatz(int platz) => _suche((hilfe: null, person: null, platz: platz, wieviele: tisch.berufe[platz].fragt));

  void _suche(({Hilfe? hilfe, int? person, int? platz, int wieviele}) was) {
    ausgesucht.clear();
    sucht = was;
    notifyListeners();
  }

  void brichAb() {
    ausgesucht.clear();
    sucht = null;
    notifyListeners();
  }

  bool darf(int platz) {
    final s = sucht;
    if (s == null) return true;
    if (s.platz == platz) return false;
    if (s.hilfe == Hilfe.nachreden) return !heiser(platz) && gehoert(platz) && !willFragen(platz);
    if (s.hilfe != null) return !stand.ohneKarte.contains(platz) && !stand.mitKarte.contains(platz) || s.hilfe == Hilfe.gleich || s.hilfe == Hilfe.dreier;
    return true;
  }

  void _sucheAus(int platz) {
    final s = sucht!;
    if (!darf(platz)) return;
    ausgesucht.contains(platz) ? ausgesucht.remove(platz) : ausgesucht.add(platz);
    if (ausgesucht.length < s.wieviele) return notifyListeners();
    final p = [...ausgesucht];
    ausgesucht.clear();
    sucht = null;
    if (s.platz case final wer?) {
      stand.dazu.add((satz: _antwort(wer, p), als: tisch.berufe[wer]));
      gewaehlt = wer;
      _neu();
    } else {
      _hilf(s.hilfe!, p, s.person);
    }
  }

  /// Die Antwort einer Detektivin oder eines Hellsehers: wahr, oder eben eine falsche Zahl.
  Aussage _antwort(int wer, List<int> p) {
    final echt = bits(maske(tisch.blinde) & maske(p));
    var zahl = echt;
    if (tisch.sagtFalsches(wer)) {
      final andere = [for (var z = 0; z <= p.length; z++) if (z != echt) z];
      zahl = andere[Rng(Rng.hashString('$saat $wer $p')).nextInt(andere.length)];
    }
    return Aussage(Satzart.zahl, wer, plaetze: p, zahl: zahl);
  }

  // Helfer

  /// Was gerade benutzt wurde und wieder eingesteckt werden muss, meldet [onHilfe].
  void Function(Hilfe hilfe, int? person)? onHilfe;

  bool geht(Hilfe h) => switch (h) {
    Hilfe.nachreden => [for (var i = 0; i < n; i++) if (gehoert(i) && !heiser(i) && !willFragen(i)) i].isNotEmpty,
    Hilfe.ehrlicher => _mitUnbekannt.isNotEmpty,
    Hilfe.luegenzahl => _redeten.isNotEmpty,
    _ => true,
  };

  List<int> get _mitUnbekannt => [for (var i = 0; i < n; i++) if (!tisch.blinde.contains(i) && !stand.mitKarte.contains(i)) i];
  List<int> get _redeten => [for (var i = 0; i < n; i++) if (gehoert(i) && !heiser(i) && tisch.aussagen[i]!.art != Satzart.stumm) i];

  void hilfe(Hilfe h, int? person) {
    if (!geht(h)) return;
    if (h.zeigt > 0) return _suche((hilfe: h, person: person, platz: null, wieviele: h.zeigt));
    _hilf(h, const [], person);
  }

  void _hilf(Hilfe h, List<int> p, int? wer) {
    final blind = maske(tisch.blinde), falsch = tisch.wahrheit.falsch;
    switch (h) {
      case Hilfe.tasche:
        final ohne = tisch.blinde.contains(p.first);
        stand.notizen.add((hilfe: h, plaetze: p, zahl: ohne ? 1 : 0));
        ohne ? stand.zeichen[p.first] = Zeichen.ohne : stand.mitKarte.add(p.first);
        gewaehlt = p.first;
      case Hilfe.nachreden:
        stand.dazu.add(_nochEiner(p.first));
        gewaehlt = p.first;
      case Hilfe.gleich:
        stand.notizen.add((hilfe: h, plaetze: p, zahl: (blind >> p[0] ^ blind >> p[1]) & 1 == 0 ? 1 : 0));
      case Hilfe.dreier:
        stand.notizen.add((hilfe: h, plaetze: p, zahl: blind & maske(p) == 0 ? 0 : 1));
      case Hilfe.ehrlicher:
        final wen = _mitUnbekannt, i = wen[Rng(Rng.hashString('$saat kennt ${stand.notizen.length}')).nextInt(wen.length)];
        stand.notizen.add((hilfe: h, plaetze: [i], zahl: 0));
        stand.mitKarte.add(i);
        gewaehlt = i;
      case Hilfe.verwirrt:
        stand.notizen.add((hilfe: h, plaetze: [for (var i = 0; i < n; i++) if ((falsch & ~blind) >> i & 1 == 1) i], zahl: 0));
      case Hilfe.luegenzahl:
        final wer = _redeten;
        stand.notizen.add((hilfe: h, plaetze: wer, zahl: bits(falsch & maske(wer))));
      case Hilfe.schutz:
        stand.schutz++;
      case Hilfe.geduld:
        geduld = math.min(Reise.meisteGeduld, geduld + 1);
      case Hilfe.trinkgeld:
        break;
    }
    stand.benutzt.add(h);
    onHilfe?.call(h, wer);
    _neu();
  }

  /// Noch ein Satz von derselben Person, möglichst einer, der etwas Neues sagt.
  Zusatz _nochEiner(int wer) {
    final als = tisch.berufe[wer] == Beruf.dichter || tisch.berufe[wer].fragt > 0 ? Beruf.buchhalter : tisch.berufe[wer];
    final w = RngRandom(Rng(Rng.hashString('$saat noch $wer ${stand.dazu.length}')));
    final merk = {for (final m in Merkmal.values) m: [for (var i = 0; i < n; i++) if (person(i).merkmale.contains(m)) i]};
    final wahr = tisch.wahrheit, soll = !tisch.sagtFalsches(wer), bisher = nochMoeglich();
    (Aussage, int)? beste;
    for (final b in {als, Beruf.buchhalter}) {
      for (final a in saetze(b, wer, n, tisch.blinde.length, merk, w)..shuffle(w)) {
        if (a.gilt(wahr.blind, wahr.falsch, n) != soll) continue;
        final p = a.pruefer(n), bleibt = [for (final s in bisher) if (p(s.blind, s.falsch) == (s.falsch >> wer & 1 == 0)) s].length;
        if (beste == null || bleibt < beste.$2) beste = (a, bleibt);
      }
      if (beste != null && beste.$2 < bisher.length) return (satz: beste.$1, als: b);
      beste = null;
    }
    return (satz: tisch.aussagen[wer]!, als: tisch.berufe[wer]);
  }

  // Mitdenken

  bool _notizGilt(Notiz x, Stand s) => switch (x.hilfe) {
    Hilfe.gleich => ((s.blind >> x.plaetze[0] ^ s.blind >> x.plaetze[1]) & 1 == 0) == (x.zahl == 1),
    Hilfe.dreier => (s.blind & maske(x.plaetze) != 0) == (x.zahl == 1),
    Hilfe.verwirrt => s.falsch & ~s.blind == maske(x.plaetze),
    Hilfe.luegenzahl => bits(s.falsch & maske(x.plaetze)) == x.zahl,
    Hilfe.tasche => s.blind >> x.plaetze.first & 1 == x.zahl,
    _ => true,
  };

  /// Was nach allem Sicheren noch möglich ist, ohne die Sätze der Leute.
  List<Stand> _sicher() {
    final mit = maske(stand.mitKarte), ohne = maske(stand.ohneKarte);
    return [for (final s in tisch.moeglich) if (s.blind & mit == 0 && s.blind & ohne == ohne && stand.notizen.every((x) => _notizGilt(x, s))) s];
  }

  /// Was nach allem Gehörten und Notierten noch möglich ist.
  List<Stand> nochMoeglich() {
    final p = [for (final z in alleSaetze) if (z.satz.art != Satzart.stumm) (z.satz.wer, z.satz.pruefer(n))];
    return [for (final s in _sicher()) if (p.every((x) => x.$2(s.blind, s.falsch) == (s.falsch >> x.$1 & 1 == 0))) s];
  }

  /// Passt dieser Satz zu dem, was man sich selbst an die Plätze geschrieben hat? Null heißt: noch offen.
  Map<Zusatz, bool?> passt() {
    int schrift(Zeichen z) => maske([for (final e in stand.zeichen.entries) if (e.value == z) e.key]);
    final mit = schrift(Zeichen.karte), ohne = schrift(Zeichen.ohne), saetze = [for (final z in alleSaetze) if (z.satz.art != Satzart.stumm) z];
    if (mit == 0 && ohne == 0 && stand.mitKarte.isEmpty && stand.ohneKarte.isEmpty) return {for (final z in saetze) z: null};
    final welten = [for (final s in _sicher()) if (s.blind & mit == 0 && s.blind & ohne == ohne) s];
    // Wer an so vielen Plätzen „ohne Karte“ stehen hat, dass es gar nicht sein kann, sieht das an allen Sätzen.
    return {
      for (final z in saetze)
        z: () {
          final p = z.satz.pruefer(n);
          var ja = false, nein = false;
          for (final s in welten) {
            p(s.blind, s.falsch) == (s.falsch >> z.satz.wer & 1 == 0) ? ja = true : nein = true;
            if (ja && nein) return null;
          }
          return ja;
        }(),
    };
  }

  /// Sucht die kleinste Gruppe von Sätzen, aus der sich etwas Neues ergibt.
  Rat? suche() {
    final welten = _sicher(), saetze = [for (final z in alleSaetze) if (z.satz.art != Satzart.stumm) z];
    final bekannt = maske(stand.mitKarte) | maske(stand.ohneKarte), alle = (1 << n) - 1;
    final proben = [
      for (final z in saetze)
        () {
          final p = z.satz.pruefer(n), liste = Uint8List(welten.length);
          for (var i = 0; i < welten.length; i++) {
            final s = welten[i];
            if (p(s.blind, s.falsch) == (s.falsch >> z.satz.wer & 1 == 0)) liste[i] = 1;
          }
          return liste;
        }(),
    ];
    Rat? probiere(List<int> wahl) {
      var und = alle, oder = 0, einer = false;
      for (var i = 0; i < welten.length; i++) {
        var ok = true;
        for (final k in wahl) {
          if (proben[k][i] == 0) {
            ok = false;
            break;
          }
        }
        if (!ok) continue;
        einer = true;
        und &= welten[i].blind;
        oder |= welten[i].blind;
        if (und & ~bekannt == 0 && (~oder & alle) & ~bekannt == 0) return null;
      }
      if (!einer) return null;
      final aus = {for (final k in wahl) saetze[k].satz.wer}.toList()..sort();
      final blind = und & ~bekannt & alle, mit = ~oder & ~bekannt & alle;
      if (blind != 0) return (aus: aus, platz: _erster(blind), blind: true);
      return mit != 0 ? (aus: aus, platz: _erster(mit), blind: false) : null;
    }

    final m = saetze.length;
    for (var a = 0; a < m; a++) {
      if (probiere([a]) case final r?) return r;
    }
    for (var a = 0; a < m; a++) {
      for (var b = a + 1; b < m; b++) {
        if (probiere([a, b]) case final r?) return r;
      }
    }
    for (var a = 0; a < m; a++) {
      for (var b = a + 1; b < m; b++) {
        for (var c = b + 1; c < m; c++) {
          if (probiere([a, b, c]) case final r?) return r;
        }
      }
    }
    return m > 3 ? probiere([for (var i = 0; i < m; i++) i]) : null;
  }

  static int _erster(int m) {
    for (var i = 0; ; i++) {
      if (m >> i & 1 == 1) return i;
    }
  }

  /// Fragt die Kapitänin. Ohne genug Sätze weiß auch sie nichts, dann bleibt [rat] leer.
  bool frageKapitaenin() {
    final r = suche();
    rat = r;
    if (r != null) stand.tipps++;
    _neu();
    return r != null;
  }

  void vergissRat() {
    rat = null;
    notifyListeners();
  }
}
