import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Steckding { steckt, gezogen, hell, zuviel, knall, wieder, fertig }

/// Etwas mit einem Stecker.
class Geraet {
  Geraet(Map<String, Object?> d) : id = d.text('id'), text = d.text('text'), watt = (d['watt'] as num? ?? 0).toInt(), fest = d['fest'] == true;

  /// Die Kennung nennt auch das Bild: `teekocher`, `kaffee`, `handy`, `verstaerker`, `kette`.
  final String id;

  /// Was man merkt, wenn es zum ersten Mal läuft.
  final String text;
  final int watt;

  /// Läuft schon und bleibt stecken.
  final bool fest;
}

/// Eine Steckdosenleiste, an der etwas zu viel hing. Man steckt die Stecker selbst hinein, bis es dunkel wird wie an jenem Abend.
/// Gesucht sind genau die zwei, die es zusammen waren: Wer alle hineinsteckt, macht es auch dunkel, weiß danach aber nicht mehr.
class SteckdosenSpiel extends ChangeNotifier {
  SteckdosenSpiel(this.szene) {
    geraete = [for (final d in szene.liste('geraete')) Geraet(d)];
    dosen = List<int?>.filled(4, null);
    for (var i = 0, d = 0; i < geraete.length; i++) {
      if (geraete[i].fest) dosen[d++] = i;
    }
    _gelaufen = {for (final (i, g) in geraete.indexed) if (g.fest) i};
  }

  final Map<String, Object?> szene;
  late final List<Geraet> geraete;

  /// Welches Gerät in welcher Dose steckt.
  late final List<int?> dosen;
  late final Set<int> _gelaufen;
  late final int grenze = (szene['grenze'] as num? ?? 3500).toInt();

  int fehler = 0, tipps = 0;

  /// Der Stecker, auf den der Tipp zeigt.
  int? glimmt;

  /// Seit wann es dunkel ist, in Sekunden. Null heißt: Es ist hell.
  double? dunkel;

  /// Wie warm die Leiste ist, null bis eins. Bei eins ist Schluss.
  double hitze = 0;
  double _ruhig = 0;
  final _gesagt = <String>{};
  bool geschafft = false;

  bool steckt(int i) => dosen.contains(i);
  bool laeuft(int i) => dunkel == null && steckt(i);
  Set<int> get dazu => {for (final i in dosen) if (i != null && !geraete[i].fest) i};
  int get last => dosen.nonNulls.fold(0, (a, i) => a + geraete[i].watt);

  /// Die zwei, die es zusammen waren. `bauen.py` prüft, dass es nur eine Antwort gibt.
  late final Set<int> loesung = () {
    final fest = geraete.where((g) => g.fest).fold(0, (a, g) => a + g.watt);
    for (var i = 0; i < geraete.length; i++) {
      for (var j = i + 1; j < geraete.length; j++) {
        if (!geraete[i].fest && !geraete[j].fest && fest + geraete[i].watt + geraete[j].watt > grenze) return {i, j};
      }
    }
    return const <int>{};
  }();

  /// Steckt Gerät [i] in Dose [d]. Ohne [d] in die erste freie.
  Steckding? stecke(int i, [int? d]) {
    final hin = d ?? dosen.indexOf(null);
    if (dunkel != null || geschafft || steckt(i) || hin < 0 || dosen[hin] != null) return null;
    dosen[hin] = i;
    _ruhig = 0;
    if (glimmt == i) glimmt = null;
    notifyListeners();
    return Steckding.steckt;
  }

  /// Ob gerade zum ersten Mal etwas läuft. Fragt man einmal, ist es gesagt.
  bool erstmals(int i) => _gelaufen.add(i);

  Steckding? ziehe(int i) {
    if (dunkel != null || geschafft || !steckt(i) || geraete[i].fest) return null;
    dosen[dosen.indexOf(i)] = null;
    _ruhig = 0;
    if (glimmt == i) glimmt = null;
    notifyListeners();
    return Steckding.gezogen;
  }

  static const wartet = 2.8, stille = 3.4;
  bool get fertig => geschafft && (dunkel ?? 0) > stille;

  Steckding? schritt(double dt) {
    if (dunkel case final d?) {
      final war = fertig;
      dunkel = d + dt;
      hitze = math.max(0, hitze - dt * 0.25);
      notifyListeners();
      if (geschafft) return fertig && !war ? Steckding.fertig : null;
      if (d + dt < wartet) return null;
      // Eine neue Sicherung. Wer sie hineindreht, zieht vorher alles heraus.
      dunkel = null;
      hitze = 0;
      for (var k = 0; k < dosen.length; k++) {
        if (dosen[k] case final i? when !geraete[i].fest) dosen[k] = null;
      }
      return Steckding.wieder;
    }
    final ziel = last / grenze, zuviel = last > grenze;
    hitze = zuviel ? hitze + dt * 0.8 : hitze + (math.min(0.72, ziel * 0.72) - hitze) * (1 - math.exp(-dt * 1.6));
    notifyListeners();
    if (hitze >= 1) {
      hitze = 1;
      dunkel = 0;
      glimmt = null;
      geschafft = setEquals(dazu, loesung);
      if (!geschafft) fehler++;
      return geschafft ? Steckding.knall : Steckding.zuviel;
    }
    if (zuviel || dazu.length < 2) return null;
    _ruhig += dt;
    final paar = (dazu.toList()..sort()).join(',');
    if (_ruhig < 1.8 || !_gesagt.add(paar)) return null;
    return Steckding.hell;
  }

  /// Erst leuchtet ein Stecker, dann geht er von selbst dahin, wo er hingehört.
  Steckding? tipp() {
    if (geschafft || dunkel != null) return null;
    tipps++;
    final vor = glimmt;
    if (vor != null) return steckt(vor) ? ziehe(vor) : stecke(vor);
    glimmt = [for (final i in dazu) i].where((i) => !loesung.contains(i)).firstOrNull ?? loesung.where((i) => !steckt(i)).firstOrNull;
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: fehler + tipps == 0 ? 3 : (fehler + tipps <= 3 ? 2 : 1));
}
