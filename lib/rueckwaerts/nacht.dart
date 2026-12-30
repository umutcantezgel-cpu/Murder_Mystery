import 'dart:math' as math;

import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import 'aufgabe.dart';
import 'aufgaben/telefon.dart' show Gespraech;
import 'vorrat.dart' show Nachtplan, Nachtvorrat;
import 'werkstatt.dart';

enum Nachtphase {
  aufbau,

  /// Oma erzählt, was heute zurückkommt.
  vorher,

  /// Vor einer Tür: Wer tut hier was?
  karte,
  spiel,

  /// Jemand im Haus sitzt aufrecht im Bett.
  wach,
  morgen,
}

/// Eine Nacht im fremden Haus. Sie ändert sich nur durch Züge, darum steht auf jedem Gerät dasselbe.
///
/// Zwei sind im Zimmer. Wer dazu noch mitspielt, sitzt am Bett und summt, damit weitergeschlafen wird.
class Nachttisch implements Tischregeln {
  Nachttisch(this._gespraech);
  final Gespraech Function(String kennung, int saat) _gespraech;

  /// Oma Dietrich am Funkgerät, wenn man allein spielt.
  static const oma = 'oma';
  static const hoechstens = 4;

  /// Ab so viel Lärm wacht jemand auf, und so viel bleibt danach in der Luft.
  static const grenze = 8, nachWecken = 3;

  @override
  List<(String, String)> sitze = const [];

  /// Wer in dieser Nacht dabei ist, höchstens vier.
  List<(String, String)> leute = const [];

  /// Zählt die Nächte dieser Runde.
  int spiel = 0;
  Nachtplan plan = (kennung: '', saat: 0, stationen: const []);
  bool andereFassung = false;

  Nachtphase phase = Nachtphase.aufbau;
  int station = 0;
  Aufgabe? aufgabe;
  int laerm = 0, weckt = 0, hilfen = 0;

  /// Nummer des Weckrufs und was darauf geantwortet wurde.
  int weckruf = 0;
  int? antwort;
  final Set<int> bereit = {};
  final Map<int, int> _zuletzt = {}, _gesummt = {};

  @override
  int schritt = 0;
  @override
  bool get laeuft => phase != Nachtphase.aufbau && phase != Nachtphase.morgen;

  @override
  int? platz(String wer) => switch (leute.indexWhere((l) => l.$1 == wer)) { < 0 => null, final i => i };
  bool sitzt(String wer) => wer == oma || sitze.any((s) => s.$1 == wer);

  /// Jemand ist gerade nicht da. Zu zweit geht es dann nicht weiter.
  bool get ruht => laeuft && leute.any((l) => !sitzt(l.$1));

  (Art, int) get zimmer => (Art.values[plan.stationen[station] ~/ 10], plan.stationen[station] % 10);
  bool get allein => leute.any((l) => l.$1 == oma);

  /// Null und eins sind im Zimmer, wer mehr hat, sitzt am Bett. Von Zimmer zu Zimmer wird gewechselt.
  int rolle(int platz, [int? station]) {
    final s = station ?? this.station;
    if (allein) {
      final mensch = (Art.values[plan.stationen[s] ~/ 10].allein) ?? (s + plan.saat) % 2;
      return leute[platz].$1 == oma ? 1 - mensch : mensch;
    }
    return (platz - s - plan.saat) % leute.length;
  }

  /// Wer in Rolle [r] ist.
  int wer(int r, [int? station]) => [for (var i = 0; i < leute.length; i++) i].firstWhere((i) => rolle(i, station) == r);

  /// Auf wen vor der Tür noch gewartet wird.
  List<int> get fehlen => phase == Nachtphase.vorher || phase == Nachtphase.karte ? [for (var i = 0; i < leute.length; i++) if (!bereit.contains(i) && leute[i].$1 != oma) i] : const [];

  int get sterne => math.max(1, 3 - weckt - hilfen);
  int zuletzt(int rolle) => _zuletzt[rolle] ?? 0;
  int gesummt(int platz) => _gesummt[platz] ?? 0;

  @override
  bool darf(Zug z) {
    final ich = platz(z.von);
    switch (z.was) {
      case ['sitz', ...]:
        return true;
      case ['los', final String kennung, int _, final String fassung, final List<Object?> stationen]:
        if (laeuft && !ruht && !andereFassung || kennung.isEmpty || fassung.isEmpty) return false;
        return sitze.any((s) => s.$1 == z.von) && sitze.length + (sitze.any((s) => s.$1 == oma) ? 1 : 0) >= 2 && Nachtvorrat.gueltig(stationen);
      case ['weiter', final int s, final int weckt, final int hilfen]:
        // Allein geht es am nächsten Tag vor derselben Tür weiter.
        return allein && phase == Nachtphase.vorher && s > 0 && s < plan.stationen.length && weckt >= 0 && hilfen >= 0;
      case ['bereit', final int s]:
        return s == schritt && ich != null && fehlen.contains(ich);
      case ['ohne', final int s]:
        return s == schritt && ich != null && bereit.contains(ich) && fehlen.isNotEmpty;
      case ['tu', final int s, final int n, ...final was]:
        if (ich == null || s != station || phase != Nachtphase.spiel && phase != Nachtphase.wach) return false;
        final r = rolle(ich);
        if (r > 1 || n <= zuletzt(r)) return false;
        return was.firstOrNull == 'laut' ? was.length == 2 && was[1] is int && (was[1]! as int) > 0 && (was[1]! as int) <= 4 : aufgabe!.darf(r, was);
      case ['summ', final int s, final int n]:
        return ich != null && s == station && phase == Nachtphase.spiel && rolle(ich) > 1 && n == gesummt(ich) + 1;
      case ['sag', final int s, final int was]:
        return s == schritt && phase == Nachtphase.wach && ich != null && was >= 0 && was < 3;
      case ['hilfe', final int s]:
        return s == schritt && phase == Nachtphase.spiel && ich != null;
    }
    return false;
  }

  @override
  bool wende(Zug z) {
    if (!darf(z)) return false;
    final ich = platz(z.von);
    switch (z.was) {
      case ['sitz', ...final wer]:
        sitze = [for (final w in wer) if (w case [final String id, final String name]) (id, name)];
      case ['los', final String kennung, final int saat, final String fassung, final List<Object?> stationen]:
        leute = sitze.take(hoechstens).toList();
        plan = (kennung: kennung, saat: saat, stationen: stationen.cast<int>());
        andereFassung = fassung != Nachtvorrat.fassung;
        spiel++;
        station = laerm = weckt = hilfen = 0;
        aufgabe = null;
        _neu(Nachtvorrat.istUebung(kennung) || Nachtvorrat.istHaende(kennung) ? Nachtphase.karte : Nachtphase.vorher);
      case ['weiter', final int s, final int w, final int h]:
        station = s;
        weckt = w;
        hilfen = h;
        _neu(Nachtphase.karte);
      case ['bereit', _]:
        bereit.add(ich!);
        if (fehlen.isEmpty) _hinein();
      case ['ohne', _]:
        _hinein();
      case ['tu', _, final int n, ...final was]:
        final r = rolle(ich!);
        _zuletzt[r] = n;
        final laut = was.first == 'laut' ? was[1]! as int : aufgabe!.tu(r, was);
        laerm += laut;
        if (aufgabe!.fertig) {
          _weiter();
        } else if (laerm >= grenze && Nachtvorrat.istHaende(plan.kennung)) {
          // Mitten in einem Kapitel schläft hier niemand.
          laerm = 0;
          weckt++;
        } else if (laerm >= grenze && phase == Nachtphase.spiel) {
          weckt++;
          antwort = null;
          weckruf = plan.saat + weckt + station;
          _neu(Nachtphase.wach);
        }
      case ['summ', _, final int n]:
        _gesummt[ich!] = n;
        laerm = math.max(0, laerm - 1);
      case ['sag', _, final int was]:
        antwort = was;
        laerm = nachWecken;
        _neu(Nachtphase.spiel);
      case ['hilfe', _]:
        hilfen++;
        _weiter();
    }
    return true;
  }

  void _hinein() {
    if (phase == Nachtphase.vorher) return _neu(Nachtphase.karte);
    final (art, stufe) = zimmer;
    aufgabe = baueAufgabe(art, plan.saat + 977 * station, stufe, () => _gespraech(plan.kennung, plan.saat));
    antwort = null;
    _zuletzt.clear();
    _gesummt.clear();
    _neu(Nachtphase.spiel);
  }

  /// Im nächsten Zimmer ist es erst einmal wieder etwas stiller.
  void _weiter() {
    laerm = math.max(0, laerm - 3);
    if (station + 1 >= plan.stationen.length) return _neu(Nachtphase.morgen);
    station++;
    _neu(Nachtphase.karte);
  }

  void _neu(Nachtphase p) {
    phase = p;
    bereit.clear();
    schritt++;
  }
}
