import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Buchstabe auf einem Blatt. [fehler]: was an ihm nicht stimmt, leer heißt: Er sieht aus, wie er soll.
class Lupenzeichen {
  Lupenzeichen(this.z, this.zeile, this.spalte, this.fehler);

  final String z, fehler;
  final int zeile, spalte;
}

/// Eins der beiden Blätter unter dem Glas.
class Lupenblatt {
  Lupenblatt(Map<String, Object?> d) : name = d.text('name'), papier = d.text('papier', 'bogen'), hand = d.text('schrift') == 'hand', zeilen = d.text('text').split('\n') {
    final fehler = <String, String>{
      for (final f in d.text('fehler').split(',').where((f) => f.length > 2)) f[0]: f.substring(2),
    }, gezaehlt = <String, int>{};
    for (final (i, zeile) in zeilen.indexed) {
      for (final (k, z) in zeile.split('').indexed) {
        if (z == ' ') continue;
        var f = fehler[z] ?? '';
        // `loch3`: nur jedes dritte Mal.
        if (RegExp(r'^\w+\d$').hasMatch(f)) {
          final n = gezaehlt[z] = (gezaehlt[z] ?? 0) + 1, jedes = int.parse(f[f.length - 1]);
          f = n % jedes == 0 ? f.substring(0, f.length - 1) : '';
        }
        zeichen.add(Lupenzeichen(z, i, k, f));
      }
    }
  }

  final String name, papier;
  final bool hand;
  final List<String> zeilen;
  final zeichen = <Lupenzeichen>[];
}

/// Ein Buchstabe, der etwas verrät: auf beiden Blättern derselbe Fehler, oder nur auf einem.
class Lupenpaar {
  Lupenpaar(Map<String, Object?> d) : zeichen = d.text('zeichen'), gleich = d['gleich'] != false, gut = d.text('gut');

  final String zeichen, gut;
  final bool gleich;
}

/// Was gerade geschehen ist, damit man es hört.
enum Lupending { liegt, fragt, gefunden, gewoehnlich, falsch, daneben, gelesen, fertig }

enum Lupenphase { sucht, fragt, liest, fertig }

/// Zwei Blätter unter einer Doppellupe. Man schiebt links und rechts denselben Buchstaben in die Mitte, dann fügen sich zwei Hälften zu einem.
/// Dann sagt man, ob sie von derselben Maschine oder Hand sind. Nur Buchstaben mit einem Fehler verraten etwas.
class DoppellupeSpiel extends ChangeNotifier {
  DoppellupeSpiel(this.szene) {
    blaetter = [for (final d in szene.liste('blaetter')) Lupenblatt(d)];
    paare = [for (final d in szene.liste('paare')) Lupenpaar(d)];
  }

  final Map<String, Object?> szene;
  late final List<Lupenblatt> blaetter;
  late final List<Lupenpaar> paare;

  /// Welcher Buchstabe links und rechts genau in der Mitte liegt.
  final hier = <int?>[null, null];

  /// Welche Paare schon stimmen, und mit welchen Buchstaben.
  final gefunden = <Lupenpaar, (int, int)>{};
  Lupenphase phase = Lupenphase.sucht;
  double seit = 0;
  int tipps = 0, fehler = 0;

  /// Die Zeile, die am Ende gelesen werden soll: Blatt, Zeile.
  late final (int, int)? stelle = () {
    final s = (szene['stelle'] as Map?)?.cast<String, Object?>();
    if (s == null) return null;
    final seite = s['blatt'] == 'rechts' ? 1 : 0;
    return (seite, blaetter[seite].zeilen.indexOf(s.text('zeile')));
  }();

  bool get geschafft => phase == Lupenphase.fertig;
  bool get fertig => geschafft && seit > 1.4;

  Lupenzeichen? zeichen(int seite) => hier[seite] == null ? null : blaetter[seite].zeichen[hier[seite]!];

  /// Diese Buchstaben gibt es auch auf dem anderen Blatt noch einmal, wenn hier schon einer liegt.
  Iterable<int> gleiche(int seite) {
    final z = zeichen(1 - seite);
    if (phase != Lupenphase.sucht || z == null || hier[seite] != null) return const [];
    return [for (final (i, x) in blaetter[seite].zeichen.indexed) if (x.z == z.z) i];
  }

  void _wird(Lupenphase p) {
    phase = p;
    seit = 0;
    notifyListeners();
  }

  /// Auf dem Blatt [seite] liegt jetzt der Buchstabe [n] in der Mitte, oder keiner.
  Lupending? lege(int seite, int? n) {
    if (phase != Lupenphase.sucht && phase != Lupenphase.fragt || hier[seite] == n) return null;
    hier[seite] = n;
    final a = zeichen(0), b = zeichen(1);
    if (n == null || a == null || b == null || a.z != b.z) {
      _wird(Lupenphase.sucht);
      return n == null ? null : Lupending.liegt;
    }
    _wird(Lupenphase.fragt);
    return Lupending.fragt;
  }

  /// Sind die beiden gleich?
  Lupending? antworte(bool gleich) {
    if (phase != Lupenphase.fragt) return null;
    final a = zeichen(0)!, b = zeichen(1)!, stimmt = a.fehler == b.fehler;
    if (gleich != stimmt) {
      fehler++;
      notifyListeners();
      return Lupending.falsch;
    }
    final ganz = a.fehler.isEmpty && b.fehler.isEmpty;
    for (final p in paare) {
      if (ganz || gefunden.containsKey(p) || p.zeichen != a.z || p.gleich != stimmt) continue;
      gefunden[p] = (hier[0]!, hier[1]!);
      _wird(gefunden.length < paare.length
          ? Lupenphase.sucht
          : stelle == null
          ? Lupenphase.fertig
          : Lupenphase.liest);
      return geschafft ? Lupending.fertig : Lupending.gefunden;
    }
    _wird(Lupenphase.sucht);
    return Lupending.gewoehnlich;
  }

  /// Am Ende: Welche Zeile verrät es?
  Lupending? lies(int seite, int zeile) {
    if (phase != Lupenphase.liest) return null;
    if ((seite, zeile) != stelle) {
      fehler++;
      notifyListeners();
      return Lupending.daneben;
    }
    _wird(Lupenphase.fertig);
    return Lupending.gelesen;
  }

  void schritt(double dt) {
    seit += dt;
    if (geschafft && seit < 2) notifyListeners();
  }

  /// Zwei Buchstaben, an denen man das Paar [p] sieht.
  (int, int) _zeig(Lupenpaar p) {
    final l = blaetter[0].zeichen, r = blaetter[1].zeichen;
    for (final (i, a) in l.indexed) {
      if (a.z != p.zeichen) continue;
      for (final (k, b) in r.indexed) {
        if (b.z == a.z && (a.fehler == b.fehler) == p.gleich && (a.fehler.isNotEmpty || b.fehler.isNotEmpty)) return (i, k);
      }
    }
    return (0, 0);
  }

  /// Der Tipp schiebt erst das eine Blatt zurecht, dann das andere, dann antwortet er. `(seite, n)`: Dorthin soll das Blatt rutschen.
  ((int, int)?, Lupending?) tipp() {
    if (geschafft) return (null, null);
    tipps++;
    if (phase == Lupenphase.liest) return (null, lies(stelle!.$1, stelle!.$2));
    if (phase == Lupenphase.fragt) return (null, antworte(zeichen(0)!.fehler == zeichen(1)!.fehler));
    final (a, b) = _zeig(paare.firstWhere((p) => !gefunden.containsKey(p)));
    return (hier[0] != a ? (0, a) : (1, b), null);
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1);
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 0 ? 3 : (l <= 4 ? 2 : 1));
  }
}
