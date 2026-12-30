import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Womit sich jemand verrät, der eigentlich stillstehen soll, und wie lange das dauert.
enum Regung {
  /// Steht wirklich still.
  still(0),

  /// Der Fuß klopft den Takt mit.
  wippt(1.9),

  /// Der Kopf geht zurück, dann nickt er mit einem Ruck.
  niest(1.7),

  /// Die Schultern hüpfen.
  kichert(1.8),

  /// Unter dem Umhang bläht sich etwas und raschelt.
  knistert(1.7),

  /// Ein Handschuh kommt heraus und kratzt die Nase der Maske.
  kratzt(2),

  /// Der Kopf sinkt langsam und fährt wieder hoch.
  nickt(2.6),

  /// Die ganze Gestalt pendelt wie ein Boot am Steg.
  schwankt(2.4),

  /// Der Kopf dreht sich zur Seite, dorthin, wo es etwas zu sehen gibt.
  schielt(2);

  const Regung(this.dauer);

  final double dauer;
}

/// Jemand in weißer Maske und schwarzem Umhang.
class Statue {
  Statue(Map<String, Object?> d)
    : id = d.text('id'),
      name = d.text('name'),
      merkmal = d.text('merkmal'),
      gut = d.text('gut'),
      irrtum = d.text('irrtum'),
      art = Regung.values.byName(d.text('art', 'still')),
      haut = d.text('haut', 'e6c0a2'),
      haar = d.text('haar', '4a3524');

  final String id, name;

  /// Was auf der Karte steht: woran man diesen Menschen sonst erkennt.
  final String merkmal;

  /// Was gesagt wird, wenn man recht hat, und was, wenn man diesen Menschen für jemand anderen hält.
  final String gut, irrtum;
  final Regung art;
  final String haut, haar;

  bool get zappelt => art != Regung.still;
}

enum Statuenereignis {
  /// Eine Gestalt fängt an, sich zu regen; das Licht fällt auf sie, und sie erstarrt.
  regung,
  erstarrt,

  /// Der nächste Schlag der Spieluhr.
  schlag,

  /// Die Karte stimmt; jemand anders hebt die Maske; dieselbe Karte passt nicht noch einmal.
  richtig,
  falsch,
  geschafft,
}

/// Acht gleiche Gestalten im dunklen Saal. Wen das Licht trifft, der steht still wie Stein. Wer im Halbdunkel daneben steht, verrät sich.
class StatuenSpiel extends ChangeNotifier {
  StatuenSpiel(this.szene) : statuen = [for (final s in szene.liste('statuen')) Statue(s)], tempo = szene.zahl('tempo', 1), _z = math.Random(szene.zahl('saat', 11).round()) {
    karten = [for (final (i, s) in statuen.indexed) if (s.zappelt) i]..shuffle(math.Random(szene.zahl('saat', 11).round() + 5));
    _ruhe = [for (final _ in statuen) 0.8 + _z.nextDouble() * 4];
  }

  final Map<String, Object?> szene;
  final List<Statue> statuen;

  /// Größer heißt: Sie halten länger durch.
  final double tempo;
  final math.Random _z;

  /// Wer gesucht wird, in der Reihenfolge der Karten.
  late final List<int> karten;
  late final List<double> _ruhe;

  static const schlagzeit = 0.52, zeigt = 3.4;

  /// So nah am Licht steht man still, so weit daneben sieht man noch etwas.
  static const hell = 1.0, daemmer = 3.4;

  /// Wie weit die Regung ist (in Sekunden), oder null.
  final regung = <int, double>{};

  /// Wer erkannt ist, und wer die Maske schon einmal gehoben hat.
  final erkannt = <int>{}, gesehen = <int>{};

  int? figur, karte;

  /// Wer gerade die Maske hebt, und seit wann.
  int? hebt;
  double seitHebt = 0, uhr = 0, seitEnde = 0, _hilfe = 0;
  int fehler = 0, tipps = 0, _schlaege = 0;
  final _faellig = <(Statuenereignis, int)>[];

  bool get geschafft => erkannt.length == karten.length;
  bool get fertig => geschafft && seitEnde > 1.6;

  /// Nach dem ersten Tipp verrät sich vor allem einer.
  int? get verraet => _hilfe > 0 ? karten.where((i) => !erkannt.contains(i)).firstOrNull : null;

  void waehleFigur(int i) {
    if (geschafft || i < 0 || i >= statuen.length || erkannt.contains(i)) return;
    figur = figur == i && karte == null ? null : i;
    _pruefe();
  }

  /// [k] zählt die Karten.
  void waehleKarte(int k) {
    if (geschafft || k < 0 || k >= karten.length || erkannt.contains(karten[k])) return;
    karte = karte == k && figur == null ? null : k;
    _pruefe();
  }

  void _pruefe() {
    final f = figur, k = karte;
    if (f != null && k != null) {
      figur = null;
      hebt = f;
      seitHebt = 0;
      regung.remove(f);
      if (karten[k] == f) {
        karte = null;
        erkannt.add(f);
        _hilfe = 0;
        _faellig.add((Statuenereignis.richtig, f));
        if (geschafft) _faellig.add((Statuenereignis.geschafft, f));
      } else {
        fehler++;
        karte = null;
        gesehen.add(f);
        _faellig.add((Statuenereignis.falsch, f));
      }
    }
    notifyListeners();
  }

  /// Zuerst hält es einer kaum noch aus, beim zweiten Mal steht er da und seine Karte leuchtet.
  void tipp() {
    if (geschafft) return;
    tipps++;
    _hilfe = 16;
    final i = verraet!;
    _ruhe[i] = math.min(_ruhe[i], 0.5);
    if (tipps.isEven) {
      figur = i;
      karte = null;
    }
    notifyListeners();
  }

  /// [abstand] sagt für jede Gestalt, wie weit das Licht weg ist: unter eins steht sie mittendrin.
  List<(Statuenereignis, int)> schritt(double dt, double Function(int) abstand) {
    uhr += dt;
    seitHebt += dt;
    _hilfe = math.max(0, _hilfe - dt);
    if (geschafft) seitEnde += dt;
    if (uhr ~/ schlagzeit >= _schlaege) _faellig.add((Statuenereignis.schlag, _schlaege++));
    if (hebt != null && seitHebt > zeigt && !erkannt.contains(hebt)) hebt = null;
    for (final (i, s) in statuen.indexed) {
      if (!s.zappelt || erkannt.contains(i) || geschafft) continue;
      final d = abstand(i), laeuft = regung[i];
      if (d < hell || hebt == i) {
        // Im Licht hält man die Luft an.
        if (laeuft != null) {
          regung.remove(i);
          _faellig.add((Statuenereignis.erstarrt, i));
        }
        _ruhe[i] = math.max(_ruhe[i], 1.1 + _z.nextDouble() * 0.8);
      } else if (laeuft != null) {
        laeuft + dt > s.art.dauer ? regung.remove(i) : regung[i] = laeuft + dt;
      } else {
        _ruhe[i] -= dt * (d < daemmer ? 1.25 : 0.75);
        // Nie mehr als zwei auf einmal, sonst sieht man keinen.
        if (_ruhe[i] <= 0 && regung.length < 2) {
          regung[i] = 0;
          _ruhe[i] = (verraet == i ? 1.2 : 2.6 + _z.nextDouble() * 2.6) * tempo;
          _faellig.add((Statuenereignis.regung, i));
        }
      }
    }
    notifyListeners();
    if (_faellig.isEmpty) return const [];
    final aus = [..._faellig];
    _faellig.clear();
    return aus;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: tipps == 0 && fehler <= 1 ? 3 : (tipps < 3 ? 2 : 1));
}
