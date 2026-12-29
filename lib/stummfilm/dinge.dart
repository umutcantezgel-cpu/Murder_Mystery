import 'dart:math' as math;
import 'dart:ui';

import 'kulissen.dart' show Papier;
import 'schatten.dart' show schnitt;
import 'vogel.dart';

/// Dinge aus Papier. Was steht, hat seinen Ursprung unten in der Mitte, was man in der
/// Hand hält, am Griff. `*` davor heißt: Licht statt Schatten.
const Map<String, List<String>> _dinge = {
  'laterne': ['*O 0 13 16 0.25', 'M -1 0 L 1 0 L 1 5 L -1 5 Z M -5 6 L 5 6 L 6 9 L -6 9 Z M -5 9 L 5 9 L 4 20 L -4 20 Z M -3 10.4 L 3 10.4 L 2.4 18.6 L -2.4 18.6 Z M -5.4 20 L 5.4 20 L 5.4 22 L -5.4 22 Z', '*O 0 15 2.2 1'],
  'koffer': ['M -11 3 L 11 3 L 11 18 L -11 18 Z M -4 3 C -4 -2 4 -2 4 3 L 2.4 3 C 2.4 0 -2.4 0 -2.4 3 Z M -8 3 L -7 3 L -7 18 L -8 18 Z M 7 3 L 8 3 L 8 18 L 7 18 Z'],
  // Das Kästchen, in dem eine Stimme wohnt.
  'kaestchen': ['M -7 -9 L 7 -9 L 7 0 L -7 0 Z M -8 -12 L 8 -12 L 8 -9 L -8 -9 Z M -1.4 -7 C -1.4 -8.6 1.4 -8.6 1.4 -7 L 0.8 -4 L 1.2 -2.4 L -1.2 -2.4 L -0.8 -4 Z M -5 -7 L -3 -5 L -5 -3 L -6 -5 Z M 5 -7 L 6 -5 L 5 -3 L 3 -5 Z'],
  'kaestchen_auf': ['*O 0 -16 13 0.35', 'M -7 -9 L 7 -9 L 7 0 L -7 0 Z M -8 -9 L -13 -21 L -10.4 -22 L -5.4 -9 Z M -1.4 -7 C -1.4 -8.6 1.4 -8.6 1.4 -7 L 0.8 -4 L 1.2 -2.4 L -1.2 -2.4 L -0.8 -4 Z', '*O 0 -13 3 1'],
  'brief': ['M -7 -5 L 7 -5 L 7 5 L -7 5 Z M -6 -4 L 0 1 L 6 -4 L 6 -3 L 0 2.2 L -6 -3 Z'],
  'zeitung': ['M -9 -13 L 9 -13 L 9 11 L -9 11 Z M -7 -11 L 7 -11 L 7 -8 L -7 -8 Z M -7 -6 L -1 -6 L -1 0 L -7 0 Z M 1 -6 L 7 -6 L 7 -5 L 1 -5 Z M 1 -3.4 L 7 -3.4 L 7 -2.4 L 1 -2.4 Z M 1 -1 L 7 -1 L 7 0 L 1 0 Z M -7 2 L 7 2 L 7 3 L -7 3 Z M -7 4.6 L 7 4.6 L 7 5.6 L -7 5.6 Z M -7 7.2 L 4 7.2 L 4 8.2 L -7 8.2 Z'],
  'lupe': ['M -0.9 0 L 0.9 0 L 0.9 -10 L -0.9 -10 Z', 'O 0 -16 7 O 0 -16 5.4', '*O 0 -16 5.4 0.5'],
  'feder': ['M 0 2 C 1 -6 4 -14 10 -20 C 12 -10 8 -2 0 2 Z M 0.6 0 L 8.6 -17 L 9 -16.6 L 1.2 0.4 Z'],
  'blume': ['M -0.6 0 L 0.6 0 L 0.6 -14 L -0.6 -14 Z M 0 -5 Q 6 -10 7 -5 Q 4 -2 0 -4 Z', 'O 0 -18 3 O 4 -20 3 O -4 -20 3 O 2.4 -15.4 3 O -2.4 -15.4 3 O 0 -23 3'],
  'kerze': ['*O 0 -13 14 0.3', 'M -1.8 0 L 1.8 0 L 1.6 -9 L -1.6 -9 Z M -5 0 L 5 0 L 4 2 L -4 2 Z', '*O 0 -12.5 2.2 1'],
  'schirm': ['M -0.7 4 L 0.7 4 L 0.7 -34 L -0.7 -34 Z M -30 -22 C -24 -42 24 -42 30 -22 Q 24 -28 18 -22 Q 12 -28 6 -22 Q 0 -28 -6 -22 Q -12 -28 -18 -22 Q -24 -28 -30 -22 Z'],
  'maske': ['M -8 -3 C -6 -7 6 -7 8 -3 C 9 3 4 5 0 1 C -4 5 -9 3 -8 -3 Z M -5.6 -2 C -5 -4 -2.4 -4 -1.6 -1.6 C -3 0 -5 0 -5.6 -2 Z M 5.6 -2 C 5 -4 2.4 -4 1.6 -1.6 C 3 0 5 0 5.6 -2 Z'],
  'schluessel': ['O 0 0 3.6 O 0 0 1.8 M -0.8 3.4 L 0.8 3.4 L 0.8 14 L -0.8 14 Z M 0.8 9 L 4 9 L 4 11 L 0.8 11 Z M 0.8 12.4 L 4.6 12.4 L 4.6 14 L 0.8 14 Z'],
  'torte': ['M -9 -4 L 9 -4 L 8 2 L -8 2 Z M -9 -4 C -9 -9 -4 -8 -3 -10 C -1 -14 3 -12 3 -9 C 7 -10 9 -7 9 -4 Z', 'O 0 -13 1.8'],
  'sack': ['M -3 0 L 3 0 L 2 4 C 12 8 14 26 8 32 L -8 32 C -14 26 -12 8 -2 4 Z'],
  'telefon': ['M -9 0 L -6 -9 L 6 -9 L 9 0 Z M -11 -14 C -11 -18 11 -18 11 -14 L 11 -11 L 7 -11 L 6 -13.4 L -6 -13.4 L -7 -11 L -11 -11 Z', '*O 0 -4.6 2.4 0.8'],
  'taschenuhr': ['O 0 9 6 O 0 9 4.6 M -0.6 -2 L 0.6 -2 L 0.6 3 L -0.6 3 Z', '*O 0 9 4.6 0.8', 'M -0.4 5.6 L 0.4 5.6 L 0.4 9 L -0.4 9 Z M 0 8.6 L 3 10.6 L 2.6 11.2 L -0.4 9.4 Z'],
  'note': ['O 0 0 3 M 2 0 L 3 0 L 3 -13 L 2 -13 Z M 3 -13 C 4 -9 8 -9 7 -4 C 6 -7 4 -7 3 -9 Z'],
  'kaefig': ['M -28 0 L 28 0 L 28 -4 L -28 -4 Z M -26 -4 L -26 -78 C -26 -104 26 -104 26 -78 L 26 -4 L 24.4 -4 L 24.4 -78 C 24.4 -101.6 -24.4 -101.6 -24.4 -78 L -24.4 -4 Z M -1.4 -98 L 1.4 -98 L 1.4 -110 L -1.4 -110 Z M -26 -46 L 26 -46 L 26 -44 L -26 -44 Z', 'M -17 -4 L -17 -90 L -15.4 -91 L -15.4 -4 Z M -9 -4 L -9 -95 L -7.4 -95.6 L -7.4 -4 Z M -0.8 -4 L -0.8 -97 L 0.8 -97 L 0.8 -4 Z M 7.4 -4 L 7.4 -95.6 L 9 -95 L 9 -4 Z M 15.4 -4 L 15.4 -91 L 17 -90 L 17 -4 Z'],
  // Der Stimmenfänger: Trichter, Kasten, Kurbel.
  'trichter': ['M -18 0 L 18 0 L 18 -3 L 15 -3 L 15 -22 L -15 -22 L -15 -3 L -18 -3 Z M -9 -18 L 9 -18 L 9 -8 L -9 -8 Z M -7 -16 L 7 -16 L 7 -10 L -7 -10 Z', 'M -4 -22 L 0 -34 C 6 -44 14 -52 34 -70 L 44 -40 C 26 -36 12 -34 4 -30 L 2 -22 Z', 'M 33 -71 L 36 -72 L 46 -39 L 43 -38 Z M -15 -14 L -24 -14 L -24 -22 L -22.4 -22 L -22.4 -15.6 L -15 -15.6 Z'],
  'leiter': ['M -7 0 L -6 -190 L -4.4 -190 L -5.2 0 Z M 7 0 L 6 -190 L 4.4 -190 L 5.2 0 Z M -6 -14 L 6 -14 L 6 -12 L -6 -12 Z M -6 -30 L 6 -30 L 6 -28 L -6 -28 Z M -6 -46 L 6 -46 L 6 -44 L -6 -44 Z M -6 -62 L 6 -62 L 6 -60 L -6 -60 Z M -6 -78 L 6 -78 L 6 -76 L -6 -76 Z M -6 -94 L 6 -94 L 6 -92 L -6 -92 Z M -6 -110 L 6 -110 L 6 -108 L -6 -108 Z M -6 -126 L 6 -126 L 6 -124 L -6 -124 Z M -6 -142 L 6 -142 L 6 -140 L -6 -140 Z M -6 -158 L 6 -158 L 6 -156 L -6 -156 Z M -6 -174 L 6 -174 L 6 -172 L -6 -172 Z'],
  'seil': ['M -0.8 0 L 0.8 0 L 0.8 -260 L -0.8 -260 Z', 'O 0 0 1.8'],
  'tisch': ['M -34 -32 L 34 -32 L 34 -28 L 30 -28 L 32 0 L 29 0 L 26 -28 L -26 -28 L -29 0 L -32 0 L -30 -28 L -34 -28 Z M -30 -28 Q -20 -18 -10 -28 Q 0 -18 10 -28 Q 20 -18 30 -28 Z'],
  'stuhl': ['M -10 0 L -9 -24 L -11 -60 L -8 -60 L -6.4 -27 L 10 -27 L 10 -23 L 9 -23 L 10 0 L 7.6 0 L 6.6 -23 L -6.4 -23 L -7.6 0 Z M -8.4 -56 L -7 -36 L -7 -34 L -9 -34 Z'],
  'thron': ['M -20 0 L -20 -34 L -26 -96 L -20 -92 L -14 -104 L -8 -92 L -4 -98 L -2 -36 L 20 -36 L 20 0 L 15 0 L 15 -20 L -13 -20 L -13 0 Z', '*O -13 -80 3.4 0.8'],
  'pult': ['M -10 0 L 10 0 L 7 -4 L 7 -34 L 14 -40 L 12 -43 L -14 -34 L -13 -31 L -7 -33 L -7 -4 Z'],
  'glocke': ['M -16 0 C -10 -6 -12 -30 0 -32 C 12 -30 10 -6 16 0 Z', 'O 0 2 4', 'M -1 -32 L 1 -32 L 1 -260 L -1 -260 Z'],
  'katze': ['M -13 0 L -11 -8 C -20 -14 -20 -26 -14 -30 C -12 -28 -14 -20 -9 -14 L 6 -15 L 8 -24 L 11 -20 L 14 -20 L 17 -24 L 18 -15 C 18 -11 14 -10 13 -9 L 13 0 L 10.6 0 L 9 -7 L -6 -7 L -9 0 Z', '*O 14.6 -16.4 0.9 1'],
  'hund': ['M -16 0 L -15 -12 C -22 -16 -22 -24 -20 -26 C -18 -20 -16 -18 -12 -18 L 6 -18 L 9 -28 L 8 -33 L 13 -29 L 20 -25 L 20 -22 L 15 -20 L 12 -12 L 12 0 L 9 0 L 7 -10 L -9 -10 L -12 0 Z', '*O 13 -26 0.9 1'],
  'vogel': ['M -9 -1 C -4 -6 0 -5 2 -3 C 3 -6 7 -6 8 -3 L 11 -2 L 8 -1 C 7 3 1 4 -3 2 Z'],
  'kutsche': ['M -44 -14 L -40 -46 C -38 -60 14 -60 18 -46 L 22 -26 L 40 -26 L 42 -36 L 46 -36 L 46 -20 L 22 -16 L 20 -12 L -40 -12 Z M -28 -48 L -6 -48 L -6 -30 L -28 -30 Z M -1 -48 L 11 -48 L 14 -30 L -1 -30 Z', 'O -26 -11 11 O -26 -11 8.6 O 16 -9 9 O 16 -9 6.8', 'M -27 -22 L -25 -22 L -25 0 L -27 0 Z M -37 -12 L -15 -12 L -15 -10 L -37 -10 Z M 15 -18 L 17 -18 L 17 0 L 15 0 Z M 7 -10 L 25 -10 L 25 -8 L 7 -8 Z',
    // Das Pferd davor.
    'M 60 -30 C 72 -36 84 -30 92 -34 L 100 -54 L 98 -60 L 104 -57 L 116 -46 L 114 -42 L 104 -46 L 102 -30 C 100 -22 98 -18 98 -16 L 104 -2 L 103 0 L 99 0 L 92 -14 L 78 -16 L 70 -12 L 66 0 L 62 0 L 64 -14 C 58 -16 56 -24 52 -10 C 48 -18 54 -30 60 -30 Z M 46 -32 L 92 -30 L 92 -28 L 46 -30 Z'],
  'auto': ['M -58 -10 L -56 -30 L -40 -32 L -36 -34 L -34 -58 L 12 -58 L 16 -34 L 50 -30 L 58 -22 L 58 -10 Z M -30 -54 L -14 -54 L -14 -36 L -32 -36 Z M -10 -54 L 8 -54 L 11 -36 L -10 -36 Z', 'O -38 -10 11 O -38 -10 7 O 38 -10 11 O 38 -10 7', 'O -38 -10 2.6 O 38 -10 2.6', '*O 60 -24 8 0.35', '*O 58 -24 3 1'],
  'boot': ['M -46 -12 L 46 -14 C 42 -2 34 2 26 2 L -32 2 C -40 0 -44 -6 -46 -12 Z M -20 -13 L -16 -30 L -13 -30 L -15 -13 Z'],
  'luftschiff': ['M -88 -46 C -70 -80 50 -84 92 -48 C 50 -14 -70 -16 -88 -46 Z M -88 -46 L -108 -66 L -96 -44 L -108 -26 Z', 'M -34 -18 L 30 -18 L 24 -2 L -28 -2 Z M -24 -14 L -16 -14 L -16 -7 L -24 -7 Z M -10 -14 L -2 -14 L -2 -7 L -10 -7 Z M 4 -14 L 12 -14 L 12 -7 L 4 -7 Z', 'M -30 -26 L -28.6 -26 L -28.6 -16 L -30 -16 Z M 26 -26 L 27.4 -26 L 27.4 -16 L 26 -16 Z'],
  'plakat': ['M -16 -78 L 16 -78 L 16 -30 L -16 -30 Z M -13 -75 L 13 -75 L 13 -66 L -13 -66 Z M -13 -63 L 13 -63 L 13 -40 L -13 -40 Z M -13 -37 L 13 -37 L 13 -33 L -13 -33 Z', 'M -5 -44 C -10 -50 -6 -60 2 -60 L 8 -56 L 4 -54 C 5 -48 2 -44 -5 -44 Z'],
  'geldsack': ['M -4 0 L 4 0 L 2 -3 C 10 4 10 18 0 18 C -10 18 -10 4 -2 -3 Z'],
  'schere': ['O -3.4 4 3.4 O -3.4 4 2 O 3.4 4 3.4 O 3.4 4 2', 'M -2.4 1 L 0.2 -4 L 6 -20 L 1.6 -4 L 1 0 Z M 2.4 1 L -0.2 -4 L -6 -20 L -1.6 -4 L -1 0 Z'],
  'baum': ['M -5 0 L -3 -40 L 3 -40 L 5 0 Z', 'O 0 -66 30 O -20 -52 18 O 20 -52 18'],
  'bank': ['M -30 0 L -28 -16 L -30 -16 L -30 -19 L 30 -19 L 30 -16 L 28 -16 L 30 0 L 27 0 L 25 -16 L -25 -16 L -27 0 Z M -28 -34 L 28 -34 L 28 -30 L -28 -30 Z M -28 -27 L 28 -27 L 28 -23 L -28 -23 Z'],
  'falltuer': ['M -26 0 L 26 0 L 26 4 L -26 4 Z M -3 0 C -3 -5 3 -5 3 0 Z'],
  'truhe': ['M -22 0 L -22 -18 L 22 -18 L 22 0 Z M -23 -18 C -23 -32 23 -32 23 -18 Z M -4 -20 L 4 -20 L 4 -12 L -4 -12 Z M -1 -18 L 1 -18 L 1 -14 L -1 -14 Z'],
  'megafon': ['M -2 -3 L 18 -10 L 18 6 L -2 2 Z M -6 -3 L -2 -3 L -2 2 L -6 2 Z'],
};

/// Alle Dinge, die es gibt.
Iterable<String> get dingeNamen => _dinge.keys;

final Map<String, List<(Path, double?)>> _fertig = {};

List<(Path, double?)> _teile(String id) => _fertig[id] ??= [
      for (final t in _dinge[id] ?? (throw FormatException('Ding: $id')))
        if (t.startsWith('*O'))
          () {
            final z = t.substring(3).split(' ').map(double.parse).toList();
            return (Path()..addOval(Rect.fromCircle(center: Offset(z[0], z[1]), radius: z[2])), z[3]);
          }()
        else
          (schnitt(t), null),
    ];

/// Malt das Ding [id]. [zeit] in Schlägen: Räder rollen, Flügel schlagen, Trichter zittern.
void maleDing(Canvas c, String id, Papier p, double zeit, {double fahrt = 0}) {
  // Der Vogel, der nicht von Vilma ist: im Film ist es immer der letzte.
  if (id == 'papiervogel') {
    c.save();
    c.translate(0, -18);
    c.scale(0.5, 0.5 * (0.62 + 0.5 * math.sin(zeit * 3).abs()));
    maleUebungsvogel(c, 12, farbe: p.nah, auge: p.licht);
    c.restore();
    return;
  }
  final farbe = Paint()..isAntiAlias = true;
  if (id == 'vogel') c.scale(1, 0.55 + 0.6 * math.sin(zeit * 9).abs());
  if (id == 'luftschiff' || id == 'boot') c.translate(0, math.sin(zeit * 0.6) * 3);
  if (id == 'auto' && fahrt != 0) c.translate(0, math.sin(zeit * 11) * 0.8);
  for (final (weg, licht) in _teile(id)) {
    c.drawPath(weg, farbe..color = licht == null ? p.nah : p.licht.withValues(alpha: licht));
  }
  if (id == 'luftschiff') {
    // Der Propeller.
    final h = 13 * math.sin(zeit * 14).abs() + 2;
    c.drawOval(Rect.fromCenter(center: const Offset(-34, -8), width: 3, height: h * 2), farbe..color = p.nah);
  }
}
