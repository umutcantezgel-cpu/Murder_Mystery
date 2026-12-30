import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'chorlieder.dart';
import 'handgriff.dart';

/// Eine Frage, auf die nur gesungen geantwortet wird. [gut] ist zu lesen, wenn das Lied passt.
class Chorfrage {
  Chorfrage(Map<String, Object?> j) : lied = j.text('lied'), text = j.text('text'), gut = j.text('gut');
  final String lied, text, gut;
  bool fertig = false;
}

class Chorblatt {
  Chorblatt(this.lied, this.titel);
  final String lied, titel;

  /// Ob schon einmal so weit gesummt wurde, dass man es erkannt hat.
  bool gehoert = false, fertig = false;
}

enum Chorlage { waehlen, dirigieren, nickt, schuettelt, fertig }

enum Chorsagt { frage, blatt, schlag, schnell, licht, ertappt, weiter, richtig, falsch, geschafft }

typedef Chormelder = void Function(Chorsagt was);

/// Fünf Herren haben versprochen, kein Wort zu sagen. Man legt ihnen ein Lied hin und dirigiert, Schlag für Schlag.
class DirigierSpiel extends ChangeNotifier {
  DirigierSpiel(this.szene) {
    fragen = [for (final j in szene.liste('fragen')) Chorfrage(j)];
    blaetter = [for (final j in szene.liste('lieder')) Chorblatt(j.text('lied'), j.text('titel'))];
  }

  final Map<String, Object?> szene;
  late final List<Chorfrage> fragen;
  late final List<Chorblatt> blaetter;

  /// Die Titel fehlen, bis man das Lied gehört hat.
  bool get stumm => szene['stumm'] == true;

  /// Ab dieser Frage kommt jemand mit einer Laterne vorbei. Dann muss der Taktstock stillstehen.
  int get lichtAb => szene.ganz('licht', 1);

  Chorlage lage = Chorlage.waehlen;
  int nr = 0, fehler = 0, tipps = 0, erwischt = 0;

  /// Welches Blatt auf dem Pult liegt, und wie viele Schläge schon dirigiert sind.
  int? blatt;
  int schlag = 0;

  /// Sekunden seit dem letzten Schlag und wie schnell zuletzt dirigiert wurde.
  double seitSchlag = 0, tempo = 0.55;

  /// Sekunden in der jetzigen Lage, und wie lange sie bleibt.
  double seit = 0, bleibt = 2, seitEnde = 0;

  /// Wo die Laterne ist: unter null keine, dann erst der Schein, dann sie selbst.
  double licht = -1;
  bool _lichtWar = false, _ertappt = false, _schnell = false;
  bool vonSelbst = false;
  int? glimmt;

  static const warnt = 1.1, vorbei = 3.6, zuSchnell = 0.17;

  Chorfrage get frage => fragen[math.min(nr, fragen.length - 1)];
  int get erledigt => fragen.where((f) => f.fertig).length;
  bool get fertig => lage == Chorlage.fertig;
  bool get leuchtet => licht >= warnt && licht < vorbei;
  bool get ertappt => _ertappt && licht >= 0;
  Chorlied? get lied => blatt == null ? null : chorlieder[blaetter[blatt!].lied];
  bool get passt => blatt != null && blaetter[blatt!].lied == frage.lied;

  /// Ein falsches Lied brechen sie höflich ab, sobald man das Bild dazu gesehen hat.
  int get ziel => lied == null ? 0 : (passt ? lied!.schlaege : math.min(7, lied!.schlaege));

  /// Wie deutlich das Bild im Nebel zu sehen ist.
  double get bild => lied == null ? 0 : (schlag / 6).clamp(0.0, 1.0);

  int get richtiges => blaetter.indexWhere((b) => b.lied == frage.lied);

  /// Der wievielte Schlag im Takt als nächster kommt (null geht nach unten).
  int taktteil(int n) => lied == null ? 0 : (n - lied!.auftakt) % lied!.takt;

  int get _lichtBei => 4 + (nr * 3) % 4;

  bool waehle(int i, Chormelder melde) {
    if ((lage != Chorlage.waehlen && lage != Chorlage.dirigieren) || i < 0 || i >= blaetter.length || blaetter[i].fertig || i == blatt || licht >= 0) return false;
    blatt = i;
    schlag = 0;
    seitSchlag = 9;
    tempo = 0.55;
    _lichtWar = _schnell = false;
    lage = Chorlage.dirigieren;
    seit = 0;
    melde(Chorsagt.blatt);
    notifyListeners();
    return true;
  }

  /// Der Taktstock ist am nächsten Punkt. Gibt `true` zurück, wenn der Schlag zählt.
  bool schlage(Chormelder melde) {
    if (lage != Chorlage.dirigieren || schlag >= ziel) return false;
    if (leuchtet) {
      if (_ertappt) return false;
      _ertappt = true;
      erwischt++;
      schlag = math.max(0, schlag - 3);
      seitSchlag = 0;
      melde(Chorsagt.ertappt);
      notifyListeners();
      return false;
    }
    if (seitSchlag < zuSchnell) {
      if (!_schnell) melde(Chorsagt.schnell);
      _schnell = true;
      return false;
    }
    if (seitSchlag < 2) tempo = (0.5 * tempo + 0.5 * seitSchlag).clamp(0.26, 0.9);
    seitSchlag = 0;
    schlag++;
    if (schlag >= 4) blaetter[blatt!].gehoert = true;
    melde(Chorsagt.schlag);
    if (nr >= lichtAb && erwischt < 3 && passt && !_lichtWar && schlag == math.min(_lichtBei, ziel - 3)) {
      _lichtWar = true;
      _ertappt = false;
      licht = 0;
      melde(Chorsagt.licht);
    }
    if (schlag >= ziel) seit = 0;
    notifyListeners();
    return true;
  }

  void tipp(Chormelder melde) {
    if (lage != Chorlage.waehlen && lage != Chorlage.dirigieren || vonSelbst || licht >= 0) return;
    tipps++;
    if (glimmt == null && !passt) {
      glimmt = richtiges;
    } else {
      if (!passt) waehle(richtiges, melde);
      vonSelbst = true;
    }
    notifyListeners();
  }

  /// Wer nicht warten mag.
  void eile() {
    if ((lage == Chorlage.nickt || lage == Chorlage.schuettelt) && seit > 0.6) seit = math.max(seit, bleibt);
  }

  void schritt(double dt, Chormelder melde) {
    seit += dt;
    seitSchlag += dt;
    if (licht >= 0) {
      licht += dt;
      if (licht >= vorbei + 0.5) {
        licht = -1;
        seitSchlag = 9;
        melde(Chorsagt.weiter);
      }
    }
    switch (lage) {
      case Chorlage.waehlen:
        break;
      case Chorlage.dirigieren:
        if (vonSelbst && schlag < ziel && seitSchlag > 0.44 && licht < 0) schlage(melde);
        // Der letzte Ton klingt aus.
        if (schlag >= ziel && seitSchlag > (passt ? 0.9 : 0.5) && licht < 0) {
          seit = 0;
          bleibt = 2;
          vonSelbst = false;
          if (passt) {
            lage = Chorlage.nickt;
            frage.fertig = blaetter[blatt!].fertig = true;
            glimmt = null;
            melde(Chorsagt.richtig);
          } else {
            lage = Chorlage.schuettelt;
            fehler++;
            melde(Chorsagt.falsch);
          }
        }
      case Chorlage.schuettelt:
        if (seit >= bleibt) {
          lage = Chorlage.waehlen;
          blatt = null;
          schlag = 0;
          seit = 0;
        }
      case Chorlage.nickt:
        if (seit >= bleibt) {
          blatt = null;
          schlag = 0;
          seit = 0;
          if (nr + 1 >= fragen.length) {
            lage = Chorlage.fertig;
            melde(Chorsagt.geschafft);
          } else {
            nr++;
            lage = Chorlage.waehlen;
            melde(Chorsagt.frage);
          }
        }
      case Chorlage.fertig:
        seitEnde += dt;
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: fertig, guete: (3 - (fehler + 1) ~/ 3 - tipps ~/ 3 - (erwischt > 2 ? 1 : 0)).clamp(1, 3));
}
