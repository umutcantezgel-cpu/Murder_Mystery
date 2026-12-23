import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/abgleich.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/szenen.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';

/// Alles, was an diesem Stand gerade etwas Neues bringt.
List<void Function()> zuege(ErmittlungsStand s, Set<String> gezeigt) {
  if (s.anstehend case final e?) return [() => s.geschieht(e)];
  if (s.entschieden case (final e, final o)?) return [() => s.waehle(e, o)];
  final k = s.kapitel;
  if (s.offeneWahl case final e?) return [() => s.waehle(e, e.wahl!.optionen.first)];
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
        // Jeder füllt, was noch fehlt; dabei passieren auch Fehler.
        for (final e in k.bericht!.luecken.entries) {
          if (s.eingesetzt(e.key) != e.value.wort) return s.setzeEin(e.key, e.value.wort);
        }
        s.reicheEin();
      },
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Drei Geräte spielen jedes Kapitel zusammen, auch wenn Nachrichten verloren gehen', () async {
    final alle = await Ermittlungen.verzeichnis();
    final mitgenommen = <String>{};
    for (final (nr, id) in alle.kapitel.indexed) {
      final g = await alle.lade(id, mitgenommen: mitgenommen);
      final zufall = Random(nr);
      final post = <(String, String, String)>[]; // von, an, Inhalt
      const namen = ['a', 'b', 'c'];
      final staende = {for (final n in namen) n: ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht)};
      final szenen = <String>{};
      final runde = {
        for (final n in namen)
          n: Abgleich(
            staende[n]!,
            ich: n,
            sende: (m) {
              final text = jsonEncode(m);
              for (final an in namen.where((x) => x != n)) {
                if (zufall.nextInt(8) != 0) post.add((n, an, text));
              }
            },
            beiNachricht: (x) => szenen.addAll(x.szenen),
          ),
      };
      void liefere(int hoechstens) {
        for (var i = 0; i < hoechstens && post.isNotEmpty; i++) {
          final (von, an, text) = post.removeAt(zufall.nextInt(min(3, post.length)));
          runde[an]!.empfange(von, (jsonDecode(text) as Map).cast<String, Object?>());
        }
      }

      void puls() {
        for (final von in namen) {
          for (final an in namen.where((x) => x != von)) {
            if (runde[an]!.weichtAb(von, runde[von]!.abdruck)) {
              runde[von]!.empfange(an, (jsonDecode(jsonEncode(runde[an]!.alles())) as Map).cast<String, Object?>());
              runde[an]!.empfange(von, (jsonDecode(jsonEncode(runde[von]!.alles())) as Map).cast<String, Object?>());
            }
          }
        }
      }

      final gezeigt = {for (final n in namen) n: <String>{}};
      var schritte = 0, ruhe = 0;
      void spiele() {
        ruhe = 0;
        while (!staende.values.every((s) => s.zuEnde) && ruhe < 200 && schritte < 20000) {
          final n = namen[zufall.nextInt(3)];
          final z = staende[n]!.zuEnde ? const <void Function()>[] : zuege(staende[n]!, gezeigt[n]!);
          if (z.isEmpty) {
            ruhe++;
          } else {
            ruhe = 0;
            z[zufall.nextInt(z.length)]();
          }
          liefere(zufall.nextInt(5));
          if (++schritte % 25 == 0) puls();
        }
      }

      // Was zuletzt noch unterwegs war, kann ein weiteres Ereignis bringen.
      for (var i = 0; i < 6; i++) {
        spiele();
        liefere(1 << 20);
        puls();
      }
      for (final n in namen) {
        expect(staende[n]!.zuEnde, isTrue, reason: '$id: $n hängt nach $schritte Schritten');
        expect(runde[n]!.abdruck, runde['a']!.abdruck, reason: '$id: $n hat einen anderen Stand');
        expect(staende[n]!.notizbuch.map((f) => f.id).toSet(), staende['a']!.notizbuch.map((f) => f.id).toSet(), reason: id);
        expect(staende[n]!.fehler, staende['a']!.fehler);
      }
      // Jede Kennung führt am anderen Gerät zu einer Szene mit Text.
      for (final s in szenen) {
        if (['ereignis:', 'wahl:', 'raetsel:'].any(s.startsWith)) continue;
        expect(szeneZu(staende['a']!, s)?.zeilen, isNotEmpty, reason: '$id: $s');
      }
      mitgenommen.addAll(staende['a']!.bleibende.map((f) => f.id));
      for (final n in namen) {
        // Der gespeicherte Stand kennt dieselbe Runde wieder.
        final wieder = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht, stand: (jsonDecode(jsonEncode(staende[n]!.alsJson())) as Map).cast<String, Object?>());
        final ab = Abgleich(wieder, ich: n, sende: (_) => fail('nichts Neues'), gespeichert: (jsonDecode(jsonEncode(runde[n]!.alsJson())) as Map).cast<String, Object?>());
        expect(ab.abdruck, runde[n]!.abdruck, reason: '$id: $n nach dem Laden');
        ab.schliessen();
        runde[n]!.schliessen();
        staende[n]!.dispose();
        wieder.dispose();
      }
    }
  });

  test('Im Verhör sehen die anderen, welche Karte man über welchen Satz hält', () async {
    HttpOverrides.global = null;
    final relais = await PhoenixAttrappe.starten();
    final relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    Future<void> bis(bool Function() da) async {
      for (var i = 0; i < 100 && !da(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(da(), isTrue);
    }

    final ben = Ermittlungsrunde(await Gruppe.oeffnen(relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Ben', const LookDef())), name: 'Ben', look: const LookDef());
    final mira = Ermittlungsrunde(await Gruppe.beitreten(ben.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Mira', const LookDef())), name: 'Mira', look: const LookDef());
    await bis(() => ben.gruppe.klopfendeJetzt.isNotEmpty);
    ben.gruppe.aufnehmen(ben.gruppe.klopfendeJetzt.first.id);
    await bis(() => ben.anwesend.isNotEmpty && mira.anwesend.isNotEmpty);
    Mitspieler m() => ben.anwesend.single;
    mira
      ..tut('verhoer:v')
      ..halte('f_stiefel');
    await bis(() => m().karte == (fakt: 'f_stiefel', satz: null));
    mira.halte('f_stiefel', 2);
    await bis(() => m().karte == (fakt: 'f_stiefel', satz: 2));
    // Wer das Verhör verlässt, hält nichts mehr hoch.
    mira.tut(null);
    await bis(() => m().tut == null && m().karte == null);
    await mira.verlassen();
    await ben.verlassen();
    await relais.schliessen();
  });
}
