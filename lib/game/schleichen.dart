import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'scene/figur_rig.dart' show fnv32;
import 'scene/prop_painter.dart';

part 'beschattung.dart';
part 'nachtwache.dart';

/// Wie ein heimlicher Gang endet.
enum SchleichEnde { gelungen, entdeckt, verloren }

/// Was der Detektiv gerade wissen muss.
enum SchleichHinweis {
  /// Noch zu weit weg, um etwas zu verstehen.
  naeher,

  /// Alles gut: zuhören, dranbleiben.
  weiter,

  /// Gleich dreht sich jemand um.
  gleich,

  /// Er wird gesehen: weg aus dem Blickfeld.
  gesehen,

  /// Die verfolgte Person ist fast außer Reichweite.
  spurKalt,
}

/// Ein Satz eines belauschten Gesprächs. [person] ist die Kennung im Renderer.
class LauschSatz {
  const LauschSatz(this.person, this.text);
  final String person, text;
}

/// Eine Station auf dem Weg einer verfolgten Person: Sie bleibt [pause]
/// Sekunden stehen, und mit [umdrehen] schaut sie sich dort um.
class SchleichHalt {
  const SchleichHalt(this.x, this.y, {this.pause = 0, this.umdrehen = false});
  final double x, y, pause;
  final bool umdrehen;
}

/// Jemand, der den Detektiv nicht bemerken soll.
class SchleichFigur {
  SchleichFigur(this.id, this.x, this.y, this.blick);

  final String id;
  double x, y;

  /// Blickrichtung (Bogenmaß in Kachelkoordinaten, 0 zeigt nach Osten).
  double blick;

  /// Gleich dreht sie sich um: 0 ruhig, 1 jetzt. Wohin, steht in [gleich].
  double unruhe = 0, gleich = 0;

  /// Wie deutlich sie den Detektiv in diesem Augenblick sieht (0 gar
  /// nicht, ab 1 genau).
  double sieht = 0;
}

/// Heimlich zuhören oder jemandem folgen: die Regeln, ohne Bild und ohne Uhr.
///
/// Der Renderer ruft [schritt] in jedem Bild mit der Stelle des Detektivs auf,
/// stellt die [figuren] danach hin und zeichnet, was sie sehen. Eine Figur
/// sieht nur in ihrem Blickfeld, nur bis [sichtweite] und nicht durch Wände
/// oder hohe Möbel. Wer gesehen wird, macht sie misstrauisch ([argwohn]); ist
/// das Maß voll, ist der Gang vorbei ([ende]). Alles hängt nur von Ort, Zeit
/// und Kennung ab, nie vom Täter.
sealed class Schleichen extends ChangeNotifier {
  Schleichen(this.raster, {this.sichtweite = 4.8, this.oeffnung = 1.55, this.nachsicht = 1, this.onNah, this.onEnde}) : _deckung = _deckungAus(raster.map);

  final TileGrid raster;

  /// So weit (Kacheln) und so breit (Bogenmaß) reicht ein Blick bei Licht.
  final double sichtweite, oeffnung;

  /// Größer heißt leichter: So viel länger dauert es, bis jemand Verdacht
  /// schöpft.
  final double nachsicht;

  /// Zum ersten Mal nah genug und dabei ungesehen.
  final VoidCallback? onNah;

  /// Der Gang ist vorbei, genau einmal.
  final void Function(SchleichEnde ende)? onEnde;

  /// Wie hell es an einer Stelle ist (0 dunkel, 1 hell); der Renderer setzt es.
  /// Im Dunkeln reicht ein Blick nur halb so weit.
  double Function(double x, double y) helligkeit = (_, _) => 1;

  List<SchleichFigur> get figuren;

  /// Alle, deren Stelle dieser Gang bestimmt.
  Iterable<SchleichFigur> get gefuehrte => figuren;

  /// Soll jemand den Detektiv nicht bemerken? Dann sucht sich der Spieler seinen Weg selbst.
  bool get heimlich => true;

  /// Läuft der Gang weiter, auch wenn die Seite die Eingabe sperrt?
  bool get laeuftWeiter => false;

  /// Wie weit der Gang gediehen ist, und wie misstrauisch die anderen sind.
  double fortschritt = 0, argwohn = 0;

  /// Wie nah der Detektiv am Geschehen ist: 0 zu weit weg, 1 ganz nah.
  double naehe = 0;

  SchleichEnde? ende;

  /// Geht der Detektiv geduckt und langsam? Das tut er in ihrer Nähe von selbst.
  bool leise = false;

  /// Wer den Detektiv zuletzt gesehen hat.
  SchleichFigur? misstrauisch;

  double _ungesehen = 9, _gesehen = 0;
  bool _warNah = false;

  /// Ein Zeitschritt von [dt] Sekunden; der Detektiv steht bei ([x], [y]).
  void schritt(double dt, double x, double y) {
    if (ende != null || dt <= 0) return;
    _bewege(dt, x, y);
    var gesehen = 0.0;
    for (final f in figuren) {
      f.sieht = _sicht(f, x, y);
      if (f.sieht > gesehen) {
        gesehen = f.sieht;
        misstrauisch = f;
      }
    }
    if (gesehen > 0) {
      _ungesehen = 0;
      _gesehen += dt;
      // Ein kurzer Blick allein weckt noch keinen Verdacht.
      if (_gesehen > 0.3) argwohn = math.min(1, argwohn + dt * gesehen * 1.05 / nachsicht);
    } else {
      _ungesehen += dt;
      if (_ungesehen > 0.3) _gesehen = 0;
      if (_ungesehen > 0.8) argwohn = math.max(0, argwohn - dt * 0.24);
    }
    if (!_warNah && nahGenug && gesehen == 0) {
      _warNah = true;
      onNah?.call();
    }
    if (argwohn >= 1) return _beende(SchleichEnde.entdeckt);
    _werte(dt, x, y);
    final neu = (hinweis, anzeigeSchritt);
    if (ende == null && neu != _gezeigt) {
      _gezeigt = neu;
      notifyListeners();
    }
  }

  (SchleichHinweis, int)? _gezeigt;

  SchleichHinweis get hinweis => switch (this) {
        _ when figuren.any((f) => f.sieht > 0) => SchleichHinweis.gesehen,
        final Verfolgen v when v.kalt > 0.15 => SchleichHinweis.spurKalt,
        final Beschattung b when b.kalt > 0.15 => SchleichHinweis.spurKalt,
        _ when leise && figuren.any((f) => f.unruhe > 0) => SchleichHinweis.gleich,
        _ when !nahGenug => SchleichHinweis.naeher,
        _ => SchleichHinweis.weiter,
      };

  /// Ändert sich, sobald eine Anzeige neu geschrieben werden muss.
  int get anzeigeSchritt => 0;

  /// Nah genug, damit es weitergeht.
  bool get nahGenug;

  void _bewege(double dt, double x, double y);
  void _werte(double dt, double x, double y);

  void _beende(SchleichEnde e) {
    if (ende != null) return;
    ende = e;
    leise = false;
    if (e == SchleichEnde.gelungen) fortschritt = 1;
    for (final f in figuren) {
      f.unruhe = 0;
    }
    notifyListeners();
    onEnde?.call(e);
  }

  // --- Sehen -------------------------------------------------------------------

  static Set<Pt> _deckungAus(MapDef map) => {
        for (final p in map.props)
          if (p.spec.blocks && !_schmal.contains(p.type) && PropPainter.topZ(p) >= 0.5) Pt(p.x, p.y),
      };

  /// Zu schmal, um sich dahinter zu verstecken.
  static const _schmal = {'chair', 'seat', 'bar_stool', 'candles', 'lamp', 'party_bank', 'party_laterne', 'neon_sign', 'toilet'};

  /// Möbel, hinter denen man geduckt verschwindet.
  final Set<Pt> _deckung;

  bool istDeckung(int x, int y) => _deckung.contains(Pt(x, y));

  double _weite(double x, double y) => sichtweite * (0.5 + 0.5 * helligkeit(x, y).clamp(0.0, 1.0));

  double _sicht(SchleichFigur f, double x, double y) {
    final d = dist(f.x, f.y, x, y);
    // Wer sie fast berührt, wird immer bemerkt.
    if (d < 0.9) return 1.5;
    final weite = _weite(x, y);
    if (d > weite) return 0;
    if (_winkel(math.atan2(y - f.y, x - f.x), f.blick).abs() > oeffnung / 2) return 0;
    if (_strahl(f.x, f.y, x, y) < d - 0.05) return 0;
    return 1.5 - 1.25 * d / weite;
  }

  /// Wie weit [f] in Richtung [winkel] sieht (Kacheln), für das Blickfeld.
  double blickweite(SchleichFigur f, double winkel) {
    final w = _weite(f.x, f.y);
    return _strahl(f.x, f.y, f.x + math.cos(winkel) * w, f.y + math.sin(winkel) * w);
  }

  /// Strecke von ([ax], [ay]) in Richtung ([bx], [by]) bis zum ersten
  /// Hindernis, höchstens bis zum Ziel. [moebel]: Halten auch Möbel auf?
  double _strahl(double ax, double ay, double bx, double by, {bool moebel = true}) {
    final d = dist(ax, ay, bx, by);
    if (d < 1e-6) return 0;
    final ex = (bx - ax) / d, ey = (by - ay) / d;
    final hier = Pt(ax.floor(), ay.floor());
    var alt = hier;
    for (var s = 0.1; s < d; s += 0.1) {
      final p = Pt((ax + ex * s).floor(), (ay + ey * s).floor());
      if (p == alt) continue;
      alt = p;
      if (_haeltAuf(p.x, p.y) || _tuerZu(p)) return s;
      if (moebel && p != hier && _deckung.contains(p)) return s;
    }
    return d;
  }

  /// Gerade Strecken von Ecke zu Ecke statt Kachel für Kachel.
  List<(double, double)> _planen((double, double) von, (double, double) nach) {
    final kacheln = raster.findPath(Pt(von.$1.floor(), von.$2.floor()), Pt(nach.$1.floor(), nach.$2.floor()));
    if (kacheln == null) return const [];
    final punkte = [for (final k in kacheln) (k.x + 0.5, k.y + 0.5)];
    if (punkte.isEmpty) return [nach];
    if (raster.canStand(nach.$1, nach.$2)) punkte.last = nach;
    final aus = <(double, double)>[];
    var hier = von;
    var i = 0;
    while (i < punkte.length) {
      var weit = i;
      while (weit + 1 < punkte.length && raster.freieBahn(hier.$1, hier.$2, punkte[weit + 1].$1, punkte[weit + 1].$2)) {
        weit++;
      }
      hier = punkte[weit];
      aus.add(hier);
      i = weit + 1;
    }
    return aus;
  }

  /// Mauer, durch die man nicht sieht.
  bool _haeltAuf(int x, int y) => raster.blocksSight(x, y);

  /// Eine geschlossene Tür, durch die gerade niemand geht. Beim Belauschen und
  /// Folgen stehen alle Türen offen.
  bool _tuerZu(Pt p) => false;

  static double _winkel(double a, double b) {
    var d = (a - b) % (math.pi * 2);
    if (d > math.pi) d -= math.pi * 2;
    return d;
  }

  static double _dreh(double a, double b, double hoechstens) => a + _winkel(b, a).clamp(-hoechstens, hoechstens);
}

/// Zwei oder mehr Personen reden (oder eine telefoniert), und der Detektiv hört
/// zu. Das Gespräch geht nur weiter, solange er nah genug ist, es entgeht ihm
/// also nichts. Ab und zu schaut sich jemand um.
class Belauschen extends Schleichen {
  Belauschen(
    super.raster, {
    required Map<String, (double, double)> leute,
    required this.saetze,
    this.hoerweite = 3.8,
    this.sekundenJeZeichen = 0.055,
    double? blickZu,
    super.sichtweite,
    super.oeffnung,
    super.nachsicht,
    super.onNah,
    super.onEnde,
  })  : mitte = (
          leute.values.fold(0.0, (s, p) => s + p.$1) / leute.length,
          leute.values.fold(0.0, (s, p) => s + p.$2) / leute.length,
        ),
        _zufall = math.Random(fnv32(leute.keys.join('+'))) {
    for (final MapEntry(key: id, value: (x, y)) in leute.entries) {
      final b = leute.length == 1 ? blickZu ?? math.pi / 4 : math.atan2(mitte.$2 - y, mitte.$1 - x);
      figuren.add(SchleichFigur(id, x, y, b));
      _grundblick.add(b);
    }
    for (final s in saetze) {
      _laenge += _zeichen(s);
      _bis.add(_laenge);
    }
  }

  final List<LauschSatz> saetze;

  /// So weit (Kacheln) trägt das Gespräch.
  final double hoerweite;
  final double sekundenJeZeichen;

  /// Mitte zwischen den Sprechenden.
  final (double, double) mitte;

  @override
  final List<SchleichFigur> figuren = [];
  final List<double> _grundblick = [];
  final List<int> _bis = [];
  int _laenge = 0;
  final math.Random _zufall;

  // Umsehen: wer, wohin, und wie weit der Ablauf ist (Sekunden).
  int _wer = -1;
  double _t = 0, _naechstes = 3.4, _zielblick = 0;

  static const _ankuendigen = 1.1, _schauen = 1.7;

  /// Kurze Sätze stehen trotzdem lange genug.
  static int _zeichen(LauschSatz s) => math.max(24, s.text.length + 10);

  /// Nummer des laufenden Satzes, und wie viel davon gesprochen ist (0..1).
  int get satz => _satz;
  int _satz = 0;
  double get satzGrad {
    final von = _satz == 0 ? 0 : _bis[_satz - 1];
    return _laenge == 0 ? 0 : ((fortschritt * _laenge - von) / (_bis[_satz] - von)).clamp(0.0, 1.0);
  }

  /// So viele Wörter des laufenden Satzes sind schon gefallen. Jeder Satz
  /// steht am Ende noch einen Augenblick ganz da.
  int get worte => (satzGrad * 1.3 * _worteIn(_satz)).ceil().clamp(0, _worteIn(_satz));
  int _worteIn(int i) => i < saetze.length ? saetze[i].text.split(' ').length : 0;

  @override
  int get anzeigeSchritt => _satz * 1000 + worte + (naehe > 0 ? 500 : 0);

  @override
  bool get nahGenug => naehe >= 0.35;

  /// Ab hier versteht man die Worte.
  double get nahweite => hoerweite * (1 - 0.35 * 0.55);

  @override
  void _bewege(double dt, double x, double y) {
    _t += dt;
    if (_wer < 0) {
      if (_t >= _naechstes) {
        _wer = _zufall.nextInt(figuren.length);
        final weg = 1.3 + _zufall.nextDouble() * 1.2;
        _zielblick = _grundblick[_wer] + (_zufall.nextBool() ? weg : -weg);
        _t = 0;
      }
    } else if (_t > _ankuendigen + _schauen) {
      figuren[_wer].unruhe = 0;
      _wer = -1;
      _t = 0;
      _naechstes = 3.2 + _zufall.nextDouble() * 3;
    }
    for (var i = 0; i < figuren.length; i++) {
      final f = figuren[i];
      final schaut = i == _wer && _t >= _ankuendigen;
      f.unruhe = i == _wer && !schaut ? _t / _ankuendigen : 0;
      if (i == _wer) f.gleich = _zielblick;
      final ziel = schaut ? _zielblick + math.sin((_t - _ankuendigen) * 3.4) * 0.3 : _grundblick[i];
      f.blick = Schleichen._dreh(f.blick, ziel, dt * 5);
    }
    final d = dist(x, y, mitte.$1, mitte.$2);
    leise = figuren.any((f) => dist(f.x, f.y, x, y) < math.max(hoerweite, sichtweite) + 0.8);
    // Wände schlucken die Stimmen, eine Tür dämpft sie nicht.
    final frei = _strahl(mitte.$1, mitte.$2, x, y, moebel: false) >= d - 0.05;
    naehe = frei ? ((hoerweite - d) / (hoerweite * 0.55)).clamp(0.0, 1.0) : 0;
  }

  @override
  void _werte(double dt, double x, double y) {
    if (!nahGenug || saetze.isEmpty) return;
    fortschritt = math.min(1, fortschritt + dt / (_laenge * sekundenJeZeichen));
    final neu = _bis.indexWhere((b) => fortschritt * _laenge < b);
    if (neu >= 0) _satz = neu;
    if (fortschritt >= 1) _beende(SchleichEnde.gelungen);
  }

  /// Umriss des Gebiets, in dem man die Worte versteht (Kachelkoordinaten).
  late final List<(double, double)> hoerfeld = [
    for (var i = 0; i < 72; i++)
      if (i * math.pi / 36 case final a)
        if (_strahl(mitte.$1, mitte.$2, mitte.$1 + math.cos(a) * nahweite, mitte.$2 + math.sin(a) * nahweite, moebel: false) case final s)
          (mitte.$1 + math.cos(a) * s, mitte.$2 + math.sin(a) * s),
  ];
}

/// Einer Person unbemerkt folgen. Sie geht die Stationen [halte] ab, bleibt
/// zwischendurch stehen und dreht sich um. Zu nah: Sie sieht einen. Zu weit
/// weg: Sie ist fort.
class Verfolgen extends Schleichen {
  Verfolgen(
    super.raster, {
    required String person,
    required (double, double) start,
    required List<SchleichHalt> halte,
    this.tempo = 1.55,
    this.verlustweite = 8,
    super.sichtweite,
    super.oeffnung,
    super.nachsicht,
    super.onNah,
    super.onEnde,
  }) : _zufall = math.Random(fnv32(person)) {
    var von = start;
    for (final h in halte) {
      final weg = _planen(von, (h.x, h.y));
      _strecken.add((weg: weg, halt: h));
      for (final p in weg) {
        _gesamt += dist(von.$1, von.$2, p.$1, p.$2);
        von = p;
      }
    }
    final erst = _strecken.expand((s) => s.weg).firstOrNull;
    figur = SchleichFigur(person, start.$1, start.$2, erst == null ? math.pi / 4 : math.atan2(erst.$2 - start.$2, erst.$1 - start.$1));
    _spuren.add(start);
    _naechstes = 4 + _zufall.nextDouble() * 2;
  }

  /// Kacheln je Sekunde.
  final double tempo;

  /// Ab dieser Entfernung wird die Spur kalt.
  final double verlustweite;

  late final SchleichFigur figur;
  final List<({List<(double, double)> weg, SchleichHalt halt})> _strecken = [];
  final math.Random _zufall;
  double _gesamt = 0, _gegangen = 0;
  int _strecke = 0, _punkt = 0;

  /// Wartet noch (Sekunden), und ab wann sie sich dabei umdreht.
  double _warte = 1.4, _umdrehenAb = double.infinity, _naechstes = 5;
  double _gehblick = 0, _t = 0;

  static const _ankuendigen = 1.0, _schauen = 1.6;

  /// Wie kalt die Spur ist: Bei 1 ist die Person fort.
  double kalt = 0;

  /// Wo sie zuletzt gegangen ist, älteste Stelle zuerst.
  List<(double, double)> get spuren => _spuren;
  final List<(double, double)> _spuren = [];

  @override
  List<SchleichFigur> get figuren => [figur];

  @override
  bool get nahGenug => naehe > 0.2;

  @override
  void _bewege(double dt, double x, double y) {
    final f = figur;
    if (_warte > 0) {
      _warte -= dt;
      _t += dt;
      final schaut = _t >= _umdrehenAb;
      f.gleich = _gehblick + math.pi;
      f.unruhe = _umdrehenAb.isFinite && !schaut ? (1 - (_umdrehenAb - _t) / _ankuendigen).clamp(0.0, 1.0) : 0;
      f.blick = Schleichen._dreh(f.blick, schaut ? _gehblick + math.pi + math.sin((_t - _umdrehenAb) * 3) * 0.35 : _gehblick, dt * (schaut ? 6 : 4));
      if (_warte <= 0) {
        f.unruhe = 0;
        _umdrehenAb = double.infinity;
        _naechstes = 4.5 + _zufall.nextDouble() * 3;
      }
    } else if (_strecke < _strecken.length) {
      _naechstes -= dt;
      var rest = tempo * dt;
      while (rest > 1e-9 && _strecke < _strecken.length) {
        final s = _strecken[_strecke];
        if (_punkt >= s.weg.length) {
          _strecke++;
          _punkt = 0;
          if (s.halt.pause > 0 || s.halt.umdrehen) _halte(s.halt.pause, s.halt.umdrehen);
          break;
        }
        final (zx, zy) = s.weg[_punkt];
        final d = dist(f.x, f.y, zx, zy), k = math.min(d, rest);
        if (d > 1e-6) {
          _gehblick = math.atan2(zy - f.y, zx - f.x);
          f.x += (zx - f.x) * k / d;
          f.y += (zy - f.y) * k / d;
        }
        rest -= k;
        _gegangen += k;
        if (k >= d - 1e-9) _punkt++;
      }
      f.blick = Schleichen._dreh(f.blick, _gehblick, dt * 6);
      final letzte = _spuren.last;
      if (dist(letzte.$1, letzte.$2, f.x, f.y) > 0.5) {
        _spuren.add((f.x, f.y));
        if (_spuren.length > 40) _spuren.removeAt(0);
      }
      // Unterwegs bleibt sie manchmal stehen und lauscht, nie mitten in der Tür.
      if (_naechstes <= 0 && _warte <= 0 && _strecke < _strecken.length && !raster.isDoor(f.x.floor(), f.y.floor())) _halte(0, true);
    }
    final d = dist(f.x, f.y, x, y);
    leise = d < 4.2;
    naehe = ((verlustweite - d) / (verlustweite - 2)).clamp(0.0, 1.0);
  }

  void _halte(double pause, bool umdrehen) {
    _t = 0;
    _umdrehenAb = umdrehen ? _ankuendigen : double.infinity;
    _warte = math.max(pause, umdrehen ? _ankuendigen + _schauen : 0);
  }

  @override
  void _werte(double dt, double x, double y) {
    fortschritt = _gesamt <= 0 ? 1 : (_gegangen / _gesamt).clamp(0.0, 1.0);
    kalt = (kalt + (naehe <= 0 ? dt / 5 : -dt * 0.6)).clamp(0.0, 1.0);
    if (kalt >= 1) return _beende(SchleichEnde.verloren);
    if (_strecke >= _strecken.length && _warte <= 0) _beende(naehe > 0 ? SchleichEnde.gelungen : SchleichEnde.verloren);
  }
}
