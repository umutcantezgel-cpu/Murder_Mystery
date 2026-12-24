import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Die fünf Schritte, bis eine Taschenuhr offen ist.
enum Uhrschritt { krone, deckel, feder, schrauben, werk }

enum Uhrereignis { nichts, klick, schraube, geschafft, zufrueh, zuschnell }

/// Eine Taschenuhr aufmachen, in der richtigen Reihenfolge: Krone, Deckel, Feder, Schrauben, Werk.
/// Wer etwas zu früh anfasst, hört vom Uhrmacher. Die Feder will langsam entspannt werden.
class TaschenuhrSpiel extends ChangeNotifier {
  TaschenuhrSpiel(this.szene);

  final Map<String, Object?> szene;

  /// Ein Klick des Sperrrads und wie viele es sind, bis die Feder schläft.
  static const zahn = math.pi / 9, zaehne = 34;

  /// So schnell darf man drehen, im Bogenmaß je Sekunde.
  static const eilig = 13.0;

  /// Wie weit die Krone draußen ist, wie weit der Deckel offen ist, wie viel Kraft die Feder noch hat.
  double krone = 0, deckel = 0, feder = 1;
  final schrauben = [0.0, 0.0, 0.0];
  bool gehoben = false;
  int fehler = 0, tipps = 0;
  double vorbei = 0, seitDeckel = 0, _eile = 0;
  Uhrschritt? gezeigt;

  Uhrschritt get jetzt => krone < 1
      ? Uhrschritt.krone
      : deckel < 1
      ? Uhrschritt.deckel
      : feder > 0
      ? Uhrschritt.feder
      : schrauben.any((s) => s < 1)
      ? Uhrschritt.schrauben
      : Uhrschritt.werk;
  bool get tickt => krone < 1;
  bool get geschafft => gehoben;
  bool get fertig => gehoben && vorbei > 1;

  /// Der Winkel, in dem das Sperrrad gerade steht.
  double get winkel => (1 - feder) * zaehne * zahn;

  Uhrereignis _zufrueh() {
    fehler++;
    return Uhrereignis.zufrueh;
  }

  Uhrereignis _weiter(Uhrereignis e) {
    gezeigt = null;
    notifyListeners();
    return e;
  }

  Uhrereignis zieheKrone(double d) {
    if (krone >= 1) return Uhrereignis.nichts;
    krone = (krone + d).clamp(0.0, 1.0);
    return _weiter(krone >= 1 ? Uhrereignis.geschafft : Uhrereignis.nichts);
  }

  /// [neu] heißt: Gerade erst angefasst. Nur dann schimpft jemand.
  Uhrereignis hebeDeckel(double d, {bool neu = false}) {
    if (deckel >= 1) return Uhrereignis.nichts;
    if (tickt) return neu ? _zufrueh() : Uhrereignis.nichts;
    deckel = (deckel + d).clamp(0.0, 1.0);
    return _weiter(deckel >= 1 ? Uhrereignis.geschafft : Uhrereignis.nichts);
  }

  /// Dreht am Sperrrad, [dt] Sekunden lang. Nur eine Richtung zählt.
  Uhrereignis dreheFeder(double w, double dt) {
    if (jetzt != Uhrschritt.feder || w <= 0) return Uhrereignis.nichts;
    _eile += (w / math.max(dt, 1 / 60) - _eile) * 0.3;
    if (_eile > eilig) {
      _eile = 0;
      fehler++;
      feder = math.min(1, feder + 5 / zaehne);
      return _weiter(Uhrereignis.zuschnell);
    }
    final vorher = (winkel / zahn).floor();
    feder = math.max(0, feder - w / (zahn * zaehne));
    if (feder < 1e-6) {
      feder = 0;
      return _weiter(Uhrereignis.geschafft);
    }
    return _weiter((winkel / zahn).floor() > vorher ? Uhrereignis.klick : Uhrereignis.nichts);
  }

  Uhrereignis dreheSchraube(int i, double w, {bool neu = false}) {
    if (jetzt.index < Uhrschritt.schrauben.index) return neu ? _zufrueh() : Uhrereignis.nichts;
    if (schrauben[i] >= 1 || w <= 0) return Uhrereignis.nichts;
    schrauben[i] = math.min(1, schrauben[i] + w / (2.6 * math.pi));
    if (schrauben[i] < 1) return _weiter(Uhrereignis.nichts);
    return _weiter(schrauben.every((s) => s >= 1) ? Uhrereignis.geschafft : Uhrereignis.schraube);
  }

  /// Das Werk anfassen. Es kommt erst mit, wenn nichts mehr es hält.
  Uhrereignis fasseWerk() => jetzt == Uhrschritt.werk ? Uhrereignis.nichts : _zufrueh();

  Uhrereignis legeWerk() {
    if (jetzt != Uhrschritt.werk || gehoben) return Uhrereignis.nichts;
    gehoben = true;
    return _weiter(Uhrereignis.geschafft);
  }

  void tipp() {
    tipps++;
    gezeigt = jetzt;
    notifyListeners();
  }

  void schritt(double dt) {
    _eile *= math.exp(-dt * 5);
    if (deckel >= 1) seitDeckel += dt;
    if (gehoben) vorbei += dt;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: gehoben,
    guete: !gehoben
        ? 0
        : fehler <= 1 && tipps == 0
        ? 3
        : fehler <= 4 && tipps <= 2
        ? 2
        : 1,
    gefunden: {if (gehoben && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
