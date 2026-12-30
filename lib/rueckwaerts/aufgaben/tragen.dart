import 'dart:math' as math;
import 'dart:ui';

import '../../geschichte/auftakt/fussgaenger.dart';
import '../aufgabe.dart';
import '../farben.dart';

enum Hindernis {
  /// Schläft auf dem Boden: darüber hinweg.
  hund(2),

  /// Hängt tief: darunter hindurch.
  leuchter(0),
  hocker(2),
  waesche(0);

  const Hindernis(this.braucht);

  /// Wie hoch man tragen muss, von null bis zwei.
  final int braucht;
}

/// Zu zweit eine Truhe durch den Flur, obendrauf eine Vase. Wer vorn geht, geht rückwärts und sieht nichts kommen. Wer
/// hinten geht, sieht über die Truhe hinweg nur, was vor der anderen Person liegt, aber nicht die eigenen Füße.
///
/// Rolle null geht vorn. Züge: `vorbei Nummer Gut` von jeder Person für jedes Hindernis.
class Tragen extends Aufgabe {
  Tragen(super.saat, super.stufe) {
    final z = wuerfel();
    var t = 4.2;
    for (var i = 0; i < zahl; i++) {
      hindernisse.add((um: t, was: Hindernis.values[z.nextInt(Hindernis.values.length)]));
      // Nie so, dass die eine Person hoch muss, während die andere gerade tief muss.
      t += z.nextInt(3) == 0 ? 5.5 + z.nextDouble() * 0.6 : 3.0 + z.nextDouble() * 0.6 - stufe * 0.1;
    }
  }

  late final int zahl = 7 + stufe;

  /// Bühnenmaße je Sekunde, und wo die beiden stehen.
  static const tempo = 40.0, vorn = 290.0, hinten = 112.0, abstand = (vorn - hinten) / tempo;

  /// Wann die Person vorn da ist. Hinten ist man [abstand] Sekunden später dran.
  final List<({double um, Hindernis was})> hindernisse = [];
  double wann(int i, int rolle) => hindernisse[i].um + rolle * abstand;

  final List<Set<int>> vorbei = [{}, {}];
  @override
  bool get fertig => vorbei.every((v) => v.length == zahl);
  @override
  double get anteil => (vorbei[0].length + vorbei[1].length) / (2 * zahl);
  @override
  bool darf(int rolle, List<Object?> was) => switch (was) { ['vorbei', final int i, final int gut] => i >= 0 && i < zahl && (gut == 0 || gut == 1) && !vorbei[rolle].contains(i), _ => false };
  @override
  int tu(int rolle, List<Object?> was) {
    vorbei[rolle].add(was[1]! as int);
    return 1 - (was[2]! as int);
  }
}

class TragenPosten extends Posten {
  TragenPosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Tragen aufgabe;

  /// Wie hoch hier und drüben getragen wird, und wie es gerade aussieht.
  int hoehe = 1, drueben = 1;
  double _zeigtSelbst = 1, _zeigtDrueben = 1, rutscht = 0, _au = 9, _klirr = 9;
  int _naechstes = 0;
  bool _passt = false;

  @override
  List<String> get rufe => const ['hoch', 'mitte', 'tief'];

  void trage(int h) {
    final neu = h.clamp(0, 2);
    if (neu == hoehe) return;
    hoehe = neu;
    funk.klang('heben', 0.5);
    zeig(['h', hoehe]);
  }

  @override
  void tick(double dt) {
    _au += dt;
    _klirr += dt;
    _zeigtSelbst += (hoehe - _zeigtSelbst) * klemm(dt * 9);
    _zeigtDrueben += (drueben - _zeigtDrueben) * klemm(dt * 9);
    if (_naechstes < aufgabe.zahl) {
      final ab = t - aufgabe.wann(_naechstes, rolle);
      if (ab > -0.28 && hoehe == aufgabe.hindernisse[_naechstes].was.braucht) _passt = true;
      if (ab > 0.28) {
        if (!_passt) {
          _au = 0;
          funk.klang('rums', 0.8);
        }
        funk.tu(['vorbei', _naechstes, _passt ? 1 : 0]);
        _naechstes++;
        _passt = false;
      }
    }
    // Steht die Truhe zu schief, rutscht die Vase. Nur ein Gerät zählt das, sonst gäbe es zwei Scherbenhaufen.
    rutscht = klemm(rutscht + ((hoehe - drueben).abs() == 2 ? dt / 1.5 : -dt * 1.5));
    if (rutscht >= 1) {
      rutscht = 0;
      _klirr = 0;
      funk.klang('klirr', 0.8);
      if (rolle == 0) funk.tu(const ['laut', 2]);
    }
  }

  @override
  void wink(List<Object?> was) {
    if (was case ['h', final num hoch]) drueben = hoch.toInt().clamp(0, 2);
  }

  @override
  void druck(Offset? wo) {
    if (wo == null) return trage(1);
    trage(hoehe + (wo.dy < 200 ? 1 : -1));
  }

  @override
  void wisch(Seite s) => trage(hoehe - s.y.round());

  /// Was hier zu sehen ist: hinten nur, was noch vor der anderen Person liegt, vorn nur, was schon an ihr vorbei ist.
  bool sieht(double x) => rolle == 1 ? x > Tragen.vorn - 26 && x < 412 : x < Tragen.vorn - 6 && x > -40;

  double ortVon(int i) => Tragen.vorn + (aufgabe.hindernisse[i].um - t) * Tragen.tempo;

  static const _boden = 330.0;

  @override
  Object get hintenVon => 0;
  @override
  void maleHinten(Canvas c, Rect ganz) => zimmer(c, ganz, _boden - 22);

  void _hindernis(Canvas c, Hindernis was, double x) {
    switch (was) {
      case Hindernis.hund:
        c.boden(Offset(x, _boden + 2), 84, 0.2);
        c.oval(Rect.fromLTRB(x - 36, _boden - 30, x + 26, _boden + 2), const Color(0xFFB98A5E));
        c.kreis(Offset(x + 28, _boden - 14), 15, const Color(0xFFCB9C6E));
        c.oval(Rect.fromLTRB(x + 14, _boden - 24, x + 26, _boden), const Color(0xFF8A6040));
        c.kreis(Offset(x + 42, _boden - 12), 4, Nacht.tinte);
        c.strich(Offset(x + 28, _boden - 17), Offset(x + 34, _boden - 17), 2, Nacht.tinte);
        for (var i = 0; i < 2; i++) {
          final z = (t * 0.7 + i * 0.5) % 1;
          c.zug(Path()..addPolygon([Offset(x + 34 + z * 12, _boden - 36 - z * 26), Offset(x + 42 + z * 12, _boden - 36 - z * 26), Offset(x + 34 + z * 12, _boden - 27 - z * 26), Offset(x + 42 + z * 12, _boden - 27 - z * 26)], false), 2.4, Nacht.blass.withValues(alpha: 1 - z));
        }
      case Hindernis.hocker:
        c.boden(Offset(x, _boden + 2), 62, 0.2);
        c.strich(Offset(x - 16, _boden - 24), Offset(x - 22, _boden), 6, const Color(0xFF9A6239));
        c.strich(Offset(x + 16, _boden - 24), Offset(x + 22, _boden), 6, const Color(0xFF9A6239));
        c.block(Rect.fromLTRB(x - 27, _boden - 36, x + 27, _boden - 22), const Color(0xFFC98652), rund: 5);
      case Hindernis.leuchter:
        c.strich(Offset(x, -400), Offset(x, 92), 3.4, Nacht.kante);
        c.zug(Path()..addArc(Rect.fromLTRB(x - 36, 66, x + 36, 128), 0, math.pi), 6, const Color(0xFFD9A54A));
        for (final d in const [-36.0, 0.0, 36.0]) {
          c.kasten(Rect.fromLTRB(x + d - 4, d == 0 ? 104 : 78, x + d + 4, d == 0 ? 126 : 100), Nacht.papier, 2);
          c.ball(Offset(x + d, d == 0 ? 132 : 104), 6, const Color(0xFFD9A54A));
        }
      case Hindernis.waesche:
        c.zug(
          Path()
            ..moveTo(x - 62, 74)
            ..quadraticBezierTo(x, 96, x + 62, 74),
          3,
          Nacht.kante,
        );
        c.block(Rect.fromLTRB(x - 36, 84, x - 6, 134), Nacht.papier, rund: 4);
        c.block(Rect.fromLTRB(x + 2, 86, x + 34, 128), const Color(0xFFE28BA6), rund: 4);
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    for (var i = 0; i < aufgabe.zahl; i++) {
      final x = ortVon(i);
      if (sieht(x)) _hindernis(c, aufgabe.hindernisse[i].was, x);
    }
    final hv = rolle == 0 ? _zeigtSelbst : _zeigtDrueben, hh = rolle == 0 ? _zeigtDrueben : _zeigtSelbst;
    double griff(double h) => _boden - 58 - h * 34;
    final wackelt = _au < 0.4 ? math.sin(_au * 60) * 5 : 0.0;
    void figur(double x, double h, int wer, {required bool links}) {
      const mass = 5.4;
      final beugt = klemm(1 - h) * 0.42, y = (griff(h) - _boden) / mass;
      c.um(Offset(x + (wer == rolle ? wackelt : 0), _boden), 0, gross: mass, spiegel: links, () {
        Fussgaenger(funk.look[wer], karton: false).male(c, weg: links ? -t * 5 : t * 5, tempo: 0.55, licht: 0.75, zeit: t, beugt: beugt, hand: Offset(7.6, y), andere: Offset(7.2, y + 0.6));
      });
    }

    figur(Tragen.hinten - 26, hh, 1, links: false);
    figur(Tragen.vorn + 26, hv, 0, links: true);
    // Die Truhe dazwischen, so schief, wie die beiden sie halten.
    final a = Offset(Tragen.hinten + 12, griff(hh)), b = Offset(Tragen.vorn - 12, griff(hv)), m = (a + b) / 2, dreh = (b - a).direction;
    c.um(m, dreh, () {
      c.block(const Rect.fromLTRB(-84, -14, 84, 40), const Color(0xFF8C5531), rund: 6);
      c.kasten(const Rect.fromLTRB(-84, -18, 84, -8), const Color(0xFFB97A48), 4);
      for (final x in const [-56.0, 56.0]) {
        c.kasten(Rect.fromLTRB(x - 6, -18, x + 6, 40), const Color(0xFFD9A54A));
      }
      c.kasten(const Rect.fromLTRB(-9, -4, 9, 14), const Color(0xFFD9A54A), 3);
      final schief = hv > hh ? -1.0 : 1.0, weg = _klirr < 1.2 ? 0.0 : schief * rutscht * 74;
      maleZierrat(c, Zierrat.vase, Muster.punkte, Offset(weg, -18), 0.9);
      if (rutscht > 0.15) c.drawArc(Rect.fromCircle(center: Offset(weg, -50), radius: 40), -math.pi / 2, rutscht * 2 * math.pi, false, stift(Nacht.rot, 6));
    });
    // Wovon man selbst nichts sieht, liegt im Dunkeln.
    if (rolle == 1) {
      // Nach rechts läuft es in schmalen Streifen aus, das spart eine eigene Ebene.
      void dunkel(double links, double rechts, double stark) {
        final r = Rect.fromLTRB(links, _boden - 70, rechts, ganz.bottom);
        c.drawRect(
          r,
          Paint()
            ..isAntiAlias = false
            ..shader = Gradient.linear(r.topCenter, r.bottomCenter, [Nacht.tief.withValues(alpha: 0), Nacht.tief.withValues(alpha: 0.96 * stark), Nacht.tief.withValues(alpha: stark)], [0, 58 / r.height, 1]),
        );
      }

      dunkel(ganz.left, 190, 1);
      for (var i = 0; i < 16; i++) {
        dunkel(190 + i * 7, 197 + i * 7, 1 - (i + 1) / 17);
      }
    } else {
      final r = Rect.fromLTRB(Tragen.vorn + 58, ganz.top, ganz.right, ganz.bottom);
      c.verlauf(r, const [Color(0x000B1026), Color(0xF20B1026)], quer: true);
    }
    // Die drei Höhen am Rand, die eigene hell.
    final x = rolle == 0 ? 378.0 : 22.0;
    for (var i = 0; i < 3; i++) {
      final o = Offset(x, 236 - i * 40.0);
      c.kreis(o, 13, i == hoehe ? Nacht.lampe : Nacht.moebel);
      if (i != 1) pfeil(c, o, i == 2 ? -math.pi / 2 : math.pi / 2, 0.28, i == hoehe ? Nacht.tinte : Nacht.kante);
    }
    if (_au < 0.7) c.funkel(Offset(rolle == 0 ? Tragen.vorn + 20 : Tragen.hinten - 20, 170), 34 * (1 - _au / 0.7) + 8, Nacht.rot);
  }
}

/// Oma trägt mit. Sie ruft, was sie kommen sieht, und tut, was man ihr zuruft.
class TragenKopf extends Kopf {
  TragenKopf(this.p, super.saat);
  @override
  final TragenPosten p;
  int _gerufen = 0;
  double _tut = -1;
  int _will = 1;

  @override
  void gerufen(String ruf) {
    _will = switch (ruf) { 'hoch' => 2, 'tief' => 0, _ => 1 };
    _tut = t + 0.18 + z.nextDouble() * 0.22;
  }

  @override
  void denke(double dt) {
    if (_tut >= 0 && t > _tut) {
      p.trage(_will);
      _tut = -1;
    }
    final a = p.aufgabe, du = 1 - p.rolle;
    if (_gerufen >= a.zahl) return;
    final rest = a.wann(_gerufen, du) - p.t;
    if (rest > 1.9) return;
    final was = a.hindernisse[_gerufen].was;
    _gerufen++;
    p.funk.rufe(was.braucht == 2 ? 'hoch' : 'tief');
    sag('tragen_${was.name}');
    // Danach wieder gerade, sonst rutscht die Vase.
    p.nach(rest + 0.7, () => p.funk.rufe('mitte'));
  }
}
