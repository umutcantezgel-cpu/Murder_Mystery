import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

enum Schleifereignis { langsam, wechsel, geschafft }

/// Eine Schere quer an den Schleifstein halten, bis sie nicht mehr schneidet: treten, damit der Stein läuft,
/// und dann jede der beiden Klingen in ganzer Länge darüberziehen.
class SchleifenSpiel extends ChangeNotifier {
  SchleifenSpiel(this.szene);

  final Map<String, Object?> szene;

  /// In so viele Stücke ist jede Klinge geteilt.
  static const stuecke = 24;

  /// So lange braucht ein Stück bei vollem Lauf.
  static const dauer = 0.34;

  /// Wie scharf jedes Stück noch ist, 1 bis 0, vom Gelenk zur Spitze.
  final scharf = [for (var i = 0; i < 2; i++) List.filled(stuecke, 1.0)];

  /// Welche Klinge unten liegt.
  int klinge = 0;

  /// Wo die Klinge aufliegt (0 am Gelenk, 1 an der Spitze) und wie hoch die Schere darüber schwebt.
  double wo = 0.5, hoch = 1;
  bool inHand = false;

  /// Wie schnell der Stein läuft, wie weit er schon gelaufen ist und wie tief das Pedal steht.
  double tempo = 0, lauf = 0, pedal = 0;
  double _wechsel = 0, _seitLangsam = 9, vorbei = 0, _allein = 0;
  int tipps = 0;

  /// Sekunden, seit der Stein die Klinge zuletzt berührt hat.
  double seitFunken = 9;

  bool get liegtAuf => hoch < 0.06 && !dreht && !geschafft;
  bool get funkt => liegtAuf && tempo > 0.14;

  /// 0 bis 1, während die Schere umgedreht wird.
  double get wende => _wechsel;
  bool get dreht => _wechsel > 0;
  bool get geschafft => scharf.every(_stumpf);
  bool get fertig => geschafft && vorbei >= 0.9;

  static bool _stumpf(List<double> k) => k.every((s) => s <= 0);

  /// Wie viel insgesamt schon stumpf ist, 0 bis 1.
  double get anteil => 1 - scharf.expand((k) => k).fold(0.0, (a, b) => a + b) / (2 * stuecke);

  void tritt() {
    if (geschafft) return;
    pedal = 1;
    tempo = math.min(1, tempo + 0.34);
    notifyListeners();
  }

  /// Die Hand schiebt die Schere: [dWo] entlang der Klinge, [dHoch] nach oben, beides in Klingenlängen.
  void schiebe(double dWo, double dHoch) {
    if (geschafft || dreht) return;
    inHand = true;
    wo = (wo - dWo).clamp(0.0, 1.0);
    hoch = (hoch + dHoch).clamp(0.0, 0.8);
    notifyListeners();
  }

  void lasse() {
    inHand = false;
    notifyListeners();
  }

  /// Ein paar Sekunden geht es von allein, dort, wo es noch scharf ist.
  void tipp() {
    if (geschafft) return;
    tipps++;
    _allein = 4;
    notifyListeners();
  }

  List<Schleifereignis> schritt(double dt) {
    final was = <Schleifereignis>[];
    _seitLangsam += dt;
    seitFunken += dt;
    pedal = math.max(0, pedal - dt * 3.2);
    if (_allein > 0) {
      _allein -= dt;
      tempo = math.min(1, tempo + dt * 1.6);
      if (!dreht) {
        hoch = math.max(0, hoch - dt * 1.6);
        final k = scharf[klinge], ziel = k.indexWhere((s) => s > 0);
        if (ziel >= 0) wo += ((ziel + 0.5) / stuecke - wo).clamp(-dt * 0.9, dt * 0.9);
      }
    } else if (!inHand && !dreht) {
      hoch = math.min(1, hoch + dt * 1.6);
    }
    lauf += tempo * dt * 7;
    tempo *= math.exp(-dt * (funkt ? 0.3 : 0.16));
    if (tempo < 0.02) tempo = 0;

    if (dreht) {
      _wechsel = math.max(0, _wechsel - dt * 1.5);
      if (_wechsel == 0) hoch = math.max(hoch, 0.3);
    } else if (funkt) {
      seitFunken = 0;
      final k = scharf[klinge], m = wo * stuecke;
      for (var i = 0; i < stuecke; i++) {
        final d = (i + 0.5 - m).abs();
        if (d < 1.9) k[i] = math.max(0, k[i] - dt / dauer * tempo * (1.15 - d * 0.4));
      }
      if (_stumpf(k)) {
        if (klinge == 0 && !_stumpf(scharf[1])) {
          klinge = 1;
          _wechsel = 1;
          hoch = 0.5;
          was.add(Schleifereignis.wechsel);
        } else {
          _allein = 0;
          was.add(Schleifereignis.geschafft);
        }
      }
    } else if (liegtAuf && inHand && _seitLangsam > 5) {
      _seitLangsam = 0;
      was.add(Schleifereignis.langsam);
    }
    if (geschafft) {
      vorbei += dt;
      hoch = math.min(1, hoch + dt * 1.2);
    }
    notifyListeners();
    return was;
  }

  void beruehre() => notifyListeners();

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0
        ? 3
        : tipps < 3
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
