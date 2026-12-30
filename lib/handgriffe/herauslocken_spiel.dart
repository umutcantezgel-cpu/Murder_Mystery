import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wie man etwas vor einer Tür tut: gedrückt halten (`rufen`, `spielen`), so oft antippen wie nötig (`klingel`, `bellen`, `miau`) oder hin und her wedeln (`duft`).
enum Lockart {
  rufen,
  spielen,
  klingel,
  bellen,
  miau,
  duft;

  bool get haelt => this == rufen || this == spielen;
  bool get tippt => this == klingel || this == bellen || this == miau;
}

/// Womit man jemanden vor die Tür bekommt.
class Lockmittel {
  Lockmittel(Map<String, Object?> j)
    : id = j.text('id'),
      art = Lockart.values.asNameMap()[j.text('art')] ?? Lockart.rufen,
      text = j.text('text'),
      was = j.text('was', 'brot'),
      wer = j.text('wer');

  /// `text` steht auf der Karte, `was` ist bei `duft` ein Fundstück, `wer` ruft mit eigener Stimme.
  final String id, text, was, wer;
  final Lockart art;
  bool fertig = false;

  /// Wie oft es sein muss. Zweimal ist ein Hund, dreimal ist ein Antrag.
  int get zahl => art == Lockart.miau ? 2 : 3;
}

/// Eine Tür, und wer dahinter gerade viel zu beschäftigt ist.
class Locktuer {
  Locktuer(Map<String, Object?> j) : name = j.text('name'), wer = j.text('wer'), tut = j.text('tut'), braucht = j.text('lockt'), lausch = j.text('lausch'), kommt = j.text('kommt'), nein = j.text('nein'), aussehen = j['aussehen'];

  final String name, wer, tut, braucht, lausch, kommt, nein;

  /// Ein Aussehen oder eine Liste davon, wenn niemand aus dem Kapitel dahinter wohnt.
  final Object? aussehen;
  final versucht = <String>{};
  bool offen = false, gelauscht = false;

  /// Sekunden, seit die Tür aufgeht.
  double seit = 0;
}

enum Locklage { strasse, davor, wartet, oeffnet, fertig }

enum Locksagt { lauscht, nimmt, davor, tut, zuleise, verzaehlt, gelockt, nein, kommt, zurueck, sechs, geschafft }

typedef Lockmelder = void Function(Locksagt was);

/// Eine kleine Straße, lauter geschlossene Türen und nicht viel Zeit: für jede das Richtige finden und es vor der Tür wirklich tun. Siehe docs/HANDGRIFFE.md, `herauslocken`.
class HerauslockSpiel extends ChangeNotifier {
  HerauslockSpiel(Map<String, Object?> szene)
    : mittel = [for (final j in szene.liste('mittel')) Lockmittel(j)],
      tueren = [for (final j in szene.liste('tueren')) Locktuer(j)],
      von = _minuten(szene.text('von', '17:40')),
      bis = _minuten(szene.text('bis', '18:00'));

  static int _minuten(String s) => switch (s.split(':')) {
    [final a, final b] => (int.tryParse(a) ?? 0) * 60 + (int.tryParse(b) ?? 0),
    _ => 0,
  };

  final List<Lockmittel> mittel;
  final List<Locktuer> tueren;
  final int von, bis;

  Locklage lage = Locklage.strasse;

  /// Was man in der Hand hat, und vor welcher Tür man steht (oder horcht).
  int? hand, tuer;
  double seit = 0, seitEnde = 0, kraft = 0, seitTipp = 9, bleibt = 2;
  int zahl = 0, fehler = 0, tipps = 0, vergangen = 0;
  bool haelt = false, vonSelbst = false;
  ({int tuer, int mittel})? glimmt;

  static const _dauert = 1.0, _wartet = 1.2;

  /// Wie weit man etwas hin und her bewegen muss, bis es durchs Schlüsselloch zieht.
  static const wedelweg = 85.0;

  int get erledigt => tueren.where((t) => t.offen).length;
  bool get fertig => lage == Locklage.fertig;
  int get uhr => math.min(von + vergangen, bis);
  bool get zuSpaet => von + vergangen >= bis;
  Lockmittel? get nimmt => hand == null ? null : mittel[hand!];
  bool get passt => hand != null && tuer != null && tueren[tuer!].braucht == mittel[hand!].id;

  int fuer(int tuer) => mittel.indexWhere((m) => m.id == tueren[tuer].braucht);

  bool nimm(int i, Lockmelder melde) {
    if ((lage != Locklage.strasse && lage != Locklage.davor) || i < 0 || i >= mittel.length || mittel[i].fertig) return false;
    hand = hand == i ? null : i;
    lage = Locklage.strasse;
    tuer = null;
    _neu();
    melde(hand == null ? Locksagt.zurueck : Locksagt.nimmt);
    notifyListeners();
    return true;
  }

  /// Mit leeren Händen horcht man an der Tür, sonst stellt man sich davor.
  bool geh(int j, Lockmelder melde) {
    if ((lage != Locklage.strasse && lage != Locklage.davor) || j < 0 || j >= tueren.length || tueren[j].offen) return false;
    if (lage == Locklage.davor && tuer == j) return false;
    tuer = j;
    seit = 0;
    _neu();
    if (hand == null) {
      lage = Locklage.strasse;
      tueren[j].gelauscht = true;
      melde(Locksagt.lauscht);
    } else {
      lage = Locklage.davor;
      melde(Locksagt.davor);
    }
    notifyListeners();
    return true;
  }

  void _neu() {
    kraft = 0;
    zahl = 0;
    seitTipp = 9;
    haelt = false;
  }

  void halte(Lockmelder melde) {
    if (lage != Locklage.davor || haelt || !nimmt!.art.haelt) return;
    haelt = true;
    melde(Locksagt.tut);
    notifyListeners();
  }

  void lasse(Lockmelder melde) {
    if (!haelt) return;
    haelt = false;
    if (lage != Locklage.davor) return;
    if (kraft > 0.75) return _getan(melde);
    melde(Locksagt.zuleise);
    notifyListeners();
  }

  void tippe(Lockmelder melde) {
    if (lage != Locklage.davor || !nimmt!.art.tippt || seitTipp < 0.09) return;
    zahl++;
    seitTipp = 0;
    melde(Locksagt.tut);
    // Eine Klingel, die hakt, hakt beim dritten Mal.
    if (nimmt!.art == Lockart.klingel && zahl >= nimmt!.zahl) return _getan(melde);
    notifyListeners();
  }

  void wedle(double weg, Lockmelder melde) {
    if (lage != Locklage.davor || nimmt!.art != Lockart.duft || weg <= 0) return;
    final vor = (kraft * 5).floor();
    kraft = math.min(1, kraft + math.min(weg, 9) / wedelweg);
    if ((kraft * 5).floor() > vor) melde(Locksagt.tut);
    if (kraft >= 1) return _getan(melde);
    notifyListeners();
  }

  void _getan(Lockmelder melde) {
    lage = Locklage.wartet;
    haelt = false;
    seit = 0;
    melde(Locksagt.gelockt);
    notifyListeners();
  }

  void tipp(Lockmelder melde) {
    if ((lage != Locklage.strasse && lage != Locklage.davor) || vonSelbst) return;
    tipps++;
    if (glimmt == null) {
      final j = tuer != null && !tueren[tuer!].offen ? tuer! : tueren.indexWhere((t) => !t.offen);
      if (j >= 0 && fuer(j) >= 0) glimmt = (tuer: j, mittel: fuer(j));
    } else {
      final g = glimmt!;
      if (hand != g.mittel) {
        hand = null;
        nimm(g.mittel, (_) {});
      }
      if (lage != Locklage.davor || tuer != g.tuer) geh(g.tuer, melde);
      vonSelbst = true;
    }
    notifyListeners();
  }

  /// Wer nicht warten mag.
  void eile() {
    if (lage == Locklage.oeffnet && seit > 0.9) seit = math.max(seit, bleibt);
  }

  void schritt(double dt, Lockmelder melde) {
    seit += dt;
    seitTipp += dt;
    for (final t in tueren) {
      if (t.offen) t.seit += dt;
    }
    switch (lage) {
      case Locklage.strasse:
        break;
      case Locklage.davor:
        final m = nimmt!;
        if (vonSelbst && seit > 0.4) {
          if (m.art.haelt && !haelt) halte(melde);
          if (m.art.tippt && zahl < m.zahl && seitTipp > 0.36) tippe(melde);
          if (m.art == Lockart.duft) wedle(dt * wedelweg * 1.1, melde);
          if (lage != Locklage.davor) break;
        }
        if (haelt) {
          kraft = math.min(1, kraft + dt / _dauert);
          if (kraft >= 1) _getan(melde);
        } else if (m.art.haelt && kraft > 0) {
          kraft = math.max(0, kraft - dt * 2.5);
        } else if (m.art.tippt && zahl > 0 && seitTipp > 0.85) {
          if (zahl == m.zahl) {
            _getan(melde);
          } else {
            melde(Locksagt.verzaehlt);
            zahl = 0;
          }
        }
      case Locklage.wartet:
        if (seit < _wartet) break;
        final t = tueren[tuer!], m = nimmt!, spaet = zuSpaet;
        seit = 0;
        vonSelbst = false;
        if (passt) {
          t.offen = m.fertig = true;
          vergangen += 2;
          bleibt = 2;
          lage = Locklage.oeffnet;
          glimmt = null;
          melde(Locksagt.kommt);
        } else {
          t.versucht.add(m.id);
          fehler++;
          vergangen += 3;
          lage = Locklage.strasse;
          tuer = null;
          _neu();
          melde(Locksagt.nein);
        }
        if (!spaet && zuSpaet && erledigt < tueren.length) melde(Locksagt.sechs);
      case Locklage.oeffnet:
        if (seit < bleibt) break;
        hand = tuer = null;
        _neu();
        seit = 0;
        lage = erledigt == tueren.length ? Locklage.fertig : Locklage.strasse;
        melde(fertig ? Locksagt.geschafft : Locksagt.zurueck);
      case Locklage.fertig:
        seitEnde += dt;
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: fertig, guete: (3 - (fehler + 1) ~/ 3 - tipps ~/ 3).clamp(1, 3));
}
