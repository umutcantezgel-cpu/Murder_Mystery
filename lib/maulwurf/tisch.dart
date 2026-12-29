import 'dart:math' as math;

import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;

/// Wer jemand in Wahrheit ist.
enum Rolle {
  /// Weiß nichts und muss sich auf die Nase verlassen.
  laterne,

  /// Kennt die Maulwürfe und darf es nicht zeigen.
  quelle,

  /// Zwei, die voneinander wissen, dass sie sauber sind.
  zwilling,

  /// Beim ersten eigenen Einsatz geht etwas schief, ganz ohne Absicht.
  tollpatsch,

  maulwurf,

  /// Ein Maulwurf, den die Quelle nicht kennt.
  schatten,

  /// Ein Maulwurf, der allein gräbt: Er kennt die anderen nicht, und sie kennen ihn nicht.
  einzelgaenger;

  bool get graebt => index >= maulwurf.index;
}

/// Was nach einem geglückten Einsatz daliegt. Ansehen darf es nur eine Person.
enum Fund {
  /// Ein Zettel: wie viele von drei Leuten graben.
  zettel,

  /// Zwei Leute nebeneinander: dieselbe Seite oder nicht.
  foto,

  /// Eine Person, und auf welcher Seite sie steht.
  kartei,
}

enum Maulwurfphase { rollen, wahl, abstimmung, urteil, einsatz, ergebnis, leser, lesen, anklage, jagd, ende }

/// Eine Besetzung, über die abgestimmt wurde. [dafuer] ist `null`, wenn sie ohne Abstimmung galt.
typedef Vorschlag = ({int leiter, List<int> team, Set<int>? dafuer, bool angenommen});

/// Was in einer Nacht geschah, so wie es am Ende auf den Tisch kommt.
class Nacht {
  Nacht(this.ort);
  final int ort;
  final List<Vorschlag> vorschlaege = [];

  /// Wer im Einsatz was getan hat; `true` heißt gepatzt.
  final Map<int, bool> taten = {};
  bool? geglueckt;

  /// Wer den Fund ansehen durfte, wen er zeigt und was darauf zu sehen war.
  int? leser;
  List<int> gezeigt = const [];

  List<int> get team => vorschlaege.lastOrNull?.angenommen ?? false ? vorschlaege.last.team : const [];
  int get patzer => taten.values.where((t) => t).length;
}

class Hausgast {
  const Hausgast(this.id, this.name);
  final String id, name;
}

/// Alle Regeln von „Maulwurf im Haus“, für eigene Geräte und für eines, das herumgeht.
///
/// Der Tisch ändert sich nur durch Züge, und der Zufall kommt aus der Zahl im Zug `los`. Darum steht nach denselben Zügen
/// auf jedem Gerät dasselbe.
///
/// `sitz [Kennung, Name]…`, `los Zahl Stufe EinGerät [Orte] Vorrat`, und dann, immer mit der Nummer ihres Schritts:
/// `fertig`, `team Platz…`, `hand 0|1`, `haende Dagegen…`, `tat 0|1`, `leser Platz`, `zeig Platz…`, `verdacht Platz…`,
/// `jagd Platz` und `ohne` (nicht länger warten).
class Maulwurftisch implements Tischregeln {
  Maulwurftisch(this.vorrat, this.orte);

  /// Fassung und Zahl der Orte auf diesem Gerät.
  final String vorrat;
  final int orte;

  static const mindestens = 5, hoechstens = 12, naechte = 5, zumSieg = 3;

  /// Beim dritten Vorschlag wird nicht mehr abgestimmt.
  static const vorschlaege = 3;

  /// So viele graben bei so vielen Leuten.
  static int maulwuerfe(int leute) => switch (leute) { <= 6 => 2, <= 9 => 3, <= 11 => 4, _ => 5 };

  /// So viele gehen in Nacht [nacht] hinaus.
  static int besetzung(int leute, int nacht) => switch (leute) { 5 => const [2, 3, 2, 3, 3], 6 => const [2, 3, 4, 3, 4], 7 => const [2, 3, 3, 4, 4], _ => const [3, 4, 4, 5, 5] }[nacht];

  /// So viele Patzer braucht es, damit Nacht [nacht] schiefgeht.
  static int noetig(int leute, int nacht) => leute >= 7 && nacht == 3 ? 2 : 1;

  /// Was in Nacht [nacht] zu finden ist. In der letzten geht es nur noch ums Ganze.
  static Fund? fundIn(int nacht) => const [Fund.zettel, Fund.foto, Fund.kartei, Fund.zettel, null][nacht];

  @override
  List<(String, String)> sitze = const [];
  List<Hausgast> leute = const [];
  List<Rolle> rollen = const [];
  List<Nacht> nachtbuch = [];
  bool einGeraet = false, andereFassung = false;
  int stufe = 0, saat = 0, leiter = 0, spiel = 0;

  @override
  int schritt = 0;
  Maulwurfphase phase = Maulwurfphase.ende;

  /// Wer sich im laufenden Schritt schon gemeldet hat, und womit.
  final Map<int, Object?> gemeldet = {};

  /// Wer dem Haus den Schlaf raubt, laut Tisch, und wen die Maulwürfe für die Quelle hielten.
  List<int>? verdaechtigt;
  int? gejagt;
  bool? laterneSiegt;

  /// Gewonnene Abende je Kennung, solange dieselben am Tisch sitzen.
  final Map<String, int> siege = {};

  @override
  bool get laeuft => leute.isNotEmpty && phase != Maulwurfphase.ende;
  int get nacht => nachtbuch.length - 1;
  Nacht get jetzt => nachtbuch.last;
  int get gebraucht => besetzung(leute.length, nacht);
  int get laternen => nachtbuch.where((n) => n.geglueckt == true).length;
  int get huegel => nachtbuch.where((n) => n.geglueckt == false).length;
  Set<int> get graeber => {for (var i = 0; i < rollen.length; i++) if (rollen[i].graebt) i};
  int get quelle => rollen.indexOf(Rolle.quelle);

  /// Der wievielte Vorschlag dieser Nacht gerade ansteht, ab 0.
  int get versuch => jetzt.vorschlaege.where((v) => !v.angenommen).length;
  bool get ohneAbstimmung => versuch >= vorschlaege - 1;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  bool da(int i) => sitzt(leute[i].id);
  List<int> get _da => [for (var i = 0; i < leute.length; i++) if (da(i)) i];
  bool get ruht => laeuft && _da.length < mindestens - 1;

  /// Wen [i] seit dem Anfang kennt: Maulwürfe die anderen Maulwürfe, die Quelle fast alle, Zwillinge einander.
  List<int> kennt(int i) => [
    for (var j = 0; j < rollen.length; j++)
      if (j != i)
        if (switch (rollen[i]) {
          Rolle.maulwurf || Rolle.schatten => rollen[j] == Rolle.maulwurf || rollen[j] == Rolle.schatten,
          Rolle.quelle => rollen[j].graebt && rollen[j] != Rolle.schatten,
          Rolle.zwilling => rollen[j] == Rolle.zwilling,
          _ => false,
        })
          j,
  ];

  /// Beim ersten eigenen Einsatz greift der Tollpatsch daneben.
  bool stolpert(int i) => rollen[i] == Rolle.tollpatsch && !nachtbuch.any((n) => n.taten.containsKey(i));

  /// Was der Fund dieser Nacht über [Nacht.gezeigt] sagt: die Zahl der Maulwürfe darunter.
  int graebtDarunter(Nacht n) => n.gezeigt.where((i) => rollen[i].graebt).length;

  /// Wer noch keinen Fund gesehen hat und ihn bekommen darf.
  bool darfLesen(int i) => i != leiter && da(i) && !nachtbuch.any((n) => n.leser == i);

  /// Auf wen der Tisch gerade wartet.
  List<int> get fehlen => switch (phase) {
    Maulwurfphase.rollen || Maulwurfphase.abstimmung || Maulwurfphase.urteil || Maulwurfphase.ergebnis => einGeraet && phase == Maulwurfphase.abstimmung ? [leiter] : [for (final i in _da) if (!gemeldet.containsKey(i)) i],
    Maulwurfphase.wahl || Maulwurfphase.leser => [leiter],
    Maulwurfphase.einsatz => [for (final i in jetzt.team) if (da(i) && !gemeldet.containsKey(i)) i],
    Maulwurfphase.lesen => [jetzt.leser!],
    Maulwurfphase.anklage => einGeraet ? [leiter] : [for (final i in _da) if (!gemeldet.containsKey(i)) i],
    Maulwurfphase.jagd => [for (final i in graeber) if (da(i)) i],
    Maulwurfphase.ende => const [],
  };

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  /// Lauter verschiedene Plätze am Tisch?
  bool _plaetze(List<Object?> wer, int zahl) => wer.length == zahl && wer.toSet().length == zahl && wer.every((x) => x is int && x >= 0 && x < leute.length);

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int stufe, final int ein, final List<Object?> wo, String _]:
        return !laeuft && sitzt(von) && sitze.length >= mindestens && sitze.length <= hoechstens && stufe >= 0 && stufe <= 2 && (ein == 0 || ein == 1) && wo.length == naechte && wo.toSet().length == naechte && wo.every((o) => o is int && o >= 0);
      case [final String was, final int nr, ...final rest]:
        if (!laeuft || nr != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        if (i == null) return false;
        return switch ((was, phase, rest)) {
          ('fertig', Maulwurfphase.rollen || Maulwurfphase.urteil || Maulwurfphase.ergebnis, []) => !gemeldet.containsKey(i),
          ('fertig', Maulwurfphase.lesen, []) => i == jetzt.leser && jetzt.gezeigt.isNotEmpty,
          ('team', Maulwurfphase.wahl, final wer) => i == leiter && _plaetze(wer, gebraucht) && wer.every((x) => da(x! as int)),
          ('hand', Maulwurfphase.abstimmung, [0 || 1]) => !einGeraet && !gemeldet.containsKey(i),
          ('haende', Maulwurfphase.abstimmung, final wer) => einGeraet && _plaetze(wer, wer.length),
          ('tat', Maulwurfphase.einsatz, [final int t]) => jetzt.team.contains(i) && !gemeldet.containsKey(i) && (t == 0 || t == 1 && rollen[i].graebt),
          ('leser', Maulwurfphase.leser, [final int wer]) => i == leiter && wer >= 0 && wer < leute.length && darfLesen(wer),
          ('zeig', Maulwurfphase.lesen, final wer) => i == jetzt.leser && jetzt.gezeigt.isEmpty && _plaetze(wer, fundIn(nacht) == Fund.foto ? 2 : 1) && !wer.contains(i),
          ('verdacht', Maulwurfphase.anklage, final wer) => (einGeraet || !gemeldet.containsKey(i)) && _plaetze(wer, graeber.length),
          ('jagd', Maulwurfphase.jagd, [final int wer]) => (einGeraet || rollen[i].graebt) && wer >= 0 && wer < leute.length && !rollen[wer].graebt,
          // Wer selbst noch gebraucht wird, kann nicht über die anderen hinweggehen.
          ('ohne', _, []) => !fehlen.contains(i),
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
        if (laeuft) _schau();
      case ['los', final int zahl, final int st, final int ein, final List<Object?> wo, final String fassung]:
        _beginne(zahl, st, ein == 1, wo.cast<int>(), fassung);
      case ['fertig', _] when phase == Maulwurfphase.lesen:
        _naechsteNacht();
      case ['fertig', _]:
        gemeldet[platz(z.von)!] = true;
        _schau();
      case ['team', _, ...final wer]:
        _schlageVor(wer.cast<int>());
      case ['hand', _, final int hoch]:
        gemeldet[platz(z.von)!] = hoch == 1;
        _schau();
      case ['haende', _, ...final dagegen]:
        _zaehle({for (final i in _da) if (!dagegen.contains(i)) i});
      case ['tat', _, final int t]:
        final i = platz(z.von)!;
        gemeldet[i] = t == 1 || stolpert(i);
        _schau();
      case ['leser', _, final int wer]:
        jetzt.leser = wer;
        if (fundIn(nacht) == Fund.zettel) jetzt.gezeigt = _dreiAufDemZettel(wer);
        _neu(Maulwurfphase.lesen);
      case ['zeig', _, ...final wer]:
        jetzt.gezeigt = wer.cast<int>();
        _neu(Maulwurfphase.lesen);
      case ['verdacht', _, ...final wer]:
        if (einGeraet) {
          _klageAn(wer.cast<int>());
        } else {
          gemeldet[platz(z.von)!] = wer.cast<int>();
          _schau();
        }
      case ['jagd', _, final int wer]:
        gejagt = wer;
        _schluss(wer != quelle);
      case ['ohne', _]:
        _ohne();
    }
    return true;
  }

  void _neu(Maulwurfphase p) {
    phase = p;
    schritt++;
    gemeldet.clear();
  }

  // --- Ablauf --------------------------------------------------------------------

  void _beginne(int zahl, int st, bool ein, List<int> wo, String fassung) {
    andereFassung = fassung != vorrat;
    leute = [for (final (id, name) in sitze) Hausgast(id, name)];
    saat = zahl;
    stufe = st;
    einGeraet = ein;
    spiel++;
    verdaechtigt = null;
    gejagt = null;
    laterneSiegt = null;
    _orte = [for (final o in wo) o % orte];
    final w = math.Random(zahl), n = leute.length;
    rollen = [..._besetze(n, st)]..shuffle(w);
    leiter = w.nextInt(n);
    nachtbuch = [Nacht(_orte.first)];
    _neu(Maulwurfphase.rollen);
  }

  List<int> _orte = const [];

  /// Welche Rollen bei [n] Leuten verteilt werden.
  static List<Rolle> _besetze(int n, int stufe) {
    final m = maulwuerfe(n), gut = n - m;
    final unten = [if (stufe == 2) Rolle.schatten, if (stufe == 2 && m >= 3) Rolle.einzelgaenger], oben = [Rolle.quelle, if (stufe > 0) Rolle.tollpatsch, if (stufe > 0 && gut >= 4) ...[Rolle.zwilling, Rolle.zwilling]];
    return [...oben, for (var i = oben.length; i < gut; i++) Rolle.laterne, ...unten, for (var i = unten.length; i < m; i++) Rolle.maulwurf];
  }

  /// Welche Rollen es heute gibt, ohne zu sagen, wer sie hat.
  static Set<Rolle> gibt(int leute, int stufe) => _besetze(leute, stufe).toSet();

  void _schlageVor(List<int> team) {
    if (ohneAbstimmung) {
      jetzt.vorschlaege.add((leiter: leiter, team: team, dafuer: null, angenommen: true));
      return _neu(Maulwurfphase.einsatz);
    }
    _vorgeschlagen = team;
    _neu(Maulwurfphase.abstimmung);
  }

  List<int> _vorgeschlagen = const [];

  /// Wer gerade hinausgehen soll: vorgeschlagen oder schon unterwegs.
  List<int> get team => phase == Maulwurfphase.abstimmung ? _vorgeschlagen : jetzt.vorschlaege.lastOrNull?.team ?? const [];

  void _zaehle(Set<int> dafuer) {
    final ja = dafuer.length * 2 > _da.length;
    jetzt.vorschlaege.add((leiter: leiter, team: _vorgeschlagen, dafuer: dafuer, angenommen: ja));
    // An einem Gerät haben alle die Daumen schon gesehen.
    einGeraet ? _nachDemUrteil() : _neu(Maulwurfphase.urteil);
  }

  void _nachDemUrteil() {
    if (jetzt.vorschlaege.last.angenommen) return _neu(Maulwurfphase.einsatz);
    _lampeWeiter();
    _neu(Maulwurfphase.wahl);
  }

  void _lampeWeiter() {
    do {
      leiter = (leiter + 1) % leute.length;
    } while (!da(leiter));
  }

  void _werteAus() {
    final n = jetzt;
    for (final i in n.team) {
      n.taten[i] = gemeldet[i] == true;
    }
    n.geglueckt = n.patzer < noetig(leute.length, nacht);
    _neu(Maulwurfphase.ergebnis);
  }

  void _nachDemErgebnis() {
    if (laternen >= zumSieg) return _neu(Maulwurfphase.jagd);
    if (huegel >= zumSieg) return _neu(Maulwurfphase.anklage);
    if (jetzt.geglueckt! && fundIn(nacht) != null && [for (var i = 0; i < leute.length; i++) i].any(darfLesen)) return _neu(Maulwurfphase.leser);
    _naechsteNacht();
  }

  void _naechsteNacht() {
    _lampeWeiter();
    nachtbuch.add(Nacht(_orte[nachtbuch.length]));
    _neu(Maulwurfphase.wahl);
  }

  /// Drei Leute für den Zettel. Lieber einer, der etwas verrät: Drei Unschuldige oder drei Maulwürfe sind selten.
  List<int> _dreiAufDemZettel(int leser) {
    final w = math.Random(saat + 977 * nachtbuch.length), andere = [for (var i = 0; i < leute.length; i++) if (i != leser) i];
    late List<int> drei;
    for (var versuch = 0; versuch < 6; versuch++) {
      drei = ([...andere]..shuffle(w)).take(3).toList()..sort();
      final m = drei.where((i) => rollen[i].graebt).length;
      if (m == 1 || m == 2 || w.nextInt(4) == 0) break;
    }
    return drei;
  }

  /// Wer von wie vielen verdächtigt wird, zählt. Bei Gleichstand gilt, wen die Person mit der Lampe nennt, dann die Reihe.
  void _zaehleVerdacht() {
    final stimmen = List.filled(leute.length, 0), lampe = (gemeldet[leiter] as List<int>?) ?? const [];
    for (final v in gemeldet.values.whereType<List<int>>()) {
      for (final i in v) {
        stimmen[i] += 2;
      }
    }
    for (final i in lampe) {
      stimmen[i]++;
    }
    _klageAn(([for (var i = 0; i < leute.length; i++) i]..sort((a, b) => stimmen[b] != stimmen[a] ? stimmen[b] - stimmen[a] : a - b)).take(graeber.length).toList());
  }

  void _klageAn(List<int> wer) {
    verdaechtigt = [...wer]..sort();
    _schluss(wer.every((i) => rollen[i].graebt));
  }

  void _schluss(bool laterne) {
    laterneSiegt = laterne;
    for (final (i, t) in leute.indexed) {
      if (rollen[i].graebt != laterne) siege[t.id] = (siege[t.id] ?? 0) + 1;
    }
    _neu(Maulwurfphase.ende);
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (!laeuft || ruht) return;
    if (phase != Maulwurfphase.ende && !da(leiter) && (phase == Maulwurfphase.wahl || phase == Maulwurfphase.leser)) return _ohne();
    if (phase == Maulwurfphase.lesen && !da(jetzt.leser!)) return _naechsteNacht();
    if (fehlen.isNotEmpty || phase == Maulwurfphase.jagd) return;
    _weiter();
  }

  void _weiter() {
    switch (phase) {
      case Maulwurfphase.rollen:
        _neu(Maulwurfphase.wahl);
      case Maulwurfphase.abstimmung:
        _zaehle({for (final e in gemeldet.entries) if (e.value == true) e.key});
      case Maulwurfphase.urteil:
        _nachDemUrteil();
      case Maulwurfphase.einsatz:
        _werteAus();
      case Maulwurfphase.ergebnis:
        _nachDemErgebnis();
      case Maulwurfphase.anklage:
        _zaehleVerdacht();
      default:
    }
  }

  /// Nicht länger warten.
  void _ohne() {
    switch (phase) {
      case Maulwurfphase.wahl:
        _lampeWeiter();
        _neu(Maulwurfphase.wahl);
      case Maulwurfphase.leser || Maulwurfphase.lesen:
        _naechsteNacht();
      case Maulwurfphase.jagd:
        _schluss(true);
      default:
        _weiter();
    }
  }

  // --- Am Morgen danach ----------------------------------------------------------

  /// Wofür jemand in Erinnerung bleibt. Je Person höchstens eine Urkunde, die seltensten zuerst.
  List<({Urkunde art, int wer})> get urkunden {
    final aus = <({Urkunde art, int wer})>[], fertig = nachtbuch.where((n) => n.geglueckt != null).toList();
    void gib(Urkunde art, num Function(int i) wert, bool Function(int i) wen) {
      final frei = [for (var i = 0; i < leute.length; i++) if (wen(i) && !aus.any((u) => u.wer == i)) i];
      if (frei.isEmpty) return;
      final bester = frei.reduce((a, b) => wert(b) > wert(a) ? b : a);
      if (wert(bester) > 0) aus.add((art: art, wer: bester));
    }

    bool graebt(int i) => rollen[i].graebt;
    bool sauber(int i) => !rollen[i].graebt;
    int dabei(int i) => fertig.where((n) => n.taten.containsKey(i)).length;
    Iterable<Vorschlag> gestimmt() => [for (final n in nachtbuch) ...n.vorschlaege].where((v) => v.dafuer != null);
    bool faul(Vorschlag v) => v.team.any(graebt);
    if (gejagt == quelle && gejagt != null) gib(Urkunde.durchschaut, (i) => 1, (i) => i == quelle);
    if (gejagt != null && gejagt != quelle) gib(Urkunde.verkannt, (i) => 1, (i) => i == gejagt);
    gib(Urkunde.schaufel, (i) => fertig.where((n) => n.taten[i] == true).length, graebt);
    gib(Urkunde.unschuld, dabei, (i) => graebt(i) && !fertig.any((n) => n.taten[i] == true));
    gib(Urkunde.pech, (i) => fertig.where((n) => n.taten[i] == true).length, sauber);
    gib(Urkunde.nase, (i) => gestimmt().where((v) => faul(v) != v.dafuer!.contains(i)).length, sauber);
    gib(Urkunde.weste, (i) => fertig.where((n) => n.geglueckt! && n.taten.containsKey(i)).length, sauber);
    gib(Urkunde.vertrauen, (i) => gestimmt().where((v) => faul(v) && v.dafuer!.contains(i)).length, sauber);
    return aus;
  }
}

enum Urkunde { durchschaut, verkannt, schaufel, unschuld, pech, nase, weste, vertrauen }
