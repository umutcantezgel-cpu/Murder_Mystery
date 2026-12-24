import '../../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../spiel.dart';
import '../stand.dart' show entpacke;
import '../vorrat.dart';
import 'am_tisch.dart' show Tischregeln;

/// Was jemand eingestellt hat, bevor die Karten verteilt werden.
typedef Tischwahl = ({int runden, Set<Rundenart> arten});

/// „Das falsche Alibi“, jeder am eigenen Gerät.
///
/// Alles ändert sich nur durch Züge, darum steht nach denselben Zügen auf jedem Gerät dasselbe. Der Zufall kommt aus
/// einer Zahl, die mit dem ersten Zug für alle gilt: So teilt jedes Gerät dieselben Karten aus und zeigt nur die eigene.
///
/// `sitz [Kennung, Name]…` (wer gerade am Tisch sitzt), `los Zahl Runden [Arten] [Gehabtes] Vorrat`, und dann, immer mit
/// der Nummer des Schritts, zu dem sie gehören: `fertig`, `weiter`, `andere`, `genug`, `strich Punkte`,
/// `stimme Kennung`, `rate Nummer` und `ohne` (nicht länger warten).
class Alibitisch implements Tischregeln {
  Alibitisch({required this.vorrat});
  final Alibivorrat vorrat;

  @override
  List<(String, String)> sitze = const [];
  Alibispiel? spiel;

  /// Zählt mit allem, was den Tisch weiterbringt. Ein Zug zu einem alten Schritt kommt zu spät und gilt nicht.
  @override
  int schritt = 0;
  @override
  bool get laeuft => spiel != null && spiel!.phase != Alibiphase.ende;
  final Set<String> _fertig = {};

  /// Wer mitten in der Runde gegangen ist und das falsche Alibi mitgenommen hat; dann gab es neue Karten.
  String? mitgenommen;

  /// Jemand spielt mit einem anderen Vorrat an Orten und Fragen: Dann lägen auf jedem Gerät andere Karten.
  bool andereFassung = false;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  bool fertig(String wer) => _fertig.contains(wer);

  @override
  int? platz(String wer) => switch (spiel?.leute.indexWhere((t) => t.gast == wer)) { null || -1 => null, final i => i };
  bool _da(int platz) => !spiel!.leer.contains(platz);

  /// Hat in dieser Runde eine Karte.
  bool dabei(String wer) => switch (platz(wer)) { null => false, final i => spiel!.r.reihe.contains(i) };

  /// Zu zweit lohnt sich das Schwindeln nicht: Dann ruht das Spiel, bis wieder jemand kommt.
  bool get ruht => spiel != null && spiel!.phase != Alibiphase.ende && spiel!.leute.length - spiel!.leer.length < Alibispiel.mindestens;

  /// Auf wen der Tisch gerade wartet.
  List<int> get fehlen {
    final s = spiel;
    if (s == null) return const [];
    final spielen = [for (final i in s.r.reihe) if (_da(i)) i];
    return switch (s.phase) {
      Alibiphase.karten => [for (final i in spielen) if (!fertig(s.leute[i].gast)) i],
      Alibiphase.fragen => [?s.jetzt.wen],
      Alibiphase.zeichnen => [s.zeichnet],
      Alibiphase.beraten => [for (final i in spielen) if (s.r.stimmen[i] == null) i],
      Alibiphase.raten => [s.r.falsch],
      Alibiphase.stand => [for (var i = 0; i < s.leute.length; i++) if (_da(i) && !fertig(s.leute[i].gast)) i],
      _ => const [],
    };
  }

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };
  static final _punkte = RegExp(r'^([0-9a-z]{4}){1,1500}$');

  /// Sieht aus wie ein gepackter Strich.
  static bool lesbar(String punkte) => _punkte.hasMatch(punkte);

  /// Woran zwei Geräte merken, dass sie denselben Vorrat haben.
  static String fassung(Alibivorrat v) => [v.orte.length, for (final f in v.fragen.values) f.length, for (final m in v.motive) m.motive.length].join('.');

  /// Darf [z] jetzt geschehen?
  @override
  bool darf(Zug z) {
    final s = spiel, von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int runden, final List<Object?> arten, final List<Object?> gehabt, String _]:
        return (s == null || s.phase == Alibiphase.ende) &&
            sitzt(von) &&
            sitze.length >= Alibispiel.mindestens &&
            sitze.length <= Alibispiel.hoechstens &&
            runden > 0 &&
            runden < 20 &&
            arten.isNotEmpty &&
            arten.every(Rundenart.values.asNameMap().containsKey) &&
            gehabt.every((g) => g is String);
      case [final String was, final int nr, ...final rest]:
        if (s == null || nr != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von), mit = dabei(von);
        return switch ((was, s.phase, rest)) {
          ('fertig', Alibiphase.karten, []) => mit && !fertig(von),
          ('fertig', Alibiphase.stand, []) => i != null && !fertig(von),
          ('weiter' || 'andere', Alibiphase.fragen, []) => mit,
          ('genug', Alibiphase.fragen, []) => mit && s.genug,
          ('strich', Alibiphase.zeichnen, [final String punkte]) => i == s.zeichnet && lesbar(punkte),
          ('stimme', Alibiphase.beraten, [final String fuer]) => mit && s.r.stimmen[i!] == null && fuer != von && dabei(fuer),
          ('rate', Alibiphase.raten, [final int x]) => i == s.r.falsch && s.r.auswahl.contains(x),
          // Wer selbst noch gebraucht wird, kann nicht über die anderen hinweggehen.
          ('ohne', Alibiphase.karten || Alibiphase.zeichnen || Alibiphase.beraten || Alibiphase.raten || Alibiphase.stand, []) => i != null && !fehlen.contains(i),
          _ => false,
        };
      default:
        return false;
    }
  }

  /// Führt [z] aus. `false`, wenn der Zug nicht passt; dann ist nichts geschehen, und zwar auf keinem Gerät.
  @override
  bool wende(Zug z) {
    if (!darf(z)) return false;
    final s = spiel;
    switch (z.was) {
      case ['sitz', ...final wer]:
        _setze([for (final x in wer) _sitz(x)!]);
      case ['los', final int saat, final int runden, final List<Object?> arten, final List<Object?> gehabt, final String vorratsfassung]:
        andereFassung = vorratsfassung != fassung(vorrat);
        spiel = Alibispiel(
          leute: [for (final (id, name) in sitze) Teilnehmer(id, name)],
          runden: runden,
          arten: {for (final a in arten) Rundenart.values.byName(a! as String)},
          vorrat: vorrat,
          saat: saat,
          gehabt: gehabt.cast<String>(),
        );
        mitgenommen = null;
        _teileAus();
      case ['fertig', _]:
        _fertig.add(z.von);
      case ['weiter', _]:
        s!.naechsteFrage();
        _neu();
      case ['andere', _]:
        s!.andereFrage();
        _neu();
      case ['genug', _]:
        s!.genugGefragt();
        _neu();
      case ['strich', _, final String punkte]:
        s!.zeichne(entpacke(punkte));
        _neu();
      case ['stimme', _, final String fuer]:
        s!.r.stimmen[platz(z.von)!] = platz(fuer);
      case ['rate', _, final int was]:
        s!
          ..rate(was)
          ..nachDemRaten();
        _neu();
      case ['ohne', _]:
        _ohne(s!);
    }
    _schau();
    return true;
  }

  void _setze(List<(String, String)> wer) {
    sitze = wer;
    final s = spiel;
    if (s == null) return;
    for (final (id, name) in wer) {
      if (platz(id) == null && s.leute.length < Alibispiel.hoechstens && s.phase != Alibiphase.ende) s.setzDazu(Teilnehmer(id, name));
    }
    s.leer
      ..clear()
      ..addAll([for (final (i, t) in s.leute.indexed) if (!sitzt(t.gast)) i]);
  }

  void _teileAus() {
    spiel!.beginne();
    _neu();
  }

  void _neu() {
    schritt++;
    _fertig.clear();
  }

  /// Nicht länger warten.
  void _ohne(Alibispiel s) {
    switch (s.phase) {
      case Alibiphase.karten:
        s.alleGemerkt();
        _neu();
      case Alibiphase.zeichnen:
        s.keinStrich();
        _neu();
      case Alibiphase.beraten:
        _zaehle(s);
      case Alibiphase.raten:
        s.nachDemRaten();
        _neu();
      case Alibiphase.stand:
        _naechste(s);
      default:
    }
  }

  void _zaehle(Alibispiel s) {
    s
      ..stimmtAb()
      ..zaehleAus()
      ..nachDemAuftritt();
    _neu();
  }

  void _naechste(Alibispiel s) {
    mitgenommen = null;
    s.weiter();
    s.phase == Alibiphase.ende ? _neu() : _teileAus();
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    final s = spiel;
    if (s == null || s.phase == Alibiphase.ende || ruht) return;
    final offen = s.phase.index < Alibiphase.stimmen.index;
    if (offen && !_da(s.r.falsch)) {
      mitgenommen = s.leute[s.r.falsch].name;
      s.neueKarten();
      return _teileAus();
    }
    // Wer gegangen ist, wird nicht mehr gefragt und muss nicht mehr zeichnen.
    while (s.phase == Alibiphase.fragen && s.jetzt.wen != null && !_da(s.jetzt.wen!)) {
      s.naechsteFrage();
      _neu();
    }
    while (s.phase == Alibiphase.zeichnen && !_da(s.zeichnet)) {
      s.keinStrich();
      _neu();
    }
    switch (s.phase) {
      case Alibiphase.karten when fehlen.isEmpty:
        s.alleGemerkt();
        _neu();
        _schau();
      case Alibiphase.beraten when fehlen.isEmpty:
        _zaehle(s);
        _schau();
      case Alibiphase.raten when !_da(s.r.falsch):
        s.nachDemRaten();
        _neu();
      case Alibiphase.stand when fehlen.isEmpty:
        _naechste(s);
      default:
    }
  }
}
