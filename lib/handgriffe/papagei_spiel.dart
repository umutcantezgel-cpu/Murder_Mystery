import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Eine Stimme, die der Papagei nachmacht: ihr Satz, und das Ding, an dem man ihren Menschen erkennt.
class Papastimme {
  Papastimme(this.nr, Map<String, Object?> j)
    : id = j.text('id'),
      satz = j.text('satz'),
      ding = j.text('ding'),
      farbe = j.text('farbe'),
      name = j.text('name'),
      text = j.text('text'),
      gut = j.text('gut'),
      worte = [for (final w in j.text('satz').replaceAll(RegExp('[„“”"]'), '').split(' ')) if (w.isNotEmpty) w];

  final int nr;

  /// [satz] ist, was sie sagt, mit Anführungszeichen. [name] und [text] gehören zum [ding], [gut] kommt, wenn beides beisammen ist.
  final String id, satz, ding, farbe, name, text, gut;
  final List<String> worte;

  /// Wie viele Wörter schon auf der Schnur stecken, und wem die Stimme gehört, sobald man es weiß.
  int steckt = 0;
  bool erkannt = false;
  double seitGanz = 0, seitErkannt = 0;
  bool get ganz => steckt >= worte.length;
}

/// Wo eine Wortfeder gerade ist.
enum Papalage { schnabel, luft, liegt, schnur, weg }

/// Ein Wort aus dem Schnabel, als Feder. Ohne [stimme] redet er selbst.
class Papafeder {
  Papafeder(this.wort, this.stimme, this.folge, this.platz);

  final String wort;
  final int? stimme;

  /// Das wievielte Wort im Satz, und auf welchem Platz der Theke sie landet.
  final int folge, platz;
  Papalage lage = Papalage.schnabel;

  /// Sekunden, seit sie so liegt, und seit sie zuletzt abgewiesen wurde.
  double seit = 0, zuckt = 9;
}

/// Was gerade dran ist: Zucker geben, Wörter fangen, die Stimme erkennen, oder kurz freuen.
enum Papadran { zucker, worte, dinge, pause, fertig }

enum Papasagt { zucker, wort, passt, frueh, eigen, satz, dinge, hand, falsch, richtig, runde, geschafft }

typedef Papamelder = void Function(Papasagt was, {Papafeder? feder, Papastimme? stimme, int? ding});

/// Ein Papagei redet mit mehreren Stimmen durcheinander. Jede Stimme hat eigene Federn. Man fängt die Wörter in der richtigen
/// Reihenfolge und hält ihm dann das Ding hin, das dem Menschen gehört, den er nachmacht.
class PapageiSpiel extends ChangeNotifier {
  PapageiSpiel(this.szene) {
    for (final (i, j) in szene.liste('stimmen').indexed) {
      stimmen.add(Papastimme(i, j));
    }
    runden.addAll([for (final r in szene.liste('runden')) (stimmen: [for (final id in r.worte('stimmen')) stimmen.indexWhere((s) => s.id == id)], eigen: r.text('eigen').split(' ')..removeWhere((w) => w.isEmpty))]);
    if (runden.isEmpty) runden.add((stimmen: [for (final s in stimmen) s.nr], eigen: const []));
    _zufall = math.Random(szene.text('id').codeUnits.fold<int>(77, (a, b) => (a * 31 + b) & 0xFFFFFF));
    dinge = [for (final s in stimmen) s.nr]..shuffle(_zufall);
    plaetze = [for (final r in runden) r.stimmen.fold<int>(r.eigen.length, (a, s) => a + stimmen[s].worte.length)].reduce(math.max);
  }

  /// Von Wort zu Wort, und wie lange eine Feder bis auf die Theke braucht.
  static const takt = 0.62, flug = 2.4;

  final Map<String, Object?> szene;
  final stimmen = <Papastimme>[];
  final runden = <({List<int> stimmen, List<String> eigen})>[];
  late final math.Random _zufall;

  /// Welches Ding wo steht (es gehört der Stimme mit derselben Nummer), und wie viele Federn höchstens auf der Theke liegen.
  late final List<int> dinge;
  late final int plaetze;

  int runde = 0;
  Papadran dran = Papadran.zucker;
  final federn = <Papafeder>[];

  /// Die Stimme, deren Federn man gerade in der Hand hat.
  int? hand;
  int irrtum = 0, luft = 0, tipps = 0;
  double seit = 0, seitWort = 9, seitFalsch = 9;

  /// Wer gerade redet; -1 ist er selbst.
  int? redet;
  double _bis = 0;
  int? _hilf;
  double _hilfTakt = 0;

  List<int> get jetzt => runden[runde].stimmen;
  int get erkannt => stimmen.where((s) => s.erkannt).length;
  bool get geschafft => stimmen.isNotEmpty && erkannt == stimmen.length;
  bool get fertig => dran == Papadran.fertig;
  bool get hilft => _hilf != null;

  HandgriffErgebnis get ergebnis {
    final f = irrtum ~/ 2 + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  // ------------------------------------------------------------------- Zucker

  /// Er bekommt ein Stück Zucker und redet los.
  bool gibZucker() {
    if (dran != Papadran.zucker) return false;
    dran = Papadran.worte;
    seit = 0;
    federn.clear();
    // Die Stimmen reden durcheinander, jede für sich aber in ihrer Reihenfolge.
    final offen = [for (final s in jetzt) (s, [for (final (i, w) in stimmen[s].worte.indexed) (w, i)]), if (runden[runde].eigen.isNotEmpty) (null, [for (final (i, w) in runden[runde].eigen.indexed) (w, i)])];
    final platz = [for (var i = 0; i < plaetze; i++) i]..shuffle(_zufall);
    int? zuletzt = -2;
    while (offen.isNotEmpty) {
      // Lieber die Stimme wechseln als zweimal dieselbe, und lange Sätze eher zuerst.
      final andere = offen.where((o) => o.$1 != zuletzt).toList(), wahl = andere.isEmpty || _zufall.nextInt(5) == 0 ? offen : andere;
      var n = _zufall.nextInt(wahl.fold(0, (a, o) => a + o.$2.length));
      final o = wahl.firstWhere((o) => (n -= o.$2.length) < 0);
      final (w, i) = o.$2.removeAt(0);
      federn.add(Papafeder(w, o.$1, i, platz[federn.length]));
      zuletzt = o.$1;
      if (o.$2.isEmpty) offen.remove(o);
    }
    _bis = 0.9;
    notifyListeners();
    return true;
  }

  // -------------------------------------------------------------------- Wörter

  /// Eine Feder nehmen. Sie fliegt auf die Schnur ihrer Stimme, wenn ihr Wort als nächstes kommt.
  Papasagt? nimm(Papafeder f, Papamelder melde) {
    if (dran != Papadran.worte || _hilf != null || (f.lage != Papalage.luft && f.lage != Papalage.liegt)) return null;
    final v = f.stimme;
    if (v == null) {
      f
        ..lage = Papalage.weg
        ..seit = 0;
      melde(Papasagt.eigen, feder: f);
      notifyListeners();
      return Papasagt.eigen;
    }
    final s = stimmen[v];
    if (f.wort != s.worte[s.steckt]) {
      irrtum++;
      f.zuckt = 0;
      melde(Papasagt.frueh, feder: f, stimme: s);
      notifyListeners();
      return Papasagt.frueh;
    }
    _stecke(f, melde);
    return Papasagt.passt;
  }

  /// Welche Feder auf welchem Platz der Schnur steckt.
  final schnur = <(int, int), Papafeder>{};

  void _stecke(Papafeder f, Papamelder melde) {
    final s = stimmen[f.stimme!];
    if (f.lage == Papalage.luft) luft++;
    schnur[(s.nr, s.steckt)] = f;
    s.steckt++;
    melde(Papasagt.passt, feder: f, stimme: s);
    f
      ..lage = Papalage.schnur
      ..seit = 0;
    if (s.ganz) melde(Papasagt.satz, stimme: s);
    if (jetzt.every((i) => stimmen[i].ganz)) {
      dran = Papadran.dinge;
      seit = 0;
      hand = null;
      melde(Papasagt.dinge);
    }
    notifyListeners();
  }

  // --------------------------------------------------------------------- Dinge

  bool greife(int stimme) {
    if (dran != Papadran.dinge || _hilf != null || !jetzt.contains(stimme) || stimmen[stimme].erkannt || hand == stimme) return false;
    hand = stimme;
    notifyListeners();
    return true;
  }

  /// Die Federn in der Hand zu einem Ding stecken.
  bool? stecke(int ding, Papamelder melde) {
    final h = hand;
    if (dran != Papadran.dinge || h == null || stimmen[ding].erkannt) return null;
    if (h != ding) {
      irrtum += 2;
      seitFalsch = 0;
      melde(Papasagt.falsch, stimme: stimmen[h], ding: ding);
      notifyListeners();
      return false;
    }
    _erkenne(h, melde);
    return true;
  }

  void _erkenne(int i, Papamelder melde) {
    final s = stimmen[i]
      ..erkannt = true
      ..seitErkannt = 0;
    hand = null;
    melde(Papasagt.richtig, stimme: s, ding: i);
    if (jetzt.every((i) => stimmen[i].erkannt)) {
      dran = Papadran.pause;
      seit = 0;
    }
    notifyListeners();
  }

  // --------------------------------------------------------------------- Hilfe

  /// Gibt den Zucker, fängt einen ganzen Satz oder erkennt eine Stimme.
  void tipp(Papamelder melde) {
    if (_hilf != null) return;
    switch (dran) {
      case Papadran.zucker:
        tipps++;
        gibZucker();
        melde(Papasagt.zucker);
      case Papadran.worte:
        tipps++;
        _hilf = jetzt.firstWhere((i) => !stimmen[i].ganz);
        _hilfTakt = 0.2;
      case Papadran.dinge:
        tipps++;
        _erkenne(hand ?? jetzt.firstWhere((i) => !stimmen[i].erkannt), melde);
      case Papadran.pause || Papadran.fertig:
    }
    notifyListeners();
  }

  // ----------------------------------------------------------------------- Uhr

  void schritt(double dt, Papamelder melde) {
    seit += dt;
    seitWort += dt;
    seitFalsch += dt;
    for (final s in stimmen) {
      if (s.ganz) s.seitGanz += dt;
      if (s.erkannt) s.seitErkannt += dt;
    }
    for (final f in federn) {
      f
        ..seit += dt
        ..zuckt += dt;
      if (f.lage == Papalage.luft && f.seit >= flug) {
        f
          ..lage = Papalage.liegt
          ..seit = 0;
      }
    }
    if (dran == Papadran.worte) {
      _bis -= _hilf == null ? dt : dt * 4;
      final naechste = federn.where((f) => f.lage == Papalage.schnabel).firstOrNull;
      if (naechste == null) {
        if (seitWort > takt) redet = null;
      } else if (_bis <= 0) {
        _bis += takt;
        naechste
          ..lage = Papalage.luft
          ..seit = 0;
        redet = naechste.stimme ?? -1;
        seitWort = 0;
        melde(Papasagt.wort, feder: naechste);
        notifyListeners();
      }
      if (_hilf case final h?) {
        _hilfTakt -= dt;
        if (_hilfTakt <= 0) {
          final s = stimmen[h], f = federn.where((f) => f.stimme == h && f.wort == s.worte[s.steckt] && (f.lage == Papalage.luft && f.seit > 0.3 || f.lage == Papalage.liegt)).firstOrNull;
          if (f != null) {
            _hilfTakt = 0.24;
            if (s.steckt == s.worte.length - 1) _hilf = null;
            _stecke(f, melde);
          }
        }
      }
    } else {
      redet = null;
    }
    if (dran == Papadran.pause && seit > 2) {
      seit = 0;
      if (geschafft) {
        dran = Papadran.fertig;
        melde(Papasagt.geschafft);
      } else {
        runde++;
        dran = Papadran.zucker;
        melde(Papasagt.runde);
      }
      notifyListeners();
    }
  }
}
