// Bildwerkstatt: ein Nachteinsatz mit seiner echten Oberfläche.
// Aufruf: EINSATZ=ravensmoor_1,… [GERAET=pc] flutter test tool/bild/einsatz_bogen_test.dart
//   →  build/bild/einsatz_<id>_<gerät>_<schritt>.png
// RUF=<Sekunden> macht neben dem Detektiv Lärm und zeigt danach, was die Wachen dazu sagen.
// ORT=x,y stellt den Detektiv dorthin, ORT=auto neben jede Aufgabe, WARTE=<Sekunden> lässt vorher Zeit vergehen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/einsatz/einsatz_seite.dart';
import 'package:mordakte/game/input/erste_schritte.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';

import '../../test/einsatz/roboter.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

/// Mit ERSTMALS=1 oder ERSTMALS=2 steht der erste oder zweite Hinweis für Neulinge im Bild.
MetaStore _stand() {
  final m = MetaStore.memory(), wie = Platform.environment['ERSTMALS'];
  if (wie != null) m.setzeHinweise(true);
  if (wie == '2') m.hinweisGelesen(ErsteSchritte.laufen);
  return m;
}

const _geraete = {'hoch': Size(390, 844), 'quer': Size(844, 390), 'pc': Size(1440, 810)};

void main() {
  setUpAll(() async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  final auto = Platform.environment['ORT'] == 'auto';
  final orte = auto ? null : Platform.environment['ORT']?.split(';').map((o) => o.split(',').map(double.parse).toList()).toList();
  final warte = double.parse(Platform.environment['WARTE'] ?? '6');
  for (final id in (Platform.environment['EINSATZ'] ?? 'ravensmoor_1').split(',')) {
    for (final g in _geraete.entries) {
      final akte = id.replaceFirst(RegExp(r'_\d+$'), '');
      if (!(Platform.environment['GERAET'] ?? 'quer').split(',').contains(g.key)) continue;
      testWidgets('Einsatz $id ${g.key}', (t) async {
        if (g.key == 'pc') debugDefaultTargetPlatformOverride = TargetPlatform.linux;
        t.view.physicalSize = g.value * 2;
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        final e = einsaetzeVon(akte).firstWhere((e) => e.id == id);
        final rahmen = GlobalKey();
        await t.pumpWidget(
          RepaintBoundary(
            key: rahmen,
            child: ChangeNotifierProvider<MetaStore>.value(
              value: _stand(),
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                locale: const Locale('de'),
                localizationsDelegates: L.localizationsDelegates,
                supportedLocales: L.supportedLocales,
                theme: buildMordakteTheme(akte: AkteStil.fuer(akte)),
                home: EinsatzSpiel(einsatz: e, daten: klassenDaten(akte), merker: {...?Platform.environment['MERKER']?.split(',')}, onFertig: (_) {}, onRaus: () {}),
              ),
            ),
          ),
        );
        final spiel = t.state<EinsatzSpielState>(find.byType(EinsatzSpiel)), karte = spiel.karte;
        Future<void> laufe(double s) async {
          for (var i = 0; i < s * 30; i++) {
            await t.pump(const Duration(milliseconds: 33));
          }
        }

        Future<void> bild(String name) async {
          await t.runAsync(() async {
            final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: g.key == 'pc' ? 1 : 2);
            final png = await b.toByteData(format: ui.ImageByteFormat.png);
            Directory('build/bild').createSync(recursive: true);
            File('build/bild/einsatz_${id}_${g.key}_$name.png').writeAsBytesSync(png!.buffer.asUint8List());
            b.dispose();
          });
        }

        karte.ducken();
        await laufe(warte);
        await bild('0_start');
        if (auto) {
          for (final a in e.aufgaben) {
            final (ax, ay) = karte.platz(a.ort)!;
            final frei = [
              for (final (dx, dy) in const [(0, 1), (1, 0), (-1, 0), (0, -1), (0, 0)])
                if (karte.raster.canStand(ax.floor() + dx + 0.5, ay.floor() + dy + 0.5, 0.28)) (ax.floor() + dx + 0.5, ay.floor() + dy + 0.5),
            ].first;
            karte.setzeDetektiv(frei.$1, frei.$2);
            await laufe(1.6);
            await bild(a.id);
          }
        }
        for (final (i, o) in (orte ?? const <List<double>>[]).indexed) {
          karte.setzeDetektiv(o[0], o[1]);
          await laufe(o.length > 2 ? o[2] : 1.6);
          await bild('ort$i');
        }
        if (Platform.environment['RUF'] case final s?) {
          await t.runAsync(karte.rufe.laden);
          final (x, y) = karte.detektivOrt;
          karte.wache.laerm(x, y, 30);
          for (final teil in s.split(',')) {
            await laufe(double.parse(teil));
            await bild('ruf_$teil');
          }
        }
        if (Platform.environment['MELDUNG'] != null) {
          karte.erledige(karte.offeneAufgaben.first);
          await laufe(0.6);
          await bild('meldung');
        }
        await t.pumpWidget(const SizedBox());
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }
}
