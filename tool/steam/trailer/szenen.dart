import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/filmplakat.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show RaetselArt;
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/party/skript.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../bild/store_werkbank.dart';
import 'einblendung.dart';

/// Was in jedem Bild geschieht; bekommt die Sekunde der Szene.
typedef Ablauf = Future<void> Function(double s);

class Szene {
  const Szene(this.name, {required this.akte, required this.dauer, this.faktor = 1, this.tun, this.zeilen = const [], this.fahrt = const []});

  final String name;

  /// Farben der Zeilen.
  final String akte;
  final double dauer;

  /// Pixel je Punkt: 1 für ganze Seiten, die sich selbst vergrößern, 1,5 für einzelne Fenster.
  final double faktor;

  /// Baut die Szene auf, ohne aufzunehmen. Ohne [tun] ist es das Schlussbild.
  final Future<Ablauf> Function(Werkbank w)? tun;

  /// Texte über dem Bild; beim Schlussbild der Satz unter dem Namen.
  final List<Zeile> zeilen;

  /// Kamerafahrt; leer zeigt das ganze Bild.
  final List<Blick> fahrt;
}

const links = LogicalKeyboardKey.arrowLeft, rechts = LogicalKeyboardKey.arrowRight, rauf = LogicalKeyboardKey.arrowUp, runter = LogicalKeyboardKey.arrowDown;

/// Ruft jede Sache einmal auf, sobald ihre Sekunde erreicht ist.
Ablauf dann(List<(double, Future<void> Function())> sachen) {
  final offen = [...sachen];
  return (s) async {
    while (offen.isNotEmpty && offen.first.$1 <= s) {
      await offen.removeAt(0).$2();
    }
  };
}

/// Läuft auf der Karte: In jeder Strecke hält man die Tasten, bis die nächste beginnt.
Ablauf laufe(WidgetTester t, List<(double, List<LogicalKeyboardKey>)> strecken) {
  var gehalten = <LogicalKeyboardKey>[];
  return dann([
    for (final (ab, tasten) in strecken)
      (
        ab,
        () async {
          for (final k in gehalten.where((k) => !tasten.contains(k))) {
            await t.sendKeyUpEvent(k);
          }
          for (final k in tasten.where((k) => !gehalten.contains(k))) {
            await t.sendKeyDownEvent(k);
          }
          gehalten = tasten;
        },
      ),
  ]);
}

Ablauf _zugleich(List<Ablauf> alle) => (s) async {
  for (final a in alle) {
    await a(s);
  }
};

/// Gibt der Karte die Tasten, wie ein Klick in die Szene.
Future<void> karteFassen(WidgetTester t) async {
  for (final k in FocusManager.instance.rootScope.descendants) {
    if (k.debugLabel == 'MordakteScene') k.requestFocus();
  }
  await t.pump();
}

/// Die Karte eines Kapitels nach dem Vorspann; der Detektiv steht an [stelle] oder am Anfang.
Future<Ablauf> karte(Werkbank w, String kapitel, List<(double, List<LogicalKeyboardKey>)> strecken, {double zoom = 1.3, (double, double)? stelle}) async {
  MordakteGame.debugInitialZoom = zoom;
  await w.seite(Routes.ermittlungVon(kapitel), vorher: (meta) async {
    if (stelle case (final x, final y)) meta.merkeErmittlung(kapitel, {'merkmale': ['m_vorspann'], 'fehler': 0, 'sekunden': 60, 'stelle': [x, y]});
  });
  await w.weiter();
  await karteFassen(w.t);
  // Bis die Kamera beim Detektiv angekommen ist.
  await w.laufe(const Duration(seconds: 3));
  return laufe(w.t, strecken);
}

/// Satz anhören, die Karte mit den Stiefeln darauf ziehen, und die Lüge kippt.
Future<Ablauf> _ueberfuehren(Werkbank w) async {
  await w.verhoerSpiel('ravensmoor_01', const ['f_rennzeitung', 'f_herzbube', 'f_stiefel', 'f_uhr_nach', 'f_tagesplan', 'f_rose']);
  final t = w.t;
  final karte = t.getCenter(find.byKey(const ValueKey('karte-f_stiefel')));
  final satz = t.getCenter(w.gelogen);
  TestGesture? hand;
  final tippen = dann([(0.7, () => t.tap(w.gelogen, warnIfMissed: false))]);
  return (s) async {
    await tippen(s);
    if (s >= 1.9 && s < 3.2) {
      hand ??= await t.startGesture(karte, kind: PointerDeviceKind.mouse);
      final weg = Curves.easeInOutCubic.transform(((s - 1.95) / 1.05).clamp(0.0, 1.0));
      await hand!.moveTo(Offset.lerp(karte, satz + const Offset(30, 46), weg)! + Offset(0, -40 * math.sin(weg * math.pi)));
    } else if (s >= 3.2 && hand != null) {
      await hand!.up();
      hand = null;
    }
  };
}

/// Der Pinsel wischt den Sand in Schlangenlinien weg.
Future<Ablauf> _pinseln(Werkbank w) async {
  await w.raetsel('siegel_01', RaetselArt.handgriff);
  final t = w.t;
  final feld = t.getRect(find.byKey(const Key('nahaufnahme-flaeche')));
  await t.tap(find.text(w.sprache == 'en' ? 'Brush' : 'Pinsel'), warnIfMissed: false);
  await w.warte(2);
  Offset punkt(double s) => feld.center + Offset(math.sin(s * 5.2) * feld.width * 0.2, (s / 4.9 - 0.5) * feld.height * 0.62);
  TestGesture? hand;
  return (s) async {
    if (s < 0.4) return;
    hand ??= await t.startGesture(punkt(0), kind: PointerDeviceKind.mouse);
    if (s <= 5.4) await hand!.moveTo(punkt(s - 0.4));
  };
}

/// Alle Szenen in der Reihenfolge des Trailers, zusammen 59 Sekunden wie Musik und Sprecher. Ab dem Verhör
/// sind es volle Sekunden, denn die Musik hat 60 Schläge je Minute. Nie die Auflösung zeigen (Täter!).
final szenen = {
  for (final s in [
    Szene('01_gewitter', akte: 'ravensmoor', dauer: 2.8,
        zeilen: const [Zeile('Ein|Gewitter.', 'A|thunderstorm.', von: 0.5)], tun: (w) => karte(w, 'ravensmoor_02', [(0, [rechts, runter])], stelle: (6.5, 17.5), zoom: 1.15)),
    Szene('02_herrenhaus', akte: 'ravensmoor', dauer: 2.7,
        zeilen: const [Zeile('Ein|Herrenhaus.', 'A|manor house.', von: 0.15)], tun: (w) => karte(w, 'ravensmoor_01', [(0, [rauf, rechts])], stelle: (14.5, 15.5))),
    Szene('03_toter', akte: 'ravensmoor', dauer: 2.5,
        zeilen: const [Zeile('Ein|Toter.', 'A|dead man.', von: 0.1)],
        fahrt: const [Blick(0, 1060, 620, 1.18), Blick(2.9, 1130, 690, 1.4)],
        tun: (w) => karte(w, 'ravensmoor_02', [(0.3, [rechts]), (0.42, [])], stelle: (10.9, 6.9), zoom: 1.6)),
    Szene('04_verhoer', akte: 'ravensmoor', dauer: 6, faktor: 1.5,
        zeilen: const [Zeile('Finde|die Lüge.', 'Find|the lie.', von: 0.4, bis: 3.35, rechts: true)],
        tun: _ueberfuehren),
    Szene('05_spuren', akte: 'siegel', dauer: 5, faktor: 1.5,
        zeilen: const [Zeile('Such|mit eigenen Händen.', 'Search|with your own hands.', von: 0.4)], tun: _pinseln),
    Szene('06_fallwand', akte: 'nachtexpress', dauer: 5, faktor: 1.5,
        zeilen: const [Zeile('Zieh die Fäden|zusammen.', 'Pull the threads|together.', von: 0.9)],
        tun: (w) async {
          await w.wand('nachtexpress_02', 'f_bett', 'f_holz', mitte: 'f_bett', blick: 1.05, ohne: const {'ne_leuchter', 'f_laterne', 'f_gong', 'f_gewicht', 'f_passt_nicht', 'f_mappe', 'f_strom'});
          return dann([(1.4, () => w.faden!.up())]);
        }),
    Szene('07_nachtexpress', akte: 'nachtexpress', dauer: 4,
        zeilen: const [Zeile('Ein Nachtzug|im Schnee.', 'A night train|in the snow.', von: 0.3)], 
        fahrt: const [Blick(0, 960, 540, 1), Blick(4.4, 960, 500, 1.1)],
        tun: (w) => karte(w, 'nachtexpress_01', [(0.1, [links, rauf])], stelle: (7.5, 9.5))),
    Szene('08_blue_palm', akte: 'blue_palm', dauer: 4,
        zeilen: const [Zeile('Ein Motel|im Neonlicht.', 'A motel|in neon light.', von: 0.3)],
        tun: (w) async {
          MordakteGame.debugInitialZoom = 1.2;
          await w.seite(Routes.einsatzVon('blue_palm_1'));
          for (var i = 0; i < 3; i++) {
            await w.t.sendKeyEvent(LogicalKeyboardKey.enter);
            await w.warte(6);
          }
          await karteFassen(w.t);
          await w.laufe(const Duration(seconds: 3));
          return laufe(w.t, [(0.1, [links, runter]), (1.1, [rechts, runter])]);
        }),
    Szene('09_sendeschluss', akte: 'sendeschluss', dauer: 4,
        zeilen: const [Zeile('Ein Fernsehstudio|nach Sendeschluss.', 'A television studio|after sign-off.', von: 0.3)], tun: (w) => karte(w, 'sendeschluss_01', [(0.1, [rechts, runter])])),
    Szene('10_gemeinsam', akte: 'haelfte', dauer: 4,
        zeilen: const [Zeile('Allein, reihum|oder online.', 'Alone, in turns|or online.', von: 0.4)],
        tun: (w) async {
          MordakteGame.debugInitialZoom = 1.3;
          final r = await zuDritt(w, 'geschichte_03');
          await karteFassen(w.t);
          return _zugleich([
            laufe(w.t, [(0.4, [links]), (1.4, [links, runter]), (2.6, [])]),
            (s) async {
              r.mira.bewegt(r.x - 1.8 + s * 0.3, r.y + 1.2 - s * 0.5, 3, r.raum);
              r.ole.bewegt(r.x + 1.6 - s * 0.3, r.y + 0.4 + s * 0.5, 2, r.raum);
            },
          ]);
        }),
    Szene('11_anklage', akte: 'nachtexpress', dauer: 6,
        zeilen: const [Zeile('Und|wer war es?', 'So|who did it?', von: 1.5)],
        fahrt: const [Blick(0, 960, 540, 1), Blick(1.4, 960, 540, 1.04), Blick(6.4, 960, 480, 1.22)],
        tun: (w) async {
          await w.abend(const PartyDev(fall: 'nachtexpress', rollen: 6, bis: PartyPhase.anklage, salz: 't1'));
          return (s) async {};
        }),
    // Jede halbe Sekunde ein anderer Film, zuletzt die lange Geschichte.
    Szene('12_akten', akte: 'haelfte', dauer: 5,
        zeilen: const [Zeile('Acht|Akten.', 'Eight|cases.', von: 0.4, bis: 2.0), Zeile('Eine große|Geschichte.', 'One long|story.', von: 2.1)],
        tun: (w) async {
          DetekteiSeite.zuletzt = 'schlosskeller';
          await w.seite(Routes.start);
          Future<void> waehle(int i) async => w.t.widget<Plakatreihe>(find.byType(Plakatreihe)).onWahl(i);
          final titel = w.t.widget<Plakatreihe>(find.byType(Plakatreihe)).titel;
          int wo(String akte) => titel.indexWhere((f) => f.id == akte);
          return dann([
            for (final (i, akte) in ['siegel', 'abendfrieden', 'gewoelbe'].indexed) (0.4 + i * 0.5, () => waehle(wo(akte))),
            (1.95, () => waehle(0)),
          ]);
        }),
    const Szene('13_schluss', akte: 'ravensmoor', dauer: 8),
  ])
    s.name: s,
};
