import 'schaerfe_stub.dart' if (dart.library.js_interop) 'schaerfe_web.dart';

/// Wiegt im Browser ab, wie scharf das Bild sein darf, damit es flüssig bleibt.
///
/// Gemessen wird nur, solange sich die Welt ohne Pause bewegt. Kommt der Rechner dabei nicht mit,
/// sinkt die Auflösung um eine Stufe. Hilft das nicht, liegt es nicht an den Bildpunkten: Dann
/// gilt wieder die alte Stufe, und dabei bleibt es.
class Bildwaage {
  Bildwaage({this.stelle = stelleSchaerfe, int? stufe}) : _stufe = stufe ?? schaerfeStufe();

  static final Bildwaage da = Bildwaage();

  /// So viele Sekunden Bewegung ergeben ein Urteil, und so viele zählen nach einem Wechsel nicht:
  /// Da entsteht erst alles neu.
  static const _dauer = 2.0, _setzen = 1.2;
  static const _letzte = 2;

  /// Unter gut dreißig Bildern in der Sekunde sieht man das Ruckeln. Bei weniger als sechzehn hilft
  /// ein kleiner Schritt nicht mehr.
  static const _zuLang = 0.031, _vielZuLang = 0.062;

  /// Stellt eine Stufe ein und sagt, ob sich die Auflösung dadurch geändert hat.
  final bool Function(int stufe) stelle;

  int _stufe;
  int get stufe => _stufe;

  final List<double> _zeiten = [];
  double? _davor;
  int _stufeDavor = 0;
  double _warte = _setzen, _summe = 0;
  bool _fest = false;

  /// Ein Bild mitten in einer Bewegung, [dt] Sekunden nach dem letzten.
  void bild(double dt) {
    if (_fest) return;
    if (_warte > 0) {
      _warte -= dt;
      return;
    }
    _zeiten.add(dt);
    _summe += dt;
    if (_summe < _dauer || _zeiten.length < 12) return;
    _zeiten.sort();
    final mitte = _zeiten[_zeiten.length ~/ 2];
    _zeiten.clear();
    _summe = 0;
    if (_davor case final davor? when mitte > davor * 0.9) {
      _fest = true;
      stelle(_stufe = _stufeDavor);
      return;
    }
    _davor = null;
    if (mitte < _zuLang) return;
    for (var s = mitte > _vielZuLang ? _letzte : _stufe + 1; s <= _letzte; s++) {
      if (!stelle(s)) continue;
      _davor = mitte;
      _stufeDavor = _stufe;
      _stufe = s;
      _warte = _setzen;
      return;
    }
    _fest = true;
  }
}
