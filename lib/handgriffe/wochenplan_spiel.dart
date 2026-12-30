import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Kästchen auf dem Plan. [x] zählt ab Montag, [y] die Wochen.
class Plantag {
  Plantag(this.monat, this.zahl, this.x, this.y);

  final int monat, zahl, x, y;

  /// Wer an dem Tag Dienst hatte. Niemand: null.
  String? wer;

  /// Hier stand ein Stern, den jemand ausradiert hat. Man sieht ihn erst, wenn der Bleistift darüber ging.
  bool stern = false;

  /// Was sonst noch ausradiert wurde. Es bedeutet nichts, aber es ist lustig.
  String kritzel = '';

  /// Jedes Kästchen hat fünfundzwanzig kleine Felder für den Bleistift.
  final frei = List.filled(25, false);
  bool gerieben = false;

  String get schluessel => '$monat-$zahl';
  Offset get mitte => Offset(x + 0.5, y + 0.5);
}

/// Etwas, das über oder unter dem Gesuchten lag und von dem man weiß, von welchem Tag es ist.
class Planfund {
  Planfund(Map<String, Object?> j, this.tag) : name = j.text('name'), bild = j.text('bild'), text = j.text('text'), falsch = j.text('falsch'), davor = j.text('seite') != 'vor';

  final String name, bild, text, falsch;
  final Plantag tag;

  /// Es lag darunter: Gesucht ist ein späterer Tag. Sonst lag es darüber.
  final bool davor;
  bool liegt = false;
}

enum Planding { nimmt, liegt, alleliegen, falsch, stern, kritzel, leer, letzter, vorbei, niemand, andere, besternt, reibt, offen, erst, geschafft, fertig }

/// Wann war es? Was darunter lag, war vorher da, was darüber lag, kam später: Man legt beides auf seinen Tag im Dienstplan. Dann reibt man mit
/// dem flachen Bleistift über die Tage dazwischen, bis die ausradierten Sterne wieder da sind. Ein Tag bleibt übrig.
///
/// Gerieben wird in Kästchen: Ein Tag ist eins breit und eins hoch, links oben ist null.
class WochenplanSpiel extends ChangeNotifier {
  WochenplanSpiel(this.szene) : wer = szene.text('wer') {
    final von = _datum(szene.text('von')), bis = _datum(szene.text('bis'));
    var (m, z) = von;
    var x = szene.ganz('wochentag', 1) - 1, y = 0;
    for (var i = 0; i < 60; i++) {
      tage.add(Plantag(m, z, x, y));
      if ((m, z) == bis) break;
      if (++x == 7) (x, y) = (0, y + 1);
      if (++z > laenge[m - 1]) (m, z) = (m % 12 + 1, 1);
    }
    for (final d in szene.liste('dienst')) {
      for (final t in _spanne('${d['von']}:${d['bis']}')) {
        if (t.x < 6) t.wer = d.text('wer');
      }
    }
    for (final s in szene.worte('frei')) {
      for (final t in _spanne(s)) {
        t.wer = null;
      }
    }
    for (final s in szene.worte('sterne')) {
      for (final t in _spanne(s)) {
        t.stern = true;
      }
    }
    for (final e in (szene['kritzel'] as Map? ?? const {}).entries) {
      tag('${e.key}').kritzel = '${e.value}';
    }
    funde = [for (final f in szene.liste('funde')) Planfund(f, tag(f.text('tag')))];
  }

  final Map<String, Object?> szene;

  /// Nur Tage, an denen diese Person Dienst hatte. Leer: alle Tage, an denen jemand da war.
  final String wer;
  final tage = <Plantag>[];
  late final List<Planfund> funde;

  static const laenge = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

  /// So breit ist die flache Mine (halbe Breite, in Kästchen), und so viele der fünfundzwanzig Felder genügen.
  static const mine = 0.27, genug = 14;

  int? hand;
  Plantag? glimmt, gewaehlt;
  int fehler = 0, tipps = 0, sterne = 0;
  double seit = 0;
  bool geschafft = false, fertig = false;

  int get wochen => tage.last.y + 1;
  Plantag tag(String s) => tage.firstWhere((t) => t.schluessel == s);
  Plantag? bei(Offset p) {
    for (final t in tage) {
      if (t.x == p.dx.floor() && t.y == p.dy.floor()) return t;
    }
    return null;
  }

  static (int, int) _datum(String s) {
    final t = s.split('-');
    return (int.parse(t[0]), int.parse(t[1]));
  }

  Iterable<Plantag> _spanne(String s) {
    final t = s.split(':'), a = tage.indexOf(tag(t.first)), b = tage.indexOf(tag(t.last));
    return tage.sublist(a, b + 1);
  }

  bool get alleLiegen => funde.every((f) => f.liegt);

  /// Der Tag liegt vor dem, was darunter lag, oder nach dem, was darüber lag. Das weiß man erst, wenn die Funde liegen.
  bool vorbei(Plantag t, {bool wahr = false}) {
    final i = tage.indexOf(t);
    return funde.any((f) => (f.liegt || wahr) && (f.davor ? i < tage.indexOf(f.tag) : i > tage.indexOf(f.tag)));
  }

  /// Was gegen den Tag spricht, soweit man es schon sehen kann.
  Planding? dagegen(Plantag t) => vorbei(t)
      ? Planding.vorbei
      : t.wer == null
      ? Planding.niemand
      : wer.isNotEmpty && t.wer != wer
      ? Planding.andere
      : t.stern && t.gerieben
      ? Planding.besternt
      : null;

  Iterable<Plantag> get moeglich => tage.where((t) => dagegen(t) == null);

  /// Da muss der Bleistift noch hin.
  Iterable<Plantag> get offen => moeglich.where((t) => !t.gerieben);

  /// Der Tag, um den es geht. Es gibt genau einen.
  Plantag get loesung => tage.singleWhere((t) => t.wer != null && (wer.isEmpty || t.wer == wer) && !t.stern && !vorbei(t, wahr: true));

  bool get letzter => alleLiegen && offen.isEmpty;

  Planding? nimm(int i) {
    if (geschafft || funde[i].liegt) return null;
    hand = i;
    notifyListeners();
    return Planding.nimmt;
  }

  void lassLiegen() {
    hand = null;
    notifyListeners();
  }

  Planding lege(Plantag t) {
    final f = funde[hand!];
    if (f.tag != t) {
      fehler++;
      notifyListeners();
      return Planding.falsch;
    }
    f.liegt = true;
    hand = null;
    glimmt = null;
    seit = 0;
    notifyListeners();
    return alleLiegen ? (letzter ? Planding.letzter : Planding.alleliegen) : Planding.liegt;
  }

  /// Der Bleistift geht von [a] nach [b]. [hoch] ist die Höhe eines Kästchens, gemessen an seiner Breite.
  List<(Planding, Plantag)> reibe(Offset a, Offset b, {double hoch = 1}) {
    if (geschafft) return const [];
    final was = <(Planding, Plantag)>[], n = math.max(1, ((b - a).distance / (mine * 0.6)).ceil()), ry = mine / hoch;
    for (var k = 0; k <= n; k++) {
      final p = Offset.lerp(a, b, k / n)!;
      for (final t in tage) {
        if (t.gerieben || p.dx < t.x - mine || p.dx > t.x + 1 + mine || p.dy < t.y - ry || p.dy > t.y + 1 + ry) continue;
        for (var i = 0; i < 25; i++) {
          final d = Offset(t.x + (i % 5 + 0.5) / 5 - p.dx, (t.y + (i ~/ 5 + 0.5) / 5 - p.dy) * hoch);
          if (d.distance <= mine * 1.15) t.frei[i] = true;
        }
        if (t.frei.where((x) => x).length < genug) continue;
        t.gerieben = true;
        if (t.stern) sterne++;
        was.add((t.stern ? Planding.stern : (t.kritzel.isNotEmpty ? Planding.kritzel : Planding.leer), t));
      }
    }
    if (was.isNotEmpty && letzter) was.add((Planding.letzter, was.last.$2));
    notifyListeners();
    return was;
  }

  /// Enge Zacken über ein Kästchen, wie von Hand.
  static List<Offset> zacken(Plantag t) => [for (var i = 0; i <= 9; i++) Offset(t.x + 0.12 + 0.76 * i / 9, t.y + (i.isEven ? 0.2 : 0.8))];

  /// Ein Tag wurde angetippt.
  Planding tippe(Plantag t) {
    if (geschafft) return Planding.fertig;
    if (hand != null) return lege(t);
    if (dagegen(t) case final d?) return d;
    if (!t.gerieben) return Planding.reibt;
    if (!alleLiegen) return Planding.erst;
    if (offen.isNotEmpty) return Planding.offen;
    gewaehlt = t;
    geschafft = true;
    seit = 0;
    notifyListeners();
    return Planding.geschafft;
  }

  /// Erst zeigt ein Tipp, wohin, der nächste tut es. Welche Tage noch zu reiben sind, sagt [offen].
  Planding? tipp() {
    if (geschafft) return null;
    tipps++;
    final i = funde.indexWhere((f) => !f.liegt);
    if (i >= 0) {
      if (hand != i || glimmt != funde[i].tag) {
        hand = i;
        glimmt = funde[i].tag;
        notifyListeners();
        return Planding.nimmt;
      }
      return lege(funde[i].tag);
    }
    if (offen.isNotEmpty) return Planding.reibt;
    if (glimmt != loesung) {
      glimmt = loesung;
      notifyListeners();
      return Planding.letzter;
    }
    return tippe(loesung);
  }

  bool schritt(double dt, void Function(Planding was) melde) {
    seit += dt;
    if (geschafft && !fertig && seit > 1.5) {
      fertig = true;
      notifyListeners();
      melde(Planding.fertig);
    }
    return true;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));
}
