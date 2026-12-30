import 'dart:js_interop';

/// Kommt mit `tool/zeichenteil.py` in den fertigen Bau. In `flutter run` gibt es sie nicht.
@JS('mordakteBilderRaeumen')
external JSFunction? get _raeumen;

/// Räumt bis auf den Teil [behalte] auf und nennt die Grenze in MB, die sonst gilt.
int raeumeBilder(double behalte) => (_raeumen?.callAsFunction(null, behalte.toJS) as JSNumber?)?.toDartInt ?? 0;
