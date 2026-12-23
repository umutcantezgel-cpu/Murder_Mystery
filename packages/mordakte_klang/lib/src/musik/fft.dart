import 'dart:math' as math;
import 'dart:typed_data';

/// Schnelle Fourier-Transformation (Radix 2, an Ort und Stelle).
class Fft {
  Fft(this.n) : _c = Float64List(n ~/ 2), _s = Float64List(n ~/ 2) {
    assert(n & (n - 1) == 0);
    for (var i = 0; i < n ~/ 2; i++) {
      _c[i] = math.cos(2 * math.pi * i / n);
      _s[i] = math.sin(2 * math.pi * i / n);
    }
  }
  final int n;
  final Float64List _c, _s;

  void vor(Float64List re, Float64List im) => _lauf(re, im, -1);

  void zurueck(Float64List re, Float64List im) {
    _lauf(re, im, 1);
    final k = 1 / n;
    for (var i = 0; i < n; i++) {
      re[i] *= k;
      im[i] *= k;
    }
  }

  void _lauf(Float64List re, Float64List im, int vorzeichen) {
    for (var i = 1, j = 0; i < n; i++) {
      var bit = n >> 1;
      for (; j & bit != 0; bit >>= 1) {
        j ^= bit;
      }
      j ^= bit;
      if (i < j) {
        final a = re[i];
        re[i] = re[j];
        re[j] = a;
        final b = im[i];
        im[i] = im[j];
        im[j] = b;
      }
    }
    for (var len = 2; len <= n; len <<= 1) {
      final h = len >> 1, schritt = n ~/ len;
      for (var i = 0; i < n; i += len) {
        for (var k = 0, w = 0; k < h; k++, w += schritt) {
          final c = _c[w], s = vorzeichen * _s[w];
          final p = i + k, q = p + h;
          final xr = re[q] * c - im[q] * s, xi = re[q] * s + im[q] * c;
          re[q] = re[p] - xr;
          im[q] = im[p] - xi;
          re[p] += xr;
          im[p] += xi;
        }
      }
    }
  }
}

int zweierpotenz(int n) {
  var p = 1;
  while (p < n) {
    p <<= 1;
  }
  return p;
}
