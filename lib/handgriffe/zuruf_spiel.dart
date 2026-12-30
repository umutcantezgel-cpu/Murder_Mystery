import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Wort, das man über das Wasser rufen kann.
class Rufwort {
  Rufwort(Map<String, Object?> d) : id = d.text('id'), text = d.text('text'), echo = d.text('echo'), richtig = d['richtig'] == true;

  final String id, text;

  /// Was drüben davon ankommt.
  final String echo;
  final bool richtig;

  /// Über Wasser trägt nur, was den Mund aufmacht: A, O und U. E und I fallen hinein.
  static bool traegt(String z) => !'EIÉÈÊÍ'.contains(z);

  /// Wie viele Buchstaben unterwegs ins Wasser fallen.
  int get verliert => text.split('').where((z) => !traegt(z)).length;
}

/// Eine Sache, die man drüben wissen soll, mit den Wörtern, die dafür infrage kommen.
class Zuruf {
  Zuruf(Map<String, Object?> d) : id = d.text('id'), frage = d.text('frage'), antwort = d.text('antwort'), worte = [for (final w in d.liste('worte')) Rufwort(w)];

  final String id, frage, antwort;
  final List<Rufwort> worte;
}

enum Zurufphase { waehlen, luft, flug, echo }

enum Zurufereignis {
  /// Eine Bö kommt, oder sie legt sich.
  boe,
  still,

  /// Man holt Luft, die Lunge ist voll, sie reicht nicht mehr.
  luft,
  voll,
  ausgeatmet,

  /// Der Ruf ist draußen; ein Buchstabe fällt ins Wasser; der Rest ist drüben.
  ruf,
  platsch,

  /// Drüben: der Wind war lauter, es war zu leise, sie verstehen etwas anderes, sie verstehen es.
  verweht,
  leise,
  falsch,
  verstanden,
  weiter,
  geschafft,
}

/// Mit dem Sprachrohr über einen Kanal rufen: Man wählt das Wort, das ankommt, holt Luft und ruft in die Lücke zwischen
/// zwei Böen. Drüben rufen sie zurück, was sie verstanden haben.
class ZurufSpiel extends ChangeNotifier {
  ZurufSpiel(this.szene) : rufe = [for (final r in szene.liste('rufe')) Zuruf(r)], boeen = szene.zahl('wind', 0.55), _saat = szene.zahl('saat', 7).round();

  final Map<String, Object?> szene;
  final List<Zuruf> rufe;

  /// Dieser Teil der Zeit gehört dem Wind.
  final double boeen;
  final int _saat;

  static const runde = 5.6, flugzeit = 1.9, genugLuft = 0.55, luftHaelt = 5.0, zuStark = 0.42;

  int stand = 0, fehler = 0, tipps = 0;
  Zurufphase phase = Zurufphase.waehlen;

  /// Das Wort auf dem Sprachrohr, und welche man bei dieser Sache schon vergeblich gerufen hat.
  int? wahl;
  final vergeblich = <int>{};
  double zeit = 0, seit = 0, luft = 0, _haelt = 0, _still = 0;
  bool verweht = false, leise = false, _boe = false;
  int _gefallen = 0;
  final _faellig = <(Zurufereignis, int)>[];

  Zuruf get ruf => rufe[math.min(stand, rufe.length - 1)];
  Rufwort? get wort => wahl == null ? null : ruf.worte[wahl!];
  bool get geschafft => stand >= rufe.length;
  bool get fertig => geschafft && seit > 1.2;
  bool get verstanden => phase == Zurufphase.echo && !verweht && !leise && (wort?.richtig ?? false);

  /// Zwischen null (still) und eins (Sturm). Jede Runde bläst es ein wenig anders lang.
  double get wind {
    if (_still > 0) return 0.05;
    final r = (zeit / runde).floor(), t = zeit / runde - r, lang = boeen + 0.12 * math.sin((r + _saat) * 2.3);
    // Am Anfang weht es schon.
    final an = (t / 0.08).clamp(0.0, 1.0), ab = ((lang - t) / 0.1).clamp(0.0, 1.0);
    return 0.08 + 0.92 * math.min(an, ab) * (0.85 + 0.15 * math.sin(zeit * 7));
  }

  bool get stuermt => wind > zuStark;

  /// Drüben oder unterwegs hat man nichts zu tun.
  bool get waehlbar => (phase == Zurufphase.waehlen || phase == Zurufphase.luft) && !geschafft;

  void waehle(int i) {
    if (!waehlbar || phase == Zurufphase.luft || i < 0 || i >= ruf.worte.length || i == wahl || vergeblich.contains(i)) return;
    wahl = i;
    notifyListeners();
  }

  /// Der Finger liegt auf dem Sprachrohr: Luft holen.
  void atme() {
    if (phase == Zurufphase.echo) {
      weiter();
      return;
    }
    if (phase != Zurufphase.waehlen || wahl == null || geschafft) return;
    phase = Zurufphase.luft;
    luft = _haelt = 0;
    _faellig.add((Zurufereignis.luft, wahl!));
    notifyListeners();
  }

  /// Losgelassen: rufen.
  void rufeHinueber() {
    if (phase != Zurufphase.luft) return;
    if (luft < 0.12) return _zurueck();
    phase = Zurufphase.flug;
    seit = 0;
    _gefallen = 0;
    leise = luft < genugLuft;
    verweht = !leise && stuermt;
    _faellig.add((Zurufereignis.ruf, wahl!));
    notifyListeners();
  }

  /// Doch nicht rufen.
  void _zurueck() {
    phase = Zurufphase.waehlen;
    luft = _haelt = 0;
    notifyListeners();
  }

  void lassNach() {
    if (phase == Zurufphase.luft) _zurueck();
  }

  /// Die Antwort weglegen, wenn man sie gelesen hat.
  bool weiter() {
    if (phase != Zurufphase.echo || seit < 0.9) return false;
    final gut = verstanden;
    if (!gut && !verweht && !leise) vergeblich.add(wahl!);
    phase = Zurufphase.waehlen;
    luft = 0;
    seit = 0;
    if (gut) {
      stand++;
      vergeblich.clear();
      wahl = null;
      _faellig.add((geschafft ? Zurufereignis.geschafft : Zurufereignis.weiter, stand));
    } else if (vergeblich.contains(wahl)) {
      wahl = null;
    }
    verweht = leise = false;
    notifyListeners();
    return true;
  }

  /// Wie weit der Buchstabe [i] ist: null am Rohr, eins drüben. Der erste fliegt voraus.
  double flug(int i) {
    final n = wort?.text.length ?? 1;
    return ((seit - i * 0.5 / math.max(1, n)) / (flugzeit - 0.5)).clamp(0.0, 1.0);
  }

  /// Ab hier fällt der Buchstabe [i], oder er fällt nie.
  double? faelltBei(int i) {
    if (leise) return 0.3 + 0.05 * (i % 3);
    if (verweht) return null;
    return Rufwort.traegt(wort!.text[i]) ? null : 0.42 + 0.09 * ((i * 7) % 4);
  }

  /// Zuerst legt sich der Wind für eine Weile, beim zweiten Mal bleibt nur noch das richtige Wort übrig.
  void tipp() {
    if (geschafft) return;
    tipps++;
    _still = 14;
    if (tipps.isEven && waehlbar) {
      if (phase == Zurufphase.luft) _zurueck();
      wahl = ruf.worte.indexWhere((w) => w.richtig);
      vergeblich.addAll([for (var i = 0; i < ruf.worte.length; i++) if (i != wahl) i]);
    }
    notifyListeners();
  }

  List<(Zurufereignis, int)> schritt(double dt) {
    zeit += dt;
    seit += dt;
    _still = math.max(0, _still - dt);
    if (stuermt != _boe) {
      _boe = stuermt;
      _faellig.add((_boe ? Zurufereignis.boe : Zurufereignis.still, 0));
    }
    switch (phase) {
      case Zurufphase.luft:
        final vorher = luft;
        luft = math.min(1, luft + dt / 1.05);
        if (luft >= 1 && vorher < 1) _faellig.add((Zurufereignis.voll, wahl!));
        if (luft >= 1) _haelt += dt;
        if (_haelt > luftHaelt) {
          _faellig.add((Zurufereignis.ausgeatmet, wahl!));
          _zurueck();
        }
      case Zurufphase.flug:
        var unten = 0;
        for (var i = 0; i < wort!.text.length; i++) {
          final ab = faelltBei(i);
          if (ab != null && wort!.text[i] != ' ' && flug(i) >= ab + 0.12) unten++;
        }
        while (_gefallen < unten) {
          _faellig.add((Zurufereignis.platsch, _gefallen++));
        }
        if (seit >= flugzeit) {
          phase = Zurufphase.echo;
          seit = 0;
          if (!verstanden) fehler++;
          _faellig.add((
            leise
                ? Zurufereignis.leise
                : verweht
                ? Zurufereignis.verweht
                : verstanden
                ? Zurufereignis.verstanden
                : Zurufereignis.falsch,
            wahl!,
          ));
        }
      case Zurufphase.echo:
        // Wer nicht tippt, bei dem geht es von allein weiter.
        if (seit > 7.5) weiter();
      case Zurufphase.waehlen:
        break;
    }
    notifyListeners();
    if (_faellig.isEmpty) return const [];
    final aus = [..._faellig];
    _faellig.clear();
    return aus;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: true,
    guete: tipps == 0 && fehler <= rufe.length ? 3 : (tipps < 3 ? 2 : 1),
  );
}
