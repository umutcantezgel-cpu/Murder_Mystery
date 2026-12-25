import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein Zettel mit Magnet und der Platz auf der Tafel, an den er gehört.
class Tafelzettel {
  Tafelzettel(Map<String, Object?> d) : id = d.text('id'), um = d.text('um'), text = d.text('text'), bild = d.text('bild'), spur = d.text('spur'), falsch = d.text('falsch'), gut = d.text('gut');

  final String id, um, text, falsch, gut;

  /// Was darauf gemalt ist, und was auf der Tafel zurückblieb, wo er hing. Ohne Spur ist er gar nicht erst heruntergefallen.
  final String bild, spur;
  bool get lag => spur.isNotEmpty;
}

/// Was gerade geschehen ist, damit man es hört.
enum Tafelding { sitzt, rutscht, besetzt, liegt, tanz, stoss, gehalten, vorbei, fertig }

/// Zettel mit Magneten zurück an eine Tafel hängen. Wo jeder hing, verraten die Spuren auf der Tafel. Falsch aufgehängt, rutscht er wieder
/// ab. Und hängen endlich alle, dann tanzt jemand gegen die Wand, und man muss festhalten, was ins Rutschen kommt.
class MagnettafelSpiel extends ChangeNotifier {
  MagnettafelSpiel(this.szene) {
    zettel = [for (final d in szene.liste('zettel')) Tafelzettel(d)];
    final lose = [for (final (i, z) in zettel.indexed) if (z.lag) i];
    boden = [for (final i in mischeFest(lose.length, '${szene.text('id')} tafel')) lose[i]];
    platz = [for (final (i, z) in zettel.indexed) z.lag ? null : i];
    rutsch = List.filled(zettel.length, 0);
    _zufall = math.Random(szene.text('id').codeUnits.fold(5, (a, b) => a! * 31 + b & 0xffff));
  }

  final Map<String, Object?> szene;
  late final List<Tafelzettel> zettel;

  /// In dieser Reihenfolge liegen sie unten.
  late final List<int> boden;

  /// Wo jeder Zettel gerade hängt, oder nichts, wenn er unten liegt.
  late final List<int?> platz;

  /// Wie weit jeder schon abgerutscht ist, eins heißt unten.
  late final List<double> rutsch;
  late final math.Random _zufall;

  /// So lange rutscht ein falscher Zettel, so lange beim Tanzen ein richtiger, so lange wird getanzt, und in diesem Takt.
  static const falschlang = 1.5, tanzlang = 2.1, tanzdauer = 9.0, takt = 0.62, schluss = 1.9;

  bool tanzt = false, getanzt = false, geschafft = false, selbst = false;
  double tanz = 0, seit = 0;
  int schlaege = 0;
  bool _hilfe = false;
  int fehler = 0, tipps = 0, gefallen = 0;

  Iterable<int> get lose => boden.where((i) => platz[i] == null);
  bool haengt(int i) => platz[i] == i;
  int get stand => [for (var i = 0; i < zettel.length; i++) if (haengt(i)) i].length;
  bool get fertig => geschafft && seit > schluss;

  /// Nach dem ersten Tipp leuchten ein Zettel und sein Platz.
  int? get glimmt => _hilfe && !tanzt ? lose.firstOrNull : null;

  /// Wer auf einem Platz hängt.
  int? auf(int p) {
    final i = platz.indexOf(p);
    return i < 0 ? null : i;
  }

  /// Zettel [i] an Platz [p] hängen.
  Tafelding? haenge(int i, int p) {
    if (geschafft || platz[i] != null) return null;
    if (auf(p) != null) return Tafelding.besetzt;
    platz[i] = p;
    rutsch[i] = 0;
    notifyListeners();
    if (p != i) {
      fehler++;
      return Tafelding.rutscht;
    }
    _hilfe = false;
    return _alle() ?? Tafelding.sitzt;
  }

  /// Einen Zettel von der Tafel nehmen. Was richtig hängt, bleibt hängen.
  bool nimm(int i) {
    if (geschafft || tanzt || platz[i] == null) return platz[i] == null && !geschafft;
    if (haengt(i)) return false;
    platz[i] = null;
    rutsch[i] = 0;
    notifyListeners();
    return true;
  }

  Tafelding? _alle() {
    if (tanzt || stand < zettel.length) return null;
    if (!getanzt) {
      tanzt = true;
      tanz = 0;
      schlaege = 0;
      return Tafelding.tanz;
    }
    geschafft = true;
    seit = 0;
    return Tafelding.fertig;
  }

  /// Einen rutschenden Zettel wieder hochschieben. Ohne [i] den, der am weitesten unten ist.
  Tafelding? halte([int? i]) {
    if (!tanzt) return null;
    final n = i ?? [for (var k = 0; k < zettel.length; k++) if (platz[k] != null && rutsch[k] > 0) k].fold<int?>(null, (a, b) => a == null || rutsch[b] > rutsch[a] ? b : a);
    if (n == null || platz[n] == null || rutsch[n] <= 0) return null;
    rutsch[n] = 0;
    notifyListeners();
    return Tafelding.gehalten;
  }

  /// Ein Bild weiter. Zurück kommt, was dabei geschah, und wem.
  (Tafelding, int)? schritt(double dt) {
    seit += dt;
    if (geschafft) {
      if (seit < schluss + 0.5) notifyListeners();
      return null;
    }
    (Tafelding, int)? was;
    for (var i = 0; i < zettel.length; i++) {
      final falsch = platz[i] != null && !haengt(i);
      if (!falsch && rutsch[i] <= 0) continue;
      rutsch[i] = math.min(1, rutsch[i] + dt / (falsch ? falschlang : tanzlang));
      if (rutsch[i] >= 1) {
        platz[i] = null;
        rutsch[i] = 0;
        if (!boden.contains(i)) boden.add(i);
        if (!falsch) gefallen++;
        was = (Tafelding.liegt, i);
      }
      notifyListeners();
    }
    if (!tanzt) return was;
    tanz += dt;
    notifyListeners();
    if (selbst) halte();
    if (tanz >= tanzdauer && rutsch.every((r) => r <= 0)) {
      tanzt = selbst = false;
      getanzt = true;
      final ende = _alle();
      return (ende ?? Tafelding.vorbei, 0);
    }
    if (tanz < tanzdauer - 0.8 && tanz > (schlaege + 1) * takt) {
      schlaege++;
      // Erst bei jedem zweiten Schlag einer, später bei jedem.
      final ruhig = [for (var i = 0; i < zettel.length; i++) if (platz[i] != null && rutsch[i] <= 0) i];
      if (ruhig.isNotEmpty && (schlaege.isEven || schlaege > 6)) rutsch[ruhig[_zufall.nextInt(ruhig.length)]] = 0.001;
      return was ?? (Tafelding.stoss, 0);
    }
    return was;
  }

  /// Erst leuchten Zettel und Platz, beim zweiten Mal hängt er. Beim Tanzen hält ein Tipp alles fest.
  Tafelding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (tanzt) {
      selbst = true;
      return null;
    }
    final i = lose.firstOrNull;
    if (i == null) return null;
    if (!_hilfe) {
      _hilfe = true;
      notifyListeners();
      return null;
    }
    // Hängt da schon ein falscher, muss er erst weg.
    if (auf(i) case final weg?) {
      platz[weg] = null;
      rutsch[weg] = 0;
    }
    return haenge(i, i);
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1) + gefallen ~/ 3;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 0 ? 3 : (l <= 4 ? 2 : 1));
  }
}
