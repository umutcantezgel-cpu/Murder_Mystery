import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/mordakte_netz.dart';

import 'runde.dart';
import 'zugfolge.dart';

/// Jemand vor dem gemeinsamen Gerät.
typedef Reihumgast = ({String id, String name, LookDef look});

/// Alle an einem Gerät: Es geht reihum, und [ich] ist immer, wer es gerade in der Hand hat.
///
/// Die Seiten der Partyspiele merken davon fast nichts. Sie zeigen, was diese Person sehen darf, und melden deren Züge.
/// Wer als Nächstes dran ist und ob die anderen dabei wegschauen müssen, sagt das Spiel (`lib/bunterabend/reihum.dart`).
class Reihumrunde extends Ermittlungsrunde {
  Reihumrunde(this.gaeste, {required RundenKapitel spiel})
    : _dran = gaeste.first,
      super(GruppeAmTisch(ich: gaeste.first.id), name: gaeste.first.name, look: gaeste.first.look) {
    kapitel = spiel;
  }

  final List<Reihumgast> gaeste;
  Reihumgast _dran;

  @override
  bool get einGeraet => true;
  @override
  String get ich => _dran.id;
  @override
  String get ichName => _dran.name;
  @override
  LookDef get ichLook => _dran.look;

  @override
  List<Mitspieler> get mitspieler => [
    for (final g in gaeste)
      if (g.id != ich) wer(g.id)!,
  ];
  @override
  List<Mitspieler> get anwesend => mitspieler;
  @override
  List<Mitspieler> get imKapitel => mitspieler;

  late final Map<String, Mitspieler> _alle = {
    for (final g in gaeste)
      g.id: Mitspieler(g.id)
        ..name = g.name
        ..look = g.look
        ..da = true
        ..kapitel = kapitel!.id,
  };
  @override
  Mitspieler? wer(String id) => _alle[id];
  @override
  String nameVon(String id) => _alle[id]?.name ?? '';

  /// Das Gerät wandert zu [id].
  void gibWeiter(String id) {
    if (id == ich) return;
    _dran = gaeste.firstWhere((g) => g.id == id);
    notifyListeners();
  }

  @override
  Zugfolge verhandle({required bool Function(Zug z) darf, List<Zug> bisher = const []}) => Reihumfolge(this, darf: darf, bisher: bisher);
}

/// Die Züge aller Leute, eingetippt am selben Gerät.
class Reihumfolge extends Zugfolge {
  Reihumfolge(this.runde, {required super.darf, super.bisher}) : super(ich: '', sende: _niemandem, leitet: _immer);
  final Reihumrunde runde;

  static void _niemandem(Object? _) {}
  static bool _immer() => true;

  String? _fuer;
  @override
  String get ich => _fuer ?? runde.ich;

  /// Sagt, ob ein Zug für alle zugleich gilt, etwa das „Weiter“ unter einer Seite, die alle zusammen lesen.
  bool Function(List<Object?> was) fuerAlle = (_) => false;

  @override
  void bestehe(List<Object?> was) {
    final alle = fuerAlle(was) ? [for (final g in runde.gaeste) if (g.id != runde.ich) g.id] : const <String>[];
    super.bestehe(was);
    for (final id in alle) {
      _fuer = id;
      super.bestehe(was);
    }
    _fuer = null;
  }
}
