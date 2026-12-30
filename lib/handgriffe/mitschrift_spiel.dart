import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../klang/huellen.dart';
import 'handgriff.dart';

/// Ein Stück der Zeit, in dem etwas zu hören ist oder eben nicht. In Sekunden.
class Mitstueck {
  const Mitstueck(this.von, this.bis, this.laut);
  final double von, bis;
  final bool laut;
  double get dauer => bis - von;
}

/// Ein Zettel, auf dem steht, wann etwas zu hören war: ein Strich, solange es klang, dazu kleine Zeichen.
class Mitblatt {
  Mitblatt(Map<String, Object?> j, this.nr) : name = '${j['name'] ?? ''}', klang = '${j['klang'] ?? ''}', kreis = ((j['kreis'] as num?) ?? 0).toDouble(), zeichen = [for (final z in (j['zeichen'] as List?) ?? const []) (z as num).toDouble()] {
    var t = 0.0;
    for (final d in (j['folge'] as List?) ?? const []) {
      final x = (d as num).toDouble();
      stuecke.add(Mitstueck(t, t + x.abs(), x > 0));
      t += x.abs();
    }
    if (kreis > 0) {
      for (var z = kreis * 0.7; z < t - 0.1; z += kreis) {
        zeichen.add(z);
      }
    }
  }

  final int nr;
  final String name, klang;

  /// Hängt die Platte, kommt alle [kreis] Sekunden dasselbe Stück wieder, und mit ihm das Zeichen.
  final double kreis;
  final stuecke = <Mitstueck>[];

  /// Wann das Wort kam, auf das jemand wartet.
  final List<double> zeichen;

  double get laenge => stuecke.isEmpty ? 1 : stuecke.last.bis;
  Mitstueck? bei(double t) => stuecke.where((s) => t >= s.von && t < s.bis).firstOrNull;
}

/// Was man einkreisen soll: eine Stelle auf dem eigenen Zettel ([blatt] ist -1) oder auf einem der anderen.
class Mitziel {
  Mitziel(Map<String, Object?> j) : blatt = (j['blatt']! as num).toInt(), von = (j['von'] as num?)?.toDouble(), bis = (j['bis'] as num?)?.toDouble(), text = '${j['text'] ?? ''}';

  final int blatt;

  /// Ohne Angabe ist der ganze Zettel gemeint.
  final double? von, bis;
  final String text;
  double? gefunden;
}

enum Mitphase { bereit, hoert, zeigt, sucht, geschafft }

enum Mitding { los, laut, still, zeichen, zuviel, luecke, gelungen, sucht, gefunden, schon, falsch, geschafft, fertig }

/// Mit dem Bleistift mitschreiben, was man hört: gedrückt halten, solange es klingt, anheben, wenn es still ist.
/// Danach liegt der eigene Zettel neben anderen, und man kreist ein, worin sie sich unterscheiden oder welcher genauso klingt.
class MitschriftSpiel extends ChangeNotifier {
  MitschriftSpiel(this.szene) {
    vorlage = Mitblatt(szene, -1);
    blaetter = [for (final (i, b) in szene.liste('blaetter').indexed) Mitblatt(b, i)];
    ziele = [for (final z in szene.liste('ziele')) Mitziel(z)];
  }

  final Map<String, Object?> szene;

  /// Was heute wirklich zu hören ist.
  late final Mitblatt vorlage;
  late final List<Mitblatt> blaetter;
  late final List<Mitziel> ziele;

  Mitphase phase = Mitphase.bereit;

  /// Wo der Stift gerade ist, und seit wann die anderen Zettel daliegen.
  double zeit = 0, seit = 0;
  bool stift = false, vonSelbst = false;

  /// Die Striche auf dem eigenen Zettel.
  final striche = <(double, double)>[];
  int versuche = 0, fehler = 0, tipps = 0;
  bool glimmt = false, fertig = false;

  double get laenge => [vorlage, ...blaetter].map((b) => b.laenge).reduce(math.max);
  bool get geschafft => phase == Mitphase.geschafft;
  Mitstueck? get jetzt => phase == Mitphase.hoert ? vorlage.bei(zeit) : null;
  Iterable<Mitziel> get offen => ziele.where((z) => z.gefunden == null);

  /// Solange zeigt man die anderen Zettel vor, danach darf gesucht werden. Man darf auch sofort.
  double get vorspiel => blaetter.any((b) => b.klang.isNotEmpty) ? 6.2 : 1.2;

  /// Wie laut es zur Zeit [t] ist, null bis eins. Aufgenommene Klänge haben ihren eigenen Umriss, die anderen schwanken ein wenig.
  static double lautstaerke(String klang, double t, int samen) {
    if (huellen[klang] case (final ms, final umriss)) {
      final x = (t * 1000 % ms) / ms * umriss.length;
      return (umriss.codeUnitAt(x.floor().clamp(0, umriss.length - 1)) - 48) / 9;
    }
    return 0.62 + 0.24 * math.sin(t * 5.1 + samen) + 0.12 * math.sin(t * 13.7 + samen * 2.3);
  }

  Mitding? druecke() {
    if (phase == Mitphase.bereit) {
      _los();
      stift = true;
      return Mitding.los;
    }
    if (phase == Mitphase.hoert) stift = true;
    notifyListeners();
    return null;
  }

  void lasse() {
    stift = false;
    notifyListeners();
  }

  void _los() {
    phase = Mitphase.hoert;
    zeit = 0;
    striche.clear();
    notifyListeners();
  }

  void _schreibe(double von, double bis) {
    if (striche.isNotEmpty && von - striche.last.$2 < 0.02) {
      striche.last = (striche.last.$1, bis);
    } else {
      striche.add((von, bis));
    }
  }

  /// Welcher Anteil von [s] einen Strich hat.
  double gedeckt(Mitstueck s) => striche.fold(0.0, (n, x) => n + math.max(0.0, math.min(x.$2, s.bis) - math.max(x.$1, s.von))) / s.dauer;

  Mitding _pruefe() {
    // Nach jedem missglückten Versuch wird es ein wenig leichter.
    final milde = 0.08 * math.min(versuche, 4);
    versuche++;
    if (vorlage.stuecke.any((s) => !s.laut && gedeckt(s) > 0.55 + milde)) return Mitding.zuviel;
    if (vorlage.stuecke.any((s) => s.laut && gedeckt(s) < 0.6 - milde)) return Mitding.luecke;
    phase = Mitphase.zeigt;
    seit = 0;
    return Mitding.gelungen;
  }

  /// Kreist etwas ein: auf dem Zettel [blatt] zur Zeit [t].
  Mitding? kreise(int blatt, double t) {
    if (phase == Mitphase.zeigt) phase = Mitphase.sucht;
    if (phase != Mitphase.sucht) return null;
    final z = ziele.where((z) => z.blatt == blatt && (z.von == null || (t > z.von! - 0.5 && t < z.bis! + 0.5))).firstOrNull;
    if (z == null) {
      fehler++;
      notifyListeners();
      return Mitding.falsch;
    }
    if (z.gefunden != null) return Mitding.schon;
    z.gefunden = 0;
    glimmt = false;
    if (offen.isEmpty) {
      phase = Mitphase.geschafft;
      seit = 0;
    }
    notifyListeners();
    return geschafft ? Mitding.geschafft : Mitding.gefunden;
  }

  /// Der Stift schreibt von selbst mit. Danach leuchtet erst eine gesuchte Stelle, dann ist sie eingekreist.
  Mitding? tipp() {
    if (geschafft) return null;
    tipps++;
    switch (phase) {
      case Mitphase.bereit:
        vonSelbst = true;
        _los();
        return Mitding.los;
      case Mitphase.hoert:
        vonSelbst = true;
      case Mitphase.zeigt:
        phase = Mitphase.sucht;
        glimmt = true;
        notifyListeners();
        return Mitding.sucht;
      case Mitphase.sucht when glimmt:
        final z = offen.first;
        return kreise(z.blatt, z.von == null ? 0 : (z.von! + z.bis!) / 2);
      case Mitphase.sucht:
        glimmt = true;
      case Mitphase.geschafft:
        break;
    }
    notifyListeners();
    return null;
  }

  void schritt(double dt, void Function(Mitding) melde) {
    for (final z in ziele) {
      if (z.gefunden != null) z.gefunden = z.gefunden! + dt;
    }
    switch (phase) {
      case Mitphase.hoert:
        final war = zeit, vorher = vorlage.bei(war);
        zeit = math.min(vorlage.laenge, zeit + dt);
        final s = vorlage.bei(zeit);
        if (vonSelbst ? (vorher?.laut ?? false) : stift) _schreibe(war, zeit);
        if (s != null && s != vorher) melde(s.laut ? Mitding.laut : Mitding.still);
        if (vorlage.zeichen.any((z) => z >= war && z < zeit)) melde(Mitding.zeichen);
        if (zeit >= vorlage.laenge) {
          final was = _pruefe();
          if (was != Mitding.gelungen) phase = Mitphase.bereit;
          stift = false;
          melde(was);
        }
        notifyListeners();
      case Mitphase.zeigt:
        seit += dt;
        if (seit >= vorspiel) {
          phase = Mitphase.sucht;
          melde(Mitding.sucht);
          notifyListeners();
        }
      case Mitphase.sucht:
        seit += dt;
      case Mitphase.geschafft:
        seit += dt;
        if (seit >= 1.5 && !fertig) {
          fertig = true;
          melde(Mitding.fertig);
          notifyListeners();
        }
      case Mitphase.bereit:
        break;
    }
  }

  HandgriffErgebnis get ergebnis {
    final n = fehler + tipps + math.max(0, versuche - 1);
    return HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (n > 2 ? 1 : 0) - (n > 6 ? 1 : 0)), gefunden: const {});
  }
}
