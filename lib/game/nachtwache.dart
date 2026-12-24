part of 'schleichen.dart';

/// Was ein Wächter gerade tut.
enum WachTun {
  /// Schläft auf seinem Posten. Er sieht nichts, aber er hört.
  schlaeft,

  /// Geht seine Runde.
  runde,

  /// Hat etwas bemerkt, bleibt stehen und schaut hin.
  horcht,

  /// Geht nachsehen und schaut sich dort um.
  sucht,

  /// Hat den Eindringling erkannt und läuft ihm nach.
  jagt,
}

/// Etwas, das einen Wächter von seiner Runde holt: ein Geräusch oder ein
/// Ding, das nicht so steht, wie es soll. Bei [dran] ist er zuständig: Er
/// bringt es in Ordnung ([Nachtwache.onErledigt]).
class Stoerung {
  const Stoerung(this.x, this.y, {this.dran});
  final double x, y;
  final (int, int)? dran;
}

/// Ein Geräusch, wie es sich am Boden ausbreitet (nur zum Zeigen).
class Schallwelle {
  Schallwelle(this.x, this.y, this.weite, {this.eigen = false, this.fern = false});
  final double x, y, weite;

  /// Vom Detektiv selbst; oder [fern]: Schritte eines Wächters, die man auch
  /// durch die Wand hört.
  final bool eigen, fern;
  double alter = 0;

  static const dauer = 0.9;
}

/// Eine geworfene Münze unterwegs von der Hand bis dahin, wo sie klimpert.
class Muenzwurf {
  Muenzwurf(this.vonX, this.vonY, this.x, this.y) : dauer = 0.32 + dist(vonX, vonY, x, y) * 0.05;
  final double vonX, vonY, x, y, dauer;
  double alter = 0;
}

/// Ein Wächter mit seiner Runde.
class Waechter extends SchleichFigur {
  Waechter(super.id, super.x, super.y, super.blick, {required this.halte, this.tempo = 1.3, this.schlaeft = false, this.kreis = true})
    : tun = schlaeft ? WachTun.schlaeft : WachTun.runde,
      _heim = (x, y),
      _grundblick = blick,
      _gehblick = blick,
      _zufall = math.Random(fnv32('$id$x$y'));

  /// Stationen der Runde. Leer: Er bleibt auf seinem Posten.
  final List<SchleichHalt> halte;
  final double tempo;

  /// Beginnt schlafend und schläft wieder ein, wenn nichts war.
  final bool schlaeft;

  /// Nach der letzten Station wieder zur ersten, sonst denselben Weg zurück.
  final bool kreis;

  WachTun tun;

  /// Wie misstrauisch gerade dieser ist (0 bis 1).
  double argwohn = 0;

  /// Was ihn von seiner Runde geholt hat.
  Stoerung? stoerung;

  final (double, double) _heim;
  final double _grundblick;
  final math.Random _zufall;
  List<(double, double)> _weg = const [];
  int _station = 0, _richtung = 1;

  /// Sekunden in dem, was er gerade tut; wie lange er noch wartet; seit wann
  /// er den Eindringling nicht mehr sieht.
  double _t = 0, _warte = 0.6, _blind = 9, _gehblick;
  bool _schaut = false, _angekommen = false;
  (double, double)? _zuletzt;

  /// Seit dem letzten Schritt zurückgelegt.
  double _schritte = 0;

  bool get wach => tun != WachTun.schlaeft;
}

/// Ein nächtlicher Einsatz in einem fremden Haus: Wächter gehen ihre Runden,
/// hören Schritte, sehen nach, was nicht stimmt, und laufen hinterher, wenn sie
/// jemanden erkennen. Entdeckt zu sein ist noch nicht das Ende: Wer aus dem
/// Blick verschwindet, entkommt. Erst wer eingeholt wird, ist gefasst.
///
/// Wie alle Gänge kennt auch dieser weder Bild noch Uhr und hängt nur von Ort,
/// Zeit und Kennung ab.
class Nachtwache extends Schleichen {
  Nachtwache(
    super.raster, {
    required this.waechter,
    this.offeneTueren = const {},
    this.gewohnteLautstaerke = 1,
    this.onEntdeckt,
    this.onEntkommen,
    this.onErledigt,
    this.onGehoert,
    this.onSchritt,
    super.sichtweite = 5,
    super.oeffnung = 1.35,
    super.nachsicht,
    super.onEnde,
  });

  final List<Waechter> waechter;

  /// Türen, die immer weit offen stehen. Durch alle anderen sieht man nur,
  /// solange jemand in ihnen steht.
  final Set<Pt> offeneTueren;

  /// Kleiner als 1: Das Haus knarrt sowieso, die Wächter hören schlechter.
  final double gewohnteLautstaerke;

  /// Ein Wächter hat den Eindringling erkannt, oder alle haben ihn verloren.
  final VoidCallback? onEntdeckt, onEntkommen;

  /// Ein Wächter hat in Ordnung gebracht, was nicht stimmte.
  final void Function(Stoerung s, Waechter w)? onErledigt;

  /// Ein Wächter hat etwas gehört.
  final void Function(Waechter w)? onGehoert;

  /// Ein Schritt eines Wächters in Hörweite; [nah] ist 1 dicht daneben.
  final void Function(Waechter w, double nah)? onSchritt;

  /// Eine Münze ist gelandet.
  void Function(double x, double y)? onMuenze;

  /// Türen, die abgeschlossen sind: Die Wächter haben Schlüssel, der Detektiv
  /// sieht und kommt nicht hindurch.
  Set<Pt> abgeschlossen = const {};

  /// Münzen in der Luft.
  final List<Muenzwurf> wuerfe = [];

  /// So weit hört der Detektiv die Schritte der Wächter.
  static const hoerweite = 7.5;

  /// Geht der Detektiv geduckt? Dann ist er langsam und leise.
  bool geduckt = false;

  /// Steckt er in einem Schrank?
  bool versteckt = false;

  final List<Schallwelle> wellen = [];

  /// Sekunden im Haus und wie oft man erkannt wurde.
  double zeit = 0;
  int alarme = 0;

  double _ichX = double.nan, _ichY = double.nan, _strecke = 0, _anzeigeUhr = 0;

  static const _jagdtempo = 2.75, _suchtempo = 1.75;

  @override
  List<SchleichFigur> get figuren => waechter;

  /// Eine Wache hat ihn (Tests).
  @visibleForTesting
  void fange() => _beende(SchleichEnde.entdeckt);

  bool get gejagt => waechter.any((w) => w.tun == WachTun.jagt);
  bool get gesucht => waechter.any((w) => w.tun == WachTun.sucht || w.tun == WachTun.horcht);

  @override
  bool get nahGenug => true;

  @override
  int get anzeigeSchritt => (argwohn * 24).round() * 16 + (gejagt ? 8 : 0) + (gesucht ? 4 : 0) + (versteckt ? 2 : 0) + (geduckt ? 1 : 0) + zeit.floor() * 1024;

  @override
  SchleichHinweis get hinweis => waechter.any((w) => w.sieht > 0) || gejagt
      ? SchleichHinweis.gesehen
      : gesucht
      ? SchleichHinweis.gleich
      : SchleichHinweis.weiter;

  // --- Geräusche -----------------------------------------------------------------

  /// Wie weit (Kacheln) ein Schritt auf dem Boden an dieser Stelle zu hören ist.
  double bodenlaut(double x, double y) {
    final p = Pt(x.floor(), y.floor());
    final auf = raster.map.propAt[p]?.type;
    if (auf == 'puddle') return 4.2;
    if (auf == 'rug') return 0.7;
    return switch (raster.map.roomAt(p.x, p.y)?.floor) {
      'carpet' || 'grass' => 0.8,
      'snow' => 1.6,
      'planks' || 'metal' => 3.5,
      'gravel' => 3.8,
      _ => 2.7,
    };
  }

  /// Ein Geräusch bei ([x], [y]), das [weite] Kacheln trägt. Durch Wände trägt
  /// es nur gut halb so weit.
  void laerm(double x, double y, double weite, {(int, int)? dran, bool eigen = false}) {
    if (ende != null || weite <= 0) return;
    _welle(Schallwelle(x, y, weite, eigen: eigen));
    for (final w in waechter) {
      final d = dist(w.x, w.y, x, y), frei = _strahl(x, y, w.x, w.y, moebel: false) >= d - 0.05;
      if (d <= weite * gewohnteLautstaerke * (frei ? 1 : 0.58)) _stoere(w, Stoerung(x, y, dran: dran));
    }
  }

  void _welle(Schallwelle w) {
    if (wellen.length > 11) wellen.removeAt(0);
    wellen.add(w);
  }

  /// Wirft eine Münze von ([vonX], [vonY]) nach ([x], [y]). Sie klimpert, wo
  /// sie landet, und das hört man einen Raum weit.
  void wirf(double vonX, double vonY, double x, double y) {
    if (ende == null) wuerfe.add(Muenzwurf(vonX, vonY, x, y));
  }

  /// Etwas im Raum ist anders als sonst (Licht aus, Gerät an): Wer dort steht
  /// oder hereinkommt, bemerkt es und kümmert sich.
  final List<Stoerung> offen = [];

  void _stoere(Waechter w, Stoerung s) {
    if (w.tun == WachTun.jagt) return;
    if (w.tun == WachTun.sucht || w.tun == WachTun.horcht) {
      // Schon unterwegs: Er geht dem neuesten Geräusch nach.
      w
        ..stoerung = s
        ..tun = WachTun.sucht
        .._weg = const []
        .._angekommen = false
        .._t = 0;
      return;
    }
    _wechsle(w, WachTun.horcht);
    w.stoerung = s;
    onGehoert?.call(w);
  }

  void _wechsle(Waechter w, WachTun t) {
    w
      ..tun = t
      .._t = 0
      .._weg = const []
      .._angekommen = false
      .._schaut = false
      .._warte = 0
      ..unruhe = 0;
  }

  // --- Ablauf ----------------------------------------------------------------------

  @override
  void schritt(double dt, double x, double y) {
    if (ende != null || dt <= 0) return;
    dt = math.min(dt, 0.1);
    zeit += dt;
    leise = geduckt && !versteckt;
    _hoereSchritte(x, y);
    wellen.removeWhere((w) => (w.alter += dt) > Schallwelle.dauer);
    for (final w in [...wuerfe]) {
      if ((w.alter += dt) < w.dauer) continue;
      wuerfe.remove(w);
      laerm(w.x, w.y, 5.5);
      onMuenze?.call(w.x, w.y);
    }
    final warGejagt = gejagt;
    argwohn = 0;
    for (final w in waechter) {
      _sehe(w, dt, x, y);
      _handle(w, dt, x, y);
      if (w.argwohn > argwohn || w.tun == WachTun.jagt) {
        argwohn = w.tun == WachTun.jagt ? 1 : w.argwohn;
        misstrauisch = w;
      }
      if (ende != null) return;
    }
    if (warGejagt && !gejagt) onEntkommen?.call();
    _anzeigeUhr += dt;
    final neu = (hinweis, anzeigeSchritt);
    if (_anzeigeUhr > 0.06 && neu != _gezeigt) {
      _anzeigeUhr = 0;
      _gezeigt = neu;
      notifyListeners();
    }
  }

  /// Schritte sind nur aufrecht zu hören, auf Kies und Blech auch geduckt ein wenig.
  void _hoereSchritte(double x, double y) {
    final weg = _ichX.isNaN ? 0.0 : dist(x, y, _ichX, _ichY);
    _ichX = x;
    _ichY = y;
    if (weg > 1.5 || versteckt) {
      _strecke = 0;
      return;
    }
    _strecke += weg;
    if (_strecke < 1.05) return;
    _strecke = 0;
    final laut = bodenlaut(x, y) * (geduckt ? 0.24 : 1);
    if (laut > 0.6) laerm(x, y, laut, eigen: true);
  }

  void _sehe(Waechter w, double dt, double x, double y) {
    w.sieht = !w.wach || versteckt ? 0 : _sicht(w, x, y);
    if (w.sieht > 0) {
      w._blind = 0;
      w._zuletzt = (x, y);
      w.argwohn = math.min(1, w.argwohn + dt * w.sieht * 1.15 / nachsicht);
      if (w.tun == WachTun.jagt) return;
      if (w.argwohn >= 1) {
        _wechsle(w, WachTun.jagt);
        alarme++;
        onEntdeckt?.call();
      } else if (w.argwohn > 0.3) {
        // „Ist da jemand?“ Er bleibt stehen und schaut genau hin.
        if (w.tun == WachTun.runde) _wechsle(w, WachTun.horcht);
        w.stoerung = Stoerung(x, y);
      }
    } else {
      w._blind += dt;
      if (w.tun != WachTun.jagt && w._blind > 0.7) w.argwohn = math.max(0, w.argwohn - dt * (w.tun == WachTun.runde ? 0.22 : 0.1));
    }
  }

  void _handle(Waechter w, double dt, double x, double y) {
    w._t += dt;
    switch (w.tun) {
      case WachTun.schlaeft:
        w.unruhe = 0;
      case WachTun.runde:
        _bemerke(w);
        if (w.tun == WachTun.runde) _geheRunde(w, dt);
      case WachTun.horcht:
        final s = w.stoerung!;
        w
          ..gleich = math.atan2(s.y - w.y, s.x - w.x)
          ..unruhe = math.min(1, w._t / 0.35)
          ..blick = Schleichen._dreh(w.blick, w.gleich, dt * 5);
        // Solange er ihn sieht, wächst der Verdacht. Sonst geht er nachsehen.
        if (w.sieht == 0 && w._t > (w.schlaeft ? 1.7 : 1.05)) {
          final alt = w.argwohn;
          _wechsle(w, WachTun.sucht);
          w.argwohn = alt;
        }
      case WachTun.sucht:
        _suche(w, dt);
      case WachTun.jagt:
        _jage(w, dt, x, y);
    }
  }

  /// Was im Zimmer nicht stimmt, fällt ihm auf, sobald er es sieht.
  void _bemerke(Waechter w) {
    for (final s in offen) {
      final d = dist(w.x, w.y, s.x, s.y);
      if (d < 7 && raster.map.roomAt(w.x.floor(), w.y.floor())?.id == raster.map.roomAt(s.x.floor(), s.y.floor())?.id && _kuemmert.putIfAbsent(s, () => w) == w) {
        return _stoere(w, s);
      }
    }
  }

  final Map<Stoerung, Waechter> _kuemmert = {};

  void _suche(Waechter w, double dt) {
    final s = w.stoerung!;
    if (!w._angekommen) {
      if (w._weg.isEmpty) {
        w._weg = _hin((w.x, w.y), (s.x, s.y));
        if (w._weg.isEmpty) w._angekommen = true;
      }
      if (_laufe(w, _suchtempo, dt) || (s.dran == null && w.sieht == 0 && dist(w.x, w.y, s.x, s.y) < 0.8)) w._angekommen = true;
      if (!w._angekommen) return;
      w._t = 0;
      w._weg = const [];
      if (s.dran != null) {
        w._zuletzt = null;
        offen.remove(s);
        _kuemmert.remove(s);
        onErledigt?.call(s, w);
      }
    }
    // Einmal umsehen, dann zurück auf die Runde.
    w.unruhe = 0.4;
    final weit = math.sin(w._t * 1.9) * 1.5;
    w
      ..gleich = w._gehblick + weit
      ..blick = Schleichen._dreh(w.blick, w._gehblick + weit, dt * 4);
    if (w._t < (s.dran == null ? 3.3 : 1.4)) return;
    w.stoerung = null;
    _wechsle(w, WachTun.runde);
    if (w.schlaeft) w._warte = 1;
  }

  void _jage(Waechter w, double dt, double x, double y) {
    w.unruhe = 0;
    // Kurz nach dem letzten Blick weiß er noch, wohin es ging. Wer vor seinen
    // Augen in den Schrank steigt, ist nicht versteckt.
    final weiss = w._blind < 0.55;
    if (weiss) w._zuletzt = (x, y);
    if (dist(w.x, w.y, x, y) < 0.8 && w._blind < 1.4) return _beende(SchleichEnde.entdeckt);
    final z = w._zuletzt!;
    if (weiss && raster.freieBahn(w.x, w.y, z.$1, z.$2, 0.2)) {
      w._weg = [z];
    } else if (w._weg.isEmpty || dist(w._weg.last.$1, w._weg.last.$2, z.$1, z.$2) > 0.8) {
      w._weg = _hin((w.x, w.y), z);
    }
    final da = w._weg.isEmpty || _laufe(w, _jagdtempo, dt);
    if (da && !weiss || w._blind > 6) {
      w.stoerung = Stoerung(z.$1, z.$2);
      _wechsle(w, WachTun.sucht);
      w
        .._angekommen = true
        ..argwohn = 0.6;
    }
  }

  void _geheRunde(Waechter w, double dt) {
    if (w._warte > 0) {
      w._warte -= dt;
      if (w._schaut) {
        final weit = math.sin(w._t * 2.1) * 1.25;
        w.blick = Schleichen._dreh(w.blick, w._gehblick + weit, dt * 3.4);
      } else {
        w.blick = Schleichen._dreh(w.blick, w._gehblick, dt * 3);
      }
      if (w._warte <= 0) w._schaut = false;
      return;
    }
    if (w.halte.isEmpty) {
      // Auf dem Posten: zurück, dann ab und zu ein Blick zur Seite.
      if (dist(w.x, w.y, w._heim.$1, w._heim.$2) > 0.3) {
        if (w._weg.isEmpty) w._weg = _hin((w.x, w.y), w._heim);
        if (w._weg.isNotEmpty && !_laufe(w, w.tempo, dt)) return;
        w._weg = const [];
      }
      if (w.schlaeft) return _wechsle(w, WachTun.schlaeft);
      w
        .._gehblick = w._grundblick + (w._zufall.nextDouble() - 0.5) * 2.2
        .._warte = 2.4 + w._zufall.nextDouble() * 2.6;
      return;
    }
    final h = w.halte[w._station];
    if (w._weg.isEmpty) w._weg = _hin((w.x, w.y), (h.x, h.y));
    if (w._weg.isNotEmpty && !_laufe(w, w.tempo, dt)) return;
    w
      .._weg = const []
      .._t = 0
      .._warte = math.max(h.pause, h.umdrehen ? 2.6 : 0)
      .._schaut = h.umdrehen;
    final n = w.halte.length;
    if (n < 2) return;
    if (w.kreis) {
      w._station = (w._station + 1) % n;
    } else {
      if (w._station + w._richtung < 0 || w._station + w._richtung >= n) w._richtung = -w._richtung;
      w._station += w._richtung;
    }
  }

  /// Ein Stück auf seinem Weg. Wahr, wenn er da ist.
  bool _laufe(Waechter w, double tempo, double dt) {
    var rest = tempo * dt;
    while (rest > 1e-9 && w._weg.isNotEmpty) {
      final (zx, zy) = w._weg.first;
      final d = dist(w.x, w.y, zx, zy), k = math.min(d, rest);
      if (d > 1e-6) {
        w
          .._gehblick = math.atan2(zy - w.y, zx - w.x)
          ..x += (zx - w.x) * k / d
          ..y += (zy - w.y) * k / d;
      }
      rest -= k;
      w._schritte += k;
      if (k >= d - 1e-9) w._weg = w._weg.sublist(1);
    }
    if (w._schritte > 0.95) {
      w._schritte = 0;
      final d = dist(w.x, w.y, _ichX, _ichY);
      if (d < hoerweite) {
        _welle(Schallwelle(w.x, w.y, w.tun == WachTun.jagt ? 1.5 : 1, fern: true));
        onSchritt?.call(w, 1 - d / hoerweite);
      }
    }
    w.blick = Schleichen._dreh(w.blick, w._gehblick, dt * (w.tun == WachTun.jagt ? 9 : 5));
    return w._weg.isEmpty;
  }

  /// Weg dorthin, notfalls bis vor das Möbel, das dort steht.
  List<(double, double)> _hin((double, double) von, (double, double) nach) {
    final z = raster.nearestWalkable(nach.$1.floor(), nach.$2.floor(), maxRadius: 2);
    if (z == null) return const [];
    return _planen(von, raster.canStand(nach.$1, nach.$2) ? nach : (z.x + 0.5, z.y + 0.5));
  }

  @override
  bool _tuerZu(Pt p) {
    if (!raster.isDoor(p.x, p.y) || offeneTueren.contains(p)) return false;
    bool nah(double x, double y) => (x - p.x - 0.5).abs() < 0.95 && (y - p.y - 0.5).abs() < 0.95;
    return !(nah(_ichX, _ichY) && !abgeschlossen.contains(p) || waechter.any((w) => nah(w.x, w.y)));
  }

  /// Wie deutlich [w] jemanden an dieser Stelle sähe (0 gar nicht).
  double siehtBei(Waechter w, double x, double y) {
    final (ix, iy) = (_ichX, _ichY);
    _ichX = x;
    _ichY = y;
    final s = w.wach ? _sicht(w, x, y) : 0.0;
    _ichX = ix;
    _ichY = iy;
    return s;
  }

  @override
  double blickweite(SchleichFigur f, double winkel) => f is Waechter && !f.wach ? 0 : super.blickweite(f, winkel);

  @override
  void _bewege(double dt, double x, double y) {}
  @override
  void _werte(double dt, double x, double y) {}

  /// Von außen: Das Ziel ist erreicht, der Einsatz ist zu Ende.
  void geschafft() => _beende(SchleichEnde.gelungen);
}
