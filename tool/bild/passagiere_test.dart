// Bildwerkstatt: „Blinde Passagiere“, vom Hafen bis zum Logbuch.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/passagiere_test.dart   →  build/bild/pass_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy oder kleiner Bildschirm, SPRACHE=en, NUR=tisch,karte (sonst alles).
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Route;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/passagiere/passagiere_seite.dart';
import 'package:mordakte/passagiere/reise.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/passagiere/passagier_hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';
final _nur = _umgebung['NUR']?.split(',');

void main() {
  setUpAll(echteSchriften);

  void szene(String name, Future<void> Function(Bilder b) tu) {
    if (_nur != null && !_nur!.contains(name)) return;
    testWidgets(name, variant: TargetPlatformVariant.only(_pc ? TargetPlatform.windows : TargetPlatform.android), (t) async {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
      sprache.value = _spr;
      t.view.physicalSize = (_pc ? (_klein ? const Size(1280, 720) : const Size(1440, 900)) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await tu(Bilder(t, name));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  }

  /// Ein Spielstand nach drei geschafften Überfahrten.
  MetaStore weit() {
    final m = MetaStore.memory(), v = passagiervorrat(_spr);
    for (var i = 0; i < 3; i++) {
      final r = Reise(saat: 5 + i, route: Route.values[i], wind: 0, berufe: 8);
      for (var p = 0; p < 7; p++) {
        m.passagiere.merkeGefunden((i * 11 + p * 5) % v.leute.length);
      }
      m.passagiere.merkeEnde(r, geschafft: true);
    }
    m.passagiere.merkeEnde(Reise(saat: 9, route: Route.donau, wind: 1, berufe: 8), geschafft: true);
    return m;
  }

  szene('hafen', (b) async {
    await b.auf(MetaStore.memory());
    await b.bild('neu');
    await b.auf(weit());
    await b.bild('weit');
    await b.runter(500);
    await b.bild('weit_unten');
  });

  szene('routen', (b) async {
    await b.auf(weit());
    await b.tippe('pass-ablegen');
    await b.bild('liste');
    await b.tippe('pass-route-donau');
    await b.tippe('pass-wind-mehr');
    await b.tippe('pass-wind-mehr');
    await b.runter(600);
    await b.bild('wind');
  });

  szene('erste', (b) async {
    await b.auf(MetaStore.memory());
    b.seite.legAb(7);
    await b.bild('karte');
    await b.tippe('pass-stelle-0');
    await b.bild('karte_wahl');
    await b.tippe('pass-kurs');
    await b.bild('station');
    b.seite.zuTisch();
    await b.bild('vorspann');
    await b.tippe('pass-vorspann-zu');
    await b.bild('tisch');
    final a = b.seite.abend!;
    a.hoerZu();
    await b.bild('eins');
    while (a.sicher() == null && a.hoerZu()) {}
    await b.bild('gehoert');
    final wer = a.sicher()!, nicht = [for (var p = 0; p < a.n; p++) if (!a.tisch.blinde.contains(p)) p].first;
    a.waehle(nicht);
    await b.warte();
    await b.tippe('pass-karte');
    await b.bild('gueltig_zu', 3);
    await b.bild('gueltig', 30);
    await b.tippe('pass-karte-weiter');
    a.waehle(wer);
    await b.warte();
    await b.tippe('pass-karte');
    await b.bild('ohne', 30);
    await b.tippe('pass-heuer');
    await b.bild('geschafft', 20);
    await b.runter(900);
    await b.bild('geschafft_unten');
    await b.tippe('pass-morgen');
    await b.bild('morgen');
  });

  szene('gross', (b) async {
    await b.auf(weit());
    b.seite.spieleEinzeln(Tischgroesse.dinner, 4);
    await b.bild('vorspann');
    await b.tippe('pass-vorspann-zu');
    await b.bild('tisch');
    final a = b.seite.abend!;
    for (var i = 0; i < 6; i++) {
      a.hoerZu();
    }
    a
      ..schreibe(2, Zeichen.karte)
      ..schreibe(3, Zeichen.ohne)
      ..schreibe(5, Zeichen.fraglich);
    await b.bild('halb');
    await b.tippe('pass-rat');
    await b.bild('rat');
    await b.tippe('pass-tricks');
    await b.bild('tricks');
  });

  szene('mannschaft', (b) async {
    await b.auf(weit());
    b.seite.legAb(12);
    b.seite.reise!
      ..mannschaft.addAll([3, 17, 30])
      ..sachen.addAll([Hilfe.tasche, Hilfe.gleich])
      ..knoepfe = 14;
    await b.tippe('pass-stelle-0');
    await b.runter(900);
    await b.bild('karte_unten');
    b.seite.steuere(0);
    b.seite.zuTisch();
    await b.warte();
    if (find.byKey(const ValueKey('pass-vorspann-zu')).evaluate().isNotEmpty) await b.tippe('pass-vorspann-zu');
    final a = b.seite.abend!;
    a
      ..hoerZu()
      ..hoerZu()
      ..hoerZu();
    await b.bild('tisch');
    a.hilfe(Hilfe.gleich, null);
    await b.bild('zeigen');
    a.zeigeIrgendwen();
    await b.bild('notiz');
  });

  // Jede Art Stelle einmal, auf der langen Reise gesucht.
  szene('stationen', (b) async {
    await b.auf(weit());
    await b.tippe('pass-ablegen');
    await b.tippe('pass-route-welt');
    b.seite.legAb(21);
    final r = b.seite.reise!..knoepfe = 9;
    for (final art in Stationsart.values) {
      for (final (tag, stellen) in r.karte.indexed) {
        final i = stellen.indexWhere((h) => h.art == art);
        if (i < 0) continue;
        r.tag = tag;
        b.seite.steuere(i);
        await b.bild(art.name);
        break;
      }
    }
  });

  szene('kartei', (b) async {
    await b.auf(weit());
    await b.tippe('pass-kartei');
    await b.bild('alle');
    await b.tippe('pass-person-5');
    await b.bild('person');
    await b.runter(500);
    await b.bild('person_unten');
  });

  szene('logbuch', (b) async {
    await b.auf(weit());
    await b.tippe('pass-logbuch');
    await b.bild('liste');
    await b.tippe('pass-log-0');
    await b.bild('seite');
  });

  szene('ende', (b) async {
    await b.auf(MetaStore.memory());
    b.seite.legAb(7);
    final r = b.seite.reise!;
    for (var tag = 0; tag < 3; tag++) {
      b.seite.steuere(r.moeglich.first);
      b.seite.zuTisch();
      b.seite.abend!.loese();
      for (final p in b.seite.abend!.stand.ohneKarte) {
        r.gefunden.add(b.seite.abend!.tisch.leute[p]);
      }
      b.seite.morgen();
    }
    await b.bild('da');
    await b.runter(900);
    await b.bild('da_unten');
  });
}

class Bilder {
  Bilder(this.t, this.szene);
  final WidgetTester t;
  final String szene;
  var _zahl = 0;

  PassagiereSeiteState get seite => t.state<PassagiereSeiteState>(find.byType(PassagiereSeite));

  Future<void> auf(MetaStore m) async {
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: m,
          child: MaterialApp(
            key: ObjectKey(m),
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(_spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: PassagiereSeite(zurueck: '/', vorrat: passagiervorrat(_spr)),
          ),
        ),
      ),
    );
    await warte();
  }

  Future<void> warte([int schritte = 8]) async {
    for (var i = 0; i < schritte; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tippe(String key) async {
    await warte(1);
    final f = find.byKey(ValueKey(key));
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await warte();
  }

  Future<void> runter(double y) async {
    await t.drag(find.byType(Scrollable).last, Offset(0, -y));
    await warte();
  }

  Future<void> bild(String was, [int schritte = 12]) async {
    await warte(schritte);
    await t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/pass_${szene}_${'${++_zahl}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
  }
}
