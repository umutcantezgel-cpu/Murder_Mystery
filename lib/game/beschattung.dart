part of 'schleichen.dart';

/// Eine Station im Tagesablauf einer Person auf der Straße: hingehen, stehen
/// bleiben, etwas tun, in einem Haus verschwinden und woanders herauskommen.
class Station {
  const Station({
    this.ort,
    this.pause = 0,
    this.umdrehen = false,
    this.blick,
    this.tut,
    this.traegt,
    this.moment,
    this.drin = 0,
    this.raus,
    this.ruft,
    this.wartet,
    this.tempo,
    this.merke = false,
    this.sagt,
  });

  /// Wohin (Kachelkoordinaten); `null`: Sie bleibt, wo sie ist.
  final (double, double)? ort;

  /// So lange steht sie dort (Sekunden), und ob sie sich dabei umsieht.
  final double pause;
  final bool umdrehen;

  /// Blickrichtung beim Stehen; ohne schaut sie in Gehrichtung.
  final double? blick;

  /// Was sie dabei tut, und was sie ab hier in der Hand hat (`''`: nichts mehr).
  final String? tut, traegt;

  /// Kennung des Augenblicks, den man hier fotografieren kann.
  final String? moment;

  /// So lange ist sie danach in einem Haus, und wo sie wieder herauskommt.
  final double drin;
  final (double, double)? raus;

  /// Zeichen für andere: [ruft] gibt es beim Ankommen, auf [wartet] wartet sie,
  /// bevor sie losgeht.
  final String? ruft, wartet;
  final double? tempo;

  /// Verliert man sie danach, geht es hier weiter.
  final bool merke;

  /// Ein Satz als Sprechblase.
  final String? sagt;
}

/// Jemand auf der Straße, der seinen Stationen folgt.
class Laeufer extends SchleichFigur {
  Laeufer(String id, (double, double) start, this.stationen, {this.kreis = false, this.tempo = 1.35, double blick = math.pi / 4, this.erst, this.folgtBis, this.begleitet = false})
    : super(id, start.$1, start.$2, blick);

  final List<Station> stationen;

  /// Von vorn, wenn alle Stationen durch sind.
  final bool kreis;
  final double tempo;

  /// Erscheint erst auf dieses Zeichen.
  final String? erst;

  /// Bis zu diesem Zeichen geht sie dem Detektiv nach; erst danach kommen ihre
  /// [stationen].
  final String? folgtBis;
  bool folgt = false;

  /// Sie folgt nicht heimlich, sondern geht mit: zwei Schritte dahinter.
  final bool begleitet;
  double _neuPlan = 0, _tutSo = 0;

  int station = 0;
  bool _angekommen = false, _unterwegs = false;
  double _steht = 0, _haus = 0;
  List<(double, double)> _weg = const [];
  int _punkt = 0;
  double _gehblick = 0;

  /// Unterwegs, in einem Haus verschwunden, noch gar nicht da.
  bool get geht => _unterwegs;
  bool get imHaus => _haus > 0;
  bool fertig = false, da = true;
  String? tut, traegt, sagt;

  /// Der Augenblick, der gerade läuft, und wie weit er ist (0 bis 1).
  String? moment;
  double momentGrad = 0;
  String? _letzter;

  bool get zuSehen => da && !imHaus;
}

/// Wo man nicht auffällt: Bank mit Zeitung, Schaufenster, Marktstand.
class Tarnplatz {
  const Tarnplatz(this.id, this.x, this.y, {this.art = 'bank'});
  final String id, art;
  final double x, y;
}

/// Was auf der Straße zu tun ist: jemandem folgen, herausfinden, wer einem
/// selbst folgt, oder jemanden unbemerkt irgendwohin führen.
enum AbschnittArt { folgen, entdecken, fuehren }

/// Warum ein Bild nicht gut wird.
enum Bildmangel { weit, verdeckt, zeitung, warten }

/// Jemandem am hellen Tag durch die Stadt folgen.
///
/// Anders als nachts ist es nicht verboten, gesehen zu werden: Auf der Straße
/// sind viele Leute. Verdächtig wird, wer zu nah ist, wer rennt und wer immer
/// wieder auftaucht. Jedes Mal, wenn die Person stutzt, merkt sie sich den
/// Detektiv ein wenig ([gemerkt]); das geht erst weg, wenn er Mantel und Hut
/// tauscht ([ziehDichUm]). An einem Tarnplatz sieht ihn niemand, der nicht
/// direkt davorsteht.
///
/// Der Ablauf hängt nur von der Zeit ab, nie vom Spieler. Darum lässt sich ab
/// jeder gemerkten Station neu beginnen ([nochmal]).
///
/// Umgekehrt geht es auch ([art]): Beim Entdecken geht die Person dem Detektiv
/// nach und versteckt sich hinter ihrer Zeitung, sobald er zu ihr hinsieht.
/// Taucht er unter, kommt sie suchend näher. Beim Führen darf er sich nicht zu
/// lange nach ihr umdrehen und ihr nicht davonlaufen.
class Beschattung extends Schleichen {
  Beschattung(
    super.raster, {
    required this.ziel,
    this.andere = const [],
    this.glas = const {},
    this.verlustweite = 11,
    this.film = 12,
    this.art = AbschnittArt.folgen,
    this.heimlich = true,
    super.sichtweite = 6.2,
    super.oeffnung = 1.5,
    super.nachsicht = 1.5,
    super.onEnde,
    this.onRuf,
    this.onStutzt,
  }) {
    for (final l in alle) {
      l.da = l.erst == null;
      l.folgt = l.folgtBis != null;
    }
  }

  /// Wer beschattet wird, und wer sonst unterwegs ist.
  final Laeufer ziel;
  final List<Laeufer> andere;
  Iterable<Laeufer> get alle => [ziel, ...andere];

  final AbschnittArt art;

  @override
  final bool heimlich;

  /// Wohin der Detektiv gerade schaut (Bogenmaß), und wo er zuletzt ging.
  double blickDetektiv = 0;
  final List<(double, double)> _pfad = [];

  /// Schaut der Detektiv zu der Person hin, die ihm folgt?
  bool schautHin = false;

  /// Eine Stelle, an der sie hinter dem Detektiv wieder auftauchen kann.
  (double, double)? get hinterIhm => _pfad.length < 14 ? _pfad.firstOrNull : _pfad[_pfad.length - 14];

  /// Ein Zeichen von außen, etwa wenn die Bilder reichen.
  void rufe(String ruf) {
    if (_rufe.add(ruf)) onRuf?.call(ruf);
  }

  bool gerufen(String ruf) => _rufe.contains(ruf);

  /// Mauern mit Schaufenstern: Durch sie sieht man hindurch.
  final Set<Pt> glas;

  /// Weiter weg geht sie in der Menge unter.
  final double verlustweite;

  /// Zeichen aus dem Ablauf, und wenn die Person einen bemerkt.
  final void Function(String ruf)? onRuf;
  final VoidCallback? onStutzt;

  /// Bilder, die noch auf dem Film sind.
  int film;

  /// Steht der Detektiv an einem Tarnplatz ([tarnung]) oder rennt er?
  String? tarnung;
  bool rennt = false;
  double _eile = 0;

  /// So viel bleibt vom Verdacht, auch wenn die Person wegschaut.
  double gemerkt = 0;
  double _spitze = 0;

  /// Mantel und Hut sind schon einmal getauscht.
  bool umgezogen = false;

  /// Sieht der Detektiv die Person, und wie kalt ist die Spur (1: verloren)?
  bool imBlick = true;
  double kalt = 0;

  /// Jemand hat gezeigt, wohin sie ging: so lange sind die Spuren zu sehen.
  double spurZeit = 0;
  int gefragt = 0;
  static const hoechstensGefragt = 2;

  double zeit = 0;
  final Set<String> _rufe = {};
  final List<(double, double)> _spuren = [];
  List<(double, double)> get spuren => _spuren;

  /// Wo sie zuletzt zu sehen war.
  (double, double)? zuletzt;

  double _gnade = 0;
  double _merkZeit = 0;
  (double, double)? _merkOrt;

  /// Nur wen man sieht, der kann einen selbst sehen.
  @override
  List<SchleichFigur> get figuren => ziel.zuSehen && (imBlick || sicht > 0.05) ? [ziel] : const [];

  @override
  Iterable<SchleichFigur> get gefuehrte => alle;

  @override
  bool get laeuftWeiter => zeitlupe < 1 && !angehalten;

  /// Durch den Sucher vergeht die Zeit langsamer; mit [angehalten] gar nicht.
  double zeitlupe = 1;
  bool angehalten = false;

  /// Wie deutlich die Person zu sehen ist: Hinter Häusern verschwindet sie.
  double sicht = 1;

  @override
  bool get nahGenug => imBlick;

  @override
  int get anzeigeSchritt =>
      (kalt * 10).round() * 100000 + (gemerkt * 10).round() * 1000 + (tarnung == null ? 0 : 500) + film * 8 + (ziel.moment == null ? 0 : 4) + (imBlick ? 2 : 0) + (spurZeit > 0 ? 1 : 0);

  @override
  void _bewege(double dt, double x, double y) {
    zeit += dt;
    if (_pfad.isEmpty || dist(_pfad.last.$1, _pfad.last.$2, x, y) > 0.45) {
      _pfad.add((x, y));
      if (_pfad.length > 60) _pfad.removeAt(0);
    }
    for (final l in alle) {
      if (l.folgt && _rufe.contains(l.folgtBis)) {
        l.folgt = false;
        l.tut = null;
      }
      l.folgt ? _folge(l, dt, x, y) : _laufe(l, dt);
    }
    final d = dist(ziel.x, ziel.y, x, y);
    if (ziel.zuSehen && !ziel.folgt) {
      final letzte = _spuren.lastOrNull;
      if (letzte == null || dist(letzte.$1, letzte.$2, ziel.x, ziel.y) > 0.5) {
        _spuren.add((ziel.x, ziel.y));
        if (_spuren.length > 46) _spuren.removeAt(0);
      }
    }
    // Durch Bäume und Stände sieht man noch genug, durch Häuser nicht.
    imBlick = ziel.zuSehen && d < verlustweite && _strahl(ziel.x, ziel.y, x, y, moebel: false) >= d - 0.05;
    if (imBlick) zuletzt = (ziel.x, ziel.y);
    sicht = (sicht + (imBlick || _gnade > 0 && ziel.zuSehen ? dt * 5 : -dt * 3)).clamp(0.0, 1.0);
    naehe = imBlick ? ((verlustweite - d) / (verlustweite - 2)).clamp(0.05, 1.0) : 0;
    leise = false;
    if (_gnade > 0) _gnade -= dt;
    if (spurZeit > 0) spurZeit -= dt;
  }

  /// Einer geht dem Detektiv nach: mit Abstand, und wenn der sich umdreht, liest
  /// er Zeitung.
  void _folge(Laeufer l, double dt, double x, double y) {
    if (l.begleitet) return _begleite(l, dt, x, y);
    final d = dist(l.x, l.y, x, y), hin = math.atan2(l.y - y, l.x - x);
    final frei = _strahl(l.x, l.y, x, y, moebel: false) >= d - 0.05;
    schautHin = tarnung == null && frei && d < 9.5 && math.cos(hin - blickDetektiv) > 0.55;
    l._neuPlan -= dt;
    if (l._tutSo > 0) l._tutSo -= dt;
    if (schautHin && !(art == AbschnittArt.fuehren && d > 8)) l._tutSo = 1.1;
    if (l._tutSo > 0 && d > 2.4) {
      l
        ..tut = 'zeitung'
        .._weg = const []
        .._neuPlan = 0
        ..blick = Schleichen._dreh(l.blick, hin + math.pi * 0.62, dt * 6);
      return;
    }
    // Ist der Detektiv untergetaucht, kommt er näher und sieht sich um.
    final abstand = tarnung != null ? 3.6 : (art == AbschnittArt.fuehren ? 5.6 : 5.0);
    if (d < 2.4) {
      (double, double)? best;
      var weit = d;
      for (var i = 0; i < 12; i++) {
        final w = i * math.pi / 6, nx = l.x + math.cos(w) * 0.7, ny = l.y + math.sin(w) * 0.7;
        if (!raster.canStand(nx, ny, Tuning.playerRadius)) continue;
        if (dist(nx, ny, x, y) case final n when n > weit) {
          weit = n;
          best = (nx, ny);
        }
      }
      l
        ..tut = null
        .._weg = [?best]
        .._punkt = 0;
      return _schreite(l, 2.4 * dt, dt);
    }
    if (frei && d < abstand) {
      l
        ..tut = tarnung != null ? 'umsehen' : null
        .._weg = const []
        ..blick = Schleichen._dreh(l.blick, hin + math.pi + (tarnung != null ? math.sin(zeit * 1.3) * 0.9 : 0), dt * 4);
      return;
    }
    if (l._neuPlan <= 0 || l._punkt >= l._weg.length) {
      l
        .._neuPlan = 0.6
        .._weg = _planen((l.x, l.y), (x, y))
        .._punkt = 0;
    }
    l.tut = null;
    _schreite(l, (d > 8 ? l.tempo * 1.7 : l.tempo) * dt, dt);
  }

  void _begleite(Laeufer l, double dt, double x, double y) {
    final d = dist(l.x, l.y, x, y);
    l._neuPlan -= dt;
    if (d < 1.25) {
      l
        .._weg = const []
        ..blick = Schleichen._dreh(l.blick, math.atan2(y - l.y, x - l.x), dt * 4);
      return;
    }
    if (l._neuPlan <= 0 || l._punkt >= l._weg.length) {
      l
        .._neuPlan = 0.4
        .._weg = _planen((l.x, l.y), (x, y))
        .._punkt = 0;
    }
    l.tut = null;
    _schreite(l, (d > 4 ? math.max(2.6, l.tempo * 1.8) : l.tempo * 1.25) * dt, dt);
  }

  void _schreite(Laeufer l, double rest, double dt) {
    while (rest > 1e-9 && l._punkt < l._weg.length) {
      final (zx, zy) = l._weg[l._punkt];
      final d = dist(l.x, l.y, zx, zy), k = math.min(d, rest);
      if (d > 1e-6) {
        l._gehblick = math.atan2(zy - l.y, zx - l.x);
        l.x += (zx - l.x) * k / d;
        l.y += (zy - l.y) * k / d;
      }
      rest -= k;
      if (k >= d - 1e-9) l._punkt++;
    }
    l.blick = Schleichen._dreh(l.blick, l._gehblick, dt * 7);
  }

  void _laufe(Laeufer l, double dt) {
    if (!l.da) {
      if (!_rufe.contains(l.erst)) return;
      l.da = true;
    }
    if (l.fertig) return;
    if (l._haus > 0) {
      l._haus -= dt;
      if (l._haus > 0) return;
      l._haus = 0;
      if (l.stationen[l.station].raus case final r?) {
        l.x = r.$1;
        l.y = r.$2;
        if (identical(l, ziel)) _spuren.clear();
      }
      return _weiter(l);
    }
    final s = l.stationen[l.station];
    if (!l._angekommen) {
      if (!l._unterwegs) {
        l._weg = s.ort == null ? const [] : _planen((l.x, l.y), s.ort!);
        l._punkt = 0;
        l._unterwegs = l._weg.isNotEmpty;
      }
      _schreite(l, (s.tempo ?? l.tempo) * dt, dt);
      if (l._punkt < l._weg.length) return;
      l._unterwegs = false;
      l._angekommen = true;
      l._steht = 0;
      if (s.traegt != null) l.traegt = s.traegt!.isEmpty ? null : s.traegt;
      l.tut = s.tut;
      l.sagt = s.sagt;
      if (s.ruft case final r? when _rufe.add(r)) onRuf?.call(r);
      if (s.merke && identical(l, ziel) && zeit > _merkZeit) {
        _merkZeit = zeit;
        _merkOrt = null;
      }
    }
    l._steht += dt;
    final wartet = s.wartet != null && !_rufe.contains(s.wartet);
    // Umsehen: erst ankündigen, dann über die Schulter schauen.
    final grund = s.blick ?? l._gehblick;
    const an = 1.0, schaut = 1.7;
    if (s.umdrehen && l._steht < an + schaut) {
      final jetzt = l._steht >= an;
      l.gleich = grund + math.pi;
      l.unruhe = jetzt ? 0 : l._steht / an;
      l.blick = Schleichen._dreh(l.blick, jetzt ? grund + math.pi + math.sin((l._steht - an) * 3) * 0.5 : grund, dt * 6);
    } else {
      l.unruhe = 0;
      l.blick = Schleichen._dreh(l.blick, grund, dt * 5);
    }
    if (s.moment != null) {
      l.moment = s.moment;
      l.momentGrad = s.moment == l._letzter ? 0.5 : (l._steht / math.max(0.1, s.pause)).clamp(0.0, 1.0);
    }
    if (wartet || l._steht < math.max(s.pause, s.umdrehen ? an + schaut : 0)) return;
    l._letzter = l.moment;
    l.moment = null;
    l.unruhe = 0;
    if (s.drin > 0) {
      l._haus = s.drin;
      return;
    }
    _weiter(l);
  }

  void _weiter(Laeufer l) {
    final tanzt = l.tut == 'tanz';
    l._angekommen = false;
    l.tut = null;
    l.sagt = null;
    l.station++;
    if (l.station < l.stationen.length) {
      // Wer tanzt, tanzt von Schritt zu Schritt weiter.
      final s = l.stationen[l.station];
      if (tanzt && s.tut == 'tanz') l.tut = 'tanz';
      if (s.moment != null && s.moment == l._letzter) {
        l.moment = s.moment;
        l.momentGrad = 0.5;
      }
      return;
    }
    if (l.kreis) {
      l.station = 0;
    } else {
      l.fertig = true;
      l.station = l.stationen.length - 1;
    }
  }

  @override
  double _sicht(SchleichFigur f, double x, double y) {
    final d = dist(f.x, f.y, x, y);
    if (_gnade > 0) return 0;
    if (art == AbschnittArt.entdecken || f is Laeufer && f.folgtBis != null && !f.folgt) return 0;
    if (art == AbschnittArt.fuehren) return schautHin ? (d < 5 ? 1.1 : 0.8) : 0;
    if (tarnung != null) return d < 1.3 ? 0.6 : 0;
    if (d < 0.8) return 1.4;
    final s = super._sicht(f, x, y);
    if (s <= 0) return 0;
    // Aus der Ferne ist man nur irgendwer, außer man rennt oder ist bekannt.
    return math.max(0.12, s - 0.25) * (rennt ? 1.7 : 1) * (1 + gemerkt);
  }

  @override
  void _werte(double dt, double x, double y) {
    // Ein Schreck bleibt hängen.
    if (argwohn > _spitze) {
      _spitze = argwohn;
    } else if (argwohn < _spitze - 0.12) {
      if (_spitze > 0.34) {
        gemerkt = math.min(0.55, gemerkt + 0.14);
        onStutzt?.call();
      }
      _spitze = argwohn;
    }
    argwohn = math.max(argwohn, gemerkt);
    if (_merkOrt == null && _merkZeit > 0) _merkOrt = (x, y);
    if (ziel.fertig) return _beende(SchleichEnde.gelungen);
    if (ziel.imHaus) return;
    final d = dist(ziel.x, ziel.y, x, y);
    // Solange sie noch gar nicht da ist, wartet man nur.
    if (!ziel.da || art == AbschnittArt.entdecken || ziel.folgtBis != null && !ziel.folgt) {
      kalt = 0;
      return;
    }
    kalt =
        (kalt +
                (imBlick && (art != AbschnittArt.fuehren || d < 9)
                    ? -dt * 0.5
                    : dt /
                          (d < 6
                              ? 18
                              : d < 12
                              ? 12
                              : 8)))
            .clamp(0.0, 1.0);
    if (kalt >= 1) _beende(SchleichEnde.verloren);
  }

  @override
  double _weite(double x, double y) => sichtweite * (0.62 + 0.38 * helligkeit(x, y).clamp(0.0, 1.0));

  @override
  bool _haeltAuf(int x, int y) => !glas.contains(Pt(x, y)) && super._haeltAuf(x, y);

  // --- Was der Detektiv tut --------------------------------------------------------

  /// Mantel und Hut wechseln, wenn sie gerade nicht hinsieht.
  bool get kannUmziehen => !umgezogen && ende == null && ziel.sieht == 0 && (!imBlick || dist(ziel.x, ziel.y, _wo.$1, _wo.$2) > 3.5);
  (double, double) _wo = (0, 0);

  void ziehDichUm() {
    if (!kannUmziehen) return;
    umgezogen = true;
    gemerkt = 0;
    _spitze = argwohn = 0;
    notifyListeners();
  }

  /// Jemand fragt nach dem Weg der Person. `false`: Es weiß niemand mehr.
  bool frage() {
    if (gefragt >= hoechstensGefragt || ende != null) return false;
    gefragt++;
    spurZeit = 12;
    kalt = math.max(0, kalt - 0.45);
    notifyListeners();
    return true;
  }

  /// Wie gut ein Bild von [wer] von ([x], [y]) aus wird: 0 gar nicht, 1 man
  /// erkennt jemanden, 2 gut, 3 nah, frei und im richtigen Augenblick.
  int guete(Laeufer wer, double x, double y) => _bild(wer, x, y).$1;

  /// Woran es liegt, wenn man auf dem Bild nur etwas erkennt; `null`: Es ist gut.
  Bildmangel? mangel(Laeufer wer, double x, double y) => _bild(wer, x, y).$2;

  (int, Bildmangel?) _bild(Laeufer wer, double x, double y) {
    final d = dist(wer.x, wer.y, x, y);
    if (!wer.zuSehen || d > 10.5 || _strahl(wer.x, wer.y, x, y, moebel: false) < d - 0.05) return (0, null);
    final frei = _strahl(x, y, wer.x, wer.y) >= d - 0.6;
    // Hinter einer Zeitung erkennt man niemanden.
    if (wer.folgt && wer.tut == 'zeitung') return (1, Bildmangel.zeitung);
    final jetzt = wer.moment == null || (wer.momentGrad > 0.22 && wer.momentGrad < 0.92);
    final g = 1 + (d < 7 && frei ? 1 : 0) + (jetzt && d < 8.5 ? 1 : 0);
    if (g > 1) return (g, null);
    return (
      1,
      d >= 8.5
          ? Bildmangel.weit
          : !frei
          ? Bildmangel.verdeckt
          : Bildmangel.warten,
    );
  }

  bool belichte() {
    if (film <= 0 || ende != null) return false;
    film--;
    notifyListeners();
    return true;
  }

  // --- Neuer Versuch ---------------------------------------------------------------

  /// Zeit und Platz, ab denen es nach einem Fehler weitergeht.
  double get merkZeit => _merkZeit;
  (double, double)? get merkOrt => _merkOrt;

  /// Spult einen frischen Ablauf bis [bis] vor. Danach schaut einen Moment
  /// niemand hin.
  void spuleVor(double bis) {
    const takt = 1 / 30;
    while (zeit < bis - 1e-6) {
      zeit += takt;
      for (final l in alle) {
        _laufe(l, takt);
      }
      if (ziel.zuSehen && (_spuren.isEmpty || dist(_spuren.last.$1, _spuren.last.$2, ziel.x, ziel.y) > 0.5)) _spuren.add((ziel.x, ziel.y));
    }
    _hinterIhr = _suchePlatz();
    _merkZeit = bis;
    _spuren.clear();
    _gnade = 2.5;
  }

  /// Nach dem Vorspulen: eine Stelle auf ihrem eigenen Weg, von der aus man sie gut sieht.
  (double, double)? get hinterIhr => _hinterIhr;
  (double, double)? _hinterIhr;

  (double, double)? _suchePlatz() {
    final (zx, zy) = ziel.zuSehen ? (ziel.x, ziel.y) : _spuren.lastOrNull ?? (ziel.x, ziel.y);
    (double, double)? best;
    for (final (x, y) in _spuren.reversed.take(24)) {
      final d = dist(x, y, zx, zy);
      if (d > 7 || !raster.canStand(x, y, Tuning.playerRadius) || _strahl(zx, zy, x, y, moebel: false) < d - 0.05) continue;
      best = (x, y);
      if (d > 4.2) break;
    }
    return best;
  }

  @override
  void schritt(double dt, double x, double y) {
    if (angehalten) return;
    final (vx, vy) = _wo;
    if (dt > 0) _eile += ((_wo == (0.0, 0.0) ? 0 : math.min(6, dist(vx, vy, x, y) / dt)) - _eile) * math.min(1, dt * 5);
    rennt = _eile > ziel.tempo * 1.7;
    _wo = (x, y);
    super.schritt(dt * zeitlupe, x, y);
  }
}
