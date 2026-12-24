// Am Handy schließt das System die App, wann es will, auch mitten in einer Szene. Beim nächsten Mal muss sie sich
// wiederfinden lassen: in jedem Kapitel, bei jedem Zug, aus dem gespeicherten Stand.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/szenen.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/zuege.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Jede unterbrochene Szene beginnt nach dem Neustart noch einmal', () async {
    final alle = await Ermittlungen.verzeichnis();
    final fehlt = <String>[];
    var szenen = 0, umzuege = 0;
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: const {});
      final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), gezeigt = <String>{};
      for (var n = 0; !s.zuEnde && n < 3000; n++) {
        final z = zuege(s, gezeigt).firstOrNull;
        if (z == null) break;
        final e = s.anstehend;
        s.offeneSzene = null;
        z.tu();
        if (s.offeneSzene == null) continue;
        szenen++;
        final wieder = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht, stand: (jsonDecode(jsonEncode(s.alsJson())) as Map).cast());
        final x = abgebrochen(wieder);
        if (x == null || x.szene.zeilen.isEmpty) {
          fehlt.add('$id: ${s.offeneSzene}');
        } else if (e?.zu != null && s.offeneSzene == 'ereignis:${e!.id}') {
          umzuege++;
          if (x.zu == null) fehlt.add('$id: ${s.offeneSzene} bringt niemanden mehr hin');
        }
        wieder.dispose();
      }
      s.dispose();
    }
    expect(fehlt, isEmpty);
    expect(szenen, greaterThan(5000));
    expect(umzuege, greaterThan(50));
  }, timeout: Timeout.none);
}
