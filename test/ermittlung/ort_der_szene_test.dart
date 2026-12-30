// Eine Szene spielt dort, wo ihr Text spielt: Der Detektiv steht von der ersten Zeile an an ihrem Ort (`zu`), oder ab
// der Zeile, mit der man losgeht (`ab`). Vorher las man vom Garten und sah bis zum Ende das alte Zimmer.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:provider/provider.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;
import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  // Beide in einem Test: Was einmal geladen ist, gehört der Uhr des Tests, der es geladen hat.
  testWidgets('Der Detektiv steht dort, wo der Text spielt, und keine Zeile früher', (t) async {
    for (final (kapitel, von, ereignis, ziel, ab) in const [
      ('abendfrieden_06', (14.5, 14.5), 'e_bahnen', Offset(16.5, 19.5), 0),
      ('nachtexpress_06', (24.5, 3.5), 'e_platz', null, 1),
    ]) {
      final meta = MetaStore.memory()..merkeErmittlung(kapitel, {'merkmale': ['m_vorspann'], 'fehler': 0, 'sekunden': 60, 'stelle': [von.$1, von.$2]});
      await zeigeImThema(t, (_) => ChangeNotifierProvider<MetaStore>.value(value: meta, child: Tastatur(zurueck: () async => false, child: ErmittlungSeite(kapitel: kapitel))), groesse: const Size(1280, 720));
      GameView? welt() => t.widgetList<GameView>(find.byType(GameView)).firstOrNull;
      for (var i = 0; i < 400 && welt()?.steuerung != true; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump(const Duration(milliseconds: 400));
      }
      final karte = welt()!.session as ErmittlungsKarte, e = karte.stand.kapitel.ereignisse.firstWhere((e) => e.id == ereignis);
      expect(e.ab, ab);
      final vorher = karte.wo;
      for (final w in e.wenn) {
        karte.stand.merke(w);
      }
      // Die Seite sieht nach, sobald wieder ein Fenster zugeht: Das Notizbuch auf und zu.
      for (var i = 0; i < 40 && !karte.stand.weiss('ereignis:$ereignis'); i++) {
        await t.sendKeyEvent(i.isEven ? LogicalKeyboardKey.keyN : LogicalKeyboardKey.escape);
        await t.pump(const Duration(milliseconds: 400));
      }
      expect(karte.stand.weiss('ereignis:$ereignis'), isTrue);
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byType(Lesung), findsOneWidget);
      for (var zeile = 0; zeile < e.zeilen.length; zeile++) {
        if (zeile < ab) {
          expect(karte.wo, vorher, reason: '$kapitel, Zeile ${zeile + 1}: noch nicht losgegangen');
        } else {
          expect((karte.wo - vorher).distance, greaterThan(2), reason: '$kapitel, Zeile ${zeile + 1}: schon dort');
          if (ziel != null) expect((karte.wo - ziel).distance, lessThan(1.5));
        }
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump(const Duration(milliseconds: 100));
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    }
  });
}
