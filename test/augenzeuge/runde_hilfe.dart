import 'package:mordakte/augenzeuge/gemeinsam/tisch.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';

/// Jemand am Bahnübergang, ohne Oberfläche: spielt nach den Regeln mit und kennt immer den neuesten Stand.
class Zeugengast {
  Zeugengast(this.runde, this.vorrat);
  final Ermittlungsrunde runde;
  final Zeugenvorrat vorrat;
  late Zeugentisch tisch;
  late Zugfolge folge;
  int _da = 0;

  String get id => runde.ich;

  void setzDich() {
    tisch = Zeugentisch(vorrat: vorrat);
    _da = 0;
    folge = runde.verhandle(darf: (z) {
      _hole();
      return tisch.darf(z);
    })
      ..addListener(_hole);
    runde.tut(RundenKapitel.augenzeuge);
  }

  void _hole() {
    folge.zuege.skip(_da).forEach(tisch.wende);
    _da = folge.laenge;
  }

  void ziehe(String was, [Object? mit]) => folge.bestehe([was, tisch.schritt, ?mit]);
}
