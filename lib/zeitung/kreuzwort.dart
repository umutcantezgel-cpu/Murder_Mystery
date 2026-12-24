import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng;

/// Ein Wort mit seinem Hinweis, dazu die Schreibweise im Gitter (Großbuchstaben, AE statt Ä).
typedef Wortkarte = ({String gitter, String wort, String hinweis});

/// Ein Lösungswort und der Satz, der danach in der Zeitung steht.
typedef Loesungswort = ({String gitter, String wort, String satz});

/// Ein eingetragenes Wort: wo es anfängt, wohin es läuft und welche Nummer davor steht.
class Eintrag {
  const Eintrag({required this.karte, required this.x, required this.y, required this.quer, required this.nummer});
  final Wortkarte karte;
  final int x, y, nummer;
  final bool quer;

  int get laenge => karte.gitter.length;
}

/// Ein Kreuzworträtsel. Dieselbe Saat ergibt auf jedem Gerät dasselbe Gitter.
class Kreuzwort {
  Kreuzwort._(this.breite, this.hoehe, this.loesung, this.eintraege, this.schluss, this.schlussfelder);

  final int breite, hoehe;

  /// Der richtige Buchstabe je Kästchen, `null` für freies Papier.
  final List<String?> loesung;

  /// Erst alle waagerechten, dann alle senkrechten, jeweils nach Nummer.
  final List<Eintrag> eintraege;
  final Loesungswort schluss;

  /// Aus diesen Kästchen ergibt sich das Lösungswort, Buchstabe für Buchstabe.
  final List<int> schlussfelder;

  late final Map<int, int> nummern = {for (final e in eintraege) e.y * breite + e.x: e.nummer};
  late final List<List<int>> felder = [
    for (final e in eintraege) [for (var i = 0; i < e.laenge; i++) (e.quer ? e.x + i : e.x) + (e.quer ? e.y : e.y + i) * breite],
  ];

  /// Zu welchen Wörtern ein Kästchen gehört: höchstens ein waagerechtes und ein senkrechtes.
  late final Map<int, List<int>> woerterVon = {
    for (var f = 0; f < loesung.length; f++)
      if (loesung[f] != null) f: [for (var i = 0; i < felder.length; i++) if (felder[i].contains(f)) i],
  };

  int get kaestchen => woerterVon.length;

  /// So steht ein Wort im Gitter.
  static String gitterform(String wort) => wort.toUpperCase().replaceAll('Ä', 'AE').replaceAll('Ö', 'OE').replaceAll('Ü', 'UE').replaceAll('ß', 'SS').replaceAll('ẞ', 'SS');

  /// Baut mehrere Gitter und nimmt das dichteste. [schluesse] stehen in der Reihenfolge, in der sie dran sind: Der
  /// erste, dessen Buchstaben alle im Gitter liegen, wird das Lösungswort.
  static Kreuzwort baue(List<Wortkarte> woerter, List<Loesungswort> schluesse, int saat, {int breite = 9, int hoehe = 11, int versuche = 30}) {
    final r = Rng(saat);
    Kreuzwort? beste;
    var wert = -1;
    for (var v = 0; v < versuche || beste == null; v++) {
      final b = _Bau(breite, hoehe)..fuelle(r, woerter);
      if (b.wert + _wunschwort <= wert) continue;
      final k = b.fertig(r, schluesse);
      if (k == null) continue;
      final w = b.wert + (k.schluss == schluesse.first ? _wunschwort : 0);
      if (w <= wert) continue;
      beste = k;
      wert = w;
    }
    return beste;
  }
}

/// Um so viel darf ein Gitter dünner sein, wenn dafür das Lösungswort hineinpasst, das heute dran ist.
const _wunschwort = 9;

extension Mischen on Rng {
  /// Dieselben Dinge in zufälliger Reihenfolge.
  List<T> gemischt<T>(Iterable<T> dinge) {
    final l = [...dinge];
    shuffle(l);
    return l;
  }
}

class _Bau {
  _Bau(this.b, this.h) : gitter = List.filled(b * h, 0), _laeuft = List.filled(b * h, 0);
  final int b, h;
  final List<int> gitter;

  /// Je Kästchen: eins, wenn ein waagerechtes Wort hindurchläuft, zwei für ein senkrechtes, drei für beide.
  final List<int> _laeuft;
  final _liegt = <(Wortkarte, int x, int y, bool quer)>[];
  var _kreuzungen = 0;

  /// Viele Buchstaben, viele Kreuzungen und viele Wörter machen ein gutes Gitter.
  int get wert => gitter.where((c) => c != 0).length + (_kreuzungen + _liegt.length) * 3;

  void fuelle(Rng r, List<Wortkarte> woerter) {
    final stapel = r.gemischt(woerter);
    // Lange Wörter zuerst, sonst ist später kein Platz mehr für sie.
    final lang = [for (final w in stapel) if (w.gitter.length > 5) w], kurz = [for (final w in stapel) if (w.gitter.length <= 5) w];
    final passt = lang.where((w) => w.gitter.length <= b), laengstes = passt.fold(0, (n, w) => math.max(n, w.gitter.length));
    final erstes = passt.firstWhere((w) => w.gitter.length >= math.min(7, laengstes));
    _lege(erstes, (b - erstes.gitter.length) ~/ 2, h ~/ 2 - 2 + r.nextInt(4), true);
    lang.remove(erstes);
    for (final w in lang) {
      if (_liegt.length > 4) break;
      _versuche(w, r);
    }
    for (final w in kurz) {
      _versuche(w, r);
    }
    for (final w in _spaeter) {
      _nachtrag(w, r);
    }
  }

  void _versuche(Wortkarte w, Rng r) {
    var bester = 0, zahl = 0, bx = 0, by = 0, bq = true;
    final n = w.gitter.length;
    for (final quer in const [true, false]) {
      final xe = quer ? b - n : b - 1, ye = quer ? h - 1 : h - n;
      for (var y = 0; y <= ye; y++) {
        for (var x = 0; x <= xe; x++) {
          final k = _passt(w.gitter, x, y, quer);
          if (k == 0 || k < bester) continue;
          // Bei gleich vielen Kreuzungen entscheidet das Los.
          zahl = k > bester ? 1 : zahl + 1;
          if (k > bester || r.nextInt(zahl) == 0) (bester, bx, by, bq) = (k, x, y, quer);
        }
      }
    }
    // Eine einzige Kreuzung ist nur so lange gut genug, bis das Gerüst steht.
    if (bester > (_liegt.length < 6 ? 0 : 1)) {
      _lege(w, bx, by, bq);
    } else if (bester == 1 && n > 3) {
      _spaeter.add(w);
    }
  }

  final _spaeter = <Wortkarte>[];

  /// Wie viele Buchstaben ein Wort hier mit anderen teilt; null heißt: Es passt nicht.
  int _passt(String w, int x, int y, bool quer) {
    final s = quer ? 1 : b, start = y * b + x, n = w.length;
    if (quer ? x > 0 && gitter[start - 1] != 0 : y > 0 && gitter[start - b] != 0) return 0;
    final danach = start + n * s;
    if (quer ? x + n < b && gitter[danach] != 0 : y + n < h && gitter[danach] != 0) return 0;
    var k = 0;
    for (var i = 0; i < n; i++) {
      final f = start + i * s, da = gitter[f];
      if (da == w.codeUnitAt(i)) {
        // Kein Wort liegt längs in einem anderen.
        if (_laeuft[f] & (quer ? 1 : 2) != 0) return 0;
        k++;
      } else if (da != 0) {
        return 0;
      } else if (quer) {
        if (y > 0 && gitter[f - b] != 0 || y < h - 1 && gitter[f + b] != 0) return 0;
      } else {
        if (x > 0 && gitter[f - 1] != 0 || x < b - 1 && gitter[f + 1] != 0) return 0;
      }
    }
    return k;
  }

  void _lege(Wortkarte w, int x, int y, bool quer) {
    for (var i = 0; i < w.gitter.length; i++) {
      final f = quer ? y * b + x + i : (y + i) * b + x;
      if (gitter[f] != 0) _kreuzungen++;
      gitter[f] = w.gitter.codeUnitAt(i);
      _laeuft[f] |= quer ? 1 : 2;
    }
    _liegt.add((w, x, y, quer));
  }

  /// Schneidet leere Ränder ab, nummeriert und sucht ein Lösungswort. `null`, wenn keins hineinpasst.
  Kreuzwort? fertig(Rng r, List<Loesungswort> schluesse) {
    bool leer(Iterable<int> felder) => felder.every((f) => gitter[f] == 0);
    var links = 0, rechts = b - 1, oben = 0, unten = h - 1;
    while (leer([for (var y = 0; y < h; y++) y * b + links])) {
      links++;
    }
    while (leer([for (var y = 0; y < h; y++) y * b + rechts])) {
      rechts--;
    }
    while (leer([for (var x = 0; x < b; x++) oben * b + x])) {
      oben++;
    }
    while (leer([for (var x = 0; x < b; x++) unten * b + x])) {
      unten--;
    }
    final nb = rechts - links + 1, nh = unten - oben + 1;
    final loesung = [
      for (var y = 0; y < nh; y++)
        for (var x = 0; x < nb; x++)
          if (gitter[(y + oben) * b + x + links] case final c) c == 0 ? null : String.fromCharCode(c),
    ];
    final drin = {for (final (w, _, _, _) in _liegt) w.gitter};
    for (final s in schluesse) {
      if (drin.contains(s.gitter)) continue;
      final felder = _finde(s.gitter, loesung, r);
      if (felder == null) continue;
      final anfang = {for (final (_, x, y, _) in _liegt) (y - oben) * nb + x - links}.toList()..sort();
      final alle = [
        for (final (w, x, y, quer) in _liegt)
          Eintrag(karte: w, x: x - links, y: y - oben, quer: quer, nummer: anfang.indexOf((y - oben) * nb + x - links) + 1),
      ]..sort((a, c) => a.quer != c.quer ? (a.quer ? -1 : 1) : a.nummer.compareTo(c.nummer));
      return Kreuzwort._(nb, nh, loesung, alle, s, felder);
    }
    return null;
  }

  void _nachtrag(Wortkarte w, Rng r) {
    if (_liegt.length > 21 || _liegt.any((l) => identical(l.$1, w))) return;
    final n = w.gitter.length;
    for (final quer in r.chance(0.5) ? const [true, false] : const [false, true]) {
      for (var y = 0; y <= (quer ? h - 1 : h - n); y++) {
        for (var x = 0; x <= (quer ? b - n : b - 1); x++) {
          if (_passt(w.gitter, x, y, quer) > 0) return _lege(w, x, y, quer);
        }
      }
    }
  }

  /// Verteilt die Buchstaben des Lösungsworts auf verschiedene Kästchen.
  static List<int>? _finde(String wort, List<String?> loesung, Rng r) {
    final frei = r.gemischt([for (var i = 0; i < loesung.length; i++) if (loesung[i] != null) i]), felder = <int>[];
    for (final c in wort.split('')) {
      final i = frei.indexWhere((f) => loesung[f] == c);
      if (i < 0) return null;
      felder.add(frei.removeAt(i));
    }
    return felder;
  }
}
