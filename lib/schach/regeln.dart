import 'dart:typed_data';

/// Schach: Brett, Züge und Regeln. Reines Dart ohne Bild.
///
/// Felder sind Zahlen von 0 (a1) bis 63 (h8). Innen rechnet das Brett mit einem Rand von acht Spalten: Wer hinausläuft,
/// trifft ein Feld mit gesetztem Bit 0x88, und die Prüfung kostet fast nichts.

enum Figur { bauer, springer, laeufer, turm, dame, koenig }

/// Ein Zug, in eine Zahl gepackt: von, nach, Verwandlung.
extension type const Zug(int _z) {
  factory Zug.von(int von, int nach, [Figur? wird]) => Zug(von | nach << 6 | (wird == null ? 0 : wird.index) << 12);

  int get von => _z & 63;
  int get nach => _z >> 6 & 63;

  /// Worin sich ein Bauer verwandelt.
  Figur? get wird => _z >> 12 == 0 ? null : Figur.values[_z >> 12];
  int get zahl => _z;

  /// „e2e4“, „e7e8d“.
  String get text => '${feldname(von)}${feldname(nach)}${wird == null ? '' : 'bsltdk'[wird!.index]}';
}

String feldname(int feld) => '${'abcdefgh'[feld & 7]}${(feld >> 3) + 1}';
int feldVon(String name) => name.codeUnitAt(0) - 97 + (name.codeUnitAt(1) - 49) * 8;

enum Ausgang { laeuft, matt, patt, zuwenig, dreimal, lange }

class Brett {
  Brett() {
    const reihe = [4, 2, 3, 5, 6, 3, 2, 4];
    for (var i = 0; i < 8; i++) {
      _f[i] = reihe[i];
      _f[16 + i] = 1;
      _f[96 + i] = -1;
      _f[112 + i] = -reihe[i];
    }
    _merkeStellung();
  }

  Brett._leer();

  /// Liest den Anfang einer Stellung in der üblichen Kurzschrift (FEN).
  factory Brett.aus(String fen) {
    final b = Brett._leer(), t = fen.split(' ');
    var y = 7, x = 0;
    for (final z in t[0].split('')) {
      if (z == '/') {
        y--;
        x = 0;
      } else if (int.tryParse(z) case final n?) {
        x += n;
      } else {
        final art = 'pnbrqk'.indexOf(z.toLowerCase()) + 1, weiss = z != z.toLowerCase();
        b._f[y * 16 + x] = weiss ? art : -art;
        if (art == 6) b._koenig[weiss ? 0 : 1] = y * 16 + x;
        x++;
      }
    }
    b._zug = t.length > 1 && t[1] == 'b' ? -1 : 1;
    b._rochade = 0;
    for (final (i, z) in 'KQkq'.split('').indexed) {
      if (t.length > 2 && t[2].contains(z)) b._rochade |= 1 << i;
    }
    if (t.length > 3 && t[3] != '-') b._schlagfeld = _innen(feldVon(t[3]));
    if (t.length > 4) b._ruhig = int.parse(t[4]);
    b._merkeStellung();
    return b;
  }

  final Int8List _f = Int8List(128);
  final List<int> _koenig = [4, 116];
  int _zug = 1, _rochade = 15, _schlagfeld = -1, _ruhig = 0;

  /// Für jeden Zug fünf Zahlen, mit denen er zurückgeht.
  final List<int> _rueck = [];
  final List<Zug> verlauf = [];
  final List<String> _stellungen = [];

  static int _innen(int feld) => feld + (feld & ~7);
  static int _aussen(int i) => (i + (i & 7)) >> 1;

  /// Ist Weiß am Zug?
  bool get weiss => _zug > 0;
  int get zahlDerZuege => verlauf.length;

  Figur? figur(int feld) {
    final f = _f[_innen(feld)];
    return f == 0 ? null : Figur.values[f.abs() - 1];
  }

  bool istWeiss(int feld) => _f[_innen(feld)] > 0;
  bool leer(int feld) => _f[_innen(feld)] == 0;

  String get fen {
    final s = StringBuffer();
    for (var y = 7; y >= 0; y--) {
      var frei = 0;
      for (var x = 0; x < 8; x++) {
        final f = _f[y * 16 + x];
        if (f == 0) {
          frei++;
          continue;
        }
        if (frei > 0) s.write(frei);
        frei = 0;
        final z = 'pnbrqk'[f.abs() - 1];
        s.write(f > 0 ? z.toUpperCase() : z);
      }
      if (frei > 0) s.write(frei);
      if (y > 0) s.write('/');
    }
    final r = [for (var i = 0; i < 4; i++) if (_rochade & 1 << i != 0) 'KQkq'[i]].join();
    return '$s ${weiss ? 'w' : 'b'} ${r.isEmpty ? '-' : r} ${_schlagfeld < 0 ? '-' : feldname(_aussen(_schlagfeld))} $_ruhig';
  }

  static const _springer = [31, 33, 14, 18, -31, -33, -14, -18], _gerade = [1, -1, 16, -16], _schraeg = [15, 17, -15, -17];
  static const _alle = [1, -1, 16, -16, 15, 17, -15, -17];

  /// Greift die Seite [von] (1 Weiß, -1 Schwarz) das innere Feld [i] an?
  bool _bedroht(int i, int von) {
    for (final d in von > 0 ? const [-15, -17] : const [15, 17]) {
      final j = i + d;
      if (j & 0x88 == 0 && _f[j] == von) return true;
    }
    for (final d in _springer) {
      final j = i + d;
      if (j & 0x88 == 0 && _f[j] == 2 * von) return true;
    }
    for (final (richtungen, art) in const [(_gerade, 4), (_schraeg, 3)]) {
      for (final d in richtungen) {
        for (var j = i + d, n = 1; j & 0x88 == 0; j += d, n++) {
          final f = _f[j] * von;
          if (f == 0) continue;
          if (f == art || f == 5 || (n == 1 && f == 6)) return true;
          break;
        }
      }
    }
    return false;
  }

  bool get schach => _bedroht(_koenig[_zug > 0 ? 0 : 1], -_zug);

  /// Alle Züge, auch solche, nach denen der eigene König im Schach stünde. Mit [nurSchlag] nur, was schlägt oder verwandelt.
  void _roh(List<Zug> ziel, {bool nurSchlag = false}) {
    void zug(int a, int b, [int wird = 0]) => ziel.add(Zug(_aussen(a) | _aussen(b) << 6 | wird << 12));
    for (var i = 0; i < 128; i++) {
      if (i & 0x88 != 0) {
        i += 7;
        continue;
      }
      final f = _f[i] * _zug;
      if (f <= 0) continue;
      switch (f) {
        case 1:
          final v = 16 * _zug, letzte = i >> 4 == (_zug > 0 ? 6 : 1);
          void bauer(int j) {
            if (!letzte) return zug(i, j);
            for (final w in const [4, 1, 3, 2]) {
              zug(i, j, w);
            }
          }
          if ((!nurSchlag || letzte) && _f[i + v] == 0) {
            bauer(i + v);
            if (!nurSchlag && i >> 4 == (_zug > 0 ? 1 : 6) && _f[i + 2 * v] == 0) zug(i, i + 2 * v);
          }
          for (final d in const [-1, 1]) {
            final j = i + v + d;
            if (j & 0x88 == 0 && (_f[j] * _zug < 0 || j == _schlagfeld)) bauer(j);
          }
        case 2 || 6:
          for (final d in f == 2 ? _springer : _alle) {
            final j = i + d;
            if (j & 0x88 != 0) continue;
            final z = _f[j] * _zug;
            if (nurSchlag ? z < 0 : z <= 0) zug(i, j);
          }
          if (f == 6 && !nurSchlag) _rochiere(i, zug);
        default:
          for (final d in f == 4 ? _gerade : (f == 3 ? _schraeg : _alle)) {
            for (var j = i + d; j & 0x88 == 0; j += d) {
              final z = _f[j] * _zug;
              if (z > 0) break;
              if (z < 0 || !nurSchlag) zug(i, j);
              if (z < 0) break;
            }
          }
      }
    }
  }

  void _rochiere(int i, void Function(int, int) zug) {
    final k = _zug > 0 ? 1 : 4;
    if (_rochade & (k | k << 1) == 0 || _bedroht(i, -_zug)) return;
    if (_rochade & k != 0 && _f[i + 1] == 0 && _f[i + 2] == 0 && !_bedroht(i + 1, -_zug)) zug(i, i + 2);
    if (_rochade & k << 1 != 0 && _f[i - 1] == 0 && _f[i - 2] == 0 && _f[i - 3] == 0 && !_bedroht(i - 1, -_zug)) zug(i, i - 2);
  }

  /// Führt [z] aus. `false`, wenn der eigene König danach im Schach stünde; dann bleibt alles, wie es war.
  bool _tu(Zug z) {
    final a = _innen(z.von), b = _innen(z.nach), f = _f[a], art = f.abs();
    var geschlagen = _f[b], wo = b;
    if (art == 1 && b == _schlagfeld) {
      wo = b - 16 * _zug;
      geschlagen = _f[wo];
    }
    _rueck
      ..add(z.zahl | (geschlagen + 6) << 16)
      ..add(_rochade | (_schlagfeld + 1) << 4)
      ..add(_ruhig);
    _f[wo] = 0;
    _f[a] = 0;
    _f[b] = z.wird == null ? f : (z.wird!.index + 1) * _zug;
    _ruhig = art == 1 || geschlagen != 0 ? 0 : _ruhig + 1;
    _schlagfeld = art == 1 && (b - a).abs() == 32 ? (a + b) >> 1 : -1;
    if (art == 6) {
      _koenig[_zug > 0 ? 0 : 1] = b;
      if (b - a == 2) {
        _f[a + 1] = _f[a + 3];
        _f[a + 3] = 0;
      } else if (a - b == 2) {
        _f[a - 1] = _f[a - 4];
        _f[a - 4] = 0;
      }
    }
    if (_rochade != 0) _rochade &= ~(_recht(a) | _recht(b));
    _zug = -_zug;
    if (!_bedroht(_koenig[_zug > 0 ? 1 : 0], _zug)) return true;
    _zurueck();
    return false;
  }

  static int _recht(int i) => switch (i) { 0 => 2, 4 => 3, 7 => 1, 112 => 8, 116 => 12, 119 => 4, _ => 0 };

  void _zurueck() {
    _ruhig = _rueck.removeLast();
    final r = _rueck.removeLast(), w = _rueck.removeLast();
    _rochade = r & 15;
    _schlagfeld = (r >> 4) - 1;
    _zug = -_zug;
    final z = Zug(w & 0xffff), a = _innen(z.von), b = _innen(z.nach), geschlagen = (w >> 16) - 6;
    final f = z.wird == null ? _f[b] : _zug;
    _f[a] = f;
    _f[b] = 0;
    if (f.abs() == 1 && b == _schlagfeld) {
      _f[b - 16 * _zug] = geschlagen;
    } else {
      _f[b] = geschlagen;
    }
    if (f.abs() == 6) {
      _koenig[_zug > 0 ? 0 : 1] = a;
      if (b - a == 2) {
        _f[a + 3] = _f[a + 1];
        _f[a + 1] = 0;
      } else if (a - b == 2) {
        _f[a - 4] = _f[a - 1];
        _f[a - 1] = 0;
      }
    }
  }

  /// Die Figur auf [feld] als Zahl: 1 Bauer bis 6 König, Schwarz negativ, 0 leer.
  int roh(int feld) => _f[feld + (feld & ~7)];

  /// Alle Züge, Schlagzüge zuerst: wertvolle Beute und billige Jäger vorn. Ob der eigene König danach im Schach steht,
  /// zeigt erst [probiere].
  List<Zug> rohzuege({bool nurSchlag = false}) {
    final l = <Zug>[];
    _roh(l, nurSchlag: nurSchlag);
    int wert(Zug z) {
      final beute = _f[_innen(z.nach)].abs();
      return (beute == 0 ? 0 : beute * 16 - _f[_innen(z.von)].abs() + 32) + (z.wird == Figur.dame ? 90 : 0);
    }

    return l..sort((a, b) => wert(b) - wert(a));
  }

  /// Rechnet [was] nach dem Zug [z] und nimmt ihn wieder zurück. `null`, wenn der Zug nicht erlaubt ist.
  T? probiere<T>(Zug z, T Function() was) {
    if (!_tu(z)) return null;
    final w = was();
    _zurueck();
    return w;
  }

  /// Alle erlaubten Züge.
  List<Zug> zuege() {
    final roh = <Zug>[];
    _roh(roh);
    return [
      for (final z in roh)
        if (_geht(z)) z,
    ];
  }

  bool _geht(Zug z) {
    if (!_tu(z)) return false;
    _zurueck();
    return true;
  }

  void _merkeStellung() => _stellungen.add(fen.substring(0, fen.lastIndexOf(' ')));

  /// Macht einen erlaubten Zug in der laufenden Partie und sagt, was geschlagen wurde.
  Figur? ziehe(Zug z) {
    final geht = _tu(z);
    assert(geht, 'Kein erlaubter Zug: ${z.text}');
    if (!geht) return null;
    final g = (_rueck[_rueck.length - 3] >> 16) - 6;
    verlauf.add(z);
    _merkeStellung();
    return g == 0 ? null : Figur.values[g.abs() - 1];
  }

  /// Nimmt den letzten Zug der Partie zurück.
  void nimmZurueck() {
    _zurueck();
    verlauf.removeLast();
    _stellungen.removeLast();
  }

  Ausgang get ausgang {
    if (zuege().isEmpty) return schach ? Ausgang.matt : Ausgang.patt;
    if (_zuWenig) return Ausgang.zuwenig;
    if (_ruhig >= 100) return Ausgang.lange;
    if (_stellungen.where((s) => s == _stellungen.last).length >= 3) return Ausgang.dreimal;
    return Ausgang.laeuft;
  }

  /// Mit so wenig Holz setzt niemand mehr matt.
  bool get _zuWenig {
    var leichte = 0;
    for (var i = 0; i < 64; i++) {
      switch (_f[_innen(i)].abs()) {
        case 1 || 4 || 5:
          return false;
        case 2 || 3:
          leichte++;
      }
    }
    return leichte <= 1;
  }

  /// So viele verschiedene Zugfolgen der Länge [tiefe] gibt es. Damit prüft der Test alle Regeln auf einmal.
  int zaehle(int tiefe) {
    if (tiefe == 0) return 1;
    final roh = <Zug>[];
    _roh(roh);
    var n = 0;
    for (final z in roh) {
      if (!_tu(z)) continue;
      n += zaehle(tiefe - 1);
      _zurueck();
    }
    return n;
  }
}

/// Setzt matt in [zuege] eigenen Zügen? Liefert alle ersten Züge, die das erzwingen.
List<Zug> erzwingtMatt(Brett b, int zuege) {
  final gut = <Zug>[];
  for (final z in b.zuege()) {
    b._tu(z);
    if (_wehrlos(b, zuege)) gut.add(z);
    b._zurueck();
  }
  return gut;
}

/// Führt [z] immer noch in höchstens [zuege] eigenen Zügen zum Matt, was auch immer der Gegner tut?
bool fuehrtZumMatt(Brett b, Zug z, int zuege) => b.probiere(z, () => _wehrlos(b, zuege)) ?? false;

/// Der Gegner ist am Zug und wird in höchstens [zuege] - 1 weiteren Zügen matt.
bool _wehrlos(Brett b, int zuege) {
  final antworten = b.zuege();
  if (antworten.isEmpty) return b.schach;
  if (zuege <= 1) return false;
  for (final a in antworten) {
    b._tu(a);
    final matt = erzwingbar(b, zuege - 1);
    b._zurueck();
    if (!matt) return false;
  }
  return true;
}

bool erzwingbar(Brett b, int zuege) {
  for (final z in b.zuege()) {
    b._tu(z);
    final matt = _wehrlos(b, zuege);
    b._zurueck();
    if (matt) return true;
  }
  return false;
}
