import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Packereignis { genommen, gedreht, klemmt, drin, nein, passtNicht, voll, deckel, zu, fertig }

/// Welche Felder ein Ding belegt, in jeder der vier Lagen.
class Packform {
  Packform(this.zeilen) : lagen = _drehe(zeilen);

  final List<String> zeilen;
  final List<List<math.Point<int>>> lagen;

  int get groesse => lagen.first.length;

  /// Breite und Höhe in Lage [d].
  (int, int) mass(int d) => d.isEven ? (zeilen.first.length, zeilen.length) : (zeilen.length, zeilen.first.length);

  static List<List<math.Point<int>>> _drehe(List<String> z) {
    var f = [for (var y = 0; y < z.length; y++) for (var x = 0; x < z[y].length; x++) if (z[y][x] == '#') math.Point(x, y)];
    var h = z.length, b = z.first.length;
    final alle = <List<math.Point<int>>>[];
    for (var i = 0; i < 4; i++) {
      alle.add(f..sort((p, q) => p.y != q.y ? p.y - q.y : p.x - q.x));
      // Im Uhrzeigersinn: Was oben war, ist danach rechts.
      final hoch = h;
      f = [for (final p in f) math.Point(hoch - 1 - p.y, p.x)];
      (b, h) = (h, b);
    }
    return alle;
  }

  /// Lagen, die sich wirklich unterscheiden.
  late final List<int> verschieden = [
    for (var i = 0; i < 4; i++)
      if (![for (var j = 0; j < i; j++) j].any((j) => listEquals(lagen[i], lagen[j]))) i,
  ];

  static final alle = <String, Packform>{
    'hemd': Packform(const ['##.', '##.', '###']),
    'pullover': Packform(const ['##', '##', '##']),
    'hose': Packform(const ['####', '##..']),
    'stiefel': Packform(const ['#.', '#.', '##']),
    'stiefel2': Packform(const ['.#', '.#', '##']),
    'schirm': Packform(const ['####', '...#']),
    'hut': Packform(const ['.#.', '###']),
    'tuch': Packform(const ['##', '##']),
    'buch': Packform(const ['##', '##']),
    'pudding': Packform(const ['##', '##']),
    'rechnung': Packform(const ['##', '##']),
    'zahnbuerste': Packform(const ['###']),
    'taschenlampe': Packform(const ['###']),
    'floete': Packform(const ['####']),
    'kamm': Packform(const ['##']),
    'soldat': Packform(const ['#', '#']),
    'flasche': Packform(const ['#', '#']),
    'teekanne': Packform(const ['##.', '###']),
    'kopfhoerer': Packform(const ['###', '#.#']),
    'ukulele': Packform(const ['##..', '####']),
    'schal': Packform(const ['##.', '.##']),
    'leuchter': Packform(const ['###', '.#.', '.#.']),
    'teddy': Packform(const ['.#.', '###', '.#.']),
    'kaktus': Packform(const ['#.#', '###', '.#.']),
    'banane': Packform(const ['#.', '##']),
    'bumerang': Packform(const ['#..', '#..', '###']),
    'socken': Packform(const ['#']),
    'apfel': Packform(const ['#']),
    'wecker': Packform(const ['#']),
    'ente': Packform(const ['#']),
    'ball': Packform(const ['#']),
  };
}

/// Etwas, das in den Koffer soll. Oder gerade nicht.
class Packding {
  Packding(this.nr, this.was, {this.farbe, this.text = '', this.nein = false, this.dreh = 0}) : form = Packform.alle[was] ?? Packform.alle['ball']!, dreh0 = dreh;

  final int nr;
  final String was, text;
  final int? farbe;

  /// Jemand will nicht, dass es mitkommt.
  final bool nein;
  final Packform form;

  /// Wie oft es nach rechts gedreht liegt, am Anfang und jetzt.
  final int dreh0;
  int dreh;
  bool drin = false, gesagt = false;
  int x = 0, y = 0;

  bool get klein => form.groesse == 1;
  List<math.Point<int>> get felder => form.lagen[dreh];
}

typedef Packlage = ({int x, int y, int dreh});

/// Ein Koffer voller Kästchen, und lauter Dinge, die gerade so hineinpassen. Ist alles darin, muss noch der Deckel zu.
class PackSpiel extends ChangeNotifier {
  PackSpiel(this.szene) : breite = szene.ganz('breite', 6).clamp(3, 9), hoehe = szene.ganz('hoehe', 5).clamp(3, 8) {
    for (final t in szene.liste('dinge')) {
      for (var i = 0; i < math.max(1, t.ganz('zahl', 1)); i++) {
        final f = t.text('farbe');
        dinge.add(Packding(dinge.length, t.text('was', 'ball'), farbe: f.isEmpty ? null : 0xFF000000 | (int.tryParse(f, radix: 16) ?? 0), text: t.text('text'), nein: t.ja('nein'), dreh: t.ganz('dreh') % 4));
      }
    }
  }

  final Map<String, Object?> szene;
  final int breite, hoehe;
  final dinge = <Packding>[];

  /// So oft muss man auf den Deckel drücken.
  static const drueckt = 3;

  int tipps = 0, hilfe = 0, gedrueckt = 0;
  double seit = 0;
  bool geschafft = false, fertig = false;

  /// Was der Tipp gerade zeigt: dieses Ding gehört dorthin.
  (Packding, Packlage)? zeigt;
  Map<Packding, Packlage>? _loesung;

  Iterable<Packding> get noetig => dinge.where((d) => !d.nein);
  bool get voll => noetig.every((d) => d.drin);
  int get drin => noetig.where((d) => d.drin).length;

  List<Packding?> _belegt({Packding? ohne}) {
    final b = List<Packding?>.filled(breite * hoehe, null);
    for (final d in dinge) {
      if (!d.drin || d == ohne) continue;
      for (final f in d.felder) {
        b[(d.y + f.y) * breite + d.x + f.x] = d;
      }
    }
    return b;
  }

  bool _frei(List<Packding?> b, Packding d, int x, int y, int dreh) =>
      d.form.lagen[dreh].every((f) => x + f.x >= 0 && y + f.y >= 0 && x + f.x < breite && y + f.y < hoehe && b[(y + f.y) * breite + x + f.x] == null);

  bool passt(Packding d, int x, int y, int dreh) => _frei(_belegt(ohne: d), d, x, y, dreh);

  /// Wer auf dem Feld liegt.
  Packding? bei(int x, int y) => x < 0 || y < 0 || x >= breite || y >= hoehe ? null : _belegt()[y * breite + x];

  /// Der freie Platz, der [x], [y] am nächsten liegt, höchstens [weit] Felder entfernt.
  Packlage? platz(Packding d, double x, double y, int dreh, {double weit = 0.95}) {
    final b = _belegt(ohne: d);
    Packlage? bester;
    var nah = weit * weit;
    for (var j = 0; j < hoehe; j++) {
      for (var i = 0; i < breite; i++) {
        final e = (i - x) * (i - x) + (j - y) * (j - y);
        if (e < nah && _frei(b, d, i, j, dreh)) {
          nah = e;
          bester = (x: i, y: j, dreh: dreh);
        }
      }
    }
    return bester;
  }

  Packereignis nimm(Packding d) {
    d.drin = false;
    zeigt = null;
    notifyListeners();
    return Packereignis.genommen;
  }

  Packereignis lege(Packding d, Packlage? wo) {
    zeigt = null;
    notifyListeners();
    if (d.nein) return Packereignis.nein;
    if (wo == null) return Packereignis.passtNicht;
    d
      ..x = wo.x
      ..y = wo.y
      ..dreh = wo.dreh
      ..drin = true;
    return voll ? Packereignis.voll : Packereignis.drin;
  }

  /// Dreht ein Ding nach rechts. Im Koffer nur, wenn daneben Platz ist.
  Packereignis drehe(Packding d) {
    final neu = (d.dreh + 1) % 4;
    if (d.drin) {
      final (b, h) = d.form.mass(d.dreh);
      final (b2, h2) = d.form.mass(neu);
      final wo = platz(d, d.x + (b - b2) / 2, d.y + (h - h2) / 2, neu, weit: 1.2);
      if (wo == null) return Packereignis.klemmt;
      d
        ..x = wo.x
        ..y = wo.y;
    }
    d.dreh = neu;
    notifyListeners();
    return Packereignis.gedreht;
  }

  /// Etwas Kleines sucht sich selbst eine Lücke, am liebsten die engste.
  Packereignis hopse(Packding d) {
    final b = _belegt(ohne: d);
    Packlage? bester;
    var eng = -1;
    for (var y = 0; y < hoehe; y++) {
      for (var x = 0; x < breite; x++) {
        if (b[y * breite + x] != null) continue;
        var n = 0;
        for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          final i = x + dx, j = y + dy;
          if (i < 0 || j < 0 || i >= breite || j >= hoehe || b[j * breite + i] != null) n++;
        }
        if (n > eng) {
          eng = n;
          bester = (x: x, y: y, dreh: d.dreh);
        }
      }
    }
    return lege(d, bester);
  }

  /// Einmal auf den Deckel drücken.
  Packereignis? druecke() {
    if (!voll || geschafft) return null;
    gedrueckt++;
    notifyListeners();
    if (gedrueckt < drueckt) return Packereignis.deckel;
    geschafft = true;
    seit = 0;
    return Packereignis.zu;
  }

  void schritt(double dt, void Function(Packereignis was) melde) {
    if (!geschafft || fertig) return;
    seit += dt;
    if (seit > 1.9) {
      fertig = true;
      melde(Packereignis.fertig);
    }
  }

  /// Sucht Plätze für alles Große, um das herum, was in [fest] schon liegt. Kleines passt danach in jede Lücke. Findet sich nach [geduld] Versuchen
  /// nichts, gibt es auf, damit niemand auf einen Tipp warten muss.
  Map<Packding, Packlage>? loese({Iterable<Packding> fest = const [], int geduld = 12000}) {
    final n = breite * hoehe, b = Uint8List(n), ergebnis = <Packding, Packlage>{}, offen = <String, List<Packding>>{};
    for (final d in fest) {
      ergebnis[d] = (x: d.x, y: d.y, dreh: d.dreh);
      for (final f in d.felder) {
        b[(d.y + f.y) * breite + d.x + f.x] = 1;
      }
    }
    final rest = noetig.where((d) => !d.klein && !ergebnis.containsKey(d)).toList()..sort((p, q) => q.form.groesse - p.form.groesse);
    for (final d in rest) {
      (offen[d.was] ??= []).add(d);
    }
    var luecken = b.where((v) => v == 0).length - rest.fold(0, (n, d) => n + d.form.groesse), schritte = 0, viele = rest.length;
    if (luecken < noetig.where((d) => d.klein).length) return null;
    final wahl = [
      for (final z in offen.values)
        for (final l in z.first.form.verschieden) (z, l, z.first.form.lagen[l]),
    ];
    final winzig = rest.isEmpty ? 1 : rest.last.form.groesse, marke = Uint8List(n), stapel = <int>[];

    /// Zu kleine Ecken, in die nichts Großes mehr passt, müssen Lücken bleiben dürfen.
    bool aussichtslos() {
      marke.setAll(0, b);
      var tot = 0;
      for (var i = 0; i < n; i++) {
        if (marke[i] != 0) continue;
        var g = 0;
        marke[i] = 1;
        stapel.add(i);
        while (stapel.isNotEmpty) {
          final j = stapel.removeLast(), x = j % breite;
          g++;
          if (x > 0 && marke[j - 1] == 0) stapel.add(j - 1);
          if (x < breite - 1 && marke[j + 1] == 0) stapel.add(j + 1);
          if (j >= breite && marke[j - breite] == 0) stapel.add(j - breite);
          if (j + breite < n && marke[j + breite] == 0) stapel.add(j + breite);
          if (x > 0) marke[j - 1] = 1;
          if (x < breite - 1) marke[j + 1] = 1;
          if (j >= breite) marke[j - breite] = 1;
          if (j + breite < n) marke[j + breite] = 1;
        }
        if (g < winzig) tot += g;
      }
      return tot > luecken;
    }

    bool suche(int ab) {
      if (viele == 0) return true;
      if (++schritte > geduld || aussichtslos()) return false;
      var i = ab;
      while (i < n && b[i] != 0) {
        i++;
      }
      if (i == n) return false;
      final x = i % breite, y = i ~/ breite;
      for (final (z, l, f) in wahl) {
        if (z.isEmpty) continue;
        final x0 = x - f.first.x, y0 = y - f.first.y;
        if (!f.every((p) => x0 + p.x >= 0 && x0 + p.x < breite && y0 + p.y >= 0 && y0 + p.y < hoehe && b[(y0 + p.y) * breite + x0 + p.x] == 0)) continue;
        for (final p in f) {
          b[(y0 + p.y) * breite + x0 + p.x] = 1;
        }
        final d = z.removeLast();
        ergebnis[d] = (x: x0, y: y0, dreh: l);
        viele--;
        if (suche(i + 1)) return true;
        viele++;
        ergebnis.remove(d);
        z.add(d);
        for (final p in f) {
          b[(y0 + p.y) * breite + x0 + p.x] = 0;
        }
      }
      // Dieses Feld bleibt für etwas Kleines.
      if (luecken > 0) {
        luecken--;
        b[i] = 1;
        if (suche(i + 1)) return true;
        b[i] = 0;
        luecken++;
      }
      return false;
    }

    return suche(0) ? ergebnis : null;
  }

  /// Ein Weg, der sicher geht: der aus der Szene, sonst ein gesuchter.
  late final Map<Packding, Packlage>? weg = _vorgabe() ?? loese(geduld: 200000);

  bool _liegtRichtig(Packding d, Packlage l) => d.drin && d.x == l.x && d.y == l.y && listEquals(d.felder, d.form.lagen[l.dreh]);

  /// Erst ein Rat, dann ein Umriss im Koffer, dann legt der Tipp es selbst hinein.
  Packereignis? tipp() {
    if (geschafft) return null;
    tipps++;
    hilfe++;
    if (voll) return druecke();
    final gross = noetig.where((d) => !d.klein).toList();
    if (zeigt case (final d, final l)) {
      // Was im Weg liegt, kommt noch einmal heraus.
      for (final e in dinge) {
        if (e != d && e.drin && e.felder.any((f) => d.form.lagen[l.dreh].any((q) => q.x + l.x == f.x + e.x && q.y + l.y == f.y + e.y))) e.drin = false;
      }
      return lege(d, l);
    }
    if (gross.every((d) => d.drin)) {
      Packereignis? was;
      for (final d in noetig.where((d) => !d.drin).toList()) {
        was = hopse(d);
      }
      return was;
    }
    final liegt = gross.where((d) => d.drin), alt = _loesung;
    if (alt == null || !liegt.every((d) => _liegtRichtig(d, alt[d]!))) _loesung = loese(fest: liegt) ?? alt ?? weg;
    if (hilfe == 1 || _loesung == null) {
      notifyListeners();
      return null;
    }
    final d = gross.firstWhere((d) => !_liegtRichtig(d, _loesung![d]!), orElse: () => gross.first);
    zeigt = (d, _loesung![d]!);
    notifyListeners();
    return null;
  }

  /// Steht in der Szene dabei, wie alles passt, gilt das.
  Map<Packding, Packlage>? _vorgabe() {
    final r = <Packding, Packlage>{};
    for (final (i, t) in szene.liste('dinge').indexed) {
      if (t['wo'] case [final int x, final int y, final int d]) r[dinge[i]] = (x: x, y: y, dreh: d);
    }
    return noetig.where((d) => !d.klein).every(r.containsKey) ? r : null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (tipps > 2 ? 1 : 0) - (tipps > 8 ? 1 : 0)));

  /// Füllt einen Koffer lückenlos mit zufälligen Dingen, jedes höchstens einmal. [wuerfel] gibt eine Zahl unter n.
  /// Höchstens [kleine] Felder bleiben für Kleinkram.
  static List<({String was, int x, int y, int dreh})>? fuelle(int Function(int n) wuerfel, int breite, int hoehe, {required int kleine, required int ab, required Set<String> auswahl}) {
    final b = List<bool>.filled(breite * hoehe, false), r = <({String was, int x, int y, int dreh})>[], da = <String>{};
    var n = 0, uebrig = kleine;
    bool suche() {
      final i = b.indexOf(false);
      if (i < 0) return true;
      if (++n > 6000) return false;
      final x = i % breite, y = i ~/ breite, moeglich = <(String, int)>[];
      for (final MapEntry(key: k, value: f) in Packform.alle.entries) {
        if (f.groesse < ab || da.contains(k) || !auswahl.contains(k)) continue;
        for (final l in f.verschieden) {
          final p = f.lagen[l], x0 = x - p.first.x, y0 = y - p.first.y;
          if (p.every((q) => x0 + q.x >= 0 && x0 + q.x < breite && y0 + q.y >= 0 && y0 + q.y < hoehe && !b[(y0 + q.y) * breite + x0 + q.x])) moeglich.add((k, l));
        }
      }
      for (var j = moeglich.length - 1; j > 0; j--) {
        final k = wuerfel(j + 1), m = moeglich[j];
        moeglich[j] = moeglich[k];
        moeglich[k] = m;
      }
      for (final (k, l) in moeglich) {
        final p = Packform.alle[k]!.lagen[l], x0 = x - p.first.x, y0 = y - p.first.y;
        for (final q in p) {
          b[(y0 + q.y) * breite + x0 + q.x] = true;
        }
        da.add(k);
        r.add((was: k, x: x0, y: y0, dreh: l));
        if (suche()) return true;
        r.removeLast();
        da.remove(k);
        for (final q in p) {
          b[(y0 + q.y) * breite + x0 + q.x] = false;
        }
      }
      if (uebrig > 0) {
        uebrig--;
        b[i] = true;
        r.add((was: 'klein', x: x, y: y, dreh: 0));
        if (suche()) return true;
        r.removeLast();
        b[i] = false;
        uebrig++;
      }
      return false;
    }

    return suche() ? r : null;
  }
}
