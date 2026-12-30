// Filmwerkstatt: kurze Szenen aus dem Spiel für den Store-Film, Bild für Bild aufgenommen.
// `tool/store/film.mjs` ruft das hier auf und schneidet sie zusammen.
//   SPRACHE=en NUR=verhoer,karte flutter test tool/bild/store_film_test.dart
//   →  build/store-film/roh/<szene>-<sprache>.mp4 (886 × 1920, 30 Bilder je Sekunde), dazu verhoer-<sprache>.ogg
// Über dem Spiel bleibt oben Platz für den Titel. Braucht ffmpeg.
// Nie den Täter zeigen: keine Auflösung, kein Finale, kein letztes Kapitel.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data' show Endian;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/filmplakat.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/game/input/erste_schritte.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/gesucht/gesucht_seite.dart';
import 'package:mordakte/gesucht/vorrat.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/maulwurf/vorrat.dart';
import 'package:mordakte/party/skript.dart';
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/stammrunde/seite.dart';
import 'package:mordakte/stammrunde/vorrat.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/altstadt/hilfe.dart';
import '../../test/altstadt/seiten.dart';
import '../../test/stammrunde/stamm_hilfe.dart' show fuelleBuch;
import 'store_werkbank.dart';

const _groesse = Size(443, 960);
const _rate = 30;

/// Rand oben: Titel im Hochformat; im Querformat und auf der Webseite wird er abgeschnitten.
const _oben = 128.0;

/// Finger, die noch auf dem Bildschirm liegen; am Ende der Szene heben sie sich.
final _finger = <TestGesture>[];
Future<TestGesture> fingerAuf(WidgetTester t, Offset ort) async {
  _finger.add(await t.startGesture(ort));
  return _finger.last;
}

/// Legt die Aufnahme des gelogenen Satzes neben die Szene, falls das Kapitel in dieser Sprache Stimmen hat.
Future<void> _stimmeDazu(String sprache, String kapitel) async {
  final ziel = File('build/store-film/roh/verhoer-$sprache.ogg');
  if (ziel.existsSync()) ziel.deleteSync();
  final band = File('assets/klang/stimme/${sprache == 'de' ? '' : '$sprache/'}$kapitel/zeilen.band');
  if (!band.existsSync()) return;
  final roh = band.readAsBytesSync(), kopf = ByteData.sublistView(roh).getUint32(0, Endian.little);
  final verzeichnis = jsonDecode(utf8.decode(Uint8List.sublistView(roh, 4, 4 + kopf))) as Map<String, dynamic>;
  final v = (await (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})).kapitel.verhoere.first;
  final satz = v.runden.first.behauptungen.firstWhere((b) => b.bricht.isNotEmpty).text;
  if (verzeichnis['${Aufnahmen.pruefsumme('${v.person}: $satz')}'] case [final int ab, final int laenge, ...]) {
    ziel.writeAsBytesSync(Uint8List.sublistView(roh, 4 + kopf + ab, 4 + kopf + ab + laenge));
  }
}

void main() {
  final nur = Platform.environment['NUR']?.split(',');
  final sprache = Platform.environment['SPRACHE'] ?? 'de';
  setUpAll(() => werkbankEinrichten(sprache));

  /// Eine Szene von [sekunden]. [tun] baut sie auf und gibt zurück, was in jedem Bild geschieht (Sekunde im Film).
  void szene(String name, double sekunden, Future<Future<void> Function(double s)> Function(Werkbank w) tun) {
    if (nur != null && !nur.contains(name)) return;
    testWidgets(name, (t) async {
      final w = Werkbank(t, sprache, groesse: _groesse, faktor: 2, oben: _oben, unten: 22);
      final jeBild = await tun(w);
      Directory('build/store-film/roh').createSync(recursive: true);
      final ziel = 'build/store-film/roh/$name-$sprache.mp4';
      late final Process ffmpeg;
      await t.runAsync(() async {
        ffmpeg = await Process.start('ffmpeg', ['-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', '886x1920', '-r', '$_rate', '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '12', '-pix_fmt', 'yuv444p', ziel]);
        ffmpeg.stderr.transform(utf8.decoder).listen(debugPrint);
      });
      for (var i = 0; i < sekunden * _rate; i++) {
        await jeBild(i / _rate);
        await t.pump(const Duration(microseconds: 1000000 ~/ _rate));
        await t.runAsync(() async {
          final b = await w.foto();
          ffmpeg.stdin.add((await b.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List());
          b.dispose();
          await ffmpeg.stdin.flush();
        });
      }
      await t.runAsync(() async {
        await ffmpeg.stdin.close();
        expect(await ffmpeg.exitCode, 0);
      });
      for (final f in _finger) {
        await f.up();
      }
      _finger.clear();
      await w.fertig(name);
    }, timeout: const Timeout(Duration(minutes: 5)));
  }

  /// Läuft auf der Karte: in jeder Strecke hält man die Tasten, bis die nächste beginnt.
  Future<void> Function(double s) laufe(WidgetTester t, List<(double, List<LogicalKeyboardKey>)> strecken) {
    var gehalten = <LogicalKeyboardKey>[];
    final offen = [...strecken];
    return (s) async {
      while (offen.isNotEmpty && offen.first.$1 <= s) {
        final neu = offen.removeAt(0).$2;
        for (final k in gehalten.where((k) => !neu.contains(k))) {
          await t.sendKeyUpEvent(k);
        }
        for (final k in neu.where((k) => !gehalten.contains(k))) {
          await t.sendKeyDownEvent(k);
        }
        gehalten = neu;
      }
    };
  }

  /// Ruft jede Sache einmal auf, sobald ihre Sekunde erreicht ist.
  Future<void> Function(double s) dann(List<(double, Future<void> Function())> sachen) {
    final offen = [...sachen];
    return (s) async {
      while (offen.isNotEmpty && offen.first.$1 <= s) {
        await offen.removeAt(0).$2();
      }
    };
  }

  const links = LogicalKeyboardKey.arrowLeft, rechts = LogicalKeyboardKey.arrowRight, rauf = LogicalKeyboardKey.arrowUp, runter = LogicalKeyboardKey.arrowDown;

  szene('karte', 3.2, (w) async {
    await w.karte('siegel_01', zoom: 1.35);
    return laufe(w.t, [(0.2, [runter, rechts]), (1.5, [rechts]), (2.6, [rauf, rechts])]);
  });
  szene('burg', 2.4, (w) async {
    await w.karte('gewoelbe_01', zoom: 1.35);
    return laufe(w.t, [(0, [links]), (1.2, [links, runter])]);
  });
  szene('haus', 2.6, (w) async {
    await w.karte('ravensmoor_01', zoom: 1.35);
    return laufe(w.t, [(0, [rauf, rechts]), (1.6, [])]);
  });
  szene('verhoer', 4.2, (w) async {
    await w.verhoer('ravensmoor_01', hand: verhoerHand);
    await w.t.runAsync(() => _stimmeDazu(sprache, 'ravensmoor_01'));
    final tippe = dann([(0.5, () => w.t.tap(w.gelogen, warnIfMissed: false)), (3.95, w.lasseBeweisLos)]);
    return (s) async {
      if (s >= 2.3 && s < 3.95) await w.zieheBeweis('f_stiefel', Curves.easeInOutCubic.transform(((s - 2.3) / 1.35).clamp(0.0, 1.0)));
      await tippe(s);
    };
  });
  szene('widerlegt', 2.8, (w) async {
    final los = await w.widerlegt('schlosskeller_03');
    return dann([(0, () async => los.value = true)]);
  });
  szene('scheibe', 3.0, (w) async {
    await w.raetsel('ravensmoor_04', RaetselArt.scheibe);
    // Ein Finger dreht die innere Scheibe am Rand.
    const mitte = Offset(221, 662), r = 110.0;
    Offset punkt(double s) => mitte + Offset.fromDirection(-math.pi * 0.35 + Curves.easeInOut.transform((s / 2.6).clamp(0.0, 1.0)) * 2.0, r);
    TestGesture? finger;
    return (s) async {
      if (s < 0.3 || s > 3) return;
      finger ??= await fingerAuf(w.t, punkt(0));
      await finger!.moveTo(punkt(s - 0.3));
    };
  });
  szene('geschichte', 3.2, (w) async {
    await w.geschichte('gewoelbe', bis: 'gewoelbe_05');
    TestGesture? finger;
    return (s) async {
      if (s < 0.9) return;
      finger ??= await fingerAuf(w.t, const Offset(200, 700));
      await finger!.moveTo(Offset(200, 700 - 560 * Curves.easeInOut.transform(((s - 0.9) / 2).clamp(0.0, 1.0))));
    };
  });
  szene('gemeinsam', 3.2, (w) async {
    MordakteGame.debugInitialZoom = 1.35;
    final r = await zuDritt(w, 'geschichte_03');
    final gehen = laufe(w.t, [(0.5, [links]), (1.3, [links, runter]), (2.0, [])]);
    return (s) async {
      await gehen(s);
      r.mira.bewegt(r.x - 1.8 + s * 0.3, r.y + 1.2 - s * 0.5, 3, r.raum);
      r.ole.bewegt(r.x + 1.6 - s * 0.3, r.y + 0.4 + s * 0.5, 2, r.raum);
    };
  });
  szene('altstadt', 3.0, (w) async {
    MordakteGame.debugInitialZoom = 1.2;
    await w.seite(Routes.altstadt, vorher: (meta) async {
      meta.sichereAltstadt(bekannterStand(stadtInhalt(), faelle: 3, zeit: 2).toJson());
      for (final h in const [ErsteSchritte.laufen, ErsteSchritte.tun]) {
        meta.hinweisGelesen(h);
      }
    });
    await w.bis(find.byKey(const ValueKey('los')));
    await w.t.tap(find.byKey(const ValueKey('los')));
    await w.warte(10);
    final k = w.t.state<AltstadtSeiteState>(find.byType(AltstadtSeite)).karte!;
    final (x, y) = k.platz('brunnen')!;
    for (var i = 0; i < 150; i++) {
      k.szenenSchritt(0.1);
    }
    k.setzeDetektiv(x - 1.5, y + 2.5, facing: 1.2);
    await w.warte(6);
    return laufe(w.t, [(0.1, [rechts]), (1.3, [rechts, runter]), (2.3, [rechts])]);
  });
  // Handy an die Stirn: Das Wort steht da, die Bande hat es, das nächste kommt.
  szene('gesucht', 2.5, (w) async {
    final (vorrat, leute) = (await w.t.runAsync(() async => (await Gesuchtvorrat.laden(sprache), await Alibivorrat.laden(sprache))))!;
    await w.zeige(GesuchtSeite(zurueck: '/', vorrat: vorrat, leute: leute, heute: 6, saat: 1));
    Future<void> tippe(String key, int danach) async {
      final f = find.byKey(ValueKey(key));
      await w.t.ensureVisible(f);
      await w.laufe(const Duration(milliseconds: 100));
      await w.t.tap(f, warnIfMissed: false);
      await w.laufe(Duration(milliseconds: danach));
    }

    await tippe('gesucht-los', 400);
    await tippe('gesucht-bereit-los', 3900);
    Future<void> richtig() => w.t.tap(find.byKey(const ValueKey('gesucht-richtig')), warnIfMissed: false);
    return dann([(0.8, richtig), (1.75, richtig)]);
  });
  // Der Wanderpokal geht über den Tisch.
  szene('stammrunde', 2.7, (w) async {
    rundenuhr = () => DateTime(2027, 1, 9, 21);
    addTearDown(() => rundenuhr = DateTime.now);
    final (stamm, vorrat, alibi) = (await w.t.runAsync(() async => (await Stammrundenvorrat.laden(sprache), await Maulwurfvorrat.laden(sprache), await Alibivorrat.laden(sprache))))!;
    final tafel = Grossetafel(alibi, vorrat), buch = w.meta.stammrunde;
    buch.nenne(stamm.namen.first);
    fuelleBuch(w.meta, tafel, 34, leute: 4);
    w.meta.stammrunde.merkeGefeiert(w.meta.stammrunde.runden.length);
    await w.zeige(StammrundeSeite(zurueck: Routes.start, tafel: tafel, vorrat: stamm, saat: 5));
    final s = w.meta.stammrunde, da = s.heute(rundentag), neu = da.indexWhere((m) => m.id != s.lauf.halter);
    s.trageEin(tag: rundentag, stunde: 21, spiel: 'maulwurf', leute: [for (final m in da) (name: m.name, look: m.look)], sieger: [neu]);
    // Von vorn auf die Seite: Sie zeigt zuerst, was noch nicht gefeiert ist.
    await w.t.pumpWidget(const SizedBox());
    await w.zeige(StammrundeSeite(key: UniqueKey(), zurueck: Routes.start, tafel: tafel, vorrat: stamm, saat: 5), dauer: 0);
    return (s) async {};
  });
  szene('rollen', 2.4, (w) async {
    await w.abend(const PartyDev(fall: 'schlosskeller', rollen: 6, bis: PartyPhase.rollen, salz: 'store'));
    TestGesture? finger;
    return (s) async {
      finger ??= await fingerAuf(w.t, const Offset(200, 700));
      await finger!.moveTo(Offset(200, 700 - 260 * Curves.easeInOut.transform((s / 2.2).clamp(0.0, 1.0))));
    };
  });
  szene('anklage', 3.0, (w) async {
    await w.abend(const PartyDev(fall: 'nachtexpress', rollen: 6, bis: PartyPhase.anklage, salz: 'store'));
    return (s) async {};
  });
  szene('start', 3.7, (w) async {
    DetekteiSeite.zuletzt = 'nachtexpress';
    await w.seite(Routes.start);
    Future<void> waehle(String akte) async {
      final reihe = w.t.widget<Plakatreihe>(find.byType(Plakatreihe));
      reihe.onWahl(reihe.titel.indexWhere((f) => f.id == akte));
    }

    return dann([(0.9, () => waehle('blue_palm')), (1.9, () => waehle('sendeschluss')), (2.9, () => waehle('abendfrieden'))]);
  });
}
