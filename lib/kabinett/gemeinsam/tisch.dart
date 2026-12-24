import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../runde.dart' show Aufgabe;
import '../turnier.dart' as am_geraet;

enum Wettphase {
  /// Jemand sucht eine Schublade aus.
  aussuchen,

  /// Alle lösen dieselbe Aufgabe, jeder für sich.
  loesen,

  /// Wer war wie schnell?
  stand,
  ende,
}

/// Jemand, der um die Wette knobelt.
class Wettknobler {
  Wettknobler(this.id, this.name);
  final String id, name;
  int punkte = 0, sekunden = 0;

  /// Aus der letzten Runde; `null`, wer nicht dabei war.
  int? dazu;
  am_geraet.Zug? zug;

  /// So oft war jemand am schnellsten, so oft ohne Hilfe fertig.
  int siege = 0, sauber = 0;
}

/// Um die Wette knobeln, jeder am eigenen Gerät: Wer hinten liegt, sucht eine Schublade aus, dann lösen alle dieselbe
/// Aufgabe daraus. Jedes Gerät misst selbst, wie lange es gedauert hat, eine langsame Leitung kostet also nichts.
///
/// Züge: `sitz [Kennung, Name]…`, `los Zahl Runden Stufe Streiche Fassung [Wer zuerst aussucht]`, und dann, immer mit der Nummer des Schritts:
/// `lade Nummer`, `geloest Güte Sekunden` (Güte null heißt aufgegeben), `fertig` und `ohne` (nicht länger warten).
class Wetttisch implements Tischregeln {
  Wetttisch({required List<String> frische}) : arten = [for (final a in frische) if (!ungeeignet.contains(a)) a];

  /// Hier dauert eine Aufgabe zu lange, die Uhr sagt nichts aus, oder man muss hinhören, während alle anderen auch gerade klopfen.
  static const ungeeignet = {'auswahl', 'tischordnung', 'stille', 'klavier', 'klopfen', 'schritte'};
  static const mindestens = 2, hoechstens = 8, wahl = 3;

  final List<String> arten;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Wettphase.ende;

  List<Wettknobler> leute = const [];
  Wettphase phase = Wettphase.ende;
  int runde = 0, runden = 5, stufe = 1;

  /// Dürfen Fertige den anderen einen Streich spielen?
  bool streiche = true;
  bool andereFassung = false;

  /// Drei Schubladen, aus denen [waehlt] eine aussucht.
  List<String> auswahl = const [];
  late String waehlt;
  late Aufgabe aufgabe;
  final Set<String> _dran = {}, _fertig = {};
  final List<String> _gewaehlt = [];
  late Rng _r;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  bool fertig(String wer) => _fertig.contains(wer);

  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  Iterable<int> get _da => [for (final (i, t) in leute.indexed) if (sitzt(t.id)) i];
  bool get ruht => laeuft && _da.length < mindestens;

  /// Auf wen der Tisch gerade wartet.
  List<int> get fehlen => switch (phase) {
    Wettphase.aussuchen => [platz(waehlt)!],
    Wettphase.loesen => [for (final i in _da) if (leute[i].zug == null) i],
    Wettphase.stand => [for (final i in _da) if (!fertig(leute[i].id)) i],
    Wettphase.ende => const [],
  };

  /// Hat schon jemand die Lösung? Dann läuft für die anderen die Zeit.
  bool get gefunden => phase == Wettphase.loesen && leute.any((t) => (t.zug?.guete ?? 0) > 0);

  /// So viele Sekunden bleiben den anderen, sobald jemand fertig ist.
  int get frist => switch (stufe) { 1 => 60, 3 => 90, _ => 120 };

  /// Die Besten zuerst. Bei gleich vielen Punkten zählt die Zeit.
  List<Wettknobler> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : a.sekunden - b.sekunden);

  /// Weiter vorn auf der Schiene kann niemand landen.
  int get hoechstpunkte => runden * 5;

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  /// Woran zwei Geräte merken, dass sie dieselben Aufgaben bauen.
  String get fassung => '${arten.length}.${Rng.hashString(arten.join(' ')) % 9973}';

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int wieViele, final int schwer, bool _, String _, ...final zuerst]:
        return zuerst.every((x) => x is String && sitzt(x)) && !laeuft && sitzt(von) && sitze.length >= mindestens && sitze.length <= hoechstens && wieViele > 0 && wieViele < 20 && schwer > 0 && schwer <= 5;
      case [final String was, final int nr, ...final rest]:
        if (!laeuft || nr != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        return switch ((was, phase, rest)) {
          ('lade', Wettphase.aussuchen, [final int welche]) => von == waehlt && welche >= 0 && welche < auswahl.length,
          ('geloest', Wettphase.loesen, [final int guete, final int sekunden]) => i != null && leute[i].zug == null && guete >= 0 && guete <= 3 && sekunden > 0,
          ('fertig', Wettphase.stand, []) => i != null && !fertig(von),
          // Wer selbst noch gebraucht wird, kann nicht über die anderen hinweggehen.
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
    switch (z.was) {
      case ['sitz', ...final wer]:
        sitze = [for (final x in wer) _sitz(x)!];
        // Wer dazukommt, knobelt sofort mit.
        if (laeuft) leute = [...leute, for (final (id, name) in sitze) if (platz(id) == null && leute.length < hoechstens) Wettknobler(id, name)];
      case ['los', final int saat, final int wieViele, final int schwer, final bool mitStreichen, final String derAnderen, ...final zuerst]:
        andereFassung = derAnderen != fassung;
        _r = Rng(saat);
        runden = wieViele;
        stufe = schwer;
        streiche = mitStreichen;
        leute = [for (final (id, name) in sitze) Wettknobler(id, name)];
        _dran.clear();
        _gewaehlt.clear();
        runde = 0;
        _lege();
        if (zuerst.firstOrNull case final String wer) waehlt = wer;
      case ['lade', _, final int welche]:
        _oeffne(welche);
      case ['geloest', _, final int guete, final int sekunden]:
        leute[platz(z.von)!].zug = (guete: guete, sekunden: sekunden);
      case ['fertig', _]:
        _fertig.add(z.von);
      case ['ohne', _]:
        switch (phase) {
          case Wettphase.aussuchen:
            _oeffne(0);
          case Wettphase.loesen:
            _werte();
          case Wettphase.stand:
            _weiter();
          case Wettphase.ende:
        }
    }
    _schau();
    return true;
  }

  void _geh(Wettphase wohin) {
    phase = wohin;
    schritt++;
    _fertig.clear();
  }

  /// Drei Schubladen, die noch nicht dran waren. Aussuchen darf, wer hinten liegt, bei Gleichstand, wer es länger nicht durfte.
  void _lege() {
    var frei = [for (final a in arten) if (!_dran.contains(a)) a];
    if (frei.length < wahl) {
      _dran.clear();
      frei = [...arten];
    }
    _r.shuffle(frei);
    auswahl = frei.take(wahl).toList();
    _bestimme();
    _geh(Wettphase.aussuchen);
  }

  void _bestimme() {
    final da = [for (final i in _da) leute[i]];
    if (da.isEmpty) return;
    final wenigste = da.map((t) => t.punkte).reduce(math.min), hinten = [for (final t in da) if (t.punkte == wenigste) t.id];
    waehlt = (hinten..sort((a, b) => _gewaehlt.lastIndexOf(a).compareTo(_gewaehlt.lastIndexOf(b)))).first;
  }

  void _oeffne(int welche) {
    final art = auswahl[welche];
    _dran.add(art);
    _gewaehlt.add(waehlt);
    aufgabe = (art: art, stufe: stufe, saat: _r.nextInt(1 << 30));
    for (final t in leute) {
      t
        ..zug = null
        ..dazu = null;
    }
    _geh(Wettphase.loesen);
  }

  /// Dieselbe Rechnung wie beim Turnier an einem Gerät: Stempel, dazu zwei Punkte für die Schnellsten und einer für die Zweiten.
  void _werte() {
    final dabei = [for (final t in leute) if (t.zug != null) t], punkte = am_geraet.Turnier.rechne([for (final t in dabei) t.zug!]);
    final beste = [for (final t in dabei) if (t.zug!.guete > 0) t.zug!.sekunden].fold<int?>(null, (a, b) => a == null ? b : math.min(a, b));
    for (final (i, t) in dabei.indexed) {
      t
        ..dazu = punkte[i]
        ..punkte += punkte[i]
        ..sekunden += t.zug!.sekunden;
      if (t.zug!.guete > 0 && t.zug!.sekunden == beste) t.siege++;
      if (t.zug!.guete == 3) t.sauber++;
    }
    _geh(Wettphase.stand);
  }

  void _weiter() => ++runde >= runden ? _geh(Wettphase.ende) : _lege();

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (!laeuft || ruht) return;
    switch (phase) {
      case Wettphase.aussuchen when !sitzt(waehlt):
        _bestimme();
      case Wettphase.loesen when fehlen.isEmpty:
        _werte();
      case Wettphase.stand when fehlen.isEmpty:
        _weiter();
      default:
    }
  }
}
