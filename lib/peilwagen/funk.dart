import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../klang/aufnahmen.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import 'fahrt.dart';
import 'nacht.dart';

/// Wann in einer Sendung welche Zeile kommt. Fertig gemischt liegt sie unter
/// `assets/klang/stimme/peilwagen/funk_<sender>.ogg` (`werkstatt/peil.py`) und läuft im Kreis.
class Funkzeiten {
  const Funkzeiten(this.dauer, this.ab, {this.hoerbar = false});

  /// In Sekunden.
  final double dauer;
  final List<double> ab;

  /// Gibt es die Aufnahme, oder nur den Text?
  final bool hoerbar;

  int zeileBei(double stelle) {
    var z = ab.length - 1;
    while (z > 0 && ab[z] > stelle) {
      z--;
    }
    return z;
  }

  static Map<String, dynamic>? _alle;
  static Future<void> laden() async {
    if (_alle != null) return;
    try {
      _alle = jsonDecode(await rootBundle.loadString('assets/klang/stimme/peilwagen.json')) as Map<String, dynamic>;
    } catch (_) {
      _alle = const {};
    }
  }

  /// Unter welchem Namen eine Sendung liegt. Die Küche heißt nach dem, was man hört:
  /// In einer Nacht ist es nur der Schluss davon.
  static String name(Sender s) => s.zeilen.length == 1 ? s.zeilen.single.klang ?? s.id : s.id;
  static String klang(Sender s) => 'funk_${name(s)}_${Aufnahmen.instanz.sprache}';

  /// Ohne passende Aufnahme läuft der Text in Lesezeit.
  static Funkzeiten zu(Sender s, {Sender? anderer}) {
    if (_alle?[name(s)]?[Aufnahmen.instanz.sprache] case {'dauer': final num d, 'zeiten': final List<dynamic> z} when z.length == s.zeilen.length) {
      return Funkzeiten(d.toDouble(), [for (final x in z) (x as num).toDouble()], hoerbar: true);
    }
    var t = 0.0;
    final ab = <double>[];
    for (final (i, z) in s.zeilen.indexed) {
      ab.add(t);
      final text = z.andere == null ? z.text.text : anderer!.zeilen[i].text.text;
      t += z.pause == null || z.andere != null ? Kapitelstimme.lesezeit(text).inMilliseconds / 1000 : z.pause!;
    }
    return Funkzeiten(math.max(t, 1), ab);
  }
}

/// Was im Kopfhörer ist: die Sender der Nacht, jeder so laut, wie der Rahmen steht, und das Rauschen.
class Funk {
  Funk(this.nacht) : zeiten = {for (final s in nacht.sender) s.id: Funkzeiten.zu(s, anderer: nacht.sender.where((x) => x != s).firstOrNull)};

  final Nacht nacht;
  final Map<String, Funkzeiten> zeiten;
  final Stopwatch _uhr = Stopwatch();

  void beginne() => _uhr
    ..reset()
    ..start();

  /// Welche Zeile dieses Senders gerade läuft, und wie weit sie ist (0 bis 1).
  (int zeile, double anteil) stelle(Sender s) {
    final z = zeiten[s.id]!, t = (_uhr.elapsedMilliseconds / 1000) % z.dauer, i = z.zeileBei(t);
    final ende = i + 1 < z.ab.length ? z.ab[i + 1] : z.dauer;
    return (i, ((t - z.ab[i]) / math.max(0.2, ende - z.ab[i])).clamp(0.0, 1.0));
  }

  /// Versinkt die Stimme gerade von selbst? Herr Kral sitzt im Riesenrad.
  double huelle(Sender s) {
    if (!s.zeilen.any((z) => z.klang == 'versinkt')) return 1;
    final (i, a) = stelle(s);
    if (s.zeilen[i].klang == 'versinkt') return math.max(0, 1 - 3 * math.min(a, 1 - a));
    return 1;
  }

  void stelleEin(Fahrt f) {
    final n = f.nadel, laut = f.nacht.sender.fold<double>(0, (l, s) => math.max(l, f.pegel(s)));
    Klang.instanz.dauertoene({
      for (final s in nacht.sender)
        if (zeiten[s.id]!.hoerbar) Funkzeiten.klang(s): (laut: math.pow(f.pegel(s), 1.25).toDouble(), tonhoehe: 1),
      'quelle_rauschen': (laut: (0.5 - 0.42 * laut).clamp(0.07, 0.5) + 0.25 * nacht.rauschen, tonhoehe: 1),
      if (f.pfiff > 0.02 && f.aufSendung) 'quelle_pfeifton': (laut: 0.55 * f.pfiff * n.clamp(0.4, 1), tonhoehe: f.pfiffhoehe.clamp(0.15, 2.2)),
    });
  }

  void still() => Klang.instanz.dauertoene();
}

/// Der Text, wie er durchs Rauschen kommt: Je leiser, desto mehr Buchstaben fehlen.
String verrauscht(String text, double pegel, int saat) {
  if (pegel > 0.62) return text;
  final z = math.Random(saat * 7919 + 17), fehlt = ((0.62 - pegel) / 0.52).clamp(0.0, 1.0) * 0.86;
  return [for (final b in text.split('')) b == ' ' || z.nextDouble() > fehlt ? b : '·'].join();
}
