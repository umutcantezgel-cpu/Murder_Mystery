import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

enum Trockenereignis { nichts, brenzlig, kleiner, kurve, geschafft }

/// Ein nasser Hut vor einem heißen Ofen. Die Seite am Feuer trocknet, die anderen tropfen.
/// Der Tee ist nicht überall gleich tief eingezogen: Dunkle Seiten brauchen länger. Bleibt eine
/// trockene Seite zu lange vorn, riecht es, und der Hut geht schneller ein. Kleiner wird er in jedem Fall.
class TrocknenSpiel extends ChangeNotifier {
  TrocknenSpiel(this.szene);

  final Map<String, Object?> szene;

  static const seiten = 36;

  /// Der Ofen steht links, das ist die Richtung, aus der es warm ist.
  static const feuer = -math.pi / 2;

  /// Ab welcher Größe der Hut wem passt: der Dame, dem Kind, der Katze, dem Ei.
  static const groessen = [0.86, 0.6, 0.46, 0.0];

  final nass = [for (var i = 0; i < seiten; i++) 0.62 + 0.24 * math.sin(i * 4 * math.pi / seiten + 1) + 0.14 * math.sin(i * 2 * math.pi / seiten)], heiss = List<double>.filled(seiten, 0), braun = List<double>.filled(seiten, 0);
  double winkel = 0.5, schwung = 0, groesse = 1, zeit = 0, vorbei = 0, neigung = 0;
  double? _ziel;
  int tipps = 0, angebrannt = 0;
  double _naechsteKurve = 6;

  bool get geschafft => nass.every((n) => n <= 0);
  bool get fertig => geschafft && vorbei > 1.4;
  double get rest => nass.reduce((a, b) => a + b) / seiten;
  int get passt => groessen.indexWhere((g) => groesse >= g);

  /// Wie kräftig das Feuer gerade zieht, meist eins.
  double get glut => 1 + 0.12 * math.sin(zeit * 2.3) + 0.75 * math.pow(math.max(0, math.sin(zeit * 0.62 + 4)), 8);

  /// Wohin die Seite [i] gerade zeigt. Null heißt: nach vorn, zu dir.
  double richtung(int i) => winkel + i * 2 * math.pi / seiten;

  double _warm(int i) => math.pow(math.max(0, math.cos(richtung(i) - feuer)), 2.2).toDouble();

  /// Der Finger dreht am Hut, [d] im Bogenmaß.
  void drehe(double d, double dt) {
    if (geschafft) return;
    _ziel = null;
    winkel += d;
    if (dt > 0) schwung = (schwung * 0.6 + d / dt * 0.4).clamp(-7, 7);
    notifyListeners();
  }

  /// Die nasseste Seite ans Feuer.
  void tipp() {
    if (geschafft) return;
    tipps++;
    var beste = 0;
    double um(int i) => [for (var k = -3; k <= 3; k++) nass[(i + k) % seiten]].reduce((a, b) => a + b);
    for (var i = 1; i < seiten; i++) {
      if (um(i) > um(beste)) beste = i;
    }
    var weg = (feuer - richtung(beste)) % (2 * math.pi);
    if (weg > math.pi) weg -= 2 * math.pi;
    _ziel = winkel + weg;
    schwung = 0;
    notifyListeners();
  }

  Trockenereignis schritt(double dt) {
    zeit += dt;
    neigung = 0;
    var was = Trockenereignis.nichts;
    if (geschafft) {
      vorbei += dt;
      winkel += schwung * dt;
      schwung *= math.exp(-dt * 2);
      notifyListeners();
      return was;
    }
    if (_ziel case final z?) {
      winkel += (z - winkel) * math.min(1, dt * 5);
      if ((z - winkel).abs() < 0.01) _ziel = null;
    } else {
      winkel += schwung * dt;
      schwung *= math.exp(-dt * 1.5);
    }
    // In einer Kurve dreht sich der Hut von allein ein Stück weiter.
    final seit = zeit - _naechsteKurve;
    if (seit >= 0) {
      final links = (_naechsteKurve ~/ 6).isEven;
      if (seit < dt) was = Trockenereignis.kurve;
      neigung = math.sin((seit / 2.4).clamp(0, 1) * math.pi) * (links ? 1 : -1);
      if (_ziel == null) schwung += (links ? 1 : -1) * 1.1 * dt;
      if (seit > 2.4) _naechsteKurve = zeit + 6;
    }
    final vorher = passt;
    // Wer kreiselt, macht nur Wind.
    final ruhe = 1 / (1 + schwung * schwung / 6);
    var trocken = 0.0;
    for (var i = 0; i < seiten; i++) {
      final e = _warm(i) * glut * ruhe;
      if (nass[i] > 0) {
        // Ein wenig verdunstet auch im Schatten, der letzte Rest am schnellsten.
        nass[i] = math.max(0, nass[i] - dt * (e * (nass[i] < 0.12 ? 0.28 : 0.145) + 0.006));
      } else {
        heiss[i] += dt * e * 0.4;
        trocken += e / seiten;
      }
      heiss[i] = math.max(0, heiss[i] - dt * 0.12);
      if (heiss[i] > 1) {
        // Nicht nur diese eine Stelle: die ganze Seite braucht eine Pause.
        for (var k = -4; k <= 4; k++) {
          final j = (i + k) % seiten;
          heiss[j] = math.min(heiss[j], 0.1);
          braun[j] = math.min(1, braun[j] + 0.5 * (1 - k.abs() / 5));
        }
        angebrannt++;
        groesse -= 0.05;
        was = Trockenereignis.brenzlig;
      }
    }
    groesse = math.max(0.33, groesse - dt * (0.007 + 0.075 * trocken));
    if (passt != vorher && was != Trockenereignis.brenzlig) was = Trockenereignis.kleiner;
    if (geschafft) was = Trockenereignis.geschafft;
    notifyListeners();
    return was;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : passt <= 1 && tipps < 3
        ? 3
        : passt <= 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
