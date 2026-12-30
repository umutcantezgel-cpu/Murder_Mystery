// Spielt Kapitel in zufälliger Reihenfolge und läuft dabei wirklich über die Karte: Durch verschlossene Türen geht es
// nicht, um Möbel muss man herum. Nennt Sackgassen und alles, was „Wohin?“ anbietet, wo aber kein Weg hinführt. Auch die
// Stelle für vier Hände muss man zu Fuß erreichen, solange noch etwas anderes zu tun ist.
// Öfter und nur ein Kapitel, mit den letzten Schritten vor einer Sackgasse:
//   KAP=geschichte_15 MAL=10 SPUR=1 flutter test --no-pub test/ermittlung/zu_fuss_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/zuege.dart';
import 'package:mordakte/game/szenen_erweiterung.dart' show DingStand;
import 'package:mordakte_core/mordakte_core.dart' show Pt, TileGrid, Tuning, dist;


/// Alle Kacheln, die man von [von] aus zu Fuß erreicht.
Set<Pt> _erreicht(TileGrid g, Pt von) {
  final da = {von}, offen = [von];
  while (offen.isNotEmpty) {
    final k = offen.removeLast();
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final n = Pt(k.x + dx, k.y + dy);
      if (!g.blocked(n.x, n.y) && da.add(n)) offen.add(n);
    }
  }
  return da;
}

/// Kein Griff durch die Wand: Zwischen Kachel und Ziel liegt höchstens das Möbel selbst.
bool _sieht(TileGrid g, Pt a, Pt b) => g.lineOfSight(a.x + 0.5, a.y + 0.5, b.x + 0.5, b.y + 0.5);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Zu jedem Ziel führt ein Weg', () async {
    final alle = await Ermittlungen.verzeichnis();
    final nur = Platform.environment['KAP']?.split(',');
    final mal = int.parse(Platform.environment['MAL'] ?? '1');
    final mitgenommen = <String>{}, funde = <String, int>{};
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: mitgenommen);
      final k = g.kapitel;
      mitgenommen.addAll([for (final f in k.fakten) if (f.bleibt) f.id]);
      if (nur != null && !nur.contains(id)) continue;
      // Was einmal zu tun gewesen wäre, und ob je ein Weg hinführte.
      final wege = <Object, bool>{};
      final hand = g.haende?.$1;
      void melde(String was) => funde['$id: $was'] = (funde['$id: $was'] ?? 0) + 1;
      for (var i = 0; i < mal; i++) {
        final zufall = Random(i);
        final s = ErmittlungsStand(k, mitgebracht: g.mitgebracht);
        final karte = ErmittlungsKarte(g.daten, s, haende: hand, onZiel: ({stelle, person}) {});
        final graph = g.daten.kanon.graph;
        final gezeigt = <String>{}, spur = <String>[];
        for (var n = 0; !s.zuEnde && n < 6000; n++) {
          final z = zuege(s, gezeigt).toList();
          final raster = TileGrid(karte.scenario!.map)
            ..setGesperrt([for (final t in graph.tueren.values) if (s.verschlossen(t.id)) ...t.kacheln])
            ..setOpenDoors([for (final e in karte.dinge.entries) if (e.value == DingStand.offen) Pt(e.key.$1, e.key.$2)]);
          final hier = Pt(karte.wo.dx.floor(), karte.wo.dy.floor());
          final fuss = _erreicht(raster, hier);
          // „Wohin?“ bringt in jeden Raum, dessen Tür nicht verschlossen ist.
          final wohin = <Pt>{};
          for (final r in graph.raeume.keys) {
            if (!karte.betretbar(r)) continue;
            final o = graph.orte.values.where((o) => o.raum == r && raster.canStand(o.x, o.y, Tuning.playerRadius)).firstOrNull;
            if (o != null && !wohin.contains(Pt(o.x.floor(), o.y.floor()))) wohin.addAll(_erreicht(raster, Pt(o.x.floor(), o.y.floor())));
          }
          if (karte.haendeKachel case (final hx, final hy) when karte.haendeOffen && wege['vier Hände'] != true) {
            wege['vier Hände'] = [
              for (var dy = -2; dy <= 2; dy++)
                for (var dx = -2; dx <= 2; dx++)
                  if (Pt(hx + dx, hy + dy) case final p when raster.canStand(p.x + 0.5, p.y + 0.5, Tuning.playerRadius) && dist(p.x + 0.5, p.y + 0.5, hx + 0.5, hy + 0.5) <= Tuning.interactRange * 0.95 && _sieht(raster, p, Pt(hx, hy))) p,
            ].any(fuss.contains);
          }
          final weg = <Object, bool>{};
          bool hin(Zug zug) {
            final ding = zug.art == ZugArt.ausprobieren ? zug.id.substring('ding:'.length) : null;
            final ziel = zug.stelle ?? zug.person ?? ding;
            if (ziel == null) return true;
            return weg.putIfAbsent(ziel, () {
              final (double, double)? o = switch (zug.stelle) {
                _ when ding != null => switch (karte.dingKachel(ding)) { null => null, final d => (d.$1 + 0.5, d.$2 + 0.5) },
                final st? => karte.scenario!.hotspots.where((h) => h.id == st.id).map((h) => (h.x + 0.5, h.y + 0.5)).firstOrNull,
                null => karte.figurenAnsicht().npcs.where((x) => (x.id.startsWith('kapitel:') ? x.id.substring(8) : g.daten.kanonKennung[x.id] ?? x.id) == zug.person).map((x) => (x.x, x.y)).firstOrNull,
              };
              final name = zug.stelle?.id ?? zug.person ?? ding!;
              if (o == null) {
                // Was in einem Raum liegt, der noch fehlt, kommt mit ihm.
                if (ding != null && karte.dingFehlt(ding)) return false;
                melde('„$name“ ist nirgends auf der Karte');
                return false;
              }
              final nah = [
                // Möbel ohne eigenen Ort benutzt nur, wer direkt davorsteht.
                for (var dy = ding == null ? -2 : -1; dy <= (ding == null ? 2 : 1); dy++)
                  for (var dx = ding == null ? -2 : -1; dx <= (ding == null ? 2 : 1); dx++)
                    if (Pt(o.$1.floor() + dx, o.$2.floor() + dy) case final p when raster.canStand(p.x + 0.5, p.y + 0.5, Tuning.playerRadius) && dist(p.x + 0.5, p.y + 0.5, o.$1, o.$2) <= Tuning.interactRange * 0.95 && _sieht(raster, p, Pt(o.$1.floor(), o.$2.floor()))) p,
              ];
              if (nah.any(fuss.contains)) return true;
              if (nah.any(wohin.contains)) {
                melde('zu „$name“ nur über „Wohin?“, zu Fuß nicht (von ${graph.raumAn(hier.x + 0.5, hier.y + 0.5)?.id})');
                return true;
              }
              return false;
            });
          }

          final geht = [for (final x in z) if (hin(x)) x];
          weg.forEach((ziel, da) => wege[ziel is Stelle ? ziel.id : ziel] = (wege[ziel is Stelle ? ziel.id : ziel] ?? false) || da);
          if (geht.isEmpty) {
            melde('SACKGASSE, letztes Ziel ${s.ziele.lastOrNull?.id}, kein Weg zu ${{for (final x in z) x.stelle?.id ?? x.person}.join(', ')}');
            if (Platform.environment['SPUR'] != null) stdout.writeln(spur.skip(max(0, spur.length - 40)).join(' '));
            break;
          }
          final x = geht[zufall.nextInt(geht.length)];
          if (x.stelle case final st?) karte.versetze(st.platz);
          if (x.person case final p?) karte.versetze(s.personen[p]!);
          final e = s.anstehend;
          x.tu();
          spur.add('${x.stelle?.id ?? x.person ?? e?.id ?? '·'}@${graph.raumAn(karte.wo.dx, karte.wo.dy)?.id}');
          if (e?.zu case final zu? when s.weiss('ereignis:${e!.id}')) karte.versetze(zu);
        }
        await karte.dispose();
        s.dispose();
      }
      if (hand == null) {
        melde('hat keine Stelle für vier Hände');
      } else {
        if (!wege.containsKey('vier Hände')) melde('Die Stelle für vier Hände kommt nie');
        if (!k.neue.any((n) => n.id == hand.hilft) && g.daten.szenario.suspectById[g.daten.npcKennung[hand.hilft] ?? hand.hilft] == null) melde('„${hand.hilft}“ soll helfen und ist niemand');
      }
      for (final MapEntry(key: ziel, value: da) in wege.entries) {
        if (!da) melde('zu „$ziel“ führt nie ein Weg');
      }
    }
    expect(funde.keys, isEmpty, reason: [for (final e in funde.entries) '${e.key}  (${e.value})'].join('\n'));
  }, timeout: Timeout.none);
}
