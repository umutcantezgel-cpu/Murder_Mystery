import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Was am Schreibtisch geschehen kann, und wessen Hand es tut.
enum Zeitgriff {
  /// Eine alte Hand mit Ring schreibt einen Brief und legt ihn in den Sekretär.
  feder,

  /// Jemand, von dem man nur einen Schatten sieht, schneidet die Mitte heraus.
  schere,

  /// Die alte Hand reißt alle Schubladen auf.
  suche,

  /// Ein weißer Handschuh räumt auf und liest, was obenauf liegt.
  ordnung,

  /// Der Handschuh bringt Tee, und die alte Hand schreibt alles noch einmal.
  tee,

  /// Es donnert, und das Licht ist aus.
  donner,

  /// Ein schwarzer Ärmel mit einer Taschenuhr.
  besuch,
}

class Zeitschritt {
  Zeitschritt(Map<String, Object?> d) : id = d.text('id'), griff = Zeitgriff.values.asNameMap()[d.text('was')] ?? Zeitgriff.feder, um = minuten(d.text('um')), text = d.text('text'), nachher = d.text('nachher'), frueh = d.text('frueh');

  final String id, text, nachher, frueh;
  final Zeitgriff griff;

  /// Wann es fertig ist, in Minuten nach Mitternacht.
  final double um;

  /// `23.10` als Minuten nach Mitternacht.
  static double minuten(String um) {
    final t = um.split('.');
    return (double.tryParse(t.first) ?? 0) * 60 + (t.length > 1 ? double.tryParse(t[1]) ?? 0 : 0);
  }
}

/// Was gerade geschehen ist, damit man es hört.
enum Zeitding { genommen, frueh, halt, stoss, tick, los, fertig }

/// Man sitzt an einem fremden Schreibtisch und dreht an der Uhr. Der Nachmittag läuft wie ein Film, aber er hat Lücken: Dort bleibt die Uhr
/// stehen, und man sieht nur, was danach anders ist. Man sagt, wessen Hand das war, und dreht weiter. Zurückdrehen geht immer.
class ZeitrafferSpiel extends ChangeNotifier {
  ZeitrafferSpiel(this.szene) {
    schritte = [for (final d in szene.liste('schritte')) Zeitschritt(d)];
    marken = mischeFest(schritte.length, '${szene.text('id')} hand');
  }

  final Map<String, Object?> szene;
  late final List<Zeitschritt> schritte;

  /// In dieser Reihenfolge liegen die Hände zur Auswahl.
  late final List<int> marken;

  /// So weit dreht man für einen Schritt, so lange dauert er von allein, und so lange schaut man hinter eine Lücke.
  static const umdrehung = 2 * math.pi, dauer = 4.2, blickzeit = 1.7, irrzeit = 1.3, schluss = 2.6;

  /// Wie viele Schritte man kennt, und wo der Film gerade steht.
  int stand = 0;
  double ort = 0;

  /// Der Film läuft von allein weiter.
  bool laeuft = false;

  /// So lange sieht man noch, was nach der Lücke kommt, und welche Hand gerade umsonst gekommen ist.
  double blick = 0, irrt = 0, seit = 0;
  int? falsch;
  double _tick = 0, _stoss = 0;
  int tipps = 0, fehler = 0;
  bool _hilfe = false, geschafft = false;

  bool get fertig => geschafft && seit > schluss;

  /// Die Uhr steht, weil hier etwas fehlt.
  bool get wartet => !geschafft && ort >= stand - 0.001 && stand < schritte.length;
  int? get glimmt => _hilfe && wartet ? stand : null;

  /// Welcher Schritt gerade zu sehen ist, und wie weit er ist.
  (int, double) get bild {
    if (schritte.isEmpty) return (0, 0);
    final n = ort.floor().clamp(0, schritte.length - 1);
    return (n, (ort - n).clamp(0.0, 1.0));
  }

  /// Wie spät es ist, wenn der Film bei [o] steht.
  double um(double o) {
    final anfang = Zeitschritt.minuten(szene.text('von'));
    if (schritte.isEmpty) return anfang;
    final n = o.floor().clamp(0, schritte.length - 1), a = n == 0 ? anfang : schritte[n - 1].um;
    return a + (schritte[n].um - a) * (o - n).clamp(0.0, 1.0);
  }

  /// An der Uhr drehen, [winkel] im Bogenmaß, vorwärts über null.
  Zeitding? dreh(double winkel) {
    if (geschafft || winkel == 0) return null;
    laeuft = false;
    if (wartet && winkel > 0) {
      _stoss += winkel;
      if (blick < 0.5) blick = blickzeit;
      notifyListeners();
      if (_stoss < 0.5) return null;
      _stoss = 0;
      return Zeitding.stoss;
    }
    return _ruecke(winkel / umdrehung);
  }

  Zeitding? _ruecke(double um) {
    final vorher = ort;
    ort = (ort + um).clamp(0.0, stand.toDouble());
    // Ein Haar vor der Lücke ist schon an der Lücke.
    if (um > 0 && ort > stand - 0.002) ort = stand.toDouble();
    _tick += (ort - vorher).abs();
    notifyListeners();
    if (ort >= stand && vorher < stand) {
      _tick = _stoss = 0;
      laeuft = false;
      seit = 0;
      if (stand == schritte.length) {
        geschafft = true;
        return Zeitding.fertig;
      }
      blick = blickzeit;
      return Zeitding.halt;
    }
    if (_tick < 1 / 12) return null;
    _tick = 0;
    return Zeitding.tick;
  }

  /// Der Film läuft allein weiter, oder er bleibt stehen.
  Zeitding? lauf() {
    if (geschafft) return null;
    if (wartet) {
      blick = blickzeit;
      notifyListeners();
      return Zeitding.stoss;
    }
    laeuft = !laeuft;
    notifyListeners();
    return laeuft ? Zeitding.los : null;
  }

  /// Sagen, dass jetzt die Hand [i] dran ist.
  Zeitding? nimm(int i) {
    if (geschafft || i < stand || irrt > 0) return null;
    if (!wartet) return null;
    if (i != stand) {
      falsch = i;
      irrt = irrzeit;
      fehler++;
      notifyListeners();
      return Zeitding.frueh;
    }
    _hilfe = false;
    blick = 0;
    ort = stand.toDouble();
    stand++;
    notifyListeners();
    return Zeitding.genommen;
  }

  /// Ein Bild weiter.
  Zeitding? schritt(double dt) {
    seit += dt;
    if (blick > 0 || irrt > 0) {
      blick = math.max(0, blick - dt);
      irrt = math.max(0, irrt - dt);
      if (irrt == 0) falsch = null;
      notifyListeners();
    }
    if (geschafft) {
      if (seit < schluss + 0.3) notifyListeners();
      return null;
    }
    return laeuft ? _ruecke(dt / dauer) : null;
  }

  /// Erst leuchtet die richtige Hand, dann kommt sie. Läuft gerade etwas, läuft es von allein zu Ende.
  Zeitding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (!wartet) {
      laeuft = true;
      notifyListeners();
      return Zeitding.los;
    }
    if (_hilfe) return nimm(stand);
    _hilfe = true;
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1);
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 0 ? 3 : (l <= 4 ? 2 : 1));
  }
}
