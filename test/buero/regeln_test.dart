// Dein Büro: Was darf wo stehen, was kostet es, und bleibt alles so, bis man wiederkommt?
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/buero/moebel.dart';
import 'package:mordakte/buero/stand.dart';

import 'hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Bueroprobe p;
  setUpAll(() async => p = await Bueroprobe.laden());

  Moebel m(String id) => p.katalog[id]!;

  test('Am ersten Tag steht alles, wie es im Haus steht, und jedes Möbel ist erreichbar', () {
    final b = p.buero();
    expect(b.unberuehrt, isTrue);
    expect(b.steht.length, greaterThan(40));
    for (final s in b.steht.where((s) => !s.moebel.fest)) {
      expect(b.einwand(s.moebel, s.x, s.y, ohne: s), isNull, reason: s.moebel.id);
    }
  });

  test('Vor eine Tür, auf die Straße und aufeinander passt nichts', () {
    final b = p.buero(), stuhl = m('dein_stuhl'), t = p.daten.kanon.graph.tueren['wohnungstuer']!.kacheln.first;
    expect(b.plan.einwand(stuhl, t.x, t.y + 1, const []), Einwand.tuer);
    expect(b.plan.einwand(stuhl, t.x, t.y, const []), Einwand.keinBoden);
    final ofen = b.steht.firstWhere((s) => s.moebel.id == 'kachelofen');
    expect(b.einwand(stuhl, ofen.x, ofen.y), Einwand.besetzt);
    final hof = b.steht.firstWhere((s) => s.moebel.id == 'kastanie');
    expect(b.plan.einwand(m('globus'), hof.x, hof.y, const []), Einwand.nurDrinnen);
    expect(b.plan.einwand(m('flieder'), ofen.x, ofen.y, const []), Einwand.nurDraussen);
  });

  test('Eine Wand aus Möbeln, hinter der eine Tür läge, geht nicht', () {
    final b = p.buero(), flur = p.daten.szenario.map.rooms.firstWhere((r) => r.id == 'vorzimmer');
    // Quer durch das leere Vorzimmer: spätestens das letzte Stück sperrt jemanden ein.
    final reihe = <Stueck>[];
    Einwand? letzter;
    for (var y = flur.y; y < flur.y + flur.h && letzter == null; y++) {
      final x = flur.x + flur.w ~/ 2;
      final e = b.plan.einwand(m('dein_stuhl'), x, y, reihe);
      e == null ? reihe.add(Stueck(m('dein_stuhl'), x, y)) : letzter = e;
    }
    expect(letzter, anyOf(Einwand.imWeg, Einwand.tuer));
  });

  test('Ein Teppich liegt unter dem, was auf ihm steht', () {
    final b = p.buero(), teppich = p.katalog.alle.values.firstWhere((x) => x.teppich && x.heim == null), sofa = b.steht.firstWhere((s) => s.moebel.id == 'sofa_buero');
    expect(b.stelle(teppich, sofa.x, sofa.y), isTrue);
    expect(b.an(sofa.x, sofa.y)!.moebel.id, 'sofa_buero');
    expect(b.an(sofa.x, sofa.y, teppich: true)!.moebel.id, teppich.id);
  });

  test('Kaufen kostet Sterne, wegräumen bringt sie zurück, Sachen des Hauses kommen ins Lager', () {
    final b = p.buero(sterne: 4), globus = m('globus'), vorher = b.uebrig;
    final (x, y) = b.plan.platzFuer(globus, b.steht)!;
    expect(b.stelle(globus, x, y), isTrue);
    expect(b.uebrig, vorher - globus.preis);
    b.raeumeWeg(b.an(x, y)!);
    expect(b.uebrig, vorher);
    final sessel = b.steht.firstWhere((s) => s.moebel.id == 'sessel_buero');
    b.raeumeWeg(sessel);
    expect(b.uebrig, vorher);
    expect(b.zuHaben(sessel.moebel), isTrue);
    expect(b.stelle(sessel.moebel, sessel.x, sessel.y), isTrue);
    expect(p.buero(sterne: 0).zuHaben(p.katalog.alle.values.firstWhere((x) => x.preis > Buero.startsterne)), isFalse);
  });

  test('Ein Andenken gibt es erst nach seinem Kapitel', () {
    final andenken = p.katalog.alle.values.firstWhere((x) => x.nach != null);
    expect(p.buero(geloest: (_) => false).zuHaben(andenken), isFalse);
    expect(p.buero(geloest: (k) => k == andenken.nach).zuHaben(andenken), isTrue);
  });

  test('Der Stand übersteht das Sichern und Laden', () {
    Map<String, Object?> stand = const {};
    final b = p.buero(sichern: (s) => stand = s), globus = m('globus');
    final (x, y) = b.plan.platzFuer(globus, b.steht)!;
    b.stelle(globus, x, y);
    b.raeumeWeg(b.steht.firstWhere((s) => s.moebel.id == 'gummibaum'));
    b.streiche(2);
    b.verlege(p.daten.szenario.map.rooms.firstWhere((r) => r.id == 'buero'), 'checker');
    b.schalte(b.steht.firstWhere((s) => s.moebel.leuchtet));
    b.war('einzug', 1);
    b.erfuellt('w_licht');
    final c = p.buero(stand: stand);
    expect(c.toJson(), b.toJson());
    expect(c.steht.any((s) => s.moebel.id == 'gummibaum'), isFalse);
    expect(c.uebrig, b.uebrig);
    c.wieAmAnfang();
    expect(c.unberuehrt, isTrue);
    expect(c.besucht, {'einzug': 1}, reason: 'das Gästebuch bleibt');
  });

  test('Ein Möbel, das es nicht mehr gibt, stört den Spielstand nicht', () {
    final b = p.buero(stand: {'steht': [['gibt_es_nicht', 5, 5], ['globus', 9, 4]]});
    expect(b.steht.any((s) => s.moebel.id == 'kachelofen'), isTrue);
    expect(b.steht.where((s) => s.moebel.id == 'globus').length, 1);
  });
}
