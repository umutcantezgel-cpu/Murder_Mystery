// Zwei Partien, in denen jemand etwas vor allen anderen versteckt: Auf dem großen Bildschirm steht nie, wo die Elster ist
// oder wer gräbt, bevor es vorbei ist.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/maulwurf/bericht.dart';
import 'package:mordakte/maulwurf/seite.dart';
import 'package:mordakte/maulwurf/teile.dart';
import 'package:mordakte/maulwurf/tisch.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/vogelfrei/brett.dart';
import 'package:mordakte/vogelfrei/flucht.dart';
import 'package:mordakte/vogelfrei/gegner.dart';
import 'package:mordakte/vogelfrei/runde_seite.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../alibi/tischgast.dart';
import '../geschichte/bank_hilfe.dart';
import '../maulwurf/maulwurf_hilfe.dart';
import '../party_widgets/hilfe.dart';
import '../vogelfrei/vogel_hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  Future<void> warte(WidgetTester t, int mal) async {
    for (var i = 0; i < mal; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 6)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<Bankrunde> buehne(WidgetTester t, int leute, String spiel, Widget Function(Bankrunde b) seite) async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(1600, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef()), ('Yusuf', LookDef()), ('Frieda', LookDef()), ('Lina', LookDef()), ('Tom', LookDef())].sublist(0, leute), alsBuehne: true)))!;
    b.ben.beginne(RundenKapitel.spiel(spiel));
    await warte(t, 4);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: MetaStore.memory()..name = 'Bühne',
        child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: AkteThema(akte: spiel, child: seite(b))),
      ),
    );
    await warte(t, 8);
    return b;
  }

  List<String> texte(WidgetTester t) => [for (final r in t.widgetList<RichText>(find.byType(RichText))) r.text.toPlainText()];

  Future<void> ab(WidgetTester t, Bankrunde b) async {
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
    await t.pump(const Duration(seconds: 12));
  }

  testWidgets('„Vogelfrei“ zeigt nie, wo die Elster gerade ist und wohin sie will', (t) async {
    final vorrat = fluchtvorrat();
    final b = await buehne(t, 4, RundenKapitel.vogelfrei, (b) => Vogeltisch(runde: b.ben, vorrat: vorrat, saat: 5));
    final gaeste = [for (final g in b.gaeste) Tischgast<Flucht>(g.runde, RundenKapitel.vogelfrei, () => Flucht(vorrat.europa.netz, vorrat.fassung))];
    for (final g in gaeste) {
      g.setzDich();
    }
    await warte(t, 12);
    gaeste.first.folge.bestehe(['los', 5, Fluchtplan.fuer([0, 1, 2]).alsListe(), 0, 0, vorrat.fassung]);
    await warte(t, 8);
    final seite = t.state<VogeltischState>(find.byType(Vogeltisch)), koepfe = {for (final g in gaeste) g: Gegner(g.tisch, schlau: 2)};
    final dieb = gaeste.firstWhere((g) => g.tisch.platz(g.id) == g.tisch.elster), ehrlich = gaeste.firstWhere((g) => g != dieb);
    var geprueft = 0;
    void schau() {
      if (!seite.tisch.laeuft) return;
      final brett = t.widget<Brett>(find.byType(Brett));
      expect(brett.film, isFalse);
      expect((brett.lage.elster, brett.lage.feder, brett.lage.weg.length, brett.lage.nah.length + brett.lage.fern.length + brett.lage.frei.length, brett.lage.ahnung.length), (null, null, 0, 0, 0));
      geprueft++;
    }

    for (var i = 0; i < 900 && seite.tisch.laeuft; i++) {
      final f = seite.tisch;
      schau();
      // Auch wenn ihr Handy es meldet: Was die Elster überlegt, malt niemand auf die Karte.
      dieb.runde.winke(['plant', f.schritt, 0, f.weg.lastOrNull?.ort ?? 'wien', '']);
      await warte(t, 3);
      expect(seite.plaene, isEmpty);
      if (f.phase == Fluchtphase.elster) {
        dieb.folge.bestehe(koepfe[dieb]!.zug());
      } else {
        for (final g in gaeste.where((g) => g != dieb)) {
          final x = g.tisch, ich = x.platz(g.id)!;
          if (x.phase != Fluchtphase.polizei || !x.fehlen.contains(ich)) continue;
          final offen = x.figurenVon(ich).where((i) => !x.gefahren.contains(i)), zug = koepfe[g]!.zug();
          g.folge.bestehe(offen.isEmpty ? ['fertig', x.schritt] : (zug.first == 'fahr' && offen.contains(zug[2]) ? zug : ['fahr', x.schritt, offen.first, x.steht[offen.first], '']));
          await warte(t, 2);
          schau();
        }
      }
      await warte(t, 3);
    }
    expect((seite.tisch.laeuft, geprueft > 20, ehrlich.tisch.laeuft), (false, true, false));
    await ab(t, b);
  }, timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('„Maulwurf im Haus“ zeigt bis zum Schluss nie, wer gräbt und worum es in einem Fund geht', (t) async {
    final vorrat = maulwurfvorrat('de'), w = math.Random(3);
    final b = await buehne(t, 6, RundenKapitel.maulwurf, (b) => MaulwurfTisch(runde: b.ben, vorrat: vorrat, saat: 3));
    final gaeste = [for (final g in b.gaeste) Tischgast<Maulwurftisch>(g.runde, RundenKapitel.maulwurf, () => Maulwurftisch(vorrat.fassung, vorrat.orte.length))];
    for (final g in gaeste) {
      g.setzDich();
    }
    await warte(t, 12);
    gaeste.first.folge.bestehe(['los', 3, 2, 0, [0, 1, 2, 3, 4], vorrat.fassung]);
    await warte(t, 8);
    final seite = t.state<MaulwurfTischState>(find.byType(MaulwurfTisch)), l = L.of(seite.context);
    final rollen = {for (final r in seite.tisch.rollen) rollenname(l, r)}..remove(rollenname(l, Rolle.laterne)), geprueft = <Maulwurfphase>{};
    void schau() {
      final x = seite.tisch;
      if (!x.laeuft || x.phase == Maulwurfphase.rollen || x.phase == Maulwurfphase.jagd) return;
      geprueft.add(x.phase);
      expect([for (final art in [Enthuellung, Wahrheitsblatt, Einsatzkarten, Rollenliste]) if (find.byType(art).evaluate().isNotEmpty) art], isEmpty);
      final da = texte(t);
      for (final r in rollen) {
        expect(da.where((x) => RegExp('(^|[^\\p{L}])${RegExp.escape(r)}([^\\p{L}]|\$)', unicode: true).hasMatch(x) && !x.contains(l.maul_titel)), isEmpty, reason: 'Auf der Bühne steht „$r“ (${x.phase.name})');
      }
      // Wer schon abgegeben hat, bekommt einen Haken. Beim Einsatz nicht: Wer lange zögert, soll es selbst erklären.
      if (x.phase == Maulwurfphase.lesen && x.jetzt.gezeigt.isNotEmpty) {
        final text = fundtext(l, x, x.jetzt, Maulwurftisch.fundIn(x.nacht)!);
        expect(da.where((x) => x.contains(text)), isEmpty);
      }
    }

    for (var i = 0; i < 600 && seite.tisch.laeuft; i++) {
      schau();
      for (final g in gaeste) {
        final zug = zugVon(g.tisch, g.id, w, lust: 0.4);
        if (zug == null) continue;
        g.folge.bestehe(zug);
        await warte(t, 2);
        schau();
      }
      await warte(t, 2);
    }
    expect(seite.tisch.laeuft, isFalse);
    expect(geprueft, containsAll([Maulwurfphase.wahl, Maulwurfphase.abstimmung, Maulwurfphase.urteil, Maulwurfphase.einsatz, Maulwurfphase.ergebnis]));
    await warte(t, 10);
    expect(find.byType(Enthuellung), findsOneWidget);
    await ab(t, b);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
