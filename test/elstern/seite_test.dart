import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/elstern_seite.dart';
import 'package:mordakte/elstern/jagd.dart';
import 'package:mordakte/elstern/stand.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';

import 'elstern_hilfe.dart';

void main() {
  late MetaStore m;
  ElsternSeiteState seite(WidgetTester t) => t.state(find.byType(ElsternSeite));

  Future<void> warte(WidgetTester t, [int n = 14]) async {
    for (var i = 0; i < n; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> auf(WidgetTester t, {Key? key, DateTime? tag}) async {
    t.view
      ..physicalSize = const Size(390, 844) * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: m,
        child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: ElsternSeite(key: key, zurueck: '/', tag: tag, vorrat: elsternvorrat())),
      ),
    );
    await warte(t);
  }

  Future<void> tippe(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await warte(t);
  }

  bool da(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  /// Fährt der Elster mit dem jeweils ersten passenden Zug nach und greift zu.
  Future<void> jage(WidgetTester t) async {
    for (var i = 0; i < 40 && !seite(t).jagd!.vorbei; i++) {
      final j = seite(t).jagd!;
      if (j.istDa) {
        // Der Gepäckträger verrät, an welchem Gleis sie sitzt.
        if (!j.weissDassDa) await tippe(t, 'els-traeger');
        if (j.vorbei || !j.istDa) continue;
        await tippe(t, 'els-zugriff');
        await tippe(t, 'els-fenster-${j.zug.indexWhere((p) => p.elster)}');
        await tippe(t, 'els-greif-zu');
        continue;
      }
      if (j.stelle < 0 || j.stelle + 1 >= j.fall.weg.length) fail('Vom Weg abgekommen: ${j.stadt}');
      final f = j.netz.schnellste(j.stadt, j.fall.weg[j.stelle + 1].stadt, j.zeit);
      await tippe(t, 'els-tafel');
      seite(t).steigEin(f);
      await warte(t);
      await tippe(t, 'els-wahl-0');
      await tippe(t, 'els-aussteigen');
    }
  }

  testWidgets('Der erste Fall, vom Kursbuch bis ins Fundbüro', (t) async {
    m = MetaStore.memory();
    await auf(t);
    await tippe(t, 'els-naechster');
    expect(da('els-blatt-seite-0'), isTrue);
    await tippe(t, 'els-zum-auftrag');
    await tippe(t, 'els-los');
    expect(seite(t).jagd!.stadt, 'paris');
    await tippe(t, 'els-ort-0');
    await tippe(t, 'els-wohin');
    await tippe(t, 'els-wer');
    expect(seite(t).jagd!.notizen, isNotEmpty);
    await tippe(t, 'els-in-die-stadt');

    // Weg und wieder da: Die Jagd geht an derselben Stelle weiter.
    final zeit = seite(t).jagd!.zeit;
    await auf(t, key: const ValueKey('neu'));
    expect(da('els-weiter'), isTrue);
    await tippe(t, 'els-weiter');
    expect(seite(t).jagd!.zeit, zeit);

    await jage(t);
    expect(seite(t).jagd!.ausgang, Ausgang.gefasst);
    expect(da('els-gefasst'), isTrue);
    expect(m.elstern.gefasst, 1);
    expect(m.elstern.beute, {'paris'});
    expect(m.elstern.jagd, isNull);
    expect(m.elstern.kilometer, greaterThan(300));

    // Der zweite Fall kommt ohne Vorlesen.
    await tippe(t, 'els-gleich-weiter');
    expect(da('els-auftrag-seite'), isTrue);
  });

  testWidgets('Die Jagd des Tages zählt für den Tag, und wer zu spät kommt, darf noch einmal', (t) async {
    m = MetaStore.memory();
    final tag = DateTime(2026, 12, 30);
    await auf(t, tag: tag);
    await tippe(t, 'els-los');
    final j = seite(t).jagd!;
    j.vergehe(j.fall.frist);
    seite(t).zumEnde();
    await warte(t);
    expect(da('els-entwischt'), isTrue);
    expect(m.elstern.tag('2026-12-30') ?? 0, 0);
    await tippe(t, 'els-nochmal');
    await tippe(t, 'els-los');
    await jage(t);
    expect(m.elstern.tag('2026-12-30'), greaterThan(0));
  });

  testWidgets('Nach dreißig Fällen hält der Zug', (t) async {
    m = MetaStore.memory();
    final v = elsternvorrat();
    for (var k = 0; k < Auftrag.kapitelzahl; k++) {
      m.elstern.merkeGelesen(k + 1);
      for (var n = 0; n < Auftrag.jeKapitel; n++) {
        final a = Auftrag.kapitel(k, n), j = Jagd(Fall.lose(v.netz, v.zeichen, saat: a.saat, stufe: a.stufe, start: a.start, dieb: a.dieb));
        j.ausgang = Ausgang.gefasst;
        m.elstern.merke(a, j, 100);
      }
    }
    // Dreiundzwanzig Elstern, jede kommt in der Geschichte einmal dran.
    expect(m.elstern.kartei, hasLength(23));
    await auf(t);
    await tippe(t, 'els-zum-halt');
    await tippe(t, 'els-halt-los');
    await tippe(t, 'els-halt-hebel');
    await warte(t, 60);
    await tippe(t, 'els-halt-weiter');
    expect(m.elstern.ende, isTrue);
    expect(da('els-blatt-seite-10'), isTrue);
  });
}
