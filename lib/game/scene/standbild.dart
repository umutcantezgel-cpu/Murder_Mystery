import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'static_scene.dart';
import 'vorrat.dart';

/// Standbild der Szene: Umgebung, Böden, Wände, Türen und Möbel, einmal in
/// quadratische Bildstücke gemalt.
///
/// Je Bild wird nur dort neu gezeichnet, wo sich etwas bewegt: Ein Raster aus
/// kleinen Zellen merkt sich die bewegten Stellen ([bewegt]), der Rest kommt
/// aus den Stücken ([zeichne]). Innerhalb von [lebendig] zeichnet das Spiel
/// die ganze Szene wie gewohnt, nach Tiefe sortiert. Das Ergebnis ist deshalb
/// dasselbe, als würde jedes Bild vollständig gezeichnet.
///
/// Im Browser ([fertig]) sind die Stücke fertig beleuchtet und decken den ganzen Ausschnitt.
/// Bewegte Stellen liegen dort als wenige Rechtecke darüber ([felder]): Ein Zuschnitt auf
/// viele Zellen kostet im Browser mehr als alles, was er spart.
class Standbild {
  Standbild(this.scene, double aufloesung, {this.fertig = false}) : _pixel = math.max(64, (kante * aufloesung).round());

  /// Für den Browser, siehe oben.
  final bool fertig;

  /// Seite eines Bildstücks und einer Rasterzelle in Welt-Bildpunkten.
  static const kante = 256.0, zelle = 16.0;

  /// Ab diesem Anteil bewegter Zellen lohnt das Standbild nicht mehr.
  static const _grenze = 0.8;

  final StaticScene scene;
  final int _pixel;

  /// Bildpunkte der Stücke je Welt-Bildpunkt.
  double get dichte => _pixel / kante;

  /// Für welches Licht und welche offenen Räume die Stücke gemalt sind (nur im Browser). Zeigt die nächste Seite
  /// denselben Ort im selben Licht, gelten sie weiter ([StaticScene.standbild]).
  Object? licht, offen;

  /// Liegt die Morgensonne auf den Stücken?
  bool sonnig = false;
  final Map<(int, int), _Stueck> _stuecke = {};
  final List<_Stueck> _sichtbar = [];

  Uint8List _raster = Uint8List(0);
  int _x0 = 0, _y0 = 0, _w = 0, _h = 0, _belegt = 0;
  int _bild = 0;
  Rect _sicht = Rect.zero;
  final List<Rect> _felder = [], _ruhige = [];

  /// So viele sichtbare Stücke fehlen noch ([abgleichen]).
  int fehlen = 0;

  /// So viele sichtbare Stücke zeigen noch einen alten Stand, etwa ohne das Licht der Fenster.
  int ueberholt = 0;

  /// Auf Vorrat gemalt, aber vielleicht noch nicht wirklich gezeichnet.
  final Vorrat vorrat = Vorrat();

  /// So weit voraus entstehen Stücke, bevor der Ausschnitt sie erreicht.
  static const _voraus = 384.0;

  /// Seit so vielen Bildern rührt sich der Ausschnitt nicht.
  int _steht = 0;

  /// Stellen der ganzen Karte, deren Boden und Umgebung vielleicht noch fehlen.
  List<Rect>? _weit;

  /// Wohin der Ausschnitt gerade zieht, in Welt-Bildpunkten je Bild.
  Offset _zieht = Offset.zero;

  /// Seit dem Bau im Bild neu gemalte Stücke, wie viele davon dort schon fehlten, und wie viele vorher fertig waren
  /// (Tests, Messung).
  int gemalt = 0, zuSpaet = 0, voraus = 0;

  /// Eine andere Seite zeigt den Ort weiter. Ihre Uhr beginnt von vorn.
  void uebernehmen() {
    for (final s in _stuecke.values) {
      s.anders = null;
    }
  }

  /// Beginnt ein Bild: [sicht] ist der sichtbare Ausschnitt der Welt.
  void beginne(Rect sicht) {
    _bild++;
    final ruck = sicht.center - _sicht.center;
    _zieht = _bild == 1 || ruck.distance > kante ? Offset.zero : Offset.lerp(_zieht, ruck, 0.2)!;
    _sicht = sicht;
    _steht = ruck.distance < 0.05 ? _steht + 1 : 0;
    final spielraum = _steht > 5 ? Vorrat.imStehen : Vorrat.beimGehen;
    if (vorrat.spielraum != spielraum) vorrat.spielraum = spielraum;
    vorrat.beginne();
    _felder.clear();
    _ruhige.clear();
    _x0 = (sicht.left / zelle).floor();
    _y0 = (sicht.top / zelle).floor();
    _w = (sicht.right / zelle).ceil() - _x0;
    _h = (sicht.bottom / zelle).ceil() - _y0;
    if (_raster.length < _w * _h) {
      _raster = Uint8List(_w * _h);
    } else {
      _raster.fillRange(0, _w * _h, 0);
    }
    _belegt = 0;
    _sichtbar.clear();
  }

  /// Meldet eine Stelle, an der sich in diesem Bild etwas bewegt. Was dabei [ruht], also nur atmet oder pulst, bleibt im
  /// Browser für sich ([felder]) und behält sein ganzes Rechteck, auch wenn die Kamera weiterzieht.
  void bewegt(Rect r, {bool ruht = false}) {
    if (fertig) {
      if (!r.overlaps(_sicht)) return;
      if (ruht && r.width <= _sicht.width / 2 && r.height <= _sicht.height / 2) {
        _ruhige.add(r);
      } else {
        (ruht ? _ruhige : _felder).add(r.intersect(_sicht));
      }
      return;
    }
    _zellen(r, (i) {
      if (_raster[i] == 0) {
        _raster[i] = 1;
        _belegt++;
      }
      return false;
    });
  }

  /// So viel Fläche darf ein Rechteck mehr füllen, um ein zweites zu sparen.
  static const _zuschlag = 72.0 * 72.0;

  /// Ruhiges bleibt eher für sich: Wächst ein Feld, weil daneben etwas dazukommt, entsteht es ganz neu.
  static const _zuschlagRuhe = 40.0 * 40.0;

  /// Die bewegten Stellen als wenige Rechtecke, auf Wunsch die, an denen alles [ruht]. Regt sich fast überall etwas, ist es
  /// eines.
  List<Rect> felder({bool ruht = false}) {
    double flaeche(Rect r) => r.width * r.height;
    final f = <Rect>[];
    for (var r in ruht ? _ruhige : _felder) {
      // Wächst das neue Rechteck beim Zusammenlegen, passt vielleicht auch wieder ein früheres dazu.
      for (var i = 0; i < f.length;) {
        final beide = f[i].expandToInclude(r);
        if (flaeche(beide) > flaeche(f[i]) + flaeche(r) + (ruht ? _zuschlagRuhe : _zuschlag)) {
          i++;
          continue;
        }
        r = beide;
        f.removeAt(i);
        i = 0;
      }
      f.add(r);
    }
    return f.fold(0.0, (s, r) => s + flaeche(r)) > flaeche(_sicht) * _grenze ? [_sicht] : f;
  }

  /// Alle Stücke sind ein wenig überholt. Sie bleiben stehen, bis eines nach dem anderen neu ist.
  void veralten() {
    for (final s in _stuecke.values) {
      s.veraltet = s.bild != null;
      s.grund?.dispose();
      s.grund = null;
    }
  }

  /// In [felder] steht jetzt anderes als vorher. Das Alte bleibt zu sehen, bis die Stücke dort eines nach dem anderen neu sind.
  void anderes(List<Rect> felder) {
    for (final MapEntry(key: ort, value: s) in [..._stuecke.entries]) {
      if (!felder.any(s.feld.overlaps)) continue;
      _stuecke.remove(ort);
      final neu = _stueckBei(ort)
        ..bild = s.bild
        ..grund = s.grund
        ..zuletzt = s.zuletzt
        ..veraltet = s.bild != null;
      final bisher = {for (final (i, d) in s.dinge.indexed) d: s.gemalt[i]};
      for (final (i, d) in neu.dinge.indexed) {
        neu.gemalt[i] = bisher[d] ?? (s.bild == null ? -1 : 0);
      }
      s.hell?.dispose();
    }
    _sichtbar.clear();
  }

  /// Wirft alle Stücke weg, etwa weil das Licht wechselt.
  void verwerfen() {
    for (final s in _stuecke.values) {
      s.loesche();
    }
  }

  /// Zeichnet unter die bewegte Stelle [feld] den Grund ohne Möbel aus fertigen Bildern:
  /// Gelände, Böden und Schatten liegen sonst vier- bis fünffach übereinander. `false`, wenn
  /// noch einer fehlt; je Bild entsteht höchstens einer mit [malen].
  bool zeichneGrund(Canvas c, Rect feld, void Function(Canvas c, Rect feld) malen) {
    final q = Rect.fromLTWH(0, 0, _pixel.toDouble(), _pixel.toDouble());
    final stuecke = [for (final s in _sichtbar) if (s.feld.overlaps(feld)) s];
    for (final s in stuecke) {
      if (s.grund != null) continue;
      if (_grundBild == _bild) return false;
      _grundBild = _bild;
      s.grund = _alsBild(s.feld, (c) => malen(c, s.feld));
      if (s.grund == null) return false;
    }
    // Ein Stück ohne Bild steht nicht in [_sichtbar]: Dann bliebe ein Loch.
    if (stuecke.fold(0.0, (f, s) { final r = s.feld.intersect(feld); return f + r.width * r.height; }) < feld.width * feld.height - 1) return false;
    for (final s in stuecke) {
      c.drawImageRect(s.grund!, q, s.feld, _deckend);
    }
    return true;
  }

  int _grundBild = -1;

  /// Liegt [r] an einer bewegten Stelle?
  bool beruehrt(Rect r) => _zellen(r, (i) => _raster[i] != 0);

  bool _zellen(Rect r, bool Function(int) f) {
    final a = math.max(0, (r.left / zelle).floor() - _x0), b = math.min(_w, (r.right / zelle).ceil() - _x0);
    final o = math.max(0, (r.top / zelle).floor() - _y0), u = math.min(_h, (r.bottom / zelle).ceil() - _y0);
    for (var y = o; y < u; y++) {
      for (var x = a; x < b; x++) {
        if (f(y * _w + x)) return true;
      }
    }
    return false;
  }

  /// Gleicht die sichtbaren Stücke mit der Szene ab und malt höchstens
  /// [hoechstens] davon neu.
  ///
  /// [stand] nennt den Zustand eines Objekts (abgesenkt, Tür offen) oder `null`,
  /// solange er sich ändert. Was vom Stück abweicht, gilt als bewegt.
  ///
  /// Im Browser ([fertig]) wartet ein Stück, bis eine Änderung eine Weile steht ([jetzt] in
  /// Sekunden). Was im Bild fehlt, entsteht sofort, denn es müsste ohnehin gemalt werden. Nur im
  /// [anlauf], solange noch niemand etwas sieht, sind es höchstens [hoechstens], von der Mitte aus.
  /// Bleibt Zeit, entsteht schon, was gleich ins Bild kommt; [takt] ist die Stelle dieses Bildes in Mikrosekunden ([Vorrat]).
  void abgleichen({
    required int? Function(StaticDrawable d) stand,
    required void Function(Canvas c, Rect feld, List<StaticDrawable> dinge) malen,
    int hoechstens = 2,
    double jetzt = 0,
    bool anlauf = false,
    int takt = 0,
  }) {
    var frei = hoechstens;
    final uhr = Stopwatch()..start();
    fehlen = ueberholt = 0;
    var gemaltes = 0;
    bool darf(_Stueck s) {
      if (!fertig) return frei > 0;
      if (s.bild == null) return !anlauf || (frei > 0 && uhr.elapsedMilliseconds < 40);
      return gemaltes == 0;
    }

    final sx0 = (_x0 * zelle / kante).floor(), sx1 = ((_x0 + _w) * zelle / kante).ceil();
    final sy0 = (_y0 * zelle / kante).floor(), sy1 = ((_y0 + _h) * zelle / kante).ceil();
    final orte = [for (var y = sy0; y < sy1; y++) for (var x = sx0; x < sx1; x++) (x, y)];
    if (anlauf) {
      double weg((int, int) o) => (Offset((o.$1 + 0.5) * kante, (o.$2 + 0.5) * kante) - _sicht.center).distanceSquared;
      orte.sort((a, b) => weg(a).compareTo(weg(b)));
    }
    for (final ort in orte) {
      final s = _stueckBei(ort);
      s.zuletzt = _bild;
      var neu = s.bild == null || s.veraltet, ruhig = true;
      for (var i = 0; i < s.dinge.length; i++) {
        final ist = stand(s.dinge[i]);
        if (ist == null) {
          ruhig = false;
        } else if (ist != s.gemalt[i]) {
          neu = true;
        }
      }
      // Fehlt ein Stück ganz, muss im Browser auch eins mit schwingender Tür entstehen.
      if (!neu || (!ruhig && !(fertig && s.bild == null))) {
        s.anders = null;
      } else if (darf(s) && (!fertig || s.bild == null || s.veraltet || jetzt - (s.anders ??= jetzt) > 0.35)) {
        frei--;
        gemaltes++;
        s.anders = null;
        if (s.bild == null && !anlauf) zuSpaet++;
        _malen(s, stand, malen);
      }
      if (s.bild == null) {
        fehlen++;
        bewegt(s.feld);
        continue;
      }
      if (s.veraltet || s.anders != null) ueberholt++;
      _sichtbar.add(s);
      for (var i = 0; i < s.dinge.length; i++) {
        final d = s.dinge[i];
        if ((!fertig && d.alpha < 0.99) || stand(d) != s.gemalt[i]) bewegt(d.feld.intersect(s.feld));
      }
    }
    if (fertig && !anlauf) _arbeiteVor(stand, malen, takt, ruhig: gemaltes == 0);
    _aufraeumen();
  }

  _Stueck _stueckBei((int, int) ort) => _stuecke.putIfAbsent(ort, () {
    final feld = Rect.fromLTWH(ort.$1 * kante, ort.$2 * kante, kante, kante);
    final dinge = [
      for (final d in scene.drawables)
        if (d.feld.overlaps(feld)) d,
    ]..sort((a, b) => a.depth.compareTo(b.depth));
    return _Stueck(feld, dinge);
  });

  /// Bereitet vor, was der Ausschnitt bald erreicht, das Nächste zuerst: erst Umgebung und Boden, dann Wände und Möbel, dann
  /// das Stück selbst. Aus Bildern gelegt, kostet es fast nichts. Alles auf einmal hielte das Spiel beim Gehen an.
  void _arbeiteVor(int? Function(StaticDrawable) stand, void Function(Canvas, Rect, List<StaticDrawable>) malen, int takt, {required bool ruhig}) {
    final weit = _sicht.inflate(_voraus), ziel = _sicht.shift(_zieht * 60);
    double weg(Rect r) {
      final x = math.max(0.0, math.max(ziel.left - r.right, r.left - ziel.right)), y = math.max(0.0, math.max(ziel.top - r.bottom, r.top - ziel.bottom));
      return x * x + y * y;
    }

    final fehlt = <_Stueck>[];
    for (var y = (weit.top / kante).floor(); y * kante < weit.bottom; y++) {
      for (var x = (weit.left / kante).floor(); x * kante < weit.right; x++) {
        final s = _stueckBei((x, y));
        if (s.zuletzt == _bild) continue;
        s.zuletzt = _bild;
        if (s.bild == null) fehlt.add(s);
      }
    }
    if (!ruhig || !vorrat.frei) return;
    // Was im Bild steht und noch Befehl für Befehl entsteht, kostet jedes Mal. Es ist zuerst dran.
    bool wunsch() {
      final roh = scene.erfuelleWuensche();
      if (roh != null) vorrat.gib(roh, takt);
      return roh != null;
    }

    while (vorrat.frei && wunsch()) {}
    fehlt.sort((a, b) => weg(a.feld).compareTo(weg(b.feld)));
    var gewendet = false;
    for (final s in fehlt) {
      // Bevor es weit hinausgeht: Häuser und Wände im Bild senken sich vielleicht gleich ab.
      if (!gewendet && weg(s.feld) > 0) {
        gewendet = true;
        if (!_wendeVor(wunsch)) return;
      }
      while (vorrat.frei) {
        final roh = scene.naechsterGrund(s.feld);
        if (roh == null) break;
        vorrat.gib(roh, takt);
      }
      if (!vorrat.frei) return;
      for (final d in s.dinge) {
        scene.bebildert(d);
      }
      while (vorrat.frei && wunsch()) {}
      if (!vorrat.frei) return;
      if (s.dinge.any((d) => !scene.bebildert(d) || stand(d) == null)) continue;
      _malen(s, stand, malen);
      gemalt--;
      voraus++;
      if (s.bild case final bild?) vorrat.gib((bild: bild, kosten: _kosten), takt);
    }
    if (!gewendet && !_wendeVor(wunsch)) return;
    if (_steht > 5) _arbeiteWeit(weg, takt);
  }

  /// Solange der Spieler steht, liest oder redet, entstehen Boden und Umgebung der übrigen Karte, das Nächste zuerst.
  /// Wer danach losläuft, findet sie vor.
  void _arbeiteWeit(double Function(Rect) weg, int takt) {
    if (scene.floors.isEmpty) return;
    final offen = _weit ??= () {
      final karte = scene.floors.map((f) => f.dst).reduce((a, b) => a.expandToInclude(b));
      final r = Rect.fromLTRB(karte.left - _sicht.width / 2, karte.top - _sicht.height / 2, karte.right + _sicht.width / 2, karte.bottom + _sicht.height / 2);
      return [
        for (var y = (r.top / kante).floor(); y * kante < r.bottom; y++)
          for (var x = (r.left / kante).floor(); x * kante < r.right; x++) Rect.fromLTWH(x * kante, y * kante, kante, kante),
      ];
    }();
    while (vorrat.frei && offen.isNotEmpty) {
      final feld = offen.reduce((a, b) => weg(b) < weg(a) ? b : a), roh = scene.naechsterGrund(feld);
      roh == null ? offen.remove(feld) : vorrat.gib(roh, takt);
    }
  }

  /// Holt für alles im Bild auch das andere Bild, abgesenkt oder aufgerichtet. `false`, wenn dafür noch etwas fehlt.
  bool _wendeVor(bool Function() wunsch) {
    final nah = _sicht.inflate(64);
    for (final d in scene.drawables) {
      if (d.lowPicture != null && d.bounds.overlaps(nah)) scene.bebildert(d, anders: true);
    }
    while (vorrat.frei) {
      if (!wunsch()) return true;
    }
    return false;
  }

  /// Zeichnet die ruhigen Stellen im festen Licht der Nacht. Es liegt gleich in den Stücken und kostet dann je Bild nichts.
  /// [stand] sagt, welches Licht gilt, [belichten] legt es über ein Stück.
  void zeichneHell(Canvas c, int stand, void Function(Canvas c) belichten) {
    final q = Rect.fromLTWH(0, 0, _pixel.toDouble(), _pixel.toDouble());
    for (final s in _sichtbar) {
      if (s.hell == null || s.hellFuer != stand) {
        s.hell?.dispose();
        s.hellFuer = stand;
        s.hell = _alsBild(s.feld, (b) {
          b.drawImageRect(s.bild!, q, s.feld, _deckend);
          belichten(b);
        });
      }
      if (s.hell case final hell?) {
        c.drawImageRect(hell, q, s.feld, _deckend);
        continue;
      }
      c
        ..save()
        ..clipRect(s.feld, doAntiAlias: false)
        ..drawImageRect(s.bild!, q, s.feld, _deckend);
      belichten(c);
      c.restore();
    }
  }

  void _malen(_Stueck s, int? Function(StaticDrawable) stand, void Function(Canvas, Rect, List<StaticDrawable>) malen) {
    final neu = _alsBild(s.feld, (c) => malen(c, s.feld, s.dinge));
    // Ohne Bildstück bleibt die Stelle bewegt und wird direkt gezeichnet.
    if (neu == null) return;
    s.bild?.dispose();
    s.hell?.dispose();
    s.hell = null;
    s.bild = neu;
    s.veraltet = false;
    for (var i = 0; i < s.dinge.length; i++) {
      s.gemalt[i] = stand(s.dinge[i]) ?? -1;
    }
    gemalt++;
  }

  /// Was das letzte Bild gekostet hat (siehe [Rohbild]).
  int _kosten = 0;

  Image? _alsBild(Rect feld, void Function(Canvas c) malen) {
    final rec = PictureRecorder();
    malen(
      Canvas(rec)
        ..scale(_pixel / kante)
        ..translate(-feld.left, -feld.top),
    );
    final pic = rec.endRecording();
    _kosten = pic.approximateBytesUsed;
    try {
      return pic.toImageSync(_pixel, _pixel);
    } catch (_) {
      return null;
    } finally {
      pic.dispose();
    }
  }

  /// So viele Stücke bleiben neben den sichtbaren im Speicher, im Browser 64 MB: Zurück geht es dann ohne neues Malen.
  late final int _behalten = fertig ? math.max(14, 16000000 ~/ (_pixel * _pixel)) : 6;

  void _aufraeumen() {
    for (final s in _stuecke.values) {
      if (s.zuletzt == _bild) continue;
      s.hell?.dispose();
      s.hell = null;
    }
    var ueber = _stuecke.values.where((s) => s.bild != null).length - _sichtbar.length - _behalten;
    if (ueber <= 0) return;
    final alte = _stuecke.values.where((s) => s.bild != null && s.zuletzt != _bild).toList()
      ..sort((a, b) => a.zuletzt.compareTo(b.zuletzt));
    for (final s in alte) {
      if (ueber-- <= 0) break;
      s.loesche();
    }
  }

  /// Bewegt sich fast überall etwas, zeichnet das Spiel besser alles direkt.
  bool get lohnt => _sichtbar.isNotEmpty && _belegt < _w * _h * _grenze;

  /// Fläche der bewegten Zellen in Weltkoordinaten.
  Path get lebendig => _flaeche(1);

  Path _flaeche(int wert) {
    final p = Path();
    for (var y = 0; y < _h; y++) {
      var x = 0;
      while (x < _w) {
        if (_raster[y * _w + x] != wert) {
          x++;
          continue;
        }
        final a = x;
        while (x < _w && _raster[y * _w + x] == wert) {
          x++;
        }
        p.addRect(Rect.fromLTRB((_x0 + a) * zelle, (_y0 + y) * zelle, (_x0 + x) * zelle, (_y0 + y + 1) * zelle));
      }
    }
    return p;
  }

  static final _paint = Paint()
    ..filterQuality = FilterQuality.medium
    ..isAntiAlias = false;

  /// Fertige Stücke decken: Mischen und Verkleinerungsstufen sind nicht nötig.
  static final _deckend = Paint()
    ..filterQuality = FilterQuality.low
    ..blendMode = BlendMode.src
    ..isAntiAlias = false;

  /// Zeichnet die ruhigen Stellen aus den Bildstücken.
  void zeichne(Canvas c) {
    c.save();
    if (_belegt > 0 && !fertig) c.clipPath(_flaeche(0), doAntiAlias: false);
    final q = Rect.fromLTWH(0, 0, _pixel.toDouble(), _pixel.toDouble());
    for (final s in _sichtbar) {
      c.drawImageRect(s.bild!, q, s.feld, fertig ? _deckend : _paint);
    }
    c.restore();
  }

  void dispose() {
    vorrat.dispose();
    verwerfen();
    _stuecke.clear();
    _sichtbar.clear();
  }
}

class _Stueck {
  _Stueck(this.feld, this.dinge) : gemalt = List.filled(dinge.length, -1);

  final Rect feld;
  final List<StaticDrawable> dinge;

  /// Zustand jedes Objekts beim Malen.
  final List<int> gemalt;
  Image? bild;
  int zuletzt = 0;

  /// Der Grund ohne Möbel (nur im Browser, siehe [Standbild.zeichneGrund]).
  Image? grund;

  /// Das Stück im Licht der Nacht und für welches (siehe [Standbild.zeichneHell]).
  Image? hell;
  int hellFuer = 0;

  /// Seit wann das Stück nicht mehr stimmt (nur im Browser).
  double? anders;

  /// Siehe [Standbild.veralten].
  bool veraltet = false;

  void loesche() {
    bild?.dispose();
    grund?.dispose();
    hell?.dispose();
    bild = grund = hell = null;
    veraltet = false;
  }
}
