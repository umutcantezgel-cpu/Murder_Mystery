import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Stoppding { los, gestoppt, alle, daneben, vergessen, ja, nein, selbst, fertig }

enum Stoppphase { messen, frage, geschafft }

/// Etwas, das zur Viertelstunde schlägt, und wie viele Sekunden zu spät.
class Schlagwerk {
  Schlagwerk(Map<String, Object?> d) : id = d.text('id'), art = d.text('art', d.text('id')), nach = d.zahl('nach'), text = d.text('text'), nein = d.text('nein');

  /// Wie es aussieht und klingt: `kirche`, `telefon`, `kuckuck`, `mond`, `standuhr`, `radio`, `wecker`.
  final String id, art;
  final double nach;

  /// Was man denkt, wenn man es gemessen hat, und wenn man bei der Frage am Ende darauf zeigt.
  final String text, nein;
}

/// Eine Viertelstunde nach der anderen vergeht im Flug, und jedes Mal schlägt alles. Wer etwas im richtigen Augenblick antippt, startet damit die
/// Stoppuhr, und wer danach etwas anderes antippt, hält sie an. So findet man heraus, wer wem hinterhergeht.
class StoppuhrSpiel extends ChangeNotifier {
  StoppuhrSpiel(this.szene) {
    werke = [for (final d in szene.liste('werke')) Schlagwerk(d)];
    bekannt[werke.first.id] = werke.first.nach;
    laenge = vorlauf + werke.fold(0.0, (m, w) => math.max(m, w.nach)) + 3.2;
  }

  final Map<String, Object?> szene;
  late final List<Schlagwerk> werke;

  /// So lange dauert hier eine Viertelstunde.
  late final double laenge;
  static const vorlauf = 1.6;

  /// Wie früh und wie spät man drücken darf.
  static const frueh = 0.18, spaet = 1.3;

  /// Wie spät es in dieser Viertelstunde ist, und die wievielte es ist.
  double t = 0;
  int runde = 0;

  /// Womit die Stoppuhr gestartet wurde.
  String? laeuft;
  bool _hatGestoppt = false;

  /// Was die Stoppuhr zuletzt gemessen hat.
  double? steht;

  /// Von wem man schon weiß, wie weit er hinterhergeht.
  final bekannt = <String, double>{};
  final _paare = <(String, String, double)>[];

  Stoppphase phase = Stoppphase.messen;
  double seit = 0;
  int fehler = 0, tipps = 0;
  String? glimmt;

  Schlagwerk werk(String id) => werke.firstWhere((w) => w.id == id);
  String get wem => szene.text('wem');

  /// Mit wem die kleinen Uhren an der Wand schlagen, und zu wem man am Ende den Faden spannt, wenn es nicht alle sind.
  String get wand => szene.text('wand', wem);
  String get von => szene.text('von');
  bool get geschafft => phase == Stoppphase.geschafft;
  bool get fertig => geschafft && seit > 3.4;
  bool get alleBekannt => bekannt.length == werke.length;

  /// Was die Stoppuhr gerade zeigt.
  double get zeigt => laeuft == null ? steht ?? 0 : math.max(0, t - vorlauf - werk(laeuft!).nach);

  double _seit(Schlagwerk w) => t - vorlauf - w.nach;

  Stoppding? druecke(String id) {
    final w = werk(id);
    notifyListeners();
    switch (phase) {
      case Stoppphase.geschafft:
        return null;
      case Stoppphase.frage:
        glimmt = null;
        if (id == wem) {
          phase = Stoppphase.geschafft;
          return Stoppding.ja;
        }
        fehler++;
        return w.nein.isEmpty && w.nach == werk(wem).nach ? Stoppding.selbst : Stoppding.nein;
      case Stoppphase.messen:
        final s = _seit(w);
        if (s < -frueh || s > spaet) return Stoppding.daneben;
        if (laeuft == null) {
          laeuft = id;
          steht = null;
          _hatGestoppt = false;
          return Stoppding.los;
        }
        if (laeuft == id) return null;
        return _miss(laeuft!, id);
    }
  }

  Stoppding _miss(String a, String b) {
    _hatGestoppt = true;
    steht = (werk(b).nach - werk(a).nach).abs();
    _paare.add((a, b, werk(b).nach - werk(a).nach));
    // Was man von einem weiß, weiß man damit auch vom anderen.
    for (var neu = true; neu;) {
      neu = false;
      for (final (x, y, d) in _paare) {
        if (bekannt[x] case final v? when !bekannt.containsKey(y)) {
          bekannt[y] = v + d;
          neu = true;
        } else if (bekannt[y] case final v? when !bekannt.containsKey(x)) {
          bekannt[x] = v - d;
          neu = true;
        }
      }
    }
    if (!alleBekannt) return Stoppding.gestoppt;
    laeuft = null;
    glimmt = null;
    phase = Stoppphase.frage;
    return Stoppding.alle;
  }

  /// Geht weiter und sagt, was in diesem Augenblick geschlagen hat. [hoere] bekommt, was sonst noch geschieht.
  List<Schlagwerk> schritt(double dt, void Function(Stoppding) hoere) {
    final vorher = t;
    t += dt;
    final schlaegt = [for (final w in werke) if (vorher - vorlauf < w.nach && t - vorlauf >= w.nach) w];
    if (t >= laenge) {
      t -= laenge;
      runde++;
      if (laeuft != null && !_hatGestoppt) hoere(Stoppding.vergessen);
      laeuft = null;
    }
    if (geschafft) {
      final war = fertig;
      seit += dt;
      if (fertig && !war) hoere(Stoppding.fertig);
    }
    notifyListeners();
    return schlaegt;
  }

  Stoppding? tipp() {
    if (geschafft) return null;
    tipps++;
    notifyListeners();
    final war = glimmt;
    if (phase == Stoppphase.frage) {
      if (war == wem) return druecke(wem);
      glimmt = wem;
      return null;
    }
    final offen = werke.firstWhere((w) => !bekannt.containsKey(w.id)).id;
    if (war != offen) {
      glimmt = offen;
      return null;
    }
    glimmt = null;
    return _miss(werke.first.id, offen);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler > 0 ? 1 : 0) - (tipps > 2 ? 1 : 0)));
}
