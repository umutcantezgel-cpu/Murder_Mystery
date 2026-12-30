import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Verdacht: ein Ding auf der linken Schale. Er wiegt, bis etwas ihm das Gewicht nimmt.
class Verdachtslast {
  Verdachtslast(this.nr, Map<String, Object?> j) : id = j.text('id'), was = j.text('was'), name = j.text('name'), text = j.text('text'), leicht = j.text('leicht'), wer = j.text('wer');

  final int nr;

  /// Das Bild, was auf dem Gewicht steht, der ganze Satz, und was jemand ([wer]) sagt, wenn er sich erledigt hat.
  final String id, was, name, text, leicht, wer;
  bool weg = false;
  double seitWeg = 99, seitNein = 99;
}

/// Was dagegen spricht. Ohne [gegen] ist es nur nett.
class Entlastung {
  Entlastung(this.nr, Map<String, Object?> j) : was = j.text('was'), name = j.text('name'), text = j.text('text'), gegen = j.text('gegen'), falsch = j.text('falsch'), wer = j.text('wer');
  final int nr;
  final String was, name, text, gegen, falsch, wer;

  /// Hat man es schon gebraucht, oder schon gewogen und für zu leicht befunden?
  bool weg = false, gewogen = false;
  double seitNein = 99;
  bool get nett => gegen.isEmpty;
}

enum Wiegephase { wiegen, streichen, fertig }

enum Wiegeding {
  /// Der Verdacht wiegt nichts mehr, es war der letzte, es passt nicht zusammen, es wiegt gar nichts.
  leicht,
  alle,
  falsch,
  nichts,

  /// Der Name ist durchgestrichen, und es steht alles da, was übrig bleibt.
  gestrichen,
  geschafft,
}

typedef Wiegemelder = void Function(Wiegeding was, {Verdachtslast? last, Entlastung? mit});

/// Links liegt, was gegen jemanden spricht, rechts hängt dieser Jemand in der Luft. Man nimmt jedem Verdacht sein Gewicht, bis er wieder Boden unter den Füßen hat.
class EntlastenSpiel extends ChangeNotifier {
  EntlastenSpiel(this.szene) {
    for (final (i, j) in szene.liste('lasten').indexed) {
      lasten.add(Verdachtslast(i, j));
    }
    for (final (i, j) in szene.liste('gegen').indexed) {
      gegen.add(Entlastung(i, j));
    }
    winkel = ziel;
  }

  final Map<String, Object?> szene;
  final lasten = <Verdachtslast>[];
  final gegen = <Entlastung>[];
  late final String name = szene.text('name'), figur = szene.text('figur', 'mann');

  /// Was übrig bleibt, wenn der Name weg ist.
  late final List<String> rest = [for (final j in szene.liste('rest')) j.text('text')];

  Wiegephase phase = Wiegephase.wiegen;
  int irrtum = 0, tipps = 0;

  /// Wie schief der Balken steht: eins ist ganz links unten, minus eins ganz rechts unten.
  double winkel = 1, schwung = 0;

  /// Bis wohin der Name durchgestrichen ist, null bis eins, und wie lange er es schon ist.
  double strichVon = 1, strichBis = 0, seitStrich = 0;
  bool _zieht = false;

  int get uebrig => lasten.where((l) => !l.weg).length;
  double get ziel => lasten.isEmpty ? -1 : 2 * uebrig / lasten.length - 1;
  bool get geschafft => phase == Wiegephase.fertig;

  /// So viele Zeilen stehen schon da.
  double get geschrieben => seitStrich * 1.1;
  bool get fertig => geschafft && geschrieben > rest.length + 0.6;
  int get getan => lasten.length - uebrig + (geschafft ? 1 : 0);
  int get insgesamt => lasten.length + 1;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 4 ? 1 : 0)));
  }

  Entlastung? passend(Verdachtslast l) => gegen.where((g) => g.gegen == l.id).firstOrNull;

  Wiegeding? lege(Entlastung g, Verdachtslast l) {
    if (phase != Wiegephase.wiegen || g.weg || l.weg) return null;
    notifyListeners();
    if (g.gegen == l.id) {
      g.weg = true;
      l
        ..weg = true
        ..seitWeg = 0;
      schwung -= 0.8;
      if (uebrig > 0) return Wiegeding.leicht;
      phase = Wiegephase.streichen;
      return Wiegeding.alle;
    }
    if (!g.gewogen || !g.nett) irrtum++;
    g
      ..gewogen = true
      ..seitNein = 0;
    l.seitNein = 0;
    // Es wackelt, aber es wird nicht leichter.
    schwung += g.nett ? 0.5 : 1.6;
    return g.nett ? Wiegeding.nichts : Wiegeding.falsch;
  }

  /// Der Stift fährt über den Namen, null bis eins von links.
  Wiegeding? streiche(double von, double bis) {
    if (phase != Wiegephase.streichen) return null;
    strichVon = math.min(strichVon, math.min(von, bis)).clamp(0.0, 1.0);
    strichBis = math.max(strichBis, math.max(von, bis)).clamp(0.0, 1.0);
    notifyListeners();
    if (strichBis - strichVon < 0.8) return null;
    phase = Wiegephase.fertig;
    return Wiegeding.gestrichen;
  }

  /// Wer nur tippt, bekommt einen geraden Strich.
  void zieheDurch() {
    if (phase != Wiegephase.streichen) return;
    if (strichBis < strichVon) strichVon = strichBis = 0;
    _zieht = true;
  }

  Wiegeding? tipp(Wiegemelder melde) {
    if (phase == Wiegephase.streichen && !_zieht) {
      tipps++;
      zieheDurch();
      return null;
    }
    if (phase != Wiegephase.wiegen) return null;
    for (final l in lasten) {
      final g = l.weg ? null : passend(l);
      if (g == null) continue;
      tipps++;
      final was = lege(g, l);
      if (was != null) melde(was, last: l, mit: g);
      return was;
    }
    return null;
  }

  void schritt(double dt, Wiegemelder melde) {
    // Eine Feder mit Reibung: Der Balken schwingt nach.
    for (var r = dt; r > 0; r -= 0.02) {
      final d = math.min(r, 0.02);
      schwung += ((ziel - winkel) * 26 - schwung * 3.4) * d;
      winkel += schwung * d;
      if (winkel < -1) {
        // Unten steht der Tisch.
        winkel = -1;
        schwung = -schwung * 0.3;
      }
    }
    winkel = math.min(winkel, 1.25);
    for (final l in lasten) {
      if (l.weg) l.seitWeg += dt;
      l.seitNein += dt;
    }
    for (final g in gegen) {
      g.seitNein += dt;
    }
    if (_zieht && phase == Wiegephase.streichen) {
      final was = streiche(strichBis, strichBis + dt * 1.6);
      if (was != null) melde(was);
    }
    if (phase == Wiegephase.fertig) {
      final vorher = fertig;
      if (strichVon > 0 || strichBis < 1) {
        strichVon = math.max(0, strichVon - dt * 2);
        strichBis = math.min(1, strichBis + dt * 2);
      }
      seitStrich += dt;
      if (fertig && !vorher) melde(Wiegeding.geschafft);
    }
  }
}
