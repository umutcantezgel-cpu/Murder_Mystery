// Während „Die Folgen eures Moments“ zu lesen sind, liegt die Karte schon dahinter. Wer dort B drückte, steuerte unsichtbar
// dahinter weiter, begann vielleicht einen Zug, und der Abend blieb stehen.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/party/bildschirme/karte.dart';
import 'package:mordakte/stil/eingabe.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/widgets/m_fokus_fang.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'einfluss_hilfe.dart';
import 'hilfe.dart';

void main() {
  testWidgets('Bei den Folgen des Moments bleiben die Tasten vor der Karte', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    Eingabe.pad.value = true;
    addTearDown(() {
      t.view.reset();
      Eingabe.pad.value = false;
      FokusRahmen.verbergen();
    });
    final s = einflussSitzung();
    einflussBis(s, PartyPhase.gespraeche);
    alleZiehen(s);
    spieleBis(s, PartyPhase.entscheidungen);
    expect(s.folgenOffen, isTrue);

    await t.pumpWidget(MaterialApp(
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      locale: const Locale('de'),
      builder: (_, kind) => MediaQuery(
        data: const MediaQueryData(size: Size(1280, 800), disableAnimations: true, navigationMode: NavigationMode.directional),
        child: Tastatur(zurueck: () async => false, child: FokusRahmen(child: kind!)),
      ),
      home: Scaffold(body: KartenBildschirm(sitzung: s)),
    ));
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      for (var i = 0; i < 3; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pump(const Duration(milliseconds: 300));
    for (final k in [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.escape, LogicalKeyboardKey.keyL, LogicalKeyboardKey.enter, LogicalKeyboardKey.escape, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.escape]) {
      if (!s.folgenOffen) break;
      await taste(k);
      expect(s.vorschlag ?? s.zug, isNull, reason: 'Hinter den Folgen beginnt kein Zug');
      expect(MFokus.inSzene(primaryFocus!), isFalse, reason: 'Nach ${k.keyLabel} gehören die Tasten nicht der Karte dahinter');
    }
    for (var i = 0; i < 6 && s.folgenOffen; i++) {
      await taste(i.isEven ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.enter);
    }
    expect(s.folgenOffen, isFalse, reason: '„Zur Ermittlung“ ist mit den Tasten zu erreichen');
    await t.pumpWidget(const SizedBox());
  });
}
