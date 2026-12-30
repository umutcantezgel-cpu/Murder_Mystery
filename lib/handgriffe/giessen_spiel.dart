import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

enum Giessereignis { daneben, ueberlaufen, leer, woanders, zerfallen, satt }

/// Etwas in der Blumenerde. Unter einem Klumpen kommt es erst heraus, wenn das Wasser ihn aufgelöst hat, ein schiefes
/// Schild sieht man gleich, alles andere, sobald die Erde satt ist.
class Topffund {
  Topffund(this.angaben) : ort = _ort(angaben);

  final Map<String, Object?> angaben;

  /// Auf der Erde: 0/0 ist die Mitte, der Rand liegt bei 1.
  final Offset ort;

  String get id => angaben.text('id');
  String get was => angaben.text('was');
  bool get noetig => angaben['noetig'] != false;
  bool get schief => angaben.ja('schief');
  bool get imKlumpen => angaben.ja('klumpen');

  bool frei = false, gefunden = false;

  /// Sekunden, seit es frei liegt und seit man es gefunden hat.
  double seitFrei = 0, seitFund = 0;

  bool get greifbar => frei && !gefunden && seitFrei > 0.5;

  static Offset _ort(Map<String, Object?> a) => Offset(a.zahl('x', 50) / 50 - 1, a.zahl('y', 50) / 50 - 1);
}

/// Ein Klumpen harter Erde. Er zerfällt, wenn er lange genug im Wasser liegt, unter dem Strahl schneller.
class Klumpen {
  Klumpen(this.ort, this.gross, [this.fund]);

  final Offset ort;
  final double gross;
  final Topffund? fund;
  double rest = 1;
}

/// Eine vertrocknete Pflanze gießen. Harte Erde nimmt das Wasser zuerst kaum an: Es steht, läuft in die Senken und
/// sinkt langsam ein. Wer zu viel auf eine Stelle gießt, gießt über den Rand.
class GiessSpiel extends ChangeNotifier {
  GiessSpiel(this.szene) {
    final zufall = math.Random(szene.zahl('samen', 7).round());
    for (final f in szene.liste('funde')) {
      final fund = Topffund(f);
      funde.add(fund);
      if (fund.schief) fund.frei = true;
      if (fund.imKlumpen) klumpen.add(Klumpen(fund.ort, 1.15, fund));
    }
    for (final o in const [Offset(-0.42, -0.2), Offset(0.62, -0.18), Offset(-0.1, 0.52), Offset(-0.62, 0.22)]) {
      if (klumpen.length < 4 && klumpen.every((k) => (k.ort - o).distance > 0.35) && funde.every((f) => (f.ort - o).distance > 0.22)) {
        klumpen.add(Klumpen(o, 0.7 + zufall.nextDouble() * 0.3));
      }
    }
    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final p = platz(i, j), r = p.distance;
        drin[j * n + i] = r <= 1.02 ? 1 : 0;
        // In der Mitte ist die Erde ein wenig höher, sonst uneben.
        hoehe[j * n + i] = 0.05 * (1 - r) + 0.035 * math.sin(p.dx * 5.1 + 1) * math.cos(p.dy * 4.3) + zufall.nextDouble() * 0.012;
      }
    }
    _zellen = drin.fold(0.0, (a, b) => a + b);
  }

  final Map<String, Object?> szene;
  final funde = <Topffund>[];
  final klumpen = <Klumpen>[];

  /// Die Erde als Gitter über dem Kreis: wie hoch sie liegt, wie viel Wasser darauf steht und wie nass sie ist.
  static const n = 19;
  final drin = Float64List(n * n), hoehe = Float64List(n * n), wasser = Float64List(n * n), nass = Float64List(n * n);
  late final double _zellen;

  static Offset platz(int i, int j) => Offset(i / (n - 1) * 2 - 1, j / (n - 1) * 2 - 1);

  /// So hoch steht der Topfrand über der Erde, und so viel Wasser passt in sie hinein.
  static const rand = 0.2, porig = 0.22;

  /// Eine volle Kanne reicht so viele Sekunden, und nach so vielen ist die Erde bei gutem Zielen satt.
  static const kannenzeit = 15.0, giesszeit = 9.5;

  /// Wohin das Wasser fällt. Außerhalb des Kreises geht es daneben.
  Offset ziel = const Offset(0.2, 0.1);
  bool haelt = false;
  double kipp = 0, kanne = 1, ueber = 0, daneben = 0;

  /// Wie weit die Pflanze sich aufgerichtet hat, 0 bis 1.
  double kraft = 0;
  double _holt = 0, _allein = 0, _seitMeldung = 9, _genug = 0;
  bool satt = false;
  int tipps = 0;

  double get strom => _holt > 0 || kanne <= 0 ? 0 : ((kipp - 0.45) / 0.55).clamp(0.0, 1.0);

  /// 0 bis 1, während jemand die Kanne neu füllt.
  double get holt => _holt / 1.8;
  bool get trifft => ziel.distance <= 1;
  bool get hilft => _allein > 0;
  double get feucht => _summe(nass) / _zellen;
  double get steht => _summe(wasser) / _zellen;
  bool get alles => funde.every((f) => f.gefunden || !f.noetig);
  bool get fertig => satt && alles && kraft > 0.97;

  double _summe(Float64List l) {
    var s = 0.0;
    for (var i = 0; i < l.length; i++) {
      if (drin[i] > 0) s += l[i];
    }
    return s;
  }

  void giesse(bool an) {
    haelt = an && !satt;
    if (an) _allein = 0;
    notifyListeners();
  }

  void ziele(Offset o) {
    ziel = o;
    notifyListeners();
  }

  /// Der Fund, der bei [o] liegt, höchstens [weit] entfernt.
  Topffund? bei(Offset o, double weit) {
    Topffund? naechster;
    var d = weit;
    for (final f in funde) {
      if (f.greifbar && (f.ort - o).distance <= d) {
        naechster = f;
        d = (f.ort - o).distance;
      }
    }
    return naechster;
  }

  void nimm(Topffund f) {
    f.gefunden = true;
    notifyListeners();
  }

  /// Ein paar Sekunden gießt es sich von allein, dort, wo es am trockensten ist. Ist alles satt, gibt es den nächsten Fund zurück.
  Topffund? tipp() {
    tipps++;
    if (satt) return funde.where((f) => f.greifbar && f.noetig).firstOrNull;
    _allein = 6;
    notifyListeners();
    return null;
  }

  /// Wo die Erde am meisten Wasser braucht: erst die trockenen Stellen, am Ende die Klumpen.
  Offset get trockenste {
    if (feucht > 0.6) {
      for (final k in klumpen) {
        if (k.rest > 0) return k.ort;
      }
    }
    var best = Offset.zero, wenig = 9.0;
    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final p = platz(i, j), k = j * n + i;
        if (p.distance > 0.8) continue;
        final w = nass[k] + wasser[k] * 4 + (p - ziel).distance * 0.12;
        if (w < wenig) {
          wenig = w;
          best = p;
        }
      }
    }
    return best;
  }

  List<Giessereignis> schritt(double dt) {
    final was = <Giessereignis>[];
    _seitMeldung += dt;
    var giesst = haelt;
    if (_allein > 0) {
      _allein -= dt;
      final hin = trockenste - ziel, weit = dt * 1.1;
      ziel += hin.distance <= weit ? hin : hin / hin.distance * weit;
      // Von allein wartet es, bis das Wasser versickert ist.
      giesst = steht < 0.05 && trifft && !satt;
    }
    if (_holt > 0) {
      _holt -= dt;
      if (_holt <= 0) kanne = 1;
      giesst = false;
    }
    kipp = (kipp + (giesst ? dt * 2.6 : -dt * 4)).clamp(0.0, 1.0);
    final s = strom;
    if (s > 0) {
      kanne = math.max(0, kanne - s * dt / kannenzeit);
      if (trifft) {
        _giesseAuf(ziel, s * dt * _zellen * porig * 1.12 / giesszeit);
        // Wer nur noch Schlamm gießt, hört, dass es woanders trocken ist.
        _genug = nass[_bei(ziel)] > 0.95 && feucht < 0.9 ? _genug + dt : 0;
        if (_genug > 2.5 && _seitMeldung > 4) {
          _genug = _seitMeldung = 0;
          was.add(Giessereignis.woanders);
        }
      } else {
        daneben += s * dt;
        if (_seitMeldung > 5 && daneben > 0.4) {
          _seitMeldung = 0;
          was.add(Giessereignis.daneben);
        }
      }
      if (kanne == 0) {
        _holt = 1.8;
        was.add(Giessereignis.leer);
      }
    }
    if (_fliesse(dt) && _seitMeldung > 5) {
      _seitMeldung = 0;
      was.add(Giessereignis.ueberlaufen);
    }
    for (final k in klumpen) {
      if (k.rest <= 0) continue;
      final i = _bei(k.ort), imStrahl = s > 0 && (k.ort - ziel).distance < 0.3;
      k.rest -= dt * (0.45 * nass[i] * (wasser[i] > 0.02 || nass[i] > 0.9 ? 1 : 0.2) + (imStrahl ? 0.5 * s : 0));
      if (k.rest <= 0) {
        k.rest = 0;
        k.fund?.frei = true;
        was.add(Giessereignis.zerfallen);
      }
    }
    if (!satt && feucht > 0.93 && klumpen.every((k) => k.rest <= 0)) {
      satt = true;
      haelt = false;
      _allein = 0;
      for (final f in funde) {
        f.frei = true;
      }
      was.add(Giessereignis.satt);
    }
    for (final f in funde) {
      if (f.frei) f.seitFrei += dt;
      if (f.gefunden) f.seitFund += dt;
    }
    final soll = satt ? 1.0 : 0.72 * math.pow(feucht, 1.4);
    kraft += (soll - kraft) * math.min(1, dt * 1.3);
    if (soll == 1 && kraft > 0.985) kraft = 1;
    notifyListeners();
    return was;
  }

  int _bei(Offset o) {
    int k(double v) => ((v + 1) / 2 * (n - 1)).round().clamp(0, n - 1);
    return k(o.dy) * n + k(o.dx);
  }

  void _giesseAuf(Offset o, double menge) {
    var summe = 0.0;
    final anteil = Float64List(n * n);
    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final k = j * n + i, d = (platz(i, j) - o).distanceSquared;
        if (drin[k] == 0 || d > 0.3) continue;
        summe += anteil[k] = math.exp(-d / 0.05);
      }
    }
    if (summe == 0) return;
    for (var k = 0; k < anteil.length; k++) {
      wasser[k] += anteil[k] / summe * menge;
    }
  }

  /// Wasser sucht sich seinen Weg und sinkt ein. Wahr, wenn es über den Rand läuft.
  bool _fliesse(double dt) {
    final gleich = math.min(0.24, dt * 7), zieht = dt * 0.3;
    void zwischen(int a, int b) {
      if (drin[a] == 0 || drin[b] == 0) return;
      final wa = wasser[a], wb = wasser[b];
      if (wa > 0 || wb > 0) {
        final d = (hoehe[a] + wa - hoehe[b] - wb) * gleich, f = d > 0 ? math.min(d, wa * 0.24) : -math.min(-d, wb * 0.24);
        wasser[a] -= f;
        wasser[b] += f;
      }
      // Feuchtes zieht ins Trockene.
      final na = nass[a], nb = nass[b];
      if (na > 0.5 || nb > 0.5) {
        final d = (na - nb) * zieht;
        nass[a] -= d;
        nass[b] += d;
      }
    }

    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final k = j * n + i;
        if (i + 1 < n) zwischen(k, k + 1);
        if (j + 1 < n) zwischen(k, k + n);
      }
    }
    var laeuft = false;
    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final k = j * n + i;
        if (drin[k] == 0) continue;
        // Trockene Erde lässt das Wasser erst stehen. Je feuchter sie ist, desto schneller trinkt sie.
        final sinkt = math.min(wasser[k], math.min((1 - nass[k]) * porig, dt * (0.012 + 0.04 * nass[k])));
        wasser[k] -= sinkt;
        nass[k] = math.min(1, nass[k] + sinkt / porig);
        if (nass[k] > 0.97) wasser[k] = math.max(0, wasser[k] - dt * 0.05);
        final hoch = hoehe[k] + wasser[k] - rand;
        if (hoch > 0 && platz(i, j).distance > 0.86) {
          final fort = math.min(wasser[k], hoch * math.min(1, dt * 5));
          wasser[k] -= fort;
          ueber += fort;
          laeuft = true;
        }
      }
    }
    return laeuft && ueber > 1;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: satt && alles,
    guete: !(satt && alles)
        ? 0
        : tipps == 0 && ueber < 6
        ? 3
        : tipps < 3
        ? 2
        : 1,
    gefunden: {for (final f in funde) if (f.gefunden) f.id, if (satt && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
