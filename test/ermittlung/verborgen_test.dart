
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/handgriffe/tathergang_buehne.dart';

/// Ein Raum kann auf der Karte fehlen, bis etwas geschehen ist: Im Hafen liegt die Barkasse erst am Abend am Ponton.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Ein verborgener Raum fehlt auf der Karte und im Plan und ist nach dem Merkmal da', () async {
    final daten = await Ermittlungen.ort('hafen');
    final kapitel = Kapitel({
      'format': 'ermittlung/1', 'id': 'k', 'akte': 'hafen', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
      'start': 'hallenmitte',
      'verborgen': {'barkasse': ['m_da']},
      'stellen': [
        {'id': 's', 'ort': 'am_steuerrad', 'titel': 'Das Steuerrad', 'text': ['Ein Wollknoten.']},
      ],
    });
    final stand = ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {});
    final karte = ErmittlungsKarte(daten, stand, onZiel: ({stelle, person}) {});
    addTearDown(karte.dispose);
    final graph = daten.kanon.graph, ganz = graph.karte;
    final ohne = graph.ohne({'barkasse'});

    expect(karte.scenario!.map.rows, ohne.karte.rows, reason: 'Wo die Barkasse lag, ist nichts, und der Ponton hat dort wieder ein Geländer');
    expect(karte.scenario!.map.roomById, isNot(contains('barkasse')));
    expect(karte.scenario!.map.props.where((p) => graph.raumAn(p.x + 0.5, p.y + 0.5)?.id == 'barkasse'), isEmpty);
    expect(karte.scenario!.hotspotById, isEmpty);
    expect(karte.betretbar('barkasse'), isFalse);
    expect(karte.plan.raeume, isNot(contains('barkasse')));
    final vorher = karte.scenario!.id;

    stand.merke('m_da');
    expect(karte.scenario!.map.rows, ganz.rows);
    expect(karte.scenario!.hotspotById, contains('s'));
    expect(karte.betretbar('barkasse'), isTrue);
    expect(karte.plan.raeume, contains('barkasse'));
    expect(karte.scenario!.id, isNot(vorher), reason: 'Der Renderer baut nur bei einer neuen Kennung neu');
    expect(karte.ebenenSzenarien, containsAll([vorher, karte.scenario!.id]), reason: 'Er blendet um, statt neu anzufliegen');
  });

  test('Ein Möbel kann mitten im Kapitel verschwinden, und darunter kommt etwas zum Vorschein', () async {
    final daten = await Ermittlungen.ort('hafen_winter');
    final kapitel = Kapitel({
      'format': 'ermittlung/1', 'id': 'k', 'akte': 'hafen_winter', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
      'start': 'hallenmitte',
      'verborgen': {'kaibriefkasten': ['!m_nacht|m_gefunden']},
    });
    final stand = ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {});
    final karte = ErmittlungsKarte(daten, stand, onZiel: ({stelle, person}) {});
    addTearDown(karte.dispose);
    final kasten = daten.kanon.graph.einrichtung['kaibriefkasten']!;
    List<bool> dort() => [for (final p in karte.scenario!.map.props) if (p.x == kasten.x && p.y == kasten.y) p.spec.blocks];

    expect(dort(), unorderedEquals([true, false]));
    stand.merke('m_nacht');
    expect(dort(), [false], reason: 'Der Kasten ist fort, die Löcher sind da');
    expect(karte.plan.einrichtung, isNot(contains('kaibriefkasten')));
    stand.merke('m_gefunden');
    expect(dort(), hasLength(2));
  });

  test('Wer etwas auf dem See nachstellt, sieht dabei kein Ufer', () async {
    final daten = await Ermittlungen.ort('see');
    final buehne = TathergangBuehne(daten, plaetze: const {'liege': Offset(14.5, 19.5)}, tuer: const Offset(21.5, 20.5), ohne: const {'steg'});
    addTearDown(buehne.dispose);
    expect(buehne.scenario!.map.roomById, isNot(contains('steg')));
    expect(buehne.scenarios.keys.single, buehne.fallSzenarioId);
  });
}
