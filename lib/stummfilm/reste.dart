import 'dart:math' as math;

import '../ohrenzeuge/band.dart' show Satz;
import 'film.dart';
import 'noten.dart' show Blatt, satz;
import 'abend.dart';

/// Woraus die Restefilme bestehen: Titel, Zwischentitel und wie Leute und Orte darin heißen (`content/stummfilm/reste.txt`).
class Restekiste {
  Restekiste._(this._leute, this._orte, this._saetze);
  final Map<String, Satz> _leute, _orte;
  final Map<String, List<Satz>> _saetze;

  static const teile = ['titel', 'anfang', 'mitte', 'finale', 'ende'];

  List<Satz> saetze(String teil) => _saetze[teil]!;
  bool kennt(String puppe) => _leute.containsKey(puppe);
  Satz? ort(String kulisse) => _orte[kulisse];

  static Restekiste lies(String text) {
    final leute = <String, Satz>{}, orte = <String, Satz>{}, saetze = {for (final t in teile) t: <Satz>[]};
    for (final roh in text.split('\n')) {
      final z = roh.trim();
      if (z.isEmpty || z.startsWith('//')) continue;
      final i = z.indexOf(' '), art = z.substring(0, i), rest = z.substring(i + 1);
      if (art == 'wer' || art == 'wo') {
        final j = rest.indexOf(' ');
        (art == 'wer' ? leute : orte)[rest.substring(0, j)] = satz(rest.substring(j + 1));
      } else {
        (saetze[art] ?? (throw FormatException('reste.txt: $z'))).add(satz(rest));
      }
    }
    return Restekiste._(leute, orte, saetze);
  }

  /// Eine Tafel für [s], als stünde sie an dieser Stelle in einem Restefilm.
  Satz tafel(String teil, Szene s, math.Random z) => _fuelle(saetze(teil)[z.nextInt(saetze(teil).length)], _held(s), ort(s.kulisse) ?? Satz.leer);

  static String _gross(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Satz _fuelle(Satz s, Satz wer, Satz wo) {
    String eins(String t, String wer, String wo) => t.replaceAll('{wer}', wer).replaceAll('{Wer}', _gross(wer)).replaceAll('{wo}', wo).replaceAll('{Wo}', _gross(wo));
    return Satz(eins(s.de, wer.de, wo.de), eins(s.en, wer.en, wo.en));
  }

  /// Wer in einer Szene am meisten zu tun hat.
  Satz _held(Szene s) {
    final leute = [for (final d in s.leute) if (!d.ding && kennt(d.wer)) d]..sort((a, b) => b.aktionen.length - a.aktionen.length);
    return leute.isEmpty ? _leute.values.first : _leute[leute.first.wer]!;
  }
}

/// Ein Film aus dem, was beim Kleben übrig blieb: drei Szenen, die nicht zusammengehören, neue
/// Tafeln dazwischen und andere Blätter auf dem Pult. Derselbe [samen] gibt denselben Film.
class Restefilm {
  Restefilm._(this.samen, this.titel, this.ende, this.szenen, this.herkunft);

  final int samen;
  final Satz titel, ende;
  final List<Szene> szenen;

  /// Abend und Szene, beides ab 0, für die Standbilder.
  final List<(int, int)> herkunft;

  /// Der Film des Tages, für alle derselbe, die gleich weit sind.
  static int samenFuer(DateTime tag) => tag.year * 10000 + tag.month * 100 + tag.day;

  /// Aus den Szenen der ersten [bis] Abende.
  factory Restefilm(Restekiste kiste, List<Abend> abende, Map<String, Blatt> blaetter, {required int bis, required int samen}) {
    final z = math.Random(samen * 31 + 7), da = [for (var a = 0; a < math.min(bis, abende.length); a++) for (var i = 0; i < abende[a].film.length; i++) (a, i)]..shuffle(z);
    // Drei verschiedene Orte, und lieber aus drei verschiedenen Abenden.
    final wahl = <(int, int)>[];
    for (final streng in const [2, 1, 0]) {
      for (final s in da) {
        if (wahl.length == 3) break;
        if (wahl.contains(s)) continue;
        final ort = abende[s.$1].film[s.$2].kulisse;
        if (streng > 0 && wahl.any((w) => abende[w.$1].film[w.$2].kulisse == ort)) continue;
        if (streng > 1 && wahl.any((w) => w.$1 == s.$1)) continue;
        wahl.add(s);
      }
    }
    Satz zieh(String teil) => kiste.saetze(teil)[z.nextInt(kiste.saetze(teil).length)];
    final alt = [for (final (a, i) in wahl) abende[a].film[i]];
    final szenen = <Szene>[];
    for (final (i, s) in alt.indexed) {
      // Ein Blatt, das sitzt, und zwei, die nur zufällig oben lagen.
      final alle = blaetter.keys.toList()..shuffle(z);
      final gut = alle.firstWhere((b) => s.passung(blaetter[b]!.passt) == 3, orElse: () => s.pult.first);
      final pult = [gut, ...alle.where((b) => b != gut).take(2)]..shuffle(z);
      szenen.add(s.umgeklebt(kiste._fuelle(zieh(const ['anfang', 'mitte', 'finale'][i]), kiste._held(s), kiste.ort(s.kulisse) ?? Satz.leer), pult));
    }
    return Restefilm._(samen, kiste._fuelle(zieh('titel'), kiste._held(alt.first), kiste.ort(alt.last.kulisse) ?? Satz.leer), zieh('ende'), szenen, wahl);
  }
}
