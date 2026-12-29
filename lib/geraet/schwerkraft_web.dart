import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;

/// Die Lage des Geräts im Browser (nur `dart:js_interop`, ohne Paket). Am PC kommt das Ereignis gar nicht oder leer.
@JS('window.addEventListener')
external void _hoere(String art, JSFunction wer);

@JS('window.removeEventListener')
external void _ueberhoere(String art, JSFunction wer);

@JS('DeviceOrientationEvent')
external JSObject? get _ereignisart;

@JS('screen.orientation')
external _Ausrichtung? get _ausrichtung;

extension type _Ausrichtung(JSObject _) implements JSObject {
  external num? get angle;
}

extension type _Lage(JSObject _) implements JSObject {
  external num? get beta;
  external num? get gamma;
}

JSFunction? _wer;

void schwerkraftAn(void Function(double x, double y, double z) neu) {
  schwerkraftAus();
  final f = _wer = ((_Lage lage) {
    final beta = lage.beta, gamma = lage.gamma;
    if (beta == null || gamma == null) return;
    // Die dritte Zeile der Drehmatrix aus der Norm (Z, X', Y''): „oben“, vom Gerät aus gesehen.
    final b = beta * math.pi / 180, g = gamma * math.pi / 180;
    final x = -math.cos(b) * math.sin(g), y = math.sin(b), z = math.cos(b) * math.cos(g);
    switch ((_ausrichtung?.angle ?? 0).round() % 360) {
      case 90:
        neu(-y, x, z);
      case 180:
        neu(-x, -y, z);
      case 270:
        neu(y, -x, z);
      default:
        neu(x, y, z);
    }
  }).toJS;
  _hoere('deviceorientation', f);
}

void schwerkraftAus() {
  if (_wer case final f?) _ueberhoere('deviceorientation', f);
  _wer = null;
}

/// Safari auf dem iPhone fragt die Person einmal; alle anderen kennen die Frage nicht.
Future<void> schwerkraftErlauben() async {
  final art = _ereignisart;
  if (art == null || !art.has('requestPermission')) return;
  try {
    await art.callMethod<JSPromise<JSAny?>>('requestPermission'.toJS).toDart;
  } catch (_) {
    // Abgelehnt: Dann wird getippt.
  }
}
