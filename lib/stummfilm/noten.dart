import 'dart:math' as math;

import '../ohrenzeuge/band.dart' show Satz;

/// Ein Ton im Notenblatt. [schlag] und [dauer] in Vierteln.
class Ton {
  const Ton(this.schlag, this.midi, this.dauer, [this.laut = 1]);
  final double schlag, dauer, laut;
  final int midi;
}

/// Ein Notenblatt für das Kinoklavier: die Melodie der rechten Hand und die
/// Begleitung, die mitläuft.
class Blatt {
  Blatt({required this.id, required this.titel, required this.von, required this.passt, required this.tempo, required this.takt, required this.rechts, required this.links, required this.laenge});

  final String id;
  final Satz titel;

  /// Komponist und Jahr, leer bei eigenen Stücken.
  final Satz von;

  /// Wofür es gut ist: `verfolgung`, `trauer` …
  final Set<String> passt;

  /// Viertel in der Minute.
  final double tempo;

  /// Viertel je Takt.
  final double takt;

  /// Melodie: Was zusammen erklingt, hat denselben Schlag.
  final List<Ton> rechts;
  final List<Ton> links;
  final double laenge;
}

const _stufen = {'c': 0, 'd': 2, 'e': 4, 'f': 5, 'g': 7, 'a': 9, 'b': 11};

int _midi(String note) {
  final m = RegExp(r'^([a-g])([#b]?)(\d)$').firstMatch(note);
  if (m == null) throw FormatException('Note: $note');
  return 12 * (int.parse(m[3]!) + 1) + _stufen[m[1]]! + (m[2] == '#' ? 1 : m[2] == 'b' ? -1 : 0);
}

/// Grundton (0 bis 11), Basston und die Stufen eines Akkords wie `F#m`, `G7`, `D/F#`.
({int bass, List<int> toene}) akkord(String name) {
  final m = RegExp(r'^([A-G])([#b]?)(m7|m|7|dim|)(?:/([A-G])([#b]?))?$').firstMatch(name);
  if (m == null) throw FormatException('Akkord: $name');
  int ton(String s, String v) => (_stufen[s.toLowerCase()]! + (v == '#' ? 1 : v == 'b' ? -1 : 0)) % 12;
  final g = ton(m[1]!, m[2]!);
  final stufen = switch (m[3]) { 'm' => const [0, 3, 7], 'm7' => const [0, 3, 7, 10], '7' => const [0, 4, 7, 10], 'dim' => const [0, 3, 6, 9], _ => const [0, 4, 7] };
  return (bass: m[4] == null ? g : ton(m[4]!, m[5] ?? ''), toene: [for (final s in stufen) (g + s) % 12]);
}

/// Der Ton mit der Stufe [t] in der Oktave ab [ab].
int _ab(int t, int ab) => ab + (t - ab) % 12;

/// Die linke Hand: ein Muster über [schlaege] Viertel mit dem Akkord [a].
Iterable<Ton> _begleitung(String muster, ({int bass, List<int> toene}) a, double ab, double n, double takt) sync* {
  final b = _ab(a.bass, 33), quint = _ab(a.toene[2], b + 1), griff = [for (final t in a.toene) _ab(t, 52)]..sort();
  Iterable<Ton> voll(double s, double d, double l) sync* {
    for (final t in griff) {
      yield Ton(ab + s, t, d, l);
    }
  }

  switch (muster) {
    case 'walzer':
      yield Ton(ab, b, 1.4, 0.8);
      yield* voll(1, 0.6, 0.36);
      yield* voll(2, 0.6, 0.32);
    case 'galopp':
      for (var s = 0.0; s < n; s++) {
        yield Ton(ab + s, s.toInt().isEven ? b : quint, 0.4, 0.75);
        yield* voll(s + 0.5, 0.3, 0.36);
      }
    case 'stride':
      for (var s = 0.0; s < n; s++) {
        yield Ton(ab + s, s.toInt().isEven ? b : quint, 0.45, 0.7);
        yield* voll(s + 0.5, 0.35, 0.36);
      }
    case 'marsch':
      for (var s = 0.0; s < n; s += 2) {
        yield Ton(ab + s, b, 0.8, 0.8);
        if (s + 1 < n) yield* voll(s + 1, 0.6, 0.42);
      }
    case 'schleich':
      for (var s = 0.0; s < n; s++) {
        yield Ton(ab + s, s.toInt().isEven ? b : quint, 0.3, 0.62);
      }
    case 'glocken':
      for (var s = 0.0; s < n; s++) {
        yield Ton(ab + s, b, 1.2, s == 0 ? 0.75 : 0.5);
        yield Ton(ab + s, s.toInt().isEven ? quint : _ab(a.toene[1], b + 8), 1.2, 0.42);
      }
    case 'halten' || 'orgel':
      yield Ton(ab, b, n, 0.72);
      yield Ton(ab, b + 12, n, muster == 'orgel' ? 0.6 : 0.4);
    case 'wiege':
      yield Ton(ab, b, 0.5, 0.6);
      yield Ton(ab + 0.25, quint, 0.5, 0.4);
      yield Ton(ab + 0.5, _ab(a.bass, b + 1), 0.8, 0.42);
    case 'wiege6':
      yield Ton(ab, b, 1.4, 0.62);
      yield Ton(ab + 0.5, quint, 1, 0.34);
      yield Ton(ab + 1, _ab(a.toene[1], quint), 1, 0.34);
      yield Ton(ab + 1.5, _ab(a.bass, b + 1), 1.2, 0.46);
      yield Ton(ab + 2, quint, 1, 0.34);
      yield Ton(ab + 2.5, _ab(a.toene[1], quint), 1, 0.34);
    case 'wiegenlied':
      yield Ton(ab, b, 1.8, 0.62);
      yield* voll(1, 1.4, 0.3);
    case 'gymno':
      yield Ton(ab, b, 2.8, 0.6);
      yield* voll(1, 1.9, 0.34);
    case 'harfe':
      final kette = [b, quint, _ab(a.bass, b + 1), _ab(a.toene[1], b + 13), griff.last, _ab(a.toene[1], b + 13), _ab(a.bass, b + 1), quint];
      for (var i = 0; i * 0.5 < n; i++) {
        yield Ton(ab + i * 0.5, kette[i % 8], 1, i == 0 ? 0.62 : 0.36);
      }
    case 'staccato':
      for (var s = 0.0; s < n; s++) {
        yield* voll(s, 0.25, 0.42);
        if (s == 0) yield Ton(ab, b, 0.4, 0.7);
      }
    case 'ritt':
      // Der Bass aus dem Erlkönig: hinauf und wieder hinunter.
      yield Ton(ab, b, 0.8, 0.8);
      final terz = (a.toene[1] - a.toene[0]) % 12;
      final leiter = [0, 2, terz, terz + 2, 7, 8, 7, terz, 0];
      for (var i = 0; i < leiter.length && n >= 4; i++) {
        final s = i < 6 ? 1 + i / 3 : 3.0 + (i - 6) * 0.33;
        yield Ton(ab + s, b + leiter[i], 0.4, 0.66);
      }
    case 'stampf':
      for (var s = 0.0; s < n; s += 2) {
        yield Ton(ab + s, b, 1.2, 0.95);
        yield Ton(ab + s, b + 12, 1.2, 0.5);
        if (s + 1 < n) yield* voll(s + 1, 0.4, 0.45);
        if (s + 1.5 < n) yield Ton(ab + s + 1.5, quint, 0.4, 0.55);
      }
    case 'tango':
      yield Ton(ab, b, 1, 0.8);
      yield* voll(1.5, 0.4, 0.42);
      yield Ton(ab + 2, quint, 0.8, 0.62);
      yield* voll(3, 0.6, 0.42);
      yield* voll(3.5, 0.3, 0.3);
    case 'tremolo':
      for (var i = 0; i * 0.25 < n; i++) {
        yield Ton(ab + i * 0.25, i.isEven ? b : b + 12, 0.3, i == 0 ? 0.75 : 0.34);
      }
    default:
      throw FormatException('Begleitung: $muster');
  }
}

/// Liest `noten.txt`: Blatt nach Blatt.
Map<String, Blatt> leseBlaetter(String text) {
  final alle = <String, Blatt>{};
  String? id;
  var titel = Satz.leer, von = Satz.leer;
  var passt = <String>{};
  var tempo = 100.0, takt = 4.0;
  var rechts = <Ton>[], links = <Ton>[];
  // Eine Länge gilt, bis eine andere dasteht, auch über den Taktstrich.
  var lr = 0.0, ll = 0.0, dauer = 1.0;

  void fertig() {
    final i = id;
    if (i == null) return;
    if ((lr - ll).abs() > 0.01) throw FormatException('$i: rechts $lr, links $ll Schläge');
    alle[i] = Blatt(id: i, titel: titel, von: von, passt: passt, tempo: tempo, takt: takt, rechts: rechts, links: links..sort((a, b) => a.schlag.compareTo(b.schlag)), laenge: lr);
  }

  for (final roh in text.split('\n')) {
    final zeile = roh.trim();
    if (zeile.isEmpty || zeile.startsWith('# ')) continue;
    final leer = zeile.indexOf(' '), wort = leer < 0 ? zeile : zeile.substring(0, leer), rest = leer < 0 ? '' : zeile.substring(leer + 1).trim();
    switch (wort) {
      case 'blatt':
        fertig();
        id = rest;
        titel = von = Satz.leer;
        passt = {};
        rechts = [];
        links = [];
        lr = ll = 0;
        dauer = 1;
      case 'titel':
        titel = satz(rest);
      case 'von':
        von = satz(rest.startsWith('um ') || !rest.contains(', um ') ? rest : '$rest // ${rest.replaceAll(', um ', ', about ')}');
      case 'passt':
        passt = rest.split(' ').toSet();
      case 'tempo':
        tempo = double.parse(rest);
      case 'takt':
        takt = double.parse(rest);
      case 'r':
        for (final t in rest.split('|')) {
          final ab = lr;
          for (final wort in t.trim().split(RegExp(r'\s+'))) {
            final s = wort.split('/');
            if (s.length > 1) {
              final punkt = s[1].endsWith('.'), wert = 4 / int.parse(punkt ? s[1].substring(0, s[1].length - 1) : s[1]);
              dauer = punkt ? wert * 1.5 : wert;
            }
            if (s[0] != '-') rechts.add(Ton(lr, _midi(s[0]), dauer));
            lr += dauer;
          }
          if ((lr - ab - takt).abs() > 0.01) throw FormatException('$id: Takt „${t.trim()}“ hat ${lr - ab} statt $takt Schläge');
          lr = ab + takt;
        }
      case 'l':
        final teile = rest.split('|').map((t) => t.trim()).toList();
        for (final t in teile.skip(1)) {
          final ak = t.split(' ');
          for (final (i, a) in ak.indexed) {
            final n = takt / ak.length;
            links.addAll(_begleitung(teile.first, akkord(a), ll + i * n, n, takt));
          }
          ll += takt;
        }
      default:
        throw FormatException('Noten: $zeile');
    }
  }
  fertig();
  return alle;
}

/// `Deutsch // English`; ohne Trenner gilt der Text für beide.
Satz satz(String text) {
  final t = text.split(' // ');
  return Satz(t.first.trim(), t.last.trim());
}

// --- Was die Finger tun ------------------------------------------------------------------------

/// Ein Anschlag: die Taste, die zu drücken ist, und was dabei erklingt.
class Griff {
  Griff(this.schlag, this.bahn, this.toene, {this.akzent, this.halten = 0});
  final double schlag;

  /// 0 ist ganz links.
  final int bahn;
  final List<Ton> toene;

  /// Kennung des Geräuschs, wenn hier im Film etwas geschieht.
  String? akzent;

  /// So lange (in Schlägen) bleibt die Taste unten: ein Wirbel.
  double halten;
}

/// Wie viele Tasten und wie dicht: 1 gemütlich (zwei Tasten), 2 richtig, 3 virtuos.
class Stufe {
  const Stufe(this.nr, this.bahnen, this.abstand);
  final int nr, bahnen;

  /// So viele Sekunden liegen im Notentempo mindestens zwischen zwei Anschlägen.
  final double abstand;

  static const alle = [Stufe(1, 2, 0.4), Stufe(2, 4, 0.27), Stufe(3, 4, 0.16)];
}

/// Verteilt die Melodie von [b] auf Anschläge: Was für [s] zu schnell käme, läuft von
/// selbst mit ([mit]).
({List<Griff> griffe, List<Ton> mit}) grade(Blatt b, Stufe s) {
  final je = 60 / b.tempo;
  // Das feinste Raster, das noch gemütlich zu treffen ist.
  final raster = [0.25, 1 / 3, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0, 4.0].firstWhere((r) => r * je >= s.abstand && (b.takt / r - (b.takt / r).round()).abs() < 0.01, orElse: () => b.takt);
  final schlaege = <double, List<Ton>>{};
  for (final t in b.rechts) {
    (schlaege[t.schlag] ??= []).add(t);
  }
  final wahl = <double>[], mit = <Ton>[];
  for (final e in schlaege.entries) {
    final n = e.key / raster;
    if ((n - n.round()).abs() < 0.02) {
      wahl.add(e.key);
    } else {
      mit.addAll([for (final t in e.value) Ton(t.schlag, t.midi, t.dauer, 0.85)]);
    }
  }
  // Die Taste folgt der Melodie: hoch ist rechts, gleich bleibt gleich.
  final hoehen = [for (final w in wahl) schlaege[w]!.last.midi];
  final liste = <Griff>[];
  var gleich = 0;
  for (final (i, w) in wahl.indexed) {
    final von = math.max(0, i - 4), bis = math.min(wahl.length, i + 5);
    final um = hoehen.sublist(von, bis).toSet().toList()..sort();
    final rang = um.indexOf(hoehen[i]);
    var bahn = um.length < 2 ? s.bahnen ~/ 2 : (rang * (s.bahnen - 1) / (um.length - 1)).round();
    if (liste.isNotEmpty && liste.last.bahn == bahn) {
      // Dieselbe Taste zu oft und zu schnell: wie ein Triller auf zwei Finger verteilen.
      gleich++;
      if (gleich >= 3 && (w - liste.last.schlag) * je < 0.36) {
        bahn = bahn == 0 ? 1 : bahn - 1;
        gleich = 0;
      }
    } else {
      gleich = 0;
    }
    liste.add(Griff(w, bahn, schlaege[w]!));
  }
  return (griffe: liste, mit: mit);
}
