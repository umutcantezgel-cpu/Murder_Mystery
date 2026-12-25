import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/post.dart';
import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/studio_bild.dart';
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/auf_sendung/tisch.dart';

import 'spieler.dart';

/// Die zwanzig Hörspiele: Jeder Einsatz ist zu machen, jeder Verdacht hat einen Schluss, und eine ganze Sendung
/// läuft von der ersten Probe bis zur Hörerpost durch, fehlerlos wie verstolpert.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Programm p;
  setUpAll(() async => p = await Programm.laden());

  Future<Regie> sende(WidgetTester t, Folge f, {String? Function(Einsatzzeile)? fehler, String? wer, bool geduld = false, bool Function(Einsatzzeile)? verschlagen}) async {
    final r = Regie(f, p.fuer(f), Sprecher.stumm(), geduld: geduld, uhr: () => t.binding.clock.now().millisecondsSinceEpoch, zufall: math.Random(3)), hand = Spieler(r, fehler: fehler, verschlagen: verschlagen);
    unawaited(r.beginne());
    for (var i = 0; i < 60 * 1000 && r.akt != Akt.fertig; i++) {
      await t.pump(const Duration(milliseconds: 60));
      if (r.bereit && r.akt == Akt.vor) r.aufSendung();
      if (r.akt == Akt.frage) r.waehle(wer ?? f.richtig);
      hand.schritt();
    }
    expect(r.akt, Akt.fertig, reason: 'Folge ${f.nr} bleibt bei Zeile ${r.stelle} stehen');
    return r;
  }

  test('Zwanzig Folgen, jede mit Fall, Tisch und Schluss in beiden Sprachen', () {
    expect(p.folgen.map((f) => f.nr), [for (var i = 1; i <= Programm.anzahl; i++) i]);
    final offen = <String>[];
    for (final f in p.folgen) {
      void merke(bool gut, String was) => gut ? null : offen.add('${f.nr}: $was');
      merke(f.tisch.length <= 9 && f.tisch.toSet().length == f.tisch.length, 'Tisch');
      for (final d in f.tisch) {
        merke(Dinge.alle.contains(d) && p.dinge.containsKey(d), 'kennt das Ding $d nicht');
      }
      merke(f.heute.keys.toSet().difference(f.tisch.toSet()).isEmpty && f.heute.length == (f.zweite ? f.tisch.length : 0), 'wonach die Dinge heute klingen');
      merke(f.verdacht.any((v) => v.$1 == f.richtig), 'niemand ist es gewesen');
      merke(f.verdacht.map((v) => v.$1).toSet().difference(f.schluesse.keys.toSet()).isEmpty, 'Verdacht ohne Schluss');
      for (final s in [f.datum, f.titel, f.unter, f.frage, for (final r in f.reden) r.text]) {
        merke(s.de.isNotEmpty && s.en.isNotEmpty, 'leer: ${s.de}${s.en}');
      }
      for (final r in f.reden) {
        merke(p.ensemble.stimmen.containsKey(f.stimme(r.rolle)), 'niemand spricht ${r.rolle}');
      }
      for (final z in [...f.teile.values, ...f.schluesse.values].expand((t) => t).whereType<Einsatzzeile>()) {
        merke(z.ding.isEmpty || z.vonAlleine || f.tisch.contains(z.ding), '„${z.text.de}“ ohne ${z.ding} auf dem Tisch');
        merke(z.antworten.keys.every(f.tisch.contains), 'Antwort auf etwas, das nicht da ist');
        // Was laufen, halten oder verstummen soll, muss das auch können.
        merke(!const {Einsatzart.an, Einsatzart.aus}.contains(z.art) || Dinge.art(z.ding) == Dingart.lauf, '${z.ding} läuft nicht');
        merke(z.art != Einsatzart.halten || Dinge.art(z.ding) == Dingart.druck, '${z.ding} lässt sich nicht halten');
        merke(!const {Einsatzart.still, Einsatzart.frei}.contains(z.art) || z.ding.isEmpty, 'Stille mit Ding');
        merke(z.takt.isEmpty || z.takt.length == z.mal - 1 && Dinge.art(z.ding) == Dingart.tipp && z.takt.every((x) => x >= 3 && x <= 9), 'Takt von „${z.text.de}“');
      }
      for (final s in {for (final r in f.rollen.values) r.stimme}) {
        expect(() => Gesichter.von(s), returnsNormally, reason: s);
      }
    }
    expect(offen, isEmpty);
  });

  testWidgets('Jede Folge gelingt fehlerlos und bekommt ihr goldenes Mikrofon', (t) async {
    for (final f in p.folgen) {
      final r = await sende(t, f);
      expect([for (final w in r.wertungen) if (w.guete < 2 || w.daneben) '${f.nr}: ${w.zeile.text.de} (${w.guete}, ${w.zahl} statt ${w.zeile.mal})'], isEmpty);
      expect((r.sterne, r.gold), (3, true), reason: 'Folge ${f.nr}');
      expect(hoererpost(p.post, r), hasLength(3), reason: 'Folge ${f.nr}');
      r.dispose();
    }
  });

  testWidgets('Auch eine verpatzte Sendung kommt zum Schluss, und die Hörer schreiben darüber', (t) async {
    for (final f in p.folgen) {
      var n = 0;
      final r = await sende(t, f, wer: f.verdacht.firstWhere((v) => v.$1 != f.richtig).$1, fehler: (z) => switch (n++ % 3) { 0 => f.tisch.firstWhere((d) => d != z.ding && Dinge.art(d) == Dingart.tipp), 1 => '', _ => null });
      expect(r.gold, isFalse);
      expect(r.sterne, lessThan(3));
      expect(r.wertungen.any((w) => w.daneben), isTrue);
      final briefe = hoererpost(p.post, r);
      expect(briefe.toSet(), hasLength(3), reason: 'Folge ${f.nr}');
      r.dispose();
    }
  });

  test('Ein Takt gilt in jedem Tempo, ein anderer nicht', () {
    expect(Regie.abweichung([0, 300, 1100], const [3, 8]), closeTo(0, 0.01));
    expect(Regie.abweichung([0, 200, 730], const [3, 8]), lessThan(0.05));
    expect(Regie.abweichung([0, 380, 1100], const [3, 8]), lessThan(0.12));
    for (final (hier, statt) in const [([3, 8], [8, 3]), ([5, 5], [3, 8]), ([8, 3], [5, 5])]) {
      expect(Regie.abweichung([0, statt[0] * 100, (statt[0] + statt[1]) * 100], hier), greaterThan(0.2), reason: '$statt statt $hier');
    }
    expect(Regie.abweichung([0, 300], const [3, 8]), 1);
    // Alle Takte einer Folge müssen sich voneinander unterscheiden lassen.
    for (final f in p.folgen) {
      final takte = {for (final z in f.teil('sendung')) if (z is Einsatzzeile && z.takt.isNotEmpty) z.takt.join('-'): z.takt}.values.toList();
      for (final a in takte) {
        for (final b in takte) {
          var um = 0;
          if (!identical(a, b)) expect(Regie.abweichung([0, for (final x in b) um += x * 100], a), greaterThan(0.2), reason: 'Folge ${f.nr}: $a und $b');
        }
      }
    }
  });

  testWidgets('Wer den Takt verfehlt, hört ihn noch einmal und kann es besser machen', (t) async {
    final f = p.folgen[15];
    var n = 0;
    final r = await sende(t, f, verschlagen: (z) => n++ == 0);
    final takte = [for (final w in r.wertungen) if (w.zeile.takt.isNotEmpty) (w.guete, w.verschlagen)];
    expect(takte.first, (1, true));
    expect(takte.skip(1).toSet(), {(2, false)});
    expect(r.gold, isFalse);
    r.dispose();
  });

  testWidgets('Die geduldige Regie wartet, vergibt aber kein Gold', (t) async {
    final r = await sende(t, p.folgen.first, geduld: true);
    expect((r.sterne, r.gold), (3, false));
    r.dispose();
  });

  test('Zu jedem Ding gibt es Klänge, zu jedem Brief einen Absender', () {
    for (final d in Dinge.alle) {
      for (final k in Dinge.dateien(d)) {
        expect([for (final o in const ['', 'stimme/schauplatz/']) File('assets/klang/$o$k.ogg')].any((f) => f.existsSync()), isTrue, reason: '$d: $k');
      }
    }
    for (final b in p.post) {
      expect([b.text.de, b.text.en, b.von.de, b.von.en].every((s) => s.isNotEmpty), isTrue, reason: b.text.de);
    }
  });
}
