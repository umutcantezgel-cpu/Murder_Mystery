import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Erst stehen alle davor, dann ist die Scheibe beschlagen, dann flüstert man, und zuletzt ist es still.
enum Glasphase { gedraenge, wischen, fluestern, still }

/// Was gerade geschehen ist, damit man es hört und liest.
enum Glasding { ruft, geht, wieder, bleibt, allein, damals, heute, falsch, richtig, fertig }

/// Jemand hinter der Scheibe. [text] sagt, was gerufen wird und was davon drinnen ankommt.
class Schatten {
  Schatten(Map<String, Object?> d, this.platz) : id = d.text('id'), text = d.text('text'), wieder = d.text('wieder');

  final String id, text;

  /// Was dasteht, wenn dieser Mensch noch einmal hereinschaut. Leer: Wer geht, bleibt weg.
  final String wieder;

  /// Wo er in der Scheibe steht, null ist links, eins ist rechts.
  final double platz;
  late double x = platz;

  bool gerufen = false, geht = false, weg = false, warDa = false;

  /// Nach welcher Seite er geht.
  int seite = 1;
}

/// Man sitzt drinnen und sieht auf das Milchglas der Haustür. Draußen rufen alle durcheinander, und drinnen kommt etwas ganz anderes an.
/// Also schickt man einen nach dem anderen beiseite, bis nur noch der eine Schatten dasteht, auf den es ankommt. Dann wischt man die
/// beschlagene Scheibe frei und sieht, wer früher einmal dort stand, und flüstert dem Schatten den Satz ins Ohr, der dazu passt.
class MilchglasSpiel extends ChangeNotifier {
  MilchglasSpiel(this.szene) {
    final l = szene.liste('schatten');
    leute = [for (final (i, d) in l.indexed) Schatten(d, l.length < 2 ? 0.5 : 0.1 + 0.8 * _folge(i, l.length) / (l.length - 1))];
    bleibt = Schatten({'id': szene.text('bleibt')}, 0.5);
    worte = [for (final d in szene.liste('worte')) (text: d.text('text'), gut: d['gut'] == true, sagt: d.text('sagt'))];
    zerknuellt = List.filled(worte.length, false);
    if (leute.isEmpty) phase = Glasphase.wischen;
  }

  /// Wer nacheinander dran ist, steht nicht nebeneinander.
  static int _folge(int i, int n) => i.isEven ? i ~/ 2 : n - 1 - i ~/ 2;

  final Map<String, Object?> szene;

  /// Alle, die beiseitegehen sollen, und der eine, der stehen bleibt.
  late final List<Schatten> leute;
  late final Schatten bleibt;
  late final List<({String text, bool gut, String sagt})> worte;
  late final List<bool> zerknuellt;

  Glasphase phase = Glasphase.gedraenge;
  double seit = 0;
  int fehler = 0, tipps = 0;

  /// Wen oder was der Tipp zeigt: ein Schatten oder ein Zettel, je nach Phase.
  int? glimmt;

  Schatten? _gezogen;
  double _griff = 0;

  // --------------------------------------------------------------- Das Gedränge

  static const _zu = 0.24;
  Iterable<Schatten> get da => leute.where((s) => !s.weg);

  /// So viele sind schon gegangen.
  int get gegangen => leute.where((s) => s.weg).length;

  /// Den Schatten anfassen. Beim ersten Mal ruft er, was er zu sagen hat.
  Glasding? fass(Schatten s, double x) {
    if (phase != Glasphase.gedraenge || s.geht || s.weg) return null;
    _gezogen = s;
    _griff = x - s.x;
    if (s.gerufen || s == bleibt) return null;
    s.gerufen = true;
    notifyListeners();
    return Glasding.ruft;
  }

  void zieh(double x) {
    if (_gezogen case final s?) {
      s.x = x - _griff;
      notifyListeners();
    }
  }

  /// Loslassen: Wer weit genug zur Seite geschoben ist, geht. Kurz angetippt geht er von selbst zur näheren Seite.
  Glasding? lass({bool kurz = false}) {
    final s = _gezogen;
    _gezogen = null;
    if (s == null) return null;
    final weit = s.x - s.platz;
    if (!kurz && weit.abs() < _zu && s.x > 0 && s.x < 1) return null;
    if (s == bleibt) {
      if (!kurz) fehler++;
      notifyListeners();
      return Glasding.bleibt;
    }
    s.seite = kurz ? (s.platz < 0.5 ? -1 : 1) : (weit < 0 ? -1 : 1);
    s.geht = true;
    if (glimmt == leute.indexOf(s)) glimmt = null;
    notifyListeners();
    return Glasding.geht;
  }

  // --------------------------------------------------------------- Die Scheibe

  /// Die Scheibe in Feldern: Was gewischt ist, bleibt frei.
  static const spalten = 9, reihen = 13;
  final _frei = <int>{};
  double get anteil => _frei.length / (spalten * reihen);

  /// So viel muss frei sein, dann sieht man genug.
  static const genug = 0.74;

  /// Über die Stelle [x], [y] wischen (null bis eins), so breit wie [rx] und so hoch wie [ry].
  Glasding? wisch(double x, double y, double rx, double ry) {
    if (phase != Glasphase.wischen) return null;
    for (var j = 0; j < reihen; j++) {
      for (var i = 0; i < spalten; i++) {
        final a = ((i + 0.5) / spalten - x) / rx, b = ((j + 0.5) / reihen - y) / ry;
        if (a * a + b * b < 1.1) _frei.add(j * spalten + i);
      }
    }
    glimmt = null;
    notifyListeners();
    if (anteil < genug) return null;
    phase = Glasphase.fluestern;
    seit = 0;
    return Glasding.damals;
  }

  // --------------------------------------------------------------- Der Satz

  /// So lange sieht man, wie es damals war, bevor wieder heute ist.
  static const damals = 4.2;

  /// Ob man schon flüstern kann.
  bool get heute => phase == Glasphase.still || phase == Glasphase.fluestern && seit > damals;

  Glasding? fluestere(int i) {
    if (phase != Glasphase.fluestern || !heute || zerknuellt[i]) return null;
    if (worte[i].gut) {
      phase = Glasphase.still;
      seit = 0;
      glimmt = null;
      notifyListeners();
      return Glasding.richtig;
    }
    zerknuellt[i] = true;
    fehler++;
    notifyListeners();
    return Glasding.falsch;
  }

  static const stille = 3.0;
  bool get geschafft => phase == Glasphase.still;
  bool get fertig => geschafft && seit > stille;

  // --------------------------------------------------------------- Uhr und Tipp

  Glasding? schritt(double dt) {
    final war = fertig, warHeute = heute;
    seit += dt;
    Glasding? was;
    for (final s in [...leute, bleibt]) {
      if (s.geht) {
        s.x += s.seite * dt * 1.5;
        if (s.x < -0.45 || s.x > 1.45) {
          s
            ..geht = false
            ..weg = true;
        }
      } else if (s != _gezogen && !s.weg) {
        s.x += (s.platz - s.x) * (1 - math.exp(-dt * 7));
      }
    }
    if (phase == Glasphase.gedraenge) {
      // Mancher schaut noch einmal herein, wenn es ruhiger geworden ist, und zwar von der anderen Seite.
      final noch = leute.where((s) => s.weg && !s.warDa && s.wieder.isNotEmpty).firstOrNull;
      if (noch != null && leute.where((s) => !s.weg).length < 2) {
        noch
          ..weg = false
          ..warDa = true
          ..x = noch.seite > 0 ? -0.4 : 1.4;
        was = Glasding.wieder;
      } else if (leute.every((s) => s.weg)) {
        phase = Glasphase.wischen;
        seit = 0;
        was = Glasding.allein;
      }
    }
    notifyListeners();
    if (!warHeute && heute && phase == Glasphase.fluestern) return Glasding.heute;
    if (!war && fertig) return Glasding.fertig;
    return was;
  }

  /// Erst leuchtet jemand, dann geht er. Eine Bahn der Scheibe wischt sich selbst. Zuletzt fällt ein Zettel weg.
  Glasding? tipp() {
    if (geschafft) return null;
    tipps++;
    switch (phase) {
      case Glasphase.gedraenge:
        if (glimmt case final i?) {
          final s = leute[i], rief = s.gerufen;
          glimmt = null;
          if (s.geht || s.weg) return null;
          s
            ..gerufen = true
            ..seite = s.platz < 0.5 ? -1 : 1
            ..geht = true;
          notifyListeners();
          return rief ? Glasding.geht : Glasding.ruft;
        }
        glimmt = leute.indexWhere((s) => !s.weg && !s.geht);
        if (glimmt == -1) glimmt = null;
      case Glasphase.wischen:
        for (var j = 0; j < reihen; j++) {
          if ([for (var i = 0; i < spalten; i++) i].every((i) => _frei.contains(j * spalten + i))) continue;
          return wisch(0.5, (j + 1.5) / reihen, 9, 2.2 / reihen);
        }
      case Glasphase.fluestern:
        if (!heute) return null;
        final i = [for (var k = 0; k < worte.length; k++) k].where((k) => !worte[k].gut && !zerknuellt[k]).firstOrNull;
        if (i == null) return fluestere(worte.indexWhere((w) => w.gut));
        zerknuellt[i] = true;
      case Glasphase.still:
    }
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: fehler + tipps == 0 ? 3 : (fehler + tipps <= 3 ? 2 : 1));
}
