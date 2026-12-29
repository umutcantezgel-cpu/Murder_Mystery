import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was man mit einem Ding tun muss, damit es klingt.
enum Lautgeste { schuetteln, ruehren, fallen, halten, klopfen }

/// Wie die Feder ein Geräusch schreibt. [x] läuft von 0 bis 1, heraus kommt ein Ausschlag zwischen -1 und 1.
const klangformen = <String, double Function(double x)>{
  'glocke': _glocke,
  'ruehren': _ruehren,
  'klack': _klack,
  'schniefen': _schniefen,
  'raeuspern': _raeuspern,
  'klimpern': _klimpern,
  'muenze': _muenze,
  'scheppern': _scheppern,
  'plumps': _plumps,
  'klopfen': _klopfen,
  'kichern': _kichern,
  'quietschen': _quietschen,
  'niesen': _niesen,
  'zacken': _zacken,
};

const _p2 = 2 * math.pi;
double _huelle(double x, double a, double b) => x <= a || x >= b ? 0 : math.sin(math.pi * (x - a) / (b - a));

/// Ein spitzer Zacken bei [m], nach oben, nach unten und ein wenig nach.
double _spitz(double x, double m, double hoch, [double breit = 0.022]) {
  final d = (x - m) / breit;
  if (d < -1 || d > 3) return 0;
  if (d < 0) return hoch * (1 + d);
  if (d < 1) return hoch * (1 - 1.6 * d);
  return -0.6 * hoch * (1 - (d - 1) / 2);
}

double _glocke(double x) => x < 0.08 ? 0 : (x < 0.3 ? 0.92 * math.sin(math.pi * (x - 0.08) / 0.22) : -0.62 * math.sin(_p2 * (x - 0.3) * 8) * math.exp(-4.2 * (x - 0.3)));
double _ruehren(double x) => 0.17 * math.sin(_p2 * 6 * x);
double _klack(double x) => _spitz(x, 0.3, 0.88) + _spitz(x, 0.5, 0.42) + _spitz(x, 0.62, 0.2);
double _schniefen(double x) => x < 0.14 || x > 0.76 ? 0 : 0.72 * math.pow((x - 0.14) / 0.62, 1.4) * (0.55 + 0.45 * math.sin(_p2 * x * 19)) * (x > 0.73 ? (0.76 - x) / 0.03 : 1);
double _raeuspern(double x) => 0.5 * _huelle(x, 0.1, 0.36) * math.sin(_p2 * x * 21) + 0.86 * _huelle(x, 0.44, 0.88) * math.sin(_p2 * x * 17);
double _klimpern(double x) {
  var v = 0.0;
  for (final (m, h) in const [(0.12, 0.4), (0.2, -0.62), (0.29, 0.5), (0.36, 0.7), (0.46, -0.44), (0.53, 0.66), (0.62, 0.36), (0.7, -0.58), (0.8, 0.3)]) {
    v += _spitz(x, m, h, 0.016);
  }
  return v;
}

double _muenze(double x) {
  var v = 0.0, m = 0.1, d = 0.2, h = 0.8;
  for (var i = 0; i < 11 && m < 0.95; i++) {
    v += _spitz(x, m, h, 0.014);
    m += d;
    d *= 0.76;
    h *= 0.82;
  }
  return v;
}

double _scheppern(double x) => x < 0.08 ? 0 : 0.95 * math.exp(-2.6 * (x - 0.08)) * math.sin(_p2 * (24 * x - 9 * x * x)) * (x > 0.94 ? (1 - x) / 0.06 : 1);
double _plumps(double x) => 0.9 * _huelle(x, 0.24, 0.52) - 0.34 * _huelle(x, 0.52, 0.76);
double _klopfen(double x) => _spitz(x, 0.2, 0.66) + _spitz(x, 0.46, 0.66) + _spitz(x, 0.72, 0.66);
double _kichern(double x) {
  var v = 0.0;
  for (final (i, h) in const [0.28, 0.48, 0.62, 0.5, 0.34, 0.2].indexed) {
    v += h * _huelle(x, 0.1 + i * 0.13, 0.22 + i * 0.13);
  }
  return v;
}

double _quietschen(double x) => 0.42 * _huelle(x, 0.06, 0.94) * math.sin(_p2 * (6 * x + 11 * x * x));
double _niesen(double x) => x < 0.1 ? 0 : (x < 0.58 ? 0.34 * (x - 0.1) / 0.48 * (0.8 + 0.2 * math.sin(_p2 * x * 12)) : _spitz(x, 0.61, 0.98, 0.05) + 0.2 * _huelle(x, 0.74, 0.94) * math.sin(_p2 * x * 14));
double _zacken(double x) => _spitz(x, 0.5, 0.96, 0.02);

/// Ein Geräusch, das man selbst nachmacht. [da]: Es steht auf dem alten Streifen.
class Laut {
  Laut(this.nr, Map<String, Object?> j)
    : name = '${j['name'] ?? ''}',
      zettel = '${j['zettel'] ?? ''}',
      bild = '${j['bild'] ?? 'glocke'}',
      klang = '${j['klang'] ?? 'glocke'}',
      form = '${j['form'] ?? 'glocke'}',
      text = '${j['text'] ?? ''}',
      geste = Lautgeste.values.asNameMap()[j['geste']] ?? Lautgeste.halten,
      minute = (j['minute'] as num? ?? 0).toDouble(),
      ende = (j['ende'] as num? ?? j['minute'] as num? ?? 0).toDouble(),
      da = j['fehlt'] != true;

  final int nr;
  final String name, zettel, bild, klang, form, text;
  final Lautgeste geste;

  /// Wann es zu hören war. Dauert es länger, reicht es von [minute] bis [ende].
  final double minute, ende;
  final bool da;

  /// So viel davon steht schon auf dem Zettel, und so viel ist schon zu hören gewesen.
  double fort = 0, ziel = 0;
  bool geschrieben = false, erledigt = false;

  bool um(double t) => t > minute - 0.45 && t < ende + 0.45;
  double wert(double x) => x < 0 || x > 1 ? 0 : klangformen[form]!(x);
}

enum Laermding { klingt, geschrieben, genommen, raste, passt, fehlt, andereZeit, echo, nurLinie, dochDa, ohneZettel, alle, taub, schonGlatt, nochNicht, fertig }

/// Ein Messgerät hat aufgeschrieben, wie laut ein Abend war. Man macht jedes Geräusch noch einmal, die Feder schreibt es auf einen
/// durchsichtigen Zettel, und den legt man auf den alten Streifen: Zacken auf Zacken oder nur eine glatte Linie.
class LaermSpiel extends ChangeNotifier {
  LaermSpiel(this.szene) {
    laute = [for (final (i, e) in (szene['laute'] as List? ?? const []).indexed) Laut(i, (e as Map).cast<String, Object?>())];
    von = szene.zahl('von', -10);
    bis = szene.zahl('bis', 15);
    final t = szene['taub'];
    if (t is List && t.length == 2) {
      taubVon = (t[0] as num).toDouble();
      taubBis = (t[1] as num).toDouble();
    }
    _schreibe();
    rolle = szene.zahl('anfangs', laute.isEmpty ? 0 : (von + bis) / 2).roundToDouble();
  }

  final Map<String, Object?> szene;
  late final List<Laut> laute;
  late final double von, bis;

  /// Zwischen diesen Minuten hört das Gerät nichts. [taubVon] sucht man am Ende selbst.
  double? taubVon, taubBis;

  /// Diese Minute liegt gerade unter dem Zettel, und so schnell läuft der Streifen.
  late double rolle;
  double tempo = 0;
  double? _hin;
  bool haelt = false;

  /// Dieser Zettel liegt auf dem Streifen, dieses Geräusch klingt gerade.
  Laut? aktiv, klingt;

  /// Seit wann der Zettel liegt, seit wann ein Werkzeug auf dem Streifen ist, und welches.
  double seitZettel = 9, seitZeug = 9, seitGanz = 0;
  bool stempelt = false, falsch = false;

  /// Zuletzt fertig geworden.
  Laut? zuletzt;
  int tipps = 0, hilfe = 0, fehler = 0;
  bool taubGefunden = false;

  static const jeMinute = 200, zettelBreit = 1.3, schreibt = 1.0;
  late final Float32List _linie;

  bool istTaub(double t) => taubVon != null && t >= taubVon! && t <= taubBis!;
  bool get allesDa => laute.every((l) => l.erledigt);
  bool get geschafft => allesDa && (taubVon == null || taubGefunden);
  bool get fertig => geschafft && seitGanz > 2.6;
  int get erledigt => laute.where((l) => l.erledigt).length;

  /// Alle Geräusche sind verglichen, jetzt fehlt noch die Stelle, ab der nichts mehr kommt.
  bool get suchtAnfang => allesDa && !geschafft;
  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));

  void _schreibe() {
    final n = ((bis - von) * jeMinute).ceil() + 1;
    _linie = Float32List(n);
    void lege(String form, double mitte, [double ende = double.nan]) {
      final f = klangformen[form]!, bisT = ende.isNaN ? mitte : ende;
      for (var i = math.max(0, ((mitte - 0.5 - von) * jeMinute).floor()); i < math.min(n, ((bisT + 0.5 - von) * jeMinute).ceil()); i++) {
        final x = von + i / jeMinute - mitte + 0.5;
        if (x < 0) continue;
        if (ende.isNaN && x > 1) break;
        // Was länger dauert, wiederholt sich jede Minute.
        _linie[i] += f(ende.isNaN ? x : x % 1);
      }
    }

    for (final l in laute) {
      if (l.da) l.ende > l.minute ? lege(l.form, l.minute, l.ende) : lege(l.form, l.minute);
    }
    for (final e in szene['echos'] as List? ?? const []) {
      lege(laute[((e as Map)['laut'] as num).toInt()].form, (e['minute'] as num).toDouble());
    }
    for (final e in szene['andere'] as List? ?? const []) {
      lege('${(e as Map)['form']}', (e['minute'] as num).toDouble());
    }
    for (var i = 0; i < n; i++) {
      final t = von + i / jeMinute;
      // Auch in der Stille atmet jemand.
      _linie[i] = istTaub(t) ? 0 : (_linie[i] + 0.022 * math.sin(t * 43) + 0.016 * math.sin(t * 97 + 1) + 0.014 * math.sin(t * 171 + 2)).clamp(-1, 1);
    }
  }

  /// So weit schlägt die alte Linie in Minute [t] aus.
  double wert(double t) {
    final x = (t - von) * jeMinute, i = x.floor();
    if (i < 0 || i >= _linie.length - 1) return 0;
    return _linie[i] + (_linie[i + 1] - _linie[i]) * (x - i);
  }

  /// In Minute [t] steht dasselbe Geräusch noch einmal, nur gehört es nicht dorthin.
  bool echoBei(Laut l, double t) => (szene['echos'] as List? ?? const []).any((e) => ((e as Map)['laut'] as num).toInt() == l.nr && ((e['minute'] as num) - t).abs() < 0.45);

  // Die Geräusche.

  /// [l] klingt ein Stück weiter, [menge] 1 ist das ganze Geräusch.
  Laermding? toene(Laut l, double menge) {
    if (geschafft || l.erledigt || l.geschrieben || laeuft) return null;
    final neu = klingt != l;
    klingt = l;
    l.ziel = math.min(1, l.ziel + menge);
    hilfe = 0;
    notifyListeners();
    return neu ? Laermding.klingt : null;
  }

  /// Der Zettel von [l] kommt noch einmal auf den Streifen.
  Laermding? nimm(Laut l) {
    if (geschafft || l.erledigt || !l.geschrieben || aktiv == l || laeuft) return null;
    aktiv = l;
    seitZettel = 0;
    hilfe = 0;
    notifyListeners();
    return Laermding.genommen;
  }

  // Der Streifen.

  double get _links => von + 0.65;
  double get _rechts => bis - 0.65;

  void ziehe(double minuten) {
    if (geschafft) return;
    _hin = null;
    haelt = true;
    rolle = (rolle + minuten).clamp(_links, _rechts);
    notifyListeners();
  }

  void lasse(double schwung) {
    haelt = false;
    tempo = schwung.clamp(-14, 14);
    notifyListeners();
  }

  void rolleZu(double t) {
    _hin = t.clamp(_links, _rechts);
    haelt = false;
    tempo = 0;
    notifyListeners();
  }

  /// Hier steht das Geräusch: Der Zettel passt auf die alte Linie.
  bool get laeuft => seitZeug < 0.75;
  double get _hier => rolle.roundToDouble();

  Laermding? stempel() {
    if (geschafft || laeuft) return null;
    if (suchtAnfang) return null;
    final l = aktiv;
    if (l == null) return Laermding.ohneZettel;
    return _zeug(true, l.um(_hier) ? (l.da ? Laermding.passt : Laermding.nurLinie) : (echoBei(l, _hier) ? Laermding.echo : Laermding.andereZeit));
  }

  /// Hier müsste das Geräusch stehen und steht nicht da.
  Laermding? rotstift() {
    if (geschafft || laeuft) return null;
    if (suchtAnfang) {
      if ((rolle - taubVon!).abs() <= 0.8) {
        taubGefunden = true;
        rolleZu(taubVon!);
        return _zeug(false, Laermding.taub);
      }
      return _zeug(false, istTaub(rolle) ? Laermding.schonGlatt : Laermding.nochNicht);
    }
    final l = aktiv;
    if (l == null) return Laermding.ohneZettel;
    return _zeug(false, l.um(_hier) ? (l.da ? Laermding.dochDa : Laermding.fehlt) : Laermding.andereZeit);
  }

  Laermding _zeug(bool gruen, Laermding was) {
    stempelt = gruen;
    seitZeug = 0;
    hilfe = 0;
    var heraus = was;
    falsch = was != Laermding.passt && was != Laermding.fehlt && was != Laermding.taub;
    if (falsch) {
      fehler++;
    } else if (was != Laermding.taub) {
      final l = zuletzt = aktiv!;
      l.erledigt = true;
      aktiv = null;
      rolleZu(l.ende > l.minute ? _hier : l.minute);
      if (allesDa) heraus = Laermding.alle;
    }
    notifyListeners();
    return heraus;
  }

  // Die Uhr.

  /// Wahr, solange sich etwas bewegt.
  bool schritt(double dt, void Function(Laermding was) melde) {
    var lebt = false;
    seitZettel += dt;
    seitZeug += dt;
    if (seitZettel < 1.2 || seitZeug < 1.4) lebt = true;
    if (klingt case final l?) {
      if (l.fort < l.ziel) {
        l.fort = math.min(l.ziel, l.fort + dt / schreibt);
        lebt = true;
      }
      if (l.fort >= 1) {
        l.geschrieben = true;
        klingt = null;
        aktiv = l;
        seitZettel = 0;
        melde(Laermding.geschrieben);
      }
    }
    final vorher = rolle;
    if (_hin case final h?) {
      final d = h - rolle, v = math.max(d.abs() * 4.5, 1.2) * dt;
      if (d.abs() <= v) {
        rolle = h;
        _hin = null;
      } else {
        rolle += d.sign * v;
      }
      lebt = true;
    } else if (!haelt) {
      if (tempo.abs() > 0.4) {
        rolle += tempo * dt;
        tempo *= math.exp(-dt * 3.2);
        if (rolle < _links || rolle > _rechts) {
          rolle = rolle.clamp(_links, _rechts);
          tempo = 0;
        }
        lebt = true;
      } else if (!suchtAnfang && !geschafft) {
        // Das Zahnrad rastet auf jeder vollen Minute ein.
        tempo = 0;
        final d = rolle.roundToDouble().clamp(von.ceil() + 1, bis.floor() - 1) - rolle;
        if (d.abs() > 0.002) {
          rolle += d * math.min(1, dt * 12);
          lebt = true;
        } else {
          rolle += d;
        }
      } else {
        tempo = 0;
      }
    }
    if ((vorher + 0.5).floor() != (rolle + 0.5).floor()) melde(Laermding.raste);
    if (geschafft && seitGanz <= 4) {
      final zu = fertig;
      if (!laeuft) seitGanz += dt;
      lebt = true;
      if (fertig && !zu) melde(Laermding.fertig);
    }
    if (lebt) notifyListeners();
    return lebt;
  }

  // Hilfe.

  Laut? get naechster => aktiv ?? klingt ?? laute.where((l) => !l.erledigt).firstOrNull;

  /// Erst zeigen, dann tun: das Geräusch, die richtige Minute und das richtige Werkzeug.
  Laermding? tipp() {
    if (geschafft || laeuft) return null;
    if (suchtAnfang) {
      if (hilfe == 0) {
        tipps++;
        hilfe = 1;
        rolleZu(taubVon!);
        notifyListeners();
        return null;
      }
      rolle = taubVon!;
      return rotstift();
    }
    final l = naechster!;
    if (aktiv == null) {
      if (hilfe == 0 && !l.geschrieben) {
        tipps++;
        hilfe = 1;
        notifyListeners();
        return null;
      }
      return l.geschrieben ? nimm(l) : toene(l, 1);
    }
    final ziel = l.minute;
    if (hilfe == 0) {
      tipps++;
      hilfe = 1;
      if (!l.um(rolle)) rolleZu(ziel);
      notifyListeners();
      return null;
    }
    if (!l.um(rolle)) rolle = ziel;
    return l.da ? stempel() : rotstift();
  }
}
