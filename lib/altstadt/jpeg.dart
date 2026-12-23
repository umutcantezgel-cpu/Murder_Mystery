import 'dart:math' as math;
import 'dart:typed_data';

/// Packt ein Bild als kleines JPEG (Baseline, ohne Unterabtastung). Das
/// Stadtalbum hebt viele Bilder im Spielstand auf, und Flutter selbst kann nur
/// PNG schreiben, das wäre etwa zehnmal so groß.
Uint8List alsJpeg(Uint8List rgba, int breite, int hoehe, {int guete = 70}) => _Jpeg(guete).packe(rgba, breite, hoehe);

class _Jpeg {
  _Jpeg(int guete) : _hell = _tafel(_grundHell, guete), _bunt = _tafel(_grundBunt, guete);

  final List<int> _hell, _bunt;
  final _aus = BytesBuilder(copy: false);
  int _puffer = 0, _anzahl = 0;

  static List<int> _tafel(List<int> grund, int guete) {
    final s = guete < 50 ? 5000 ~/ guete : 200 - guete * 2;
    return [for (final g in grund) ((g * s + 50) ~/ 100).clamp(1, 255)];
  }

  static final List<int> _zickzack = () {
    final z = <int>[];
    for (var s = 0; s < 15; s++) {
      for (var i = 0; i <= s; i++) {
        final (x, y) = s.isEven ? (i, s - i) : (s - i, i);
        if (x < 8 && y < 8) z.add(y * 8 + x);
      }
    }
    return z;
  }();

  static const _grundHell = [
    16, 11, 10, 16, 24, 40, 51, 61, 12, 12, 14, 19, 26, 58, 60, 55, 14, 13, 16, 24, 40, 57, 69, 56, 14, 17, 22, 29, 51, 87, 80, 62, //
    18, 22, 37, 56, 68, 109, 103, 77, 24, 35, 55, 64, 81, 104, 113, 92, 49, 64, 78, 87, 103, 121, 120, 101, 72, 92, 95, 98, 112, 100, 103, 99,
  ];
  static const _grundBunt = [
    17, 18, 24, 47, 99, 99, 99, 99, 18, 21, 26, 66, 99, 99, 99, 99, 24, 26, 56, 99, 99, 99, 99, 99, 47, 66, 99, 99, 99, 99, 99, 99, //
    99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99,
  ];

  // Huffman-Tafeln aus dem Anhang K der Norm.
  static const _dcHellZahl = [0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0], _dcBuntZahl = [0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0];
  static const _dcWerte = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
  static const _acHellZahl = [0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 0x7d], _acBuntZahl = [0, 2, 1, 2, 4, 4, 3, 4, 7, 5, 4, 4, 0, 1, 2, 0x77];
  static const _acHell = [
    0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06, 0x13, 0x51, 0x61, 0x07, 0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xa1, 0x08, 0x23, 0x42, 0xb1, 0xc1, 0x15, 0x52, 0xd1, 0xf0, //
    0x24, 0x33, 0x62, 0x72, 0x82, 0x09, 0x0a, 0x16, 0x17, 0x18, 0x19, 0x1a, 0x25, 0x26, 0x27, 0x28, 0x29, 0x2a, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49,
    0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6a, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7a, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89,
    0x8a, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3, 0xc4, 0xc5,
    0xc6, 0xc7, 0xc8, 0xc9, 0xca, 0xd2, 0xd3, 0xd4, 0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda, 0xe1, 0xe2, 0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9, 0xea, 0xf1, 0xf2, 0xf3, 0xf4, 0xf5, 0xf6, 0xf7, 0xf8,
    0xf9, 0xfa,
  ];
  static const _acBunt = [
    0x00, 0x01, 0x02, 0x03, 0x11, 0x04, 0x05, 0x21, 0x31, 0x06, 0x12, 0x41, 0x51, 0x07, 0x61, 0x71, 0x13, 0x22, 0x32, 0x81, 0x08, 0x14, 0x42, 0x91, 0xa1, 0xb1, 0xc1, 0x09, 0x23, 0x33, 0x52, 0xf0, //
    0x15, 0x62, 0x72, 0xd1, 0x0a, 0x16, 0x24, 0x34, 0xe1, 0x25, 0xf1, 0x17, 0x18, 0x19, 0x1a, 0x26, 0x27, 0x28, 0x29, 0x2a, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48,
    0x49, 0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6a, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7a, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87,
    0x88, 0x89, 0x8a, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3,
    0xc4, 0xc5, 0xc6, 0xc7, 0xc8, 0xc9, 0xca, 0xd2, 0xd3, 0xd4, 0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda, 0xe2, 0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9, 0xea, 0xf2, 0xf3, 0xf4, 0xf5, 0xf6, 0xf7, 0xf8,
    0xf9, 0xfa,
  ];

  /// Wert → (Zeichen, Länge).
  static List<(int, int)> _zeichen(List<int> zahl, List<int> werte) {
    final aus = List.filled(256, (0, 0));
    var code = 0, k = 0;
    for (var laenge = 1; laenge <= 16; laenge++) {
      for (var i = 0; i < zahl[laenge - 1]; i++) {
        aus[werte[k++]] = (code++, laenge);
      }
      code <<= 1;
    }
    return aus;
  }

  static final _dcH = _zeichen(_dcHellZahl, _dcWerte), _dcB = _zeichen(_dcBuntZahl, _dcWerte), _acH = _zeichen(_acHellZahl, _acHell), _acB = _zeichen(_acBuntZahl, _acBunt);
  static final _cos = [
    for (var u = 0; u < 8; u++) [for (var x = 0; x < 8; x++) (u == 0 ? math.sqrt1_2 : 1) / 2 * math.cos((2 * x + 1) * u * math.pi / 16)],
  ];

  void _wort(int w) => _aus
    ..addByte(w >> 8 & 255)
    ..addByte(w & 255);

  void _bits(int wert, int laenge) {
    for (var i = laenge - 1; i >= 0; i--) {
      _puffer = _puffer << 1 | (wert >> i & 1);
      if (++_anzahl == 8) {
        _aus.addByte(_puffer);
        if (_puffer == 255) _aus.addByte(0);
        _puffer = _anzahl = 0;
      }
    }
  }

  static int _laenge(int v) => v == 0 ? 0 : v.abs().bitLength;
  void _zahl(int v, int n) => _bits(v < 0 ? v + (1 << n) - 1 : v, n);

  int _block(Float64List b, List<int> tafel, int vorher, List<(int, int)> dc, List<(int, int)> ac) {
    final z = Float64List(64), aus = Float64List(64);
    for (var y = 0; y < 8; y++) {
      for (var u = 0; u < 8; u++) {
        var s = 0.0;
        for (var x = 0; x < 8; x++) {
          s += b[y * 8 + x] * _cos[u][x];
        }
        z[y * 8 + u] = s;
      }
    }
    for (var u = 0; u < 8; u++) {
      for (var v = 0; v < 8; v++) {
        var s = 0.0;
        for (var y = 0; y < 8; y++) {
          s += z[y * 8 + u] * _cos[v][y];
        }
        aus[v * 8 + u] = s;
      }
    }
    int wert(int i) => (aus[_zickzack[i]] / tafel[_zickzack[i]]).round();
    final gleich = wert(0), d = gleich - vorher, n = _laenge(d);
    _bits(dc[n].$1, dc[n].$2);
    _zahl(d, n);
    var leer = 0;
    for (var i = 1; i < 64; i++) {
      final v = wert(i);
      if (v == 0) {
        leer++;
        continue;
      }
      while (leer > 15) {
        _bits(ac[0xf0].$1, ac[0xf0].$2);
        leer -= 16;
      }
      final m = _laenge(v), c = ac[leer << 4 | m];
      _bits(c.$1, c.$2);
      _zahl(v, m);
      leer = 0;
    }
    if (leer > 0) _bits(ac[0].$1, ac[0].$2);
    return gleich;
  }

  Uint8List packe(Uint8List rgba, int breite, int hoehe) {
    _wort(0xffd8);
    _wort(0xffe0);
    _wort(16);
    _aus.add([0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]);
    for (final (nr, tafel) in [(0, _hell), (1, _bunt)]) {
      _wort(0xffdb);
      _wort(67);
      _aus.add([nr, for (final i in _zickzack) tafel[i]]);
    }
    _wort(0xffc0);
    _wort(17);
    _aus.addByte(8);
    _wort(hoehe);
    _wort(breite);
    _aus.add([3, 1, 0x11, 0, 2, 0x11, 1, 3, 0x11, 1]);
    for (final (nr, zahl, werte) in [(0, _dcHellZahl, _dcWerte), (0x10, _acHellZahl, _acHell), (1, _dcBuntZahl, _dcWerte), (0x11, _acBuntZahl, _acBunt)]) {
      _wort(0xffc4);
      _wort(19 + werte.length);
      _aus.add([nr, ...zahl, ...werte]);
    }
    _wort(0xffda);
    _wort(12);
    _aus.add([3, 1, 0, 2, 0x11, 3, 0x11, 0, 63, 0]);
    final y = Float64List(64), cb = Float64List(64), cr = Float64List(64);
    var dy = 0, db = 0, dr = 0;
    for (var by = 0; by < hoehe; by += 8) {
      for (var bx = 0; bx < breite; bx += 8) {
        for (var i = 0; i < 64; i++) {
          final int zeile = math.min(by + (i >> 3), hoehe - 1), spalte = math.min(bx + (i & 7), breite - 1);
          final p = (zeile * breite + spalte) * 4;
          final r = rgba[p], g = rgba[p + 1], b = rgba[p + 2];
          y[i] = 0.299 * r + 0.587 * g + 0.114 * b - 128;
          cb[i] = -0.168736 * r - 0.331264 * g + 0.5 * b;
          cr[i] = 0.5 * r - 0.418688 * g - 0.081312 * b;
        }
        dy = _block(y, _hell, dy, _dcH, _acH);
        db = _block(cb, _bunt, db, _dcB, _acB);
        dr = _block(cr, _bunt, dr, _dcB, _acB);
      }
    }
    if (_anzahl > 0) _bits(127, 8 - _anzahl);
    _wort(0xffd9);
    return _aus.takeBytes();
  }
}
