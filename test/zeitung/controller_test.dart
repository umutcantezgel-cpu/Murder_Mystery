// Die Rätsel der Zeitung am Controller: nur mit Kreuz, A, B, X, Y, LB und RB, wie am Steam Deck.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/zeitung/faelschung_spiel.dart';
import 'package:mordakte/zeitung/kreuzwort_spiel.dart';
import 'package:mordakte/zeitung/zeitung_seite.dart';
import 'package:provider/provider.dart';

import '../../tool/ermittlung/tasten.dart';
import '../abend/online_hilfe.dart' show zeigeImThema;
import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);
  setUp(() {
    Nachtkalender.uhr = () => DateTime(2026, 12, 24, 9);
    Eingabe.pad.value = true;
    FokusRahmen.zeigen();
  });
  tearDown(() {
    Nachtkalender.uhr = DateTime.now;
    Eingabe.pad.value = false;
    FokusRahmen.verbergen();
  });

  Future<void> oeffne(WidgetTester t, String spiel) async {
    rootBundle.clear();
    await zeigeImThema(
      t,
      (_) => ChangeNotifierProvider<MetaStore>.value(value: MetaStore.memory(), child: Tastatur(zurueck: () async => false, child: ZeitungSeite(spiel: spiel, zurueck: '/'))),
      groesse: const Size(1280, 800),
    );
    for (var i = 0; i < 16; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(const Duration(milliseconds: 70));
    }
  }

  testWidgets('Kreuzworträtsel: vom Gitter zu den Buchstaben, schreiben, löschen, prüfen und zurück', (t) async {
    await oeffne(t, 'kreuzwort');
    final raetsel = t.widget<KreuzwortSpiel>(find.byType(KreuzwortSpiel)).raetsel;
    String stand() => t.state<KreuzwortSpielState>(find.byType(KreuzwortSpiel)).stand;
    expect(t.takeException(), isNull);
    expect(primaryFocus!.debugLabel, 'kreuzwort');

    // Das erste Wort, Buchstabe für Buchstabe.
    await taste(t, LogicalKeyboardKey.enter);
    expect(primaryFocus!.debugLabel, 'Buchstabe G');
    final felder = raetsel.felder.first;
    for (final f in felder) {
      expect(await geheZu(t, find.byKey(ValueKey('taste-${raetsel.loesung[f]}'))), isTrue);
      await taste(t, LogicalKeyboardKey.enter);
    }
    expect([for (final f in felder) stand()[f]], [for (final f in felder) raetsel.loesung[f]]);

    // Y zeigt einen Buchstaben, X löscht keinen, der in Tinte dasteht, sondern den letzten aus Bleistift.
    int da() => stand().replaceAll('.', '').length;
    var vorher = da();
    await taste(t, LogicalKeyboardKey.keyN);
    expect(da(), vorher + 1);
    vorher = da();
    await taste(t, LogicalKeyboardKey.keyL);
    expect(da(), vorher - 1);

    // Von den Buchstaben hinauf zu „Prüfen“, mit B zurück ins Gitter, dort laufen wieder die Pfeile.
    expect(await geheZu(t, find.byKey(const ValueKey('kw-pruefen'))), isTrue);
    await taste(t, LogicalKeyboardKey.enter);
    expect(find.byType(SnackBar), findsOneWidget);
    await taste(t, LogicalKeyboardKey.escape);
    expect(primaryFocus!.debugLabel, 'kreuzwort');
    await taste(t, LogicalKeyboardKey.arrowDown);
    expect(primaryFocus!.debugLabel, 'kreuzwort');
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
  });

  testWidgets('Original und Fälschung: Y hilft, A setzt den Stift an', (t) async {
    await oeffne(t, 'bild');
    final bild = t.widget<FaelschungSpiel>(find.byType(FaelschungSpiel));
    expect(find.text('Y'), findsOneWidget);
    await taste(t, LogicalKeyboardKey.keyN);
    for (var i = 0; i < 3; i++) {
      await taste(t, LogicalKeyboardKey.arrowRight);
    }
    await taste(t, LogicalKeyboardKey.enter);
    expect(t.takeException(), isNull);
    expect(bild.bild.unterschiede, isNotEmpty);
    await t.pump(const Duration(seconds: 2));
  });
}
