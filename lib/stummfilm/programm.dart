import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../app/einmal.dart';
import 'abend.dart';
import 'noten.dart';
import 'reste.dart';
import 'saal.dart';

/// Alles, was im Lichtspielhaus auf dem Programm steht. Texte in `content/stummfilm/`.
class Kinoprogramm {
  Kinoprogramm(this.worte, this.blaetter, this.abende, this.kiste);
  final Kinoworte worte;
  final Map<String, Blatt> blaetter;
  final List<Abend> abende;
  final Restekiste kiste;

  /// Der Restefilm [samen] aus dem, was bis zum Abend [bis] gelaufen ist.
  Restefilm reste({required int bis, required int samen}) => Restefilm(kiste, abende, blaetter, bis: bis, samen: samen);

  static const anzahl = 12;

  /// Was auf den Bildern steht, die aus dem Film geschnitten wurden.
  String get name => abende.map((a) => a.zeichen).join();

  static final _alles = Einmal<Kinoprogramm>();

  static Future<Kinoprogramm> laden([AssetBundle? bundle]) => _alles.hole(() async {
        final b = bundle ?? rootBundle;
        Future<String> hol(String n) => b.loadString('content/stummfilm/$n.txt');
        final texte = await Future.wait([hol('saal'), hol('noten'), hol('reste'), for (var i = 1; i <= anzahl; i++) hol('$i'.padLeft(2, '0'))]);
        return aus(texte[0], texte[1], texte[2], texte.sublist(3));
      });

  static Kinoprogramm aus(String saal, String noten, String reste, List<String> abende) => Kinoprogramm(Kinoworte.lies(saal), leseBlaetter(noten), [for (final (i, t) in abende.indexed) Abend.lies(i + 1, t)], Restekiste.lies(reste));
}
