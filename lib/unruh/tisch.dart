import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import 'haus.dart';
import 'schrank.dart';
import 'werk.dart';

enum Hausphase {
  /// Noch kein Schrank ausgesucht.
  leer,

  /// Der Schrank steht da: Wer geht hin, wer nimmt das Buch?
  vorher,
  spielt,

  /// Offen oder verklemmt.
  danach,
}

/// Ein Schrank und alle, die ihn öffnen wollen: eine Person davor, die anderen im Nebenzimmer mit dem Handbuch.
///
/// Züge: `sitz [Kennung, Name]…`, `plan Kennung Saat Sprache Fassung Wer`, `tausch Schritt Wer`, `bereit Schritt`,
/// `tu Schritt Nummer Fach Seite Rest [Werte]`, `aus Schritt`. Die Nummer steigt auf jedem Gerät mit jedem Handgriff, so gilt
/// keiner zweimal.
class Haustisch implements Tischregeln {
  Haustisch({this.allein = false, this.ohneNetz = false});

  /// Eine Person läuft zwischen beiden Zimmern hin und her.
  final bool allein;

  /// Das Handbuch liegt auf einem zweiten Gerät, das von diesem nichts weiß.
  final bool ohneNetz;

  static const hoechstens = 4;

  /// Zählt hoch, wenn sich an Regeln oder Schränken etwas ändert: Zwei Geräte müssen dasselbe bauen.
  static const fassung = 1;
  int get mindestens => allein || ohneNetz ? 1 : 2;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => phase == Hausphase.vorher || phase == Hausphase.spielt;

  Hausphase phase = Hausphase.leer;
  bool andereFassung = false;
  Schrank? schrank;
  late int _saat;

  /// In dieser Sprache schwatzt der Papagei, auch wenn jemand am Tisch eine andere eingestellt hat.
  String sprache = 'de';

  /// Wer vor dem Schrank steht.
  String amSchrank = '';
  final Set<String> _bereit = {};
  final Map<String, int> _taten = {};

  /// Was auf der Uhr stand, als zuletzt etwas geschah.
  int rest = 0;

  /// Die letzte Tat, damit jedes Gerät zeigen kann, was sie bewirkt hat.
  ({int nr, String von, int fach, Seite seite, List<int> was, Antwort antwort})? letzte;
  int _nr = 0;
  bool geschafft = false;

  /// So viele Schränke gingen heute an diesem Tisch schon auf.
  int offene = 0;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  @override
  int? platz(String wer) => switch (sitze.indexWhere((s) => s.$1 == wer)) { -1 => null, final i => i };
  bool bereit(String wer) => _bereit.contains(wer);

  /// Die Nummer für den nächsten Handgriff von diesem Gerät.
  int taten(String wer) => _taten[wer] ?? 0;
  bool get ruht => laeuft && sitze.length < mindestens;
  int get sterne => geschafft ? schrank!.sterne(rest) : 0;

  /// Die mit dem Handbuch, in fester Reihenfolge.
  List<String> get leser => [for (final (id, _) in sitze) if (id != amSchrank) id];

  /// Die Seiten, die diese Person hat.
  List<Werk> seitenVon(String wer) {
    final s = schrank;
    if (s == null) return const [];
    if (allein) return s.plan.seiten.where((w) => !w.zuZweit).toList();
    final i = leser.indexOf(wer);
    return i < 0 ? const [] : Schrank.verteile(s.plan.seiten, leser.length, _saat)[i];
  }

  List<int> get fehlen => phase == Hausphase.vorher ? [for (final (i, s) in sitze.indexed) if (!bereit(s.$1)) i] : const [];

  bool _darfSeite(String wer, Seite seite) => allein || ohneNetz ? seite == Seite.schrank || allein : (seite == Seite.schrank) == (wer == amSchrank);

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['plan', final int nr, final String plan, final int _, final String _, final int _, final String wer]:
        return nr == schritt && phase != Hausphase.spielt && sitzt(von) && sitzt(wer) && sitze.length >= mindestens && sitze.length <= hoechstens && Bauplan.von(plan) != null;
      case ['tausch', final int nr, final String wer]:
        return nr == schritt && phase == Hausphase.vorher && sitzt(von) && sitzt(wer) && wer != amSchrank;
      case ['bereit', final int nr]:
        return nr == schritt && phase == Hausphase.vorher && sitzt(von) && !ruht && !bereit(von);
      case ['tu', final int nr, final int zahl, final int fach, final int seite, final int rest, final List<Object?> was]:
        if (nr != schritt || phase != Hausphase.spielt || ruht || !sitzt(von) || zahl < taten(von) || rest < 0) return false;
        if (fach < 0 || fach >= schrank!.faecher.length || seite < 0 || seite > 1 || !was.every((w) => w is int)) return false;
        final f = schrank!.faecher[fach];
        return !f.fertig && _darfSeite(von, Seite.values[seite]) && f.darf(Seite.values[seite], was.cast<int>());
      case ['aus', final int nr]:
        // Nur die Uhr am Schrank zählt.
        return nr == schritt && phase == Hausphase.spielt && von == amSchrank;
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
        // Geht die Person vor dem Schrank, steht jemand anderes auf, und derselbe Schrank fängt noch einmal an.
        if (laeuft && !sitzt(amSchrank)) {
          amSchrank = sitze.first.$1;
          _baue(schrank!.plan);
        }
      case ['plan', _, final String plan, final int saat, final String sprache, final int fassung, final String wer]:
        andereFassung = fassung != Haustisch.fassung;
        _saat = saat;
        this.sprache = sprache;
        amSchrank = wer;
        _baue(Bauplan.von(plan)!);
      case ['tausch', _, final String wer]:
        amSchrank = wer;
        _bereit.clear();
      case ['bereit', _]:
        _bereit.add(z.von);
      case ['tu', _, final int zahl, final int fach, final int seite, final int rest, final List<Object?> was]:
        _taten[z.von] = zahl + 1;
        this.rest = rest;
        final s = Seite.values[seite], w = was.cast<int>(), a = schrank!.tu(fach, s, w, rest);
        letzte = (nr: ++_nr, von: z.von, fach: fach, seite: s, was: w, antwort: a);
        if (schrank!.offen || schrank!.zu) _ende(offen: schrank!.offen);
      case ['aus', _]:
        rest = 0;
        _ende(offen: false);
    }
    if (phase == Hausphase.vorher && !ruht && fehlen.isEmpty) {
      phase = Hausphase.spielt;
      schritt++;
    }
    return true;
  }

  void _baue(Bauplan plan) {
    schrank = Schrank(plan, _saat, verbunden: !allein && !ohneNetz, mehrZeit: allein ? 1.6 : 1);
    rest = schrank!.sekunden;
    letzte = null;
    geschafft = false;
    _bereit.clear();
    _taten.clear();
    phase = Hausphase.vorher;
    schritt++;
  }

  void _ende({required bool offen}) {
    geschafft = offen;
    if (offen) offene++;
    phase = Hausphase.danach;
    schritt++;
  }
}
