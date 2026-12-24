// Fast jedes Ding in den Kapiteln antwortet, wenn man es anfasst. Das Geräusch gibt es, nichts davon landet im
// Spielstand, und wer sich setzt, kommt auch wieder hoch.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/game/nebenbei.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte_core/mordakte_core.dart' show DetectiveView;
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('In jedem Kapitel antworten die Dinge, und man kommt von jedem Stuhl wieder hoch', () async {
    final alle = await Ermittlungen.verzeichnis();
    var antworten = 0, stuehle = 0;
    for (final kapitel in alle.kapitel) {
      final g = await alle.lade(kapitel, mitgenommen: const {});
      final stand = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
      DetectiveView hier() => karte.world.value!.detectives.first;
      final vorher = '${stand.alsJson()}';
      for (final p in g.daten.szenario.map.props) {
        final n = Nebenbei.von(p), a = n == null ? null : karte.dingAktion(p.x, p.y);
        if (n == null || a == null || a.aktion != n.wort(oberflaeche)) continue;
        if (!n.klang.startsWith('*')) expect(geraeuschNamen.keys, contains(n.klang), reason: a.name);
        antworten++;
        karte.benutzeDing(p.x, p.y);
        if (n != Nebenbei.hinsetzen) {
          expect(karte.regungen.last.x, p.x);
          continue;
        }
        stuehle++;
        expect((hier().x.floor(), hier().y.floor()), (p.x, p.y), reason: '$kapitel: ${a.name}');
        expect(karte.dingAktion(p.x, p.y)?.aktion, oberflaeche.buero_aufstehen);
        karte.benutzeDing(p.x, p.y);
        expect(karte.raster.canStand(hier().x, hier().y), isTrue, reason: '$kapitel: ${a.name}');
      }
      expect('${stand.alsJson()}', vorher, reason: kapitel);
      karte.dispose();
    }
    // ignore: avoid_print
    print('$antworten Dinge antworten, darunter $stuehle Sitzplätze');
    expect(antworten, greaterThan(1500));
  });
}
