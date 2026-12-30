import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Feld auf dem Boden, genau ein Schritt groß.
typedef Feld = (int x, int y);

/// Was gerade geschah.
enum Laufklang { start, schritt, zurueck, ziel, erstziel, imweg, passt, richtig, falsch, fertig }

/// Eine Tür mit Fußmatte. Auf der Matte hört man nichts.
class Lauftuer {
  const Lauftuer(this.nr, this.name, this.feld);

  final int nr;
  final String name;
  final Feld feld;
}

/// Mit einem Schuh in der Hand einen Weg nachgehen: von einer Tür zum Ziel und durch eine Tür wieder hinaus. Jeder Boden klingt anders,
/// und am Ende muss es so klingen, wie es jemand gehört hat. Wo es darauf ankommt, zählt das erst, wenn man auch ausprobiert hat, dass es von
/// den anderen Türen (`auch`) nicht genauso klingt.
///
/// Böden: `p` Parkett, `t` Teppich, `s` Fliesen, `d` lose Diele, `w` Pfütze, `g` Gitter, `k` Steinstufe, die kippt, `u` Steinstufe unter Wasser, `.` Linoleum (stumm). Ziffern sind Türen, Großbuchstaben
/// stehen im Weg. Gehört wird ein Zeichen je Schritt, `|` ist die Pause am Ziel, `.` darin ein Schritt, den man nicht hört.
class LaufwegSpiel extends ChangeNotifier {
  LaufwegSpiel(this.szene)
    : boden = [for (final z in szene['boden']! as List) z as String],
      ziel = switch (szene['ziel']) {
        [final num x, final num y] => (x.toInt(), y.toInt()),
        _ => (0, 0),
      },
      gehoert = szene.text('gehoert'),
      auch = {for (final n in (szene['auch'] as List?) ?? const []) (n as num).toInt()} {
    final namen = [for (final t in szene.liste('tueren')) t.text('name')];
    for (final (y, z) in boden.indexed) {
      for (var x = 0; x < z.length; x++) {
        final n = int.tryParse(z[x]);
        if (n != null) tueren.add(Lauftuer(n, n <= namen.length ? namen[n - 1] : '$n', (x, y)));
      }
    }
    tueren.sort((a, b) => a.nr - b.nr);
  }

  final Map<String, Object?> szene;
  final List<String> boden;
  final Feld ziel;
  final String gehoert;
  final Set<int> auch;
  final tueren = <Lauftuer>[];

  static const boeden = 'ptsdwgku.';

  /// Ein altes Haus mit Schnallenschuh und Ohr statt Halbschuh und Telefonhörer.
  late final bool palazzo = szene.text('stil') == 'palazzo';

  int get breit => boden.first.length;
  int get hoch => boden.length;
  String art(Feld f) => boden[f.$2][f.$1];
  Lauftuer? tuer(Feld f) => tueren.where((t) => t.feld == f).firstOrNull;
  bool imHaus(Feld f) => f.$1 >= 0 && f.$2 >= 0 && f.$1 < breit && f.$2 < hoch;
  bool frei(Feld f) => imHaus(f) && (boeden.contains(art(f)) || tuer(f) != null);

  /// Was man auf einem Feld hört.
  String klangAuf(Feld f) => tuer(f) != null ? '.' : art(f);

  /// Der Weg bis zum Ziel, angefangen an der Tür, und der vom Ziel zur nächsten Tür.
  final hin = <Feld>[], heim = <Feld>[];
  int fehler = 0, tipps = 0, hilfe = 0;
  bool geschafft = false, fertig = false;

  /// Von wo aus schon ganze Wege gegangen sind, und der Weg, der gepasst hat.
  final probiert = <int>{};
  (Lauftuer, Lauftuer)? passt;

  /// Welche Tür man noch ausschließen muss, obwohl es schon passt.
  Lauftuer? get offen => passt == null ? null : tueren.where((t) => auch.contains(t.nr) && !probiert.contains(t.nr)).firstOrNull;

  /// Der Weg ist zu Ende gegangen und passte nicht. Er bleibt liegen, bis man neu anfängt.
  bool verklungen = false;
  double seit = 9, _bis = 0;

  /// Wer nicht mehr mag, schaut dem Schuh zu.
  List<Feld> _vor = const [];
  double _takt = 0;
  bool get geht => _vor.isNotEmpty;

  bool get unterwegs => hin.isNotEmpty && !verklungen && !geschafft;
  bool get amZiel => heim.isNotEmpty;
  Feld? get hier => heim.isNotEmpty ? heim.last : hin.lastOrNull;

  /// So klingt der Weg bisher.
  String get klang => '${hin.skip(1).map(klangAuf).join()}${heim.isEmpty ? '' : '|${heim.map(klangAuf).join()}'}';

  /// Was man davon wirklich hört: Stille am Anfang und am Ende fällt weg.
  static String hoerbar(String k) {
    var a = 0, b = k.length;
    while (a < b && k[a] == '.') {
      a++;
    }
    while (b > a && k[b - 1] == '.') {
      b--;
    }
    return k.substring(a, b);
  }

  static int schritte(String k) => k.split('').where((x) => x != '.' && x != '|').length;

  Laufklang beginne(Lauftuer t) {
    hin
      ..clear()
      ..add(t.feld);
    heim.clear();
    verklungen = false;
    seit = 0;
    notifyListeners();
    return Laufklang.start;
  }

  /// Einen Schritt auf ein Nachbarfeld. Wer gleich wieder zurückgeht, nimmt den Schritt zurück.
  Laufklang? geh(Feld f) {
    final von = hier;
    if (geschafft || von == null || verklungen || (f.$1 - von.$1).abs() + (f.$2 - von.$2).abs() != 1) return null;
    final weg = amZiel ? heim : hin;
    if (weg.length > 1 && f == weg[weg.length - 2]) {
      weg.removeLast();
      seit = 0;
      notifyListeners();
      return Laufklang.zurueck;
    }
    if (!frei(f)) return imHaus(f) ? Laufklang.imweg : null;
    final t = tuer(f);
    if (t != null && !amZiel) return Laufklang.erstziel;
    if (weg.length > 25) return null;
    weg.add(f);
    seit = 0;
    if (!amZiel && f == ziel) {
      heim.add(f);
      notifyListeners();
      return Laufklang.ziel;
    }
    if (t == null) {
      notifyListeners();
      return Laufklang.schritt;
    }
    final an = tuer(hin.first)!, gut = hoerbar(klang) == gehoert, noetig = !gut && auch.contains(an.nr) && !probiert.contains(an.nr);
    probiert.add(an.nr);
    if (gut) passt = (an, t);
    if (passt != null && offen == null) {
      geschafft = true;
      _bis = 1.7;
    } else {
      verklungen = true;
      // Wer eine Tür ausschließt, macht keinen Fehler.
      if (!gut && !noetig) fehler++;
    }
    hilfe = 0;
    notifyListeners();
    return geschafft ? Laufklang.richtig : (gut ? Laufklang.passt : Laufklang.falsch);
  }

  /// Das nächste Feld auf dem geraden Weg zu [f], wenn der Finger schneller war.
  Feld? naechstes(Feld f) {
    final h = hier;
    if (h == null || h == f) return null;
    final dx = f.$1 - h.$1, dy = f.$2 - h.$2, quer = (h.$1 + dx.sign, h.$2), laengs = (h.$1, h.$2 + dy.sign);
    final erst = dx.abs() >= dy.abs() ? [if (dx != 0) quer, if (dy != 0) laengs] : [if (dy != 0) laengs, if (dx != 0) quer];
    return erst.where(frei).firstOrNull ?? erst.first;
  }

  /// Ob es von Tür [von] über das Ziel zu Tür [nach] so klingen kann, und wie. Auch mit Umwegen.
  (List<Feld>, List<Feld>)? suche(Lauftuer von, Lauftuer nach) {
    final teile = gehoert.split('|');
    if (teile.length != 2) return null;
    final a = _suche(von.feld, ziel, teile[0], vorn: true), b = a == null ? null : _suche(ziel, nach.feld, teile[1].isEmpty ? '' : teile[1].substring(1), vorn: false);
    return a == null || b == null || (teile[1].isEmpty ? klangAuf(ziel) != '.' : teile[1][0] != klangAuf(ziel)) ? null : (a, b);
  }

  /// Der kürzeste Weg, der wie [k] klingt. Stille darf vorn ([vorn]) oder sonst hinten dazukommen, das hört keiner.
  List<Feld>? _suche(Feld von, Feld nach, String k, {required bool vorn}) {
    final kommt = <(Feld, int), (Feld, int)?>{(von, 0): null}, reihe = Queue.of([(von, 0)]);
    while (reihe.isNotEmpty) {
      final z = reihe.removeFirst();
      final (f, i) = z;
      if (f == nach && i == k.length && f != von) {
        final w = <Feld>[];
        for ((Feld, int)? x = z; x != null; x = kommt[x]) {
          w.insert(0, x.$1);
        }
        return w;
      }
      for (final n in _neben(f)) {
        // Türen und das Ziel gibt es nur am Anfang und am Ende.
        if (!frei(n) || n != nach && (tuer(n) != null || vorn && n == ziel)) continue;
        final t = klangAuf(n), still = t == '.' && (vorn ? i == 0 : i == k.length);
        final j = still ? i : (i < k.length && k[i] == t ? i + 1 : -1);
        if (j >= 0 && !kommt.containsKey((n, j))) {
          kommt[(n, j)] = z;
          reihe.add((n, j));
        }
      }
    }
    return null;
  }

  /// Ein kürzester Weg, ganz gleich, wie er klingt. [misch] ändert, welcher von mehreren es wird.
  List<Feld> kurz(Feld von, Feld nach, {void Function(List<Feld> l)? misch}) {
    final kommt = <Feld, Feld?>{von: null}, reihe = Queue.of([von]);
    while (reihe.isNotEmpty && !kommt.containsKey(nach)) {
      final f = reihe.removeFirst();
      final neben = _neben(f);
      misch?.call(neben);
      for (final n in neben) {
        if (!frei(n) || kommt.containsKey(n) || n != nach && tuer(n) != null) continue;
        kommt[n] = f;
        reihe.add(n);
      }
    }
    final w = <Feld>[];
    for (Feld? x = kommt.containsKey(nach) ? nach : null; x != null; x = kommt[x]) {
      w.insert(0, x);
    }
    return w;
  }

  static List<Feld> _neben(Feld f) => [(f.$1 + 1, f.$2), (f.$1 - 1, f.$2), (f.$1, f.$2 + 1), (f.$1, f.$2 - 1)];

  late final (Lauftuer, Lauftuer, List<Feld>, List<Feld>)? loesung = () {
    for (final a in tueren) {
      for (final b in tueren) {
        if (suche(a, b) case (final x, final y)?) return (a, b, x, y);
      }
    }
    return null;
  }();

  /// Erst leuchtet die eine Tür, dann die andere, dann geht der Schuh von selbst.
  void tipp() {
    if (geschafft || geht) return;
    tipps++;
    hilfe++;
    if (offen case final a? when hilfe > 1) {
      _zeige(a, kurz(a.feld, ziel), kurz(ziel, a.feld));
    } else if (hilfe > 2 && loesung != null) {
      final (a, _, x, y) = loesung!;
      _zeige(a, x, y);
    }
    notifyListeners();
  }

  void _zeige(Lauftuer a, List<Feld> x, List<Feld> y) {
    beginne(a);
    _vor = [...x.skip(1), ...y.skip(1)];
    _takt = 0.5;
  }

  /// Welche Türen gerade leuchten: die, an der es losgeht, und ab dem zweiten Tipp auch die, an der es endet.
  Set<Lauftuer> get winkt => hilfe == 0 || geht || geschafft
      ? const {}
      : offen != null
      ? {offen!}
      : {if (loesung case final l?) ...{l.$1, if (hilfe > 1) l.$2}};

  /// [melde] sagt, was der Schuh von selbst getan hat.
  bool schritt(double dt, void Function(Laufklang was) melde) {
    seit += dt;
    if (geht && (_takt -= dt) <= 0) {
      final f = _vor.first;
      _vor = _vor.sublist(1);
      final was = geh(f);
      _takt = was == Laufklang.ziel ? 0.9 : 0.36;
      if (was != null) melde(was);
    }
    if (geschafft && !fertig && (_bis -= dt) <= 0) {
      fertig = true;
      notifyListeners();
      melde(Laufklang.fertig);
    }
    return true;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));
}
