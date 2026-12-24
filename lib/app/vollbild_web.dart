import 'dart:js_interop';

/// Vollbild über den Browser (nur `dart:js_interop`, ohne Paket). iPhones kennen es nicht,
/// und wer das Spiel als App abgelegt hat, sieht ohnehin keine Leisten.
@JS('document')
external _Dokument get _dokument;

@JS('matchMedia')
external _Abfrage _medien(String frage);

@JS('navigator.keyboard')
external _Tastatur? get _tastatur;

extension type _Dokument(JSObject _) implements JSObject {
  external bool? get fullscreenEnabled;
  external JSObject? get fullscreenElement;
  external _Wurzel get documentElement;
  external JSPromise<JSAny?> exitFullscreen();
  external void addEventListener(String was, JSFunction dann);
}

extension type _Wurzel(JSObject _) implements JSObject {
  external JSPromise<JSAny?> requestFullscreen();
}

extension type _Abfrage(JSObject _) implements JSObject {
  external bool get matches;
}

extension type _Tastatur(JSObject _) implements JSObject {
  external JSPromise<JSAny?> lock(JSArray<JSString> tasten);
}

bool get vollbildMoeglich => (_dokument.fullscreenEnabled ?? false) && !_medien('(display-mode: standalone)').matches;

bool get vollbildAn => _dokument.fullscreenElement != null;

/// Nur kurz nach einem Klick oder Tastendruck erlaubt, sonst lehnt der Browser ab.
Future<void> vollbildImBrowser(bool an) async {
  if (an == vollbildAn) return;
  if (!an) {
    await _dokument.exitFullscreen().toDart;
    return;
  }
  await _dokument.documentElement.requestFullscreen().toDart;
  try {
    // Escape heißt im Spiel „zurück“. Wo der Browser es erlaubt, verlässt erst langes Drücken das Vollbild.
    await _tastatur?.lock(['Escape'.toJS].toJS).toDart;
  } catch (_) {}
}

void vollbildBeobachten(void Function(bool an) wechsel) => _dokument.addEventListener('fullscreenchange', (() => wechsel(vollbildAn)).toJS);
