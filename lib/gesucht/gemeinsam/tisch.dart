import 'dart:math' as math;

import '../../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../spiel.dart' show Treffer;
import '../vorrat.dart';

enum Fahndungsphase {
  /// Wer rät, sucht sich eine Schublade aus. Alle anderen lesen ihre Vorschrift.
  fach,

  /// Die Uhr läuft.
  raten,

  /// Alles liegt auf dem Tisch, und wer geraten hat, vergibt den Stern.
  stern,
  ende,
}

/// Jemand am Tisch, mal am Raten, meistens am Beschreiben.
class Fahnder {
  Fahnder(this.id, this.name);
  final String id, name;
  int punkte = 0;

  /// Aus dem letzten Zug; `null`, wer nichts bekommen hat.
  int? dazu;

  /// Selbst erraten, und wie oft jemand anderes die eigenen Hinweise am besten fand.
  int erraten = 0, sterne = 0;
}

/// „Gesucht!“ mit einem Gerät für jeden: Eine Person rät, alle anderen sehen das Wort und müssen es beschreiben, jede mit
/// ihrer eigenen heimlichen Vorschrift.
///
/// Züge: `sitz [Kennung, Name]…`, `los Zahl Durchgänge Sekunden Vorschriften Geräte [Gesehen] [Fassung]` und dann, immer mit
/// der Nummer des Schritts: `fach Nummer`, `wort Stelle 0|1`, `um` (die Zeit ist abgelaufen), `stirn [Nummer, 0|1]…` (alles
/// auf einmal, wenn ein einziges Gerät an der Stirn war), `stern Platz` (-1: niemand) und `ohne`.
class Fahndungstisch implements Tischregeln {
  Fahndungstisch(this.fassung, {this.imProgramm = false});

  /// Vorn die Zahl der Vorschriften, dahinter die Begriffe je Schublade. Unter null steht, wo niemand reden darf.
  final List<int> fassung;

  /// Als Nummer im bunten Abend: Jede Person rät genau einmal.
  final bool imProgramm;

  static List<int> fassungVon(Gesuchtvorrat v) => [v.vorschriften.length, for (final f in v.faecher) f.art == Fachart.erklaeren ? f.begriffe.length : -f.begriffe.length];

  static const mindestens = 2, hoechstens = 12, auswahl = 3, sternpunkte = 2;

  /// Wie lang eine Nummer im bunten Abend dauert: Je mehr Leute, desto kürzer ist jede dran.
  static int sekundenFuer(int leute) => leute < 5 ? 45 : 30;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Fahndungsphase.ende;

  List<Fahnder> leute = const [];
  Fahndungsphase phase = Fahndungsphase.ende;
  int durchgaenge = 1, durchgang = 0, sekunden = 45, zug = -1;
  bool mitVorschriften = true, einGeraet = false, andereFassung = false;

  /// Wer gerade rät.
  int raet = 0;

  /// Drei Schubladen zur Wahl, und die, die es geworden ist.
  List<int> angebot = const [];
  int fach = 0;

  /// Die Begriffe dieser Schublade in ihrer Reihenfolge, und was mit den ersten geschah.
  List<int> stapel = const [];
  List<Treffer> treffer = [];

  /// Nummer der Vorschrift, je Platz.
  Map<int, int> vorschriften = const {};

  /// Wer beim letzten Mal den Stern bekam.
  int? letzterStern;

  late int _saat;
  List<int> _reihe = const [];
  final List<int> _faecherstapel = [], _vorschriftenstapel = [];
  late List<Set<int>> _gesehen;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  List<int> get anwesend => [for (final (i, t) in leute.indexed) if (sitzt(t.id)) i];
  bool get ruht => laeuft && anwesend.length < mindestens;

  /// Alle, die gerade beschreiben.
  List<int> get redner => [for (final i in anwesend) if (i != raet) i];

  /// Der Begriff, der jetzt zu sehen ist; `null`, wenn die Schublade leer ist.
  int? get begriff => treffer.length < stapel.length ? stapel[treffer.length] : null;
  int get richtige => treffer.where((t) => t.richtig).length;
  int get zuegeGanz => durchgaenge * leute.length;

  /// Zu zweit gibt es keinen Stern zu vergeben.
  bool get sternlos => redner.length < 2;

  /// Auf wen der Tisch wartet.
  List<int> get fehlen => laeuft ? [raet] : const [];
  List<Fahnder> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : b.erraten - a.erraten);

  // --- Was jemand schon kennt ---------------------------------------------------------

  /// Gesehene Begriffe je Schublade als kurze Zahl zur Basis sechzehn: Ein Bit je Begriff.
  static List<String> packe(List<Set<int>> gesehen) => [for (final g in gesehen) g.fold(BigInt.zero, (n, i) => n | (BigInt.one << i)).toRadixString(16)];
  List<String> get gesehen => packe(_gesehen);
  static List<Set<int>> _entpacke(List<String> j, List<int> fassung) => [
    for (var f = 1; f < fassung.length; f++)
      switch (BigInt.tryParse(j.elementAtOrNull(f - 1) ?? '0', radix: 16)) {
        final n? => {for (var i = 0; i < fassung[f].abs(); i++) if ((n >> i).isOdd) i},
        null => <int>{},
      },
  ];

  // --- Züge ---------------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };
  bool _istTreffer(Object? j) => switch (j) { [final int nr, 0 || 1] => nr >= 0 && nr < fassung[fach + 1].abs(), _ => false };

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int wieOft, final int zeit, 0 || 1, 0 || 1, final List<Object?> g, final List<Object?> f]:
        return !laeuft && sitzt(von) && sitze.length >= mindestens && sitze.length <= hoechstens && wieOft > 0 && wieOft < 6 && zeit >= 20 && zeit <= 300 && g.every((x) => x is String) && f.every((x) => x is int);
      case [final String was, final int nr, ...final rest]:
        if (!laeuft || nr != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        return switch ((was, phase, rest)) {
          ('fach', Fahndungsphase.fach, [final int f]) => i == raet && angebot.contains(f),
          // Wer rät, darf nur weitergehen. Ob es stimmt, wissen die anderen.
          ('wort', Fahndungsphase.raten, [final int k, final int gut]) => i != null && !einGeraet && k == treffer.length && begriff != null && (gut == 0 || gut == 1 && i != raet),
          ('um', Fahndungsphase.raten, []) => i != null && !einGeraet,
          ('stirn', Fahndungsphase.raten, final liste) => einGeraet && liste.every(_istTreffer),
          ('stern', Fahndungsphase.stern, [final int p]) => (i == raet || einGeraet) && (p == -1 || redner.contains(p)),
          ('ohne', _, []) => i != null && i != raet,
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
        _schau();
      case ['los', final int zahl, final int wieOft, final int zeit, final int mit, final int geraete, final List<Object?> g, final List<Object?> f]:
        andereFassung = f.join('.') != fassung.join('.');
        _saat = zahl;
        durchgaenge = imProgramm ? 1 : wieOft;
        sekunden = zeit;
        mitVorschriften = mit == 1;
        einGeraet = geraete == 1;
        leute = [for (final (id, name) in sitze) Fahnder(id, name)];
        _gesehen = _entpacke(g.cast(), fassung);
        _faecherstapel.clear();
        _vorschriftenstapel.clear();
        durchgang = zug = -1;
        _reihe = const [];
        letzterStern = null;
        _naechster();
      case ['fach', _, final int f]:
        _oeffne(f);
      case ['wort', _, _, final int gut]:
        _trageEin((nr: begriff!, richtig: gut == 1));
        if (begriff == null) _um();
      case ['um', _]:
        _um();
      case ['stirn', _, ...final liste]:
        for (final x in liste) {
          final [nr as int, gut as int] = x! as List;
          _trageEin((nr: nr, richtig: gut == 1));
        }
        _um();
      case ['stern', _, final int p]:
        if (p >= 0) {
          leute[p]
            ..sterne += 1
            ..punkte += sternpunkte
            ..dazu = (leute[p].dazu ?? 0) + sternpunkte;
          letzterStern = p;
        }
        _naechster();
      case ['ohne', _]:
        _ohne();
    }
    return true;
  }

  void _geh(Fahndungsphase wohin) {
    phase = wohin;
    schritt++;
  }

  math.Random _wuerfel(int wofuer) => math.Random(_saat + 7919 * (zug + 1) + wofuer);

  void _naechster() {
    // Wer erst später kam, macht ab jetzt mit und rät in diesem Durchgang noch.
    final neu = [for (final (id, name) in sitze) if (platz(id) == null) Fahnder(id, name)].take(hoechstens - leute.length).toList();
    leute = [...leute, ...neu];
    if (durchgang >= 0) _reihe = [..._reihe, for (final n in neu) leute.indexOf(n)];
    bool da(int i) => sitzt(leute[i].id);
    _reihe = _reihe.where(da).toList();
    if (_reihe.isEmpty) {
      if (++durchgang >= durchgaenge) {
        durchgang = durchgaenge - 1;
        return _geh(Fahndungsphase.ende);
      }
      final ab = _saat % leute.length;
      _reihe = [for (var i = 0; i < leute.length; i++) (i + ab) % leute.length].where(da).toList();
    }
    zug++;
    raet = _reihe.first;
    _reihe = _reihe.sublist(1);
    treffer = [];
    stapel = const [];
    _teileAus();
    _geh(Fahndungsphase.fach);
  }

  void _teileAus() {
    final z = _wuerfel(0), schubladen = fassung.length - 1;
    final neu = <int>[];
    while (neu.length < math.min(auswahl, schubladen)) {
      if (_faecherstapel.isEmpty) _faecherstapel.addAll([for (var i = 0; i < schubladen; i++) i]..shuffle(z));
      // Höchstens eine, in der niemand reden darf: Sonst sind die Vorschriften umsonst, und vielleicht sitzen die Leute in verschiedenen Städten.
      final i = _faecherstapel.indexWhere((f) => !neu.contains(f) && (fassung[f + 1] > 0 || !neu.any((n) => fassung[n + 1] < 0)));
      if (i < 0) {
        _faecherstapel.clear();
        continue;
      }
      neu.add(_faecherstapel.removeAt(i));
    }
    angebot = neu;
    final wer = redner, karten = <int, int>{};
    for (final i in wer) {
      if (_vorschriftenstapel.isEmpty) _vorschriftenstapel.addAll([for (var n = 0; n < fassung.first; n++) if (!karten.containsValue(n)) n]..shuffle(z));
      karten[i] = _vorschriftenstapel.removeLast();
    }
    vorschriften = mitVorschriften && !einGeraet ? karten : const {};
  }

  void _oeffne(int f) {
    fach = f;
    final alle = [for (var i = 0; i < fassung[f + 1].abs(); i++) i]..shuffle(_wuerfel(31)), kennt = _gesehen[f];
    stapel = [...alle.where((i) => !kennt.contains(i)), ...alle.where(kennt.contains)];
    _geh(Fahndungsphase.raten);
  }

  void _trageEin(Treffer t) {
    treffer = [...treffer, t];
    final g = _gesehen[fach]..add(t.nr);
    if (g.length >= fassung[fach + 1].abs()) g.clear();
  }

  void _um() {
    for (final t in leute) {
      t.dazu = null;
    }
    // Was noch auf dem Schirm stand, ist jetzt auch verraten.
    if (!einGeraet && begriff != null) _trageEin((nr: begriff!, richtig: false));
    final n = richtige;
    leute[raet]
      ..punkte += n
      ..erraten += n
      ..dazu = n;
    letzterStern = null;
    _geh(Fahndungsphase.stern);
  }

  void _ohne() {
    switch (phase) {
      case Fahndungsphase.fach:
        _oeffne(angebot.first);
      case Fahndungsphase.raten:
        _um();
      case Fahndungsphase.stern:
        _naechster();
      case Fahndungsphase.ende:
    }
  }

  /// Geht die Person, die rät, geht es ohne sie weiter.
  void _schau() {
    if (!laeuft || ruht || sitzt(leute[raet].id)) return;
    if (phase == Fahndungsphase.raten) _um();
    _naechster();
  }
}
