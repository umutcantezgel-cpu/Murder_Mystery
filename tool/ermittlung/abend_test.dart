// Spielt einen ganzen Krimiabend allein mit Bots, von der Einrichtung bis zur Belohnung, nur mit den Tasten des Controllers.
// Nennt Knöpfe, zu denen das Kreuz nicht hinführt, Flächen, die sich nur antippen lassen, und Stellen, an denen es nicht weitergeht.
//   AKTE=ravensmoor,siegel flutter test --no-pub tool/ermittlung/abend_test.dart
// Ohne AKTE kommen alle dran. REIHUM=1 spielt zu mehreren an einem Gerät, LANG_FASSUNG=1 die lange Fassung (Schlosskeller), SPRACHE=en, GROESSE=1280x720, SAAT=2 wählt anders,
// SPUR=1 schreibt jeden Druck mit, BILD=1 legt zu jedem Fund ein Bild nach build/bild/abend/, ALBUM=1 eines zu jedem Abschnitt.
// OHNE_NETZ=1: Sobald der Abend begonnen hat, kommt keine Datei mehr an. python3 tool/ermittlung/abende.py spielt mehrere Akten zugleich.
// WILD=1 drückt dazwischen blind herum, tippt und zieht irgendwo und geht auch hinaus, danach muss es weitergehen.
// ZEIGER=maus oder ZEIGER=finger spielt ohne eine einzige Taste: nur antippen, was zu sehen ist, und rollen wie von Hand. Dazu passt
// GROESSE=1366x768 oder GROESSE=390x844. Nennt Knöpfe, die verdeckt sind oder sich nicht ins Bild rollen lassen.
// Jeder am eigenen Gerät: tool/ermittlung/online_spielen.py startet je Gerät einen eigenen Lauf. NEUSTART=1 schließt dort an
// jedem Gerät mitten im Abend die App und kehrt über die Startseite zurück, GERAETE=1 gibt den Gästen Handys und ein Tablet.
// ignore_for_file: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member, use_build_context_synchronously
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/abend_halter.dart';
import 'package:mordakte/abend/belohnung_seite.dart';
import 'package:mordakte/abend/online/online_halter.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/ohne_warten.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/eingabe.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/widgets/m_fokus_fang.dart';
import 'package:mordakte/stil/stil.dart' show MKnopf;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';
import 'tasten.dart';

const _akten = ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'];

/// Damit verlässt man den Abend oder öffnet etwas, das ihn nicht weiterbringt.
final _tabu = RegExp(r'^(Zeichen f572|Zurück|Pause|Abbrechen|Später|Abend (beenden|verlassen|abbrechen)|Raum schließen|Verlassen$|Doch nicht bereit|Not ready after|Zur Detektei|To the agency|Close room|Back|Cancel|Later|Leave|Carry on later|End (the )?evening$|Speichern|Teilen|Drucken|Als PDF)', caseSensitive: false);

final _lang = Platform.environment['LANG_FASSUNG'] != null, _reihum = Platform.environment['REIHUM'] != null;

void main() => abende(_umgebung['AKTE']?.split(',') ?? _akten);

void abende(List<String> akten, {int? saat}) {
  _vorbereiten();
  for (final akte in akten) {
    testWidgets(akte, (t) => _Abend(t, akte, Random(saat ?? int.parse(_umgebung['SAAT'] ?? '1'))).spiele(), timeout: Timeout.none);
  }
}

/// Ein Gerät eines Abends, an dem jeder am eigenen spielt: 0 ist der Gastgeber, 1 bis [gaeste] sind Gäste.
/// Die Geräte sind eigene Läufe und finden sich über Dateien in [ordner].
void onlineAbend(String akte, int platz, {required int gaeste, required String ordner}) {
  _vorbereiten();
  testWidgets('$akte Gerät $platz', (t) => _Abend(t, akte, Random(int.parse(_umgebung['SAAT'] ?? '1') * 10 + platz), platz: platz, gaeste: gaeste, ordner: ordner).spiele(), timeout: Timeout.none);
}

final _umgebung = Platform.environment;

void _vorbereiten() {
  final umgebung = _umgebung;
  setUpAll(() async {
    app.sprache.value = umgebung['SPRACHE'] ?? 'de';
    await ladeSchriften();
    final symbole = File('${umgebung['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });
}

class _Abend {
  _Abend(this.t, this.akte, this.zufall, {this.platz, this.gaeste = 0, this.ordner = ''});
  final WidgetTester t;
  final String akte;
  final Random zufall;

  /// Am eigenen Gerät: 0 für den Gastgeber, sonst die Nummer des Gastes.
  final int? platz;
  final int gaeste;
  final String ordner;

  /// Was in der Einrichtung gewählt wird.
  late final _vorgabe = RegExp('^(${platz != null ? 'Jeder am eigenen|Everyone on their own' : _reihum ? 'Ein Gerät reihum|One device' : 'Solo mit Bots|Solo with bots'}${_lang ? '|Langer Abend|Long evening' : ''})');
  late final _wer = platz == null ? akte : '$akte ${platz == 0 ? 'Gastgeber' : 'Gast $platz'}';
  late final _seitWann = Stopwatch()..start();

  /// In diesen Abschnitten schließt sich mit NEUSTART=1 die App, an jedem Gerät woanders.
  late final _schluesse = Platform.environment['NEUSTART'] == null || platz == null
      ? <String>[]
      : [...const [['entscheidungen 1', 'gruppenwahl 2', 'anklage'], ['rollen', 'entscheidungen 2', 'finale'], ['gespraeche 1', 'bonus 1', 'resuemee 2'], ['intro', 'gruppenwahl 3', 'ende']][platz! % 4]];
  final _spur = Platform.environment['SPUR'] != null;
  final _gedrueckt = <String, int>{}, _funde = <String>{};
  var _bilder = 0, _druecke = 0, _zuletzt = '';

  /// Eine aufgeklappte Karte heißt am Anfang wie die zugeklappte.
  static String _kurz(String name) => name.length > 24 ? name.substring(0, 24) : name;

  String _name(Element e) {
    final worte = <String>[];
    void lies(Element x) {
      if (x.widget case final Text w) worte.add(w.data ?? w.textSpan?.toPlainText() ?? '');
      if (x.widget case final Icon w when worte.isEmpty) worte.add('Zeichen ${w.icon?.codePoint.toRadixString(16)}');
      x.visitChildren(lies);
    }

    lies(e);
    final text = worte.where((w) => !w.startsWith('Zeichen') || worte.length == 1).join(' ').replaceAll('\n', ' ').trim();
    return text.length > 60 ? '${text.substring(0, 60)} …' : text;
  }

  PartySitzung? get _sitzung => t.element(find.byType(Navigator).first).read<AbendHalter>().sitzung;
  OnlineHalter get _online => t.element(find.byType(Navigator).first).read<OnlineHalter>();

  String get _lage {
    if (_online.gast?.ansicht case final v?) return '${v['phase'] ?? 'beitritt'} ${v['runde'] ?? 0}${v['rundgang'] is Map ? ' ${(v['rundgang']! as Map)['teil']}' : ''}';
    if (_online.dienst case final d? when !d.gestartet) return 'lobby';
    final s = _sitzung;
    if (s != null) return '${s.phase.name} ${s.runde}${s.rundgang == null ? '' : ' ${s.rundgang!.name}'}';
    return find.byType(BelohnungSeite).evaluate().isNotEmpty ? 'belohnung' : 'einrichtung';
  }

  Future<void> _fund(String was) async {
    if (!_funde.add(was)) return;
    stdout.writeln('FUND $_wer, $_lage: $was');
    for (Object? f = t.takeException(); f != null; f = t.takeException()) {
      stdout.writeln('  $f');
    }
    if (Platform.environment['BILD'] != null) await _bild('${akte}_${platz ?? ''}_${_bilder++}');
  }

  final _spuren = <String>[];
  int _leer = 0;

  /// Merkt sich die letzten Schritte für den Fall, dass es gleich nicht weitergeht.
  void _merke(String was) {
    _spuren.add(was);
    if (_spuren.length > 30) _spuren.removeAt(0);
    if (_spur) stdout.writeln('  $was');
  }

  /// In welchem Fenster die Wahl liegt, von innen nach außen.
  String _kette() {
    final e = primaryFocus?.context;
    if (e is! Element) return '$primaryFocus';
    final namen = <String>[e.widget.runtimeType.toString()];
    e.visitAncestorElements((a) {
      final n = a.widget.runtimeType.toString();
      if (!n.startsWith(RegExp('_|Focus|Actions|Shortcuts|Semantics|Builder|Listen|Default|Inherited|Media|Theme|Padding|Key|Repaint|Pointer|Ignore|Offstage|Ticker|Stack|Positioned|Animated'))) namen.add(n);
      return namen.length < 40;
    });
    return namen.join(' < ');
  }

  Future<void> _bild(String name) => t.runAsync(() async {
        // Das ganze Bild mit allen offenen Fenstern, nicht nur die unterste Seite.
        final ansicht = t.binding.renderViews.first;
        final b = await (ansicht.debugLayer! as OffsetLayer).toImage(Offset.zero & ansicht.size);
        final datei = File('build/bild/abend/$name.png')..createSync(recursive: true);
        datei.writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      });

  Future<void> _warte(int n) async {
    for (var i = 0; i < n; i++) {
      // Im Warteraum tippen alle zugleich, und die Uhr der App läuft hier viel schneller als die echte: Ohne längere Pausen
      // fragten die Gäste so oft nach, dass der Gastgeber mit seinem Sendelimit nicht mehr hinterherkommt.
      await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: _imWarteraum ? 40 : 4)));
      await t.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> spiele() async {
    // GERAETE=1: der Gastgeber am PC, die Gäste am Handy hochkant, am Handy quer und am Tablet.
    final gemischt = Platform.environment['GERAETE'] != null && platz != null;
    final [breite, hoehe] = (gemischt ? const ['1280x800', '390x844', '844x390', '820x1180'][platz! % 4] : Platform.environment['GROESSE'] ?? '1280x800').split('x').map(double.parse).toList();
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = Size(breite, hoehe);
    t.view.devicePixelRatio = 1;
    Eingabe.pad.value = _zeiger == null;
    addTearDown(() {
      t.view.reset();
      Eingabe.pad.value = false;
      FokusRahmen.verbergen();
    });
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final stand = AppState(meta: MetaStore.memory()..name = const ['Test', 'Ben', 'Cleo', 'Dora', 'Emil', 'Frieda', 'Gustav', 'Hanne'][platz ?? 0], scenarios: const {});
    var start = '${Routes.abendNeu}?akte=$akte';
    if (platz != null) {
      // Die Geräte sprechen über den nachgebauten Vermittler miteinander.
      HttpOverrides.global = null;
      if (platz! > 0) start = Routes.beitretenMit(await _lies('code'));
    }
    await t.runAsync(() => t.pumpWidget(MordakteApp(app: stand, initialLocation: start)));
    await _warte(20);

    var lage = '', seit = 0;
    // Blind gedrückt verlässt jemand den Abend auch erst nach dem Schluss, ohne die Belohnung anzusehen.
    var zuEnde = false, gegangen = false;
    for (var n = 0; platz != null || n < 4000; n++) {
      if (_lage != lage) {
        stdout.writeln('$_wer: ${lage = _lage} (nach $_druecke Drücken)');
        seit = n;
        _seitWann.reset();
        if (lage != 'einrichtung' && _ohneNetz) _kappeNetz();
        if (lage == 'lobby') File('$ordner/code').writeAsStringSync(_online.dienst!.raumCode);
      }
      if (n - seit == 2 && Platform.environment['ALBUM'] != null) await _bild('album/${akte}_${platz ?? ''}_${n.toString().padLeft(4, '0')}_${lage.replaceAll(' ', '-')}');
      if (lage == 'belohnung') {
        if (_ohneNetz) await _belohnungNachholen();
        break;
      }
      if (lage.startsWith('ende')) zuEnde = true;
      if (_wild && platz != null && zuEnde && (lage == 'einrichtung' || lage == 'lobby')) {
        gegangen = true;
        break;
      }
      if (platz != null) {
        // Hier wartet immer jemand auf die anderen; erst wenn lange an allen Geräten nichts geschieht, hängt es.
        final halt = File('$ordner/halt').existsSync();
        if (halt || _seitWann.elapsed > Duration(minutes: _wild ? 10 : 3)) {
          if (!halt) File('$ordner/halt').writeAsStringSync(_wer);
          await _fund('Hier geht es nicht weiter. Knöpfe: ${_knoepfe().map((x) => x.$2).join(' | ')}');
          break;
        }
        if (n - seit == 4 && _schluesse.any(lage.startsWith)) {
          _schluesse.removeWhere(lage.startsWith);
          await _neuStarten(stand);
        }
        if (_wild && lage != 'einrichtung' && lage != 'lobby' && lage != 'belohnung' && zufall.nextInt(5) == 0) await _blind();
        await _schritt(lage);
        if (t.takeException() case final f?) await _fund('$f');
        continue;
      }
      // Im langen Abend und am gemeinsamen Gerät gibt es je Runde viel mehr zu tun, bis es weitergeht.
      if (n - seit > (_lang || _reihum ? 1200 : _wild ? 600 : 260)) {
        final k = primaryFocus;
        stdout.writeln('  Zuletzt: ${_spuren.join(', ')}\n  Die Wahl liegt in: ${_kette()}');
        await _fund('Hier geht es nicht weiter. Gewählt: ${k?.context is Element ? _name(k!.context! as Element) : k}. Knöpfe: ${_knoepfe().map((x) => x.$2).join(' | ')}');
        break;
      }
      if (_wild && _sitzung != null && lage != 'einrichtung' && zufall.nextInt(5) == 0) await _blind();
      await _schritt(lage);
      if (t.takeException() case final f? when !(_ohneNetz && '$f'.contains('Unable to load asset: "assets/'))) await _fund('$f');
    }
    stdout.writeln('$_wer: ${gegangen ? 'geschafft und gegangen' : lage == 'belohnung' ? 'geschafft' : 'NICHT geschafft'}, $_druecke Drücke, ${_funde.length} Funde');
    if (platz != null) {
      // Der Gastgeber hält den Raum offen, bis alle fertig sind.
      File('$ordner/fertig_$platz').writeAsStringSync('');
      for (var i = 0; i < 3000 && platz == 0 && Iterable.generate(gaeste, (g) => File('$ordner/fertig_${g + 1}')).any((f) => !f.existsSync()); i++) {
        await _warte(5);
      }
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 20));
  }

  final bool _wild = Platform.environment['WILD'] != null;

  /// Womit getippt wird, wenn nicht mit Tasten gespielt wird.
  late final PointerDeviceKind? _zeiger = switch (Platform.environment['ZEIGER']) {
    'maus' => PointerDeviceKind.mouse,
    'finger' => PointerDeviceKind.touch,
    // Jeder am eigenen Gerät: der Gastgeber mit der Maus, die Gäste mit dem Finger.
    'gemischt' => platz == 0 ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
    _ => null,
  };

  /// Was unter dem Finger liegt, wenn dort ein Knopf zu sehen ist, der nicht antwortet.
  String _darunter(FocusNode knoten) {
    final treffer = HitTestResult();
    t.binding.hitTestInView(treffer, knoten.rect.center, t.view.viewId);
    final oben = treffer.path.map((e) => e.target).whereType<RenderObject>().firstOrNull;
    final stumm = <String>[];
    knoten.context?.visitAncestorElements((e) {
      if (e.renderObject case final RenderIgnorePointer r when r.ignoring) stumm.add('IgnorePointer in ${e.debugGetCreatorChain(8)}');
      if (e.renderObject case final RenderAbsorbPointer r when r.absorbing) stumm.add('AbsorbPointer in ${e.debugGetCreatorChain(8)}');
      return true;
    });
    return 'Oben liegt ${oben?.debugCreator is DebugCreator ? (oben!.debugCreator! as DebugCreator).element.debugGetCreatorChain(14) : oben}. Stumm: ${stumm.toSet().join('; ')}';
  }

  /// Tippt [knoten] an, wie es jemand mit Maus oder Finger täte: Liegt er außerhalb, wird die Liste gerollt.
  Future<bool> _tippeAuf(FocusNode knoten, String name) async {
    final bild = Offset.zero & t.view.physicalSize;
    for (var n = 0; n < 40; n++) {
      final ort = knoten.context;
      if (ort is! Element || !ort.mounted) return false;
      final feld = ort.findRenderObject();
      if (feld is! RenderBox || !feld.attached || !feld.hasSize) return false;
      final r = MatrixUtils.transformRect(feld.getTransformTo(null), Offset.zero & feld.size), da = r.intersect(bild);
      if (da.width > 8 && da.height > 8) {
        // In einem Fächer liegt die Mitte einer Karte manchmal unter der nächsten.
        for (final (x, y) in const [(0.5, 0.5), (0.2, 0.5), (0.8, 0.5), (0.5, 0.2), (0.5, 0.8), (0.1, 0.1), (0.9, 0.1)]) {
          final p = Offset(da.left + da.width * x, da.top + da.height * y);
          // Eine kurze Meldung am unteren Rand geht nach vier Sekunden von selbst.
          for (var w = 0; w < 30 && find.byType(SnackBar).evaluate().isNotEmpty; w++) {
            await _warte(3);
          }
          if (!ort.mounted) return false;
          final treffer = HitTestResult();
          t.binding.hitTestInView(treffer, p, t.view.viewId);
          bool drin(HitTestTarget z) {
            for (RenderObject? o = z is RenderObject ? z : null; o != null; o = o.parent) {
              if (o == feld) return true;
            }
            return false;
          }

          if (!treffer.path.any((e) => drin(e.target))) continue;
          _druecke++;
          if (_zeiger == PointerDeviceKind.touch && r.shortestSide < 40) await _fund('Klein für den Finger: „$name“ (${r.width.round()}x${r.height.round()})');
          await t.tapAt(p, kind: _zeiger!);
          return true;
        }
      }
      // Eine Reihe zum Wischen liegt oft selbst in einer Liste: die äußere rollen, wenn die ganze Reihe draußen ist.
      var liste = Scrollable.maybeOf(ort);
      for (var l = liste; l != null; l = Scrollable.maybeOf(l.context)) {
        final s = l.context.findRenderObject()! as RenderBox, sicht = s.localToGlobal(Offset.zero) & s.size, p = l.position;
        final (mitte, von, bis) = p.axis == Axis.vertical ? (r.center.dy, sicht.top, sicht.bottom) : (r.center.dx, sicht.left, sicht.right);
        if (mitte < von && p.pixels > p.minScrollExtent || mitte > bis && p.pixels < p.maxScrollExtent) liste = l;
      }
      if (liste == null) {
        // Noch in Bewegung oder unter einem Fenster, das gerade aufgeht.
        if (n > 8) return false;
        await _warte(3);
        continue;
      }
      final sicht = liste.context.findRenderObject()! as RenderBox, mitte = sicht.localToGlobal(sicht.size.center(Offset.zero));
      final quer = liste.position.axis == Axis.horizontal, weg = quer ? mitte.dx - r.center.dx : mitte.dy - r.center.dy;
      final vorher = liste.position.pixels, schub = weg.clamp(-sicht.size.shortestSide * 0.4, sicht.size.shortestSide * 0.4);
      if (_zeiger == PointerDeviceKind.mouse) {
        await t.sendEventToBinding(PointerScrollEvent(position: mitte, scrollDelta: quer ? Offset(-schub, 0) : Offset(0, -schub)));
      } else {
        await t.dragFrom(mitte, quer ? Offset(schub, 0) : Offset(0, schub));
      }
      await _warte(4);
      if ((liste.position.pixels - vorher).abs() < 0.5 && n > 8) return false;
    }
    return false;
  }

  /// Drückt ein paarmal irgendetwas. Wer dabei aus dem Abend gerät, kommt über die Startseite zurück.
  Future<void> _blind() async {
    // Am eigenen Gerät heißt der Rückweg anders, und die Runde läuft draußen weiter.
    final rueckkehr = find.descendant(of: find.byKey(ValueKey(platz == null ? 'abend-fortsetzen' : platz == 0 ? 'rueckkehr-gastgeber' : 'rueckkehr-gast')), matching: find.byType(MKnopf));
    bool draussen() => platz == null ? _sitzung == null : rueckkehr.evaluate().isNotEmpty;
    final flaeche = t.view.physicalSize;
    Offset irgendwo() => Offset(zufall.nextDouble() * (flaeche.width - 2) + 1, zufall.nextDouble() * (flaeche.height - 2) + 1);
    for (var n = 0; n < 6 && !draussen(); n++) {
      // Den Abend wegwerfen darf auch der Blindeste hier nicht.
      final gefahr = _knoepfe().any((x) => x.$2.startsWith(RegExp('Abend (beenden|verlassen|abbrechen)|Raum (schließen|verlassen)|Verlassen|End (the )?evening|Leave|Close room')));
      // Ohne Tasten bleiben Tippen, Ziehen und am Handy die Zurück-Geste.
      final wurf = gefahr ? 0 : _zeiger == null ? zufall.nextInt(9) : _zeiger == PointerDeviceKind.touch && zufall.nextInt(4) == 0 ? 0 : 6 + zufall.nextInt(3);
      _merke('blind $wurf');
      if (wurf == 0 && _zeiger != null) {
        if (!gefahr && _zeiger == PointerDeviceKind.touch) await (t.binding as WidgetsBinding).handlePopRoute();
      } else if (wurf < 6) {
        await _taste(const [LogicalKeyboardKey.escape, LogicalKeyboardKey.enter, LogicalKeyboardKey.keyL, LogicalKeyboardKey.keyN, LogicalKeyboardKey.pageDown, LogicalKeyboardKey.enter][wurf]);
      } else if (wurf < 8) {
        await t.tapAt(irgendwo());
      } else {
        await t.dragFrom(irgendwo(), irgendwo() - irgendwo());
      }
      await _warte(1 + zufall.nextInt(3));
      if (t.takeException() case final f?) await _fund('blind: $f');
    }
    if (!draussen() || find.byType(BelohnungSeite).evaluate().isNotEmpty) return;
    for (var i = 0; i < 40 && rueckkehr.evaluate().isEmpty; i++) {
      await _warte(3);
    }
    if (rueckkehr.evaluate().isEmpty) return _fund('Blind hinausgeraten, und die Startseite bietet keinen Weg zurück an');
    if (_zeiger != null) {
      await t.tap(rueckkehr.first, kind: _zeiger);
    } else {
      if (!await geheZu(t, rueckkehr.first)) return _fund('Blind hinausgeraten, kein Weg zurück in den Abend');
      await _taste(LogicalKeyboardKey.enter);
    }
    for (var i = 0; i < 40 && (platz == null ? _sitzung == null : rueckkehr.evaluate().isNotEmpty || _lage == 'einrichtung'); i++) {
      await _warte(3);
    }
    if (platz == null ? _sitzung == null : _lage == 'einrichtung') return _fund('Der Knopf zurück führt nicht in den Abend');
    stdout.writeln('$_wer: hinaus und wieder zurück in „$_lage“');
  }

  /// Ab hier scheitert jeder Abruf. Bilder dürfen fehlen, der Abend muss trotzdem bis zur Belohnung gehen.
  final bool _ohneNetz = Platform.environment['OHNE_NETZ'] != null;
  bool _gekappt = false, _netzWiederDa = false;

  void _kappeNetz() {
    if (_gekappt) return;
    _gekappt = true;
    final gefragt = <String>{};
    t.binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (m) async {
      final name = Uri.decodeFull(const StringCodec().decodeMessage(m)!);
      if (_netzWiederDa) {
        final d = File('build/unit_test_assets/$name');
        return d.existsSync() ? ByteData.sublistView(d.readAsBytesSync()) : null;
      }
      if (gefragt.add(name) && !name.startsWith('assets/')) stdout.writeln('$_wer, $_lage, ohne Netz gefragt: $name');
      return null;
    });
    rootBundle.clear();
    imageCache
      ..clear()
      ..clearLiveImages();
  }

  /// Ohne Netz muss die Belohnung sagen, was los ist, und mit Netz an Ort und Stelle nachkommen.
  Future<void> _belohnungNachholen() async {
    final nochmal = find.textContaining(RegExp('Nochmal versuchen|Try again'));
    await _warte(12);
    if (nochmal.evaluate().isEmpty) return _fund('Belohnung ohne Netz: kein „Nochmal versuchen“. Knöpfe: ${_knoepfe().map((x) => x.$2).join(' | ')}');
    _netzWiederDa = true;
    // Im Spiel vergisst der Nachholbote, was nicht zu holen war.
    rootBundle.clear();
    if (!await geheZu(t, nochmal.first)) return _fund('Belohnung ohne Netz: kein Weg zu „Nochmal versuchen“');
    await _taste(LogicalKeyboardKey.enter);
    await _warte(12);
    if (find.textContaining(RegExp('Neue Karten|New cards')).evaluate().isEmpty) return _fund('Belohnung kommt mit Netz nicht nach. Knöpfe: ${_knoepfe().map((x) => x.$2).join(' | ')}');
    stdout.writeln('$_wer: Belohnung nachgeholt');
  }

  bool get _imWarteraum => platz != null && find.byType(Navigator).evaluate().isNotEmpty && _lage.startsWith('lobby');

  /// Schließt die App und kehrt über das Banner der Startseite in den Abend zurück.
  Future<void> _neuStarten(AppState stand) async {
    final vorher = _lage;
    await t.pumpWidget(const SizedBox());
    await _warte(5);
    await t.runAsync(() => t.pumpWidget(MordakteApp(app: stand)));
    final knopf = find.descendant(of: find.byKey(ValueKey(platz == 0 ? 'rueckkehr-gastgeber' : 'rueckkehr-gast')), matching: find.byType(MKnopf));
    for (var i = 0; i < 40 && knopf.evaluate().isEmpty; i++) {
      await _warte(5);
    }
    if (knopf.evaluate().isEmpty) return _fund('Nach dem Schließen in „$vorher“ bietet die Startseite keinen Weg zurück an');
    if (_zeiger != null) {
      await t.tap(knopf.first, kind: _zeiger);
    } else {
      if (!await geheZu(t, knopf.first)) await _fund('Nach dem Schließen in „$vorher“: kein Weg zum Knopf zurück');
      await _taste(LogicalKeyboardKey.enter);
    }
    for (var i = 0; i < 60 && _lage == 'einrichtung'; i++) {
      await _warte(5);
    }
    if (_lage == 'einrichtung') return _fund('Nach dem Schließen in „$vorher“ führt „Zurück“ nicht in den Abend');
    stdout.writeln('$_wer: geschlossen in „$vorher“, zurück in „$_lage“');
  }

  /// Was ein anderes Gerät unter [name] hinterlegt hat; wartet darauf.
  Future<String> _lies(String name) async {
    final datei = File('$ordner/$name');
    while (!datei.existsSync() || datei.lengthSync() == 0) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    }
    return datei.readAsStringSync();
  }

  /// Alles, was sich gerade drücken lässt.
  List<(FocusNode, String)> _knoepfe() {
    final k = primaryFocus;
    List<(FocusNode, String)> im(FocusScopeNode? bereich) => [
          for (final x in bereich?.traversalDescendants ?? const <FocusNode>[])
            if (x is! FocusScopeNode && !MFokus.inSzene(x) && !MFokus.gesperrt(x))
              if (x.context case final Element ort when ort.mounted && Actions.maybeFind<ActivateIntent>(ort) != null) (x, _name(ort)),
        ];
    var bereich = k is FocusScopeNode ? k : k?.enclosingScope;
    if (_zeiger != null && k?.context != null && !(ModalRoute.of(k!.context!)?.isCurrent ?? true)) {
      // Wer tippt, sieht das offene Fenster, auch wenn die Tasten noch der Seite dahinter gehören.
      Route<dynamic>? oben;
      Navigator.of(k.context!).popUntil((seite) {
        oben = seite;
        return true;
      });
      if (oben case ModalRoute<dynamic>(:final subtreeContext?)) bereich = FocusScope.of(subtreeContext);
    }
    var alle = im(bereich);
    // Wer tippt, sieht auch die Knöpfe rund um eine Szene, die gerade die Tasten hat.
    while (_zeiger != null && alle.every((x) => _tabu.hasMatch(x.$2)) && bereich?.enclosingScope != null) {
      bereich = bereich!.enclosingScope;
      alle = im(bereich);
    }
    return alle;
  }

  Future<void> _schritt(String lage) async {
    // Aufgaben zum Anfassen haben eigene Prüfungen (griffe_test.dart).
    final aufgabe = find.byType(HandgriffSzene);
    if (aufgabe.evaluate().isNotEmpty) {
      t.widget<HandgriffSzene>(aufgabe.last).onFertig(const HandgriffErgebnis(geschafft: true, guete: 3));
      return _warte(6);
    }
    // Im Streifzug läuft der Detektiv erst hin; wer dabei weiterdrückt, schickt ihn woandershin.
    for (var i = 0; i < 60 && _sitzung?.streifzug.unterwegs != null; i++) {
      await _warte(5);
    }
    final k = primaryFocus;
    if (_zeiger == null && k != null && MFokus.inSzene(k)) {
      await _taste(LogicalKeyboardKey.keyL);
      if (primaryFocus == k) {
        // Kein Knopf frei: warten, dann laufen, dann ansprechen.
        await _warte(4);
        if (primaryFocus == k) {
          for (var i = 0; i < 6; i++) {
            await _taste([LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight][zufall.nextInt(4)]);
          }
          await _taste(LogicalKeyboardKey.enter);
        }
      }
      return;
    }
    for (final x in _zeiger == null ? nurZumTippen(t, find.byType(MordakteApp)) : const <String>{}) {
      // Sprechblasen und Würfel lassen sich auch antippen, daneben steht der Knopf dafür.
      if (!RegExp(r'[.?!…]“+$|wuerfel-anfassen').hasMatch(x)) await _fund(x);
    }
    var knoepfe = [for (final x in _knoepfe()) if (!_tabu.hasMatch(x.$2)) x];
    if (lage == 'einrichtung') {
      // Allein mit Bots, sonst so, wie es dasteht; LANG_FASSUNG=1 nimmt die lange Fassung dazu.
      final wahl = [for (final x in knoepfe) if (_vorgabe.hasMatch(x.$2) && !_gedrueckt.containsKey('$lage|${_kurz(x.$2)}')) x];
      knoepfe = wahl.isNotEmpty ? wahl : [for (final x in knoepfe) if (MFokus.istHaupt(x.$1)) x];
    }
    if (lage == 'lobby') {
      // Erst wenn alle da sind, beginnt der Abend.
      knoepfe = [for (final x in knoepfe) if (MFokus.istHaupt(x.$1)) x];
      if (_online.dienst!.gaeste.length < gaeste || knoepfe.isEmpty) return _warte(10);
    }
    // Beim Verbinden gibt es nur „Zurück“.
    if (knoepfe.isEmpty && lage == 'einrichtung' && find.byKey(const ValueKey('beitreten-laeuft')).evaluate().isNotEmpty) return _warte(10);
    // Ein Gast ist am Zug: warten. Nur ab und zu macht der Gastgeber ohne ihn weiter, sonst käme hier nie ein Gast zum Würfeln.
    if (find.byType(OhneWartenKnopf).evaluate().isNotEmpty && zufall.nextInt(12) > 0) return _warte(10);
    if (knoepfe.isEmpty && find.byKey(const ValueKey('wuerfelt-gerade')).evaluate().isNotEmpty) return _warte(10);
    if (knoepfe.isEmpty) {
      if (++_leer == 12) {
        stdout.writeln('  Kein Knopf zu erreichen, zuletzt: ${_spuren.join(', ')}\n  Die Wahl liegt in: ${_kette()}');
        await _fund('Kein Knopf zu erreichen');
      }
      if (_zeiger == null) await _taste(const [LogicalKeyboardKey.enter, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowUp][_leer % 3]);
      return _warte(3);
    }
    _leer = 0;
    // Am liebsten, was noch nie dran war; der Hauptknopf darf öfter, Schließen und Vorlesen seltener.
    double last(FocusNode x, String name) => ((_gedrueckt['$lage|${_kurz(name)}'] ?? 0) + 0.7 * (_gedrueckt[_kurz(name)] ?? 0)) * (MFokus.istHaupt(x) ? 0.34 : 1) + (MFokus.nebensache(x) ? 1.5 : 0) + zufall.nextDouble() * 0.3;
    final (knoten, name) = (knoepfe.map((x) => (last(x.$1, x.$2), x)).reduce((a, b) => a.$1 <= b.$1 ? a : b)).$2;
    // Was in einer früheren Runde schon dran war, lockt weniger.
    _gedrueckt[_kurz(name)] = (_gedrueckt[_kurz(name)] ?? 0) + 1;
    final oft = _gedrueckt['$lage|${_kurz(name)}'] = (_gedrueckt['$lage|${_kurz(name)}'] ?? 0) + 1;
    // Am eigenen Gerät ist hier gerade nichts mehr zu tun: warten, bis die anderen weiter sind.
    if (platz != null && oft > 3 && knoepfe.length > 1 && !MFokus.istHaupt(knoten) && !_knoepfe().any((x) => x.$2.startsWith(RegExp('Zurück|Back|Schließen|Close')))) return _warte(12);
    // Alles gesehen auf dieser Seite im Abend: mit B wieder hinaus.
    if (oft > 3 && !MFokus.istHaupt(knoten) && _knoepfe().any((x) => x.$2.startsWith(RegExp('Zurück|Back|Schließen|Close')))) {
      _merke('$lage: B');
      if (_zeiger == null) {
        await _taste(LogicalKeyboardKey.escape);
      } else {
        final (raus, wie) = _knoepfe().firstWhere((x) => x.$2.startsWith(RegExp('Zurück|Back|Schließen|Close')));
        if (!await _tippeAuf(raus, wie)) await _fund('Nicht anzutippen: „$wie“ (${raus.rect}). ${_darunter(raus)}');
      }
      return _warte(3);
    }
    final ort = knoten.context;
    if (ort == null) return;
    if (_zeiger != null) {
      if (!await _tippeAuf(knoten, name)) {
        final verdeckt = ort.mounted && !(ModalRoute.of(ort)?.isCurrent ?? true);
        if (ort.mounted && knoten.context != null && !verdeckt) await _fund('Nicht anzutippen: „$name“ (${knoten.rect}). ${_darunter(knoten)}');
        return;
      }
      _merke('$lage: $name');
      await _warte(name == _zuletzt ? 40 : 3);
      _zuletzt = name;
      return;
    }
    final ziel = find.byElementPredicate((e) => e == ort);
    if (!await geheZu(t, ziel) && !await geheZu(t, ziel, zeilenZuerst: true)) {
      _druecke += gedrueckt;
      // Ist unterwegs ein Fenster aufgegangen, liegt der Knopf dahinter.
      final verdeckt = ort.mounted && !(ModalRoute.of(ort)?.isCurrent ?? true);
      if (ziel.evaluate().isNotEmpty && knoten.context != null && !MFokus.gesperrt(knoten) && !verdeckt) {
        await _fund('Kein Weg zu „$name“ (${knoten.rect})');
        if (_spur || platz != null) stdout.writeln('  ${wegBeschreibung.reversed.take(30).toList().reversed.join(' | ')}');
      }
      return;
    }
    _druecke += gedrueckt;
    _merke('$lage: $name ($gedrueckt)');
    await _taste(LogicalKeyboardKey.enter);
    // Steht danach dasselbe da, braucht vielleicht etwas seine Zeit.
    await _warte(name == _zuletzt ? 40 : 3);
    _zuletzt = name;
  }

  Future<void> _taste(LogicalKeyboardKey k) async {
    _druecke++;
    await taste(t, k);
  }
}
