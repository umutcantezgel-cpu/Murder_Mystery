import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Was man mit etwas tut, das neben dem Topf liegt.
enum Kochtat { schneiden, hinein, streuen, giessen, pressen, ruehren, kneten, formen, deckel }

enum Kochereignis {
  nichts,

  /// Zu früh, oder im Topf ist noch etwas zu rühren.
  zufrueh,
  erst,

  /// Ein Schnitt, und eine ganze Zwiebel ist klein.
  schnitt,
  klein,

  /// Eine Zutat ist im Topf, glatt gerührt, geknetet, ein Fladen liegt.
  drin,
  glatt,
  fladen,

  /// Gespritzt, angesetzt, nachgesehen, geweint.
  spritzt,
  brennt,
  nachgesehen,
  weint,
  geschafft,
}

/// Eine Zeile des Rezepts.
class Kochschritt {
  Kochschritt(Map<String, Object?> d, this.stufe)
    : id = d.text('id'),
      tat = Kochtat.values.byName(d.text('tat', 'hinein')),
      name = d.text('name'),
      text = d.text('text'),
      gut = d.text('gut'),
      frueh = d.text('frueh'),
      runden = d.zahl('runden', 0),
      anzahl = d.zahl('anzahl', 1).round(),
      tempo = d.zahl('tempo', KochSpiel.eilig),
      sek = d.zahl('sek', 0);

  final String id, name, text, gut, frueh;
  final Kochtat tat;
  final int stufe, anzahl;

  /// So viele Runden will es danach gerührt oder geknetet werden, und höchstens so schnell (Runden je Sekunde).
  final double runden, tempo;

  /// So lange muss der Deckel darauf bleiben.
  final double sek;

  /// Wie viel davon schon im Topf ist, und bei Zwiebeln: wie oft geschnitten wurde.
  double menge = 0;
  int schnitte = 0;
  bool erledigt = false;

  /// Liegt neben dem Topf und lässt sich nehmen. Der Löffel und die Hände sind immer da.
  bool get liegt => tat != Kochtat.ruehren && tat != Kochtat.kneten;
  int get alleSchnitte => anzahl * KochSpiel.schnitteJe;
}

/// Kochen von Hand: schneiden, hineingeben, rühren, kneten, formen und zuletzt die Finger davon lassen.
/// Das Rezept steht in `schritte`, auf dem Tisch liegt es durcheinander.
class KochSpiel extends ChangeNotifier {
  KochSpiel(this.szene) {
    var stufe = -1;
    for (final d in szene.liste('schritte')) {
      if (d['mit'] != true) stufe++;
      schritte.add(Kochschritt(d, stufe));
    }
    for (final i in Iterable<int>.generate(schritte.length)) {
      if (schritte[i].liegt) dinge.add(schritte[i]);
    }
    dinge.shuffle(math.Random(szene.zahl('samen', 7).round()));
  }

  final Map<String, Object?> szene;
  final schritte = <Kochschritt>[], dinge = <Kochschritt>[], drin = <Kochschritt>[];

  static const schnitteJe = 4;

  /// Schneller gerührt spritzt es.
  static const eilig = 2.0;

  /// So lange darf es auf dem Feuer stehen, ohne dass jemand rührt.
  static const geduld = 6.0;

  int stufe = 0, fehler = 0, tipps = 0;

  /// Runden, die noch zu rühren sind, und wie viele es waren.
  double offen = 0, gesamt = 0;
  double traenen = 0, ruhe = 0, bedeckt = 0, vorbei = 0, _tempo = 0, _pause = 0;
  bool _blind = false;

  /// Wie weit der Deckel gerade angehoben ist, und wie viele Fladen liegen.
  double spalt = 0;
  int fladen = 0;
  Kochschritt? _geruehrt, gezeigt;

  bool get feuer => szene['feuer'] == true;
  bool get geschafft => schritte.every((s) => s.erledigt);
  bool get fertig => geschafft && vorbei > 1;
  Iterable<Kochschritt> get dran => schritte.where((s) => s.stufe == stufe && !s.erledigt);

  /// Was gerade gerührt oder geknetet wird: ein eigener Schritt des Rezepts oder das, was eben hineinkam.
  Kochschritt? get ruehrt => offen > 0 ? _geruehrt : null;
  bool get knetet => _geruehrt?.tat == Kochtat.kneten && offen > 0;
  Kochschritt? get wartet => dran.where((s) => s.tat == Kochtat.deckel && s.menge >= 1).firstOrNull;
  bool get blind => _blind;

  /// Wie glatt es schon ist.
  double get glatt => gesamt <= 0 ? 1 : 1 - offen / gesamt;

  /// Darf [s] jetzt in den Topf?
  Kochereignis nimm(Kochschritt s) {
    if (s.erledigt) return Kochereignis.nichts;
    if (s.stufe == stufe) return Kochereignis.nichts;
    fehler++;
    return offen > 0 && s.stufe == stufe + 1 ? Kochereignis.erst : Kochereignis.zufrueh;
  }

  /// Schüttet [d] von [s] in den Topf, eins ist alles.
  Kochereignis schuette(Kochschritt s, double d) {
    if (s.erledigt || s.stufe != stufe || s.menge >= 1) return Kochereignis.nichts;
    s.menge = math.min(1, s.menge + d);
    notifyListeners();
    if (s.menge < 1) return Kochereignis.nichts;
    // Der Deckel ist erst fertig, wenn genug Zeit vergangen ist.
    if (s.tat == Kochtat.deckel && s.sek > 0) return Kochereignis.drin;
    return _rein(s);
  }

  Kochereignis schneide(Kochschritt s) {
    if (s.stufe != stufe || s.schnitte >= s.alleSchnitte || _blind) return Kochereignis.nichts;
    s.schnitte++;
    traenen = math.min(1, traenen + 0.15);
    notifyListeners();
    if (s.schnitte % schnitteJe == 0) return Kochereignis.klein;
    if (traenen < 1) return Kochereignis.schnitt;
    _blind = true;
    return Kochereignis.weint;
  }

  /// Legt einen Fladen auf die Platte.
  Kochereignis forme(Kochschritt s) {
    if (s.stufe != stufe || s.erledigt || fladen >= s.anzahl) return Kochereignis.nichts;
    fladen++;
    s.menge = fladen / s.anzahl;
    notifyListeners();
    return fladen < s.anzahl ? Kochereignis.fladen : _rein(s);
  }

  Kochereignis _rein(Kochschritt s) {
    s.erledigt = true;
    drin.add(s);
    if (s.runden > 0 && s.liegt) {
      offen += s.runden;
      gesamt = offen;
      _geruehrt = s;
      ruhe = 0;
    }
    _weiter();
    notifyListeners();
    return geschafft ? Kochereignis.geschafft : Kochereignis.drin;
  }

  void _weiter() {
    if (offen > 0 || dran.isNotEmpty || geschafft) return;
    stufe++;
    // Rühren und Kneten beginnen von selbst, dafür liegt nichts auf dem Tisch.
    final s = dran.firstOrNull;
    if (s != null && !s.liegt) {
      gesamt = offen = math.max(1, s.runden);
      _geruehrt = s;
      ruhe = 0;
    }
  }

  /// Rührt oder knetet [runden] weit in [dt] Sekunden.
  Kochereignis ruehre(double runden, double dt) {
    ruhe = 0;
    if (offen <= 0 || _pause > 0) return Kochereignis.nichts;
    _tempo += (runden.abs() / math.max(dt, 1 / 60) - _tempo) * 0.25;
    if (_tempo > (_geruehrt?.tempo ?? eilig)) {
      _tempo = 0;
      _pause = 0.8;
      fehler++;
      notifyListeners();
      return Kochereignis.spritzt;
    }
    offen = math.max(0, offen - runden.abs());
    notifyListeners();
    if (offen > 1e-6) return Kochereignis.nichts;
    offen = 0;
    final s = _geruehrt!;
    if (!s.liegt) {
      s.erledigt = true;
      drin.add(s);
    }
    _weiter();
    return geschafft ? Kochereignis.geschafft : Kochereignis.glatt;
  }

  /// Wer gerade zuletzt gerührt wurde, für das, was danach jemand sagt.
  Kochschritt? get zuletzt => _geruehrt;

  /// Unter den Deckel schauen. Das gibt Ärger.
  Kochereignis schaue() {
    if (wartet == null || spalt > 0.5) return Kochereignis.nichts;
    spalt = 1;
    fehler++;
    bedeckt = math.max(0, bedeckt - 2);
    notifyListeners();
    return Kochereignis.nachgesehen;
  }

  void tipp() {
    tipps++;
    gezeigt = dran.firstOrNull ?? _geruehrt;
    notifyListeners();
  }

  Kochereignis schritt(double dt) {
    var e = Kochereignis.nichts;
    _tempo *= math.exp(-dt * 4);
    _pause = math.max(0, _pause - dt);
    traenen = math.max(0, traenen - dt * (_blind ? 0.3 : 0.1));
    if (traenen < 0.35) _blind = false;
    spalt = math.max(0, spalt - dt * 1.6);
    if (gezeigt != null && gezeigt!.erledigt) gezeigt = null;
    if (feuer && offen > 0 && !knetet) {
      ruhe += dt;
      if (ruhe > geduld) {
        ruhe = 0;
        fehler++;
        // Was ansetzt, muss man wieder losrühren.
        offen = math.min(gesamt, offen + 1);
        e = Kochereignis.brennt;
      }
    }
    if (wartet case final s? when spalt == 0) {
      bedeckt += dt;
      if (bedeckt >= s.sek) e = _rein(s);
    }
    if (geschafft) vorbei += dt;
    notifyListeners();
    return e;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : fehler <= 1 && tipps == 0
        ? 3
        : fehler <= 5 && tipps <= 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
