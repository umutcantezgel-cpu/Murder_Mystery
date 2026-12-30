import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Eine Wohnungstür: was man dahinter hört, was man durch den Briefschlitz sieht, und was geschieht, wenn man etwas bringt.
class Wohnungstuer {
  Wohnungstuer(this.nr, Map<String, Object?> j)
    : id = j.text('id', 't$nr'),
      name = j.text('name'),
      farbe = j.text('farbe', '6b4a34'),
      kopf = j.text('kopf', 'glatze'),
      klang = j.text('klang').split(',').where((k) => k.isNotEmpty).toList(),
      hoert = j.text('hoert'),
      drin = j.text('drin'),
      sieht = j.text('sieht'),
      deko = j.text('deko'),
      gut = j.text('gut'),
      falsch = j.text('falsch');

  final int nr;
  final String id, name, farbe, kopf, hoert, drin, sieht, deko, gut, falsch;

  /// Geräusche im Takt: ein Name, eine Zahl für einen Klavierton, `_` für eine Pause.
  final List<String> klang;

  /// Wie lange schon gelauscht wurde, und wie weit die Klappe offen ist (1 ist genug).
  double ohr = 0, klappe = 0;
  bool gehoert = false, gesehen = false;
}

/// Was jemand vermisst: ein Fundstück oder ein halbes Blatt.
class Treppending {
  Treppending(this.nr, Map<String, Object?> j) : id = j.text('id', 'd$nr'), wem = j.text('wem'), bild = j.text('bild'), papier = j.text('papier'), tinte = j.text('tinte', '2b2622'), zeile = j.text('zeile'), text = j.text('text');

  final int nr;
  final String id, wem, bild, papier, tinte, zeile, text;

  /// An dieser Tür hängt es.
  int? haengt;
}

/// Die Tür geht auf, dann nimmt eine Hand das Ding oder wirft es wieder hinaus.
enum Treppenlage { frei, oeffnet, nimmt, zurueck }

enum Treppensagt { hoert, sieht, klopft, nimmt, falsch, geschafft }

typedef Treppenmelder = void Function(Treppensagt was, {required Wohnungstuer tuer});

/// Ein Treppenhaus voller Türen. Man lauscht, schaut durch den Briefschlitz und bringt jedem, was ihm gehört.
class TreppenhausSpiel extends ChangeNotifier {
  TreppenhausSpiel(this.szene) {
    for (final (i, j) in szene.liste('tueren').indexed) {
      tueren.add(Wohnungstuer(i, j));
    }
    for (final (i, j) in szene.liste('dinge').indexed) {
      dinge.add(Treppending(i, j));
    }
  }

  static const hoerZeit = 1.3, auf = 0.85, nimmZeit = 1.5, wurf = 1.1;

  final Map<String, Object?> szene;
  final tueren = <Wohnungstuer>[];
  final dinge = <Treppending>[];

  Treppenlage lage = Treppenlage.frei;
  double seit = 0, seitEnde = 0;
  int irrtum = 0, tipps = 0;

  /// An dieser Tür liegt gerade das Ohr, bei dieser ist die Klappe hochgedrückt. Angetippt geht es ein Weilchen von selbst.
  int? lauscht, guckt;
  double _allein = double.infinity;

  /// Wer gerade etwas bekommt, und was.
  int? tuer, ding;

  bool get geschafft => dinge.every((d) => d.haengt != null);
  bool get fertig => geschafft && lage == Treppenlage.frei && seitEnde > 1.6;
  int get verteilt => dinge.where((d) => d.haengt != null).length;

  Wohnungstuer zuHause(Treppending d) => tueren.firstWhere((t) => t.id == d.wem, orElse: () => tueren.first);

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 4 ? 1 : 0)));
  }

  /// Das Ohr an die Tür. Mit [allein] bleibt es so viele Sekunden dort.
  void horche(int t, {double? allein}) {
    if (lage != Treppenlage.frei) return;
    lauscht = t;
    guckt = null;
    _allein = allein ?? double.infinity;
    notifyListeners();
  }

  void schaue(int t, {double? allein}) {
    if (lage != Treppenlage.frei) return;
    guckt = t;
    lauscht = null;
    _allein = allein ?? double.infinity;
    notifyListeners();
  }

  void lass() {
    if (lauscht == null && guckt == null) return;
    lauscht = guckt = null;
    notifyListeners();
  }

  bool bring(int d, int t, Treppenmelder melde) {
    if (lage != Treppenlage.frei || dinge[d].haengt != null) return false;
    lass();
    ding = d;
    tuer = t;
    lage = Treppenlage.oeffnet;
    seit = 0;
    melde(Treppensagt.klopft, tuer: tueren[t]);
    notifyListeners();
    return true;
  }

  /// Die Hilfe bringt das nächste Ding selbst hin.
  void tipp(Treppenmelder melde) {
    if (geschafft || lage != Treppenlage.frei) return;
    tipps++;
    final d = dinge.firstWhere((d) => d.haengt == null);
    bring(d.nr, zuHause(d).nr, melde);
  }

  void schritt(double dt, Treppenmelder melde) {
    seit += dt;
    if (lauscht != null || guckt != null) {
      _allein -= dt;
      if (_allein <= 0) lauscht = guckt = null;
    }
    for (final t in tueren) {
      if (lauscht == t.nr) {
        t.ohr = math.min(1, t.ohr + dt / hoerZeit);
        if (t.ohr >= 1 && !t.gehoert) {
          t.gehoert = true;
          melde(Treppensagt.hoert, tuer: t);
        }
      } else {
        t.ohr = 0;
        t.gehoert = false;
      }
      t.klappe = guckt == t.nr ? math.min(1, t.klappe + dt * 3.4) : math.max(0, t.klappe - dt * 4);
      if (guckt == t.nr && t.klappe >= 1 && !t.gesehen) {
        t.gesehen = true;
        melde(Treppensagt.sieht, tuer: t);
      }
      if (guckt != t.nr) t.gesehen = false;
    }
    switch (lage) {
      case Treppenlage.frei:
        if (geschafft) seitEnde += dt;
      case Treppenlage.oeffnet:
        if (seit < auf) break;
        seit = 0;
        final d = dinge[ding!], t = tueren[tuer!];
        if (d.wem == t.id) {
          d.haengt = t.nr;
          lage = Treppenlage.nimmt;
          melde(Treppensagt.nimmt, tuer: t);
        } else {
          irrtum++;
          lage = Treppenlage.zurueck;
          melde(Treppensagt.falsch, tuer: t);
        }
      case Treppenlage.nimmt || Treppenlage.zurueck:
        if (seit < (lage == Treppenlage.nimmt ? nimmZeit : wurf)) break;
        final t = tueren[tuer!];
        lage = Treppenlage.frei;
        ding = tuer = null;
        if (geschafft) melde(Treppensagt.geschafft, tuer: t);
    }
    notifyListeners();
  }
}
