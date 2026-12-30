import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was einem Briefträger an einer Tür passieren kann, dazu das Bild auf dem Stempel, der das ohne Worte sagt.
enum Vorfall {
  /// Leere Zimmer, Wagenspuren im Schnee. Nebenan zeigt jemand die Straße hinunter.
  umzug('haus', 0xFF2F5FA8, 4.4),

  /// Der Brief kommt immer wieder aus dem Schlitz heraus.
  zurueck('hand', 0xFFC4572F, 5.2),

  /// Eine schwarze Schleife und eine Kerze im Fenster.
  trauer('kreuz', 0xFF2B2A2E, 4.4),

  /// Es fehlt die Marke, und die Taschen sind leer.
  porto('muenze', 0xFF3E7B4C, 5.0),

  /// Jemand mit vier Beinen bekommt den Brief zuerst.
  hund('pfote', 0xFF8A5A2E, 4.6),

  /// Zeitungen vor der Tür, die Läden zu.
  reise('sonne', 0xFFD08A1E, 4.0),

  /// Der Schnee hat die Anschrift aufgegessen.
  verwischt('frage', 0xFF7A4A9A, 4.8),

  /// Hier schläft noch jemand, und wie.
  schlaf('mond', 0xFF36607A, 5.0);

  const Vorfall(this.zeichen, this.farbe, this.dauer);

  final String zeichen;
  final int farbe;

  /// So viele Sekunden dauert es, bis alles geschehen ist.
  final double dauer;
}

class Poststempel {
  Poststempel(this.nr, Map<String, Object?> j) : was = Vorfall.values.asNameMap()[j.text('was')] ?? Vorfall.umzug, wort = j.text('wort'), falsch = j.text('falsch');

  final int nr;
  final Vorfall was;

  /// Was er heißt (steht erst da, wenn man es weiß), und was man hört, wenn er nicht passt.
  final String wort, falsch;
  bool bekannt = false;
}

class Posttuer {
  Posttuer(this.nr, Map<String, Object?> j) : was = Vorfall.values.asNameMap()[j.text('was')] ?? Vorfall.umzug, name = j.text('name'), klingelt = j.text('klingelt'), danach = j.text('danach');

  final int nr;
  final Vorfall was;

  /// Wer auf dem Umschlag steht, was beim Klingeln und was nach dem richtigen Stempel zu hören ist.
  final String name, klingelt, danach;
  bool geklingelt = false, fertig = false;
}

/// Vor den Türen, dann (wenn es ihn gibt) der fremde Brief, zu dem man die Tür sucht.
enum Zustelllage { tuer, frage, fertig }

enum Zustellsagt { klingelt, erst, richtig, falsch, weiter, frage, nein, geschafft }

typedef Zustellmelder = void Function(Zustellsagt was);

/// Von Tür zu Tür mit der Posttasche: klingeln, hinsehen, und dann den Stempel auf den Brief, der ohne Worte sagt, was los war.
class ZustellSpiel extends ChangeNotifier {
  ZustellSpiel(this.szene) {
    tueren = [for (final (i, j) in szene.liste('tueren').indexed) Posttuer(i, j)];
    stempel = [for (final (i, j) in szene.liste('stempel').indexed) Poststempel(i, j)];
    if (szene['frage'] case final Map<dynamic, dynamic> m) frage = m.cast<String, Object?>();
  }

  final Map<String, Object?> szene;
  late final List<Posttuer> tueren;
  late final List<Poststempel> stempel;

  /// `was`, `text`, `nein`, `zahl`: ein Brief mit fremdem Stempel. Vor welcher Tür hat der gelegen?
  Map<String, Object?>? frage;

  Zustelllage lage = Zustelllage.tuer;
  int nr = 0, irrtum = 0, tipps = 0;

  /// Sekunden seit dem Klingeln, vorher unter null.
  double klingel = -1;

  /// Was gerade auf dem Brief steht und seit wann.
  int? drauf;
  double seitDruck = 0;

  /// So lange bleibt man nach dem richtigen Stempel noch stehen (die Szene wartet, bis der Satz zu Ende ist).
  double bleibt = 2.4;

  /// Unterwegs zur nächsten Tür, von null bis eins.
  double gang = 0, seitEnde = 0;

  /// Die Hilfe zeigt auf einen Stempel oder am Ende auf eine Tür.
  int? glimmt;

  Posttuer get tuer => tueren[nr];
  int get fertige => tueren.where((t) => t.fertig).length;
  bool get unterwegs => gang > 0;
  bool get fertig => lage == Zustelllage.fertig;
  int get passend => stempel.indexWhere((s) => s.was == tuer.was);
  Vorfall get gefragt => Vorfall.values.asNameMap()[frage!.text('was')] ?? Vorfall.umzug;

  Vorfall? get gefragtOderNichts => frage == null ? null : gefragt;

  /// Der Brief ist fertig gestempelt, gleich geht es weiter.
  bool get gestempelt => drauf != null && tuer.fertig;
  bool get spielt => lage == Zustelllage.tuer && klingel >= 0 && klingel < tuer.was.dauer;

  void klingle(Zustellmelder melde) {
    if (lage != Zustelllage.tuer || unterwegs || gestempelt || (klingel >= 0 && klingel < tuer.was.dauer * 0.8)) return;
    klingel = 0;
    tuer.geklingelt = true;
    melde(Zustellsagt.klingelt);
    notifyListeners();
  }

  /// Drückt den Stempel [i] auf den Brief.
  bool stemple(int i, Zustellmelder melde) {
    if (lage != Zustelllage.tuer || unterwegs || drauf != null) return false;
    if (!tuer.geklingelt) {
      melde(Zustellsagt.erst);
      return false;
    }
    drauf = i;
    seitDruck = 0;
    glimmt = null;
    final passt = stempel[i].was == tuer.was;
    if (passt) {
      tuer.fertig = stempel[i].bekannt = true;
      bleibt = 2.4;
    } else {
      irrtum++;
    }
    melde(passt ? Zustellsagt.richtig : Zustellsagt.falsch);
    notifyListeners();
    return passt;
  }

  /// Vor welcher Tür lag der fremde Brief?
  bool waehle(int i, Zustellmelder melde) {
    if (lage != Zustelllage.frage) return false;
    final passt = tueren[i].was == gefragt;
    if (passt) {
      lage = Zustelllage.fertig;
      seitEnde = 0;
      glimmt = i;
    } else {
      irrtum++;
      glimmt = null;
    }
    melde(passt ? Zustellsagt.geschafft : Zustellsagt.nein);
    notifyListeners();
    return passt;
  }

  void tipp(Zustellmelder melde) {
    tipps++;
    if (lage == Zustelllage.frage) {
      final i = tueren.indexWhere((t) => t.was == gefragt);
      glimmt == null ? glimmt = i : waehle(i, melde);
    } else if (lage == Zustelllage.tuer && !unterwegs && drauf == null) {
      if (!tuer.geklingelt) {
        klingle(melde);
      } else if (glimmt == null) {
        glimmt = passend;
      } else {
        stemple(glimmt!, melde);
      }
    }
    notifyListeners();
  }

  /// Wer nicht warten mag, geht gleich weiter.
  void eile() {
    if (gestempelt && seitDruck > 0.6) seitDruck = math.max(seitDruck, bleibt);
  }

  void schritt(double dt, Zustellmelder melde) {
    if (klingel >= 0) klingel += dt;
    if (fertig) seitEnde += dt;
    if (drauf != null) {
      seitDruck += dt;
      if (!tuer.fertig && seitDruck > 1.5) drauf = null;
      if (gestempelt && seitDruck >= bleibt) _geht(melde);
    }
    if (gang > 0) {
      gang += dt / 1.1;
      if (gang >= 1) {
        gang = 0;
        nr++;
      }
    }
    notifyListeners();
  }

  void _geht(Zustellmelder melde) {
    drauf = null;
    if (nr + 1 < tueren.length) {
      klingel = -1;
      gang = 0.001;
      melde(Zustellsagt.weiter);
    } else if (frage != null) {
      lage = Zustelllage.frage;
      klingel = -1;
      melde(Zustellsagt.frage);
    } else {
      lage = Zustelllage.fertig;
      melde(Zustellsagt.geschafft);
    }
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: fertig, guete: (3 - irrtum ~/ 2 - tipps ~/ 3).clamp(1, 3));
}
