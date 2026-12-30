import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Pt;

import 'vorrat.dart';

/// Eine Leinwand, die jeden Strich nur in die kleinen Felder schreibt, in denen er liegt (nur im Browser).
///
/// Umgebung und Straßen einer Stadt sind über hunderttausend Striche und werden dort in vielen kleinen Bildern gemalt. Der
/// Browser hebt zu jedem Bild auf, was hineingezeichnet wurde, und er sucht nicht aus: Aus einer großen Aufnahme bekäme
/// jedes kleine Bild alle Striche. Nach ein paar hundert Bildern ist der Speicher voll.
class Verteiler implements Canvas {
  /// Der Saum reicht für [Ausschnitt.rand] ab 0,7 Bildpunkten je Welt-Bildpunkt.
  Verteiler(Rect feld, {this.seite = 64, this.saum = 4}) : _links = feld.left, _oben = feld.top, _spalten = (feld.width / seite).ceil(), _zeilen = (feld.height / seite).ceil() {
    _faecher = List.filled(_spalten * _zeilen, null);
    _stapel.add(_Ebene(null, Rect.fromLTWH(_links, _oben, _spalten * seite, _zeilen * seite).inflate(saum), 1, 0, 0, 1, 0, 0));
  }

  /// Seite eines Feldes, und wie weit seine Striche über den Rand reichen.
  final double seite, saum;
  final double _links, _oben;
  final int _spalten, _zeilen;
  late final List<_Fach?> _faecher;
  final List<_Ebene> _stapel = [];
  Rect? _grenzen;

  /// Alles, was [male] auf [c] zeichnet, liegt in [feld]. Für Netze und Aufnahmen, denen man das nicht ansieht.
  static void inGrenzen(Canvas c, Rect feld, void Function() male) {
    if (c is! Verteiler) return male();
    final vorher = c._grenzen;
    c._grenzen = feld;
    male();
    c._grenzen = vorher;
  }

  /// Ruft [male] für alle [kacheln] auf einmal, auf einem Verteiler für je vier mal vier. [c] rechnet in Kacheln.
  static void inBloecken(Canvas c, List<Pt> kacheln, void Function(List<Pt> kacheln) male) {
    if (c is! Verteiler) return male(kacheln);
    final bloecke = <(int, int), List<Pt>>{};
    for (final t in kacheln) {
      (bloecke[(t.x >> 2, t.y >> 2)] ??= []).add(t);
    }
    for (final MapEntry(key: (x, y), value: b) in bloecke.entries) {
      inGrenzen(c, Rect.fromLTWH(x * 4, y * 4, 4, 4).inflate(0.1), () => male(b));
    }
  }

  /// Die fertigen Felder. Danach ist der Verteiler verbraucht.
  Stueckwerk fertig() => Stueckwerk._(this, [
    for (final (i, f) in _faecher.indexed)
      if (f != null) (i % _spalten, i ~/ _spalten, f.fertig(Rect.fromLTWH(_links + i % _spalten * seite, _oben + i ~/ _spalten * seite, seite, seite))) else null,
  ]);

  // --- Lage und Zuschnitt ----------------------------------------------------

  void _lege(void Function(Canvas c) schritt) => _stapel.last.schritte.add(schritt);

  @override
  void save() => _stapel.add(_stapel.last.neu((c) => c.save()));

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    final p = Paint.from(paint);
    _stapel.add(_stapel.last.neu((c) => c.saveLayer(bounds, p)));
    // Auch eine leere Schicht löscht hier, was darunter liegt.
    if (_loeschtLeer.contains(p.blendMode)) {
      for (final f in _faecher) {
        if (f != null) _gleiche(f);
      }
    }
  }

  @override
  void restore() {
    if (_stapel.length > 1) _stapel.removeLast();
  }

  @override
  int getSaveCount() => _stapel.length;

  @override
  void restoreToCount(int count) {
    while (_stapel.length > math.max(1, count)) {
      _stapel.removeLast();
    }
  }

  @override
  void translate(double dx, double dy) {
    _stapel.last.mal(1, 0, 0, 1, dx, dy);
    _lege((c) => c.translate(dx, dy));
  }

  @override
  void scale(double sx, [double? sy]) {
    _stapel.last.mal(sx, 0, 0, sy ?? sx, 0, 0);
    _lege((c) => c.scale(sx, sy));
  }

  @override
  void rotate(double radians) {
    final s = math.sin(radians), k = math.cos(radians);
    _stapel.last.mal(k, s, -s, k, 0, 0);
    _lege((c) => c.rotate(radians));
  }

  @override
  void skew(double sx, double sy) {
    _stapel.last.mal(1, sy, sx, 1, 0, 0);
    _lege((c) => c.skew(sx, sy));
  }

  @override
  void transform(Float64List matrix4) {
    final m = Float64List.fromList(matrix4);
    _stapel.last.mal(m[0], m[1], m[4], m[5], m[12], m[13]);
    _lege((c) => c.transform(m));
  }

  @override
  Float64List getTransform() {
    final o = _stapel.last;
    return Float64List.fromList([o.a, o.b, 0, 0, o.c, o.d, 0, 0, 0, 0, 1, 0, o.e, o.f, 0, 1]);
  }

  @override
  void clipRect(Rect rect, {ClipOp clipOp = ClipOp.intersect, bool doAntiAlias = true}) {
    if (clipOp == ClipOp.intersect) _stapel.last.schneide(rect);
    _lege((c) => c.clipRect(rect, clipOp: clipOp, doAntiAlias: doAntiAlias));
  }

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) {
    _stapel.last.schneide(rrect.outerRect);
    _lege((c) => c.clipRRect(rrect, doAntiAlias: doAntiAlias));
  }

  @override
  void clipRSuperellipse(RSuperellipse rsuperellipse, {bool doAntiAlias = true}) {
    _stapel.last.schneide(rsuperellipse.outerRect);
    _lege((c) => c.clipRSuperellipse(rsuperellipse, doAntiAlias: doAntiAlias));
  }

  @override
  void clipPath(Path path, {bool doAntiAlias = true}) {
    final p = Path.from(path);
    _stapel.last.schneide(p.getBounds());
    _lege((c) => c.clipPath(p, doAntiAlias: doAntiAlias));
  }

  @override
  Rect getLocalClipBounds() => _stapel.last.innen(_stapel.last.schnitt);

  @override
  Rect getDestinationClipBounds() => _stapel.last.schnitt;

  // --- Zeichnen --------------------------------------------------------------

  /// Bringt [f] in die Lage, in der gerade gezeichnet wird.
  void _gleiche(_Fach f) {
    var n = 0;
    final hoch = math.min(f.ebenen.length, _stapel.length);
    while (n < hoch && identical(f.ebenen[n], _stapel[n])) {
      n++;
    }
    while (f.ebenen.length > n) {
      f.c.restore();
      f.ebenen.removeLast();
      f.schritte.removeLast();
    }
    f.holeAuf();
    for (final e in _stapel.skip(n)) {
      e.beginn!(f.c);
      f.ebenen.add(e);
      f.schritte.add(0);
      f.holeAuf();
    }
  }

  /// [r] sind die Grenzen in der Lage, in der gerade gezeichnet wird, `null` heißt überall.
  void _male(Rect? r, Paint? p, void Function(Canvas c) was) {
    final o = _stapel.last;
    var ziel = o.schnitt;
    final mischt = p?.blendMode ?? BlendMode.srcOver;
    if (r == null || !r.isFinite) {
      r = _grenzen;
      p = null;
    }
    if (r != null) {
      if (p != null) r = _mitStrich(r, p);
      ziel = ziel.intersect(o.aussen(r).inflate(1));
    }
    if (ziel.width < 0 || ziel.height < 0) return;
    final x0 = math.max(0, ((ziel.left - saum - _links) / seite).floor()), x1 = math.min(_spalten - 1, ((ziel.right + saum - _links) / seite).floor());
    final y0 = math.max(0, ((ziel.top - saum - _oben) / seite).floor()), y1 = math.min(_zeilen - 1, ((ziel.bottom + saum - _oben) / seite).floor());
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final i = y * _spalten + x;
        var f = _faecher[i];
        if (f == null) {
          // Wo nichts liegt, gibt es auch nichts abzudunkeln oder zu löschen.
          if (_brauchtGrund.contains(mischt)) continue;
          f = _faecher[i] = _Fach(_stapel.first);
        }
        _gleiche(f);
        was(f.c);
      }
    }
  }

  static const _brauchtGrund = {BlendMode.clear, BlendMode.dst, BlendMode.srcIn, BlendMode.dstIn, BlendMode.dstOut, BlendMode.srcATop, BlendMode.modulate};
  static const _loeschtLeer = {BlendMode.clear, BlendMode.src, BlendMode.srcIn, BlendMode.dstIn, BlendMode.srcOut, BlendMode.dstATop, BlendMode.modulate};

  static Rect _mitStrich(Rect r, Paint p) {
    var mehr = 0.0;
    if (p.style == PaintingStyle.stroke) mehr = p.strokeWidth * (p.strokeJoin == StrokeJoin.miter ? math.max(1, p.strokeMiterLimit / 2) : 0.75);
    if (p.maskFilter case final m?) mehr += _sigma(m) * 3;
    return mehr == 0 ? r : r.inflate(mehr);
  }

  static double _sigma(MaskFilter m) {
    try {
      // Nur im Browser gibt der Weichzeichner seine Weite preis.
      return (m as dynamic).webOnlySigma as double;
    } on NoSuchMethodError {
      // In der fertigen App steht auch in seinem Namen keine Weite mehr. Dann lieber ein paar Felder zu viel als keine Welt.
      final weite = RegExp(r'([\d.]+)\)$').firstMatch('$m')?.group(1);
      return weite == null ? 16 : double.parse(weite) + 0.05;
    }
  }

  static Rect _geordnet(Rect r) => Rect.fromLTRB(math.min(r.left, r.right), math.min(r.top, r.bottom), math.max(r.left, r.right), math.max(r.top, r.bottom));

  @override
  void drawColor(Color color, BlendMode blendMode) => _male(null, Paint()..blendMode = blendMode, (c) => c.drawColor(color, blendMode));
  @override
  void drawPaint(Paint paint) => _male(null, paint, (c) => c.drawPaint(paint));
  @override
  void drawLine(Offset p1, Offset p2, Paint paint) => _male(Rect.fromPoints(p1, p2).inflate(paint.strokeWidth), paint, (c) => c.drawLine(p1, p2, paint));
  @override
  void drawRect(Rect rect, Paint paint) => _male(_geordnet(rect), paint, (c) => c.drawRect(rect, paint));
  @override
  void drawRRect(RRect rrect, Paint paint) => _male(_geordnet(rrect.outerRect), paint, (c) => c.drawRRect(rrect, paint));
  @override
  void drawRSuperellipse(RSuperellipse rsuperellipse, Paint paint) => _male(_geordnet(rsuperellipse.outerRect), paint, (c) => c.drawRSuperellipse(rsuperellipse, paint));
  @override
  void drawDRRect(RRect outer, RRect inner, Paint paint) => _male(_geordnet(outer.outerRect), paint, (c) => c.drawDRRect(outer, inner, paint));
  @override
  void drawOval(Rect rect, Paint paint) => _male(_geordnet(rect), paint, (c) => c.drawOval(rect, paint));
  @override
  void drawCircle(Offset center, double radius, Paint paint) => _male(Rect.fromCircle(center: center, radius: radius.abs()), paint, (c) => c.drawCircle(center, radius, paint));
  @override
  void drawArc(Rect rect, double startAngle, double sweepAngle, bool useCenter, Paint paint) => _male(_geordnet(rect), paint, (c) => c.drawArc(rect, startAngle, sweepAngle, useCenter, paint));
  @override
  void drawPath(Path path, Paint paint) => _male(path.getBounds(), paint, (c) => c.drawPath(path, paint));
  @override
  void drawImage(Image image, Offset offset, Paint paint) => _male(offset & Size(image.width.toDouble(), image.height.toDouble()), paint, (c) => c.drawImage(image, offset, paint));
  @override
  void drawImageRect(Image image, Rect src, Rect dst, Paint paint) => _male(_geordnet(dst), paint, (c) => c.drawImageRect(image, src, dst, paint));
  @override
  void drawImageNine(Image image, Rect center, Rect dst, Paint paint) => _male(_geordnet(dst), paint, (c) => c.drawImageNine(image, center, dst, paint));
  @override
  void drawPicture(Picture picture) => _male(null, null, (c) => c.drawPicture(picture));
  @override
  void drawParagraph(Paragraph paragraph, Offset offset) =>
      _male((offset & Size(math.max(paragraph.width.isFinite ? paragraph.width : 0, paragraph.longestLine), paragraph.height)).inflate(paragraph.height * 0.5), null, (c) => c.drawParagraph(paragraph, offset));
  @override
  void drawPoints(PointMode pointMode, List<Offset> points, Paint paint) {
    if (points.isEmpty) return;
    var r = points.first & Size.zero;
    for (final p in points) {
      r = r.expandToInclude(p & Size.zero);
    }
    _male(r.inflate(paint.strokeWidth), paint, (c) => c.drawPoints(pointMode, points, paint));
  }

  @override
  void drawRawPoints(PointMode pointMode, Float32List points, Paint paint) => _male(null, paint, (c) => c.drawRawPoints(pointMode, points, paint));
  @override
  void drawVertices(Vertices vertices, BlendMode blendMode, Paint paint) => _male(null, paint, (c) => c.drawVertices(vertices, blendMode, paint));
  @override
  void drawAtlas(Image atlas, List<RSTransform> transforms, List<Rect> rects, List<Color>? colors, BlendMode? blendMode, Rect? cullRect, Paint paint) =>
      _male(cullRect, paint, (c) => c.drawAtlas(atlas, transforms, rects, colors, blendMode, cullRect, paint));
  @override
  void drawRawAtlas(Image atlas, Float32List rstTransforms, Float32List rects, Int32List? colors, BlendMode? blendMode, Rect? cullRect, Paint paint) =>
      _male(cullRect, paint, (c) => c.drawRawAtlas(atlas, rstTransforms, rects, colors, blendMode, cullRect, paint));
  @override
  void drawShadow(Path path, Color color, double elevation, bool transparentOccluder) =>
      _male(path.getBounds().inflate(elevation * 4), null, (c) => c.drawShadow(path, color, elevation, transparentOccluder));
}

/// Was zwischen [Canvas.save] und [Canvas.restore] gilt.
class _Ebene {
  _Ebene(this.beginn, this.schnitt, this.a, this.b, this.c, this.d, this.e, this.f);

  final void Function(Canvas c)? beginn;
  final List<void Function(Canvas c)> schritte = [];

  /// Außerhalb davon ist nichts zu sehen (in Bildpunkten der ganzen Fläche).
  Rect schnitt;

  /// x' = a x + c y + e, y' = b x + d y + f
  double a, b, c, d, e, f;

  _Ebene neu(void Function(Canvas c) beginn) => _Ebene(beginn, schnitt, a, b, c, d, e, f);

  void mal(double a2, double b2, double c2, double d2, double e2, double f2) {
    final (a1, b1, c1, d1) = (a, b, c, d);
    e += a1 * e2 + c1 * f2;
    f += b1 * e2 + d1 * f2;
    a = a1 * a2 + c1 * b2;
    b = b1 * a2 + d1 * b2;
    c = a1 * c2 + c1 * d2;
    d = b1 * c2 + d1 * d2;
  }

  Rect aussen(Rect r) {
    final x = a * r.left + e, y = b * r.left + f, bx = a * r.width, by = b * r.width;
    final x0 = x + c * r.top, y0 = y + d * r.top, hx = c * r.height, hy = d * r.height;
    return Rect.fromLTRB(x0 + math.min(0, bx) + math.min(0, hx), y0 + math.min(0, by) + math.min(0, hy), x0 + math.max(0, bx) + math.max(0, hx), y0 + math.max(0, by) + math.max(0, hy));
  }

  Rect innen(Rect r) {
    final det = a * d - b * c;
    if (det == 0) return Rect.zero;
    return _Ebene(null, r, d / det, -b / det, -c / det, a / det, (c * f - d * e) / det, (b * e - a * f) / det).aussen(r);
  }

  void schneide(Rect r) {
    if (!r.isFinite) return;
    final n = schnitt.intersect(aussen(r).inflate(1));
    schnitt = n.width < 0 || n.height < 0 ? Rect.fromLTRB(n.left, n.top, n.left - 1, n.top - 1) : n;
  }
}

/// Die Aufnahme eines Feldes, während sie entsteht.
class _Fach {
  _Fach(_Ebene grund) {
    c = Canvas(_rec);
    ebenen.add(grund);
  }

  final PictureRecorder _rec = PictureRecorder();
  late final Canvas c;
  final List<_Ebene> ebenen = [];
  final List<int> schritte = [0];

  /// Was in der obersten Ebene seit dem letzten Strich dieses Feldes dazugekommen ist.
  void holeAuf() {
    final alle = ebenen.last.schritte;
    for (var k = schritte.last; k < alle.length; k++) {
      alle[k](c);
    }
    schritte.last = alle.length;
  }

  Aufnahme fertig(Rect feld) {
    while (ebenen.length > 1) {
      c.restore();
      ebenen.removeLast();
    }
    return Aufnahme(feld, _rec.endRecording());
  }
}

/// Eine große Zeichnung, zerlegt in kleine Felder.
class Stueckwerk {
  Stueckwerk._(this._v, this._felder);

  final Verteiler _v;
  final List<(int, int, Aufnahme)?> _felder;

  /// Bilder daraus: So groß wie möglich, aber keines kostet viel mehr als [Vorrat.happen]. Wo nichts liegt, ist keines.
  List<Ausschnitt> ausschnitte(double dichte, {double hoechstens = 512}) {
    final teile = <Ausschnitt>[];
    void teile4(int x, int y, int n) {
      final drin = [
        for (var j = y; j < math.min(y + n, _v._zeilen); j++)
          for (var i = x; i < math.min(x + n, _v._spalten); i++)
            if (_felder[j * _v._spalten + i] case final f?) f.$3,
      ];
      if (drin.isEmpty) return;
      if (n == 1 || drin.fold(0, (s, a) => s + a.bytes) <= Vorrat.happen) {
        teile.add(Ausschnitt(drin, dichte));
        return;
      }
      for (final (dx, dy) in const [(0, 0), (1, 0), (0, 1), (1, 1)]) {
        teile4(x + dx * n ~/ 2, y + dy * n ~/ 2, n ~/ 2);
      }
    }

    final n = (hoechstens / _v.seite).round();
    for (var y = 0; y < _v._zeilen; y += n) {
      for (var x = 0; x < _v._spalten; x += n) {
        teile4(x, y, n);
      }
    }
    return teile;
  }
}
