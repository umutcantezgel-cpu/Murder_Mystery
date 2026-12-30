// Spielt Kapitel in der echten Oberfläche: tippt Szenen weiter, stellt Fragen, zeigt Beweise, verhört, verbindet und
// schreibt den Bericht, in zufälliger Reihenfolge und immer über die Knöpfe. Nennt Fehler im Aufbau, abgeschnittenen
// Text, Knöpfe, die man nicht trifft, und Stellen, an denen es nicht weitergeht.
//   KAP=geschichte_24 GERAET=handy SPRACHE=en flutter test --no-pub tool/ermittlung/durchspiel_test.dart
// GERAET: handy, klein, quer, laptop, pc. SAAT ändert die Reihenfolge, SCHRIFT vergrößert die Schrift, BILD=1 legt zu
// jedem Fund ein Bild nach build/bild/durchspiel/, NEUSTART=1 beendet die App mitten in Szenen, TASTEN=1 nimmt nur die
// Tasten, die auch der Controller hat, und schreibt nach build/durchspiel/wege/, wie viele es bis zu jedem Knopf waren.
// OHNE_NETZ=1: Ab der Titelseite kommt keine Datei mehr an, kein Bild, kein Ton, kein Text.
// WILD=1 drückt dazwischen immer wieder blind herum, auf der Karte, in Gesprächen, Verhören und Aufgaben, und geht auch
// einmal hinaus. Danach muss sich das Kapitel trotzdem zu Ende spielen lassen.
// FINGER=1 nennt am Ende, was unterwegs für den Finger zu klein war oder für Vorlesehilfen keinen Namen hatte.
// ABGEBEN=1 löst keine Aufgabe, sondern drückt auf „Tipp“, bis jemand anders übernimmt.
// Viele Kapitel auf einmal: tool/ermittlung/durchspielen.py
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/block.dart';
import 'package:mordakte/ermittlung/entscheidung.dart';
import 'package:mordakte/ermittlung/fundstelle.dart';
import 'package:mordakte/ermittlung/gespraech.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/kapitelende.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/verhoer.dart';
import 'package:mordakte/ermittlung/vorlegen.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/schleichen.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/lausch_tafel.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';
import 'blick.dart';
import 'flaechen.dart';
import 'tasten.dart';

void main() {
  final umgebung = Platform.environment;
  durchspiele(umgebung['KAP'] ?? 'geschichte_24', umgebung['GERAET'] ?? 'handy', umgebung['SPRACHE'] ?? 'de');
}

/// Ein Kapitel je Aufruf: Was das Spiel einmal geladen hat, gehört zur Uhr des ersten Tests.
void durchspiele(String kapitel, String geraet, String sprache) {
  final umgebung = Platform.environment;
  final schrift = double.parse(umgebung['SCHRIFT'] ?? '1'), saat = int.parse(umgebung['SAAT'] ?? '1');

  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${umgebung['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  testWidgets('$kapitel $geraet $sprache', (t) => _Spieler(t, kapitel, geraet, sprache, schrift, Random(saat), bilder: umgebung['BILD'] != null).spiele(), timeout: Timeout.none);
}

class _Spieler {
  _Spieler(this.t, this.kapitel, this.geraet, this.sprache, this.schrift, this.zufall, {required this.bilder});

  final WidgetTester t;
  final String kapitel, geraet, sprache;
  final double schrift;
  final Random zufall;
  final bool bilder;

  /// Beendet das Spiel immer wieder mitten in einer Szene (`NEUSTART=1`).
  final bool neustart = Platform.environment['NEUSTART'] != null;

  /// Spielt mit den Tasten, die auch der Controller hat, und tippt nirgends (`TASTEN=1`).
  final bool tasten = Platform.environment['TASTEN'] != null;

  /// Ab der Titelseite scheitert jeder Abruf (`OHNE_NETZ=1`). Das Kapitel ist da schon geladen und muss bis zum Ende gehen.
  final bool ohneNetz = Platform.environment['OHNE_NETZ'] != null;

  /// Drückt zwischen den Zügen blind herum (`WILD=1`).
  final bool wild = Platform.environment['WILD'] != null;

  /// Aufgaben, an denen schon blind gedrückt wurde.
  final _versucht = <String>{};

  /// Die letzten blinden Drücke, für die Meldungen.
  final _spur = <String>[];

  final _rahmen = GlobalKey();
  final funde = <String, int>{};
  final _gezeigt = <String>{};

  /// Woran gerade gespielt wird, für die Meldungen.
  String wo = 'Titel';

  /// Je Knopf: wie viele Tasten bis dorthin.
  final _wege = <String>[];

  L get l => L.of(t.element(find.byType(ErmittlungSeite)));
  ErmittlungsKarte get karte => t.widget<GameView>(find.byType(GameView)).session as ErmittlungsKarte;
  ErmittlungsStand get stand => karte.stand;
  Finder get _tippen => find.byKey(const ValueKey('szene-tippen'));

  Future<void> warte([int mal = 3, int ms = 120]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(Duration(milliseconds: ms));
    }
  }

  /// Dateien vom Gerät kommen im Test nur so an.
  Future<void> lade([int mal = 1]) async {
    for (var i = 0; i < mal; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> melde(String was) async {
    // Derselbe Befund an vielen Orten zählt einmal.
    final neu = !funde.containsKey(was);
    funde[was] = (funde[was] ?? 0) + 1;
    if (!neu) return;
    final satz = '$wo: ${was.replaceAll('\n', ' ')}';
    stdout.writeln('[$kapitel $geraet $sprache] $satz');
    if (_spur.isNotEmpty) stdout.writeln('  zuletzt blind: ${_spur.skip(max(0, _spur.length - 14)).join(' | ')}');
    if (!bilder || funde.length > 40) return;
    await t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/durchspiel/${kapitel}_${geraet}_${sprache}_${funde.length}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
  }

  /// Was am Bild gerade nicht stimmt: Fehler beim Aufbau, Text mit Auslassungspunkten, Text über den Rand hinaus.
  Future<void> pruefe() async {
    await t.pump(const Duration(milliseconds: 16));
    for (final s in blicke(t, t.renderObject(find.byType(ErmittlungSeite)))) {
      // Ein Bild, das fehlt, bleibt leer. Nur was das Spiel zum Weitergehen braucht, ist ein Fund.
      if (ohneNetz && s.contains('Unable to load asset: "assets/')) continue;
      // Blind gedrückt wird auch mitten im Blättern.
      if (wild && s.contains('ragt hinaus')) continue;
      await melde(s);
    }
    _flaechen?.miss();
    if (!tasten || find.byType(HandgriffSzene).evaluate().isNotEmpty) return;
    for (final s in nurZumTippen(t, find.byType(ErmittlungSeite))) {
      await melde(s);
    }
  }

  late final Flaechen? _flaechen = Platform.environment['FINGER'] == null ? null : Flaechen(t);

  /// Tippt wie ein Finger: rollt hin und meldet, wenn etwas darüberliegt.
  Future<bool> tippe(Finder f, String was) async {
    if (f.evaluate().isEmpty) {
      await melde('„$was“ fehlt');
      return false;
    }
    if (tasten) {
      if (await geheZu(t, f)) {
        _wege.add('$gedrueckt\t$wo\t$was');
        await taste(t, LogicalKeyboardKey.enter);
        await warte(1);
        return true;
      }
      if (f.evaluate().isEmpty) return false;
      await melde('„$was“ ist mit den Tasten nicht zu erreichen');
    }
    final ziel = f.last;
    if (ziel.hitTestable().evaluate().isEmpty) {
      await t.ensureVisible(ziel);
      await warte(2);
    }
    if (ziel.hitTestable().evaluate().isEmpty) {
      await melde('„$was“ lässt sich nicht antippen');
      return false;
    }
    await t.tap(ziel, warnIfMissed: false);
    await warte(1);
    return true;
  }

  Finder _knopf(String text) => find.widgetWithText(MKnopf, text);

  /// Liest eine Szene bis zum Ende.
  String? _widerlegt;
  final _schonWiderlegt = <String>{};

  Future<void> lies() async {
    await warte(2);
    var n = 0;
    // Mitten in der Szene schließt das System die App; beim nächsten Mal geht sie von vorn los.
    if (neustart && _tippen.evaluate().isNotEmpty && stand.offeneSzene != null && zufall.nextInt(4) == 0) await _neuStarten();
    while (_tippen.evaluate().isNotEmpty || find.byType(WiderlegtMoment).evaluate().isNotEmpty) {
      if (++n > 400) {
        await melde('die Szene hört nicht auf');
        return;
      }
      if (n % 3 == 1) await pruefe();
      if (find.byType(WiderlegtMoment).evaluate().firstOrNull case final w?) {
        // Ein widerlegter Satz ist widerlegt: Dieselbe Szene kommt nicht noch einmal.
        final satz = (w.widget as WiderlegtMoment).satz;
        if (satz != _widerlegt && !_schonWiderlegt.add(satz)) await melde('zum zweiten Mal widerlegt: $satz');
        _widerlegt = satz;
      } else {
        _widerlegt = null;
      }
      if (_tippen.evaluate().isNotEmpty) {
        // In der Mitte liegt manchmal die Zeile von vorhin, die sich aufklappen lässt; der Knopf gilt immer.
        final knopf = _knopf(l.ermittlung_weiter).hitTestable();
        tasten ? await taste(t, LogicalKeyboardKey.enter) : await t.tap(knopf.evaluate().isNotEmpty ? knopf.last : _tippen.last, warnIfMissed: false);
      }
      await warte(1);
    }
    await warte(2);
    await _beruhige();
  }

  /// Entscheidungen, die sich von selbst öffnen.
  Future<void> _beruhige() async {
    // Ein blinder Druck kann schon gewählt haben, dann fallen die Karten noch.
    if (wild) await warte(8);
    if (find.byType(WahlFenster).evaluate().isEmpty) return;
    final vorher = wo;
    final e = stand.offeneWahl;
    if (e == null) return;
    wo = 'Wahl ${e.id}';
    await warte(8);
    await pruefe();
    final o = e.wahl!.optionen[zufall.nextInt(e.wahl!.optionen.length)];
    await tippe(find.byKey(ValueKey('entscheidung-${o.id}')), o.text);
    await warte(8);
    // Manche Fassung fragt nach dem ersten Tippen noch einmal.
    if (stand.offeneWahl == e && find.byType(WahlFenster).evaluate().isNotEmpty) await tippe(find.byKey(ValueKey('entscheidung-${o.id}')), o.text);
    await warte(4);
    wo = vorher;
    await lies();
  }

  /// Schließt alles, bis die Karte frei ist.
  Future<void> hinaus() async {
    if (wild) await _hinein();
    await lies();
    for (var i = 0; i < 6 && !_frei; i++) {
      // Blind gerät man auch in den Rückblick und in Aufgaben; hinaus führt überall B.
      final zu = find.byIcon(Icons.close_rounded);
      if (zu.evaluate().isEmpty && !wild) break;
      tasten || wild ? await taste(t, LogicalKeyboardKey.escape) : await t.tap(zu.last, warnIfMissed: false);
      await warte(3);
      await lies();
    }
  }

  // --- Blind drücken ---------------------------------------------------------------

  Finder get _draussen => find.byKey(const ValueKey('draussen'));

  static String _name(Element e) {
    final worte = <String>[];
    void lies(Element x) {
      if (x.widget case final Text w) worte.add(w.data ?? w.textSpan?.toPlainText() ?? '');
      if (x.widget case final Icon w when worte.isEmpty) worte.add('Zeichen ${w.icon?.codePoint.toRadixString(16)}');
      x.visitChildren(lies);
    }

    lies(e);
    final text = worte.join(' ').replaceAll('\n', ' ').trim();
    return text.length > 40 ? '${text.substring(0, 40)} …' : text;
  }

  /// Drückt [mal] irgendetwas, wie jemand, der nicht liest: Knöpfe, leere Flächen, Tasten, und zieht quer über das Bild.
  Future<void> _blind(int mal) async {
    for (var n = 0; n < mal && !_ende && _draussen.evaluate().isEmpty; n++) {
      final wurf = zufall.nextInt(12), groesse = t.view.physicalSize;
      Offset irgendwo() => Offset(zufall.nextDouble() * (groesse.width - 2) + 1, zufall.nextDouble() * (groesse.height - 2) + 1);
      if (wurf == 0) {
        _spur.add('B');
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
      } else if (wurf == 1) {
        final k = const [LogicalKeyboardKey.enter, LogicalKeyboardKey.keyL, LogicalKeyboardKey.keyN, LogicalKeyboardKey.space, LogicalKeyboardKey.arrowDown][zufall.nextInt(5)];
        _spur.add('Taste ${k.keyLabel}');
        await t.sendKeyEvent(k, character: '');
      } else if (wurf == 2) {
        final ort = irgendwo();
        _spur.add('Fläche ${ort.dx.round()},${ort.dy.round()}');
        await t.tapAt(ort);
      } else if (wurf == 3) {
        _spur.add('ziehen');
        await t.dragFrom(irgendwo(), irgendwo() - irgendwo());
      } else {
        final da = primaryFocus, bereich = da is FocusScopeNode ? da : da?.enclosingScope;
        final knoepfe = [
          for (final x in bereich?.traversalDescendants ?? const <FocusNode>[])
            if (x.context case final Element e when e.mounted && x is! FocusScopeNode && !MFokus.inSzene(x) && !MFokus.gesperrt(x) && Actions.maybeFind<ActivateIntent>(e) != null) (x, _name(e)),
        ];
        if (knoepfe.isEmpty) {
          _spur.add('Mitte');
          await t.tapAt(groesse.center(Offset.zero));
        } else {
          final (knoten, name) = knoepfe[zufall.nextInt(knoepfe.length)];
          _spur.add('„$name“');
          if (tasten) {
            knoten.requestFocus();
            await t.pump(const Duration(milliseconds: 40));
            await t.sendKeyEvent(LogicalKeyboardKey.enter);
          } else if ((Offset.zero & groesse).contains(knoten.rect.center)) {
            await t.tapAt(knoten.rect.center);
          }
        }
      }
      await warte(1 + zufall.nextInt(3));
      if (_draussen.evaluate().isEmpty) await pruefe();
    }
  }

  /// Wer hinausgeraten ist, öffnet das Kapitel wieder.
  Future<void> _hinein() async {
    if (_draussen.evaluate().isEmpty) return;
    _spur.add('draußen');
    _router!.go('/');
    for (var i = 0; i < 200 && find.byType(GameView).evaluate().isEmpty; i++) {
      await lade();
    }
    if (find.byType(GameView).evaluate().isEmpty) return melde('nach dem Hinausgehen öffnet sich das Kapitel nicht');
    await lade(20);
    _halteWelt();
  }

  /// Blind herumdrücken, danach mit B zurück auf die Karte. Wer ganz hinausgeraten ist, kommt wieder.
  Future<void> _wild() async {
    final vorher = wo;
    wo = 'Blind';
    await _blind(8 + zufall.nextInt(16));
    await _hinein();
    await lies();
    for (var i = 0; i < 14 && !_ende && !_frei; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await warte(6);
      if (_draussen.evaluate().isNotEmpty) return melde('B führt aus einem Fenster ganz hinaus');
      await lies();
    }
    if (!_ende && !_frei) await melde('B führt nicht zurück auf die Karte');
    wo = vorher;
  }

  bool get _frei => t.widget<GameView>(find.byType(GameView)).steuerung;
  bool get _ende => find.byType(EndeFenster).evaluate().isNotEmpty;

  /// Alles Neue, was jetzt möglich ist, als Wege durch die Oberfläche.
  List<Future<void> Function()> _zuege() {
    final s = stand, k = s.kapitel;
    return [
      for (final st in s.stellen)
        if (s.offen(st)) () => _stelle(st),
      for (final d in k.dinge.keys)
        if (!s.weiss('ding:$d') && !s.verschlossen(d) && !karte.dingFehlt(d)) () => _ding(d),
      for (final p in s.personen.keys)
        if (s.gespraechMit(p) != null || s.verhoerMit(p) != null) ...[
          if (!s.gegruesst(p) || s.themen(p).any((x) => !s.gefragt(x))) () => _person(p),
          for (final (i, r) in (s.gespraechMit(p)?.reaktionen ?? const <Reaktion>[]).indexed)
            if (r.fakten.where(s.weiss).firstOrNull case final f? when gilt(r.wenn, s.weiss) && !s.weiss('reaktion:${s.gespraechMit(p)?.id}:$i:$f') && !_gezeigt.contains('${s.gespraechMit(p)?.id}:$i'))
              () async {
                final was = '${s.gespraechMit(p)?.id}:$i';
                _gezeigt.add(was);
                await _zeige(p, f);
                // Kam ein Neustart dazwischen, ist die Karte noch auf der Hand.
                if (!stand.weiss('reaktion:$was:$f')) _gezeigt.remove(was);
              },
          if (s.verhoerMit(p) case final v? when v.runden[s.verhoerStand(v).runde].behauptungen.any((b) => b.bricht.any(s.weiss))) () => _verhoer(v),
        ],
      for (final f in s.notizbuch)
        if (s.pruefbar(f.id)) () => _pruefeFakt(f),
      for (final x in k.schluesse)
        if (!s.verbunden(x) && x.aus.every(s.weiss)) () => _verbinde(x.aus),
      if (s.berichtOffen) _bericht,
    ];
  }

  Future<void> _stelle(Stelle st) async {
    wo = 'Stelle ${st.id}';
    karte.versetze(st.platz);
    karte.onZiel(stelle: st);
    await lies();
    if (find.byType(StellenFenster).evaluate().isEmpty) return;
    await warte(6);
    await pruefe();
    for (var n = 0; n < 12 && find.byType(StellenFenster).evaluate().isNotEmpty; n++) {
      final h = stand.handgriffe(st).where((h) => !stand.griffGetan(st, h) && (h.braucht == null || stand.weiss(h.braucht!))).firstOrNull;
      if (h == null) break;
      wo = 'Stelle ${st.id}, ${h.id}';
      // Blind steht man inzwischen vielleicht vor etwas anderem.
      if (wild && find.byKey(ValueKey('griff-${h.id}')).evaluate().isEmpty) return hinaus();
      if (!await tippe(find.byKey(ValueKey('griff-${h.id}')), h.text)) return stand.greife(st, h).zeilen.clear();
      await warte(6);
      if (h.raetsel case final r? when !stand.raetselGeloest(r)) await _raetsel(stand.kapitel.raetselVon[r]!);
      await lies();
      await warte(3);
    }
  }

  Future<void> _ding(String d) async {
    wo = 'Ding $d';
    await hinaus();
    final kachel = karte.dingKachel(d);
    if (kachel == null) {
      await melde('steht nicht auf der Karte');
      stand.benutze(d);
      return;
    }
    karte.benutzeDing(kachel.$1, kachel.$2);
    await lies();
    if (stand.weiss('ding:$d')) return;
    // Türen, die einfach offen stehen und zu denen nichts geschrieben ist, benutzt niemand.
    if (stand.kapitel.dinge[d]!.zeilen.isNotEmpty) await melde('lässt sich nicht benutzen');
    stand.benutze(d);
  }

  Future<void> _raetsel(Raetsel r) async {
    wo = 'Aufgabe ${r.id} (${r.daten['handgriff'] ?? r.art.name})';
    if (r.art == RaetselArt.schleichen) {
      await lies();
      await warte(4);
      await pruefe();
      if (find.byType(LauschTafel).evaluate().isEmpty) return melde('der Gang beginnt nicht');
      if (Platform.environment['ABGEBEN'] != null) {
        // Dreimal misslungen, dann geht jemand anders.
        for (var i = 0; i < 3; i++) {
          t.widget<LauschTafel>(find.byType(LauschTafel)).gang.onEnde!(i.isEven ? SchleichEnde.verloren : SchleichEnde.entdeckt);
          await warte(16);
          await lies();
          await warte(4);
          final st = stand.kapitel.stellen.firstWhere((s) => stand.handgriffe(s).any((h) => h.raetsel == r.id)), h = stand.handgriffe(st).firstWhere((h) => h.raetsel == r.id);
          if (find.byType(StellenFenster).evaluate().isEmpty) {
            karte.onZiel(stelle: st);
            await lies();
            await warte(6);
          }
          if (!await tippe(find.byKey(ValueKey('griff-${h.id}')), h.text)) return;
          await warte(6);
          if (i < 2) {
            await lies();
            await warte(4);
            if (find.byType(LauschTafel).evaluate().isEmpty) return melde('der Gang beginnt nicht noch einmal');
          }
        }
        await pruefe();
        if (!await tippe(find.byKey(const Key('handgriff-knopf')), 'Abgeben')) return;
        await warte(4);
        return lies();
      }
      t.widget<LauschTafel>(find.byType(LauschTafel)).gang.onEnde!(SchleichEnde.gelungen);
      return warte(16);
    }
    final szene = find.byType(HandgriffSzene);
    if (szene.evaluate().isEmpty) {
      if (wild) return hinaus();
      return melde('die Aufgabe öffnet sich nicht');
    }
    await lade(2);
    await warte(4, 300);
    await pruefe();
    // Nur beim ersten Mal, sonst drückt sich der Blinde immer wieder hinaus, bevor sie gelöst ist.
    if (wild && _versucht.add(r.id)) {
      await _blind(6 + zufall.nextInt(20));
      if (szene.evaluate().isEmpty || _draussen.evaluate().isNotEmpty) return lies();
    }
    // Mit ABGEBEN=1 so, wie es jemand macht, der nicht weiterkommt: Tipps, bis jemand anders übernimmt.
    if (Platform.environment['ABGEBEN'] != null && r.daten['handgriff'] != 'befragen') {
      final ja = find.byKey(const Key('handgriff-knopf')), nein = find.byKey(const Key('handgriff-lieber'));
      for (var i = 0; i < 40 && nein.evaluate().isEmpty && szene.evaluate().isNotEmpty; i++) {
        final tipp = find.byKey(const Key('handgriff-tipp')).hitTestable();
        if (tipp.evaluate().isNotEmpty) {
          await t.tap(tipp, warnIfMissed: false);
        } else if (ja.evaluate().isNotEmpty && nein.evaluate().isEmpty) {
          await t.tap(ja.last, warnIfMissed: false);
        }
        await warte(2, 300);
      }
      if (nein.evaluate().isNotEmpty) {
        await pruefe();
        await tippe(ja, 'Abgeben');
        await warte(4);
        if (!stand.raetselGeloest(r.id)) await melde('abgegeben und trotzdem nicht gelöst');
        return;
      }
      if (szene.evaluate().isEmpty) return;
    }
    // Lösen können die Aufgaben ihre eigenen Tests; hier zählt, dass sie aufgehen und es danach weitergeht.
    t.widget<HandgriffSzene>(szene).onFertig(HandgriffErgebnis(geschafft: true, guete: 3, gefunden: r.funde.keys.toSet()));
    await warte(3);
  }

  Future<bool> _hin(String p) async {
    if (find.byType(GespraechsFenster).evaluate().isNotEmpty) return true;
    karte.versetze(stand.personen[p]!);
    karte.onZiel(person: p);
    await lies();
    await warte(6);
    await pruefe();
    return find.byType(GespraechsFenster).evaluate().isNotEmpty;
  }

  Future<void> _person(String p) async {
    wo = 'Gespräch $p';
    if (!await _hin(p)) return;
    for (var n = 0; n < 24 && find.byType(GespraechsFenster).evaluate().isNotEmpty; n++) {
      if (wild && zufall.nextInt(3) == 0) {
        await _blind(8);
        await lies();
        if (find.byType(GespraechsFenster).evaluate().isEmpty || find.byType(VorlegenFenster).evaluate().isNotEmpty) return;
      }
      final x = stand.themen(p).where((x) => !stand.gefragt(x)).firstOrNull;
      if (x == null) break;
      wo = 'Gespräch $p, ${x.id}';
      if (!await tippe(find.byKey(ValueKey('frage-${x.id}')), x.frage)) {
        stand.frage(x);
        continue;
      }
      await warte(4);
      await lies();
      await warte(3);
    }
  }

  /// Legt eine Karte aus der Hand vor, so wie man am Handy den Fächer schiebt.
  Future<void> _lege(String fakt) async {
    await warte(4);
    await pruefe();
    final fenster = find.byType(VorlegenFenster);
    if (fenster.evaluate().isEmpty) {
      final zeile = find.byKey(ValueKey('fakt-$fakt'));
      await tippe(zeile, 'Karte $fakt');
      return;
    }
    final karten = t.widget<VorlegenFenster>(fenster).fakten;
    final ziel = karten.indexWhere((f) => f.id == fakt);
    bool vorn() => find.descendant(of: fenster, matching: find.byKey(ValueKey(fakt))).evaluate().isNotEmpty;
    for (var n = 0; n < 200 && !vorn(); n++) {
      final jetzt = karten.indexWhere((f) => find.descendant(of: fenster, matching: find.byKey(ValueKey(f.id))).evaluate().isNotEmpty);
      await t.sendKeyEvent(jetzt < ziel ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft);
      await warte(3, 200);
    }
    if (!vorn()) return melde('die Karte „$fakt“ kommt nicht nach vorn');
    await warte(3, 200);
    await pruefe();
    await tippe(find.byKey(const ValueKey('hand-vorlegen')), l.ermittlung_hand_zeigen);
    await warte(6);
  }

  Future<void> _zeige(String p, String fakt) async {
    wo = 'Zeigen $p, $fakt';
    if (!await _hin(p)) return;
    if (!await tippe(find.text(l.ermittlung_zeigen), l.ermittlung_zeigen)) return;
    await _lege(fakt);
    await lies();
  }

  Future<void> _verhoer(Verhoer v) async {
    wo = 'Verhör ${v.id}';
    if (!await _hin(v.person)) return;
    if (!await tippe(_knopf(l.ermittlung_verhoer), l.ermittlung_verhoer)) return;
    for (var n = 0; n < 40; n++) {
      await lies();
      await warte(6);
      if (find.byType(VerhoerFenster).evaluate().isEmpty) return;
      if (wild && zufall.nextInt(2) == 0) {
        await _blind(8);
        await lies();
        if (find.byType(VerhoerFenster).evaluate().isEmpty || find.byType(VorlegenFenster).evaluate().isNotEmpty) return;
      }
      final runde = stand.verhoerStand(v).runde;
      wo = 'Verhör ${v.id}, Runde ${runde + 1}';
      await pruefe();
      final saetze = v.runden[runde].behauptungen;
      final i = saetze.indexWhere((b) => b.bricht.any(stand.weiss));
      if (i < 0) return;
      // Erst nachhaken, wo es geht, dann widersprechen.
      for (final (j, b) in saetze.indexed) {
        if (b.mehr.isEmpty || stand.verhoerStand(v).gehoert.contains(j)) continue;
        await tippe(find.byKey(ValueKey('satz-$j')), b.text);
        await warte(4);
        await pruefe();
        await tippe(_knopf(l.ermittlung_nachhaken), l.ermittlung_nachhaken);
        await lies();
        await warte(3);
        // Nach einem Neustart steht man wieder auf der Karte.
        if (find.byType(VerhoerFenster).evaluate().isEmpty) return;
      }
      await tippe(find.byKey(ValueKey('satz-$i')), saetze[i].text);
      await warte(3);
      await tippe(_knopf(l.ermittlung_widersprechen), l.ermittlung_widersprechen);
      await _lege(saetze[i].bricht.firstWhere(stand.weiss));
      await warte(12);
    }
  }

  /// Schlägt das Notizbuch als Liste auf; einmal umgestellt, bleibt es so.
  Future<void> _notizbuch() async {
    await hinaus();
    await tippe(find.byIcon(Icons.menu_book_rounded), l.ermittlung_notizbuch);
    await warte(6);
    await pruefe();
    if (_knopf(l.ermittlung_liste).evaluate().isNotEmpty) {
      await tippe(_knopf(l.ermittlung_liste), l.ermittlung_liste);
      await warte(4);
      await pruefe();
    }
  }

  Future<void> _pruefeFakt(Fakt f) async {
    wo = 'Notiz ${f.id}';
    await _notizbuch();
    if (!await tippe(find.byKey(ValueKey('fakt-${f.id}')), f.titel)) return;
    await warte(4);
    await pruefe();
    for (final i in f.pruefung!.loesung) {
      await tippe(find.text(f.zeilen[i]), f.zeilen[i]);
    }
    await tippe(_knopf(l.ermittlung_anstreichen), l.ermittlung_anstreichen);
    await lies();
  }

  Future<void> _verbinde(Set<String> aus) async {
    wo = 'Verbinden ${aus.join(' + ')}';
    await _notizbuch();
    final breit = _knopf(l.ermittlung_verbinden).evaluate().isEmpty;
    if (!breit) await tippe(_knopf(l.ermittlung_verbinden), l.ermittlung_verbinden);
    await warte(2);
    for (final f in aus) {
      await tippe(find.byKey(ValueKey('fakt-$f')), f);
      if (breit) await tippe(_knopf(l.ermittlung_dazu), l.ermittlung_dazu);
      await warte(1);
    }
    await pruefe();
    await tippe(_knopf(l.ermittlung_passt_zusammen), l.ermittlung_passt_zusammen);
    await lies();
    if (!stand.kapitel.schluesse.any((x) => x.aus.length == aus.length && x.aus.containsAll(aus) && stand.verbunden(x))) await melde('lässt sich nicht verbinden');
  }

  Future<void> _bericht() async {
    wo = 'Bericht';
    await hinaus();
    if (!await tippe(_knopf(l.ermittlung_bericht_schreiben), l.ermittlung_bericht_schreiben)) return;
    await warte(6);
    await pruefe();
    final b = stand.kapitel.bericht!;
    for (final MapEntry(key: luecke, value: x) in b.luecken.entries) {
      if (stand.eingesetzt(luecke) == x.wort) continue;
      final wort = b.listen[x.liste]![x.wort].text;
      // Das Blatt rollt noch zur nächsten freien Lücke; erst danach zählt das eigene Rollen.
      await warte(2);
      await t.ensureVisible(find.byKey(ValueKey('luecke-$luecke')));
      // Die erste freie Lücke ist schon offen; noch einmal getippt ginge sie zu.
      if (find.widgetWithText(Wortkarte, wort).evaluate().isEmpty || !_offen(b, luecke)) await tippe(find.byKey(ValueKey('luecke-$luecke')), 'Lücke $luecke');
      await warte(1);
      await tippe(find.widgetWithText(Wortkarte, wort), wort);
      await warte(1);
      if (stand.eingesetzt(luecke) != x.wort) await melde('„$wort“ landet nicht in „$luecke“');
    }
    await pruefe();
    await tippe(_knopf(l.ermittlung_einreichen), l.ermittlung_einreichen);
    await warte(20);
    await lies();
  }

  bool _offen(Bericht b, String luecke) {
    final m = find.ancestor(of: find.byKey(ValueKey('luecke-$luecke')), matching: find.byType(Material)).evaluate().firstOrNull?.widget as Material?;
    return m?.color == const Color(0x73FFC531);
  }

  /// Schaut zwischendurch in die Fenster, die man jederzeit öffnen kann.
  Future<void> _umsehen() async {
    await hinaus();
    if (!_frei) return;
    switch (zufall.nextInt(3)) {
      case 0:
        wo = 'Wohin?';
        await tippe(find.byIcon(Icons.map_outlined), l.ermittlung_wohin);
      case 1:
        wo = 'Ziele';
        final zettel = find.byType(ZielZettel);
        if (zettel.evaluate().isEmpty || stand.berichtOffen) return;
        // Ein erledigtes Ziel fällt erst vom Block; so lange liegt es über dem neuen.
        await warte(12, 200);
        await tippe(zettel, 'Ziele');
        await warte(8);
        await pruefe();
        // Ein Umschlag nach dem anderen, bis zum nächsten Schritt.
        for (var n = 0; n < 6 && find.byType(Umschlag).evaluate().isNotEmpty; n++) {
          await tippe(find.byType(Umschlag), 'Umschlag');
          await warte(8);
          await pruefe();
        }
      default:
        wo = 'Notizbuch';
        await tippe(find.byIcon(Icons.menu_book_rounded), l.ermittlung_notizbuch);
    }
    await warte(6);
    await pruefe();
    await hinaus();
  }

  late MetaStore _meta;

  Widget _app(MetaStore meta) {
    _meta = meta;
    return RepaintBoundary(
      key: _rahmen,
      child: ChangeNotifierProvider<MetaStore>.value(
        value: meta,
        child: wild ? _mitWegen() : MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: Locale(sprache),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: L.localizationsDelegates,
          builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: tasten ? Tastatur(zurueck: () async => false, child: kind!) : kind!),
          home: ErmittlungSeite(kapitel: kapitel),
        ),
      ),
    );
  }

  GoRouter? _router;

  /// Mit einem Draußen, damit man das Kapitel auch verlassen kann.
  Widget _mitWegen() => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: buildMordakteTheme(),
    locale: Locale(sprache),
    supportedLocales: L.supportedLocales,
    localizationsDelegates: L.localizationsDelegates,
    builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: Tastatur(zurueck: () async => false, child: kind!)),
    routerConfig: _router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => ErmittlungSeite(kapitel: kapitel))],
      errorBuilder: (_, _) => const Scaffold(key: ValueKey('draussen')),
    ),
  );

  /// Die Spielwelt steht still: Sie neu zu malen, kostet mehr als alles andere, und hier zählt, was davor liegt.
  void _halteWelt() => (t.widget<GameWidget>(find.byWidgetPredicate((w) => w is GameWidget)).game! as MordakteGame).pauseEngine();

  /// Schließt das Spiel und öffnet es wieder: Der Stand kommt aus dem Speicher.
  Future<void> _neuStarten() async {
    final szene = stand.offeneSzene, merkmale = stand.merkmale.length;
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
    await t.pumpWidget(_app(_meta));
    for (var i = 0; i < 200 && _tippen.evaluate().isEmpty && !(find.byType(GameView).evaluate().isNotEmpty && i > 40); i++) {
      await lade();
    }
    if (find.byType(GameView).evaluate().isEmpty) return melde('nach dem Neustart öffnet sich das Kapitel nicht');
    _halteWelt();
    if (_tippen.evaluate().isEmpty) await melde('nach dem Neustart fehlt die Szene $szene');
    if (stand.merkmale.length != merkmale) await melde('nach dem Neustart fehlt etwas im Stand');
  }

  Future<void> spiele() async {
    final horcher = Platform.environment['FINGER'] == null ? null : t.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    // Was das Kapitel davor geladen hat, gehört noch zu dessen Uhr.
    rootBundle.clear();
    t.view.physicalSize = geraeteMasse[geraet]!;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Eingabe.pad.value = tasten;
    if (tasten) FokusRahmen.zeigen();
    addTearDown(() {
      Eingabe.pad.value = false;
      FokusRahmen.verbergen();
    });
    // Was frühere Kapitel mitgeben, liegt schon im Notizbuch.
    final [akte, nr] = kapitel.split(RegExp(r'_(?=\d+$)'));
    final nimmt = ((jsonDecode(File('content/ermittlung/$akte/$nr.json').readAsStringSync()) as Map)['nimmt'] as List? ?? const []).cast<String>();
    final meta = MetaStore.memory()..schliesseErmittlung('${akte}_00', sterne: 3, minuten: 60, mitgenommen: nimmt);
    await t.pumpWidget(_app(meta));
    final weiter = find.widgetWithText(MKnopf, sprache == 'de' ? 'Weiter' : 'Continue');
    for (var i = 0; i < 200 && weiter.evaluate().isEmpty; i++) {
      await lade();
    }
    await warte(10, 200);
    await pruefe();
    if (ohneNetz) {
      final gefragt = <String>{};
      t.binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (m) async {
        final name = Uri.decodeFull(const StringCodec().decodeMessage(m)!);
        if (gefragt.add(name) && !name.startsWith('assets/')) stdout.writeln('ohne Netz gefragt: $name');
        return null;
      });
      rootBundle.clear();
      imageCache
        ..clear()
        ..clearLiveImages();
    }
    await tippe(weiter, 'Weiter');
    await warte(12);
    _halteWelt();
    wo = 'Vorspann';
    await lies();
    var leer = 0;
    for (var n = 0; n < 1500 && !_ende; n++) {
      final zuvor = stand.merkmale.length;
      final z = _zuege();
      if (z.isEmpty) {
        await hinaus();
        if (_ende || ++leer > 4) break;
        await lade(4);
        continue;
      }
      if (n % 9 == 4) await _umsehen();
      if (wild && n % 4 == 2) await _wild();
      if (_ende) break;
      if (!_frei) await hinaus();
      final jetzt = _zuege();
      if (jetzt.isEmpty) continue;
      await jetzt[zufall.nextInt(jetzt.length)]();
      await hinaus();
      if (!_frei && !_ende) {
        await melde('ein Fenster geht nicht zu');
        break;
      }
      // Kein Fortschritt über viele Züge: Hier käme niemand weiter.
      leer = stand.merkmale.length == zuvor ? leer + 1 : 0;
      if (leer > 25) break;
    }
    if (_ende) {
      wo = 'Kapitelende';
      await warte(20, 200);
      await pruefe();
    } else {
      wo = 'Schluss';
      await melde('kommt nicht zum Ende, letztes Ziel ${stand.ziele.lastOrNull?.id}');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
    if (tasten) File('build/durchspiel/wege/${kapitel}_$geraet.txt')..createSync(recursive: true)..writeAsStringSync(_wege.join('\n'));
    for (final f in _flaechen?.funde ?? const <String>[]) {
      stdout.writeln('[$kapitel $geraet $sprache] $f');
    }
    horcher?.dispose();
    expect(funde.keys, isEmpty, reason: '${funde.length} Funde');
  }
}
