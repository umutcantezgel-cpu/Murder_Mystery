import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

/// Womit sich jemand an einem Spieltisch hervortun kann. Die Spiele melden es, die Türschilder zählen es zusammen.
enum Glanz { spuernase, unschuld, pech, auge, zunge, feder, geheim, buehne, beliebt, flink, sauber }

/// Jemand aus der Runde.
@immutable
class Mitglied {
  const Mitglied({required this.id, required this.name, required this.look, this.ruht = false});

  /// Der Name beim ersten Mal, klein geschrieben. Bleibt, auch wenn sich der Name ändert.
  final String id;
  final String name;
  final LookDef look;

  /// Steht noch im Buch, sitzt aber nicht mehr am Tisch.
  final bool ruht;

  static String kennung(String name) => name.trim().toLowerCase();

  Mitglied mit({String? name, LookDef? look, bool? ruht}) => Mitglied(id: id, name: name ?? this.name, look: look ?? this.look, ruht: ruht ?? this.ruht);

  Map<String, Object?> _schreibe() => {'id': id, 'name': name, 'look': look.toJson(), if (ruht) 'ruht': true};
  static Mitglied? _lies(Object? j) => switch (j) {
    {'id': final String id, 'name': final String name, 'look': final Map look} => Mitglied(id: id, name: name, look: LookDef.fromJson(look.cast()), ruht: j['ruht'] == true),
    _ => null,
  };
}

/// Ein zu Ende gespieltes Spiel, so wie es im Protokoll steht.
@immutable
class Spielrunde {
  const Spielrunde({required this.tag, required this.stunde, required this.spiel, required this.leute, this.sieger = const [], this.geschafft, this.jeder = false, this.glanz = const {}, this.beifall, this.titel, this.kennung});

  /// Ein Spiel, das nicht aus dieser Schachtel kommt. Wie es hieß, steht in [titel].
  static const fremd = 'fremd';

  /// Der Tag wie im Nachtkalender. Was nach Mitternacht gespielt wird, gehört noch zum Abend davor.
  final String tag;
  final int stunde;
  final String spiel;
  final String? titel;

  /// Woran man dasselbe Spiel wiedererkennt, wenn ein Gerät es ein zweites Mal meldet.
  final String? kennung;

  /// Kennungen der [Mitglied]er, die Besten zuerst.
  final List<String> leute, sieger;

  /// Hat die Runde es zusammen geschafft? `null`, wenn gegeneinander gespielt wurde.
  final bool? geschafft;

  /// Jede Person hatte ihr eigenes Gerät.
  final bool jeder;
  final Map<Glanz, List<String>> glanz;

  /// So viel Beifall bekam die Dankesrede, 0 bis 3. `null`, wenn niemand eine hielt.
  final int? beifall;

  Spielrunde mitBeifall(int n) => Spielrunde(tag: tag, stunde: stunde, spiel: spiel, titel: titel, leute: leute, sieger: sieger, geschafft: geschafft, jeder: jeder, glanz: glanz, beifall: n, kennung: kennung);

  Map<String, Object?> _schreibe() => {
    't': tag,
    'h': stunde,
    's': spiel,
    'l': leute,
    if (sieger.isNotEmpty) 'w': sieger,
    if (geschafft != null) 'g': geschafft,
    if (jeder) 'j': true,
    if (glanz.isNotEmpty) 'b': {for (final MapEntry(:key, :value) in glanz.entries) key.name: value},
    if (beifall != null) 'r': beifall,
    if (titel != null) 'n': titel,
    if (kennung != null) 'k': kennung,
  };

  static List<String> _texte(Object? j) => [if (j is List) ...j.whereType<String>()];
  static Spielrunde? _lies(Object? j) => switch (j) {
    {'t': final String tag, 'h': final int stunde, 's': final String spiel, 'l': final List leute} => Spielrunde(
      tag: tag,
      stunde: stunde,
      spiel: spiel,
      leute: _texte(leute),
      sieger: _texte(j['w']),
      geschafft: j['g'] as bool?,
      jeder: j['j'] == true,
      glanz: {
        if (j['b'] case final Map b)
          for (final g in Glanz.values)
            if (_texte(b[g.name]) case final wer when wer.isNotEmpty) g: wer,
      },
      beifall: j['r'] as int?,
      titel: j['n'] as String?,
      kennung: j['k'] as String?,
    ),
    _ => null,
  };
}

/// Wohin der Pokal nach einem Spiel ging.
typedef Pokalgang = ({int runde, String wer, String? vorher, bool verteidigt, int serie, int dinge});

/// Was sich die Runde vornehmen kann. Jedes geschaffte Vorhaben bringt etwas ins Hinterzimmer.
enum Vorhaben {
  anfang,
  dreiSpiele,
  gemeinsam,
  sonntag,
  fuenf,
  wandern,
  dreiAmTag,
  neu,
  verteidigt,
  vierHaende,
  spaet,
  zehn,
  eigene,
  zurueck,
  reden,
  fremd,
  sechsSpiele,
  titel,
  katze,
  dreiWochen,
  acht,
  alle,
  fuenfzig,
  stuhl,
}

/// Ein Schild an der Tür: Wer es am häufigsten verdient hat, dessen Name steht darauf.
enum Tuerschild {
  spuernase(Glanz.spuernase),
  unschuld(Glanz.unschuld),
  pech(Glanz.pech),
  auge(Glanz.auge),
  zunge(Glanz.zunge),
  feder(Glanz.feder),
  geheim(Glanz.geheim),
  buehne(Glanz.buehne),
  beliebt(Glanz.beliebt),
  flink(Glanz.flink),
  sauber(Glanz.sauber),
  treu(),
  wacht(),
  reise();

  const Tuerschild([this.glanz]);
  final Glanz? glanz;
}

/// Alles, was aus dem Protokoll folgt: wer den Pokal hat, wem welches Schild gehört, welche Vorhaben geschafft sind.
class Rundenlauf {
  Rundenlauf(this.runden) {
    for (var i = 0; i < runden.length; i++) {
      _zaehle(i);
      for (final v in Vorhaben.values) {
        if (!geschafft.containsKey(v) && _gilt(v, i)) geschafft[v] = i;
      }
    }
  }

  final List<Spielrunde> runden;
  final List<Pokalgang> gaenge = [];

  /// Geschaffte Vorhaben, und bei welchem Spiel es so weit war.
  final Map<Vorhaben, int> geschafft = {};

  final Map<String, int> _zuletzt = {}, spiele = {}, siege = {}, pokale = {}, laengste = {};
  final Map<String, Set<String>> _gespielt = {};
  final Map<Glanz, Map<String, int>> _glanz = {};
  final Map<String, int> _jeTag = {};
  final Set<String> arten = {};
  final Set<int> _wochen = {};
  int _reden = 0, _ohneWehr = 0;
  bool _neu = false;

  /// Wer den Pokal gerade hat.
  String? get halter => gaenge.lastOrNull?.wer;
  int get serie => gaenge.lastOrNull?.serie ?? 0;

  /// So viele Dinge hängen am Pokal: mit jeder Übergabe eins mehr.
  int get dinge => gaenge.lastOrNull?.dinge ?? 0;

  Pokalgang? gangVon(int runde) => gaenge.where((g) => g.runde == runde).firstOrNull;

  static int woche(String tag) => DateTime.parse('${tag}T12:00:00Z').difference(DateTime.utc(2024)).inDays ~/ 7;

  void _zaehle(int i) {
    final r = runden[i];
    _neu = i >= 5 && r.leute.any((p) => !spiele.containsKey(p));
    for (final p in r.leute) {
      spiele[p] = (spiele[p] ?? 0) + 1;
      (_gespielt[p] ??= {}).add(r.spiel);
    }
    for (final p in r.sieger) {
      siege[p] = (siege[p] ?? 0) + 1;
    }
    for (final MapEntry(key: g, value: wer) in r.glanz.entries) {
      final fach = _glanz[g] ??= {};
      for (final p in wer) {
        fach[p] = (fach[p] ?? 0) + 1;
      }
    }
    if (r.spiel != Spielrunde.fremd) arten.add(r.spiel);
    _jeTag[r.tag] = (_jeTag[r.tag] ?? 0) + 1;
    _wochen.add(woche(r.tag));
    if (r.beifall != null) _reden++;
    if (r.sieger.isEmpty) return;
    final alt = gaenge.lastOrNull, bleibt = alt != null && r.sieger.contains(alt.wer);
    // Gewinnen mehrere, bekommt ihn, wer am längsten auf ihn gewartet hat.
    final wer = bleibt ? alt.wer : r.sieger.reduce((a, b) => (_zuletzt[b] ?? -1) < (_zuletzt[a] ?? -1) ? b : a);
    gaenge.add((runde: i, wer: wer, vorher: alt?.wer, verteidigt: bleibt, serie: bleibt ? alt.serie + 1 : 1, dinge: (alt?.dinge ?? 0) + (bleibt ? 0 : 1)));
    if (!bleibt) pokale[wer] = (pokale[wer] ?? 0) + 1;
    _ohneWehr = bleibt || alt == null ? 0 : _ohneWehr + 1;
    _zuletzt[wer] = i;
    if (gaenge.last.serie > (laengste[wer] ?? 0)) laengste[wer] = gaenge.last.serie;
  }

  bool _gilt(Vorhaben v, int i) {
    final r = runden[i], g = gaenge.lastOrNull, hier = g != null && g.runde == i;
    return switch (v) {
      Vorhaben.anfang => true,
      Vorhaben.dreiSpiele => arten.length >= 3,
      Vorhaben.gemeinsam => r.geschafft ?? false,
      Vorhaben.sonntag => DateTime.parse(r.tag).weekday == DateTime.sunday,
      Vorhaben.fuenf => r.leute.length >= 5,
      Vorhaben.wandern => _ohneWehr >= 3,
      Vorhaben.dreiAmTag => _jeTag[r.tag]! >= 3,
      Vorhaben.neu => _neu,
      Vorhaben.verteidigt => hier && g.serie >= 3,
      Vorhaben.vierHaende => pokale.length >= 4,
      Vorhaben.spaet => r.stunde >= 23 || r.stunde < 5,
      Vorhaben.zehn => i >= 9,
      Vorhaben.eigene => r.jeder,
      Vorhaben.zurueck => hier && !g.verteidigt && gaenge.length > 2 && _davor(g.wer),
      Vorhaben.reden => _reden >= 5,
      Vorhaben.fremd => r.spiel == Spielrunde.fremd,
      Vorhaben.sechsSpiele => arten.length >= 6,
      Vorhaben.titel => schilder.length >= 8,
      Vorhaben.katze => i >= 24,
      Vorhaben.dreiWochen => _wochen.contains(woche(r.tag) - 1) && _wochen.contains(woche(r.tag) - 2),
      Vorhaben.acht => r.leute.length >= 8,
      Vorhaben.alle => r.leute.length >= 4 && r.leute.every(pokale.containsKey),
      Vorhaben.fuenfzig => i >= 49,
      Vorhaben.stuhl => geschafft.length == Vorhaben.values.length - 1,
    };
  }

  /// Hatte [wer] den Pokal unmittelbar vor der Person, die ihn eben abgeben musste?
  bool _davor(String wer) {
    final dazwischen = gaenge[gaenge.length - 2].wer;
    return gaenge.reversed.skip(1).skipWhile((g) => g.wer == dazwischen).firstOrNull?.wer == wer;
  }

  /// Wessen Name auf welchem Schild steht, und wie oft es verdient ist. Unter zweimal hängt noch keins.
  Map<Tuerschild, (String, int)> get schilder => {
    for (final s in Tuerschild.values)
      if (_beste(_zahlen(s)) case final b? when b.$2 >= 2) s: b,
  };

  Map<String, int> _zahlen(Tuerschild s) => switch (s) {
    Tuerschild.treu => spiele,
    Tuerschild.wacht => laengste,
    Tuerschild.reise => {for (final MapEntry(:key, :value) in _gespielt.entries) key: value.length},
    _ => _glanz[s.glanz] ?? const {},
  };

  /// Bei Gleichstand bleibt es bei der Person, die zuerst im Buch steht.
  static (String, int)? _beste(Map<String, int> zahlen) => zahlen.entries.fold(null, (a, e) => a == null || e.value > a.$2 ? (e.key, e.value) : a);

  int vielfalt(String wer) => _gespielt[wer]?.length ?? 0;

  /// Was [wer] am häufigsten gespielt hat.
  String? lieblingsspiel(String wer) => _beste(_je(wer, (r) => r.leute.contains(wer) ? [r.spiel] : const []))?.$1;

  /// Wer am häufigsten gewinnt, wenn [wer] am selben Tisch sitzt und verliert.
  (String, int)? angstgegner(String wer) => _beste(_je(wer, (r) => r.leute.contains(wer) && !r.sieger.contains(wer) ? r.sieger : const []));

  Map<String, int> _je(String wer, List<String> Function(Spielrunde) was) {
    final zahl = <String, int>{};
    for (final r in runden) {
      for (final x in was(r)) {
        zahl[x] = (zahl[x] ?? 0) + 1;
      }
    }
    return zahl;
  }
}

/// Die Stammrunde: wer dazugehört, was gespielt wurde und wer heute da ist. Liegt als eine Angabe im Spielstand
/// (`MetaStore.stammrunde`).
class Stammrundenstand {
  Stammrundenstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  /// So viele Spiele stehen höchstens im Buch.
  static const seiten = 1200;

  late final List<Mitglied> mitglieder = [if (_j['leute'] case final List l) for (final p in l) ?Mitglied._lies(p)];
  late final List<Spielrunde> runden = [if (_j['runden'] case final List l) for (final r in l) ?Spielrunde._lies(r)];
  late final Rundenlauf lauf = Rundenlauf(runden);

  /// Wie die Runde heißt. Leer, solange sie noch keinen Namen hat.
  String get name => _j['name'] as String? ?? '';
  Mitglied? wer(String id) => mitglieder.where((m) => m.id == id).firstOrNull;
  String nameVon(String id) => wer(id)?.name ?? id;
  List<Mitglied> get aktive => [for (final m in mitglieder) if (!m.ruht) m]..sort((a, b) => (lauf.spiele[b.id] ?? 0).compareTo(lauf.spiele[a.id] ?? 0));

  /// Bis hierher sind alle Übergaben gefeiert.
  int get gefeiert => _j['gefeiert'] as int? ?? 0;

  /// Zwei Sterne für jedes Vorhaben, das geschafft ist.
  int get sterne => lauf.geschafft.length * 2;

  /// Wer am Abend [tag] da ist. Leer, wenn heute noch niemand gesagt hat, wer kommt.
  List<Mitglied> heute(String tag) => switch (_j['heute']) {
    {'tag': final String t, 'leute': final List l} when t == tag => [for (final id in l) if (id is String) ?wer(id)],
    _ => const [],
  };
  List<Spielrunde> rundenAm(String tag) => [for (final r in runden) if (r.tag == tag) r];

  void _setze(Map<String, Object?> neu) => _sichern?.call({..._j, ...neu});

  void nenne(String name) => _setze({'name': name.trim()});
  void merkeGefeiert(int bis) => _setze({'gefeiert': bis});

  /// Findet zu Namen und Gesichtern die Mitglieder. Wer noch nicht im Buch steht, kommt dazu; wer geruht hat, ist wieder da.
  (List<Mitglied> alle, List<String> ids) _aufnehmen(List<({String name, LookDef look})> leute) {
    final alle = [...mitglieder], ids = <String>[];
    for (final p in leute) {
      final k = Mitglied.kennung(p.name);
      var i = alle.indexWhere((m) => !ids.contains(m.id) && Mitglied.kennung(m.name) == k);
      if (i < 0) i = alle.indexWhere((m) => !ids.contains(m.id) && m.id == k);
      if (i >= 0) {
        alle[i] = alle[i].mit(look: p.look, ruht: false);
        ids.add(alle[i].id);
      } else {
        var id = k;
        for (var n = 2; alle.any((m) => m.id == id); n++) {
          id = '$k $n';
        }
        alle.add(Mitglied(id: id, name: p.name.trim(), look: p.look));
        ids.add(id);
      }
    }
    return (alle, ids);
  }

  Object? _heute(String tag, List<String> ids) => {'tag': tag, 'leute': ids};

  void merkeHeute(String tag, List<({String name, LookDef look})> leute) {
    final (alle, ids) = _aufnehmen(leute);
    _setze({'leute': [for (final m in alle) m._schreibe()], 'heute': _heute(tag, ids)});
  }

  void schlussFuerHeute() => _setze({'heute': null});

  /// Ein Spiel ist aus. [sieger] und [glanz] nennen Plätze in [leute].
  void trageEin({required String tag, required int stunde, required String spiel, String? titel, required List<({String name, LookDef look})> leute, Iterable<int> sieger = const [], bool? geschafft, bool jeder = false, Map<Glanz, Iterable<int>> glanz = const {}, String? kennung}) {
    // Wer nach dem Ende neu hereinkommt, bekommt alle Züge noch einmal: Das Spiel steht dann schon im Buch.
    if (leute.length < 2 || kennung != null && runden.reversed.take(20).any((r) => r.kennung == kennung)) return;
    final (alle, ids) = _aufnehmen(leute);
    final da = heute(tag);
    final r = Spielrunde(
      tag: tag,
      stunde: stunde,
      spiel: spiel,
      titel: titel,
      leute: ids,
      sieger: [for (final i in sieger) ids[i]],
      geschafft: geschafft,
      jeder: jeder,
      kennung: kennung,
      glanz: {for (final MapEntry(:key, :value) in glanz.entries) if (value.isNotEmpty) key: [for (final i in value) ids[i]]},
    );
    final zuviel = runden.length + 1 - seiten;
    _setze({
      'leute': [for (final m in alle) m._schreibe()],
      'runden': [for (final alt in runden.skip(zuviel > 0 ? zuviel : 0)) alt._schreibe(), r._schreibe()],
      if (zuviel > 0) 'gefeiert': gefeiert - zuviel < 0 ? 0 : gefeiert - zuviel,
      'heute': _heute(tag, {...ids, for (final m in da) m.id}.toList()),
    });
  }

  void merkeBeifall(int runde, int beifall) => _setze({
    'runden': [for (final (i, r) in runden.indexed) (i == runde ? r.mitBeifall(beifall) : r)._schreibe()],
  });

  void aendere(Mitglied neu) => _setze({'leute': [for (final m in mitglieder) (m.id == neu.id ? neu : m)._schreibe()]});
}

/// Der Tag, zu dem ein Spiel gehört: Vor fünf Uhr früh ist es noch der Abend davor.
DateTime spieltag(DateTime jetzt) => jetzt.hour < 5 ? jetzt.subtract(const Duration(hours: 5)) : jetzt;
