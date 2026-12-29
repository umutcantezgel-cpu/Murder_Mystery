import 'dart:math' as math;
import 'dart:ui' show Offset;

/// Ein Punkt im Draht: [x] und [y] machen das Bild, [z] macht das Knäuel.
typedef Drahtpunkt = ({double x, double y, double z});

/// Woraus ein Drahtbild besteht. Alles passt in einen Kreis mit dem Radius zehn, null ist die Mitte, y zeigt nach unten.
abstract final class Drahtmotive {
  /// Ein Bogen, die Winkel in Grad. Null ist rechts, neunzig ist unten.
  static List<Offset> bogen(double x, double y, double rx, double ry, double von, double bis) {
    final n = math.max(4, ((bis - von).abs() / 11).round());
    return [
      for (var i = 0; i <= n; i++)
        Offset(x + rx * math.cos((von + (bis - von) * i / n) * math.pi / 180), y + ry * math.sin((von + (bis - von) * i / n) * math.pi / 180)),
    ];
  }

  static List<Offset> kreis(double x, double y, double r, [double? ry]) => bogen(x, y, r, ry ?? r, 0, 360);

  /// Ein gerader Draht von Punkt zu Punkt.
  static List<Offset> eckig(List<double> p) {
    final aus = <Offset>[];
    for (var i = 0; i + 3 < p.length; i += 2) {
      final a = Offset(p[i], p[i + 1]), b = Offset(p[i + 2], p[i + 3]), n = math.max(1, ((b - a).distance / 1.2).round());
      for (var k = i == 0 ? 0 : 1; k <= n; k++) {
        aus.add(Offset.lerp(a, b, k / n)!);
      }
    }
    return aus;
  }

  /// Ein weich gebogener Draht durch alle Punkte.
  static List<Offset> weich(List<double> p) {
    final o = [for (var i = 0; i + 1 < p.length; i += 2) Offset(p[i], p[i + 1])], aus = <Offset>[o.first];
    for (var i = 0; i + 1 < o.length; i++) {
      final a = o[math.max(0, i - 1)], b = o[i], c = o[i + 1], d = o[math.min(o.length - 1, i + 2)], n = math.max(2, ((c - b).distance / 0.9).round());
      for (var k = 1; k <= n; k++) {
        final t = k / n, t2 = t * t, t3 = t2 * t;
        aus.add((b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t2 + (b * 3 - a - c * 3 + d) * t3) / 2);
      }
    }
    return aus;
  }

  /// Alle Bilder, aus denen man wählen kann.
  static final alle = <String, List<List<Offset>> Function()>{
    // Ein kleiner Hammer schwebt über einem Kissen mit Quasten.
    'hammer': () => [
      weich([-7.5, 4.2, -4, 2.6, 0, 3.4, 4, 2.6, 7.5, 4.2, 8, 6.4, 7.5, 8.6, 4, 9.2, 0, 8.6, -4, 9.2, -7.5, 8.6, -8, 6.4, -7.5, 4.2]),
      eckig([-7.6, 8.6, -9, 9.5]),
      eckig([7.6, 8.6, 9, 9.5]),
      eckig([-7, 0.6, 3.4, -4.8, 4.2, -3.4, -6.2, 2, -7, 0.6]),
      eckig([0.6, -7.8, 3.4, -9.3, 7.6, -1.2, 4.8, 0.3, 0.6, -7.8]),
    ],
    // Kasten, Schalltrichter, und Musik kommt heraus.
    'grammophon': () => [
      eckig([-8.5, 4.6, 3.6, 4.6, 3.6, 9.4, -8.5, 9.4, -8.5, 4.6]),
      bogen(-2.6, 4, 5, 1.2, 180, 360),
      weich([1.6, 3.6, 3.4, 1.2, 2.6, -1.4, 0.4, -2.8]),
      weich([0.4, -2.8, -3.4, -4, -7.6, -8.6]),
      weich([0.4, -2.8, 0.8, -5.6, -0.6, -9.6]),
      weich([-7.6, -8.6, -5.4, -7.2, -4, -8, -2.6, -9.6, -0.6, -9.6]),
      weich([-7.6, -8.6, -6.6, -10, -3.4, -10.4, -0.6, -9.6]),
      eckig([3.6, 7, 5.6, 7, 5.6, 8.8]),
      [...bogen(5.4, -2.6, 1, 0.8, 0, 360), ...eckig([6.4, -2.6, 6.4, -7, 9, -6]), ...eckig([9, -6, 9, -2])],
      bogen(8, -1.8, 1, 0.8, 0, 360),
    ],
    // Ein Kopf mit Tropenhelm, der Mund offen, und eine halbe Sprechblase.
    'professor': () => [
      weich([-9, -2.6, -7.6, -7.2, -3.6, -9.6, 0.6, -8.4, 2.2, -3.8]),
      weich([-9.8, -1.8, -6, -3.4, 0, -4, 5, -2.6]),
      weich([1.8, -3.4, 2, -1.4, 3.8, 0.6, 2.2, 1.2]),
      weich([2.2, 1.2, 4, 1.8, 2, 2.6, 0, 2.2]),
      weich([2, 2.6, 0.6, 4, 2, 5.4]),
      weich([2, 5.4, 1.2, 7.6, -1.6, 7.8, -3.2, 6.6, -3.4, 9.8]),
      weich([-7.4, -2.4, -7.8, 2.4, -6.8, 5.6, -7.2, 9.8]),
      kreis(0, -0.6, 1.1),
      weich([-4.6, 0.2, -5.8, 0.8, -5.4, 2.6, -4.2, 2.4]),
      weich([5, 4.6, 5.8, 2.6, 6.2, -1, 8, -2.4, 9.8, -2.2]),
      weich([5, 4.6, 7, 4, 9.6, 4.2]),
    ],
    // Der alte Fernsprecher mit zwei Glocken und einer Kurbel.
    'kurbel': () => [
      eckig([-5, -6, 4, -6, 4, 8.6, -5, 8.6, -5, -6]),
      kreis(-2.8, -7.8, 1.7),
      kreis(1.8, -7.8, 1.7),
      kreis(-0.5, 0.4, 2),
      bogen(-0.5, 0.4, 1, 1, 0, 360),
      eckig([4, 3.6, 6.6, 3.6, 6.6, 7.6, 8.8, 7.6]),
      bogen(6.2, 5, 3.6, 4.2, -75, 40),
      eckig([8.4, 6.4, 8.9, 7.8, 9.9, 6.7]),
      weich([-5, -2.6, -6.6, -3, -7, -5.4, -8.4, -5.6]),
      eckig([-9.6, -5.6, -7.2, -5.6, -7.4, -4.2, -7.4, 1.4, -6.6, 2.8, -10, 2.8, -9.2, 1.4, -9.2, -4.2, -9.6, -5.6]),
      eckig([-3.6, 5.6, 2.6, 5.6]),
    ],
    // Eine Steintür, ein Pinsel, und quer darüber das Siegel.
    'siegel': () => [
      [...eckig([-7.6, 9.4, -7.6, -3]), ...bogen(-1.8, -3, 5.8, 6, 180, 360).skip(1), ...eckig([4, -3, 4, 9.4]).skip(1)],
      eckig([-9.4, 9.4, 9.4, 9.4]),
      eckig([-1.8, -9, -1.8, -1.4]),
      eckig([-1.8, 5.2, -1.8, 9.4]),
      kreis(-1.8, 1.9, 3.3),
      weich([-0.8, 0, -2.9, 0.4, -3.2, 2.6, -1.4, 3.8, -2, 2, -0.8, 0]),
      eckig([2.6, 2.6, 5.6, -0.2]),
      weich([2.6, 2.6, 0.6, 3.2, 0.4, 4.6, 2.4, 4.6, 3.6, 3.6]),
      eckig([3.6, 3.6, 6.6, 0.8, 5.6, -0.2]),
      eckig([6.4, 0.2, 9.8, -3.8]),
    ],
    // Eine Platte von oben, der Tonarm und ein Finger, der ihn anstupst.
    'platte': () => [
      eckig([-9.4, -7.6, 6, -7.6, 6, 8, -9.4, 8, -9.4, -7.6]),
      kreis(-2.4, 0.8, 6.4),
      kreis(-2.4, 0.8, 4.2),
      kreis(-2.4, 0.8, 1.9),
      kreis(-2.4, 0.8, 0.5),
      kreis(4.2, -5.8, 1.1),
      eckig([3.8, -4.7, 2, 1.6]),
      eckig([1.2, 1.4, 2.8, 1.8, 2.3, 3.8, 0.7, 3.4, 1.2, 1.4]),
      weich([10, 0.6, 7.6, 0.6, 5.2, 1.6, 3, 2.4, 3.4, 3.4, 6, 3.2, 5.4, 4.6, 6, 5.8, 7.4, 6.4, 10, 6.4]),
    ],
    'haus': () => [
      eckig([-6.4, -0.6, -6.4, 8.4, 6.4, 8.4, 6.4, -0.6]),
      eckig([-8.6, 0.8, 0, -7.6, 8.6, 0.8]),
      eckig([-1.6, 8.4, -1.6, 3, 1.8, 3, 1.8, 8.4]),
      eckig([-5, 1.4, -2.8, 1.4, -2.8, 4, -5, 4, -5, 1.4]),
      eckig([3.6, -4.4, 3.6, -8, 5.8, -8, 5.8, -2.2]),
      weich([4.6, -8.6, 5.8, -9.4, 4.4, -10]),
    ],
    'fisch': () => [
      weich([-8.4, 0, -4.4, -4, 1, -4.6, 5, -1.4, 9, -4.6, 8, 0, 9, 4.6, 5, 1.4, 1, 4.6, -4.4, 4, -8.4, 0]),
      kreis(-5, -0.8, 0.8),
      bogen(-4.4, 0, 2.4, 3.2, -60, 60),
      weich([-1.6, -4.6, 0.6, -7.4, 2.8, -4]),
      bogen(-0.6, 0, 1.4, 1.8, -70, 70),
      bogen(1.8, 0, 1.4, 1.8, -70, 70),
    ],
    'schluessel': () => [
      kreis(-5.6, 0, 3.8),
      kreis(-5.6, 0, 1.6),
      eckig([-1.8, -0.8, 9, -0.8, 9, 0.8, -1.8, 0.8]),
      eckig([8.4, 0.8, 8.4, 4.6, 6.4, 4.6, 6.4, 3, 5.2, 3, 5.2, 4.6, 3.4, 4.6, 3.4, 0.8]),
    ],
    'kanne': () => [
      weich([-4.4, -3.4, -6, 0.6, -5.4, 5, -3.6, 7.6, 3, 7.6, 4.8, 5, 5.2, 0.6, 3.8, -3.4]),
      bogen(-0.3, -3.4, 4.1, 1, 0, 360),
      bogen(-0.3, -4, 3.4, 2.4, 180, 360),
      kreis(-0.3, -7.4, 1),
      weich([-5.6, 3.2, -7.6, 2.2, -7.8, -1, -9.6, -2.4]),
      weich([-5.8, 0, -6.6, -1.4, -8, -3.4]),
      weich([4.2, -2, 8, -3, 9, 1, 7.6, 4, 5, 4.4]),
    ],
    'schere': () => [
      kreis(-5.2, 6, 2.7),
      kreis(3.6, 6.8, 2.7),
      eckig([-3.6, 3.8, 3.6, -9.4, 4.4, -7.4, -1.8, 4.6]),
      eckig([2.2, 4.4, -4.6, -9.2, -5.2, -7, 1, 5]),
      kreis(-0.4, -0.4, 0.7),
    ],
    'hut': () => [
      weich([-9.4, 4.4, -5, 6.6, 0, 7, 5, 6.6, 9.4, 4.4]),
      weich([-9.4, 4.4, -7, 3.4, -5.4, 3.6]),
      weich([9.4, 4.4, 7, 3.4, 5.4, 3.6]),
      weich([-5.4, 3.6, -5.2, -2.6, -3.6, -6.4, -1, -6, 0, -4.8, 1.2, -6, 3.6, -6.4, 5.2, -2.6, 5.4, 3.6]),
      weich([-5.4, 1, 0, 2.6, 5.4, 1]),
      weich([-5.4, 3.6, 0, 5.2, 5.4, 3.6]),
    ],
    'katze': () => [
      weich([-5.4, 9, -6.4, 4.4, -4.6, 0.4, -2.6, -1.4]),
      eckig([-5.4, 9, 3, 9]),
      weich([3, 9, 2.6, 4, 2.2, 0, 1.2, -1.4]),
      [...bogen(-0.8, -4, 3.6, 3.2, 20, 160), ...eckig([-4.2, -2.9, -4.6, -9, -2.2, -6.8, 0.6, -6.8, 3, -9, 2.6, -2.9]).skip(1)],
      weich([3, 9, 7.4, 8.6, 8.2, 4.4, 6, 2.4, 6.8, -0.6]),
      kreis(-2.2, -4.4, 0.6),
      kreis(0.6, -4.4, 0.6),
      eckig([-1.2, -2.8, -0.8, -2.2, -0.4, -2.8]),
      eckig([-3.4, -2.6, -7, -3.4]),
      eckig([1.8, -2.6, 5.4, -3.4]),
    ],
    'schiff': () => [
      weich([-9, 3.6, -7, 7.4, -3, 8.6, 3, 8.6, 7, 7.4, 9, 3.6]),
      eckig([-9, 3.6, 9, 3.6]),
      eckig([0, 3.6, 0, -9.4]),
      eckig([1, -8.6, 7.6, 1.8, 1, 1.8, 1, -8.6]),
      eckig([-1, -6.4, -6.4, 1.8, -1, 1.8, -1, -6.4]),
      eckig([0, -9.4, -3, -8.4, 0, -7.6]),
    ],
    'brille': () => [
      kreis(-4.8, 0, 3.7),
      kreis(4.8, 0, 3.7),
      bogen(0, 0, 1.3, 1.6, 180, 360),
      weich([-8.4, -0.8, -9.6, -2.8, -8.6, -6.4]),
      weich([8.4, -0.8, 9.6, -2.8, 8.6, -6.4]),
      eckig([-6.4, 1.2, -4.4, -1.4]),
      eckig([3.2, 1.2, 5.2, -1.4]),
    ],
    'vogel': () => [
      weich([-8.6, -3.4, -6, -5.6, -3, -4.4, -1, -0.6, 4, 0.4, 9.4, -2.4]),
      weich([9.4, -2.4, 6, 3.4, 1, 5.6, -4, 4, -6.4, 0, -6.6, -2.4, -8.6, -3.4]),
      kreis(-4.9, -3, 0.6),
      weich([-1.6, 0.6, 2, 3.8, 6, 1.4]),
      eckig([-1, 5.4, -1.6, 9, -3.2, 9]),
      eckig([1.6, 5.4, 1.4, 9, -0.2, 9]),
    ],
    'herz': () => [
      weich([0, 8.6, -5.4, 3.6, -8.4, -1.6, -7, -6, -3.2, -7, 0, -3.6]),
      weich([0, -3.6, 3.2, -7, 7, -6, 8.4, -1.6, 5.4, 3.6, 0, 8.6]),
      weich([-5.6, -1.4, -5, -4, -3, -4.6]),
    ],
    'schirm': () => [
      bogen(0, 0, 9, 8, 180, 360),
      bogen(-6, 0, 3, 1.4, 180, 360),
      bogen(0, 0, 3, 1.4, 180, 360),
      bogen(6, 0, 3, 1.4, 180, 360),
      eckig([0, -9.6, 0, 6.6]),
      bogen(2, 6.6, 2, 2.4, 180, 0),
      weich([-3, -1, -2.6, -5, 0, -8]),
      weich([3, -1, 2.6, -5, 0, -8]),
    ],
  };

  static final _fertig = <String, List<List<Drahtpunkt>>>{};

  /// Das Knäuel: dieselben Züge, aber jeder schlängelt sich in die Tiefe. Von vorn sieht man davon nichts.
  static List<List<Drahtpunkt>> knaeuel(String motiv) => _fertig[motiv] ??= () {
    final z = math.Random(motiv.codeUnits.fold(7, (a, b) => a! * 33 + b & 0x7ffffff));
    return [
      for (final zug in alle[motiv]!())
        () {
          // Zwei Wellen übereinander: Das biegt sich wie Draht und nicht wie ein Zickzack.
          final a = z.nextDouble() * 6.28, b = z.nextDouble() * 6.28, mitte = z.nextDouble() * 9 - 4.5, k = 0.10 + z.nextDouble() * 0.05;
          var weg = 0.0;
          return [
            for (final (i, p) in zug.indexed)
              () {
                if (i > 0) weg += (p - zug[i - 1]).distance;
                return (x: p.dx, y: p.dy, z: mitte + 5.4 * math.sin(weg * k * 2.6 + a) + 2 * math.sin(weg * k * 6 + b));
              }(),
          ];
        }(),
    ];
  }();

  /// Gedreht, [gier] um die senkrechte Achse und [nick] um die waagerechte, im Bogenmaß.
  static Drahtpunkt dreh(Drahtpunkt p, double gier, double nick) {
    final x = p.x * math.cos(gier) + p.z * math.sin(gier), z = p.z * math.cos(gier) - p.x * math.sin(gier);
    return (x: x, y: p.y * math.cos(nick) - z * math.sin(nick), z: p.y * math.sin(nick) + z * math.cos(nick));
  }
}
