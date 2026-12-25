import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'werk.dart';
import 'werke/ahnen.dart';
import 'werke/glocke.dart';
import 'werke/hebel.dart';
import 'werke/kommode.dart';
import 'werke/maus.dart';
import 'werke/mosaik.dart';
import 'werke/papagei.dart';
import 'werke/rohrpost.dart';
import 'werke/schnuere.dart';
import 'werke/spieluhr.dart';
import 'werke/wetterhaus.dart';
import 'werke/zeichen.dart';

/// Wilhelmines Handbuch. Jede [auflage] hat andere Regeln, dieselbe Auflage überall dieselben.
class Handbuch {
  Handbuch(this.auflage);
  final int auflage;

  Rng _los(Werk w) => Rng(Rng.hashString('unruh-$auflage-${w.name}'));

  late final schnuere = Schnurbuch(_los(Werk.schnuere));
  late final zeichen = Zeichenbuch(_los(Werk.zeichen));
  late final papagei = Papageienbuch(_los(Werk.papagei));
  late final glocke = Glockenbuch(_los(Werk.glocke));
  late final maus = Mausebuch(_los(Werk.maus));
  late final ahnen = Ahnenbuch(_los(Werk.ahnen));
  late final kommode = Kommodenbuch(_los(Werk.kommode));
  late final brett = Schluesselbrett(_los(Werk.rohrpost));
  late final mosaik = Musterbuch(_los(Werk.mosaik));
  late final hebel = Hebelbuch(_los(Werk.hebel));
  late final lieder = Liederbuch(_los(Werk.spieluhr));
  late final wetter = Wetterbuch(_los(Werk.wetterhaus));

  /// Ein Fach für den Schrank. [stufe] von 1 bis 4 sagt, wie knifflig es wird.
  Fach fach(Werk w, Aussen aussen, Rng r, int stufe) => switch (w) {
    Werk.schnuere => Schnurfach(schnuere, aussen, r, stufe),
    Werk.zeichen => Zeichenfach(zeichen, r),
    Werk.papagei => Papageienfach(papagei, r, stufe.clamp(1, 3)),
    Werk.glocke => Glockenfach(glocke, aussen, r),
    Werk.maus => Mausefach(maus, r, stufe),
    Werk.ahnen => Ahnenfach(ahnen, r),
    Werk.kommode => Kommodenfach(kommode, r, stufe < 3 ? 3 : 4),
    Werk.rohrpost => Rohrpostfach(brett, r),
    Werk.mosaik => Mosaikfach(mosaik, r),
    Werk.hebel => Hebelfach(hebel, r),
    Werk.spieluhr => Spieluhrfach(lieder, r),
    Werk.wetterhaus => Wetterfach(wetter, r),
  };
}
