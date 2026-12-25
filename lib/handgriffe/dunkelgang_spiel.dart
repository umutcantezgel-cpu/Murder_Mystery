import 'dart:math' as math;

import 'package:flutter/widgets.dart' show ChangeNotifier, Offset;

import 'handgriff.dart';

/// Was unterwegs geschieht, immer in dieser Reihenfolge.
enum Gangstueck { aufbruch, klappe, stoss, licht, gurt, greifen, schluessel, brot }

/// Was eben passiert ist, damit es zu hören ist.
enum Gangding { schritt, stolpert, knall, kommt, stoss, gefangen, gefunden, acht, ruf, riss, fort, schlag, reisst, lauf, brot, haelt, ende }

/// Jemandes Weg durch einen dunklen Keller, mit den eigenen Füßen nachgegangen: links, rechts, links. Bei sechs geht eine Klappe auf,
/// und das Licht geht aus. Ändern lässt sich daran nichts. Wohin man auch greift, am Ende hat man dasselbe in der Hand.
class DunkelgangSpiel extends ChangeNotifier {
  DunkelgangSpiel(this.szene);

  final Map<String, Object?> szene;

  Gangstueck stueck = Gangstueck.aufbruch;

  /// Der wievielte Handgriff innerhalb des Stücks.
  int teil = 0;

  /// So viele der zehn Schritte sind getan, und so weit ist die Kamera schon.
  int getan = 0;
  double gegangen = 0;

  /// Der Fuß, der als Nächstes dran ist.
  bool links = true;

  /// Wie weit der Handgriff ist, null bis eins. Beim Drehen: wie weit das Licht noch zur Seite liegt.
  double t = 0, dreh = 1.15, kipp = 0;

  /// Der Rest der zwei Minuten: Schritte auf dem Weg zurück.
  int gelaufen = 0;
  double lauf = 0;

  /// Gerissene Fäden am Gurt.
  int risse = 0;

  /// Die Hand über der Anrichte in Metern, danach der Schlüsselbund über dem Tisch.
  Offset hand = handAnfang;

  /// Wonach sie gegriffen hat und was dann nicht da war.
  final fort = <int>{};

  bool dunkel = false, kerzenAus = false, geschafft = false;
  bool _haelt = false, selbst = false;
  double _pause = 0, _ab = 0, _zeit = 0, _seit = 0, nachher = 0;
  Offset _griff = Offset.zero;
  int tipps = 0, stolperer = 0;

  static const schritte = 10, bisKlappe = 6, zurueck = 6, rucke = 3, schluss = 1.6;
  static const handAnfang = Offset(-0.25, 0.42), leuchter = Offset(0.3, 1.12), brot = Offset(0, 0);

  /// Was sonst noch auf der Anrichte steht, von links nach rechts.
  static const dinge = [Offset(-0.78, 0.98), Offset(-0.4, 1.02), Offset(-0.06, 0.96), Offset(0.74, 1)];

  bool get wartet => _pause > 0;
  bool get haelt => _haelt;
  bool get fertig => geschafft && nachher >= schluss;

  /// Zählt gerade ein Tritt?
  bool get geht => !wartet && !geschafft && (stueck == Gangstueck.aufbruch || stueck == Gangstueck.licht && teil == 1 || stueck == Gangstueck.schluessel && teil == 1);

  /// Ein Tritt mit dem linken oder rechten Fuß. Ohne [linker] ist es immer der richtige.
  Gangding? tritt([bool? linker]) {
    if (stueck == Gangstueck.stoss && kipp > 0.05) {
      // Wer angerempelt wird, fängt sich mit dem Fuß auf der anderen Seite.
      if (linker == true) return null;
      return _weiter(Gangding.gefangen, 0.9);
    }
    if (!geht || _ab > 0) return null;
    if (linker != null && linker != links) {
      stolperer++;
      _ab = 0.25;
      notifyListeners();
      return Gangding.stolpert;
    }
    links = !links;
    if (stueck == Gangstueck.schluessel) {
      _ab = 0.13;
      gelaufen++;
      return gelaufen == zurueck ? _weiter(Gangding.lauf, 0.9) : _melde(Gangding.lauf);
    }
    _ab = 0.3;
    getan++;
    if (getan == bisKlappe) return _weiter(Gangding.schritt, 0.5);
    if (getan == schritte) return _weiter(Gangding.schritt, 1.1);
    return _melde(getan == 8 ? Gangding.acht : Gangding.schritt);
  }

  /// [p] in Teilen der kurzen Seite des Bildschirms.
  void druecke(Offset p) {
    _haelt = true;
    _griff = p;
    notifyListeners();
  }

  Gangding? ziehe(Offset von, Offset nach) {
    if (!_haelt || wartet || geschafft) return null;
    final d = nach - von;
    switch (stueck) {
      case Gangstueck.klappe:
        t = (t - d.dy * 1.5).clamp(0.0, 1.0);
        if (t >= 0.97) return _knall();
      case Gangstueck.licht when teil == 0:
        dreh = (dreh + d.dx * 1.3).clamp(-1.3, 1.3);
        if (dreh.abs() < 0.06) return _gefunden();
      case Gangstueck.gurt:
        t = math.min(1, (nach - _griff).distance * 2.3);
        if (t >= 1) return _ruck();
      case Gangstueck.schluessel when teil == 0:
        t = math.max(t, ((nach - _griff).dy * 2.6).clamp(0.0, 1.0));
        if (t >= 1) return _reisst();
      default:
        return null;
    }
    notifyListeners();
    return null;
  }

  /// Die Hand ist über [ort]: beim Greifen in Metern über dem Boden, beim Brot in Teilen der kurzen Seite.
  Gangding? fuehre(Offset ort) {
    if (!_haelt || wartet || geschafft) return null;
    if (stueck == Gangstueck.greifen) return _greife(ort);
    if (stueck == Gangstueck.brot && teil == 0) {
      hand = ort;
      if (ort.distance < 0.13) return _insBrot();
      notifyListeners();
    }
    return null;
  }

  void lasse() {
    _haelt = false;
    notifyListeners();
  }

  Gangding _greife(Offset ort) {
    hand = ort;
    for (final (i, d) in dinge.indexed) {
      if (!fort.contains(i) && (ort - d).distance < 0.17) {
        fort.add(i);
        notifyListeners();
        return Gangding.fort;
      }
    }
    if ((ort - leuchter).distance < 0.16) {
      kerzenAus = true;
      return _weiter(Gangding.schlag, 2.4);
    }
    return _still;
  }

  static const _still = Gangding.haelt;

  Gangding _knall() {
    t = 1;
    dunkel = true;
    return _weiter(Gangding.knall, 1.3);
  }

  Gangding _gefunden() {
    dreh = 0;
    teil = 1;
    _pause = 0.4;
    return _melde(Gangding.gefunden);
  }

  Gangding _ruck() {
    risse++;
    t = 0;
    _haelt = false;
    return risse >= rucke ? _weiter(Gangding.riss, 0.7) : _melde(Gangding.riss);
  }

  Gangding _reisst() {
    t = 1;
    teil = 1;
    links = true;
    _haelt = false;
    _pause = 0.5;
    return _melde(Gangding.reisst);
  }

  Gangding _insBrot() {
    hand = Offset.zero;
    teil = 1;
    t = 0;
    _haelt = false;
    _pause = 0.8;
    return _melde(Gangding.brot);
  }

  Gangding _melde(Gangding g) {
    _zeit = 0;
    notifyListeners();
    return g;
  }

  /// Das Stück ist zu Ende. Nach [pause] Sekunden fängt das nächste an.
  Gangding _weiter(Gangding g, double pause) {
    _pause = pause;
    _haelt = selbst = false;
    if (stueck == Gangstueck.stoss) kipp = 0;
    stueck = Gangstueck.values[stueck.index + 1];
    teil = 0;
    t = 0;
    _seit = 0;
    if (stueck == Gangstueck.greifen) hand = handAnfang;
    if (stueck == Gangstueck.brot) hand = const Offset(-0.3, 0.42);
    return _melde(g);
  }

  Gangding? schritt(double dt) {
    _ab = math.max(0, _ab - dt);
    if (gegangen < getan) gegangen = math.min(getan.toDouble(), gegangen + dt * (getan - gegangen > 1 ? 3.6 : 2.3));
    if (lauf < gelaufen) lauf = math.min(gelaufen.toDouble(), lauf + dt * 5);
    if (geschafft) {
      nachher += dt;
      notifyListeners();
      return null;
    }
    if (_pause > 0) {
      _pause = math.max(0, _pause - dt);
      notifyListeners();
      return _pause == 0 && stueck == Gangstueck.gurt && risse == 0 ? _melde(Gangding.ruf) : null;
    }
    _zeit += dt;
    _seit += dt;
    if (selbst) {
      if (_selbst(dt) case final g?) return g;
    }
    switch (stueck) {
      case Gangstueck.klappe when !_haelt && !selbst && t > 0:
        t = math.max(0, t - dt * 0.9);
        notifyListeners();
      case Gangstueck.stoss:
        notifyListeners();
        if (t < 1) {
          final war = t;
          t = math.min(1, t + dt / 2.2);
          if (war < 0.05 && t >= 0.05) return Gangding.kommt;
          if (t == 1) {
            kipp = 1;
            _seit = 0;
            return Gangding.stoss;
          }
        } else if (_seit > 4) {
          return _weiter(Gangding.gefangen, 0.9);
        }
      case Gangstueck.gurt when !_haelt && !selbst && t > 0:
        t = math.max(0, t - dt * 3);
        notifyListeners();
      case Gangstueck.greifen when _seit > 6 && !selbst:
        // Lange sucht niemand, den jemand festhält. Die Hand findet von allein dorthin.
        final d = leuchter - hand, g = _greife(hand + d / d.distance * math.min(d.distance, dt * 0.45));
        if (g != _still) return g;
        notifyListeners();
      case Gangstueck.brot when teil == 1:
        if (_haelt || selbst) {
          final war = t;
          t = math.min(1, t + dt / 2.6);
          if (war == 0) return _melde(Gangding.haelt);
          if (t == 1) {
            geschafft = true;
            _haelt = false;
            return _melde(Gangding.ende);
          }
        } else {
          t = math.max(0.001, t - dt * 0.25);
        }
        notifyListeners();
      default:
    }
    return null;
  }

  /// Nach einem Tipp geht dieses Stück von allein zu Ende.
  Gangding? _selbst(double dt) {
    switch (stueck) {
      case Gangstueck.aufbruch || Gangstueck.stoss || Gangstueck.licht || Gangstueck.schluessel when geht || kipp > 0.05:
        return _zeit > 0.42 ? tritt() : null;
      case Gangstueck.klappe:
        t = math.min(1, t + dt / 0.9);
        return t >= 0.97 ? _knall() : null;
      case Gangstueck.licht:
        dreh = dreh > 0 ? math.max(0, dreh - dt * 0.9) : math.min(0, dreh + dt * 0.9);
        return dreh == 0 ? _gefunden() : null;
      case Gangstueck.gurt:
        t = math.min(1, t + dt / 0.5);
        if (t < 1) return null;
        final g = _ruck();
        return g;
      case Gangstueck.greifen:
        final d = leuchter - hand, g = _greife(hand + d / d.distance * math.min(d.distance, dt * 0.7));
        return g == _still ? null : g;
      case Gangstueck.schluessel:
        t = math.min(1, t + dt / 0.7);
        return t >= 1 ? _reisst() : null;
      case Gangstueck.brot when teil == 0:
        hand -= hand / math.max(hand.distance, 0.001) * math.min(hand.distance, dt * 0.5);
        return hand.distance < 0.12 ? _insBrot() : null;
      default:
        return null;
    }
  }

  void tipp() {
    if (geschafft) return;
    tipps++;
    selbst = true;
    notifyListeners();
  }

  /// Hier gibt es nichts falsch zu machen. Nur wer sich führen lässt, bekommt weniger.
  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: tipps <= 1 ? 3 : (tipps <= 4 ? 2 : 1));
}
