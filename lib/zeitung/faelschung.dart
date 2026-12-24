import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../handgriffe/bild/fundstuecke.dart';
import 'kreuzwort.dart' show Mischen;

/// Woran man ein Ding erkennt, wenn es verändert ist: an der Farbe, spiegelverkehrt oder auf dem Kopf.
enum _Merkmal { farbe, spiegel, kopf }

/// Wie sich ein Ding auf dem zweiten Bild unterscheidet.
enum Eingriff { weg, dazu, farbe, spiegel, kopf, klein, tausch }

/// Ein Ding auf dem Tisch.
class Bildding {
  const Bildding(this.was, this.mitte, this.mass, this.winkel, {this.farbe, this.gespiegelt = false, this.samen = 1});
  final String was;
  final Offset mitte;

  /// Vergrößerung gegenüber der Zeichnung.
  final double mass;
  final double winkel;
  final Color? farbe;
  final bool gespiegelt;
  final int samen;

  double get radius {
    final f = fundstuecke[was]!;
    return math.max(f.breite, f.hoehe) * mass / 2;
  }

  Bildding mit({String? was, double? mass, double? winkel, Color? farbe, bool? gespiegelt}) =>
      Bildding(was ?? this.was, mitte, mass ?? this.mass, winkel ?? this.winkel, farbe: farbe ?? this.farbe, gespiegelt: gespiegelt ?? this.gespiegelt, samen: samen);
}

/// Eine Stelle, an der sich die Bilder unterscheiden.
typedef Unterschied = ({Offset mitte, double radius, Eingriff art});

/// „Original und Fälschung“: zweimal derselbe Tisch, an ein paar Stellen nicht ganz. Aus einer Saat entsteht
/// überall dasselbe Paar.
class Faelschung {
  const Faelschung(this.motiv, this.grund, this.grundfarbe, this.samen, this.original, this.faelschung, this.unterschiede);

  /// Das Motiv entscheidet, was auf dem Tisch liegt und was unter dem Bild steht.
  final String motiv, grund;
  final Color? grundfarbe;
  final int samen;
  final List<Bildding> original, faelschung;
  final List<Unterschied> unterschiede;

  /// Die Fläche in Einheiten der Zeichnung.
  static const flaeche = Size(104, 78);

  /// Der Unterschied unter dem Finger, sofern noch nicht gefunden.
  int? treffer(Offset ort, Set<int> gefunden) {
    int? naechster;
    var weite = double.infinity;
    for (final (i, u) in unterschiede.indexed) {
      final d = (u.mitte - ort).distance;
      if (d <= math.max(u.radius * 1.15, 8.5) && d < weite) (naechster, weite) = (i, d);
    }
    return gefunden.contains(naechster) ? null : naechster;
  }

  static Faelschung baue(int saat, {int anzahl = 7}) {
    final r = Rng(saat), motiv = _motive.keys.elementAt(r.nextInt(_motive.length)), m = _motive[motiv]!;
    final (grund, farben, unten, oben) = m;
    // Vier Reihen zu sechs Plätzen, leicht verrutscht, zwei bleiben frei.
    const spalten = 6, reihen = 4;
    final zellen = r.gemischt([for (var i = 0; i < spalten * reihen; i++) i]).take(22).toList()..sort();
    final namen = r.gemischt(oben);
    final farbtopf = r.gemischt(_farben);
    double zwischen(double a, double b) => a + (b - a) * r.nextDouble();
    final dinge = <Bildding>[];
    for (final (i, z) in zellen.indexed) {
      final was = namen[i % namen.length], f = fundstuecke[was]!, lang = math.max(f.breite, f.hoehe), schmal = lang / math.min(f.breite, f.hoehe) > 2.2;
      final x = (z % spalten + 0.5) * flaeche.width / spalten, y = (z ~/ spalten + 0.5) * flaeche.height / reihen;
      dinge.add(
        Bildding(
          was,
          Offset((x + zwischen(-2.2, 2.2)).clamp(9, flaeche.width - 9), (y + zwischen(-2, 2)).clamp(9, flaeche.height - 9)),
          (schmal ? zwischen(17, 20) : zwischen(12.5, 15.5)) / lang,
          schmal ? zwischen(0.35, 0.95) * (r.chance(0.5) ? 1 : -1) : zwischen(-0.45, 0.45),
          farbe: _kann(was, _Merkmal.farbe) && r.chance(0.7) ? farbtopf[i % farbtopf.length] : null,
          gespiegelt: r.chance(0.5),
          samen: 3 + i * 7,
        ),
      );
    }
    final lagen = [
      for (final (i, was) in r.gemischt(unten).take(3).indexed)
        Bildding(was, Offset(flaeche.width * (0.2 + 0.3 * i) + zwischen(-6, 6), zwischen(0.25, 0.75) * flaeche.height), zwischen(26, 33) / math.max(fundstuecke[was]!.breite, fundstuecke[was]!.hoehe), zwischen(-0.6, 0.6), samen: 50 + i),
    ];

    // Von jeder Art höchstens zwei, damit man nicht immer dasselbe sucht.
    final zahl = <Eingriff, int>{}, eingriffe = <int, Bildding?>{}, stellen = <Unterschied>[], dazu = <int>{};
    final ersatz = namen.skip(zellen.length).toList();
    for (final i in r.gemischt([for (var i = 0; i < dinge.length; i++) i])) {
      if (stellen.length == anzahl) break;
      final d = dinge[i];
      final moeglich = r.gemischt([
        Eingriff.weg,
        Eingriff.dazu,
        Eingriff.klein,
        if (ersatz.isNotEmpty) Eingriff.tausch,
        if (d.farbe != null) ...[Eingriff.farbe, Eingriff.farbe],
        if (_kann(d.was, _Merkmal.spiegel)) ...[Eingriff.spiegel, Eingriff.spiegel],
        if (_kann(d.was, _Merkmal.kopf)) Eingriff.kopf,
      ]);
      final art = moeglich.where((a) => (zahl[a] ?? 0) < 2).firstOrNull;
      if (art == null) continue;
      zahl[art] = (zahl[art] ?? 0) + 1;
      final neu = switch (art) {
        Eingriff.weg || Eingriff.dazu => null,
        Eingriff.farbe => d.mit(farbe: _andereFarbe(d.farbe!, r)),
        Eingriff.spiegel => d.mit(gespiegelt: !d.gespiegelt),
        Eingriff.kopf => d.mit(winkel: d.winkel + math.pi),
        Eingriff.klein => d.mit(mass: d.mass * 0.6),
        Eingriff.tausch => _ersetze(d, ersatz.removeLast()),
      };
      if (art == Eingriff.dazu) dazu.add(i);
      eingriffe[i] = neu;
      stellen.add((mitte: d.mitte, radius: d.radius, art: art));
    }
    return Faelschung(
      motiv,
      grund,
      farben.isEmpty ? null : farben[r.nextInt(farben.length)],
      saat & 0xFFFF,
      [...lagen, for (final (i, d) in dinge.indexed) if (!dazu.contains(i)) d],
      [...lagen, for (final (i, d) in dinge.indexed) if (dazu.contains(i)) d else if (!eingriffe.containsKey(i)) d else ?eingriffe[i]],
      stellen,
    );
  }

  static Bildding _ersetze(Bildding d, String was) {
    final f = fundstuecke[was]!;
    return Bildding(was, d.mitte, d.radius * 2 / math.max(f.breite, f.hoehe), d.winkel, samen: d.samen);
  }

  static Color _andereFarbe(Color davor, Rng r) {
    // Mindestens drei Felder weiter im Kreis, damit Blau nicht zu Türkis wird.
    final i = _farben.indexOf(davor);
    return _farben[(i + 3 + r.nextInt(_farben.length - 5)) % _farben.length];
  }

  static bool _kann(String was, _Merkmal m) => switch (m) { _Merkmal.farbe => _farbig.contains(was), _Merkmal.spiegel => _einseitig.contains(was), _Merkmal.kopf => _aufrecht.contains(was) };
}

/// Farben im Kreis, benachbarte sind sich ähnlich.
const _farben = [Color(0xFFB5352F), Color(0xFFD07A2C), Color(0xFFDDB43A), Color(0xFF6E9440), Color(0xFF2F7F78), Color(0xFF34639E), Color(0xFF6A4A92), Color(0xFFA8477C)];

// Gemessen: Bei diesen Dingen ändert der jeweilige Eingriff mehr als die Hälfte der sichtbaren Fläche.
const _farbig = {
  'umschlag', 'telegramm', 'fahrkarte', 'buch', 'notizbuch', 'siegel', 'knopf', 'handschuh', 'taschentuch', 'streichholzschachtel', 'kamm', 'tasse', 'tasse_leer', 'teller', 'seil', 'kissen', 'schachtel', //
  'maske', 'schatulle', 'sicherung', 'kuvert', 'schnupftuch', 'topfdeckel', 'karton', 'anhaenger', 'preisschild', 'fingerhut', 'glocke', 'pflanzschild', 'rose', 'pokal', 'siegellack', 'teedose', 'schachfigur', //
  'glasstein', 'hutschleife', 'tonkrug', 'muenzschatulle', 'schal', 'stiefel', 'tuerchen', 'ahornblatt', 'peruecke', 'sack', 'perle',
};
const _einseitig = {
  'fuellfeder', 'schluessel', 'schluesselbund', 'kette', 'lippenstift', 'tasse', 'tasse_leer', 'loeffel', 'brieföffner', 'schere', 'schraube', 'feder', 'spachtel', 'loewenzahn', 'bohne', 'erdbeere', 'stimmgabel', //
  'sonnenanhaenger', 'stecker', 'filmkamera', 'spaten', 'angelfliege', 'giesskanne', 'siegellack', 'silberhammer', 'kartenrolle', 'hutschleife', 'saege', 'stiefel', 'seil',
};
const _aufrecht = {
  'foto', 'stempel', 'zahlenschloss', 'ring', 'ohrring', 'uhr', 'brille', 'spiegel', 'flaeschchen', 'gluehbirne', 'mikrofon', 'ahornblatt', 'zwiebel', 'moehre', 'salat', 'maske', 'tonkassette', 'siegelring', //
  'buegel', 'fliege', 'einmachglas', 'gartenzwerg', 'glocke', 'pflanzschild', 'pokal', 'schachfigur', 'glasstein', 'quaste', 'zinnsoldat', 'motte',
};

/// Je Motiv: Untergrund, mögliche Farben dafür, große flache Dinge zuunterst und die Dinge obenauf.
const _motive = <String, (String, List<Color>, List<String>, List<String>)>{
  'schreibtisch': (
    'schreibtisch',
    [],
    ['zeitung', 'plan', 'aushang', 'seidenpapier', 'papiere'],
    [
      'umschlag', 'telegramm', 'buch', 'notizbuch', 'fuellfeder', 'tintenfass', 'stempel', 'siegel', 'schluessel', 'brille', 'uhr', 'tasse', 'schere', 'foto', 'gluehbirne', 'siegellack', 'kartenrolle', 'schachfigur', //
      'streichholzschachtel', 'brieföffner', 'radiergummi', 'glocke', 'filmkamera', 'fahrkarte', 'stulle', 'schluesselbund', 'lineal', 'preisschild', 'armbanduhr', 'feder',
    ],
  ),
  'kueche': (
    'leinen',
    [Color(0xFFD8D0BE), Color(0xFFB9C9CF), Color(0xFFD9BFA6), Color(0xFFBFCBB0)],
    ['tuch', 'zeitung', 'schnupftuch', 'karton'],
    [
      'tasse', 'tasse_leer', 'teller', 'loeffel', 'zwiebel', 'moehre', 'salat', 'erdbeere', 'tomate', 'brot', 'stulle', 'eisbecher', 'einmachglas', 'teedose', 'topfdeckel', 'schokolade', 'zimtstange', 'bohne', //
      'erbsensieb', 'wasserschuessel', 'schere', 'kerze', 'tonkrug', 'streichholzschachtel', 'kokosnuss', 'dattel', 'basilikum', 'blechdose', 'torte', 'schluessel',
    ],
  ),
  'troedel': (
    'samt',
    [Color(0xFF3B1030), Color(0xFF16323A), Color(0xFF2C2A4A), Color(0xFF3F2A14)],
    ['notentuch', 'tuch', 'aushang', 'kissen'],
    [
      'maske', 'pokal', 'schatulle', 'muenzschatulle', 'ring', 'siegelring', 'ohrring', 'kette', 'spiegel', 'schachfigur', 'zinnsoldat', 'glocke', 'filmkamera', 'fingerhut', 'glasstein', 'uhr', 'armbanduhr', 'buch', //
      'foto', 'teedose', 'tonkrug', 'quaste', 'stimmgabel', 'mikrofon', 'tonkassette', 'gartenzwerg', 'loeffel', 'brille', 'schluesselbund', 'garnrolle', 'hutschleife', 'zahlenschloss', 'preisschild', 'silberhammer',
    ],
  ),
  'garten': (
    'gras',
    [],
    ['tuch', 'zeitung', 'sack', 'karton'],
    [
      'giesskanne', 'gartenzwerg', 'blumentopf', 'spaten', 'rose', 'handschuh', 'pflanzschild', 'tomate', 'zwiebel', 'moehre', 'salat', 'bohne', 'erdbeere', 'loewenzahn', 'basilikum', 'ahornblatt', 'schildkroete', 'saege', //
      'stiefel', 'schere', 'seil', 'tasse', 'motte', 'einmachglas', 'blechdose', 'muschel', 'buch', 'brille', 'glocke', 'kiesel',
    ],
  ),
  'werkstatt': (
    'dielen',
    [],
    ['plan', 'zeitung', 'karton', 'tuch'],
    [
      'saege', 'silberhammer', 'schraube', 'zahnrad', 'gluehbirne', 'stecker', 'sicherung', 'spachtel', 'pinsel', 'seil', 'kerze', 'blechdose', 'schluesselbund', 'zahlenschloss', 'klebeband', 'garnrolle', 'schere', //
      'handschuh', 'streichholzschachtel', 'topfdeckel', 'beschlag', 'stulle', 'tasse', 'stimmgabel', 'uhr', 'tonband', 'filmrolle', 'einmachglas', 'lineal', 'bleistift',
    ],
  ),
  'reise': (
    'laeufer',
    [Color(0xFF274338), Color(0xFF3E2440), Color(0xFF243A56), Color(0xFF5A2A22)],
    ['plan', 'zeitung', 'schal', 'seidenpapier'],
    [
      'fahrkarte', 'kartenrolle', 'filmkamera', 'brille', 'handschuh', 'socken', 'stiefel', 'schal', 'kamm', 'spiegel', 'buch', 'notizbuch', 'telegramm', 'umschlag', 'uhr', 'armbanduhr', 'schluessel', 'muschel', //
      'anhaenger', 'taschentuch', 'knopf', 'stulle', 'schachfigur', 'tonkassette', 'flaeschchen', 'buegel', 'fuellfeder', 'herzbube', 'streichholzschachtel', 'lippenstift',
    ],
  ),
  'strand': (
    'sand',
    [],
    ['tuch', 'zeitung', 'schnupftuch', 'karton'],
    [
      'muschel', 'kiesel', 'brille', 'eis', 'eisbecher', 'buch', 'kokosnuss', 'socken', 'schildkroete', 'seil', 'spaten', 'einmachglas', 'flaeschchen', 'tasse', 'kamm', 'sonnenanhaenger', 'kette', 'ring', 'perle', //
      'schluessel', 'stulle', 'erdbeere', 'filmkamera', 'handschuh', 'angelfliege', 'uhr', 'fahrkarte', 'glasstein', 'topfdeckel', 'ohrring',
    ],
  ),
};
