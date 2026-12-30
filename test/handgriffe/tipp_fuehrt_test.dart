import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/zustand.dart';

import 'probe.dart';
import 'szenen.dart';

/// Wer mit Tasten spielt und einen Tipp holt, wird gleich dorthin geführt, wo es leuchtet.
void main() {
  const szenen = {
    'nahaufnahme': schreibtischSzene, 'brief': briefSzene, 'birnen': birnenSzene, 'bilderreihe': bilderreiheSzene, 'kette': kettenSzene, 'krapfen': krapfenSzene, //
    'steckdosen': steckdosenSzene, 'klebelade': klebeladeSzene, 'magnettafel': magnettafelSzene, 'souffleur': souffleurSzene, 'zeitraffer': zeitrafferSzene, //
    'haelften': haelftenSzene, 'verteilen': verteilenSzene, 'stoppuhr': stoppuhrSzene, 'kerbzettel': kerbzettelSzene, 'streifen': streifenSzene, 'packen': packenSzene,
  };
  testWidgets('Ein Tipp führt das Fadenkreuz zu dem, was er zeigt', (t) async {
    final gefuehrt = <String>[], daneben = <String>[];
    for (final MapEntry(key: name, value: szene) in szenen.entries) {
      await zeigeHandgriff(t, szene, groesse: const Size(1280, 720), schluessel: ValueKey(name));
      await warte(t);
      final z = t.stateList(find.byWidgetPredicate((w) => w is StatefulWidget)).whereType<HandgriffZustand>().single;
      for (var i = 0; i < (name == 'brief' ? 14 : 3); i++) {
        await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
        await t.pump(const Duration(milliseconds: 60));
        await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
        await t.sendKeyEvent(LogicalKeyboardKey.keyT);
        await t.pump(const Duration(milliseconds: 20));
        final was = z.getippt;
        await warte(t, 10);
        if (was == null || z.getippt != was) continue;
        final da = was is Offset ? (z.zeiger - was).distance < 1 : z.dingBei(z.zeiger) == was;
        (da ? gefuehrt : daneben).add('$name (${z.dingBei(z.zeiger)} statt $was)');
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    }
    printOnFailure('geführt: $gefuehrt');
    expect(daneben, isEmpty);
    expect({for (final g in gefuehrt) g.split(' ').first}, szenen.keys.toSet());
  });
}
