import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/input/action_button.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

void main() {
  Future<(ProbeSzene, MordakteGame)> oeffne(WidgetTester t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1280, 720);
    addTearDown(t.view.reset);
    MordakteGame.mitStandbild = false;
    addTearDown(() => MordakteGame.mitStandbild = true);
    final s = ProbeSzene(klassenDaten('ravensmoor'));
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: MetaStore.memory()..setzeHinweise(true),
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
          home: Semantics(
            container: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GameView(session: s, ersteSchritte: true),
                Align(
                  alignment: Alignment.topLeft,
                  child: TextButton(onPressed: () {}, child: const Text('Zurück')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 17));
    }
    return (s, t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!);
  }

  testWidgets('Für Vorleser ist der Knopf am PC ein eigener Eintrag und nicht die ganze Seite', (t) async {
    final griff = t.ensureSemantics();
    final (s, spiel) = await oeffne(t);
    spiel.target.value = const ActionTarget(id: 'x', label: 'Untersuchen', kind: 'search', x: 0, y: 0);
    await t.pump();
    final knopf = find.semantics.byLabel(RegExp('Untersuchen')).evaluate().single;
    expect(knopf.rect.width, lessThan(441));
    expect(find.byType(Aktionsleiste), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    s.dispose();
    griff.dispose();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Hat der Browser den Fokus verloren, holt die nächste Lauftaste die Welt zurück', (t) async {
    final (s, spiel) = await oeffne(t);
    // So stellt Flutter den Fokus ab, wenn die Seite ihn im Browser verliert.
    FocusManager.instance.rootScope.requestScopeFocus();
    await t.pump();
    expect(spiel.focusNode!.hasPrimaryFocus, isFalse);
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyD);
    await t.pump();
    expect(spiel.focusNode!.hasPrimaryFocus, isTrue);
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyD);
    await t.pumpWidget(const SizedBox());
    s.dispose();
    debugDefaultTargetPlatformOverride = null;
  });
}
