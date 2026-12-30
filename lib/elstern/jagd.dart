import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import 'bande.dart';
import 'netz.dart';

/// Wie schwer eine Jagd ist. Je höher, desto länger der Weg, desto mehr Leute im Zug und desto dreister die Bande.
class Stufe {
  const Stufe({required this.staedte, required this.leute, this.verkleidet = 0, this.helfer = 0, required this.puffer});

  /// So viele Städte liegen auf dem Fluchtweg, die erste ist der Tatort.
  final int staedte;

  /// Wer beim Zugriff im Zug sitzt, die Elster mitgezählt.
  final int leute;

  /// So viele von Haar, Kopfbedeckung und Merkmal sind beim Zugriff vertauscht.
  final int verkleidet;

  /// In so vielen Städten steckt jemand mit der Bande unter einer Decke. Zu erkennen an der Feder.
  final int helfer;

  /// So lange, in Stunden, bleibt die Elster noch in der letzten Stadt, bevor sie ganz verschwindet.
  final int puffer;

  static const alle = [
    Stufe(staedte: 4, leute: 5, puffer: 34),
    Stufe(staedte: 4, leute: 6, puffer: 28),
    Stufe(staedte: 5, leute: 6, verkleidet: 1, puffer: 26),
    Stufe(staedte: 5, leute: 7, verkleidet: 1, helfer: 1, puffer: 22),
    Stufe(staedte: 6, leute: 7, verkleidet: 1, helfer: 2, puffer: 20),
    Stufe(staedte: 6, leute: 8, verkleidet: 2, helfer: 2, puffer: 17),
    Stufe(staedte: 7, leute: 9, verkleidet: 2, helfer: 3, puffer: 14),
    Stufe(staedte: 8, leute: 10, verkleidet: 2, helfer: 4, puffer: 12),
  ];
}

/// Eine Stadt auf dem Fluchtweg: von wann bis wann die Elster dort ist.
typedef Halt = ({String stadt, int an, int ab});

/// Was jemand an einem Ort weiß.
typedef Zeugnis = ({int fakt, Zeichen zeichen, bool gelogen});

/// Jemand hinter einem Zugfenster. [zeigt] ist, was man sieht, bei der Elster also samt Verkleidung.
class Reisende {
  const Reisende({required this.zeigt, required this.weiblich, required this.haut, required this.kleidung, required this.elster, required this.spruch});
  final List<int> zeigt;
  final bool weiblich, elster;
  final int haut, kleidung, spruch;
}

/// Ein Fall, wie er ausgelost ist: wer, wohin und wann. Aus denselben Angaben entsteht überall derselbe.
class Fall {
  Fall._({required this.netz, required this.saat, required this.stufe, required this.dieb, required this.person, required this.weg, required this.par});

  factory Fall.lose(Netz netz, List<List<int>> bande, {required int saat, required int stufe, String? start, int? dieb}) {
    // Jede Frage hat ihr eigenes Los: Steht der Tatort schon fest, bleibt der Fluchtweg trotzdem derselbe.
    math.Random los(String wozu) => RngRandom(Rng(Rng.hashString('elstern $saat $stufe $wozu')));
    final w = los('weg'), s = Stufe.alle[stufe - 1], orte = netz.lage.keys.toList();
    final wer = dieb ?? los('dieb').nextInt(bande.length);
    final tatort = start ?? orte[los('tatort').nextInt(orte.length)];
    while (true) {
      final staedte = _fluchtweg(netz, tatort, s.staedte, w);
      if (staedte == null) continue;
      final streuung = [for (final _ in staedte) 0.8 + w.nextDouble() * 0.4], sonntagabend = 17 * 60 + w.nextInt(180);
      // Je länger die Elster überall bleibt, desto früher holt man sie ein. Gesucht ist eine Rast, bei der jemand,
      // der zügig arbeitet, sie genau eine Stadt vor der letzten erwischt. Sonst wird neu gelost.
      for (var rast = 4.0; rast < 40; rast += 0.5) {
        final weg = _flucht(netz, staedte, sonntagabend, [for (final x in streuung) (x * rast * 60).round()], s.puffer * 60);
        final eingeholt = _zuegig(netz, weg);
        if (eingeholt == null || eingeholt.$1 > s.staedte - 2) continue;
        if (eingeholt.$1 < s.staedte - 2) break;
        return Fall._(netz: netz, saat: saat, stufe: stufe, dieb: wer, person: bande[wer], weg: weg, par: eingeholt.$2);
      }
    }
  }

  static List<String>? _fluchtweg(Netz netz, String tatort, int n, math.Random w) {
    final weg = [tatort];
    while (weg.length < n) {
      final hier = weg.last;
      final wahl = [
        for (final s in netz.nachbarn(hier))
          // Nicht im Kreis: Die nächste Stadt soll von der vorletzten aus nicht näher liegen als die jetzige.
          if (!weg.contains(s) && (weg.length < 2 || netz.entfernung(weg[weg.length - 2], s) > netz.entfernung(weg[weg.length - 2], hier) * 0.8)) s,
      ];
      if (wahl.isEmpty) return null;
      weg.add(wahl[w.nextInt(wahl.length)]);
    }
    return weg;
  }

  static List<Halt> _flucht(Netz netz, List<String> staedte, int los, List<int> rast, int puffer) {
    final aus = <Halt>[];
    var an = 0, fahrt = netz.naechste(staedte[0], staedte[1], los);
    aus.add((stadt: staedte[0], an: an, ab: fahrt.ab));
    for (var i = 1; i < staedte.length; i++) {
      an = fahrt.an;
      if (i == staedte.length - 1) {
        aus.add((stadt: staedte[i], an: an, ab: an + rast[i] + puffer));
      } else {
        fahrt = netz.naechste(staedte[i], staedte[i + 1], an + rast[i]);
        aus.add((stadt: staedte[i], an: an, ab: fahrt.ab));
      }
    }
    return aus;
  }

  /// Wann und in der wievielten Stadt man die Elster stellt, wenn man überall in Ruhe fragt und danach immer die
  /// richtige Stadt errät.
  static (int, int)? _zuegig(Netz netz, List<Halt> weg) {
    var zeit = anfang;
    for (var i = 0; i < weg.length; i++) {
      final h = weg[i];
      if (zeit < h.ab) return (i, math.max(zeit, h.an) + 60);
      if (i == weg.length - 1) return null;
      // Zwei Orte mit je zwei Fragen und der Gepäckträger.
      zeit = netz.schnellste(h.stadt, weg[i + 1].stadt, netz.offenAb(h.stadt, zeit) + 210).an;
    }
    return null;
  }

  final Netz netz;
  final int saat, stufe, dieb;

  /// Die wahren Zeichen der Elster.
  final List<int> person;
  final List<Halt> weg;

  /// Dann hätte sie jemand, der zügig arbeitet.
  final int par;

  Stufe get regeln => Stufe.alle[stufe - 1];

  /// Montag, acht Uhr. Der Sonntag davor gehört der Elster.
  static const anfang = Uhr.tag + Uhr.anfang;
  int get frist => weg.last.ab;
  int get dreiSterne => math.min(par + 6 * 60, frist);
  int get zweiSterne => math.min(par + 30 * 60, frist);
  int sterneUm(int zeit) => zeit <= dreiSterne ? 3 : (zeit <= zweiSterne ? 2 : 1);

  math.Random _los(String wozu) => RngRandom(Rng(Rng.hashString('elstern $saat $stufe $wozu')));

  int stelle(String stadt) => weg.indexWhere((h) => h.stadt == stadt);

  /// In welcher Reihenfolge die sechs Zeichen zur Sprache kommen.
  late final List<Zeichen> _reihe = [...Zeichen.values]..shuffle(_los('zeichen'));

  /// In welchen Städten jemand lügt, und an welchem der drei Orte.
  late final Map<int, int> helfer = () {
    final w = _los('helfer'), staedte = [for (var i = 1; i < weg.length - 1; i++) i]..shuffle(w);
    return {for (final i in staedte.take(regeln.helfer)) i: w.nextInt(3)};
  }();

  List<int> _fakten(int i) => [0, 1, 2, 3, 4]..shuffle(_los('fakten $i'));

  /// Was man am [ort] (null bis zwei) in der [i]-ten Stadt des Weges erfährt.
  Zeugnis zeugnis(int i, int ort) => (fakt: _fakten(i)[ort], zeichen: _reihe[(i * 3 + ort) % _reihe.length], gelogen: helfer[i] == ort);

  /// Zusätzliche Hinweise auf die Stadt nach der [i]-ten: erst zwei ungenutzte Merkmale, dann das Wort für danke.
  int zugabe(int i, int wievielte) => wievielte < 2 ? _fakten(i)[3 + wievielte] : -1;

  /// Wohin jemand mit der Feder einen schickt.
  String falschesZiel(int i) {
    final w = _los('falsch $i'), wahl = [for (final s in netz.nachbarn(weg[i].stadt)) if (s != weg[i + 1].stadt) s];
    return wahl[w.nextInt(wahl.length)];
  }

  /// Wie jemand mit der Feder die Elster beschreibt.
  int falschesZeichen(int i, Zeichen z) => (person[z.index] + 1 + _los('falsch $i ${z.name}').nextInt(3)) % 4;

  /// Wo in einer Stadt etwas herumliegt: der Ort, die Aufgabe und ihre Saat. Nicht in jeder.
  ({int ort, int art, int saat})? fund(String stadt, int arten) {
    final i = stelle(stadt), w = _los('fund $stadt');
    if (i < 0 || i == weg.length - 1 || (i > 0 && w.nextInt(3) == 0)) return null;
    var ort = w.nextInt(3);
    if (helfer[i] == ort) ort = (ort + 1) % 3;
    return (ort: ort, art: w.nextInt(arten), saat: w.nextInt(1 << 30));
  }

  /// Wer in der [i]-ten Stadt im Zug sitzt.
  List<Reisende> zug(int i) {
    final w = _los('zug $i'), r = regeln, hart = [for (final z in Zeichen.values) if (!z.verkleidbar) z.index];
    List<int> aendere(List<int> von, List<int> wo) => [for (var k = 0; k < von.length; k++) wo.contains(k) ? (von[k] + 1 + w.nextInt(3)) % 4 : von[k]];
    final verkleidet = aendere(person, ([0, 1, 2]..shuffle(w)).take(r.verkleidet).toList());
    final alle = <List<int>>[verkleidet];
    while (alle.length < r.leute) {
      // Auf hohen Stufen sehen sich alle ähnlicher. Mindestens ein Gepäck, eine Marotte oder ein Proviant ist anders,
      // daran erkennt man, dass es jemand anderes ist.
      final weich = ([0, 1, 2]..shuffle(w)).take(w.nextInt(stufe < 5 ? 3 : 2)), anders = [...weich, ...([...hart]..shuffle(w)).take(1 + w.nextInt(stufe < 4 ? 3 : 2))];
      final neu = aendere(w.nextBool() ? person : verkleidet, anders);
      if (hart.every((k) => neu[k] == person[k])) continue;
      if (alle.any((a) => [for (var k = 0; k < 6; k++) k].every((k) => a[k] == neu[k]))) continue;
      alle.add(neu);
    }
    final folge = [for (var k = 0; k < alle.length; k++) k]..shuffle(w);
    return [
      for (final k in folge)
        Reisende(zeigt: alle[k], elster: k == 0, weiblich: k == 0 ? _weiblich : w.nextBool(), haut: k == 0 ? _haut : w.nextInt(6), kleidung: w.nextInt(1 << 20), spruch: w.nextInt(1 << 20)),
    ];
  }

  // Wie die Elster aussieht, weiß die Kartei. Der Fall kennt nur ihre Nummer.
  late bool _weiblich = dieb.isEven;
  late int _haut = dieb % 6;
  void gesicht({required bool weiblich, required int haut}) {
    _weiblich = weiblich;
    _haut = haut;
  }

  /// Welche Begegnung auf der [n]-ten Fahrt wartet.
  int begegnung(int n, List<int> wahl) => wahl[_los('abteil $n').nextInt(wahl.length)];
  int zufall(String wozu, int bis) => _los(wozu).nextInt(bis);
}

enum Notizart { satz, zeichen, richtung, niemand, eben, gleis, abteil }

/// Ein Eintrag im Notizbuch. Die Zahlen verweisen auf den Vorrat, damit die Sprache wechseln darf.
class Notiz {
  const Notiz(this.art, this.stadt, {this.wort = '', this.a = 0, this.b = 0, this.c = 0, this.ort = -1});
  final Notizart art;

  /// Wo man es erfahren hat, und bei [Notizart.satz] in [wort] die Stadt, von der die Rede ist.
  final String stadt, wort;
  final int a, b, c;

  /// An welchem der drei Orte, oder minus eins: am Bahnhof, unterwegs oder von einem Fundstück.
  final int ort;

  List<Object> toJson() => [art.name, stadt, wort, a, b, c, ort];
  static Notiz aus(List<Object?> j) => Notiz(Notizart.values.byName(j[0]! as String), j[1]! as String, wort: j[2]! as String, a: j[3]! as int, b: j[4]! as int, c: j[5]! as int, ort: j[6]! as int);
}

enum Sache { kanne, pfeife, vierkant, telegramm, heizer, brot, lupe, gueter }

enum Ausgang { laeuft, gefasst, entwischt }

/// Eine laufende Verfolgung: wo man ist, wie spät es ist und was man weiß.
class Jagd {
  Jagd(this.fall) : stadt = fall.weg.first.stadt;

  final Fall fall;
  String stadt;
  int zeit = Fall.anfang;

  /// Wo man schon war, in Reihenfolge, der Tatort zuerst.
  late List<String> route = [stadt];
  final List<Notiz> notizen = [];
  final List<Sache> sachen = [];
  Steckbrief brief = Steckbrief.leer();

  /// Besuchte Orte (`paris 1`), gestellte Fragen (`paris 1 wohin`), Funde (`paris fund`) und Wartendes.
  final Set<String> getan = {};
  final List<int> begegnet = [];
  Ausgang ausgang = Ausgang.laeuft;

  /// Beim Zugriff: wo schon geklopft wurde, und wer sich schon beschwert hat.
  final Set<int> geklopft = {}, falsch = {};
  int zugabe = 0;

  static const taschen = 3;

  Netz get netz => fall.netz;
  int get stelle => fall.stelle(stadt);
  bool get aufDerSpur => stelle >= 0;

  /// Die Elster ist gerade in dieser Stadt.
  bool get istDa => aufDerSpur && zeit >= fall.weg[stelle].an && zeit < fall.weg[stelle].ab;

  /// Sie war da und ist weg.
  bool get warDa => aufDerSpur && zeit >= fall.weg[stelle].ab;
  bool get vorbei => ausgang != Ausgang.laeuft;

  /// Womit sie weiterfährt, wenn sie in dieser Stadt ist. In der letzten Stadt fährt sie aus der Karte hinaus.
  Fahrt? get fluchtzug => !istDa || stelle == fall.weg.length - 1 ? null : netz.naechste(stadt, fall.weg[stelle + 1].stadt, fall.weg[stelle].ab);
  int get abfahrtElster => fall.weg[stelle].ab + (getan.contains('$stadt pfeife') ? 30 : 0);

  void vergehe(int minuten) {
    zeit += minuten;
    if (zeit >= fall.frist + (getan.contains('${fall.weg.last.stadt} pfeife') ? 30 : 0) && !vorbei) ausgang = Ausgang.entwischt;
  }

  // --- In der Stadt ---

  bool besucht(int ort) => getan.contains('$stadt $ort');
  bool gefragt(int ort, bool wohin) => _beantwortet('$stadt $ort ${wohin ? 'wohin' : 'wer'}');

  /// Eine Antwort veraltet: War die Elster eben noch da und ist nun weg, oder kommt sie erst nach einem an, darf man
  /// noch einmal fragen.
  bool _beantwortet(String was) => getan.contains(was) && !(getan.contains('$was eben') && warDa) && !(getan.contains('$was niemand') && aufDerSpur && zeit >= fall.weg[stelle].an);
  void _hake(String was, Notiz n) {
    getan
      ..add(was)
      ..remove('$was eben')
      ..remove('$was niemand');
    if (n.art == Notizart.eben || n.art == Notizart.gleis) getan.add('$was eben');
    if (n.art == Notizart.niemand) getan.add('$was niemand');
  }
  int fragen(int ort) => (gefragt(ort, true) ? 1 : 0) + (gefragt(ort, false) ? 1 : 0);

  /// Hineingehen kostet eine Stunde, die erste Frage ist dabei. [kanne]: Eine Tasse Kaffee öffnet auch nach Schluss.
  void betritt(int ort, Ortsart art, {bool kanne = false}) {
    if (besucht(ort)) return;
    assert(art.offen(zeit) || kanne);
    if (kanne) sachen.remove(Sache.kanne);
    getan.add('$stadt $ort');
    vergehe(60);
  }

  int fragekosten(int ort) => fragen(ort) == 0 ? 0 : 30;

  Notiz frage(int ort, {required bool wohin, bool brot = false}) {
    final kosten = brot ? 0 : fragekosten(ort);
    if (brot) sachen.remove(Sache.brot);
    final n = _antwort(ort, wohin);
    _hake('$stadt $ort ${wohin ? 'wohin' : 'wer'}', n);
    _merke(n);
    vergehe(kosten);
    return n;
  }

  Notiz _antwort(int ort, bool wohin) {
    final i = stelle, w = fall.zufall('$stadt $ort $wohin', 1 << 20);
    if (i < 0 || zeit < fall.weg[i].an) return Notiz(Notizart.niemand, stadt, a: w, ort: ort);
    final z = fall.zeugnis(i, ort), letzte = i == fall.weg.length - 1;
    if (wohin) {
      if (istDa || letzte) return Notiz(Notizart.eben, stadt, a: w, ort: ort);
      return Notiz(Notizart.satz, stadt, wort: z.gelogen ? fall.falschesZiel(i) : fall.weg[i + 1].stadt, a: z.fakt, b: w, ort: ort);
    }
    return Notiz(Notizart.zeichen, stadt, a: z.zeichen.index, b: z.gelogen ? fall.falschesZeichen(i, z.zeichen) : fall.person[z.zeichen.index], c: w, ort: ort);
  }

  void _merke(Notiz n) {
    notizen.add(n);
    if (n.art == Notizart.zeichen) {
      final z = Zeichen.values[n.a];
      if (brief[z] == null) brief = brief.mit(z, n.b);
    }
  }

  /// Von jemandem mit Feder, und man hat es gemerkt.
  bool gelogen(Notiz n) => n.ort >= 0 && getan.contains('${n.stadt} ${n.ort} ertappt');

  /// Widersprechen sich zwei Aussagen über dieses Zeichen?
  bool strittig(Zeichen z) => {for (final n in notizen) if (n.art == Notizart.zeichen && n.a == z.index && !gelogen(n)) n.b}.length > 1;

  /// Trägt hier jemand eine Elsternfeder?
  bool feder(int ort) => aufDerSpur && fall.helfer[stelle] == ort;
  bool ertappt(int ort) => getan.contains('$stadt $ort ertappt');

  /// Man hat die Feder gesehen: Was hier gesagt wurde, zählt nicht mehr. Dafür rutscht eine Wahrheit heraus.
  Notiz? ertappe(int ort) {
    if (!getan.add('$stadt $ort ertappt')) return null;
    for (final n in notizen) {
      if (n.art == Notizart.zeichen && n.stadt == stadt && n.ort == ort && brief[Zeichen.values[n.a]] == n.b) {
        final sonst = [for (final x in notizen) if (x.art == Notizart.zeichen && x.a == n.a && !gelogen(x)) x.b];
        brief = brief.mit(Zeichen.values[n.a], sonst.firstOrNull);
      }
    }
    return _neuesZeichen() ?? _neuerSatz();
  }

  bool gestrichen(String ziel) => getan.contains('nein $stadt $ziel');
  void streiche(String ziel) => getan.remove('nein $stadt $ziel') ? null : getan.add('nein $stadt $ziel');

  /// Man weiß, dass sie gerade hier ist: Jemand hat es gesagt.
  bool get weissDassDa => istDa && notizen.any((n) => n.stadt == stadt && (n.art == Notizart.eben || n.art == Notizart.gleis));

  bool get traegerGefragt => _beantwortet('$stadt traeger');

  /// Der Gepäckträger ist immer da: eine halbe Stunde für Richtung und Vorsprung.
  Notiz frageTraeger() {
    final i = stelle;
    final Notiz n;
    if (i < 0 || zeit < fall.weg[i].an) {
      n = Notiz(Notizart.niemand, stadt, a: fall.zufall('$stadt traeger', 1 << 20));
    } else if (istDa) {
      n = Notiz(Notizart.gleis, stadt, a: fall.weg[i].ab, b: 1 + fall.zufall('$stadt gleis', 9));
    } else if (i == fall.weg.length - 1) {
      n = Notiz(Notizart.eben, stadt);
    } else {
      final nach = fall.weg[i + 1].stadt;
      n = Notiz(Notizart.richtung, stadt, a: netz.richtung(stadt, nach).index, b: netz.uebersWasser(stadt, nach) ? 1 : 0, c: math.max(1, ((zeit - fall.weg[i].ab) / 60).round()));
    }
    _hake('$stadt traeger', n);
    _merke(n);
    vergehe(30);
    return n;
  }

  /// Etwas, das herumlag, ist gelöst: ein Zeichen und noch ein Satz über die nächste Stadt.
  List<Notiz> fundGeloest() {
    getan.add('$stadt fund');
    final aus = [?_neuesZeichen(), ?_neuerSatz()];
    vergehe(30);
    return aus;
  }

  Notiz? _neuesZeichen() {
    final offen = [for (final z in fall._reihe) if (brief[z] == null) z];
    if (offen.isEmpty) return null;
    final n = Notiz(Notizart.zeichen, stadt, a: offen.first.index, b: fall.person[offen.first.index], c: notizen.length);
    _merke(n);
    return n;
  }

  /// Die Stadt, aus der die Spur weiterführt: die letzte auf dem Weg, in der man war.
  int get letzteSpur => [for (final s in route) fall.stelle(s)].fold(0, math.max);

  Notiz? _neuerSatz() {
    final i = letzteSpur;
    if (i >= fall.weg.length - 1) return null;
    final n = Notiz(Notizart.satz, stadt, wort: fall.weg[i + 1].stadt, a: fall.zugabe(i, zugabe++ % 3), b: notizen.length);
    _merke(n);
    return n;
  }

  void nimm(Sache s) {
    if (sachen.length >= taschen) sachen.removeAt(0);
    sachen.add(s);
  }

  /// Das Telegramm an die Zentrale: Ist man auf der Spur?
  bool telegramm() {
    sachen.remove(Sache.telegramm);
    getan.add('$stadt telegramm');
    return aufDerSpur;
  }

  /// Bis wann man wartet oder schläft.
  void warteBis(int wann) => vergehe(math.max(0, wann - zeit));

  // --- Unterwegs ---

  /// Steigt ein. Mit dem Güterzugschein geht es sofort los, mit der Heizerkappe schneller.
  Fahrt steigEin(Fahrt f, {bool gueter = false, bool heizer = false}) {
    var ab = f.ab, dauer = f.an - f.ab;
    if (gueter) {
      sachen.remove(Sache.gueter);
      ab = zeit;
    }
    if (heizer) {
      sachen.remove(Sache.heizer);
      dauer = (dauer * 0.07).round() * 10;
    }
    stadt = f.nach;
    route.add(stadt);
    geklopft.clear();
    falsch.clear();
    vergehe(ab + dauer - zeit);
    return (von: f.von, nach: f.nach, ab: ab, an: ab + dauer, art: f.art, gleis: f.gleis);
  }

  /// Was eine Entscheidung im Abteil bewirkt. Gibt zurück, was dabei ins Notizbuch kam.
  Notiz? wirke(String wirkung) {
    switch (wirkung) {
      case 'nichts':
        return null;
      case 'spaeter':
        vergehe(30);
        return null;
      case 'frueher':
        zeit -= 30;
        return null;
      case 'merkmal':
        return _neuesZeichen();
      case 'ziel':
        return _neuerSatz();
      default:
        nimm(Sache.values.byName(wirkung));
        return null;
    }
  }

  // --- Zugriff ---

  bool get kannZugreifen => istDa && zeit < abfahrtElster;
  late List<Reisende> _zug = const [];
  int _zugVon = -1;
  List<Reisende> get zug {
    if (_zugVon != stelle) {
      _zug = fall.zug(stelle);
      _zugVon = stelle;
    }
    return _zug;
  }

  void pfeife() {
    sachen.remove(Sache.pfeife);
    getan.add('$stadt pfeife');
  }

  void klopfe(int i, {bool vierkant = false}) {
    if (!geklopft.add(i)) return;
    if (vierkant) {
      sachen.remove(Sache.vierkant);
    } else {
      vergehe(10);
    }
  }

  /// Wahr, wenn es die Elster war. Wer danebengreift, verliert eine Stunde mit Entschuldigungen.
  bool greifZu(int i) {
    if (zug[i].elster) {
      ausgang = Ausgang.gefasst;
      return true;
    }
    falsch.add(i);
    vergehe(60);
    return false;
  }

  /// Nach drei Beschwerden fährt der Zug, und die Elster sitzt darin.
  bool get zugWeg => !vorbei && (falsch.length >= 3 || zeit >= abfahrtElster);


  /// Der Zug ist weg. Auf dem Schild am letzten Wagen steht, wohin.
  void verpasst() {
    final nach = stelle + 1 < fall.weg.length ? fall.weg[stelle + 1].stadt : null;
    vergehe(math.max(0, abfahrtElster - zeit));
    geklopft.clear();
    falsch.clear();
    if (nach != null) _merke(Notiz(Notizart.abteil, stadt, wort: nach));
  }

  int get sterne => ausgang == Ausgang.gefasst ? fall.sterneUm(zeit) : 0;

  Map<String, Object?> toJson() => {
    'saat': fall.saat,
    'stufe': fall.stufe,
    'start': fall.weg.first.stadt,
    'dieb': fall.dieb,
    'stadt': stadt,
    'zeit': zeit,
    'route': route,
    'notizen': [for (final n in notizen) n.toJson()],
    'sachen': [for (final s in sachen) s.name],
    'brief': brief.werte,
    'getan': getan.toList(),
    'begegnet': begegnet,
    'geklopft': geklopft.toList(),
    'falsch': falsch.toList(),
    'zugabe': zugabe,
  };

  static Jagd aus(Map<Object?, Object?> j, Netz netz, List<List<int>> bande) {
    List<T> liste<T>(String was) => (j[was]! as List).cast<T>();
    return Jagd(Fall.lose(netz, bande, saat: j['saat']! as int, stufe: j['stufe']! as int, start: j['start']! as String, dieb: j['dieb']! as int))
      ..stadt = j['stadt']! as String
      ..zeit = j['zeit']! as int
      ..route = liste<String>('route').toList()
      ..notizen.addAll([for (final n in liste<List<Object?>>('notizen')) Notiz.aus(n)])
      ..sachen.addAll([for (final s in liste<String>('sachen')) Sache.values.byName(s)])
      ..brief = Steckbrief(liste<int?>('brief').toList())
      ..getan.addAll(liste<String>('getan'))
      ..begegnet.addAll(liste<int>('begegnet'))
      ..geklopft.addAll(liste<int>('geklopft'))
      ..falsch.addAll(liste<int>('falsch'))
      ..zugabe = j['zugabe']! as int;
  }
}
