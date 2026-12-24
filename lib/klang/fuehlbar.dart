import 'dart:async';

import 'package:flutter/foundation.dart';

import '../ui/haptics.dart';

/// Wie fest das Telefon in der Hand tippt.
enum Druck { leicht, mittel, schwer }

/// Geräusche und Einsätze, die man auch spürt: Millisekunden nach dem Beginn und
/// Stärke. Die Zeiten folgen den Schlägen in den Aufnahmen. Nur die großen
/// Augenblicke des Abends; Knöpfe, Blätter und Schritte bleiben ruhig.
const Map<String, List<(int, Druck)>> fuehlbar = {
  'stempel': [(0, Druck.mittel)],
  'siegel': [(0, Druck.schwer), (110, Druck.leicht)],
  'klopfen': [(0, Druck.mittel), (210, Druck.mittel), (530, Druck.mittel)],
  'felsklopf': [(0, Druck.schwer)],
  'felsdrueben': [(0, Druck.mittel)],
  'wuerfel': [(0, Druck.leicht), (170, Druck.leicht), (320, Druck.leicht), (420, Druck.mittel)],
  'karte': [(0, Druck.leicht)],
  'foto': [(0, Druck.mittel)],
  'erfolg': [(0, Druck.leicht), (120, Druck.mittel)],
  'pech': [(10, Druck.schwer), (870, Druck.mittel)],
  'knall': [(0, Druck.schwer), (90, Druck.schwer)],
  'scheppern': [(0, Druck.schwer), (260, Druck.leicht), (520, Druck.leicht)],
  'ticken': [(0, Druck.leicht)],
  'wecker': [(0, Druck.schwer), (300, Druck.schwer), (600, Druck.schwer)],
  'stich_auftakt': [(0, Druck.mittel)],
  'stich_runde': [(0, Druck.mittel)],
  'stich_anklage': [(0, Druck.schwer)],
  'stich_enthuellung': [(0, Druck.schwer)],
  'stich_treffer': [(300, Druck.schwer)],
  'stich_riss': [(160, Druck.leicht), (950, Druck.mittel)],
  'stich_haelfte': [(0, Druck.leicht), (1430, Druck.leicht), (2860, Druck.mittel)],
  'stich_kapitel': [(0, Druck.leicht)],
  'stich_wahl': [(0, Druck.leicht), (750, Druck.leicht)],
  'stich_daneben': [(0, Druck.leicht), (330, Druck.mittel)],
  'stich_abbruch': [(0, Druck.leicht), (430, Druck.leicht), (860, Druck.schwer)],
  'stich_bericht': [(2730, Druck.schwer)],
  'stich_zeit': [(0, Druck.leicht), (1670, Druck.leicht)],
  'stich_entdeckt': [(0, Druck.mittel), (200, Druck.schwer)],
  'stich_entkommen': [(0, Druck.leicht)],
  'stich_gefasst': [(0, Druck.mittel), (415, Druck.mittel), (830, Druck.schwer)],
  'stich_hinaus': [(0, Druck.leicht), (2140, Druck.mittel)],
  'aufhorchen': [(0, Druck.leicht), (120, Druck.leicht)],
  'stich_sterne1': [(300, Druck.mittel)],
  'stich_sterne2': [(300, Druck.leicht), (625, Druck.mittel)],
  'stich_sterne3': [(300, Druck.leicht), (625, Druck.leicht), (950, Druck.schwer)],
};

/// Lässt das Telefon zum Klang [name] tippen. Ob es das darf, regelt das Gerät
/// (Systemeinstellung für Haptik); Browser und Rechner bleiben still.
void fuehle(String name) {
  if (kIsWeb || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS)) return;
  for (final (ms, druck) in fuehlbar[name] ?? const <(int, Druck)>[]) {
    ms == 0 ? _tippe(druck) : Timer(Duration(milliseconds: ms), () => _tippe(druck));
  }
}

void _tippe(Druck d) => switch (d) {
      Druck.leicht => Haptics.light(),
      Druck.mittel => Haptics.medium(),
      Druck.schwer => Haptics.heavy(),
    };
