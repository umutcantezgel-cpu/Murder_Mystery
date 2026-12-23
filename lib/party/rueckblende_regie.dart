import 'package:mordakte_core/mordakte_core.dart';

/// Wendepunkte der Tatnacht auf der Zeitleiste der Rückblende.
enum RueckblendeMoment { stromAus, schlag, stromAn }

/// Regie der Rückblende: Vor der Tat und danach läuft die Nacht im Zeitraffer,
/// vom Knall bis kurz nach dem Schlag in Zeitlupe und nah an den beiden
/// Hauptfiguren. Alle Zeiten sind Sekunden, [zeit] in der Tatnacht (ab dem
/// ersten Schritt), „echt“ vor dem Bildschirm.
///
/// Nur Darstellung: Was geschieht, steht allein in der Tatmatrix. Fehlen die
/// Wendepunkte, läuft alles gleichmäßig.
class RueckblendeRegie {
  RueckblendeRegie(this.rueckblende, {double zeitraffer = 25}) {
    final ereignisse = rueckblende.ablauf.matrix.ereignisse;
    double? sekunde(String id) {
      for (final e in ereignisse) {
        if (e.id == id) return _ab(e.t);
      }
      return null;
    }

    final knall = sekunde('ev_knall'), schlag = sekunde('ev_${rueckblende.pfad}_schlag'), strom = sekunde('ev_licht_an');
    momente = {
      RueckblendeMoment.stromAus: ?knall,
      RueckblendeMoment.schlag: ?schlag,
      RueckblendeMoment.stromAn: ?strom,
    };
    dauer = _ab(rueckblende.schritte.last);
    if (knall != null && schlag != null && knall < schlag && schlag + 8 < dauer) {
      _nahVon = knall - 6;
      _nahBis = schlag + 8;
      final ruhe = (strom ?? _nahBis! + 60) + 90;
      _abschnitte = [
        (von: 0, tempo: zeitraffer * 1.6),
        (von: _nahVon!, tempo: zeitraffer * 0.22),
        (von: _nahBis!, tempo: zeitraffer * 1.6),
        if (ruhe < dauer) (von: ruhe, tempo: zeitraffer * 2.6),
      ];
    } else {
      _abschnitte = [(von: 0, tempo: zeitraffer)];
    }
    gesamt = echtZu(dauer);
    for (final e in rueckblende.ablauf.matrix.plaene.entries) {
      for (final p in e.value) {
        if (p.sagt != null) _gesagt.add((person: e.key, zeit: _ab(p.t)));
      }
    }
  }

  final Rueckblende rueckblende;

  /// Länge der Tatnacht und der ganzen Vorführung.
  late final double dauer, gesamt;

  late final Map<RueckblendeMoment, double> momente;
  late final List<({double von, double tempo})> _abschnitte;
  double? _nahVon, _nahBis;
  final List<({String person, double zeit})> _gesagt = [];

  double _ab(Uhrzeit t) => t.minus(rueckblende.schritte.first).toDouble();

  /// Zeit der Tatnacht nach [echt] Sekunden Vorführung.
  double zeitZu(double echt) {
    var rest = echt;
    for (var i = 0; i < _abschnitte.length; i++) {
      final a = _abschnitte[i];
      final bis = i + 1 < _abschnitte.length ? _abschnitte[i + 1].von : dauer;
      final lang = (bis - a.von) / a.tempo;
      if (rest < lang) return a.von + rest * a.tempo;
      rest -= lang;
    }
    return dauer;
  }

  /// Umkehrung von [zeitZu].
  double echtZu(double zeit) {
    var echt = 0.0;
    for (var i = 0; i < _abschnitte.length; i++) {
      final a = _abschnitte[i];
      final bis = i + 1 < _abschnitte.length ? _abschnitte[i + 1].von : dauer;
      if (zeit <= a.von) break;
      echt += ((zeit < bis ? zeit : bis) - a.von) / a.tempo;
    }
    return echt;
  }

  /// Wie nah die Kamera kommt: 0 Übersicht, 1 ganz nah.
  double naehe(double zeit) {
    final von = _nahVon, bis = _nahBis;
    if (von == null || bis == null) return 0;
    double weich(double x) {
      final k = x.clamp(0.0, 1.0);
      return k * k * (3 - 2 * k);
    }

    return weich((zeit - (von - 40)) / 44) * (1 - weich((zeit - bis) / 70));
  }

  /// Echte Sekunden seit dem Moment [m], `null` davor oder ohne ihn.
  double? seit(RueckblendeMoment m, double zeit) {
    final t = momente[m];
    return t == null || zeit < t ? null : echtZu(zeit) - echtZu(t);
  }

  /// Wer in der Zeitlupe gerade etwas sagt (Kanon-Kennungen).
  Set<String> sprechende(double zeit) => naehe(zeit) < 0.9
      ? const {}
      : {
          for (final g in _gesagt)
            if (g.zeit <= zeit && echtZu(zeit) - echtZu(g.zeit) < 1.3) g.person,
        };
}
