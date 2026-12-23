import 'dart:js_interop';

/// Screen Wake Lock des Browsers (nur `dart:js_interop`, ohne Paket). Ältere
/// Browser kennen sie nicht; dann bleibt es beim Schlaf des Geräts.
@JS('navigator.wakeLock')
external _WakeLock? get _wakeLock;

extension type _WakeLock(JSObject _) implements JSObject {
  external JSPromise<_Sperre> request(String art);
}

extension type _Sperre(JSObject _) implements JSObject {
  external bool get released;
  external JSPromise<JSAny?> release();
}

_Sperre? _sperre;
bool _gewollt = false;
bool _fragt = false;

/// Wechselt jemand kurz den Tab, gibt der Browser die Sperre zurück; deshalb
/// fragt jeder Aufruf mit `true` sie bei Bedarf neu an.
void wachImBrowser(bool an) {
  _gewollt = an;
  if (an) {
    if (!_fragt && (_sperre?.released ?? true)) _anfragen();
  } else {
    _loslassen();
  }
}

Future<void> _anfragen() async {
  final w = _wakeLock;
  if (w == null) return;
  _fragt = true;
  try {
    _sperre = await w.request('screen').toDart;
    if (!_gewollt) _loslassen();
  } catch (_) {
    // Energiesparmodus oder Tab im Hintergrund: Der nächste Tipp versucht es wieder.
  } finally {
    _fragt = false;
  }
}

void _loslassen() {
  final s = _sperre;
  _sperre = null;
  if (s != null && !s.released) s.release().toDart.ignore();
}
