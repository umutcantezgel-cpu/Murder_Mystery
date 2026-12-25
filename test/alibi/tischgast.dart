import 'package:mordakte/alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';

/// Jemand an einem Partytisch, ohne Oberfläche: spielt nach den Regeln mit und kennt immer den neuesten Stand.
class Tischgast<T extends Tischregeln> {
  Tischgast(this.runde, this.spielId, this._neu);
  final Ermittlungsrunde runde;
  final String spielId;
  final T Function() _neu;
  late T tisch;
  late Zugfolge folge;
  int _da = 0;

  String get id => runde.ich;
  int get platz => tisch.platz(id)!;

  void setzDich() {
    tisch = _neu();
    _da = 0;
    folge = runde.verhandle(darf: (z) {
      _hole();
      return tisch.darf(z);
    })
      ..addListener(_hole);
    runde.tut(spielId);
  }

  void _hole() {
    folge.zuege.skip(_da).forEach(tisch.wende);
    _da = folge.laenge;
  }

  void ziehe(String was, [Object? mit, Object? dazu]) => folge.bestehe([was, tisch.schritt, ?mit, ?dazu]);
}
