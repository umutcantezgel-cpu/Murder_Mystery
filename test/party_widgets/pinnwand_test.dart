// Die Pinnwand der Ermittlung: am PC hängen im Zwischenresümee und bei der Anklage alle Funde, auf
// dem Handy bleibt es beim Notizbuch.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/anklage.dart';
import 'package:mordakte/party/bildschirme/resuemee.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/pinnwand.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

void main() {
  testWidgets('am PC hängt jeder Fund an der Wand, auf dem Handy nicht', (t) async {
    late final PartyDaten d;
    await t.runAsync(() async => d = await PartyDaten.laden(rootBundle, fall: 'ravensmoor'));
    addTearDown(t.view.reset);
    t.view.devicePixelRatio = 1;
    Future<void> zeige(Widget seite, Size g, {double schrift = 1}) async {
      t.view.physicalSize = g;
      await t.pumpWidget(rahmen(MediaQuery(
        data: MediaQueryData(size: g, disableAnimations: true, textScaler: TextScaler.linear(schrift)),
        child: KeyedSubtree(key: UniqueKey(), child: seite),
      )));
      await t.pump();
      expect(t.takeException(), isNull);
    }

    final s = PartySitzung(d)..einrichten(rollen: 5, detektiv: 'w', solo: true);
    for (final (phase, seite) in [(PartyPhase.resuemee, ResuemeeBildschirm(sitzung: s)), (PartyPhase.anklage, AnklageBildschirm(sitzung: s))]) {
      spieleBis(s, phase);
      final funde = [for (final f in s.funde.entries) if (f.value.isNotEmpty) f];
      expect(funde, isNotEmpty);
      for (final schrift in [1.0, 1.6]) {
        await zeige(seite, const Size(1280, 800), schrift: schrift);
        if (phase == PartyPhase.anklage) await zurAnklage(t);
        await antippen(t, find.byKey(const ValueKey('zur-fallwand')));
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull);
        final wand = find.byType(Pinnwand);
        for (final f in funde) {
          expect(find.descendant(of: wand, matching: find.text(f.value.first.text)), findsOneWidget, reason: '$phase ${f.key}');
        }
      }
      await zeige(seite, const Size(390, 844));
      expect(find.byType(Pinnwand), findsNothing, reason: 'Die Fallwand ist eine eigene Seite');
    }
  });
}
