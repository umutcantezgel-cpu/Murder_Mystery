import 'dart:math' as math;

import '../l10n/lookup.dart';
import 'aufgabe.dart';
import 'dienst.dart';
import 'pinsel.dart';
import 'spielwerk.dart';
import 'vorrat.dart';
import 'werk.dart';
import 'zeichen.dart';

Brettstand neuesBrett(Butlervorrat v) => Brettstand(namen: [for (final z in Zimmer.values) v.zimmer[z]!], haupt: v.hauptgang);

/// Welche Glocke zu [id] gehört; minus eins ist die große.
int glockeFuer(Butlervorrat v, String id) => v.auftraege[id]!.zimmer?.index ?? -1;

/// Eine Person und ein Haus: Abend, Dienst des Tages, Überstunden oder Übungsraum.
class Dienstlauf extends Ablauf {
  Dienstlauf(this.dienst, this.v, this.l, {required this.kennt});
  final Dienst dienst;
  final Butlervorrat v;
  final L l;

  /// Was schon einmal gelungen ist, braucht keine Anleitung mehr.
  final bool Function(String id) kennt;
  final _gezeigt = <String>{};
  bool _gewaschen = false;

  @override
  bool get fertig => dienst.fertig;

  @override
  List<Zwischenspiel> zwischen() {
    final d = dienst, id = d.jetzt, neu = !kennt(id) && _gezeigt.add(id), letztes = d.ergebnis.lastOrNull?.$2, uebt = d.plan.art == Dienstart.uebung;
    Brettstand stand() => neuesBrett(v)
      ..flecken = d.flecken
      ..handschuhe = uebt ? 3 : Dienst.handschuhe
      ..zahl = d.laenge == null ? l.but_klingel(d.nr + 1) : l.but_zahl(math.min(d.nr + 1, d.laenge!), d.laenge!)
      ..frisch = letztes == false
      ..gewaschen = _gewaschen
      ..satz = letztes == null ? '' : v.worte(letztes ? 'ja' : 'nein')[(d.nr * 5 + d.flecken) % v.worte(letztes ? 'ja' : 'nein').length];
    final auftrag = v.auftraege[id]!, haupt = d.haupt;
    _gewaschen = false;
    return [
      if (d.schneller)
        (
          brett: stand()
            ..schneller = true
            ..schnell = l.but_schneller,
          dauer: 1.35,
          wartet: false,
        ),
      (
        brett: stand()
          ..klingelt = glockeFuer(v, id)
          ..frisch = letztes == false && !d.schneller
          ..wie = neu || haupt ? auftrag.wie : ''
          ..griff = neu || haupt ? baue(id, d.los(v)).griff : null,
        dauer: neu || haupt ? 6 : (d.nr == 0 ? 2.1 : math.max(1.1, 1.75 / d.tempo())),
        wartet: neu && d.nr < 3 || haupt,
      ),
    ];
  }

  @override
  ({String id, Los los, double tempo, String befehl}) aufgabe() => (id: dienst.jetzt, los: dienst.los(v), tempo: dienst.tempo(), befehl: v.auftraege[dienst.jetzt]!.befehl);

  @override
  void merke(List<({bool gut, double zeit})> aus) => _gewaschen = dienst.merke(aus.single.gut);
}

/// Alle Aufgaben gemischt, immer wieder, ohne dass dieselbe zweimal kurz nacheinander kommt.
class _Stapel {
  _Stapel(this._z);
  final math.Random _z;
  final _liste = <String>[];
  String _zuletzt = '';

  String zieh() {
    if (_liste.isEmpty) {
      _liste.addAll([...kleine]..shuffle(_z));
      if (_liste.last == _zuletzt) _liste.insert(0, _liste.removeLast());
    }
    return _zuletzt = _liste.removeLast();
  }
}

/// Reihum an einem Gerät: Jede Klingel gilt der nächsten Person. Wer drei Flecken hat, scheidet aus.
class Reihumlauf extends Ablauf {
  Reihumlauf(this.namen, this.v, this.l, int saat) : _z = math.Random(saat), flecken = List.filled(namen.length, 0);
  final List<String> namen;
  final Butlervorrat v;
  final L l;
  final math.Random _z;
  late final _stapel = _Stapel(_z);
  static const handschuhe = 3;

  final List<int> flecken;

  /// In welcher Reihenfolge jemand ausgeschieden ist, dazu wie viele Aufgaben gelungen sind.
  final raus = <int>[];
  late final geschafft = List.filled(namen.length, 0);
  final ergebnis = <(String, bool)>[];
  int dran = 0, runde = 0;
  int? _ebenRaus;
  bool _erste = true;
  late String _id = _stapel.zieh();

  bool lebt(int i) => flecken[i] < handschuhe;
  int get uebrig => [for (var i = 0; i < namen.length; i++) if (lebt(i)) i].length;
  @override
  bool get fertig => uebrig <= 1;
  int get sieger => [for (var i = 0; i < namen.length; i++) i].firstWhere(lebt, orElse: () => raus.last);

  /// Die Besten zuerst.
  List<int> get rang => [sieger, ...raus.reversed.where((i) => i != sieger)];

  double get tempo => math.min(2.2, 1 + runde * 0.09);
  int get _schwer => runde < 3 ? 0 : (runde < 6 ? 1 : 2);

  @override
  List<Zwischenspiel> zwischen() {
    Brettstand stand() => neuesBrett(v)
      ..handschuhe = handschuhe
      ..flecken = flecken[dran];
    final aus = _ebenRaus, neu = _erste;
    _ebenRaus = null;
    _erste = false;
    return [
      if (aus != null)
        (
          brett: stand()
            ..flecken = handschuhe
            ..ruf = l.but_raus(namen[aus]),
          dauer: 2,
          wartet: false,
        ),
      (
        brett: stand()
          ..ruf = l.but_dran(namen[dran])
          ..klingelt = glockeFuer(v, _id)
          ..satz = neu || runde == 0 || aus != null ? l.but_nehmen : '',
        dauer: math.max(1.7, 3.2 - runde * 0.22),
        // Solange sich alle noch zurechtsetzen, wartet die Glocke.
        wartet: runde == 0 || aus != null,
      ),
    ];
  }

  @override
  ({String id, Los los, double tempo, String befehl}) aufgabe() => (id: _id, los: (schwer: _schwer, z: _z, worte: v.worte), tempo: tempo, befehl: v.auftraege[_id]!.befehl);

  @override
  void merke(List<({bool gut, double zeit})> aus) {
    final gut = aus.single.gut;
    ergebnis.add((_id, gut));
    if (gut) {
      geschafft[dran]++;
    } else if (++flecken[dran] >= handschuhe) {
      raus.add(dran);
      _ebenRaus = dran;
    }
    if (fertig) return;
    do {
      dran = (dran + 1) % namen.length;
      if (dran == 0) runde++;
    } while (!lebt(dran));
    _id = _stapel.zieh();
  }
}

/// Zu zweit gleichzeitig. Geschafft ist ein Punkt, als Erste geschafft sind zwei.
class Duelllauf extends Ablauf {
  Duelllauf(this.namen, this.v, this.l, int saat) : _z = math.Random(saat);
  final List<String> namen;
  final Butlervorrat v;
  final L l;
  final math.Random _z;
  late final _stapel = _Stapel(_z);
  static const ziel = 10;

  @override
  int get plaetze => 2;
  final punkte = [0, 0];

  /// Was zuletzt dazukam, null vor der ersten Klingel.
  List<int>? zuletzt;
  final ergebnis = <(String, bool)>[];
  int nr = 0;
  late String _id = _stapel.zieh();

  @override
  bool get fertig => punkte[0] != punkte[1] && math.max(punkte[0], punkte[1]) >= ziel;
  int get sieger => punkte[0] > punkte[1] ? 0 : 1;

  @override
  List<Zwischenspiel> zwischen() => [
    (
      brett: neuesBrett(v)
        ..klingelt = glockeFuer(v, _id)
        ..satz = v.zimmer[v.auftraege[_id]!.zimmer] ?? '',
      dauer: nr == 0 ? 3 : 2.3,
      wartet: nr == 0,
    ),
  ];

  @override
  ({String id, Los los, double tempo, String befehl}) aufgabe() => (id: _id, los: (schwer: nr < 5 ? 0 : (nr < 11 ? 1 : 2), z: _z, worte: v.worte), tempo: math.min(1.7, 1 + nr ~/ 3 * 0.1), befehl: v.auftraege[_id]!.befehl);

  @override
  void merke(List<({bool gut, double zeit})> aus) {
    final neu = [for (final a in aus) a.gut ? 1 : 0], um = aus[0].zeit - aus[1].zeit;
    // Ein Wimpernschlag entscheidet nichts.
    if (um.abs() > 0.06) {
      final flink = um < 0 ? 0 : 1;
      if (aus[flink].gut) neu[flink]++;
    }
    for (var i = 0; i < 2; i++) {
      punkte[i] += neu[i];
      ergebnis.add((_id, aus[i].gut));
    }
    zuletzt = neu;
    nr++;
    _id = _stapel.zieh();
  }
}
