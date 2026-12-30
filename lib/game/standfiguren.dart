import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Leute, die nur dastehen oder gleichmäßig gehen, im Browser.
///
/// Eine Figur besteht aus über hundert Pfaden. Der Browser zerlegt jeden davon in jedem Bild neu, bei sechs Leuten im
/// Raum ist das der größte Teil der Arbeit. Wer atmet, sich umsieht oder in ein Heft schreibt, wird deshalb der Reihe
/// nach neu gemalt, ein oder zwei Leute je Bild; dazwischen steht das letzte Bild von ihm da. Wer geradeaus
/// geht, wiederholt bei jedem Schritt dieselben Bewegungen: Nach dem ersten liegen sie als Bilder bereit ([gehe]). Wer
/// spricht oder sich dreht, hat hier nichts verloren.
class Standfiguren {
  final Map<String, _Standfigur> _da = {};
  final Set<String> _dran = {};
  int _bild = 0;
  double _mass = 1;
  Offset _rast = Offset.zero;

  /// So viele Figuren wurden bisher gemalt (Tests).
  @visibleForTesting
  int gemalt = 0;

  /// Ein neues Bild beginnt. [c] zeigt schon den Ausschnitt der Welt, [zeichnet] ist die Zeit in Millisekunden, die der
  /// Browser zuletzt für ein Bild brauchte. Jede neue Aufnahme kostet dort fast so viel wie ein Zehntel des Bildes. Solange
  /// der Detektiv [geht], schaut niemand auf den Atem der anderen.
  void beginne(Canvas c, double zeichnet, {bool geht = false}) {
    _bild++;
    final m = c.getTransform();
    _mass = m[0].abs().clamp(0.5, 6.0);
    _rast = Offset(m[12], m[13]);
    _da.removeWhere((_, f) {
      final weg = _bild - f.gezeigt > 240;
      if (weg) f.bild?.dispose();
      return weg;
    });
    // Beim Gehen entstehen Felder auf einem langsamen Rechner nur selten neu.
    _imFeld.removeWhere((_, f) {
      final weg = _bild - f.gezeigt > 600;
      if (weg) f.bild?.dispose();
      return weg;
    });
    _zeichnet = zeichnet;
    _geht = geht;
    final frei = zeichnet <= 25 ? 2 : (geht ? (_bild % 5 == 2 ? 1 : 0) : (zeichnet > 60 ? _bild % 2 : 1));
    _dran
      ..clear()
      ..addAll(([for (final e in _da.entries) if (!e.value.starr && _bild - e.value.gezeigt < 4) e]..sort((a, b) => a.value.gemalt.compareTo(b.value.gemalt))).take(frei).map((e) => e.key));
  }

  bool _direkt = false;

  /// Die Bilder derer, die in einem aufgehobenen Feld stehen ([imFeld]).
  final Map<String, _Standfigur> _imFeld = {};
  final Set<String> _dranImFeld = {};
  bool _inEinemFeld = false, _geht = false;
  double _dichte = 1;
  int _neueImFeld = 0;

  /// So viele braucht es, damit sich in einem Feld eigene Bilder lohnen.
  static const gedraenge = 3;

  /// Licht für alles, was gerade gelegt wird: Am Tag kommen Gehende oben auf das fertig beleuchtete Bild.
  ColorFilter? farbe;

  /// [malen] ohne aufgehobenes Bild, aber im selben Licht.
  void _frisch(Canvas c, Rect feld, void Function(Canvas c) malen) {
    if (farbe == null) return malen(c);
    c.saveLayer(feld.inflate(1), Paint()..colorFilter = farbe);
    malen(c);
    c.restore();
  }

  /// Was in [malen] an Figuren vorkommt, wird gemalt statt aus aufgehobenen Bildern gelegt: Es wird selbst aufgehoben
  /// ([Standfelder]).
  void direkt(void Function() malen) {
    _direkt = true;
    malen();
    _direkt = false;
  }

  /// Wie [direkt], aber für ein Feld, in dem viele beieinander stehen. Alle auf einmal neu zu malen, hieße im Browser oft
  /// tausend Pfade je Bild. Hier kommt von allen, die da stehen ([wer]), nur an die Reihe, wer sich [dreht] oder am längsten
  /// wartet, auf einem langsamen Rechner beim Gehen einer. [dichte] sind die Bildpunkte des Feldes je Welt-Bildpunkt.
  void imFeld(double dichte, void Function() malen, {required Iterable<String> wer, Set<String> dreht = const {}}) {
    _inEinemFeld = true;
    _dichte = dichte;
    _neueImFeld = 2;
    // Am Rand steht jemand oft in zwei Feldern. Deshalb zählt, wer hier steht, nicht, wo er zuletzt gemalt wurde.
    final da = [
      for (final id in wer)
        if (_imFeld[id] case final f? when !f.starr) (id: id, gemalt: f.gemalt),
    ]..sort((a, b) => dreht.contains(a.id) != dreht.contains(b.id) ? (dreht.contains(a.id) ? -1 : 1) : a.gemalt.compareTo(b.gemalt));
    _dranImFeld
      ..clear()
      ..addAll(da.take(_zeichnet <= 25 ? math.max(3, math.min(6, dreht.length)) : (_geht ? 1 : 2)).map((e) => e.id));
    malen();
    _inEinemFeld = false;
  }

  /// Schaut [id] schon woandershin als auf dem Bild in seinem Feld?
  bool willSichDrehen(String? id, double blick) => switch (_imFeld[id]) {
        final f? => f.bild != null && !f.starr && (f.blick - blick).abs() > _drehung,
        null => false,
      };

  double _zeichnet = 0;

  /// Um so viel darf jemand anders stehen als auf seinem Bild: Auf einem langsamen Rechner dreht man sich in Stufen.
  double get _drehung => _zeichnet <= 25 ? 0.09 : 0.25;

  void _zeigeImFeld(Canvas c, String id, Offset o, Rect feld, {required bool starr, required Object stand, required double blick, required void Function(Canvas c) malen}) {
    final f = _imFeld.putIfAbsent(id, _Standfigur.new);
    f
      ..gezeigt = _bild
      ..starr = starr;
    final alt = f.bild, gilt = alt != null && f.stand == stand && (f.mass / _dichte - 1).abs() < 0.001;
    if (gilt && (f.gemalt == _bild || !(starr ? (f.blick - blick).abs() > 0.001 : _dranImFeld.contains(id)))) return _lege(c, f, o);
    alt?.dispose();
    f.bild = null;
    gemalt++;
    // Wer noch kein Bild hat, bekommt es nach und nach. Bis dahin wird er gemalt wie sonst.
    if (!gilt && _neueImFeld-- <= 0) return malen(c);
    final (neu, ecke) = _aufnahme(feld, malen, _dichte, Offset.zero);
    if (neu == null) return malen(c);
    f
      ..bild = neu
      ..gemalt = _bild
      ..stand = stand
      ..blick = blick
      ..versatz = ecke - o
      ..mass = _dichte;
    _lege(c, f, o);
  }

  /// Zeigt [id] mit den Füßen bei [o]. [malen] malt die Figur in das Feld [feld] der Welt.
  ///
  /// [starr] heißt, dass sich an ihr sonst nichts regt. [stand] nennt, was man sofort sehen muss (womit jemand beschäftigt ist, was er trägt), [blick] die Richtung: Dreht sich
  /// jemand um, geht das nicht in Schritten.
  void zeige(Canvas c, String id, Offset o, Rect feld, {bool starr = false, required Object stand, required double blick, required void Function(Canvas c) malen}) {
    if (_direkt) return malen(c);
    if (_inEinemFeld) return _zeigeImFeld(c, id, o, feld, starr: starr, stand: stand, blick: blick, malen: malen);
    final f = _da.putIfAbsent(id, _Standfigur.new);
    // Stand sie eben noch in einem Feld, ist ihr Bild von dort auf dem Schirm. Sonst entstünden auf einen Schlag alle neu.
    // Ein eigenes bekommt sie, wenn sie an der Reihe ist.
    if (_imFeld[id] case final b? when b.bild != null && b.gemalt > f.gemalt && b.stand == stand && _bild - b.gezeigt < 90 && !_dran.contains(id) && (b.blick - blick).abs() <= (starr ? 0.001 : _drehung)) {
      f
        ..gezeigt = _bild
        ..starr = starr;
      return _lege(c, b, o);
    }
    // Stand sie eben noch in einem ruhigen Feld, ist ihr eigenes Bild von früher.
    final alt = f.bild, frueher = f.gezeigt < _bild - 1;
    f
      ..gezeigt = _bild
      ..starr = starr;
    if (alt == null || frueher || (f.gemalt != _bild && (_dran.contains(id) || f.stand != stand || (f.blick - blick).abs() > (starr ? 0.001 : _drehung)))) {
      final (neu, ecke) = _aufnahme(feld, malen, _mass, _rast);
      alt?.dispose();
      gemalt++;
      f
        ..bild = neu
        ..gemalt = _bild
        ..stand = stand
        ..blick = blick
        ..versatz = ecke - o
        ..mass = _mass;
      if (neu == null) return malen(c);
    }
    _lege(c, f, o);
  }

  /// In so viele Bilder zerfällt ein Doppelschritt.
  static const schritte = 12;

  /// Mehr Schritte hebt niemand auf: Zusammen sind es rund zwanzig Megabyte.
  static const _hoechstens = 180;

  /// Aufgehobene Schritte, der zuletzt gezeigte hinten.
  final Map<Object, _Standfigur> _gang = {};
  final Map<String, (double, int)> _ging = {};

  /// Zeigt, wie [id] mit den Füßen bei [o] in vollem Schritt geradeaus geht. [walk] ist der Weg der Beine im Bogenmaß,
  /// [malen] malt sie an einer bestimmten Stelle des Schritts. In einer Drehung wird sie wie sonst gemalt.
  void gehe(Canvas c, String id, Offset o, Rect feld, {required double walk, required double blick, required Object stand, required void Function(Canvas c, double walk) malen}) {
    final (vorher, wann) = _ging[id] ?? (double.nan, 0);
    _ging[id] = (blick, _bild);
    final dreht = wann == _bild ? _dreht.contains(id) : wann != _bild - 1 || !((vorher - blick).abs() < 0.012);
    dreht ? _dreht.add(id) : _dreht.remove(id);
    if (dreht) return _frisch(c, feld, (c) => malen(c, walk));
    final takt = (walk / (2 * math.pi) * schritte).round() % schritte, was = (id, stand, (blick / 0.05).round(), takt);
    var f = _gang.remove(was);
    if (f == null || (f.mass / _mass - 1).abs() > 0.02) {
      f?.bild?.dispose();
      void figur(Canvas c) => malen(c, takt * 2 * math.pi / schritte);
      final (neu, ecke) = _aufnahme(feld, figur, _mass, _rast);
      gemalt++;
      if (neu == null) return _frisch(c, feld, figur);
      f = _Standfigur()
        ..bild = neu
        ..versatz = ecke - o
        ..mass = _mass;
      if (_gang.length >= _hoechstens) _gang.remove(_gang.keys.first)?.bild?.dispose();
    }
    _gang[was] = f;
    _lege(c, f, o);
  }

  /// Wer sich im laufenden Bild dreht.
  final Set<String> _dreht = {};

  /// [malen] im Feld [feld] der Welt als Bild, dazu dessen Ecke. `null`, wenn der Browser keines hergibt.
  (Image?, Offset) _aufnahme(Rect feld, void Function(Canvas c) malen, double mass, Offset rast) {
    // Auf ganzen Bildpunkten begonnen, liegt das Bild genau so da, wie es gemalt wurde.
    final ecke = Offset(((feld.left * mass + rast.dx).floorToDouble() - rast.dx) / mass, ((feld.top * mass + rast.dy).floorToDouble() - rast.dy) / mass);
    final w = ((feld.right - ecke.dx) * mass).ceil(), h = ((feld.bottom - ecke.dy) * mass).ceil();
    final aufnahme = PictureRecorder();
    malen(
      Canvas(aufnahme)
        ..scale(mass)
        ..translate(-ecke.dx, -ecke.dy),
    );
    final p = aufnahme.endRecording();
    try {
      return (p.toImageSync(w, h), ecke);
    } catch (_) {
      // Ohne Bild wird sie eben direkt gemalt.
      return (null, ecke);
    } finally {
      p.dispose();
    }
  }

  void _lege(Canvas c, _Standfigur f, Offset o) {
    final b = f.bild!;
    final ecke = o + f.versatz;
    c.drawImageRect(
      b,
      Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
      Rect.fromLTWH(ecke.dx, ecke.dy, b.width / f.mass, b.height / f.mass),
      _farbe..colorFilter = farbe,
    );
  }

  static final _farbe = Paint()
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;

  /// Vergisst alle, etwa an einem anderen Ort.
  void vergiss() {
    for (final f in [..._da.values, ..._imFeld.values, ..._gang.values]) {
      f.bild?.dispose();
    }
    _da.clear();
    _imFeld.clear();
    _dranImFeld.clear();
    _dran.clear();
    _gang.clear();
    _ging.clear();
    _dreht.clear();
  }
}

class _Standfigur {
  Image? bild;
  bool starr = false;

  /// In welchem Bild zuletzt gemalt und gezeigt.
  int gemalt = -1, gezeigt = 0;
  Object? stand;
  double blick = 0, mass = 1;
  Offset versatz = Offset.zero;
}
