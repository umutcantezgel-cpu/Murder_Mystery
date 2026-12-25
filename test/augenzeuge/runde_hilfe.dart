import 'package:mordakte/augenzeuge/gemeinsam/tisch.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';

import '../alibi/tischgast.dart';

/// Jemand am Bahnübergang.
class Zeugengast extends Tischgast<Zeugentisch> {
  Zeugengast(Ermittlungsrunde runde, Zeugenvorrat vorrat) : super(runde, RundenKapitel.augenzeuge, () => Zeugentisch(vorrat: vorrat));
}
