// Sucht Sackgassen: spielt Kapitel viele Male in zufälliger Reihenfolge durch und nennt, wo es nicht weitergeht.
// `bauen.py` geht immer denselben, braven Weg. Wer erst den Koffer öffnet und dann fragt, sieht mehr.
//   flutter test --no-pub tool/ermittlung/zufall_test.dart       alle Kapitel, je 40 Mal
//   KAP=geschichte_15,nachtexpress_08 MAL=300 …                  nur diese, öfter
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';

/// Alles, was an diesem Stand gerade etwas Neues bringt.
List<void Function()> _zuege(ErmittlungsStand s, Set<String> gezeigt) {
  if (s.anstehend case final e?) return [() => s.geschieht(e)];
  if (s.entschieden case (final e, final o)?) return [() => s.waehle(e, o)];
  final k = s.kapitel;
  if (s.offeneWahl case final e?) return [for (final o in e.wahl!.optionen) () => s.waehle(e, o)];
  return [
    for (final st in s.stellen) ...[
      if (!s.weiss('stelle:${st.id}')) () => s.untersuche(st),
      for (final h in s.handgriffe(st))
        if (!s.griffGetan(st, h) && (h.braucht == null || s.weiss(h.braucht!)))
          () {
            if (h.raetsel case final r? when !s.raetselGeloest(r)) s.loese(k.raetselVon[r]!, gefunden: k.raetselVon[r]!.funde.keys.toSet());
            s.greife(st, h);
          },
    ],
    for (final d in k.dinge.values)
      if (!s.weiss('ding:${d.id}') && !s.verschlossen(d.id)) () => s.benutze(d.id),
    for (final p in s.personen.keys) ...[
      if (!s.gegruesst(p)) () => s.gruesse(p),
      for (final t in s.themen(p))
        if (!s.gefragt(t)) () => s.frage(t),
      for (final (i, r) in (s.gespraechMit(p)?.reaktionen ?? const <Reaktion>[]).indexed)
        if (r.fakten.where(s.weiss).firstOrNull case final f? when gilt(r.wenn, s.weiss) && !gezeigt.contains('${s.gespraechMit(p)?.id}:$i'))
          () {
            gezeigt.add('${s.gespraechMit(p)?.id}:$i');
            s.zeige(p, f);
          },
      if (s.verhoerMit(p) case final v?)
        for (final (i, b) in v.runden[s.verhoerStand(v).runde].behauptungen.indexed)
          if (b.bricht.where(s.weiss).firstOrNull case final f?) () => s.widersprich(v, i, f) else () => s.nachhaken(v, i),
    ],
    for (final f in s.notizbuch)
      if (f.pruefung case final p? when !s.weiss('geprueft:${f.id}') && gilt(p.wenn, s.weiss)) () => s.pruefe(f.id, p.loesung),
    for (final x in k.schluesse)
      if (!s.verbunden(x) && x.aus.every(s.weiss)) () => s.verbinde(x.aus),
    if (s.berichtOffen)
      () {
        for (final e in k.bericht!.luecken.entries) {
          s.setzeEin(e.key, e.value.wort);
        }
        s.reicheEin();
      },
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Kein Kapitel hat eine Sackgasse', () async {
    final alle = await Ermittlungen.verzeichnis();
    final nur = Platform.environment['KAP']?.split(',');
    final mal = int.parse(Platform.environment['MAL'] ?? '40');
    final mitgenommen = <String>{}, sackgassen = <String>[];
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: mitgenommen);
      final k = g.kapitel;
      mitgenommen.addAll([for (final f in k.fakten) if (f.bleibt) f.id]);
      if (nur != null && !nur.contains(id)) continue;
      final wo = <String, int>{};
      for (var i = 0; i < mal; i++) {
        final zufall = Random(i);
        final s = ErmittlungsStand(k, mitgebracht: g.mitgebracht);
        final gezeigt = <String>{};
        for (var n = 0; !s.zuEnde && n < 6000; n++) {
          final z = _zuege(s, gezeigt);
          if (z.isEmpty) break;
          z[zufall.nextInt(z.length)]();
        }
        if (s.zuEnde) continue;
        final satz = 'letztes Ziel ${s.ziele.last.id}, es fehlt ${[for (final f in k.fakten) if (!s.weiss(f.id)) f.id].join(', ')}';
        wo[satz] = (wo[satz] ?? 0) + 1;
      }
      sackgassen.addAll([for (final e in wo.entries) '$id, ${e.value} von $mal Mal: ${e.key}']);
    }
    expect(sackgassen, isEmpty, reason: sackgassen.join('\n'));
  }, timeout: Timeout.none);
}
