import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/zugfolge.dart';
import '../klang/klang.dart';
import '../rueckwaerts/klaenge.dart';
import '../rueckwaerts/nacht.dart';
import '../rueckwaerts/schicht.dart';
import '../rueckwaerts/vorrat.dart';
import 'tisch.dart';
import 'vorrat.dart';

/// Hält zusammen, was an einer [Handstelle] geschieht, solange das Kapitel offen ist: die Züge, den eigenen Posten und,
/// wenn man allein ermittelt, jemanden aus dem Kapitel am anderen Ende.
class Vierhaendig extends ChangeNotifier {
  Vierhaendig({required this.stelle, required this.vorrat, required this.saat, required this.lookVon, required this.onFertig, this.runde, this.helfer}) {
    if (runde case final r?) {
      _folge = r.nebenbei(
        darf: (z) {
          _hole();
          return tisch.darf(z);
        },
      )..addListener(_neu);
      r.hoereWinke(_wink);
    }
  }

  final Handstelle stelle;
  final Nachtvorrat vorrat;
  final int saat;
  final Ermittlungsrunde? runde;

  /// Name dessen, der allein mit anpackt; wird erst gefragt, wenn es so weit ist.
  final String? Function()? helfer;
  final LookDef Function(String id) lookVon;

  /// Einmal, sobald die Seite offen liegt und alles darunter steht.
  final void Function(int? antwort) onFertig;

  late Handtisch tisch = _neuerTisch();
  Handtisch _neuerTisch() => Handtisch(stelle, saat, vorrat.gespraech);
  Zugfolge? _folge;
  int _pos = 0, _fassung = 0;
  bool _gemeldet = false, _weg = false;

  Schicht? schicht;

  /// Das Zimmer ist geschafft und auf der eigenen Bühne auch gefeiert.
  bool gefeiert = false;

  String get ich => runde?.ich ?? 'ich';
  int? get platz => tisch.platz(ich);
  bool get dabei => platz != null;

  /// Die andere Person, wenn sie das Kapitel verlassen hat.
  String? get fort {
    final r = runde;
    if (r == null || !dabei || tisch.phase != Handphase.spiel) return null;
    return [for (final (id, name) in tisch.leute) if (id != ich && !r.imKapitel.any((m) => m.id == id)) name].firstOrNull;
  }

  /// Hat jemand anderes gerufen, und wartet er noch?
  String? get ruf => tisch.phase == Handphase.gerufen && !dabei ? tisch.leute.first.$2 : null;

  void _hole() {
    final z = _folge;
    if (z == null) return;
    if (_fassung != z.fassung) {
      _fassung = z.fassung;
      tisch = _neuerTisch();
      _pos = 0;
    }
    z.zuege.skip(_pos).forEach(tisch.wende);
    _pos = z.laenge;
  }

  void _zieh(List<Object?> was, {String? als}) {
    if (_folge case final z?) return z.bestehe(was);
    if (tisch.wende((von: als ?? ich, was: was))) _neu();
  }

  void rufe() {
    final r = runde;
    _zieh(['ruf', tisch.anlauf, r?.ichName ?? '']);
    if (r == null) _zieh(['komm', tisch.anlauf, helfer?.call() ?? ''], als: Nachttisch.oma);
  }

  void komme() => _zieh(['komm', tisch.anlauf, runde?.ichName ?? '']);
  void gehe() => _zieh(['geh', tisch.anlauf]);
  void bereit() => _zieh(['n', 'bereit', tisch.nacht!.schritt]);
  void hilfe() => _zieh(['n', 'hilfe', tisch.nacht!.schritt]);
  void wort(int i) => _zieh(['wort', i]);

  void _wink(String von, Object? was) {
    if (was case ['h', ...final rest]) {
      if (tisch.platz(von) case final p?) schicht?.wink(p, rest.cast<Object?>());
    }
  }

  void _klang(String name, double laut) => Klang.instanz.spiele(nachtklang(name), laut: laut);

  void _neu() {
    if (_weg) return;
    _hole();
    final n = tisch.nacht, p = platz;
    if (schicht case final s? when n != null && !identical(s.tisch(), n) || n == null) {
      _lasse();
      gefeiert = false;
    }
    if (schicht case final s?) {
      final vorher = s.geschafft;
      s.pruefe();
      if (!vorher && s.geschafft) _klang('geschafft', 0.9);
    }
    if (n != null && p != null && schicht == null && n.phase == Nachtphase.spiel) {
      final auftrag = vorrat.auftrag(n.plan);
      schicht = Schicht(
        vorrat: vorrat,
        tisch: () => n,
        platz: p,
        looks: [for (final (id, _) in tisch.leute) lookVon(id)],
        auftrag: auftrag,
        zieh: (platz, was) => _zieh(['n', ...was], als: tisch.leute[platz].$1),
        winke: (was) => runde?.winke(['h', ...was]),
        klang: _klang,
        akte: true,
      );
    }
    if (tisch.phase == Handphase.fertig && !_gemeldet) {
      _gemeldet = true;
      // Der letzte Zug kann mitten im Bild ankommen.
      scheduleMicrotask(() => _weg ? null : onFertig(tisch.antwort));
    }
    notifyListeners();
  }

  void feiere() {
    gefeiert = true;
    _lasse();
    notifyListeners();
  }

  void _lasse() {
    schicht?.dispose();
    schicht = null;
  }

  @override
  void dispose() {
    _weg = true;
    _lasse();
    runde?.hoereWeg(_wink);
    _folge
      ?..removeListener(_neu)
      ..dispose();
    super.dispose();
  }
}
