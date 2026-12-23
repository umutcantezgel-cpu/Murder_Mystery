import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  testWidgets('Auf dem Grundriss führt der zweite Tipp in den Raum, der Weg zeichnet sich vorher ein', (t) async {
    final graph = (await t.runAsync(() async => (await (await Ermittlungen.verzeichnis()).lade('ravensmoor_01', mitgenommen: const {})).daten))!.kanon.graph;
    final hier = graph.orte.values.first;
    final ziel = graph.raeume.values.firstWhere((r) => r.id != hier.raum && graph.orte.values.any((o) => o.raum == r.id));
    final gegangen = <String>[];
    await zeigeImThema(
      t,
      (_) => Scaffold(
        body: OrteFenster(
          raeume: [for (final r in graph.raeume.values) (id: r.id, name: r.anzeigename, hier: r.id == hier.raum, leute: const [], wege: const [], offen: false)],
          plan: (graph: graph, ich: (look: LookDef.fromJson(const {}), ort: Offset(hier.x, hier.y)), leute: const [], freunde: const []),
          onGeh: gegangen.add,
          onZu: () {},
        ),
      ),
      groesse: const Size(1600, 900),
    );
    Future<void> warte([int mal = 12]) async {
      for (var i = 0; i < mal; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    await warte();
    final feld = find.byKey(ValueKey('plan-${ziel.id}'));
    await t.tap(feld);
    await warte();
    expect(gegangen, isEmpty);
    await t.tap(feld);
    await t.pump(const Duration(milliseconds: 50));
    expect(gegangen, isEmpty);
    await warte(26);
    expect(gegangen, [ziel.id]);
  });
}
