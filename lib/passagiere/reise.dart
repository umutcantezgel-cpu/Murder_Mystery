import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import 'aussage.dart';
import 'beruf.dart';
import 'tisch.dart';

/// Womit einem geholfen ist: Das kann jemand aus der Mannschaft, oder es liegt am Kiosk.
enum Hilfe {
  tasche(zeigt: 1, ruht: 3, preis: 8),
  nachreden(zeigt: 1, preis: 4),
  gleich(zeigt: 2, preis: 5),
  dreier(zeigt: 3, preis: 5),
  ehrlicher(ruht: 2, preis: 6),
  verwirrt(preis: 4),
  luegenzahl(preis: 4),
  schutz(ruht: 2, preis: 5),
  trinkgeld(preis: 0),
  geduld(preis: 7);

  const Hilfe({this.zeigt = 0, this.ruht = 1, required this.preis});

  /// Auf so viele Leute zeigt man dafür.
  final int zeigt;

  /// An jedem wievielten Abend jemand aus der Mannschaft das macht.
  final int ruht;

  /// Was es am Kiosk kostet, null, wenn es das dort nicht gibt.
  final int preis;

  /// Geschieht von selbst, dafür gibt es am Tisch keinen Knopf.
  bool get still => this == trinkgeld || this == geduld || this == schutz;
}

enum Stationsart { kiosk, begegnung, kombuese, insel, kaffee, post }

/// Was der Abend mit den Leuten macht.
enum Wetter { klar, sturm, nebel, dunkel, masken }

enum Route {
  donau([6, 6, 7]),
  mittelmeer([6, 7, 7, 8, 8]),
  atlantik([7, 7, 8, 8, 9, 9, 10]),
  welt([7, 7, 8, 8, 9, 9, 9, 10, 10, 10, 11, 11]);

  const Route(this.plaetze);

  /// Je Abend die Zahl der Leute.
  final List<int> plaetze;
  int get abende => plaetze.length;
}

/// Eine Stelle auf der Seekarte: was es am Tag gibt und wie das Wetter am Abend wird.
typedef Halt = ({Stationsart art, Wetter wetter});

/// Der Stand am Tisch, ohne den Tisch selbst: Der wird aus dem Los wieder ausgerechnet.
class Tischstand {
  Tischstand({this.nichtAmTisch = const [], Set<int>? gehoert, Map<int, Zeichen>? zeichen, Set<int>? mitKarte, Set<int>? ohneKarte, List<Zusatz>? dazu, Set<Hilfe>? benutzt, this.schutz = 0, this.falsch = 0, this.tipps = 0, List<Notiz>? notizen})
    : gehoert = gehoert ?? {},
      zeichen = zeichen ?? {},
      mitKarte = mitKarte ?? {},
      ohneKarte = ohneKarte ?? {},
      dazu = dazu ?? [],
      benutzt = benutzt ?? {},
      notizen = notizen ?? [];

  factory Tischstand.aus(Map j) => Tischstand(
    nichtAmTisch: [...?(j['nicht'] as List?)?.cast<int>()],
    gehoert: _zahlen(j['gehoert']),
    zeichen: {for (final e in (j['zeichen'] as Map? ?? const {}).entries) int.parse('${e.key}'): Zeichen.values[e.value as int]},
    mitKarte: _zahlen(j['mit']),
    ohneKarte: _zahlen(j['ohne']),
    dazu: [for (final a in (j['dazu'] as List? ?? const []).cast<Map>()) (satz: Aussage.aus(a), als: Beruf.values.byName(a['als'] as String))],
    benutzt: {for (final x in j['benutzt'] as List? ?? const []) Hilfe.values.byName(x as String)},
    schutz: j['schutz'] as int? ?? 0,
    falsch: j['falsch'] as int? ?? 0,
    tipps: j['tipps'] as int? ?? 0,
    notizen: [for (final x in (j['notizen'] as List? ?? const []).cast<Map>()) (hilfe: Hilfe.values.byName(x['h'] as String), plaetze: (x['p'] as List).cast<int>(), zahl: x['z'] as int)],
  );

  static Set<int> _zahlen(Object? v) => {if (v is List) ...v.whereType<int>()};

  /// Wer beim Auslosen schon in der Mannschaft war und darum nicht mit am Tisch sitzt.
  final List<int> nichtAmTisch;

  /// Mit wem man schon geredet hat.
  final Set<int> gehoert;

  /// Was man selbst an den Platz geschrieben hat.
  final Map<int, Zeichen> zeichen;

  /// Wessen Karte man kennt, und wer gefunden ist.
  final Set<int> mitKarte, ohneKarte;

  /// Was jemand noch dazu gesagt hat, auf Nachfrage oder weil man die Leute dafür ausgesucht hat.
  final List<Zusatz> dazu;
  final Set<Hilfe> benutzt;

  /// So viele falsche Fragen kosten heute nichts.
  int schutz;
  int falsch, tipps;

  final List<Notiz> notizen;

  Map<String, Object?> toJson() => {
    if (nichtAmTisch.isNotEmpty) 'nicht': nichtAmTisch,
    'gehoert': [...gehoert],
    if (zeichen.isNotEmpty) 'zeichen': {for (final e in zeichen.entries) '${e.key}': e.value.index},
    if (mitKarte.isNotEmpty) 'mit': [...mitKarte],
    if (ohneKarte.isNotEmpty) 'ohne': [...ohneKarte],
    if (dazu.isNotEmpty) 'dazu': [for (final a in dazu) {...a.satz.toJson(), 'als': a.als.name}],
    if (benutzt.isNotEmpty) 'benutzt': [for (final h in benutzt) h.name],
    'schutz': schutz,
    'falsch': falsch,
    'tipps': tipps,
    if (notizen.isNotEmpty) 'notizen': [for (final x in notizen) {'h': x.hilfe.name, 'p': x.plaetze, 'z': x.zahl}],
  };
}

/// Ein Satz, der später dazukam, und der Beruf, aus dem heraus er gesagt ist.
typedef Zusatz = ({Aussage satz, Beruf als});

enum Zeichen { karte, ohne, fraglich }

/// Was die Mannschaft oder eine Sache vom Kiosk herausgefunden hat. Das stimmt immer.
typedef Notiz = ({Hilfe hilfe, List<int> plaetze, int zahl});

/// Eine Überfahrt vom Ablegen bis zum letzten Hafen.
class Reise {
  Reise({required this.saat, required this.route, required this.wind, required this.berufe}) : geduld = math.max(1, 4 - (wind >= 1 ? 1 : 0) - (wind >= 7 ? 1 : 0));

  Reise._(this.saat, this.route, this.wind, this.berufe, this.geduld);

  factory Reise.aus(Map j) {
    final r = Reise._(j['saat'] as int, Route.values.byName(j['route'] as String), j['wind'] as int, j['berufe'] as int, j['geduld'] as int)
      ..tag = j['tag'] as int
      ..knoepfe = j['knoepfe'] as int
      ..wo = j['wo'] as int?
      ..phase = Phase.values.byName(j['phase'] as String)
      ..getan = j['getan'] as int?;
    r.mannschaft.addAll((j['mannschaft'] as List).cast<int>());
    r.zuletzt.addAll({for (final e in (j['zuletzt'] as Map).entries) int.parse('${e.key}'): e.value as int});
    r.sachen.addAll([for (final x in j['sachen'] as List) Hilfe.values.byName(x as String)]);
    r.weg.addAll((j['weg'] as List).cast<int>());
    r.gefunden.addAll((j['gefunden'] as List).cast<int>());
    if (j['tisch'] case final Map t) r.tisch = Tischstand.aus(t);
    return r;
  }

  final int saat, wind;
  final Route route;

  /// So viele Berufe kennt man, seit dem Ablegen kommt keiner dazu.
  final int berufe;

  /// Was die Kapitänin noch mitmacht. Bei null ist die Überfahrt vorbei.
  int geduld;
  static const meisteGeduld = 5;

  /// Trinkgeld. Gezahlt wird in Knöpfen.
  int knoepfe = 3;

  /// Beginnt bei null.
  int tag = 0;

  /// Die Stelle, die man für diesen Tag ausgesucht hat.
  int? wo;
  Phase phase = Phase.karte;

  /// Was man an der Stelle dieses Tages gemacht hat, null, solange noch nichts.
  int? getan;

  /// Nummern aus der Kartei, höchstens [kojen].
  final List<int> mannschaft = [];

  /// An welchem Abend jemand zuletzt geholfen hat.
  final Map<int, int> zuletzt = {};
  final List<Hilfe> sachen = [];
  static const meisteSachen = 4;

  /// Welche Stelle man an welchem Tag angesteuert hat.
  final List<int> weg = [];

  /// Alle, die man auf dieser Überfahrt gefunden hat.
  final List<int> gefunden = [];
  Tischstand? tisch;

  int get kojen => wind >= 6 ? 2 : 3;
  bool get letzterAbend => tag == route.abende - 1;
  bool get angekommen => tag >= route.abende;

  math.Random _wuerfel(String wofuer) => RngRandom(Rng(Rng.hashString('passagiere $saat $wofuer')));

  /// Die Seekarte: je Tag zwei oder drei Stellen, von oben nach unten.
  late final List<List<Halt>> karte = _zeichne();

  List<List<Halt>> _zeichne() {
    final w = _wuerfel('karte'), alle = <List<Halt>>[];
    for (var t = 0; t < route.abende; t++) {
      final letzter = t == route.abende - 1, wieviele = t == 0 || letzter ? 2 : 2 + w.nextInt(2);
      final arten = [Stationsart.begegnung, Stationsart.begegnung, Stationsart.kiosk, Stationsart.kombuese, Stationsart.insel, Stationsart.kaffee, Stationsart.post]..shuffle(w);
      // Der erste Tag fängt freundlich an, vor dem letzten Abend kommt man immer noch einmal in die Kombüse.
      if (t == 0) arten.insertAll(0, [Stationsart.begegnung, Stationsart.kaffee]);
      if (letzter) arten.insertAll(0, [Stationsart.kombuese, Stationsart.kiosk]);
      final genommen = <Stationsart>[];
      for (final a in arten) {
        if (!genommen.contains(a) && genommen.length < wieviele) genommen.add(a);
      }
      alle.add([
        for (final (i, a) in genommen.indexed)
          (art: a, wetter: t == 0 || letzter ? Wetter.klar : (i == 0 && wind < 4 ? Wetter.klar : _wetter(w, t))),
      ]);
    }
    return alle;
  }

  Wetter _wetter(math.Random w, int t) {
    if (wind >= 8 && t.isOdd) return Wetter.dunkel;
    if (w.nextDouble() > (wind >= 4 ? 0.85 : 0.6)) return Wetter.klar;
    final geht = [Wetter.sturm, Wetter.sturm, Wetter.nebel, if (route.index > 0) Wetter.dunkel, if (route.index > 1) Wetter.masken];
    return geht[w.nextInt(geht.length)];
  }

  /// Wohin man von der letzten Stelle kommt: auf gleicher Höhe oder eine daneben.
  List<int> get moeglich {
    final hier = karte[tag];
    if (weg.isEmpty) return [for (var i = 0; i < hier.length; i++) i];
    return naechste(tag - 1, weg.last);
  }

  List<int> naechste(int t, int stelle) {
    final von = karte[t].length, nach = karte[t + 1].length;
    final hoehe = (stelle + 0.5) / von;
    final alle = [for (var i = 0; i < nach; i++) if (((i + 0.5) / nach - hoehe).abs() < 0.42) i];
    return alle.isEmpty ? [(hoehe * nach).floor().clamp(0, nach - 1)] : alle;
  }

  Halt get halt => karte[tag][wo!];

  /// Was heute Abend auf den Tisch kommt.
  Vorgabe get vorgabe {
    final w = _wuerfel('abend $tag'), wetter = halt.wetter, spaet = tag >= route.abende / 2;
    var n = route.plaetze[tag] + (wind >= 2 && tag >= 2 ? 1 : 0);
    n = math.min(n, math.min(12, berufe));
    var wieviele = n <= 6 ? 1 : (n <= 8 ? 2 : (n <= 11 ? 3 : 4));
    if (wind >= 9 && spaet) wieviele = math.min(wieviele + 1, math.max(1, n ~/ 3));
    final tricks = <Trick>[];
    if (letzterAbend && route != Route.donau) {
      final grosse = [[Trick.zwilling, Trick.zwilling], [Trick.baron], [Trick.diva]]..shuffle(w);
      tricks.addAll(grosse.first);
      if (wind >= 12) tricks.addAll(grosse[1]);
    }
    final geht = [Trick.schwindler, Trick.nachahmer, if (route.index > 0 && tag > 0) Trick.fluesterer, if (wind >= 5 || route == Route.welt && spaet) Trick.treuherz];
    while (tricks.length < wieviele) {
      final neu = tricks.isEmpty ? Trick.schwindler : geht[w.nextInt(geht.length)];
      // Von allem außer dem gewöhnlichen Schwindeln höchstens eins.
      if (neu == Trick.schwindler || !tricks.contains(neu)) tricks.add(neu);
    }
    final liste = _berufsliste(w, n, tricks);
    return Vorgabe(plaetze: n, tricks: tricks, berufe: liste, seekrank: wetter == Wetter.sturm ? 1 : 0, stumme: wetter == Wetter.nebel ? 1 : 0, vielleicht: wetter == Wetter.masken && tricks.length > 1 && !tricks.last.gross);
  }

  List<Beruf> _berufsliste(math.Random w, int n, List<Trick> tricks) {
    final bekannt = [for (final b in Beruf.values.take(berufe)) if (!(b == Beruf.lehrer && tricks.length < 2)) b]..shuffle(w);
    return bekannt.take(math.max(n, math.min(bekannt.length, n + 2))).toList();
  }

  int get tischsaat => Rng.hashString('passagiere $saat tisch $tag');
  int get kaffeesaat => Rng.hashString('passagiere $saat kaffee $tag');

  /// So viele Gespräche gehen, bevor das Licht ausgeht.
  int? get gespraeche => halt.wetter == Wetter.dunkel ? vorgabe.plaetze - 2 : null;

  /// Zieht für diesen Tag eins von [n], immer dasselbe.
  int los(String wofuer, int n) => _wuerfel('$wofuer $tag').nextInt(n);

  /// Was am Kiosk oder an Land ausliegt.
  List<Hilfe> auslage(String wo, int wieviele) => ([for (final h in Hilfe.values) if (h.preis > 0) h]..shuffle(_wuerfel('$wo $tag'))).take(wieviele).toList();
  int preis(Hilfe h) => h.preis + (wind >= 3 ? 1 : 0);

  /// Hilft diese Person heute Abend?
  bool bereit(int person, Hilfe kann) {
    if (wind >= 11 && tag.isOdd) return false;
    final letzt = zuletzt[person];
    return letzt == null || tag - letzt >= kann.ruht;
  }

  void nimm(Hilfe h) {
    if (h == Hilfe.geduld) {
      geduld = math.min(meisteGeduld, geduld + 1);
    } else if (sachen.length < meisteSachen) {
      sachen.add(h);
    }
  }

  void waehle(int stelle) {
    wo = stelle;
    weg.add(stelle);
    phase = Phase.station;
    getan = null;
  }

  void zuTisch() {
    tisch = Tischstand(nichtAmTisch: [...mannschaft]);
    phase = Phase.tisch;
  }

  /// Was der Abend an Trinkgeld bringt.
  ({int grund, int ungehoert, int wetter, int sauber, int mannschaft}) abrechnung(int n, Iterable<Hilfe> kann) {
    final t = tisch!;
    return (
      grund: 3,
      ungehoert: math.min(3, n - t.gehoert.length),
      wetter: halt.wetter == Wetter.klar ? 0 : 2,
      sauber: t.falsch == 0 ? 1 : 0,
      mannschaft: 2 * kann.where((h) => h == Hilfe.trinkgeld).length,
    );
  }

  /// Der Abend ist geschafft, morgen früh geht es weiter.
  void naechsterTag(int verdient, Iterable<Hilfe> kann) {
    knoepfe += verdient;
    tag++;
    wo = null;
    tisch = null;
    phase = Phase.karte;
    if (kann.contains(Hilfe.geduld) && tag % 3 == 0) geduld = math.min(meisteGeduld, geduld + 1);
  }

  Map<String, Object?> toJson() => {
    'saat': saat,
    'route': route.name,
    'wind': wind,
    'berufe': berufe,
    'geduld': geduld,
    'knoepfe': knoepfe,
    'tag': tag,
    if (wo != null) 'wo': wo,
    'phase': phase.name,
    if (getan != null) 'getan': getan,
    'mannschaft': mannschaft,
    'zuletzt': {for (final e in zuletzt.entries) '${e.key}': e.value},
    'sachen': [for (final h in sachen) h.name],
    'weg': weg,
    'gefunden': gefunden,
    if (tisch case final t?) 'tisch': t.toJson(),
  };
}

/// Wo man an einem Tag gerade ist.
enum Phase { karte, station, tisch }
