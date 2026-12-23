/// Womit die App Töne macht. PC und Handy spielen über flutter_soloud. Der
/// Browser nimmt seine eigene Tonausgabe: Sie entpackt nicht in dem Faden, der
/// auch die Seite bedient, und gibt frei, was nicht mehr klingt.
library;

export 'package:flutter_soloud/flutter_soloud.dart' if (dart.library.js_interop) 'tonwerk_web.dart';
