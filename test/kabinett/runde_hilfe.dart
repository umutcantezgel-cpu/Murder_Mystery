import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/kabinett/gemeinsam/tisch.dart';
import 'package:mordakte/kabinett/werkstatt.dart';

import '../alibi/tischgast.dart';

/// Jemand, der um die Wette knobelt.
class Wettgast extends Tischgast<Wetttisch> {
  Wettgast(Ermittlungsrunde runde, Werkstatt w) : super(runde, RundenKapitel.kabinett, () => Wetttisch(frische: w.frische));
}
