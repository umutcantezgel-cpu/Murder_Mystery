import 'dart:async';

import 'package:flutter/material.dart';

import '../klang/fuehlbar.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'regie.dart';
import 'stueck.dart';
import 'tisch.dart';

typedef Json = Map<String, Object?>;

/// Jemand am Tisch und was vor ihm liegt.
typedef Sitz = ({String id, String name, List<String> dinge});

/// Wer am Tisch was macht. Sitzen alle an einem Gerät, ist [ich] leer; sonst steht dort, wer dieses Gerät hält.
class Sitzplan {
  const Sitzplan(this.sitze, {this.ich});

  Sitzplan.aus(List<Object?> j, {this.ich})
      : sitze = [
          for (final s in j)
            if (s case [final String id, final String name, final List<Object?> dinge]) (id: id, name: name, dinge: dinge.whereType<String>().toList()),
        ];

  /// Teilt den Tisch von [f] auf [leute] auf: Jeder hat ungefähr gleich viel zu tun.
  /// Mit [ab] beginnt ein anderer Platz, damit nicht jede Woche derselbe die Kokosnüsse hat.
  factory Sitzplan.fuer(Folge f, List<({String id, String name})> leute, {String? ich, int ab = 0}) {
    final mal = {for (final d in f.tisch) d: 0};
    for (final z in [...f.teil('sendung'), ...?f.schluesse[f.richtig]]) {
      if (z is Einsatzzeile && !z.vonAlleine && z.ding.isNotEmpty) mal[z.ding] = mal[z.ding]! + 1;
    }
    final last = List.filled(leute.length, 0), dinge = [for (final _ in leute) <String>[]];
    final reihe = [...f.tisch]..sort((a, b) => mal[b] != mal[a] ? mal[b]! - mal[a]! : f.tisch.indexOf(a) - f.tisch.indexOf(b));
    for (final d in reihe) {
      var wer = ab % leute.length;
      for (var j = 1; j < leute.length; j++) {
        final i = (ab + j) % leute.length;
        if (last[i] < last[wer] || last[i] == last[wer] && dinge[i].length < dinge[wer].length) wer = i;
      }
      dinge[wer].add(d);
      last[wer] += mal[d]!;
    }
    return Sitzplan([for (final (i, p) in leute.indexed) (id: p.id, name: p.name, dinge: dinge[i]..sort((a, b) => f.tisch.indexOf(a) - f.tisch.indexOf(b)))], ich: ich);
  }

  final List<Sitz> sitze;
  final String? ich;

  List<Object?> alsJson() => [for (final s in sitze) [s.id, s.name, s.dinge]];

  /// Der ganze Tisch, jeder Platz am Stück.
  List<String> get tisch => [for (final s in sitze) ...s.dinge];

  /// Die Nummer des Platzes, an dem [ding] liegt.
  int? wem(String ding) {
    final i = sitze.indexWhere((s) => s.dinge.contains(ding));
    return i < 0 ? null : i;
  }

  int? get meinPlatz {
    final i = sitze.indexWhere((s) => s.id == ich);
    return i < 0 ? null : i;
  }

  /// Was auf diesem Gerät liegt; `null` heißt alles.
  List<String>? get meine => ich == null ? null : (meinPlatz == null ? const [] : sitze[meinPlatz!].dinge);

  /// Wie oft jemand auf den Punkt da war, bei wie vielen Einsätzen, und wie oft er danebengriff.
  ({int gut, int von, int daneben}) ergebnis(int platz, List<Wertung> wertungen) {
    var gut = 0, von = 0, daneben = 0;
    for (final w in wertungen) {
      if (w.zeile.ding.isNotEmpty && wem(w.zeile.ding) == platz) {
        von++;
        if (w.guete == 2 && !w.daneben) gut++;
      }
      if (w.statt case final d? when wem(d) == platz) daneben++;
    }
    return (gut: gut, von: von, daneben: daneben);
  }

  static const farben = [Color(0xFF3E86C8), Color(0xFFE3A81C), Color(0xFF3E9C5C), Color(0xFFD2588E)];
  static const zeichen = [Icons.circle, Icons.star_rounded, Icons.square_rounded, Icons.favorite_rounded];
}

/// Das Zeichen eines Platzes: Farbe und Form, damit es auch ohne Farben geht.
class SitzZeichen extends StatelessWidget {
  const SitzZeichen(this.platz, {super.key, this.groesse = 20});
  final int platz;
  final double groesse;

  @override
  Widget build(BuildContext context) => Container(
        width: groesse,
        height: groesse,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Sitzplan.farben[platz % 4], shape: BoxShape.circle),
        child: Icon(Sitzplan.zeichen[platz % 4], size: groesse * 0.62, color: Colors.white),
      );
}

/// Name und Zeichen eines Platzes.
class SitzName extends StatelessWidget {
  const SitzName(this.plan, this.platz, {super.key, required this.groesse, required this.farbe});
  final Sitzplan plan;
  final int platz;
  final double groesse;
  final Color farbe;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SitzZeichen(platz, groesse: groesse * 1.25),
          SizedBox(width: groesse * 0.35),
          Flexible(child: Text(platz == plan.meinPlatz ? L.of(context).gemeinsam_du : plan.sitze[platz].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).marke.copyWith(fontSize: groesse, color: farbe))),
        ],
      );
}

/// Wo eine Zeile im Buch steht, damit Geräte einander davon erzählen können.
class _Buch {
  _Buch(this.folge, Ensemble ensemble) : reden = [...folge.reden, ...ensemble.reden];
  final Folge folge;
  final List<Rede> reden;

  late final Map<String, List<Zeile>> _teile = {...folge.teile, for (final e in folge.schluesse.entries) 'schluss:${e.key}': e.value};

  String name(List<Zeile> zeilen) => _teile.entries.where((e) => identical(e.value, zeilen)).firstOrNull?.key ?? '';
  List<Zeile> teil(String name) => _teile[name] ?? const [];

  Object? ort(Zeile z) {
    for (final MapEntry(:key, :value) in _teile.entries) {
      final i = value.indexWhere((x) => identical(x, z));
      if (i >= 0) return [key, i];
    }
    return null;
  }
}

/// Das Gerät, an dem die Regie läuft: erzählt den anderen, was geschieht, und nimmt ihre Hände an.
class Studioleitung {
  Studioleitung(this.regie, {required this.sende, required this.fern}) : _buch = _Buch(regie.folge, regie.ensemble) {
    regie
      ..addListener(_gleich)
      ..beiLachen = (n, laut) => fern ? sende({'k': [n, laut ? 1 : 0]}) : null;
    regie.tisch.zeuge = (id, was, y) => fern ? sende({'g': [id, was, y, _von]}) : null;
    _uhr = Timer.periodic(const Duration(milliseconds: 2500), (_) => schicke());
  }

  final Regie regie;
  final void Function(Json m) sende;

  /// Sitzt jeder woanders? Dann braucht jedes Gerät jeden Klang.
  final bool fern;
  final _Buch _buch;
  late final Timer _uhr;
  Timer? _bald, _nochmal;
  String _von = '';
  int _n = 0;

  /// Wen die anderen verdächtigen.
  final Map<String, String> stimmen = {};

  void _gleich() => _bald ??= Timer(const Duration(milliseconds: 30), () {
        schicke();
        // Ist gerade jemand dran, kommt es zur Sicherheit noch einmal: Auf den nächsten Takt zu warten kostet den Einsatz.
        if (regie.einsatz != null) _nochmal = Timer(const Duration(milliseconds: 280), schicke);
      });

  /// Schickt den ganzen Stand; geht einer verloren, kommt gleich der nächste.
  void schicke() {
    _bald?.cancel();
    _nochmal?.cancel();
    _bald = null;
    final r = regie, o = r.offenSeit;
    sende({
      's': {
        'n': ++_n,
        'a': r.akt.index,
        't': _buch.name(r.zeilen),
        'i': r.stelle,
        'q': r.tisch.ruhe,
        'b': (r.rot ? 1 : 0) | (r.haelt ? 2 : 0) | (r.bereit ? 4 : 0) | (r.spricht != null ? 8 : 0) | (r.geduld ? 16 : 0),
        if (r.stegreif case final s?) 'r': _buch.reden.indexWhere((x) => identical(x, s)),
        'm': ?r.vorgemacht,
        if (o != null) 'e': [o.um, o.seit ?? -1, o.erster ? 1 : 0, r.zahl],
        if (r.akt.index >= Akt.frage.index) ...{
          'l': r.lacher,
          'g': ?r.gewaehlt,
          if (stimmen.isNotEmpty) 'v': stimmen,
          'w': [
            for (final w in r.wertungen) [_buch.ort(w.zeile), w.guete, w.zahl, (w.daneben ? 1 : 0) | (w.fehlt ? 2 : 0) | (w.zuviel ? 4 : 0) | (w.abgebrochen ? 8 : 0), w.statt],
          ],
        },
      },
    });
  }

  void hoere(String von, Json m) {
    if (m['h'] case [final String id, final int was, final num y] when regie.tisch.dinge.contains(id)) {
      _von = von;
      hand(regie.tisch, id, was, y.toDouble());
      _von = '';
    }
    if (m['w'] case final String wen when regie.akt == Akt.frage) {
      stimmen[von] = wen;
      regie.melde();
    }
    if (m['b'] case final int b) regie.halte(b == 1);
  }

  /// Führt aus, was an einem anderen Gerät jemand getan hat.
  static void hand(Tisch t, String id, int was, double y) => switch (was) {
        0 => t.nieder(id),
        1 => t.auf(id),
        2 => t.still(id),
        3 => t.klopf(id),
        _ => t.zieh(id, y),
      };

  void dispose() {
    _uhr.cancel();
    _bald?.cancel();
    _nochmal?.cancel();
    regie.removeListener(_gleich);
  }
}

/// Das Gerät von jemandem, der mitspielt: zeigt, was im Studio geschieht, und schickt die eigenen Griffe hin.
/// Sitzt man im selben Zimmer, bleibt es stumm; sonst spricht und klingt hier alles mit.
class Nebenstelle extends Vorgang {
  Nebenstelle(super.folge, super.ensemble, super.sprecher, {required this.plan, required this.fern, required this.sende, int Function()? uhr}) : _buch = _Buch(folge, ensemble) {
    final s = Stopwatch()..start();
    _jetzt = uhr ?? () => s.elapsedMilliseconds;
    tisch = Tisch(plan.tisch, jetzt: _jetzt, stumm: !fern)..zeuge = _hand;
  }

  Sitzplan plan;
  final bool fern;
  final void Function(Json m) sende;
  final _Buch _buch;
  late final int Function() _jetzt;
  @override
  late final Tisch tisch;

  @override
  bool get leitet => false;
  @override
  bool geduld = false;
  @override
  Einsatzzeile? einsatz;
  @override
  int zahl = 0;
  @override
  int? vorgemacht;

  /// Wen die Runde verdächtigt, und wen man selbst.
  Map<String, String> stimmen = const {};
  String? meineStimme;

  int _n = -1, _ab = 0, _gezogen = 0, _ruhe = 0;
  int? _seit;
  bool _erster = false, _fremd = false, _weg = false;

  @override
  double get frist => einsatz == null ? 0 : fristVon(einsatz!, _jetzt() - _ab, seit: _seit == null ? null : _jetzt() - _seit!, erster: _erster);

  void _hand(String id, int was, double y) {
    if (_fremd) return;
    if (was == 4) {
      // Ziehen meldet sich mit jedem Bild; so oft hört es niemand.
      if (_jetzt() - _gezogen < 90) return;
      _gezogen = _jetzt();
    }
    sende({'h': [id, was, (y * 100).round() / 100]});
  }

  void hoere(Json m) {
    if (_weg) return;
    if (m['g'] case [final String id, final int was, final num y, final String von] when von != plan.ich && tisch.dinge.contains(id)) {
      _fremd = true;
      Studioleitung.hand(tisch, id, was, y.toDouble());
      _fremd = false;
    }
    if (m['k'] case [final int n, final int laut] when fern) Lachton(n, laut: laut == 1).spiel(tisch);
    if (m['s'] case final Map<Object?, Object?> s) _stand(s.cast());
  }

  void _stand(Json s) {
    final n = s['n'] as int? ?? 0, a = Akt.values.elementAtOrNull(s['a'] as int? ?? 0) ?? Akt.vor, b = s['b'] as int? ?? 0;
    // Ein neuer Anlauf zählt wieder von vorn.
    if (n <= _n && a != Akt.vor) return;
    _n = n;
    final vorher = (akt: akt, zeilen: zeilen, stelle: stelle, rede: spricht, haelt: haelt, einsatz: einsatz, rot: rot);
    akt = a;
    zeilen = _buch.teil(s['t'] as String? ?? '');
    stelle = s['i'] as int? ?? -1;
    rot = b & 1 != 0;
    haelt = b & 2 != 0;
    vorgemacht = s['m'] as int?;
    bereit = b & 4 != 0;
    geduld = b & 16 != 0;
    stegreif = _buch.reden.elementAtOrNull(s['r'] as int? ?? _buch.reden.length);
    final hier = stelle >= 0 && stelle < zeilen.length ? zeilen[stelle] : null;
    spricht = b & 8 == 0 ? null : stegreif ?? (hier is Rede ? hier : null);
    if (s['e'] case [final int um, final int seit, final int erster, final int wieOft] when hier is Einsatzzeile) {
      einsatz = hier;
      _ab = _jetzt() - um;
      _seit = seit < 0 ? null : _jetzt() - seit;
      _erster = erster == 1;
      zahl = wieOft;
    } else {
      einsatz = null;
      zahl = 0;
    }
    if (a.index < Akt.frage.index) {
      wertungen.clear();
      gewaehlt = meineStimme = null;
      stimmen = const {};
    } else {
      lacher = s['l'] as int? ?? 0;
      gewaehlt = s['g'] as String?;
      stimmen = switch (s['v']) { final Map<Object?, Object?> v => v.cast(), _ => const {} };
      if (s['w'] case final List<Object?> l) {
        wertungen
          ..clear()
          ..addAll([for (final w in l) ?_wertung(w)]);
      }
    }
    if (haelt && !vorher.haelt) sprecher.stopp();
    // Das Licht kann zwischen zwei Nachrichten aus- und wieder angehen; gezählt geht keine Ruhe verloren.
    if (s['q'] case final int ruhe when ruhe != _ruhe) {
      _ruhe = ruhe;
      tisch.allesStill();
    }
    if (einsatz != null && !identical(einsatz, vorher.einsatz) && (plan.meine?.contains(einsatz!.ding) ?? false)) fuehle('aufhorchen');
    if (fern) _klinge(vorher.zeilen, vorher.stelle, vorher.rede, vorher.rot, vorher.haelt);
    notifyListeners();
  }

  Wertung? _wertung(Object? w) {
    if (w case [[final String teil, final int i], final int guete, final int zahl, final int wie, final Object? statt]) {
      if (_buch.teil(teil).elementAtOrNull(i) case final Einsatzzeile z) {
        return Wertung(z)
          ..guete = guete
          ..zahl = zahl
          ..daneben = wie & 1 != 0
          ..fehlt = wie & 2 != 0
          ..zuviel = wie & 4 != 0
          ..abgebrochen = wie & 8 != 0
          ..statt = statt as String?;
      }
    }
    return null;
  }

  void _klinge(List<Zeile> alt, int stelleAlt, Rede? redeAlt, bool rotAlt, bool hieltAlt) {
    if (rot != rotAlt) Klang.instanz.bandKlang('tisch_licht', lage: 0.5);
    final neu = !identical(alt, zeilen) || stelle != stelleAlt;
    if (haelt) return;
    if (spricht case final r? when !identical(r, redeAlt) || neu || hieltAlt) unawaited(sprecher.sag(r.rolle, r.text.text));
    if (neu && stelle >= 0 && stelle < zeilen.length) {
      if (zeilen[stelle] case final Einspiel e) einspiel(e);
    }
  }

  @override
  void waehle(String id) {
    if (akt != Akt.frage) return;
    meineStimme = id;
    sende({'w': id});
    notifyListeners();
  }

  @override
  void halte(bool ja) => sende({'b': ja ? 1 : 0});

  @override
  void aufSendung() {}
  @override
  void ueberspringe() {}

  @override
  void dispose() {
    _weg = true;
    sprecher.stopp();
    tisch.dispose();
    super.dispose();
  }
}
