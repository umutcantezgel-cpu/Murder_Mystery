import 'dart:math' as math;
import 'dart:ui' show Offset;

import '../ohrenzeuge/band.dart' show Satz;

/// Eine Kreuzung, an der der Wagen stehen kann.
class Ecke {
  const Ecke(this.id, this.ort, this.name);
  final String id;
  final Offset ort;
  final Satz name;
}

/// Ein Haus, bei dem man läuten kann, oder ein Steg am Kanal.
class Haus {
  const Haus(this.id, this.ort, this.name, this.was, {this.anleger = false});
  final String id;
  final Offset ort;
  final Satz name, was;
  final bool anleger;
}

/// Was man von weitem sieht und wonach man sich richten kann.
class Zeichen {
  const Zeichen(this.id, this.ort, this.bild, this.name);
  final String id;
  final Offset ort;
  final String bild;
  final Satz name;
}

/// Das Revier: `content/peilwagen/stadt.txt`, 120 Felder breit und 80 hoch, Norden ist oben.
class Stadt {
  Stadt._(this.kanal, this.bahn, this.bims, this.ecken, this.haeuser, this.zeichen, this._nachbarn, this.stoert, this.stoerweite);

  static const breite = 120.0, hoehe = 80.0;

  /// So viele Felder schafft der Wagen in einer Minute.
  static const tempo = 5.0;

  final List<Offset> kanal, bahn;

  /// Die Schienen der Straßenbahn.
  final List<List<Offset>> bims;
  final Map<String, Ecke> ecken;
  final Map<String, Haus> haeuser;
  final Map<String, Zeichen> zeichen;
  final Map<String, Set<String>> _nachbarn;

  /// Wo Blech die Wellen zurückwirft, und wie weit das reicht.
  final Offset stoert;
  final double stoerweite;

  Iterable<(Ecke, Ecke)> get wege sync* {
    for (final MapEntry(key: a, value: alle) in _nachbarn.entries) {
      for (final b in alle) {
        if (a.compareTo(b) < 0) yield (ecken[a]!, ecken[b]!);
      }
    }
  }

  /// Wohin von dieser Ecke eine Straße führt.
  Set<String> nachbarn(String ecke) => _nachbarn[ecke] ?? const {};

  static String strecke(String a, String b) => a.compareTo(b) < 0 ? '$a-$b' : '$b-$a';

  static Stadt lies(String text) {
    final kanal = <Offset>[], bahn = <Offset>[], bims = <List<Offset>>[];
    final ecken = <String, Ecke>{}, haeuser = <String, Haus>{}, zeichen = <String, Zeichen>{}, nachbarn = <String, Set<String>>{};
    var stoert = Offset.zero;
    var weite = 0.0;
    Offset ort(String s) => switch (s.split(',')) {
      [final x, final y] => Offset(double.parse(x), double.parse(y)),
      _ => throw FormatException('Kein Ort: $s'),
    };
    for (final roh in text.split('\n')) {
      final z = roh.trim();
      if (z.isEmpty || z.startsWith('//')) continue;
      final [kopf, ...texte] = z.split(' | ');
      final [was, ...rest] = kopf.split(RegExp(r'\s+'));
      Satz satz(int i) => Satz(texte[i].trim(), texte[i + 1].trim());
      switch (was) {
        case 'kanal':
          kanal.addAll(rest.map(ort));
        case 'bahn':
          bahn.addAll(rest.map(ort));
        case 'bim':
          bims.add([...rest.map(ort)]);
        case 'ecke':
          ecken[rest[0]] = Ecke(rest[0], ort(rest[1]), satz(0));
        case 'weg':
          for (final (a, b) in [(rest[0], rest[1]), (rest[1], rest[0])]) {
            if (!ecken.containsKey(a)) throw FormatException('Weg zu unbekannter Ecke $a');
            (nachbarn[a] ??= {}).add(b);
          }
        case 'zeichen':
          zeichen[rest[0]] = Zeichen(rest[0], ort(rest[1]), rest[2], satz(0));
        case 'haus':
          haeuser[rest[0]] = Haus(rest[0], ort(rest[1]), satz(0), satz(2), anleger: rest.contains('anleger'));
        case 'stoert':
          stoert = zeichen[rest[0]]!.ort;
          weite = double.parse(rest[1]);
        default:
          throw FormatException('Unbekannte Zeile in stadt.txt: $z');
      }
    }
    return Stadt._(kanal, bahn, bims, ecken, haeuser, zeichen, nachbarn, stoert, weite);
  }

  /// Alle kürzesten Wege von einer Ecke, je nachdem, was gesperrt ist. Beim Würfeln einer Nacht wird viel gefragt.
  final Map<Set<String>, Map<String, Map<String, List<String>>>> _gemerkt = Map.identity();

  /// Der kürzeste Weg von Ecke zu Ecke, [von] eingeschlossen; leer, wenn alles zu ist.
  List<String> weg(String von, String nach, {Set<String> gesperrt = const {}}) {
    if (_gemerkt.length > 6 && !_gemerkt.containsKey(gesperrt)) _gemerkt.clear();
    return ((_gemerkt[gesperrt] ??= {})[von] ??= _alleWege(von, gesperrt))[nach] ?? const [];
  }

  Map<String, List<String>> _alleWege(String von, Set<String> gesperrt) {
    final weit = {von: 0.0}, wege = {von: [von]}, offen = {von};
    while (offen.isNotEmpty) {
      final a = offen.reduce((x, y) => weit[x]! <= weit[y]! ? x : y);
      offen.remove(a);
      for (final b in _nachbarn[a] ?? const <String>{}) {
        if (gesperrt.contains(strecke(a, b))) continue;
        final neu = weit[a]! + (ecken[a]!.ort - ecken[b]!.ort).distance;
        if (neu < (weit[b] ?? double.infinity)) {
          weit[b] = neu;
          wege[b] = [...wege[a]!, b];
          offen.add(b);
        }
      }
    }
    return wege;
  }

  double laenge(List<String> weg) {
    var l = 0.0;
    for (var i = 1; i < weg.length; i++) {
      l += (ecken[weg[i - 1]]!.ort - ecken[weg[i]]!.ort).distance;
    }
    return l;
  }

  int minuten(List<String> weg) => weg.length < 2 ? 0 : math.max(1, (laenge(weg) / tempo).round());

  /// Die Ecke, an der man für dieses Haus stehen bleibt.
  Ecke eckeBei(Offset ort) => ecken.values.reduce((a, b) => (a.ort - ort).distance <= (b.ort - ort).distance ? a : b);
}

/// Eine Richtung als Strich, ohne Pfeil: 0 bis unter 180 Grad, 0 ist Nord und Süd, 90 Ost und West.
double richtung(Offset von, Offset nach) => _halb(math.atan2(nach.dx - von.dx, von.dy - nach.dy) * 180 / math.pi);

double _halb(double grad) => (grad % 180 + 180) % 180;

/// So weit liegen zwei Striche auseinander, höchstens 90 Grad.
double abstand(double a, double b) {
  final d = _halb(a - b);
  return d > 90 ? 180 - d : d;
}

/// So weit dreht man von [a] nach [b], mit Vorzeichen.
double drehung(double a, double b) {
  final d = _halb(b - a);
  return d > 90 ? d - 180 : d;
}

/// Wo sich zwei Striche kreuzen; `null`, wenn sie fast gleich laufen.
Offset? kreuzung(Offset a, double wa, Offset b, double wb) {
  if (abstand(wa, wb) < 4) return null;
  final ra = Offset(math.sin(wa * math.pi / 180), -math.cos(wa * math.pi / 180)), rb = Offset(math.sin(wb * math.pi / 180), -math.cos(wb * math.pi / 180));
  final n = ra.dx * rb.dy - ra.dy * rb.dx, d = b - a;
  return a + ra * ((d.dx * rb.dy - d.dy * rb.dx) / n);
}

/// So weit liegt ein Ort neben dem Strich durch [a].
double daneben(Offset a, double w, Offset ort) {
  final d = ort - a;
  return (d.dx * math.cos(w * math.pi / 180) + d.dy * math.sin(w * math.pi / 180)).abs();
}
