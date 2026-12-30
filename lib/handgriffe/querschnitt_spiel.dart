import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pantomime_spiel.dart' show Geste;

/// Ein Zimmer im aufgeschnittenen Haus und wer hineingehört. Ohne `wer` bleibt es leer.
class Hausplatz {
  Hausplatz(Map<String, Object?> j, this.nr)
    : raum = '${j['raum'] ?? 'tuer'}',
      text = '${j['text'] ?? ''}',
      hoert = '${j['hoert'] ?? ''}',
      klang = '${j['klang'] ?? ''}',
      da = '${j['da'] ?? ''}',
      wer = '${j['wer'] ?? ''}',
      geste = Geste.values.asNameMap()['${j['geste'] ?? ''}'];

  final int nr;

  /// Wie das Zimmer aussieht, was es ist, was man durch die Wand hört, und was dasteht, wenn die richtige Figur darin ist.
  final String raum, text, hoert, klang, da, wer;
  final Geste? geste;

  Puppe? drin;

  /// Wie hell es ist, null bis eins, und wie lange es noch von selbst hell bleibt.
  double hell = 0, schein = 0;

  /// Seit wann hier zuletzt gehorcht wurde.
  double seit = 99;
  bool besucht = false;
}

/// Eine kleine Figur auf einem Holzfuß.
class Puppe {
  Puppe(Map<String, Object?> j, this.nr, this.platz)
    : wer = '${j['wer'] ?? ''}',
      von = switch ('${j['von'] ?? j['wer'] ?? ''}') { 'niemand' => '', final w => w },
      name = '${j['name'] ?? ''}',
      sagt = '${j['sagt'] ?? ''}',
      nein = '${j['nein'] ?? ''}';

  final int nr;

  /// In welches Zimmer sie gehört.
  final int platz;

  /// Wer sie ist, und wer erzählt, wo sie war. Meistens sie selbst.
  final String wer, von, name, sagt, nein;

  Hausplatz? steht;
  bool fest = false;

  /// So lange schüttelt sie noch den Kopf, bevor sie wieder heimgeht.
  double irrt = 0;
}

enum Hausding { redet, leuchtet, horcht, passt, nein, besetzt, heim, fertig }

/// Leute an den Platz stellen, an dem sie waren: mit einer Laterne durch ein dunkles Haus, oder ganz im Dunkeln und nur nach Gehör.
class QuerschnittSpiel extends ChangeNotifier {
  QuerschnittSpiel(this.szene) {
    final roh = [for (final p in (szene['plaetze'] as List?) ?? const []) (p as Map).cast<String, Object?>()];
    plaetze = [for (final (i, p) in roh.indexed) Hausplatz(p, i)];
    final reihe = [for (final p in plaetze) if (p.wer.isNotEmpty) p.nr], r = math.Random((szene['saat'] as int?) ?? 5);
    // Nie so gemischt, dass alle schon in der Reihe der Zimmer stehen.
    for (var k = 0; k < 20; k++) {
      final vorher = [...reihe]..sort();
      reihe.shuffle(r);
      if ([for (final (i, p) in reihe.indexed) p == vorher[i]].where((x) => x).length <= 1) break;
    }
    puppen = [for (final (i, p) in reihe.indexed) Puppe(roh[p], i, p)];
  }

  final Map<String, Object?> szene;
  late final List<Hausplatz> plaetze;
  late final List<Puppe> puppen;

  /// Kein Licht: Hier muss man horchen.
  bool get dunkel => szene['dunkel'] == true;

  int fehler = 0, tipps = 0;
  bool geschafft = false, fertig = false;
  double seit = 0;

  static const irrzeit = 1.5, scheinzeit = 2.2;

  List<Puppe> get wartende => [for (final p in puppen) if (p.steht == null) p];

  Hausding? frage(Puppe p) => p.steht != null && !p.fest ? null : Hausding.redet;

  /// Ein Zimmer antippen: kurz hineinleuchten oder das Ohr an die Wand legen.
  Hausding? besuche(Hausplatz p) {
    if (p.drin != null) return null;
    p
      ..besucht = true
      ..seit = 0;
    if (!dunkel) p.schein = scheinzeit;
    notifyListeners();
    return dunkel ? Hausding.horcht : Hausding.leuchtet;
  }

  Hausding? stelle(Puppe q, Hausplatz p) {
    if (geschafft || q.steht != null) return null;
    if (p.drin != null) return Hausding.besetzt;
    q.steht = p;
    p.drin = q;
    if (q.platz == p.nr) {
      q.fest = true;
      if (puppen.every((q) => q.fest)) geschafft = true;
      notifyListeners();
      return Hausding.passt;
    }
    fehler++;
    q.irrt = irrzeit;
    notifyListeners();
    return Hausding.nein;
  }

  void schritt(double dt, void Function(Hausding was, Puppe? wer) mit) {
    for (final p in plaetze) {
      p
        ..seit += dt
        ..schein = math.max(0, p.schein - dt);
      final soll = geschafft || (p.drin?.fest ?? false) ? 1.0 : (p.drin != null ? (dunkel ? 0.25 : 0.7) : (p.schein > 0 ? 0.92 : 0.0));
      p.hell += (soll - p.hell) * (1 - math.exp(-dt * 6));
    }
    for (final q in puppen) {
      if (q.irrt <= 0) continue;
      q.irrt -= dt;
      if (q.irrt > 0) continue;
      q.steht!.drin = null;
      q.steht = null;
      mit(Hausding.heim, q);
      notifyListeners();
    }
    if (geschafft && !fertig) {
      seit += dt;
      if (seit > 2.6) {
        fertig = true;
        mit(Hausding.fertig, null);
        notifyListeners();
      }
    }
  }

  /// Wen der Tipp als Nächstes nimmt und wohin er gehört.
  (Puppe, Hausplatz)? get glimmt {
    final q = wartende.where((q) => plaetze[q.platz].drin == null).firstOrNull;
    return geschafft || q == null ? null : (q, plaetze[q.platz]);
  }

  Hausding? tipp() {
    if (glimmt case (final q, final p)?) {
      tipps++;
      return stelle(q, p);
    }
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: (3 - fehler ~/ 3 - tipps ~/ 3).clamp(0, 3), gefunden: const {});
}
