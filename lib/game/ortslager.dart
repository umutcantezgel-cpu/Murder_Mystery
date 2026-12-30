import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../stil/schonung.dart';
import 'scene/bildspeicher.dart';
import 'scene/static_scene.dart';

/// Hebt den zuletzt gezeigten Ort auf, solange ein Abend läuft: Vorgeschichte, Runde und Rückblende
/// zeigen dasselbe Haus, jede auf einer eigenen Seite. Ohne das Lager entstünden Böden, Wände und
/// Möbel jedes Mal neu, und im Browser wartete man jedes Mal einige Sekunden.
///
/// Der Browser hebt auch sonst den letzten Ort auf, bis ein anderer gebraucht wird: Wer aus der Altstadt kurz in die
/// Detektei geht oder ein Kapitel unterbricht, steht danach gleich wieder in seiner Welt.
abstract final class Ortslager {
  static int _offen = 0;
  static StaticScene? _ort;

  /// Orte, die gerade irgendwo zu sehen sind ([_abdruck]).
  static final Map<String, int> _gezeigt = {};

  static final _abdruecke = Expando<String>();

  /// Orte, die gerade eine Seite zeigt, und wie viele andere sie sich davon geliehen haben ([leihe]).
  static final Map<StaticScene, int> _draussen = Map.identity();

  /// Deren Seite ist schon fertig damit, aber noch leiht jemand.
  static final Set<StaticScene> _abzugeben = Set.identity();

  /// Ein Abend beginnt. Zu jedem Aufruf gehört ein [schliesse].
  static void oeffne() => _offen++;

  /// Liegt gerade ein Ort bereit (Tests)?
  @visibleForTesting
  static bool get belegt => _ort != null;

  static void schliesse() {
    if (--_offen > 0) return;
    _ort?.dispose();
    _ort = null;
  }

  /// Räumt den Ort, der gerade unsichtbar im Voraus entsteht (`Ortsvorbau`), für eine Seite, die etwas zeigen will.
  static void Function()? vorbau;

  /// Lohnt es sich, diesen Ort im Voraus zu bauen? Nicht, solange er bereitliegt oder irgendeine Seite einen Ort zeigt.
  static bool fehlt(ScenarioDef s) => _offen > 0 && _gezeigt.isEmpty && !_passt(s);

  /// Zeigt noch eine andere Seite diesen Ort? Dann ist er gleich zu haben.
  static bool gleichFrei(ScenarioDef s) => _offen > 0 && _gezeigt.containsKey(_abdruck(s)) && !_passt(s);

  /// Der fertige Ort zu [s], falls er hier liegt, sonst baut ihn [bauen]. Seine Schärfe darf von
  /// [aufloesung] ein wenig abweichen: Mal steht ein Kopf über der Karte, mal nicht.
  static StaticScene nimm(ScenarioDef s, double aufloesung, StaticScene Function() bauen) {
    final StaticScene ort;
    if (_passt(s) && (_ort!.bogenAufloesung / aufloesung - 1).abs() < 0.2) {
      ort = _ort!..scenario = s;
      _ort = null;
    } else {
      if (_offen == 0) {
        // Nie zwei Orte zugleich im Speicher.
        _ort?.dispose();
        _ort = null;
      }
      if (Schonung.an) {
        // Was der Browser dabei wegwirft, entsteht bei der Rückkehr wieder Schritt für Schritt statt auf einmal.
        final alles = Bildspeicher.raeume(behalte: _ort == null ? 1 / 3 : 2 / 3);
        if (!alles) _ort?.gezeichnet.clear();
      }
      ort = bauen();
    }
    _gezeigt.update(_abdruck(s), (n) => n + 1, ifAbsent: () => 1);
    _draussen[ort] = 0;
    return ort;
  }

  /// Den Ort, den die Seite darunter gerade zeigt, falls es derselbe ist wie [s]: Eine Aufgabe, die über einem Kapitel
  /// aufgeht, spielt im selben Haus. Ein zweites zu bauen dauerte im Browser sechs Sekunden und warf dafür das erste aus
  /// dem Speicher. Das Wetter darf ein anderes sein. Zu jedem geliehenen Ort gehört ein [bringe].
  static StaticScene? leihe(ScenarioDef s, double aufloesung) {
    for (final ort in _draussen.keys) {
      if (_abzugeben.contains(ort) || _abdruck(ort.scenario) != _abdruck(s) && _abdruck(ort.scenario) != _abdruck(s.ohneWetter())) continue;
      if ((ort.bogenAufloesung / aufloesung - 1).abs() >= 0.2) continue;
      _draussen[ort] = _draussen[ort]! + 1;
      return ort;
    }
    return null;
  }

  static void bringe(StaticScene ort) {
    ort.fremdeTueren = true;
    _draussen[ort] = _draussen[ort]! - 1;
    if (_draussen[ort] == 0 && _abzugeben.remove(ort)) gib(ort);
  }

  /// Eine Seite ist fertig mit [ort]. Ohne laufenden Abend wird er gleich weggeworfen, nur im Browser nicht.
  static void gib(StaticScene ort) {
    if ((_draussen[ort] ?? 0) > 0) {
      _abzugeben.add(ort);
      return;
    }
    _draussen.remove(ort);
    final wer = _abdruck(ort.scenario), n = (_gezeigt[wer] ?? 1) - 1;
    n > 0 ? _gezeigt[wer] = n : _gezeigt.remove(wer);
    if (_offen == 0 && !Schonung.an) return ort.dispose();
    _ort?.dispose();
    _ort = ort;
  }

  static bool _passt(ScenarioDef s) => _ort != null && _abdruck(_ort!.scenario) == _abdruck(s);

  /// Alles, was das Aussehen bestimmt. Suchstellen und Leute gehören nicht dazu: Der Rundgang und
  /// die Runde kennen verschiedene.
  static String _abdruck(ScenarioDef s) => _abdruecke[s] ??= [
    ...s.map.rows,
    for (final r in s.map.rooms) '${r.id} ${r.x} ${r.y} ${r.w} ${r.h} ${r.floor} ${r.lit} ${r.outdoor}',
    for (final p in s.map.props) '${p.type} ${p.x} ${p.y} ${p.color} ${p.gestalt}',
    for (final b in s.map.bauten) '${b.toJson()}',
    '${s.theme.palette} ${s.theme.weather} ${s.theme.lightning} ${s.theme.backdrop} ${s.theme.dayAmbient} ${s.theme.nightAmbient}',
  ].join('\n');
}
