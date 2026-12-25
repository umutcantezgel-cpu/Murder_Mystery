import 'dart:math' as math;

import '../../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import '../gesicht.dart';
import '../tischrunde.dart' show Vorgabenstapel;
import '../vorrat.dart';

enum Zeugenphase {
  /// Eine Person sieht den Zug, die anderen warten.
  zug,

  /// Sie beschreibt, alle anderen bauen, jeder für sich.
  bauen,

  /// Alle Bilder hängen neben dem echten.
  galerie,
  ende,
}

/// Jemand am Bahnübergang.
class Mitzeuge {
  Mitzeuge(this.id, this.name);
  final String id, name;
  int punkte = 0;

  /// Punkte aus der letzten Runde; `null`, wer nicht dabei war.
  int? dazu;

  /// Teile, die andere nach der eigenen Beschreibung richtig hatten, und wie viele es hätten sein können.
  int beschrieben = 0, beschriebenVon = 0;
  int gebaut = 0, gebautVon = 0;
}

/// Eine fertige Runde fürs Album.
typedef Zeugenrunde = ({Gesicht ziel, String zeuge, int vorgabe, Map<String, Gesicht> bilder});

/// „Der Augenzeuge“, jeder am eigenen Gerät: Reihum sieht eine Person den Zug und beschreibt, alle anderen bauen zugleich.
///
/// Züge: `sitz [Kennung, Name]…`, `los Zahl Male Sekunden [Gehabtes] Fassung [Am Fenster]`, und dann, immer mit der Nummer
/// des Schritts: `andere` (neue Regel), `gesehen`, `bild Kennung`, `fertig` und `ohne` (nicht länger warten).
class Zeugentisch implements Tischregeln {
  Zeugentisch({required this.vorrat});
  final Zeugenvorrat vorrat;

  static const mindestens = 2, hoechstens = 8;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Zeugenphase.ende;

  List<Mitzeuge> leute = const [];
  Zeugenphase phase = Zeugenphase.ende;

  /// Wer nacheinander am Fenster sitzt, und wie weit es schon ist.
  List<String> reihe = const [];
  int runde = 0, sekunden = 90;
  late Gesicht ziel;
  int vorgabe = 0;
  final Map<String, Gesicht> bilder = {};
  final List<Zeugenrunde> album = [];
  final Set<String> _fertig = {};
  late int _saat;
  bool _feste = false;
  late Vorgabenstapel _stapel;

  /// Wer am Fenster saß und mitten in der Runde gegangen ist.
  String? gegangen;

  /// Jemand spielt mit einem anderen Vorrat an Regeln oder Teilen.
  bool andereFassung = false;

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  bool fertig(String wer) => _fertig.contains(wer);
  List<int> get gehabt => _stapel.gehabt;
  String get zeuge => reihe[runde];
  bool istZeuge(String wer) => laeuft && zeuge == wer;

  /// Zu zweit spielt man miteinander, nicht gegeneinander.
  bool get zuZweit => leute.length == 2;

  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  Iterable<int> get _da => [for (final (i, t) in leute.indexed) if (sitzt(t.id)) i];
  bool get ruht => laeuft && _da.length < mindestens;

  /// Auf wen der Tisch gerade wartet.
  List<int> get fehlen => switch (phase) {
    Zeugenphase.zug => [platz(zeuge)!],
    Zeugenphase.bauen => [for (final i in _da) if (leute[i].id != zeuge && !bilder.containsKey(leute[i].id)) i],
    Zeugenphase.galerie => [for (final i in _da) if (!fertig(leute[i].id)) i],
    Zeugenphase.ende => const [],
  };

  /// Die Besten zuerst; bei Gleichstand entscheidet, wer genauer gebaut hat.
  List<Mitzeuge> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : b.gebaut - a.gebaut);

  /// So viele Punkte wären je Person zu holen gewesen.
  int get hoechstpunkte => math.max(1, reihe.length) * Gesicht.hoechstens;

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  /// Woran zwei Geräte merken, dass sie denselben Vorrat haben.
  static String fassung(Zeugenvorrat v) => [v.vorgaben.length, v.gesucht.length, for (final g in Griff.values) g.teile].join('.');

  /// Nur wer dieselbe Person nachbaut, hat hingehört: Haut und Gesicht stehen fest.
  Gesicht? _bild(String kennung) => switch (Gesicht.lies(kennung)) { final g? when g.weiblich == ziel.weiblich && g.haut == ziel.haut => g, _ => null };

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int male, final int zeit, final List<Object?> gehabt, String _, ...final am]:
        return (am.isEmpty || (am.single as List).every((x) => x is String && sitzt(x))) && !laeuft && sitzt(von) && sitze.length >= mindestens && sitze.length <= hoechstens && male > 0 && male < 6 && zeit >= 20 && zeit <= 600 && gehabt.every((g) => g is int);
      case [final String was, final int nr, ...final rest]:
        if (!laeuft || nr != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        return switch ((was, phase, rest)) {
          ('andere' || 'gesehen', Zeugenphase.zug, []) => von == zeuge,
          ('bild', Zeugenphase.bauen, [final String kennung]) => i != null && von != zeuge && !bilder.containsKey(von) && _bild(kennung) != null,
          ('fertig', Zeugenphase.galerie, []) => i != null && !fertig(von),
          // Wer selbst noch gebraucht wird, kann nicht über die anderen hinweggehen.
          ('ohne', _, []) => i != null && !fehlen.contains(i),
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
      case ['los', final int saat, final int male, final int zeit, final List<Object?> gehabt, final String vorratsfassung, ...final am]:
        andereFassung = vorratsfassung != fassung(vorrat);
        _saat = saat;
        sekunden = zeit;
        leute = [for (final (id, name) in sitze) Mitzeuge(id, name)];
        final wer = [for (final t in leute) t.id]..shuffle(math.Random(saat));
        // Als Nummer in einem größeren Spiel steht schon fest, wer am Fenster sitzt.
        _feste = am.isNotEmpty;
        reihe = _feste ? (am.single! as List).cast<String>() : [for (var i = 0; i < male; i++) ...wer];
        _stapel = Vorgabenstapel(vorrat.vorgaben.length, gehabt.cast<int>(), math.Random(saat));
        album.clear();
        runde = -1;
        gegangen = null;
        _naechste();
      case ['andere', _]:
        vorgabe = _stapel.zieh();
      case ['gesehen', _]:
        _geh(Zeugenphase.bauen);
      case ['bild', _, final String kennung]:
        bilder[z.von] = _bild(kennung)!;
      case ['fertig', _]:
        _fertig.add(z.von);
      case ['ohne', _]:
        switch (phase) {
          case Zeugenphase.zug:
            _naechste();
          case Zeugenphase.bauen:
            _werte();
          case Zeugenphase.galerie:
            _naechste();
          case Zeugenphase.ende:
        }
    }
    _schau();
    return true;
  }

  void _setze(List<(String, String)> wer) {
    sitze = wer;
    if (!laeuft) return;
    // Wer dazukommt, baut sofort mit und sitzt später selbst einmal am Fenster.
    for (final (id, name) in wer) {
      if (platz(id) == null && leute.length < hoechstens) {
        leute = [...leute, Mitzeuge(id, name)];
        if (!_feste) reihe = [...reihe, id];
      }
    }
  }

  void _geh(Zeugenphase wohin) {
    phase = wohin;
    schritt++;
    _fertig.clear();
  }

  void _naechste() {
    do {
      runde++;
    } while (runde < reihe.length && !sitzt(reihe[runde]));
    if (runde >= reihe.length) return _geh(Zeugenphase.ende);
    ziel = Gesicht.zufall(math.Random(_saat + 7919 * (runde + 1)));
    vorgabe = _stapel.zieh();
    bilder.clear();
    for (final t in leute) {
      t.dazu = null;
    }
    _geh(Zeugenphase.zug);
  }

  /// Wer beschrieben hat, bekommt so viel, wie die anderen im Schnitt getroffen haben.
  void _werte() {
    var summe = 0;
    for (final MapEntry(key: id, value: b) in bilder.entries) {
      final n = b.treffer(ziel);
      summe += n;
      leute[platz(id)!]
        ..dazu = n
        ..punkte += n
        ..gebaut += n
        ..gebautVon += Gesicht.hoechstens;
    }
    if (bilder.isNotEmpty) {
      final n = (summe / bilder.length).round();
      leute[platz(zeuge)!]
        ..dazu = n
        ..punkte += n
        ..beschrieben += summe
        ..beschriebenVon += bilder.length * Gesicht.hoechstens;
    }
    album.add((ziel: ziel, zeuge: zeuge, vorgabe: vorgabe, bilder: {...bilder}));
    _geh(Zeugenphase.galerie);
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (!laeuft || ruht) return;
    switch (phase) {
      case Zeugenphase.zug || Zeugenphase.bauen when !sitzt(zeuge):
        gegangen = leute[platz(zeuge)!].name;
        _naechste();
        _schau();
      case Zeugenphase.bauen when fehlen.isEmpty:
        bilder.isEmpty ? _naechste() : _werte();
        gegangen = null;
      case Zeugenphase.galerie when fehlen.isEmpty:
        gegangen = null;
        _naechste();
      default:
    }
  }
}
