import 'dart:math' as math;

import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../elstern/netz.dart';
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;

/// Was die Elster im Ärmel hat. Jeder Kniff gilt einmal.
enum Kniff {
  /// Verkleidet: Wer heute in ihrer Stadt ankommt, erkennt sie nicht.
  maske,

  /// Eine Nacht dort bleiben, wo man ist.
  untertauchen,

  /// Die Taube holt ein Stück aus der Nachbarstadt.
  taube,

  /// In irgendeiner Stadt liegt eine falsche Feder: Dort heißt es, sie sei gestern da gewesen.
  feder,

  /// Am Schalter heißt es Schiff statt Bahn und Bahn statt Schiff.
  fahrkarte,

  /// Der Diebstahl steht erst eine Nacht später in der Zeitung.
  zeitung,
}

/// Wer von der Bahnpolizei auf dem Brett steht. Jeder kann etwas, und das zweimal.
enum Figur {
  /// Zwei Strecken an einem Tag.
  lok,

  /// Schließt eine Strecke für die kommende Nacht.
  schranke,

  /// Fragt in irgendeiner Stadt nach.
  telegraf,

  /// Der Dackel zeigt, wohin sie von hier aus gefahren ist.
  dackel,

  /// Sieht, ob sie höchstens zwei Strecken entfernt ist.
  fernrohr,

  /// Weiß, ob sie nördlich oder südlich von hier ist.
  blatt,
}

/// Was für eine Nacht es wird. Alle wissen es am Abend vorher.
enum Wetter {
  klar,

  /// Kein Schiff fährt, für niemanden.
  sturm,

  /// Einige Strecken sind verschneit.
  schnee,

  /// Niemand hat gesehen, womit sie gefahren ist.
  nebel,

  /// Jemand hat gesehen, in welche Richtung sie fuhr.
  vollmond,
}

/// Was am Schalter gesehen wurde.
enum Fahrart { bahn, schiff, nachtzug, nirgends, sprung }

enum Fluchtphase { elster, polizei, ende }

enum Ausgang {
  /// Jemand kam in die Stadt, in der sie war.
  gefasst,

  /// Es gab keinen Weg mehr hinaus.
  umstellt,

  /// Alle Stücke beisammen.
  entkommen,

  /// Der Winter ist um, und es fehlt noch etwas.
  verstrichen,
}

/// Was morgens alle erfahren.
class Morgen {
  Morgen(this.nacht, {required this.wetter, required this.gesperrt, required this.besetzt});
  final int nacht;
  final Wetter wetter;

  /// Strecken, die in dieser Nacht zu waren, und Städte, in denen jemand von der Polizei stand.
  final Set<(String, String)> gesperrt;
  final Set<String> besetzt;

  /// `null` bei Nebel.
  Fahrart? gesehen;
  Richtung? richtung;

  /// Was laut Zeitung verschwunden ist.
  final List<String> diebstahl = [];
  final List<Auskunft> auskuenfte = [];

  /// Hier hatte man sie heute fast: Sie ist entwischt und in der nächsten Nacht irgendwo.
  String? fast;

  /// Was sie dabei fallen ließ.
  String? fallen;
}

enum Fragart { umhoeren, telegramm, dackel, fernrohr, blatt }

/// Eine Antwort, die alle hören. Je nach [art] gilt [vor] (Nächte, `null` heißt nie), [wohin] oder [ja].
typedef Auskunft = ({Fragart art, int figur, String stadt, int? vor, String? wohin, bool? ja});

/// Was die Elster in einer Nacht wirklich getan hat; kommt erst am Ende auf den Tisch.
typedef Tat = ({int nacht, String ort, String? ueber, String? beute, Kniff? kniff, String? extra});

class Fluchtplan {
  /// Ausgewogen für so viele Figuren. [vorteil] macht es der Elster (bis 1) oder der Polizei (bis -1) leichter.
  factory Fluchtplan.fuer(List<int> figuren, {int vorteil = 0, bool wetter = true}) {
    final n = figuren.length;
    return Fluchtplan(
      naechte: 15,
      beute: n <= 2 ? 5 : 4,
      offen: n >= 4 ? 7 : 6,
      kniffe: (n >= 4 ? 4 : 3) + (vorteil < 0 ? -1 : 0),
      karten: (switch (n) { <= 2 => 3, 3 => 3, 4 => 4, _ => 7 }) + vorteil * 2,
      entwischt: (n >= 5 ? 2 : 1) + (vorteil > 0 ? 1 : 0),
      wetter: wetter,
      figuren: figuren,
    );
  }

  const Fluchtplan({this.naechte = 14, this.beute = 5, this.figuren = const [0, 1, 2], this.wetter = true, this.kniffe = 3, this.offen = 6, this.karten = 5, this.entwischt = 1});

  /// So viele Nächte hat sie, so viele Stücke braucht sie, so viele liegen gleichzeitig aus.
  final int naechte, beute, offen;
  final List<int> figuren;
  final bool wetter;
  final int kniffe;

  /// So oft darf sie mit dem Nachtzug zwei Strecken auf einmal fahren.
  final int karten;

  /// So oft kommt sie noch einmal davon, wenn sie erwischt wird. Ein Stück lässt sie dabei fallen.
  final int entwischt;

  List<Object?> alsListe() => [naechte, beute, offen, wetter ? 1 : 0, kniffe, karten, entwischt, figuren];
  static Fluchtplan? aus(Object? j) => switch (j) {
    [final int n, final int b, final int o, final int w, final int k, final int z, final int e, final List<Object?> f] when n > 3 && n < 40 && b > 0 && b < 12 && o > 0 && o < 12 && k >= 0 && k <= Kniff.values.length && z >= 0 && z < 40 && e >= 0 && e < 9 && f.isNotEmpty && f.length <= Figur.values.length && f.toSet().length == f.length && f.every((x) => x is int && x >= 0 && x < Figur.values.length) =>
      Fluchtplan(naechte: n, beute: b, offen: o, wetter: w == 1, kniffe: k, karten: z, entwischt: e, figuren: f.cast()),
    _ => null,
  };
}

/// Alle Regeln von „Vogelfrei“: eine Elster, die niemand sieht, und eine Bahnpolizei, die alle sehen.
///
/// Der Tisch ändert sich nur durch Züge, und der Zufall kommt aus der Zahl im Zug `los`. Darum steht nach denselben Zügen
/// auf jedem Gerät dasselbe.
///
/// `sitz [Kennung, Name]…`, `los Zahl Plan EinGerät Elster Fassung`, dann immer mit der Nummer ihres Schritts:
/// `flieg Ziel Über Stiehlt Kniff Extra`, `fahr Figur Ziel [Über]`, `kann Figur Was`, `fertig`, `ohne`.
class Flucht implements Tischregeln {
  Flucht(this.netz, this.fassung);

  final Netz netz;
  final String fassung;

  static const mindestens = 2, hoechstens = 6;

  @override
  List<(String, String)> sitze = const [];
  List<(String, String)> leute = const [];
  bool einGeraet = false, andereFassung = false;
  int elster = 0, saat = 0, spiel = 0;
  Fluchtplan plan = const Fluchtplan();

  @override
  int schritt = 0;
  Fluchtphase phase = Fluchtphase.ende;
  Ausgang? ausgang;

  /// Die laufende Nacht, ab 1.
  int nacht = 0;
  List<Tat> weg = [];
  List<Morgen> tage = [];
  List<String> ziele = [];
  List<Kniff> kniffe = [];

  /// So oft kommt sie noch davon.
  int entwischt = 0;

  /// Gerade erwischt: In der nächsten Nacht springt sie, bis zu drei Strecken weit und an allen vorbei.
  bool springt = false;

  /// Übrige Nachtzugkarten.
  int karten = 0;
  List<String> steht = [];

  /// Wo die Polizei in jeder Nacht stand, für den Rückblick, und zuletzt am Schluss.
  List<List<String>> aufstellung = [];

  /// Wer auf eine falsche Feder hereingefallen ist.
  int? hereingefallen;
  List<int> vorrat = [];

  /// Welche Figur heute schon gefahren ist und welche heute schon etwas konnte.
  Set<int> gefahren = {}, gekonnt = {};
  final Set<int> gemeldet = {};

  /// Was in der kommenden Nacht zu ist: von der Schrankenwärterin.
  Set<(String, String)> schranken = {};
  String? _feder;

  /// Stücke, die sie fallen ließ. Sie liegen wieder im Museum, und dort passt jetzt jemand auf.
  final Set<String> zurueck = {};
  String? _spaeter;
  bool _maske = false;

  /// Gewonnene Runden je Kennung, solange dieselben am Tisch sitzen.
  final Map<String, int> siege = {};

  @override
  bool get laeuft => leute.isNotEmpty && phase != Fluchtphase.ende;
  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.$1 == wer)) { -1 => null, final i => i };
  bool da(int i) => sitzt(leute[i].$1);
  List<int> get polizei => [for (var i = 0; i < leute.length; i++) if (i != elster) i];

  /// Ohne Elster oder ganz ohne Polizei geht es nicht weiter.
  bool get ruht => laeuft && (!da(elster) || !polizei.any(da));

  /// Wem Figur [f] (Stelle in [steht]) gehört: reihum, und wer fehlt, wird vertreten.
  int besitzer(int f) {
    final p = polizei, eigen = p[f % p.length];
    if (da(eigen)) return eigen;
    final hier = p.where(da).toList();
    return hier.isEmpty ? eigen : hier[f % hier.length];
  }

  List<int> figurenVon(int i) => [for (var f = 0; f < steht.length; f++) if (besitzer(f) == i) f];
  Figur figur(int f) => Figur.values[plan.figuren[f]];

  String get ort => weg.last.ort;

  /// Wo noch etwas liegt, soweit es alle wissen: Ein Diebstahl, der noch nicht in der Zeitung steht, fehlt hier nicht.
  List<String> get offeneZiele => [...ziele, ?_spaeter];
  Iterable<Tat> get diebstaehle => weg.where((t) => t.beute != null);
  int get beute => diebstaehle.length;

  /// So viele Stücke kennt die Zeitung schon.
  int get gemeldeteBeute => tage.fold(0, (n, t) => n + t.diebstahl.length - (t.fallen != null && tage.any((x) => x.diebstahl.contains(t.fallen)) ? 1 : 0));

  Wetter wetterIn(int n) {
    if (!plan.wetter || n < 3) return Wetter.klar;
    final w = math.Random(saat * 31 + n * 7919);
    return w.nextInt(5) < 3 ? Wetter.klar : Wetter.values[1 + w.nextInt(4)];
  }

  Wetter get wetter => wetterIn(nacht);

  static (String, String) strecke(String a, String b) => a.compareTo(b) < 0 ? (a, b) : (b, a);

  /// Verschneite Strecken: je Nacht ein paar, und nie so, dass eine Stadt ganz abgeschnitten ist.
  Set<(String, String)> schneeIn(int n) {
    if (wetterIn(n) != Wetter.schnee) return const {};
    final w = math.Random(saat + n * 104729), alle = [for (final (a, b, schiff) in netz.strecken) if (!schiff) (a, b)]..shuffle(w);
    final zu = <(String, String)>{}, grad = <String, int>{};
    for (final (a, b) in alle) {
      if (zu.length >= 16) break;
      if (netz.nachbarn(a).length - (grad[a] ?? 0) < 3 || netz.nachbarn(b).length - (grad[b] ?? 0) < 3) continue;
      zu.add(strecke(a, b));
      grad[a] = (grad[a] ?? 0) + 1;
      grad[b] = (grad[b] ?? 0) + 1;
    }
    return zu;
  }

  /// Fährt in Nacht [n] (oder am Tag danach) etwas von [a] nach [b]? Schranken gelten nur für die Elster.
  bool faehrt(String a, String b, {required bool fuerElster}) {
    if (!netz.verbunden(a, b)) return false;
    if (wetter == Wetter.sturm && netz.uebersWasser(a, b)) return false;
    if (schneeIn(nacht).contains(strecke(a, b))) return false;
    return !fuerElster || !schranken.contains(strecke(a, b));
  }

  List<String> fluchtwege(String von) => [for (final z in netz.nachbarn(von)) if (faehrt(von, z, fuerElster: true) && !steht.contains(z)) z];
  List<String> dienstwege(int f) => [for (final z in netz.nachbarn(steht[f])) if (faehrt(steht[f], z, fuerElster: false)) z];

  final _weit = <String, Map<String, int>>{};

  /// Wie viele Strecken zwei Städte auseinanderliegen, bei gutem Wetter.
  int abstand(String a, String b) => _weit.putIfAbsent(a, () {
    final aus = {a: 0}, reihe = [a];
    for (var i = 0; i < reihe.length; i++) {
      for (final n in netz.nachbarn(reihe[i])) {
        if (aus.containsKey(n)) continue;
        aus[n] = aus[reihe[i]]! + 1;
        reihe.add(n);
      }
    }
    return aus;
  })[b]!;

  /// Wo sie in der ersten Nacht zuschlagen darf: wo niemand in der Nähe ist.
  List<String> get anfaenge {
    for (final weit in const [3, 2, 1]) {
      final aus = [for (final z in ziele) if (steht.every((s) => abstand(s, z) >= weit)) z];
      if (aus.length >= 2 || weit == 1) return aus;
    }
    return ziele;
  }

  /// Wohin sie springen kann, nachdem sie fast gefasst war: nicht zu nah und nicht zu weit.
  List<String> get spruenge {
    for (final frei in const [2, 1]) {
      final aus = [for (final s in netz.lage.keys) if (abstand(ort, s) >= 1 && abstand(ort, s) <= 3 && steht.every((x) => abstand(x, s) >= frei)) s];
      if (aus.length >= 3 || frei == 1) return aus;
    }
    return const [];
  }

  /// Auf wen der Tisch gerade wartet.
  List<int> get fehlen => switch (phase) {
    Fluchtphase.elster => [elster],
    Fluchtphase.polizei => einGeraet ? [polizei.firstWhere(da, orElse: () => polizei.first)] : [for (final i in polizei) if (da(i) && !gemeldet.contains(i) && figurenVon(i).isNotEmpty) i],
    Fluchtphase.ende => const [],
  };

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  bool _stadt(Object? s) => s is String && netz.lage.containsKey(s);

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final Object? p, final int ein, final int wer, String _]:
        return !laeuft && sitzt(von) && sitze.length >= mindestens && sitze.length <= hoechstens && Fluchtplan.aus(p) != null && (ein == 0 || ein == 1) && wer >= -1 && wer < sitze.length;
      case [final String was, final int nr, ...final rest]:
        if (!laeuft || nr != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        if (i == null) return false;
        return switch ((was, phase, rest)) {
          ('flieg', Fluchtphase.elster, [final String ziel, final String ueber, final int stiehlt, final String kniff, final String extra]) => i == elster && darfFliegen(ziel, ueber: ueber, stiehlt: stiehlt == 1, kniff: kniff, extra: extra),
          ('fahr', Fluchtphase.polizei, [final int f, final String ziel, final String ueber]) => _fuehrt(i, f) && !gefahren.contains(f) && darfFahren(f, ziel, ueber),
          ('kann', Fluchtphase.polizei, [final int f, final Object? was]) => _fuehrt(i, f) && darfKoennen(f, was),
          ('fertig', Fluchtphase.polizei, []) => i != elster && !gemeldet.contains(i) && (einGeraet ? gefahren.length == steht.length : figurenVon(i).every(gefahren.contains)),
          ('ohne', Fluchtphase.polizei, []) => !fehlen.contains(i),
          _ => false,
        };
      default:
        return false;
    }
  }

  bool _fuehrt(int i, int f) => f >= 0 && f < steht.length && i != elster && (einGeraet || besitzer(f) == i) && !gemeldet.contains(i);

  /// Ob sie so fahren darf: nach [ziel], mit dem Nachtzug über [ueber], und ob sie dort zugreift.
  bool darfFliegen(String ziel, {String ueber = '', bool stiehlt = false, String kniff = '', String extra = ''}) {
    if (!_stadt(ziel)) return false;
    if (nacht == 1) return stiehlt && ueber.isEmpty && kniff.isEmpty && extra.isEmpty && anfaenge.contains(ziel);
    if (springt) return !stiehlt && ueber.isEmpty && kniff.isEmpty && extra.isEmpty && spruenge.contains(ziel);
    final k = kniff.isEmpty ? null : Kniff.values.where((x) => x.name == kniff).firstOrNull;
    if (kniff.isNotEmpty && (k == null || !kniffe.contains(k))) return false;
    if (stiehlt && !ziele.contains(ziel)) return false;
    if (k == Kniff.untertauchen) return ziel == ort && ueber.isEmpty && !stiehlt && extra.isEmpty;
    if (ueber.isEmpty ? !fluchtwege(ort).contains(ziel) : karten < 1 || ziel == ort || !fluchtwege(ort).contains(ueber) || !fluchtwege(ueber).contains(ziel)) return false;
    return switch (k) {
      Kniff.taube => !stiehlt && ziele.contains(extra) && netz.verbunden(ziel, extra) && !steht.contains(extra),
      Kniff.feder => _stadt(extra) && extra != ziel && !steht.contains(extra),
      Kniff.zeitung => stiehlt && extra.isEmpty,
      Kniff.fahrkarte => ueber.isEmpty && extra.isEmpty,
      _ => extra.isEmpty,
    };
  }

  bool darfFahren(int f, String ziel, String ueber) {
    if (!_stadt(ziel)) return false;
    if (ueber.isEmpty) return ziel == steht[f] || dienstwege(f).contains(ziel);
    return figur(f) == Figur.lok && _kannNoch(f) && nacht > 1 && dienstwege(f).contains(ueber) && netz.verbunden(ueber, ziel) && faehrt(ueber, ziel, fuerElster: false) && ziel != steht[f];
  }

  /// Ist sie eben erst entwischt, gibt es bis zum nächsten Morgen nichts mehr zu fragen.
  bool _kannNoch(int f) => vorrat[f] > 0 && !gekonnt.contains(f) && !springt;

  bool darfKoennen(int f, Object? was) {
    if (!_kannNoch(f)) return false;
    return switch (figur(f)) {
      Figur.lok => false,
      Figur.schranke => switch (was) { [final String a, final String b] => _stadt(a) && _stadt(b) && netz.verbunden(a, b) && !schranken.contains(strecke(a, b)), _ => false },
      Figur.telegraf => _stadt(was) && !steht.contains(was),
      // Der Dackel braucht eine Spur.
      Figur.dackel => was == '' && _zuletztIn(steht[f]) != null,
      Figur.fernrohr || Figur.blatt => was == '',
    };
  }

  /// In welcher Nacht sie zuletzt in [stadt] war. Eine falsche Feder zählt auch.
  int? _zuletztIn(String stadt) {
    if (_feder == stadt) return nacht - 1;
    for (final t in weg.reversed) {
      // Verkleidet fällt sie heute niemandem auf.
      if (t.ort == stadt && !(_maske && t.nacht == nacht)) return t.nacht;
    }
    return null;
  }

  @override
  bool wende(Zug z) {
    if (!darf(z)) return false;
    switch (z.was) {
      case ['sitz', ...final wer]:
        sitze = [for (final x in wer) _sitz(x)!];
        if (laeuft && phase == Fluchtphase.polizei && !ruht) _schau();
      case ['los', final int zahl, final Object? p, final int ein, final int wer, final String f]:
        _beginne(zahl, Fluchtplan.aus(p)!, ein == 1, wer, f);
      case ['flieg', _, final String ziel, final String ueber, final int stiehlt, final String kniff, final String extra]:
        _fliege(ziel, ueber, stiehlt == 1, kniff.isEmpty ? null : Kniff.values.byName(kniff), extra);
      case ['fahr', _, final int f, final String ziel, final String ueber]:
        _fahre(f, ziel, ueber);
      case ['kann', _, final int f, final Object? was]:
        _kann(f, was);
      case ['fertig', _]:
        gemeldet.add(platz(z.von)!);
        einGeraet ? _abend() : _schau();
      case ['ohne', _]:
        _abend();
    }
    return true;
  }

  // --- Ablauf --------------------------------------------------------------------

  void _beginne(int zahl, Fluchtplan p, bool ein, int wer, String f) {
    andereFassung = f != fassung;
    leute = [...sitze];
    saat = zahl;
    plan = p;
    einGeraet = ein;
    spiel++;
    ausgang = null;
    final w = math.Random(zahl);
    elster = wer < 0 ? w.nextInt(leute.length) : wer;
    kniffe = ([...Kniff.values]..shuffle(w)).take(p.kniffe).toList()..sort((a, b) => a.index - b.index);
    vorrat = [for (final _ in p.figuren) 2];
    karten = p.karten;
    entwischt = p.entwischt;
    springt = false;
    _maske = false;
    // Die Polizei fängt verteilt an, damit sie nicht auf einem Haufen steht.
    final staedte = netz.lage.keys.toList()..shuffle(w);
    steht = [];
    for (final s in staedte) {
      if (steht.length == p.figuren.length) break;
      if (netz.nachbarn(s).length >= 4 && steht.every((x) => abstand(x, s) >= 3)) steht.add(s);
    }
    for (final s in staedte) {
      if (steht.length == p.figuren.length) break;
      if (!steht.contains(s)) steht.add(s);
    }
    ziele = [];
    // Zwei Stücke liegen immer weit genug weg, damit der erste Zug eine Wahl ist.
    for (final s in staedte) {
      if (ziele.length >= math.min(3, p.offen)) break;
      if (steht.every((x) => abstand(x, s) >= 3) && ziele.every((x) => abstand(x, s) >= 2)) ziele.add(s);
    }
    for (final weit in const [2, 1]) {
      for (final s in staedte) {
        if (ziele.length >= p.offen) break;
        if (!steht.contains(s) && !ziele.contains(s) && ziele.every((x) => abstand(x, s) >= weit)) ziele.add(s);
      }
    }
    weg = [];
    tage = [];
    aufstellung = [];
    hereingefallen = null;
    schranken = {};
    zurueck.clear();
    _feder = null;
    _spaeter = null;
    nacht = 1;
    _neu(Fluchtphase.elster);
  }

  void _neu(Fluchtphase p) {
    phase = p;
    schritt++;
    gemeldet.clear();
    gefahren = {};
    gekonnt = {};
  }

  void _fliege(String ziel, String ueber, bool stiehlt, Kniff? k, String extra) {
    final von = weg.lastOrNull?.ort;
    aufstellung.add([...steht]);
    final m = Morgen(nacht, wetter: wetter, gesperrt: {...schranken, ...schneeIn(nacht)}, besetzt: steht.toSet());
    if (von != null) {
      Fahrart art = springt ? Fahrart.sprung : k == Kniff.untertauchen ? Fahrart.nirgends : ueber.isNotEmpty ? Fahrart.nachtzug : netz.uebersWasser(von, ziel) ? Fahrart.schiff : Fahrart.bahn;
      if (k == Kniff.fahrkarte) art = art == Fahrart.schiff ? Fahrart.bahn : Fahrart.schiff;
      m.gesehen = wetter == Wetter.nebel && !springt ? null : art;
      if (wetter == Wetter.vollmond && ziel != von && !springt) m.richtung = netz.richtung(von, ziel);
    }
    kniffe = [for (final x in kniffe) if (x != k) x];
    if (ueber.isNotEmpty) karten--;
    springt = false;
    _maske = k == Kniff.maske;
    if (k == Kniff.feder) _feder = extra;
    final opfer = k == Kniff.taube ? extra : stiehlt ? ziel : null;
    weg.add((nacht: nacht, ort: ziel, ueber: ueber.isEmpty ? null : ueber, beute: opfer, kniff: k, extra: extra.isEmpty ? null : extra));
    tage.add(m);
    if (_spaeter case final s?) {
      _melde(m, s);
      _spaeter = null;
    }
    if (opfer != null) {
      ziele.remove(opfer);
      k == Kniff.zeitung ? _spaeter = opfer : _melde(m, opfer);
    }
    schranken = {};
    if (beute >= plan.beute) return _schluss(Ausgang.entkommen);
    _neu(Fluchtphase.polizei);
  }

  /// Es steht in der Zeitung. Damit niemand warten kann, bis sie von selbst kommt, liegt anderswo ein neues Stück.
  void _melde(Morgen m, String stadt) {
    m.diebstahl.add(stadt);
    final w = math.Random(saat + 65537 * (tage.length + 1)), schon = {for (final t in weg) ?t.beute}, alle = netz.lage.keys.toList()..shuffle(w);
    bool frei(String s) => !schon.contains(s) && !zurueck.contains(s) && !ziele.contains(s) && !steht.contains(s) && s != stadt;
    for (final weit in const [3, 2, 1]) {
      for (final s in alle) {
        if (frei(s) && abstand(s, stadt) >= weit && ziele.every((x) => abstand(x, s) >= math.min(2, weit)) && steht.every((x) => abstand(x, s) >= math.min(2, weit))) {
          ziele.add(s);
          return;
        }
      }
    }
  }

  void _fahre(int f, String ziel, String ueber) {
    gefahren.add(f);
    if (ueber.isNotEmpty) {
      vorrat[f]--;
      gekonnt.add(f);
      if (_komme(f, ueber)) return;
    }
    _komme(f, ziel);
  }

  /// Figur [f] kommt in [stadt] an. `true`, wenn die Elster dort war.
  bool _komme(int f, String stadt) {
    steht[f] = stadt;
    if (stadt == ort && !_maske && !springt) {
      if (entwischt == 0) {
        _schluss(Ausgang.gefasst);
        return true;
      }
      _entwische(stadt);
      return true;
    }
    _frage(Fragart.umhoeren, f, stadt);
    return false;
  }

  /// Fast. Sie lässt das letzte Stück fallen und ist weg, ehe jemand richtig hinsieht.
  void _entwische(String stadt) {
    entwischt--;
    springt = true;
    final m = tage.last..fast = stadt, letzte = weg.lastIndexWhere((t) => t.beute != null);
    if (letzte >= 0) {
      final t = weg[letzte], b = t.beute!;
      weg[letzte] = (nacht: t.nacht, ort: t.ort, ueber: t.ueber, beute: null, kniff: t.kniff, extra: t.extra);
      m.fallen = b;
      if (_spaeter == b) _spaeter = null;
      zurueck.add(b);
    }
  }

  void _frage(Fragart art, int f, String stadt) {
    if (springt) return;
    final wann = _zuletztIn(stadt);
    tage.last.auskuenfte.add((art: art, figur: f, stadt: stadt, vor: wann == null ? null : nacht - wann, wohin: null, ja: wann == nacht ? true : null));
    if (_feder == stadt) {
      _feder = null;
      hereingefallen = f;
    }
  }

  void _kann(int f, Object? was) {
    vorrat[f]--;
    gekonnt.add(f);
    final hier = steht[f], buch = tage.last.auskuenfte;
    switch (figur(f)) {
      case Figur.schranke:
        final [String a, String b] = was! as List;
        schranken.add(strecke(a, b));
      case Figur.telegraf:
        _frage(Fragart.telegramm, f, was! as String);
      case Figur.dackel:
        final n = _zuletztIn(hier)!, danach = weg.where((t) => t.nacht > n && t.ort != hier).firstOrNull;
        // Vor einer falschen Feder schnuppert er nur verlegen.
        buch.add((art: Fragart.dackel, figur: f, stadt: hier, vor: null, wohin: _feder == hier || danach == null ? null : danach.ueber ?? danach.ort, ja: null));
      case Figur.fernrohr:
        buch.add((art: Fragart.fernrohr, figur: f, stadt: hier, vor: null, wohin: null, ja: abstand(hier, ort) <= 2));
      case Figur.blatt:
        buch.add((art: Fragart.blatt, figur: f, stadt: hier, vor: null, wohin: null, ja: netz.lage[ort]!.y < netz.lage[hier]!.y));
      case Figur.lok:
    }
  }

  void _schau() {
    if (fehlen.isEmpty) _abend();
  }

  void _abend() {
    if (nacht >= plan.naechte) return _schluss(Ausgang.verstrichen);
    nacht++;
    if (!springt && fluchtwege(ort).isEmpty && !kniffe.contains(Kniff.untertauchen)) return _schluss(Ausgang.umstellt);
    _neu(Fluchtphase.elster);
  }

  /// Wie viele Kilometer sie gefahren ist.
  int get kilometer {
    var km = 0.0;
    for (var i = 1; i < weg.length; i++) {
      final halte = [weg[i - 1].ort, ?weg[i].ueber, weg[i].ort];
      for (var k = 0; k + 1 < halte.length; k++) {
        km += netz.entfernung(halte[k], halte[k + 1]);
      }
    }
    return (km / 10).round() * 10;
  }

  /// In so vielen Nächten schlief jemand von der Polizei gleich eine Stadt weiter.
  int get knapp => [for (final (i, x) in weg.indexed) if (i + 1 < aufstellung.length && aufstellung[i + 1].any((s) => abstand(s, x.ort) == 1)) i].length;

  /// Ein bis drei Sterne für die Seite, die gewonnen hat; null, wenn die andere gewann.
  int sterneFuer({required bool elster}) {
    if (laeuft || elster != elsterSiegt) return 0;
    if (elster) return 1 + (entwischt == plan.entwischt ? 1 : 0) + (kniffe.isNotEmpty || plan.kniffe == 0 || nacht + 2 <= plan.naechte ? 1 : 0);
    return (ausgang == Ausgang.verstrichen ? 1 : 2) + (beute * 2 <= plan.beute ? 1 : 0);
  }

  bool get elsterSiegt => ausgang == Ausgang.entkommen;

  void _schluss(Ausgang a) {
    ausgang = a;
    aufstellung.add([...steht]);
    for (final (i, t) in leute.indexed) {
      if ((i == elster) == elsterSiegt) siege[t.$1] = (siege[t.$1] ?? 0) + 1;
    }
    _neu(Fluchtphase.ende);
  }
}
