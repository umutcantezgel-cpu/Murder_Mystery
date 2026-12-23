import 'package:flutter/foundation.dart';
import 'package:mordakte_core/runden.dart' show AbendErgebnis;

import '../meta/progression.dart' show AbendUmstand;
import '../party/sitzung.dart';

/// Was vom beendeten Abend für die Belohnung bleibt. Es enthält keine Sitzung:
/// Die Abendseite räumt sie ab, bevor die Belohnungsseite öffnet.
class AbendAbschluss {
  const AbendAbschluss({required this.abendId, required this.ergebnis, this.punkte = 0, this.endeName = '', this.umstand = const AbendUmstand()});

  /// Stabile Kennung des Abends (Doppelbuchungssperre des Geräts).
  final String abendId;
  final AbendErgebnis ergebnis;

  /// Richtige Entscheidungen des Abends.
  final int punkte;

  /// Name des erreichten Endes (Untertitel der Belohnungsseite).
  final String endeName;

  /// Solo, online, langer Abend: zählt für die Erfolge.
  final AbendUmstand umstand;
}

/// Hält den laufenden Abend zwischen dem Assistenten (`/abend/neu`) und der
/// Abendseite (`/abend`). Der Assistent übergibt die eingerichtete Sitzung, die
/// Abendseite räumt sie am Ende wieder ab. Nach einem Neuladen der Seite ist der
/// Halter leer; `/abend` führt dann zurück in die Detektei.
class AbendHalter extends ChangeNotifier {
  PartySitzung? _sitzung;
  AbendAbschluss? _abschluss;
  bool _abbruchBestaetigt = false;
  bool _behaeltStand = false;

  /// Der laufende Abend, falls einer läuft.
  PartySitzung? get sitzung => _sitzung;
  bool get laeuft => _sitzung != null;

  /// Der Abbruch des laufenden Abends ist schon bestätigt; das Verlassen der
  /// Abendseite fragt dann nicht noch einmal.
  bool get abbruchBestaetigt => _abbruchBestaetigt;

  /// Der Abend wird nur unterbrochen („Später weiterspielen“): Sein Stand bleibt auf dem Gerät liegen.
  bool get behaeltStand => _behaeltStand;
  void bestaetigeAbbruch({bool behalten = false}) {
    _abbruchBestaetigt = true;
    _behaeltStand = behalten;
  }

  /// Der zuletzt beendete Abend, dessen Belohnung noch nicht abgeholt ist.
  AbendAbschluss? get abschluss => _abschluss;

  /// Merkt den beendeten Abend für die Belohnungsseite.
  void beende(AbendAbschluss a) {
    _abschluss = a;
    notifyListeners();
  }

  /// Die Belohnung ist abgeholt; die Belohnungsseite ist wieder gesperrt.
  void abschlussErledigt() {
    if (_abschluss == null) return;
    _abschluss = null;
    notifyListeners();
  }

  /// Übernimmt [s]; ein vorheriger Abend wird entsorgt.
  void uebernehmen(PartySitzung s) {
    final alt = _sitzung;
    _sitzung = s;
    _abschluss = null;
    _abbruchBestaetigt = false;
    _behaeltStand = false;
    if (alt != null && !identical(alt, s)) alt.dispose();
    notifyListeners();
  }

  /// Gibt [s] frei, falls sie noch der laufende Abend ist, und entsorgt sie.
  /// Meldet nichts weiter, weil der Aufruf beim Abbau der Abendseite geschieht.
  /// Eine Sitzung, die [uebernehmen] schon ersetzt hat, ist bereits entsorgt.
  void freigeben(PartySitzung s) {
    if (!identical(_sitzung, s)) return;
    _sitzung = null;
    _abbruchBestaetigt = false;
    _behaeltStand = false;
    s.dispose();
  }
}
