import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/stil/stil.dart';

/// Die Zurück-Geste schließt erst das Fenster obenauf, auf einer Karte fragt sie einmal nach.
void main() {
  testWidgets('Fenster zu, dann nachfragen, dann hinaus', (t) async {
    var offen = true, raus = 0;
    late StateSetter neu;
    final aussen = FocusNode();
    addTearDown(aussen.dispose);
    // Wie in der App: Der Router hört auf die Geste, `Tastatur` kommt ihm zuvor.
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => StatefulBuilder(
            builder: (context, setState) {
              neu = setState;
              return Scaffold(
                body: MZweimalZurueck(
                  vorher: () => false,
                  onRaus: () => raus++,
                  hinweis: 'Noch einmal',
                  child: Stack(
                    children: [
                      Focus(focusNode: aussen, autofocus: true, child: const SizedBox.expand()),
                      if (offen) MFokusFang(onZurueck: () => neu(() => offen = false), child: const Center(child: Text('Notizbuch'))),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(MaterialApp.router(theme: buildMordakteTheme(), routerConfig: router, builder: (context, kind) => Tastatur(zurueck: router.routerDelegate.popRoute, child: kind!)));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect((find.text('Notizbuch').evaluate().length, find.text('Noch einmal').evaluate().length, raus), (0, 0, 0));
    await t.binding.handlePopRoute();
    await t.pump();
    expect(find.text('Noch einmal'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
    expect(find.text('Noch einmal'), findsNothing, reason: 'Wer wartet, wird neu gefragt');
    await t.binding.handlePopRoute();
    await t.pump();
    expect(raus, 0);
    await t.binding.handlePopRoute();
    expect(raus, 1);
    await t.pumpWidget(const SizedBox());
  });
}
