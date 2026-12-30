// Ein Gast legt sein Gerät weg, bleibt aber verbunden: Der Gastgeber macht ohne ihn weiter,
// beim Lesen der Rollen, beim Stimmen und beim Würfeln. Niemand sitzt fest.
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';
import 'package:test/test.dart';

import '../party/kanon_hilfe.dart';

final _texte = Texte(kanon, Textsammlung.lade((p) => leseJson('$repoWurzel/content/party/schlosskeller/$p')));

Map<String, Object?> _map(Object? v) => (v as Map).cast<String, Object?>();
void _befehl(AbendRaum r, String id, String typ, [Map<String, Object?> d = const {}]) => r.nachricht(id, {'typ': typ, ...d});
Matcher _fehler(String code) => isA<PartyRaumFehler>().having((e) => e.code, 'code', code);

void main() {
  test('Ein ganzer Abend geht zu Ende, obwohl zwei Gäste nie etwas drücken', () {
    final innen = SchlosskellerRaum(
      raumCode: 'ABCD', kanon: kanon, texte: _texte, festerGastgeber: true,
      fallCode: FallCode.fuerPfad('ahmet', kanon.pfade), salz: 'pruefung-raumsalz-unabhaengig-vom-pfad',
    );
    final r = ProtokollRaum(innen);
    for (final id in ['wirt', 'a', 'b']) {
      expect(r.beitreten(id, id), isTrue);
      _befehl(r, id, 'bereit', {'wert': true});
    }
    expect(() => _befehl(r, 'wirt', 'vertreten'), throwsA(_fehler('not_started')));
    _befehl(r, 'wirt', 'start', {'rollen': 6});
    expect(innen.wartetAuf, ['a', 'b']);
    expect(() => _befehl(r, 'a', 'vertreten'), throwsA(_fehler('not_host')));
    _befehl(r, 'a', 'rollenGelesen');
    expect(innen.wartetAuf, ['b']);
    _befehl(r, 'wirt', 'vertreten');
    expect(innen.wartetAuf, isEmpty);
    expect(() => _befehl(r, 'wirt', 'vertreten'), throwsA(_fehler('invalid_phase')), reason: 'Es fehlt niemand mehr');

    final erm = Ermittlung(kanon);
    final gesehen = <String>{};
    for (var i = 0; i < 900 && r.zustandFuer('wirt')['phase'] != 'finale'; i++) {
      final s = r.zustandFuer('wirt');
      final zug = s['zug'] is Map ? _map(s['zug']) : null;
      if (innen.wartetAuf.isNotEmpty) {
        gesehen.add('${s['phase']}');
        _befehl(r, 'wirt', 'vertreten');
      } else if (zug != null) {
        switch (zug['phase']) {
          case 'aktion':
            _befehl(r, 'wirt', 'aktionFertig', {'aktion': zug['aktion']});
          case 'tischruf':
            _befehl(r, 'wirt', 'tischruf', {'ruf': 'umweg'});
          case 'fund':
            _befehl(r, 'wirt', 'fundGelesen');
        }
      } else if (s['entscheidung'] case final Map<Object?, Object?> e) {
        _befehl(r, 'wirt', 'wahl', {'option': erm.entscheidung(e['id'] as String).richtig['ahmet']!});
      } else if (s['phase'] == 'gespraeche') {
        var frei = _map(s['privat'])['befragungenFrei'] as int;
        for (final k in _map(s['privat'])['befragungen'] as List) {
          final karte = _map(k);
          if (karte['erledigt'] == true || (karte['pflicht'] != true && frei-- <= 0)) continue;
          if (karte['frage'] == null) _befehl(r, 'wirt', 'befragen', {'id': karte['id'], 'frage': 0});
          if (karte['mensch'] == true) _befehl(r, 'wirt', 'erledigt', {'id': karte['id']});
        }
        _befehl(r, 'wirt', 'weiter');
      } else {
        if (s['phase'] == 'anklage') _befehl(r, 'wirt', 'anklage', {'person': 'ahmet'});
        _befehl(r, 'wirt', 'weiter');
      }
    }
    expect(r.zustandFuer('wirt')['phase'], 'finale');
    expect(gesehen, {'entscheidungen', 'gruppenwahl'});
  });
}
