import 'package:mordakte/alibi/gemeinsam/tisch.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';

import 'tischgast.dart';

/// Jemand am Tisch mit dem falschen Alibi.
class Alibigast extends Tischgast<Alibitisch> {
  Alibigast(Ermittlungsrunde runde, Alibivorrat vorrat) : super(runde, RundenKapitel.alibi, () => Alibitisch(vorrat: vorrat));
}
