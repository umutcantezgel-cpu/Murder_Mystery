import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../ui/pfade.dart';
import 'rasierspiegel.dart' show maleFalschenBart, maleMelone;
import 'stift.dart';

part 'fundstuecke_papier.dart';
part 'fundstuecke_kleinkram.dart';
part 'fundstuecke_haus.dart';
part 'fundstuecke_draussen.dart';
part 'fundstuecke_sohlen.dart';
part 'fundstuecke_spuren.dart';
part 'fundstuecke_akten.dart';
part 'fundstuecke_schauplatz.dart';
part 'fundstuecke_geraeusche.dart';
part 'fundstuecke_winkel.dart';
part 'fundstuecke_gezeigt.dart';
part 'fundstuecke_notizbuch.dart';
part 'fundstuecke_schokolade.dart';
part 'fundstuecke_maskenball.dart';
part 'fundstuecke_taschen.dart';
part 'fundstuecke_fruehstueck.dart';
part 'fundstuecke_basteln.dart';
part 'fundstuecke_verdacht.dart';
part 'fundstuecke_erzaehlt.dart';

/// Ein gezeichneter Gegenstand von oben: wie groß er ungefähr ist (Breite und
/// Höhe in Einheiten der Szene) und wie er gemalt wird.
class Fundstueck {
  const Fundstueck(this.breite, this.hoehe, this.male, {this.deckt = false, this.spur = false, this.eben = false});

  final double breite, hoehe;
  final void Function(Stift s) male;

  /// Groß und flach genug, um etwas darunter zu verstecken.
  final bool deckt;

  /// Liegt im Untergrund statt darauf (Abdruck, Fleck, Kratzer).
  final bool spur;

  /// Eine Spur mit eigener Farbe (Fleck, Pulver, Eis): Auch im Streiflicht bleibt sie, wie sie ist,
  /// und wird keine Vertiefung.
  final bool eben;
}

/// Alle Gegenstände der Nahaufnahme nach ihrem Wort im Feld `was`.
final Map<String, Fundstueck> fundstuecke = {..._papier, ..._kleinkram, ..._haus, ..._draussen, ..._spuren, ..._akten, ..._schauplatz, ..._geraeusche, ..._winkel, ..._gezeigt, ..._sohlen, ..._notizbuch, ..._schokolade, ..._taschen, ..._fruehstueck, ..._basteln, ..._verdacht, ..._maskenball, ..._erzaehlt};

/// Malt [was] um den Nullpunkt. Unbekanntes wird ein Knopf, damit immer etwas zu sehen ist.
void maleFundstueck(Canvas c, String was, int samen, {Color? farbe}) => (fundstuecke[was] ?? _kleinkram['knopf']!).male(Stift(c, samen, farbe: farbe));

const _tinte = Color(0xFF2A3350), _druck = Color(0xFF2B2622);
const _messing = Color(0xFFC79A3F), _stahl = Color(0xFF9AA0A8), _silber = Color(0xFFC4C8CC), _gold = Color(0xFFD9A93C), _kupfer = Color(0xFFB06A3C);
const _holz = Color(0xFF7A4E2C), _dunkelholz = Color(0xFF4A2D1B), _leder = Color(0xFF6B3A24), _papierton = Color(0xFFEDE3CC), _weiss = Color(0xFFF3EFE6);
const _rot = Color(0xFFA3242F), _gruen = Color(0xFF4F6B3A), _blau = Color(0xFF34507E);
