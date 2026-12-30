import 'dart:math' as math;

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../alibi/gemeinsam/tisch.dart';
import '../alibi/vorrat.dart';
import '../augenzeuge/gemeinsam/tisch.dart';
import '../augenzeuge/gesicht.dart';
import '../augenzeuge/tischrunde.dart' show Vorgabenstapel, tischsterne;
import '../augenzeuge/vorrat.dart';
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../geruecht/tisch.dart';
import '../gesucht/gemeinsam/tisch.dart';
import '../hotel/gemeinsam/tisch.dart';
import '../kabinett/gemeinsam/tisch.dart';
import '../unruh/haus.dart';
import '../unruh/hausabend.dart';
import '../unruh/tisch.dart';
import 'applaus.dart';
import 'nummer.dart';
import 'monokel.dart';
import 'torte.dart';
import 'zwischen.dart';

enum Buntphase {
  /// Hinter dem Vorhang: Philomena erzählt, was heute fehlt.
  vorspiel,

  /// Der Vorhang ist zu, die nächste Nummer wird angesagt.
  ansage,

  /// Eines der großen Spiele läuft, siehe [Buntertisch.nummer].
  nummer,

  /// Eine kurze Nummer: Jede Person gibt genau eine Zahl ab.
  zwischen,
  aufloesung,

  /// Nach einer großen Nummer: wie es insgesamt steht.
  tafel,

  /// Hinter dem Vorhang: Jemand sieht sich an einem Ort um.
  kulisse,

  /// Was dort gefunden wurde, für alle.
  fund,

  /// Alle verdächtigen heimlich eine Person, und dann kommt heraus, wer es war.
  verdacht,
  gestaendnis,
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

/// Was die Regeln über einen Fall wissen müssen: wie viele Verdächtige und Orte er hat, und wer es war.
typedef Fallregel = ({int leute, int orte, int tat});

/// Ein Fund, wer ihn gemacht hat, und ob ihn alle gesehen haben.
typedef Fund = ({int ort, String wer, bool gezeigt});

/// Alles, was auf jedem Gerät gleich sein muss, damit überall dasselbe Programm läuft.
class Buntvorrat {
  const Buntvorrat({required this.alibi, required this.zeugen, required this.frische, required this.geruecht, required this.gesucht, required this.hotel, required this.fragen, this.faelle = const []});
  final Alibivorrat alibi;
  final Zeugenvorrat zeugen;
  final List<String> frische;

  /// Wie viele Satzteile es für „Das Gerücht“ gibt.
  final List<int> geruecht;

  /// Wie viele Vorschriften und Begriffe es für „Gesucht!“ gibt.
  final List<int> gesucht;

  /// Die Zimmer von „Hotel Sonderbar“, so weit es die Regeln angeht.
  final List<Zimmerregel> hotel;

  /// So viele Fragen gibt es für „Wer von uns?“.
  final int fragen;

  /// Die Abende der Staffel.
  final List<Fallregel> faelle;

  String get fassung => [Nummernart.values.length, Alibitisch.fassung(alibi), Zeugentisch.fassung(zeugen), Wetttisch(frische: frische).fassung, Haustisch.fassung, geruecht.join('.'), gesucht.join('.'), Gaestetisch(hotel).fassung, fragen, for (final f in faelle) '${f.leute}${f.orte}${f.tat}'].join('|');
}

/// Was die Person, die anfängt, schon kennt. Kommt mit dem ersten Zug für alle, damit überall dasselbe gezogen wird.
typedef Bekannt = ({List<String> alibi, List<int> zeugen, List<int> fragen, List<String> gesucht, List<int> hotel});

/// „Der bunte Abend“, jeder am eigenen Gerät: ein Programm aus großen und kleinen Nummern und ein Punktestand für alles.
///
/// Züge: `sitz [Kennung, Name]…`, `los Zahl Länge Stufe [Alibi] [Zeugen] [Fragen] [Gesucht] [Hotel] Fassung Sprache Folge 0|1`, und dann, immer mit
/// der Nummer des Schritts: `bereit`, `antwort Zahl`, `ohne` (nicht länger warten). Bei einem Abend der Staffel ist Folge seine
/// Nummer, sonst -1, und es kommen dazu: `schau Ort`, `zeig 0|1`, `verdacht Platz`. Die 1 am Ende sagt, dass ein einziges Gerät
/// reihum wandert. Was in einer großen Nummer geschieht, steht als `n Nummer …` dazwischen und geht unverändert an deren Regeln.
class Buntertisch implements Tischregeln {
  Buntertisch(this.vorrat);
  final Buntvorrat vorrat;

  static const mindestens = 2, hoechstens = 8;

  /// An einem gemeinsamen Gerät lohnt es sich erst zu dritt.
  static const mindestensReihum = 3;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Buntphase.ende;

  List<Buntgast> leute = const [];
  Buntphase phase = Buntphase.ende;
  List<Nummernart> programm = const [];

  /// Statt eines gewürfelten Programms, um einzelne Nummern anzusehen.
  @visibleForTesting
  static List<Nummernart>? probeprogramm;
  int nr = 0, stufe = 1;
  bool andereFassung = false;

  /// Alle sitzen vor demselben Gerät, siehe `reihum.dart`.
  bool einGeraet = false;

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

  /// Der Abend der Staffel, `null` bei einem freien Programm.
  int? folge;
  Fallregel? get fall => switch (folge) { final f? => vorrat.faelle[f], null => null };

  /// Wer gerade hinter dem Vorhang ist, und an welchem Ort.
  String? hinten;
  int? ort;
  final List<Fund> funde = [];
  final Map<String, int> verdacht = {};

  late int _saat;

  /// In dieser Sprache schwatzt der Papagei im Haus Unruh.
  late String _sprache;
  late Vorgabenstapel _fragen;
  late List<String> _alibi;
  late List<int> _zeugen;
  late List<String> _gesucht;
  late List<int> _hotel;
  final List<String> _amFenster = [];
  final Set<String> _bereit = {};

  Nummernart get art => programm[nr];
  bool get letzte => nr + 1 >= programm.length;

  /// Zufall, der nur zu dieser Nummer gehört.
  int get saat => _saat + 7919 * (nr + 1);
  Bekannt get bekannt => (alibi: _alibi, zeugen: _zeugen, fragen: _fragen.gehabt, gesucht: _gesucht, hotel: _hotel);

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
    Buntphase.kulisse => [platz(hinten!)!],
    Buntphase.verdacht => [for (final i in _da) if (!verdacht.containsKey(leute[i].id)) i],
    _ => [for (final i in _da) if (!bereit(leute[i].id)) i],
  };

  List<Buntgast> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : b.siege != a.siege ? b.siege - a.siege : b.klein - a.klein);

  /// Weiter vorn kann niemand landen.
  int get hoechstpunkte => programm.fold(0, (n, a) => n + (a.gross ? 5 : 4)) + 5 + (folge == null ? 0 : richtigPunkte + programm.length);

  /// So viel zählt der richtige Verdacht. Wer einen Fund allen zeigt, bekommt einen Punkt.
  static const richtigPunkte = 5;
  bool lagRichtig(String wer) => verdacht[wer] == fall!.tat;

  /// Wo die richtige Antwort liegt, bei den kurzen Nummern, die eine haben.
  int abstand(int antwort) => switch (art) { Nummernart.glas => (antwort - Glas(saat).zahl).abs(), Nummernart.teilen => Torte.daneben(antwort), Nummernart.monokel => Monokel.daneben(antwort), _ => antwort.abs() };

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  bool _gueltig(int antwort) => switch (art) {
    Nummernart.vonuns => antwort >= 0 && antwort < leute.length,
    Nummernart.glas => antwort >= 0 && antwort <= Glas.hoechstens,
    Nummernart.butler => Klingelsturm.gueltig(antwort),
    Nummernart.teilen => Torte.gueltig(antwort),
    Nummernart.fehlt => antwort >= 0 && antwort <= Requisitentisch.hoechstens,
    Nummernart.monokel => Monokel.gueltig(antwort),
    Nummernart.applaus => antwort >= 0 && antwort <= Klatschtakt.hoechstens,
    _ => antwort.abs() < 100000,
  };

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int wieLang, final int schwer, final List<Object?> a, final List<Object?> b, final List<Object?> c, final List<Object?> d, final List<Object?> e, String _, String _, final int welcher, final int geraete]:
        return !laeuft &&
            welcher >= -1 &&
            welcher < vorrat.faelle.length &&
            sitzt(von) &&
            (geraete == 0 || geraete == 1) &&
            sitze.length >= (geraete == 1 ? mindestensReihum : mindestens) &&
            sitze.length <= hoechstens &&
            wieLang >= 0 &&
            wieLang < Abendlaenge.values.length &&
            schwer > 0 &&
            schwer <= 5 &&
            a.every((x) => x is String) &&
            b.every((x) => x is int) &&
            c.every((x) => x is int) &&
            d.every((x) => x is String) &&
            e.every((x) => x is int);
      case ['n', final int welche, ...final was]:
        return phase == Buntphase.nummer && welche == nummernlauf && was.firstOrNull != 'sitz' && was.firstOrNull != 'los' && nummer!.darf((von: von, was: was));
      case [final String was, final int zu, ...final rest]:
        if (!laeuft || zu != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        return switch ((was, phase, rest)) {
          ('bereit', Buntphase.vorspiel || Buntphase.ansage || Buntphase.aufloesung || Buntphase.tafel || Buntphase.fund || Buntphase.gestaendnis, []) => i != null && !bereit(von),
          ('schau', Buntphase.kulisse, [final int o]) => von == hinten && ort == null && offeneOrte.contains(o),
          ('zeig', Buntphase.kulisse, [0 || 1]) => von == hinten && ort != null,
          ('verdacht', Buntphase.verdacht, [final int x]) => i != null && !verdacht.containsKey(von) && x >= 0 && x < fall!.leute,
          ('antwort', Buntphase.zwischen, [final int x]) => i != null && !antworten.containsKey(von) && _gueltig(x),
          // Wer selbst noch gebraucht wird, kann nicht über die anderen hinweggehen.
          ('ohne', Buntphase.nummer || Buntphase.ende, []) => false,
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
        if (laeuft) leute = [...leute, for (final (id, name) in sitze) if (platz(id) == null && leute.length < hoechstens) Buntgast(id, name)];
        if (phase == Buntphase.nummer) _innen(z);
      case ['los', final int zahl, final int wieLang, final int schwer, final List<Object?> a, final List<Object?> b, final List<Object?> c, final List<Object?> d, final List<Object?> e, final String derAnderen, final String sprache, final int welcher, final int geraete]:
        andereFassung = derAnderen != vorrat.fassung;
        _sprache = sprache;
        _saat = zahl;
        stufe = schwer;
        leute = [for (final (id, name) in sitze) Buntgast(id, name)];
        folge = welcher < 0 ? null : welcher;
        einGeraet = geraete == 1;
        programm = probeprogramm ?? (folge == null ? Abendlaenge.values[wieLang] : Abendlaenge.staffel).programm(leute.length, math.Random(zahl), einGeraet: einGeraet);
        _alibi = a.cast<String>();
        _zeugen = b.cast<int>();
        _gesucht = d.cast<String>();
        _hotel = e.cast<int>();
        _fragen = Vorgabenstapel(vorrat.fragen, c.cast<int>(), math.Random(zahl));
        _amFenster.clear();
        vorn.clear();
        funde.clear();
        verdacht.clear();
        hinten = null;
        ort = null;
        _spitze = null;
        nr = 0;
        folge == null ? _sageAn() : _geh(Buntphase.vorspiel);
      case ['n', _, ...final was]:
        _innen((von: z.von, was: was));
      case ['bereit', _]:
        _bereit.add(z.von);
      case ['antwort', _, final int x]:
        antworten[z.von] = x;
      case ['schau', _, final int o]:
        ort = o;
      case ['zeig', _, final int offen]:
        funde.add((ort: ort!, wer: z.von, gezeigt: offen == 1));
        if (offen == 0) {
          _naechste();
        } else {
          leute[platz(z.von)!].punkte++;
          _geh(Buntphase.fund);
        }
      case ['verdacht', _, final int x]:
        verdacht[z.von] = x;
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
      case Buntphase.vorspiel:
        _sageAn();
      case Buntphase.aufloesung || Buntphase.tafel:
        folge == null || offeneOrte.isEmpty ? _naechste() : _hinterDenVorhang();
      case Buntphase.kulisse || Buntphase.fund:
        _naechste();
      case Buntphase.verdacht:
        _verteile({for (final wer in verdacht.keys) wer: lagRichtig(wer) ? richtigPunkte : 0});
        _geh(Buntphase.gestaendnis);
      case Buntphase.gestaendnis:
        _geh(Buntphase.ende);
      case Buntphase.nummer || Buntphase.ende:
    }
  }

  void _naechste() {
    if (letzte) return _geh(folge == null ? Buntphase.ende : Buntphase.verdacht);
    nr++;
    _sageAn();
  }

  /// Wo heute noch niemand war.
  List<int> get offeneOrte => [for (var o = 0; o < fall!.orte; o++) if (!funde.any((f) => f.ort == o)) o];

  /// Wer die Nummer gewonnen hat, sieht sich um. Bei mehreren, wer bisher am seltensten hinten war.
  void _hinterDenVorhang() {
    int oft(String wer) => funde.where((f) => f.wer == wer).length;
    final da = [for (final i in _da) leute[i].id], beste = [for (final wer in vorn[nr] ?? const <String>[]) if (da.contains(wer)) wer];
    hinten = (beste.isEmpty ? da : beste).reduce((a, b) => oft(b) < oft(a) ? b : a);
    ort = null;
    _geh(Buntphase.kulisse);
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
      Nummernart.geruecht => Geruechttisch(vorrat.geruecht, imProgramm: true),
      Nummernart.gesucht => Fahndungstisch(vorrat.gesucht, imProgramm: true),
      Nummernart.hotel => Gaestetisch(vorrat.hotel, imProgramm: true),
      _ => Alibitisch(vorrat: vorrat.alibi),
    };
    nummernzuege = [];
    nummernlauf++;
    _geh(Buntphase.nummer);
    _innen((von: erste, was: ['sitz', for (final t in da) [t.id, t.name]]));
    // Welche Zimmer schon erzählt sind, weiß im Hotel nur, wer dort war.
    if (innen is Gaestetisch && _hotel.isNotEmpty) _innen((von: erste, was: ['kennt', ..._hotel]));
    _innen((
      von: erste,
      was: switch (innen) {
        Zeugentisch() => ['los', saat, 1, 90, _zeugen, Zeugentisch.fassung(vorrat.zeugen), _werAmFenster(da)],
        // Wer insgesamt hinten liegt, sucht die Schublade aus.
        Wetttisch() => ['los', saat, 1, stufe, true, innen.fassung, da.reduce((a, b) => b.punkte < a.punkte ? b : a).id],
        // Ab vier Leuten treten zwei Mannschaften gegeneinander an.
        Hausabend() => ['plan', 0, Bauplan.freier(const {1: 1, 3: 2}[stufe] ?? 3).kennung, saat, _sprache, Haustisch.fassung, innen.mische(zwei: da.length >= 2 * Haustisch.zuZweit, saat: saat)],
        Geruechttisch() => ['los', saat, 1, 60, einGeraet ? 1 : 0, vorrat.geruecht],
        Fahndungstisch() => ['los', saat, 1, Fahndungstisch.sekundenFuer(da.length), 1, einGeraet ? 1 : 0, _gesucht, vorrat.gesucht],
        Gaestetisch() => ['los', saat, 1, innen.fassung],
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
        // An einem Gerät bauen alle zusammen, da zählt, wie gut das Bild geworden ist.
        if (einGeraet) fest = {for (final p in t.leute) p.id: const [1, 2, 3, 5][tischsterne(p.punkte, t.album.length * Gesicht.hoechstens)]};
        _zeugen = [...t.gehabt];
      case final Wetttisch t:
        imSpiel = {for (final p in t.leute) p.id: p.punkte};
      case final Hausabend t:
        // Hier gewinnen immer mehrere zusammen, und bleibt der Schrank zu, niemand.
        fest = {for (final e in t.punkte.entries) if (platz(e.key) != null) e.key: e.value};
        imSpiel = {for (final e in fest.entries) if (t.sieger != null) e.key: e.value};
      case final Geruechttisch t:
        // Wandert nur ein Zettel, oder gehen zwei hin und her, kann niemand besser sein als die anderen.
        if (t.einGeraet || t.leute.length == 2) {
          final p = const [1, 2, 3, 5][tischsterne(t.heil, math.max(1, t.haette))];
          fest = {for (final x in t.leute) x.id: p};
        }
        imSpiel = fest ?? {for (final x in t.leute) x.id: x.punkte};
      case final Fahndungstisch t:
        imSpiel = {for (final x in t.leute) x.id: x.punkte};
        _gesucht = t.gesehen;
      case final Gaestetisch t:
        imSpiel = {for (final x in t.leute) x.id: x.punkte};
        _hotel = {..._hotel, ...t.nacht}.toList();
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
      punkte = naechste({for (final e in antworten.entries) e.key: abstand(e.value)}, genauZaehlt: art == Nummernart.glas || art == Nummernart.teilen);
      // Eine weiße Weste bringt einen Punkt extra.
      if (art == Nummernart.butler) antworten.forEach((wer, a) => punkte[wer] = punkte[wer]! + (Klingelsturm.patzer(a) == 0 ? 1 : 0));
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
    // Geht jemand mittendrin, sieht sich eine andere Person um.
    if (phase == Buntphase.kulisse && !sitzt(hinten!)) return _hinterDenVorhang();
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
