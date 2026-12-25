import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/einmal.dart';
import 'package:mordakte/app/wartebild.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';

class _Probe extends StatefulWidget {
  const _Probe(this.lade, this.onZurueck);
  final Future<String> Function() lade;
  final VoidCallback onZurueck;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> with Inhaltholer<_Probe> {
  String? _text;

  @override
  void initState() {
    super.initState();
    hole(() async {
      final t = await widget.lade();
      if (mounted) setState(() => _text = t);
    });
  }

  @override
  Widget build(BuildContext context) => _text == null ? wartebild(widget.onZurueck) : Text(_text!);
}

void main() {
  final l = lookupL(const Locale('de'));

  testWidgets('Wer wartet, liest das und kann zurück, und nach einem Fehler geht es neu los', (t) async {
    var zurueck = 0;
    final versuche = <Completer<String>>[];
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        theme: buildMordakteTheme(),
        home: _Probe(() => (versuche..add(Completer())).last.future, () => zurueck++),
      ),
    );
    // Wer nicht lange wartet, sieht davon nichts und trifft auch nichts.
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.byKey(const ValueKey('warte-zurueck')), warnIfMissed: false);
    expect(zurueck, 0);
    await t.pump(const Duration(seconds: 2));
    expect(find.text(l.warte_laedt), findsOneWidget);
    expect(find.byKey(const ValueKey('warte-nochmal')), findsNothing);
    await t.tap(find.byKey(const ValueKey('warte-zurueck')));
    expect(zurueck, 1);

    versuche.last.completeError('Netz weg');
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text(l.warte_fehler), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('warte-nochmal')));
    await t.pump();
    expect(versuche.length, 2);
    versuche.last.complete('Da');
    await t.pump();
    await t.pump();
    expect(find.text('Da'), findsOneWidget);
  });

  test('Einmal merkt sich, was geklappt hat, und vergisst einen Fehlschlag', () async {
    var gelesen = 0, kaputt = true;
    final einmal = Einmal<int>();
    Future<int> lies() async {
      gelesen++;
      await Future<void>.value();
      if (kaputt) throw StateError('Netz weg');
      return gelesen;
    }

    // Wer zugleich fragt, bekommt denselben Versuch.
    final erste = [einmal.hole(lies), einmal.hole(lies)];
    for (final e in erste) {
      await expectLater(e, throwsStateError);
    }
    expect(gelesen, 1);
    kaputt = false;
    expect(await einmal.hole(lies), 2);
    expect(await einmal.hole(lies), 2);
    expect(await einmal.hole(lies, 'en'), 3);
  });
}
