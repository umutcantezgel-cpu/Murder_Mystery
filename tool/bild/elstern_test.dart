// Bildwerkstatt: „Die Elstern“, vom Dienstzimmer bis zum Zug um 12:02 Uhr.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/elstern_test.dart   →  build/bild/els_<szene>_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy oder kleiner Bildschirm, SPRACHE=en, SZENE=halle,stadt (sonst alles).
//   Alle Städte auf einem Bogen: SZENE=staedte STUNDE=22 NUR=paris,rom.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/elstern_seite.dart';
import 'package:mordakte/elstern/jagd.dart';
import 'package:mordakte/elstern/netz.dart';
import 'package:mordakte/elstern/stadtbild.dart';
import 'package:mordakte/elstern/stand.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/elstern/elstern_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';
final _nur = _umgebung['SZENE']?.split(',');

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

  /// Ein Spielstand mitten in der Geschichte.
  MetaStore weit({int kapitel = 4, bool alles = false, bool ende = false}) {
    final m = MetaStore.memory(), v = elsternvorrat(_spr);
    for (var k = 0; k < kapitel; k++) {
      m.elstern.merkeGelesen(k + 1);
      for (var n = 0; n < (k < kapitel - 1 || alles ? 3 : 1); n++) {
        final a = Auftrag.kapitel(k, n), j = Jagd(Fall.lose(v.netz, v.zeichen, saat: a.saat, stufe: a.stufe, start: a.start, dieb: a.dieb));
        j.ausgang = Ausgang.gefasst;
        j.zeit = j.fall.dreiSterne + (n == 1 ? 300 : 0);
        for (final h in j.fall.weg.skip(1)) {
          j.route.add(h.stadt);
        }
        m.elstern.merke(a, j, 1800 + 300 * n);
      }
    }
    if (ende) m.elstern.merkeEnde();
    return m;
  }

  szene('halle', (b) async {
    await b.auf(MetaStore.memory());
    await b.bild('neu', 25);
    await b.auf(weit());
    await b.bild('weit', 25);
    await b.runter(600);
    await b.bild('weit_unten');
    for (final k in ['akten', 'freie', 'regal', 'kartei', 'hallenkarte', 'buch']) {
      await b.auf(weit());
      await b.tippe('els-$k');
      await b.bild(k);
      if (k == 'regal') {
        await b.tippe('els-stueck-knopf-${elsternvorrat(_spr).staedte.values.firstWhere((s) => b.stand.beute.contains(s.id)).id}');
        await b.bild('stueck');
      }
      if (k == 'kartei') {
        await b.tippe('els-kartei-${b.stand.kartei.first}');
        await b.bild('person');
      }
      if (k == 'buch') {
        await b.tippe('els-blatt-1');
        await b.bild('seite');
      }
    }
  });

  // Der allererste Fall, Schritt für Schritt.
  szene('erster', (b) async {
    await b.auf(MetaStore.memory());
    await b.tippe('els-naechster');
    await b.bild('geschichte');
    await b.tippe('els-zum-auftrag');
    await b.bild('auftrag');
    await b.runter(500);
    await b.bild('auftrag_unten');
    await b.tippe('els-los');
    await b.bild('stadt', 25);
    await b.runter(500);
    await b.bild('stadt_unten');
    await b.tippe('els-ort-0');
    await b.bild('zeuge');
    await b.tippe('els-wohin');
    await b.bild('wohin');
    await b.tippe('els-wer');
    await b.bild('wer');
    await b.tippe('els-in-die-stadt');
    await b.tippe('els-fuehrer');
    await b.bild('fuehrer');
    await b.tippe('els-streichen');
    await b.bild('gestrichen');
    await b.tippe('els-fuehrer-zu');
    await b.tippe('els-karte');
    await b.bild('karte');
    await b.tippe('els-karte-zu');
    await b.tippe('els-brief');
    await b.bild('brief');
    await b.tippe('els-brief-zu');
    await b.tippe('els-tafel');
    await b.bild('tafel', 35);
    await b.tippe('els-zug-0');
    await b.bild('fahrkarte');
  });

  szene('zug', (b) async {
    await b.auf(weit());
    b.seite.stelleAuf(Auftrag.frei(saat: 11, stufe: 5));
    b.seite.steigEin(b.richtig());
    await b.bild('abteil', 25);
    await b.runter(500);
    await b.bild('abteil_unten');
    await b.tippe('els-wahl-0');
    await b.bild('gewaehlt');
    b.seite.jagd!.sachen.addAll([Sache.gueter, Sache.pfeife, Sache.vierkant]);
    await b.tippe('els-aussteigen');
    await b.bild('stadt', 25);
    await b.tippe('els-tafel');
    await b.tippe('els-zug-1');
    await b.bild('tafel_wahl', 30);
  });

  // Am Gleis, mit und ohne Verkleidung, und alles danach.
  szene('zugriff', (b) async {
    await b.auf(weit());
    b.seite.stelleAuf(Auftrag.frei(saat: 23, stufe: 5));
    final j = b.seite.jagd!;
    while (!j.istDa) {
      b.seite.steigEin(b.richtig());
      j.zeit = j.fall.weg[j.stelle].an + 20;
      b.zuhoeren(j);
    }
    b.seite.zurStadt();
    await b.bild('stadt');
    await b.tippe('els-zugriff');
    await b.bild('zug');
    await b.runter(400);
    await b.bild('zug_unten');
    await b.tippe('els-fenster-0');
    await b.bild('abteil');
    await b.tippe('els-klopfen');
    await b.bild('geklopft');
    await b.runter(500);
    await b.bild('geklopft_unten');
    final wo = [for (final (i, p) in j.zug.indexed) if (p.elster) i].single;
    await b.tippe('els-zum-bahnsteig');
    await b.tippe('els-fenster-${(wo + 1) % j.zug.length}');
    await b.tippe('els-greif-zu');
    await b.bild('falsch');
    await b.tippe('els-zum-bahnsteig');
    await b.tippe('els-fenster-$wo');
    await b.tippe('els-greif-zu');
    await b.bild('gefasst', 25);
    await b.runter(700);
    await b.bild('gefasst_unten');
  });

  szene('schluss', (b) async {
    await b.auf(weit());
    b.seite.stelleAuf(Auftrag.frei(saat: 23, stufe: 4));
    b.seite.jagd!.zeit = b.seite.jagd!.fall.frist + 1;
    b.seite.jagd!.vergehe(1);
    b.seite.zumEnde();
    await b.bild('entwischt', 20);
    await b.auf(weit(kapitel: 10, alles: true));
    await b.bild('halle_fertig', 25);
    await b.tippe('els-zum-halt');
    await b.bild('wartet');
    await b.tippe('els-halt-los');
    await b.bild('kommt', 14);
    await b.tippe('els-halt-hebel');
    await b.bild('bremst', 10);
    await b.bild('steht', 50);
    await b.tippe('els-halt-weiter');
    await b.bild('letzte_seite');
    await b.auf(weit(kapitel: 10, alles: true, ende: true));
    await b.tippe('els-hallenkarte');
    await b.bild('karte_ende');
  });

  if (_nur?.contains('staedte') ?? false) {
  testWidgets('Stadtbilder', (tester) async {
    final v = elsternvorrat();
    final nur = Platform.environment['NUR']?.split(','), stunde = int.parse(Platform.environment['STUNDE'] ?? '12');
    final staedte = [for (final s in v.staedte.values) if (nur == null || nur.contains(s.id)) s];
    final spalten = staedte.length < 5 ? 2 : 6, b = staedte.length < 5 ? 900.0 : 330.0, h = b * 0.56;
    await tester.runAsync(() async {
      final r = ui.PictureRecorder(), c = Canvas(r), zeilen = (staedte.length / spalten).ceil();
      for (final (i, s) in staedte.indexed) {
        c
          ..save()
          ..translate((i % spalten) * (b + 6), (i ~/ spalten) * (h + 6));
        Stadtbild(stadt: s.id, bild: s.bild, zeit: 1440 + (stunde + (nur == null && Platform.environment['STUNDE'] == null ? i % 3 * 5 : 0)) * 60).paint(c, Size(b, h));
        c.restore();
      }
      final bild = await r.endRecording().toImage((spalten * (b + 6)).round(), (zeilen * (h + 6)).round());
      final png = await bild.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/elstern_staedte.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
  }
}

class Bilder {
  Bilder(this.t, this.szene);
  final WidgetTester t;
  final String szene;
  var _zahl = 0;

  ElsternSeiteState get seite => t.state<ElsternSeiteState>(find.byType(ElsternSeite));

  Future<void> auf(MetaStore m, {DateTime? tag}) async {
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
            home: ElsternSeite(zurueck: '/', tag: tag, vorrat: elsternvorrat(_spr)),
          ),
        ),
      ),
    );
    await warte();
  }

  Elsternstand get stand => seite.context.read<MetaStore>().elstern;

  /// Der nächste Zug in die richtige Stadt.
  Fahrt richtig() {
    final j = seite.jagd!;
    return j.netz.schnellste(j.stadt, j.fall.weg[j.stelle + 1].stadt, j.zeit);
  }

  /// Fragt ohne Umweg alle Zeugen der Stadt nach allem.
  void zuhoeren(Jagd j) {
    for (var o = 0; o < 3; o++) {
      j.sachen.add(Sache.kanne);
      j.betritt(o, j.netz.orte[j.stadt]![o], kanne: true);
      j
        ..frage(o, wohin: true)
        ..frage(o, wohin: false);
    }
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
      File('build/bild/els_${szene}_${'${++_zahl}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
  }
}
