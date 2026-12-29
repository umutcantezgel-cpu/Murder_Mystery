import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../app/einmal.dart';
import 'abend.dart';
import 'film.dart';
import 'noten.dart';
import 'reste.dart';
import 'saal.dart';

/// Alles, was im Lichtspielhaus auf dem Programm steht. Texte in `content/stummfilm/`.
class Kinoprogramm {
  Kinoprogramm(this.worte, this.blaetter, this.abende, this.kiste, [this.drehtage = const []]);
  final Kinoworte worte;
  final Map<String, Blatt> blaetter;
  final List<Abend> abende;
  final Restekiste kiste;

  /// Die zwölf Vormittage, an denen Vilma ihren eigenen Film dreht (`dreh01.txt` bis `dreh12.txt`).
  final List<Abend> drehtage;

  /// Der Restefilm [samen] aus dem, was bis zum Abend [bis] gelaufen ist.
  Restefilm reste({required int bis, required int samen}) => Restefilm(kiste, abende, blaetter, bis: bis, samen: samen);

  /// Die Premiere: aus jedem Drehtag vor dem letzten die Szene, die auf seinem Plakat ist, so wie sie gedreht wurde.
  /// [genommen] weiß, mit welchem Blatt (`null`: so, wie es im Drehbuch stand). Auf dem Pult liegen zwei falsche dabei.
  List<Szene> premiere(String? Function(int tag, int szene) genommen) => [
    for (final a in drehtage.take(anzahl - 1))
      () {
        final sz = a.plakat.$1, roh = a.film[sz], wahl = genommen(a.nr, sz);
        final id = roh.klappen.any((k) => k.blatt == wahl) ? wahl! : roh.klappen.firstWhere((k) => k.gut).blatt, blatt = blaetter[id]!;
        final z = math.Random(a.nr * 41 + 3), andere = [for (final b in blaetter.values) if (b.passt.intersection(blatt.passt).isEmpty) b.id]..shuffle(z);
        return roh.gedreht(id).umgeklebt(roh.karte, [id, ...andere.take(2)]..shuffle(z), will: {for (final t in blatt.passt) t: 3});
      }(),
  ];

  static const anzahl = 12;

  /// Was auf den Bildern steht, die aus dem Film geschnitten wurden.
  String get name => abende.map((a) => a.zeichen).join();

  static final _alles = Einmal<Kinoprogramm>();

  static Future<Kinoprogramm> laden([AssetBundle? bundle]) => _alles.hole(() async {
        final b = bundle ?? rootBundle;
        Future<String> hol(String n) => b.loadString('content/stummfilm/$n.txt');
        final texte = await Future.wait([hol('saal'), hol('noten'), hol('reste'), for (var i = 1; i <= anzahl; i++) hol('$i'.padLeft(2, '0')), for (var i = 1; i <= anzahl; i++) hol('dreh${'$i'.padLeft(2, '0')}')]);
        return aus(texte[0], texte[1], texte[2], texte.sublist(3, 3 + anzahl), texte.sublist(3 + anzahl));
      });

  static Kinoprogramm aus(String saal, String noten, String reste, List<String> abende, [List<String> drehtage = const []]) => Kinoprogramm(Kinoworte.lies(saal), leseBlaetter(noten), [for (final (i, t) in abende.indexed) Abend.lies(i + 1, t)], Restekiste.lies(reste), [for (final (i, t) in drehtage.indexed) Abend.lies(i + 1, t, dreh: true)]);
}
