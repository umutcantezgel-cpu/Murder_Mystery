import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'stadt.dart';

/// Was der Fuchs in der Tasche hat. Jedes gilt für die nächste Sendung, der Vollgas-Zug für die nächste Fahrt.
enum Kniff {
  /// Nur wer nahe steht, hört ihn überhaupt.
  fluestern,

  /// Drei Ecken statt zwei.
  vollgas,

  /// Ein Tonband läuft an der Ecke, die er eben verlassen hat: Die Nadel zeigt genau zwischen die beiden.
  doppel,
}

enum Ausgang { erwischt, entwischt }

/// Eine Runde, wie sie war; daraus wird am Schluss der Film.
class Spurpunkt {
  const Spurpunkt(this.fuchs, this.kniff, this.wagen, this.striche);
  factory Spurpunkt.aus(List<Object?> j) => Spurpunkt(j[0] as String, Jagd.kniffAus(j[1]), [...(j[2] as List).cast<String>()], [for (final s in j[3] as List) (s as num?)?.toDouble()]);
  final String fuchs;
  final Kniff? kniff;
  final List<String> wagen;
  final List<double?> striche;
  List<Object?> alsJson() => [fuchs, kniff?.name, wagen, striche];
}

/// Eine Fuchsjagd: Der Fuchs funkt von Ecke zu Ecke, die Wagen peilen ihn an und schneiden ihm den Weg ab. In jeder
/// Runde hört man ihn erst, dann fahren alle gleichzeitig.
class Jagd {
  Jagd(this.stadt, {required this.fuchs, required List<String> wagen, required this.teile, required Iterable<String> daecher, Map<Kniff, int>? vorrat})
    : wagen = [...wagen],
      daecher = {...daecher},
      vorrat = {for (final k in Kniff.values) k: (vorrat ?? const {Kniff.fluestern: 2, Kniff.vollgas: 1, Kniff.doppel: 1})[k] ?? 0} {
    _runde();
  }

  Jagd._(this.stadt, this.fuchs, this.wagen, this.teile, this.daecher, this.vorrat);

  final Stadt stadt;

  /// Von hier funkt er gerade.
  String fuchs;

  /// Hier läuft beim Doppelgänger das Tonband.
  String? band;
  Kniff? kniff;
  final List<String> wagen;

  /// In so viele Teile zerfällt seine Nachricht; auf einem hohen Dach gehen zwei auf einmal hinaus.
  final int teile;
  int gesendet = 0, runde = 0;
  final Set<String> daecher;
  final Map<Kniff, int> vorrat;

  /// Er steht gerade auf einem hohen Dach: Zwei Stücke auf einmal, das hört jeder.
  bool aufDach = false;

  /// Welche hohen Dächer die Wagen noch auf dem Plan haben. Welches er eben benutzt hat, erfahren sie erst eine Runde später.
  Set<String> get sichtbareDaecher => aufDach ? {...daecher, fuchs} : daecher;

  /// Was in dieser Runde schon feststeht.
  String? fuchsZiel;
  Kniff? fuchsKniff;
  List<double?> striche = [];
  List<String?> ziele = [];
  List<bool> fertig = [];
  bool fuchsFertig = false;

  final List<Spurpunkt> spur = [];
  Ausgang? ausgang;

  /// Welcher Wagen ihn hat, und wo.
  int? werHats;

  /// So weit trägt ein Flüstern.
  static const fluesterweite = 34.0;

  /// So viele Ecken schafft ein Wagen in einer Runde.
  static const reichweite = 2;

  /// Und so viele der Fuchs, ohne und mit Vollgas.
  static const fuchsweite = 2, vollgasweite = 3;

  Offset ort(String ecke) => stadt.ecken[ecke]!.ort;
  bool get vorbei => ausgang != null;

  void _runde() {
    runde++;
    striche = List.filled(wagen.length, null);
    ziele = List.filled(wagen.length, null);
    fertig = List.filled(wagen.length, false);
    fuchsZiel = fuchsKniff = null;
    fuchsFertig = false;
    aufDach = daecher.remove(fuchs);
    gesendet = math.min(teile, gesendet + (aufDach ? 2 : 1));
    if (gesendet >= teile) ausgang = Ausgang.entwischt;
  }

  /// Wohin man in [schritte] Ecken kommt, die eigene mitgezählt.
  Set<String> um(String ecke, int schritte) {
    final da = {ecke};
    for (var i = 0; i < schritte; i++) {
      da.addAll([for (final e in da) ...stadt.nachbarn(e)]);
    }
    return da;
  }

  static final Expando<Map<String, Map<String, int>>> _schritte = Expando();

  /// Wie viele Ecken es von hier nach dort sind.
  int schritte(String von, String nach) {
    final alle = _schritte[stadt] ??= {};
    return (alle[von] ??= _zaehle(von))[nach] ?? 99;
  }

  Map<String, int> _zaehle(String von) {
    final da = {von: 0};
    var rand = [von];
    while (rand.isNotEmpty) {
      rand = [
        for (final e in rand)
          for (final n in stadt.nachbarn(e))
            if (!da.containsKey(n)) (() {
              da[n] = da[e]! + 1;
              return n;
            })(),
      ];
    }
    return da;
  }

  Set<String> fuer(int nr) => um(wagen[nr], reichweite);
  Set<String> fuerFuchs({bool vollgas = false}) => um(fuchs, vollgas ? vollgasweite : fuchsweite);

  /// Der Weg über möglichst wenige Ecken. Gibt es zwei gleich lange, ist es der kürzere.
  List<String> weg(String von, String nach) {
    if (von == nach) return [von];
    final n = schritte(von, nach);
    List<String>? best;
    var kurz = double.infinity;
    for (final m in stadt.nachbarn(von)) {
      if (schritte(m, nach) != n - 1) continue;
      final w = [von, ...weg(m, nach)], l = stadt.laenge(w);
      if (l < kurz) (best, kurz) = (w, l);
    }
    return best ?? [von];
  }

  // --- Was die Wagen hören ----------------------------------------------------------------------

  bool hoert(int nr) => kniff != Kniff.fluestern || (ort(wagen[nr]) - ort(fuchs)).distance <= fluesterweite;

  /// Woher es im Wagen [nr] kommt: der Fuchs und vielleicht sein Tonband.
  List<Offset> quellen(int nr) => hoert(nr) ? [ort(fuchs), if (band case final b?) ort(b)] : const [];

  /// So laut ist es im Wagen [nr] bei diesem Winkel, 0 bis 1.
  double nadel(int nr, double winkel) {
    final von = ort(wagen[nr]);
    var summe = 0.0;
    for (final q in quellen(nr)) {
      final weit = (q - von).distance;
      // Steht er an derselben Ecke, schlägt die Nadel überall aus.
      final ab = weit < 1 ? 1.0 : math.sin(abstand(winkel, _richtung(von, q)) * math.pi / 180);
      summe += math.pow(ab * (1.12 - weit / 170).clamp(0.5, 1.0), 2);
    }
    return math.sqrt(summe).clamp(0.0, 1.0);
  }

  /// Neben dem Gaswerk zieht das Blech an der Richtung, wie in den Nächten.
  double _richtung(Offset von, Offset q) {
    final echt = richtung(von, q), blech = math.max(0.0, 1 - (stadt.stoert - von).distance / stadt.stoerweite);
    return blech == 0 ? echt : (echt + drehung(echt, richtung(von, stadt.stoert)) * (0.25 + 0.5 * blech) + 180) % 180;
  }

  bool gestoert(int nr) => (stadt.stoert - ort(wagen[nr])).distance < stadt.stoerweite;

  /// Wo es am leisesten ist, und wie leise. `null`, wenn nichts zu hören ist.
  (double winkel, double rest)? stille(int nr) {
    if (quellen(nr).isEmpty) return null;
    var best = (0.0, 9.0);
    for (var w = 0.0; w < 180; w += 0.5) {
      final n = nadel(nr, w);
      if (n < best.$2) best = (w, n);
    }
    return best;
  }

  // --- Was man tut ------------------------------------------------------------------------------

  void strich(int nr, double? winkel) => striche[nr] = winkel;

  bool plane(int nr, String nach) {
    if (!fuer(nr).contains(nach)) return false;
    ziele[nr] = nach;
    return true;
  }

  /// [nr] ist so weit; ohne Ziel bleibt er stehen.
  void bereit(int nr) => fertig[nr] = true;

  bool planeFuchs(String nach, Kniff? k) {
    if (k != null && (vorrat[k] ?? 0) < 1) return false;
    if (!fuerFuchs(vollgas: k == Kniff.vollgas).contains(nach)) return false;
    fuchsZiel = nach;
    fuchsKniff = k;
    fuchsFertig = true;
    return true;
  }

  bool get alleFertig => fuchsFertig && fertig.every((f) => f);

  /// Alle fahren los. Wer durch seine Ecke kommt oder ihm auf der Straße begegnet, hat ihn.
  void fahre() {
    if (vorbei) return;
    final nach = fuchsZiel ?? fuchs, spurweg = weg(fuchs, nach), alt = fuchs;
    spur.add(Spurpunkt(fuchs, kniff, [...wagen], [...striche]));
    for (final (i, z) in ziele.indexed) {
      final w = weg(wagen[i], z ?? wagen[i]);
      bool gegen() {
        for (var a = 1; a < w.length; a++) {
          for (var b = 1; b < spurweg.length; b++) {
            if (w[a] == spurweg[b - 1] && w[a - 1] == spurweg[b]) return true;
          }
        }
        return false;
      }

      if (werHats == null && (w.contains(nach) || gegen())) werHats = i;
      wagen[i] = z ?? wagen[i];
    }
    fuchs = nach;
    kniff = fuchsKniff;
    if (kniff case final k?) vorrat[k] = vorrat[k]! - 1;
    // Wer stehen bleibt, stellt das Tonband neben sich; dann hilft es nichts.
    band = kniff == Kniff.doppel && alt != nach ? alt : null;
    if (werHats != null) {
      ausgang = Ausgang.erwischt;
      spur.add(Spurpunkt(fuchs, null, [...wagen], List.filled(wagen.length, null)));
      return;
    }
    _runde();
    if (vorbei) spur.add(Spurpunkt(fuchs, kniff, [...wagen], List.filled(wagen.length, null)));
  }

  // --- Für die anderen Geräte -------------------------------------------------------------------

  static Kniff? kniffAus(Object? n) => Kniff.values.where((k) => k.name == n).firstOrNull;

  Map<String, Object?> alsJson() => {
    'f': fuchs, 'b': band, 'k': kniff?.name, 'w': wagen, 't': teile, 'g': gesendet, 'r': runde, 'd': [...daecher], 'hd': aufDach ? 1 : 0, 'v': [for (final k in Kniff.values) vorrat[k]],
    'fz': fuchsZiel, 'fk': fuchsKniff?.name, 'ff': fuchsFertig ? 1 : 0, 's': striche, 'z': ziele, 'o': [for (final f in fertig) f ? 1 : 0],
    'sp': [for (final s in spur) s.alsJson()], 'a': ausgang?.name, 'h': werHats,
  };

  factory Jagd.aus(Stadt stadt, Map<String, Object?> j) {
    final v = (j['v'] as List).cast<int>();
    return Jagd._(stadt, j['f'] as String, [...(j['w'] as List).cast<String>()], j['t'] as int, {...(j['d'] as List).cast<String>()}, {for (final (i, k) in Kniff.values.indexed) k: v[i]})
      ..band = j['b'] as String?
      ..kniff = kniffAus(j['k'])
      ..aufDach = j['hd'] == 1
      ..gesendet = j['g'] as int
      ..runde = j['r'] as int
      ..fuchsZiel = j['fz'] as String?
      ..fuchsKniff = kniffAus(j['fk'])
      ..fuchsFertig = j['ff'] == 1
      ..striche = [for (final s in j['s'] as List) (s as num?)?.toDouble()]
      ..ziele = [...(j['z'] as List).cast<String?>()]
      ..fertig = [for (final f in j['o'] as List) f == 1]
      ..spur.addAll([for (final s in j['sp'] as List) Spurpunkt.aus((s as List).cast<Object?>())])
      ..ausgang = Ausgang.values.where((a) => a.name == j['a']).firstOrNull
      ..werHats = j['h'] as int?;
  }

  /// Wo die Wagen anfangen: im Westen, der Fuchs ist drüben.
  static const garagen = ['posthof', 'marx', 'markthalle', 'guertel'];

  /// Eine neue Jagd: hohe Dächer weit auseinander, der Fuchs weit weg von allen Wagen.
  factory Jagd.neu(Stadt stadt, int wagen, math.Random z, {int teile = 10, int daecher = 5, Map<Kniff, int>? vorrat, String? start}) {
    final ecken = stadt.ecken.keys.toList()..shuffle(z), w = garagen.take(wagen).toList(), hoch = <String>[];
    double weit(String a, Iterable<String> b) => b.isEmpty ? 999 : b.map((x) => (stadt.ecken[a]!.ort - stadt.ecken[x]!.ort).distance).reduce(math.min);
    for (final e in ecken) {
      if (hoch.length < daecher && weit(e, hoch) > 24) hoch.add(e);
    }
    final f = start ?? (ecken.where((e) => !hoch.contains(e)).toList()..sort((a, b) => weit(b, w).compareTo(weit(a, w)))).take(6).toList()[z.nextInt(6)];
    return Jagd(stadt, fuchs: f, wagen: w, teile: teile, daecher: hoch, vorrat: vorrat);
  }
}

/// Was sich die Wagen zusammenreimen: wie wahrscheinlich der Fuchs an welcher Ecke steht. Er kennt nur, was auch die
/// Leute in den Wagen wissen.
class Ahnung {
  Ahnung(this.j, [Map<String, double>? bisher]) : wo = {for (final e in j.stadt.ecken.keys) e: bisher == null ? 1.0 : bisher[e] ?? 0} {
    if (bisher != null) return;
    for (final w in j.wagen) {
      wo[w] = 0;
    }
  }
  final Jagd j;
  Map<String, double> wo;

  void _teile() {
    final s = wo.values.fold(0.0, (a, b) => a + b);
    if (s <= 0) {
      wo = {for (final e in j.stadt.ecken.keys) e: 1 / j.stadt.ecken.length};
    } else {
      wo.updateAll((_, v) => v / s);
    }
  }

  /// Nimmt die Striche dieser Runde dazu.
  void hoere({double streuung = 5}) {
    final hoch = j.sichtbareDaecher;
    wo.updateAll((e, v) => hoch.contains(e) == j.aufDach ? v : 0);
    for (final (i, s) in j.striche.indexed) {
      final von = j.ort(j.wagen[i]);
      if (s == null) {
        if (!j.hoert(i)) wo.updateAll((e, v) => (j.ort(e) - von).distance <= Jagd.fluesterweite ? 0 : v);
        continue;
      }
      // Geht die Nadel nicht hinunter, stimmt etwas nicht: Dieser Strich zählt kaum.
      final faul = j.gestoert(i) || (j.stille(i)?.$2 ?? 1) > 0.12;
      if (faul) continue;
      wo.updateAll((e, v) {
        if (e == j.wagen[i]) return 0;
        final d = abstand(s, richtung(von, j.ort(e)));
        return v * (math.exp(-math.pow(d / streuung, 2)) + 0.004);
      });
    }
    _teile();
  }

  /// Der Fuchs ist weitergezogen, wohin auch immer. Auf hohe Dächer geht er gern.
  Map<String, double> nachher() {
    final neu = {for (final e in wo.keys) e: 0.0};
    for (final MapEntry(key: e, value: v) in wo.entries) {
      if (v < 1e-5) continue;
      final hin = j.um(e, Jagd.fuchsweite).toList(), mass = [for (final h in hin) h == e ? 0.45 : (j.sichtbareDaecher.contains(h) ? 1.8 : 1.0)], summe = mass.reduce((a, b) => a + b);
      for (final (i, h) in hin.indexed) {
        neu[h] = neu[h]! + v * mass[i] / summe;
      }
    }
    return neu;
  }

  /// Wohin die Wagen [welche] am besten fahren, einer nach dem anderen.
  Map<int, String> plane(Iterable<int> welche, {Map<int, String> fest = const {}, double fehler = 0, math.Random? z}) {
    final p = nachher(), aus = <int, String>{};
    void raeume(int nr, String ziel) {
      for (final e in j.weg(j.wagen[nr], ziel)) {
        p[e] = 0;
      }
    }

    fest.forEach(raeume);
    for (final nr in welche) {
      var best = (j.wagen[nr], -1e9);
      for (final ziel in j.fuer(nr)) {
        final w = j.weg(j.wagen[nr], ziel);
        var wert = 0.0;
        for (final e in {...w}) {
          wert += p[e]!;
        }
        // Wer ihn nicht gleich bekommt, will ihm wenigstens näher kommen und nicht neben den anderen stehen.
        var naehe = 0.0;
        for (final MapEntry(key: e, value: v) in p.entries) {
          if (v > 0) naehe += v / (8 + (j.ort(e) - j.ort(ziel)).distance);
        }
        wert = wert * 3 + naehe * 6 - [for (final a in aus.values) if ((j.ort(a) - j.ort(ziel)).distance < 14) 0.12].fold(0.0, (a, b) => a + b);
        if (j.stadt.stoerweite > (j.stadt.stoert - j.ort(ziel)).distance) wert -= 0.06;
        if (z != null && fehler > 0) wert += (z.nextDouble() - 0.5) * fehler;
        if (wert > best.$2) best = (ziel, wert);
      }
      aus[nr] = best.$1;
      raeume(nr, best.$1);
    }
    return aus;
  }

  /// Danach stehen die Wagen woanders, und dort ist er nicht.
  void weiter() {
    wo = nachher();
    for (final w in j.wagen) {
      wo[w] = 0;
    }
    _teile();
  }
}

/// Der Fuchs, wenn ihn niemand spielt. [mut]: wie sehr ihn hohe Dächer locken; [schlau]: wie gut er rechnet, 0 bis 1.
class Fuchskopf {
  const Fuchskopf({this.mut = 0.5, this.schlau = 1});
  final double mut, schlau;

  /// Wie wahrscheinlich ihn die Wagen an dieser Ecke bekommen, wenn sie ungefähr wissen, wo er eben war.
  static double gefahr(Jagd j, String nach) {
    var frei = 1.0;
    for (var i = 0; i < j.wagen.length; i++) {
      final weit = j.schritte(j.wagen[i], nach);
      if (weit == 0) frei *= 0.12;
      if (weit == 1) frei *= 0.5;
      if (weit == 2) frei *= 0.68;
    }
    return 1 - frei;
  }

  (String, Kniff?) zieh(Jagd j, math.Random z) {
    double wert(String e) {
      final offen = j.stadt.nachbarn(e).map((n) => 1 - gefahr(j, n)).fold(0.0, (a, b) => a + b);
      final nah = [for (var i = 0; i < j.wagen.length; i++) j.schritte(j.wagen[i], e)].reduce(math.min);
      final dach = j.daecher.contains(e) ? 0.45 * mut + (j.teile - j.gesendet <= 2 ? 0.7 : 0) : 0.0;
      // Wohin von hier aus? Ein Dach, zu dem kein Wagen nahe steht, zieht ihn an.
      var zug = 0.0;
      for (final d in j.daecher) {
        zug = math.max(zug, mut * 0.3 * (1 - gefahr(j, d)) / math.max(1, j.schritte(e, d)));
      }
      return -2.2 * gefahr(j, e) + 0.05 * offen + 0.05 * math.min(nah, 5) + dach + zug + (e == j.fuchs ? -0.12 : 0) + (1.05 - schlau) * (z.nextDouble() - 0.5) * 1.6;
    }

    final nahe = j.fuerFuchs().toList(), werte = {for (final e in nahe) e: wert(e)};
    var ziel = nahe.reduce((a, b) => werte[a]! >= werte[b]! ? a : b);
    final eng = gefahr(j, ziel);
    if ((j.vorrat[Kniff.vollgas] ?? 0) > 0 && eng > 0.45) {
      final weiter = j.fuerFuchs(vollgas: true).difference(nahe.toSet());
      if (weiter.isNotEmpty) {
        final w = {for (final e in weiter) e: wert(e)}, best = weiter.reduce((a, b) => w[a]! >= w[b]! ? a : b);
        if (gefahr(j, best) < eng - 0.12) return (best, Kniff.vollgas);
      }
    }
    // Am meisten nützen die anderen Kniffe, wenn die Wagen schon auf dem Weg sind.
    final weite = [for (final w in j.wagen) (j.ort(w) - j.ort(ziel)).distance], naechster = [for (final w in j.wagen) j.schritte(w, ziel)].reduce(math.min);
    if ((j.vorrat[Kniff.fluestern] ?? 0) > 0 && naechster <= 4 && naechster >= 2 && weite.where((d) => d > Jagd.fluesterweite).length * 2 >= j.wagen.length && z.nextDouble() < 0.5 * schlau + 0.2) return (ziel, Kniff.fluestern);
    if ((j.vorrat[Kniff.doppel] ?? 0) > 0 && ziel != j.fuchs && naechster <= 4 && z.nextDouble() < 0.45 * schlau + 0.1) return (ziel, Kniff.doppel);
    return (ziel, null);
  }
}
