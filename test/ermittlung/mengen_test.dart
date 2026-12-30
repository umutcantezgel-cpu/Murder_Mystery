// Viele Leute auf einmal: Sie sind da, solange der Text von ihnen erzählt, sitzen auf freien Stühlen und stehen niemandem
// im Weg, der einen Namen hat.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/mengen.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/scene/menge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Jede Menge gehört zu Ereignissen, die es gibt, und nie sind zwei zugleich da', () async {
    final alle = await Ermittlungen.verzeichnis();
    for (final MapEntry(key: id, value: gruppen) in mengen.entries) {
      final g = await alle.lade(id, mitgenommen: const {}), k = g.kapitel;
      final gibt = {for (final e in k.ereignisse) 'ereignis:${e.id}', for (final r in k.raetsel) 'raetsel:${r.id}'};
      for (final m in gruppen) {
        for (final w in m.wenn.expand((w) => w.split('|'))) {
          final merkmal = w.replaceFirst('!', '');
          if (merkmal.startsWith('wahl:')) {
            final [ereignis, antwort] = merkmal.substring(5).split('=');
            expect(k.ereignisse.firstWhere((e) => e.id == ereignis).wahl!.optionen.map((o) => o.id), contains(antwort), reason: id);
          } else {
            expect(gibt, contains(merkmal), reason: id);
          }
        }
      }
      // Die Geschichte einmal von vorn bis hinten.
      final da = <String>{};
      var gesehen = 0;
      for (final e in ['', ...gibt]) {
        da.add(e);
        final jetzt = [for (final m in gruppen) if (m.wenn.every((w) => w.split('|').any((t) => t.startsWith('!') ? !da.contains(t.substring(1)) : da.contains(t)))) m];
        expect(jetzt.length, lessThanOrEqualTo(1), reason: '$id nach $e');
        gesehen += jetzt.length;
      }
      expect(gesehen, greaterThan(0), reason: id);
    }
  });

  test('Sie sitzen auf freien Plätzen, stehen in Räumen oder draußen vor dem Haus und nie in einem Möbel', () async {
    final alle = await Ermittlungen.verzeichnis(), falsch = <String>[];
    for (final MapEntry(key: id, value: gruppen) in mengen.entries) {
      final g = await alle.lade(id, mitgenommen: const {});
      final s = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann'}, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
      final plan = karte.laufkarte, sitze = {for (final p in plan.props) if (p.type == 'chair' || p.gestalt == 'theatersitze' || p.gestalt == 'schul_tisch' || p.gestalt == 'klappstuhl') (p.x, p.y)}, fest = {for (final p in plan.props) (p.x, p.y)};
      final (links, oben, rechts, unten) = [
        for (var x = 0; x < plan.width; x++)
          for (var y = 0; y < plan.height; y++)
            if (plan.roomAt(x, y) != null) (x, y, x + 1, y + 1),
      ].reduce((a, b) => (math.min(a.$1, b.$1), math.min(a.$2, b.$2), math.max(a.$3, b.$3), math.max(a.$4, b.$4)));
      for (final m in gruppen.expand((m) => m.leute)) {
        final ort = (m.x.floor(), m.y.floor()), innen = m.x > links && m.y > oben && m.x < rechts && m.y < unten;
        if (!innen) continue;
        if (plan.roomAt(ort.$1, ort.$2) == null) {
          falsch.add('$id: ${m.x}/${m.y} steckt in einer Wand');
        } else if (sitze.contains(ort)) {
          if (m.lage == Lage.steht || m.lage == Lage.wunderkerze) falsch.add('$id: ${m.x}/${m.y} steht auf einem Stuhl');
        } else if (fest.contains(ort)) {
          falsch.add('$id: ${m.x}/${m.y} steckt in ${plan.props.where((p) => (p.x, p.y) == ort).firstOrNull?.gestalt}');
        }
      }
      await karte.dispose();
      s.dispose();
    }
    expect(falsch.toSet(), isEmpty);
  });

  test('Wo jemand mit Namen sitzt, bleibt der Platz frei, und die Liste bleibt dieselbe, bis andere kommen', () async {
    final g = await (await Ermittlungen.verzeichnis()).lade('geschichte_10', mitgenommen: const {});
    final s = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann'}, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
    expect(karte.menge, isEmpty);
    s.geschieht(g.kapitel.ereignisse.firstWhere((e) => e.id == 'abend10'));
    final leute = karte.menge;
    expect(leute.length, greaterThan(25));
    expect(identical(leute, karte.menge), isTrue);
    for (final n in karte.figurenAnsicht().npcs) {
      for (final m in leute) {
        expect((m.x - n.x).abs() < 0.6 && (m.y - n.y).abs() < 0.6, isFalse, reason: '${n.id} bei ${m.x}/${m.y}');
      }
    }
    await karte.dispose();
    s.dispose();
  });
}
