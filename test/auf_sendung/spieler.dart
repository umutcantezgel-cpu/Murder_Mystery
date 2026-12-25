import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/stueck.dart';

/// Eine Hand am Tisch: macht auf jeden Einsatz das Richtige oder mit [fehler] etwas anderes.
/// `schritt` alle sechzig Millisekunden aufrufen.
class Spieler {
  Spieler(this.r, {this.fehler, this.meine, this.verschlagen});
  final Vorgang r;

  /// Wer nur einen Teil vom Tisch hat, lässt die Finger vom Rest; bei Einsätzen ohne Ding greift, wer das erste Ding der Folge hat.
  final List<String>? meine;

  /// Liefert, was statt des richtigen Dings genommen wird; `''` heißt: gar nichts tun.
  final String? Function(Einsatzzeile z)? fehler;

  /// Ob ein Takt diesmal danebengeht: Dann kommen alle Schläge gleich schnell.
  final bool Function(Einsatzzeile z)? verschlagen;

  Einsatzzeile? _bei;
  bool _gleich = false;
  int _um = 0, _naechster = 0, _getan = 0;
  String? _haelt;
  bool _falsch = false;
  final Set<String> _laeuft = {};

  String _frei(Einsatzzeile z) => z.antworten.keys.firstOrNull ?? r.folge.tisch.first;

  void schritt() {
    var z = r.einsatz;
    final t = r.tisch;
    if (z != null && !(meine?.contains(z.ding.isEmpty ? _frei(z) : z.ding) ?? true)) z = null;
    _um += 60;
    if (_haelt case final h? when z != _bei || _um >= _naechster) {
      t.auf(h);
      _haelt = null;
    }
    // Was in Gang bleiben soll, wieder anstoßen, bevor es ausläuft.
    for (final d in _laeuft) {
      if (t.kraft[d]!.value < 0.35 && _haelt == null) t.tippe(d);
    }
    if (z == null) {
      _bei = null;
      return;
    }
    if (z != _bei) {
      _bei = z;
      _um = 0;
      _getan = 0;
      _naechster = 180;
      _falsch = false;
      _gleich = z.takt.isNotEmpty && (verschlagen?.call(z) ?? false);
    }
    if (_um < _naechster || _haelt != null) return;
    void druecke(String d, int ms) {
      t.nieder(d);
      _haelt = d;
      _naechster = _um + ms;
    }

    if (!_falsch) {
      final d = fehler?.call(z);
      if (d == '') return;
      if (d != null) {
        _falsch = true;
        return druecke(d, 60);
      }
    }
    switch (z.art) {
      case Einsatzart.still:
        return;
      case Einsatzart.frei:
        if (_getan++ == 0) druecke(_frei(z), 60);
      case Einsatzart.mal:
        if (_getan++ < z.mal) druecke(z.ding, _gleich || _getan > z.takt.length ? 240 : z.takt[_getan - 1] * 100);
      case Einsatzart.an:
        _laeuft.add(z.ding);
        if (_getan++ == 0) druecke(z.ding, 60);
      case Einsatzart.aus:
        _laeuft.remove(z.ding);
        if (_getan++ == 0) druecke(z.ding, 700);
      case Einsatzart.halten:
        // Beide Hände voll: Was läuft, bekommt vorher noch einmal Schwung.
        if (_getan == 0) _laeuft.forEach(t.tippe);
        if (_getan++ == 0) druecke(z.ding, z.dauer.inMilliseconds + 60);
    }
  }
}
