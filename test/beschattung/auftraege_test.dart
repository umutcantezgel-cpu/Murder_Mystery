import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/schleichen.dart';

import 'hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final nur = Platform.environment['AUFTRAG'];
  for (final a in auftraege()) {
    if (nur != null && nur != a.id) continue;
    for (var i = 0; i < a.abschnitte.length; i++) {
      test('${a.id} $i ist mit Geduld zu schaffen', () async {
        final p = Probespieler(a, abschnitt: i);
        final ende = p.spiele();
        final bericht = '${p.protokoll.join('\n')}\nEnde $ende nach ${p.gang.zeit.toStringAsFixed(0)} s, gestutzt ${p.karte.stutzer}, Bilder ${p.bilder}';
        if (Platform.environment['ZEIG'] != null) stdout.writeln(bericht);
        expect(ende, SchleichEnde.gelungen, reason: bericht);
        expect(p.karte.stutzer, 0, reason: bericht);
        final hier = {
          for (final l in p.gang.alle)
            for (final s in l.stationen) ?s.moment,
        };
        for (final m in hier.where((m) => a.augenblicke[m]!.wichtig)) {
          expect(p.bilder[m] ?? 0, greaterThanOrEqualTo(2), reason: '$m\n$bericht');
        }
        await p.karte.dispose();
      });
    }
  }
}
