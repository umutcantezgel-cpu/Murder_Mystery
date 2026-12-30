import 'dart:math' as math show Random;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../vorrat.dart';

enum Spaetphase {
  /// Reihum stellt jemand eine Frage. Wer es weiß, klingelt dazwischen.
  fragen,

  /// Es gibt nichts mehr zu fragen: Wer noch nichts gesagt hat, sagt jetzt, was war.
  letzte,

  /// Herr Leise erzählt, wie es war.
  aufloesung,
  ende,
}

/// Jemand, der nachts um drei noch an der Rezeption steht.
class Spaetgast {
  Spaetgast(this.id, this.name);
  final String id, name;
  int punkte = 0;

  /// Aus dem letzten Zimmer; `null`, wer nicht dabei war.
  int? dazu;

  /// Richtige Erklärungen, und Funde aus eigenen Fragen.
  int richtige = 0, funde = 0;
}

/// Was die Regeln über ein Zimmer wissen müssen: je Frage ihr Fund (oder -1) und die Funde, ohne die niemand auf sie kommt.
typedef Zimmerregel = ({List<int> fund, List<List<int>> nach, int erklaerungen});

/// „Hotel Sonderbar“ mit einem Gerät für jeden: Alle fragen denselben Portier aus, aber jede Person rät für sich.
///
/// Züge: `sitz [Kennung, Name]…`, `kennt Nummer…` (Zimmer, die jemand schon kennt), `los Zahl Zimmer Fassung`. Dann, mit der
/// Nummer des Schritts: `frag Nummer`, `bereit`, `ohne`. Weil jemand klingeln darf, während eine andere Person fragt, steht in
/// `klingel` und `tipp Erklärung` statt des Schritts die Nummer der Runde.
class Gaestetisch implements Tischregeln {
  Gaestetisch(this.zimmer, {this.imProgramm = false});
  final List<Zimmerregel> zimmer;

  /// Als Nummer im bunten Abend: genau ein Zimmer.
  final bool imProgramm;

  static const mindestens = 2, hoechstens = 10, auswahl = 3, runden = [1, 3, 5];

  static List<Zimmerregel> regeln(Hotelvorrat v) => [
    for (final z in v.zimmer) (fund: [for (final f in z.fragen) f.fund ?? -1], nach: [for (final f in z.fragen) f.nach], erklaerungen: z.falsch.length + 1),
  ];
  late final String fassung = Rng.hashString([for (final z in zimmer) '${z.fund.join('.')}/${[for (final n in z.nach) n.join()].join('.')}'].join('|')).toRadixString(36);

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Spaetphase.ende;

  List<Spaetgast> leute = const [];
  Spaetphase phase = Spaetphase.ende;
  bool andereFassung = false;

  /// Nummern der Zimmer dieser Nacht, von null an, und das wievielte gerade dran ist.
  List<int> nacht = const [];
  int runde = 0;

  /// Wer gerade fragt, und die Fragen, die ihr oder ihm dazu einfallen.
  int dran = 0;
  List<int> angebot = const [];

  /// Was in diesem Zimmer schon gefragt wurde und von wem.
  List<({int frage, int wer})> gefragt = [];
  Set<int> funde = {};

  /// Nach wie vielen Fragen jemand geklingelt hat, und welche Erklärung es wurde. Null ist die richtige.
  final Map<int, int> klingeln = {}, tipps = {};

  final Map<String, Set<int>> _kennt = {};
  final Set<int> _gehabt = {};
  final Set<String> _bereit = {};
  late int _saat;

  int get nr => nacht[runde];
  Zimmerregel get _z => zimmer[nr];
  int get zimmerzahl => nacht.length;
  bool get letztesZimmer => runde + 1 >= nacht.length;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  List<int> get anwesend => [for (final (i, t) in leute.indexed) if (sitzt(t.id)) i];
  bool get ruht => laeuft && anwesend.length < mindestens;
  bool bereit(int platz) => _bereit.contains(leute[platz].id);

  /// Was ein Klingeln nach so vielen Fragen bringt. Wer bis zum Schluss wartet, bekommt noch einen Punkt.
  static int wertNach(int fragen) => switch (fragen) { < 3 => 6, < 5 => 5, < 7 => 4, < 9 => 3, _ => 2 };
  int get wert => wertNach(gefragt.length);
  int wertVon(int platz) => switch (klingeln[platz]) { final n? => wertNach(n), null => 1 };

  bool sichtbar(int frage) => funde.containsAll(_z.nach[frage]);
  List<int> get _offen => [for (var i = 0; i < _z.fund.length; i++) if (sichtbar(i) && !gefragt.any((g) => g.frage == i)) i];

  /// Auf wen der Tisch wartet.
  List<int> get fehlen => switch (phase) {
    Spaetphase.fragen => [dran],
    Spaetphase.letzte => [for (final i in anwesend) if (!tipps.containsKey(i)) i],
    Spaetphase.aufloesung => [for (final i in anwesend) if (!bereit(i)) i],
    Spaetphase.ende => const [],
  };
  List<Spaetgast> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : (a.richtige != b.richtige ? b.richtige - a.richtige : b.funde - a.funde));

  // --- Züge ---------------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['kennt', ...final nummern]:
        final neu = {...nummern.whereType<int>()}, alt = _kennt[von];
        return neu.length == nummern.length && (alt == null || neu.length != alt.length || !alt.containsAll(neu));
      case ['los', int _, final int wieViele, String _]:
        return !laeuft && sitzt(von) && sitze.length >= mindestens && sitze.length <= hoechstens && wieViele > 0 && wieViele <= 5;
      case ['klingel', final int welches]:
        final i = platz(von);
        return laeuft && !ruht && i != null && sitzt(von) && welches == runde && phase == Spaetphase.fragen && !klingeln.containsKey(i);
      case ['tipp', final int welches, final int was]:
        final i = platz(von);
        return laeuft && !ruht && i != null && sitzt(von) && welches == runde && was >= 0 && was < _z.erklaerungen && !tipps.containsKey(i) && (phase == Spaetphase.letzte || phase == Spaetphase.fragen && klingeln.containsKey(i));
      case [final String was, final int zu, ...final rest]:
        if (!laeuft || zu != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        return switch ((was, phase, rest)) {
          ('frag', Spaetphase.fragen, [final int f]) => i == dran && angebot.contains(f),
          ('bereit', Spaetphase.aufloesung, []) => i != null && !bereit(i),
          ('ohne', _, []) => i != null && !fehlen.contains(i),
          _ => false,
        };
      default:
        return false;
    }
  }

  @override
  bool wende(Zug z) {
    if (!darf(z)) return false;
    final wer = platz(z.von);
    switch (z.was) {
      case ['sitz', ...final alle]:
        sitze = [for (final x in alle) _sitz(x)!];
      case ['kennt', ...final nummern]:
        _kennt[z.von] = {...nummern.cast<int>()};
      case ['los', final int zahl, final int wieViele, final String f]:
        andereFassung = f != fassung;
        _saat = zahl;
        leute = [for (final (id, name) in sitze) Spaetgast(id, name)];
        nacht = _suche(imProgramm ? 1 : wieViele);
        runde = -1;
        _naechstesZimmer();
      case ['klingel', _]:
        klingeln[wer!] = gefragt.length;
        // Wer es weiß, fragt nicht mehr.
        if (wer == dran || _frager.isEmpty) _naechste();
      case ['tipp', _, final int was]:
        tipps[wer!] = was;
      case ['frag', _, final int f]:
        gefragt = [...gefragt, (frage: f, wer: wer!)];
        if (_z.fund[f] case final neu when neu >= 0 && !funde.contains(neu)) {
          funde = {...funde, neu};
          leute[wer]
            ..funde += 1
            ..punkte += 1
            ..dazu = (leute[wer].dazu ?? 0) + 1;
        }
        _naechste();
      case ['bereit', _]:
        _bereit.add(z.von);
      case ['ohne', _]:
        switch (phase) {
          case Spaetphase.fragen:
            _naechste();
          case Spaetphase.letzte:
            _loeseAuf();
          case Spaetphase.aufloesung:
            _naechstesZimmer();
          case Spaetphase.ende:
        }
    }
    _schau();
    return true;
  }

  math.Random _wuerfel(int wofuer) => RngRandom(Rng(_saat + wofuer));

  void _geh(Spaetphase wohin) {
    phase = wohin;
    schritt++;
    _bereit.clear();
  }

  /// Zuerst Zimmer, die hier niemand kennt. Der letzte Schlüssel gehört zu Herrn Leises eigener Geschichte und bleibt am Brett.
  List<int> _suche(int wieViele) {
    final da = [for (final (id, _) in sitze) ?_kennt[id]], alle = [for (var i = 0; i < zimmer.length - 1; i++) i]..shuffle(_wuerfel(0));
    int kennen(int i) => (_gehabt.contains(i) ? hoechstens + 1 : 0) + da.where((k) => k.contains(i)).length;
    final nach = [for (var n = 0; n <= 2 * hoechstens + 1; n++) ...alle.where((i) => kennen(i) == n)];
    return nach.take(wieViele).toList();
  }

  void _naechstesZimmer() {
    for (final (id, name) in sitze) {
      // Wer erst später kam, macht ab jetzt mit.
      if (platz(id) == null && leute.length < hoechstens) leute = [...leute, Spaetgast(id, name)];
    }
    if (runde + 1 >= nacht.length) return _geh(Spaetphase.ende);
    runde++;
    _gehabt.add(nr);
    gefragt = [];
    funde = {};
    klingeln.clear();
    tipps.clear();
    for (final t in leute) {
      t.dazu = null;
    }
    // Jede Nacht fängt jemand anderes an.
    dran = (_saat + runde - 1) % leute.length;
    _naechste();
  }

  /// Alle, die noch fragen, von der Person nach [dran] an.
  List<int> get _frager => [for (var k = 1; k <= leute.length; k++) (dran + k) % leute.length].where((i) => sitzt(leute[i].id) && !klingeln.containsKey(i)).toList();

  void _naechste() {
    final wer = _frager, offen = _offen;
    if (wer.isEmpty || offen.isEmpty) return _geh(Spaetphase.letzte);
    dran = wer.first;
    final z = _wuerfel(7919 * (runde + 1) + 104729 * gefragt.length + dran);
    offen.shuffle(z);
    // Eine davon bringt etwas ans Licht, aber welche, steht nicht dabei.
    final gut = offen.where((f) => _z.fund[f] >= 0 && !funde.contains(_z.fund[f])).firstOrNull;
    angebot = [?gut, ...offen.where((f) => f != gut)].take(auswahl).toList()..shuffle(z);
    _geh(Spaetphase.fragen);
  }

  void _loeseAuf() {
    for (final (i, t) in leute.indexed) {
      if (tipps[i] != 0) {
        if (sitzt(t.id)) t.dazu ??= 0;
        continue;
      }
      t
        ..richtige += 1
        ..punkte += wertVon(i)
        ..dazu = (t.dazu ?? 0) + wertVon(i);
    }
    _geh(Spaetphase.aufloesung);
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (!laeuft || ruht) return;
    switch (phase) {
      case Spaetphase.fragen:
        if (!sitzt(leute[dran].id)) _naechste();
      case Spaetphase.letzte:
        if (fehlen.isEmpty) _loeseAuf();
      case Spaetphase.aufloesung:
        if (fehlen.isEmpty) _naechstesZimmer();
      case Spaetphase.ende:
    }
  }
}
