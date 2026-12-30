import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wo ein Plan gerade ist.
enum Rollort { korb, tisch, rohr }

/// Ein zusammengerollter Plan. Was darauf ist, sieht nur, wer ihn aufzieht.
class Rollplan {
  Rollplan(this.nr, Map<String, Object?> j) : id = j.text('id'), bild = j.text('bild'), text = j.text('text'), wer = j.text('wer'), schrift = j.text('schrift');

  final int nr;

  /// In die Röhre mit derselben Kennung gehört er.
  final String id;

  /// Welche Zeichnung, was man dazu sagt (und wer), und was jemand klein danebengeschrieben hat.
  final String bild, text, wer, schrift;

  Rollort ort = Rollort.korb, vorher = Rollort.korb;

  /// In welcher Röhre er steckt, und aus welcher er zuletzt kam.
  int? rohr, ausRohr;

  /// Wie weit er offen war, als er vom Tisch genommen wurde, und seit wann er unterwegs ist.
  double offenVorher = 0, seit = 99;
  bool gesehen = false, fest = false;

  /// Seit wann der Deckel drauf ist. Unter null kommt er erst noch.
  double seitDeckel = 0;

  void _nach(Rollort wohin, {int? inRohr, double offen = 0}) {
    vorher = ort;
    ausRohr = rohr;
    offenVorher = ort == Rollort.tisch ? offen : 0;
    ort = wohin;
    rohr = inRohr;
    seit = 0;
  }
}

/// Eine Röhre aus Pappe mit einem Schildchen.
class Rollrohr {
  Rollrohr(this.nr, Map<String, Object?> j) : id = j.text('id'), name = j.text('name'), klappert = j.text('klappert');

  final int nr;
  final String id, name;

  /// Hier steckt schon etwas, das kein Plan ist: Was man dann sagt.
  final String klappert;
  double seitRuettel = 99;
}

/// Etwas Schweres für eine Ecke.
class Rollgewicht {
  Rollgewicht(this.was);

  final String was;

  /// 0 oben, 1 unten, sonst liegt es neben dem Blatt.
  int? ecke;
  double seit = 99;
}

enum Rollding {
  /// Ein Plan liegt auf dem Tisch, ist ganz offen, rollt sich wieder zusammen.
  genommen,
  offen,
  zu,

  /// Ein Gewicht liegt, beide liegen, eines allein ist abgerutscht.
  beschwert,
  haelt,
  rutscht,

  /// Ein Plan verschwindet in seiner Röhre. In dieser Röhre steckt schon etwas. Es liegt gar kein Plan da.
  steckt,
  voll,
  erst,

  /// Alle stecken, aber einige falsch, oder alle richtig.
  falsch,
  alle,
  geschafft,
}

typedef Rollmelder = void Function(Rollding was, {Rollplan? plan, Rollrohr? rohr, int zahl});

/// Zusammengerollte Pläne: aufziehen, die Ecken beschweren, ansehen und in die richtige Röhre stecken. Papier, das lange gerollt war, will wieder zusammen.
class PlanrolleSpiel extends ChangeNotifier {
  PlanrolleSpiel(this.szene) {
    final w = math.Random(szene.text('id').codeUnits.fold<int>(5, (a, b) => (a * 31 + b) & 0xFFFFFF)), p = szene.liste('plaene').toList(), r = [...p, ...szene.liste('rohre')];
    if (p.length > 1) p.shuffle(w);
    r.shuffle(w);
    for (final (i, j) in p.indexed) {
      plaene.add(Rollplan(i, j));
    }
    for (final (i, j) in r.indexed) {
      rohre.add(Rollrohr(i, j));
    }
    final g = szene.worte('gewichte');
    for (final x in g.isEmpty ? const ['tintenfass', 'kiesel'] : g.take(2)) {
      gewichte.add(Rollgewicht(x));
    }
    feder = szene.zahl('feder', 1);
  }

  final Map<String, Object?> szene;
  final plaene = <Rollplan>[];
  final rohre = <Rollrohr>[];
  final gewichte = <Rollgewicht>[];

  /// Wie eilig es das Papier hat.
  late final double feder;

  /// Wie weit das Blatt auf dem Tisch offen ist, von 0 bis 1.
  double offen = 0;
  int irrtum = 0, tipps = 0, gezogen = 0;

  /// So viele Sekunden bleibt das offene Blatt liegen, bevor es sich rührt. Mit Tasten ist der Weg zum Gewicht länger.
  double geduld = 1.1;
  double seitEnde = 0;
  bool gehalten = false, _breitet = false, _gezeigt = false;
  double _zug = 0, _pause = 0, _hilfe = -1;

  Rollplan? get tisch => plaene.where((p) => p.ort == Rollort.tisch).firstOrNull;
  Rollplan? in_(int rohr) => plaene.where((p) => p.ort == Rollort.rohr && p.rohr == rohr).firstOrNull;
  bool passt(Rollplan p) => p.ort == Rollort.rohr && rohre[p.rohr!].id == p.id;
  int get fertige => plaene.where((p) => p.ort == Rollort.rohr).length;
  bool get geschafft => plaene.isNotEmpty && plaene.every((p) => p.fest);
  bool get fertig => geschafft && seitEnde > 3;
  bool get hilft => _hilfe >= 0;
  int get schwer => gewichte.where((g) => g.ecke != null).length;

  /// Ein Gewicht rutscht mit, zwei halten.
  bool get haelt => schwer == 2;

  /// Die Röhre, die übrig bleibt und in der es klappert.
  Rollrohr? get rest => rohre.where((r) => r.klappert.isNotEmpty).firstOrNull;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  // ------------------------------------------------------------------- Nehmen

  /// Legt den Plan [nr] auf den Tisch. Was dort lag, rollt sich zusammen und geht zurück in den Korb.
  Rollding? nimm(int nr) {
    final p = plaene[nr];
    if (geschafft || p.fest || p.ort == Rollort.tisch) return null;
    _raeume();
    p._nach(Rollort.tisch);
    notifyListeners();
    return Rollding.genommen;
  }

  void _raeume() {
    tisch?._nach(Rollort.korb, offen: offen);
    _leer();
  }

  void _leer() {
    offen = _zug = 0;
    _pause = 0;
    gehalten = _breitet = _gezeigt = false;
    for (final g in gewichte) {
      if (g.ecke != null) g.seit = 0;
      g.ecke = null;
    }
  }

  // ---------------------------------------------------------------- Aufziehen

  void halte({required bool an}) {
    if (tisch == null) return;
    gehalten = an;
    _breitet = false;
    _zug = 0;
    if (an) {
      gezogen++;
    } else {
      _pause = offen > 0.85 ? geduld : 0.1;
    }
    notifyListeners();
  }

  /// Zieht den Rand um [d] Blattbreiten weiter, solange man ihn hält.
  void ziehe(double d) {
    if (!gehalten || haelt) return;
    offen = (offen + d).clamp(0.0, 1.0);
    notifyListeners();
  }

  /// Streicht das Blatt mit einem Wisch ganz auf. Danach will es wieder zusammen.
  void breite() {
    if (tisch == null || haelt) return;
    _breitet = true;
    gehalten = false;
    _zug = 0;
    gezogen++;
    notifyListeners();
  }

  // --------------------------------------------------------------- Beschweren

  /// Legt das Gewicht [nr] auf eine freie Ecke, am liebsten auf [ecke]. Geht nur, solange das Blatt offen ist.
  Rollding? lege(int nr, {int? ecke}) {
    final g = gewichte[nr];
    if (tisch == null) return Rollding.erst;
    if (g.ecke != null || offen < 0.72) return null;
    final frei = [0, 1].where((e) => gewichte.every((x) => x.ecke != e)).toList();
    g
      ..ecke = frei.contains(ecke) ? ecke : frei.first
      ..seit = 0;
    _zug = 0;
    notifyListeners();
    return haelt ? Rollding.haelt : Rollding.beschwert;
  }

  void nimmWeg(int nr) {
    final g = gewichte[nr];
    if (g.ecke == null) return;
    g
      ..ecke = null
      ..seit = 0;
    _pause = 0.6;
    notifyListeners();
  }

  // ------------------------------------------------------------------ Stecken

  /// Rollt den Plan auf dem Tisch (oder den Plan [plan]) zusammen und schiebt ihn in die Röhre [nr].
  Rollding? stecke(int nr, {int? plan}) {
    if (geschafft) return null;
    final r = rohre[nr], p = plan == null ? tisch : plaene[plan], da = in_(nr);
    if (r.klappert.isNotEmpty) {
      r.seitRuettel = 0;
      notifyListeners();
      return Rollding.voll;
    }
    if (p == null) return da == null || da.fest ? Rollding.erst : nimm(da.nr);
    if (p.fest || da != null && da.fest) return null;
    if (da != null && da != p) da._nach(Rollort.korb);
    final o = offen;
    final vomTisch = p.ort == Rollort.tisch;
    p._nach(Rollort.rohr, inRohr: nr, offen: o);
    if (vomTisch) _leer();
    notifyListeners();
    return Rollding.steckt;
  }

  /// Nimmt den nächsten Plan, der noch nicht stimmt, breitet ihn aus und steckt ihn in die richtige Röhre.
  void tipp() {
    if (geschafft || hilft) return;
    final p = tisch ?? plaene.where((p) => p.ort == Rollort.korb).firstOrNull ?? plaene.where((p) => !passt(p)).firstOrNull;
    if (p == null) return;
    tipps++;
    if (p.ort != Rollort.tisch) nimm(p.nr);
    _hilfe = 0;
    breite();
    notifyListeners();
  }

  // ---------------------------------------------------------------------- Uhr

  void schritt(double dt, Rollmelder melde) {
    for (final p in plaene) {
      p.seit += dt;
      if (p.fest) p.seitDeckel += dt;
    }
    for (final r in rohre) {
      r.seitRuettel += dt;
    }
    for (final g in gewichte) {
      g.seit += dt;
    }
    if (geschafft) {
      final vor = seitEnde;
      seitEnde += dt;
      if (rest case final r? when vor < 1.5 && seitEnde >= 1.5) r.seitRuettel = 0;
      if (vor <= 3 && seitEnde > 3) melde(Rollding.geschafft);
      notifyListeners();
      return;
    }
    final p = tisch;
    if (p != null && p.seit > 0.4) {
      if (_breitet || haelt) {
        offen = math.min(1, offen + dt * (haelt ? 1.2 : 2.6) * (1.12 - offen * 0.8));
        if (offen >= 1 && _breitet) {
          _breitet = false;
          _pause = geduld;
        }
      } else if (!gehalten && offen > 0) {
        if (_pause > 0) {
          _pause -= dt;
        } else {
          final einer = schwer == 1;
          _zug = einer ? 0.075 * feder : _zug + dt * 0.62 * feder;
          offen = math.max(0, offen - _zug * dt);
          if (einer && offen < 0.6) {
            for (final g in gewichte) {
              if (g.ecke != null) g.seit = 0;
              g.ecke = null;
            }
            _zug = 0.2;
            melde(Rollding.rutscht);
          }
          if (offen == 0) {
            _zug = 0;
            _gezeigt = false;
            melde(Rollding.zu, plan: p);
          }
        }
      }
      if (!_gezeigt && offen > 0.9) {
        _gezeigt = p.gesehen = true;
        melde(Rollding.offen, plan: p);
      }
    }
    if (hilft) {
      _hilfe += dt;
      for (final (i, g) in gewichte.indexed) {
        if (_hilfe > 1.3 + 0.25 * i && g.ecke == null && offen > 0.72 && _hilfe < 2.4) melde(lege(i) ?? Rollding.beschwert);
      }
      if (_hilfe > 2.8) {
        _hilfe = -1;
        if (tisch case final t?) {
          final r = rohre.firstWhere((r) => r.id == t.id);
          final was = stecke(r.nr);
          if (was != null) melde(was, plan: t, rohr: r);
        }
      }
    }
    if (plaene.every((p) => p.ort == Rollort.rohr && p.seit > 1.15)) _pruefe(melde);
    notifyListeners();
  }

  void _pruefe(Rollmelder melde) {
    final falsch = plaene.where((p) => !passt(p)).toList();
    // Was richtig steckt, bleibt drin und bekommt seinen Deckel, eins nach dem anderen.
    for (final (i, p) in plaene.where((p) => passt(p) && !p.fest).toList().indexed) {
      p
        ..fest = true
        ..seitDeckel = -0.15 - 0.16 * i;
    }
    if (falsch.isEmpty) return melde(Rollding.alle);
    for (final p in falsch) {
      p._nach(Rollort.korb);
    }
    irrtum++;
    melde(Rollding.falsch, zahl: falsch.length);
  }
}
