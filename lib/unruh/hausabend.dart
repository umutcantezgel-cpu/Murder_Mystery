import 'dart:math' as math;

import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import 'haus.dart';
import 'tisch.dart';

enum Abendstand {
  /// Noch kein Schrank ausgesucht.
  leer,
  laeuft,

  /// Offen, verklemmt, oder die anderen waren schneller.
  danach,
}

/// „Das Haus Unruh“ mit mehreren Geräten: bis zu vier Leute an einem Schrank, oder zwei Mannschaften um die Wette an zwei
/// gleichen. Jede Mannschaft hat ihren eigenen [Haustisch].
///
/// Züge: `sitz [Kennung, Name]…`, `plan Schritt Kennung Saat Sprache Fassung [[Kennung…]…]` (wer in einer Mannschaft zuerst
/// steht, geht an den Schrank), `h Lauf Mannschaft …` (gehört dem Haustisch), und als Nummer in einem Programm nach dem
/// Ergebnis `bereit Schritt` und `ohne Schritt`.
class Hausabend implements Tischregeln {
  Hausabend({this.imProgramm = false});

  /// Eine Nummer im bunten Abend: ein einziger Schrank, und nach dem Ergebnis sagen alle, dass es weitergehen kann.
  final bool imProgramm;

  static const mindestens = 2, hoechstens = 2 * Haustisch.hoechstens;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => phase == Abendstand.laeuft || imProgramm && phase == Abendstand.danach;

  Abendstand phase = Abendstand.leer;
  bool andereFassung = false;

  /// Zählt die Schränke dieses Abends.
  int lauf = 0;

  /// Je Mannschaft ein Tisch und alle seine Züge.
  List<Haustisch> tische = const [];
  List<List<Zug>> zuege = const [];

  /// Die Mannschaft, deren Schrank offen ist.
  int? sieger;
  final Map<String, int> _dran = {};
  final Set<String> _bereit = {};

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  @override
  int? platz(String wer) => switch (sitze.indexWhere((s) => s.$1 == wer)) { -1 => null, final i => i };
  bool bereit(String wer) => _bereit.contains(wer);
  bool get ruht => sitze.length < mindestens;
  bool get wettlauf => tische.length > 1;

  /// Zu welcher Mannschaft jemand gehört.
  int? mannschaft(String wer) => switch (tische.indexWhere((t) => t.sitzt(wer))) { -1 => null, final i => i };

  /// Auf wen das Programm nach dem Ergebnis noch wartet.
  List<int> get fehlen => imProgramm && phase == Abendstand.danach ? [for (final (i, s) in sitze.indexed) if (!bereit(s.$1)) i] : const [];

  /// Mischt alle durch: bei [zwei] in zwei Hälften, sonst alle zusammen. Mit derselben [saat] kommt immer dasselbe heraus.
  List<List<String>> mische({required bool zwei, required int saat}) {
    final wer = [for (final (id, _) in sitze) id]..shuffle(math.Random(saat)), haelfte = zwei ? (wer.length / 2).ceil() : wer.length;
    return stelleAuf([wer.sublist(0, haelfte), if (zwei) wer.sublist(haelfte)]);
  }

  /// Stellt in jeder Mannschaft nach vorn, wer bisher am seltensten am Schrank stand.
  List<List<String>> stelleAuf(List<List<String>> teams) => [
    for (final t in teams)
      if (t.reduce((a, b) => (_dran[b] ?? 0) < (_dran[a] ?? 0) ? b : a) case final vorn) [vorn, ...t.where((id) => id != vorn)],
  ];

  /// Was der Schrank im bunten Abend wert ist: fünf für alle, die ihn aufbekommen haben, sonst einen oder zwei fürs Mühen.
  Map<String, int> get punkte => {
    for (final (i, t) in tische.indexed)
      for (final (id, _) in t.sitze) id: i == sieger ? 5 : (t.faecherOffen * 2 >= t.schrank!.faecher.length ? 2 : 1),
  };

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  /// Alle, die da sind, jede Person genau einmal, und keine Mannschaft zu klein oder zu groß.
  bool _geht(List<Object?> teams) {
    if (teams.isEmpty || teams.length > 2 || !teams.every((t) => t is List && t.length >= 2 && t.length <= Haustisch.hoechstens)) return false;
    final alle = [for (final t in teams) ...t! as List];
    return alle.length == sitze.length && alle.toSet().length == alle.length && alle.every((id) => id is String && sitzt(id));
  }

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['plan', final int nr, final String plan, final int _, final String _, final int _, final List<Object?> teams]:
        return nr == schritt && (imProgramm ? lauf == 0 : phase != Abendstand.laeuft) && sitzt(von) && Bauplan.von(plan) != null && _geht(teams);
      case ['h', final int welcher, final int m, final String was, ...final rest]:
        return phase == Abendstand.laeuft && welcher == lauf && m >= 0 && m < tische.length && const {'tausch', 'bereit', 'ohne', 'tu', 'aus'}.contains(was) && tische[m].darf((von: von, was: [was, ...rest]));
      case ['bereit', final int nr]:
        return nr == schritt && imProgramm && phase == Abendstand.danach && sitzt(von) && !bereit(von);
      case ['ohne', final int nr]:
        return nr == schritt && imProgramm && phase == Abendstand.danach && sitzt(von) && bereit(von);
      default:
        return false;
    }
  }

  @override
  bool wende(Zug z) {
    if (!darf(z)) return false;
    switch (z.was) {
      case ['sitz', ...final wer]:
        sitze = [for (final x in wer) _sitz(x)!];
        if (phase == Abendstand.laeuft) _rueckeZusammen();
      case ['plan', _, final String plan, final int saat, final String sprache, final int fassung, final List<Object?> teams]:
        andereFassung = fassung != Haustisch.fassung;
        tische = [for (final _ in teams) Haustisch(haelt: true)];
        zuege = [for (final _ in teams) []];
        sieger = null;
        lauf++;
        phase = Abendstand.laeuft;
        schritt++;
        for (final (m, t) in teams.indexed) {
          final leute = (t! as List).cast<String>();
          _setze(m, leute.toSet());
          _innen(m, (von: leute.first, was: ['plan', 0, plan, saat, sprache, fassung, leute.first]));
        }
      case ['h', _, final int m, ...final was]:
        _innen(m, (von: z.von, was: was));
      case ['bereit', _]:
        _bereit.add(z.von);
      case ['ohne', _]:
        _bereit.addAll([for (final (id, _) in sitze) id]);
    }
    _schau();
    return true;
  }

  void _innen(int m, Zug z) {
    if (tische[m].wende(z)) zuege[m].add(z);
  }

  /// Setzt genau diese Leute an einen Tisch, in der Reihenfolge der Runde.
  void _setze(int m, Set<String> wer) => _innen(m, (von: '', was: ['sitz', for (final (id, name) in sitze) if (wer.contains(id)) [id, name]]));

  /// Jemand kam oder ging. Wer neu ist, hilft der kleineren Mannschaft; wer allein übrig ist, geht zur anderen hinüber.
  void _rueckeZusammen() {
    final wer = [for (final t in tische) {for (final (id, _) in t.sitze) if (sitzt(id)) id}];
    bool platz(int m) => tische[m].laeuft && wer[m].length < Haustisch.hoechstens;
    for (final (id, _) in sitze) {
      if (wer.any((w) => w.contains(id))) continue;
      final frei = [for (var m = 0; m < wer.length; m++) if (platz(m)) wer[m]]..sort((a, b) => a.length - b.length);
      frei.firstOrNull?.add(id);
    }
    for (final (m, w) in wer.indexed) {
      if (wettlauf && !ruht && tische[m].laeuft && w.length < Haustisch.zuZweit) {
        if (platz(1 - m) && wer[1 - m].isNotEmpty) {
          wer[1 - m].addAll(w);
          w.clear();
        }
        _innen(m, (von: '', was: ['ab', tische[m].schritt]));
      }
    }
    for (final (m, w) in wer.indexed) {
      _setze(m, w);
    }
  }

  /// Was von selbst geschieht: das gemeinsame Los, und das Ende, sobald ein Schrank offen ist.
  void _schau() {
    if (phase == Abendstand.danach) {
      if (!imProgramm || ruht || fehlen.isNotEmpty) return;
      phase = Abendstand.leer;
      schritt++;
      return;
    }
    if (phase != Abendstand.laeuft) return;
    final wartend = [for (final (m, t) in tische.indexed) if (t.phase == Hausphase.vorher) m];
    if (wartend.isNotEmpty && wartend.every((m) => !tische[m].ruht && tische[m].fehlen.isEmpty)) {
      for (final m in wartend) {
        _innen(m, (von: '', was: ['fang', tische[m].schritt]));
      }
    }
    final offen = tische.indexWhere((t) => t.phase == Hausphase.danach && t.geschafft);
    if (offen >= 0) {
      sieger = offen;
      for (final (m, t) in tische.indexed) {
        if (t.laeuft) _innen(m, (von: '', was: ['ab', t.schritt]));
      }
    }
    if (tische.any((t) => t.laeuft)) return;
    for (final t in tische) {
      _dran[t.amSchrank] = (_dran[t.amSchrank] ?? 0) + 1;
    }
    _bereit.clear();
    phase = Abendstand.danach;
    schritt++;
  }
}
