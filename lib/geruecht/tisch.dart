import 'dart:math' as math;

import '../alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import '../ermittlung/gemeinsam/zugfolge.dart' show Zug;
import 'kritzelei.dart';
import 'vorrat.dart';

enum Geruechtphase {
  /// Jemand hat einen Satz vor sich und zeichnet ihn.
  zeichnen,

  /// Jemand sieht nur die Zeichnung und stellt den Satz dazu ein.
  raten,

  /// Ein Zettel nach dem anderen geht noch einmal von vorn durch.
  lesen,

  /// Welche Zeichnung kommt auf die Titelseite?
  wahl,

  /// Die Titelseite dieser Runde.
  zeitung,
  ende,
}

/// Jemand, durch dessen Hände Gerüchte gehen.
class Schwaetzer {
  Schwaetzer(this.id, this.name);
  final String id, name;
  int punkte = 0;

  /// Punkte aus der letzten Runde; `null`, wer nicht dabei war.
  int? dazu;

  /// Teile eines Satzes, die durch die eigene Zeichnung und durch das eigene Hinsehen heil geblieben sind.
  int gezeichnet = 0, geraten = 0, stimmen = 0;
}

/// Was jemand auf einen Zettel gesetzt hat; [bild] und [satz] sind beide leer, wenn die Person gefehlt hat.
class Eintrag {
  const Eintrag(this.wer, {this.bild, this.satz, this.treffer = 0});

  /// Platz am Tisch.
  final int wer;
  final Kritzelei? bild;
  final Satz? satz;

  /// Wie viele Teile gegenüber dem Satz davor gleich geblieben sind.
  final int treffer;
  bool get fehlt => bild == null && satz == null;
}

/// Ein Zettel auf seinem Weg um den Tisch.
class Zettelweg {
  Zettelweg(this.anfang, this.weg);
  final Satz anfang;

  /// Durch wessen Hände er geht, je Station der Platz am Tisch.
  final List<int> weg;
  final List<Eintrag> eintraege = [];

  /// Der letzte Satz vor Station [k].
  Satz satzVor(int k) => [for (final e in eintraege.take(k)) ?e.satz].lastOrNull ?? anfang;
  Satz get schluss => satzVor(eintraege.length);

  /// Was bis zum Ende heil geblieben ist.
  int get uebrig => schluss.treffer(anfang);

  /// Alle Stationen, auf denen etwas steht.
  List<int> get stationen => [for (final (k, e) in eintraege.indexed) if (!e.fehlt) k];
}

/// Eine Zeichnung: auf welchem Zettel und an welcher Station.
typedef Bildstelle = ({int zettel, int station});

/// „Das Gerücht“: Jemand zeichnet einen Satz, die nächste Person rät ihn, die übernächste zeichnet, was dabei herauskam.
///
/// Am eigenen Gerät sind alle zugleich beschäftigt: So viele Zettel gehen herum, wie Leute am Tisch sitzen. An einem Gerät
/// wandert ein einziger, dafür durch alle Hände.
///
/// Züge: `sitz [Kennung, Name]…`, `los Zahl Runden Sekunden Geräte Fassung` und dann, immer mit der Nummer des Schritts:
/// `bild Zettel [Striche]`, `satz Zettel Wer Tut Wo`, `weiter` (beim Vorlesen), `wahl Zettel Station`, `fertig` und `ohne`.
class Geruechttisch implements Tischregeln {
  Geruechttisch(this.fassung, {this.imProgramm = false});

  /// Wie viele Bausteine auf jeder Walze stehen.
  final List<int> fassung;

  /// Als Nummer im bunten Abend: höchstens vier Stationen, sonst dauert allein das Vorlesen zu lang, und an einem Gerät sechs.
  final bool imProgramm;

  static const mindestens = 2, mindestensReihum = 3, hoechstens = 8;

  @override
  List<(String, String)> sitze = const [];
  @override
  int schritt = 0;
  @override
  bool get laeuft => leute.isNotEmpty && phase != Geruechtphase.ende;

  List<Schwaetzer> leute = const [];
  Geruechtphase phase = Geruechtphase.ende;
  int runden = 1, runde = 0, sekunden = 60;
  bool einGeraet = false;

  /// Jemand spielt mit einem anderen Vorrat.
  bool andereFassung = false;
  List<Zettelweg> zettel = const [];

  /// Welche Station gerade an der Reihe ist: gerade Nummern zeichnen, ungerade raten.
  int station = 0;

  /// Beim Vorlesen: welcher Zettel, und wie viele seiner Stationen schon aufgedeckt sind.
  int liest = 0, offen = 0;
  final Map<String, Bildstelle> stimmen = {};
  final Set<String> _fertig = {};
  late int saat;
  late Satz Function() _naechster;

  /// Alle Titelseiten dieses Spiels, die letzte ist die neueste.
  final List<({Zettelweg zettel, int station, int saat})> seiten = [];

  /// Beiträge zu Station [station], die schon da sind, je Zettel.
  final Map<int, Eintrag> _da = {};

  bool sitzt(String wer) => sitze.any((s) => s.$1 == wer);
  bool fertig(String wer) => _fertig.contains(wer);
  @override
  int? platz(String wer) => switch (leute.indexWhere((t) => t.id == wer)) { -1 => null, final i => i };
  Iterable<int> get _anwesend => [for (final (i, t) in leute.indexed) if (sitzt(t.id)) i];
  bool get ruht => laeuft && _anwesend.length < mindestens;
  bool get letzteRunde => runde + 1 >= runden;

  /// So oft wechselt ein Zettel die Hand. Es hört immer mit Raten auf, sonst fehlte der Zeitung der Satz.
  static int stationen(int leute, {required bool einGeraet}) => einGeraet ? leute + leute % 2 : switch (leute) { 2 => 2, < 6 => 4, _ => 6 };

  int _stationen(int n) => imProgramm ? math.min(stationen(n, einGeraet: einGeraet), einGeraet ? 6 : 4) : stationen(n, einGeraet: einGeraet);

  /// Der Zettel, an dem [wer] jetzt sitzt.
  int? aufgabe(String wer) {
    if (phase != Geruechtphase.zeichnen && phase != Geruechtphase.raten) return null;
    final p = platz(wer);
    return switch (zettel.indexWhere((z) => z.weg[station] == p && !_da.containsKey(zettel.indexOf(z)))) { -1 => null, final i => i };
  }

  /// Was auf dem Zettel zuletzt gezeichnet wurde, für alle, die jetzt raten.
  Kritzelei bildFuer(int z) => zettel[z].eintraege[station - 1].bild!;

  /// Der eigene Beitrag zu dieser Station, zum Ansehen, solange andere noch brauchen.
  Eintrag? abgegeben(String wer) => switch (platz(wer)) { final p? => _da.values.where((e) => e.wer == p).firstOrNull, null => null };

  /// Wer den Zettel vorliest: die Person, bei der er anfing.
  int get vorleser {
    final da = _anwesend.toSet(), z = zettel[liest];
    return z.weg.firstWhere(da.contains, orElse: () => da.first);
  }

  /// Alle Zeichnungen, die auf die Titelseite könnten.
  List<Bildstelle> get bilder => [
    for (final (i, z) in zettel.indexed)
      for (final (k, e) in z.eintraege.indexed)
        if (e.bild case final b? when !b.istLeer) (zettel: i, station: k),
  ];
  int _von(Bildstelle b) => zettel[b.zettel].eintraege[b.station].wer;

  /// Fremde Bilder; mit mehr als einem davon lohnt sich die Abstimmung.
  List<Bildstelle> bilderFuer(String wer) => [for (final b in bilder) if (_von(b) != platz(wer)) b];

  /// Auf wen der Tisch gerade wartet.
  List<int> get fehlen => switch (phase) {
    Geruechtphase.zeichnen || Geruechtphase.raten => [for (final i in _anwesend) if (aufgabe(leute[i].id) != null) i],
    Geruechtphase.lesen => [vorleser],
    Geruechtphase.wahl => [for (final i in _anwesend) if (!stimmen.containsKey(leute[i].id) && bilderFuer(leute[i].id).isNotEmpty) i],
    Geruechtphase.zeitung => [for (final i in _anwesend) if (!fertig(leute[i].id)) i],
    Geruechtphase.ende => const [],
  };

  /// Die Besten zuerst; bei Gleichstand entscheiden die Stimmen für die eigenen Bilder.
  List<Schwaetzer> get rangfolge => [...leute]..sort((a, b) => a.punkte != b.punkte ? b.punkte - a.punkte : b.stimmen - a.stimmen);

  /// Wie viele Teile auf allen Zetteln bisher heil geblieben sind, und wie viele es hätten sein können.
  int heil = 0, haette = 0;

  // --- Züge ----------------------------------------------------------------------

  static (String, String)? _sitz(Object? j) => switch (j) { [final String id, final String name] => (id, name), _ => null };

  @override
  bool darf(Zug z) {
    final von = z.von;
    switch (z.was) {
      case ['sitz', ...final wer]:
        return wer.isNotEmpty && wer.every((x) => _sitz(x) != null);
      case ['los', int _, final int wieOft, final int zeit, final int geraete, final List<Object?> f]:
        return !laeuft && sitzt(von) && (geraete == 0 || geraete == 1) && sitze.length >= (geraete == 1 ? mindestensReihum : mindestens) && sitze.length <= hoechstens && wieOft > 0 && wieOft < 6 && zeit >= 20 && zeit <= 600 && f.every((x) => x is int);
      case [final String was, final int nr, ...final rest]:
        if (!laeuft || nr != schritt || ruht || !sitzt(von)) return false;
        final i = platz(von);
        return switch ((was, phase, rest)) {
          ('bild', Geruechtphase.zeichnen, [final int z, final Object? striche]) => aufgabe(von) == z && Kritzelei.lies(striche) != null,
          ('satz', Geruechtphase.raten, [final int z, ...final teile]) => aufgabe(von) == z && Satz.lies(teile, fassung) != null,
          ('weiter', Geruechtphase.lesen, []) => i == vorleser || einGeraet,
          ('wahl', Geruechtphase.wahl, [final int z, final int k]) => i != null && !stimmen.containsKey(von) && bilderFuer(von).contains((zettel: z, station: k)),
          ('fertig', Geruechtphase.zeitung, []) => i != null && !fertig(von),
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
        sitze = [for (final x in wer) _sitz(x)!];
      case ['los', final int zahl, final int wieOft, final int zeit, final int geraete, final List<Object?> f]:
        andereFassung = f.join('.') != fassung.join('.');
        saat = zahl;
        runden = wieOft;
        sekunden = zeit;
        einGeraet = geraete == 1;
        leute = [for (final (id, name) in sitze) Schwaetzer(id, name)];
        _naechster = Geruechtvorrat.geber(fassung, math.Random(zahl));
        seiten.clear();
        heil = haette = 0;
        runde = -1;
        _teileAus();
      case ['bild', _, final int zu, final Object? striche]:
        _da[zu] = Eintrag(platz(z.von)!, bild: Kritzelei.lies(striche));
      case ['satz', _, final int zu, ...final teile]:
        final s = Satz.lies(teile, fassung)!;
        _da[zu] = Eintrag(platz(z.von)!, satz: s, treffer: s.treffer(zettel[zu].satzVor(station)));
      case ['weiter', _]:
        _deckeAuf();
      case ['wahl', _, final int zu, final int k]:
        stimmen[z.von] = (zettel: zu, station: k);
      case ['fertig', _]:
        _fertig.add(z.von);
      case ['ohne', _]:
        switch (phase) {
          case Geruechtphase.zeichnen || Geruechtphase.raten:
            _sammle();
          case Geruechtphase.lesen:
            _deckeAuf();
          case Geruechtphase.wahl:
            _drucke();
          case Geruechtphase.zeitung:
            _teileAus();
          case Geruechtphase.ende:
        }
    }
    _schau();
    return true;
  }

  void _geh(Geruechtphase wohin) {
    phase = wohin;
    schritt++;
    _fertig.clear();
  }

  void _teileAus() {
    if (++runde >= runden) return _geh(Geruechtphase.ende);
    // Wer erst später kam, zeichnet ab jetzt mit.
    leute = [...leute, for (final (id, name) in sitze) if (platz(id) == null && leute.length < hoechstens) Schwaetzer(id, name)];
    for (final t in leute) {
      t.dazu = null;
    }
    final da = _anwesend.toList(), n = da.length, k = _stationen(n), ab = imProgramm ? saat % n : 0;
    zettel = [
      for (var i = 0; i < (einGeraet ? 1 : n); i++) Zettelweg(_naechster(), [for (var s = 0; s < k; s++) da[(i + s + runde + ab) % n]]),
    ];
    stimmen.clear();
    _da.clear();
    station = 0;
    _geh(Geruechtphase.zeichnen);
  }

  /// Alle Beiträge kommen auf ihre Zettel. Wer nichts abgegeben hat, lässt eine Lücke; ein Satz geht dann unverändert weiter.
  void _sammle() {
    for (final (i, z) in zettel.indexed) {
      z.eintraege.add(_da[i] ?? Eintrag(z.weg[station]));
    }
    _da.clear();
    if (++station >= zettel.first.weg.length) return _werte();
    _geh(station.isEven ? Geruechtphase.zeichnen : Geruechtphase.raten);
    // Wo nichts gezeichnet wurde, gibt es nichts zu raten.
    if (station.isOdd) {
      for (final (i, z) in zettel.indexed) {
        if (z.eintraege.last.fehlt) _da[i] = Eintrag(z.weg[station]);
      }
    }
  }

  /// Je Teil, das ein Bild heil überstanden hat, ein Punkt für die Person, die gezeichnet, und die, die geraten hat.
  void _werte() {
    for (final z in zettel) {
      for (final (k, e) in z.eintraege.indexed) {
        if (e.satz == null) continue;
        final maler = leute[z.eintraege[k - 1].wer], rater = leute[e.wer];
        heil += e.treffer;
        haette += 3;
        maler
          ..gezeichnet += e.treffer
          ..punkte += e.treffer
          ..dazu = (maler.dazu ?? 0) + e.treffer;
        rater
          ..geraten += e.treffer
          ..punkte += e.treffer
          ..dazu = (rater.dazu ?? 0) + e.treffer;
      }
    }
    liest = offen = 0;
    _geh(Geruechtphase.lesen);
  }

  void _deckeAuf() {
    if (offen < zettel[liest].stationen.length) {
      offen++;
      return _geh(Geruechtphase.lesen);
    }
    offen = 0;
    if (++liest < zettel.length) return _geh(Geruechtphase.lesen);
    liest = zettel.length - 1;
    // Zu zweit gäbe es nur das Bild der anderen Person.
    !einGeraet && leute.length > 2 && bilder.length > 2 ? _geh(Geruechtphase.wahl) : _drucke();
  }

  /// Das Bild mit den meisten Stimmen, sonst das, an dem am meisten schiefging.
  void _drucke() {
    for (final b in stimmen.values) {
      leute[_von(b)]
        ..stimmen += 1
        ..punkte += 1
        ..dazu = (leute[_von(b)].dazu ?? 0) + 1;
    }
    final alle = bilder;
    if (alle.isNotEmpty) {
      int wert(Bildstelle b) {
        final danach = zettel[b.zettel].eintraege[b.station + 1];
        return stimmen.values.where((x) => x == b).length * 10 + (danach.satz == null ? 0 : 3 - danach.treffer);
      }

      final bestes = alle.reduce((a, b) => wert(b) > wert(a) ? b : a);
      seiten.add((zettel: zettel[bestes.zettel], station: bestes.station, saat: saat + 31 * runde));
    }
    _geh(Geruechtphase.zeitung);
  }

  /// Was von selbst geschieht, sobald alle so weit sind oder jemand gegangen ist.
  void _schau() {
    if (!laeuft || ruht) return;
    switch (phase) {
      case Geruechtphase.zeichnen || Geruechtphase.raten when fehlen.isEmpty:
        _sammle();
        _schau();
      case Geruechtphase.wahl when fehlen.isEmpty:
        _drucke();
      case Geruechtphase.zeitung when fehlen.isEmpty:
        _teileAus();
        _schau();
      default:
    }
  }
}
