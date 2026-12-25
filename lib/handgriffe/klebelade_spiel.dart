import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Was jemand mit gelbem Fettstift auf das Band gemalt hat, damit man es wiederfindet.
enum Bandzeichen { gabel, duene, note, fernseher, blume, mond, gespenst, palme }

/// Ein Stück Band, das an seiner Karte am Haken hängt.
class Bandstueck {
  Bandstueck(Map<String, Object?> d)
    : id = d.text('id'),
      text = d.text('text'),
      gut = d.text('gut'),
      frueh = d.text('frueh'),
      klang = d.text('klang'),
      zeichen = Bandzeichen.values.asNameMap()[d.text('zeichen')] ?? Bandzeichen.note,
      verkehrt = d['verkehrt'] == true,
      zart = d['zart'] == true;

  final String id, text, gut, frueh, klang;
  final Bandzeichen zeichen;

  /// Es hängt mit der falschen Seite nach oben, oder es ist so alt, dass man es nur langsam ziehen darf.
  final bool verkehrt, zart;
}

/// Was gerade geschehen ist, damit man es hört.
enum Klebeding { genommen, frueh, verkehrt, gedreht, rauscht, zart, trifft, daneben, geschnitten, klebt, weiter, fertig }

enum Klebephase { waehlt, zieht, klebt, spult, fertig }

/// Band schneiden und kleben wie früher im Funkhaus. Man nimmt das Stück, das als Nächstes kommt, zieht es durch die Klebelade, bis der gelbe
/// Strich im schrägen Schlitz liegt, schneidet mit der Klinge und reibt den Klebestreifen fest. Dann läuft es auf die Spule.
class KlebeladeSpiel extends ChangeNotifier {
  KlebeladeSpiel(this.szene) {
    stuecke = [for (final d in szene.liste('stuecke')) Bandstueck(d)];
    haken = mischeFest(stuecke.length, '${szene.text('id')} haken');
  }

  final Map<String, Object?> szene;
  late final List<Bandstueck> stuecke;

  /// In dieser Reihenfolge hängen sie da.
  late final List<int> haken;

  /// So genau muss der Strich im Schlitz liegen, so weit muss man reiben, so lange läuft ein Stück auf die Spule, und so schnell darf man
  /// ein altes Band ziehen.
  static const fang = 0.9, reiben = 26.0, spulzeit = 2.6, behutsam = 34.0;

  Klebephase phase = Klebephase.waehlt;
  int stand = 0;
  int? hand;

  /// Wie weit der Strich noch rechts vom Schlitz ist, und ob die glänzende Seite oben liegt.
  double ort = 0;
  bool verkehrt = false;

  /// Wie fest der Klebestreifen sitzt, und wie lange die Phase schon dauert.
  double fest = 0, seit = 0;
  int tipps = 0, fehler = 0;
  double _lief = 0;
  bool _hilfe = false, _traf = false;

  bool get geschafft => phase == Klebephase.fertig;
  bool get fertig => geschafft && seit > 1.4;
  bool get trifft => phase == Klebephase.zieht && !verkehrt && ort.abs() < fang;
  int? get glimmt => _hilfe && phase == Klebephase.waehlt ? stand : null;

  /// So weit rechts beginnt das Stück [i].
  static double anfang(int i) => 13 + (i * 7) % 11 + 0.6 * (i % 3);

  void _wird(Klebephase p) {
    phase = p;
    seit = 0;
    notifyListeners();
  }

  /// Das Stück [i] vom Haken nehmen.
  Klebeding? nimm(int i) {
    if (phase != Klebephase.waehlt || i < stand) return null;
    if (i != stand) {
      fehler++;
      notifyListeners();
      return Klebeding.frueh;
    }
    _hilfe = false;
    hand = i;
    ort = anfang(i);
    verkehrt = stuecke[i].verkehrt;
    fest = _lief = 0;
    _traf = false;
    _wird(Klebephase.zieht);
    return Klebeding.genommen;
  }

  /// Am Band ziehen, [d] Einheiten nach rechts, [tempo] in Einheiten je Sekunde.
  Klebeding? ziehe(double d, [double tempo = 0]) {
    if (phase != Klebephase.zieht || d == 0) return null;
    if (verkehrt) return Klebeding.verkehrt;
    if (stuecke[hand!].zart && tempo > behutsam) {
      ort = math.min(anfang(hand!), ort + 2.5);
      notifyListeners();
      return Klebeding.zart;
    }
    ort = (ort + d).clamp(-7.0, anfang(hand!));
    _lief += d.abs();
    notifyListeners();
    if (trifft && !_traf) {
      _traf = true;
      return Klebeding.trifft;
    }
    if (!trifft) _traf = false;
    if (_lief < 2.4) return null;
    _lief = 0;
    return Klebeding.rauscht;
  }

  /// Das Band umdrehen, die matte Seite nach oben.
  Klebeding? wende() {
    if (phase != Klebephase.zieht || !verkehrt) return null;
    verkehrt = false;
    notifyListeners();
    return Klebeding.gedreht;
  }

  /// Einmal schräg durch den Schlitz.
  Klebeding? schneide() {
    if (phase != Klebephase.zieht) return null;
    if (verkehrt) return Klebeding.verkehrt;
    if (!trifft) {
      fehler++;
      notifyListeners();
      return Klebeding.daneben;
    }
    ort = 0;
    _wird(Klebephase.klebt);
    return Klebeding.geschnitten;
  }

  /// Über den Klebestreifen reiben, [d] Einheiten weit.
  Klebeding? reibe(double d) {
    // Erst fällt der Rest herunter, und die Enden rücken zusammen.
    if (phase != Klebephase.klebt || seit < 0.4) return null;
    fest = math.min(1, fest + d.abs() / reiben);
    notifyListeners();
    if (fest < 1) return null;
    _wird(Klebephase.spult);
    return Klebeding.klebt;
  }

  /// Ein Bild weiter. [haelt]: Jemand hat das Band gerade in der Hand.
  Klebeding? schritt(double dt, {bool haelt = false}) {
    seit += dt;
    if (phase == Klebephase.zieht && !haelt && trifft && ort != 0) {
      ort = ort.abs() < 0.02 ? 0 : ort * math.exp(-dt * 9);
      notifyListeners();
    }
    if (phase == Klebephase.klebt && seit < 0.6 || phase == Klebephase.spult || geschafft && seit < 2) notifyListeners();
    if (phase != Klebephase.spult || seit < spulzeit) return null;
    hand = null;
    stand++;
    final aus = stand == stuecke.length;
    _wird(aus ? Klebephase.fertig : Klebephase.waehlt);
    return aus ? Klebeding.fertig : Klebeding.weiter;
  }

  /// Erst leuchtet die richtige Karte, dann liegt das Band in der Lade, dann geschieht jeder Handgriff von selbst.
  Klebeding? tipp() {
    if (geschafft) return null;
    tipps++;
    switch (phase) {
      case Klebephase.waehlt:
        if (_hilfe) return nimm(stand);
        _hilfe = true;
        notifyListeners();
        return null;
      case Klebephase.zieht:
        if (verkehrt) return wende();
        if (!trifft) {
          ort = 0;
          _traf = true;
          notifyListeners();
          return Klebeding.trifft;
        }
        return schneide();
      case Klebephase.klebt:
        seit = math.max(seit, 0.5);
        return reibe(reiben);
      case Klebephase.spult || Klebephase.fertig:
        return null;
    }
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1);
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 0 ? 3 : (l <= 5 ? 2 : 1));
  }
}
