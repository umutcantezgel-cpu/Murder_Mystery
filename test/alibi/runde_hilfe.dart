import 'package:mordakte/alibi/gemeinsam/tisch.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';

/// Jemand am Tisch mit dem falschen Alibi, ohne Oberfläche: spielt nach den Regeln mit und kennt immer den neuesten Stand.
class Alibigast {
  Alibigast(this.runde, this.vorrat);
  final Ermittlungsrunde runde;
  final Alibivorrat vorrat;
  late Alibitisch tisch;
  late Zugfolge folge;
  int _da = 0;

  String get id => runde.ich;
  int get platz => tisch.platz(id)!;

  void setzDich() {
    tisch = Alibitisch(vorrat: vorrat);
    _da = 0;
    folge = runde.verhandle(darf: (z) {
      _hole();
      return tisch.darf(z);
    })
      ..addListener(_hole);
    runde.tut(RundenKapitel.alibi);
  }

  void _hole() {
    folge.zuege.skip(_da).forEach(tisch.wende);
    _da = folge.laenge;
  }

  void ziehe(String was, [Object? mit]) => folge.bestehe([was, tisch.schritt, ?mit]);
}
