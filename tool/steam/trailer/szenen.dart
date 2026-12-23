import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/router.dart';

import 'einblendung.dart';

typedef Handgriff = Future<void> Function(Regie r);

/// Bedient das Spiel wie eine Person am PC.
class Regie {
  Regie(this.t);

  final WidgetTester t;

  Future<void> taste(LogicalKeyboardKey k) async => t.sendKeyEvent(k);
  Future<void> halte(LogicalKeyboardKey k) async => t.sendKeyDownEvent(k);
  Future<void> loslassen(LogicalKeyboardKey k) async => t.sendKeyUpEvent(k);

  /// Gibt der Karte die Tasten, wie ein Klick in die Szene.
  Future<void> karteFassen() async {
    for (final k in FocusManager.instance.rootScope.descendants) {
      if (k.debugLabel == 'MordakteScene') k.requestFocus();
    }
    await t.pump();
  }

  Future<void> tippe(String text) async {
    final f = find.textContaining(text);
    if (f.evaluate().isEmpty) {
      debugPrint('REGIE „$text“ nicht gefunden');
      return;
    }
    await t.tap(f.first, warnIfMissed: false);
  }

  /// Rollt den Inhalt sanft, je Bild ein Stück.
  Future<void> rolle(double weg, double sekunden) async {
    final s = t.stateList<ScrollableState>(find.byType(Scrollable)).where((s) => s.position.maxScrollExtent > 40 && s.position.axis == Axis.vertical).toList();
    if (s.isEmpty) return;
    s.last.position.animateTo((s.last.position.pixels + weg).clamp(0, s.last.position.maxScrollExtent),
        duration: Duration(milliseconds: (sekunden * 1000).round()), curve: Curves.easeInOut);
  }
}

class Szene {
  const Szene(this.name, {this.abend, this.ort, required this.dauer, this.vorlauf = 6, this.vorher = const [], this.ablauf = const [], this.zeilen = const [], this.fahrt = const [], this.schluss = false});

  final String name;

  /// Parameter wie bei `?party=…`.
  final Map<String, String>? abend;

  /// Oder ein Ort im Spiel.
  final String? ort;

  final double dauer;
  final double vorlauf;
  final List<Handgriff> vorher;

  /// Handgriffe während der Aufnahme: (Sekunde, was).
  final List<(double, Handgriff)> ablauf;

  /// Texte über dem Bild.
  final List<Zeile> zeilen;

  /// Kamerafahrt; leer zeigt das ganze Bild.
  final List<Blick> fahrt;

  /// Kein Spiel, sondern das Schlussbild mit Schriftzug.
  final bool schluss;
}

Handgriff taste(LogicalKeyboardKey k) => (r) => r.taste(k);
Handgriff halte(LogicalKeyboardKey k) => (r) => r.halte(k);
Handgriff los(LogicalKeyboardKey k) => (r) => r.loslassen(k);
/// Vor der Aufnahme: einen Schritt lang nur zusehen.
Future<void> warte(Regie r) async {}

/// Klick auf eine Stelle des Bildes, in Pixeln der Aufnahme.
Handgriff klick(double x, double y) => (r) => r.t.tapAt(Offset(x, y), kind: PointerDeviceKind.mouse);
Handgriff tippe(String s) => (r) => r.tippe(s);

const _eingabe = LogicalKeyboardKey.enter;

/// Immer derselbe Abend: Mit festem Salz zeigt jede Aufnahme dieselben Würfel.
Map<String, String> _abend(String akte, String bis, [Map<String, String> mehr = const {}]) => {'party': akte, 'n': '6', 'bis': bis, 'salz': 't1', ...mehr};

/// Bis die Karte frei liegt: Einstimmung, Probewurf und Auftrag wegdrücken.
final List<Handgriff> _zurKarte = [for (var i = 0; i < 6; i++) taste(_eingabe), (r) => r.karteFassen()];

/// Geht zu Tilly und stellt die erste Entscheidung.
final List<Handgriff> _tillyBefragen = [..._zurKarte, klick(1598, 750), warte, warte, warte, taste(_eingabe), taste(_eingabe)];

/// Alle Szenen in der Reihenfolge des Trailers; die Dauer sind volle Sekunden, denn die Musik hat
/// 60 Schläge je Minute. Nie die Auflösung zeigen (Täter!).
final szenen = {
  for (final s in [
    Szene('01_ravensmoor', abend: _abend('ravensmoor', 'entscheidungen'), vorlauf: 20, vorher: _zurKarte, dauer: 8,
        zeilen: const [Zeile('Ein Gewitter.', 'A thunderstorm.', von: 0.5, bis: 2.8), Zeile('Ein Herrenhaus.', 'A manor house.', von: 2.9, bis: 5.3), Zeile('Ein Toter.', 'A dead man.', von: 5.4)],
        ablauf: [(0.4, klick(1720, 640)), (4.6, klick(1500, 790))]),
    Szene('02_gespraech', abend: _abend('ravensmoor', 'entscheidungen', {'pfad': 'butler', 'gespraech': 'zofe,1', 'at': '14,12.5'}), vorlauf: 24, dauer: 6,
        zeilen: const [Zeile('Befrage Verdächtige.', 'Question the suspects.', von: 0.4, rechts: true)],
        fahrt: const [Blick(0, 640, 560, 1.05), Blick(6.4, 600, 560, 1.22)],
        ablauf: [(2, klick(250, 850))]),
    Szene('03_wuerfel', abend: _abend('ravensmoor', 'entscheidungen'), vorlauf: 20, vorher: [taste(_eingabe)], dauer: 5,
        zeilen: const [Zeile('Würfle um jede Spur.', 'Roll for every clue.', von: 0.4)],
        fahrt: const [Blick(0, 960, 560, 1.3), Blick(5.4, 960, 560, 1.7)],
        ablauf: [(0.5, taste(_eingabe)), (0.8, taste(_eingabe))]),
    Szene('04_beweis', abend: _abend('ravensmoor', 'entscheidungen', {'pfad': 'butler'}), vorlauf: 20, vorher: [..._tillyBefragen, warte, warte], dauer: 5,
        zeilen: const [Zeile('Sammle Beweise.', 'Gather the evidence.', von: 0.9)],
        fahrt: const [Blick(0, 960, 560, 1.15), Blick(5.4, 960, 620, 1.6)]),
    Szene('05_nachtexpress', abend: _abend('nachtexpress', 'entscheidungen'), vorlauf: 20, vorher: _zurKarte, dauer: 4,
        zeilen: const [Zeile('Ein Nachtzug im Schnee.', 'A night train in the snow.', von: 0.3)], ablauf: [(0.1, klick(390, 640))]),
    Szene('06_blue_palm', abend: _abend('blue_palm', 'entscheidungen'), vorlauf: 22, vorher: _zurKarte, dauer: 4,
        zeilen: const [Zeile('Ein Motel im Neonlicht.', 'A motel in neon light.', von: 0.3)], ablauf: [(0.1, klick(1180, 800))]),
    Szene('07_sendeschluss', abend: _abend('sendeschluss', 'entscheidungen'), vorlauf: 20, vorher: _zurKarte, dauer: 4,
        zeilen: const [Zeile('Ein Fernsehstudio nach Sendeschluss.', 'A television studio after sign-off.', von: 0.3)], ablauf: [(0.1, klick(1256, 777))]),
    Szene('08_rollen', abend: _abend('blue_palm', 'rollen'), vorlauf: 9, dauer: 4,
        zeilen: const [Zeile('Allein, reihum oder online.', 'Alone, in turns or online.', von: 0.4)],
        fahrt: const [Blick(0, 960, 300, 1), Blick(4.4, 1000, 380, 1.14)]),
    Szene('09_anklage', abend: _abend('nachtexpress', 'anklage'), vorlauf: 10, dauer: 6,
        zeilen: const [Zeile('Und wer war es?', 'So who did it?', von: 1.5)],
        fahrt: const [Blick(0, 960, 540, 1), Blick(2.6, 1226, 600, 1.45), Blick(6.4, 1226, 610, 1.52)],
        // Von den Verdächtigen hinunter zu den Zetteln der ersten Runde. Weiter unten stünden die Geheimnisse.
        ablauf: [(0.8, (r) => r.rolle(230, 1.8))]),
    Szene('10_detektei', ort: Routes.start, vorlauf: 4, dauer: 5,
        zeilen: const [Zeile('Jede Akte ein neuer Fall.', 'Every file, a new case.', von: 0.4, bis: 3.4)],
        fahrt: const [Blick(0, 1100, 200, 1.12), Blick(1, 1100, 200, 1.12), Blick(4, 1160, 900, 1.14), Blick(5.4, 1160, 900, 1.16)],
        ablauf: [(0.7, (r) => r.rolle(620, 3))]),
    Szene('11_schluss', dauer: 8, vorlauf: 1, schluss: true),
  ])
    s.name: s,
};
