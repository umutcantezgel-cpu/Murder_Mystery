import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../butler/pinsel.dart' show Gast;
import 'aufgabe.dart';
import 'werkstatt.dart';

/// Beide Posten einer Aufgabe in einem Gerät. Am zweiten sitzt Oma Dietrich, mit einer Leitung dazwischen, die so träge
/// ist wie eine echte.
class Gespann {
  Gespann({
    required this.aufgabe,
    required this.rolle,
    required this.onTu,
    required this.onSag,
    required this.onRuf,
    required this.onKlang,
    required List<LookDef> look,
    required Gast wirt,
    this.verzug = 0.12,
    this.onEigenerRuf,
    this.stumm = const {},
    bool akte = false,
  }) {
    posten = bauePosten(
      aufgabe,
      rolle,
      Funk(
        tu: (was) => onTu(rolle, was),
        winke: (was) => _bald(() => ihrPosten.wink(was)),
        rufe: _rufe,
        klang: onKlang,
        sag: (_, _) {},
        look: look,
        wirt: wirt,
        akte: akte,
      ),
    );
    ihrPosten = bauePosten(
      aufgabe,
      1 - rolle,
      Funk(
        tu: (was) => onTu(1 - rolle, was),
        winke: (was) => _bald(() => posten.wink(was)),
        rufe: (r) => _bald(() {
          posten.gerufen(r);
          onRuf(r);
        }),
        klang: (_, _) {},
        sag: (satz, mit) => _bald(() => onSag(satz, mit)),
        look: look,
        wirt: wirt,
        akte: akte,
      ),
    );
    kopf = baueKopf(ihrPosten, aufgabe.saat);
  }

  final Aufgabe aufgabe;

  /// Wer der Mensch ist.
  final int rolle;
  final double verzug;
  final void Function(int rolle, List<Object?> was) onTu;
  final void Function(String satz, Map<String, String> mit) onSag;
  final void Function(String ruf) onRuf;
  final void Function(String name, double laut) onKlang;
  final void Function(String ruf)? onEigenerRuf;
  final Set<String> stumm;
  late final Posten posten, ihrPosten;
  late final Kopf kopf;

  final List<(double, void Function())> _unterwegs = [];
  double _t = 0;
  void _bald(void Function() was) => _unterwegs.add((_t + verzug, was));

  void _rufe(String ruf) {
    onEigenerRuf?.call(ruf);
    _bald(() {
      ihrPosten.gerufen(ruf);
      kopf.gerufen(ruf);
    });
  }

  void vergeht(double dt) {
    _t += dt;
    while (_unterwegs.isNotEmpty && _unterwegs.first.$1 <= _t) {
      _unterwegs.removeAt(0).$2();
    }
    posten.vergeht(dt);
    if (aufgabe.fertig) return;
    ihrPosten.vergeht(dt);
    kopf.vergeht(dt);
  }
}
