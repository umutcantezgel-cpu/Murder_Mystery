import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Woran man ein gestricktes Stück erkennt.
enum Machart { locker, fest, gefallen, gleich, halb }

/// Ein Knäuel.
class Garn {
  Garn(Map<String, Object?> j) : id = j.text('id'), farbe = j.text('farbe', 'E59BB0');

  final String id, farbe;
}

/// Ein Stück vom Schal und die Stunde, in der es entstanden ist.
class Strickstueck {
  Strickstueck(this.nr, Map<String, Object?> j) : name = j.text('name'), stunde = j.text('stunde'), danach = j.text('danach'), garn = j.text('garn'), art = Machart.values.asNameMap()[j.text('art')] ?? Machart.locker;

  final int nr;
  final String name, stunde, danach, garn;
  final Machart art;
  bool da = false;
}

/// Eine Masche: wie fest der Faden war, und ob sie gefallen ist.
class Masche {
  Masche(this.zug, {this.faellt = false});

  final double zug;
  final bool faellt;
}

/// Was man gerade auf den Nadeln hat. Reihe null ist die älteste.
class Strickprobe {
  Strickprobe(this.garn);

  final String garn;
  final maschen = <Masche>[];

  int get voll => maschen.length ~/ StrickenSpiel.breite;
  double get zug => maschen.isEmpty ? 0.5 : maschen.fold(0.0, (s, m) => s + m.zug) / maschen.length;
  bool get gefallen => maschen.any((m) => m.faellt);

  /// Wie fest Reihe [r] im Mittel ist.
  double reihe(int r) {
    final m = maschen.skip(r * StrickenSpiel.breite).take(StrickenSpiel.breite);
    return m.isEmpty ? 0.5 : m.fold(0.0, (s, x) => s + x.zug) / m.length;
  }

  bool get gleichmaessig {
    final r = [for (var i = 0; i < voll; i++) reihe(i)];
    return r.isEmpty || r.reduce(math.max) - r.reduce(math.min) < 0.34;
  }

  /// Als was dieses Stück durchgeht.
  Set<Machart> get arten {
    if (maschen.length < 4) return const {};
    if (gefallen) return const {Machart.gefallen};
    if (voll == 0) return const {Machart.halb};
    return {
      if (voll >= 2) zug < 0.5 ? Machart.locker : Machart.fest,
      if (voll >= StrickenSpiel.reihen && gleichmaessig) Machart.gleich,
    };
  }
}

/// Die Nadeln liegen still, klappern, warten auf die Hand, dann vergleicht man, dann passt es oder wird aufgeribbelt.
enum Stricklage { still, strickt, wartet, passt, daneben, ribbelt }

enum Stricksagt { karte, masche, reihe, faellt, losgelassen, passt, anders, farbe, wellig, kurz, nichts, geschafft }

typedef Strickmelder = void Function(Stricksagt was, Strickstueck? stueck);

/// Zu jeder Stunde strickt man das Stück nach, das dabei entstanden sein muss.
class StrickenSpiel extends ChangeNotifier {
  StrickenSpiel(this.szene) {
    garne = [for (final j in szene.liste('garne')) Garn(j)];
    stuecke = [for (final (i, j) in szene.liste('stuecke').indexed) Strickstueck(i, j)];
    // Die Karten liegen nie in der Reihenfolge des Schals, aber immer gleich.
    final n = stuecke.length;
    stapel = [for (var i = 0; i < n; i++) i]..sort((a, b) => ((a * 3 + 8) % 11).compareTo((b * 3 + 8) % 11));
  }

  static const breite = 10, reihen = 11, geduld = 1.25, freude = 2.2, schreck = 1.7;

  final Map<String, Object?> szene;
  late final List<Garn> garne;
  late final List<Strickstueck> stuecke;

  /// Welche Karte oben liegt, steht vorn.
  late final List<int> stapel;

  Stricklage lage = Stricklage.still;
  Strickprobe? probe;
  double zug = 0.5, seit = 0, seitEnde = 0, _angefangen = 0;
  int irrtum = 0, tipps = 0;

  /// Das Stück im Schal, dem die Probe gerade gleicht.
  int? gleicht;

  /// Die Hilfe zeigt erst das Stück, dann strickt sie es vor.
  int? glimmt;
  bool vonSelbst = false, _angesagt = false;

  Strickstueck get jetzt => stuecke[stapel.first];
  int get geschaffte => stuecke.where((s) => s.da).length;
  bool get geschafft => stapel.isEmpty;
  bool get fertig => geschafft && seitEnde > 0.9;
  bool get frei => !geschafft && !vonSelbst && (lage == Stricklage.still || lage == Stricklage.wartet || lage == Stricklage.strickt);

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f <= 1 ? 3 : (f <= 4 ? 2 : (f <= 9 ? 1 : 0)));
  }

  /// Die oberste Karte unter den Stapel.
  bool blaettere(Strickmelder melde) {
    if (geschafft || stapel.length < 2 || lage != Stricklage.still) return false;
    stapel.add(stapel.removeAt(0));
    glimmt = null;
    melde(Stricksagt.karte, jetzt);
    notifyListeners();
    return true;
  }

  /// Den Faden nehmen: von einem Knäuel ([garn]) oder da, wo man ihn losgelassen hat.
  bool greif(String? garn, Strickmelder melde) {
    if (!frei || lage == Stricklage.strickt) return false;
    if (lage == Stricklage.wartet && (garn == null || garn == probe!.garn)) {
      // Wieder zugegriffen: Dazwischen ist eine Masche gefallen.
      if (probe!.maschen.isNotEmpty && probe!.maschen.length < breite * reihen) {
        probe!.maschen.add(Masche(zug, faellt: true));
        melde(Stricksagt.faellt, null);
      }
    } else if (garn != null) {
      probe = Strickprobe(garn);
      _angefangen = 0;
    } else {
      return false;
    }
    gleicht = null;
    lage = Stricklage.strickt;
    seit = 0;
    notifyListeners();
    return true;
  }

  void los(Strickmelder melde) {
    if (lage != Stricklage.strickt || vonSelbst) return;
    lage = Stricklage.wartet;
    seit = 0;
    melde(Stricksagt.losgelassen, null);
    notifyListeners();
  }

  void tipp(Strickmelder melde) {
    if (geschafft || vonSelbst || lage == Stricklage.passt) return;
    tipps++;
    if (glimmt != jetzt.nr) {
      glimmt = jetzt.nr;
      return notifyListeners();
    }
    vonSelbst = true;
    glimmt = null;
    probe = Strickprobe(jetzt.garn);
    _angefangen = 0;
    lage = Stricklage.strickt;
    zug = switch (jetzt.art) { Machart.locker => 0.12, Machart.fest => 0.92, _ => 0.45 };
    seit = 0;
    notifyListeners();
  }

  void _urteile(Strickmelder melde) {
    final p = probe!, j = jetzt, arten = p.arten;
    vonSelbst = false;
    seit = 0;
    if (p.maschen.length < 4) {
      // Kaum angefangen ist nicht verkehrt.
      lage = Stricklage.ribbelt;
      return melde(Stricksagt.kurz, null);
    }
    if (p.garn == j.garn && arten.contains(j.art)) {
      lage = Stricklage.passt;
      gleicht = j.nr;
      j.da = true;
      glimmt = null;
      return melde(Stricksagt.passt, j);
    }
    lage = Stricklage.daneben;
    final anderes = stuecke.where((s) => s.garn == p.garn && arten.contains(s.art)).firstOrNull;
    if (j.art == Machart.gleich && p.garn == j.garn && p.voll >= reihen && !p.gefallen) {
      melde(Stricksagt.wellig, null);
    } else if (arten.isEmpty || j.art == Machart.gleich && p.garn == j.garn && !p.gefallen && p.voll > 0) {
      melde(Stricksagt.kurz, null);
    } else {
      irrtum++;
      if (arten.contains(j.art)) {
        melde(Stricksagt.farbe, null);
      } else {
        gleicht = anderes?.nr;
        melde(anderes == null ? Stricksagt.nichts : Stricksagt.anders, anderes);
      }
    }
  }

  bool get _vorgestrickt => switch (jetzt.art) {
    Machart.halb => probe!.maschen.length >= 5,
    Machart.gleich => probe!.voll >= reihen,
    _ => probe!.maschen.length >= 27,
  };

  void schritt(double dt, Strickmelder melde) {
    if (!_angesagt) {
      _angesagt = true;
      melde(Stricksagt.karte, jetzt);
    }
    seit += dt;
    if (geschafft) {
      seitEnde += dt;
      return notifyListeners();
    }
    switch (lage) {
      case Stricklage.strickt:
        final p = probe!;
        _angefangen += dt * (vonSelbst ? 45 : 6 + 1.6 * p.voll);
        while (_angefangen >= 1 && lage == Stricklage.strickt) {
          _angefangen--;
          final faellt = vonSelbst && jetzt.art == Machart.gefallen && p.maschen.length == 14;
          p.maschen.add(Masche(zug, faellt: faellt));
          melde(faellt ? Stricksagt.faellt : (p.maschen.length % breite == 0 ? Stricksagt.reihe : Stricksagt.masche), null);
          if (p.voll >= reihen || vonSelbst && _vorgestrickt) _urteile(melde);
        }
      case Stricklage.wartet when seit > geduld:
        _urteile(melde);
      case Stricklage.passt when seit > freude:
        stapel.removeAt(0);
        probe = null;
        gleicht = null;
        lage = Stricklage.still;
        melde(geschafft ? Stricksagt.geschafft : Stricksagt.karte, geschafft ? null : jetzt);
      case Stricklage.daneben when seit > schreck:
        lage = Stricklage.ribbelt;
        gleicht = null;
        seit = 0;
      case Stricklage.ribbelt:
        _angefangen += dt * (30 + probe!.maschen.length * 2);
        while (_angefangen >= 1 && probe!.maschen.isNotEmpty) {
          _angefangen--;
          probe!.maschen.removeLast();
        }
        if (probe!.maschen.isEmpty) {
          probe = null;
          _angefangen = 0;
          lage = Stricklage.still;
        }
      default:
        break;
    }
    notifyListeners();
  }
}
