import 'dart:convert';

import 'loeser.dart';
import 'nacht.dart';

/// Eine ganze Nacht als kurze Zeichenfolge: So passt sie in eine Adresse, und kein Server muss sie aufheben.
abstract final class Nachtcode {
  static const _fassung = 1;

  static String schreibe(Nacht n) {
    final b = _Schreiber()
      ..zahl(_fassung, 4)
      ..zahl(n.haus, 4)
      ..zahl(n.ding, 3)
      ..zahl(n.puppen, 3)
      ..zahl(n.dieb, 3)
      ..zahl(n.zeit, 2)
      ..zahl(n.wann.length - 1, 1)
      ..zahl(n.wann.length > 1 ? n.wann.firstWhere((t) => t != n.zeit) : 0, 2);
    for (final w in n.wege) {
      for (final r in w) {
        b.zahl(r, 3);
      }
    }
    b.zahl(n.saetze.length, 5);
    for (final s in n.saetze) {
      b
        ..zahl(s.art.index, 4)
        ..zahl(s.wer < 0 ? 7 : s.wer, 3)
        ..zahl(s.t, 2)
        ..zahl(s.a, 3)
        ..zahl(s.b, 3);
    }
    final bytes = b.fertig();
    return base64Url.encode([...bytes, _pruefzahl(bytes)]).replaceAll('=', '');
  }

  /// Liest eine Nacht und prüft sie: Was von außen kommt, muss ganz sein und genau eine Lösung haben.
  static Nacht? lies(String code, {required List<int> tueren, required List<int> dinge, required int puppen}) {
    try {
      final alle = base64Url.decode(base64Url.normalize(code.trim()));
      final bytes = alle.sublist(0, alle.length - 1);
      if (_pruefzahl(bytes) != alle.last) return null;
      final b = _Leser(bytes);
      if (b.zahl(4) != _fassung) return null;
      final haus = b.zahl(4), ding = b.zahl(3), viele = b.zahl(3), dieb = b.zahl(3), zeit = b.zahl(2);
      final zwei = b.zahl(1) == 1, andere = b.zahl(2);
      if (haus >= tueren.length || ding >= dinge[haus] || viele < 3 || viele > puppen || dieb >= viele || (zwei && andere == zeit)) return null;
      final wege = [for (var p = 0; p < viele; p++) [for (var t = 0; t < Haus.zeiten; t++) b.zahl(3)]];
      if (wege.any((w) => w.any((r) => r >= Haus.zimmer))) return null;
      final saetze = [
        for (var i = b.zahl(5); i > 0; i--)
          () {
            final art = Art.values[b.zahl(4)], wer = b.zahl(3);
            return Satz(wer == 7 ? -1 : wer, art, t: b.zahl(2), a: b.zahl(3), b: b.zahl(3));
          }(),
      ];
      if (!saetze.every((s) => _heil(s, viele))) return null;
      final wann = zwei ? ([zeit, andere]..sort()) : [zeit], ort = wege[dieb][zeit];
      if (verdaechtig(puppen: viele, tueren: tueren[haus], ort: ort, wann: wann, saetze: saetze) case [final einzig] when einzig == dieb) {
        return Nacht(haus: haus, tueren: tueren[haus], ding: ding, ort: ort, wann: wann, saetze: saetze, wege: wege, dieb: dieb, zeit: zeit);
      }
      return null;
    } on Object {
      return null;
    }
  }

  static bool _heil(Satz s, int puppen) {
    final zimmerA = s.a < Haus.zimmer;
    if (s.art.spur != (s.wer < 0) || s.wer >= puppen) return false;
    return switch (s.art) {
      Art.war || Art.nie || Art.leer || Art.kamAus || Art.gingNach => zimmerA,
      Art.mit => s.a < puppen && s.a != s.wer,
      Art.allein => true,
      Art.zahl => s.a <= puppen,
      Art.blieb => s.t < Haus.zeiten - 1,
      Art.sah => s.a < puppen && s.a != s.wer && s.b < Haus.zimmer,
      Art.tassen => zimmerA && s.b <= puppen,
      Art.zu => s.a < Haus.tueren.length,
    };
  }

  static int _pruefzahl(List<int> bytes) => bytes.fold(17, (h, b) => (h * 31 + b) % 251);
}

class _Schreiber {
  final _bits = <int>[];
  void zahl(int wert, int breite) {
    for (var i = breite - 1; i >= 0; i--) {
      _bits.add(wert >> i & 1);
    }
  }

  List<int> fertig() => [
        for (var i = 0; i < _bits.length; i += 8) [for (var j = i; j < i + 8; j++) j < _bits.length ? _bits[j] : 0].fold(0, (a, b) => a << 1 | b),
      ];
}

class _Leser {
  _Leser(this._bytes);
  final List<int> _bytes;
  int _an = 0;
  int zahl(int breite) {
    var aus = 0;
    for (var i = 0; i < breite; i++, _an++) {
      aus = aus << 1 | _bytes[_an ~/ 8] >> 7 - _an % 8 & 1;
    }
    return aus;
  }
}
