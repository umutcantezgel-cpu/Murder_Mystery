// Heimlich zuhören und jemandem folgen: die Regeln ohne Bild. Gespielt von
// jemandem, der nur weiß, was auch auf dem Bildschirm steht.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/schleich_plan.dart';
import 'package:mordakte/game/schleichen.dart';
import 'package:mordakte/handgriffe/lausch_tafel.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

double _winkel(double a, double b) => math.atan2(math.sin(a - b), math.cos(a - b)).abs();

void main() {
  final raster = TileGrid(klassenDaten('ravensmoor').szenario.map);
  const saetze = [
    LauschSatz('a', 'Der Brief muss heute Nacht noch verschwinden.'),
    LauschSatz('b', 'Er liegt längst nicht mehr dort, wo du denkst.'),
    LauschSatz('a', 'Dann hat ihn jemand gefunden. Wer war heute im Arbeitszimmer?'),
    LauschSatz('b', 'Alle, und genau das ist das Problem.'),
  ];

  /// Liegt ([x], [y]) in einem Blickfeld, dem jetzigen oder dem angekündigten?
  bool gefahr(Schleichen s, double x, double y) => s.figuren.any((f) {
        final d = dist(f.x, f.y, x, y), w = math.atan2(y - f.y, x - f.x);
        bool in_(double blick) => _winkel(w, blick) < s.oeffnung / 2 + 0.25 && d < s.blickweite(f, w) + 0.3;
        return d < 1.1 || in_(f.blick) || f.unruhe > 0 && in_(f.gleich);
      });

  /// Spielt bis zum Ende: Bei Gefahr zur Seite, sonst dahin, wo [wunsch] es
  /// haben will. Geduckt schafft man gut zwei Kacheln in der Sekunde.
  SchleichEnde? spiele(Schleichen s, (double, double) start, double Function(double x, double y) wunsch) {
    var (x, y) = start;
    for (var t = 0.0; t < 120 && s.ende == null; t += 1 / 30) {
      var best = double.infinity, zx = x, zy = y;
      for (var i = 0; i <= 16; i++) {
        final r = i == 16 ? 0.0 : (s.leise ? 2.0 : 3.2) / 30;
        final nx = x + math.cos(i * math.pi / 8) * r, ny = y + math.sin(i * math.pi / 8) * r;
        if (!raster.canStand(nx, ny, Tuning.playerRadius)) continue;
        // Vorausschauend: eine Kachel weiter in dieselbe Richtung.
        final vx = x + math.cos(i * math.pi / 8) * r * 12, vy = y + math.sin(i * math.pi / 8) * r * 12;
        final w = wunsch(nx, ny) + (gefahr(s, nx, ny) ? 20 : 0) + (gefahr(s, vx, vy) ? 4 : 0);
        if (w < best) {
          best = w;
          (zx, zy) = (nx, ny);
        }
      }
      (x, y) = (zx, zy);
      s.schritt(1 / 30, x, y);
    }
    return s.ende;
  }

  // Zwei im Salon, frei zwischen Teppich und Fenster.
  Belauschen gespraech({void Function(SchleichEnde)? onEnde, void Function()? onNah}) =>
      Belauschen(raster, leute: const {'a': (3.5, 12.5), 'b': (4.5, 12.5)}, saetze: saetze, onEnde: onEnde, onNah: onNah);

  test('Wer den Blicken ausweicht, hört das ganze Gespräch', () {
    final enden = <SchleichEnde>[];
    var nah = 0;
    final s = gespraech(onEnde: enden.add, onNah: () => nah++);
    spiele(s, (4.2, 14.7), (x, y) => (dist(x, y, 4, 12.5) - 2).abs());
    expect(nah, 1);
    expect(enden, [SchleichEnde.gelungen]);
    expect(s.satz, 3);
    expect(s.fortschritt, 1);
  });

  test('Vor ihren Augen wird man entdeckt', () {
    final s = gespraech();
    var t = 0.0;
    for (; t < 10 && s.ende == null; t += 1 / 30) {
      s.schritt(1 / 30, 6.2, 12.5);
    }
    expect(s.ende, SchleichEnde.entdeckt);
    expect(t, inInclusiveRange(0.8, 5));
  });

  test('Zu weit weg oder hinter einer Wand hört man nichts', () {
    final s = gespraech();
    s.schritt(0.1, 8.5, 12.5);
    expect(s.naehe, 0);
    s.schritt(0.1, 2.5, 6.4);
    expect(s.naehe, 0, reason: 'die Bibliothek liegt hinter der Wand');
    expect(s.fortschritt, 0);
  });

  test('Im Dunkeln reicht der Blick kürzer, hohe Möbel geben Deckung', () {
    final s = gespraech();
    final b = s.figuren.last;
    final offen = s.blickweite(b, 0);
    s.helligkeit = (_, _) => 0;
    expect(s.blickweite(b, 0), lessThan(offen));
    expect(s.istDeckung(11, 8), isTrue, reason: 'Statue in der Halle');
  });

  test('Folgen: mit Abstand ans Ziel, zu dicht entdeckt, zu weit verloren', () {
    Verfolgen gang() => Verfolgen(raster,
        person: 'a', start: (4.5, 12.5), halte: const [SchleichHalt(12.5, 11.5, pause: 1, umdrehen: true), SchleichHalt(14.5, 17.5)]);
    // Läuft auf ihrer Spur, gut fünf Kacheln dahinter.
    var s = gang();
    var (x, y) = (1.5, 9.5);
    for (var t = 0.0; t < 90 && s.ende == null; t += 1 / 30) {
      final weit = dist(x, y, s.figur.x, s.figur.y);
      if (weit > 5.3) {
        final weg = raster.findPath(Pt(x.floor(), y.floor()), Pt(s.figur.x.floor(), s.figur.y.floor()));
        if (weg != null && weg.isNotEmpty) {
          final zx = weg.first.x + 0.5, zy = weg.first.y + 0.5, d = dist(x, y, zx, zy);
          x += (zx - x) / d * 3.2 / 30;
          y += (zy - y) / d * 3.2 / 30;
        }
      }
      s.schritt(1 / 30, x, y);
    }
    expect(s.ende, SchleichEnde.gelungen);
    s = gang();
    for (var t = 0.0; t < 60 && s.ende == null; t += 1 / 30) {
      s.schritt(1 / 30, s.figur.x - 1, s.figur.y);
    }
    expect(s.ende, SchleichEnde.entdeckt);
    s = gang();
    for (var t = 0.0; t < 60 && s.ende == null; t += 1 / 30) {
      s.schritt(1 / 30, 28, 2);
    }
    expect(s.ende, SchleichEnde.verloren);
  });

  test('Ein Plan aus der Akte stellt die Leute auf freie Plätze', () async {
    final daten = klassenDaten('ravensmoor');
    final szene = ProbeSzene(daten, start: (9.2, 12.8));
    final wer = daten.npcKennung.keys.take(3).toList();
    final b = SchleichPlan.fromJson({
      'art': 'belauschen',
      'ort': 'am_salonkamin',
      'leute': wer,
      'schwer': 'leicht',
      'saetze': [for (final w in wer) {'wer': w, 'text': 'Still jetzt.'}],
    }).baue(szene) as Belauschen;
    expect(b.figuren.map((f) => f.id), [for (final w in wer) daten.npcKennung[w]]);
    expect(b.saetze.first.person, daten.npcKennung[wer.first]);
    expect(b.nachsicht, greaterThan(1));
    final v = SchleichPlan.fromJson({
      'art': 'folgen',
      'wer': wer.first,
      'start': 'am_salonkamin',
      'weg': ['table_14_10', {'ort': 'tuer_hall_dining', 'pause': 2, 'umdrehen': true}],
    }).baue(szene) as Verfolgen;
    expect(raster.canStand(v.figur.x, v.figur.y), isTrue);
    expect(() => SchleichPlan.fromJson({'art': 'rennen'}), throwsFormatException);
    // Die Szene stellt die Beteiligten dahin, wo der Gang sie braucht.
    szene.schleiche(v);
    final n = szene.world.value!.npcs.firstWhere((n) => n.id == v.figur.id);
    expect((n.x, n.y), (v.figur.x, v.figur.y));
    await szene.dispose();
  });

  testWidgets('Die Tafel zeigt Worte nur, wenn man nah genug ist', (t) async {
    final g = gespraech();
    await t.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      supportedLocales: L.supportedLocales,
      localizationsDelegates: L.localizationsDelegates,
      theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
      home: Scaffold(body: LauschTafel(g, nameVon: (id) => 'Person $id')),
    ));
    g.schritt(0.05, 9.5, 13.5);
    await t.pump();
    expect(find.text('Geh näher heran, aber bleib aus den gelben Blickfeldern.'), findsOneWidget);
    for (var i = 0; i < 20; i++) {
      g.schritt(0.05, 4.2, 14.4);
    }
    await t.pump();
    expect(find.text('Person a'), findsOneWidget);
    for (var i = 0; i < 200 && g.ende == null; i++) {
      g.schritt(0.05, 5.6, 12.5);
    }
    await t.pump();
    expect(find.text('Man hat dich bemerkt.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
