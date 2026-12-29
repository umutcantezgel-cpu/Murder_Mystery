import 'dart:convert';

import 'package:flutter/services.dart';

import '../l10n/sprache.dart';
import '../schach/denken.dart';
import '../schach/regeln.dart';

/// Was die Leute der Altstadt beim Schach sagen (`content/altstadt/schach.json`, Quelle `tool/altstadt/schach.py`), dazu die
/// Aufgaben aus Bertas Rätselheft (`content/schach/aufgaben.json`, gesucht von `tool/schach/raetsel.dart`).
class Schachheft {
  Schachheft(Map<String, Object?> j, List<Object?> aufgaben)
    : gegner = {for (final g in (j['gegner']! as List).cast<Map<String, Object?>>()) g['id']! as String: Schachgegner(g)},
      lehre = {for (final e in (j['lehre']! as Map).entries) Figur.values.byName(e.key as String): e.value as String},
      heft = (j['heft']! as Map).cast(),
      aufgaben = [for (final a in aufgaben.cast<Map>()) (fen: a['fen'] as String, matt: a['matt'] as int)];

  final Map<String, Schachgegner> gegner;
  final Map<Figur, String> lehre;
  final Map<String, Object?> heft;
  final List<({String fen, int matt})> aufgaben;

  /// Wer in der Altstadt ein Brett dabeihat, und bei wem das Rätselheft liegt.
  static const spieler = {'timo', 'wieland', 'anton', 'oskar', 'martha'}, kiosk = 'berta';

  static final Map<String, Future<Schachheft>> _geladen = {};

  /// Für Tests: beim nächsten Mal neu lesen.
  static void vergiss() => _geladen.clear();

  static Future<Schachheft> laden() {
    final pfad = sprache.value == 'de' ? 'content/altstadt/schach.json' : 'content/altstadt/${sprache.value}/schach.json';
    return _geladen[pfad] ??= () async {
      final texte = await rootBundle.loadString(pfad), aufgaben = await rootBundle.loadString('content/schach/aufgaben.json');
      return Schachheft((jsonDecode(texte) as Map).cast(), jsonDecode(aufgaben) as List);
    }();
  }

  /// Der [n]-te Spruch zu [was]; reihum, damit sich nichts gleich wiederholt.
  String heftSatz(String was, int n) => switch (heft[was]) { final List l => l[n % l.length] as String, final Object? s => s as String };
}

class Schachgegner {
  Schachgegner(this._j);
  final Map<String, Object?> _j;

  String get id => _j['id']! as String;
  String get art => _j['art']! as String;
  int get stufe => _j['stufe']! as int;
  late final List<List<String>> geschichten = [for (final g in _j['geschichten']! as List) (g as List).cast()];

  String satz(String was, int n) {
    final l = _j[was]! as List;
    return l[n % l.length] as String;
  }

  Spielweise get weise => weisen[stufe - 1];

  /// Von Timo, der jeden dritten Zug nicht sieht, bis zu Martha, die fünf halbe Züge vorausrechnet.
  static const weisen = [
    Spielweise(tiefe: 1, streuung: 110, uebersieht: 0.35, ruhe: false),
    Spielweise(tiefe: 1, streuung: 70, uebersieht: 0.12),
    Spielweise(tiefe: 2, streuung: 45, uebersieht: 0.05),
    Spielweise(tiefe: 3, streuung: 20, punkte: 40000),
    Spielweise(tiefe: 5, streuung: 6, punkte: 120000),
  ];

  /// Wer um Rat fragt, bekommt einen guten Zug, egal, wer gegenübersitzt.
  static const rat = Spielweise(tiefe: 4, punkte: 60000);
}

/// Was vom Schach gemerkt wird: die Bilanz mit jedem, die angefangene Partie, das Rätselheft.
class Schachstand {
  Schachstand();

  factory Schachstand.ausJson(Map<String, Object?> j) {
    final s = Schachstand()..geloest = j['geloest'] as int? ?? 0;
    for (final e in (j['bilanz'] as Map? ?? const {}).entries) {
      s.bilanz[e.key as String] = (e.value as List).cast<int>().toList();
    }
    s.gelernt.addAll((j['gelernt'] as List? ?? const []).cast());
    if (j['partie'] case final Map p) s.partie = (gegner: p['gegner'] as String, weiss: p['weiss'] as bool, zuege: (p['zuege'] as List).cast<int>().toList());
    return s;
  }

  /// Gewonnen, verloren, unentschieden.
  final Map<String, List<int>> bilanz = {};

  /// Die Partie, die noch auf dem Brett steht.
  ({String gegner, bool weiss, List<int> zuege})? partie;

  /// Gelöste Aufgaben, der Reihe nach.
  int geloest = 0;

  /// Figuren, deren Gang schon erklärt wurde.
  final Set<String> gelernt = {};

  List<int> mit(String wer) => bilanz[wer] ??= [0, 0, 0];
  int gespielt(String wer) => (bilanz[wer] ?? const [0]).fold(0, (a, b) => a + b);

  Map<String, Object?> toJson() => {
    'bilanz': bilanz,
    'geloest': geloest,
    'gelernt': [...gelernt],
    'partie': ?switch (partie) { null => null, final p => {'gegner': p.gegner, 'weiss': p.weiss, 'zuege': p.zuege} },
  };
}

/// Eine laufende Partie: wer am Zug ist, was gesagt wird, wie sie ausgeht. Kennt keine Oberfläche.
class Schachpartie {
  Schachpartie(this.gegner, this.stand, {Brett? brett}) : brett = brett ?? Brett() {
    final p = stand.partie;
    if (p != null && p.gegner == gegner.id && p.zuege.isNotEmpty) {
      weiss = p.weiss;
      for (final z in p.zuege) {
        // Ein Stand aus einer anderen Fassung darf nie im Weg stehen.
        if (!this.brett.zuege().contains(Zug(z))) break;
        this.brett.ziehe(Zug(z));
      }
      fortgesetzt = true;
    } else {
      weiss = stand.gespielt(gegner.id).isEven;
    }
  }

  final Schachgegner gegner;
  final Schachstand stand;
  final Brett brett;

  /// Spielt der Detektiv Weiß?
  late final bool weiss;
  bool fortgesetzt = false;
  int _n = 0;

  bool get amZug => brett.weiss == weiss && ausgang == Ausgang.laeuft;
  Ausgang get ausgang => brett.ausgang;

  void _merke() => stand.partie = (gegner: gegner.id, weiss: weiss, zuege: [for (final z in brett.verlauf) z.zahl]);

  /// Macht [z] und sagt, was der Gegner dazu meint; oft sagt er nichts.
  String? ziehe(Zug z) {
    final ich = amZug, beute = brett.ziehe(z);
    _n++;
    _merke();
    if (ausgang != Ausgang.laeuft) return null;
    if (beute == Figur.dame && ich) return gegner.satz('dameweg', _n);
    if (brett.schach) return gegner.satz(ich ? 'imschach' : 'schach', _n);
    if (beute != null) return gegner.satz(ich ? 'verliert' : 'schlaegt', _n);
    return null;
  }

  /// Nimmt den eigenen letzten Zug zurück und die Antwort darauf.
  bool get kannZurueck => amZug && brett.verlauf.length >= 2;
  void zurueck() {
    brett
      ..nimmZurueck()
      ..nimmZurueck();
    _merke();
  }

  /// Die Partie ist aus. Trägt sie ein und sagt, was jetzt zu hören ist: der Schluss und eine Geschichte, die noch keiner kennt.
  List<String> beende() {
    final b = stand.mit(gegner.id), n = stand.gespielt(gegner.id);
    final was = ausgang == Ausgang.matt ? (brett.weiss == weiss ? 1 : 0) : 2;
    b[was]++;
    stand.partie = null;
    return [gegner.satz(const ['gewonnen', 'verloren', 'remis'][was], n), if (n < gegner.geschichten.length) ...gegner.geschichten[n]];
  }
}
