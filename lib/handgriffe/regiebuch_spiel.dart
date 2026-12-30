import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was man aus dem Kasten heraus tun kann: Luft holen lassen, warten, flüstern, den Vorhang ziehen, Schnee schütteln.
enum Regietat { luft, warten, fluestern, vorhang, schnee }

/// Ein Zeichen am Rand: wie es aussieht, was man darüber weiß, und was es bedeutet.
class Buchzeichen {
  Buchzeichen(this.nr, Map<String, Object?> j) : id = j.text('id'), form = j.text('form', j.text('id')), text = j.text('text'), gut = j.text('gut'), tat = Regietat.values.firstWhere((t) => t.name == j.text('tat'), orElse: () => Regietat.warten);

  final int nr;
  final String id, form, text, gut;
  final Regietat tat;
  bool gelernt = false;

  /// Schon gewusst und wieder vergessen: Ab jetzt steht das Zeichen an seinem Ding.
  bool erinnert = false;
}

/// Eine Zeile aus dem Buch: wer sie spielt, wovor, und welches Zeichen dahinter steht.
class Regiezeile {
  Regiezeile(Map<String, Object?> j, List<Buchzeichen> zeichen, double tempo) : dauer = (0.7 + j.text('text').length * tempo).clamp(1.2, 7.0), text = j.text('text'), rolle = j.text('rolle', 'dame'), bild = j.text('bild', 'saal'), wort = j.text('wort'), zeichen = math.max(0, zeichen.indexWhere((z) => z.id == j.text('zeichen')));

  final String text, rolle, bild;

  /// Was man flüstert; oben spricht man es dann nach.
  final String wort;
  final int zeichen;

  /// So lange dauert es, bis sie gesprochen ist.
  final double dauer;

  /// Das letzte Wort, ohne Punkt und Anführungszeichen.
  String get letztes => RegExp(r'\p{L}+', unicode: true).allMatches(text).lastOrNull?.group(0) ?? '';
}

/// Es wird gesprochen, dann schaut oben jemand herunter; danach gelingt es oder nicht.
enum Regielage { spricht, zeichen, gelingt, misslingt, aus }

enum Regiesagt { zeile, zeichen, uhr, stoert, gelernt, richtig, falsch, weiter, geschafft }

typedef Regiemelder = void Function(Regiesagt was, {Regietat? tat});

/// Im Souffleurbuch stehen kleine Zeichen, und niemand hat aufgeschrieben, was sie heißen. Man probiert es aus: Oben wird
/// gespielt, bis zum Zeichen, dann muss man im Kasten das Richtige tun.
class RegiebuchSpiel extends ChangeNotifier {
  RegiebuchSpiel(this.szene) {
    for (final (i, j) in szene.liste('zeichen').indexed) {
      zeichen.add(Buchzeichen(i, j));
    }
    for (final j in szene.liste('zeilen')) {
      zeilen.add(Regiezeile(j, zeichen, szene.zahl('tempo', 0.036)));
    }
  }

  /// So lange rieselt der Sand.
  static const sand = 2.6;

  final Map<String, Object?> szene;
  final zeichen = <Buchzeichen>[];
  final zeilen = <Regiezeile>[];

  int zeile = 0, irrtum = 0, tipps = 0;
  double seit = 0, zeitUhr = -1;
  Regielage lage = Regielage.spricht;

  /// Was zuletzt getan wurde und noch zu sehen ist.
  Regietat? tat;
  bool _angesagt = false;

  Regiezeile get jetzt => zeilen[math.min(zeile, zeilen.length - 1)];
  Buchzeichen get dran => zeichen[jetzt.zeichen];
  bool get wartet => lage == Regielage.zeichen;
  bool get uhrLaeuft => zeitUhr >= 0;
  bool get geschafft => lage == Regielage.aus;
  bool get fertig => geschafft && seit > 2.4;

  /// Wer will, sieht am Rand, was er schon weiß.
  bool get merken => szene.ja('merken');

  /// Wie weit die Zeile gesprochen ist.
  double get gesprochen => lage == Regielage.spricht ? (seit / jetzt.dauer).clamp(0.0, 1.0) : 1;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  /// Wer es eilig hat, überspringt den Rest der Zeile.
  void eile() {
    if (lage == Regielage.spricht && seit > 0.3) seit = math.max(seit, jetzt.dauer);
  }

  /// Die Sanduhr umdrehen. Von da an: Hände weg.
  void drehUhr(Regiemelder melde) {
    if (!wartet || uhrLaeuft) return;
    zeitUhr = 0;
    melde(Regiesagt.uhr);
    notifyListeners();
  }

  /// Etwas anderes angefasst, während der Sand rieselt.
  bool stoere(Regiemelder melde) {
    if (!uhrLaeuft) return false;
    zeitUhr = -1;
    melde(Regiesagt.stoert);
    notifyListeners();
    return true;
  }

  void tu(Regietat t, Regiemelder melde) {
    if (!wartet) return;
    zeitUhr = -1;
    tat = t;
    seit = 0;
    final z = dran;
    if (z.tat == t) {
      final neu = !z.gelernt;
      z.gelernt = true;
      lage = Regielage.gelingt;
      melde(neu ? Regiesagt.gelernt : Regiesagt.richtig, tat: t);
    } else {
      irrtum++;
      if (z.gelernt) z.erinnert = true;
      lage = Regielage.misslingt;
      melde(Regiesagt.falsch, tat: t);
    }
    notifyListeners();
  }

  /// Die Hilfe tut das Richtige selbst.
  void tipp(Regiemelder melde) {
    if (geschafft || lage == Regielage.gelingt || lage == Regielage.misslingt) return;
    tipps++;
    if (lage == Regielage.spricht) _zeichen(melde);
    tu(dran.tat, melde);
  }

  void _zeichen(Regiemelder melde) {
    lage = Regielage.zeichen;
    seit = 0;
    melde(Regiesagt.zeichen);
  }

  /// So lange ist zu sehen, was man angerichtet hat.
  static double nachspiel(Regietat t, bool gut) => switch (t) {
    Regietat.luft => 1.5,
    Regietat.warten => gut ? 1.0 : 2.0,
    Regietat.fluestern => 1.7,
    Regietat.vorhang => gut ? 1.6 : 2.2,
    Regietat.schnee => 2.4,
  };

  void schritt(double dt, Regiemelder melde) {
    if (!_angesagt) {
      _angesagt = true;
      melde(Regiesagt.zeile);
    }
    seit += dt;
    switch (lage) {
      case Regielage.spricht:
        if (seit >= jetzt.dauer) _zeichen(melde);
      case Regielage.zeichen:
        if (uhrLaeuft) {
          zeitUhr += dt;
          if (zeitUhr >= sand) tu(Regietat.warten, melde);
        }
      case Regielage.gelingt:
        if (seit < nachspiel(tat!, true)) break;
        seit = 0;
        if (zeile + 1 < zeilen.length) {
          zeile++;
          lage = Regielage.spricht;
          melde(Regiesagt.weiter);
          melde(Regiesagt.zeile);
        } else {
          lage = Regielage.aus;
          melde(Regiesagt.geschafft);
        }
      case Regielage.misslingt:
        if (seit < nachspiel(tat!, false)) break;
        lage = Regielage.zeichen;
        tat = null;
        seit = 0;
      case Regielage.aus:
        break;
    }
    notifyListeners();
  }
}
