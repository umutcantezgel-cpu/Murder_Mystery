import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// An welcher Schnur man zieht.
enum Zieh { stelle, letzte, ersteFarbe, letzteFarbe }

class Schnurregel {
  const Schnurregel(this.wenn, this.zieh, [this.wert = 0]);

  /// `null` heißt: sonst.
  final Bedingung? wenn;
  final Zieh zieh;

  /// Die Stelle, von null an, oder die Farbe.
  final int wert;

  int ziel(List<int> schnuere) => switch (zieh) {
    Zieh.stelle => wert,
    Zieh.letzte => schnuere.length - 1,
    Zieh.ersteFarbe => schnuere.indexOf(wert),
    Zieh.letzteFarbe => schnuere.lastIndexOf(wert),
  };
}

/// Klingelzüge: Im Handbuch steht je nach Zahl der Schnüre, an welcher man zieht.
class Schnurbuch {
  Schnurbuch(Rng r) {
    for (var n = wenigste; n <= meiste; n++) {
      final fragen = [Frage.keine, Frage.genauEine, Frage.mehrere, Frage.erste, Frage.letzte];
      r.shuffle(fragen);
      final wenns = [for (final f in fragen.take(n == wenigste ? 2 : 3)) Bedingung(f, r.nextInt(farben))];
      if (n > wenigste) wenns[r.nextInt(wenns.length)] = Bedingung.aussen(r);
      final ziele = [for (var i = 0; i < n; i++) i];
      r.shuffle(ziele);
      Schnurregel dann(Bedingung? b, int ziel) {
        final f = b?.wert ?? 0;
        if (b?.frage == Frage.genauEine && r.chance(0.55)) return Schnurregel(b, Zieh.ersteFarbe, f);
        if (b?.frage == Frage.mehrere && r.chance(0.6)) return Schnurregel(b, r.chance(0.5) ? Zieh.ersteFarbe : Zieh.letzteFarbe, f);
        return ziel == n - 1 ? Schnurregel(b, Zieh.letzte) : Schnurregel(b, Zieh.stelle, ziel);
      }

      regeln[n] = [for (final (i, b) in wenns.indexed) dann(b, ziele[i % n]), dann(null, ziele[wenns.length % n])];
    }
  }

  static const wenigste = 3, meiste = 6;

  /// Rot, blau, gelb, grün, weiß.
  static const farben = 5;

  final Map<int, List<Schnurregel>> regeln = {};

  int welche(List<int> schnuere, Aussen aussen) => regeln[schnuere.length]!.indexWhere((r) => r.wenn?.gilt(aussen: aussen, schnuere: schnuere) ?? true);
}

class Schnurfach extends Fach {
  Schnurfach(this._buch, this._aussen, Rng r, int stufe) : super(Werk.schnuere) {
    final n = switch (stufe) { 1 => 3, 2 => 4, 3 => 4 + r.nextInt(2), _ => 5 + r.nextInt(2) }, soll = r.nextInt(_buch.regeln[n]!.length);
    // Jede Regel soll gleich oft vorkommen, sonst liefe fast alles auf „sonst“ hinaus.
    for (var i = 0; i < 60; i++) {
      schnuere = [for (var k = 0; k < n; k++) r.nextInt(Schnurbuch.farben)];
      if (_buch.welche(schnuere, _aussen) == soll) break;
    }
  }

  final Schnurbuch _buch;
  final Aussen _aussen;
  late List<int> schnuere;

  int get richtige => _buch.regeln[schnuere.length]![_buch.welche(schnuere, _aussen)].ziel(schnuere);

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 0 && was.first < schnuere.length;
  @override
  Antwort tu(Seite seite, List<int> was, int rest) => was.first == richtige ? offen() : Antwort.falsch;
  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [richtige]);
}
