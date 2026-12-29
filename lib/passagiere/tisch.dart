import 'dart:math' as math;

import 'aussage.dart';
import 'beruf.dart';

/// Wie jemand schwindelt. Welche davon am Tisch sitzen, steht vor dem Essen fest, nur nicht, wer es ist.
enum Trick {
  /// Sagt etwas Falsches.
  schwindler,

  /// Gibt sich für jemanden aus, der wirklich am Tisch sitzt.
  nachahmer,

  /// Flüstert: Wer rechts daneben sitzt, sagt etwas Falsches, auch mit Fahrkarte.
  fluesterer,

  /// Kann nicht lügen und sagt die Wahrheit, nur beim Beruf nicht.
  treuherz,

  // Die großen Namen des letzten Abends.

  /// Sitzen immer nebeneinander, zu zweit.
  zwilling,

  /// Redet auf beide Nachbarn ein.
  baron,

  /// Zwinkert über den Tisch: Wer gegenüber sitzt, verhaspelt sich.
  diva;

  bool get gross => index >= zwilling.index;
}

/// Was an einem Abend auf den Tisch kommt.
class Vorgabe {
  const Vorgabe({required this.plaetze, required this.tricks, required this.berufe, this.seekrank = 0, this.stumme = 0, this.vielleicht = false});
  final int plaetze;
  final List<Trick> tricks;

  /// Die Passagierliste: Diese Berufe haben gebucht.
  final List<Beruf> berufe;

  /// So viele mit Fahrkarte sind seekrank und reden Unsinn.
  final int seekrank;

  /// So viele sind heiser und sagen gar nichts.
  final int stumme;

  /// Der letzte Trick ist vielleicht gar nicht dabei.
  final bool vielleicht;
}

/// Ein Stand der Dinge: Wer fährt blind mit, wer sagt etwas Falsches.
typedef Stand = ({int blind, int falsch});

class Tisch {
  Tisch({required this.leute, required this.berufe, required this.aussagen, required this.arten, required this.krank, required this.vorgabe}) : _tricks = null;

  Tisch._(this.leute, this.berufe, this.aussagen, this.arten, this.krank, this.vorgabe, this._tricks);

  /// Wer auf welchem Platz sitzt, als Nummer in der Passagierkartei. Platz null ist oben rechts, dann geht es im Uhrzeigersinn.
  final List<int> leute;

  /// Was jemand zu sein behauptet.
  final List<Beruf> berufe;

  /// Was jemand sagt, null für Heisere.
  final List<Aussage?> aussagen;

  /// Je Platz der Trick, null mit Fahrkarte.
  final List<Trick?> arten;
  final Set<int> krank;
  final Vorgabe vorgabe;
  final List<Stand>? _tricks;

  int get n => leute.length;
  late final Set<int> blinde = {for (var i = 0; i < n; i++) if (arten[i] != null) i};
  late final Stand wahrheit = _stand(arten, krank, n);

  bool sagtFalsches(int platz) => wahrheit.falsch >> platz & 1 == 1;

  /// Alles, was nach der Passagierliste und den behaupteten Berufen möglich ist, bevor jemand etwas sagt.
  late final List<Stand> moeglich = _tricks ?? staende(n, berufe, vorgabe);

  /// Was übrig bleibt, wenn man diese Sätze kennt.
  List<Stand> uebrig(Iterable<Aussage> gehoert, {int mitFahrkarte = 0, int ohne = 0}) {
    final p = [for (final a in gehoert) if (a.art != Satzart.stumm) (a.wer, a.pruefer(n))];
    return [
      for (final s in moeglich)
        if (s.blind & mitFahrkarte == 0 && s.blind & ohne == ohne && p.every((x) => x.$2(s.blind, s.falsch) == (s.falsch >> x.$1 & 1 == 0))) s,
    ];
  }
}

/// Wer bei dieser Verteilung etwas Falsches sagt.
Stand _stand(List<Trick?> arten, Iterable<int> krank, int n) {
  var blind = 0, falsch = 0, ehrlich = 0;
  for (var i = 0; i < n; i++) {
    final t = arten[i];
    if (t == null) continue;
    blind |= 1 << i;
    if (t == Trick.treuherz) {
      ehrlich |= 1 << i;
    } else {
      falsch |= 1 << i;
    }
    falsch |= switch (t) {
      Trick.fluesterer => 1 << (i + 1) % n,
      Trick.baron => 1 << (i + 1) % n | 1 << (i + n - 1) % n,
      Trick.diva => 1 << (i + n ~/ 2) % n,
      _ => 0,
    };
  }
  // Einreden lassen sich nur die mit Fahrkarte etwas: Wer blind mitfährt, passt auf.
  falsch &= ~ehrlich;
  for (final k in krank) {
    falsch |= 1 << k;
  }
  return (blind: blind, falsch: falsch);
}

/// Alle Verteilungen, die zu den behaupteten Berufen passen. Regeln: Jeden Beruf auf der Liste gibt es einmal. Nur wer
/// nachahmt, nimmt einen, den jemand mit Fahrkarte schon hat. Als Oberin gibt sich niemand aus.
List<Stand> staende(int n, List<Beruf> berufe, Vorgabe v) {
  final gesehen = <int>{}, alle = <Stand>[], arten = List<Trick?>.filled(n, null);
  final mal = List.filled(Beruf.values.length, 0);
  for (final b in berufe) {
    mal[b.index]++;
  }

  void fertig(List<Trick> tricks) {
    // Ohne die Nachahmer kommt jeder Beruf genau einmal vor.
    final ohne = List.filled(Beruf.values.length, 0), echt = List.filled(Beruf.values.length, false);
    var zwilling = -1;
    for (var i = 0; i < n; i++) {
      final t = arten[i], b = berufe[i].index;
      if (t == Trick.zwilling) {
        if (zwilling >= 0 && i - zwilling != 1 && i - zwilling != n - 1) return;
        zwilling = i;
      }
      if (t == Trick.nachahmer) continue;
      if (++ohne[b] > 1) return;
      if (t == null) echt[b] = true;
    }
    for (var i = 0; i < n; i++) {
      if (arten[i] == Trick.nachahmer && !echt[berufe[i].index]) return;
    }
    void nimm(Iterable<int> krank) {
      final s = _stand(arten, krank, n);
      if (gesehen.add(s.blind | s.falsch << 14)) alle.add(s);
    }

    switch (v.seekrank) {
      case 0:
        nimm(const []);
      case 1:
        for (var i = 0; i < n; i++) {
          if (arten[i] == null) nimm([i]);
        }
      default:
        for (var i = 0; i < n; i++) {
          for (var j = i + 1; j < n; j++) {
            if (arten[i] == null && arten[j] == null) nimm([i, j]);
          }
        }
    }
  }

  void setze(List<Trick> tricks, int k) {
    if (k == tricks.length) return fertig(tricks);
    final t = tricks[k];
    // Gleiche Tricks der Reihe nach, sonst käme alles doppelt.
    final ab = k > 0 && tricks[k - 1] == t ? arten.lastIndexOf(t) + 1 : 0;
    for (var i = ab; i < n; i++) {
      if (arten[i] != null || berufe[i].unantastbar) continue;
      if (t == Trick.nachahmer ? mal[berufe[i].index] < 2 : false) continue;
      arten[i] = t;
      setze(tricks, k + 1);
      arten[i] = null;
    }
  }

  final tricks = [...v.tricks]..sort((a, b) => a.index - b.index);
  setze(tricks, 0);
  if (v.vielleicht) setze([...v.tricks]..removeLast()..sort((a, b) => a.index - b.index), 0);
  return alle;
}

/// Lost einen Abend aus. Jeder Tisch hat genau eine Lösung, wenn alle geredet haben, und keiner löst sich von selbst.
Tisch loseTisch(Vorgabe v, math.Random w, {required int kartei, Iterable<int> nicht = const [], required Set<Merkmal> Function(int person) merkmale}) {
  for (var versuch = 0; ; versuch++) {
    final t = _versuche(v, w, kartei, nicht, merkmale);
    if (t != null) return t;
    // Lieber ein leichterer Abend als gar keiner.
    if (versuch == 60) v = Vorgabe(plaetze: v.plaetze, tricks: v.tricks, berufe: v.berufe, seekrank: math.min(v.seekrank, 1), stumme: 0);
    if (versuch == 160) v = Vorgabe(plaetze: v.plaetze, tricks: v.tricks.take(2).toList(), berufe: v.berufe);
  }
}

Tisch? _versuche(Vorgabe v, math.Random w, int kartei, Iterable<int> nicht, Set<Merkmal> Function(int person) merkmale) {
  final n = v.plaetze, leute = ([for (var i = 0; i < kartei; i++) if (!nicht.contains(i)) i]..shuffle(w)).take(n).toList();
  final arten = List<Trick?>.filled(n, null), frei = [for (var i = 0; i < n; i++) i]..shuffle(w);
  final tricks = v.vielleicht && w.nextBool() ? (v.tricks.toList()..removeLast()) : v.tricks;
  for (final t in tricks) {
    if (t == Trick.zwilling && arten.contains(t)) {
      final neben = [(arten.indexOf(t) + 1) % n, (arten.indexOf(t) + n - 1) % n].where((i) => arten[i] == null).toList();
      if (neben.isEmpty) return null;
      final p = neben[w.nextInt(neben.length)];
      arten[p] = t;
      frei.remove(p);
    } else {
      arten[frei.removeLast()] = t;
    }
  }
  final krank = (frei..shuffle(w)).take(v.seekrank).toSet();

  // Berufe: mit Fahrkarte je einer von der Liste, die anderen nehmen, was übrig ist.
  final liste = [...v.berufe]..shuffle(w), berufe = List<Beruf>.filled(n, Beruf.pianist);
  for (var i = 0; i < n; i++) {
    if (arten[i] == null) berufe[i] = liste.removeLast();
  }
  for (var i = 0; i < n; i++) {
    if (arten[i] != null && arten[i] != Trick.nachahmer) {
      final nr = liste.lastIndexWhere((b) => !b.unantastbar);
      if (nr < 0) return null;
      berufe[i] = liste.removeAt(nr);
    }
  }
  for (var i = 0; i < n; i++) {
    if (arten[i] == Trick.nachahmer) {
      final echt = [for (var j = 0; j < n; j++) if (arten[j] == null && !berufe[j].unantastbar && [for (final b in berufe.indexed) if (b.$1 != i && b.$2 == berufe[j]) b].length == 1) berufe[j]];
      if (echt.isEmpty) return null;
      berufe[i] = echt[w.nextInt(echt.length)];
    }
  }

  final ist = _stand(arten, krank, n);
  final merk = {for (final m in Merkmal.values) m: [for (var i = 0; i < n; i++) if (merkmale(leute[i]).contains(m)) i]};
  final alle = staende(n, berufe, v), blinde = tricks.length;
  // Heiser sind nie die, von denen man am meisten hat: Das merkt sonst jeder.
  final heiser = ([for (var i = 0; i < n; i++) i]..shuffle(w)).take(v.stumme).toSet();
  final kandidaten = [
    for (var i = 0; i < n; i++)
      heiser.contains(i)
          ? const <Aussage>[]
          : [for (final a in saetze(berufe[i], i, n, blinde, merk, w)) if (a.art == Satzart.stumm || a.gilt(ist.blind, ist.falsch, n) == (ist.falsch >> i & 1 == 0)) a],
  ];
  // Wer etwas Falsches sagen müsste, aber nichts Falsches zu sagen hat, passt nicht an diesen Tisch.
  for (var i = 0; i < n; i++) {
    if (kandidaten[i].isEmpty && !heiser.contains(i)) return null;
  }

  final aussagen = List<Aussage?>.filled(n, null);
  var rest = alle;
  List<Stand> danach(List<Stand> von, Aussage a) {
    final p = a.pruefer(n), platz = 1 << a.wer;
    return [for (final s in von) if (p(s.blind, s.falsch) == (s.falsch & platz == 0)) s];
  }

  final reihe = [for (var i = 0; i < n; i++) if (kandidaten[i].isNotEmpty) i]..shuffle(w);
  for (final (nr, i) in reihe.indexed) {
    final ks = [...kandidaten[i]]..shuffle(w);
    if (ks.first.art == Satzart.stumm) {
      aussagen[i] = ks.first;
      continue;
    }
    // Am Anfang ist jeder Satz recht, gegen Ende muss er etwas taugen.
    final proben = nr < reihe.length ~/ 2 ? 2 : 9;
    (Aussage, List<Stand>)? beste;
    for (final a in ks.take(proben)) {
      final r = danach(rest, a);
      if (beste == null || _blindbilder(r) < _blindbilder(beste.$2)) beste = (a, r);
    }
    aussagen[i] = beste!.$1;
    rest = beste.$2;
  }
  if (_blindbilder(rest) != 1) return null;
  // Zu leicht ist es, wenn schon die ersten paar Sätze reichen.
  final t = Tisch._(leute, berufe, aussagen, arten, krank, v, alle);
  return t;
}

int _blindbilder(List<Stand> s) => {for (final x in s) x.blind}.length;
