import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Leute, die mitzählen, aber noch nicht zusammen.
class Zaehler {
  Zaehler(Map<String, Object?> m, this.nr) : bild = m.text('bild'), text = m.text('text'), raus = m.text('raus'), zahl = (m['zahl'] as num? ?? 9).toInt();

  /// Wie sie zu sehen sind: `tuer`, `fenster` oder `lautsprecher`.
  final String bild;

  /// Was geschieht, wenn sie mitzählen, und was, wenn sie wieder herausfallen.
  final String text, raus;
  final int nr;

  /// Was sie zuletzt gerufen haben, und vor wie vielen Sekunden.
  int zahl;
  double seit = 9;
  bool dabei = false;

  /// So viel zu spät rufen sie, solange sie auf niemanden hören.
  double get daneben => const [0.36, 0.71, 0.54][nr % 3];
}

enum Taktereignis { tick, ruf, genau, daneben, dabei, raus, geschafft }

/// Im Takt einer Uhr auf den Tisch klopfen, bis alle, die mitzählen, dasselbe rufen.
class TaktSpiel extends ChangeNotifier {
  TaktSpiel(this.szene)
    : zaehler = [for (final (i, z) in (szene['zaehler']! as List).indexed) Zaehler((z as Map).cast(), i)],
      von = (szene['von'] as num? ?? 9).toInt();

  final Map<String, Object?> szene;
  final List<Zaehler> zaehler;

  /// Bei welcher Zahl es losgeht.
  final int von;

  /// So oft muss man für jede Gruppe richtig klopfen.
  static const jeGruppe = 2;

  /// So weit neben dem Schlag darf man liegen, und wie weit, wenn es ganz genau sein soll.
  static const breit = 0.21, genau = 0.1;

  int get noetig => zaehler.length * jeGruppe;

  /// Wie oft man schon richtig lag.
  int gut = 0;

  /// Sekunden; der Schlag liegt auf jeder ganzen.
  double zeit = -1.4;
  int _geklopft = -9, tipps = 0, fehler = 0;
  double seitKlopfen = 9, seitDaneben = 9, vorbei = 0;
  bool _allein = false, warGenau = false;
  final _gerufen = <int, int>{};

  /// Was alle rufen, die im Takt sind.
  int get zahl => von - gut;
  bool get geschafft => gut >= noetig;
  bool get fertig => geschafft && vorbei >= 1.5;
  int get dabei => zaehler.where((z) => z.dabei).length;

  /// 1 genau auf dem Schlag, dann abklingend.
  double get puls => zeit < 0 ? 0 : math.exp(-(zeit - zeit.floorToDouble()) * 5);

  /// 0 bis 1: wie nah der nächste Schlag ist.
  double get naht => zeit - zeit.floorToDouble();

  /// Ein Klopfen. Wahr, wenn es saß; null, wenn es nicht zählt.
  bool? klopfe() {
    if (geschafft || zeit < -0.6) return null;
    seitKlopfen = 0;
    final schlag = zeit.round(), d = (zeit - schlag).abs();
    if (d > breit) {
      // Zweimal schnell hintereinander zählt nur einmal als Fehler.
      if (seitDaneben > 0.5) fehler++;
      seitDaneben = 0;
      if (gut > 0) gut--;
      return false;
    }
    if (schlag == _geklopft) return null;
    _geklopft = schlag;
    warGenau = d < genau;
    gut++;
    return true;
  }

  /// Der nächste Schlag geht von allein.
  void tipp() {
    if (geschafft || _allein) return;
    tipps++;
    _allein = true;
    notifyListeners();
  }

  List<(Taktereignis, int?)> schritt(double dt) {
    final was = <(Taktereignis, int?)>[], vor = zeit;
    zeit += dt;
    seitKlopfen += dt;
    seitDaneben += dt;
    if (geschafft) vorbei += dt;
    if (zeit.floor() != vor.floor() && zeit >= 0) was.add((Taktereignis.tick, null));
    if (_allein && zeit - zeit.roundToDouble() >= 0 && zeit - zeit.roundToDouble() < 0.08 && zeit.round() != _geklopft && zeit >= 0) {
      _allein = false;
      if (klopfe() == true) was.add((Taktereignis.genau, null));
    }
    for (final z in zaehler) {
      z.seit += dt;
      final soll = gut >= (z.nr + 1) * jeGruppe;
      if (soll != z.dabei) {
        z.dabei = soll;
        was.add((soll ? Taktereignis.dabei : Taktereignis.raus, z.nr));
      }
      // Wer im Takt ist, ruft auf den Schlag, die anderen irgendwann dazwischen.
      final wann = zeit - (z.dabei ? 0 : z.daneben), nr = wann.floor();
      if (zeit > 0 && nr >= 0 && nr != _gerufen[z.nr] && vorbei < 0.95) {
        _gerufen[z.nr] = nr;
        z
          ..seit = 0
          ..zahl = z.dabei
              ? zahl + 1
              : nr == 0
              ? z.zahl
              : _irgendwas(z, nr);
        was.add((Taktereignis.ruf, z.nr));
      }
    }
    if (geschafft && vorbei - dt <= 0) was.add((Taktereignis.geschafft, null));
    notifyListeners();
    return was;
  }

  /// Zählt munter vor sich hin, nur leider nicht dasselbe wie die anderen.
  int _irgendwas(Zaehler z, int nr) {
    var n = z.zahl <= 2 ? 9 : z.zahl - 1 - (nr + z.nr) % 3 ~/ 2;
    if (n == zahl) n = n > 3 ? n - 1 : n + 2;
    return n;
  }

  void beruehre() => notifyListeners();

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && fehler < 4
        ? 3
        : tipps < 3
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
