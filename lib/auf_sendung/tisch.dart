import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../klang/fuehlbar.dart';
import '../klang/klang.dart';

/// Wie man ein Ding zum Klingen bringt.
enum Dingart {
  /// Ein Griff, ein Klang.
  tipp,

  /// Läuft nach jedem Griff ein paar Sekunden weiter und wird dabei schwächer. Festhalten macht es still.
  lauf,

  /// Klingt, solange man drückt.
  druck,
}

/// Was der Tisch meldet.
enum Griffart { griff, an, los, still }

typedef Griff = ({String ding, Griffart art, int ms});

/// Etwas, das auf dem Band zu hören ist. Es klingt beim Abspielen wie in der Sendung, auch an einem anderen Gerät.
sealed class Ton {
  const Ton();

  void spiel(Tisch tisch);
}

/// Ein Griff nach [ding], in einer seiner Fassungen.
class Griffton extends Ton {
  const Griffton(this.ding, this.fassung);
  final String ding;
  final int fassung;

  @override
  void spiel(Tisch tisch) => Klang.instanz.bandKlang(Dinge.dateien(ding)[fassung], laut: Dinge.laut(ding), lage: tisch.lage(ding));
}

/// Was ab jetzt läuft und wie: Kraft in Zwanzigsteln, Höhe (nur bei der Säge) in Fünfzigsteln.
class Laufton extends Ton {
  const Laufton(this.stand);
  final Map<String, (int kraft, int hoehe)> stand;

  @override
  void spiel(Tisch tisch) => Klang.instanz.dauertoene({for (final MapEntry(key: id, value: (kraft, hoehe)) in stand.entries) Dinge.schleife(id): Dinge.lauf(id, kraft / 20, hoehe / 50)});
}

/// Leni lacht.
class Lachton extends Ton {
  const Lachton(this.fassung, {this.laut = false});
  final int fassung;
  final bool laut;

  @override
  void spiel(Tisch tisch) => Klang.instanz.bandKlang('eigen_kicher$fassung', lage: 0.75, laut: laut ? 1.3 : 1);
}

/// Musik ([name] wie in [Einspiel]) oder die Handtasche.
class Einspielton extends Ton {
  const Einspielton(this.name);
  final String name;

  @override
  void spiel(Tisch tisch) => name == 'handtasche' ? Klang.instanz.bandKlang('tisch_tasche', lage: 0.8, laut: 1.3) : Klang.instanz.stich('stich_$name', weichen: 0);
}

/// Alles, was auf dem Tisch liegen kann, und wie es klingt.
abstract final class Dinge {
  static const _tipp = {
    'kokos': ('tisch_kokos', 4),
    'blech': ('tisch_blech', 3),
    'sellerie': ('tisch_sellerie', 3),
    'handschuh': ('tisch_handschuh', 3),
    'staerke': ('schritt_schnee', 5),
    'herr': ('gang_leder', 4),
    'dame': ('gang_absatz', 4),
    'stock': ('tisch_stock', 3),
    'knoechel': ('tisch_knoechel', 4),
    'tuer': ('tuer_quietsch', 2),
    'kuebel': ('tisch_kuebel', 3),
    'lineal': ('tisch_lineal', 2),
    'kette': ('tisch_kette', 3),
    'ballon': ('tisch_ballon', 3),
    'besteck': ('tisch_besteck', 3),
    'wanne': ('tisch_wanne', 3),
    'hupe': ('tisch_hupe', 2),
    'korken': ('ding_korken', 1),
    'schluessel': ('eigen_schluessel', 2),
    'glocke': ('tisch_glocke', 2),
  };
  static const _lauf = {'erbsen', 'kurbel', 'zello', 'bretter', 'muehle', 'wecker'};
  static const _druck = {'telefon', 'saege'};

  /// Schritte sind leise, Schüsse nicht.
  static const _laut = {'herr': 1.25, 'dame': 1.2, 'stock': 1.15, 'staerke': 1.15, 'schluessel': 1.3, 'lineal': 1.1};

  static List<String> get alle => [..._tipp.keys, ..._lauf, ..._druck];

  static Dingart art(String id) => _lauf.contains(id) ? Dingart.lauf : (_druck.contains(id) ? Dingart.druck : Dingart.tipp);

  static String schleife(String id) => 'quelle_tisch_$id';

  static List<String> dateien(String id) => switch (_tipp[id]) {
        (final name, final n) => [for (var i = 1; i <= n; i++) n == 1 ? name : '$name$i'],
        null => [schleife(id)],
      };

  static double laut(String id) => _laut[id] ?? 1;

  /// Wie eine Schleife bei der Kraft [r] (0..1) klingt; [hoehe] zählt nur bei der Säge.
  static ({double laut, double tonhoehe}) lauf(String id, double r, double hoehe) => switch (id) {
        'kurbel' => (laut: 0.35 + 0.65 * r, tonhoehe: 0.72 + 0.5 * r),
        'muehle' => (laut: 0.5 + 0.5 * r, tonhoehe: 0.66 + 0.44 * r),
        'bretter' => (laut: 0.45 + 0.55 * r, tonhoehe: 0.7 + 0.36 * r),
        'wecker' => (laut: 0.7 + 0.3 * r, tonhoehe: 1),
        'saege' => (laut: 0.9, tonhoehe: hoehe),
        'telefon' => (laut: 0.9, tonhoehe: 1),
        _ => (laut: 0.35 + 0.65 * math.sqrt(r), tonhoehe: 0.94 + 0.08 * r),
      };

  /// So lange klingt ein Griff nach, bis jemand etwas dazu sagt.
  static int nachMs(String id) => switch (id) {
        'blech' => 1300,
        'kuebel' => 1000,
        'tuer' => 900,
        'glocke' || 'lineal' || 'wanne' => 800,
        _ => 420,
      };
}

/// Der Tisch: Was man anfasst, klingt sofort. Er weiß nichts vom Manuskript und meldet nur, was geschah.
class Tisch {
  Tisch(this.dinge, {required this.jetzt, this.stumm = false}) {
    for (final d in dinge) {
      kraft[d] = ValueNotifier(0);
      griffe[d] = ValueNotifier(0);
    }
  }

  final List<String> dinge;

  /// Die Uhr der Sendung in Millisekunden.
  final int Function() jetzt;

  void Function(Griff)? melde;

  /// Der Tisch steht bei jemand anderem im Zimmer: Hier rührt sich nur das Bild.
  final bool stumm;

  /// Hört jede Hand mit, für die Geräte der anderen: 0 hinunter, 1 hinauf, 2 still, 3 geklopft, 4 gezogen auf `y`.
  void Function(String id, int was, double y)? zeuge;

  /// Schreibt mit, was klingt, für den Mitschnitt.
  void Function(Ton)? schreibe;

  /// Wie sehr etwas gerade läuft (0..1). Bei gedrückten Dingen 1, solange die Hand darauf liegt.
  final Map<String, ValueNotifier<double>> kraft = {};

  /// Zählt jeden Griff, damit das Bild sich rührt.
  final Map<String, ValueNotifier<int>> griffe = {};

  final Map<String, int> _unten = {};
  final Map<String, int> _fassung = {};
  double _hoehe = 1;
  Timer? _takt;
  int _zuletzt = 0;

  /// Sekunden, bis etwas von selbst ausläuft.
  static const laeuftAus = 7.5;
  static const _halten = 340;

  Future<void> laden() async => stumm ? null : Klang.instanz.bandLaden([for (final d in dinge) ...Dinge.dateien(d), 'eigen_kicher1', 'eigen_kicher2', 'tisch_licht', 'tisch_tasche']);

  bool laeuft(String id) => (kraft[id]?.value ?? 0) > 0.02;

  /// Links auf dem Tisch ist auch links im Kopfhörer.
  double lage(String id) => dinge.length < 2 ? 0 : 0.7 * (2 * dinge.indexOf(id) / (dinge.length - 1) - 1);

  void _spiel(Ton ton) {
    if (stumm) return;
    ton.spiel(this);
    schreibe?.call(ton);
  }

  /// Rührt den Tisch so, wie [ton] auf dem Band klingt, ohne selbst zu klingen.
  void zeige(Ton ton) {
    switch (ton) {
      case Griffton(:final ding):
        griffe[ding]?.value++;
      case Laufton(:final stand):
        for (final id in dinge) {
          final soll = (stand[id]?.$1 ?? 0) / 20, k = kraft[id]!;
          if (k.value == 0 && soll > 0) griffe[id]!.value++;
          k.value = soll;
        }
      case Lachton() || Einspielton():
        break;
    }
  }

  /// Die Hand geht hinunter.
  void nieder(String id) {
    final k = kraft[id];
    if (k == null || _unten.containsKey(id)) return;
    _unten[id] = jetzt();
    griffe[id]!.value++;
    zeuge?.call(id, 0, 0);
    switch (Dinge.art(id)) {
      case Dingart.tipp:
        _klopf(id);
        melde?.call((ding: id, art: Griffart.griff, ms: jetzt()));
      case Dingart.lauf:
        k.value = math.min(1, math.max(0.35, k.value + 0.45));
        _stelle();
        melde?.call((ding: id, art: Griffart.an, ms: jetzt()));
        _los();
      case Dingart.druck:
        _hoehe = 1;
        k.value = 1;
        _stelle();
        melde?.call((ding: id, art: Griffart.an, ms: jetzt()));
    }
  }

  /// Ein einzelner Klang, ohne dass es als Griff zählt. [vor]: nur im Kopfhörer, leiser und nicht auf dem Band.
  void klopf(String id, {bool vor = false}) {
    zeuge?.call(id, 3, 0);
    _klopf(id, vor: vor);
  }

  void _klopf(String id, {bool vor = false}) {
    final d = Dinge.dateien(id), n = _fassung[id] = ((_fassung[id] ?? -1) + 1) % d.length;
    if (vor) {
      if (!stumm) Klang.instanz.bandKlang(d[n], laut: Dinge.laut(id) * 0.7, lage: lage(id));
      return;
    }
    _spiel(Griffton(id, n));
    fuehle('knopf');
  }

  /// Die Hand geht hoch.
  void auf(String id) {
    final ab = _unten.remove(id);
    if (ab == null) return;
    zeuge?.call(id, 1, 0);
    if (Dinge.art(id) == Dingart.druck) {
      kraft[id]!.value = 0;
      _stelle();
      melde?.call((ding: id, art: Griffart.los, ms: jetzt()));
    }
  }

  /// Die Hand wandert, solange sie drückt: Bei der Säge ist oben hoch. [y] in Dinghöhen.
  void zieh(String id, double y) {
    if (!_unten.containsKey(id) || id != 'saege') return;
    zeuge?.call(id, 4, y);
    _hoehe = math.pow(2, (-y).clamp(-0.6, 0.8)).toDouble();
    _stelle();
  }

  /// Für Tasten am Bildschirmleser und am Gamepad: ein Griff ohne Festhalten.
  void tippe(String id, {bool aus = false, int ms = 900}) {
    if (aus) return still(id);
    nieder(id);
    if (Dinge.art(id) == Dingart.druck) {
      Timer(Duration(milliseconds: ms), () => auf(id));
    } else {
      auf(id);
    }
  }

  void still(String id) {
    if (!laeuft(id)) return;
    zeuge?.call(id, 2, 0);
    kraft[id]!.value = 0;
    _stelle();
    melde?.call((ding: id, art: Griffart.still, ms: jetzt()));
  }

  /// Wie oft der ganze Tisch schon zur Ruhe kam; an anderen Geräten soll es genauso oft geschehen.
  int ruhe = 0;

  void allesStill() {
    ruhe++;
    _unten.clear();
    for (final k in kraft.values) {
      k.value = 0;
    }
    _takt?.cancel();
    _takt = null;
    _stelle();
  }

  void _los() {
    if (_takt != null) return;
    _zuletzt = jetzt();
    _takt = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  void _tick() {
    final j = jetzt(), dt = (j - _zuletzt) / 1000;
    _zuletzt = j;
    for (final MapEntry(key: id, value: ab) in {..._unten}.entries) {
      if (Dinge.art(id) == Dingart.lauf && j - ab >= _halten && laeuft(id)) still(id);
    }
    var noch = false;
    for (final id in dinge) {
      if (Dinge.art(id) != Dingart.lauf || kraft[id]!.value == 0) continue;
      kraft[id]!.value = math.max(0, kraft[id]!.value - dt / laeuftAus);
      noch = true;
    }
    _stelle();
    if (!noch && _unten.isEmpty) {
      _takt?.cancel();
      _takt = null;
    }
  }

  Map<String, (int, int)> _stand = const {};

  void _stelle() {
    final neu = <String, (int, int)>{};
    for (final id in dinge) {
      final k = kraft[id]!.value;
      if (k <= 0.02 || Dinge.art(id) == Dingart.tipp) continue;
      // Gerundet, damit der Mitschnitt nicht jeden Hauch festhält.
      neu[id] = ((k * 20).ceil(), id == 'saege' ? (_hoehe * 50).round() : 50);
    }
    if (mapEquals(neu, _stand)) return;
    _stand = neu;
    _spiel(Laufton(neu));
  }

  /// Mit [klang] gehen auch die geladenen Klänge; beim Umräumen bleiben sie.
  void dispose({bool klang = true}) {
    melde = null;
    schreibe = null;
    zeuge = null;
    allesStill();
    if (klang && !stumm) Klang.instanz.bandWeg();
    for (final n in [...kraft.values, ...griffe.values]) {
      n.dispose();
    }
  }
}
