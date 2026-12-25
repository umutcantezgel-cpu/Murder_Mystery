import 'dart:math' as math;

import 'package:flutter/widgets.dart' show ChangeNotifier;

import 'handgriff.dart';

/// Was auf der Bühne zu sehen ist, während jemand auf den nächsten Satz wartet.
enum Buehnengeste { fenster, drohen, werben, ablegen, krone, platz, horchen, schwoeren }

/// Eine Karte aus dem Souffleurkasten.
class Textkarte {
  const Textkarte({required this.id, required this.text, required this.geste, this.tut = '', this.falsch = '', this.pause = false});

  factory Textkarte.aus(Map<String, Object?> m) => Textkarte(
    id: m.text('id'),
    text: m.text('text'),
    geste: Buehnengeste.values.firstWhere((g) => g.name == m.text('geste'), orElse: () => Buehnengeste.horchen),
    tut: m.text('tut'),
    falsch: m.text('falsch'),
    pause: m['pause'] == true,
  );

  final String id, text;
  final Buehnengeste geste;

  /// Die Regieanweisung, was dasteht, wenn man diese Karte zu früh flüstert, und ob danach eine Pause kommt.
  final String tut, falsch;
  final bool pause;

  /// So lange braucht man, um das zu flüstern.
  double get dauer => (0.9 + text.split(' ').length * 0.19).clamp(1.4, 3.6);
}

enum Souffleurlage { wartet, verneint, spricht, pause, aus }

enum Souffleurding { falsch, sitzt, spricht, pause, psst, weiter, ende }

/// Jemand steht auf der Bühne und bleibt hängen. Im Kasten liegen die Karten durcheinander. Man sieht, was gerade gespielt wird,
/// sucht den Satz dazu und führt ihn flüsternd bis ans Ohr. An einer Stelle hängt niemand. Da ist nur eine Pause.
class SouffleurSpiel extends ChangeNotifier {
  SouffleurSpiel(Map<String, Object?> szene) : karten = [for (final k in szene.liste('karten')) Textkarte.aus(k)] {
    final n = karten.length;
    // Gemischt, aber für alle gleich: So lässt sich darüber reden.
    stapel = [for (var i = 0; i < n; i++) i];
    var z = 5 + n * 7;
    for (var i = n - 1; i > 0; i--) {
      z = (z * 73 + 41) % 1009;
      final j = z % (i + 1), t = stapel[i];
      stapel[i] = stapel[j];
      stapel[j] = t;
    }
    if (n > 2 && stapel.first == 0) stapel.add(stapel.removeAt(0));
  }

  /// In der richtigen Reihenfolge.
  final List<Textkarte> karten;

  /// Wie sie im Kasten liegen: an Platz `i` liegt die Karte `stapel[i]`.
  late final List<int> stapel;

  static const pausenlang = 4.5, verneintlang = 1.5, schluss = 1.4;

  int nummer = 0;
  Souffleurlage lage = Souffleurlage.wartet;

  /// Die Karte in der Hand, und die, die zuletzt nicht gepasst hat.
  int? hand;
  Textkarte? zuletzt;

  /// Wie viel vom Satz schon angekommen ist, und wie lange die Lage schon dauert.
  double t = 0, seit = 0;

  /// Kommt das Flüstern gerade an?
  bool kommtAn = false, selbst = false;
  int falsch = 0, gestoert = 0, tipps = 0;
  int _hilfe = 0;
  double _stoert = 0;

  Textkarte get karte => karten[math.min(nummer, karten.length - 1)];
  bool get geschafft => lage == Souffleurlage.aus;
  bool get fertig => geschafft && seit > schluss;
  bool liegt(int i) => i > nummer || i == nummer && lage != Souffleurlage.spricht && !geschafft;

  /// Darf man gerade eine Karte nehmen?
  bool get offen => lage == Souffleurlage.wartet || lage == Souffleurlage.verneint || lage == Souffleurlage.pause;

  /// Nach dem ersten Tipp leuchtet die richtige.
  int? get glimmt => _hilfe > 0 && lage == Souffleurlage.wartet ? nummer : null;

  double get sprechdauer => karte.dauer * 0.8 + 0.9;

  void nimm(int i) {
    if (!offen || !liegt(i) || hand == i) return;
    // Wer die nächste schon in der Hand hat, muss das Kopfschütteln nicht abwarten.
    if (lage == Souffleurlage.verneint) _gehe(Souffleurlage.wartet);
    hand = i;
    t = 0;
    notifyListeners();
  }

  void _gehe(Souffleurlage l) {
    lage = l;
    seit = 0;
    kommtAn = false;
  }

  /// [an]: Es wird gerade geflüstert, und das Ohr ist nah genug.
  Souffleurding? schritt(double dt, {bool an = false}) {
    seit += dt;
    kommtAn = false;
    switch (lage) {
      case Souffleurlage.wartet:
        if (selbst) {
          hand = nummer;
          an = true;
        }
        final h = hand;
        if (h == null) return null;
        kommtAn = an;
        if (an) {
          t = math.min(1, t + dt / karten[h].dauer);
          // Schon nach ein paar Wörtern merkt man auf der Bühne, dass das nicht hierhergehört.
          if (h != nummer && t > 0.36) {
            falsch++;
            zuletzt = karten[h];
            hand = null;
            t = 0;
            _gehe(Souffleurlage.verneint);
            notifyListeners();
            return Souffleurding.falsch;
          }
          if (t >= 1) {
            hand = null;
            selbst = false;
            _hilfe = 0;
            _gehe(Souffleurlage.spricht);
            notifyListeners();
            return Souffleurding.sitzt;
          }
        } else {
          t = math.max(0, t - dt * 0.22);
        }
        notifyListeners();
      case Souffleurlage.verneint:
        if (seit > verneintlang) {
          _gehe(Souffleurlage.wartet);
          notifyListeners();
          return Souffleurding.weiter;
        }
      case Souffleurlage.spricht:
        if (seit < sprechdauer) return null;
        final pause = karte.pause;
        t = 0;
        if (nummer == karten.length - 1) {
          _gehe(Souffleurlage.aus);
          notifyListeners();
          return Souffleurding.ende;
        }
        nummer++;
        _gehe(pause ? Souffleurlage.pause : Souffleurlage.wartet);
        notifyListeners();
        return pause ? Souffleurding.pause : Souffleurding.weiter;
      case Souffleurlage.pause:
        if (an) {
          _stoert += dt;
          if (_stoert > 0.3) {
            _stoert = 0;
            gestoert++;
            hand = null;
            seit = 0;
            notifyListeners();
            return Souffleurding.psst;
          }
        } else {
          _stoert = 0;
        }
        if (seit > pausenlang) {
          _gehe(Souffleurlage.wartet);
          notifyListeners();
          return Souffleurding.weiter;
        }
      case Souffleurlage.aus:
        break;
    }
    return null;
  }

  /// Erst leuchtet die Karte, dann flüstert sie sich selbst. In der Pause gibt es nichts zu verraten.
  void tipp() {
    if (lage != Souffleurlage.wartet || selbst) return;
    tipps++;
    if (++_hilfe > 1) {
      hand = nummer;
      t = 0;
      selbst = true;
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final f = falsch + tipps + (gestoert > 1 ? 1 : 0);
    return HandgriffErgebnis(geschafft: geschafft, guete: f <= 1 ? 3 : (f <= 4 ? 2 : 1));
  }
}
