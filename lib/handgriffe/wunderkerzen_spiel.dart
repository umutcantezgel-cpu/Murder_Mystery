import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Zwei Leute, die sich eine Wunderkerze teilen.
class Kerzenpaar {
  Kerzenpaar(Map<String, Object?> m) : a = m.text('a'), b = m.text('b'), text = m.text('text');

  final String a, b;

  /// Was geschieht, wenn ihre angeht.
  final String text;

  /// Wie heiß die Spitze schon ist. Ab 1 brennt sie.
  double glut = 0;

  /// Sekunden, seit sie brennt.
  double seit = 0;
  bool an = false;

  /// Wie weit sie die Kerze gerade von ihrem Platz weg halten.
  Offset zug = Offset.zero;

  /// Wie viel Licht auf den beiden liegt.
  double hell = 0;
}

/// Was unter der Hand liegt.
enum Kerzengriff { holz, brennt, dunkel, nichts }

enum Kerzenereignis { streichholz, angesteckt, boe }

/// Ein einziges Streichholz anreißen, damit die erste Wunderkerze anstecken und das Licht dann von Paar zu Paar weitergeben.
/// Wer noch im Dunkeln steht, kommt einem ein Stück entgegen. In einer Böe fängt nichts Feuer.
class WunderkerzenSpiel extends ChangeNotifier {
  WunderkerzenSpiel(this.szene) : paare = [for (final p in szene['paare']! as List) Kerzenpaar((p as Map).cast())];

  final Map<String, Object?> szene;
  final List<Kerzenpaar> paare;

  // ---------------------------------------------------------------- Aufstellung

  /// So viel Platz braucht ein Paar in seinen eigenen Maßen.
  static const breit = 28.0, hoch = 22.5;

  /// So weit reicht ein Arm, und so weit kommen die anderen entgegen.
  static const arm = 16.0, entgegen = 15.0;

  /// Wo die Paare stehen, von hinten nach vorn, und wie groß sie sind.
  List<Offset> orte = const [];
  double mass = 1;

  /// Die Streichholzschachtel unten in der Mitte.
  Rect schachtel = Rect.zero;

  /// Verteilt alle auf [frei], so groß wie es geht. Unten bleiben für eine Meldung [unten] Einheiten, dort liegt auch nichts.
  void stelleAuf(Rect frei, {double unten = 5}) {
    final n = paare.length, streifen = math.min(11.0, frei.height * 0.2);
    var platz = Rect.fromLTRB(frei.left, frei.top, frei.right, frei.bottom - streifen);
    var spalten = 1, gross = 0.0;
    for (var s = 1; s <= n; s++) {
      final m = math.min(platz.width / s / breit, platz.height / (n / s).ceil() / hoch);
      if (m > gross) (gross, spalten) = (m, s);
    }
    mass = math.min(gross, 1.3);
    final reihen = (n / spalten).ceil();
    // Niemand steht so weit weg, dass man ihn nicht erreicht.
    final w = math.min(platz.width / spalten, 28.5 * mass), h = math.min(platz.height / reihen, 26 * mass);
    platz = Rect.fromCenter(center: platz.center, width: w * spalten, height: h * reihen);
    orte = [
      for (var i = 0; i < n; i++)
        platz.topLeft +
            Offset(
              // Eine letzte Reihe, die nicht voll ist, steht in der Mitte.
              (i % spalten + 0.5 + (i ~/ spalten == reihen - 1 ? (reihen * spalten - n) / 2 : 0)) * w + (i.isEven ? -0.9 : 0.9) * mass,
              (i ~/ spalten + 0.56) * h + ((i + i ~/ spalten).isEven ? -0.9 : 0.9) * mass,
            ),
    ];
    final g = math.min(1.0, streifen / 9.5);
    schachtel = Rect.fromCenter(center: Offset(frei.center.dx - 3 * g, frei.bottom - unten - 3.8 * g), width: 17 * g, height: 6.4 * g);
    if (!brennt && !holzInHand) holz = holzRuhe;
  }

  Offset get holzRuhe => schachtel.centerRight + Offset(schachtel.height * 0.75, -schachtel.height * 0.2);

  /// Wo die Kerze hinzeigt, solange niemand daran zieht, und wo ihre Spitze jetzt ist.
  Offset ruhe(int i) => orte[i] + Offset(0, -5.2) * mass;
  Offset spitze(int i) => ruhe(i) + paare[i].zug;

  // ---------------------------------------------------------------- Stand

  /// Der Kopf des Streichholzes.
  Offset holz = Offset.zero;
  bool holzInHand = false, brennt = false, holzWeg = false;
  double _gerieben = 0, holzZeit = 0;

  /// Wächst bis 1, wenn die Schachtel nicht mehr gebraucht wird.
  double schachtelWeg = 0;

  /// Das Paar, dessen Kerze man gerade führt.
  int? haelt;
  Offset _hand = Offset.zero, _griff = Offset.zero;

  /// Wer gerade angesteckt wird.
  int? nah;

  /// 0 bis 1, wie stark der Wind weht.
  double boe = 0;
  double _windzeit = 0;

  /// Was von allein geht, wenn man einen Tipp nimmt: von wem (null: vom Streichholz) zu wem.
  ({int? von, int nach})? _allein;

  int tipps = 0;
  double fest = 0;

  int get lichter => paare.where((p) => p.an).length;
  bool get alle => lichter == paare.length;
  bool get fertig => alle && fest >= 1.6;
  bool get vonAllein => _allein != null;

  /// Wo die Flamme ist, die man führt.
  Offset? get flamme => haelt != null
      ? spitze(haelt!)
      : holzInHand && brennt
      ? holz
      : null;

  /// Das nächste Paar bei [p], in Reichweite eines Fingers.
  int? paarBei(Offset p) {
    int? wer;
    var nah = double.infinity;
    for (var i = 0; i < paare.length; i++) {
      final d = Offset((p - orte[i]).dx / (breit / 2), (p - orte[i]).dy / (hoch / 2)).distance / mass;
      if (d < 1.05 && d < nah) (nah, wer) = (d, i);
    }
    return wer;
  }

  Kerzengriff greife(Offset p, {double luft = 4}) {
    if (alle || vonAllein) return Kerzengriff.nichts;
    _hand = p;
    if (!holzWeg && (p - holz).distance < math.max(luft, 6) || !holzWeg && schachtel.inflate(1).contains(p)) {
      holzInHand = true;
      _griff = (p - holz).distance < 8 ? holz - p : Offset.zero;
      return Kerzengriff.holz;
    }
    final i = paarBei(p);
    if (i == null) return Kerzengriff.nichts;
    if (!paare[i].an) return Kerzengriff.dunkel;
    haelt = i;
    _griff = spitze(i) - p;
    // Wer sie am Körper greift, hält sie trotzdem gleich an der Spitze.
    if (_griff.distance > 5 * mass) _griff = Offset.zero;
    return Kerzengriff.brennt;
  }

  /// Die Hand geht nach [p].
  void ziehe(Offset p) {
    if (vonAllein) return;
    if (holzInHand) {
      final neu = p + _griff;
      if (!brennt && (schachtel.inflate(2).contains(neu) || schachtel.inflate(2).contains(holz))) _gerieben += (neu - holz).distance;
      holz = neu;
    }
    _hand = p;
    notifyListeners();
  }

  void lasse() {
    if (vonAllein) return;
    haelt = null;
    holzInHand = false;
    notifyListeners();
  }

  /// Wer von einem brennenden Paar aus zu erreichen ist, und von welchem am leichtesten.
  int? nachbar(int nach) {
    int? von;
    var kurz = (arm + entgegen) * mass;
    for (var i = 0; i < paare.length; i++) {
      final d = (ruhe(i) - ruhe(nach)).distance;
      if (paare[i].an && d < kurz) (kurz, von) = (d, i);
    }
    return von;
  }

  /// Gibt das Licht von allein an [nach] weiter, wenn jemand daneben schon eines hat.
  bool reicheAn(int nach) {
    if (vonAllein || paare[nach].an || lichter == 0) return false;
    final von = nachbar(nach);
    if (von == null) return false;
    haelt = von;
    holzInHand = false;
    _allein = (von: von, nach: nach);
    return true;
  }

  /// Das nächste Licht geht von allein an.
  void tipp() {
    if (alle || vonAllein) return;
    tipps++;
    if (lichter == 0) {
      // Vom Streichholz zum Paar gleich daneben.
      var nach = 0;
      for (var i = 1; i < paare.length; i++) {
        if ((ruhe(i) - holz).distance < (ruhe(nach) - holz).distance) nach = i;
      }
      holzInHand = true;
      _allein = (von: null, nach: nach);
    } else {
      for (var i = paare.length - 1; i >= 0; i--) {
        if (reicheAn(i)) break;
      }
    }
    notifyListeners();
  }

  static Offset _hoechstens(Offset o, double r) => o.distance <= r ? o : o / o.distance * r;

  /// Ein Bild weiter. Meldet, was dabei geschehen ist, mit dem Paar dazu.
  List<(Kerzenereignis, int?)> schritt(double dt) {
    final was = <(Kerzenereignis, int?)>[];
    if (brennt && !holzWeg) holzZeit += dt;
    if (holzWeg) schachtelWeg = math.min(1, schachtelWeg + dt * 1.6);

    // Der Wind kommt und geht, sobald die erste brennt.
    if (lichter > 0 && !alle) {
      final vor = _windzeit;
      _windzeit += dt;
      final p = _windzeit % 9;
      if (p >= 7 && vor % 9 < 7) was.add((Kerzenereignis.boe, null));
      boe = p < 7 ? 0 : math.sin((p - 7) / 2 * math.pi);
    } else {
      boe = math.max(0, boe - dt);
    }

    if (_allein case final a?) {
      final ziel = ruhe(a.nach);
      if (a.von == null) {
        // Erst über die Schachtel, dann hinüber.
        if (!brennt) {
          _gerieben += 14 * dt;
          holz = Offset.lerp(schachtel.centerLeft, schachtel.centerRight, 0.5 + 0.5 * math.sin(_gerieben * 1.3))! + Offset(0, -schachtel.height * 0.3);
        } else {
          holz += _hoechstens(ziel - holz, 55 * dt);
        }
      } else {
        _hand = ziel;
        _griff = Offset.zero;
      }
    }

    if (holzInHand && !brennt) {
      if (_gerieben > schachtel.width * 0.55) {
        brennt = true;
        was.add((Kerzenereignis.streichholz, null));
      } else if (!vonAllein) {
        _gerieben = math.max(0, _gerieben - schachtel.width * 1.1 * dt);
      }
    } else if (!holzInHand && !holzWeg) {
      final heim = holzRuhe - holz;
      holz = heim.distance < 0.05 ? holzRuhe : holz + heim * (1 - math.exp(-9 * dt));
    }

    // Wer der Flamme am nächsten steht, kommt entgegen.
    final f = flamme;
    int? wer;
    var kurz = entgegen * mass;
    if (f != null) {
      for (var i = 0; i < paare.length; i++) {
        final d = (f - ruhe(i)).distance;
        if (!paare[i].an && d < kurz) (kurz, wer) = (d, i);
      }
    }
    nah = null;
    for (var i = 0; i < paare.length; i++) {
      final p = paare[i];
      final ziel = i == haelt
          ? _hoechstens(_hand + _griff - ruhe(i), arm * mass)
          : i == wer
          ? _hoechstens(f! - ruhe(i), entgegen * mass)
          : Offset.zero;
      p.zug += (ziel - p.zug) * (1 - math.exp(-(i == haelt ? 16 : 7) * dt));
      if (!p.an) {
        final beisammen = i == wer && (flamme! - spitze(i)).distance < 3.4 * mass;
        if (beisammen) nah = i;
        p.glut = beisammen && boe < 0.15 ? p.glut + dt / 0.85 : math.max(0, p.glut - dt * (boe > 0.15 ? 1.2 : 0.5));
        if (p.glut >= 1) {
          p.an = true;
          was.add((Kerzenereignis.angesteckt, i));
          _weiter();
        }
      } else {
        p.seit += dt;
      }
      // Licht: das eigene, und ein Stück von dem, das gerade herankommt.
      final licht = p.an ? 1.0 : (i == wer ? 0.55 * (1 - kurz / (entgegen * mass)) + 0.2 * p.glut : 0.0);
      p.hell += (licht - p.hell) * (1 - math.exp(-5 * dt));
    }
    if (alle) fest += dt;
    notifyListeners();
    return was;
  }

  void _weiter() {
    if (holzInHand) {
      holzInHand = false;
      holzWeg = true;
    }
    _allein = null;
    haelt = null;
  }

  void beruehre() => notifyListeners();

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: alle,
    guete: !alle
        ? 0
        : tipps == 0
        ? 3
        : tipps < 3
        ? 2
        : 1,
    gefunden: {if (alle && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
