import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/schleich_plan.dart';
import 'package:mordakte/handgriffe/schritte_spiel.dart';

/// Spielt ein Kapitel mit den echten Regeln durch: Alles untersuchen, alles
/// fragen, jeden Widerspruch finden. [wahl] ist die Nummer der Option.
void spiele(ErmittlungsStand s, {int wahl = 0, void Function()? jeSchritt}) {
  final gezeigt = <String>{};
  for (var ruhe = false; !ruhe;) {
    ruhe = true;
    void tat() {
      ruhe = false;
      jeSchritt?.call();
    }

    while (s.anstehend != null || s.offeneWahl != null) {
      if (s.anstehend case final e?) {
        s.geschieht(e);
      } else if (s.offeneWahl case final e?) {
        s.waehle(e, e.wahl!.optionen[wahl % e.wahl!.optionen.length]);
      }
      tat();
    }
    if (s.zuEnde) return;
    for (final st in s.stellen) {
      if (!s.weiss('stelle:${st.id}')) {
        s.untersuche(st);
        tat();
      }
      for (final h in s.handgriffe(st)) {
        if (s.griffGetan(st, h) || (h.braucht != null && !s.weiss(h.braucht!))) continue;
        if (h.raetsel case final r? when !s.raetselGeloest(r)) {
          final x = s.kapitel.raetselVon[r]!;
          s.loese(x, gefunden: x.funde.keys.toSet());
        }
        s.greife(st, h);
        tat();
      }
    }
    for (final d in s.kapitel.dinge.values) {
      if (s.weiss('ding:${d.id}') || s.verschlossen(d.id)) continue;
      s.benutze(d.id);
      tat();
    }
    for (final p in s.personen.keys) {
      if (!s.gegruesst(p)) {
        s.gruesse(p);
        tat();
      }
      for (final t in s.themen(p)) {
        if (s.gefragt(t)) continue;
        s.frage(t);
        tat();
      }
      // Dieselbe Sache kann später mehr bewirken: Jede Reaktion zählt für sich.
      for (final (i, r) in (s.gespraechMit(p)?.reaktionen ?? const <Reaktion>[]).indexed) {
        final f = r.fakten.where(s.weiss).firstOrNull;
        if (f == null || !gilt(r.wenn, s.weiss) || !gezeigt.add('${s.gespraechMit(p)?.id}:$i')) continue;
        s.zeige(p, f);
        tat();
      }
      if (s.verhoerMit(p) case final v?) {
        final runde = s.verhoerStand(v).runde;
        for (final (i, b) in v.runden[runde].behauptungen.indexed) {
          s.nachhaken(v, i);
          if (b.bricht.where(s.weiss).firstOrNull case final f?) {
            // Kein `expect`: Der Roboter in der echten App spielt damit auch.
            if (!s.widersprich(v, i, f).gebrochen) throw StateError('${v.id}: „$f“ bricht den Satz nicht');
            tat();
            break;
          }
        }
      }
    }
    for (final f in s.notizbuch) {
      if (f.pruefung case final p? when !s.weiss('geprueft:${f.id}') && gilt(p.wenn, s.weiss)) {
        s.pruefe(f.id, p.loesung);
        tat();
      }
    }
    for (final x in s.kapitel.schluesse) {
      if (!s.verbunden(x) && x.aus.every(s.weiss)) {
        s.verbinde(x.aus);
        tat();
      }
    }
    if (s.berichtOffen) {
      s.kapitel.bericht!.luecken.forEach((l, x) => s.setzeEin(l, x.wort));
      if (s.reicheEin() == 0) tat();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Was man Milo sagt, fragt das Spiel gleich nach seiner Szene und nicht erst nach dem Anruf', () async {
    final alle = await Ermittlungen.verzeichnis();
    final g = await alle.lade('geschichte_01', mitgenommen: const {});
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    addTearDown(s.dispose);
    ['ereignis:streit', 'm_tor_offen'].forEach(s.merke);
    expect(s.anstehend?.id, 'geschafft');
    s.geschieht(s.anstehend!);
    expect(s.anstehend, isNull, reason: 'erst die Antwort, dann das Telefon');
    final milo = s.offeneWahl!;
    expect((milo.id, milo.gefragtVon), ('geschafft', 'milo'), reason: 'davor sprach Herr Kubin');
    s.waehle(milo, milo.wahl!.optionen.first);
    expect(s.anstehend?.id, 'anruf');
    s.geschieht(s.anstehend!);
    expect(s.offeneWahl?.gefragtVon, 'nachtradio');
  });

  test('Jedes Kapitel lässt sich zu Ende spielen, jeder Platz liegt auf der Karte', () async {
    final alle = await Ermittlungen.verzeichnis();
    final mitgenommen = <String>{};
    for (final id in [...alle.kapitel, ...alle.wartende]) {
      final g = await alle.lade(id, mitgenommen: mitgenommen);
      final bleibt = <String>{};
      for (var wahl = 0; wahl < 3; wahl++) {
        final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
        final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
        final stumm = <String>{};
        spiele(s, wahl: wahl, jeSchritt: () {
          s.personen.forEach((p, o) {
            if (karte.raumVon(o) == null) stumm.add('$id: $p steht bei $o nirgends');
          });
          for (final st in s.stellen) {
            for (final h in s.handgriffe(st)) {
              final gang = g.kapitel.raetselVon[h.raetsel]?.daten['gang'];
              if (gang == null) continue;
              final plan = SchleichPlan.fromJson((gang as Map).cast<String, Object?>())..baue(karte);
              for (final p in plan.personen) {
                if (!s.personen.containsKey(p)) stumm.add('$id: $p fehlt bei ${h.raetsel}');
              }
            }
            if (karte.raumVon(st.platz) == null) stumm.add('$id: ${st.id} liegt nirgends');
          }
        });
        expect(stumm, isEmpty);
        expect(s.zuEnde, isTrue, reason: '$id mit Wahl $wahl: offen sind ${[for (final z in s.ziele) if (!s.erreicht(z)) z.id]}');
        // Der gespeicherte Stand führt an dieselbe Stelle.
        final wieder = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht, stand: jsonDecode(jsonEncode(s.alsJson())) as Map<String, Object?>);
        expect(wieder.zuEnde, isTrue);
        expect(wieder.notizbuch.map((f) => f.id), s.notizbuch.map((f) => f.id));
        wieder.dispose();
        bleibt.addAll(s.bleibende.map((f) => f.id));
        await karte.dispose();
        s.dispose();
      }
      mitgenommen.addAll(bleibt);
    }
  });

  test('Schritte in der Nacht: nur ein Weg klingt so', () async {
    final alle = await Ermittlungen.verzeichnis();
    for (final id in [...alle.kapitel, ...alle.wartende]) {
      final j = jsonDecode(await rootBundle.loadString('content/ermittlung/${id.replaceFirst(RegExp(r'_(?=[^_]*$)'), '/')}.json')) as Map;
      for (final r in (j['raetsel'] as List? ?? const []).cast<Map>()) {
        final szene = (r['szene'] as Map?)?.cast<String, Object?>();
        if (szene?['handgriff'] != 'schritte') continue;
        final s = SchritteSpiel(szene!);
        expect(s.gleiche(), [s.weg], reason: '$id ${r['id']}');
      }
    }
  });

  test('Jede Zeile der Kapitel gibt es auf Englisch', () async {
    final alle = await Ermittlungen.verzeichnis();
    for (final akte in {for (final k in [...alle.kapitel, ...alle.wartende]) k.substring(0, k.lastIndexOf('_'))}) {
      final tafel = ((jsonDecode(await rootBundle.loadString('content/sprachen/en/ermittlung_$akte.json')) as Map)['texte'] as Map).keys.toSet();
      for (final k in [...alle.kapitel, ...alle.wartende].where((k) => k.startsWith('${akte}_'))) {
        final j = jsonDecode(await rootBundle.loadString('content/ermittlung/$akte/${k.substring(akte.length + 1)}.json'));
        final fehlt = <String>[];
        void gehe(Object? o) {
          if (o is Map) o.values.forEach(gehe);
          if (o is List) o.forEach(gehe);
          if (o is String && o.contains(' ') && !tafel.contains(o)) fehlt.add(o);
        }

        gehe(j);
        expect(fehlt, isEmpty, reason: k);
      }
    }
  });
}
