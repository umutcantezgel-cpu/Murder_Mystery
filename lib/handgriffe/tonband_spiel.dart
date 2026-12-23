import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../klang/kapitelstimme.dart';
import '../stil/mappe/material.dart' show MaterialZufall;
import 'abdruck_spiel.dart' show samenAus;
import 'handgriff.dart';

/// Ein Stück Band: eine Pause, ein Satz, eine Pause. [uhr] ist die Zeit im Raum
/// der Aufnahme, zu der es beginnt. Die Wanduhr tickt dort jede volle Sekunde.
class Bandstueck {
  const Bandstueck({required this.wer, required this.name, required this.text, required this.vor, required this.dauer, required this.nach, required this.uhr, this.knackt = false, this.schnipsel});

  final String? wer;
  final String name, text;
  final double vor, dauer, nach, uhr;

  /// Eine Störung nach dem Satz, die nichts bedeutet.
  final bool knackt;

  /// Nummer des Schnipsels, wenn es keiner der festen Sätze ist.
  final int? schnipsel;

  double get laenge => vor + dauer + nach;
}

enum BandPhase { suchen, einsetzen, ganz, fertig }

/// Regeln am Tonbandgerät. Auf dem Band fehlt etwas: An jedem Schnitt kommt die
/// Wanduhr im Hintergrund aus dem Takt. Erst findet man die Schnitte, dann setzt
/// man, wenn es Schnipsel gibt, den richtigen ein. Dass er passt, hört man am
/// Sinn und am Takt.
class TonbandSpiel extends ChangeNotifier {
  /// [dauer] sagt, wie lange ein Satz dauert (die Aufnahme, sonst die Lesezeit).
  TonbandSpiel(this.szene, {Duration Function(String? wer, String text)? dauer}) {
    final wie = dauer ?? (_, t) => Kapitelstimme.lesezeit(t);
    final z = MaterialZufall(samenAus(szene.text('id', 'tonband')));
    final saetze = szene.liste('saetze'), alle = szene.liste('schnipsel');
    double lang(Map<String, Object?> s) => wie(s['wer'] as String?, s.text('text')).inMilliseconds / 1000;
    var uhr = z.zwischen(0.2, 0.8);
    for (final (i, s) in saetze.indexed) {
      final schnitt = i < saetze.length - 1 && s.ja('schnitt');
      final st = Bandstueck(
        wer: s['wer'] as String?,
        name: s.text('name'),
        text: s.text('text'),
        vor: i == 0 ? 1.4 : 0.35,
        dauer: lang(s),
        nach: math.max(schnitt ? 0.75 : 0.45, s.zahl('pause', 0.55)),
        uhr: uhr,
        knackt: s.ja('knackt'),
      );
      band.add(st);
      uhr += st.laenge;
      if (!schnitt) continue;
      final nr = schnitte.length, i0 = band.length;
      schnitte.add(i0);
      final passende = [
        for (final (k, x) in alle.indexed)
          if (x['nach'] is num && x.ganz('nach') == i) (k, x),
      ];
      // Was fehlt, ist nie genau so lang, dass die Uhr weitertickt, als wäre nichts.
      final bruch = 0.4 + 0.2 * z.naechste();
      if (passende.isEmpty) {
        uhr += 6 + bruch;
        loesung.add(null);
        continue;
      }
      final (k, x) = passende.first;
      final d = lang(x), rest = (bruch - (0.75 + d)) % 1;
      _teile[(nr, k)] = Bandstueck(wer: x['wer'] as String?, name: x.text('name'), text: x.text('text'), vor: 0.3, dauer: d, nach: 0.45 + rest, uhr: uhr, schnipsel: k);
      loesung.add(k);
      uhr += _teile[(nr, k)]!.laenge;
    }
    // Falsche Schnipsel stolpern an beiden Enden.
    for (var nr = 0; nr < schnitte.length; nr++) {
      final vorher = band[schnitte[nr] - 1], ende = vorher.uhr + vorher.laenge;
      for (final (k, x) in alle.indexed) {
        if (_teile.containsKey((nr, k))) continue;
        final d = lang(x);
        _teile[(nr, k)] = Bandstueck(wer: x['wer'] as String?, name: x.text('name'), text: x.text('text'), vor: 0.3, dauer: d, nach: 0.6, uhr: ende + 0.38 + 0.24 * z.naechste(), schnipsel: k);
      }
    }
    schnipsel = [for (var k = 0; k < alle.length; k++) k];
    stelle = 0;
  }

  final Map<String, Object?> szene;

  /// Das Band, wie es jetzt auf den Spulen liegt.
  final List<Bandstueck> band = [];

  /// Je Schnitt: Nummer des Stücks, vor dem etwas fehlt.
  final List<int> schnitte = [];

  /// Je Schnitt der Schnipsel, der hierher gehört, oder `null`, wenn er verloren ist.
  final List<int?> loesung = [];

  /// Schnipsel, die noch auf dem Tisch liegen.
  late final List<int> schnipsel;
  final Map<(int, int), Bandstueck> _teile = {};

  final Set<int> gefunden = {};
  final Set<int> eingesetzt = {};
  int fehler = 0, tipps = 0;
  BandPhase phase = BandPhase.suchen;

  /// Welcher Schnitt gerade gefüllt wird und welcher Schnipsel darin liegt.
  int offen = -1;
  int? probe;

  /// Bereich, auf den ein Tipp zeigt, in Sekunden.
  (double, double)? tippFeld;

  /// Wo das Band gerade über dem Tonkopf steht, in Sekunden.
  double stelle = 0;

  double get laenge => band.fold(0, (s, b) => s + b.laenge);

  /// Beginn des Stücks [nr] auf dem Band.
  double beginn(int nr) => band.take(nr).fold(0, (s, b) => s + b.laenge);

  /// Das Stück über dem Tonkopf und wie weit man darin ist.
  (int, double) get hier => _bei(stelle);

  (int, double) _bei(double t) {
    var ab = 0.0;
    for (final (i, b) in band.indexed) {
      if (t < ab + b.laenge || i == band.length - 1) return (i, t - ab);
      ab += b.laenge;
    }
    return (0, 0);
  }

  /// Alle Schläge der Wanduhr zwischen [von] und [bis] auf dem Band, `true` für Tick.
  List<(double, bool)> schlaege(double von, double bis) {
    final aus = <(double, bool)>[];
    var ab = 0.0;
    for (final b in band) {
      if (ab + b.laenge > von && ab < bis) {
        for (var s = b.uhr.ceil(); s < b.uhr + b.laenge; s++) {
          final t = ab + s - b.uhr;
          if (t >= von && t < bis) aus.add((t, s.isEven));
        }
      }
      ab += b.laenge;
    }
    return aus;
  }

  /// Störungen ohne Bedeutung, als Stellen auf dem Band.
  List<double> get stoerungen => [
        for (final (i, b) in band.indexed)
          if (b.knackt) beginn(i) + b.vor + b.dauer + b.nach * 0.5,
      ];

  double schnittstelle(int nr) => beginn(schnitte[nr]);

  /// Die falsche Lücke in den Schlägen rund um den Schnitt [nr].
  (double, double) luecke(int nr) {
    final s = schnittstelle(nr);
    final vor = schlaege(s - 2.5, s), nach = schlaege(s, s + 2.5);
    return (vor.isEmpty ? s - 1 : vor.last.$1, nach.isEmpty ? s + 1 : nach.first.$1);
  }

  void setze(double t) {
    stelle = t.clamp(0.0, laenge);
    notifyListeners();
  }

  /// Setzt eine Klebestelle an den Tonkopf. Wahr, wenn dort geschnitten wurde.
  bool markiere() {
    if (phase != BandPhase.suchen) return false;
    for (var nr = 0; nr < schnitte.length; nr++) {
      if (gefunden.contains(nr)) continue;
      final (von, bis) = luecke(nr);
      if (stelle < von - 0.3 || stelle > bis + 0.3) continue;
      gefunden.add(nr);
      tippFeld = null;
      stelle = schnittstelle(nr);
      if (gefunden.length == schnitte.length) _weiter();
      notifyListeners();
      return true;
    }
    fehler++;
    notifyListeners();
    return false;
  }

  void _weiter() {
    probe = null;
    offen = [for (var nr = 0; nr < schnitte.length; nr++) nr].firstWhere((nr) => loesung[nr] != null && !eingesetzt.contains(nr), orElse: () => -1);
    if (offen >= 0) {
      phase = BandPhase.einsetzen;
      stelle = schnittstelle(offen);
    } else {
      phase = eingesetzt.isEmpty ? BandPhase.fertig : BandPhase.ganz;
    }
  }

  /// Legt den Schnipsel [k] zur Probe in die Lücke; das Band steht kurz davor.
  void lege(int k) {
    if (phase != BandPhase.einsetzen || !schnipsel.contains(k)) return;
    _raeume();
    band.insert(schnitte[offen], _teile[(offen, k)]!);
    probe = k;
    for (var nr = offen + 1; nr < schnitte.length; nr++) {
      schnitte[nr]++;
    }
    tippFeld = null;
    stelle = math.max(0, beginn(schnitte[offen]) - 1.2);
    notifyListeners();
  }

  void _raeume() {
    if (probe == null) return;
    band.removeAt(schnitte[offen]);
    for (var nr = offen + 1; nr < schnitte.length; nr++) {
      schnitte[nr]--;
    }
    probe = null;
  }

  /// Klebt den Schnipsel fest. Wahr, wenn er hierher gehört.
  bool klebe() {
    final k = probe;
    if (phase != BandPhase.einsetzen || k == null) return false;
    if (loesung[offen] != k) {
      fehler++;
      _raeume();
      stelle = schnittstelle(offen);
      notifyListeners();
      return false;
    }
    schnipsel.remove(k);
    eingesetzt.add(offen);
    final ab = beginn(schnitte[offen]);
    // Das eingesetzte Stück gehört jetzt zum Band, der nächste Schnitt liegt dahinter.
    schnitte[offen]++;
    _weiter();
    if (phase == BandPhase.ganz) stelle = math.max(0, ab - 3.5);
    notifyListeners();
    return true;
  }

  /// Warum der Schnipsel [k] nicht passt, in Worten der Beschreibung.
  String warum(int k) => szene.liste('schnipsel')[k].text('warum');

  void hoerZuEnde() {
    phase = BandPhase.fertig;
    notifyListeners();
  }

  void tipp() {
    tipps++;
    if (phase == BandPhase.suchen) {
      final nr = [for (var n = 0; n < schnitte.length; n++) n].firstWhere((n) => !gefunden.contains(n));
      final s = schnittstelle(nr), weit = tipps > 2 ? 0.9 : 3.0, versatz = tipps > 2 ? 0 : (tipps.isOdd ? 1.2 : -0.8);
      tippFeld = (math.max(0, s - weit + versatz), math.min(laenge, s + weit + versatz));
    } else if (phase == BandPhase.einsetzen && loesung[offen] != null) {
      lege(loesung[offen]!);
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
        geschafft: phase == BandPhase.fertig,
        guete: phase != BandPhase.fertig ? 0 : (tipps == 0 && fehler < 2 ? 3 : (tipps + fehler < 5 ? 2 : 1)),
        gefunden: {if (phase == BandPhase.fertig && szene.text('id').isNotEmpty) szene.text('id')},
      );
}

/// Wie laut ein Satz an der Stelle [t] (0..1) ungefähr ist: Silben als Hügel,
/// zwischen Wörtern und nach Satzzeichen wird es still. Für den gezeichneten Ton
/// auf dem Band.
class Satzwelle {
  Satzwelle(String text) {
    final z = MaterialZufall(samenAus(text));
    for (final wort in text.split(RegExp(r'\s+'))) {
      final silben = math.max(1, RegExp('[aeiouyäöü]+', caseSensitive: false).allMatches(wort).length);
      for (var i = 0; i < silben; i++) {
        _huegel.add(0.55 + 0.45 * z.naechste());
      }
      _huegel.add(RegExp(r'[.,;:!?…]').hasMatch(wort) ? -1.6 : -0.35);
    }
    _summe = _huegel.fold(0, (s, h) => s + (h < 0 ? -h : 1));
  }

  final _huegel = <double>[];
  late final double _summe;

  double bei(double t) {
    if (t <= 0 || t >= 1) return 0;
    var x = t * _summe;
    for (final h in _huegel) {
      final b = h < 0 ? -h : 1.0;
      if (x < b) return h < 0 ? 0.03 : h * math.sin(math.pi * x / b);
      x -= b;
    }
    return 0;
  }
}
