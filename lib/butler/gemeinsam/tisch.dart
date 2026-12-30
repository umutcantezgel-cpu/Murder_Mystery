import 'dart:math' as math;

import '../../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../aufgabe.dart' show Los;
import '../streich.dart';
import '../vorrat.dart';
import '../werk.dart';

enum Empfangsphase {
  /// Der nächste Gang: Wer hinten liegt, sucht das Zimmer aus.
  gang,

  /// Überall klingelt es zugleich, und alle haben dieselbe Aufgabe.
  klingel,

  /// Die Hauben gehen hoch.
  hauben,

  /// Wer am schnellsten war, spielt jemandem einen Streich.
  streich,
  ende,
}

/// Jemand im Dienst.
class Diener {
  Diener(this.id, this.name);
  final String id, name;
  int punkte = 0;

  /// Punkte aus der letzten Klingel, null bis es das erste Mal geklingelt hat oder wer gefehlt hat.
  int? dazu;
  int gespielt = 0, geschafft = 0, flink = 0;

  /// Streiche, auf die jemand hereinfiel, und welche, bei denen man selbst ruhig geblieben ist.
  int gelungen = 0, standhaft = 0;

  /// Flecken in diesem Gang.
  int flecken = 0;

  /// Das Handy schläft: Auf diese Person wartet niemand mehr, bis sie sich meldet.
  bool schlaeft = false;
}

/// Ein Streich, der bei der nächsten Klingel gilt.
typedef Anschlag = ({String von, String wen, Streich was});

/// Wofür es bei der letzten Klingel Punkte gab.
typedef Abrechnung = ({bool geschafft, bool flink, bool standhaft, bool hereingelegt});

/// „Großer Empfang“: Alle dienen zugleich, jeder am eigenen Gerät. Mehrere Gänge zu je ein paar Klingeln, am Ende ein Hauptgang.
///
/// Züge: `sitz [Kennung, Name]…`, `los Zahl Gänge Klingeln Streiche Fassung`, `da` (wieder wach), und mit der Nummer des
/// Schritts: `zimmer Nr`, `fertig Geschafft Tausendstel`, `streich Kennung Name`, `weiter` (die Zeit ist um).
class Empfangstisch implements Tischregeln {
  Empfangstisch({required this.vorrat});
  final Butlervorrat vorrat;

  static const mindestens = 2, hoechstens = 8;

  /// Kurz und lang: Gänge, und Klingeln in jedem davon.
  static const kurz = (3, 3), lang = (4, 4);

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Empfangsphase.ende;

  List<Diener> leute = const [];
  Empfangsphase phase = Empfangsphase.ende;
  int gaenge = 3, jeGang = 3;
  bool streiche = true, andereFassung = false;
  late int _saat;

  /// Welcher Gang, und welche Klingel darin. Der Hauptgang kommt nach dem letzten Gang.
  int gang = 0, klingel = 0;
  bool get haupt => gang == gaenge;
  int get anzahl => gaenge * jeGang + 1;
  int get nr => gang * jeGang + klingel;

  /// Wer das Zimmer aussucht, und welche zur Wahl stehen.
  String? waehler;
  List<int> zurWahl = const [];
  final _besucht = <int>{};
  int zimmer = -1;

  final _dran = <String>{};
  List<String> _auftraege = const [];
  String get aufgabe => _auftraege[klingel];

  final Map<String, (bool, int)> ergebnisse = {};
  Map<String, Abrechnung> abrechnung = const {};

  /// Wer den nächsten Streich spielt und womit.
  String? schelm;
  List<Streich> streichwahl = const [];
  Anschlag? anschlag;

  /// Bei wem die letzte Klingel ein Streich dabei war.
  Anschlag? war;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  Diener? diener(String wer) => leute.where((t) => t.id == wer).firstOrNull;
  Iterable<Diener> get _da => leute.where((t) => sitzt(t.id));
  bool get ruht => laeuft && (_da.length < mindestens || _da.every((t) => t.schlaeft));

  List<int> get fehlen => switch (phase) {
    Empfangsphase.gang => [?platz(waehler ?? '')],
    Empfangsphase.klingel => [for (final (i, t) in leute.indexed) if (sitzt(t.id) && !t.schlaeft && !ergebnisse.containsKey(t.id)) i],
    Empfangsphase.streich => [?platz(schelm ?? '')],
    Empfangsphase.hauben || Empfangsphase.ende => const [],
  };

  /// Die Besten zuerst; bei Gleichstand, wer öfter am schnellsten war.
  List<Diener> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : (a.flink != b.flink ? b.flink - a.flink : platz(a.id)! - platz(b.id)!));

  /// Wem man etwas antun darf: Niemanden trifft es zweimal hintereinander, und wer hinten liegt, hat Ruhe. Beides gilt nur,
  /// solange danach noch zwei zur Wahl stehen.
  List<Diener> get opfer {
    final wer = [for (final t in _da) if (t.id != schelm && !t.schlaeft) t];
    if (wer.length > 2) wer.removeWhere((t) => t.id == war?.wen);
    if (wer.length > 2) wer.remove(rangfolge.lastWhere(wer.contains));
    return wer;
  }

  int get schwer => haupt ? 1 : math.min(2, gang);
  double get tempo => haupt ? 1.1 : 1 + 0.13 * gang + 0.04 * klingel;

  /// Der Zufall für die laufende Klingel, überall derselbe.
  int get klingelsaat => _saat + 7919 * (nr + 1);
  Los get los => (schwer: schwer, z: math.Random(klingelsaat), worte: vorrat.worte);

  // --- Wie lange alles dauert ----------------------------------------------------------

  /// Sekunden, die das Klingelbrett steht. Am Anfang liest man noch, danach geht es schneller.
  double get brettzeit => haupt ? 4.6 : (nr == 0 ? 4.4 : gang == 0 ? 3.2 : 2.5) + (anschlag == null ? 0 : 0.9);

  /// Danach geht es auch ohne die weiter, die noch fehlen.
  double get frist => switch (phase) {
    Empfangsphase.gang => waehler == null ? 4.2 : 14,
    // Wer gemächlich dient, braucht um die Hälfte länger.
    Empfangsphase.klingel => brettzeit + baue(aufgabe, los).dauer / tempo * 1.5 + 5,
    Empfangsphase.hauben => 3.4 + 0.3 * leute.length,
    Empfangsphase.streich => 12,
    Empfangsphase.ende => 0,
  };

  // --- Züge ----------------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  /// Woran zwei Geräte merken, dass sie dieselben Aufgaben kennen.
  static String fassung() => '${kleine.length}.${hauptgaenge.length}.${Streich.values.length}';

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.every((x) => _sitz(x) != null);
      case ['da']:
        return laeuft && (diener(von)?.schlaeft ?? false);
      case ['los', int _, final int g, final int k, bool _, String _]:
        return !laeuft && sitzt(von) && sitze.length >= mindestens && sitze.length <= hoechstens && g > 0 && g <= 5 && k > 0 && k <= 5;
      // Die Uhr läuft auf jedem Gerät mit, auch auf der Bühne. Wer zuerst merkt, dass sie um ist, sagt es.
      case ['weiter', final int nr]:
        return laeuft && !ruht && nr == schritt;
      case [final String was, final int nr, ...final rest]:
        if (!laeuft || nr != schritt || ruht || !sitzt(von)) return false;
        return switch ((was, phase, rest)) {
          ('zimmer', Empfangsphase.gang, [final int i]) => von == waehler && i >= 0 && i < zurWahl.length,
          ('fertig', Empfangsphase.klingel, [bool _, final int ms]) => platz(von) != null && !ergebnisse.containsKey(von) && ms >= 0,
          ('streich', Empfangsphase.streich, [final String wen, final String art]) => von == schelm && opfer.any((t) => t.id == wen) && streichwahl.any((s) => s.name == art),
          _ => false,
        };
      default:
        return false;
    }
  }

  @override
  bool wende(Zug z) {
    if (!darf(z)) return false;
    switch (z.was) {
      case ['sitz', ...final wer]:
        _setze([for (final x in wer) _sitz(x)!]);
      case ['da']:
        diener(z.von)!.schlaeft = false;
      case ['los', final int saat, final int g, final int k, final bool mitStreichen, final String andere]:
        andereFassung = andere != fassung();
        _saat = saat;
        gaenge = g;
        jeGang = k;
        streiche = mitStreichen;
        leute = [for (final (id, name) in sitze) Diener(id, name)];
        _besucht.clear();
        _dran.clear();
        war = anschlag = null;
        abrechnung = const {};
        gang = -1;
        _neuerGang();
      case ['zimmer', _, final int i]:
        _betritt(zurWahl[i]);
      case ['fertig', _, final bool gut, final int ms]:
        ergebnisse[z.von] = (gut, ms);
        diener(z.von)!.schlaeft = false;
      case ['streich', _, final String wen, final String art]:
        anschlag = (von: z.von, wen: wen, was: Streich.values.byName(art));
        _naechsteKlingel();
      case ['weiter', _]:
        switch (phase) {
          case Empfangsphase.gang:
            _betritt(waehler == null ? -1 : zurWahl.first);
          case Empfangsphase.klingel:
            for (final i in fehlen) {
              leute[i].schlaeft = true;
            }
            _werte();
          case Empfangsphase.hauben:
            schelm == null ? _naechsteKlingel() : _geh(Empfangsphase.streich);
          case Empfangsphase.streich:
            _naechsteKlingel();
          case Empfangsphase.ende:
        }
    }
    _schau();
    return true;
  }

  void _setze(List<(String, String)> wer) {
    sitze = wer;
    if (!laeuft) return;
    for (final (id, name) in wer) {
      // Wer dazukommt, dient ab der nächsten Klingel mit.
      if (platz(id) == null && leute.length < hoechstens) leute = [...leute, Diener(id, name)..schlaeft = phase == Empfangsphase.klingel];
    }
  }

  void _geh(Empfangsphase wohin) {
    phase = wohin;
    schritt++;
  }

  void _neuerGang() {
    gang++;
    klingel = 0;
    zimmer = -1;
    if (gang > gaenge) return _geh(Empfangsphase.ende);
    for (final t in leute) {
      t.flecken = 0;
    }
    final z = math.Random(_saat + 104729 * (gang + 1));
    if (haupt) {
      waehler = null;
      zurWahl = const [];
      _auftraege = [hauptgaenge.keys.elementAt(z.nextInt(hauptgaenge.length))];
    } else {
      // Den ersten Gang bestellt irgendwer, danach immer, wer hinten liegt.
      final da = [for (final t in rangfolge) if (sitzt(t.id) && !t.schlaeft) t];
      waehler = da.isEmpty ? null : (gang == 0 ? da[z.nextInt(da.length)] : da.last).id;
      zurWahl = ([for (var i = 0; i < 8; i++) if (!_besucht.contains(i)) i]..shuffle(z)).take(3).toList();
      _auftraege = const [];
    }
    _geh(Empfangsphase.gang);
  }

  /// Alle Klingeln dieses Gangs kommen aus einem Zimmer, solange es dort noch etwas Neues zu tun gibt.
  void _betritt(int wohin) {
    if (!haupt) {
      zimmer = wohin < 0 ? zurWahl.first : wohin;
      _besucht.add(zimmer);
      final z = math.Random(_saat + 15485863 * (gang + 1)), neu = [for (final id in kleine) if (!_dran.contains(id)) id]..shuffle(z);
      hier(String id) => vorrat.auftraege[id]?.zimmer?.index == zimmer;
      _auftraege = [...neu.where(hier), ...neu.where((id) => !hier(id))].take(jeGang).toList();
      _dran.addAll(_auftraege);
    }
    _klingle();
  }

  void _klingle() {
    ergebnisse.clear();
    schelm = null;
    _geh(Empfangsphase.klingel);
  }

  void _naechsteKlingel() {
    schelm = null;
    klingel++;
    klingel < _auftraege.length ? _klingle() : _neuerGang();
  }

  /// Ein Wimpernschlag entscheidet nichts: Liegen mehrere so dicht beisammen, war es die Person, die hinten liegt.
  static const _wimper = 90;

  void _werte() {
    final gut = [for (final MapEntry(key: id, value: (geschafft, ms)) in ergebnisse.entries) if (geschafft) (diener(id)!, ms)]..sort((a, b) => a.$2 - b.$2);
    Diener? flink;
    if (gut.isNotEmpty) {
      final rang = rangfolge, gleich = [for (final (t, ms) in gut) if (ms - gut.first.$2 <= _wimper) t]..sort((a, b) => rang.indexOf(b) - rang.indexOf(a));
      flink = gleich.first;
    }
    final a = anschlag, opferdran = a != null && ergebnisse.containsKey(a.wen), neu = <String, Abrechnung>{};
    for (final t in leute) {
      final e = ergebnisse[t.id];
      if (e == null) {
        t.dazu = null;
        continue;
      }
      final steht = opferdran && a.wen == t.id && e.$1, legt = opferdran && a.von == t.id && !ergebnisse[a.wen]!.$1;
      neu[t.id] = (geschafft: e.$1, flink: t == flink, standhaft: steht, hereingelegt: legt);
      t
        ..gespielt += 1
        ..geschafft += e.$1 ? 1 : 0
        ..flecken += e.$1 ? 0 : 1
        ..flink += t == flink ? 1 : 0
        ..standhaft += steht ? 1 : 0
        ..gelungen += legt ? 1 : 0
        ..dazu = (e.$1 ? (haupt ? 3 : 1) : 0) + (t == flink ? 1 : 0) + (steht ? 1 : 0) + (legt ? 1 : 0)
        ..punkte += t.dazu!;
    }
    abrechnung = neu;
    war = a;
    anschlag = null;
    schelm = streiche && !haupt && flink != null ? flink.id : null;
    if (schelm != null) {
      if (opfer.isEmpty) {
        schelm = null;
      } else {
        final z = math.Random(_saat + 32452843 * (nr + 1)), davor = klingel + 1 >= jeGang && gang + 1 == gaenge;
        // Der Hauptgang hat seinen eigenen Takt, da brennt die Kerze niemandem schneller.
        streichwahl = ([for (final s in Streich.values) if (!(davor && s == Streich.eile)) s]..shuffle(z)).take(3).toList();
      }
    }
    _geh(Empfangsphase.hauben);
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (!laeuft || ruht) return;
    switch (phase) {
      case Empfangsphase.gang when waehler != null && !sitzt(waehler!):
        waehler = null;
      case Empfangsphase.klingel when fehlen.isEmpty && ergebnisse.isNotEmpty:
        _werte();
      case Empfangsphase.streich when !sitzt(schelm!):
        _naechsteKlingel();
      default:
    }
  }
}
