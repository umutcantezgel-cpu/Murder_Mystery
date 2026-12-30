import 'package:mordakte_core/mordakte_core.dart';

import '../game/scene/delfinbecken.dart';

/// Was sich an einem Ort im Lauf der Geschichte ändert: Fliegt die Plane fort, liegt darunter das Becken.
/// Trägt jemand den Besen hinaus, hängt in seiner Ecke nur noch der Vorhang.
/// Der Raumplan der Akte bleibt, wie er ist, nur auf der Karte des Kapitels stehen andere Dinge.
class Umbau {
  const Umbau(this.id, {this.ab, this.weg = const {}, required this.feld, required Delfinbecken this.art, this.typ = 'becken', this.name, this.treibt = const [], this.dazu = const []}) : gestalt = null;

  /// Ein einzelnes Möbel sieht anders aus.
  const Umbau.moebel(this.id, {this.ab, required this.feld, required String this.gestalt, required this.typ, this.name})
      : art = null,
        weg = const {},
        treibt = const [],
        dazu = const [];

  final String id;

  /// Merkmal, ab dem es so aussieht; ohne Angabe von Anfang an. Gelten mehrere, zählt der letzte.
  final String? ab;

  /// Kacheln, deren Möbel verschwinden.
  final Set<(int, int)> weg;

  /// Wo es liegt: erste Kachel und Größe.
  final (int x, int y, int b, int l) feld;

  /// Aussehen im Feld `gestalt`.
  final Delfinbecken? art;
  final String? gestalt;
  final String typ;

  /// Wie es heißt, wenn man darauf zeigt (deutsch, englisch).
  final (String, String)? name;

  /// Was auf dem Wasser treibt (Name aus `Kleintiere`, Platz).
  final List<(String, double, double)> treibt;

  /// Möbel, die jemand anderswo hingestellt hat: Art, Kachel, Aussehen.
  final List<(String typ, int x, int y, String? gestalt)> dazu;

  Iterable<(int, int)> get kacheln sync* {
    final (x, y, b, l) = feld;
    for (var j = y; j < y + l; j++) {
      for (var i = x; i < x + b; i++) {
        yield (i, j);
      }
    }
  }

  /// Die Karte [m] mit dem Umbau darin.
  MapDef auf(MapDef m) {
    final fort = {...weg, ...kacheln};
    return m.mit(props: [
      for (final p in m.props) if (!fort.contains((p.x, p.y))) p,
      for (final (x, y) in kacheln) PropDef(type: typ, x: x, y: y, gestalt: gestalt ?? art!.gestalt),
      for (final (typ, x, y, gestalt) in dazu) PropDef(type: typ, x: x, y: y, gestalt: gestalt),
    ]);
  }
}

const _plane = {(17, 24)}, _feld = (17, 22, 2, 4), _name = ('Juttas Schwimmbecken', 'Jutta’s swimming pool');
const _zu = Umbau('plane', weg: _plane, feld: _feld, art: Delfinbecken.plane, typ: Delfinbecken.typZu);
const _offen = Umbau('becken', weg: _plane, feld: _feld, art: Delfinbecken.offen, name: _name, treibt: [('badeente', 18.45, 22.75), ('rosenblaetter', 17.75, 25.1)]);

/// Der Morgen nach dem Fest: Um die Festtafel stehen Stühle, für Rüdiger ein Hocker, und der am Kopfende bleibt leer.
const _fruehstueck = Umbau('fruehstueck', weg: {(17, 24), (17, 15)}, feld: _feld, art: Delfinbecken.offen, name: _name, treibt: [('badeente', 18.45, 22.75), ('rosenblaetter', 17.75, 25.1)], dazu: [
  ('chair', 15, 13, 'klappstuhl'),
  ('chair', 16, 12, 'klappstuhl'),
  ('chair', 17, 12, 'klappstuhl'),
  ('chair', 18, 12, 'klappstuhl'),
  ('chair', 16, 14, 'klappstuhl'),
  ('chair', 17, 14, 'klappstuhl'),
  ('chair', 18, 14, 'schemel'),
  ('chair', 19, 13, 'klappstuhl'),
]);
const _sturm = [('badeente', 18.4, 22.8), ('treibgut', 17.8, 23.6)];

const _besenecke = (26, 8, 1, 1);
const _besendame = Umbau.moebel('besendame', feld: _besenecke, gestalt: 'pal_besendame', typ: 'cabinet', name: ('Besen im Umhang', 'Broom in a cloak'));

/// Kapitel → was dort anders ist als im Plan der Akte.
const umbauten = <String, List<Umbau>>{
  'abendfrieden_01': [_zu],
  'abendfrieden_02': [_zu],
  'abendfrieden_03': [_zu, Umbau('sturm', ab: 'ereignis:e_leuchtet', weg: _plane, feld: _feld, art: Delfinbecken.halb, name: _name, treibt: _sturm)],
  'abendfrieden_04': [Umbau('sturm', weg: _plane, feld: _feld, art: Delfinbecken.halb, name: _name, treibt: _sturm)],
  'abendfrieden_05': [_offen],
  'abendfrieden_06': [_offen],
  'abendfrieden_07': [_fruehstueck],
  'abendfrieden_08': [Umbau('eis', feld: _feld, art: Delfinbecken.eis)],
  'maskenball_03': [_besendame],
  'maskenball_04': [_besendame, Umbau.moebel('besen_fort', ab: 'ereignis:e_besen', feld: _besenecke, gestalt: 'pal_vorhang', typ: 'cabinet', name: ('Vorhang', 'Curtain'))],
  'maskenball_05': [Umbau.moebel('vorhang', feld: _besenecke, gestalt: 'pal_vorhang', typ: 'cabinet', name: ('Vorhang', 'Curtain'))],
};

/// Was im Kapitel [id] gerade gilt.
Umbau? umbauIn(String id, bool Function(String merkmal) weiss) => umbauten[id]?.where((u) => u.ab == null || weiss(u.ab!)).lastOrNull;
