// „Vier Hände“: was am Rand steht, die Stelle allein mit jemandem aus dem Kapitel und zu zweit übers Netz.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/nacht.dart';
import 'package:mordakte/vierhaendig/haende.dart';
import 'package:mordakte/vierhaendig/stand.dart';
import 'package:mordakte/vierhaendig/tisch.dart';
import 'package:mordakte/vierhaendig/vorrat.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../rueckwaerts/mitspieler.dart';

Haendevorrat _vorrat([String sprache = 'de']) => Haendevorrat(jsonDecode(File('content/vierhaendig/vorrat.json').readAsStringSync()) as Map<String, Object?>, sprache);

/// Jemand an der Stelle, der seinen Posten sofort versteht.
class _Hand {
  _Hand(Handstelle stelle, {Ermittlungsrunde? runde, String? helfer, int saat = 4}) {
    v = Vierhaendig(stelle: stelle, vorrat: nachtvorrat(), saat: saat, lookVon: (_) => const LookDef(), onFertig: (a) => fertig.add(a), runde: runde, helfer: helfer == null ? null : () => helfer);
  }
  late final Vierhaendig v;
  final fertig = <int?>[];
  Mitdenker? _denker;

  void vergeht(double dt) {
    final n = v.tisch.nacht;
    if (n != null && v.dabei && n.fehlen.contains(v.platz)) return v.bereit();
    final s = v.schicht;
    if (s == null) return;
    if (_denker?.schicht != s) _denker = Mitdenker(s);
    if (s.geschafft) return v.feiere();
    _denker!.vergeht(dt);
    s.vergeht(dt);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Jedes Kapitel hat eine Stelle, in beiden Sprachen', () {
    final de = _vorrat(), en = _vorrat('en');
    expect(de.stellen.length, Handstand.alle);
    expect(de.stellen.keys, (jsonDecode(File('content/ermittlung/index.json').readAsStringSync()) as Map)['uebersicht'].keys);
    for (final h in [...de.stellen.values, ...en.stellen.values]) {
      expect(h.rand(gestanden: false), isNotEmpty, reason: h.kapitel);
      expect(h.antworten.length, anyOf(0, 3), reason: h.kapitel);
    }
    // Auf den ältesten Seiten steht Marlies erst, wenn sie es gesagt hat, und immer als Letzte.
    for (final h in de.stellen.values.where((h) => h.kapitel.startsWith('sendeschluss_'))) {
      expect(h.rand(gestanden: false).map((z) => z.hand), everyElement(Randhand.lenz), reason: h.kapitel);
      expect(h.rand(gestanden: true).last.hand, Randhand.marlies, reason: h.kapitel);
    }
  });

  test('Allein hilft jemand aus dem Kapitel, bei jeder der neun Aufgaben', () {
    final v = _vorrat(), je = <Art, Handstelle>{for (final h in v.stellen.values) h.art: h};
    expect(je.length, 9);
    for (final stelle in je.values) {
      final ich = _Hand(stelle, helfer: 'Tilly');
      expect(ich.v.tisch.phase, Handphase.frei);
      ich.v.rufe();
      expect(ich.v.tisch.phase, Handphase.spiel, reason: '${stelle.art}');
      expect(ich.v.tisch.leute.map((l) => l.$1), ['ich', Nachttisch.oma]);
      var t = 0.0;
      while (ich.v.tisch.phase == Handphase.spiel && t < 500) {
        ich.vergeht(1 / 60);
        t += 1 / 60;
      }
      expect(ich.v.tisch.phase, stelle.antworten.isEmpty ? Handphase.fertig : Handphase.seite, reason: '${stelle.art} nach $t Sekunden');
      if (stelle.antworten.isNotEmpty) ich.v.wort(1);
      expect(ich.v.tisch.antwort, stelle.antworten.isEmpty ? null : 1);
      ich.v.dispose();
    }
  });

  test('Wer allein geht, kann später noch einmal anfangen', () {
    final ich = _Hand(_vorrat().stellen['schlosskeller_01']!, helfer: 'Tim');
    ich.v
      ..rufe()
      ..bereit();
    expect(ich.v.schicht, isNotNull);
    ich.v.gehe();
    expect((ich.v.tisch.phase, ich.v.schicht, ich.v.tisch.anlauf), (Handphase.frei, null, 1));
    ich.v.rufe();
    expect(ich.v.tisch.phase, Handphase.spiel);
    ich.v.dispose();
  });

  test('Zu zweit übers Netz, ein Dritter ermittelt weiter', () async {
    SharedPreferences.setMockInitialValues({});
    final runde = await Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())]);
    final stelle = _vorrat().stellen['gewoelbe_02']!, alle = [runde.ben, for (final g in runde.gaeste) g.runde];
    final kapitel = Kapitel(jsonDecode(File('content/ermittlung/gewoelbe/02.json').readAsStringSync()) as Map<String, Object?>);
    runde.ben.beginne(const RundenKapitel(id: 'gewoelbe_02', lauf: 'lauf', mitgenommen: {}, merker: {}));
    await Bankrunde.bis(() => alle.every((r) => r.kapitel != null));
    for (final r in alle) {
      r.verbinde(ErmittlungsStand(kapitel));
    }
    await Bankrunde.bis(() => alle.every((r) => r.imKapitel.length == 2));
    final haende = [for (final r in alle) _Hand(stelle, runde: r)];
    final [ben, mira, ole] = haende;
    ben.v.rufe();
    await Bankrunde.bis(() => mira.v.ruf == 'Ben' && ole.v.ruf == 'Ben');
    mira.v.komme();
    await Bankrunde.bis(() => haende.every((h) => h.v.tisch.phase == Handphase.spiel));
    expect(ole.v.dabei, isFalse);
    ole.v.komme();
    for (var i = 0; i < 4000 && ben.v.tisch.phase == Handphase.spiel; i++) {
      for (var j = 0; j < 10; j++) {
        ben.vergeht(1 / 60);
        mira.vergeht(1 / 60);
      }
      expect(ole.v.schicht, isNull);
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    await Bankrunde.bis(() => haende.every((h) => h.v.tisch.phase == Handphase.seite));
    // Darunter steht nur, worauf sich die beiden einigen.
    ben.v.wort(0);
    mira.v.wort(2);
    ole.v.wort(2);
    await Bankrunde.bis(() => haende.every((h) => h.v.tisch.wuensche.length == 2));
    expect(haende.map((h) => h.v.tisch.phase), everyElement(Handphase.seite));
    ben.v.wort(2);
    await Bankrunde.bis(() => haende.every((h) => h.fertig.isNotEmpty));
    expect(haende.map((h) => h.fertig), everyElement([2]));
    for (final h in haende) {
      h.v.dispose();
    }
    await runde.schliessen();
  }, timeout: const Timeout(Duration(seconds: 100)));
}
