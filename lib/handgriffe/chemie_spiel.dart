import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Was auf dem Tisch steht und angefasst werden kann.
enum Labording { tee, glas, flasche, papier }

/// Die fünf Handgriffe einer Probe. Jeder braucht ein Ding, das Zählen braucht nur Geduld.
enum Probe {
  tee(Labording.tee),
  flamme(Labording.glas),
  tropfen(Labording.flasche),
  zaehlen(Labording.glas),
  papier(Labording.papier);

  const Probe(this.ding);

  final Labording ding;
}

enum Laborereignis {
  nichts,

  /// Dafür ist es noch zu früh.
  zufrueh,

  /// Der Tee ist warm genug, der erste Tropfen ist gefallen, das Papier ist nass.
  soweit,

  /// Es brodelt über, ein Tropfen zu viel, zu schnell gezählt.
  brodelt,
  zuviel,
  hastig,

  /// Eins weitergezählt.
  gezaehlt,

  /// Der Schritt ist getan.
  getan,
}

/// Ein Schritt der Anleitung mit seinen Texten.
class Laborschritt {
  Laborschritt(Map<String, Object?> d)
    : was = Probe.values.byName(d.text('id')),
      text = d.text('text'),
      gut = d.text('gut'),
      frueh = d.text('frueh');

  final Probe was;
  final String text, gut, frueh;
}

/// Eine Probe im Reagenzglas: Tee hinein, wärmen, genau ein Tropfen, zählen, Papier eintauchen ([szene] `schritte`).
class ChemieSpiel extends ChangeNotifier {
  ChemieSpiel(this.szene) : schritte = [for (final d in szene.liste('schritte')) Laborschritt(d)], bis = szene.zahl('bis', 20).round();

  final Map<String, Object?> szene;
  final List<Laborschritt> schritte;

  /// Bis wohin gezählt wird.
  final int bis;

  /// Ab wann der Tee warm ist und ab wann er überkocht, und so viel Zeit muss zwischen zwei Zahlen liegen.
  static const warm = 0.7, heiss = 1.1, takt = 0.5;

  int stand = 0, fehler = 0, tipps = 0, neu = 0;

  /// Füllung, Wärme, der Tropfen an der Öffnung, wie nass das Papier ist, alles null bis eins.
  double tee = 0, waerme = 0, tropfen = 0, nass = 0, vorbei = 0, _seit = 9, _haelt = 0;
  int gefallen = 0, gezaehlt = 0;
  bool gezeigt = false;

  Laborschritt? get jetzt => stand < schritte.length ? schritte[stand] : null;
  bool get geschafft => stand >= schritte.length;
  bool get fertig => geschafft && vorbei > 2.4;
  bool getan(Probe p) => schritte.indexWhere((s) => s.was == p) < stand;

  Laborereignis _fertig() {
    stand++;
    gezeigt = false;
    _seit = 9;
    _haelt = 0;
    notifyListeners();
    return Laborereignis.getan;
  }

  /// [ding] anfassen: der Schritt, der noch nicht dran ist, oder nichts.
  ({Laborereignis was, Laborschritt? schritt}) fasse(Labording ding) {
    final j = jetzt;
    if (j == null || j.was.ding == ding) return (was: Laborereignis.nichts, schritt: j);
    final spaeter = schritte.skip(stand).where((s) => s.was.ding == ding).firstOrNull;
    if (spaeter == null) return (was: Laborereignis.nichts, schritt: null);
    fehler++;
    notifyListeners();
    return (was: Laborereignis.zufrueh, schritt: spaeter);
  }

  /// Der Tee läuft ins Glas.
  Laborereignis giesse(double dt) {
    if (jetzt?.was != Probe.tee) return Laborereignis.nichts;
    tee = math.min(1, tee + dt / 1.5);
    notifyListeners();
    return tee >= 1 ? _fertig() : Laborereignis.nichts;
  }

  /// Das Glas ist über der Flamme, [nah] ist null (weit weg) bis eins (mittendrin).
  Laborereignis erhitze(double nah, double dt) {
    if (jetzt?.was != Probe.flamme) return Laborereignis.nichts;
    final vorher = waerme;
    waerme = math.max(0, waerme + dt * (nah < 0.15 ? -0.05 : nah < 0.85 ? 0.36 * nah : 0.8));
    notifyListeners();
    if (waerme > heiss) {
      fehler++;
      waerme = 0.5;
      return Laborereignis.brodelt;
    }
    return vorher < warm && waerme >= warm ? Laborereignis.soweit : Laborereignis.nichts;
  }

  /// Die Flasche ist geneigt. Ein Tropfen wächst und fällt, und gleich danach wächst der nächste.
  Laborereignis tropfe(double dt) {
    if (jetzt?.was != Probe.tropfen) return Laborereignis.nichts;
    tropfen += dt / (gefallen == 0 ? 1.3 : 1.9);
    notifyListeners();
    if (tropfen < 1) return Laborereignis.nichts;
    tropfen = 0;
    gefallen++;
    if (gefallen == 1) return Laborereignis.soweit;
    // Zwei sind einer zu viel. Alles weg, von vorn.
    fehler++;
    neu++;
    stand = schritte.indexWhere((s) => s.was == Probe.tee);
    tee = waerme = 0;
    gefallen = 0;
    return Laborereignis.zuviel;
  }

  /// Eine Zahl weiter. Wer hetzt, bleibt stehen.
  Laborereignis zaehle() {
    if (jetzt?.was != Probe.zaehlen) return Laborereignis.nichts;
    if (_seit < takt) {
      fehler++;
      _seit = 0;
      notifyListeners();
      return Laborereignis.hastig;
    }
    _seit = 0;
    gezaehlt++;
    notifyListeners();
    return gezaehlt >= bis ? _fertig() : Laborereignis.gezaehlt;
  }

  /// Wer die Hand ruhig am Glas lässt, für den zählt es von selbst.
  Laborereignis halte(double dt) {
    if (jetzt?.was != Probe.zaehlen) return Laborereignis.nichts;
    _haelt += dt;
    if (_haelt < 0.75) return Laborereignis.nichts;
    _haelt = 0;
    return zaehle();
  }

  /// Das Papier hängt im Glas.
  Laborereignis tauche(double dt) {
    if (jetzt?.was != Probe.papier || nass >= 1) return Laborereignis.nichts;
    nass = math.min(1, nass + dt / 1.4);
    notifyListeners();
    return nass >= 1 ? Laborereignis.soweit : Laborereignis.nichts;
  }

  /// Das Ding ist wieder weg vom Glas oder von der Flamme.
  Laborereignis zurueck() => switch (jetzt?.was) {
    Probe.flamme when waerme >= warm => _fertig(),
    Probe.tropfen when gefallen == 1 => _fertig(),
    Probe.papier when nass >= 1 => _fertig(),
    _ => Laborereignis.nichts,
  };

  void tipp() {
    tipps++;
    gezeigt = true;
    notifyListeners();
  }

  void schritt(double dt) {
    _seit += dt;
    if (geschafft) vorbei += dt;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : fehler == 0 && tipps == 0
        ? 3
        : fehler <= 4 && tipps <= 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
