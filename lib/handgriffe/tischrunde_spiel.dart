import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Blatt mit zwei Zeilen: oben hört der Satz des Nachbarn auf, unten fängt der nächste an.
/// Fehlt eine Zeile, ist der Rand umgeknickt. [zu] heißt: Es liegt mit der Schrift nach unten.
class Rundblatt {
  Rundblatt(this.nr, Map<String, Object?> j) : id = j.text('id'), oben = j.text('oben'), unten = j.text('unten'), gut = j.text('gut'), zu = j.ja('zu');

  final int nr;
  final String id, oben, unten, gut;
  final bool zu;
}

/// Man sucht aus, man liest, es passt, es passt nicht.
enum Rundlage { sucht, passt, falsch }

enum Rundsagt { blatt, anfang, ende, passt, falsch, weiter, schluss, geschafft }

typedef Rundmelder = void Function(Rundsagt was, {Rundblatt? blatt});

/// Halbe Sätze im Kreis: Was auf einem Blatt unten anfängt, hört auf dem nächsten oben auf. Man legt eins daneben und liest
/// hinüber. Die Blätter stehen in der Szene schon in der richtigen Reihenfolge.
class TischrundeSpiel extends ChangeNotifier {
  TischrundeSpiel(this.szene) {
    for (final (i, j) in szene.liste('blaetter').indexed) {
      blaetter.add(Rundblatt(i, j));
    }
    gelegt = math.max(1, szene.ganz('liegt', 1));
    final wie = szene.text('stapel').split(',');
    for (final id in wie) {
      final i = blaetter.indexWhere((b) => b.id == id);
      if (i >= gelegt && !stapel.contains(i)) stapel.add(i);
    }
    // Was niemand genannt hat, kommt in Sprüngen dazu, damit es nicht der Reihe nach daliegt.
    final rest = [for (var i = gelegt; i < blaetter.length; i++) if (!stapel.contains(i)) i];
    for (var k = 0; rest.isNotEmpty; k += 2) {
      stapel.add(rest.removeAt(k % rest.length));
    }
    faecher = [...stapel];
  }

  static const _tempo = 1.2;

  final Map<String, Object?> szene;
  final blaetter = <Rundblatt>[];

  /// Was noch in der Hand ist; [faecher] behält die Plätze.
  final stapel = <int>[];
  late final List<int> faecher;

  /// So viele liegen schon fest, der Reihe nach vom ersten Stuhl an.
  late int gelegt;

  /// Das Blatt, das man probehalber daneben gelegt hat.
  int? probe;

  /// Wie weit gelesen ist: bis 0,5 die Zeile unten links, danach die oben rechts. [soll]: wo der Finger ist.
  double lesen = 0, soll = 0, seit = 0, seitEnde = 0;

  /// Liest von selbst; so viele Sekunden für den ganzen Satz.
  double? vonSelbst;
  Rundlage lage = Rundlage.sucht;
  int irrtum = 0, tipps = 0;
  bool geschlossen = false;
  bool _gesagt = false;

  int get _n => blaetter.length;

  /// Über diese Naht wird nicht gelesen.
  bool stumm(int i) {
    final a = blaetter[i % _n], b = blaetter[(i + 1) % _n];
    return a.zu || b.zu || a.unten.isEmpty || b.oben.isEmpty;
  }

  /// Alle liegen, es fehlt nur noch der Satz vom letzten zum ersten.
  bool get ringschluss => gelegt == _n && !stumm(_n - 1) && !geschlossen;
  bool get geschafft => gelegt == _n && (stumm(_n - 1) || geschlossen);
  bool get fertig => geschafft && seitEnde > 3;

  Rundblatt get links => blaetter[gelegt - 1];
  Rundblatt? get rechts => ringschluss ? blaetter.first : (probe == null ? null : blaetter[probe!]);
  bool get kannLesen => lage == Rundlage.sucht && rechts != null && !geschafft;

  /// So viele Sätze gibt es, und so viele sind ganz.
  int get saetze => [for (var i = _anfang - 1; i < _n; i++) if (!stumm(i)) i].length;
  int get ganz => [for (var i = _anfang - 1; i < gelegt - 1; i++) if (!stumm(i)) i].length + (geschlossen ? 1 : 0);
  late final int _anfang = math.max(1, szene.ganz('liegt', 1));

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  /// Ein Blatt aus der Hand neben das letzte legen. Liegt da schon eins, tauscht man.
  bool lege(int nr, Rundmelder melde) {
    if (lage != Rundlage.sucht || gelegt == _n || probe == nr || !stapel.contains(nr)) return false;
    probe = nr;
    lesen = soll = 0;
    vonSelbst = null;
    melde(Rundsagt.blatt, blatt: blaetter[nr]);
    notifyListeners();
    return true;
  }

  void nimm() {
    if (lage != Rundlage.sucht || probe == null) return;
    probe = null;
    lesen = soll = 0;
    vonSelbst = null;
    notifyListeners();
  }

  /// Der Finger ist auf seinem Weg bei [t]. Springen gilt nicht.
  void zeige(double t) {
    if (!kannLesen || vonSelbst != null || t > lesen + 0.45) return;
    soll = math.max(soll, t.clamp(0.0, 1.0));
  }

  /// Der Finger ist weg. Fast am Ende liest man von selbst zu Ende.
  void lass() {
    if (vonSelbst == null) soll = soll > 0.8 ? 1 : 0;
  }

  void liesVor(double sekunden) {
    if (kannLesen) vonSelbst = sekunden;
  }

  void tipp(double sekunden, Rundmelder melde) {
    if (lage != Rundlage.sucht || geschafft) return;
    tipps++;
    if (!ringschluss && probe != gelegt) lege(gelegt, melde);
    liesVor(sekunden);
  }

  void schritt(double dt, Rundmelder melde) {
    seit += dt;
    if (kannLesen) {
      final vor = lesen, ziel = vonSelbst == null ? soll : 1.0, tempo = vonSelbst == null ? _tempo : 1 / vonSelbst!;
      lesen = ziel >= lesen ? math.min(ziel, lesen + dt * tempo) : math.max(ziel, lesen - dt * 2.4);
      if (vor == 0 && lesen > 0) melde(Rundsagt.anfang, blatt: links);
      if (vor < 0.5 && lesen >= 0.5) melde(Rundsagt.ende, blatt: rechts);
      if (lesen >= 1) _pruefe(melde);
      notifyListeners();
    } else if (lage == Rundlage.passt && seit > 1.1) {
      final zuletzt = gelegt == _n;
      if (zuletzt) {
        geschlossen = true;
      } else {
        stapel.remove(gelegt);
        gelegt++;
      }
      _neu();
      melde(geschafft ? Rundsagt.schluss : Rundsagt.weiter);
    } else if (lage == Rundlage.falsch && seit > 1.7) {
      _neu();
    }
    if (geschafft) {
      seitEnde += dt;
      if (!_gesagt && seitEnde > 3) {
        _gesagt = true;
        melde(Rundsagt.geschafft);
      }
    }
    if (lage != Rundlage.sucht || geschafft) notifyListeners();
  }

  void _neu() {
    probe = null;
    lesen = soll = 0;
    vonSelbst = null;
    lage = Rundlage.sucht;
    seit = 0;
  }

  void _pruefe(Rundmelder melde) {
    final gut = ringschluss || probe == gelegt, b = rechts;
    seit = 0;
    vonSelbst = null;
    lage = gut ? Rundlage.passt : Rundlage.falsch;
    if (!gut) irrtum++;
    melde(gut ? Rundsagt.passt : Rundsagt.falsch, blatt: b);
  }
}
