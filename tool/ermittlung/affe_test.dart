// Drückt auf jeder Seite wild herum, wie ein Kind mit dem Controller: jeden Knopf einmal, die noch nicht gedrückten zuerst,
// dazwischen B, X, Y und die Schultertasten. Nennt Abstürze, überlaufende Seiten, Seiten ohne Knopf und Orte, von denen B
// nicht mehr zurückführt.
//   python3 tool/ermittlung/affe.py            (vier Läufe zugleich, rund zehn Minuten)
//   NUR=/alibi flutter test --no-pub --dart-define=MORDAKTE_RELAY_URL=http://127.0.0.1:4478 tool/ermittlung/affe_test.dart
// Er drückt auch „Runde eröffnen“. Ohne die Adresse der Attrappe ginge das an den echten Server, darum läuft er nur mit ihr.
// NUR=/bunterabend,/alibi nennt einzelne Seiten, SCHRITTE=400 (sonst 150), SAAT=2, SPRACHE=en, GROESSE=390x844 (sonst wie am
// Steam Deck, 1280x800), SCHRIFT=1.3, SPUR=1 schreibt jeden Druck mit. Bilder der Funde liegen in build/bild/affe/.
// ignore_for_file: invalid_use_of_visible_for_testing_member, use_build_context_synchronously
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/altstadt/stadt.dart' show Stadt;
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/beschattung/auftrag.dart' show Beschattungen;
import 'package:mordakte/ermittlung/gemeinsam/runde.dart' show Ermittlungsrunde;
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/eingabe.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/widgets/m_fokus_fang.dart';
import 'package:mordakte_netz/io.dart' show PhoenixAttrappe;
import 'package:mordakte_netz/mordakte_netz.dart' show RelayParameter;
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';
import 'tasten.dart';

const _wege = [
  Routes.start, '/titel', Routes.zeitung, '${Routes.zeitung}?raetsel=krimi', Routes.kabinett, '${Routes.kabinett}?tag=heute', '${Routes.kabinett}?turnier=1', //
  Routes.puppenhaus, Routes.puppenrunde, Routes.ohrenzeuge, Routes.peilwagen, '${Routes.peilwagen}?los=1', Routes.buero, Routes.tagesfall, Routes.einsaetze, //
  Routes.beschattungen, Routes.aufSendung, '${Routes.aufSendung}?los=1', Routes.altstadt, '${Routes.geschichteGericht}?akte=ravensmoor', Routes.geschichte, //
  Routes.geschichteAbzeichen, Routes.geschichteKartei, Routes.geschichteAsservate, Routes.geschichteWege, Routes.gemeinsam, Routes.bunterabendTreffen, //
  Routes.wettrundeTreffen, Routes.bunterabend, Routes.alibi, Routes.augenzeuge, Routes.abendNeu, Routes.beitreten, Routes.sammlung, Routes.sammlungDeck, //
  Routes.profile, '/akte/ravensmoor', '/akte/schlosskeller/druck', '/akte/ravensmoor/steckbriefe', '/akte/ravensmoor/ideen', '/akte/ravensmoor/einladung', //
];

final _umgebung = Platform.environment;

/// Was hier nicht zählt: Im Test gibt es weder Ton noch Teilen noch Links.
final _egal = RegExp('MissingPluginException|PlatformException|HTTP|SocketException|ClientException|NetworkImage');

String _name(Element e) {
  final worte = <String>[];
  void lies(Element x) {
    if (x.widget case final Text w) worte.add(w.data ?? w.textSpan?.toPlainText() ?? '');
    if (x.widget case final Icon w when worte.isEmpty) worte.add('Zeichen ${w.icon?.codePoint.toRadixString(16)}');
    x.visitChildren(lies);
  }

  lies(e);
  final text = worte.join(' ').replaceAll('\n', ' ').trim();
  return text.length > 60 ? '${text.substring(0, 60)} …' : text;
}

class _Affe {
  _Affe(this.t, this.weg, this.zufall);
  final WidgetTester t;
  final String weg;
  final Random zufall;

  /// Wie oft jeder Knopf schon gedrückt wurde, je Seite und Aufschrift.
  final gedrueckt = <String, int>{};
  final spur = <String>[], funde = <String>{};
  var _bilder = 0, _leer = 0;

  String get ort {
    final r = t.widget<Router<Object>>(find.byWidgetPredicate((w) => w is Router<Object>)).routerDelegate as GoRouterDelegate;
    return r.currentConfiguration.isEmpty ? '' : r.currentConfiguration.last.matchedLocation;
  }

  Future<void> warte(int mal) async {
    for (var i = 0; i < mal; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
      await t.pump(const Duration(milliseconds: 80));
    }
    await _fehler();
  }

  Future<void> _fehler() async {
    for (Object? f = t.takeException(); f != null; f = t.takeException()) {
      final text = '$f'.trim();
      if (_egal.hasMatch(text)) continue;
      await fund(text.split('\n').take(3).join(' ').replaceAll(RegExp(r'\s+'), ' '));
    }
  }

  /// Die letzten Drücke; was sich nur wiederholt, zählt einmal.
  String _zuletzt() {
    final kurz = <String>[];
    for (final s in spur) {
      final x = s.startsWith('frei') ? 'frei' : s;
      if (kurz.isEmpty || kurz.last != x) kurz.add(x);
    }
    return kurz.skip(max(0, kurz.length - 16)).join(' | ');
  }

  Future<void> fund(String was) async {
    if (!funde.add(was)) return;
    stdout.writeln('FUND $weg an $ort: $was');
    stdout.writeln('  zuletzt: ${_zuletzt()}');
    stdout.writeln('  Wahl: $primaryFocus');
    // Das ganze Bild, nicht nur die unterste Seite.
    final ansicht = t.binding.renderViews.first, ebene = ansicht.debugLayer;
    if (ebene is! OffsetLayer) return;
    final name = '${weg.replaceAll(RegExp('[^a-z0-9]+'), '_')}_${_bilder++}';
    await t.runAsync(() async {
      final i = await ebene.toImage(Offset.zero & ansicht.size);
      final d = await i.toByteData(format: ui.ImageByteFormat.png);
      await (File('build/bild/affe/$name.png')..parent.createSync(recursive: true)).writeAsBytes(d!.buffer.asUint8List());
    });
  }

  /// Alle Knöpfe, zu denen die Auswahl hier gehen kann.
  List<(FocusNode, String)> knoepfe() {
    final da = primaryFocus, bereich = da is FocusScopeNode ? da : da?.enclosingScope;
    return [
      for (final x in bereich?.traversalDescendants ?? const <FocusNode>[])
        if (x.context case final Element e when e.mounted && x is! FocusScopeNode && !MFokus.inSzene(x) && !MFokus.gesperrt(x) && Actions.maybeFind<ActivateIntent>(e) != null) (x, _name(e)),
    ];
  }

  Future<void> druecke(LogicalKeyboardKey k, String name) async {
    spur.add(name);
    if (_umgebung['SPUR'] != null) stdout.writeln('$ort: $name');
    await taste(t, k);
    await warte(3);
  }

  Future<void> lauf(int schritte) async {
    await warte(24);
    for (var n = 0; n < schritte; n++) {
      final da = knoepfe();
      if (da.isEmpty) {
        // Eine Szene, ein Übergang oder ein Spiel mit eigenen Tasten.
        _leer++;
        // Karten laden in echter Zeit.
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await druecke(const [LogicalKeyboardKey.enter, LogicalKeyboardKey.keyL, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.enter, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.keyN, LogicalKeyboardKey.escape][_leer % 7], 'frei ${_leer % 7}');
        if (_leer == 40) await fund('Seit vierzig Drücken kein Knopf zu sehen');
        continue;
      }
      _leer = 0;
      final wurf = zufall.nextInt(100);
      if (wurf < 8) {
        await druecke(LogicalKeyboardKey.escape, 'B');
      } else if (wurf < 11) {
        await druecke(LogicalKeyboardKey.keyL, 'X');
      } else if (wurf < 14) {
        await druecke(LogicalKeyboardKey.keyN, 'Y');
      } else if (wurf < 17) {
        await druecke(wurf == 14 ? LogicalKeyboardKey.pageUp : LogicalKeyboardKey.pageDown, 'Schulter');
      } else {
        final seite = Uri.parse(ort).path;
        int oft((FocusNode, String) k) => gedrueckt['$seite ${k.$2}'] ?? 0;
        final wenig = da.map(oft).reduce(min);
        final wahl = [for (final k in da) if (oft(k) == wenig) k];
        final (knoten, name) = wahl[zufall.nextInt(wahl.length)];
        gedrueckt['$seite $name'] = oft((knoten, name)) + 1;
        knoten.requestFocus();
        await t.pump(const Duration(milliseconds: 220));
        await druecke(LogicalKeyboardKey.enter, '„$name“');
      }
    }
    // Wer genug hat, drückt B, bis die Startseite kommt.
    final gefragt = <String, int>{};
    for (var n = 0; n < 40 && ort != Routes.start && ort != '/titel'; n++) {
      if (knoepfe().isEmpty) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      final vorher = {for (final k in knoepfe()) k.$2}, seite = ort;
      await druecke(LogicalKeyboardKey.escape, 'B');
      if (n < 3 || ort != seite) continue;
      // Manche Seiten fragen erst, ob man wirklich gehen will. Dann eine der neuen Antworten, jedes Mal eine andere.
      final neu = [for (final k in knoepfe()) if (!vorher.contains(k.$2)) k]..sort((a, b) => (gefragt[a.$2] ?? 0).compareTo(gefragt[b.$2] ?? 0));
      if (neu.isEmpty) continue;
      gefragt[neu.first.$2] = (gefragt[neu.first.$2] ?? 0) + 1;
      neu.first.$1.requestFocus();
      await t.pump(const Duration(milliseconds: 220));
      await druecke(LogicalKeyboardKey.enter, '„${neu.first.$2}“');
    }
    if (ort != Routes.start && ort != '/titel') await fund('B führt nicht bis zur Startseite, Schluss bei $ort');
  }
}

void main() => affe();

/// Den [teil] von [von] Teilen aller Seiten; `affe.py` lässt die Teile nebeneinander laufen und bringt die Attrappe mit.
void affe({int teil = 0, int von = 1, int? saat, bool attrappe = true}) {
  final nur = _umgebung['NUR']?.split(','), schritte = int.parse(_umgebung['SCHRITTE'] ?? '150');
  final [breite, hoehe] = (_umgebung['GROESSE'] ?? '1280x800').split('x').map(double.parse).toList();
  final relais = Uri.parse(const RelayParameter().url);
  if (relais.host != '127.0.0.1') {
    test('Nur mit --dart-define=MORDAKTE_RELAY_URL=http://127.0.0.1:4478', () => fail('Sonst öffnet der Affe Runden auf dem echten Server.'));
    return;
  }
  setUpAll(() async {
    await ladeSchriften();
    if (attrappe) {
      final a = await PhoenixAttrappe.starten(port: relais.port);
      addTearDown(a.schliessen);
    }
    // Was sich die App einmal für alle merkt, muss außerhalb der Testzeit entstehen. Sonst wartet die nächste Seite ewig darauf.
    // In beiden Sprachen, denn der Affe findet auch den Sprachwähler.
    for (final s in ['en', 'de']) {
      sprache.value = s;
      await Stadt.laden();
      await Beschattungen.laden();
    }
  });

  for (final (i, weg) in _wege.indexed) {
    if (i % von != teil || (nur != null && !nur.contains(weg))) continue;
    testWidgets(weg, (t) async {
      rootBundle.clear();
      SharedPreferences.setMockInitialValues({});
      sprache.value = _umgebung['SPRACHE'] ?? 'de';
      t.view.physicalSize = Size(breite, hoehe);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = double.parse(_umgebung['SCHRIFT'] ?? '1');
      Eingabe.pad.value = true;
      addTearDown(() {
        t.view.reset();
        t.platformDispatcher.clearTextScaleFactorTestValue();
        Eingabe.pad.value = false;
        FokusRahmen.verbergen();
        sprache.value = 'de';
      });
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final app = AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});
      await t.runAsync(() => t.pumpWidget(MordakteApp(app: app, initialLocation: weg)));
      final affe = _Affe(t, weg, Random(saat ?? int.parse(_umgebung['SAAT'] ?? '1')));
      try {
        await affe.lauf(schritte);
      } catch (e, s) {
        stdout.writeln('ABBRUCH $weg an ${affe.ort}: $e\n${'$s'.split('\n').take(6).join('\n')}\n  zuletzt: ${affe._zuletzt()}');
      }
      stdout.writeln('$weg: ${affe.gedrueckt.length} verschiedene Knöpfe, ${affe.funde.length} Funde');
      // Eine Runde lebt über Seiten hinweg, aber nicht über Läufe.
      unawaited(Ermittlungsrunde.laufend.value?.verlassen());
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
      for (Object? f = t.takeException(); f != null; f = t.takeException()) {}
    });
  }
}
