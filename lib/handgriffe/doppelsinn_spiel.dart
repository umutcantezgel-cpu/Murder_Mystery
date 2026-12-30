import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wie ein Satz schiefgeht: zu deutlich, oder so verdreht, dass ihn niemand versteht.
enum Satzart { gut, klar, wirr }

/// Was der eine wissen muss und der andere nicht merken darf.
class Botschaft {
  Botschaft(Map<String, Object?> j) : id = j.text('id'), text = j.text('text'), gut = j.text('gut');

  final String id, text, gut;
}

/// Ein Zettel mit einem Satz, und woran die beiden dabei denken.
class Doppelsatz {
  Doppelsatz(this.nr, Map<String, Object?> j) : text = j.text('text'), fuer = j.text('fuer'), freund = j.text('freund'), fremd = j.text('fremd'), folge = j.text('folge'), art = Satzart.values.asNameMap()[j.text('art')] ?? Satzart.gut;

  final int nr;
  final String text, fuer, freund, fremd, folge;
  final Satzart art;
  bool gesagt = false;
}

/// Man wartet, dann geht der Satz hinaus, dann denken sich beide etwas, dann zeigt sich, was daraus wird.
enum Funklage { still, sendet, denkt, versteht, daneben }

enum Funksagt { botschaft, sendet, denkt, versteht, daneben, geschafft }

typedef Funkmelder = void Function(Funksagt was, Doppelsatz? satz);

/// Eine Durchsage, die alle hören und nur einer versteht.
class DoppelsinnSpiel extends ChangeNotifier {
  DoppelsinnSpiel(this.szene) {
    for (final j in szene.liste('botschaften')) {
      botschaften.add(Botschaft(j));
    }
    for (final (i, j) in szene.liste('saetze').indexed) {
      saetze.add(Doppelsatz(i, j));
    }
  }

  static const denkzeit = 1.7, freude = 2.0, schreck = 2.2;

  /// So lange klingt der Satz. Wird er vorgelesen, setzt die Szene die wahre Länge.
  double sendezeit = 1.2;

  final Map<String, Object?> szene;
  final botschaften = <Botschaft>[];
  final saetze = <Doppelsatz>[];

  int nummer = 0, irrtum = 0, tipps = 0;
  Funklage lage = Funklage.still;
  double seit = 0, seitEnde = 0;
  int? satz;

  /// Die Hilfe lässt erst den richtigen Zettel leuchten, dann liest sie ihn vor.
  int? glimmt;
  bool _angesagt = false;

  Botschaft get jetzt => botschaften[math.min(nummer, botschaften.length - 1)];
  bool get geschafft => nummer >= botschaften.length;
  bool get fertig => geschafft && seitEnde > 0.9;
  Iterable<Doppelsatz> get uebrig => saetze.where((s) => !s.gesagt);
  bool passt(int i) => saetze[i].fuer.isNotEmpty && saetze[i].fuer == jetzt.id;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f <= 1 ? 3 : (f <= 3 ? 2 : (f <= 7 ? 1 : 0)));
  }

  bool sende(int i, Funkmelder melde) {
    if (geschafft || lage != Funklage.still || saetze[i].gesagt) return false;
    satz = i;
    glimmt = null;
    seit = 0;
    lage = Funklage.sendet;
    melde(Funksagt.sendet, saetze[i]);
    notifyListeners();
    return true;
  }

  void tipp(Funkmelder melde) {
    if (geschafft || lage != Funklage.still) return;
    tipps++;
    final i = saetze.indexWhere((s) => !s.gesagt && s.fuer == jetzt.id);
    if (glimmt == i) {
      sende(i, melde);
    } else {
      glimmt = i;
      notifyListeners();
    }
  }

  void schritt(double dt, Funkmelder melde) {
    if (!_angesagt) {
      _angesagt = true;
      melde(Funksagt.botschaft, null);
    }
    seit += dt;
    if (geschafft) {
      seitEnde += dt;
      return notifyListeners();
    }
    if (lage == Funklage.still) return;
    final s = saetze[satz!];
    switch (lage) {
      case Funklage.sendet when seit >= sendezeit:
        lage = Funklage.denkt;
        seit = 0;
        melde(Funksagt.denkt, s);
      case Funklage.denkt when seit >= denkzeit:
        seit = 0;
        if (passt(s.nr)) {
          lage = Funklage.versteht;
          s.gesagt = true;
          melde(Funksagt.versteht, s);
        } else {
          lage = Funklage.daneben;
          irrtum++;
          melde(Funksagt.daneben, s);
        }
      case Funklage.versteht when seit >= freude:
        lage = Funklage.still;
        satz = null;
        nummer++;
        melde(geschafft ? Funksagt.geschafft : Funksagt.botschaft, null);
      case Funklage.daneben when seit >= schreck:
        lage = Funklage.still;
        satz = null;
      default:
        break;
    }
    notifyListeners();
  }
}
