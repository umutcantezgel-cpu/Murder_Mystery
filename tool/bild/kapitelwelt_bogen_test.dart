// Bildwerkstatt: eine Stelle eines Kapitels in der Spielwelt: der Detektiv untersucht sie, danach steigt auf,
// was dort zu finden ist, und zuletzt steht die Welt da, wie sie nach allen Handgriffen aussieht. Keine
// Behauptungen; nur zum Ansehen. Aufruf:
//   KAPITEL=geschichte_01 STELLE=dein_schreibtisch flutter test tool/bild/kapitelwelt_bogen_test.dart  →  build/bild/kapitelwelt.png
// Mit BLEIBT=1 (oder BLEIBT=siegel) zeigt es stattdessen alles aus `bleibt.dart`, je Eintrag ein Bild  →  build/bild/bleibt.png
// Mit TATEN=1 (oder TATEN=siegel) zeigt es die Leute bei dem, was sie laut `taten.dart` tun  →  build/bild/taten.png
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bleibt.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show Platz;
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/taten.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte_core/mordakte_core.dart' show NpcView;

import '../../test/schriften.dart';

void main() {
  if (Platform.environment['BLEIBT'] case final nur?) return _bleibt(nur == '1' ? '' : nur);
  if (Platform.environment['TATEN'] case final nur?) return _taten(nur == '1' ? '' : nur);
  final kapitel = Platform.environment['KAPITEL'] ?? 'geschichte_01', stellen = (Platform.environment['STELLE'] ?? 'dein_schreibtisch').split(',');

  testWidgets('Bogen', (t) async {
    await t.runAsync(ladeSchriften);
    const groesse = Size(800, 450);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})))!;
    final bilder = <ui.Image>[];
    for (final id in stellen) {
      final stand = ErmittlungsStand(g.kapitel, gemeinsam: const {'m_vorspann'}, mitgebracht: g.mitgebracht);
      final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
      final stelle = g.kapitel.stellen.firstWhere((s) => s.id == id);
      karte.versetze(stelle.platz);
      final m = karte.wo;
      debugPrint('$id: ${m.dx}/${m.dy}  ${[for (final p in g.daten.szenario.map.props) if ((p.x - m.dx).abs() + (p.y - m.dy).abs() < 5) '${p.type}${p.gestalt == null ? '' : ':${p.gestalt}'} ${p.x},${p.y}'].join('  ')}');
      final game = MordakteGame(session: karte), rahmen = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: rahmen, child: Directionality(textDirection: TextDirection.ltr, child: GameWidget(key: ValueKey(id), game: game))));
      Future<void> warte(double sekunden) async {
        for (var s = 0.0; s < sekunden; s += 0.033) {
          await t.pump(const Duration(milliseconds: 33));
        }
      }

      Future<void> bild() async {
        await t.runAsync(() async => bilder.add(await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage()));
      }

      await warte(1);
      karte.halte(still: true, stelle: stelle);
      await warte(3);
      await bild();
      karte.halte(still: false);
      final gibt = {...stelle.gibt, for (final h in stelle.handgriffe) ...h.gibt};
      karte.feiere([for (final f in g.kapitel.fakten) if (gibt.contains(f.id)) f], karte.handlungsZiel ?? karte.wo);
      await warte(0.9);
      await bild();
      await warte(0.75);
      await bild();
      for (final h in stelle.handgriffe) {
        stand.merke('griff:$id.${h.id}');
      }
      await warte(2.5);
      await bild();
      await t.pumpWidget(const SizedBox());
      await karte.dispose();
      stand.dispose();
    }
    await t.runAsync(() async {
      final rec = ui.PictureRecorder(), c = Canvas(rec);
      for (final (i, b) in bilder.indexed) {
        c.drawImage(b, Offset((i % 2) * groesse.width, (i ~/ 2) * groesse.height), Paint());
      }
      final alles = await rec.endRecording().toImage(groesse.width.toInt() * 2, groesse.height.toInt() * (bilder.length / 2).ceil());
      File('build/bild/kapitelwelt.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await alles.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}

void _bleibt(String nur) {
  testWidgets('Was bleibt', (t) async {
    await t.runAsync(ladeSchriften);
    const groesse = Size(520, 340);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    final bilder = <(String, ui.Image, Offset)>[];
    for (final MapEntry(key: kapitel, value: liste) in bleibendes.entries) {
      if (nur.isNotEmpty && !nur.split(',').any(kapitel.startsWith)) continue;
      final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})))!;
      for (final b in {for (final b in liste) b.nach: b}.values) {
        final stand = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann', b.nach}, mitgebracht: g.mitgebracht);
        final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
        final stelle = g.kapitel.stellen.where((s) => s.id == b.stelle).firstOrNull;
        if (stelle == null && b.wo == null) debugPrint('$kapitel: ${b.stelle} fehlt');
        if (stelle == null) if (b.wo case (final x, final y)) karte.versetze(Platz.kachel(x - 1.2, y + 0.2));
        if (stelle != null) karte.versetze(stelle.platz);
        final m = karte.wo;
        debugPrint('$kapitel ${b.was}: ${m.dx}/${m.dy} → ${[for (final k in karte.kleines) '${k.x.toStringAsFixed(1)}/${k.y.toStringAsFixed(1)}/${k.z}'].join(' ')}  ${[for (final p in g.daten.szenario.map.props) if ((p.x - m.dx).abs() + (p.y - m.dy).abs() < 4) '${p.type}${p.gestalt == null ? '' : ':${p.gestalt}'} ${p.x},${p.y}'].join('  ')}');
        final rahmen = GlobalKey();
        final game = MordakteGame(session: karte);
        await t.pumpWidget(RepaintBoundary(key: rahmen, child: Directionality(textDirection: TextDirection.ltr, child: GameWidget(key: ValueKey(b.nach), game: game))));
        karte.halte(still: true, stelle: stelle);
        for (var i = 0; i < 90; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
        final k = karte.kleines.where((k) => k.id.startsWith('${b.nach}/')).firstOrNull;
        final mitte = k == null ? groesse.center(Offset.zero) : game.worldToScreen(k.x, k.y, k.z);
        await t.runAsync(() async => bilder.add(('$kapitel ${b.was}', await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3), mitte)));
        await t.pumpWidget(const SizedBox());
        await karte.dispose();
        stand.dispose();
      }
    }
    await t.runAsync(() => _tafel(bilder, 'bleibt'));
  }, timeout: const Timeout(Duration(minutes: 5)));
}

/// Je Bild nur die Umgebung der Stelle, dreifach so groß.
Future<void> _tafel(List<(String, ui.Image, Offset)> bilder, String datei, {Size feld = const Size(400, 300), int spalten = 5}) async {
  final rec = ui.PictureRecorder(), c = Canvas(rec);
  for (final (i, (name, b, mitte)) in bilder.indexed) {
    final o = Offset((i % spalten) * feld.width, (i ~/ spalten) * feld.height);
    c.drawImageRect(b, Rect.fromCenter(center: mitte * 3, width: feld.width, height: feld.height), o & feld, Paint());
    (TextPainter(text: TextSpan(text: name, style: const TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'Inter')), textDirection: TextDirection.ltr)..layout()).paint(c, o + const Offset(8, 6));
  }
  final alles = await rec.endRecording().toImage(feld.width.toInt() * spalten, feld.height.toInt() * (bilder.length / spalten).ceil());
  File('build/bild/$datei.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync((await alles.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
}

void _taten(String nur) {
  testWidgets('Was sie tun', (t) async {
    await t.runAsync(ladeSchriften);
    const groesse = Size(420, 300);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    final bilder = <(String, ui.Image, Offset)>[];
    for (final MapEntry(key: kapitel, value: leute) in taten.entries) {
      if (nur.isNotEmpty && !nur.split(',').any(kapitel.startsWith)) continue;
      final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})))!;
      for (final schluessel in leute.keys) {
        // `person@ereignis:e_x`: dieselbe Begrüßung nach diesem Ereignis.
        final [id, ...nach] = schluessel.split('@');
        final gespraech = nach.isEmpty ? g.kapitel.gespraeche.firstWhere((x) => x.id == id) : g.kapitel.gespraeche.lastWhere((x) => x.person == id && x.wenn.contains(nach.single));
        // Alles, was die Begrüßung verlangt, und die Ereignisse, die ihre Leute erst hinstellen.
        final ereignisse = {for (final e in g.kapitel.ereignisse) if (!gespraech.wenn.contains('!ereignis:${e.id}')) if (gespraech.wenn.contains('ereignis:${e.id}') || !g.kapitel.personen.containsKey(gespraech.person) && e.personen.containsKey(gespraech.person)) 'ereignis:${e.id}'};
        final stand = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann', ...gespraech.wenn.where((w) => !w.startsWith('!')), ...ereignisse}, mitgebracht: g.mitgebracht);
        final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
        final p = gespraech.person;
        NpcView? wer() => karte.figurenAnsicht().npcs.where((n) => n.id == 'kapitel:$p' || n.id == (g.daten.npcKennung[p] ?? p)).firstOrNull;
        if (stand.gespraechMit(p)?.id != gespraech.id || wer() == null) {
          debugPrint('$kapitel $id: ${stand.gespraechMit(p)?.id}, Platz ${wer() == null ? 'fehlt' : 'da'}, wenn ${gespraech.wenn}');
        } else {
          final n = wer()!;
          karte.versetze(Platz.kachel(n.x, n.y));
          final rahmen = GlobalKey();
          final game = MordakteGame(session: karte);
          await t.pumpWidget(RepaintBoundary(key: rahmen, child: Directionality(textDirection: TextDirection.ltr, child: GameWidget(key: ValueKey('$kapitel$schluessel'), game: game))));
          for (var i = 0; i < 45; i++) {
            await t.pump(const Duration(milliseconds: 40));
          }
          final mitte = game.worldToScreen(n.x, n.y, 0.6);
          await t.runAsync(() async => bilder.add(('$kapitel $schluessel', await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3), mitte)));
          await t.pumpWidget(const SizedBox());
        }
        await karte.dispose();
        stand.dispose();
      }
    }
    await t.runAsync(() => _tafel(bilder, 'taten', feld: const Size(260, 270), spalten: 8));
  }, timeout: const Timeout(Duration(minutes: 9)));
}
