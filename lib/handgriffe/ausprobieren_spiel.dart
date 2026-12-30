import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wie man das richtige Ding benutzt, wenn es am richtigen Ort ist.
enum Probiergeste { ziehen, tippen, halten, reiben }

/// Lauter kleine Notlagen, und das alte Ding, das genau dafür erfunden wurde.
enum Notlage {
  tee('tasse', Probiergeste.ziehen),
  kerze('dochtschere', Probiergeste.tippen),
  socke('pilz', Probiergeste.ziehen),
  handschuh('weiter', Probiergeste.halten),
  stiefel('knecht', Probiergeste.ziehen),
  ohr('rohr', Probiergeste.halten),
  ruecken('kratzer', Probiergeste.reiben),
  nuss('knacker', Probiergeste.halten);

  const Notlage(this.ding, this.geste);

  final String ding;
  final Probiergeste geste;
}

/// Eine Notlage, wie sie im Rätsel vorkommt.
class Probefall {
  Probefall(Map<String, Object?> j) : art = Notlage.values.firstWhere((n) => n.name == j.text('id'), orElse: () => Notlage.tee), text = j.text('text'), gut = j.text('gut'), falsch = {for (final e in ((j['falsch'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'};

  final Notlage art;
  final String text, gut;

  /// Was geschieht, wenn man das hier mit etwas anderem versucht, je Ding.
  final Map<String, String> falsch;
}

/// Ein Ding ohne Namen. Den bekommt es erst, wenn man weiß, wofür es gut ist.
class Probeding {
  Probeding(this.nr, Map<String, Object?> j) : id = j.text('id'), name = j.text('name'), text = j.text('text'), falsch = j.text('falsch');

  final int nr;
  final String id, name, text, falsch;
  bool benannt = false;
}

/// Man sucht aus, dann benutzt man es; danach gelingt es, oder es wird Unfug daraus.
enum Probelage { sucht, benutzt, gelingt, unfug }

enum Probesagt { fall, liegt, falsch, gelingt, geschafft }

typedef Probemelder = void Function(Probesagt was, {Probeding? ding});

/// Alte Sachen, von denen niemand mehr weiß, was sie sind. Man probiert sie aus, bis eine passt, und dann benutzt man sie richtig.
class AusprobierenSpiel extends ChangeNotifier {
  AusprobierenSpiel(this.szene) {
    for (final j in szene.liste('faelle')) {
      faelle.add(Probefall(j));
    }
    for (final (i, j) in szene.liste('dinge').indexed) {
      dinge.add(Probeding(i, j));
    }
  }

  static const freude = 2.1, schaden = 2.0;

  final Map<String, Object?> szene;
  final faelle = <Probefall>[];
  final dinge = <Probeding>[];

  int fall = 0, irrtum = 0, tipps = 0;
  double seit = 0, seitEnde = 0;
  Probelage lage = Probelage.sucht;

  /// Das Ding, das gerade ausprobiert wird, und wie weit die Bewegung schon ist (1 ist fertig).
  int? ding;
  double tat = 0;

  /// Von selbst weiter: nach einem Tipp, oder wenn ein Schnipp genügt.
  bool _allein = false, _haelt = false, _angesagt = false;

  Probefall get jetzt => faelle[math.min(fall, faelle.length - 1)];
  bool get geschafft => fall >= faelle.length;
  bool get fertig => geschafft && seitEnde > 0.9;
  bool passt(int d) => dinge[d].id == jetzt.art.ding;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f <= 1 ? 3 : (f <= 4 ? 2 : (f <= 8 ? 1 : 0)));
  }

  String unfug(int d) => jetzt.falsch[dinge[d].id] ?? dinge[d].falsch;

  bool nimm(int d, Probemelder melde) {
    if (geschafft || lage != Probelage.sucht || dinge[d].benannt) return false;
    ding = d;
    seit = tat = 0;
    _allein = _haelt = false;
    if (passt(d)) {
      lage = Probelage.benutzt;
      melde(Probesagt.liegt, ding: dinge[d]);
    } else {
      lage = Probelage.unfug;
      irrtum++;
      melde(Probesagt.falsch, ding: dinge[d]);
    }
    notifyListeners();
    return true;
  }

  /// Beim Ziehen: so weit ist der Finger. Beim Reiben: so viel kommt dazu.
  void zieh(double weit) {
    if (lage != Probelage.benutzt || _allein) return;
    tat = jetzt.art.geste == Probiergeste.reiben ? math.min(1, tat + weit) : weit.clamp(0.0, 1.0);
    _haelt = true;
    notifyListeners();
  }

  void halte(bool an) {
    if (lage != Probelage.benutzt) return;
    _haelt = an;
    if (an && jetzt.art.geste == Probiergeste.tippen) _allein = true;
    notifyListeners();
  }

  /// Die Hilfe legt das Richtige hin und benutzt es auch.
  void tipp(Probemelder melde) {
    if (geschafft || lage == Probelage.gelingt || lage == Probelage.unfug) return;
    tipps++;
    if (lage == Probelage.sucht) nimm(dinge.indexWhere((d) => d.id == jetzt.art.ding), melde);
    _allein = true;
  }

  void schritt(double dt, Probemelder melde) {
    if (!_angesagt) {
      _angesagt = true;
      melde(Probesagt.fall);
    }
    seit += dt;
    if (geschafft) {
      seitEnde += dt;
      return notifyListeners();
    }
    switch (lage) {
      case Probelage.sucht:
        break;
      case Probelage.benutzt:
        final g = jetzt.art.geste;
        if (_allein) {
          tat = math.min(1, tat + dt / (g == Probiergeste.tippen ? 0.45 : 1.1));
        } else if (g == Probiergeste.halten) {
          tat = _haelt ? math.min(1, tat + dt / 1.1) : math.max(0, tat - dt * 1.6);
        } else if (!_haelt && g != Probiergeste.reiben) {
          tat = math.max(0, tat - dt * 2.4);
        }
        if (tat < 1) break;
        tat = 1;
        seit = 0;
        lage = Probelage.gelingt;
        dinge[ding!].benannt = true;
        melde(Probesagt.gelingt, ding: dinge[ding!]);
      case Probelage.gelingt:
        if (seit < freude) break;
        seit = tat = 0;
        ding = null;
        lage = Probelage.sucht;
        fall++;
        melde(geschafft ? Probesagt.geschafft : Probesagt.fall);
      case Probelage.unfug:
        if (seit < schaden) break;
        seit = 0;
        ding = null;
        lage = Probelage.sucht;
    }
    notifyListeners();
  }
}
