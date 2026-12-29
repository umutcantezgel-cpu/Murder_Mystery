import 'dart:convert';
import 'dart:ui' show Offset;

import 'package:shared_preferences/shared_preferences.dart';

import 'spiel.dart';

/// Wer zuletzt mitgespielt hat und was schon dran war. Liegt als eine Angabe im Spielstand (`MetaStore.alibi`).
class Alibistand {
  Alibistand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static List<(String, String)> _reihe(Object? j) => [
    if (j case final List l)
      for (final p in l)
        if (p case [final String gast, final String name]) (gast, name),
  ];

  /// Gesicht und Name.
  List<(String, String)> get leute => _reihe(_j['leute']);

  /// Wer am Tisch saß, als [spiel] zuletzt begann. Ein unterbrochener Abend geht mit denselben Leuten weiter, auch wenn
  /// inzwischen in anderer Runde etwas anderes gespielt wurde.
  List<(String, String)> tischVon(String spiel) => switch (_j['tische']) { final Map m when m[spiel] != null => _reihe(m[spiel]), _ => leute };
  int get runden => _j['runden'] as int? ?? 3;
  Set<Rundenart> get arten => {
    if (_j['arten'] case final List l)
      for (final a in Rundenart.values)
        if (l.contains(a.name)) a,
  };
  List<String> get gehabt => [if (_j['gehabt'] case final List l) ...l.whereType<String>()];

  /// An so vielen Tagen wurde bis zum Schluss gespielt.
  Set<String> get tage => {if (_j['tage'] case final List l) ...l.whereType<String>()};
  int get spiele => _j['spiele'] as int? ?? 0;

  /// Drei Sterne für jeden Tag, an dem ein Spiel bis zum Ende ging.
  int get sterne => tage.length * 3;

  void merkeTisch(List<(String, String)> leute, int runden, Set<Rundenart> arten, {String? spiel}) => _sichern?.call({
    ..._j,
    'leute': [for (final (g, n) in leute) [g, n]],
    if (spiel != null) 'tische': {...?_j['tische'] as Map?, spiel: [for (final (g, n) in leute) [g, n]]},
    'runden': runden,
    'arten': [for (final a in arten) a.name],
  });

  void merkeGehabt(Iterable<String> was) => _sichern?.call({..._j, 'gehabt': [...was]});

  void merkeEnde(String tag) => _sichern?.call({..._j, 'spiele': spiele + 1, 'tage': [...{...tage, tag}]});
}

/// Eine fertige Skizze mit allen, die daran gezeichnet haben.
class Skizzenblattstand {
  const Skizzenblattstand({required this.motiv, required this.leute, required this.falsch, required this.striche});

  final String motiv;

  /// Gesicht und Name.
  final List<(String, String)> leute;
  final int falsch;
  final List<Strich> striche;

  Map<String, Object?> _schreibe() => {
    'motiv': motiv,
    'leute': [for (final (g, n) in leute) [g, n]],
    'falsch': falsch,
    'striche': [for (final s in striche) [s.wer, packe(s.punkte)]],
  };

  static Skizzenblattstand? _lies(Object? j) {
    if (j case {'motiv': final String motiv, 'leute': final List leute, 'falsch': final int falsch, 'striche': final List striche}) {
      return Skizzenblattstand(
        motiv: motiv,
        leute: [for (final p in leute) if (p case [final String g, final String n]) (g, n)],
        falsch: falsch,
        striche: [for (final s in striche) if (s case [final int wer, final String p]) (wer: wer, punkte: entpacke(p))],
      );
    }
    return null;
  }
}

/// Vier Zeichen je Punkt: Tausendstel des Blatts, zur Basis sechsunddreißig.
String packe(List<Offset> punkte) {
  String zahl(double x) => (x * 1000).round().clamp(0, 1295).toRadixString(36).padLeft(2, '0');
  return [for (final p in punkte) '${zahl(p.dx)}${zahl(p.dy)}'].join();
}

List<Offset> entpacke(String s) => [
  for (var i = 0; i + 4 <= s.length; i += 4) Offset(int.parse(s.substring(i, i + 2), radix: 36) / 1000, int.parse(s.substring(i + 2, i + 4), radix: 36) / 1000),
];

/// Das Skizzenbuch: die letzten gemeinsamen Bilder. Es bleibt auf diesem Gerät.
abstract final class Skizzenbuch {
  static const _fach = 'mordakte.alibibild.buch', seiten = 24;

  static Future<List<Skizzenblattstand>> lies() async {
    final text = (await SharedPreferences.getInstance()).getString(_fach);
    if (text == null) return [];
    return [for (final j in jsonDecode(text) as List) ?Skizzenblattstand._lies(j)];
  }

  static Future<void> klebeEin(Skizzenblattstand blatt) async {
    final alle = [blatt, ...await lies()];
    await (await SharedPreferences.getInstance()).setString(_fach, jsonEncode([for (final b in alle.take(seiten)) b._schreibe()]));
  }
}

/// Lässt weg, was man auf dem Blatt nicht sieht: Punkte, die fast auf der Linie zwischen ihren Nachbarn liegen.
List<Offset> glaette(List<Offset> punkte, [double abweichung = 0.0025]) {
  if (punkte.length < 3) return punkte;
  final a = punkte.first, strecke = punkte.last - a, q = strecke.distanceSquared;
  var weit = 0.0, wo = 0;
  for (var i = 1; i < punkte.length - 1; i++) {
    final p = punkte[i] - a, t = q == 0 ? 0.0 : ((p.dx * strecke.dx + p.dy * strecke.dy) / q).clamp(0.0, 1.0);
    final d = (p - strecke * t).distance;
    if (d > weit) (weit, wo) = (d, i);
  }
  if (weit <= abweichung) return [a, punkte.last];
  return [...glaette(punkte.sublist(0, wo + 1), abweichung), ...glaette(punkte.sublist(wo), abweichung).skip(1)];
}
