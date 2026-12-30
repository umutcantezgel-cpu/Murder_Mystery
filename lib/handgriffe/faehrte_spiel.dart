import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Faehrtending { gelesen, halt, spur, lupe, andere, leer, zuerst, gereiht, falsch, da, nein, tritt, fertig }

enum Faehrtenphase { lesen, suche, folge, wo, nachspiel }

/// Ein einzelner Abdruck. [dreh] im Uhrzeigersinn, null heißt: die Spitze zeigt nach oben.
class Abdruck {
  const Abdruck(this.ort, this.dreh, {required this.links, this.halt = false});

  final Offset ort;
  final double dreh;
  final bool links;

  /// Hier stand jemand und trat von einem Fuß auf den anderen.
  final bool halt;
}

/// Eine Spur quer über den Hof. Ihre Punkte sind die Stellen, durch die jemand ging; `*8` heißt, dort stand er acht Schritte lang.
class Spur {
  Spur(Map<String, Object?> d)
    : id = d.text('id'),
      art = d.text('art', 'stiefel'),
      wer = d.text('wer'),
      luecke = d.zahl('luecke') > 0,
      gross = d.zahl('gross', 1).toDouble(),
      muss = d.zahl('muss', 1) > 0,
      text = d.text('text'),
      lupe = d.text('lupe'),
      halt = d.text('halt') {
    drucke = _laufe(d.text('punkte'), d.zahl('schritt', tier ? 1.9 : 3.2).toDouble());
    // Hier hat der Wind gefegt.
    if (d.text('verweht').split(',') case [final a, final b]) {
      final n = drucke.length, von = double.parse(a), bis = double.parse(b);
      drucke = [for (final (i, x) in drucke.indexed) if (i / n < von || i / n >= bis) x];
    }
  }

  /// `stiefel`, `schuh`, `absatz` (ein Damenschuh), `filz` (ohne Absatz), `pfote` oder `huf`.
  final String id, art, wer;

  bool get tier => art == 'pfote' || art == 'huf';

  /// Links fehlt hinten ein Stollen.
  final bool luecke;
  final double gross;

  /// Ohne sie geht es nicht weiter.
  final bool muss;

  /// Was man denkt, wenn man sie ganz gegangen ist, wenn man einen Abdruck von Nahem sieht, und an der Stelle, wo jemand stand.
  final String text, lupe, halt;
  late List<Abdruck> drucke;

  /// Bei welchem Abdruck sich das Hinsehen lohnt.
  bool lohnt(int i) => !luecke || drucke[i].links;

  List<Abdruck> _laufe(String punkte, double schritt) {
    final p = <Offset>[], steht = <int, int>{};
    for (final s in punkte.split(';')) {
      final (ort, n) = switch (s.split('*')) {
        [final a, final b] => (a, int.parse(b)),
        final a => (a.first, 0),
      };
      final z = ort.split(',').map(double.parse).toList();
      if (n > 0) steht[p.length] = n;
      p.add(Offset(z[0], z[1]));
    }
    // Eine weiche Linie durch alle Punkte, in feinen Stücken.
    final linie = <Offset>[p.first], bei = <int, int>{0: 0};
    for (var i = 0; i + 1 < p.length; i++) {
      final a = p[math.max(0, i - 1)], b = p[i], c = p[i + 1], d = p[math.min(p.length - 1, i + 2)];
      for (var k = 1; k <= 24; k++) {
        final t = k / 24;
        linie.add((b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * (t * t) + (b * 3 - a - c * 3 + d) * (t * t * t)) * 0.5);
      }
      bei[i + 1] = linie.length - 1;
    }
    final aus = <Abdruck>[];
    var links = false, seit = schritt * 0.5;
    void setze(Offset o, double w, {bool halt = false}) {
      final quer = Offset(math.cos(w), math.sin(w)) * ((tier ? 0.42 : 0.82) * gross * (links ? -1 : 1));
      aus.add(Abdruck(o + quer, w + (links ? -0.09 : 0.09), links: links, halt: halt));
      links = !links;
    }

    double winkel(int i) {
      final d = linie[math.min(linie.length - 1, i + 1)] - linie[math.max(0, i - 1)];
      return math.atan2(d.dx, -d.dy);
    }

    for (var i = 0; i < linie.length; i++) {
      if (i > 0) seit += (linie[i] - linie[i - 1]).distance;
      for (final MapEntry(:key, value: n) in steht.entries) {
        if (bei[key] != i) continue;
        final w = winkel(i);
        for (var k = 0; k < n; k++) {
          final o = Offset(math.sin(k * 2.4), math.cos(k * 1.7)) * (0.5 + 0.9 * (k % 3) / 2) * gross;
          setze(linie[i] + o, w + 0.55 * math.sin(k * 1.9 + 0.4), halt: true);
        }
        seit = 0;
      }
      if (seit >= schritt) {
        setze(linie[i], winkel(i));
        seit -= schritt;
      }
    }
    if (seit > schritt * 0.4) setze(linie.last, winkel(linie.length - 1));
    return aus;
  }
}

/// Spuren lesen: mit der Laterne über einen Hof gehen, bis man jeden Schritt gesehen hat, sich einen Abdruck aus der Nähe ansehen, sagen, welche Spur
/// zuerst da war, nachsehen, ob eine zurückführt, und zeigen, wo jemand jetzt ist. Danach geht der, der es war, den Weg noch einmal.
///
/// Alle Maße gelten im [feld]. Wie es auf dem Bildschirm liegt, weiß nur das Bild.
class FaehrteSpiel extends ChangeNotifier {
  FaehrteSpiel(this.szene) {
    spuren = [for (final d in szene.liste('spuren')) Spur(d)];
    gelesen = [for (final s in spuren) List.filled(s.drucke.length, false)];
    folge = szene.worte('folge');
    if (szene.text('suche').split(',') case [final x, final y, final r]) {
      final m = Offset(double.parse(x), double.parse(y)), w = double.parse(r);
      for (var j = 0; hof.top + j * 2.8 <= hof.bottom; j++) {
        for (var i = 0; hof.left + i * 3.2 <= hof.right; i++) {
          final o = Offset(hof.left + i * 3.2 + (j.isOdd ? 1.6 : 0), hof.top + j * 2.8);
          if ((o - m).distance < w && hof.contains(o)) zellen.add(o);
        }
      }
    }
    licht = ziel = orte[szene.text('start', fabrik ? 'pfoertner' : 'keller')]! * 0.8 + hof.center * 0.2;
  }

  static const feld = Size(80, 52), hof = Rect.fromLTRB(5, 13.5, 75, 45);
  static const tueren = <String, Offset>{'torhaus': Offset(17.5, 12.6), 'tor': Offset(50.5, 12.6), 'turm': Offset(74.4, 18), 'keller': Offset(17.5, 45.4)};
  static const fabriktueren = <String, Offset>{
    'lager': Offset(11, 12.6),
    'probier': Offset(61, 12.6),
    'fabriktor': Offset(5.4, 29),
    'pfoertner': Offset(11, 45.6),
    'kontor': Offset(24, 45.6),
    'salon': Offset(39, 45.6),
    'muster': Offset(53, 45.6),
    'mal': Offset(67, 45.6),
  };

  /// Wie weit die Laterne leuchtet, wie weit man darin lesen kann, und wie schnell man damit geht.
  static const radius = 11.0, liest = 7.2, tempo = 44.0;

  final Map<String, Object?> szene;

  /// Ein Burghof, oder der Hof einer Schokoladenfabrik mit einem Schneemann in der Mitte.
  late final bool fabrik = szene.text('hof') == 'fabrik';
  Map<String, Offset> get orte => fabrik ? fabriktueren : tueren;
  late final List<Spur> spuren;
  late final List<List<bool>> gelesen;

  /// In welcher Reihenfolge die Spuren entstanden sind.
  late final List<String> folge;

  /// Wo man nachsehen muss, ob nicht doch eine Spur zurückführt.
  final zellen = <Offset>[];
  final abgesucht = <int>{};

  Faehrtenphase phase = Faehrtenphase.lesen;
  late Offset licht, ziel;

  /// Welchen Abdruck man gerade durch die Lupe sieht.
  (int, int)? lupe;
  final gesehen = <int>{};

  /// Wo die Schilder stecken, das erste zuerst.
  final schilder = <(int, Offset)>[];
  int fehler = 0, tipps = 0;

  /// Worauf der Tipp zeigt.
  Offset? glimmt;

  /// Der letzte Abdruck, der gelesen wurde oder den das Nachspiel gerade tritt.
  (int, int)? zuletzt;

  /// Im Nachspiel: welche Spur, wie viele Schritte davon, und wie lange schon Pause ist.
  int laufspur = 0, schritte = 0;
  double _warte = 0, _takt = 0, seit = 0;

  /// Wer im Nachspiel noch einmal geht.
  late final laeufe = [for (final (i, s) in spuren.indexed) if (s.muss || !frei) i];

  /// Man darf von Anfang an auf eine Tür zeigen.
  bool get frei => szene.zahl('frei') > 0;
  String get wo => szene.text('wo');
  bool get geschafft => phase == Faehrtenphase.nachspiel;
  bool get gelaufen => geschafft && laufspur >= laeufe.length;
  bool get fertig => gelaufen && seit > 1;
  int get anzahl => spuren.fold(0, (n, s) => n + s.drucke.length);
  int get gefunden => gelesen.fold(0, (n, l) => n + l.where((x) => x).length);
  bool ganz(int s) => !gelesen[s].contains(false);

  /// Alle Schritte sind gelesen, jetzt lohnt sich die Nähe.
  bool get nurLupe => phase == Faehrtenphase.lesen && [for (final (i, s) in spuren.indexed) if (s.muss) i].every(ganz);

  Spur _von(String id) => spuren.firstWhere((s) => s.id == id);

  void leuchte(Offset p) {
    if (geschafft) return;
    ziel = Offset(p.dx.clamp(hof.left, hof.right), p.dy.clamp(hof.top - 3, hof.bottom + 2));
    if (lupe case (final s, final i) when (ziel - spuren[s].drucke[i].ort).distance > 5) lupe = null;
    notifyListeners();
  }

  /// Der gelesene Abdruck, der [p] am nächsten ist.
  (int, int)? bei(Offset p, {double weit = 3.4}) {
    (int, int)? aus;
    var d = weit;
    for (final (i, s) in spuren.indexed) {
      for (final (k, a) in s.drucke.indexed) {
        final e = (a.ort - p).distance;
        if (gelesen[i][k] && e < d) (aus, d) = ((i, k), e);
      }
    }
    return aus;
  }

  String? tuer(Offset p) {
    for (final MapEntry(:key, :value) in orte.entries) {
      if ((value - p).distance < 6.5) return key;
    }
    return null;
  }

  Faehrtending? tippe(Offset p) {
    if (geschafft) return null;
    if (phase == Faehrtenphase.wo || frei) {
      if (tuer(p) case final t?) return zeige(t);
    }
    if (lupe != null) {
      lupe = null;
      notifyListeners();
      return null;
    }
    final a = bei(p);
    leuchte(p);
    return a == null ? null : betrachte(a.$1, a.$2);
  }

  Faehrtending betrachte(int s, int i) {
    lupe = (s, i);
    zuletzt = lupe;
    final gut = spuren[s].lohnt(i);
    if (gut) gesehen.add(s);
    _weiter();
    notifyListeners();
    return gut ? Faehrtending.lupe : Faehrtending.andere;
  }

  Faehrtending zeige(String t) {
    glimmt = null;
    notifyListeners();
    if (t == wo) {
      phase = Faehrtenphase.nachspiel;
      lupe = null;
      return Faehrtending.da;
    }
    fehler++;
    return Faehrtending.nein;
  }

  /// Steckt das nächste Schild an die Spur bei [p].
  Faehrtending? stecke(Offset p) {
    final a = phase == Faehrtenphase.folge ? bei(p, weit: 5) : null;
    if (a == null) return null;
    notifyListeners();
    if (spuren[a.$1].id != folge[schilder.length] || schilder.any((x) => x.$1 == a.$1)) {
      fehler++;
      return Faehrtending.falsch;
    }
    glimmt = null;
    schilder.add((a.$1, p));
    // Das letzte Schild weiß selbst, wohin es gehört.
    if (schilder.length == folge.length - 1) {
      final s = _von(folge.last), n = spuren.indexOf(s), m = s.drucke[s.drucke.length * 2 ~/ 3];
      schilder.add((n, m.ort));
    }
    if (schilder.length < folge.length) return Faehrtending.zuerst;
    _naechste();
    return Faehrtending.gereiht;
  }

  void _naechste() {
    lupe = phase == Faehrtenphase.lesen ? lupe : null;
    glimmt = null;
    final an = [
      if (phase == Faehrtenphase.lesen && zellen.isNotEmpty) Faehrtenphase.suche,
      if (phase.index < Faehrtenphase.folge.index && folge.isNotEmpty) Faehrtenphase.folge,
      if (phase.index < Faehrtenphase.wo.index && wo.isNotEmpty) Faehrtenphase.wo,
      Faehrtenphase.nachspiel,
    ];
    phase = an.first;
  }

  void _weiter() {
    if (phase != Faehrtenphase.lesen || frei) return;
    for (final (i, s) in spuren.indexed) {
      if (s.muss && (!ganz(i) || (s.lupe.isNotEmpty && !gesehen.contains(i)))) return;
    }
    _naechste();
  }

  Faehrtending _lies(int s, int i) {
    gelesen[s][i] = true;
    zuletzt = (s, i);
    final spur = spuren[s], halte = [for (final (k, a) in spur.drucke.indexed) if (a.halt) k];
    final fertigeSpur = ganz(s);
    _weiter();
    if (fertigeSpur) return Faehrtending.spur;
    return spur.drucke[i].halt && halte.every((k) => gelesen[s][k]) ? Faehrtending.halt : Faehrtending.gelesen;
  }

  Faehrtending? schritt(double dt) {
    if (geschafft) return _laufe(dt);
    final d = ziel - licht, weit = tempo * dt;
    if (d.distance > 0.05) {
      licht = d.distance <= weit ? ziel : licht + d / d.distance * math.min(weit, d.distance * (1 - math.exp(-dt * 12)) + weit * 0.2);
      notifyListeners();
    }
    if (phase == Faehrtenphase.suche) {
      final vorher = abgesucht.length;
      for (final (i, o) in zellen.indexed) {
        if ((o - licht).distance < liest) abgesucht.add(i);
      }
      if (abgesucht.length > vorher) notifyListeners();
      if (abgesucht.length < zellen.length) return null;
      _naechste();
      return Faehrtending.leer;
    }
    // Schritt für Schritt, damit man die Reihe auch hört.
    _takt -= dt;
    if (_takt > 0) return null;
    (int, int)? naechster;
    var am = liest;
    for (final (i, s) in spuren.indexed) {
      for (final (k, a) in s.drucke.indexed) {
        if (gelesen[i][k]) continue;
        final e = (a.ort - licht).distance;
        if (e < am) (naechster, am) = ((i, k), e);
      }
    }
    if (naechster == null) return null;
    _takt = 0.07;
    notifyListeners();
    return _lies(naechster.$1, naechster.$2);
  }

  Faehrtending? _laufe(double dt) {
    if (gelaufen) {
      final war = fertig;
      seit += dt;
      notifyListeners();
      return fertig && !war ? Faehrtending.fertig : null;
    }
    _warte -= dt;
    if (_warte > 0) return null;
    notifyListeners();
    final n = laeufe[laufspur], s = spuren[n];
    if (schritte < s.drucke.length) {
      zuletzt = (n, schritte);
      final a = s.drucke[schritte++];
      gelesen[n][schritte - 1] = true;
      _warte = a.halt ? 0.3 : (s.tier ? 0.08 : 0.17);
      if (schritte == s.drucke.length) _warte += laufspur == laeufe.length - 1 ? 0.2 : 1.1;
      return Faehrtending.tritt;
    }
    laufspur++;
    schritte = 0;
    return null;
  }

  Faehrtending? tipp() {
    if (geschafft) return null;
    tipps++;
    final war = glimmt;
    glimmt = null;
    notifyListeners();
    switch (phase) {
      case Faehrtenphase.lesen when frei && nurLupe:
      case Faehrtenphase.wo:
        if (war != null) return zeige(wo);
        glimmt = orte[wo];
      case Faehrtenphase.lesen:
        for (final (i, s) in spuren.indexed) {
          if (!s.muss) continue;
          final k = gelesen[i].indexOf(false);
          if (k >= 0) {
            if (war == null) {
              glimmt = s.drucke[k].ort;
              return null;
            }
            // Ein Stück der Spur auf einmal.
            Faehrtending? was;
            for (var n = k; n < s.drucke.length && n < k + 9; n++) {
              if (!gelesen[i][n]) was = _lies(i, n);
              licht = ziel = s.drucke[n].ort;
            }
            return was;
          }
        }
        for (final (i, s) in spuren.indexed) {
          if (!s.muss || s.lupe.isEmpty || gesehen.contains(i)) continue;
          final gut = [for (final (n, a) in s.drucke.indexed) if (s.lohnt(n) && !a.halt) n], k = gut[gut.length ~/ 3];
          if (war != null) {
            licht = ziel = s.drucke[k].ort;
            return betrachte(i, k);
          }
          glimmt = s.drucke[k].ort;
          return null;
        }
      case Faehrtenphase.suche:
        final o = [for (final (i, z) in zellen.indexed) if (!abgesucht.contains(i)) z].first;
        if (war == null) {
          glimmt = o;
        } else {
          licht = ziel = o;
          for (final (i, z) in zellen.indexed) {
            if ((z - o).distance < liest) abgesucht.add(i);
          }
        }
      case Faehrtenphase.folge:
        // Dort liegt keine andere Spur daneben.
        final o = _allein(spuren.indexOf(_von(folge[schilder.length])));
        if (war != null) return stecke(o);
        glimmt = o;
      case Faehrtenphase.nachspiel:
        break;
    }
    return null;
  }

  /// Der Abdruck einer Spur, der von allen anderen am weitesten weg ist.
  Offset _allein(int s) {
    var ort = spuren[s].drucke.first.ort, weit = -1.0;
    for (final a in spuren[s].drucke) {
      var d = 99.0;
      for (final (i, x) in spuren.indexed) {
        if (i != s) d = x.drucke.fold(d, (m, b) => math.min(m, (b.ort - a.ort).distance));
      }
      if (d > weit) (ort, weit) = (a.ort, d);
    }
    return ort;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler > 0 ? 1 : 0) - (tipps > 2 ? 1 : 0)));
}
