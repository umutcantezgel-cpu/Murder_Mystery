import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show TatEreignis, Uhrzeit;

import 'klang.dart';

/// Ein Geräusch: Name, Lautheit und wie oft es kurz hintereinander kommt.
typedef TatGeraeusch = ({String name, double laut, int mal});

/// Geräusche zu den Ereignissen der Tatmatrix, nach ihrer Kennung. Ereignisse
/// ohne Eintrag bleiben stumm.
const Map<String, TatGeraeusch> tatGeraeusche = {
  'ev_vorratslicht_aus': (name: 'licht', laut: 0.5, mal: 1),
  'ev_knall': (name: 'knall', laut: 1, mal: 1),
  'ev_vorratstuer_auf': (name: 'tuer', laut: 0.7, mal: 1),
  'ev_can_losgerissen': (name: 'schritt_stein', laut: 0.6, mal: 6),
  'ev_scheppern': (name: 'scheppern', laut: 1, mal: 1),
  'ev_handylicht': (name: 'knopf', laut: 0.6, mal: 3),
  'ev_licht_an': (name: 'licht', laut: 1, mal: 1),
};

/// Vertont den Zeitraffer der Tat im Finale: Eine eilige Uhr tickt immer lauter,
/// bis es knallt. Im Dunkeln schweigt sie, die Musik weicht zurück, und man hört nur,
/// was geschieht. Um Mitternacht geht das Licht wieder an, und die Turmuhr
/// schlägt.
class TatTon {
  TatTon(this.zeit, this.ereignisse, {@visibleForTesting this.klinge = _spiele, @visibleForTesting this.dunkel = _verdunkeln}) {
    zeit.addListener(_folge);
  }

  final ValueListenable<Uhrzeit?> zeit;
  final List<TatEreignis> ereignisse;
  final void Function(String name, {double laut, Duration nach, bool spuerbar}) klinge;
  final void Function(bool ja) dunkel;

  static void _spiele(String name, {double laut = 1, Duration nach = Duration.zero, bool spuerbar = true}) =>
      Klang.instanz.spiele(name, laut: laut, nach: nach, spuerbar: spuerbar);

  static void _verdunkeln(bool ja) => Klang.instanz.musikWeichen(ja ? 0.15 : 1, Duration(milliseconds: ja ? 120 : 2500));

  /// Sekunden des Abends zwischen zwei Schlägen der eiligen Uhr.
  static const takt = 9;

  Uhrzeit? _vorher, _beginn;
  bool _geknallt = false, _finster = false;

  void _folge() {
    final jetzt = zeit.value, vorher = _vorher;
    _vorher = jetzt;
    if (jetzt == null) return;
    // Der erste Blick oder „Noch einmal“: von vorn.
    if (vorher == null || jetzt < vorher) {
      _beginn = jetzt;
      _geknallt = false;
      _hell();
      return;
    }
    for (final e in ereignisse) {
      if (e.t > vorher && e.t <= jetzt) _geschieht(e.id);
    }
    final knall = ereignisse.where((e) => e.id == 'ev_knall').firstOrNull;
    if (!_geknallt && knall != null && jetzt.sekunden ~/ takt != vorher.sekunden ~/ takt) {
      final naehe = jetzt.minus(_beginn!) / knall.t.minus(_beginn!);
      klinge('ticken', laut: 0.4 + 0.6 * naehe * naehe, spuerbar: false);
    }
  }

  void _geschieht(String id) {
    if (id == 'ev_knall') {
      _geknallt = _finster = true;
      dunkel(true);
    }
    final g = tatGeraeusche[id];
    for (var i = 0; i < (g?.mal ?? 0); i++) {
      klinge(g!.name, laut: g.laut, nach: Duration(milliseconds: 90 * i), spuerbar: i == 0);
    }
    if (id == 'ev_licht_an') {
      klinge('turmglocke', laut: 0.6, nach: const Duration(milliseconds: 500), spuerbar: false);
      _hell();
    }
  }

  void _hell() {
    if (_finster) dunkel(false);
    _finster = false;
  }

  void dispose() {
    zeit.removeListener(_folge);
    _hell();
  }
}
