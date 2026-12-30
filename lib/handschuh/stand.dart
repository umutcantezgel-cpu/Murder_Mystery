import 'dart:math' as math;

import 'duell.dart';
import 'waffe.dart';

/// Ein Duell, wie es auf diesem Gerät liegt.
class Hausduell {
  const Hausduell({required this.duell, required this.ich, this.gegner, this.staerke = 1, this.anlauf = 0, this.wann = 0, this.geworfen = false});

  final Duell duell;

  /// Null hat den ersten Handschuh geworfen, eins hat ihn aufgehoben.
  final int ich;

  /// Nur im Fechtclub: gegen wen, und wie stark dieses Mal.
  final String? gegner;
  final int staerke;

  /// Wie oft die offene Runde schon angefangen wurde.
  final int anlauf;
  final int wann;

  /// Der Handschuh ist unterwegs.
  final bool geworfen;

  /// Einmal darf das Telefon klingeln, danach gilt es.
  static const anlaeufe = 2;

  int get du => 1 - ich;
  bool get vorbei => duell.vorbei;
  bool get dran => duell.dran == ich;

  /// Der andere weiß noch nichts davon.
  bool get wirfbar => gegner == null && !dran && !geworfen && duell.runden.isNotEmpty;

  Hausduell mit({Duell? duell, int? anlauf, int? wann, bool? geworfen}) =>
      Hausduell(duell: duell ?? this.duell, ich: ich, gegner: gegner, staerke: staerke, anlauf: anlauf ?? this.anlauf, wann: wann ?? this.wann, geworfen: geworfen ?? this.geworfen);

  Map<String, Object?> get _j => {'c': duell.code, 'ich': ich, 'g': ?gegner, if (gegner != null) 's': staerke, 'n': anlauf, 't': wann, if (geworfen) 'w': 1};
  static Hausduell? _aus(Object? x) {
    if (x is! Map) return null;
    try {
      return Hausduell(
        duell: Duell.lies('${x['c']}'),
        ich: (x['ich'] as num).toInt(),
        gegner: x['g'] as String?,
        staerke: (x['s'] as num?)?.toInt() ?? 1,
        anlauf: (x['n'] as num?)?.toInt() ?? 0,
        wann: (x['t'] as num?)?.toInt() ?? 0,
        geworfen: x['w'] == 1,
      );
    } on Object {
      return null;
    }
  }
}

/// Wie es mit jemandem steht, über alle Duelle.
typedef Feindschaft = ({int siege, int pleiten, int remis});

/// Was vom Fehdehandschuh bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.handschuh`).
class Handschuhstand {
  Handschuhstand(this._j, [this._sichern]);

  Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;
  void _leg(Map<String, Object?> neu) => _sichern?.call(_j = {..._j, ...neu});

  Map<String, Object?> _karte(String was) => switch (_j[was]) { final Map m => m.cast(), _ => const {} };
  int _zahl(String was) => (_j[was] as num?)?.toInt() ?? 0;

  // --- Duelle ------------------------------------------------------------------------

  /// Mehr als so viele hebt niemand auf. Die ältesten fertigen gehen zuerst.
  static const platz = 40;

  /// Das zuletzt angefasste zuerst.
  late final List<Hausduell> duelle = [for (final x in _karte('duelle').values) ?Hausduell._aus(x)]..sort((a, b) => b.wann - a.wann);
  Hausduell? duell(int nummer) => duelle.where((d) => d.duell.nummer == nummer).firstOrNull;
  Hausduell? imClub(String gegner) => duelle.where((d) => d.gegner == gegner && !d.vorbei).firstOrNull;

  /// Fertig, aber der andere weiß es noch nicht, oder man selbst ist dran.
  int get wartend => duelle.where((d) => d.gegner == null && (d.dran || d.wirfbar)).length;

  void leg(Hausduell d, {DateTime? jetzt}) {
    final neu = d.mit(wann: (jetzt ?? DateTime.now()).millisecondsSinceEpoch), davor = duell(d.duell.nummer);
    final alle = [neu, for (final x in duelle) if (x.duell.nummer != d.duell.nummer) x];
    while (alle.length > platz) {
      final i = alle.lastIndexWhere((x) => x.vorbei);
      alle.removeAt(i < 1 ? alle.length - 1 : i);
    }
    final gerade = neu.vorbei && !(davor?.vorbei ?? false);
    _leg({'duelle': {for (final x in alle) '${x.duell.nummer}': x._j}, if (gerade) ..._ende(neu)});
    duelle
      ..clear()
      ..addAll(alle);
  }

  /// Ein Handschuh ist angekommen. [neu] heißt: Es hat sich etwas getan. Was hier nie aufgehoben wurde und schon vorbei ist, darf man
  /// sich nur ansehen.
  ({Hausduell d, bool neu, bool nurSchauen}) nimmAn(Duell kommt, Fechter ich, math.Random z, {DateTime? jetzt}) {
    final da = duell(kommt.nummer) ?? (kommt.b == null ? duelle.where((d) => d.ich == 1 && d.gegner == null && d.duell.wurf == kommt.wurf).firstOrNull : null);
    if (da != null && da.duell.stand >= kommt.stand) return (d: da, neu: false, nurSchauen: false);
    // Was hier ankommt, kennt der andere schon.
    final neu = Hausduell(
      duell: kommt.b == null ? kommt.aufgehoben(ich, z) : kommt,
      ich: da?.ich ?? (kommt.b == null ? 1 : kommt.empfaenger),
      geworfen: true,
    );
    if (da == null && kommt.vorbei) return (d: neu, neu: true, nurSchauen: true);
    // Der leere Handschuh, den man geworfen hat, ist jetzt dieses Duell.
    duelle.removeWhere((d) => d.ich == 0 && d.duell.b == null && d.duell.wurf == kommt.wurf);
    leg(neu, jetzt: jetzt);
    return (d: neu, neu: true, nurSchauen: false);
  }

  void wegwerfen(int nummer) {
    duelle.removeWhere((d) => d.duell.nummer == nummer);
    _leg({'duelle': {for (final x in duelle) '${x.duell.nummer}': x._j}});
  }

  Map<String, Object?> _ende(Hausduell d) {
    final sieger = d.duell.sieger, gewonnen = sieger == d.ich, runden = {
      'runden': _zahl('runden') + d.duell.runden.where((r) => r.sieger == d.ich).length,
      'fertig': fertig + 1,
      if (gewonnen) 'gewonnen': this.gewonnen + 1,
    };
    if (d.gegner case final g?) {
      return {...runden, if (gewonnen) 'club': {..._karte('club'), g: math.max(d.staerke, besiegt(g))}};
    }
    final name = d.duell.wer(d.du)?.name ?? '?', f = feindschaft(name);
    return {
      ...runden,
      'freunde': freunde + 1,
      'feinde': {..._karte('feinde'), name: [f.siege + (gewonnen ? 1 : 0), f.pleiten + (sieger == d.du ? 1 : 0), f.remis + (sieger == null ? 1 : 0)]},
    };
  }

  /// Duelle, die zu Ende gingen, davon gewonnen, und davon gegen echte Leute.
  int get fertig => _zahl('fertig');
  int get gewonnen => _zahl('gewonnen');
  int get freunde => _zahl('freunde');

  Feindschaft feindschaft(String name) => switch (_karte('feinde')[name]) { [final num s, final num p, final num r] => (siege: s.toInt(), pleiten: p.toInt(), remis: r.toInt()), _ => (siege: 0, pleiten: 0, remis: 0) };
  List<(String, Feindschaft)> get feinde => [for (final n in _karte('feinde').keys) (n, feindschaft(n))]..sort((a, b) => _wieOft(b.$2) - _wieOft(a.$2));
  static int _wieOft(Feindschaft f) => f.siege + f.pleiten + f.remis;

  /// Zuletzt mitgeschickte Bemerkungen, damit nicht dreimal dieselbe kommt.
  List<int> get gesagt => [if (_j['gesagt'] case final List l) ...l.whereType<int>()];
  void merkeGesagt(int i) {
    final alle = [...gesagt.where((x) => x != i), i];
    _leg({'gesagt': alle.sublist(math.max(0, alle.length - 24))});
  }

  // --- Fechtclub ---------------------------------------------------------------------

  /// Die höchste Stärke, bei der man gewonnen hat, sonst null.
  int besiegt(String gegner) => (_karte('club')[gegner] as num?)?.toInt() ?? 0;
  int get besiegte => _karte('club').length;
  int get clubsterne => _karte('club').values.fold(0, (s, x) => s + (x! as num).toInt());

  /// Womit jemand schon einmal den Kürzeren zog.
  bool kenntSchwaeche(String gegner, Waffe w) => _karte('schwach')['$gegner.${w.name}'] == 1;
  void merkeSchwaeche(String gegner, Waffe w) => _leg({'schwach': {..._karte('schwach'), '$gegner.${w.name}': 1}});

  /// Der Fall der beleidigenden Briefe ist gelöst.
  bool get geloest => _j['geloest'] == true;
  void merkeGeloest() => _leg({'geloest': true});

  /// Für das Büro.
  int get sterne => clubsterne + fertig;
}
