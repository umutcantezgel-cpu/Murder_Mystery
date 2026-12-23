import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/tat_ton.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rueckblende, Uhrzeit;
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

import '../party_widgets/hilfe.dart' show partyDaten;

void main() {
  test('Die Rückblende klingt in jedem Pfad: Uhr, Knall, Stille mit Geräuschen, Licht und Turmuhr', () {
    expect(geraeuschNamen.keys, containsAll({'ticken', 'turmglocke', for (final g in tatGeraeusche.values) g.name}));
    final gesehen = <String>{};
    for (final pfad in ['ahmet', 'fatma', 'olli', 'can']) {
      final r = Rueckblende(partyDaten.kanon, pfad);
      final ereignisse = r.ablauf.matrix.ereignisse;
      gesehen.addAll(ereignisse.map((e) => e.id));
      final zeit = ValueNotifier<Uhrzeit?>(null);
      final ton = <String>[], dunkel = <bool>[];
      final t = TatTon(zeit, ereignisse,
          klinge: (name, {laut = 1, nach = Duration.zero, spuerbar = true}) => ton.add(name), dunkel: dunkel.add);
      void ablauf() {
        for (var u = r.schritte.first; u <= r.schritte.last; u = u.plus(1)) {
          zeit.value = u;
        }
      }

      ablauf();
      final knall = ton.indexOf('knall');
      expect(knall, greaterThan(20), reason: 'Bis zum Knall tickt die Uhr');
      expect(ton.sublist(knall), isNot(contains('ticken')), reason: 'Danach steht sie');
      expect(ton.sublist(knall).toSet().toList(), ['knall', 'tuer', if (pfad != 'can') 'schritt_stein', 'scheppern', 'knopf', 'licht', 'turmglocke'], reason: pfad);
      expect(dunkel, [true, false]);

      // „Noch einmal“ spielt alles von vorn.
      final einmal = ton.length;
      ablauf();
      expect(ton.length, 2 * einmal);

      // Mitten im Dunkeln verlassen: Die Musik kommt zurück.
      zeit.value = r.schritte.first;
      zeit.value = Uhrzeit.parse('23:58:20');
      t.dispose();
      expect(dunkel, [true, false, true, false, true, false]);
    }
    expect(gesehen, containsAll(tatGeraeusche.keys));
  });
}
