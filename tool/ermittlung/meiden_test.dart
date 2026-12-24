// Sucht Fragen und Funde, die man nicht verpassen darf: spielt jedes Kapitel so oft, wie es Züge hat, und lässt dabei jedes Mal
// einen davon liegen, solange es irgend geht. Kommt man dann nicht zum Ende, hängt das Kapitel an etwas, das nur für eine Weile
// da war. Dazu zwanzigmal jemand, der die Hälfte liegen lässt. Danach eilt es ein paar Mal nur dem nächsten Schritt nach, ohne nach links und rechts zu sehen.
//   KAP=geschichte_14 flutter test --no-pub tool/ermittlung/meiden_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/weiter.dart';
import 'package:mordakte/ermittlung/zuege.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Nichts Nötiges geht verloren, wenn man es liegen lässt', () async {
    final alle = await Ermittlungen.verzeichnis();
    final nur = Platform.environment['KAP']?.split(','), saaten = int.parse(Platform.environment['MAL'] ?? '2');
    final mitgenommen = <String>{}, verloren = <String>[];
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: mitgenommen);
      final k = g.kapitel;
      mitgenommen.addAll([for (final f in k.fakten) if (f.bleibt) f.id]);
      if (nur != null && !nur.contains(id)) continue;

      /// Spielt einmal durch und nennt alle Züge; `null`, wenn es nicht zu Ende ging.
      (Set<String> getan, ErmittlungsStand s) spiele(Random zufall, {Set<String> meide = const {}, bool eilig = false}) {
        final s = ErmittlungsStand(k, mitgebracht: g.mitgebracht), gezeigt = <String>{}, getan = <String>{};
        for (var n = 0; !s.zuEnde && n < 3000; n++) {
          final z = zuege(s, gezeigt).toList();
          if (z.isEmpty) break;
          final sonst = [for (final x in z) if (!meide.contains(x.id)) x];
          final schritt = eilig && z.first.art != ZugArt.erzaehlen ? weiter(s)?.id : null;
          final x = z.where((x) => x.id == schritt).firstOrNull ?? (sonst.isEmpty ? z : sonst)[zufall.nextInt(sonst.isEmpty ? z.length : sonst.length)];
          getan.add(x.id);
          x.tu();
        }
        return (getan, s);
      }

      final (zuegeAlle, _) = spiele(Random(0));
      final wo = <String, String>{};
      for (var i = 0; i < saaten; i++) {
        for (final x in zuegeAlle) {
          if (x.startsWith('ereignis:') || x.startsWith('wahl:')) continue;
          final (_, s) = spiele(Random(i), meide: {x});
          if (!s.zuEnde) wo.putIfAbsent(x, () => 'hängt nach ${s.ziele.lastOrNull?.id}');
        }
        final (getan, s) = spiele(Random(i), eilig: true);
        if (!s.zuEnde) wo.putIfAbsent('in Eile', () => 'hängt nach ${s.ziele.lastOrNull?.id}, ausgelassen ${zuegeAlle.difference(getan).where((x) => !x.startsWith('reaktion') && !x.startsWith('gruss')).take(30).join(' ')}');
      }
      for (var i = 0; i < 10 * saaten; i++) {
        final zufall = Random(100 + i), meide = {for (final x in zuegeAlle) if (zufall.nextBool()) x};
        final (getan, s) = spiele(zufall, meide: meide);
        if (!s.zuEnde) wo.putIfAbsent('die Hälfte', () => 'hängt nach ${s.ziele.lastOrNull?.id}, ausgelassen ${zuegeAlle.difference(getan).where((x) => !x.startsWith('reaktion') && !x.startsWith('gruss')).take(30).join(' ')}');
      }
      for (final e in wo.entries) {
        verloren.add('$id: ${e.key} ${e.value}');
        stdout.writeln(verloren.last);
      }
    }
    expect(verloren, isEmpty, reason: verloren.join('\n'));
  }, timeout: Timeout.none);
}
