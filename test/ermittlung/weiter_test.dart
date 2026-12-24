// Wer nur tut, was der Zettel oben sagt, kommt durch jedes Kapitel: Steht kein Ziel da, nennt er den nächsten Schritt.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/weiter.dart';
import 'package:mordakte/ermittlung/zuege.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Der nächste Schritt führt durch jedes Kapitel, ohne Umweg über alles andere', () async {
    final alle = await Ermittlungen.verzeichnis();
    final nur = Platform.environment['KAP']?.split(','), haengt = <String>[];
    final mitgenommen = <String>{};
    var laengste = Duration.zero, wo = '', schritte = 0;
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: mitgenommen);
      mitgenommen.addAll([for (final f in g.kapitel.fakten) if (f.bleibt) f.id]);
      if (nur != null && !nur.contains(id)) continue;
      final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), zufall = Random(1), gezeigt = <String>{};
      for (var n = 0; !s.zuEnde && n < 900; n++) {
        final z = zuege(s, gezeigt).toList();
        if (z.isEmpty) break;
        // Erzählt wird von selbst.
        if (z.first.art == ZugArt.erzaehlen) {
          z[zufall.nextInt(z.length)].tu();
          continue;
        }
        final uhr = Stopwatch()..start();
        final schritt = weiter(s);
        if (uhr.elapsed > laengste) (laengste, wo) = (uhr.elapsed, id);
        if (schritt == null) break;
        final tun = z.where((x) => x.id == schritt.id).firstOrNull;
        if (tun == null) {
          haengt.add('$id: ${schritt.id} steht da, geht aber nicht');
          break;
        }
        schritte++;
        tun.tu();
      }
      if (!s.zuEnde) haengt.add('$id: endet nach ${s.ziele.lastOrNull?.id}');
    }
    // ignore: avoid_print
    print('$schritte Schritte, der längste Blick voraus dauerte ${laengste.inMilliseconds} ms ($wo)');
    expect(haengt, isEmpty, reason: haengt.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('Der Blick voraus lässt den eigenen Stand, wie er ist', () async {
    final g = await (await Ermittlungen.verzeichnis()).lade('geschichte_10', mitgenommen: const {});
    final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht);
    while (s.anstehend != null) {
      s.geschieht(s.anstehend!);
    }
    final vorher = '${s.alsJson()}';
    expect(weiter(s), isNotNull);
    expect('${s.alsJson()}', vorher);
    final Ziel ziel = s.ziele.firstWhere((z) => !s.erreicht(z));
    expect(s.gefuehrt(ziel), isFalse);
    s.fuehre(ziel);
    expect(s.gefuehrt(ziel), isTrue);
    expect(s.mehrHilfe(ziel), isFalse);
    expect(s.hilfen(ziel), ziel.hilfen);
  });
}
