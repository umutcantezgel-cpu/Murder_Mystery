// Bildwerkstatt: „Sag allen Hallo“, die Vorstellung allein zu Fuß. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=siegel GERAET=pc flutter test --no-pub tool/bild/begruessen_bogen_test.dart  →  build/bild/begruessen_<akte>_<gerät>_<bild>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/party/bildschirme/einstimmung.dart';
import 'package:mordakte/party/umhoeren/begruessen.dart';
import 'package:mordakte/party/umhoeren/seite.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/erzaehl_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'pc': Size(1536, 864)};

void main() {
  testWidgets('Begrüßen', (t) async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
    Umhoeren.an = true;
    addTearDown(() => Umhoeren.an = false);
    final umgebung = Platform.environment;
    final akte = umgebung['AKTE'] ?? 'siegel', geraet = umgebung['GERAET'] ?? 'pc';
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = _geraete[geraet]!;
    addTearDown(t.view.reset);
    final s = vorDerVorstellung(akte, rollen: int.parse(umgebung['ROLLEN'] ?? '7')), daten = s.daten;
    final bild = GlobalKey();
    Future<void> laeuft(double sekunden) async {
      for (var i = 0; i < sekunden * 20; i++) {
        await t.pump(const Duration(milliseconds: 50));
        if (i % 20 == 0) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      }
    }

    Future<void> foto(String name) => t.runAsync(() async {
      final b = await (bild.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/begruessen_${akte}_${geraet}_$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });

    await t.pumpWidget(RepaintBoundary(
      key: bild,
      child: MaterialApp(debugShowCheckedModeBanner: false, locale: const Locale('de'), theme: buildMordakteTheme(akte: AkteStil.fuer(akte)), home: Scaffold(body: EinstimmungBildschirm(sitzung: s))),
    ));
    await laeuft(1);
    await foto('0_vorher');
    s.einstimmungWeiter();
    await laeuft(2);
    await foto('1_start');
    final karte = t.widget<GameView>(find.byType(GameView)).session as BegruessKarte;
    final orte = {for (final n in karte.figurenAnsicht().npcs) n.id: (n.x, n.y)};
    void stell(String figur) {
      final (x, y) = orte[daten.npcKennung[figur]]!;
      for (final (dx, dy) in const [(1.4, 1.4), (0.0, 1.8), (1.8, 0.0), (-1.4, -1.4), (-1.8, 0.0), (0.0, -1.8), (1.0, 1.0)]) {
        if (!karte.raster.canStand(x + dx, y + dy, 0.28) || karte.raster.roomAtPos(x + dx, y + dy)?.id != karte.raster.roomAtPos(x, y)?.id) continue;
        return karte.setzeDetektiv(x + dx, y + dy);
      }
    }

    final zweite = karte.leute[1];
    stell(zweite);
    await laeuft(1.6);
    await foto('2_winkt');
    karte.send(Interact(daten.npcKennung[zweite]!));
    await laeuft(2);
    await foto('3_stellt_sich_vor');
    await t.tap(find.byKey(const ValueKey('begruessen-weiter')));
    await laeuft(1.2);
    await foto('4_satz');
    for (final f in [...karte.offene]) {
      karte.send(Interact(daten.npcKennung[f]!));
      await t.pump(const Duration(milliseconds: 50));
      await t.tap(find.byKey(const ValueKey('begruessen-weiter')));
      await t.pump(const Duration(milliseconds: 50));
    }
    await laeuft(1);
    await foto('5_danach');
    await t.pumpWidget(const SizedBox());
    s.dispose();
    await t.pump(const Duration(seconds: 1));
  });
}
