// Schonung im Browser: Dort malt jedes Bild die ganze Seite neu. Darum bestellt
// das lebende Porträt keine Bilder auf Vorrat, die Spielwelt zeichnet im Stand
// seltener, beim Laufen voll, und hinter einem Fenster gar nicht mehr. Einen
// neuen Ort malt sie in Schritten statt in einem einzigen langen Bild.
// ignore_for_file: invalid_use_of_protected_member
import 'dart:ui' show FrameTiming;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/ruhiger_takt.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import 'hilfe.dart';

const _bild = Duration(microseconds: 16667);

void main() {
  setUp(() => Schonung.an = true);
  tearDown(() => Schonung.an = false);

  testWidgets('Lebendes Porträt: kein Bild auf Vorrat, spricht aber weiter', (t) async {
    Ruhetakt.uhr = () => t.binding.clock.now().microsecondsSinceEpoch;
    const look = LookDef(coat: '#30406a', hat: 'none', hair: '#5a3a20');
    await t.pumpWidget(const Center(child: LebendesPortrait(look: look, spricht: true)));
    await t.pump();
    var regungen = 0;
    void zaehle() => regungen++;
    final maler = t.widget<CustomPaint>(find.byType(CustomPaint)).painter!..addListener(zaehle);
    for (var i = 0; i < 300; i++) {
      await t.pump(_bild);
      expect(t.hasRunningAnimations, isFalse, reason: 'kein Ticker');
    }
    expect(regungen, inInclusiveRange(20, 101), reason: 'der Mund bewegt sich, höchstens zwanzigmal in der Sekunde');
    maler.removeListener(zaehle);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Zwei endlose Animationen teilen sich zwanzig Bilder in der Sekunde', (t) async {
    Ruhetakt.uhr = () => t.binding.clock.now().microsecondsSinceEpoch;
    final a = GlobalKey<_DrehtState>(), b = GlobalKey<_DrehtState>();
    await t.pumpWidget(Column(children: [_Dreht(key: a)]));
    await t.pump(const Duration(milliseconds: 23));
    await t.pumpWidget(Column(children: [_Dreht(key: a), _Dreht(key: b)]));
    final bilder = <Duration>{};
    for (final d in [a, b]) {
      d.currentState!.dreht.addListener(() => bilder.add(t.binding.currentFrameTimeStamp));
    }
    for (var i = 0; i < 120; i++) {
      await t.pump(_bild);
    }
    expect(bilder.length, inInclusiveRange(30, 42));
    expect(a.currentState!.dreht.value, closeTo(0.5, 0.05), reason: 'zwei von vier Sekunden');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Spielwelt: Stand seltener, Laufen voll, verdeckt gar nicht', (t) async {
    final s = PartySitzung(akteDaten('schlosskeller'), wuerfel: const FesterWuerfel.neutral());
    s.einrichten(rollen: 7, detektiv: 'w', code: FallCode.fuerPfad(s.kanon.pfade.first, s.kanon.pfade).code);
    spieleBis(s, PartyPhase.entscheidungen);
    final karte = PartyKartenSession(s);
    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    Future<int> bilder(int n) async {
      final vorher = game.gezeichnet;
      for (var i = 0; i < n; i++) {
        await t.pump(_bild);
      }
      return game.gezeichnet - vorher;
    }

    // Der Ort entsteht in Schritten: der nächste erst, wenn der Browser ein fertiges Bild meldet.
    await bilder(30);
    expect(game.bereit.value, isFalse, reason: 'ohne Meldung kein nächster Schritt');
    var schritte = 0;
    for (; !game.bereit.value && schritte < 200; schritte++) {
      final jetzt = t.binding.currentSystemFrameTimeStamp.inMicroseconds;
      t.binding.platformDispatcher.onReportTimings!([
        FrameTiming(vsyncStart: jetzt, buildStart: jetzt, buildFinish: jetzt, rasterStart: jetzt, rasterFinish: jetzt + 50000, rasterFinishWallTime: jetzt + 50000),
      ]);
      await bilder(1);
    }
    expect(schritte, inInclusiveRange(4, 199));

    await bilder(300);
    expect(await bilder(60), inInclusiveRange(12, 32));

    final start = game.eigenePosition;
    [
      for (var x = 0; x < 30; x++)
        for (var y = 0; y < 30; y++) Offset(x + 0.5, y + 0.5),
    ].where((p) => (p - start).distance > 4).firstWhere((p) => game.tippen(game.worldToScreen(p.dx, p.dy)));
    await bilder(6);
    expect(await bilder(20), greaterThanOrEqualTo(18));
    expect(game.eigenePosition, isNot(start));

    game.verdeckt = true;
    await bilder(400);
    expect(await bilder(60), 0);
    expect((game.eigenePosition - start).distance, greaterThan(1));
    // Hinter dem Fenster versetzt, danach meldet die Karte noch oft ihre Welt.
    karte.stelleDetektiv(start.dx, start.dy);
    await bilder(60);
    game.verdeckt = false;
    await bilder(2);
    expect((game.eigenePosition - start).distance, lessThan(0.3), reason: 'steht gleich dort, statt durch die Wände zu gleiten');
    expect(await bilder(60), greaterThan(8), reason: 'lebt wieder');
    await t.pumpWidget(const SizedBox());
    karte.dispose();
  });
}

class _Dreht extends StatefulWidget {
  const _Dreht({super.key});

  @override
  State<_Dreht> createState() => _DrehtState();
}

class _DrehtState extends State<_Dreht> with RuhigerTakt {
  late final dreht = AnimationController(vsync: ruhig, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    dreht.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: dreht, child: const SizedBox(width: 10, height: 10));
}
