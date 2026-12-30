import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Womit es jemand gewesen sein will. [weckt] ist die Kraft, ab der alle aufwachen, [wirft] die, ab der etwas herunterfällt. Über eins: nie.
enum Methode {
  gong(0, 9, leise: true),
  schnarchen(9, 9, laut: true),
  schreien(0.5, 9, leise: true, laut: true),
  niesen(0.55, 0.75, leise: true, laut: true),
  pusten(9, 9, laut: true),

  /// Nicht zu fest, nicht zu sacht.
  ball(0.86, 0.56),
  angel(9, 0.6),
  teppich(9, 0.72),

  /// Zu der genannten Zeit stand der Mensch ganz woanders.
  uhr(9, 9),

  /// Es stand zu viel im Weg.
  kisten(9, 9);

  const Methode(this.weckt, this.wirft, {this.leise = false, this.laut = false});

  final double weckt, wirft;

  /// Welche Versuche man gesehen haben muss, bevor es feststeht.
  final bool leise, laut;

  /// So kann es wirklich gewesen sein: Es fällt, und niemand wacht auf.
  bool get geht => wirft <= 1 && wirft < weckt;

  /// Ab hier gilt ein Versuch als kräftig.
  double get grenze => weckt > 0 && weckt < 1 ? weckt : 0.6;

  /// Hier zählt nicht, wie fest, sondern wie lange man hält.
  bool get dauert => this == uhr || this == kisten;
}

class Gestaendnis {
  Gestaendnis(this.nr, Map<String, Object?> j)
    : art = Methode.values.asNameMap()[j.text('art')] ?? Methode.gong,
      wer = j.text('wer'),
      name = j.text('name'),
      sagt = j.text('sagt'),
      leise = j.text('leise'),
      laut = j.text('laut'),
      ende = j.text('ende'),
      grund = j.text('grund'),
      mit = j.text('mit'),
      um = j.text('um', '0:55'),
      zahl = math.max(1, j.ganz('zahl', 6)),
      aussehen = j['aussehen'] is Map ? (j['aussehen']! as Map).cast<String, dynamic>() : null,
      mitAussehen = j['mit_aussehen'] is Map ? (j['mit_aussehen']! as Map).cast<String, dynamic>() : null;

  final int nr, zahl;
  final Methode art;

  /// Wer gesteht, und wer im Weg stand (nur bei [Methode.uhr]).
  final String wer, name, mit, um;

  /// Was beim Aussuchen, nach einem sachten, nach einem kräftigen Versuch und am Schluss zu hören ist. [grund] steht dann auf dem Zettel.
  final String sagt, leise, laut, ende, grund;
  final Map<String, dynamic>? aussehen, mitAussehen;

  bool sahLeise = false, sahLaut = false, fertig = false, wahr = false;

  /// Bei [Methode.dauert]: wie weit man ist.
  double weit = 0;
}

enum Nachstellage { bereit, haelt, wirkt, klar, fertig }

enum Nachstellsagt { dran, los, schlag, wach, faellt, kiste, sacht, kraeftig, zurueck, klar, wahr, geschafft }

typedef Nachstellmelder = void Function(Nachstellsagt was);

/// Jedes Geständnis einmal nachspielen: halten, loslassen, und sehen, wer aufwacht und was herunterfällt.
class NachstellSpiel extends ChangeNotifier {
  NachstellSpiel(this.szene) {
    leute = [for (final (i, j) in szene.liste('gestaendnisse').indexed) Gestaendnis(i, j)];
  }

  final Map<String, Object?> szene;
  late final List<Gestaendnis> leute;

  Nachstellage lage = Nachstellage.bereit;
  int nr = 0, versuche = 0, tipps = 0;

  /// Wie fest man gerade hält, und wie fest der letzte Versuch war.
  double kraft = 0, stark = 0;

  /// Sekunden in der jetzigen Lage.
  double seit = 0, seitEnde = 0;

  /// So lange bleibt stehen, was gerade gesagt wird (die Szene wartet auf die Stimme).
  double bleibt = 1.6;

  /// Die Hilfe hält selbst fest, bis diese Kraft erreicht ist.
  double? vonSelbst;
  bool gezeigt = false;

  static const volle = 1.5, dauer = 4.2, wirkung = 2.6;

  Gestaendnis get dran => leute[nr];
  int get erledigt => leute.where((g) => g.fertig).length;
  bool get fertig => lage == Nachstellage.fertig;
  bool get weckt => lage == Nachstellage.wirkt && stark >= dran.art.weckt;
  bool get wirft => lage == Nachstellage.wirkt && stark >= dran.art.wirft;

  /// Wann der Schall bei dem Schläfer [i] ist, in Sekunden nach dem Loslassen.
  static double ankunft(int i) => 0.45 + 0.24 * i;
  static const faellt = 0.7;

  bool waehle(int i, Nachstellmelder melde) {
    if (i == nr || leute[i].fertig || lage != Nachstellage.bereit) return false;
    nr = i;
    _bereit();
    melde(Nachstellsagt.dran);
    notifyListeners();
    return true;
  }

  void _bereit() {
    lage = Nachstellage.bereit;
    kraft = stark = seit = bleibt = 0;
    gezeigt = false;
    vonSelbst = null;
  }

  void halte(Nachstellmelder melde) {
    if (lage != Nachstellage.bereit) return;
    lage = Nachstellage.haelt;
    seit = 0;
    kraft = 0;
    melde(Nachstellsagt.los);
    notifyListeners();
  }

  void lasse(Nachstellmelder melde) {
    if (lage != Nachstellage.haelt) return;
    vonSelbst = null;
    if (dran.art.dauert) {
      lage = Nachstellage.bereit;
      seit = 0;
      if (dran.weit > 0.02) melde(Nachstellsagt.zurueck);
      notifyListeners();
      return;
    }
    versuche++;
    stark = math.max(0.1, kraft);
    lage = Nachstellage.wirkt;
    seit = 0;
    melde(Nachstellsagt.schlag);
    notifyListeners();
  }

  /// Bricht ab, ohne dass etwas geschieht.
  void verwirf() {
    if (lage == Nachstellage.haelt && vonSelbst == null) _bereit();
    notifyListeners();
  }

  void tipp(Nachstellmelder melde) {
    if (lage != Nachstellage.bereit) return;
    tipps++;
    if (!gezeigt) {
      gezeigt = true;
      notifyListeners();
      return;
    }
    final g = dran, a = g.art;
    halte(melde);
    vonSelbst = a.dauert ? 2 : (a.geht ? (a.wirft + math.min(1, a.weckt)) / 2 : (a.laut && !g.sahLaut ? 0.95 : 0.2));
    notifyListeners();
  }

  /// Wer nicht warten mag.
  void eile() {
    if (lage == Nachstellage.klar && seit > 0.5) seit = math.max(seit, bleibt);
  }

  void schritt(double dt, Nachstellmelder melde) {
    final vorher = seit;
    seit += dt;
    final g = dran, a = g.art;
    switch (lage) {
      case Nachstellage.bereit:
        // Losgelassen rutscht alles wieder zurück, die Zeit bleibt stehen.
        if (a == Methode.kisten && g.weit > 0) g.weit = math.max(0, g.weit - dt * 0.5);
      case Nachstellage.haelt:
        if (a.dauert) {
          final k = (g.weit * g.zahl).floor();
          g.weit = math.min(1, g.weit + dt / dauer);
          if (a == Methode.kisten && (g.weit * g.zahl).floor() > k) melde(Nachstellsagt.kiste);
          if (g.weit >= 1) _klar(melde);
        } else {
          kraft = math.min(1, kraft + dt / volle);
          if (vonSelbst != null && kraft >= vonSelbst!) lasse(melde);
        }
      case Nachstellage.wirkt:
        if (weckt && vorher < ankunft(0) && seit >= ankunft(0)) melde(Nachstellsagt.wach);
        if (wirft && vorher < faellt && seit >= faellt) melde(Nachstellsagt.faellt);
        if (vorher < 1.2 && seit >= 1.2) {
          final fest = a.geht ? wirft : stark >= a.grenze;
          fest ? g.sahLaut = true : g.sahLeise = true;
          if (!(a.geht && wirft && !weckt)) melde(fest ? Nachstellsagt.kraeftig : Nachstellsagt.sacht);
        }
        if (seit >= math.max(wirkung, bleibt)) {
          if (a.geht) {
            wirft && !weckt ? _klar(melde) : _bereit();
          } else {
            (!a.leise || g.sahLeise) && (!a.laut || g.sahLaut) ? _klar(melde) : _bereit();
          }
        }
      case Nachstellage.klar:
        if (seit >= bleibt) {
          final n = [for (var i = 1; i <= leute.length; i++) (nr + i) % leute.length].where((i) => !leute[i].fertig).firstOrNull;
          if (n == null) {
            lage = Nachstellage.fertig;
            melde(Nachstellsagt.geschafft);
          } else {
            nr = n;
            _bereit();
            melde(Nachstellsagt.dran);
          }
        }
      case Nachstellage.fertig:
        seitEnde += dt;
    }
    notifyListeners();
  }

  void _klar(Nachstellmelder melde) {
    lage = Nachstellage.klar;
    vonSelbst = null;
    seit = 0;
    bleibt = 2.4;
    dran
      ..fertig = true
      ..wahr = dran.art.geht;
    melde(dran.wahr ? Nachstellsagt.wahr : Nachstellsagt.klar);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: fertig, guete: (3 - tipps ~/ 3 - (versuche > leute.length * 4 ? 1 : 0)).clamp(1, 3));
}
