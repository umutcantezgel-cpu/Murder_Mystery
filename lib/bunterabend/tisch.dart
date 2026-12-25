import 'dart:math' as math;

import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../alibi/gemeinsam/tisch.dart';
import '../alibi/vorrat.dart';
import '../augenzeuge/gemeinsam/tisch.dart';
import '../augenzeuge/tischrunde.dart' show Vorgabenstapel;
import '../augenzeuge/vorrat.dart';
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../kabinett/gemeinsam/tisch.dart';
import '../unruh/haus.dart';
import '../unruh/hausabend.dart';
import '../unruh/tisch.dart';
import 'nummer.dart';
import 'zwischen.dart';

enum Buntphase {
  /// Der Vorhang ist zu, die nächste Nummer wird angesagt.
  ansage,

  /// Eines der großen Spiele läuft, siehe [Buntertisch.nummer].
  nummer,

  /// Eine kurze Nummer: Jede Person gibt genau eine Zahl ab.
  zwischen,
  aufloesung,

  /// Nach einer großen Nummer: wie es insgesamt steht.
  tafel,
  ende,
}

/// Jemand im bunten Abend.
class Buntgast {
  Buntgast(this.id, this.name);
  final String id, name;
  int punkte = 0;

  /// Aus der letzten Nummer; `null`, wer nicht dabei war.
  int? dazu;

  /// Gewonnene große Nummern, Punkte aus den kleinen, und wie oft jemand bei „Wer von uns?“ gemeint war.
  int siege = 0, klein = 0, stimmen = 0;
}

/// Alles, was auf jedem Gerät gleich sein muss, damit überall dasselbe Programm läuft.
class Buntvorrat {
  const Buntvorrat({required this.alibi, required this.zeugen, required this.frische, required this.fragen});
  final Alibivorrat alibi;
  final Zeugenvorrat zeugen;
  final List<String> frische;

  /// So viele Fragen gibt es für „Wer von uns?“.
  final int fragen;

  String get fassung => [Alibitisch.fassung(alibi), Zeugentisch.fassung(zeugen), Wetttisch(frische: frische).fassung, Haustisch.fassung, fragen].join('|');
}

/// Was die Person, die anfängt, schon kennt. Kommt mit dem ersten Zug für alle, damit überall dasselbe gezogen wird.
typedef Bekannt = ({List<String> alibi, List<int> zeugen, List<int> fragen});

/// „Der bunte Abend“, jeder am eigenen Gerät: ein Programm aus großen und kleinen Nummern und ein Punktestand für alles.
///
/// Züge: `sitz [Kennung, Name]…`, `los Zahl Länge Stufe [Alibi] [Zeugen] [Fragen] Fassung Sprache`, und dann, immer mit der Nummer
/// des Schritts: `bereit`, `antwort Zahl`, `ohne` (nicht länger warten). Was in einer großen Nummer geschieht, steht als
/// `n Nummer …` dazwischen und geht unverändert an deren eigene Regeln.
class Buntertisch implements Tischregeln {
  Buntertisch(this.vorrat);
  final Buntvorrat vorrat;

  static const mindestens = 2, hoechstens = 8;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Buntphase.ende;

  List<Buntgast> leute = const [];
  Buntphase phase = Buntphase.ende;
  List<Nummernart> programm = const [];
  int nr = 0, stufe = 1;
  bool andereFassung = false;

  /// Zu wenige Leute für das, was geplant war: Etwas anderes springt ein.
  bool umgestellt = false;

  /// Das laufende große Spiel und alle seine Züge, dazu, das wievielte es an diesem Abend ist.
  Tischregeln? nummer;
  List<Zug> nummernzuege = [];
  int nummernlauf = 0;

  /// Die Antworten der kurzen Nummer und wer dafür was bekommt.
  final Map<String, int> antworten = {};

  /// Wer in welcher Nummer vorn war, für den Programmzettel.
  final Map<int, List<String>> vorn = {};

  /// Was es zum Punktestand zu sagen gibt: `fuehrt`, `knapp` oder `wechsel`.
  String lage = 'fuehrt';
  String? _spitze;

  /// Welche Frage gerade gestellt wird.
  int frage = 0;

  late int _saat;

  /// In dieser Sprache schwatzt der Papagei im Haus Unruh.
  late String _sprache;
  late Vorgabenstapel _fragen;
  late List<String> _alibi;
  late List<int> _zeugen;
  final List<String> _amFenster = [];
  final Set<String> _bereit = {};

  Nummernart get art => programm[nr];
  bool get letzte => nr + 1 >= programm.length;

  /// Zufall, der nur zu dieser Nummer gehört.
  int get saat => _saat + 7919 * (nr + 1);
  Bekannt get bekannt => (alibi: _alibi, zeugen: _zeugen, fragen: _fragen.gehabt);

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  bool bereit(String wer) => _bereit.contains(wer);

  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  List<int> get _da => [for (final (i, t) in leute.indexed) if (sitzt(t.id)) i];
  bool get ruht => laeuft && _da.length < mindestens;

  /// Auf wen der Tisch gerade wartet. In einer großen Nummer weiß das nur sie selbst.
  List<int> get fehlen => switch (phase) {
    Buntphase.nummer || Buntphase.ende => const [],
    Buntphase.zwischen => [for (final i in _da) if (!antworten.containsKey(leute[i].id)) i],
    _ => [for (final i in _da) if (!bereit(leute[i].id)) i],
  };

  List<Buntgast> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : b.siege != a.siege ? b.siege - a.siege : b.klein - a.klein);

  /// Weiter vorn kann niemand landen.
  int get hoechstpunkte => programm.fold(0, (n, a) => n + (a.gross ? 5 : 4)) + 5;

  /// Wo die richtige Antwort liegt, bei den kurzen Nummern, die eine haben.
  int abstand(int antwort) => art == Nummernart.glas ? (antwort - Glas(saat).zahl).abs() : antwort.abs();

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  bool _gueltig(int antwort) => switch (art) {
    Nummernart.vonuns => antwort >= 0 && antwort < leute.length,
    Nummernart.glas => antwort >= 0 && antwort <= Glas.hoechstens,
    _ => antwort.abs() < 100000,
  };

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int wieLang, final int schwer, final List<Object?> a, final List<Object?> b, final List<Object?> c, String _, String _]:
        return !laeuft &&
            sitzt(von) &&
            sitze.length >= mindestens &&
            sitze.length <= hoechstens &&
            wieLang >= 0 &&
            wieLang < Abendlaenge.values.length &&
            schwer > 0 &&
            schwer <= 5 &&
            a.every((x) => x is String) &&
            b.every((x) => x is int) &&
            c.every((x) => x is int);
      case ['n', final int welche, ...final was]:
        return phase == Buntphase.nummer && welche == nummernlauf && was.firstOrNull != 'sitz' && was.firstOrNull != 'los' && nummer!.darf((von: von, was: was));
      case [final String was, final int zu, ...final rest]:
        if (!laeuft || zu != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        return switch ((was, phase, rest)) {
          ('bereit', Buntphase.ansage || Buntphase.aufloesung || Buntphase.tafel, []) => i != null && !bereit(von),
          ('antwort', Buntphase.zwischen, [final int x]) => i != null && !antworten.containsKey(von) && _gueltig(x),
          // Wer selbst noch gebraucht wird, kann nicht über die anderen hinweggehen.
          ('ohne', Buntphase.ansage || Buntphase.zwischen || Buntphase.aufloesung || Buntphase.tafel, []) => i != null && !fehlen.contains(i),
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
        if (laeuft) leute = [...leute, for (final (id, name) in sitze) if (platz(id) == null && leute.length < hoechstens) Buntgast(id, name)];
        if (phase == Buntphase.nummer) _innen(z);
      case ['los', final int zahl, final int wieLang, final int schwer, final List<Object?> a, final List<Object?> b, final List<Object?> c, final String derAnderen, final String sprache]:
        andereFassung = derAnderen != vorrat.fassung;
        _sprache = sprache;
        _saat = zahl;
        stufe = schwer;
        leute = [for (final (id, name) in sitze) Buntgast(id, name)];
        programm = Abendlaenge.values[wieLang].programm(leute.length, math.Random(zahl));
        _alibi = a.cast<String>();
        _zeugen = b.cast<int>();
        _fragen = Vorgabenstapel(vorrat.fragen, c.cast<int>(), math.Random(zahl));
        _amFenster.clear();
        vorn.clear();
        _spitze = null;
        nr = 0;
        _sageAn();
      case ['n', _, ...final was]:
        _innen((von: z.von, was: was));
      case ['bereit', _]:
        _bereit.add(z.von);
      case ['antwort', _, final int x]:
        antworten[z.von] = x;
      case ['ohne', _]:
        _weiter();
    }
    _schau();
    return true;
  }

  void _geh(Buntphase wohin) {
    phase = wohin;
    schritt++;
    _bereit.clear();
  }

  void _sageAn() {
    umgestellt = false;
    _geh(Buntphase.ansage);
  }

  void _weiter() {
    switch (phase) {
      case Buntphase.ansage:
        _vorhangAuf();
      case Buntphase.zwischen:
        _werteKlein();
      case Buntphase.aufloesung || Buntphase.tafel:
        if (letzte) return _geh(Buntphase.ende);
        nr++;
        _sageAn();
      default:
    }
  }

  void _vorhangAuf() {
    for (final t in leute) {
      t.dazu = null;
    }
    if (!art.gross) {
      antworten.clear();
      if (art == Nummernart.vonuns) frage = _fragen.zieh();
      return _geh(Buntphase.zwischen);
    }
    final da = [for (final i in _da) leute[i]], erste = da.first.id;
    final innen = nummer = switch (art) {
      Nummernart.zug => Zeugentisch(vorrat: vorrat.zeugen),
      Nummernart.wette => Wetttisch(frische: vorrat.frische),
      Nummernart.unruh => Hausabend(imProgramm: true),
      _ => Alibitisch(vorrat: vorrat.alibi),
    };
    nummernzuege = [];
    nummernlauf++;
    _geh(Buntphase.nummer);
    _innen((von: erste, was: ['sitz', for (final t in da) [t.id, t.name]]));
    _innen((
      von: erste,
      was: switch (innen) {
        Zeugentisch() => ['los', saat, 1, 90, _zeugen, Zeugentisch.fassung(vorrat.zeugen), _werAmFenster(da)],
        // Wer insgesamt hinten liegt, sucht die Schublade aus.
        Wetttisch() => ['los', saat, 1, stufe, true, innen.fassung, da.reduce((a, b) => b.punkte < a.punkte ? b : a).id],
        // Ab vier Leuten treten zwei Mannschaften gegeneinander an.
        Hausabend() => ['plan', 0, Bauplan.freier(const {1: 1, 3: 2}[stufe] ?? 3).kennung, saat, _sprache, Haustisch.fassung, innen.mische(zwei: da.length >= 2 * Haustisch.zuZweit, saat: saat)],
        _ => ['los', saat, 1, [art.alibi!.name], _alibi, Alibitisch.fassung(vorrat.alibi)],
      },
    ));
  }

  /// Zwei Leute, die bisher am seltensten dran waren. Ein ganzer Reihum wäre für eine Nummer zu lang.
  List<String> _werAmFenster(List<Buntgast> da) {
    final wer = [for (final t in da) t.id]..shuffle(math.Random(saat)), oft = {for (final id in wer) id: _amFenster.where((x) => x == id).length};
    final zwei = [for (var n = 0; n <= _amFenster.length; n++) ...wer.where((id) => oft[id] == n)].take(2).toList();
    _amFenster.addAll(zwei);
    return zwei;
  }

  void _innen(Zug z) {
    if (!nummer!.wende(z)) return;
    nummernzuege.add(z);
    if (nummernzuege.length > 1 && !nummer!.laeuft) _werteGross();
  }

  void _werteGross() {
    final Map<String, int> imSpiel;
    Map<String, int>? fest;
    switch (nummer!) {
      case final Alibitisch t:
        imSpiel = {for (final p in t.spiel!.leute) p.gast: p.punkte};
        _alibi = [...t.spiel!.gehabt];
      case final Zeugentisch t:
        imSpiel = {for (final p in t.leute) p.id: p.punkte};
        _zeugen = [...t.gehabt];
      case final Wetttisch t:
        imSpiel = {for (final p in t.leute) p.id: p.punkte};
      case final Hausabend t:
        // Hier gewinnen immer mehrere zusammen, und bleibt der Schrank zu, niemand.
        fest = {for (final e in t.punkte.entries) if (platz(e.key) != null) e.key: e.value};
        imSpiel = {for (final e in fest.entries) if (t.sieger != null) e.key: e.value};
      default:
        return;
    }
    final beste = imSpiel.values.fold(0, math.max);
    // Die letzte Nummer zählt doppelt.
    _verteile({for (final e in (fest ?? platzpunkte(imSpiel)).entries) e.key: letzte ? e.value * 2 : e.value});
    vorn[nr] = [for (final e in imSpiel.entries) if (e.value == beste) e.key];
    for (final wer in vorn[nr]!) {
      leute[platz(wer)!].siege++;
    }
    final rang = rangfolge;
    lage = rang[0].punkte == rang.elementAtOrNull(1)?.punkte ? 'knapp' : (_spitze != null && _spitze != rang[0].id ? 'wechsel' : 'fuehrt');
    _spitze = rang[0].id;
    _geh(Buntphase.tafel);
  }

  void _verteile(Map<String, int> punkte) => punkte.forEach(
    (wer, p) => leute[platz(wer)!]
      ..dazu = p
      ..punkte += p,
  );

  void _werteKlein() {
    final Map<String, int> punkte;
    if (art == Nummernart.vonuns) {
      punkte = einig(antworten, (p) => leute[p].id).punkte;
      for (final p in antworten.values) {
        leute[p].stimmen++;
      }
    } else {
      punkte = naechste({for (final e in antworten.entries) e.key: abstand(e.value)}, genauZaehlt: art == Nummernart.glas);
    }
    _verteile(punkte);
    punkte.forEach((wer, p) => leute[platz(wer)!].klein += p);
    final meiste = punkte.values.fold(1, math.max);
    vorn[nr] = [for (final e in punkte.entries) if (e.value == meiste) e.key];
    _geh(Buntphase.aufloesung);
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (!laeuft || ruht) return;
    if (art.alibi != null && _da.length < 3 && (phase == Buntphase.ansage || phase == Buntphase.nummer)) {
      // Das Schwindeln lohnt sich nicht mehr. Die Nummer davor soll nicht gleich noch einmal kommen.
      programm = [...programm]..[nr] = programm.take(nr).lastWhere((n) => n.gross, orElse: () => Nummernart.zug) == Nummernart.wette ? Nummernart.zug : Nummernart.wette;
      nummer = null;
      _sageAn();
      umgestellt = true;
      return;
    }
    if (phase != Buntphase.nummer && fehlen.isEmpty) {
      _weiter();
      _schau();
    }
  }
}
