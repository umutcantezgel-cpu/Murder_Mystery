import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Ton der Melodie: MIDI-Nummer und Länge in Schlägen.
typedef Klavierton = ({int midi, double lang});

enum KlavierPhase { bereit, vorspiel, nachspiel, geschafft }

/// Regeln am Klavier: Das Instrument spielt eine Melodie vor, Stück für Stück
/// länger, und man spielt sie nach. Eine Taste kann stumm sein: Darunter klemmt
/// etwas.
class KlavierSpiel extends ChangeNotifier {
  KlavierSpiel(this.szene) {
    melodie = [
      for (final t in (szene['melodie'] as List?) ?? const [])
        ?_ton(t),
    ];
    stumm = {
      for (final t in szene.worte('stumm'))
        ?midiAus(t),
    };
    final n = melodie.length;
    // Erst ein Anfang, dann mehr, dann alles.
    final wunsch = [
      for (final t in (szene['teile'] as List?) ?? const [])
        if (t is num && t > 0 && t < n) t.round(),
    ];
    teile = [
      ...(wunsch.isNotEmpty ? wunsch : [if (n > 4) (n / 3).ceil().clamp(2, 4), if (n > 6) (n * 2 / 3).ceil()]),
      if (n > 0) n,
    ];
    final alle = [for (final t in melodie) t.midi, ...stumm];
    var u = alle.isEmpty ? 60 : alle.reduce(math.min), o = alle.isEmpty ? 72 : alle.reduce(math.max);
    // Weiße Tasten am Rand, und wenigstens acht davon.
    while (_schwarz(u)) {
      u--;
    }
    while (_schwarz(o)) {
      o++;
    }
    var rechts = true;
    while (weisse(u, o) < 8) {
      if (rechts) {
        do {
          o++;
        } while (_schwarz(o));
      } else {
        do {
          u--;
        } while (_schwarz(u));
      }
      rechts = !rechts;
    }
    unten = u;
    oben = o;
  }

  final Map<String, Object?> szene;
  late final List<Klavierton> melodie;

  /// Tasten ohne Ton.
  late final Set<int> stumm;

  /// Wie viele Töne je Runde.
  late final List<int> teile;

  /// Tiefste und höchste Taste, beide weiß.
  late final int unten, oben;

  int runde = 0;

  /// So viele Töne der Runde sind nachgespielt.
  int gespielt = 0;
  int fehler = 0, tipps = 0, vorspiele = 0;
  KlavierPhase phase = KlavierPhase.bereit;
  bool fund = false;

  /// Leuchten die Tasten beim Vorspielen? `leicht` alle, `mittel` nur die erste
  /// jeder Runde, `schwer` keine.
  String get schwer => szene.text('schwer', 'leicht');
  bool leuchtet(int i) => schwer == 'leicht' || schwer == 'mittel' && (i == 0 || runde > 0 && i == teile[runde - 1]);

  /// Sekunden je Schlag.
  double get schlag => 60 / szene.zahl('tempo', 96).clamp(40, 200);
  int get laenge => teile.isEmpty ? 0 : teile[runde.clamp(0, teile.length - 1)];

  /// Der Ton, der jetzt dran ist.
  int? get dran => phase == KlavierPhase.nachspiel && gespielt < laenge ? melodie[gespielt].midi : null;

  static bool _schwarz(int m) => const {1, 3, 6, 8, 10}.contains(m % 12);
  bool schwarz(int m) => _schwarz(m);
  static int weisse(int von, int bis) => [for (var m = von; m <= bis; m++) if (!_schwarz(m)) m].length;

  /// `D5`, `F#4`, `Bb3`: MIDI-Nummer, C4 ist 60.
  static int? midiAus(String t) {
    final m = RegExp(r'^([A-Ga-g])([#b]?)(-?\d)$').firstMatch(t.trim());
    if (m == null) return null;
    return const {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}[m[1]!.toUpperCase()]! + (m[2] == '#' ? 1 : (m[2] == 'b' ? -1 : 0)) + 12 * (int.parse(m[3]!) + 1);
  }

  static Klavierton? _ton(Object? t) {
    if (t is String) {
      final [name, ...rest] = t.split(':');
      final m = midiAus(name);
      return m == null ? null : (midi: m, lang: rest.isEmpty ? 1 : double.tryParse(rest.first) ?? 1);
    }
    return null;
  }

  void vorspiel() {
    phase = KlavierPhase.vorspiel;
    gespielt = 0;
    vorspiele++;
    notifyListeners();
  }

  void nachspiel() {
    phase = KlavierPhase.nachspiel;
    gespielt = 0;
    notifyListeners();
  }

  /// Taste [m] gedrückt. `null` ohne Bedeutung, sonst ob der Ton stimmt.
  bool? druecke(int m) {
    if (stumm.contains(m) && !fund) {
      fund = true;
      notifyListeners();
      return null;
    }
    if (phase != KlavierPhase.nachspiel) return null;
    if (melodie[gespielt].midi != m) {
      fehler++;
      gespielt = 0;
      notifyListeners();
      return false;
    }
    gespielt++;
    if (gespielt == laenge) {
      if (runde == teile.length - 1) {
        phase = KlavierPhase.geschafft;
      } else {
        runde++;
        gespielt = 0;
        phase = KlavierPhase.bereit;
      }
    }
    notifyListeners();
    return true;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
        geschafft: phase == KlavierPhase.geschafft,
        guete: phase != KlavierPhase.geschafft ? 0 : (tipps == 0 && fehler < 3 ? 3 : (tipps + fehler < 8 ? 2 : 1)),
        gefunden: {
          if (phase == KlavierPhase.geschafft && szene.text('id').isNotEmpty) szene.text('id'),
          if (fund && szene['versteck'] is Map) (szene['versteck']! as Map).cast<String, Object?>().text('id', 'versteck'),
        },
      );
}
