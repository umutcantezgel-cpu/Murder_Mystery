import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/stueck.dart';

/// Eine Hand am Tisch: macht auf jeden Einsatz das Richtige oder mit [fehler] etwas anderes.
/// `schritt` alle sechzig Millisekunden aufrufen.
class Spieler {
  Spieler(this.r, {this.fehler});
  final Regie r;

  /// Liefert, was statt des richtigen Dings genommen wird; `''` heißt: gar nichts tun.
  final String? Function(Einsatzzeile z)? fehler;

  Einsatzzeile? _bei;
  int _um = 0, _naechster = 0, _getan = 0;
  String? _haelt;
  bool _falsch = false;
  final Set<String> _laeuft = {};

  void schritt() {
    final z = r.einsatz, t = r.tisch;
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
        if (_getan++ == 0) druecke(z.antworten.keys.firstOrNull ?? r.folge.tisch.first, 60);
      case Einsatzart.mal:
        if (_getan++ < z.mal) druecke(z.ding, 240);
      case Einsatzart.an:
        _laeuft.add(z.ding);
        if (_getan++ == 0) druecke(z.ding, 60);
      case Einsatzart.aus:
        _laeuft.remove(z.ding);
        if (_getan++ == 0) druecke(z.ding, 700);
      case Einsatzart.halten:
        if (_getan++ == 0) druecke(z.ding, z.dauer.inMilliseconds + 60);
    }
  }
}
