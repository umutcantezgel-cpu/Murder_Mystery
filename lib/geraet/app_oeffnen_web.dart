import 'dart:js_interop';

@JS('window.location.href')
external set _ort(String adresse);

/// Führt diese Seite zu [adresse]. Der Browser verlangt dafür einen Tipp, also ohne Umweg aus dem Knopf aufrufen.
void adresseOeffnen(String adresse) => _ort = adresse;
