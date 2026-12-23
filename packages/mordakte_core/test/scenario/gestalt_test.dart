import 'package:mordakte_core/mordakte_core.dart';
import 'package:test/test.dart';

void main() {
  test('Namen führen zur passenden Gestalt', () {
    String? g(String typ, String name) => gestaltNach(typ: typ, id: name.toLowerCase().replaceAll(' ', '_'), name: name);
    expect(g('cabinet', 'Telefonzelle'), 'telefonzelle');
    expect(g('cabinet', 'Ölbild mit falschem Tresor'), 'gemaelde');
    expect(g('cabinet', 'Wandtresor'), 'tresor');
    expect(g('seat', 'Sitzbank'), isNull);
    expect(g('seat', 'Bank am Kamin'), 'party_bank');
    expect(g('tv', 'Kamera 2'), 'kamera');
    expect(g('tv', 'Fernseher'), isNull);
    expect(g('wardrobe', 'Schrank mit Mänteln'), 'kleiderschrank_offen');
    expect(g('fireplace', 'Kamin'), isNull);
    expect(g('crate', 'Bienenkasten'), 'bienenkasten');
    expect(g('party_brunnen', 'Alter Brunnen'), 'ziehbrunnen');
    expect(g('party_brunnen', 'Brunnen'), isNull);
  });

  test('Jede Gestalt aus den Akten hat eine Höhe', () {
    for (final e in gestaltHoehen.entries) {
      expect(e.value, inInclusiveRange(0, 3), reason: e.key);
    }
  });

  test('Die Gestalt ändert nie, ob ein Ding blockiert', () {
    final p = PropDef(type: 'cabinet', x: 1, y: 1, gestalt: 'sonnenliege');
    expect(p.spec.blocks, isTrue);
    expect(p.hoehe, gestaltHoehen['sonnenliege']);
  });
}
