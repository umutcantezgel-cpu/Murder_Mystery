import 'nacht.dart';

/// Gibt es einen Abend, an dem [dieb] um [zeit] allein in [ort] war und alle [saetze] stimmen?
bool moeglich({required int puppen, required int tueren, required int ort, required int dieb, required int zeit, required Iterable<Satz> saetze}) {
  var offen = tueren;
  // Je Puppe und Uhrzeit die Zimmer, die noch infrage kommen, als Bitmuster.
  final frei = [
    for (var p = 0; p < puppen; p++) [for (var t = 0; t < Haus.zeiten; t++) t != zeit ? Haus.alleZimmer : (p == dieb ? 1 << ort : Haus.alleZimmer & ~(1 << ort))],
  ];
  final steht = List.filled(puppen, 0);
  final gruppen = [for (var t = 0; t < Haus.zeiten; t++) <Satz>[]];
  for (final s in saetze) {
    switch (s.art) {
      case Art.war:
        frei[s.wer][s.t] &= 1 << s.a;
      case Art.sah:
        frei[s.wer][s.t] &= 1 << s.b;
        frei[s.a][s.t] &= 1 << s.b;
      case Art.nie:
        for (var t = 0; t < Haus.zeiten; t++) {
          frei[s.wer][t] &= ~(1 << s.a);
        }
      case Art.leer:
        for (final f in frei) {
          f[s.t] &= ~(1 << s.a);
        }
      case Art.blieb:
        steht[s.wer] |= 1 << s.t;
      case Art.kamAus:
        if (zeit == 0) return false;
        frei[dieb][zeit - 1] &= 1 << s.a;
      case Art.gingNach:
        if (zeit == Haus.zeiten - 1) return false;
        frei[dieb][zeit + 1] &= 1 << s.a;
      case Art.zu:
        offen &= ~(1 << s.a);
      case Art.mit || Art.allein || Art.zahl || Art.tassen:
        gruppen[s.t].add(s);
    }
  }
  final nachbarn = Haus.nachbarn(offen);
  int weiter(int p, int t, int von) {
    if (steht[p] >> t & 1 == 1) return von;
    var aus = 0;
    for (var r = 0; r < Haus.zimmer; r++) {
      if (von >> r & 1 == 1) aus |= nachbarn[r];
    }
    return aus;
  }

  // Erst jede Puppe für sich: Was über keine Tür zu erreichen ist, fällt weg.
  for (var p = 0; p < puppen; p++) {
    final f = frei[p];
    for (var t = 1; t < Haus.zeiten; t++) {
      f[t] &= weiter(p, t - 1, f[t - 1]);
    }
    for (var t = Haus.zeiten - 2; t >= 0; t--) {
      f[t] &= weiter(p, t, f[t + 1]);
    }
    if (f.contains(0)) return false;
  }
  if (gruppen.every((g) => g.isEmpty)) return true;

  // Dann alle zusammen, Stunde für Stunde. Ein Stand ist eine Zahl mit drei Bit je Puppe.
  var bisher = <int>{};
  for (var t = 0; t < Haus.zeiten; t++) {
    final jetzt = <int>{};
    void stelle(int p, int stand) {
      if (p == puppen) {
        if (gruppen[t].every((s) => _passt(s, stand, puppen))) jetzt.add(stand);
        return;
      }
      for (var r = 0; r < Haus.zimmer; r++) {
        if (frei[p][t] >> r & 1 == 1) stelle(p + 1, stand | r << 3 * p);
      }
    }

    if (t == 0) {
      stelle(0, 0);
    } else {
      // Von jedem Stand davor aus jede Puppe einen Schritt gehen lassen.
      var naechste = bisher;
      for (var p = 0; p < puppen; p++) {
        final aus = <int>{};
        for (final s in naechste) {
          final von = s >> 3 * p & 7, rest = s & ~(7 << 3 * p);
          final ziele = weiter(p, t - 1, 1 << von) & frei[p][t];
          for (var r = 0; r < Haus.zimmer; r++) {
            if (ziele >> r & 1 == 1) aus.add(rest | r << 3 * p);
          }
        }
        naechste = aus;
      }
      jetzt.addAll(naechste.where((s) => gruppen[t].every((g) => _passt(g, s, puppen))));
    }
    if (jetzt.isEmpty) return false;
    bisher = jetzt;
  }
  return true;
}

bool _passt(Satz s, int stand, int puppen) {
  int bei(int p) => stand >> 3 * p & 7;
  int da(int zimmer) {
    var n = 0;
    for (var p = 0; p < puppen; p++) {
      if (bei(p) == zimmer) n++;
    }
    return n;
  }

  return switch (s.art) {
    Art.mit => bei(s.wer) == bei(s.a),
    Art.allein => da(bei(s.wer)) == 1,
    Art.zahl => da(bei(s.wer)) == s.a,
    Art.tassen => da(s.a) == s.b,
    _ => true,
  };
}

/// Die Sätze, auf die man sich verlassen kann, wenn [dieb] es um [zeit] war.
Iterable<Satz> verlaesslich(Iterable<Satz> saetze, int dieb, int zeit) => saetze.where((s) => s.wer != dieb || !s.betrifft(zeit));

/// Wer es nach diesen Sätzen gewesen sein kann. Eine faire Nacht lässt genau eine Puppe übrig.
List<int> verdaechtig({required int puppen, required int tueren, required int ort, required List<int> wann, required Iterable<Satz> saetze}) => [
      for (var p = 0; p < puppen; p++)
        if (wann.any((t) => moeglich(puppen: puppen, tueren: tueren, ort: ort, dieb: p, zeit: t, saetze: verlaesslich(saetze, p, t)))) p,
    ];

/// Eine kleinste Auswahl der Sätze, die zusammen beweisen, dass [puppe] es nicht war.
/// `null`, wenn sie es gewesen sein kann.
List<Satz>? entlastung(Nacht n, int puppe) {
  bool war(Iterable<Satz> s) => n.wann.any((t) => moeglich(puppen: n.puppen, tueren: n.tueren, ort: n.ort, dieb: puppe, zeit: t, saetze: verlaesslich(s, puppe, t)));
  if (war(n.saetze)) return null;
  final rest = [...n.saetze];
  // Verwickelte Sätze zuerst weglassen, dann bleibt eher das Einfache stehen.
  const muehe = {Art.zahl: 0, Art.tassen: 1, Art.mit: 2, Art.nie: 3, Art.blieb: 4, Art.allein: 5};
  for (final s in [...n.saetze]..sort((a, b) => (muehe[a.art] ?? 9) - (muehe[b.art] ?? 9))) {
    rest.remove(s);
    if (war(rest)) rest.add(s);
  }
  return rest;
}
