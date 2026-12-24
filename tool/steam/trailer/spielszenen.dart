// ignore_for_file: invalid_use_of_protected_member
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/beschattung/strasse.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show RaetselArt;
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/ohrenzeuge/band_seite.dart';
import 'package:mordakte/ohrenzeuge/kisten.dart';
import 'package:mordakte/puppenhaus/knobel_seite.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/stil/stil.dart';

import '../../../test/beschattung/hilfe.dart';
import '../../bild/store_werkbank.dart';
import 'einblendung.dart';
import 'szenen.dart';

/// Ein Takt der Musik: vier Schläge bei 132 je Minute. Jeder Schnitt liegt auf einer Eins.
const _takt = 240 / 132;

/// Eine Aufgabe zum Anfassen, mit der Maus gespielt: [weg] nennt den Ort der Hand (1280 × 720) zur Sekunde.
Future<Ablauf> _aufgabe(Werkbank w, String kapitel, int nr, Offset? Function(double s) weg, {double vorher = 0}) async {
  await w.raetsel(kapitel, RaetselArt.handgriff, nr);
  TestGesture? hand;
  Future<void> bei(double s) async {
    final o = weg(s);
    if (o == null) {
      await hand?.up();
      hand = null;
    } else if (hand == null) {
      hand = await w.t.startGesture(o, kind: PointerDeviceKind.mouse);
    } else {
      await hand!.moveTo(o);
    }
  }

  // Was vor dem Schnitt geschehen ist.
  for (var s = -vorher; s < 0; s += 1 / 30) {
    await bei(s);
    await w.t.pump(const Duration(microseconds: 1000000 ~/ 30));
  }
  return bei;
}

Offset _kreis(Offset mitte, double r, double winkel) => mitte + Offset.fromDirection(winkel, r);

/// Alle Kapitel gelöst, und die Detektei eingerichtet wie nach einem langen Winter.
Future<Ablauf> _buero(Werkbank w) async {
  MordakteGame.debugInitialZoom = 1.15;
  await w.seite(Routes.buero, vorher: (meta) async {
    for (final k in (await Ermittlungen.verzeichnis()).kapitel) {
      meta.schliesseErmittlung(k, sterne: 3, minuten: 60);
    }
    meta.sichereBuero({
      'lager': ['teppich_1', 'sofa_buero', 'dein_stuhl', 'dein_schreibtisch', 'sessel_buero', 'gummibaum'],
      'steht': [
        ['laeufer', 5, 4, 2], ['laeufer', 6, 4, 2], ['laeufer', 5, 5, 2], ['laeufer', 6, 5, 2],
        ['klavier', 9, 1], ['christbaum', 10, 6], ['aquarium', 1, 5], ['kamin', 1, 3], ['sofa', 5, 4, 1], ['ohrensessel', 7, 5, 3],
        ['ruestung', 10, 3], ['stehlampe', 3, 6, 3], ['hundekorb', 8, 5], ['fernrohr', 10, 5], ['palme', 1, 6],
      ],
    });
  });
  await karteFassen(w.t);
  await w.laufe(const Duration(seconds: 3));
  return laufe(w.t, [(0.1, [links, rauf]), (2.2, [links]), (3.6, [links, runter])]);
}

/// Einer Person durch die Altstadt nach, am hellen Tag.
Future<Ablauf> _beschatten(Werkbank w, String auftrag, {required double ab}) async {
  final a = auftraege(w.sprache).firstWhere((a) => a.id == auftrag);
  MordakteGame.debugInitialZoom = 1.2;
  await w.zeige(AkteThema(
    akte: 'strasse',
    child: StrassenSpiel(auftrag: a, daten: (i) => stadtDaten(wetter: a.abschnitte[i].wetter ?? a.wetter, zeit: a.abschnitte[i].zeit ?? a.zeit), onFertig: (_) {}, onRaus: () {}),
  ));
  final spiel = w.t.state<StrassenSpielState>(find.byType(StrassenSpiel))..beginne();
  final k = spiel.karte, probe = Probespieler.auf(k);
  probe.spiele(hoechstens: ab);
  k.setzeDetektiv(probe.x, probe.y, facing: probe.blick);
  await karteFassen(w.t);
  await w.laufe(const Duration(milliseconds: 1500));
  var gehalten = <LogicalKeyboardKey>{};
  return (s) async {
    // Hinterher in die Richtung, in der sie geht, und stehen bleiben, wenn es zu nah wird.
    final z = k.gang.ziel, dx = z.x - k.detektivX, dy = z.y - k.detektivY, weit = math.sqrt(dx * dx + dy * dy);
    final quer = (dx - dy) / weit, tief = (dx + dy) / weit;
    final soll = weit < 4.2 ? <LogicalKeyboardKey>{} : {if (quer > 0.38) rechts, if (quer < -0.38) links, if (tief > 0.38) runter, if (tief < -0.38) rauf};
    for (final x in gehalten.difference(soll)) {
      await w.t.sendKeyUpEvent(x);
    }
    for (final x in soll.difference(gehalten)) {
      await w.t.sendKeyDownEvent(x);
    }
    gehalten = soll;
  };
}

/// Ein Tonband im Dunkeln: Zu hören sind Schritte, dann geht das Licht an.
Future<Ablauf> _ohrenzeuge(Werkbank w) async {
  final k = Kisten.lies(File('content/ohrenzeuge/laden.txt').readAsStringSync(), 0), licht = ValueNotifier(false);
  await w.zeige(AkteThema(
    akte: 'ohrenzeuge',
    child: ValueListenableBuilder(
      valueListenable: licht,
      builder: (_, an, _) => BandSeite(key: ValueKey(an), kiste: k, band: k.baender[1], titel: '${k.name.text} 2', onWeiter: () {}, onZu: () {}, licht: an),
    ),
  ));
  await w.t.tap(find.byKey(const ValueKey('ohr-los')), warnIfMissed: false);
  await w.laufe(const Duration(milliseconds: 1600));
  return dann([
    (_takt, () async => licht.value = true),
    (_takt + 0.1, () => w.t.tap(find.byKey(const ValueKey('ohr-los')), warnIfMissed: false)),
  ]);
}

/// Die erste Nacht im Puppenhaus: Eine Puppe nach der anderen kommt in ihr Zimmer.
Future<Ablauf> _puppenhaus(Werkbank w) async {
  Object? lies(String datei) => jsonDecode(File('content/puppenhaus/$datei.json').readAsStringSync());
  final welt = Puppenwelt.lies(lies('haeuser')! as Map<String, Object?>, lies('naechte')! as Map<String, Object?>, tage: lies('tage')! as List);
  final h = welt.haeuser.first, n = welt.nacht(h.naechte[4])!;
  await w.zeige(AkteThema(akte: 'puppenhaus', child: KnobelSeite(welt: welt, nacht: n, titel: '${h.name} 5', onZu: () {})));
  Future<void> tippe(String was) => w.t.tap(find.byKey(ValueKey(was)), warnIfMissed: false);
  return dann([
    for (var z = 0; z < 2; z++)
      for (var p = 0; p < n.puppen; p++) ...[
        (0.15 + (z * n.puppen + p) * 0.42, () => tippe('puppe-$p')),
        (0.36 + (z * n.puppen + p) * 0.42, () => tippe('zimmer-${n.wege[p][z]}')),
      ],
  ]);
}

/// Zweiter Film: Spielszenen, die der Trailer nicht zeigt. Nie die Auflösung zeigen (Täter!), auch keinen Fundort.
final spielszenen = {
  for (final s in [
    Szene('s01_hafen', akte: 'haelfte', dauer: 3 * _takt,
        zeilen: const [Zeile('Eine Stadt|voller Geschichten.', 'A town|full of stories.', von: 0.5)],
        tun: (w) => karte(w, 'geschichte_24', [(0, [rechts, runter])], stelle: (4.5, 18.5), zoom: 0.95)),
    Szene('s02_beschattung', akte: 'strasse', dauer: 3 * _takt,
        zeilen: const [Zeile('Bleib dran.|Fall nicht auf.', 'Stay close.|Stay unseen.', von: 0.4)], tun: (w) => _beschatten(w, 'rosen', ab: 29)),
    Szene('s03_tresor', akte: 'abendfrieden', dauer: _takt, faktor: 1.5,
        zeilen: const [Zeile('Fast 400|Aufgaben zum Anfassen.', 'Almost 400|hands-on puzzles.', von: 0.2)],
        tun: (w) => _aufgabe(w, 'abendfrieden_07', 1, (s) => _kreis(const Offset(640, 368), 165, -1.57 + s * 1.9))),
    Szene('s04_funk', akte: 'blue_palm', dauer: _takt, faktor: 1.5,
        zeilen: const [Zeile('Fast 400|Aufgaben zum Anfassen.', 'Almost 400|hands-on puzzles.', von: -9)],
        tun: (w) => _aufgabe(w, 'blue_palm_01', 1, (s) => _kreis(const Offset(540, 438), 80, 1.57 + s * 1.6))),
    Szene('s05_magnet', akte: 'haelfte', dauer: _takt, faktor: 1.5,
        zeilen: const [Zeile('Fast 400|Aufgaben zum Anfassen.', 'Almost 400|hands-on puzzles.', von: -9)],
        tun: (w) => _aufgabe(w, 'geschichte_20', 4, (s) => Offset(690 - 120 * s, 360 + 90 * s), vorher: 1.6)),
    Szene('s06_sterne', akte: 'haelfte', dauer: _takt, faktor: 1.5,
        zeilen: const [Zeile('Fast 400|Aufgaben zum Anfassen.', 'Almost 400|hands-on puzzles.', von: -9)],
        tun: (w) async {
          await w.raetsel('geschichte_20', RaetselArt.handgriff, 6);
          return dann([for (var i = 0; i < 6; i++) (0.1 + i * 0.27, () => w.t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false))]);
        }),
    Szene('s07_nacht', akte: 'schlosskeller', dauer: 2 * _takt,
        zeilen: const [Zeile('Nachts|auf Zehenspitzen.', 'At night|on tiptoe.', von: 0.3)],
        tun: (w) async {
          MordakteGame.debugInitialZoom = 1.2;
          await w.seite(Routes.einsatzVon('schlosskeller_1'));
          for (var i = 0; i < 3; i++) {
            await w.t.sendKeyEvent(LogicalKeyboardKey.enter);
            await w.warte(6);
          }
          await karteFassen(w.t);
          await w.laufe(const Duration(seconds: 3));
          return laufe(w.t, [(0, [links, rauf]), (1.6, [rechts, rauf])]);
        }),
    Szene('s08_ohrenzeuge', akte: 'ohrenzeuge', dauer: 2 * _takt, faktor: 1.2,
        zeilen: const [Zeile('Hör hin.|Wer geht da?', 'Listen.|Who goes there?', von: 0.3)], tun: _ohrenzeuge),
    Szene('s09_puppenhaus', akte: 'puppenhaus', dauer: 2 * _takt, faktor: 1.2,
        zeilen: const [Zeile('Eine Puppe|lügt.', 'One doll|is lying.', von: 0.3, rechts: true)], tun: _puppenhaus),
    Szene('s10_buero', akte: 'haelfte', dauer: 3 * _takt,
        zeilen: const [Zeile('Richte|dein Büro ein.', 'Make|the office yours.', von: 0.4)], tun: _buero),
    // Das zweite Buch, jeder Takt ein Monat.
    for (final (i, (nr, stelle, wege)) in const [
      (15, (15.5, 10.5), [rechts, runter]),
      (17, (17.5, 18.5), [rechts, runter]),
      (18, (18.5, 9.5), [rechts, rauf]),
      (19, (30.5, 16.5), [links, rauf]),
      (20, (15.5, 18.5), [rechts, runter]),
      (21, (6.5, 9.5), [links, runter]),
    ].indexed)
      Szene('s${11 + i}_monat', akte: 'haelfte', dauer: _takt,
          zeilen: [Zeile('Zwölf Monate,|zwölf Fälle.', 'Twelve months,|twelve cases.', von: i == 0 ? 0.2 : -9)],
          tun: (w) => karte(w, 'geschichte_$nr', [(0, wege)], stelle: stelle, zoom: 0.95)),
    const Szene('s17_schluss', akte: 'ravensmoor', dauer: 4 * _takt, zeilen: [Zeile('Eine Geschichte in 96 Kapiteln', 'One story in 96 chapters')]),
  ])
    s.name: s,
};
