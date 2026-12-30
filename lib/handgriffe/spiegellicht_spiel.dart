import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Spiegel auf einem Drehfuß. [lage] zählt in Achteldrehungen: liegend, `/`, stehend, `\`.
class Stehspiegel {
  Stehspiegel(this.x, this.y, this.lage, {this.fest = false});

  final int x, y;
  int lage;

  /// Festgeschraubt: Er leuchtet mit, lässt sich aber nicht drehen.
  final bool fest;

  /// Wohin das Licht nach diesem Spiegel geht. Wer ihn genau an der Kante trifft, kommt daran vorbei.
  static (int, int) weiter((int, int) r, int lage) => switch (lage) {
    0 => (r.$1, -r.$2),
    1 => (-r.$2, -r.$1),
    2 => (-r.$1, r.$2),
    _ => (r.$2, r.$1),
  };
}

/// Ein Wandspiegel. Fällt Licht hinein, sieht man, wer davorsteht.
class Wandspiegel {
  Wandspiegel(Map<String, Object?> d, this.x, this.y)
    : id = d.text('id'),
      wer = d.text('wer'),
      was = d.text('was'),
      name = d.text('name'),
      text = d.text('text'),
      sagt = d.text('sagt'),
      haut = d.text('haut', 'e8c4a0'),
      haar = d.text('haar', '5a3a22'),
      ziel = d.ja('ziel');

  final int x, y;
  final String id, wer, was, name, text, haut, haar;

  /// Wer den [text] spricht. Leer: Es wird erzählt.
  final String sagt;
  final bool ziel;
}

/// Ein Stück Licht von Mitte zu Mitte, in Kacheln.
typedef Strahl = ({double x1, double y1, double x2, double y2});

enum Lichtding { dreht, sitzt, trifft, gefunden, geschafft }

/// Eine einzige Kerze und ein Saal voller Spiegel: Man dreht sie, bis das Licht in den richtigen Wandspiegel fällt.
///
/// `karte`: eine Zeile je Reihe. `>` `<` `^` `v` ist die Kerze und wohin sie leuchtet, `0` bis `3` ein Spiegel in seiner ersten Lage,
/// `a` bis `d` dasselbe festgeschraubt, `#` Wand oder Säule, `.` freier Boden, Großbuchstaben die Wandspiegel aus `spiegel`.
class SpiegellichtSpiel extends ChangeNotifier {
  SpiegellichtSpiel(this.szene) : karte = [for (final z in (szene['karte'] as List?) ?? const []) '$z'] {
    final waende = {for (final d in szene.liste('spiegel')) d.text('id'): d};
    for (final (y, z) in karte.indexed) {
      for (var x = 0; x < z.length; x++) {
        final c = z[x], k = '>v<^'.indexOf(c), n = '0123'.indexOf(c), f = 'abcd'.indexOf(c);
        if (k >= 0) {
          kerze = (x, y);
          richtung = const [(1, 0), (0, 1), (-1, 0), (0, -1)][k];
        } else if (n >= 0 || f >= 0) {
          spiegel.add(Stehspiegel(x, y, n >= 0 ? n : f, fest: f >= 0));
        } else if (waende[c] case final d?) {
          wand.add(Wandspiegel(d, x, y));
        }
      }
    }
    _start = [for (final s in spiegel) s.lage];
    _leuchte();
    laenge = 0;
  }

  final Map<String, Object?> szene;
  final List<String> karte;
  (int, int) kerze = (0, 0), richtung = (1, 0);
  final spiegel = <Stehspiegel>[];
  final wand = <Wandspiegel>[];
  late final List<int> _start;

  int get breit => karte.fold(0, (a, z) => math.max(a, z.length));
  int get tief => karte.length;

  /// Wo das Licht gerade langläuft, und bis wohin es schon gekommen ist (in Kacheln).
  List<Strahl> weg = const [];
  double laenge = 0;
  double get ganz => weg.fold(0, (a, s) => a + _lang(s));
  static double _lang(Strahl s) => (s.x2 - s.x1).abs() + (s.y2 - s.y1).abs();

  /// Der Wandspiegel, in den es fällt.
  Wandspiegel? trifft;

  /// Die Stehspiegel auf dem Weg, in dieser Reihenfolge.
  List<int> beruehrt = const [];
  final gesehen = <String>{};
  bool fertig = false;
  int drehungen = 0, tipps = 0;

  /// Dieser Spiegel leuchtet nach einem Tipp.
  int? glimmt;

  /// So lange liegt das Licht schon auf [trifft].
  double _ruht = 0;
  bool _gemeldet = false;
  final _faellig = <Lichtding>[];

  /// So schnell läuft das Licht, damit man ihm nachsehen kann (Kacheln in der Sekunde).
  static const tempo = 34.0;

  String _zelle(int x, int y) => y < 0 || y >= karte.length || x < 0 || x >= karte[y].length ? '#' : karte[y][x];
  int spiegelAn(int x, int y) => spiegel.indexWhere((s) => s.x == x && s.y == y);

  void _leuchte() {
    final alt = weg;
    final neu = <Strahl>[], beruehrte = <int>[];
    var (x, y) = kerze;
    var r = richtung;
    var (ax, ay) = (x + r.$1 * 0.3, y + r.$2 * 0.3);
    trifft = null;
    for (var n = 0; n < 400; n++) {
      (x, y) = (x + r.$1, y + r.$2);
      final i = spiegelAn(x, y);
      if (i >= 0) {
        if (!beruehrte.contains(i)) beruehrte.add(i);
        final w = Stehspiegel.weiter(r, spiegel[i].lage);
        if (w != r) {
          neu.add((x1: ax, y1: ay, x2: x.toDouble(), y2: y.toDouble()));
          (ax, ay) = (x.toDouble(), y.toDouble());
          r = w;
        }
        continue;
      }
      final w = wand.where((w) => w.x == x && w.y == y).firstOrNull;
      if (w != null) {
        trifft = w;
        neu.add((x1: ax, y1: ay, x2: x - r.$1 * 0.12, y2: y - r.$2 * 0.12));
        break;
      }
      if ((x, y) == kerze || _zelle(x, y) == '#') {
        neu.add((x1: ax, y1: ay, x2: x - r.$1 * 0.5, y2: y - r.$2 * 0.5));
        break;
      }
    }
    weg = neu;
    beruehrt = beruehrte;
    // Was vor dem gedrehten Spiegel liegt, bleibt hell. Dahinter läuft das Licht neu los.
    var gleich = 0.0;
    for (var i = 0; i < math.min(alt.length, neu.length); i++) {
      if (alt[i] == neu[i]) {
        gleich += _lang(neu[i]);
        continue;
      }
      if (alt[i].x1 == neu[i].x1 && alt[i].y1 == neu[i].y1 && _gleicheRichtung(alt[i], neu[i])) gleich += math.min(_lang(alt[i]), _lang(neu[i]));
      break;
    }
    laenge = math.min(laenge, gleich);
    _ruht = 0;
    _gemeldet = false;
  }

  static bool _gleicheRichtung(Strahl a, Strahl b) => (a.x2 - a.x1).sign == (b.x2 - b.x1).sign && (a.y2 - a.y1).sign == (b.y2 - b.y1).sign;

  void drehe(int i, [int um = 1]) => stelle(i, spiegel[i].lage + um);

  bool stelle(int i, int lage) {
    if (fertig) return false;
    final s = spiegel[i];
    if (s.fest) {
      _faellig.add(Lichtding.sitzt);
      return false;
    }
    if (lage % 4 == s.lage) return false;
    s.lage = lage % 4;
    drehungen++;
    if (glimmt == i) glimmt = null;
    _faellig.add(Lichtding.dreht);
    _leuchte();
    notifyListeners();
    return true;
  }

  /// Der kürzeste Weg vom jetzigen Stand zum Wandspiegel [ziel]: welcher Stehspiegel wie stehen muss. Null, wenn keiner hinführt.
  Map<int, int>? loese(String ziel) {
    Map<int, int>? best;
    var teuer = 1 << 20;
    final gesetzt = <int, int>{};
    void lauf(int x, int y, (int, int) r, int kosten, int schritte) {
      if (kosten >= teuer || schritte > 90) return;
      (x, y) = (x + r.$1, y + r.$2);
      final i = spiegelAn(x, y);
      if (i >= 0) {
        final s = spiegel[i], fest = s.fest ? s.lage : gesetzt[i];
        if (fest != null) {
          lauf(x, y, Stehspiegel.weiter(r, fest), kosten, schritte + 1);
          return;
        }
        for (var um = 0; um < 4; um++) {
          final l = (s.lage + um) % 4, w = Stehspiegel.weiter(r, l);
          // Geradewegs zurück führt nie weiter.
          if (w == (-r.$1, -r.$2)) continue;
          gesetzt[i] = l;
          lauf(x, y, w, kosten + um, schritte + 1);
          gesetzt.remove(i);
        }
        return;
      }
      final w = wand.where((w) => w.x == x && w.y == y).firstOrNull;
      if (w != null) {
        if (w.id == ziel) (best, teuer) = ({...gesetzt}, kosten);
        return;
      }
      if ((x, y) == kerze || _zelle(x, y) == '#') return;
      lauf(x, y, r, kosten, schritte + 1);
    }

    lauf(kerze.$1, kerze.$2, richtung, 0, 0);
    return best;
  }

  /// Wie oft man für [loesung] mindestens drehen muss.
  int kosten(Map<int, int> loesung) => loesung.entries.fold(0, (a, e) => a + (e.value - spiegel[e.key].lage) % 4);

  Wandspiegel get ziel => wand.firstWhere((w) => w.ziel, orElse: () => wand.last);

  /// Der erste Tipp lässt einen Spiegel leuchten, der noch falsch steht, der nächste dreht ihn richtig.
  void tipp() {
    if (fertig) return;
    tipps++;
    final l = loese(ziel.id);
    if (l == null) return;
    if (glimmt case final g? when l[g] != null && l[g] != spiegel[g].lage) {
      stelle(g, l[g]!);
      return;
    }
    glimmt = l.entries.where((e) => spiegel[e.key].lage != e.value).firstOrNull?.key;
    notifyListeners();
  }

  void vonVorn() {
    for (final (i, s) in spiegel.indexed) {
      s.lage = _start[i];
    }
    _leuchte();
    notifyListeners();
  }

  List<Lichtding> schritt(double dt) {
    final voll = ganz;
    if (laenge < voll) {
      laenge = math.min(voll, laenge + dt * tempo);
    } else if (trifft case final w? when !fertig) {
      _ruht += dt;
      // Nur was liegen bleibt, zählt: Im Vorbeidrehen huscht das Licht über vieles.
      if (!_gemeldet && _ruht > 0.3) {
        _gemeldet = true;
        final neu = gesehen.add(w.id);
        _faellig.add(neu ? Lichtding.gefunden : Lichtding.trifft);
        if (w.ziel) {
          fertig = true;
          glimmt = null;
          _faellig.add(Lichtding.geschafft);
        }
      }
    }
    notifyListeners();
    if (_faellig.isEmpty) return const [];
    final aus = [..._faellig];
    _faellig.clear();
    return aus;
  }

  /// Das Licht läuft noch oder liegt noch nicht lange genug.
  bool get bewegt => laenge < ganz || trifft != null && !_gemeldet;

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: tipps == 0 ? 3 : (tipps < 4 ? 2 : 1));

  /// Ein neuer Saal fürs Rätselkabinett: [b] mal [t] Kacheln mit Rand, [knicke] Spiegel auf dem Weg, [mehr] daneben, [waende] Wandspiegel.
  /// [saeulen] stehen im Weg, [fest] Spiegel sind festgeschraubt. Der letzte Buchstabe ist das Ziel. In der untersten Wand hängt nie etwas: Dort steht auf breiten Schirmen die Meldung.
  static List<String> baue(int Function(int) zufall, {required int b, required int t, required int knicke, required int mehr, required int waende, int saeulen = 2, int fest = 0}) {
    for (var versuch = 0; versuch < 4000; versuch++) {
      final k = [for (var y = 0; y < t; y++) [for (var x = 0; x < b; x++) x == 0 || y == 0 || x == b - 1 || y == t - 1 ? '#' : '.']];
      final wegZellen = <(int, int)>{};
      var (x, y) = (0, 1 + zufall(t - 2));
      k[y][x] = '>';
      var r = (1, 0);
      var geht = true;
      for (var i = 0; i < knicke && geht; i++) {
        var frei = 0;
        while (_drin(x + r.$1 * (frei + 1), y + r.$2 * (frei + 1), b, t) && k[y + r.$2 * (frei + 1)][x + r.$1 * (frei + 1)] == '.') {
          frei++;
        }
        // Mindestens zwei Kacheln weit, sonst sieht man das Licht dazwischen nicht.
        if (frei < 2) {
          geht = false;
          break;
        }
        final weit = 2 + zufall(frei - 1);
        for (var n = 1; n < weit; n++) {
          wegZellen.add((x + r.$1 * n, y + r.$2 * n));
        }
        (x, y) = (x + r.$1 * weit, y + r.$2 * weit);
        if (wegZellen.contains((x, y))) geht = false;
        k[y][x] = '1';
        final links = zufall(2) == 0;
        r = links ? (r.$2, r.$1) : (-r.$2, -r.$1);
        if (!_drin(x + r.$1, y + r.$2, b, t) || k[y + r.$2][x + r.$1] != '.') geht = false;
      }
      if (!geht) continue;
      while (_drin(x + r.$1, y + r.$2, b, t)) {
        (x, y) = (x + r.$1, y + r.$2);
        if (k[y][x] != '.') geht = false;
        wegZellen.add((x, y));
      }
      if (!geht) continue;
      (x, y) = (x + r.$1, y + r.$2);
      if (k[y][x] != '#' || y == t - 1) continue;
      final letzter = String.fromCharCode(65 + waende - 1);
      k[y][x] = letzter;
      final frei = [for (var j = 1; j < t - 1; j++) for (var i = 1; i < b - 1; i++) if (k[j][i] == '.' && !wegZellen.contains((i, j))) (i, j)];
      for (var i = 0; i < mehr + saeulen && frei.isNotEmpty; i++) {
        final (fx, fy) = frei.removeAt(zufall(frei.length));
        k[fy][fx] = i < mehr ? '1' : '#';
      }
      for (final z in k) {
        for (var i = 0; i < z.length; i++) {
          if (z[i] == '1') z[i] = '${zufall(4)}';
        }
      }
      List<String> zeilen() => [for (final z in k) z.join()];
      SpiegellichtSpiel probe(List<String> karte) => SpiegellichtSpiel({
        'karte': karte,
        'spiegel': [for (var i = 0; i < 26; i++) {'id': String.fromCharCode(65 + i)}],
      });
      // Die übrigen Wandspiegel hängen dort, wo das Licht hinkommen kann.
      final rand = [for (var j = 0; j < t - 1; j++) for (var i = 0; i < b; i++) if (k[j][i] == '#' && (i == 0 || j == 0 || i == b - 1 || j == t - 1) && !((i == 0 || i == b - 1) && (j == 0 || j == t - 1))) (i, j)];
      var n = 0;
      while (n < waende - 1 && rand.isNotEmpty) {
        final (i, j) = rand.removeAt(zufall(rand.length));
        final c = String.fromCharCode(65 + n);
        k[j][i] = c;
        if (probe(zeilen()).loese(c) == null) {
          k[j][i] = '#';
        } else {
          n++;
          rand.removeWhere((q) => (q.$1 - i).abs() + (q.$2 - j).abs() < 2);
        }
      }
      if (n < waende - 1) continue;
      // Festgeschraubt wird nur, was niemandem den Weg versperrt.
      var schrauben = fest;
      final dreht = [for (var j = 0; j < t; j++) for (var i = 0; i < b; i++) if ('0123'.contains(k[j][i])) (i, j)];
      while (schrauben > 0 && dreht.isNotEmpty) {
        final (i, j) = dreht.removeAt(zufall(dreht.length));
        final alt = k[j][i];
        k[j][i] = 'bd'[zufall(2)];
        final s = probe(zeilen());
        [for (final w in s.wand) s.loese(w.id)].contains(null) ? k[j][i] = alt : schrauben--;
      }
      if (schrauben > 0) continue;
      final s = probe(zeilen()), l = s.loese(letzter);
      if (l == null || l.length < math.max(2, knicke - 1) || s.kosten(l) < knicke || s.trifft != null) continue;
      return zeilen();
    }
    throw StateError('Kein Saal gefunden: $b x $t, $knicke Knicke');
  }

  static bool _drin(int x, int y, int b, int t) => x > 0 && y > 0 && x < b - 1 && y < t - 1;
}
