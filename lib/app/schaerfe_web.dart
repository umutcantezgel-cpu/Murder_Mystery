import 'dart:js_interop';

/// Beides steht in `web/index.html`, denn die Auflösung gilt schon, bevor das Spiel geladen ist.
@JS('mordakteSchaerfe')
external JSFunction? get _schaerfe;

@JS('mordakteStufe')
external JSNumber? get _stufe;

bool stelleSchaerfe(int stufe) => (_schaerfe?.callAsFunction(null, stufe.toJS) as JSBoolean?)?.toDart ?? false;

int schaerfeStufe() => _stufe?.toDartInt ?? 0;
