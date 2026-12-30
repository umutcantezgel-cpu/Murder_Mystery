import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Eine Leitung im Schaltpult: was am Stecker auffällt, und was man hört, wenn man ihn einsteckt.
class Schraubort {
  Schraubort(this.nr, Map<String, Object?> j) : id = j.text('id'), spur = j.text('spur', 'neu'), text = j.text('text'), hoert = j.text('hoert'), klang = j.text('klang');

  final int nr;
  final String id, spur, text, hoert, klang;

  /// Das Schild, das davor sitzt, und wie weit seine beiden Schrauben schon drin sind (0 bis 1).
  int? schild;
  final schrauben = [0.0, 0.0];
  bool fest = false, steckt = false, gesehen = false;

  /// Seit wann es fest ist, und seit wann der Stecker steckt.
  double seit = 0, seitSteckt = 0;
  bool get locker => schrauben.every((s) => s < 0.04);
  bool get zu => schrauben.every((s) => s >= 1);
}

/// Ein Namensschild. Ohne [ort] gehört es an keine Leitung.
class Schraubschild {
  Schraubschild(this.nr, Map<String, Object?> j, List<Schraubort> orte) : id = j.text('id'), name = j.text('name'), text = j.text('text'), gut = j.text('gut'), ort = orte.indexWhere((o) => o.id == j.text('ort'));

  final int nr, ort;
  final String id, name, text, gut;
}

enum Schraubsagt { platz, hoert, schild, sitzt, dreht, schraube, falsch, richtig, geschafft }

typedef Schraubmelder = void Function(Schraubsagt was, {Schraubort? ort, Schraubschild? schild, int? schraube});

/// Namensschilder wieder an ihre Leitungen schrauben. Der Stecker verrät, wem die Leitung gehörte. Ob ein Schild richtig ist,
/// zeigt sich erst, wenn beide Schrauben fest sind.
class SchraubSpiel extends ChangeNotifier {
  SchraubSpiel(this.szene) {
    for (final (i, j) in szene.liste('orte').indexed) {
      orte.add(Schraubort(i, j));
    }
    for (final (i, j) in szene.liste('schilder').indexed) {
      schilder.add(Schraubschild(i, j, orte));
    }
  }

  /// So viele Umdrehungen braucht eine Schraube.
  static const umdrehungen = 2.5;

  final Map<String, Object?> szene;
  final orte = <Schraubort>[];
  final schilder = <Schraubschild>[];

  int? an, hand;
  int irrtum = 0, tipps = 0;
  double seitEnde = 0, seitFalsch = 9;

  /// Was die Hilfe gerade anschraubt.
  int? _hilf;
  bool _gesagt = false;

  List<Schraubschild> get noetig => [for (final s in schilder) if (s.ort >= 0) s];
  int get fest => orte.where((o) => o.fest).length;
  bool get geschafft => noetig.isNotEmpty && fest == noetig.length;
  bool get fertig => geschafft && seitEnde > 1.6;
  bool get hilft => _hilf != null;
  bool get frei => !geschafft && _hilf == null;
  int? wo(int schild) => orte.where((o) => o.schild == schild).firstOrNull?.nr;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  /// Eine Leitung aus der Nähe ansehen.
  bool sieh(int ort, Schraubmelder melde) {
    if (_hilf != null) return false;
    final neu = an != ort, o = orte[ort];
    an = ort;
    o.gesehen = true;
    if (neu) melde(Schraubsagt.platz, ort: o);
    notifyListeners();
    return neu;
  }

  /// Den Stecker einstecken und hineinhören, oder ihn wieder herausziehen.
  void stecke(int ort, Schraubmelder melde, {bool? hinein}) {
    final o = orte[ort], soll = hinein ?? !o.steckt;
    if (_hilf != null || o.steckt == soll) return;
    // Es gibt nur einen Kopfhörer: immer nur eine Leitung.
    for (final x in orte) {
      x.steckt = false;
    }
    o
      ..steckt = soll
      ..seitSteckt = 0;
    if (soll) melde(Schraubsagt.hoert, ort: o);
    notifyListeners();
  }

  /// Ein Schild in die Hand nehmen, auch eines, das noch locker sitzt.
  bool nimm(int schild, Schraubmelder melde) {
    if (!frei || hand == schild) return false;
    final w = wo(schild);
    if (w != null) {
      if (orte[w].fest || !orte[w].locker) return false;
      orte[w].schild = null;
    }
    hand = schild;
    melde(Schraubsagt.schild, schild: schilder[schild]);
    notifyListeners();
    return true;
  }

  void lege() {
    if (hand == null) return;
    hand = null;
    notifyListeners();
  }

  /// Das Schild aus der Hand vor eine Leitung halten. Sitzt dort schon ein lockeres, tauscht man.
  bool setze(int ort, Schraubmelder melde) {
    final h = hand, o = orte[ort];
    if (!frei || h == null || o.fest || (o.schild != null && !o.locker)) return false;
    o
      ..schild = h
      ..schrauben.setAll(0, [0, 0]);
    hand = null;
    an = ort;
    o.gesehen = true;
    melde(Schraubsagt.sitzt, ort: o, schild: schilder[h]);
    notifyListeners();
    return true;
  }

  /// Eine Schraube der Leitung [ort] um [um] Umdrehungen weiterdrehen, rückwärts geht auch.
  void drehe(int ort, int schraube, double um, Schraubmelder melde) {
    final o = orte[ort], s = o.schild;
    if (s == null || o.fest || geschafft) return;
    final vor = o.schrauben[schraube], neu = (vor + um / umdrehungen).clamp(0.0, 1.0);
    if (neu == vor) return;
    o.schrauben[schraube] = neu;
    if ((vor * umdrehungen * 2).floor() != (neu * umdrehungen * 2).floor()) melde(Schraubsagt.dreht, ort: o, schraube: schraube);
    if (neu >= 1) {
      melde(Schraubsagt.schraube, ort: o, schraube: schraube);
      if (o.zu) _pruefe(o, melde);
    }
    notifyListeners();
  }

  void _pruefe(Schraubort o, Schraubmelder melde) {
    final s = schilder[o.schild!];
    if (s.ort == o.nr) {
      o
        ..fest = true
        ..seit = 0;
      melde(Schraubsagt.richtig, ort: o, schild: s);
    } else {
      irrtum++;
      seitFalsch = 0;
      o
        ..schild = null
        ..schrauben.setAll(0, [0, 0]);
      melde(Schraubsagt.falsch, ort: o, schild: s);
    }
  }

  /// Schraubt ein Schild für einen an, am liebsten dort, wo man gerade hinsieht.
  void tipp(Schraubmelder melde) {
    if (!frei) return;
    final offen = [for (final s in noetig) if (!orte[s.ort].fest) s], s = offen.where((s) => s.ort == an).firstOrNull ?? offen.first, o = orte[s.ort];
    tipps++;
    hand = null;
    final w = wo(s.nr);
    if (w != null && w != o.nr) {
      orte[w]
        ..schild = null
        ..schrauben.setAll(0, [0, 0]);
    }
    if (o.schild != s.nr) o.schrauben.setAll(0, [0, 0]);
    o
      ..schild = s.nr
      ..gesehen = true;
    an = o.nr;
    _hilf = o.nr;
    melde(Schraubsagt.sitzt, ort: o, schild: s);
    notifyListeners();
  }

  void schritt(double dt, Schraubmelder melde) {
    seitFalsch += dt;
    for (final o in orte) {
      if (o.fest) o.seit += dt;
      if (o.steckt) o.seitSteckt += dt;
    }
    if (_hilf case final h?) {
      final o = orte[h], i = o.schrauben[0] < 1 ? 0 : 1;
      // Erst fertig, dann melden: Beim Melden darf schon der nächste Tipp kommen.
      if (i == 1 && o.schrauben[1] + dt * 2.6 / umdrehungen >= 1) _hilf = null;
      drehe(h, i, math.min(dt * 2.6, (1 - o.schrauben[i]) * umdrehungen + 0.001), melde);
    }
    if (geschafft) {
      seitEnde += dt;
      if (!_gesagt && seitEnde > 1.6) {
        _gesagt = true;
        melde(Schraubsagt.geschafft);
      }
      notifyListeners();
    }
  }
}
