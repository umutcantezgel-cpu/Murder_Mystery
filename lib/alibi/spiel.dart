import 'dart:ui' show Offset;

import 'package:mordakte_core/mordakte_core.dart' show LookDef, Rng;

import 'vorrat.dart';

/// Was in einer Runde gespielt wird. In jeder gibt es genau ein falsches Alibi.
enum Rundenart {
  /// Alle waren am selben Ort. Eine Person weiß nicht, an welchem.
  verhoer,

  /// Alle bekommen einen Ort, eine Person einen anderen. Niemand weiß, wer das ist, auch sie selbst nicht.
  geschichten,

  /// Alle zeichnen reihum an einem Bild. Eine Person weiß nicht, was es wird.
  skizze,
}

enum Alibiphase { ansage, karten, fragen, zeichnen, beraten, stimmen, auftritt, raten, stand, ende }

/// Ein Strich auf dem gemeinsamen Blatt. Das Blatt ist eins breit und [Skizze.hoch] hoch.
typedef Strich = ({int wer, List<Offset> punkte});

abstract final class Skizze {
  static const hoch = 1.12;

  /// So lang darf ein Strich werden, dann ist die Feder leer.
  static const tinte = 2.6;

  static double laenge(List<Offset> punkte) {
    var l = 0.0;
    for (var i = 1; i < punkte.length; i++) {
      l += (punkte[i] - punkte[i - 1]).distance;
    }
    return l;
  }

  /// Der Strich bis zu dieser Länge.
  static List<Offset> anfang(List<Offset> punkte, double laenge) {
    if (punkte.isEmpty) return const [];
    var rest = laenge;
    final aus = [punkte.first];
    for (var i = 1; i < punkte.length && rest > 0; i++) {
      final weg = punkte[i] - punkte[i - 1], d = weg.distance;
      aus.add(d <= rest ? punkte[i] : punkte[i - 1] + weg * (rest / d));
      rest -= d;
    }
    return aus;
  }
}

/// Wer am Tisch sitzt, und was sich über den Abend ansammelt.
class Teilnehmer {
  Teilnehmer(this.gast, this.name, [this.look = const LookDef()]);

  /// Kennung des Gesichts ([Alibivorrat.leute]) oder, wenn jeder am eigenen Gerät sitzt, der Person.
  final String gast;
  final String name;
  LookDef look;

  /// Je Runde, wie viele Punkte dazukamen.
  final List<int> dazu = [];
  int get punkte => dazu.fold(0, (a, b) => a + b);

  /// Wie oft jemand das falsche Alibi hatte, damit davonkam, richtig und falsch verdächtigte, Stimmen bekam, zu Unrecht
  /// beschuldigt wurde und am Schluss noch richtig riet.
  int falsch = 0, entkommen = 0, treffer = 0, daneben = 0, verdacht = 0, opfer = 0, gewusst = 0;
}

/// Eine Runde, fertig ausgeteilt.
class Alibirunde {
  Alibirunde({required this.art, required this.falsch, this.ort, this.anderer, this.motiv, required this.rollen, required this.reihe, required this.auswahl, required int leute})
    : stimmen = List.filled(leute, null, growable: true);

  final Rundenart art;

  /// Wer das falsche Alibi hat.
  final int falsch;

  /// Der Ort der anderen und, bei zwei Geschichten, der eine abweichende.
  final int? ort, anderer;

  /// Thema und Motiv der Skizze.
  final (int thema, int motiv)? motiv;

  /// Welche Aufgabe jemand am Ort hatte.
  final List<int> rollen;

  /// In dieser Reihenfolge wird gezeichnet.
  final List<int> reihe;

  /// Woraus geraten wird, wenn jemand enttarnt ist: Orte oder Motive des Themas.
  final List<int> auswahl;
  int get richtig => ort ?? motiv!.$2;

  /// Wer was gefragt wird; ohne Person gilt die Karte allen zugleich.
  final List<({int? wen, Fragekarte karte})> fragen = [];

  final List<Strich> striche = [];
  final List<int?> stimmen;
  int? geraten;

  /// Wer eindeutig die meisten Stimmen hat.
  int? get beschuldigt {
    final zahl = List.filled(stimmen.length, 0);
    for (final s in stimmen) {
      if (s != null) zahl[s]++;
    }
    final meiste = zahl.reduce((a, b) => a > b ? a : b);
    return meiste > 0 && zahl.where((z) => z == meiste).length == 1 ? zahl.indexOf(meiste) : null;
  }

  bool get enttarnt => beschuldigt == falsch;
}

/// „Das falsche Alibi“: drei bis acht Leute. Hier stehen die Regeln, die Seite zeigt nur, was gilt.
///
/// An einem Gerät geht alles der Reihe nach ([dran]). Hat jeder sein eigenes, tun alle zugleich, was zugleich geht
/// (`gemeinsam/tisch.dart`).
class Alibispiel {
  Alibispiel({required this.leute, required this.runden, required Set<Rundenart> arten, required this.vorrat, required int saat, Iterable<String> gehabt = const []})
    : _r = Rng(saat),
      gehabt = {...gehabt},
      arten = [for (final a in _folge) if (arten.contains(a)) a],
      assert(leute.length >= mindestens && leute.length <= hoechstens),
      assert(arten.isNotEmpty) {
    _teileAus();
  }

  /// Das Verhör ist am leichtesten zu verstehen, danach kommt der Stift dran.
  static const _folge = [Rundenart.verhoer, Rundenart.skizze, Rundenart.geschichten];

  static const mindestens = 3, hoechstens = 8;

  /// Punkte: richtig verdächtigt, unentdeckt geblieben, enttarnt und doch gewusst, richtig gelegen gegen die Mehrheit.
  static const fuerTreffer = 2, fuersEntkommen = 3, fuersWissen = 2, fuerTrotzdem = 1;

  final List<Teilnehmer> leute;

  /// Leere Plätze: Wer am eigenen Gerät spielt, kann gehen und wiederkommen.
  final Set<int> leer = {};
  List<int> get _besetzt => [for (var i = 0; i < leute.length; i++) if (!leer.contains(i)) i];
  final int runden;
  final List<Rundenart> arten;
  final Alibivorrat vorrat;
  final Rng _r;

  /// Was schon dran war, auch an früheren Abenden: `zirkus` oder `m3.7`. Erst wenn alles dran war, geht es von vorn los.
  final Set<String> gehabt;

  /// Ab null.
  int runde = 0;
  late Alibirunde r;
  Alibiphase phase = Alibiphase.ansage;

  /// Wer beim Austeilen und Abstimmen gerade das Gerät hat.
  int dran = 0;

  /// Die wievielte Frage und der wievielte Strich.
  int frage = 0, zug = 0;

  final Map<Kartenart, List<String>> _stapel = {};

  /// Was das Protokoll über die Abstimmung und über den Schluss der Runde festhält.
  String protokoll = '', schlusssatz = '';

  // --- Austeilen ---

  Fragekarte _ziehe(Kartenart art) {
    final stapel = _stapel[art] ??= [];
    if (stapel.isEmpty) {
      stapel.addAll(vorrat.fragen[art]!);
      _r.shuffle(stapel);
    }
    return (art: art, text: stapel.removeLast());
  }

  /// Eine Zahl unter [zahl], deren Schlüssel noch nicht dran war.
  int _frisch(int zahl, String Function(int) schluessel) {
    var frei = [for (var i = 0; i < zahl; i++) if (!gehabt.contains(schluessel(i))) i];
    if (frei.isEmpty) {
      for (var i = 0; i < zahl; i++) {
        gehabt.remove(schluessel(i));
      }
      frei = [for (var i = 0; i < zahl; i++) i];
    }
    final i = _r.pick(frei);
    gehabt.add(schluessel(i));
    return i;
  }

  /// Wer das falsche Alibi noch nicht hatte, ist eher dran, sicher ist es nie.
  int _werLuegt() {
    final wer = _besetzt, gewicht = [for (final i in wer) 1 / (1 + 2 * leute[i].falsch)];
    var x = _r.nextDouble() * gewicht.reduce((a, b) => a + b);
    for (final (i, g) in gewicht.indexed) {
      if ((x -= g) < 0) return wer[i];
    }
    return wer.last;
  }

  /// Eine Reihenfolge, in der das falsche Alibi nur selten ganz vorn steht: Wer anfängt, hat noch nichts gehört.
  List<int> _mische(int falsch) {
    final reihe = _besetzt;
    _r.shuffle(reihe);
    if (reihe.first == falsch && _r.chance(0.7)) _r.shuffle(reihe);
    return reihe;
  }

  List<int> _auswahl(int zahl, int richtig, {int? ohne}) {
    final andere = [for (var i = 0; i < zahl; i++) if (i != richtig && i != ohne) i];
    _r.shuffle(andere);
    final aus = [richtig, ...andere.take(7)];
    _r.shuffle(aus);
    return aus;
  }

  void _teileAus() {
    final art = arten[runde % arten.length], falsch = _werLuegt(), n = leute.length;
    final rollen = [for (var i = 0; i < 8; i++) i];
    _r.shuffle(rollen);
    if (art == Rundenart.skizze) {
      final alle = [for (final (t, m) in vorrat.motive.indexed) for (var i = 0; i < m.motive.length; i++) (t, i)];
      final motiv = alle[_frisch(alle.length, (i) => 'm${alle[i].$1}.${alle[i].$2}')];
      r = Alibirunde(art: art, falsch: falsch, motiv: motiv, rollen: rollen, reihe: _mische(falsch), auswahl: _auswahl(vorrat.motive[motiv.$1].motive.length, motiv.$2), leute: n);
    } else {
      final ort = _frisch(vorrat.orte.length, (i) => vorrat.orte[i].id), zwei = art == Rundenart.geschichten;
      // Der Nachbar gilt dann auch als gespielt.
      final anderer = zwei ? vorrat.nachbar(ort) : null;
      if (anderer != null) gehabt.add(vorrat.orte[anderer].id);
      r = Alibirunde(art: art, falsch: falsch, ort: ort, anderer: anderer, rollen: rollen, reihe: _mische(falsch), auswahl: _auswahl(vorrat.orte.length, ort, ohne: anderer), leute: n);
      _schreibeFragen();
    }
    dran = frage = zug = 0;
    protokoll = schlusssatz = '';
    phase = Alibiphase.ansage;
  }

  /// Zweimal reihum, dazwischen und am Schluss eine Karte für alle. Jede vierte Karte will etwas vorgemacht haben.
  void _schreibeFragen() {
    for (var lauf = 0; lauf < 2; lauf++) {
      final reihe = lauf == 0 ? r.reihe : _mische(r.falsch), vormachen = _r.nextInt(4);
      for (final (i, wen) in reihe.indexed) {
        r.fragen.add((wen: wen, karte: _ziehe(i % 4 == vormachen ? Kartenart.mach : Kartenart.frage)));
      }
      r.fragen.add((wen: null, karte: _ziehe(Kartenart.drei)));
    }
  }

  // --- Der Ablauf ---

  /// Wer in dieser Runde nicht dabei war, erfährt bei zwei Geschichten nichts davon.
  bool ahnungslos(int wer) => r.art != Rundenart.geschichten && wer == r.falsch;

  /// Der Ort auf der Karte von [wer]; null, wenn sie leer ist oder gezeichnet wird.
  Ort? ortVon(int wer) => switch (r) {
    Alibirunde(ort: null) => null,
    Alibirunde(:final anderer?) when wer == r.falsch => vorrat.orte[anderer],
    _ when ahnungslos(wer) => null,
    Alibirunde(:final ort) => vorrat.orte[ort!],
  };

  /// Jemand setzt sich mitten im Spiel dazu, bekommt aber erst in der nächsten Runde eine Karte.
  void setzDazu(Teilnehmer t) {
    assert(leute.length < hoechstens);
    leute.add(t..dazu.addAll(List.filled(phase == Alibiphase.stand ? runde + 1 : runde, 0)));
    r.stimmen.add(null);
  }

  /// Dieselbe Runde noch einmal mit neuen Karten, zum Beispiel weil das falsche Alibi nach Hause gegangen ist.
  void neueKarten() => _teileAus();

  void beginne() {
    assert(phase == Alibiphase.ansage);
    phase = Alibiphase.karten;
  }

  /// Die Karte ist gelesen, das Gerät wandert weiter.
  void gemerkt() {
    assert(phase == Alibiphase.karten);
    if (++dran >= leute.length) alleGemerkt();
  }

  void alleGemerkt() {
    dran = 0;
    phase = r.art == Rundenart.skizze ? Alibiphase.zeichnen : Alibiphase.fragen;
  }

  ({int? wen, Fragekarte karte}) get jetzt => r.fragen[frage];

  /// Nach der ersten Runde darf der Tisch genug gehört haben.
  bool get genug => frage > r.reihe.length;

  void naechsteFrage() {
    assert(phase == Alibiphase.fragen);
    if (++frage >= r.fragen.length) phase = Alibiphase.beraten;
  }

  /// Eine andere Karte derselben Art für dieselbe Person.
  void andereFrage() => r.fragen[frage] = (wen: jetzt.wen, karte: _ziehe(jetzt.karte.art));

  void genugGefragt() {
    assert(phase == Alibiphase.fragen && genug);
    phase = Alibiphase.beraten;
  }

  /// Zu dritt und zu viert zeichnet jeder dreimal, sonst zweimal.
  int get laeufe => r.reihe.length < 5 ? 3 : 2;
  int get zuege => laeufe * r.reihe.length;
  int get zeichnet => r.reihe[zug % r.reihe.length];

  void zeichne(List<Offset> punkte) {
    assert(phase == Alibiphase.zeichnen);
    r.striche.add((wer: zeichnet, punkte: punkte));
    keinStrich();
  }

  /// Der Stift geht weiter, ohne dass jemand gezeichnet hat.
  void keinStrich() {
    if (++zug >= zuege) phase = Alibiphase.beraten;
  }

  void stimmtAb() {
    assert(phase == Alibiphase.beraten);
    dran = 0;
    phase = Alibiphase.stimmen;
  }

  void stimme(int fuer) {
    assert(phase == Alibiphase.stimmen && fuer != dran);
    r.stimmen[dran] = fuer;
    if (++dran >= leute.length) zaehleAus();
  }

  /// Wer nicht abgestimmt hat, zählt nicht mit.
  void zaehleAus() {
    dran = 0;
    protokoll = _satz(switch (r.beschuldigt) { null => 'gleichstand', _ when r.enttarnt => 'enttarnt', _ => 'unschuldig' });
    phase = Alibiphase.auftritt;
  }

  String _satz(String art) => _r.pick(vorrat.protokoll(art)).replaceAll('{wer}', leute[r.falsch].name).replaceAll('{opfer}', leute[r.beschuldigt ?? r.falsch].name);

  void nachDemAuftritt() {
    assert(phase == Alibiphase.auftritt);
    if (r.enttarnt) {
      phase = Alibiphase.raten;
    } else {
      schlusssatz = _satz('entkommen');
      _werte();
    }
  }

  void rate(int was) {
    assert(phase == Alibiphase.raten);
    r.geraten = was;
    schlusssatz = _satz(was == r.richtig ? 'geraten' : 'verraten');
  }

  /// Ohne Tipp gilt der Ort als nicht gewusst.
  void nachDemRaten() {
    assert(phase == Alibiphase.raten);
    _werte();
  }

  void _werte() {
    final falsch = leute[r.falsch], enttarnt = r.enttarnt, gewusst = enttarnt && r.geraten == r.richtig;
    for (final (i, t) in leute.indexed) {
      final traf = r.stimmen[i] == r.falsch;
      t.dazu.add(
        i == r.falsch
            ? (enttarnt ? (gewusst ? fuersWissen : 0) : fuersEntkommen)
            : traf
            ? (enttarnt ? fuerTreffer : fuerTrotzdem)
            : 0,
      );
      t.verdacht += r.stimmen.where((s) => s == i).length;
      if (i != r.falsch && r.stimmen[i] != null) traf ? t.treffer++ : t.daneben++;
    }
    falsch.falsch++;
    if (!enttarnt) falsch.entkommen++;
    if (gewusst) falsch.gewusst++;
    if (r.beschuldigt case final b? when !enttarnt) leute[b].opfer++;
    phase = Alibiphase.stand;
  }

  void weiter() {
    assert(phase == Alibiphase.stand);
    if (++runde >= runden) {
      phase = Alibiphase.ende;
    } else {
      _teileAus();
    }
  }

  /// Von vorn nach hinten. Bei gleich vielen Punkten steht vorn, wer öfter richtig lag.
  List<Teilnehmer> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte.compareTo(a.punkte) : b.treffer.compareTo(a.treffer));

  /// Die Ehrentitel des Abends: jeder höchstens einmal, und niemand bekommt zwei.
  Map<Teilnehmer, String> get titel {
    final aus = <Teilnehmer, String>{};
    void ehre(String titel, int Function(Teilnehmer) zahl, {int ab = 1}) {
      final frei = [for (final t in leute) if (!aus.containsKey(t) && zahl(t) >= ab) t];
      if (frei.isEmpty) return;
      frei.sort((a, b) => zahl(b).compareTo(zahl(a)));
      if (frei.length > 1 && zahl(frei[0]) == zahl(frei[1])) return;
      aus[frei.first] = titel;
    }

    ehre('pokergesicht', (t) => t.entkommen);
    ehre('spuernase', (t) => t.treffer);
    ehre('suendenbock', (t) => t.opfer);
    ehre('ohr', (t) => t.gewusst);
    ehre('irrlicht', (t) => t.daneben, ab: 2);
    ehre('unschuld', (t) => t.verdacht == 0 ? 1 : 0);
    return aus;
  }
}
