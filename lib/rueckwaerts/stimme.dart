import '../klang/szenenstimmen.dart';
import 'aufgaben/telefon.dart';
import 'leute.dart';
import 'nacht.dart';
import 'schicht.dart';
import 'vorrat.dart';

/// Wer nachts redet: Oma in der Küche und am Funkgerät, wer im Haus aufwacht oder ans Telefon geht, und morgens die
/// Zeitung. Die Aufnahmen liegen in zwei Bändern (`werkstatt/stimme.py rueckwaerts`). Was es nicht gibt, bleibt Text.
class Nachtstimmen {
  Szenenstimmen? _band;
  Szenenstimmen get _da => _band ??= Szenenstimmen(const ['rueckwaerts', 'rueckwaerts_haus']);

  Object? _seite;
  int _spruch = 0;
  (Object, int)? _frage;
  String? _zuletzt;

  /// Liest eine Seite vor, sobald sie aufgeht, und zwar einmal.
  void seite(Object was, List<(String?, String)> Function() zeilen) {
    if (was == _seite) return;
    _seite = was;
    _zuletzt = null;
    _da.lies(zeilen());
  }

  void sagt(String wer, String text) => _da.sprich(wer, _zuletzt = text);

  /// Im Zimmer: Omas Funksprüche und, wer selbst am Hörer ist, die Fragen vom anderen Ende. In einer Runde redet Oma nicht
  /// mit, und das Telefon klingt dort, wo telefoniert wird.
  void zimmer(Schicht s, Nachttisch t, Auftrag a) {
    if (s.posten case final TelefonPosten p when p.spricht && !p.aufgabe.fertig) {
      final stelle = (p.aufgabe, p.aufgabe.nr);
      if (_frage != stelle) {
        _frage = stelle;
        final text = p.aufgabe.jetzt.frage, wirt = wirte.indexOf(a.gesicht);
        // Bei der Übung geht ans Telefon, wer diese Frage immer stellt.
        sagt([wirt, for (var i = 0; i < wirte.length; i++) i].map((i) => 'wirt$i').firstWhere((w) => _da.hat(w, text), orElse: () => 'wirt$wirt'), text);
        return;
      }
    }
    final spruch = s.spruch;
    if (spruch == null || spruch.nr == _spruch) return;
    _spruch = spruch.nr;
    if (t.leute[spruch.platz].$1 != Nachttisch.oma) return;
    // „Links! Links! Links!“ sagt sie einmal zu Ende.
    if (spruch.text == _zuletzt && _da.klingt('oma', spruch.text)) return;
    sagt('oma', spruch.text);
  }

  void still() {
    _seite = null;
    _band?.still();
  }

  void dispose() => _band?.dispose();
}
